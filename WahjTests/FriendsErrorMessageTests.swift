//
//  FriendsErrorMessageTests.swift
//  WahjTests
//
//  Friends errors are shown as short messages, never CloudKit's technical text; for an
//  all-or-nothing save the real cause is shown, not "atomic failure".
//

import CloudKit
import Foundation
import Testing
@testable import Wahj

@MainActor
struct FriendsErrorMessageTests {
    @Test func noInternetIsExplained() {
        let message = friendsErrorMessage(CKError(.networkUnavailable))
        #expect(message == friendsErrorMessage(CKError(.networkFailure)))
        #expect(!message.contains("CKError"))
    }

    @Test func notSignedInUsesTheExistingMessage() {
        #expect(friendsErrorMessage(CKError(.notAuthenticated)) == JourneyError.notSignedIn.localizedDescription)
    }

    @Test func journeyErrorsKeepTheirOwnText() {
        #expect(friendsErrorMessage(JourneyError.expired) == JourneyError.expired.localizedDescription)
        #expect(friendsErrorMessage(JourneyError.revoked) == JourneyError.revoked.localizedDescription)
    }

    // The case from TestFlight: one record failed, the others only report "atomic failure".
    @Test func atomicFailureShowsTheRealCause() {
        let member = CKRecord.ID(recordName: "member")
        let journey = CKRecord.ID(recordName: "journey")
        let partial = CKError(.partialFailure, userInfo: [CKPartialErrorsByItemIDKey: [
            member: CKError(.batchRequestFailed),
            journey: CKError(.quotaExceeded)
        ]])
        #expect(friendsErrorMessage(partial) == friendsErrorMessage(CKError(.quotaExceeded)))
        #expect(friendsErrorMessage(partial) != friendsErrorMessage(CKError(.batchRequestFailed)))
    }

    @Test func unexpectedErrorsIncludeTheCodeNumber() {
        let message = friendsErrorMessage(CKError(.badContainer))
        #expect(message.contains("\(CKError.Code.badContainer.rawValue)"))
    }
}
