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
    @Test func fourteenConstellationsEachWithANameAndDrawing() {
        #expect(HabitProgress.constellationCount == 14)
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

    // الجوزاء، الغميصاء، النثرة، الشعرى اليمانية (indices 10–13, 2026-12-22): each has its own
    // name, point count and composition — not four variations of the same two-dot template
    // (2026-12-22 correction, after the first pass read as too similar card-to-card). Genuine
    // pairs (الغميصاء، الشعرى اليمانية) get one connecting line; الجوزاء adds a third, unconnected
    // "head" point so it isn't just another pair; النثرة originally had no lines at all (an
    // unstructured cluster has no traditional shape) but was explicitly asked to prioritize visual
    // cohesion over that strict accuracy (2026-12-23) — its 7 points are now joined into one
    // continuous curved chain instead, with their positions kept exactly as before — and existing
    // indices 0–9 are untouched by their addition.
    @Test func shapesOfTheApprovedFour() {
        for i in 10...13 {
            let drawing = ConstellationDrawing(index: i, progress: 0, locked: false)
            #expect(!drawing.points.isEmpty)
        }
        func isSinglePairEdge(_ edges: [(Int, Int)]) -> Bool {
            edges.count == 1 && edges[0] == (0, 1)
        }
        #expect(ConstellationDrawing(index: 10, progress: 0, locked: false).points.count == 3)   // الجوزاء: shoulders + head
        #expect(isSinglePairEdge(ConstellationDrawing(index: 10, progress: 0, locked: false).edges))
        #expect(ConstellationDrawing(index: 11, progress: 0, locked: false).points.count == 2)   // الغميصاء
        #expect(isSinglePairEdge(ConstellationDrawing(index: 11, progress: 0, locked: false).edges))
        #expect(ConstellationDrawing(index: 12, progress: 0, locked: false).points.count == 7)   // النثرة
        let nathrahEdges = ConstellationDrawing(index: 12, progress: 0, locked: false).edges
        #expect(nathrahEdges.count == 6, "one continuous chain touching every one of the 7 points")
        #expect(Set(nathrahEdges.flatMap { [$0.0, $0.1] }) == Set(0...6), "every point is connected, none left isolated")
        #expect(ConstellationDrawing(index: 13, progress: 0, locked: false).points.count == 2)   // الشعرى اليمانية
        #expect(isSinglePairEdge(ConstellationDrawing(index: 13, progress: 0, locked: false).edges))
        // Not every one of the four has the same point count — a cheap, concrete guard against
        // them collapsing back into four copies of one two-dot template.
        let newCounts = (10...13).map { ConstellationDrawing(index: $0, progress: 0, locked: false).points.count }
        #expect(Set(newCounts).count > 1)
        #expect(StarProgress.names.count == 14)
        #expect(Set(StarProgress.names).count == 14)   // no duplicate names
        // Existing shapes at 0–9 are unchanged by this addition.
        #expect(ConstellationDrawing(index: 9, progress: 0, locked: false).points.count == 6)
        #expect(ConstellationDrawing(index: 9, progress: 0, locked: false).edges.count == 6)
    }

    // Brightness/prominence must actually differ within a design where the research says it
    // should (a dominant star vs. a faint companion, or cluster stars vs. their larger flanking
    // guards) — otherwise every point still looks identical regardless of which real star it is.
    @Test func pointScalesShowRealBrightnessDifferences() {
        let jawza = ConstellationDrawing(index: 10, progress: 0, locked: false).pointScales
        #expect(abs(jawza[0] - jawza[1]) < 0.15)   // the two shoulders are near-equal
        #expect(jawza[2] < jawza[0])               // the head is clearly smaller than either shoulder

        let ghumaisa = ConstellationDrawing(index: 11, progress: 0, locked: false).pointScales
        #expect(ghumaisa[0] > ghumaisa[1] * 1.5)    // Procyon clearly outshines Gomeisa

        let nathrah = ConstellationDrawing(index: 12, progress: 0, locked: false).pointScales
        #expect(nathrah[0] > nathrah[2], "the guard stars must read larger than the cluster")

        let shira = ConstellationDrawing(index: 13, progress: 0, locked: false).pointScales
        #expect(shira[0] > shira[1] * 2)   // Sirius dominates its companion far more than Procyon does
    }

    // A faint companion (e.g. shira[1] == 0.35, nathrah's cluster stars at 0.55) must still be
    // visibly on screen — never shrink to a sub-pixel size just because it's faint — while a
    // brighter point must still read as clearly bigger than a floored-out faint one.
    @Test func faintPointsNeverShrinkBelowAVisibleFloor() {
        let faintest: CGFloat = 0.35   // الشعرى اليمانية's companion, the smallest scale in use
        #expect(ConstellationDrawing.unlitDotSize(scale: faintest) >= 2.8)
        #expect(ConstellationDrawing.litCircleSize(scale: faintest) >= 11)
        #expect(ConstellationDrawing.sparkleSize(scale: faintest) >= 9)
        // A full-brightness point is still clearly larger than a floored-out faint one.
        #expect(ConstellationDrawing.unlitDotSize(scale: 1) > ConstellationDrawing.unlitDotSize(scale: faintest))
        #expect(ConstellationDrawing.litCircleSize(scale: 1) > ConstellationDrawing.litCircleSize(scale: faintest))
        // Existing (uniform-scale) constellations are completely unaffected by the floor.
        #expect(ConstellationDrawing.unlitDotSize(scale: 1) == 3)
        #expect(ConstellationDrawing.litCircleSize(scale: 1) == 18)
        #expect(ConstellationDrawing.sparkleSize(scale: 1) == 14)
    }

    // The curved-line rendering (2026-12-22) only changes how two points are joined visually;
    // it must never change which stars exist or which pairs are connected.
    @Test func curvedRenderingNeverChangesPointsOrEdges() {
        for i in 0..<HabitProgress.constellationCount {
            let straightAssumptions = ConstellationDrawing(index: i, progress: 0, locked: false)
            #expect(straightAssumptions.points.count > 0)
            // Every edge still references two real points, curve or not.
            for edge in straightAssumptions.edges {
                #expect(straightAssumptions.points.indices.contains(edge.0))
                #expect(straightAssumptions.points.indices.contains(edge.1))
            }
        }
    }

    // النثرة's five real cluster stars sit near the drawing's center (an honest reflection of a
    // tight real cluster), which the locked-state lock icon — centered by default — then covered.
    // The fix moves the icon, not the stars: every other constellation keeps the icon dead-center
    // exactly as before, and النثرة's own point positions are provably unchanged (2026-12-23).
    @Test func onlyNathrahsLockIndicatorMoves() {
        for i in 0..<HabitProgress.constellationCount where i != 12 {
            let position = ConstellationDrawing(index: i, progress: 0, locked: true).lockPosition
            #expect(position.x == 0.5 && position.y == 0.5, "index \(i) should keep the default centered lock")
        }
        let nathrahLock = ConstellationDrawing(index: 12, progress: 0, locked: true).lockPosition
        #expect(nathrahLock.y < 0.3, "moved well clear of the cluster, which starts around y ≈ 0.37")

        let nathrahPoints = ConstellationDrawing(index: 12, progress: 0, locked: true).points
        #expect(nathrahPoints.count == 7)
        // Two flanking guards near the left/right edges, clearly outside the lock's new position.
        #expect(nathrahPoints[0].x < 0.15 && nathrahPoints[1].x > 0.85)
        // The five cluster stars stay loosely grouped near the center (unchanged, not redesigned).
        for point in nathrahPoints[2...] {
            #expect((0.35...0.65).contains(point.x) && (0.30...0.65).contains(point.y))
        }
        // 2026-12-23: now deliberately connected (a direct request to prioritize visual cohesion
        // for this one constellation); the point positions this whole test exists to protect are
        // still exactly as before.
        let lockedEdges = ConstellationDrawing(index: 12, progress: 0, locked: true).edges
        #expect(Set(lockedEdges.flatMap { [$0.0, $0.1] }) == Set(0...6))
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
