//
//  OnboardingFinish.swift
//  Wahj
//
//  Phase 3, Stage C: the finishing moment. Saving the first habit in the guided onboarding
//  (Wahj/AddHabitView.swift) leaves its name here; RootView shows this once, then clears it.
//

import SwiftUI

enum OnboardingFinish {
    // Account defaults key: the first habit's name, set when onboarding ends, cleared once shown.
    static let firstHabitKey = "onboardingFirstHabit"
}

struct OnboardingFinishView: View {
    let habitName: String
    let onStart: () -> Void

    @AppStorage("displayName") private var name = ""

    var body: some View {
        ZStack {
            SpaceBackground()

            VStack(spacing: 22) {
                Spacer(minLength: 0)

                StarOrbit {
                    AnimatedStar(imageName: "starWink", size: 190)
                }
                .frame(height: 280)
                .accessibilityHidden(true)

                Text(name.isEmpty ? String(localized: "كذا أنت جاهز") : String(localized: "كذا أنت جاهز يا \(name)"))
                    .font(.title.bold())
                Text(String(localized: "«\(habitName)» صارت في عاداتك، وكل ما سويتها تضوي جزء من نجمتك"))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                Button(action: onStart) {
                    Text("يلا نبدأ")
                        .font(.headline)
                        .foregroundStyle(AppTheme.background)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppTheme.accent, in: Capsule())
                        .compositingGroup()
                        .shadow(color: AppTheme.accentShadow, radius: 0, y: 5)
                }
                .buttonStyle(.plain)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
            .padding(.bottom, 32)
        }
        .foregroundStyle(AppTheme.text)
        .environment(\.layoutDirection, appLayoutDirection)
        .sensoryFeedback(.success, trigger: true)
    }
}
