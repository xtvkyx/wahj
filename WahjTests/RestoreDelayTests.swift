//
//  RestoreDelayTests.swift
//  WahjTests
//
//  The Debug-only restore delay (`-WahjDelayRestore`, for the T3/T4/T3b device test): what iCloud
//  delivers during the delay stays in the store untouched and unread by the app, and is applied
//  exactly once when the delay ends. Without the launch option nothing is delayed.
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct RestoreDelayTests {
    private let owner = "test-owner"
    private let start = Date(timeIntervalSince1970: 1_000_000)

    @Test func withoutTheLaunchOptionNothingIsDelayed() {
        var delay = RestoreDelay(seconds: 0)
        let end = delay.start(at: start)
        let held = delay.hold(.reload, now: start)
        let released = delay.release(now: start.addingTimeInterval(500))
        #expect(end == nil)
        #expect(!held)
        #expect(released == nil)
    }

    @Test func arrivalsAreKeptMergedAndReleasedOnce() {
        var delay = RestoreDelay(seconds: 120)
        let end = delay.start(at: start)
        let secondStart = delay.start(at: start.addingTimeInterval(5))
        #expect(end == start.addingTimeInterval(120))
        #expect(secondStart == nil)                                           // starts once

        let first = delay.hold(.reload, now: start.addingTimeInterval(10))
        let second = delay.hold([.reload, .downloadFinished], now: start.addingTimeInterval(30))
        let third = delay.hold(.imported, now: start.addingTimeInterval(60))
        let early = delay.release(now: start.addingTimeInterval(119))
        #expect(first && second && third)
        #expect(early == nil)                                                 // not yet

        let released = delay.release(now: start.addingTimeInterval(120))
        let again = delay.release(now: start.addingTimeInterval(200))
        let heldAfter = delay.hold(.reload, now: start.addingTimeInterval(130))
        #expect(released == [.reload, .downloadFinished, .imported])
        #expect(again == nil)                                                 // only once
        #expect(!heldAfter)                                                   // afterwards: handled at once
    }

    // End to end in the app's store: a profile that arrived from iCloud during the delay stays in
    // the store, the app doesn't apply it until the delay ends, then applies it once.
    @Test func dataArrivingDuringTheDelayIsKeptAndAppliedOnceAfterwards() throws {
        let config = ModelConfiguration("delay-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let shared = try ModelContainer(for: PersonalStore.schema, configurations: config)
        let name = "wahj.tests.delay.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { UserDefaults().removePersistentDomain(forName: name) }

        let app = HabitStore(testHabits: [], defaults: defaults,
                             store: PersonalStore(owner: owner, container: shared))
        app.restoreDelay = RestoreDelay(seconds: 120)
        // The real clock: receiving checks the delay against the current time.
        let start = Date.now
        _ = app.restoreDelay.start(at: start)

        // The account's profile arrives (as Core Data stores an iCloud download).
        let context = ModelContext(shared)
        let arrived = StoredProfile(owner: owner)
        arrived.displayName = "Sara"
        arrived.selectedStarIndex = 3
        arrived.hasCompletedOnboarding = true
        arrived.updatedAt = start.addingTimeInterval(-3600)
        context.insert(arrived)
        try context.save()

        // During the delay: held (twice, merged), not applied, and still in the store.
        app.receiveCloudData(.reload)
        app.receiveCloudData([.reload, .downloadFinished])
        #expect(defaults.string(forKey: "displayName") != "Sara")
        let owner = self.owner
        let stored = try ModelContext(shared).fetch(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner }))
        #expect(stored.contains { $0.displayName == "Sara" && $0.selectedStarIndex == 3 })

        app.releaseRestoreDelay(now: start.addingTimeInterval(119))
        #expect(defaults.string(forKey: "displayName") != "Sara")             // not before the end

        // The delay ends: applied now.
        app.releaseRestoreDelay(now: start.addingTimeInterval(120))
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(defaults.integer(forKey: "selectedStarIndex") == 3)

        // Once only: releasing again doesn't apply it a second time.
        defaults.set("Changed here", forKey: "displayName")
        app.releaseRestoreDelay(now: start.addingTimeInterval(300))
        #expect(defaults.string(forKey: "displayName") == "Changed here")
    }
}
