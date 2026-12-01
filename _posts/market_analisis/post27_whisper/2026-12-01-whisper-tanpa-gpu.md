---
date: 2026-12-01T19:00:00-01:00
title: "Saya Berhenti Mengetik dan Mulai Bicara: Whisper di Laptop Tanpa GPU"
categories:
  - Blog
tags:
  - Artificial Intelligence
  - Whisper
  - Speech to Text
  - Transkripsi
  - Python
  - R
  - Produktivitas
  - Data Science
---

Beberapa pekan yang lalu, salah seorang rekan saya di kantor meminta saya untuk membuat transkrip percakapan FGD menggunakan Claude. Berhubung saya menggunakan Claude Code di laptop Linux lokal saya, saya coba eksplor penggunaan suatu *tools* bernama Whisper yang bisa membantu saya menyelesaikan tugas ini.

Begini ceritanya.

Rekaman FGD itu tidak pendek. Satu sesi biasanya 60 sampai 90 menit, dan kalau satu proyek ada beberapa kelompok, jumlahnya berlipat. Membuat transkrip secara manual — putar, hentikan, ketik, putar ulang — bisa makan berjam-jam untuk satu sesi saja. Bukan pekerjaan yang sulit, tapi pekerjaan yang **menguras**.

Padahal justru transkrip itulah yang nanti dibaca ulang, dikutip, dan dijadikan dasar analisa. Kalau transkripnya dikerjakan setengah hati karena sudah lelah, kualitas analisanya ikut turun. Dan yang paling sering terjadi: kutipan penting justru terlewat karena tidak sempat dicatat.

Jadi saya butuh alat yang bisa mengubah rekaman jadi teks, **di laptop sendiri**, tanpa perlu mengunggah berkas ke mana pun.

*Nah*. Di situlah ceritanya mulai menarik.

---

## Kenapa Tidak Pakai Aplikasi Online Saja?

Sebenarnya gampang. Ada banyak layanan transkripsi _online_. Tinggal unggah suara, tunggu sebentar, jadi teks. __Beres!__

Tapi ada dua hal yang membuat saya tidak nyaman.

**Pertama, soal kerahasiaan.** Rekaman FGD berisi pendapat peserta tentang produk, kadang nama lengkap, kadang keluhan yang seharusnya tidak keluar dari ruangan itu. Data semacam ini umumnya terikat perjanjian kerahasiaan dengan klien. Kalau saya unggah ke layanan gratisan, saya tidak pernah benar-benar tahu ke mana berkas itu pergi, berapa lama disimpan, dan siapa yang bisa membacanya kembali.

**Kedua, soal praktisnya.** Satu sesi 90 menit. Kalau satu proyek ada empat kelompok, berarti enam jam audio. Mengunggah berkas sebesar itu berulang kali, menunggu antrean, lalu mengunduh hasilnya, belum lagi kalau koneksi sedang buruk di tengah proses.

> Mungkin saya terlalu berhati-hati. Tapi kalau menyangkut data klien, saya lebih suka berhati-hati daripada menyesal belakangan.

Jadi syaratnya jelas: **harus jalan di laptop sendiri, tanpa internet, tanpa mengirim berkas ke mana pun.**

Dan di situ pilihannya menyempit ke satu nama yang sudah lama saya dengar: **Whisper**.

---

## Mengenal _Whisper_

_Whisper_ itu model pengenal suara buatan __OpenAI__, dirilis sebagai **_open source project_**. Artinya kodenya bisa dipakai siapa saja, gratis, dan **bisa dijalankan sepenuhnya di laptop / komputer sendiri**.

Model ini dilatih dengan ratusan ribu jam audio dari berbagai bahasa. Termasuk Bahasa Indonesia. Jadi ia tidak perlu diajari dulu seperti model *speech-to-text* jaman dulu yang harus dikumpulkan sampelnya per orang. Ia sudah "kenal" bunyi-bunyi dasar banyak bahasa sejak awal.

Ada lima ukuran model yang bisa dipilih:

| Model | Ukuran berkas | Relatif cepat | Cocok untuk |
|---|---|---|---|
| `tiny` | ± 75 MB | paling cepat | uji coba, bukan untuk hasil akhir |
| `base` | ± 145 MB | sangat cepat | catatan singkat, akurasi sedang |
| `small` | ± 484 MB | cepat | pemakaian sehari-hari yang ringan |
| `medium` | ± 1,5 GB | sedang | keseimbangan akurasi dan kecepatan |
| `large-v3` | ± 2,9 GB | paling lambat | akurasi tertinggi |

*Ukuran berkas model di atas adalah ukuran unduhan, bukan ukuran memori saat berjalan.*

