import Foundation

// Home's habit order (Lamis, 2026-12-16): unfinished habits first in their own order, completed ones
// after them, on every day. Display only: completions, points and streaks aren't touched, so undoing
// a habit puts it back in its place and a new day starts in the normal order.
// A habit just tapped keeps its place for a moment (`held`), so the checkmark shows before it moves.
enum HomeHabitOrder {
    // How long a tapped habit stays in place before moving.
    static let moveDelay: Duration = .milliseconds(400)
    // The move itself (seconds). Taps on the rows that move are ignored until it ends, so a quick
    // second tap can't land on the habit that slides into the tapped row's place.
    static let moveDuration = 0.35

    // `held`: habit id -> the done state it's still placed by.
    static func arrange(_ habits: [DashboardHabit], held: [String: Bool] = [:]) -> [DashboardHabit] {
        let placedDone = { (habit: DashboardHabit) in held[habit.id] ?? habit.isDone }
        return habits.filter { !placedDone($0) } + habits.filter(placedDone)
    }

    // The rows whose position differs between two orders (the rows that move).
    static func moving(from old: [DashboardHabit], to new: [DashboardHabit]) -> Set<String> {
        let oldIndex = Dictionary(old.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { first, _ in first })
        return Set(new.enumerated().compactMap { index, habit in oldIndex[habit.id] == index ? nil : habit.id })
    }
}
