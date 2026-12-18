//
//  DayCountText.swift
//  Wahj
//
//  Day counts with correct Arabic number agreement (the app's own wording, like the
//  duration wheel): يوم واحد، يومين، ٣ أيام … ١٠ أيام، ١١ يوم. "٢ أيام" or "١ أيام" were wrong.
//  English: 1 day, N days.
//

import Foundation

// "يوم واحد", "يومين", "٣ أيام", "١١ يوم" / "1 day", "3 days"
func dayCountText(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return n == 1 ? "1 day" : "\(n) days" }
    switch n {
    case 1: return "يوم واحد"
    case 2: return "يومين"
    case 3...10: return "\(arabicNumber(n)) أيام"
    default: return "\(arabicNumber(n)) يوم"
    }
}

// The streak on Home, next to the flame (Lamis, 2026-12-18: without «متتالية» / "in a row"):
// "يوم واحد", "يومين", "٣ أيام", "١١ يوم" (0: "٠ أيام") / "1 day", "3 days"
func streakDaysText(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return n == 1 ? "1 day" : "\(n) days" }
    switch n {
    case 1: return "يوم واحد"
    case 2: return "يومين"
    case 0, 3...10: return "\(arabicNumber(n)) أيام"
    default: return "\(arabicNumber(n)) يوم"
    }
}

// A habit's journey on My Habits: "٣ من ٧ أيام", "٥ من ١٤ يوم", "١ من يومين", "٠ من يوم واحد" /
// "3 of 7 days", "0 of 1 day"
func journeyDaysText(_ done: Int, of total: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return "\(done) of \(total) \(total == 1 ? "day" : "days")" }
    let days: String
    switch total {
    case ...1: days = "يوم واحد"
    case 2: days = "يومين"
    case 3...10: days = "\(arabicNumber(total)) أيام"
    default: days = "\(arabicNumber(total)) يوم"
    }
    return "\(arabicNumber(done)) من \(days)"
}

// My Habits' count of all its habits: "لديك عادة واحدة", "لديك عادتين", "لديك ٣ عادات",
// "لديك ١٢ عادة" / "You have 1 habit", "You have 12 habits"
func habitsTotalText(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return "You have \(n) \(n == 1 ? "habit" : "habits")" }
    switch n {
    case 1: return "لديك عادة واحدة"
    case 2: return "لديك عادتين"
    case 3...10: return "لديك \(arabicNumber(n)) عادات"
    default: return "لديك \(arabicNumber(n)) عادة"
    }
}

// The missed-day screen's title, with the right agreement for how many habits were missed:
// "افاا فاتتك عادة / عادتين / ٣ عادات / ١١ عادة" / "Oh no, you missed a habit / 3 habits"
func missedHabitsTitle(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return n <= 1 ? "Oh no, you missed a habit" : "Oh no, you missed \(n) habits" }
    switch n {
    case ...1: return "افاا فاتتك عادة"
    case 2: return "افاا فاتتك عادتين"
    case 3...10: return "افاا فاتتك \(arabicNumber(n)) عادات"
    default: return "افاا فاتتك \(arabicNumber(n)) عادة"
    }
}

// Najima's word on Home: how many of today's habits are left (Phase 4, Lamis's Home feedback):
// "باقي لك عادة / عادتين / ٣ عادات / ١١ عادة", "خلصت عادات اليوم" / "1 habit left", "All done today"
func habitsLeftText(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return n == 0 ? "All done today" : n == 1 ? "1 habit left" : "\(n) habits left" }
    switch n {
    case ...0: return byGender(male: "خلصت عادات اليوم", female: "خلصتي عادات اليوم")
    case 1: return "باقي لك عادة"
    case 2: return "باقي لك عادتين"
    case 3...10: return "باقي لك \(arabicNumber(n)) عادات"
    default: return "باقي لك \(arabicNumber(n)) عادة"
    }
}

// My Sky's line on today's habits, with the right agreement for how many are due:
// "أنجزت ٠ من عادة واحدة / ١ من عادتين / ٢ من ٣ عادات / ٥ من ١١ عادة اليوم" /
// "You did 0 of 1 habit today", "You did 2 of 3 habits today"
func habitsDoneText(_ done: Int, of total: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return "You did \(done) of \(total) \(total == 1 ? "habit" : "habits") today" }
    let counted: String
    switch total {
    case ...1: counted = "عادة واحدة"
    case 2: counted = "عادتين"
    case 3...10: counted = "\(arabicNumber(total)) عادات"
    default: counted = "\(arabicNumber(total)) عادة"
    }
    return "أنجزت \(arabicNumber(done)) من \(counted) اليوم"
}

// A day's star on Home's week row, read from that day's habits (display only; the rules for
// points and streaks don't change): every habit done = full, some = half, none = empty;
// no star for a day without habits or one still to come.
enum DayStarState: Equatable {
    case full, half, empty, none

    init(done: Int, total: Int, isFuture: Bool) {
        if total == 0 || isFuture { self = .none }
        else if done == total { self = .full }
        else if done > 0 { self = .half }
        else { self = .empty }
    }

    var symbol: String? {
        switch self {
        case .full: "star.fill"
        case .half: "star.leadinghalf.filled"
        case .empty: "star"
        case .none: nil
        }
    }
}
