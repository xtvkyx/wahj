//
//  PriorityStarTests.swift
//  WahjTests
//
//  My Habits' priority star (Lamis/LamisView.swift): a starred habit goes to the top of its own
//  section and never to another one; tapping again removes it; it's kept after a reload. The
//  swipe tip waits for the Add Habit tip and goes for good after a swipe action (Lamis/WahjTips.swift).
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct PriorityStarTests {
    private func habit(_ name: String, favorite: Bool = false, done: Bool = false) -> Habit {
        Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false, reminderTime: .now,
              durationDays: 21, dailyGoal: 1, todayCount: done ? 1 : 0, createdAt: .now,
              favorite: favorite, isDemo: false)
    }

    @Test func aStarredHabitIsAtTheTopOfToday() {
        // Done today and starred: above every unfinished habit that isn't starred.
        let order = LamisView.todayOrder([habit("Read"), habit("Walk"), habit("Water", favorite: true, done: true)])
        #expect(order.map(\.name) == ["Water", "Read", "Walk"])
    }

    @Test func insideEachGroupNotDoneComesFirst() {
        let order = LamisView.todayOrder([
            habit("A", favorite: true, done: true), habit("B", favorite: true),
            habit("C", done: true), habit("D")
        ])
        #expect(order.map(\.name) == ["B", "A", "D", "C"])
    }

    @Test func withoutStarsTodayIsAsBefore() {
        let order = LamisView.todayOrder([habit("A", done: true), habit("B"), habit("C")])
        #expect(order.map(\.name) == ["B", "C", "A"])
    }

    @Test func tappingTheStarAgainRemovesPriority() {
        let name = "wahj.tests.star.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let read = habit("Read"), walk = habit("Walk")
        let store = HabitStore(testHabits: [read, walk], defaults: UserDefaults(suiteName: name)!)

        store.toggleFavorite(walk)
        #expect(LamisView.todayOrder(store.habits).map(\.name) == ["Walk", "Read"])
        store.toggleFavorite(walk)
        #expect(LamisView.todayOrder(store.habits).map(\.name) == ["Read", "Walk"])
    }

    @Test func priorityIsKeptAfterAReload() throws {
        let config = ModelConfiguration("star-test-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: PersonalStore.schema, configurations: config)
        let store = PersonalStore(owner: "star-owner", container: container)
        var walk = habit("Walk")
        store.save(habits: [habit("Read"), walk])
        walk.favorite = true
        store.save(habits: [walk])

        let reloaded = PersonalStore(owner: "star-owner", container: container).load(keepingLocalFieldsFrom: []).habits
        #expect(reloaded.first { $0.id == walk.id }?.isFavorite == true)
    }

    @Test func theSwipeTipFollowsTheGuideAndEndsAfterAnEditOrDelete() throws {
        let tips = try String(contentsOfFile: #filePath.replacingOccurrences(of: "WahjTests/PriorityStarTests.swift",
                                                                           with: "Lamis/WahjTips.swift"), encoding: .utf8)
        let habits = try String(contentsOfFile: #filePath.replacingOccurrences(of: "WahjTests/PriorityStarTests.swift",
                                                                             with: "Lamis/LamisView.swift"), encoding: .utf8)
        #expect(tips.contains("if TabsTip.usedAddHabit { SwipeHabitTip.afterAddHabit = true }"))   // after the Add Habit tip
        #expect(tips.contains("#Rule(Self.$hasHabits) { $0 == true }"))                           // only with a habit
        #expect(tips.contains("struct SwipeHabitTip") && tips.contains("MaxDisplayCount(1)"))
        // Any edit or delete (swipe, tap, long press, VoiceOver) ends it.
        #expect(habits.contains("onChange(of: editingHabit != nil || deletingHabit != nil)"))
        #expect(habits.contains("WahjTips.editedOrDeletedHabit()"))
    }
}
