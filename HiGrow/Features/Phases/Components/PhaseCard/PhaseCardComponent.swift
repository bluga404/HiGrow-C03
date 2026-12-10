//
//  PhaseCardComponent.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import SwiftUI

enum PhaseState {
    case completed
    case active
    case locked
}

/// One row in the phase list. It only shows what it is given.
struct PhaseCardComponent: View {
    let title: String
    let subtitle: String
    let state: PhaseState
    let index: Int
    var isLast: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(circleBackgroundColor)
                        .frame(width: 40, height: 40)

                    Text("\(index)")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(circleTextColor)
                }

                if !isLast {
                    Rectangle()
                        .fill(Color.NeutralDisabledBackground)
                        .frame(width: 2, height: 40)
                        .overlay(
                            Rectangle()
                                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                                .foregroundColor(Color.NeutralDisabledBackground)
                        )
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(state == .active ? .BodyMediumSemibold : .BodyMedium)
                        .foregroundColor(titleColor)
                    Text(subtitle)
                        .font(.BodySmall)
                        .foregroundColor(Color.NeutralDisabledText)
                }

                Spacer()

                switch state {
                case .completed:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color.BrandPrimaryGreen)
                case .active:
                    EmptyView()
                case .locked:
                    Image(systemName: "lock.fill")
                        .foregroundColor(Color.NeutralDisabledText)
                        .font(.BodySmall)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(cardBackgroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(cardBorderColor, lineWidth: state == .active ? 2 : 0)
            )
        }
    }

    private var circleBackgroundColor: Color {
        switch state {
        case .completed: return Color.NeutralDisabledBackground
        case .active:    return Color.BrandPrimaryGreen
        case .locked:    return Color.NeutralDisabledBackground
        }
    }

    private var circleTextColor: Color {
        switch state {
        case .completed: return Color.NeutralDisabledText
        case .active:    return Color.SurfacePrimaryWhite
        case .locked:    return Color.NeutralDisabledText
        }
    }

    private var titleColor: Color {
        switch state {
        case .completed: return Color.NeutralPrimaryBlack
        case .active:    return Color.NeutralPrimaryBlack
        case .locked:    return Color.NeutralDisabledText
        }
    }

    private var cardBackgroundColor: Color {
        switch state {
        case .completed: return Color.SurfacePrimaryWhite
        case .active:    return Color.SurfacePrimaryWhite
        case .locked:    return Color(hex: "#F5F5F5")
        }
    }

    private var cardBorderColor: Color {
        switch state {
        case .completed: return Color.clear
        case .active:    return Color.BrandPrimaryGreen
        case .locked:    return Color.clear
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        PhaseCardComponent(title: "Persiapan Alat", subtitle: "Persiapan", state: .completed, index: 1)
        PhaseCardComponent(title: "Fase Semai", subtitle: "Hari 0-7", state: .active, index: 2)
        PhaseCardComponent(title: "Fase Tumbuh", subtitle: "Hari 8-14", state: .locked, index: 3, isLast: true)
    }
    .padding()
}
