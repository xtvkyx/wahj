//
//  JourneyCapacityTests.swift
//  WahjTests
//
//  A journey holds at most three people, its owner included (Lamis/JourneyCapacity.swift).
//  People who left don't take a place; nobody already in a journey is removed.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct JourneyCapacityTests {
    private func member(_ id: String, active: Bool = true) -> JourneyMember {
        JourneyMember(id: id, displayName: id, role: id == "owner" ? "owner" : "member",
                      streak: 0, active: active, joinedAt: .now)
    }

    private func state(_ members: [JourneyMember]) -> JourneyState {
        JourneyState(journey: SharedJourney(id: "j", habitTitle: "مشي", habitIcon: "figure.walk", habitDays: [0],
                                            constellationIndex: 0, createdBy: "owner"),
                     members: members, completions: [])
    }

    @Test func threePeopleIncludingTheOwner() {
        #expect(JourneyCapacity.maxMembers == 3)
        #expect(!JourneyCapacity.isFull(activeMembers: 2))
        #expect(JourneyCapacity.isFull(activeMembers: 3))
    }

    @Test func theOwnerCanInviteTwoFriends() {
        #expect(!JourneyCapacity.isFull(state([member("owner")])))
        #expect(!JourneyCapacity.isFull(state([member("owner"), member("a")])))
        #expect(JourneyCapacity.isFull(state([member("owner"), member("a"), member("b")])))
    }

    // Someone who left frees their place, so a new friend can join.
    @Test func peopleWhoLeftDontTakeAPlace() {
        #expect(!JourneyCapacity.isFull(state([member("owner"), member("a"), member("b", active: false)])))
        #expect(JourneyCapacity.isFull(state([member("owner"), member("a", active: false), member("b"), member("c")])))
    }

    // A journey that already had more people before the rule still reads as full (no new joins),
    // and isFull never removes anyone.
    @Test func anOlderLargerJourneyIsFull() {
        let older = state([member("owner"), member("a"), member("b"), member("c")])
        #expect(JourneyCapacity.isFull(older))
        #expect(older.members.count == 4)
    }

    // Fewer links from other people than the limit can't be full: no journey data is read then.
    @Test func membersAreOnlyReadWhenTheJourneyCouldBeFull() {
        #expect(!JourneyCapacity.needsMemberCheck(otherLinks: 0))
        #expect(!JourneyCapacity.needsMemberCheck(otherLinks: 2))
        #expect(JourneyCapacity.needsMemberCheck(otherLinks: 3))
    }

    @Test func theFullErrorUsesTheSameWording() {
        #expect(JourneyError.full.localizedDescription == JourneyCapacity.fullText)
        #expect(friendsErrorMessage(JourneyError.full) == JourneyCapacity.fullText)
        #expect(!JourneyCapacity.fullText.contains("«") && !JourneyCapacity.fullText.contains("»"))
    }
}
