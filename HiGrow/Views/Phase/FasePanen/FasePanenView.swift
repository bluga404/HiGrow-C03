import SwiftUI

struct FasePanenView: View {
    @AppStorage("semaiStartDate") private var semaiStartDate: Double = 0
    @AppStorage("semaiLastCompletedDay") private var semaiLastDay: Int = -1
    @AppStorage("tumbuhStartDate") private var tumbuhStartDate: Double = 0
    @AppStorage("tumbuhLastCompletedDay") private var tumbuhLastDay: Int = -1
    @AppStorage("rimbunStartDate") private var rimbunStartDate: Double = 0
    @AppStorage("rimbunLastCompletedDay") private var rimbunLastDay: Int = -1
    @AppStorage("globalStartDate") private var globalStartDate: Double = 0

    private let dayDuration: TimeInterval = 10

    private var totalDays: Int {
        guard globalStartDate > 0 else { return 0 }
        let elapsed = Date().timeIntervalSince1970 - globalStartDate
        return Int(elapsed / dayDuration) + 1
    }

    private var harvestDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: Date())
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    Image(.panen)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 240)

                    Text("Panen Berhasil!")
                        .font(.DisplayLarge)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    Text("Tanamanmu sudah dipanen nikmati hasil kebunmu!")
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralDisabledText)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 0) {
                        Text("Ringkasan Panen")
                            .font(.BodyLargeBold)
                            .foregroundColor(Color.NeutralPrimaryBlack)
                            .padding(.bottom, 12)

                        VStack(spacing: 0) {
                            summaryRow(label: "Total Hari Tanam", value: "\(totalDays) Hari")

                            Divider()
                                .background(Color.gray.opacity(0.2))
                                .padding(.horizontal, 16)

                            summaryRow(label: "Tanggal Panen", value: harvestDate)
                        }
                        .cardDisplay()
                    }
                }
                .padding(.horizontal)
            }

            Button("Mulai Siklus Baru") {
                resetAllPhases()
            }
            .acceptButton()
            .padding(.horizontal)
            .padding(.vertical, 16)
            .background(Color(.systemBackground))
        }
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Spacer()

            Text(value)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func resetAllPhases() {
        globalStartDate = 0
        semaiStartDate = 0
        semaiLastDay = -1
        tumbuhStartDate = 0
        tumbuhLastDay = -1
        rimbunStartDate = 0
        rimbunLastDay = -1
    }
}

#Preview {
    FasePanenView()
}
