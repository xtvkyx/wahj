//
//  JourneyMenu.swift
//  Wahj
//
//  What the journey page (Mays's friend.swift) offers to switch journeys: the menu lists only
//  the person's OTHER journeys that are shared, with at least one friend still in them. Journeys
//  nobody else has joined (or every friend left) are listed under "Waiting for friends" on the
//  page instead, so they can still be opened to invite someone or to leave.
//  Neither lists personal habits: the input is the Friends journeys only.
//

import Foundation

enum JourneyMenu {
    // At least one other member who is still in the journey.
    static func hasFriends(_ state: JourneyState, me: String?) -> Bool {
        state.members.contains { $0.id != me && $0.active }
    }

    // The menu: the person's other shared journeys, in the usual order (the open one left out).
    static func otherJourneys(_ all: [JourneyState], excluding openID: String, me: String?) -> [JourneyState] {
        all.filter { $0.id != openID && hasFriends($0, me: me) }
    }

    // "Waiting for friends": the person's other journeys with no friend in them, in the usual order.
    static func waitingJourneys(_ all: [JourneyState], excluding openID: String, me: String?) -> [JourneyState] {
        all.filter { $0.id != openID && !hasFriends($0, me: me) }
    }

    // The journey on screen ended (it moved from the active ones to the past ones): Friends keeps
    // showing it, read-only, instead of switching to another journey (Mays/FriendsTab.swift).
    static func endedWhileOpen(shown: String?, active: [JourneyState], past: [JourneyState]) -> JourneyState? {
        guard let shown, !active.contains(where: { $0.id == shown }) else { return nil }
        return past.first { $0.id == shown }
    }

    // "Water · only you" when no friend has joined yet (or every friend left).
    static func title(of state: JourneyState, me: String?) -> String {
        let friends = state.members.filter { $0.id != me && $0.active }
        guard friends.isEmpty else { return state.journey.habitTitle }
        return String(localized: "\(state.journey.habitTitle) · أنت فقط")
    }
}

// How an invite code is shown in the list: short, the first and last groups only
// ("5DED9…1X083"). The full code is unchanged: it's what's copied, shared and checked.
enum InviteCodeDisplay {
    static func short(_ code: String) -> String {
        let full = InviteCode.formatted(code)
        guard code.count > 10 else { return full }
        return "\(code.prefix(5))…\(code.suffix(5))"
    }
}
