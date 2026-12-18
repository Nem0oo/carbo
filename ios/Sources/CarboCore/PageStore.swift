import Foundation

/// Stockage clé-valeur persistant (UserDefaults dans l'app).
public protocol KeyValueBacking: AnyObject {
    func dictionary(forKey key: String) -> [String: Any]?
    func set(_ value: Any?, forKey key: String)
}

extension UserDefaults: KeyValueBacking {}

/// Données de la page (formulaire, équipements, carbonatations), chaînes JSON rangées par clé.
public final class PageStore {
    private let backing: KeyValueBacking
    private let slot = "page"

    public init(backing: KeyValueBacking) {
        self.backing = backing
    }

    public func all() -> [String: String] {
        (backing.dictionary(forKey: slot) as? [String: String]) ?? [:]
    }

    public func save(key: String, value: String) {
        var d = all()
        d[key] = value
        backing.set(d, forKey: slot)
    }
}
