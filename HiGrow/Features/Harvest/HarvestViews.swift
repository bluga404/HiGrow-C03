import PhotosUI
import SwiftUI

// MARK: - Home card

/// The harvest card on home: "Tinggi sudah 20-25 cm?" from day 21, "Waktunya panen" after day 28.
struct HarvestPromptCard: View {
    let prompt: HarvestPrompt
    var onYes: () -> Void
    var onNotYet: () -> Void

    var body: some View {
        switch prompt {
        case .none:
            EmptyView()
        case .askHeight:
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: "ruler")
                        .font(.system(size: 26))
                        .foregroundColor(Color.BrandPrimaryGreen)
                        .frame(width: 56, height: 56)
                        .background(Color.BrandSecondaryGreen)
                        .clipShape(Circle())
                        .accessibilityHidden(true)
                    Text("Tinggi sudah 20-25 cm?")
                        .font(.BodyLargeSemibold)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                }
                Text("Ukur dari pangkal batang dengan penggaris. Kalau sudah, kangkungmu siap dipanen.")
                    .font(.BodySmall)
                    .foregroundColor(Color.NeutralDisabledText)

                HStack(spacing: 8) {
                    Button("Ya", action: onYes)
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryWhite)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.BrandPrimaryGreen)
                        .cornerRadius(10)
                    Button("Belum", action: onNotYet)
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.NeutralDisabledBackground)
                        .cornerRadius(10)
                }
            }
            .padding(16)
            .cardDisplay()

        case .nudge:
            VStack(alignment: .leading, spacing: 12) {
                Label(HarvestPrompt.nudgeTitle, systemImage: "scissors")
                    .font(.BodyLargeSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                Text(HarvestPrompt.nudgeText)
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                Button("Panen sekarang", action: onYes)
                    .primaryButton()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.WarningSurfaceYellow)
            .cornerRadius(16)
        }
    }
}

// MARK: - Harvest screen

/// "Kartu Panen": date, days taken and an optional photo. Saves through `GrowStore`.
struct HarvestFlowView: View {
    let store: GrowStore
    @Environment(\.dismiss) private var dismiss

    @State private var pickerItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var saved: HarvestCard?
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let card = saved ?? store.harvestCard {
                        HarvestCardDisplay(card: card)
                        HarvestNextActions(store: store, onStarted: { dismiss() })
                    } else {
                        form
                    }
                }
                .padding(16)
            }
            .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
            .navigationTitle("Panen")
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

    private var form: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Kartu Panen")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            VStack(alignment: .leading, spacing: 4) {
                Text("Panen hari ke-\(max(0, store.dayNumber ?? 0))")
                    .font(.BodyLargeSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                Text(store.today.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "id_ID"))))
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralDisabledText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .cardDisplay()

            if let photoData, let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipped()
                    .cornerRadius(16)
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label(photoData == nil ? "Pilih foto (boleh dilewati)" : "Ganti foto", systemImage: "photo")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.BrandPrimaryGreen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.BrandSecondaryGreen)
                    .cornerRadius(12)
            }
            .onChange(of: pickerItem) { _, item in
                Task { await load(item) }
            }

            Button("Simpan Panen") {
                save()
            }
            .primaryButton()
        }
    }

    private func load(_ item: PhotosPickerItem?) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self) else { return }
        photoData = HarvestPhoto.prepare(data)
    }

    private func save() {
        do {
            saved = try store.harvest(photo: photoData)
        } catch {
            saveFailed = true
        }
    }
}

// MARK: - The small win

/// The saved harvest card: photo, days taken and date.
struct HarvestCardDisplay: View {
    let card: HarvestCard

    var body: some View {
        VStack(spacing: 12) {
            if let data = card.photo, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipped()
            } else {
                Image("mascot-panen")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .padding(.top, 16)
            }

            VStack(spacing: 4) {
                Text("Selamat, panen berhasil!")
                    .font(.HeadingMedium)
                    .foregroundColor(Color.BrandPrimaryGreen)
                    .multilineTextAlignment(.center)
                Text("Hari ke-\(card.daysTaken)")
                    .font(.BodyLargeSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                Text(card.at.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "id_ID"))))
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralDisabledText)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Color.SurfacePrimaryWhite)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

/// "Tanam baru": a new grow with the normal plan, starting at Persiapan Benih. It opens the shopping
/// list only when the saved tool rows are not all "Punya".
struct TanamBaruButton: View {
    let store: GrowStore
    var isPrimary = true
    /// Called after the new batch started, so the screen can close.
    var onStarted: () -> Void = {}

    @State private var showShopping = false
    @State private var saveFailed = false

    var body: some View {
        Group {
            if isPrimary {
                Button("Tanam baru", action: tap).primaryButton()
            } else {
                Button("Tanam baru", action: tap).declineButton()
            }
        }
        .sheet(isPresented: $showShopping) {
            ShoppingListView(store: store, onComplete: { begin() })
        }
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
    }

    private func tap() {
        if store.ownsAllTools(ToolCatalog.ids) {
            begin()
        } else {
            showShopping = true
        }
    }

    private func begin() {
        do {
            try store.startNewGrow()
            onStarted()
        } catch {
            saveFailed = true
        }
    }
}

/// "Panen lagi" and "Tanam baru" (B5, D5). Shown under the saved harvest card.
/// "Panen lagi" is offered twice at most. The third time only "Tanam baru" shows.
struct HarvestNextActions: View {
    let store: GrowStore
    /// Called after a new batch started, so the screen can close.
    var onStarted: () -> Void = {}

    @State private var saveFailed = false

    var body: some View {
        VStack(spacing: 12) {
            if store.canRegrow {
                Button("Panen lagi") {
                    regrow()
                }
                .primaryButton()

                Text("Potong batang 3-5 cm di atas rockwool. Panen berikutnya sekitar 14 hari lagi.")
                    .font(.BodySmall)
                    .foregroundColor(Color.NeutralDisabledText)
                    .multilineTextAlignment(.center)
            } else {
                Text("Kangkung sudah dipanen ulang dua kali dan mulai lemah. Waktunya tanam baru.")
                    .font(.BodySmall)
                    .foregroundColor(Color.NeutralDisabledText)
                    .multilineTextAlignment(.center)
            }

            TanamBaruButton(store: store, isPrimary: !store.canRegrow, onStarted: onStarted)
        }
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
    }

    private func regrow() {
        do {
            if try store.startRegrow() != nil {
                onStarted()
            }
        } catch {
            saveFailed = true
        }
    }
}
