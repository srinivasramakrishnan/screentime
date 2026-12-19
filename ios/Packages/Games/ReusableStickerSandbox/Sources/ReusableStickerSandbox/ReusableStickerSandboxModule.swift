import CoreDesignSystem
import Foundation
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Reusable Sticker Sandbox (`reusable-sticker-sandbox`).
/// A calm, open-ended storybook sticker book with four switchable scenes (Farm, Forest, Beach, Kitchen),
/// 20 chunky stickers inspired by CalmPlay worlds, playful tap animations, and a zero-permission in-app gallery.
public struct ReusableStickerSandboxModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "reusable-sticker-sandbox",
        title: "Sticker Box",
        accessibilityLabel: "Reusable Sticker Sandbox",
        parentDescription: "A calm, open-ended storybook sticker book with four switchable scenes (Farm, Forest, Beach, Kitchen), chunky stickers inspired by every CalmPlay world, playful tap animations, and a gentle snapshot camera with an in-app gallery.",
        developmentalDomains: [
            .calmImagination,
            .spatialAndFineMotor,
            .causeAndEffect
        ],
        tileTint: .ochre,
        tileArtworkName: "reusable-sticker-sandbox-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(StickerBoxTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = ReusableStickerSandboxController(context: context)
        return MiniGameSession(
            rootView: AnyView(ReusableStickerSandboxView(controller: controller)),
            lifecycle: controller
        )
    }
}

// MARK: - Domain Models

public enum StickerBackdrop: String, CaseIterable, Identifiable, Hashable, Sendable, Codable {
    case farm
    case forest
    case beach
    case kitchen

    public var id: String { rawValue }

    public var accessibilityTitle: String {
        switch self {
        case .farm: return "Farm scene"
        case .forest: return "Forest scene"
        case .beach: return "Beach scene"
        case .kitchen: return "Kitchen scene"
        }
    }

    public var shortLabel: String {
        switch self {
        case .farm: return "Farm"
        case .forest: return "Forest"
        case .beach: return "Beach"
        case .kitchen: return "Kitchen"
        }
    }
}

public enum StickerCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case animals
    case food
    case vehicles
    case shapes

    public var id: String { rawValue }

    public var accessibilityTitle: String {
        switch self {
        case .animals: return "Animals"
        case .food: return "Berries and food"
        case .vehicles: return "Vehicles"
        case .shapes: return "Shapes and nature"
        }
    }

    public var symbolName: String {
        switch self {
        case .animals: return "pawprint.fill"
        case .food: return "leaf.fill"
        case .vehicles: return "sailboat.fill"
        case .shapes: return "star.fill"
        }
    }

    public var stickers: [StickerKind] {
        StickerKind.allCases.filter { $0.category == self }
    }
}

public enum StickerTapAnimation: String, Hashable, Sendable {
    case hop
    case wiggle
    case spin
    case bob

    public var durationSeconds: Double {
        switch self {
        case .hop: return 0.45
        case .wiggle: return 0.45
        case .spin: return 0.55
        case .bob: return 0.42
        }
    }
}

public enum StickerKind: String, CaseIterable, Identifiable, Hashable, Sendable, Codable {
    // Animals (8)
    case cow = "cow"
    case sheep = "sheep"
    case hen = "hen"
    case chick = "chick"
    case fox = "fox"
    case owl = "owl"
    case bear = "bear"
    case frog = "frog"

    // Berries & Food (4)
    case strawberry = "strawberry"
    case blueberry = "blueberry"
    case acorn = "acorn"
    case milkPail = "milk-pail"

    // Vehicles (4)
    case tractor = "tractor"
    case sailboat = "sailboat"
    case caterpillar = "caterpillar"
    case ferry = "ferry"

    // Shapes & Nature (4)
    case butterfly = "butterfly"
    case pumpkin = "pumpkin"
    case starBlock = "star-block"
    case blossom = "blossom"

    public var id: String { rawValue }

