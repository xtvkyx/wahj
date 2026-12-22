//
//  PersonalStore.swift
//  Shared
//
//  SwiftData storage for one account's personal data (habits, completion log,
//  taps, forgiven days, streak-saver months). HabitStore keeps its interface;
//  this replaces where it saves.
//
//  The models are CloudKit-compatible (every property has a default, no unique
//  constraints, no required relationships). Personal iCloud sync is on (the private
//  database, see `container`); without iCloud the same store opens local-only.
//
//  Saving never deletes what isn't in memory: changes from another device can reach the
//  store before HabitStore re-reads it, and deleting "what memory doesn't have" erased them.
//  Only the user's own deletions (deleteHabit, deleteCompletion) remove records.
//
//  Safety:
//   - Before the first import, the old data is written to a backup file that is never deleted.
//   - The old UserDefaults data is never deleted; HabitStore keeps writing it too during the
//     transition, so an older build still finds everything (rollback).
//   - The import uses fixed IDs and is marked done only after it's saved and counted,
//     so an interrupted import simply runs again without duplicates.
//

import Foundation
import SwiftData
import CoreData
import os

// MARK: - Models

@Model
final class StoredHabit {
    var id: UUID = UUID()
    var owner: String = ""
    var order: Int = 0
    var name: String = ""
    var icon: String = "book"
    var days: [Int] = []
    var reminderEnabled: Bool = false
    var reminderTime: Date = Date.now
    var durationDays: Int = 21
    var dailyGoal: Int = 1
    var createdAt: Date?
    var lastResolvedDate: Date?
    var favorite: Bool?
    var constellationIndex: Int?
    var journeyStartDate: Date?
    var baselineCompletedDays: Int?
    var sharedJourneyID: String?

    init(owner: String, id: UUID) {
        self.owner = owner
        self.id = id
    }
}

// One completed day of one habit (the day counts once, even if stored twice).
@Model
final class StoredCompletion {
    var owner: String = ""
    var habitID: UUID = UUID()
    var day: String = ""
    var constellationIndex: Int = 0
    var recordedAt: Date = Date.now
    // Was the habit linked to a friends journey when this day was completed: these points
    // belong only to the shared star, never to My Sky (see CompletionRecord.isShared).
    var isShared: Bool = false

    init(owner: String, habitID: UUID, day: String, constellationIndex: Int, recordedAt: Date, isShared: Bool = false) {
        self.owner = owner
        self.habitID = habitID
        self.day = day
        self.constellationIndex = constellationIndex
        self.recordedAt = recordedAt
        self.isShared = isShared
    }
}

// One "+" tap (or the star, with the needed amount). Each tap has its own ID.
@Model
final class StoredTap {
    var id: UUID = UUID()
    var owner: String = ""
    var habitID: UUID = UUID()
    var day: String = ""
    var amount: Int = 1
    var undone: Bool = false
    var tappedAt: Date = Date.now

    init(owner: String, habitID: UUID, day: String, amount: Int) {
        self.owner = owner
        self.habitID = habitID
        self.day = day
        self.amount = amount
    }
}

@Model
final class StoredForgivenDay {
    var owner: String = ""
    var habitID: UUID = UUID()
    var day: String = ""

    init(owner: String, habitID: UUID, day: String) {
        self.owner = owner
        self.habitID = habitID
        self.day = day
    }
}

// The streak saver: one use per calendar month ("yyyy-MM").
@Model
final class StoredSaverUse {
    var owner: String = ""
    var month: String = ""
    var usedAt: Date = Date.now

    init(owner: String, month: String, usedAt: Date) {
        self.owner = owner
        self.month = month
        self.usedAt = usedAt
    }
}

// Written only after the import from the old storage was saved and verified.
@Model
final class StoredMigration {
    var owner: String = ""
    var migratedAt: Date = Date.now
    var habitCount: Int = 0
    var completionCount: Int = 0

    init(owner: String, habitCount: Int, completionCount: Int) {
        self.owner = owner
        self.habitCount = habitCount
        self.completionCount = completionCount
    }
}

// MARK: - Store

// The account's synced settings (name, onboarding, chosen star, celebrations, appearance, color theme).
// The screens keep reading them with @AppStorage; HabitStore mirrors them here.
@Model
final class StoredProfile {
    var owner: String = ""
    var displayName: String = ""
    var hasCompletedOnboarding: Bool = false
    var selectedStarIndex: Int = 0
    var celebrated: String = ""          // "0,1" — constellations whose celebration played
    var appearance: String = ""
    var colorTheme: String = ""         // "purple" (older builds: "navy", read as Purple); empty: not chosen yet
    var updatedAt: Date = Date.distantPast

    init(owner: String) {
        self.owner = owner
    }
}

@MainActor
final class PersonalStore {
    let owner: String
    private let container: ModelContainer
    private var context: ModelContext

