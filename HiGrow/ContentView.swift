import SwiftUI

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
    @State private var showSplash = true
    @State private var showOnboarding = false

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
                hasStarted = true
                showOnboarding = false
            })
        }
    }
}

#Preview {
    ContentView()
}
