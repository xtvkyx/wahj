//
//  JourneySyncReliabilityTests.swift
//  WahjTests
//
//  Friends syncing: completion requests finish in tap order (B2), a friend whose data
//  couldn't be fetched keeps their earlier data (B3), and a failed completion sync shows
//  the app's own message in Arabic and English, never iCloud's text (B5). Catch-up sync uploads
//  today's completion only if this device made it (same Apple ID on two devices).
//

import CloudKit
import Foundation
import Testing
@testable import Wahj

@MainActor
struct JourneySyncReliabilityTests {
    // MARK: B2 – tap order

    // A stand-in for iCloud: one journey's completion days, with each request taking a while.
    private final class FakeServer {
        var days: Set<String> = []
        var log: [String] = []
        func save(_ day: String, delay: Duration) async {
            try? await Task.sleep(for: delay)
            days.insert(day)
            log.append("save \(day)")
        }
        func delete(_ day: String, delay: Duration) async {
            try? await Task.sleep(for: delay)
            days.remove(day)
            log.append("delete \(day)")
        }
    }

    @Test func aSlowSaveThenAQuickUndoFinishInTapOrder() async {
        let queue = OrderedTasks()
        let server = FakeServer()
        queue.enqueue("journey") { await server.save("2026-12-05", delay: .milliseconds(150)) }   // done
        let last = queue.enqueue("journey") { await server.delete("2026-12-05", delay: .zero) }  // undo, quick
        await last.value
        #expect(server.log == ["save 2026-12-05", "delete 2026-12-05"])
        #expect(server.days.isEmpty)                    // undone, as the person left it
    }

    @Test func doneUndoDoneEndsDone() async {
        let queue = OrderedTasks()
        let server = FakeServer()
        queue.enqueue("journey") { await server.save("d", delay: .milliseconds(80)) }
        queue.enqueue("journey") { await server.delete("d", delay: .milliseconds(10)) }
        let last = queue.enqueue("journey") { await server.save("d", delay: .zero) }
        await last.value
        #expect(server.log == ["save d", "delete d", "save d"])
        #expect(server.days == ["d"])
    }

    @Test func aFailedRequestDoesNotBlockTheNextOne() async {
        let queue = OrderedTasks()
        var events: [String] = []
        queue.enqueue("journey") {
            do { throw CKError(.networkUnavailable) } catch { events.append("first failed") }
        }
        let last = queue.enqueue("journey") { events.append("second ran") }
        await last.value
        #expect(events == ["first failed", "second ran"])
    }

    @Test func differentJourneysDoNotWaitForEachOther() async {
        let queue = OrderedTasks()
        var events: [String] = []
        let slow = queue.enqueue("journey-1") {
            try? await Task.sleep(for: .milliseconds(300))
            events.append("journey-1")
        }
        let quick = queue.enqueue("journey-2") { events.append("journey-2") }
        await quick.value
        #expect(events == ["journey-2"])                 // journey-1 still running
        await slow.value
        #expect(events == ["journey-2", "journey-1"])
    }

    // MARK: B3 – a failed fetch keeps the earlier data

    private typealias Key = JourneyRefreshMerge.ZoneKey

    @Test func aFriendWhoseFetchFailedKeepsTheEarlierData() {
        let previous = ["j1": ["sara": "sara: 3 days", "noura": "noura: 2 days"]]
        let loaded = ["j1": ["noura": "noura: 3 days"]]               // sara's zone couldn't be fetched
        let merged = JourneyRefreshMerge.keepingFailedZones(
            loaded: loaded, failed: [Key(journeyId: "j1", owner: "sara")], previous: previous)
        #expect(merged == ["j1": ["sara": "sara: 3 days", "noura": "noura: 3 days"]])
    }

    @Test func aLaterSuccessfulFetchReplacesTheKeptData() {
        let kept = ["j1": ["sara": "sara: 3 days"]]
        let merged = JourneyRefreshMerge.keepingFailedZones(
            loaded: ["j1": ["sara": "sara: 4 days"]], failed: [], previous: kept)
        #expect(merged == ["j1": ["sara": "sara: 4 days"]])
    }

    @Test func aZoneNoLongerListedIsDropped() {
        // Not fetched because iCloud no longer lists it (the share was removed): not "failed".
        let merged = JourneyRefreshMerge.keepingFailedZones(
            loaded: ["j1": ["noura": "noura"]], failed: [],
            previous: ["j1": ["sara": "sara", "noura": "noura"], "j2": ["sara": "sara"]])
        #expect(merged == ["j1": ["noura": "noura"]])
    }

    @Test func aFailureWithNothingLoadedBeforeAddsNothing() {
        let merged = JourneyRefreshMerge.keepingFailedZones(
            loaded: ["j1": ["noura": "noura"]], failed: [Key(journeyId: "j1", owner: "sara")],
            previous: [String: [String: String]]())
        #expect(merged == ["j1": ["noura": "noura"]])
    }

    @Test func aFailureInAJourneyWithNoOtherFriendsLoadedKeepsIt() {
        let merged = JourneyRefreshMerge.keepingFailedZones(
            loaded: [String: [String: String]](), failed: [Key(journeyId: "j2", owner: "sara")],
            previous: ["j2": ["sara": "sara"]])
        #expect(merged == ["j2": ["sara": "sara"]])
    }

    // MARK: B5 – the app's own message

    // The errors a completion sync can hit, and the Arabic message each maps to.
    private let syncFailures: [(CKError, String)] = [
        (CKError(.networkUnavailable), "ما فيه اتصال بالإنترنت. تأكد من الاتصال وحاول مرة ثانية."),
        (CKError(.serviceUnavailable), "خدمة iCloud مشغولة الحين. حاول بعد شوي."),
        (CKError(.unknownItem), "الدعوة أو الرحلة ما عادت موجودة."),
        (CKError(.permissionFailure), "ما عندك صلاحية لهذي الرحلة.")
    ]

