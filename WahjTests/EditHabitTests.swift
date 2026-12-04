//
//  EditHabitTests.swift
//  WahjTests
//
//  Saving an edit (AddHabitView(editing:) → store.update) changes the settings of the same
//  habit and keeps its progress; it never adds a second habit.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct EditHabitTests {
    @Test func editingChangesTheSameHabitAndKeepsProgress() {
        let name = "wahj.tests.edit.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let habit = Habit(name: "Read", icon: "book", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
                          durationDays: 21, dailyGoal: 1, createdAt: .now, isDemo: true)
        let store = HabitStore(testHabits: [habit], defaults: UserDefaults(suiteName: name)!)
        store.toggleDone(habit)
        let recordsBefore = store.log.records.count

        var edited = habit
        edited.name = "Read more"
        edited.icon = "books.vertical"
        edited.days = [0, 2, 4]
        store.update(edited)

        #expect(store.habits.count == 1)
        #expect(store.habits.first?.id == habit.id)
        #expect(store.habits.first?.name == "Read more")
        #expect(store.habits.first?.days == [0, 2, 4])
        #expect(store.log.records.count == recordsBefore)   // today's completion is kept
    }
}
