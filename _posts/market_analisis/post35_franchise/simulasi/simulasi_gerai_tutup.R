## ============================================================
## simulasi_gerai_tutup.R
## Proyek : post35_franchise — ikanx101.github.io
## Isi    : Apa yang terjadi kepada FRANCHISOR (Alfamart) ketika
##          sebagian gerainya TUTUP?
##          (A) Apakah otomatis merugi, atau tetap selalu untung?
##          (B) Berapa persen gerai tutup sampai franchisor rugi?
##          (C) Berapa biaya sekali kejadian per gerai tutup?
##
## Dasar angka : riset/CATATAN_RISET.md + simulasi_dua_sisi.R
##   RESMI  : tarif royalti Alfamart (waralaba.alfamart.co.id),
##            franchise fee Rp45 jt / 5 tahun
##   ASUMSI : margin distribusi, biaya layanan, beban tetap jaringan,
##            piutang macet, biaya rekrutmen, jeda penggantian mitra
##
## Jalankan: cd simulasi && Rscript simulasi_gerai_tutup.R
## ============================================================

suppressPackageStartupMessages({
  library(dplyr); library(ggplot2); library(tidyr)
})

OUT <- "output"; dir.create(OUT, showWarnings = FALSE)
set.seed(20270101)

tema <- theme_minimal(base_size = 12, base_family = "DejaVu Sans") +
  theme(plot.title    = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(colour = "#5c6a64", size = 10.5),
        plot.caption  = element_text(colour = "#7a8683", hjust = 0, size = 8.5),
        panel.grid.minor = element_blank(),
        legend.position = "top")

## ------------------------------------------------------------
## 1. Kontribusi satu gerai ke franchisor (juta rupiah / bulan)
## ------------------------------------------------------------
royalti_alfa <- function(x) {
  pmin(pmax(x - 150, 0), 25) * .01 +
  pmin(pmax(x - 175, 0), 25) * .02 +
  pmin(pmax(x - 200, 0), 50) * .03 +
  pmax(x - 250, 0) * .04
}

FF_ALFA  <- 45 / 60         # Rp45 jt / 5 tahun = 0,75 jt per bulan
MD0      <- 0.03            # margin distribusi barang (asumsi, tengah)
LAY0     <- 0.5             # biaya layanan per gerai (asumsi, tengah)

kontribusi <- function(x, mdist = MD0, layanan = LAY0)
  royalti_alfa(x) + FF_ALFA + mdist * x - layanan

## ------------------------------------------------------------
## 2. Jaringan dasar: 100 gerai waralaba, omzet ~ lognormal
##    (sama dengan sebaran Monte Carlo dua sisi: median 250 jt)
## ------------------------------------------------------------
N0 <- 100
omzet <- pmin(rlnorm(N0, log(250), .35), 700)
k     <- kontribusi(omzet)
K0    <- sum(k)             # kontribusi bruto jaringan per bulan (jt)

## Beban tetap jaringan (kantor pusat, gudang, sistem, gaji) —
## TIDAK ADA DI MODEL DUA SISI. Dinyatakan sebagai bagian dari
## kontribusi awal: F = f * K0.
f_tetap <- c(0.25, 0.50, 0.75)

## ------------------------------------------------------------
## 3. Cara memilih gerai yang tutup
## ------------------------------------------------------------
tutup_idx <- function(x, c_frac, tipe, n_acak = 200) {
  n <- length(x); m <- round(c_frac * n)
  if (m <= 0) return(list(integer(0)))
  if (tipe == "terlemah") return(list(order(x)[1:m]))
  if (tipe == "terkuat") return(list(order(x, decreasing = TRUE)[1:m]))
  ## acak: beberapa undian, nanti dirata-rata
  lapply(seq_len(n_acak), function(i) sample(seq_along(x), m))
}

grid_c <- seq(0, 0.60, by = 0.05)

