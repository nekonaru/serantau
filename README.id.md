<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/serantau-mark-dark.png" />
    <img src="assets/serantau-mark.png" alt="Logo Serantau" width="200" />
  </picture>
  <h1>Serantau: Kurir Nusantara</h1>
  <p><b>Antar paket keliling Indonesia dalam endless runner tiga jalur dengan tumpukan paket,<br/>
  bonus pengantaran, serta waktu dan cuaca yang berganti. Sepenuhnya offline.</b></p>

  <a href="https://github.com/nekonaru/serantau/releases"><img src="https://img.shields.io/github/v/release/nekonaru/serantau?style=flat-square&color=blue" alt="Rilis" /></a>
  <a href="https://github.com/nekonaru/serantau/actions/workflows/ci.yml"><img src="https://github.com/nekonaru/serantau/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Godot-4.7.2-478CBF?style=flat-square&logo=godotengine&logoColor=white" alt="Godot" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/Lisensi-MIT-green?style=flat-square" alt="Lisensi" />
  <img src="https://img.shields.io/badge/Status-Aktif-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

[English](README.md) | **Bahasa Indonesia**

> [!NOTE]
> Serantau dibagikan sebagai APK sideload, jadi Android akan meminta izin memasang dari sumber yang tidak dikenal. Gamenya sendiri sepenuhnya offline: tanpa akun, server, iklan, dan pembelian dalam aplikasi.

---

## Daftar Isi

