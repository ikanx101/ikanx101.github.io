---
date: 2026-12-23T08:00:00-01:00
title: "Timbangan yang Berbeda: Menyetarakan Hasil Phone Survey dengan Survei Tatap Muka"
categories:
  - Blog
tags:
  - Market Research
  - Survei
  - Propensity Score
  - Regresi Logistik
  - Bootstrap
  - R
  - Data Science
---

Bayangkan Anda menimbang badan setiap tiga tahun sekali.

Tahun pertama, Anda menimbang di klinik. Tiga tahun kemudian, Anda menimbang di timbangan murah di rumah. Tiga tahun setelahnya, Anda kembali ke klinik.

Hasilnya seperti ini: **60 kg → 68 kg → 61 kg.**

Apakah Anda benar-benar naik 8 kg lalu turun lagi 7 kg? Atau, jangan-jangan, **timbangan di rumah itu memang selalu "melebih-lebihkan"?**

Pertanyaan seperti ini ternyata sangat sering muncul di dunia *market research*. Riset yang sama dilakukan berkali-kali selama bertahun-tahun, tetapi **cara pengambilan datanya tidak selalu sama**. Lalu suatu hari, _top management_ meminta satu hal yang kedengarannya sederhana:

> **"Tolong bandingkan hasilnya *head-to-head* dari tahun ke tahun."**

Di tulisan ini saya ingin berbagi bagaimana saya menjawab permintaan itu.

---

## Merek Minuman **"Sejuk"**

Perkenalkan merek minuman buah **Sejuk** milik perusahaan fiktif **PT Kira-Kira Makmur**. Di tulisan ini, Sejuk punya dua pesaing (juga fiktif): **Oranyo** dan **Jusbro**.

> **Semua angka di tulisan ini adalah data *dummy*** yang saya _generate_ dengan __R__. **Tidak mewakili perusahaan atau merek mana pun**. 

PT Kira-Kira Makmur rutin melakukan riset *brand health* untuk Sejuk. Masalahnya, tiga riset terakhir dilakukan dengan tiga cara yang berbeda:

| Tahun | Cara survei | Wilayah | Responden | % pelajar/mahasiswa | % usia 13-19 |
|---|---|---|---|---|---|
| 2019 | Tatap muka, rumah ke rumah (acak) | DKI Jakarta saja | 230 | 17% | 9% |
| 2022 | Telepon, responden berantai (*snowball*) karena masih pandemi | 4 wilayah | 450 | 13% | 11% |
| 2026 | Tatap muka, dicegat di lokasi ramai (*central location*) | 4 wilayah | 320 | 31% | 18% |

Riset 2022 dilakukan lewat telepon (ingat, saat itu masih masa pandemi). Respondennya dicari secara **berantai**: setiap responden diminta mengajak kenalannya untuk menjadi responden berikutnya. Cara ini dikenal sebagai ***snowball sampling***, seperti bola salju yang menggelinding dan makin besar.

Lalu muncullah masalah ketika ketiga hasil riset disandingkan:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g1-lonjakan-mentah.png)

_Bar chart_ oranye (riset telepon 2022) **selalu paling tinggi**. Minum Sejuk dalam sebulan terakhir melonjak dari 50% ke 72%, lalu anjlok ke 36%. Persentase *promoter* naik dari 29% ke 42%, lalu turun lagi ke 35%.

Yang paling mencurigakan adalah batang paling kanan: **"pernah minum Oranyo"**, yaitu merek *pesaing*. Angka "pernah minum" seharusnya hampir tidak mungkin naik-turun secepat itu. Orang yang pernah minum Oranyo di tahun 2022 tidak akan tiba-tiba "lupa pernah minum" di tahun 2026.

Kalau angka merek pesaing pun ikut melonjak di tahun yang sama, kemungkinan besar yang berubah bukan pasarnya, melainkan **timbangannya**.

---

## Kenapa cara survei bisa mengubah angka?

Setidaknya ada dua penyebab.

**Pertama: SIAPA yang ditanya.**

Komposisi responden ketiga riset berbeda. Riset telepon 2022 punya pelajar/mahasiswa jauh lebih sedikit (13%) dibanding riset 2026 (31%). Riset 2019 hanya dilakukan di Jakarta. Kalau kelompok yang berbeda punya kebiasaan minum yang berbeda, maka angka totalnya pasti ikut bergeser.

Selain itu, responden berantai cenderung **mirip satu sama lain**. Teman mengajak teman, dan teman kita biasanya punya selera yang mirip dengan kita.

**Kedua: BAGAIMANA ditanyanya.**

