//
//  ButtonModifier.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct PrimaryButtonModifier: ViewModifier {
    let isEnabled: Bool

    func body(content: Content) -> some View {
        content
            .font(.ButtonCTA)
            .foregroundStyle(isEnabled ? Color.SurfacePrimaryWhite : Color.NeutralDisabledText)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(isEnabled ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .shadow(color: isEnabled ? Color.BrandPrimaryGreen.opacity(0.4) : Color.clear, radius: 8, x: 0, y: 4)
    }
}

struct SecondaryButtonModifier: ViewModifier {
    let isEnabled: Bool
    
    func body(content: Content) -> some View {
        content
            .font(.ButtonCTA)
            .foregroundStyle(isEnabled ? Color.SurfacePrimaryWhite : Color.NeutralDisabledText)
            .frame(maxWidth: 158)
            .padding(16)
            .background(isEnabled ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .shadow(color: isEnabled ? Color.BrandPrimaryGreen.opacity(0.4) : Color.clear, radius: 8, x: 0, y: 4)
    }
}

extension View {
    func primaryButton(isEnabled: Bool = true) -> some View {
        modifier(PrimaryButtonModifier(isEnabled: isEnabled))
    }
    
    func secondaryButton(isEnabled: Bool = true) -> some View {
        modifier(SecondaryButtonModifier(isEnabled: isEnabled))
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Selanjutnya") {}
            .primaryButton()

        Button("Mulai Sekarang") {}
            .primaryButton(isEnabled: false)
        
        Button("Ulangi Rendam") {}
            .secondaryButton()
        
        Button("Siap Semai") {}
            .secondaryButton(isEnabled: false)
    }
    .padding()
}
