//
//  NavyRemovalTests.swift
//  WahjTests
//
//  Phase 4: the Navy theme was removed (decided by Lamis on 2026-12-11). Only Purple is left,
//  a saved or synced "navy" from an earlier build reads as Purple, and no screen offers a color
//  theme choice any more (onboarding and Settings choose dark or light instead).
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct NavyRemovalTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    @Test func onlyPurpleIsLeft() {
        #expect(ColorTheme.allCases == [.purple])
        #expect(ColorTheme.purple.assetPrefix == "Theme")
        #expect(ColorTheme(rawValue: "navy") == nil)
    }

    // A "navy" saved by an earlier build (or arriving in the iCloud profile) opens in Purple.
    @Test func aSavedNavyReadsAsPurple() {
        let defaults = UserDefaults.standard
        let saved = defaults.string(forKey: ColorTheme.storageKey)
        defer { defaults.set(saved, forKey: ColorTheme.storageKey) }
        defaults.set("navy", forKey: ColorTheme.storageKey)
        #expect(ColorTheme.current == .purple)
    }

    @Test func noScreenOffersAColorTheme() throws {
        let onboarding = try source("Lamis/GuidedOnboarding.swift")
        #expect(onboarding.contains("AppearancePreviewCard(option: option, isSelected: appearance == option"))
        #expect(!onboarding.contains("ColorTheme.allCases"))
        let settings = try source("Lamis/SettingsView.swift")
        #expect(!settings.contains("ColorTheme.allCases"))
        #expect(!settings.contains("ColorThemeCard"))
        #expect(!settings.contains("navy"))
    }
}
