# =============================================================================
# simulasi.R
# Simulasi untuk tulisan
# "Sepuluh Orang Cukup? Simulasi untuk Menjawab Pertanyaan yang Sering
#  Muncul di Ruang Rapat"
#
# Semua angka di tulisan ini dihasilkan dari skrip ini. Tidak ada angka
# yang dikarang: setiap tabel dan grafik dihitung dari simulasi Monte Carlo
# dengan set.seed yang tetap, sehingga hasilnya bisa diulang persis.
#
# Keluaran (grafik):
#   g1-sebaran-hasil.png        sebaran hasil survei kecil
#   g2-lebar-selang.png         lebar selang vs jumlah responden
#   g3-arah-salah.png           peluang menyimpulkan arah yang keliru
#   g4-prior-dominan.png        seberapa besar prior menggeser kesimpulan
#   g5-segmentasi.png           memecah sampel = kembali ke titik awal
#   g6-kekuatan-deteksi.png     peluang mendeteksi perubahan antar gelombang
#
# Keluaran (tabel, disimpan sebagai CSV di folder scripts):
#   t1-presisi.csv
#   t2-nol-kejadian.csv
#   t3-arah-salah.csv
#   t4-prior.csv
#   t5-kekuatan.csv
#   t6-perbandingan-n.csv
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2)
  library(knitr); library(scales)
})

arg_file <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT <- dirname(DIR_SKRIP)          # folder post, satu tingkat di atas scripts/

BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#9aa5b1"; HIJAU <- "#2e8b57"
ORANGE <- "#d9822b"

koma <- function(x, d = 1)
  formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
pct  <- function(x, d = 1) paste0(koma(100 * x, d), "%")

tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#555555", hjust = 0),
        axis.text = element_text(colour = "#555555"),
        legend.position = "top", legend.title = element_blank())

simpan <- function(g, nama, w = 11, h = 5.4) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
tulis_csv <- function(d, nama) {
  write.csv(d, file.path(DIR_SKRIP, nama), row.names = FALSE)
  message("tersimpan: ", nama)
}

# ---------------------------------------------------------------------------
# Fungsi selang kepercayaan Wilson — dipakai di seluruh skrip.
# Dipilih karena lebih baik daripada rumus klasik pada n kecil dan pada
# proporsi yang mendekati 0% atau 100%.
# ---------------------------------------------------------------------------
wilson <- function(x, n, conf = 0.95) {
  z <- qnorm(1 - (1 - conf) / 2)
  p <- x / n
  den <- 1 + z^2 / n
  pusat <- (p + z^2 / (2 * n)) / den
  setengah <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / den
  c(lo = pusat - setengah, hi = pusat + setengah)
}

set.seed(20261204)          # tanggal tulisan ini ditulis

# ===========================================================================
# 1. TABEL PRESISI — berapa lebar selang untuk berbagai jumlah responden
# ===========================================================================
n_grid <- c(10, 20, 30, 50, 75, 97, 150, 250, 400, 1000)

t1 <- tibble(n = n_grid) %>%
  mutate(
    # kasus terburuk: proporsi sebenarnya 50% (selang paling lebar)
    se_50  = sqrt(0.25 / n),
    galat_50 = 1.96 * se_50,
    # contoh konkret pada 60% jawaban "ya"
    x_60   = round(0.6 * n),
    lo_60  = purrr::map2_dbl(x_60, n, ~ wilson(.x, .y)[1]),
    hi_60  = purrr::map2_dbl(x_60, n, ~ wilson(.x, .y)[2]),
    lebar_60 = hi_60 - lo_60,
    # berapa poin satu orang menggeser hasil
    satu_orang = 100 / n
  ) %>%
  transmute(n,
            `Galat baku` = koma(100 * se_50),
            `Selang 95% (p=50%)` = paste0("±", koma(100 * galat_50)),
            `Selang 95% bila 60% "ya"` = paste0(koma(100 * lo_60), "% – ", koma(100 * hi_60), "%"),
            `Lebar selang` = paste0(koma(100 * lebar_60), " poin"),
            `1 orang menggeser` = paste0(koma(satu_orang, 1), " poin"))

