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

struct PhaseCardComponent: View {
    let phase: GrowPhase
    let state: PhaseState
    let index: Int
    let isLast: Bool
    let onCompletedTap: (() -> Void)?

    init(phase: GrowPhase, state: PhaseState, index: Int, isLast: Bool = false, onCompletedTap: (() -> Void)? = nil) {
        self.phase = phase
        self.state = state
        self.index = index
        self.isLast = isLast
        self.onCompletedTap = onCompletedTap
    }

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

            Group {
                if state == .locked {
                    lockedCard
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(cardBackgroundColor)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(cardBorderColor, lineWidth: state == .active ? 2 : 0)
                        )
                } else if state == .completed {
                    Button {
                        onCompletedTap?()
                    } label: {
                        activeCard
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(cardBackgroundColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(cardBorderColor, lineWidth: 0)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink(value: phase) {
                        activeCard
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(cardBackgroundColor)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(cardBorderColor, lineWidth: state == .active ? 2 : 0)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var activeCard: some View {
        HStack {
            Text(phase.displayName)
                .font(state == .active ? .BodyMediumSemibold : .BodyMedium)
                .foregroundColor(titleColor)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Color.NeutralDisabledText)
                .font(.BodySmall)
        }
    }

    private var lockedCard: some View {
        HStack {
            Text(phase.displayName)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Spacer()

            Image(systemName: "lock.fill")
                .foregroundColor(Color.NeutralDisabledText)
                .font(.BodySmall)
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

struct PhaseCardListView: View {
    let currentPhase: GrowPhase
    let completedPhases: Set<GrowPhase>
    let onCompletedPhaseTap: ((GrowPhase) -> Void)?

    init(currentPhase: GrowPhase, completedPhases: Set<GrowPhase>, onCompletedPhaseTap: ((GrowPhase) -> Void)? = nil) {
        self.currentPhase = currentPhase
        self.completedPhases = completedPhases
        self.onCompletedPhaseTap = onCompletedPhaseTap
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(GrowPhase.allCases.enumerated()), id: \.element) { index, phase in
                PhaseCardComponent(
                    phase: phase,
                    state: stateFor(phase: phase),
                    index: index + 1,
                    isLast: index == GrowPhase.allCases.count - 1,
                    onCompletedTap: completedPhases.contains(phase) ? {
                        onCompletedPhaseTap?(phase)
                    } : nil
                )
            }
        }
    }

    private func stateFor(phase: GrowPhase) -> PhaseState {
        if completedPhases.contains(phase) {
            return .completed
        } else if phase == currentPhase {
            return .active
        } else {
            return .locked
        }
    }
}

#Preview {
    NavigationStack {
        PhaseCardListView(
            currentPhase: .persiapanBenih,
            completedPhases: [.persiapanAlat],
            onCompletedPhaseTap: { _ in }
        )
        .padding()
    }
}
