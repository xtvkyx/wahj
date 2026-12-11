//
//  HabitDraft.swift
//  Wahj
//
//  What the Add/Edit Habit form (Wahj/AddHabitView.swift) holds, to tell whether anything was
//  changed since it opened. With unsaved changes the sheet can't be swiped away, and the close
//  button asks first, so nothing typed is lost by accident.
//

import Foundation

struct HabitDraft: Equatable {
    var name: String
    var icon: String
    var days: Set<Int>
    var reminderEnabled: Bool
    var reminderTime: Date
    var dailyGoal: Int
    var duration: Int

    // Same habit settings: the name ignoring surrounding spaces, the reminder to the minute.
    static func == (a: HabitDraft, b: HabitDraft) -> Bool {
        let calendar = Calendar.current
        let minute: (Date) -> DateComponents = { calendar.dateComponents([.hour, .minute], from: $0) }
        return a.name.trimmingCharacters(in: .whitespacesAndNewlines)
                == b.name.trimmingCharacters(in: .whitespacesAndNewlines)
            && a.icon == b.icon
            && a.days == b.days
            && a.reminderEnabled == b.reminderEnabled
            && minute(a.reminderTime) == minute(b.reminderTime)
            && a.dailyGoal == b.dailyGoal
            && a.duration == b.duration
    }
}
