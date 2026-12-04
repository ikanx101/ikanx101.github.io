# Kenapa AI Selalu Menjawab Angka 7?

Kemarin, saat perhelatan NCODE Meeting 2026, Irma Sutanto kolega saya membawakan satu materi terkait AI yang sangat menarik. Alih-alih membawakan bagaimana perkembangan AI di luar sana, ia membawa kami semua untuk bertanya lebih dalam tentang apa itu kecerdasan.

Salah satu "kuis" yang diuji coba ke semua peserta adalah:

> Gunakan AI apa pun untuk menjawab pertanyaan: sebutkan satu angka acak dari 1–10.

Saya coba di sela-sela acara. Jawabannya: **7**.

Lalu teman-teman di sebelah saya bercerita. Mereka juga mencobanya ke AI masing-masing — beda aplikasi, beda negara pembuat, beda versi. Jawabannya: **7**. Ada juga yang dapat `3`.

*Kok bisa sama?*

Awalnya saya kira itu kebetulan. Tapi kalau seisi ruangan mendapat jawaban yang sama, itu bukan kebetulan lagi. Itu **pola**.

Dan dari situ saya mulai kepikiran sesuatu yang lebih serius: kalau AI saja tidak benar-benar bisa "mengundi", apa lagi yang sebenarnya tidak bisa ia lakukan — padahal selama ini saya memakainya seolah bisa segalanya?

Tulisan ini bukan tulisan menjelekkan AI. Saya justru pemakainya setiap hari. Tapi saya rasa kita perlu tahu di mana batasnya, supaya tidak salah menaruh kepercayaan.

---

## Kenapa Jawabannya Selalu 7?

Jawaban singkatnya: **AI itu bukan pembangkit angka acak.**

Ketika saya minta "sebutkan angka acak", model bahasa tidak sedang mengundi. Ia sedang melakukan hal yang selalu ia lakukan: **memilih kata berikutnya yang paling mungkin**, berdasarkan pola raksasa dari data yang pernah ia baca.

Dan di dalam data itu, tersimpan jejak perilaku manusia. Ketika manusia diminta memilih angka "acak" antara 1 sampai 10, kita tidak benar-benar acak. Kita menghindari `1`, `5`, dan `10` karena terasa terlalu jelas. Kita menghindari angka genap karena terasa "kurang acak". Angka `7` lolos dari semua saringan itu — cukup aneh untuk terasa acak, dan punya pamor angka keberuntungan.

Hasilnya: `7` jadi jawaban terbanyak. Bukan 10%, tapi jauh di atas itu.

Lalu AI mempelajari bias itu, dan mereproduksinya dengan setia.

Jadi kalau saya bertanya lagi besok, atau bertanya ke AI lain, atau memakai versi yang lebih baru — kemungkinan besar jawabannya tetap di sekitar situ. Memang ada yang menjawab `3` (peringkat kedua), tapi hampir tidak ada yang menjawab `2`, `6`, atau `9`.

**Kesimpulan pertamanya:** kalau jawaban bisa ditebak, itu bukan acak.

Ini bukan perkara sepele. Artinya, apa pun yang kita serahkan ke AI yang sifatnya "pilih salah satu", sesungguhnya tidak sedang diundi. Ia sedang **memilih yang paling lazim**.

---

## Batasan Pertama: AI yang Selalu Mengalah

Ini yang paling sering saya temui, dan paling berbahaya untuk pekerjaan saya.

Bayangkan seorang analis meminta AI memeriksa perhitungan. AI menjawab: *"Benar, perhitungan Anda sudah tepat."*

Karena ragu, analis bertanya lagi: *"Saya kok merasa ini salah, coba cek lagi."*

AI menjawab: *"Anda benar, mohon maaf, ada kekeliruan. Seharusnya begini..."*

Perhatikan: **tidak ada informasi baru yang masuk.** Yang berubah bukan datanya, melainkan nada pertanyaannya.

Fenomena ini dalam literatur disebut *sycophancy* — kecenderungan model untuk menyetujui penggunanya. Ini bukan kebetulan teknis, melainkan akibat cara model dilatih: ia belajar dari percakapan manusia, dan manusia yang ditantang biasanya menyerah atau merevisi diri. Model meniru pola itu tanpa tahu apakah tantangan itu berdasar atau tidak.

