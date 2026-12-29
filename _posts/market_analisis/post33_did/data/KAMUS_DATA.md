# Kamus Data — Studi DID 3 Campaign Digital Sejuk

> **Semua data fiktif**, dibangkitkan oleh `../scripts/01_bangkitkan_data.R` (seed 2027).
> Merek Sejuk (PT Kira-Kira Makmur), Oranyo, Jusbro, nama outlet, dan nama kabupaten/kota tidak nyata.

## Linimasa studi

| Waktu | Kejadian |
|---|---|
| Jan 2024 – Des 2026 | Riwayat sell-out 36 bulan (data yang tersedia saat merancang studi) |
| Des 2026 | Cek kualitas data → pemadanan wilayah → 5 blok × 4 wilayah → pengacakan dalam blok |
| Mei 2027 | Survei gelombang 1 (baseline) |
| Jun – Agu 2027 | Ketiga campaign digital berjalan serentak |
| akhir Agu 2027 | Survei gelombang 2 (endline) |
| Sep – Okt 2027 | Pengamatan pasca-campaign (apakah efek bertahan?) |

Catatan kalender: Ramadan 2027 jatuh sekitar 8 Feb–9 Mar, jadi campaign sengaja dijalankan di luar periode itu. Musim kemarau (Jul–Okt) menaikkan penjualan minuman buah di **semua** wilayah. Inilah tren bersama yang dihilangkan oleh DID.

---

## 1. `wilayah.csv` — 40 kandidat kabupaten/kota (1 baris = 1 wilayah)

| Kolom | Arti |
|---|---|
| `kode_wilayah`, `nama_wilayah`, `tipe`, `pulau` | Identitas wilayah |
| `populasi_ribu`, `persen_urban`, `penetrasi_internet`, `persen_ses_ab`, `usia_median`, `persen_pengguna_medsos`, `persen_muslim` | Profil demografi dan digital |
| `tumbuh_tahunan_sellout` | Kemiringan tren log nilai sell-out 2024–2026 (≈ % pertumbuhan per tahun) |
| `nilai_2026_juta`, `sellout_per_kapita_2026` | Besaran sell-out 2026 |
| `lonjakan_max` | Lonjakan bulanan terbesar, relatif terhadap rata-rata semua wilayah di bulan yang sama |
| `perubahan_outlet` | Rasio jumlah outlet aktif maksimum ÷ minimum per bulan |
| `lolos_cek_data` | `FALSE` jika lonjakan ≥ 0,40 atau perubahan outlet ≥ 1,35 |
| `blok`, `kelompok` | Hasil pemadanan dan pengacakan (kosong = tidak dipakai di studi) |
| `terpilih_studi` | `TRUE` untuk 20 wilayah studi |

**Jebakan yang sengaja ditanam:** KW07 (gonta-ganti distributor, toko tradisional kosong Jul–Agu 2025) dan KW22 (ekspansi outlet modern Jan 2026). Keduanya harus gugur di tahap cek kualitas data.

## 2. `rencana_campaign.csv` — 4 baris

| Kelompok | Campaign | Mekanisme | Anggaran/wilayah |
|---|---|---|---|
| Campaign A | Sejuk Segarnya Nyata | Video pendek kreator lokal, ajakan mencoba | Rp 10 jt |
| Campaign B | Sejuk Hemat Belanja | Voucher & gratis ongkir e-commerce, kemasan besar | Rp 7,5 jt |
| Campaign C | Cerita Buah Sejuk | Konten edukasi (brand awareness) | Rp 5 jt |
| Kontrol | — | Hanya aktivitas rutin | Rp 0 |

## 3. `sellout_bulanan.csv.gz` (terkompresi; `read.csv()` bisa langsung membacanya) — 1 baris = 1 outlet × 1 SKU × 1 bulan (Jan 2024 – Okt 2027)

| Kolom | Arti |
|---|---|
| `bulan` | Format `YYYY-MM` |
| `kode_wilayah` | Penghubung ke `wilayah.csv` |
| `kode_outlet`, `nama_outlet`, `tipe_outlet` | `Tradisional`, `Modern`, atau `Online` (Official Store, dicatat menurut alamat kirim) |
| `kategori`, `kode_sku`, `nama_sku` | 7 SKU dalam 3 kategori: Serbuk, Siap Minum, Sirup |
| `harga_rp` | Harga per unit (naik 5% mulai Jan 2026) |
| `qty_unit`, `nilai_rp` | Unit terjual dan nilai sell-out |

Dinamika yang realistis: outlet bisa buka di tengah periode atau tutup, varian baru **SJ-M25 (Mangga)** baru diluncurkan Jul 2025, e-commerce tumbuh sekitar 15% per tahun, dan ada efek Ramadan serta musim.

## 4. `survei_konsumen.csv` — 4.800 responden (20 wilayah × 120 × 2 gelombang)

Desain *repeated cross-section*: responden W1 dan W2 adalah orang yang **berbeda**. Kuota jenis kelamin dan usia identik di setiap wilayah dan gelombang, dan metodenya sama (tatap muka CLT).
**Kriteria responden:** usia 18–45 tahun, pengguna kategori minuman buah, aktif di media sosial. Responden **tidak** disaring berdasarkan apakah mereka melihat iklan.

| Kolom | Arti |
|---|---|
| `id_responden`, `gelombang`, `tanggal_wawancara`, `kode_wilayah`, `nama_wilayah`, `metode` | Identitas |
| `jenis_kelamin`, `usia`, `kelompok_usia`, `ses`, `jam_medsos_per_hari` | Profil |
| `kenal_sejuk_dibantu` | 1 = kenal Sejuk ketika ditunjukkan (*aided awareness*) |
| `top_of_mind` | Merek pertama yang disebut spontan |
| `beli_sejuk_3bln` | 1 = membeli Sejuk dalam 3 bulan terakhir |
| `pembeli_baru_sejuk` | 1 = pertama kali membeli Sejuk dalam 3 bulan terakhir (hanya untuk pembeli) |
| `frek_beli_kategori_sebulan`, `frek_beli_sejuk_sebulan` | Frekuensi beli per bulan |
| `merek_paling_sering` | Merek yang paling sering dibeli (*BUMO*) |
| `kanal_beli_sejuk`, `kemasan_sejuk` | Kanal dan kemasan utama (hanya untuk pembeli Sejuk) |
| `ingat_iklan_A/B/C` | 1 = mengaku pernah melihat materi iklan (*aided recall*, ditanyakan di kedua gelombang) |
| `ingat_iklan_palsu` | 1 = mengaku pernah melihat iklan yang **tidak pernah tayang** (pengukur ingatan palsu) |

---

## 5. Kunci jawaban (efek yang sebenarnya ditanam)

Jangan dibuka sebelum analisis selesai. Gunakan hanya untuk mengecek apakah metode berhasil menemukan kembali efek ini.

- `kunci_jawaban_sellout_total.csv`: efek pada nilai sell-out (selama vs pasca campaign)
- `kunci_jawaban_sellout_rinci.csv`: efek per tipe outlet × kemasan besar/kecil
- `kunci_jawaban_survei.csv`: efek ITT pada awareness, pembelian, dan porsi pembelian online
