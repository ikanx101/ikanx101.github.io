# =============================================================================
# analisis_jtbd_sabun.R
# Grafik & tabel untuk tulisan "Siapa Kompetitor Brand Anda? Jawabannya
# Tergantung Job yang Ingin Anda Layani" — ilustrasi kategori SABUN MANDI.
#
# SEMUA ANGKA DI SKRIP INI REKAAN. Data disusun sendiri untuk ilustrasi, bukan
# hasil survei. Nama merek tidak dipakai di luaran; semuanya di level kategori.
# (Tulisan aslinya memakai data survei JTBD internal yang bersifat rahasia,
#  sehingga di sini seluruh angkanya diganti angka rekaan.)
#
# Menjalankan:  Rscript analisis_jtbd_sabun.R
# Luaran: 4 PNG di folder induk (post32_jtbd/), tabel di scripts/tabel_markdown.txt
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2); library(scales); library(ggrepel)
})

arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT       <- dirname(DIR_SKRIP)

# ---- palet & tema -----------------------------------------------------------
BIRU <- "#257de0"; OREN <- "#f47230"; ABU <- "#a3acb5"; TEKS <- "#555555"
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = TEKS),
        plot.caption = element_text(colour = TEKS, hjust = 0, size = 9),
        axis.text = element_text(colour = TEKS),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, nama, w = 11, h = 6) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
koma  <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
bulat <- function(x) formatC(floor(x + 0.5), format = "d")   # bulat biasa (bukan half-to-even)
CAP   <- "Sumber: survei JTBD rekaan (ilustrasi), n = 400 ibu pembeli sabun mandi keluarga (Jakarta, 2026)."
N     <- 400

