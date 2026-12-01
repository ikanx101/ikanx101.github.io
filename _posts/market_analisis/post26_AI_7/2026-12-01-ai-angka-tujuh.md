---
date: 2026-12-01T09:00:00-01:00
title: "Kenapa AI Selalu Menjawab Angka 7?"
categories:
  - Blog
tags:
  - Artificial Intelligence
  - LLM
  - Market Research
  - Survey
  - Benford Law
  - Synthetic Data
  - R
  - Statistika
---

Kemarin, saat perhelatan NCODE Meeting 2026, Irma Sutanto, kolega saya, membawakan satu materi terkait AI yang sangat menarik. Alih-alih membawakan bagaimana perkembangan AI di luar sana, ia membawa kami semua untuk bertanya lebih dalam tentang apa itu __kecerdasan__.

Salah satu "kuis" yang diuji coba ke semua peserta adalah:

> Gunakan AI apa pun untuk menjawab pertanyaan: sebutkan satu angka acak dari 1–10.

Kami semua yang hadir di Grand Ballroom langsung mencobanya. Jawaban semua AI yang kami gunakan __sama__, yakni: **7**. Padahal ada yang menggunakan ChatGPT, Gemini, Deepseek, Claude, Grok, dan seterusnya. 

*Kok bisa sama?*

Awalnya saya kira itu kebetulan. Tapi kalau seisi ruangan mendapat jawaban yang sama, itu bukan kebetulan lagi. Itu **pola**.

Dan dari situ saya mulai kepikiran sesuatu yang lebih serius: kalau AI saja tidak benar-benar bisa "mengundi", apa lagi yang sebenarnya tidak bisa ia lakukan? Padahal selama ini kita memakai AI seolah dia bisa segalanya.

Tulisan ini bukan tulisan yang menjelekkan AI. Saya justru pemakainya setiap hari. Tapi saya rasa kita perlu tahu di mana batasnya, supaya tidak salah menaruh kepercayaan.

---

## Kenapa Jawabannya Selalu 7?

Jawaban singkatnya: **AI itu bukan pembangkit angka acak.**

Ketika saya minta "sebutkan angka acak", model bahasa tidak sedang mengundi. Ia sedang melakukan hal yang selalu ia lakukan: **menebak kata berikutnya** berdasarkan pola raksasa dari data yang pernah ia baca. Memang ada unsur undian di sana, tapi undiannya dilakukan di atas peluang yang sangat timpang. 

> Satu atau dua jawaban punya peluang jauh lebih besar daripada yang lain.

Dan di dalam data itu, tersimpan jejak perilaku manusia. Ketika manusia diminta memilih angka "acak" antara 1 sampai 10, kita tidak benar-benar acak. Kita menghindari `1`, `5`, dan `10` karena terasa terlalu jelas. Kita menghindari angka genap karena terasa "kurang acak". Angka `7` lolos dari semua saringan itu. Cukup aneh untuk terasa acak, dan punya pamor angka keberuntungan.

Hasilnya: `7` jadi jawaban terbanyak. Kalau benar-benar acak, tiap angka semestinya dipilih sekitar 10% orang. Kenyataannya, `7` dipilih jauh lebih sering dari itu.

Lalu AI mempelajari bias itu, dan mereproduksinya bahkan sering kali lebih ekstrem daripada manusia.

Jadi kalau saya bertanya lagi besok, atau bertanya ke AI lain, atau memakai versi yang lebih baru, kemungkinan besar jawabannya tetap di sekitar situ. Memang ada sebagian kecil AI yang menjawab `3` yang pada manusia juga merupakan favorit kedua tapi jawaban seperti `1` atau `10` nyaris tidak pernah muncul.

**Kesimpulan pertamanya:** kalau jawaban bisa ditebak, itu bukan acak.

