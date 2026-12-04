//
//  ShootingStar.swift
//  Wahj
//
//  Now and then (the first 15–30 s after opening, then every 1–2 minutes, at random) one small meteor crosses the background
//  through that screen's own lane (MeteorLane: Home, My Habits, Friends, onboarding; other
//  screens have none): a bright, softly glowing head and one smooth, tapered trail that fades.
//
//  One app-wide clock (MeteorClock) decides when a meteor flies, so changing screens
//  doesn't restart the wait, and only the background on top (the most recently shown
//  one) draws it, so there's never more than one. It's drawn frame by frame only during
//  the ~1.8 s flight (no work in between), never takes touches, and is off with Reduce Motion.
//

import SwiftUI

// Where the meteor may cross on a screen: a short path through that screen's empty space,
// as fractions of the screen (x from the left, y from the top), set for English and mirrored
// in Arabic where the screen is mirrored. A screen without a lane shows no meteor.
struct MeteorLane: Equatable {
    let from: CGPoint
    let to: CGPoint
    var mirrored = true

    // Approved lanes (the rest of the app has none).
    static let onboardingLook = MeteorLane(from: CGPoint(x: 0.82, y: 0.715), to: CGPoint(x: 0.30, y: 0.78), mirrored: false)
    static let home = MeteorLane(from: CGPoint(x: 0.93, y: 0.175), to: CGPoint(x: 0.55, y: 0.205))
    static let myHabits = MeteorLane(from: CGPoint(x: 0.84, y: 0.098), to: CGPoint(x: 0.52, y: 0.125))
    static let friendsStart = MeteorLane(from: CGPoint(x: 0.93, y: 0.102), to: CGPoint(x: 0.62, y: 0.122))

    // The path for the app's language (Arabic mirrors left and right).
    func path(rightToLeft: Bool) -> (from: CGPoint, to: CGPoint) {
        guard mirrored, rightToLeft else { return (from, to) }
        return (CGPoint(x: 1 - from.x, y: from.y), CGPoint(x: 1 - to.x, y: to.y))
    }
}

extension EnvironmentValues {
    // Set by each screen on its background (nil: no meteor on that screen).
    @Entry var meteorLane: MeteorLane? = nil
}

// When the next meteor flies, and which background shows it.
@Observable
final class MeteorClock {
    static let shared = MeteorClock()

    struct Flight: Equatable {
        let id = UUID()
        let start: Date
        let from: CGPoint          // fractions of the screen
        let to: CGPoint
    }

    private(set) var flight: Flight?
    // Backgrounds on screen, the most recently shown last, each with its screen's lane.
    @ObservationIgnored private var viewers: [(id: UUID, lane: MeteorLane?)] = []
    @ObservationIgnored private var loop: Task<Void, Never>?
    @ObservationIgnored private var flights = 0

    static let duration: TimeInterval = 1.8

    // The background on top (shown last) draws the meteor.
    func isTop(_ id: UUID) -> Bool { viewers.last?.id == id }

    func appear(_ id: UUID, lane: MeteorLane?) {
        viewers.removeAll { $0.id == id }
        viewers.append((id, lane))
        startIfNeeded()
    }

    func disappear(_ id: UUID) {
        viewers.removeAll { $0.id == id }
    }

    private func startIfNeeded() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Self.nextWait(first: self?.flights == 0)))
                guard let self, !Task.isCancelled else { return }
                // Only when the screen on top has a lane (screens without one show no meteor).
                guard let lane = self.viewers.last?.lane else { continue }
                self.launch(lane)
                self.flights += 1
                try? await Task.sleep(for: .seconds(Self.duration + 0.2))
                self.flight = nil
            }
        }
    }

    // The first one 15–30 s after opening, then every 1–2 minutes (was 30–60 s, then 2–4 min:
    // too rare to notice). Debug builds launched with -WahjMeteorDemo fly every 3 seconds.
    static let firstWait: ClosedRange<Double> = 15...30
    static let laterWait: ClosedRange<Double> = 60...120

    static func nextWait(first: Bool) -> Double {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-WahjMeteorDemo") { return 3 }
        #endif
        return Double.random(in: first ? firstWait : laterWait)
    }

    private func launch(_ lane: MeteorLane) {
        let path = lane.path(rightToLeft: AppLanguage.current.layoutDirection == .rightToLeft)
        flight = Flight(start: .now, from: path.from, to: path.to)
    }
}

