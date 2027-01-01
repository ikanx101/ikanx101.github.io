## ============================================================
## simulasi_franchise.R
## Proyek : post35_franchise — ikanx101.github.io
## Isi    : Apakah investor waralaba minimarket (Alfamart /
##          Indomaret) bisa untung, ngepas, atau rugi?
##
## Dasar angka : riset/CATATAN_RISET.md
##   - royalti Alfamart : tabel resmi waralaba.alfamart.co.id
##   - royalti Indomaret: katadata / franchisebisniskost (belum resmi)
##   - investasi : Alfamart 300/350/450/500 jt (9/18/36/45 rak)
##                 Indomaret 563 jt (brosur 2026)
##   - margin kotor & biaya tetap: KISARAN PRAKTIK -> ini asumsi,
##     bukan angka resmi. Lihat bagian "BATAS" di bawah.
##
## Jalankan: cd simulasi && Rscript simulasi_franchise.R
## ============================================================

suppressPackageStartupMessages({
  library(dplyr); library(ggplot2); library(scales)
})

OUT <- "output"; dir.create(OUT, showWarnings = FALSE)
set.seed(20261231)

PAL <- c(Alfamart = "#1e6b6b", Indomaret = "#b4552f", Mandiri = "#6b7a86")

tema <- theme_minimal(base_size = 12, base_family = "DejaVu Sans") +
  theme(
    plot.title      = element_text(face = "bold", size = 14),
    plot.subtitle   = element_text(colour = "#5c6a64", size = 10.5),
    plot.caption    = element_text(colour = "#7a8683", hjust = 0, size = 8.5),
    panel.grid.minor = element_blank(),
    legend.position = "top"
  )

## ------------------------------------------------------------
## 1. Royalti bertingkat (marginal) — satuan juta rupiah
## ------------------------------------------------------------
## Alfamart : 0-150 -> 0% | 150-175 -> 1% | 175-200 -> 2%
##            200-250 -> 3% | >250 -> 4%
royalti_alfa <- function(x) {
  pmin(pmax(x - 150, 0), 25) * .01 +
  pmin(pmax(x - 175, 0), 25) * .02 +
  pmin(pmax(x - 200, 0), 50) * .03 +
  pmax(x - 250, 0) * .04
}

## Indomaret: <=175 -> 0% | 175-200 -> 2% | 200-225 -> 3% | >225 -> 4%
royalti_indo <- function(x) {
  pmin(pmax(x - 175, 0), 25) * .02 +
  pmin(pmax(x - 200, 0), 25) * .03 +
  pmax(x - 225, 0) * .04
}

## minimarket tanpa waralaba: tanpa royalti
royalti_nol <- function(x) 0 * x

## ------------------------------------------------------------
## 2. Model laba bulanan
##    laba = margin kotor * omzet - biaya tetap - royalti
## ------------------------------------------------------------
## Untuk mencari "omzet berapa" dari sebuah target laba,
## disapu dari 0 ke atas sampai f(x) berubah tanda.
cari_omzet <- function(target, margin, tetap, roy) {
  f <- function(x) margin * x - tetap - roy(x) - target
  hi <- 100
  while (f(hi) < 0 && hi < 5000) hi <- hi + 50
  if (f(hi) < 0) return(NA_real_)
  uniroot(f, c(0, hi))$root
}

## ------------------------------------------------------------
## 3. Spek investasi
## ------------------------------------------------------------
spek <- data.frame(
  brand     = c("Alfamart","Alfamart","Alfamart","Alfamart","Indomaret"),
  tipe      = c("9 rak (30 m²)","18 rak (60 m²)","36 rak (80 m²)",
                "45 rak (100 m²)","gerai standar"),
  investasi = c(300, 350, 450, 500, 563),
  stringsAsFactors = FALSE
)

## Skenario biaya tetap bulanan (jt): 17 = hemat (angka katadata),
## 25 = sedang, 40 = mahal (listrik + 6-8 karyawan + sewa, konteks.co.id)
TETAP <- c(17, 25, 40)
MAR   <- 0.15   # margin kotor dasar

## 3a. Tabel: omzet minimal supaya NGE PAS & supaya BALIK MODAL 5 TAHUN
roy_dari <- function(brand) if (brand == "Indomaret") royalti_indo else royalti_alfa

tab_be <- spek %>%
  rowwise() %>%
  mutate(
    target_balik   = investasi / 60,          # jt per bulan (5 tahun = 60 bln)
    ngepas_17      = cari_omzet(0, MAR, 17, roy_dari(brand)),
    ngepas_25      = cari_omzet(0, MAR, 25, roy_dari(brand)),
    ngepas_40      = cari_omzet(0, MAR, 40, roy_dari(brand)),
    balik_17       = cari_omzet(target_balik, MAR, 17, roy_dari(brand)),
    balik_25       = cari_omzet(target_balik, MAR, 25, roy_dari(brand)),
    balik_40       = cari_omzet(target_balik, MAR, 40, roy_dari(brand))
  ) %>% ungroup()
