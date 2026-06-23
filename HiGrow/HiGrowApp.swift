import SwiftUI

@main
struct HiGrowApp: App {
    init() {
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "appPreviouslyLaunched") {
            defaults.set(false, forKey: "hasStarted")
            defaults.set(false, forKey: "hasRequestedPermissions")
            defaults.set(true, forKey: "appPreviouslyLaunched")
            defaults.set(true, forKey: "needsReminderCleanup")
        }
        _ = NotificationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    if url.absoluteString == "higrow://timer/stop" {
                        TimerService.shared.stopTimer()

                        let defaults = UserDefaults.standard
                        defaults.set(0.0, forKey: "persiapanBenihTimerEndTime")

                        let currentStep = defaults.string(forKey: "persiapanBenihStep") ?? "rendamPhaseOne"
                        let fallback: String
                        switch currentStep {
                        case "tempatGelapTimer", "tempatGelapPhaseOne", "tempatGelapPhaseTwo":
                            fallback = "tempatGelapPhaseOne"
                        default:
                            fallback = "rendamPhaseOne"
                        }
                        defaults.set(fallback, forKey: "persiapanBenihStep")

                        NotificationCenter.default.post(name: .higrowTimerStop, object: nil)
                    }
                }
        }
    }
}
