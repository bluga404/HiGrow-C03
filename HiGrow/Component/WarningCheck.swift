//
//  WarningCheck.swift
//  HiGrow
//
//  Created by Jon on 06/06/26.
//

import SwiftUI

struct WarningCheck: View {
    var isCheckCompleted: Bool
    
    var body: some View {
        HStack (spacing: 12){
            Image(systemName: isCheckCompleted ? "checkmark.circle" : "exclamationmark.triangle")
                .foregroundStyle(isCheckCompleted ? Color.BrandPrimaryGreen : Color.WarningPrimaryYellow)
                .font(.BodyLarge)
            
            if isCheckCompleted {
                Text("Semua persiapan telah selesai. Kamu siap melanjutkan ke fase semai.")
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .font(.CaptionLarge)
            }
            else {
                Text("**Peringatan:** Checklist belum lengkap. Tanaman berisiko gagal tumbuh.")
                .foregroundStyle(Color.WarningPrimaryYellow)
                .font(.CaptionLarge)
                
            }
        }
        .padding(16)
        .background(isCheckCompleted ? Color.BrandSecondaryGreen : Color.WarningSurfaceYellow)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isCheckCompleted ? Color.BrandPrimaryGreen : Color.WarningPrimaryYellow, lineWidth: 1.5)
        )
        
    }
}

#Preview {
    WarningCheck(isCheckCompleted: true)
}

#Preview {
    WarningCheck(isCheckCompleted: false)
}
