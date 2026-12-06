//
//  AccountRestorationTests.swift
//  WahjTests
//
//  A returning user on a new device: the restoring wait always ends, profile writes wait for
//  the account's profile, and the synced name, look and star are never replaced by a newer,
//  half-finished or re-onboarding profile. Profiles are merged, never deleted.
//  (In-memory stores and throwaway defaults, never iCloud.)
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct AccountRestorationTests {
    // MARK: The wait always resolves

    @Test func profileArrivalEndsTheWaitAndReleasesWrites() {
        var r = AccountRestoration()
        r.start()
        #expect(r.isWaiting && r.holdsProfileWrites)
        r.handle(.profileArrived)
        #expect(!r.isWaiting && !r.holdsProfileWrites)
    }

    @Test func downloadFinishingEndsTheWaitEvenWithNothingThere() {
        var r = AccountRestoration()
        r.start()
        r.handle(.downloadFinished)
        #expect(!r.isWaiting && !r.holdsProfileWrites)
    }

    @Test func timeoutEndsTheSpinnerButKeepsWritesHeldUntilTheData() {
        var r = AccountRestoration()
        r.start()
        r.handle(.timedOut)
        #expect(!r.isWaiting)
        #expect(r.holdsProfileWrites)
        r.handle(.downloadFinished)
        #expect(!r.holdsProfileWrites)
    }

    @Test func eventsAfterResolvingChangeNothing() {
        var r = AccountRestoration()
        r.start()
        r.handle(.profileArrived)
        r.handle(.timedOut)
        r.handle(.downloadFinished)
        #expect(!r.isWaiting && !r.holdsProfileWrites)
    }

    @Test func theTimeoutIsTwentySeconds() {
        #expect(AccountRestoration.timeout == .seconds(20))
    }

    // MARK: Helpers

    private let owner = "test-owner"

    private func container() throws -> ModelContainer {
        let config = ModelConfiguration("restore-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(for: PersonalStore.schema, configurations: config)
    }

    private func suite() -> UserDefaults {
        UserDefaults(suiteName: "wahj.tests.restore.\(UUID().uuidString)")!
    }

    private func store(_ shared: ModelContainer) -> PersonalStore {
        PersonalStore(owner: owner, container: shared)
    }

    private func profileCount(_ shared: ModelContainer) throws -> Int {
        let owner = self.owner
        return try ModelContext(shared).fetchCount(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner }))
    }

    private func names(_ shared: ModelContainer) throws -> [String] {
        let owner = self.owner
        return try ModelContext(shared).fetch(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner }))
            .map(\.displayName).sorted()
    }

    // A profile record as it arrives from another device.
    private func arrive(_ shared: ModelContainer, name: String, star: Int = 0, onboarded: Bool = true,
                        appearance: String = "", theme: String = "", at date: Date) throws {
        let context = ModelContext(shared)
        let profile = StoredProfile(owner: owner)
        profile.displayName = name
        profile.selectedStarIndex = star
        profile.hasCompletedOnboarding = onboarded
        profile.appearance = appearance
        profile.colorTheme = theme
        profile.updatedAt = date
        context.insert(profile)
        try context.save()
    }

    // Device A's profile: Sara, Navy, light, star 3, onboarded.
    private func deviceAProfile(_ shared: ModelContainer, at date: Date = .now.addingTimeInterval(-3600)) throws {
        try arrive(shared, name: "Sara", star: 3, appearance: "light", theme: "navy", at: date)
    }

    // MARK: Merging

    @Test func aNewerUnfinishedProfileDoesNotReplaceTheSyncedOne() throws {
        let shared = try container()
        try deviceAProfile(shared)
        try arrive(shared, name: "Local", onboarded: false, at: .now.addingTimeInterval(60))

        let defaults = suite(), settings = suite()
        store(shared).applyProfile(to: defaults, settings: settings)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(defaults.bool(forKey: "hasCompletedOnboarding"))
        #expect(defaults.integer(forKey: "selectedStarIndex") == 3)
        #expect(settings.string(forKey: "appearance") == "light")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")

        store(shared).saveProfile(from: defaults, settings: settings)
        #expect(try profileCount(shared) == 2)          // nothing deleted
    }

    @Test func missingFieldsAreFilledFromTheOtherProfile() throws {
        let shared = try container()
        try arrive(shared, name: "Sara", at: .now.addingTimeInterval(-60))
        try arrive(shared, name: "", onboarded: false, theme: "navy", at: .now)
        let defaults = suite(), settings = suite()
        store(shared).applyProfile(to: defaults, settings: settings)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")
    }

    @Test func readingAnEmptyStoreCreatesNoProfile() throws {
        let shared = try container()
        let s = store(shared)
        #expect(!s.hasSyncedProfile && !s.hasAccountData)
        s.applyProfile(to: suite(), settings: suite())
        #expect(try profileCount(shared) == 0)
    }

    @Test func savingWritesOnlyWhatChangedAndOnlyOnce() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let defaults = suite(), settings = suite()
        let s = store(shared)
        s.applyProfile(to: defaults, settings: settings)
        s.saveProfile(from: defaults, settings: settings)        // nothing differs: no write
        #expect(try profileCount(shared) == 1)
        let before = try ModelContext(shared).fetch(FetchDescriptor<StoredProfile>()).first?.updatedAt
        s.saveProfile(from: defaults, settings: settings)
        let after = try ModelContext(shared).fetch(FetchDescriptor<StoredProfile>()).first?.updatedAt
        #expect(before == after)
    }

    // MARK: Restoring: apply the account's profile first, then save

    @Test func restoredValuesAreAppliedBeforeThisDevicesSettingsAreSaved() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let s = store(shared)
        let defaults = suite(), settings = suite()
        defaults.set("Local", forKey: "displayName")
        s.applyProfile(to: defaults, settings: settings)
        s.saveProfile(from: defaults, settings: settings)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")
        #expect(try names(shared) == ["Sara"])
    }

    @Test func aLookChosenOnThisDeviceWinsAndTheUntouchedOneIsRestored() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let s = store(shared)
        let defaults = suite(), settings = suite()
        settings.set("purple", forKey: ColorTheme.storageKey)
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: settings)
        s.applyProfile(to: defaults, settings: settings)
        s.saveProfile(from: defaults, settings: settings)
        #expect(settings.string(forKey: ColorTheme.storageKey) == "purple")
        #expect(settings.string(forKey: "appearance") == "light")
    }

    @Test func aStoredDefaultWithoutAChoiceIsNotAChoice() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let defaults = suite(), settings = suite()
        settings.set("purple", forKey: ColorTheme.storageKey)
        store(shared).applyProfile(to: defaults, settings: settings)
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")
    }

    // MARK: The account's profile arrives after onboarding finished on this device

    // Device B: the wait found nothing, onboarding finished as "Local", star 0 (the default).
    private func provisionalDeviceB(_ shared: ModelContainer, since: Date) -> (PersonalStore, UserDefaults, UserDefaults) {
        let s = store(shared), defaults = suite(), settings = suite()
        s.beginProvisionalProfile(since: since, settings: settings)
        defaults.set("Local", forKey: "displayName")
        defaults.set(true, forKey: "hasCompletedOnboarding")
        defaults.set(0, forKey: "selectedStarIndex")
        s.saveProfile(from: defaults, settings: settings)
        return (s, defaults, settings)
    }

    @Test func aLateProfileKeepsItsNameStarAndUntouchedLook() throws {
        let shared = try container()
        let (b, defaults, settings) = provisionalDeviceB(shared, since: .now.addingTimeInterval(-30))
        try deviceAProfile(shared)                       // arrives late (saved earlier on A)
        b.applyProfile(to: defaults, settings: settings)

        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(defaults.integer(forKey: "selectedStarIndex") == 3)
        #expect(settings.string(forKey: "appearance") == "light")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")
        #expect(try names(shared) == ["Sara", "Sara"])   // B's record took A's values; nothing deleted
        #expect(!b.isProvisional(settings: settings))
    }

    @Test func aLateProfileKeepsALookChosenOnThisDevice() throws {
        let shared = try container()
        let since = Date.now.addingTimeInterval(-30)
        let s = store(shared), defaults = suite(), settings = suite()
        s.beginProvisionalProfile(since: since, settings: settings)
        defaults.set("Local", forKey: "displayName")
        defaults.set(true, forKey: "hasCompletedOnboarding")
        settings.set("purple", forKey: ColorTheme.storageKey)
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: settings)  // after `since`
        s.saveProfile(from: defaults, settings: settings)

        try deviceAProfile(shared)
        s.applyProfile(to: defaults, settings: settings)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "purple")   // chosen on B
        #expect(settings.string(forKey: "appearance") == "light")             // untouched: A's
    }

    @Test func aLateProfileReplacesADefaultThatWasOnlyStored() throws {
        let shared = try container()
        let s = store(shared), defaults = suite(), settings = suite()
        s.beginProvisionalProfile(since: .now.addingTimeInterval(-30), settings: settings)
        defaults.set("Local", forKey: "displayName")
        defaults.set(true, forKey: "hasCompletedOnboarding")
        settings.set("purple", forKey: ColorTheme.storageKey)    // stored, never chosen
        s.saveProfile(from: defaults, settings: settings)

        try deviceAProfile(shared)
        s.applyProfile(to: defaults, settings: settings)
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")
    }

    @Test func anotherDeviceDoesNotEchoAProvisionalNameIntoItsOwnRecord() throws {
        let shared = try container()
        // Device A owns its record (Sara).
        let a = store(shared), aDefaults = suite(), aSettings = suite()
        aDefaults.set("Sara", forKey: "displayName")
        aDefaults.set(true, forKey: "hasCompletedOnboarding")
        aDefaults.set(3, forKey: "selectedStarIndex")
        a.saveProfile(from: aDefaults, settings: aSettings)
        // B's not-yet-reconciled "Local" (finished onboarding, newer) reaches A.
        try arrive(shared, name: "Local", at: .now.addingTimeInterval(60))

        a.applyProfile(to: aDefaults, settings: aSettings)     // A briefly shows "Local"
        a.saveProfile(from: aDefaults, settings: aSettings)    // ... but doesn't write it back
        #expect(try names(shared) == ["Local", "Sara"])         // A's own record is still Sara
    }

    @Test func theNoteExpiresOnlyAfterAnUploadAndADownloadWithNothingElse() throws {
        let shared = try container()
        let (b, _, settings) = provisionalDeviceB(shared, since: .now.addingTimeInterval(-30))
        b.expireProvisionalIfAlone(settings: settings)
        #expect(b.isProvisional(settings: settings))            // not uploaded yet
        b.noteProfileUploaded(settings: settings)
        b.expireProvisionalIfAlone(settings: settings)
        #expect(!b.isProvisional(settings: settings))           // the account's only profile

        // A different profile arriving later is merged normally: B's record isn't rewritten.
        try arrive(shared, name: "Other", at: .now.addingTimeInterval(-3600))
        b.applyProfile(to: suite(), settings: settings)
        #expect(try names(shared) == ["Local", "Other"])
    }

    @Test func theNoteStaysWhileAnotherProfileIsThere() throws {
        let shared = try container()
        let (b, _, settings) = provisionalDeviceB(shared, since: .now.addingTimeInterval(-30))
        b.noteProfileUploaded(settings: settings)
        try deviceAProfile(shared)
        b.expireProvisionalIfAlone(settings: settings)          // not alone: the arrived one is reconciled first
        #expect(b.isProvisional(settings: settings))
        b.applyProfile(to: suite(), settings: settings)
        #expect(try names(shared) == ["Sara", "Sara"])
    }

    // MARK: Star

    @Test func starZeroFromAFinishedOnboardingIsKept() throws {
        let shared = try container()
        try arrive(shared, name: "Sara", star: 0, onboarded: true, at: .now.addingTimeInterval(-60))
        try arrive(shared, name: "", star: 2, onboarded: false, at: .now)
        let defaults = suite()
        store(shared).applyProfile(to: defaults, settings: suite())
        #expect(defaults.integer(forKey: "selectedStarIndex") == 0)
    }

    @Test func betweenTwoFinishedProfilesTheNewestStarWins() throws {
        let shared = try container()
        try arrive(shared, name: "Sara", star: 1, at: .now.addingTimeInterval(-60))
        try arrive(shared, name: "Sara", star: 4, at: .now)
        let defaults = suite()
        store(shared).applyProfile(to: defaults, settings: suite())
        #expect(defaults.integer(forKey: "selectedStarIndex") == 4)
    }

    // MARK: Look stamp

    @Test func applyingARestoredLookIsNotAChoiceButChangingItIs() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let settings = suite()
        store(shared).applyProfile(to: suite(), settings: settings)
        // WahjApp sees the theme change to the restored value.
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "navy", settings: settings)
        #expect(settings.object(forKey: PersonalStore.choiceKey(ColorTheme.storageKey)) == nil)
        #expect(settings.object(forKey: PersonalStore.deviceSettingsChangedKey) == nil)
        // The person then picks Purple.
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: settings)
        #expect(settings.object(forKey: PersonalStore.choiceKey(ColorTheme.storageKey)) != nil)
    }

    // MARK: The provisional note's lifecycle (written when the wait starts)

    @Test func theNoteIsBegunWhenTheWaitStarts() {
        var r = AccountRestoration()
        #expect(r.start() == .begin)
    }

    @Test func onlyAFreshAccountWaits() {
        #expect(AccountRestoration.needsRestore(isSyncing: true, hasAccountData: false))
        #expect(!AccountRestoration.needsRestore(isSyncing: true, hasAccountData: true))     // returning user
        #expect(!AccountRestoration.needsRestore(isSyncing: false, hasAccountData: false))   // no iCloud
    }

    @Test func emptyDownloadFailedSetupAndTimeoutKeepTheNote() {
        var r = AccountRestoration()
        r.start()
        #expect(r.handle(.timedOut) == .keep)
        #expect(r.handle(.downloadFinished) == .keep)     // also what a failed setup sends
        var s = AccountRestoration()
        s.start()
        #expect(s.handle(.downloadFinished) == .keep)
    }

    @Test func aProfileArrivingDuringTheWaitClearsTheNote() throws {
        var r = AccountRestoration()
        r.start()
        #expect(r.handle(.profileArrived) == .clear)

        // In the store: the note was written at the start; nothing was saved while waiting.
        let shared = try container()
        let s = store(shared), defaults = suite(), settings = suite()
        s.beginProvisionalProfile(since: .now.addingTimeInterval(-10), settings: settings)
        try deviceAProfile(shared)
        s.applyProfile(to: defaults, settings: settings)
        #expect(!s.isProvisional(settings: settings))
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(try names(shared) == ["Sara"])                 // no provisional record, no adoption
    }

    @Test func aFailedSetupDoesNotEraseTheNote() throws {
        let shared = try container()
        let s = store(shared), settings = suite()
        s.beginProvisionalProfile(since: .now.addingTimeInterval(-10), settings: settings)
        // Setup failed: the wait ends (download finished) and the app applies and saves.
        s.applyProfile(to: suite(), settings: settings)
        s.saveProfile(from: suite(), settings: settings)
        #expect(s.isProvisional(settings: settings))
        #expect(try profileCount(shared) == 0)
    }

    @Test func aReturningUserGetsNoNote() throws {
        let shared = try container()
        try deviceAProfile(shared)
        let s = store(shared)
        #expect(s.hasAccountData)
        #expect(!AccountRestoration.needsRestore(isSyncing: true, hasAccountData: s.hasAccountData))
        #expect(!s.isProvisional(settings: suite()))
    }

    // Timed out, onboarded (writes still held), app closed; relaunched; then the account's
    // profile arrives. `chooseTheme`: Purple picked on this device during onboarding.
    private func timeoutRelaunchThenLateProfile(chooseTheme: Bool) throws -> (UserDefaults, UserDefaults, ModelContainer, PersonalStore) {
        let shared = try container()
        let defaults = suite(), settings = suite()

        // First launch: the wait starts (note written), times out; onboarding finishes while
        // profile writes are held, so only the habit reaches the store.
        let first = store(shared)
        first.beginProvisionalProfile(since: .now.addingTimeInterval(-30), settings: settings)
        defaults.set("Local", forKey: "displayName")
        defaults.set(true, forKey: "hasCompletedOnboarding")
        defaults.set(0, forKey: "selectedStarIndex")
        if chooseTheme {
            settings.set("purple", forKey: ColorTheme.storageKey)
            PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: settings)
        }
        first.save(habits: [Habit(name: "Read", icon: "book", days: Set(0...6), reminderEnabled: false,
                                  reminderTime: .now, durationDays: 21, dailyGoal: 1, createdAt: .now, isDemo: false)])
        #expect(try profileCount(shared) == 0)

        // Relaunch: a new store; the account now has data (the habit), so no new wait. The
        // note is still there, so HabitStore applies first, then saves.
        let relaunched = store(shared)
        #expect(relaunched.hasAccountData)
        #expect(relaunched.isProvisional(settings: settings))
        relaunched.applyProfile(to: defaults, settings: settings)
        relaunched.saveProfile(from: defaults, settings: settings)
        #expect(try names(shared) == ["Local"])

        // The account's profile arrives.
        try deviceAProfile(shared)
        relaunched.applyProfile(to: defaults, settings: settings)
        return (defaults, settings, shared, relaunched)
    }

    @Test func afterTimeoutAndRelaunchALateProfileIsAdopted() throws {
        let (defaults, settings, shared, s) = try timeoutRelaunchThenLateProfile(chooseTheme: false)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(defaults.integer(forKey: "selectedStarIndex") == 3)
        #expect(settings.string(forKey: "appearance") == "light")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "navy")   // untouched: A's
        #expect(try names(shared) == ["Sara", "Sara"])                        // adopted, nothing deleted
        #expect(!s.isProvisional(settings: settings))
    }

    @Test func afterTimeoutAndRelaunchALookChosenHereIsKept() throws {
        let (defaults, settings, _, _) = try timeoutRelaunchThenLateProfile(chooseTheme: true)
        #expect(defaults.string(forKey: "displayName") == "Sara")
        #expect(settings.string(forKey: ColorTheme.storageKey) == "purple")  // chosen after the wait began
        #expect(settings.string(forKey: "appearance") == "light")            // untouched: A's
    }
}