    public var accessibilityTitle: String {
        switch self {
        case .cow: return "Cow sticker"
        case .sheep: return "Sheep sticker"
        case .hen: return "Hen sticker"
        case .chick: return "Chick sticker"
        case .fox: return "Fox sticker"
        case .owl: return "Owl sticker"
        case .bear: return "Bear sticker"
        case .frog: return "Frog sticker"
        case .strawberry: return "Strawberry sticker"
        case .blueberry: return "Blueberry sticker"
        case .acorn: return "Acorn sticker"
        case .milkPail: return "Milk pail sticker"
        case .tractor: return "Tractor sticker"
        case .sailboat: return "Sailboat sticker"
        case .caterpillar: return "Caterpillar engine sticker"
        case .ferry: return "Ferry sticker"
        case .butterfly: return "Butterfly sticker"
        case .pumpkin: return "Pumpkin sticker"
        case .starBlock: return "Wooden star sticker"
        case .blossom: return "Blossom sticker"
        }
    }

    public var category: StickerCategory {
        switch self {
        case .cow, .sheep, .hen, .chick, .fox, .owl, .bear, .frog:
            return .animals
        case .strawberry, .blueberry, .acorn, .milkPail:
            return .food
        case .tractor, .sailboat, .caterpillar, .ferry:
            return .vehicles
        case .butterfly, .pumpkin, .starBlock, .blossom:
            return .shapes
        }
    }

    public var tapAnimation: StickerTapAnimation {
        switch self {
        case .frog, .chick, .cow, .fox, .butterfly:
            return .hop
        case .sheep, .bear, .hen, .tractor, .pumpkin, .strawberry:
            return .wiggle
        case .starBlock, .acorn, .blueberry:
            return .spin
        case .owl, .sailboat, .caterpillar, .milkPail, .blossom, .ferry:
            return .bob
        }
    }

    public var relativeScale: CGFloat {
        switch self {
        case .cow, .tractor, .bear:
            return 1.15
        case .chick, .strawberry, .blueberry, .acorn, .frog, .blossom:
            return 0.78
        case .sheep, .hen, .fox, .owl, .milkPail, .sailboat, .caterpillar, .ferry, .butterfly, .pumpkin, .starBlock:
            return 1.0
        }
    }

    public var acousticCue: CalmAcousticCue {
        switch self {
        case .cow: return .cowLow
        case .sheep: return .sheepSoft
        case .hen: return .henCluck
        case .chick: return .chickPeep
        case .fox: return .foxYip
        case .owl: return .owlHoot
        case .bear: return .bearHum
        case .frog: return .rabbitHop
        case .strawberry: return .munchCrunch
        case .blueberry: return .marimbaG4
        case .acorn: return .acornDrop
        case .milkPail: return .milkPour
        case .tractor: return .tractorRoll
        case .sailboat: return .waterSplash
        case .caterpillar: return .marimbaE4
        case .ferry: return .marimbaD4
        case .butterfly: return .marimbaA4
        case .pumpkin: return .marimbaC4
        case .starBlock: return .marimbaC5
        case .blossom: return .deerChime
        }
    }
}

public struct PlacedSticker: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let kind: StickerKind
    /// Normalized horizontal coordinate in `0.0...1.0`.
    public var normalizedX: Double
    /// Normalized vertical coordinate in `0.0...1.0`.
    public var normalizedY: Double

    public init(
        id: UUID = UUID(),
        kind: StickerKind,
        normalizedX: Double,
        normalizedY: Double
    ) {
        self.id = id
        self.kind = kind
        self.normalizedX = Self.clamp(normalizedX)
        self.normalizedY = Self.clamp(normalizedY)
    }

    public static func clamp(_ value: Double) -> Double {
        guard value.isFinite else { return 0.5 }
        return min(max(value, 0.0), 1.0)
    }
}

// MARK: - Persistence Models (Zero-Permission Local JSON Gallery)

public struct SavedStickerRecord: Codable, Equatable, Sendable, Identifiable {
    public let id: UUID
    public let stickerID: String
    public let x: Double
    public let y: Double

    public init(id: UUID = UUID(), stickerID: String, x: Double, y: Double) {
        self.id = id
        self.stickerID = stickerID
        self.x = PlacedSticker.clamp(x)
        self.y = PlacedSticker.clamp(y)
    }

    public init(from placed: PlacedSticker) {
        self.id = placed.id
        self.stickerID = placed.kind.rawValue
        self.x = PlacedSticker.clamp(placed.normalizedX)
        self.y = PlacedSticker.clamp(placed.normalizedY)
    }
}

public struct StickerSnapshot: Codable, Equatable, Sendable, Identifiable {
    public static let currentSchemaVersion = 1

    public let schemaVersion: Int
    public let id: UUID
    public let backdropID: String
    public let stickers: [SavedStickerRecord]
    public let createdAt: Date

