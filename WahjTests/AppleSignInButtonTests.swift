//
//  AppleSignInButtonTests.swift
//  WahjTests
//
//  Apple's system button is used whenever its language (fixed when the app starts) is
//  Wahj's language; right after switching Wahj's language, the custom button shows
//  Apple's title in the new language until the next launch.
//

import Testing
@testable import Wahj

@MainActor
struct AppleSignInButtonTests {
    @Test func systemButtonWhenItsLanguageIsWahjs() {
        #expect(AppleSignInButton.usesSystemButton(systemLanguage: "ar", appLanguage: .arabic))
        #expect(AppleSignInButton.usesSystemButton(systemLanguage: "en", appLanguage: .english))
        #expect(AppleSignInButton.usesSystemButton(systemLanguage: "en-GB", appLanguage: .english))
    }

    @Test func customButtonRightAfterSwitchingLanguage() {
        // Switched Arabic → English: the system button would still be Arabic.
        #expect(!AppleSignInButton.usesSystemButton(systemLanguage: "ar", appLanguage: .english))
        // Switched English → Arabic: the system button would still be English.
        #expect(!AppleSignInButton.usesSystemButton(systemLanguage: "en", appLanguage: .arabic))
        #expect(!AppleSignInButton.usesSystemButton(systemLanguage: nil, appLanguage: .arabic))
    }

    @Test func customTitlesAreApplesTitles() {
        #expect(AppleSignInButton.title(for: .arabic) == "تسجيل الدخول باستخدام Apple")
        #expect(AppleSignInButton.title(for: .english) == "Sign in with Apple")
    }

    @Test func runningProcessUsesTheSystemButtonForItsOwnLanguage() throws {
        let language = try #require(AppleSignInButton.systemButtonLanguage)
        let matching: AppLanguage = language.hasPrefix("ar") ? .arabic : .english
        #expect(AppleSignInButton.usesSystemButton(systemLanguage: language, appLanguage: matching))
    }
}