cat("\n=== T1. Presisi menurut jumlah responden ===\n")
print(kable(t1, format = "pipe"))
tulis_csv(t1, "t1-presisi.csv")

# ===========================================================================
# 2. SEBARAN HASIL — satu survei kecil, hasilnya bisa ke mana saja
# ===========================================================================
p_true <- 0.60
ukuran <- c(10, 30, 97)
NSIM   <- 4000

sim1 <- purrr::map_dfr(ukuran, function(nn) {
  tibble(n = nn, phat = rbinom(NSIM, nn, p_true) / nn)
})

ringkas1 <- sim1 %>%
  group_by(n) %>%
  summarise(rata = mean(phat),
            q05  = quantile(phat, 0.05),
            q95  = quantile(phat, 0.95),
            .groups = "drop") %>%
  mutate(rentang80 = q95 - q05)

cat("\n=== T2. Sebaran hasil bila nilai sebenarnya 60% ===\n")
print(kable(ringkas1 %>% mutate(across(where(is.numeric), ~koma(.x, 3))), format = "pipe"))

g1 <- ggplot(sim1, aes(x = phat)) +
  geom_histogram(aes(fill = factor(n)), binwidth = 0.05,
                 colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = p_true, linetype = "dashed", colour = MERAH, linewidth = 0.9) +
  annotate("text", x = p_true, y = Inf, label = "nilai sebenarnya: 60%",
           vjust = 1.6, hjust = -0.06, colour = MERAH, size = 3.8) +
  facet_wrap(~ paste0("n = ", n), ncol = 1, scales = "free_y") +
  scale_fill_manual(values = c(BIRU, HIJAU, ORANGE), guide = "none") +
  scale_x_continuous(labels = percent_format(accuracy = 1), limits = c(0, 1.02),
                     oob = scales::oob_keep) +
  labs(title = "Survei 10 orang memberi jawaban yang bisa ke mana saja",
       subtitle = paste0("4.000 kali pengambilan sampel acak dari populasi yang sama, ",
                         "nilai sebenarnya 60%"),
       x = "Hasil yang terukur", y = "Frekuensi",
       caption = "Sumber: simulasi Monte Carlo (4.000 ulangan per ukuran sampel)") +
  tema
simpan(g1, "g1-sebaran-hasil.png", w = 10, h = 7.5)

# ===========================================================================
# 3. LEBAR SELANG vs JUMLAH RESPONDEN
# ===========================================================================
kurva <- tibble(n = seq(10, 500, by = 5)) %>%
  mutate(lebar = 2 * 1.96 * sqrt(0.25 / n) * 100)

titik <- tibble(n = c(10, 30, 97, 150)) %>%
  mutate(lebar = 2 * 1.96 * sqrt(0.25 / n) * 100)

g2 <- ggplot(kurva, aes(x = n, y = lebar)) +
  geom_line(colour = BIRU, linewidth = 1.2) +
  geom_point(data = titik, colour = MERAH, size = 3) +
  geom_text(data = titik, aes(label = paste0("n=", n, "\n±", koma(lebar / 2, 0), " poin")),
            vjust = -0.6, size = 3.4, colour = MERAH, lineheight = 0.9) +
  scale_x_continuous(breaks = c(10, 30, 50, 100, 200, 300, 400, 500)) +
  expand_limits(y = c(0, 92)) +
  scale_y_continuous(breaks = seq(0, 80, 20)) +
  labs(title = "Menambah responden mempersempit selang — tapi tidak secepat yang dibayangkan",
       subtitle = "Untuk memangkas lebar selang menjadi separuh, jumlah responden harus dikalikan empat",
       x = "Jumlah responden", y = "Lebar selang 95% (poin persentase)",
       caption = "Kasus terburuk (proporsi sebenarnya 50%)") +
  tema
simpan(g2, "g2-lebar-selang.png")

# ===========================================================================
# 4. PELUANG MENYIMPULKAN ARAH YANG KELIRU
#    Nilai sebenarnya 40%; berapa sering sampel memberi angka di atas 50%?
# ===========================================================================
p_arah <- 0.40
NSIM2  <- 20000

