---
date: 2027-01-01T08:00:00-01:00
title: "Benarkah Royalti Progresif Membuat Franchise Minimarket Merugi? Saya Hitung Ulang Angkanya"
categories:
  - Blog
tags:
  - Market Research
  - Franchise
  - Royalti
  - Simulasi
  - Monte Carlo
  - R
  - Data Science
---

Beberapa pekan lalu, di salah satu grup alumni SMA yang saya ikuti terjadi pembahasan seputar bisnis waralaba (franchise) minimarket.

Awalnya soal bisnis biasa. Lalu ada yang menyebut Alfamart dan Indomaret, dua minimarket yang gerainya ada di banyak tempat, dan satu nama waralaba ayam goreng, Almaz Fried Chicken.

Kesimpulan grup itu kurang lebih begini:

> _"Franchise kayak Alfamart, Indomaret, atau Almaz Fried Chicken itu nggak menguntungkan investor. Ada skema yang mengharuskan investor membayar royalti dengan sistem progresif. Makin besar omset, makin besar royaltinya. Padahal dihitung dari omset, bukan laba. Jadi ya semakin kecil labanya."_

Saya baca pesan itu sambil mengangguk kecil. Karena *kedengarannya* sangat masuk akal. Royalti dari omset itu benar adanya. Progresif itu juga benar adanya.

Tapi tiga hal tercampur jadi satu di kalimat itu, dan belum tentu ketiganya benar.

Begini ceritanya.

***

## Tiga pertanyaan yang perlu dipisah

Sebelum menghitung apa pun, saya pecah dulu klaimnya menjadi tiga pertanyaan:

1. **Apakah royaltinya benar progresif**, yaitu makin besar omset, makin besar tarifnya?
2. **Apakah dihitung dari omset atau dari laba?**
3. **Benarkah royalti itu cukup besar untuk membuat pemilik gerai merugi?**

Pertanyaan pertama dan kedua bisa dijawab dengan membuka dokumen resmi. Pertanyaan ketiga butuh angka, dan itu butuh simulasi.

> _Karena penasaran, saya buka dokumen itu satu per satu. Hasilnya ternyata lebih menarik daripada kesimpulan grup._

***

## Pertama, jangan campur *franchise fee* dengan royalti

Dua istilah ini sering dianggap sama, padahal sama sekali berbeda pembayarannya.

| Istilah | Kapan dibayar | Besarnya |
|---|---|---|
| **Franchise fee** (biaya awal) | sekali, saat perjanjian | nominal tetap: Alfamart **Rp45 juta per 5 tahun**; Indomaret **Rp36 juta per 5 tahun** |
| **Royalti** | rutin **tiap bulan** selama kontrak | persentase omzet / nominal tetap / minimum / kombinasi |

Yang dibicarakan grup itu adalah yang **kedua**, yaitu royalti. Iya, memang dihitung dari **penjualan bersih** dan memang **bertingkat**.

***

## Skema royalti yang lazim di Indonesia

Dari beberapa sumber hukum bisnis, ada lima bentuk royalti yang umum:

1. **Persentase dari omzet (gross sales)**: praktik bisnis umumnya **3% sampai 10%** dari penjualan kotor. _"Angka ini lahir dari praktik bisnis, bukan batas hukum."_
2. **Persentase dari laba**: lebih ringan, tapi "franchisor jarang memilihnya karena laba sulit diaudit"
3. **Nominal tetap (flat fee)** per bulan
4. **Royalti minimum**: batas bawah; gerai sepi tetap menyetor
5. **Kombinasi**: persentase ditambah nominal minimum

Di luar negeri, pola umumnya **5% sampai 10% dari *gross revenue*** dan tetap terutang walaupun bulan itu rugi. Ada juga **marketing fee** terpisah (2% sampai 5%).

Satu hal yang mesti dicatat: **tidak ada angka baku dalam peraturan**. PP 35 Tahun 2024 (mencabut PP 42/2007) hanya menyebut bahwa pemberi waralaba berhak menerima imbalan; besarnya diserahkan ke kesepakatan. Dan royalti itu kena **PPh Pasal 23 sebesar 15% dari jumlah bruto** (franchisee yang memotong). Contoh: royalti bruto Rp5 juta → PPh Rp750 ribu, ditransfer Rp4,25 juta.

***

## Alfamart: tabel royalti ini resmi

Ini yang saya temukan di situs resmi Alfamart (`waralaba.alfamart.co.id`):

| Penjualan bersih bulanan | Tarif royalti |
|---|---:|
| Rp0 sampai Rp150.000.000 | **0%** |
| Rp150.000.001 sampai Rp175.000.000 | **1%** |
| Rp175.000.001 sampai Rp200.000.000 | **2%** |
| Rp200.000.001 sampai Rp250.000.000 | **3%** |
| di atas Rp250.000.000 | **4%** |

Kalimat di situs resminya: *"Royalti dibayarkan kepada Franchisor, dihitung **secara progresif** dari **penjualan bersih** dan **belum termasuk pajak**."*

Nah, kata **"progresif"** inilah kunci yang sering terlewat.

### Progresif itu artinya per lapisan, bukan tarif tertinggi dikali seluruh omset

Ini yang membuat saya berhenti sebentar. Mari kita hitung dengan omzet bersih **Rp300 juta**:

