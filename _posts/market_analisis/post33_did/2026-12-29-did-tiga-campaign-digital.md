---
title: "Tiga Campaign, Satu Target ATH: Mana yang Benar-Benar Bekerja? Belajar _Difference-in-Differences_"
date: "2026-12-29T07:00:00-01:00"
categories: Blog
tags:
- Market Research
- "Difference-in-Differences"
- DID
- Causal Inference
- Geo Experiment
- Marketing Campaign
- Perencanaan Bisnis
- R
- Data Science
---

Beberapa hari lalu saya menulis tentang [cara menghitung mundur target _All Time High_ (ATH)](https://ikanx101.com/blog/hitung-mundur-target-ath/). Intinya: target penjualan sebaiknya **dihitung** dari populasi, penetrasi, dan frekuensi, bukan sekadar **ditulis**.

Ternyata tulisan itu punya kelanjutan.

Di rapat perencanaan berikutnya, tabel hitung mundur itu dipresentasikan. Semua orang mengangguk lagi. Lalu ada yang bertanya:

> _"Oke, penetrasi harus naik dari 10% ke 12%. Frekuensi harus naik dari 50 ke 54 kali setahun. **Caranya apa?**"_

Tim _marketing_ langsung siap dengan jawaban. Bukan satu, tapi **tiga** konsep _campaign_ digital. Masing-masing punya presentasi yang meyakinkan, masing-masing punya _case study_ dari negara lain, dan masing-masing yakin _campaign_-nya yang paling ampuh.

Lalu giliran saya yang ditanya:

> _"Mas, kalau nanti dijalankan, kita bisa tahu nggak mana yang benar-benar bekerja?"_

Pertanyaan ini kelihatannya sederhana. Tapi jawabannya akan menentukan isi narasi perencanaan ATH kami. Program mana yang dimasukkan, untuk mendorong komponen yang mana, dan dengan bukti apa.

Di tulisan ini, saya ingin berbagi bagaimana kami menjawabnya memakai satu metode klasik di dunia ekonomi: ***Difference-in-Differences*** **(DID)**. _Cekidot!_

---

## Kenalan lagi dengan "Sejuk"

Seperti dua tulisan sebelumnya, saya pakai lagi perusahaan fiktif **PT Kira-Kira Makmur** dengan merek minuman buah **Sejuk**, plus dua pesaingnya: **Oranyo** dan **Jusbro**.

> **Semua angka di tulisan ini adalah data _dummy_** yang saya buat sendiri pakai R. Nama kabupaten/kota dan nama outlet juga fiktif. Tidak mewakili perusahaan atau merek mana pun (apalagi tempat saya bekerja saat ini ya, _hehe_).

Satu hal lagi yang perlu saya jelaskan di awal.

_Campaign_-nya sendiri baru akan berjalan **Juni–Agustus 2027**. Jadi data di tulisan ini adalah **gladi resik**: saya buat data rekaan seolah-olah _campaign_ sudah berjalan, lalu saya analisis dari awal sampai akhir.

Kenapa repot-repot? Karena saya ingin tahu tiga hal **sebelum uangnya keluar**:

1. Apakah desain studinya cukup kuat untuk membedakan ketiga _campaign_?
2. Analisis apa saja yang nanti perlu dijalankan?
3. Di mana saja jebakannya?

Bonusnya, karena datanya saya buat sendiri, **saya tahu kunci jawabannya**. Jadi di akhir nanti kita bisa mengecek apakah metodenya benar-benar menemukan efek yang sudah saya tanam.

---

## Tiga kandidat

Ini tiga _campaign_ yang diusulkan:

| | Nama campaign | Isinya | Kanal |
|---|---|---|---|
| **A** | Sejuk Segarnya Nyata | Video pendek kreator lokal, ajakan mencoba | TikTok, Instagram Reels |
| **B** | Sejuk Hemat Belanja | Voucher & gratis ongkir untuk kemasan besar | _Marketplace_, Meta Ads |
| **C** | Cerita Buah Sejuk | Konten edukasi kandungan buah | YouTube, Instagram Feed |

Kalau dikaitkan dengan rumus di tulisan ATH:

> **Penjualan = Populasi target × Penetrasi × Frekuensi**

maka secara teori, _campaign_ A ingin menaikkan **penetrasi** (mencari pembeli baru), _campaign_ B ingin menaikkan **volume per pembeli**, dan _campaign_ C ingin membangun **ingatan merek** yang diharapkan berbuah pembelian di kemudian hari.

Itu kata teori. Pertanyaannya: **apa kata data?**

---

## Kenapa tidak dibandingkan sebelum dan sesudah saja?

Cara paling umum mengukur _campaign_ adalah membandingkan penjualan sebelum dan sesudah _campaign_. Naik 15%? Berarti _campaign_-nya berhasil.

Masalahnya, penjualan minuman buah memang **selalu naik** di bulan Juni–Agustus. Musim kemarau, orang lebih sering haus. Jadi kenaikan 15% itu bisa datang dari _campaign_, bisa dari cuaca, bisa juga dari dua-duanya. Kita tidak bisa memisahkannya.

Cara kedua yang juga sering dipakai: bandingkan orang yang **melihat iklan** dengan yang **tidak melihat iklan**. Ini lebih berbahaya lagi, dan nanti saya tunjukkan buktinya dengan angka.

Di sinilah DID masuk.

---

## _Difference-in-Differences_ dalam satu analogi

Bayangkan dua sahabat, Andi dan Budi. Andi memutuskan ikut program diet mulai awal Ramadan. Budi tidak ikut.

Seminggu setelah Lebaran, mereka menimbang badan:

- Berat Andi **naik 1 kg**.
- Berat Budi **naik 3 kg**.

Apakah diet Andi gagal karena beratnya tetap naik? Tentu tidak. **Semua orang** cenderung naik berat badan setelah Lebaran. Opor, rendang, nastar, kastengel, _you name it_. Budi menunjukkan berapa kenaikan yang "normal" terjadi.

Jadi efek dietnya adalah:

> **(kenaikan Andi) − (kenaikan Budi) = 1 kg − 3 kg = −2 kg**

Itulah DID. Kita menghitung selisih **dua kali**:

1. Selisih pertama: **sebelum vs sesudah**, untuk masing-masing orang.
2. Selisih kedua: **Andi vs Budi**, untuk membuang "efek Lebaran" yang dialami semua orang.

Versi bisnisnya kurang lebih seperti ini:

| | Sebelum campaign | Selama campaign | Selisih |
|---|---|---|---|
| Wilayah yang dapat campaign | 100 | 130 | +30 |
| Wilayah tanpa campaign (kontrol) | 90 | 105 | +15 |
| **Efek campaign (DID)** | | | **+30 − 15 = +15** |

Kalau hanya membandingkan sebelum dan sesudah, kita akan mengklaim efeknya +30. Padahal +15 di antaranya akan tetap terjadi tanpa _campaign_ sekalipun.

Metode ini sudah tua sekali. Logikanya sering ditelusuri sampai ke **John Snow** di London tahun 1850-an. Ia membandingkan angka kematian akibat kolera di rumah-rumah yang dilayani dua perusahaan air, sebelum dan sesudah salah satu perusahaan memindahkan titik pengambilan airnya ke bagian sungai yang lebih bersih. Versi modernnya dipopulerkan oleh **David Card dan Alan Krueger** (1994) yang meneliti dampak kenaikan upah minimum di New Jersey dengan Pennsylvania sebagai pembanding. Card kemudian menerima Nobel Ekonomi tahun 2021, salah satunya berkat kontribusi di metode seperti ini.

### Satu syarat yang tidak bisa ditawar

DID hanya bekerja kalau satu asumsi terpenuhi:

> **Seandainya tidak ada campaign, wilayah treatment dan wilayah kontrol akan bergerak sejajar.**

Asumsi ini dikenal sebagai ***parallel trends***. Kembali ke analogi tadi: kalau ternyata Budi memang selalu naik 3 kg setiap Lebaran sementara Andi biasanya hanya naik 1 kg, maka selisih −2 kg itu bukan efek diet. Itu memang kebiasaan mereka.

Asumsi ini tidak bisa dibuktikan 100%. Kita tidak pernah bisa melihat "dunia paralel" saat _campaign_ tidak dijalankan. Tapi kita bisa **memeriksanya sebagian** dengan melihat apakah kedua kelompok memang bergerak sejajar **sebelum** _campaign_ dimulai.

---

## Merancang studinya

Ada beberapa keputusan desain yang menurut saya justru lebih penting daripada model statistiknya.

**Pertama, unitnya adalah wilayah.** Karena _campaign_-nya digital, kami bisa mengatur iklan hanya tayang di kabupaten/kota tertentu (_geo-targeting_). Data yang kami punya adalah **_sell-out_ bulanan per outlet per SKU selama tiga tahun terakhir**, yang bisa dijumlahkan ke level kabupaten/kota.

**Kedua, satu _campaign_ tidak cukup diuji di satu wilayah.** Ini jebakan yang paling sering terjadi. Kalau _campaign_ A hanya dijalankan di satu kota, lalu di kota itu kebetulan ada festival besar atau pesaing sedang promo gila-gilaan, efeknya akan tercampur sepenuhnya dengan efek _campaign_. Jadi setiap _campaign_ kami uji di **5 wilayah**, ditambah 5 wilayah kontrol. Totalnya **20 kabupaten/kota**.

**Ketiga, wilayahnya dipilih yang mirip, lalu diacak.** Caranya:

1. Kelompokkan kabupaten/kota yang mirip (demografi, penetrasi internet, dan yang paling penting, **tren penjualannya**) ke dalam **blok** berisi 4 wilayah.
2. Di dalam setiap blok, **undi** wilayah mana yang dapat A, B, C, atau tidak dapat apa-apa.

Dengan cara ini, desainnya mendekati eksperimen acak. DID jadi lapisan pengaman tambahan, bukan satu-satunya sandaran.

**Keempat, waktunya.** Data kami bulanan, jadi _campaign_ harus mulai tanggal 1 dan berjalan minimal tiga bulan penuh. Kami juga menghindari Ramadan 2027 (sekitar Februari–Maret). Pilihannya jatuh ke **Juni–Agustus 2027**, ditambah **dua bulan pengamatan setelah _campaign_ selesai** (September–Oktober). Dua bulan terakhir ini penting: kami ingin tahu apakah efeknya **bertahan** atau langsung hilang.

---

## Langkah 1: Buang dulu wilayah yang datanya "aneh"

Sebelum memilih wilayah, kami mengecek kualitas data _sell-out_ di 40 kabupaten/kota kandidat. Cara mengeceknya sederhana: bandingkan pergerakan setiap wilayah dengan rata-rata semua wilayah di bulan yang sama. Kalau ada wilayah yang tiba-tiba melompat atau anjlok sendirian, pasti ada sesuatu.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g1-cek-kualitas-data.png)

