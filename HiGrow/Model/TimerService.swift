import Foundation
internal import Combine
import UserNotifications

extension Notification.Name {
    static let timerDidComplete = Notification.Name("timerDidComplete")
}

final class TimerService: ObservableObject {
    static let shared = TimerService()

    @Published var currentManager: TimerManager?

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
                Self.scheduleCompletionNotification()
                NotificationCenter.default.post(name: .timerDidComplete, object: nil)
            }
        )
        self.currentManager = manager
        manager.start()
    }

    func pauseTimer() {
        currentManager?.pause()
    }

    func stopTimer() {
        currentManager?.reset()
        currentManager = nil
    }

    private static func scheduleCompletionNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Timer Selesai!"
        content.body = "Waktu timer sudah habis. Silakan lanjut ke langkah berikutnya."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "timer_complete_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule timer completion notification: \(error.localizedDescription)")
            }
        }
    }
}
