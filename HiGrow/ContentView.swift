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
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
    }
}

#Preview {
    ContentView()
}
