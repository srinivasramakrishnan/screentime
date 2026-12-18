import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 3.1 isolated mini-game module: Forest Friends 2.0 (`forest-friends`).
/// A living storybook woodland clearing with unmistakable peek-a-boo clues before tapping,
/// chunky draggable 1-2-3 acorn foraging for a squirrel, and a calm Sun ↔ Moon Day-to-Twilight toggle.
public struct ForestFriendsModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "forest-friends",
        title: "Forest Friends",
        accessibilityLabel: "Forest Friends",
        parentDescription: "A living storybook woodland clearing where toddlers spot peeking forest clues, feed chunky acorns to a squirrel, and gently turn day into cozy twilight.",
        developmentalDomains: [.causeAndEffect, .earlyCounting, .spatialAndFineMotor, .calmImagination],
        tileTint: .sage,
        tileArtworkName: "forest-friends-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(ForestFriendsTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = ForestFriendsController(context: context)
        return MiniGameSession(
            rootView: AnyView(ForestFriendsView(controller: controller)),
            lifecycle: controller
        )
    }
}

@MainActor
@Observable
public final class ForestFriendsController: MiniGameLifecycle {
    public static let acornIDs: [Int] = [0, 1, 2]
    public static let fireflyIDs: [Int] = [0, 1, 2]
    public static let acornSnapTolerance: CGFloat = CalmTouchTargets.dragSnapRadiusMin

    private static let lastHabitatStorageKey = "lastDiscoveredHabitat"
    private static let owlRestDelayNanoseconds: UInt64 = 850_000_000
    private static let owlWingSpreadNanoseconds: UInt64 = 650_000_000
    private static let gentleReactionNanoseconds: UInt64 = 750_000_000
    private static let fireflyGlowNanoseconds: UInt64 = 600_000_000

    private let context: MiniGameContext
    private var owlResetTask: Task<Void, Never>?
    private var owlWingTask: Task<Void, Never>?
    private var foxTwitchTask: Task<Void, Never>?
    private var bearWaveTask: Task<Void, Never>?
    private var deerBowTask: Task<Void, Never>?
    private var squirrelNibbleTask: Task<Void, Never>?
    private var fireflyTasks: [Int: Task<Void, Never>] = [:]

    public private(set) var isPaused = false
    public private(set) var isTwilight = false

    public private(set) var isOwlAwake = false
    public private(set) var isOwlSpreadingWings = false

    public private(set) var isFoxRevealed = false
    public private(set) var isFoxTwitching = false

    public private(set) var isBearRevealed = false
    public private(set) var isBearWaving = false

    public private(set) var isDeerRevealed = false
    public private(set) var isDeerBowing = false

    public private(set) var isSquirrelNibbling = false
    public private(set) var collectedAcorns: Set<Int> = []
    public private(set) var draggingAcornID: Int?

    public private(set) var glowingFireflies: Set<Int> = []

    public var allAcornsCollected: Bool {
        collectedAcorns.count == Self.acornIDs.count
    }

    public var hasPendingTasks: Bool {
        owlResetTask != nil
            || owlWingTask != nil
            || foxTwitchTask != nil
            || bearWaveTask != nil
            || deerBowTask != nil
            || squirrelNibbleTask != nil
            || !fireflyTasks.isEmpty
    }

    public init(context: MiniGameContext) {
        self.context = context
    }

    // MARK: - Sun ↔ Moon Day-to-Twilight Toggle

    public func toggleSkyMode() {
        guard !isPaused else { return }
        draggingAcornID = nil
        cancelTransientReactionTasks()

        isTwilight.toggle()
        context.storage.set(isTwilight ? "twilight" : "daytime", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.56)
        context.audio.playAcousticCue(.dayTwilightShift)

        if isTwilight {
            // Nocturnal rhythm: Owl wakes wide-eyed and spreads wings once with a calm hoot;
            // daytime friends curl up peacefully in twilight poses.
            isOwlAwake = true
            context.audio.playAcousticCue(.owlHoot)
            triggerOwlWingSpread()
        } else {
            // Morning daylight returns: Owl rests peacefully in pine tree; fireflies clear.
            isOwlAwake = false
            isOwlSpreadingWings = false
            glowingFireflies.removeAll()
        }
    }

