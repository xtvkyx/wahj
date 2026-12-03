//
//  PerformanceProbeTests.swift
//  WahjTests
//
//  How long the main thread is busy preparing a full set of reminder notifications
//  (pictures included), the work done after every habit change.
//

import Foundation
import Testing
@testable import Wahj

@MainActor
struct PerformanceProbeTests {
    @Test func preparingSixtyReminderPicturesIsQuick() {
        let items = (0..<60).map { index in
            NotificationItem(id: "probe.\(index)", kind: index % 3 == 0 ? .evening : .reminder,
                             date: .now.addingTimeInterval(Double(index) * 3600),
                             title: "Probe", body: "Probe")
        }
        let start = Date.now
        let attachments = items.compactMap(NujaimaNotifications.attachment(for:))
        let seconds = Date.now.timeIntervalSince(start)
        print("PERF: 60 reminder pictures took \(String(format: "%.3f", seconds)) s on the main thread")
        #expect(attachments.count == 60)
        #expect(seconds < 0.5)
    }
}
