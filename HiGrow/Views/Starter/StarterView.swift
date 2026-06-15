//
//  StarterView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 15/06/26.
//

import SwiftUI

struct StarterView: View {
    var body: some View {
        VStack (spacing: 24) {
            Spacer()
            
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
            
            VStack(spacing: 12) {
                Text("Mari Mulai Tanaman Pertamamu")
                    .font(.DisplayLarge)
                    .multilineTextAlignment(.center)
                
                Text("Belum ada sesi aktif. Mulai perjalanan kangkung hidroponik pertamamu!")
                    .font(.BodyMedium)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button {
                // TO DO: Add navigation to starter phase
            } label: {
                Text("+ Mulai Tanam")
            }
            .primaryButton()
            .padding()
        }
    }
}

#Preview {
    StarterView()
}
