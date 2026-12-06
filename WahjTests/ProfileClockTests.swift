//
//  ProfileClockTests.swift
//  WahjTests
//
//  Profile times come from a per-device hybrid logical clock (ProfileClock): a change made
//  after seeing a value is ordered after it even when the devices' clocks disagree. Concurrent
//  changes that never saw each other stay ambiguous (not tested as "correct" here).
//

import Foundation
import SwiftData
import Testing
@testable import Wahj

@MainActor
struct ProfileClockTests {
    private let owner = "test-owner"

    private func suite() -> UserDefaults {
        UserDefaults(suiteName: "wahj.tests.clock.\(UUID().uuidString)")!
    }

    private func container() throws -> ModelContainer {
        let config = ModelConfiguration("clock-\(UUID().uuidString)", schema: PersonalStore.schema,
                                        isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(for: PersonalStore.schema, configurations: config)
    }

    // MARK: The clock

    @Test func timesAreStrictlyIncreasingEvenWithTheSameWallClock() {
        let settings = suite()
        let wall = Date(timeIntervalSince1970: 1_800_000_000)
        let first = ProfileClock.tick(settings: settings, now: wall)
        let second = ProfileClock.tick(settings: settings, now: wall)
        let third = ProfileClock.tick(settings: settings, now: wall.addingTimeInterval(-3600))   // clock went back
        #expect(first < second && second < third)
        #expect(ProfileClock.milliseconds(second) - ProfileClock.milliseconds(first) == 1)
    }

    @Test func aTimeIsAlwaysLaterThanWhatWasSeen() {
        let settings = suite()
        let wall = Date(timeIntervalSince1970: 1_800_000_000)
        let seen = wall.addingTimeInterval(3600)                        // from a device 1 h ahead
        ProfileClock.observe(seen, settings: settings)
        #expect(ProfileClock.tick(settings: settings, now: wall) > seen)
        // Also when only passed in, not observed before.
        #expect(ProfileClock.tick(after: seen.addingTimeInterval(10), settings: suite(), now: wall)
                > seen.addingTimeInterval(10))
    }

    @Test func equalTimesAreNeverProduced() {
        let settings = suite()
        let wall = Date(timeIntervalSince1970: 1_800_000_000)
        let times = (0..<50).map { _ in ProfileClock.tick(settings: settings, now: wall) }
        #expect(Set(times).count == times.count)
        #expect(times == times.sorted())
    }

    @Test func millisecondsRoundTrip() {
        let date = ProfileClock.date(1_800_000_000_123)
        #expect(ProfileClock.milliseconds(date) == 1_800_000_000_123)
    }

    @Test func theClockSurvivesARelaunch() {
        let name = "wahj.tests.clock.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let wall = Date(timeIntervalSince1970: 1_800_000_000)
        let before = ProfileClock.tick(settings: UserDefaults(suiteName: name)!, now: wall.addingTimeInterval(600))
        // A new UserDefaults for the same storage, as after relaunching; the wall clock is earlier.
        let relaunched = UserDefaults(suiteName: name)!
        #expect(ProfileClock.current(settings: relaunched) == before)
        #expect(ProfileClock.tick(settings: relaunched, now: wall) > before)
    }

    // MARK: Profiles under clock skew

    @Test func aLaterEditWinsOverAnOlderOneFromADeviceWhoseClockIsAhead() throws {
        let shared = try container()
        let real = Date.now
        // Device A's clock is one hour ahead; it renames to "Old" first.
        let a = PersonalStore(owner: owner, container: shared), aDefaults = suite(), aSettings = suite()
        a.now = { real.addingTimeInterval(3600) }
        aDefaults.set("Old", forKey: "displayName")
        aDefaults.set(true, forKey: "hasCompletedOnboarding")
        a.saveProfile(from: aDefaults, settings: aSettings)

        // Device B (correct clock) receives it, then the person renames to "New" (genuinely later).
        let b = PersonalStore(owner: owner, container: shared), bDefaults = suite(), bSettings = suite()
        b.now = { real.addingTimeInterval(60) }
        b.applyProfile(to: bDefaults, settings: bSettings)
        #expect(bDefaults.string(forKey: "displayName") == "Old")
        bDefaults.set("New", forKey: "displayName")
        b.saveProfile(from: bDefaults, settings: bSettings)

        // Everywhere: "New".
        let check = suite()
        PersonalStore(owner: owner, container: shared).applyProfile(to: check, settings: suite())
        #expect(check.string(forKey: "displayName") == "New")
        a.applyProfile(to: aDefaults, settings: aSettings)
        #expect(aDefaults.string(forKey: "displayName") == "New")
    }

    @Test func aDeviceWhoseClockIsBehindKeepsItsNewChoiceAfterARemoteUpdate() throws {
        let shared = try container()
        let real = Date.now
        // Device A (correct clock) sets Navy.
        let a = PersonalStore(owner: owner, container: shared), aDefaults = suite(), aSettings = suite()
        a.now = { real }
        aDefaults.set(true, forKey: "hasCompletedOnboarding")
        aSettings.set("navy", forKey: ColorTheme.storageKey)
        a.saveProfile(from: aDefaults, settings: aSettings)

        // Device B's clock is one hour behind. It receives Navy, then the person picks Purple.
        let b = PersonalStore(owner: owner, container: shared), bDefaults = suite(), bSettings = suite()
        let behind = real.addingTimeInterval(-3600)
        b.now = { behind }
        b.applyProfile(to: bDefaults, settings: bSettings)
        #expect(bSettings.string(forKey: ColorTheme.storageKey) == "navy")
        bSettings.set("purple", forKey: ColorTheme.storageKey)
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: bSettings, now: behind)

        // Another reload before B's save must not put Navy back.
        b.applyProfile(to: bDefaults, settings: bSettings)
        #expect(bSettings.string(forKey: ColorTheme.storageKey) == "purple")
        // B saves; A gets Purple.
        b.saveProfile(from: bDefaults, settings: bSettings)
        a.applyProfile(to: aDefaults, settings: aSettings)
        #expect(aSettings.string(forKey: ColorTheme.storageKey) == "purple")
    }

    @Test func aLookChoiceIsOrderedAfterTheProfileItFollows() throws {
        let shared = try container()
        let real = Date.now
        // A profile stamped far in the future (a device whose clock is a day ahead).
        let ahead = PersonalStore(owner: owner, container: shared)
        ahead.now = { real.addingTimeInterval(86_400) }
        let aheadSettings = suite()
        aheadSettings.set("navy", forKey: ColorTheme.storageKey)
        let aheadDefaults = suite()
        aheadDefaults.set(true, forKey: "hasCompletedOnboarding")
        ahead.saveProfile(from: aheadDefaults, settings: aheadSettings)

        let settings = suite()
        PersonalStore(owner: owner, container: shared).applyProfile(to: suite(), settings: settings)
        settings.set("purple", forKey: ColorTheme.storageKey)
        PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: "purple", settings: settings, now: real)
        let choice = try #require(settings.object(forKey: PersonalStore.choiceKey(ColorTheme.storageKey)) as? Date)
        #expect(choice > real.addingTimeInterval(86_400))
    }
}
