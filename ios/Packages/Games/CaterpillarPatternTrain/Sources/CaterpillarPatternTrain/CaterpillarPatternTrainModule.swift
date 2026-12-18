import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Caterpillar Pattern Train (`caterpillar-pattern-train`).
/// A smiling painted-wood caterpillar train where toddlers complete calm color-and-shape patterns
/// to help it chug to its garden station or unfold into a patterned butterfly.
public struct CaterpillarPatternTrainModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "caterpillar-pattern-train",
        title: "Pattern Train",
        accessibilityLabel: "Caterpillar Pattern Train",
        parentDescription: "A smiling painted-wood caterpillar train where toddlers complete calm color-and-shape patterns to help it chug to its garden station or unfold into a patterned butterfly.",
        developmentalDomains: [
            .matchingAndSorting,
            .causeAndEffect,
            .spatialAndFineMotor,
            .calmImagination
        ],
        tileTint: .sage,
        tileArtworkName: "caterpillar-pattern-train-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(CaterpillarPatternTrainTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = CaterpillarPatternTrainController(context: context)
        return MiniGameSession(
            rootView: AnyView(CaterpillarPatternTrainView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Pattern Bead Kinds, Stations & Curated Rounds

/// Dual-coded earthy wooden pattern beads: every color token pairs with a distinct carved shape motif
/// and a dedicated pentatonic marimba voice (C4–A4).
public enum PatternBeadKind: String, CaseIterable, Hashable, Sendable {
    case terracottaRing
    case dustySkyDiamond
    case ochreLeaf
    case sageClover
    case softPlumCrescent

    public var colorToken: CalmColorToken {
        switch self {
        case .terracottaRing: return CalmColors.accentTerracotta
        case .dustySkyDiamond: return CalmColors.accentDustySky
        case .ochreLeaf: return CalmColors.accentOchre
        case .sageClover: return CalmColors.accentSage
        case .softPlumCrescent: return CalmColors.accentSoftPlum
        }
    }

    public var marimbaCue: CalmAcousticCue {
        switch self {
        case .terracottaRing: return .marimbaC4
        case .sageClover: return .marimbaD4
        case .dustySkyDiamond: return .marimbaE4
        case .ochreLeaf: return .marimbaG4
        case .softPlumCrescent: return .marimbaA4
        }
    }

    public var accessibilityName: String {
        switch self {
        case .terracottaRing: return "Warm terracotta ring bead"
        case .dustySkyDiamond: return "Dusty sky diamond bead"
        case .ochreLeaf: return "Muted ochre leaf bead"
        case .sageClover: return "Soft sage clover bead"
        case .softPlumCrescent: return "Soft plum crescent bead"
        }
    }
}

public enum GardenStationProp: String, CaseIterable, Hashable, Sendable {
    case berryStation
    case acornStation
    case lavenderStation

    public var accessibilityName: String {
        switch self {
        case .berryStation: return "Mossy berry garden station"
        case .acornStation: return "Wooden acorn arch station"
        case .lavenderStation: return "Twilight lavender garden station"
        }
    }
}

public enum PatternCompletionPayoff: Equatable, Sendable {
    case gardenTrainChug(GardenStationProp)
    case butterflyUnfold
}

public enum CompletionAnimationPhase: Equatable, Sendable {
    case idle
    case chugMoving
    case chugDocked
    case butterflyWheelsTucking
    case butterflyUnfolded
}

/// Five curated early-patterning rounds cycling `1 -> 2 -> 3 -> 4 -> 5 -> 1`.
public enum PatternTrainRound: Int, CaseIterable, Hashable, Sendable {
    case round1 = 0
    case round2 = 1
    case round3 = 2
    case round4 = 3
    case round5 = 4

    public var next: PatternTrainRound {
        switch self {
        case .round1: return .round2
        case .round2: return .round3
        case .round3: return .round4
        case .round4: return .round5
        case .round5: return .round1
        }
    }

    public var patternRuleLabel: String {
        switch self {
        case .round1, .round2, .round3: return "AB"
        case .round4: return "AAB"
        case .round5: return "ABC"
        }
    }

    /// Initial visible body segments attached behind the caterpillar head.
    public var promptSegments: [PatternBeadKind] {
        switch self {
        case .round1:
            return [.terracottaRing, .dustySkyDiamond, .terracottaRing]
        case .round2:
            return [.ochreLeaf, .sageClover, .ochreLeaf]
        case .round3:
            return [.dustySkyDiamond, .terracottaRing, .dustySkyDiamond]
        case .round4:
            return [.sageClover, .sageClover, .terracottaRing, .sageClover]
        case .round5:
            return [.terracottaRing, .ochreLeaf, .softPlumCrescent]
        }
    }

    /// Ordered missing tail slots the toddler completes.
    public var expectedTailSlots: [PatternBeadKind] {
        switch self {
        case .round1:
            return [.dustySkyDiamond, .terracottaRing]
        case .round2:
            return [.sageClover, .ochreLeaf]
        case .round3:
            return [.terracottaRing, .dustySkyDiamond, .terracottaRing]
        case .round4:
            return [.sageClover, .terracottaRing]
        case .round5:
            return [.terracottaRing, .ochreLeaf, .softPlumCrescent]
        }
    }

    /// Loose painted-wood bead choices resting in the lower wooden tray.
    public var trayChoices: [PatternBeadKind] {
        switch self {
        case .round1:
            return [.terracottaRing, .dustySkyDiamond]
        case .round2:
            return [.ochreLeaf, .sageClover, .terracottaRing]
        case .round3:
            return [.dustySkyDiamond, .terracottaRing, .ochreLeaf]
        case .round4:
            return [.sageClover, .terracottaRing, .dustySkyDiamond]
        case .round5:
            return [.terracottaRing, .ochreLeaf, .softPlumCrescent]
        }
    }

    /// Alternating storybook completion payoff across the 5 rounds.
    public var payoff: PatternCompletionPayoff {
        switch self {
        case .round1: return .gardenTrainChug(.berryStation)
        case .round2: return .butterflyUnfold
        case .round3: return .gardenTrainChug(.acornStation)
        case .round4: return .butterflyUnfold
        case .round5: return .gardenTrainChug(.lavenderStation)
        }
    }

    /// Pattern pair painted onto the symmetrical butterfly wings on Rounds 2 and 4.
    public var butterflyWingPair: (primary: PatternBeadKind, secondary: PatternBeadKind) {
        switch self {
        case .round2:
            return (.ochreLeaf, .sageClover)
        case .round4:
            return (.sageClover, .terracottaRing)
        default:
            return (promptSegments[0], promptSegments[1])
        }
    }
}

// MARK: - Timing Configuration

public struct PatternTrainTimingConfig: Sendable {
    public let echoStepStandardNanoseconds: UInt64
    public let echoStepTightNanoseconds: UInt64
    public let echoSlotBeatNanoseconds: UInt64
    public let waveRippleStepNanoseconds: UInt64
    public let xylophoneHopNanoseconds: UInt64
    public let tapToTryGlideNanoseconds: UInt64
    public let chugTravelNanoseconds: UInt64
    public let butterflyWheelTuckNanoseconds: UInt64
    public let postCompletionGreetingNanoseconds: UInt64

    public static let production = PatternTrainTimingConfig(
        echoStepStandardNanoseconds: 200_000_000,
        echoStepTightNanoseconds: 155_000_000,
        echoSlotBeatNanoseconds: 150_000_000,
        waveRippleStepNanoseconds: 90_000_000,
        xylophoneHopNanoseconds: 300_000_000,
        tapToTryGlideNanoseconds: 340_000_000,
        chugTravelNanoseconds: 780_000_000,
        butterflyWheelTuckNanoseconds: 250_000_000,
        postCompletionGreetingNanoseconds: 420_000_000
    )

    public init(
        echoStepStandardNanoseconds: UInt64,
        echoStepTightNanoseconds: UInt64,
        echoSlotBeatNanoseconds: UInt64,
        waveRippleStepNanoseconds: UInt64,
        xylophoneHopNanoseconds: UInt64,
        tapToTryGlideNanoseconds: UInt64,
        chugTravelNanoseconds: UInt64,
        butterflyWheelTuckNanoseconds: UInt64,
        postCompletionGreetingNanoseconds: UInt64
    ) {
        self.echoStepStandardNanoseconds = echoStepStandardNanoseconds
        self.echoStepTightNanoseconds = echoStepTightNanoseconds
        self.echoSlotBeatNanoseconds = echoSlotBeatNanoseconds
        self.waveRippleStepNanoseconds = waveRippleStepNanoseconds
        self.xylophoneHopNanoseconds = xylophoneHopNanoseconds
        self.tapToTryGlideNanoseconds = tapToTryGlideNanoseconds
        self.chugTravelNanoseconds = chugTravelNanoseconds
        self.butterflyWheelTuckNanoseconds = butterflyWheelTuckNanoseconds
        self.postCompletionGreetingNanoseconds = postCompletionGreetingNanoseconds
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class CaterpillarPatternTrainController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 56
    private static let completedRoundsStorageKey = "completedRoundsCount"

    private let context: MiniGameContext
    private let timing: PatternTrainTimingConfig

    private var patternEchoTask: Task<Void, Never>?
    private var waveRippleTask: Task<Void, Never>?
    private var xylophoneTask: Task<Void, Never>?
    private var tapToTryTask: Task<Void, Never>?
    private var payoffTask: Task<Void, Never>?
    private var greetingTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var currentRound: PatternTrainRound = .round1
    public private(set) var filledTailBeads: [PatternBeadKind] = []

    // Active drag / tap-to-try state
    public private(set) var draggingTrayIndex: Int?
    public private(set) var dragOffset: CGSize = .zero
    public private(set) var isHoveringActiveSlot = false
    public private(set) var flyingTrayIndex: Int?

    // Discrete feedback & payoff states (zero idle motion, zero repeating timers)
    public private(set) var echoHighlightedSegmentIndex: Int?
    public private(set) var echoHighlightActiveSlot = false
    public private(set) var waveRippleSegmentIndex: Int?
    public private(set) var xylophoneHopSegmentIndex: Int?
    public private(set) var isHeadNodding = false
    public private(set) var completionPhase: CompletionAnimationPhase = .idle
    public private(set) var showCloudPuffs = false
    public private(set) var isPostCompletionGreeting = false
    public private(set) var completedRoundsCount: Int

    public init(
        context: MiniGameContext,
        timing: PatternTrainTimingConfig = .production
    ) {
        self.context = context
        self.timing = timing
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
    }

    // MARK: - Derived State

    public var allFilledSegments: [PatternBeadKind] {
        currentRound.promptSegments + filledTailBeads
    }

    public var totalSegmentCount: Int {
        currentRound.promptSegments.count + currentRound.expectedTailSlots.count
    }

    public var activeSlotIndex: Int? {
        filledTailBeads.count < currentRound.expectedTailSlots.count ? filledTailBeads.count : nil
    }

    public var expectedNextBeadKind: PatternBeadKind? {
        guard let activeSlotIndex else { return nil }
        return currentRound.expectedTailSlots[activeSlotIndex]
    }

    public var isRoundComplete: Bool {
        filledTailBeads.count >= currentRound.expectedTailSlots.count
    }

    public var isButterflyUnfolded: Bool {
        completionPhase == .butterflyUnfolded
    }

    public var areWheelsHidden: Bool {
        completionPhase == .butterflyWheelsTucking || completionPhase == .butterflyUnfolded
    }

    public var isTrainChugged: Bool {
        completionPhase == .chugMoving || completionPhase == .chugDocked
    }

    public var isPatternEchoRunning: Bool {
        patternEchoTask != nil
    }

    public var hasPendingTasks: Bool {
        patternEchoTask != nil
            || waveRippleTask != nil
            || xylophoneTask != nil
            || tapToTryTask != nil
            || payoffTask != nil
            || greetingTask != nil
    }

    /// Computes per-bead Pattern Echo stagger so the entire sequence stays strictly `<= 1.2s`.
    public nonisolated static func echoStepNanoseconds(
        forFilledCount count: Int,
        timing: PatternTrainTimingConfig = .production
    ) -> UInt64 {
        count >= 5 ? timing.echoStepTightNanoseconds : timing.echoStepStandardNanoseconds
    }

    // MARK: - Tray Bead Drag & Tap-to-Try

    public func beginDrag(trayIndex: Int) {
        guard !isPaused, !isRoundComplete else { return }
        guard currentRound.trayChoices.indices.contains(trayIndex) else { return }

        cancelInFlightInteractionTasks()

        if draggingTrayIndex != trayIndex {
            draggingTrayIndex = trayIndex
            dragOffset = .zero
            isHoveringActiveSlot = false
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateDrag(
        offset: CGSize,
        dropPoint: CGPoint,
        activeSlotFrame: CGRect,
        snapMargin: CGFloat = CaterpillarPatternTrainController.minimumSnapRadius
    ) {
        guard !isPaused, draggingTrayIndex != nil else { return }
        dragOffset = offset
        isHoveringActiveSlot = isWithinMagneticZone(
            point: dropPoint,
            slotFrame: activeSlotFrame,
            snapMargin: snapMargin
        )
    }

    /// Evaluates drop against the active dashed tail slot with `>= 56pt` magnetic snap forgiveness.
    /// Returns `true` if the dropped bead matched the expected pattern segment.
    @discardableResult
    public func endDrag(
        trayIndex: Int,
        dropPoint: CGPoint,
        activeSlotFrame: CGRect,
        snapMargin: CGFloat = CaterpillarPatternTrainController.minimumSnapRadius
    ) -> Bool {
        defer {
            draggingTrayIndex = nil
            dragOffset = .zero
            isHoveringActiveSlot = false
        }

        guard !isPaused, !isRoundComplete else { return false }
        guard currentRound.trayChoices.indices.contains(trayIndex) else { return false }

        guard isWithinMagneticZone(point: dropPoint, slotFrame: activeSlotFrame, snapMargin: snapMargin) else {
            // Released far outside slot: gently glides back with zero sound penalty.
            return false
        }

        let chosenKind = currentRound.trayChoices[trayIndex]
        return resolveBeadAttempt(chosenKind)
    }

    /// Age-3 tap-to-try fallback: tapping a tray bead glides it cleanly to the active slot and
    /// runs the exact same match or gentle-return + Pattern Echo logic as dragging.
    public func tapTrayBead(at trayIndex: Int) {
        guard !isPaused, !isRoundComplete else { return }
        guard currentRound.trayChoices.indices.contains(trayIndex) else { return }

        cancelInFlightInteractionTasks()
        draggingTrayIndex = nil
        dragOffset = .zero
        isHoveringActiveSlot = false

        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)

        let chosenKind = currentRound.trayChoices[trayIndex]
        let glideDuration = timing.tapToTryGlideNanoseconds

        if glideDuration == 0 {
            _ = resolveBeadAttempt(chosenKind)
            return
        }

        flyingTrayIndex = trayIndex
        tapToTryTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: glideDuration)
            guard let self, !Task.isCancelled else { return }
            self.flyingTrayIndex = nil
            self.tapToTryTask = nil
            guard !self.isPaused, !self.isRoundComplete else { return }
            _ = self.resolveBeadAttempt(chosenKind)
        }
    }

    // MARK: - Xylophone & Post-Completion Layered Discoveries

    /// Tapping the caterpillar head plays the Musical Pattern Echo across all currently filled segments.
    public func tapCaterpillarHead() {
        guard !isPaused else { return }
        if isRoundComplete {
            tapCompletedToy()
            return
        }
        cancelInFlightInteractionTasks()
        context.haptics.playSoftImpact(intensity: 0.50)
        startPatternEcho()
    }

    /// Tapping any filled body segment plays its single pentatonic marimba note + gentle 4pt hop.
    public func tapFilledSegment(at index: Int) {
        guard !isPaused else { return }
        let segments = allFilledSegments
        guard segments.indices.contains(index) else { return }

        cancelInFlightInteractionTasks()
        let bead = segments[index]
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(bead.marimbaCue)
        xylophoneHopSegmentIndex = index

        let hopDuration = timing.xylophoneHopNanoseconds
        xylophoneTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: hopDuration)
            guard let self, !Task.isCancelled else { return }
            self.xylophoneHopSegmentIndex = nil
            self.xylophoneTask = nil
        }
    }

    /// Tapping the docked train or resting butterfly gives a calm 300ms–450ms greeting.
    public func tapCompletedToy() {
        guard !isPaused, isRoundComplete else { return }
        greetingTask?.cancel()
        greetingTask = nil

        context.haptics.playSoftImpact(intensity: 0.50)
        switch currentRound.payoff {
        case .gardenTrainChug:
            context.audio.playAcousticCue(.woodblockTap)
        case .butterflyUnfold:
            context.audio.playAcousticCue(.leafRustle)
        }

        isPostCompletionGreeting = true
        isHeadNodding = true

        let duration = timing.postCompletionGreetingNanoseconds
        greetingTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: duration)
            guard let self, !Task.isCancelled else { return }
            self.isPostCompletionGreeting = false
            self.isHeadNodding = false
            self.greetingTask = nil
        }
    }

    // MARK: - Child-Paced Next Train Advancement

    public func tapNextTrain() {
        guard !isPaused, isRoundComplete else { return }
        cancelAllPendingTasks()
        currentRound = currentRound.next
        clearRoundState()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    // MARK: - Core Pattern Resolution

    @discardableResult
    private func resolveBeadAttempt(_ kind: PatternBeadKind) -> Bool {
        guard let expected = expectedNextBeadKind else { return false }

        if kind == expected {
            filledTailBeads.append(kind)
            if isRoundComplete {
                commitRoundCompletion()
            } else {
                context.audio.playAcousticCue(.matchSnap)
                context.audio.playAcousticCue(kind.marimbaCue)
                context.haptics.playSoftImpact(intensity: 0.60)
                startWaveRipple()
            }
            return true
        } else {
            // Zero fail states: gentle glide back + Musical Pattern Echo.
            context.audio.playAcousticCue(.gentleGlideBack)
            startPatternEcho()
            return false
        }
    }

    private func startPatternEcho() {
        patternEchoTask?.cancel()
        patternEchoTask = nil

        let segments = allFilledSegments
        let stepDuration = Self.echoStepNanoseconds(forFilledCount: segments.count, timing: timing)
        let slotBeatDuration = min(stepDuration, timing.echoSlotBeatNanoseconds)
        let shouldHighlightSlot = !isRoundComplete

        patternEchoTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for (index, bead) in segments.enumerated() {
                guard !Task.isCancelled else { return }
                self.echoHighlightedSegmentIndex = index
                self.context.audio.playAcousticCue(bead.marimbaCue)
                try? await Task.sleep(nanoseconds: stepDuration)
            }
            guard !Task.isCancelled else { return }
            self.echoHighlightedSegmentIndex = nil

            if shouldHighlightSlot {
                self.echoHighlightActiveSlot = true
                try? await Task.sleep(nanoseconds: slotBeatDuration)
                guard !Task.isCancelled else { return }
                self.echoHighlightActiveSlot = false
            }
            self.patternEchoTask = nil
        }
    }

    private func startWaveRipple() {
        waveRippleTask?.cancel()
        waveRippleTask = nil

        let count = allFilledSegments.count
        let step = timing.waveRippleStepNanoseconds
        isHeadNodding = true

        waveRippleTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for index in 0..<count {
                guard !Task.isCancelled else { return }
                self.waveRippleSegmentIndex = index
                try? await Task.sleep(nanoseconds: step)
            }
            guard !Task.isCancelled else { return }
            self.waveRippleSegmentIndex = nil
            self.isHeadNodding = false
            self.waveRippleTask = nil
        }
    }

    private func commitRoundCompletion() {
        cancelInFlightInteractionTasks()
        draggingTrayIndex = nil
        dragOffset = .zero
        isHoveringActiveSlot = false
        flyingTrayIndex = nil

        completedRoundsCount += 1
        context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)
        context.haptics.playSoftImpact(intensity: 0.70)
        context.audio.playAcousticCue(.boardCompleteChime)

        payoffTask?.cancel()
        payoffTask = nil

        switch currentRound.payoff {
        case .gardenTrainChug:
            context.audio.playAcousticCue(.tractorRoll)
            completionPhase = .chugMoving
            showCloudPuffs = true
            let travelDuration = timing.chugTravelNanoseconds
            payoffTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: travelDuration)
                guard let self, !Task.isCancelled else { return }
                self.completionPhase = .chugDocked
                self.showCloudPuffs = false
                self.payoffTask = nil
            }

        case .butterflyUnfold:
            completionPhase = .butterflyWheelsTucking
            let tuckDuration = timing.butterflyWheelTuckNanoseconds
            payoffTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: tuckDuration)
                guard let self, !Task.isCancelled else { return }
                self.context.audio.playAcousticCue(.leafRustle)
                self.completionPhase = .butterflyUnfolded
                self.payoffTask = nil
            }
        }
    }

    private func isWithinMagneticZone(
        point: CGPoint,
        slotFrame: CGRect,
        snapMargin: CGFloat
    ) -> Bool {
        guard !slotFrame.isEmpty else { return false }
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        let expanded = slotFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
        let centerDistance = hypot(point.x - slotFrame.midX, point.y - slotFrame.midY)
        return expanded.contains(point) || centerDistance <= effectiveMargin
    }

    private func cancelInFlightInteractionTasks() {
        patternEchoTask?.cancel()
        patternEchoTask = nil
        echoHighlightedSegmentIndex = nil
        echoHighlightActiveSlot = false

        waveRippleTask?.cancel()
        waveRippleTask = nil
        waveRippleSegmentIndex = nil

        xylophoneTask?.cancel()
        xylophoneTask = nil
        xylophoneHopSegmentIndex = nil

        tapToTryTask?.cancel()
        tapToTryTask = nil
        flyingTrayIndex = nil

        isHeadNodding = false
    }

    private func cancelAllPendingTasks() {
        cancelInFlightInteractionTasks()

        payoffTask?.cancel()
        payoffTask = nil

        greetingTask?.cancel()
        greetingTask = nil
        isPostCompletionGreeting = false
    }

    private func clearRoundState() {
        filledTailBeads.removeAll()
        draggingTrayIndex = nil
        dragOffset = .zero
        isHoveringActiveSlot = false
        flyingTrayIndex = nil
        echoHighlightedSegmentIndex = nil
        echoHighlightActiveSlot = false
        waveRippleSegmentIndex = nil
        xylophoneHopSegmentIndex = nil
        isHeadNodding = false
        completionPhase = .idle
        showCloudPuffs = false
        isPostCompletionGreeting = false
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingTrayIndex = nil
        dragOffset = .zero
        isHoveringActiveSlot = false
        flyingTrayIndex = nil
        showCloudPuffs = false
        cancelAllPendingTasks()

        // If interrupted mid-payoff, settle cleanly to the static resting state.
        if isRoundComplete {
            switch currentRound.payoff {
            case .gardenTrainChug:
                completionPhase = .chugDocked
            case .butterflyUnfold:
                completionPhase = .butterflyUnfolded
            }
        }
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelAllPendingTasks()
        currentRound = .round1
        clearRoundState()
    }

    public func onExit() {
        isPaused = true
        cancelAllPendingTasks()
        draggingTrayIndex = nil
        dragOffset = .zero
        isHoveringActiveSlot = false
        flyingTrayIndex = nil
        showCloudPuffs = false
        context.audio.stopAllForCurrentGame()
    }
}