| Lapisan omset | Tarif | Royalti |
|---|---:|---:|
| Rp150 juta pertama | 0% | Rp0 |
| Rp25 juta berikutnya | 1% | Rp250.000 |
| Rp25 juta berikutnya | 2% | Rp500.000 |
| Rp50 juta berikutnya | 3% | Rp1.500.000 |
| Sisa Rp50 juta | 4% | Rp2.000.000 |
| **Total** | | **Rp4.250.000** |

**Rp4,25 juta.** Bukan 4% × Rp300 juta (yang berarti Rp12 juta). Dan Rp4,25 juta itu = **1,42%** dari omzet, bukan 4%.

> _Ini pola yang sama dengan cara menghitung PPh 21 berlapis: tiap lapisan tarif punya aturannya sendiri._

***

## Indomaret: bertingkat juga, dengan catatan

| Penjualan bulanan | Tarif |
|---|---:|
| sampai Rp175 juta | **0%** |
| Rp175 sampai Rp200 juta | 2% |
| Rp200 sampai Rp225 juta | 3% |
| di atas Rp225 juta | 4% |

Dengan contoh omzet Rp300 juta: Rp175 juta pertama gratis · Rp25 juta × 2% = Rp500 ribu · Rp25 juta × 3% = Rp750 ribu · Rp75 juta × 4% = Rp3 juta → **Rp4,25 juta**. Sama persis dengan Alfamart.

> ⚠️ _Catatan: tabel Indomaret ini saya temukan dari sumber sekunder (Katadata, situs kalkulator waralaba), bukan dari halaman resmi Indomaret; halaman resminya belum saya temukan memuat tabel ini. Beberapa sumber juga menulis batas band yang sedikit berbeda (200/225, bukan 175/200). Jadi angka Indomaret di tulisan ini saya tandai **belum terverifikasi**._

***

## Almaz Fried Chicken: bukan persentase, tapi bagi hasil

Supaya adil, saya cek juga yang disebut di grup: Almaz Fried Chicken.

Ternyata skemanya **berbeda jenis**: bukan royalti persentase omzet, melainkan **bagi hasil**.

| Periode | Porsi mitra : pengelola |
|---|---:|
| Tahun pertama | **70% : 30%** |
| Setelah masa investasi tertentu | **50% : 50%** |

Paket kemitraannya sendiri kisaran ratusan juta (sekitar Rp399 juta menurut salah satu katalog waralaba; angka ini dari sumber sekunder) dan mencakup lisensi 5 tahun, interior, bahan baku awal, seragam, dan POS.

Jadi kalau ada yang bertanya *"benarkah Almaz memakai royalti progresif?"*, dari yang saya temukan: **bukan**. Skemanya bagi hasil.

***

## Pembanding: franchise makanan secara umum

Supaya ada gambaran, ini tabel komparasi waralaba kuliner 2026:

| Kategori | Modal awal | Royalty fee |
|---|---:|---:|
| Booth minuman (es teh / kopi sachet) | Rp15 sampai 45 juta | 0% (sistem putus bahan baku) |
| Fried chicken lokal & bebek goreng | Rp75 sampai 180 juta | **0% sampai 3% omzet** |
| Coffee shop spesialti | Rp250 sampai 650 juta | **4% sampai 5% omzet** |
| Restoran cepat saji / AYCE korporat | Rp1,5 sampai 6 miliar | **5% sampai 7% omzet ditambah 2% marketing** |

***

## Tarif efektif: di sini saya berhenti sebentar

Setelah tabel itu dibaca **sebagai bertingkat**, tarif efektifnya seperti ini:

| Omzet bersih/bulan | Royalti Alfamart | Tarif efektif |
|---:|---:|---:|
| Rp150 juta | Rp0 | 0,00% |
| Rp175 juta | Rp250.000 | 0,14% |
| Rp200 juta | Rp750.000 | 0,38% |
| Rp250 juta | Rp2.250.000 | 0,90% |
| Rp300 juta | Rp4.250.000 | **1,42%** |
| Rp500 juta | Rp12.250.000 | 2,45% |
| Rp1 miliar | Rp32.250.000 | 3,23% |

Karena strukturnya marginal, **tarif efektif tidak pernah menyentuh 4%**, ia cuma mendekati 4% dari bawah.

Jadi pertanyaan nomor 3 tadi, *"cukup besar untuk membuat rugi?"*, sekarang bisa diuji dengan angka, bukan perasaan. Dan supaya tidak menebak, saya buat simulasinya.

***

## Simulasi 1: kalau saya jadi pemilik minimarket

Sekarang bagian menghitungnya.

**Pertanyaan yang mau dijawab:** dari semua uang yang masuk ke kasir gerai, berapa yang akhirnya tinggal di kantong pemiliknya?

Sebelum memakai omzet besar, saya ambil dulu satu gerai contoh. Sebut saja **Gerai A**. Ia Alfamart 18 rak, omzet bersihnya Rp300 juta sebulan, margin kotornya 15%, dan biaya tetapnya Rp25 juta sebulan: sewa, listrik, gaji, dan sebagainya.

Sekarang ikut uangnya dari atas ke bawah. Satu baris, satu angka.