t3 <- tibble(n = c(10, 30, 50, 97, 150, 400)) %>%
  rowwise() %>%
  mutate(
    peluang_arah_salah = mean(rbinom(NSIM2, n, p_arah) / n > 0.50),
    # peluang hasil meleset lebih dari 10 poin dari nilai sebenarnya
    peluang_meleset_10 = mean(abs(rbinom(NSIM2, n, p_arah) / n - p_arah) > 0.10)
  ) %>%
  ungroup()

cat("\n=== T3. Peluang salah arah (nilai sebenarnya 40%, ambang 50%) ===\n")
print(kable(t3 %>%
              transmute(n,
                        `Peluang menyimpulkan "di atas 50%"` = pct(peluang_arah_salah),
                        `Peluang meleset >10 poin` = pct(peluang_meleset_10)),
            format = "pipe"))
tulis_csv(t3 %>% mutate(across(where(is.numeric), ~round(.x, 4))), "t3-arah-salah.csv")

g3 <- t3 %>%
  select(n, peluang_arah_salah) %>%
  ggplot(aes(x = factor(n), y = peluang_arah_salah)) +
  geom_col(fill = MERAH, width = 0.62) +
  geom_text(aes(label = pct(peluang_arah_salah)), vjust = -0.5, size = 3.6) +
  scale_y_continuous(labels = percent_format(accuracy = 1),
                     limits = c(0, max(t3$peluang_arah_salah) * 1.25)) +
  labs(title = "Dengan sampel kecil, arah kesimpulan pun bisa terbalik",
       subtitle = "Nilai sebenarnya 40%, tetapi sampel memberi angka di atas 50%",
       x = "Jumlah responden", y = "Peluang kesimpulan salah arah",
       caption = "20.000 ulangan simulasi per ukuran sampel") +
  tema
simpan(g3, "g3-arah-salah.png", w = 10, h = 5)

# ===========================================================================
# 5. SEBERAPA BESAR PRIOR MENGGESER KESIMPULAN (BAYESIAN)
# ===========================================================================
prior <- tribble(
  ~nama,        ~a,  ~b,
  "Datar",       1,   1,
  "Hati-hati",   2,   2,
  "Pesimis",     2,   8,
  "Optimis",     8,   2
)

data_uji <- tribble(
  ~skenario, ~x,  ~n,
  "6 dari 10",  6, 10,
  "18 dari 30", 18, 30,
  "54 dari 97", 54, 97
)

t4 <- data_uji %>%
  crossing(prior) %>%
  rowwise() %>%
  mutate(
    a_post = a + x, b_post = b + n - x,
    rata    = a_post / (a_post + b_post),
    lo      = qbeta(0.025, a_post, b_post),
    hi      = qbeta(0.975, a_post, b_post),
    p_di_atas_50 = 1 - pbeta(0.5, a_post, b_post)
  ) %>%
  ungroup()

cat("\n=== T4. Sensitivitas prior pada jumlah data berbeda ===\n")
print(kable(t4 %>%
              mutate(kunci = paste0(skenario, " · ", nama)) %>%
              select(kunci, rata, lo, hi, p_di_atas_50) %>%
              mutate(across(c(rata, lo, hi, p_di_atas_50), ~koma(.x, 3))),
            format = "pipe"))
tulis_csv(t4 %>% mutate(across(c(rata, lo, hi, p_di_atas_50), ~round(.x, 4))), "t4-prior.csv")

rentang_prior <- t4 %>%
  group_by(skenario) %>%
  summarise(geser = max(rata) - min(rata), .groups = "drop")

cat("\n=== rentang kesimpulan akibat ganti prior (poin) ===\n")
print(kable(rentang_prior %>% mutate(geser = koma(100 * geser, 1)), format = "pipe"))

# kurva posterior: tiga skenario (10, 30, 97 orang) x tiga dugaan awal
# label sengaja memakai bahasa sehari-hari, bukan istilah statistik
grid_p <- seq(0.01, 0.99, length.out = 400)

