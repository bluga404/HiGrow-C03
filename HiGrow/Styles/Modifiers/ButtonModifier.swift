//
//  ButtonModifier.swift
//  HiGrow
//
//  Created by Jon on 13/06/26.
//

import SwiftUI

struct CheckboxButtonModifier: ViewModifier {
    let isChecked: Bool
    let onToggle: () -> Void

    func body(content: Content) -> some View {
        Button(action: onToggle) {
            Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(isChecked ? Color.BrandPrimaryGreen : Color.gray.opacity(0.4))
        }
    }
}

struct NextButtonModifier: ViewModifier {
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



extension View {
    func primaryButton(isEnabled: Bool = true) -> some View {
        modifier(NextButtonModifier(isEnabled: isEnabled))
    }
    
    func checkboxButton(isChecked: Bool, onToggle: @escaping () -> Void) -> some View {
        modifier(CheckboxButtonModifier(isChecked: isChecked, onToggle: onToggle))
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Selanjutnya") {}
            .primaryButton()

        Button("Mulai Sekarang") {}
            .primaryButton(isEnabled: false)
    }
    .padding()
}
