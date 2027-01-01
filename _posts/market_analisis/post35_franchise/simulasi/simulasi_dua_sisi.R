## ============================================================
## simulasi_dua_sisi.R
## Proyek : post35_franchise — ikanx101.github.io
## Isi    : Dua sisi sekaligus —
##          (A) investor (pemilik gerai waralaba): apakah ada
##              kondisi ia SELALU untung?
##          (B) franchisor (Alfamart / Indomaret, pemegang
##              royalti): apakah ada kondisi ia SELALU untung?
##
## Dasar angka : riset/CATATAN_RISET.md + simulasi_franchise.R
##   RESMI  : tabel royalti Alfamart (waralaba.alfamart.co.id),
##            franchise fee Alfamart Rp45 jt/5 th, Indomaret Rp36 jt/5 th
##   ASUMSI : margin kotor gerai, biaya tetap gerai, margin distribusi
##            barang ke gerai waralaba, biaya layanan per gerai.
##            TIDAK ADA angka publik untuk tiga terakhir -> kisaran,
##            dan semua hasil harus dibaca "kalau ...".
##
## Jalankan: cd simulasi && Rscript simulasi_dua_sisi.R
## ============================================================

suppressPackageStartupMessages({
  library(dplyr); library(ggplot2); library(tidyr)
})

OUT <- "output"; dir.create(OUT, showWarnings = FALSE)
set.seed(20261231)

PAL <- c(Investor = "#1e6b6b", Franchisor = "#b4552f")

tema <- theme_minimal(base_size = 12, base_family = "DejaVu Sans") +
  theme(plot.title    = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(colour = "#5c6a64", size = 10.5),
        plot.caption  = element_text(colour = "#7a8683", hjust = 0, size = 8.5),
        panel.grid.minor = element_blank(),
        legend.position = "top")

## ------------------------------------------------------------
## 1. Royalti bertingkat (sama dengan simulasi_franchise.R)
## ------------------------------------------------------------
royalti_alfa <- function(x) {
  pmin(pmax(x - 150, 0), 25) * .01 +
  pmin(pmax(x - 175, 0), 25) * .02 +
  pmin(pmax(x - 200, 0), 50) * .03 +
  pmax(x - 250, 0) * .04
}
royalti_indo <- function(x) {
  pmin(pmax(x - 175, 0), 25) * .02 +
  pmin(pmax(x - 200, 0), 25) * .03 +
  pmax(x - 225, 0) * .04
}

## ------------------------------------------------------------
## 2. Dua model laba (juta rupiah per bulan, per gerai)
## ------------------------------------------------------------
## (A) INVESTOR
##     laba = margin kotor * omzet - biaya tetap - royalti
laba_investor <- function(omzet, margin, tetap, roy = royalti_alfa)
  margin * omzet - tetap - roy(omzet)

## (B) FRANCHISOR — per gerai waralaba, per bulan
##     royalti + franchise fee (diamortisasi 60 bln)
##     + margin distribusi barang ke gerai - biaya layanan
FF_ALFA <- 45 / 60    # Rp45 jt / 5 tahun -> 0,75 jt per bulan
FF_INDO <- 36 / 60    # Rp36 jt / 5 tahun -> 0,60 jt per bulan
laba_franchisor <- function(omzet, mdist = .03, layanan = .5,
                            roy = royalti_alfa, ff = FF_ALFA)
  roy(omzet) + ff + mdist * omzet - layanan

cari_omzet <- function(target, margin, tetap, roy) {
  f <- function(x) margin * x - tetap - roy(x) - target
  hi <- 100
  while (f(hi) < 0 && hi < 5000) hi <- hi + 50
  if (f(hi) < 0) return(NA_real_)
  uniroot(f, c(0, hi))$root
}

## ------------------------------------------------------------
## 3. Rentang asumsi (semua yang TIDAK publik)
## ------------------------------------------------------------
MG   <- c(.12, .15, .18)      # margin kotor gerai
BT   <- c(25, 40, 55)         # biaya tetap gerai (jt/bln)
MD   <- c(.02, .03, .05)      # margin distribusi franchisor
LAY  <- c(.3, .5, .8)         # biaya layanan per gerai (jt/bln)

