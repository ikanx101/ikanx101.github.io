# =============================================================================
# simulasi.R
# Grafik & tabel untuk tulisan "Survei Telepon vs Tatap Muka"
#
# SEMUA DATA DI SINI FIKTIF (dummy), dibangkitkan dengan R.
# Merek "Sejuk" (PT Kira-Kira Makmur) serta pesaing "Oranyo" & "Jusbro" tidak nyata.
#
# Alur:
#   0. Bangkitkan data responden 3 gelombang riset:
#        2019 tatap muka rumah-ke-rumah (DKI saja)
#        2022 telepon berantai / snowball (4 wilayah)
#        2026 tatap muka central location (4 wilayah)  <- acuan
#   1. Propensity score weighting -> komposisi 2019 & 2022 = 2026
#   2. Regresi logistik berbobot per KPI + standardisasi ke profil 2026
#   3. Efek metode = deviasi 2022 dari garis tren tatap muka 2019 -> 2026,
#      dirata-rata per keluarga pertanyaan
#   4. Koreksi 2022 -> "setara tatap muka"
#   5. Bootstrap (stratified per tahun) untuk rentang keyakinan
#
# Menjalankan:  Rscript simulasi.R
# Luaran: PNG di folder induk, tabel markdown di scripts/tabel_markdown.txt
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(purrr)
  library(ggplot2); library(scales); library(patchwork); library(ggrepel)
})
set.seed(2026)

arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT       <- dirname(DIR_SKRIP)

# ---- palet & tema -----------------------------------------------------------
F2F_19 <- "#8fb1d9"; F2F_26 <- "#1f4e79"; PHONE <- "#e07b39"; SETARA <- "#2e8b57"; ABU <- "#9aa5b1"
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#777777", hjust = 0, size = 9),
        axis.text = element_text(colour = "#555555"),
        strip.text = element_text(face = "bold", size = 11.5),
        legend.position = "top", legend.title = element_blank())
CAP <- "Data fiktif (dummy) untuk ilustrasi. Merek 'Sejuk', 'Oranyo', dan 'Jusbro' tidak nyata."
simpan <- function(g, nama, w = 11, h = 5.8) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
koma <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
persen <- function(x, d = 0) paste0(koma(100 * x, d), "%")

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
# 0. MEMBANGKITKAN DATA RESPONDEN
# =============================================================================
LV <- list(
  gender    = c("Laki-laki", "Perempuan"),
  usia_grp  = c("13-19", "20-24", "25-29", "30-34", "35-39", "40-49"),
  ses       = c("Menengah bawah", "Menengah", "Menengah atas", "Atas"),
  pekerjaan = c("Pelajar/Mahasiswa", "Karyawan", "Wiraswasta", "Ibu Rumah Tangga", "Lainnya"),
  area      = c("DKI Jakarta", "Bodetabek", "Jateng + DIY", "Jatim")
)
KOV <- names(LV)

# Komposisi tiap gelombang (sengaja dibuat berbeda)
KOMPOSISI <- list(
  `2019` = list(n = 230, area = c(1, 0, 0, 0),
                usia = c(.10, .14, .15, .16, .17, .28), ses = c(.22, .30, .28, .20),
                kerja_pelajar = .18, gender_l = .44),
  `2022` = list(n = 450, area = c(.18, .21, .34, .27),
                usia = c(.11, .15, .16, .16, .17, .25), ses = c(.30, .27, .23, .20),
                kerja_pelajar = .14, gender_l = .45),
  `2026` = list(n = 320, area = c(.14, .20, .33, .33),
                usia = c(.19, .15, .14, .14, .13, .25), ses = c(.36, .25, .21, .18),
                kerja_pelajar = .31, gender_l = .50)
)

