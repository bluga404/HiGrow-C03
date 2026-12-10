import SwiftUI

struct ContentView: View {
    @AppStorage("hasStarted") private var hasStarted = false
    @State private var openFirstTask = false

    var body: some View {
        if hasStarted {
            MainView(openPreparationOnFirstRun: openFirstTask)
        } else {
            OnBoardingView {
                openFirstTask = true
                hasStarted = true
            }
        }
    }
}

#Preview {
    ContentView()
}
