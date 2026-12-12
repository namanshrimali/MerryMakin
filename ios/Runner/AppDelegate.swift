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
}