Dua wilayah langsung kelihatan janggal:

- **Kota Mekarjaya** anjlok dua bulan di pertengahan 2025. Ternyata ada pergantian distributor, sehingga toko-toko tradisional kosong stok.
- **Kota Sungai Lestari** melompat hampir tiga kali lipat di Januari 2026. Penjualannya tidak tiba-tiba meledak. Yang terjadi, banyak outlet modern baru **masuk ke sistem pencatatan**.

Kalau dua wilayah ini sampai terpilih, lompatan datanya bisa disangka efek _campaign_. Jadi keduanya kami keluarkan dari daftar kandidat.

Langkah ini memang membosankan. Tapi menurut saya, inilah langkah yang paling sering dilewatkan.

---

## Langkah 2: Pasangkan dan undi

Dari 38 wilayah yang tersisa, kami memilih 20 wilayah yang paling mirip, lalu mengelompokkannya menjadi 5 blok. Hasil undiannya:

| Blok | Campaign A | Campaign B | Campaign C | Kontrol |
|---|---|---|---|---|
| Blok 1 | Kab. Mulyorejo | Kab. Wonoasih | Kab. Muara Tenang | Kab. Giri Mulya |
| Blok 2 | Kab. Kertajaya | Kab. Tirtamulya | Kab. Karangsari | Kab. Lembah Hijau |
| Blok 3 | Kota Cikembang | Kota Lubuk Damai | Kota Majasari | Kota Wanareja |
| Blok 4 | Kab. Banyuasri | Kab. Purwadana | Kab. Sidomakmur | Kab. Padang Teduh |
| Blok 5 | Kota Seruni | Kota Rimbajaya | Kota Sindangkasih | Kota Kedungasri |

