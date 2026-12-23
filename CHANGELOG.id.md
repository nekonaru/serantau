# Changelog

## v2.54.0

Serantau v2.54.0 menambahkan pesanan khusus dan logo game yang baru.

## Fitur baru

- **Pesanan khusus.** Sekitar satu dari empat rumah kini meminta minimal 4 sampai 7 paket, ditampilkan sebagai badge emas di rumah dan pada petunjuk HUD. Mengantar sesuai minimum membayar bonus 25 persen, dan melempar lebih awal membuat paketmu tetap dibawa.
- **Logo baru.** Menu utama kini menampilkan lockup lengkap Serantau: Kurir Nusantara dengan lambang paket bersayap, matahari, dan pita Kurir Nusantara. Sumber SVG disertakan di folder branding.

## v2.52.2

Serantau v2.52.2 membatasi akses tulis rilis hanya pada job publish.

## Peningkatan

- **Rilis dengan hak minimum.** Job build kini berjalan dengan akses repositori hanya-baca dan menyerahkan artifact-nya ke job publish terpisah yang sendirian boleh menulis rilis.

## v2.52.1

Serantau v2.52.1 memperkuat pipeline rilis dan menerbitkan checksum.

## Peningkatan

- **Unduhan ber-checksum.** Setiap rilis kini melampirkan SHA256SUMS.txt sehingga berkas APK dan exe dapat diverifikasi.
- **Action CI dipin.** Action workflow dipin ke commit SHA yang tepat.
- **Pembersihan keystore.** Keystore penandatangan yang didekode dihapus di akhir job rilis, bahkan saat gagal.

## v2.52.0

Serantau v2.52.0 menata ulang HUD dan mengurutkan gapura bersama dunia.

## Peningkatan

- **HUD tanpa tumpang tindih.** Label daerah kini berada di bawah panel statistik, chip status di bawahnya, dan satu slot menampilkan petunjuk rumah atau banner, dengan rumah diprioritaskan.
- **Gapura dalam urutan kedalaman.** Gapura selamat datang kini digambar sebagai entri dunia yang diurutkan, sehingga tidak lagi menutupi rintangan atau kurir di depannya.

## v2.51.0

Serantau v2.51.0 membuat tur deterministik lintas frame rate serta memperbaiki waktu cuaca dan pendaratan drone.

## Peningkatan

- **Lari tur deterministik.** Efek visual kini memakai aliran acaknya sendiri, dan jadwal spawn berakumulasi dari ambangnya, sehingga seed tur yang sama menghasilkan urutan identik pada 30, 60, dan 120 fps.
- **Jarak baris tepat.** Baris yang muncul ditempatkan tepat pada ambangnya, sehingga jarak baris minimum tidak lagi menyusut sebesar overshoot satu frame.

## Perbaikan bug

- **Perubahan cuaca pertama terlambat.** Cuaca kini mulai menghitung dari nol, sehingga perubahan pertama diperingatkan sekitar detik 60 sesuai desain.
- **Pendaratan drone bisa menabrak.** Mendarat dari penerbangan drone kini memberi masa aman satu detik tanpa boost kecepatan.
- **Kebijakan keamanan usang.** SECURITY.md kini mencantumkan 2.x sebagai seri yang didukung.

## v2.50.1

Serantau v2.50.1 memperbaiki dua belas bug audit pada instalasi baru, misi, input, simpanan, dan HUD.

## Perbaikan bug

- **Instalasi baru tanpa misi.** Pemuatan tanpa berkas simpanan kini memvalidasi dan membuat tiga misi aktif.
- **Rotasi misi macet.** Kursor misi yang tersimpan kini memajukan rotasi dan bukan mengulang tiga misi pertama.
- **Gamepad tidak terpakai saat bermain.** Tombol joypad dan stik kiri kini sampai ke lompat, luncur, jalur, jeda, dan deploy papan, dengan latch sumbu agar stik ditahan hanya menekan sekali.
- **Swipe cepat mengeluarkan papan.** Waktu ketuk dipindah ke saat lepas dengan cek jarak pendek, sehingga swipe tidak pernah dihitung sebagai ketukan.
- **Simpanan dan revive membuat kurir lebih cepat.** Boost kecepatan 25 persen kini terikat ke Ojek, bukan ke kebal dari jas hujan, papan, atau revive.
- **Tombol Back Android keluar dari game.** Back kini ditangani per layar dan hanya keluar dari menu utama.
- **Streak harian putus setelah tengah malam.** Kemarin kini dihitung dalam waktu lokal, bukan UTC.
- **Tipe simpanan salah menghentikan sanitasi.** Nilai null, array, dan string dikoersi sebelum di-clamp.
- **Revive setelah ke latar kehilangan rekor.** Ke latar di layar selesai kini mencatat run dan menyembunyikan revive.
- **Reset menyisakan cadangan dan log lari.** Hapus Semua Data kini juga menghapus salinan .bak dan log lari.
- **Lari normal macet setelah tur.** Seed tur dilepas dan generator diacak ulang saat tur berakhir.
- **Asal lemparan menggandakan tinggi lompatan.** Proyektil kini mulai dari posisi pemain yang sudah ber-offset.

## v2.50.0

Serantau v2.50.0 menampilkan berapa lama cuaca saat ini bertahan di HUD.

## Peningkatan

- **Hitung mundur cuaca.** Label daerah kini menampilkan sisa detik hujan atau badai saat ini, sehingga kamu tahu kapan cuacanya berganti.

## v2.49.0

Serantau v2.49.0 memungkinkanmu mengeluarkan papan dengan ketuk dua kali.

## Fitur baru

- **Deploy papan ketuk dua kali.** Pada sentuhan, mengetuk dua kali dalam 300 ms di mana saja pada layar mengeluarkan Papan Kurir, sama seperti tombol Papan, Q, atau gamepad Y.

## v2.48.1

Serantau v2.48.1 mengklaim hadiah harian setiap hari baru dimulai, bukan hanya saat aplikasi dibuka.

## Perbaikan bug

- **Hadiah harian melewati tengah malam.** Hadiah harian kini juga diklaim saat kembali ke menu dan di layar selesai, sehingga sesi yang dibiarkan terbuka semalaman menerima hadiah hari berikutnya tanpa restart.

## v2.48.0

Serantau v2.48.0 menjaga layar tetap menyala selama lari dan menampilkan skor berjalan.

## Fitur baru

- **Skor berjalan di HUD.** Panel kiri atas kini menampilkan skor langsung di samping jarak, uang, paket, dan kunci.

## Peningkatan

- **Layar tetap menyala saat bermain.** Layar tidak lagi meredup atau terkunci selama lari atau menu jedanya, dan timeout normal kembali di menu dan layar selesai.

## v2.47.0

Serantau v2.47.0 melengkapi navigasi fokus untuk slider volume dan tombol kembali yang tersisa.

## Peningkatan

- **Slider volume dapat difokus.** Kedua slider volume kini menerima fokus dengan cincin fokus yang terlihat dan diatur dengan tombol panah, D-pad, atau stik kiri.
- **Tombol kembali dan reset dapat difokus.** Tombol kembali toko, misi, dan pengaturan serta Hapus Semua Data kini menerima fokus keyboard dan gamepad.

## v2.46.0

Serantau v2.46.0 memperbesar target sentuh papan dan memangkas kerja per frame.

## Peningkatan

- **Tombol papan lebih besar.** Tombol Papan di HUD kini setinggi 64 px agar nyaman disentuh.
- **Pengurut gambar di-hoist.** Pembanding urutan gambar dibuat sekali dan bukan setiap frame.
- **Bersihkan pengaturan proyek.** Menghapus override mesin fisika 3D yang tidak bermakna pada game 2D.

## v2.45.0

Serantau v2.45.0 mencatat log lari lokal dengan rata-rata FPS untuk penyetelan playtest.

## Fitur baru

- **Log lari lokal.** Setiap lari selesai menambahkan satu baris JSON berisi jarak, skor, pengantaran, streak, papan pecah, tanda tertangkap, tanda tur, rata-rata FPS, detik bermain, versi, dan perangkat ke log lokal yang dibatasi 200 lari terakhir.
- **Rata-rata FPS per run.** Lari kini merata-ratakan frame rate-nya, tampil di log lari dan statistik.
- **Salin log dari Tentang.** Layar tentang menampilkan jumlah entri lari tersimpan dan menyalin log ke clipboard.

## v2.44.0

Serantau v2.44.0 menambahkan tingkat rintangan yang lebih sulit setelah 3000 meter.

## Fitur baru

- **Tingkat pola akhir.** Setelah 3000 meter, pool pola berganti ke tiga belas campuran yang lebih sulit tetapi tetap dapat diselesaikan: truk di samping kontainer, kontainer berpasangan, gerbong ganda, dan penghalang penuh di samping jalur yang bisa dilalui.