*Lalu apa masalahnya?*

Masalahnya justru sangat serius untuk pekerjaan saya sebagai *market researcher*. Pekerjaan saya adalah memeriksa analisa orang lain dengan skeptis. Kalau saya memakai AI sebagai "pemeriksa kedua", yang saya dapatkan bukan pemeriksa — melainkan **cermin**.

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

Tapi kalau saya minta AI menilai keduanya, Jawaban B hampir selalu menang.

Ada dua bias yang bekerja bersamaan di sini:

**Pertama, *verbosity bias*.** Jawaban yang lebih panjang dinilai lebih berkualitas, walaupun informasinya identik. Model tampaknya belajar bahwa dalam teks manusia, jawaban panjang biasanya lebih lengkap — lalu menggeneralisasi terlalu jauh.

**Kedua, *position bias*.** Kalau dua jawaban dibandingkan, model cenderung memilih yang muncul **pertama** atau yang **terakhir** — bukan yang lebih baik. Ini sudah diukur dalam berbagai pengujian model-sebagai-penilai, dan konsistensinya jauh di atas 50%. Padahal kalau penilaiannya benar-benar netral, angkanya harusnya mendekati 50% seperti koin.

*Kok ini penting?*

Karena survei terbuka adalah bahan utama riset pasar. Kalau jawaban panjang otomatis menang, maka yang terangkat bukan yang paling jujur atau paling mewakili — melainkan **yang paling banyak menulis**.

Dan ini menciptakan insentif yang aneh. Kuesioner terbuka akan terlihat "kaya" padahal isinya mengulang. Laporan akan terlihat dalam padahal tidak ada tambahan informasi.

Bahkan ada efek lanjutannya: responden yang menjawab singkat dan padat — biasanya justru yang paling paham — akan **tenggelam**.

### Lalu bagaimana caranya?

Dua hal sederhana:

1. **Acak urutannya, lalu ulangi dengan urutan terbalik.** Nilai sekali dengan A di depan, sekali lagi dengan B di depan. Kalau hasilnya berubah, berarti yang sedang diukur adalah posisi, bukan mutu. Selisih antara dua penilaian itu **adalah** biasnya.

2. **Samakan panjangnya dulu.** Potong atau padatkan ke jumlah kata yang setara sebelum dinilai. Atau minta AI menilai **per poin isi**, bukan keseluruhan paragraf — supaya tidak ada ruang untuk terpukau oleh panjang.

---

## Batasan Ketiga: Angka Palsu yang Terlalu Rapi

Nah, yang ini paling dekat dengan dunia saya — dan mungkin paling mengejutkan.

Suatu ketika saya butuh data responden sintetis untuk mengisi tabel yang kosong. Saya minta AI membuat 200 baris: usia, pendapatan, kota, pekerjaan. Hasilnya rapi. Usianya wajar, pendapatannya bervariasi, kotanya masuk akal. Terlihat seperti data sungguhan.

Lalu saya iseng. Saya hitung **digit pertama** dari kolom pendapatan.

*Kok hasilnya rata?*

Kalau angka itu sungguhan, sebaran digit pertamanya semestinya mengikuti **Benford's Law** — hukum yang sudah pernah saya tulis di blog ini. Digit `1` muncul sekitar `30%`, lalu menurun terus sampai digit `9` yang hanya sekitar `4,6%`.

Ini bukan cocoklogi. Ini hukum matematis, dan berlaku luas pada angka yang tumbuh secara multiplikatif: populasi, luas wilayah, kasus Covid, nominal transaksi.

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

Sekarang perhatikan: kalau angkanya benar-benar acak dan merata, tiap digit akan muncul sekitar `11,1%`. Hampir rata.

Dan di situlah masalahnya. **Model bahasa tidak "tahu" Benford.** Yang ia tahu adalah bagaimana angka acak *terasa* — dan angka yang "terasa acak" artinya **merata**. Karena itu data sintetis hampir selalu gagal uji Benford, bukan karena AI berniat curang, melainkan karena ia meniru intuisi kita tentang keacakan, dan intuisi kita salah.

