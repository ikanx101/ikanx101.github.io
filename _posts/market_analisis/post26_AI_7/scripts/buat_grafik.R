# =============================================================================
# buat_grafik.R
# Grafik & tabel untuk tulisan "Kenapa AI Selalu Menjawab Angka 7?"
# Bagian: uji Benford dan "ekor" data sintetis.
#
# CATATAN: semua data di sini adalah SIMULASI (bukan data responden asli,
# bukan pula keluaran AI sungguhan). Tujuannya ilustrasi:
#   1. "Data asli"  : pendapatan ~ lognormal (rentang lebar, ada ekor panjang)
#   2. "Gaya AI"    : pendapatan mengumpul di tengah & dibulatkan ke 250 ribu
#   3. "Usia"       : rentang sempit 18-60 tahun (Benford memang tak berlaku)
# Jika punya data sintetis buatan AI sungguhan, simpan sebagai
# data_sintetis_ai.csv (kolom: nominal) di folder ini; skrip akan memakainya
# sebagai pengganti simulasi "Gaya AI".
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2); library(knitr)
})

# folder output = folder post (satu tingkat di atas folder scripts)
arg_file <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT <- dirname(DIR_SKRIP)

BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#a3a3a3"
koma   <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
persen <- function(x, d = 1) paste0(koma(100 * x, d), "%")
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#555555", hjust = 0),
        axis.text = element_text(colour = "#555555"),
        strip.text = element_text(face = "bold", size = 12),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, nama, w = 11, h = 5.2) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}

# ---- fungsi inti (sama dengan yang ditampilkan di tulisan) ------------------
digit_pertama <- function(x) {
  x <- abs(x[!is.na(x) & x != 0])
  as.numeric(substr(formatC(x, format = "e", digits = 6), 1, 1))
}
benford <- log10(1 + 1/1:9)

# MAD (Nigrini) untuk digit pertama:
# < 0,006 sangat sesuai | 0,006-0,012 sesuai | 0,012-0,015 batas | > 0,015 tidak sesuai
vonis_mad <- function(m) cut(m, c(-Inf, 0.006, 0.012, 0.015, Inf),
                             c("Sangat sesuai", "Sesuai", "Batas", "Tidak sesuai"))

uji_benford <- function(x) {
  d    <- digit_pertama(x)
  obs  <- as.numeric(table(factor(d, levels = 1:9)))
  frek <- obs / length(d)
  chi  <- suppressWarnings(chisq.test(obs, p = benford))
  list(frek = frek,
       ringkas = tibble(n = length(d), chi_sq = unname(chi$statistic),
                        p_value = chi$p.value, mad = mean(abs(frek - benford))))
}

# ---- data simulasi -----------------------------------------------------------
set.seed(2026)
N <- 200
pendapatan_asli <- round(rlnorm(N, meanlog = log(6e6), sdlog = 1.1), -3)

f_ai <- file.path(DIR_SKRIP, "data_sintetis_ai.csv")
if (file.exists(f_ai)) {
  pendapatan_ai <- read.csv(f_ai)$nominal
  label_ai <- "Data sintetis AI"
  message("memakai data_sintetis_ai.csv")
} else {
  pendapatan_ai <- pmax(round(rnorm(N, mean = 8e6, sd = 2.5e6) / 250e3) * 250e3, 1e6)
  label_ai <- "Simulasi gaya AI"
}
usia <- sample(18:60, N, replace = TRUE)

set_data <- list(pendapatan_asli, pendapatan_ai, usia)
names(set_data) <- c("Simulasi data asli\n(pendapatan, lognormal)",
                     paste0(label_ai, "\n(pendapatan, mengumpul & bulat)"),
                     "Usia responden\n(rentang sempit 18-60)")

hasil <- lapply(set_data, uji_benford)

# ---- Grafik 1: digit pertama vs Benford ----------------------------------------
df_digit <- bind_rows(lapply(names(hasil), function(nm)
  tibble(data = nm, digit = 1:9, observasi = hasil[[nm]]$frek, benford = benford))) %>%
  mutate(data = factor(data, levels = names(set_data)))

