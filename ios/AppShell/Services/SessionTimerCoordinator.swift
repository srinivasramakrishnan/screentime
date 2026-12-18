import CoreDesignSystem
import Foundation

/// Discrete child-observed session phase only (ZERO `remaining: TimeInterval` on `@Observable` state -> 0 per-second redraws).
public enum SessionTimerState: Equatable, Sendable {
    case off
    case active
    case windingDown
    case sessionEnded
}

/// Shell-owned, offline-resilient session timer coordinator (ADR-003).
/// Uses at most 2 cancellable one-shot transitions (`T - 120s` and `T = 0`) + re-evaluation on launch and foreground return.
@MainActor
@Observable
public final class SessionTimerCoordinator {
    public enum Keys {
        public static let endEpochSeconds = "shell.sessionTimer.endEpochSeconds"
        public static let isLockedByTimer = "shell.sessionTimer.isLockedByTimer"
        public static let windDownEnabled = "shell.sessionTimer.windDownEnabled"
    }

    public static let windDownThresholdSeconds: TimeInterval = CalmSessionBoundaryTokens.windDownTriggerSeconds

    /// Discrete phase observed by child-facing views. Mutated ONLY on phase boundary transitions.
    public private(set) var state: SessionTimerState = .off

    /// Parent preference for the subtle `T - 2m` sleepy moon cue (enabled by default).
    public private(set) var windDownEnabled: Bool

    /// Number of state transitions emitted (useful for verifying zero per-second mutations in tests).
    @ObservationIgnored public private(set) var stateTransitionCount = 0

    @ObservationIgnored public var onSessionEnded: (() -> Void)?
    @ObservationIgnored public var onSessionUnlocked: (() -> Void)?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let clock: @Sendable () -> Date
    @ObservationIgnored private var windDownTask: Task<Void, Never>?
    @ObservationIgnored private var expirationTask: Task<Void, Never>?

    public init(
        userDefaults: UserDefaults = .standard,
        clock: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.defaults = userDefaults
        self.clock = clock

        if userDefaults.object(forKey: Keys.windDownEnabled) == nil {
            self.windDownEnabled = true
            userDefaults.set(true, forKey: Keys.windDownEnabled)
        } else {
            self.windDownEnabled = userDefaults.bool(forKey: Keys.windDownEnabled)
        }

        evaluateNow()
    }

    deinit {
        windDownTask?.cancel()
        expirationTask?.cancel()
    }

    /// Persisted UTC expiration instant (seconds since 1970).
    public var endEpochSeconds: Double? {
        guard defaults.object(forKey: Keys.endEpochSeconds) != nil else { return nil }
        return defaults.double(forKey: Keys.endEpochSeconds)
    }

    public var isLockedByTimer: Bool {
        defaults.bool(forKey: Keys.isLockedByTimer)
    }

    /// Computes remaining seconds strictly on demand (ONLY for the open Parent Panel).
    public func remainingTime(at referenceDate: Date? = nil) -> TimeInterval? {
        if isLockedByTimer { return 0 }
        guard let endEpoch = endEpochSeconds else { return nil }
        let now = (referenceDate ?? clock()).timeIntervalSince1970
        return max(0, endEpoch - now)
    }

    /// Starts a new session timer for `minutes` (1...60) from current UTC epoch.
    public func start(minutes: Int) {
        let clampedMinutes = min(max(minutes, 1), 60)
        let wasLocked = state == .sessionEnded || isLockedByTimer
        let targetEpoch = clock().timeIntervalSince1970 + TimeInterval(clampedMinutes * 60)
        defaults.set(targetEpoch, forKey: Keys.endEpochSeconds)
        defaults.set(false, forKey: Keys.isLockedByTimer)
        evaluateNow()
        if wasLocked && state != .sessionEnded {
            onSessionUnlocked?()
        }
    }

    /// Extends the current session (or starts from now if already locked/off) by `minutes`.
    public func extend(minutes: Int) {
        let additional = TimeInterval(max(1, minutes) * 60)
        let now = clock().timeIntervalSince1970
        let wasLocked = state == .sessionEnded || isLockedByTimer
        let baseEpoch: Double
        if let existing = endEpochSeconds, existing > now, !isLockedByTimer {
            baseEpoch = existing
        } else {
            baseEpoch = now
        }
        defaults.set(baseEpoch + additional, forKey: Keys.endEpochSeconds)
        defaults.set(false, forKey: Keys.isLockedByTimer)
        evaluateNow()
        if wasLocked && state != .sessionEnded {
            onSessionUnlocked?()
        }
    }

    /// Turns off the timer and clears any active lockout latch.
    public func resetAndTurnOff() {
        let wasLocked = state == .sessionEnded || isLockedByTimer
        cancelScheduledTasks()
        defaults.removeObject(forKey: Keys.endEpochSeconds)
        defaults.set(false, forKey: Keys.isLockedByTimer)
        transition(to: .off)
        if wasLocked {
            onSessionUnlocked?()
        }
    }

    public func setWindDownEnabled(_ enabled: Bool) {
        windDownEnabled = enabled
        defaults.set(enabled, forKey: Keys.windDownEnabled)
        evaluateNow()
    }

    #if DEBUG
    /// Forces the blocker state immediately (used for deterministic UI testing).
    public func forceSessionEndedForTesting() {
        cancelScheduledTasks()
        defaults.set(true, forKey: Keys.isLockedByTimer)
        defaults.set(clock().timeIntervalSince1970 - 1, forKey: Keys.endEpochSeconds)
        transition(to: .sessionEnded)
    }
    #endif

    /// Re-evaluates against UTC `Date.timeIntervalSince1970` on launch, foreground return, or boundary fire.
    public func evaluateNow() {
        cancelScheduledTasks()

        if isLockedByTimer {
            let previous = state
            transition(to: .sessionEnded)
            if previous != .sessionEnded {
                onSessionEnded?()
            }
            return
        }

        guard let endEpoch = endEpochSeconds else {
            transition(to: .off)
            return
        }

        let now = clock().timeIntervalSince1970
        let remaining = endEpoch - now

        if remaining <= 0 {
            defaults.set(true, forKey: Keys.isLockedByTimer)
            let previous = state
            transition(to: .sessionEnded)
            if previous != .sessionEnded {
                onSessionEnded?()
            }
            return
        }

        if windDownEnabled && remaining <= Self.windDownThresholdSeconds {
            transition(to: .windingDown)
            scheduleExpirationOneShot(delay: remaining)
        } else {
            transition(to: .active)
            if windDownEnabled {
                let windDownDelay = remaining - Self.windDownThresholdSeconds
                scheduleWindDownOneShot(delay: windDownDelay)
            }
            scheduleExpirationOneShot(delay: remaining)
        }
    }

    private func transition(to newState: SessionTimerState) {
        guard state != newState else { return }
        state = newState
        stateTransitionCount += 1
    }

    private func scheduleWindDownOneShot(delay: TimeInterval) {
        guard delay > 0 else { return }
        let delayNs = UInt64(min(delay, 86_400) * 1_000_000_000)
        windDownTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: delayNs)
            guard !Task.isCancelled else { return }
            self?.evaluateNow()
        }
    }

    private func scheduleExpirationOneShot(delay: TimeInterval) {
        guard delay > 0 else { return }
        let delayNs = UInt64(min(delay, 86_400) * 1_000_000_000)
        expirationTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: delayNs)
            guard !Task.isCancelled else { return }
            self?.evaluateNow()
        }
    }

    private func cancelScheduledTasks() {
        windDownTask?.cancel()
        windDownTask = nil
        expirationTask?.cancel()
        expirationTask = nil
    }
}
