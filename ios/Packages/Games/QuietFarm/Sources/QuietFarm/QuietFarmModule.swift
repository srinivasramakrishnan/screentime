import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 3.1 isolated mini-game module: Quiet Farm 2.0 (`quiet-farm`).
/// Tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg,
/// gather soft wool, and drive hay in a hitched tractor trailer to the barn.
public struct QuietFarmModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "quiet-farm",
        title: "Quiet Farm",
        accessibilityLabel: "Quiet Farm",
        parentDescription: "A tactile wooden-toy farmyard where toddlers feed friendly animals, hatch a speckled egg, gather soft wool, and drive hay to the barn.",
        developmentalDomains: [.causeAndEffect, .auditoryRecognition, .spatialAndFineMotor, .calmImagination],
        tileTint: .terracotta,
        tileArtworkName: "quiet-farm-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(QuietFarmTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = QuietFarmController(context: context)
        return MiniGameSession(
            rootView: AnyView(QuietFarmView(controller: controller)),
            lifecycle: controller
        )
    }
}

public enum FarmAnimal: String, CaseIterable, Hashable, Sendable {
    case sheep
    case cow
    case hen

    public var acousticCue: CalmAcousticCue {
        switch self {
        case .sheep: return .sheepSoft
        case .cow: return .cowLow
        case .hen: return .henCluck
        }
    }

    public var preferredFood: FarmFood {
        switch self {
        case .sheep: return .clover
        case .cow: return .hay
        case .hen: return .grain
        }
    }

    public var accessibilityLabel: String {
        switch self {
        case .sheep: return "Wooly sheep"
        case .cow: return "Gentle cow"
        case .hen: return "Little hen"
        }
    }
}

public enum FarmFood: String, CaseIterable, Hashable, Sendable {
    case hay
    case grain
    case clover

    public var targetAnimal: FarmAnimal {
        switch self {
        case .hay: return .cow
        case .grain: return .hen
        case .clover: return .sheep
        }
    }

    public var accessibilityLabel: String {
        switch self {
        case .hay: return "Hay bundle"
        case .grain: return "Golden grain"
        case .clover: return "Clover tuft"
        }
    }
}

public enum BarnRevealKind: Int, CaseIterable, Sendable {
    case hayAndChick = 0
    case restingLamb = 1

    public var next: BarnRevealKind {
        self == .hayAndChick ? .restingLamb : .hayAndChick
    }
}

public enum HenNestState: String, Equatable, Sendable {
    case empty
    case speckledEgg
    case hatchedChick
}

public enum TrailerCargo: String, Equatable, Sendable {
    case hayBale
    case empty
    case chickPassenger
    case lambPassenger
}

@MainActor
@Observable
public final class QuietFarmController: MiniGameLifecycle {
    private static let barnRevealStorageKey = "lastBarnRevealIndex"
    private static let animalRestDelayNanoseconds: UInt64 = 900_000_000
    private static let followUpCueDelayNanoseconds: UInt64 = 280_000_000
    private static let tractorRestDelayNanoseconds: UInt64 = 520_000_000
    private static let secondaryRestDelayNanoseconds: UInt64 = 520_000_000

    public static let maxWoolBasketCount = 3
    public static let barnDeliveryZoneThreshold: CGFloat = 0.20
    public static let haystackReloadZoneThreshold: CGFloat = 0.84
    public static let initialTractorProgress: CGFloat = 0.78

    private let context: MiniGameContext
    private var animalResetTasks: [FarmAnimal: Task<Void, Never>] = [:]
    private var tractorRestTask: Task<Void, Never>?
    private var secondaryTasks: [String: Task<Void, Never>] = [:]
    private var hasPlayedDragRollCue = false
    private var tractorDirection: CGFloat = -1.0

    public private(set) var isPaused = false
    public private(set) var isBarnOpen = false
    public private(set) var barnReveal: BarnRevealKind
    public private(set) var deliveredHayCount = 0
    public private(set) var isBarnDeliveryHighlighted = false

    public private(set) var activeAnimals: Set<FarmAnimal> = []
    public private(set) var feedingAnimals: Set<FarmAnimal> = []
    public private(set) var animalTriggerCounts: [FarmAnimal: Int] = [:]

    public private(set) var selectedFood: FarmFood?

    // Cow + Milk Pail loop
    public private(set) var isMilkPailFilled = false
    public private(set) var isMilkPailSwirling = false

