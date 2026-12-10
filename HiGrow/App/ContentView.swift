import SwiftUI

struct ContentView: View {
    /// App setting: the intro was seen.
    @AppStorage("hasStarted") private var hasStarted = false
    /// After the intro, "Mulai Tanam" opens the shopping list.
    @State private var openShopping = false

    var body: some View {
        if hasStarted {
            HomeView(openShoppingOnAppear: openShopping)
        } else {
            OnBoardingView {
                openShopping = true
                hasStarted = true
            }
        }
    }
}

#Preview {
    ContentView()
}
