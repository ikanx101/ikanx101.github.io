---
title: "Meramu Makanan Olahan yang Dianggap Aman: Jangan Buru-Buru Menyalahkan Pengawet"
date: "2026-12-30T07:00:00-01:00"
categories: Blog
tags:
- Market Research
- Regresi Logistik
- Odds Ratio
- Confounding
- Food Science
- Product Development
- Persepsi Konsumen
- R
- Validasi Model
- Data Science
---

Seorang _food scientist_ sedang meramu produk makanan olahan baru. Dari sisi teknis, semuanya terkendali: formulanya stabil, umur simpannya cukup, dan bahan tambahannya sesuai aturan.

Tapi ada satu hal yang tidak bisa diukur di laboratorium:

> _"Apakah **konsumen** akan merasa produk ini aman dimakan?"_

Maka dilakukanlah survei ke 200 orang. Setiap orang menilai satu produk makanan olahan yang terakhir dibelinya. Datanya dianalisis, atribut demi atribut, dan keluarlah dua temuan:

1. Produk yang **enak sekali** punya _odds_ **2,1 kali** lebih besar untuk dianggap aman.
2. Produk yang **ada pengawetnya** punya _odds_ hanya **sepertiganya** untuk dianggap aman.

Rekomendasinya terasa jelas: **genjot rasanya, buang pengawetnya.**

Masalahnya, **kedua rekomendasi itu runtuh** begitu data yang sama persis dianalisis dengan cara yang berbeda.

Di tulisan ini saya akan menunjukkan kenapa bisa begitu, memakai modelnya untuk **memilih formula**, lalu membahas **kapan hasil model boleh dipegang teguh dan kapan cukup dianggap indikasi**. _Cekidot!_

> **Semua data di tulisan ini adalah data _dummy_** yang saya buat sendiri pakai R, dan polanya memang **sengaja saya tanam**. Jadi jangan dikutip sebagai fakta tentang bahan pangan ya, _hehe_.

---

## Datanya

Semua atribut dicatat **menurut persepsi responden**, termasuk soal bahan tambahan. Jadi "ada pengawet" artinya _responden menganggap_ produk itu memakai pengawet, entah dari membaca label atau dari dugaannya sendiri.

| Kelompok | Atribut | % responden yang menjawab ya |
|---|---|---|
| Karakter produk | Alami | 52,5% |
| | Asinnya pas | 56,5% |
| | Manisnya pas | 51,0% |
| | Berlemak | 48,0% |
| | Enak sekali (lawannya: rasa standar) | 48,5% |
| Bahan tambahan | Ada pewarna | 50,5% |
| | Ada pengawet | 54,5% |
| | Ada penguat rasa | 47,5% |
| Penawaran | Mahal | 45,5% |
| | Porsi besar | 52,0% |
| **Target** | **Dianggap aman** | **51,5%** |

---

## Kenalan dulu dengan _odds ratio_

Ini tabel silang antara rasa dan persepsi aman:

| | Tidak aman | Aman | _Odds_ aman | Peluang aman |
|---|---|---|---|---|
| Rasa standar | 59 | 44 | 44/59 = 0,75 | 42,7% |
| Enak sekali | 38 | 59 | 59/38 = 1,55 | 60,8% |

**_Odds_** adalah jumlah yang menjawab aman dibagi yang menjawab tidak aman. **_Odds ratio_ (OR)** adalah perbandingan dua _odds_:

