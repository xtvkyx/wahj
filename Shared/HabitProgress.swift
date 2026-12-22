//
//  HabitProgress.swift
//  Shared
//
//  The completion log and everything computed from it: constellation points,
//  which constellations are unlocked, the app streak and each habit's streak.
//  Foundation only, so the rules can be tested without the UI.
//

import Foundation

// MARK: - Day keys

// One calendar day in the device's local time zone, stored as "yyyy-MM-dd".
// A fixed Gregorian calendar keeps the key stable even if the user switches
// the device to the Hijri calendar; the day itself still follows local time.
enum DayKey {
    static func calendar(timeZone: TimeZone = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    static func key(for date: Date, calendar: Calendar = DayKey.calendar()) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    // Our weekday index: 0 = Saturday ... 6 = Friday (same as Habit.days).
    static func weekdayIndex(of date: Date, calendar: Calendar = DayKey.calendar()) -> Int {
        calendar.component(.weekday, from: date) % 7
    }
}

// MARK: - Log

// One completed day of one habit. At most one record per habit per day.
struct CompletionRecord: Codable, Hashable {
    var habitID: UUID
    var day: String                 // DayKey
    var constellationIndex: Int     // where the points go first (kept even if the selection changes)
    var recordedAt: Date
    // Example data for previews. Never counted in a real account.
    var isDemo: Bool?
    // Set when the habit was linked to a friends journey at the moment this completion was
    // recorded. My Sky's points (HabitProgress.constellations) never count these: a shared
    // habit's points belong only to the shared star (Lamis/SharedStarScore.swift), never to the
    // completing member's personal star. nil (older records, or a habit that wasn't shared yet)
    // still counts, so nobody's existing My Sky points are taken back by this rule.
    var isShared: Bool?

    var isUserCompletion: Bool { !(isDemo ?? false) }
}

// A missed day that the monthly streak saver forgave.
struct ForgivenDay: Codable, Hashable {
    var habitID: UUID
    var day: String
}

struct HabitLog: Codable, Equatable {
    var records: [CompletionRecord] = []
    var forgiven: [ForgivenDay] = []
}

// What the progress rules need to know about a habit.
protocol ProgressTrackable {
    var id: UUID { get }
    var days: Set<Int> { get }
    var createdAt: Date? { get }
    var durationDays: Int { get }
    // Set by "start a new streak": the journey counts again from this day.
    var journeyStartDate: Date? { get }
    // Days completed before the completion log existed (imported data).
    var baselineCompletedDays: Int? { get }
    var isDemoData: Bool { get }
}

// MARK: - Rules

enum HabitProgress {
    static let pointsPerCompletion = 5
    static let pointsPerConstellation = 100
    static let constellationCount = 14  // six classic constellations; سهيل، الثريا، المرزم، السماك؛ ثم
    // الجوزاء، الغميصاء، النثرة، الشعرى اليمانية (indices 10–13, appended 2026-12-22 — existing
    // indices 0–9 and everyone's saved progress/selection by index are unchanged)

    // MARK: Constellations

    struct Constellations: Equatable {
        var points: [Int] = Array(repeating: 0, count: HabitProgress.constellationCount)
        // Points earned after every constellation was full (nothing left to fill).
        var surplus = 0

        func isComplete(_ index: Int) -> Bool {
            points.indices.contains(index) && points[index] >= HabitProgress.pointsPerConstellation
        }

        // Open (Lamis, 2026-12-18): a new user starts with the first one only (Little Dipper, as in
        // onboarding). Once a constellation is complete, every one that isn't full yet is open: the
        // person chooses any of them as the next star, and only that one gets the points.
        // Completed ones are never offered again.
        var openIndices: [Int] {
            let notFull = points.indices.filter { !isComplete($0) }
            return completedCount == 0 ? Array(notFull.prefix(1)) : notFull
        }

        // Before 2026-12-18 only one was open at the start, then two at a time in order (finishing
        // one kept the other open and opened the next). Kept only to replay completions recorded
        // before that change exactly as they were counted (see legacyRoutingEnd).
        var legacyOpenIndices: [Int] {
            let limit = completedCount == 0 ? 1 : 2
            return Array(points.indices.filter { !isComplete($0) }.prefix(limit))
        }

