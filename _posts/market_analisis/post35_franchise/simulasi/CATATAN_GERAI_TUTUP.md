# Catatan Simulasi — Franchisor ketika Gerai Tutup

**Disusun**: 1 Januari 2027 (07:10 WIB)
**Skrip**: `simulasi_gerai_tutup.R` · keluaran `output/gt_*.csv`, `g9`–`g11`
**Lanjutan dari**: `CATATAN_DUA_SISI.md` (dua sisi) · `CATATAN_RISET.md` (tarif resmi)

## Pertanyaan yang dijawab

> "Apa yang terjadi kepada franchisor saat beberapa gerai menjadi tutup — apakah
> dia akan mengalami kerugian, atau tetap selalu untung?"

## Yang ditambahkan: beban tetap jaringan

Model dua sisi hanya menghitung **per gerai** (royalti + franchise fee ÷ 60 + margin
distribusi − biaya layanan). Karena tiap gerai selalu menyumbang positif, model itu
membuat franchisor **tidak pernah rugi** — berapa pun gerai yang tutup.

Kenyataannya franchisor punya **beban tetap jaringan** — kantor pusat, gudang,
sistem, gaji manajemen — yang **tidak ikut mengecil** ketika gerai tutup.

```
kontribusi gerai = royalti(omzet) + franchise fee ÷ 60 + margin distribusi × omzet − biaya layanan
laba jaringan    = Σ (gerai yang masih buka) − beban tetap jaringan
```

| Besaran | Nilai | Status |
|---|---:|---|
| Jaringan dasar | 100 gerai | ilustrasi (skala linier) |
| Omzet per gerai | ~ lognormal, median 250 jt | asumsi (sama dengan MC dua sisi) |
| Kontribusi rata-rata/gerai | **10,2 jt/bln** | turunan |
| Kontribusi bruto jaringan (K₀) | **1.017 jt/bln** | turunan |
| Beban tetap jaringan | 25% · 50% · 75% dari K₀ | **asumsi** (= 2,6 / 5,1 / 7,7 jt per gerai) |
| Royalti Alfamart | 0/1/2/3/4% bertingkat | **resmi** |
| Franchise fee | Rp45 jt / 5 th = 0,75 jt/bln | **resmi** |

## Hasil

### 1 · Tanpa beban tetap jaringan → franchisor tidak pernah rugi

Kontribusi tiap gerai positif di semua tingkat omzet (gerai di bawah Rp150 jt membayar
royalti 0% tetapi tetap menyetor franchise fee + margin barang). Jadi tutup 1 gerai
atau 50 gerai — laba turun, tetapi **tidak pernah negatif**.

### 2 · Dengan beban tetap jaringan → ada ambang

Ambang = persen gerai tutup sampai **laba bulanan jaringan < 0**:

| Beban tetap jaringan | Acak | Terlemah dulu | Terkuat dulu |
|---:|---:|---:|---:|
| 25% K₀ | > 60% | > 60% | 60% |
| 50% K₀ | **55%** | > 60% | **30%** |
| 75% K₀ | **30%** | 45% | **15%** |

- **Urutan tutup penting.** Kalau yang tutup lebih dulu adalah gerai kecil (terlemah),
  franchisor nyaris tidak terasa — kontribusinya kecil. Kalau gerai besar yang tutup
  dulu, ambangnya turun separuh.
- Pada beban tetap 50% (setara kontribusi 50 gerai), franchisor baru rugi setelah
  **lebih dari separuh** gerainya tutup.

### 3 · Laba bulanan setelah gerai tutup (beban tetap 50%)

| Gerai tutup | Acak | Terlemah dulu | Terkuat dulu |
|---:|---:|---:|---:|
| 0% | 509 | 509 | 509 |
| 10% | 408 | 465 | 285 |
| 20% | 307 | 412 | 131 |
| 30% | 203 | 353 | **−6** |
| 50% | 2 | 208 | −208 |
| 60% | −104 | 114 | −287 |

*(juta rupiah per bulan, jaringan 100 gerai)*

### 4 · Biaya sekali kejadian — ini yang lebih terasa

Setiap gerai yang tutup membawa biaya **sekali** (asumsi):

| Komponen | Rp per gerai |
|---|---:|
| Piutang macet (10% omzet bulanan) | 24,4 jt |
| Biaya rekrutmen mitra pengganti | 10,0 jt |
| Kontribusi hilang selama jeda (4 bulan) | 40,7 jt |
| **Total** | **± 75 jt** |

Total biaya kejadian, dibandingkan laba bulanan jaringan (beban tetap 50%):

| Gerai tutup | Acak | Terlemah dulu | Terkuat dulu |
|---:|---:|---:|---:|
| 10% (10 gerai) | 697 jt → **1,4 bln** | 413 jt → 0,8 bln | 1.423 jt → **2,8 bln** |
| 20% (20 gerai) | 1.431 jt → **2,8 bln** | 889 jt → 1,7 bln | 2.467 jt → **4,8 bln** |
| 30% (30 gerai) | 2.236 jt → **4,4 bln** | 1.399 jt → 2,8 bln | 3.413 jt → **6,7 bln** |

→ **Laba bulanan masih positif, tetapi satu bulan kejadian bisa menghapus laba 1–7 bulan.**

### 5 · Monte Carlo — 5.000 jaringan

c (porsi tutup) ~ Uniform(0, 30%) · f ~ Uniform(25%, 75%) · tipe acak/terlemah/terkuat ·
piutang 2–10% · rekrutmen 5–15 jt · jeda 0–6 bulan.

| Peristiwa | Peluang |
|---|---:|
| Franchisor rugi (laba bulanan < 0) sesudah gerai tutup | **5,5%** |
| Franchisor rugi sebelum ada gerai tutup | 0% |
| **Rugi di bulan kejadian** (setelah biaya sekali) | **68,2%** |
| Median laba bulanan sesudah tutup | 373 jt |
| Median biaya sekali kejadian | 732 jt |

## Jawaban singkat

1. **Tidak otomatis rugi.** Dengan perhitungan per gerai, franchisor selalu untung; yang
   membuatnya bisa rugi adalah **beban tetap jaringan** yang tidak ikut mengecil.
2. **Ambangnya tinggi:** baru rugi bila gerai yang tutup melebihi **15–60%** (tergantung
   besar beban tetap dan gerai mana yang tutup lebih dulu).
3. **Yang paling terasa justru biaya sekali kejadian** — piutang macet, rekrutmen mitra,
   dan bulan-bulan kosong selama jeda: **68% peluang rugi di bulan itu**, walau laba
   bulanan normalnya masih positif dan mediannya 373 jt.

## Tiga catatan

1. **Beban tetap jaringan, piutang macet, biaya rekrutmen, jeda = asumsi** — tidak ada
   angka publik. Hasil harus dibaca "kalau …", bukan ramalan.
2. **Tutup gerai tidak saling bebas di dunia nyata.** Di sini setiap gerai "diundi" sendiri
   sesuai porsi c. Bila penutupan terkorelasi (krisis, perang harga), satu peristiwa bisa
   menutup banyak gerai sekaligus → angkanya lebih buruk dari ini.
3. **Skala linier:** jaringan 100 gerai dipakai sebagai ilustrasi. Untuk jaringan
   ribuan gerai, ambang **persennya** sama; angka rupiahnya dikalikan.
