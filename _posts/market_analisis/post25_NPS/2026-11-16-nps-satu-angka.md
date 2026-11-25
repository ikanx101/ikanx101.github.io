---
date: 2026-11-16T09:00:00-01:00
title: "NPS, Satu Angka yang Terlalu Dipercaya? Sejarah, Kelemahan, Cara Forecast, dan Cara Membuatnya Lebih Bermakna"
categories:
  - Blog
tags:
  - R
  - Market Research
  - NPS
  - Net Promoter Score
  - Survey
  - Margin of Error
  - Forecast
  - Bayesian
  - Marketing
  - Statistika
  - Data Science
---

Kalau rekan-rekan bekerja di dunia _marketing_ atau _market research_, hampir bisa saya pastikan bahwa kalian pernah mendengar kalimat seperti ini di ruang rapat:

> "NPS kita kuartal ini naik 4 poin. Bagus! Pertahankan."

Atau versi sebaliknya:

> "NPS kita turun 5 poin. Ada apa ini? Tolong tim _marketing_ jelaskan."

**NPS** atau **_Net Promoter Score_** adalah salah satu indikator paling populer di dunia _marketing_. Ia dipakai oleh perusahaan besar dan kecil, muncul di _dashboard_ direksi, dijadikan KPI, bahkan di banyak tempat dijadikan dasar bonus untuk tim _marketing-related_.

Beberapa hari belakangan ini saya banyak berkutat dengan NPS, termasuk mencoba membuat _forecast_-nya. Dari situ muncul beberapa pertanyaan yang ingin saya jawab secara runut di tulisan ini:

1. Apa sebenarnya NPS itu, dan dari mana asalnya?
2. Kenapa NPS bisa sepopuler ini?
3. Apa saja kelemahannya? Kenapa banyak yang menyebut NPS sebagai **oversimplifikasi** dari kinerja _marketing_?
4. Apakah NPS bisa di-_forecast_? Dengan cara apa?
5. Kalau kita sudah punya metrik perilaku dan metrik pasar, bagaimana caranya supaya NPS lebih bermakna?

Oke, saya mulai perlahan penjelasannya.

## _Part_ 1: Mengenal NPS

### Satu pertanyaan

NPS dihitung dari **satu pertanyaan** saja:

> _"Seberapa besar kemungkinan Anda merekomendasikan [brand / perusahaan / produk] kepada teman atau kolega?"_

Responden menjawab dalam skala **0 sampai 10**. Angka 0 berarti "sama sekali tidak mungkin", angka 10 berarti "sangat mungkin".

### Tiga kelompok

Berdasarkan jawabannya, responden dikelompokkan menjadi tiga:

| Skor | Kelompok | Makna menurut konsep NPS |
|---|---|---|
| 9 – 10 | **_Promoters_** | Pelanggan loyal dan antusias, yang aktif merekomendasikan brand kita |
| 7 – 8 | **_Passives_** | Pelanggan yang puas tapi tidak antusias. Mudah pindah kalau kompetitor memberi tawaran lebih baik |
| 0 – 6 | **_Detractors_** | Pelanggan yang tidak puas, yang berpotensi menyebarkan _word of mouth_ negatif |

Perhatikan bahwa pengelompokannya **tidak simetris**. Dari 11 pilihan jawaban, tujuh di antaranya (0 sampai 6) masuk ke kelompok _detractors_, sedangkan _promoters_ hanya dua (9 dan 10). Responden yang memberi nilai 6, yang dalam percakapan sehari-hari mungkin berarti "lumayan", tetap dihitung sebagai _detractor_.

### Satu angka

Rumusnya:

```
NPS = % promoters - % detractors
```

Beberapa hal yang perlu diperhatikan:

- Hasilnya berkisar dari **−100** (semua responden _detractor_) sampai **+100** (semua responden _promoter_).
- NPS biasanya ditulis **tanpa tanda persen**. Jadi kita menyebutnya "NPS +30", bukan "NPS 30%".
- **_Passives_ tidak muncul di rumus**, tapi tetap ikut dihitung sebagai penyebut. Artinya, semakin banyak _passives_, semakin kecil persentase _promoters_ dan _detractors_.

Contoh hitungnya. Misalkan dari 200 responden, ada 100 _promoters_, 60 _passives_, dan 40 _detractors_:

```
% promoters  = 100 / 200 = 50%
% detractors =  40 / 200 = 20%

NPS = 50 - 20 = +30
```

### Dua jenis survey NPS

Dalam praktiknya, ada dua jenis survey NPS yang tujuannya berbeda:

| Jenis | Kapan ditanyakan | Yang diukur |
|---|---|---|
| **_Relational_ NPS** | Secara berkala (misalnya per kuartal atau per tahun), terlepas dari kapan pelanggan terakhir berinteraksi | Hubungan pelanggan dengan _brand_ secara keseluruhan |
| **_Transactional_ NPS** | Sesaat setelah interaksi tertentu (setelah membeli, setelah menghubungi _customer service_, setelah pengiriman) | Pengalaman pada satu titik interaksi |

Keduanya sama-sama disebut "NPS", tapi angkanya **tidak bisa dibandingkan** satu sama lain. _Transactional_ NPS sangat dipengaruhi oleh kejadian yang baru saja dialami pelanggan, sedangkan _relational_ NPS lebih mencerminkan kesan jangka panjang.

### Bukan sekadar skor

Pencipta NPS sendiri menekankan bahwa __NPS seharusnya tidak berhenti di angka__. 

> Pertanyaan rekomendasi idealnya diikuti pertanyaan terbuka (**"apa alasan utama Anda memberi nilai tersebut?"**), lalu ditindaklanjuti. 

Pelanggan yang memberi nilai rendah dihubungi kembali, masalahnya dicari, dan perbaikannya dilakukan. Proses ini disebut **_closed-loop feedback_**, dan keseluruhan kerangkanya disebut **_Net Promoter System_**.

Jadi ada dua hal yang sama-sama disingkat NPS:

1. **_Net Promoter Score_**: angkanya.
2. **_Net Promoter System_**: cara kerja organisasi di sekitar angka tersebut.

Sayangnya, yang paling banyak diadopsi adalah yang pertama.

---

## Bagian 2: Sejarah NPS

### Kegelisahan seorang konsultan

NPS diciptakan oleh **Fred Reichheld**, seorang konsultan di **Bain & Company**. Sejak tahun 1990-an, Reichheld meneliti hubungan antara loyalitas pelanggan dan pertumbuhan bisnis. Salah satu bukunya dari periode ini adalah _The Loyalty Effect_ (1996).

Reichheld gelisah dengan survey kepuasan pelanggan yang umum dipakai saat itu. Menurutnya, ada tiga masalah:

1. **Terlalu panjang.** Kuesionernya berisi puluhan pertanyaan, sehingga hanya sedikit pelanggan yang mau mengisi.
2. **Jarang ditindaklanjuti.** Hasilnya berupa laporan tebal yang sulit diterjemahkan menjadi tindakan oleh karyawan di lapangan.
3. **Lemah hubungannya dengan pertumbuhan.** Skor kepuasan yang tinggi tidak menjamin pelanggan tetap bertahan. Banyak pelanggan yang mengaku "puas" ternyata tetap pindah ke kompetitor.

