import SwiftData
import SwiftUI

@main
struct HiGrowApp: App {
    init() {
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "appPreviouslyLaunched") {
            defaults.set(false, forKey: "hasStarted")
            defaults.set(true, forKey: "appPreviouslyLaunched")
        }
        _ = NotificationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: HiGrowSchema.models)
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