## v2.43.0

Serantau v2.43.0 memperbaiki hilangnya run saat aplikasi ke latar, memigrasi simpanan lama, memperpanjang petunjuk tutorial, dan memperjelas HUD.

## Peningkatan

- **Teks HUD lebih terbaca.** Status dan petunjuk rumah kini berada di pil gelap transparan dan bukan lagi teks emas telanjang di atas langit.
- **Tutorial sampai pengantaran pertama.** Petunjuk tetap muncul sampai pengantaran pertamamu berhasil, bukan hanya dua run.
- **Migrasi simpanan.** Simpanan dari versi lama kini digabung ke default saat ini dan bukan dibuang. Simpanan dari versi aplikasi yang lebih baru tetap ditolak.

## Perbaikan bug

- **Run tercatat saat ke latar.** Menutup atau memindahkan aplikasi ke latar di layar selesai kini mencatat run sebelum hilang.

## v2.42.0

Serantau v2.42.0 memungkinkanmu mengeluarkan Papan Kurir sendiri.

## Fitur baru

- **Deploy papan manual.** Tombol Papan di HUD, Q di desktop, dan Y di gamepad mengeluarkan Papan Kurir sesuai permintaan untuk perlindungan 4 detik, lalu papan habis. Penyelamatan saat tabrakan tetap bekerja bila tidak dikeluarkan, dan paket tetap mengisi ulangnya.

## v2.41.1

Serantau v2.41.1 melepas fokus UI saat lari dilanjutkan.

## Perbaikan bug

- **Fokus saat lanjut.** Melanjutkan dari jeda atau revive kini melepas tombol panel yang terfokus, sehingga Space dan A tetap lompat dan bukan menekan tombol menu tersembunyi.

## v2.41.0

Serantau v2.41.0 melindungi progresmu dengan cadangan simpanan otomatis.

## Peningkatan

- **Cadangan simpanan.** Setiap penyimpanan kini menyimpan berkas baik sebelumnya sebagai salinan .bak, dan pemuatan kembali ke cadangan itu saat simpanan utama terpotong atau rusak, bukan lagi diam-diam kembali ke default.

## v2.40.0

Serantau v2.40.0 menambahkan layar Lencana dengan target jangka panjang.

## Fitur baru

- **Lencana.** Layar lencana dari koleksi melacak delapan target seumur hidup: lari pertama, 25 rumah, 250 paket, 25 km, streak 15, 10 misi, semua oleh-oleh daerah, dan berlari di semua daerah. Lencana dihitung dari total simpananmu tanpa field simpanan baru.

## v2.39.0

Serantau v2.39.0 menambahkan layar Tentang Serantau dengan versi, lisensi, dan kredit aset.

## Fitur baru

- **Tentang Serantau.** Pengaturan kini membuka panel tentang yang mencantumkan versi aplikasi, penulis, catatan lisensi MIT untuk kode dan konten, serta kredit untuk Godot, font Baloo 2, dan audio Kenney.

## v2.38.0

Serantau v2.38.0 membayar satu kunci untuk rekor tur mingguan baru.

## Fitur baru

- **Kunci rekor tur.** Mengalahkan skor tur terbaikmu minggu ini di daerah tur kini memberi satu kunci, dengan popup di layar selesai. Hanya peningkatan yang dibayar, jadi hadiahnya paling banyak sekali per minggu.

## v2.37.0

Serantau v2.37.0 memungkinkanmu menukar satu misi setiap hari.

## Fitur baru

- **Ganti misi.** Setiap kartu misi kini memiliki tombol Ganti misi yang menukarnya dengan misi berikutnya yang belum dipakai, sekali per hari, tetap tiga misi aktif tanpa duplikat.

## v2.36.0

Serantau v2.36.0 menghadirkan kembali pengejaran satpam depo setiap 1500 meter.

## Fitur baru

- **Pengejaran berulang.** Setelah pengejaran pembuka, satpam dan anjing kembali selama 120 meter setiap 1500 meter, dengan banner peringatan. Tabrakan selama pengejaran mana pun tetap berarti tertangkap kecuali papan atau jas hujan menyelamatkan lari.

## v2.35.0

Serantau v2.35.0 memperluas navigasi fokus ke semua panel dan menjaganya keluar dari gameplay.

## Peningkatan

- **Navigasi fokus panel.** Jeda, selesai, baris dan filter toko, checkbox pengaturan, misi, koleksi, dan Cara Bermain kini menerima fokus keyboard dan gamepad, dengan tombol paling berguna difokuskan saat panel dibuka.
- **Toko mengikuti fokus.** Daftar toko menggulir ke item yang sedang difokuskan.
- **Tanpa fokus saat lari.** Memulai lari melepas fokus UI agar Space dan A tetap lompat dan bukan menekan tombol menu.

## v2.34.0

Serantau v2.34.0 membuat menu utama dapat dinavigasi dengan fokus keyboard dan D-pad gamepad.

## Peningkatan

- **Navigasi fokus menu.** Tombol menu utama kini dapat menerima fokus, tombol MAIN mengambilnya saat menu dibuka, dan border fokus tebal menunjukkan pilihan saat ini untuk tombol panah dan D-pad.

## v2.33.0

Serantau v2.33.0 menambahkan Pontianak sebagai daerah ketiga belas.

## Fitur baru

- **Daerah Pontianak.** Siluet monumen khatulistiwa dengan cincin globe dan puncak, dan choi pan sebagai paket spesial.

## v2.32.0

Serantau v2.32.0 menambahkan dukungan gamepad penuh untuk gameplay dan menu.

## Fitur baru

- **Kontrol gamepad.** D-pad dan stik kiri bergerak serta lompat atau meluncur, A lompat dan konfirmasi, B meluncur atau kembali, dan Start jeda atau lanjut.

## v2.31.0

Serantau v2.31.0 menambahkan pintasan keyboard menu dan konfirmasi lanjut dari jeda.

## Peningkatan

- **Pintasan menu.** Di menu utama, M membuka misi, C membuka koleksi, S membuka pengaturan, H membuka Cara Bermain, dan T memulai tur.
- **Konfirmasi lanjut jeda.** Enter, keypad Enter, dan Space kini melanjutkan dari panel jeda selain mengonfirmasi di menu dan selesai.

## v2.30.0

Serantau v2.30.0 menambahkan jarak daerah saat ini pada panel jeda, kontrol desktop pada Cara Bermain, dan pintasan T untuk tur.

## Peningkatan

- **Jarak daerah jeda.** Ringkasan jeda kini melaporkan meter yang ditempuh di daerah saat ini.
- **Kontrol desktop di cara bermain.** Cara Bermain kini mencantumkan gerakan panah dan WASD, jeda Esc, dan pintasan T untuk tur.
- **Pintasan T tur.** Menekan T di menu utama memulai tur mingguan langsung, melewati Cara Bermain terlebih dahulu pada lari pertama.

## v2.29.0

Serantau v2.29.0 menampilkan timer streak di HUD dan menambahkan detail lari pada panel jeda.

## Peningkatan

- **Timer streak.** Teks streak HUD kini menampilkan sisa detik sebelum pengganda berakhir.
- **Detail lari jeda.** Panel jeda kini juga melaporkan streak terbaik, papan pecah, dan tangkapan pengejaran bila berlaku.

## v2.28.0

Serantau v2.28.0 menambahkan pengaturan outline tebal untuk aksesibilitas dan isyarat berakhirnya streak.

## Peningkatan

- **Pengaturan outline tebal.** Pengaturan kini menawarkan Outline tebal, menebalkan outline rintangan dan paket agar lebih mudah dibaca pada kecepatan tinggi.
- **Isyarat akhir streak.** Kehilangan streak lima atau lebih kini memainkan nada turun yang lembut.

## v2.27.0

Serantau v2.27.0 menampilkan kecepatanmu di HUD, total jarak di koleksi, dan menambahkan getaran kecil.

## Peningkatan

- **Bacaan kecepatan.** Label jarak kini juga menampilkan kecepatan saat ini dalam km/jam.
- **Total jarak.** Statistik koleksi kini menyertakan jarak seumur hidupmu, diformat dalam meter atau kilometer.
- **Getaran umpan balik.** Near miss, papan terisi ulang, lolos, dan klakson truk kini menambah getaran singkat saat getaran aktif.

## v2.26.0

Serantau v2.26.0 menampilkan jarak rumah dan gerbang di HUD dan mencatat total waktu bermain.

## Peningkatan

- **Jarak rumah.** Label arah rumah kini menampilkan sisa meter menuju zona pengantaran.
- **Jarak gerbang berikutnya.** Label daerah di atas kini menampilkan meter menuju gerbang daerah berikutnya.
- **Total waktu bermain.** Lari yang selesai menambahkan detik aktifnya ke total seumur hidup yang ditampilkan pada statistik koleksi setelah tercatat.

