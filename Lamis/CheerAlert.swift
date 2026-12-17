//
//  CheerAlert.swift
//  Wahj
//
//  One encouragement, one banner and one sound (Lamis, 2026-12-17). Encouragement has two
//  notifications (Shared/SharedJourneys.swift): iOS shows a general push at once ("a friend is
//  cheering you on"), and Wahj, when it can run, replaces it with the detailed one (who, which
//  habit). The general push stays the fallback for when Wahj can't run (swiped away, Background
//  App Refresh off, Low Power Mode); these rules only decide how the detailed one arrives after it.
//

import Foundation

nonisolated enum CheerAlert {
    // Sent this recently and Wahj is open: the general push may not have been shown yet.
    static let recentWindow: TimeInterval = 2 * 60
    // Opened from the general push this recently: the detailed one that follows is for the same.
    static let openedFromPushWindow: TimeInterval = 5 * 60

    // The detailed notification goes quietly into Notification Center (no banner, no sound) when
    // the general one was already seen for it:
    //  - Wahj is in the background: the visible general push is what woke it;
    //  - a general push is still in Notification Center;
    //  - Wahj was just opened by tapping the general push;
    //  - the encouragement isn't recent (its general push came earlier, e.g. hours ago).
    // It alerts only when Wahj is open and the general one wasn't shown: hidden while Wahj was in
    // front (ReminderPresenter), or the push never came.
    static func isQuiet(appActive: Bool, generalShown: Bool, openedFromPushAt: Date?,
                        sentAt: Date, now: Date = .now) -> Bool {
        if !appActive || generalShown { return true }
        if let opened = openedFromPushAt, now.timeIntervalSince(opened) < openedFromPushWindow { return true }
        return now.timeIntervalSince(sentAt) > recentWindow
    }

    // After a refresh: the general pushes go once the detailed ones are posted, and also when there
    // was nothing for this person (in a journey of three, one friend encouraged the other). Not when a
    // friend's records failed to load and nothing was posted: the encouragement may be in those, and
    // the general push is then the only sign of it until the next refresh.
    static func removesGeneral(postedDetailed: Bool, friendZoneFailed: Bool) -> Bool {
        postedDetailed || !friendZoneFailed
    }
}