    @Test func completionSyncFailuresUseTheAppsMessagesNotICloudText() throws {
        let english = try #require(Bundle.main.path(forResource: "en", ofType: "lproj").flatMap(Bundle.init(path:)))
        for (error, arabic) in syncFailures {
            let shown = friendsErrorMessage(error)
            #expect(shown != error.localizedDescription)
            let translation = english.localizedString(forKey: arabic, value: nil, table: nil)
            #expect(translation != arabic)              // an English text exists
            #expect(shown == arabic || shown == translation)
        }
    }

    @Test func theServiceUsesTheAppsMessageForCompletionSyncFailures() throws {
        // Source check: the completion sync sets the app's message, not localizedDescription.
        let source = try String(contentsOfFile: #filePath.replacingOccurrences(
            of: "WahjTests/JourneySyncReliabilityTests.swift", with: "Shared/SharedJourneys.swift"), encoding: .utf8)
        #expect(!source.contains("syncError = error.localizedDescription"))
        #expect(source.contains("self.syncError = friendsErrorMessage(error)"))
    }

    // MARK: Catch-up sync of today's completion (same Apple ID on two devices)

    private let today = "2026-12-05"

    private func upload(day: String, done: Bool = true, onJourney: Bool = false,
                        pendingUndo: Bool = false, madeHere: Bool) -> Bool {
        JourneyCatchUp.shouldUpload(day: day, today: today, doneInPersonalLog: done, onJourney: onJourney,
                                    pendingUndo: pendingUndo, madeOnThisDevice: madeHere)
    }

    @Test func todayUndoneOnAnotherDeviceIsNotReuploaded() {
        // This device's personal log still says done (the other device's undo hasn't arrived),
        // the journey no longer has it, and this device didn't make it.
        #expect(!upload(day: today, madeHere: false))
    }

    @Test func thisDevicesOwnFailedUploadTodayIsRetried() {
        #expect(upload(day: today, madeHere: true))
    }

    @Test func aMissingPastDayIsStillUploaded() {
        #expect(upload(day: "2026-12-04", madeHere: false))
    }

    @Test func aDayAlreadyOnTheJourneyIsNotUploadedAgain() {
        #expect(!upload(day: today, onJourney: true, madeHere: true))
        #expect(!upload(day: "2026-12-04", onJourney: true, madeHere: false))
    }

    @Test func aPendingUndoAlwaysWins() {
        #expect(!upload(day: today, pendingUndo: true, madeHere: true))
        #expect(!upload(day: "2026-12-04", pendingUndo: true, madeHere: true))
    }

    @Test func aDayNotDoneIsNeverUploaded() {
        #expect(!upload(day: today, done: false, madeHere: true))
        #expect(!upload(day: "2026-12-04", done: false, madeHere: false))
    }

    // The device-local notes (UserDefaults on this device only).

    private func notes(_ suite: String) -> OwnSharedCompletions {
        OwnSharedCompletions(defaults: UserDefaults(suiteName: suite)!, key: "journeys.ownCompletions.test")
    }

    private func freshSuite() -> String { "wahj.tests.own.\(UUID().uuidString)" }

    @Test func aNoteOfAFailedUploadSurvivesARestart() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        notes(suite).add("j1", today, madeAt: .now)            // tapped done; the upload then failed
        let afterRestart = notes(suite)                         // a new instance reading the same storage
        #expect(afterRestart.contains("j1", today))
        #expect(upload(day: today, madeHere: afterRestart.contains("j1", today)))
    }

    @Test func aSuccessfulUploadClearsTheNote() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        let tapped = Date.now
        notes(suite).add("j1", today, madeAt: tapped)
        notes(suite).uploaded("j1", today, madeAt: tapped)
        #expect(!notes(suite).contains("j1", today))
    }

    @Test func aFailedUploadKeepsTheNote() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        notes(suite).add("j1", today, madeAt: .now)
        // A failed upload never calls uploaded(); nothing else removes the note.
        #expect(notes(suite).contains("j1", today))
    }

    @Test func anEarlierUploadDoesNotClearALaterTapsNote() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        let first = Date(timeIntervalSince1970: 1_000), later = Date(timeIntervalSince1970: 2_000)
        notes(suite).add("j1", today, madeAt: first)            // done
        notes(suite).remove("j1", today)                         // undo
        notes(suite).add("j1", today, madeAt: later)            // done again
        notes(suite).uploaded("j1", today, madeAt: first)       // the first upload finishes
        #expect(notes(suite).contains("j1", today))              // the later tap's note stays
    }

    @Test func undoClearsTheNoteAndCatchUpDoesNotRestoreIt() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        notes(suite).add("j1", today, madeAt: .now)
        notes(suite).remove("j1", today)                         // undone here (a pending undo is added too)
        #expect(!notes(suite).contains("j1", today))
        #expect(!upload(day: today, pendingUndo: true, madeHere: notes(suite).contains("j1", today)))
        #expect(!upload(day: today, pendingUndo: false, madeHere: notes(suite).contains("j1", today)))
    }

    @Test func notesOfEarlierDaysAreDropped() {
        let suite = freshSuite(); defer { UserDefaults().removePersistentDomain(forName: suite) }
        notes(suite).add("j1", "2026-12-04", madeAt: .now)
        notes(suite).add("j1", today, madeAt: .now)
        notes(suite).removeDays(before: today)
        #expect(!notes(suite).contains("j1", "2026-12-04"))
        #expect(notes(suite).contains("j1", today))
    }
}