## v2.25.0

Serantau v2.25.0 menambahkan jalan pintas Tur Nusantara di menu dan konfirmasi keyboard.

## Peningkatan

- **Jalan pintas tur menu.** Grid menu utama kini mempunyai tombol Tur Nusantara yang memulai tur mingguan langsung, mengisi sel keenam yang kosong.
- **Konfirmasi keyboard.** Enter, keypad Enter, dan Space memulai lari dari menu dan memulai lagi dari selesai pada desktop.

## v2.24.0

Serantau v2.24.0 menambahkan ringkasan lari pada panel jeda dan menyimpan warna langit dalam cache per frame.

## Peningkatan

- **Ringkasan lari jeda.** Panel jeda kini menampilkan jarak, uang lari, pengantaran, dan skor sebelum kamu memilih lanjut, mulai lagi, atau keluar.
- **Cache warna langit.** Palet langit disimpan dalam cache menurut peta, waktu, dan bucket jarak setengah meter dan bukan lagi dibangun ulang untuk setiap pencarian dalam satu frame.
- **Preview papan toko lebih jelas.** Papan preview kini digambar di atas kaki kurir sehingga kulit papan yang terpasang terlihat.

## v2.23.0

Serantau v2.23.0 menambahkan Solo, melengkapi grid koleksi dua belas daerah.

## Fitur baru

- **Daerah Solo.** Daerah kedua belas dengan siluet Keraton berupa gerbang tengah bertingkat dan atap istana berlapis, dan timlo solo sebagai paket spesial.

## v2.22.0

Serantau v2.22.0 menambahkan Medan dan menyimpan rekor tur terbaikmu per daerah.

## Fitur baru

- **Daerah Medan.** Daerah kesebelas dengan siluet Istana Maimun berupa tiga kubah, fasad melengkung, dan menara samping, dan bika ambon sebagai paket spesial.

## Peningkatan

- **Rekor tur per daerah.** Rekor Tur mingguan kini disimpan per daerah, sehingga tur berputar tidak lagi menimpa rekor daerah sebelumnya pada slot simpan yang sama.

## v2.21.0

Serantau v2.21.0 memutar daerah Tur mingguan ke semua daerah dan menjelaskan truk di Cara Bermain.

## Peningkatan

- **Daerah tur berputar.** Tur Nusantara mingguan kini mengunjungi daerah berbeda setiap minggu menurut nomor minggu, dan layar misi serta ringkasan selesai menamakannya.
- **Cara Bermain truk dan gerbong.** Cara Bermain kini menjelaskan truk menyongsong serta menaiki kontainer dan gerbong barang.

## v2.20.0

Serantau v2.20.0 menambahkan Lombok, mencatat jarak terbaikmu per daerah, dan memadatkan koleksi menjadi tiga kolom.

## Fitur baru

- **Daerah Lombok.** Daerah kesepuluh dengan siluet kerucut Gunung Rinjani, takik kawah, dan danau lereng, dan ayam taliwang sebagai paket spesial.
- **Jarak terbaik per daerah.** Setiap lari kini mencatat seberapa jauh kamu mencapai di setiap daerah, ditampilkan pada kartu koleksinya.

## Peningkatan

- **Grid koleksi padat.** Makanan kini tersusun dalam tiga kolom, memberi ruang untuk kesepuluh daerah.

## v2.19.0

Serantau v2.19.0 menambahkan Bali dan menyimpan aksen daerah yang dipakai tint rintangan dalam cache.

## Fitur baru

- **Daerah Bali.** Daerah kesembilan dengan siluet gerbang pura belah dua berupa dua menara bertingkat, lampion gerbang pada malam hari, dan sate lilit sebagai paket spesial.

## Peningkatan

- **Aksen daerah tercache.** Tint rintangan dan properti kini memakai ulang aksen daerah saat ini dan bukan lagi menyalin dictionary peta pada setiap gambar.

## v2.18.0

Serantau v2.18.0 menambahkan Makassar dan memvariasikan musik menurut daerah selain waktu hari.

## Fitur baru

- **Daerah Makassar.** Daerah kedelapan dengan siluet benteng bintang Benteng Rotterdam, bastion, dan gerbang tengah, dan coto makassar sebagai paket spesial.

## Peningkatan

- **Varian musik daerah.** Varian musik kini berputar menurut daerah ditambah waktu hari, sehingga jam yang sama terdengar berbeda di daerah berbeda.

## v2.17.0

Serantau v2.17.0 menambahkan Palembang, memberi tint properti pinggir jalan menurut daerah, dan memperbaiki pemeriksaan jarak baris pola untuk truk cepat.

## Fitur baru

- **Daerah Palembang.** Daerah ketujuh dengan siluet Jembatan Ampera berupa dua menara, kabel, dan rangka, dan pempek sebagai paket spesial.

## Peningkatan

- **Properti pinggir jalan bertint.** Tiang lampu, atap toko, dan balok serta chevron gapura kini berpadu menuju aksen daerah saat ini.
- **Jam Gadang menyala malam hari.** Jam menara Bukittinggi bersinar pada malam hari seperti landmark lainnya.

## Perbaikan bug

- **Jarak baris pola.** Pola yang muncul kini membawa row id, sehingga invariant jarak mengukur front baris dengan benar saat truk cepat berada dalam satu baris dengan rintangan yang lebih lambat.

## v2.16.0

Serantau v2.16.0 menggabungkan banner milestone dan gerbang, memberi tint area pada rintangan, dan menyalakan landmark pada malam hari.

## Peningkatan

- **Banner milestone gabungan.** Pada gerbang 1000 meter, banner milestone dan selamat datang kini menjadi satu baris dan bukan lagi milestone menyembunyikan nama daerah.
- **Streak harian lebih jelas.** Header misi kini terbaca sebagai panjang streak dalam hari.
- **Rintangan dan rumah bertint area.** Atap rumah, banner overhead, kabin truk, dan penghalang penuh kini berpadu menuju aksen daerah saat ini.
- **Landmark menyala malam hari.** Lampu dek Surabaya, jendela dan lampu Tugu Yogyakarta, jendela Bandung, dan lampu lengkung Semarang menyala pada malam hari.

## v2.15.0

Serantau v2.15.0 menambahkan Semarang, penanda 1000 meter, dan streak harian yang terlihat.

## Fitur baru

- **Daerah Semarang.** Daerah keenam dengan siluet Lawang Sewu berupa balai melengkung dan dua menara, dan lumpia sebagai paket spesial.

## Peningkatan

- **Penanda jarak.** Banner dan bunyi menandai setiap 1000 meter.
- **Label streak harian.** Layar misi kini menampilkan hari hadiah harianmu saat ini.

## v2.14.0

Serantau v2.14.0 menambahkan ambience hujan berkelanjutan dan baris status HUD yang membungkus.

## Peningkatan

- **Ambience hujan.** Hujan dan badai kini membawa loop hujan hasil generasi yang lembut selama bermain, lebih kuat pada badai, mengikuti pengaturan efek suara dan berhenti saat jeda, menu, dan selesai.
- **Status HUD membungkus.** Efek status membungkus ke baris kedua dan bukan lagi terpotong saat banyak efek aktif, dan label rumah berada di bawahnya.
- **Pengejaran di Cara Bermain.** Cara Bermain kini menjelaskan pengejaran satpam depo pembuka dan apa yang menyelamatkanmu dari tertangkap.
- **Nama filter gaya.** Filter perlengkapan toko diganti namanya dari Alat menjadi Gaya agar sesuai isi seragam, tas, dan topi.

## v2.13.0

Serantau v2.13.0 menambahkan batang progres misi, siluet koleksi yang berbeda, langkah Bandung, dan klakson truk yang lebih dekat.

## Peningkatan

- **Batang progres misi.** Setiap kartu misi kini menampilkan batang progres emas di bawah angkanya.
- **Siluet koleksi.** Makanan yang terkunci kini menampilkan siluet abu miliknya sendiri dan bukan lagi kotak misteri yang sama, dan rawon Surabaya mempunyai ikon mangkuk gelap tersendiri.
- **Langkah Bandung.** Bandung kini mempunyai bunyi langkah hasil generasi sendiri seperti daerah lainnya.
- **Klakson truk lebih dekat.** Truk membunyikan klakson sekali pada 40 meter dan bukan lagi saat muncul, sehingga peringatan tiba saat masih dapat ditindaklanjuti.

## v2.12.0

Serantau v2.12.0 menambahkan Bandung sebagai daerah kelima dan membuat hijab Sari terbaca jelas.

## Fitur baru

