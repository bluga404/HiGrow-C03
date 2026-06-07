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

                VStack(spacing: 16) {
                    ProgressBarView(
                        CurrProgress: $step,
                        labels: ["Persiapan", "Semai", "Bibit", "Tumbuh", "Rimbun", "Panen"]
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 12) {
                            checklistRow(title: "Media tanam")
                            checklistRow(title: "Wadah air")
                            checklistRow(title: "Bibit kangkung")
                        }
                        .padding(16)
                        .background(Color.SurfacePrimaryWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: "bell.fill")
                                    .foregroundStyle(Color.WarningPrimaryYellow)
                                    .font(.system(size: 20))
                                Text("Peringatan")
                                    .font(.CaptionLarge.bold())
                                    .foregroundStyle(Color.NeutralPrimaryBlack)
                            }
                            Text("Cek kondisi air")
                                .font(.CaptionLarge)
                                .foregroundStyle(Color.NeutralPrimaryBlack)
                        }
                        .padding(16)
                        .background(Color.WarningSurfaceYellow)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)

                Spacer()

                Text("Dipandu Per Fase")
                    .font(.DisplayLarge)
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .padding(.bottom, 12)

                Text("Checklist dan reminder membantu kamu merawat kangkung lebih teratur")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 24)

                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.NeutralDisabledBackground)
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: 8, height: 8)
                }
                .padding(.bottom, 24)

                Spacer()

                Button("Mulai Sekarang") {
                    // TODO: navigate to main
                }
                .primaryButton()
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Onboarding 2")
                        .font(.BodyMedium)
                        .foregroundStyle(Color.NeutralPrimaryBlack)
                }
            }
        }
    }

    private func checklistRow(title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .foregroundStyle(Color.BrandPrimaryGreen)
                .font(.system(size: 20))
            Text(title)
                .font(.CaptionLarge)
                .foregroundStyle(Color.NeutralPrimaryBlack)
            Spacer()
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.BrandAccentGreen)
                .frame(width: 60, height: 8)
        }
    }
}

#Preview {
    OnBoarding2View()
}