- [Tentang](#tentang)
- [Tangkapan Layar](#tangkapan-layar)
- [Fitur](#fitur)
- [Persyaratan](#persyaratan)
- [Instalasi](#instalasi)
- [Penggunaan](#penggunaan)
- [Struktur Proyek](#struktur-proyek)
- [Pengembangan](#pengembangan)
- [Pengujian](#pengujian)
- [Keamanan](#keamanan)
- [Integrasi Berkelanjutan](#integrasi-berkelanjutan)
- [FAQ](#faq)
- [Penulis](#penulis)
- [Penafian](#penafian)
- [Lisensi](#lisensi)

---

## Tentang

**Serantau** adalah endless runner portrait tentang kurir yang motornya mogok pada hari pertama bekerja. Kamu berlari di tiga jalur, menumpuk paket di punggung, menghindari gerobak, peti, dan penghalang jalan, lalu melempar bawaanmu ke rumah di sisi jalan. Tumpukan yang lebih besar membayar lebih banyak, tetapi gerakmu juga melambat. Lari melintasi Bukittinggi, Jakarta, Surabaya, Yogyakarta, Bandung, Semarang, Palembang, Makassar, Bali, Lombok, Medan, Solo, dan Pontianak di bawah langit yang berubah, dari kabut pagi sampai malam berbadai, dengan uang hasil antaran tersimpan di dompet lokal untuk kosmetik dan koleksi makanan daerah.

> _"Tiga jalur. Tumpuk paket. Antar sampai tujuan."_

---

## Tangkap Layar

<img src="assets/screenshots/menu.png" alt="Menu utama" width="240" /> <img src="assets/screenshots/gameplay.png" alt="Gameplay" width="240" /> <img src="assets/screenshots/shop.png" alt="Toko" width="240" />

Menu utama, gameplay dengan rumah tujuan di kiri, dan toko kosmetik.

---

## Fitur

### Berlari

| Fitur | Keterangan |
|---------|-------------|
| **Runner tiga jalur** | Geser atau pakai tombol untuk pindah jalur, lompat melewati rintangan rendah, dan meluncur di bawah rintangan tinggi |
| **Pengejaran pembuka** | Satpam depo dan anjing mengejarmu selama 120 m pertama, lalu kembali setiap 1500 m. Tabrakan selama pengejaran berarti tertangkap kecuali jas hujan atau papan menyelamatkanmu |
| **Papan Kurir** | Papan yang dibawa setiap lari pecah pada satu tabrakan dan bukan mengakhiri lari, atau keluarkan lebih awal dengan tombol Papan, ketuk dua kali, Q, atau gamepad Y untuk perlindungan 4 detik. Kumpulkan 25 paket untuk mengisi ulangnya |
| **Pola rintangan terperiksa** | Setiap pola menyisakan jalan yang sah dan mengatur jarak baris menurut kecepatan saat ini, sehingga lari tetap adil pada 18 m/detik. Setelah 3000 m, pool yang lebih sulit namun tetap dapat diselesaikan mengambil alih |
| **Kenaikan kecepatan** | Kecepatan naik dari 8 m/detik sampai 18 m/detik setiap 200 m, dengan mulai lagi seketika setelah tabrakan |
| **Rasa kecepatan** | Garis kecepatan, tendangan kamera near miss, animasi tersandung setelah selamat, nada pickup mengikuti streak, musik yang naik mengikuti kecepatan, dan bacaan km/jam |

### Pengantaran

| Fitur | Keterangan |
|---------|-------------|
| **Tumpukan paket** | Bawa sampai 10 paket. Tumpukan 4 atau lebih membayar x1,5 dan tumpukan 7 atau lebih membayar x2, tetapi tumpukan berat membuat pindah jalur lebih lambat |
| **Pola paket berbentuk** | Kelompok lurus, zigzag, diagonal, dan busur lompatan memandu pindah jalur dan lompatan |
| **Pengantaran ke rumah** | Rumah muncul dengan panah dan jalur yang menyala. Capai jalur terluar, lalu geser ke luar untuk melempar bawaanmu. Pesanan khusus meminta 4 sampai 7 paket dan membayar bonus |
| **Meleset tetap aman** | Jika rumah terlewat, paket tetap di punggungmu untuk rumah berikutnya, sedangkan rupiah yang sudah terantar tetap masuk dompet |

### Power-up

| Fitur | Keterangan |
|---------|-------------|
| **Ojek Tumpangan** | Melaju menembus rintangan, kebal selama 6 detik |
| **Jas Hujan** | Perisai jas hujan yang menahan satu tabrakan |
| **Magnet Paket** | Menarik paket dari ketiga jalur selama 8 detik |
| **Drone Kurir** | Terbang melewati semua rintangan selama 4 detik, mengumpulkan baris paket udara |
| **Sepatu Lari** | Melompat lebih tinggi dan lebih lama selama 6 detik |
| **Paket Misteri** | Hadiah kejutan: rupiah, kunci, atau power-up acak |

### Daerah, Waktu, dan Cuaca

| Fitur | Keterangan |
|---------|-------------|
| **Tiga belas daerah** | Bukittinggi dengan Jam Gadang, Jakarta dengan Monas, Surabaya dengan Jembatan Suramadu, Yogyakarta dengan monumen Tugu, Bandung dengan Gedung Sate, Semarang dengan Lawang Sewu, Palembang dengan Jembatan Ampera, Makassar dengan Benteng Rotterdam, Bali dengan gerbang pura belah dua, Lombok dengan Gunung Rinjani, Medan dengan Istana Maimun, Solo dengan Keraton, dan Pontianak dengan monumen khatulistiwa, berganti setiap 500 m melalui gapura bernama |
| **Kontainer yang bisa dinaiki** | Naiki ramp kontainer atau lompat ke atapnya, berlari di atasnya mengumpulkan paket, lalu turun dari ujung belakang |
| **Truk bergerak** | Truk kontainer dari arah berlawanan melaju ke arahmu dengan peringatan klakson. Pindah jalur atau lewat di sisinya untuk near miss |
| **Gerbong barang berpasangan** | Dua gerbong yang bisa dinaiki dalam satu jalur dengan celah kecil, sehingga kamu dapat terus berlari dari atap ke atap |
| **Siklus siang** | Pagi, siang, sore, dan malam berganti setiap 400 m. Sore membayar x1,25, malam mempersingkat jarak pandang |
| **Siklus cuaca** | Cerah, hujan, dan badai datang dengan peringatan 3 detik dan membayar x1, x1,5, dan x2. Angin tidak pernah mendorongmu menuju tabrakan |

### Progres

| Fitur | Keterangan |
|---------|-------------|
| **Toko kurir** | Belanjakan rupiah hasil antaran untuk seragam, tas, topi, dan kulit papan kosmetik, dengan filter Semua, Kurir, Papan, Gaya, dan Upgrade |
| **Daftar kurir** | Buka Rio, Nadia, Bima, dan Sari dengan rambut, penutup kepala, kulit, dan aksen berbeda. Setiap kurir bermain sama |
| **Peningkatan permanen** | Naikkan Magnet, Drone Kurir, Sepatu Lari, Ojek Tumpangan, dan pengisian papan sampai level 5 |
| **Pengganda skor** | Setiap misi selesai menaikkan pengganda skor permanenmu 0,1, sampai x5 |
| **Koleksi makanan** | Setiap daerah menyembunyikan satu paket spesial, dan kartunya mencatat jarak terbaikmu di sana. Kumpulkan sekali untuk membuka keripik sanjai, kerak telor, rawon, gudeg, batagor, lumpia, pempek, coto makassar, sate lilit, ayam taliwang, bika ambon, timlo solo, atau choi pan selamanya |
| **Misi Kurir** | Tiga misi bergilir membayar rupiah dan kunci, dan satu dapat diganti per hari. Kunci menghidupkanmu sekali per lari dari layar selesai |
| **Tur Nusantara** | Tantangan mingguan berputar ke setiap daerah dari layar misi, dengan skor terbaik mingguanmu tersimpan di perangkat ini dan satu kunci untuk setiap rekor baru |
| **Simpanan lokal** | Dompet, kunci, rekor, kosmetik, koleksi, misi, dan pengaturan tersimpan di perangkatmu dengan cadangan otomatis simpanan sebelumnya. Tanpa akun dan tanpa internet |
| **Lencana** | Delapan lencana seumur hidup dari total simpananmu, dari lari pertama sampai semua oleh-oleh daerah dan semua daerah |

---

## Persyaratan

| Dependensi | Versi Minimum | Catatan |
|------------|-----------------|-------|
| **Godot** | 4.7.2 | Hanya perlu untuk build atau pengujian dari sumber |
| **JDK** | 17 | Hanya perlu untuk export Android dari sumber |
| **Android SDK** | Build-tools 35.0.1, Platform 35 | Hanya perlu untuk export Android dari sumber |
| **Perangkat Android** | Android 7.0 (API 24) | Perlu untuk menjalankan APK |
| **Windows** | 10 (64-bit) | Hanya perlu untuk menjalankan build desktop |

> [!TIP]
> Jika kamu hanya ingin bermain, kamu tidak perlu Godot, JDK, atau Android SDK. Unduh APK dari halaman [Rilis](https://github.com/nekonaru/serantau/releases) saja.

### Belum pernah memakai terminal? Mulai di sini

<details>
<summary><b>Cara membuka terminal di Windows</b></summary>

1. Tekan tombol **Windows**, ketik `PowerShell`, lalu tekan **Enter**
2. Jendela biru terbuka. Di situlah kamu mengetik perintah
3. Setiap perintah `godot ...` atau `git ...` dalam panduan ini diketik di jendela itu, lalu tekan **Enter**

</details>

---

## Instalasi

### Opsi A: Unduh APK (paling mudah)

1. Buka halaman [Rilis](https://github.com/nekonaru/serantau/releases)
2. Unduh `serantau-android-arm64-v8a.apk` untuk sebagian besar HP modern, `serantau-android-armeabi-v7a.apk` untuk HP 32-bit yang lebih lama, atau `serantau-windows.exe` untuk Windows
3. Di Android, buka file itu dan izinkan pemasangan dari sumber yang tidak dikenal bila diminta
4. Ketuk **MAIN** dan baca panel cara bermain singkat pada lari pertamamu

> [!IMPORTANT]
> Serantau tidak meminta izin internet, akun, kamera, atau penyimpanan. Getaran hanya dipakai untuk umpan balik haptik opsional dan bisa dimatikan di Pengaturan.

### Opsi B: Build dari sumber (untuk pengembangan / untuk membaca atau mengubah kode)

#### 1. Ambil kode proyek

<details>
<summary><b>Saya sudah memasang Git</b></summary>

```bash
git clone https://github.com/nekonaru/serantau.git
cd serantau
```

</details>

<details>
<summary><b>Saya belum memasang Git</b></summary>

1. Buka halaman repositori di GitHub
2. Klik tombol hijau **`Code`**, pilih **`Download ZIP`**
3. Ekstrak ZIP ke folder pilihanmu
4. Di terminal, masuk ke folder hasil ekstrak, misalnya:

```bash
cd Downloads/serantau-main
```

</details>

#### 2. Pasang dependensi dan verifikasi

Pasang Godot 4.7.2 beserta template export-nya, JDK 17, dan komponen Android SDK dari tabel Persyaratan. Atur jalur Java dan Android SDK di Godot pada Editor Settings, Export, Android.

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/test_runner.gd
```

> [!IMPORTANT]
> Hasil pengujian harus berakhir dengan `0 failed` sebelum kamu melanjutkan.

#### 3. Build APK

```bash
godot --headless --path . --export-release "Windows Desktop" "build/windows/serantau-windows.exe"
godot --headless --path . --export-release "Android" "build/android/serantau-android-arm64-v8a.apk"
godot --headless --path . --export-release "Android ARMv7" "build/android/serantau-android-armeabi-v7a.apk"
```

Hasil Windows ada di `build/windows/serantau-windows.exe`. Hasil Android ada di `build/android/serantau-android-arm64-v8a.apk` (sebagian besar HP) dan `build/android/serantau-android-armeabi-v7a.apk` (HP 32-bit yang lebih lama). Build rilis bertanda tangan membaca keystore-nya dari file kredensial export, yang tidak pernah di-commit.

---

## Penggunaan

### Peluncuran pertama

1. Ketuk **MAIN** dan baca panel cara bermain
2. Geser kiri atau kanan untuk pindah jalur, atas untuk lompat, dan bawah untuk meluncur
3. Kumpulkan paket, lalu antar saat panah rumah muncul
4. Ketuk **Jeda** di kanan atas, atau tekan Esc, untuk jeda

> [!NOTE]
> Di desktop, pakai tombol panah atau WASD, Spasi untuk lompat, dan Esc atau P untuk jeda, atau gamepad dengan D-pad atau stik, A untuk lompat, B untuk meluncur, dan Start untuk jeda. Tombol panah dan D-pad memindahkan fokus antar tombol di menu dan panel. Lari berhenti sendiri saat aplikasi kehilangan fokus.

### Penggunaan sehari-hari

- Tumpuk paket sampai 4 atau 7 untuk bonus pengantaran yang lebih besar, lalu arahkan ke jalur terluar yang menyala
- Belanjakan rupiah hasil antaran untuk seragam, tas, dan topi di toko
- Buru paket spesial di setiap daerah untuk melengkapi koleksi makanan
- Selesaikan misi kurir untuk rupiah dan kunci; habiskan satu kunci untuk revive sekali per lari sesudah crash
- Di Pengaturan, aktifkan atau matikan musik, efek suara, getaran, kilat petir, gerakan, dan outline tebal, serta atur volume musik dan efek secara terpisah

---

## Struktur Proyek

```
serantau/
├── autoload/
│   ├── save_data.gd              # simpanan JSON lokal, dompet, pengaturan
│   └── sound_bank.gd             # musik dan efek hasil generasi, plus sample berlisensi
├── scripts/
│   ├── config.gd                 # kecepatan, pengali, map, item toko
│   ├── main.gd                   # layar, HUD, toko, pengaturan
│   ├── world.gd                  # dunia runner semu 3D dan gambarnya
│   └── make_release_notes.py     # membuat catatan rilis dari changelog
├── scenes/
│   └── main.tscn                 # scene utama (dunia plus layer UI)
├── assets/
│   ├── branding/                 # master dan hasil render logo Serantau
│   ├── icon/                     # ikon aplikasi untuk export Android
│   ├── audio/                    # sample suara CC0 Kenney (lihat CREDITS.txt)
│   ├── fonts/                    # font Baloo 2 di bawah SIL OFL
│   └── screenshots/              # tangkapan layar README
├── docs/
│   └── game-design.md            # aturan desain dan angka yang dikunci
├── tests/
│   └── test_runner.gd            # pengujian GDScript headless
├── .github/
│   └── workflows/                # pemeriksaan CI dan rilis bertag
├── export_presets.cfg            # preset export Windows dan Android
├── project.godot                 # pengaturan proyek Godot
├── LICENSE                       # Lisensi MIT
├── README.md                     # dokumentasi utama (English)
└── README.id.md                  # dokumentasi (Bahasa Indonesia)
```

---

## Pengembangan

### Menambah daerah baru

1. Tambahkan entri daerah ke `MAPS` di `scripts/config.gd`, termasuk paket spesialnya
2. Tambahkan siluet landmark untuk id daerah baru di `scripts/world.gd`
3. Pertahankan tiga jenis rintangan dan pola terperiksa yang sama. Jangan menambah aturan gameplay baru dalam perubahan yang sama
4. Jalankan pengujian dan smoke run dari bagian Pengujian

### Menambah kosmetik toko

1. Tambahkan item ke `SHOP_ITEMS` di `scripts/config.gd` dengan harga gratis bawaan atau harga rupiah
2. Terapkan warnanya lewat pencarian item terpasang di `scripts/main.gd`
3. Pastikan item bisa dibeli, dipakai, dan tetap ada setelah aplikasi dibuka lagi

> [!WARNING]
> File di bawah `.godot/imported/` dihasilkan oleh langkah import. Jangan edit dengan tangan. Ubah aset sumbernya dan jalankan perintah import saja.

---

## Pengujian

Verifikasi sebelum setiap push, semuanya harus bersih:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/test_runner.gd
godot --headless --path . --fixed-fps 60 --quit-after 600 res://scenes/main.tscn
```

| Pemeriksaan | Persyaratan |
|-------|-------------|
| `--import` | Keluar dengan 0 tanpa error skrip |
| `test_runner.gd` | Berakhir dengan `0 failed` |
| Smoke run scene utama | Log tidak berisi baris `SCRIPT ERROR` atau `ERROR:` |

Tidak ada paket linter terpisah. Kompilasi skrip diperiksa oleh langkah import, pengujian, dan smoke run di CI.

---

## Keamanan

Serantau adalah game offline. Preset export Android menonaktifkan izin internet, tidak ada akun, iklan, analitik, atau server, dan data simpanan tetap di file JSON lokal di bawah `user://` yang divalidasi saat dimuat. Kunci penandatangan ada di luar repositori dan di secret CI, dan CI memindai file ter-commit untuk materi rahasia sebelum build.

> [!NOTE]
> Menemukan kerentanan? Laporkan secara pribadi memakai jalur di [`SECURITY.md`](SECURITY.md) daripada membuka isu publik.

---

## Integrasi Berkelanjutan

| Workflow | Tujuan |
|----------|--------|
| `ci.yml` | Import, pengujian, smoke run, dan pemeriksaan build terpack pada push dan pull request |
| `release.yml` | Pada tag `v*`, build APK Android bertanda tangan dan exe Windows lalu terbitkan Rilis GitHub |

Rilis mengimpor keystore-nya dari secret repositori. File keystore dan kata sandinya tidak pernah di-commit.

---

## FAQ

<details>
<summary><b>Kenapa tidak ada tautan Play Store?</b></summary>

Serantau dibagikan sebagai APK langsung agar proyek ini tetap gratis untuk diterbitkan. Android meminta izin sekali untuk memasang dari sumber yang tidak dikenal, dan APK berikutnya dengan kunci penandatangan yang sama dapat memperbarui di tempat.

</details>

<details>
<summary><b>Apakah Serantau perlu internet atau akun?</b></summary>

Tidak. Setiap lari, pembelian toko, dan pengaturan bekerja offline, dan semua progres tersimpan hanya di perangkatmu.

</details>

<details>
<summary><b>Bagaimana cara mengantar paket tanpa meleset?</b></summary>

Perhatikan panah rumah. Pindah ke jalur terluar di sisi rumah lebih awal, tunggu sampai label pengantaran bertuliskan GESER, lalu geser ke luar. Meleset membuat paketmu tetap dibawa untuk rumah berikutnya.

</details>

---

## Penulis

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Penafian

Serantau adalah proyek independen dan tidak berafiliasi dengan atau didukung oleh kota, landmark, atau produsen makanan yang ditampilkan dalam game. Landmark adalah gambar orisinal yang disederhanakan dan dibuat untuk game ini.

---

## Lisensi

Didistribusikan di bawah **Lisensi MIT**. Lihat [`LICENSE`](LICENSE) untuk informasi lebih lanjut.

Aset pihak ketiga tetap memakai lisensinya sendiri. Tipografi Baloo 2 berada di bawah SIL Open Font License (lihat [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)), dan sample suara di `assets/audio/` adalah karya CC0 oleh Kenney (lihat [`assets/audio/CREDITS.txt`](assets/audio/CREDITS.txt)).