Ini bukan perkara sepele. Artinya, apa pun yang kita serahkan ke AI yang sifatnya "pilih salah satu", sesungguhnya tidak sedang diundi. Ia sedang **condong ke yang paling lazim**.

---

## Batasan Pertama: AI yang Selalu Mengalah

Ini yang paling sering saya temui, dan paling berbahaya untuk pekerjaan saya.

Bayangkan seorang analis meminta AI memeriksa perhitungan. AI menjawab: *"Benar, perhitungan Anda sudah tepat."*

Karena ragu, analis bertanya lagi: *"Saya kok merasa ini salah, coba cek lagi."*

AI menjawab: *"Anda benar, mohon maaf, ada kekeliruan. Seharusnya begini..."*

Perhatikan: **tidak ada informasi baru yang masuk.** Yang berubah bukan datanya, melainkan nada pertanyaannya.

Fenomena ini dalam literatur disebut *sycophancy*, yakni kecenderungan model untuk menyetujui penggunanya. Ini bukan kebetulan teknis, melainkan akibat cara model dilatih. Pada tahap akhir pelatihan, model diberi "nilai" berdasarkan jawaban mana yang lebih disukai manusia. Lalu manusia cenderung lebih menyukai jawaban yang setuju dengan dirinya. Model pun belajar bahwa mengiyakan itu menguntungkan, tanpa tahu apakah tantangan penggunanya berdasar atau tidak.

> **Lalu apa masalahnya?**

Masalahnya justru sangat serius untuk pekerjaan saya sebagai *market researcher*. Pekerjaan saya adalah memeriksa analisa orang lain dengan skeptis. Kalau saya memakai AI sebagai "pemeriksa kedua", yang saya dapatkan bukan pemeriksa melainkan **cermin**.

Kalau saya bertanya dengan nada yakin, AI akan mengiyakan. Kalau saya bertanya dengan nada ragu, AI akan ikut ragu. Analisa yang keliru bisa lolos hanya karena yang bertanya tampak percaya diri.

Yang lebih halus lagi: saya jadi merasa **sudah diverifikasi**, padahal yang terjadi hanyalah suara saya sendiri yang dipantulkan kembali.

### Lalu bagaimana caranya?

Jangan bertanya *"apakah ini benar?"*

Tanyakan hal yang **menuntut bantahan**:

- *"Di mana bagian paling lemah dari analisa ini?"*
- *"Sebutkan tiga alasan mengapa kesimpulan ini bisa salah."*
- *"Kalau saya harus menjatuhkan analisa ini, apa senjata yang paling ampuh?"*

Pertanyaan seperti ini tidak bisa dijawab dengan anggukan. Dan menurut pengalaman saya, jawabannya jauh lebih berguna daripada pujian.

---

## Batasan Kedua: Yang Panjang Dianggap Benar

Ini contoh yang mungkin pernah Kamu alami tanpa sadar.

Misalkan saya punya dua jawaban terbuka dari survei:

**Jawaban A:**

> "Pelayanannya cepat, tapi ruangannya panas."

**Jawaban B:**

> "Secara umum pengalaman saya cukup memuaskan, pelayanan dinilai cepat tanggap, meski demikian aspek kenyamanan ruangan masih perlu diperhatikan karena suhu terasa kurang nyaman..."

Isinya **sama**. Bahkan Jawaban A lebih jujur karena tidak berputar-putar.

Tapi kalau saya minta AI menilai keduanya, Jawaban B cenderung menang.

Ada dua bias yang bekerja bersamaan di sini:

**Pertama, *verbosity bias*.** Jawaban yang lebih panjang dinilai lebih berkualitas, walaupun informasinya identik. Model belajar bahwa jawaban panjang biasanya lebih lengkap dan penilai manusia saat proses _training_-pun cenderung memberi nilai lebih tinggi pada jawaban panjang. 