g1 <- ggplot(df_digit, aes(factor(digit))) +
  geom_col(aes(y = observasi, fill = "Observasi"), width = 0.7) +
  geom_line(aes(y = benford, group = 1, colour = "Benford"), linewidth = 1) +
  geom_point(aes(y = benford, colour = "Benford"), size = 2) +
  geom_hline(yintercept = 1/9, linetype = "dashed", colour = ABU) +
  facet_wrap(~data) +
  scale_fill_manual(values = c(Observasi = BIRU)) +
  scale_colour_manual(values = c(Benford = MERAH)) +
  scale_y_continuous(labels = function(x) persen(x, 0)) +
  labs(title = "Sebaran digit pertama vs Benford's Law",
       subtitle = paste0("Masing-masing ", N, " baris data simulasi. Garis putus-putus = 11,1% (merata)."),
       x = "Digit pertama", y = NULL,
       caption = "Sumber: simulasi penulis (buat_grafik.R). Bukan data responden asli.") +
  tema
simpan(g1, "benford-digit-pertama.png")

# ---- Grafik 2: ekor sebaran -----------------------------------------------------
df_ekor <- bind_rows(
  tibble(data = "Simulasi data asli", nilai = pendapatan_asli),
  tibble(data = label_ai, nilai = pendapatan_ai)) %>%
  mutate(data = factor(data, levels = c("Simulasi data asli", label_ai)))

g2 <- ggplot(df_ekor, aes(nilai / 1e6, fill = data)) +
  geom_histogram(bins = 30, colour = "white", alpha = 0.9) +
  facet_wrap(~data, ncol = 1) +
  scale_x_log10(breaks = c(0.5, 1, 2, 5, 10, 20, 50, 100),
                labels = function(x) ifelse(x < 1, koma(x, 1), koma(x, 0))) +
  scale_fill_manual(values = setNames(c(BIRU, MERAH), levels(df_ekor$data)), guide = "none") +
  labs(title = "Data asli punya ekor, data sintetis mengumpul di tengah",
       subtitle = "Pendapatan per bulan (juta rupiah, skala log), 200 baris per kelompok",
       x = "Pendapatan (juta Rp, skala log)", y = "Jumlah responden",
       caption = "Sumber: simulasi penulis (buat_grafik.R). Bukan data responden asli.") +
  tema
simpan(g2, "ekor-data-sintetis.png", w = 10, h = 6.5)

# ---- Tabel 1: hasil uji Benford ---------------------------------------------------
tabel_uji <- bind_rows(lapply(names(hasil), function(nm)
  mutate(hasil[[nm]]$ringkas, data = gsub("\n", " ", nm)))) %>%
  transmute(Data = data, n,
            `Chi-square` = koma(chi_sq, 1),
            `p-value` = ifelse(p_value < 0.001, "< 0,001", koma(p_value, 3)),
            MAD = koma(mad, 4),
            `Vonis (MAD Nigrini)` = as.character(vonis_mad(mad)))

# ---- Tabel 2: ringkasan ekor -----------------------------------------------------
ringkas_ekor <- function(x) tibble(
  `Min` = min(x), `P5` = quantile(x, .05), `Median` = median(x),
  `P95` = quantile(x, .95), `Maks` = max(x), `Maks / Median` = max(x) / median(x))
tabel_ekor <- bind_rows(
  mutate(ringkas_ekor(pendapatan_asli), Data = "Simulasi data asli"),
  mutate(ringkas_ekor(pendapatan_ai), Data = label_ai)) %>%
  mutate(across(Min:Maks, ~ koma(.x / 1e6, 1)), `Maks / Median` = paste0(koma(`Maks / Median`, 1), "x")) %>%
  select(Data, everything())

md <- c("<!-- Tabel 1: uji Benford -->",
        kable(tabel_uji, format = "pipe", align = c("l", "r", "r", "r", "r", "l")),
        "", "<!-- Tabel 2: ekor sebaran (juta Rp) -->",
        kable(tabel_ekor, format = "pipe", align = c("l", rep("r", 6))))
writeLines(md, file.path(DIR_SKRIP, "tabel_markdown.txt"))
cat(md, sep = "\n")
