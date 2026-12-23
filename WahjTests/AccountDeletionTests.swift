//
//  AccountDeletionTests.swift
//  WahjTests
//
//  Account deletion never reports success while data may remain (a failed read or save
//  counts as a failure), keeps its order (friends, then personal data, then this device's
//  settings and the sign-out), and a failed habit save keeps the habit for the next save.
//  Stores are in memory; nothing touches iCloud.
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct AccountDeletionTests {
    private let owner = "apple-test-delete-\(UUID().uuidString)"
    private let other = "apple-test-other-\(UUID().uuidString)"

    private func container() throws -> ModelContainer {
        let config = ModelConfiguration("delete-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(for: PersonalStore.schema, configurations: config)
    }

    private func habit(_ name: String) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false,
              reminderTime: .now, durationDays: 21, dailyGoal: 1)
    }

    // A habit, a completion and a profile for the store's owner.
    private func fill(_ store: PersonalStore, _ name: String, in shared: ModelContainer, owner: String) throws {
        let saved = habit(name)
        store.save(habits: [saved])
        var log = HabitLog()
        log.records.append(CompletionRecord(habitID: saved.id, day: DayKey.key(for: .now), constellationIndex: 0,
                                            recordedAt: .now))
        store.save(log: log)
        let context = ModelContext(shared)
        let profile = StoredProfile(owner: owner)
        profile.displayName = name
        context.insert(profile)
        try context.save()
    }

    private func fill(_ shared: ModelContainer, _ owner: String, _ name: String) throws {
        try fill(PersonalStore(owner: owner, container: shared), name, in: shared, owner: owner)
    }

    private func count(_ shared: ModelContainer, _ owner: String) throws -> Int {
        let context = ModelContext(shared)
        return try context.fetchCount(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner }))
            + context.fetchCount(FetchDescriptor<StoredCompletion>(predicate: #Predicate { $0.owner == owner }))
            + context.fetchCount(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner }))
    }

    @Test func deletingRemovesEverythingOfThisAccountOnly() throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        try fill(shared, other, "Walk")
        #expect(try count(shared, owner) == 3)

        #expect(PersonalStore(owner: owner, container: shared).deleteAllData())
        #expect(try count(shared, owner) == 0)
        #expect(try count(shared, other) == 3)                        // another account untouched
    }

    @Test func aFailedReadIsNeverReportedAsDeleted() throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let store = PersonalStore(owner: owner, container: shared)
        store.failsReadsForTesting = true

        #expect(!store.deleteAllData())
        #expect(try count(shared, owner) == 3)                        // nothing half-deleted
    }

    @Test func aFailedSaveIsNeverReportedAsDeleted() throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let store = PersonalStore(owner: owner, container: shared)
        store.failsSavesForTesting = true

        #expect(!store.deleteAllData())
        #expect(try count(shared, owner) == 3)
    }

    // A habit save that fails is logged, nothing is stored, and the next save writes it.
    @Test func aFailedHabitSaveIsLoggedAndTheNextSaveWritesIt() throws {
        let shared = try container()
        let store = PersonalStore(owner: owner, container: shared)
        let read = habit("Read")
        store.failsSavesForTesting = true
        store.save(habits: [read])
        #expect(store.saveFailures == 1)
        #expect(try count(shared, owner) == 0)

        store.failsSavesForTesting = false
        store.save(habits: [read])
        #expect(store.saveFailures == 1)
        #expect(try count(shared, owner) == 1)
    }

    // MARK: Order

    private struct FriendsFailed: Error {}

    private func accountSettings() -> UserDefaults {
        let account = UserDefaults(suiteName: "wahj.account.\(owner)")!
        account.set("Sara", forKey: "displayName")
        return account
    }

    @Test func friendsFailingStopsBeforeAnythingElseIsDeleted() async throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let account = accountSettings()
        let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
        var steps: [String] = []

        await #expect(throws: AccountDeletionError.self) {
            try await AccountDeletion.deleteAccount(
                owner: owner,
                deleteFriendsData: { steps.append("friends"); throw FriendsFailed() },
                personalStore: { steps.append("personal"); return PersonalStore(owner: owner, container: shared) },
                settings: settings, signOut: { steps.append("signOut") })
        }
        #expect(steps == ["friends"])
        #expect(try count(shared, owner) == 3)
        #expect(account.string(forKey: "displayName") == "Sara")
        #expect(!settings.bool(forKey: AccountDeletion.justDeletedKey))
        UserDefaults().removePersistentDomain(forName: "wahj.account.\(owner)")
    }

    @Test func personalDataFailingKeepsTheSettingsAndTheSession() async throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let account = accountSettings()
        let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
        let store = PersonalStore(owner: owner, container: shared)
        store.failsReadsForTesting = true
        var steps: [String] = []

        await #expect(throws: AccountDeletionError.self) {
            try await AccountDeletion.deleteAccount(
                owner: owner,
                deleteFriendsData: { steps.append("friends") },
                personalStore: { steps.append("personal"); return store },
                settings: settings, signOut: { steps.append("signOut") })
        }
        #expect(steps == ["friends", "personal"])                      // no sign-out
        #expect(try count(shared, owner) == 3)
        #expect(account.string(forKey: "displayName") == "Sara")
        #expect(!settings.bool(forKey: AccountDeletion.justDeletedKey))
        UserDefaults().removePersistentDomain(forName: "wahj.account.\(owner)")
    }

    // Sign in with Apple is revoked before anything else; if that fails or is cancelled,
    // nothing is deleted and the session stays.
    @Test func revokingFailingOrCancelledDeletesNothing() async throws {
        for failure in [AppleTokenRevocation.Failure.server(502), .cancelled] {
            let shared = try container()
            try fill(shared, owner, "Read")
            let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
            var steps: [String] = []
            do {
                try await AccountDeletion.deleteAccount(
                    owner: owner,
                    revokeAppleSignIn: { steps.append("revoke"); throw failure },
                    deleteFriendsData: { steps.append("friends") },
                    personalStore: { steps.append("personal"); return PersonalStore(owner: owner, container: shared) },
                    settings: settings, signOut: { steps.append("signOut") })
                Issue.record("deletion reported success")
            } catch AccountDeletionError.appleSignInCancelled {
                #expect(failure == .cancelled)
            } catch AccountDeletionError.appleSignIn {
                #expect(failure == .server(502))
            }
            #expect(steps == ["revoke"])
            #expect(try count(shared, owner) == 3)
            #expect(!settings.bool(forKey: AccountDeletion.justDeletedKey))
        }
    }

    @Test func revokingComesFirstInASuccessfulDeletion() async throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
        var steps: [String] = []

        try await AccountDeletion.deleteAccount(
            owner: owner,
            revokeAppleSignIn: { steps.append("revoke") },
            deleteFriendsData: { steps.append("friends") },
            personalStore: { steps.append("personal"); return PersonalStore(owner: owner, container: shared) },
            settings: settings, signOut: { steps.append("signOut") })

        #expect(steps == ["revoke", "friends", "personal", "signOut"])
        #expect(try count(shared, owner) == 0)
    }

    // Guest ("local") and any other non-account owner can never reach deletion, even if a
    // caller forgets its own UI-level check (2026-12-24: the guest Delete Account fix).
    @Test func guestOrAnyNonAccountOwnerIsRefused() async throws {
        for notAnAccount in [AppIdentity.localOwner, "icloud-some-legacy-id", ""] {
            let shared = try container()
            try fill(shared, notAnAccount, "Read")
            let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
            var steps: [String] = []

            do {
                try await AccountDeletion.deleteAccount(
                    owner: notAnAccount,
                    revokeAppleSignIn: { steps.append("revoke") },
                    deleteFriendsData: { steps.append("friends") },
                    personalStore: { steps.append("personal"); return PersonalStore(owner: notAnAccount, container: shared) },
                    settings: settings, signOut: { steps.append("signOut") })
                Issue.record("deletion reported success for \(notAnAccount)")
            } catch AccountDeletionError.notAnAccount {
                // expected
            }
            #expect(steps.isEmpty)                              // nothing ran, not even revocation
            #expect(try count(shared, notAnAccount) == 3)        // nothing deleted
            #expect(!settings.bool(forKey: AccountDeletion.justDeletedKey))
        }
    }

    @Test func aSuccessfulDeletionRunsEveryStepInOrder() async throws {
        let shared = try container()
        try fill(shared, owner, "Read")
        let account = accountSettings()
        let settings = UserDefaults(suiteName: "wahj.tests.delete.\(UUID().uuidString)")!
        var steps: [String] = []

        try await AccountDeletion.deleteAccount(
            owner: owner,
            deleteFriendsData: { steps.append("friends") },
            personalStore: { steps.append("personal"); return PersonalStore(owner: owner, container: shared) },
            settings: settings, signOut: { steps.append("signOut") })

        #expect(steps == ["friends", "personal", "signOut"])
        #expect(try count(shared, owner) == 0)
        #expect(account.string(forKey: "displayName") == nil)          // the account's settings went
        #expect(settings.bool(forKey: AccountDeletion.justDeletedKey))
    }
}