    // What this store has seen: read on the last load, or inserted here and saved. A record that
    // is in memory but missing from the store was deleted on another device if it was seen
    // (it isn't recreated), and is new on this device if it wasn't (it's inserted).
    private var seenHabitIDs: Set<UUID> = []
    private var seenCompletionKeys: Set<String> = []

    static let schema = Schema([
        StoredHabit.self, StoredCompletion.self, StoredTap.self,
        StoredForgivenDay.self, StoredSaverUse.self, StoredMigration.self, StoredProfile.self
    ])

    static let cloudContainerID = "iCloud.com.Lamis-AlJabli.wahj"

    // Personal data syncs through the user's private iCloud database (CloudKit): the
    // Development environment for builds run from Xcode, Production for TestFlight and
    // App Store builds. If iCloud can't be used, the same store opens without sync, so
    // nothing on the device is lost.
    // nil only if the store can't be opened at all; HabitStore then uses the old storage.
    static let container: ModelContainer? = {
        let synced = ModelConfiguration("WahjPersonal", schema: schema,
                                        cloudKitDatabase: .private(cloudContainerID))
        if let container = try? ModelContainer(for: schema, configurations: synced) {
            isSyncing = true
            watchCloudEvents()
            return container
        }
        let local = ModelConfiguration("WahjPersonal", schema: schema, cloudKitDatabase: .none)
        return try? ModelContainer(for: schema, configurations: local)
    }()

    // Whether the store opened with iCloud sync.
    private(set) static var isSyncing = false

    // The last iCloud sync events (setup, import, export), for diagnostics and Settings.
    private(set) static var lastExport: (date: Date, succeeded: Bool)?
    private(set) static var lastImport: (date: Date, succeeded: Bool)?
    private(set) static var lastSetup: (date: Date, succeeded: Bool)?
    // Logger is thread-safe (Sendable), so the CloudKit event observer can use it from any thread.
    nonisolated private static let cloudLog = Logger(subsystem: "com.Lamis-AlJabli.wahj", category: "icloud-sync")
    private static var eventObserver: NSObjectProtocol?

    // SwiftData syncs through NSPersistentCloudKitContainer, which reports each setup,
    // import and export. Logged with types, results and error codes only (never data).
    private static func watchCloudEvents() {
        eventObserver = NotificationCenter.default.addObserver(
            forName: NSPersistentCloudKitContainer.eventChangedNotification, object: nil, queue: .main
        ) { note in
            guard let event = note.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
                    as? NSPersistentCloudKitContainer.Event, event.endDate != nil else { return }
            let kind: String
            switch event.type {
            case .setup: kind = "setup"
            case .import: kind = "import"
            case .export: kind = "export"
            @unknown default: kind = "other"
            }
            let error = (event.error as NSError?).map { " error \($0.domain) \($0.code)" } ?? ""
            cloudLog.notice("iCloud \(kind, privacy: .public): \(event.succeeded ? "ok" : "failed", privacy: .public)\(error, privacy: .public)")
            #if DEBUG
            print("[iCloud] \(kind): \(event.succeeded ? "ok" : "failed")\(error)")
            #endif
            MainActor.assumeIsolated {
                if event.type == .export { lastExport = (event.endDate ?? .now, event.succeeded) }
                if event.type == .import { lastImport = (event.endDate ?? .now, event.succeeded) }
                if event.type == .setup { lastSetup = (event.endDate ?? .now, event.succeeded) }
            }
        }
    }

    convenience init?(owner: String) {
        guard let container = Self.container else { return nil }
        self.init(owner: owner, container: container)
    }

