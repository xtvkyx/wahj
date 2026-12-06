//
//  SimultaneousOnboardingTests.swift
//  WahjTests
//
//  Two devices of the same Apple ID both start onboarding before either has the other's
//  profile (both provisional). Each device has its own store; records are delivered by hand
//  like iCloud would. Both must end with the same values, and further syncing must not
//  rewrite anything (no endless overwrite cycle). In-memory only, never iCloud.
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct SimultaneousOnboardingTests {
    private let owner = "test-owner"

    @MainActor private final class Device {
        let container: ModelContainer
        let store: PersonalStore
        let defaults = UserDefaults(suiteName: "wahj.tests.sim.\(UUID().uuidString)")!
        let settings = UserDefaults(suiteName: "wahj.tests.sim.\(UUID().uuidString)")!
        var copyOfOther: PersistentIdentifier?      // the other device's record as delivered here
        init(owner: String) throws {
            let config = ModelConfiguration("sim-\(UUID().uuidString)", schema: PersonalStore.schema,
                                            isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            container = try ModelContainer(for: PersonalStore.schema, configurations: config)
            store = PersonalStore(owner: owner, container: container)
        }

        var ownRecordID: PersistentIdentifier? {
            settings.data(forKey: "profile.own.test-owner")
                .flatMap { try? JSONDecoder().decode(PersistentIdentifier.self, from: $0) }
        }

        func ownRecord() throws -> StoredProfile? {
            guard let id = ownRecordID else { return nil }
            return try ModelContext(container).fetch(FetchDescriptor<StoredProfile>())
                .first { $0.persistentModelID == id }
        }

        func onboard(name: String, star: Int) {
            store.beginProvisionalProfile(since: .now.addingTimeInterval(-30), settings: settings)
            defaults.set(name, forKey: "displayName")
            defaults.set(true, forKey: "hasCompletedOnboarding")
            defaults.set(star, forKey: "selectedStarIndex")
            store.saveProfile(from: defaults, settings: settings)
        }

        // What the app does when iCloud changes arrive: apply, then save (the UserDefaults
        // change that applying causes triggers a save).
        func sync() {
            store.applyProfile(to: defaults, settings: settings)
            store.saveProfile(from: defaults, settings: settings)
        }

        func fingerprint() throws -> [String] {
            try ModelContext(container).fetch(FetchDescriptor<StoredProfile>())
                .map { "\($0.displayName)|\($0.selectedStarIndex)|\($0.updatedAt.timeIntervalSince1970)" }
                .sorted()
        }
    }

    // iCloud delivers `from`'s own record to `to` (replacing the previous copy of it).
    private func deliver(_ from: Device, to: Device) throws {
        guard let source = try from.ownRecord() else { return }
        let context = ModelContext(to.container)
        if let old = to.copyOfOther,
           let previous = try context.fetch(FetchDescriptor<StoredProfile>()).first(where: { $0.persistentModelID == old }) {
            context.delete(previous)
        }
        let copy = StoredProfile(owner: owner)
        copy.displayName = source.displayName
        copy.selectedStarIndex = source.selectedStarIndex
        copy.hasCompletedOnboarding = source.hasCompletedOnboarding
        copy.celebrated = source.celebrated
        copy.appearance = source.appearance
        copy.colorTheme = source.colorTheme
        copy.updatedAt = source.updatedAt
        context.insert(copy)
        try context.save()
        to.copyOfOther = copy.persistentModelID
    }

    private func roundTrip(_ a: Device, _ b: Device) throws {
        try deliver(a, to: b); b.sync()
        try deliver(b, to: a); a.sync()
    }

    @Test func bothDevicesConvergeAndStopRewriting() throws {
        let a = try Device(owner: owner), b = try Device(owner: owner)
        a.onboard(name: "Amal", star: 1)
        b.onboard(name: "Badr", star: 4)

        // Both records cross before either device sees the other's.
        try deliver(a, to: b)
        try deliver(b, to: a)
        a.sync()
        b.sync()

        // Keep syncing until nothing changes (iCloud keeps delivering the latest records).
        var previous: [[String]] = []
        for _ in 0..<5 {
            try roundTrip(a, b)
            let now = [try a.fingerprint(), try b.fingerprint()]
            if now == previous { break }
            previous = now
        }

        // Same values on both devices.
        #expect(a.defaults.string(forKey: "displayName") == b.defaults.string(forKey: "displayName"))
        #expect(a.defaults.integer(forKey: "selectedStarIndex") == b.defaults.integer(forKey: "selectedStarIndex"))
        #expect(["Amal", "Badr"].contains(a.defaults.string(forKey: "displayName") ?? ""))
        // Neither device is provisional any more.
        #expect(!a.store.isProvisional(settings: a.settings) && !b.store.isProvisional(settings: b.settings))

        // Settled: more rounds write nothing (no overwrite cycle).
        let settledA = try a.fingerprint(), settledB = try b.fingerprint()
        try roundTrip(a, b)
        try roundTrip(a, b)
        #expect(try a.fingerprint() == settledA)
        #expect(try b.fingerprint() == settledB)
        // Nothing deleted: each device still holds its own record and the other's copy.
        #expect(settledA.count == 2 && settledB.count == 2)
    }
}