![OR = (59/38) / (44/59) = 2,08](https://latex.codecogs.com/png.latex?%5Cdpi%7B150%7D%20OR%20%3D%20%5Cfrac%7B59%2F38%7D%7B44%2F59%7D%20%3D%202%7B%2C%7D08)

- **OR > 1**: atribut itu berasosiasi dengan rasa aman yang lebih tinggi.
- **OR = 1**: tidak ada bedanya.
- **OR < 1**: atribut itu berasosiasi dengan rasa aman yang lebih rendah.

> Hati-hati, _odds_ 2,08 kali **bukan** berarti peluangnya 2,08 kali. Peluangnya naik dari 42,7% ke 60,8%, alias sekitar 1,4 kali. Ini salah baca yang sering sekali terjadi.

---

## Dua cara membuat model

OR juga bisa dihitung dengan **regresi logistik**, yaitu dari `exp(koefisien)`. Ada dua cara memakainya.

```r
# Cara 1: satu per satu
glm(aman ~ enak_sekali, data = df, family = binomial)
glm(aman ~ pengawet,    data = df, family = binomial)
# ... dan seterusnya

# Cara 2: semua atribut sekaligus
model <- glm(aman ~ alami + garam_pas + gula_pas + berlemak + enak_sekali +
               mahal + porsi_besar + pewarna + pengawet + penguat_rasa,
             data = df, family = binomial)

exp(coef(model))              # odds ratio
exp(confint.default(model))   # rentang keyakinan 95%
```

Keduanya menjawab pertanyaan yang berbeda:

- **Satu per satu:** "Apakah produk berpengawet lebih jarang dianggap aman?"
- **Semua sekaligus:** "Kalau ada dua produk yang **sama** alaminya, rasanya, pewarnanya, dan penguat rasanya, apakah yang berpengawet lebih jarang dianggap aman?"

Seorang _food scientist_ butuh jawaban yang **kedua**. Saat ia mengeluarkan pengawet dari formula, atribut lainnya tidak otomatis ikut berubah.

---

## Hasilnya bertolak belakang

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post34_odds/odds-g1-satu-vs-gabungan.png)

| Atribut | OR satu per satu | p | OR gabungan | Rentang 95% | p |
|---|---|---|---|---|---|
| Alami | 8,99 | <0,001 | 10,88 | 4,10 – 28,84 | <0,001 |
| Asinnya pas | 2,45 | 0,002 | 3,92 | 1,79 – 8,59 | 0,001 |
| Manisnya pas | 3,30 | <0,001 | 3,84 | 1,79 – 8,24 | 0,001 |
| **Enak sekali** | **2,08** | **0,011** | **0,27** | **0,10 – 0,75** | **0,012** |
| **Ada pengawet** | **0,34** | **<0,001** | **0,90** | **0,40 – 2,02** | **0,798** |
| Ada pewarna | 0,24 | <0,001 | 0,31 | 0,14 – 0,67 | 0,003 |
| Ada penguat rasa | 0,32 | <0,001 | 0,38 | 0,18 – 0,82 | 0,014 |
| Berlemak | 0,51 | 0,017 | 0,54 | 0,25 – 1,13 | 0,102 |
| Mahal | 1,52 | 0,145 | 1,61 | 0,74 – 3,51 | 0,230 |
| Porsi besar | 1,12 | 0,683 | 1,38 | 0,64 – 2,96 | 0,408 |

- **"Enak sekali" berbalik arah**, dari menaikkan rasa aman (2,08) menjadi menurunkannya (0,27). Dan keduanya signifikan!
- **Pengawet tidak lagi terbukti bersalah.** Dari 0,34 yang sangat signifikan menjadi 0,90 yang tidak bisa dibedakan dari 1.
- **Pewarna dan penguat rasa tetap bermasalah**, dengan cara mana pun kita menghitungnya.

---

## Kenapa bisa begitu?

Karena atribut makanan tidak pernah datang sendirian. Coba lihat siapa saja "teman" dari kedua atribut tadi:

| | % alami | % asin pas | % manis pas | % ada pewarna | % ada penguat rasa |
|---|---|---|---|---|---|
| Rasa standar | 29,1 | 47,6 | 39,8 | 56,3 | 55,3 |
| **Enak sekali** | **77,3** | **66,0** | **62,9** | 44,3 | 39,2 |
| Tanpa pengawet | 72,5 | 57,1 | 57,1 | 28,6 | 37,4 |
| **Ada pengawet** | **35,8** | 56,0 | 45,9 | **68,8** | **56,0** |

**"Enak sekali" berteman dengan yang baik-baik.** Produk yang enak sekali di data ini jauh lebih sering alami, dan asin-manisnya lebih pas. Merekalah yang membuat orang merasa aman. "Enak sekali" cuma menumpang nama baik.

**Pengawet salah pergaulan.** Produk berpengawet lebih sering memakai pewarna dan penguat rasa, dan lebih jarang dianggap alami. Pengawet ikut tertuduh karena selalu terlihat bersama mereka.

Fenomena ini namanya **_confounding_**. Kita bisa menyaksikannya terjadi dengan memasukkan atribut ke dalam model **satu demi satu**:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post34_odds/odds-g2-jalur-or.png)

