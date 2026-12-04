//
//  MeteorLaneTests.swift
//  WahjTests
//
//  The meteor crosses only through each screen's approved lane, mirrored in Arabic where the
//  screen is mirrored, with a trail short enough to stay inside the lane.
//

import CoreGraphics
import Testing
@testable import Wahj

struct MeteorLaneTests {
    @Test func englishUsesTheLaneAsSet() {
        let path = MeteorLane.home.path(rightToLeft: false)
        #expect(path.from == CGPoint(x: 0.93, y: 0.175))
        #expect(path.to == CGPoint(x: 0.55, y: 0.205))
    }

    @Test func arabicMirrorsLeftAndRight() {
        let path = MeteorLane.myHabits.path(rightToLeft: true)
        #expect(abs(path.from.x - 0.16) < 0.0001)
        #expect(abs(path.to.x - 0.48) < 0.0001)
        #expect(path.from.y == MeteorLane.myHabits.from.y)
        #expect(path.to.y == MeteorLane.myHabits.to.y)
    }

    @Test func onboardingLaneIsNeverMirrored() {
        let lane = MeteorLane.onboardingLook
        #expect(lane.path(rightToLeft: true).from == lane.from)
        #expect(lane.path(rightToLeft: true).to == lane.to)
    }

    @Test func everyLaneStaysOnScreen() {
        for lane in [MeteorLane.home, .myHabits, .friendsStart, .onboardingLook] {
            for rtl in [false, true] {
                let path = lane.path(rightToLeft: rtl)
                for point in [path.from, path.to] {
                    #expect((0...1).contains(point.x) && (0...1).contains(point.y))
                }
            }
        }
    }

    @Test func trailNeverLongerThanMostOfTheLane() {
        let short = ShootingStar.trailLength(from: .zero, to: CGPoint(x: 100, y: 0))
        #expect(short == 60)
        let long = ShootingStar.trailLength(from: .zero, to: CGPoint(x: 1000, y: 0))
        #expect(long == 150)            // the usual longest trail
    }
}
