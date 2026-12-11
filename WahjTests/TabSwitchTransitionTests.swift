//
//  TabSwitchTransitionTests.swift
//  WahjTests
//
//  Switching tabs: the pages drift about 20 points, toward the tapped tab's side, mirrored
//  between Arabic (right to left) and English (left to right); a fade only with Reduce Motion.
//

import Testing
import CoreGraphics
@testable import Wahj

struct TabSwitchTransitionTests {
    // Tabs in bar order: 0 Home, 1 My Habits, 2 My Sky, 3 Friends.

    @Test func arabicLaterTabComesFromTheLeft() {
        // In Arabic the bar runs right to left, so a later tab sits to the left.
        let o = TabSwitch.offsets(from: 0, to: 1, rightToLeft: true, reduceMotion: false)
        #expect(o.arrival == -20)     // the new page arrives from the left
        #expect(o.departure == 20)    // the old page leaves to the right
    }

    @Test func arabicEarlierTabComesFromTheRight() {
        let o = TabSwitch.offsets(from: 3, to: 1, rightToLeft: true, reduceMotion: false)
        #expect(o.arrival == 20)
        #expect(o.departure == -20)
    }

    @Test func englishIsTheMirrorImage() {
        let later = TabSwitch.offsets(from: 0, to: 2, rightToLeft: false, reduceMotion: false)
        #expect(later.arrival == 20)
        #expect(later.departure == -20)
        let earlier = TabSwitch.offsets(from: 2, to: 0, rightToLeft: false, reduceMotion: false)
        #expect(earlier.arrival == -20)
        #expect(earlier.departure == 20)
    }

    @Test func driftIsAboutTwentyPointsWhateverTheDistance() {
        // Home to Friends (three tabs away) drifts the same short distance as a neighbor.
        let far = TabSwitch.offsets(from: 0, to: 3, rightToLeft: true, reduceMotion: false)
        #expect(abs(far.arrival) == 20)
        #expect(abs(far.departure) == 20)
    }

    @Test func reduceMotionIsAFadeOnly() {
        let o = TabSwitch.offsets(from: 0, to: 3, rightToLeft: true, reduceMotion: true)
        #expect(o.arrival == 0)
        #expect(o.departure == 0)
    }

    @Test func theSameTabDoesNotMove() {
        let o = TabSwitch.offsets(from: 2, to: 2, rightToLeft: false, reduceMotion: false)
        #expect(o.arrival == 0)
        #expect(o.departure == 0)
    }
}