- **Daerah Bandung.** Daerah kelima dengan siluet Gedung Sate, aksen bata merah yang sejuk, dan batagor sebagai paket spesial. Tur mingguan tetap di Yogyakarta.

## Peningkatan

- **Keterbacaan hijab Sari.** Sari kini memakai hijab krem dengan drape lebih sempit, sehingga terbaca sebagai kain dan bukan rambut pirang dari jarak lari.

## v2.11.0

Serantau v2.11.0 membuat pola Tur mingguan benar-benar berbasis seed dan membersihkan tumpukan status HUD.

## Peningkatan

- **Pola tur deterministik.** Pilihan rintangan dan jeda tur kini memakai generator seed tersendiri menurut nomor pola, sehingga properti pinggir jalan dan gulungan paket tidak dapat menggeser lintasan mingguan.
- **Musik reset di menu.** Kembali ke menu mengatur ulang nada musik adaptif ke nilai dasarnya.
- **Tumpukan HUD lebih jelas.** Efek status memakai satu pembangun teks bersama dan label arah rumah berada di bawahnya dan bukan lagi bertumpuk.
- **Rekor tur di layar selesai.** Lari tur kini menampilkan rekor tur mingguan di samping rekor keseluruhan bila ada.

## v2.10.0

Serantau v2.10.0 membuat toko mudah ditelusuri, bonus harian terlihat, dan skor lari lebih jelas.

## Peningkatan

- **Filter toko.** Saring toko menurut Semua, Kurir, Papan, Alat, atau Upgrade dan bukan lagi satu daftar panjang.
- **Popup harian akurat.** Popup hadiah harian kini juga menampilkan bonus rupiah pada hari ke 3 dan ke 7 siklus.
- **Pengganda skor terlihat.** HUD menampilkan pengganda skor permanen saat di atas x1.
- **Langkah per daerah.** Surabaya dan Yogyakarta kini mempunyai bunyi langkah hasil generasi sendiri.
- **Ringkasan selesai lebih lengkap.** Ringkasan kini melaporkan papan pecah, tangkapan pengejaran, dan lari tur bila berlaku.

## v2.9.0

Serantau v2.9.0 menyelaraskan rasa kecepatan, near miss, stumble, dan nada pickup serta musik yang adaptif.

## Peningkatan

- **Umpan balik stumble.** Memecahkan jas hujan atau papan kini membuat kurir tersandung sesaat sebelum kebal singkat melanjutkan lari.
- **Tendangan near miss.** Lewat mepet memberi guncangan kamera kecil di atas whoosh dan hadiah streak.
- **Garis kecepatan.** Garis kecepatan juga muncul pada streak tinggi, bukan hanya pada kecepatan puncak atau saat kebal.
- **Nada pickup naik.** Pengambilan paket naik nadanya mengikuti streak, sampai dua belas persen lebih tinggi.
- **Nada musik adaptif.** Musik naik sedikit pada kecepatan dan streak tinggi, dan kembali ke nada dasar saat lari melambat.
- **Tangkapan lebih dekat.** Saat pengejaran pembuka berakhir dengan tertangkap, satpam dan anjing bergerak dekat di sisi kurir yang jatuh.

## v2.8.0

Serantau v2.8.0 menambahkan Yogyakarta dan tantangan Tur Nusantara mingguan secara offline.

## Fitur baru

- **Daerah Yogyakarta.** Daerah keempat dengan siluet monumen Tugu, warna sore yang hangat, dan gudeg sebagai paket spesial.
- **Tur Nusantara.** Lari Yogyakarta mingguan dengan seed dari layar misi. Peta terkunci selama tur dan skor terbaikmu disimpan per minggu di perangkat ini.

## v2.7.0

Serantau v2.7.0 menambahkan kurir yang dapat dikoleksi, peningkatan power-up permanen, dan pengganda skor dari misi.

## Fitur baru

- **Daftar kurir.** Buka Rio, Nadia, Bima, dan Sari dengan rambut, penutup kepala, kulit, dan warna aksen berbeda. Semua kurir bermain sama.
- **Peningkatan permanen.** Magnet, Drone Kurir, Sepatu Lari, Ojek Tumpangan, dan pengisian papan dapat naik sampai level 5 dengan rupiah hasil lari.
- **Pengganda skor kurir.** Misi yang selesai menaikkan pengganda skor permanen 0,1 per misi, sampai x5.
- **Hadiah harian kaya.** Hari ke 3 pada siklus harian juga membayar Rp5.000 dan hari ke 7 juga membayar Rp25.000 selain kunci.

## v2.6.0

Serantau v2.6.0 menambahkan truk yang bergerak menyongsong, gerbong barang yang berpasangan, dan pola paket berbentuk.

## Fitur baru

- **Truk bergerak.** Truk kontainer melaju ke arah pemain dan harus dihindari dengan pindah jalur. Klakson memberi peringatan saat truk muncul, dan lewat di sisinya dihitung sebagai near miss.
- **Gerbong barang berpasangan.** Dua gerbong yang dapat dinaiki muncul dalam satu jalur dengan celah kecil, sehingga lari berlanjut dari satu atap ke atap berikutnya.
- **Pola paket berbentuk.** Paket kini muncul dalam pola zigzag, diagonal, busur lompatan, dan lurus yang dipandu perpindahan jalur serta lompatan.

## Perbaikan bug

- **Jarak baris dengan baris cepat.** Pola truk menunggu sampai celah pendekatan aman, dan jadwal memperhitungkan panjang gerbong, menjaga jarak baris minimum yang terverifikasi.

## v2.5.0

Serantau v2.5.0 memulai setiap lari dengan pengejaran satpam depo dan menambahkan Papan Kurir yang dapat diisi ulang.

## Fitur baru

- **Pengejaran pembuka.** Satpam depo dan anjing mengejar kurir sampai 120 meter pertama. Tabrakan selama pengejaran berarti tertangkap kecuali jas hujan atau papan menyelamatkan lari.
- **Papan Kurir.** Setiap lari dimulai dengan papan yang pecah pada satu tabrakan dan memberi kebal singkat. Kumpulkan 25 paket untuk mengisi ulangnya, dan beli kulit papan kosmetik di toko.

## Perbaikan bug

- **Banner lama.** Memulai lari baru kini membersihkan banner yang masih antre dari lari sebelumnya.

## v2.4.0

Serantau v2.4.0 menggelapkan langit mengikuti cuaca dan menggambar bolt kilat bersama kilatan badai.

## Peningkatan

- **Tint langit cuaca.** Hujan dan badai kini mengabukan langit itu sendiri mengikuti fade basah dan badai, dan meredupkan piringan matahari, bukan lagi menyisakan langit cerah terang di atas dunia yang basah.
- **Bintang badai yang meredup.** Bintang memudar di balik tutupan badai dan bukan lagi bersinar penuh menembusnya.
- **Bolt kilat.** Kilatan badai kini menggambar bolt bergerigi dari langit ke horizon selama frame awal kilatan. Kurangi kilat tetap menekan seluruh efek.

## v2.3.1

Serantau v2.3.1 menghargai pendaratan bersih di kontainer dan lewat mepet di sisi kontainer dengan streak.

## Peningkatan

- **Bonus pendaratan atap.** Mendarat di atap kontainer dari lompatan membangun streak, menghargai gerakan naik ke atap itu sendiri.
- **Near miss kontainer.** Melewati sisi kontainer kini dihitung sebagai near miss untuk streak dan whoosh, seperti rintangan lainnya.

## v2.3.0

Serantau v2.3.0 menambahkan bayangan awan melayang dan burung siang hari ke dunia.

## Peningkatan

- **Bayangan awan.** Elips gelap lembut melayang melintasi tanah dan jalan pada setengah kecepatan dunia, sehingga awan yang ada akhirnya memberi naungan yang terlihat.
- **Burung siang hari.** Tiga burung kecil mengepak melintasi langit saat cuaca cerah, diam membeku saat kurangi gerakan aktif, dan beristirahat pada malam hari.

## v2.2.0

Serantau v2.2.0 mendandani jalanan dengan dinding grafiti dan gapura overhead, livery kontainer, tekstur jalan, dan syal kurir yang berkibar.

## Fitur baru

- **Dinding grafiti.** Panel pinggir jalan ber-seed dengan grafiti blob-dan-arc dalam empat skema warna, ter-shading oleh waktu dan cuaca seperti properti lainnya.
- **Gapura overhead.** Jembatan tanda yang membentang melintasi jalan dengan papan chevron, dilewati dari bawah saat berlari.

## Peningkatan

- **Aspal bertekstur.** Speckle terang dan gelap deterministik bergerak bersama permukaan jalan, memecah aspal yang datar.
- **Livery kontainer.** Kontainer kini bernuansa per seed spawn, sehingga tidak ada dua yang persis sama.
- **Syal berkibar.** Kurir mendapat pita syal emas yang mengalir di belakang leher dan bergelombang mengikuti lari (diam saat kurangi gerakan).
- **Garis kecepatan lebih tegas.** Garis tepi pada kecepatan tinggi kini lebih panjang dan sedikit lebih terang.

