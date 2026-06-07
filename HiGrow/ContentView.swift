//
//  ContentView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 06/06/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            StepComponent(steps: GrowPhase.persiapanBenih.steps)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
