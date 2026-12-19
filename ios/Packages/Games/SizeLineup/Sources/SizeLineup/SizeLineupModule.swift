import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Size Lineup — Montessori Seriation (`size-lineup`).
/// Toddlers line up wooden nesting dolls, carved pine trees, and turned wooden bowls
/// from shortest to tallest on stepped wooden pedestals.
public struct SizeLineupModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "size-lineup",
        title: "Size Lineup",
        accessibilityLabel: "Size Lineup",
        parentDescription: "A calm Montessori seriation toybox where toddlers line up nesting dolls, carved wooden pine trees, and stacking bowls from shortest to tallest on stepped wooden pedestals.",
        developmentalDomains: [
            .matchingAndSorting,
            .spatialAndFineMotor,
            .causeAndEffect,
            .earlyCounting
        ],
        tileTint: .ochre,
        tileArtworkName: "size-lineup-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(SizeLineupTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = SizeLineupController(context: context)
        return MiniGameSession(
            rootView: AnyView(SizeLineupView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Toy Sets & Curated Rounds

public enum SizeLineupToySet: String, CaseIterable, Hashable, Sendable {
    case nestingDolls
    case pineTrees
    case woodenBowls

    public var accessibilitySingularName: String {
        switch self {
        case .nestingDolls: return "wooden nesting doll"
        case .pineTrees: return "carved pine tree"
        case .woodenBowls: return "turned wooden bowl"
        }
    }
}

public enum SizeLineupRound: Int, CaseIterable, Hashable, Sendable {
    case round1 = 0
    case round2 = 1
    case round3 = 2
    case round4 = 3
    case round5 = 4

    public var next: SizeLineupRound {
        switch self {
        case .round1: return .round2
        case .round2: return .round3
        case .round3: return .round4
        case .round4: return .round5
        case .round5: return .round1
        }
    }

    public var itemCount: Int {
        switch self {
        case .round1, .round2: return 3
        case .round3, .round4: return 4
        case .round5: return 5
        }
    }

    public var toySet: SizeLineupToySet {
        switch self {
        case .round1, .round4: return .nestingDolls
        case .round2, .round5: return .pineTrees
        case .round3: return .woodenBowls
        }
    }

    public var showsSilhouettes: Bool {
        switch self {
        case .round1, .round2, .round3: return true
        case .round4, .round5: return false
        }
    }

    /// Deterministic scrambled tray order of `sizeRank` values (`0..<itemCount`),
    /// guaranteed never to be already sorted left-to-right.
    public var scrambledTrayOrder: [Int] {
        switch self {
        case .round1: return [1, 2, 0]
        case .round2: return [2, 0, 1]
        case .round3: return [2, 0, 3, 1]
        case .round4: return [1, 3, 0, 2]
        case .round5: return [3, 0, 4, 1, 2]
        }
    }

    /// Ascending pentatonic marimba cues for pedestals `0..<itemCount`.
    public var scaleCues: [CalmAcousticCue] {
        (0..<itemCount).map { SizeLineupController.marimbaCue(forPedestal: $0) }
    }
}

// MARK: - Drag Source

public enum SizeLineupDragSource: Equatable, Hashable, Sendable {
    case tray(slotIndex: Int)
    case pedestal(pedestalIndex: Int)
}

public struct SizeLineupActiveDrag: Equatable, Sendable {
    public let source: SizeLineupDragSource
    public let itemRank: Int

    public init(source: SizeLineupDragSource, itemRank: Int) {
        self.source = source
        self.itemRank = itemRank
    }
}

// MARK: - Timing Configuration

public struct SizeLineupTimingConfig: Sendable {
    public let scaleStepStandardNanoseconds: UInt64
    public let scaleStepFiveItemsNanoseconds: UInt64
    public let singleHopNanoseconds: UInt64
    public let wobbleDurationNanoseconds: UInt64
    public let rimHighlightDurationNanoseconds: UInt64
    public let tapToTryGlideNanoseconds: UInt64

    public static let production = SizeLineupTimingConfig(
        scaleStepStandardNanoseconds: 180_000_000,
        scaleStepFiveItemsNanoseconds: 165_000_000,
        singleHopNanoseconds: 300_000_000,
        wobbleDurationNanoseconds: 350_000_000,
        rimHighlightDurationNanoseconds: 300_000_000,
        tapToTryGlideNanoseconds: 340_000_000
    )

    public init(
        scaleStepStandardNanoseconds: UInt64,
        scaleStepFiveItemsNanoseconds: UInt64,
        singleHopNanoseconds: UInt64,
        wobbleDurationNanoseconds: UInt64,
        rimHighlightDurationNanoseconds: UInt64,
        tapToTryGlideNanoseconds: UInt64
    ) {
        self.scaleStepStandardNanoseconds = scaleStepStandardNanoseconds
        self.scaleStepFiveItemsNanoseconds = scaleStepFiveItemsNanoseconds
        self.singleHopNanoseconds = singleHopNanoseconds
        self.wobbleDurationNanoseconds = wobbleDurationNanoseconds
        self.rimHighlightDurationNanoseconds = rimHighlightDurationNanoseconds
        self.tapToTryGlideNanoseconds = tapToTryGlideNanoseconds
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class SizeLineupController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 44
    private static let completedRoundsStorageKey = "completedRoundsCount"

    private let context: MiniGameContext
    private let timing: SizeLineupTimingConfig

    private var rimHighlightTask: Task<Void, Never>?
    private var wobbleTask: Task<Void, Never>?
    private var singleHopTask: Task<Void, Never>?
    private var tapGlideTask: Task<Void, Never>?
    private var scalePayoffTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var currentRound: SizeLineupRound = .round1

    /// Fixed-length slots in the lower tray (`nil` when that slot's item sits on a pedestal).
    public private(set) var traySlots: [Int?] = []

    /// Fixed-length occupants on pedestals `0..<itemCount` (`nil` when empty).
    public private(set) var pedestalOccupants: [Int?] = []

    /// Maps each item `sizeRank` to its original tray slot index so tap-to-return feels grounded.
    private var homeTraySlotByRank: [Int: Int] = [:]

    // Active drag & tap-to-place state
    public private(set) var activeDrag: SizeLineupActiveDrag?
    public private(set) var dragOffset: CGSize = .zero
    public private(set) var hoveredPedestalIndex: Int?
    public private(set) var flyingTraySlotIndex: Int?

    // Discrete feedback & payoff states (zero idle motion, zero repeating timers)
    public private(set) var highlightedPedestalIndex: Int?
    public private(set) var wobblingPedestalIndex: Int?
    public private(set) var hoppingPedestalIndex: Int?
    public private(set) var showSunbeamArch = false
    public private(set) var showBlossomMotes = false
    public private(set) var completedRoundsCount: Int

    public init(
        context: MiniGameContext,
        timing: SizeLineupTimingConfig = .production
    ) {
        self.context = context
        self.timing = timing
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
        setupRoundState(for: .round1)
    }

    // MARK: - Derived State

    public var isRoundComplete: Bool {
        let count = currentRound.itemCount
        guard pedestalOccupants.count == count else { return false }
        return (0..<count).allSatisfy { pedestalOccupants[$0] == $0 }
    }

    public func isPedestalLocked(_ pedestalIndex: Int) -> Bool {
        guard pedestalOccupants.indices.contains(pedestalIndex) else { return false }
        return pedestalOccupants[pedestalIndex] == pedestalIndex
    }

    public func isPedestalWronglyOccupied(_ pedestalIndex: Int) -> Bool {
        guard pedestalOccupants.indices.contains(pedestalIndex),
              let occupant = pedestalOccupants[pedestalIndex]
        else { return false }
        return occupant != pedestalIndex
    }

    public var hasPendingTasks: Bool {
        rimHighlightTask != nil
            || wobbleTask != nil
            || singleHopTask != nil
            || tapGlideTask != nil
            || scalePayoffTask != nil
    }

    public nonisolated static func marimbaCue(forPedestal pedestalIndex: Int) -> CalmAcousticCue {
        switch pedestalIndex {
        case 0: return .marimbaC4
        case 1: return .marimbaD4
        case 2: return .marimbaE4
        case 3: return .marimbaG4
        default: return .marimbaA4
        }
    }

    public nonisolated static func scaleStepNanoseconds(
        forItemCount count: Int,
        timing: SizeLineupTimingConfig = .production
    ) -> UInt64 {
        count >= 5 ? timing.scaleStepFiveItemsNanoseconds : timing.scaleStepStandardNanoseconds
    }

    // MARK: - Drag Interaction

    public func beginDrag(from source: SizeLineupDragSource) {
        guard !isPaused, !isRoundComplete else { return }
        guard let itemRank = itemRank(at: source) else { return }

        if case .pedestal(let idx) = source, isPedestalLocked(idx) {
            // Correctly locked items stay securely in place.
            return
        }

        cancelInFlightInteractionTasks()

        if activeDrag?.source != source {
            activeDrag = SizeLineupActiveDrag(source: source, itemRank: itemRank)
            dragOffset = .zero
            hoveredPedestalIndex = nil
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateDrag(
        offset: CGSize,
        dropPoint: CGPoint,
        pedestalFrames: [Int: CGRect],
        snapMargin: CGFloat = SizeLineupController.minimumSnapRadius
    ) {
        guard !isPaused, activeDrag != nil else { return }
        dragOffset = offset
        hoveredPedestalIndex = nearestPedestalIndex(
            to: dropPoint,
            pedestalFrames: pedestalFrames,
            snapMargin: snapMargin
        )
    }

    /// Evaluates drop against pedestal drop zones with `>= 44pt` magnetic snap radius.
    /// Returns `true` if the dropped item landed on its right-sized pedestal.
    @discardableResult
    public func endDrag(
        dropPoint: CGPoint,
        pedestalFrames: [Int: CGRect],
        snapMargin: CGFloat = SizeLineupController.minimumSnapRadius
    ) -> Bool {
        guard let drag = activeDrag else {
            resetDragState()
            return false
        }
        defer { resetDragState() }

        guard !isPaused, !isRoundComplete else { return false }
        guard let targetPedestal = nearestPedestalIndex(
            to: dropPoint,
            pedestalFrames: pedestalFrames,
            snapMargin: snapMargin
        ) else {
            // Released outside all pedestals: gently glides back with zero sound penalty.
            return false
        }

        return placeItem(drag.itemRank, from: drag.source, ontoPedestal: targetPedestal)
    }

    // MARK: - Tap Accessibility Fallbacks & Xylophone Play

    /// Tapping an item in the lower tray smoothly glides it to the leftmost empty pedestal
    /// (or leftmost wrongly occupied pedestal if all are filled).
    public func tapTrayItem(at slotIndex: Int) {
        guard !isPaused, !isRoundComplete else { return }
        guard traySlots.indices.contains(slotIndex), let itemRank = traySlots[slotIndex] else { return }
        guard let targetPedestal = preferredTapTargetPedestal() else { return }

        cancelInFlightInteractionTasks()
        resetDragState()

        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)

        let glideDuration = timing.tapToTryGlideNanoseconds
        if glideDuration == 0 {
            _ = placeItem(itemRank, from: .tray(slotIndex: slotIndex), ontoPedestal: targetPedestal)
            return
        }

        flyingTraySlotIndex = slotIndex
        tapGlideTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: glideDuration)
            guard let self, !Task.isCancelled else { return }
            self.flyingTraySlotIndex = nil
            self.tapGlideTask = nil
            guard !self.isPaused, !self.isRoundComplete else { return }
            _ = self.placeItem(itemRank, from: .tray(slotIndex: slotIndex), ontoPedestal: targetPedestal)
        }
    }

    /// Tapping an item on a pedestal:
    /// - If correctly locked (during play or post-completion): plays its ascending marimba note + gentle 4pt hop.
    /// - If wrongly placed: gently returns it to its open tray slot.
    public func tapPedestalItem(at pedestalIndex: Int) {
        guard !isPaused else { return }
        guard pedestalOccupants.indices.contains(pedestalIndex),
              let occupant = pedestalOccupants[pedestalIndex]
        else { return }

        if isPedestalLocked(pedestalIndex) {
            playSinglePedestalNoteAndHop(pedestalIndex: pedestalIndex)
        } else {
            returnWronglyPlacedItemToTray(fromPedestal: pedestalIndex, itemRank: occupant)
        }
    }

    /// Full-size wooden Replay Scale button (post-completion).
    public func tapReplayScale() {
        guard !isPaused, isRoundComplete else { return }
        cancelInFlightInteractionTasks()
        context.haptics.playSoftImpact(intensity: 0.55)
        startAscendingScaleSequence(includeChime: false)
    }

    /// Child-paced Next Lineup button (post-completion).
    public func tapNextLineup() {
        guard !isPaused, isRoundComplete else { return }
        cancelAllPendingTasks()
        let next = currentRound.next
        currentRound = next
        setupRoundState(for: next)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    // MARK: - Placement, Wobble & Swap Core Logic

    @discardableResult
    private func placeItem(
        _ itemRank: Int,
        from source: SizeLineupDragSource,
        ontoPedestal targetPedestal: Int
    ) -> Bool {
        guard pedestalOccupants.indices.contains(targetPedestal) else { return false }

        // Dropping onto its own current misplaced pedestal: no-op, stays put calmly.
        if case .pedestal(let sourcePedestal) = source, sourcePedestal == targetPedestal {
            return false
        }

        // Dropping onto an already-locked correct pedestal: gently glide incoming object back (zero penalty).
        if isPedestalLocked(targetPedestal) {
            return false
        }

        if let displacedRank = pedestalOccupants[targetPedestal] {
            // Direct Swap with wrongly-placed occupant!
            pedestalOccupants[targetPedestal] = itemRank
            switch source {
            case .tray(let slotIndex):
                if traySlots.indices.contains(slotIndex) {
                    traySlots[slotIndex] = displacedRank
                }
            case .pedestal(let sourcePedestal):
                if pedestalOccupants.indices.contains(sourcePedestal) {
                    pedestalOccupants[sourcePedestal] = displacedRank
                }
            }

            let incomingMatched = (itemRank == targetPedestal)
            if isRoundComplete {
                commitRoundCompletion()
                return true
            }

            if incomingMatched {
                triggerRimHighlight(at: targetPedestal)
                context.audio.playAcousticCue(.matchSnap)
                context.audio.playAcousticCue(Self.marimbaCue(forPedestal: targetPedestal))
                context.haptics.playSoftImpact(intensity: 0.60)
            } else {
                triggerSoftWobble(at: targetPedestal)
                context.audio.playAcousticCue(.gentleGlideBack)
                context.haptics.playSoftImpact(intensity: 0.50)
            }

            // If swap happened between two pedestals and the displaced item landed on its own match,
            // highlight that pedestal too without extra noise.
            if case .pedestal(let sourcePedestal) = source,
               displacedRank == sourcePedestal,
               !incomingMatched {
                triggerRimHighlight(at: sourcePedestal)
            }

            return incomingMatched
        } else {
            // Target pedestal is empty.
            clearSource(source)
            pedestalOccupants[targetPedestal] = itemRank

            if itemRank == targetPedestal {
                if isRoundComplete {
                    commitRoundCompletion()
                } else {
                    triggerRimHighlight(at: targetPedestal)
                    context.audio.playAcousticCue(.matchSnap)
                    context.audio.playAcousticCue(Self.marimbaCue(forPedestal: targetPedestal))
                    context.haptics.playSoftImpact(intensity: 0.60)
                }
                return true
            } else {
                triggerSoftWobble(at: targetPedestal)
                context.audio.playAcousticCue(.gentleGlideBack)
                context.haptics.playSoftImpact(intensity: 0.50)
                return false
            }
        }
    }

    private func returnWronglyPlacedItemToTray(fromPedestal pedestalIndex: Int, itemRank: Int) {
        cancelInFlightInteractionTasks()
        pedestalOccupants[pedestalIndex] = nil

        if let homeSlot = homeTraySlotByRank[itemRank],
           traySlots.indices.contains(homeSlot),
           traySlots[homeSlot] == nil {
            traySlots[homeSlot] = itemRank
        } else if let openSlot = traySlots.firstIndex(where: { $0 == nil }) {
            traySlots[openSlot] = itemRank
        }

        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.gentleGlideBack)
    }

    private func playSinglePedestalNoteAndHop(pedestalIndex: Int) {
        cancelInFlightInteractionTasks()
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(Self.marimbaCue(forPedestal: pedestalIndex))
        hoppingPedestalIndex = pedestalIndex

        let hopDuration = timing.singleHopNanoseconds
        singleHopTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: hopDuration)
            guard let self, !Task.isCancelled else { return }
            self.hoppingPedestalIndex = nil
            self.singleHopTask = nil
        }
    }

    private func commitRoundCompletion() {
        cancelInFlightInteractionTasks()
        resetDragState()

        completedRoundsCount += 1
        context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)
        context.haptics.playSoftImpact(intensity: 0.70)

        showSunbeamArch = true
        showBlossomMotes = true
        startAscendingScaleSequence(includeChime: true)
    }

    private func startAscendingScaleSequence(includeChime: Bool) {
        scalePayoffTask?.cancel()
        scalePayoffTask = nil

        if includeChime {
            context.audio.playAcousticCue(.boardCompleteChime)
        }

        let count = currentRound.itemCount
        let stepDuration = Self.scaleStepNanoseconds(forItemCount: count, timing: timing)

        scalePayoffTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for index in 0..<count {
                guard !Task.isCancelled else { return }
                self.hoppingPedestalIndex = index
                self.context.audio.playAcousticCue(Self.marimbaCue(forPedestal: index))
                try? await Task.sleep(nanoseconds: stepDuration)
            }
            guard !Task.isCancelled else { return }
            self.hoppingPedestalIndex = nil
            self.scalePayoffTask = nil
        }
    }

    private func triggerRimHighlight(at pedestalIndex: Int) {
        rimHighlightTask?.cancel()
        highlightedPedestalIndex = pedestalIndex
        let duration = timing.rimHighlightDurationNanoseconds
        rimHighlightTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: duration)
            guard let self, !Task.isCancelled else { return }
            self.highlightedPedestalIndex = nil
            self.rimHighlightTask = nil
        }
    }

    private func triggerSoftWobble(at pedestalIndex: Int) {
        wobbleTask?.cancel()
        wobblingPedestalIndex = pedestalIndex
        let duration = timing.wobbleDurationNanoseconds
        wobbleTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: duration)
            guard let self, !Task.isCancelled else { return }
            self.wobblingPedestalIndex = nil
            self.wobbleTask = nil
        }
    }

    // MARK: - Helpers

    private func setupRoundState(for round: SizeLineupRound) {
        let scrambled = round.scrambledTrayOrder
        traySlots = scrambled.map { Optional($0) }
        pedestalOccupants = Array(repeating: nil, count: round.itemCount)
        homeTraySlotByRank = Dictionary(
            uniqueKeysWithValues: scrambled.enumerated().map { ($0.element, $0.offset) }
        )
        resetDragState()
        highlightedPedestalIndex = nil
        wobblingPedestalIndex = nil
        hoppingPedestalIndex = nil
        showSunbeamArch = false
        showBlossomMotes = false
    }

    private func itemRank(at source: SizeLineupDragSource) -> Int? {
        switch source {
        case .tray(let slotIndex):
            guard traySlots.indices.contains(slotIndex) else { return nil }
            return traySlots[slotIndex]
        case .pedestal(let pedestalIndex):
            guard pedestalOccupants.indices.contains(pedestalIndex) else { return nil }
            return pedestalOccupants[pedestalIndex]
        }
    }

    private func clearSource(_ source: SizeLineupDragSource) {
        switch source {
        case .tray(let slotIndex):
            if traySlots.indices.contains(slotIndex) {
                traySlots[slotIndex] = nil
            }
        case .pedestal(let pedestalIndex):
            if pedestalOccupants.indices.contains(pedestalIndex) {
                pedestalOccupants[pedestalIndex] = nil
            }
        }
    }

    private func preferredTapTargetPedestal() -> Int? {
        if let emptyIndex = pedestalOccupants.firstIndex(where: { $0 == nil }) {
            return emptyIndex
        }
        return (0..<currentRound.itemCount).first(where: { isPedestalWronglyOccupied($0) })
    }

    private func nearestPedestalIndex(
        to point: CGPoint,
        pedestalFrames: [Int: CGRect],
        snapMargin: CGFloat
    ) -> Int? {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        var bestIndex: Int?
        var bestDistance = CGFloat.greatestFiniteMagnitude

        for (index, frame) in pedestalFrames {
            guard !frame.isEmpty, pedestalOccupants.indices.contains(index) else { continue }
            let expanded = frame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
            let distance = hypot(point.x - frame.midX, point.y - frame.midY)
            if expanded.contains(point) || distance <= effectiveMargin {
                if distance < bestDistance {
                    bestDistance = distance
                    bestIndex = index
                }
            }
        }
        return bestIndex
    }

    private func resetDragState() {
        activeDrag = nil
        dragOffset = .zero
        hoveredPedestalIndex = nil
        flyingTraySlotIndex = nil
    }

    private func cancelInFlightInteractionTasks() {
        rimHighlightTask?.cancel()
        rimHighlightTask = nil
        highlightedPedestalIndex = nil

        wobbleTask?.cancel()
        wobbleTask = nil
        wobblingPedestalIndex = nil

        singleHopTask?.cancel()
        singleHopTask = nil

        tapGlideTask?.cancel()
        tapGlideTask = nil
        flyingTraySlotIndex = nil

        scalePayoffTask?.cancel()
        scalePayoffTask = nil
        hoppingPedestalIndex = nil
    }

    private func cancelAllPendingTasks() {
        cancelInFlightInteractionTasks()
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        resetDragState()
        cancelAllPendingTasks()
        if isRoundComplete {
            showSunbeamArch = true
            showBlossomMotes = true
        }
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelAllPendingTasks()
        currentRound = .round1
        setupRoundState(for: .round1)
    }

    public func onExit() {
        isPaused = true
        cancelAllPendingTasks()
        resetDragState()
        context.audio.stopAllForCurrentGame()
    }
}
