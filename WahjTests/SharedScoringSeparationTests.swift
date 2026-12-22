//
//  SharedScoringSeparationTests.swift
//  WahjTests
//
//  Bug (2026-12-22): completing a shared habit wrote a CompletionRecord exactly like a personal
//  one, so its +5 points counted toward the completing member's personal My Sky star as well as
//  the shared journey's own star (SharedStarScore, computed independently and already correct —
//  see SharedStarScoreTests). CompletionRecord.isShared (and StoredCompletion.isShared) now marks
//  a completion made while the habit was linked to a journey, and HabitProgress.constellations
//  excludes those from My Sky. Older records (isShared == nil) still count, so nobody's existing
//  points are taken back.
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct SharedScoringSeparationTests {
    private func habit(_ name: String, journeyID: String? = nil) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: .now, isDemo: true, sharedJourneyID: journeyID)
    }

    // MARK: HabitProgress.constellations, directly

    @Test func sharedCompletionRecordsNeverAddPoints() {
        let day = DayKey.key(for: .now)
        let shared = CompletionRecord(habitID: UUID(), day: day, constellationIndex: 0,
                                      recordedAt: .now, isDemo: true, isShared: true)
        let state = HabitProgress.constellations(from: [shared], includeDemo: true)
        #expect(state.points[0] == 0)
        #expect(state.total == 0)
    }

    @Test func olderUnmarkedRecordsStillCount() {
        // isShared == nil: an older record, or one made before the habit was ever shared.
        let day = DayKey.key(for: .now)
        let record = CompletionRecord(habitID: UUID(), day: day, constellationIndex: 0,
                                      recordedAt: .now, isDemo: true, isShared: nil)
        let state = HabitProgress.constellations(from: [record], includeDemo: true)
        #expect(state.points[0] == HabitProgress.pointsPerCompletion)
    }

    // MARK: Through HabitStore.toggleDone

    @Test func completingASharedHabitNeverChangesMySky() {
        let shared = habit("Gym", journeyID: "J1")
        let store = HabitStore(previewHabits: [shared])
        let before = store.constellations.total

        store.toggleDone(store.habits[0])
        #expect(store.habits[0].isDoneToday)
        #expect(store.constellations.total == before)   // no personal points from a shared habit
    }

    @Test func completingAnOrdinaryHabitStillAddsPoints() {
        let solo = habit("Read")
        let store = HabitStore(previewHabits: [solo])
        let before = store.constellations.total

        store.toggleDone(store.habits[0])
        #expect(store.constellations.total == before + HabitProgress.pointsPerCompletion)
    }

    @Test func undoingASharedCompletionLeavesMySkyUnchanged() {
        let shared = habit("Gym", journeyID: "J1")
        let store = HabitStore(previewHabits: [shared])
        let before = store.constellations.total

        store.toggleDone(store.habits[0])   // done
        store.toggleDone(store.habits[0])   // undone
        #expect(!store.habits[0].isDoneToday)
        #expect(store.constellations.total == before)
    }

    @Test func onlyTheCompletingHabitsSharingMattersNotTheWholeStore() {
        let shared = habit("Gym", journeyID: "J1")
        let solo = habit("Read")
        let store = HabitStore(previewHabits: [shared, solo])

        store.toggleDone(store.habits[0])   // shared: no points
        store.toggleDone(store.habits[1])   // solo: +5
        #expect(store.constellations.total == HabitProgress.pointsPerCompletion)
    }

    // MARK: Persisted through PersonalStore (the actual bug: isShared must survive a reload)

    // Not demo: PersonalStore.save only persists real habits/completions (isUserCompletion).
    private func realHabit(_ name: String, journeyID: String? = nil) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, createdAt: .now, isDemo: false, sharedJourneyID: journeyID)
    }

    private func container() throws -> ModelContainer {
        let config = ModelConfiguration("shared-scoring-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(for: PersonalStore.schema, configurations: config)
    }

    @Test func aSharedCompletionStaysExcludedAfterAReload() throws {
        let shared = try container()
        let store = PersonalStore(owner: "test-owner", container: shared)
        let name = "wahj.tests.shared-scoring.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let journeyHabit = realHabit("Gym", journeyID: "J1")
        let soloHabit = realHabit("Read")

        let device1 = HabitStore(testHabits: [journeyHabit, soloHabit],
                                 defaults: UserDefaults(suiteName: name)!, store: store)
        device1.toggleDone(device1.habits.first { $0.name == "Gym" }!)
        device1.toggleDone(device1.habits.first { $0.name == "Read" }!)
        #expect(device1.constellations.total == HabitProgress.pointsPerCompletion)   // only Read's +5

        // Simulate a relaunch: a fresh HabitStore reads the same PersonalStore container.
        let freshStore = PersonalStore(owner: "test-owner", container: shared)
        let name2 = "wahj.tests.shared-scoring.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name2) }
        let device2 = HabitStore(testHabits: [], defaults: UserDefaults(suiteName: name2)!, store: freshStore)
        device2.reloadFromStore()

        #expect(device2.habits.count == 2)
        #expect(device2.constellations.total == HabitProgress.pointsPerCompletion)
    }
}