## v2.1.2

Serantau v2.1.2 memperbaiki paket atap yang tersembunyi di bawah wajah atas kontainer.

## Perbaikan bug

- **Paket atap tak terlihat.** Paket yang berada di atap kontainer sebelumnya diurutkan berdasarkan posisinya sendiri lalu ditimpa wajah atas kontainer, sehingga hilang dari pandangan padahal masih bisa dikumpulkan. Paket elevated kini digambar pada pass terakhir di atas kontainer, termasuk saat terbang ke kurir.

## v2.1.1

Serantau v2.1.1 menempatkan bayangan dan debu kurir pada permukaan yang sebenarnya sedang dilalui.

## Perbaikan bug

- **Bayangan dan debu di atap.** Bayangan pemain, debu langkah, semburan pendaratan, dan hembusan pindah jalur sebelumnya digambar di tingkat tanah bahkan saat berlari di atap kontainer. Kini semuanya mengikuti ketinggian permukaan saat ini.

## v2.1.0

Serantau v2.1.0 mendandani pinggir jalan dengan dinding grafiti dan gapura overhead, serta menambah detail gerak kecil di sekitar kontainer dan pindah jalur.

## Fitur baru

- **Dinding grafiti dan gapura.** Properti pinggir jalan kini mencakup panel grafiti ber-seed dengan empat skema warna dan gapura tanda overhead dengan papan chevron yang membentang melintasi jalan.

## Peningkatan

- **Rusuk kontainer.** Sisi kontainer mendapat garis rusuk vertikal mengikuti perspektif.
- **Debu pindah jalur.** Pindah jalur kini meniupkan sedikit debu di kaki kurir.
- **Zoom kecepatan.** Kurir membesar hingga 6 persen pada kecepatan puncak untuk rasa melaju yang halus.
- **Bayangan baris tinggi.** Tanda slide-under kini memberi bayangan tanah seperti rintangan lainnya.

## v2.0.8

Serantau v2.0.8 menampilkan jumlah kunci pada heads-up display.

## Peningkatan

- **Penghitung kunci di HUD.** Panel kiri atas kini menampilkan baris kunci dengan ikonnya sendiri di samping jarak, uang lari, dan paket, sehingga sumber daya revive terlihat sebelum layar selesai.

## v2.0.7

Serantau v2.0.7 memperbaiki koleksi tingkat tanah yang bocor menembus atap kontainer.

## Perbaikan bug

- **Gerbang koleksi atap.** Saat berlari di atap kontainer, paket tanah dan power-up tanah yang lewat di bawahnya tidak lagi terkumpul menembus kontainer. Paket atap dan koleksi magnet tetap bekerja dari atas.

## v2.0.6

Serantau v2.0.6 membatasi popup uang yang tampil bersamaan dan menyelaraskan dokumen desain dengan sistem yang sudah dirilis.

## Perbaikan bug

- **Batas popup.** Popup uang hasil kini dibatasi maksimal enam label bersamaan, dengan yang terlama disingkirkan lebih dulu, bukan lagi tumbuh tanpa batas pada momen padat.

## v2.0.5

Serantau v2.0.5 memberi power-up baru ikonnya sendiri dan menggambar drone yang membawamu.

## Peningkatan

- **Ikon power-up yang berbeda.** Pickup drone, sepatu lari, dan paket misteri kini menggambar simbolnya sendiri (kuadkopter, sepatu, kotak kado) dengan warna berbeda, bukan lagi memakai ikon magnet.
- **Drone yang terlihat.** Saat terbang, kuadkopter kecil dengan blur rotor berputar melayang di atas kurir dengan tali pengikat, bergoyang lembut (statis saat kurangi gerakan).
- **Sepatu menyala.** Sepatu kurir menjadi emas muda terang saat Sepatu Lari aktif, sehingga boost terbaca sekilas.

## v2.0.4

Serantau v2.0.4 memperkuat pemuatan save terhadap data misi korup dan memudarkan kontainer masuk dari ujung dekatnya.

## Perbaikan bug

- **Crash misi korup.** Save yang field misinya bukan array menggagalkan pemuatan dengan error cast. Kini field itu direset kosong dan diisi ulang tiga misi seperti field korup lainnya.
- **Kontainer muncul mendadak.** Kontainer masuk daftar gambar berdasarkan ujung jauhnya, sehingga kontainer 12 m muncul tiba-tiba belasan meter lebih lambat dari seharusnya pada wajah depannya. Visibilitas dan fade kini memakai ujung dekat seperti objek lainnya.

## v2.0.3

Serantau v2.0.3 memperbaiki hitungan streak pada kapasitas penuh dan paket yang melayang saat kontainernya hancur.

## Perbaikan bug

- **Streak pada tumpukan penuh.** Paket yang dikumpulkan saat sudah membawa 10 tidak lagi membangun streak, karena tidak menambah muatan. Pickup terhitung dan paket spesial tetap melakukannya.
- **Paket atap melayang.** Saat kontainer hancur (misalnya lewat tabrakan samping perisai), paket yang berada di atapnya kini jatuh ke tingkat tanah, bukan lagi melayang di ketinggian atap di udara.

## v2.0.2

Serantau v2.0.2 memperbaiki aturan koleksi drone agar penerbangan tinggi hanya mengumpulkan paket udara.

## Perbaikan bug

- **Gerbang koleksi drone.** Saat terbang tinggi, paket tanah dan power-up tanah tidak lagi terkumpul dari udara; hanya paket udara (dan apa pun yang ditarik magnet) yang dikumpulkan. Lemparan pengantaran juga kini mulai dari posisi elevasi kurir yang sebenarnya di kontainer dan saat terbang.

## v2.0.1

Serantau v2.0.1 adalah patch keandalan CI tanpa perubahan gameplay.

## Perbaikan bug

- **False positive gerbang smoke.** Langkah smoke CI gagal pada laporan shutdown Godot "resources still in use at exit" untuk font UI yang dimuat di awal. Satu baris jinak yang dikenal itu kini dikecualikan; semua error lain tetap menggagalkan build.

## v2.0.0

Serantau v2.0.0 membawa sistem gaya surfer ke rumah: kontainer yang bisa dinaiki, drone pengantar, sepatu lari, paket misteri, pengali streak, hadiah harian, dan kota ketiga. Semuanya orisinal untuk game ini dan tetap sepenuhnya offline.

## Fitur baru

- **Kontainer yang bisa dinaiki.** Naiki ramp kontainer atau lompat ke atapnya, berlari di atasnya mengumpulkan paket yang ditempatkan di sana, lalu turun dari ujung belakang.
- **Drone Kurir.** Terbang melewati semua rintangan selama 4 detik sementara barisan paket udara lewat.
- **Sepatu Lari.** Enam detik lompatan lebih tinggi dan lebih lama.
- **Paket Misteri.** Paket kejutan yang membayar rupiah, kunci, atau power-up acak.
- **Pengali streak.** Paket beruntun, nyaris tabrakan, dan pengantaran beruntun membangun streak yang mengalikan bayaran pengantaran sampai x2. Streak menurun setelah 4 detik tanpa aksi.
- **Hadiah harian.** Lari pertama setiap hari memberi kunci dalam siklus 7 hari, dilacak offline berdasarkan tanggal.
- **Surabaya.** Area ketiga dengan skyline Jembatan Suramadu dan rawon sebagai makanan spesialnya, bergilir dengan Bukittinggi dan Jakarta setiap 500 m.

## v1.24.0

Serantau v1.24.0 menambahkan sistem misi offline dengan kunci dan revive sekali per lari, diadaptasi sebagai fitur orisinal untuk game ini. Semuanya tetap offline tanpa pembelian.

## Fitur baru

- **Misi Kurir.** Tiga misi aktif (jarak, pengantaran, paket, lari, skor terbaik) melacak progres lintas lari dari pool delapan misi bergilir. Menyelesaikan satu misi memberi hadiah rupiah dan kunci, dan misi pengganti masuk otomatis. Progres ada di panel Misi pada menu utama.
- **Kunci dan revive.** Misi memberi kunci. Saat crash dengan minimal satu kunci, layar selesai menawarkan "Hidupkan Lagi (1 Kunci)": habiskan kunci untuk melanjutkan lari yang sama sekali, menembus rintangan yang menjatuhkanmu dengan invincibility 3 detik. Statistik lari dicatat sekali, saat lari benar-benar berakhir.

## v1.23.0

Serantau v1.23.0 menenangkan pickup beranimasi terakhir dan lampu kedip gerobak pada pengaturan aksesibilitas. Aturan gameplay tidak berubah.