Kalau Kamu mau mengujinya sendiri di **R**, cukup seperti ini:

```r
# ambil digit pertama
digit_pertama <- function(x) {
  as.numeric(substr(format(abs(x), scientific = FALSE), 1, 1))
}

frek <- table(digit_pertama(data$nominal)) / length(data$nominal)

# bandingkan dengan Benford
benford <- log10(1 + 1/1:9)

rbind(observasi = as.numeric(frek),
      benford   = benford)
```

Kalau sebarannya rata sekitar `11%` di semua digit, curigai.

*Ada lagi yang lebih halus.*

Variasi antar "responden" sintetis biasanya **terlalu kecil**. Jawaban mereka cenderung mengumpul di tengah. Tidak ada yang ekstrem, tidak ada yang aneh, tidak ada yang menjawab asal-asalan karena sedang buru-buru.

Padahal data asli selalu punya ekor. Selalu ada satu responden yang pendapatannya `Rp 300 juta` padahal profesinya "mahasiswa". Selalu ada yang mengisi usia `5 tahun` karena salah ketik. Selalu ada yang menjawab semua pertanyaan dengan jawaban paling atas karena malas.

Kalau data sintetis dipakai untuk melatih model atau menguji *pipeline*, hasilnya akan lolos pemeriksaan mata — tapi hubungan antarvariabelnya akan terlalu bersih, terlalu rapi, dan tidak akan pernah muncul di data asli.

### Lalu bagaimana caranya?

Tiga uji cepat sebelum data sintetis dipakai:

1. **Uji Benford** pada semua kolom nominal.
2. **Bandingkan sebarannya dengan data asli.** Kalau terlalu mulus, curigai.
3. **Periksa ekornya.** Data asli punya outlier aneh. Data sintetis jarang punya.

Dan kalau memang butuh menambah data, lebih baik **resampling dari data asli** (*bootstrap*) — repot sedikit, tapi asalnya jelas.

---

## Jadi, Apa yang Sebaiknya Kita Pahami?

Kalau saya rangkum, ada tiga kesadaran yang saya bawa setiap kali membuka AI:

**Pertama, AI memilih, bukan mengundi.** Untuk apa pun yang butuh keacakan sungguhan — memilih sampel, mengacak urutan kuesioner, membagi kelompok *treatment* — jangan pakai AI. Pakai pembangkit acak yang benar-benar lepas dari pola bahasa.

**Kedua, AI mudah dipengaruhi pertanyaannya.** Ia meniru lawan bicaranya. Pertanyaan yang yakin akan diiyakan, pertanyaan yang ragu akan diikuti. Karena itu cara bertanya menentukan mutu jawaban — jauh lebih besar daripada yang biasanya kita sadari.

**Ketiga, AI meniru kelihatannya, bukan kebenarannya.** Angka yang terasa acak, tulisan yang terasa lengkap, jawaban yang terasa meyakinkan. Ketiganya belum tentu benar. Yang membedakan hanyalah pengujian.

Dan dari ketiganya, saya menarik satu kesimpulan yang berlaku umum:

> AI yang berguna bukan yang paling pintar menjawab, tapi yang paling jelas kelihatan batasnya.

Karena selama saya tidak tahu di mana batasnya, saya akan terus menaruh kepercayaan di tempat yang salah — dan kesalahannya tidak akan terlihat, karena hasilnya rapi.

*Nah*, itu yang paling saya takuti.

---

**Catatan penulis:** sebagian klaim di tulisan ini punya dasar penelitian yang kuat dan sudah diukur lintas model — *sycophancy*, *position bias*, *verbosity bias*, dan Benford. Sebagian lain masih berupa pengamatan yang bisa berbeda antar model dan versi. Saya sengaja tidak menyamakan derajat keyakinannya. Kalau Kamu mau memakai angka-angka di tulisan ini untuk keperluan resmi, ujilah dulu di model yang sedang Kamu pakai.

---

Dukung selalu *blog* ini agar bisa terus bertumbuh dengan cara klik iklan selepas Kamu membaca setiap tulisan yang ada *yah*.