TABEL <- file.path(DIR_SKRIP, "tabel_markdown.txt")
cat("> Semua angka di tabel ini REKAAN (ilustrasi). Bukan hasil survei.\n\n", file = TABEL)
tulis_tabel <- function(df, judul) {
  baris <- c(paste0("### ", judul), "",
             paste0("| ", paste(names(df), collapse = " | "), " |"),
             paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
             apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")), "", "")
  cat(baris, file = TABEL, sep = "\n", append = TRUE)
}

# ---- 1. Lima kandidat job: importance vs satisfaction ------------------------
g1d <- tibble(
  job = c("Membuat kulit lembap", "Melindungi dari kuman", "Membersihkan badan",
          "Menghilangkan bau badan", "Mencerahkan kulit"),
  imp = c(84.5, 88.0, 94.5, 82.2, 76.8) / 10,
  sat = c(42.8, 60.5, 78.2, 55.4, 51.2) / 10
) |>
  mutate(opp = imp + pmax(imp - sat, 0),
         pilih = job == "Membuat kulit lembap")

g1 <- ggplot(g1d, aes(imp, sat)) +
  annotate("polygon", x = c(0, 10, 10), y = c(0, 10, 0), fill = "#f3f5f7") +
  annotate("segment", x = 0, y = 0, xend = 10, yend = 10, colour = ABU, linetype = "dashed") +
  annotate("text", x = 9.6, y = 1, label = "UNDERSERVED\n(penting, tapi belum puas)",
           hjust = 1, colour = TEKS, size = 3.6) +
  annotate("text", x = .4, y = 9.4, label = "OVERSERVED", hjust = 0, colour = TEKS, size = 3.6) +
  geom_point(aes(colour = pilih), size = 4) +
  geom_text_repel(aes(label = paste0(job, "\n(skor ", koma(opp, 2), ")")), size = 3.6,
                  min.segment.length = 0, box.padding = .6, seed = 1) +
  scale_colour_manual(values = c(`TRUE` = BIRU, `FALSE` = ABU), guide = "none") +
  coord_equal(xlim = c(0, 10), ylim = c(0, 10)) +
  labs(title = "Langkah 1: Pilih job yang mau dilayani",
       subtitle = "Lima kandidat job: importance vs satisfaction (top-2-box, skala 0-10)",
       x = "Importance", y = "Satisfaction", caption = CAP) + tema
simpan(g1, "sabun-g1-pilih-job.png", w = 8.5, h = 8)

tulis_tabel(g1d |> arrange(desc(opp)) |>
              transmute(Job = job, `Importance (%)` = koma(imp * 10),
                        `Satisfaction (%)` = koma(sat * 10), `Opportunity score` = koma(opp * 1, 2)),
            "Opportunity score 5 job")

# ---- 2. Peta kompetitor untuk job terpilih -----------------------------------
JENIS <- c("Satu kategori dengan brand" = BIRU, "Produk dari kategori lain" = ABU,
           "Solusi tanpa merek" = OREN)

g2d <- tibble(
  label = c("Minum air putih yang cukup", "Lotion & pelembap badan",
            "Sabun biasa (batang/cair tanpa pelembap)", "Sabun mandi pelembap",
            "Minyak & baby oil", "Vitamin & suplemen", "Makanan (buah, sayur, dll.)",
            "Tidak pakai produk apa pun"),
  pct   = c(61.3, 54.7, 48.2, 38.6, 14.5, 6.8, 3.2, 1.0),
  jenis = c("Solusi tanpa merek", "Produk dari kategori lain", "Produk dari kategori lain",
            "Satu kategori dengan brand", "Produk dari kategori lain",
            "Produk dari kategori lain", "Produk dari kategori lain", "Solusi tanpa merek")
)

g2 <- ggplot(g2d, aes(reorder(label, pct), pct, fill = jenis)) +
  geom_col(width = .68) +
  geom_text(aes(label = paste0(koma(pct), "%")), hjust = -.15, size = 4, colour = "#222222") +
  coord_flip(clip = "off") +
  scale_fill_manual(values = JENIS, breaks = names(JENIS)) +
  scale_y_continuous(limits = c(0, 70), labels = function(x) paste0(x, "%")) +
  labs(title = "Langkah 2: Petakan semua yang \"dipekerjakan\" untuk job itu",
       subtitle = "Job: membuat kulit lembap dan tidak kering. % ibu yang memakai/melakukan (boleh lebih dari satu)",
       x = NULL, y = NULL, caption = CAP) + tema
simpan(g2, "sabun-g2-peta-kompetitor-job.png", h = 5.8)

tulis_tabel(g2d |> arrange(desc(pct)) |> transmute(Kategori = label, Jenis = jenis, `% ibu` = koma(pct)),
            "G2 data")

# ---- 3. Job berbeda -> kompetitor berbeda ------------------------------------
kat_urut <- c("Sabun mandi pelembap", "Sabun biasa", "Lotion & pelembap badan",
              "Minyak & baby oil", "Vitamin & suplemen", "Makanan (buah, sayur)",
              "Tidak pakai produk apa pun")
job_urut <- c("Membuat kulit lembap", "Melindungi kulit dari kuman", "Membersihkan badan",
              "Menghilangkan bau badan", "Mencerahkan kulit")

g3d <- expand.grid(kategori = kat_urut, job = job_urut, stringsAsFactors = FALSE) |>
  mutate(pct = c(
    # Membuat kulit lembap
    38.6, 48.2, 54.7, 14.5,  6.8, 3.2,  1.0,
    # Melindungi kulit dari kuman
    14.0, 52.0,  8.5,  5.0, 12.0, 4.0, 21.0,
    # Membersihkan badan
    26.0, 58.0,  6.5,  3.5,  2.5, 1.5,  6.0,
    # Menghilangkan bau badan
    22.0, 47.0,  7.0,  4.0,  3.0, 2.0, 33.0,
    # Mencerahkan kulit
    19.0, 30.0, 47.0,  8.0, 14.0, 5.0, 14.0
  )) |>
  group_by(job) |> mutate(juara = pct == max(pct)) |> ungroup() |>
  mutate(job = factor(job, levels = rev(job_urut)),
         kategori = factor(kategori, levels = kat_urut))

g3 <- ggplot(g3d, aes(kategori, job, fill = pct)) +
  geom_tile(colour = "white", linewidth = 1.5) +
  geom_tile(data = filter(g3d, juara), fill = NA, colour = OREN, linewidth = 1.2,
            width = .94, height = .9) +
  geom_text(aes(label = paste0(bulat(pct), "%"), colour = pct > 30), size = 4) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = "#222222"), guide = "none") +
  scale_fill_gradient(low = "#eef4fc", high = "#0d4a94") +
  scale_x_discrete(labels = label_wrap(14), position = "top") +
  labs(title = "Job yang dipilih menentukan siapa kompetitornya",
       subtitle = "% ibu yang memakai tiap kategori untuk masing-masing job. Kotak oranye = pemain terbesar di job tersebut",
       x = NULL, y = NULL, caption = CAP) +
  tema + theme(panel.grid = element_blank(), legend.position = "none",
               axis.text.x = element_text(size = 10.5))
simpan(g3, "sabun-g3-job-menentukan-kompetitor.png", w = 12, h = 5.8)

