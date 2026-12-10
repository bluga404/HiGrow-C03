import Foundation
import UserNotifications

/// The "check again tomorrow" alert on a fix card (D4). Tapping it opens the "Ada masalah?" picker.
enum ProblemAlert {
    static let identifier = "higrow.problem.recheck"
    static let routeValue = "problemPicker"

    static func opensProblemPicker(_ userInfo: [AnyHashable: Any]) -> Bool {
        userInfo[SproutAlert.routeKey] as? String == routeValue
    }

    static func body(for sign: ProblemSign) -> String {
        String(localized: "Cek lagi: \(sign.title). Apakah sudah membaik?")
    }
}

/// Books and cancels the recheck alert. `GrowStore` talks to this, so tests can fake it.
protocol ProblemAlertScheduling: AnyObject {
    func book(at fireDate: Date, sign: ProblemSign)
    func cancel()
}

/// The thin part: one one-shot alert with a fixed id, so a new booking replaces the old one.
final class ProblemAlertScheduler: ProblemAlertScheduling {
    private let center: UNUserNotificationCenter
    private let calendar: Calendar

    init(center: UNUserNotificationCenter = .current(), calendar: Calendar = .current) {
        self.center = center
        self.calendar = calendar
    }

    func book(at fireDate: Date, sign: ProblemSign) {
        let content = UNMutableNotificationContent()
        content.title = "HiGrow"
        content.body = ProblemAlert.body(for: sign)
        content.sound = .default
        content.userInfo = [SproutAlert.routeKey: ProblemAlert.routeValue]

        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        center.add(UNNotificationRequest(identifier: ProblemAlert.identifier, content: content, trigger: trigger)) { error in
            if let error {
                print("Failed to book problem alert: \(error.localizedDescription)")
            }
        }
    }

    func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: [ProblemAlert.identifier])
    }
}