kurva_post <- t4 %>%
  filter(skenario %in% c("6 dari 10", "18 dari 30", "54 dari 97"),
         nama %in% c("Datar", "Pesimis", "Optimis")) %>%
  mutate(nama = recode(nama,
                       "Datar"    = "Netral (tanpa dugaan)",
                       "Pesimis"  = "Sudah merasa buruk",
                       "Optimis"  = "Sudah merasa bagus"),
         skenario = recode(skenario,
                           "6 dari 10"  = "10 orang",
                           "18 dari 30" = "30 orang",
                           "54 dari 97" = "97 orang")) %>%
  rowwise() %>%
  mutate(p = list(grid_p), dens = list(dbeta(grid_p, a_post, b_post))) %>%
  unnest(c(p, dens)) %>%
  ungroup() %>%
  mutate(skenario = factor(skenario, levels = c("10 orang", "30 orang", "97 orang")),
         nama = factor(nama, levels = c("Netral (tanpa dugaan)",
                                        "Sudah merasa buruk",
                                        "Sudah merasa bagus")))

g4 <- ggplot(kurva_post, aes(x = p, y = dens, colour = nama)) +
  geom_line(linewidth = 1.1) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = ABU, linewidth = 0.9) +
  facet_wrap(~ skenario) +
  scale_colour_manual(values = c(ABU, MERAH, BIRU)) +
  scale_x_continuous(labels = percent_format(accuracy = 1)) +
  scale_y_continuous(labels = NULL) +
  labs(title = "Dengan 10 orang, yang menentukan justru dugaan awal — bukan datanya",
       subtitle = paste0("Datanya sama persis: 6 dari 10, 18 dari 30, 54 dari 97. ",
                         "Makin banyak responden, makin kecil pengaruh dugaan awal."),
       x = "Nilai sebenarnya yang mungkin", y = NULL,
       caption = "Garis putus-putus: batas 50% (mayoritas)") +
  tema
simpan(g4, "g4-prior-dominan.png", w = 13, h = 4.9)

# ===========================================================================
# 6. MEMECAH SAMPEL = KEMBALI KE TITIK AWAL
# ===========================================================================
t5_seg <- tibble(skenario = c("30 orang, dilihat total", "30 orang, dipecah 3 segmen"),
                 n_sel = c(30, 10)) %>%
  mutate(lebar = 2 * 1.96 * sqrt(0.25 / n_sel) * 100)

cat("\n=== T5. Efek memecah sampel ===\n")
print(kable(t5_seg %>% transmute(skenario, `n per sel` = n_sel,
                                 `Lebar selang` = paste0("±", koma(lebar / 2, 1), " poin")),
            format = "pipe"))

g5 <- ggplot(t5_seg, aes(x = skenario, y = lebar, fill = skenario)) +
  geom_col(width = 0.55) +
  geom_text(aes(label = paste0("±", koma(lebar / 2, 1), " poin")),
            vjust = -0.5, size = 4.2) +
  scale_fill_manual(values = c(BIRU, MERAH), guide = "none") +
  scale_y_continuous(limits = c(0, 80)) +
  labs(title = "Memecah sampel sama dengan tidak menambah sampel",
       subtitle = "30 responden yang dibagi ke tiga segmen punya presisi yang sama dengan 10 responden",
       x = NULL, y = "Lebar selang 95% (poin persentase)",
       caption = "Kasus terburuk, proporsi sebenarnya 50%") +
  tema
simpan(g5, "g5-segmentasi.png", w = 9.5, h = 5)

# ===========================================================================
# 7. KEKUATAN MENDETEKSI PERUBAHAN ANTAR GELOMBANG
# ===========================================================================
NSIM3 <- 8000
power_change <- function(n, p1 = 0.40, p2 = 0.60, alpha = 0.05) {
  mean(replicate(NSIM3, {
    x1 <- rbinom(1, n, p1); x2 <- rbinom(1, n, p2)
    suppressWarnings(prop.test(c(x1, x2), c(n, n), correct = FALSE)$p.value) < alpha
  }))
}