| # | Yang terjadi | Angka |
|---|---|---:|
| 1 | Uang masuk ke kasir (omzet) | Rp300.000.000 |
| 2 | Dipotong harga pokok barang (85%) → sisa **margin kotor** 15% | Rp45.000.000 |
| 3 | Bayar biaya tetap: sewa, listrik, gaji | dikurangi Rp25.000.000 |
| 4 | Bayar royalti, dihitung dari **baris 1**, bukan baris 3 | dikurangi Rp4.250.000 |
| | **Sisa untuk pemilik gerai** | **Rp15.750.000** |

Itu laba bersih Gerai A dalam sebulan: **Rp15,75 juta**.

Dua hal dari tabel ini perlu dibaca dengan tenang.

**Pertama, royalti dihitung dari baris 1.** Bukan dari sisa setelah biaya. Jadi berapa pun biaya tetap gerai, royalti untuk omzet yang sama akan selalu angka yang sama. Di sini: Rp300 juta → Rp4,25 juta.

**Kedua, besarannya tidak sebesar yang dibayangkan.** Rp4,25 juta itu sama dengan **9,4%** dari laba kotor (Rp45 juta). Kalau tabelnya salah dibaca (4% dikali Rp300 juta), hasilnya Rp12 juta, atau **26,7%** dari laba kotor. Hampir tiga kali lipat lebih besar daripada angka yang sebenarnya. Dari satu kekeliruan membaca tabel, kesimpulannya bisa lepas jauh.

### Pada omzet berapa gerainya berhenti untung?

Pertanyaan berikutnya: kalau omzetnya turun, gerai ini mulai rugi di angka berapa?

Cara menjawabnya sederhana. Hitung laba untuk omzet dari nol ke atas, lalu cari angka pertama di mana labanya menyentuh nol. Di bawah angka itu gerai rugi; di atasnya untung.

| Biaya tetap/bulan | Omzet saat laba = 0 (Alfamart) |
|---:|---:|
| Rp17 juta | **± Rp113 juta** |
| Rp25 juta | **± Rp168 juta** |
| Rp40 juta | **± Rp293 juta** |

Lihat apa yang menggeser angka itu.

Biaya tetapnya Rp17 juta → titik nolnya di omzet Rp113 juta. Biaya tetapnya naik jadi Rp40 juta → titik nolnya pindah ke omzet Rp293 juta. Biaya tetapnya naik sekitar dua kali, titik nolnya pindah hampir tiga kali lebih jauh.

Sekarang coba ganti mereknya. Pada biaya tetap yang sama (Rp25 juta): Alfamart butuh omzet Rp168 juta, Indomaret butuh Rp167 juta. Selisih satu juta, praktis sama saja.

Jadi yang menentukan gerai ini untung atau rugi **bukan mereknya, melainkan biaya tetapnya.** Royalti cuma memindahkan titik nol beberapa juta saja.

### Syarat kedua: modalnya harus kembali dalam lima tahun

Hitung sampai titik nol saja tidak cukup. Nol artinya cuma tidak rugi; modalnya belum tentu kembali.

Kontrak waralabanya lima tahun, atau 60 bulan. Maka syaratnya mudah: **laba bulanan × 60 harus lebih besar daripada modal.**

* Modal Rp350 juta → laba bulanan harus **≥ Rp5,8 juta**
* Modal Rp563 juta (Indomaret) → laba bulanan harus **≥ Rp9,4 juta**

Dengan syarat baru ini saya cari lagi omzetnya: pada omzet berapa syarat itu terpenuhi?

| Investasi | Biaya 17 jt | Biaya 25 jt | Biaya 40 jt |
|---|---:|---:|---:|
| Alfamart 9 rak, Rp300 juta | Rp147 juta | Rp206 juta | Rp339 juta |
| Alfamart 18 rak, Rp350 juta | Rp152 juta | Rp213 juta | Rp346 juta |
| Alfamart 45 rak, Rp500 juta | Rp170 juta | Rp234 juta | Rp369 juta |
| Indomaret, Rp563 juta | Rp176 juta | Rp242 juta | Rp378 juta |

Kembali ke Gerai A: labanya Rp15,75 juta, syaratnya cuma Rp5,8 juta. Gerai itu lulus dengan mudah.

Tapi Gerai A itu gerai yang beruntung: omzetnya pas Rp300 juta, marginnya 15%, biayanya cuma Rp25 juta. Kalau salah satu angkanya bergeser sedikit, hasilnya bisa lain. Karena itu perlu dihitung kemungkinannya, bukan cuma satu angka.

### Tiga wilayah: gerai Anda ada di mana?

Sekarang saya cari dua batas ekstrem.

* **Batas bawah**: omzet paling rendah di mana gerai **tetap rugi** walaupun semua kondisinya serba terbaik (margin 18%, biaya tetap Rp25 juta).
* **Batas atas**: omzet paling tinggi di mana gerai **tetap untung** walaupun semua kondisinya serba terburuk (margin 12%, biaya tetap Rp55 juta).

Hasilnya tiga wilayah:

| Wilayah | Omzet bulanan | Artinya |
|---|---|---|
| **Pasti rugi** | di bawah **Rp139 juta** | rugi walaupun margin 18% dan biaya Rp25 juta |
| **Tergantung** | Rp139 sampai Rp591 juta | tergantung margin dan biaya tetapnya |
| **Pasti untung** | di atas **Rp591 juta** | untung walaupun margin 12% dan biaya Rp55 juta |

