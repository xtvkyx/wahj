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
        // Visible: a title, text and sound make CloudKit send a high-priority alert. The text is
        // finished in Wahj's language, not keys iOS would translate in the iPhone's language.
        #expect(info.title == JourneyService.cheerPushText.title)
        #expect(info.alertBody == JourneyService.cheerPushText.body)
        #expect(info.titleLocalizationKey == nil && info.alertLocalizationKey == nil)
        #expect(info.soundName == "default")
        // And it still wakes Wahj (when iOS allows) to show the detailed notification.
        #expect(info.shouldSendContentAvailable)
    }

    @Test func pushTextKeysAreTheCatalogStrings() {
        // The push text comes from these catalog strings, in Wahj's language.
        // In Arabic (the source language) the text is the key; the catalog has the English.
        #expect(JourneyService.cheerPushTitleKey == "وصلك تشجيع")
        #expect(!JourneyService.cheerPushText.title.isEmpty)
        #expect(!JourneyService.cheerPushText.body.isEmpty)
    }

    // MARK: One encouragement, one banner (Lamis/CheerAlert.swift)

    @Test func theDetailedOneIsQuietWhenTheGeneralOneWasSeen() {
        let now = Date()
        // Woken in the background: iOS already showed the general push.
        #expect(CheerAlert.isQuiet(appActive: false, generalShown: false, openedFromPushAt: nil, sentAt: now, now: now))
        // The general push is still in Notification Center.
        #expect(CheerAlert.isQuiet(appActive: true, generalShown: true, openedFromPushAt: nil, sentAt: now, now: now))
        // Wahj was just opened by tapping the general push.
        #expect(CheerAlert.isQuiet(appActive: true, generalShown: false,
                                   openedFromPushAt: now.addingTimeInterval(-30), sentAt: now, now: now))
        // Sent hours ago: its general push came then.
        #expect(CheerAlert.isQuiet(appActive: true, generalShown: false, openedFromPushAt: nil,
                                   sentAt: now.addingTimeInterval(-3 * 3600), now: now))
    }

    @Test func theDetailedOneAlertsWhenNothingWasShown() {
        let now = Date()
        // Wahj open (the general push was hidden in front) and just sent: one banner and sound.
        #expect(!CheerAlert.isQuiet(appActive: true, generalShown: false, openedFromPushAt: nil,
                                    sentAt: now.addingTimeInterval(-10), now: now))
        // An old tap on a general push doesn't silence a new encouragement.
        #expect(!CheerAlert.isQuiet(appActive: true, generalShown: false,
                                    openedFromPushAt: now.addingTimeInterval(-3600), sentAt: now, now: now))
    }

    @Test func generalPushesGoUnlessTheEncouragementMayBeMissing() {
        // Replaced by the detailed one.
        #expect(CheerAlert.removesGeneral(postedDetailed: true, friendZoneFailed: false))
        #expect(CheerAlert.removesGeneral(postedDetailed: true, friendZoneFailed: true))
        // Nothing for this person (a journey of three: one friend encouraged the other).
        #expect(CheerAlert.removesGeneral(postedDetailed: false, friendZoneFailed: false))
        // A friend's records didn't load: the encouragement may be there, so the general one stays.
        #expect(!CheerAlert.removesGeneral(postedDetailed: false, friendZoneFailed: true))
    }

    @Test func switchingTheLanguageSavesTheEncouragementPushAgain() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        let first = saves.pending(for: "me", language: "ar", now: now)
        saves.record(saved: Set(first), attempted: first, now: now)
        #expect(saves.pending(for: "me", language: "ar", now: now).isEmpty)
        // Only the encouragement push carries text; the silent one isn't sent again.
        #expect(saves.pending(for: "me", language: "en", now: now) == [JourneyService.cheersSubscriptionID])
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

    // MARK: Saving the subscriptions (each result checked, failed ones retried)

    @Test func theSilentFriendsPushIsUnchanged() throws {
        let subscription = JourneyService.friendsSubscription()
        #expect(subscription.subscriptionID == JourneyService.friendsSubscriptionID)
        #expect(subscription.recordType == nil)                              // every Friends change
        let info = try #require(subscription.notificationInfo)
        #expect(info.shouldSendContentAvailable)
        #expect(info.alertLocalizationKey == nil && info.titleLocalizationKey == nil && info.soundName == nil)
        #expect(JourneyService.subscription(id: JourneyService.cheersSubscriptionID).recordType == JourneyRecords.cheerType)
    }

    @Test func bothSubscriptionsAreSavedFirstThenNotAgain() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        let first = saves.pending(for: "me", now: now)
        #expect(first == FriendsSubscriptionSaves.all)
        saves.record(saved: Set(first), attempted: first, now: now)
        #expect(saves.retryAfter == nil)
        #expect(saves.pending(for: "me", now: now.addingTimeInterval(3600)).isEmpty)   // never re-sent
    }

    @Test func aRejectedEncouragementSubscriptionIsRetriedAloneLater() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        let first = saves.pending(for: "me", now: now)
        // iCloud saved the silent one and rejected the encouragement one.
        saves.record(saved: [JourneyService.friendsSubscriptionID], attempted: first, now: now)
        #expect(saves.saved == [JourneyService.friendsSubscriptionID])
        #expect(saves.pending(for: "me", now: now.addingTimeInterval(30)).isEmpty)      // waits first
        #expect(saves.pending(for: "me", now: now.addingTimeInterval(61)) == [JourneyService.cheersSubscriptionID])
    }

    @Test func retriesWaitLongerEachTimeUpToHalfAnHour() {
        var saves = FriendsSubscriptionSaves()
        var now = Date()
        var waits: [TimeInterval] = []
        for _ in 0..<8 {
            let pending = saves.pending(for: "me", now: now)
            #expect(!pending.isEmpty)
            saves.record(saved: [], attempted: pending, now: now)
            let wait = saves.retryAfter!.timeIntervalSince(now)
            waits.append(wait)
            now = saves.retryAfter!.addingTimeInterval(1)
        }
        #expect(waits == [60, 120, 240, 480, 960, 1800, 1800, 1800])
    }

    @Test func iCloudsOwnWaitIsRespected() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        let pending = saves.pending(for: "me", now: now)
        saves.record(saved: [], attempted: pending, now: now, serverWait: 300)     // HTTP 429: 5 minutes
        #expect(saves.retryAfter == now.addingTimeInterval(300))
    }

    @Test func aSuccessfulRetryClearsTheWait() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        saves.record(saved: [JourneyService.friendsSubscriptionID], attempted: saves.pending(for: "me", now: now), now: now)
        let later = now.addingTimeInterval(120)
        let retry = saves.pending(for: "me", now: later)
        saves.record(saved: Set(retry), attempted: retry, now: later)
        #expect(saves.failures == 0 && saves.retryAfter == nil)
        #expect(saves.pending(for: "me", now: later.addingTimeInterval(3600)).isEmpty)
    }

    @Test func anotherICloudAccountStartsOver() {
        var saves = FriendsSubscriptionSaves()
        let now = Date()
        let first = saves.pending(for: "me", now: now)
        saves.record(saved: Set(first), attempted: first, now: now)
        #expect(saves.pending(for: "someone-else", now: now) == FriendsSubscriptionSaves.all)
    }

    // MARK: Journey-ending notification wording

    private func endedJourney(_ id: String, habit: String, friends: [String]) -> JourneyState {
        JourneyState(
            journey: SharedJourney(id: id, habitTitle: habit, habitIcon: "drop", habitDays: Array(0...6),
                                   constellationIndex: 0, createdBy: "me", createdAt: nil),
            members: [JourneyMember(id: "me", displayName: "Lamis", role: "owner", streak: 0, active: false, joinedAt: nil)]
                + friends.map { JourneyMember(id: $0, displayName: $0, role: "member", streak: 0, active: false, joinedAt: nil) },
            completions: [])
    }

    @Test func endingDetailsComeFromThePastJourney() {
        // When the notification is written, the journey is already among the past ones.
        let past = endedJourney("J1", habit: "Gym", friends: ["Lolo"])
        let details = JourneyService.endingDetails(of: "J1", active: [], past: [past], me: "me")
        #expect(details.habit == "Gym")
        #expect(details.friends == ["Lolo"])                                    // not the person themself
        let text = JourneyService.journeyEndedText(habit: details.habit, friends: details.friends)
        #expect(text.contains("Gym") && text.contains("Lolo"))
    }

    @Test func endingDetailsAlsoFoundWhileStillActive() {
        let active = endedJourney("J1", habit: "Read", friends: ["Ghaida"])
        #expect(JourneyService.endingDetails(of: "J1", active: [active], past: [], me: "me").habit == "Read")
    }

    @Test func unknownJourneyFallsBackToTheGeneralWording() {
        let details = JourneyService.endingDetails(of: "Gone", active: [], past: [], me: "me")
        #expect(details.habit.isEmpty && details.friends.isEmpty)
        let general = JourneyService.journeyEndedText(habit: details.habit, friends: details.friends)
        #expect(general == JourneyService.journeyEndedText(habit: "", friends: []))
        #expect(!general.isEmpty)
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
