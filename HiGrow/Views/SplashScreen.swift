//
//  SplashScreen.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import SwiftUI

struct SplashScreen: View {
    var body: some View {
        Image(.logo)
        
        Text("HiGrow")
            .foregroundStyle(Color.BrandPrimaryGreen)
            .font(.DisplayLarge)
        
    }
}

#Preview {
    SplashScreen()
}
