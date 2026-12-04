---
date: 2026-12-04T08:00:00-01:00
title: "Sepuluh Orang Cukup? Yang Bisa dan Tidak Bisa Disimpulkan dari Survei Kecil"
categories:
  - Blog
tags:
  - Market Research
  - Statistika
  - Bayesian
  - Ukuran Sampel
  - Simulasi
  - R
  - Data Science
---

Beberapa hari lalu saya duduk dalam satu diskusi dengan *board of directors*. Salah satu topiknya: bagaimana tim *market research* bisa menjawab pertanyaan-pertanyaan yang muncul di tengah rapat.

Masalahnya klasik. Pertanyaan datang, data belum ada, dan rapat tidak bisa ditunda sampai survei selesai. Lalu muncul usulan yang kedengarannya sangat masuk akal:

> **"Kalau belum ada datanya, ambil survei singkat saja. Sepuluh orang cukup. Dua minggu harus sudah ada jawabannya."**

Saya diam sebentar.

Bukan karena saya tidak setuju. Tetapi karena kalimat itu mengandung dua hal yang sangat berbeda, dan keduanya tercampur jadi satu: **"cukup untuk apa"** dan **"cukup berapa banyak"**.

Begini ceritanya.

---

## Pertanyaan yang perlu dipecah lebih dulu

Sebelum bicara angka, ada satu hal yang harus dijelaskan: **"sepuluh orang cukup" itu bukan satu pertanyaan, tapi dua.**

**Pertama, soal ada atau tidaknya sesuatu.** Misalnya: apakah konsumen mengenal istilah ini? Dengan kata apa mereka menyebutnya? Apa saja alasan mereka menolak? Untuk pertanyaan seperti ini, sepuluh orang bisa sangat berharga — kadang justru lebih berharga daripada seratus orang, karena bisa ditanya lebih dalam.

**Kedua, soal besarnya sesuatu.** Misalnya: berapa persen pasarnya? Kota mana yang lebih tinggi? Naik atau turun dibanding tahun lalu? Untuk pertanyaan seperti ini, sepuluh orang bukan "kurang" — tetapi **tidak bisa dipakai sama sekali**.

Dan yang sering terjadi: pertanyaan jenis pertama dijawab dengan sepuluh orang, lalu jawabannya dipakai untuk menjawab pertanyaan jenis kedua. Di situlah masalahnya mulai.

---

## Berapa presisi yang sebenarnya diberikan sepuluh orang?

Mari kita hitung, bukan berdebat.

Kalau kita bertanya pada 10 orang dan 6 di antaranya menjawab "ya", berapa nilai sebenarnya di populasi? Jawabannya bukan 60%.

Dengan selang kepercayaan 95%: **antara 31% dan 83%.**

Selang itu lebarnya **52 poin persentase**. Artinya angka sebenarnya bisa 3 dari 10, bisa juga 8 dari 10 — dan kita tidak punya cara membedakan keduanya.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g1-sebaran-hasil.png)

Gambar di atas adalah hasil 4.000 kali pengambilan sampel acak dari populasi yang **sama persis** — di mana nilai sebenarnya 60%. Perhatikan panel paling atas (n = 10): hasilnya menyebar dari 0% sampai 100%. Panel tengah (n = 30) lebih rapat. Panel bawah (n = 97) baru mulai mengumpul di sekitar angka yang benar.

Ini yang paling sering luput dipahami: **variasi itu bukan kesalahan kita mengambil sampel. Itu memang sifat dari sampel kecil.** Bahkan kalau pengambilannya sempurna, acak, tanpa bias sedikit pun — hasilnya tetap akan menyebar selama itu.

Berikut tabelnya untuk berbagai jumlah responden:

| Responden | Galat baku | Selang 95% (jika 60% "ya") | Lebar selang | 1 orang menggeser |
|:---:|:---:|:---:|:---:|:---:|
| 10 | 15,8 | 31,3% – 83,2% | 51,9 poin | **10,0 poin** |
| 20 | 11,2 | 38,7% – 78,1% | 39,5 poin | 5,0 poin |
| 30 | 9,1 | 42,3% – 75,4% | 33,1 poin | **3,3 poin** |
| 50 | 7,1 | 46,2% – 72,4% | 26,2 poin | 2,0 poin |
| 97 | 5,1 | 49,8% – 69,0% | 19,2 poin | **1,0 poin** |
| 150 | 4,1 | 52,0% – 67,5% | 15,5 poin | 0,7 poin |
| 400 | 2,5 | 55,1% – 64,7% | 9,6 poin | 0,2 poin |
| 1.000 | 1,6 | 56,9% – 63,0% | 6,1 poin | 0,1 poin |

