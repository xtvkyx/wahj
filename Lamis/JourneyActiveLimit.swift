//
//  JourneyActiveLimit.swift
//  Wahj
//
//  How many shared journeys a person can have going at once, for مدار الأصدقاء (Friends Orbit),
//  2026-12-23. Modeled on Lamis/JourneyCapacity.swift (the three-people-per-journey rule), but
//  this one counts journeys, not members.
//
//  A journey stops counting once its shared star is full (JourneyState.isCompleted) — completing
//  one frees a slot without removing it from مدار الأصدقاء; its star just keeps glowing there.
//  Checked where a journey is created (Shared/SharedJourneys.swift createJourney) and where an
//  invite is accepted (accept): both are where someone's own active-journey count could grow.
//
//  Limitation (like JourneyCapacity): the app enforces it, not a server, so an older build can
//  still create or accept past the limit; existing journeys are never removed by this rule.
//

import Foundation

enum JourneyActiveLimit {
    static let maxActive = 4

    // Journeys still being worked toward (not yet full) count toward the limit; completed ones
    // don't, however many of them there are.
    static func activeCount(_ states: [JourneyState]) -> Int {
        states.filter { !$0.isCompleted }.count
    }

    static func isAtLimit(_ states: [JourneyState]) -> Bool {
        activeCount(states) >= maxActive
    }

    // "عندك ٤ رحلات شغالة، وهذا أقصى عدد الحين."
    static var limitText: String {
        String(localized: "عندك \(arabicNumber(maxActive)) رحلات شغالة، وهذا أقصى عدد الحين.")
    }
}