bangkit_profil <- function(th) {
  k <- KOMPOSISI[[th]]; n <- k$n
  usia <- sample(LV$usia_grp, n, TRUE, k$usia)
  muda <- usia %in% c("13-19", "20-24")
  # pekerjaan bergantung usia (anak muda lebih banyak pelajar)
  p_pel <- ifelse(usia == "13-19", .92, ifelse(usia == "20-24", .55, .02))
  p_pel <- p_pel * k$kerja_pelajar / mean(p_pel) # skala ke target
  p_pel <- pmin(p_pel, .97)
  gender <- sample(LV$gender, n, TRUE, c(k$gender_l, 1 - k$gender_l))
  kerja <- map2_chr(p_pel, gender, function(pp, g) {
    sisa <- if (g == "Perempuan") c(.36, .18, .38, .08) else c(.55, .32, .01, .12)
    sample(LV$pekerjaan, 1, prob = c(pp, (1 - pp) * sisa))
  })
  tibble(tahun = th,
         gender = gender, usia_grp = usia,
         ses = sample(LV$ses, n, TRUE, k$ses),
         pekerjaan = kerja,
         area = sample(LV$area, n, TRUE, k$area))
}

data_resp <- map_dfr(names(KOMPOSISI), bangkit_profil) |>
  mutate(across(all_of(KOV), ~ factor(.x, levels = LV[[cur_column()]])),
         tahun = factor(tahun, levels = c("2019", "2022", "2026")),
         id = row_number())

# ---- KPI: logit = dasar + tren + gejolak pasar + efek profil + efek metode ----
KPI <- tribble(
  ~kpi,          ~label,                                          ~keluarga,                  ~dasar, ~tren,  ~gejolak22,
  "tom_jeruk",   "Sejuk = merek minuman jeruk\npertama diingat",  "Ingatan merek",            -1.20,  0.000,  0.05,
  "tom_serbuk",  "Sejuk = merek jeruk serbuk\npertama diingat",   "Ingatan merek",             1.05, -0.050, -0.10,
  "fi_jeruk",    "Sejuk = pilihan utama\nminuman jeruk",          "Ingatan merek",            -0.55, -0.010,  0.15,
  "fi_serbuk",   "Sejuk = pilihan utama\njeruk serbuk",           "Ingatan merek",             1.10, -0.090,  0.30,
  "trial",       "Pernah minum Sejuk",                            "Konsumsi & rekomendasi",    2.40,  0.020, -0.05,
  "p12m",        "Minum Sejuk dalam\n1 tahun terakhir",            "Konsumsi & rekomendasi",    1.00, -0.040,  0.35,
  "p1m",         "Minum Sejuk dalam\n1 bulan terakhir",            "Konsumsi & rekomendasi",    0.05, -0.065,  0.30,
  "promoter",    "Promoter Sejuk\n(sangat merekomendasikan)",      "Konsumsi & rekomendasi",   -0.80, -0.025, -0.10,
  "trial_oranyo","Pernah minum Oranyo\n(pesaing)",                  "Konsumsi & rekomendasi",    0.55, -0.020, -0.20,
  "trial_jusbro","Pernah minum Jusbro\n(pesaing)",                  "Konsumsi & rekomendasi",    1.25,  0.015, -0.15
)
# efek metode telepon berantai yang "sebenarnya" (hanya diketahui di simulasi)
DELTA_BENAR <- c(`Ingatan merek` = 0.30, `Konsumsi & rekomendasi` = 0.70)

efek_usia <- c(`13-19` = .35, `20-24` = .25, `25-29` = .05, `30-34` = 0, `35-39` = -.10, `40-49` = -.25)
efek_ses  <- c(`Menengah bawah` = .15, Menengah = .05, `Menengah atas` = -.05, Atas = -.20)
efek_kerja <- c(`Pelajar/Mahasiswa` = .30, Karyawan = 0, Wiraswasta = -.05, `Ibu Rumah Tangga` = .10, Lainnya = -.20)
efek_area <- c(`DKI Jakarta` = -.10, Bodetabek = 0, `Jateng + DIY` = .15, Jatim = .05)

th_num <- as.numeric(as.character(data_resp$tahun))
for (i in seq_len(nrow(KPI))) {
  r <- KPI[i, ]
  eta <- r$dasar + r$tren * (th_num - 2019) +
    ifelse(data_resp$tahun == "2022", r$gejolak22 + DELTA_BENAR[[r$keluarga]], 0) +
    efek_usia[as.character(data_resp$usia_grp)] + efek_ses[as.character(data_resp$ses)] +
    efek_kerja[as.character(data_resp$pekerjaan)] + efek_area[as.character(data_resp$area)] +
    rnorm(nrow(data_resp), 0, .35)
  data_resp[[r$kpi]] <- rbinom(nrow(data_resp), 1, plogis(eta))
}
# promoter hanya ditanyakan ke yang pernah minum
data_resp$promoter[data_resp$trial == 0] <- NA

