//
//  FaseTumbuhView.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FaseTumbuhView: View {
    @State private var currentPhase: Int = 3
    @State private var informasiItems: [ChecklistItem] = [
        ChecklistItem(title: "500 PPM", description: "Nutrisi", isChecked: false),
        ChecklistItem(title: "Tinggi batang 6-10 cm", description: "Kondisi Batang", isChecked: false),
        ChecklistItem(title: "Semakin Panjang", description: "Kondisi Akar", isChecked: false)
    ]
    @State private var reminders: [Reminder] = [
        Reminder(title: "Cek Kondisi Air"),
        Reminder(title: "Cek Kondisi Air")
    ]
    @State private var isTimeOn: Bool = true
    @State private var selectedDate: Date = Date()
    @State private var repeatOption: String = "Never"
    @State private var showReminderModal: Bool = false
    @State private var selectedReminderIndex: Int? = nil

    private var isAllChecked: Bool {
        informasiItems.allSatisfy { $0.isChecked }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Plant Image
                    Image(.kangkung)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                        .padding(.horizontal)

                    // Day Badge
                    HStack {
                        Spacer()
                        PhaseDetail(phase: GrowPhase.faseTumbuh, dayNumber: 8)
                    }
                    .padding(.trailing, 20)

                    // Progress Bar
                    ProgressBarView(
                        CurrProgress: $currentPhase,
                        labels: ["Persiapan", "Semai", "Bibit", "Tumbuh", "Rimbun", "Panen"]
                    )
                    .padding(.horizontal)

                    // Panduan Section
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Panduan")
                                .font(.BodyMediumSemibold)
                                .foregroundColor(Color.SurfacePrimaryBlack)
                            Spacer()
                        }
                        .padding(.horizontal)

                        StepComponent(steps: GrowPhase.faseTumbuh.steps)
                            .padding(.horizontal)
                    }

                    // Informasi Section
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Informasi")
                                .font(.BodyMediumSemibold)
                                .foregroundColor(Color.SurfacePrimaryBlack)
                            Spacer()
                            Text("0/3")
                                .font(.CaptionLarge)
                                .foregroundColor(Color.NeutralDisabledText)
                        }
                        .padding(.horizontal)

                        ChecklistComponent(items: $informasiItems)
                            .padding(.horizontal)
                    }

                    // Reminder Aktif Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reminder Aktif")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                            .padding(.horizontal)

                        ForEach(0..<reminders.count, id: \.self) { index in
                            Button {
                                selectedReminderIndex = index
                                isTimeOn = reminders[index].isTimeOn
                                selectedDate = reminders[index].time
                                repeatOption = reminders[index].repeatOption
                                showReminderModal = true
                            } label: {
                                ReminderRow(reminder: reminders[index])
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }

                    // Bottom Button
                    Button(action: {}) {
                        Text("Lanjut ke Fase Tumbuh")
                            .primaryButton(isEnabled: isAllChecked)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Fase Tumbuh")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showReminderModal) {
                NavigationStack {
                    ReminderSettingModal(
                        isTimeOn: $isTimeOn,
                        selectedDate: $selectedDate,
                        repeatOption: $repeatOption
                    )
                    .navigationTitle("Reminder Settings")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") {
                                if let index = selectedReminderIndex {
                                    reminders[index].isTimeOn = isTimeOn
                                    reminders[index].time = selectedDate
                                    reminders[index].repeatOption = repeatOption
                                }
                                showReminderModal = false
                            }
                        }
                    }
                }
            }
        }
    }
}

struct ReminderRow: View {
    let reminder: Reminder

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.BodyMedium)
                    .foregroundColor(Color.SurfacePrimaryBlack)
                Text(reminder.displayTime)
                    .font(.CaptionLarge)
                    .foregroundColor(Color.NeutralDisabledText)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(Color.NeutralDisabledText)
                .font(.caption)
        }
        .padding(16)
        .background(Color.SurfacePrimaryWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct Reminder {
    let title: String
    var isTimeOn: Bool = true
    var time: Date = Date()
    var repeatOption: String = "Daily"

    var displayTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH.mm"
        let timeString = formatter.string(from: time)
        return "\(repeatOption) • \(timeString) WIB"
    }
}

#Preview {
    FaseTumbuhView()
}
