//
//  NotificationExplanationTests.swift
//  WahjTests
//
//  Nujaima explains notifications before iOS asks: only when iOS hasn't asked yet and the
//  person wants notifications (saving a habit with its reminder on, starting or joining a
//  journey). Background scheduling and arriving encouragements never ask.
//

import Foundation
import Testing
import UserNotifications
@testable import Wahj

struct NotificationExplanationTests {
    @Test func explainsOnlyBeforeIOSHasAsked() {
        #expect(NotificationExplanation.shouldAsk(status: .notDetermined, wantsNotifications: true))
        #expect(!NotificationExplanation.shouldAsk(status: .authorized, wantsNotifications: true))
        #expect(!NotificationExplanation.shouldAsk(status: .denied, wantsNotifications: true))
        #expect(!NotificationExplanation.shouldAsk(status: .provisional, wantsNotifications: true))
    }

    // A habit saved with its reminder off doesn't bring the explanation up.
    @Test func noExplanationWithoutAReminder() {
        #expect(!NotificationExplanation.shouldAsk(status: .notDetermined, wantsNotifications: false))
    }

    // "Not now" is remembered (decided 2026-12-11): new habits and journeys don't bring the
    // explanation back; only an explicit request does (turning a reminder on, Settings).
    @Test func notNowPersistsUntilAnExplicitRequest() {
        #expect(!NotificationExplanation.shouldAsk(status: .notDetermined, wantsNotifications: true, declined: true))
        #expect(NotificationExplanation.shouldAsk(status: .notDetermined, wantsNotifications: true,
                                                  declined: true, explicit: true))
        // Once iOS has answered, never again, explicit or not.
        #expect(!NotificationExplanation.shouldAsk(status: .denied, wantsNotifications: true,
                                                   declined: true, explicit: true))
    }

    // Source check: closing without "Allow" records "Not now"; saving and journeys respect it;
    // turning the reminder on and Settings' «الإشعارات» are the explicit requests.
    @Test func eachMomentUsesTheRightRule() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func source(_ path: String) throws -> String {
            try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
        }
        let explanation = try source("Lamis/NotificationExplanation.swift")
        #expect(explanation.contains("if !isAsking { NotificationExplanation.declined = true }"))

        let add = try source("Wahj/AddHabitView.swift")
        #expect(add.contains("""
                    if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                         declined: NotificationExplanation.declined) {
        """))
        #expect(add.contains(".onChange(of: reminderEnabled)"))
        #expect(add.components(separatedBy: "declined: NotificationExplanation.declined, explicit: true").count - 1 == 1)

        let root2 = try source("Lamis/RootView.swift")
        #expect(root2.contains("declined: NotificationExplanation.declined) {"))
        #expect(!root2.contains("explicit: true"))

        let settings = try source("Lamis/SettingsView.swift")
        #expect(settings.contains("declined: NotificationExplanation.declined, explicit: true"))
        #expect(settings.contains(".notificationExplanation(.reminder, isPresented: $isExplainingNotifications)"))
    }

    // Source check: iOS is asked in one place only (after "Allow" on the explanation), never
    // by background scheduling or by an arriving encouragement.
    @Test func onlyTheExplanationAsksIOS() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for file in ["Shared/NujaimaNotifications.swift", "Shared/SharedJourneys.swift",
                     "Wahj/AddHabitView.swift", "Lamis/RootView.swift", "Mays/FriendsTab.swift",
                     "Lamis/SettingsView.swift"] {
            let source = try String(contentsOf: root.appendingPathComponent(file), encoding: .utf8)
            #expect(!source.contains("requestAuthorization"), "\(file) asks iOS directly")
        }
        let explanation = try String(contentsOf: root.appendingPathComponent("Lamis/NotificationExplanation.swift"), encoding: .utf8)
        #expect(explanation.contains("requestAuthorization"))
    }
}