    // Also used by tests, with an in-memory container (never iCloud).
    init(owner: String, container: ModelContainer) {
        self.owner = owner
        self.container = container
        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    // This device's wall clock (tests set a skewed one). Profile times come from ProfileClock.
    var now: () -> Date = { Date.now }

    // A fresh context, so changes that iCloud imported in the background are read.
    func refresh() {
        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    // MARK: Profile (synced settings)

    // The settings keys mirrored into the profile; they live in the account's
    // UserDefaults (read by the screens with @AppStorage); "appearance" and "colorTheme" in .standard.
    // When the appearance or color theme was last chosen on this device (set by WahjApp).
    static let deviceSettingsChangedKey = "deviceSettingsChangedAt"

    static let profileKeys = ["displayName", "hasCompletedOnboarding", "selectedStarIndex", "sky.celebrated.v1"]

    // The account's profile as one set of values, the same on every device: the profiles
    // (normally one; two devices may each have one) are never deleted, only read together.
    struct ProfileValues: Equatable {
        var displayName = ""
        var hasCompletedOnboarding = false
        var selectedStarIndex = 0
        var celebrated = ""
        var appearance = ""
        var colorTheme = ""
        var updatedAt = Date.distantPast
    }

    // Saves the device's current settings into the profile, only when they differ from it
    // (so values the profile just put on this device are never written back). They go into this
    // device's own profile record, as the full set of values, so its older fields can't win.
    // `settings` is where the device keeps its appearance, color theme and notes (.standard;
    // tests pass their own).
    func saveProfile(from defaults: UserDefaults, settings: UserDefaults = .standard) {
        adoptArrivedProfile(settings: settings)
        let records = profiles()
        let current = Self.merged(records) ?? ProfileValues()
        var next = current
        // Empty or missing values on a fresh device never overwrite what other devices synced.
        let name = defaults.string(forKey: "displayName") ?? ""
        if !name.isEmpty { next.displayName = name }
        if defaults.bool(forKey: "hasCompletedOnboarding") { next.hasCompletedOnboarding = true }
        if defaults.object(forKey: "selectedStarIndex") != nil {
            next.selectedStarIndex = defaults.integer(forKey: "selectedStarIndex")
        }
        next.celebrated = Self.union(current.celebrated, defaults.string(forKey: "sky.celebrated.v1") ?? "")
        let appearance = settings.string(forKey: "appearance") ?? ""
        let colorTheme = settings.string(forKey: ColorTheme.storageKey) ?? ""
        if !appearance.isEmpty { next.appearance = appearance }
        if !colorTheme.isEmpty { next.colorTheme = colorTheme }
        guard next != current else { return }

        let target = ownRecord(in: records, settings: settings) ?? records.first ?? {
            let created = StoredProfile(owner: owner)
            context.insert(created)
            return created
        }()
        // Later than everything this device has seen or written, whatever its clock says.
        next.updatedAt = ProfileClock.tick(after: current.updatedAt, settings: settings, now: now())
        Self.write(next, into: target)
        if commit() { claim(target, settings: settings) }
    }

    // Writes the profile (e.g. after another device changed it) into the device's settings.
    func applyProfile(to defaults: UserDefaults, settings: UserDefaults = .standard) {
        adoptArrivedProfile(settings: settings)
        // Reading never creates a profile; there's nothing to apply until one was saved.
        guard let profile = Self.merged(profiles()), profile.updatedAt > .distantPast else { return }
        // Seen here: anything this device writes or chooses from now on is ordered after it.
        ProfileClock.observe(profile.updatedAt, settings: settings)
        if !profile.displayName.isEmpty, defaults.string(forKey: "displayName") != profile.displayName {
            defaults.set(profile.displayName, forKey: "displayName")
        }
        // Onboarding "done" is never undone.
        if profile.hasCompletedOnboarding, !defaults.bool(forKey: "hasCompletedOnboarding") {
            defaults.set(true, forKey: "hasCompletedOnboarding")
        }
        if defaults.integer(forKey: "selectedStarIndex") != profile.selectedStarIndex {
            defaults.set(profile.selectedStarIndex, forKey: "selectedStarIndex")
        }
        let celebrated = Self.union(profile.celebrated, defaults.string(forKey: "sky.celebrated.v1") ?? "")
        if defaults.string(forKey: "sky.celebrated.v1") != celebrated, !celebrated.isEmpty {
            defaults.set(celebrated, forKey: "sky.celebrated.v1")
        }
        // Appearance and color theme: a choice made on this device after the profile was
        // last saved wins (it's on its way to the profile), so it's never put back. A setting
        // this device never chose (not stored: the screen shows its default) isn't a choice,
        // so the profile's value is always applied to it. What's applied is noted, so the
        // change it causes isn't taken for a choice (recordDeviceChoice).
        let deviceChange = settings.object(forKey: Self.deviceSettingsChangedKey) as? Date ?? .distantPast
        let profileIsNewer = profile.updatedAt > deviceChange
        for (key, value) in [("appearance", profile.appearance), (ColorTheme.storageKey, profile.colorTheme)] {
            guard !value.isEmpty, settings.string(forKey: key) != value,
                  profileIsNewer || settings.object(forKey: key) == nil else { continue }
            settings.set(value, forKey: Self.appliedKey(key))
            settings.set(value, forKey: key)
        }
    }

    // A profile saved for this account is here (from this device or arrived from iCloud).
    var hasSyncedProfile: Bool {
        (Self.merged(profiles())?.updatedAt ?? .distantPast) > .distantPast
    }

    // Anything of the account is stored on this device yet: a saved profile or a habit.
    var hasAccountData: Bool {
        hasSyncedProfile || !storedHabits().isEmpty
    }

    // MARK: Choices made on this device

    private static func appliedKey(_ key: String) -> String { "profileApplied." + key }
    static func choiceKey(_ key: String) -> String { deviceSettingsChangedKey + "." + key }

    // The appearance or color theme changed on this device (WahjApp). Counted as a choice only
    // if the profile didn't just put that value there (restoring a look isn't choosing one).
    // The time comes from ProfileClock, so a choice made after a profile arrived is always
    // later than that profile, even if this device's clock is behind.
    static func recordDeviceChoice(_ key: String, value: String, settings: UserDefaults = .standard,
                                   now: Date = .now) {
        guard settings.string(forKey: appliedKey(key)) != value else { return }
        settings.removeObject(forKey: appliedKey(key))
        let stamp = ProfileClock.tick(settings: settings, now: now)
        settings.set(stamp, forKey: deviceSettingsChangedKey)
        settings.set(stamp, forKey: choiceKey(key))
    }

    // MARK: A profile started on this device before the account's profile arrived

    // Device-local notes (never synced): which profile record this device writes to, and
    // whether it was started while this device couldn't find the account's profile.
    private var ownKey: String { "profile.own." + owner }
    private var provisionalKey: String { "profile.provisional." + owner }

    // The restoring wait found no profile: what this device saves next is provisional
    // until it's known no other profile of the account exists.
    // `since` is kept on ProfileClock's scale (never earlier than what this device has seen),
    // so it compares correctly with the look-choice times.
    func beginProvisionalProfile(since start: Date, settings: UserDefaults = .standard) {
        let since = max(start, ProfileClock.current(settings: settings))
        settings.set(["since": since, "uploaded": false], forKey: provisionalKey)
    }

    func isProvisional(settings: UserDefaults = .standard) -> Bool { settings.dictionary(forKey: provisionalKey) != nil }

    // The account's profile arrived during the wait (before this device saved one).
    func clearProvisionalProfile(settings: UserDefaults = .standard) {
        settings.removeObject(forKey: provisionalKey)
    }

    // This device's changes reached iCloud.
    func noteProfileUploaded(settings: UserDefaults = .standard) {
        guard var note = settings.dictionary(forKey: provisionalKey),
              ownRecord(in: profiles(), settings: settings) != nil else { return }
        note["uploaded"] = true
        settings.set(note, forKey: provisionalKey)
    }

    // A download finished after this device's profile was uploaded, and it's still the only
    // one: the account has no other profile, so this one is simply the account's profile.
    func expireProvisionalIfAlone(settings: UserDefaults = .standard) {
        guard let note = settings.dictionary(forKey: provisionalKey), note["uploaded"] as? Bool == true else { return }
        let records = profiles()
        guard let own = ownRecord(in: records, settings: settings),
              records.allSatisfy({ $0 === own || $0.updatedAt == .distantPast }) else { return }
        settings.removeObject(forKey: provisionalKey)
    }

    // The account's profile arrived after this device started its own (provisional) one:
    // this device's record takes the arrived name and star, and keeps its appearance and
    // color theme only where they were chosen on this device after the wait began. Then
    // the note goes. Nothing is deleted.
    private func adoptArrivedProfile(settings: UserDefaults) {
        guard let note = settings.dictionary(forKey: provisionalKey), let since = note["since"] as? Date else { return }
        let records = profiles()
        guard let own = ownRecord(in: records, settings: settings) else {
            // The account's profile came before this device saved one: nothing to reconcile.
            if records.contains(where: { $0.updatedAt > .distantPast }) { settings.removeObject(forKey: provisionalKey) }
            return
        }
        let others = records.filter { $0 !== own && $0.updatedAt > .distantPast }
        guard let arrived = Self.merged(others) else { return }
        if !arrived.displayName.isEmpty { own.displayName = arrived.displayName }
        if others.contains(where: \.hasCompletedOnboarding) { own.selectedStarIndex = arrived.selectedStarIndex }
        own.hasCompletedOnboarding = own.hasCompletedOnboarding || arrived.hasCompletedOnboarding
        own.celebrated = Self.union(own.celebrated, arrived.celebrated)
        for key in ["appearance", ColorTheme.storageKey] {
            let chosenHere = (settings.object(forKey: Self.choiceKey(key)) as? Date ?? .distantPast) > since
            if !chosenHere {
                if key == "appearance" { own.appearance = "" } else { own.colorTheme = "" }
            }
        }
        own.updatedAt = ProfileClock.tick(after: Self.merged(records)?.updatedAt ?? .distantPast,
                                          settings: settings, now: now())
        if commit() { settings.removeObject(forKey: provisionalKey) }
    }

    // MARK: Profile records

    // This account's profiles, newest first; ties are ordered by their values, so every
    // device reads them in the same order.
    private func profiles() -> [StoredProfile] {
        let owner = self.owner
        return fetch(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner })).sorted { a, b in
            if a.updatedAt != b.updatedAt { return a.updatedAt > b.updatedAt }
            return (a.displayName, a.colorTheme, a.appearance, a.selectedStarIndex, a.celebrated)
                 < (b.displayName, b.colorTheme, b.appearance, b.selectedStarIndex, b.celebrated)
        }
    }

