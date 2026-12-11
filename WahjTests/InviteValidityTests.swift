//
//  InviteValidityTests.swift
//  WahjTests
//
//  Invite codes: a missing, cancelled or expired invite can't be used to join (checked from the
//  invite record alone, before any journey link or data is read), and the inviter's cancelled or
//  expired public invites are cleaned up.
//

import Foundation
import Testing
@testable import Wahj

struct InviteValidityTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func invite(expiresIn seconds: TimeInterval, revoked: Bool = false) -> InviteSummary {
        InviteSummary(code: "ABCDE12345FGHJK67890", journeyId: "j1", inviterUid: "u1", inviterName: "Lamis",
                      habitTitle: "Reading", habitIcon: "book", habitDays: [0, 1], constellationIndex: 0,
                      expiresAt: now.addingTimeInterval(seconds), revoked: revoked)
    }

    @Test func anActiveInviteCanBeUsed() {
        #expect(InviteValidity.blocked(invite(expiresIn: 3600), now: now) == nil)
    }

    @Test func missingCancelledAndExpiredInvitesAreRefused() {
        #expect(InviteValidity.blocked(nil, now: now) == .invalid)
        #expect(InviteValidity.blocked(invite(expiresIn: 3600, revoked: true), now: now) == .revoked)
        #expect(InviteValidity.blocked(invite(expiresIn: -1), now: now) == .expired)
        // An old build only marked cancelled invites (the record stays): still refused.
        #expect(InviteValidity.blocked(invite(expiresIn: -3600, revoked: true), now: now) == .revoked)
    }

    @Test func onlyCancelledOrExpiredInvitesAreCleanedUp() {
        #expect(!InviteValidity.needsCleanup(invite(expiresIn: 3600), now: now))
        #expect(InviteValidity.needsCleanup(invite(expiresIn: 3600, revoked: true), now: now))
        #expect(InviteValidity.needsCleanup(invite(expiresIn: -1), now: now))
    }

    // Source check: opening a code stops at the validity check before anything else is read,
    // and cancelling deletes the public record instead of only marking it.
    @Test func lookupChecksFirstAndCancellingDeletes() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Shared/SharedJourneys.swift"), encoding: .utf8)
        let lookup = try #require(source.range(of: "func lookup(_ code: String)"))
        let gate = try #require(source.range(of: "InviteValidity.blocked(parsed)", range: lookup.upperBound..<source.endIndex))
        let member = try #require(source.range(of: "isActiveMember(of: invite.journeyId)", range: lookup.upperBound..<source.endIndex))
        #expect(gate.lowerBound < member.lowerBound)
        #expect(!source.contains("shared[\"revoked\"] = true"))
        #expect(source.contains("removeOldPublicInvites(in: mineNow)"))
    }
}
