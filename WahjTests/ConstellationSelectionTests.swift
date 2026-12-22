//
//  ConstellationSelectionTests.swift
//  WahjTests
//
//  The next constellation is chosen by the person (2026-12-18): every constellation that isn't
//  completed can be chosen, exactly one gets the points, completed ones are never offered again,
//  and nothing opens by itself. Completions recorded before the change (HabitProgress
//  .legacyRoutingEnd) are counted exactly as before: these tests replay realistic histories with a
//  frozen copy of the old rules and compare every constellation's points, not only the total.
//

import Foundation
import Testing
@testable import Wahj

struct ConstellationSelectionTests {
    private let count = HabitProgress.constellationCount
    private let perFull = HabitProgress.pointsPerConstellation / HabitProgress.pointsPerCompletion   // 20

    // MARK: The old rules, frozen (HabitProgress before 2026-12-18)

    private struct OldState {
        var points = Array(repeating: 0, count: HabitProgress.constellationCount)
        var surplus = 0
        func isComplete(_ i: Int) -> Bool { points[i] >= HabitProgress.pointsPerConstellation }
        var completedCount: Int { points.indices.filter(isComplete).count }
        var openIndices: [Int] {
            Array(points.indices.filter { !isComplete($0) }.prefix(completedCount == 0 ? 1 : 2))
        }
    }

    private func oldReplay(_ records: [CompletionRecord]) -> OldState {
        var state = OldState()
        for record in records.sorted(by: { ($0.day, $0.recordedAt) < ($1.day, $1.recordedAt) }) {
            var remaining = HabitProgress.pointsPerCompletion
            while remaining > 0 {
                let index = min(max(record.constellationIndex, 0), count - 1)
                let open = state.openIndices
                guard let target = open.contains(index) ? index : (open.first { $0 > index } ?? open.first) else {
                    state.surplus += remaining
                    break
                }
                let added = min(remaining, HabitProgress.pointsPerConstellation - state.points[target])
                state.points[target] += added
                remaining -= added
            }
        }
        return state
    }

    private func expectSameAsBefore(_ records: [CompletionRecord], _ label: String) {
        let old = oldReplay(records)
        let new = HabitProgress.constellations(from: records, includeDemo: true)
        for i in 0..<count {
            #expect(new.points[i] == old.points[i], "\(label): constellation \(i) moved \(old.points[i]) -> \(new.points[i])")
        }
        #expect(new.surplus == old.surplus, "\(label): surplus changed")
        #expect(new.total == old.points.reduce(0, +))
    }

    // A history the way the old app made it: one completion a day per habit, dated before the change.
    private struct History {
        var records: [CompletionRecord] = []
        var dayNumber = 0
        var clock = Date(timeIntervalSince1970: 1_790_000_000)   // 2026-09, before the change

        mutating func complete(_ times: Int, preferring star: Int) {
            for _ in 0..<times {
                dayNumber += 1
                clock = clock.addingTimeInterval(3600)
                records.append(CompletionRecord(habitID: UUID(), day: String(format: "2026-%05d", dayNumber),
                                                constellationIndex: star, recordedAt: clock))
            }
        }
    }

    // MARK: Existing progress never moves

    @Test func theChangeStartsAfterBuild18() {
        let parts = Calendar(identifier: .gregorian).dateComponents(in: TimeZone(identifier: "UTC")!,
                                                                     from: HabitProgress.legacyRoutingEnd)
        #expect(parts.year == 2026 && parts.month == 12 && parts.day == 19 && parts.hour == 0)
    }

    @Test func severalCompletedConstellations() {
        var h = History()
        h.complete(perFull, preferring: 0)                 // Little Dipper full
        h.complete(perFull, preferring: 2)                 // chose the second of the two open
        h.complete(perFull, preferring: 1)
        h.complete(7, preferring: 3)                       // partly through the next
        expectSameAsBefore(h.records, "several completed")
    }

    @Test func progressBeforeTheNextOneWasChosen() {
        var h = History()
        h.complete(perFull, preferring: 0)
        h.complete(6, preferring: 0)                       // still "chosen": full, the points passed on
        h.complete(10, preferring: 2)
        expectSameAsBefore(h.records, "before choosing")
    }

    @Test func undoingACompletion() {
        var h = History()
        h.complete(perFull, preferring: 0)
        h.complete(5, preferring: 2)
        // Undo the completion that filled the first constellation, and a later one.
        h.records.remove(at: perFull - 1)
        h.records.remove(at: perFull + 1)
        expectSameAsBefore(h.records, "undo")
    }

    @Test func partlyCompletedAndNotChosenYet() {
        var h = History()
        h.complete(13, preferring: 0)                      // partly done
        expectSameAsBefore(h.records, "partial")
        h.complete(perFull, preferring: 0)                 // full, next not chosen, points passed on
        expectSameAsBefore(h.records, "not chosen yet")
    }

