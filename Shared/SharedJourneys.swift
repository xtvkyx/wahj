//
//  SharedJourneys.swift
//  Shared
//
//  Habit journeys shared between friends, stored in iCloud (CloudKit).
//
//  Each member keeps their own part of a journey in a zone of their *own* private
//  iCloud database, named "journey-<journeyId>":
//    Journey     habit title/icon/days, constellation, creator (a copy in every member's zone)
//    Member      display name, role, streak, active, joined date
//    c-<day>     one Completion per completed day (so a day can never count twice)
//    invite-<code>  the member's own invites (to list and cancel them on any of their devices)
//    cheer-<day>-<member>  an encouragement sent to another member (one per friend per day)
//  The zone is shared with the other members READ-ONLY (a zone-wide CKShare), so
//  nobody can change anyone else's progress.
//
//  To find each other, members use a small directory in the app's public database
//  (each record can only be changed by the person who created it):
//    invite.<code>         the invite: journey summary, expiry, revoked
//    link.<journeyId>.<n>  one per member: the link to that member's read-only zone
//
//  Only the shared habit, the members' display names, streaks and completed days are
//  shared. Personal habits, emails and passwords never are.
//

import Foundation
import CloudKit
import Security
import UserNotifications
import os
#if canImport(UIKit)
import UIKit   // whether Wahj is open on screen (encouragement notifications)
#endif

// Step-by-step log for the friends feature: ids, counts and error codes only.
let journeyLog = Logger(subsystem: "com.ghalaalshreef.wahj", category: "journeys")

// Logs a friends-feature step (ids, counts, error codes; never names or emails).
// Debug builds also print it, so it shows in the device console.
func journeyTrace(_ message: String) {
    journeyLog.notice("\(message, privacy: .public)")
    #if DEBUG
    print("[Journeys] \(message)")
    #endif
}

// MARK: - Invite codes

enum InviteCode {
    // Crockford base32: no I, L, O, U, so codes are easy to read and type.
    nonisolated private static let alphabet = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ")
    nonisolated static let length = 20                 // 20 × 5 bits = 100 random bits
    static let lifetime: TimeInterval = 7 * 24 * 60 * 60
    // The old invite page's address; links shared before are still recognized.
    static let legacyWebHost = "wahj-ad44b.web.app"
    // The invite web page (wahj.link, on GitHub Pages from the Ghhaidaa/wahj-site repository).
    // Its /.well-known/apple-app-site-association lets iOS open https://<webHost>/i/CODE straight
    // in Wahj (Universal Link, tappable in WhatsApp); without Wahj the page shows the code and how
    // to join. Must match the applinks: entry in Wahj.entitlements.
    static let webHost = "wahj.link"
    // The invite page before (Netlify, netlify/site); links shared from earlier builds.
    static let netlifyWebHost = "wahj-app.netlify.app"
    // The invite page before that (GitHub Pages, invite-site/); links shared from earlier builds.
    static let previousWebHost = "xtvkyx.github.io"

    static func make() -> String {
        var bytes = [UInt8](repeating: 0, count: length)
        let status = SecRandomCopyBytes(kSecRandomDefault, length, &bytes)
        precondition(status == errSecSuccess, "No secure random bytes")
        // 256 is a multiple of 32, so `% 32` has no bias.
        return String(bytes.map { alphabet[Int($0) % alphabet.count] })
    }

    // Accepts what people paste or type: lower case, spaces, dashes, O/I/L look-alikes.
    nonisolated static func normalize(_ input: String) -> String? {
        var code = input.uppercased().filter { !$0.isWhitespace && $0 != "-" }
        code = String(code.map { $0 == "O" ? "0" : ($0 == "I" || $0 == "L") ? "1" : $0 })
        guard code.count == length, code.allSatisfy(alphabet.contains) else { return nil }
        return code
    }

    static func formatted(_ code: String) -> String {
        stride(from: 0, to: code.count, by: 5).map { start in
            let from = code.index(code.startIndex, offsetBy: start)
            let to = code.index(from, offsetBy: min(5, code.count - start))
            return String(code[from..<to])
        }.joined(separator: "-")
    }

    static func appLink(for code: String) -> URL { URL(string: "wahj://invite/\(code)")! }

    // The link that's shared: https://<webHost>/i/CODE
    static func webLink(for code: String) -> URL { URL(string: "https://\(webHost)/i/\(code)")! }

    // https://<webHost>/i/CODE, wahj://invite/CODE (invites sent before), or an older
    // https://wahj-app.netlify.app/i/CODE, https://xtvkyx.github.io/i/CODE or
    // https://wahj-ad44b.web.app/i/CODE link
    static func from(url: URL) -> String? {
        let parts = url.pathComponents.filter { $0 != "/" }
        if url.scheme == "wahj", url.host == "invite" {
            return parts.first.flatMap(normalize)
        }
        let webHosts = [webHost, netlifyWebHost, previousWebHost, legacyWebHost, "wahj-ad44b.firebaseapp.com"]
        if url.scheme == "https", let host = url.host, webHosts.contains(host),
           parts.count == 2, parts[0] == "i" {
            return normalize(parts[1])
        }
        return nil
    }
}

// An invite opened before signing in (or before onboarding) waits here on this
// device; RootView picks it up once the account is ready. It holds only the code.
@Observable
final class InviteInbox {
    private static let key = "pendingInviteCode"
    private(set) var code: String? = UserDefaults.standard.string(forKey: InviteInbox.key)

    func receive(_ code: String) {
        self.code = code
        UserDefaults.standard.set(code, forKey: Self.key)
    }

    func clear() {
        code = nil
        UserDefaults.standard.removeObject(forKey: Self.key)
    }
}

// MARK: - Models

struct SharedJourney: Identifiable, Equatable {
    let id: String
    var habitTitle: String
    var habitIcon: String
    var habitDays: [Int]
    var constellationIndex: Int
    var createdBy: String
    var createdAt: Date?
    // Set by the owner only, on their own copy (Lamis/FriendsOrbitView.swift "Delete Journey",
    // 2026-12-23): every member's next refresh reads it from the owner's zone (the already-trusted
    // "reference copy", see publish()) and drops the journey entirely — from both `states` and
    // `pastStates`, for every member including the owner. A real group-wide deletion, not merely
    // local: it relies on the same zone-sharing CloudKit already uses for everything else here, so
    // it takes effect on each member's own next sync, not instantly on their device.
    var deleted: Bool = false
}

struct JourneyMember: Identifiable, Equatable {
    let id: String          // the member's iCloud user record name
    var displayName: String
    var role: String        // "owner" or "member"
    var streak: Int
    var active: Bool
    var joinedAt: Date?
    // When they left (the member record's last change, saved when they left); nil while active.
    var leftAt: Date? = nil
    // The invite code they joined with (saved on their member record when accepting).
    var inviteCode: String? = nil
}

struct JourneyCompletion: Equatable {
    let uid: String
    let day: String
    // When it was done (counts on its Riyadh date, Lamis/SharedStarScore.swift).
    var recordedAt: Date? = nil
}

struct JourneyState: Identifiable, Equatable {
    var journey: SharedJourney
    var members: [JourneyMember]
    var completions: [JourneyCompletion]

    var id: String { journey.id }

    // The sender's invites that nobody has joined with yet. Accepting saves the code on the new
    // member's record; build 1.0 (11) never read it back, so an accepted invite stayed under
    // "Invites not accepted yet" on the sender's phone.
    func unaccepted(_ invites: [InviteSummary]) -> [InviteSummary] {
        let used = Set(members.compactMap(\.inviteCode))
        return invites.filter { !used.contains($0.code) }
    }

    // +5 per completion, capped at 100; deductions are off for now (Lamis/SharedStarScore.swift).
    var points: Int {
        SharedStarScore.points(habitDays: journey.habitDays, members: members, completions: completions)
    }

    // The shared star is full (Lamis/JourneyActiveLimit.swift): stays visible in مدار الأصدقاء,
    // glowing, and stops counting toward the four-active-journey limit — but membership is
    // unchanged, so this is independent of `states` vs `pastStates` (which track who's still in
    // the journey, not whether its star is full).
    var isCompleted: Bool { points >= HabitProgress.pointsPerConstellation }

    // How many points are left before the shared star is full (never negative).
    var pointsRemaining: Int { max(0, HabitProgress.pointsPerConstellation - points) }

    func contribution(of uid: String) -> Int {
        completions.filter { $0.uid == uid }.count * HabitProgress.pointsPerCompletion
    }

    // The member completed the shared habit today.
    func didCompleteToday(_ uid: String, now: Date = .now) -> Bool {
        let today = DayKey.key(for: now)
        return completions.contains { $0.uid == uid && $0.day == today }
    }

    // Today is one of the shared habit's days and this member hasn't completed it yet:
    // the moment a friend's encouragement helps most.
    func isWaitingToday(_ uid: String, now: Date = .now) -> Bool {
        guard journey.habitDays.contains(DayKey.weekdayIndex(of: now)) else { return false }
        let today = DayKey.key(for: now)
        return !completions.contains { $0.uid == uid && $0.day == today }
    }
}

struct InviteSummary: Identifiable, Equatable {
    let code: String
    let journeyId: String
    let inviterUid: String
    let inviterName: String
    let habitTitle: String
    let habitIcon: String
    let habitDays: [Int]
    let constellationIndex: Int
    let expiresAt: Date
    let revoked: Bool

    var id: String { code }
    var isExpired: Bool { expiresAt < .now }
}

enum InviteLookup: Equatable {
    case ready(InviteSummary)
    case invalid
    case expired
    case revoked
    case alreadyMember(journeyId: String)
    // Three people are already in it (Lamis/JourneyCapacity.swift).
    case full
    // Accepting would put the person over their own four-active-journey limit
    // (Lamis/JourneyActiveLimit.swift) — about the person looking at the invite, not the journey.
    case tooManyActive
}

enum InviteAcceptResult: Equatable {
    case joined(journeyId: String)
    case alreadyMember(journeyId: String)
    case invalid, expired, revoked, full, tooManyActive
}

enum JourneyError: LocalizedError {
    case notSignedIn
    case invalid, expired, revoked
    case full
    case tooManyActive

    var errorDescription: String? {
        switch self {
        case .notSignedIn: return byGender(male: String(localized: "سجل دخولك في iCloud من إعدادات الجوال عشان تستخدم الأصدقاء."), female: String(localized: "سجلي دخولك في iCloud من إعدادات الجوال عشان تستخدمين الأصدقاء."))
        case .invalid: return String(localized: "رمز الدعوة غير صحيح.")
        case .expired: return String(localized: "هذي الدعوة انتهت صلاحيتها.")
        case .revoked: return String(localized: "هذي الدعوة انلغت.")
        case .full: return JourneyCapacity.fullText
        case .tooManyActive: return JourneyActiveLimit.limitText
        }
    }
}

