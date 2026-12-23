---
date: 2026-12-23T07:00:00-01:00
title: "Bikin Target _All Time High_? Coba Hitung Mundur Dulu"
categories:
  - Blog
tags:
  - Market Research
  - Forecast
  - Perencanaan Bisnis
  - Backcasting
  - Simulasi
  - R
  - Data Science
---

Akhir tahun begini biasanya identik dengan satu hal di kantor: **rapat perencanaan tahun depan.**

Dan di hampir setiap rapat perencanaan yang pernah saya ikuti, selalu ada satu _slide_ yang wajib muncul. Isinya tabel target penjualan beberapa tahun ke depan. Angkanya naik rapi dari tahun ke tahun, lalu di ujung paling kanan ada tulisan besar berwarna merah: ***All Time High*** **(ATH)**.

Semua orang mengangguk. Angkanya enak dilihat.

Lalu biasanya saya iseng bertanya:

> _"Angka tahun 2029 ini dapatnya dari mana ya?"_

Jawaban yang paling sering saya dengar: _"Ditarik garis aja dari sekarang ke target, Mas. Dibagi rata."_

Nah, di situ masalahnya. Angka tahun-tahun di tengah itu **ditulis**, bukan **dihitung**. Akibatnya, kita tidak bisa memeriksa apakah angka itu masuk akal atau tidak. Dan kalau nanti meleset, kita juga tidak tahu bagian mana yang meleset.

Di tulisan ini, saya ingin mencoba cara sebaliknya: **mulai dari target, lalu hitung mundur**. _Cekidot!_

---

## Kenalan lagi dengan "Sejuk"

Supaya contohnya tidak mengawang-awang, saya bikin perusahaan fiktif bernama **PT Kira-Kira Makmur**. Produknya minuman serbuk bermerek **Sejuk**. Merek ini masih sama dengan [artikel saya sebelumnya](https://ikanx101.com/blog/telepon-vs-tatap-muka/).

> **Semua angka di tulisan ini adalah data _dummy_** yang saya buat sendiri pakai R. Tidak mewakili perusahaan atau merek mana pun (apalagi tempat saya bekerja saat ini ya, _hehe_). 

Ceritanya begini:

- Penjualan Sejuk naik dari 600 juta _sachet_ di 2017 sampai puncaknya di **820 juta _sachet_ pada 2022**. Inilah ATH-nya.
- Setelah itu, penjualannya turun empat tahun berturut-turut sampai **700 juta _sachet_ di 2026**.
- Manajemen lalu pasang mimpi besar: **ATH baru sebesar 1.000 juta _sachet_ di 2035.**

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post30_ATH/g1-jurang-target.png)

Garis merah putus-putus adalah jalur yang dibutuhkan. Artinya Sejuk harus tumbuh **sekitar 4% setiap tahun, sembilan tahun berturut-turut.**

Garis abu-abu adalah kalau Sejuk tumbuh seperti biasanya (rata-rata sekitar 2% per tahun). Di 2035, ia "cuma" sampai **836 juta**. Memang sudah melewati ATH lama, tapi masih jauh dari target 1.000 juta.

Biasanya, sampai di sini dokumen perencanaan sudah selesai. Garis merahnya dibagi per tahun, dimasukkan ke tabel, __beres__.

Tapi mari kita lanjutkan sedikit lagi.

---

## Penjualan itu bukan satu angka

Sebenarnya, angka penjualan itu hasil perkalian dari tiga hal:

> **Penjualan = Jumlah orang di pasar × Persentase yang minum Sejuk × Berapa kali mereka minum dalam setahun**

Kalau pakai istilah _market research_:

> **Sachet = Populasi target × Penetrasi × Frekuensi**

Analogi paling gampang: warung bakso dekat rumah.

> Omzet warung bakso ditentukan oleh tiga hal: berapa banyak orang yang tinggal di sekitar warung, berapa persen dari mereka yang pernah jajan di sana, dan seberapa sering mereka balik lagi. Kalau omzet mau naik, pilihannya juga cuma tiga: pindah ke lokasi yang lebih ramai, cari pelanggan baru, atau bikin pelanggan lama datang lebih sering.

Kalau sejarah Sejuk dipecah pakai rumus ini, hasilnya seperti berikut:

| Tahun | Populasi target (juta) | Penetrasi | Frekuensi (sachet/pengguna/thn) | Sachet (juta) | Pertumbuhan |
|---|---|---|---|---|---|
| 2017 | 128,0 | 9,8% | 48,0 | 600 | - |
| 2018 | 129,3 | 10,1% | 49,0 | 640 | 6,7% |
| 2019 | 130,6 | 10,6% | 50,0 | 690 | 7,8% |
| 2020 | 131,9 | 10,5% | 47,0 | 650 | -5,8% |
| 2021 | 133,2 | 11,1% | 50,0 | 740 | 13,8% |
| **2022** | 134,5 | **11,5%** | **53,0** | **820** | 10,8% |
| 2023 | 135,9 | 11,0% | 52,0 | 775 | -5,5% |
| 2024 | 137,2 | 10,5% | 51,0 | 735 | -5,2% |
| 2025 | 138,6 | 10,2% | 50,5 | 715 | -2,7% |
| 2026 | 140,0 | 10,0% | 50,0 | 700 | -2,1% |

Perhatikan baris 2022. Di tahun ATH itu, Sejuk mencetak dua rekor sekaligus: **penetrasi tertinggi 11,5%** dan **frekuensi tertinggi 53 kali setahun**.

Dua angka ini akan jadi penggaris kita.

---

## Ada berapa cara mencapai 1.000 juta?

Populasi target saya anggap tumbuh 1% per tahun, jadi di 2035 ada sekitar **153 juta orang**. Pertumbuhan ini datang "gratis", tanpa usaha apa-apa. Sisanya harus dikejar dari penetrasi dan frekuensi.

Sekarang pertanyaannya bisa kita balik:

> _Kombinasi penetrasi dan frekuensi seperti apa yang menghasilkan tepat 1.000 juta sachet di 2035?_

Saya ambil tiga contoh:

| Skenario | Populasi target (juta) | Penetrasi | Frekuensi | Sachet (juta) | Dibanding rekor sejarah |
|---|---|---|---|---|---|
| Hari ini (2026) | 140,0 | 10,0% | 50,0 | 700 | - |
| A. Semua dari pengguna baru | 153,1 | 13,1% | 50,0 | 1.000 | Penetrasi 14% di atas rekor |
| B. Semua dari minum lebih sering | 153,1 | 10,0% | 65,3 | 1.000 | Frekuensi 23% di atas rekor |
| C. Campuran | 153,1 | 12,0% | 54,4 | 1.000 | Penetrasi 4%, frekuensi 3% di atas rekor |

Sebenarnya kombinasinya ada tak terhingga banyaknya, dan semuanya berada di satu garis. Coba lihat peta berikut:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post30_ATH/g2-peta-kombinasi.png)

Cara bacanya:

- **Titik biru** adalah posisi Sejuk hari ini.
- **Kotak putus-putus** adalah wilayah yang pernah dicapai Sejuk sepanjang 2017–2026. Anggap saja ini "zona yang sudah terbukti bisa".
- **Garis merah** adalah semua kombinasi yang menghasilkan 1.000 juta _sachet_.

Lihat baik-baik: **garis merahnya sama sekali tidak menyentuh kotak.**

_Lho_, apa maksudnya?

> Artinya, tidak ada satu pun kombinasi yang pernah dicapai Sejuk yang cukup untuk target 2035. **Sejuk harus pergi ke wilayah yang belum pernah ia datangi sebelumnya**.

Menurut saya, kalimat ini jauh lebih jujur daripada sekadar "tumbuh 4% per tahun". Dan yang lebih penting, kalimat ini **bisa didiskusikan**:

- **Skenario A** berarti Sejuk harus menambah sekitar **6 juta pengguna baru**. Dari mana? Usia berapa? Kota mana?
- **Skenario B** berarti setiap pengguna harus minum Sejuk **15 kali lebih banyak per tahun** dibanding sekarang. Kapan? Di momen apa yang hari ini belum terisi?
- **Skenario C** kedengarannya paling ringan. Tapi tetap saja, dua-duanya harus **melewati rekor terbaiknya sekaligus**.

---

## Sekarang angka tahunannya dihitung, bukan ditulis

Ini bagian yang menurut saya paling penting.

