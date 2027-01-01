# Catatan Simulasi — Dua Sisi: Investor vs Franchisor

**Disusun**: 31 Desember 2026 (23:20 WIB)
**Skrip**: `simulasi_dua_sisi.R` · keluaran di `output/d_*.csv`, `g6`–`g8`
**Lanjutan dari**: `CATATAN_RISET.md` (tarif resmi) & `CATATAN_SIMULASI.md` (sisi investor)

## Pertanyaan yang dijawab

1. Apakah ada kondisi di mana **investor** (pemilik gerai) **selalu untung**?
2. Apakah ada kondisi di mana **franchisor** (Alfamart/Indomaret, pemegang royalti) **selalu untung**?

## Dua model laba (juta rupiah per bulan, per gerai)

```
INVESTOR   : laba = margin kotor × omzet − biaya tetap − royalti(omzet)
FRANCHISOR : laba = royalti(omzet) + franchise fee ÷ 60 + margin distribusi × omzet − biaya layanan
```

| Besaran | Angka | Status |
|---|---|---|
| Royalti Alfamart (bertingkat) | 0/1/2/3/4% per lapisan | **resmi** — waralaba.alfamart.co.id |
| Royalti Indomaret | 0 (s.d. 175) / 2 / 3 / 4% | belum resmi |
| Franchise fee Alfamart | Rp45 jt / 5 th → **0,75 jt/bln** | resmi |
| Franchise fee Indomaret | Rp36 jt / 5 th → **0,60 jt/bln** | sumber sekunder |
| Margin kotor gerai | **12–18%** | asumsi |
| Biaya tetap gerai | **25–55 jt/bln** | asumsi |
| Margin distribusi barang ke gerai | **2–5%** | asumsi (tidak publik) |
| Biaya layanan per gerai | **0,3–0,8 jt/bln** | asumsi |

## Hasil

| Ambang | Omzet (jt/bln) |
|---|---:|
| **Franchisor selalu untung — Alfamart** | **≥ 2,5** |
| Franchisor selalu untung — Indomaret | ≥ 10 |
| **Investor selalu untung** | **≥ 595** |
| Investor selalu balik modal ≤ 5 th | ≥ 665 |
| Investor menyalip franchisor (laba bulanan) | 620 |
| Zona asimetri: franchisor untung, investor rugi | **5 – 135** |
| Zona keduanya untung | 595 + |

### Dua sisi pada beberapa omzet (Alfamart, jt/bln)

| Omzet | Investor terburuk | Investor tengah | Investor terbaik | Franchisor terburuk | Franchisor tengah | Franchisor terbaik |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | −43,0 | −25,0 | −7,0 | 2,0 | 3,2 | 5,4 |
| 150 | −37,0 | −17,5 | +2,0 | 3,0 | 4,8 | 8,0 |
| 250 | −27,2 | −4,8 | +17,8 | 7,2 | 10,0 | 15,2 |
| 300 | −23,2 | +0,8 | +24,8 | 10,2 | 13,5 | 19,7 |
| 400 | −15,2 | +11,8 | +38,8 | 16,2 | 20,5 | 28,7 |
| 600 | +0,8 | +33,8 | +66,8 | 28,2 | 34,5 | 46,7 |

Franchisor selalu untung **bahkan di skenario terburuknya** pada semua omzet di tabel.

### Monte Carlo — 10.000 skenario

Omzet ~ lognormal (median 250 jt) · margin 12–18% · biaya tetap 25–55 jt · distribusi 2–5% · layanan 0,3–0,8 jt.

| Peristiwa | Peluang |
|---|---:|
| Franchisor untung | **100%** |
| Investor untung | 38,6% |
| Keduanya untung | 38,6% |
| **Investor rugi, franchisor untung** | **61,4%** |
| Investor untung, franchisor rugi | 0% |

Laba median: investor **−4,1 jt/bln**, franchisor **+11,3 jt/bln**.

## Tiga hal yang perlu diingat

1. **Franchisor tidak menanggung risiko volume.** Pendapatannya berbasis *penjualan* (royalti + margin barang), bukan laba gerai. Jadi bisa untung ketika gerainya rugi.
2. **Risikonya berbeda bentuk**: bukan rugi bulanan, melainkan **gerai tutup** (piutang, kehilangan arus kas berikutnya) — tidak dimodelkan di sini.
3. **Semua angka selain royalti & franchise fee adalah asumsi.** Tidak ada P&L per gerai yang diterbitkan Alfamart/Indomaret.
