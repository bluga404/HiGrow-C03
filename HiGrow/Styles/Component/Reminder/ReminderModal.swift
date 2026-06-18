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
    @State private var showTestAlert = false
    @State private var testAlertMessage = ""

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

                Section {
                    Button {
                        runTest()
                    } label: {
                        HStack {
                            Image(systemName: "bolt.fill")
                                .foregroundColor(.orange)
                            Text("Test (10 detik)")
                                .foregroundColor(.orange)
                        }
                    }
                } footer: {
                    Text("Kirim notifikasi dalam 10 detik dan buat checklist di Apple Reminders.")
                        .font(.caption)
                        .foregroundColor(.secondary)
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
            .alert("Test Berhasil", isPresented: $showTestAlert) {
                Button("OK") {}
            } message: {
                Text(testAlertMessage)
            }
        }
    }

    private func saveReminder() {
        if isReminderEnabled {
            NotificationManager.shared.scheduleDailyReminder(time: reminderTime, phase: phase)
        }
        CalendarManager.shared.createPhaseSchedule(phase: phase, startDate: Date())
        CalendarManager.shared.createRemindersForPhase(phase: phase)
    }

    private func runTest() {
        NotificationManager.shared.scheduleTestNotification(phase: phase)
        CalendarManager.shared.createRemindersForPhase(phase: phase)

        let itemCount = phase.checklistItems.count
        testAlertMessage = "Notifikasi akan muncul dalam 10 detik.\n\(itemCount) item checklist telah dibuat di Apple Reminders."
        showTestAlert = true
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
