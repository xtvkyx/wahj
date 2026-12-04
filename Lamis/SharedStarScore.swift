//
//  SharedStarScore.swift
//  Wahj
//
//  The points of a shared star (a Friends journey), the same for every member:
//    - +5 for each completion, −5 for each member's missed due day.
//    - Never below 0; once the star reaches 100 it's complete and nothing changes it again.
//    - Days are Riyadh calendar days for everyone: a completion counts on the Riyadh date
//      of when it was done, and a day is over (and can be missed) when it ends in Riyadh.
//    - Deductions start on deductionsStart (the day this rule shipped): before it, only
//      completions count (+5 each, as before), so no existing progress is taken back.
//    - A due day is one of the habit's days, after the day the member joined. A member who
//      left is counted only up to the day they left (their member record's last change,
//      saved when they left; never updated after that), and never after.
//    - A personal Restore Streak doesn't change this: it adds no shared completion.
//  Rebuilt from the shared completions every time, never stored, so relaunching or syncing
//  again can't take the same day off twice.
//

import Foundation

enum SharedStarScore {
    static let timeZone = TimeZone(identifier: "Asia/Riyadh") ?? TimeZone(secondsFromGMT: 3 * 3600)!
    static let calendar = DayKey.calendar(timeZone: timeZone)
    // The first Riyadh day a missed day can take points (the TestFlight upload day).
    static let deductionsStart = "2026-12-04"

    // The Riyadh date a completion counts on. Older records filled in by a catch-up sync
    // carry the completer's local midnight (whole minutes, no seconds) rather than the real
    // time; for those the day they were recorded for is used.
    static func day(of completion: JourneyCompletion) -> String {
        guard let date = completion.recordedAt, !isLocalMidnightPlaceholder(date) else { return completion.day }
        return DayKey.key(for: date, calendar: calendar)
    }

    static func isLocalMidnightPlaceholder(_ date: Date) -> Bool {
        let seconds = date.timeIntervalSince1970
        return seconds.truncatingRemainder(dividingBy: 15 * 60) == 0
    }

    static func points(habitDays: [Int], members: [JourneyMember], completions: [JourneyCompletion],
                       now: Date = .now) -> Int {
        let step = HabitProgress.pointsPerCompletion
        let full = HabitProgress.pointsPerConstellation
        let today = DayKey.key(for: now, calendar: calendar)
        let dueWeekdays = Set(habitDays)

        var doneByDay: [String: [String]] = [:]          // Riyadh day → who completed
        for completion in completions { doneByDay[day(of: completion), default: []].append(completion.uid) }

        // Members who can miss a day: from the day after they joined, until the day they left.
        let counted = members.compactMap { member -> (id: String, joined: String, left: String?)? in
            guard let joinedAt = member.joinedAt else { return nil }
            if member.active { return (member.id, DayKey.key(for: joinedAt, calendar: calendar), nil) }
            guard let leftAt = member.leftAt else { return nil }
            return (member.id, DayKey.key(for: joinedAt, calendar: calendar), DayKey.key(for: leftAt, calendar: calendar))
        }

        let starts = Array(doneByDay.keys) + counted.map(\.joined)
        guard var day = starts.min().flatMap(date(fromKey:)) else { return 0 }
        let last = max(today, doneByDay.keys.max() ?? today)

        var points = 0
        var steps = 0
        while steps < 2000 {
            let key = DayKey.key(for: day, calendar: calendar)
            guard key <= last else { break }
            let done = doneByDay[key] ?? []

            // Completions count first, then the day's misses (only once the day is over).
            points = min(full, points + done.count * step)
            if points >= full { return full }
            if key < today, key >= deductionsStart,
               dueWeekdays.contains(DayKey.weekdayIndex(of: day, calendar: calendar)) {
                let missed = counted.filter { member in
                    key > member.joined && (member.left.map { key < $0 } ?? true) && !done.contains(member.id)
                }.count
                points = max(0, points - missed * step)
            }

            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
            steps += 1
        }
        return points
    }

    // Noon of a "yyyy-MM-dd" day in Riyadh (noon keeps day steps clear of any clock change).
    static func date(fromKey key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
    }
}
