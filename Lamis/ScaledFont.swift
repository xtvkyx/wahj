//
//  ScaledFont.swift
//  Wahj
//
//  `.scaledFont(size:weight:)` replaces `.font(.system(size:weight:))` where text should follow
//  the person's text size (Dynamic Type). At the standard size (Large) it is exactly the
//  same font: the same point size and weight. At other sizes it grows or shrinks along the
//  curve of the system text style closest to that point size (ScaledMetric).
//

import SwiftUI

struct ScaledFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: Self.textStyle(for: size))
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
    }

    // The system text style whose standard size is closest, so each size scales like
    // the text around it (Large: largeTitle 34, title 28, title2 22, title3 20, body 17,
    // callout 16, subheadline 15, footnote 13, caption 12, caption2 11).
    static func textStyle(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case 31...: return .largeTitle
        case 25..<31: return .title
        case 21..<25: return .title2
        case 19..<21: return .title3
        case 17..<19: return .body
        case 16..<17: return .callout
        case 14..<16: return .subheadline
        case 13..<14: return .footnote
        case 12..<13: return .caption
        default: return .caption2
        }
    }
}

extension View {
    func scaledFont(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        modifier(ScaledFont(size: size, weight: weight))
    }
}
