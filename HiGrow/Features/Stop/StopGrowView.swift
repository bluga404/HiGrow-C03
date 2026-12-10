import SwiftUI

/// "Berhenti tanam" (B10). First the "Ada masalah?" picker is offered once, because many plants can
/// still be saved. Then the user says why, and the grow is stopped. Everything goes through `GrowStore`.
struct StopGrowView: View {
    let store: GrowStore
    @Environment(\.dismiss) private var dismiss

    private enum Step {
        case offer
        case reason
    }

    @State private var step: Step = .offer
    @State private var showProblem = false
    @State private var reason: StopReason?
    @State private var saveFailed = false

    var body: some View {
        VStack(spacing: 24) {
            switch step {
            case .offer: offer
            case .reason: reasonStep
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
        // The picker is offered once. When it closes, go on to the question why.
        .sheet(isPresented: $showProblem, onDismiss: { step = .reason }) {
            ProblemFlowView(store: store)
        }
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
        .presentationDetents([.large])
    }

    private var offer: some View {
        VStack(spacing: 16) {
            Spacer()
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
                .frame(height: 180)

            Text("Tunggu dulu")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Banyak tanaman masih bisa diselamatkan. Mau cek masalahnya dulu?")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
            Spacer()

            Button("Cek masalah dulu") {
                showProblem = true
            }
            .primaryButton()

            Button("Lewati, tetap berhenti") {
                step = .reason
            }
            .declineButton()

            Button("Batal") { dismiss() }
                .font(.BodyLargeSemibold)
                .foregroundColor(Color.BrandPrimaryGreen)
        }
    }

    private var reasonStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Kenapa berhenti?")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Jawabanmu hanya disimpan di iPhone ini.")
                .font(.BodySmall)
                .foregroundColor(Color.NeutralDisabledText)

            ForEach(StopReason.allCases) { option in
                Button {
                    reason = option
                } label: {
                    HStack {
                        Text(option.title)
                            .font(.BodyLarge)
                            .foregroundColor(Color.NeutralPrimaryBlack)
                        Spacer()
                        Image(systemName: reason == option ? "largecircle.fill.circle" : "circle")
                            .foregroundColor(reason == option ? Color.BrandPrimaryGreen : Color.NeutralDisabledText)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .cardDisplay()
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(reason == option ? .isSelected : [])
            }

            Spacer()

            Button("Berhenti tanam") {
                stop()
            }
            .primaryButton(isEnabled: reason != nil)
            .disabled(reason == nil)

            Button("Batal, lanjut menanam") { dismiss() }
                .font(.BodyLargeSemibold)
                .foregroundColor(Color.BrandPrimaryGreen)
                .frame(maxWidth: .infinity)
        }
    }

    private func stop() {
        guard let reason else { return }
        do {
            try store.stopGrow(reason: reason)
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}

/// Home after a grow was stopped: a short note and "Tanam baru".
struct StoppedGrowCard: View {
    let store: GrowStore

    var body: some View {
        VStack(spacing: 16) {
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
                .frame(height: 200)

            Text("Tanam dihentikan")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            if let reason = store.batch?.stopReason {
                Text("Alasan: \(reason.title)")
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralDisabledText)
            }

            Text("Tidak apa-apa. Coba lagi dengan tanaman baru.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)

            TanamBaruButton(store: store)
        }
        .padding(.top, 24)
    }
}
