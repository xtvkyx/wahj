//
//  AccountDeletion.swift
//  Wahj
//
//  Permanently deletes the Wahj account that is signed in on this device:
//    0. Sign in with Apple: Wahj's authorization is revoked with Apple first
//       (Lamis/AppleTokenRevocation.swift); if that fails or is cancelled, nothing is deleted.
//       Until the revocation function is deployed this step is skipped, and the user is shown
//       how to stop using Sign in with Apple for Wahj in iPhone Settings.
//    1. Friends (CloudKit): the user's own journey zones (progress, invites,
//       encouragement), the public invite and directory records they created, and their
//       access to friends' journeys. Other members' own data is never touched.
//    2. Personal data (SwiftData, synced to the user's private iCloud): habits,
//       completions, taps, streak-saver uses, forgiven days and profile, deleted record
//       by record so the deletions reach iCloud too.
//    3. On this device: the account's settings and its local backups and reminders.
//  Then the Wahj session ends. iCloud itself is never signed out.
//

import Foundation
import UserNotifications

enum AccountDeletionError: LocalizedError {
    case notAnAccount
    case appleSignInCancelled
    case appleSignIn(Error)
    case friends(Error)
    case personalData

    var errorDescription: String? {
        switch self {
        case .notAnAccount:
            return byGender(male: String(localized: "ما فيه حساب تحذفه وأنت تستخدم وهج بدون تسجيل دخول."), female: String(localized: "ما فيه حساب تحذفينه وأنتِ تستخدمين وهج بدون تسجيل دخول."))
        case .appleSignInCancelled:
            return String(localized: "ألغيت تأكيد Apple، وما انحذف شي.")
        case .appleSignIn:
            return byGender(male: String(localized: "ما قدرنا نوقف تسجيل الدخول بـ Apple لوهج، فما انحذف شي. تأكد من الاتصال وحاول مرة ثانية."), female: String(localized: "ما قدرنا نوقف تسجيل الدخول بـ Apple لوهج، فما انحذف شي. تأكدي من الاتصال وحاولي مرة ثانية."))
        case .friends:
            return byGender(male: String(localized: "ما قدرنا نحذف بيانات الأصدقاء من iCloud. تأكد من الاتصال وحاول مرة ثانية. ما انحذف شي من بياناتك الشخصية."), female: String(localized: "ما قدرنا نحذف بيانات الأصدقاء من iCloud. تأكدي من الاتصال وحاولي مرة ثانية. ما انحذف شي من بياناتك الشخصية."))
        case .personalData:
            return String(localized: "انحذفت بيانات الأصدقاء، لكن ما قدرنا نحذف عاداتك. حاول مرة ثانية.")
        }
    }
}

@MainActor
enum AccountDeletion {
    static let justDeletedKey = "accountJustDeleted"

    static func deleteAccount(owner: String, journeys: JourneyService) async throws {
        try await deleteAccount(owner: owner,
                                revokeAppleSignIn: {
                                    // Only once the revocation function is deployed, and only for
                                    // Sign in with Apple accounts (Lamis/AppleTokenRevocation.swift).
                                    if let endpoint = AppleTokenRevocation.endpoint,
                                       AppleTokenRevocation.applies(to: owner, endpoint: endpoint) {
                                        try await AppleTokenRevocation.revoke(endpoint: endpoint)
                                    }
                                },
                                deleteFriendsData: { try await journeys.deleteMyFriendsData() },
                                personalStore: { PersonalStore(owner: owner) },
                                settings: .standard,
                                signOut: AppIdentity.signOut)
    }

    // The steps, in this order (tests pass their own revocation, friends deletion, store and settings).
    static func deleteAccount(owner: String,
                              revokeAppleSignIn: () async throws -> Void = {},
                              deleteFriendsData: () async throws -> Void,
                              personalStore: () -> PersonalStore?,
                              settings: UserDefaults,
                              signOut: () -> Void) async throws {
        // Only a real Apple or Google account can be deleted. "local" (guest) and any legacy
        // pre-account owner have no account to delete, and `deleteFriendsData` below acts on
        // whatever Friends/CloudKit data is currently active for the device's iCloud account —
        // not on "owner" — so without this guard, a guest could trigger deletion of another
        // identity's Friends data by reaching this function at all (2026-12-24 fix; the UI-level
        // guard in AccountMenu.swift is necessary but not sufficient on its own).
        guard AppIdentity.isAccountOwner(owner) else { throw AccountDeletionError.notAnAccount }

        // 0. Sign in with Apple is revoked first: if that fails or is cancelled, nothing is deleted.
        do {
            try await revokeAppleSignIn()
        } catch AppleTokenRevocation.Failure.cancelled {
            throw AccountDeletionError.appleSignInCancelled
        } catch {
            throw AccountDeletionError.appleSignIn(error)
        }

        // 1. Friends next: if this fails, no data has been deleted yet.
        do {
            try await deleteFriendsData()
        } catch {
            throw AccountDeletionError.friends(error)
        }

        // 2. Personal data (and its iCloud copy). Not reported as deleted unless it all is.
        guard let store = personalStore(), store.deleteAllData() else {
            throw AccountDeletionError.personalData
        }

        // 3. This device: settings, backups and reminders of the account.
        settings.removePersistentDomain(forName: "wahj.account.\(owner)")
        if let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            try? FileManager.default.removeItem(at: support.appendingPathComponent("WahjBackups/\(owner)"))
        }
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // 4. End the Wahj session (the welcome screen shows; iCloud stays signed in) and let
        //    the welcome screen confirm the deletion once.
        settings.set(true, forKey: justDeletedKey)
        signOut()
    }
}
