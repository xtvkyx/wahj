//
//  SharedHabitDeletionTests.swift
//  WahjTests
//
//  Bug: deleting a shared habit directly (My Habits swipe-delete) removed it here but never told
//  CloudKit, so the person stayed an active journey member forever and kept being cheered for a
//  journey Friends showed nothing of (zero friends, repeated "a friend is encouraging you" pushes,
//  reported independently of this device). HabitStore now tells sharedHabitDeletionObserver, and
//  JourneyService (Shared/SharedJourneys.swift) uses it to leave the journey; a refresh also leaves
//  any active membership that goes without a linked habit for a while, healing one left over from
//  before this fix.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct SharedHabitDeletionTests {
    private func habit(_ name: String, journeyID: String? = nil) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, isDemo: true, sharedJourneyID: journeyID)
    }

    @Test func deletingASharedHabitNotifiesTheObserver() {
        let shared = habit("Gym", journeyID: "J1")
        let store = HabitStore(previewHabits: [shared])
        var notified: Habit?
        store.sharedHabitDeletionObserver = { notified = $0 }
        store.delete(store.habits[0])
        #expect(store.habits.isEmpty)
        #expect(notified?.sharedJourneyID == "J1")
    }

    @Test func deletingAnOrdinaryHabitNeverCallsIt() {
        let solo = habit("Read")
        let store = HabitStore(previewHabits: [solo])
        var called = false
        store.sharedHabitDeletionObserver = { _ in called = true }
        store.delete(store.habits[0])
        #expect(store.habits.isEmpty)
        #expect(!called)
    }

    // MARK: Healing a membership left active with no linked habit (JourneyService.isOrphanedMembership)

    @Test func aFreshlyMissingHabitIsNotYetOrphaned() {
        #expect(!JourneyService.isOrphanedMembership(missingHabitSince: nil))
        #expect(!JourneyService.isOrphanedMembership(missingHabitSince: .now))
    }

    @Test func aSecondDeviceStillSyncingHasRoomBeforeItsTreatedAsOrphaned() {
        let now = Date()
        // Five minutes without the habit (plausible personal-sync lag): not orphaned yet.
        let since = now.addingTimeInterval(-5 * 60)
        #expect(!JourneyService.isOrphanedMembership(missingHabitSince: since, now: now))
    }

    @Test func aLongGoneHabitIsTreatedAsOrphaned() {
        let now = Date()
        let since = now.addingTimeInterval(-(JourneyService.orphanedMembershipGrace + 1))
        #expect(JourneyService.isOrphanedMembership(missingHabitSince: since, now: now))
    }
}