    // Many histories like the old app could make: choices only among the open stars of the time
    // (or the habit's own star, or a full one not replaced yet), and random undos.
    @Test func randomRealisticHistoriesCountTheSame() {
        var generator = SystemRandomNumberGenerator()
        for run in 0..<300 {
            var h = History()
            var chosen = 0
            for _ in 0..<Int.random(in: 10...160, using: &generator) {
                let state = oldReplay(h.records)
                if Bool.random(using: &generator), Int.random(in: 0..<6, using: &generator) == 0,
                   let pick = state.openIndices.randomElement(using: &generator) {
                    chosen = pick                                  // picked the next star from the open ones
                }
                let star = Int.random(in: 0..<8, using: &generator) == 0 ? Int.random(in: 0..<3, using: &generator) : chosen
                h.complete(1, preferring: star)
                if Int.random(in: 0..<25, using: &generator) == 0, !h.records.isEmpty {
                    h.records.removeLast()                         // undo today's completion
                }
            }
            expectSameAsBefore(h.records, "random history \(run)")
        }
    }

    // MARK: The new choice

    private func after(_ records: [CompletionRecord], preferring star: Int, times: Int) -> [CompletionRecord] {
        var all = records
        var clock = HabitProgress.legacyRoutingEnd.addingTimeInterval(3600)
        for n in 0..<times {
            clock = clock.addingTimeInterval(3600)
            all.append(CompletionRecord(habitID: UUID(), day: String(format: "2027-%05d", n),
                                        constellationIndex: star, recordedAt: clock))
        }
        return all
    }

