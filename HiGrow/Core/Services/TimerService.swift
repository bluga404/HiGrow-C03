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
    private var completionMessage = "Waktu timer sudah habis. Silakan lanjut ke langkah berikutnya."

    private init() {}

    func startTimer(title: String, duration: TimeInterval, shouldEnableLiveActivity: Bool = true, completionMessage: String, onComplete: (() -> Void)? = nil) {
        currentManager?.reset()
        if !shouldEnableLiveActivity { TimerManager.endExistingLiveActivities() }
        self.completionMessage = completionMessage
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
        Self.scheduleCompletionNotification(after: duration, message: completionMessage)
    }

    func pauseTimer() {
        currentManager?.pause()
        Self.cancelCompletionNotification()
    }

    func resumeTimer() {
        guard let manager = currentManager, !manager.timer.isRunning else { return }
        manager.start()
        Self.scheduleCompletionNotification(after: manager.timer.remainingTime, message: completionMessage)
    }

    func stopTimer() {
        currentManager?.reset()
        currentManager = nil
        TimerManager.endExistingLiveActivities()
        Self.cancelCompletionNotification()
    }

    static func scheduleCompletionNotification(after delay: TimeInterval, message: String) {
        let content = UNMutableNotificationContent()
        content.title = "Timer Selesai!"
        content.body = message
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
