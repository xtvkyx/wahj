//
//  PersonalSyncIssue.swift
//  Wahj
//
//  Whether the account's personal iCloud sync (Lamis/Persistence/PersonalStore.swift) has hit
//  a problem worth telling the person about. Deliberately narrow: transient failures (offline,
//  iCloud momentarily busy) already resolve themselves silently and shouldn't alarm anyone; a
//  full iCloud account does not resolve itself without the person acting, so it's the one case
//  surfaced here (Settings → Account, HabitStore.personalSyncIssue).
//

import CloudKit
import Foundation

nonisolated enum PersonalSyncIssue: Equatable {
    case iCloudStorageFull

    // `event.error` from NSPersistentCloudKitContainer.Event (nil: the sync succeeded).
    static func classify(_ error: Error?) -> PersonalSyncIssue? {
        containsQuotaExceeded(error) ? .iCloudStorageFull : nil
    }

    // Several records in one request can fail as .partialFailure with the real reason nested
    // inside (the same shape Lamis/CloudThrottle.swift already unwraps for retry timing).
    private static func containsQuotaExceeded(_ error: Error?) -> Bool {
        guard let cloud = error as? CKError else { return false }
        if cloud.code == .quotaExceeded { return true }
        if cloud.code == .partialFailure {
            return cloud.partialErrorsByItemID?.values.contains(where: containsQuotaExceeded) ?? false
        }
        return false
    }
}
