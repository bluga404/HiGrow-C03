import SwiftUI

struct ContentView: View {
    /// App setting: the intro was seen.
    @AppStorage("hasStarted") private var hasStarted = false

    var body: some View {
        if hasStarted {
            HomeView()
        } else {
            OnBoardingView {
                hasStarted = true
            }
        }
    }
}

#Preview {
    ContentView()
}
