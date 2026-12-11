//
//  StarSelectionPurposeTests.swift
//  WahjTests
//
//  The star screen: onboarding still requires the first habit; choosing the next star
//  (after unlocking one in My Sky) never forces a new habit, and offers one as an option.
//

import Testing
@testable import Wahj

struct StarSelectionPurposeTests {
    @Test func onboardingStillRequiresTheFirstHabit() {
        #expect(StarSelectionPurpose.onboarding.mainAction == .addHabit)
        #expect(!StarSelectionPurpose.onboarding.offersOptionalHabit)
    }

    @Test func choosingTheNextStarNeedsNoNewHabit() {
        #expect(StarSelectionPurpose.nextStar.mainAction == .done)
        #expect(StarSelectionPurpose.nextStar.offersOptionalHabit)
    }

    // The screen's default stays onboarding, so the onboarding flow is unchanged.
    @Test @MainActor func theScreenDefaultsToOnboarding() {
        #expect(StarSelectionView().purpose == .onboarding)
    }
}
