import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 3.1 isolated mini-game module: Meadow Animal Sorter 2.0 (`meadow-animal-sorter`).
/// Three rotating Montessori wooden-inset boards (Animal Homes, Favorite Foods, Baby to Parent)
/// with shuffled trays, forgiving drag-and-drop (>= 36pt snap margin) and tap-to-match parity,
/// animal-specific sounds, living calm match celebrations, zero fail states, and a chunky
/// wooden Next Board control.
public struct MeadowAnimalSorterModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "meadow-animal-sorter",
        title: "Animal Sorter",
        accessibilityLabel: "Meadow Animal Sorter",
        parentDescription: "Three rotating Montessori wooden-inset boards where toddlers match animals to their real homes, favorite foods, and loving parents.",
        developmentalDomains: [.matchingAndSorting, .spatialAndFineMotor, .causeAndEffect],
        tileTint: .ochre,
        tileArtworkName: "meadow-animal-sorter-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(MeadowAnimalSorterTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = MeadowAnimalSorterController(context: context)
        return MiniGameSession(
            rootView: AnyView(MeadowAnimalSorterView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Board, Piece & Target Models

public enum SorterBoard: Int, CaseIterable, Hashable, Sendable {
    case animalHomes = 0
    case favoriteFoods = 1
    case babyToParent = 2

    public var next: SorterBoard {
        switch self {
        case .animalHomes: return .favoriteFoods
        case .favoriteFoods: return .babyToParent
        case .babyToParent: return .animalHomes
        }
    }

    public var accessibilityTitle: String {
        switch self {
        case .animalHomes: return "Animal Homes"
        case .favoriteFoods: return "Favorite Foods"
        case .babyToParent: return "Baby to Parent"
        }
    }

    public var slots: [SorterSlot] {
        switch self {
        case .animalHomes:
            return [
                SorterSlot(
                    board: .animalHomes,
                    piece: .cow,
                    target: .barn,
                    matchSoundCues: [.cowLow],
                    pieceAccessibilityLabel: "Wooden cow piece",
                    targetAccessibilityLabel: "Gabled barn home for cow"
                ),
                SorterSlot(
                    board: .animalHomes,
                    piece: .owl,
                    target: .treeHollow,
                    matchSoundCues: [.owlHoot],
                    pieceAccessibilityLabel: "Wooden owl piece",
                    targetAccessibilityLabel: "Leafy tree hollow home for owl"
                ),
                SorterSlot(
                    board: .animalHomes,
                    piece: .duck,
                    target: .pond,
                    matchSoundCues: [.duckQuack, .waterSplash],
                    pieceAccessibilityLabel: "Wooden duck piece",
                    targetAccessibilityLabel: "Lily-pad pond home for duck"
                ),
                SorterSlot(
                    board: .animalHomes,
                    piece: .rabbit,
                    target: .burrow,
                    matchSoundCues: [.rabbitHop],
                    pieceAccessibilityLabel: "Wooden rabbit piece",
                    targetAccessibilityLabel: "Grassy hillside burrow home for rabbit"
                )
            ]

        case .favoriteFoods:
            return [
                SorterSlot(
                    board: .favoriteFoods,
                    piece: .rabbit,
                    target: .carrot,
                    matchSoundCues: [.munchCrunch],
                    pieceAccessibilityLabel: "Wooden rabbit piece",
                    targetAccessibilityLabel: "Crisp carrot for rabbit"
                ),
                SorterSlot(
                    board: .favoriteFoods,
                    piece: .bear,
                    target: .berries,
                    matchSoundCues: [.bearHum],
                    pieceAccessibilityLabel: "Wooden bear piece",
                    targetAccessibilityLabel: "Woodland berries for bear"
                ),
                SorterSlot(
                    board: .favoriteFoods,
                    piece: .cow,
                    target: .hay,
                    matchSoundCues: [.cowLow],
                    pieceAccessibilityLabel: "Wooden cow piece",
                    targetAccessibilityLabel: "Golden hay bale for cow"
                ),
                SorterSlot(
                    board: .favoriteFoods,
                    piece: .squirrel,
                    target: .acorn,
                    matchSoundCues: [.squirrelChirp],
                    pieceAccessibilityLabel: "Wooden squirrel piece",
                    targetAccessibilityLabel: "Chunky acorn for squirrel"
                )
            ]

        case .babyToParent:
            return [
                SorterSlot(
                    board: .babyToParent,
                    piece: .chick,
                    target: .hen,
                    matchSoundCues: [.chickPeep],
                    pieceAccessibilityLabel: "Wooden baby chick piece",
                    targetAccessibilityLabel: "Mother hen waiting for baby chick"
                ),
                SorterSlot(
                    board: .babyToParent,
                    piece: .calf,
                    target: .cow,
                    matchSoundCues: [.cowLow],
                    pieceAccessibilityLabel: "Wooden little calf piece",
                    targetAccessibilityLabel: "Mother cow waiting for little calf"
                ),
                SorterSlot(
                    board: .babyToParent,
                    piece: .duckling,
                    target: .duck,
                    matchSoundCues: [.duckQuack],
                    pieceAccessibilityLabel: "Wooden fuzzy duckling piece",
                    targetAccessibilityLabel: "Mother duck waiting for fuzzy duckling"
                ),
                SorterSlot(
                    board: .babyToParent,
                    piece: .lamb,
                    target: .sheep,
                    matchSoundCues: [.sheepSoft],
                    pieceAccessibilityLabel: "Wooden tiny lamb piece",
                    targetAccessibilityLabel: "Mother sheep waiting for tiny lamb"
                )
            ]
        }
    }
}

public enum SorterPieceKind: String, CaseIterable, Hashable, Sendable {
    case cow
    case owl
    case duck
    case rabbit
    case bear
    case squirrel
    case chick
    case calf
    case duckling
    case lamb
}

public enum SorterTargetKind: String, CaseIterable, Hashable, Sendable {
    // Board 1 — Animal Homes
    case barn
    case treeHollow
    case pond
    case burrow

    // Board 2 — Favorite Foods
    case carrot
    case berries
    case hay
    case acorn

    // Board 3 — Baby to Parent
    case hen
    case cow
    case duck
    case sheep
}

public struct SorterSlot: Identifiable, Hashable, Sendable {
    public let board: SorterBoard
    public let piece: SorterPieceKind
    public let target: SorterTargetKind
    public let matchSoundCues: [CalmAcousticCue]
    public let pieceAccessibilityLabel: String
    public let targetAccessibilityLabel: String

    public var id: String { target.rawValue }

    public init(
        board: SorterBoard,
        piece: SorterPieceKind,
        target: SorterTargetKind,
        matchSoundCues: [CalmAcousticCue],
        pieceAccessibilityLabel: String,
        targetAccessibilityLabel: String
    ) {
        self.board = board
        self.piece = piece
        self.target = target
        self.matchSoundCues = matchSoundCues
        self.pieceAccessibilityLabel = pieceAccessibilityLabel
        self.targetAccessibilityLabel = targetAccessibilityLabel
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class MeadowAnimalSorterController: MiniGameLifecycle {
    public typealias TrayShuffler = ([SorterSlot]) -> [SorterSlot]

    public nonisolated static let minimumSnapRadius: CGFloat = CalmTouchTargets.dragSnapRadiusMin
    private static let completedRoundsStorageKey = "completedRoundsCount"
    private static let celebrateSettleDelayNanoseconds: UInt64 = 1_000_000_000
    private static let glowSettleDelayNanoseconds: UInt64 = 1_000_000_000

    private let context: MiniGameContext
    private let shuffler: TrayShuffler
    private var celebrateSettleTask: Task<Void, Never>?
    private var glowSettleTask: Task<Void, Never>?

    public private(set) var isPaused = false
    public private(set) var currentBoard: SorterBoard = .animalHomes
    public private(set) var trayOrder: [SorterSlot] = []
    public private(set) var placedSlotIDs: Set<String> = []
    public private(set) var selectedSlotID: String?
    public private(set) var draggingSlotID: String?
    public private(set) var dragOffset: CGSize = .zero
    public private(set) var celebratingSlotID: String?
    public private(set) var recentlySnappedSlotID: String?
    public private(set) var isBoardComplete = false
    public private(set) var showCompletionGlow = false
    public private(set) var completedRoundsCount: Int

    public var currentSlots: [SorterSlot] {
        currentBoard.slots
    }

    public var hasPendingTasks: Bool {
        celebrateSettleTask != nil || glowSettleTask != nil
    }

    public nonisolated static func defaultShuffler(_ slots: [SorterSlot]) -> [SorterSlot] {
        guard slots.count > 1 else { return slots }
        var candidate = slots.shuffled()
        var attempts = 0
        while candidate == slots && attempts < 6 {
            candidate = slots.shuffled()
            attempts += 1
        }
        if candidate == slots {
            // Guaranteed non-identical rotation fallback
            return Array(slots.dropFirst()) + [slots[0]]
        }
        return candidate
    }

    public init(
        context: MiniGameContext,
        shuffler: @escaping TrayShuffler = MeadowAnimalSorterController.defaultShuffler
    ) {
        self.context = context
        self.shuffler = shuffler
        self.completedRoundsCount = context.storage.value(
            Int.self,
            forKey: Self.completedRoundsStorageKey,
            default: 0
        )
        self.trayOrder = shuffler(currentBoard.slots)
    }

    // MARK: - Tap-to-Match Flow

    public func tapPiece(_ slot: SorterSlot) {
        guard !isPaused, !isBoardComplete, !placedSlotIDs.contains(slot.id) else { return }
        guard currentSlots.contains(slot) else { return }

        if selectedSlotID == slot.id {
            selectedSlotID = nil
        } else {
            selectedSlotID = slot.id
            context.haptics.playSoftImpact(intensity: 0.52)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func tapTarget(_ targetSlot: SorterSlot) {
        guard !isPaused, !isBoardComplete, !placedSlotIDs.contains(targetSlot.id) else { return }
        guard let candidateID = selectedSlotID else { return }

        if candidateID == targetSlot.id {
            placeMatchedSlot(targetSlot)
        } else {
            // Zero fail states: gently release selection without buzzer or shake.
            selectedSlotID = nil
            context.audio.playAcousticCue(.gentleGlideBack)
        }
    }

    // MARK: - Forgiving Drag-and-Drop Flow

    public func beginDrag(piece slot: SorterSlot) {
        guard !isPaused, !isBoardComplete, !placedSlotIDs.contains(slot.id) else { return }
        guard currentSlots.contains(slot) else { return }

        if draggingSlotID != slot.id {
            draggingSlotID = slot.id
            selectedSlotID = slot.id
            dragOffset = .zero
            context.haptics.playSoftImpact(intensity: 0.52)
            context.audio.playAcousticCue(.woodblockTap)
        }
    }

    public func updateDrag(offset: CGSize) {
        guard !isPaused, draggingSlotID != nil else { return }
        dragOffset = offset
    }

    /// Evaluates drop against target frames with at least `>= 36pt` magnetic snap margin beyond target bounds.
    @discardableResult
    public func endDrag(
        piece slot: SorterSlot,
        dropPoint: CGPoint,
        targetFrames: [String: CGRect],
        snapMargin: CGFloat = MeadowAnimalSorterController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingSlotID = nil
            dragOffset = .zero
        }

        guard !isPaused, !isBoardComplete, !placedSlotIDs.contains(slot.id) else {
            selectedSlotID = nil
            return false
        }

        if let targetFrame = targetFrames[slot.id] {
            let expandedFrame = targetFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin)
            let centerDistance = hypot(dropPoint.x - targetFrame.midX, dropPoint.y - targetFrame.midY)
            if expandedFrame.contains(dropPoint) || centerDistance <= effectiveMargin {
                placeMatchedSlot(slot)
                return true
            }
        }

        // Zero fail states: gently glide back to tray slot with neutral calm cue.
        selectedSlotID = nil
        context.audio.playAcousticCue(.gentleGlideBack)
        return false
    }

    // MARK: - Next Board Cycling (1 -> 2 -> 3 -> 1)

    public func tapNextBoard() {
        guard !isPaused, isBoardComplete else { return }
        cancelPendingTasks()
        currentBoard = currentBoard.next
        clearRoundState()
        trayOrder = shuffler(currentBoard.slots)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
    }

    private func placeMatchedSlot(_ slot: SorterSlot) {
        placedSlotIDs.insert(slot.id)
        selectedSlotID = nil
        draggingSlotID = nil
        dragOffset = .zero
        recentlySnappedSlotID = slot.id
        celebratingSlotID = slot.id
        context.haptics.playSoftImpact(intensity: 0.60)

        // Crisp wooden snap followed by that specific animal's recognizable sound(s).
        context.audio.playAcousticCue(.matchSnap)
        for cue in slot.matchSoundCues {
            context.audio.playAcousticCue(cue)
        }

        celebrateSettleTask?.cancel()
        celebrateSettleTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.celebrateSettleDelayNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.celebratingSlotID = nil
            self.recentlySnappedSlotID = nil
            self.celebrateSettleTask = nil
        }

        if placedSlotIDs.count == currentSlots.count {
            isBoardComplete = true
            showCompletionGlow = true
            completedRoundsCount += 1
            context.storage.set(completedRoundsCount, forKey: Self.completedRoundsStorageKey)
            context.audio.playAcousticCue(.boardCompleteChime)

            glowSettleTask?.cancel()
            glowSettleTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: Self.glowSettleDelayNanoseconds)
                guard let self, !Task.isCancelled else { return }
                self.showCompletionGlow = false
                self.glowSettleTask = nil
            }
        }
    }

    private func clearRoundState() {
        placedSlotIDs.removeAll()
        selectedSlotID = nil
        draggingSlotID = nil
        dragOffset = .zero
        celebratingSlotID = nil
        recentlySnappedSlotID = nil
        isBoardComplete = false
        showCompletionGlow = false
    }

    private func cancelPendingTasks() {
        celebrateSettleTask?.cancel()
        celebrateSettleTask = nil
        glowSettleTask?.cancel()
        glowSettleTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        // Mid-drag interruption safely returns any held piece to its tray slot.
        draggingSlotID = nil
        dragOffset = .zero
        selectedSlotID = nil
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        currentBoard = .animalHomes
        clearRoundState()
        trayOrder = shuffler(currentBoard.slots)
    }

    public func onExit() {
        isPaused = true
        cancelPendingTasks()
        draggingSlotID = nil
        dragOffset = .zero
        selectedSlotID = nil
        celebratingSlotID = nil
        recentlySnappedSlotID = nil
        showCompletionGlow = false
        context.audio.stopAllForCurrentGame()
    }
}