tulis_tabel(g3d |> select(job, kategori, pct) |> mutate(pct = koma(pct, 0)) |>
              pivot_wider(names_from = kategori, values_from = pct) |>
              arrange(as.character(job)),
            "G3 data")

# ---- 4. Solusi tanpa produk sama memuaskannya --------------------------------
# n0 = banyaknya ibu yang TIDAK memakai produk apa pun untuk job itu (sama dengan
#      kolom "Tidak pakai produk apa pun" di G3; 6% / 14% / 21% / 33% dari 400).
# k0 = yang puas (top-2-box) di antara mereka; k1 = yang puas di antara pemakai produk.
g4d <- tibble(
  job = c("Membersihkan badan", "Mencerahkan kulit", "Melindungi kulit dari kuman",
          "Menghilangkan bau badan"),
  n0  = c(24, 56, 84, 132),
  k0  = c(17, 28, 51, 71),
  k1  = c(293, 191, 210, 138)
) |>
  mutate(puas0 = k0 / n0 * 100, puas1 = k1 / (N - n0) * 100)

g4plot <- g4d |>
  mutate(job = factor(job, levels = rev(c("Membersihkan badan", "Mencerahkan kulit",
                                          "Melindungi kulit dari kuman",
                                          "Menghilangkan bau badan")))) |>
  select(job, `Tidak pakai produk` = puas0, `Pakai produk` = puas1) |>
  pivot_longer(-job, names_to = "grup", values_to = "puas")

g4 <- ggplot(g4plot, aes(puas, job)) +
  geom_line(aes(group = job), colour = "#d5dae0", linewidth = 2) +
  geom_point(aes(colour = grup), size = 5) +
  geom_text(aes(label = paste0(koma(puas), "%"),
                vjust = ifelse(grup == "Pakai produk", -1.3, 2.2)), size = 3.8, colour = "#222222") +
  scale_colour_manual(values = c("Pakai produk" = ABU, "Tidak pakai produk" = OREN)) +
  scale_x_continuous(limits = c(40, 85), labels = function(x) paste0(x, "%")) +
  labs(title = "Tanpa membeli apa pun, kepuasannya hampir sama",
       subtitle = "% ibu yang puas (top-2-box) dengan cara mereka menyelesaikan job",
       x = NULL, y = NULL, caption = CAP) + tema
simpan(g4, "sabun-g4-tanpa-produk-sama-puas.png", h = 5.2)

tulis_tabel(g4d |> arrange(desc(n0)) |>
              transmute(Job = job, `n tanpa produk` = n0, `% dari 400` = koma(n0 / N * 100),
                        `Puas, tanpa produk` = koma(puas0), `Puas, pakai produk` = koma(puas1)),
            "Tanpa produk vs pakai produk")

tulis_tabel(tibble(
  Cara = c("Produk + cara non-produk (minum air putih, minyak, dll.)",
           "Hanya produk", "Hanya cara non-produk", "Tidak melakukan apa-apa"),
  n = c(272, 108, 18, 2)
) |> mutate(`%` = koma(n / N * 100)), "Cara ibu membuat kulit tetap lembap")

# ---- 5. Tabel (Langkah 3): outcome teratas job terpilih ----------------------
outcome <- tibble(
  Outcome = c("Kulit terasa lembap sepanjang hari",
              "Kulit tidak terasa kering setelah mandi",
              "Kulit terasa lembut saat disentuh",
              "Kulit tidak bersisik atau mengelupas",
              "Kulit tidak terasa tertarik setelah mandi",
              "Kulit tetap lembap walau mandi dua kali sehari",
              "Mandi terasa nyaman, tidak lengket",
              "Memakai bahan-bahan alami",
              "Ibu lega karena kulit anak tidak kering",
              "Ibu senang karena kulit keluarganya terlihat sehat"),
  imp = c(8.90, 8.80, 8.55, 8.30, 8.15, 7.95, 8.05, 7.85, 7.75, 7.70),
  sat = c(6.05, 6.20, 5.90, 5.72, 5.60, 5.50, 5.85, 5.65, 5.55, 5.60)
) |>
  mutate(opp = imp + pmax(imp - sat, 0)) |>
  arrange(desc(opp))

tulis_tabel(outcome |>
              transmute(Outcome = Outcome, Importance = koma(imp, 2),
                        Satisfaction = koma(sat, 2), `Opportunity score` = koma(opp, 2)),
            "10 outcome teratas job membuat kulit lembap dan tidak kering")

message("selesai. gambar: ", OUT, "\ntabel: ", TABEL)