    // The merged values: the newest non-empty name (from a profile that finished onboarding,
    // if any has one), appearance and color theme; the star of the newest profile that finished
    // onboarding (onboarding includes choosing it, so 0 is a real choice there), else of the
    // newest; onboarding done if any is; celebrations combined.
    static func merged(_ records: [StoredProfile]) -> ProfileValues? {
        guard let newest = records.first else { return nil }
        var values = ProfileValues()
        // Name and star first from a profile that finished onboarding: a newer, unfinished one
        // (onboarding started elsewhere) can't replace them.
        values.displayName = (records.first { $0.hasCompletedOnboarding && !$0.displayName.isEmpty }
                              ?? records.first { !$0.displayName.isEmpty })?.displayName ?? ""
        values.appearance = records.first { !$0.appearance.isEmpty }?.appearance ?? ""
        values.colorTheme = records.first { !$0.colorTheme.isEmpty }?.colorTheme ?? ""
        values.selectedStarIndex = (records.first(where: \.hasCompletedOnboarding) ?? newest).selectedStarIndex
        values.hasCompletedOnboarding = records.contains(where: \.hasCompletedOnboarding)
        values.celebrated = records.reduce("") { union($0, $1.celebrated) }
        values.updatedAt = records.map(\.updatedAt).max() ?? .distantPast
        return values
    }

