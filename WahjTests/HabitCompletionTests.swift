//
//  HabitCompletionTests.swift
//  WahjTests
//
//  The completion rules on the real HabitStore (in memory, never saved): one tap completes a
//  habit for the day whatever its times per day (reminders only), a second tap undoes it,
//  each completed day is 5 points, and the monthly restore forgives the whole missed day for
//  every habit that was due on it.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct HabitCompletionTests {
    private let calendar = Calendar.current

    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: calendar.startOfDay(for: .now))!
    }

    private func habit(_ name: String, timesPerDay: Int, createdDaysAgo: Int = 1,
                       days: Set<Int> = Set(0...6)) -> Habit {
        Habit(name: name, icon: "drop", days: days, reminderEnabled: true, reminderTime: .now,
              durationDays: 21, dailyGoal: timesPerDay, createdAt: daysAgo(createdDaysAgo), isDemo: true)
    }

    private func points(_ store: HabitStore) -> Int {
        store.constellations.points.reduce(0, +) + store.constellations.surplus
    }

    private func todayRecords(_ store: HabitStore) -> Int {
        let key = DayKey.key(for: .now)
        return store.log.records.filter { $0.day == key }.count
    }

    @Test func oneTapCompletesAHabitWithEightReminders() {
        let water = habit("Water", timesPerDay: 8)
        let store = HabitStore(previewHabits: [water])
        store.toggleDone(water)
        #expect(store.isCompleted(water, on: .now))
        #expect(store.habits[0].isDoneToday)
        #expect(todayRecords(store) == 1)
        #expect(points(store) == HabitProgress.pointsPerCompletion)
    }

    @Test func secondTapUndoesToday() {
        let water = habit("Water", timesPerDay: 8)
        let store = HabitStore(previewHabits: [water])
        store.toggleDone(water)
        store.toggleDone(store.habits[0])
        #expect(!store.isCompleted(water, on: .now))
        #expect(!store.habits[0].isDoneToday)
        #expect(todayRecords(store) == 0)
        #expect(points(store) == 0)
    }

    // Times per day never changes the points: one completion a day, 5 points each.
    @Test func pointsDoNotDependOnTimesPerDay() {
        let journal = habit("Journal", timesPerDay: 1)
        let water = habit("Water", timesPerDay: 20)
        let store = HabitStore(previewHabits: [journal, water])
        store.toggleDone(journal)
        store.toggleDone(water)
        #expect(todayRecords(store) == 2)
        #expect(points(store) == 2 * HabitProgress.pointsPerCompletion)
    }

    // One restore forgives the most recent missed day for every habit due on it; an older
    // missed day and a habit that wasn't due that day are untouched.
    @Test func restoreForgivesTheWholeMissedDay() throws {
        let yesterday = daysAgo(1)
        let notYesterday = Set(0...6).subtracting([Habit.dayIndex(of: yesterday)])
        let read = habit("Read", timesPerDay: 2, createdDaysAgo: 3)
        let water = habit("Water", timesPerDay: 8, createdDaysAgo: 3)
        let walk = habit("Walk", timesPerDay: 1, createdDaysAgo: 3, days: notYesterday)
        let store = HabitStore(previewHabits: [read, water, walk])
        try #require(store.canUseSaver)
        #expect(store.saverDate.map { calendar.isDate($0, inSameDayAs: yesterday) } == true)

        store.useSaver(read)

        let yKey = DayKey.key(for: yesterday)
        let forgiven = Set(store.log.forgiven.filter { $0.day == yKey }.map(\.habitID))
        #expect(forgiven == [read.id, water.id])
        #expect(!store.log.forgiven.contains { $0.day == DayKey.key(for: daysAgo(2)) })
        #expect(store.log.records.isEmpty)   // forgiving adds no completions or points
    }
}
