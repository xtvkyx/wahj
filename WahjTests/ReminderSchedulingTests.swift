//
//  ReminderSchedulingTests.swift
//  WahjTests
//
//  The reminder plan that Wahj hands to UNUserNotificationCenter: exactly one reminder per
//  time a day, from the chosen time, independent per habit, rebuilt the same way after an
//  edit or a relaunch. The spreading rule is provisional (see Lamis/ReminderTimes.swift);
//  only the tests that check exact times depend on it.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct ReminderSchedulingTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current   // DayKey uses the device time zone too
        return calendar
    }()

    // 3 Dec 2026 at the given time.
    private func day(_ hour: Int, _ minute: Int = 0, plusDays: Int = 0) -> Date {
        let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: hour, minute: minute))!
        return calendar.date(byAdding: .day, value: plusDays, to: base)!
    }

    private func habit(_ name: String, timesPerDay: Int, at hour: Int, _ minute: Int,
                       reminder: Bool = true) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: reminder,
              reminderTime: day(hour, minute), durationDays: 21, dailyGoal: timesPerDay,
              createdAt: day(0, 0, plusDays: -1))
    }

    private func plan(_ habits: [Habit], now: Date, doneToday: Set<UUID> = []) -> [NotificationItem] {
        let snapshot = NotificationPlanner.Snapshot(
            habits: habits, isDue: { _, _ in true },
            isCompletedToday: { doneToday.contains($0.id) },
            streak: 0, constellationName: "Suhail", constellationPoints: 0, name: "")
        return NotificationPlanner.plan(snapshot, now: now, calendar: calendar)
    }

    private func reminders(_ items: [NotificationItem], for habit: Habit) -> [NotificationItem] {
        items.filter { $0.kind == .reminder && $0.id.contains(habit.id.uuidString) }
    }

    private func clock(_ date: Date) -> String {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }

    // MARK: - Times in one day

    @Test func oneTimeADayIsOneReminderAtTheChosenTime() {
        #expect(ReminderTimes.minutes(start: 9 * 60 + 30, count: 1) == [9 * 60 + 30])
    }

    @Test func eightTimesADayFromNineThirty() {
        let times = ReminderTimes.minutes(start: 9 * 60 + 30, count: 8)
        #expect(times.map { String(format: "%02d:%02d", $0 / 60, $0 % 60) }
                == ["09:30", "11:18", "13:07", "14:56", "16:45", "18:33", "20:22", "22:11"])
    }

    @Test func lateStartNeverCrossesMidnight() {
        let times = ReminderTimes.minutes(start: 23 * 60, count: 8)
        #expect(times == [1380, 1387, 1395, 1402, 1410, 1417, 1425, 1432])
        #expect(times.allSatisfy { $0 < 24 * 60 })
    }

    // Exactly the number chosen (the app allows up to 50 a day), all distinct.
    @Test func exactNumberOfDistinctTimes() {
        let times = ReminderTimes.minutes(start: 4 * 60, count: 50)
        #expect(times.count == 50)
        #expect(Set(times).count == 50)
        #expect(ReminderTimes.minutes(start: 4 * 60, count: 8).first == 4 * 60)
    }

    // MARK: - The plan

    @Test func oneReminderPerDayForSevenDays() {
        let read = habit("Read", timesPerDay: 1, at: 9, 30)
        let items = reminders(plan([read], now: day(8)), for: read)
        #expect(items.count == 7)
        #expect(items.allSatisfy { clock($0.date) == "09:30" })
        #expect(Set(items.map(\.id)).count == items.count)
    }

    @Test func eightRemindersEveryDayWithDistinctIdentifiers() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let items = reminders(plan([water], now: day(8)), for: water)
        #expect(items.count == 8 * 7)
        #expect(Set(items.map(\.id)).count == items.count)   // none replaces another
        let today = items.filter { calendar.isDate($0.date, inSameDayAs: day(8)) }
        #expect(today.map { clock($0.date) }
                == ["09:30", "11:18", "13:07", "14:56", "16:45", "18:33", "20:22", "22:11"])
    }

    // Set up at 4 PM: today's earlier times are past, the rest still come today.
    @Test func setUpInTheAfternoonKeepsTheRestOfToday() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let items = reminders(plan([water], now: day(16)), for: water)
        let today = items.filter { calendar.isDate($0.date, inSameDayAs: day(16)) }
        #expect(today.map { clock($0.date) } == ["16:45", "18:33", "20:22", "22:11"])
        let tomorrow = items.filter { calendar.isDate($0.date, inSameDayAs: day(8, plusDays: 1)) }
        #expect(tomorrow.count == 8)
        #expect(tomorrow.first.map { clock($0.date) } == "09:30")
    }

    @Test func habitsHaveIndependentSchedules() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let read = habit("Read", timesPerDay: 1, at: 21, 0)
        let walk = habit("Walk", timesPerDay: 2, at: 7, 0, reminder: false)
        let items = plan([water, read, walk], now: day(8))
        let todayWater = reminders(items, for: water).filter { calendar.isDate($0.date, inSameDayAs: day(8)) }
        let todayRead = reminders(items, for: read).filter { calendar.isDate($0.date, inSameDayAs: day(8)) }
        #expect(todayWater.count == 8)
        #expect(todayRead.map { clock($0.date) } == ["21:00"])
        #expect(reminders(items, for: walk).isEmpty)            // reminder off
        #expect(Set(items.map(\.id)).count == items.count)
        #expect(items.count <= NotificationPlanner.maxPending)
    }

    @Test func doneTodayStopsTodaysReminders() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let items = reminders(plan([water], now: day(8), doneToday: [water.id]), for: water)
        #expect(items.filter { calendar.isDate($0.date, inSameDayAs: day(8)) }.isEmpty)
        #expect(items.count == 8 * 6)
    }

    // Completing one habit removes only its own reminders for today; the others stay, and
    // its reminders come back the next day.
    @Test func completingOneHabitKeepsTheOthers() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let read = habit("Read", timesPerDay: 2, at: 20, 30)
        let before = plan([water, read], now: day(8))
        let after = plan([water, read], now: day(8), doneToday: [water.id])
        let isToday: (NotificationItem) -> Bool = { calendar.isDate($0.date, inSameDayAs: day(8)) }
        #expect(reminders(after, for: water).filter(isToday).isEmpty)
        #expect(reminders(after, for: read).filter(isToday).map(\.id)
                == reminders(before, for: read).filter(isToday).map(\.id))
        let tomorrow = reminders(after, for: water).filter { calendar.isDate($0.date, inSameDayAs: day(8, plusDays: 1)) }
        #expect(tomorrow.count == 8)
    }

    // Editing: the new plan has only the new times. reschedule() removes every pending
    // request with Wahj's prefix before adding these, so nothing from before stays.
    @Test func editingReplacesTheSchedule() {
        var water = habit("Water", timesPerDay: 8, at: 9, 30)
        let before = reminders(plan([water], now: day(8)), for: water)
        water.dailyGoal = 3
        water.reminderTime = day(12, 0)
        let after = reminders(plan([water], now: day(8)), for: water)
        let today = after.filter { calendar.isDate($0.date, inSameDayAs: day(8)) }
        #expect(today.map { clock($0.date) } == ["12:00", "16:00", "20:00"])
        #expect(after.count == 3 * 7)
        #expect((before + after).allSatisfy { $0.id.hasPrefix(NotificationPlanner.idPrefix) })
    }

    // Relaunching rebuilds the plan from the saved habits: same habits, same plan.
    @Test func rebuildingGivesTheSamePlan() {
        let water = habit("Water", timesPerDay: 8, at: 9, 30)
        let read = habit("Read", timesPerDay: 1, at: 21, 0)
        #expect(plan([water, read], now: day(8)) == plan([water, read], now: day(8)))
    }

    // Many reminders fill iOS's limit with the nearest days; "miss you" is still kept.
    @Test func manyRemindersStayWithinTheLimit() {
        let habits = (1...3).map { habit("H\($0)", timesPerDay: 8, at: 9, 30) }
        let items = plan(habits, now: day(8))
        #expect(items.count == NotificationPlanner.maxPending)
        #expect(items.contains { $0.kind == .missYou })
        let todayReminders = items.filter { $0.kind == .reminder && calendar.isDate($0.date, inSameDayAs: day(8)) }
        #expect(todayReminders.count == 24)
    }
}