### Inspirasi dari perusahaan rental mobil

Inspirasinya datang dari **Enterprise Rent-A-Car**. Perusahaan ini mengukur kualitas layanan cabang-cabangnya hanya dengan **dua pertanyaan**: satu tentang kualitas pengalaman menyewa, satu lagi tentang kemungkinan pelanggan menyewa lagi.

Yang menarik adalah cara mereka menghitungnya. Enterprise **hanya menghitung pelanggan yang memberi nilai tertinggi** (_top box_). Pelanggan yang "cukup puas" tidak dianggap. Alasannya, hanya pelanggan yang benar-benar antusias yang akan kembali dan mengajak orang lain.

Dari sini Reichheld mendapat dua ide: survey bisa dibuat **sangat pendek**, dan yang penting untuk pertumbuhan adalah **pelanggan yang antusias**, bukan rata-rata kepuasan.

### Riset bersama __Satmetrix__

Reichheld kemudian bekerja sama dengan **Satmetrix**, sebuah perusahaan perangkat lunak survey. Mereka menguji sekitar 20 pertanyaan survey kepada ribuan pelanggan di beberapa industri, lalu **mencocokkan jawaban setiap pelanggan dengan perilaku nyatanya**: apakah ia membeli lagi, dan apakah ia benar-benar mereferensikan orang lain.

Pertanyaan yang dicari adalah: dari semua pertanyaan survey, mana yang paling erat hubungannya dengan perilaku nyata?

Hasilnya, pertanyaan **"seberapa besar kemungkinan Anda merekomendasikan..."** menjadi yang terbaik atau kedua terbaik di **11 dari 14** kasus yang diteliti. Logika yang ditawarkan Reichheld: 

> Saat merekomendasikan sesuatu, seseorang mempertaruhkan reputasinya sendiri. Jadi kesediaan merekomendasikan adalah tanda loyalitas yang lebih kuat daripada sekadar pernyataan "saya puas".

### Desember 2003: kelahiran resmi

Hasil riset itu diterbitkan di **_Harvard Business Review_** edisi Desember 2003, dengan judul yang sangat menjual:

> **_"The One Number You Need to Grow"_**

Di artikel inilah istilah _promoters_, _passives_, _detractors_, dan rumus NPS diperkenalkan. Reichheld juga menunjukkan bahwa di beberapa industri, perusahaan dengan NPS lebih tinggi cenderung tumbuh lebih cepat daripada kompetitornya.

### Dari skor menjadi sistem

Setelah itu perkembangannya cepat:

| Tahun | Peristiwa |
|---|---|
| 1996 | Reichheld menerbitkan _The Loyalty Effect_ |
| 2003 | Artikel _"The One Number You Need to Grow"_ terbit di _Harvard Business Review_ |
| 2006 | Buku _The Ultimate Question_ terbit. NPS mulai diadopsi secara luas oleh korporasi |
| 2011 | Buku _The Ultimate Question 2.0_ terbit. Penekanannya bergeser dari _score_ ke _system_ |
| 2021 | Buku _Winning on Purpose_ terbit. Reichheld mengakui NPS banyak disalahgunakan dan memperkenalkan _Earned Growth Rate_ |

Perusahaan-perusahaan besar seperti General Electric, Intuit, American Express, Philips, Allianz, dan Apple termasuk pengadopsi awal. Setelah itu NPS menyebar ke hampir semua industri, dari perbankan, telekomunikasi, _e-commerce_, sampai rumah sakit.

Satu catatan kecil: _Net Promoter_, _NPS_, dan _Net Promoter Score_ adalah **merek dagang terdaftar** milik Bain & Company, Satmetrix (sekarang bagian dari NICE Systems), dan Fred Reichheld. Metodenya sendiri bebas dipakai siapa saja.

### Penciptanya sendiri mengakui masalahnya

Bagian sejarah yang jarang diceritakan adalah yang paling akhir. Pada tahun 2021, Reichheld menulis bahwa NPS telah banyak **disalahgunakan**.

> NPS dijadikan target bonus, diakali, dan dilaporkan tanpa standar yang jelas. Karena skor NPS berasal dari survey yang tidak diaudit, setiap perusahaan bisa melaporkan angka yang paling menguntungkan dirinya.

Sebagai pelengkap, ia mengusulkan **_Earned Growth Rate_**, yaitu ukuran berbasis data akuntansi: berapa bagian dari pertumbuhan pendapatan yang berasal dari pelanggan lama yang kembali membeli dan dari pelanggan baru hasil rekomendasi. Idenya: kalau NPS mengukur **niat** merekomendasikan, _Earned Growth Rate_ mengukur **hasil** dari rekomendasi tersebut.

Jadi, __bahkan penciptanya sendiri tidak menganggap NPS cukup sebagai satu-satunya angka__.

---

## Bagian 3: Kenapa NPS Menjadi Sangat Populer?

Kalau dipikir-pikir, NPS adalah metrik yang luar biasa sukses. Jarang ada konsep riset yang bisa menembus ruang rapat direksi secepat ini. Menurut saya, ada tujuh alasannya.

**1. Sederhana.**

Cukup satu pertanyaan dan satu angka. Survey menjadi pendek, murah, dan tingkat respons lebih tinggi. Dibandingkan kuesioner kepuasan berisi 50 pertanyaan, ini perbaikan yang sangat besar, baik bagi pelanggan yang mengisi maupun bagi perusahaan yang membiayai.

**2. Mudah dipahami oleh semua level.**

"Persentase yang suka dikurangi persentase yang tidak suka." Dari staf lapangan sampai direksi bisa memahaminya tanpa perlu belajar statistik. Bandingkan dengan indeks kepuasan yang dihitung dari model persamaan struktural. Mana yang lebih mudah dijelaskan dalam 30 detik?

**3. Klaimnya menjual.**

Judul artikelnya saja sudah menjanjikan: _satu angka yang Anda butuhkan untuk tumbuh_. NPS dijanjikan berhubungan dengan pertumbuhan pendapatan. Bagi CEO dan investor, metrik pelanggan yang "tersambung" ke pertumbuhan jauh lebih menarik daripada metrik yang berhenti di "pelanggan kita puas".

**4. Bisa dibandingkan.**

Karena formatnya baku, NPS bisa dibandingkan antar-kompetitor, antar-industri, antar-cabang, antar-negara, dan antar-waktu. Dari sini lahir industri _benchmark_ NPS: laporan tahunan tentang NPS rata-rata di setiap industri, yang membuat perusahaan semakin ingin tahu posisinya.

**5. Didorong oleh nama besar.**

Kombinasi _Harvard Business Review_, _Bain & Company_, dan buku _best-seller_ memberi legitimasi yang kuat. Lalu ketika perusahaan sekelas General Electric dan Apple memakainya, muncul efek ikut-ikutan: _"kalau mereka pakai, masa kita tidak?"_

**6. Mudah dijadikan tindakan.**

Pengelompokan _promoters_ dan _detractors_ langsung memberi arah kerja: hubungi _detractors_, cari tahu sebabnya, perbaiki. Karyawan di lapangan tahu apa yang harus dilakukan, tidak perlu menunggu analisis rumit dari kantor pusat.