Lewat telepon, orang cenderung lebih mudah menjawab *"iya"*. Tidak ada kartu bantu bergambar, jawabannya lebih cepat, dan ada dorongan untuk terlihat menyenangkan di mata pewawancara. Dalam literatur survei, gejala ini dikenal sebagai *acquiescence bias* dan *social desirability bias*.

Masalah pertama bisa diatasi dengan **menyamakan komposisi responden**. Masalah kedua tidak bisa; ia harus **diukur besarnya**, lalu dikoreksi.

Mari kita bahas satu per satu.

---

## Langkah 1: Menyamakan komposisi responden

Riset 2026 saya jadikan **acuan**, karena ia yang terbaru dan dilakukan secara tatap muka. Tujuannya: membuat responden 2019 dan 2022 "berperilaku" seolah-olah komposisinya sama dengan responden 2026.

Caranya dengan **pembobotan** (*weighting*). Kalau pelajar di riset 2022 terlalu sedikit, maka suara setiap pelajar di 2022 dihitung lebih dari satu. Kalau karyawan terlalu banyak, maka suaranya dihitung kurang dari satu.

Masalahnya, karakteristik responden tidak cuma pekerjaan. Ada gender (2 kelompok), usia (6 kelompok), kelas ekonomi (4 kelompok), pekerjaan (5 kelompok), dan wilayah (4 kelompok). Kalau semuanya dikombinasikan, ada 2 × 6 × 4 × 5 × 4 = **960 kombinasi**, sementara respondennya hanya ratusan. Sebagian besar kombinasi pasti kosong.

Di sinilah ***propensity score*** berguna.

Idenya begini: saya gabungkan responden 2022 dan 2026, lalu membuat model regresi logistik yang mencoba **menebak**, dari karakteristiknya saja, apakah seorang responden berasal dari riset 2026 atau 2022.

- Responden 2022 yang "sangat mirip" responden 2026 (model mengira ia dari 2026) diberi **bobot besar**.
- Responden 2022 yang "khas 2022" (model yakin ia dari 2022) diberi **bobot kecil**.

Secara matematis, bobot responden 2022 adalah **p / (1 − p)**, dengan **p** adalah peluang (menurut model) bahwa responden tersebut berasal dari riset 2026. Bobot yang terlalu ekstrem saya potong di persentil ke-99 agar tidak ada satu responden pun yang terlalu dominan.

Hasilnya:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g2-komposisi-bobot.png)

_Bar chart_ hijau (2022 setelah dibobot) sekarang **hampir persis sama** dengan batang biru (acuan 2026), baik untuk pekerjaan maupun usia. Padahal pembobotannya dilakukan sekaligus untuk lima karakteristik.

Untuk melihat semua karakteristik sekaligus, para statistikawan biasa memakai grafik yang disebut ***love plot***:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g3-love-plot.png)

Setiap baris adalah satu karakteristik. Titik oranye menunjukkan seberapa jauh komposisinya dari acuan 2026 **sebelum** dibobot, titik hijau **sesudah** dibobot. Aturan praktisnya, selisih di bawah 0,1 dianggap seimbang.

Sebelum dibobot, banyak titik oranye berada jauh di luar zona hijau, terutama pelajar/mahasiswa dan usia 13-19 tahun. Sesudah dibobot, hampir semuanya masuk zona aman.

Tentu ada "harganya". Pembobotan membuat sebagian responden lebih berpengaruh dari yang lain, sehingga ukuran sampelnya **secara efektif** menjadi lebih kecil:

| Tahun | Responden | Responden efektif setelah dibobot | Bobot terbesar |
|---|---|---|---|
| 2019 | 230 | 182 | 2,77 |
| 2022 | 450 | 329 | 3,34 |
| 2026 | 320 | 320 | 1,00 |

Ini wajar dan masih dalam batas yang bisa diterima.

> Catatan: riset 2019 hanya dilakukan di Jakarta, sehingga wilayah tidak bisa dipakai saat membobot data 2019. Perbedaan antarwilayah ditangani di langkah berikutnya, dengan memasukkan wilayah ke dalam model regresi. Efek wilayah dipelajari dari data 2022 dan 2026 yang mencakup empat wilayah.

---

## Langkah 2: Mengukur "efek telepon"

Setelah komposisi responden disamakan, sekarang masalah kedua: **seberapa besar survei telepon "melebih-lebihkan" jawaban?**

Kesulitannya, kita tidak punya riset tahun 2022 yang dilakukan secara tatap muka. Kita tidak tahu angka 2022 "yang seharusnya".

Tetapi kita punya sesuatu yang cukup berharga: **dua riset tatap muka yang mengapit riset telepon.** Satu di 2019, satu di 2026.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g4-dua-titik.png)

