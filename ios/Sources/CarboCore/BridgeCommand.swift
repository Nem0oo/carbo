import Foundation

/// Message envoyé par la page via `window.webkit.messageHandlers.carbo.postMessage(...)`.
public enum BridgeCommand: Equatable {
    case schedule(id: String, at: Date, title: String, text: String)
    case cancel(id: String)
    case save(key: String, value: String)
    case openSettings

    /// Décode le corps du message ; `nil` si l'opération est inconnue ou incomplète.
    public init?(body: Any) {
        guard let d = body as? [String: Any], let op = d["op"] as? String else { return nil }
        switch op {
        case "schedule":
            guard let id = d["id"] as? String, !id.isEmpty,
                  let ms = (d["at"] as? NSNumber)?.doubleValue,
                  let title = d["title"] as? String,
                  let text = d["text"] as? String else { return nil }
            self = .schedule(id: id, at: Date(timeIntervalSince1970: ms / 1000), title: title, text: text)
        case "cancel":
            guard let id = d["id"] as? String, !id.isEmpty else { return nil }
            self = .cancel(id: id)
        case "save":
            guard let key = d["key"] as? String, let value = d["value"] as? String else { return nil }
            self = .save(key: key, value: value)
        case "settings":
            self = .openSettings
        default:
            return nil
        }
    }
}

/// Délai avant une alarme : une alarme déjà passée sonne au plus vite.
public enum AlarmDelay {
    public static func seconds(until at: Date, now: Date = Date()) -> TimeInterval {
        max(1, at.timeIntervalSince(now))
    }
}
