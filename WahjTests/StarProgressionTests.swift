//
//  StarProgressionTests.swift
//  WahjTests
//
//  Reported 2026-12-13: after completing habits several times, the chosen star (العقرب) stopped
//  lighting up. New completions went to the star chosen when each habit was created, not the
//  star chosen now. These tests walk through all ten constellations with habits created on the
//  first star, choosing each newly opened star in turn.
//

import Foundation
import Testing
@testable import Wahj

struct StarProgressionTests {
    private let day = "2026-12-01"

    @Test func newCompletionsGoToTheStarChosenNow() {
        #expect(HabitStore.completionConstellation(selected: 4, habitConstellation: 0) == 4)
        #expect(HabitStore.completionConstellation(selected: nil, habitConstellation: 2) == 2)
        #expect(HabitStore.completionConstellation(selected: nil, habitConstellation: nil) == 0)
        #expect(HabitStore.completionConstellation(selected: 42, habitConstellation: 0) == HabitProgress.constellationCount - 1)
    }

    // Habits created on the first star; each time a constellation is full the person picks the
    // later of the two open stars (so the old fallback, "the first open one", would miss it).
    @Test func everyChosenConstellationFillsAndLightsUp() {
        var records: [CompletionRecord] = []
        var completed: [Int] = []
        for _ in 0..<HabitProgress.constellationCount {
            let state = HabitProgress.constellations(from: records, includeDemo: true)
            // Records dated 1970: counted with the rules of that time (two open at a time).
            guard let chosen = state.legacyOpenIndices.last else { break }
            let before = state.points[chosen]
            for n in 0..<(HabitProgress.pointsPerConstellation / HabitProgress.pointsPerCompletion) {
                let target = HabitStore.completionConstellation(selected: chosen, habitConstellation: 0)
                records.append(CompletionRecord(habitID: UUID(), day: day, constellationIndex: target,
                                                recordedAt: Date(timeIntervalSince1970: Double(records.count))))
                let now = HabitProgress.constellations(from: records, includeDemo: true)
                // Every completion adds 5 points to the chosen star until it's full.
                #expect(now.points[chosen] == min(before + (n + 1) * HabitProgress.pointsPerCompletion,
                                                   HabitProgress.pointsPerConstellation),
                        "constellation \(chosen) didn't get the points")
            }
            completed.append(chosen)
        }
        let final = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(Set(completed).count == HabitProgress.constellationCount)
        #expect(final.completedCount == HabitProgress.constellationCount)
        #expect(final.surplus == 0)
    }

    // The drawing never goes dark as points grow, and is fully lit at 100, for all ten.
    @MainActor @Test func everyDrawingLightsUpSteadilyToFull() {
        for index in 0..<HabitProgress.constellationCount {
            let path = ConstellationPath(index: index)
            var lastCount = 0
            for points in stride(from: 0, through: 100, by: 5) {
                let lit = path.litStars(at: points).count
                #expect(lit >= lastCount, "constellation \(index) went darker at \(points) points")
                lastCount = lit
            }
            #expect(path.litStars(at: 5).count >= 1, "constellation \(index) shows nothing after the first completion")
            #expect(lastCount == ConstellationDrawing(index: index, progress: 0, locked: false).points.count,
                    "constellation \(index) isn't fully lit at 100")
        }
    }
}
