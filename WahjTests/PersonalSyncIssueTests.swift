//
//  PersonalSyncIssueTests.swift
//  WahjTests
//
//  PersonalSyncIssue.classify only ever flags one thing (full iCloud storage, the one failure
//  that doesn't resolve itself): everything else must stay nil, including when the real cause
//  is nested inside a CloudKit .partialFailure (the same shape Lamis/CloudThrottle.swift and
//  Lamis/FriendsErrorMessage.swift already unwrap).
//

import CloudKit
import Testing
@testable import Wahj

struct PersonalSyncIssueTests {
    private func ckError(_ code: CKError.Code) -> CKError {
        CKError(code, userInfo: [:])
    }

    @Test func noErrorMeansNoIssue() {
        #expect(PersonalSyncIssue.classify(nil) == nil)
    }

    @Test func aNonCloudKitErrorIsIgnored() {
        struct SomeOtherError: Error {}
        #expect(PersonalSyncIssue.classify(SomeOtherError()) == nil)
    }

    @Test func transientCloudKitFailuresAreNotFlagged() {
        for code: CKError.Code in [.networkFailure, .networkUnavailable, .serviceUnavailable,
                                    .requestRateLimited, .zoneBusy, .zoneNotFound] {
            #expect(PersonalSyncIssue.classify(ckError(code)) == nil, "\(code) must not be flagged")
        }
    }

    @Test func quotaExceededIsFlaggedAsStorageFull() {
        #expect(PersonalSyncIssue.classify(ckError(.quotaExceeded)) == .iCloudStorageFull)
    }

    @Test func quotaExceededNestedInsideAPartialFailureIsStillFound() {
        let partial = CKError(.partialFailure, userInfo: [
            CKPartialErrorsByItemIDKey: [
                CKRecord.ID(recordName: "a"): ckError(.networkFailure),
                CKRecord.ID(recordName: "b"): ckError(.quotaExceeded)
            ]
        ])
        #expect(PersonalSyncIssue.classify(partial) == .iCloudStorageFull)
    }

    @Test func aPartialFailureWithoutQuotaExceededInsideIsNotFlagged() {
        let partial = CKError(.partialFailure, userInfo: [
            CKPartialErrorsByItemIDKey: [
                CKRecord.ID(recordName: "a"): ckError(.networkFailure),
                CKRecord.ID(recordName: "b"): ckError(.zoneBusy)
            ]
        ])
        #expect(PersonalSyncIssue.classify(partial) == nil)
    }
}