Di panel kiri, begitu "alami" ikut dihitung, OR "enak sekali" langsung jatuh dari 2,08 ke 0,64. Setelah asin dan manisnya disamakan, arahnya makin jelas. Di panel kanan, tuduhan terhadap pengawet melemah saat "alami" dan "pewarna" masuk, lalu menetap di sekitar 1.

Dalam cerita rekaan ini, penjelasan untuk "enak sekali" kira-kira begini: kalau dua produk sama alaminya dan sama pas bumbunya, tapi salah satunya **enak banget**, konsumen mulai curiga. _"Kok bisa seenak ini, ya? Pakai apa?"_

### Harga dari kesimpulan yang salah

Untuk pengawet, salah kesimpulan bisa mahal sekali. Kalau _food scientist_ kita percaya pada model satu per satu, ia akan membuang pengawet. Akibatnya umur simpan memendek dan risiko tumbuhnya mikroba naik. Sementara itu, persepsi amannya **hampir tidak bergerak**.

Ia mengorbankan keamanan yang **sungguhan** demi rasa aman yang tidak pernah datang.

---

## Dari _odds ratio_ ke papan formula

Banyak analisis berhenti di tabel OR. Padahal _food scientist_ tidak meramu "atribut". Ia meramu **satu formula utuh**. Dan model gabungan bisa menghitung peluang dianggap aman untuk kombinasi atribut apa pun.

### Kombinasi apa yang paling dianggap aman?

Ada tujuh hal yang bisa dimainkan: alami, asinnya pas, manisnya pas, enak sekali, pewarna, penguat rasa, dan pengawet. Semuanya ya atau tidak, jadi ada **128 kombinasi**. Untuk setiap kombinasi, saya hitung peluangnya dianggap aman, dirata-rata atas profil lemak, harga, dan porsi di data.

Ini delapan yang teratas dan delapan yang terbawah:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post34_odds/odds-g3-peluang-aman.png)

Cara bacanya: setiap baris adalah satu formula. Bulatan gelap berarti atribut itu ada, bulatan kosong berarti tidak.

**Kombinasi dengan peluang aman tertinggi (94,4–98,5%):**

- **Semuanya alami dan asinnya pas**, dan tujuh dari delapan juga manisnya pas. Selanjutnya ketiga hal ini saya sebut **"modal"**.
- Tujuh dari delapan **rasanya standar**. Hanya satu yang enak sekali (peringkat 7), dan formula itu bersih dari ketiga bahan tambahan.
- Boleh ada pewarna **atau** penguat rasa, tapi **tidak ada yang memakai keduanya sekaligus**.

**Kombinasi dengan peluang aman terendah (1,3–4,8%):**

- **Tidak ada yang alami, dan tidak ada yang asinnya pas.** Hanya satu yang manisnya pas.
- **Semuanya** memakai pewarna, penguat rasa, atau keduanya.
- Tujuh dari delapan justru **enak sekali**. Rasa enak tanpa modal lain tidak menolong, malah mengundang curiga.

Lalu pengawet? Ia muncul di tiga dari delapan formula teratas dan lima dari delapan formula terbawah. Tapi coba bandingkan peringkat 1 dan 2: formulanya sama persis, bedanya hanya pengawet, dan peluangnya **98,5% vs 98,3%**. Di dasar tabel juga begitu, 1,4% vs 1,3%. Menambahkan pengawet nyaris tidak mengubah apa pun.

Pola besarnya juga terlihat di data mentah, tanpa model. Dari 39 produk yang alami, asinnya pas, **dan** manisnya pas, 35 dianggap aman (90%). Dari 26 produk yang tidak punya satu pun, hanya 3 (12%).

> Jangan membaca peringkat 1 sampai 8 sebagai juara 1 sampai 8. Rentangnya saling bertumpuk. Yang meyakinkan adalah jarak **antara** kelompok atas dan bawah, bukan urutan di dalamnya.

### Kalau produknya wajib memakai pengawet

Sekarang kita beri satu syarat dari dunia nyata: produknya **harus memakai pengawet**, karena butuh umur simpan panjang. Pilihannya tinggal 64 formula. Beberapa yang menarik:

