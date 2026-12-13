import 'package:flutter/foundation.dart';

/// Google Maps Platform API key for Places and Maps. Never hardcode it.
/// Supply at build time: flutter run --dart-define-from-file=env.ios.json
/// (copy env.example.json; env.*.json is gitignored).
const String googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

/// iOS bundle ID the iOS key is restricted to.
const String _iosBundleId = 'com.namanshrimali.merrymakin';

/// Headers for Places REST calls. Native-restricted keys require the app
/// identifier header, otherwise Google rejects the request.
Map<String, String> placesHeaders([Map<String, String> extra = const {}]) {
  return {
    'X-Goog-Api-Key': googleMapsApiKey,
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
      'X-Ios-Bundle-Identifier': _iosBundleId,
    ...extra,
  };
}