write.csv(tab_be, file.path(OUT, "tabel_breakeven.csv"), row.names = FALSE)

## 3c. Tiga zona: selalu rugi / tergantung / selalu untung
##   - selalu rugi  : omzet di bawah titik ngepas bahkan di kondisi TERBAIK
##                    (margin 18%, biaya tetap 25 jt)
##   - selalu untung: omzet di atas titik ngepas bahkan di kondisi TERBURUK
##                    (margin 12%, biaya tetap 55 jt)
b1 <- cari_omzet(0, 0.18, 25, royalti_alfa)   # batas: kondisi terbaik
b2 <- cari_omzet(0, 0.12, 55, royalti_alfa)   # batas: kondisi terburuk
zona <- data.frame(
  zona         = c("Selalu rugi", "Tergantung", "Selalu untung"),
  omzet_dari   = c(0, b1, b2),
  omzet_sampai = c(b1, b2, NA)
)
write.csv(zona, file.path(OUT, "tabel_zona.csv"), row.names = FALSE)

## 3b. Tabel royalti & tarif efektif (bahan grafik 1)
t_roy <- data.frame(omzet = seq(50, 600, 25)) %>%
  mutate(
    roy_alfa  = royalti_alfa(omzet),
    roy_indo  = royalti_indo(omzet),
    eff_alfa  = roy_alfa / omzet * 100,
    eff_indo  = roy_indo / omzet * 100
  )