// MARK: - CloudKit layout

enum JourneyRecords {
    static let zonePrefix = "journey-"
    static let journeyType = "Journey"
    static let memberType = "Member"
    static let completionType = "Completion"
    static let inviteType = "Invite"
    static let cheerType = "Cheer"
    static let publicInviteType = "JourneyInvite"
    static let publicLinkType = "JourneyLink"

    static let journeyName = "journey"
    static let memberName = "member"

    static func zoneName(_ journeyId: String) -> String { zonePrefix + journeyId }

    static func journeyID(fromZone name: String) -> String? {
        name.hasPrefix(zonePrefix) ? String(name.dropFirst(zonePrefix.count)) : nil
    }

    static func completionName(_ day: String) -> String { "c-" + day }
    static func ownInviteName(_ code: String) -> String { "invite-" + code }
    static func cheerName(to member: String, day: String) -> String { "cheer-\(day)-\(member)" }
    static func publicInviteID(_ code: String) -> CKRecord.ID { CKRecord.ID(recordName: "invite." + code) }
    static func linkID(_ journeyId: String, _ index: Int) -> CKRecord.ID {
        CKRecord.ID(recordName: "link.\(journeyId).\(index)")
    }
}

// An encouragement one member sent another (kept in the sender's own zone).
private struct Cheer {
    var to: String
    var day: String
    var sentAt: Date
}

// What one member's zone holds.
private struct MemberZone {
    var journey: SharedJourney?
    var member: JourneyMember?
    var days: Set<String> = []
    var recordedAt: [String: Date] = [:]     // day → when it was done
    var invites: [InviteSummary] = []
    var cheers: [Cheer] = []
}

// MARK: - Service

@Observable
final class JourneyService {
    // The iCloud user record name of the person using the app (nil without iCloud).
    private(set) var accountID: String?
    private(set) var states: [JourneyState] = []
    // Ended shared journeys («رحلات سابقة», read-only): a friend had joined, and now either I left
    // or no friend is still in it. Nothing is deleted; every member's records stay in their iCloud.
    private(set) var pastStates: [JourneyState] = []
    private(set) var syncError: String?
    // False until the first fetch after activating has finished (whether it succeeded or not):
    // until then an empty `states` means "not loaded yet", not "no journeys" (see FriendsTab).
    private(set) var hasLoadedJourneys = false
    // True while the app checks the device's iCloud account (ContentView): Friends shows its loading
    // state then, not the "no journeys yet" introduction.
    private(set) var isCheckingAccount = false
    // iCloud couldn't tell which account the device has (offline, iCloud still starting) and Friends
    // isn't connected yet: Friends says it's connecting, and Wahj checks again (Lamis/FriendsAccountCheck.swift).
    private(set) var isAccountUnknown = false
    // "journeyId|memberId" for friends the user already encouraged today.
    private(set) var cheeredToday: Set<String> = []
    // Encouragement sent from this device ("day|journeyId|memberId"), kept in memory so a refresh that
    // read iCloud just before the save can't make the button usable again (2026-12-18).
    @ObservationIgnored private var sentCheers: Set<String> = []
    // Encouragement being sent right now ("journeyId|memberId"): a second tap meanwhile does nothing.
    @ObservationIgnored private var sendingCheers: Set<String> = []
    // journeyId -> names of the friends who encouraged the user today (shown in the journey page).
    private(set) var cheersReceivedToday: [String: [String]] = [:]

    // The service in use, for iCloud pushes that arrive through the app delegate.
    @ObservationIgnored static weak var active: JourneyService?
    // The silent-push subscription for friends' changes (see AppDelegate).
    nonisolated static let friendsSubscriptionID = "wahj-friends-changes"
    // A visible push for encouragement (see subscribeToFriendsChanges).
    nonisolated static let cheersSubscriptionID = "wahj-cheers"
    // The visible encouragement push's text. Who sent it and for which habit only Wahj knows after
    // fetching, so the push says it in general and Wahj replaces it with the detailed one.
    // Build 16 sent the catalog keys and iOS translated them in the iPhone's language (English on an
    // English iPhone, even with Wahj in Arabic). Now the subscription carries the finished text in
    // Wahj's language (cheerPushText), saved again when the language changes; iOS shows it as it is,
    // also while Wahj is closed.
    nonisolated static let cheerPushTitleKey = "وصلك تشجيع"
    nonisolated static let cheerPushBodyKey = "أحد أصدقائك في وهج يشجعك. كملوا نجمتكم سوا!"
    // In Wahj's language (AppLanguage).
    static var cheerPushText: (title: String, body: String) {
        (String(localized: "وصلك تشجيع"), String(localized: "أحد أصدقائك في وهج يشجعك. كملوا نجمتكم سوا!"))
    }
    // When Wahj was last opened by tapping the general encouragement push (ReminderPresenter): the
    // detailed one that follows goes quietly into Notification Center (CheerAlert).
    static var cheersPushOpenedAt: Date?

    @ObservationIgnored private weak var store: HabitStore?
    @ObservationIgnored fileprivate var mine: [String: MemberZone] = [:]               // journeyId -> my zone
    @ObservationIgnored fileprivate var friends: [String: [String: MemberZone]] = [:]  // journeyId -> member -> zone
    @ObservationIgnored private var refreshTask: Task<Void, Never>?
    // Completion requests of one journey run in tap order (Lamis/OrderedTasks.swift).
    @ObservationIgnored private let completionRequests = OrderedTasks()
    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var needsAnotherRefresh = false
    @ObservationIgnored private var generation = 0
    // iCloud's "retry after" and the spacing of full refreshes (Lamis/CloudThrottle.swift).
    @ObservationIgnored private var throttle = CloudThrottle()
    @ObservationIgnored private var deferredRefresh: Task<Void, Never>?
    // Members' share links that failed to open: not tried again before this time.
    @ObservationIgnored private var linkRetryAfter: [String: Date] = [:]
    // Journeys created or joined on this device just now (journeyId -> when), see load().
    @ObservationIgnored private var justSaved: [String: Date] = [:]
    // An active membership with no linked habit on this device, and since when (journeyId -> when
    // first seen missing), see load(). A second device can take a little while to sync the habit
    // that links it to the journey, so this isn't treated as orphaned until the gap has lasted.
    @ObservationIgnored private var missingHabitSince: [String: Date] = [:]
    // How long an active membership may go without a linked local habit before it's treated as
    // orphaned (the habit was deleted directly, bypassing Leave) and left automatically, so the
    // person stops being an active member — and stops being cheered — for a journey Friends shows
    // nothing of.
    static let orphanedMembershipGrace: TimeInterval = 10 * 60

    // Pure so it's unit-testable without CloudKit: true once a membership has been missing its
    // local habit for longer than the grace period (nil: not missing, or just linked again).
    static func isOrphanedMembership(missingHabitSince: Date?, now: Date = .now) -> Bool {
        guard let missingHabitSince else { return false }
        return now.timeIntervalSince(missingHabitSince) > orphanedMembershipGrace
    }
    // Which push subscriptions iCloud confirmed saving in this app session, and when a failed one
    // is tried again (see subscribeToFriendsChanges and FriendsSubscriptionSaves).
    @ObservationIgnored private var subscriptionSaves = FriendsSubscriptionSaves()
    @ObservationIgnored private var isSavingSubscriptions = false
    // Habit taps made before the journeys were known (the app opens before the iCloud check and
    // the first fetch end). Dropping them lost today's shared completion; they're sent after the fetch.
    @ObservationIgnored private var earlyCompletions: [(habit: Habit, day: String, done: Bool)] = []
    @ObservationIgnored private var journeysKnown = false

    @ObservationIgnored private lazy var container = CKContainer(identifier: PersonalStore.cloudContainerID)
    private var privateDB: CKDatabase { container.privateCloudDatabase }
    private var sharedDB: CKDatabase { container.sharedCloudDatabase }
    private var publicDB: CKDatabase { container.publicCloudDatabase }