**7. Didukung oleh ekosistem.**

Hampir semua _platform_ survey menyediakan templat NPS siap pakai. Konsultan menjualnya sebagai program. Banyak perusahaan menjadikannya KPI dan dasar bonus. Semakin banyak yang memakai, semakin mengakar posisinya.

Kalau diperhatikan, dari tujuh alasan di atas, **tidak ada satu pun yang berbunyi "karena NPS adalah ukuran yang paling akurat"**. NPS menang karena praktis dan mudah dikomunikasikan. Dua hal itu memang penting. Tapi keduanya berbeda dengan valid.

---

## Bagian 4: Kelemahan NPS, Kenapa Ia Terlalu Menyederhanakan Kinerja _Marketing_?

Kinerja _marketing_ adalah sesuatu yang **multidimensi**. Ada _awareness_, ada pertimbangan, ada _trial_, ada pembelian ulang, ada pangsa pasar, ada harga, ada distribusi, ada profit.

NPS memadatkan semuanya menjadi:

- **satu angka**,
- dari **satu pertanyaan**,
- tentang **satu niat** (merekomendasikan),
- pada **satu kelompok orang** (pelanggan yang ada saat ini).

Di setiap tahap pemadatan itu, ada informasi yang hilang. Saya kelompokkan kelemahannya menjadi enam.

### Kelemahan 1: NPS hanya memotret sebagian kecil dari kinerja _marketing_

**Hanya pelanggan yang ada.**

Survey NPS umumnya ditanyakan kepada pelanggan saat ini. Padahal tugas _marketing_ jauh lebih luas: membangun _awareness_, menambah penetrasi, dan merebut pembeli baru. Orang yang belum pernah membeli tidak ditanya. Pelanggan yang sudah berhenti membeli juga tidak ditanya.

Akibatnya ada efek yang cukup berbahaya: **NPS bisa naik justru karena pelanggan yang kecewa sudah pergi**. Ketika pelanggan yang tidak puas berhenti membeli, mereka keluar dari daftar responden. Yang tersisa adalah pelanggan yang relatif puas. NPS naik, padahal jumlah pelanggan turun. Ini adalah bentuk _survivorship bias_.

**Loyalitas bukan sumber utama pertumbuhan.**

NPS dibangun di atas keyakinan bahwa pertumbuhan datang dari loyalitas. 

> Tapi riset dari Ehrenberg-Bass Institute, yang dipopulerkan Byron Sharp lewat buku _How Brands Grow_, menunjukkan hal yang berbeda: brand tumbuh terutama dengan **menambah jumlah pembeli** (penetrasi), bukan dengan membuat pembeli yang ada menjadi lebih loyal.

Ada juga pola yang disebut **_double jeopardy_**: _brand_ kecil punya pembeli yang lebih sedikit, **dan** pembelinya sedikit kurang loyal dibandingkan _brand_ besar. Dengan kata lain, metrik loyalitas cenderung **mengikuti** ukuran _brand_, bukan mendahuluinya. Di sisi lain, _brand_ kecil yang _niche_ bisa saja punya NPS tinggi dari sekelompok kecil penggemar setia, sementara pangsa pasarnya tidak ke mana-mana.

**Tidak ada dimensi uang.**

_Promoter_ belum tentu pelanggan yang menguntungkan. Diskon besar-besaran, gratis ongkos kirim, dan layanan yang berlebihan hampir pasti menaikkan NPS. Tapi semuanya menggerus margin. NPS tidak bisa membedakan pelanggan yang antusias karena produknya bagus dengan pelanggan yang antusias karena harganya terlalu murah.

### Kelemahan 2: Yang diukur adalah niat, bukan perilaku

**"Bersedia merekomendasikan" tidak sama dengan "merekomendasikan".**

Menjawab 9 atau 10 di kuesioner tidak butuh usaha apa-apa. Benar-benar bercerita ke teman tentang sebuah brand adalah hal yang berbeda. Dan dari "merekomendasikan" ke "temannya ikut membeli" masih ada jarak lagi.

**Label _detractor_ menyesatkan.**

Kata _detractor_ memberi kesan bahwa orang-orang ini aktif menjelek-jelekkan brand kita. Kenyataannya, banyak responden yang memberi nilai 5 atau 6 tidak pernah mengatakan hal negatif kepada siapa pun. Mereka hanya biasa saja. East, Romaniuk, dan Lomax (2011) menunjukkan bahwa sebagian besar _word of mouth_ negatif justru datang dari **mantan pelanggan** dan orang yang **tidak pernah menjadi pelanggan**. Padahal dua kelompok inilah yang tidak disurvei.

**Relevansi rekomendasi berbeda di setiap kategori.**

Pertanyaan rekomendasi masuk akal untuk kategori seperti restoran, _gadget_, atau jasa keuangan. Orang memang saling bertanya tentang hal-hal tersebut. Tapi bagaimana dengan:

- **Produk _low-involvement_** seperti gula, garam, sabun, atau air mineral? Seseorang bisa sangat loyal pada satu merek selama puluhan tahun tanpa pernah sekali pun merekomendasikannya. Bukan karena tidak suka, tapi karena tidak ada yang bertanya.
- **Produk yang sifatnya pribadi**, yang orang enggan membicarakannya?
- **Pasar tanpa pilihan**, di mana penyedianya hanya satu?
- **Pasar B2B**, di mana keputusan pembelian dibuat oleh komite, bukan oleh orang yang mengisi survey?

Di kategori-kategori seperti ini, skor rendah bisa saja berarti "saya tidak pernah merekomendasikan apa pun", bukan "saya tidak suka brand ini".


### Kelemahan 3: Informasi hilang dalam perhitungannya

**Dari 11 pilihan menjadi 3 kelompok, lalu menjadi 1 angka.**

Bayangkan dua brand dengan hasil survey berikut:

| | _Promoters_ | _Passives_ | _Detractors_ | NPS |
|---|---|---|---|---|
| **Brand A** | 50% | 0% | 50% | **0** |
| **Brand B** | 0% | 100% | 0% | **0** |

NPS keduanya sama persis. Tapi kondisinya sangat berbeda. Brand A adalah brand yang **membelah** pelanggannya: separuh sangat suka, separuh tidak suka. Brand B adalah brand yang **datar**: semua orang merasa "lumayan". Strategi untuk keduanya jelas tidak sama, tapi NPS tidak bisa membedakannya.

**Titik potongnya arbitrer.**

Coba perhatikan apa yang terjadi kalau seorang pelanggan berubah pikiran:

| Perubahan skor | Perubahan kelompok | Efek ke NPS |
|---|---|---|
| Dari 0 ke 6 | _Detractor_ tetap _detractor_ | **Tidak ada** |
| Dari 6 ke 7 | _Detractor_ menjadi _passive_ | Naik |
| Dari 8 ke 9 | _Passive_ menjadi _promoter_ | Naik |
| Dari 9 ke 10 | _Promoter_ tetap _promoter_ | **Tidak ada** |

