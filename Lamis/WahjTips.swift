//
//  WahjTips.swift
//  Wahj
//
//  Phase 3, Stage C: short tips after onboarding (TipKit). Two tips, never at the same time:
//    1. on My Habits' + button (once)
//    2. on the tab bar, about «نجمتي» and «أصدقائي», only after the Add Habit sheet has closed
//

import SwiftUI
import TipKit

struct AddHabitTip: Tip {
    var title: Text { Text(byGender(male: String(localized: "أضف عادتك من هنا"), female: String(localized: "أضيفي عادتك من هنا"))) }
    var message: Text? { Text(byGender(male: String(localized: "اختار أيامها ووقت التذكير، وتقدر تعدلها متى ما بغيت"), female: String(localized: "اختاري أيامها ووقت التذكير، وتقدرين تعدلينها متى ما بغيتي"))) }
    var image: Image? { Image(systemName: "plus") }
    var options: [any TipOption] { [MaxDisplayCount(1)] }
}

struct TabsTip: Tip {
    // Set once the + button has been used, so this never shows together with AddHabitTip.
    @Parameter static var usedAddHabit: Bool = false

    var title: Text { Text("نجمتك وأصدقائك") }
    var message: Text? { Text(byGender(male: String(localized: "من نجمتي تشوف نجمتك وهي تكمل، ومن أصدقائي تبدأ عادة مع صديق"), female: String(localized: "من نجمتي تشوفين نجمتك وهي تكمل، ومن أصدقائي تبدئين عادة مع صديقة"))) }
    var image: Image? { Image(systemName: "sparkles") }
    var rules: [Rule] { [#Rule(Self.$usedAddHabit) { $0 == true }] }
    var options: [any TipOption] { [MaxDisplayCount(1)] }
}

enum WahjTips {
    // Once per app launch (a second call only throws "already configured", which is fine).
    static func configure() {
        try? Tips.configure()
    }

    // The + button was used: the first tip is done.
    static func usedAddHabit() {
        AddHabitTip().invalidate(reason: .actionPerformed)
    }

    // The Add Habit sheet has closed: now the tab bar tip may show. Unlocking it on the tap
    // instead showed it on top of the open sheet (seen on a device, 2026-12-11).
    static func closedAddHabit() {
        AddHabitTip().invalidate(reason: .actionPerformed)
        TabsTip.usedAddHabit = true
    }
}
