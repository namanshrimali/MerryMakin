import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:merrymakin/commons/models/event.dart';
import 'package:merrymakin/commons/models/user.dart';
import 'package:merrymakin/commons/notification/live_activity_service.dart';
import 'package:merrymakin/commons/notification/notification_config.dart';
import 'package:merrymakin/commons/notification/notification_scheduler.dart';
import 'package:merrymakin/commons/notification/notification_type.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Event-specific implementation of [NotificationScheduler] using
/// flutter_local_notifications and timezone for scheduled reminders.
class EventNotificationScheduler implements NotificationScheduler {
  EventNotificationScheduler({
    NotificationEligibilityChecker? eligibilityChecker,
    void Function(String? eventId)? onNotificationTap,
  })  : _eligibilityChecker =
            eligibilityChecker ?? DefaultNotificationEligibilityChecker(),
        _onNotificationTap = onNotificationTap;

  final NotificationEligibilityChecker _eligibilityChecker;
  void Function(String? eventId)? _onNotificationTap;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  final LiveActivityService _liveActivity = LiveActivityService();

  static const String _payloadKeyEventId = 'eventId';
  static const String _payloadKeyType = 'type';

  /// Set before [initialize] to handle notification taps (e.g. navigate to event).
  set onNotificationTap(void Function(String? eventId)? callback) {
    _onNotificationTap = callback;
  }

  @override
  Future<void> initialize() async {
    if (kIsWeb) return;
    await _initTimezone();
    await _initPlugin();
    await _createChannels();
    _initialized = true;
  }

  Future<void> _initTimezone() async {
    tz_data.initializeTimeZones();
  }

