# =============================================================================
# buat_grafik.R
# Grafik untuk tulisan "Halaman Dua Tidak Pernah Ada"
# Data: data_tokopedia.csv — hasil scrape Tokopedia, query "kopi-giling-halus",
#       8 Oktober 2026, 193 produk unik.
#
# Menjalankan:  Rscript buat_grafik.R
# Luaran: 4 PNG di folder induk (satu tingkat di atas folder scripts/)
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2); library(scales)
  library(patchwork); library(forcats); library(stringr)
})

# folder output = folder post (satu tingkat di atas folder scripts)
arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT       <- dirname(DIR_SKRIP)

# ---- palet & tema -----------------------------------------------------------
BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#9aa5b1"; HIJAU <- "#2e8b57"
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#555555", hjust = 0, size = 9),
        axis.text = element_text(colour = "#555555"),
        strip.text = element_text(face = "bold", size = 12),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, nama, w = 11, h = 5.2) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
koma <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")

# ---- baca data --------------------------------------------------------------
d <- read.csv(file.path(DIR_SKRIP, "data_tokopedia.csv"),
              fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE)

d <- d %>%
  mutate(
    harga   = as.numeric(harga),
    rating  = suppressWarnings(as.numeric(rating)),
    terjual = suppressWarnings(as.numeric(angka_terjual)),
    diskon  = suppressWarnings(as.numeric(str_remove(diskon_persen, "%"))),
    sesi    = factor(halaman, levels = c("sesi-1", "sesi-2", "sesi-3")),
    # kelompok produk: kopi bubuk vs mesin penggiling.
    # CATATAN: "gilingan halus" pada nama kopi bubuk BUKAN mesin, jadi
    # pencocokan harus pada frasa mesin/grinder, bukan kata "gilingan".
    mesin   = str_detect(nama_produk,
                         "(?i)mesin penggiling|mesin giling|grinder|penggiling kopi|penggiling bumbu|alat penggiling|alat giling|gilingan jagung|MGM-150E|KYODO"),
    # pola label "terjual"
    pola = case_when(
      is.na(terjual_teks) | terjual_teks == ""  ~ "tanpa label",
      str_detect(terjual_teks, "(?i)rb\\+")     ~ "batas bawah (rb+)",
      str_detect(terjual_teks, "\\+")           ~ "batas bawah (angka+)",
      TRUE                                      ~ "angka tepat"
    )
  )

cat("jumlah produk      :", nrow(d), "\n")
cat("produk 'mesin'     :", sum(d$mesin), "\n")
cat("median harga       : Rp", koma(median(d$harga)), "\n")
cat("median diskon      :", median(d$diskon, na.rm = TRUE), "%\n")
cat("median rating      :", median(d$rating, na.rm = TRUE), "\n")

# =============================================================================
# G1 — kejenuhan sesi: kartu dipanen vs produk baru
# =============================================================================
sesi_tbl <- tribble(
  ~sesi,    ~kartu, ~baru,
  "sesi-1",     60,    60,
  "sesi-2",    120,   117,
  "sesi-3",    120,    16
) %>%
  mutate(sesi = factor(sesi, levels = c("sesi-1", "sesi-2", "sesi-3")),
         kumulatif = cumsum(baru))

g1 <- ggplot(sesi_tbl, aes(x = sesi)) +
  geom_col(aes(y = kartu, fill = "Kartu dipanen"), width = .62, alpha = .35) +
  geom_col(aes(y = baru,  fill = "Produk baru"),    width = .62) +
  geom_line(aes(y = kumulatif, group = 1, colour = "Total kumulatif"), linewidth = 1.1) +
  geom_point(aes(y = kumulatif, colour = "Total kumulatif"), size = 3.4) +
  geom_text(aes(y = baru, label = baru), vjust = 1.55, size = 4.2,
            fontface = "bold", colour = "white") +
  geom_text(aes(y = kumulatif, label = kumulatif), vjust = -0.95, size = 3.9,
            colour = MERAH, fontface = "bold") +
  scale_fill_manual(values = c("Kartu dipanen" = ABU, "Produk baru" = BIRU)) +
  scale_colour_manual(values = c("Total kumulatif" = MERAH)) +
  scale_y_continuous(limits = c(0, 225), breaks = seq(0, 200, 50)) +
  labs(title = "Sesi ketiga hampir tidak menghasilkan apa pun",
       subtitle = "Dari 120 kartu yang dipanen di sesi ketiga, hanya 16 yang benar-benar baru",
       x = NULL, y = "Jumlah produk",
       caption = "Query \"kopi-giling-halus\" · 8 Oktober 2026 · 193 produk unik") +
  tema

simpan(g1, "kejenuhan-sesi.png", w = 9.6, h = 5.2)

# =============================================================================
# G2 — sebaran harga (skala log)
# =============================================================================
g2 <- ggplot(d, aes(x = harga, fill = mesin)) +
  geom_histogram(bins = 34, colour = "white", linewidth = .3) +
  geom_vline(xintercept = median(d$harga), linetype = "dashed", colour = MERAH) +
  annotate("text", x = median(d$harga) * 1.15, y = Inf, vjust = 1.6, hjust = 0,
           label = paste0("median Rp", koma(median(d$harga))),
           colour = MERAH, size = 3.8, fontface = "bold") +
  scale_x_log10(labels = function(x) paste0("Rp", formatC(x, format = "d", big.mark = ".")),
                breaks = c(1e2, 1e3, 1e4, 1e5, 1e6),
                expand = expansion(mult = c(0.02, 0.10))) +
  scale_fill_manual(values = c(`FALSE` = BIRU, `TRUE` = MERAH),
                    labels = c("Kopi bubuk", "Mesin / grinder")) +
  labs(title = "Rentang harganya 27.000 kali lipat",
       subtitle = "Karena kata \"giling\" juga menangkap mesin penggiling, bukan hanya kopi yang sudah digiling",
       x = "Harga (skala logaritmik)", y = "Jumlah produk",
       caption = "Kesepuluh mesin itu berharga Rp125.900 sampai Rp6,8 juta. Produk termurah Rp251 — 1 kg kopi yang harganya tidak masuk akal.") +
  tema

