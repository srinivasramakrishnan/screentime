import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Balance Scale Bridge (`balance-scale-bridge`).
/// A chunky painted-wood under-slung balance scale spanning a quiet creek where toddlers
/// add and remove unit blocks to level the bridge and help a little woodland friend cross.
public struct BalanceScaleBridgeModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "balance-scale-bridge",
        title: "Balance Bridge",
        accessibilityLabel: "Balance Scale Bridge",
        parentDescription: "A chunky wooden balance scale spanning a quiet creek where toddlers add and remove unit blocks to level the bridge and help a little woodland friend cross.",
        developmentalDomains: [
            .earlyCounting,
            .causeAndEffect,
            .spatialAndFineMotor,
            .calmImagination
        ],
        tileTint: .dustySky,
        tileArtworkName: "balance-scale-bridge-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(BalanceScaleBridgeTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = BalanceScaleBridgeController(context: context)
        return MiniGameSession(
            rootView: AnyView(BalanceScaleBridgeView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Curated Rounds & Models

public enum BridgeWoodlandFriend: String, CaseIterable, Hashable, Sendable {
    case rabbit
    case duckling
    case foxCub
    case squirrel
    case lamb

    public var accessibilityName: String {
        switch self {
        case .rabbit: return "Woodland Rabbit"
        case .duckling: return "Meadow Duckling"
        case .foxCub: return "Little Fox Cub"
        case .squirrel: return "Foraging Squirrel"
        case .lamb: return "Tiny Lamb"
        }
    }
}

public enum BridgeDestinationProp: String, CaseIterable, Hashable, Sendable {
    case carrotPatch
    case lilyPadNook
    case mossyLog
    case oakStump
    case cloverMeadow

    public var accessibilityName: String {
        switch self {
        case .carrotPatch: return "Carrot patch"
        case .lilyPadNook: return "Lily-pad water nook"
        case .mossyLog: return "Mossy hollow log"
        case .oakStump: return "Oak stump with acorns"
        case .cloverMeadow: return "Clover meadow tuft"
        }
    }
}

/// Five curated early-numeracy rounds cycling `2 -> 3 -> 1 -> 4 -> 5 -> 2`.
public enum BridgeRound: Int, CaseIterable, Hashable, Sendable {
    case round1 = 0
    case round2 = 1
    case round3 = 2
    case round4 = 3
    case round5 = 4

    public var next: BridgeRound {
        switch self {
        case .round1: return .round2
        case .round2: return .round3
        case .round3: return .round4
        case .round4: return .round5
        case .round5: return .round1
        }
    }

    public var targetCount: Int {
        switch self {
        case .round1: return 2
        case .round2: return 3
        case .round3: return 1
        case .round4: return 4
        case .round5: return 5
        }
    }

    /// Supply pile count: `targetCount + 2` (capped at 6, minimum 4) so toddlers can always
    /// solve the balance AND experiment with over-tipping.
    public var supplyCount: Int {
        min(max(targetCount + 2, 4), 6)
    }

    public var friend: BridgeWoodlandFriend {
        switch self {
        case .round1: return .rabbit
        case .round2: return .duckling
        case .round3: return .foxCub
        case .round4: return .squirrel
        case .round5: return .lamb
        }
    }

    public var destinationProp: BridgeDestinationProp {
        switch self {
        case .round1: return .carrotPatch
        case .round2: return .lilyPadNook
        case .round3: return .mossyLog
        case .round4: return .oakStump
        case .round5: return .cloverMeadow
        }
    }

    public var friendCue: CalmAcousticCue {
        switch self {
        case .round1: return .rabbitHop
        case .round2: return .duckQuack
        case .round3: return .foxYip
        case .round4: return .squirrelChirp
        case .round5: return .sheepSoft
        }
    }
}

public enum FriendCrossingPhase: Equatable, Sendable {
    case waitingOnLeft
    case crossingBridge
    case restingOnRight
}

// MARK: - Controller

@MainActor
@Observable
public final class BalanceScaleBridgeController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 56
    public nonisolated static let minBeamAngleDegrees: Double = -16.0
    public nonisolated static let maxBeamAngleDegrees: Double = 14.0

    public nonisolated static let defaultLevelLockDelayNanoseconds: UInt64 = 450_000_000
    private static let completedRoundsStorageKey = "completedRoundsCount"
    private static let dotHintStepNanoseconds: UInt64 = 160_000_000
    private static let dotHintHoldNanoseconds: UInt64 = 200_000_000
    private static let haloSettleDelayNanoseconds: UInt64 = 350_000_000
    private static let crossingArrivalDelayNanoseconds: UInt64 = 400_000_000
    private static let friendNodDurationNanoseconds: UInt64 = 340_000_000

    private let context: MiniGameContext
    private let levelLockDelayNanoseconds: UInt64
    private var levelLockTask: Task<Void, Never>?
    private var dotHintTask: Task<Void, Never>?
    private var crossingTask: Task<Void, Never>?
    private var friendNodTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var currentRound: BridgeRound = .round1
    /// Ordered IDs (`0..<supplyCount`) currently sitting in the right wooden cradle bowl.
    public private(set) var placedBlockIDs: [Int] = []
    public private(set) var draggingBlockID: Int?
    public private(set) var dragOffset: CGSize = .zero
    public private(set) var isDraggingFromBowl = false
    public private(set) var bowlDragOffset: CGSize = .zero

    public private(set) var isRoundComplete = false
    public private(set) var showFulcrumHalo = false
    public private(set) var friendPhase: FriendCrossingPhase = .waitingOnLeft
    public private(set) var isFriendNodding = false
    public private(set) var dotHintCount: Int?
    public private(set) var completedRoundsCount: Int

    public init(
        context: MiniGameContext,
        levelLockDelayNanoseconds: UInt64 = BalanceScaleBridgeController.defaultLevelLockDelayNanoseconds
    ) {
        self.context = context
        self.levelLockDelayNanoseconds = levelLockDelayNanoseconds
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
    }

    // MARK: - Derived State

    public var allSupplyBlockIDs: [Int] {
        Array(0..<currentRound.supplyCount)
    }

    public var availableSupplyBlockIDs: [Int] {
        allSupplyBlockIDs.filter { !placedBlockIDs.contains($0) }
    }

    public var rightCount: Int {
        placedBlockIDs.count
    }

    public var targetCount: Int {
        currentRound.targetCount
    }

    public var isOverTipped: Bool {
        rightCount > targetCount
    }

    public var isLeveled: Bool {
        rightCount == targetCount
    }

    public var topmostExcessBlockID: Int? {
        isOverTipped ? placedBlockIDs.last : nil
    }

    /// Beam angle in degrees, strictly clamped to `[-16°, +14°]`.
    public var beamAngleDegrees: Double {
        Self.beamAngleDegrees(rightCount: rightCount, targetCount: targetCount)
    }

    /// Number of carved subitizing dots currently illuminated on the left target weight block.
    public var filledSubitizingDotCount: Int {
        if let dotHintCount {
            return min(dotHintCount, targetCount)
        }
        return min(rightCount, targetCount)
    }

    public var hasPendingTasks: Bool {
        levelLockTask != nil || dotHintTask != nil || crossingTask != nil || friendNodTask != nil
    }

    /// Pure deterministic balance-beam tilt physics, clamped to `[-16°, +14°]`.
    /// - Negative angles tilt the left (target weight) side down.
    /// - `0°` is flush horizontal level.
    /// - Positive angles (`+8°...+14°`) gently over-tip the right cradle when `rightCount > targetCount`.
    public nonisolated static func beamAngleDegrees(rightCount: Int, targetCount: Int) -> Double {
        let safeTarget = max(targetCount, 1)
        let safeRight = max(rightCount, 0)
        if safeRight == safeTarget {
            return 0.0
        }
        if safeRight < safeTarget {
            let proportion = Double(safeRight - safeTarget) / Double(max(safeTarget, 2))
            let angle = proportion * 16.0
            return min(0.0, max(minBeamAngleDegrees, angle))
        } else {
            let excess = safeRight - safeTarget
            let overTipAngle = 8.0 + Double(excess - 1) * 3.0
            return min(maxBeamAngleDegrees, max(8.0, overTipAngle))
        }
    }

    /// Ascending pentatonic marimba counting tone for counts 1...5; heavy wooden thud for over-tip.
    public nonisolated static func acousticCueForBlockCount(_ count: Int, targetCount: Int) -> CalmAcousticCue {
        guard count <= targetCount else {
            return .acornDrop
        }
        switch count {
        case 1: return .marimbaC4
        case 2: return .marimbaD4
        case 3: return .marimbaE4
        case 4: return .marimbaG4
        case 5: return .marimbaA4
        default: return .acornDrop
        }
    }

    // MARK: - Supply Tray: Forgiving Drag & Tap-to-Add

    public func beginDrag(blockID: Int) {
        guard !isPaused, !isRoundComplete else { return }
        guard availableSupplyBlockIDs.contains(blockID) else { return }
        if draggingBlockID != blockID {
            draggingBlockID = blockID
            dragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateDrag(offset: CGSize) {
        guard !isPaused, draggingBlockID != nil else { return }
        dragOffset = offset
    }

    /// Evaluates drop against the right cradle bowl frame with `>= 56pt` magnetic snap forgiveness.
    @discardableResult
    public func endDrag(
        blockID: Int,
        dropPoint: CGPoint,
        rightBowlFrame: CGRect,
        snapMargin: CGFloat = BalanceScaleBridgeController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingBlockID = nil
            dragOffset = .zero
        }

        guard !isPaused, !isRoundComplete, availableSupplyBlockIDs.contains(blockID) else {
            return false
        }

        let expanded = rightBowlFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
        let centerDistance = hypot(dropPoint.x - rightBowlFrame.midX, dropPoint.y - rightBowlFrame.midY)
        if !rightBowlFrame.isEmpty && (expanded.contains(dropPoint) || centerDistance <= effectiveMargin) {
            placeBlockInBowl(blockID)
            return true
        }

        // Zero fail states: gently glide back to supply pile.
        context.audio.playAcousticCue(.gentleGlideBack)
        return false
    }

    /// Age-3 tap-to-add fallback: tapping any supply block glides it into the right cradle bowl.
    public func tapSupplyBlock(blockID: Int) {
        guard !isPaused, !isRoundComplete else { return }
        guard availableSupplyBlockIDs.contains(blockID) else { return }
        draggingBlockID = nil
        dragOffset = .zero
        placeBlockInBowl(blockID)
    }

    // MARK: - Right Cradle Bowl: Unified Tap & Drag-Off Removal

    public func beginBowlDrag() {
        guard !isPaused, !isRoundComplete, !placedBlockIDs.isEmpty else { return }
        if !isDraggingFromBowl {
            isDraggingFromBowl = true
            bowlDragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateBowlDrag(offset: CGSize) {
        guard !isPaused, isDraggingFromBowl else { return }
        bowlDragOffset = offset
    }

    /// Completes a drag-off gesture on the right bowl. Any intentional drag (`>= 24pt`) or tap removes the top block.
    @discardableResult
    public func endBowlDrag(translation: CGSize) -> Bool {
        defer {
            isDraggingFromBowl = false
            bowlDragOffset = .zero
        }
        guard !isPaused, !isRoundComplete, !placedBlockIDs.isEmpty else { return false }
        let distance = hypot(translation.width, translation.height)
        if distance >= 24 {
            return removeTopBlock()
        }
        return false
    }

    /// Removes the topmost block from the right wooden cradle bowl and returns it to the supply tray.
    @discardableResult
    public func removeTopBlock() -> Bool {
        isDraggingFromBowl = false
        bowlDragOffset = .zero
        guard !isPaused, !isRoundComplete, !placedBlockIDs.isEmpty else { return false }
        dotHintTask?.cancel()
        dotHintTask = nil
        dotHintCount = nil

        placedBlockIDs.removeLast()
        levelLockTask?.cancel()
        levelLockTask = nil
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)

        if rightCount == targetCount {
            scheduleLevelLockAndCrossing()
        }
        return true
    }

    // MARK: - Layered Discoveries

    /// Tapping the big left target weight block illuminates its carved subitizing dots cumulatively (`1..N`).
    public func tapTargetWeightBlock() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)

        dotHintTask?.cancel()
        let totalDots = targetCount
        dotHintTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for step in 1...totalDots {
                guard !Task.isCancelled else { return }
                self.dotHintCount = step
                try? await Task.sleep(nanoseconds: Self.dotHintStepNanoseconds)
            }
            guard !Task.isCancelled else { return }
            try? await Task.sleep(nanoseconds: Self.dotHintHoldNanoseconds)
            guard !Task.isCancelled else { return }
            self.dotHintCount = nil
            self.dotHintTask = nil
        }
    }

    /// Tapping the waiting (left bank) or resting (right bank) woodland friend gives a calm 300ms nod + animal cue.
    public func tapWoodlandFriend() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(currentRound.friendCue)
        isFriendNodding = true

        friendNodTask?.cancel()
        friendNodTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.friendNodDurationNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isFriendNodding = false
            self.friendNodTask = nil
        }
    }

    // MARK: - Child-Paced Next Bridge Advancement

    public func tapNextBridge() {
        guard !isPaused, isRoundComplete else { return }
        cancelPendingTasks()
        currentRound = currentRound.next
        clearRoundState()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    // MARK: - Internal State Transitions

    private func placeBlockInBowl(_ blockID: Int) {
        guard !placedBlockIDs.contains(blockID) else { return }
        dotHintTask?.cancel()
        dotHintTask = nil
        dotHintCount = nil
        levelLockTask?.cancel()
        levelLockTask = nil

        placedBlockIDs.append(blockID)
        let newCount = placedBlockIDs.count

        // Optional future spoken-counting hook without shipping an empty Resources folder in v1.
        let bundle = Bundle(for: Self.self)
        if newCount <= targetCount,
           (1...5).contains(newCount),
           bundle.url(forResource: "count_\(newCount)", withExtension: "caf") != nil {
            context.audio.playLocalSound(named: "count_\(newCount)", extension: "caf", in: bundle)
        } else {
            let cue = Self.acousticCueForBlockCount(newCount, targetCount: targetCount)
            context.audio.playAcousticCue(cue)
        }
        context.haptics.playSoftImpact(intensity: 0.60)

        if newCount == targetCount {
            scheduleLevelLockAndCrossing()
        }
    }

    /// Waits for the beam's calm settle window (`450ms` default) so toddlers who drop an extra block
    /// can naturally discover over-tipping; if the scale stays level, commits level lock and bridge crossing.
    private func scheduleLevelLockAndCrossing() {
        levelLockTask?.cancel()
        let delay = levelLockDelayNanoseconds
        levelLockTask = Task { @MainActor [weak self] in
            if delay > 0 {
                try? await Task.sleep(nanoseconds: delay)
            }
            guard let self, !Task.isCancelled else { return }
            self.levelLockTask = nil
            guard !self.isPaused, !self.isRoundComplete, self.rightCount == self.targetCount else { return }
            self.commitLevelLockAndCrossing()
        }
    }

    private func commitLevelLockAndCrossing() {
        draggingBlockID = nil
        dragOffset = .zero
        isDraggingFromBowl = false
        bowlDragOffset = .zero

        isRoundComplete = true
        showFulcrumHalo = true
        completedRoundsCount += 1
        context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)
        context.haptics.playSoftImpact(intensity: 0.70)
        context.audio.playAcousticCue(.boardCompleteChime)

        dotHintTask?.cancel()
        dotHintTask = nil
        dotHintCount = nil

        // Beam is already level at 0°; start the unobstructed crossing immediately so total
        // settle from lock to 100% static rest stays well within <= 1.2s (~0.75s).
        friendPhase = .crossingBridge

        crossingTask?.cancel()
        let friendCue = currentRound.friendCue
        crossingTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.haloSettleDelayNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.showFulcrumHalo = false

            try? await Task.sleep(nanoseconds: Self.crossingArrivalDelayNanoseconds)
            guard !Task.isCancelled else { return }
            self.friendPhase = .restingOnRight
            self.context.audio.playAcousticCue(friendCue)
            self.crossingTask = nil
        }
    }

    private func clearRoundState() {
        placedBlockIDs.removeAll()
        draggingBlockID = nil
        dragOffset = .zero
        isDraggingFromBowl = false
        bowlDragOffset = .zero
        isRoundComplete = false
        showFulcrumHalo = false
        friendPhase = .waitingOnLeft
        isFriendNodding = false
        dotHintCount = nil
    }

    private func cancelPendingTasks() {
        levelLockTask?.cancel()
        levelLockTask = nil
        dotHintTask?.cancel()
        dotHintTask = nil
        crossingTask?.cancel()
        crossingTask = nil
        friendNodTask?.cancel()
        friendNodTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingBlockID = nil
        dragOffset = .zero
        isDraggingFromBowl = false
        bowlDragOffset = .zero
        dotHintCount = nil
        isFriendNodding = false
        if isRoundComplete && friendPhase == .crossingBridge {
            showFulcrumHalo = false
            friendPhase = .restingOnRight
        }
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
        if !isRoundComplete && rightCount == targetCount {
            scheduleLevelLockAndCrossing()
        }
    }

    public func onReset() {
        cancelPendingTasks()
        currentRound = .round1
        clearRoundState()
    }

    public func onExit() {
        isPaused = true
        cancelPendingTasks()
        draggingBlockID = nil
        dragOffset = .zero
        isDraggingFromBowl = false
        bowlDragOffset = .zero
        showFulcrumHalo = false
        isFriendNodding = false
        dotHintCount = nil
        context.audio.stopAllForCurrentGame()
    }
}