| Formula | Rasa | Alami | Asin pas | Manis pas | Pewarna | Penguat rasa | Peluang aman | Rentang 95% |
|---|---|---|---|---|---|---|---|---|
| **A. Sederhana tapi jujur** | standar | ✓ | ✓ | ✓ | – | – | **98,3%** | 92,8 – 99,6% |
| **B. A, tapi enak sekali** | enak sekali | ✓ | ✓ | ✓ | – | – | 94,1% | 83,3 – 97,9% |
| **C. Asinnya belum pas** | standar | ✓ | – | ✓ | – | – | 93,7% | 79,9 – 98,2% |
| **D. Tidak terkesan alami** | standar | – | ✓ | ✓ | – | – | 84,5% | 64,2 – 94,1% |
| **E. B plus pewarna & penguat rasa** | enak sekali | ✓ | ✓ | ✓ | ✓ | ✓ | 66,2% | 42,6 – 83,5% |
| **F. Mengandalkan rasa saja** | enak sekali | – | – | – | ✓ | ✓ | **1,3%** | 0,3 – 5,6% |

Apa yang bisa dibawa ke dapur R&D?

#### 1. Rasanya tidak harus juara

Formula A rasanya **standar saja**. Tapi karena terkesan alami serta asin dan manisnya pas, ia menjadi formula berpengawet dengan peluang tertinggi. Sebaliknya, formula F yang enak sekali tapi tidak punya ketiga modal nyaris tidak dipercaya siapa pun. Ia bahkan menempati peringkat paling buncit, ke-128 dari 128.

Ini kabar baik untuk R&D: energi yang biasanya habis untuk mengejar skor rasa tertinggi bisa dialihkan ke takaran garam, gula, dan pilihan bahan.

Tentu saja **aman bukan satu-satunya tujuan**. Orang membeli ulang karena enak. Kalau B jauh lebih disukai daripada A, selisih 4 poin rasa aman mungkin harga yang pantas dibayar.

#### 2. Kekurangan bisa ditukar

Di regresi logistik, OR antaratribut tinggal **dikalikan**. Jadi model ini bisa dipakai sebagai "kurs tukar":

| Kalau formula terpaksa... | OR | Ditebus dengan... | OR | Hasil kali |
|---|---|---|---|---|
| Enak sekali | 0,27 | Asinnya dibuat pas | 3,92 | 1,07 |
| Memakai pewarna | 0,31 | Manisnya dibuat pas | 3,84 | 1,18 |
| Memakai penguat rasa | 0,38 | Asinnya dibuat pas | 3,92 | 1,50 |

Hasil kali di sekitar 1 atau lebih berarti kerugiannya kurang lebih tertutup. Misalnya, kalau pewarna tidak bisa dihindari karena warna produk pudar saat dipanaskan, _food scientist_ tahu apa yang harus dibenahi sebagai gantinya.

#### 3. Ada urutan perbaikan

Misalkan produk yang ada sekarang adalah formula F. Apa yang dibenahi lebih dulu? Saya minta model memilih langkah dengan kenaikan terbesar di setiap tahap:

| Langkah | Perbaikan | Peluang aman |
|---|---|---|
| 0 | Formula F | 1,3% |
| 1 | Dibuat lebih alami | 12,4% |
| 2 | Asinnya dibuat pas | 34,8% |
| 3 | Manisnya dibuat pas | 66,2% |
| 4 | Rasa cukup standar | 87,4% |
| 5 | Pewarna dihilangkan | 95,7% |
| 6 | Penguat rasa dihilangkan | 98,3% |

Dua hal menarik di sini. Langkah pertama hanya menghasilkan 12,4%, jadi **menempelkan kesan "alami" saja tidak cukup**. Dan dua langkah terakhir hanya menambah sekitar 11 poin. Kalau biaya reformulasinya mahal, berhenti di langkah 4 bisa jadi keputusan yang masuk akal.

#### 4. Pakai batas bawah, bukan angka tengah

Misalkan target perusahaan: **minimal 80% konsumen merasa aman**. Dari 64 formula berpengawet, ada **16** yang angka tengahnya lolos. Tapi kalau kita minta **batas bawah** rentang 95%-nya juga di atas 80%, yang tersisa hanya **5**, dan kelimanya alami. Lima inilah yang layak dibuatkan prototipe lebih dulu.

---

## Seberapa akurat modelnya?

Sebelum papan formula tadi dibawa ke rapat, pasti ada yang bertanya: _"Modelnya akurat nggak?"_