Profil rata-rata keempat kelompok:

| Kelompok | % urban | Penetrasi internet | % SES AB | % pengguna medsos | Pertumbuhan sell-out/tahun |
|---|---|---|---|---|---|
| Campaign A | 60,9 | 67,6 | 22,3 | 59,5 | +12,1% |
| Campaign B | 61,8 | 68,5 | 21,7 | 64,4 | +11,3% |
| Campaign C | 58,9 | 67,4 | 24,0 | 61,5 | +10,0% |
| Kontrol | 60,6 | 69,3 | 20,7 | 63,2 | +13,5% |

Tidak identik, tapi cukup mirip. Dan perlu diingat, DID **tidak menuntut** wilayahnya identik. Yang dituntut adalah **trennya sejajar**.

---

## Langkah 3: Apakah trennya memang sejajar?

Ini grafik penjualan keempat kelompok sejak Januari 2024:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g2-tren-paralel.png)

Selama tiga tahun sebelum _campaign_, keempat garis bergerak **naik-turun bersama-sama**. Lonjakan di sekitar Februari–April adalah Ramadan dan Lebaran (tanggalnya maju sekitar 11 hari setiap tahun). Kenaikan di pertengahan tahun adalah musim kemarau. Semua wilayah mengalaminya, dan karena itulah semuanya "terhapus" oleh DID.