Misalkan kita pilih skenario C. Angka _sachet_ setiap tahun sekarang tidak lagi ditulis begitu saja. Ia **muncul dari perkalian** populasi, penetrasi, dan frekuensi di tahun tersebut:

| Tahun | Populasi target (juta) | Penetrasi | Pengguna (juta) | Frekuensi | Sachet (juta) | Pertumbuhan |
|---|---|---|---|---|---|---|
| 2026 | 140,0 | 10,00% | 14,0 | 50,0 | 700 | - |
| 2027 | 141,4 | 10,22% | 14,5 | 50,5 | 730 | 4,3% |
| 2028 | 142,8 | 10,44% | 14,9 | 51,0 | 760 | 4,2% |
| 2029 | 144,2 | 10,67% | 15,4 | 51,5 | 792 | 4,1% |
| 2030 | 145,7 | 10,89% | 15,9 | 52,0 | 824 | 4,1% |
| 2031 | 147,1 | 11,11% | 16,3 | 52,5 | 858 | 4,0% |
| 2032 | 148,6 | 11,33% | 16,8 | 52,9 | 892 | 4,0% |
| 2033 | 150,1 | 11,56% | 17,3 | 53,4 | 927 | 3,9% |
| 2034 | 151,6 | 11,78% | 17,9 | 53,9 | 963 | 3,9% |
| 2035 | 153,1 | 12,00% | 18,4 | 54,4 | 1.000 | 3,8% |

Sekilas, kolom _sachet_ di tabel ini mirip sekali dengan tabel target "dibagi rata" yang biasa kita lihat di rapat. Bedanya ada di kolom-kolom sebelah kirinya.

Dengan tabel ini, kita punya **titik periksa** setiap tahun.

Contohnya begini. Di akhir 2028, hasil survei menunjukkan penetrasi Sejuk baru 10,2%, padahal rencananya 10,44%. Dari situ kita langsung tahu dua hal:

1. Kita sudah tertinggal, **jauh sebelum** laporan penjualan akhir tahun keluar.
2. Yang tertinggal adalah **pengguna baru**, bukan frekuensi. Jadi yang perlu dievaluasi adalah program untuk menarik pelanggan baru, bukan program loyalitas.

Bandingkan dengan tabel yang isinya cuma angka _sachet_. Kalau 2028 meleset, yang bisa kita katakan hanyalah _"angkanya kurang"_. Lalu rapat berubah jadi ajang mencari siapa yang salah. _Hehe._

Kalau digambar, jalur skenario C kelihatan seperti ini:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post30_ATH/g3-jalur-komponen.png)

Di sini kelihatan jelas apa yang diminta: penetrasi dan frekuensi Sejuk harus kembali ke rekor 2022 sekitar tahun **2032–2033**, lalu **terus naik melewatinya**.

Padahal kalau kita lihat sejarahnya, setelah mencapai puncak, keduanya justru turun.

---

## Jadi, seberapa mungkin?

Sejauh ini kita baru menghitung apa yang _dibutuhkan_. Pertanyaan berikutnya tentu saja: **seberapa mungkin itu terjadi?**

Cara paling sederhana adalah membandingkan kebutuhan dengan kebiasaan. Grafik berikut menunjukkan pertumbuhan Sejuk setiap tahun, dibandingkan dengan kebutuhan 4% per tahun:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post30_ATH/g5-pertumbuhan-tahunan.png)

Dalam sembilan tahun terakhir, Sejuk **empat kali** tumbuh di atas 4%. Lumayan sebenarnya. Tapi tidak pernah lebih dari **dua tahun berturut-turut**. Sementara target 2035 minta sembilan tahun berturut-turut.

Cara kedua sedikit lebih seru. Saya buat **10.000 kemungkinan masa depan** untuk Sejuk dengan aturan yang sangat sederhana:

> Untuk setiap tahun 2027–2035, pertumbuhannya **diundi** dari pertumbuhan yang pernah terjadi di 2018–2026. Bisa dapat tahun bagus seperti +13,8%, bisa juga dapat tahun jelek seperti −5,8%.

Ibaratnya kita bertanya: _"Kalau sembilan tahun ke depan rasanya mirip sembilan tahun ke belakang, campur aduk antara tahun bagus dan tahun jelek, kira-kira Sejuk mendarat di mana?"_

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post30_ATH/g4-peluang-tembus.png)

