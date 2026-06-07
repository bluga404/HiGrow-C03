//
//  OnBoarding2View.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct OnBoarding2View: View {
    @State private var step = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                Image(.onBoard2)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                
                Text("Dipandu Per Fase")
                    .font(.DisplayLarge)
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .padding(16)

                Text("Checklist dan reminder membantu kamu merawat kangkung lebih teratur")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                    .multilineTextAlignment(.center)
            
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.NeutralDisabledBackground)
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: 8, height: 8)
                }
                .padding(16)
                
                Spacer()
                
                Button("Mulai Sekarang") {
                    // TODO: navigate to main
                }
                .primaryButton()
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
}

#Preview {
    OnBoarding2View()
}
