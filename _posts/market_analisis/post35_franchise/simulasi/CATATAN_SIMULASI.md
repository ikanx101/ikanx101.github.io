# Catatan Simulasi — Investor Waralaba Minimarket

**Disusun**: 31 Desember 2026
**Berkas**: `simulasi_franchise.R` → `output/` (5 grafik PNG + 5 tabel CSV)
**Dasar angka**: `../riset/CATATAN_RISET.md`

Pertanyaan yang dijawab: *"kalau saya jadi investor minimarket (Alfamart / Indomaret),
kapan saya untung, kapan ngepas, kapan selalu rugi?"*

---

## Model

```
laba bulanan = (margin kotor × omzet) − biaya tetap − royalti(omzet)
```

- **Royalti** dihitung **bertingkat (marginal)** sesuai tabel resmi —
  bukan tarif tertinggi dikalikan seluruh omzet.
  - Alfamart: 0–150 jt 0% · 150–175 1% · 175–200 2% · 200–250 3% · >250 4%
  - Indomaret: ≤175 0% · 175–200 2% · 200–225 3% · >225 4%
- **Margin kotor** dasar 15% (dari simulasi Katadata: omzet 300 → laba kotor 45).
- **Biaya tetap** tiga skenario: 17 jt (hemat, angka katadata) · 25 jt (sedang) ·
  40 jt (sewa + 6–8 karyawan + listrik — kisaran konteks.co.id).

## Jawaban 1 — royaltinya kecil, bukan penyebab rugi

| Omzet/bulan | Royalti Alfamart | Tarif efektif |
|---:|---:|---:|
| Rp150 jt | Rp0 | 0,00% |
| Rp200 jt | Rp750 rb | 0,38% |
| Rp250 jt | Rp2,25 jt | 0,90% |
| Rp300 jt | Rp4,25 jt | **1,42%** |
| Rp500 jt | Rp12,25 jt | 2,45% |

Dengan struktur marginal, tarif efektif **tidak pernah menyentuh 4%**. Klaim
"royalti progresif yang membuat investor rugi" tidak didukung angka.

## Jawaban 2 — kapan ngepas (laba = 0)

| Biaya tetap | Omzet ngepas (Alfamart) |
|---:|---:|
| Rp17 jt | **Rp113 jt** |
| Rp25 jt | **Rp168 jt** |
| Rp40 jt | **Rp293 jt** |

Indomaret hampir sama (Rp167 jt pada biaya 25 jt).

## Jawaban 3 — kapan balik modal (investasi habis dalam 60 bulan)

| Investasi | Biaya 17 jt | Biaya 25 jt | Biaya 40 jt |
|---|---:|---:|---:|
| Alfamart 9 rak — Rp300 jt | Rp147 jt | Rp206 jt | Rp339 jt |
| Alfamart 18 rak — Rp350 jt | Rp152 jt | Rp213 jt | Rp346 jt |
| Alfamart 45 rak — Rp500 jt | Rp170 jt | Rp234 jt | Rp369 jt |
| Indomaret — Rp563 jt | Rp176 jt | Rp242 jt | Rp378 jt |

## Jawaban 4 — tiga zona

| Zona | Omzet bulanan |
|---|---|
| **Selalu rugi** | < **Rp139 jt** (rugi walau margin 18% & biaya cuma 25 jt) |
| **Tergantung** | Rp139 jt – Rp591 jt |
| **Selalu untung** | > **Rp591 jt** (untung walau margin 12% & biaya 55 jt) |

## Jawaban 5 — Monte Carlo 10.000 skenario

Omzet 150–450 jt (mode 250) · margin 12–18% (mode 15) · biaya tetap 25–55 jt (mode 38).

| | Alfamart (Rp350 jt) | Indomaret (Rp563 jt) |
|---|---:|---:|
| Rugi bulanan | **53,4%** | 53,2% |
| Untung (laba > Rp2 jt) | 38,8% | 39,0% |
| Laba median | −Rp0,85 jt | −Rp0,81 jt |
| Laba p10–p90 | −13,5 s.d. +12,7 | −13,4 s.d. +12,7 |
| **Balik modal ≤ 60 bln** | **26,0%** | **16,6%** |
| Balik modal ≤ 120 bln | 35,6% | 29,4% |
| Tak balik / > 120 bln | 64,4% | 70,7% |

## Berkas keluaran

| Berkas | Isi |
|---|---|
| `g1_royalti_bertingkat.png` | royalti & tarif efektif vs omzet |
| `g2_laba_vs_omzet.png` | laba bulanan: Alfamart · Indomaret · mandiri |
| `g3_peta_untung_ngepas_rugi.png` | peta omzet × margin → tiga status |
| `g4_sebaran_laba.png` | sebaran laba 10.000 skenario |
| `g5_balik_modal.png` | berapa lama balik modal |
| `tabel_breakeven.csv` · `tabel_royalti.csv` · `tabel_zona.csv` · `tabel_peta_status.csv` · `tabel_status_monte_carlo.csv` · `ringkasan_monte_carlo.csv` | angka mentah |

## Batas

Biaya tetap, margin kotor, dan sebaran omzet adalah **asumsi** — sumber terbuka tidak
menerbitkan angka resmi per gerai. Yang **resmi** hanya tabel royalti Alfamart dan
besaran investasi. Karena itu hasil Monte Carlo harus dibaca sebagai
*"kalau biaya segini"*, bukan ramalan.
