//
//  CloudThrottle.swift
//  Wahj
//
//  Respecting iCloud's rate limits for Friends. When the CloudKit server answers HTTP 429
//  (or "busy"), CloudKit tells the app how long to wait (CKErrorRetryAfterKey) and, until
//  then, refuses further requests itself ("Operation throttled by previous server http 429
//  reply. Retry after N seconds"). This keeps that time, so the app waits instead of sending
//  more requests that only make the throttling last longer, and spaces out full refreshes.
//

import CloudKit
import Foundation

nonisolated struct CloudThrottle {
    // A full Friends refresh at most this often, unless the person just did something.
    static let minimumRefreshInterval: TimeInterval = 10
    // A person's action (opening or sending an invite) waits at most this long to retry once.
    static let maximumActionWait: TimeInterval = 20

    private(set) var blockedUntil: Date?
    private(set) var lastRefresh: Date?

    // How long CloudKit asks to wait before trying again (also inside a partial failure).
    static func retryAfter(_ error: Error) -> TimeInterval? {
        guard let cloud = error as? CKError else { return nil }
        if let seconds = cloud.retryAfterSeconds, seconds > 0 { return seconds }
        if cloud.code == .partialFailure {
            return cloud.partialErrorsByItemID?.values.compactMap(retryAfter).max()
        }
        switch cloud.code {
        case .requestRateLimited, .serviceUnavailable, .zoneBusy:
            return 5   // busy without a stated time: a short pause
        default:
            return nil
        }
    }

    func isBlocked(at now: Date = .now) -> Bool {
        guard let blockedUntil else { return false }
        return now < blockedUntil
    }

    // Seconds left before requests may be sent again (0 when not blocked).
    func remainingWait(at now: Date = .now) -> TimeInterval {
        guard let blockedUntil else { return 0 }
        return max(0, blockedUntil.timeIntervalSince(now))
    }

    // Remembers the wait from a failed request. Returns whether it was a rate limit.
    @discardableResult
    mutating func record(_ error: Error, at now: Date = .now) -> Bool {
        guard let wait = Self.retryAfter(error) else { return false }
        let until = now.addingTimeInterval(wait)
        if blockedUntil.map({ until > $0 }) ?? true { blockedUntil = until }
        return true
    }

    mutating func refreshed(at now: Date = .now) {
        lastRefresh = now
    }

    // When the next full refresh may start: now, after the server's wait, or after the
    // minimum spacing (skipped for the person's own actions, which still respect the wait).
    func nextRefresh(at now: Date = .now, userInitiated: Bool) -> Date {
        var next = now
        if let blockedUntil, blockedUntil > next { next = blockedUntil }
        if !userInitiated, let lastRefresh {
            let spaced = lastRefresh.addingTimeInterval(Self.minimumRefreshInterval)
            if spaced > next { next = spaced }
        }
        return next
    }

    // Only pushes from the Friends subscription need a Friends refresh; SwiftData's own
    // pushes (personal sync) are handled by SwiftData.
    static func isFriendsPush(subscriptionID: String?) -> Bool {
        subscriptionID == JourneyService.friendsSubscriptionID || subscriptionID == JourneyService.cheersSubscriptionID
    }
}