Perbaikan besar dari 0 ke 6 tidak mengubah apa pun, sedangkan pergeseran kecil dari 8 ke 9 dihitung. Batas 6/7 dan 8/9 juga dipakai secara seragam untuk semua negara, semua budaya, dan semua kategori produk, tanpa pernah dikalibrasi ulang.

**Skornya tidak diagnostik.**

NPS turun 5 poin. Kenapa? Karena harga? Kualitas? Ketersediaan di toko? Layanan? Iklan kompetitor? Angka NPS sendiri tidak bisa menjawabnya. Tanpa pertanyaan lanjutan dan analisis tambahan, NPS hanya memberi tahu bahwa ada sesuatu yang berubah, bukan apa yang berubah.

### Kelemahan 4: Lemah secara statistik

Ini bagian yang paling dekat dengan pekerjaan saya, dan menurut saya paling jarang disadari.

**_Margin of error_ NPS lebih lebar dari yang dikira.**

NPS adalah **selisih dua proporsi** yang berasal dari sampel yang sama. Variansnya adalah:

<div class="text-center"><img src="https://latex.codecogs.com/svg.latex?%5Chuge%20%5Ctext%7BVar%7D%28NPS%29%20%3D%20%5Cfrac%7Bp%20%2B%20d%20-%20%28p%20-%20d%29%5E2%7D%7Bn%7D" alt="varians NPS sama dengan p ditambah d dikurangi kuadrat dari p dikurangi d, dibagi n"></div>

dengan `p` adalah proporsi _promoters_, `d` adalah proporsi _detractors_, dan `n` adalah jumlah responden.

Di __R__, fungsinya bisa dibuat seperti ini:

```r
nps_moe <- function(promoter, passive, detractor, z = 1.96) {
  n <- promoter + passive + detractor
  p <- promoter / n
  d <- detractor / n
  nps <- p - d
  se  <- sqrt((p + d - (p - d)^2) / n)
  round(100 * c(nps = nps, bawah = nps - z * se, atas = nps + z * se), 1)
}

nps_moe(100, 60, 40)     # n = 200
#   nps bawah  atas 
#  30.0  19.2  40.8 

nps_moe(200, 120, 80)    # n = 400
#   nps bawah  atas 
#  30.0  22.3  37.7 

nps_moe(500, 300, 200)   # n = 1.000
#   nps bawah  atas 
#  30.0  25.2  34.8 
```

Dengan komposisi 50% _promoters_ dan 20% _detractors_:

| Jumlah responden | NPS | Rentang 95% | _Margin of error_ |
|---|---|---|---|
| 200 | +30 | +19,2 sampai +40,8 | ± 10,8 poin |
| 400 | +30 | +22,3 sampai +37,7 | ± 7,7 poin |
| 1.000 | +30 | +25,2 sampai +34,8 | ± 4,8 poin |

Sebagai pembanding, _margin of error_ untuk satu proporsi di skenario terburuk (50%) dengan 400 responden adalah ± 4,9 poin. Jadi dengan jumlah responden yang sama, **_margin of error_ NPS sekitar satu setengah kali lebih lebar** daripada _margin of error_ proporsi biasa yang kita hafal.

**Perubahan antarperiode lebih tidak pasti lagi.**

Yang biasanya dibahas di rapat bukan angka NPS-nya, tapi **perubahannya** dibandingkan periode lalu. Perubahan adalah selisih dari dua angka yang sama-sama tidak pasti, sehingga _margin of error_-nya lebih lebar lagi (dikalikan akar dua). Untuk dua gelombang survey yang masing-masing 400 responden:

```
MoE perubahan NPS = 1,41 x 7,7 = ± 10,8 poin
```

Saya coba simulasikan. Misalkan NPS yang sebenarnya **tetap +30** dan tidak ada perubahan apa pun. Setiap periode kita melakukan survey terhadap 400 responden. Seberapa sering NPS hasil survey "berubah" 5 poin atau lebih dibandingkan periode sebelumnya?

```r
set.seed(101)
a <- t(rmultinom(1e5, 400, c(0.5, 0.3, 0.2)))   # periode lalu
b <- t(rmultinom(1e5, 400, c(0.5, 0.3, 0.2)))   # periode ini
selisih <- ((a[, 1] - a[, 3]) - (b[, 1] - b[, 3])) / 4
mean(abs(selisih) >= 5)
# sekitar 0.38
```

**Sekitar 38% dari waktu.** Lebih dari satu dari tiga periode, NPS akan terlihat naik atau turun minimal 5 poin, padahal tidak ada yang berubah. Kalimat "NPS kita naik 4 poin, bagus!" di awal tulisan ini, dengan 400 responden, tidak bisa dibedakan dari kebetulan.