    // New users start with Little Dipper only, as in onboarding; the choice comes after the first one.
    @Test func aNewUserStartsWithLittleDipperOnly() {
        let fresh = HabitProgress.constellations(from: [], includeDemo: true)
        #expect(fresh.openIndices == [0])
        #expect(fresh.isSelectable(0))
        #expect((1..<count).allSatisfy { !fresh.isSelectable($0) && !fresh.isUnlocked($0) })
        // Even a completion preferring another star goes to Little Dipper before the first is full.
        let records = after([], preferring: 5, times: 3)
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.points[0] == 15 && state.points[5] == 0)
    }

    @Test func anyNotCompletedConstellationCanBeChosen() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let state = HabitProgress.constellations(from: h.records, includeDemo: true)
        #expect(state.openIndices == Array(1..<count))                 // every other one, not two
        #expect(!state.isSelectable(0))                                // completed: never offered again
        #expect((1..<count).allSatisfy(state.isSelectable))
    }

    @Test func onlyTheChosenOneGetsThePoints() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let before = HabitProgress.constellations(from: h.records, includeDemo: true)
        let records = after(h.records, preferring: 8, times: 7)        // Al-Simak, far from "the next two"
        let now = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(now.points[8] == 35)
        for i in 0..<count where i != 8 { #expect(now.points[i] == before.points[i]) }   // nothing else moved
    }

    @Test func completingOneOpensNothingByItself() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let records = after(h.records, preferring: 5, times: perFull)  // fill the chosen one
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.completedCount == 2)
        #expect(state.points.filter { $0 > 0 && $0 < 100 }.isEmpty)    // no second one started on its own
        #expect(state.openIndices.count == count - 2)
    }

    @Test func pointsAreNeverLostOrDoubled() {
        var h = History()
        h.complete(perFull + 4, preferring: 0)
        let records = after(h.records, preferring: 6, times: 30)
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.total + state.surplus == records.count * HabitProgress.pointsPerCompletion)
        #expect(state.points.allSatisfy { $0 <= HabitProgress.pointsPerConstellation })
    }

    // MARK: Unlock display (2026-12-22 correction): choosing a star unlocks only that star

    // Bug found: Dec 18's "any open one can be chosen" (isSelectable/openIndices, confirmed correct
    // above — it governs POINT ROUTING and what's tappable) was also being used directly to decide
    // what shows UNLOCKED on screen (StarSelectionView, My Sky), so every open constellation glowed
    // at once instead of just the chosen one. isActiveTarget is the fix: a separate, narrower check
    // for display, driven by the live selectedStarIndex. isSelectable/openIndices/points-routing are
    // untouched by this fix, so historical completions and totals can't be affected by it.

    @Test func beforeTheFirstCompletionOnlyLittleDipperIsActive() {
        let state = HabitProgress.constellations(from: [], includeDemo: true)
        #expect(state.isActiveTarget(0, selected: 0))
        // Even a stale/unset selection (e.g. -1, StarSelectionView's default before any choice)
        // doesn't matter yet: Little Dipper is the only one on offer regardless.
        #expect(state.isActiveTarget(0, selected: -1))
        #expect((1..<count).allSatisfy { !state.isActiveTarget($0, selected: $0) })
    }

    // Right after a constellation completes, nothing is the active target yet (not even the one
    // that just finished): every other star stays locked until the person actually chooses one.
    @Test func rightAfterACompletionNothingIsActiveUntilChosen() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let state = HabitProgress.constellations(from: h.records, includeDemo: true)
        // A stale selection still pointing at the just-completed (now full) star.
        #expect((0..<count).allSatisfy { !state.isActiveTarget($0, selected: 0) })
    }

    @Test func onlyTheExplicitlyChosenStarIsActive() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let state = HabitProgress.constellations(from: h.records, includeDemo: true)
        #expect(state.isActiveTarget(3, selected: 3))
        for i in 0..<count where i != 3 { #expect(!state.isActiveTarget(i, selected: 3)) }
    }

    // A completed constellation never shows as the active target again, even if it's (incorrectly)
    // still named by a stale selectedStarIndex.
    @Test func aCompletedConstellationIsNeverTheActiveTarget() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let state = HabitProgress.constellations(from: h.records, includeDemo: true)
        #expect(!state.isActiveTarget(0, selected: 0))
    }

    // MARK: Switching stars (2026-12-22 correction): a choice is a commitment

    // Bug found (device test): after choosing a star and making progress on it, the person could
    // still open Choose Your Star, tap a different one, and start earning points there too — two
    // constellations in progress at once, which the one-active-star-at-a-time design (only
    // isActiveTarget glows, HabitStore.completionConstellation routes new points to the live
    // selectedStarIndex) was never meant to allow. canSwitchChoice is the gate: StarSelectionView
    // now requires it before a tap on a DIFFERENT star is allowed to change selectedStarIndex at
    // all (isSelectable alone no longer suffices). It does not touch point routing, so historical
    // completions and totals are unaffected.

    @Test func switchingIsAllowedBeforeAnyProgressOnTheChosenStar() {
        // Freshly chosen (e.g. right after completing the previous one): 0 points on it so far.
        let state = HabitProgress.constellations(from: [], includeDemo: true)
        #expect(state.canSwitchChoice(selected: 0))
    }

    @Test func switchingIsBlockedOnceTheChosenStarHasProgress() {
        var h = History()
        h.complete(perFull, preferring: 0)          // Little Dipper done, free to choose next
        // after(), not History.complete(): these are dated post-legacyRoutingEnd, so "preferring"
        // actually lands on the chosen star instead of being redirected by the frozen legacy rule
        // (which only ever opens the first one or two indices in order).
        let records = after(h.records, preferring: 4, times: 3)   // chose constellation 4, partway through it
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.points[4] == 15 && !state.isComplete(4))
        #expect(!state.canSwitchChoice(selected: 4))
        // Every other eligible star (not just 4) must be unreachable while 4 is unfinished — the
        // UI gate (StarSelectionView) is `isSelectable(i) && (i == selected || canSwitchChoice)`.
        for i in (1..<count) where i != 4 {
            #expect(state.isSelectable(i))                  // still eligible in principle...
            #expect(!(state.isSelectable(i) && state.canSwitchChoice(selected: 4)))   // ...but blocked
        }
    }

    @Test func switchingIsAllowedAgainOnceTheChosenStarIsComplete() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let records = after(h.records, preferring: 4, times: perFull)   // finished the chosen one too
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.isComplete(4))
        #expect(state.canSwitchChoice(selected: 4))
    }

    // MARK: Preview before confirming (2026-12-22): tapping a star only previews it; only
    // confirming (StarSelectionView.confirmSelection -> confirmedSelection) can change the real
    // choice. These test confirmedSelection directly, the only place the decision is made.

    @Test func previewingADifferentStarWhileOneIsInProgressNeverBecomesTheChoice() {
        var h = History()
        h.complete(perFull, preferring: 0)
        let records = after(h.records, preferring: 4, times: 3)   // chosen star 4, partway through
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        // Previewing star 7 (looking at it) must not change anything on its own...
        #expect(state.confirmedSelection(current: 4, preview: 7) == 4)
        // ...and even an attempt to confirm that preview is refused: switching is blocked.
        for candidate in (0..<count) where candidate != 4 {
            #expect(state.confirmedSelection(current: 4, preview: candidate) == 4)
        }
    }

    @Test func confirmingAPreviewAdoptsItWhenSwitchingIsAllowed() {
        var h = History()
        h.complete(perFull, preferring: 0)          // free to choose next
        let state = HabitProgress.constellations(from: h.records, includeDemo: true)
        #expect(state.confirmedSelection(current: 0, preview: 6) == 6)
    }

    @Test func confirmingWithNoPreviewKeepsTheExistingChoice() {
        // Reopening the screen without tapping any card (e.g. just to look, then "تم"/done):
        // the already-saved choice is kept exactly as it was.
        var h = History()
        h.complete(perFull, preferring: 0)
        let records = after(h.records, preferring: 3, times: 2)
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.confirmedSelection(current: 3, preview: nil) == 3)
    }

    // The choice is the saved selectedStarIndex (the account's settings and synced profile), so it's
    // still the target after a relaunch.
    @MainActor @Test func theChoiceIsKeptAfterARelaunch() {
        let name = "wahj.tests.nextstar.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let defaults = UserDefaults(suiteName: name)!
        defaults.set(7, forKey: "selectedStarIndex")
        let reopened = UserDefaults(suiteName: name)!
        #expect(HabitStore.completionConstellation(selected: reopened.object(forKey: "selectedStarIndex") as? Int,
                                                   habitConstellation: 0) == 7)
    }
}
