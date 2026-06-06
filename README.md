<!-- ABOUT THE PROJECT -->
# Challenge 03 - HiGrow

## Built With

* [![Swift][Swift]][Swift-url]
* [![XCode][XCode]][XCode-url]

<!-- GETTING STARTED -->
## Branching

Branch utama yang digunakan dalam repositori ini adalah `main` dan `development`.

* `main` sebagai branch final untuk production
* `development` sebagai branch final untuk testing sebelum dipindahkan ke `main`

### Branch Naming

Gunakan format berikut untuk membuat branch baru, gunakan format lowercase.

```text
feature/<nama-fitur>
bugfix/<nama-bug>
design/<nama-design>
````

Contoh,

```text
feature/phase-notification
bugfix/notification-permission
design/hifid-splash-onboarding
````

### Branch Workflow

1 | Buat branch baru.

```bash
git checkout -b feature/nama-fitur
```

2 | Commit dan push perubahan ke branch yang dibuat.

```bash
git add .
git commit -m "Add feature name"
git push origin feature/nama-fitur
```

Gunakan pesan commit yang singkat dan jelas.

Contoh:

```text
Add splash and onboarding screen from hi-fid
Update model data in folder Model/PhaseModel
Fix bug in splash screen 
```

3 | Buat Pull Request ke `development`.

Jangan merge sepihak. Selalu merge sesudah melakukan diskusi dengan anggota tim.
```text
feature/nama-fitur → development
```

<!-- CONTACT -->
## Contact (Email/Github)
* Aulia - @RzkyAul30
* Jon - jonathanlimanza@gmail.com
* Sarmida - sarmidaulisinaga@gmail.com
* Walker - walkervalentinussimanjuntak@gmail.com
* Yusuf - yusufdwikurniawan01@gmail.com


<!-- Shields.io badges. You can a comprehensive list with many more badges at: https://github.com/inttter/md-badges -->
[Swift]: https://img.shields.io/badge/swift-F54A2A?style=for-the-badge&logo=swift&logoColor=white
[Swift-url]: https://www.swift.org
[XCode]: https://img.shields.io/badge/Xcode-007ACC?style=for-the-badge&logo=Xcode&logoColor=white
[XCode-url]: https://developer.apple.com/xcode/