import SwiftUI

// Sky navigation camera (pinch-to-zoom + pan), extracted from My Sky's own implementation
// (Lujain/MySkyView.swift: the private `Camera` struct, `camera(in:)`, `panLimit`, `softClamp`,
// the `SimultaneousGesture(DragGesture...MagnifyGesture...)` block, and `focus(on:skySize:)`)
// so Friends Orbit can reuse the exact same navigation behavior and feel without pulling in any
// of My Sky's own state or personal-habit data — this file only knows sky geometry (zoom, pan,
// gesture math), nothing about what's actually drawn inside a sky. My Sky itself is untouched;
// it keeps its own private copy of this logic exactly as before.
enum SkyCamera {
    struct Transform {
        var scale: CGFloat
        var offset: CGSize
    }

    // How far the sky can move: a little at 1x, up to the zoomed edges when zoomed in
    // (Lujain/MySkyView.swift's own `panLimit`).
    static func panLimit(maxPan: CGFloat, scale: CGFloat, size: CGSize) -> CGSize {
        CGSize(width: maxPan + size.width / 2 * (scale - 1),
               height: maxPan + size.height / 2 * (scale - 1))
    }

    // Soft resistance past the range while a gesture is active; springs back on release
    // (Lujain/MySkyView.swift's own `softClamp`).
    static func softClamp(_ value: CGFloat, _ range: ClosedRange<CGFloat>) -> CGFloat {
        if value < range.lowerBound { return range.lowerBound - (range.lowerBound - value) * 0.3 }
        if value > range.upperBound { return range.upperBound + (value - range.upperBound) * 0.3 }
        return value
    }

    // One camera for the whole sky: everything drawn in it shares the same zoom and offset, so
    // the sky moves as one space. The offset is in screen points (applied after the zoom), so
    // dragging follows the finger 1:1, and a pinch zooms around the fingers
    // (Lujain/MySkyView.swift's own `camera(in:)`).
    static func transform(zoom: CGFloat, pinchScale: CGFloat, pan: CGSize, pinchAnchor: CGSize,
                           drag: CGSize, maxPan: CGFloat, zoomRange: ClosedRange<CGFloat>,
                           size: CGSize) -> Transform {
        let raw = zoom * pinchScale
        let scale = softClamp(raw, zoomRange)
        let m = scale / zoom
        let x = pan.width * m + pinchAnchor.width * (1 - m) + drag.width
        let y = pan.height * m + pinchAnchor.height * (1 - m) + drag.height
        let limit = panLimit(maxPan: maxPan, scale: scale, size: size)
        return Transform(scale: scale,
                          offset: CGSize(width: softClamp(x, -limit.width...limit.width),
                                         height: softClamp(y, -limit.height...limit.height)))
    }

    // Moves the camera so a point of the sky comes toward `bringingTo` (the sky's own center by
    // default — My Sky's own `focus(on:skySize:)` always brings a point to dead center) at
    // `targetZoom`, within the usual limits. Generalized with an explicit destination so a caller
    // that needs the focused point to land somewhere other than dead center — like Friends Orbit
    // selecting a star, which must stay clear of the information panel docked at the bottom of
    // the screen — can ask for that directly, instead of centering and then fighting the panel's
    // overlap afterwards. Synchronous, immediate — wrap the call in `withAnimation` to animate it,
    // same as My Sky does.
    static func focus(on point: CGPoint, bringingTo target: CGPoint? = nil, skySize: CGSize,
                       maxPan: CGFloat, zoomRange: ClosedRange<CGFloat>, targetZoom: CGFloat,
                       zoom: inout CGFloat, pan: inout CGSize) {
        let scale = min(max(targetZoom, zoomRange.lowerBound), zoomRange.upperBound)
        let limit = panLimit(maxPan: maxPan, scale: scale, size: skySize)
        let destination = target ?? CGPoint(x: skySize.width / 2, y: skySize.height / 2)
        let skyCenter = CGPoint(x: skySize.width / 2, y: skySize.height / 2)
        let offset = CGSize(width: (destination.x - skyCenter.x) - (point.x - skyCenter.x) * scale,
                             height: (destination.y - skyCenter.y) - (point.y - skyCenter.y) * scale)
        zoom = scale
        pan = CGSize(width: min(max(offset.width, -limit.width), limit.width),
                     height: min(max(offset.height, -limit.height), limit.height))
    }
}

extension View {
    // The same drag/pinch handling and spring constants as My Sky's own gesture block
    // (Lujain/MySkyView.swift:279-317), parametrized so it isn't tied to My Sky's own state.
    // `minimumDistance: 8` on the drag means a plain tap on a star never starts a pan.
    func skyNavigationGesture(
        size: CGSize,
        zoom: Binding<CGFloat>,
        pan: Binding<CGSize>,
        drag: GestureState<CGSize>,
        pinch: GestureState<(scale: CGFloat, anchor: CGSize)>,
        maxPan: CGFloat,
        zoomRange: ClosedRange<CGFloat>,
        reduceMotion: Bool
    ) -> some View {
        gesture(
            SimultaneousGesture(
                DragGesture(minimumDistance: 8)
                    .updating(drag) { value, state, _ in state = value.translation }
                    .onEnded { value in
                        let scale = SkyCamera.softClamp(zoom.wrappedValue, zoomRange)
                        let m = scale / zoom.wrappedValue
                        let shown = SkyCamera.panLimit(maxPan: maxPan, scale: scale, size: size)
                        let limit = CGSize(width: shown.width / m, height: shown.height / m)
                        withAnimation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.15)) {
                            pan.wrappedValue = CGSize(
                                width: min(max(pan.wrappedValue.width + value.translation.width / m, -limit.width), limit.width),
                                height: min(max(pan.wrappedValue.height + value.translation.height / m, -limit.height), limit.height))
                        }
                    },
                MagnifyGesture()
                    .updating(pinch) { value, state, _ in
                        state = (value.magnification,
                                 CGSize(width: (value.startAnchor.x - 0.5) * size.width,
                                        height: (value.startAnchor.y - 0.5) * size.height))
                    }
                    .onEnded { value in
                        let anchor = CGSize(width: (value.startAnchor.x - 0.5) * size.width,
                                             height: (value.startAnchor.y - 0.5) * size.height)
                        let newZoom = min(max(zoom.wrappedValue * value.magnification, zoomRange.lowerBound), zoomRange.upperBound)
                        let m = newZoom / zoom.wrappedValue
                        let limit = SkyCamera.panLimit(maxPan: maxPan, scale: newZoom, size: size)
                        withAnimation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.15)) {
                            zoom.wrappedValue = newZoom
                            pan.wrappedValue = CGSize(
                                width: min(max(pan.wrappedValue.width * m + anchor.width * (1 - m), -limit.width), limit.width),
                                height: min(max(pan.wrappedValue.height * m + anchor.height * (1 - m), -limit.height), limit.height))
                        }
                    }
            )
        )
    }
}