# =============================================================================
# 1-4. PIPELINE ESTIMASI (dibungkus fungsi agar bisa di-bootstrap)
# =============================================================================
bobot_ps <- function(d, th, kov) {
  dd <- d |> filter(tahun %in% c(th, "2026")) |> mutate(target = as.integer(tahun == "2026")) |> droplevels()
  kov <- kov[sapply(kov, function(v) nlevels(dd[[v]]) > 1)]
  m <- suppressWarnings(glm(reformulate(kov, "target"), binomial, dd))
  p <- fitted(m)
  w <- ifelse(dd$target == 1, 1, p / (1 - p))
  cap <- quantile(w[dd$target == 0], .99)
  w[dd$target == 0] <- pmin(w[dd$target == 0], cap)
  w[dd$target == 0] <- w[dd$target == 0] / mean(w[dd$target == 0])
  dd$ps <- p; dd$w <- w
  dd |> filter(tahun == th)
}

pipeline <- function(d, simpan_model = FALSE) {
  dw <- bind_rows(bobot_ps(d, "2022", KOV),
                  bobot_ps(d, "2019", setdiff(KOV, "area")),   # 2019 hanya DKI
                  d |> filter(tahun == "2026") |> mutate(ps = NA_real_, w = 1)) |>
    mutate(tahun = factor(tahun, levels = c("2019", "2022", "2026")))
  acuan <- dw |> filter(tahun == "2026")

  hasil <- map_dfr(KPI$kpi, function(k) {
    dk <- dw |> filter(!is.na(.data[[k]]))
    m  <- suppressWarnings(glm(reformulate(c("tahun", KOV), k), quasibinomial, dk, weights = w))
    ac <- acuan |> filter(!is.na(.data[[k]]))
    eta <- map(c("2019", "2022", "2026"), function(t)
      predict(m, newdata = mutate(ac, tahun = factor(t, levels = levels(dw$tahun))), type = "link"))
    names(eta) <- c("2019", "2022", "2026")
    tibble(kpi = k,
           mentah_2019 = mean(d[[k]][d$tahun == "2019"], na.rm = TRUE),
           mentah_2022 = mean(d[[k]][d$tahun == "2022"], na.rm = TRUE),
           mentah_2026 = mean(d[[k]][d$tahun == "2026"], na.rm = TRUE),
           p_2019 = mean(plogis(eta$`2019`)), p_2022 = mean(plogis(eta$`2022`)),
           p_2026 = mean(plogis(eta$`2026`)), eta22 = list(eta$`2022`))
  }) |>
    left_join(select(KPI, kpi, keluarga), by = "kpi") |>
    mutate(tren_f2f = plogis(qlogis(p_2019) + 3 / 7 * (qlogis(p_2026) - qlogis(p_2019))),
           d_logit  = qlogis(p_2022) - qlogis(tren_f2f),
           plafon   = pmax(p_2019, p_2022, p_2026) >= .95)

  delta <- hasil |> filter(!plafon) |> group_by(keluarga) |> summarise(delta = mean(d_logit), .groups = "drop")
  hasil <- hasil |> left_join(delta, by = "keluarga") |>
    mutate(p_2022_setara = map2_dbl(eta22, delta, ~ mean(plogis(.x - .y)))) |>
    select(-eta22)
  list(hasil = hasil, delta = delta, dw = dw)
}

est <- pipeline(data_resp)
print(est$delta)

# ---- Bootstrap ----------------------------------------------------------------
B <- 400
message("bootstrap B = ", B, " ...")
boot <- map_dfr(seq_len(B), function(b) {
  db <- data_resp |> group_by(tahun) |> slice_sample(prop = 1, replace = TRUE) |> ungroup()
  r <- tryCatch(pipeline(db), error = function(e) NULL)
  if (is.null(r)) return(NULL)
  bind_rows(r$hasil |> select(kpi, p_2019, p_2022, p_2022_setara, p_2026, d_logit) |> mutate(b = b),
            r$delta |> transmute(kpi = paste0("delta::", keluarga), d_logit = delta, b = b))
})
ci <- boot |>
  pivot_longer(c(p_2019, p_2022, p_2022_setara, p_2026, d_logit), values_drop_na = TRUE) |>
  group_by(kpi, name) |>
  summarise(lo = quantile(value, .025), hi = quantile(value, .975), .groups = "drop")

