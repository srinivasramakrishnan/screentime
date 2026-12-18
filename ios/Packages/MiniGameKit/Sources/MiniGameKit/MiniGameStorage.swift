import Foundation

/// Sandboxed key-value store strictly prefixed with `game.<gameID>.`.
/// Corrupt or schema-mismatched data safely falls back to defaults without throwing or crashing.
public final class MiniGameStorage: @unchecked Sendable {
    public let gameID: String
    public let keyPrefix: String

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(gameID: String, userDefaults: UserDefaults = .standard) {
        self.gameID = gameID
        self.keyPrefix = "game.\(gameID)."
        self.defaults = userDefaults
    }

    public func namespacedKey(_ key: String) -> String {
        "\(keyPrefix)\(key)"
    }

    public func set<T: Encodable>(_ value: T, forKey key: String) {
        let fullKey = namespacedKey(key)
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: fullKey)
    }

    public func value<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        let fullKey = namespacedKey(key)
        guard let data = defaults.data(forKey: fullKey) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    public func value<T: Decodable>(_ type: T.Type, forKey key: String, default defaultValue: T) -> T {
        value(type, forKey: key) ?? defaultValue
    }

    public func removeValue(forKey key: String) {
        defaults.removeObject(forKey: namespacedKey(key))
    }

    /// Removes all keys belonging strictly to this mini-game's namespace.
    public func removeAll() {
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(keyPrefix) {
            defaults.removeObject(forKey: key)
        }
    }
}
