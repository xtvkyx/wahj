//
//  GuestIdentityIsolationTests.swift
//  WahjTests
//
//  2026-12-24: a guest session must never activate Friends (it previously followed the
//  device's iCloud account regardless of the Wahj-level identity, so a guest on a device
//  still signed into someone's iCloud account could see that account's journeys), and
//  Delete Account must never be reachable without a real Apple/Google account signed in
//  (it used to only check `accountID == nil`, which "local" never is). These are source
//  checks, not behavioral ones, because the guarded code lives inside SwiftUI view bodies
//  (ContentView.openIdentity(), AccountSection's button) that aren't independently callable
//  in a test; the behavioral guard inside AccountDeletion.deleteAccount itself is covered
//  directly in AccountDeletionTests.swift (`guestOrAnyNonAccountOwnerIsRefused`).
//

import Foundation
import Testing
@testable import Wahj

struct GuestIdentityIsolationTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // Friends must be deactivated, not merely left alone, for a non-account owner: the guard
    // must appear before the unconditional `friendsAccountCheck.check()` call that activates
    // Friends for whatever iCloud account the device has, and it must deactivate the journey
    // service rather than just skip starting it (so switching into guest mode from a real
    // account clears whatever was already loaded).
    @Test func guestNeverActivatesFriends() throws {
        let content = try source("Wahj/ContentView.swift")
        #expect(content.contains("guard AppIdentity.isAccountOwner(owner) else"))
        #expect(content.contains("journeyService.activate(account: nil, store: habitStore)"))
        guard let guardRange = content.range(of: "guard AppIdentity.isAccountOwner(owner) else"),
              let checkRange = content.range(of: "await friendsAccountCheck.check()") else {
            Issue.record("expected code not found"); return
        }
        #expect(guardRange.lowerBound < checkRange.lowerBound,
                "the guard must run before Friends is ever activated")
    }

    // The Delete Account button itself must not be reachable for a guest — disabling alone
    // isn't enough, so it must be wrapped so it's never presented at all, and the disabled
    // condition itself must check for a real account owner, not just a non-nil accountID
    // ("local" is non-nil too, which is exactly how this was reachable before).
    @Test func deleteAccountIsNotShownForAGuest() throws {
        let menu = try source("Wahj/AccountMenu.swift")
        guard let deleteRange = menu.range(of: "Text(\"حذف الحساب\")") else {
            Issue.record("Delete Account button not found"); return
        }
        guard let ifRange = menu.range(of: "if isSignedIn {", options: .backwards,
                                       range: menu.startIndex..<deleteRange.lowerBound) else {
            Issue.record("Delete Account must be wrapped in `if isSignedIn`"); return
        }
        #expect(ifRange.lowerBound < deleteRange.lowerBound)
        #expect(menu.contains("AppIdentity.isAccountOwner(store.accountID ?? \"\")"))
    }
}
