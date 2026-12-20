import UIKit
import Flutter
import UserNotifications
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_API_KEY") as? String, !apiKey.isEmpty, apiKey != "" {
      GMSServices.setMetalRendererEnabled(true)
      GMSServices.provideAPIKey(apiKey)
    }
    UNUserNotificationCenter.current().delegate = self
    GeneratedPluginRegistrant.register(with: self)
    if let messenger = self.registrar(forPlugin: "LiveActivityBridge")?.messenger() {
      LiveActivityBridge.register(with: messenger)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Handles merrymakin://directions?u=<encoded maps url> from the Live Activity's Directions
  /// button: opens the maps app directly, bypassing Flutter's deep-link routing.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if url.scheme == "merrymakin", url.host == "directions",
       let raw = URLComponents(url: url, resolvingAgainstBaseURL: false)?
         .queryItems?.first(where: { $0.name == "u" })?.value,
       let target = URL(string: raw) {
      app.open(target, options: [:]) { ok in
        // Google Maps unavailable: fall back to Apple Maps.
        if !ok, let q = raw.components(separatedBy: "daddr=").last,
           let apple = URL(string: "https://maps.apple.com/?daddr=" + q) {
          app.open(apple, options: [:], completionHandler: nil)
        }
      }
      return true
    }
    // Plain "open the app" tap from the Live Activity: nothing to route.
    if url.scheme == "merrymakin", url.host == "open" { return true }
    return super.application(app, open: url, options: options)
  }
}
