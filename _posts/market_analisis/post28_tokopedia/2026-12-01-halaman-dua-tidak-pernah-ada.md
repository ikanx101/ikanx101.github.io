---
date: 2026-12-01T20:00:00-01:00
title: "Halaman Dua Tidak Pernah Ada: Apa yang Saya Pelajari dari Scrape Tokopedia"
categories:
  - Blog
tags:
  - Web Scraping
  - Tokopedia
  - Market Research
  - E-commerce
  - Data Wrangling
  - Python
  - R
  - Statistika
---

Beberapa waktu lalu, seorang rekan dari departemen lain meminta satu hal yang kedengarannya sederhana: 

> **"Bisa tidak ambil data harga kopi giling di Tokopedia? Buat bandingin harga aja"**

Kedengarannya mudah. _Kan_ cuma buka halaman pencarian, ambil nama produk, harga, dan jumlah terjual. Saya kira cukup setengah jam.

Saya buka Tokopedia, cari "kopi giling halus", lalu lihat URL-nya:

```
https://www.tokopedia.com/search?q=kopi-giling-halus
```

Ada 60 produk di layar. Saya pikir, tinggal tambahkan saja `&page=2` untuk halaman berikutnya. Persis seperti yang biasa saya lakukan pada situs-situs lain selama bertahun-tahun.

```python
url = f"https://www.tokopedia.com/search?q=kopi-giling-halus&page={n}"
```

Saya jalankan. Hasilnya 60 produk.

Saya ganti `n = 2`. Hasilnya... 60 produk yang **sama persis**.

Saya ganti `n = 3`, `n = 5`, `n = 10`. Hasilnya tetap 60 produk yang sama. Sampai saya iseng menulis `n = 999`, dan Tokopedia tetap dengan tenang menampilkan 60 produk yang itu-itu juga.

*Kok bisa?*

Halaman dua tidak pernah ada. Parameter `page` di sana hanya hiasan . Tokopedia membacanya, mengangguk sopan, lalu mengabaikannya.

Dari satu temuan kecil itu, saya akhirnya belajar lima hal. Semuanya punya pola yang sama: **sesuatu yang terlihat benar di layar, padahal bukan.** Dan kelimanya baru ketahuan setelah datanya dibongkar, bukan setelah dilihat.

---

## Pelajaran 1: Paginasi Itu Gulir, Bukan Halaman

Tokopedia adalah *Single Page Application*. Isinya tidak dimuat per halaman, melainkan diganti di tempat. Ketika kita menggulir ke bawah, kartu-kartu lama **dibuang** dari DOM dan diganti kartu baru. Alamat di bar browser tidak berubah.

Artinya, kalau saya hanya mengambil isi layar sekali, saya hanya dapat 60 produk — dan saya tidak akan pernah tahu ada sisanya.

Cara yang benar: **panen di setiap putaran gulir**, lalu gabungkan hasilnya, dan buang duplikat berdasarkan URL produk.

```python
hasil = {}
while putaran < batas:
    tarik_semua_kartu_dari_layar()      # ambil snapshot
    for kartu in kartu_di_layar:
        hasil[kartu["url"]] = kartu     # union, bukan replace
    gulir_ke_bawah()
    if tidak_ada_kartu_baru_4_kali:
        break                            # sudah mentok
```

Hasilnya, satu "sesi" bukan lagi 60 produk, tapi bisa lebih dari 60 — karena setiap putaran gulir ikut menyumbang.

Tapi di sinilah keanehan berikutnya muncul. Saya jalankan tiga sesi pada URL yang **sama persis**, dan hasil ketiganya berbeda:

| Sesi | Kartu dipanen | Produk baru | Total kumulatif |
|---|---:|---:|---:|
| sesi-1 | 60 | 60 | 60 |
| sesi-2 | 120 | 117 | 177 |
| sesi-3 | 120 | 16 | 193 |

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post28_tokopedia/kejenuhan-sesi.png)

Perhatikan sesi ketiga. Seratus dua puluh kartu dipanen, tapi hanya **16** yang benar-benar baru. Sisanya duplikat. Artinya pencarian saya sudah jenuh — tidak ada lagi yang bisa diambil dari query itu.