Cara membacanya begini. Kalau omzet gerai di bawah Rp139 juta, tidak ada yang bisa menolong, meskipun marginnya bagus dan biayanya sudah ditekan. Kalau omzetnya di atas Rp591 juta, tidak ada yang bisa menjatuhkan, meskipun marginnya tipis dan biayanya bengkak.

Yang paling sering terjadi ada di tengah: antara Rp139 dan Rp591 juta, hasilnya tergantung margin dan biaya tetap.

Jadi kalau ada yang bertanya *"gerai saya rugi, apa karena royaltinya?"*, pertanyaan pertama bukan soal royalti. Pertanyaan pertama: **gerai saya ada di wilayah mana?**

### Angkanya belum tentu, jadi saya hitung 10.000 kali

Semua hitungan di atas memakai satu set angka yang pasti: omzet Rp300 juta, margin 15%, biaya Rp25 juta. Itu baru satu kemungkinan. Di kenyataannya omzet naik dan turun, margin kadang 13% kadang 17%, biaya kadang lebih murah kadang melonjak.

Lalu bagaimana cara tahu hasilnya kalau angkanya tidak pasti? Caranya begini.

**Bayangkan tiga kotak undian di atas meja.**

* Kotak pertama berisi kartu omzet. Nilainya antara Rp150 dan Rp450 juta; kartu yang paling banyak bertuliskan sekitar Rp250 juta.
* Kotak kedua berisi kartu margin kotor. Nilainya 12% sampai 18%; kartu yang paling banyak bertuliskan 15%.
* Kotak ketiga berisi kartu biaya tetap. Nilainya Rp25 sampai Rp55 juta; kartu yang paling banyak bertuliskan Rp38 juta.

Saya cabut satu kartu dari masing-masing kotak, hitung labanya dengan rumus tadi, lalu catat hasilnya di satu lembar. Sesudah itu kartunya dikembalikan, kotaknya dikocok, cabut lagi. Begitu terus, **10.000 kali**.

Hasilnya 10.000 lembar catatan laba. Semuanya kemungkinan yang masuk akal, tidak ada yang ngawur. Sisa pekerjaannya cuma membaca lembar-lembar itu:

* berapa lembar yang angkanya **negatif** → itulah peluang rugi
* berapa lembar yang angkanya **positif** → itulah peluang untung
* lembar yang ada di **urutan tengah** (nomor 5.000, setelah diurutkan dari kecil ke besar) → itulah angka tengahnya, namanya *median*

Inilah hasilnya untuk Gerai A, Alfamart dengan modal Rp350 juta.

| Dibaca dari 10.000 lembar | Hasilnya |
|---|---:|
| Lembar yang negatif (rugi) | 5.340 lembar · **53,4%** |
| Lembar yang labanya di atas Rp2 juta | 3.880 lembar · 38,8% |
| Lembar urutan tengah | **minus Rp0,85 juta** |
| Lembar urutan 1.000 dari bawah (10% kemungkinan terburuk) | minus Rp13,5 juta |
| Lembar urutan 1.000 dari atas (10% kemungkinan terbaik) | + Rp12,7 juta |
| Lembar yang labanya cukup untuk mengembalikan modal dalam 60 bulan | 2.600 lembar · **26,0%** |

Baris terakhir perlu diterangkan sedikit. Untuk setiap lembar, saya bertanya satu hal lagi: *kalau labanya segini terus setiap bulan, cukupkah untuk mengembalikan modal sebelum kontrak lima tahun habis?* Untuk modal Rp350 juta, syaratnya laba minimal Rp5,8 juta per bulan. Dari 10.000 lembar, yang lolos cuma 2.600.

Indomaret dengan modal Rp563 juta hampir sama saja: peluang rugi 53,2%, peluang untung 39,0%, dan yang modalnya kembali dalam 60 bulan cuma 16,6%.

Kalau labanya dipilah tiga: rugi (di bawah minus Rp1 juta) **49,5%**, tipis (antara minus Rp1 dan plus Rp2 juta) **11,7%**, untung (di atas Rp2 juta) **38,8%**.

**Cara membacanya begini.**

**Pertama.** 5.340 lembar dari 10.000 itu rugi. Kalau disederhanakan: dari 100 kemungkinan, 53 di antaranya rugi. Jadi hasilnya bukan *pasti untung*, tapi juga bukan *pasti rugi*.

**Kedua.** Yang untung pun tidak otomatis besar. Lembar yang paling tengah justru **minus Rp0,85 juta**. Artinya kemungkinan yang paling mewakili bukan untung besar, melainkan sedikit rugi.

**Ketiga, dan ini yang paling sering terlewat.** Hanya 2.600 lembar (26,0%) yang labanya cukup besar untuk mengembalikan modal dalam lima tahun. Sisanya, 7.400 lembar, masih bisa untung tiap bulan, tetapi kecil, sehingga sampai kontrak habis modalnya belum kembali.

Satu hal lagi. Lembar terburuk bernilai minus Rp13,5 juta, lembar terbaik plus Rp12,7 juta. Jarak keduanya 26 juta rupiah, sekitar 30 kali lebih lebar daripada angka tengahnya. Artinya **ketidakpastiannya lebih besar daripada nilainya**: angka tengahnya tidak bisa dipakai untuk memastikan apa pun.

### Membaca grafiknya

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g1_royalti_bertingkat.png)

