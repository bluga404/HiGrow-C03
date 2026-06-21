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
        checklistTodo(desc: "Buang benih yang mengapung"),
        checklistTodo(imageName: "leaf.fill", desc: "Bagi rockwool menjadi kotak-kotak kecil berukuran +-2x2 cm, Cukup iris hingga setengah kedalaman rockwool. Jangan ditekan sampai dasar agar lempengan tetap menyatu dan tidak patah/putus."),
        checklistTodo(imageName: "leaf.fill", desc: "Basahi rockwool (jangan sampai banjir)"),
        checklistTodo(imageName: "leaf.fill", desc: "Menggunakan pinset, masukkan 9 benih ke dalam satu petak rockwool"),
        checklistTodo(imageName: "leaf.fill", desc: "Diamkan di tempat gelap tanpa cahaya selama 24 jam"),
        checklistTodo(desc: "Pastikan kemunculan sprout, ditandai dengan pecahnya benih dan mengeluarkan kecambah"),
    ]

    static let faseSemai: [checklistTodo] = [
        checklistTodo(desc: "Isi air biasa (tanpa nutrisi) ke dalam wadah plastik"),
        checklistTodo(desc: "Letakkan keranjang berisi benih ke atas baki plastik yang terisi air"),
        checklistTodo(desc: "Pastikan air hanya mengenai bagian dasar keranjang, jika melebihi batas keranjang, kurangi airnya"),
        checklistTodo(desc: "Letakkan keranjang berisi bibit di tempat yang terkena sinar matahari tidak langsung"),
        checklistTodo(desc: "Jaga kelembapan media tanam (rockwool), usahakan agar media tanam selalu basah dan tidak kering"),
        checklistTodo(desc: "Siapkan TDS Meter, PH Meter, dan Nutrisi AB Mix untuk lanjut ke fase berikutnya")
    ]

    static let faseTumbuh: [checklistTodo] = [
        checklistTodo(desc: "Siapkan air nutrisi tahapan pertama dengan takaran 500 PPM; Campurkan air dengan 2.5 ml larutan A dan B, dengan toleransi 50 PPM (bisa cek menggunakan tds meter untuk akurasi)"),
        checklistTodo(desc: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut"),
        checklistTodo(desc: "Air harus tetap mengenai akar dan ada jarak udara"),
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
