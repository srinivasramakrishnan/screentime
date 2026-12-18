import CoreDesignSystem
import Foundation
import SwiftUI

/// Age-3 developmental domain tags shown ONLY inside the Parent Panel (PRD §6.1).
public enum DevelopmentalDomain: String, Hashable, Sendable, CaseIterable {
    case causeAndEffect
    case auditoryRecognition
    case matchingAndSorting
    case spatialAndFineMotor
    case earlyCounting
    case calmImagination

    public var displayTitle: String {
        switch self {
        case .causeAndEffect: return "Cause & Effect"
        case .auditoryRecognition: return "Auditory Recognition"
        case .matchingAndSorting: return "Matching & Sorting"
        case .spatialAndFineMotor: return "Spatial & Fine Motor"
        case .earlyCounting: return "Early Counting"
        case .calmImagination: return "Calm Imagination"
        }
    }
}

/// Immutable metadata rendered on the calm Home Grid and Parent Panel without instantiating the game.
public struct MiniGameDescriptor: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let accessibilityLabel: String
    public let parentDescription: String
    public let developmentalDomains: [DevelopmentalDomain]
    public let tileTint: CalmAccentToken
    public let tileArtworkName: String
    public let isEnabled: Bool

    public init(
        id: String,
        title: String,
        accessibilityLabel: String? = nil,
        parentDescription: String,
        developmentalDomains: [DevelopmentalDomain],
        tileTint: CalmAccentToken,
        tileArtworkName: String = "",
        isEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.accessibilityLabel = accessibilityLabel ?? title
        self.parentDescription = parentDescription
        self.developmentalDomains = developmentalDomains
        self.tileTint = tileTint
        self.tileArtworkName = tileArtworkName
        self.isEnabled = isEnabled
    }
}

/// Lifecycle hooks invoked by GameHostView for deterministic cleanup and pause/resume.
@MainActor
public protocol MiniGameLifecycle: AnyObject {
    func onEnter()
    func onPause()
    func onResume()
    func onReset()
    func onExit()
}

public extension MiniGameLifecycle {
    func onReset() {}
}

/// Active mini-game instance created lazily on tile tap and torn down on exit.
@MainActor
public struct MiniGameSession {
    public let rootView: AnyView
    public let lifecycle: (any MiniGameLifecycle)?

    public init(rootView: AnyView, lifecycle: (any MiniGameLifecycle)? = nil) {
        self.rootView = rootView
        self.lifecycle = lifecycle
    }
}

/// Capabilities injected by AppShell into every mini-game.
@MainActor
public struct MiniGameContext {
    public let audio: any CalmAudioService
    public let haptics: any CalmHapticService
    public let storage: MiniGameStorage
    public let requestExit: () -> Void

    public init(
        audio: any CalmAudioService,
        haptics: any CalmHapticService,
        storage: MiniGameStorage,
        requestExit: @escaping () -> Void
    ) {
        self.audio = audio
        self.haptics = haptics
        self.storage = storage
        self.requestExit = requestExit
    }
}

/// Single plug-and-play entry point every isolated mini-game Swift Package implements.
public protocol MiniGameModule: Sendable {
    var descriptor: MiniGameDescriptor { get }

    /// Lightweight wordless tile artwork rendered on the Home Grid without instantiating the game session.
    @MainActor
    func tileArtwork() -> AnyView

    /// Lazily creates the game's root SwiftUI view and lifecycle controller ONLY when the child taps the tile.
    @MainActor
    func makeSession(context: MiniGameContext) -> MiniGameSession
}
