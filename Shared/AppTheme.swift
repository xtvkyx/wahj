//
//  AppTheme.swift
//  Shared
//
//  The one color palette for every screen in Wahj, in light and dark: Purple
//  (Color Sets "Theme…"). The Navy theme was removed in Phase 4.
//  Each color is a Color Set in Wahj/Assets.xcassets with an Any
//  (light) and a Dark value, so SwiftUI picks the right one for the
//  appearance chosen in onboarding or Settings.
//    Dark  = the unified palette (#33203F background, #4B2F5C cards, #C6A7E6 Khuzama accent…)
//  Phase 4 (2026-12-12): the pink accent was replaced by Saudi Khuzama (الخزامى): #744793 in
//  light mode, its light tint #C6A7E6 in dark mode (readable on the night purples, 5.4:1 on
//  cards); the purples stay, and gold stays for stars and rewards. The Color Set keeps its name
//  "Pink" so every screen picks the new accent up without code changes.
//    Light = the team's Figma light colors (Lamis's light mode)
//  Use these names (or Theme's, which point to the same Color Sets) instead of
//  writing Color(red:green:blue:) in a view.
//

import SwiftUI

// Every color comes from the Purple Color Sets (see ColorTheme), in light and dark.
enum AppTheme {
    // MARK: Surfaces

    /// Behind every screen.
    static var background: Color { ColorTheme.color("Bg") }
    /// Cards, rows, the tab bar.
    static var surface: Color { ColorTheme.color("Card") }
    /// Text fields and softer cards.
    static var field: Color { ColorTheme.color("Field") }
    /// The deep "sky": constellation cards, the selected tab.
    static var elevated: Color { ColorTheme.color("Sky") }
    /// Thin borders around cards, rows and fields.
    static var border: Color { ColorTheme.color("Border") }
    /// The orbit lines and dots of the space background.
    static var orbit: Color { ColorTheme.color("Orbit") }

    // MARK: Accent

    /// The accent (Khuzama) for buttons, selection, toggles and active icons.
    static var accent: Color { ColorTheme.color("Pink") }
    /// Text and icons on top of an accent button.
    static var onAccent: Color { ColorTheme.color("OnAccent") }
    /// The solid shadow under accent buttons.
    static var accentShadow: Color { ColorTheme.color("AccentShadow") }
    /// Points and the selected day.
    static var points: Color { ColorTheme.color("Points") }

    // MARK: Text

    /// Main text.
    static var text: Color { ColorTheme.color("Text") }
    /// Secondary text and captions.
    static var textSecondary: Color { ColorTheme.color("TextSecondary") }
    /// Disabled controls keep their color at this opacity.
    static let disabledOpacity = 0.5

    // MARK: On the night-sky cards (constellation cards stay deep in both modes)

    static let onSky = rgb(255, 244, 253)
    static let onSkySecondary = rgb(227, 200, 234)
    static let onSkyAccent = rgb(198, 167, 230)   // light Khuzama (was pink)
    /// Text on an onSkyAccent badge (e.g. "مختارة").
    static let onSkyAccentText = rgb(51, 32, 63)

    // MARK: Light and states

    /// Gold light for stars and achievements.
    static var gold: Color { ColorTheme.color("Gold") }
    /// Soft cream used for completed icons and the selected day.
    static var cream: Color { ColorTheme.color("Cream") }
    /// Errors stay clearly red-pink in both modes.
    static var error: Color { ColorTheme.color("Error") }
    /// Success uses the gold light.
    static var success: Color { gold }

    private static func rgb(_ red: Double, _ green: Double, _ blue: Double) -> Color {
        Color(red: red / 255, green: green / 255, blue: blue / 255)
    }
}

// The reading direction of the app's language: right-to-left in Arabic,
// left-to-right in English. Used where a screen sets the direction itself.
var appLayoutDirection: LayoutDirection {
    appUsesArabic ? .rightToLeft : .leftToRight
}
