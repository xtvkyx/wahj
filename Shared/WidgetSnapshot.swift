//
//  WidgetSnapshot.swift
//  Shared
//
//  The small, read-only slice of habit progress the one WahjWidget prototype shows —
//  deliberately coarse (counts and a constellation name, never a specific habit's name) so a
//  widget visible on the home/lock screen can't expose which habits someone has or how a
//  shared journey is going. Written by HabitStore (`recompute()`) into the App Group container
//  whenever progress actually changes; the widget extension only ever reads it.
//
//  This file is kept byte-identical in two places — here (added to the Wahj app target via its
//  folder reference) and in Wahj/WahjWidget/WidgetSnapshot.swift (the widget extension's own
//  target) — because the widget extension is a separate target that can't see the app target's
//  sources directly. If you change one, change the other the same way.
//

import Foundation

struct WahjWidgetSnapshot: Codable, Equatable {
    static let appGroupID = "group.com.Lamis-AlJabli.wahj"
    static let defaultsKey = "widgetSnapshot.v1"

    var hasHabits: Bool
    var habitsDueToday: Int
    var habitsDoneToday: Int
    var streak: Int
    var constellationName: String
    var constellationPoints: Int   // 0...100, already the real total for the active constellation
    var isArabic: Bool
    var isMale: Bool?              // nil: not chosen yet — the widget falls back to neutral wording
    var generatedAt: Date

    static func load() -> WahjWidgetSnapshot? {
        guard let data = UserDefaults(suiteName: appGroupID)?.data(forKey: defaultsKey) else { return nil }
        return try? JSONDecoder().decode(WahjWidgetSnapshot.self, from: data)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults(suiteName: Self.appGroupID)?.set(data, forKey: Self.defaultsKey)
    }
}