rows <- list()
for (f in f_tetap) {
  for (tipe in c("acak", "terlemah", "terkuat")) {
    for (cc in grid_c) {
      idxs <- tutup_idx(omzet, cc, tipe)
      laba <- sapply(idxs, function(ix) K0 - sum(k[ix]) - f * K0)
      rows[[length(rows) + 1]] <- data.frame(
        f = f, tipe = tipe, c_frac = cc,
        n_tutup = round(cc * N0),
        laba = mean(laba)
      )
    }
  }
}
t_laba <- bind_rows(rows)
write.csv(t_laba, file.path(OUT, "gt_laba_vs_tutup.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 4. Ambang: berapa persen gerai tutup sampai franchisor RUGI?
## ------------------------------------------------------------
amb <- t_laba %>%
  group_by(f, tipe) %>%
  filter(laba < 0) %>%
  summarise(c_ambang = min(c_frac), .groups = "drop") %>%
  mutate(c_ambang = ifelse(is.infinite(c_ambang), NA, c_ambang))
amb_lengkap <- expand.grid(f = f_tetap, tipe = c("acak", "terlemah", "terkuat")) %>%
  left_join(amb, by = c("f", "tipe")) %>%
  mutate(label = ifelse(is.na(c_ambang), ">60%",
                        paste0(round(c_ambang * 100), "%")))
write.csv(amb_lengkap, file.path(OUT, "gt_ambang.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 5. Biaya sekali kejadian per gerai tutup (asumsi)
## ------------------------------------------------------------
B_PIUTANG <- 0.10   # 10% omzet bulanan gerai jadi piutang macet
B_REKRUT  <- 10     # jt per gerai: cari mitra pengganti
GAP_BLN   <- 4      # bulan jeda sampai mitra pengganti jalan

biaya_gerai <- function(x) B_PIUTANG * x + B_REKRUT          # tunai
jeda_gerai  <- function(x) GAP_BLN * kontribusi(x)            # arus kas hilang

## ringkas per gerai (rata-rata jaringan)
per_gerai <- tibble(
  komponen = c("Piutang macet (10% omzet)", "Biaya rekrutmen mitra",
               "Kontribusi hilang selama jeda (4 bln)"),
  nilai = c(mean(B_PIUTANG * omzet), B_REKRUT, mean(jeda_gerai(omzet)))
)
write.csv(per_gerai, file.path(OUT, "gt_biaya_per_gerai.csv"), row.names = FALSE)

## total pada beberapa c, dibandingkan laba bulanan jaringan (f = 50%)
total_kej <- expand.grid(c_frac = c(0.10, 0.20, 0.30),
                         tipe = c("acak", "terlemah", "terkuat")) %>%
  group_by(c_frac, tipe) %>%
  mutate(
    n_tutup = round(c_frac * N0),
    biaya_tunai = sapply(tipe, function(tp) {
      ix <- tutup_idx(omzet, c_frac[1], tp)[[1]]
      sum(B_PIUTANG * omzet[ix] + B_REKRUT)
    }),
    biaya_jeda = sapply(tipe, function(tp) {
      ix <- tutup_idx(omzet, c_frac[1], tp)[[1]]
      sum(GAP_BLN * k[ix])
    }),
    total = biaya_tunai + biaya_jeda
  ) %>% ungroup() %>%
  mutate(setara_bulan_laba = total / (K0 * (1 - 0.50)))
write.csv(total_kej, file.path(OUT, "gt_biaya_kejadian.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 6. Monte Carlo — 5.000 jaringan acak
##    c (porsi tutup) ~ Uniform(0, 30%) per tahun
##    f (beban tetap / kontribusi) ~ Uniform(25%, 75%)
## ------------------------------------------------------------
NSIM <- 5000
mc <- data.frame(
  f     = runif(NSIM, .25, .75),
  c_frac = runif(NSIM, 0, .30),
  tipe  = sample(c("acak", "terlemah", "terkuat"), NSIM, replace = TRUE)
)
mc$laba_awal <- NA_real_; mc$laba_setelah <- NA_real_

mc$biaya_kejadian <- NA_real_
for (i in seq_len(NSIM)) {
  ks <- kontribusi(omzet, runif(1, .02, .05), runif(1, .3, .8))
  Kn <- sum(ks)
  ix <- tutup_idx(omzet, mc$c_frac[i], mc$tipe[i], n_acak = 1)[[1]]
  mc$laba_awal[i]    <- Kn - mc$f[i] * Kn
  mc$laba_setelah[i] <- Kn - sum(ks[ix]) - mc$f[i] * Kn
  b_piut <- runif(1, .02, .10); b_rekrut <- runif(1, 5, 15); b_gap <- runif(1, 0, 6)
  mc$biaya_kejadian[i] <- sum(b_piut * omzet[ix] + b_rekrut + b_gap * ks[ix])
}

mc <- mc %>% mutate(rugi_bulan_kejadian = (laba_setelah - biaya_kejadian) < 0)

mc_ringkas <- mc %>% summarise(
  P_rugi_setelah_tutup      = mean(laba_setelah < 0),
  P_rugi_sebelum_tutup      = mean(laba_awal < 0),
  median_laba_setelah       = median(laba_setelah),
  median_biaya_kejadian     = median(biaya_kejadian),
  P_rugi_bulan_kejadian     = mean(rugi_bulan_kejadian)
)
write.csv(round(mc_ringkas, 4), file.path(OUT, "gt_ringkasan_mc.csv"), row.names = FALSE)

## ------------------------------------------------------------
## 7. Grafik 9 — laba jaringan vs % gerai tutup (3 panel f)
## ------------------------------------------------------------
t_laba$tipe_lbl <- factor(t_laba$tipe, levels = c("acak", "terlemah", "terkuat"),
                          labels = c("Acak", "Terlemah dulu", "Terkuat dulu"))
t_laba$f_lbl <- factor(sprintf("Beban tetap jaringan = %d%% dari kontribusi awal",
                               round(100 * t_laba$f)),
                       levels = sprintf("Beban tetap jaringan = %d%% dari kontribusi awal",
                                        round(100 * f_tetap)))

g9 <- ggplot(t_laba, aes(c_frac * 100, laba, colour = tipe_lbl)) +
  geom_hline(yintercept = 0, linewidth = .45, colour = "#333") +
  geom_line(linewidth = .95) +
  facet_wrap(~ f_lbl, ncol = 3) +
  scale_colour_manual(values = c("Acak" = "#1e6b6b", "Terlemah dulu" = "#5b8c3e",
                                 "Terkuat dulu" = "#b4552f"), name = NULL) +
  labs(title = "Franchisor dan gerai yang tutup: garis nol baru terlewati bila beban tetap jaringan besar",
       subtitle = "Alfamart · jaringan 100 gerai · laba bulanan jaringan vs persen gerai tutup",
       x = "Gerai tutup (% dari 100 gerai)", y = "Laba jaringan per bulan (juta rupiah)",
       caption = "Asumsi: omzet gerai ~ lognormal (median 250 jt), margin distribusi 3%, biaya layanan 0,5 jt/gerai, franchise fee Rp45 jt/5 th. Beban tetap jaringan = asumsi, bukan angka publik.") +
  tema
ggsave(file.path(OUT, "g9_gerai_tutup_laba.png"), g9, width = 12, height = 4.9, dpi = 200)

## ------------------------------------------------------------
## 8. Grafik 10 — ambang penutupan per beban tetap
## ------------------------------------------------------------
amb_plot <- amb_lengkap %>%
  mutate(c_plot = ifelse(is.na(c_ambang), 60, c_ambang * 100))

g10 <- ggplot(amb_plot, aes(factor(f * 100), c_plot,
                               fill = factor(tipe, levels = c("terlemah", "acak", "terkuat"),
                                              labels = c("Terlemah dulu", "Acak", "Terkuat dulu")))) +
  geom_col(position = position_dodge(.8), width = .72) +
  geom_hline(yintercept = 60, linetype = 3, colour = "#999") +
  geom_text(aes(label = label), position = position_dodge(.8),
            vjust = -0.4, size = 3.2, family = "DejaVu Sans") +
  scale_fill_manual(values = c("Terlemah dulu" = "#5b8c3e", "Acak" = "#1e6b6b",
                               "Terkuat dulu" = "#b4552f"), name = NULL) +
  scale_y_continuous(limits = c(0, 78)) +
  labs(title = "Makin besar beban tetap jaringan, makin sedikit gerai tutup yang dibutuhkan untuk membuat franchisor rugi",
       subtitle = "Ambang: persen gerai tutup sampai laba bulanan jaringan < 0 · Alfamart, 100 gerai",
       x = "Beban tetap jaringan (% dari kontribusi awal)", y = "Ambang gerai tutup (%)",
       caption = "Karena kontribusi tiap gerai positif, tanpa beban tetap jaringan franchisor tidak pernah rugi — berapa pun gerai yang tutup. Yang membuatnya rugi adalah beban yang tidak ikut mengecil.") +
  tema
ggsave(file.path(OUT, "g10_ambang_tutup.png"), g10, width = 10, height = 5.4, dpi = 200)

## ------------------------------------------------------------
## 9. Grafik 11 — biaya sekali kejadian
## ------------------------------------------------------------
g11 <- ggplot(per_gerai, aes(reorder(komponen, nilai), nilai)) +
  geom_col(fill = "#b4552f", width = .6) +
  geom_text(aes(label = sprintf("Rp %.1f jt", nilai)), hjust = -0.12,
            size = 3.5, family = "DejaVu Sans") +
  coord_flip() + scale_y_continuous(limits = c(0, max(per_gerai$nilai) * 1.25)) +
  labs(title = "Biaya yang menempel pada satu gerai yang tutup",
       subtitle = "Rata-rata jaringan 100 gerai · asumsi: piutang macet 10% omzet · rekrutmen mitra Rp10 jt · jeda pengganti 4 bulan",
       x = NULL, y = "Juta rupiah per gerai",
       caption = "Semua asumsi. Tidak ada angka publik tentang piutang macet atau biaya rekrutmen mitra.") +
  tema
ggsave(file.path(OUT, "g11_biaya_sekali.png"), g11, width = 10, height = 4.4, dpi = 200)

## ------------------------------------------------------------
## 10. Cetak ringkasan
## ------------------------------------------------------------
cat("\n=== KONTRIBUSI DASAR ===\n")
cat(sprintf("K0 (kontribusi bruto 100 gerai) : %.0f jt/bln\n", K0))
cat(sprintf("Kontribusi rata-rata per gerai   : %.1f jt/bln\n", mean(k)))
cat(sprintf("Omzet rata-rata per gerai        : %.0f jt\n", mean(omzet)))

cat("\n=== AMBANG ===\n"); print(amb_lengkap)
cat("\n=== BIAYA PER GERAI ===\n"); print(per_gerai)
cat("\n=== BIAYA TOTAL ===\n"); print(as.data.frame(total_kej))
cat("\n=== MONTE CARLO ===\n"); print(round(mc_ringkas, 4))
cat("\nselesai.\n")
