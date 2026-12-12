import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MerryMakinLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        if #available(iOS 16.1, *) {
            EventCountdownLiveActivity()
        }
    }
}

private let brand = Color(red: 0.55, green: 0.27, blue: 0.85)

@available(iOS 16.1, *)
struct EventCountdownLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: EventCountdownAttributes.self) { context in
            LockScreenView(state: context.state)
                .padding(16)
                .activityBackgroundTint(Color.black.opacity(0.75))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let s = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "party.popper.fill").foregroundColor(brand).font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    StatusText(state: s).font(.title3.monospacedDigit().bold())
                        .multilineTextAlignment(.trailing).frame(maxWidth: 90)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(s.eventName).font(.headline).lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let loc = s.location, !loc.isEmpty {
                        Label(loc, systemImage: "mappin.and.ellipse")
                            .font(.caption).lineLimit(1).foregroundColor(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: "party.popper.fill").foregroundColor(brand)
            } compactTrailing: {
                StatusText(state: s).monospacedDigit().frame(maxWidth: 52)
            } minimal: {
                Image(systemName: "party.popper.fill").foregroundColor(brand)
            }
        }
    }
}

@available(iOS 16.1, *)
struct StatusText: View {
    let state: EventCountdownAttributes.ContentState

    var body: some View {
        // Re-evaluates at start and end so the label flips without app involvement.
        TimelineView(.explicit([Date()] + [state.startDate, state.endDate].filter { $0 > Date() })) { timeline in
            if timeline.date < state.startDate {
                Text(timerInterval: timeline.date...state.startDate, countsDown: true)
            } else if timeline.date < state.endDate {
                Text("Now")
            } else {
                Text("Ended")
            }
        }
    }
}

@available(iOS 16.1, *)
struct LockScreenView: View {
    let state: EventCountdownAttributes.ContentState

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "party.popper.fill").font(.title).foregroundColor(brand)
            VStack(alignment: .leading, spacing: 4) {
                Text(state.eventName).font(.headline).lineLimit(1).foregroundColor(.white)
                if let loc = state.location, !loc.isEmpty {
                    Text(loc).font(.caption).lineLimit(1).foregroundColor(.white.opacity(0.7))
                }
            }
            Spacer()
            StatusText(state: state)
                .font(.title2.monospacedDigit().bold())
                .foregroundColor(.white)
                .multilineTextAlignment(.trailing)
        }
    }
}
