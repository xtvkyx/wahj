import SwiftUI
import UserNotifications
import CoreData   // .NSPersistentStoreRemoteChange (SwiftData's iCloud sync runs on Core Data)
import WidgetKit  // reloadTimelines after writeWidgetSnapshot() (Shared/WidgetSnapshot.swift)

// A single habit the user is tracking.
// `dailyGoal` is how many times per day (e.g. drink water 15 times),
// `todayCount` is how many times they've logged it today.
struct Habit: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var icon: String
    var days: Set<Int>          // 0 = Saturday ... 6 = Friday
    var reminderEnabled: Bool
    var reminderTime: Date
    var durationDays: Int
    var dailyGoal: Int
    var todayCount = 0
    var completedDays = 0
    var lastLogDate: Date?

    // Used to detect missed days. Optional so older saved habits still load.
    var createdAt: Date? = .now
    var lastCompletedDate: Date?
    var previousCompletedDate: Date?   // restored when today's completion is undone
    var lastResolvedDate: Date?        // last time a missed day was handled
    // Optional so habits saved before these existed still load.
    var favorite: Bool?
    var streakCount: Int?              // completed days in a row (reset by "start a new streak")
    // The constellation chosen on the star selection screen when the habit was created.
    var constellationIndex: Int?
    // Set by "start a new streak": the journey counts again from this day.
    var journeyStartDate: Date?
    // Days completed before the completion log existed (imported from older data).
    var baselineCompletedDays: Int?
    // Example habits for previews only, never part of a real account.
    var isDemo: Bool?
    // The friends journey (CloudKit journey id) this habit is shared in, if any.
    var sharedJourneyID: String?

    var isFavorite: Bool { favorite ?? false }
    var streak: Int { streakCount ?? 0 }

    var isDoneToday: Bool { todayCount >= dailyGoal }
    var isFinished: Bool { completedDays >= durationDays }
    var isScheduledToday: Bool { days.contains(Habit.dayIndex(of: .now)) }
    var canLogToday: Bool { isScheduledToday && !isFinished && !isDoneToday }
    var todayProgress: Double { Double(todayCount) / Double(max(dailyGoal, 1)) }

    // Converts a date to our day index (0 = Saturday ... 6 = Friday).
    // Calendar weekdays are 1 = Sunday ... 7 = Saturday, so `% 7` maps Saturday to 0.
    static func dayIndex(of date: Date) -> Int {
        Calendar.current.component(.weekday, from: date) % 7
    }
}

extension Habit: ProgressTrackable {
    var isDemoData: Bool { isDemo ?? false }
}

// Holds all habits and the completion log for the signed-in account and saves
// them in SwiftData (synced through the user's private iCloud database; the old
// per-account UserDefaults is still written for rollback). Points, unlocked constellations and streaks are always
// recomputed from the log, so undoing a completion can't leave stale points.
@Observable
final class HabitStore {
    var habits: [Habit] = [] {
        didSet { if canPersist { save() } }
    }
    // True only while a signed-in account's data is loaded.
    @ObservationIgnored private var canPersist = false
    @ObservationIgnored private var includeDemo = false
    @ObservationIgnored private var defaults: UserDefaults = .standard

    // The account whose data is loaded ("apple-…" or "local", see AppIdentity; nil when signed out).
    private(set) var accountID: String?
    private(set) var log = HabitLog()

    // Computed from the log by recompute().
    private(set) var constellations = HabitProgress.Constellations()
    private(set) var appStreak = 0
    // The real current day (not the day selected in the UI).
    private(set) var today = Calendar.current.startOfDay(for: .now)

    // Told when today's completion of a shared habit is added or removed
    // (habit after recompute, day key, done). Set by JourneyService.
    @ObservationIgnored var completionObserver: ((Habit, String, Bool) -> Void)?

    // Told when a shared habit is deleted, so JourneyService can leave its journey:
    // deleting the habit here alone never touches CloudKit, which otherwise keeps the
    // person an active member forever (still shared on, still cheered). Set by JourneyService.
    @ObservationIgnored var sharedHabitDeletionObserver: ((Habit) -> Void)?

    // The name chosen during onboarding, for this account.
    // Empty once signed out, so the previous account's name never shows.
    var displayName: String { canPersist ? defaults.string(forKey: "displayName") ?? "" : "" }

    // The "missed habit" screen: every habit that missed a day, shown once together (the
    // monthly restore and "start a new streak" act on all of them), not one screen per habit.
    struct MissedSummary: Identifiable, Equatable {
        let habits: [Habit]
        // Stable for the same set of habits, so reopening the app doesn't show the screen again.
        var id: String { habits.map(\.id.uuidString).joined(separator: ",") }
    }
    var missedSummary: MissedSummary?
    // Set when a habit reaches its full duration, to show a congratulations alert.
    var justFinished: Habit?
    // Missed habits the user closed with X button; asked again next time the app opens.
    private var skippedMissedIDs: Set<UUID> = []

    private let storageKey = "savedHabits.v2"
    private let logKey = "habitLog.v1"
    private let saverKey = "lastStreakSaverDate"

    // Nothing is loaded until an account signs in; see activate(account:).
    init() {
        UNUserNotificationCenter.current().delegate = ReminderPresenter.shared
    }

    // For SwiftUI previews only: example habits, marked as demo, never saved.
    init(previewHabits: [Habit]) {
        includeDemo = true
        habits = previewHabits
        recompute()
    }