t6 <- tibble(n = c(10, 30, 50, 97, 150, 400, 800)) %>%
  rowwise() %>%
  mutate(kekuatan = power_change(n)) %>%
  ungroup()

cat("\n=== T6. Kekuatan mendeteksi perubahan 40% -> 60% ===\n")
print(kable(t6 %>% mutate(kekuatan = pct(kekuatan)), format = "pipe"))
tulis_csv(t6 %>% mutate(kekuatan = round(kekuatan, 4)), "t5-kekuatan.csv")

g6 <- ggplot(t6, aes(x = factor(n), y = kekuatan)) +
  geom_col(fill = BIRU, width = 0.62) +
  geom_hline(yintercept = 0.80, linetype = "dashed", colour = MERAH, linewidth = 0.8) +
  geom_text(aes(label = pct(kekuatan, 0)), vjust = -0.5, size = 3.5) +
  scale_y_continuous(labels = percent_format(accuracy = 1),
                     limits = c(0, 1.18), breaks = seq(0, 1, 0.2)) +
  labs(title = "Perubahan 20 poin sulit dideteksi bila sampelnya kecil",
       subtitle = "Perubahan nyata 40% menjadi 60% · garis putus-putus = ambang lazim 80%",
       x = "Jumlah responden per gelombang", y = "Kekuatan uji (power)",
       caption = "8.000 ulangan simulasi per ukuran sampel, uji dua proporsi, alpha 5%") +
  tema
simpan(g6, "g6-kekuatan-deteksi.png", w = 10, h = 5)

# ===========================================================================
# 8. BATAS ATAS BILA TIDAK ADA SATU PUN KEJADIAN (kaidah tiga & eksak)
# ===========================================================================
t7 <- tibble(n = c(10, 20, 30, 50, 97, 150)) %>%
  rowwise() %>%
  mutate(
    kaidah_tiga = 3 / n,                                  # perkiraan kasar
    eksak = binom.test(0, n, conf.level = 0.95)$conf.int[2]  # Clopper-Pearson
  ) %>%
  ungroup()

cat("\n=== T7. Bila 0 dari n menyatakan sesuatu ===\n")
print(kable(t7 %>% mutate(across(c(kaidah_tiga, eksak), ~pct(.x, 1))), format = "pipe"))
tulis_csv(t7 %>% mutate(across(c(kaidah_tiga, eksak), ~round(.x, 4))), "t2-nol-kejadian.csv")

# ===========================================================================
# 9. RINGKASAN: CUKUP ATAU TIDAK UNTUK BERBAGAI KEPERLUAN
# ===========================================================================
# ===========================================================================
# 10. BERAPA RESPONDEN PER KELOMPOK UNTUK MEMBANDINGKAN DUA ANGKAS
# ===========================================================================
set.seed(777)
daya <- function(n, p1, p2, nsim = 4000) {
  mean(replicate(nsim, {
    x1 <- rbinom(1, n, p1); x2 <- rbinom(1, n, p2)
    suppressWarnings(prop.test(c(x1, x2), c(n, n), correct = FALSE)$p.value) < 0.05
  }))
}

t8 <- bind_rows(
  tibble(selisih = "50% vs 40% (10 poin)", n = c(100, 200, 300, 387, 500),
         kekuatan = sapply(n, function(k) daya(k, 0.50, 0.40))),
  tibble(selisih = "50% vs 30% (20 poin)", n = c(50, 75, 93, 150, 200),
         kekuatan = sapply(n, function(k) daya(k, 0.50, 0.30)))
)

cat("\n=== T8. Responden per kelompok untuk membandingkan dua angka ===\n")
print(kable(t8 %>% mutate(kekuatan = pct(kekuatan)), format = "pipe"))
tulis_csv(t8 %>% mutate(kekuatan = round(kekuatan, 4)), "t6-perbandingan-n.csv")

cat("\n=== SELESAI ===\n")
cat("Semua grafik dan tabel tersimpan di:\n  ", OUT, "\n  ", DIR_SKRIP, "\n")