    public init(
        schemaVersion: Int = Self.currentSchemaVersion,
        id: UUID = UUID(),
        backdropID: String,
        stickers: [SavedStickerRecord],
        createdAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.backdropID = backdropID
        self.stickers = stickers
        self.createdAt = createdAt
    }

    public var resolvedBackdrop: StickerBackdrop? {
        StickerBackdrop(rawValue: backdropID)
    }

    /// Lossy decode of placed stickers: silently skips any unknown raw sticker IDs.
    public var resolvedStickers: [PlacedSticker] {
        stickers.compactMap { record in
            guard let kind = StickerKind(rawValue: record.stickerID) else {
                return nil
            }
            return PlacedSticker(
                id: record.id,
                kind: kind,
                normalizedX: record.x,
                normalizedY: record.y
            )
        }
    }
}

public struct StickerGalleryStoreEnvelope: Codable, Equatable, Sendable {
    public let schemaVersion: Int
    public let snapshots: [StickerSnapshot]

    public init(schemaVersion: Int = StickerSnapshot.currentSchemaVersion, snapshots: [StickerSnapshot]) {
        self.schemaVersion = schemaVersion
        self.snapshots = snapshots
    }
}

// MARK: - Pure Testable State Machine

public struct ReusableStickerSandboxState: Equatable, Sendable {
    public static let maxPlacedStickers = 24
    public static let maxSnapshots = 12
    public static let storageKey = "gallery"
    public static let shutterCooldownSeconds: TimeInterval = 0.40
    public static let dismissZoneInsetPt: CGFloat = 20

    public var backdrop: StickerBackdrop
    public var placedStickers: [PlacedSticker]
    public var gallery: [StickerSnapshot]
    public var lastCaptureDate: Date?

    private var stampCounter: Int = 0

    public init(
        backdrop: StickerBackdrop = .farm,
        placedStickers: [PlacedSticker] = [],
        gallery: [StickerSnapshot] = [],
        lastCaptureDate: Date? = nil
    ) {
        self.backdrop = backdrop
        self.placedStickers = Array(placedStickers.suffix(Self.maxPlacedStickers))
        self.gallery = Array(gallery.suffix(Self.maxSnapshots))
        self.lastCaptureDate = lastCaptureDate
    }

    /// Deepened dismiss threshold: sticker center must travel past tray top edge + `20pt`.
    public static func isInDismissZone(stickerCenterY: CGFloat, trayTopY: CGFloat) -> Bool {
        stickerCenterY >= trayTopY + dismissZoneInsetPt
    }

    @discardableResult
    public mutating func placeSticker(
        _ kind: StickerKind,
        normalizedX: Double,
        normalizedY: Double,
        id: UUID = UUID()
    ) -> (placed: PlacedSticker, evicted: PlacedSticker?) {
        var evicted: PlacedSticker?
        if placedStickers.count >= Self.maxPlacedStickers {
            evicted = placedStickers.removeFirst()
        }
        let sticker = PlacedSticker(
            id: id,
            kind: kind,
            normalizedX: normalizedX,
            normalizedY: normalizedY
        )
        placedStickers.append(sticker)
        return (sticker, evicted)
    }

    /// Age-3 tap-to-stamp fallback: gently spreads stamped stickers near center canvas.
    @discardableResult
    public mutating func stampSticker(nearCenter kind: StickerKind) -> (placed: PlacedSticker, evicted: PlacedSticker?) {
        let offsets: [(Double, Double)] = [
            (0.00, 0.00),
            (-0.14, -0.06),
            (0.14, -0.05),
            (-0.10, 0.10),
            (0.12, 0.09),
            (0.00, -0.14),
            (-0.20, 0.02),
            (0.20, 0.01)
        ]
        let (dx, dy) = offsets[stampCounter % offsets.count]
        stampCounter += 1
        return placeSticker(kind, normalizedX: 0.50 + dx, normalizedY: 0.52 + dy)
    }

    public mutating func moveSticker(id: UUID, toNormalizedX x: Double, y: Double, bringToFront: Bool = true) {
        guard let index = placedStickers.firstIndex(where: { $0.id == id }) else { return }
        var sticker = placedStickers[index]
        sticker.normalizedX = PlacedSticker.clamp(x)
        sticker.normalizedY = PlacedSticker.clamp(y)
        if bringToFront {
            placedStickers.remove(at: index)
            placedStickers.append(sticker)
        } else {
            placedStickers[index] = sticker
        }
    }

