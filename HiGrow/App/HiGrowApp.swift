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
                        NotificationCenter.default.post(name: .higrowTimerStop, object: nil)
                    }
                }
        }
    }
}
