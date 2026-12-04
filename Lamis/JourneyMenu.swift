//
//  JourneyMenu.swift
//  Wahj
//
//  What the journey page's menu (Mays's friend.swift) lists to switch journeys: only the
//  person's OTHER journeys (never the open one), each marked when nobody else has joined yet.
//  It never lists personal habits: the input is the Friends journeys only.
//

import Foundation

enum JourneyMenu {
    // The person's other journeys, in the usual order (the open one left out).
    static func otherJourneys(_ all: [JourneyState], excluding openID: String) -> [JourneyState] {
        all.filter { $0.id != openID }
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