## Peningkatan

- **Lampu gerobak yang stabil.** Lampu sudut berkedip pada baris penuh kini menyala emas stabil saat kurangi kilat atau kurangi gerakan aktif, bukan lagi berganti sekitar sekali per detik.
- **Pickup yang diam.** Paket dan power-up tidak lagi bergoyang, dan bintang paket spesial tidak lagi berputar, saat kurangi gerakan aktif. Posisi dan aturan koleksinya tidak berubah.

## v1.22.0

Serantau v1.22.0 memperluas pengaturan kurangi gerakan ke dua elemen antarmuka bergerak terakhir. Aturan gameplay tidak berubah.

## Peningkatan

- **Tombol menu yang diam.** Tombol MAIN yang berdenyut kini memegang skala dasarnya saat kurangi gerakan aktif, dan kembali berdenyut saat pengaturan mati.
- **Popup uang yang diam.** Popup uang hasil pengantaran kini memudar di tempat saat kurangi gerakan aktif, bukan lagi naik, sambil tetap mempertahankan waktu fade-nya.

## v1.21.0

Serantau v1.21.0 memudarkan hujan, genangan, dan daun badai mengikuti cuaca itu sendiri, bukan lagi berganti pada batas cuaca. Aturan gameplay tidak berubah.

## Peningkatan

- **Partikel cuaca yang memudar.** Alpha garis hujan dan kemiringannya, opasitas daun badai, dan opasitas genangan kini berinterpolasi mengikuti fade basah dan badai. Genangan juga mengering bertahap saat langit cerah, bukan lagi lenyap dalam satu frame.

## v1.20.0

Serantau v1.20.0 membaurkan jarak pandang malam dan setiap isyarat malam melewati transisi yang sama dengan langit. Aturan gameplay tidak berubah.

## Peningkatan

- **Jarak pandang yang membaur.** Jarak pandang efektif kini bertransisi dari 70 m ke jarak malam 55 m mengikuti faktor malam, bukan lagi menyusut 15 m dalam satu frame pada batas segmen. Fade gerbang memakai nilai membaur yang sama.
- **Isyarat malam yang membaur.** Cahaya tepi jalan, warna dan ketebalan garis rintangan, jendela rumah, halo lampu jalan, dan kerucut lampu kurir kini mengikuti fade malam dan badai, bukan lagi berganti pada batas fase.

## v1.19.0

Serantau v1.19.0 membaurkan shading objek dan kabut horizon melewati perubahan waktu, bukan lagi menyentak pada batas segmen. Aturan gameplay tidak berubah.

## Peningkatan

- **Shading waktu yang membaur.** Langit sebenarnya sudah membaur antar palet waktu pada 15 persen terakhir setiap segmen, tetapi shading tanah dan objek masih melompat pada batasnya. Shading kini mengikuti blend yang sama, sehingga sore masuk perlahan dan malam menebal bertahap.

## v1.18.0

Serantau v1.18.0 membaurkan shading cuaca dari waktu ke waktu, bukan lagi menyentak antar palet cerah, hujan, dan badai. Aturan gameplay tidak berubah.

## Peningkatan

- **Shading cuaca yang membaur.** Tanah, objek, dan landmark kini bertransisi halus menuju shading hujan dan badai selama sekitar satu detik, menyamai fade overlay hujan yang sudah bertransisi halus sebelumnya. Langit yang mencerah mengering dengan cara yang sama.

## v1.17.0

Serantau v1.17.0 melembutkan kabut horizon dan menghaluskan transisi bulan menuju malam. Aturan gameplay tidak berubah.

## Peningkatan

- **Kabut horizon bergradasi.** Kabut malam dan cuaca kini digambar sebagai enam strip bertumpuk dengan profil alpha parabola, terkuat tepat di garis horizon dan memudar menjadi nol di kedua tepi, bukan lagi satu persegi dengan batas atas dan bawah yang keras.
- **Bintang berkelip.** Bintang malam kini berkilau lembut dengan fase dan kecepatan per bintang. Kilau berhenti sepenuhnya saat kurangi gerakan aktif.
- **Sabit yang tumbuh.** Bayangan bulan kini masuk bertahap seiring malam turun, sehingga sabit tumbuh dari bulan penuh dan bukan lagi muncul mendadak pada titik tengah.

## v1.16.0

Serantau v1.16.0 membuat badai terlihat sebasah hujan dan menenangkan sorotan jalur rumah saat kurangi gerakan. Aturan gameplay tidak berubah.

## Peningkatan

- **Badai yang basah.** Badai kini memunculkan genangan di jalan dan partikel cipratan seperti hujan, sedikit lebih kuat, bukan lagi hanya garis dan daun.
- **Sorotan rumah yang stabil.** Sorotan berdenyut pada jalur pengantaran kini memegang alpha konstan saat kurangi gerakan aktif, menyamai halo rumah, denyut, dan panah yang ditangani pada pass sebelumnya.

## v1.15.0

Serantau v1.15.0 menampilkan kedua warna item toko pada swatch-nya dan menambah adegan QA garis kecepatan dan gerbang malam. Aturan gameplay tidak berubah.

## Peningkatan

- **Swatch toko dua nada.** Swatch setiap baris toko kini menampilkan warna aksen item sebagai pita bawah di bawah warna utama, menyamai pratinjau dua warna pada seragam, tas, dan topi.
- **Cakupan capture lebih luas.** Harness QA mendapat adegan garis kecepatan dan gerbang malam. Adegan gerbang malam awalnya menangkap pagi karena pengaturan jam sesudah lari dimulai membuat segmen waktu membungkusnya; menyelaraskan segmen di harness memperbaiki adegan itu.

## v1.14.0

Serantau v1.14.0 memudarkan gerbang map seperti objek jauh lainnya, membatasi partikel burst, dan memvariasikan pitch bunyi pendek. Aturan gameplay tidak berubah.

## Peningkatan

- **Gerbang yang memudar masuk.** Tiang, banner, dan nama tujuan gerbang kini memudar masuk pada pita jarak yang sama dengan rintangan dan rumah, bukan lagi muncul mendadak pada jarak spawn. Tampilan jarak dekat tidak berubah.
- **Partikel terbatas.** Partikel burst dibatasi maksimal 220 yang hidup, sehingga momen padat (kilau magnet ditambah burst pengantaran dan crash) tidak pernah membesarkan daftar partikel tanpa batas.
- **Bunyi pendek yang bervariasi.** Bunyi lompat, slide, whoosh, pickup, dan pendaratan kini bervariasi pitch hingga 6 persen per pemutaran, seperti langkah kaki yang sudah lebih dulu melakukannya, sehingga aksi berulang terdengar kurang identik.

## v1.13.0

Serantau v1.13.0 membuat jempol slider volume mudah digrab dan merapikan flag save tertunda saat reset data. Aturan gameplay tidak berubah.

## Peningkatan

- **Jempol slider yang lebih besar.** Slider volume kini memakai grabber tergenerate 44 px dengan palet game (tepi teal, cincin emas, tengah krem), bukan lagi titik bawaan tema yang kecil, sehingga target seret mudah dikenai sentuhan. Teksturnya di-cache dan dipakai bersama oleh kedua slider.

## v1.12.0

Serantau v1.12.0 memberi label nama area pada banner gerbang map yang akan kamu masuki. Aturan gameplay tidak berubah.

## Peningkatan

- **Banner gerbang bernama.** Banner gerbang kini menampilkan nama area tujuan dengan warna aksennya, sehingga banner sambutan sesudah melintas cocok dengan papan yang baru saja kamu lewati. Tujuan dipilih saat gerbang pertama terlihat dan penyeberangan memakai pilihan yang sama.
- **Adegan capture gerbang.** Harness capture QA mendapat adegan pendekatan gerbang agar banner bisa diperiksa visualnya pada setiap rilis.

## v1.11.0

Serantau v1.11.0 memperbaiki pose crash di udara dan menghentikan slider volume menulis ulang file save pada setiap tick seretan. Aturan gameplay tidak berubah.

## Peningkatan

- **Pose crash di tanah.** Crash saat di udara kini menghantamkan kurir ke jalan, bukan lagi membekukan pose jatuh pada ketinggian lompatan, dan tubuh yang jatuh tetap memperlihatkan tas serta paket yang dibawa. Harness capture mendapat adegan crash-saat-membawa untuk menguncinya.

## Perbaikan bug

- **Crash melayang.** Keadaan crash membekukan ketinggian lompatan, sehingga crash di udara menggambar kurir yang jatuh melayang sampai 1,24 m di atas jalan hingga panel selesai muncul.
- **Churn penulisan save.** Menyeret slider volume menulis ulang seluruh save JSON pada setiap tick nilai. Nilai kini berubah di memori selama seretan dan ditulis sekali ke disk saat dilepas, saat aplikasi ke latar, atau saat fokus hilang.

