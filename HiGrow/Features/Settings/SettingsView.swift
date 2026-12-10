import SwiftUI

/// App settings. For now: the hour of the daily alert.
struct SettingsView: View {
    let store: GrowStore
    let permission: NotificationPermission
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Jam pengingat", selection: hourBinding) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text(Self.label(hour)).tag(hour)
                        }
                    }
                } header: {
                    Text("Pengingat harian")
                } footer: {
                    Text("Kami kirim pengingat tiap pagi untuk tugas hari itu.")
                }

                if permission.state == .denied {
                    Section {
                        AlertsOffNote()
                    }
                }
            }
            .navigationTitle("Pengaturan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var hourBinding: Binding<Int> {
        Binding(
            get: { store.alertHour },
            set: { store.setAlertHour($0) }
        )
    }

    /// "07.00"
    static func label(_ hour: Int) -> String {
        String(format: "%02d.00", hour)
    }
}

/// Small note shown when notification permission was refused.
struct AlertsOffNote: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Pengingat mati", systemImage: "bell.slash")
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)

            Text("Kamu tidak akan menerima pengingat harian. Aplikasi tetap bisa dipakai.")
                .font(.BodySmall)
                .foregroundColor(Color.NeutralDisabledText)

            Button("Buka Pengaturan iPhone") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .font(.BodyMediumSemibold)
            .foregroundColor(Color.BrandPrimaryGreen)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
