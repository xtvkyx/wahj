import Testing
@testable import Wahj

// Home's order: unfinished habits first in their own order, completed ones after (Lamis/HomeHabitOrder.swift).
struct HomeHabitOrderTests {
    private func row(_ id: String, done: Bool = false) -> DashboardHabit {
        DashboardHabit(id: id, title: id, isDone: done)
    }

    @Test func completedHabitMovesBelowTheUnfinishedOnes() {
        let order = HomeHabitOrder.arrange([row("reading", done: true), row("water"), row("walk")])
        #expect(order.map(\.id) == ["water", "walk", "reading"])
    }

    @Test func unfinishedAndCompletedKeepTheirOwnOrder() {
        let order = HomeHabitOrder.arrange([row("a", done: true), row("b"), row("c", done: true), row("d")])
        #expect(order.map(\.id) == ["b", "d", "a", "c"])
    }

    @Test func undoReturnsTheHabitToItsPlace() {
        // Arranged from the saved order every time, so nothing remembers the moved position.
        let order = HomeHabitOrder.arrange([row("reading"), row("water", done: true), row("walk")])
        #expect(order.map(\.id) == ["reading", "walk", "water"])
    }

    @Test func aNewDayShowsTheNormalOrder() {
        let order = HomeHabitOrder.arrange([row("reading"), row("water"), row("walk")])
        #expect(order.map(\.id) == ["reading", "water", "walk"])
    }

    @Test func justTappedHabitKeepsItsPlaceUntilReleased() {
        let rows = [row("reading", done: true), row("water"), row("walk")]
        // Held by its state before the tap (not done): the checkmark shows in place first.
        let held = HomeHabitOrder.arrange(rows, held: ["reading": false])
        #expect(held.map(\.id) == ["reading", "water", "walk"])
        #expect(held.first?.isDone == true)
        #expect(HomeHabitOrder.arrange(rows).map(\.id) == ["water", "walk", "reading"])
    }

    @Test func onlyTheRowsThatMoveAreBusy() {
        let rows = [row("first"), row("reading", done: true), row("water"), row("walk"), row("done", done: true)]
        let before = HomeHabitOrder.arrange(rows, held: ["reading": false])
        let after = HomeHabitOrder.arrange(rows)
        // "first" and "done" keep their places; the rows between move.
        #expect(HomeHabitOrder.moving(from: before, to: after) == ["reading", "water", "walk"])
    }

    @Test func orderDoesNotChangeTheRows() {
        let rows = [row("reading", done: true), row("water"), row("walk")]
        let order = HomeHabitOrder.arrange(rows)
        #expect(Set(order.map(\.id)) == Set(rows.map(\.id)))
        #expect(order.count == rows.count)
        #expect(order.first { $0.id == "reading" }?.isDone == true)
    }
}
