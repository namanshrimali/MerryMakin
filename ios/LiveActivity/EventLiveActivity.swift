import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MerryMakinLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        if #available(iOS 16.2, *) {
            EventCountdownLiveActivity()
        }
    }
}

private let logoImage: UIImage? = Data(base64Encoded: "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").flatMap { UIImage(data: $0) }

private let brand = Color(red: 0.55, green: 0.27, blue: 0.85)

@available(iOS 16.2, *)
struct EventCountdownLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: EventCountdownAttributes.self) { context in
            LockScreenView(state: context.state, isStale: context.isStale)
                .padding(16)
                // Explicit "just open the app" target for taps outside the buttons.
                .widgetURL(URL(string: "merrymakin://open"))
                .activityBackgroundTint(Color(red: 0.08, green: 0.1, blue: 0.14).opacity(0.85))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let s = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    IslandIcon(size: 36)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    StatusText(state: s, isStale: context.isStale).font(.title3.monospacedDigit().bold())
                        .multilineTextAlignment(.trailing).frame(maxWidth: 90)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(s.eventName).font(.headline).lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let loc = [s.locationName, s.location, s.address].compactMap({ $0 }).first(where: { !$0.isEmpty }) {
                        Label(loc, systemImage: "mappin.and.ellipse")
                            .font(.caption).lineLimit(1).foregroundColor(.secondary)
                    }
                }
            } compactLeading: {
                IslandIcon(size: 22)
            } compactTrailing: {
                StatusText(state: s, isStale: context.isStale).monospacedDigit().frame(maxWidth: 64)
            } minimal: {
                IslandIcon(size: 22)
            }
        }
    }
}

private let mapsBlue = Color(red: 0.26, green: 0.52, blue: 0.96)
private let liveGreen = Color(red: 0.2, green: 0.78, blue: 0.4)

/// Green "LIVE" pill shown once the event has started.
@available(iOS 16.2, *)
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

/// Which phase to show. Stale-at-start (set by the app) is what makes iOS re-render at the start time.
enum EventPhase {
    case upcoming, live, ended
    static func of(_ s: EventCountdownAttributes.ContentState, isStale: Bool) -> EventPhase {
        let now = Date()
        if now >= s.endDate { return .ended }
        if now < s.startDate && !isStale { return .upcoming }
        return .live
    }
}

@available(iOS 16.2, *)
struct StatusText: View {
    let state: EventCountdownAttributes.ContentState
    let isStale: Bool

    var body: some View {
        switch EventPhase.of(state, isStale: isStale) {
        case .upcoming: Text(timerInterval: Date()...state.startDate, countsDown: true)
        case .live: LivePill(compact: true)
        case .ended: Text("Ended")
        }
    }
}

@available(iOS 16.2, *)
struct LockScreenView: View {
    let state: EventCountdownAttributes.ContentState
    let isStale: Bool

    private var directionsURL: URL? { Self.mapsURL(for: state) }

