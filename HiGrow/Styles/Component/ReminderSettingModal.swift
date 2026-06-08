//
//  ReminderSettingModal.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct ReminderSettingModal: View {
    @Binding var isTimeOn: Bool
    @Binding var selectedDate: Date
    @Binding var repeatOption: String

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH.mm"
        return formatter.string(from: selectedDate)
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle(isOn: $isTimeOn) {
                        HStack(spacing: 12) {
                            Image(systemName: "clock")
                                .font(.system(size: 20))
                                .foregroundStyle(Color.NeutralDisabledText)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Time")
                                    .font(.BodyLarge)
                                    .foregroundStyle(Color.NeutralPrimaryBlack)

                                Text(timeString)
                                    .font(.CaptionMedium)
                                    .foregroundStyle(Color.NeutralDisabledText)
                            }
                        }
                    }
                    .tint(Color.BrandPrimaryGreen)

                    if isTimeOn {
                        DatePicker(
                            "",
                            selection: $selectedDate,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                    }
                }
            }

            if isTimeOn {
                Section {
                    Menu {
                        ForEach(repeatOptions, id: \.self) { option in
                            Button(option) {
                                repeatOption = option
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 20))
                                .foregroundStyle(Color.NeutralDisabledText)
                                .frame(width: 28)

                            Text("Repeat")
                                .foregroundStyle(Color.NeutralPrimaryBlack)

                            Spacer()

                            Text(repeatOption)
                                .font(Font.BodyLarge)
                                .foregroundStyle(Color.NeutralDisabledText)

                            Image(systemName: "chevron.right")
                                .foregroundStyle(Color.NeutralDisabledText)
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private let repeatOptions = ["Never", "Daily", "Weekly", "Monthly"]
}

#Preview {
    @Previewable @State var isTimeOn = true
    @Previewable @State var selectedDate = Date()
    @Previewable @State var repeatOption = "Never"

    ReminderSettingModal(
        isTimeOn: $isTimeOn,
        selectedDate: $selectedDate,
        repeatOption: $repeatOption
    )
}