        func isUnlocked(_ index: Int) -> Bool {
            guard points.indices.contains(index) else { return false }
            return isComplete(index) || openIndices.contains(index)
        }

        // Can be chosen as the star: open (Little Dipper only before the first is complete).
        func isSelectable(_ index: Int) -> Bool {
            openIndices.contains(index)
        }

        // Shows as unlocked/glowing rather than locked (2026-12-22 correction): choosing a star
        // only unlocks that one star, never the rest of the open ones. Before the first
        // constellation is complete, Little Dipper (the only selectable one) shows unlocked on its
        // own; after that, only the constellation the person has actually chosen (`selected`, their
        // saved selectedStarIndex) does.
        func isActiveTarget(_ index: Int, selected: Int) -> Bool {
            guard isSelectable(index) else { return false }
            return completedCount == 0 || index == min(max(selected, 0), HabitProgress.constellationCount - 1)
        }

        // Free to pick a *different* star than the one already chosen (2026-12-22 correction): once
        // any progress has been made toward the chosen one, switching away is blocked until it's
        // full — picking a star is a commitment, not just a preview. Before any progress (freshly
        // chosen, 0 points) or once it's complete, choosing is open again. isSelectable/isActiveTarget
        // say which stars exist to choose from and which currently shows active; this says whether a
        // *different* choice is allowed at all right now.
        func canSwitchChoice(selected: Int) -> Bool {
            let index = min(max(selected, 0), HabitProgress.constellationCount - 1)
            return points[index] == 0 || isComplete(index)
        }

        // What confirming a preview should actually save (2026-12-22, Choose Your Star
        // preview/confirm split): looking at other stars (`preview`) never changes anything by
        // itself; only this decides the real choice, and only when switching is still allowed right
        // now — a stale or disallowed preview (e.g. progress began on `current` while the screen was
        // still open) is simply dropped, keeping `current`. `preview == nil` (nothing was tapped
        // this time the screen was open) also keeps `current` unchanged.
        func confirmedSelection(current: Int, preview: Int?) -> Int {
            guard let preview, canSwitchChoice(selected: current) else { return current }
            return preview
        }

        var total: Int { points.reduce(0, +) }
        var unlockedCount: Int { points.indices.filter(isUnlocked).count }
        var completedCount: Int { points.indices.filter(isComplete).count }
    }

    // Replays the log in order. Each completion adds 5 points to the
    // constellation it was recorded for. A full constellation passes the rest
    // on to an open one; no constellation goes past 100.
    // Shared-habit completions (isShared == true) are excluded: their points belong only to the
    // shared journey's own star (SharedStarScore), never to My Sky.
    static func constellations(from records: [CompletionRecord], includeDemo: Bool = false) -> Constellations {
        var state = Constellations()
        let ordered = records
            .filter { includeDemo || $0.isUserCompletion }
            .filter { $0.isShared != true }
            .sorted { ($0.day, $0.recordedAt) < ($1.day, $1.recordedAt) }

        for record in ordered {
            var remaining = pointsPerCompletion
            while remaining > 0 {
                guard let index = target(preferred: record.constellationIndex, recordedAt: record.recordedAt, in: state) else {
                    state.surplus += remaining
                    break
                }
                let added = min(remaining, pointsPerConstellation - state.points[index])
                state.points[index] += added
                remaining -= added
            }
        }
        return state
    }

    // Completions recorded before this moment keep the routing they were counted with (one open,
    // then two at a time), so nobody's points move between constellations when the rules change.
    // Builds with the new rules can't exist before it (build 18 was uploaded on 2026-12-17).
    static let legacyRoutingEnd = Date(timeIntervalSince1970: 1_797_638_400)   // 2026-12-19 00:00 UTC

    private static func target(preferred: Int, recordedAt: Date, in state: Constellations) -> Int? {
        let index = min(max(preferred, 0), constellationCount - 1)
        // Before the change: only the "open" ones (legacyOpenIndices) could get points.
        // Since: any constellation that isn't full, i.e. the one the person chose.
        let open = recordedAt < legacyRoutingEnd ? state.legacyOpenIndices : state.openIndices

        if open.contains(index) { return index }

        // The chosen one is full (the next star isn't chosen yet), or was locked under the old
        // rules (e.g. after an undo): the points go to the next open one after it, else the
        // first open one.
        return open.first { $0 > index } ?? open.first
    }

