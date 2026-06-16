//
//  ReminderModal.swift
//  HiGrow
//
//  Created by Jon on 16/06/26.
//

import SwiftUI

struct ReminderModal: View {
    let title: String
    @Binding var isPresented: Bool
    @State private var reminderTime = Date()
    @State private var isReminderEnabled = true
    @State private var repeatOption: RepeatOption = .never

    enum RepeatOption: String, CaseIterable {
        case never = "Never"
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
    }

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
                    Picker("Repeat", selection: $repeatOption) {
                        ForEach(RepeatOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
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
                        isPresented = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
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
        isPresented: .constant(true)
    )
}
