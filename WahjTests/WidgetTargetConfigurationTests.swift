//
//  WidgetTargetConfigurationTests.swift
//  WahjTests
//
//  2026-12-24: WahjWidgetExtension didn't appear in the iOS widget gallery on a real device
//  (iOS 26.6.1) because its IPHONEOS_DEPLOYMENT_TARGET was left at the Xcode-template default
//  (27.0) instead of matching the host app's (17.0) — a widget extension's deployment target
//  must never exceed its host app's, or iOS silently refuses to register it for any device
//  below that version, while the host app itself still installs fine. Source-scan, not
//  behavioral: Xcode project/build-setting configuration isn't something a unit test can read
//  from the running app.
//

import Foundation
import Testing

struct WidgetTargetConfigurationTests {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // No target's deployment target should sit above what the project actually supports
    // (17.0, Wahj's own IPHONEOS_DEPLOYMENT_TARGET) — a future new target (another widget,
    // an intents extension, etc.) defaulting to the Xcode version's own latest SDK instead of
    // the host app's minimum would reproduce exactly this bug.
    @Test func noTargetRequiresANewerIOSThanTheHostApp() throws {
        let project = try source("Wahj.xcodeproj/project.xcproj")
        #expect(!project.contains("\"IPHONEOS_DEPLOYMENT_TARGET\": \"27.0\""),
                "a target's iOS deployment target is higher than Wahj's own (17.0) — it would silently fail to appear/install on any device below that version")
    }
}
