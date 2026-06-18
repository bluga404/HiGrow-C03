import SwiftUI

@main
struct HiGrowApp: App {
    init() {
        _ = NotificationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    if url.absoluteString == "higrow://timer/stop" {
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