Idenya sederhana: kalau di 2019 angkanya 51% dan di 2026 angkanya 36%, maka **seandainya** riset 2022 dilakukan secara tatap muka, angkanya kira-kira ada di garis putus-putus, yaitu sekitar 45%. Kenyataannya, riset telepon menghasilkan 74%.

Selisih antara 74% dan 45% itu berisi dua hal yang bercampur:

1. **Efek telepon**, yang ingin kita ukur.
2. **Gejolak pasar yang nyata.** Bisa saja di tahun 2022 Sejuk memang sedang naik daun karena kampanye iklan, misalnya.

Bagaimana memisahkan keduanya?

Kuncinya adalah melihat **banyak indikator sekaligus**. Efek telepon seharusnya mendorong semua pertanyaan *sejenis* ke arah yang sama dan dengan besaran yang mirip. Sementara gejolak pasar sifatnya acak: ada indikator yang naik, ada yang turun.

Maka, efek metode saya hitung sebagai **rata-rata selisih** dari indikator-indikator dalam satu **keluarga pertanyaan**:

- **Ingatan merek**: merek pertama yang diingat (*top of mind*) dan merek pilihan utama.
- **Konsumsi & rekomendasi**: pernah minum, minum dalam setahun/sebulan terakhir, *promoter*, serta pernah minum merek pesaing.

Indikator yang angkanya sudah mendekati 100% (seperti "pernah minum Sejuk") tidak saya pakai untuk menghitung rata-rata, karena angkanya "mentok di plafon" dan tidak bisa naik lebih jauh lagi.

Semua perhitungan selisih ini dilakukan di skala **log-odds** (skala yang dipakai regresi logistik), bukan di skala persen. Alasannya: naik dari 50% ke 60% dan naik dari 90% ke 100% bukanlah "kenaikan yang setara", walaupun selisihnya sama-sama 10 poin.

Hasilnya:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g5-efek-metode.png)

Lihat: **semua titik berada di sebelah kanan garis nol.** Tanpa terkecuali, semua indikator "melambung" saat ditanyakan lewat telepon, termasuk indikator untuk merek pesaing.

| Keluarga pertanyaan | Efek metode (log-odds) | Rentang 95% | Peluang menjawab "ya" (kali lipat) |
|---|---|---|---|
| Ingatan merek | 0,39 | 0,21 s.d. 0,57 | **1,5x** |
| Konsumsi & rekomendasi | 0,79 | 0,59 s.d. 0,95 | **2,2x** |

Cara membacanya: lewat telepon, peluang (*odds*) seorang responden menjawab "ya" untuk pertanyaan konsumsi dan rekomendasi sekitar **2,2 kali lipat** dibanding jika ia ditanya secara tatap muka. Untuk pertanyaan ingatan merek, sekitar **1,5 kali lipat**.

Masuk akal bahwa efeknya lebih besar untuk pertanyaan konsumsi. Menjawab *"iya, saya minum Sejuk bulan lalu"* jauh lebih "murah" daripada menyebutkan sendiri nama merek yang pertama kali terlintas di kepala.

### Bonus: karena datanya simulasi, kita bisa mengecek jawabannya

Ini salah satu keuntungan bermain dengan data *dummy*: saya tahu **jawaban yang sebenarnya**. Saat membangkitkan data, saya sengaja menanamkan efek telepon sebesar 1,3x (ingatan merek) dan 2,0x (konsumsi & rekomendasi).

Metode di atas menghasilkan estimasi 1,5x dan 2,2x. Sedikit lebih tinggi, tetapi nilai sebenarnya **masih berada di dalam rentang keyakinan 95%**. Artinya metodenya bekerja dengan cukup baik, walaupun tidak sempurna. Hal ini wajar, karena saya juga menanamkan "gejolak pasar" yang acak di tahun 2022, dan gejolak itu tidak bisa dipisahkan 100% dari efek telepon.

---

## Langkah 3: Mengoreksi angka 2022

Setelah efek metode diketahui, langkah terakhir cukup sederhana: **kurangi efek telepon tersebut dari setiap responden 2022**.

Secara teknis, untuk setiap indikator saya membuat model regresi logistik berbobot:

> **log-odds(menjawab "ya") = konstanta + efek tahun + efek gender + efek usia + efek kelas ekonomi + efek pekerjaan + efek wilayah**

Lalu saya memprediksi peluang setiap responden **acuan 2026** menjawab "ya" seandainya ia disurvei di tahun 2022, dikurangi efek metode keluarga pertanyaannya, lalu dirata-rata. Teknik ini disebut **standardisasi** (atau *g-computation*): semua tahun "dibaca" menggunakan kumpulan responden yang sama.