write.csv(t_roy, file.path(OUT, "tabel_royalti.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 4. Grafik 1 — royalti bertingkat & tarif efektif
## ------------------------------------------------------------
g1 <- ggplot(t_roy, aes(omzet)) +
  geom_area(aes(y = roy_alfa), fill = PAL["Alfamart"], alpha = .18) +
  geom_line(aes(y = roy_alfa, colour = "Alfamart"), linewidth = 1) +
  geom_line(aes(y = roy_indo, colour = "Indomaret"), linewidth = 1) +
  scale_colour_manual(values = PAL, name = NULL) +
  labs(
    title = "Royalti bertingkat: makin besar omzet, makin besar tarifnya",
    subtitle = "Dihitung per lapisan (marginal). Garis = rupiah royalti/bulan; titik oranye = contoh: omzet Rp300 jt → royalti Rp4,25 jt (1,42% efektif)",
    x = "Penjualan bersih per bulan (juta rupiah)", y = "Royalti per bulan (juta rupiah)",
    caption = "Sumber tarif: waralaba.alfamart.co.id (resmi) · Indomaret: katadata / franchisebisniskost (belum resmi)"
  ) +
  annotate("point", x = 300, y = royalti_alfa(300), colour = PAL["Alfamart"], size = 2.6) +
  annotate("text", x = 300, y = royalti_alfa(300) + 1.4, label = "Rp300 jt → Rp4,25 jt (1,42%)",
           family = "DejaVu Sans", size = 3.2) +
  tema
ggsave(file.path(OUT, "g1_royalti_bertingkat.png"), g1, width = 10, height = 5.6, dpi = 200)

## ------------------------------------------------------------
## 5. Grafik 2 — laba bulanan vs omzet (tiga model)
##    biaya tetap 25 jt, margin kotor 15%
## ------------------------------------------------------------
t_laba <- data.frame(omzet = seq(50, 500, by = 5)) %>%
  mutate(
    Alfamart  = MAR * omzet - 25 - royalti_alfa(omzet),
    Indomaret = MAR * omzet - 25 - royalti_indo(omzet),
    Mandiri   = MAR * omzet - 25 - royalti_nol(omzet)
  ) %>%
  tidyr::pivot_longer(-omzet, names_to = "brand", values_to = "laba")

g2 <- ggplot(t_laba, aes(omzet, laba, colour = brand)) +
  geom_hline(yintercept = 0, linewidth = .5, colour = "#333") +
  geom_hline(yintercept = 350/60, linetype = 2, colour = "#8a6110") +
  annotate("text", x = 480, y = 350/60 + .6, label = "batas balik modal 5 th (Alfamart Rp350 jt)",
           size = 2.9, colour = "#8a6110", hjust = 1, family = "DejaVu Sans") +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = PAL, name = NULL) +
  labs(
    title = "Laba bulanan vs omzet — royalti hanya menggeser sedikit",
    subtitle = "Biaya tetap Rp25 jt/bulan, margin kotor 15%. Mandiri = tanpa royalti",
    x = "Penjualan bersih per bulan (juta rupiah)", y = "Laba bulanan (juta rupiah)",
    caption = "Garis putus-putus: laba yang dibutuhkan untuk menutup investasi Rp350 jt dalam 60 bulan"
  ) +
  tema
ggsave(file.path(OUT, "g2_laba_vs_omzet.png"), g2, width = 10, height = 5.6, dpi = 200)

## ------------------------------------------------------------
## 6. Grafik 3 — peta untung / ngepas / rugi
##    omzet x margin kotor (biaya tetap 25 jt, model Alfamart)
## ------------------------------------------------------------
grid <- expand.grid(omzet = seq(100, 500, by = 10), margin = seq(0.12, 0.20, by = 0.01))
grid$laba   <- grid$margin * grid$omzet - 25 - royalti_alfa(grid$omzet)
grid$status <- cut(grid$laba, breaks = c(-Inf, -1, 2, Inf),
                   labels = c("Rugi", "Ngepas", "Untung"))
write.csv(grid, file.path(OUT, "tabel_peta_status.csv"), row.names = FALSE)

batas <- data.frame(margin = seq(0.12, 0.20, by = 0.002)) %>%
  rowwise() %>%
  mutate(
    ngepas  = cari_omzet(0,        margin, 25, royalti_alfa),
    balik   = cari_omzet(350/60,   margin, 25, royalti_alfa)
  ) %>% ungroup() %>%
  tidyr::pivot_longer(c(ngepas, balik), names_to = "garis", values_to = "omzet")

g3 <- ggplot(grid, aes(omzet, margin * 100)) +
  geom_tile(aes(fill = status), alpha = .78, width = 10, height = 1) +
  geom_line(data = batas, aes(omzet, margin * 100, group = garis, linetype = garis),
            colour = "#16202b", linewidth = .9) +
  scale_fill_manual(values = c(Rugi = "#d9a3a3", Ngepas = "#f0d9a8", Untung = "#9ecdb2"),
                    name = NULL) +
  scale_linetype_manual(values = c(ngepas = 1, balik = 2), name = NULL,
                        labels = c("laba = 0 (ngepas)", "laba = Rp5,83 jt (balik modal 5 th)")) +
  labs(
    title = "Peta untung · ngepas · rugi — omzet × margin kotor",
    subtitle = "Model Alfamart, biaya tetap Rp25 jt/bulan. Untung = laba > Rp2 jt; Ngepas = -1 s.d. 2 jt; Rugi = < -1 jt",
    x = "Penjualan bersih per bulan (juta rupiah)", y = "Margin kotor (%)",
    caption = "Garis hitam solid: batas laba nol. Garis putus-putus: batas balik modal investasi Rp350 jt dalam 60 bulan"
  ) +
  tema + theme(legend.position = "top")
ggsave(file.path(OUT, "g3_peta_untung_ngepas_rugi.png"), g3, width = 10, height = 5.8, dpi = 200)

## ------------------------------------------------------------
## 7. Monte Carlo — 10.000 skenario
##    omzet, margin, biaya tetap tidak diketahui pasti
## ------------------------------------------------------------
rtri <- function(n, min, mode, max) {
  u <- runif(n); p <- (mode - min) / (max - min)
  ifelse(u < p,
         min + sqrt(u * (max - min) * (mode - min)),
         max - sqrt((1 - u) * (max - min) * (max - mode)))
}

n <- 10000
mc <- data.frame(
  omzet  = rtri(n, 150, 250, 450),
  margin = rtri(n, 0.12, 0.15, 0.18),
  tetap  = rtri(n, 25, 38, 55)
) %>%
  mutate(
    laba_alfa = margin * omzet - tetap - royalti_alfa(omzet),
    laba_indo = margin * omzet - tetap - royalti_indo(omzet),
    ## payback (bulan) untuk investasi dasar masing-masing
    pb_alfa = ifelse(laba_alfa > 0, 350 / laba_alfa, Inf),
    pb_indo = ifelse(laba_indo > 0, 563 / laba_indo, Inf),
    status  = cut(laba_alfa, c(-Inf, -1, 2, Inf), c("Rugi","Ngepas","Untung"))
  )

ringkas <- data.frame(
  brand = c("Alfamart (investasi Rp350 jt)", "Indomaret (investasi Rp563 jt)"),
  p_rugi       = c(mean(mc$laba_alfa < 0), mean(mc$laba_indo < 0)),
  p_untung     = c(mean(mc$laba_alfa > 2), mean(mc$laba_indo > 2)),
  laba_tengah  = c(median(mc$laba_alfa), median(mc$laba_indo)),
  laba_p10     = c(quantile(mc$laba_alfa, .10), quantile(mc$laba_indo, .10)),
  laba_p90     = c(quantile(mc$laba_alfa, .90), quantile(mc$laba_indo, .90)),
  p_balik_60   = c(mean(mc$pb_alfa <= 60), mean(mc$pb_indo <= 60)),
  p_balik_120  = c(mean(mc$pb_alfa <= 120), mean(mc$pb_indo <= 120)),
  pb_median    = c(median(mc$pb_alfa[mc$pb_alfa <= 60]), median(mc$pb_indo[mc$pb_indo <= 60]))
) %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))
write.csv(ringkas, file.path(OUT, "ringkasan_monte_carlo.csv"), row.names = FALSE)