H <- est$hasil |> left_join(select(KPI, kpi, label), by = "kpi")
ci_delta <- ci |> filter(grepl("^delta::", kpi)) |> mutate(keluarga = sub("delta::", "", kpi)) |>
  select(keluarga, lo, hi) |> left_join(est$delta, by = "keluarga")
print(ci_delta)

# =============================================================================
# TABEL
# =============================================================================
profil <- data_resp |> group_by(tahun) |>
  summarise(n = n(), pelajar = mean(pekerjaan == "Pelajar/Mahasiswa"),
            muda = mean(usia_grp == "13-19"), sesbawah = mean(ses == "Menengah bawah"),
            .groups = "drop")
tulis_tabel(tibble(
  Tahun = c("2019", "2022", "2026"),
  `Cara survei` = c("Tatap muka, rumah ke rumah (acak)", "Telepon, responden berantai (*snowball*)",
                    "Tatap muka, dicegat di lokasi ramai (*central location*)"),
  Wilayah = c("DKI Jakarta saja", "4 wilayah", "4 wilayah"),
  Responden = profil$n,
  `% pelajar/mahasiswa` = persen(profil$pelajar),
  `% usia 13-19` = persen(profil$muda)), "Profil tiga riset")

ess <- est$dw |> group_by(tahun) |> summarise(n = n(), ess = sum(w)^2 / sum(w^2), wmax = max(w), .groups = "drop")
tulis_tabel(ess |> transmute(Tahun = tahun, `Responden` = n, `Responden efektif setelah dibobot` = koma(ess),
                             `Bobot terbesar` = koma(wmax, 2)), "Ukuran sampel efektif")

tulis_tabel(ci_delta |> transmute(
  `Keluarga pertanyaan` = keluarga,
  `Efek metode (log-odds)` = koma(delta, 2),
  `Rentang 95%` = paste0(koma(lo, 2), " s.d. ", koma(hi, 2)),
  `Peluang menjawab "ya" (kali lipat)` = paste0(koma(exp(delta), 1), "x"),
  `Nilai "sebenarnya" di simulasi` = paste0(koma(exp(DELTA_BENAR[keluarga]), 1), "x")), "Efek metode")

tab_akhir <- H |> left_join(ci |> filter(name == "p_2022_setara") |> select(kpi, lo, hi), by = "kpi") |>
  transmute(Indikator = gsub("\n", " ", label),
            `2019` = persen(p_2019),
            `2022 telepon (mentah)` = persen(mentah_2022),
            `2022 setara tatap muka` = paste0("**", persen(p_2022_setara), "**"),
            `Rentang 95%` = paste0(persen(lo), "–", persen(hi)),
            `2026` = persen(p_2026))
tulis_tabel(tab_akhir, "Hasil akhir")

tulis_tabel(H |> transmute(Indikator = gsub("\n", " ", label),
                           `2019` = persen(mentah_2019), `2022` = persen(mentah_2022), `2026` = persen(mentah_2026)),
            "Angka mentah")

# =============================================================================
# GRAFIK
# =============================================================================
LAB_GEL <- c(`2019` = "2019 · tatap muka (rumah ke rumah)", `2022` = "2022 · telepon (berantai)",
             `2026` = "2026 · tatap muka (central location)")
WARNA_GEL <- setNames(c(F2F_19, PHONE, F2F_26), LAB_GEL)

# ---- g1: lonjakan angka mentah ---------------------------------------------------
k1 <- c("p1m", "promoter", "fi_serbuk", "trial_oranyo")
d1 <- H |> filter(kpi %in% k1) |>
  select(kpi, label, `2019` = mentah_2019, `2022` = mentah_2022, `2026` = mentah_2026) |>
  pivot_longer(c(`2019`, `2022`, `2026`), names_to = "tahun", values_to = "p") |>
  mutate(label = factor(label, levels = H$label[match(k1, H$kpi)]), gel = factor(LAB_GEL[tahun], levels = LAB_GEL))
