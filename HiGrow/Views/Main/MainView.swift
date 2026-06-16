//
//  MainView.swift
//  HiGrow
//
//  Created by Jon on 15/06/26.
//

import SwiftUI

struct MainView: View {
    @State private var currentPhase: GrowPhase = .persiapanAlat
    @State private var completedPhases: Set<GrowPhase> = []
    @State private var showReminder = false

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button {
                            showReminder = true
                        } label: {
                            Image(systemName: "bell")
                                .font(.system(size: 24))
                                .foregroundColor(.NeutralPrimaryBlack)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)

                    Image(.mainMascot)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Fase Persiapan")
                                .foregroundStyle(Color.BrandPrimaryGreen)
                                .font(.DisplayLarge)
                            Spacer()
                        }
                        HStack {
                            Text("Ayo kerjakan task di fase persiapan!")
                                .foregroundStyle(Color.NeutralDisabledText)
                                .font(.BodyMedium)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Fase Tanam")
                                .foregroundStyle(Color.NeutralPrimaryBlack)
                                .font(.BodyLargeBold)
                            Spacer()
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)

                    ScrollView {
                        PhaseCardListView(
                            currentPhase: currentPhase,
                            completedPhases: completedPhases
                        ) { phase in
                            phaseDestination(for: phase)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .sheet(isPresented: $showReminder) {
                ReminderModal(
                    title: "Atur Pengingat",
                    isPresented: $showReminder
                )
            }
        }
    }

    @ViewBuilder
    private func phaseDestination(for phase: GrowPhase) -> some View {
        switch phase {
        case .persiapanAlat:
            PersiapanAlatView()
        case .persiapanBenih:
            PersiapanBenihView()
        case .faseSemai:
            FaseSemaiView()
        case .faseTumbuh:
            FaseTumbuhView()
        case .faseRimbun:
            FaseRimbunView()
        case .fasePanen:
            FasePanenView()
        }
    }
}

#Preview {
    MainView()
}
