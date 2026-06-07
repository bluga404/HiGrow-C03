//
//  OnBoarding1View.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct OnBoarding1View: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Lewati") {
                        // TODO: navigate to main
                    }
                    .font(.BodyMedium)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                Spacer()

                Image("OnBoard1")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .padding(.bottom, 40)

                Text("HiGrow")
                    .font(.DisplayLarge)
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .padding(.bottom, 12)

                Text("Temani perjalanan kangkungmu dari benih sampai panen")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 24)

                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.NeutralDisabledBackground)
                        .frame(width: 8, height: 8)
                }
                .padding(.bottom, 24)

                Spacer()

                Button("Selanjutnya") {
                    // TODO: go to next onboarding
                }
                .primaryButton()
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Onboarding 1")
                        .font(.BodyMedium)
                        .foregroundStyle(Color.NeutralPrimaryBlack)
                }
            }
        }
    }
}

#Preview {
    OnBoarding1View()
}
