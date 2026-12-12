//
//  Phase4VisualTests.swift
//  WahjTests
//
//  Phase 4 (source checks): Najima moves along her orbit everywhere the orbit design appears
//  (it's built into StarOrbit), the step indicator is a small constellation, and the missed-day
//  screen uses the shared orbit. (The guidance redesign is paused by Lamis, 2026-12-11.)
//

import Foundation
import Testing
@testable import Wahj

struct Phase4VisualTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // The motion lives in StarOrbit, so every Najima-in-orbit place gets it, with Reduce Motion respected.
    @Test func najimaMovesAlongHerOrbitEverywhere() throws {
        let orbit = try source("Wahj/SpaceBackground.swift")
        #expect(orbit.contains(".offset(reduceMotion ? .zero : centerOffset(planetAngle))"))
        for file in ["Wahj/ContentView.swift", "Lamis/GuidedOnboarding.swift", "Lamis/OnboardingFinish.swift",
                     "Lamis/MissedHabitView.swift"] {
            #expect(try source(file).contains("StarOrbit {"), "\(file) doesn't use the shared orbit")
        }
        // The name step's sleeping Najima is now inside the orbit, not beside it.
        #expect(try !source("Lamis/GuidedOnboarding.swift").contains("StarOrbit().scaleEffect(0.75)"))
    }

    @Test func stepIndicatorIsASmallConstellation() throws {
        let progress = try source("Lamis/OnboardingProgress.swift")
        #expect(progress.contains("Image(systemName: \"sparkle\")"))
        #expect(!progress.contains("star.fill"))
    }

    // Missed habits as clouded stars (never pink or red), Najima in the shared orbit.
    @Test func missedDayUsesTheSharedOrbitAndCloudedStars() throws {
        let missed = try source("Lamis/MissedHabitView.swift")
        #expect(missed.contains("AnimatedStar(imageName: \"sad_star\", size: 190)"))
        #expect(!missed.contains("OrbitRings(rotation: rotation)"))
        #expect(!missed.contains(".foregroundStyle(Theme.pink)\n                            .multilineTextAlignment(.center)"))
    }

    // Najima's word on Home, with Arabic number agreement and an English version.
    @Test func habitsLeftWording() {
        #expect(habitsLeftText(0, arabic: true) == "خلصت عادات اليوم")
        #expect(habitsLeftText(1, arabic: true) == "باقي لك عادة")
        #expect(habitsLeftText(2, arabic: true) == "باقي لك عادتين")
        #expect(habitsLeftText(3, arabic: true) == "باقي لك ٣ عادات")
        #expect(habitsLeftText(11, arabic: true) == "باقي لك ١١ عادة")
        #expect(habitsLeftText(1, arabic: false) == "1 habit left")
        #expect(habitsLeftText(4, arabic: false) == "4 habits left")
    }

    // The day's star on Home's week row: display only, read from that day's habits.
    @Test func dayStarStates() {
        #expect(DayStarState(done: 3, total: 3, isFuture: false) == .full)
        #expect(DayStarState(done: 1, total: 3, isFuture: false) == .half)
        #expect(DayStarState(done: 0, total: 3, isFuture: false) == .empty)
        #expect(DayStarState(done: 0, total: 0, isFuture: false) == .none)
        #expect(DayStarState(done: 0, total: 2, isFuture: true) == .none)
    }

    // Pink is gone: the accent Color Set is Khuzama (#744793 light, #C6A7E6 dark), and Home's
    // selected day uses it instead of the bright cream.
    @Test func khuzamaReplacesPink() throws {
        let pink = try source("Wahj/Assets.xcassets/ThemePink.colorset/Contents.json")
        #expect(pink.contains("\"red\": \"0x74\"") && pink.contains("\"green\": \"0x47\"") && pink.contains("\"blue\": \"0x93\""))
        #expect(pink.contains("\"red\": \"0xC6\"") && pink.contains("\"green\": \"0xA7\""))
        let week = try source("Lujain/WeekDaysView.swift")
        #expect(week.contains(".background(selectedDayID == day.id ? AppTheme.accent : Theme.card.opacity(0.8))"))
        #expect(!week.contains("? AppTheme.points"))
    }
}