    private static func write(_ values: ProfileValues, into record: StoredProfile) {
        record.displayName = values.displayName
        record.hasCompletedOnboarding = values.hasCompletedOnboarding
        record.selectedStarIndex = values.selectedStarIndex
        record.celebrated = values.celebrated
        record.appearance = values.appearance
        record.colorTheme = values.colorTheme
        record.updatedAt = values.updatedAt
    }

    // The record this device writes to: the one it created or first wrote to (kept on the device).
    private func ownRecord(in records: [StoredProfile], settings: UserDefaults) -> StoredProfile? {
        guard let data = settings.data(forKey: ownKey),
              let id = try? JSONDecoder().decode(PersistentIdentifier.self, from: data) else { return nil }
        return records.first { $0.persistentModelID == id }
    }

    private func claim(_ record: StoredProfile, settings: UserDefaults) {
        guard let data = try? JSONEncoder().encode(record.persistentModelID) else { return }
        if settings.data(forKey: ownKey) != data { settings.set(data, forKey: ownKey) }
    }

    private static func union(_ a: String, _ b: String) -> String {
        Set((a + "," + b).split(separator: ",").map(String.init).filter { !$0.isEmpty })
            .sorted().joined(separator: ",")
    }

    // MARK: Migration from the old storage

    var isMigrated: Bool {
        let owner = self.owner
        return !fetch(FetchDescriptor<StoredMigration>(predicate: #Predicate { $0.owner == owner })).isEmpty
    }

    // Imports the account's data from the old storage. Safe to run again: habits are matched
    // by ID and the log is replaced by the same set, so nothing is duplicated.
    // Returns false (and leaves the account unmarked) if anything didn't add up.
    func importFromOldStorage(habits: [Habit], log: HabitLog, saverDate: Date?) -> Bool {
        let realHabits = habits.filter { !$0.isDemoData }
        save(habits: realHabits)
        save(log: log)

        // Today's existing "+" count becomes one tap, so it isn't lost.
        let today = DayKey.key(for: .now)
        for habit in realHabits where habit.todayCount > 0 {
            guard let last = habit.lastLogDate, Calendar.current.isDateInToday(last),
                  todayCounts()[habit.id] == nil else { continue }
            context.insert(StoredTap(owner: owner, habitID: habit.id, day: today, amount: habit.todayCount))
        }
        if let saverDate, !saverUsed(in: saverDate) {
            context.insert(StoredSaverUse(owner: owner, month: Self.monthKey(saverDate), usedAt: saverDate))
        }
        guard commit() else { return false }

        // Verify before marking it done: everything imported is stored (records that came
        // from iCloud meanwhile are kept, so the store may hold more).
        let completions = Set(log.records.filter(\.isUserCompletion).map { "\($0.habitID)_\($0.day)" })
        guard Set(storedHabits().map(\.id)).isSuperset(of: realHabits.map(\.id)),
              Set(storedCompletions().map { "\($0.habitID)_\($0.day)" }).isSuperset(of: completions) else { return false }

        context.insert(StoredMigration(owner: owner, habitCount: realHabits.count, completionCount: completions.count))
        return commit()
    }

    // Moves every record of this store's owner to `newOwner` (adopting a previous
    // account's data into the iCloud identity). Nothing is deleted.
    func reassign(to newOwner: String) -> Bool {
        let owner = self.owner
        for item in fetch(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredCompletion>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredTap>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredForgivenDay>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredSaverUse>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        for item in fetch(FetchDescriptor<StoredMigration>(predicate: #Predicate { $0.owner == owner })) { item.owner = newOwner }
        return commit()
    }

    // MARK: Reading

    // The account's habits (with today's count from taps) and its log.
    func load(keepingLocalFieldsFrom current: [Habit]) -> (habits: [Habit], log: HabitLog) {
        let currentByID = Dictionary(current.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let counts = todayCounts()
        let lastTaps = lastTapToday()

        let habits = storedHabits().map { stored -> Habit in
            var habit = currentByID[stored.id] ?? Habit(
                name: stored.name, icon: stored.icon, days: [], reminderEnabled: false,
                reminderTime: stored.reminderTime, durationDays: stored.durationDays, dailyGoal: stored.dailyGoal)
            habit.id = stored.id
            habit.name = stored.name
            habit.icon = stored.icon
            habit.days = Set(stored.days)
            habit.reminderEnabled = stored.reminderEnabled
            habit.reminderTime = stored.reminderTime
            habit.durationDays = stored.durationDays
            habit.dailyGoal = stored.dailyGoal
            habit.createdAt = stored.createdAt
            habit.lastResolvedDate = stored.lastResolvedDate
            habit.favorite = stored.favorite
            habit.constellationIndex = stored.constellationIndex
            habit.journeyStartDate = stored.journeyStartDate
            habit.baselineCompletedDays = stored.baselineCompletedDays
            habit.sharedJourneyID = stored.sharedJourneyID
            habit.isDemo = nil
            // Today's progress comes from the taps (each counted once).
            habit.todayCount = min(counts[stored.id] ?? 0, stored.dailyGoal)
            if let last = lastTaps[stored.id] { habit.lastLogDate = last }
            return habit
        }

        var log = HabitLog()
        // A day counts once even if it was stored twice (e.g. by two devices later on).
        var seen = Set<String>()
        for stored in storedCompletions().sorted(by: { $0.recordedAt < $1.recordedAt }) {
            let key = "\(stored.habitID)_\(stored.day)"
            guard seen.insert(key).inserted else { continue }
            log.records.append(CompletionRecord(habitID: stored.habitID, day: stored.day,
                                                constellationIndex: stored.constellationIndex,
                                                recordedAt: stored.recordedAt, isDemo: nil,
                                                isShared: stored.isShared ? true : nil))
        }
        log.records.sort { ($0.day, $0.recordedAt) < ($1.day, $1.recordedAt) }
        let owner = self.owner
        var forgivenSeen = Set<String>()
        for stored in fetch(FetchDescriptor<StoredForgivenDay>(predicate: #Predicate { $0.owner == owner })) {
            if forgivenSeen.insert("\(stored.habitID)_\(stored.day)").inserted {
                log.forgiven.append(ForgivenDay(habitID: stored.habitID, day: stored.day))
            }
        }
        // What's stored now is what this store has seen (see seenHabitIDs).
        seenHabitIDs = Set(habits.map(\.id))
        seenCompletionKeys = seen
        return (habits, log)
    }

    // Today's tap total per habit.
    func todayCounts() -> [UUID: Int] {
        var counts: [UUID: Int] = [:]
        for tap in todayTaps() where !tap.undone { counts[tap.habitID, default: 0] += tap.amount }
        return counts
    }

    func saverUsed(in date: Date) -> Bool {
        let owner = self.owner
        let month = Self.monthKey(date)
        return !fetch(FetchDescriptor<StoredSaverUse>(
            predicate: #Predicate { $0.owner == owner && $0.month == month })).isEmpty
    }

    // MARK: Writing

    // Mirrors the habit list: updates by ID, adds new ones, removes deleted ones.
    // (Deleting a habit keeps its completions, so earned points stay.)
    func save(habits: [Habit]) {
        let real = habits.filter { !$0.isDemoData }
        let stored = Dictionary(storedHabits().map { ($0.id, $0) }, uniquingKeysWith: { a, b in
            context.delete(b)   // an accidental duplicate of the same habit: keep one
            return a
        })
        var inserted: [UUID] = []
        for (index, habit) in real.enumerated() {
            if let record = stored[habit.id] {
                Self.copy(habit, order: index, into: record)
                continue
            }
            // Missing from the store: deleted on another device if this store saw it (the next
            // reload drops it from memory), otherwise new on this device.
            guard !seenHabitIDs.contains(habit.id) else { continue }
            let record = StoredHabit(owner: owner, id: habit.id)
            context.insert(record)
            Self.copy(habit, order: index, into: record)
            inserted.append(habit.id)
        }
        // Stored habits that memory doesn't have are kept: they may have just come from iCloud.
        if commit() { seenHabitIDs.formUnion(inserted) } else { noteSaveFailure("habits") }
    }

    // The user deleted this habit here: its record goes (and the deletion reaches iCloud).
    @discardableResult
    func deleteHabit(id: UUID) -> Bool {
        let owner = self.owner
        for record in fetch(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner && $0.id == id })) {
            context.delete(record)
        }
        seenHabitIDs.remove(id)
        return commit()
    }

    // Mirrors the completion log and forgiven days (demo entries are never stored).
    func save(log: HabitLog) {
        let wanted = Dictionary(
            log.records.filter(\.isUserCompletion).map { ("\($0.habitID)_\($0.day)", $0) },
            uniquingKeysWith: { a, _ in a })
        var have = Set<String>()
        for stored in storedCompletions() {
            let key = "\(stored.habitID)_\(stored.day)"
            if !have.insert(key).inserted { context.delete(stored) }   // the same day twice: keep one
        }
        // Missing from the store: inserted if new on this device; not recreated if this store
        // saw it (deleted on another device). Stored completions memory doesn't have are kept.
        var inserted: [String] = []
        for (key, record) in wanted where !have.contains(key) && !seenCompletionKeys.contains(key) {
            context.insert(StoredCompletion(owner: owner, habitID: record.habitID, day: record.day,
                                            constellationIndex: record.constellationIndex,
                                            recordedAt: record.recordedAt, isShared: record.isShared ?? false))
            inserted.append(key)
        }

        let owner = self.owner
        var forgivenHave = Set<String>()
        for stored in fetch(FetchDescriptor<StoredForgivenDay>(predicate: #Predicate { $0.owner == owner })) {
            forgivenHave.insert("\(stored.habitID)_\(stored.day)")
        }
        for day in log.forgiven where !forgivenHave.contains("\(day.habitID)_\(day.day)") {
            context.insert(StoredForgivenDay(owner: owner, habitID: day.habitID, day: day.day))
            forgivenHave.insert("\(day.habitID)_\(day.day)")
        }
        if commit() { seenCompletionKeys.formUnion(inserted) } else { noteSaveFailure("completions") }
    }

    // The user undid this day's completion here: its record goes (and the deletion reaches iCloud).
    @discardableResult
    func deleteCompletion(habitID: UUID, day: String) -> Bool {
        let owner = self.owner
        for record in fetch(FetchDescriptor<StoredCompletion>(
            predicate: #Predicate { $0.owner == owner && $0.habitID == habitID && $0.day == day })) {
            context.delete(record)
        }
        // Not "seen" any more: completing the same day again is a new completion.
        seenCompletionKeys.remove("\(habitID)_\(day)")
        return commit()
    }

    // A "+" tap: its own record with a unique ID.
    func recordTap(habitID: UUID, amount: Int) {
        guard amount > 0 else { return }
        context.insert(StoredTap(owner: owner, habitID: habitID, day: DayKey.key(for: .now), amount: amount))
        commit()
    }

    // Undo marks today's latest tap (or all of today's taps) as undone.
    func undoTaps(habitID: UUID, all: Bool) {
        let taps = todayTaps().filter { $0.habitID == habitID && !$0.undone }
            .sorted { $0.tappedAt > $1.tappedAt }
        for tap in (all ? taps : Array(taps.prefix(1))) { tap.undone = true }
        commit()
    }

    func recordSaverUse() {
        guard !saverUsed(in: .now) else { return }
        context.insert(StoredSaverUse(owner: owner, month: Self.monthKey(.now), usedAt: .now))
        commit()
    }

    // MARK: Helpers

    private func storedHabits() -> [StoredHabit] {
        let owner = self.owner
        return fetch(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner },
                                           sortBy: [SortDescriptor(\.order)]))
    }

    private func storedCompletions() -> [StoredCompletion] {
        let owner = self.owner
        return fetch(FetchDescriptor<StoredCompletion>(predicate: #Predicate { $0.owner == owner }))
    }

    private func todayTaps() -> [StoredTap] {
        let owner = self.owner
        let today = DayKey.key(for: .now)
        return fetch(FetchDescriptor<StoredTap>(predicate: #Predicate { $0.owner == owner && $0.day == today }))
    }

    private func lastTapToday() -> [UUID: Date] {
        var last: [UUID: Date] = [:]
        for tap in todayTaps() where !tap.undone {
            last[tap.habitID] = max(last[tap.habitID] ?? .distantPast, tap.tappedAt)
        }
        return last
    }

    // MARK: Account deletion

    // Permanently deletes every record of this owner. Each object is deleted one by one
    // (not a batch delete) so the deletions also reach the user's iCloud.
    // Succeeds only if every read worked, the deletion was saved, and nothing of the owner is
    // left: a read that failed would otherwise look like "nothing to delete".
    func deleteAllData() -> Bool {
        let owner = self.owner
        do {
            try fetchAll(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredCompletion>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredTap>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredForgivenDay>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredSaverUse>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredMigration>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
            try fetchAll(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner })).forEach(context.delete)
        } catch {
            context.rollback()   // nothing half-deleted stays pending
            return false
        }
        guard commit() else { return false }
        return (try? remainingRecords()) == 0
    }

    // How many records of this owner are stored (checked after deleting).
    private func remainingRecords() throws -> Int {
        let owner = self.owner
        return try fetchAll(FetchDescriptor<StoredHabit>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredCompletion>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredTap>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredForgivenDay>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredSaverUse>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredMigration>(predicate: #Predicate { $0.owner == owner })).count
            + fetchAll(FetchDescriptor<StoredProfile>(predicate: #Predicate { $0.owner == owner })).count
    }

    private func fetch<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) -> [T] {
        (try? fetchAll(descriptor)) ?? []
    }

    // A read that reports its failure (deleting must know the difference from "nothing there").
    private func fetchAll<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        #if DEBUG
        if failsReadsForTesting { throw StoreFailureForTesting() }
        #endif
        return try context.fetch(descriptor)
    }

    // A habit or completion save that didn't go through. Nothing is lost: the habits stay in
    // memory and in the old storage on the device, and the next save writes them again.
    private func noteSaveFailure(_ what: String) {
        #if DEBUG
        saveFailures += 1
        print("[Store] saving \(what) failed; kept on the device, the next save tries again")
        #endif
    }

    #if DEBUG
    // Tests only: make the store's reads or saves fail, to check what happens then.
    var failsReadsForTesting = false
    var failsSavesForTesting = false
    // Debug only: how many habit or completion saves failed (logged above).
    private(set) var saveFailures = 0
    struct StoreFailureForTesting: Error {}
    #endif

    @discardableResult
    private func commit() -> Bool {
        guard context.hasChanges else { return true }
        do {
            #if DEBUG
            if failsSavesForTesting { throw StoreFailureForTesting() }
            #endif
            try context.save()
            return true
        } catch {
            context.rollback()
            return false
        }
    }

    private static func copy(_ habit: Habit, order: Int, into record: StoredHabit) {
        if record.order != order { record.order = order }
        if record.name != habit.name { record.name = habit.name }
        if record.icon != habit.icon { record.icon = habit.icon }
        let days = habit.days.sorted()
        if record.days != days { record.days = days }
        if record.reminderEnabled != habit.reminderEnabled { record.reminderEnabled = habit.reminderEnabled }
        if record.reminderTime != habit.reminderTime { record.reminderTime = habit.reminderTime }
        if record.durationDays != habit.durationDays { record.durationDays = habit.durationDays }
        if record.dailyGoal != habit.dailyGoal { record.dailyGoal = habit.dailyGoal }
        if record.createdAt != habit.createdAt { record.createdAt = habit.createdAt }
        if record.lastResolvedDate != habit.lastResolvedDate { record.lastResolvedDate = habit.lastResolvedDate }
        if record.favorite != habit.favorite { record.favorite = habit.favorite }
        if record.constellationIndex != habit.constellationIndex { record.constellationIndex = habit.constellationIndex }
        if record.journeyStartDate != habit.journeyStartDate { record.journeyStartDate = habit.journeyStartDate }
        if record.baselineCompletedDays != habit.baselineCompletedDays { record.baselineCompletedDays = habit.baselineCompletedDays }
        if record.sharedJourneyID != habit.sharedJourneyID { record.sharedJourneyID = habit.sharedJourneyID }
    }

    static func monthKey(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 0)
    }

    // MARK: Backup (never deleted)

    // A full copy of the account's old-storage data, written before the first import.
    static func writeBackup(owner: String, habits: [Habit], log: HabitLog, settings: [String: String]) -> URL? {
        struct Backup: Codable {
            var owner: String
            var date: Date
            var habits: [Habit]
            var log: HabitLog
            var settings: [String: String]
        }
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent("WahjBackups/\(owner)", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let name = "before-swiftdata-" + ISO8601DateFormatter().string(from: .now)
            .replacingOccurrences(of: ":", with: "-") + ".json"
        let url = folder.appendingPathComponent(name)
        let backup = Backup(owner: owner, date: .now, habits: habits, log: log, settings: settings)
        guard let data = try? JSONEncoder().encode(backup), (try? data.write(to: url, options: .atomic)) != nil else {
            return nil
        }
        return url
    }
}

// A per-device hybrid logical clock for the profile's times (updatedAt and look choices).
// Each time it gives is later than every time this device has seen (from any profile) or
// given before, and never earlier than the device's clock: so a change made after seeing a
// value is always ordered after it, even when the devices' clocks disagree. Its state is kept
// on the device (UserDefaults), so this holds across relaunches. Times are whole milliseconds
// (what iCloud keeps), and each new one is at least 1 ms after the last, so none are equal.
// Two changes made on different devices without either seeing the other can't be put in real
// order by this (nothing on the devices can); they're ordered by these times anyway.
enum ProfileClock {
    static let key = "profileClock.lastMilliseconds"

    static func milliseconds(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }

    static func date(_ milliseconds: Int64) -> Date {
        Date(timeIntervalSince1970: Double(milliseconds) / 1000)
    }

    // The latest time this device has seen or given (distantPast if none yet).
    static func current(settings: UserDefaults) -> Date {
        (settings.object(forKey: key) as? NSNumber).map { date($0.int64Value) } ?? .distantPast
    }

    // A time from another device's profile: everything given after it is later.
    static func observe(_ seen: Date, settings: UserDefaults) {
        let seenMilliseconds = milliseconds(seen)
        if seenMilliseconds > lastMilliseconds(settings) {
            settings.set(NSNumber(value: seenMilliseconds), forKey: key)
        }
    }

    // A new time: later than `seen`, than every earlier one, and not before the device's clock.
    static func tick(after seen: Date = .distantPast, settings: UserDefaults, now: Date = .now) -> Date {
        let next = max(milliseconds(now), lastMilliseconds(settings) + 1, milliseconds(seen) + 1)
        settings.set(NSNumber(value: next), forKey: key)
        return date(next)
    }

    private static func lastMilliseconds(_ settings: UserDefaults) -> Int64 {
        (settings.object(forKey: key) as? NSNumber)?.int64Value ?? milliseconds(.distantPast)
    }
}