g1 <- ggplot(d1, aes(label, p, fill = gel)) +
  geom_col(position = position_dodge(.8), width = .74) +
  geom_text(aes(label = round(100 * p)), position = position_dodge(.8), vjust = -.45, size = 4.3, colour = "#333333") +
  scale_fill_manual(values = WARNA_GEL) +
  scale_y_continuous(labels = label_percent(), limits = c(0, 1), expand = expansion(c(0, .02))) +
  labs(x = NULL, y = NULL, title = "Tahun 2022 selalu paling tinggi, bahkan untuk merek pesaing",
       subtitle = "Angka mentah (belum disesuaikan apa pun) dari tiga riset", caption = CAP) +
  tema + theme(panel.grid.major.x = element_blank())
simpan(g1, "g1-lonjakan-mentah.png")

# ---- g2: komposisi pekerjaan & usia sebelum/sesudah dibobot -------------------------
komp <- function(v) {
  dw <- est$dw
  bind_rows(
    dw |> filter(tahun == "2022") |> count(lv = .data[[v]]) |> mutate(p = n / sum(n), versi = "2022 asli"),
    dw |> filter(tahun == "2022") |> count(lv = .data[[v]], wt = w) |> mutate(p = n / sum(n), versi = "2022 setelah dibobot"),
    dw |> filter(tahun == "2026") |> count(lv = .data[[v]]) |> mutate(p = n / sum(n), versi = "2026 (acuan)")
  ) |> mutate(var = v)
}
d2 <- bind_rows(komp("pekerjaan") |> mutate(var = "Pekerjaan"), komp("usia_grp") |> mutate(var = "Kelompok usia")) |>
  mutate(versi = factor(versi, levels = c("2022 asli", "2022 setelah dibobot", "2026 (acuan)")))
pl_komp <- function(v, judul) {
  ggplot(filter(d2, var == v), aes(lv, p, fill = versi)) +
    geom_col(position = position_dodge(.8), width = .74) +
    geom_text(aes(label = round(100 * p)), position = position_dodge(.8), vjust = -.45, size = 3.5, colour = "#333333") +
    scale_fill_manual(values = c(PHONE, SETARA, F2F_26)) +
    scale_y_continuous(labels = label_percent(), expand = expansion(c(0, .12))) +
    scale_x_discrete(labels = label_wrap(12)) +
    labs(x = NULL, y = NULL, subtitle = judul) + tema + theme(panel.grid.major.x = element_blank())
}
g2 <- (pl_komp("Pekerjaan", "Pekerjaan") | pl_komp("Kelompok usia", "Kelompok usia")) +
  plot_layout(guides = "collect") +
  plot_annotation(title = "Pembobotan membuat responden 2022 \"mirip\" responden 2026",
                  subtitle = "Pelajar & usia belasan kurang terwakili di survei telepon; bobot menaikkan suara mereka",
                  caption = CAP, theme = tema)
simpan(g2, "g2-komposisi-bobot.png", w = 12, h = 5.6)

# ---- g3: love plot (selisih komposisi sebelum/sesudah) -------------------------------
smd_tab <- map_dfr(c("2022", "2019"), function(th) {
  kov <- if (th == "2019") setdiff(KOV, "area") else KOV
  map_dfr(kov, function(v) {
    a <- est$dw |> filter(tahun == th); t <- est$dw |> filter(tahun == "2026")
    map_dfr(levels(data_resp[[v]]), function(l) {
      pt <- mean(t[[v]] == l); pa <- mean(a[[v]] == l); pw <- weighted.mean(a[[v]] == l, a$w)
      s  <- sqrt((pt * (1 - pt) + pa * (1 - pa)) / 2)
      if (s == 0) return(NULL)
      tibble(banding = paste0(th, " vs 2026"), var = paste0(l), kov = v,
             Sebelum = abs(pa - pt) / s, Sesudah = abs(pw - pt) / s)
    })
  })
}) |> pivot_longer(c(Sebelum, Sesudah), names_to = "status", values_to = "smd") |>
  mutate(status = paste(status, "dibobot"), banding = factor(banding, levels = c("2022 vs 2026", "2019 vs 2026")))