Grafik ini dua hal sekaligus. Garis pertama: berapa rupiah royalti untuk tiap omzet: naiknya bertahap, tidak melompat. Garis kedua: tarif efektif dalam persen, naiknya pelan dan tidak pernah mencapai 4%. Titik oranye adalah Gerai A: omzet Rp300 juta → royalti Rp4,25 juta → tarif efektif 1,42%.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g2_laba_vs_omzet.png)

Ini grafik yang paling penting. Ada tiga garis: Alfamart, Indomaret, dan **mandiri** (gerai tanpa merek yang tidak membayar royalti sama sekali). Ketiganya nyaris berimpit; saya harus menebalkan salah satunya supaya kelihatan.

Kalau garis "dengan merek" dan garis "tanpa merek" hampir sama, artinya royalti bukan yang menentukan untung atau rugi. Yang menentukan adalah omzet, margin, dan biaya tetap, sama seperti gerai mandiri.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g3_peta_untung_ngepas_rugi.png)

Ini peta dengan dua sumbu: mendatar omzet, menegak margin. Merah = rugi, kuning = ngepas, hijau = untung. Garis lengkung yang memotongnya adalah batas modal kembali dalam 5 tahun.

Makin ke kanan (omzet naik) dan makin ke atas (margin naik), makin luas wilayah hijaunya. Yang perlu diingat: biaya tetap tidak digambar di peta ini, padahal itu yang paling cepat menggeser wilayah.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g5_balik_modal.png)

Grafik ini menjawab pertanyaan yang berbeda: bukan "seberapa besar labanya", tapi "**berapa lama** uangnya kembali". Sekali lihat langsung kelihatan: untuk sebagian besar kombinasi, waktunya jauh lebih panjang dari lima tahun.

***

## Simulasi 2: dua sisi, pemilik gerai vs pemilik merek

**Pertanyaan balik:** kalau gerainya rugi, apa yang punya merek ikut rugi?

Untuk menjawabnya, mari lihat dulu dari mana pemilik merek mendapat uang.

| Sumber | Bentuknya | Angka |
|---|---|---:|
| **Royalti** | tiap bulan, dari penjualan bersih gerai | 0% sampai 4% bertingkat |
| **Franchise fee** | sekali, di awal (diperpanjang tiap 5 tahun) | Alfamart Rp45 juta → **Rp0,75 juta/bulan** |
| **Margin distribusi** | barang dari gudang yang mengalir ke gerai | **2% sampai 5% omzet** *(asumsi)* |
| **Biaya layanan** | biaya yang dikeluarkan untuk melayani satu gerai | **Rp0,3 sampai 0,8 juta/bulan** *(asumsi)* |

Dua baris terakhir itu asumsi saya, tidak ada angka publiknya. Tapi perlu disertakan supaya dua sisinya bisa dihitung dengan ukuran yang sama.

Perhatikan kolom paling kanan: **semuanya dihitung dari penjualan, atau dari jumlah gerai.** Tidak ada satu baris pun yang dihitung dari laba gerai.

Rumusnya jadi begini:

```text
sisi pemilik gerai
laba_gerai  =  margin_kotor × omzet, dikurangi biaya_tetap, dikurangi royalti(omzet)

sisi pemilik merek
kontribusi_gerai  =  royalti(omzet) + franchise_fee/60
                     + margin_distribusi × omzet, dikurangi biaya_layanan
```

Sekarang lihat rumus kedua: tidak ada satu suku pun yang berbunyi "laba gerai". Semuanya berbunyi "penjualan". Karena itu, secara aritmetika, pemilik merek bisa tetap menerima uang walaupun gerainya sedang rugi.

### Pada omzet berapa keduanya mulai selalu untung?

Sekarang tinggal ditanyakan, dan ini dua pertanyaan yang berbeda.

Pada omzet berapa **pemilik merek** selalu untung, bahkan di kondisinya yang terburuk? Dan pada omzet berapa **pemilik gerai** selalu untung?

| Ambang | Omzet (juta/bulan) |
|---|---:|
| Pemilik merek selalu untung (Alfamart) | **≥ Rp2,5 juta** |
| Pemilik merek selalu untung (Indomaret) | ≥ Rp10 juta |
| **Pemilik gerai selalu untung** | **≥ Rp595 juta** |
| Pemilik gerai selalu balik modal ≤ 5 tahun | ≥ Rp665 juta |
| **Laba pemilik gerai menyamai penerimaan pemilik merek** | **Rp620 juta** |
| Zona tidak seimbang: pemilik merek untung, pemilik gerai rugi | **Rp5 sampai 135 juta** |
| Zona keduanya untung | Rp595 juta ke atas |

Bacaan tabelnya: pemilik merek sudah selalu untung mulai omzet **Rp2,5 juta** sebulan. Pemilik gerai baru selalu untung mulai omzet **Rp595 juta**. Jarak antara keduanya lebih dari dua ratus kali.

Satu angka lain yang perlu digarisbawahi: **Rp620 juta**. Di omzet itu, laba bulanan pemilik gerai sama besar dengan penerimaan pemilik merek dari gerai yang sama. Di bawah angka itu, pemilik merek menerima lebih banyak dari gerai itu daripada pemiliknya sendiri.