simpan(g2, "sebaran-harga.png", w = 10.6, h = 5.4)

# =============================================================================
# G3 — cara membaca label "terjual"
# =============================================================================
pola_tbl <- d %>%
  count(pola) %>%
  mutate(pola  = recode(pola,
                        "angka tepat"           = "Angka pasti (\"17 terjual\")",
                        "batas bawah (angka+)"  = "Batas bawah (\"250+ terjual\")",
                        "batas bawah (rb+)"     = "Batas bawah (\"4rb+ terjual\")",
                        "tanpa label"           = "Tanpa label terjual"),
         batas = grepl("Batas bawah", pola)) %>%
  arrange(n)

g3 <- ggplot(pola_tbl, aes(x = n, y = fct_reorder(pola, n), fill = batas)) +
  geom_col(width = .62) +
  geom_text(aes(label = paste0(n, " (", round(100 * n / sum(n)), "%)")),
            hjust = -0.18, size = 4.1, fontface = "bold") +
  scale_fill_manual(values = c(`TRUE` = MERAH, `FALSE` = BIRU),
                    labels = c(`TRUE` = "Hanya batas bawah", `FALSE` = "Angka pasti")) +
  scale_x_continuous(limits = c(0, 100), expand = expansion(mult = c(0, .02))) +
  labs(title = "Tujuh dari sepuluh angka \"terjual\" bukan angka sebenarnya",
       subtitle = "134 dari 193 produk memakai tanda \"+\" — artinya penjualan minimal sekian, bisa jauh lebih banyak",
       x = "Jumlah produk", y = NULL,
       caption = "\"4rb+ terjual\" disimpan sebagai 4.000. Menjumlahkan kolom ini sebagai total unit terjual akan menghasilkan angka yang terlalu kecil.") +
  tema

simpan(g3, "cara-baca-terjual.png", w = 11, h = 4.8)

# =============================================================================
# G4 — dua angka yang tidak membedakan: diskon & rating
# =============================================================================
p_diskon <- ggplot(d, aes(x = diskon)) +
  geom_histogram(bins = 20, fill = BIRU, colour = "white", linewidth = .3) +
  geom_vline(xintercept = median(d$diskon, na.rm = TRUE), linetype = "dashed", colour = MERAH) +
  annotate("text", x = median(d$diskon, na.rm = TRUE) - 3, y = Inf, vjust = 1.6, hjust = 1,
           label = paste0("median ", median(d$diskon, na.rm = TRUE), "%"),
           colour = MERAH, size = 3.7, fontface = "bold") +
  scale_x_continuous(breaks = seq(0, 100, 20), labels = function(x) paste0(x, "%")) +
  labs(title = "Diskon: keadaan sehari-hari",
       subtitle = "163 dari 193 produk memasang diskon",
       x = "Besar diskon", y = "Jumlah produk") +
  tema + theme(plot.title = element_text(size = 13))

p_rating <- ggplot(d, aes(x = rating)) +
  geom_histogram(bins = 16, fill = HIJAU, colour = "white", linewidth = .3) +
  geom_vline(xintercept = median(d$rating, na.rm = TRUE), linetype = "dashed", colour = MERAH) +
  annotate("text", x = 4.55, y = Inf, vjust = 1.6, hjust = 1,
           label = paste0("median ", formatC(median(d$rating, na.rm = TRUE), format = "f", digits = 1, decimal.mark = ",")),
           colour = MERAH, size = 3.7, fontface = "bold") +
  labs(title = "Rating: semua di langit-langit",
       subtitle = "150 dari 186 produk bernilai 4,8 atau lebih",
       x = "Rating bintang", y = "Jumlah produk") +
  tema + theme(plot.title = element_text(size = 13))

g4 <- p_diskon | p_rating

simpan(g4, "diskon-dan-rating.png", w = 11, h = 4.9)

# =============================================================================
# ringkasan angka untuk tulisan
# =============================================================================
cat("\n--- ringkasan untuk tulisan ---\n")
cat("n                     :", nrow(d), "\n")
cat("toko unik             :", n_distinct(d$nama_toko), "\n")
cat("kota unik             :", n_distinct(d$kota_toko), "\n")
cat("harga min/median/max  :", koma(min(d$harga)), "/", koma(median(d$harga)), "/", koma(max(d$harga)), "\n")
cat("rasio max:min         :", koma(max(d$harga) / min(d$harga)), "x\n")
cat("diskon n / median     :", sum(!is.na(d$diskon)), "/", median(d$diskon, na.rm = TRUE), "\n")
cat("rating n / median     :", sum(!is.na(d$rating)), "/", median(d$rating, na.rm = TRUE), "\n")
cat("rating >= 4,8         :", sum(d$rating >= 4.8, na.rm = TRUE), "\n")
cat("batas bawah terjual   :", sum(d$pola != "angka tepat"), "dari", nrow(d), "\n")
cat("mesin giling          :", sum(d$mesin), "\n")
cat("selesai.\n")
