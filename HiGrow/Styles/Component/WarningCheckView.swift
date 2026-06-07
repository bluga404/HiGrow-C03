//
//  WarningCheckView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct WarningCheckView: View {
    var isCheckCompleted: Bool
    
    var body: some View {
        HStack (spacing: 12){
            Image(systemName: isCheckCompleted ? "checkmark.circle" : "exclamationmark.triangle")
                .foregroundStyle(isCheckCompleted ? Color.BrandPrimaryGreen : Color.WarningPrimaryYellow)
                .font(.InfoIcon)
            
            if isCheckCompleted {
                Text("Semua persiapan telah selesai. Kamu siap melanjutkan ke fase semai.")
                    .foregroundStyle(Color.NeutralPrimaryBlack)
                    .font(.CaptionLarge)
            }
            else {
                Text("**Peringatan:** Checklist belum lengkap. Tanaman berisiko gagal tumbuh.")
                .foregroundStyle(Color.NeutralPrimaryBlack)
                .font(.CaptionLarge)
                
            }
        }
        .padding(16)
        .background(isCheckCompleted ? Color.BrandSecondaryGreen : Color.WarningSurfaceYellow)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isCheckCompleted ? Color.BrandPrimaryGreen : Color.WarningPrimaryYellow, lineWidth: 1.5)
        )
        .frame(width: 370)
        
    }
}

#Preview {
    WarningCheckView(isCheckCompleted: true)
}

#Preview {
    WarningCheckView(isCheckCompleted: false)
}
