//
//  SharedStarScoreTests.swift
//  WahjTests
//
//  Build 8: deductions are off, and the score is Build 6's (+5 per completion, capped at 100).
//  The deduction rules (kept for later) are tested with deductions switched on: +5 per
//  completion, −5 per missed due day, never below 0, final at 100, on Riyadh days.
//

import Foundation
import Testing
@testable import Wahj

// The deduction rules, kept for a later release (Build 8 has deductions off).
private extension SharedStarScore {
    static func deducting(habitDays: [Int], members: [JourneyMember], completions: [JourneyCompletion],
                          now: Date) -> Int {
        points(habitDays: habitDays, members: members, completions: completions, now: now, deductions: true)
    }
}

struct SharedStarScoreTests {
    // A time on a Riyadh day ("2027-08-01" is a Sunday, after deductionsStart).
    private func at(_ key: String, hour: Int, minute: Int = 0, second: Double = 17.25) -> Date {
        let noon = SharedStarScore.date(fromKey: key)!
        return noon.addingTimeInterval(Double((hour - 12) * 3600 + minute * 60) + second)
    }

    private func member(_ id: String, joined: String, active: Bool = true, left: String? = nil) -> JourneyMember {
        JourneyMember(id: id, displayName: id, role: "member", streak: 0, active: active,
                      joinedAt: at(joined, hour: 9), leftAt: left.map { at($0, hour: 15) })
    }

    private func done(_ uid: String, _ key: String, hour: Int = 20) -> JourneyCompletion {
        JourneyCompletion(uid: uid, day: key, recordedAt: at(key, hour: hour))
    }

    private let everyDay = Array(0...6)