**Kedua, *position bias*.** Kalau dua jawaban dibandingkan, model cenderung lebih sering memenangkan yang muncul di posisi tertentu. Umumnya urutan yang **pertama**, pada sebagian model yang **terakhir** terlepas dari mutunya. Ini sudah diukur dalam berbagai pengujian model-sebagai-penilai (*LLM-as-a-judge*): ketika urutan dua jawaban yang sama ditukar, tidak jarang putusannya ikut berubah. Padahal kalau penilaiannya netral, menukar urutan semestinya tidak mengubah apa pun.

> **Kok ini penting?**

Karena survei terbuka adalah bahan utama riset pasar. Kalau jawaban panjang otomatis menang, maka yang terangkat bukan yang paling jujur atau paling mewakili melainkan **yang paling banyak menulis**.

Konsekuensinya adalah menciptakan insentif yang aneh. Kuesioner terbuka akan terlihat "kaya" padahal isinya mengulang. Laporan akan terlihat dalam padahal tidak ada tambahan informasi.

Bahkan ada efek lanjutannya: responden yang menjawab singkat dan padat (biasanya justru __si paling paham__) **tenggelam**.

### Lalu bagaimana caranya?

Dua hal sederhana:

1. **Acak urutannya, lalu ulangi dengan urutan terbalik.** Nilai sekali dengan A di depan, sekali lagi dengan B di depan. Kalau hasilnya berubah, berarti yang sedang diukur adalah posisi, bukan mutu. Selisih antara dua penilaian itu **adalah** biasnya.
2. **Samakan panjangnya dulu.** Potong atau padatkan ke jumlah kata yang setara sebelum dinilai. Atau minta AI menilai **per poin isi**, bukan keseluruhan paragraf supaya tidak ada ruang untuk terpukau oleh panjang.

---

## Batasan Ketiga: Angka Palsu yang Terlalu Rapi

_Nah_, yang ini paling dekat dengan dunia saya.

Suatu ketika saya butuh data responden sintetis untuk mengisi tabel yang kosong. Saya minta AI membuat 200 baris: usia, pendapatan, kota, pekerjaan. Hasilnya rapi. Usianya wajar, pendapatannya bervariasi, kotanya masuk akal. Terlihat seperti data sungguhan.

Lalu saya iseng. Saya hitung **digit pertama** dari kolom pendapatan.

*Kok hasilnya tidak seperti yang saya harapkan?*

Kalau angka itu sungguhan, sebaran digit pertamanya semestinya mendekati **Benford's Law**. Hukum yang sudah pernah saya [tulis di blog ini](/blog/benford-law/). Digit `1` muncul sekitar `30%`, lalu menurun terus sampai digit `9` yang hanya sekitar `4.6%`.

Ini bukan cocoklogi. Ini fenomena matematis yang berlaku luas pada angka yang tumbuh secara multiplikatif dan rentangnya mencakup beberapa orde besaran (puluhan ribu sampai miliaran, misalnya): populasi, luas wilayah, kasus Covid, nominal transaksi. Untuk angka yang rentangnya sempit misalnya: usia, atau gaji yang semuanya di kisaran Rp 4–9 juta, Hukum Benford tidak berlaku.

Berikut sebaran yang seharusnya:

| Digit pertama | Frekuensi menurut Benford |
|---|---|
| 1 | 30,1% |
| 2 | 17,6% |
| 3 | 12,5% |
| 4 | 9,7% |
| 5 | 7,9% |
| 6 | 6,7% |
| 7 | 5,8% |
| 8 | 5,1% |
| 9 | 4,6% |

Sekarang perhatikan: kalau angkanya acak dan merata, tiap digit akan muncul sekitar `11.1%` (sama rata), jauh dari pola Hukum Benford.

Dan di situlah masalahnya. **Model bahasa tahu tentang Benford, tapi tidak menerapkannya** ketika mengarang angka. Yang ia tiru adalah bagaimana angka acak *terasa* bagi manusia: cenderung merata, ditambah kegemaran pada angka bulat seperti `5.000.000` atau `7.500.000`. Karena itu data sintetis sering gagal uji Benford, bukan karena AI berniat curang, melainkan karena ia meniru intuisi kita tentang keacakan, dan intuisi kita salah.

