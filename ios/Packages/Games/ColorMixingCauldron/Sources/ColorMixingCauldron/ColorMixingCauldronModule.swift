import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Color Mixing Cauldron (`color-mixing-cauldron`).
/// A calm storybook paint cauldron where toddlers mix primary paint blobs (terracotta red,
/// honey yellow, dusty blue) to discover secondary colors and paint waiting woodland friends.
public struct ColorMixingCauldronModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "color-mixing-cauldron",
        title: "Color Cauldron",
        accessibilityLabel: "Color Mixing Cauldron",
        parentDescription: "A calm storybook paint cauldron where toddlers mix primary paint blobs (terracotta red, honey yellow, dusty blue) to discover secondary colors and paint waiting woodland friends.",
        developmentalDomains: [
            .causeAndEffect,
            .spatialAndFineMotor,
            .calmImagination
        ],
        tileTint: .softPlum,
        tileArtworkName: "color-mixing-cauldron-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(ColorCauldronTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = ColorMixingCauldronController(context: context)
        return MiniGameSession(
            rootView: AnyView(ColorMixingCauldronView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Curated Storybook Tempera Colors & Mixing Logic

public enum PrimaryPaintColor: String, CaseIterable, Hashable, Sendable {
    case red
    case yellow
    case blue

    public var token: CalmColorToken {
        switch self {
        case .red: return CalmColors.accentTerracotta
        case .yellow: return CalmColors.accentOchre
        case .blue: return CalmColors.accentDustySky
        }
    }

    public var tintToken: CalmColorToken {
        switch self {
        case .red: return CalmColors.accentTerracottaTint
        case .yellow: return CalmColors.accentOchreTint
        case .blue: return CalmColors.accentDustySkyTint
        }
    }

    public var accessibilityName: String {
        switch self {
        case .red: return "Terracotta Red"
        case .yellow: return "Honey Yellow"
        case .blue: return "Dusty Blue"
        }
    }
}

public enum SecondaryPaintColor: String, CaseIterable, Hashable, Sendable {
    case green
    case orange
    case purple

    /// Storybook Warm Apricot Orange token (`HSB S <= 45%`, `HSL S <= 40%` in both Light and Dark).
    public static let warmApricotOrange = CalmColorToken(
        name: "warmApricotOrange",
        lightHex: "#BF9270",
        darkHex: "#C69D7F",
        category: .accent,
        role: "Warm Apricot Orange mixed secondary paint"
    )

    public var token: CalmColorToken {
        switch self {
        case .green: return CalmColors.accentSage
        case .orange: return Self.warmApricotOrange
        case .purple: return CalmColors.accentSoftPlum
        }
    }

    public var tintToken: CalmColorToken {
        switch self {
        case .green: return CalmColors.accentSageTint
        case .orange: return CalmColors.accentOchreTint
        case .purple: return CalmColors.accentSoftPlumTint
        }
    }

    public var accessibilityName: String {
        switch self {
        case .green: return "Sage Green"
        case .orange: return "Warm Apricot Orange"
        case .purple: return "Soft Plum Purple"
        }
    }
}

public enum CauldronMixResult: Equatable, Hashable, Sendable {
    case secondary(SecondaryPaintColor)
    case deeperPrimary(PrimaryPaintColor)

    /// Deterministic commutative color mixing across all 9 ordered primary pairs `(R, Y, B) × (R, Y, B)`.
    public static func mix(_ first: PrimaryPaintColor, _ second: PrimaryPaintColor) -> CauldronMixResult {
        switch (first, second) {
        case (.yellow, .blue), (.blue, .yellow):
            return .secondary(.green)
        case (.red, .yellow), (.yellow, .red):
            return .secondary(.orange)
        case (.red, .blue), (.blue, .red):
            return .secondary(.purple)
        case (.red, .red):
            return .deeperPrimary(.red)
        case (.yellow, .yellow):
            return .deeperPrimary(.yellow)
        case (.blue, .blue):
            return .deeperPrimary(.blue)
        }
    }

    public var token: CalmColorToken {
        switch self {
        case .secondary(let secondary):
            return secondary.token
        case .deeperPrimary(let primary):
            return primary.token
        }
    }

    public var isDeeperPrimary: Bool {
        if case .deeperPrimary = self { return true }
        return false
    }

    public var accessibilityName: String {
        switch self {
        case .secondary(let secondary):
            return secondary.accessibilityName
        case .deeperPrimary(let primary):
            return "Deep \(primary.accessibilityName)"
        }
    }
}

// MARK: - Waiting Friends & 6 Curated Rounds

public enum WaitingFriendKind: String, CaseIterable, Hashable, Sendable {
    case pondFrog
    case storybookPumpkin
    case gardenButterfly
    case gardenTurtle
    case cozyFoxCub
    case sleepyBarnOwl

    public var accessibilityName: String {
        switch self {
        case .pondFrog: return "Pond Frog"
        case .storybookPumpkin: return "Storybook Pumpkin"
        case .gardenButterfly: return "Garden Butterfly"
        case .gardenTurtle: return "Garden Turtle"
        case .cozyFoxCub: return "Cozy Fox Cub"
        case .sleepyBarnOwl: return "Sleepy Barn Owl"
        }
    }

    public var reactionCue: CalmAcousticCue {
        switch self {
        case .pondFrog: return .waterSplash
        case .storybookPumpkin: return .leafRustle
        case .gardenButterfly: return .fireflyChime
        case .gardenTurtle: return .woodblockTap
        case .cozyFoxCub: return .foxYip
        case .sleepyBarnOwl: return .owlHoot
        }
    }
}

public enum ColorCauldronRound: Int, CaseIterable, Hashable, Sendable {
    case round1 = 0
    case round2 = 1
    case round3 = 2
    case round4 = 3
    case round5 = 4
    case round6 = 5

    public var next: ColorCauldronRound {
        switch self {
        case .round1: return .round2
        case .round2: return .round3
        case .round3: return .round4
        case .round4: return .round5
        case .round5: return .round6
        case .round6: return .round1
        }
    }

    public var friend: WaitingFriendKind {
        switch self {
        case .round1: return .pondFrog
        case .round2: return .storybookPumpkin
        case .round3: return .gardenButterfly
        case .round4: return .gardenTurtle
        case .round5: return .cozyFoxCub
        case .round6: return .sleepyBarnOwl
        }
    }

    public var targetColor: SecondaryPaintColor {
        switch self {
        case .round1: return .green
        case .round2: return .orange
        case .round3: return .purple
        case .round4: return .green
        case .round5: return .orange
        case .round6: return .purple
        }
    }
}

public enum CauldronCelebrationPhase: Equatable, Sendable {
    case playing
    case paintingArc
    case celebrated
}

public struct ColorCauldronTimings: Sendable {
    public let swirlDurationNs: UInt64
    public let discoverySettleNs: UInt64
    public let paintArcDurationNs: UInt64
    public let blossomRestDelayNs: UInt64
    public let rinseDurationNs: UInt64
    public let stirDurationNs: UInt64
    public let nodDurationNs: UInt64

    public static let standard = ColorCauldronTimings(
        swirlDurationNs: 450_000_000,
        discoverySettleNs: 500_000_000,
        paintArcDurationNs: 400_000_000,
        blossomRestDelayNs: 700_000_000,
        rinseDurationNs: 350_000_000,
        stirDurationNs: 300_000_000,
        nodDurationNs: 300_000_000
    )

    public init(
        swirlDurationNs: UInt64,
        discoverySettleNs: UInt64,
        paintArcDurationNs: UInt64,
        blossomRestDelayNs: UInt64,
        rinseDurationNs: UInt64,
        stirDurationNs: UInt64,
        nodDurationNs: UInt64
    ) {
        self.swirlDurationNs = swirlDurationNs
        self.discoverySettleNs = discoverySettleNs
        self.paintArcDurationNs = paintArcDurationNs
        self.blossomRestDelayNs = blossomRestDelayNs
        self.rinseDurationNs = rinseDurationNs
        self.stirDurationNs = stirDurationNs
        self.nodDurationNs = nodDurationNs
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class ColorMixingCauldronController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 48
    private static let completedRoundsStorageKey = "completedRoundsCount"

    private let context: MiniGameContext
    private let resourceBundle: Bundle?
    private let timings: ColorCauldronTimings

    private var mixSequenceTask: Task<Void, Never>?
    private var rinseTask: Task<Void, Never>?
    private var stirTask: Task<Void, Never>?
    private var nodTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var currentRound: ColorCauldronRound = .round1
    public private(set) var wellBlobs: [PrimaryPaintColor] = []
    public private(set) var mixResult: CauldronMixResult?
    public private(set) var celebrationPhase: CauldronCelebrationPhase = .playing

    /// Discrete visual state flags (100% static at rest — zero idle loops).
    public private(set) var isSwirling = false
    public private(set) var swirlBubblesVisible = false
    public private(set) var isDiscoverySettling = false
    public private(set) var showDiscoverySparkles = false
    public private(set) var showPaintArc = false
    public private(set) var isObjectPainted = false
    public private(set) var showPaintBlossom = false
    public private(set) var isRinsing = false
    public private(set) var isStirring = false
    public private(set) var isWaitingObjectNodding = false
    public private(set) var isTargetSwatchPulsing = false

    /// Active drag state for primary paint blobs.
    public private(set) var draggingBlob: PrimaryPaintColor?
    public private(set) var dragOffset: CGSize = .zero
    public private(set) var completedRoundsCount: Int

    public init(
        context: MiniGameContext,
        resourceBundle: Bundle? = nil,
        timings: ColorCauldronTimings = .standard
    ) {
        self.context = context
        self.resourceBundle = resourceBundle
        self.timings = timings
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
    }

    // MARK: - Derived State

    public var hasLiquid: Bool {
        !wellBlobs.isEmpty
    }

    public var isRinseHighlighted: Bool {
        wellBlobs.count == 2 && celebrationPhase == .playing
    }

    public var isReadyForNextToy: Bool {
        celebrationPhase == .celebrated
    }

    public var isInputLocked: Bool {
        isPaused || celebrationPhase != .playing
    }

    public var hasPendingTasks: Bool {
        mixSequenceTask != nil || rinseTask != nil || stirTask != nil || nodTask != nil
    }

    // MARK: - Loop 1: Forgiving Drag & Tap-to-Drop Primary Blobs

    public func beginBlobDrag(_ blob: PrimaryPaintColor) {
        guard !isInputLocked else { return }
        if draggingBlob != blob {
            draggingBlob = blob
            dragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateBlobDrag(offset: CGSize) {
        guard !isInputLocked, draggingBlob != nil else { return }
        dragOffset = offset
    }

    @discardableResult
    public func endBlobDrag(
        _ blob: PrimaryPaintColor,
        dropPoint: CGPoint,
        dropTargetFrames: [CGRect],
        snapMargin: CGFloat = ColorMixingCauldronController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingBlob = nil
            dragOffset = .zero
        }

        guard !isInputLocked else { return false }

        let hitsTarget = dropTargetFrames.contains { frame in
            !frame.isEmpty && frame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin).contains(dropPoint)
        }

        if hitsTarget {
            dropBlob(blob)
            return true
        } else {
            context.audio.playAcousticCue(.gentleGlideBack)
            return false
        }
    }

    @discardableResult
    public func tapBlob(_ blob: PrimaryPaintColor) -> Bool {
        guard !isInputLocked else { return false }
        draggingBlob = nil
        dragOffset = .zero
        dropBlob(blob)
        return true
    }

    public func dropBlob(_ blob: PrimaryPaintColor) {
        guard !isInputLocked else { return }

        // Auto-rinse if 2 blobs are already in the cauldron (prevents stuck states).
        if wellBlobs.count >= 2 {
            performSilentOrGentleRinseReset()
            context.audio.playAcousticCue(.milkPour)
        }

        if wellBlobs.isEmpty {
            wellBlobs = [blob]
            mixResult = nil
            context.haptics.playSoftImpact(intensity: 0.55)
            context.audio.playAcousticCue(.waterSplash)
            context.audio.playAcousticCue(.marimbaC4)
            triggerQuickStir(playAudio: false)
        } else if wellBlobs.count == 1 {
            let first = wellBlobs[0]
            wellBlobs.append(blob)
            let result = CauldronMixResult.mix(first, blob)
            mixResult = result
            context.haptics.playSoftImpact(intensity: 0.60)
            beginSwirlAndEvaluateMix(first: first, second: blob, result: result)
        }
    }

    // MARK: - Loop 2 & 3: Rinse, Wells, Cauldron Stir & Waiting Object Peek

    @discardableResult
    public func tapWell(index: Int) -> Bool {
        guard !isInputLocked else { return false }
        guard index >= 0 && index < wellBlobs.count else { return false }

        if wellBlobs.count == 1 {
            wellBlobs.removeAll()
            mixResult = nil
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.gentleGlideBack)
            return true
        } else {
            return rinse()
        }
    }

    @discardableResult
    public func rinse() -> Bool {
        guard !isInputLocked, hasLiquid else { return false }
        mixSequenceTask?.cancel()
        mixSequenceTask = nil
        performSilentOrGentleRinseReset()
        isRinsing = true
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.milkPour)

        rinseTask?.cancel()
        let duration = timings.rinseDurationNs
        rinseTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isRinsing = false
            self.rinseTask = nil
        }
        return true
    }

    public func tapCauldron() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        triggerQuickStir(playAudio: true)
    }

    public func tapWaitingObject() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.50)

        if celebrationPhase == .celebrated {
            context.audio.playAcousticCue(currentRound.friend.reactionCue)
            triggerWaitingObjectNod(pulseSwatch: false)
        } else if celebrationPhase == .playing {
            context.audio.playAcousticCue(.woodblockTap)
            triggerWaitingObjectNod(pulseSwatch: true)
        }
    }

    public func tapNextToy() {
        guard !isPaused, celebrationPhase == .celebrated else { return }
        cancelPendingTasks()
        currentRound = currentRound.next
        clearRoundState()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    // MARK: - Internal Mixing & Celebration Sequence

    private func beginSwirlAndEvaluateMix(
        first: PrimaryPaintColor,
        second: PrimaryPaintColor,
        result: CauldronMixResult
    ) {
        isSwirling = true
        swirlBubblesVisible = true
        isDiscoverySettling = false
        showDiscoverySparkles = false

        let isTargetMatch = result == .secondary(currentRound.targetColor)
        if isTargetMatch {
            celebrationPhase = .paintingArc
            completedRoundsCount += 1
            context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)
        }

        context.audio.playAcousticCue(.waterSplash)
        playMixVoiceOrHarmonicCue(first: first, second: second, result: result)

        mixSequenceTask?.cancel()
        let t = timings
        let friendCue = currentRound.friend.reactionCue
        mixSequenceTask = Task { @MainActor [weak self] in
            if t.swirlDurationNs > 0 {
                try? await Task.sleep(nanoseconds: t.swirlDurationNs)
            }
            guard let self, !Task.isCancelled else { return }
            self.isSwirling = false
            self.swirlBubblesVisible = false

            if isTargetMatch {
                // Paint arc to waiting object (0ms–400ms)
                self.showPaintArc = true
                if t.paintArcDurationNs > 0 {
                    try? await Task.sleep(nanoseconds: t.paintArcDurationNs)
                }
                guard !Task.isCancelled else { return }

                // Object transforms into target secondary color + 5 matte blossom droplets (<= 1.2s total settle)
                self.showPaintArc = false
                self.isObjectPainted = true
                self.showPaintBlossom = true
                self.context.haptics.playSoftImpact(intensity: 0.70)
                self.context.audio.playAcousticCue(.boardCompleteChime)
                self.context.audio.playAcousticCue(friendCue)

                if t.blossomRestDelayNs > 0 {
                    try? await Task.sleep(nanoseconds: t.blossomRestDelayNs)
                }
                guard !Task.isCancelled else { return }
                self.showPaintBlossom = false
                self.celebrationPhase = .celebrated
                self.mixSequenceTask = nil
            } else {
                // Discovery celebration: cozy nod + 2 soft matte sparkles
                self.isDiscoverySettling = true
                self.showDiscoverySparkles = true
                self.context.audio.playAcousticCue(.deerChime)

                if t.discoverySettleNs > 0 {
                    try? await Task.sleep(nanoseconds: t.discoverySettleNs)
                }
                guard !Task.isCancelled else { return }
                self.isDiscoverySettling = false
                self.showDiscoverySparkles = false
                self.mixSequenceTask = nil
            }
        }
    }

    private func playMixVoiceOrHarmonicCue(
        first: PrimaryPaintColor,
        second: PrimaryPaintColor,
        result: CauldronMixResult
    ) {
        if let bundle = resourceBundle, case .secondary(let sec) = result {
            let resourceName = "mix_\(first.rawValue)_\(second.rawValue)_\(sec.rawValue)"
            if bundle.url(forResource: resourceName, withExtension: "caf") != nil {
                context.audio.playLocalSound(named: resourceName, extension: "caf", in: bundle)
                return
            }
        }
        context.audio.playAcousticCue(.marimbaE4)
        context.audio.playAcousticCue(.marimbaG4)
    }

    private func triggerQuickStir(playAudio: Bool) {
        if playAudio {
            context.audio.playAcousticCue(hasLiquid ? .waterSplash : .woodblockTap)
        }
        isStirring = true
        stirTask?.cancel()
        let duration = timings.stirDurationNs
        stirTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isStirring = false
            self.stirTask = nil
        }
    }

    private func triggerWaitingObjectNod(pulseSwatch: Bool) {
        isWaitingObjectNodding = true
        isTargetSwatchPulsing = pulseSwatch
        nodTask?.cancel()
        let duration = timings.nodDurationNs
        nodTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isWaitingObjectNodding = false
            self.isTargetSwatchPulsing = false
            self.nodTask = nil
        }
    }

    private func performSilentOrGentleRinseReset() {
        wellBlobs.removeAll()
        mixResult = nil
        isSwirling = false
        swirlBubblesVisible = false
        isDiscoverySettling = false
        showDiscoverySparkles = false
    }

    private func clearRoundState() {
        performSilentOrGentleRinseReset()
        draggingBlob = nil
        dragOffset = .zero
        celebrationPhase = .playing
        showPaintArc = false
        isObjectPainted = false
        showPaintBlossom = false
        isRinsing = false
        isStirring = false
        isWaitingObjectNodding = false
        isTargetSwatchPulsing = false
    }

    private func cancelPendingTasks() {
        mixSequenceTask?.cancel()
        mixSequenceTask = nil
        rinseTask?.cancel()
        rinseTask = nil
        stirTask?.cancel()
        stirTask = nil
        nodTask?.cancel()
        nodTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingBlob = nil
        dragOffset = .zero
        isSwirling = false
        swirlBubblesVisible = false
        isDiscoverySettling = false
        showDiscoverySparkles = false
        isRinsing = false
        isStirring = false
        isWaitingObjectNodding = false
        isTargetSwatchPulsing = false

        if celebrationPhase == .paintingArc {
            showPaintArc = false
            isObjectPainted = true
            showPaintBlossom = false
            celebrationPhase = .celebrated
        }
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        currentRound = .round1
        clearRoundState()
    }

    public func onExit() {
        isPaused = true
        cancelPendingTasks()
        draggingBlob = nil
        dragOffset = .zero
        isSwirling = false
        swirlBubblesVisible = false
        isDiscoverySettling = false
        showDiscoverySparkles = false
        showPaintArc = false
        showPaintBlossom = false
        isRinsing = false
        isStirring = false
        isWaitingObjectNodding = false
        isTargetSwatchPulsing = false
        context.audio.stopAllForCurrentGame()
    }
}
