import UserNotifications
import Foundation

class NotificationManager: NSObject {
    static let shared = NotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // Remove reminders scheduled by older versions after the dark-rest timer.
    func cancelLegacyFaseBenihReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["fase_benih_reminder"])
    }

    // MARK: - Cancel

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if SproutAlert.opensSproutCheck(response.notification.request.content.userInfo) {
            DispatchQueue.main.async {
                AppRouter.shared.showSproutCheck = true
            }
        }
        if ProblemAlert.opensProblemPicker(response.notification.request.content.userInfo) {
            DispatchQueue.main.async {
                AppRouter.shared.showProblemPicker = true
            }
        }
        completionHandler()
    }
}
