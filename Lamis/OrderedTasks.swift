//
//  OrderedTasks.swift
//  Wahj
//
//  Small helpers for Friends syncing (Shared/SharedJourneys.swift):
//   - OrderedTasks: one journey's completion requests run one after another, in the order
//     of the taps. Started separately, a quick "done" then "undo" could finish the other way
//     round and leave the completion on iCloud after the person undid it.
//   - JourneyRefreshMerge: a friend whose data couldn't be fetched this time keeps what was
//     loaded before, instead of disappearing until a later refresh works.
//   - OwnSharedCompletions + JourneyCatchUp: catch-up sync uploads today's shared completion
//     only if THIS device made it. With the same Apple ID on two devices, an undo on one could
//     reach the other's personal data late, and its catch-up re-uploaded the undone completion.
//     Not a complete answer to cross-device conflicts; still open:
//       - a daily goal reached with taps on several devices (completed during a reload, not
//         noted here): that day reaches the journey the next day, as a past day;
//       - an undo that reaches a device only after midnight: that day is then a past day and
//         can be re-uploaded;
//       - done on one device and undo on another at the same time: whichever request iCloud
//         gets last wins.
//

import Foundation

@MainActor
final class OrderedTasks {
    // The last request queued for each key (a journey).
    private var tails: [String: Task<Void, Never>] = [:]

    // Runs `operation` after every earlier one with the same key has finished (or failed).
    // Different keys don't wait for each other.
    @discardableResult
    func enqueue(_ key: String, _ operation: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
        let previous = tails[key]
        let task = Task { @MainActor in
            await previous?.value
            await operation()
        }
        tails[key] = task
        return task
    }
}

enum JourneyRefreshMerge {
    struct ZoneKey: Hashable {
        let journeyId: String
        let owner: String
    }

    // The friends' zones after a refresh (journeyId → owner → zone). A zone that iCloud still
    // lists but that couldn't be fetched (`failed`) keeps its previous copy. Zones that aren't
    // listed any more (the share was removed) or of journeys left are not in `failed`: they go.
    static func keepingFailedZones<Zone>(loaded: [String: [String: Zone]], failed: Set<ZoneKey>,
                                         previous: [String: [String: Zone]]) -> [String: [String: Zone]] {
        var result = loaded
        for key in failed {
            guard let earlier = previous[key.journeyId]?[key.owner] else { continue }
            result[key.journeyId, default: [:]][key.owner] = earlier
        }
        return result
    }
}

// Shared completions this device made itself, kept on the device (UserDefaults, never synced),
// next to the pending undos. Each note keeps the time of its tap, so a slower earlier upload
// can't clear the note of a later tap.
struct OwnSharedCompletions {
    let defaults: UserDefaults
    let key: String

    private var notes: [String: Double] { defaults.dictionary(forKey: key) as? [String: Double] ?? [:] }
    private static func id(_ journeyId: String, _ day: String) -> String { "\(journeyId)|\(day)" }

    func contains(_ journeyId: String, _ day: String) -> Bool { notes[Self.id(journeyId, day)] != nil }

    // Tapped "done" here (before the upload starts).
    func add(_ journeyId: String, _ day: String, madeAt: Date) {
        var all = notes
        all[Self.id(journeyId, day)] = madeAt.timeIntervalSince1970
        defaults.set(all, forKey: key)
    }

    // Undone here, or uploaded by catch-up sync.
    func remove(_ journeyId: String, _ day: String) {
        var all = notes
        all[Self.id(journeyId, day)] = nil
        defaults.set(all, forKey: key)
    }

    // The upload of the tap made at `madeAt` succeeded: cleared only if no later tap replaced it.
    func uploaded(_ journeyId: String, _ day: String, madeAt: Date) {
        guard notes[Self.id(journeyId, day)] == madeAt.timeIntervalSince1970 else { return }
        remove(journeyId, day)
    }

    // Notes of earlier days aren't needed (past days are caught up anyway).
    func removeDays(before today: String) {
        let kept = notes.filter { ($0.key.split(separator: "|").last.map(String.init) ?? "") >= today }
        if kept.count != notes.count { defaults.set(kept, forKey: key) }
    }
}

enum JourneyCatchUp {
    // Whether catch-up sync uploads a missing shared completion for `day`.
    static func shouldUpload(day: String, today: String, doneInPersonalLog: Bool, onJourney: Bool,
                             pendingUndo: Bool, madeOnThisDevice: Bool) -> Bool {
        guard doneInPersonalLog, !onJourney, !pendingUndo else { return false }
        // Past days as before; today only when this device made it (another device uploads its own).
        return day < today || madeOnThisDevice
    }
}
