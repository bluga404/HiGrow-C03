import Foundation
import UserNotifications

/// Anything that can replace the booked alerts. `GrowStore` talks to this, so tests can fake it.
protocol AlertScheduling: AnyObject {
    func replaceAll(with bookings: [AlertBooking])
}

/// App setting: the hour of the daily alert.
enum AlertSettings {
    static let hourKey = "alertHour"

    static func hour(defaults: UserDefaults = .standard) -> Int {
        guard defaults.object(forKey: hourKey) != nil else { return AlertPlanner.defaultHour }
        return min(max(defaults.integer(forKey: hourKey), 0), 23)
    }

    static func setHour(_ hour: Int, defaults: UserDefaults = .standard) {
        defaults.set(min(max(hour, 0), 23), forKey: hourKey)
    }
}

/// The thin part: sends the booking list from `AlertPlanner` to `UNUserNotificationCenter`.
/// It does not ask for permission (item 4.2). Without permission, iOS simply shows nothing.
final class AlertScheduler: AlertScheduling {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    /// Removes the alerts this app booked before (and the old fixed-text ones), then books `bookings`.
    func replaceAll(with bookings: [AlertBooking]) {
        center.getPendingNotificationRequests { [center] pending in
            let old = pending.map(\.identifier).filter { $0.hasPrefix(AlertPlanner.idPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: old + Self.legacyIdentifiers)

            for booking in bookings {
                let content = UNMutableNotificationContent()
                content.title = booking.title
                content.body = booking.body
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(dateMatching: booking.trigger, repeats: false)
                let request = UNNotificationRequest(identifier: booking.id, content: content, trigger: trigger)
                center.add(request) { error in
                    if let error {
                        print("Failed to book alert \(booking.id): \(error.localizedDescription)")
                    }
                }
            }
        }
    }

    /// Ids of the old repeating fixed-text reminders from earlier versions.
    private static var legacyIdentifiers: [String] {
        GrowPhase.allCases.map { "daily_reminder_\($0.rawValue)" } + ["fase_benih_reminder"]
    }
}
