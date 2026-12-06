//
//  MissedSummaryTests.swift
//  WahjTests
//
//  Several habits miss a day: one missed screen lists them all (not one screen per habit),
//  the monthly restore forgives that day for all of them once, streaks come back right,
//  habits that didn't miss are left alone, and reopening doesn't ask again.
//  (A store with throwaway UserDefaults, never iCloud.)
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct MissedSummaryTests {
    private let calendar = Calendar.current

    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: calendar.startOfDay(for: .now))!
    }

    private func habit(_ name: String) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: daysAgo(4), isDemo: true)
    }

    // A store whose log already has these completed days (days ago) per habit.
    private func store(_ habits: [Habit], done: [UUID: [Int]], defaults: UserDefaults) -> HabitStore {
        var log = HabitLog()
        for (id, days) in done {
            for n in days {
                log.records.append(CompletionRecord(habitID: id, day: DayKey.key(for: daysAgo(n)), constellationIndex: 0,
                                                    recordedAt: daysAgo(n).addingTimeInterval(3600), isDemo: true))
            }
        }
        defaults.set(try? JSONEncoder().encode(log), forKey: "habitLog.v1")
        return HabitStore(testHabits: habits, defaults: defaults)
    }

    private func freshDefaults() -> (UserDefaults, String) {
        let name = "wahj.tests.missed.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name)!, name)
    }

    private func streak(_ store: HabitStore, _ habit: Habit) -> Int {
        store.habits.first { $0.id == habit.id }?.streak ?? -1
    }

    // Read and Water missed yesterday; Walk was done every day; Run missed two days.
    private struct Setup {
        let read: Habit, water: Habit, walk: Habit, run: Habit
    }

    private func setup() -> (Setup, [Habit], [UUID: [Int]]) {
        let s = Setup(read: habit("Read"), water: habit("Water"), walk: habit("Walk"), run: habit("Run"))
        let done: [UUID: [Int]] = [s.read.id: [3, 2], s.water.id: [3, 2], s.walk.id: [3, 2, 1], s.run.id: [3]]
        return (s, [s.read, s.water, s.walk, s.run], done)
    }

    @Test func oneScreenListsEveryHabitThatMissed() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let (s, habits, done) = setup()
        let store = store(habits, done: done, defaults: defaults)
        store.showNextMissed()
        let summary = store.missedSummary
        #expect(Set(summary?.habits.map(\.id) ?? []) == [s.read.id, s.water.id, s.run.id])   // not Walk
        // Asking again with nothing changed is the same screen (not a new one).
        store.showNextMissed()
        #expect(store.missedSummary?.id == summary?.id)
    }

    @Test func oneRestoreFixesAllHabitsThatMissedThatDay() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let (s, habits, done) = setup()
        let store = store(habits, done: done, defaults: defaults)
        #expect(streak(store, s.read) == 0 && streak(store, s.water) == 0)
        #expect(streak(store, s.walk) == 3)
        store.showNextMissed()
        let summary = try! #require(store.missedSummary)

        store.useSaver(summary.habits[0])                          // the one button on the one screen

        #expect(streak(store, s.read) == 2 && streak(store, s.water) == 2)   // yesterday forgiven
        #expect(streak(store, s.walk) == 3)                                  // unaffected
        // Forgiven once per habit that missed it; never for Walk.
        let yesterday = DayKey.key(for: daysAgo(1))
        let forgiven = store.log.forgiven.filter { $0.day == yesterday }.map(\.habitID)
        #expect(Set(forgiven) == [s.read.id, s.water.id, s.run.id] && forgiven.count == 3)

        // Afterwards only Run (also missed the day before) is still asked about, on one screen.
        store.showNextMissed()
        #expect(store.missedSummary?.habits.map(\.id) == [s.run.id])
        #expect(!store.canUseSaver)
    }

    @Test func restartingFromTheScreenRestartsOnlyTheHabitsShown() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let (s, habits, done) = setup()
        let store = store(habits, done: done, defaults: defaults)
        store.showNextMissed()
        store.restartMissed(try! #require(store.missedSummary))
        store.showNextMissed()
        #expect(store.missedSummary == nil)
        #expect(streak(store, s.walk) == 3)                         // not shown, not restarted
    }

    @Test func closingTheScreenSkipsAllItsHabitsUntilTheNextOpen() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let (_, habits, done) = setup()
        let store = store(habits, done: done, defaults: defaults)
        store.showNextMissed()
        store.skipMissed(try! #require(store.missedSummary))
        store.showNextMissed()                                      // what closing the screen triggers
        #expect(store.missedSummary == nil)                         // no second screen
    }

    @Test func reopeningAfterARestoreNeitherAsksAgainNorRestoresTwice() {
        let (defaults, name) = freshDefaults(); defer { UserDefaults().removePersistentDomain(forName: name) }
        let (s, _, done) = setup()
        // Only the habits whose single miss was yesterday.
        let habits = [s.read, s.water, s.walk]
        let first = store(habits, done: done, defaults: defaults)
        first.showNextMissed()
        first.useSaver(try! #require(first.missedSummary).habits[0])

        // Relaunch: a new store reading the same saved data, then the app's open check.
        let reopened = HabitStore(testHabits: habits, defaults: defaults)
        reopened.checkForNewDay()
        #expect(reopened.missedSummary == nil)
        #expect(!reopened.canUseSaver)
        reopened.useSaver(s.read)                                    // can't restore twice
        let yesterday = DayKey.key(for: daysAgo(1))
        #expect(reopened.log.forgiven.filter { $0.day == yesterday }.count == 2)
        #expect(streak(reopened, s.read) == 2 && streak(reopened, s.walk) == 3)
    }
}