    // Called whenever the iCloud account changes (nil: no iCloud account on the device).
    func activate(account recordName: String?, store: HabitStore) {
        guard recordName != accountID else { return }
        // Taps held while the account was being checked belong to this account.
        let early = accountID == nil ? earlyCompletions : []
        stopListening()
        accountID = recordName
        self.store = store
        store.completionObserver = nil
        store.sharedHabitDeletionObserver = nil
        guard recordName != nil else { return }
        earlyCompletions = early
        Self.active = self

        store.completionObserver = { [weak self] habit, day, done in
            self?.syncCompletion(of: habit, day: day, done: done)
        }
        store.sharedHabitDeletionObserver = { [weak self] habit in
            guard let journeyId = habit.sharedJourneyID else { return }
            Task { try? await self?.leave(journeyId) }
        }
        // The first fetch starts right away; the silent-push subscription is set up alongside it
        // (it only affects later pushes, not this fetch), so the journey shows sooner.
        refresh()
        Task { await subscribeToFriendsChanges() }
        // Friends' progress arrives by fetching; this keeps the page current while the app is open.
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                guard let self, !Task.isCancelled else { return }
                self.refresh()
            }
        }
    }

    // The app checks the device's iCloud account (ContentView). Until it's known, habit taps are held.
    func beginAccountCheck(store: HabitStore) {
        isCheckingAccount = true
        guard accountID == nil else { return }
        self.store = store
        store.completionObserver = { [weak self] habit, day, done in
            guard habit.sharedJourneyID != nil else { return }
            self?.earlyCompletions.append((habit, day, done))
        }
    }

    // The check ended (after `activate` for a known account). Unknown: held taps stay held until a
    // later check knows the account. Confirmed without an iCloud account: they're dropped, as before
    // (Friends only works with an account). With an account, they're sent after the first fetch.
    func endAccountCheck(_ result: AppIdentity.ICloudAccount) {
        isCheckingAccount = false
        guard accountID == nil else { isAccountUnknown = false; return }
        if result == .unknown {
            isAccountUnknown = true
            return
        }
        isAccountUnknown = false
        store?.completionObserver = nil
        earlyCompletions = []
    }

    // How many habit taps are held (tests).
    var heldCompletionCount: Int { earlyCompletions.count }

    // Signed out of Wahj: whatever was held for that session goes (past days still catch up later).
    func cancelAccountCheck() {
        isCheckingAccount = false
        isAccountUnknown = false
        guard accountID == nil else { return }
        store?.completionObserver = nil
        earlyCompletions = []
    }

    func state(for journeyId: String) -> JourneyState? {
        states.first { $0.id == journeyId }
    }

    private var displayName: String {
        let name = store?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        // This is the LOCAL user's own fallback (shown to others when no name was ever set),
        // so their own selected gender (not a friend's, which is never known) applies here.
        return name.isEmpty ? byGender(male: String(localized: "صديق"), female: String(localized: "صديقة")) : name
    }

    private func zoneID(_ journeyId: String) -> CKRecordZone.ID {
        CKRecordZone.ID(zoneName: JourneyRecords.zoneName(journeyId), ownerName: CKCurrentUserDefaultName)
    }

    private func isMe(_ user: CKRecord.ID?) -> Bool {
        guard let name = user?.recordName else { return false }
        return name == CKCurrentUserDefaultName || name == accountID
    }

    // MARK: Loading

    private func stopListening() {
        generation += 1
        refreshTask?.cancel(); refreshTask = nil
        pollTask?.cancel(); pollTask = nil
        deferredRefresh?.cancel(); deferredRefresh = nil
        needsAnotherRefresh = false
        throttle = CloudThrottle()
        linkRetryAfter = [:]
        justSaved = [:]
        mine = [:]; friends = [:]
        journeysKnown = false
        earlyCompletions = []
        states = []
        pastStates = []
        syncError = nil
        hasLoadedJourneys = false
    }

    // Fetches everything again: the user's own zones, new members, and friends' zones.
    // Calls made while a refresh is running are merged into one more refresh. While iCloud
    // asks to wait (HTTP 429), or if a full refresh ran in the last few seconds, it runs
    // once later instead (`userInitiated`: right after the person's own action, no spacing).
    func refresh(userInitiated: Bool = false) {
        guard accountID != nil else { return }
        guard refreshTask == nil else { needsAnotherRefresh = true; return }
        let start = throttle.nextRefresh(userInitiated: userInitiated)
        guard start <= .now else {
            scheduleRefresh(at: start)
            return
        }
        deferredRefresh?.cancel(); deferredRefresh = nil
        let generation = generation
        refreshTask = Task {
            await load(generation: generation)
            guard generation == self.generation else { return }
            if !hasLoadedJourneys { hasLoadedJourneys = true }
            refreshTask = nil
            if needsAnotherRefresh {
                needsAnotherRefresh = false
                refresh()
            }
        }
    }

    private func scheduleRefresh(at date: Date) {
        guard deferredRefresh == nil else { return }   // one waiting refresh is enough
        let generation = generation
        deferredRefresh = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0, date.timeIntervalSinceNow)))
            guard let self, !Task.isCancelled, generation == self.generation else { return }
            self.deferredRefresh = nil
            self.refresh(userInitiated: true)   // the spacing has passed; the wait still applies
        }
    }

    // A refresh the caller can wait for (an iCloud push in the background). It used to call the
    // spaced refresh: within a few seconds of the last one that only scheduled a later refresh and
    // returned at once, so iOS could suspend Wahj before the new encouragement was fetched. Now it
    // runs right away (iCloud's own wait still applies), and also waits for a refresh queued
    // behind one already running, which might have started before the friend's change arrived.
    func refreshNow() async {
        refresh(userInitiated: true)
        for _ in 0..<2 {
            guard let task = refreshTask else { break }
            await task.value
        }
    }

    private func load(generation: Int) async {
        do {
            var mineNow: [String: MemberZone] = [:]
            for zone in try await privateDB.allRecordZones() {
                guard let journeyId = JourneyRecords.journeyID(fromZone: zone.zoneID.zoneName) else { continue }
                mineNow[journeyId] = parse(try await records(in: zone.zoneID, of: privateDB), owner: accountID ?? "")
            }
            // Just created or joined here: iCloud can briefly return the new journey without its
            // records (or not at all). Keep this device's copy for a couple of minutes instead of
            // dropping it, which flashed the empty Friends page until the next refresh.
            for (journeyId, savedAt) in justSaved {
                if mineNow[journeyId]?.member != nil {
                    justSaved[journeyId] = nil          // iCloud has it now
                } else if Date.now.timeIntervalSince(savedAt) < 120, let local = mine[journeyId] {
                    mineNow[journeyId] = local
                } else {
                    justSaved[journeyId] = nil
                }
            }
            let activeJoined = mineNow.filter { $0.value.member?.active == true }.map(\.key)
            // My ended journeys (I'm no longer active): their friends' records are read for «رحلات سابقة».
            let ended = mineNow.filter { $0.value.member?.active == false }.map(\.key)

            // Still an active member in iCloud, but no habit here links to it: deleting a shared
            // habit directly (instead of Leave) used to leave CloudKit membership behind, so the
            // person stayed active and kept being cheered for a journey Friends showed nothing of
            // (see HabitStore.delete). Leave it once the gap has lasted (not on a freshly signed-in
            // second device still catching up on its own habit sync).
            var joined: [String] = []
            for journeyId in activeJoined {
                guard store?.habit(forJourney: journeyId) == nil, justSaved[journeyId] == nil else {
                    missingHabitSince[journeyId] = nil
                    joined.append(journeyId)
                    continue
                }
                guard missingHabitSince[journeyId] != nil else {
                    missingHabitSince[journeyId] = .now
                    joined.append(journeyId)
                    continue
                }
                guard Self.isOrphanedMembership(missingHabitSince: missingHabitSince[journeyId]) else {
                    joined.append(journeyId)
                    continue
                }
                missingHabitSince[journeyId] = nil
                journeyTrace("leaving \(journeyId): active with no linked habit")
                try? await leave(journeyId)
                mineNow[journeyId]?.member?.active = false   // reflected now, not after another refresh
            }

            // Members who joined since last time: open their read-only zones.
            for journeyId in joined { await acceptNewMembers(of: journeyId) }

            var friendsNow: [String: [String: MemberZone]] = [:]
            var failedZones: Set<JourneyRefreshMerge.ZoneKey> = []
            for zone in try await sharedDB.allRecordZones() {
                guard let journeyId = JourneyRecords.journeyID(fromZone: zone.zoneID.zoneName),
                      joined.contains(journeyId) || ended.contains(journeyId) else { continue }
                let owner = zone.zoneID.ownerName
                do {
                    friendsNow[journeyId, default: [:]][owner] = parse(try await records(in: zone.zoneID, of: sharedDB),
                                                                       owner: owner)
                } catch {
                    // Couldn't read this friend now: keep what was loaded before (not "they left").
                    failedZones.insert(JourneyRefreshMerge.ZoneKey(journeyId: journeyId, owner: owner))
                    journeyTrace("friend zone not fetched: \(Self.describe(error))")
                }
            }

            guard generation == self.generation else { return }
            mine = mineNow
            friends = JourneyRefreshMerge.keepingFailedZones(loaded: friendsNow, failed: failedZones, previous: friends)
            publish()
            syncError = nil
            // The journeys are known now: the page stops loading here, not after the follow-up work
            // below (ending, cheers, invite clean-up, reconcile), which can take several more requests.
            if !hasLoadedJourneys { hasLoadedJourneys = true }
            journeysKnown = true
            // Taps made before the journeys were known, in tap order (each day's record is named
            // after the day, so this can't count a day twice).
            let early = earlyCompletions
            earlyCompletions = []
            for tap in early { syncCompletion(of: tap.habit, day: tap.day, done: tap.done) }
            // A journey ends for me when a friend had joined and no friend is still in it. Decided
            // only from friends' records fetched just now (a zone that failed to load never ends a
            // journey), then saved in MY records the same way as leaving, so it stays ended on all
            // my devices whatever happens to the friend's records later.
            for journeyId in joined where Self.hasEnded(friendsNow[journeyId], me: accountID)
                && !failedZones.contains(where: { $0.journeyId == journeyId }) {
                await endJourney(journeyId)
            }
            await deliverCheers(friendZoneFailed: !failedZones.isEmpty)
            await removeOldPublicInvites(in: mineNow)
            journeyTrace("refresh:\(joined.count) journeys, \(friendsNow.values.map(\.count).reduce(0, +)) friend zones")
            await reconcile()
            throttle.refreshed()
            // A push subscription that iCloud didn't confirm is tried again here, once its wait is over.
            // Only for this session: account deletion (or another account) ends it during a refresh.
            if !throttle.isBlocked() { Task { guard generation == self.generation else { return }; await subscribeToFriendsChanges() } }
        } catch {
            throttle.refreshed()
            journeyTrace("refresh failed: \(Self.describe(error))")
            guard generation == self.generation else { return }
            syncError = friendsErrorMessage(error)
            // Rate limited: one refresh after the time iCloud asked for, not before.
            if throttle.record(error) {
                journeyTrace("rate limited: next refresh in \(Int(throttle.remainingWait().rounded(.up))) s")
                scheduleRefresh(at: throttle.nextRefresh(userInitiated: true))
            }
        }
    }

    // For the person's own actions (opening or sending an invite): if iCloud asks to wait a
    // little (HTTP 429 / busy), wait that long once and try again, instead of failing. A
    // refused request was not performed, and the retry saves the same record IDs, so it can
    // never create a second invitation.
    private func afterServerWait<T>(_ operation: () async throws -> T) async throws -> T {
        let pending = throttle.remainingWait()
        if pending > 0 {
            guard pending <= CloudThrottle.maximumActionWait else {
                throw CKError(.requestRateLimited, userInfo: [CKErrorRetryAfterKey: pending])
            }
            journeyTrace("rate limited: waiting \(Int(pending.rounded(.up))) s before the request")
            try await Task.sleep(for: .seconds(pending))
        }
        do {
            return try await operation()
        } catch {
            guard throttle.record(error), let wait = CloudThrottle.retryAfter(error),
                  wait <= CloudThrottle.maximumActionWait else { throw error }
            journeyTrace("rate limited: waiting \(Int(wait.rounded(.up))) s, then one retry")
            try await Task.sleep(for: .seconds(wait))
            return try await operation()
        }
    }

    // Every record in a zone (the zones are small: one journey).
    private func records(in zoneID: CKRecordZone.ID, of database: CKDatabase) async throws -> [CKRecord] {
        var result: [CKRecord] = []
        var token: CKServerChangeToken?
        var more = true
        while more {
            let changes = try await database.recordZoneChanges(inZoneWith: zoneID, since: token)
            result += changes.modificationResultsByID.values.compactMap { try? $0.get().record }
            token = changes.changeToken
            more = changes.moreComing
        }
        return result
    }

    fileprivate func parse(_ records: [CKRecord], owner: String) -> MemberZone {
        var zone = MemberZone()
        for record in records {
            switch record.recordType {
            case JourneyRecords.journeyType:
                guard let journeyId = JourneyRecords.journeyID(fromZone: record.recordID.zoneID.zoneName) else { break }
                zone.journey = Self.journey(from: record, id: journeyId)
            case JourneyRecords.memberType:
                zone.member = Self.member(from: record, id: owner)
            case JourneyRecords.completionType:
                if let day = record["day"] as? String {
                    zone.days.insert(day)
                    zone.recordedAt[day] = record["recordedAt"] as? Date
                }
            case JourneyRecords.inviteType:
                if let invite = Self.ownInvite(from: record, inviter: owner) { zone.invites.append(invite) }
            case JourneyRecords.cheerType:
                if let to = record["to"] as? String, let day = record["day"] as? String {
                    zone.cheers.append(Cheer(to: to, day: day, sentAt: record["sentAt"] as? Date ?? .distantPast))
                }
            default:
                break
            }
        }
        return zone
    }

    fileprivate func publish() {
        guard let me = accountID else { states = []; pastStates = []; cheeredToday = []; cheersReceivedToday = [:]; return }
        let today = DayKey.key(for: .now)
        cheeredToday = Set(mine.flatMap { journeyId, zone in
            zone.cheers.filter { $0.day == today }.map { "\(journeyId)|\($0.to)" }
        })
        cheeredToday.formUnion(sentCheers.filter { $0.hasPrefix(today + "|") }.map { String($0.dropFirst(today.count + 1)) })
        cheersReceivedToday = friends.compactMapValues { zones in
            let names = zones.values
                .filter { zone in zone.cheers.contains { $0.to == me && $0.day == today } }
                .compactMap { $0.member?.displayName }
                .sorted()
            return names.isEmpty ? nil : names
        }
        var active: [JourneyState] = []
        var past: [JourneyState] = []
        for (journeyId, own) in mine {
            guard let ownMember = own.member else { continue }
            let others = friends[journeyId] ?? [:]
            // The creator's copy of the journey is the reference; every member keeps one.
            let creatorCopy = others.values.first { $0.member?.role == "owner" }?.journey
            guard let journey = creatorCopy ?? own.journey ?? others.values.compactMap(\.journey).first else { continue }
            // The owner deleted it for everyone (Lamis/FriendsOrbitView.swift "Delete Journey"):
            // drops it from both `states` and `pastStates`, for every member including the owner,
            // the moment their own sync has read the owner's zone with this flag set.
            guard !journey.deleted else { continue }

            var members = [ownMember]
            var completions = own.days.map { JourneyCompletion(uid: me, day: $0, recordedAt: own.recordedAt[$0]) }
            for (uid, zone) in others where uid != me {
                guard let member = zone.member else { continue }
                members.append(member)
                completions += zone.days.map { JourneyCompletion(uid: uid, day: $0, recordedAt: zone.recordedAt[$0]) }
            }
            let state = JourneyState(
                journey: journey,
                members: members.sorted { ($0.joinedAt ?? .distantPast) < ($1.joinedAt ?? .distantPast) },
                completions: completions.sorted { ($0.day, $0.uid) < ($1.day, $1.uid) }
            )
            let hadFriend = members.contains { $0.id != me }
            if ownMember.active && !Self.hasEnded(others, me: me) {
                active.append(state)
            } else if hadFriend {
                past.append(state)   // left by me, or ended because every friend left
            }
        }
        let newestFirst: (JourneyState, JourneyState) -> Bool = {
            ($0.journey.createdAt ?? .distantPast) > ($1.journey.createdAt ?? .distantPast)
        }
        states = active.sorted(by: newestFirst)
        pastStates = past.sorted(by: newestFirst)
    }

    // A friend had joined and nobody else is active any more (only from records actually read).
    fileprivate static func hasEnded(_ friendZones: [String: MemberZone]?, me: String?) -> Bool {
        hasEnded(friends: (friendZones ?? [:]).filter { $0.key != me }.compactMap(\.value.member))
    }

    static func hasEnded(friends: [JourneyMember]) -> Bool {
        !friends.isEmpty && friends.allSatisfy { !$0.active }
    }

    // Ends a journey for me: cancels my open invites to it (so nobody can join it later), then
    // leaves it like «مغادرة الرحلة» (my member record inactive, my habit unlinked and kept as a
    // personal habit). Points, completions and every member's records stay as they are.
    private func endJourney(_ journeyId: String) async {
        // Who was in it and the habit. publish() has already moved the journey to «رحلات سابقة»
        // when this runs, so it's read from there (it used to be looked up among the active ones
        // only, and the notification fell back to the general wording).
        let (habit, names) = Self.endingDetails(of: journeyId, active: states, past: pastStates, me: accountID)
        if let invites = try? await activeInvites(for: journeyId) {
            for invite in invites { try? await revokeInvite(invite.code) }
        }
        do {
            try await leave(journeyId)
            journeyTrace("journey ended (no friend left): \(journeyId)")
            await notifyJourneyEnded(journeyId, habit: habit, friends: names)
        } catch {
            journeyTrace("ending journey failed: \(Self.describe(error))")
        }
    }

    // Tells the person that the journey ended (until build 15 the friend just disappeared from the
    // page). A local notification, shown when Wahj notices the ending: on opening, while open, or
    // in the background when iCloud's silent push wakes Wahj. Once per journey.
    private func notifyJourneyEnded(_ journeyId: String, habit: String, friends: [String]) async {
        let center = UNUserNotificationCenter.current()
        guard await center.notificationSettings().authorizationStatus != .notDetermined else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "انتهت الرحلة")
        content.body = Self.journeyEndedText(habit: habit, friends: friends)
        content.sound = .default
        content.threadIdentifier = "wahj.cheers"
        try? await center.add(UNNotificationRequest(identifier: "wahj.ended.\(journeyId)", content: content, trigger: nil))
    }

    // The habit and the friends' names of a journey that is ending, from wherever it is now (active
    // or already past). Empty when the journey isn't known, so the text falls back to the general one.
    static func endingDetails(of journeyId: String, active: [JourneyState], past: [JourneyState],
                              me: String?) -> (habit: String, friends: [String]) {
        guard let state = active.first(where: { $0.id == journeyId }) ?? past.first(where: { $0.id == journeyId }) else {
            return ("", [])
        }
        let names = state.members.filter { $0.id != me }.map(\.displayName).filter { !$0.isEmpty }.sorted()
        return (state.journey.habitTitle, names)
    }

    static func journeyEndedText(habit: String, friends: [String]) -> String {
        // A comma, not «و» glued to the next name (Latin names read badly that way).
        let with = friends.joined(separator: appUsesArabic ? "، " : ", ")
        if with.isEmpty || habit.isEmpty {
            return String(localized: "ما بقى أحد في رحلتك المشتركة فانتهت. عادتك ونقاطك باقية، والرحلة محفوظة في رحلاتك السابقة.")
        }
        return String(localized: "انتهت رحلتك مع \(with) في \(habit). عادتك ونقاطك باقية، والرحلة محفوظة في رحلاتك السابقة.")
    }

    // MARK: Directory of members

    // All member links of a journey: link.<id>.0, .1, … are claimed in order, never deleted.
    private func links(of journeyId: String) async throws -> [CKRecord] {
        var found: [CKRecord] = []
        var start = 0
        while start < 200 {
            let ids = (start..<start + 10).map { JourneyRecords.linkID(journeyId, $0) }
            let results = try await publicDB.records(for: ids)
            var reachedEnd = false
            for id in ids {
                if case .success(let record)? = results[id] { found.append(record) } else { reachedEnd = true }
            }
            if reachedEnd { break }
            start += 10
        }
        return found
    }

    // Publishes the link to the user's read-only zone so the other members can open it.
    // A slot already taken by someone else can't be overwritten (only its creator can
    // change a public record), so the user takes the next free one.
    private func publishLink(journeyId: String, shareURL: URL) async throws {
        let existing = try await links(of: journeyId)
        if let own = existing.first(where: { isMe($0.creatorUserRecordID) }) {
            guard own["shareURL"] as? String != shareURL.absoluteString else { return }
            own["shareURL"] = shareURL.absoluteString
            _ = try await publicDB.modifyRecords(saving: [own], deleting: [], savePolicy: .changedKeys)
            return
        }
        var index = existing.count
        while index < existing.count + 50 {
            let record = CKRecord(recordType: JourneyRecords.publicLinkType, recordID: JourneyRecords.linkID(journeyId, index))
            record["journeyID"] = journeyId
            record["shareURL"] = shareURL.absoluteString
            let result = try await publicDB.modifyRecords(saving: [record], deleting: [], savePolicy: .ifServerRecordUnchanged)
            switch result.saveResults[record.recordID] {
            case .success?:
                journeyTrace("publishLink: slot \(index)")
                return
            case .failure(let error)?:
                let code = (error as? CKError)?.code
                guard code == .serverRecordChanged || code == .permissionFailure else { throw error }
                index += 1      // someone else has this slot
            case nil:
                index += 1
            }
        }
        throw JourneyError.invalid
    }

    // Opens (accepts) the read-only zones of members this device hasn't opened yet.
    private func acceptNewMembers(of journeyId: String) async {
        guard let me = accountID, let links = try? await links(of: journeyId) else { return }
        let key = "journeys.opened.\(me)"
        var opened = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
        for link in links where !isMe(link.creatorUserRecordID) {
            guard let text = link["shareURL"] as? String, !opened.contains(text), let url = URL(string: text) else { continue }
            if let notBefore = linkRetryAfter[text], notBefore > .now { continue }
            if throttle.isBlocked() { break }
            do {
                let metadata = try await container.shareMetadata(for: url)
                if metadata.participantRole != .owner {
                    _ = try await container.accept(metadata)
                }
                opened.insert(text)
                journeyTrace("opened a member zone of \(journeyId)")
            } catch {
                journeyTrace("open member zone failed: \(Self.describe(error))")
                // Tried again later, not on every refresh (at least as late as iCloud asks).
                throttle.record(error)
                linkRetryAfter[text] = max(Date.now.addingTimeInterval(10 * 60),
                                           Date.now.addingTimeInterval(throttle.remainingWait()))
            }
        }
        // Written only when it changed (each write also notifies the settings sync).
        if opened != Set(UserDefaults.standard.stringArray(forKey: key) ?? []) {
            UserDefaults.standard.set(Array(opened), forKey: key)
        }
    }

    // MARK: Writing the user's own zone

    // Creates (or reuses) the user's zone for a journey with its read-only share,
    // and publishes the share link. Returns nothing; the records are saved in `records`.
    private func writeOwnZone(journeyId: String, records: [CKRecord], title: String) async throws {
        let zoneID = zoneID(journeyId)
        _ = try await afterServerWait { try await privateDB.modifyRecordZones(saving: [CKRecordZone(zoneID: zoneID)], deleting: []) }

        let shareID = CKRecord.ID(recordName: CKRecordNameZoneWideShare, zoneID: zoneID)
        var share: CKShare
        if let existing = try? await privateDB.record(for: shareID) as? CKShare {
            share = existing
        } else {
            share = CKShare(recordZoneID: zoneID)
            share.publicPermission = .readOnly
            share[CKShare.SystemFieldKey.title] = title
        }

        let result = try await afterServerWait {
            try await privateDB.modifyRecords(saving: records + [share], deleting: [], savePolicy: .changedKeys)
        }
        let failures = result.saveResults.compactMap { id, saved -> (CKRecord.ID, Error)? in
            if case .failure(let error) = saved { return (id, error) }
            return nil
        }
        if let first = failures.first {
            for (id, error) in failures {
                journeyTrace("writeOwnZone: \(id.recordName) failed: \(Self.describe(error)) \(error.localizedDescription)")
            }
            // The zone saves all or nothing: records that were fine only report "atomic
            // failure" (batchRequestFailed). Show the one that actually failed.
            throw failures.first { ($0.1 as? CKError)?.code != .batchRequestFailed }?.1 ?? first.1
        }
        if case .success(let saved as CKShare)? = result.saveResults[share.recordID] { share = saved }

        guard let url = share.url else { throw JourneyError.invalid }
        try await publishLink(journeyId: journeyId, shareURL: url)
    }

    private func journeyRecord(_ journey: SharedJourney) -> CKRecord {
        let record = CKRecord(recordType: JourneyRecords.journeyType,
                              recordID: CKRecord.ID(recordName: JourneyRecords.journeyName, zoneID: zoneID(journey.id)))
        record["habitTitle"] = journey.habitTitle
        record["habitIcon"] = journey.habitIcon
        record["habitDays"] = journey.habitDays.sorted()
        record["constellationIndex"] = journey.constellationIndex
        record["createdBy"] = journey.createdBy
        record["createdAt"] = journey.createdAt ?? .now
        // Only written when actually true (2026-12-23 real-device find): CloudKit Production's
        // schema is a manually-promoted copy of Development's and doesn't yet have this field
        // (added this session for deleteJourneyForEveryone, never promoted from the Console —
        // that's a one-time action only the account owner can do, not something achievable from
        // here). Writing it unconditionally made every brand-new Journey record — written on
        // every single journey creation — rejected by Production with CKError 12 (invalidArguments,
        // "unknown field"), which is why creating a journey failed while existing journeys and
        // their invite links kept working untouched. Omitting the key when false (the default,
        // and the case for every journey until one is actually deleted) avoids depending on the
        // field at all for creation; `deleted: record["deleted"] as? Bool ?? false` below already
        // treats a missing key as false, so nothing about reading changes.
        if journey.deleted { record["deleted"] = true }
        return record
    }

    private func memberRecord(_ journeyId: String, fields: [String: CKRecordValue]) -> CKRecord {
        let record = CKRecord(recordType: JourneyRecords.memberType,
                              recordID: CKRecord.ID(recordName: JourneyRecords.memberName, zoneID: zoneID(journeyId)))
        for (key, value) in fields { record[key] = value }
        return record
    }

    private func completionRecord(_ journeyId: String, day: String, at date: Date = .now) -> CKRecord {
        let record = CKRecord(recordType: JourneyRecords.completionType,
                              recordID: CKRecord.ID(recordName: JourneyRecords.completionName(day), zoneID: zoneID(journeyId)))
        record["day"] = day
        record["recordedAt"] = date
        return record
    }

    // MARK: Creating a journey and invites

    // Shares one of the user's habits as a new journey. The user is its first member.
    func createJourney(for habit: Habit, constellationIndex: Int) async throws -> String {
        guard let me = accountID else { throw JourneyError.notSignedIn }
        // Four active journeys at a time (Lamis/JourneyActiveLimit.swift); completed ones never count.
        guard !JourneyActiveLimit.isAtLimit(states) else { throw JourneyError.tooManyActive }
        let journeyId = UUID().uuidString
        let journey = SharedJourney(id: journeyId, habitTitle: habit.name, habitIcon: habit.icon,
                                    habitDays: habit.days.sorted(), constellationIndex: constellationIndex,
                                    createdBy: me, createdAt: .now)
        let member = JourneyMember(id: me, displayName: displayName, role: "owner",
                                   streak: habit.streak, active: true, joinedAt: .now)
        journeyTrace("createJourney: saving \(journeyId)")
        do {
            try await writeOwnZone(journeyId: journeyId, records: [
                journeyRecord(journey),
                memberRecord(journeyId, fields: Self.fields(of: member))
            ], title: habit.name)
        } catch {
            journeyTrace("createJourney failed: \(Self.describe(error))")
            throw error
        }
        journeyTrace("createJourney: done")

        mine[journeyId] = MemberZone(journey: journey, member: member)
        justSaved[journeyId] = .now
        publish()
        store?.linkHabit(habit.id, toJourney: journeyId)
        refresh(userInitiated: true)
        return journeyId
    }

    // A new random invite to an existing journey, valid for 7 days.
    func createInvite(for journeyId: String) async throws -> InviteSummary {
        guard let me = accountID else { throw JourneyError.notSignedIn }
        guard let journey = state(for: journeyId)?.journey ?? mine[journeyId]?.journey else { throw JourneyError.invalid }
        // Three people already: no room for anyone else (Lamis/JourneyCapacity.swift).
        if let state = state(for: journeyId), JourneyCapacity.isFull(state) { throw JourneyError.full }

        let code = InviteCode.make()
        let expires = Date.now.addingTimeInterval(InviteCode.lifetime)
        let invite = InviteSummary(code: code, journeyId: journeyId, inviterUid: me, inviterName: displayName,
                                   habitTitle: journey.habitTitle, habitIcon: journey.habitIcon,
                                   habitDays: journey.habitDays, constellationIndex: journey.constellationIndex,
                                   expiresAt: expires, revoked: false)
        journeyTrace("createInvite: writing invite for journey \(journeyId)")
        defer { journeyTrace("createInvite: finished") }

        // The public invite (anyone with the code can read it; only the user can change it).
        let shared = CKRecord(recordType: JourneyRecords.publicInviteType, recordID: JourneyRecords.publicInviteID(code))
        shared["journeyID"] = journeyId
        shared["inviterName"] = invite.inviterName
        shared["habitTitle"] = invite.habitTitle
        shared["habitIcon"] = invite.habitIcon
        shared["habitDays"] = invite.habitDays
        shared["constellationIndex"] = invite.constellationIndex
        shared["expiresAt"] = expires
        shared["revoked"] = false
        let saved = try await afterServerWait {
            try await publicDB.modifyRecords(saving: [shared], deleting: [], savePolicy: .ifServerRecordUnchanged)
        }
        if case .failure(let error)? = saved.saveResults[shared.recordID] { throw error }

        // The user's own copy, to list and cancel it later on any of their devices.
        let own = CKRecord(recordType: JourneyRecords.inviteType,
                           recordID: CKRecord.ID(recordName: JourneyRecords.ownInviteName(code), zoneID: zoneID(journeyId)))
        own["code"] = code
        own["expiresAt"] = expires
        own["revoked"] = false
        _ = try await afterServerWait { try await privateDB.modifyRecords(saving: [own], deleting: [], savePolicy: .changedKeys) }
        mine[journeyId]?.invites.append(invite)
        return invite
    }

    // The user's own invites to a journey that can still be used.
    func activeInvites(for journeyId: String) async throws -> [InviteSummary] {
        guard let me = accountID else { return [] }
        let records = try await records(in: zoneID(journeyId), of: privateDB)
        let invites = parse(records, owner: me).invites
        mine[journeyId]?.invites = invites
        let journey = state(for: journeyId)?.journey
        return invites
            .filter { !$0.revoked && !$0.isExpired }
            .map { invite in
                InviteSummary(code: invite.code, journeyId: journeyId, inviterUid: me, inviterName: displayName,
                              habitTitle: journey?.habitTitle ?? "", habitIcon: journey?.habitIcon ?? "star",
                              habitDays: journey?.habitDays ?? Array(0...6),
                              constellationIndex: journey?.constellationIndex ?? 0,
                              expiresAt: invite.expiresAt, revoked: false)
            }
            .sorted { $0.expiresAt > $1.expiresAt }
    }

    // Cancelling deletes the public invite, so the code can't be opened again (an old build
    // that only marked it cancelled is still refused by InviteValidity). The user's own copy
    // stays, marked cancelled, so it's hidden from their list.
    func revokeInvite(_ code: String) async throws {
        let publicID = JourneyRecords.publicInviteID(code)
        var journeyId = mine.first { $0.value.invites.contains { $0.code == code } }?.key
        if journeyId == nil, let shared = try? await publicDB.record(for: publicID) {
            journeyId = shared["journeyID"] as? String
        }
        let result = try await publicDB.modifyRecords(saving: [], deleting: [publicID])
        if case .failure(let error)? = result.deleteResults[publicID],
           (error as? CKError)?.code != .unknownItem {
            throw error
        }

        if let journeyId {
            let own = CKRecord(recordType: JourneyRecords.inviteType,
                               recordID: CKRecord.ID(recordName: JourneyRecords.ownInviteName(code), zoneID: zoneID(journeyId)))
            own["revoked"] = true
            _ = try? await privateDB.modifyRecords(saving: [own], deleting: [], savePolicy: .changedKeys)
        }
    }

    // MARK: Opening and accepting an invite

    func lookup(_ code: String) async throws -> InviteLookup {
        guard accountID != nil else { throw JourneyError.notSignedIn }
        journeyTrace("lookup invite")
        let parsed: InviteSummary?
        do {
            let record = try await afterServerWait { try await publicDB.record(for: JourneyRecords.publicInviteID(code)) }
            parsed = Self.invite(from: record, code: code)
        } catch let error as CKError where error.code == .unknownItem {
            parsed = nil
        }
        // Missing, cancelled or expired: stop here, before any journey link or data is read
        // (even when an old record hasn't been cleaned up yet).
        if let blocked = InviteValidity.blocked(parsed) { return blocked }
        guard let invite = parsed else { return .invalid }
        // Checked on the server too: the user may have joined on another of their devices.
        let memberOnServer = isActiveMember(of: invite.journeyId) ? true : (try? await ownMemberIsActive(invite.journeyId)) == true
        if memberOnServer { return .alreadyMember(journeyId: invite.journeyId) }
        // Three people are in it already: an existing link can't add a fourth.
        if await isFull(invite.journeyId) { return .full }
        return .ready(invite)
    }

    // MARK: Journey size (Lamis/JourneyCapacity.swift)

    // Whether the journey already has the most people it can, me not counted. Fewer links from
    // other people than the limit can't be full, and then nothing else is read. Otherwise their
    // read-only zones are opened (as after joining) to count who is still active; a zone that
    // can't be read isn't counted. Couldn't tell (no directory): not full; joining checks again.
    private func isFull(_ journeyId: String) async -> Bool {
        guard let others = try? await links(of: journeyId).filter({ !isMe($0.creatorUserRecordID) }) else {
            journeyTrace("size check: directory not read")
            return false
        }
        guard JourneyCapacity.needsMemberCheck(otherLinks: others.count) else { return false }
        await acceptNewMembers(of: journeyId)
        guard let zones = try? await sharedDB.allRecordZones() else {
            journeyTrace("size check: friends' zones not read")
            return false
        }
        var active = 0
        for zone in zones where JourneyRecords.journeyID(fromZone: zone.zoneID.zoneName) == journeyId {
            guard let records = try? await records(in: zone.zoneID, of: sharedDB) else { continue }
            if parse(records, owner: zone.zoneID.ownerName).member?.active == true { active += 1 }
        }
        journeyTrace("size check: \(active) others active")
        return JourneyCapacity.isFull(activeMembers: active)
    }

    // Joined at the same moment as someone else and the journey turned out full: undo my joining.
    // Someone coming back after leaving is left again, as before (their earlier progress stays).
    // Someone new keeps nothing of it: their zone (with its share) is removed and their link
    // emptied, so nobody opens it; the link is reused if they join later.
    private func stepBack(from journeyId: String, cameBack: Bool) async {
        journeyTrace("joined a full journey: stepping back")
        if cameBack {
            let record = memberRecord(journeyId, fields: ["active": false as CKRecordValue])
            _ = try? await privateDB.modifyRecords(saving: [record], deleting: [], savePolicy: .changedKeys)
            return
        }
        if let own = try? await links(of: journeyId).first(where: { isMe($0.creatorUserRecordID) }) {
            own["shareURL"] = ""
            _ = try? await publicDB.modifyRecords(saving: [own], deleting: [], savePolicy: .changedKeys)
        }
        _ = try? await privateDB.modifyRecordZones(saving: [], deleting: [zoneID(journeyId)])
    }

    // The user's own cancelled or expired invites: delete their public records (older ones
    // included), once each. Runs within the normal Friends refresh; no background task.
    private func removeOldPublicInvites(in zones: [String: MemberZone]) async {
        guard let me = accountID else { return }
        let key = "journeys.invitesCleared." + me
        let done = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
        let codes = zones.values.flatMap(\.invites)
            .filter { InviteValidity.needsCleanup($0) && !done.contains($0.code) }
            .map(\.code)
        guard !codes.isEmpty else { return }
        let ids = codes.map(JourneyRecords.publicInviteID)
        guard let result = try? await publicDB.modifyRecords(saving: [], deleting: ids) else { return }
        let cleared = zip(codes, ids).filter { _, id in
            switch result.deleteResults[id] {
            case .success?: return true
            case .failure(let error)?: return (error as? CKError)?.code == .unknownItem
            case nil: return false
            }
        }.map(\.0)
        UserDefaults.standard.set(Array(done.union(cleared)), forKey: key)
        journeyTrace("old invites removed: \(cleared.count)")
    }

    private func isActiveMember(of journeyId: String) -> Bool {
        mine[journeyId]?.member?.active == true
    }

    private func ownMemberIsActive(_ journeyId: String) async throws -> Bool {
        let record = try await privateDB.record(for: CKRecord.ID(recordName: JourneyRecords.memberName, zoneID: zoneID(journeyId)))
        return record["active"] as? Bool ?? true
    }

    // Joining twice (tapping twice, opening the link again, or the inviter opening
    // their own invite) never adds a second membership: each person has exactly one
    // zone and one member record per journey.
    func accept(_ invite: InviteSummary) async throws -> InviteAcceptResult {
        guard let me = accountID else { throw JourneyError.notSignedIn }
        journeyTrace("accept: checking the invite again")
        switch try await lookup(invite.code) {
        case .alreadyMember(let journeyId): return .alreadyMember(journeyId: journeyId)
        case .invalid: return .invalid
        case .expired: return .expired
        case .revoked: return .revoked
        case .full: return .full
        case .tooManyActive: return .tooManyActive
        case .ready: break
        }
        // Four active journeys at a time (Lamis/JourneyActiveLimit.swift); completed ones never
        // count, and someone already a member of this journey is just reopening it, not adding one.
        if JourneyActiveLimit.isAtLimit(states), !states.contains(where: { $0.id == invite.journeyId }) {
            return .tooManyActive
        }

        let journeyId = invite.journeyId
        let journey = SharedJourney(id: journeyId, habitTitle: invite.habitTitle, habitIcon: invite.habitIcon,
                                    habitDays: invite.habitDays, constellationIndex: invite.constellationIndex,
                                    createdBy: invite.inviterUid, createdAt: nil)
        // Someone who left and comes back keeps their earlier completions and join date.
        let previous = try? await privateDB.record(for: CKRecord.ID(recordName: JourneyRecords.memberName, zoneID: zoneID(journeyId)))
        let member = JourneyMember(id: me, displayName: displayName,
                                   role: previous?["role"] as? String ?? "member",
                                   streak: 0, active: true,
                                   joinedAt: previous?["joinedAt"] as? Date ?? .now)
        var fields = Self.fields(of: member)
        fields["inviteCode"] = invite.code as CKRecordValue
        try await writeOwnZone(journeyId: journeyId, records: [
            journeyRecord(journey), memberRecord(journeyId, fields: fields)
        ], title: invite.habitTitle)
        journeyTrace("accept: joined \(journeyId)")

        // Checked again now that I have a place: someone may have joined at the same moment.
        // (isFull also opens the other members' zones, as below.)
        if await isFull(journeyId) {
            await stepBack(from: journeyId, cameBack: previous != nil)
            return .full
        }

        await acceptNewMembers(of: journeyId)
        mine[journeyId] = MemberZone(journey: journey, member: member)
        justSaved[journeyId] = .now
        publish()
        if store?.habit(forJourney: journeyId) == nil {
            store?.addSharedHabit(title: invite.habitTitle, icon: invite.habitIcon,
                                  days: Set(invite.habitDays), journeyID: journeyId)
        }
        refresh(userInitiated: true)
        return .joined(journeyId: journeyId)
    }

    // MARK: Leaving

    // The member is marked inactive; their past completions stay in the journey.
    func leave(_ journeyId: String) async throws {
        guard accountID != nil else { throw JourneyError.notSignedIn }
        let record = memberRecord(journeyId, fields: ["active": false as CKRecordValue])
        let result = try await privateDB.modifyRecords(saving: [record], deleting: [], savePolicy: .changedKeys)
        if case .failure(let error)? = result.saveResults[record.recordID] { throw error }
        mine[journeyId]?.member?.active = false
        publish()
        if let habit = store?.habit(forJourney: journeyId) {
            store?.linkHabit(habit.id, toJourney: nil)
        }
    }

    // MARK: Deleting (owner only, for everyone)

    // Only the owner can do this, and it's for every member (Lamis/FriendsOrbitView.swift
    // "Delete Journey"): sets `deleted` on the owner's own Journey record — the one copy every
    // member's publish() already trusts as "the reference" (see publish()) — so each member's own
    // next sync drops it from both `states` and `pastStates`. Real, not merely local: it reuses
    // the same zone-sharing CloudKit already does for everything else here. It takes effect for a
    // given member once THEIR device has synced after this, not instantly on every device at once
    // (see the note on SharedJourney.deleted) — the app enforces the owner-only check, not a
    // server, so an older build could still try to call this on a journey it doesn't own; the
    // guard below refuses that locally, and only the owner's own zone is ever written to here.
    func deleteJourneyForEveryone(_ journeyId: String) async throws {
        guard accountID != nil else { throw JourneyError.notSignedIn }
        guard var journey = mine[journeyId]?.journey, mine[journeyId]?.member?.role == "owner" else {
            throw JourneyError.invalid
        }
        journey.deleted = true
        let record = journeyRecord(journey)
        let result = try await privateDB.modifyRecords(saving: [record], deleting: [], savePolicy: .changedKeys)
        if case .failure(let error)? = result.saveResults[record.recordID] { throw error }
        mine[journeyId]?.journey = journey
        publish()
        if let habit = store?.habit(forJourney: journeyId) {
            store?.linkHabit(habit.id, toJourney: nil)
        }
    }

    // MARK: Syncing progress

    // Mirrors a completion of a shared habit. The record is named after the day,
    // so syncing again can never count the same day twice.
    private func syncCompletion(of habit: Habit, day: String, done: Bool) {
        guard accountID != nil else { return }
        // Journeys not fetched yet: hold the tap instead of dropping it (sent in load()).
        if !journeysKnown, habit.sharedJourneyID != nil {
            earlyCompletions.append((habit, day, done))
            return
        }
        guard let journeyId = habit.sharedJourneyID, isActiveMember(of: journeyId) else { return }
        let doneAt = Date.now
        if done {
            mine[journeyId]?.days.insert(day)
            mine[journeyId]?.recordedAt[day] = doneAt
        } else {
            mine[journeyId]?.days.remove(day)
        }
        // Noted at the tap, so a refresh before the request runs never re-sends an undone day,
        // and catch-up sync knows today's completion was made here (Lamis/OrderedTasks.swift).
        if done {
            removePendingDeletion(journeyId, day)
            ownCompletions.add(journeyId, day, madeAt: doneAt)
        } else {
            addPendingDeletion(journeyId, day)
            ownCompletions.remove(journeyId, day)
        }
        publish()
        // One after another in tap order: a quick "done" then "undo" can't finish the other way round.
        completionRequests.enqueue(journeyId) { [weak self] in
            guard let self else { return }
            do {
                if done {
                    let result = try await self.privateDB.modifyRecords(
                        saving: [self.completionRecord(journeyId, day: day, at: doneAt)],
                        deleting: [], savePolicy: .changedKeys)
                    // A record that didn't save comes back here, not as a thrown error.
                    for case .failure(let error) in result.saveResults.values { throw error }
                    self.ownCompletions.uploaded(journeyId, day, madeAt: doneAt)   // kept if it failed
                } else {
                    try await self.deleteCompletion(journeyId, day)
                }
                try await self.syncStreak(of: habit, journeyId: journeyId)
            } catch {
                // Kept for the next refresh (adds come back from the personal log, deletions from the pending list).
                journeyTrace("syncCompletion failed: \(Self.describe(error))")
                self.syncError = friendsErrorMessage(error)
            }
        }
    }

    private func deleteCompletion(_ journeyId: String, _ day: String) async throws {
        let id = CKRecord.ID(recordName: JourneyRecords.completionName(day), zoneID: zoneID(journeyId))
        let result = try await privateDB.modifyRecords(saving: [], deleting: [id])
        if case .failure(let error)? = result.deleteResults[id], (error as? CKError)?.code != .unknownItem { throw error }
        removePendingDeletion(journeyId, day)
    }

    // Undone completions that couldn't reach iCloud yet (offline), retried on refresh.
    private var pendingKey: String { "journeys.pendingDeletions.\(accountID ?? "")" }
    private func pendingDeletions() -> Set<String> { Set(UserDefaults.standard.stringArray(forKey: pendingKey) ?? []) }
    private func addPendingDeletion(_ journeyId: String, _ day: String) {
        UserDefaults.standard.set(Array(pendingDeletions().union(["\(journeyId)|\(day)"])), forKey: pendingKey)
    }
    private func removePendingDeletion(_ journeyId: String, _ day: String) {
        UserDefaults.standard.set(Array(pendingDeletions().subtracting(["\(journeyId)|\(day)"])), forKey: pendingKey)
    }

    // Shared completions this device made itself and hasn't uploaded yet (Lamis/OrderedTasks.swift).
    private var ownCompletions: OwnSharedCompletions {
        OwnSharedCompletions(defaults: .standard, key: "journeys.ownCompletions.\(accountID ?? "")")
    }

    // Called when the app comes back to the front.
    func syncStreaks() {
        refresh()
    }

    private func syncStreak(of habit: Habit, journeyId: String) async throws {
        let current = store?.habits.first { $0.id == habit.id }?.streak ?? habit.streak
        guard mine[journeyId]?.member?.streak != current else { return }
        let result = try await privateDB.modifyRecords(saving: [memberRecord(journeyId, fields: ["streak": current as CKRecordValue])],
                                                       deleting: [], savePolicy: .changedKeys)
        for case .failure(let error) in result.saveResults.values { throw error }
        mine[journeyId]?.member?.streak = current
        publish()
    }

    // Brings the user's own zones up to date with their personal log: completions made
    // offline or on another device, undone ones, the streak and their display name.
    private func reconcile() async {
        guard let store else { return }
        for deletion in pendingDeletions() {
            let parts = deletion.split(separator: "|").map(String.init)
            guard parts.count == 2 else { continue }
            try? await deleteCompletion(parts[0], parts[1])
            mine[parts[0]]?.days.remove(parts[1])
        }
        let pending = pendingDeletions()
        let calendar = Calendar.current
        let todayKey = DayKey.key(for: .now)
        let own = ownCompletions
        own.removeDays(before: todayKey)
        for habit in store.habits {
            guard let journeyId = habit.sharedJourneyID, let zone = mine[journeyId],
                  let member = zone.member, member.active else { continue }

            var missing: [CKRecord] = []
            var day = calendar.startOfDay(for: member.joinedAt ?? .now)
            let today = calendar.startOfDay(for: .now)
            var steps = 0
            while day <= today, steps < 400 {
                let key = DayKey.key(for: day)
                // Today only if this device made it: another device's undo may not have reached
                // this device's personal data yet (Lamis/OrderedTasks.swift, JourneyCatchUp).
                if JourneyCatchUp.shouldUpload(day: key, today: todayKey,
                                               doneInPersonalLog: store.isCompleted(habit, on: day),
                                               onJourney: zone.days.contains(key),
                                               pendingUndo: pending.contains("\(journeyId)|\(key)"),
                                               madeOnThisDevice: own.contains(journeyId, key)) {
                    // The real time it was done (its Riyadh date counts), else that day's midnight.
                    let doneAt = store.log.records.last { $0.habitID == habit.id && $0.day == key }?.recordedAt
                    missing.append(completionRecord(journeyId, day: key, at: doneAt ?? day))
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
                steps += 1
            }

            var fields: [String: CKRecordValue] = [:]
            if member.streak != habit.streak { fields["streak"] = habit.streak as CKRecordValue }
            if member.displayName != displayName { fields["displayName"] = displayName as CKRecordValue }
            if !fields.isEmpty { missing.append(memberRecord(journeyId, fields: fields)) }
            guard !missing.isEmpty else { continue }

            do {
                _ = try await privateDB.modifyRecords(saving: missing, deleting: [], savePolicy: .changedKeys)
                for record in missing where record.recordType == JourneyRecords.completionType {
                    if let key = record["day"] as? String {
                        mine[journeyId]?.days.insert(key)
                        mine[journeyId]?.recordedAt[key] = record["recordedAt"] as? Date
                        own.remove(journeyId, key)   // uploaded: the note isn't needed any more
                    }
                }
                if fields["streak"] != nil { mine[journeyId]?.member?.streak = habit.streak }
                if fields["displayName"] != nil { mine[journeyId]?.member?.displayName = displayName }
                journeyTrace("reconcile \(journeyId): \(missing.count) updates")
            } catch {
                journeyTrace("reconcile failed: \(Self.describe(error))")
            }
        }
        publish()
    }

    // MARK: Account deletion

    // Removes everything this user put in iCloud for Friends: their own journey zones
    // (progress, invites, encouragement; the read-only shares end with them), the public
    // invite and directory records they created, and their access to friends' journeys.
    // Other members' own zones and data are never touched.
    func deleteMyFriendsData() async throws {
        guard let me = accountID else { return }
        let ownZones = try await privateDB.allRecordZones()
            .filter { JourneyRecords.journeyID(fromZone: $0.zoneID.zoneName) != nil }
        var publicIDs: [CKRecord.ID] = []
        for zone in ownZones {
            guard let journeyId = JourneyRecords.journeyID(fromZone: zone.zoneID.zoneName) else { continue }
            let content = parse((try? await records(in: zone.zoneID, of: privateDB)) ?? [], owner: me)
            publicIDs += content.invites.map { JourneyRecords.publicInviteID($0.code) }
            publicIDs += ((try? await links(of: journeyId)) ?? []).filter { isMe($0.creatorUserRecordID) }.map(\.recordID)
        }
        if !publicIDs.isEmpty {
            _ = try await publicDB.modifyRecords(saving: [], deleting: publicIDs)
        }
        if !ownZones.isEmpty {
            _ = try await privateDB.modifyRecordZones(saving: [], deleting: ownZones.map(\.zoneID))
        }
        // For a participant, deleting a shared zone only removes their access.
        let joined = try await sharedDB.allRecordZones()
            .filter { JourneyRecords.journeyID(fromZone: $0.zoneID.zoneName) != nil }
        if !joined.isEmpty {
            _ = try await sharedDB.modifyRecordZones(saving: [], deleting: joined.map(\.zoneID))
        }
        _ = try? await sharedDB.modifySubscriptions(saving: [], deleting: [Self.friendsSubscriptionID, Self.cheersSubscriptionID])
        subscriptionSaves = FriendsSubscriptionSaves()
        for key in ["journeys.opened.", "journeys.cheersSeen.", "journeys.subscribed.", "journeys.pendingDeletions.",
                    "journeys.invitesCleared."] {
            UserDefaults.standard.removeObject(forKey: key + me)
        }
        journeyTrace("account deletion: \(ownZones.count) own zones, \(joined.count) joined, \(publicIDs.count) public records")
        stopListening()
    }

    // MARK: Encouragement

    func hasCheered(_ memberID: String, in journeyId: String) -> Bool {
        cheeredToday.contains("\(journeyId)|\(memberID)")
    }

    // Sends a friend encouragement: once per friend per day, saved in the user's own
    // zone. The friend's app finds it on its next refresh (an iCloud push when one
    // arrives, opening the app, or every minute while it's open) and shows a notification.
    func cheer(_ memberID: String, in journeyId: String) async throws {
        guard accountID != nil else { throw JourneyError.notSignedIn }
        let key = "\(journeyId)|\(memberID)"
        guard isActiveMember(of: journeyId), !hasCheered(memberID, in: journeyId),
              sendingCheers.insert(key).inserted else { return }
        defer { sendingCheers.remove(key) }
        let day = DayKey.key(for: .now)
        let record = CKRecord(recordType: JourneyRecords.cheerType,
                              recordID: CKRecord.ID(recordName: JourneyRecords.cheerName(to: memberID, day: day),
                                                    zoneID: zoneID(journeyId)))
        record["to"] = memberID
        record["day"] = day
        record["sentAt"] = Date.now
        // Created only once a day per friend: if today's record already exists (sent from another
        // device, or a retry), it isn't overwritten. Overwriting it sent the friend a second push.
        let result = try await privateDB.modifyRecords(saving: [record], deleting: [], savePolicy: .ifServerRecordUnchanged)
        if case .failure(let error)? = result.saveResults[record.recordID],
           (error as? CKError)?.code != .serverRecordChanged {
            throw error
        }
        sentCheers.insert("\(day)|\(key)")
        mine[journeyId]?.cheers.append(Cheer(to: memberID, day: day, sentAt: .now))
        publish()
        journeyTrace("cheer sent in \(journeyId)")
    }

    // Shows a notification for each new encouragement sent to the user (once each;
    // older than two days are only marked as seen). Runs after every successful refresh.
    // The general push stays the fallback: iOS shows it whenever Wahj can't run. When Wahj can, the
    // detailed one replaces it, quietly if the general one was already seen (CheerAlert), so there's
    // one banner and one sound. A general push with nothing for the user (in a journey of three, one
    // friend encouraged the other) is removed too, unless a friend's records just failed to load.
    private func deliverCheers(friendZoneFailed: Bool) async {
        let fresh = takeNewCheers()
        let center = UNUserNotificationCenter.current()
        let general = await center.deliveredNotifications()
            .filter { Self.isCheersPush($0.request.content.userInfo) }
            .map(\.request.identifier)
        guard !fresh.isEmpty || !general.isEmpty else { return }

        var posted = false
        let settings = await center.notificationSettings()
        // Not asked here: iOS is asked after Nujaima's explanation when a journey is started or
        // joined (Lamis/NotificationExplanation.swift). The encouragement still shows in the journey.
        if !fresh.isEmpty, settings.authorizationStatus != .notDetermined {
            for cheer in fresh {
                let content = UNMutableNotificationContent()
                content.title = String(localized: "تشجيع من \(cheer.from)")
                // Not "\(cheer.from) يشجعك" (a friend's gender is never known, so a verb that must
                // agree with their name can't be chosen safely); "تشجيع من" avoids the agreement.
                content.body = String(localized: "تشجيع من \(cheer.from) على \(cheer.habit). كملوا نجمتكم سوا!")
                content.threadIdentifier = "wahj.cheers"
                if CheerAlert.isQuiet(appActive: Self.isAppActive, generalShown: !general.isEmpty,
                                      openedFromPushAt: Self.cheersPushOpenedAt, sentAt: cheer.sentAt) {
                    // Straight into Notification Center: no banner, no sound.
                    content.interruptionLevel = .passive
                } else {
                    content.sound = .default
                }
                let request = UNNotificationRequest(identifier: "wahj.cheer.\(cheer.id)", content: content, trigger: nil)
                try? await center.add(request)
            }
            posted = true
            journeyTrace("cheers: \(fresh.count) new")
        }
        if !general.isEmpty, CheerAlert.removesGeneral(postedDetailed: posted, friendZoneFailed: friendZoneFailed) {
            center.removeDeliveredNotifications(withIdentifiers: general)
        }
    }

    // Wahj is open on screen (a push that woke it in the background was already shown by iOS).
    private static var isAppActive: Bool {
        #if canImport(UIKit)
        UIApplication.shared.applicationState == .active
        #else
        true
        #endif
    }

    // A visible encouragement push from iCloud (cheersSubscription).
    nonisolated static func isCheersPush(_ userInfo: [AnyHashable: Any]) -> Bool {
        CKNotification(fromRemoteNotificationDictionary: userInfo)?.subscriptionID == cheersSubscriptionID
    }

    // Encouragement sent to the user that wasn't shown yet; marks everything as seen.
    fileprivate func takeNewCheers() -> [(id: String, from: String, habit: String, sentAt: Date)] {
        guard let me = accountID else { return [] }
        let key = "journeys.cheersSeen.\(me)"
        let wasSeen = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
        var seen = wasSeen
        var fresh: [(id: String, from: String, habit: String, sentAt: Date)] = []
        for (journeyId, zones) in friends {
            let habit = state(for: journeyId)?.journey.habitTitle ?? ""
            for (uid, zone) in zones {
                for cheer in zone.cheers where cheer.to == me {
                    let id = "\(journeyId)|\(uid)|\(cheer.day)"
                    guard seen.insert(id).inserted else { continue }
                    if cheer.sentAt > .now.addingTimeInterval(-2 * 24 * 60 * 60) {
                        fresh.append((id, zone.member?.displayName ?? String(localized: "صديق"), habit, cheer.sentAt))
                    }
                }
            }
        }
        // Written only when it changed (each write also notifies the settings sync).
        if seen != wasSeen { UserDefaults.standard.set(Array(seen), forKey: key) }
        return fresh
    }

    // Asks iCloud to wake the app when a friend's zone changes (silent push).
    // Silent pushes are not guaranteed, so refreshes also run on opening and every minute.
    // Saved once per app session and account, not once per install: the flag that was kept
    // on the device ("journeys.subscribed.<account>") could say "subscribed" while iCloud's
    // Production database had no subscription (e.g. set by an Xcode build that used the
    // Development environment, then updated to TestFlight), so no push was ever sent and
    // encouragement only showed when Wahj was opened. Saving the same ID again replaces it.
    //
    // Encouragement also has its own VISIBLE push (build 16). The silent push above only wakes Wahj
    // when iOS allows it: not after Wahj was swiped away, not with Background App Refresh off, and
    // throttled at any time, so encouragement often appeared only when Wahj was opened. A visible
    // push is shown by iOS whatever Wahj's state. The shared database only allows database
    // subscriptions; limited to the Cheer record type, it fires only for encouragement records
    // (no schema change: Cheer already exists).
    //
    // Each subscription's own result is checked (build 16): the request only throws when it fails as
    // a whole, so a rejected encouragement subscription used to be counted as saved, with no retry
    // until the next launch. Now only subscriptions iCloud confirmed are remembered; the others are
    // tried again after a growing wait (FriendsSubscriptionSaves), from the regular refreshes.
    private func subscribeToFriendsChanges() async {
        guard let me = accountID, !isSavingSubscriptions else { return }
        let pending = subscriptionSaves.pending(for: me, language: AppLanguage.current.rawValue, now: .now)
        guard !pending.isEmpty else { return }
        isSavingSubscriptions = true
        defer { isSavingSubscriptions = false }
        do {
            let result = try await sharedDB.modifySubscriptions(saving: pending.map(Self.subscription(id:)), deleting: [])
            guard accountID == me else { return }
            var saved: Set<String> = []
            var serverWait: TimeInterval = 0
            for id in pending {
                switch result.saveResults[id] {
                case .success?:
                    saved.insert(id)
                    journeyTrace("subscription saved: \(id)")
                case .failure(let error)?:
                    serverWait = max(serverWait, CloudThrottle.retryAfter(error) ?? 0)
                    journeyTrace("subscription \(id) failed: \(Self.describe(error))")
                case nil:
                    journeyTrace("subscription \(id): no result from iCloud")
                }
            }
            subscriptionSaves.record(saved: saved, attempted: pending, now: .now, serverWait: serverWait)
            if let next = subscriptionSaves.retryAfter { journeyTrace("subscriptions: next try at \(next)") }
        } catch {
            guard accountID == me else { return }
            subscriptionSaves.record(saved: [], attempted: pending, now: .now,
                                     serverWait: CloudThrottle.retryAfter(error) ?? 0)
            journeyTrace("subscribe failed: \(Self.describe(error))")
        }
    }

    // The silent push for any change in friends' zones (unchanged since build 1).
    static func friendsSubscription() -> CKDatabaseSubscription {
        let subscription = CKDatabaseSubscription(subscriptionID: friendsSubscriptionID)
        let info = CKSubscription.NotificationInfo()
        info.shouldSendContentAvailable = true
        subscription.notificationInfo = info
        return subscription
    }

    static func subscription(id: String) -> CKDatabaseSubscription {
        id == cheersSubscriptionID ? cheersSubscription() : friendsSubscription()
    }

    // The visible encouragement push: title and text in Wahj's language (not the iPhone's), the
    // default sound, and content-available too, so Wahj (when iOS lets it run) fetches and replaces
    // it with the detailed one (who, which habit) in deliverCheers.
    static func cheersSubscription() -> CKDatabaseSubscription {
        let subscription = CKDatabaseSubscription(subscriptionID: cheersSubscriptionID)
        subscription.recordType = JourneyRecords.cheerType
        let info = CKSubscription.NotificationInfo()
        let text = cheerPushText
        info.title = text.title
        info.alertBody = text.body
        info.soundName = "default"
        info.shouldSendContentAvailable = true
        subscription.notificationInfo = info
        return subscription
    }

    // MARK: Parsing

    private static func fields(of member: JourneyMember) -> [String: CKRecordValue] {
        [
            "displayName": member.displayName as CKRecordValue,
            "role": member.role as CKRecordValue,
            "streak": member.streak as CKRecordValue,
            "active": member.active as CKRecordValue,
            "joinedAt": (member.joinedAt ?? .now) as CKRecordValue
        ]
    }

    private static func journey(from record: CKRecord, id: String) -> SharedJourney? {
        guard let title = record["habitTitle"] as? String else { return nil }
        return SharedJourney(
            id: id,
            habitTitle: title,
            habitIcon: record["habitIcon"] as? String ?? "star",
            habitDays: record["habitDays"] as? [Int] ?? Array(0...6),
            constellationIndex: record["constellationIndex"] as? Int ?? 0,
            createdBy: record["createdBy"] as? String ?? "",
            createdAt: record["createdAt"] as? Date,
            deleted: record["deleted"] as? Bool ?? false
        )
    }

    private static func member(from record: CKRecord, id: String) -> JourneyMember {
        JourneyMember(
            id: id,
            displayName: record["displayName"] as? String ?? String(localized: "صديق"),
            role: record["role"] as? String ?? "member",
            streak: record["streak"] as? Int ?? 0,
            active: record["active"] as? Bool ?? true,
            joinedAt: record["joinedAt"] as? Date,
            leftAt: (record["active"] as? Bool ?? true) ? nil : record.modificationDate,
            inviteCode: record["inviteCode"] as? String
        )
    }

    // The user's own invite copy (journey details are filled in by the caller).
    private static func ownInvite(from record: CKRecord, inviter: String) -> InviteSummary? {
        guard let code = record["code"] as? String, let expires = record["expiresAt"] as? Date,
              let journeyId = JourneyRecords.journeyID(fromZone: record.recordID.zoneID.zoneName) else { return nil }
        return InviteSummary(code: code, journeyId: journeyId, inviterUid: inviter, inviterName: "",
                             habitTitle: "", habitIcon: "star", habitDays: Array(0...6), constellationIndex: 0,
                             expiresAt: expires, revoked: record["revoked"] as? Bool ?? false)
    }

    private static func invite(from record: CKRecord, code: String) -> InviteSummary? {
        guard let journeyId = record["journeyID"] as? String,
              let expires = record["expiresAt"] as? Date else { return nil }
        return InviteSummary(
            code: code,
            journeyId: journeyId,
            inviterUid: record.creatorUserRecordID?.recordName ?? "",
            inviterName: record["inviterName"] as? String ?? String(localized: "صديق"),
            habitTitle: record["habitTitle"] as? String ?? "",
            habitIcon: record["habitIcon"] as? String ?? "star",
            habitDays: record["habitDays"] as? [Int] ?? Array(0...6),
            constellationIndex: record["constellationIndex"] as? Int ?? 0,
            expiresAt: expires,
            revoked: record["revoked"] as? Bool ?? false
        )
    }

    private static func describe(_ error: Error) -> String {
        let ns = error as NSError
        return "\(ns.domain) \(ns.code)"
    }
}

