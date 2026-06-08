//
//  StatCardView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct StatCardView: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                    .font(.system(size: 24))
                    .frame(width: 44, height: 44)
                    .background(Color.BrandSecondaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack (alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.CaptionSmall)
                        .foregroundStyle(Color.NeutralDisabledText)
                    
                    Text(value)
                        .font(.BodyMediumSemibold)
                        .foregroundStyle(Color.BrandPrimaryGreen)

                    Text(subtitle)
                        .font(.CaptionSmall)
                        .foregroundStyle(Color.NeutralDisabledText)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.SurfacePrimaryWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.NeutralDisabledBackground, lineWidth: 1)
        )
    }
}

#Preview {
    HStack(spacing: 12) {
        StatCardView(
            icon: "checklist",
            iconColor: .BrandPrimaryGreen,
            title: "Checklist Fase",
            value: "3 checklist",
            subtitle: "2 tugas lagi"
        )

        StatCardView(
            icon: "flag.pattern.checkered",
            iconColor: .BrandPrimaryGreen,
            title: "Panen",
            value: "30 hari",
            subtitle: "menuju panen"
        )
    }
    .padding()
}
