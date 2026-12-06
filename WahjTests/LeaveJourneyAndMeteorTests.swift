//
//  LeaveJourneyAndMeteorTests.swift
//  WahjTests
//
//  Leaving a journey touches only that journey's habit link (no habit deleted or changed),
//  and the journey menu lists only the other journeys, never personal habits.
//  The meteor flies more often than before, but never constantly.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct LeaveJourneyAndMeteorTests {
    private func journey(_ id: String, _ title: String, members: [(String, Bool)]) -> JourneyState {
        JourneyState(
            journey: SharedJourney(id: id, habitTitle: title, habitIcon: "drop", habitDays: Array(0...6),
                                   constellationIndex: 0, createdBy: "me", createdAt: nil),
            members: members.map { JourneyMember(id: $0.0, displayName: $0.0, role: "member",
                                                 streak: 0, active: $0.1, joinedAt: nil) },
            completions: [])
    }

    private func habit(_ name: String, journey: String?) -> Habit {
        var habit = Habit(name: name, icon: "drop", days: Set(0...6), reminderEnabled: false,
                          reminderTime: .now, durationDays: 21, dailyGoal: 1, isDemo: true)
        habit.sharedJourneyID = journey
        return habit
    }

    // The menu above "Leave": only the other journeys, never the open one.
    @Test func menuListsOnlyTheOtherJourneys() {
        let open = journey("J1", "Water", members: [("me", true), ("friend", true)])
        let other = journey("J2", "Read", members: [("me", true), ("friend", true)])
        let solo = journey("J3", "Walk", members: [("me", true)])
        let listed = JourneyMenu.otherJourneys([open, other, solo], excluding: "J1", me: "me")
        #expect(listed.map(\.id) == ["J2"])                      // the solo journey isn't in the menu
        #expect(JourneyMenu.otherJourneys([open], excluding: "J1", me: "me").isEmpty)
    }

    // Only journeys with at least one friend still in them are in the menu; a journey whose
    // friends all left counts as solo.
    @Test func menuListsOnlySharedJourneys() {
        let open = journey("J1", "Water", members: [("me", true), ("friend", true)])
        let shared = journey("J2", "Read", members: [("me", true), ("left", false), ("friend", true)])
        let neverJoined = journey("J3", "Walk", members: [("me", true)])
        let everyoneLeft = journey("J4", "Run", members: [("me", true), ("left", false)])
        let all = [open, shared, neverJoined, everyoneLeft]
        #expect(JourneyMenu.otherJourneys(all, excluding: "J1", me: "me").map(\.id) == ["J2"])
        #expect(JourneyMenu.hasFriends(shared, me: "me"))
        #expect(!JourneyMenu.hasFriends(neverJoined, me: "me"))
        #expect(!JourneyMenu.hasFriends(everyoneLeft, me: "me"))
    }

    // Solo journeys are still reachable: listed under "Waiting for friends", never the open one,
    // and never a shared journey. Together the two lists hold every other journey exactly once.
    @Test func soloJourneysAreWaitingForFriends() {
        let open = journey("J1", "Water", members: [("me", true)])
        let shared = journey("J2", "Read", members: [("me", true), ("friend", true)])
        let neverJoined = journey("J3", "Walk", members: [("me", true)])
        let everyoneLeft = journey("J4", "Run", members: [("me", true), ("left", false)])
        let all = [open, shared, neverJoined, everyoneLeft]
        let waiting = JourneyMenu.waitingJourneys(all, excluding: "J1", me: "me")
        let menu = JourneyMenu.otherJourneys(all, excluding: "J1", me: "me")
        #expect(waiting.map(\.id) == ["J3", "J4"])
        #expect(Set(waiting.map(\.id) + menu.map(\.id)) == ["J2", "J3", "J4"])
        #expect(Set(waiting.map(\.id)).isDisjoint(with: menu.map(\.id)))
        #expect(JourneyMenu.waitingJourneys([shared], excluding: "J1", me: "me").isEmpty)
    }

    // A journey nobody else joined is marked, so it isn't mistaken for a personal habit.
    @Test func soloJourneysAreMarked() {
        let solo = journey("J3", "Walk", members: [("me", true), ("left", false)])
        let shared = journey("J2", "Read", members: [("me", true), ("friend", true)])
        #expect(JourneyMenu.title(of: solo, me: "me") != "Walk")
        #expect(JourneyMenu.title(of: solo, me: "me").contains("Walk"))
        #expect(JourneyMenu.title(of: shared, me: "me") == "Read")
    }

    // What leaving does to habits: unlinks only the left journey's habit; every habit stays,
    // with its name, progress and settings; other shared and personal habits are unchanged.
    @Test func leavingOnlyUnlinksThatJourneysHabit() {
        let water = habit("Water", journey: "J1")
        let read = habit("Read", journey: "J2")
        let journal = habit("Journal", journey: nil)
        let store = HabitStore(previewHabits: [water, read, journal])
        let before = store.habits

        // The same step JourneyService.leave(_:) takes for the left journey.
        if let left = store.habit(forJourney: "J1") { store.linkHabit(left.id, toJourney: nil) }

        #expect(store.habits.count == before.count)
        #expect(store.habits.map(\.id) == before.map(\.id))
        #expect(store.habits.first { $0.id == water.id }?.sharedJourneyID == nil)
        #expect(store.habits.first { $0.id == read.id }?.sharedJourneyID == "J2")
        #expect(store.habits.first { $0.id == journal.id } == before.first { $0.id == journal.id })
        var waterBefore = before.first { $0.id == water.id }!
        waterBefore.sharedJourneyID = nil
        #expect(store.habits.first { $0.id == water.id } == waterBefore)   // nothing else changed
    }

    @Test func meteorFliesMoreOftenButNeverConstantly() {
        #expect(MeteorClock.firstWait.upperBound <= 30)
        #expect(MeteorClock.laterWait.lowerBound >= 60)      // at least a minute apart
        #expect(MeteorClock.laterWait.upperBound <= 120)     // at most two minutes
        for _ in 0..<50 {
            #expect(MeteorClock.firstWait.contains(MeteorClock.nextWait(first: true)))
            #expect(MeteorClock.laterWait.contains(MeteorClock.nextWait(first: false)))
        }
    }
}
