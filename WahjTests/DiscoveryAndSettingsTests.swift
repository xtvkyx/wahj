//
//  DiscoveryAndSettingsTests.swift
//  WahjTests
//
//  Phase 3, Stages C and D (source checks): the first habit in onboarding ends with the finishing
//  moment (later habits keep the saved alert), the two tips never show together, and Settings has
//  four sections, each with a one-line explanation, including the intro replay, contact and terms.
//

import Foundation
import Testing
@testable import Wahj

struct DiscoveryAndSettingsTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    @Test func firstHabitInOnboardingEndsWithTheFinishingMoment() throws {
        let add = try source("Wahj/AddHabitView.swift")
        #expect(add.contains("onboardingFirstHabit = name"))
        #expect(add.contains("if hasCompletedOnboarding {\n                showSavedMessage = true"))
        let root = try source("Lamis/RootView.swift")
        #expect(root.contains("OnboardingFinishView(habitName: onboardingFirstHabit)"))
    }

    @Test func theTabBarTipWaitsForTheAddHabitTip() throws {
        let tips = try source("Lamis/WahjTips.swift")
        #expect(tips.contains("#Rule(Self.$usedAddHabit) { $0 == true }"))
        let habits = try source("Lamis/LamisView.swift")
        #expect(habits.contains("WahjTips.usedAddHabit()"))
    }

    @Test func settingsHasFourExplainedSectionsWithReplayContactAndTerms() throws {
        let settings = try source("Lamis/SettingsView.swift")
        #expect(settings.components(separatedBy: "section(title:").count - 1 == 4)
        #expect(settings.contains("GuidedOnboardingView(mode: .replay)"))
        #expect(settings.contains("mailto:wahj.support@gmail.com"))
        #expect(settings.contains("stdeula"))
    }
}
