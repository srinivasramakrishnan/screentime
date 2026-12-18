import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Berry Basket Ten-Frame (`berry-basket-ten-frame`).
/// A cozy woodland 5-frame and 2x5 10-frame tray where toddlers pluck strawberries from a leafy bush
/// to feed a hungry animal friend, building early counting and 5- and 10-frame number sense.
public struct BerryBasketTenFrameModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "berry-basket-ten-frame",
        title: "Berry Basket",
        accessibilityLabel: "Berry Basket Ten-Frame",
        parentDescription: "A cozy woodland ten-frame tray where toddlers pluck strawberries from a leafy bush to feed a hungry animal friend, building early counting and 5- and 10-frame number sense.",
        developmentalDomains: [
            .earlyCounting,
            .spatialAndFineMotor,
            .causeAndEffect,
            .calmImagination
        ],
        tileTint: .terracotta,
        tileArtworkName: "berry-basket-ten-frame-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(BerryBasketTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = BerryBasketTenFrameController(context: context)
        return MiniGameSession(
            rootView: AnyView(BerryBasketTenFrameView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Curated Rounds & Models

public enum BerryWoodlandFriend: String, CaseIterable, Hashable, Sendable {
    case bear
    case bunny
    case squirrel
    case deer
    case foxCub

    public var accessibilityName: String {
        switch self {
        case .bear: return "Warm Brown Bear"
        case .bunny: return "Woodland Bunny"
        case .squirrel: return "Foraging Squirrel"
        case .deer: return "Woodland Deer"
        case .foxCub: return "Little Fox Cub"
        }
    }

    public var acousticCue: CalmAcousticCue {
        switch self {
        case .bear: return .bearHum
        case .bunny: return .rabbitHop
        case .squirrel: return .squirrelChirp
        case .deer: return .deerChime
        case .foxCub: return .foxYip
        }
    }
}

/// Six curated rounds progressing from 5-frame (`2, 3, 5`) to 2x5 10-frame (`6, 8, 10`) across 5 distinct woodland friends.
public enum BerryBasketRound: Int, CaseIterable, Hashable, Sendable {
    case round1 = 0
    case round2 = 1
    case round3 = 2
    case round4 = 3
    case round5 = 4
    case round6 = 5

    public var next: BerryBasketRound {
        switch self {
        case .round1: return .round2
        case .round2: return .round3
        case .round3: return .round4
        case .round4: return .round5
        case .round5: return .round6
        case .round6: return .round1
        }
    }

    public var targetCount: Int {
        switch self {
        case .round1: return 2
        case .round2: return 3
        case .round3: return 5
        case .round4: return 6
        case .round5: return 8
        case .round6: return 10
        }
    }

    public var isTenFrame: Bool {
        targetCount > 5
    }

    public var frameCapacity: Int {
        isTenFrame ? 10 : 5
    }

    public var friend: BerryWoodlandFriend {
        switch self {
        case .round1: return .bear
        case .round2: return .bunny
        case .round3: return .squirrel
        case .round4: return .deer
        case .round5: return .foxCub
        case .round6: return .bear
        }
    }

    public var friendCue: CalmAcousticCue {
        friend.acousticCue
    }
}

public enum BerryCelebrationPhase: Equatable, Sendable {
    case playing
    case munching
    case celebrated
}

public enum BerryAnimalExpression: Equatable, Sendable {
    case waiting
    case anticipating
    case munchingOpen
    case munchingClosed
    case happy
}

public struct BerryBasketTimings: Sendable {
    public let firstMunchDelayNs: UInt64
    public let secondMunchDelayNs: UInt64
    public let happySettleDelayNs: UInt64
    public let blossomRestDelayNs: UInt64
    public let replaySmallStepNs: UInt64
    public let replayTopRowHoldNs: UInt64
    public let replayPauseNs: UInt64
    public let replayRemainderStepNs: UInt64
    public let replayEndHoldNs: UInt64
    public let nodDurationNs: UInt64
    public let bushRustleDurationNs: UInt64
    public let recountPulseDurationNs: UInt64
    public let earPerkDurationNs: UInt64

    public static let standard = BerryBasketTimings(
        firstMunchDelayNs: 300_000_000,
        secondMunchDelayNs: 350_000_000,
        happySettleDelayNs: 250_000_000,
        blossomRestDelayNs: 250_000_000,
        replaySmallStepNs: 180_000_000,
        replayTopRowHoldNs: 250_000_000,
        replayPauseNs: 180_000_000,
        replayRemainderStepNs: 140_000_000,
        replayEndHoldNs: 0,
        nodDurationNs: 300_000_000,
        bushRustleDurationNs: 220_000_000,
        recountPulseDurationNs: 200_000_000,
        earPerkDurationNs: 220_000_000
    )

    public init(
        firstMunchDelayNs: UInt64,
        secondMunchDelayNs: UInt64,
        happySettleDelayNs: UInt64,
        blossomRestDelayNs: UInt64,
        replaySmallStepNs: UInt64,
        replayTopRowHoldNs: UInt64,
        replayPauseNs: UInt64,
        replayRemainderStepNs: UInt64,
        replayEndHoldNs: UInt64,
        nodDurationNs: UInt64,
        bushRustleDurationNs: UInt64,
        recountPulseDurationNs: UInt64,
        earPerkDurationNs: UInt64
    ) {
        self.firstMunchDelayNs = firstMunchDelayNs
        self.secondMunchDelayNs = secondMunchDelayNs
        self.happySettleDelayNs = happySettleDelayNs
        self.blossomRestDelayNs = blossomRestDelayNs
        self.replaySmallStepNs = replaySmallStepNs
        self.replayTopRowHoldNs = replayTopRowHoldNs
        self.replayPauseNs = replayPauseNs
        self.replayRemainderStepNs = replayRemainderStepNs
        self.replayEndHoldNs = replayEndHoldNs
        self.nodDurationNs = nodDurationNs
        self.bushRustleDurationNs = bushRustleDurationNs
        self.recountPulseDurationNs = recountPulseDurationNs
        self.earPerkDurationNs = earPerkDurationNs
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class BerryBasketTenFrameController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 48
    public nonisolated static let animalAssistMargin: CGFloat = 24
    public nonisolated static let trayDragRemovalThreshold: CGFloat = 24
    public nonisolated static let maxBushBerriesStandard: Int = 6
    public nonisolated static let maxBushBerriesCompact: Int = 4

    private static let completedRoundsStorageKey = "completedRoundsCount"

    private let context: MiniGameContext
    private let resourceBundle: Bundle?
    private let timings: BerryBasketTimings

    private var completionTask: Task<Void, Never>?
    private var replayTask: Task<Void, Never>?
    private var nodTask: Task<Void, Never>?
    private var bushRustleTask: Task<Void, Never>?
    private var recountPulseTask: Task<Void, Never>?
    private var earPerkTask: Task<Void, Never>?

    private var nextBerryID: Int = 1

    public private(set) var isPaused = false
    public private(set) var currentRound: BerryBasketRound = .round1
    public private(set) var isCompactBushMode = false

    /// Bush perches holding optional unique berry IDs (capacity 6 standard, 4 compact landscape).
    public private(set) var bushPerches: [Int?] = []
    /// Ordered berry IDs currently seated in active tray bowls (`0..<filledCount`).
    public private(set) var placedBerryIDs: [Int] = []

    /// Active drag from the strawberry bush.
    public private(set) var draggingBerryID: Int?
    public private(set) var dragOffset: CGSize = .zero

    /// Active LIFO drag-out from the filled tray region.
    public private(set) var isDraggingFromTray = false
    public private(set) var trayDragOffset: CGSize = .zero

    /// Celebration & animation discrete states (zero idle loops).
    public private(set) var celebrationPhase: BerryCelebrationPhase = .playing
    public private(set) var animalExpression: BerryAnimalExpression = .waiting
    public private(set) var isAnimalNodding = false
    public private(set) var isAnimalEarsPerked = false
    public private(set) var isBushRustling = false
    public private(set) var isTargetBubbleCompleteGlow = false
    public private(set) var showBlossomPetals = false
    public private(set) var berriesGlidingToAnimal = false
    public private(set) var berriesEaten = false
    public private(set) var recountPulseIndex: Int?
    public private(set) var replayHighlightCount: Int?
    public private(set) var isReplayingTopRowGroup = false
    public private(set) var completedRoundsCount: Int

    public init(
        context: MiniGameContext,
        resourceBundle: Bundle? = nil,
        timings: BerryBasketTimings = .standard
    ) {
        self.context = context
        self.resourceBundle = resourceBundle
        self.timings = timings
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
        setupBushForCurrentRound()
    }

    // MARK: - Derived State

    public var targetCount: Int {
        currentRound.targetCount
    }

    public var frameCapacity: Int {
        currentRound.frameCapacity
    }

    public var isTenFrame: Bool {
        currentRound.isTenFrame
    }

    public var filledCount: Int {
        placedBerryIDs.count
    }

    public var isRoundComplete: Bool {
        celebrationPhase != .playing
    }

    public var isReadyForNextBasket: Bool {
        celebrationPhase == .celebrated
    }

    public var visibleBushCapacity: Int {
        isCompactBushMode ? Self.maxBushBerriesCompact : Self.maxBushBerriesStandard
    }

    public var availableBushBerryIDs: [Int] {
        bushPerches.prefix(visibleBushCapacity).compactMap { $0 }
    }

    /// Number of target-bubble pips currently illuminated (reflects either active grouped replay or filled bowls).
    public var illuminatedPipCount: Int {
        if let replayHighlightCount {
            return min(replayHighlightCount, targetCount)
        }
        return min(filledCount, targetCount)
    }

    public var hasPendingTasks: Bool {
        completionTask != nil
            || replayTask != nil
            || nodTask != nil
            || bushRustleTask != nil
            || recountPulseTask != nil
            || earPerkTask != nil
    }

    /// Ascending two-octave pentatonic marimba mapping for counts 1...10 (`C4–A4`, `C5–A5`).
    public nonisolated static func marimbaCue(forCount count: Int) -> CalmAcousticCue {
        switch count {
        case 1: return .marimbaC4
        case 2: return .marimbaD4
        case 3: return .marimbaE4
        case 4: return .marimbaG4
        case 5: return .marimbaA4
        case 6: return .marimbaC5
        case 7: return .marimbaD5
        case 8: return .marimbaE5
        case 9: return .marimbaG5
        default: return .marimbaA5
        }
    }

    // MARK: - Compact Bush Posture Sync

    public func setCompactBushMode(_ compact: Bool) {
        guard isCompactBushMode != compact else { return }
        isCompactBushMode = compact
        ensureBushSupplyMatchesNeeds()
    }

    // MARK: - Loop 1: Forgiving Drag, Magnetic Snap, Animal-Drop Assist & Tap-to-Pick

    public func beginBushDrag(berryID: Int) {
        guard !isPaused, celebrationPhase == .playing else { return }
        guard availableBushBerryIDs.contains(berryID) else { return }
        if draggingBerryID != berryID {
            draggingBerryID = berryID
            dragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(.leafRustle)
        }
    }

    public func updateBushDrag(offset: CGSize) {
        guard !isPaused, draggingBerryID != nil else { return }
        dragOffset = offset
    }

    /// Evaluates drop against the tray frame (`>= 48pt` magnetic snap) OR the hungry animal frame (Hungry-Animal Drop Assist).
    @discardableResult
    public func endBushDrag(
        berryID: Int,
        dropPoint: CGPoint,
        trayFrame: CGRect,
        animalFrame: CGRect = .zero,
        snapMargin: CGFloat = BerryBasketTenFrameController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingBerryID = nil
            dragOffset = .zero
        }

        guard !isPaused, celebrationPhase == .playing, availableBushBerryIDs.contains(berryID) else {
            return false
        }

        // 1. Tray-wide magnetic snap (>= 48pt forgiveness)
        let expandedTray = trayFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
        if !trayFrame.isEmpty && expandedTray.contains(dropPoint) {
            placeBerryInNextBowl(berryID: berryID, viaAnimalAssist: false)
            return true
        }

        // 2. Hungry-Animal Drop Assist: dropping directly on the animal nods/hums and glides berry into next empty bowl
        let expandedAnimal = animalFrame.insetBy(dx: -Self.animalAssistMargin, dy: -Self.animalAssistMargin)
        if !animalFrame.isEmpty && expandedAnimal.contains(dropPoint) {
            placeBerryInNextBowl(berryID: berryID, viaAnimalAssist: true)
            return true
        }

        // 3. Missed drop: calm glide back to bush perch (zero error/buzzer)
        context.audio.playAcousticCue(.gentleGlideBack)
        return false
    }

    /// Secondary age-3 motor fallback: tapping any strawberry on the bush glides it into the next empty active bowl.
    @discardableResult
    public func tapBushBerry(berryID: Int) -> Bool {
        guard !isPaused, celebrationPhase == .playing else { return false }
        guard availableBushBerryIDs.contains(berryID) else { return false }
        draggingBerryID = nil
        dragOffset = .zero
        placeBerryInNextBowl(berryID: berryID, viaAnimalAssist: false)
        return true
    }

    // MARK: - Joyful Recount Tap & Tray-Level LIFO Drag-Out

    /// Tapping anywhere on the filled tray region plays the warm counting tone for `filledCount` + cozy settle pulse.
    /// Never accidentally undoes a berry!
    @discardableResult
    public func tapFilledTray() -> Bool {
        guard !isPaused, celebrationPhase == .playing, filledCount > 0 else { return false }
        cancelReplay()
        let currentCount = filledCount
        playCountSound(for: currentCount)
        context.haptics.playSoftImpact(intensity: 0.50)

        recountPulseIndex = currentCount - 1
        recountPulseTask?.cancel()
        let duration = timings.recountPulseDurationNs
        recountPulseTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.recountPulseIndex = nil
            self.recountPulseTask = nil
        }
        return true
    }

    public func beginTrayDrag() {
        guard !isPaused, celebrationPhase == .playing, !placedBerryIDs.isEmpty else { return }
        if !isDraggingFromTray {
            isDraggingFromTray = true
            trayDragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.50)
        }
    }

    public func updateTrayDrag(offset: CGSize) {
        guard !isPaused, isDraggingFromTray else { return }
        trayDragOffset = offset
    }

    @discardableResult
    public func endTrayDrag(translation: CGSize) -> Bool {
        defer {
            isDraggingFromTray = false
            trayDragOffset = .zero
        }
        guard !isPaused, celebrationPhase == .playing, !placedBerryIDs.isEmpty else { return false }
        let distance = hypot(translation.width, translation.height)
        if distance >= Self.trayDragRemovalThreshold {
            return removeLastPlacedBerry()
        }
        return false
    }

    /// Removes the most recently placed strawberry (LIFO) and returns it to an open bush perch.
    @discardableResult
    public func removeLastPlacedBerry() -> Bool {
        isDraggingFromTray = false
        trayDragOffset = .zero
        guard !isPaused, celebrationPhase == .playing, let removedID = placedBerryIDs.popLast() else {
            return false
        }
        cancelReplay()
        recountPulseTask?.cancel()
        recountPulseTask = nil
        recountPulseIndex = nil

        if let openPerch = bushPerches.prefix(visibleBushCapacity).firstIndex(where: { $0 == nil }) {
            bushPerches[openPerch] = removedID
        }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
        return true
    }

    // MARK: - Loop 3: Calm Grouped Target Replay & Bush Foliage Rustle

    public func tapAnimal() {
        guard !isPaused else { return }
        if celebrationPhase == .celebrated {
            // Cozy tummy-pat nod + animal signature sound
            context.haptics.playSoftImpact(intensity: 0.50)
            context.audio.playAcousticCue(currentRound.friendCue)
            triggerAnimalNod()
            return
        }
        guard celebrationPhase == .playing else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(currentRound.friendCue)
        triggerAnimalNod()
        startGroupedTargetReplay()
    }

    public func tapTargetBubble() {
        guard !isPaused, celebrationPhase == .playing else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
        startGroupedTargetReplay()
    }

    public func tapBushFoliage() {
        guard !isPaused, celebrationPhase == .playing else { return }
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.leafRustle)
        isBushRustling = true

        bushRustleTask?.cancel()
        let duration = timings.bushRustleDurationNs
        bushRustleTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isBushRustling = false
            self.bushRustleTask = nil
        }
    }

    // MARK: - Child-Paced Next Basket Advancement

    public func tapNextBasket() {
        guard !isPaused, celebrationPhase == .celebrated else { return }
        cancelPendingTasks()
        currentRound = currentRound.next
        clearRoundState()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    // MARK: - Internal State Transitions

    private func placeBerryInNextBowl(berryID: Int, viaAnimalAssist: Bool) {
        guard filledCount < targetCount else { return }
        cancelReplay()

        // Remove berry from its bush perch
        let vacatedIndex = bushPerches.firstIndex(of: berryID)
        if let vacatedIndex {
            bushPerches[vacatedIndex] = nil
        }

        placedBerryIDs.append(berryID)
        let newCount = placedBerryIDs.count

        // Ergonomic bush replenishment: blossom a fresh berry onto the vacated perch if more are still needed
        replenishBushIfNeeded(preferredPerch: vacatedIndex)

        if viaAnimalAssist {
            triggerAnimalNod()
            context.audio.playAcousticCue(currentRound.friendCue)
        }

        context.audio.playAcousticCue(.matchSnap)
        playCountSound(for: newCount)
        context.haptics.playSoftImpact(intensity: 0.60)
        triggerAnimalEarPerk()

        if newCount == targetCount {
            beginMunchAndBlossomCelebration()
        }
    }

    private func playCountSound(for count: Int) {
        guard (1...10).contains(count) else { return }
        if let bundle = resourceBundle,
           bundle.url(forResource: "count_\(count)", withExtension: "caf") != nil {
            context.audio.playLocalSound(named: "count_\(count)", extension: "caf", in: bundle)
        } else {
            context.audio.playAcousticCue(Self.marimbaCue(forCount: count))
        }
    }

    private func beginMunchAndBlossomCelebration() {
        draggingBerryID = nil
        dragOffset = .zero
        isDraggingFromTray = false
        trayDragOffset = .zero
        cancelReplay()

        celebrationPhase = .munching
        isTargetBubbleCompleteGlow = true
        animalExpression = .anticipating
        completedRoundsCount += 1
        context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)

        context.haptics.playSoftImpact(intensity: 0.70)
        context.audio.playAcousticCue(.boardCompleteChime)

        completionTask?.cancel()
        let friendCue = currentRound.friendCue
        let t = timings
        completionTask = Task { @MainActor [weak self] in
            // 1. Warm basket lock -> First munch beat (~300ms)
            if t.firstMunchDelayNs > 0 {
                try? await Task.sleep(nanoseconds: t.firstMunchDelayNs)
            }
            guard let self, !Task.isCancelled else { return }
            self.animalExpression = .munchingOpen
            self.berriesGlidingToAnimal = true
            self.showBlossomPetals = true
            self.context.audio.playAcousticCue(.munchCrunch)
            self.context.haptics.playSoftImpact(intensity: 0.50)

            // 2. Second munch beat (~650ms)
            let halfBeat = t.secondMunchDelayNs / 2
            if halfBeat > 0 {
                try? await Task.sleep(nanoseconds: halfBeat)
            }
            guard !Task.isCancelled else { return }
            self.animalExpression = .munchingClosed

            if halfBeat > 0 {
                try? await Task.sleep(nanoseconds: halfBeat)
            }
            guard !Task.isCancelled else { return }
            self.animalExpression = .munchingOpen
            self.berriesEaten = true
            self.context.audio.playAcousticCue(.munchCrunch)
            self.context.haptics.playSoftImpact(intensity: 0.50)

            // 3. Happy curved eyes + friend cue (~900ms)
            if t.happySettleDelayNs > 0 {
                try? await Task.sleep(nanoseconds: t.happySettleDelayNs)
            }
            guard !Task.isCancelled else { return }
            self.animalExpression = .happy
            self.context.audio.playAcousticCue(friendCue)

            // 4. Blossom petals finish & 100% static rest (<= 1.15s)
            if t.blossomRestDelayNs > 0 {
                try? await Task.sleep(nanoseconds: t.blossomRestDelayNs)
            }
            guard !Task.isCancelled else { return }
            self.showBlossomPetals = false
            self.celebrationPhase = .celebrated
            self.completionTask = nil
        }
    }

    private func startGroupedTargetReplay() {
        replayTask?.cancel()
        let total = targetCount
        let t = timings

        replayTask = Task { @MainActor [weak self] in
            guard let self else { return }
            if total <= 5 {
                self.isReplayingTopRowGroup = false
                for step in 1...total {
                    guard !Task.isCancelled else { return }
                    self.replayHighlightCount = step
                    self.playCountSound(for: step)
                    if t.replaySmallStepNs > 0 {
                        try? await Task.sleep(nanoseconds: t.replaySmallStepNs)
                    }
                }
            } else {
                // Montessori "5 + more" grouped replay:
                // 1. Illuminate entire top row of 5 together with warm two-note fifth (C4 + G4)
                guard !Task.isCancelled else { return }
                self.isReplayingTopRowGroup = true
                self.replayHighlightCount = 5
                self.context.audio.playAcousticCue(.marimbaC4)
                self.context.audio.playAcousticCue(.marimbaG4)
                if t.replayTopRowHoldNs > 0 {
                    try? await Task.sleep(nanoseconds: t.replayTopRowHoldNs)
                }

                // 2. Calm pause before bottom-row remainder
                guard !Task.isCancelled else { return }
                self.isReplayingTopRowGroup = false
                if t.replayPauseNs > 0 {
                    try? await Task.sleep(nanoseconds: t.replayPauseNs)
                }

                // 3. Step bottom-row remainder pips (6...total)
                for step in 6...total {
                    guard !Task.isCancelled else { return }
                    self.replayHighlightCount = step
                    self.playCountSound(for: step)
                    if t.replayRemainderStepNs > 0 {
                        try? await Task.sleep(nanoseconds: t.replayRemainderStepNs)
                    }
                }
            }

            guard !Task.isCancelled else { return }
            if t.replayEndHoldNs > 0 {
                try? await Task.sleep(nanoseconds: t.replayEndHoldNs)
            }
            guard !Task.isCancelled else { return }
            self.replayHighlightCount = nil
            self.isReplayingTopRowGroup = false
            self.replayTask = nil
        }
    }

    private func triggerAnimalNod() {
        isAnimalNodding = true
        nodTask?.cancel()
        let duration = timings.nodDurationNs
        nodTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isAnimalNodding = false
            self.nodTask = nil
        }
    }

    private func triggerAnimalEarPerk() {
        guard celebrationPhase == .playing else { return }
        isAnimalEarsPerked = true
        animalExpression = .anticipating
        earPerkTask?.cancel()
        let duration = timings.earPerkDurationNs
        earPerkTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            self.isAnimalEarsPerked = false
            if self.celebrationPhase == .playing {
                self.animalExpression = .waiting
            }
            self.earPerkTask = nil
        }
    }

    private func setupBushForCurrentRound() {
        let initialCount = min(visibleBushCapacity, max(targetCount, 4))
        bushPerches = Array(repeating: nil, count: Self.maxBushBerriesStandard)
        for index in 0..<initialCount {
            bushPerches[index] = allocateBerryID()
        }
    }

    private func replenishBushIfNeeded(preferredPerch: Int?) {
        let remainingNeeded = max(0, targetCount - filledCount)
        let currentVisible = availableBushBerryIDs.count
        guard remainingNeeded > currentVisible, currentVisible < visibleBushCapacity else { return }

        if let preferredPerch, preferredPerch < visibleBushCapacity, bushPerches[preferredPerch] == nil {
            bushPerches[preferredPerch] = allocateBerryID()
        } else if let openIndex = bushPerches.prefix(visibleBushCapacity).firstIndex(where: { $0 == nil }) {
            bushPerches[openIndex] = allocateBerryID()
        }
    }

    private func ensureBushSupplyMatchesNeeds() {
        let remainingNeeded = max(0, targetCount - filledCount)
        let desiredVisible = min(visibleBushCapacity, remainingNeeded)
        while availableBushBerryIDs.count < desiredVisible,
              let openIndex = bushPerches.prefix(visibleBushCapacity).firstIndex(where: { $0 == nil }) {
            bushPerches[openIndex] = allocateBerryID()
        }
    }

    private func allocateBerryID() -> Int {
        defer { nextBerryID += 1 }
        return nextBerryID
    }

    private func cancelReplay() {
        replayTask?.cancel()
        replayTask = nil
        replayHighlightCount = nil
        isReplayingTopRowGroup = false
    }

    private func clearRoundState() {
        placedBerryIDs.removeAll()
        draggingBerryID = nil
        dragOffset = .zero
        isDraggingFromTray = false
        trayDragOffset = .zero
        celebrationPhase = .playing
        animalExpression = .waiting
        isAnimalNodding = false
        isAnimalEarsPerked = false
        isBushRustling = false
        isTargetBubbleCompleteGlow = false
        showBlossomPetals = false
        berriesGlidingToAnimal = false
        berriesEaten = false
        recountPulseIndex = nil
        replayHighlightCount = nil
        isReplayingTopRowGroup = false
        setupBushForCurrentRound()
    }

    private func cancelPendingTasks() {
        completionTask?.cancel()
        completionTask = nil
        replayTask?.cancel()
        replayTask = nil
        nodTask?.cancel()
        nodTask = nil
        bushRustleTask?.cancel()
        bushRustleTask = nil
        recountPulseTask?.cancel()
        recountPulseTask = nil
        earPerkTask?.cancel()
        earPerkTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingBerryID = nil
        dragOffset = .zero
        isDraggingFromTray = false
        trayDragOffset = .zero
        replayHighlightCount = nil
        isReplayingTopRowGroup = false
        isAnimalNodding = false
        isAnimalEarsPerked = false
        isBushRustling = false
        recountPulseIndex = nil

        if celebrationPhase == .munching {
            berriesGlidingToAnimal = true
            berriesEaten = true
            showBlossomPetals = false
            animalExpression = .happy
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
        draggingBerryID = nil
        dragOffset = .zero
        isDraggingFromTray = false
        trayDragOffset = .zero
        replayHighlightCount = nil
        isReplayingTopRowGroup = false
        isAnimalNodding = false
        isAnimalEarsPerked = false
        isBushRustling = false
        showBlossomPetals = false
        recountPulseIndex = nil
        context.audio.stopAllForCurrentGame()
    }
}
