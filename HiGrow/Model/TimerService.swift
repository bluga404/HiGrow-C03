import Foundation
internal import Combine
import UserNotifications

extension Notification.Name {
    static let timerDidComplete = Notification.Name("timerDidComplete")
}

final class TimerService: ObservableObject {
    static let shared = TimerService()

    @Published var currentManager: TimerManager?

    private static let completionNotificationId = "timer_completion_notification"

    private init() {}

    func startTimer(title: String, duration: TimeInterval, shouldEnableLiveActivity: Bool = true, onComplete: (() -> Void)? = nil) {
        currentManager?.reset()
        let manager = TimerManager(
            title: title,
            duration: duration,
            shouldEnableLiveActivity: shouldEnableLiveActivity,
            onComplete: { [weak self] in
                onComplete?()
                self?.currentManager = nil
                NotificationCenter.default.post(name: .timerDidComplete, object: nil)
            }
        )
        self.currentManager = manager
        manager.start()
        Self.scheduleCompletionNotification(after: duration)
    }

    func pauseTimer() {
        let remaining = currentManager?.timer.remainingTime
        currentManager?.pause()
        if let remaining = remaining, remaining > 0 {
            Self.scheduleCompletionNotification(after: remaining)
        }
    }

    func stopTimer() {
        currentManager?.reset()
        currentManager = nil
        Self.cancelCompletionNotification()
    }

    static func scheduleCompletionNotification(after delay: TimeInterval = 1) {
        let content = UNMutableNotificationContent()
        content.title = "Timer Selesai!"
        content.body = "Waktu timer sudah habis. Silakan lanjut ke langkah berikutnya."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: completionNotificationId,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, delay), repeats: false)
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule timer completion notification: \(error.localizedDescription)")
            }
        }
    }

    static func cancelCompletionNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [completionNotificationId])
    }
}
