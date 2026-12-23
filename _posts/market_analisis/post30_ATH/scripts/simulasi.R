# =============================================================================
# simulasi.R
# Grafik & tabel untuk tulisan "Mundur dari 2035"
# Semua data di sini FIKTIF (dummy): perusahaan "PT Kira-Kira Makmur",
# merek minuman serbuk "Sejuk". Tidak mewakili perusahaan mana pun.
#
# Menjalankan:  Rscript simulasi.R
# Luaran: PNG di folder induk (post30_ATH/), tabel markdown di scripts/tabel_markdown.txt
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2); library(scales); library(patchwork)
})

arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT       <- dirname(DIR_SKRIP)

# ---- palet & tema -----------------------------------------------------------
BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#9aa5b1"; HIJAU <- "#2e8b57"; OREN <- "#e08a1e"
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#555555", hjust = 0, size = 9),
        axis.text = element_text(colour = "#555555"),
        strip.text = element_text(face = "bold", size = 12),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, nama, w = 11, h = 5.6) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
koma <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
CAP <- "Data fiktif (dummy) untuk ilustrasi. Merek 'Sejuk' dan PT Kira-Kira Makmur tidak nyata."

TABEL <- file.path(DIR_SKRIP, "tabel_markdown.txt")
cat("", file = TABEL)
tulis_tabel <- function(df, judul) {
  baris <- c(paste0("### ", judul), "",
             paste0("| ", paste(names(df), collapse = " | "), " |"),
             paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
             apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")), "", "")
  cat(baris, file = TABEL, sep = "\n", append = TRUE)
}

# =============================================================================
# 1. Data sejarah 2017-2026 (fiktif)
#    sachet = populasi target x penetrasi x frekuensi
# =============================================================================
TARGET   <- 1000      # juta sachet di 2035
TAHUN_T  <- 2035
TUMBUH_POP <- 0.01    # populasi target tumbuh 1% per tahun

sejarah <- tibble(
  tahun   = 2017:2026,
  serving = c(600, 640, 690, 650, 740, 820, 775, 735, 715, 700),          # juta sachet
  frek    = c(48, 49, 50, 47, 50, 53, 52, 51, 50.5, 50)                    # sachet / pengguna / tahun
) |>
  mutate(populasi = 140 / (1 + TUMBUH_POP)^(2026 - tahun),                 # juta orang
         pengguna = serving / frek,                                        # juta orang
         penetrasi = pengguna / populasi,
         tumbuh = serving / lag(serving) - 1)

ATH      <- max(sejarah$serving)
TAHUN_ATH <- sejarah$tahun[which.max(sejarah$serving)]
s26      <- filter(sejarah, tahun == 2026)
pop35    <- s26$populasi * (1 + TUMBUH_POP)^(TAHUN_T - 2026)
n_tahun  <- TAHUN_T - 2026
cagr_perlu <- (TARGET / s26$serving)^(1 / n_tahun) - 1
rata_tumbuh <- mean(sejarah$tumbuh, na.rm = TRUE)

message(sprintf("ATH %d = %d | 2026 = %d | perlu CAGR %.2f%% | rata-rata histori %.2f%%",
                TAHUN_ATH, ATH, s26$serving, 100 * cagr_perlu, 100 * rata_tumbuh))

tulis_tabel(sejarah |>
              transmute(Tahun = tahun,
                        `Populasi target (juta)` = koma(populasi, 1),
                        `Penetrasi` = paste0(koma(100 * penetrasi, 1), "%"),
                        `Frekuensi (sachet/pengguna/thn)` = koma(frek, 1),
                        `Sachet (juta)` = koma(serving),
                        `Pertumbuhan` = ifelse(is.na(tumbuh), "-", paste0(koma(100 * tumbuh, 1), "%"))),
            "Tabel 1. Sejarah fiktif merek Sejuk")

# =============================================================================
# Grafik 1: sejarah + ATH + target + proyeksi "jalan seperti biasa"
# =============================================================================
biasa <- tibble(tahun = 2026:TAHUN_T,
                serving = s26$serving * (1 + rata_tumbuh)^(tahun - 2026))
perlu <- tibble(tahun = 2026:TAHUN_T,
                serving = s26$serving * (1 + cagr_perlu)^(tahun - 2026))

g1 <- ggplot() +
  geom_hline(yintercept = ATH, linetype = "dotted", colour = ABU) +
  annotate("text", x = 2017, y = ATH + 18, label = paste0("ATH ", TAHUN_ATH, ": ", ATH, " juta"),
           hjust = 0, colour = "#555555", size = 3.8) +
  geom_line(data = sejarah, aes(tahun, serving), colour = BIRU, linewidth = 1.2) +
  geom_point(data = sejarah, aes(tahun, serving), colour = BIRU, size = 2.4) +
  geom_line(data = biasa, aes(tahun, serving), colour = ABU, linewidth = 1, linetype = "dashed") +
  geom_line(data = perlu, aes(tahun, serving), colour = MERAH, linewidth = 1, linetype = "dashed") +
  geom_point(aes(TAHUN_T, TARGET), colour = MERAH, size = 4) +
  annotate("text", x = TAHUN_T, y = TARGET + 30, label = "Target 2035:\n1.000 juta",
           colour = MERAH, fontface = "bold", size = 3.8) +
  annotate("text", x = TAHUN_T + 0.2, y = tail(biasa$serving, 1) + 45,
           label = paste0("Jalan seperti biasa\n(", koma(100 * rata_tumbuh, 1), "%/thn): ",
                          koma(tail(biasa$serving, 1)), " juta"),
           hjust = 0, colour = "#555555", size = 3.5) +
  annotate("text", x = 2030.5, y = 905,
           label = paste0("Jalur yang dibutuhkan:\n", koma(100 * cagr_perlu, 1), "% per tahun"),
           colour = MERAH, size = 3.6) +
  scale_x_continuous(breaks = seq(2017, TAHUN_T, 2), limits = c(2017, TAHUN_T + 2.6)) +
  scale_y_continuous(labels = label_number(big.mark = ".", decimal.mark = ","), limits = c(550, 1080)) +
  labs(title = "Dari mana kita berangkat, dan ke mana kita ingin sampai",
       subtitle = "Penjualan merek Sejuk (juta sachet per tahun)",
       x = NULL, y = NULL, caption = CAP) +
  tema + theme(panel.grid.major.x = element_blank())
simpan(g1, "g1-jurang-target.png")

# =============================================================================
# 2. Membalik alur: 1.000 juta sachet dipecah menjadi penetrasi x frekuensi
# =============================================================================
pen_max  <- max(sejarah$penetrasi); frek_max <- max(sejarah$frek)
skenario <- tibble(
  Skenario = c("Hari ini (2026)", "A. Semua dari pengguna baru", "B. Semua dari minum lebih sering",
               "C. Campuran"),
  penetrasi = c(s26$penetrasi, TARGET / (pop35 * s26$frek), s26$penetrasi, 0.12),
  frek      = c(s26$frek, s26$frek, TARGET / (pop35 * s26$penetrasi), NA),
  populasi  = c(s26$populasi, pop35, pop35, pop35)
) |>
  mutate(frek = ifelse(is.na(frek), TARGET / (populasi * penetrasi), frek),
         serving = populasi * penetrasi * frek)

tulis_tabel(skenario |>
              transmute(Skenario,
                        `Populasi target (juta)` = koma(populasi, 1),
                        Penetrasi = paste0(koma(100 * penetrasi, 1), "%"),
                        `Frekuensi` = koma(frek, 1),
                        `Sachet (juta)` = koma(serving),
                        `Dibanding rekor sejarah` = c("-",
                          paste0("Penetrasi ", koma(100 * (penetrasi[2] / pen_max - 1), 0), "% di atas rekor"),
                          paste0("Frekuensi ", koma(100 * (frek[3] / frek_max - 1), 0), "% di atas rekor"),
                          paste0("Penetrasi ", koma(100 * (penetrasi[4] / pen_max - 1), 0), "%, frekuensi ",
                                 koma(100 * (frek[4] / frek_max - 1), 0), "% vs rekor"))),
            "Tabel 2. Tiga cara (di atas kertas) mencapai 1.000 juta sachet di 2035")

# =============================================================================
# Grafik 2: peta kombinasi penetrasi x frekuensi
# =============================================================================
grid <- expand_grid(penetrasi = seq(0.08, 0.15, length.out = 120),
                    frek = seq(40, 70, length.out = 120)) |>
  mutate(serving = pop35 * penetrasi * frek)
garis_target <- tibble(frek = seq(40, 70, length.out = 200)) |>
  mutate(penetrasi = TARGET / (pop35 * frek)) |> filter(penetrasi >= 0.08, penetrasi <= 0.15)

titik <- skenario |> mutate(lbl = c("Hari ini", "A", "B", "C"))
g2 <- ggplot(grid, aes(penetrasi, frek)) +
  geom_raster(aes(fill = serving), alpha = 0.85) +
  scale_fill_gradient2(low = "#f3d6d6", mid = "#f7f7f7", high = "#cfe3f7", midpoint = TARGET,
                       labels = label_number(big.mark = ".", decimal.mark = ","), name = "Sachet 2035 (juta)") +
  annotate("rect", xmin = min(sejarah$penetrasi), xmax = pen_max,
           ymin = min(sejarah$frek), ymax = frek_max,
           fill = NA, colour = "#555555", linetype = "dashed") +
  annotate("text", x = min(sejarah$penetrasi), y = min(sejarah$frek) - 1,
           label = "Kotak = wilayah yang pernah\ndicapai dalam sejarah 2017-2026",
           hjust = 0, vjust = 1, size = 3.3, colour = "#555555") +
  geom_line(data = garis_target, aes(penetrasi, frek), colour = MERAH, linewidth = 1.3) +
  annotate("text", x = 0.140, y = 56, label = "Garis target\n1.000 juta",
           colour = MERAH, fontface = "bold", size = 3.6) +
  geom_point(data = titik, aes(penetrasi, frek), size = 3.6,
             colour = c(BIRU, OREN, OREN, HIJAU)) +
  geom_text(data = titik, aes(penetrasi, frek, label = lbl), nudge_y = 1.6, nudge_x = 0.0012, fontface = "bold", size = 4) +
  scale_x_continuous(labels = label_percent(accuracy = 1), expand = c(0, 0)) +
  scale_y_continuous(expand = c(0, 0)) +
  labs(title = "Semua titik di garis merah menghasilkan 1.000 juta sachet",
       subtitle = "Penetrasi (berapa persen orang yang minum Sejuk) vs frekuensi (berapa kali setahun), tahun 2035",
       x = "Penetrasi", y = "Frekuensi (sachet per pengguna per tahun)", caption = CAP) +
  tema + theme(legend.position = "right", legend.title = element_text(size = 10))
simpan(g2, "g2-peta-kombinasi.png", h = 6.2)

# =============================================================================
# 3. Jalur tahunan skenario C: angka tiap tahun adalah HASIL hitungan
# =============================================================================
jalur <- tibble(tahun = 2026:TAHUN_T) |>
  mutate(t = (tahun - 2026) / n_tahun,
         populasi  = s26$populasi * (1 + TUMBUH_POP)^(tahun - 2026),
         penetrasi = s26$penetrasi + t * (skenario$penetrasi[4] - s26$penetrasi),
         frek      = s26$frek + t * (skenario$frek[4] - s26$frek),
         pengguna  = populasi * penetrasi,
         serving   = pengguna * frek,
         tumbuh    = serving / lag(serving) - 1)

tulis_tabel(jalur |>
              transmute(Tahun = tahun,
                        `Populasi target (juta)` = koma(populasi, 1),
                        Penetrasi = paste0(koma(100 * penetrasi, 2), "%"),
                        `Pengguna (juta)` = koma(pengguna, 1),
                        Frekuensi = koma(frek, 1),
                        `Sachet (juta)` = koma(serving),
                        Pertumbuhan = ifelse(is.na(tumbuh), "-", paste0(koma(100 * tumbuh, 1), "%"))),
            "Tabel 3. Jalur tahunan skenario C (angka sachet = hasil perkalian)")

komp <- bind_rows(
  sejarah |> transmute(tahun, Penetrasi = penetrasi, Frekuensi = frek, jenis = "Sejarah"),
  jalur   |> transmute(tahun, Penetrasi = penetrasi, Frekuensi = frek, jenis = "Rencana (skenario C)")
) |> pivot_longer(c(Penetrasi, Frekuensi), names_to = "komponen") |>
  mutate(komponen = factor(komponen, c("Penetrasi", "Frekuensi")))
rekor <- tibble(komponen = factor(c("Penetrasi", "Frekuensi"), c("Penetrasi", "Frekuensi")),
                v = c(pen_max, frek_max))

g3 <- ggplot(komp, aes(tahun, value, colour = jenis, linetype = jenis)) +
  geom_hline(data = rekor, aes(yintercept = v), colour = ABU, linetype = "dotted") +
  geom_line(linewidth = 1.1) + geom_point(size = 1.8) +
  facet_wrap(~komponen, scales = "free_y") +
  scale_colour_manual(values = c("Sejarah" = BIRU, "Rencana (skenario C)" = HIJAU)) +
  scale_linetype_manual(values = c("Sejarah" = "solid", "Rencana (skenario C)" = "dashed")) +
  scale_x_continuous(breaks = seq(2017, 2035, 3)) +
  scale_y_continuous(labels = function(x) ifelse(x < 1, percent(x, accuracy = 0.1), koma(x))) +
  labs(title = "Skenario C: dua mesin harus kembali ke rekor lamanya, lalu bertahan di sana",
       subtitle = "Garis titik-titik abu-abu = rekor tertinggi dalam sejarah 2017-2026",
       x = NULL, y = NULL, caption = CAP) +
  tema
simpan(g3, "g3-jalur-komponen.png")

# =============================================================================
# 4. Seberapa masuk akal? Simulasi "kalau tahun-tahun ke depan mirip masa lalu"
# =============================================================================
set.seed(2035)
N <- 10000
tumbuh_hist <- na.omit(sejarah$tumbuh)
sim <- replicate(N, s26$serving * prod(1 + sample(tumbuh_hist, n_tahun, replace = TRUE)))
p_tembus  <- mean(sim >= TARGET)
p_ath     <- mean(sim >= ATH)
message(sprintf("Peluang >= target: %.1f%% | peluang >= ATH lama: %.1f%%", 100 * p_tembus, 100 * p_ath))

g4 <- ggplot(tibble(x = sim), aes(x)) +
  geom_histogram(aes(fill = x >= TARGET), binwidth = 25, boundary = TARGET, colour = "white") +
  scale_fill_manual(values = c(`FALSE` = ABU, `TRUE` = HIJAU), guide = "none") +
  geom_vline(xintercept = TARGET, colour = MERAH, linewidth = 1.1) +
  geom_vline(xintercept = ATH, colour = "#555555", linetype = "dotted") +
  annotate("text", x = TARGET + 15, y = Inf, vjust = 1.5, hjust = 0, colour = MERAH, fontface = "bold",
           label = paste0("Target 1.000 juta\nTembus: ", koma(100 * p_tembus), "% dari simulasi")) +
  annotate("text", x = ATH - 15, y = Inf, vjust = 1.5, hjust = 1, colour = "#555555",
           label = paste0("ATH lama ", ATH, " juta\nTerlampaui: ", koma(100 * p_ath), "%")) +
  scale_x_continuous(labels = label_number(big.mark = ".", decimal.mark = ","), limits = c(300, 1800)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.28))) +
  labs(title = "Kalau 9 tahun ke depan mirip 9 tahun ke belakang, di mana kita mendarat di 2035?",
       subtitle = paste0(koma(N), " kali simulasi: setiap tahun, pertumbuhan diundi dari pertumbuhan yang pernah terjadi 2018-2026"),
       x = "Sachet 2035 (juta)", y = "Banyaknya simulasi", caption = CAP) +
  tema + theme(panel.grid.major.x = element_blank())