Ada satu kolom yang menurut saya paling penting untuk diingat di ruang rapat: **kolom terakhir.** Dengan 10 orang, **satu responden menggeser hasil sepuluh poin persen.** Satu orang yang sedang buruk *mood*, satu orang yang salah paham pertanyaan, satu orang yang menjawab asal — dan kesimpulan bergeser sepuluh poin.

---

## "Tapi kan cuma indikasi, bukan untuk keputusan"

Ini kalimat yang paling sering muncul, dan menurut saya perlu dijawab dengan hati-hati — karena jawabannya **bukan "tidak boleh"**, melainkan "boleh, dengan syarat".

Analogi yang paling tepat menurut saya: **detektor asap.**

Detektor asap itu alat yang buruk kalau diukur sebagai alat ukur. Ia tidak bisa memberi tahu suhu, letak titik api, atau apakah itu asap masakan atau korsleting. Secara "statistik", ia sampel n=1 dengan spesifisitas yang payah.

Tapi kita menerimanya — karena **responsnya sudah ditetapkan lebih dulu**: berbunyi → periksa rumah.

Bunyi detektor asap menjadi masalah hanya kalau respons yang dipicu adalah **"evakuasi satu kota"**. Saat itu terjadi, ia bukan lagi detektor asap; ia sudah jadi alat pengambil keputusan yang buruk.

Pertanyaan untuk survei 10 atau 30 orang persis itu: **ketika angkanya keluar, respons apa yang dipicu?** Selama jawabannya "periksa lebih dalam", kecil sampelnya tidak masalah. Begitu jawabannya "kita jalankan", label "indikasi" sudah tidak berlaku lagi — apa pun niat awalnya.

### Masalahnya: "indikasi" bukan sifat data, tapi sifat kalimat

Tidak ada yang secara teknis membuat sebuah survei menjadi "hanya indikasi". Status itu hanya melekat pada **cara angkanya diucapkan** — dan cara pengucapan itu berubah setiap kali angka berpindah tangan.

Pola yang hampir selalu berulang:

| Tahap | Yang tertulis/terucap | Yang hilang |
|---|---|---|
| 1. Pengolah data | "18 dari 30, kisaran 42–75%" | — |
| 2. Slide | "60% menyatakan…" | selang, ukuran sampel |
| 3. Rapat | "mayoritas konsumen…" | "60%" → "mayoritas" |
| 4. Notulen | "konsumen menginginkan X" | kata "indikasi" |
| 5. Enam bulan lagi | "kan pernah disurvei, hasilnya X" | semuanya |

Yang merusak bukan tahap 1. Yang merusak adalah tahap 2 — dan itu terjadi karena satu angka terasa lebih enak dilihat daripada satu selang.

Perhatikan juga bahwa **setiap tahap adalah penyederhanaan yang wajar**. Tidak ada satu pun orang yang berniat curang. Itu sebabnya fenomena ini bertahan: masing-masing langkah masuk akal, hasil akhirnya menyesatkan.

---

## Kapan sepuluh orang itu cukup?

Enam keadaan, dan semuanya sah:

**① Saat pertanyaannya soal keberadaan, bukan besaran.** "Apakah ibu-ibu mengenal istilah ini?" — 10 wawancara bisa menjawab: ada yang kenal, dan dengan kata apa mereka menyebutnya. Yang dihasilkan bukan angka, melainkan bukti bahwa fenomenanya ada.

**② Saat 10 itu adalah seluruh populasi.** Kalau yang ditanya adalah 10 distributor utama, dan hanya ada 10 distributor — itu **sensus**, bukan sampel. Tidak ada masalah presisi sama sekali.

**③ Saat tujuannya memetakan mekanisme.** 10 orang yang sengaja dipilih berbeda (usia, kota, kelas sosial) untuk mencari **variasi alasan**, bukan rata-rata. Ini desain kualitatif yang sah.

**④ Saat dipakai sebagai pra-uji instrumen.** 10 orang untuk melihat apakah pertanyaannya dimengerti — sebelum kuesioner disebar ke 150 orang. Ini justru praktik yang baik.