Lalu begitu masuk area oranye (Juni–Agustus 2027), garis _campaign_ A dan B mulai **memisahkan diri** dari garis kontrol.

Supaya lebih jelas, kami pakai teknik yang namanya ***event study***. Idenya: hitung selisih setiap kelompok _campaign_ dengan kelompok kontrol, **bulan demi bulan**.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g3-event-study.png)

Cara bacanya:

- **Titik di sebelah kiri area oranye** adalah selisih _sebelum_ campaign. Kalau asumsi _parallel trends_ benar, titik-titik ini seharusnya berkeliaran di sekitar nol. Dan memang begitu: dari 16 bulan yang diuji untuk setiap _campaign_, **tidak ada satu pun yang berbeda signifikan dari nol**.
- **Titik di dalam area oranye** adalah efek selama _campaign_.
- **Dua titik paling kanan** adalah efek setelah _campaign_ selesai.

Kalau titik-titik di sebelah kiri ternyata menanjak atau menurun, itu tanda bahaya. Artinya wilayah _campaign_ dan kontrol memang sudah berbeda arah sejak awal, dan hasil DID tidak bisa dipercaya.

---

## Langkah 4: Hasilnya

Setelah semua pemeriksaan lolos, baru kita hitung efeknya:

| Campaign | Selama (Jun–Agu) | Rentang 95% | Pasca (Sep–Okt) | Rentang 95% |
|---|---|---|---|---|
| **A** (video kreator) | **+10,6%** | +1,7% s.d. +20,4% | **+6,3%** | +0,5% s.d. +12,5% |
| **B** (voucher e-commerce) | **+8,8%** | +1,1% s.d. +17,0% | −2,1% | −10,7% s.d. +7,4% |
| **C** (konten edukasi) | +3,1% | −4,6% s.d. +11,4% | +2,5% | −4,8% s.d. +10,5% |

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g4-efek-sellout.png)

Ada tiga cerita di sini.

**Campaign A** menaikkan penjualan sekitar 10%, dan **efeknya masih tersisa** setelah _campaign_ selesai.

**Campaign B** juga menaikkan penjualan hampir 9% selama _campaign_. Tapi begitu _campaign_ berhenti, efeknya **langsung hilang**, bahkan sedikit minus. Ini pola klasik promo harga: konsumen tidak membeli lebih banyak, mereka hanya **membeli lebih awal**. Stok di rumah penuh, lalu bulan berikutnya mereka tidak perlu belanja.

**Campaign C** efeknya kecil dan rentangnya melewati nol. Kita **tidak bisa** menyimpulkan bahwa C menaikkan penjualan.

> Perhatikan kata-katanya: _tidak bisa menyimpulkan_ C menaikkan penjualan. Ini berbeda dengan _menyimpulkan C tidak menaikkan penjualan_. Bisa jadi efeknya memang ada, tapi terlalu kecil untuk terdeteksi oleh 5 wilayah dan data bulanan.

### Apakah A lebih baik dari B?

Ini pertanyaan yang pasti muncul di rapat. Jawabannya agak mengecewakan: **selama _campaign_ berjalan, selisih A dan B tidak signifikan** (p = 0,69). Dengan 5 wilayah per kelompok, beda 1–2% seperti ini tidak bisa dibedakan dari kebetulan.

Perbedaan keduanya baru kelihatan **setelah** _campaign_ selesai. A bertahan, B tidak. Inilah alasan kenapa dua bulan pengamatan tambahan itu penting sekali. Tanpa dua bulan itu, kita akan menyimpulkan A dan B sama bagusnya.

