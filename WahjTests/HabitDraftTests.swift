//
//  HabitDraftTests.swift
//  WahjTests
//
//  Add/Edit Habit as a bottom sheet: it can be swiped away (or closed without asking) only
//  when nothing was changed, so unsaved input is never lost silently.
//

import Foundation
import Testing
@testable import Wahj

struct HabitDraftTests {
    private let opened = HabitDraft(
        name: "قراءة", icon: "book", days: Set(0...4), reminderEnabled: true,
        reminderTime: Calendar.current.date(bySettingHour: 20, minute: 30, second: 0, of: .now)!,
        dailyGoal: 1, duration: 21)

    @Test func untouchedFormHasNoChanges() {
        #expect(opened == opened)
    }

    @Test func everyFieldCountsAsAChange() {
        var d = opened; d.name = "مشي";            #expect(d != opened)
        d = opened; d.icon = "heart";               #expect(d != opened)
        d = opened; d.days = [0];                   #expect(d != opened)
        d = opened; d.reminderEnabled = false;      #expect(d != opened)
        d = opened; d.reminderTime = opened.reminderTime.addingTimeInterval(15 * 60); #expect(d != opened)
        d = opened; d.dailyGoal = 2;                #expect(d != opened)
        d = opened; d.duration = 30;                #expect(d != opened)
    }

    @Test func spacesAroundTheNameAndSecondsAreNotChanges() {
        var d = opened
        d.name = "  قراءة "
        d.reminderTime = opened.reminderTime.addingTimeInterval(20)   // same minute
        #expect(d == opened)
    }
}
