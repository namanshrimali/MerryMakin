import ActivityKit
import Foundation

/// Shared between the Runner app (starts/updates) and the widget extension (renders).
@available(iOS 16.1, *)
struct EventCountdownAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var eventName: String
        var location: String?
        var startDate: Date
        var endDate: Date
        var locationName: String? = nil
        var address: String? = nil
        var lat: Double? = nil
        var lng: Double? = nil
        var hostNames: [String] = []
        var hostInitials: [String] = []
        /// Tiny avatars aligned with hostNames (empty Data = no photo).
        var hostPhotos: [Data] = []
        /// Set by the app (the extension can't query installed apps).
        var hasGoogleMaps: Bool = false
        var goingCount: Int? = nil
        /// Tiny JPEG thumbnail (ActivityKit state is capped at ~4KB).
        var thumbnail: Data? = nil
    }

    var eventId: String
}
