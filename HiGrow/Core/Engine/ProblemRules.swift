import Foundation

/// The six signs in the "Ada masalah?" picker (D4).
enum ProblemSign: String, CaseIterable, Codable, Identifiable {
    case tidakTumbuh
    case daunKuning
    case layu
    case akarCoklat
    case kurusTinggi
    case lumut

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tidakTumbuh: return String(localized: "Tidak tumbuh")
        case .daunKuning: return String(localized: "Daun kuning")
        case .layu: return String(localized: "Layu")
        case .akarCoklat: return String(localized: "Akar coklat")
        case .kurusTinggi: return String(localized: "Kurus dan tinggi")
        case .lumut: return String(localized: "Lumut")
        }
    }
}

/// The tool a fix card points to.
enum ProblemTool: Equatable {
    /// The PPM helper (item 6.2).
    case ppmHelper

    var buttonTitle: String {
        switch self {
        case .ppmHelper: return String(localized: "Buka PPM helper")
        }
    }
}

/// One likely cause with its steps. Wording says "kemungkinan": a guess, not a sure diagnosis.
struct ProblemCause: Equatable {
    let id: String
    let title: String
    /// 1 to 3 steps, before the PPM lines are added.
    let steps: [String]
    let tool: ProblemTool?
    /// True when the cause is about nutrients, so a PPM reading matters.
    let usesPPM: Bool
}

/// What the fix card shows.
struct ProblemAdvice: Equatable {
    let sign: ProblemSign
    let cause: ProblemCause
    /// 1 to 3 steps. Step 1 is "Cek PPM dulu." when a nutrient cause has no PPM reading.
    let steps: [String]
    /// The next likely cause, shown when this one does not help.
    let nextCause: ProblemCause?
    let tool: ProblemTool?
}

/// Pure rules for the fix cards (D4). No UI, no storage.
/// The wording is a first draft: the team grower should review it (BUILD_GOAL, open items).
struct ProblemRules: Equatable {
    let sign: ProblemSign
    /// Grow day. Nil before Day 0 (for example at the end of the sprout check).
    let day: Int?
    /// The last PPM reading, if any.
    let lastPPM: Int?
    /// On how many earlier days the user already picked this sign. 0 = first time, 1 = the second
    /// cause, and so on. The last cause repeats when the list runs out.
    let earlierDays: Int
    /// The plan of the batch, to find the phase of `day`.
    let plan: GrowPlan

    init(sign: ProblemSign, day: Int?, lastPPM: Int?, earlierDays: Int = 0, plan: GrowPlan = .kangkung) {
        self.plan = plan
        self.sign = sign
        self.day = day
        self.lastPPM = lastPPM
        self.earlierDays = max(0, earlierDays)
    }

    private enum PPMState {
        /// No nutrient is used on this day (before Fase Tumbuh).
        case notUsed
        case missing
        case low
        case ok
        case high
    }

    /// Target ppm for the grow day. Nil before Fase Tumbuh.
    var targetPPM: Int? {
        guard let day, let phase = plan.phases.first(where: { $0.days.contains(day) }) else { return nil }
        return PPMTarget.forPhase(id: phase.id)?.ppm
    }

    private var ppmState: PPMState {
        guard let target = targetPPM else { return .notUsed }
        guard let lastPPM else { return .missing }
        if lastPPM < target - PPMCalculator.tolerance { return .low }
        if lastPPM > target + PPMCalculator.tolerance { return .high }
        return .ok
    }

    var advice: ProblemAdvice {
        let causes = rankedCauses
        let index = min(earlierDays, causes.count - 1)
        let cause = causes[index]
        let next = index + 1 < causes.count ? causes[index + 1] : nil
        return ProblemAdvice(sign: sign, cause: cause, steps: steps(for: cause), nextCause: next, tool: cause.tool)
    }

    // MARK: - Steps

    private func steps(for cause: ProblemCause) -> [String] {
        var steps = cause.steps
        if cause.usesPPM {
            switch ppmState {
            case .missing:
                steps.insert(String(localized: "Cek PPM dulu."), at: 0)
            case .low, .high:
                if let lastPPM, let target = targetPPM {
                    steps.insert(String(localized: "PPM terakhir \(lastPPM), target \(target)."), at: 0)
                }
            case .ok, .notUsed:
                break
            }
        }
        return Array(steps.prefix(3))
    }

    // MARK: - Causes, most likely first