    // MARK: Days

    // One habit's history, ready for day-by-day questions.
    struct Timeline {
        let habitID: UUID
        let days: Set<Int>
        let startKey: String
        let journeyStartKey: String?
        let durationDays: Int
        let baseline: Int
        let completedKeys: [String]      // sorted
        let completedSet: Set<String>
        let forgivenSet: Set<String>
        let calendar: Calendar

        init<H: ProgressTrackable>(habit: H, log: HabitLog, includeDemo: Bool, calendar: Calendar) {
            habitID = habit.id
            days = habit.days
            startKey = DayKey.key(for: habit.createdAt ?? .distantPast, calendar: calendar)
            journeyStartKey = habit.journeyStartDate.map { DayKey.key(for: $0, calendar: calendar) }
            durationDays = habit.durationDays
            baseline = habit.baselineCompletedDays ?? 0
            let keys = log.records
                .filter { $0.habitID == habit.id && (includeDemo || $0.isUserCompletion) }
                .map(\.day)
            completedSet = Set(keys)
            completedKeys = completedSet.sorted()
            forgivenSet = Set(log.forgiven.filter { $0.habitID == habit.id }.map(\.day))
            self.calendar = calendar
        }

        func isCompleted(_ key: String) -> Bool { completedSet.contains(key) }
        func isForgiven(_ key: String) -> Bool { forgivenSet.contains(key) }

        // Completed days in the current journey, counted before `key` (or all when nil).
        func journeyCompletions(before key: String? = nil) -> Int {
            // A day on/after "start a new streak" belongs to the new journey,
            // which starts from zero (no imported baseline).
            func isBeforeKey(_ day: String) -> Bool {
                guard let key else { return true }
                return day < key
            }
            if let restart = journeyStartKey, key.map({ $0 >= restart }) ?? true {
                return completedKeys.filter { $0 >= restart && isBeforeKey($0) }.count
            }
            let count = completedKeys.filter { $0 >= startKey && isBeforeKey($0) }.count
            return count + baseline
        }

        // Due on a day: on or after the start, on one of its chosen weekdays,
        // and the journey wasn't already finished before that day.
        func isDue(_ date: Date, key: String) -> Bool {
            guard key >= startKey,
                  days.contains(DayKey.weekdayIndex(of: date, calendar: calendar)) else { return false }
            return journeyCompletions(before: key) < durationDays
        }
    }

    // Streak over a set of timelines: consecutive due days on which every due
    // habit was completed (or forgiven by the saver). Days with nothing due
    // are skipped. Today only counts once it's complete, and never breaks it.
    static func streak(timelines: [Timeline], today: Date, calendar: Calendar) -> Int {
        guard !timelines.isEmpty,
              let earliest = timelines.map(\.startKey).min() else { return 0 }

        var day = calendar.startOfDay(for: today)
        var streak = 0
        var isToday = true
        var steps = 0

        while steps < 3_660 {
            let key = DayKey.key(for: day, calendar: calendar)
            if key < earliest { break }

            let due = timelines.filter { $0.isDue(day, key: key) }
            if !due.isEmpty {
                if due.allSatisfy({ $0.isCompleted(key) }) {
                    streak += 1
                } else if due.allSatisfy({ $0.isCompleted(key) || $0.isForgiven(key) }) {
                    // Forgiven by the monthly saver: keeps the streak without adding a day.
                } else if !isToday {
                    break
                }
            }

            isToday = false
            steps += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    static func appStreak<H: ProgressTrackable>(
        habits: [H], log: HabitLog, today: Date,
        calendar: Calendar = DayKey.calendar(), includeDemo: Bool = false
    ) -> Int {
        let timelines = habits
            .filter { includeDemo || !$0.isDemoData }
            .map { Timeline(habit: $0, log: log, includeDemo: includeDemo, calendar: calendar) }
        return streak(timelines: timelines, today: today, calendar: calendar)
    }
}