    /// Google Maps when installed, otherwise Apple Maps (which iOS routes to the
    /// user's default navigation app where that setting exists).
    static func mapsURL(for state: EventCountdownAttributes.ContentState) -> URL? {
        var dest: String
        if let lat = state.lat, let lng = state.lng, lat != 0 || lng != 0 {
            dest = "\(lat),\(lng)"
        } else {
            let q = state.address ?? state.location ?? ""
            guard !q.isEmpty,
                  let e = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return nil }
            dest = e
        }
        let base = state.hasGoogleMaps ? "comgooglemaps://?directionsmode=driving&daddr=" : "https://maps.apple.com/?daddr="
        // Live Activity links to another app's scheme end up opening this app instead, so
        // wrap the maps URL in our own scheme; AppDelegate unwraps it and opens Maps.
        guard let wrapped = (base + dest).addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
        return URL(string: "merrymakin://directions?u=" + wrapped)
    }

    private var subtitle: String {
        var parts: [String] = []
        let h = state.hostNames
        if h.count == 1 { parts.append(h[0]) }
        else if h.count > 1 {
            parts.append(h.dropLast().joined(separator: ", ") + " and " + h[h.count - 1])
        }
        if let g = state.goingCount, g > 0 { parts.append("\(g) going") }
        return parts.joined(separator: " • ")
    }

    private func nonEmpty(_ s: String?) -> String? {
        guard let s = s?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
        return s
    }

    /// Venue name, else the free-text location, else the address itself.
    private var placeTitle: String {
        nonEmpty(state.locationName) ?? nonEmpty(state.location) ?? nonEmpty(state.address) ?? ""
    }

    /// Address under the title, unless it would just repeat it.
    private var placeSubtitle: String? {
        guard let a = nonEmpty(state.address), a != placeTitle else { return nil }
        return a
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Group {
                    if let logo = logoImage {
                        Image(uiImage: logo).resizable().scaledToFit()
                    } else {
                        Image(systemName: "party.popper.fill").foregroundColor(brand)
                    }
                }
                .frame(width: 22, height: 22).clipShape(RoundedRectangle(cornerRadius: 6))
                Text("MerryMakin • \(state.startDate, format: .dateTime.hour().minute())")
                    .font(.system(size: 13, weight: .medium)).foregroundColor(.white.opacity(0.8))
                Spacer()
                StatusBadge(state: state, isStale: isStale)
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(state.eventName).font(.system(size: 19, weight: .bold))
                        .lineLimit(2).foregroundColor(.white)
                    if !subtitle.isEmpty {
                        HStack(spacing: 6) {
                            HStack(spacing: -6) {
                                ForEach(Array(state.hostInitials.prefix(2).enumerated()), id: \.offset) { i, ini in
                                    HostAvatar(initials: ini,
                                               photo: i < state.hostPhotos.count ? state.hostPhotos[i] : nil)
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
                placeRow
            }
        }
    }

    private var placeRow: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(mapsBlue.opacity(0.2)).frame(width: 30, height: 30)
                Image(systemName: "mappin.and.ellipse").font(.system(size: 14, weight: .semibold))
                    .foregroundColor(mapsBlue)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(placeTitle).font(.system(size: 14, weight: .semibold))
                    .lineLimit(1).foregroundColor(.white)
                if let sub = placeSubtitle {
                    Text(sub).font(.system(size: 12)).lineLimit(1)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            Spacer(minLength: 8)
            if let url = directionsURL {
                // Only the button is tappable; the rest of the card just opens the app.
                Link(destination: url) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Directions").font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(Capsule().fill(mapsBlue))
                }
            }
        }
    }
}

/// Merrymakin logo for the Dynamic Island.
@available(iOS 16.2, *)
struct IslandIcon: View {
    let size: CGFloat
    var body: some View {
        if let logo = logoImage {
            Image(uiImage: logo).resizable().scaledToFit()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.25))
        } else {
            Image(systemName: "party.popper.fill").foregroundColor(brand)
        }
    }
}

@available(iOS 16.2, *)
struct HostAvatar: View {
    let initials: String
    let photo: Data?
    var body: some View {
        Group {
            if let d = photo, !d.isEmpty, let ui = UIImage(data: d) {
                Image(uiImage: ui).resizable().scaledToFill()
            } else {
                Text(initials).font(.system(size: 8, weight: .bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity).background(brand)
            }
        }
        .frame(width: 18, height: 18).clipShape(Circle())
        .overlay(Circle().stroke(Color.black.opacity(0.6), lineWidth: 1.5))
    }
}

@available(iOS 16.2, *)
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
@available(iOS 16.2, *)
struct StatusBadge: View {
    let state: EventCountdownAttributes.ContentState
    let isStale: Bool
    var body: some View {
        switch EventPhase.of(state, isStale: isStale) {
        case .upcoming:
            Text(timerInterval: Date()...state.startDate, countsDown: true)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(0.85)).multilineTextAlignment(.trailing)
                .frame(maxWidth: 80)
        case .live:
            LivePill(compact: false)
        case .ended:
            Text("ENDED")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(0.6))
        }
    }
}