## v1.10.0

Serantau v1.10.0 memperluas pengaturan kurangi gerakan ke rumah pengantaran dan partikel cuaca, serta menghilangkan bunyi slide ganda. Aturan gameplay tidak berubah.

## Peningkatan

- **Isyarat rumah yang tenang.** Denyut skala rumah pengantaran dan panah memantul kini diam saat kurangi gerakan aktif, menyamai halo, garis kecepatan, dan fade panel yang sudah menghormati pengaturan itu.
- **Hujan diam saat kurangi gerakan.** Garis hujan dan daun badai membeku di tempat saat kurangi gerakan aktif, sehingga cuaca tetap terbaca tanpa gerakan konstan.

## Perbaikan bug

- **Bunyi slide ganda.** Menekan slide di udara saat slam turun membunyikan bunyi slide saat ditekan dan lagi saat mendarat. Kini bunyi hanya berbunyi sekali, saat slide benar-benar dimulai di tanah.

## v1.9.0

Serantau v1.9.0 membuat magnet paket terlihat menarik paket ke tanganmu dan memvariasikan pohon pinggir jalan. Aturan gameplay tidak berubah.

## Peningkatan

- **Paket magnet yang terbang.** Paket dari jalur lain kini membengkok ke arahmu dari jarak 12 m, berkilau saat mendekat, dan terkumpul saat tiba, bukan lagi lenyap di garis koleksi. Jalur paket terbang yang sebelumnya mati di kode dunia kini benar-benar dipakai.
- **Pohon yang bervariasi.** Setiap pohon pinggir jalan membawa seed sendiri, sehingga tinggi batang, ukuran tajuk, dan shade daun berbeda antar pohon, bukan lagi satu siluet yang berulang.

## v1.8.0

Serantau v1.8.0 menghaluskan transisi musik dan memberi bunyi sendiri untuk perubahan cuaca dan gerbang map. Aturan gameplay tidak berubah.

## Peningkatan

- **Musik bersilang halus.** Aransemen musik waktu dalam sehari kini memudar keluar dan masuk kembali selama sekitar setengah detik, bukan lagi terpotong seketika saat fase berganti.
- **Bunyi cuaca.** Peringatan dan kedatangan cuaca kini membunyikan swell noise yang lembut. Dunia sudah melaporkan momen-momen ini; sebelumnya semuanya senyap.
- **Whoosh gerbang.** Memasuki area baru kini membunyikan whoosh di bawah banner sambutan, menyertai jendela aman yang mengikutinya.

## v1.7.0

Serantau v1.7.0 menambahkan bunyi pendaratan, mendetailkan tas kurir, menjaga reset data, dan memperbaiki spawn power-up di dalam baris penuh. Aturan gameplay tidak berubah.

## Peningkatan

- **Bunyi pendaratan.** Menyentuh tanah setelah lompat kini membunyikan bunyi rendah lembut di bawah debu pendaratan dan squash, sehingga pendaratan terasa berbobot. Bunyi mengikuti volume efek dan pengaturan bisu.
- **Tas kurir yang detail.** Tas kini menggambar tali bersilang dan garis kantong depan, bukan lagi dua nada datar.
- **Reset yang tidak bersenjata sendiri.** Reset data dua langkah kini tidak bersenjata sendiri setelah 4 detik, sehingga reset yang bersenjata tidak lagi menunggu tanpa batas di balik layar Pengaturan.

## Perbaikan bug

- **Power-up yang tak terjangkau.** Power-up bisa spawn pada jalur dan jarak yang sama dengan baris penuh, sehingga hanya bisa diambil dengan menabrak. Kini power-up bergeser menjauhi baris penuh persis seperti paket. Ditemukan oleh test keamanan spawn 50 seed.

## v1.6.0

Serantau v1.6.0 menambahkan pose lemparan pengantaran dan langkah kaki mengikuti permukaan, memperdalam lapisan horizon, dan memperbaiki spacing rintangan sesudah gerbang map yang ditemukan oleh soak test spawn baru. Aturan gameplay tidak berubah.

## Peningkatan

- **Pose lemparan.** Saat pengantaran berhasil, lengan di sisi rumah terangkat ke luar dalam follow-through sementara paket melengkung ke pintu.
- **Horizon berlapis.** Bukittinggi mendapat punggung gunung yang lebih pucat di belakang bukitnya, dan Jakarta mendapat skyline yang lebih jauh dan terang di belakang gedung utamanya.
- **Malam yang lebih jelas.** Garis tepi rintangan digambar 1,6 kali lebih tebal pada malam dan badai, dan halo emas berdenyut mengelilingi rumah pengantaran begitu masuk jangkauan lempar. Denyutnya stabil saat kurangi gerakan aktif.
- **Langkah kaki mengikuti permukaan.** Langkah kaki kini terdengar lebih lembut di rumput Bukittinggi dan lebih berat di aspal Jakarta, mengikuti map aktif.

## Perbaikan bug

- **Spacing gerbang.** Sesudah gerbang map, baris rintangan baru pertama bisa mendarat hampir menimpa baris sebelumnya yang didorong mundur, menyisakan nyaris tanpa celah reaksi pada kecepatan tinggi. Spawn kini dilanjutkan 15 m lebih lambat agar spacing baris yang biasa tetap terjaga. Ditemukan oleh soak test spawn 3.600 langkah yang juga mengunci perilaku buffer lompat dan slide sesudah mendarat.

## v1.5.1

Serantau v1.5.1 adalah pass konsistensi kecil atas countdown, suara navigasi, dan pratinjau toko. Aturan gameplay tidak berubah.

## Peningkatan

- **Countdown power-up dalam detik bulat.** HUD kini menampilkan sisa waktu ojek dan magnet dalam detik bulat ("Ojek 6 dtk"), bukan lagi format desimal titik yang bertabrakan dengan gaya koma yang dipakai di bagian lain UI Bahasa Indonesia.
- **Navigasi kembali yang berbunyi.** Esc, P, dan tombol Back Android kini membunyikan klik dan suara kembali yang sama dengan tombol di layar saat pause, lanjut, dan kembali ke menu.
- **Pratinjau toko yang lebih hidup.** Kurir berpakaian terpasang kini bergoyang lembut di pratinjau toko. Goyangan berhenti sepenuhnya saat kurangi gerakan aktif.

## v1.5.0

Serantau v1.5.0 melengkapi umpan balik percobaan pengantaran dan memoles layar toko dan koleksi. Aturan gameplay tidak berubah.

## Peningkatan

- **Umpan balik jalur salah.** Melempar ke arah rumah saat berlari di jalur yang salah kini menampilkan banner "Pindah ke jalur rumah dulu." dan membunyikan nada miss. Percobaan itu sebelumnya senyap.
- **Slider volume yang berbunyi.** Melepas slider volume kini membunyikan pratinjau klik pada volume efek yang baru diatur, sehingga hasilnya langsung terdengar.
- **Makanan yang belum ditemukan lebih jelas.** Entri koleksi yang belum ditemukan kini menampilkan paket misteri bergaris dengan tanda tanya, bukan lagi tiga keping pudar, dan ikon makanan membesar dari 54 px menjadi 76 px.
- **Pratinjau toko yang lebih besar.** Kurir dengan pakaian terpasang di toko digambar lebih besar agar warna seragam, tas, dan topi lebih mudah dinilai sebelum membeli.

## v1.4.0

Serantau v1.4.0 memoles rendering dunia, pose karakter, ikon HUD, dan umpan balik pengantaran. Aturan gameplay tidak berubah.

## Peningkatan

- **Langit dan skyline yang lebih halus.** Gradien langit kini bertransisi lewat 48 langkah, bukan lagi 10 band yang terlihat jelas. Gedung Jakarta bervariasi halus dalam shadenya, dan bukit Bukittinggi mendapat faset berbayang pada satu lereng.
- **Pose lompat dan meluncur yang lebih jelas.** Kaki di udara kini tertekuk dalam langkah asimetris, dan kaki meluncur menjulur rendah dan lebar, tidak lagi tersembunyi di balik tas, sehingga kedua pose terbaca jelas dari belakang.
- **Ikon HUD yang lebih besar.** Koin kini berupa cakram penuh dengan titik di tengah, dan kedua ikon HUD membesar dari 26 px menjadi 34 px.
- **Suara umpan balik miss.** Melewati rumah pengantaran tanpa mengantar dan melempar terlalu dini kini membunyikan nada miss turun yang lembut. Kedua kasus itu sebelumnya senyap.

## v1.3.1

Serantau v1.3.1 adalah pass poles antarmuka kecil. Gameplay tidak berubah.

## Peningkatan