    // For tests only: like the preview store (no iCloud, no notifications), but it saves to,
    // and when created reads from, the given UserDefaults, so saving and a relaunch can be tested.
    init(testHabits: [Habit], defaults: UserDefaults) {
        includeDemo = true
        canPersist = true
        self.defaults = defaults
        habits = testHabits
        log = loadLog()
        recompute()
    }

    // Tests only: the same, also saving to the given store (in memory, never iCloud).
    convenience init(testHabits: [Habit], defaults: UserDefaults, store: PersonalStore) {
        self.init(testHabits: testHabits, defaults: defaults)
        sync = store
        save()
    }

    static var preview: HabitStore { HabitStore(previewHabits: samples) }

    // For previews only: the first constellation just got full, to watch the
    // completion celebration in «سمائي».
    static var previewFinishedConstellation: HabitStore {
        let store = HabitStore(previewHabits: samples)
        let calendar = DayKey.calendar()
        let needed = HabitProgress.pointsPerConstellation / HabitProgress.pointsPerCompletion

        store.log.records = (1...needed).map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            return CompletionRecord(
                habitID: samples[0].id,
                day: DayKey.key(for: date, calendar: calendar),
                constellationIndex: 0,
                recordedAt: date,
                isDemo: true
            )
        }
        store.recompute()
        return store
    }

    // MARK: - Accounts

    // Each account keeps its data in its own UserDefaults suite.
    // One shared instance per account, so settings written by sync are seen by @AppStorage right away.
    @MainActor private static var defaultsCache: [String: UserDefaults] = [:]
    @MainActor static func accountDefaults(for accountID: String) -> UserDefaults {
        if let cached = defaultsCache[accountID] { return cached }
        // suiteName only returns nil for the app's own bundle ID or the global domain.
        let defaults = UserDefaults(suiteName: "wahj.account.\(accountID)")!
        defaultsCache[accountID] = defaults
        return defaults
    }

    // The account's SwiftData storage (Lamis/Persistence/PersonalStore.swift).
    // nil if it couldn't be opened; the old storage below is then used on its own.
    @ObservationIgnored private var sync: PersonalStore?

    // True while a new device is still receiving the account's data (nothing stored yet,
    // iCloud sync on), so a returning user isn't shown onboarding meanwhile (SignedInRootView
    // shows the restoring spinner). Always ends: Lamis/AccountRestoration.swift.
    private(set) var isRestoringAccount = false
    @ObservationIgnored private var restoration = AccountRestoration()
    // The account's personal data couldn't sync for a reason the person can fix (full iCloud
    // storage); nil once sync is fine, or before any problem has been seen. Scoped to the signed-in
    // account (cleared in activate(account:)) and to personal sync only — Friends' own sync problems
    // already show through JourneyService.syncError (Shared/SharedJourneys.swift).
    private(set) var personalSyncIssue: PersonalSyncIssue?
    @ObservationIgnored private var restorationTimeout: Task<Void, Never>?
    @ObservationIgnored private var restorationStartedAt = Date.distantPast

    func finishedRestoringAccount() {
        settleRestoration(.downloadFinished)
    }

    // Moves the restoration on. When profile writes are released, the restored profile is
    // applied to this device first, and only then are this device's settings saved to it.
    private func settleRestoration(_ event: AccountRestoration.Event) {
        let wasHolding = restoration.holdsProfileWrites
        let noteAction = restoration.handle(event)
        if isRestoringAccount != restoration.isWaiting { isRestoringAccount = restoration.isWaiting }
        if !restoration.isWaiting { restorationTimeout?.cancel(); restorationTimeout = nil }
        // The note was written when the wait began; it goes only if the profile came meanwhile.
        if noteAction == .clear { sync?.clearProvisionalProfile() }
        if wasHolding, !restoration.holdsProfileWrites, let store = sync {
            store.applyProfile(to: defaults)
            store.saveProfile(from: defaults)
        }
    }

    // Opens the account's SwiftData storage. The first time, it imports the old storage
    // after writing a backup file; until that import is verified the old storage stays in use.
    private func openPersonalStore(for accountID: String) {
        guard let store = PersonalStore(owner: accountID) else { return }
        #if DEBUG
        startRestoreDelay()
        #endif
        if !store.isMigrated {
            var settings: [String: String] = [:]
            for key in ["displayName", "hasCompletedOnboarding", "selectedStarIndex", saverKey] {
                if let value = defaults.object(forKey: key) { settings[key] = "\(value)" }
            }
            guard PersonalStore.writeBackup(owner: accountID, habits: habits, log: log, settings: settings) != nil,
                  store.importFromOldStorage(habits: habits, log: log,
                                             saverDate: defaults.object(forKey: saverKey) as? Date) else { return }
        }
        let loaded = store.load(keepingLocalFieldsFrom: habits)
        habits = loaded.habits + habits.filter(\.isDemoData)
        log = loaded.log
        sync = store
        // Listening first: from here on no iCloud event can be missed (one that happened
        // before is caught up below from what PersonalStore recorded).
        observeCloudChanges()
        // Nothing stored yet and iCloud on: this may be a returning user whose data is still
        // arriving. Wait for it (spinner) and don't write this device's settings to the profile
        // until then, so they can't replace the account's synced name and look. The note goes
        // on the device now, so it survives the app being closed before the wait ends.
        if AccountRestoration.needsRestore(isSyncing: PersonalStore.isSyncing, hasAccountData: store.hasAccountData) {
            restorationStartedAt = .now
            if restoration.start() == .begin { store.beginProvisionalProfile(since: restorationStartedAt) }
            isRestoringAccount = true
            restorationTimeout = Task { [weak self] in
                try? await Task.sleep(for: AccountRestoration.timeout)
                guard !Task.isCancelled else { return }
                self?.settleRestoration(.timedOut)
            }
            // iCloud already finished setting up (failed) or downloading before we listened.
            if PersonalStore.lastSetup?.succeeded == false || PersonalStore.lastImport != nil {
                receiveCloudData(.downloadFinished)
            }
        } else if store.isProvisional() {
            // A previous launch's wait ended without the profile (e.g. timed out, then closed):
            // apply what the account has first, then save this device's settings.
            store.applyProfile(to: defaults)
            store.saveProfile(from: defaults)
        } else {
            store.saveProfile(from: defaults)
        }
        store.applyProfile(to: defaults)
    }

    // Opens `owner`'s data. The first time, it adopts `previous` (data from before Sign in with Apple, or
    // the "local" data on this device): that account is imported (with its backup) and its
    // records and settings move to `owner`. The previous account's old storage is kept.
    func activate(owner: String, adoptingFrom previous: String?) {
        if let previous, previous != owner,
           let target = PersonalStore(owner: owner), !target.isMigrated {
            activate(account: previous)   // imports + backs up the previous account if needed
            if let source = sync, source.isMigrated, source.reassign(to: owner) {
                let from = Self.accountDefaults(for: previous)
                let to = Self.accountDefaults(for: owner)
                for key in ["displayName", "hasCompletedOnboarding", "selectedStarIndex", "sky.celebrated.v1",
                            "sky.lastSeenPoints.v1", storageKey, logKey, saverKey]
                where to.object(forKey: key) == nil {
                    if let value = from.object(forKey: key) { to.set(value, forKey: key) }
                }
            }
            activate(account: nil)
        }
        activate(account: owner)
    }

    // MARK: - iCloud changes

    @ObservationIgnored private var cloudObservers: [NSObjectProtocol] = []
    @ObservationIgnored private var reloadTask: Task<Void, Never>?
    @ObservationIgnored private var profileTask: Task<Void, Never>?

    // Another device's changes arrive through iCloud into the store: re-read them.
    // Settings changed on this device are mirrored into the synced profile.
    private func observeCloudChanges() {
        cloudObservers.forEach(NotificationCenter.default.removeObserver)
        cloudObservers = [
            NotificationCenter.default.addObserver(forName: .NSPersistentStoreRemoteChange, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.scheduleCloudReload() }
            },
            NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.scheduleProfileSave() }
            },
            // The first iCloud download (import) finished, or sync couldn't be set up: whatever
            // the account has is here now, so the restoring wait ends (it never hangs on a failure).
            NotificationCenter.default.addObserver(forName: NSPersistentCloudKitContainer.eventChangedNotification,
                                                   object: nil, queue: .main) { [weak self] note in
                guard let event = note.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
                        as? NSPersistentCloudKitContainer.Event, event.endDate != nil else { return }
                let type = event.type, succeeded = event.succeeded
                MainActor.assumeIsolated {
                    guard let self, let store = self.sync else { return }
                    // Export and import are the events that actually move personal data; a fresh
                    // one succeeding means whatever was wrong before (e.g. full iCloud storage)
                    // no longer is. A failure sets it only when it's something the person can fix.
                    if type == .export || type == .import {
                        if let issue = PersonalSyncIssue.classify(event.error) {
                            self.personalSyncIssue = issue
                        } else if succeeded {
                            self.personalSyncIssue = nil
                        }
                    }
                    if type == .export, succeeded { store.noteProfileUploaded() }
                    // A download finished, or sync couldn't be set up (no download will come).
                    guard type == .import || (type == .setup && !succeeded) else { return }
                    var arrival: CloudArrival = []
                    if self.restoration.holdsProfileWrites { arrival.formUnion([.reload, .downloadFinished]) }
                    if type == .import { arrival.insert(.imported) }
                    self.receiveCloudData(arrival)
                }
            }
        ]
    }

    private func scheduleCloudReload() {
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            self?.receiveCloudData(.reload)
        }
    }

    // What arrived from iCloud and what the app does about it (in this order):
    // re-read the store, end the restoring wait, let the provisional note expire.
    struct CloudArrival: OptionSet {
        let rawValue: Int
        static let reload = CloudArrival(rawValue: 1)
        static let downloadFinished = CloudArrival(rawValue: 2)
        static let imported = CloudArrival(rawValue: 4)
    }

    // Every way iCloud data reaches the app goes through here.
    func receiveCloudData(_ arrival: CloudArrival) {
        #if DEBUG
        if restoreDelay.hold(arrival) { return }
        #endif
        applyCloudData(arrival)
    }

    private func applyCloudData(_ arrival: CloudArrival) {
        if arrival.contains(.reload) { reloadFromStore() }
        if arrival.contains(.downloadFinished), restoration.holdsProfileWrites { settleRestoration(.downloadFinished) }
        // Re-read first (an arrived profile is reconciled), then the note may go.
        if arrival.contains(.imported) { sync?.expireProvisionalIfAlone() }
    }

    #if DEBUG
    // Debug builds only, for the restore device test (T3/T4/T3b): launched with
    // `-WahjDelayRestore <seconds>`, the app leaves what iCloud has delivered unread for that
    // long after the account's storage opens, then handles it once. The download isn't touched:
    // Core Data keeps storing the records as usual; only the app's reading of them waits.
    @ObservationIgnored var restoreDelay = RestoreDelay(seconds: UserDefaults.standard.double(forKey: "WahjDelayRestore"))
    @ObservationIgnored private var restoreDelayTask: Task<Void, Never>?

    private func startRestoreDelay() {
        guard let until = restoreDelay.start() else { return }
        restoreDelayTask?.cancel()
        restoreDelayTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0, until.timeIntervalSinceNow)))
            guard !Task.isCancelled else { return }
            self?.releaseRestoreDelay()
        }
    }

    // The delay is over: what arrived meanwhile is handled now, once.
    func releaseRestoreDelay(now: Date = .now) {
        guard let held = restoreDelay.release(now: now) else { return }
        applyCloudData(held)
    }
    #endif

    private func scheduleProfileSave() {
        profileTask?.cancel()
        profileTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled, let self, self.canPersist else { return }
            // Held while a returning user's profile may still be arriving (saved once it's in).
            guard !self.restoration.holdsProfileWrites else { return }
            self.sync?.saveProfile(from: self.defaults)
        }
    }

    // Reads the merged data from the store (each completion counts once) and recomputes
    // points, stars and streaks from it.
    func reloadFromStore() {
        guard canPersist, let store = sync else { return }
        store.refresh()
        let loaded = store.load(keepingLocalFieldsFrom: habits)
        let demo = habits.filter(\.isDemoData)
        if loaded.log != log { log = loaded.log }
        let merged = loaded.habits + demo
        if merged != habits { habits = merged }
        store.applyProfile(to: defaults)
        // The account's profile has arrived from iCloud: restoring is done.
        if restoration.holdsProfileWrites, store.hasSyncedProfile { settleRestoration(.profileArrived) }
        // Taps from several devices reached today's goal together: today counts as done (once).
        for index in habits.indices
        where habits[index].todayCount > 0 && habits[index].isDoneToday && !isCompleted(habits[index], on: .now) {
            addCompletion(at: index)
        }
        recompute()
    }

    // Loads the data of the account that just signed in (or clears it on sign-out).
    func activate(account newAccountID: String?) {
        guard newAccountID != accountID else { return }

        // Reminders belong to the previous account; don't show its habit names to the next one.
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        sync = nil
        restoration.reset()
        restorationTimeout?.cancel(); restorationTimeout = nil
        isRestoringAccount = false
        personalSyncIssue = nil
        canPersist = false
        accountID = newAccountID
        habits = []
        log = HabitLog()
        missedSummary = nil
        isStreakCardRequested = false
        justFinished = nil
        skippedMissedIDs = []

        guard let newAccountID else {
            // Signed out: nothing of the previous account stays in memory.
            // Its saved data stays in its own defaults for the next sign-in.
            defaults = .standard
            recompute()
            return
        }
        defaults = Self.accountDefaults(for: newAccountID)
        habits = loadHabits()
        log = loadLog()
        openPersonalStore(for: newAccountID)
        canPersist = true
        checkForNewDay()
    }

    // Adds habits from data saved on this device before accounts were separated.
    // Only called after the user agrees (see LegacyHabitMigration).
    func importLegacyHabits(_ legacy: [Habit]) {
        guard canPersist else { return }
        let existing = Set(habits.map(\.id))
        let new = legacy.filter { !existing.contains($0.id) }.map { old -> Habit in
            var habit = old
            // Their earlier progress has no log entries: keep it as the journey's baseline
            // (shown on the habit card), without inventing points or streak days.
            habit.baselineCompletedDays = old.completedDays
            habit.todayCount = 0
            return habit
        }
        habits.append(contentsOf: new)
        recompute()
    }

    // MARK: - Shared journeys

    private func notifyShared(at index: Int, done: Bool) {
        guard habits.indices.contains(index), habits[index].sharedJourneyID != nil else { return }
        completionObserver?(habits[index], DayKey.key(for: .now), done)
    }

    func habit(forJourney journeyID: String) -> Habit? {
        habits.first { $0.sharedJourneyID == journeyID }
    }

    // Links (or unlinks) one of the user's habits to a friends journey. Only
    // completions made after linking are shared; the personal log is unchanged.
    func linkHabit(_ id: UUID, toJourney journeyID: String?) {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return }
        habits[index].sharedJourneyID = journeyID
    }

    // After accepting an invite: the shared habit joins the user's own habits.
    func addSharedHabit(title: String, icon: String, days: Set<Int>, journeyID: String) {
        guard canPersist, habit(forJourney: journeyID) == nil else { return }
        var habit = Habit(
            name: title, icon: icon, days: days.isEmpty ? Set(0...6) : days,
            reminderEnabled: false, reminderTime: .now, durationDays: 21, dailyGoal: 1
        )
        habit.sharedJourneyID = journeyID
        habits.append(habit)
        recompute()
    }

    // MARK: - Reading progress

    func isCompleted(_ habit: Habit, on date: Date) -> Bool {
        let key = DayKey.key(for: date)
        return log.records.contains { $0.habitID == habit.id && $0.day == key }
    }

    // Whether the habit is due that day (its weekday, after it was created, journey not finished).
    func isDue(_ habit: Habit, on date: Date) -> Bool {
        timeline(for: habit).isDue(date, key: DayKey.key(for: date))
    }

    // Only today's completions can be changed for now; past days are read-only
    // and future days can't be completed.
    func canEditCompletion(on date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: .now)
    }

    func constellationPoints(_ index: Int) -> Int {
        constellations.points.indices.contains(index) ? constellations.points[index] : 0
    }

    func isConstellationUnlocked(_ index: Int) -> Bool {
        constellations.isUnlocked(index)
    }

    private func timeline(for habit: Habit) -> HabitProgress.Timeline {
        HabitProgress.Timeline(habit: habit, log: log, includeDemo: includeDemo, calendar: DayKey.calendar())
    }

    // Everything derived from the log: journey days, streaks, points, unlocked constellations.
    private func recompute() {
        let calendar = DayKey.calendar()
        today = Calendar.current.startOfDay(for: .now)

        var updated = habits
        for index in updated.indices {
            let line = timeline(for: updated[index])
            updated[index].completedDays = min(line.journeyCompletions(), updated[index].durationDays)
            updated[index].streakCount = HabitProgress.streak(timelines: [line], today: .now, calendar: calendar)
            if let lastKey = line.completedKeys.last,
               let lastRecord = log.records.last(where: { $0.habitID == updated[index].id && $0.day == lastKey }) {
                updated[index].lastCompletedDate = lastRecord.recordedAt
            } else if updated[index].baselineCompletedDays == nil {
                updated[index].lastCompletedDate = nil
            }
        }
        if updated != habits { habits = updated }

        constellations = HabitProgress.constellations(from: log.records, includeDemo: includeDemo)
        appStreak = HabitProgress.appStreak(habits: habits, log: log, today: .now,
                                            calendar: calendar, includeDemo: includeDemo)
        refreshNotifications()
        writeWidgetSnapshot()
    }

    // The one WahjWidget prototype's only data source (Shared/WidgetSnapshot.swift): a small,
    // coarse snapshot in the App Group container, refreshed whenever progress actually changes.
    // Same guard as notifications — never for demo/preview data, never before a real account's
    // habits are loaded.
    private func writeWidgetSnapshot() {
        guard canPersist, !includeDemo else { return }
        let index = min(max(defaults.integer(forKey: "selectedStarIndex"), 0), HabitProgress.constellationCount - 1)
        let due = habits.filter { $0.isScheduledToday && !$0.isFinished }
        WahjWidgetSnapshot(
            hasHabits: !habits.isEmpty,
            habitsDueToday: due.count,
            habitsDoneToday: due.filter(\.isDoneToday).count,
            streak: appStreak,
            constellationName: StarProgress.names[index],
            constellationPoints: constellationPoints(index),
            isArabic: appUsesArabic,
            isMale: UserGender.current.map { $0 == .male },
            generatedAt: .now
        ).save()
        WidgetCenter.shared.reloadTimelines(ofKind: "WahjWidget")
    }

    // MARK: - Notifications

    @ObservationIgnored private var notificationTask: Task<Void, Never>?

    // Rebuilds Nujaima's notifications from the current progress (see NujaimaNotifications.swift).
    // Debounced, so several changes in a row schedule once. One rebuild at a time: a newer
    // one waits for a rebuild that is already adding requests (so an older plan can't land
    // after a newer one), and iOS is asked for time to finish if the app is left meanwhile.
    func refreshNotifications() {
        guard canPersist, !includeDemo else { return }
        let previous = notificationTask
        previous?.cancel()
        notificationTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await previous?.value
            guard let self, !Task.isCancelled, self.canPersist else { return }
            let background = UIApplication.shared.beginBackgroundTask(withName: "wahj.reminders")
            await NujaimaNotifications.reschedule(NotificationPlanner.plan(self.notificationSnapshot()))
            UIApplication.shared.endBackgroundTask(background)
        }
    }

    private func notificationSnapshot() -> NotificationPlanner.Snapshot {
        let index = min(max(defaults.integer(forKey: "selectedStarIndex"), 0), HabitProgress.constellationCount - 1)
        return NotificationPlanner.Snapshot(
            habits: habits,
            isDue: { [unowned self] habit, day in self.isDue(habit, on: day) },
            isCompletedToday: { [unowned self] habit in self.isCompleted(habit, on: .now) },
            streak: appStreak,
            constellationName: StarProgress.names[index],
            constellationPoints: constellationPoints(index),
            name: displayName
        )
    }

    // MARK: - Completion log

    // Adds today's completion once; pressing again or relaunching never adds a second one.
    private func addCompletion(at index: Int) {
        let habit = habits[index]
        let key = DayKey.key(for: .now)
        guard !log.records.contains(where: { $0.habitID == habit.id && $0.day == key }) else { return }

        let selected = defaults.object(forKey: "selectedStarIndex") as? Int
        let constellation = Self.completionConstellation(selected: selected, habitConstellation: habit.constellationIndex)
        log.records.append(CompletionRecord(
            habitID: habit.id, day: key, constellationIndex: constellation,
            recordedAt: .now, isDemo: habit.isDemo, isShared: habit.sharedJourneyID != nil
        ))
        saveLog()
    }

    // Where a new completion's points go: the star the person has chosen now. Before
    // 2026-12-13 this was the star chosen when the habit was created, so after choosing a new
    // star (e.g. العقرب) older habits kept feeding the old one, or the first open one once it was
    // full, and the chosen star stopped lighting up. The habit's own star is only a fallback.
    // A full or locked choice still passes its points on (HabitProgress.constellations).
    nonisolated static func completionConstellation(selected: Int?, habitConstellation: Int?) -> Int {
        min(max(selected ?? habitConstellation ?? 0, 0), HabitProgress.constellationCount - 1)
    }

    private func removeCompletion(at index: Int) {
        let id = habits[index].id
        let key = DayKey.key(for: .now)
        log.records.removeAll { $0.habitID == id && $0.day == key }
        sync?.deleteCompletion(habitID: id, day: key)   // saving alone never deletes (see PersonalStore)
        saveLog()
    }

    // MARK: - Adding, editing, deleting

    func add(_ habit: Habit) {
        habits.append(habit)
        recompute()   // also refreshes Nujaima's notifications
    }

    // Saves edited settings and keeps today's progress consistent with them.
    func update(_ habit: Habit) {
        resetCountsIfNewDay()
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let old = habits[index]

        // Adding days shouldn't turn past days into "missed" ones.
        // Only forgive the past if nothing was actually missed before the edit.
        let hadMissed = hasMissedDay(old)

        var updated = habit
        // Progress always comes from the stored habit, not the edit-screen copy.
        updated.todayCount = min(old.todayCount, habit.dailyGoal)
        updated.completedDays = min(old.completedDays, habit.durationDays)
        updated.lastLogDate = old.lastLogDate
        updated.lastCompletedDate = old.lastCompletedDate
        updated.previousCompletedDate = old.previousCompletedDate
        updated.lastResolvedDate = old.lastResolvedDate
        updated.streakCount = old.streakCount
        updated.favorite = old.favorite
        updated.journeyStartDate = old.journeyStartDate
        updated.baselineCompletedDays = old.baselineCompletedDays
        updated.isDemo = old.isDemo
        updated.sharedJourneyID = old.sharedJourneyID
        updated.createdAt = old.createdAt
        if habit.days != old.days && !hadMissed {
            updated.lastResolvedDate = Calendar.current.date(byAdding: .day, value: -1, to: .now)
        }
        habits[index] = updated

        // A new daily goal can change whether today counts as done.
        let wasDone = old.isDoneToday && old.todayCount > 0
        let isDone = habits[index].isDoneToday && habits[index].todayCount > 0
        if wasDone && !isDone {
            removeCompletion(at: index)
        } else if !wasDone && isDone {
            habits[index].lastLogDate = .now
            addCompletion(at: index)
        }
        recompute()
        if wasDone != isDone { notifyShared(at: index, done: isDone) }

        // A shorter duration can finish the journey right away.
        if habits[index].isFinished && !old.isFinished {
            justFinished = habits[index]
        }

    }

    // The star on the left of each card.
    func toggleFavorite(_ habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index].favorite = !habits[index].isFavorite
    }

    // Its log entries stay, so points already earned aren't taken away.
    func delete(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        sync?.deleteHabit(id: habit.id)   // saving alone never deletes (see PersonalStore)
        // A shared habit's own journey membership lives in CloudKit, not here: leave it too,
        // or the person stays an active member forever and keeps being cheered.
        if habit.sharedJourneyID != nil { sharedHabitDeletionObserver?(habit) }
        recompute()
    }

    // MARK: - Logging

    // The + button: logs one more time for today (e.g. "I drank a glass of water").
    func logOnce(_ habit: Habit) {
        resetCountsIfNewDay()
        guard let index = habits.firstIndex(where: { $0.id == habit.id }),
              habits[index].canLogToday else { return }

        habits[index].todayCount += 1
        habits[index].lastLogDate = .now
        // Each tap is its own event (unique ID), so it's counted once on every device.
        sync?.recordTap(habitID: habits[index].id, amount: 1)
        if habits[index].isDoneToday {
            completeToday(at: index)
        }
    }

    // Undoes the last + tap (or today's star).
    func undoOnce(_ habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }),
              habits[index].todayCount > 0 else { return }

        if habits[index].isDoneToday {
            uncompleteToday(at: index)
        }
        habits[index].todayCount -= 1
        sync?.undoTaps(habitID: habits[index].id, all: false)
    }

    // The star: marks the whole habit as done (or not done) for today.
    func toggleDone(_ habit: Habit) {
        resetCountsIfNewDay()
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }

        if habits[index].isDoneToday {
            uncompleteToday(at: index)
            habits[index].todayCount = 0
            sync?.undoTaps(habitID: habits[index].id, all: true)
        } else if habits[index].canLogToday {
            sync?.recordTap(habitID: habits[index].id,
                            amount: habits[index].dailyGoal - habits[index].todayCount)
            habits[index].todayCount = habits[index].dailyGoal
            habits[index].lastLogDate = .now
            completeToday(at: index)
        }
    }

    private func completeToday(at index: Int) {
        let wasFinished = habits[index].isFinished
        addCompletion(at: index)
        recompute()
        notifyShared(at: index, done: true)

        if habits[index].isFinished && !wasFinished {
            justFinished = habits[index]
        }
    }

    private func uncompleteToday(at index: Int) {
        removeCompletion(at: index)
        recompute()
        notifyShared(at: index, done: false)

    }

    // MARK: - New day & missed days

    // Called when the app opens, comes back to the front, or passes midnight:
    // resets today's counters and asks about any missed habit again.
    func checkForNewDay() {
        // iCloud change notifications aren't guaranteed: also re-read the store when
        // the app comes back to the front.
        receiveCloudData(.reload)
        resetCountsIfNewDay()
        recompute()
        skippedMissedIDs = []
        showNextMissed()
    }

    // Today's counters start from zero each new day.
    private func resetCountsIfNewDay() {
        for index in habits.indices {
            if let last = habits[index].lastLogDate, !Calendar.current.isDateInToday(last),
               habits[index].todayCount != 0 {
                habits[index].todayCount = 0
            }
        }
    }

    // Shows the next missed habit (if any) that the user hasn't closed with X button.
    // While the monthly chance is available, a habit that missed the day it restores
    // (saverDate) comes first, so the page's restore button always helps the habit shown.
    func showNextMissed() {
        let waiting = habits.filter { hasMissedDay($0) && !skippedMissedIDs.contains($0.id) }
        guard !waiting.isEmpty else {
            if missedSummary != nil { missedSummary = nil }
            return
        }
        // Habits that missed the day the restore brings back come first.
        var ordered = waiting
        if canUseSaver, let day = saverDate {
            ordered = waiting.filter { missedDays(of: $0).contains(day) }
                + waiting.filter { !missedDays(of: $0).contains(day) }
        }
        let summary = MissedSummary(habits: ordered)
        if missedSummary != summary { missedSummary = summary }
    }

    // X button on the missed page: don't ask about these habits again until the app is opened next time.
    func skipMissed(_ summary: MissedSummary) {
        skippedMissedIDs.formUnion(summary.habits.map(\.id))
    }

    // "Start a new streak" on the missed page: every habit shown starts again.
    func restartMissed(_ summary: MissedSummary) {
        for habit in summary.habits { resolveMissed(habit, resetProgress: true) }
    }

    // A habit is missed if one of its chosen days passed (before today) without being completed.
    private func hasMissedDay(_ habit: Habit) -> Bool {
        !missedDays(of: habit).isEmpty
    }

    // The habit's chosen days that passed (before today, after it was last handled) without
    // being completed or restored with the monthly saver.
    private func missedDays(of habit: Habit) -> [Date] {
        guard !habit.isFinished else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let lastHandled = [habit.createdAt, habit.lastCompletedDate, habit.lastResolvedDate]
            .compactMap { $0 }
            .max() ?? .now

        guard var day = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: lastHandled)) else {
            return []
        }
        let line = timeline(for: habit)
        var missed: [Date] = []
        while day < today {
            let key = DayKey.key(for: day)
            if habit.days.contains(Habit.dayIndex(of: day)), !line.isCompleted(key), !line.isForgiven(key) {
                missed.append(day)
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return missed
    }

    // The calendar day the monthly saver restores: the most recent missed day of any habit.
    var saverDate: Date? {
        habits.flatMap(missedDays(of:)).max()
    }

    // The streak saver can be used once per calendar month.
    var canUseSaver: Bool {
        // Already used this month on any of the account's devices.
        if sync?.saverUsed(in: .now) == true { return false }
        guard let last = defaults.object(forKey: saverKey) as? Date else { return true }
        return !Calendar.current.isDate(last, equalTo: .now, toGranularity: .month)
    }

    // "Use this month's chance": keep the progress and forgive the missed day.
    // Restores one missed calendar day (saverDate) for every habit that was due and not done
    // on it, so that day keeps the streak. Other missed days, completions and points are
    // unchanged. A habit whose only miss was that day stops asking; others still ask about
    // their other missed days. Once per calendar month.
    func useSaver(_ habit: Habit) {
        guard canUseSaver, let day = saverDate else { return }
        if canPersist { defaults.set(Date.now, forKey: saverKey) }
        sync?.recordSaverUse()
        restoreDay(day)
        recompute()
    }

    // MARK: Streak card (Lamis, 2026-12-17; Lamis/StreakCard.swift)
    // A small centered card replaces the full-screen missed page: "Continue" or "Restore your
    // streak". It's shown once per miss; after "Continue" the restore stays reachable from the
    // streak on Home (until it's used, or this month's chance is gone).

    // The missed day "Continue" left restorable (account's defaults, "yyyy-MM-dd").
    private let restorableDayKey = "streakCard.restorableDay"

    // Asked from Home's streak: shows the card again.
    var isStreakCardRequested = false

    // How long after the missed day "Continue" keeps it restorable from Home.
    static let restorableDays = 7

    // The day a restore would bring back: today's missed day, else the one "Continue" kept
    // (for at most restorableDays, so an old miss can't stitch a long-gone streak back together).
    var streakRestoreDay: Date? {
        if let day = saverDate { return day }
        // Read back in the device's time zone, like DayKey.key wrote it.
        let parts = defaults.string(forKey: restorableDayKey)?.split(separator: "-").compactMap { Int($0) } ?? []
        guard parts.count == 3,
              let day = DayKey.calendar().date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
              let age = DayKey.calendar().dateComponents([.day], from: day, to: .now).day,
              age <= Self.restorableDays else { return nil }
        return day
    }

    // Home's streak opens the card only while a restore can still be used.
    var canRestoreStreak: Bool { canUseSaver && streakRestoreDay != nil }

    // "Continue": every missed habit is handled (no more card for these days) and keeps its
    // progress; the missed day stays restorable from Home while this month's chance is unused.
    func continueAfterMiss() {
        if let day = saverDate, canPersist { defaults.set(DayKey.key(for: day), forKey: restorableDayKey) }
        for habit in habits where hasMissedDay(habit) { resolveMissed(habit, resetProgress: false) }
        isStreakCardRequested = false
        showNextMissed()
    }

    // "Restore your streak" (after the person confirms): this month's chance restores the missed
    // day for every habit due on it, as the monthly saver always has; then every missed habit is
    // handled, so the card doesn't come back for older days.
    func restoreStreak() {
        guard canUseSaver, let day = streakRestoreDay else { return }
        if canPersist { defaults.set(Date.now, forKey: saverKey) }
        sync?.recordSaverUse()
        restoreDay(day)
        defaults.removeObject(forKey: restorableDayKey)
        for habit in habits where hasMissedDay(habit) { resolveMissed(habit, resetProgress: false) }
        isStreakCardRequested = false
        recompute()
        showNextMissed()
    }

    private func restoreDay(_ day: Date) {
        let key = DayKey.key(for: day)
        for habit in habits {
            let line = timeline(for: habit)
            if line.isDue(day, key: key) && !line.isCompleted(key) && !line.isForgiven(key) {
                log.forgiven.append(ForgivenDay(habitID: habit.id, day: key))
            }
        }
        saveLog()
    }

    // "Start a new streak": progress goes back to zero.
    func restart(_ habit: Habit) {
        resolveMissed(habit, resetProgress: true)
    }

    private func resolveMissed(_ habit: Habit, resetProgress: Bool) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        // Mark everything up to yesterday as handled.
        habits[index].lastResolvedDate = Calendar.current.date(byAdding: .day, value: -1, to: .now)
        if resetProgress {
            // The journey starts again today; earlier log entries (and their points) stay.
            habits[index].journeyStartDate = Calendar.current.startOfDay(for: .now)
            habits[index].baselineCompletedDays = 0
        }
        recompute()
        // The next missed habit (if any) is shown after this page closes; see RootView.
    }

    // MARK: - Saving

    private func save() {
        if let data = try? JSONEncoder().encode(habits) {
            defaults.set(data, forKey: storageKey)   // kept during the transition (rollback)
        }
        sync?.save(habits: habits)
    }

    private func saveLog() {
        guard canPersist, let data = try? JSONEncoder().encode(log) else { return }
        defaults.set(data, forKey: logKey)   // kept during the transition (rollback)
        sync?.save(log: log)
    }

    private func loadHabits() -> [Habit] {
        guard let data = defaults.data(forKey: storageKey),
              var saved = try? JSONDecoder().decode([Habit].self, from: data) else { return [] }
        // Habits saved before missed-day tracking existed start counting from now.
        for index in saved.indices where saved[index].createdAt == nil {
            saved[index].createdAt = .now
        }
        return saved
    }

    private func loadLog() -> HabitLog {
        guard let data = defaults.data(forKey: logKey),
              let saved = try? JSONDecoder().decode(HabitLog.self, from: data) else { return HabitLog() }
        return saved
    }

    static let samples: [Habit] = [
        Habit(name: "قراءة ١٠ صفحات", icon: "book", days: Set(0...6), reminderEnabled: false,
              reminderTime: .now, durationDays: 21, dailyGoal: 1, completedDays: 4,
              favorite: true, streakCount: 4, baselineCompletedDays: 4, isDemo: true),
        Habit(name: "شرب الماء", icon: "waterbottle.fill", days: Set(0...6), reminderEnabled: false,
              reminderTime: .now, durationDays: 14, dailyGoal: 15, completedDays: 5, streakCount: 5,
              baselineCompletedDays: 5, isDemo: true),
        Habit(name: "مشي ٢٠ دقيقة", icon: "figure.walk", days: Set(0...6), reminderEnabled: false,
              reminderTime: .now, durationDays: 7, dailyGoal: 1, todayCount: 1, completedDays: 3,
              lastLogDate: .now, lastCompletedDate: .now, streakCount: 3,
              baselineCompletedDays: 3, isDemo: true)
    ]
}

