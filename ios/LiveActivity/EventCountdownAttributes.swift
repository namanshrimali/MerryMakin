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
    }

    var eventId: String
}