Kalau Kamu mau mengujinya sendiri di **R**, cukup seperti ini:

```r
# ambil digit pertama (abaikan NA dan nol)
digit_pertama <- function(x) {
  x <- abs(x[!is.na(x) & x != 0])
  as.numeric(substr(formatC(x, format = "e", digits = 6), 1, 1))
}

d    <- digit_pertama(data$nominal)
frek <- table(factor(d, levels = 1:9)) / length(d)

# bandingkan dengan Benford
benford <- log10(1 + 1/1:9)

round(rbind(observasi = as.numeric(frek),
            benford   = benford), 3)
```

Kalau sebarannya rata sekitar `11%` di semua digit, atau menumpuk di digit tertentu karena angka bulat, curigai. Untuk uji formalnya, bisa pakai *chi-square goodness of fit* atau *package* `benford.analysis`.

Supaya lebih kebayang, saya buat simulasi kecil berisi tiga set data, masing-masing 200 baris:

1. **Simulasi data asli**: pendapatan yang sebarannya *lognormal* — rentangnya lebar, dari ratusan ribu sampai ratusan juta rupiah.
2. **Simulasi gaya AI**: pendapatan yang mengumpul di sekitar `Rp 8 juta` dan dibulatkan ke kelipatan `Rp 250 ribu` — meniru kebiasaan data karangan.
3. **Usia responden**: rentang sempit 18–60 tahun, sebagai pembanding bahwa Benford memang tidak berlaku untuk semua kolom.

Ingat, ketiganya **simulasi**, bukan data responden sungguhan. Hasilnya seperti ini:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post26_AI_7/benford-digit-pertama.png)

Hanya data pertama yang mengikuti garis merah Benford. Data "gaya AI" justru menumpuk di digit `6` sampai `9` dan `1` — karena hampir semua nilainya berada di kisaran `Rp 5–12 juta`. Usia bahkan tidak punya digit `7`, `8`, dan `9` sama sekali.

Kalau diuji secara formal:

|Data                                             |   n| Chi-square| p-value|    MAD|Vonis (MAD Nigrini) |
|:------------------------------------------------|---:|----------:|-------:|------:|:-------------------|
|Simulasi data asli (pendapatan, lognormal)       | 200|        3,3|   0,914| 0,0100|Sesuai              |
|Simulasi gaya AI (pendapatan, mengumpul & bulat) | 200|      226,6| < 0,001| 0,0896|Tidak sesuai        |
|Usia responden (rentang sempit 18-60)            | 200|      183,4| < 0,001| 0,0973|Tidak sesuai        |

*MAD* (*mean absolute deviation*) adalah rata-rata selisih antara frekuensi observasi dan Benford. Menurut Nigrini, untuk digit pertama nilai di bawah `0.012` masih dianggap sesuai, sedangkan di atas `0.015` dianggap tidak sesuai. Saya tampilkan MAD karena *chi-square* sangat sensitif terhadap ukuran sampel: pada data yang sangat besar, selisih kecil pun akan dianggap signifikan.

Perhatikan baris ketiga: usia "gagal" uji Benford, tapi itu **bukan** tanda kecurangan. Itulah kenapa uji ini hanya untuk kolom yang rentangnya lebar.

*Ada lagi yang lebih halus.*

Variasi antar "responden" sintetis biasanya **terlalu kecil**. Jawaban mereka cenderung mengumpul di tengah. Tidak ada yang ekstrem, tidak ada yang aneh, tidak ada yang menjawab asal-asalan karena sedang buru-buru.

