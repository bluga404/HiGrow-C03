import Foundation

/// The whole grow plan: ordered phases, each with its tasks. Plain data, no UI.
/// Text was moved as-is from `ChecklistData` (old phase views).
struct GrowPlan: Equatable {
    let id: String
    let phases: [PlanPhase]

    var tasks: [PlanTask] { phases.flatMap(\.tasks) }

    /// Days of the grow itself, Day 0 to Day 28.
    static let growDays = 0...28
}

extension GrowPlan {
    static let kangkung = GrowPlan(
        id: "kangkung",
        phases: [
            // Before Day 0
            PlanPhase(id: "persiapanAlat", name: "Persiapan Alat", days: -2 ... -2, tasks: [
                PlanTask(id: "alat.setup.benih", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Benih Kangkung"),
                         text: String(localized: "Benih yang akan ditanam")),
                PlanTask(id: "alat.setup.rockwool", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Media Tanam"),
                         text: String(localized: "Rockwool yang dipotong dadu 2x2 cm")),
                PlanTask(id: "alat.setup.keranjang", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Wadah Rockwool"),
                         text: String(localized: "Keranjang berlubang untuk sirkulasi udara")),
                PlanTask(id: "alat.setup.wadah-air", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Wadah Air"),
                         text: String(localized: "Penampung air nutrisi di bawah keranjang")),
                PlanTask(id: "alat.setup.wadah-kecil", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Wadah Kecil"),
                         text: String(localized: "Wadah untuk merendam benih kangkung")),
                PlanTask(id: "alat.setup.pinset", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Pinset"),
                         text: String(localized: "Untuk memindahkan benih kangkung ke lubang tanam rockwool")),
                PlanTask(id: "alat.setup.gergaji", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Gergaji Kecil/Pisau"),
                         text: String(localized: "Alat untuk memotong rockwool")),
                PlanTask(id: "alat.setup.air-bersih", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Air Bersih"),
                         text: String(localized: "Air biasa (tanpa nutrisi) dengan pH netral (6.0 - 7.0)")),
                PlanTask(id: "alat.setup.penggaris", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Penggaris"),
                         text: String(localized: "Untuk mengukur potongan rockwool")),
                PlanTask(id: "alat.setup.abmix", kind: .setup, days: -2 ... -2,
                         title: String(localized: "Nutrisi AB Mix"),
                         text: String(localized: "Nutrisi yang digunakan pada fase pertumbuhan")),
                PlanTask(id: "alat.setup.tds", kind: .setup, days: -2 ... -2,
                         title: String(localized: "TDS Meter"),
                         text: String(localized: "Untuk mengukur kadar nutrisi di dalam air")),
                PlanTask(id: "alat.setup.ph", kind: .setup, days: -2 ... -2,
                         title: String(localized: "pH Meter"),
                         text: String(localized: "Alat untuk mengukur tingkat keasaman air"))
            ]),

            // Before Day 0
            PlanPhase(id: "persiapanBenih", name: "Persiapan Benih", days: -1 ... -1, tasks: [
                PlanTask(id: "benih.setup.siapkan", kind: .setup, days: -1 ... -1,
                         text: String(localized: "Siapkan air bersih, wadah kecil, dan benih kangkung")),
                PlanTask(id: "benih.setup.bilas", kind: .setup, days: -1 ... -1,
                         text: String(localized: "Bilas benih kangkung sebanyak 2-3 kali")),
                PlanTask(id: "benih.setup.rendam", kind: .setup, days: -1 ... -1,
                         text: String(localized: "Setelahnya, benih perlu direndam selama 1 jam")),
                PlanTask(id: "benih.setup.buang-apung", kind: .setup, days: -1 ... -1,
                         title: String(localized: "Buang benih yang mengapung"),
                         text: String(localized: "Jika ada benih yang mengapung, buang atau sisihkan karena kualitas benih tersebut kurang baik")),
                PlanTask(id: "benih.setup.potong-rockwool", kind: .setup, days: -1 ... -1,
                         title: String(localized: "Potong Rockwool"),
                         text: String(localized: "Buat kotak kecil berukuran ±2 × 2 cm")),
                PlanTask(id: "benih.setup.basahi-rockwool", kind: .setup, days: -1 ... -1,
                         title: String(localized: "Basahi rockwool"),
                         text: String(localized: "Sampai lembap, tidak perlu sampai tergenang")),
                PlanTask(id: "benih.setup.tanam-benih", kind: .setup, days: -1 ... -1,
                         title: String(localized: "Tanam benih"),
                         text: String(localized: "Masukkan 9 benih ke satu petak rockwool menggunakan pinset atau alat bantu lain")),
                PlanTask(id: "benih.setup.tempat-gelap", kind: .setup, days: -1 ... -1,
                         title: String(localized: "Simpan di tempat gelap"),
                         text: String(localized: "Biarkan selama 24 jam tanpa cahaya")),
                PlanTask(id: "benih.setup.cek-sprout", kind: .setup, days: -1 ... -1,
                         text: String(localized: "Pastikan sprout (kecambah) sudah muncul, ditandai dengan pecahnya benih dan keluarnya tunas hijau kecil."))
            ]),

            // Fase Semai: Day 0 to 7
            PlanPhase(id: "semai", name: "Fase Semai", days: 0 ... 7, tasks: [
                PlanTask(id: "semai.setup.isi-air", kind: .setup, days: 0 ... 0,
                         text: String(localized: "Isi air biasa (tanpa nutrisi) ke dalam wadah air")),
                PlanTask(id: "semai.setup.letakkan-keranjang", kind: .setup, days: 0 ... 0,
                         text: String(localized: "Letakkan keranjang berisi benih ke atas baki plastik yang terisi air")),
                PlanTask(id: "semai.setup.tinggi-air", kind: .setup, days: 0 ... 0,
                         text: String(localized: "Pastikan air hanya menyentuh bagian dasar keranjang (jangan sampai merendam seluruh bibit")),
                PlanTask(id: "semai.setup.sinar", kind: .setup, days: 0 ... 0,
                         text: String(localized: "Letakkan wadah di area yang terkena sinar matahari tidak langsung")),
                PlanTask(id: "semai.daily.cek-rockwool", kind: .daily, days: 1 ... 7,
                         text: String(localized: "Periksa rockwool hari ini. Jika mulai terlihat kering, semprot atau teteskan sedikit air agar tetap lembap.")),
                PlanTask(id: "semai.setup.siapkan-nutrisi", kind: .setup, days: 7 ... 7,
                         text: String(localized: "Siapkan TDS Meter, PH Meter, dan Nutrisi AB Mix untuk lanjut ke fase berikutnya"))
            ]),

            // Fase Tumbuh: Day 8 to 14
            PlanPhase(id: "tumbuh", name: "Fase Tumbuh", days: 8 ... 14, tasks: [
                PlanTask(id: "tumbuh.setup.mix", kind: .setup, days: 8 ... 8,
                         text: String(localized: "Campurkan masing-masing 2.5 ml larutan A & B ke dalam 1 liter air bersih (pH 6–7). Gunakan TDS meter untuk memastikan hasilnya berada di rentang 450–550 PPM")),
                PlanTask(id: "tumbuh.setup.ganti-air", kind: .setup, days: 8 ... 8,
                         text: String(localized: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut")),
                PlanTask(id: "tumbuh.setup.akar", kind: .setup, days: 8 ... 8,
                         text: String(localized: "Pastikan akar terendam air nutrisi, tetapi jangan menenggelamkan seluruh bagian bawah keranjang agar akar tetap bisa bernapas.")),
                PlanTask(id: "tumbuh.daily.ketersediaan-air", kind: .daily, days: 9 ... 14,
                         text: String(localized: "Perhatikan ketersediaan air")),
                PlanTask(id: "tumbuh.daily.nutrisi", kind: .daily, days: 9 ... 14,
                         text: String(localized: "Ketepatan nutrisi tetap di 500 ppm"))
            ]),

            // Fase Rimbun: Day 15 to 21
            PlanPhase(id: "rimbun", name: "Fase Rimbun", days: 15 ... 21, tasks: [
                PlanTask(id: "rimbun.setup.mix", kind: .setup, days: 15 ... 15,
                         text: String(localized: "Siapkan air nutrisi tahapan pertama dengan takaran 800 PPM; Campurkan air dengan 5 ml larutan A dan B, dengan toleransi 50 PPM")),
                PlanTask(id: "rimbun.setup.ganti-air", kind: .setup, days: 15 ... 15,
                         text: String(localized: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut")),
                PlanTask(id: "rimbun.setup.akar", kind: .setup, days: 15 ... 15,
                         text: String(localized: "Air harus tetap mengenai akar dan ada jarak udara")),
                PlanTask(id: "rimbun.daily.ketersediaan-air", kind: .daily, days: 16 ... 21,
                         text: String(localized: "Perhatikan ketersediaan air")),
                PlanTask(id: "rimbun.daily.nutrisi", kind: .daily, days: 16 ... 21,
                         text: String(localized: "Ketepatan nutrisi tetap di 800 ppm"))
            ]),

            // Fase Panen: Day 22 to 28
            PlanPhase(id: "panen", name: "Fase Panen", days: 22 ... 28, tasks: [
                PlanTask(id: "panen.setup.mix", kind: .setup, days: 22 ... 22,
                         text: String(localized: "Siapkan air nutrisi tahapan pertama dengan takaran 1.200 PPM; Campurkan air dengan 7 ml larutan A dan B, dengan toleransi 50 PPM")),
                PlanTask(id: "panen.setup.ganti-air", kind: .setup, days: 22 ... 22,
                         text: String(localized: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut")),
                PlanTask(id: "panen.setup.ketersediaan-air", kind: .setup, days: 22 ... 22,
                         text: String(localized: "Perhatikan ketersediaan air")),
                PlanTask(id: "panen.daily.nutrisi", kind: .daily, days: 23 ... 27,
                         text: String(localized: "Ketepatan nutrisi tetap di 1.200 ppm")),
                PlanTask(id: "panen.daily.wadah-panen", kind: .daily, days: 28 ... 28,
                         text: String(localized: "Wadah bersih untuk menampung hasil panen kangkung segar")),
                PlanTask(id: "panen.daily.umur-panen", kind: .daily, days: 28 ... 28,
                         text: String(localized: "Kangkung berumur 21-25 hari setelah semai dengan tinggi optimal"))
            ])
        ]
    )
}
