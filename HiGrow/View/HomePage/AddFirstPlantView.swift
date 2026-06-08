//
//  AddFirstPlantView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct AddFirstPlantView: View {
    var body: some View {
        VStack {
            
            HStack {
                Circle()
                    .frame(width: 44, height: 44)
                    .foregroundStyle(Color.BrandSecondaryGreen)
                
                Text(" \(Text("Hello").foregroundColor(.NeutralPrimaryBlack)) \(Text("Good Morning").foregroundStyle(Color.BrandPrimaryGreen).font(.BodyMedium))")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            
            Spacer()
            
            Image(.onBoard1)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 300)
            
            Text("Mari Mulai Tanaman Pertamamu")
                .font(.DisplayLarge)
                .foregroundStyle(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)
            
            Text("Belum ada sesi aktif. Mulai perjalanan kangkung hidroponik pertamamu!")
                .font(.BodySmall)
                .foregroundStyle(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button("+ Mulai Tanaman"){
                // TODO: go to inputname page
            }
            .primaryButton()
            
        }
        .padding(10)
    }
}

#Preview {
    AddFirstPlantView()
}