## ------------------------------------------------------------
## 4. (A) — apakah ada omzet di mana INVESTOR SELALU untung?
## ------------------------------------------------------------
k <- nrow(expand.grid(MG, BT))
omz_grid <- seq(5, 900, by = 5)

min_inv <- sapply(omz_grid, function(o) {
  min(sapply(MG, function(m) sapply(BT, function(b)
    laba_investor(o, m, b, royalti_alfa))))
})
amb_inv <- omz_grid[which(min_inv > 0)[1]]            # selalu untung
min_blk <- sapply(omz_grid, function(o) {             # selalu balik modal <=60 bln
  min(sapply(MG, function(m) sapply(BT, function(b)
    laba_investor(o, m, b, royalti_alfa) - 350/60)))
})
amb_blk <- omz_grid[which(min_blk > 0)[1]]

## ------------------------------------------------------------
## 5. (B) — apakah ada omzet di mana FRANCHISOR SELALU untung?
## ------------------------------------------------------------
min_fra <- function(o) min(sapply(MD, function(d) sapply(LAY, function(l)
  laba_franchisor(o, d, l, royalti_alfa))))
amb_fra <- uniroot(function(o) min_fra(o), c(0, 50))$root   # titik ngepas (terburuk)
min_fra_i <- function(o) min(sapply(MD, function(d) sapply(LAY, function(l)
  laba_franchisor(o, d, l, royalti_indo, FF_INDO))))
amb_fra_i <- uniroot(function(o) min_fra_i(o), c(0, 50))$root

## ------------------------------------------------------------
## 6. Titik seberang: di omzet berapa franchisor sudah untung
##    SEMENTARA investor masih rugi (bahkan di kondisi terbaiknya)?
## ------------------------------------------------------------
inv_best  <- sapply(omz_grid, function(o) laba_investor(o, .18, 25, royalti_alfa)) # terbaik
inv_worst <- sapply(omz_grid, function(o) laba_investor(o, .12, 55, royalti_alfa)) # terburuk
fra_best  <- sapply(omz_grid, function(o) laba_franchisor(o, .05, .3, royalti_alfa))
fra_worst <- sapply(omz_grid, function(o) laba_franchisor(o, .02, .8, royalti_alfa))

## omzet: franchisor sudah untung (terburuk) tapi investor masih rugi (terbaik)
zona_asimetri <- omz_grid[omz_grid >= amb_fra & inv_best < 0]
zona_keduanya <- omz_grid[omz_grid >= amb_fra & inv_worst > 0]

## ------------------------------------------------------------
## 7. Tabel: dua sisi pada beberapa omzet
## ------------------------------------------------------------
t_dua <- data.frame(omzet = c(100, 150, 200, 250, 300, 400, 500, 600, 700, 800)) %>%
  mutate(
    inv_terburuk = round(laba_investor(omzet, .12, 55, royalti_alfa), 1),
    inv_tengah   = round(laba_investor(omzet, .15, 40, royalti_alfa), 1),
    inv_terbaik  = round(laba_investor(omzet, .18, 25, royalti_alfa), 1),
    fra_terburuk = round(laba_franchisor(omzet, .02, .8, royalti_alfa), 1),
    fra_tengah   = round(laba_franchisor(omzet, .03, .5, royalti_alfa), 1),
    fra_terbaik  = round(laba_franchisor(omzet, .05, .3, royalti_alfa), 1),
    porsi_fra    = round(fra_tengah / omzet * 100, 2)
  )
