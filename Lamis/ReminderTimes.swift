//
//  ReminderTimes.swift
//  Wahj
//
//  When a habit's reminders fire during one day. A habit done several times a day (its
//  "times per day", e.g. Water 8 times) gets exactly that many reminders, each its own
//  notification, the first at the time the user chose.
//
//  PROVISIONAL (waiting for Lamis's decision): the habit has only one reminder time, so
//  where reminders 2...N go is not chosen by the user yet. Until a control for it exists,
//  they split the rest of the user's own day evenly: from the chosen time to midnight, in
//  N equal parts (9:30 AM, 8 times: about every 1 h 49 min; 4:00 AM, 8 times: every 2.5 h).
//  Nothing else is assumed: no fixed end hour, no fixed step, no cap on the number.
//  Only this function decides the times, so replacing the rule changes nothing else.
//

import Foundation

nonisolated enum ReminderTimes {
    static let minutesPerDay = 24 * 60

    // Minutes after midnight for each reminder of the day, in order: exactly `count`
    // distinct times, the first being `start`, all before midnight.
    static func minutes(start: Int, count: Int) -> [Int] {
        let start = min(max(start, 0), minutesPerDay - 1)
        let count = max(count, 1)
        let remaining = minutesPerDay - start
        // More reminders than minutes left in the day can't all be distinct.
        let usable = min(count, remaining)
        return (0..<usable).map { start + $0 * remaining / usable }
    }
}
