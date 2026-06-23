import UserNotifications
import Foundation

class NotificationManager: NSObject {
    static let shared = NotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: - Permission

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if !granted {
                print("Notification access denied")
            }
            completion?(granted)
        }
    }

    // MARK: - Fase Benih Notification (1 hour after live activity)

    func scheduleFaseBenihReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Benih Selesai!"
        content.body = "Sprout sudah muncul. Saatnya pindahkan benih ke media tanam dan lanjut ke Fase Semai!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)

        let request = UNNotificationRequest(
            identifier: "fase_benih_reminder",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule benih reminder: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Daily Phase Reminder

    func scheduleDailyReminder(time: Date, phase: GrowPhase) {
        cancelNotifications(for: phase)

        let content = UNMutableNotificationContent()
        content.title = "HiGrow - \(phase.displayName)"
        content.body = dailyReminderBody(for: phase)
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let identifier = "daily_reminder_\(phase.rawValue)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule daily reminder: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Test Notification (10 seconds)

    func scheduleTestNotification(phase: GrowPhase) {
        let content = UNMutableNotificationContent()
        content.title = "HiGrow - Test \(phase.displayName)"
        content.body = "Notifikasi berhasil! Cek Apple Reminders untuk daftar tugas."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)

        let request = UNNotificationRequest(
            identifier: "test_reminder_\(phase.rawValue)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule test notification: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Cancel

    func cancelNotifications(for phase: GrowPhase) {
        let identifier = "daily_reminder_\(phase.rawValue)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Helpers

    private func dailyReminderBody(for phase: GrowPhase) -> String {
        switch phase {
        case .persiapanBenih:
            return "Cek progres benih kangkung hari ini dan siapkan untuk fase selanjutnya."
        case .faseSemai:
            return "Jaga kelembapan rockwool dan pastikan tanaman mendapat sinar matahari tidak langsung hari ini."
        case .faseTumbuh:
            return "Cek PPM nutrisi dan pastikan air nutrisi tetap stabil di 500 PPM."
        case .faseRimbun:
            return "Tingkatkan nutrisi ke 800 PPM dan ganti air nutrisi hari ini."
        case .fasePanen:
            return "Kangkung sudah mulai besar! Pastikan nutrisi tetap di 1.200 PPM."
        default:
            return "Jangan lupa cek tanaman HiGrow kamu hari ini!"
        }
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
        completionHandler()
    }
}
