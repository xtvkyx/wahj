import Foundation

// Checking the device's iCloud account for Friends (ContentView). If iCloud can't tell at launch
// (offline, iCloud still starting), Friends used to stay off for the whole session: nothing checked
// again, and iOS only reports a change when the account itself changes. Now, while Friends isn't
// connected and the answer is "unknown", it checks again when Wahj comes back to the front and on a
// timer that waits longer each time, and stops as soon as the answer is known.
// Only one check runs at a time; a check asked for meanwhile runs once right after it.
@MainActor
final class FriendsAccountCheck {
    typealias Result = AppIdentity.ICloudAccount

    // The waits between checks while the answer stays unknown (then every 5 minutes).
    static let retryDelays: [Duration] = [.seconds(15), .seconds(30), .seconds(60), .seconds(120), .seconds(300)]

    static func retryDelay(afterFailures failures: Int) -> Duration {
        retryDelays[min(max(failures, 0), retryDelays.count - 1)]
    }

    private let lookup: () async -> Result
    private let begin: () -> Void
    private let finish: (Result) -> Void
    private let isConnected: () -> Bool
    private let sleep: (Duration) async throws -> Void

    private var isRunning = false
    private var runAgain = false
    private var failures = 0
    private var retryTask: Task<Void, Never>?
    // True while the answer is unknown and Friends isn't connected (retries are scheduled).
    private(set) var isWaitingForAccount = false

    // `isConnected`: Friends already has an account. Then an unknown answer keeps Friends as they
    // are and nothing is retried, as before.
    init(lookup: @escaping () async -> Result,
         begin: @escaping () -> Void,
         finish: @escaping (Result) -> Void,
         isConnected: @escaping () -> Bool,
         sleep: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) }) {
        self.lookup = lookup
        self.begin = begin
        self.finish = finish
        self.isConnected = isConnected
        self.sleep = sleep
    }

    func check() async {
        guard !isRunning else { runAgain = true; return }
        isRunning = true
        repeat {
            runAgain = false
            begin()
            let result = await lookup()
            finish(result)
            handle(result)
        } while runAgain
        isRunning = false
    }

    // Wahj came back to the front: check now instead of waiting for the timer.
    func appBecameActive() {
        guard isWaitingForAccount else { return }
        retryTask?.cancel(); retryTask = nil
        Task { await check() }
    }

    // Signed out of Wahj: no more checks for this session.
    func stop() {
        retryTask?.cancel(); retryTask = nil
        isWaitingForAccount = false
        failures = 0
    }

    private func handle(_ result: Result) {
        retryTask?.cancel(); retryTask = nil
        guard result == .unknown, !isConnected() else {
            isWaitingForAccount = false
            failures = 0
            return
        }
        isWaitingForAccount = true
        let delay = Self.retryDelay(afterFailures: failures)
        failures += 1
        retryTask = Task { [weak self, sleep] in
            do { try await sleep(delay) } catch { return }
            guard let self, !Task.isCancelled else { return }
            self.retryTask = nil
            await self.check()
        }
    }
}