### Uji tambahan: bagaimana kalau undiannya diulang?

Dengan hanya 20 wilayah, saya tidak mau terlalu mengandalkan rumus _p-value_ biasa. Jadi saya tambahkan satu uji yang sangat intuitif, namanya **uji permutasi**:

> Undi ulang label A, B, C, dan kontrol di dalam setiap blok, **2.000 kali**. Hitung "efek" untuk setiap undian palsu itu. Lalu lihat: seberapa sering undian palsu menghasilkan efek sebesar efek yang asli?

Untuk _campaign_ A, hanya **3,5%** undian palsu yang menghasilkan efek sebesar itu. Artinya, efek A sangat kecil kemungkinannya muncul hanya karena kebetulan. Untuk B angkanya 9,3%, dan untuk C 56,6%.

---

## Langkah 5: Dari mana tambahan penjualannya?

Karena data _sell-out_ kami sampai level outlet dan SKU, kami bisa membedah efek tadi per kanal dan per ukuran kemasan:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g5-efek-per-segmen.png)

Polanya sangat berbeda:

- **Campaign A** paling terasa di **kemasan kecil di toko offline** (+18,8%). Ini masuk akal untuk _campaign_ yang mengajak orang mencoba: orang mencoba pakai _sachet_ di warung, bukan langsung beli satu dus.
- **Campaign B** terkonsentrasi di **kemasan besar di kanal online** (+44,6%). Di kanal lain, efeknya hampir nol.

Ini menjelaskan kenapa efek B hilang setelah _campaign_. Orang membeli renceng dan _box_ dalam jumlah besar saat ada voucher, lalu stoknya cukup untuk beberapa minggu ke depan.

---

## Langkah 6: Apa kata konsumen?

Data _sell-out_ hanya menjawab **berapa banyak** yang terjual. Ia tidak bisa menjawab **siapa** yang membeli dan **bagaimana** cara mereka membeli. Untuk itu kami melakukan survei konsumen dua gelombang di 20 wilayah tadi:

- **Gelombang 1 (baseline):** Mei 2027, sebelum _campaign_.
- **Gelombang 2 (endline):** akhir Agustus 2027, tepat saat _campaign_ selesai.
- **120 responden per wilayah per gelombang**, total 4.800 responden. Respondennya orang yang berbeda di setiap gelombang.
- Metode wawancaranya **sama persis** di semua wilayah dan kedua gelombang: tatap muka. (Kalau penasaran kenapa ini penting, silakan baca [tulisan saya tentang survei telepon vs tatap muka](https://ikanx101.com/blog/telepon-vs-tatap-muka/).)

### Siapa respondennya?

Ini pertanyaan yang sempat jadi perdebatan di tim: **apakah respondennya harus orang yang melihat iklan?**

Jawabannya: **tidak boleh.**

Respondennya adalah **pengguna kategori minuman buah** usia 18–45 tahun yang aktif di media sosial, entah mereka melihat iklan atau tidak. Alasannya ada tiga:

1. Di wilayah kontrol, tidak ada orang yang melihat iklan. Kalau responden di wilayah _campaign_ disaring "yang melihat iklan", pembandingnya tidak ada.
2. Saat survei baseline, kita belum tahu siapa yang nanti akan melihat iklan.
3. Dan ini yang paling penting: **orang yang melihat iklan bukan orang sembarangan**. Algoritma platform digital sengaja menayangkan iklan ke orang yang paling mungkin membeli.

Pertanyaan "pernah melihat iklan ini?" tetap kami ajukan, tapi sebagai **pertanyaan**, bukan sebagai **saringan**.

### Apakah iklannya benar-benar sampai?

Sebelum mengukur efek, kami cek dulu apakah iklannya benar-benar dilihat orang, dan hanya di wilayah yang tepat. Kami juga menyelipkan satu **iklan palsu** yang tidak pernah tayang di mana pun.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g6-cek-paparan.png)

Hasilnya cukup menenangkan. Iklan A diingat 29% responden di wilayah A, iklan B 24% di wilayah B, dan iklan C 23% di wilayah C. Di wilayah kontrol, ketiga iklan hanya diingat sekitar 4–5%.

Tapi lihat batang "iklan palsu": **4–7% responden mengaku pernah melihat iklan yang tidak pernah ada.** Inilah tingkat "ingatan keliru" yang selalu ada di setiap survei. Tanpa pembanding ini, kita bisa salah mengira angka 5% di wilayah kontrol sebagai tanda iklan kami "bocor".

### Perubahan perilaku

DID yang sama kami jalankan untuk delapan indikator perilaku:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g7-efek-survei.png)