**⑤ Saat keputusannya kecil dan bisa dibalik.** Biaya salahnya rendah, bisa diperbaiki minggu depan. Di sini kecepatan lebih bernilai daripada presisi.

**⑥ Saat instrumennya wawancara, bukan kuesioner.** Ini yang paling sering tercampur. Riset metodologi yang sering dirujuk (Guest, Bunce & Johnson, 2006) menemukan bahwa untuk pertanyaan sempit pada kelompok homogen, **12 wawancara mendalam** umumnya sudah mencapai saturasi tema. Jadi **10 wawancara itu wajar; 10 kuesioner untuk mengukur proporsi itu tidak wajar.** Bedanya bukan jumlah orangnya — tapi instrumennya.

---

## Kapan sepuluh orang tidak boleh dipakai?

| Keperluan | Kenapa gagal |
|---|---|
| **Besaran** ("berapa persen pasar…") | Selang ±31 poin |
| **Perbandingan antar kelompok** | Butuh puluhan sampai ratusan per kelompok |
| **Pangsa pasar / *sizing*** | Kesalahan 30 poin = kerugian langsung |
| ***Tracking* / tren** | Perubahan 10 poin tak bisa dibedakan dari derau |
| **Segmentasi** | Sel per sel jadi 3–4 orang |
| **Peringkat / prioritas** | Selisih antar item biasanya < 15 poin |
| **Kejadian langka** | Untuk peristiwa 5%, butuh ~60 orang agar yakin melihat minimal satu |
| **KPI / dashboard** | Angka akan dikutip bertahun-tahun seolah presisi |

---

## Lalu bagaimana kalau dinaikkan jadi 30 orang?

Ini pertanyaan yang paling mungkin muncul berikutnya: *"kalau 10 kurang, ya sudah, 30 saja."*

Jawaban jujurnya: **ya, lebih baik — tapi tidak sebaik yang dibayangkan, dan ada jebakan baru di angka 30.**

| | n = 10 | n = 30 | n = 97 |
|---|---|---|---|
| Selang 95% (pada 60% "ya") | 31,3% – 83,2% | **42,3% – 75,4%** | 49,8% – 69,0% |
| Lebar selang | 51,9 poin | **33,1 poin** | 19,2 poin |
| 1 orang menggeser | 10,0 poin | **3,3 poin** | 1,0 poin |
| Peluang hasil meleset >10 poin | 55,1% | **27,1%** | 5,0% |

Menambah dari 10 ke 30 memangkas lebar selang dari 52 poin menjadi 33 poin. Itu perbaikan nyata. Tapi perhatikan: **presisinya hanya naik sekitar satu setengah kali**, bukan tiga kali.

Ada satu hal yang benar-benar membaik dan jarang disadari:

**Bila 0 dari n orang menyatakan sesuatu**, batas atasnya turun drastis.

| n | 0 kejadian → batas atas 95% |
|:---:|:---:|
| 10 | 30,8% |
| 20 | 16,8% |
| 30 | **11,6%** |
| 50 | 7,1% |
| 97 | 3,7% |

Jadi 30 orang sudah cukup untuk berkata *"kalau fenomena ini ada, ukurannya kecil"*. Sepuluh orang belum bisa berkata apa pun — batas atasnya masih 31%, dan itu terlalu besar untuk diabaikan.

### Jebakan yang justru muncul di angka 30

Ini yang ingin saya tekankan.

**Sepuluh orang masih tampak seperti wawancara. Tiga puluh orang sudah tampak seperti survei.**

Dengan 10 orang, tidak ada yang akan mengutip persentase di rapat — semua orang tahu itu eksplorasi. Dengan 30 orang, kalimat *"dari survei kami terhadap 30 responden, 60% menyatakan…"* akan terucap, akan masuk slide, dan akan dikutip enam bulan kemudian tanpa embel-embel "±17 poin".

Padahal presisinya masih **hanya satu setengah kali lebih baik** daripada 10 orang.

Dan yang lebih berbahaya: kalau 10 orang itu tadinya diambil secara *purposive* (sengaja dipilih yang mewakili keragaman), lalu dinaikkan jadi 30 dengan cara **menambah yang mudah dihubungi** — maka yang terjadi bukan perbaikan, melainkan **pencampuran dua desain**. Sampelnya jadi lebar tapi tidak acak. Secara teknis itu lebih buruk daripada 10 *purposive* yang jujur.

