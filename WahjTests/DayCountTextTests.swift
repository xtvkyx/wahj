//
//  DayCountTextTests.swift
//  WahjTests
//
//  Arabic number agreement for day counts and the streak (no "١ أيام" or "٢ أيام"). Digits follow the app language.
//

import Testing
@testable import Wahj

@MainActor
struct DayCountTextTests {
    @Test func arabicDayCounts() {
        #expect(dayCountText(1, arabic: true) == "يوم واحد")
        #expect(dayCountText(2, arabic: true) == "يومين")
        #expect(dayCountText(3, arabic: true) == "\(arabicNumber(3)) أيام")
        #expect(dayCountText(10, arabic: true) == "\(arabicNumber(10)) أيام")
        #expect(dayCountText(11, arabic: true) == "\(arabicNumber(11)) يوم")
    }

    @Test func arabicStreak() {
        #expect(streakDaysText(0, arabic: true) == "\(arabicNumber(0)) أيام متتالية")
        #expect(streakDaysText(1, arabic: true) == "يوم واحد")
        #expect(streakDaysText(2, arabic: true) == "يومين متتاليين")
        #expect(streakDaysText(5, arabic: true) == "\(arabicNumber(5)) أيام متتالية")
        #expect(streakDaysText(21, arabic: true) == "\(arabicNumber(21)) يوم متتالي")
    }

    @Test func englishCounts() {
        #expect(dayCountText(1, arabic: false) == "1 day")
        #expect(dayCountText(4, arabic: false) == "4 days")
        #expect(streakDaysText(1, arabic: false) == "1 day in a row")
        #expect(streakDaysText(0, arabic: false) == "0 days in a row")
    }
}
