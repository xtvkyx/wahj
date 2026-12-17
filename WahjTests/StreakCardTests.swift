//
//  StreakCardTests.swift
//  WahjTests
//
//  The streak card after a missed day (Lamis/StreakCard.swift, Lamis/HabitStore.swift): shown
//  once per miss; "Continue" keeps every habit's progress; the monthly restore stays reachable
//  from Home's streak for a few days and is used only once a month. Uses a store that saves to a
//  throwaway UserDefaults (never iCloud).
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct StreakCardTests {
    private let calendar = Calendar.current

    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: calendar.startOfDay(for: .now))!
    }

    private func habit(_ name: String, createdDaysAgo: Int = 3) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: daysAgo(createdDaysAgo), isDemo: true)
    }

    private func store(_ habits: [Habit]) -> (HabitStore, UserDefaults, String) {
        let name = "wahj.tests.streakcard.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        return (HabitStore(testHabits: habits, defaults: defaults), defaults, name)
    }

    private func forgiven(_ store: HabitStore, on day: Date) -> Set<UUID> {
        let key = DayKey.key(for: day)
        return Set(store.log.forgiven.filter { $0.day == key }.map(\.habitID))
    }

    @Test func continueShowsTheCardOnceAndKeepsProgress() throws {
        let habits = [habit("Read"), habit("Water")]
        let (store, _, name) = store(habits); defer { UserDefaults().removePersistentDomain(forName: name) }
        store.showNextMissed()
        try #require(store.missedSummary != nil)

        store.continueAfterMiss()

        #expect(store.missedSummary == nil)                         // not shown again for these days
        store.showNextMissed()
        #expect(store.missedSummary == nil)
        #expect(store.habits.allSatisfy { $0.journeyStartDate == nil })   // no reset: progress kept
        #expect(store.log.forgiven.isEmpty)                         // nothing used without asking
        #expect(store.canUseSaver)
    }

    @Test func afterContinueHomeCanStillRestoreTheMissedDay() throws {
        let habits = [habit("Read"), habit("Water")]
        let (store, _, name) = store(habits); defer { UserDefaults().removePersistentDomain(forName: name) }
        store.showNextMissed()
        store.continueAfterMiss()
        try #require(store.canRestoreStreak)
        #expect(store.streakRestoreDay == daysAgo(1))

        store.restoreStreak()

        #expect(forgiven(store, on: daysAgo(1)) == Set(habits.map(\.id)))
        #expect(!store.canUseSaver)                                 // this month's chance is used
        #expect(!store.canRestoreStreak)                            // Home's streak is plain again
        #expect(!store.isStreakCardRequested)
    }

    @Test func restoringFromTheCardEndsTheMissedDays() throws {
        let habits = [habit("Read", createdDaysAgo: 4)]
        let (store, _, name) = store(habits); defer { UserDefaults().removePersistentDomain(forName: name) }
        store.showNextMissed()
        try #require(store.canRestoreStreak)

        store.restoreStreak()

        #expect(forgiven(store, on: daysAgo(1)) == [habits[0].id])
        store.showNextMissed()
        #expect(store.missedSummary == nil)                         // older missed days don't bring it back
        #expect(store.habits[0].journeyStartDate == nil)
    }

    // Home's streak reopens the same card after "Continue" even when this month's restore is used:
    // the card then shows that it was used, without the restore.
    @Test func homeReopensTheCardAfterContinueEvenWithoutARestoreLeft() throws {
        let (store, defaults, name) = store([habit("Read")]); defer { UserDefaults().removePersistentDomain(forName: name) }
        defaults.set(Date.now, forKey: "lastStreakSaverDate")      // used earlier this month
        store.showNextMissed()
        try #require(store.missedSummary != nil)
        store.continueAfterMiss()

        #expect(store.streakRestoreDay == daysAgo(1))               // Home's streak can reopen it
        #expect(!store.canRestoreStreak)                            // and it shows the restriction
        store.isStreakCardRequested = true                          // tapping the streak
        #expect(store.isStreakCardRequested)
    }

    @Test func noRestoreOfferedOnceThisMonthsChanceIsUsed() {
        let (store, defaults, name) = store([habit("Read")]); defer { UserDefaults().removePersistentDomain(forName: name) }
        defaults.set(Date.now, forKey: "lastStreakSaverDate")
        #expect(!store.canRestoreStreak)
        let before = store.log.forgiven.count
        store.restoreStreak()                                       // does nothing
        #expect(store.log.forgiven.count == before)
    }

    @Test func anOldMissIsNoLongerRestorable() {
        // No missed day now (created today); "Continue" kept a day eight days ago.
        let (store, defaults, name) = store([habit("Read", createdDaysAgo: 0)]); defer { UserDefaults().removePersistentDomain(forName: name) }
        defaults.set(DayKey.key(for: daysAgo(HabitStore.restorableDays + 1)), forKey: "streakCard.restorableDay")
        #expect(store.streakRestoreDay == nil)
        #expect(!store.canRestoreStreak)

        defaults.set(DayKey.key(for: daysAgo(2)), forKey: "streakCard.restorableDay")
        #expect(store.streakRestoreDay == daysAgo(2))
        #expect(store.canRestoreStreak)
    }

    @Test func theCardHasNoMissedListOrCountAndNoGuillemets() throws {
        let card = try String(contentsOfFile: #filePath.replacingOccurrences(of: "WahjTests/StreakCardTests.swift",
                                                                           with: "Lamis/StreakCard.swift"), encoding: .utf8)
        #expect(!card.contains("habitNames"))
        #expect(!card.contains("missedHabitsTitle"))
        #expect(!card.contains("«") && !card.contains("»"))
        #expect(card.contains("نجمتك باقية هنا"))
    }
}
