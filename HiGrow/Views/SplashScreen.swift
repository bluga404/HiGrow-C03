//
//  SplashScreen.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import SwiftUI

struct SplashScreen: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
            
            Text("HiGrow")
                .foregroundStyle(Color.BrandPrimaryGreen)
                .font(.DisplayLarge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

#Preview {
    SplashScreen()
}
