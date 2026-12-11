//
//  GuidedOnboardingTests.swift
//  WahjTests
//
//  Phase 3 Stage B: the guided onboarding's steps (and the replay from Settings), and the
//  first-habit suggestions.
//

import Testing
@testable import Wahj

struct GuidedOnboardingTests {
    @Test func firstRunGoesWelcomeThemeNameFirstStarThenTheStarScreen() {
        #expect(OnboardingMode.firstRun.steps == [.welcome, .theme, .name, .firstStar])
        // The star screen is the last step of the progress indicator.
        #expect(OnboardingMode.firstRun.totalSteps == 5)
    }

    // The replay changes nothing: no theme or name steps.
    @Test func replayShowsOnlyTheIntroSteps() {
        #expect(OnboardingMode.replay.steps == [.welcome, .firstStar])
        #expect(OnboardingMode.replay.totalSteps == 2)
    }

    @Test func suggestionsUseAddHabitIconsAndDistinctNames() {
        let addHabitIcons: Set<String> = ["book", "waterbottle", "figure.walk", "heart", "clock",
                                          "figure.run", "dumbbell", "fork.knife", "bed.double", "moon.stars",
                                          "pencil", "leaf", "pills", "music.note", "hands.sparkles"]
        let all = HabitSuggestions.all
        #expect(!all.isEmpty)
        #expect(all.allSatisfy { addHabitIcons.contains($0.icon) })
        #expect(Set(all.map(\.title)).count == all.count)
        #expect(Set(all.map(\.icon)).count == all.count)
    }
}