sebaran_status <- mc %>% count(status) %>% mutate(persen = round(n / sum(n) * 100, 1))
write.csv(sebaran_status, file.path(OUT, "tabel_status_monte_carlo.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 8. Grafik 4 — sebaran laba bulanan (Monte Carlo)
## ------------------------------------------------------------
mc_long <- rbind(
  data.frame(brand = "Alfamart",  laba = mc$laba_alfa),
  data.frame(brand = "Indomaret", laba = mc$laba_indo)
)

g4 <- ggplot(mc_long, aes(laba, fill = brand)) +
  geom_histogram(binwidth = 1.5, alpha = .7, position = "identity") +
  geom_vline(xintercept = 0, linewidth = .6) +
  geom_vline(xintercept = 350/60, linetype = 2, colour = "#8a6110") +
  annotate("text", x = 350/60, y = 560, label = "balik modal 5 th (Alfa Rp350 jt)",
           size = 2.9, hjust = 0, colour = "#8a6110", family = "DejaVu Sans") +
  scale_fill_manual(values = PAL[c("Alfamart","Indomaret")], name = NULL) +
  labs(
    title = "10.000 kemungkinan laba bulanan",
    subtitle = "Omzet, margin, dan biaya tetap ditarik acak dari kisaran wajar di riset",
    x = "Laba bulanan (juta rupiah)", y = "Jumlah skenario",
    caption = "Di kiri nol = rugi. Belum sampai garis putus-putus = belum balik modal dalam 5 tahun"
  ) +
  tema
ggsave(file.path(OUT, "g4_sebaran_laba.png"), g4, width = 10, height = 5.6, dpi = 200)

## ------------------------------------------------------------
## 9. Grafik 5 — berapa lama balik modal (Monte Carlo)
## ------------------------------------------------------------
pb_cat <- function(pb) {
  cut(pb,
      breaks = c(0, 24, 36, 48, 60, 120, Inf),
      labels = c("≤ 24 bln", "25–36", "37–48", "49–60", "61–120", "> 120 / tak balik"))
}
pb_tab <- data.frame(
  Alfamart  = pb_cat(mc$pb_alfa),
  Indomaret = pb_cat(mc$pb_indo)
) %>%
  tidyr::pivot_longer(everything(), names_to = "brand", values_to = "kategori") %>%
  count(brand, kategori) %>%
  group_by(brand) %>% mutate(persen = n / sum(n) * 100) %>% ungroup()

g5 <- ggplot(pb_tab, aes(kategori, persen, fill = brand)) +
  geom_col(position = "dodge", width = .7, alpha = .85) +
  geom_text(aes(label = sprintf("%.0f%%", persen)), position = position_dodge(.7),
            vjust = -0.4, size = 3, family = "DejaVu Sans") +
  scale_fill_manual(values = PAL[c("Alfamart","Indomaret")], name = NULL) +
  labs(
    title = "Kapan balik modal? — 10.000 skenario",
    subtitle = "Investasi Rp350 jt (Alfamart 18 rak) dan Rp563 jt (Indomaret)",
    x = NULL, y = "% skenario",
    caption = "Yang untung pun belum tentu balik modal dalam masa kontrak 5 tahun (60 bulan)"
  ) +
  tema
ggsave(file.path(OUT, "g5_balik_modal.png"), g5, width = 10, height = 5.6, dpi = 200)

## ------------------------------------------------------------
## 10. Cetak ringkasan ke layar
## ------------------------------------------------------------
cat("\n=== TABEL NGE PAS / BALIK MODAL (omzet jt/bulan) ===\n")
print(as.data.frame(tab_be), digits = 3)

cat("\n=== ROYALTI & TARIF EFEKTIF ===\n")
print(as.data.frame(t_roy[t_roy$omzet %in% c(150,200,250,300,500), ]), digits = 3)

cat("\n=== MONTE CARLO ===\n")
print(as.data.frame(ringkas))
cat("\nStatus bulanan (Alfamart):\n"); print(as.data.frame(sebaran_status))

cat("\n=== BERAPA LAMA BALIK MODAL ===\n")
print(as.data.frame(pb_tab))

cat("\nselesai.\n")
