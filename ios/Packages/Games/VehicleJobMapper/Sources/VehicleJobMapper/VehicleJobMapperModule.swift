import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Vehicle-to-Job Mapper (`vehicle-job-mapper`).
/// A calm wooden toybox matching board where toddlers tap to hear a fire truck, tractor,
/// and ferry, then match each vehicle to its job to watch it work.
public struct VehicleJobMapperModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "vehicle-job-mapper",
        title: "Vehicle Jobs",
        accessibilityLabel: "Vehicle-to-Job Mapper",
        parentDescription: "A calm wooden toybox matching board where toddlers tap to hear a fire truck, tractor, and ferry, then match each vehicle to its job to watch it work.",
        developmentalDomains: [
            .matchingAndSorting,
            .causeAndEffect,
            .spatialAndFineMotor,
            .auditoryRecognition,
            .calmImagination
        ],
        tileTint: .terracotta,
        tileArtworkName: "vehicle-job-mapper-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(VehicleJobsTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = VehicleJobMapperController(context: context)
        return MiniGameSession(
            rootView: AnyView(VehicleJobMapperView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Extensible Board & Pair Value Model (v1.1 Ready)

/// Built-in v1 toybox vehicle kinds; modeled via `VehicleJobPair` / `VehicleJobBoard`
/// so future v1.1 boards (e.g., Ambulance, Excavator, Mail Van) plug in cleanly.
public enum VehicleJobKind: String, CaseIterable, Hashable, Identifiable, Sendable {
    case fireTruck
    case tractor
    case ferry

    public var id: String { rawValue }

    public var vehicleTitle: String {
        switch self {
        case .fireTruck: return "Fire Truck"
        case .tractor: return "Tractor"
        case .ferry: return "Ferry"
        }
    }

    public var sceneTitle: String {
        switch self {
        case .fireTruck: return "Campfire Clearing"
        case .tractor: return "Muddy Farm Field"
        case .ferry: return "River Dock"
        }
    }

    public var curiosityPropLabel: String {
        switch self {
        case .fireTruck: return "Pine tree"
        case .tractor: return "Fence post"
        case .ferry: return "Mooring bollard"
        }
    }

    public var vehicleCue: CalmAcousticCue {
        switch self {
        case .fireTruck: return .fireTruckWeeWoo
        case .tractor: return .tractorChug
        case .ferry: return .ferryHorn
        }
    }

    public var actionFoleyCue: CalmAcousticCue {
        switch self {
        case .fireTruck: return .waterSplash
        case .tractor: return .leafRustle
        case .ferry: return .waterSplash
        }
    }

    public var curiosityCue: CalmAcousticCue {
        switch self {
        case .fireTruck: return .leafRustle
        case .tractor: return .woodblockTap
        case .ferry: return .waterSplash
        }
    }

    public var accentToken: CalmColorToken {
        switch self {
        case .fireTruck: return CalmColors.accentTerracotta
        case .tractor: return CalmColors.accentSage
        case .ferry: return CalmColors.accentDustySky
        }
    }
}

public struct VehicleJobPair: Identifiable, Hashable, Sendable {
    public let id: String
    public let kind: VehicleJobKind
    public let vehicleCue: CalmAcousticCue
    public let sceneLabel: String

    public init(kind: VehicleJobKind) {
        self.id = kind.rawValue
        self.kind = kind
        self.vehicleCue = kind.vehicleCue
        self.sceneLabel = kind.sceneTitle
    }
}

public struct VehicleJobBoard: Identifiable, Hashable, Sendable {
    public let id: String
    public let pairs: [VehicleJobPair]

    public init(id: String, pairs: [VehicleJobPair]) {
        self.id = id
        self.pairs = pairs
    }

    public static let starterBoard = VehicleJobBoard(
        id: "starter-town-and-river",
        pairs: VehicleJobKind.allCases.map(VehicleJobPair.init(kind:))
    )
}

// MARK: - Deterministic Timings (Zero Idle Motion, <= 1.2s Settle)

public struct VehicleJobMapperTimings: Sendable {
    public let soundPuffNs: UInt64
    public let curiosityNs: UInt64
    public let fireTruckWaterNs: UInt64
    public let fireTruckSteamNs: UInt64
    public let tractorHarvestNs: UInt64
    public let ferrySailNs: UInt64
    public let completionBlossomNs: UInt64
    public let celebrationAudioStepNs: UInt64
    public let reTriggerNs: UInt64

    public static let standard = VehicleJobMapperTimings(
        soundPuffNs: 400_000_000,
        curiosityNs: 550_000_000,
        fireTruckWaterNs: 450_000_000,
        fireTruckSteamNs: 450_000_000,
        tractorHarvestNs: 900_000_000,
        ferrySailNs: 700_000_000,
        completionBlossomNs: 900_000_000,
        celebrationAudioStepNs: 280_000_000,
        reTriggerNs: 600_000_000
    )

    public init(
        soundPuffNs: UInt64,
        curiosityNs: UInt64,
        fireTruckWaterNs: UInt64,
        fireTruckSteamNs: UInt64,
        tractorHarvestNs: UInt64,
        ferrySailNs: UInt64,
        completionBlossomNs: UInt64,
        celebrationAudioStepNs: UInt64 = 280_000_000,
        reTriggerNs: UInt64
    ) {
        self.soundPuffNs = soundPuffNs
        self.curiosityNs = curiosityNs
        self.fireTruckWaterNs = fireTruckWaterNs
        self.fireTruckSteamNs = fireTruckSteamNs
        self.tractorHarvestNs = tractorHarvestNs
        self.ferrySailNs = ferrySailNs
        self.completionBlossomNs = completionBlossomNs
        self.celebrationAudioStepNs = celebrationAudioStepNs
        self.reTriggerNs = reTriggerNs
    }
}

// MARK: - Controller

@MainActor
@Observable
public final class VehicleJobMapperController: MiniGameLifecycle {
    public nonisolated static let minimumSnapRadius: CGFloat = 44

    public let board: VehicleJobBoard
    private let context: MiniGameContext
    private let resourceBundle: Bundle?
    private let timings: VehicleJobMapperTimings

    private var soundPuffTask: Task<Void, Never>?
    private var curiosityTask: Task<Void, Never>?
    private var actionTasks: [VehicleJobKind: Task<Void, Never>] = [:]
    private var completionTask: Task<Void, Never>?
    private var celebrationAudioTask: Task<Void, Never>?
    private var reTriggerTasks: [VehicleJobKind: Task<Void, Never>] = [:]

    public private(set) var isPaused = false
    public private(set) var parkingOrder: [VehicleJobKind] = []
    public private(set) var matchedVehicles: Set<VehicleJobKind> = []
    public private(set) var inFlightMatchVehicle: VehicleJobKind?

    // Selection & drag state
    public private(set) var selectedVehicle: VehicleJobKind?
    public private(set) var draggingVehicle: VehicleJobKind?
    public private(set) var dragOffset: CGSize = .zero

    // Loop 1: Tap-to-hear sound puff & quiet background curiosity props
    public private(set) var soundPuffVehicle: VehicleJobKind?
    public private(set) var pressedVehicle: VehicleJobKind?
    public private(set) var curiosityScene: VehicleJobKind?

    // Loop 2: Per-scene living action states (100% static at rest)
    public private(set) var fireTruckMisting = false
    public private(set) var campfireExtinguished = false
    public private(set) var campfireSteamVisible = false

    public private(set) var tractorActionProgress: CGFloat = 0
    public private(set) var tractorHarvested = false
    public private(set) var tractorSmokeVisible = false
    public private(set) var tractorRocking = false

    /// Explicit ferry dock position so every re-trigger glides smoothly to the opposite bank.
    public private(set) var ferryAtFarBank = false
    public private(set) var ferrySailing = false
    public private(set) var ferryRipplesVisible = false

    // Loop 3: 3-of-3 calm celebration & wordless replay
    public private(set) var showCompletionBlossoms = false
    public private(set) var showPlayAgainButton = false
    public private(set) var roundsCompleted = 0

    public init(
        context: MiniGameContext,
        board: VehicleJobBoard = .starterBoard,
        resourceBundle: Bundle? = nil,
        timings: VehicleJobMapperTimings = .standard
    ) {
        self.context = context
        self.board = board
        self.resourceBundle = resourceBundle
        self.timings = timings
        self.parkingOrder = Self.shuffledOrder(differentFrom: board.pairs.map(\.kind))
    }

    // MARK: - Derived State

    public var isBoardComplete: Bool {
        matchedVehicles.count == board.pairs.count
    }

    public var hasPendingTasks: Bool {
        soundPuffTask != nil
            || curiosityTask != nil
            || !actionTasks.isEmpty
            || completionTask != nil
            || celebrationAudioTask != nil
            || !reTriggerTasks.isEmpty
    }

    public func isMatched(_ kind: VehicleJobKind) -> Bool {
        matchedVehicles.contains(kind)
    }

    // MARK: - Shuffle Helper (Never All Aligned Under Destinations)

    /// Returns a permutation of `items` guaranteed not to equal `destinationOrder`
    /// when `items.count >= 2`.
    public nonisolated static func shuffledOrder(differentFrom destinationOrder: [VehicleJobKind]) -> [VehicleJobKind] {
        guard destinationOrder.count >= 2 else { return destinationOrder }
        var candidate = destinationOrder.shuffled()
        var attempts = 0
        while candidate == destinationOrder && attempts < 12 {
            candidate = destinationOrder.shuffled()
            attempts += 1
        }
        if candidate == destinationOrder {
            // Deterministic rotation fallback so it can never remain aligned.
            candidate = Array(destinationOrder.dropFirst()) + [destinationOrder[0]]
        }
        return candidate
    }

    // MARK: - Loop 1: Tap-to-Hear Vehicle Sound & Scene Curiosity Props

    public func tapParkedVehicle(_ kind: VehicleJobKind) {
        guard !isPaused, !isMatched(kind) else { return }

        if selectedVehicle == kind {
            // Tapping the already-selected vehicle replays its sound calmly and keeps it selected.
            playVehicleCueWithPuff(kind)
        } else {
            selectedVehicle = kind
            playVehicleCueWithPuff(kind)
        }
    }

    public func tapCuriosityProp(for kind: VehicleJobKind) {
        guard !isPaused else { return }
        curiosityScene = kind
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(kind.curiosityCue)

        curiosityTask?.cancel()
        let duration = timings.curiosityNs
        curiosityTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            if self.curiosityScene == kind {
                self.curiosityScene = nil
            }
            self.curiosityTask = nil
        }
    }

    // MARK: - Loop 2: Dual-Mode Forgiving Drag & Tap-to-Match (Zero Fail States)

    public func beginDrag(_ kind: VehicleJobKind) {
        guard !isPaused, !isMatched(kind) else { return }
        draggingVehicle = kind
        dragOffset = .zero
        selectedVehicle = kind
        context.haptics.playSoftImpact(intensity: 0.50)
        context.audio.playAcousticCue(.woodblockTap)
    }

    public func updateDrag(offset: CGSize) {
        guard !isPaused, draggingVehicle != nil else { return }
        dragOffset = offset
    }

    @discardableResult
    public func endDrag(
        _ kind: VehicleJobKind,
        dropPoint: CGPoint,
        sceneFrames: [VehicleJobKind: CGRect],
        snapMargin: CGFloat = VehicleJobMapperController.minimumSnapRadius
    ) -> Bool {
        let effectiveMargin = max(snapMargin, Self.minimumSnapRadius)
        defer {
            draggingVehicle = nil
            dragOffset = .zero
        }

        guard !isPaused, !isMatched(kind) else { return false }

        if let targetFrame = sceneFrames[kind],
           !targetFrame.isEmpty,
           targetFrame.insetBy(dx: -effectiveMargin, dy: -effectiveMargin).contains(dropPoint) {
            selectedVehicle = nil
            matchVehicle(kind)
            return true
        } else {
            // Zero fail states: gently glide back to parking bay.
            context.audio.playAcousticCue(.gentleGlideBack)
            return false
        }
    }

    @discardableResult
    public func tapDestinationScene(_ targetKind: VehicleJobKind) -> Bool {
        guard !isPaused else { return false }

        // If the destination already has its matched vehicle, playfully re-trigger its job!
        if isMatched(targetKind) {
            reTriggerMatchedVehicle(targetKind)
            return true
        }

        guard let selected = selectedVehicle else {
            // No vehicle selected yet: gentle curiosity nudge on the scene prop.
            tapCuriosityProp(for: targetKind)
            return false
        }

        if selected == targetKind {
            selectedVehicle = nil
            matchVehicle(targetKind)
            return true
        } else {
            // Zero fail states: gentle glide back, clear selection calmly.
            selectedVehicle = nil
            context.audio.playAcousticCue(.gentleGlideBack)
            return false
        }
    }

    // MARK: - Loop 3: Re-Trigger Matched Vehicles & 3-of-3 Celebration

    public func reTriggerMatchedVehicle(_ kind: VehicleJobKind) {
        guard !isPaused, isMatched(kind) else { return }
        context.haptics.playSoftImpact(intensity: 0.55)
        playVehicleSound(kind)

        reTriggerTasks[kind]?.cancel()
        let duration: UInt64

        switch kind {
        case .fireTruck:
            fireTruckMisting = true
            campfireSteamVisible = true
            context.audio.playAcousticCue(.waterSplash)
            duration = timings.fireTruckWaterNs + timings.fireTruckSteamNs / 2

        case .tractor:
            tractorSmokeVisible = true
            tractorRocking = true
            duration = timings.reTriggerNs

        case .ferry:
            // Explicit toggle so the ferry always glides smoothly to the opposite bank.
            ferryAtFarBank.toggle()
            ferrySailing = true
            ferryRipplesVisible = true
            context.audio.playAcousticCue(.waterSplash)
            duration = timings.ferrySailNs
        }

        reTriggerTasks[kind] = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            switch kind {
            case .fireTruck:
                self.fireTruckMisting = false
                self.campfireSteamVisible = false
            case .tractor:
                self.tractorSmokeVisible = false
                self.tractorRocking = false
            case .ferry:
                self.ferrySailing = false
                self.ferryRipplesVisible = false
            }
            self.reTriggerTasks[kind] = nil
        }
    }

    public func tapPlayAgain() {
        guard !isPaused, isBoardComplete else { return }
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.woodblockTap)
        resetRound(reshuffle: true)
    }

    // MARK: - Internal Match & Action Loop Logic

    private func matchVehicle(_ kind: VehicleJobKind) {
        matchedVehicles.insert(kind)
        inFlightMatchVehicle = kind
        context.haptics.playSoftImpact(intensity: 0.60)
        context.audio.playAcousticCue(.matchSnap)
        playVehicleSound(kind)
        context.audio.playAcousticCue(kind.actionFoleyCue)

        actionTasks[kind]?.cancel()
        let t = timings

        switch kind {
        case .fireTruck:
            fireTruckMisting = true
            campfireExtinguished = false
            campfireSteamVisible = false

            actionTasks[kind] = Task { @MainActor [weak self] in
                if t.fireTruckWaterNs > 0 {
                    try? await Task.sleep(nanoseconds: t.fireTruckWaterNs)
                }
                guard let self, !Task.isCancelled else { return }
                self.fireTruckMisting = false
                self.campfireExtinguished = true
                self.campfireSteamVisible = true

                if t.fireTruckSteamNs > 0 {
                    try? await Task.sleep(nanoseconds: t.fireTruckSteamNs)
                }
                guard !Task.isCancelled else { return }
                self.campfireSteamVisible = false
                self.finishMatchAction(kind)
            }

        case .tractor:
            tractorActionProgress = 1.0
            tractorHarvested = false
            tractorSmokeVisible = true

            actionTasks[kind] = Task { @MainActor [weak self] in
                if t.tractorHarvestNs > 0 {
                    try? await Task.sleep(nanoseconds: t.tractorHarvestNs)
                }
                guard let self, !Task.isCancelled else { return }
                self.tractorHarvested = true
                self.tractorSmokeVisible = false
                self.finishMatchAction(kind)
            }

        case .ferry:
            ferryAtFarBank = true
            ferrySailing = true
            ferryRipplesVisible = true

            actionTasks[kind] = Task { @MainActor [weak self] in
                if t.ferrySailNs > 0 {
                    try? await Task.sleep(nanoseconds: t.ferrySailNs)
                }
                guard let self, !Task.isCancelled else { return }
                self.ferrySailing = false
                self.ferryRipplesVisible = false
                self.finishMatchAction(kind)
            }
        }
    }

    private func finishMatchAction(_ kind: VehicleJobKind) {
        actionTasks[kind] = nil
        if inFlightMatchVehicle == kind {
            inFlightMatchVehicle = nil
        }

        if isBoardComplete && !showPlayAgainButton {
            triggerCompletionCelebration()
        }
    }

    private func triggerCompletionCelebration() {
        roundsCompleted += 1
        showCompletionBlossoms = true
        showPlayAgainButton = true
        context.haptics.playSoftImpact(intensity: 0.70)

        // Warm 3-vehicle horn-honk chord sequenced cleanly (~280ms apart) resolving into pentatonic chime.
        celebrationAudioTask?.cancel()
        let audioStep = timings.celebrationAudioStepNs
        let sequence: [CalmAcousticCue] = [
            .fireTruckWeeWoo,
            .tractorChug,
            .ferryHorn,
            .boardCompleteChime
        ]
        celebrationAudioTask = Task { @MainActor [weak self] in
            for (index, cue) in sequence.enumerated() {
                guard let self, !Task.isCancelled else { return }
                self.context.audio.playAcousticCue(cue)
                if index < sequence.count - 1, audioStep > 0 {
                    try? await Task.sleep(nanoseconds: audioStep)
                }
            }
            guard let self, !Task.isCancelled else { return }
            self.celebrationAudioTask = nil
        }

        completionTask?.cancel()
        let blossomDuration = timings.completionBlossomNs
        completionTask = Task { @MainActor [weak self] in
            if blossomDuration > 0 {
                try? await Task.sleep(nanoseconds: blossomDuration)
            }
            guard let self, !Task.isCancelled else { return }
            self.showCompletionBlossoms = false
            self.completionTask = nil
        }
    }

    private func settleInFlightMatchState(_ kind: VehicleJobKind) {
        switch kind {
        case .fireTruck:
            fireTruckMisting = false
            campfireExtinguished = true
            campfireSteamVisible = false
        case .tractor:
            tractorActionProgress = 1.0
            tractorHarvested = true
            tractorSmokeVisible = false
            tractorRocking = false
        case .ferry:
            ferrySailing = false
            ferryRipplesVisible = false
        }
    }

    private func playVehicleCueWithPuff(_ kind: VehicleJobKind) {
        context.haptics.playSoftImpact(intensity: 0.55)
        playVehicleSound(kind)
        soundPuffVehicle = kind
        pressedVehicle = kind

        soundPuffTask?.cancel()
        let duration = timings.soundPuffNs
        soundPuffTask = Task { @MainActor [weak self] in
            if duration > 0 {
                try? await Task.sleep(nanoseconds: duration)
            }
            guard let self, !Task.isCancelled else { return }
            if self.soundPuffVehicle == kind {
                self.soundPuffVehicle = nil
            }
            if self.pressedVehicle == kind {
                self.pressedVehicle = nil
            }
            self.soundPuffTask = nil
        }
    }

    private func playVehicleSound(_ kind: VehicleJobKind) {
        if let bundle = resourceBundle {
            let resourceName = "vehicle_\(kind.rawValue)"
            if bundle.url(forResource: resourceName, withExtension: "caf") != nil {
                context.audio.playLocalSound(named: resourceName, extension: "caf", in: bundle)
                return
            }
        }
        context.audio.playAcousticCue(kind.vehicleCue)
    }

    private func resetRound(reshuffle: Bool) {
        cancelPendingTasks()
        matchedVehicles.removeAll()
        inFlightMatchVehicle = nil
        selectedVehicle = nil
        draggingVehicle = nil
        dragOffset = .zero
        soundPuffVehicle = nil
        pressedVehicle = nil
        curiosityScene = nil

        fireTruckMisting = false
        campfireExtinguished = false
        campfireSteamVisible = false

        tractorActionProgress = 0
        tractorHarvested = false
        tractorSmokeVisible = false
        tractorRocking = false

        ferryAtFarBank = false
        ferrySailing = false
        ferryRipplesVisible = false

        showCompletionBlossoms = false
        showPlayAgainButton = false

        if reshuffle {
            parkingOrder = Self.shuffledOrder(differentFrom: board.pairs.map(\.kind))
        }
    }

    private func cancelPendingTasks() {
        soundPuffTask?.cancel()
        soundPuffTask = nil
        curiosityTask?.cancel()
        curiosityTask = nil
        for (_, task) in actionTasks {
            task.cancel()
        }
        actionTasks.removeAll()
        for (_, task) in reTriggerTasks {
            task.cancel()
        }
        reTriggerTasks.removeAll()
        completionTask?.cancel()
        completionTask = nil
        celebrationAudioTask?.cancel()
        celebrationAudioTask = nil
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingVehicle = nil
        dragOffset = .zero
        selectedVehicle = nil
        soundPuffVehicle = nil
        pressedVehicle = nil
        curiosityScene = nil

        if let inFlight = inFlightMatchVehicle {
            settleInFlightMatchState(inFlight)
            inFlightMatchVehicle = nil
        }
        if isBoardComplete {
            showCompletionBlossoms = false
            showPlayAgainButton = true
        }
        fireTruckMisting = false
        campfireSteamVisible = false
        tractorSmokeVisible = false
        tractorRocking = false
        ferrySailing = false
        ferryRipplesVisible = false

        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        resetRound(reshuffle: true)
    }

    public func onExit() {
        isPaused = true
        cancelPendingTasks()
        draggingVehicle = nil
        dragOffset = .zero
        selectedVehicle = nil
        soundPuffVehicle = nil
        pressedVehicle = nil
        curiosityScene = nil
        fireTruckMisting = false
        campfireSteamVisible = false
        tractorSmokeVisible = false
        tractorRocking = false
        ferrySailing = false
        ferryRipplesVisible = false
        showCompletionBlossoms = false
        inFlightMatchVehicle = nil
        context.audio.stopAllForCurrentGame()
    }
}