---

## Yang lebih berbahaya daripada n kecil: cara mengambilnya

Ini bagian yang paling sering dilewati, padahal paling menentukan.

Semua selang di atas mengandaikan **sampel acak**. Kalau 10 atau 30 orang itu diambil dari jaringan tim sendiri, grup WhatsApp, atau "yang mudah dihubungi dalam dua hari" — maka **selang kepercayaan itu tidak berlaku sama sekali**. Yang terukur hanyalah kesalahan pengambilan sampel; kesalahan **pemilihan** tidak terbatas besarnya.

Konsekuensinya tajam: **n=1.000 dari sampel *convenience* tetap lebih buruk daripada n=100 dari sampel acak** untuk menyimpulkan populasi.

Jadi perdebatan "10 vs 100" sebenarnya perdebatan yang salah. Yang menentukan adalah **dari mana orangnya diambil** — bukan berapa banyak.

---

## Apakah analisa Bayesian lebih tepat untuk n = 10?

Jawaban singkatnya: **ya untuk kejujuran, tidak untuk ketelitian.** Tetapi kalimat itu baru bisa dimengerti kalau kita tahu dulu apa yang sebenarnya dikerjakan Bayesian.

### Bayesian itu apa, sebenarnya?

Bayangkan Anda punya teman yang terkenal selalu tepat waktu. Bertahun-tahun ia tidak pernah terlambat.

Suatu hari ia datang lima menit terlambat.

Apakah Anda langsung menyimpulkan bahwa ia orang yang tidak disiplin? Tentu tidak. Anda akan berpikir: *"ah, pasti ada hal mendadak."* Penilaian Anda hampir tidak berubah.

Tetapi kalau ia terlambat sepuluh kali berturut-turut, ceritanya lain. Sekarang Anda benar-benar mengubah penilaian.

**Itulah Bayesian.**

Kita selalu punya **dugaan awal** tentang sesuatu — dari pengalaman, dari data lama, atau dari pengetahuan umum. Lalu datang **bukti baru**. Keduanya digabung, dengan bobot sesuai kekuatan masing-masing.

Kalau buktinya sedikit, dugaan awal yang menang. Kalau buktinya banyak, bukti itu yang mengambil alih.

Cara berpikir seperti ini **sudah kita pakai setiap hari**. Yang dilakukan Bayesian hanyalah menuliskannya dalam bentuk hitungan — supaya bisa diperiksa dan dipertanggungjawabkan, bukan hanya berdasarkan perasaan.

Bedanya dengan analisa statistik biasa (yang saya pakai di bagian sebelumnya): metode biasa **hanya melihat bukti baru**, tanpa memasukkan dugaan awal. Bayesian menambahkan dugaan awal itu ke dalam hitungan.

Kedengarannya lebih pintar. Tetapi justru di situ masalahnya mulai.

### Kalau dipakai pada 10 orang, apakah hasilnya jadi lebih baik?

Mari kita coba pada kasus yang sama: 6 dari 10 orang menjawab "ya".

| Cara menghitung | Rentang nilai sebenarnya |
|---|---|
| Tanpa dugaan awal (metode biasa) | 31% – 83% |
| Dengan dugaan awal netral (Bayesian) | 31% – 83% |

**Hampir sama persis.**

Ini masuk akal kalau dipikirkan. Kalau dugaan awalnya netral — tidak condong ke mana-mana — maka yang tersisa hanyalah data. Dan datanya tetap 10 orang. Tidak ada yang bertambah.

Ada ungkapan yang tepat untuk ini: **kacamata yang lebih jernih tidak menambah cahaya di ruangan.**

Bayesian adalah kacamata yang lebih jernih. Ia membuat kita melihat lebih baik. Ia tidak menambah cahaya.

Jadi kalau tujuannya "supaya 10 orang jadi cukup", Bayesian **tidak menolong**.

### Jadi, apa gunanya?

Ada — dan cukup nyata. Tiga hal.

**① Memaksa kita jujur soal ketidakpastian.**

Statistik biasa mudah dipotong jadi satu angka di slide: "60%". Bayesian memaksa bentuk lengkapnya ikut keluar: *"kemungkinan besar antara 31% dan 83%; peluang nilai sebenarnya di atas 50% sekitar 73%."*

