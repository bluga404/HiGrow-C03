//
//  CheckboxButtonModifier.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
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

extension View {
    func checkboxButton(isChecked: Bool, onToggle: @escaping () -> Void) -> some View {
        modifier(CheckboxButtonModifier(isChecked: isChecked, onToggle: onToggle))
    }
}
