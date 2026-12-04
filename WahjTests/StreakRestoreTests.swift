//
//  StreakRestoreTests.swift
//  WahjTests
//
//  The monthly restore forgives a whole missed DAY: every habit that was due and not done
//  that day, in one use. Once a month, never twice for the same day, and still restored after
//  a relaunch. Uses a store that saves to a throwaway UserDefaults (never iCloud).
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct StreakRestoreTests {
    private let calendar = Calendar.current

    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: calendar.startOfDay(for: .now))!
    }

    private func habit(_ name: String, createdDaysAgo: Int = 4) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: daysAgo(createdDaysAgo), isDemo: true)
    }

    private func freshDefaults() -> (UserDefaults, String) {
        let name = "wahj.tests.restore.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name)!, name)
    }

    private func forgiven(_ store: HabitStore, on day: Date) -> [UUID] {
        let key = DayKey.key(for: day)
        return store.log.forgiven.filter { $0.day == key }.map(\.habitID)
    }

    @Test func oneRestoreForgivesEveryHabitMissedThatDay() throws {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let habits = [habit("Read"), habit("Water"), habit("Walk")]
        let store = HabitStore(testHabits: habits, defaults: defaults)
        try #require(store.canUseSaver)

        store.useSaver(habits[0])

        #expect(Set(forgiven(store, on: daysAgo(1))) == Set(habits.map(\.id)))
        #expect(store.log.records.isEmpty)                 // forgiving adds no completions or points
        #expect(defaults.object(forKey: "lastStreakSaverDate") != nil)   // one monthly use recorded
    }

    @Test func monthlyLimitAllowsOneRestore() throws {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let habits = [habit("Read"), habit("Water")]
        let store = HabitStore(testHabits: habits, defaults: defaults)
        store.useSaver(habits[0])
        #expect(!store.canUseSaver)

        // An older missed day is still missed, and can't be restored this month.
        let before = store.log.forgiven.count
        store.useSaver(habits[1])
        #expect(store.log.forgiven.count == before)
        #expect(forgiven(store, on: daysAgo(2)).isEmpty)
    }

    @Test func theSameDayIsNeverRestoredTwice() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let habits = [habit("Read"), habit("Water")]
        let store = HabitStore(testHabits: habits, defaults: defaults)
        store.useSaver(habits[0])
        store.useSaver(habits[0])
        store.useSaver(habits[1])
        let ids = forgiven(store, on: daysAgo(1))
        #expect(ids.count == habits.count)                 // one entry per habit, no duplicates
        #expect(Set(ids).count == ids.count)
    }

    @Test func restoredDayAndMonthlyUseSurviveARelaunch() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let habits = [habit("Read"), habit("Water")]
        HabitStore(testHabits: habits, defaults: defaults).useSaver(habits[0])

        // A new store reading the same saved data, as after relaunching the app.
        let relaunched = HabitStore(testHabits: habits, defaults: defaults)
        #expect(Set(forgiven(relaunched, on: daysAgo(1))) == Set(habits.map(\.id)))
        #expect(!relaunched.canUseSaver)
    }
}
