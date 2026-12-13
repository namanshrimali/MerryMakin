#!/usr/bin/env bash
# Builds the iOS release with the Maps key injected (key lives in gitignored env.ios.json + ios/Flutter/Secrets.xcconfig).
#   ./build_me_ios.sh            -> flutter build ipa, then opens the archive in Xcode Organizer (to upload)
#   ./build_me_ios.sh --config   -> only prepare Xcode (so you can Product > Archive yourself)
set -euo pipefail
cd "$(dirname "$0")"

[ -f env.ios.json ] || { echo "!! env.ios.json missing (copy env.example.json and add the iOS key)"; exit 1; }
[ -f ios/Flutter/Secrets.xcconfig ] || { echo "!! ios/Flutter/Secrets.xcconfig missing (copy Secrets.xcconfig.example)"; exit 1; }
grep -q 'AIza' env.ios.json || { echo "!! env.ios.json has no key"; exit 1; }

flutter clean
flutter pub get
(cd ios && pod install)

if [ "${1:-}" = "--config" ]; then
  # Writes DART_DEFINES into ios/Flutter/Generated.xcconfig so a manual Xcode Archive picks up the key
  flutter build ios --release --config-only --dart-define-from-file=env.ios.json
  echo ">> Ready. In Xcode: open ios/Runner.xcworkspace, then Product > Archive."
  echo "   Don't run flutter clean/pub get in between, or the key is dropped."
else
  flutter build ipa --release --dart-define-from-file=env.ios.json
  open build/ios/archive/Runner.xcarchive
  echo ">> Archive opened in Xcode. Use Distribute App to upload."
fi