    public mutating func bringToFront(id: UUID) {
        guard let index = placedStickers.firstIndex(where: { $0.id == id }) else { return }
        guard index != placedStickers.count - 1 else { return }
        let sticker = placedStickers.remove(at: index)
        placedStickers.append(sticker)
    }

    @discardableResult
    public mutating func removeSticker(id: UUID) -> PlacedSticker? {
        guard let index = placedStickers.firstIndex(where: { $0.id == id }) else { return nil }
        return placedStickers.remove(at: index)
    }

    /// Switches scenic backdrop while preserving all placed stickers for cross-world storytelling.
    public mutating func switchBackdrop(to newBackdrop: StickerBackdrop) {
        backdrop = newBackdrop
    }

    public func canCaptureSnapshot(at now: Date) -> Bool {
        guard let last = lastCaptureDate else { return true }
        return now.timeIntervalSince(last) + 1e-6 >= Self.shutterCooldownSeconds
    }

    /// Creates and stores a new snapshot (FIFO-trimmed to 12 most recent) when outside the cooldown window.
    @discardableResult
    public mutating func captureSnapshot(at now: Date = Date(), id: UUID = UUID()) -> StickerSnapshot? {
        guard canCaptureSnapshot(at: now) else { return nil }
        lastCaptureDate = now
        let snapshot = StickerSnapshot(
            schemaVersion: StickerSnapshot.currentSchemaVersion,
            id: id,
            backdropID: backdrop.rawValue,
            stickers: placedStickers.map { SavedStickerRecord(from: $0) },
            createdAt: now
        )
        gallery.append(snapshot)
        if gallery.count > Self.maxSnapshots {
            gallery.removeFirst(gallery.count - Self.maxSnapshots)
        }
        return snapshot
    }

    /// Restores a snapshot onto the live canvas, silently skipping any unknown sticker IDs.
    @discardableResult
    public mutating func loadSnapshot(_ snapshot: StickerSnapshot) -> Bool {
        guard let validBackdrop = snapshot.resolvedBackdrop else { return false }
        backdrop = validBackdrop
        let decoded = snapshot.resolvedStickers.map {
            PlacedSticker(
                id: UUID(),
                kind: $0.kind,
                normalizedX: $0.normalizedX,
                normalizedY: $0.normalizedY
            )
        }
        placedStickers = Array(decoded.suffix(Self.maxPlacedStickers))
        return true
    }

    public mutating func deleteSnapshot(id: UUID) {
        gallery.removeAll { $0.id == id }
    }

    /// Resets only the live canvas (keeping the child's saved gallery intact).
    public mutating func resetCanvas() {
        backdrop = .farm
        placedStickers.removeAll()
        stampCounter = 0
    }

    /// Encodes the gallery into a versioned envelope safe for `MiniGameStorage`.
    public func makeGalleryEnvelope() -> StickerGalleryStoreEnvelope {
        StickerGalleryStoreEnvelope(
            schemaVersion: StickerSnapshot.currentSchemaVersion,
            snapshots: Array(gallery.suffix(Self.maxSnapshots))
        )
    }

    /// Loads gallery safely from `MiniGameStorage`, skipping unknown backdrop/sticker IDs and corrupt payloads.
    public static func loadGallery(from storage: MiniGameStorage) -> [StickerSnapshot] {
        guard let envelope = storage.value(StickerGalleryStoreEnvelope.self, forKey: storageKey),
              envelope.schemaVersion == StickerSnapshot.currentSchemaVersion else {
            return []
        }
        let validSnapshots: [StickerSnapshot] = envelope.snapshots.compactMap { snapshot in
            guard snapshot.schemaVersion == StickerSnapshot.currentSchemaVersion,
                  snapshot.resolvedBackdrop != nil else {
                return nil
            }
            let sanitizedRecords = snapshot.stickers.compactMap { record -> SavedStickerRecord? in
                guard StickerKind(rawValue: record.stickerID) != nil else { return nil }
                return SavedStickerRecord(
                    id: record.id,
                    stickerID: record.stickerID,
                    x: record.x,
                    y: record.y
                )
            }
            return StickerSnapshot(
                schemaVersion: snapshot.schemaVersion,
                id: snapshot.id,
                backdropID: snapshot.backdropID,
                stickers: sanitizedRecords,
                createdAt: snapshot.createdAt
            )
        }
        return Array(validSnapshots.suffix(maxSnapshots))
    }

