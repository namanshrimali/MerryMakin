import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:merrymakin/commons/models/crud_operation.dart';
import 'package:merrymakin/commons/models/event.dart';
import 'package:merrymakin/commons/models/rsvp.dart';
import 'package:merrymakin/commons/models/user.dart';
import 'package:merrymakin/commons/resources.dart';
import 'package:merrymakin/commons/service/cookie_service.dart';
import 'package:merrymakin/commons/utils/constants.dart';
import 'package:merrymakin/commons/widgets/buttons/pro_outlined_button.dart';
import 'package:merrymakin/commons/widgets/buttons/pro_segmented_button.dart';
import 'package:merrymakin/commons/widgets/cards/pro_card.dart';
import 'package:merrymakin/commons/widgets/celebrations/pro_celebration_overlay.dart';
import 'package:merrymakin/commons/widgets/celebrations/celebration_animations.dart';
import 'package:merrymakin/commons/widgets/pro_bottom_modal_sheet.dart';
import 'package:merrymakin/commons/widgets/pro_font_selector.dart';
import 'package:merrymakin/commons/widgets/pro_list_item.dart';
import 'package:merrymakin/commons/widgets/pro_scaffold.dart';
import 'package:merrymakin/commons/widgets/pro_snackbar.dart';
import 'package:merrymakin/commons/widgets/pro_theme_effects.dart';
import 'package:merrymakin/commons/widgets/pro_user_avatar.dart';
import 'package:merrymakin/config/router.dart';
import 'package:merrymakin/factory/app_factory.dart';
import 'package:merrymakin/providers/events_provider.dart';
import 'package:merrymakin/commons/widgets/pro_text.dart';
import 'package:merrymakin/service/event_service.dart';
import 'dart:io';

import 'package:merrymakin/commons/utils/platform_web.dart'
    if (dart.library.io) 'package:merrymakin/commons/utils/platform_stub.dart'
    as platform;
import 'package:merrymakin/utils/event_gradient_helper.dart';
import 'package:merrymakin/widgets/text_blast_sheet.dart';
import 'package:url_launcher/url_launcher.dart';
import '../commons/themes/pro_themes.dart';
import '../commons/widgets/pro_share_sheet.dart';
import '../widgets/activity_section.dart';
import '../widgets/event_location_map_card.dart';
import '../widgets/guest_list.dart';
import '../widgets/rsvp_modal.dart';

class EventDetailsScreen extends ConsumerStatefulWidget {
  final String? eventId;

  const EventDetailsScreen({
    super.key,
    required this.eventId,
  });

