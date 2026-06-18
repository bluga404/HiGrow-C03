//
//  ReminderModal.swift
//  HiGrow
//
//  Created by Jon on 16/06/26.
//

import SwiftUI

struct ReminderModal: View {
    let title: String
    let phase: GrowPhase
    @Binding var isPresented: Bool
    @State private var reminderTime = Date()
    @State private var isReminderEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Label("Time", systemImage: "clock")
                        Spacer()
                        Text(formattedTime)
                            .foregroundColor(.secondary)
                        Toggle("", isOn: $isReminderEnabled)
                            .labelsHidden()
                    }

                    if isReminderEnabled {
                        DatePicker(
                            "",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .datePickerStyle(.wheel)
                        .listRowBackground(Color.clear)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveReminder()
                        isPresented = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func saveReminder() {
        if isReminderEnabled {
            NotificationManager.shared.scheduleDailyReminder(time: reminderTime, phase: phase)
        }
        CalendarManager.shared.createPhaseSchedule(phase: phase, startDate: Date())
    }

    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH.mm"
        return formatter.string(from: reminderTime)
    }
}

#Preview {
    ReminderModal(
        title: "Atur Pengingat",
        phase: .faseSemai,
        isPresented: .constant(true)
    )
}
