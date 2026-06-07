//
//  ContentView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 06/06/26.
//

import SwiftUI

enum AppScreen {
    case onboarding
    case beforePlant
    case startPlant
    case mainPage
}

struct ContentView: View {
    @State private var currentScreen: AppScreen = .onboarding
    @State private var plantName = ""

    var body: some View {
        NavigationStack {
            switch currentScreen {
            case .onboarding:
                OnBoardingView()

            case .beforePlant:
                BeforePlantAddedView(onStartPlanting: {
                    currentScreen = .startPlant
                })

            case .startPlant:
                StartNewPlantView { name in
                    plantName = name
                    currentScreen = .mainPage
                }

            case .mainPage:
                MainPageView(plantName: plantName)
            }
        }
    }
}

#Preview {
    ContentView()
}
