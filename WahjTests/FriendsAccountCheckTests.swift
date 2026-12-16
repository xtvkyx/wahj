//
//  FriendsAccountCheckTests.swift
//  WahjTests
//
//  When iCloud can't tell the account at launch, Friends checks again (when Wahj is back in front
//  and on a growing timer) until it knows; one check at a time; shared-habit taps are held until
//  the account is known and dropped only when there's no iCloud account (Lamis/FriendsAccountCheck.swift).
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct FriendsAccountCheckTests {
    // Answers in order (the last one repeats), counting lookups and how many run at once.
    private final class FakeICloud {
        var answers: [AppIdentity.ICloudAccount]
        var lookups = 0
        var running = 0
        var maxRunning = 0
        var finished: [AppIdentity.ICloudAccount] = []
        var waits: [Duration] = []
        var pause: Duration = .zero

        init(_ answers: [AppIdentity.ICloudAccount]) { self.answers = answers }

        func lookup() async -> AppIdentity.ICloudAccount {
            running += 1; maxRunning = max(maxRunning, running)
            if pause > .zero { try? await Task.sleep(for: pause) }
            running -= 1
            let answer = answers[min(lookups, answers.count - 1)]
            lookups += 1
            return answer
        }
    }

    private func makeCheck(_ fake: FakeICloud, connected: @escaping () -> Bool = { false },
                           maxWaits: Int = 10, realWait: Bool = false) -> FriendsAccountCheck {
        FriendsAccountCheck(
            lookup: { await fake.lookup() },
            begin: {},
            finish: { fake.finished.append($0) },
            isConnected: connected,
            sleep: { delay in
                fake.waits.append(delay)
                if fake.waits.count > maxWaits { throw CancellationError() }
                if realWait { try await Task.sleep(for: .seconds(1000)) }
            })
    }

    private func waitUntil(_ condition: () -> Bool) async {
        for _ in 0..<200 where !condition() { try? await Task.sleep(for: .milliseconds(10)) }
    }

    @Test func retriesUntilTheAccountIsKnownThenStops() async {
        let fake = FakeICloud([.unknown, .unknown, .signedIn("me")])
        let check = makeCheck(fake)
        await check.check()
        #expect(check.isWaitingForAccount)
        await waitUntil { fake.finished.count == 3 }
        #expect(fake.finished == [.unknown, .unknown, .signedIn("me")])
        #expect(!check.isWaitingForAccount)
        try? await Task.sleep(for: .milliseconds(50))
        #expect(fake.lookups == 3)                                  // no more checks once known
        #expect(fake.waits == [.seconds(15), .seconds(30)])
    }

    @Test func waitsGrowToFiveMinutes() async {
        let fake = FakeICloud([.unknown])
        let check = makeCheck(fake, maxWaits: 6)
        await check.check()
        await waitUntil { fake.waits.count == 7 }
        #expect(Array(fake.waits.prefix(6)) == [.seconds(15), .seconds(30), .seconds(60),
                                                .seconds(120), .seconds(300), .seconds(300)])
    }

    @Test func noAccountIsKnownAndStopsTheChecks() async {
        let fake = FakeICloud([.none])
        let check = makeCheck(fake)
        await check.check()
        #expect(!check.isWaitingForAccount)
        #expect(fake.waits.isEmpty)
    }

    @Test func alreadyConnectedFriendsAreNotRetried() async {
        // Friends already has an account: an unknown answer keeps everything as it is, as before.
        let fake = FakeICloud([.unknown])
        let check = makeCheck(fake, connected: { true })
        await check.check()
        #expect(!check.isWaitingForAccount)
        #expect(fake.waits.isEmpty)
        #expect(fake.lookups == 1)
    }

    @Test func onlyOneCheckRunsAtATime() async {
        let fake = FakeICloud([.signedIn("me")])
        fake.pause = .milliseconds(50)
        let check = makeCheck(fake)
        async let first: Void = check.check()
        async let second: Void = check.check()   // asked meanwhile: runs once, right after
        async let third: Void = check.check()
        _ = await (first, second, third)
        await waitUntil { fake.lookups == 2 }
        #expect(fake.maxRunning == 1)
        #expect(fake.lookups == 2)
    }

    @Test func backInFrontChecksNowInsteadOfWaiting() async {
        let fake = FakeICloud([.unknown, .signedIn("me")])
        let check = makeCheck(fake, realWait: true)               // the timer would wait 1000 s
        await check.check()
        check.appBecameActive()
        await waitUntil { fake.lookups == 2 }
        #expect(fake.finished == [.unknown, .signedIn("me")])
        #expect(!check.isWaitingForAccount)
    }

    @Test func backInFrontDoesNothingWhenKnown() async {
        let fake = FakeICloud([.signedIn("me")])
        let check = makeCheck(fake)
        await check.check()
        check.appBecameActive()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(fake.lookups == 1)
    }

    @Test func stopEndsTheRetries() async {
        let fake = FakeICloud([.unknown])
        let check = makeCheck(fake, realWait: true)
        await check.check()
        check.stop()
        #expect(!check.isWaitingForAccount)
        check.appBecameActive()                                    // nothing to retry anymore
        try? await Task.sleep(for: .milliseconds(50))
        #expect(fake.lookups == 1)
    }

    // MARK: Held taps (JourneyService)

    private func habit(_ name: String, journey: String?) -> Habit {
        var habit = Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false,
                          reminderTime: .now, durationDays: 21, dailyGoal: 1, isDemo: true)
        habit.sharedJourneyID = journey
        return habit
    }

    @Test func sharedTapsAreHeldWhileUnknownAndAcrossRetries() {
        let service = JourneyService()
        let store = HabitStore(previewHabits: [])
        service.beginAccountCheck(store: store)
        store.completionObserver?(habit("Water", journey: "J1"), "2026-12-16", true)
        store.completionObserver?(habit("Read", journey: nil), "2026-12-16", true)   // personal: not held
        #expect(service.heldCompletionCount == 1)

        service.endAccountCheck(.unknown)
        #expect(service.isAccountUnknown)
        #expect(!service.isCheckingAccount)
        #expect(store.completionObserver != nil)                   // still listening
        store.completionObserver?(habit("Water", journey: "J1"), "2026-12-16", false)
        #expect(service.heldCompletionCount == 2)                  // the undo too, in tap order

        service.beginAccountCheck(store: store)                    // a retry keeps them
        #expect(service.heldCompletionCount == 2)
        #expect(service.isAccountUnknown)                          // the message stays, no flicker
    }

    @Test func heldTapsAreDroppedOnlyWithoutAnICloudAccount() {
        let service = JourneyService()
        let store = HabitStore(previewHabits: [])
        service.beginAccountCheck(store: store)
        store.completionObserver?(habit("Water", journey: "J1"), "2026-12-16", true)
        service.endAccountCheck(.unknown)
        #expect(service.heldCompletionCount == 1)

        service.beginAccountCheck(store: store)
        service.endAccountCheck(.none)                             // confirmed: no iCloud account
        #expect(service.heldCompletionCount == 0)
        #expect(!service.isAccountUnknown)
        #expect(store.completionObserver == nil)
    }

    @Test func signingOutOfWahjEndsTheWait() {
        let service = JourneyService()
        let store = HabitStore(previewHabits: [])
        service.beginAccountCheck(store: store)
        store.completionObserver?(habit("Water", journey: "J1"), "2026-12-16", true)
        service.endAccountCheck(.unknown)
        service.cancelAccountCheck()
        #expect(service.heldCompletionCount == 0)
        #expect(!service.isAccountUnknown)
        #expect(!service.isCheckingAccount)
    }
}