    // Hen + Egg + Baby Chick loop
    public private(set) var henNestState: HenNestState = .empty
    public private(set) var isChickHopping = false

    // Sheep + Wool Tuft + Woven Wool Basket loop
    public private(set) var hasWoolTuftReady = false
    public private(set) var woolBasketCount = 0
    public private(set) var isWoolBasketResetting = false

    // Tractor + Hitched Trailer loop
    public private(set) var tractorProgress: CGFloat = QuietFarmController.initialTractorProgress
    public private(set) var tractorWheelDegrees: Double = 0
    public private(set) var isTractorMoving = false
    public private(set) var trailerCargo: TrailerCargo = .hayBale

    public var hasPendingTasks: Bool {
        !animalResetTasks.isEmpty || tractorRestTask != nil || !secondaryTasks.isEmpty
    }

    public init(context: MiniGameContext) {
        self.context = context
        let savedIndex = context.storage.value(Int.self, forKey: Self.barnRevealStorageKey, default: 0)
        self.barnReveal = BarnRevealKind(rawValue: savedIndex) ?? .hayAndChick
    }

    // MARK: - Barn Door

    public func tapBarn() {
        guard !isPaused else { return }
        if !isBarnOpen {
            barnReveal = barnReveal.next
            context.storage.set(barnReveal.rawValue, forKey: Self.barnRevealStorageKey)
        }
        isBarnOpen.toggle()
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.barnDoor)

