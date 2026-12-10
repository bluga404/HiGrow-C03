import SwiftUI

/// "Cek kecambahmu": shown after the 24-hour dark rest. Shows data from `GrowStore`
/// and sends the answers back to it.
struct SproutCheckView: View {
    let store: GrowStore
    @Environment(\.dismiss) private var dismiss

    private enum Step: Equatable {
        case ask
        case pickDate
        case askAgain
        case notGrowing
    }

    @State private var step: Step = .ask
    @State private var dayZeroDate: Date
    @State private var saveFailed = false

    init(store: GrowStore) {
        self.store = store
        _dayZeroDate = State(initialValue: store.today)
        // The third "Belum" already happened: show the fix path again.
        _step = State(initialValue: store.notYetCount >= SproutAlert.maxNotYet ? .notGrowing : .ask)
    }

    var body: some View {
        VStack(spacing: 24) {
            switch step {
            case .ask: ask
            case .pickDate: pickDate
            case .askAgain: askAgain
            case .notGrowing: SproutNotGrowingView(onClose: { dismiss() })
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
    }

    // MARK: - Steps

    private var ask: some View {
        VStack(spacing: 16) {
            Spacer()
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
                .frame(height: 200)

            Text("Cek Kecambahmu")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Sudah 24 jam di tempat gelap. Apakah kecambah sudah muncul? Tandanya benih pecah dan keluar tunas hijau kecil.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
            Spacer()

            Button("Sudah muncul") {
                step = .pickDate
            }
            .primaryButton()

            Button("Belum") {
                answerNotYet()
            }
            .declineButton()
        }
    }

    private var pickDate: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("Kapan kecambah muncul?")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Tanggal ini jadi Hari ke-0. Ubah kalau kamu melihatnya lebih awal.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)

            DatePicker("Hari ke-0", selection: $dayZeroDate, in: ...store.today, displayedComponents: .date)
                .datePickerStyle(.graphical)
            Spacer()

            Button("Mulai Fase Semai") {
                answerSprouted()
            }
            .primaryButton()
        }
    }

    private var askAgain: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("Belum muncul? Tidak apa-apa.")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)
                .multilineTextAlignment(.center)

            Text("Kangkung bisa butuh 1 sampai 3 hari. Kami ingatkan lagi 24 jam lagi. Ini cek ke-\(store.notYetCount) dari \(SproutAlert.maxNotYet).")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
            Spacer()

            Button("Oke") {
                dismiss()
            }
            .primaryButton()
        }
    }

    // MARK: - Taps

    private func answerSprouted() {
        do {
            try store.answerSproutCheck(.sprouted, dayZero: dayZeroDate)
            dismiss()
        } catch {
            saveFailed = true
        }
    }

    private func answerNotYet() {
        do {
            switch try store.answerSproutCheck(.notYet) {
            case .notGrowing: step = .notGrowing
            default: step = .askAgain
            }
        } catch {
            saveFailed = true
        }
    }
}

/// "Tidak tumbuh": simple fix steps until the fix cards are built.
struct SproutNotGrowingView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Text("Tidak tumbuh")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Benihmu belum berkecambah setelah 3 kali cek. Coba langkah ini:")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)

            VStack(alignment: .leading, spacing: 12) {
                step(1, "Pakai benih baru.")
                step(2, "Pindahkan ke tempat yang lebih hangat.")
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardDisplay()
            Spacer()

            Button("Tutup", action: onClose)
                .primaryButton()
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.SurfacePrimaryWhite)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color.BrandPrimaryGreen))
            Text(text)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
    }
}
