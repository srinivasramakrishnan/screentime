import Foundation
import MiniGameKit

/// Persists parent curation (tile visibility, custom order) and Master Audio Mode locally in `UserDefaults`.
@MainActor
@Observable
public final class AppSettingsStore {
    public enum Keys {
        public static let gameOrder = "shell.games.order"
        public static let hiddenGames = "shell.games.hidden"
        public static let masterAudioMode = "shell.audio.masterMode"
        public static let headphonePlaybackOverride = "shell.audio.headphonePlaybackOverride"
    }

    private let defaults: UserDefaults

    public private(set) var orderedGameIDs: [String]
    public private(set) var hiddenGameIDs: Set<String>
    public private(set) var masterAudioMode: MasterAudioMode
    public private(set) var headphonePlaybackOverride: Bool

    public init(userDefaults: UserDefaults = .standard) {
        self.defaults = userDefaults
        self.orderedGameIDs = userDefaults.stringArray(forKey: Keys.gameOrder) ?? []
        self.hiddenGameIDs = Set(userDefaults.stringArray(forKey: Keys.hiddenGames) ?? [])

        if let rawMode = userDefaults.string(forKey: Keys.masterAudioMode),
           let parsedMode = MasterAudioMode(rawValue: rawMode) {
            self.masterAudioMode = parsedMode
        } else {
            self.masterAudioMode = .normalSoft
        }

        self.headphonePlaybackOverride = userDefaults.bool(forKey: Keys.headphonePlaybackOverride)
    }

    /// Returns all enabled modules sorted by parent custom order, with any newly added modules appended at the end.
    public func orderedModules(from registeredModules: [any MiniGameModule]) -> [any MiniGameModule] {
        let enabled = registeredModules.filter { $0.descriptor.isEnabled }
        let byID = Dictionary(uniqueKeysWithValues: enabled.map { ($0.descriptor.id, $0) })

        var result: [any MiniGameModule] = []
        var seen: Set<String> = []

        for id in orderedGameIDs {
            if let module = byID[id], !seen.contains(id) {
                result.append(module)
                seen.insert(id)
            }
        }

        for module in enabled where !seen.contains(module.descriptor.id) {
            result.append(module)
            seen.insert(module.descriptor.id)
        }

        return result
    }

    /// Returns modules visible to the child on the Home Grid. Guarantees at least 1 module if any are registered.
    public func visibleModules(from registeredModules: [any MiniGameModule]) -> [any MiniGameModule] {
        let ordered = orderedModules(from: registeredModules)
        let visible = ordered.filter { !hiddenGameIDs.contains($0.descriptor.id) }
        if visible.isEmpty, let first = ordered.first {
            return [first]
        }
        return visible
    }

    public func isGameVisible(_ gameID: String) -> Bool {
        !hiddenGameIDs.contains(gameID)
    }

    public func canHideGame(_ gameID: String, among registeredModules: [any MiniGameModule]) -> Bool {
        guard isGameVisible(gameID) else { return true }
        let visibleCount = visibleModules(from: registeredModules).count
        return visibleCount > 1
    }

    /// Toggles visibility while enforcing PRD AC-4.4: at least 1 tile must remain visible.
    @discardableResult
    public func setGameVisibility(
        _ gameID: String,
        isVisible: Bool,
        among registeredModules: [any MiniGameModule]
    ) -> Bool {
        if isVisible {
            hiddenGameIDs.remove(gameID)
        } else {
            guard canHideGame(gameID, among: registeredModules) else {
                return false
            }
            hiddenGameIDs.insert(gameID)
        }
        defaults.set(Array(hiddenGameIDs).sorted(), forKey: Keys.hiddenGames)
        return true
    }

    /// Reorders tiles while preserving any newly registered modules.
    public func moveGame(
        id: String,
        direction: Int,
        among registeredModules: [any MiniGameModule]
    ) {
        var ids = orderedModules(from: registeredModules).map { $0.descriptor.id }
        guard let currentIndex = ids.firstIndex(of: id) else { return }
        let targetIndex = currentIndex + direction
        guard ids.indices.contains(targetIndex) else { return }

        ids.swapAt(currentIndex, targetIndex)
        orderedGameIDs = ids
        defaults.set(ids, forKey: Keys.gameOrder)
    }

    public func setMasterAudioMode(_ mode: MasterAudioMode) {
        masterAudioMode = mode
        defaults.set(mode.rawValue, forKey: Keys.masterAudioMode)
    }

    public func setHeadphonePlaybackOverride(_ enabled: Bool) {
        headphonePlaybackOverride = enabled
        defaults.set(enabled, forKey: Keys.headphonePlaybackOverride)
    }
}
