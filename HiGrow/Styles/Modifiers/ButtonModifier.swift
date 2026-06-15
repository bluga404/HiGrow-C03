//
//  ButtonModifier.swift
//  HiGrow
//
//  Created by Jon on 13/06/26.
//

import SwiftUI

struct CheckboxButtonStyle: ButtonStyle {
    let isChecked: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .imageScale(.large)
            .foregroundColor(isChecked ? Color.BrandPrimaryGreen : Color.gray.opacity(0.4))
    }
}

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
            .disabled(!isEnabled)
    }
}

struct DeclineButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.ButtonCTA)
            .foregroundColor(Color.NeutralPrimaryBlack)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.NeutralDisabledBackground)
            .clipShape(RoundedRectangle(cornerRadius: 100))
    }
}

struct AcceptButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.ButtonCTA)
            .foregroundColor(Color.SurfacePrimaryWhite)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.BrandPrimaryGreen)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .shadow(color: Color.BrandPrimaryGreen.opacity(0.4), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func primaryButton(isEnabled: Bool = true) -> some View {
        modifier(PrimaryButtonModifier(isEnabled: isEnabled))
    }

    func declineButton() -> some View {
        modifier(DeclineButtonModifier())
    }

    func acceptButton() -> some View {
        modifier(AcceptButtonModifier())
    }
}