struct ShootingStar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.meteorLane) private var lane
    @State private var id = UUID()
    private let clock = MeteorClock.shared

    var body: some View {
        Group {
            if !reduceMotion, let flight = clock.flight, clock.isTop(id) {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        draw(flight, at: timeline.date, in: &context, size: size)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { clock.appear(id, lane: lane) }
        .onChange(of: lane) { _, newLane in clock.appear(id, lane: newLane) }
        .onDisappear { clock.disappear(id) }
    }

    private func draw(_ flight: MeteorClock.Flight, at date: Date,
                      in context: inout GraphicsContext, size: CGSize) {
        let t = min(max(date.timeIntervalSince(flight.start) / MeteorClock.duration, 0), 1)
        let from = CGPoint(x: flight.from.x * size.width, y: flight.from.y * size.height)
        let to = CGPoint(x: flight.to.x * size.width, y: flight.to.y * size.height)
        Self.drawMeteor(from: from, to: to, progress: t,
                        trailLength: Self.trailLength(from: from, to: to),
                        tint: Self.tint(for: colorScheme), in: &context)
    }

    // The lanes are short, so the trail is too (at most 60% of the path, up to the usual
    // 150 pt): it never reaches back over the button or text at the start of the lane.
    static func trailLength(from: CGPoint, to: CGPoint) -> Double {
        let length = Double(hypot(to.x - from.x, to.y - from.y))
        return min(150, length * 0.6)
    }

    // White on the dark sky; in light mode a soft lilac (white is almost invisible on the
    // light backgrounds). Same size, shape and movement in both.
    static let lilac = Color(red: 0.62, green: 0.44, blue: 0.80)
    static func tint(for scheme: ColorScheme) -> Color { scheme == .light ? lilac : .white }

    // The one meteor look of Wahj (also used by My Sky's distant shooting stars), at
    // `progress` 0...1 of its flight from `from` to `to`. `trailLength` is the longest trail.
    static func drawMeteor(from: CGPoint, to: CGPoint, progress t: Double,
                           trailLength: Double = 150, tint: Color = .white,
                           in context: inout GraphicsContext) {
        guard t >= 0, t < 1 else { return }
        // Eases in a little, like a meteor catching light.
        let travel = t * t * (3 - 2 * t)
        let head = CGPoint(x: from.x + (to.x - from.x) * travel, y: from.y + (to.y - from.y) * travel)

        let dx = to.x - from.x, dy = to.y - from.y
        let length = max(sqrt(dx * dx + dy * dy), 1)
        let dir = CGPoint(x: dx / length, y: dy / length)
        let normal = CGPoint(x: -dir.y, y: dir.x)

        // Fades in quickly, then out over the last third; the trail grows then shrinks.
        let alpha = t < 0.12 ? t / 0.12 : (t > 0.65 ? (1 - t) / 0.35 : 1)
        let trail = trailLength * min(1, t / 0.35) * (0.6 + 0.4 * alpha)
        let tail = CGPoint(x: head.x - dir.x * trail, y: head.y - dir.y * trail)

        // One smooth tapered trail: widest at the head, a point at the tail.
        let width: CGFloat = 2.0
        var path = Path()
        path.move(to: CGPoint(x: head.x + normal.x * width, y: head.y + normal.y * width))
        path.addLine(to: tail)
        path.addLine(to: CGPoint(x: head.x - normal.x * width, y: head.y - normal.y * width))
        path.closeSubpath()
        let fade = Gradient(colors: [tint.opacity(0), tint.opacity(0.85 * alpha)])
        context.fill(path, with: .linearGradient(fade, startPoint: tail, endPoint: head))

        // The head: a soft glow, then a small bright core.
        var glow = context
        glow.addFilter(.blur(radius: 5))
        glow.fill(Path(ellipseIn: CGRect(x: head.x - 5, y: head.y - 5, width: 10, height: 10)),
                  with: .color(tint.opacity(0.6 * alpha)))
        context.fill(Path(ellipseIn: CGRect(x: head.x - 2, y: head.y - 2, width: 4, height: 4)),
                     with: .color(tint.opacity(alpha)))
    }
}

#Preview {
    ZStack {
        SpaceBackground()
    }
}
