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

    // A habit without a reminder time: still exactly one evening notification a day (the nudge).
    @Test func oneEveningNotificationPerDayWithQuietHabits() {
        let items = plan([habit(at: 0, 0, reminder: false)], now: day(8))
        let evenings = items.filter { $0.kind == .evening }
        #expect(evenings.count == 7)
        #expect(Set(evenings.map { calendar.startOfDay(for: $0.date) }).count == 7)
    }

    // Greetings keep coming on days when every habit is already done.
    @Test func greetingsStayWhenTodayIsDone() {
        let items = plan([habit(at: 13, 0)], now: day(8), doneToday: true)
        #expect(items.contains { $0.kind == .morning && calendar.isDate($0.date, inSameDayAs: day(8)) })
        #expect(items.contains { $0.kind == .evening && calendar.isDate($0.date, inSameDayAs: day(8)) })
    }

    // A habit reminder at exactly 9:00 or 8 PM replaces the greeting at that minute (no double).
    @Test func noGreetingAtTheSameMinuteAsAReminder() {
        let morningItems = plan([habit(at: 9, 0)], now: day(8))
        #expect(morningItems.filter { $0.kind == .morning }.isEmpty)
        let eveningItems = plan([habit(at: 20, 0)], now: day(8))
        #expect(eveningItems.filter { $0.kind == .evening }.isEmpty)
    }

    @Test func rebuildingGivesTheSameGreetings() {
        #expect(plan([], now: day(8)) == plan([], now: day(8)))
    }
}