Untuk mendapatkan rentang keyakinan, seluruh proses di atas (mulai dari pembobotan, model logistik, sampai menghitung efek metode) saya ulang **400 kali** dengan sampel yang diambil ulang secara acak (*bootstrap*).

Hasilnya:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post31_phonevshth/g6-hasil-tren.png)

Lingkaran oranye adalah angka telepon mentah. Titik hijau adalah angka 2022 yang sudah **setara tatap muka**. Sekarang trennya jauh lebih masuk akal.

Tabel lengkapnya:

| Indikator | 2019 | 2022 telepon (mentah) | 2022 setara tatap muka | Rentang 95% | 2026 |
|---|---|---|---|---|---|
| Sejuk = merek minuman jeruk pertama diingat | 30% | 33% | **28%** | 23%–33% | 30% |
| Sejuk = merek jeruk serbuk pertama diingat | 73% | 76% | **70%** | 65%–75% | 65% |
| Sejuk = pilihan utama minuman jeruk | 42% | 48% | **43%** | 37%–49% | 44% |
| Sejuk = pilihan utama jeruk serbuk | 76% | 81% | **76%** | 71%–81% | 67% |
| Pernah minum Sejuk | 94% | 96% | **91%** | 87%–96% | 94% |
| Minum Sejuk dalam 1 tahun terakhir | 68% | 86% | **79%** | 75%–84% | 69% |
| Minum Sejuk dalam 1 bulan terakhir | 51% | 72% | **57%** | 51%–64% | 36% |
| Promoter Sejuk (sangat merekomendasikan) | 39% | 42% | **27%** | 22%–33% | 35% |
| Pernah minum Oranyo (pesaing) | 72% | 74% | **58%** | 53%–65% | 61% |
| Pernah minum Jusbro (pesaing) | 79% | 89% | **79%** | 74%–84% | 81% |

*Angka 2019 dan 2026 di tabel ini sudah distandardisasi ke profil responden 2026, sehingga bisa sedikit berbeda dari angka mentahnya.*

---

## Lalu, apa ceritanya?

Dengan angka yang sudah setara, cerita yang muncul ternyata cukup berbeda dari cerita angka mentah:

1. **Ingatan merek Sejuk relatif stabil.** *Top of mind* kategori minuman jeruk berkisar di 28%-30% selama tujuh tahun. Lonjakan di 2022 ternyata hanya ilusi metode.
2. **Konsumsi Sejuk memang sempat naik di 2022, tetapi tidak setinggi yang dikira.** Minum dalam sebulan terakhir naik dari 51% ke 57%, bukan ke 72%. Dan yang lebih penting: **penurunan ke 36% di tahun 2026 itu nyata**, dan perlu dicari penyebabnya.
3. **Sejuk sebagai pilihan utama jeruk serbuk mulai tergerus** (76% → 67%), bukan "jatuh bebas" dari 81% seperti yang terlihat di data mentah.

Bandingkan dengan kesimpulan kalau kita membaca data mentah: *"2022 adalah masa keemasan Sejuk, lalu semuanya ambruk."* Kesimpulan seperti itu bisa membuat manajemen mengejar strategi tahun 2022 yang sebenarnya tidak pernah sesukses itu.

---

## Limitasi dan Asumsi

Supaya _fair_, metode ini bersandar pada beberapa asumsi yang perlu disampaikan secara terbuka:

- **Riset rumah ke rumah (2019) dan *central location* (2026) dianggap sama-sama "standar tatap muka".** Padahal keduanya juga berbeda. Kalau ada perbedaan di antara keduanya, maka perbedaan itu ikut masuk ke dalam garis tren.
- **Tren pasar 2019 → 2026 dianggap mulus** (garis lurus di skala log-odds). Kalau di tahun 2022 terjadi lonjakan pasar yang besar *untuk semua indikator sekaligus*, metode ini akan salah mengira lonjakan itu sebagai efek telepon.
- **Pembobotan hanya bisa mengoreksi karakteristik yang tercatat.** Bias *snowball* yang tidak tercatat, misalnya responden yang saling mengajak karena sama-sama penggemar Sejuk, tidak bisa dibobot. Sisa bias ini ikut "terbawa" ke dalam angka efek metode.
- **Riset 2019 hanya di Jakarta.** Penyetaraannya ke empat wilayah bergantung pada efek wilayah yang dipelajari dari tahun-tahun lain. Ini sebabnya rentang keyakinan angka 2019 paling lebar.
- **Pertanyaannya harus benar-benar sama.** Di dunia nyata, kuesioner sering berubah sedikit dari tahun ke tahun. Langkah paling membosankan (dan paling penting) sebelum semua perhitungan ini adalah memastikan setiap indikator punya definisi yang sama di ketiga riset.

---

`if you find this article helpful, support this blog by clicking the ads`