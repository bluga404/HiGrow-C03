import SwiftUI

/// "Cek PPM" (D3): type the TDS reading and the liters, get what to add.
/// Open it from a "Cek PPM" task, or set `AppRouter.shared.showPPMHelper = true` (fix cards).
/// The advice comes from `PPMCalculator` through `GrowStore`.
struct PPMHelperView: View {
    let store: GrowStore
    @Environment(\.dismiss) private var dismiss

    @State private var readingText = ""
    @State private var litersText = ""
    @State private var advice: PPMAdvice?
    @State private var problem: PPMInput.Problem?
    @State private var saveFailed = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let target = store.ppmTarget {
                        targetCard(target)
                        fields
                        calculateButton

                        if let problem {
                            Text(PPMMessages.problem(problem))
                                .font(.BodySmall)
                                .foregroundColor(Color.red)
                        }
                        if let advice {
                            adviceCard(advice)
                        }
                        lastReading
                    } else {
                        Text("Fase ini belum memakai nutrisi. Cek PPM mulai di Fase Tumbuh.")
                            .font(.BodyMedium)
                            .foregroundColor(Color.NeutralDisabledText)
                            .padding(.top, 24)
                    }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Cek PPM")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") { dismiss() }
                }
            }
            .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
            .alert("Gagal menyimpan", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Coba ketuk lagi.")
            }
        }
    }

    // MARK: - Parts

    private func targetCard(_ target: PPMTarget) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Target hari ini")
                .font(.BodySmall)
                .foregroundColor(Color.NeutralDisabledText)
            Text("\(target.ppm) ppm")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)
            if let phase = store.currentPhase {
                Text(phase.name)
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralPrimaryBlack)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cardDisplay()
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 12) {
            field("Hasil TDS meter (ppm)", text: $readingText, prompt: "Contoh: 480", keyboard: .numberPad)
            field("Air di wadah (liter)", text: $litersText, prompt: "Contoh: 1,5", keyboard: .decimalPad)
        }
    }

    private func field(_ title: String, text: Binding<String>, prompt: String, keyboard: UIKeyboardType) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)
            TextField(prompt, text: text)
                .focused($focused)
                .keyboardType(keyboard)
                .font(.BodyLarge)
                .padding(12)
                .background(Color.NeutralDisabledBackground.opacity(0.4))
                .cornerRadius(10)
        }
    }

    private var calculateButton: some View {
        Button("Hitung") {
            calculate()
        }
        .primaryButton()
    }

    private func adviceCard(_ advice: PPMAdvice) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(PPMMessages.headline(for: advice))
                .font(.HeadingMedium)
                .foregroundColor(advice == .addWater ? Color.InfoPrimaryBlue : Color.BrandPrimaryGreen)
            Text(PPMMessages.detail(for: advice))
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.BrandSecondaryGreen.opacity(0.5))
        .cornerRadius(16)
    }

    @ViewBuilder
    private var lastReading: some View {
        if let last = store.ppmReadings.first {
            Text("Cek terakhir: \(last.ppm) ppm, \(PPMMessages.ml(last.liters)) liter")
                .font(.BodySmall)
                .foregroundColor(Color.NeutralDisabledText)
        }
    }

    // MARK: - Tap

    private func calculate() {
        focused = false   // the number pad has no Done key: close it so the advice is not hidden
        switch PPMInput.parse(reading: readingText, liters: litersText) {
        case .invalid(let found):
            problem = found
            advice = nil
        case .valid(let reading, let liters):
            problem = nil
            do {
                advice = try store.recordPPM(reading: reading, liters: liters)
            } catch {
                saveFailed = true
            }
        }
    }
}