urut <- smd_tab |> filter(status == "Sebelum dibobot", banding == "2022 vs 2026") |> arrange(smd) |> pull(var)
smd_tab <- smd_tab |> mutate(var = factor(var, levels = unique(c(urut, smd_tab$var))))
g3 <- ggplot(smd_tab, aes(smd, var)) +
  annotate("rect", xmin = 0, xmax = .1, ymin = -Inf, ymax = Inf, fill = SETARA, alpha = .08) +
  geom_vline(xintercept = .1, linetype = 2, colour = SETARA) +
  geom_line(aes(group = var), colour = "grey80") +
  geom_point(aes(colour = status), size = 2.8) +
  facet_wrap(~ banding) +
  scale_colour_manual(values = c(PHONE, SETARA)) +
  labs(x = "Selisih komposisi terstandar (SMD, nilai mutlak)", y = NULL,
       title = "Setelah dibobot, hampir semua karakteristik masuk zona \"seimbang\"",
       subtitle = "Zona hijau: SMD di bawah 0,1 (dianggap seimbang). Kelompok wilayah tidak dipakai pada 2019 karena seluruhnya DKI Jakarta",
       caption = CAP) + tema
simpan(g3, "g3-love-plot.png", w = 11, h = 7.5)

# ---- g4: ide dua titik tatap muka mengapit 2022 --------------------------------------
r <- H |> filter(kpi == "p1m")
d4 <- tibble(x = c(2019, 2026), y = c(r$p_2019, r$p_2026))
g4 <- ggplot() +
  geom_line(data = tibble(x = c(2019, 2022, 2026), y = c(r$p_2019, r$tren_f2f, r$p_2026)), aes(x, y),
            colour = F2F_26, linetype = 2, linewidth = 1) +
  annotate("segment", x = 2022.18, xend = 2022.18, y = r$p_2022 - .012, yend = r$tren_f2f + .012,
           colour = "grey30", linewidth = .8, arrow = arrow(ends = "both", length = unit(.18, "cm"))) +
  geom_point(data = d4, aes(x, y), colour = F2F_26, size = 6) +
  annotate("point", x = 2022, y = r$tren_f2f, colour = F2F_26, size = 6, shape = 21, fill = "white", stroke = 1.6) +
  annotate("point", x = 2022, y = r$p_2022, colour = PHONE, size = 6) +
  annotate("text", x = 2019, y = r$p_2019, label = persen(r$p_2019), vjust = -1.6, size = 4.6, colour = F2F_26, fontface = "bold") +
  annotate("text", x = 2026, y = r$p_2026, label = persen(r$p_2026), vjust = -1.6, size = 4.6, colour = F2F_26, fontface = "bold") +
  annotate("text", x = 2021.85, y = r$p_2022, label = paste0("Telepon: ", persen(r$p_2022)), hjust = 1, size = 4.4, colour = PHONE, fontface = "bold") +
  annotate("text", x = 2022, y = r$tren_f2f - .045, label = paste0("Seharusnya (tren tatap muka): ", persen(r$tren_f2f)),
           hjust = .5, size = 4.2, colour = F2F_26) +
  annotate("text", x = 2022.35, y = (r$p_2022 + r$tren_f2f) / 2, label = "selisih ini =\n\"efek telepon\"\n+ gejolak pasar",
           hjust = 0, size = 4, colour = "grey25", lineheight = .95) +
  scale_x_continuous(breaks = c(2019, 2022, 2026), limits = c(2017.3, 2026.6)) +
  scale_y_continuous(labels = label_percent(), limits = c(.3, .85)) +
  labs(x = NULL, y = NULL, title = "Dua titik tatap muka \"mengapit\" titik telepon",
       subtitle = "Contoh: minum Sejuk dalam 1 bulan terakhir (sudah disamakan komposisinya ke profil 2026)",
       caption = CAP) + tema
simpan(g4, "g4-dua-titik.png", w = 10.5, h = 5.8)

# ---- g5: deviasi per KPI & efek metode per keluarga ----------------------------------
d5 <- H |> left_join(ci |> filter(name == "d_logit") |> select(kpi, lo, hi), by = "kpi") |>
  mutate(label1 = gsub("\n", " ", label), label1 = reorder(label1, d_logit))