Cara mengeceknya: model menebak setiap responden, "aman" kalau peluangnya minimal 50%, lalu tebakannya dicocokkan dengan jawaban asli. Supaya adil, model harus diuji pada orang yang **tidak ikut melatihnya**. Saya memakai **validasi silang** (_10-fold cross validation_): data dibagi 10, model dilatih di 9 bagian, diuji di bagian sisanya, lalu bergantian.

| Ukuran | Artinya | Data sendiri | Validasi silang |
|---|---|---|---|
| **Akurasi** | Tebakan yang benar | 77,5% | **74,8%** |
| Sensitivitas | Dari yang menjawab aman, yang tertebak | 76,7% | 74,5% |
| Spesifisitas | Dari yang menjawab tidak aman, yang tertebak | 78,4% | 75,2% |
| AUC | Kemampuan mengurutkan (0,5 = asal tebak, 1 = sempurna) | 0,87 | 0,83 |

Yang dilaporkan sebaiknya kolom **validasi silang**. Kolom "data sendiri" selalu terlalu optimis, seperti murid yang diuji dengan soal latihannya sendiri.

Apakah 74,8% itu bagus? Bandingkan dengan patokannya. Kalau kita asal menebak "aman" untuk semua orang, kita sudah benar 51,5%. Jadi model ini menambah sekitar 23 poin. **Berguna, tapi masih salah untuk 1 dari 4 orang.**

### Model lebih bisa dipercaya saat ia yakin

Bayangkan prakiraan cuaca di HP Anda.

- Kalau tertulis **"peluang hujan 90%"**, Anda langsung membawa payung.
- Kalau tertulis **"peluang hujan 10%"**, payungnya ditinggal di rumah.
- Kalau tertulis **"peluang hujan 50%"**? Anda melihat ke langit, lalu tetap bingung. Prakiraannya tidak salah, tapi juga **tidak membantu**.

Model kita bekerja persis seperti itu. Ia tidak hanya menjawab "aman" atau "tidak aman", tapi juga memberi tahu **seberapa yakin** ia. Jadi pertanyaannya: saat ia yakin, apakah ia memang benar?

Mari kita cek. Ke-200 responden saya kelompokkan menurut ucapan model, lalu saya bandingkan dengan jawaban asli mereka:

| Kata model, peluang amannya... | Ibarat prakiraan cuaca | Jumlah orang | Tebakan model yang benar |
|---|---|---|---|
| 0–20% | "Hampir pasti cerah" | 52 | **43 orang (83%)** |
| 20–40% | "Sepertinya cerah" | 34 | 22 orang (65%) |
| **40–60%** | **"Entahlah"** | 26 | **11 orang (42%)** |
| 60–80% | "Sepertinya hujan" | 29 | 19 orang (66%) |
| 80–100% | "Hampir pasti hujan" | 59 | **54 orang (92%)** |

Polanya mudah dilihat:

- **Saat model yakin** (baris paling atas dan paling bawah), tebakannya benar untuk 97 dari 111 orang, atau **hampir 9 dari 10**.
- **Saat model ragu** (baris tengah), tebakannya tidak lebih baik daripada **melempar koin**.

Jadi, kalau sebuah formula mendapat angka 55%, jangan dibaca _"lebih banyak yang percaya daripada yang tidak"_. Bacalah: **"model tidak tahu"**. Formula seperti ini perlu ditanyakan langsung ke konsumen, bukan ke model.

#### Apakah angkanya bisa dipegang?

Ada satu hal lagi yang membuat prakiraan cuaca layak dipercaya. Dari semua hari yang diberi label "peluang hujan 90%", seharusnya memang **sekitar 9 dari 10** yang benar-benar hujan. Kalau ternyata hanya 5 dari 10, angka 90% itu cuma gertakan.

Pengecekan ini namanya **kalibrasi**, dan inilah hasilnya untuk model kita:

![](https://raw.githubusercontent.com/ikanx101/ikanx101.github.io/master/_posts/market_analisis/post34_odds/odds-g4-kalibrasi.png)

Cara bacanya sederhana: **semakin dekat titik ke garis putus-putus, semakin jujur angka modelnya.** Garis tegak di tiap titik menunjukkan ketidakpastiannya.

Lihat titik paling kanan. Model memberi mereka peluang rata-rata 91%, dan kenyataannya 54 dari 59 orang (92%) memang menjawab aman. Nyaris tepat. Titik di tengah paling jauh dari garis: model bilang 50%, kenyataannya 35%. Tapi isinya hanya 26 orang, jadi selisih itu masih mungkin kebetulan.

### Akurat belum tentu benar alasannya

Ini jebakan yang paling jarang dibahas. Lihat akurasi validasi silang dari beberapa model berikut:

| Model | Akurasi |
|---|---|
| Semua atribut | 74,8% |
| Semua atribut, **tanpa** "enak sekali" | 74,9% |
| **Hanya** "alami" | 75,0% |
| Hanya "ada pengawet" | 63% |
| Hanya "enak sekali" | 59% |

Model dengan satu atribut saja ("alami") sama akuratnya dengan model lengkap! Kalau tujuannya cuma **menebak** siapa yang merasa aman, satu pertanyaan sudah cukup.

Tapi _food scientist_ tidak sedang menebak. Ia ingin tahu **apa yang terjadi kalau formulanya diubah**, dan model satu atribut tidak bisa menjawab itu. Perhatikan juga bahwa model "hanya pengawet" lebih akurat daripada asal tebak (63% vs 51,5%), padahal kesimpulannya soal pengawet **keliru**.

> Akurasi menilai apakah **tebakannya** benar. Akurasi **tidak** menilai apakah OR-nya benar, apalagi sebab-akibatnya.

---

## Kapan berpegang teguh, kapan cukup sebagai indikasi?

Karena datanya rekaan, saya bisa mengulang survei yang sama 1.000 kali dan melihat kesimpulan mana yang **selalu muncul** dan mana yang datang-pergi:

| Atribut | OR sebenarnya | Arahnya benar | Signifikan |
|---|---|---|---|
| Alami | 8,17 | 100% | 99,6% |
| Ada penguat rasa | 0,30 | 100% | 89,9% |
| Asinnya pas | 3,32 | 99,9% | 89,1% |
| Manisnya pas | 3,32 | 99,9% | 86,5% |
| Ada pewarna | 0,37 | 99,6% | 75,0% |
| Enak sekali | 0,30 | 99,6% | 70,6% |
| **Berlemak** | 0,67 | 86,3% | **21,4%** |

Polanya jelas: untuk efek yang besar, **arahnya** hampir selalu benar walau p-value-nya kadang meleset. Untuk efek kecil seperti lemak, 200 responden gagal mendeteksinya di hampir 4 dari 5 survei.

Di dunia nyata kita tidak punya 1.000 survei. Tapi kita bisa memakai daftar periksa ini:

| Yang diperiksa | Boleh dipegang teguh | Cukup sebagai indikasi |
|---|---|---|
| **Rentang 95% OR** | Seluruhnya jauh dari angka 1 | Melewati atau nyaris menyentuh 1 |
| **Kestabilan** | Arahnya tetap saat atribut lain ditambah atau dikurangi | Berubah-ubah tergantung isi model |
| **Data pendukung** | Kombinasinya dimiliki banyak responden | n = 0 atau hanya segelintir |
| **Peluang prediksi** | Di atas 80% atau di bawah 20%, dan kalibrasinya baik | Di sekitar 40–60% |
| **Akurasi validasi silang** | Jelas di atas tebakan asal, tidak jauh dari akurasi data sendiri | Mirip tebakan asal, atau anjlok saat divalidasi |
| **Bukti lain** | Sejalan dengan riset lain atau eksperimen | Baru muncul di satu survei ini |
| **Akibat kalau salah** | Murah dan mudah dibatalkan | Mahal, permanen, atau menyangkut keselamatan |

Baris terakhir sering terlupakan. Bukti yang sama bisa cukup untuk membuat **prototipe**, tapi belum cukup untuk mengganti **lini produksi**.

Kalau diterapkan ke kasus kita:

**Boleh dipegang teguh:**
- Produk yang terkesan **alami**, **asinnya pas**, dan **manisnya pas** lebih dianggap aman. Rentangnya jauh dari 1 dan arahnya konsisten.
- **Pewarna** dan **penguat rasa** berasosiasi dengan rasa aman yang lebih rendah, dengan cara analisis mana pun.
- Yang dipegang adalah **arahnya**, bukan besarnya. OR "alami" bisa 4, bisa juga 29.

**Cukup sebagai indikasi:**
- **"Enak sekali" menurunkan rasa aman.** Signifikan, tapi arahnya bergantung pada atribut apa saja yang masuk model. Perlu dikonfirmasi sebelum R&D sengaja menahan rasa.
- **Pengawet tidak berpengaruh.** Rentangnya 0,40 sampai 2,02, jadi efek sedang ke arah mana pun masih mungkin. _Tidak terbukti berpengaruh_ berbeda dengan _terbukti tidak berpengaruh_. Yang bisa dikatakan: survei ini **bukan alasan yang cukup** untuk membuang pengawet.
- **Lemak, harga, dan porsi.** Buktinya belum cukup ke arah mana pun.
- **Urutan di dalam delapan formula teraman.** Selisihnya hanya beberapa poin dan rentangnya bertumpuk.
- **Angka 98,3% untuk formula A.** Tidak ada satu pun dari 200 responden yang menilai produk persis seperti itu (n = 0). Angka itu **ekstrapolasi**, dengan asumsi efek setiap atribut sama di semua kombinasi (tidak ada bukti dilanggar, uji interaksi dengan rasa p = 0,70). Dari 7 produk di data yang rasanya standar, alami, dan asin-manisnya pas, dengan bahan tambahan apa pun, ketujuhnya memang dianggap aman. Menjanjikan, tapi tetap perlu diuji lewat _concept test_ atau eksperimen.

**Jangan dipakai sama sekali** untuk menyimpulkan keamanan pangan yang sebenarnya, atau untuk konsumen dan kategori produk yang tidak terwakili di survei.

---

## Sebelum formulanya diproduksi

Masih ada beberapa batasan yang tidak bisa diselesaikan oleh model seakurat apa pun.

**"Alami" bukan bahan yang bisa ditimbang.** Itu kesan konsumen. Survei ini tidak menjelaskan apa yang membentuknya: daftar bahan yang pendek, warna, kemasan, atau hal lain. Itu perlu riset lanjutan.

**Asosiasi belum tentu sebab-akibat.** Bisa jadi arahnya terbalik: orang yang sudah percaya pada suatu produk lalu menganggapnya lebih alami. Atribut yang tidak ditanyakan, seperti reputasi merek, juga tidak bisa disamakan oleh model.

**Sampelnya pas-pasan.** Aturan praktisnya sekitar 10 kejadian per parameter. Di sini ada 97 jawaban "tidak aman" untuk 10 parameter. Itulah kenapa rentang OR-nya lebar-lebar.

**Dan yang terpenting: _dianggap_ aman tidak sama dengan _aman_.** Keamanan pangan ditentukan oleh uji laboratorium, proses produksi, dan regulasi, bukan oleh survei. Model ini berguna untuk produk yang **memang sudah aman**, supaya konsumen juga merasakannya. Dan kalau produk memakai bahan tambahan, jawabannya adalah menjelaskannya dengan jujur, bukan menyembunyikannya dari label.

Data dan skrip R-nya bisa diunduh di [folder GitHub tulisan ini](https://github.com/ikanx101/ikanx101.github.io/tree/master/_posts/market_analisis/post34_odds).

---

## Epilog

Ada empat hal yang saya bawa pulang dari latihan ini:

**Pertama**, analisis satu per satu cocok untuk **mendeskripsikan** produk yang sudah ada di pasar. Untuk **memutuskan** apa yang diubah di formula, pakailah model yang memperhitungkan semua atribut sekaligus.

**Kedua**, tabel OR adalah awal, bukan akhir. Setelah diubah menjadi papan formula, ia bisa menjawab pertanyaan yang benar-benar diajukan R&D: kombinasi mana yang paling dipercaya, formula mana yang dicoba dulu, apa yang bisa ditukar, dan kapan boleh berhenti.

**Ketiga**, "modelnya akurat" bukan akhir dari pembicaraan. Pegang **arah** dari efek yang besar dan stabil. Perlakukan angka persisnya, efek yang kecil, dan formula yang belum pernah ada sebagai indikasi untuk diuji.

**Keempat**, produk yang dipercaya tidak harus yang paling enak. Di data rekaan ini, yang menang adalah yang **sederhana dan pas**.

Jadi, kalau di rapat berikutnya ada yang bilang _"buang saja pengawetnya, konsumen tidak suka"_, coba ajukan satu pertanyaan sederhana:

> _"Yang tidak mereka suka itu pengawetnya, atau teman-temannya?"_

---

`if you find this article helpful, support this blog by clicking the ads.`
