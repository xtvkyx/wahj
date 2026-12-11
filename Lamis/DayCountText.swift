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

// The streak: "يوم واحد", "يومين متتاليين", "٣ أيام متتالية", "١١ يوم متتالي"
// (0: "٠ أيام متتالية") / "1 day in a row", "3 days in a row"
func streakDaysText(_ n: Int, arabic: Bool = appUsesArabic) -> String {
    guard arabic else { return n == 1 ? "1 day in a row" : "\(n) days in a row" }
    switch n {
    case 1: return "يوم واحد"
    case 2: return "يومين متتاليين"
    case 0, 3...10: return "\(arabicNumber(n)) أيام متتالية"
    default: return "\(arabicNumber(n)) يوم متتالي"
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
