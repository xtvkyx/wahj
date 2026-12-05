//
//  PersonalStoreSyncTests.swift
//  WahjTests
//
//  iCloud can put another device's changes into the store before HabitStore re-reads it.
//  Two PersonalStores on one in-memory container play the two sides: B is "iCloud arriving",
//  A is this device saving from memory that hasn't been reloaded yet (never real iCloud).
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct PersonalStoreSyncTests {
    private let owner = "test-owner"

    private func container() throws -> ModelContainer {
        let config = ModelConfiguration("sync-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(for: PersonalStore.schema, configurations: config)
    }

    private func habit(_ name: String) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: .now, isDemo: false)
    }

    private func record(_ habit: Habit, _ day: String) -> CompletionRecord {
        CompletionRecord(habitID: habit.id, day: day, constellationIndex: 0, recordedAt: .now, isDemo: nil)
    }

    private func storedHabitIDs(_ store: PersonalStore) -> Set<UUID> {
        store.refresh()
        return Set(store.load(keepingLocalFieldsFrom: []).habits.map(\.id))
    }

    private func storedKeys(_ store: PersonalStore) -> Set<String> {
        store.refresh()
        return Set(store.load(keepingLocalFieldsFrom: []).log.records.map { "\($0.habitID)_\($0.day)" })
    }

    private func log(_ records: [CompletionRecord]) -> HabitLog {
        var log = HabitLog()
        log.records = records
        return log
    }

    // MARK: Arriving from iCloud before the reload

    @Test func habitArrivingFromICloudSurvivesAStaleSave() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let b = PersonalStore(owner: owner, container: shared)
        var h1 = habit("Read")
        a.save(habits: [h1])
        _ = a.load(keepingLocalFieldsFrom: [])

        let h2 = habit("Water")                       // another device's new habit arrives
        _ = b.load(keepingLocalFieldsFrom: [])
        b.save(habits: [h1, h2])

        h1.name = "Read more"                         // A saves before re-reading
        a.save(habits: [h1])

        #expect(storedHabitIDs(PersonalStore(owner: owner, container: shared)) == [h1.id, h2.id])
    }

    @Test func completionArrivingFromICloudSurvivesAStaleSave() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let b = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read")
        a.save(habits: [h1])
        a.save(log: log([record(h1, "2026-12-01")]))
        _ = a.load(keepingLocalFieldsFrom: [])

        _ = b.load(keepingLocalFieldsFrom: [])
        b.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-02")]))   // done on another device

        a.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-03")]))   // A's own new day, stale memory

        #expect(storedKeys(PersonalStore(owner: owner, container: shared))
                == ["\(h1.id)_2026-12-01", "\(h1.id)_2026-12-02", "\(h1.id)_2026-12-03"])
    }

    // MARK: Deleted on another device

    @Test func habitDeletedElsewhereIsNotRecreatedByAStaleSave() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let b = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read"), h2 = habit("Water")
        a.save(habits: [h1, h2])
        _ = a.load(keepingLocalFieldsFrom: [])

        _ = b.load(keepingLocalFieldsFrom: [])
        b.deleteHabit(id: h1.id)                      // deleted on the other device

        a.save(habits: [h1, h2])                      // A still has it in memory

        #expect(storedHabitIDs(PersonalStore(owner: owner, container: shared)) == [h2.id])
    }

    @Test func completionDeletedElsewhereIsNotRecreatedByAStaleSave() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let b = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read")
        a.save(habits: [h1])
        a.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-02")]))
        _ = a.load(keepingLocalFieldsFrom: [])

        _ = b.load(keepingLocalFieldsFrom: [])
        b.deleteCompletion(habitID: h1.id, day: "2026-12-02")   // undone on the other device

        a.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-02")]))   // stale memory

        #expect(storedKeys(PersonalStore(owner: owner, container: shared)) == ["\(h1.id)_2026-12-01"])
    }

    @Test func afterAReloadADayDeletedElsewhereCanBeCompletedAgain() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let b = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read")
        a.save(habits: [h1])
        a.save(log: log([record(h1, "2026-12-02")]))
        _ = a.load(keepingLocalFieldsFrom: [])

        _ = b.load(keepingLocalFieldsFrom: [])
        b.deleteCompletion(habitID: h1.id, day: "2026-12-02")

        a.refresh()
        _ = a.load(keepingLocalFieldsFrom: [])        // A re-reads: the day is gone
        a.save(log: log([record(h1, "2026-12-02")]))  // and the user completes it again

        #expect(storedKeys(PersonalStore(owner: owner, container: shared)) == ["\(h1.id)_2026-12-02"])
    }

    // MARK: This device's own changes

    @Test func newHabitsAndCompletionsAreStored() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read")
        a.save(habits: [h1])
        a.save(log: log([record(h1, "2026-12-01")]))
        let h2 = habit("Water")
        a.save(habits: [h1, h2])
        a.save(log: log([record(h1, "2026-12-01"), record(h2, "2026-12-01")]))

        let fresh = PersonalStore(owner: owner, container: shared)
        #expect(storedHabitIDs(fresh) == [h1.id, h2.id])
        #expect(storedKeys(fresh) == ["\(h1.id)_2026-12-01", "\(h2.id)_2026-12-01"])
    }

    @Test func deletingAHabitRemovesOnlyThatHabit() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read"), h2 = habit("Water")
        a.save(habits: [h1, h2])
        a.save(log: log([record(h1, "2026-12-01")]))

        a.deleteHabit(id: h1.id)
        a.save(habits: [h2])

        let fresh = PersonalStore(owner: owner, container: shared)
        #expect(storedHabitIDs(fresh) == [h2.id])
        #expect(storedKeys(fresh) == ["\(h1.id)_2026-12-01"])   // earned points stay, as before
    }

    @Test func undoRemovesOnlyThatDayAndRedoStoresItAgain() throws {
        let shared = try container()
        let a = PersonalStore(owner: owner, container: shared)
        let h1 = habit("Read")
        a.save(habits: [h1])
        a.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-02")]))

        a.deleteCompletion(habitID: h1.id, day: "2026-12-02")
        a.save(log: log([record(h1, "2026-12-01")]))
        #expect(storedKeys(PersonalStore(owner: owner, container: shared)) == ["\(h1.id)_2026-12-01"])

        a.save(log: log([record(h1, "2026-12-01"), record(h1, "2026-12-02")]))   // completed again
        #expect(storedKeys(PersonalStore(owner: owner, container: shared))
                == ["\(h1.id)_2026-12-01", "\(h1.id)_2026-12-02"])
    }

    // MARK: Through HabitStore

    @Test func habitStoreDeleteAndUndoReachTheStore() throws {
        let shared = try container()
        let store = PersonalStore(owner: owner, container: shared)
        let name = "wahj.tests.sync.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let h1 = habit("Read"), h2 = habit("Water")
        let habits = HabitStore(testHabits: [h1, h2], defaults: UserDefaults(suiteName: name)!, store: store)

        habits.toggleDone(h1)                          // completed today
        #expect(storedKeys(PersonalStore(owner: owner, container: shared)).count == 1)
        habits.toggleDone(h1)                          // undone
        #expect(storedKeys(PersonalStore(owner: owner, container: shared)).isEmpty)

        habits.delete(h2)
        #expect(storedHabitIDs(PersonalStore(owner: owner, container: shared)) == [h1.id])
        #expect(habits.habits.map(\.id) == [h1.id])
    }

    // Device B undoes today's completion; before Device A re-reads the store, the user on A
    // (where it still shows as done) taps twice: undo, then complete again. The new completion
    // is kept; a save from A's stale memory alone never brings the old one back.
    @Test func recompletingBeforeTheReloadAfterARemoteUndoIsKept() throws {
        let shared = try container()
        let storeA = PersonalStore(owner: owner, container: shared)
        let name = "wahj.tests.sync.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let h1 = habit("Read"), h2 = habit("Water")
        let deviceA = HabitStore(testHabits: [h1, h2], defaults: UserDefaults(suiteName: name)!, store: storeA)
        let today = DayKey.key(for: .now)
        let key = "\(h1.id)_\(today)"

        deviceA.toggleDone(h1)                                       // done on A
        let firstDoneAt = try #require(deviceA.log.records.first { $0.habitID == h1.id }?.recordedAt)

        let deviceB = PersonalStore(owner: owner, container: shared)
        _ = deviceB.load(keepingLocalFieldsFrom: [])
        deviceB.deleteCompletion(habitID: h1.id, day: today)         // undone on B, arrives in A's store

        // A has not reloaded: a save from its stale memory must not recreate the old completion.
        deviceA.toggleDone(h2)                                       // saves A's log (still has h1 today)
        #expect(storedKeys(PersonalStore(owner: owner, container: shared)) == ["\(h2.id)_\(today)"])

        // The user on A taps h1 twice: undo (it still shows as done), then complete again.
        #expect(deviceA.isCompleted(h1, on: .now))
        deviceA.toggleDone(h1)
        deviceA.toggleDone(h1)

        let fresh = PersonalStore(owner: owner, container: shared)
        #expect(storedKeys(fresh) == [key, "\(h2.id)_\(today)"])
        fresh.refresh()
        let stored = fresh.load(keepingLocalFieldsFrom: []).log.records.first { $0.habitID == h1.id }
        #expect(stored.map { $0.recordedAt >= firstDoneAt } == true)  // the new completion, kept

        // The delayed reload then agrees with the store.
        deviceA.reloadFromStore()
        #expect(deviceA.isCompleted(h1, on: .now))
    }
}

