//
//  OnboardingProgress.swift
//  Wahj
//
//  The guided onboarding's progress (Lamis/GuidedOnboarding.swift and the star screen): a small
//  constellation, one star per step, in the same star language as Suhail and the lit
//  constellations (cream sparkles with a warm glow, joined by soft cream lines; the part still
//  to come is a faint dashed line). Phase 4, approved 2026-12-11 (Lamis/StepIndicatorReference.swift
//  was the preview). Follows the layout direction (right to left in Arabic).
//    - done steps: lit sparkles joined by a glowing line
//    - current step: a slightly larger sparkle with a slow twinkle (no orbit, no Najima)
//    - coming steps: small dim points
//    - moving forward draws the line to the next star, then the star lights up
//    - Reduce Motion: no twinkle and no drawing; the state just changes
//

import SwiftUI

struct OnboardingProgress: View {
    let current: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    // Dark: the same cream and glow as the lit constellation stars (Lujain/starcompleteth.swift).
    // Light: a deeper gold, since cream disappears on the light background.
    private var starCream: Color {
        colorScheme == .dark ? Color(red: 1, green: 0.92, blue: 0.6) : Color(red: 0.86, green: 0.62, blue: 0.16)
    }
    private var lineCream: Color {
        colorScheme == .dark ? Color(red: 1, green: 0.93, blue: 0.75) : Color(red: 0.86, green: 0.66, blue: 0.3)
    }

    // A gentle, uneven rise and fall so it reads as a constellation, not a row of dots.
    private let lifts: [CGFloat] = [2, -9, 5, -6, 7, -3, 4]
    // Slightly different star sizes; the last step (the destination) is the largest.
    private let sizes: [CGFloat] = [15, 12, 16, 13, 14, 12, 15]

    private let spacing: CGFloat = 46
    private let height: CGFloat = 40

    // How far the line toward the current star has been drawn (0 to 1).
    @State private var reach: CGFloat = 1
    @State private var shownCurrent: Int

    init(current: Int, total: Int) {
        self.current = current
        self.total = total
        _shownCurrent = State(initialValue: current)
    }

    private func point(_ i: Int) -> CGPoint {
        CGPoint(x: CGFloat(i) * spacing + spacing / 2, y: height / 2 + lifts[i % lifts.count])
    }

    private func size(_ i: Int) -> CGFloat {
        i == total - 1 ? 18 : sizes[i % sizes.count]
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            lines
            ForEach(0..<total, id: \.self) { i in
                star(i)
                    .position(point(i))
            }
        }
        .frame(width: spacing * CGFloat(total), height: height)
        .onChange(of: current) { _, newValue in
            advance(to: newValue)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "الخطوة \(arabicNumber(current + 1)) من \(arabicNumber(total))"))
    }

    // Forward: draw the line first, then light the star. Backward: just change.
    private func advance(to newValue: Int) {
        guard !reduceMotion, newValue == shownCurrent + 1 else {
            shownCurrent = newValue
            reach = 1
            return
        }
        reach = 0
        withAnimation(.easeInOut(duration: 0.45)) {
            reach = 1
        } completion: {
            withAnimation(.spring(duration: 0.4, bounce: 0.35)) {
                shownCurrent = newValue
            }
        }
    }

    // MARK: Lines

    private var lines: some View {
        ZStack(alignment: .topLeading) {
            // The whole path, faint and dashed: the constellation still to be lit.
            Path { path in
                path.move(to: point(0))
                for i in 1..<max(total, 1) { path.addLine(to: point(i)) }
            }
            .stroke(AppTheme.orbit.opacity(0.7), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [2, 4]))

            // The lit part, up to the current star (the newest segment draws in).
            ForEach(0..<max(total - 1, 0), id: \.self) { i in
                let target = i + 1
                let isDrawing = target == current && target > shownCurrent
                if target <= shownCurrent || isDrawing {
                    ProgressSegment(from: point(i), to: point(target))
                        .trim(from: 0, to: isDrawing ? reach : 1)
                        .stroke(lineCream, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                        .shadow(color: .yellow.opacity(0.45), radius: 3)
                }
            }
        }
        .frame(width: spacing * CGFloat(total), height: height, alignment: .topLeading)
    }

    // MARK: Stars

    @ViewBuilder
    private func star(_ i: Int) -> some View {
        if i < shownCurrent {
            Image(systemName: "sparkle")
                .font(.system(size: size(i), weight: .bold))
                .foregroundStyle(starCream)
                .shadow(color: .yellow.opacity(0.7), radius: 4)
        } else if i == shownCurrent {
            CurrentStepSparkle(size: size(i) + 5, color: starCream, still: reduceMotion)
                .transition(.scale.combined(with: .opacity))
        } else {
            Circle()
                .fill(AppTheme.textSecondary.opacity(0.55))
                .frame(width: 4, height: 4)
        }
    }
}

// The current step: a slow, soft twinkle (about 2.6 s), like the lit constellation stars.
private struct CurrentStepSparkle: View {
    let size: CGFloat
    let color: Color
    let still: Bool

    var body: some View {
        TimelineView(.animation(paused: still)) { timeline in
            let t = still ? 0 : timeline.date.timeIntervalSinceReferenceDate
            let pulse = still ? 0.5 : 0.5 - 0.5 * cos(t * 2 * .pi / 2.6)
            Image(systemName: "sparkle")
                .font(.system(size: size, weight: .bold))
                .foregroundStyle(color)
                .shadow(color: .yellow.opacity(0.55 + 0.35 * pulse), radius: 5 + 5 * pulse)
                .shadow(color: .yellow.opacity(0.25 + 0.2 * pulse), radius: 12)
                .scaleEffect(0.94 + 0.1 * pulse)
        }
    }
}

private struct ProgressSegment: Shape {
    let from: CGPoint
    let to: CGPoint

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: from)
            path.addLine(to: to)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ForEach(0..<5, id: \.self) { step in
            OnboardingProgress(current: step, total: 5)
        }
    }
    .padding()
    .background(AppTheme.background)
    .environment(\.layoutDirection, .rightToLeft)
    .preferredColorScheme(.light)
}