Saya langsung melompat ke **`large-v3`**. Alasannya sederhana: saya tidak butuh kecepatan, saya butuh **akurasi**. Kalau hasil transkripsinya salah, saya justru menghabiskan lebih banyak waktu untuk mengoreksi daripada mengetik dari awal.

---

## Dua _Whisper_ yang Berbeda

Di sini saya sempat bingung. Ada dua paket dengan nama mirip:

- **`openai-whisper`** — versi resmi dari OpenAI.
- **`faster-whisper`** — versi lain, dibuat ulang oleh SYSTRAN.

Bedanya bukan pada modelnya. Keduanya memakai **bobot model yang sama persis**. Bedanya pada **mesin yang menjalankan**.

`openai-whisper` memakai `PyTorch` yang merupakan _library_ *machine learning* yang sangat besar. Pada pemasangan biasa (versi dengan dukungan CUDA), ukurannya bisa mencapai sekitar 2.5 GB hanya untuk _library_-nya saja, belum termasuk modelnya. Sementara `faster-whisper` memakai **CTranslate2**, mesin khusus untuk menjalankan model terjemahan secara efisien.

Analoginya begini: dua mobil dengan mesin yang sama, tapi satu masih membawa bagasi penuh dan satu lagi sudah dikosongkan. Tenaganya sama, tapi yang ringan jelas lebih gesit.

Pembuat `faster-whisper` mengklaim versinya bisa sampai **empat kali lebih cepat** dengan hasil yang setara. Saya tidak menguji klaim itu, jadi anggap saja sebagai klaim pembuat, bukan temuan saya.

Yang saya **alami sendiri**: pemasangannya jauh lebih ringan, dan model 2.9 GB itu selesai diunduh dalam **2-3 menit** lewat koneksi kantor.

---

## "Laptop Ini Tidak Punya GPU"

Ini bagian yang biasanya bikin orang mundur.

Model seperti _Whisper_ umumnya dijalankan di **GPU** (kartu grafis), perangkat keras yang khusus menghitung banyak angka sekaligus. Laptop saya tidak punya itu. [Laptop kantor saya](https://ikanx101.com/blog/stress-test/) cuma punya prosesor biasa, 8 inti, dengan memori 15 GB.

Kalau dipaksakan, apakah tidak akan butuh waktu berjam-jam?

Ternyata tidak. Ada satu trik bernama **kuantisasi**, lebih tepatnya *int8*.

Normalnya, setiap angka di dalam model disimpan dalam presisi tinggi (16 bit). Dengan *int8*, setiap angka "dipangkas" jadi 8 bit saja. Hasilnya model jadi **dua kali lebih ringan** di memori, dan prosesor biasa pun sanggup menjalankannya.

Ibarat memotret: foto asli 40 MB tentu paling tajam, tapi foto 10 MB masih cukup jelas untuk dilihat di layar ponsel. Ada sedikit detail yang hilang, tapi untuk keperluan sehari-hari tidak terasa.

Kombinasi *int8* inilah yang membuat Whisper *large-v3* (model terbesar) bisa berjalan di laptop biasa tanpa kartu grafis. Tidak cepat, tapi **jalan**.

---

## Uji Pertama: Siaran BMKG

Untuk uji coba, saya tidak mau memakai rekaman sendiri. Jadi saya pakai berkas audio siaran cuaca BMKG yang sudah saya simpan, durasinya **145,9 detik**. Isinya padat istilah: nama lembaga, nama wilayah, angka kecepatan angin.

Hasilnya begini:

```
[info] bahasa=id (yakin 1.00) durasi_audio=145.9s proses=141.8s rasio=0.97x
```

**Audio 146 detik, selesai diproses dalam 142 detik.** Rasionya 0.97, maksudnya sedikit lebih cepat daripada durasi rekamannya.

Dan bahasa yang terdeteksi: **Indonesia, dengan keyakinan 1,00**. Artinya model sama sekali tidak ragu. Ini penting, karena pada rekaman pendek model sering salah tebak bahasa. Bisa jadi model mengira Bahasa Melayu atau Tagalog sehingga hasilnya jadi kacau.

Isi transkripsinya sendiri hampir sempurna. Urutan kalimat benar, tanda baca rapi, angka-angka tepat.

Kecuali satu hal kecil: **BMKG** ditulis **"PMKG"**.

*Nah lho!?*

---

## Ternyata Ada _Fixed Cost_

Setelah uji pertama berhasil, saya mulai pakai untuk dua hal: **transkrip FGD** untuk urusan kantor, dan **catatan rutin** terkait pekerjaan.

Tapi ada yang aneh. _Voice note_ **3 detik** butuh **18 detik** untuk selesai. Voice note **7 detik** butuh **19 detik**. 

> Kok lama sekali untuk rekaman sependek itu?

Karena penasaran, saya catat semua pengukuran yang sudah saya lakukan. Enam _files_ suara, dari yang paling pendek sampai paling panjang:

| _Files_ uji | Durasi audio | Waktu proses | Rasio |
|---|---|---|---|
| Voice note 3,3 detik | 3,3 dtk | 18,0 dtk | 5,40x |
| Voice note 6,8 detik | 6,8 dtk | 18,6 dtk | 2,73x |
| Voice note 17 detik | 17,0 dtk | 22,7 dtk | 1,33x |
| Potongan uji 25 detik | 25,0 dtk | 34,0 dtk | 1,36x |
| Voice note 31,6 detik | 31,6 dtk | 42,2 dtk | 1,34x |
| Siaran BMKG | 145,9 dtk | 141,8 dtk | 0,97x |

Lihat kolom paling kanan. Untuk rekaman sangat pendek, rasio waktunya **lima kali lipat**. Untuk rekaman panjang, rasionya **di bawah satu**.

Lalu saya hitung regresinya — waktu proses sebagai fungsi durasi audio. Hasilnya:

> **Waktu proses (detik) = 12,3 + 0,89 × durasi audio**

__R² = 0,997__

Artinya ada **_fixed cost_ sekitar 12 detik** yang harus dibayar lebih dulu, berapa pun panjang rekamannya. Setelah itu, setiap detik audio menambah sekitar 0.89 detik proses.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post27_whisper/durasi-vs-waktu-proses.png)