        if isBarnOpen {
            deliverHayIfAtOpenBarn()
        }
    }

    // MARK: - Feed Tray & Dual-Mode Feeding (Tap OR Drag)

    public func tapFood(_ food: FarmFood) {
        guard !isPaused else { return }
        if selectedFood == food {
            selectedFood = nil
        } else {
            selectedFood = food
        }
        context.haptics.playSoftImpact(intensity: 0.52)
        context.audio.playAcousticCue(.woodblockTap)
    }

    @discardableResult
    public func dropFood(_ food: FarmFood, onto animal: FarmAnimal?) -> Bool {
        guard !isPaused else { return false }
        selectedFood = nil

        guard let animal, food.targetAnimal == animal else {
            // Zero fail sound or shake — gentle calm glide-back cue only.
            context.audio.playAcousticCue(.gentleGlideBack)
            return false
        }

        feed(animal, with: food)
        return true
    }

    public func tapAnimal(_ animal: FarmAnimal) {
        guard !isPaused else { return }

        if let food = selectedFood {
            if food.targetAnimal == animal {
                selectedFood = nil
                feed(animal, with: food)
            } else {
                selectedFood = nil
                context.audio.playAcousticCue(.gentleGlideBack)
            }
            return
        }

        // Direct animal tap without food selected: friendly immediate greeting + mute-parity pose.
        animalResetTasks[animal]?.cancel()
        activeAnimals.insert(animal)
        feedingAnimals.remove(animal)
        animalTriggerCounts[animal, default: 0] += 1

        context.haptics.playSoftImpact(intensity: 0.58)
        context.audio.playAcousticCue(animal.acousticCue)

        animalResetTasks[animal] = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.animalRestDelayNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.activeAnimals.remove(animal)
            self.animalResetTasks[animal] = nil
        }
    }

    public func feed(_ animal: FarmAnimal, with food: FarmFood) {
        guard !isPaused, food.targetAnimal == animal else { return }

        animalResetTasks[animal]?.cancel()
        activeAnimals.insert(animal)
        feedingAnimals.insert(animal)
        animalTriggerCounts[animal, default: 0] += 1
        context.haptics.playSoftImpact(intensity: 0.60)

        var followUpCue: CalmAcousticCue?

        switch animal {
        case .cow:
            isMilkPailFilled = true
            context.audio.playAcousticCue(.munchCrunch)
            followUpCue = .cowLow

        case .hen:
            henNestState = .speckledEgg
            isChickHopping = false
            context.audio.playAcousticCue(.henCluck)

        case .sheep:
            hasWoolTuftReady = true
            context.audio.playAcousticCue(.munchCrunch)
            followUpCue = .sheepSoft
        }

        animalResetTasks[animal] = Task { @MainActor [weak self] in
            if let followUpCue {
                try? await Task.sleep(nanoseconds: Self.followUpCueDelayNanoseconds)
                guard let self, !Task.isCancelled, !self.isPaused else { return }
                self.context.audio.playAcousticCue(followUpCue)
                let remaining = Self.animalRestDelayNanoseconds - Self.followUpCueDelayNanoseconds
                try? await Task.sleep(nanoseconds: remaining)
            } else {
                try? await Task.sleep(nanoseconds: Self.animalRestDelayNanoseconds)
            }
            guard let self, !Task.isCancelled else { return }
            self.activeAnimals.remove(animal)
            self.feedingAnimals.remove(animal)
            self.animalResetTasks[animal] = nil
        }
    }

    // MARK: - Secondary Harvest & Discovery Loops

    public func tapMilkPail() {
        guard !isPaused, isMilkPailFilled else { return }
        isMilkPailFilled = false
        isMilkPailSwirling = true
        context.haptics.playSoftImpact(intensity: 0.56)
        context.audio.playAcousticCue(.milkPour)

        scheduleSecondaryReset(key: "milkPail") { controller in
            controller.isMilkPailSwirling = false
        }
    }

    public func tapEggOrChick() {
        guard !isPaused else { return }

        switch henNestState {
        case .empty:
            return

        case .speckledEgg:
            henNestState = .hatchedChick
            isChickHopping = true
            context.haptics.playSoftImpact(intensity: 0.60)
            context.audio.playAcousticCue(.eggCrack)

            secondaryTasks["eggHatch"]?.cancel()
            secondaryTasks["eggHatch"] = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 220_000_000)
                guard let self, !Task.isCancelled, !self.isPaused else { return }
                self.context.audio.playAcousticCue(.chickPeep)
                try? await Task.sleep(nanoseconds: 380_000_000)
                guard !Task.isCancelled else { return }
                self.isChickHopping = false
                self.secondaryTasks["eggHatch"] = nil
            }

        case .hatchedChick:
            isChickHopping = true
            context.haptics.playSoftImpact(intensity: 0.55)
            context.audio.playAcousticCue(.chickPeep)

            scheduleSecondaryReset(key: "chickHop") { controller in
                controller.isChickHopping = false
            }
        }
    }

    public func tapWoolTuft() {
        guard !isPaused, hasWoolTuftReady else { return }
        hasWoolTuftReady = false
        woolBasketCount = min(woolBasketCount + 1, Self.maxWoolBasketCount)
        context.haptics.playSoftImpact(intensity: 0.56)
        context.audio.playAcousticCue(.woolFluff)
    }

    public func tapWoolBasket() {
        guard !isPaused, woolBasketCount > 0 else { return }
        if woolBasketCount >= Self.maxWoolBasketCount {
            woolBasketCount = 0
            isWoolBasketResetting = true
            context.haptics.playSoftImpact(intensity: 0.56)
            context.audio.playAcousticCue(.woodblockTap)

            scheduleSecondaryReset(key: "woolBasket") { controller in
                controller.isWoolBasketResetting = false
            }
        } else {
            context.haptics.playSoftImpact(intensity: 0.52)
            context.audio.playAcousticCue(.woolFluff)
        }
    }

    // MARK: - Tractor + Hitched Trailer & Barn Delivery

    public func updateTractorDrag(toProgress rawProgress: CGFloat) {
        guard !isPaused else { return }
        let clamped = min(max(rawProgress, 0.0), 1.0)
        let delta = clamped - tractorProgress
        tractorProgress = clamped
        tractorWheelDegrees += Double(delta) * 360.0
        isTractorMoving = true

        if !hasPlayedDragRollCue && abs(delta) > 0.015 {
            hasPlayedDragRollCue = true
            context.haptics.playSoftImpact(intensity: 0.52)
            context.audio.playAcousticCue(.tractorRoll)
        }

        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()
    }

    public func endTractorDrag() {
        hasPlayedDragRollCue = false
        isTractorMoving = false
        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()
    }

    public func tapTractor() {
        guard !isPaused else { return }
        tractorRestTask?.cancel()

        // If carrying hay and barn is open, bias direction toward the barn on the left.
        if trailerCargo == .hayBale && isBarnOpen && tractorProgress > Self.barnDeliveryZoneThreshold {
            tractorDirection = -1.0
        }

        let step: CGFloat = 0.24
        var target = tractorProgress + (step * tractorDirection)
        if target > 1.0 {
            tractorDirection = -1.0
            target = max(0.0, tractorProgress - step)
        } else if target < 0.0 {
            tractorDirection = 1.0
            target = min(1.0, tractorProgress + step)
        }

        let clampedTarget = min(max(target, 0.0), 1.0)
        let delta = clampedTarget - tractorProgress
        tractorProgress = clampedTarget
        tractorWheelDegrees += Double(delta) * 360.0
        isTractorMoving = true

        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.tractorRoll)

        deliverHayIfAtOpenBarn()
        reloadHayIfAtHaystack()

        tractorRestTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.tractorRestDelayNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isTractorMoving = false
            self.tractorRestTask = nil
        }
    }

    public func tapHaystack() {
        guard !isPaused else { return }
        trailerCargo = .hayBale
        context.haptics.playSoftImpact(intensity: 0.54)
        context.audio.playAcousticCue(.woodblockTap)
    }

    public func toggleTrailerPassenger() {
        guard !isPaused else { return }
        switch trailerCargo {
        case .empty:
            if henNestState == .hatchedChick {
                trailerCargo = .chickPassenger
                context.haptics.playSoftImpact(intensity: 0.55)
                context.audio.playAcousticCue(.chickPeep)
            } else if isBarnOpen && barnReveal == .restingLamb {
                trailerCargo = .lambPassenger
                context.haptics.playSoftImpact(intensity: 0.55)
                context.audio.playAcousticCue(.sheepSoft)
            } else {
                trailerCargo = .hayBale
                context.haptics.playSoftImpact(intensity: 0.54)
                context.audio.playAcousticCue(.woodblockTap)
            }
        case .chickPassenger, .lambPassenger:
            trailerCargo = .empty
            context.haptics.playSoftImpact(intensity: 0.52)
            context.audio.playAcousticCue(.woodblockTap)
        case .hayBale:
            tapTractor()
        }
    }

    private func deliverHayIfAtOpenBarn() {
        guard isBarnOpen,
              trailerCargo == .hayBale,
              tractorProgress <= Self.barnDeliveryZoneThreshold else {
            return
        }

        trailerCargo = .empty
        deliveredHayCount += 1
        isBarnDeliveryHighlighted = true
        tractorDirection = 1.0

        context.haptics.playSoftImpact(intensity: 0.62)
        context.audio.playAcousticCue(.woodblockTap)

        scheduleSecondaryReset(key: "barnDelivery", duration: 680_000_000) { controller in
            controller.isBarnDeliveryHighlighted = false
        }
    }

    private func reloadHayIfAtHaystack() {
        guard trailerCargo == .empty,
              tractorProgress >= Self.haystackReloadZoneThreshold else {
            return
        }

        // If chick is hatched, let child enjoy a gentle passenger ride; otherwise reload fresh hay.
        if henNestState == .hatchedChick {
            trailerCargo = .chickPassenger
            context.audio.playAcousticCue(.chickPeep)
        } else {
            trailerCargo = .hayBale
            context.audio.playAcousticCue(.woodblockTap)
        }
        tractorDirection = -1.0
        context.haptics.playSoftImpact(intensity: 0.54)
    }

    private func scheduleSecondaryReset(
        key: String,
        duration: UInt64? = nil,
        onComplete: @escaping @MainActor (QuietFarmController) -> Void
    ) {
        let sleepDuration = duration ?? Self.secondaryRestDelayNanoseconds
        secondaryTasks[key]?.cancel()
        secondaryTasks[key] = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: sleepDuration)
            guard let self, !Task.isCancelled else { return }
            onComplete(self)
            self.secondaryTasks[key] = nil
        }
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        cancelPendingTasks()
        hasPlayedDragRollCue = false
        isTractorMoving = false
        selectedFood = nil
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        isBarnOpen = false
        deliveredHayCount = 0
        isBarnDeliveryHighlighted = false
        activeAnimals.removeAll()
        feedingAnimals.removeAll()
        selectedFood = nil
        isMilkPailFilled = false
        isMilkPailSwirling = false
        henNestState = .empty
        isChickHopping = false
        hasWoolTuftReady = false
        woolBasketCount = 0
        isWoolBasketResetting = false
        tractorProgress = Self.initialTractorProgress
        tractorWheelDegrees = 0
        tractorDirection = -1.0
        isTractorMoving = false
        trailerCargo = .hayBale
        hasPlayedDragRollCue = false
    }

    public func onExit() {
        isPaused = true
        onReset()
        context.audio.stopAllForCurrentGame()
    }

    private func cancelPendingTasks() {
        for task in animalResetTasks.values {
            task.cancel()
        }
        animalResetTasks.removeAll()
        tractorRestTask?.cancel()
        tractorRestTask = nil
        for task in secondaryTasks.values {
            task.cancel()
        }
        secondaryTasks.removeAll()
    }
}
