//
//  FaseBerhasilView.swift
//  HiGrow
//
//  Created by Jon on 09/06/26.
//

import SwiftUI

struct FaseBerhasilView: View {
    @Environment(\.dismiss) private var dismiss
    
    let plantName: String
    let totalDays: Int
    let harvestDate: String
    
    var body: some View {
        ScrollView {
            VStack (spacing: 24) {
                // Kangkung Image
                Image(.kangkung)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                
                // Title & Subtitle
                VStack(spacing: 8) {
                    Text("Panen Berhasil!")
                        .font(.DisplayLarge)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                        .multilineTextAlignment(.center)
                    
                    Text("Tanamanmu sudah dipanen nikmati hasil kebunmu!")
                        .font(.BodyLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                        .multilineTextAlignment(.center)
                }
                
                // Ringkasan Panen
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ringkasan Panen")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    
                    VStack(spacing: 0) {
                        summaryRow(label: "Nama Tanaman", value: plantName)
                        
                        Divider()
                            .padding(.horizontal, 16)
                        
                        summaryRow(label: "Total Hari Tanam", value: "\(totalDays) Hari")
                        
                        Divider()
                            .padding(.horizontal, 16)
                        
                        summaryRow(label: "Tanggal Panen", value: harvestDate)
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(Color.SurfacePrimaryWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                }
                
                // Bottom Button
                NavigationLink(destination: AddFirstPlantView().navigationBarBackButtonHidden(true)) {
                    Text("Mulai Siklus Baru")
                        .primaryButton()
                }
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)
            Spacer()
            Text(value)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.SurfacePrimaryBlack)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
    }
}

#Preview {
    NavigationStack {
        FaseBerhasilView(
            plantName: "Si Kecil Hijau",
            totalDays: 24,
            harvestDate: "21 Mei 2026"
        )
    }
}