| Indikator | Campaign A | Campaign B | Campaign C |
|---|---|---|---|
| _Top of mind_ Sejuk | **+11,4 poin** | +0,9 poin | **+11,1 poin** |
| Pembeli baru Sejuk | **+3,0 poin** | 0,0 poin | **+2,6 poin** |
| Sejuk merek paling sering dibeli | **+6,5 poin** | **+7,4 poin** | **+7,4 poin** |
| Frekuensi beli Sejuk/bulan | **+0,28 kali** | **+0,17 kali** | **+0,25 kali** |
| Beli Sejuk via _online_ | **+3,7 poin** | **+4,7 poin** | +1,8 poin |
| Beli Sejuk 3 bulan terakhir | +6,7 poin | +3,4 poin | +6,9 poin |

_Angka tebal = signifikan secara statistik (p < 0,05)._

Di sini cerita **Campaign C** mulai berubah. Di data _sell-out_ ia kelihatan "gagal". Tapi di survei, C menaikkan _top of mind_ Sejuk sebesar **11 poin**, setara dengan A, dan juga mulai menarik pembeli baru. Sementara **Campaign B** sama sekali tidak menaikkan _top of mind_ dan tidak menarik pembeli baru. Ia hanya menggeser pembeli yang sudah ada ke kanal _online_.

Satu catatan jujur: indikator **"beli Sejuk 3 bulan terakhir"** tidak signifikan untuk ketiga _campaign_, padahal angkanya lumayan besar (+3 sampai +7 poin). Penyebabnya **120 responden per wilayah terlalu sedikit**. Ini salah satu temuan terpenting dari gladi resik ini, dan saya bahas lagi di bawah.

---

## Jebakan: membandingkan "yang lihat iklan" vs "yang tidak"

Sekarang saya tunjukkan kenapa cara kedua yang saya sebut di awal itu berbahaya.

Di wilayah _campaign_ A, pada gelombang 2:

- Responden yang **ingat iklan A**: 64% membeli Sejuk dalam 3 bulan terakhir.
- Responden yang **tidak ingat**: 32% membeli Sejuk.

Selisihnya **+32 poin**! Kalau angka ini masuk ke _slide_, _campaign_ A akan kelihatan luar biasa.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g8-naif-vs-did.png)

Masalahnya, orang yang melihat iklan Sejuk memang **sudah lebih dekat** dengan Sejuk sejak awal. Mereka pernah mencari produk sejenis, pernah mengikuti akun Sejuk, atau memang pembeli rutin. Algoritma iklan sengaja menyasar mereka. Jadi tanpa iklan pun, mereka sudah lebih banyak yang membeli.

Ada dua cara yang lebih benar untuk membaca efek ini:

- **DID (ITT, _Intention-to-Treat_):** efek menjalankan _campaign_ di sebuah wilayah, dihitung atas semua orang, baik yang melihat iklan maupun yang tidak. Hasilnya **+6,5 poin**. Inilah angka yang paling relevan untuk keputusan bisnis, karena di dunia nyata pun tidak semua orang akan melihat iklan kita.
- **TOT (_Treatment on the Treated_):** efek bagi orang yang benar-benar terpapar. Cara menghitungnya: bagi angka ITT dengan kenaikan persentase orang yang ingat iklan. Hasilnya sekitar **+25 poin**.

Karena datanya rekaan, saya tahu angka sebenarnya: ITT **+6,7 poin** dan TOT **+23,0 poin**. Kedua cara yang benar mendarat dekat dengan angka sebenarnya. Perbandingan naif (+32 poin) **membesar-besarkan** efeknya. Untuk _campaign_ B lebih parah lagi: perbandingan naif memberi +22 poin, padahal efek sebenarnya bagi yang terpapar hanya sekitar +10 poin.

---

## Langkah 7: Per rupiah, mana yang paling efisien?

Efek yang besar belum tentu efisien kalau anggarannya juga besar. Jadi kami hitung **tambahan nilai _sell-out_ per Rp 1 anggaran**, selama dan setelah _campaign_:

| Campaign | Anggaran (5 wilayah) | Tambahan sell-out (Jun–Okt) | Per Rp 1 anggaran |
|---|---|---|---|
| A | Rp 50,0 jt | Rp 101 jt | **Rp 2,03** |
| B | Rp 37,5 jt | Rp 54 jt | Rp 1,43 |
| C | Rp 25,0 jt | Rp 40 jt | Rp 1,61 |

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post33_did/did-g9-efisiensi.png)

Hanya **Campaign A** yang rentang keyakinannya seluruhnya berada di atas nol. Rentang B dan C masih lebar sekali, dari rugi sampai untung besar.

Dan perlu diingat: ini **nilai penjualan**, bukan keuntungan. Kalau marginnya 30%, maka Rp 2,03 penjualan berarti sekitar Rp 0,61 keuntungan kotor per Rp 1 anggaran. Belum balik modal dalam lima bulan. Untuk _campaign_ yang tujuannya menarik pembeli baru, ini wajar, asalkan pembeli baru itu **bertahan** dan terus membeli di bulan-bulan berikutnya.

---

## Karena datanya rekaan, mari cek kunci jawabannya

Inilah keuntungan gladi resik dengan data rekaan: saya bisa mengecek apakah metodenya bekerja.

| Campaign | Indikator | Efek sebenarnya | Estimasi DID | Tertangkap rentang 95%? |
|---|---|---|---|---|
| A | Sell-out selama campaign | +8,0% | +10,6% | ya |
| A | Sell-out pasca campaign | +3,8% | +6,3% | ya |
| B | Sell-out selama campaign | +12,6% | +8,8% | ya |
| B | Sell-out pasca campaign | −0,9% | −2,1% | ya |
| C | Sell-out selama campaign | +2,0% | +3,1% | ya |
| C | Sell-out pasca campaign | +3,0% | +2,5% | ya |
| C | Kenal Sejuk (dibantu) | +5,3 poin | +1,6 poin | ya, tapi rentangnya sangat lebar |

Semua efek sebenarnya masuk ke dalam rentang keyakinan 95%. Polanya juga tertangkap dengan benar: A bertahan, B hanya memajukan pembelian, C kecil dan lambat.

Tapi baris terakhir adalah pengingat. Efek _awareness_ C yang sebenarnya +5,3 poin hanya terbaca +1,6 poin. Masih "tertangkap", tapi hanya karena rentangnya lebar sekali (−7 sampai +10 poin). Survei dengan 120 responden per wilayah **tidak cukup tajam** untuk efek sebesar ini.

---

## Kembali ke narasi ATH

Sekarang kita bisa kembali ke pertanyaan awal di rapat perencanaan. Di tulisan ATH, skenario C membutuhkan **penetrasi naik dari 10% ke 12%** dan **frekuensi naik dari 50 ke 54 kali setahun** sampai 2035.

Hasil gladi resik ini bisa kami terjemahkan seperti ini:

| Campaign | Komponen yang didorong | Bukti | Peran di narasi ATH |
|---|---|---|---|
| **A** | **Penetrasi** | Pembeli baru +3 poin, _top of mind_ +11 poin, efek _sell-out_ bertahan setelah campaign selesai | Mesin utama penetrasi, kandidat untuk diperluas secara nasional |
| **B** | Bukan frekuensi, tapi **memajukan pembelian** | _Sell-out_ naik hanya selama campaign, terkonsentrasi di kemasan besar online, tidak ada pembeli baru | Alat taktis (misalnya untuk menutup target kuartal), **bukan** mesin pertumbuhan |
| **C** | **Ingatan merek**, lalu penetrasi jangka panjang | _Top of mind_ +11 poin, pembeli baru +2,6 poin, efek _sell-out_ belum terdeteksi | Investasi jangka panjang, perlu diukur lebih lama dan dengan desain yang lebih kuat |

Temuan tentang B ini menurut saya yang paling berharga. Kalau hanya melihat angka _sell-out_ selama _campaign_, B kelihatan hampir sama bagusnya dengan A. Bahkan B bisa membuat angka penjualan 2027 terlihat cantik di laporan.

Tapi kalau dikembalikan ke rumus ATH, B **tidak menambah pengguna** dan **tidak membentuk kebiasaan**. Ia hanya memindahkan pembelian bulan depan ke bulan ini. Kalau B dijadikan andalan untuk mengejar ATH, kita akan terus "membeli" penjualan dengan voucher, tanpa pernah benar-benar menaikkan penetrasi atau frekuensi.

---

## Pelajaran dari gladi resik

