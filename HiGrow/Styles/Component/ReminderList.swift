import SwiftUI

struct ReminderList: View {
    @Binding var reminders: [Reminder]
    @State private var isTimeOn: Bool = true
    @State private var selectedDate: Date = Date()
    @State private var repeatOption: String = "Never"
    @State private var showReminderModal: Bool = false
    @State private var selectedReminderIndex: Int? = nil

    var body: some View {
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
        .sheet(isPresented: $showReminderModal) {
            NavigationStack {
                ReminderSettingModal(
                    isTimeOn: $isTimeOn,
                    selectedDate: $selectedDate,
                    repeatOption: $repeatOption
                )
                .navigationTitle("Reminder Aktif")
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
