import SwiftUI

struct InputPlantNameView: View {
    @State private var plantName = ""

    private var isFormValid: Bool {
        !plantName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Beri nama tanamanmu!")
                    .font(.HeadingLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)

                Text("Beri nama tanamanmu untuk memulai perjalanan menanamnya.")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralDisabledText)
            }
            .padding(.top, 24)

            VStack(alignment: .leading, spacing: 8) {
                Text("Nama Tanaman")
                    .font(.BodyMedium.weight(.semibold))
                    .foregroundStyle(Color.NeutralPrimaryBlack)

                TextField("E.g Si Kecil Hijau", text: $plantName)
                    .font(.BodyMedium)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.NeutralDisabledBackground.opacity(0.5))
                    )

                HStack(spacing: 4) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color.NeutralDisabledText)
                        .font(.CaptionMedium)

                    Text("Kamu bisa menggunakan nama jenis tanaman atau nama panggilan")
                        .font(.CaptionMedium)
                        .foregroundStyle(Color.NeutralDisabledText)
                }
            }
            .padding(.top, 32)

            Spacer()

            NavigationLink(destination: PlantMainView(plantName: plantName)) {
                Text("Mulai Perjalanan")
                    .primaryButton(isEnabled: isFormValid)
            }
            .disabled(!isFormValid)
        }
        .padding(16)
        .navigationTitle("Mulai Menanam")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        InputPlantNameView()
    }
}