Bukan karena pemilik merek serakah. Tapi karena ia dibayar dari penjualan, sedangkan pemilik gerai dibayar dari apa yang *tersisa* setelah biaya tetap. Dua cara hitung yang berbeda, hasilnya juga berbeda.

### Dua sisi pada beberapa omzet

| Omzet | Gerai (terburuk) | Gerai (tengah) | Gerai (terbaik) | Merek (terburuk) | Merek (tengah) | Merek (terbaik) |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | minus 43,0 | minus 25,0 | minus 7,0 | 2,0 | 3,2 | 5,4 |
| 150 | minus 37,0 | minus 17,5 | +2,0 | 3,0 | 4,8 | 8,0 |
| 250 | minus 27,2 | minus 4,8 | +17,8 | 7,2 | 10,0 | 15,2 |
| 300 | minus 23,2 | +0,8 | +24,8 | 10,2 | 13,5 | 19,7 |
| 400 | minus 15,2 | +11,8 | +38,8 | 16,2 | 20,5 | 28,7 |
| 600 | +0,8 | +33,8 | +66,8 | 28,2 | 34,5 | 46,7 |

*(juta rupiah/bulan)*

Lihat kolom paling kanan: **pemilik merek, kondisi terburuk**. Semua barisnya positif. Di omzet Rp100 juta pun (Rp2,0 juta); di Rp600 juta pun (Rp28,2 juta).

Sekarang lihat tiga kolom kiri: **pemilik gerai**. Negatif di semua baris, kecuali di omzet Rp600 juta, itu pun cuma di kondisi terbaik.

Artinya: kalau gerai rugi, pemilik merek tetap menerima. Kalau gerai untung, pemilik merek ikut menerima lebih besar.

### Dari tiap Rp100 belanja orang

Kalau angka tabel tadi terasa abstrak, mari pakai ukuran lain: dari Rp100 yang dibelanjakan pembeli di gerai, berapa yang sampai ke pemilik merek?

| Omzet gerai | Yang sampai ke pemilik merek | Setara |
|---:|---:|---:|
| Rp100 juta | Rp3,2 juta | **3,2%** |
| Rp300 juta | Rp13,5 juta | **4,5%** |
| Rp600 juta | Rp34,5 juta | **5,75%** |

Jadi pemilik merek menerima **Rp3 sampai 6 dari setiap Rp100** yang dibelanjakan di gerainya; makin besar omzet, makin mendekati Rp6.

Sementara itu, dari Rp100 yang sama, **pemilik gerai** menerima setelah semua biaya: **27 sen** pada omzet Rp300 juta (laba Rp0,8 juta dari Rp300 juta), atau **Rp5,6** pada omzet Rp600 juta.

Ini bukan soal siapa mengalahkan siapa. Yang dijual pemilik merek adalah **kepastian**: merek, sistem, pasokan. Yang dijual pemilik gerai adalah **tenaga**, dan ia yang menanggung risikonya.

### Saya hitung 10.000 kali lagi

| Peristiwa | Peluang |
|---|---:|
| Pemilik merek untung | **100%** |
| Pemilik gerai untung | 38,6% |
| Keduanya untung | 38,6% |
| **Pemilik gerai rugi, pemilik merek untung** | **61,4%** |
| Pemilik gerai untung, pemilik merek rugi | 0% |

Laba median: pemilik gerai **minus Rp4,1 juta/bulan**, pemilik merek **+ Rp11,3 juta/bulan**.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g6_dua_sisi_laba.png)

Grafik ini memuat dua keluarga garis: garis cokelat bata untuk pemilik merek, garis hijau tua untuk pemilik gerai. Yang cokelat mulai dekat nol di kiri dan cepat naik. Yang hijau tua mulai jauh di bawah nol dan mendaki pelan.

Titik tempat kedua keluarga garis bertemu: sekitar omzet **Rp620 juta**, sama dengan angka di tabel tadi.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g7_peta_dua_sisi.png)

Peta dua sisi membagi bidang omzet × margin menjadi tiga wilayah warna. Yang paling luas, hampir seluruh bidang, adalah wilayah "hanya pemilik merek yang untung". Wilayah "keduanya untung" baru muncul di kanan atas: omzet besar, margin tebal.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g8_peluang_mc.png)

Grafik terakhir membandingkan lima peristiwa di 10.000 hitungan: hampir semua peluangnya jatuh ke "pemilik merek untung".

> ⚠️ _Angka "pemilik gerai selalu untung Rp595 juta" di sini sedikit berbeda dari "Rp591 juta" di simulasi pertama, karena rentang parameter yang dipakai sedikit berbeda. Bedanya kecil; pesannya sama._

***

## Simulasi 3: kalau gerai tutup, kapan pemilik merek ikut rugi?

Sampai di sini pemilik merek selalu untung, di semua kondisi, di semua omzet. Itu terlalu rapi untuk jadi kenyataan. Dan memang ada yang belum ikut dihitung.

### Yang belum dihitung: biaya kantor pusat

Simulasi 2 menghitung sampai **per gerai**: satu gerai memberi pemilik merek sekian rupiah, lalu dijumlahkan. Karena setiap gerai memberi positif, berapa pun gerai yang tutup, sisanya tetap positif. Dengan begitu pemilik merek tidak akan pernah rugi, selamanya.

Yang terlewat: biaya yang **tidak tergantung jumlah gerai**. Kantor pusat, gudang, sistem, gaji manajemen. Biaya itu tetap keluar, mau gerainya seratus atau lima puluh.