    public func saveGallery(to storage: MiniGameStorage) {
        storage.set(makeGalleryEnvelope(), forKey: Self.storageKey)
    }
}

// MARK: - Transient Poof Burst Model

public struct StickerPoofEffect: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let kind: StickerKind
    public let normalizedX: Double
    public let normalizedY: Double

    public init(id: UUID = UUID(), kind: StickerKind, normalizedX: Double, normalizedY: Double) {
        self.id = id
        self.kind = kind
        self.normalizedX = normalizedX
        self.normalizedY = normalizedY
    }
}

// MARK: - Observable MainActor Controller

@MainActor
public final class ReusableStickerSandboxController: ObservableObject, MiniGameLifecycle {
    public let context: MiniGameContext

    @Published public private(set) var state: ReusableStickerSandboxState
    @Published public var selectedCategory: StickerCategory = .animals
    @Published public var activePoofs: [StickerPoofEffect] = []
    @Published public var animatedStickerIDs: Set<UUID> = []
    @Published public var landingStickerIDs: Set<UUID> = []
    @Published public var shutterVeilOpacity: Double = 0.0
    @Published public var galleryPulseScale: CGFloat = 1.0
    @Published public var galleryPulseOpacity: Double = 1.0
    @Published public var isGalleryPresented: Bool = false

    private var transientTasks: [Task<Void, Never>] = []

    public init(context: MiniGameContext) {
        self.context = context
        let savedGallery = ReusableStickerSandboxState.loadGallery(from: context.storage)
        self.state = ReusableStickerSandboxState(gallery: savedGallery)
    }

    public func onEnter() {
        let savedGallery = ReusableStickerSandboxState.loadGallery(from: context.storage)
        state.gallery = savedGallery
    }

    public func onPause() {
        cancelTransientTasks()
        context.audio.stopAllForCurrentGame()
        shutterVeilOpacity = 0.0
        galleryPulseScale = 1.0
        galleryPulseOpacity = 1.0
        activePoofs.removeAll()
        animatedStickerIDs.removeAll()
        landingStickerIDs.removeAll()
    }

    public func onResume() {
        // Zero idle motion: remain completely still until the child interacts.
    }

    public func onReset() {
        cancelTransientTasks()
        context.audio.stopAllForCurrentGame()
        state.resetCanvas()
        shutterVeilOpacity = 0.0
        galleryPulseScale = 1.0
        galleryPulseOpacity = 1.0
        activePoofs.removeAll()
        animatedStickerIDs.removeAll()
        landingStickerIDs.removeAll()
        isGalleryPresented = false
    }

    public func onExit() {
        cancelTransientTasks()
        context.audio.stopAllForCurrentGame()
    }

    // MARK: - Child Interactions

    public func switchBackdrop(to backdrop: StickerBackdrop) {
        guard state.backdrop != backdrop else { return }
        state.switchBackdrop(to: backdrop)
        context.audio.playAcousticCue(.leafRustle)
        context.haptics.playSoftImpact(intensity: 0.5)
    }

    public func notifyPickup() {
        context.audio.playAcousticCue(.woodblockTap)
        context.haptics.playSoftImpact(intensity: 0.5)
    }

    public func placeStickerFromTray(
        _ kind: StickerKind,
        normalizedX: Double,
        normalizedY: Double,
        reduceMotion: Bool
    ) {
        let result = state.placeSticker(kind, normalizedX: normalizedX, normalizedY: normalizedY)
        if let evicted = result.evicted {
            triggerPoof(for: evicted, playCue: false)
        }
        triggerLanding(for: result.placed.id, reduceMotion: reduceMotion)
        context.audio.playAcousticCue(kind.acousticCue)
        context.haptics.playSoftImpact(intensity: 0.55)
    }

    public func stampSticker(_ kind: StickerKind, reduceMotion: Bool) {
        let result = state.stampSticker(nearCenter: kind)
        if let evicted = result.evicted {
            triggerPoof(for: evicted, playCue: false)
        }
        triggerLanding(for: result.placed.id, reduceMotion: reduceMotion)
        context.audio.playAcousticCue(kind.acousticCue)
        context.haptics.playSoftImpact(intensity: 0.55)
    }