Jadi **193 produk** bukan angka resmi "jumlah penjual kopi giling halus di Tokopedia". Itu **plafon praktis** yang bisa saya panen dari query itu, pada hari itu, dengan urutan yang diberikan Tokopedia kepada saya. Tokopedia sendiri tidak menampilkan jumlah total selama kita tidak *login* — teksnya cuma *"Menampilkan 1 - 60 barang"*.

Bedanya penting. Kalau saya menulis "ada 193 penjual kopi giling halus di Tokopedia", saya sudah berbohong tanpa sadar.

---

## Pelajaran 2: Kata Kunci Tidak Tahu Apa yang Saya Maksud

Ini yang paling mengejutkan saya, dan sepenuhnya salah saya sendiri.

Query-nya "kopi giling halus". Yang saya bayangkan: bubuk kopi yang sudah digiling halus, siap diseduh. Yang keluar: **sepuluh mesin penggiling kopi**, dengan harga sampai **Rp6.800.000**.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post28_tokopedia/sebaran-harga.png)

Masuk akal kalau dipikir dari sisi mesin pencari. Kata "giling" ada di "mesin giling". Kata "halus" ada di "gilingan halus". Tokopedia mencocokkan **kata**, bukan **maksud**.

Efeknya pada sebaran harga luar biasa:

| Ukuran | Nilai |
|---|---:|
| Termurah | Rp251 |
| Persentil 25 | Rp13.500 |
| **Median** | **Rp27.000** |
| Persentil 75 | Rp53.500 |
| Persentil 90 | Rp120.260 |
| Termahal | Rp6.800.000 |

Rentang dari termurah ke termahal: **27.092 kali**. Median dengan nilai tertinggi: 252 kali.

Kalau saya menghitung "harga rata-rata kopi giling halus" dari data ini tanpa berpikir, hasilnya akan jadi angka yang tidak berarti apa pun — karena yang saya rata-ratakan adalah kopi bubuk dan mesin pabrik.

Lalu ada dua keanehan lain yang tidak ada hubungannya dengan mesin:

> "Kopi Bubuk Robusta Satu Dua 1 kg" — **Rp251**

> "Kopi Hitam Bubuk Robusta 1.2 kemasan 1kg - harga murah" — **Rp300**

Satu kilogram kopi seharga dua ratus lima puluh satu rupiah. Itu bukan harga, itu jebakan. Bisa jadi harga satuan gram, bisa jadi salah input, bisa jadi umpan supaya muncul di urutan teratas. Apa pun itu, **nilai minimum pada data saya bukan harga kopi termurah — ia hanya angka terkecil yang kebetulan ada di data.**

Dari sini saya belajar satu hal yang akan saya bawa ke semua proyek: **kata kunci pencarian e-commerce mengembalikan tetangga semantik, bukan yang kita maksud.** Sebelum data dipakai, harus ada penyaringan berdasarkan nama produk, bukan berdasarkan asumsi.

---

## Pelajaran 3: "4rb+ Terjual" Bukan 4.000

Kartu produk di Tokopedia menampilkan penjualan dalam tiga bentuk berbeda:

- `17 terjual` — angka pasti
- `250+ terjual` — minimal 250
- `4rb+ terjual` — minimal 4.000

Kalau semuanya saya simpan sebagai angka, saya akan mendapat kolom yang kelihatan rapi. Padahal isinya campuran antara angka pasti dan **batas bawah**.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post28_tokopedia/cara-baca-terjual.png)

Dari 193 produk:

| Bentuk label | Jumlah | Artinya |
|---|---:|---|
| Angka pasti (`17 terjual`) | 55 | tepat |
| Batas bawah (`250+ terjual`) | 57 | minimal |
| Batas bawah (`4rb+ terjual`) | 77 | minimal |
| Tanpa label | 4 | tidak diketahui |

Jadi **134 dari 193 produk (69%)** angkanya adalah batas bawah. Untuk 77 produk yang memakai satuan ribu, selisih antara "4.000" dan angka sebenarnya bisa berlipat-lipat — `4rb+` bisa berarti 4.001, bisa juga 4.900.

Konsekuensinya:

**Jangan pernah menjumlahkan kolom ini sebagai "total unit terjual".** Hasilnya akan terlalu kecil, dan tingkat kekeliruannya berbeda-beda antar produk — yang membuat perbandingan antar toko jadi tidak adil. Toko yang penjualannya besar akan memakai `rb+`, toko kecil memakai angka pasti. Kalau dijumlahkan mentah-mentah, keduanya tampak setara.