Masalah yang sama untuk persentase _user_ pernah saya bahas panjang di tulisan [_Survey 100 Orang Setiap Kuartal untuk Menilai Tim Marketing_](https://ikanx101.com/blog/target-tracking/). Semua jebakan di tulisan tersebut (cerita yang dibangun dari _noise_, _regression to the mean_, teguran yang seolah-olah manjur) berlaku juga untuk NPS, dengan _noise_ yang lebih besar.


**Bias gaya menjawab.**

Cara orang memakai skala 0 sampai 10 berbeda-beda. Responden di beberapa negara terbiasa memberi nilai tinggi, sedangkan di negara lain nilai 7 atau 8 sudah dianggap pujian besar. Akibatnya, NPS lintas negara tidak setara, dan _benchmark_ global bisa menyesatkan.

**Efek metode survey.**

Survey lewat telepon, tatap muka, _online_, atau aplikasi bisa menghasilkan skor yang berbeda untuk brand yang sama. Responden cenderung memberi nilai lebih tinggi kalau ada pewawancara di hadapannya. Mengganti metode survey di tengah jalan bisa menggeser NPS tanpa ada perubahan apa pun di sisi pelanggan.

### Kelemahan 5: Bukti hubungannya dengan pertumbuhan lemah

Klaim terbesar NPS adalah hubungannya dengan pertumbuhan. Justru di sinilah kritik akademis paling keras.

- **Analisis awalnya tidak membuktikan prediksi.** Reichheld mengorelasikan NPS dengan pertumbuhan perusahaan pada periode yang sama atau periode sebelumnya. Itu menunjukkan bahwa keduanya berhubungan, tapi tidak menunjukkan bahwa NPS hari ini **memprediksi** pertumbuhan di masa depan.
- **Upaya replikasi tidak berhasil.** Keiningham, Cooil, Andreassen, dan Aksoy (2007) mencoba mengulang analisis tersebut dengan data yang lebih panjang, dan tidak menemukan bahwa NPS lebih unggul daripada indeks kepuasan pelanggan biasa. Morgan dan Rego (2006) sampai pada kesimpulan serupa.
- **Korelasi bukan sebab-akibat.** Bisa saja arahnya terbalik: perusahaan yang sedang tumbuh (produknya baru, tokonya makin banyak, sedang ramai dibicarakan) membuat pelanggannya lebih antusias. Atau ada faktor ketiga yang menaikkan keduanya sekaligus.

Jadi klaim "satu angka yang Anda butuhkan untuk tumbuh" sampai sekarang belum punya dukungan yang kokoh.

### Kelemahan 6: Rusak ketika dijadikan target

Ada satu prinsip yang dikenal sebagai **Hukum Goodhart**:

> Ketika sebuah ukuran dijadikan target, ia berhenti menjadi ukuran yang baik.

Begitu NPS dijadikan KPI dan dasar bonus, orang akan mengoptimalkan **angkanya**, bukan pengalaman pelanggannya. Bentuknya macam-macam, dan saya yakin rekan-rekan pernah mengalaminya sebagai pelanggan:

- Petugas yang berpesan, _"nanti kalau ada survey, tolong kasih nilai 10 ya, Pak."_
- Survey yang hanya dikirim kepada pelanggan yang transaksinya lancar.
- Survey yang dikirim tepat setelah momen menyenangkan, misalnya setelah pelanggan menerima hadiah.
- Pelanggan yang mengeluh "diselesaikan" dulu sebelum survey dikirim, atau justru tidak dikirimi survey sama sekali.

Hasilnya adalah angka NPS yang terus naik dari tahun ke tahun, sementara bisnisnya begitu-begitu saja.

> **NPS bukan angka yang salah. NPS adalah angka yang dibebani tugas terlalu berat.** Sebagai salah satu sinyal sentimen pelanggan, ia berguna. Sebagai rapor kinerja _marketing_, ia tidak sanggup.

---

## Bagian 5: Apakah NPS Bisa Di-_forecast_?

Pertanyaan ini muncul dari pekerjaan saya sendiri. Saat ini saya sedang membuat _forecast_ NPS, dan pendekatan yang saya pakai adalah mem-_forecast_ persentase _promoters_ dan _detractors_ dengan metode Bayesian. Bagian ini adalah rangkuman dari apa yang saya pelajari, termasuk catatan untuk diri saya sendiri.

### Bisa, tapi ingat apa yang sedang di-_forecast_

Secara teknis, NPS bisa di-_forecast_. NPS yang diukur secara berkala adalah sebuah deret waktu, dan deret waktu bisa di-_forecast_.

Tapi ada satu hal yang membedakan NPS dari deret waktu seperti penjualan. Penjualan bulan lalu adalah angka yang pasti (tercatat di sistem). NPS bulan lalu adalah **estimasi dari survey**, yang mengandung _sampling error_. Dari Bagian 4, kita tahu _sampling error_-nya tidak kecil.

Artinya, setiap titik data NPS terdiri dari dua bagian:

```
NPS hasil survey = NPS yang sebenarnya + noise dari sampling
```

_Forecast_ yang baik harus bisa memisahkan keduanya. Kalau tidak, model akan sibuk "mengejar" naik-turun yang sebenarnya hanya kebetulan. Dan pada deret yang pendek (misalnya 8 sampai 12 kuartal), kita harus siap menerima kenyataan bahwa _forecast_ terbaik sering kali tidak jauh dari **nilai terakhir yang dihaluskan**.

### Pilihan metode

Dari yang paling sederhana sampai yang paling sesuai dengan struktur datanya:

| Pendekatan | Cara kerja | Catatan |
|---|---|---|
| **Deret waktu langsung pada angka NPS** (_exponential smoothing_, ARIMA) | NPS diperlakukan sebagai satu angka biasa | Paling mudah. Tapi mengabaikan jumlah responden di setiap periode dan batas −100 sampai +100 |
| **_State-space_ / _Kalman filter_** | NPS hasil survey = NPS laten + _error_ sampling yang variansnya diketahui dari `n` | Memisahkan sinyal dari _noise_ secara eksplisit. Periode dengan responden sedikit otomatis kurang dipercaya |
| **Komposisional** | Tiga proporsi di-_forecast_ sekaligus lewat transformasi _log-ratio_, lalu dimodelkan dengan _exponential smoothing_ atau VAR | Menjamin total ketiga proporsi selalu 100% |
| **_Bayesian dynamic multinomial_** | Jumlah _promoters_, _passives_, dan _detractors_ mengikuti distribusi multinomial. Proporsi latennya bergerak perlahan dari waktu ke waktu (_random walk_ pada skala logit) | Paling sesuai dengan struktur data NPS |
| **Ordinal dinamis** | Model _ordered logit_ dengan satu "rata-rata sentimen" laten yang bergerak dari waktu ke waktu | Lebih hemat parameter, dan memanfaatkan fakta bahwa ketiga kelompok itu berurutan |
| **Hierarkis** | Banyak brand, segmen, atau wilayah dimodelkan bersama dan saling "meminjam" informasi | Berguna kalau jumlah responden per segmen sedikit |
| **Dengan kovariat** | Menambahkan _driver_ seperti jumlah keluhan, kecepatan layanan, perubahan harga, atau aktivitas kompetitor | Bisa dipakai untuk simulasi "bagaimana jika" |

### Kenapa mem-_forecast_ komponennya lebih baik

Mem-_forecast_ _promoters_ dan _detractors_, lalu menghitung NPS dari keduanya, menurut saya lebih baik daripada mem-_forecast_ angka NPS secara langsung. Alasannya:

1. **Sesuai dengan cara NPS dibentuk.** NPS bukan angka yang berdiri sendiri. Ia turunan dari tiga kelompok responden.
2. **Informasinya lebih kaya.** NPS +30 bisa datang dari 50% dikurangi 20%, atau dari 35% dikurangi 5%. Dengan mem-_forecast_ komponennya, kita tahu **apa** yang diperkirakan berubah: _promoters_-nya bertambah, atau _detractors_-nya berkurang?
3. **Ketidakpastiannya datang dengan sendirinya.** Dalam pendekatan Bayesian, kita mengambil banyak sampel dari _posterior_. Di setiap sampel, tinggal hitung `promoters − detractors`. Sebaran hasilnya adalah sebaran _forecast_ NPS, lengkap dengan rentangnya.
4. **Cocok untuk data yang sedikit.** Survey berkala jarang punya deret yang panjang. Bayesian tetap bisa bekerja dengan data pendek, dan memungkinkan kita memasukkan pengetahuan dari luar data lewat _prior_.

Bagi rekan-rekan yang belum familiar dengan Bayesian, silakan baca dulu tulisan saya [_Mengenal Analisa Bayesian yang Hasilnya Lebih Holistik_](https://ikanx101.com/blog/bayes-ian/).

### Enam catatan untuk pendekatan Bayesian

Ini adalah daftar periksa yang saya buat untuk pekerjaan saya sendiri.

**Catatan 1: Jangan memodelkan _promoters_ dan _detractors_ secara terpisah.**

Godaan terbesarnya adalah membuat dua model: satu model Beta-Binomial untuk persentase _promoters_, satu lagi untuk persentase _detractors_, lalu hasilnya dikurangkan. Ini keliru, karena keduanya **tidak saling bebas**. Dalam satu survey, setiap responden yang menjadi _promoter_ otomatis bukan _detractor_. Kalau _promoters_ kebetulan lebih banyak, _detractors_ cenderung lebih sedikit. Secara matematis, kovarians keduanya negatif (`−pd/n`).

Akibatnya ada dua:

- **Rentang NPS menjadi terlalu sempit.** Dengan 400 responden (50% _promoters_, 20% _detractors_), _margin of error_ NPS yang benar adalah ± 7,7 poin. Kalau keduanya dianggap saling bebas, hasilnya hanya ± 6,3 poin. Kita menjadi lebih yakin daripada yang seharusnya.
- **Hasilnya bisa mustahil.** Tidak ada yang menjamin persentase _promoters_ ditambah persentase _detractors_ tidak melebihi 100%.

Solusinya adalah memodelkan **tiga kelompok sekaligus**, dengan _passives_ ikut di dalamnya. Pasangan Beta-Binomial diganti dengan **Dirichlet-Multinomial**, yang cara memperbaruinya sama sederhananya:

```
alpha_promoter  baru = alpha_promoter  lama + jumlah promoters  periode ini
alpha_passive   baru = alpha_passive   lama + jumlah passives   periode ini
alpha_detractor baru = alpha_detractor lama + jumlah detractors periode ini
```

**Catatan 2: Pastikan ada komponen dinamisnya.**

Memperbarui _posterior_ setiap periode dengan cara di atas mengasumsikan bahwa proporsi yang sebenarnya **tidak pernah berubah**. Data dua tahun lalu diberi bobot yang sama dengan data kuartal lalu. Itu adalah **estimasi**, bukan _forecast_. Semakin panjang datanya, semakin lambat model merespons perubahan yang nyata.

Ada dua jalan keluarnya:

- **Faktor lupa** (_discounting_): bukti lama dikalikan dengan angka di bawah 1 setiap kali data baru masuk, sehingga pengaruhnya memudar perlahan.
- **Model dinamis**: proporsi laten diizinkan bergerak dari waktu ke waktu, biasanya dengan _random walk_ pada skala logit. Secara ringkas:

```
jumlah (promoters, passives, detractors) pada periode t ~ Multinomial(n_t, proporsi_t)
proporsi_t   = softmax(eta_t)
eta_t        = eta_(t-1) + guncangan kecil
```

Seberapa besar "guncangan kecil" itu diestimasi dari data. Kalau datanya menunjukkan sentimen pelanggan stabil, guncangannya kecil dan _forecast_-nya mendatar. Kalau datanya menunjukkan pergerakan, model akan mengikutinya.

**Catatan 3: Pakai jumlah responden, bukan persentase.**

Yang dimasukkan ke model adalah **jumlah orang** di setiap kelompok, bukan persentasenya. Dengan begitu, periode dengan 100 responden otomatis diberi bobot lebih kecil daripada periode dengan 1.000 responden. Kalau datanya memakai pembobotan atau desain survey yang kompleks, pakai **ukuran sampel efektif**, bukan jumlah responden mentah.

**Catatan 4: Bedakan NPS laten dengan NPS yang akan muncul di survey.**

Ini jebakan yang sama dengan yang saya bahas di tulisan [_target tracking_](https://ikanx101.com/blog/target-tracking/). Ada dua jenis _forecast_:

| Jenis | Pertanyaan yang dijawab |
|---|---|
| **NPS laten** | "Berapa NPS yang sebenarnya di populasi pelanggan?" |
| **NPS prediktif** | "Berapa angka NPS yang akan keluar dari survey periode depan?" |

Yang kedua selalu lebih lebar, karena survey periode depan juga punya _sampling error_-nya sendiri. Contoh sederhana dengan data 200 _promoters_, 120 _passives_, dan 80 _detractors_, serta survey berikutnya 400 responden:

```r
set.seed(101)
rdirichlet <- function(m, alpha) {
  x <- matrix(rgamma(m * length(alpha), shape = alpha),
              ncol = length(alpha), byrow = TRUE)
  x / rowSums(x)
}

# posterior: prior Dirichlet(1, 1, 1) + data
draw <- rdirichlet(50000, c(1, 1, 1) + c(200, 120, 80))

# NPS laten
nps_laten <- draw[, 1] - draw[, 3]
round(100 * quantile(nps_laten, c(.025, .5, .975)), 1)
#  2.5%   50% 97.5% 
#  22.0  29.8  37.3 

# NPS prediktif untuk survey berikutnya (n = 400)
y <- t(apply(draw, 1, function(pr) rmultinom(1, 400, pr)))
nps_pred <- (y[, 1] - y[, 3]) / 400
round(100 * quantile(nps_pred, c(.025, .5, .975)), 1)
#  2.5%   50% 97.5% 
#  18.8  29.8  40.5 
```

| Jenis | Rentang 95% |
|---|---|
| NPS laten | +22,0 sampai +37,3 |
| NPS prediktif (survey 400 responden) | +18,8 sampai +40,5 |

Kalau _forecast_ akan dibandingkan dengan **angka survey periode depan** (dan hampir selalu begitu), yang dipakai harus rentang **prediktif**. Memakai rentang laten akan membuat hasil survey terlalu sering jatuh di luar _forecast_, padahal tidak terjadi apa-apa.

**Catatan 5: Validasi dengan _backtest_.**

Model yang canggih belum tentu lebih baik. Cara mengujinya adalah **_rolling-origin backtest_**: pakai data sampai periode tertentu untuk mem-_forecast_ periode berikutnya, bandingkan dengan kenyataan, lalu geser satu periode dan ulangi. Dua hal yang perlu dicek:

- **Apakah modelnya mengalahkan cara naif?** Misalnya dibandingkan dengan "NPS periode depan sama dengan periode ini" atau "sama dengan rata-rata empat periode terakhir". Kalau tidak menang, itu bukan berarti modelnya salah. Itu tanda bahwa sinyal di dalam datanya memang kecil.
- **Apakah rentangnya jujur?** Rentang 90% seharusnya memuat hasil aktual sekitar 90% dari waktu. Kalau hanya 60%, rentangnya terlalu sempit.

**Catatan 6: Waspadai perubahan yang bukan dari pelanggan.**

Pergantian vendor survey, pergantian metode (dari tatap muka ke _online_), perubahan urutan pertanyaan, atau perubahan komposisi responden bisa menggeser NPS tanpa ada perubahan sentimen pelanggan. Model tidak tahu soal ini kecuali kita memberi tahu. Catat semua perubahan metodologi, dan perlakukan sebagai patahan di dalam deret datanya.

### _Summary_ Bagian 5

> **NPS bisa di-_forecast_, dan pendekatan Bayesian pada komponennya adalah arah yang tepat.** Syaratnya: ketiga kelompok dimodelkan bersama, modelnya mengizinkan perubahan dari waktu ke waktu, yang dimasukkan adalah jumlah responden, dan rentang yang dilaporkan adalah rentang prediktif yang sudah diuji lewat _backtest_.

Tapi _forecast_ yang bagus dari sebuah metrik yang maknanya belum jelas tetaplah _forecast_ dari metrik yang maknanya belum jelas. Itulah kenapa bagian terakhir ini menurut saya yang paling penting.

---

## Bagian 6: Bagaimana Membuat NPS Lebih Bermakna?

Misalkan kita sudah punya semuanya: NPS, metrik perilaku (pembelian ulang, retensi, frekuensi beli), dan metrik pasar (penetrasi, pangsa pasar, _awareness_). Apa yang harus dilakukan?

Jawaban yang paling sering saya lihat adalah **menyandingkan** semuanya di satu _dashboard_. NPS di pojok kiri, pangsa pasar di pojok kanan. Itu belum cukup.

> **Kuncinya adalah menghubungkan, bukan menyandingkan.** NPS menjadi bermakna ketika terbukti, **di data kita sendiri**, bahwa ia menjelaskan atau mendahului perilaku pelanggan.

Berikut delapan langkahnya.

### Langkah 1: Validasi dulu, apakah _promoters_ memang berperilaku berbeda?

Ini langkah pertama dan yang paling menentukan. Di level responden, bandingkan perilaku ketiga kelompok **setelah** survey dilakukan:

| Yang dibandingkan | Pertanyaannya |
|---|---|
| Frekuensi beli | Apakah _promoters_ membeli lebih sering? |
| Nilai belanja | Apakah _promoters_ berbelanja lebih banyak? |
| Retensi | Apakah _detractors_ lebih banyak yang berhenti membeli? |
| _Share of wallet_ | Apakah _promoters_ memberi porsi belanja kategori yang lebih besar kepada brand kita? |

Ada dua kemungkinan hasilnya:

- **Berbeda nyata.** Berarti NPS valid untuk kategori kita, dan layak dipantau.
- **Tidak berbeda.** Berarti pertanyaan rekomendasi tidak relevan di kategori ini. Ini bukan kegagalan analisis. Ini **temuan penting** yang bisa menghemat banyak waktu rapat.

Sekalian **uji titik potongnya**. Bisa jadi di data kita, perilaku baru benar-benar berbeda di skor 8 ke atas. Atau justru hanya skor 10 yang berbeda dari lainnya. Tidak ada alasan untuk menganggap batas 6/7 dan 8/9 yang dibuat di Amerika Serikat dua puluh tahun lalu otomatis cocok untuk kategori dan konsumen kita.

Satu catatan praktis: langkah ini butuh data yang **tersambung per individu**, misalnya lewat nomor keanggotaan atau data transaksi. Di kategori seperti FMCG, sambungan ini biasanya tidak ada. Alternatifnya adalah memakai perilaku yang dilaporkan responden di survey yang sama (dengan segala keterbatasannya), atau memakai data panel rumah tangga.

### Langkah 2: Terjemahkan ke rupiah

Kalau Langkah 1 menunjukkan bahwa ketiga kelompok memang berbeda, hitung **nilai rata-rata pelanggan** di setiap kelompok. Lalu buat simulasi sederhana:

> _"Kalau 5% dari detractors berhasil kita naikkan menjadi passives, berapa tambahan pendapatan dalam setahun?"_

Dengan begitu, NPS punya nilai ekonomi. Kenaikan satu poin NPS tidak lagi sekadar "bagus", tapi setara dengan sekian rupiah. Ini juga membantu memutuskan apakah biaya untuk menaikkan NPS sepadan dengan hasilnya.

### Langkah 3: Pecah per segmen yang penting bagi bisnis

Satu angka NPS total menyembunyikan terlalu banyak hal. Pecah berdasarkan:

- **Nilai pelanggan**: _heavy buyer_, _medium buyer_, dan _light buyer_. Seorang _detractor_ di kelompok _heavy buyer_ jauh lebih mahal daripada seorang _detractor_ di kelompok _light buyer_.
- **Lama menjadi pelanggan**: pelanggan baru dan pelanggan lama sering punya alasan yang sangat berbeda.
- **_Channel_**, **wilayah**, dan **lini produk**.

Bisa juga dibuat **NPS berbobot nilai**, yaitu setiap responden ditimbang berdasarkan kontribusi belanjanya. Hasilnya menjawab pertanyaan yang sedikit berbeda: bukan "berapa persen **orang** yang antusias", tapi "berapa persen **pendapatan** kita yang datang dari orang yang antusias".

Satu peringatan: semakin kecil segmennya, semakin sedikit respondennya, dan semakin lebar _margin of error_-nya. Jangan sampai kita memecah data sampai setiap segmen hanya berisi 30 orang lalu sibuk membahas perbedaan antarsegmen yang sebenarnya hanya _noise_.

### Langkah 4: Ukur secara relatif terhadap kompetitor

Tanyakan pertanyaan yang sama untuk brand lain yang **juga dipakai** oleh responden. Lalu lihat **peringkatnya**, bukan hanya skornya.

Riset Keiningham dan rekan-rekannya (yang dikenal sebagai _Wallet Allocation Rule_) menunjukkan bahwa peringkat relatif sebuah brand di benak pelanggan jauh lebih kuat hubungannya dengan _share of wallet_ dibandingkan skor absolutnya. Logikanya sederhana:

| | Skor untuk brand kita | Skor untuk kompetitor | Posisi kita |
|---|---|---|---|
| Pelanggan A | 9 | 10 | Nomor dua |
| Pelanggan B | 7 | 5 | Nomor satu |

Menurut NPS, pelanggan A adalah _promoter_ dan pelanggan B adalah _passive_. Tapi dari sisi dompet, pelanggan B kemungkinan memberi porsi belanja yang lebih besar kepada kita, karena di matanya kita yang terbaik.

### Langkah 5: Perluas basisnya ke pasar

Untuk mengatasi masalah "hanya pelanggan yang ada" (Kelemahan 1), gabungkan NPS dengan penetrasi. Salah satu caranya adalah menyatakan _promoters_ sebagai persentase dari **seluruh pembeli kategori**, bukan dari pelanggan kita saja.

| | Brand X | Brand Y |
|---|---|---|
| Penetrasi di antara pembeli kategori | 10% | 40% |
| Persentase _promoters_ di antara pelanggannya | 60% | 35% |
| **_Promoters_ sebagai persen dari seluruh pembeli kategori** | **6%** | **14%** |

Dilihat dari persentase _promoters_ saja, Brand X jauh lebih unggul. Tapi di pasar, jumlah orang yang antusias terhadap Brand Y lebih dari dua kali lipat. Kedua angka itu sama-sama benar. Mereka menjawab pertanyaan yang berbeda.

Sertakan juga **pelanggan yang sudah berhenti membeli**. Alasan mereka pergi sering kali lebih informatif daripada alasan pelanggan yang masih bertahan.

### Langkah 6: Cari tahu penyebabnya

NPS menjawab "berapa". Untuk menjawab "kenapa", butuh dua alat tambahan:

- **Analisis _driver_.** Minta responden menilai beberapa atribut (rasa, harga, ketersediaan, kemasan, layanan, dan seterusnya), lalu cari atribut mana yang paling erat hubungannya dengan skor rekomendasi. Alatnya bisa regresi ordinal atau analisis _relative importance_. Hasilnya dipetakan ke dalam matriks **kepentingan vs kinerja**: atribut yang penting tapi kinerjanya rendah adalah prioritas perbaikan.
- **Pertanyaan terbuka.** "Apa alasan utama Anda memberi nilai tersebut?" Jawabannya dikodekan per tema, lalu dibandingkan antara _promoters_ dan _detractors_.

### Langkah 7: Uji apakah NPS mendahului atau mengikuti

Di level agregat, periksa hubungan antara NPS dan metrik perilaku atau pasar pada beberapa jeda waktu (_lag_). Apakah perubahan NPS kuartal ini diikuti perubahan retensi atau pangsa pasar kuartal depan?

- **Kalau NPS mendahului**, ia bisa dipakai sebagai **peringatan dini**. Inilah peran yang paling berharga.
- **Kalau NPS bergerak bersamaan atau justru mengikuti**, ia hanyalah **cermin** dari hasil yang sudah terjadi. Tetap boleh dipantau, tapi jangan diharapkan memberi tahu sesuatu yang belum kita ketahui dari data penjualan.

Dengan deret yang pendek, hasil uji seperti ini hanya bersifat indikatif. Jangan membangun strategi besar di atas korelasi dari delapan titik data.

### Langkah 8: Laporkan dengan jujur

- **Tampilkan sebaran skor 0 sampai 10**, bukan hanya satu angka. Ingat kasus Brand A dan Brand B di Bagian 4.
- **Tampilkan rentang kepercayaannya.** Pakai fungsi `nps_moe()` di Bagian 4.
- **Tetapkan sejak awal seberapa besar perubahan yang dianggap nyata.** Supaya naik-turun yang masih di dalam batas _noise_ tidak dibahas sebagai keberhasilan atau kegagalan.
- **Jangan jadikan NPS dasar bonus.** Pakai NPS untuk belajar dan untuk menindaklanjuti keluhan pelanggan. Begitu ia menentukan bonus, Hukum Goodhart akan bekerja.

### Dari mana mulainya?

Delapan langkah sekaligus tentu berat. Kalau harus memilih urutannya:

| Urutan | Langkah | Alasannya |
|---|---|---|
| 1 | **Langkah 1**: validasi dengan data perilaku | Menentukan apakah langkah-langkah lainnya layak dikerjakan |
| 2 | **Langkah 8**: laporkan dengan rentang kepercayaan | Paling murah, dan langsung mengurangi salah baca di ruang rapat |
| 3 | **Langkah 3 dan 6**: pecah per segmen, cari penyebabnya | Paling cepat menghasilkan keputusan |
| 4 | **Langkah 2**: terjemahkan ke rupiah | Untuk meyakinkan manajemen |
| 5 | **Langkah 4, 5, dan 7** | Butuh perubahan kuesioner atau deret data yang lebih panjang |

---

# _Epilog_

## Limitasi

Sebelum menutup, ada beberapa hal yang perlu saya sampaikan soal tulisan ini:

1. **Angka-angka contoh di tulisan ini adalah angka rekaan** untuk menjelaskan konsep (misalnya komposisi 50% _promoters_ dan 20% _detractors_, atau tabel Brand X dan Brand Y). Bukan data dari brand mana pun.
2. **Rumus _margin of error_ NPS mengasumsikan responden dipilih secara acak sederhana.** Kalau survey memakai kuota, _cluster_, atau pembobotan, _margin of error_ yang sebenarnya lebih lebar lagi.
3. **Rumus tersebut juga memakai pendekatan distribusi normal.** Untuk jumlah responden yang kecil atau NPS yang mendekati −100 atau +100, pendekatan ini kurang akurat. Cara Bayesian di Bagian 5 lebih aman untuk kondisi seperti itu.
4. **Contoh Bayesian di Bagian 5 adalah versi paling sederhana** (Dirichlet-Multinomial dengan _prior_ `Dirichlet(1, 1, 1)`, satu periode data, tanpa komponen dinamis). Tujuannya hanya untuk menunjukkan beda antara rentang laten dan rentang prediktif. Model dinamis yang sesungguhnya butuh perangkat seperti Stan.
5. **Kritik akademis terhadap NPS juga punya kritiknya sendiri.** Para pendukung NPS berargumen bahwa beberapa studi replikasi memakai data atau definisi yang berbeda dari riset aslinya. Perdebatannya masih berjalan. Yang bisa saya katakan dengan cukup yakin: klaim bahwa NPS adalah **satu-satunya** angka yang dibutuhkan tidak didukung oleh bukti yang ada.
6. **Delapan langkah di Bagian 6 tidak semuanya bisa dikerjakan di semua kategori.** Terutama Langkah 1, yang sangat bergantung pada ada-tidaknya data yang tersambung per individu.

## Penutup

Kembali ke kalimat di awal tulisan: _"NPS kita kuartal ini naik 4 poin. Bagus!"_

Setelah semua pembahasan di atas, ada beberapa pertanyaan yang seharusnya muncul sebelum kita ikut bertepuk tangan:

- Berapa jumlah respondennya? Apakah 4 poin itu lebih besar dari _margin of error_-nya?
- Yang berubah apa? _Promoters_-nya bertambah, atau _detractors_-nya berkurang? Atau _detractors_-nya sudah berhenti membeli sehingga tidak ikut disurvei lagi?
- Apakah di kategori kita, _promoters_ memang terbukti membeli lebih banyak?
- Bagaimana dengan penetrasi dan pangsa pasar pada periode yang sama?
- Apakah ada yang berubah di cara survey-nya?

NPS lahir dari niat yang baik: membuat perusahaan lebih mau mendengarkan pelanggannya, dengan cara yang cukup sederhana untuk dijalankan oleh siapa saja. Niat itu tetap layak dihargai. Masalahnya muncul ketika kesederhanaan itu membuat kita lupa bahwa satu angka tidak pernah bisa menceritakan semuanya.

> NPS adalah termometer. Ia berguna untuk tahu apakah ada demam. Tapi tidak ada dokter yang mendiagnosis penyakit, apalagi menilai kinerja rumah sakit, hanya dari angka di termometer.

## Referensi

- Reichheld, F. F. (2003). _The One Number You Need to Grow_. Harvard Business Review, Desember 2003.
- Reichheld, F. F. (2006). _The Ultimate Question: Driving Good Profits and True Growth_. Harvard Business School Press.
- Reichheld, F., & Markey, R. (2011). _The Ultimate Question 2.0_. Harvard Business Review Press.
- Reichheld, F., Darnell, D., & Burns, M. (2021). _Winning on Purpose: The Unbeatable Strategy of Loving Customers_. Harvard Business Review Press.
- Morgan, N. A., & Rego, L. L. (2006). _The Value of Different Customer Satisfaction and Loyalty Metrics in Predicting Business Performance_. Marketing Science, 25(5).
- Keiningham, T. L., Cooil, B., Andreassen, T. W., & Aksoy, L. (2007). _A Longitudinal Examination of Net Promoter and Firm Revenue Growth_. Journal of Marketing, 71(3).
- East, R., Romaniuk, J., & Lomax, W. (2011). _The NPS and the ACSI: A Critique and an Alternative Metric_. International Journal of Market Research, 53(3).
- Keiningham, T. L., Aksoy, L., Buoye, A., & Cooil, B. (2011). _Customer Loyalty Isn't Enough. Grow Your Share of Wallet_. Harvard Business Review, Oktober 2011.
- Sharp, B. (2010). _How Brands Grow: What Marketers Don't Know_. Oxford University Press.

---

`if you find this article helpful, support this blog by clicking the ads.`
