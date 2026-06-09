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
    @State private var phase: AppPhase = .splash

    var body: some View {
        Group {
            switch phase {
            case .splash:
                SplashScreenView()
                    .task {
                        try? await Task.sleep(for: .seconds(2))
                        phase = .onboarding
                    }
            case .onboarding:
                OnBoardingView(phase: $phase)
            case .home:
                NavigationStack {
                    AddFirstPlantView()
                }
            }
        }
        .animation(.easeInOut, value: phase)
    }
}

#Preview {
    ContentView()
}