Yang saya lakukan: simpan **dua kolom**. Satu angka hasil konversi, satu teks aslinya. Angka untuk mengurutkan, teks untuk memeriksa. Kalau nanti ada yang mempertanyakan, jejaknya masih ada.

```r
konversi_terjual <- function(teks) {
  teks <- str_to_lower(str_trim(teks))
  angka <- parse_number(teks)
  case_when(
    str_detect(teks, "rb") ~ angka * 1000,
    str_detect(teks, "jt") ~ angka * 1000000,
    TRUE                   ~ angka
  )
}
```

---

## Pelajaran 4: Harga di Kartu Bukan Harga di Halaman Produk

Ini yang paling sering bikin salah tafsir, dan saya hampir saja tidak menyadarinya.

Saya buka empat produk secara acak untuk memeriksa apakah data saya benar. Nama produk cocok. Nama toko cocok. Angka terjual cocok. Tapi harganya **berbeda jauh**:

| Produk | Harga di kartu | Harga di halaman produk |
|---|---:|---:|
| Kopi Bubuk Cap 81 1kg | Rp9.999 | Rp34.999 |
| Kopi Robusta Halus 250gr | Rp13.000 | Rp38.000 |

Selisihnya tiga kali lipat. Panik? Tentunya, _hehe_.

Setelah saya periksa, ternyata bukan kesalahan pengambilan data. **Kartu pencarian selalu menampilkan harga terendah** dari semua varian yang dijual, sedangkan halaman produk menampilkan varian yang sedang terpilih — biasanya yang paling mahal atau yang paling laku.

Jadi mana yang benar?

Ternyata **dua-duanya benar, untuk keperluan yang berbeda**:

- Untuk **membandingkan harga antar produk**, angka di kartu justru lebih tepat, karena aturannya konsisten: selalu harga tampil-terendah.
- Untuk **harga satu varian tertentu** (misal 250 gram robusta), harus buka halaman produknya satu per satu.

Yang salah adalah memakai angka kartu lalu mengklaim "produk ini harganya Rp9.999" — karena pada kenyataannya tidak ada yang bisa membelinya dengan harga itu.

---

## Pelajaran 5: Angka yang Tidak Membedakan Apa Pun

Dua kolom terakhir di data saya ternyata nyaris tidak berguna, dan justru itu yang paling layak diceritakan.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post28_tokopedia/diskon-dan-rating.png)

**Diskon.** Dari 193 produk, **163 memasang diskon** (84%). Mediannya **58%**. Yang terbesar: **100%**. Ada 139 produk dengan diskon 30% atau lebih.

Menurut keyakinan saya, _masa sih_ ada 163 toko yang sedang merugi bersamaan?

Saya malah menduga hal yang terjadi adalah: kolom "harga asli" diisi angka yang dinaikkan lebih dulu, lalu harga jual ditetapkan di bawahnya. Akibatnya **diskon berhenti menjadi informasi tentang harga**. Data ini hanya menjadi cara menampilkan angka yang lebih besar di sebelah kiri.

Kalau saya memakai kolom diskon untuk menentukan "produk mana yang paling murah", saya akan mendapat jawaban yang salah. Harga yang benar adalah harga yang dibayar, bukan persentase yang dicoret.

**Rating.** Dari 186 produk yang punya _rating_, **mediannya 4.9**. Sebanyak **150 produk bernilai 4.8 atau lebih**, dan **72 di antaranya tepat 5.0**. Nilai terendah di seluruh data: 3.7.

Artinya, kalau saya mengurutkan produk berdasarkan _rating_, saya sedang mengurutkan angka yang hampir semuanya sama. **Metrik yang semua orang mendapat nilai maksimal bukan metrik. Angka tersebut hanya hiasan.** Ia tidak bisa membedakan apa pun, dan tidak bisa dipakai memilih.

Ini pelajaran riset pasar yang berlaku jauh di luar Tokopedia: setiap kali kita memakai skor untuk memutuskan, tanyakan dulu **apakah skornya punya sebaran**. Kalau 150 dari 186 berada di puncak, kita sedang membaca dinding, bukan jendela.

---

## Jadi, Apa yang Sebenarnya Saya Dapat?

Ini profil datanya setelah dibersihkan:

| | |
|---|---:|
| Produk unik | 193 |
| Toko unik | 140 |
| Kota asal | 56 |
| Harga median | Rp27.000 |
| Produk di bawah Rp10.000 | 30 |
| Produk di atas Rp1.000.000 | 5 (semuanya mesin) |
| Waktu pengambilan | ±4 menit |

Kota terbanyak: Kab. Nganjuk (16 produk), Kab. Bekasi (13), Kab. Kediri (11), Medan (11). Toko dengan produk terbanyak hanya 5 artinya pasar ini **sangat terpecah**, tidak ada satu pemain yang mendominasi hasil pencarian.

Data ini cukup untuk: memetakan rentang harga, melihat sebaran geografis penjual, dan mengukur seberapa padat persaingan di satu kata kunci.

Data ini **tidak** cukup untuk: mengklaim total pasar, menghitung pangsa, atau membandingkan volume penjualan antar toko. Untuk itu perlu data yang jauh lebih luas dan dalam.

---

## Bagaimana Saya Tahu Datanya Benar?

Bagian ini biasanya dilewati. Padahal justru inilah yang menentukan apakah angka di atas layak dipercaya atau tidak.

**Satu — diulang, hasilnya sama.** Saya jalankan ulang satu _batch_ penuh, lalu bandingkan dengan _batch_ pertama:

| Kolom | Identik |
|---|---|
| `harga` | 60 dari 60 |
| `angka_terjual` | 60 dari 60 |
| `nama_toko` | 60 dari 60 |

**Dua — diperiksa ke halaman aslinya.** Empat produk saya buka satu per satu: nama produk cocok 4 dari 4, nama toko cocok 4 dari 4, angka terjual cocok 4 dari 4 (`Terjual 4 rb+` ↔ 4.000, `Terjual 250+` ↔ 250).

**Tiga — konsistensi internal seluruh 193 baris:**

| Pemeriksaan | Hasil |
|---|---|
| Nama produk kosong | 0 |
| Harga kosong | 0 |
| Nama toko kosong | 0 |
| Angka terjual kosong | 4 (memang tidak ada labelnya) |
| URL ganda | 0 |
| Harga diskon lebih besar dari harga asli | 0 |

Tanpa tiga pemeriksaan ini, saya hanya punya tabel yang kelihatan rapi. Rapinya bukan bukti.

---

## Tiga Hal yang Saya Bawa Pulang

**Pertama, layar bukan data.** Yang tampil di _browser_ adalah hasil sebuah program yang memutuskan apa yang layak ditampilkan. Paginasi, urutan, harga, diskon, _rating_ — semuanya pilihan, bukan kenyataan. Yang wajib adalah memeriksa satu per satu, bukan mempercayai tampilannya.

**Kedua, angka yang rapi belum tentu benar.** Data saya rapi: tidak ada sel kosong, tidak ada URL ganda, semua kolom terisi. Tapi di dalamnya ada satu kilogram kopi seharga Rp251, sepuluh mesin yang menyamar jadi kopi, dan diskon 100% yang tidak berarti apa-apa. Kerapian itu justru yang membuat semuanya tampak sah.

**Ketiga, batas data harus ditulis, bukan disembunyikan.** 193 produk bukan seluruh pasar. `4rb+` bukan 4.000. Harga kartu bukan harga beli. Semua batas ini harus ikut ditulis bersama angkanya — kalau tidak, pembaca akan memakai angka saya untuk keputusan yang tidak sanggup ia dukung.

Dan kalau saya rangkum kelima pelajaran itu menjadi satu kalimat:

> Yang tampak di layar itu opsional. Yang wajib adalah memeriksanya.

Karena masalahnya bukan ketika kita tidak punya data. Masalahnya ketika kita punya data yang **kelihatan lengkap** — lalu berhenti bertanya.

*Nah*, itu yang paling saya takuti.

---

**Catatan penulis:** seluruh angka di tulisan ini berasal dari satu pengambilan data pada 8 Oktober 2026, query `kopi-giling-halus`, 193 produk. Struktur halaman Tokopedia bisa berubah kapan saja, jadi skrip akan gagal bila berubah.

---

Dukung selalu *blog* ini agar bisa terus bertumbuh dengan cara klik iklan selepas Kamu membaca setiap tulisan yang ada *yah*.
