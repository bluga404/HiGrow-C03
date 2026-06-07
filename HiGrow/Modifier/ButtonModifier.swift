//
//  ButtonModifier.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct PrimaryButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.ButtonCTA)
            .foregroundStyle(Color.SurfacePrimaryWhite)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(Color.BrandPrimaryGreen)
            .clipShape(RoundedRectangle(cornerRadius: 100))
    }
}

extension View {
    func primaryButton() -> some View {
        modifier(PrimaryButtonModifier())
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Selanjutnya") {}
            .primaryButton()

        Button("Mulai Sekarang") {}
            .primaryButton()
    }
    .padding()
}
