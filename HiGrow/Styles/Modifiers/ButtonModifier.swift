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

struct PrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ButtonCTA)
            .foregroundStyle(isEnabled ? Color.SurfacePrimaryWhite : Color.NeutralDisabledText)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(isEnabled ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .shadow(color: isEnabled ? Color.BrandPrimaryGreen.opacity(0.4) : Color.clear, radius: 8, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct DeclineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ButtonCTA)
            .foregroundColor(Color.NeutralPrimaryBlack)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.NeutralDisabledBackground)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct AcceptButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ButtonCTA)
            .foregroundColor(Color.SurfacePrimaryWhite)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.BrandPrimaryGreen)
            .clipShape(RoundedRectangle(cornerRadius: 100))
            .shadow(color: Color.BrandPrimaryGreen.opacity(0.4), radius: 8, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    func primaryButton(isEnabled: Bool = true) -> some View {
        buttonStyle(PrimaryButtonStyle(isEnabled: isEnabled))
            .disabled(!isEnabled)
    }

    func declineButton() -> some View {
        buttonStyle(DeclineButtonStyle())
    }

    func acceptButton() -> some View {
        buttonStyle(AcceptButtonStyle())
    }
}