  Future<void> _initPlugin() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );
    const settings = InitializationSettings(android: android, iOS: darwin);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final eventId = getEventIdFromPayload(response.payload);
        _onNotificationTap?.call(eventId);
      },
    );
  }

  Future<void> _createChannels() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    for (final type in NotificationType.values) {
      final channel = AndroidNotificationChannel(
        type.channelId,
        _channelName(type.channelId),
        description: _channelDescription(type.channelId),
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  String _channelName(String channelId) {
    switch (channelId) {
      case 'event_reminders':
        return 'Event Reminders';
      case 'event_start':
        return 'Event Start';
      default:
        return 'Events';
    }
  }

  String _channelDescription(String channelId) {
    switch (channelId) {
      case 'event_reminders':
        return 'Reminders before your events start';
      case 'event_start':
        return 'Notifications when events are starting';
      default:
        return 'Event notifications';
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final result = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return result == true;
    }
    return true;
  }

  @override
  Future<void> scheduleForEvent(Event event, User? user) {
    if (kIsWeb || !_initialized) return Future.value();
    return _synchronized(() async {
      _lastSyncSignature = null;
      final pending = await _plugin.pendingNotificationRequests();
      if (event.id != null) {
        await _cancelPendingWhere(pending, (id) => id == event.id);
      }
      await _scheduleForEventUnlocked(event, user);
    });
  }

  Future<void> _scheduleForEventUnlocked(Event event, User? user) async {
    if (!_eligibilityChecker.shouldScheduleForEvent(event, user)) return;
    if (event.id == null || event.startDateTime == null) return;

    final now = DateTime.now();
    final eventStart = event.startDateTime!;

    for (final type in NotificationType.values) {
      final scheduledAt = eventStart.subtract(type.offset);
      if (!scheduledAt.isAfter(now)) continue;

      final id = notificationId(event.id!, type);
      final details = _notificationDetails(type);
      final copy = type.copy(event);
      final payload = jsonEncode(
          {_payloadKeyEventId: event.id, _payloadKeyType: type.name});

      final tzScheduled = tz.TZDateTime.from(scheduledAt, tz.local);

      try {
        await _plugin.zonedSchedule(
          id,
          copy.title,
          copy.body,
          tzScheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: payload,
        );
      } catch (_) {
        if (defaultTargetPlatform == TargetPlatform.android) {
          try {
            await _plugin.zonedSchedule(
              id,
              copy.title,
              copy.body,
              tzScheduled,
              details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
              payload: payload,
            );
          } catch (_) {
            // Permission denied or platform error; ignore
          }
        }
      }
    }
  }

  @override
  Future<void> cancelForEvent(String eventId) {
    if (kIsWeb || !_initialized) return Future.value();
    return _synchronized(() async {
      _lastSyncSignature = null;
      final pending = await _plugin.pendingNotificationRequests();
      await _cancelPendingWhere(pending, (id) => id == eventId);
    });
  }

  @override
  Future<void> syncAll(List<Event> events, User? user) {
    if (kIsWeb || !_initialized) return Future.value();
    return _synchronized(() async {
      final eligible = <Event>[
        for (final e in events)
          if (e.id != null &&
              _eligibilityChecker.shouldScheduleForEvent(e, user))
            e,
      ];

      // Time-dependent, so run before the signature short-circuit below.
      await _liveActivity.syncForEvents([
        for (final e in events)
          if (_eligibilityChecker.shouldShowLiveActivity(e, user)) e,
      ]);

      // Skip work if nothing relevant changed since the last successful sync.
      final signature = _signature(eligible, user);
      if (signature == _lastSyncSignature) return;

      final pending = await _plugin.pendingNotificationRequests();
      final eligibleIds = eligible.map((e) => e.id!).toSet();

      // Cancel everything pending for ineligible/unknown events, plus anything
      // with an unreadable payload. Payload-based matching means this also clears
      // stale duplicates scheduled under IDs from older (unstable) ID schemes.
      await _cancelPendingWhere(
          pending, (id) => id == null || !eligibleIds.contains(id));

      // For eligible events, drop every pending copy and schedule fresh.
      await _cancelPendingWhere(
          pending, (id) => id != null && eligibleIds.contains(id));
      for (final event in eligible) {
        await _scheduleForEventUnlocked(event, user);
      }
      _lastSyncSignature = signature;
    });
  }

  @override
  Future<void> cancelAll() {
    if (kIsWeb || !_initialized) return Future.value();
    return _synchronized(() async {
      _lastSyncSignature = null;
      await _plugin.cancelAll();
      await _liveActivity.endAll();
    });
  }

  /// Cancels pending requests whose payload eventId satisfies [test]
  /// (the argument is null when the payload is missing/unparseable).
  Future<void> _cancelPendingWhere(
    List<PendingNotificationRequest> pending,
    bool Function(String? eventId) test,
  ) async {
    for (final p in pending) {
      if (!test(getEventIdFromPayload(p.payload))) continue;
      try {
        await _plugin.cancel(p.id);
      } catch (_) {}
    }
  }

  String _signature(List<Event> eligible, User? user) {
    final parts = eligible
        .map((e) => '${e.id}|${e.startDateTime?.millisecondsSinceEpoch}|'
            '${e.name}|${e.location}')
        .toList()
      ..sort();
    return '${user?.id}#${parts.join(';')}';
  }

  // Serializes all scheduler operations so concurrent calls (e.g. syncAll on
  // every rebuild + RSVP changes) cannot interleave.
  Future<void> _queue = Future.value();

  Future<T> _synchronized<T>(Future<T> Function() op) {
    final result = _queue.then((_) => op());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  String? _lastSyncSignature;

  /// Notification IDs only need to be stable across launches; cancellation is
  /// done by payload, so a rare collision cannot orphan notifications.
  /// NOTE: do not use Object.hash here - it is seeded per process.
  static const int _idRangePerType = 999000;

  @visibleForTesting
  static int notificationId(String eventId, NotificationType type) {
    // FNV-1a 32-bit over '<eventId>|<type>'.
    var hash = 0x811C9DC5;
    for (final unit in '$eventId|${type.name}'.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return type.idBase + (hash % _idRangePerType);
  }

  NotificationDetails _notificationDetails(NotificationType type) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        type.channelId,
        _channelName(type.channelId),
        channelDescription: _channelDescription(type.channelId),
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Parses payload from a notification response and returns eventId if present.
  static String? getEventIdFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return map[_payloadKeyEventId] as String?;
    } catch (_) {
      return null;
    }
  }
}
