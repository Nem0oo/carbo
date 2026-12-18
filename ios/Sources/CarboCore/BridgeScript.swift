import Foundation

/// Script injecté avant la page : il définit `window.CarboNative`, l'objet que la page attend
/// (mêmes méthodes que le pont Android). Les lectures sont synchrones, servies par une copie
/// des données passée au chargement ; les écritures et les alarmes partent vers Swift.
public enum BridgeScript {
    public static let handlerName = "carbo"

    public static func make(stored: [String: String], notificationsAllowed: Bool) -> String {
        let store = storeLiteral(stored) ?? "{}"
        return """
        (function () {
          var store = \(store);
          var perm = \(notificationsAllowed);
          function post(m) { try { window.webkit.messageHandlers.\(handlerName).postMessage(m); } catch (e) {} }
          window.CarboNative = {
            load: function (k) { return Object.prototype.hasOwnProperty.call(store, k) ? store[k] : null; },
            save: function (k, v) { store[k] = String(v); post({op: "save", key: String(k), value: String(v)}); },
            schedule: function (id, at, title, text) { post({op: "schedule", id: String(id), at: Number(at), title: String(title), text: String(text)}); return true; },
            cancel: function (id) { post({op: "cancel", id: String(id)}); },
            notificationsAllowed: function () { return perm; },
            exactAllowed: function () { return true; },
            openNotificationSettings: function () { post({op: "settings"}); },
            _setPerm: function (p) { perm = !!p; window.dispatchEvent(new Event("carbo-native")); }
          };
        })();
        """
    }

    /// Met à jour l'état des notifications côté page et la prévient (évènement `carbo-native`).
    public static func permissionUpdate(allowed: Bool) -> String {
        "window.CarboNative && window.CarboNative._setPerm(\(allowed));"
    }

    /// Objet JSON des données, sûr à insérer tel quel dans du JavaScript.
    static func storeLiteral(_ stored: [String: String]) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: stored, options: [.sortedKeys]),
              let json = String(data: data, encoding: .utf8) else { return nil }
        return json
            .replacingOccurrences(of: "</", with: "<\\/")
            .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
            .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
    }
}
