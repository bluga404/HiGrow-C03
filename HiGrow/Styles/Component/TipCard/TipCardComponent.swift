//
//  TipCardComponent.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
//

import SwiftUI

struct TipCardComponent: View {
    let tip: TipCardModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .font(.title2)
                    .foregroundColor(Color.WarningPrimaryYellow)
                    .padding(10)
                    .background(Color.WarningSurfaceYellow)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(tip.title)
                        .font(.HeadingMedium)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    Text(tip.subtitle)
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralPrimaryBlack.opacity(0.6))
                }
            }

            HStack(alignment: .top, spacing: 16) {
                Text(tip.description)
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                    .lineLimit(nil)
                
                if let imageName = tip.imageName {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.WarningSurfaceYellow.opacity(0.3))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.WarningPrimaryYellow.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    TipCardComponent(
        tip: TipCardModel(
            title: "Sembari Menunggu",
            subtitle: "Yang bisa kamu lakukan",
            description: "Cari tempat yang tidak terkena sinar matahari langsung, tapi masih mendapatkan cahaya matahari (contoh: teras rumah, di dekat jendela, dll)",
            imageName: "OnBoard1"
        )
    )
    .padding()
}
