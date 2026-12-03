//
//  DayCountTextTests.swift
//  WahjTests
//
//  Arabic number agreement for day counts and the streak (no "١ أيام" or "٢ أيام").
//

import Testing
@testable import Wahj

@MainActor
struct DayCountTextTests {
    @Test func arabicDayCounts() {
        #expect(dayCountText(1, arabic: true) == "يوم واحد")
        #expect(dayCountText(2, arabic: true) == "يومين")
        #expect(dayCountText(3, arabic: true) == "٣ أيام")
        #expect(dayCountText(10, arabic: true) == "١٠ أيام")
        #expect(dayCountText(11, arabic: true) == "١١ يوم")
    }

    @Test func arabicStreak() {
        #expect(streakDaysText(0, arabic: true) == "٠ أيام متتالية")
        #expect(streakDaysText(1, arabic: true) == "يوم واحد")
        #expect(streakDaysText(2, arabic: true) == "يومين متتاليين")
        #expect(streakDaysText(5, arabic: true) == "٥ أيام متتالية")
        #expect(streakDaysText(21, arabic: true) == "٢١ يوم متتالي")
    }

    @Test func englishCounts() {
        #expect(dayCountText(1, arabic: false) == "1 day")
        #expect(dayCountText(4, arabic: false) == "4 days")
        #expect(streakDaysText(1, arabic: false) == "1 day in a row")
        #expect(streakDaysText(0, arabic: false) == "0 days in a row")
    }
}