// The Friends push subscriptions saved in this app session (see JourneyService.subscribeToFriendsChanges).
// Only subscriptions iCloud confirmed are remembered, so a saved one isn't sent again; one that
// failed is tried again after 1, 2, 4… minutes (at most 30), or later if iCloud asked to wait.
// A different iCloud account starts over. The encouragement push carries its text in Wahj's
// language, so it's saved again when the language changes.
nonisolated struct FriendsSubscriptionSaves {
    static let all = [JourneyService.friendsSubscriptionID, JourneyService.cheersSubscriptionID]
    static let firstRetry: TimeInterval = 60
    static let longestRetry: TimeInterval = 30 * 60

    private(set) var account: String?
    private(set) var saved: Set<String> = []
    private(set) var failures = 0
    private(set) var retryAfter: Date?
    // The language the encouragement push text was last asked for (nil: not yet).
    private(set) var language: String?

    // The subscriptions still to save now (none while waiting to retry).
    mutating func pending(for account: String, language: String? = nil, now: Date = .now) -> [String] {
        if account != self.account { self = FriendsSubscriptionSaves(); self.account = account }
        if let language, language != self.language {
            saved.remove(JourneyService.cheersSubscriptionID)
            self.language = language
        }
        if let retryAfter, now < retryAfter { return [] }
        return Self.all.filter { !saved.contains($0) }
    }

    mutating func record(saved newlySaved: Set<String>, attempted: [String], now: Date = .now,
                         serverWait: TimeInterval = 0) {
        saved.formUnion(newlySaved)
        guard attempted.contains(where: { !saved.contains($0) }) else {
            failures = 0
            retryAfter = nil
            return
        }
        failures += 1
        let backoff = min(Self.firstRetry * pow(2, Double(failures - 1)), Self.longestRetry)
        retryAfter = now.addingTimeInterval(max(backoff, serverWait))
    }
}
