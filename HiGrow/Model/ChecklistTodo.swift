//
//  ChecklistTodo.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import Foundation

struct ChecklistData {
    static let persiapanAlat: [checklistTodo] = [
        checklistTodo(imageName: "benih", title: "Benih Kangkung", desc: "Benih yang akan ditanam"),
        checklistTodo(imageName: "rockwool", title: "Media Tanam", desc: "Rockwool yang dipotong dadu 2x2 cm"),
        checklistTodo(imageName: "keranjangJaring", title: "Wadah Rockwool", desc: "Keranjang berlubang untuk sirkulasi udara"),
        checklistTodo(imageName: "wadahAir", title: "Wadah Air", desc: "Penampung air nutrisi di bawah keranjang"),
        checklistTodo(imageName: "wadahKecil", title: "Wadah Kecil", desc: "Wadah untuk merendam benih kangkung"),
        checklistTodo(imageName: "pinset", title: "Pinset", desc: "Untuk memindahkan benih kangkung ke lubang tanam rockwool"),
        checklistTodo(imageName: "gergajiKecil", title: "Gergaji Kecil/Pisau", desc: "Alat untuk memotong rockwool"),
        checklistTodo(imageName: "drop.fill", title: "Air Bersih", desc: "Air biasa (tanpa nutrisi) dengan pH netral (6.0 - 7.0)"),
        checklistTodo(imageName: "penggaris", title: "Penggaris", desc: "Untuk mengukur potongan rockwool"),
        checklistTodo(imageName: "abmix", title: "Nutrisi AB Mix", desc: "Nutrisi yang digunakan pada fase pertumbuhan"),
        checklistTodo(imageName: "TDSmeter", title: "TDS Meter", desc: "Untuk mengukur kadar nutrisi di dalam air"),
        checklistTodo(imageName: "pHmeter", title: "pH Meter", desc: "Alat untuk mengukur tingkat keasaman air")
    ]

    static let persiapanBenih: [checklistTodo] = [
        checklistTodo(desc: "Siapkan air bersih, wadah kecil, dan benih kangkung"),
        checklistTodo(desc: "Bilas benih kangkung sebanyak 2-3 kali"),
        checklistTodo(desc: "Setelahnya, benih perlu direndam selama 1 jam"),
        checklistTodo(title: "Buang benih yang mengapung", desc: "Jika ada benih yang mengapung, buang atau sisihkan karena kualitas benih tersebut kurang baik"),
        checklistTodo(imageName: "leaf.fill", title: "Potong Rockwool", desc: "Buat kotak kecil berukuran ±2 × 2 cm"),
        checklistTodo(imageName: "leaf.fill", title: "Basahi rockwool", desc: "Sampai lembap, tidak perlu sampai tergenang"),
        checklistTodo(imageName: "leaf.fill", title: "Tanam benih", desc: "Masukkan 9 benih ke satu petak rockwool menggunakan pinset atau alat bantu lain"),
        checklistTodo(imageName: "leaf.fill", title: "Simpan di tempat gelap", desc: "Biarkan selama 24 jam tanpa cahaya"),
        checklistTodo(imageName: "leaf.fill", desc: "Pastikan sprout (kecambah) sudah muncul, ditandai dengan pecahnya benih dan keluarnya tunas hijau kecil."),
    ]

    static let faseSemai: [checklistTodo] = [
        checklistTodo(desc: "Isi air biasa (tanpa nutrisi) ke dalam wadah air"),
        checklistTodo(desc: "Letakkan keranjang berisi benih ke atas baki plastik yang terisi air"),
        checklistTodo(desc: "Pastikan air hanya menyentuh bagian dasar keranjang (jangan sampai merendam seluruh bibit"),
        checklistTodo(desc: "Letakkan wadah di area yang terkena sinar matahari tidak langsung"),
        checklistTodo(desc: "Periksa rockwool hari ini. Jika mulai terlihat kering, semprot atau teteskan sedikit air agar tetap lembap."),
        checklistTodo(desc: "Siapkan TDS Meter, PH Meter, dan Nutrisi AB Mix untuk lanjut ke fase berikutnya")
    ]

    static let faseTumbuh: [checklistTodo] = [
        checklistTodo(desc: "Campurkan masing-masing 2.5 ml larutan A & B ke dalam 1 liter air bersih (pH 6–7). Gunakan TDS meter untuk memastikan hasilnya berada di rentang 450–550 PPM"),
        checklistTodo(desc: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut"),
        checklistTodo(desc: "Pastikan akar terendam air nutrisi, tetapi jangan menenggelamkan seluruh bagian bawah keranjang agar akar tetap bisa bernapas."),
        checklistTodo(desc: "Perhatikan ketersediaan air"),
        checklistTodo(desc: "Ketepatan nutrisi tetap di 500 ppm")
    ]

    static let faseRimbun: [checklistTodo] = [
        checklistTodo(desc: "Siapkan air nutrisi tahapan pertama dengan takaran 800 PPM; Campurkan air dengan 5 ml larutan A dan B, dengan toleransi 50 PPM"),
        checklistTodo(desc: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut"),
        checklistTodo(desc: "Air harus tetap mengenai akar dan ada jarak udara"),
        checklistTodo(desc: "Perhatikan ketersediaan air"),
        checklistTodo(desc: "Ketepatan nutrisi tetap di 800 ppm")
    ]

    static let fasePanen: [checklistTodo] = [
        checklistTodo(desc: "Siapkan air nutrisi tahapan pertama dengan takaran 1.200 PPM; Campurkan air dengan 7 ml larutan A dan B, dengan toleransi 50 PPM"),
        checklistTodo(desc: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut"),
        checklistTodo(desc: "Perhatikan ketersediaan air"),
        checklistTodo(desc: "Ketepatan nutrisi tetap di 1.200 ppm"),
        checklistTodo(desc: "Wadah bersih untuk menampung hasil panen kangkung segar"),
        checklistTodo(desc: "Kangkung berumur 21-25 hari setelah semai dengan tinggi optimal")
    ]
}
