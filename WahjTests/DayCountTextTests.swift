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

    // The missed-day screen's title follows how many habits were missed (it was always singular).
    @Test func missedHabitsTitleAgrees() {
        #expect(missedHabitsTitle(1, arabic: true) == "افاا فاتتك عادة")
        #expect(missedHabitsTitle(2, arabic: true) == "افاا فاتتك عادتين")
        #expect(missedHabitsTitle(3, arabic: true) == "افاا فاتتك \(arabicNumber(3)) عادات")
        #expect(missedHabitsTitle(11, arabic: true) == "افاا فاتتك \(arabicNumber(11)) عادة")
        #expect(missedHabitsTitle(1, arabic: false) == "Oh no, you missed a habit")
        #expect(missedHabitsTitle(4, arabic: false) == "Oh no, you missed 4 habits")
    }

    // My Sky's line on today's habits agrees with how many are due (it always said «عادات» / "habits").
    @Test func habitsDoneAgrees() {
        #expect(habitsDoneText(0, of: 1, arabic: true) == "أنجزت \(arabicNumber(0)) من عادة وحدة اليوم")
        #expect(habitsDoneText(1, of: 2, arabic: true) == "أنجزت \(arabicNumber(1)) من عادتين اليوم")
        #expect(habitsDoneText(2, of: 3, arabic: true) == "أنجزت \(arabicNumber(2)) من \(arabicNumber(3)) عادات اليوم")
        #expect(habitsDoneText(5, of: 11, arabic: true) == "أنجزت \(arabicNumber(5)) من \(arabicNumber(11)) عادة اليوم")
        #expect(habitsDoneText(0, of: 1, arabic: false) == "You did 0 of 1 habit today")
        #expect(habitsDoneText(1, of: 2, arabic: false) == "You did 1 of 2 habits today")
    }

    @Test func englishCounts() {
        #expect(dayCountText(1, arabic: false) == "1 day")
        #expect(dayCountText(4, arabic: false) == "4 days")
        #expect(streakDaysText(1, arabic: false) == "1 day in a row")
        #expect(streakDaysText(0, arabic: false) == "0 days in a row")
    }
}
