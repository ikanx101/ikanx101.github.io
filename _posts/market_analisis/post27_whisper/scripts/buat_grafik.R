# =============================================================================
# buat_grafik.R
# Grafik untuk tulisan "Saya Berhenti Mengetik dan Mulai Bicara:
# Whisper di Laptop Tanpa GPU"
#
# DATA: enam pengukuran NYATA dari laptop yang dipakai menulis tulisan ini
#       (CPU saja, tanpa GPU). Sumber: log transkrip.py
#         - 145,9 detik audio  -> 141,8 detik proses  (berkas uji siaran BMKG)
#         -  31,6 detik audio  ->  42,2 detik proses
#         -  25,0 detik audio  ->  34,0 detik proses
#         -  17,0 detik audio  ->  22,7 detik proses
#         -   6,8 detik audio  ->  18,6 detik proses
#         -   3,3 detik audio  ->  18,0 detik proses
#       Model faster-whisper large-v3, compute_type=int8, cpu_threads=7.
#
# Keluaran:
#   durasi-vs-waktu-proses.png   (grafik 1)
#   perkiraan-waktu-tunggu.png   (grafik 2)
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(ggplot2); library(knitr)
})

# folder output = folder post (satu tingkat di atas folder scripts)
arg_file <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT <- dirname(DIR_SKRIP)
DIR_DATA <- DIR_SKRIP

BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#a3a3a3"; HIJAU <- "#2e8b57"

koma <- function(x, d = 1) formatC(x, format = "f", digits = d,
                                   decimal.mark = ",", big.mark = ".")
menit_detik <- function(det) {
  ifelse(det < 60,
         paste0(koma(det, 0), " dtk"),
         paste0(koma(det / 60, 1), " mnt"))
}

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

# ---- 1. baca data -----------------------------------------------------------
d <- read.csv(file.path(DIR_DATA, "data_uji.csv"), stringsAsFactors = FALSE)
names(d) <- c("klip", "audio", "proses")

cat("=== data uji ===\n")
print(kable(d, digits = 1, format = "pipe"))

# ---- 2. regresi: waktu proses = biaya tetap + laju x durasi -----------------
m <- lm(proses ~ audio, data = d)
s <- summary(m)
tetap <- coef(m)[1]
laju  <- coef(m)[2]
r2    <- s$r.squared

cat("\n=== hasil regresi ===\n")
cat("biaya tetap   :", koma(tetap, 1), "detik\n")
cat("laju          :", koma(laju, 2), "x durasi audio\n")
cat("R kuadrat     :", koma(r2, 3), "\n")
cat("artinya: proses (detik) =", koma(tetap, 1), "+", koma(laju, 2), "x durasi\n")

# ---- 3. grafik 1: durasi vs waktu proses -----------------------------------
p1 <- ggplot(d, aes(audio, proses)) +
  geom_abline(intercept = tetap, slope = laju, colour = BIRU,
              linewidth = 1, linetype = "dashed") +
  geom_point(size = 4, colour = MERAH) +
  geom_segment(aes(xend = audio, y = audio, yend = proses),
               colour = ABU, linewidth = 0.4, linetype = "dotted") +
  geom_hline(yintercept = tetap, colour = HIJAU, linewidth = 0.7, linetype = "dotdash") +
  annotate("text", x = 120, y = tetap - 9,
           label = paste0("biaya tetap ≈ ", koma(tetap, 0), " detik"),
           colour = HIJAU, size = 4, fontface = "bold") +
  scale_x_continuous(limits = c(0, 155), breaks = seq(0, 150, 30)) +
  scale_y_continuous(limits = c(0, 155), breaks = seq(0, 150, 30)) +
  labs(title = paste0("Sebelum satu kata pun keluar, ada ±", koma(tetap, 0),
                      " detik yang hangus lebih dulu"),
       subtitle = "Enam pengukuran nyata: titik merah = hasil ukur, garis putus-putus = dugaan regresi",
       x = "Durasi audio (detik)", y = "Waktu proses (detik)",
       caption = paste0("faster-whisper large-v3 · CPU 8 core · int8 · tanpa GPU\n",
                        "Titik abu-abu putus-putus menandai jarak antara durasi audio dan waktu proses.")) +
  tema
simpan(p1, "durasi-vs-waktu-proses.png")

# ---- 4. grafik 2: perkiraan waktu tunggu -----------------------------------
skenario <- data.frame(
  label = c("Voice note 5 detik", "Voice note 15 detik", "Voice note 30 detik",
            "Voice note 1 menit", "Rekaman 5 menit", "Rekaman 10 menit",
            "Rekaman 30 menit"),
  audio = c(5, 15, 30, 60, 300, 600, 1800)
)
skenario$proses <- tetap + laju * skenario$audio
skenario$rasio  <- skenario$audio / skenario$proses
skenario$label  <- factor(skenario$label, levels = skenario$label)

cat("\n=== perkiraan waktu tunggu ===\n")
print(kable(skenario %>% mutate(proses = round(proses, 1), rasio = round(rasio, 2)),
            format = "pipe"))

p2 <- ggplot(skenario, aes(label, proses)) +
  geom_col(fill = ifelse(skenario$rasio < 1, BIRU, HIJAU), width = 0.68) +
  geom_text(aes(label = menit_detik(proses)), vjust = -0.45,
            size = 3.9, colour = "#333333") +
  geom_hline(yintercept = c(60, 600), colour = ABU, linetype = "dotted") +
  annotate("text", x = 0.7, y = 72, label = "1 menit", colour = ABU,
           size = 3.4, hjust = 0) +
  annotate("text", x = 0.7, y = 612, label = "10 menit", colour = ABU,
           size = 3.4, hjust = 0) +
  scale_y_continuous(limits = c(0, 1900), breaks = seq(0, 1800, 300),
                     labels = function(x) paste0(koma(x / 60, 0), " mnt")) +
  labs(title = "Untuk rekaman panjang, waktu tunggu hampir sama dengan durasi rekaman",
       subtitle = "Perkiraan dari model yang sama (biaya tetap + 1x durasi) · biru = selesai di bawah 1 menit",
       x = NULL, y = "Waktu proses (perkiraan)",
       caption = "Angka 5 detik sampai 1 menit diukur; 5 menit ke atas adalah perkiraan, bukan hasil ukur.") +
  tema +
  theme(axis.text.x = element_text(angle = 30, hjust = 1, size = 9.5))
simpan(p2, "perkiraan-waktu-tunggu.png", w = 11, h = 5.8)

cat("\nselesai.\n")
