import SwiftData
import SwiftUI

/// Today-first home (D11). It builds the `GrowStore` and hands it to the views.
/// The date is read here and given to the store, so the store never reads the clock.
struct HomeView: View {
    /// First run after onboarding: open the shopping list.
    var openShoppingOnAppear = false

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var store: GrowStore?
    @State private var showPhaseList = false
    @State private var showSettings = false
    @State private var showSproutCheck = false
    @State private var showShopping = false
    @State private var showPPM = false
    @State private var showProblem = false
    @State private var showHarvest = false
    @State private var showStop = false
    /// Day on which "Belum" was tapped on the height card. The card comes back on the next day.
    @State private var heightCardHiddenDay: Int?
    private let router = AppRouter.shared
    @State private var permission = NotificationPermission()
    @State private var saveFailed = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                topBar

                if let store {
                    if store.batch?.status == .stopped {
                        StoppedGrowCard(store: store)
                    } else if store.engine != nil {
                        if permission.state == .denied {
                            AlertsOffNote()
                                .padding(12)
                                .background(Color.WarningSurfaceYellow)
                                .cornerRadius(12)
                        }
                        if store.batch?.status == .harvested, let card = store.harvestCard {
                            HarvestCardDisplay(card: card)
                            HarvestNextActions(store: store)
                        } else {
                            header(store)
                            harvestPrompt(store)
                            TodayView(store: store, onOpenPPM: { showPPM = true })
                            actions
                        }
                    } else if store.batch?.status == .preparing {
                        preparingState
                    } else {
                        startState(store)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
        .onAppear {
            if store == nil {
                store = GrowStore(
                    context: modelContext,
                    today: Date(),
                    calendar: .current,
                    alerts: AlertScheduler(),
                    alertHour: AlertSettings.hour(),
                    sproutAlerts: SproutAlertScheduler(),
                    problemAlerts: ProblemAlertScheduler()
                )
                if openShoppingOnAppear {
                    showShopping = true
                }
            }
            store?.today = Date()
            store?.rebookAlerts()
            Task { await permission.refresh() }
            openSproutCheckIfRequested()
        }
        .onChange(of: router.showSproutCheck) { _, _ in
            openSproutCheckIfRequested()
        }
        .onChange(of: router.showPPMHelper) { _, requested in
            guard requested else { return }
            router.showPPMHelper = false
            // Close the fix card first, then open the helper.
            let wasOpen = showProblem || showSproutCheck
            showProblem = false
            showSproutCheck = false
            DispatchQueue.main.asyncAfter(deadline: .now() + (wasOpen ? 0.6 : 0)) {
                showPPM = true
            }
        }
        .onChange(of: router.showProblemPicker) { _, requested in
            guard requested else { return }
            router.showProblemPicker = false
            showProblem = true
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store?.today = Date()
                store?.rebookAlerts()
                Task { await permission.refresh() }
            }
        }
        .sheet(isPresented: $showPhaseList) {
            if let store {
                PhaseListView(store: store)
                    .presentationDragIndicator(.visible)
            }
        }
        .sheet(isPresented: $showStop) {
            if let store {
                StopGrowView(store: store)
            }
        }
        .sheet(isPresented: $showHarvest) {
            if let store {
                HarvestFlowView(store: store)
            }
        }
        .sheet(isPresented: $showProblem) {
            if let store {
                ProblemFlowView(store: store)
            }
        }
        .sheet(isPresented: $showPPM) {
            if let store {
                PPMHelperView(store: store)
            }
        }
        .sheet(isPresented: $showShopping) {
            if let store {
                ShoppingListView(store: store, onComplete: {})
            }
        }
        .sheet(isPresented: $showSproutCheck) {
            if let store {
                SproutCheckView(store: store)
            }
        }
        .sheet(isPresented: $showSettings) {
            if let store {
                SettingsView(store: store, permission: permission)
            }
        }
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
    }

