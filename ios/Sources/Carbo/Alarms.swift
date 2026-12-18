import Foundation
import UIKit
import UserNotifications

/// Alarmes de fin de carbonatation : notifications locales, gardées par iOS même après un redémarrage.
final class Alarms: NSObject, UNUserNotificationCenterDelegate {
    static let shared = Alarms()
    private let center = UNUserNotificationCenter.current()

    func install() {
        center.delegate = self
    }

    func requestPermission(_ done: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { done(granted) }
        }
    }

    func isAllowed(_ done: @escaping (Bool) -> Void) {
        center.getNotificationSettings { s in
            let ok = s.authorizationStatus == .authorized || s.authorizationStatus == .provisional
                || s.authorizationStatus == .ephemeral
            DispatchQueue.main.async { done(ok) }
        }
    }

    func schedule(id: String, at: Date, title: String, text: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = text
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: AlarmDelay.seconds(until: at), repeats: false)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.removeDeliveredNotifications(withIdentifiers: [id])
    }

    func openSettings() {
        let url = URL(string: UIApplication.openNotificationSettingsURLString)
            ?? URL(string: UIApplication.openSettingsURLString)!
        UIApplication.shared.open(url)
    }

    /// Application au premier plan : la notification s'affiche et sonne quand même.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
