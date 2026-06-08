//
//  FasePersiapanView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanView: View {
    private let phase: GrowPhase = .persiapanAlat
    
    @State private var currentProgress = 0
    @State private var checklistItems: [ChecklistItem] = []
    
    private var phaseLabels: [String] {
        GrowPhase.allCases.map { $0.shortName }
    }
    
    private var checkedCount: Int {
        checklistItems.filter { $0.isChecked }.count
    }

    private var isReady: Bool {
        checkedCount == checklistItems.count && !checklistItems.isEmpty
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        Image("OnBoard1")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 180)
                        
                        ProgressBarView(
                            CurrProgress: $currentProgress,
                            labels: phaseLabels
                        )
                        
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Alat dan Bahan")
                                    .font(.BodyMedium.weight(.semibold))
                                    .foregroundStyle(Color.SurfacePrimaryBlack)
                                
                                Spacer()
                                
                                Text("\(checkedCount)/\(checklistItems.count)")
                                    .font(.CaptionMedium)
                                    .foregroundStyle(Color.BrandPrimaryGreen)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.BrandPrimaryGreen.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                            
                            ChecklistComponent(
                                items: $checklistItems,
                                width: 370
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 120)
                }
                
                Button {
                    
                } label: {
                    Text("Mulai Perjalanan")
                }
                .primaryButton(isEnabled: isReady)
                .disabled(!isReady)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle(phase.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checklistItems = phase.checklistTemplates.map {
                ChecklistItem(
                    imageName: $0.imageName,
                    title: $0.title,
                    description: $0.description,
                    isChecked: false
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        FasePersiapanView()
    }
}
