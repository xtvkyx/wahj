//
//  WahjTips.swift
//  Wahj
//
//  Phase 3, Stage C: short tips after onboarding (TipKit). Three tips, never at the same time:
//    1. on My Habits' + button (once)
//    2. on the tab bar, about «سمائي» and «أصدقائي», only after the Add Habit sheet has closed
//    3. in My Habits' list, that a habit can be swiped to edit or delete it (2026-12-18): once,
//       when there's a habit, the next time My Habits opens after tip 2's moment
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
    var message: Text? { Text(byGender(male: String(localized: "من سمائي تشوف نجمتك وهي تكمل، ومن أصدقائي تبدأ عادة مع صديق"), female: String(localized: "من سمائي تشوفين نجمتك وهي تكمل، ومن أصدقائي تبدئين عادة مع صديقة"))) }
    var image: Image? { Image(systemName: "sparkles") }
    var rules: [Rule] { [#Rule(Self.$usedAddHabit) { $0 == true }] }
    var options: [any TipOption] { [MaxDisplayCount(1)] }
}

// مدار الأصدقاء (Friends Orbit, 2026-12-23): the constellation preview on the Friends screen
// became tappable with no visible change to the card itself — people already used to opening
// it to just read their progress wouldn't know it now opens a sky, so a single small tip
// introduces the interaction once, same mechanism as the other tips here.
struct FriendsOrbitTip: Tip {
    var title: Text { Text("اضغط لاستكشاف مدار الأصدقاء") }
    var message: Text? { Text("كل رحلاتكم المشتركة في سماء وحدة") }
    // Najima, not a generic icon (direct design requirement, applies to every star-shaped
    // decoration in Wahj) — a small still frame of her, not the animated version TipKit's own
    // popover doesn't support anyway.
    var image: Image? { Image("starWink") }
    var options: [any TipOption] { [MaxDisplayCount(1)] }
}

struct SwipeHabitTip: Tip {
    // My Habits was left after the Add Habit sheet closed (when the tab bar tip shows), so this
    // one comes the next time My Habits opens, never together with the tab bar tip.
    @Parameter static var afterAddHabit: Bool = false
    // At least one habit card to swipe.
    @Parameter static var hasHabits: Bool = false

    var title: Text { Text(byGender(male: String(localized: "اسحب العادة لتعديلها أو حذفها"), female: String(localized: "اسحبي العادة لتعديلها أو حذفها"))) }
    var image: Image? { Image(systemName: "hand.draw") }
    var rules: [Rule] {
        [#Rule(Self.$afterAddHabit) { $0 == true }, #Rule(Self.$hasHabits) { $0 == true }]
    }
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

    // My Habits closed (another tab): after the Add Habit tip, the swipe tip may show next time.
    static func leftMyHabits() {
        if TabsTip.usedAddHabit { SwipeHabitTip.afterAddHabit = true }
    }

    // A habit was edited or deleted (any way): the swipe tip is done for good.
    static func editedOrDeletedHabit() {
        SwipeHabitTip().invalidate(reason: .actionPerformed)
    }

    // The constellation preview opened مدار الأصدقاء: it's been discovered, done for good.
    static func openedFriendsOrbit() {
        FriendsOrbitTip().invalidate(reason: .actionPerformed)
    }
}
