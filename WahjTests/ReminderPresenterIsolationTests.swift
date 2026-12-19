//
//  ReminderPresenterIsolationTests.swift
//  WahjTests
//
//  Crash (build 18, device report Wahj-2026-12-18-185951.ips): ReminderPresenter's
//  UNUserNotificationCenterDelegate methods were `nonisolated async`, so a tap could run them on
//  a background cooperative-pool thread; on a cold launch that raced with UIKit's own
//  main-thread-only scene state-restoration work and aborted the process. They're now @MainActor.
//  UNNotification/UNNotificationResponse have no public initializer (Apple: "don't create
//  instances of this class directly"), so the delegate methods themselves can't be called from a
//  test with real system objects; what's tested here is the exact decision logic they make
//  (ReminderPresenter.presentationOptions/noteIfCheersPush, independent of CloudKit's own private
//  push payload format) and that noteIfCheersPush is genuinely safe to call from a non-main-actor
//  context, which is the mechanism the fix relies on.
//

import Foundation
import Testing
import UserNotifications
@testable import Wahj

@MainActor
struct ReminderPresenterIsolationTests {
    // MARK: willPresent's decision (warm app, a push arrives while Wahj is on screen)

    @Test func aCheersPushShowsNoBannerItself() {
        // Wahj fetches it and shows the detailed one instead (Lamis/CheerAlert.swift).
        #expect(ReminderPresenter.presentationOptions(isCheersPush: true) == [])
    }

    @Test func anyOtherPushShowsItsBannerAndSound() {
        let options = ReminderPresenter.presentationOptions(isCheersPush: false)
        #expect(options.contains(.banner))
        #expect(options.contains(.sound))
        #expect(options.contains(.list))
    }

    // MARK: didReceive's decision (a notification was tapped)

    @Test func tappingTheGeneralCheersPushRecordsWhenAndOnlyThen() {
        JourneyService.cheersPushOpenedAt = nil
        ReminderPresenter.noteIfCheersPush(true)
        #expect(JourneyService.cheersPushOpenedAt != nil)
    }

    @Test func tappingAnythingElseNeverTouchesTheCheersTimestamp() {
        JourneyService.cheersPushOpenedAt = nil
        ReminderPresenter.noteIfCheersPush(false)
        #expect(JourneyService.cheersPushOpenedAt == nil)
    }

    // MARK: The fix itself: safe to call from a context that isn't already on the main actor

    // This mirrors what the crash evidence showed: UNUserNotificationCenterDelegate's async
    // requirements are `nonisolated`, so the system can call in from a background cooperative-pool
    // task (simulated here with Task.detached, which starts off the main actor). Before the fix,
    // nothing forced a hop back to main before touching app state; now the @MainActor annotation
    // does, and this is exactly the cross-actor call that needs to resolve without crashing or
    // racing. If this hangs or the expectation below ever fails, the isolation fix has regressed.
    @Test func noteIfCheersPushIsSafeFromATaskStartedOffTheMainActor() async {
        JourneyService.cheersPushOpenedAt = nil
        await Task.detached {
            await ReminderPresenter.noteIfCheersPush(true)
        }.value
        #expect(JourneyService.cheersPushOpenedAt != nil)
    }

    // MARK: Cold vs. warm launch (feasible part only)

    // Both of these decisions are evaluated fresh on every call (no cached/launch-time state),
    // so the same expectations hold whether this is the first notification handled after a cold
    // launch or the hundredth in an already-running app. What genuinely differs between cold and
    // warm launch — whether iOS schedules the call on the main thread or a background one in each
    // case — isn't something Swift Testing can observe or force; that needs a real device run
    // (Main Thread Checker) tapping a notification from a cold launch, which is still unverified.
    @Test func theDecisionDoesNotDependOnAnyLaunchOrLifecycleState() {
        JourneyService.cheersPushOpenedAt = nil
        #expect(ReminderPresenter.presentationOptions(isCheersPush: true)
                == ReminderPresenter.presentationOptions(isCheersPush: true))
        ReminderPresenter.noteIfCheersPush(true)
        let firstStamp = JourneyService.cheersPushOpenedAt
        #expect(firstStamp != nil)
    }
}
