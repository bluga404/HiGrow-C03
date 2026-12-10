import SwiftUI

/// "Ada masalah?": pick a sign, then see a fix card. Shows data from `GrowStore`.
struct ProblemFlowView: View {
    let store: GrowStore
    @Environment(\.dismiss) private var dismiss

    @State private var advice: ProblemAdvice?
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Group {
                if let advice {
                    ProblemFixCardView(store: store, advice: advice, onBack: { self.advice = nil })
                } else {
                    picker
                }
            }
            .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
            .navigationTitle("Ada masalah?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") { dismiss() }
                }
            }
            .alert("Gagal menyimpan", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Coba ketuk lagi.")
            }
        }
    }

    private var picker: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Apa yang kamu lihat di tanamanmu?")
                    .font(.BodyLargeSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                ForEach(ProblemSign.allCases) { sign in
                    Button {
                        pick(sign)
                    } label: {
                        HStack {
                            Text(sign.title)
                                .font(.BodyLarge)
                                .foregroundColor(Color.NeutralPrimaryBlack)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color.NeutralDisabledText)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .cardDisplay()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
    }

    private func pick(_ sign: ProblemSign) {
        do {
            advice = try store.reportProblem(sign)
        } catch {
            saveFailed = true
        }
    }
}

/// The fix card: likely cause, steps, a button to the right tool, and the "check again" note.
struct ProblemFixCardView: View {
    let store: GrowStore
    let advice: ProblemAdvice
    /// Back to the picker. Nil when the card stands alone (end of the sprout check).
    var onBack: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(advice.sign.title)
                    .font(.HeadingMedium)
                    .foregroundColor(Color.BrandPrimaryGreen)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Kemungkinan penyebab")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                    Text(advice.cause.title)
                        .font(.BodyLargeSemibold)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    ForEach(Array(advice.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.BodyMediumSemibold)
                                .foregroundColor(Color.SurfacePrimaryWhite)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Color.BrandPrimaryGreen))
                            Text(step)
                                .font(.BodyMedium)
                                .foregroundColor(Color.NeutralPrimaryBlack)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardDisplay()

                if let tool = advice.tool {
                    Button(tool.buttonTitle) {
                        open(tool)
                    }
                    .primaryButton()
                }

                if let next = advice.nextCause {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Kalau besok belum membaik")
                            .font(.CaptionLarge)
                            .foregroundColor(Color.NeutralDisabledText)
                        Text("Kami cek penyebab berikutnya: \(next.title)")
                            .font(.BodySmall)
                            .foregroundColor(Color.NeutralPrimaryBlack)
                    }
                }

                Label("Kami ingatkan lagi besok jam \(SettingsView.label(store.alertHour)) untuk cek lagi.",
                      systemImage: "bell")
                    .font(.BodySmall)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                if let onBack {
                    Button("Pilih tanda lain", action: onBack)
                        .font(.BodyLargeSemibold)
                        .foregroundColor(Color.BrandPrimaryGreen)
                }
            }
            .padding(16)
        }
    }

    private func open(_ tool: ProblemTool) {
        switch tool {
        case .ppmHelper: AppRouter.shared.showPPMHelper = true
        }
    }
}
