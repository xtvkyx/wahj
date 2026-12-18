//
//  BottomTabBarAccessibilityTests.swift
//  WahjTests
//
//  Each bottom tab is read by VoiceOver as one button: its title and its position
//  ("١ من ٤" / "1 of 4"), in Arabic and English. (VoiceOver itself needs a device.)
//

import Foundation
import SwiftUI
import Testing
@testable import Wahj

@MainActor
struct BottomTabBarAccessibilityTests {
    private var english: Bundle? {
        Bundle.main.path(forResource: "en", ofType: "lproj").flatMap(Bundle.init(path:))
    }

    @Test func everyTabHasATitleInArabicAndEnglish() throws {
        let english = try #require(english)
        // «سمائي»: the same name as the page the tab opens (Lamis, 2026-12-18).
        let arabicTitles = ["الرئيسية", "عاداتي", "سمائي", "أصدقائي"]
        let tabs = BottomTabBar(selected: .constant(0)).items
        #expect(tabs.count == arabicTitles.count)
        for (tab, arabic) in zip(tabs, arabicTitles) {
            let translation = english.localizedString(forKey: arabic, value: nil, table: nil)
            #expect(tab.title == arabic || tab.title == translation)   // the app's current language
            #expect(translation != arabic)                               // an English title exists
        }
        #expect(english.localizedString(forKey: "الرئيسية", value: nil, table: nil) == "Home")
        #expect(english.localizedString(forKey: "أصدقائي", value: nil, table: nil) == "Friends")
        #expect(english.localizedString(forKey: "سمائي", value: nil, table: nil) == "My Sky")
    }

    @Test func positionIsReadInTheAppsLanguage() throws {
        let english = try #require(english)
        // The English text for "%@ من %@".
        let format = english.localizedString(forKey: "%@ من %@", value: nil, table: nil)
        #expect(String(format: format, "1", "4") == "1 of 4")

        let expected = appUsesArabic ? ["١ من ٤", "٢ من ٤", "٣ من ٤", "٤ من ٤"]
                                     : ["1 of 4", "2 of 4", "3 of 4", "4 of 4"]
        // Ignoring only the invisible direction marks (U+2066–U+2069) iOS may put around the
        // numbers in a localized string; the words and digits are compared exactly.
        let isolates: Set<Character> = ["\u{2066}", "\u{2067}", "\u{2068}", "\u{2069}"]
        let positions = (0..<4).map { String(BottomTabBar.position($0, of: 4).filter { !isolates.contains($0) }) }
        #expect(positions == expected)
    }
}
