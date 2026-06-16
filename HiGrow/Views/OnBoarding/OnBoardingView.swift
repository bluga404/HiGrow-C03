//
//  OnBoardingView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct OnBoardingView: View {
    @Binding var phase: AppPhase
    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: 0){

            Spacer()

            ZStack {
                // Page 1
                if currentPage == 0 {
                    VStack{
                        Image(.onboard1)
                        
                        Text("HiGrow")
                            .foregroundStyle(Color.BrandPrimaryGreen)
                            .font(.DisplayLarge)
                        
                        Text("Temani perjalanan kangkungmu dari benih sampai panen")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.NeutralDisabledText)
                            .font(.BodyLarge)
                    }
                }
                
                //page 2
                if currentPage == 1 {
                    VStack{
                        Image(.onboard2)
                        
                        Text("Dipandu Per Fase")
                            .foregroundStyle(Color.BrandPrimaryGreen)
                            .font(.DisplayLarge)
                        
                        Text("Checklist dan reminder membantu kamu merawat kangkung lebih teratur")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.NeutralDisabledText)
                            .font(.BodyLarge)
                    }
                }
            }
            .animation(.easeInOut(duration: 0.4), value: currentPage)

            HStack(spacing: 8) {
                Circle()
                    .fill(currentPage == 0 ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                    .frame(width: 8, height: 8)
                Circle()
                    .fill(currentPage == 1 ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                    .frame(width: 8, height: 8)
            }
            .padding(16)

            Spacer()

            Button(currentPage == 0 ? "Selanjutnya" : "Mulai Sekarang") {
                if currentPage == 0 {
                    withAnimation {
                        currentPage = 1
                    }
                } else {
                    phase = .home
                }
            }
            .primaryButton()
        }
        .padding(16)
    }
}

#Preview {
    OnBoardingView(phase: .constant(.onboarding))
}
