//
//  JourneyActiveLimitTests.swift
//  WahjTests
//
//  Up to four active shared journeys at a time (Lamis/JourneyActiveLimit.swift); a completed
//  one (its star full) never counts toward that limit and is never removed.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct JourneyActiveLimitTests {
    private func completions(_ count: Int, uid: String = "owner") -> [JourneyCompletion] {
        (0..<count).map { JourneyCompletion(uid: uid, day: "2026-12-\(String(format: "%02d", $0 + 1))") }
    }

    // 20 completions × 5 points = 100 (full); fewer than that stays in progress.
    private func journey(id: String, completed: Bool) -> JourneyState {
        let member = JourneyMember(id: "owner", displayName: "owner", role: "owner",
                                   streak: 0, active: true, joinedAt: .now)
        return JourneyState(
            journey: SharedJourney(id: id, habitTitle: "مشي", habitIcon: "figure.walk", habitDays: [0],
                                   constellationIndex: 0, createdBy: "owner"),
            members: [member],
            completions: completions(completed ? 20 : 3)
        )
    }

    @Test func fourActiveJourneysAtATime() {
        #expect(JourneyActiveLimit.maxActive == 4)
        let three = (0..<3).map { journey(id: "j\($0)", completed: false) }
        #expect(!JourneyActiveLimit.isAtLimit(three))
        let four = (0..<4).map { journey(id: "j\($0)", completed: false) }
        #expect(JourneyActiveLimit.isAtLimit(four))
        #expect(JourneyActiveLimit.activeCount(four) == 4)
    }

    // A completed journey (star full) never counts toward the limit, however many there are.
    @Test func completedJourneysNeverCountTowardTheLimit() {
        let fiveCompletedOneActive = (0..<5).map { journey(id: "done\($0)", completed: true) }
            + [journey(id: "active", completed: false)]
        #expect(JourneyActiveLimit.activeCount(fiveCompletedOneActive) == 1)
        #expect(!JourneyActiveLimit.isAtLimit(fiveCompletedOneActive))
    }

    // Completing one of four active journeys frees a slot without removing its star: the journey
    // stays in the list (the caller — JourneyService.states — never deletes it), only its
    // isCompleted flag changes, which is what the limit actually looks at.
    @Test func completingOneFreesASlotWithoutRemovingItsStar() {
        var four = (0..<4).map { journey(id: "j\($0)", completed: false) }
        #expect(JourneyActiveLimit.isAtLimit(four))
        four[0] = journey(id: "j0", completed: true)   // same id, now full
        #expect(four.count == 4, "the completed journey's star is still in the list")
        #expect(four[0].isCompleted)
        #expect(!JourneyActiveLimit.isAtLimit(four), "completing one frees a slot for a new journey")
    }

    @Test func journeyStateCompletionAndPointsRemaining() {
        let active = journey(id: "a", completed: false)
        #expect(!active.isCompleted)
        #expect(active.points == 15)              // 3 completions × 5
        #expect(active.pointsRemaining == 85)

        let complete = journey(id: "b", completed: true)
        #expect(complete.isCompleted)
        #expect(complete.points == 100)
        #expect(complete.pointsRemaining == 0)
    }

    @Test func theLimitErrorUsesTheSameWording() {
        #expect(JourneyError.tooManyActive.localizedDescription == JourneyActiveLimit.limitText)
        #expect(friendsErrorMessage(JourneyError.tooManyActive) == JourneyActiveLimit.limitText)
        #expect(JourneyActiveLimit.limitText.contains("٤"))
    }

    // Multiple active journeys with the same friend, or several different groups, are all allowed
    // — the limit only ever counts how many are still in progress, never who's in them.
    @Test func multipleJourneysWithTheSameFriendAreAllowed() {
        let sameFriendTwice = [
            JourneyState(journey: SharedJourney(id: "walk", habitTitle: "مشي", habitIcon: "figure.walk",
                                                habitDays: [0], constellationIndex: 0, createdBy: "owner"),
                        members: [JourneyMember(id: "owner", displayName: "me", role: "owner", streak: 0,
                                                active: true, joinedAt: .now),
                                 JourneyMember(id: "ghaida", displayName: "غيداء", role: "member", streak: 0,
                                              active: true, joinedAt: .now)],
                        completions: completions(2)),
            JourneyState(journey: SharedJourney(id: "french", habitTitle: "فرنسي", habitIcon: "book",
                                                habitDays: [0], constellationIndex: 1, createdBy: "owner"),
                        members: [JourneyMember(id: "owner", displayName: "me", role: "owner", streak: 0,
                                                active: true, joinedAt: .now),
                                 JourneyMember(id: "ghaida", displayName: "غيداء", role: "member", streak: 0,
                                              active: true, joinedAt: .now)],
                        completions: completions(2))
        ]
        #expect(JourneyActiveLimit.activeCount(sameFriendTwice) == 2)
        #expect(!JourneyActiveLimit.isAtLimit(sameFriendTwice))
    }

    // Source check (مدار الأصدقاء's privacy boundary): the view must never read HabitStore or any
    // personal-habit/My-Sky type — only JourneyService's shared-journey data.
    @Test func friendsOrbitNeverReferencesPersonalHabitData() throws {
        let source = try String(contentsOfFile: #filePath.replacingOccurrences(
            of: "WahjTests/JourneyActiveLimitTests.swift", with: "Mays/FriendsOrbitView.swift"), encoding: .utf8)
        for forbidden in ["HabitStore", "store.habits", "PersonalStore", "selectedStarIndex"] {
            #expect(!source.contains(forbidden), "مدار الأصدقاء must never touch \(forbidden)")
        }
        #expect(source.contains("JourneyService"))
    }
}
