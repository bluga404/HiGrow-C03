import SwiftUI

enum AppPhase {
    case splash
    case onboarding
    case home
}

enum DetailScreen: Hashable {
    case fasePersiapanAlat
    case fasePersiapanBenih1
    case fasePersiapanBenih2
    case fasePersiapanBenih3
    case fasePersiapanBenih4
    case faseSemai
    case faseTumbuh
    case faseRimbun
    case fasePanen
}

struct ContentView: View {
    @AppStorage("hasStarted") private var hasStarted = false
    @State private var phase: AppPhase = .splash
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        if hasStarted {
            MainView()
        } else {
            switch phase {
            case .splash:
                SplashScreen()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation { phase = .onboarding }
                        }
                    }
            case .onboarding:
                StarterView(onComplete: {
                    hasStarted = true
                    withAnimation { phase = .home }
                })
            case .home:
                MainView()
            }
        }
    }
}

#Preview {
    ContentView()
}
