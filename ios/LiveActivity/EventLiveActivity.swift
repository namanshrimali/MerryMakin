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
                .activityBackgroundTint(Color(red: 0.08, green: 0.1, blue: 0.14).opacity(0.85))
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
                StatusText(state: s).monospacedDigit().frame(maxWidth: 64)
            } minimal: {
                Image(systemName: "party.popper.fill").foregroundColor(brand)
            }
        }
    }
}

private let liveGreen = Color(red: 0.2, green: 0.78, blue: 0.4)

/// Green "LIVE" pill shown once the event has started.
@available(iOS 16.1, *)
struct LivePill: View {
    var compact: Bool
    var body: some View {
        HStack(spacing: compact ? 3 : 5) {
            Circle().fill(liveGreen).frame(width: compact ? 5 : 7, height: compact ? 5 : 7)
            Text("LIVE")
                .font(.system(size: compact ? 11 : 12, weight: .bold))
                .foregroundColor(liveGreen)
                .lineLimit(1).fixedSize()
        }
        .padding(.horizontal, compact ? 6 : 10).padding(.vertical, compact ? 2 : 4)
        .background(Capsule().fill(liveGreen.opacity(0.18)))
        .overlay(Capsule().stroke(liveGreen.opacity(0.5), lineWidth: 1))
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
                LivePill(compact: true)
            } else {
                Text("Ended")
            }
        }
    }
}

@available(iOS 16.1, *)
struct LockScreenView: View {
    let state: EventCountdownAttributes.ContentState

    private var directionsURL: URL? {
        if let lat = state.lat, let lng = state.lng, lat != 0 || lng != 0 {
            return URL(string: "http://maps.apple.com/?daddr=\(lat),\(lng)")
        }
        let q = state.address ?? state.location ?? ""
        guard !q.isEmpty, let e = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return nil }
        return URL(string: "http://maps.apple.com/?daddr=\(e)")
    }

    private var subtitle: String {
        var parts: [String] = []
        let h = state.hostNames
        if h.count == 1 { parts.append(h[0]) }
        else if h.count == 2 { parts.append("\(h[0]) & \(h[1])") }
        else if h.count > 2 { parts.append("\(h[0]) & \(h.count - 1) others") }
        if let g = state.goingCount, g > 0 { parts.append("\(g) going") }
        return parts.joined(separator: " • ")
    }

    private var placeTitle: String {
        if let n = state.locationName, !n.isEmpty { return n }
        return state.location ?? ""
    }

    private var placeSubtitle: String? {
        if let n = state.locationName, !n.isEmpty, let a = state.address, !a.isEmpty { return a }
        return nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(brand)
                    Text("M").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                }.frame(width: 22, height: 22)
                Text("MerryMakin • \(state.startDate, format: .dateTime.hour().minute())")
                    .font(.system(size: 13, weight: .medium)).foregroundColor(.white.opacity(0.8))
                Spacer()
                StatusBadge(state: state)
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(state.eventName).font(.system(size: 19, weight: .bold))
                        .lineLimit(2).foregroundColor(.white)
                    if !subtitle.isEmpty {
                        HStack(spacing: 6) {
                            HStack(spacing: -6) {
                                ForEach(Array(state.hostInitials.prefix(2).enumerated()), id: \.offset) { _, ini in
                                    Text(ini).font(.system(size: 8, weight: .bold)).foregroundColor(.white)
                                        .frame(width: 18, height: 18)
                                        .background(Circle().fill(brand))
                                        .overlay(Circle().stroke(Color.black.opacity(0.6), lineWidth: 1.5))
                                }
                            }
                            Text(subtitle).font(.system(size: 13)).lineLimit(1)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }
                Spacer(minLength: 0)
                Thumbnail(data: state.thumbnail)
            }
            if !placeTitle.isEmpty {
                Divider().background(Color.white.opacity(0.2))
                HStack {
                    Image(systemName: "location.fill").font(.system(size: 13))
                        .foregroundColor(Color(red: 0.45, green: 0.7, blue: 1))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(placeTitle).font(.system(size: 14, weight: .semibold))
                            .lineLimit(1).foregroundColor(.white)
                        if let sub = placeSubtitle {
                            Text(sub).font(.system(size: 12)).lineLimit(1)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    Spacer()
                    if let url = directionsURL {
                        Link(destination: url) {
                            Text("Directions ↗").font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(Capsule().fill(Color.white.opacity(0.15)))
                                .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
                        }
                    }
                }
            }
        }
    }
}

@available(iOS 16.1, *)
struct Thumbnail: View {
    let data: Data?
    var body: some View {
        Group {
            if let d = data, let ui = UIImage(data: d) {
                Image(uiImage: ui).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [brand, Color(red: 0.3, green: 0.4, blue: 0.9)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay(Image(systemName: "party.popper.fill").foregroundColor(.white))
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// "● HAPPENING" while live, otherwise a countdown to the start.
@available(iOS 16.1, *)
struct StatusBadge: View {
    let state: EventCountdownAttributes.ContentState
    var body: some View {
        TimelineView(.explicit([Date()] + [state.startDate, state.endDate].filter { $0 > Date() })) { t in
            if t.date < state.startDate {
                Text(timerInterval: t.date...state.startDate, countsDown: true)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.85)).multilineTextAlignment(.trailing)
                    .frame(maxWidth: 80)
            } else {
                if t.date < state.endDate {
                    LivePill(compact: false)
                } else {
                    Text("ENDED")
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
    }
}
