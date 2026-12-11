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

    // Source check: iOS is asked in one place only (after "Allow" on the explanation), never
    // by background scheduling or by an arriving encouragement.
    @Test func onlyTheExplanationAsksIOS() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for file in ["Shared/NujaimaNotifications.swift", "Shared/SharedJourneys.swift",
                     "Wahj/AddHabitView.swift", "Lamis/RootView.swift", "Mays/FriendsTab.swift"] {
            let source = try String(contentsOf: root.appendingPathComponent(file), encoding: .utf8)
            #expect(!source.contains("requestAuthorization"), "\(file) asks iOS directly")
        }
        let explanation = try String(contentsOf: root.appendingPathComponent("Lamis/NotificationExplanation.swift"), encoding: .utf8)
        #expect(explanation.contains("requestAuthorization"))
    }
}