write.csv(t_dua, file.path(OUT, "d_tabel_dua_sisi.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 8. Monte Carlo dua sisi (10.000 skenario)
## ------------------------------------------------------------
N <- 10000
mc <- data.frame(
  omzet     = rlnorm(N, log(250), .35) |> pmin(700),
  margin    = runif(N, .12, .18),
  tetap     = runif(N, 25, 55),
  mdist     = runif(N, .02, .05),
  layanan   = runif(N, .3, .8)
) %>%
  mutate(
    laba_inv = margin * omzet - tetap - royalti_alfa(omzet),
    laba_fra = royalti_alfa(omzet) + FF_ALFA + mdist * omzet - layanan,
    inv_untung = laba_inv > 0,
    fra_untung = laba_fra > 0
  )

ringkas_mc <- mc %>% summarise(
  P_investor_untung          = mean(inv_untung),
  P_franchisor_untung        = mean(fra_untung),
  P_keduanya_untung          = mean(inv_untung & fra_untung),
  P_investor_rugi_fra_untung = mean(!inv_untung & fra_untung),
  P_investor_untung_fra_rugi = mean(inv_untung & !fra_untung),
  median_laba_inv            = median(laba_inv),
  median_laba_fra            = median(laba_fra)
)
write.csv(round(ringkas_mc, 4), file.path(OUT, "d_ringkasan_monte_carlo.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 9. Titik investor menyalip franchisor
## ------------------------------------------------------------
silang <- cari_silang <- NA
bedanya <- sapply(omz_grid, function(o)
  laba_investor(o, .15, 40, royalti_alfa) - laba_franchisor(o, .03, .5, royalti_alfa))
kandidat <- omz_grid[bedanya > 0]
silang <- if (length(kandidat)) min(kandidat) else NA

hasil <- data.frame(
  besaran = c("omzet: investor SELALU untung", "omzet: investor SELALU balik modal 5 th",
              "omzet: franchisor SELALU untung (Alfamart)",
              "omzet: franchisor SELALU untung (Indomaret)",
              "investor menyalip franchisor (laba bulanan)",
              "zona asimetri: fra untung, investor rugi",
              "zona keduanya untung"),
  nilai = c(amb_inv, amb_blk, round(amb_fra, 1), round(amb_fra_i, 1), silang,
            paste0(min(zona_asimetri), "-", max(zona_asimetri)),
            paste0(min(zona_keduanya), "+"))
)
write.csv(hasil, file.path(OUT, "d_ambang.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 10. Grafik 6 — dua sisi: laba vs omzet
## ------------------------------------------------------------
t_kurva <- data.frame(omzet = seq(50, 800, by = 5)) %>%
  mutate(
    Investor_terburuk  = laba_investor(omzet, .12, 55),
    Investor_tengah    = laba_investor(omzet, .15, 40),
    Investor_terbaik   = laba_investor(omzet, .18, 25),
    Franchisor_terburuk = laba_franchisor(omzet, .02, .8),
    Franchisor_tengah   = laba_franchisor(omzet, .03, .5),
    Franchisor_terbaik  = laba_franchisor(omzet, .05, .3)
  )

t_kurva_long <- t_kurva %>%
  pivot_longer(-omzet) %>%
  mutate(sisi = ifelse(grepl("Investor", name), "Investor (pemilik gerai)", "Franchisor (pemegang royalti)"),
         kual = sub(".*_", "", name))

g6 <- ggplot(t_kurva_long, aes(omzet, value, colour = sisi, linetype = kual)) +
  geom_hline(yintercept = 0, linewidth = .5, colour = "#333") +
  geom_line(linewidth = .95) +
  scale_colour_manual(values = c("Investor (pemilik gerai)" = "#1e6b6b",
                                 "Franchisor (pemegang royalti)" = "#b4552f"), name = NULL) +
  scale_linetype_manual(values = c(terburuk = 3, tengah = 1, terbaik = 2), name = "kondisi") +
  labs(title = "Dua sisi: franchisor untung hampir seketika, investor butuh omzet jauh lebih besar",
       subtitle = "Alfamart · laba bulanan per gerai · garis = kondisi terburuk / tengah / terbaik dari kisaran asumsi",
       x = "Penjualan bersih per gerai per bulan (juta rupiah)", y = "Laba per gerai per bulan (juta rupiah)",
       caption = "Investor: margin 12-18%, biaya tetap 25-55 jt. Franchisor: margin distribusi 2-5%, biaya layanan 0,3-0,8 jt. Semua angka asumsi kecuali tarif royalti & franchise fee.") +
  tema
ggsave(file.path(OUT, "g6_dua_sisi_laba.png"), g6, width = 10, height = 5.8, dpi = 200)

## ------------------------------------------------------------
## 11. Grafik 7 — peta wilayah (omzet x margin kotor investor)
##     warna: hanya investor untung / keduanya untung / hanya franchisor untung
## ------------------------------------------------------------
g7 <- expand.grid(omzet = seq(50, 800, by = 10), margin = seq(0.12, 0.18, by = 0.005)) %>%
  mutate(inv = margin * omzet - 40 - royalti_alfa(omzet),
         fra = laba_franchisor(omzet, .03, .5),
         status = case_when(inv > 0 & fra > 0 ~ "Keduanya untung",
                            inv < 0 & fra > 0 ~ "Hanya franchisor untung",
                            inv > 0 & fra < 0 ~ "Hanya investor untung",
                            TRUE ~ "Keduanya rugi")) %>%
  mutate(status = factor(status, levels = c("Keduanya rugi", "Hanya franchisor untung",
                                            "Keduanya untung", "Hanya investor untung")))
write.csv(g7, file.path(OUT, "d_peta_dua_sisi.csv"), row.names = FALSE)

g7p <- ggplot(g7, aes(omzet, margin * 100, fill = status)) +
  geom_tile(width = 10, height = .5) +
  scale_fill_manual(values = c("Keduanya rugi" = "#c9a0a0",
                               "Hanya franchisor untung" = "#f0c9a8",
                               "Keduanya untung" = "#9ecdb2",
                               "Hanya investor untung" = "#a8c9f0"), name = NULL) +
  scale_x_continuous(breaks = seq(50, 800, 50)) +
  labs(title = "Wilayah hasil: hampir semuanya 'hanya franchisor untung'",
       subtitle = "Sumbu tegak = margin kotor gerai (12-18%), biaya tetap gerai Rp40 jt, Alfamart",
       x = "Penjualan bersih per gerai per bulan (juta rupiah)", y = "Margin kotor gerai (%)",
       caption = "Franchisor (margin distribusi 3%, biaya layanan 0,5 jt) untung di seluruh wilayah ini; investor hanya untung setelah omzet ± Rp340 jt.") +
  tema
ggsave(file.path(OUT, "g7_peta_dua_sisi.png"), g7p, width = 10, height = 5.2, dpi = 200)

## ------------------------------------------------------------
## 12. Grafik 8 — Monte Carlo: peluang per sisi
## ------------------------------------------------------------
mc_bar <- data.frame(
  peristiwa = c("Investor untung", "Franchisor untung", "Keduanya untung",
                "Investor rugi — franchisor untung"),
  peluang = 100 * c(mean(mc$inv_untung), mean(mc$fra_untung),
                    mean(mc$inv_untung & mc$fra_untung),
                    mean(!mc$inv_untung & mc$fra_untung))
)
write.csv(mc_bar, file.path(OUT, "d_peluang.csv"), row.names = FALSE)

g8 <- ggplot(mc_bar, aes(reorder(peristiwa, peluang), peluang)) +
  geom_col(fill = "#b4552f", width = .62) +
  geom_text(aes(label = sprintf("%.1f%%", peluang)), hjust = -0.12,
            family = "DejaVu Sans", size = 3.6) +
  coord_flip() + ylim(0, 125) +
  labs(title = "10.000 skenario: franchisor selalu untung, investor ~39%",
       subtitle = "Omzet lognormal (median 250 jt) · margin 12-18% · biaya tetap 25-55 jt",
       x = NULL, y = "Peluang (%)",
       caption = "Distribusi franchisor: margin distribusi 2-5%, biaya layanan 0,3-0,8 jt. Semua sebaran = asumsi.") +
  tema
ggsave(file.path(OUT, "g8_peluang_mc.png"), g8, width = 10, height = 4.8, dpi = 200)

cat("\n=== AMBANG ==="); print(hasil)
cat("\n=== MONTE CARLO ===\n"); print(round(ringkas_mc, 4))
cat("\n=== DUA SISI ===\n"); print(t_dua)
cat("\nselesai.\n")