simpan(g4, "g4-peluang-tembus.png")

# =============================================================================
# Grafik 5: pertumbuhan per tahun - yang pernah terjadi vs yang dibutuhkan
# =============================================================================
g5 <- ggplot(filter(sejarah, !is.na(tumbuh)), aes(factor(tahun), tumbuh)) +
  geom_col(aes(fill = tumbuh >= cagr_perlu), width = 0.65) +
  scale_fill_manual(values = c(`FALSE` = ABU, `TRUE` = BIRU), guide = "none") +
  geom_hline(yintercept = cagr_perlu, colour = MERAH, linewidth = 1.1) +
  geom_hline(yintercept = 0, colour = "#555555") +
  annotate("text", x = 5.6, y = cagr_perlu + 0.022, hjust = 0, colour = MERAH, fontface = "bold",
           label = paste0("Dibutuhkan: +", koma(100 * cagr_perlu, 1), "% setiap tahun,\n9 tahun berturut-turut")) +
  geom_text(aes(label = paste0(ifelse(tumbuh > 0, "+", ""), koma(100 * tumbuh, 1), "%"),
                vjust = ifelse(tumbuh > 0, -0.4, 1.3)), size = 3.6) +
  scale_y_continuous(labels = label_percent(accuracy = 1), limits = c(-0.09, 0.17)) +
  labs(title = paste0("Dalam 9 tahun terakhir, Sejuk ", sum(tumbuh_hist >= cagr_perlu),
                      " kali tumbuh di atas angka yang dibutuhkan,\ndan tidak pernah lebih dari 2 tahun berturut-turut"),
       subtitle = "Pertumbuhan sachet dibanding tahun sebelumnya",
       x = NULL, y = NULL, caption = CAP) +
  tema + theme(panel.grid.major.x = element_blank(), plot.title = element_text(size = 13.5, face = "bold"))
simpan(g5, "g5-pertumbuhan-tahunan.png")

# ringkasan angka penting untuk narasi
cat(sprintf(paste0("\n### Angka kunci\n\n- ATH: %d juta (%d)\n- 2026: %d juta\n- Populasi target 2035: %s juta\n",
                   "- CAGR dibutuhkan: %s%%\n- Rata-rata pertumbuhan histori: %s%%\n- Jalan seperti biasa 2035: %s juta\n",
                   "- Peluang tembus target (simulasi): %s%%\n- Peluang lewat ATH lama: %s%%\n",
                   "- Rekor penetrasi: %s%% | rekor frekuensi: %s\n"),
            ATH, TAHUN_ATH, s26$serving, koma(pop35, 1), koma(100 * cagr_perlu, 2), koma(100 * rata_tumbuh, 2),
            koma(tail(biasa$serving, 1)), koma(100 * p_tembus, 1), koma(100 * p_ath, 1),
            koma(100 * pen_max, 1), koma(frek_max, 1)),
    file = TABEL, append = TRUE)
message("tabel: ", TABEL)