    public func moveSticker(id: UUID, toNormalizedX x: Double, y: Double) {
        state.moveSticker(id: id, toNormalizedX: x, y: y, bringToFront: true)
    }

    public func bringToFront(id: UUID) {
        state.bringToFront(id: id)
    }

    public func tapPlacedSticker(_ sticker: PlacedSticker) {
        state.bringToFront(id: sticker.id)
        animatedStickerIDs.insert(sticker.id)
        context.audio.playAcousticCue(sticker.kind.acousticCue)
        context.haptics.playSoftImpact(intensity: 0.5)

        let duration = sticker.kind.tapAnimation.durationSeconds
        let id = sticker.id
        scheduleTask { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.animatedStickerIDs.remove(id)
        }
    }

    public func dismissSticker(id: UUID) {
        guard let removed = state.removeSticker(id: id) else { return }
        animatedStickerIDs.remove(id)
        landingStickerIDs.remove(id)
        triggerPoof(for: removed, playCue: true)
    }

    public func captureSnapshot(reduceMotion: Bool, now: Date = Date()) {
        guard state.captureSnapshot(at: now) != nil else { return }
        state.saveGallery(to: context.storage)
        context.audio.playAcousticCue(.woodblockTap)
        context.haptics.playSoftImpact(intensity: 0.6)

        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.125)) {
                shutterVeilOpacity = 0.40
                galleryPulseOpacity = 0.65
            }
            scheduleTask { [weak self] in
                try? await Task.sleep(nanoseconds: 125_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.125)) {
                    self?.shutterVeilOpacity = 0.0
                    self?.galleryPulseOpacity = 1.0
                }
            }
        } else {
            // Soft warm parchment shutter veil: 100ms in + 280ms out = 380ms total.
            withAnimation(.easeOut(duration: 0.10)) {
                shutterVeilOpacity = 0.55
            }
            withAnimation(.easeInOut(duration: 0.15)) {
                galleryPulseScale = 1.08
            }
            scheduleTask { [weak self] in
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.28)) {
                    self?.shutterVeilOpacity = 0.0
                }
            }
            scheduleTask { [weak self] in
                try? await Task.sleep(nanoseconds: 150_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.15)) {
                    self?.galleryPulseScale = 1.0
                }
            }
        }
    }

    public func loadSnapshot(_ snapshot: StickerSnapshot) {
        guard state.loadSnapshot(snapshot) else { return }
        isGalleryPresented = false
        context.audio.playAcousticCue(.leafRustle)
        context.haptics.playSoftImpact(intensity: 0.55)
    }

    public func deleteSnapshot(id: UUID) {
        state.deleteSnapshot(id: id)
        state.saveGallery(to: context.storage)
        context.audio.playAcousticCue(.leafRustle)
        context.haptics.playSoftImpact(intensity: 0.5)
    }

    // MARK: - Helpers

    private func triggerLanding(for id: UUID, reduceMotion: Bool) {
        landingStickerIDs.insert(id)
        let settleNs: UInt64 = reduceMotion ? 250_000_000 : 450_000_000
        scheduleTask { [weak self] in
            try? await Task.sleep(nanoseconds: settleNs)
            guard !Task.isCancelled else { return }
            self?.landingStickerIDs.remove(id)
        }
    }

    private func triggerPoof(for sticker: PlacedSticker, playCue: Bool) {
        let effect = StickerPoofEffect(
            kind: sticker.kind,
            normalizedX: sticker.normalizedX,
            normalizedY: sticker.normalizedY
        )
        activePoofs.append(effect)
        if playCue {
            context.audio.playAcousticCue(.leafRustle)
            context.haptics.playSoftImpact(intensity: 0.5)
        }
        let effectID = effect.id
        scheduleTask { [weak self] in
            try? await Task.sleep(nanoseconds: 420_000_000)
            guard !Task.isCancelled else { return }
            self?.activePoofs.removeAll { $0.id == effectID }
        }
    }

    private func scheduleTask(_ work: @escaping @MainActor () async -> Void) {
        let task = Task { @MainActor in
            await work()
        }
        transientTasks.append(task)
        if transientTasks.count > 48 {
            transientTasks.removeAll { $0.isCancelled }
        }
    }

    private func cancelTransientTasks() {
        for task in transientTasks {
            task.cancel()
        }
        transientTasks.removeAll()
    }
}