Karena _campaign_-nya belum berjalan, kami masih punya waktu memperbaiki desain sebelum Juni 2027. Dari gladi resik ini, ada tiga hal yang akan kami ubah:

1. **Tambah responden survei.** 120 orang per wilayah terlalu sedikit untuk mendeteksi efek pembelian 3–7 poin. Tapi menambah responden saja tidak cukup. Karena yang diacak adalah wilayah, **menambah jumlah wilayah** jauh lebih efektif daripada menambah responden di wilayah yang sama.
2. **Perpanjang pengamatan untuk C.** Kalau efek C memang lambat, dua bulan setelah _campaign_ tidak cukup untuk melihatnya di data _sell-out_.
3. **Siapkan kriteria keputusan sebelum melihat data.** Misalnya: _"Campaign diperluas secara nasional kalau efek pasca-campaign-nya positif dan signifikan."_ Kalau kriterianya disepakati setelah hasilnya keluar, godaan untuk memilih indikator yang paling bagus akan besar sekali.

---

## Tapi ada catatannya

Supaya adil, ada beberapa hal yang perlu disampaikan secara terbuka:

- **Efek di 20 wilayah belum tentu sama dengan efek nasional.** Wilayah yang kami pilih adalah wilayah dengan data bersih dan profil tertentu. Saat diperluas ke seluruh Indonesia, efeknya bisa lebih kecil (misalnya di wilayah dengan penetrasi internet rendah) atau lebih besar.
- **_Geo-targeting_ iklan digital tidak sempurna.** Orang bepergian, dan lokasi pengguna dideteksi dari IP atau GPS yang tidak selalu akurat. Karena itu kami sengaja memilih wilayah yang tidak bertetangga.
- **_Parallel trends_ hanya bisa diperiksa, tidak bisa dibuktikan.** _Event study_ yang bersih memberi kami keyakinan, tapi bukan jaminan. Kalau tiba-tiba ada pesaing yang promo besar-besaran hanya di wilayah kontrol saat _campaign_ berjalan, hasilnya bisa bias.
- **Efisiensi dihitung dari nilai penjualan, bukan keuntungan**, dan hanya sampai dua bulan setelah _campaign_. Nilai jangka panjang dari pembeli baru belum ikut dihitung.
- **Semua angka di sini adalah data rekaan.** Angka sebenarnya baru akan ada di akhir 2027. Yang ingin saya tunjukkan adalah **cara berpikir dan alur analisisnya**, bukan angka efeknya.

Bagi yang ingin mencoba sendiri, data rekaan dan skrip R-nya bisa diunduh di [folder GitHub tulisan ini](https://github.com/ikanx101/ikanx101.github.io/tree/master/_posts/market_analisis/post33_did).

---

## Epilog

Ada tiga hal yang saya pelajari dari latihan ini:

**Pertama**, pertanyaan _"campaign mana yang paling bagus?"_ tidak punya satu jawaban. Jawabannya tergantung pada **komponen mana** yang ingin didorong. A unggul untuk penetrasi, C unggul untuk ingatan merek, dan B unggul untuk membuat angka bulan ini terlihat bagus. Di sinilah rumus populasi × penetrasi × frekuensi dari tulisan ATH jadi berguna sekali: ia memaksa kita bertanya _"naik karena apa?"_, bukan cuma _"naik berapa?"_.

**Kedua**, desain lebih penting daripada model. Regresi DID-nya sendiri hanya beberapa baris kode. Yang membuat hasilnya bisa dipercaya adalah keputusan-keputusan sebelumnya: membuang wilayah yang datanya aneh, memilih wilayah yang trennya sejajar, mengundi di dalam blok, menghindari Ramadan, dan menyediakan dua bulan pengamatan setelah _campaign_ selesai.

**Ketiga**, gladi resik itu murah, sedangkan eksperimen yang gagal itu mahal. Dengan data rekaan, kami menemukan bahwa survei kami terlalu kecil dan pengamatan untuk C terlalu pendek, **sebelum** satu rupiah pun keluar untuk iklan. Lebih baik tahu sekarang daripada tahu di bulan Oktober 2027 saat semua uangnya sudah habis.

Jadi, kalau di rapat berikutnya ada yang mempresentasikan _campaign_ dengan klaim _"penjualan naik 30%"_, coba ajukan satu pertanyaan sederhana:

> _"Dibandingkan dengan apa?"_

---

`if you find this article helpful, support this blog by clicking the ads.`
