//
//  AccountRestoration.swift
//  Wahj
//
//  A returning user on a new device (or after reinstalling): the account's data is still on
//  its way from iCloud. While `isWaiting`, the restoring spinner shows instead of onboarding;
//  while `holdsProfileWrites`, this device's settings aren't written to the synced profile,
//  so an empty or half-finished onboarding can't replace the name and look of the account.
//
//  It always resolves: the spinner ends when the profile arrives, when the first iCloud
//  download finishes (successfully or not) or after the timeout. Profile writes resume when
//  the profile arrives or the download finishes; after a timeout they stay held until then
//  (the device's settings are kept on the device meanwhile, and saved afterwards).
//
//  The provisional note (PersonalStore) is written when the wait starts, so it's on the
//  device even if the app is closed before the wait ends: whatever this device saves later
//  stays provisional, and a profile that arrives afterwards is still adopted. It's cleared
//  only when the account's profile arrives during the wait.
//

import Foundation

struct AccountRestoration: Equatable {
    // How long the spinner waits for the first download before showing onboarding.
    static let timeout: Duration = .seconds(20)

    private(set) var isWaiting = false
    private(set) var holdsProfileWrites = false

    enum Event { case profileArrived, downloadFinished, timedOut }

    // What to do with the provisional note.
    enum NoteAction { case begin, clear, keep }

    // Only when iCloud sync is on and nothing of the account is on this device yet; a
    // returning user whose data is already here never waits and gets no note.
    static func needsRestore(isSyncing: Bool, hasAccountData: Bool) -> Bool {
        isSyncing && !hasAccountData
    }

    // The account opened with iCloud sync on and nothing stored yet.
    @discardableResult
    mutating func start() -> NoteAction {
        isWaiting = true
        holdsProfileWrites = true
        return .begin
    }

    @discardableResult
    mutating func handle(_ event: Event) -> NoteAction {
        let wasHolding = holdsProfileWrites
        switch event {
        case .profileArrived:
            isWaiting = false
            holdsProfileWrites = false
            // The account's profile came during the wait: nothing provisional was saved.
            return wasHolding ? .clear : .keep
        case .downloadFinished:
            isWaiting = false
            holdsProfileWrites = false
            return .keep               // nothing found (or setup failed): a profile may come later
        case .timedOut:
            isWaiting = false          // onboarding can be shown; profile writes still wait
            return .keep
        }
    }

    mutating func reset() {
        isWaiting = false
        holdsProfileWrites = false
    }
}

#if DEBUG
// Debug builds only (HabitStore, `-WahjDelayRestore <seconds>`): what iCloud delivered during the
// delay is kept, merged, and handed back once when the delay is over. Nothing is dropped.
struct RestoreDelay {
    let seconds: Double
    private(set) var until: Date?
    private(set) var held: HabitStore.CloudArrival = []
    private(set) var isReleased = false

    // 0 (the launch option not given) means no delay at all.
    init(seconds: Double) {
        self.seconds = seconds
    }

    // Starts the delay once (when the account's storage opens); returns when it ends.
    mutating func start(at now: Date = .now) -> Date? {
        guard seconds > 0, until == nil else { return nil }
        until = now.addingTimeInterval(seconds)
        return until
    }

    // During the delay: keeps the arrival and returns true (the app doesn't read it yet).
    mutating func hold(_ arrival: HabitStore.CloudArrival, now: Date = .now) -> Bool {
        guard let until, !isReleased, now < until else { return false }
        held.formUnion(arrival)
        return true
    }

    // When the delay is over: everything held, once (nil before the end and every time after).
    mutating func release(now: Date = .now) -> HabitStore.CloudArrival? {
        guard let until, !isReleased, now >= until else { return nil }
        isReleased = true
        defer { held = [] }
        return held
    }
}
#endif