Dua belas detik itu bukan waktu "mendengar". Itu adalah waktu untuk **memuat model**, membongkar 2.9 GB dari _drive_ ke memori setiap kali skrip dijalankan.

Jadi kalau saya kirim _voice note_ 3 detik, saya **tetap menunggu 18 detik**. Bukan karena rekamannya panjang, tapi karena mesinnya harus "bangun tidur" dulu.

Dan itu menjelaskan sesuatu yang lebih luas: untuk rekaman panjang, waktu tunggunya nyaris sama dengan durasi rekaman itu sendiri.

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post27_whisper/perkiraan-waktu-tunggu.png)

> Jadi ketika saya mau mentranskrip rekaman FGD selama satu jam, saya harus tahu: itu akan butuh sekitar satu jam juga. Bukan masalah besar kalau dijalankan di latar belakang sambil mengerjakan hal lain tapi jangan harap selesai dalam hitungan menit.

---

## Kesalahan yang Khas (dan Lucu)

Tidak ada transkripsi otomatis yang sempurna. Yang penting adalah tahu **jenis kesalahannya**, supaya tahu bagian mana yang harus diperiksa.

**Pertama: singkatan dan nama lembaga.**

"BMKG" jadi "PMKG". Masuk akal bagi model karena ia mendengar bunyi "be-em-ka-ge", lalu mencari kata yang paling mirip dalam kosakata Indonesia. "PMKG" lebih sering muncul di data latihan daripada "BMKG" dalam konteks bunyi itu.

**Kedua: kata yang mirip bunyinya.**

"Angin kencang" jadi "angin kejang". Satu huruf, maknanya jadi lain sama sekali.

**Ketiga — dan ini yang paling sering: nama orang.**

Di beberapa _voice notes_ yang saya jadikan pengujian, nama anak saya muncul dalam berbagai versi: **Ceisha**, **Ceysya**, **Ceesha**. Semuanya salah. Model tidak mungkin benar, karena "Ceisya" bukan kata yang lazim di data latihan, sementara variasi ejaan lain jauh lebih sering muncul.

Ini pelajaran yang berlaku umum: **model bahasa kuat pada kata yang banyak dipakai, dan lemah pada kata yang unik.** Nama orang, nama merek, nama tempat kecil, semuanya masuk kategori lemah.

**Keempat: angka yang bergantung konteks.**

Suatu malam saya merekam: *"Ceisya baru saja melakukan tensi darah. Tensi darah saya 118 per 76."*

Transkripsinya tepat, angka 118 dan 76 benar semua. Tapi saya tetap harus bertanya ke diri sendiri: *ini tensi saya atau tensi Ceisya?* Kalimatnya ambigu bukan karena mesinnya salah dengar, tapi karena **saya yang ngomongnya memang tidak jelas**.

Dan di situ letak pelajarannya: **transkripsi yang akurat bukan berarti catatan yang akurat.** Yang pertama soal bunyi, yang kedua soal makna.

---

## Setelan yang Saya Pakai

Kalau ada yang ingin mencoba, ini setelan yang akhirnya saya pakai:

```python
model = WhisperModel(
    "large-v3",
    device="cpu",          # tidak ada GPU, jadi pakai prosesor
    compute_type="int8",   # kuantisasi: dua kali lebih ringan
    cpu_threads=7,         # 8 inti, sisakan satu untuk sistem
    download_root=MODEL_DIR,
)

segmen, info = model.transcribe(
    path,
    language="id",              # dikunci Indonesia, jangan biarkan menebak
    beam_size=5,                # lebih teliti, sedikit lebih lambat
    vad_filter=True,            # buang bagian hening
    vad_parameters={"min_silence_duration_ms": 500},
    condition_on_previous_text=False,  # cegah kesalahan menular ke kalimat berikutnya
)
```

Tiga setelan yang paling berpengaruh:

**`language="id"`** — ini yang paling penting. Kalau dibiarkan, model akan menebak sendiri. Untuk rekaman 3 detik, tebakannya sering meleset, dan hasilnya jadi bahasa yang tidak kita mengerti. Dikunci berarti model **tidak boleh** menebak.

**`vad_filter=True`** — *voice activity detection*. Model membuang bagian yang hanya berisi napas dan keheningan, lalu hanya memproses bagian yang benar-benar ada suaranya. Ini menghemat waktu cukup banyak untuk rekaman yang banyak jedanya.

**`condition_on_previous_text=False`** — secara bawaan, model memakai kalimat sebelumnya sebagai konteks untuk kalimat berikutnya. Bagus untuk konsistensi, **buruk untuk kesalahan**: kalau satu kalimat salah, kesalahannya bisa menular ke beberapa kalimat setelahnya. Dengan dimatikan, setiap potongan dinilai mandiri.

Satu hal kecil yang bikin repot: di mesin saya **`ffprobe` tidak terpasang**, padahal biasanya ia dipakai untuk membaca durasi berkas. Solusinya sederhana — ambil durasi langsung dari objek `info` yang dikembalikan model. Tidak perlu alat tambahan.


## Batasannya

Supaya tidak terkesan semua ini tanpa cela, ini yang **belum** bisa dilakukan:

**Tidak menjamin tanda baca.** Model menebak sendiri di mana kalimat berakhir. Kebanyakan benar, tapi kadang satu kalimat panjang ditulis sebagai tiga kalimat pendek tanpa alasan yang jelas.

**Lemah pada nama dan istilah khusus.** Sudah dibahas di atas. Ini tidak akan pernah sepenuhnya hilang, karena masalahnya bukan pada mesinnya, tapi pada sifat data latihannya.

**Rekaman panjang berarti menunggu lama.** Tanpa GPU, waktu tunggunya nyaris sama dengan durasi rekaman. Satu jam rekaman = satu jam menunggu.

**Pemasangan awal tidak kecil.** 2,9 GB untuk model, ditambah pustaka pendukungnya. Untuk laptop dengan penyimpanan terbatas, ini perlu dipertimbangkan.

**Dan yang paling penting: hasilnya tetap harus diperiksa.** Terutama angka, nama, dan tanggal. Transkripsi otomatis memindahkan pekerjaan dari *mengetik* ke *memeriksa* — bukan menghilangkan pekerjaan.

---

## Penutup

Kalau saya rangkum, ada tiga hal yang saya pelajari dari ngoprek Whisper ini:

**Pertama, "tidak punya GPU" bukan alasan untuk tidak mulai.** Dengan kuantisasi *int8*, model terbesar pun masih bisa jalan di prosesor biasa. Lambat, tapi cukup untuk keperluan sehari-hari.

**Kedua, biaya tetap itu nyata.** Dua belas detik yang hangus sebelum kata pertama keluar mengubah cara saya memilih alat. Untuk voice note pendek, menunggu 18 detik itu wajar. Untuk rekaman satu jam, saya harus menyiapkannya seperti menyiapkan mesin cuci — dinyalakan, lalu ditinggal.

**Ketiga, yang sulit itu bukan mesinnya.** Memasang Whisper selesai dalam hitungan menit, dan tugas transkrip dari rekan saya selesai di hari yang sama. 

---

**Catatan penulis:** semua angka pengukuran di tulisan ini berasal dari satu laptop (8 inti, tanpa GPU, `large-v3`, `int8`). Hasil di mesin lain bisa berbeda — terutama bila memakai GPU, yang bisa jauh lebih cepat. Klaim "empat kali lebih cepat" dari `faster-whisper` adalah klaim pembuatnya, bukan hasil pengujian saya.

---

Dukung selalu *blog* ini agar bisa terus bertumbuh dengan cara klik iklan selepas Kamu membaca setiap tulisan yang ada *yah*.
