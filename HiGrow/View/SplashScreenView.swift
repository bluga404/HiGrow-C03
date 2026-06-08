//
//  SplashScreenView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct SplashScreenView: View {
    var body: some View {
        VStack {
            Circle()
                .foregroundStyle(Color.BrandSecondaryGreen)
                .frame(width: 100, height: 100)
            
            Text("HiGrow")
                .font(Font.DisplayLarge)
                .foregroundStyle(Color.BrandPrimaryGreen)
        }
    }
}

#Preview {
    SplashScreenView()
}
