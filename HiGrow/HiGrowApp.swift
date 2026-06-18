import SwiftUI

@main
struct HiGrowApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    if url.absoluteString == "higrow://timer/stop" {
                        NotificationCenter.default.post(name: .higrowTimerStop, object: nil)
                    }
                }
        }
    }
}
