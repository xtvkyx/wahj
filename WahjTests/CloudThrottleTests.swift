//
//  CloudThrottleTests.swift
//  WahjTests
//
//  iCloud rate limits (HTTP 429): the server's "retry after" is respected, full Friends
//  refreshes are spaced out, and only Friends pushes trigger a Friends refresh.
//

import CloudKit
import Foundation
import Testing
@testable import Wahj

@MainActor
struct CloudThrottleTests {
    private let now = Date(timeIntervalSinceReferenceDate: 1_000_000)

    // The error from TestFlight: "Operation throttled by previous server http 429 reply.
    // Retry after 13.8 seconds."
    private var throttled: CKError {
        CKError(.requestRateLimited, userInfo: [CKErrorRetryAfterKey: 13.8])
    }

    @Test func readsTheServersRetryAfter() {
        #expect(CloudThrottle.retryAfter(throttled) == 13.8)
    }

    @Test func readsRetryAfterInsideAPartialFailure() {
        let partial = CKError(.partialFailure, userInfo: [CKPartialErrorsByItemIDKey: [
            CKRecord.ID(recordName: "a"): CKError(.batchRequestFailed),
            CKRecord.ID(recordName: "b"): throttled
        ]])
        #expect(CloudThrottle.retryAfter(partial) == 13.8)
    }

    @Test func otherErrorsAreNotRateLimits() {
        #expect(CloudThrottle.retryAfter(CKError(.unknownItem)) == nil)
        #expect(CloudThrottle.retryAfter(CKError(.networkUnavailable)) == nil)
        var throttle = CloudThrottle()
        let limited = throttle.record(CKError(.unknownItem), at: now)
        #expect(!limited)
        #expect(!throttle.isBlocked(at: now))
    }

    @Test func blocksUntilTheServerAllowsAgain() {
        var throttle = CloudThrottle()
        let limited = throttle.record(throttled, at: now)
        #expect(limited)
        #expect(throttle.isBlocked(at: now.addingTimeInterval(13)))
        #expect(!throttle.isBlocked(at: now.addingTimeInterval(14)))
        #expect(abs(throttle.remainingWait(at: now) - 13.8) < 0.001)
    }

    @Test func aShorterWaitNeverShortensALongerOne() {
        var throttle = CloudThrottle()
        throttle.record(CKError(.requestRateLimited, userInfo: [CKErrorRetryAfterKey: 30.0]), at: now)
        throttle.record(CKError(.requestRateLimited, userInfo: [CKErrorRetryAfterKey: 2.0]), at: now)
        #expect(abs(throttle.remainingWait(at: now) - 30) < 0.001)
    }

    // Automatic refreshes are spaced; the person's own action is not, but both wait for the server.
    @Test func refreshesAreSpacedAndRespectTheWait() {
        var throttle = CloudThrottle()
        throttle.refreshed(at: now)
        let soon = now.addingTimeInterval(2)
        #expect(throttle.nextRefresh(at: soon, userInitiated: false) == now.addingTimeInterval(CloudThrottle.minimumRefreshInterval))
        #expect(throttle.nextRefresh(at: soon, userInitiated: true) == soon)
        throttle.record(throttled, at: soon)
        #expect(throttle.nextRefresh(at: soon, userInitiated: true) == soon.addingTimeInterval(13.8))
    }

    @Test func onlyFriendsPushesRefreshFriends() {
        #expect(CloudThrottle.isFriendsPush(subscriptionID: JourneyService.friendsSubscriptionID))
        #expect(!CloudThrottle.isFriendsPush(subscriptionID: "com.apple.coredata.cloudkit.private.subscription"))
        #expect(!CloudThrottle.isFriendsPush(subscriptionID: nil))
    }

    @Test func messageTellsHowLongToWait() {
        let message = friendsErrorMessage(throttled)
        #expect(message.contains(arabicNumber(14)))
        #expect(!message.contains("429"))
    }
}
