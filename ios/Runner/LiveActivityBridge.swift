import ActivityKit
import Flutter
import Foundation

/// Flutter <-> ActivityKit bridge. Channel: merrymakin/live_activity
final class LiveActivityBridge {
    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: "merrymakin/live_activity", binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            guard #available(iOS 16.2, *) else { result(false); return }
            switch call.method {
            case "isSupported":
                result(ActivityAuthorizationInfo().areActivitiesEnabled)
            case "startOrUpdate":
                guard let a = call.arguments as? [String: Any],
                      let id = a["eventId"] as? String,
                      let name = a["eventName"] as? String,
                      let startMs = a["startMs"] as? Double,
                      let endMs = a["endMs"] as? Double else { result(false); return }
                let state = EventCountdownAttributes.ContentState(
                    eventName: name,
                    location: a["location"] as? String,
                    startDate: Date(timeIntervalSince1970: startMs / 1000),
                    endDate: Date(timeIntervalSince1970: endMs / 1000))
                Task { result(await startOrUpdate(id: id, state: state)) }
            case "endAll":
                let keep = (call.arguments as? [String: Any])?["exceptEventId"] as? String
                Task { await endAll(except: keep); result(true) }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    @available(iOS 16.2, *)
    private static func startOrUpdate(id: String, state: EventCountdownAttributes.ContentState) async -> Bool {
        let content = ActivityContent(state: state, staleDate: state.endDate)
        // Only one event at a time: end any other activity first.
        await endAll(except: id)
        if let existing = Activity<EventCountdownAttributes>.activities.first(where: { $0.attributes.eventId == id }) {
            await existing.update(content)
            return true
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return false }
        do {
            _ = try Activity.request(attributes: EventCountdownAttributes(eventId: id),
                                     content: content, pushType: nil)
            return true
        } catch {
            return false
        }
    }

    @available(iOS 16.2, *)
    private static func endAll(except keep: String?) async {
        for activity in Activity<EventCountdownAttributes>.activities where activity.attributes.eventId != keep {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