    private var rankedCauses: [ProblemCause] {
        let state = ppmState
        switch sign {
        case .tidakTumbuh:
            return [Cause.benihBaru, Cause.rockwool]

        case .daunKuning:
            switch state {
            case .notUsed: return [Cause.kurangSinar, Cause.airKurang]
            case .high: return [Cause.nutrisiPekat, Cause.kurangSinar, Cause.nutrisiKurang]
            case .ok: return [Cause.kurangSinar, Cause.nutrisiKurang, Cause.nutrisiPekat]
            case .low, .missing: return [Cause.nutrisiKurang, Cause.kurangSinar, Cause.nutrisiPekat]
            }

        case .layu:
            switch state {
            case .notUsed: return [Cause.airKurang, Cause.panas]
            case .high: return [Cause.nutrisiPekat, Cause.airKurang, Cause.panas]
            default: return [Cause.airKurang, Cause.panas, Cause.nutrisiPekat]
            }

        case .akarCoklat:
            return [Cause.akarTerendam, Cause.airLama]

        case .kurusTinggi:
            switch state {
            case .low, .missing: return [Cause.nutrisiKurang, Cause.kurangSinar]
            case .notUsed: return [Cause.kurangSinar]
            default: return [Cause.kurangSinar, Cause.nutrisiKurang]
            }

        case .lumut:
            return [Cause.cahayaMasuk, Cause.airLama]
        }
    }

    private enum Cause {
        static let benihBaru = ProblemCause(
            id: "benihBaru",
            title: String(localized: "Benih kemungkinan sudah tua atau kurang baik."),
            steps: [String(localized: "Pakai benih baru."),
                    String(localized: "Pindahkan ke tempat yang lebih hangat.")],
            tool: nil, usesPPM: false)

        static let rockwool = ProblemCause(
            id: "rockwool",
            title: String(localized: "Rockwool kemungkinan terlalu kering atau terlalu basah."),
            steps: [String(localized: "Cek rockwool: lembap, tidak tergenang."),
                    String(localized: "Air hanya menyentuh dasar keranjang.")],
            tool: nil, usesPPM: false)

        static let kurangSinar = ProblemCause(
            id: "kurangSinar",
            title: String(localized: "Tanaman kemungkinan kurang sinar."),
            steps: [String(localized: "Pindahkan ke tempat terang, tapi tidak kena matahari langsung."),
                    String(localized: "Putar wadah supaya semua sisi kena cahaya.")],
            tool: nil, usesPPM: false)

        static let panas = ProblemCause(
            id: "panas",
            title: String(localized: "Tanaman kemungkinan kepanasan."),
            steps: [String(localized: "Pindahkan ke tempat teduh."),
                    String(localized: "Pastikan air di wadah tidak panas.")],
            tool: nil, usesPPM: false)

        static let airKurang = ProblemCause(
            id: "airKurang",
            title: String(localized: "Air di wadah kemungkinan kurang."),
            steps: [String(localized: "Cek tinggi air. Akar harus tetap kena air."),
                    String(localized: "Tambah air kalau kurang.")],
            tool: nil, usesPPM: false)

        static let nutrisiKurang = ProblemCause(
            id: "nutrisiKurang",
            title: String(localized: "Nutrisi kemungkinan kurang."),
            steps: [String(localized: "Tambah nutrisi A + B sesuai saran PPM helper."),
                    String(localized: "Aduk, lalu ukur lagi.")],
            tool: .ppmHelper, usesPPM: true)

        static let nutrisiPekat = ProblemCause(
            id: "nutrisiPekat",
            title: String(localized: "Nutrisi kemungkinan terlalu pekat."),
            steps: [String(localized: "Tambah air bersih sedikit demi sedikit."),
                    String(localized: "Aduk, lalu ukur lagi.")],
            tool: .ppmHelper, usesPPM: true)

        static let akarTerendam = ProblemCause(
            id: "akarTerendam",
            title: String(localized: "Akar kemungkinan terendam seluruhnya."),
            steps: [String(localized: "Turunkan air supaya ada jarak udara di bawah keranjang."),
                    String(localized: "Sebagian akar harus kena udara.")],
            tool: nil, usesPPM: false)

        static let airLama = ProblemCause(
            id: "airLama",
            title: String(localized: "Air nutrisi kemungkinan sudah lama."),
            steps: [String(localized: "Ganti air nutrisi dengan yang baru."),
                    String(localized: "Bilas wadah sebelum mengisi.")],
            tool: .ppmHelper, usesPPM: true)

        static let cahayaMasuk = ProblemCause(
            id: "cahayaMasuk",
            title: String(localized: "Wadah kemungkinan kena cahaya."),
            steps: [String(localized: "Tutup sisi wadah dari cahaya, misalnya dengan kain gelap."),
                    String(localized: "Bilas lumut dengan air bersih.")],
            tool: nil, usesPPM: false)
    }
}