    private var topBar: some View {
        HStack {
            Link(destination: URL(string: "https://bluga404.github.io/HiGrow-C03/privacy-policy/")!) {
                Label("Privasi", systemImage: "hand.raised")
                    .font(.BodyMedium)
                    .foregroundColor(.NeutralPrimaryBlack)
            }
            .accessibilityLabel("Buka Kebijakan Privasi")
            Spacer()
            if let store, store.canStop {
                Menu {
                    Button("Berhenti tanam", role: .destructive) {
                        showStop = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 22))
                        .foregroundColor(.NeutralPrimaryBlack)
                }
                .accessibilityLabel("Menu")
                .padding(.trailing, 8)
            }
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 22))
                    .foregroundColor(.NeutralPrimaryBlack)
            }
            .accessibilityLabel("Pengaturan")
        }
        .padding(.top, 10)
    }

    private func header(_ store: GrowStore) -> some View {
        let day = store.dayNumber ?? 0
        return VStack(alignment: .leading, spacing: 8) {
            Text("Hari ke-\(day)")
                .font(.DisplayLarge)
                .foregroundColor(Color.BrandPrimaryGreen)

            if let phase = store.currentPhase {
                Text(phase.name)
                    .font(.BodyLargeSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
            }

            Text(harvestText(store))
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            GrowProgressBar(progress: progress(day, lastDay: store.plan.lastDay))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cardDisplay()
    }

    /// "Tinggi sudah 20-25 cm?" from day 21, "Waktunya panen" after day 28.
    @ViewBuilder
    private func harvestPrompt(_ store: GrowStore) -> some View {
        if let engine = store.engine, let status = store.batch?.status {
            let prompt = HarvestPrompt(engine: engine, status: status)
            let hidden = prompt == .askHeight && heightCardHiddenDay == engine.dayNumber
            if prompt != .none, !hidden {
                HarvestPromptCard(
                    prompt: prompt,
                    onYes: { showHarvest = true },
                    onNotYet: { heightCardHiddenDay = engine.dayNumber }
                )
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                showProblem = true
            } label: {
                Label("Ada masalah?", systemImage: "questionmark.circle")
                    .frame(maxWidth: .infinity)
            }
            .declineButton()

            Button("Lihat semua fase") {
                showPhaseList = true
            }
            .font(.BodyLargeSemibold)
            .foregroundColor(Color.BrandPrimaryGreen)
        }
    }

    private func startState(_ store: GrowStore) -> some View {
        VStack(spacing: 16) {
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
                .frame(height: 240)

            Text("Siap menanam kangkung?")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text(store.ownsAllTools(ToolCatalog.ids)
                 ? "Ketuk Mulai Tanam. HiGrow memandu kamu setiap hari."
                 : "Siapkan alat dan bahan dulu. Setelah semuanya Punya, kamu bisa mulai tanam.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)
                .multilineTextAlignment(.center)

            if permission.state == .undecided {
                Text("Kami kirim pengingat tiap pagi untuk tugas hari itu.")
                    .font(.BodySmall)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                    .multilineTextAlignment(.center)
            }

            if store.ownsAllTools(ToolCatalog.ids) {
                Button("Mulai Tanam") {
                    start(store)
                }
                .primaryButton()
            } else {
                Button("Siapkan Alat") {
                    showShopping = true
                }
                .primaryButton()
            }
        }
        .padding(.top, 24)
    }

    /// The dark rest: seeds sit in the dark for 24 hours, then the sprout check opens.
    private var preparingState: some View {
        VStack(spacing: 16) {
            Image("0_Mascot_HiGrow_add plant")
                .resizable()
                .scaledToFit()
                .frame(height: 240)

            Text("Benih di tempat gelap")
                .font(.HeadingMedium)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Biarkan benih 24 jam tanpa cahaya. Kami ingatkan saat waktunya cek kecambah.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)
                .multilineTextAlignment(.center)

            Button("Cek Kecambah") {
                showSproutCheck = true
            }
            .primaryButton()
        }
        .padding(.top, 24)
    }

    /// Opens the sprout check when a "Cek kecambahmu" alert was tapped. Only while preparing.
    private func openSproutCheckIfRequested() {
        guard router.showSproutCheck, store != nil else { return }
        router.showSproutCheck = false
        if store?.batch?.status == .preparing {
            showSproutCheck = true
        }
    }

    /// Starts the dark rest. The notification ask comes first, once, so the alert can be booked.
    /// A "no" changes nothing here. Day 0 is set later, by "Sudah muncul".
    private func start(_ store: GrowStore) {
        Task {
            await permission.requestIfNeeded()
            do {
                if store.batch == nil {
                    try store.startBatch()
                    store.bookFirstSproutCheck()
                }
            } catch {
                saveFailed = true
            }
        }
    }

    private func harvestText(_ store: GrowStore) -> String {
        guard let engine = store.engine else { return "" }
        if engine.isPastLastDay { return "Sudah lewat hari ke-28. Waktunya panen" }
        if engine.daysToHarvest == 0 { return "Waktunya panen" }
        return "\(engine.daysToHarvest) hari lagi panen"
    }

    private func progress(_ day: Int, lastDay: Int) -> Double {
        Double(min(max(day, 0), lastDay)) / Double(max(lastDay, 1))
    }
}

/// Thin green bar, same look as the old phase progress bar.
private struct GrowProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.NeutralDisabledBackground)
                    .frame(height: 10)

                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.BrandPrimaryGreen)
                    .frame(width: geometry.size.width * min(max(progress, 0), 1), height: 10)
                    .animation(.easeInOut(duration: 0.3), value: progress)
            }
        }
        .frame(height: 10)
        .accessibilityElement()
        .accessibilityLabel("Kemajuan tanam")
        .accessibilityValue("\(Int(progress * 100)) persen")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: HiGrowSchema.models, inMemory: true)
}
