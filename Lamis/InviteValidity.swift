//
//  InviteValidity.swift
//  Wahj
//
//  Which invite codes can still be used (Shared/SharedJourneys.swift). Opening a code reads only
//  its public invite record; a missing, cancelled or expired invite stops there, before the
//  journey's links or anyone's journey data is read, even if that old record hasn't been
//  cleaned up yet. Cleaning up: cancelling deletes the public record, and the inviter's Friends
//  refresh deletes their own cancelled or expired public records (older ones included).
//
//  Limitation (by design, Phase 3): this is enforced by the app, not a server. A record that was
//  never cleaned up still exists in the public database; only a tampered app or a CloudKit token
//  issued in the CloudKit Dashboard could read it. Share links someone already has keep working.
//

import Foundation

enum InviteValidity {
    // Why an invite can't be used (nil when it can).
    static func blocked(_ invite: InviteSummary?, now: Date = .now) -> InviteLookup? {
        guard let invite else { return .invalid }
        if invite.revoked { return .revoked }
        if invite.expiresAt < now { return .expired }
        return nil
    }

    // The inviter's own invites whose public record should be removed: cancelled or past expiry.
    static func needsCleanup(_ invite: InviteSummary, now: Date = .now) -> Bool {
        invite.revoked || invite.expiresAt < now
    }
}
