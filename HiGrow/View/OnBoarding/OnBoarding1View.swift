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

                Spacer()

                Image("OnBoard1")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)

                Text("HiGrow")
                    .font(.DisplayLarge)
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .padding(16)

                Text("Temani perjalanan kangkungmu dari benih sampai panen")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                    .multilineTextAlignment(.center)

                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.NeutralDisabledBackground)
                        .frame(width: 8, height: 8)
                }
                .padding(16)

                Spacer()

                Button("Selanjutnya") {
                    // TODO: go to next onboarding
                }
                .primaryButton()
            }
            .padding(16)
        }
    }
}

#Preview {
    OnBoarding1View()
}
