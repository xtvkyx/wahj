//
//  TabSwitchTransition.swift
//  Wahj
//
//  Switching tabs (Lamis/RootView.swift): the new page drifts in from the side of its tab
//  while fading in, the old page fades out drifting the other way, and the one tab bar
//  (drawn by RootView) stays still. Direction follows the tab order (Home, My Habits, My Sky,
//  Friends) as the bar shows it: right to left in Arabic, left to right in English.
//  With Reduce Motion it's a fade only.
//
//  Pushed screens (Add Habit, My Sky from Home, the Friends steps) hide the shared bar with
//  `.hidesTabBar()`, as they covered each page's own bar before.
//

import SwiftUI

enum TabSwitch {
    // About 20 points: a short drift, not a full-page slide.
    static let drift: CGFloat = 20
    // The new page arrives in 0.15 s, decelerating, no bounce; the old one leaves a little faster.
    static let arrival = Animation.easeOut(duration: 0.15)
    static let departure = Animation.easeIn(duration: 0.1)

    // Horizontal offsets (screen x, + is right) for the page that arrives and the one that leaves.
    // Going to a later tab, the new page comes from the trailing side (left in Arabic, right in
    // English), as the content moves toward the tab that was tapped.
    static func offsets(from old: Int, to new: Int, rightToLeft: Bool, reduceMotion: Bool)
        -> (arrival: CGFloat, departure: CGFloat) {
        guard !reduceMotion, old != new else { return (0, 0) }
        let towardTrailing: CGFloat = rightToLeft ? -1 : 1
        let side = (new > old ? 1 : -1) * towardTrailing
        return (arrival: side * drift, departure: -side * drift)
    }

    static func transition(arrival: CGFloat, departure: CGFloat) -> AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(x: arrival)).animation(TabSwitch.arrival),
            removal: .opacity.combined(with: .offset(x: departure)).animation(TabSwitch.departure)
        )
    }
}

// A pushed screen says "no tab bar here"; RootView hides the shared bar while it's showing.
struct TabBarHiddenKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    func hidesTabBar(_ hidden: Bool = true) -> some View {
        preference(key: TabBarHiddenKey.self, value: hidden)
    }

    // RootView gives the tab pages' scroll content room for the floating tab bar. Sheets and
    // full-screen covers opened from a page inherit that room, but have no tab bar: they reset it.
    func withoutTabBarRoom() -> some View {
        contentMargins(.bottom, 0, for: .scrollContent)
    }
}
