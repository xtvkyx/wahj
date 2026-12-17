//
//  FriendsNotificationsTests.swift
//  WahjTests
//
//  Encouragement has its own visible push (shown by iOS even when Wahj is closed), handled
//  together with the silent Friends push; a journey that ends tells the person why; and the
//  Friends page keeps an ended journey on screen instead of switching to another one.
//

import CloudKit
import Foundation
import Testing
@testable import Wahj

@MainActor
struct FriendsNotificationsTests {
    @Test func encouragementHasAVisiblePushLimitedToCheerRecords() throws {
        let subscription = JourneyService.cheersSubscription()
        #expect(subscription.subscriptionID == JourneyService.cheersSubscriptionID)
        #expect(subscription.recordType == JourneyRecords.cheerType)       // not every Friends change
        let info = try #require(subscription.notificationInfo)
        // Visible: a title, text and sound make CloudKit send a high-priority alert.
        #expect(info.titleLocalizationKey == JourneyService.cheerPushTitleKey)
        #expect(info.alertLocalizationKey == JourneyService.cheerPushBodyKey)
        #expect(info.soundName == "default")
        // And it still wakes Wahj (when iOS allows) to show the detailed notification.
        #expect(info.shouldSendContentAvailable)
    }

    @Test func pushTextKeysAreTheCatalogStrings() {
        // The keys CloudKit sends must be the strings Wahj ships, or iOS would show the key itself.
        // In Arabic (the source language) the text is the key; the catalog has the English.
        #expect(JourneyService.cheerPushTitleKey == "وصلك تشجيع")
        #expect(!JourneyService.cheerPushText.title.isEmpty)
        #expect(!JourneyService.cheerPushText.body.isEmpty)
    }

    @Test func bothFriendsPushesRefreshFriends() {
        #expect(CloudThrottle.isFriendsPush(subscriptionID: JourneyService.friendsSubscriptionID))
        #expect(CloudThrottle.isFriendsPush(subscriptionID: JourneyService.cheersSubscriptionID))
        #expect(!CloudThrottle.isFriendsPush(subscriptionID: "com.apple.coredata.cloudkit.private.subscription"))
        #expect(!CloudThrottle.isFriendsPush(subscriptionID: nil))
    }

    @Test func onlyTheEncouragementPushIsRecognisedAsOne() {
        #expect(!JourneyService.isCheersPush([:]))
        #expect(!JourneyService.isCheersPush(["aps": ["alert": "Reminder"]]))
    }

    @Test func journeyEndedTextNamesTheFriendAndHabit() {
        let text = JourneyService.journeyEndedText(habit: "Gym", friends: ["Lolo"])
        #expect(text.contains("Lolo"))
        #expect(text.contains("Gym"))
        let two = JourneyService.journeyEndedText(habit: "Gym", friends: ["Lolo", "Ghaida"])
        #expect(two.contains("Lolo") && two.contains("Ghaida"))
        #expect(!two.contains(" وGhaida"))                                  // no «و» glued to a name
        #expect(!JourneyService.journeyEndedText(habit: "", friends: []).isEmpty)
    }

    // MARK: Friends page

    private func journey(_ id: String) -> JourneyState {
        JourneyState(
            journey: SharedJourney(id: id, habitTitle: id, habitIcon: "drop", habitDays: Array(0...6),
                                   constellationIndex: 0, createdBy: "me", createdAt: nil),
            members: [JourneyMember(id: "me", displayName: "me", role: "owner", streak: 0, active: true, joinedAt: nil)],
            completions: [])
    }

    @Test func anEndedJourneyStaysOnScreen() {
        let gym = journey("Gym"), read = journey("Read")
        // Gym was open and has just ended: it's shown (read-only), not "Read".
        #expect(JourneyMenu.endedWhileOpen(shown: "Gym", active: [read], past: [gym])?.id == "Gym")
    }

    @Test func aJourneyStillActiveIsShownNormally() {
        let gym = journey("Gym")
        #expect(JourneyMenu.endedWhileOpen(shown: "Gym", active: [gym], past: []) == nil)
        #expect(JourneyMenu.endedWhileOpen(shown: nil, active: [gym], past: [gym]) == nil)
        #expect(JourneyMenu.endedWhileOpen(shown: "Gone", active: [], past: []) == nil)
    }
}