Kalimat kedua jauh lebih jujur. Dan yang lebih penting: **kalimat kedua itu bisa dipakai untuk mengambil keputusan**, sedangkan "60%" tidak. Sebab "60%" tidak memberi tahu seberapa jauh ia bisa meleset.

**② Menolong kalau ada banyak kelompok kecil.**

Bayangkan Anda menilai tiga cabang restoran baru. Cabang A dapat 3 ulasan, semuanya bintang lima. Cabang B dapat 3 ulasan, semuanya bintang satu. Cabang C belum ada ulasan sama sekali.

Apakah Anda langsung menyimpulkan A restoran terbaik dan B yang terburuk? Tentu tidak. Naluri Anda berkata: *"tiga ulasan belum cukup; mungkin saja A sama saja dengan cabang lainnya."*

Itu persis yang dilakukan Bayesian pada kelompok kecil: **menarik angka kelompok yang sampelnya sedikit ke arah pola keseluruhan**, supaya tidak melonjak liar hanya karena tiga orang.

Ini berguna sekali untuk pekerjaan kita. Kalau survei 30 orang dipecah per kota, per gender, atau per kelas sosial, tiap kelompok tinggal 10 orang. Bayesian menolong di situ: angka tiap kelompok tidak dipercaya mentah-mentah, tetapi ditarik sebagian ke arah angka total.

**③ Bisa memasukkan pengalaman masa lalu.**

Kalau dari survei sebelumnya kita tahu bahwa angkanya biasanya sekitar 60%, pengetahuan itu tidak perlu dibuang. Bayesian bisa memakainya sebagai dugaan awal — sehingga hasil dari dua atau tiga orang tidak langsung mengguncang kesimpulan.

### Yang berbahaya: ketika dugaan awal menentukan segalanya

Sekarang bagian yang paling perlu diperhatikan.

Kalau buktinya hanya sedikit, maka **dugaan awal yang menentukan hasil — bukan datanya.**

Kembali ke analogi teman tadi. Andaikan Anda sudah punya prasangka buruk tentang dia, lalu ia terlambat sekali. Anda akan berkata: *"nah, benar kan."* Sebaliknya, kalau Anda mengaguminya, kejadian yang sama akan Anda baca sebagai *"pasti ada alasan penting."*

**Kejadiannya sama. Kesimpulannya berlawanan.**

Itu yang terjadi pada data kecil. Perhatikan tabel berikut — isinya tiga data yang berbeda, dan tiap data dihitung dengan tiga dugaan awal yang berbeda:

| Data | Yang sudah merasa buruk | Yang netral | Yang sudah merasa bagus | Selisih |
|:---:|:---:|:---:|:---:|:---:|
| **6 dari 10 orang** | 40% | 58% | 70% | **30 poin** |
| **18 dari 30 orang** | 50% | 59% | 65% | 15 poin |
| **54 dari 97 orang** | 52% | 56% | 58% | **5,6 poin** |

Pada 10 orang, selisihnya **30 poin** — hanya karena dugaan awalnya diganti. Dan bukan hanya angkanya yang bergeser, keyakinannya juga: yang sudah merasa bagus akan berkata *"97% yakin ini mayoritas"*, yang sudah merasa buruk berkata *"18% saja"*. **Datanya sama persis.**

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g4-prior-dominan.png)

Lalu apa yang terjadi kalau datanya diperbesar? Perhatikan kolom terakhir tabel di atas: **30 poin, 15 poin, 5,6 poin.** Semakin banyak data, semakin kecil pengaruh dugaan awal. Pada 97 orang, dugaan awal hampir tidak lagi penting — **datanya yang berbicara.**

Itu kabar baiknya. Tetapi konsekuensinya jelas, dan agak tidak nyaman:

> **Pada 10 orang, yang berbicara bukan data — melainkan dugaan awal orang yang memasukkannya.**

Dan dugaan awal itu tidak pernah tertulis di laporan. Ia ada di kepala.

### Satu uji sederhana yang bisa dilakukan siapa saja

Kalau tetap ingin memakai Bayesian pada data kecil, lakukan ini:

> **Hitung tiga kali — dengan dugaan awal pesimis, netral, dan optimis. Kalau kesimpulannya berubah banyak, berarti data itu belum mengajarkan apa pun.**

Ini bukan langkah statistik yang rumit. Ini kejujuran dasar: **kalau hasilnya bisa diatur dari belakang, maka hasilnya bukan temuan.**

