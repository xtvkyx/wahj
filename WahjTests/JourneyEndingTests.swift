//
//  JourneyEndingTests.swift
//  WahjTests
//
//  A shared journey ends when a friend had joined and no friend is still in it (decided by
//  Lamis, 2026-12-16). Never from an empty list: a journey nobody joined is still waiting.
//

import Foundation
import Testing
@testable import Wahj

struct JourneyEndingTests {
    private func member(_ id: String, active: Bool) -> JourneyMember {
        JourneyMember(id: id, displayName: id, role: "member", streak: 0, active: active, joinedAt: .now)
    }

    @Test func endsWhenEveryFriendLeft() {
        #expect(JourneyService.hasEnded(friends: [member("a", active: false)]))
        #expect(JourneyService.hasEnded(friends: [member("a", active: false), member("b", active: false)]))
    }

    @Test func continuesWhileAFriendIsStillIn() {
        #expect(!JourneyService.hasEnded(friends: [member("a", active: true)]))
        #expect(!JourneyService.hasEnded(friends: [member("a", active: false), member("b", active: true)]))
    }

    @Test func aJourneyNobodyJoinedIsStillWaiting() {
        #expect(!JourneyService.hasEnded(friends: []))
    }
}
