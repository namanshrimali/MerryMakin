import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:merrymakin/commons/models/event.dart';
import 'package:merrymakin/commons/models/rsvp.dart';

/// iOS Live Activity / Dynamic Island countdown for an upcoming event.
/// No-op on web and non-iOS platforms.
class LiveActivityService {
  static const _channel = MethodChannel('merrymakin/live_activity');

  /// Start the activity this long before the event begins.
  static const Duration leadTime = Duration(hours: 1);
  static const Duration defaultDuration = Duration(hours: 2);

  static bool get _enabled =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Shows the activity for the event currently in its window, otherwise ends all.
  Future<void> syncForEvents(List<Event> events) async {
    if (!_enabled) return;
    final now = DateTime.now();
    Event? current;
    for (final e in events) {
      final start = e.startDateTime;
      if (e.id == null || start == null) continue;
      final end = e.endDateTime ?? start.add(defaultDuration);
      if (now.isBefore(start.subtract(leadTime)) || !now.isBefore(end)) continue;
      if (current == null || start.isBefore(current.startDateTime!)) current = e;
    }
    try {
      if (current == null) {
        await _channel.invokeMethod('endAll');
        return;
      }
      final start = current.startDateTime!;
      final end = current.endDateTime ?? start.add(defaultDuration);
      await _channel.invokeMethod('startOrUpdate', {
        'eventId': current.id,
        'eventName': current.name,
        'location': current.location,
        'locationName': current.locationDetails?.name,
        'address': [
          current.locationDetails?.getAddress(),
          current.locationDetails?.city,
          current.locationDetails?.state,
        ].where((s) => s != null && s.trim().isNotEmpty).join(', '),
        'lat': current.locationDetails?.locationLat,
        'lng': current.locationDetails?.locationLng,
        // Full name for a single host, first names when there are several.
        'hostNames': current.hosts
            .map((h) => current!.hosts.length == 1
                ? h.getFirstAndLastName()
                : h.getFirstName())
            .toList(),
        'hostInitials': current.hosts
            .map((h) => h.getInitials().join().toUpperCase())
            .toList(),
        // Aligned with hostNames; empty string when the host has no photo.
        'hostPhotoUrls': current.hosts.map((h) => h.photoUrl ?? '').toList(),
        'goingCount': current.isGuestCountHidden
            ? null
            : (current.attendees == null
                ? 0
                : current.getAttendeesAndPlusOnesByRsvpStatus(RSVPStatus.GOING).length),
        'imageUrl': current.imageUrl,
        'startMs': start.millisecondsSinceEpoch.toDouble(),
        'endMs': end.millisecondsSinceEpoch.toDouble(),
      });
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  Future<void> endAll() async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod('endAll');
    } catch (_) {}
  }
}