### Vonis saya

Bayesian adalah **cara berpikir yang lebih disiplin**, bukan alat penyelamat data kecil.

Ia membuat kita jujur. Ia tidak membuat 10 orang menjadi 100.

---

## Simulasi: seberapa sering kesimpulan salah arah?

Sekarang bagian yang paling ingin saya tunjukkan ke siapa pun yang berencana mengambil keputusan dari survei kecil.

Anggaplah nilai sebenarnya **40%** — artinya, kalau populasi ini disurvei dengan benar, hasilnya 40%. Pertanyaannya: **berapa sering sampel kecil memberi angka di atas 50%?** Artinya, berapa sering kita menyimpulkan "mayoritas" padahal bukan mayoritas?

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g3-arah-salah.png)

| n | Menyimpulkan "di atas 50%" | Meleset >10 poin |
|:---:|:---:|:---:|
| 10 | **16,6%** | **55,1%** |
| 30 | 9,4% | 27,1% |
| 50 | 5,9% | 15,2% |
| 97 | 2,4% | 5,0% |
| 150 | 0,5% | 1,2% |

Dengan 10 orang: **satu dari enam survei akan memberi kesimpulan yang arahnya terbalik.** Dan **lebih dari separuh** akan meleset lebih dari 10 poin dari nilai sebenarnya.

Itu bukan kemungkinan teoretis. Itu frekuensi yang bisa dihitung. Kalau tim saya melakukan survei 10 orang setiap bulan, dalam setahun akan ada **dua bulan** di mana kesimpulannya berlawanan arah.

---

## Memecah sampel sama dengan tidak menambah sampel

Ada satu kesalahan yang sangat halus dan sangat sering terjadi.

Misalkan akhirnya diputuskan survei 30 orang. Bagus. Lalu hasilnya dilaporkan per kota — tiga kota, masing-masing 10 orang.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g5-segmentasi.png)

| Skenario | n per sel | Lebar selang |
|---|:---:|:---:|
| 30 orang, dilihat total | 30 | ±17,9 poin |
| 30 orang, dipecah 3 segmen | 10 | **±31,0 poin** |

**Kita kembali ke titik awal.** Menambah sampel lalu memecahnya sama dengan tidak menambah sampel. Ini bukan soal statistik rumit — ini soal aritmetika sederhana yang mudah terlewat karena tabelnya terlihat rapi.

---

## Mendeteksi perubahan: yang paling sulit dari semuanya

Ini yang paling relevan untuk *tracking* bulanan atau kuartalan.

Anggaplah terjadi perubahan nyata dari 40% menjadi 60%. Berapa peluang kita bisa mendeteksinya?

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g6-kekuatan-deteksi.png)

| n per gelombang | Peluang mendeteksi perubahan 20 poin |
|:---:|:---:|
| 10 | **12,4%** |
| 30 | **35,4%** |
| 50 | 54,7% |
| 97 | 80,4% |
| 150 | 94,8% |

Dengan 30 responden per gelombang, **peluang melihat perubahan yang benar-benar terjadi hanya 35%.** Artinya: dua dari tiga kali, perubahan nyata sebesar 20 poin akan **tidak terlihat**. Bukan karena alat ukurnya rusak — tetapi karena sampelnya terlalu kecil untuk membedakannya dari derau.

Angka ini yang membuat saya selalu berhati-hati membaca laporan *tracking* dengan basis kecil. Yang terlihat "stabil" mungkin memang stabil. Tapi mungkin juga sedang berubah, dan kita tidak punya alat untuk melihatnya.

---

## Berapa responden yang sebenarnya dibutuhkan?

Kalau tujuannya membandingkan dua angka antar kelompok:

| Selisih yang ingin dideteksi | Responden per kelompok |
|---|---|
| 50% vs 30% (20 poin) | **93** |
| 50% vs 40% (**10 poin**) | **387** |

Angka terakhir itu yang paling perlu diingat: **untuk membedakan 50% dan 40%, butuh hampir 400 orang per kelompok.** Perbedaan kecil menuntut sampel besar — tidak ada jalan pintas untuk ini.

Untuk memangkas lebar selang menjadi separuh, jumlah responden harus **dikalikan empat**, bukan ditambah.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post29_sampel_kecil/g2-lebar-selang.png)

---

## Jadi, dua minggu itu cukup atau tidak?