    // MARK: - Peek-a-Boo Woodland Habitats

    public func tapOwl() {
        guard !isPaused else { return }
        context.storage.set("owl", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.owlHoot)

        if isTwilight {
            isOwlAwake = true
            triggerOwlWingSpread()
        } else {
            owlResetTask?.cancel()
            isOwlAwake = true
            owlResetTask = Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: Self.owlRestDelayNanoseconds)
                guard let self, !Task.isCancelled else { return }
                if !self.isTwilight {
                    self.isOwlAwake = false
                }
                self.owlResetTask = nil
            }
        }
    }

    public func tapFoxBush() {
        guard !isPaused else { return }
        context.storage.set("fox", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.55)

        if isTwilight {
            // Cozy snuggle-shift without waking harshly
            context.audio.playAcousticCue(.leafRustle)
            triggerFoxTwitch()
            return
        }

        isFoxRevealed.toggle()
        context.audio.playAcousticCue(.leafRustle)
        if isFoxRevealed {
            context.audio.playAcousticCue(.foxYip)
            triggerFoxTwitch()
        } else {
            foxTwitchTask?.cancel()
            foxTwitchTask = nil
            isFoxTwitching = false
        }
    }

    public func tapBearTrunk() {
        guard !isPaused else { return }
        context.storage.set("bear", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.58)
        context.audio.playAcousticCue(.bearHum)

        if isTwilight {
            triggerBearWave()
            return
        }

        isBearRevealed.toggle()
        if isBearRevealed {
            triggerBearWave()
        } else {
            bearWaveTask?.cancel()
            bearWaveTask = nil
            isBearWaving = false
        }
    }

    public func tapDeerRock() {
        guard !isPaused else { return }
        context.storage.set("deer", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.55)
        context.audio.playAcousticCue(.deerChime)

        if isTwilight {
            triggerDeerBow()
            return
        }

        if !isDeerRevealed {
            isDeerRevealed = true
            triggerDeerBow()
        } else {
            deerBowTask?.cancel()
            deerBowTask = nil
            isDeerBowing = false
            isDeerRevealed = false
        }
    }

    // MARK: - Chunky Draggable & Tappable Acorn Foraging (1-2-3)

    public func beginDraggingAcorn(id: Int) {
        guard !isPaused, !isTwilight else { return }
        guard Self.acornIDs.contains(id), !collectedAcorns.contains(id) else { return }
        draggingAcornID = id
    }

    public func endDraggingAcorn(id: Int, withinBasketTarget: Bool) {
        guard draggingAcornID == id else { return }
        draggingAcornID = nil
        guard !isPaused, !isTwilight else { return }

        if withinBasketTarget {
            feedAcorn(id: id)
        } else {
            // Calm glide back to resting spot — zero fail feedback
            context.audio.playAcousticCue(.gentleGlideBack)
        }
    }

    public func tapAcorn(id: Int) {
        guard !isPaused, !isTwilight else { return }
        draggingAcornID = nil
        feedAcorn(id: id)
    }

    private func feedAcorn(id: Int) {
        guard Self.acornIDs.contains(id), !collectedAcorns.contains(id) else { return }

        collectedAcorns.insert(id)
        context.storage.set("acorn", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.56)
        context.audio.playAcousticCue(.munchCrunch)
        context.audio.playAcousticCue(.squirrelChirp)
        triggerSquirrelNibble()
    }

    /// Tapping the squirrel or basket either gives a calm chirp/nibble, or manually drops
    /// 3 fresh acorns once all 3 have been collected (manual only — zero automatic reset).
    public func tapSquirrelOrBasket() {
        guard !isPaused else { return }
        context.haptics.playSoftImpact(intensity: 0.55)

        if isTwilight {
            context.audio.playAcousticCue(.squirrelChirp)
            triggerSquirrelNibble()
            return
        }

        if allAcornsCollected {
            collectedAcorns.removeAll()
            context.audio.playAcousticCue(.acornDrop)
        } else {
            context.audio.playAcousticCue(.squirrelChirp)
        }
        triggerSquirrelNibble()
    }

    // MARK: - Twilight Tap-Only Calm Fireflies

    public func tapFirefly(id: Int) {
        guard !isPaused, isTwilight else { return }
        guard Self.fireflyIDs.contains(id) else { return }

        fireflyTasks[id]?.cancel()
        glowingFireflies.insert(id)
        context.storage.set("firefly", forKey: Self.lastHabitatStorageKey)
        context.haptics.playSoftImpact(intensity: 0.52)
        context.audio.playAcousticCue(.fireflyChime)

        fireflyTasks[id] = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.fireflyGlowNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.glowingFireflies.remove(id)
            self.fireflyTasks[id] = nil
        }
    }

    // MARK: - One-Shot Settling Motion Helpers (<= 1.2s Hard Ceiling, Zero Idle Loops)

    private func triggerOwlWingSpread() {
        owlWingTask?.cancel()
        isOwlSpreadingWings = true
        owlWingTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.owlWingSpreadNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isOwlSpreadingWings = false
            self.owlWingTask = nil
        }
    }

    private func triggerFoxTwitch() {
        foxTwitchTask?.cancel()
        isFoxTwitching = true
        foxTwitchTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.gentleReactionNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isFoxTwitching = false
            self.foxTwitchTask = nil
        }
    }

    private func triggerBearWave() {
        bearWaveTask?.cancel()
        isBearWaving = true
        bearWaveTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.gentleReactionNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isBearWaving = false
            self.bearWaveTask = nil
        }
    }

    private func triggerDeerBow() {
        deerBowTask?.cancel()
        isDeerBowing = true
        deerBowTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.gentleReactionNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isDeerBowing = false
            self.deerBowTask = nil
        }
    }

    private func triggerSquirrelNibble() {
        squirrelNibbleTask?.cancel()
        isSquirrelNibbling = true
        squirrelNibbleTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.gentleReactionNanoseconds)
            guard let self, !Task.isCancelled else { return }
            self.isSquirrelNibbling = false
            self.squirrelNibbleTask = nil
        }
    }

    // MARK: - MiniGameLifecycle

    public func onEnter() {
        isPaused = false
    }

    public func onPause() {
        isPaused = true
        draggingAcornID = nil
        cancelPendingTasks()
        context.audio.stopAllForCurrentGame()
    }

    public func onResume() {
        isPaused = false
    }

    public func onReset() {
        cancelPendingTasks()
        isTwilight = false
        isOwlAwake = false
        isOwlSpreadingWings = false
        isFoxRevealed = false
        isFoxTwitching = false
        isBearRevealed = false
        isBearWaving = false
        isDeerRevealed = false
        isDeerBowing = false
        isSquirrelNibbling = false
        draggingAcornID = nil
        collectedAcorns.removeAll()
        glowingFireflies.removeAll()
    }

    public func onExit() {
        isPaused = true
        onReset()
        context.audio.stopAllForCurrentGame()
    }

    private func cancelTransientReactionTasks() {
        owlResetTask?.cancel()
        owlResetTask = nil
        owlWingTask?.cancel()
        owlWingTask = nil
        foxTwitchTask?.cancel()
        foxTwitchTask = nil
        bearWaveTask?.cancel()
        bearWaveTask = nil
        deerBowTask?.cancel()
        deerBowTask = nil
        squirrelNibbleTask?.cancel()
        squirrelNibbleTask = nil
        for task in fireflyTasks.values {
            task.cancel()
        }
        fireflyTasks.removeAll()
        isFoxTwitching = false
        isBearWaving = false
        isDeerBowing = false
        isSquirrelNibbling = false
        isOwlSpreadingWings = false
    }

    private func cancelPendingTasks() {
        cancelTransientReactionTasks()
    }
}
