//
//  ColorExtension.swift
//  HiGrow
//
//  Created by Jon on 06/06/26.
//

import SwiftUI

// Hex to RGB Converter
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

//Color Library
extension Color {
    static let BrandPrimaryGreen = Color(hex: "#008A0D")
    static let BrandSecondaryGreen = Color(hex: "#DFF5E3")
    static let BrandAccentGreen = Color(hex: "#89C687")
    static let BrandAccentYellow = Color(hex: "#F4B942")
    static let SurfacePrimaryWhite = Color(hex: "#FFFFFF")
    static let SurfacePrimaryBlack = Color(hex: "#000000")
    static let NeutralPrimaryWhite = Color(hex: "#FFFFFF")
    static let NeutralPrimaryBlack = Color(hex: "#3F3F3F")
    static let InfoPrimaryBlue = Color(hex: "#1A4ECC")
    static let InfoSurfaceBlue = Color(hex: "#1A4ECC").opacity(0.05)
    static let SuccessPrimaryGreen = Color(hex: "#008843")
    static let SuccessSurfaceGreen = Color(hex: "#008843").opacity(0.05)
    static let WarningPrimaryYellow = Color(hex: "#F4B942")
    static let WarningSurfaceYellow = Color(hex: "#F4B942").opacity(0.25)
    static let NeutralDisabledBackground = Color(hex: "#E0E0E0")
    static let NeutralDisabledText = Color(hex: "#A0A0A0")
}