Hasilnya:

- Sekitar **48%** masa depan berhasil melewati ATH lama (820 juta). Kurang lebih seperti lempar koin.
- Hanya sekitar **17%** yang berhasil mencapai 1.000 juta. Kira-kira **satu dari enam**.

Apakah 17% itu kabar buruk? Menurut saya tidak juga. Angka ini justru informasi yang sangat berguna, karena ia bilang: **kalau kita bekerja seperti biasa, kemungkinan besar target ini tidak tercapai.**

Supaya tercapai, sembilan tahun ke depan harus _berbeda_ dari sembilan tahun ke belakang. Dan __"berbeda"__ itu harus bisa ditunjuk dengan jelas: program apa, untuk siapa, dan mau menaikkan penetrasi atau frekuensi.

---

## Apa bedanya?

Kalau saya rangkum dalam satu tabel:

| | Cara biasa (angka ditulis) | Hitung mundur (angka dihitung) |
|---|---|---|
| Angka tahun tengah | Ditarik garis, dibagi rata | Hasil perkalian populasi × penetrasi × frekuensi |
| Pertanyaan di rapat | "Bisa nggak?" | "Pengguna barunya dari mana? Minumnya kapan?" |
| Saat meleset | "Angkanya kurang" | "Penetrasi kurang 0,2 poin, frekuensi sudah sesuai" |
| Kapan tahu meleset | Saat laporan penjualan akhir tahun | Saat survei _tracking_ (lebih cepat) |
| Kaitan dengan sejarah | Tidak ada | Bisa dibandingkan dengan rekor terbaik |

Yang saya suka dari cara hitung mundur: **targetnya tidak berubah sama sekali.** Mimpi 1.000 juta tetap 1.000 juta. Yang berubah adalah sekarang kita tahu berapa "harga" yang harus dibayar untuk mimpi itu.

---

## Tapi ada catatannya

Supaya adil, ada beberapa hal yang sengaja saya sederhanakan di sini:

- **Rumusnya sangat sederhana.** Di dunia nyata ada banyak hal lain yang ikut berpengaruh, misalnya ukuran kemasan, harga, distribusi, dan perpindahan konsumen ke merek pesaing. Tapi rumus tiga komponen ini sudah cukup untuk memulai diskusi yang lebih baik.
- **Populasi tumbuh 1% per tahun itu asumsi saya saja.** Kalau mau lebih tepat, ambil dari proyeksi penduduk resmi untuk kelompok usia yang jadi target.
- **Jalur skenario C saya buat naik lurus.** Kenyataannya bisa saja naik cepat di awal (misalnya saat ada produk baru), lalu melambat.
- **Simulasi 10.000 masa depan menganggap masa depan mirip masa lalu.** Kalau ada perubahan besar seperti kategori baru, pesaing baru, atau krisis, peluang 17% itu juga ikut berubah. Bisa naik, bisa turun.

---

## Epilog

Ada tiga hal yang saya pelajari dari latihan kecil ini:

**Pertama**, angka target yang ditulis begitu saja tidak bisa diperiksa. Ia cuma bisa tercapai atau tidak tercapai. Sementara angka yang dihitung dari populasi, penetrasi, dan frekuensi bisa kita periksa setiap tahun, bahkan sebelum laporan penjualan keluar.

**Kedua**, sejarah sendiri adalah penggaris yang paling jujur. Membandingkan target dengan rekor terbaik kita sendiri sering kali lebih bermakna daripada membandingkannya dengan pesaing. Kalau targetnya menuntut kita melewati rekor terbaik, ya sah-sah saja. Asalkan semua orang di ruangan sadar dan sepakat bahwa itulah yang sedang diminta.

**Ketiga**, target ambisius itu bukan masalah. Yang jadi masalah adalah target ambisius yang tidak diterjemahkan. _"ATH di 2035"_ itu kalimat yang bagus untuk motivasi. Tapi _"4,4 juta pengguna baru dan setiap pengguna minum 4 kali lebih banyak per tahun"_ adalah kalimat yang bisa dikerjakan.

---

`if you find this article helpful, support this blog by clicking the ads.`