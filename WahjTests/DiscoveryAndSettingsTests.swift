//
//  DiscoveryAndSettingsTests.swift
//  WahjTests
//
//  Phase 3 and 4 (source checks): the original onboarding is back with the constellation step
//  indicator, the two tips never show together, and Settings has four sections, each with a
//  one-line explanation, including contact and terms.
//

import Foundation
import Testing
@testable import Wahj

struct DiscoveryAndSettingsTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // The original first-time flow is back (Lamis, 2026-12-12): the app opens OnboardingView, the
    // welcome pages use the constellation step indicator instead of dots, and the first habit
    // ends with the saved message (no finishing moment, no guided onboarding).
    @Test func theOriginalOnboardingIsBackWithTheConstellationIndicator() throws {
        let signedIn = try source("Wahj/SignedInRootView.swift")
        #expect(signedIn.contains("OnboardingView()"))
        #expect(!signedIn.contains("GuidedOnboardingView()"))
        let welcome = try source("Wahj/WelcomeView.swift")
        #expect(welcome.contains("OnboardingProgress(current: page, total: pageCount)"))
        #expect(!welcome.contains("pageDots"))
        let add = try source("Wahj/AddHabitView.swift")
        #expect(!add.contains("onboardingFirstHabit"))
        #expect(try !source("Lamis/RootView.swift").contains("OnboardingFinishView"))
    }

    @Test func theTabBarTipWaitsForTheAddHabitTip() throws {
        let tips = try source("Lamis/WahjTips.swift")
        #expect(tips.contains("#Rule(Self.$usedAddHabit) { $0 == true }"))
        let habits = try source("Lamis/LamisView.swift")
        #expect(habits.contains("WahjTips.usedAddHabit()"))
    }

    // Seen on a device: the tab bar tip showed on top of the open Add Habit sheet. It is now
    // unlocked only when the sheet closes, and tapping + no longer unlocks it.
    @Test func theTabBarTipWaitsUntilTheAddHabitSheetCloses() throws {
        let tips = try source("Lamis/WahjTips.swift")
        let used = try #require(tips.range(of: "static func usedAddHabit()"))
        let closed = try #require(tips.range(of: "static func closedAddHabit()"))
        #expect(!tips[used.upperBound..<closed.lowerBound].contains("TabsTip.usedAddHabit = true"))
        #expect(tips[closed.upperBound...].contains("TabsTip.usedAddHabit = true"))
        let habits = try source("Lamis/LamisView.swift")
        #expect(habits.contains(".sheet(isPresented: $isAddingHabit, onDismiss: WahjTips.closedAddHabit)"))
    }

    // «ابدأ رحلتك» only for the very first habit; «أضف عادة» after that; «حفظ» when editing.
    @Test func startYourJourneyOnlyForTheFirstHabit() throws {
        let add = try source("Wahj/AddHabitView.swift")
        #expect(add.contains("Text(saveButtonTitle)"))
        #expect(add.contains("""
                return (isFirstHabit ?? store.habits.isEmpty)
                    ? byGender(male: String(localized: "ابدأ رحلتك"), female: String(localized: "ابدئي رحلتك"))
                    : byGender(male: String(localized: "أضف عادة"), female: String(localized: "أضيفي عادة"))
        """))
        #expect(add.contains(".onAppear { isFirstHabit = store.habits.isEmpty }"))
    }

    // Measured on a device-size simulator (2026-12-11): the last rows of Home and My Habits stayed
    // behind the floating tab bar, because its safe-area inset doesn't reach inside a
    // NavigationStack. RootView gives every page's scroll content the bar's measured height
    // (plus a gap) as a bottom margin; none on My Star or while a pushed screen hides the bar.
    @Test func scrollContentClearsTheFloatingTabBar() throws {
        let root = try source("Lamis/RootView.swift")
        #expect(root.contains(".contentMargins(.bottom, tabBarClearance, for: .scrollContent)"))
        #expect(root.contains(".onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tabBarHeight = $0 }"))
        #expect(root.contains("guard !tabBarHidden, selectedTab != 2 else { return 0 }"))
        // Sheets and covers opened from a page inherit the room; the ones that scroll reset it.
        for file in ["Wahj/AddHabitView.swift", "Lamis/GuidedOnboarding.swift"] {
            #expect(try source(file).contains(".withoutTabBarRoom()"), "\(file) keeps the tab bar room")
        }
    }

    // Both horizontal rows in Add Habit (ideas and icons) run to the screen edge the same way.
    @Test func addHabitRowsShareTheEdgeTreatment() throws {
        let add = try source("Wahj/AddHabitView.swift")
        #expect(add.components(separatedBy: ".contentMargins(.horizontal, 22, for: .scrollContent)").count - 1 == 2)
        #expect(add.components(separatedBy: ".padding(.horizontal, -22)").count - 1 == 2)
    }

    @Test func settingsHasFourExplainedSectionsWithReplayContactAndTerms() throws {
        let settings = try source("Lamis/SettingsView.swift")
        #expect(settings.components(separatedBy: "section(title:").count - 1 == 4)
        // «شوف التعريف مرة ثانية» replays the ORIGINAL intro (Lamis, 2026-12-12), never the guided
        // onboarding; the replay closes back to Settings and doesn't go on to the star screen.
        #expect(settings.contains("شوف التعريف مرة ثانية"))
        #expect(settings.contains("WelcomeView { isReplayingIntro = false }"))
        #expect(!settings.contains("GuidedOnboardingView(mode: .replay)"))
        let welcome = try source("Wahj/WelcomeView.swift")
        #expect(welcome.contains("if let onFinishReplay {\n            onFinishReplay()"))
        // Contact opens the mail composer (no address on the row); privacy and terms are pages
        // inside Wahj (Lamis/LegalPages.swift), never an outside website.
        #expect(settings.contains("components.scheme = \"mailto\""))
        #expect(settings.contains("LegalPageView(document: .privacy)"))
        #expect(settings.contains("LegalPageView(document: .terms)"))
        #expect(!settings.contains("stdeula"))
    }
}
