//
//  DailyGreetingTests.swift
//  WahjTests
//
//  The daily greetings (2026-12-13): good morning at 9:00 and good evening at 8 PM every day,
//  with or without habits, one of each per day (stable ids, so rebuilding never duplicates),
//  and no greeting at the same minute as a habit reminder.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct DailyGreetingTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }()

    private func day(_ hour: Int, _ minute: Int = 0, plusDays: Int = 0) -> Date {
        let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: hour, minute: minute))!
        return calendar.date(byAdding: .day, value: plusDays, to: base)!
    }

    private func habit(at hour: Int, _ minute: Int, reminder: Bool = true) -> Habit {
        Habit(name: "Read", icon: "book", days: Set(0...6), reminderEnabled: reminder,
              reminderTime: day(hour, minute), durationDays: 21, dailyGoal: 1, createdAt: day(0, 0, plusDays: -1))
    }

    private func plan(_ habits: [Habit], now: Date, doneToday: Bool = false) -> [NotificationItem] {
        let snapshot = NotificationPlanner.Snapshot(
            habits: habits, isDue: { _, _ in true }, isCompletedToday: { _ in doneToday },
            streak: 0, constellationName: "Suhail", constellationPoints: 0, name: "Lamis")
        return NotificationPlanner.plan(snapshot, now: now, calendar: calendar)
    }

    private func clock(_ date: Date) -> String {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }

    // Nine or more reminders a day used to fill all 60 places with the week's reminders, so no
    // good morning was scheduled at all, not even today's (2026-12-18).
    private func busy(_ count: Int, timesADay: Int = 1) -> [Habit] {
        (0..<count).map { i in
            Habit(name: "H\(i)", icon: "drop", days: Set(0...6), reminderEnabled: true,
                  reminderTime: day(12 + i % 8, 0), durationDays: 30, dailyGoal: timesADay,
                  createdAt: day(0, 0, plusDays: -1))
        }
    }

    @Test func todaysAndTomorrowsMorningSurviveManyReminders() {
        for habits in [busy(9), busy(12), busy(2, timesADay: 15)] {
            let items = plan(habits, now: day(7))
            let mornings = items.filter { $0.kind == .morning }.map(\.date)
            #expect(mornings.contains(day(9)))                                     // today
            #expect(mornings.contains(day(9, plusDays: 1)))                        // tomorrow
            let evenings = items.filter { $0.kind == .evening }.map(\.date)
            #expect(evenings.contains(day(20)) && evenings.contains(day(20, plusDays: 1)))
            #expect(items.count <= NotificationPlanner.maxPending)                 // within iOS's limit
            #expect(Set(items.map(\.id)).count == items.count)
        }
    }

    @Test func onlyTheFurthestRemindersWaitForTheNextRebuild() {
        let items = plan(busy(12), now: day(7))
        let reminders = items.filter { $0.kind == .reminder }
        // Every reminder of the next three days is still scheduled; the last ones dropped are the furthest.
        let within3Days = busy(12).count * 3
        #expect(reminders.filter { $0.date < day(0, plusDays: 3) }.count == within3Days)
        let latestKept = reminders.map(\.date).max()!
        #expect(latestKept > day(0, plusDays: 4))
    }

    @Test func withFewRemindersEveryGreetingIsStillThere() {
        let items = plan(busy(2), now: day(7))
        #expect(items.filter { $0.kind == .morning }.count == 7)
        #expect(items.filter { $0.kind == .evening }.count == 7)
    }

    @Test func greetingsEveryDayWithoutAnyHabits() {
        let items = plan([], now: day(8))
        let mornings = items.filter { $0.kind == .morning }
        let evenings = items.filter { $0.kind == .evening }
        #expect(mornings.count == 7 && mornings.allSatisfy { clock($0.date) == "09:00" })
        #expect(evenings.count == 7 && evenings.allSatisfy { clock($0.date) == "20:00" })
        #expect(Set(items.map(\.id)).count == items.count)
        #expect(items.allSatisfy { !$0.title.isEmpty && !$0.body.isEmpty })
    }

    @Test func todaysMorningIsSkippedOnceItHasPassed() {
        let items = plan([], now: day(10))
        #expect(items.filter { $0.kind == .morning }.count == 6)
        #expect(items.filter { $0.kind == .evening }.count == 7)
    }

    // A habit without a reminder time (2026-12-18): the general evening greeting stays at 8 PM, and the
    // habit nudge is its own notification at 8:30 PM.
    @Test func eveningGreetingStaysGeneralAndTheNudgeComesAt830() {
        let items = plan([habit(at: 0, 0, reminder: false)], now: day(8))
        let evenings = items.filter { $0.kind == .evening }
        let nudges = items.filter { $0.kind == .nudge }
        #expect(evenings.count == 7 && evenings.allSatisfy { clock($0.date) == "20:00" })
        #expect(nudges.count == 7 && nudges.allSatisfy { clock($0.date) == "20:30" })
        #expect(evenings.allSatisfy { !$0.body.contains("Read") })          // the greeting names no habit
        #expect(nudges.allSatisfy { $0.body.contains("Read") })             // the nudge does
    }

    // Greetings keep coming on days when every habit is already done.
    @Test func greetingsStayWhenTodayIsDone() {
        let items = plan([habit(at: 13, 0)], now: day(8), doneToday: true)
        #expect(items.contains { $0.kind == .morning && calendar.isDate($0.date, inSameDayAs: day(8)) })
        #expect(items.contains { $0.kind == .evening && calendar.isDate($0.date, inSameDayAs: day(8)) })
    }

    // A habit reminder at the same minute as a greeting is merged into it (2026-12-18): one notification
    // with the greeting and the reminder, never two, and the greeting is never dropped.
    @Test func aReminderAtTheGreetingsMinuteIsMergedIntoIt() {
        for (hour, kind) in [(9, NotificationItem.Kind.morning), (20, .evening)] {
            let items = plan([habit(at: hour, 0)], now: day(8))
            let greetings = items.filter { $0.kind == kind }
            #expect(greetings.count == 7)
            #expect(greetings.allSatisfy { $0.body.contains("Read") && $0.body.contains("\n") })
            #expect(!items.contains { $0.kind == .reminder && clock($0.date) == String(format: "%02d:00", hour) })
        }
    }

    @Test func rebuildingGivesTheSameGreetings() {
        #expect(plan([], now: day(8)) == plan([], now: day(8)))
    }
}
