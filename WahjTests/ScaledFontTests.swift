//
//  ScaledFontTests.swift
//  WahjTests
//
//  Each fixed text size grows with Dynamic Type like the closest system text style.
//  (At the standard size ScaledMetric returns the size unchanged; that's checked in previews.)
//

import SwiftUI
import Testing
@testable import Wahj

struct ScaledFontTests {
    @Test func everySizeUsedScalesLikeTheClosestTextStyle() {
        let expected: [(CGFloat, Font.TextStyle)] = [
            (28, .title), (26, .title), (24, .title2), (22, .title2), (20, .title3),
            (18, .body), (17, .body), (16, .callout), (15, .subheadline), (14, .subheadline),
            (13, .footnote), (11, .caption2)
        ]
        for (size, style) in expected {
            #expect(ScaledFont.textStyle(for: size) == style, "size \(size)")
        }
    }

    @Test func extremesStillMapToAStyle() {
        #expect(ScaledFont.textStyle(for: 40) == .largeTitle)
        #expect(ScaledFont.textStyle(for: 12) == .caption)
        #expect(ScaledFont.textStyle(for: 8) == .caption2)
    }
}