  @override
  ConsumerState<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends ConsumerState<EventDetailsScreen> {
  late Future<Event?> _eventFuture;
  late Future<List<Color>> _gradientColorsFuture;
  Event? event;
  ThemeData? eventTheme;
  ProThemeType themeType = ProThemeType.midnight;
  ProEffectType effectType = ProEffectType.none;
  CookiesService cookiesService = AppFactory().cookiesService;
  List<Color> _gradientColors = [Colors.black, Colors.black, Colors.black];
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier =
      ValueNotifier<double>(0.0);
  final GlobalKey<ProCelebrationOverlayState> _celebrationKey = GlobalKey();
  CelebrationConfig? _cachedCelebrationConfig;
  double _heroImageHeight =
      0.6; // should be between 0.5 and 0.9 for gradients to work properly
  Future<void> _openAppleMaps(String location) async {
    final encodedLocation = Uri.encodeComponent(location);
    // Try the native app first, fallback to web
    final Uri nativeUrl =
        Uri.parse('maps://maps.apple.com/?q=$encodedLocation');
    final Uri webUrl = Uri.parse('http://maps.apple.com/?q=$encodedLocation');

    if (await canLaunchUrl(nativeUrl)) {
      await launchUrl(nativeUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        showSnackBar(context, 'Could not open Apple Maps');
      }
    }
  }

  Future<void> _openGoogleMaps(String location) async {
    final encodedLocation = Uri.encodeComponent(location);
    // Try the native app first, fallback to web
    final Uri nativeUrl = Uri.parse('comgooglemaps://?q=$encodedLocation');
    final Uri webUrl = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$encodedLocation');

    if (await canLaunchUrl(nativeUrl)) {
      await launchUrl(nativeUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        showSnackBar(context, 'Could not open Google Maps');
      }
    }
  }

  bool _isIOSPlatform() {
    if (kIsWeb) {
      return platform.isIOS();
    } else {
      return Platform.isIOS;
    }
  }

  void _showLocationOptionsModal(BuildContext context, Event event) {
    final bool isIOS = _isIOSPlatform();
    openProBottomModalSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (event.location != null && event.location!.isNotEmpty) ...[
            if (isIOS)
              ProListItem(
                key: Key("apple-maps-${event.id}"),
                leading: const Icon(Icons.map),
                title: const ProText('Open in Apple Maps'),
                onTap: () {
                  Navigator.pop(context);
                  _openAppleMaps(event.location!);
                },
              ),
            if (isIOS) const Divider(),
            ProListItem(
              key: Key("google-maps-${event.id}"),
              leading: const Icon(Icons.map_outlined),
              title: const ProText('Open in Google Maps'),
              onTap: () {
                Navigator.pop(context);
                _openGoogleMaps(event.location!);
              },
            ),
            const Divider(),
            ProListItem(
              key: Key("copy-location-${event.id}"),
              leading: const Icon(Icons.copy),
              title: const ProText('Copy Location'),
              onTap: () {
                Navigator.pop(context);
                showSnackBar(context, 'Location copied to clipboard');
                Clipboard.setData(ClipboardData(text: event.location!));
              },
            ),
          ],
        ],
      ),
      themeData: eventTheme,
      themeType: themeType,
      gradientColors: [_gradientColors[0]],
    );
  }

  void _showOptionsModal(BuildContext context, Event event) {
    final String eventType =
        event.subEvents != null && event.subEvents!.isNotEmpty
            ? "Celebration"
            : "Event";
    openProBottomModalSheet(
      context,
      Column(
        children: [
          ProListItem(
            key: Key("edit-${event.id}"),
            leading: const Icon(Icons.edit),
            title: ProText('Edit ${eventType}'),
            onTap: () {
              if (!event
                  .hasEditPermissions(cookiesService.locallyAvailableUserInfo)) {
                return;
              }
              Navigator.pop(context); // Close the bottom sheet
              AppRouter.goToEditEvent(context, event.id!);
            },
          ),
          const Divider(),
          ProListItem(
            key: Key("delete-${event.id}"),
            leading: const Icon(Icons.delete, color: Colors.red),
            title: ProText(
              'Delete ${eventType}',
              textStyle: const TextStyle(color: Colors.red),
            ),
            onTap: () async {
              // Close the bottom sheet
              Navigator.pop(context);

              // Show confirmation dialog
              final bool? confirm = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: ProText('Delete ${eventType}'),
                    content: const ProText(
                      'Are you sure you want to delete this event?',
                      maxLines: 2,
                    ),
                    actions: [
                      TextButton(
                        child: const ProText('Cancel'),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      TextButton(
                        child: const ProText(
                          'Delete',
                          textStyle: TextStyle(color: Colors.red),
                        ),
                        onPressed: () {
                          deleteEvent(event.id!).then((value) {
                            ref.read(eventProvider.notifier).updateEvent(event);
                            context.go("/");
                          });
                        },
                      ),
                    ],
                  );
                },
              );

              if (confirm == true) {
                await deleteEvent(event.id!);
                if (context.mounted) {
                  Navigator.pop(context); // Return to previous screen
                }
              }
            },
          ),
        ],
      ),
      themeData: eventTheme,
      themeType: themeType,
      gradientColors: [
        _gradientColors[0],
      ],
    );
  }

  void _textBlastEvent(Event event, BuildContext eventContext) {
    openProBottomModalSheet(
      eventContext,
      isFullScreen: true,
      TextBlastSheet(event: event),
      themeData: eventTheme,
      themeType: themeType,
      gradientColors: [_gradientColors[0]],
    );
  }

  void _shareEvent(Event event, BuildContext eventContext) {
    openProBottomModalSheet(
      eventContext,
      ProShareSheet(
        message: 'RSVP to ${event.name}!',
        link: 'https://merrymakin.com/${event.id}',
        userService: userService,
        onShare: (value) {
          showSnackBar(context, value);
        },
        event: event,
        themeType: themeType,
        effectType: effectType,
      ),
      themeData: eventTheme,
      themeType: themeType,
      gradientColors: [_gradientColors[0]],
    );
  }

  Widget buildNavigationButtons(receivedEvent, eventContext) {
// Back button and menu actions overlay
    return Positioned(
      top: generalAppLevelPadding,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(
              left: generalAppLevelPadding / 2,
              right: generalAppLevelPadding / 2),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius:
                      BorderRadius.circular(generalAppLevelPadding * 2),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/'),
                ),
              ),
              const Spacer(),
              ...[
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius:
                        BorderRadius.circular(generalAppLevelPadding * 2),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.ios_share, color: Colors.white),
                    onPressed: () => _shareEvent(
                      receivedEvent,
                      eventContext,
                    ),
                  ),
                ),
              ],
              if (receivedEvent
                  .hasEditPermissions(cookiesService.locallyAvailableUserInfo)) ...[
                const SizedBox(width: generalAppLevelPadding / 2),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius:
                        BorderRadius.circular(generalAppLevelPadding * 2),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.white),
                    onPressed: () => _showOptionsModal(context, receivedEvent),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget buildNameAndTimeOverlay(receivedEvent) {
    // Event name and time overlay
    return Positioned(
      left: generalAppLevelPadding,
      right: generalAppLevelPadding,
      bottom: generalAppLevelPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProText(
            receivedEvent.name,
            color: Colors.white,
            textStyle: TextStyle(
              fontFamily: receivedEvent.font != null
                  ? ProFontType.values
                      .firstWhere(
                        (type) => type.toString() == receivedEvent.font,
                        orElse: () => ProFontType.system,
                      )
                      .fontFamily
                  : null,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  color: Colors.black.withOpacity(0.3),
                ),
              ],
            ),
            maxLines: 3,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: generalAppLevelPadding / 8),
          ProText(
            receivedEvent.formattedStartDateTime,
            color: Colors.white,
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  offset: Offset(0, 1),
                  blurRadius: 3,
                  color: Colors.black26,
                ),
              ],
            ),
          ),
          if ((receivedEvent.location != null &&
              receivedEvent.location!.isNotEmpty) || (receivedEvent.locationDetails != null &&
              receivedEvent.locationDetails!.isNotEmpty)) ...[
            SizedBox(height: generalAppLevelPadding / 8),
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () =>
                  _showLocationOptionsModal(context, receivedEvent),
              child: ProText(
                receivedEvent.locationDetails != null ? receivedEvent.locationDetails!.name! : receivedEvent.location!,
                color: Colors.white,
                textStyle: const TextStyle(fontSize: 18, shadows: [
                  Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3,
                      color: Colors.black26)
                ]),
              ),
            ),
            if (receivedEvent.locationDetails != null) ...[
              SizedBox(height: generalAppLevelPadding / 8),
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () =>
                  _showLocationOptionsModal(context, receivedEvent),
              child: ProText(
                receivedEvent.locationDetails!.address!,
                color: Colors.white,
                textStyle: const TextStyle(fontSize: 18, shadows: [
                  Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3,
                      color: Colors.black26)
                ]),
              ),
            ),
            ]
          ]
        ],
      ),
    );
  }

  Widget buildEventImage(receivedEvent) {
    return ClipRRect(
      child: CachedNetworkImage(
        imageUrl: receivedEvent.imageUrl,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => Container(
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        ),
        placeholder: (context, url) => Container(
          color: Colors.grey[200],
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }

  Widget buildHeroImageAndContent(receivedEvent, height, width) {
    return // Event image with gradient and overlay
        SizedBox(
      height: height,
      width: width,
      child: ValueListenableBuilder<double>(
        valueListenable: _scrollOffsetNotifier,
        builder: (context, scrollOffset, child) {
          return Transform.scale(
            scale: 1.0 + (scrollOffset.abs() / height).clamp(0.0, 0.5),
            alignment: Alignment.bottomCenter,
            child: Stack(
              fit: StackFit.expand,
              children: [
                buildEventImage(receivedEvent),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: buildHeroGradient(_gradientColors),
                    ),
                  ),
                ),
                buildNameAndTimeOverlay(receivedEvent),
              ],
            ),
          );
        },
      ),
    );
  }

  String _joinHostNames(List<String> names) {
    if (names.length <= 1) return names.join();
    if (names.length == 2) return '${names[0]} and ${names[1]}';
    return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  Widget _buildHostAvatars(List<User> hosts) {
    const double radius = 24;
    const double ring = 2;
    const double diameter = (radius + ring) * 2;
    const double step = diameter * 0.7; // ~30% overlap
    return SizedBox(
      width: diameter + (hosts.length - 1) * step,
      height: diameter,
      child: Stack(
        children: [
          for (int i = 0; i < hosts.length; i++)
            Positioned(
              left: i * step,
              child: Container(
                padding: const EdgeInsets.all(ring),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardColor,
                ),
                child: ProUserAvatar(
                    user: hosts[i], radius: radius, showNameInTooltip: true),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildEventDetails(Event receivedEvent, constraints) {
    return Padding(
      padding: const EdgeInsets.only(
          left: generalAppLevelPadding, right: generalAppLevelPadding),
      child: ProCard(
        elevation: 10,
        surfaceTintColor: Colors.white.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildHostAvatars(receivedEvent.hosts),
            const SizedBox(height: generalAppLevelPadding),
            ProText(
              '${_joinHostNames(receivedEvent.hosts.map((host) => host.getFirstName()).toList())}',
              textAlign: TextAlign.center,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: generalAppLevelPadding / 4),
            ProText(
              textAlign: TextAlign.center,
              receivedEvent.description!,
              textStyle: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvent(
      BuildContext context, final Event? receivedEvent, WidgetRef ref) {
    if (receivedEvent == null) {
      showSnackBar(context, 'Event not found');
      return ProScaffold(
        appBar: AppBar(),
        body: const Center(
          child: ProText('Event not found'),
        ),
      );
    }

    // Get theme from event if it exists
    if (receivedEvent.theme != null) {
      try {
        // Get effect type from event
        effectType = receivedEvent.effect != null
            ? ProEffectType.values.firstWhere(
                (type) => type.toString() == receivedEvent.effect,
                orElse: () => ProEffectType.none,
              )
            : ProEffectType.none;
        themeType = ProThemeType.values.firstWhere(
          (type) => type.toString() == receivedEvent.theme,
          orElse: () => ProThemeType.classic,
        );

        eventTheme = ProThemes.themes[themeType]?.theme;

        // Update cached celebration config if theme changed
        _cachedCelebrationConfig = CelebrationConfig.forRsvpStatus(
          RSVPStatus.GOING,
          themeType,
        );
      } catch (e) {
        // If there's any error in theme parsing, we'll use default theme
        print('Error loading theme: $e');
      }
    }

    // Use event theme or create a theme with default primary/secondary colors
    final currentTheme = eventTheme ?? Theme.of(context);

    return Theme(
      data: currentTheme,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double height = constraints.maxHeight;
          final double width = constraints.maxWidth;
          return ProThemeEffects(
            themeType: themeType,
            effectType: effectType,
            size: Size(width, height),
            child: ProScaffold(
              iosAppLink: IOS_APP_STORE_LINK,
              body: ProCelebrationOverlay(
                key: _celebrationKey,
                config: _cachedCelebrationConfig ??
                    CelebrationConfig.forRsvpStatus(
                      RSVPStatus.GOING,
                      themeType,
                    ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: buildFullScreenGradient(_gradientColors),
                  ),
                  clipBehavior: Clip.none,
                  child: Stack(clipBehavior: Clip.none, children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          buildHeroImageAndContent(
                              receivedEvent, height * _heroImageHeight, width),
                          const SizedBox(height: generalAppLevelPadding),
                          // Inline RSVP options for guests (non-hosts)
                          ...[
                            _buildRsvpButtons(receivedEvent),
                            const SizedBox(height: generalAppLevelPadding),
                          ],
                          // if (receivedEvent.isHostedByMe(
                          //     cookiesService.locallyAvailableUserInfo)) ...[
                          //   _buildHostActionButtons(receivedEvent),
                          //   const SizedBox(height: generalAppLevelPadding),
                          // ],
                          // if (receivedEvent.isHostedByMe(
                          //     cookiesService.locallyAvailableUserInfo))
                          //   ...[
                          //     _buildHostActionButtons(receivedEvent),
                          //     const SizedBox(height: generalAppLevelPadding),
                          //   ],
                          if (receivedEvent.description != null &&
                              receivedEvent.description != "") ...[
                            buildEventDetails(receivedEvent, constraints),
                            const SizedBox(height: generalAppLevelPadding),
                          ],
                          if (receivedEvent.locationDetails != null ||
                              (receivedEvent.location != null &&
                                  receivedEvent.location!.isNotEmpty)) ...[
                            EventLocationMapCard(
                              event: receivedEvent,
                              theme: ThemeData.dark(),
                              showSnackBarCallback: (msg) =>
                                  showSnackBar(context, msg),
                            ),
                            const SizedBox(height: generalAppLevelPadding),
                          ],
                          GuestList(
                            event: receivedEvent,
                            maxHeight: constraints.maxHeight,
                            eventTheme: eventTheme,
                            themeType: themeType,
                            gradientColors: _gradientColors,
                            effectType: effectType,
                          ),
                          CommentSection(
                            event: receivedEvent,
                            hideNames: receivedEvent.isGuestListHidden,
                            eventTheme: eventTheme,
                            effectType: effectType,
                            themeType: themeType,
                            gradientColors: _gradientColors,
                          ),
                          SizedBox(height: generalAppLevelPadding * 10),
                        ],
                      ),
                    ),
                    buildNavigationButtons(receivedEvent, context),
                  ]),
                ),
              ),
              floatingActionButton: receivedEvent
                      .isHostedByMe(cookiesService.locallyAvailableUserInfo)
                  ? buildActionButtonForHosts(context, event!)
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget buildActionButtonForHosts(BuildContext context, Event event) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'textblast',
            backgroundColor: theme.primaryColor,
            foregroundColor: theme.colorScheme.surface,
            onPressed: () {
              _textBlastEvent(event, context);
            },
            child: const Icon(Icons.campaign),
          ),
        ],
      ),
    );
  }

  Widget _buildHostActionButtons(Event event) {
    RSVPStatus rsvpStatus =
        event.getRsvpStatusForUser(cookiesService.locallyAvailableUserInfo);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: generalAppLevelPadding),
      child: ProCard(
        elevation: 10,
        surfaceTintColor: Colors.white.withOpacity(0.1),
        child: ProSegmentedButton(
            backgroundColor: Colors.white.withOpacity(0.1),
            selectedBackgroundColor:
                ProThemes.themes[themeType]?.theme.colorScheme.primary,
            selectedTextColor:
                ProThemes.themes[themeType]?.theme.colorScheme.onPrimary,
            segments: [
              ProButtonSegment(
                  icon: Icon(RSVPStatus.GOING.getDisplayInfo().$1),
                  value: RSVPStatus.GOING,
                  label: ProText(RSVPStatus.GOING.getDisplayInfo().$2)),
              ProButtonSegment(
                  icon: Icon(RSVPStatus.NOT_GOING.getDisplayInfo().$1),
                  value: RSVPStatus.NOT_GOING,
                  label: ProText(RSVPStatus.NOT_GOING.getDisplayInfo().$2)),
              ProButtonSegment(
                  icon: Icon(RSVPStatus.MAYBE.getDisplayInfo().$1),
                  value: RSVPStatus.MAYBE,
                  label: ProText(RSVPStatus.MAYBE.getDisplayInfo().$2)),
            ],
            selected: {rsvpStatus},
            onSelectionChanged: (selected) async {
              // Open RSVP modal instead of directly RSVPing
              await openProBottomModalSheet(
                isFullScreen: true,
                context,
                RsvpModal(
                  event: event,
                  initialRsvpStatus: selected.first,
                  user: cookiesService.locallyAvailableUserInfo,
                  themeType: themeType,
                ),
                themeData: eventTheme,
                themeType: themeType,
                gradientColors: [_gradientColors[0]],
              );
            }),
      ),
    );
  }

  Widget _buildRsvpButtons(Event event) {
    RSVPStatus rsvpStatus =
        event.getRsvpStatusForUser(cookiesService.locallyAvailableUserInfo);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: generalAppLevelPadding),
      child: ProCard(
        elevation: 10,
        surfaceTintColor: Colors.white.withOpacity(0.1),
        child: ProSegmentedButton(
            backgroundColor: Colors.white.withOpacity(0.1),
            selectedBackgroundColor:
                ProThemes.themes[themeType]?.theme.colorScheme.primary,
            selectedTextColor:
                ProThemes.themes[themeType]?.theme.colorScheme.onPrimary,
            segments: [
              ProButtonSegment(
                  icon: Icon(RSVPStatus.GOING.getDisplayInfo().$1),
                  value: RSVPStatus.GOING,
                  label: ProText(RSVPStatus.GOING.getDisplayInfo().$2)),
              ProButtonSegment(
                  icon: Icon(RSVPStatus.NOT_GOING.getDisplayInfo().$1),
                  value: RSVPStatus.NOT_GOING,
                  label: ProText(RSVPStatus.NOT_GOING.getDisplayInfo().$2)),
              ProButtonSegment(
                  icon: Icon(RSVPStatus.MAYBE.getDisplayInfo().$1),
                  value: RSVPStatus.MAYBE,
                  label: ProText(RSVPStatus.MAYBE.getDisplayInfo().$2)),
            ],
            selected: {rsvpStatus},
            onSelectionChanged: (selected) async {
              // Open RSVP modal instead of directly RSVPing
              await openProBottomModalSheet(
                isFullScreen: true,
                context,
                RsvpModal(
                  event: event,
                  initialRsvpStatus: selected.first,
                  user: cookiesService.locallyAvailableUserInfo,
                  themeType: themeType,
                ),
                themeData: eventTheme,
                themeType: themeType,
                gradientColors: [_gradientColors[0]],
              );
            }),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      platform.updateMetaTags(
          event?.name ?? '', event?.description ?? '', event?.imageUrl ?? '');
    }
    _scrollController.addListener(() {
      // Only update if scroll offset is negative (overscroll)
      if (_scrollController.offset < 0) {
        _scrollOffsetNotifier.value = _scrollController.offset;
      } else {
        // Reset to 0 when scrolling normally
        if (_scrollOffsetNotifier.value != 0.0) {
          _scrollOffsetNotifier.value = 0.0;
        }
      }
    });
    _eventFuture = findEventWithId(widget.eventId!);
    _gradientColorsFuture = getGradientColorsForEvent(widget.eventId!);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    if (kIsWeb) {
      // Clean up meta tags when leaving the page
      platform.removeMetaTags();
    }
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    // Listen to event provider changes to refresh the event when updated
    // This is safe to call in build - Riverpod ensures it only sets up once
    ref.listen<EventProviderState>(eventProvider, (previous, next) {
      // Only rebuild if the event ID matches and it's an update
      if (next.crudOperation == CrudOperation.update ||
          next.crudOperation == CrudOperation.rsvp_update) {
        // Check if RSVP status changed to GOING and trigger celebration
        if (next.event != null) {
          final newRsvpStatus = next.event!
              .getRsvpStatusForUser(cookiesService.locallyAvailableUserInfo);
          // Trigger celebration if status changed to GOING
          if (newRsvpStatus == RSVPStatus.GOING &&
              next.crudOperation == CrudOperation.rsvp_update) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (mounted) {
                final celebrationOverlay = _celebrationKey.currentState;
                if (celebrationOverlay != null) {
                  celebrationOverlay.play();
                  // Delay rebuild until after celebration starts
                  if (mounted) {
                    setState(() {});
                  }
                } else {
                  // print("ERROR: celebrationOverlay is null!");
                  // If overlay not ready, rebuild anyway
                  if (mounted) {
                    setState(() {});
                  }
                }
              }
            });
          } else {
            // No celebration, rebuild immediately
            // print("redbuilding");
            if (mounted) {
              setState(() {
                event = next.event;
              });
            }
          }
        } else {
          // No previous event, rebuild immediately
          if (mounted) {
            setState(() {
              event = next.event;
            });
          }
        }
      }
    });

    return FutureBuilder(
        future: Future.wait([_eventFuture, _gradientColorsFuture]),
        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              event == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData) {
            final newEvent = snapshot.data![0];
            // Initialize gradient when event is loaded or changed
            if (event == null ||
                event!.updatedAt.compareTo(newEvent.updatedAt) < 0) {
              event = newEvent;
              _gradientColors = snapshot.data![1];
            }
            return _buildEvent(context, event, ref);
          }
          return ProScaffold(
            // appBar: AppBar(),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ProText('Error loading event ${snapshot.error}',
                      maxLines: 20),
                  ProOutlinedButton(
                      onPressed: () => context.go('/'),
                      child: ProText('Go Home')),
                ],
              ),
            ),
          );
        });
  }
}
