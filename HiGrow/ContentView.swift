import SwiftUI

struct ContentView: View {
    @AppStorage("hasStarted") private var hasStarted = false
    @AppStorage("hasRequestedPermissions") private var hasRequestedPermissions = false
    @State private var showSplash = true
    @State private var showOnboarding = false
    @State private var showStarter = false

    var body: some View {
        ZStack {
            MainView()
                .opacity(showSplash ? 0 : 1)

            if showSplash {
                SplashScreen()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showSplash = false
                                if !hasStarted {
                                    showOnboarding = true
                                }
                            }
                        }
                    }
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnBoardingView(onFinish: {
                showOnboarding = false
                showStarter = true
            })
        }
        .fullScreenCover(isPresented: $showStarter) {
            StarterView(onComplete: {
                showStarter = false
                hasStarted = true
                if !hasRequestedPermissions {
                    hasRequestedPermissions = true
                    NotificationManager.shared.requestAuthorization()
                    CalendarManager.shared.requestAccess()
                }
            })
        }
    }
}

#Preview {
    ContentView()
}