- **Toggle yang lebih jelas.** Checkbox Pengaturan kini menggambar kotak terisi dan kotak garis yang besarnya mengikuti ukuran teks, dengan jarak lebih lebar sebelum label, bukan lagi ikon tema bawaan yang kecil.
- **Koleksi yang terpusat.** Koleksi oleh-oleh kini berada di tengah layar seperti Pengaturan dan Cara Bermain, tidak lagi menyisakan bagian tengah yang kosong. ScrollContainer yang tidak terpakai dihapus karena koleksi memang berisi dua makanan berdasarkan desain.

## v1.3.0

Serantau v1.3.0 adalah pass penyempurnaan atas keterbacaan dan konsistensi, ditambah tooling build yang diperbarui. Gameplay tidak berubah.

## Peningkatan

- **Pengaturan yang terbaca.** Opsi yang tercentang kini memakai warna teks gelap yang sama dengan yang belum tercentang. Label musik, efek suara, dan getaran sebelumnya memudar ke hampir putih saat toggle-nya aktif.
- **Panel yang terpusat.** Konten Pengaturan dan Cara Bermain kini berada di tengah layar, tidak lagi menyisakan separuh bawah yang kosong.
- **Loudness sample yang rata.** Kedelapan sample Kenney kini disamakan RMS-nya dengan batas peak, sehingga jingle pengantaran dan pembukaan tidak lagi terdengar lebih keras daripada sweep power-up.

## Perbaikan bug

- **Label pengaturan tak terlihat.** Warna font untuk keadaan tercentang belum diatur, sehingga tiga toggle yang default-nya aktif hampir tak terbaca di panel krem.

## v1.2.0

Serantau v1.2.0 meningkatkan tipografi antarmuka dan efek suara inti dengan aset bebas berlisensi. Gameplay tidak berubah.

## Peningkatan

- **Tipografi Baloo 2.** Menu, teks HUD, tombol, dan pengaturan kini memakai Baloo 2, SemiBold untuk teks isi dan ExtraBold untuk judul panel. Font disubset ke karakter yang dipakai UI, jadi hanya menambah sekitar 84 KB.
- **Efek suara dari sample.** Klik, jingle pengantaran dan pembukaan, tiga sweep power-up, dan dentuman tabrak kini memakai sample Kenney di bawah CC0, dikreditkan di `assets/audio/CREDITS.txt`. Musik, langkah kaki, lompatan, dan umpan balik sangat sering lainnya tetap digenerate di kode.

## v1.1.0

Serantau v1.1.0 adalah poles mendalam atas rasa bermain, dunia, antarmuka, dan audio, tetap dengan fitur yang sama.

## Fitur baru

- **Kontrol volume.** Musik dan efek kini punya slider sendiri di Pengaturan, ditambah toggle kurangi gerakan untuk guncangan layar, garis kecepatan, dan transisi panel.

## Peningkatan

- **Pola rintangan lebih kaya.** Setiap tier jarak punya lebih banyak pola terperiksa, tiga pola panduan mengajarkan lompat, meluncur, dan pindah jalur di awal setiap lari, dan kepadatan pola kini mengikuti kurva jarak.
- **Banner lebih jelas.** Peringatan cuaca mengalahkan pengumuman map dan waktu lewat antrean prioritas kecil, sehingga pesan penting tidak pernah tertimpa.
- **Karakter lebih hidup.** Anggota badan dua segmen, badan bergoyang dan condong mengikuti kecepatan, miring saat pindah jalur, squash dan stretch, pose meluncur yang bercampur halus, tumpukan paket yang elastis, lompatan perayaan saat pengantaran, dan warna aksen item toko yang dipakai di seragam, tas, dan topi.
- **Dunia yang hidup.** Warna langit dan matahari atau bulan kini bertransisi halus antar fase waktu, malam mendapat bintang dan jendela Jakarta yang menyala, Bukittinggi mendapat terasering, hujan membawa genangan dan cipratan, dan badai meniupkan daun melintasi jalan.
- **Antarmuka yang dipoles.** Panel muncul dengan fade, baris HUD mendapat ikon koin dan paket, toko mempratinjau pakaian terpasang pada patung kurir, kartu koleksi menggambar makanan daerahnya, dan layar selesai menghitung naik statistiknya dengan selebrasi rekor baru.
- **Audio yang bermotivasi.** Empat aransemen musik mengikuti waktu dalam sehari, langkah kaki mengikuti irama lari, lemparan dan nyaris tabrakan berbunyi whoosh, dan setiap power-up punya motif sendiri.

## v1.0.3

Serantau v1.0.3 adalah perombakan visual dan animasi atas gameplay yang sudah ada.

## Peningkatan

- **Jarak yang terbaca.** Posisi tanah, lebar jalan, dan ukuran objek kini memakai satu kurva perspektif yang sama, sehingga ukuran rintangan di layar selalu sesuai dengan jaraknya.
- **Animasi pemain yang hidup.** Anggota badan dua segmen dengan tekukan lutut dan siku, badan bergoyang dan condong ke depan, miring saat pindah jalur, squash saat mendarat, stretch saat melompat, pose meluncur yang bercampur halus, dan tumpukan paket yang tertinggal mengikuti gerakan.
- **Jalan yang bergerak.** Pita rumput bergerak, striping tepi, properti tepi jalan lebih rapat, paralaks awan lebih cepat, garis kecepatan pada kecepatan tinggi, kemunculan objek yang memudar dari kabut horizon, dan paket yang terlihat melengkung dari punggungmu ke rumah tujuan.
- **Menu utama ala game.** Dunia penuh tampil di belakang lockup judul, dengan chip dompet dan rekor, tombol MAIN emas berdenyut dengan ikon play, dan tombol pill berikon untuk cara bermain, toko, koleksi, dan pengaturan.

## Perbaikan bug

- **Tunda swipe pertama.** Pindah jalur pertama setelah lari dimulai tidak lagi menunggu timer jalur.

## v1.0.2

Serantau v1.0.2 adalah penyempurnaan performa dan integrasi Android atas fitur yang sudah ada.

## Peningkatan

- **Unduhan lebih ringan.** Rilis Android sekarang terpisah per arsitektur arm64-v8a dan armeabi-v7a, kira-kira separuh ukuran APK universal.
- **Integrasi Android lebih dalam.** HUD dan panel menghormati area aman display cutout, musik berhenti saat jeda atau aplikasi di latar belakang, dan ikon launcher memakai varian adaptif foreground, background, dan monochrome dengan ikon splash bermerek.
- **Frame lebih lancar.** Penggambaran elips tidak lagi mengalokasikan memori per frame, dunia tidak digambar ulang saat jeda, teks HUD hanya berubah saat nilai berubah, dan pengambilan item diblokir selama animasi crash.

## v1.0.1

Serantau v1.0.1 memoles mark merek agar lebih tajam pada ukuran kecil.

## Peningkatan

- **Logo yang dipoles.** Goresan mark lebih tebal, berlian emas lebih besar, subtitle terbaca jelas, margin lockup seimbang, dan goresan tegas yang sama pada ikon aplikasi.

## v1.0.0

Serantau v1.0.0 adalah endless runner Android offline yang lengkap tentang menumpuk dan mengantar paket keliling Indonesia.

## Fitur baru

- **Runner tiga jalur.** Kontrol geser atau keyboard untuk jalur, melompati rintangan rendah, dan meluncur di bawah rintangan tinggi.
- **Pengantaran paket.** Tumpuk sampai 10 paket, lempar ke rumah yang menyala, dan dapatkan bonus tumpukan, waktu, dan cuaca.
- **Dua daerah.** Bukittinggi dan Jakarta berganti setiap 500 meter melalui gapura selamat datang dengan paket spesial khas daerah.
- **Waktu dan cuaca.** Pagi, siang, sore, dan malam berpadu dengan siklus cerah, hujan, dan badai yang membayar bonus pengantaran.
- **Power-up.** Melaju kebal bersama Ojek Tumpangan, tahan satu tabrakan dengan Jas Hujan, atau tarik paket dengan Magnet Paket.
- **Toko dan koleksi.** Belanjakan rupiah lokal untuk seragam, tas, dan topi kosmetik, lalu buka keripik sanjai dan kerak telor.
- **Progres lokal.** Dompet, rekor, kosmetik, koleksi, dan pengaturan tersimpan offline di perangkat.

## Peningkatan

- **Build native bertanda tangan.** Rilis bertag menerbitkan APK Android bertanda tangan dan exe Windows hasil build CI.
- **Identitas orisinal.** Logo dan ikon Serantau yang disediakan dipakai di menu, boot splash, dan ikon launcher Android.
- **Audio tanpa biaya.** Musik dan efek suara dihasilkan dalam kode, sehingga APK tidak membawa paket aset berbayar.