    @Test func completionsAddFiveEach() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01")]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members,
                                           completions: [done("a", "2027-08-02"), done("b", "2027-08-02")],
                                           now: at("2027-08-02", hour: 22))
        #expect(score == 10)                                   // today isn't over: no misses yet
    }

    @Test func eachMissedDueDayTakesFive() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01")]
        let completions = [done("a", "2027-08-02"), done("b", "2027-08-02"), done("a", "2027-08-03")]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions,
                                           now: at("2027-08-04", hour: 10))
        #expect(score == 10)                                   // 15 − 5 for b on the 3rd
    }

    @Test func joinDayAndNonDueDaysAreNeverMissed() {
        // Due only on Mondays (index 2); joined Sunday the 1st. Nothing done.
        let members = [member("a", joined: "2027-08-01")]
        let score = SharedStarScore.deducting(habitDays: [2], members: members,
                                           completions: [done("a", "2027-08-09")],
                                           now: at("2027-08-10", hour: 10))
        #expect(score == 5)                                     // missed Monday the 2nd (stays 0), done Monday the 9th
        let later = SharedStarScore.deducting(habitDays: [2], members: members,
                                           completions: [done("a", "2027-08-01"), done("a", "2027-08-03")],
                                           now: at("2027-08-04", hour: 10))
        #expect(later == 5)                                     // 1st +5, Monday the 2nd −5, 3rd +5
    }

    @Test func neverBelowZeroThenCountsUpAgain() {
        let members = [member("a", joined: "2027-08-01")]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members,
                                           completions: [done("a", "2027-08-06")],
                                           now: at("2027-08-06", hour: 23))
        #expect(score == 5)                                     // four misses from 0 stay 0, then +5
    }

    @Test func fullStarNeverChangesAgain() {
        let members = [member("a", joined: "2027-07-01"), member("b", joined: "2027-07-01")]
        var completions: [JourneyCompletion] = []
        for day in 2...11 {
            let key = String(format: "2027-07-%02d", day)
            completions += [done("a", key), done("b", key)]
        }
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions,
                                           now: at("2027-08-30", hour: 10))
        #expect(score == 100)                                   // weeks of misses after 100 change nothing
    }

    @Test func completionsCountOnTheirRiyadhDate() {
        // Done at 23:30 in London on the 2nd = 02:30 on the 3rd in Riyadh.
        let london = JourneyCompletion(uid: "a", day: "2027-08-02", recordedAt: at("2027-08-03", hour: 2, minute: 30))
        #expect(SharedStarScore.day(of: london) == "2027-08-03")
        let members = [member("a", joined: "2027-08-01")]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: [london],
                                           now: at("2027-08-04", hour: 10))
        #expect(score == 5)                                     // the 2nd is missed (stays 0); +5 on the 3rd
    }

    @Test func olderCatchUpRecordsUseTheirRecordedDay() {
        // A catch-up record from before: local midnight in Dubai (= 23:00 the day before in Riyadh).
        let dubaiMidnight = at("2027-08-01", hour: 23, minute: 0, second: 0)
        #expect(SharedStarScore.isLocalMidnightPlaceholder(dubaiMidnight))
        let old = JourneyCompletion(uid: "a", day: "2027-08-02", recordedAt: dubaiMidnight)
        #expect(SharedStarScore.day(of: old) == "2027-08-02")
        let noTime = JourneyCompletion(uid: "a", day: "2027-08-02")
        #expect(SharedStarScore.day(of: noTime) == "2027-08-02")
    }

    @Test func noDeductionsBeforeTheStartDate() {
        // Joined long before the rule shipped; only completions count until deductionsStart.
        let members = [member("a", joined: "2026-10-01"), member("b", joined: "2026-10-01")]
        let completions = [done("a", "2026-10-05"), done("b", "2026-10-05"), done("a", "2026-12-03")]
        let before = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions,
                                            now: at("2026-12-04", hour: 10))
        #expect(before == 15)                                   // as before the update: 3 × 5, nothing taken
        let after = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions,
                                           now: at("2026-12-05", hour: 10))
        #expect(after == 5)                                     // the 4th (start day) missed by both: −10
    }

    @Test func departedMemberCountsUntilTheDayTheyLeft() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01", active: false, left: "2027-08-04")]
        let completions = [done("a", "2027-08-02"), done("a", "2027-08-03"), done("a", "2027-08-04"),
                           done("a", "2027-08-05"), done("b", "2027-08-02")]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions,
                                           now: at("2027-08-06", hour: 10))
        // +25 for completions (b's stays), −5 for b missing the 3rd; nothing for b from the 4th.
        #expect(score == 20)
    }

    @Test func departedMembersWithoutALeaveDateAreNotCountedAsMissing() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01", active: false)]
        let score = SharedStarScore.deducting(habitDays: everyDay, members: members,
                                           completions: [done("a", "2027-08-02"), done("a", "2027-08-03")],
                                           now: at("2027-08-04", hour: 10))
        #expect(score == 10)
    }

    @Test func sameScoreWhateverTheOrderOrHowOften() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01")]
        let completions = [done("a", "2027-08-02"), done("b", "2027-08-03", hour: 1), done("a", "2027-08-03")]
        let now = at("2027-08-05", hour: 1)
        let first = SharedStarScore.deducting(habitDays: everyDay, members: members, completions: completions, now: now)
        // Shuffled order and repeated runs (as after a relaunch or another sync) give the same score.
        for _ in 0..<5 {
            #expect(SharedStarScore.deducting(habitDays: everyDay, members: members.shuffled(),
                                           completions: completions.shuffled(), now: now) == first)
        }
        #expect(first == 0)                                     // 2nd: +5 −5 (b). 3rd: +10. 4th: −10 (both missed)
    }

    // MARK: Build 8 (deductions off)

    // What Build 6 shows for the same shared records (Shared/SharedJourneys.swift at 24e9850).
    private func build6Points(_ completions: [JourneyCompletion]) -> Int {
        min(completions.count * HabitProgress.pointsPerCompletion, HabitProgress.pointsPerConstellation)
    }

    @Test func build8HasDeductionsOff() {
        #expect(SharedStarScore.deductionsEnabled == false)
    }

    @Test func build8NeverDeducts() {
        // Weeks of missed days for two members: completions only.
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01")]
        let completions = [done("a", "2027-08-02"), done("b", "2027-08-09")]
        let score = SharedStarScore.points(habitDays: everyDay, members: members, completions: completions,
                                           now: at("2027-08-30", hour: 10))
        #expect(score == 10)
        let none = SharedStarScore.points(habitDays: everyDay, members: members, completions: [],
                                          now: at("2027-08-30", hour: 10))
        #expect(none == 0)
    }

    @Test func build8MatchesBuild6FromTheSameRecords() {
        let members = [member("a", joined: "2026-10-01"),
                       member("b", joined: "2026-10-01", active: false, left: "2026-11-10"),   // left
                       member("c", joined: "2026-11-01", active: false)]                       // left, no date
        var completions = [done("a", "2026-10-02"), done("b", "2026-10-02"), done("c", "2026-11-03"),
                           // A catch-up record from Build 6: local midnight, not the real time.
                           JourneyCompletion(uid: "a", day: "2026-10-05",
                                             recordedAt: at("2026-10-04", hour: 23, minute: 0, second: 0)),
                           // Old records without a time at all.
                           JourneyCompletion(uid: "b", day: "2026-10-06")]
        let now = at("2026-12-20", hour: 10)
        let score = SharedStarScore.points(habitDays: [0, 2, 4], members: members, completions: completions, now: now)
        #expect(score == build6Points(completions))
        #expect(score == 25)

        // Past 100 it stays at 100, on both builds.
        for day in 1...25 { completions.append(done("a", String(format: "2026-11-%02d", day))) }
        let full = SharedStarScore.points(habitDays: [0, 2, 4], members: members, completions: completions, now: now)
        #expect(full == build6Points(completions))
        #expect(full == 100)
    }

    @Test func build8ScoreIgnoresOrderAndTime() {
        let members = [member("a", joined: "2027-08-01"), member("b", joined: "2027-08-01")]
        let completions = [done("a", "2027-08-02"), done("b", "2027-08-03", hour: 1), done("a", "2027-08-03")]
        for now in [at("2027-08-03", hour: 2), at("2027-09-30", hour: 23)] {
            #expect(SharedStarScore.points(habitDays: [2], members: members.shuffled(),
                                           completions: completions.shuffled(), now: now) == 15)
        }
    }
}
