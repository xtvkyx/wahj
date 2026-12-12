//
//  NewConstellationsTests.swift
//  WahjTests
//
//  الثريا، المرزم والسماك come after the first seven (saved indices 0–6 are unchanged), each
//  with its real stars: nine for الثريا (no lines), two joined by one line for the others.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct NewConstellationsTests {
    @Test func tenConstellationsEachWithANameAndDrawing() {
        #expect(HabitProgress.constellationCount == 10)
        #expect(StarProgress.names.count == HabitProgress.constellationCount)
        for i in 0..<HabitProgress.constellationCount {
            let drawing = ConstellationDrawing(index: i, progress: 0, locked: false)
            #expect(!drawing.points.isEmpty)
            #expect(drawing.edges.allSatisfy { drawing.points.indices.contains($0.0) && drawing.points.indices.contains($0.1) })
        }
    }

    @Test func shapesOfTheNewThree() {
        let thurayya = ConstellationDrawing(index: 7, progress: 0, locked: false)
        // الثريا now has connecting lines (it showed only dots), and المرزم and السماك have their
        // own six-star drawings (Lamis, 2026-12-12), different from each other.
        #expect(thurayya.points.count == 9 && thurayya.edges.count == 9)
        for i in [8, 9] {
            let drawing = ConstellationDrawing(index: i, progress: 0, locked: false)
            #expect(drawing.points.count == 6 && drawing.edges.count == 6)
        }
        #expect(ConstellationDrawing(index: 8, progress: 0, locked: false).points
                != ConstellationDrawing(index: 9, progress: 0, locked: false).points)
        // Suhail keeps its own drawing at index 6.
        #expect(ConstellationDrawing(index: 6, progress: 0, locked: false).points.count == 6)
    }

    @Test func thurayyaLightsAlongItsLines() {
        let path = ConstellationPath(index: 7)
        #expect(path.litStars(at: 0).isEmpty)
        #expect(path.litStars(at: 5) == [0])                // the brightest first
        #expect(path.litStars(at: 100).count == 9)
    }

    @Test func pointsReachTheNewConstellationsInOrder() {
        // Points for the first seven fill them; the next completions go to الثريا (index 7).
        var records: [CompletionRecord] = []
        let day = DayKey.key(for: .now)
        for _ in 0..<(7 * 20 + 1) {
            records.append(CompletionRecord(habitID: .init(), day: day, constellationIndex: 0, recordedAt: .now))
        }
        let state = HabitProgress.constellations(from: records, includeDemo: true)
        #expect(state.completedCount == 7)
        #expect(state.points[7] == 5)
        #expect(state.surplus == 0)
    }
}
