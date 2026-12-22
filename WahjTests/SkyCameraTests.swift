//
//  SkyCameraTests.swift
//  WahjTests
//
//  Pure-math coverage for Lamis/SkyCamera.swift — the pinch-zoom/pan logic shared between
//  My Sky and Friends Orbit. No CloudKit, no simulator: these are the same formulas My Sky's
//  own private `camera(in:)`/`panLimit`/`softClamp`/`focus(on:skySize:)` use, just extracted
//  so they can be verified without a device or a populated sky.
//

import CoreGraphics
import Foundation
import Testing
@testable import Wahj

struct SkyCameraTests {
    private let zoomRange: ClosedRange<CGFloat> = 1...1.8
    private let maxPan: CGFloat = 70
    private let size = CGSize(width: 390, height: 700)

    // At rest (no pinch, no drag, zoom 1, pan zero) the camera is the identity transform —
    // nothing should appear to move or scale before the person touches anything.
    @Test func restingCameraIsIdentity() {
        let cam = SkyCamera.transform(zoom: 1, pinchScale: 1, pan: .zero, pinchAnchor: .zero,
                                       drag: .zero, maxPan: maxPan, zoomRange: zoomRange, size: size)
        #expect(cam.scale == 1)
        #expect(cam.offset == .zero)
    }

    // A live pinch multiplies the committed zoom by the gesture's own magnification.
    @Test func pinchScalesOnTopOfCommittedZoom() {
        let cam = SkyCamera.transform(zoom: 1.2, pinchScale: 1.1, pan: .zero, pinchAnchor: .zero,
                                       drag: .zero, maxPan: maxPan, zoomRange: zoomRange, size: size)
        #expect(abs(cam.scale - 1.32) < 0.0001)
    }

    // Zooming out below 1x or in beyond 1.8x is softened (elastic), never hard-clipped mid-gesture,
    // and never reports a scale outside a small resistance margin past the range.
    @Test func softClampResistsBeyondTheRangeInsteadOfCutting() {
        #expect(SkyCamera.softClamp(0.7, zoomRange) > zoomRange.lowerBound - 0.1)
        #expect(SkyCamera.softClamp(0.7, zoomRange) < zoomRange.lowerBound)
        #expect(SkyCamera.softClamp(2.2, zoomRange) > zoomRange.upperBound)
        #expect(SkyCamera.softClamp(2.2, zoomRange) < zoomRange.upperBound + 0.2)
        // Comfortably inside the range: untouched.
        #expect(SkyCamera.softClamp(1.4, zoomRange) == 1.4)
    }

    // More pan room is allowed the further zoomed in the camera is — matches My Sky's own
    // `panLimit`, which is what keeps a zoomed-in sky from running out of room to explore.
    @Test func panLimitGrowsWithZoom() {
        let atRest = SkyCamera.panLimit(maxPan: maxPan, scale: 1, size: size)
        let zoomedIn = SkyCamera.panLimit(maxPan: maxPan, scale: 1.8, size: size)
        #expect(atRest.width == maxPan)
        #expect(zoomedIn.width > atRest.width)
    }

    // Focusing on the sky's own center at the current zoom needs no pan at all — a star already
    // in the middle shouldn't cause any camera jump when selected.
    @Test func focusingOnTheCenterNeedsNoPan() {
        var zoom: CGFloat = 1
        var pan: CGSize = .zero
        SkyCamera.focus(on: CGPoint(x: size.width / 2, y: size.height / 2), skySize: size,
                         maxPan: maxPan, zoomRange: zoomRange, targetZoom: 1.25, zoom: &zoom, pan: &pan)
        #expect(zoom == 1.25)
        #expect(abs(pan.width) < 0.0001)
        #expect(abs(pan.height) < 0.0001)
    }

    // Focusing on a point to one side pans the opposite way, bringing it toward the center —
    // this is the actual math behind "selecting a star moves the camera to it."
    @Test func focusingOnAnOffCenterPointPansTowardIt() {
        var zoom: CGFloat = 1
        var pan: CGSize = .zero
        let off = CGPoint(x: size.width * 0.8, y: size.height * 0.5)
        SkyCamera.focus(on: off, skySize: size, maxPan: maxPan, zoomRange: zoomRange,
                         targetZoom: 1.25, zoom: &zoom, pan: &pan)
        // The point is to the right of center, so the camera must pan left (negative) to bring
        // it toward the middle.
        #expect(pan.width < 0)
    }

    // `targetZoom` is clamped into the allowed range — a caller can never accidentally push the
    // camera past what pinch-zoom itself allows.
    @Test func focusClampsTargetZoomToRange() {
        var zoom: CGFloat = 1
        var pan: CGSize = .zero
        SkyCamera.focus(on: .zero, skySize: size, maxPan: maxPan, zoomRange: zoomRange,
                         targetZoom: 5, zoom: &zoom, pan: &pan)
        #expect(zoom == zoomRange.upperBound)
    }

    // The pan focus() computes never exceeds what panLimit allows at that zoom, however far
    // off-center the point is — the camera settles at the edge, it doesn't overshoot.
    @Test func focusNeverExceedsThePanLimit() {
        var zoom: CGFloat = 1
        var pan: CGSize = .zero
        let farOff = CGPoint(x: size.width * 50, y: size.height * 50)
        SkyCamera.focus(on: farOff, skySize: size, maxPan: maxPan, zoomRange: zoomRange,
                         targetZoom: 1.25, zoom: &zoom, pan: &pan)
        let limit = SkyCamera.panLimit(maxPan: maxPan, scale: 1.25, size: size)
        #expect(abs(pan.width) <= limit.width)
        #expect(abs(pan.height) <= limit.height)
    }
}