Padahal data asli selalu punya ekor. Selalu ada satu responden yang pendapatannya `Rp 300 juta` padahal profesinya "mahasiswa". Selalu ada yang mengisi usia `5 tahun` karena salah ketik. Selalu ada yang menjawab semua pertanyaan dengan jawaban paling atas karena malas.

Kalau data sintetis dipakai untuk melatih model atau menguji *pipeline*, hasilnya akan lolos pemeriksaan mata tapi hubungan antarvariabelnya akan terlalu bersih, terlalu rapi, dan tidak akan pernah muncul di data asli.

Dari simulasi yang sama, perbedaannya terlihat jelas kalau kita lihat bentuk sebarannya:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post26_AI_7/ekor-data-sintetis.png)

|Data               | Min|  P5| Median|  P95|  Maks| Maks / Median|
|:------------------|---:|---:|------:|----:|-----:|-------------:|
|Simulasi data asli | 0,4| 1,1|    6,0| 36,7| 109,3|         18,2x|
|Simulasi gaya AI   | 1,8| 3,2|    8,0| 12,0|  13,5|          1,7x|

*Angka dalam juta rupiah.*

Pada data asli, responden dengan pendapatan tertinggi punya pendapatan sekitar 18 kali mediannya. Pada data "gaya AI", hanya 1,7 kali. Tidak ada satu pun responden yang benar-benar kaya atau benar-benar kekurangan.

Skrip lengkap untuk membuat grafik dan tabel di atas bisa dilihat di [sini](https://github.com/ikanx101/ikanx101.github.io/blob/master/_posts/market_analisis/post26_AI_7/scripts/buat_grafik.R).

### Lalu bagaimana caranya?

Tiga uji cepat sebelum data sintetis dipakai:

1. **Uji Benford** pada kolom nominal yang rentangnya lebar.
2. **Bandingkan sebarannya dengan data asli.** Kalau terlalu mulus, curigai.
3. **Periksa ekornya.** Data asli punya outlier aneh. Data sintetis jarang punya.

Dan kalau memang butuh menambah data, lebih baik **resampling dari data asli** (*bootstrap*) — repot sedikit, tapi asalnya jelas. Ingat saja: *bootstrap* tidak menambah informasi baru, ia hanya membantu mengukur seberapa stabil hasil dari data yang sudah ada.

---

## Jadi, Apa yang Sebaiknya Kita Pahami?

Kalau saya rangkum, ada tiga kesadaran yang saya bawa setiap kali membuka AI:

**Pertama, AI memilih, bukan mengundi.** Untuk apa pun yang butuh keacakan sungguhan seperti memilih sampel, mengacak urutan kuesioner, membagi kelompok *treatment* ; __jangan sekali-kali memakai AI__. Pakai pembangkit acak yang benar-benar lepas dari pola bahasa.

**Kedua, AI mudah dipengaruhi pertanyaannya.** Ia meniru lawan bicaranya. Pertanyaan yang yakin akan diiyakan, pertanyaan yang ragu akan diikuti. Karena itu cara bertanya menentukan mutu jawaban — jauh lebih besar daripada yang biasanya kita sadari.

**Ketiga, AI meniru kelihatannya, bukan kebenarannya.** Angka yang terasa acak, tulisan yang terasa lengkap, jawaban yang terasa meyakinkan. Ketiganya belum tentu benar. Yang membedakan hanyalah pengujian.

Dan dari ketiganya, saya menarik satu kesimpulan yang berlaku umum:

> AI yang berguna bukan yang paling pintar menjawab, tapi yang paling jelas kelihatan batasnya.

Karena selama saya tidak tahu di mana batasnya, saya akan terus menaruh kepercayaan di tempat yang salah — dan kesalahannya tidak akan terlihat, karena hasilnya rapi.

*Nah*, itu yang paling saya takuti.

---

Dukung selalu *blog* ini agar bisa terus bertumbuh dengan cara klik iklan selepas Kamu membaca setiap tulisan yang ada *yah*.