```text
kontribusi_gerai  =  royalti(omzet) + franchise_fee/60 + margin_distribusi × omzet, dikurangi biaya_layanan

laba_jaringan  =  jumlah kontribusi seluruh gerai yang masih buka, dikurangi beban_tetap_jaringan
```

Saya pakai jaringan **100 gerai** sebagai contoh: penerimaan bruto **Rp1.017 juta sebulan**: rerata Rp10,2 juta per gerai, dengan omzet rerata Rp244 juta. Biaya tetap jaringan diuji tiga tingkat: **25%**, **50%**, dan **75%** dari penerimaan bruto itu.

### Berapa gerai yang boleh tutup?

| Biaya tetap jaringan | Acak | Gerai lemah dulu | Gerai kuat dulu |
|---:|---:|---:|---:|
| 25% | >60% | >60% | 60% |
| 50% | **55%** | >60% | **30%** |
| 75% | **30%** | 45% | **15%** |

*(jumlah gerai tutup sampai laba bulanan jaringan jadi negatif)*

Tiga hal dari tabel itu.

**Urutan tutup penting.** Kalau yang tutup lebih dulu gerai kecil ("lemah dulu"), ambangnya tetap tinggi, di atas 60% di semua tingkat. Kalau gerai besar yang tutup dulu ("kuat dulu"), ambangnya turun drastis: 30% pada biaya tetap 50%, dan 15% pada 75%. Sebabnya: gerai kecil menyumbang sedikit (royalti gerai di bawah Rp150 juta = 0%), jadi hilangnya tidak banyak terasa.

**Biaya tetap menentukan segalanya.** Pada biaya tetap 50%, pemilik merek baru rugi setelah lebih dari separuh gerainya tutup. Pada 75%, cukup 30%.

**Tingkat biaya tetap itu sendiri tidak kelihatan dari luar.** 25%, 50%, atau 75% tergantung seberapa besar kantor pusat dan gudang. Itu urusan internal sebuah jaringan.

### Laba bulanan setelah gerai tutup (biaya tetap 50%)

| Gerai tutup | Acak | Gerai lemah dulu | Gerai kuat dulu |
|---:|---:|---:|---:|
| 0% | 509 | 509 | 509 |
| 10% | 408 | 465 | 285 |
| 20% | 307 | 412 | 131 |
| 30% | 203 | 353 | **minus 6** |
| 50% | 2 | 208 | minus 208 |
| 60% | minus 104 | 114 | minus 287 |

*(juta rupiah/bulan, jaringan 100 gerai)*

Lihat baris 20%: kalau yang tutup acak, laba turun dari 509 ke 307, turun 40%. Kalau yang tutup gerai kuat dulu, laba turun ke 131, turun 74%. Jumlah gerai yang tutup sama.

### Biaya yang datang sekali

Yang lebih terasa justru bukan penurunan bulanannya, melainkan tagihan yang datang **sekali** di bulan kejadian:

| Komponen | Rp per gerai |
|---|---:|
| Piutang macet (10% omzet bulanan) | 24,4 juta |
| Biaya rekrutmen mitra pengganti | 10,0 juta |
| Kontribusi hilang selama jeda (4 bulan) | 40,7 juta |
| **Total** | **± 75 juta** |

Kalau 10 gerai tutup: 10 × Rp75 juta = **Rp697 juta**, sama dengan **1,4 bulan laba** jaringan contoh tadi. Kalau 30 gerai tutup: Rp2,24 miliar, atau **4,4 bulan laba**.

| Gerai tutup | Acak | Gerai kuat dulu |
|---:|---:|---:|
| 10% (10 gerai) | Rp697 juta → **1,4 bulan laba** | Rp1.423 juta → **2,8 bulan** |
| 20% (20 gerai) | Rp1.431 juta → **2,8 bulan** | Rp2.467 juta → **4,8 bulan** |
| 30% (30 gerai) | Rp2.236 juta → **4,4 bulan** | Rp3.413 juta → **6,7 bulan** |

Laba bulanannya sendiri masih positif. Tapi satu bulan kejadian bisa menghapus laba 1 sampai 7 bulan.

### Saya hitung 5.000 jaringan

Rentang yang dipakai: persen tutup ~ sampai 30% · biaya tetap jaringan 25 sampai 75% · tipe tutup acak/lemah/kuat · piutang 2 sampai 10% · rekrutmen 5 sampai 15 juta · jeda 0 sampai 6 bulan.

| Peristiwa | Peluang |
|---|---:|
| Pemilik merek rugi (laba bulanan < 0) sesudah gerai tutup | **5,5%** |
| Pemilik merek rugi sebelum ada gerai tutup | 0% |
| **Rugi di bulan kejadian** (setelah biaya sekali) | **68,2%** |
| Median laba bulanan sesudah tutup | Rp373 juta |
| Median biaya sekali kejadian | Rp732 juta |

Jadi begini bacaannya: sesudah gerai tutup, laba bulanan pemilik merek masih positif di 94,5% hitungan. **Tapi di 68% hitungan, bulan kejadiannya sendiri rugi**, hanya karena biaya sekali tadi.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g9_gerai_tutup_laba.png)

