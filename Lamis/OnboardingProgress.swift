//
//  OnboardingProgress.swift
//  Wahj
//
//  The guided onboarding's progress (Lamis/GuidedOnboarding.swift): a small constellation at the
//  bottom, one star per step, lit up to the current step. Follows the layout direction (right
//  to left in Arabic). Purple baseline: the theme's accent and border colors.
//

import SwiftUI

struct OnboardingProgress: View {
    let current: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // A gentle up-and-down so the stars read as a constellation, not a row of dots.
    private let lifts: [CGFloat] = [0, -9, 4, -6, 6, -3]

    private func lift(_ i: Int) -> CGFloat { lifts[i % lifts.count] }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<total, id: \.self) { i in
                Image(systemName: i <= current ? "star.fill" : "star")
                    .font(.system(size: i == current ? 18 : 13, weight: .semibold))
                    .foregroundStyle(i <= current ? AppTheme.accent : AppTheme.border)
                    .scaleEffect(i == current ? 1.1 : 1)
                    .offset(y: lift(i))
                    .frame(width: 26, height: 34)
                if i < total - 1 {
                    Capsule()
                        .fill(i < current ? AppTheme.accent.opacity(0.7) : AppTheme.border.opacity(0.6))
                        .frame(maxWidth: 34)
                        .frame(height: 1.5)
                        .offset(y: (lift(i) + lift(i + 1)) / 2)
                }
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.4, bounce: 0.3), value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "الخطوة \(arabicNumber(current + 1)) من \(arabicNumber(total))"))
    }
}