g5 <- ggplot(d5, aes(d_logit, label1)) +
  geom_rect(data = ci_delta, aes(xmin = lo, xmax = hi, ymin = -Inf, ymax = Inf), inherit.aes = FALSE,
            fill = PHONE, alpha = .12) +
  geom_vline(data = ci_delta, aes(xintercept = delta), colour = PHONE, linewidth = 1) +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = 0, orientation = "y", colour = "grey60", linewidth = .7) +
  geom_point(aes(shape = plafon), size = 3.4, colour = F2F_26, fill = "white", stroke = 1.2) +
  geom_text(data = ci_delta, aes(x = delta, y = Inf, label = paste0("rata-rata = ", koma(exp(delta), 1), "x")),
            inherit.aes = FALSE, vjust = 1.4, hjust = -.06, colour = PHONE, fontface = "bold", size = 3.8) +
  facet_wrap(~ keluarga, ncol = 1, scales = "free_y") +
  scale_shape_manual(values = c(`FALSE` = 19, `TRUE` = 21), labels = c("dipakai menghitung rata-rata", "tidak dipakai (angka mendekati 100%)")) +
  labs(x = "Selisih telepon 2022 terhadap garis tren tatap muka (skala log-odds)", y = NULL,
       title = "Lewat telepon, hampir semua indikator \"melambung\" ke arah yang sama",
       subtitle = "Titik = selisih per indikator; garis oranye & pita = efek metode per keluarga pertanyaan (95%)",
       caption = CAP) + tema + theme(plot.title.position = "plot")
simpan(g5, "g5-efek-metode.png", w = 11, h = 7)

# ---- g6: hasil akhir tren ---------------------------------------------------------
k6 <- c("p1m", "p12m", "promoter", "fi_serbuk", "tom_jeruk", "trial_oranyo")
ci_w <- ci |> filter(kpi %in% k6, name %in% c("p_2019", "p_2022_setara", "p_2026"))
d6 <- H |> filter(kpi %in% k6) |>
  select(kpi, label, `p_2019`, `p_2022_setara`, `p_2026`) |>
  pivot_longer(-c(kpi, label)) |> left_join(ci_w, by = c("kpi", "name")) |>
  mutate(x = c(p_2019 = 2019, p_2022_setara = 2022, p_2026 = 2026)[name],
         jenis = ifelse(name == "p_2022_setara", "2022 setara tatap muka", "Tatap muka"),
         label = factor(label, levels = H$label[match(k6, H$kpi)]))
d6_tel <- H |> filter(kpi %in% k6) |> transmute(label = factor(label, levels = levels(d6$label)), x = 2022, value = mentah_2022,
                                                jenis = "2022 telepon (mentah, tidak dipakai)")
g6 <- ggplot(d6, aes(x, value)) +
  geom_line(colour = "grey70", linewidth = .9) +
  geom_errorbar(aes(ymin = lo, ymax = hi, colour = jenis), width = .45, linewidth = .7) +
  geom_point(aes(colour = jenis), size = 3.6) +
  geom_point(data = d6_tel, aes(colour = jenis), shape = 21, fill = "white", size = 3.6, stroke = 1.2) +
  geom_text(aes(label = round(100 * value), colour = jenis), nudge_x = .55, size = 3.8, fontface = "bold", show.legend = FALSE) +
  facet_wrap(~ label, scales = "free_y", ncol = 3) +
  scale_colour_manual(values = c(`Tatap muka` = F2F_26, `2022 setara tatap muka` = SETARA,
                                 `2022 telepon (mentah, tidak dipakai)` = PHONE),
                      breaks = c("Tatap muka", "2022 setara tatap muka", "2022 telepon (mentah, tidak dipakai)")) +
  scale_x_continuous(breaks = c(2019, 2022, 2026), limits = c(2018.3, 2026.9)) +
  scale_y_continuous(labels = label_percent(accuracy = 1), expand = expansion(.15)) +
  labs(x = NULL, y = NULL, title = "Setelah dikoreksi, tren 2019 → 2022 → 2026 jadi masuk akal",
       subtitle = "Garis vertikal = rentang keyakinan 95% (bootstrap 400 kali); semua angka distandardisasi ke profil 2026",
       caption = CAP) + tema
simpan(g6, "g6-hasil-tren.png", w = 12, h = 7.4)

message("selesai")
