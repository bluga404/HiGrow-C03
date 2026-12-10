//
//  CardDisplayModifier.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
//

import SwiftUI

struct CardDisplayModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.SurfacePrimaryWhite)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func cardDisplay() -> some View {
        modifier(CardDisplayModifier())
    }
}
