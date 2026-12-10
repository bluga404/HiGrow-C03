import Foundation
import Observation
import UserNotifications

/// Where the notification permission stands, in app terms.
enum AlertPermission: Equatable {
    /// The user was never asked.
    case undecided
    case allowed
    case denied

    init(status: UNAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .undecided
        case .denied: self = .denied
        case .authorized, .provisional, .ephemeral: self = .allowed
        @unknown default: self = .denied
        }
    }
}

/// The thin line to iOS. Faked in tests.
protocol NotificationAuthorizing {
    func currentPermission() async -> AlertPermission
    func requestPermission() async
}

struct SystemNotificationAuthorizing: NotificationAuthorizing {
    func currentPermission() async -> AlertPermission {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return AlertPermission(status: settings.authorizationStatus)
    }

    func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }
}

/// The only place that asks for notification permission (item 4.2).
/// It asks once, at the start of the grow. A "no" leaves the app working; `state` becomes `.denied`.
@Observable
final class NotificationPermission {
    private(set) var state: AlertPermission = .undecided
    private let authorizing: NotificationAuthorizing

    init(authorizing: NotificationAuthorizing = SystemNotificationAuthorizing()) {
        self.authorizing = authorizing
    }

    /// Reads the current answer from iOS, for example when the app comes back from Settings.
    func refresh() async {
        state = await authorizing.currentPermission()
    }

    /// Shows the iOS prompt only when the user was never asked.
    func requestIfNeeded() async {
        await refresh()
        guard state == .undecided else { return }
        await authorizing.requestPermission()
        await refresh()
    }
}