// By default iOS hides notifications while the app is open.
// This makes reminders show as a banner (with sound) even then.
final class ReminderPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderPresenter()

    // Isolated to the main actor (Lamis, 2026-12-19): UNUserNotificationCenterDelegate's async
    // requirements are declared nonisolated by Apple, so without this a tap or a foreground
    // presentation decision could run on a background cooperative-pool thread. On a cold launch
    // from a notification tap that raced with UIKit's own main-thread-only scene state-restoration
    // work and aborted the process (confirmed from a symbolicated device crash report: build 18,
    // Wahj-2026-12-18-185951.ips, crashing frame inside this delegate's async thunk while a
    // UIApplication snapshot/state-restoration update was in flight). Swift inserts the actor hop
    // automatically for async protocol requirements, so conformance and delivery are unaffected.

    // What willPresent decides, pulled out so it's testable without a real UNNotification or
    // CloudKit's own (private, undocumented) push payload format.
    static func presentationOptions(isCheersPush: Bool) -> UNNotificationPresentationOptions {
        // Encouragement's general visible push while Wahj is open: Wahj fetches it now and shows
        // the detailed notification (who, which habit) instead, so it isn't shown twice.
        isCheersPush ? [] : [.banner, .sound, .list]
    }

    // What didReceive does, pulled out the same way. Only noted for the general encouragement
    // push, so the detailed one that follows arrives quietly (Lamis/CheerAlert.swift); opening
    // Wahj works as before.
    @MainActor
    static func noteIfCheersPush(_ isCheersPush: Bool) {
        guard isCheersPush else { return }
        JourneyService.cheersPushOpenedAt = .now
    }

    @MainActor
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        Self.presentationOptions(isCheersPush: JourneyService.isCheersPush(notification.request.content.userInfo))
    }

    @MainActor
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        Self.noteIfCheersPush(JourneyService.isCheersPush(response.notification.request.content.userInfo))
    }
}

// True when Wahj is shown in Arabic (its own setting, see AppLanguage); false in English.
var appUsesArabic: Bool {
    AppLanguage.current == .arabic
}

// The locale for dates and times in the app's language.
var appLocale: Locale {
    AppLanguage.current.locale
}

// Formats numbers in the app's language: Arabic digits (١٢٣) in Arabic, 123 in English.
func arabicNumber(_ value: Int) -> String {
    value.formatted(.number.locale(Locale(identifier: appUsesArabic ? "ar@numbers=arab" : "en")))
}
