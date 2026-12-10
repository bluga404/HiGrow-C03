import Foundation
import Observation
import UserNotifications

/// The "Cek kecambahmu" alert (B2): booked 24 hours after the dark rest starts,
/// and again 24 hours after each "Belum". Tapping it opens the sprout check.
enum SproutAlert {
    static let identifier = "higrow.sproutcheck"
    static let title = "HiGrow"
    static let body = "Cek kecambahmu"
    static let routeKey = "route"
    static let routeValue = "sproutCheck"
    /// Hours between asks.
    static let intervalHours = 24
    /// After this many "Belum" answers the fix path opens.
    static let maxNotYet = 3

    /// True when a tapped notification's `userInfo` says "open the sprout check".
    static func opensSproutCheck(_ userInfo: [AnyHashable: Any]) -> Bool {
        userInfo[routeKey] as? String == routeValue
    }
}

/// Books and cancels the sprout alert. `GrowStore` talks to this, so tests can fake it.
protocol SproutAlertScheduling: AnyObject {
    func book(at fireDate: Date)
    func cancel()
}

/// The thin part: one one-shot alert with a fixed id, so a new booking replaces the old one.
final class SproutAlertScheduler: SproutAlertScheduling {
    private let center: UNUserNotificationCenter
    private let calendar: Calendar

    init(center: UNUserNotificationCenter = .current(), calendar: Calendar = .current) {
        self.center = center
        self.calendar = calendar
    }

    func book(at fireDate: Date) {
        let content = UNMutableNotificationContent()
        content.title = SproutAlert.title
        content.body = SproutAlert.body
        content.sound = .default
        content.userInfo = [SproutAlert.routeKey: SproutAlert.routeValue]

        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        let request = UNNotificationRequest(identifier: SproutAlert.identifier, content: content, trigger: trigger)
        center.add(request) { error in
            if let error {
                print("Failed to book sprout alert: \(error.localizedDescription)")
            }
        }
    }

    func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: [SproutAlert.identifier])
    }
}

/// Carries "open this screen" from a tapped notification to the views.
@Observable
final class AppRouter {
    static let shared = AppRouter()
    var showSproutCheck = false
    /// Set this to true to open the PPM helper. The fix cards (item 6.3) use it.
    var showPPMHelper = false
    /// Set when the "check again" alert is tapped. Opens the "Ada masalah?" picker.
    var showProblemPicker = false
    private init() {}
}
