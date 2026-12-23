//
//  GoogleAuthIdentityTests.swift
//  WahjTests
//
//  Apple and Google are separate Wahj identities on purpose (AppIdentity.swift): a Google
//  sign-in never reuses or merges into an Apple-owned account, and vice versa. These tests
//  cover the pure owner-string logic only — not legacyOwner(for:) or signedInOwner(), which
//  need real CloudKit/Apple/Google network round-trips and aren't suited to a fast unit test.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct GoogleAuthIdentityTests {
    // Saves and restores the real UserDefaults.standard keys this suite touches, so running
    // the tests never changes which account is signed in on the machine that runs them.
    private func withRestoredSession(_ body: () -> Void) {
        let defaults = UserDefaults.standard
        let apple = defaults.string(forKey: AppIdentity.appleUserKey)
        let google = defaults.string(forKey: AppIdentity.googleUserKey)
        let withoutAccount = defaults.bool(forKey: AppIdentity.withoutAccountKey)
        defer {
            if let apple { defaults.set(apple, forKey: AppIdentity.appleUserKey) }
            else { defaults.removeObject(forKey: AppIdentity.appleUserKey) }
            if let google { defaults.set(google, forKey: AppIdentity.googleUserKey) }
            else { defaults.removeObject(forKey: AppIdentity.googleUserKey) }
            defaults.set(withoutAccount, forKey: AppIdentity.withoutAccountKey)
        }
        body()
    }

    @Test func googleAndAppleOwnersAreDistinctForTheSameRawID() {
        let id = "abc123"
        #expect(AppIdentity.owner(forGoogleUser: id) == "google-abc123")
        #expect(AppIdentity.owner(forAppleUser: id) != AppIdentity.owner(forGoogleUser: id))
    }

    @Test func isAccountOwnerRecognizesBothProvidersOnly() {
        #expect(AppIdentity.isAccountOwner("apple-xyz"))
        #expect(AppIdentity.isAccountOwner("google-xyz"))
        #expect(!AppIdentity.isAccountOwner(AppIdentity.localOwner))
        #expect(!AppIdentity.isAccountOwner("icloud-xyz"))
        #expect(!AppIdentity.isAccountOwner(""))
    }

    @Test func signingInWithGoogleNeverTouchesTheAppleKey() {
        withRestoredSession {
            UserDefaults.standard.removeObject(forKey: AppIdentity.appleUserKey)
            AppIdentity.signIn(googleUserID: "google-user-1")
            #expect(AppIdentity.isSignedInWithGoogle)
            #expect(!AppIdentity.isSignedInWithApple)
            #expect(UserDefaults.standard.bool(forKey: AppIdentity.withoutAccountKey) == false)
        }
    }

    @Test func signingInWithAppleNeverTouchesTheGoogleKey() {
        withRestoredSession {
            UserDefaults.standard.removeObject(forKey: AppIdentity.googleUserKey)
            AppIdentity.signIn(appleUserID: "apple-user-1")
            #expect(AppIdentity.isSignedInWithApple)
            #expect(!AppIdentity.isSignedInWithGoogle)
        }
    }

    @Test func signOutClearsBothProvidersAndGuestChoice() {
        withRestoredSession {
            AppIdentity.signIn(googleUserID: "google-user-2")
            UserDefaults.standard.set("apple-user-2", forKey: AppIdentity.appleUserKey)
            AppIdentity.signOut()
            #expect(!AppIdentity.isSignedInWithGoogle)
            #expect(!AppIdentity.isSignedInWithApple)
            #expect(UserDefaults.standard.bool(forKey: AppIdentity.withoutAccountKey) == false)
        }
    }
}