Grafik ini punya tiga panel: biaya tetap 25%, 50%, dan 75%. Di tiap panel ada tiga garis: acak, gerai lemah dulu, gerai kuat dulu. Garis putus adalah batas nol (rugi). Makin ke kanan, makin banyak gerai yang tutup.

Panel kiri (biaya tetap kecil): garisnya belum menyentuh nol sampai 60% gerai tutup. Panel kanan (biaya tetap besar): garis "kuat dulu" sudah menembus nol sebelum 20%.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g10_ambang_tutup.png)

Grafik ambang meringkasnya jadi satu gambar: satu batang untuk tiap kombinasi biaya tetap × tipe tutup. Batang terpendek (biaya tetap 75%, "kuat dulu") cuma 15%, cukup 15% gerai tutup untuk membuat jaringan rugi.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post35_franchise/simulasi/output/g11_biaya_sekali.png)

Grafik terakhir adalah biaya sekali kejadian: dua batang per kelompok (biaya tunai vs biaya jeda), lalu angka "setara berapa bulan laba".

***

## Jadi, apa jawabannya?

Mari kembali ke klaim grup tadi, bagian demi bagian.

**① "Royalti progresif": benar, tapi ada catatannya.**

Alfamart memang menerapkan royalti bertingkat 0% → 4%. Indomaret bertingkat 0% → 4% juga. Tetapi **progresif** di sini artinya bertingkat **per lapisan**: yang kena 4% hanya bagian omzet di atas Rp250 juta, bukan seluruh omzet. Sehingga tarif efektifnya di omzet Rp300 juta cuma **1,42%**.

**② "Dihitung dari omset, bukan laba": benar.**

Semua skema waralaba besar dihitung dari penjualan bersih. Ini praktik lazim, bahkan mendunia. Tidak ada yang menyembunyikannya: tulisannya ada di situs resmi.

**③ "Membuat investor rugi": ini yang tidak didukung angka.**

Dari simulasi: pada omzet Rp300 juta dengan margin 15%, royaltinya Rp4,25 juta, sementara laba kotornya Rp45 juta. Royalti makan sekitar 9% dari laba kotor. Yang jauh lebih besar: biaya tetap (Rp17 sampai 40 juta), lalu sewa, listrik, gaji.

***

## Kesimpulan simulasi

**Pertama, "progresif" itu kata yang gampang disalahpahami.** Dibaca sebagai "tarif tertinggi berlaku untuk semuanya", angkanya jadi 4%. Dibaca benar sebagai berlapis, angkanya 1,42%. Selisihnya hampir tiga kali lipat. Sebelum ribut di grup, ada baiknya tabelnya dibaca dengan tenang.

**Kedua, royalti bukan pemain utama di cerita ini.** Di simulasi, garis tanpa royalti dan garis dengan royalti hampir berimpit. Yang menentukan untung atau rugi adalah **margin, biaya tetap, dan omzet**, sama seperti warung biasa tanpa merek.

**Ketiga, dua pihak untung dari sumber yang berbeda.** Pemilik gerai mengambil dari **selisih margin setelah biaya**. Pemilik merek mengambil dari **penjualan**: royalti, franchise fee, margin barang. Karena itu ia bisa tetap positif walau gerainya rugi. Ini bukan soal siapa menang, ini soal **jenis risiko** yang berbeda: pemilik gerai menanggung risiko volume dan biaya; pemilik merek menanggung risiko **gerai tutup** (piutang, biaya rekrut ulang, kehilangan arus kas), yang justru tidak muncul di laba bulanan mana pun.

**Keempat, pemilik merek pun ada ambangnya.** Bila yang tutup lebih dari 15 sampai 60% gerai (tergantung besar beban tetap jaringan dan gerai mana yang tutup dulu), laba jaringan bisa berbalik negatif. Dan yang lebih terasa bukan itu, melainkan **biaya kejadian sekali**: 68% peluang rugi di bulan kejadian.

***

## Catatan penulis

Ini penting, supaya angkanya tidak dikutip melebihi batasnya:

1. **Yang resmi hanyalah tabel royalti Alfamart** dan besaran investasinya. Tabel royalti Indomaret belum saya temukan dari sumber resmi.
2. **Margin kotor, biaya tetap, margin distribusi, biaya layanan, beban tetap jaringan, piutang macet, rekrutmen, jeda**, semuanya asumsi saya. Tidak ada Alfamart/Indomaret yang menerbitkan P&L per gerai.
3. **Karena itu baca hasilnya sebagai "kalau biayanya segini", bukan ramalan.** Yang bisa dipercaya: arah dan besar selisihnya.
4. **Tutup gerai tidak saling bebas di dunia nyata.** Bila penutupan terkorelasi (krisis, perang harga), angkanya lebih buruk dari simulasi.
5. **Skala 100 gerai hanya ilustrasi**, persentase ambangnya sama untuk jaringan sebesar apa pun.

Data, skrip R, dan semua tabelnya ada di [folder GitHub tulisan ini](https://github.com/ikanx101/ikanx101.github.io/tree/master/_posts/market_analisis/post35_franchise).

***

Jadi, kalau di grup berikutnya ada yang bilang _"...franchise minimarket nggak menguntungkan, royaltinya progresif,"_ saya bertanya balik satu hal:

> _"Progresifnya sudah dihitung per lapisan, atau 4% kali semua?"_

Nah lho!?

***

`if you find this article helpful, support this blog by clicking the ads.`
