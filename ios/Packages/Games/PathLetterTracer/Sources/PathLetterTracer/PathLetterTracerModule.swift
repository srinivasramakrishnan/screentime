import CoreDesignSystem
import CoreGraphics
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Path & Letter Tracer (`path-letter-tracer`).
/// A calm garden tracing toybox where toddlers guide a friendly bee, snail, or ladybug
/// along wide dotted paths and big rounded letters to bloom a flower or leaf—pausing softly
/// wherever their finger lifts.
public struct PathLetterTracerModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "path-letter-tracer",
        title: "Path Tracer",
        accessibilityLabel: "Path & Letter Tracer",
        parentDescription: "A calm garden tracing toybox where toddlers guide a friendly bee, snail, or ladybug along wide dotted paths and big rounded letters to bloom a flower or leaf—pausing softly wherever their finger lifts.",
        developmentalDomains: [
            .spatialAndFineMotor,
            .causeAndEffect,
            .calmImagination
        ],
        tileTint: .sage,
        tileArtworkName: "path-letter-tracer-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(PathTracerTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = PathLetterTracerController(context: context)
        return MiniGameSession(
            rootView: AnyView(PathLetterTracerView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Modes, Phases & Timings

public enum TrailMode: String, CaseIterable, Hashable, Sendable {
    case ribbon
    case blossom

    public var toggled: TrailMode {
        switch self {
        case .ribbon: return .blossom
        case .blossom: return .ribbon
        }
    }

    public var accessibilityName: String {
        switch self {
        case .ribbon: return "Storybook Ribbon Trail"
        case .blossom: return "Meadow Blossom Trail"
        }
    }
}

public enum TracerCompletionPhase: Equatable, Sendable {
    case tracing
    case loopArc
    case blooming
    case completed
}

public struct PathLetterTracerTimings: Sendable {
    public let loopArcDurationNs: UInt64
    public let bloomStartDelayNs: UInt64
    public let petalFloatStartDelayNs: UInt64
    public let phonemeDelayNs: UInt64
    public let totalSettleDurationNs: UInt64
    public let nodDurationNs: UInt64
    public let replayResetDurationNs: UInt64

    /// Standard CalmPlay timings — entire loop-arc, bloom, 5-petal float, and concurrent
    /// letter anchor nod settle completely still within `<= 1.2s`.
    public static let standard = PathLetterTracerTimings(
        loopArcDurationNs: 480_000_000,
        bloomStartDelayNs: 150_000_000,
        petalFloatStartDelayNs: 300_000_000,
        phonemeDelayNs: 420_000_000,
        totalSettleDurationNs: 1_050_000_000,
        nodDurationNs: 300_000_000,
        replayResetDurationNs: 300_000_000
    )

    public init(
        loopArcDurationNs: UInt64,
        bloomStartDelayNs: UInt64,
        petalFloatStartDelayNs: UInt64,
        phonemeDelayNs: UInt64,
        totalSettleDurationNs: UInt64,
        nodDurationNs: UInt64,
        replayResetDurationNs: UInt64
    ) {
        self.loopArcDurationNs = loopArcDurationNs
        self.bloomStartDelayNs = bloomStartDelayNs
        self.petalFloatStartDelayNs = petalFloatStartDelayNs
        self.phonemeDelayNs = phonemeDelayNs
        self.totalSettleDurationNs = totalSettleDurationNs
        self.nodDurationNs = nodDurationNs
        self.replayResetDurationNs = replayResetDurationNs
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class PathLetterTracerController: MiniGameLifecycle {
    /// Monotonic forward projection window prevents skipping across curved/closed letters (`O`, `S`, `a`, `m`).
    public nonisolated static let forwardWindowLength: CGFloat = 0.14
    /// Monotonic forward tap-ahead fallback for toddlers who tap rather than sustain long drags.
    public nonisolated static let tapAheadMaxStep: CGFloat = 0.18
    /// Completion snap threshold (`>= 0.96` snaps cleanly to `1.0` so toddlers never stall at 99%).
    public nonisolated static let completionThreshold: CGFloat = 0.96
    /// Target open-path lateral forgiveness corridor (points).
    public nonisolated static let iPhoneTargetCorridorRadius: CGFloat = 56
    public nonisolated static let iPadTargetCorridorRadius: CGFloat = 64

    private static let completedPathsStorageKey = "completedPathsCount"

    private let context: MiniGameContext
    private let resourceBundle: Bundle?
    private let timings: PathLetterTracerTimings

    private var completionTask: Task<Void, Never>?
    private var phonemeTask: Task<Void, Never>?
    private var destinationNodTask: Task<Void, Never>?
    private var anchorNodTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var pathSet: TracerPathSet = .preWriting
    public private(set) var pathIndexInSet: Int = 0
    public private(set) var activeGuide: TracerGuideKind
    public private(set) var activeDestination: TracerDestinationKind
    public private(set) var trailMode: TrailMode = .ribbon

    /// Normalized arc-length progress `0.0...1.0`. Preserved across finger lift and `onPause` -> `onResume`.
    public private(set) var currentProgress: CGFloat = 0.0
    public private(set) var isDraggingGuide = false
    public private(set) var completionPhase: TracerCompletionPhase = .tracing

    /// Discrete visual state flags (100% static at rest — zero idle loops).
    public private(set) var isLoopArcActive = false
    public private(set) var isBlooming = false
    public private(set) var showFloatingPetals = false
    public private(set) var isDestinationNodding = false
    public private(set) var isAnchorNodding = false

    public private(set) var completedPathsCount: Int

    private var lastPlayedMilestone: Int = -1
    private var hasTriggeredCompletionForCurrentPath = false

    public init(
        context: MiniGameContext,
        resourceBundle: Bundle? = nil,
        timings: PathLetterTracerTimings = .standard
    ) {
        self.context = context
        self.resourceBundle = resourceBundle
        self.timings = timings

        let initialPath = TracerPathCatalog.path(for: .preWriting, index: 0)
        self.activeGuide = initialPath.defaultGuide
        self.activeDestination = initialPath.defaultDestination
        self.completedPathsCount = context.storage.value(
            Int.self,
            forKey: Self.completedPathsStorageKey,
            default: 0
        )
    }

    // MARK: - Derived State

    public var currentPath: TracerPathDefinition {
        TracerPathCatalog.path(for: pathSet, index: pathIndexInSet)
    }

    public var pathsInCurrentSet: [TracerPathDefinition] {
        TracerPathCatalog.paths(for: pathSet)
    }

    public var isComplete: Bool {
        completionPhase != .tracing
    }

    public var isReadyForNext: Bool {
        completionPhase == .completed
    }

    public var hasPendingTasks: Bool {
        completionTask != nil || phonemeTask != nil || destinationNodTask != nil || anchorNodTask != nil
    }

    // MARK: - Loop 1: Forgiving Drag, Tap-Ahead & Lift-to-Pause Tracing

    public func beginTrace(at touchPoint: CGPoint, matSize: CGSize, isRegular: Bool) -> Bool {
        guard !isPaused, completionPhase == .tracing else { return false }
        let targetRadius = isRegular ? Self.iPadTargetCorridorRadius : Self.iPhoneTargetCorridorRadius
        let corridor = currentPath.effectiveCorridorRadius(forMatSize: matSize, targetRadius: targetRadius)
        let guidePt = currentPath.pointInView(at: currentProgress, size: matSize)
        let distanceToGuide = hypot(touchPoint.x - guidePt.x, touchPoint.y - guidePt.y)

        if distanceToGuide <= corridor {
            isDraggingGuide = true
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
            return true
        }

        // Tap-ahead fallback: touching on the dotted track slightly ahead (`<= 0.18`) glides forward
        if let projected = currentPath.project(
            point: touchPoint,
            in: matSize,
            fromProgress: currentProgress,
            windowLength: Self.tapAheadMaxStep,
            maxLateralDistance: corridor
        ), projected > currentProgress {
            isDraggingGuide = true
            advanceProgress(to: projected)
            return true
        }

        return false
    }

    public func updateTrace(to touchPoint: CGPoint, matSize: CGSize, isRegular: Bool) {
        guard !isPaused, completionPhase == .tracing, isDraggingGuide else { return }
        let targetRadius = isRegular ? Self.iPadTargetCorridorRadius : Self.iPhoneTargetCorridorRadius
        let corridor = currentPath.effectiveCorridorRadius(forMatSize: matSize, targetRadius: targetRadius)

        guard let projected = currentPath.project(
            point: touchPoint,
            in: matSize,
            fromProgress: currentProgress,
            windowLength: Self.forwardWindowLength,
            maxLateralDistance: corridor
        ) else {
            return
        }

        if projected > currentProgress {
            advanceProgress(to: projected)
        }
    }

    /// Lifting the finger pauses the guide calmly at its exact `currentProgress` (zero reset).
    public func endTrace() {
        isDraggingGuide = false
    }

    /// Tap-ahead helper directly on the dotted track without initiating a long drag.
    @discardableResult
    public func tapTrack(at touchPoint: CGPoint, matSize: CGSize, isRegular: Bool) -> Bool {
        guard !isPaused, completionPhase == .tracing else { return false }
        let targetRadius = isRegular ? Self.iPadTargetCorridorRadius : Self.iPhoneTargetCorridorRadius
        let corridor = currentPath.effectiveCorridorRadius(forMatSize: matSize, targetRadius: targetRadius)

        guard let projected = currentPath.project(
            point: touchPoint,
            in: matSize,
            fromProgress: currentProgress,
            windowLength: Self.tapAheadMaxStep,
            maxLateralDistance: corridor
        ), projected > currentProgress else {
            return false
        }

        advanceProgress(to: projected)
        return true
    }

    private func advanceProgress(to newValue: CGFloat) {
        let clamped = min(max(newValue, currentProgress), 1.0)
        if clamped >= Self.completionThreshold {
            currentProgress = 1.0
            triggerCompletionSequence()
            return
        }

        currentProgress = clamped
        let milestone = Int(floor(Double(clamped) / 0.125))
        if milestone > lastPlayedMilestone && milestone < 8 {
            lastPlayedMilestone = milestone
            context.audio.playAcousticCue(activeGuide.noteForMilestone(milestone))
            context.haptics.playSoftImpact(intensity: 0.50)
        }
    }

    // MARK: - Loop 2: Completion Loop-Arc, Bloom, 5 Petals & Letter Anchor Nod

    private func triggerCompletionSequence() {
        guard !hasTriggeredCompletionForCurrentPath else { return }
        hasTriggeredCompletionForCurrentPath = true
        isDraggingGuide = false
        completionPhase = .loopArc
        isLoopArcActive = true
        isBlooming = false
        showFloatingPetals = false

        completedPathsCount += 1
        context.storage.set(completedPathsCount, forKey: Self.completedPathsStorageKey)

        // Immediate acoustic & haptic payoff
        context.haptics.playSoftImpact(intensity: 0.70)
        context.audio.playAcousticCue(.boardCompleteChime)

        // Optional local-only phoneme clip plays sequentially at +420ms (zero network / zero TTS)
        if let anchor = currentPath.letterAnchor {
            schedulePhonemeClip(for: anchor)
            triggerAnchorNod()
        }

        let t = timings
        completionTask?.cancel()
        completionTask = Task { @MainActor [weak self] in
            if t.bloomStartDelayNs > 0 {
                try? await Task.sleep(nanoseconds: t.bloomStartDelayNs)
            }
            guard let self, !Task.isCancelled else { return }
            self.isBlooming = true
            self.completionPhase = .blooming

            let petalWait = t.petalFloatStartDelayNs > t.bloomStartDelayNs
                ? t.petalFloatStartDelayNs - t.bloomStartDelayNs
                : 0
            if petalWait > 0 {
                try? await Task.sleep(nanoseconds: petalWait)
            }
            guard !Task.isCancelled else { return }
            self.showFloatingPetals = true

            let arcEndWait = t.loopArcDurationNs > t.petalFloatStartDelayNs
                ? t.loopArcDurationNs - t.petalFloatStartDelayNs
                : 0
            if arcEndWait > 0 {
                try? await Task.sleep(nanoseconds: arcEndWait)
            }
            guard !Task.isCancelled else { return }
            self.isLoopArcActive = false

            let alreadyElapsed = max(t.loopArcDurationNs, t.petalFloatStartDelayNs)
            let restWait = t.totalSettleDurationNs > alreadyElapsed
                ? t.totalSettleDurationNs - alreadyElapsed
                : 0
            if restWait > 0 {
                try? await Task.sleep(nanoseconds: restWait)
            }
            guard !Task.isCancelled else { return }
            self.showFloatingPetals = false
            self.completionPhase = .completed
            self.completionTask = nil
        }
    }

    private func schedulePhonemeClip(for anchor: LetterAnchorKind) {
        guard let bundle = resourceBundle else { return }
        let resourceName = "phoneme_\(anchor.phonemeID)"
        guard bundle.url(forResource: resourceName, withExtension: "caf") != nil else { return }

        phonemeTask?.cancel()
        let delay = timings.phonemeDelayNs
        phonemeTask = Task { @MainActor [weak self] in
            if delay > 0 {
                try? await Task.sleep(nanoseconds: delay)
            }
            guard let self, !Task.isCancelled, !self.isPaused else { return }
            self.context.audio.playLocalSound(named: resourceName, extension: "caf", in: bundle)
            self.phonemeTask = nil
        }
    }

    // MARK: - Loop 3: Companion Swap, Trail Toggle, Anchor Peek & Replay / Next

    /// Cycles Honeybee -> Garden Snail -> Meadow Ladybug in place, preserving `currentProgress`.
    public func cycleGuide() {
        guard !isPaused else { return }
        activeGuide = activeGuide.next
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(activeGuide.noteForMilestone(0))
    }

    /// Toggles Storybook Ribbon <-> Meadow Blossom trail, preserving `currentProgress`.
    public func toggleTrailMode() {
        guard !isPaused else { return }
        trailMode = trailMode.toggled
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
    }

    /// Switches between Pre-Writing Paths and Early Letters, loading index 0 of the selected set.
    public func togglePathSet() {
        guard !isPaused else { return }
        selectPath(set: pathSet.toggled, index: 0)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    public func selectPath(set: TracerPathSet, index: Int) {
        cancelPendingTasks()
        pathSet = set
        let list = TracerPathCatalog.paths(for: set)
        pathIndexInSet = list.isEmpty ? 0 : ((index % list.count) + list.count) % list.count
        let def = currentPath
        activeGuide = def.defaultGuide
        activeDestination = def.defaultDestination
        resetCurrentPathState()
    }

    /// Tapping the Start Medallion after completion replays the current path immediately.
    public func tapStartMedallion() {
        guard !isPaused else { return }
        if isComplete {
            cancelPendingTasks()
            resetCurrentPathState()
            context.haptics.playSoftImpact(intensity: 0.55)
            context.audio.playAcousticCue(.woodblockTap)
        } else {
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    /// Tapping the waiting or bloomed destination gives a gentle nod + audio cue.
    public func tapDestination() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        if isComplete {
            context.audio.playAcousticCue(.boardCompleteChime)
        } else {
            context.audio.playAcousticCue(.woodblockTap)
        }
        triggerDestinationNod()
    }

    /// Tapping the Letter Anchor gives a gentle nod + soft cue.
    public func tapLetterAnchor() {
        guard !isPaused, let anchor = currentPath.letterAnchor else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
        triggerAnchorNod()
        if let bundle = resourceBundle {
            let resourceName = "phoneme_\(anchor.phonemeID)"
            if bundle.url(forResource: resourceName, withExtension: "caf") != nil {
                context.audio.playLocalSound(named: resourceName, extension: "caf", in: bundle)
            }
        }
    }

    /// Moves calmly to the next path/letter in the current set (wrapping cleanly after #6).
    public func tapNextPath() {
        guard !isPaused, completionPhase == .completed else { return }
        let nextIndex = (pathIndexInSet + 1) % max(1, pathsInCurrentSet.count)
        selectPath(set: pathSet, index: nextIndex)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    private func triggerDestinationNod() {
        isDestinationNodding = true
        destinationNodTask?.cancel()
        let duration = timings.nodDurationNs
        destinationNodTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isDestinationNodding = false
            self.destinationNodTask = nil
        }
    }

    private func triggerAnchorNod() {
        isAnchorNodding = true
        anchorNodTask?.cancel()
        let duration = timings.nodDurationNs
        anchorNodTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isAnchorNodding = false
            self.anchorNodTask = nil
        }
    }

    private func resetCurrentPathState() {
        currentProgress = 0.0
        isDraggingGuide = false
        completionPhase = .tracing
        isLoopArcActive = false
        isBlooming = false
        showFloatingPetals = false
        isDestinationNodding = false
        isAnchorNodding = false
        lastPlayedMilestone = -1
        hasTriggeredCompletionForCurrentPath = false
    }

    private func cancelPendingTasks() {
        completionTask?.cancel()
        completionTask = nil
        phonemeTask?.cancel()
        phonemeTask = nil
        destinationNodTask?.cancel()
        destinationNodTask = nil
        anchorNodTask?.cancel()
        anchorNodTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    /// Preserves `currentProgress` across `onPause` -> `onResume` while cancelling tasks & stopping audio.
    public func onPause() {
        isPaused = true
        isDraggingGuide = false
        isLoopArcActive = false
        showFloatingPetals = false
        isDestinationNodding = false
        isAnchorNodding = false
        if completionPhase == .loopArc || completionPhase == .blooming {
            isBlooming = true
            completionPhase = .completed
        }
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        pathSet = .preWriting
        pathIndexInSet = 0
        let first = TracerPathCatalog.path(for: .preWriting, index: 0)
        activeGuide = first.defaultGuide
        activeDestination = first.defaultDestination
        trailMode = .ribbon
        resetCurrentPathState()
    }

    public func onExit() {
        isPaused = true
        isDraggingGuide = false
        isLoopArcActive = false
        showFloatingPetals = false
        isDestinationNodding = false
        isAnchorNodding = false
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }
}