Ini bagian yang paling praktis, dan jawabannya: **tergantung pertanyaannya — dan kabar baiknya, dua minggu sebenarnya cukup untuk hampir semuanya.**

| Kalau pertanyaannya… | Metode | n | Dua minggu? |
|---|---|:---:|:---:|
| "Apakah masalah ini nyata?" | 10 wawancara mendalam | 10 | ✅ |
| "Dengan kata apa konsumen menyebutnya?" | IDI / observasi | 10–15 | ✅ |
| "Apa saja alasannya?" | IDI | 10–15 | ✅ |
| "Berapa persen yang…?" | Survei kuantitatif | **≥ 97** | ✅ bila panel |
| "A vs B, mana lebih besar?" | Survei | **≥ 93/kelompok** | ⚠️ perlu panel |
| "Naik atau turun?" | *Tracking* | ≥ 150/titik | ❌ |

Perhatikan baris keempat. **Dua minggu sebenarnya cukup untuk ±100 responden** lewat panel daring, asalkan kuesionernya pendek dan pertanyaannya jelas.

Artinya: hambatannya **bukan waktu**. Hambatannya adalah asumsi "cukup 10 orang".

Kalau datanya belum ada karena butuh 6 minggu kerja lapangan, maka 10 orang pun tidak akan menyelesaikannya — ia hanya akan menghasilkan **angka yang tampak seperti data, padahal bukan**.

---

## Kalimat yang saya sarankan

Kalau kita menghadapi situasi serupa, ini rumusan yang menurut saya bisa dipertahankan:

> "Dari 10 wawancara, kami menemukan masalahnya nyata dan mekanismenya begini. Tetapi 10 orang tidak bisa memberi besaran — untuk menyatakan proporsi dengan ketelitian ±10 poin, kami butuh ±97 responden, dan itu bisa kami selesaikan dalam X hari. Kalau Bapak/Ibu memerlukan angka besaran, kami ajukan itu; kalau cukup arah dan mekanisme, hasil ini sudah bisa dipakai sekarang."

Ini bukan menghindar. Ini **memisahkan pertanyaan yang bisa dijawab sekarang dari yang butuh data tambahan** — dan menyerahkan pilihan kepada yang meminta.

Dan satu pemicu yang paling berguna: kalau di tengah rapat ada yang bertanya *"jadi berapa persen?"* — itu tandanya angka tersebut sedang berubah jadi masukan keputusan. Saat itu, jawabannya bukan memberi angka, tapi menyebut apa yang dibutuhkan untuk menjawabnya.

---

## Penutup

Kalau saya rangkum, ada empat hal yang saya bawa pulang dari diskusi ini:

**Pertama, "cukup" itu selalu punya syarat.** Sepuluh orang cukup untuk memastikan sesuatu ada. Tidak cukup untuk mengukur seberapa besar. Kalimat "cukup 10 orang" tanpa keterangan tambahan adalah kalimat yang belum selesai.

**Kedua, yang berbahaya bukan sampel kecilnya — tapi satu angka yang keluar dari ruangan tanpa membawa keterbatasannya.** Data kecil yang jujur menyebut dirinya kecil itu aman. Data kecil yang lupa dirinya kecil itu yang merugikan.

**Ketiga, Bayesian bukan penyelamat.** Ia membuat ketidakpastian terlihat. Ia tidak menghilangkannya. Pada 10 orang, dugaan awal mengerjakan hampir seluruh pekerjaan — dan itu harus diuji, bukan disembunyikan.

**Keempat, hambatannya biasanya bukan waktu.** Dua minggu cukup untuk 100 responden. Yang membuat kita berhenti di 10 orang hampir selalu asumsi, bukan tenggat.

Nah lho!?

---

**Catatan penulis:** seluruh angka di tulisan ini dihasilkan dari simulasi Monte Carlo, bukan dikutip dari ingatan. Skrip R lengkapnya ada di `scripts/simulasi.R` dalam folder tulisan ini, dengan `set.seed` yang tetap sehingga hasilnya bisa diulang persis. Enam tabel (t1–t6) dan enam grafik dihasilkan dari satu skrip yang sama. Tidak ada angka yang dikarang.

Satu hal yang perlu saya sebutkan juga: simulasi mengandaikan **sampel acak**. Bila sampelnya *convenience*, semua selang di atas tidak berlaku — dan itu justru kesalahan yang lebih besar daripada ukuran sampelnya.
