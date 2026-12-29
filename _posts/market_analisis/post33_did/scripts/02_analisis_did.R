# =============================================================================
# 02_analisis_did.R
# Analisis Difference-in-Differences: 3 campaign digital Sejuk
#
# SEMUA DATA FIKTIF (dibangkitkan oleh 01_bangkitkan_data.R).
# Merek "Sejuk" (PT Kira-Kira Makmur), "Oranyo", "Jusbro" tidak nyata.
#
# Alur:
#   1. Cek kualitas data sell-out (sebelum memilih wilayah)
#   2. Cek keseimbangan wilayah studi (A / B / C / Kontrol)
#   3. Tren sell-out: apakah sejajar sebelum campaign? (parallel trends)
#   4. Event study bulanan  -> pre-trend & dinamika efek
#   5. DID utama sell-out (selama & pasca campaign) + uji permutasi
#   6. Membedah efek: per tipe outlet & ukuran kemasan
#   7. Survei: cek paparan (recall) & ingatan palsu
#   8. Survei: DID pada perilaku membeli
#   9. Perbandingan naif vs DID (ITT) vs efek bagi yang terpapar (TOT)
#  10. Efisiensi: tambahan sell-out per rupiah anggaran
#  11. Cocokkan dengan kunci jawaban
#
# Menjalankan:  Rscript 02_analisis_did.R
# Luaran: PNG di folder induk, tabel markdown di scripts/tabel_markdown.txt
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(purrr)
  library(ggplot2); library(scales); library(patchwork)
  library(sandwich); library(lmtest)
})
set.seed(2027)
options(scipen = 999)

arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
OUT       <- dirname(DIR_SKRIP)
DIR_DATA  <- file.path(OUT, "data")

# ---- palet & tema -----------------------------------------------------------
WARNA <- c("Campaign A" = "#e07b39", "Campaign B" = "#1f77b4", "Campaign C" = "#2e8b57", "Kontrol" = "#9aa5b1")
ABU <- "#9aa5b1"
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#777777", hjust = 0, size = 9),
        axis.text = element_text(colour = "#555555"),
        strip.text = element_text(face = "bold", size = 11.5),
        legend.position = "top", legend.title = element_blank())
CAP <- "Data fiktif (dummy) untuk ilustrasi. Merek 'Sejuk', 'Oranyo', dan 'Jusbro' serta nama wilayah tidak nyata."
simpan <- function(g, nama, w = 11, h = 5.8) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
koma   <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
persen <- function(x, d = 1) paste0(ifelse(x > 0, "+", ""), koma(x, d), "%")
pp     <- function(x, d = 1) paste0(ifelse(x > 0, "+", ""), koma(x, d), " poin")
bintang <- function(p) case_when(p < .01 ~ "***", p < .05 ~ "**", p < .10 ~ "*", TRUE ~ "")

TABEL <- file.path(DIR_SKRIP, "tabel_markdown.txt")
cat("", file = TABEL)
tulis_tabel <- function(df, judul) {
  baris <- c(paste0("### ", judul), "",
             paste0("| ", paste(names(df), collapse = " | "), " |"),
             paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
             apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")), "", "")
  cat(baris, file = TABEL, sep = "\n", append = TRUE)
}
KAMP <- c("Campaign A", "Campaign B", "Campaign C")
ym2date <- function(x) as.Date(paste0(x, "-01"))
AWAL <- ym2date("2027-06"); AKHIR <- ym2date("2027-08")

# ---- baca data --------------------------------------------------------------
wilayah <- read.csv(file.path(DIR_DATA, "wilayah.csv"))
rencana <- read.csv(file.path(DIR_DATA, "rencana_campaign.csv"))
so      <- read.csv(file.path(DIR_DATA, "sellout_bulanan.csv.gz"))   # read.csv bisa langsung membaca .gz
survei  <- read.csv(file.path(DIR_DATA, "survei_konsumen.csv"))
studi   <- wilayah %>% filter(terpilih_studi) %>% select(kode_wilayah, nama_wilayah, blok, kelompok)

# =============================================================================
# 1. CEK KUALITAS DATA (memakai data s.d. Des 2026, semua 40 kandidat)
# =============================================================================
agr_all <- so %>% filter(bulan <= "2026-12") %>%
  group_by(kode_wilayah, bulan) %>%
  summarise(nilai = sum(nilai_rp), n_outlet = n_distinct(kode_outlet[qty_unit > 0]), .groups = "drop") %>%
  group_by(bulan) %>% mutate(dev = log(nilai) - mean(log(nilai))) %>% ungroup() %>%
  group_by(kode_wilayah) %>% mutate(dev = dev - mean(dev)) %>% ungroup() %>%
  left_join(wilayah %>% select(kode_wilayah, nama_wilayah, lolos_cek_data), by = "kode_wilayah") %>%
  mutate(tgl = ym2date(bulan))

g1 <- ggplot(agr_all, aes(tgl, dev, group = kode_wilayah)) +
  geom_line(data = ~ filter(.x, lolos_cek_data), colour = ABU, alpha = .35) +
  geom_line(data = ~ filter(.x, !lolos_cek_data), aes(colour = nama_wilayah), linewidth = 1.1) +
  scale_colour_manual(values = c("#c0392b", "#8e44ad")) +
  scale_y_continuous(labels = function(x) persen(100 * (exp(x) - 1), 0)) +
  labs(title = "Langkah 1: buang wilayah yang datanya 'aneh' sebelum memilih",
       subtitle = "Sell-out tiap wilayah relatif terhadap rata-rata semua wilayah di bulan yang sama (garis abu = 38 wilayah normal)",
       x = NULL, y = "Selisih dari pola umum", caption = CAP) + tema
simpan(g1, "did-g1-cek-kualitas-data.png")

tulis_tabel(wilayah %>% filter(!lolos_cek_data) %>%
              transmute(Wilayah = nama_wilayah, `Lonjakan terbesar` = koma(lonjakan_max, 2),
                        `Rasio outlet maks/min` = koma(perubahan_outlet, 2)),
            "Wilayah yang gugur di cek kualitas data")

# =============================================================================
# 2. KESEIMBANGAN WILAYAH STUDI
# =============================================================================
seimbang <- wilayah %>% filter(terpilih_studi) %>%
  group_by(Kelompok = kelompok) %>%
  summarise(`Populasi (ribu)` = koma(mean(populasi_ribu)),
            `% urban` = koma(mean(persen_urban), 1),
            `Penetrasi internet` = koma(mean(penetrasi_internet), 1),
            `% SES AB` = koma(mean(persen_ses_ab), 1),
            `% pengguna medsos` = koma(mean(persen_pengguna_medsos), 1),
            `Sell-out/kapita 2026 (Rp)` = koma(mean(sellout_per_kapita_2026)),
            `Tumbuh sell-out/th` = persen(100 * mean(tumbuh_tahunan_sellout)), .groups = "drop")
tulis_tabel(seimbang, "Profil rata-rata wilayah per kelompok (5 wilayah per kelompok)")
tulis_tabel(wilayah %>% filter(terpilih_studi) %>% arrange(blok, kelompok) %>%
              select(Blok = blok, Kelompok = kelompok, Wilayah = nama_wilayah) %>%
              pivot_wider(names_from = Kelompok, values_from = Wilayah),
            "Hasil pengacakan di dalam blok")

# =============================================================================
# 3. PANEL WILAYAH-BULAN & PLOT TREN
# =============================================================================
panel <- so %>% inner_join(studi, by = "kode_wilayah") %>%
  group_by(kode_wilayah, nama_wilayah, blok, kelompok, bulan) %>%
  summarise(nilai = sum(nilai_rp), .groups = "drop") %>%
  mutate(tgl = ym2date(bulan), ly = log(nilai),
         fase = case_when(tgl < AWAL ~ "pra", tgl <= AKHIR ~ "selama", TRUE ~ "pasca"),
         blok_bulan = paste(blok, bulan))

# indeks: rata-rata 2026 = 100 per wilayah, lalu dirata-rata per kelompok
tren <- panel %>% group_by(kode_wilayah) %>%
  mutate(indeks = 100 * nilai / mean(nilai[substr(bulan, 1, 4) == "2026"])) %>%
  group_by(kelompok, tgl) %>% summarise(indeks = mean(indeks), .groups = "drop")

g2 <- ggplot(tren, aes(tgl, indeks, colour = kelompok)) +
  annotate("rect", xmin = AWAL, xmax = ym2date("2027-09") - 1, ymin = -Inf, ymax = Inf, fill = "#fde9d9", alpha = .7) +
  annotate("text", x = AWAL - 10, y = max(tren$indeks) + 4, hjust = 1, label = "Campaign Jun-Agu 2027 →", size = 3.4, colour = "#a0522d") +
  geom_line(linewidth = .9) + scale_colour_manual(values = WARNA) +
  scale_x_date(date_breaks = "6 months", date_labels = "%b %y") +
  labs(title = "Sebelum campaign, keempat kelompok bergerak sejajar",
       subtitle = "Indeks nilai sell-out (rata-rata 2026 = 100). Naik-turun bersama = Ramadan-Lebaran dan musim kemarau",
       x = NULL, y = "Indeks sell-out", caption = CAP) + tema
simpan(g2, "did-g2-tren-paralel.png")

# =============================================================================
# 4. EVENT STUDY (Jan 2026 - Okt 2027; acuan = Mei 2027, sebulan sebelum campaign)
# =============================================================================
es_dat <- panel %>% filter(bulan >= "2026-01") %>%
  mutate(rel = (as.integer(format(tgl, "%Y")) - 2027) * 12 + as.integer(format(tgl, "%m")) - 6)
for (k in KAMP) for (r in setdiff(sort(unique(es_dat$rel)), -1)) {
  es_dat[[sprintf("d_%s_%s", substr(k, 10, 10), ifelse(r < 0, paste0("m", -r), r))]] <- as.numeric(es_dat$kelompok == k & es_dat$rel == r)
}
dv <- grep("^d_", names(es_dat), value = TRUE)
m_es <- lm(reformulate(c(dv, "factor(kode_wilayah)", "factor(blok_bulan)"), "ly"), es_dat)
V_es <- vcovCL(m_es, cluster = ~ kode_wilayah)
es <- tibble(var = dv, est = coef(m_es)[dv], se = sqrt(diag(V_es))[dv]) %>%
  mutate(kelompok = paste("Campaign", substr(var, 3, 3)),
         rel = as.integer(sub("m", "-", sub("^d_._", "", var)))) %>%
  bind_rows(tibble(kelompok = KAMP, rel = -1L, est = 0, se = 0))

g3 <- ggplot(es, aes(rel, 100 * est, colour = kelompok)) +
  annotate("rect", xmin = -.5, xmax = 2.5, ymin = -Inf, ymax = Inf, fill = "#fde9d9", alpha = .7) +
  geom_hline(yintercept = 0, colour = "#555555") +
  geom_pointrange(aes(ymin = 100 * (est - 1.96 * se), ymax = 100 * (est + 1.96 * se)), size = .3) +
  geom_line(alpha = .5) + facet_wrap(~ kelompok, ncol = 1) + scale_colour_manual(values = WARNA, guide = "none") +
  scale_x_continuous(breaks = seq(-17, 4, 2)) +
  labs(title = "Event study: selisih vs kontrol, bulan demi bulan",
       subtitle = "Bulan 0 = Jun 2027 (campaign mulai), acuan = bulan -1 (Mei 2027). Garis = rentang keyakinan 95%",
       x = "Bulan relatif terhadap awal campaign", y = "Selisih log sell-out (x100 ~ %)", caption = CAP) + tema
simpan(g3, "did-g3-event-study.png", h = 8.5)

pra <- es %>% filter(rel < -1) %>% group_by(Kelompok = kelompok) %>%
  summarise(`Bulan pra-campaign diuji` = n(), `Rata-rata selisih` = persen(100 * mean(est)),
            `Bulan signifikan (5%)` = sum(abs(est / se) > 1.96), .groups = "drop")
tulis_tabel(pra, "Cek pre-trend dari event study (Jan 2026 - Apr 2027)")

# =============================================================================
# 5. DID UTAMA SELL-OUT
#    log(nilai) = efek wilayah + efek blok x bulan + delta per campaign x fase
# =============================================================================
panel <- panel %>% mutate(
  A_selama = as.numeric(kelompok == "Campaign A" & fase == "selama"),
  B_selama = as.numeric(kelompok == "Campaign B" & fase == "selama"),
  C_selama = as.numeric(kelompok == "Campaign C" & fase == "selama"),
  A_pasca  = as.numeric(kelompok == "Campaign A" & fase == "pasca"),
  B_pasca  = as.numeric(kelompok == "Campaign B" & fase == "pasca"),
  C_pasca  = as.numeric(kelompok == "Campaign C" & fase == "pasca"))
TRT <- c("A_selama","B_selama","C_selama","A_pasca","B_pasca","C_pasca")
f_did <- reformulate(c(TRT, "factor(kode_wilayah)", "factor(blok_bulan)"), "ly")
m_did <- lm(f_did, panel)
V_did <- vcovCL(m_did, cluster = ~ kode_wilayah)
ct <- coeftest(m_did, vcov = V_did)[TRT, ]

# ---- uji permutasi: acak ulang label campaign di dalam blok (sesuai desain) ----
# FWL: residualkan y & dummy treatment terhadap efek tetap sekali saja
X0 <- model.matrix(~ factor(kode_wilayah) + factor(blok_bulan), panel)
q0 <- qr(X0); ry <- qr.resid(q0, panel$ly)
est_perm <- function(kel_map) {
  kel <- kel_map[panel$kode_wilayah]
  D <- sapply(TRT, function(v) as.numeric(kel == paste("Campaign", substr(v, 1, 1)) &
                                            panel$fase == sub("^._", "", v)))
  rD <- qr.resid(q0, D); drop(solve(crossprod(rD), crossprod(rD, ry)))
}
asli <- setNames(studi$kelompok, studi$kode_wilayah)
N_PERM <- 2000
perm <- t(replicate(N_PERM, {
  acak <- studi %>% group_by(blok) %>% mutate(k = sample(kelompok)) %>% ungroup()
  est_perm(setNames(acak$k, acak$kode_wilayah))
}))
p_perm <- colMeans(abs(perm) >= matrix(abs(est_perm(asli)), N_PERM, length(TRT), byrow = TRUE))

hasil_so <- tibble(var = TRT, est = ct[, 1], se = ct[, 2], p_cl = ct[, 4], p_perm = p_perm[TRT]) %>%
  mutate(kelompok = paste("Campaign", substr(var, 1, 1)),
         fase = ifelse(grepl("selama", var), "Selama (Jun-Agu)", "Pasca (Sep-Okt)"),
         efek = 100 * (exp(est) - 1), lo = 100 * (exp(est - 1.96 * se) - 1), hi = 100 * (exp(est + 1.96 * se) - 1))

tulis_tabel(hasil_so %>% arrange(kelompok, desc(fase)) %>%
              transmute(Campaign = kelompok, Fase = fase, `Efek sell-out` = paste0(persen(efek), bintang(p_cl)),
                        `Rentang 95%` = paste0(persen(lo), " s.d. ", persen(hi)),
                        `p (cluster)` = koma(p_cl, 3), `p (permutasi)` = koma(p_perm, 3)),
            "DID utama: efek campaign terhadap nilai sell-out (vs kontrol)")

# perbandingan antar-campaign (selama): A vs B, A vs C, B vs C
beda <- function(a, b) {
  d <- coef(m_did)[a] - coef(m_did)[b]
  s <- sqrt(V_did[a, a] + V_did[b, b] - 2 * V_did[a, b])
  tibble(Perbandingan = paste(sub("_selama", "", a), "vs", sub("_selama", "", b)),
         `Selisih efek` = paste0(ifelse(d > 0, "+", ""), koma(100 * d, 1), " poin log"),
         p = koma(2 * pnorm(-abs(d / s)), 3))
}
tulis_tabel(bind_rows(beda("A_selama", "B_selama"), beda("A_selama", "C_selama"), beda("B_selama", "C_selama")),
            "Apakah efek antar-campaign berbeda nyata? (selama campaign)")

g4 <- ggplot(hasil_so %>% mutate(fase = factor(fase, c("Selama (Jun-Agu)", "Pasca (Sep-Okt)"))),
             aes(efek, kelompok, colour = kelompok)) +
  geom_vline(xintercept = 0, colour = "#555555") +
  geom_pointrange(aes(xmin = lo, xmax = hi), linewidth = 1, size = .6) +
  geom_text(aes(label = paste0(persen(efek), "\np-perm ", koma(p_perm, 2))), vjust = -.6, size = 3.4, show.legend = FALSE) +
  facet_wrap(~ fase) + scale_colour_manual(values = WARNA, guide = "none") +
  scale_x_continuous(labels = function(x) persen(x, 0)) + scale_y_discrete(limits = rev(KAMP)) +
  labs(title = "Efek terhadap sell-out: A bertahan, B hanya 'memajukan' pembelian",
       subtitle = "Estimasi DID (vs kontrol) dengan rentang keyakinan 95%; p-perm = p-value uji permutasi dalam blok",
       x = "Efek terhadap nilai sell-out", y = NULL, caption = CAP) + tema
simpan(g4, "did-g4-efek-sellout.png", h = 5)

# =============================================================================
# 6. MEMBEDAH EFEK: per tipe outlet & kemasan (selama campaign)
# =============================================================================
BESAR <- c("SJ-R10", "SJ-B500", "SJ-RTD1L", "SJ-SR460")
segmen <- so %>% inner_join(studi, by = "kode_wilayah") %>%
  mutate(kanal = ifelse(tipe_outlet == "Online", "Online", "Offline (tradisional + modern)"),
         kemasan = ifelse(kode_sku %in% BESAR, "Kemasan besar", "Kemasan kecil")) %>%
  group_by(kode_wilayah, blok, kelompok, bulan, kanal, kemasan) %>%
  summarise(nilai = sum(nilai_rp), .groups = "drop") %>%
  mutate(tgl = ym2date(bulan), fase = case_when(tgl < AWAL ~ "pra", tgl <= AKHIR ~ "selama", TRUE ~ "pasca")) %>%
  filter(fase != "pasca")

efek_seg <- segmen %>% group_by(kanal, kemasan) %>% group_modify(function(d, k) {
  d <- d %>% mutate(A = as.numeric(kelompok == "Campaign A" & fase == "selama"),
                    B = as.numeric(kelompok == "Campaign B" & fase == "selama"),
                    C = as.numeric(kelompok == "Campaign C" & fase == "selama"))
  m <- lm(log(nilai) ~ A + B + C + factor(kode_wilayah) + factor(paste(blok, bulan)), d)
  cc <- coeftest(m, vcov = vcovCL(m, cluster = ~ kode_wilayah))[c("A", "B", "C"), ]
  tibble(kelompok = paste("Campaign", rownames(cc)), est = cc[, 1], p = cc[, 4])
}) %>% ungroup() %>% mutate(efek = 100 * (exp(est) - 1))

g5 <- ggplot(efek_seg, aes(kemasan, kelompok, fill = efek)) +
  geom_tile(colour = "white", linewidth = 1.5) +
  geom_text(aes(label = paste0(persen(efek), bintang(p))), size = 4.3) +
  facet_wrap(~ kanal) + scale_y_discrete(limits = rev(KAMP)) +
  scale_fill_gradient2(low = "#c0392b", mid = "white", high = "#1f77b4", midpoint = 0, guide = "none") +
  labs(title = "Dari mana tambahan penjualan datang?",
       subtitle = "Efek DID selama campaign per kanal x kemasan. Campaign B mendorong kemasan besar di kanal online",
       x = NULL, y = NULL, caption = paste(CAP, "\n*** p<0,01  ** p<0,05  * p<0,10")) + tema
simpan(g5, "did-g5-efek-per-segmen.png", h = 4.8)

# =============================================================================
# 7. SURVEI: CEK PAPARAN & INGATAN PALSU
# =============================================================================
sv <- survei %>% inner_join(studi %>% select(kode_wilayah, blok, kelompok), by = "kode_wilayah") %>%
  mutate(post = as.numeric(grepl("W2", gelombang)),
         beli_online     = as.numeric(beli_sejuk_3bln == 1 & kanal_beli_sejuk %in% "E-commerce/aplikasi"),
         beli_kemasan_bsr= as.numeric(beli_sejuk_3bln == 1 & kemasan_sejuk %in% "Renceng/box"),
         pembeli_baru    = as.numeric(beli_sejuk_3bln == 1 & pembeli_baru_sejuk %in% 1),
         tom_sejuk       = as.numeric(top_of_mind == "Sejuk"),
         bumo_sejuk      = as.numeric(merek_paling_sering == "Sejuk"),
         ingat_sendiri   = case_when(kelompok == "Campaign A" ~ ingat_iklan_A,
                                     kelompok == "Campaign B" ~ ingat_iklan_B,
                                     kelompok == "Campaign C" ~ ingat_iklan_C),
         A = as.numeric(kelompok == "Campaign A") * post,
         B = as.numeric(kelompok == "Campaign B") * post,
         C = as.numeric(kelompok == "Campaign C") * post)

recall <- sv %>% group_by(kelompok, gelombang) %>%
  summarise(`Iklan A` = mean(ingat_iklan_A), `Iklan B` = mean(ingat_iklan_B), `Iklan C` = mean(ingat_iklan_C),
            `Iklan palsu` = mean(ingat_iklan_palsu), .groups = "drop") %>%
  pivot_longer(-c(kelompok, gelombang), names_to = "materi", values_to = "persen")

g6 <- ggplot(recall, aes(materi, 100 * persen, fill = gelombang)) +
  geom_col(position = position_dodge(.8), width = .75) +
  geom_text(aes(label = koma(100 * persen, 0)), position = position_dodge(.8), vjust = -.3, size = 3) +
  facet_wrap(~ kelompok, nrow = 1) + scale_fill_manual(values = c("#c9d6e3", "#1f4e79")) +
  labs(title = "Cek paparan: iklan hanya diingat di wilayah tempat iklan itu tayang",
       subtitle = "% responden yang mengaku pernah melihat tiap materi iklan. 'Iklan palsu' tidak pernah tayang = ukuran ingatan keliru",
       x = NULL, y = "% responden", caption = CAP) + tema +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
simpan(g6, "did-g6-cek-paparan.png", w = 12, h = 5.5)

# =============================================================================
# 8. SURVEI: DID PERILAKU MEMBELI (linear probability model)
#    y = efek wilayah + efek gelombang + delta_A*A + delta_B*B + delta_C*C + kontrol profil
# =============================================================================
OUTCOME <- c(kenal_sejuk_dibantu = "Kenal Sejuk (dibantu)", tom_sejuk = "Top of mind Sejuk",
             beli_sejuk_3bln = "Beli Sejuk 3 bln", pembeli_baru = "Pembeli baru Sejuk",
             bumo_sejuk = "Sejuk merek paling sering", frek_beli_sejuk_sebulan = "Frekuensi beli Sejuk/bln",
             beli_online = "Beli Sejuk via online", beli_kemasan_bsr = "Beli Sejuk kemasan besar")
did_sv <- function(y, data = sv) {
  m <- lm(reformulate(c("A", "B", "C", "factor(kode_wilayah)", "post", "kelompok_usia", "jenis_kelamin", "ses"), y), data)
  cc <- coeftest(m, vcov = vcovCL(m, cluster = ~ kode_wilayah))[c("A", "B", "C"), ]
  tibble(outcome = y, kelompok = paste("Campaign", rownames(cc)), est = cc[, 1], se = cc[, 2], p = cc[, 4])
}
hasil_sv <- map_dfr(names(OUTCOME), did_sv) %>%
  mutate(label = factor(OUTCOME[outcome], OUTCOME),
         skala = ifelse(outcome == "frek_beli_sejuk_sebulan", 1, 100))

g7 <- ggplot(hasil_sv, aes(skala * est, kelompok, colour = kelompok)) +
  geom_vline(xintercept = 0, colour = "#555555") +
  geom_pointrange(aes(xmin = skala * (est - 1.96 * se), xmax = skala * (est + 1.96 * se)), size = .35) +
  facet_wrap(~ label, ncol = 4, scales = "free_x") +
  scale_colour_manual(values = WARNA, guide = "none") + scale_y_discrete(limits = rev(KAMP)) +
  labs(title = "Tiap campaign mengubah perilaku dengan cara berbeda",
       subtitle = "Efek DID survei (poin persen; frekuensi dalam kali/bulan) dengan rentang keyakinan 95%",
       x = "Efek vs kontrol", y = NULL, caption = CAP) + tema
simpan(g7, "did-g7-efek-survei.png", w = 13, h = 6.5)

tulis_tabel(hasil_sv %>%
              mutate(nilai = ifelse(skala == 1, paste0(ifelse(est > 0, "+", ""), koma(est, 2), " kali"), pp(100 * est)),
                     nilai = paste0(nilai, bintang(p))) %>%
              select(Indikator = label, kelompok, nilai) %>% pivot_wider(names_from = kelompok, values_from = nilai),
            "DID survei: perubahan perilaku vs kontrol (*** p<0,01 ** p<0,05 * p<0,10)")

# =============================================================================
# 9. NAIF vs DID (ITT) vs TOT  -- indikator: beli Sejuk 3 bulan
#    TOT = ITT / (kenaikan recall dikoreksi ingatan palsu)  ~ Wald/IV
# =============================================================================
hitung_trio <- function(d) {
  map_dfr(KAMP, function(k) {
    w2 <- d %>% filter(kelompok == k, post == 1)
    naif <- mean(w2$beli_sejuk_3bln[w2$ingat_sendiri == 1]) - mean(w2$beli_sejuk_3bln[w2$ingat_sendiri == 0])
    sub <- d %>% filter(kelompok %in% c(k, "Kontrol"))
    ingat_k <- sub[[paste0("ingat_iklan_", substr(k, 10, 10))]]
    tr <- as.numeric(sub$kelompok == k) * sub$post
    itt <- coef(lm(sub$beli_sejuk_3bln ~ tr + factor(sub$kode_wilayah) + sub$post))["tr"]
    fs  <- coef(lm(ingat_k ~ tr + factor(sub$kode_wilayah) + sub$post))["tr"]
    tibble(kelompok = k, naif = naif, itt = itt, kenaikan_recall = fs, tot = itt / fs)
  })
}
trio <- hitung_trio(sv)
# bootstrap: ambil ulang wilayah di dalam tiap kelompok
boot <- map_dfr(1:300, function(i) {
  pil <- studi %>% group_by(kelompok) %>% slice_sample(prop = 1, replace = TRUE) %>% ungroup() %>%
    mutate(kode_baru = paste0(kode_wilayah, "_", row_number()))
  d <- pil %>% select(kode_wilayah, kode_baru) %>% inner_join(sv, by = "kode_wilayah", relationship = "many-to-many") %>%
    mutate(kode_wilayah = kode_baru)
  hitung_trio(d)
})
ci <- boot %>% group_by(kelompok) %>%
  summarise(across(c(naif, itt, tot), list(lo = ~ quantile(.x, .025), hi = ~ quantile(.x, .975))), .groups = "drop")
trio_long <- trio %>% select(kelompok, naif, itt, tot) %>% pivot_longer(-kelompok, names_to = "metode", values_to = "est") %>%
  left_join(ci %>% pivot_longer(-kelompok, names_to = c("metode", ".value"), names_sep = "_"), by = c("kelompok", "metode")) %>%
  mutate(metode = factor(recode(metode, naif = "Naif: ingat iklan vs tidak (W2)",
                                itt = "DID (ITT): efek di level wilayah",
                                tot = "TOT: efek bagi yang benar-benar terpapar"),
                         c("Naif: ingat iklan vs tidak (W2)", "TOT: efek bagi yang benar-benar terpapar", "DID (ITT): efek di level wilayah")))

g8 <- ggplot(trio_long, aes(100 * est, metode, colour = metode)) +
  geom_vline(xintercept = 0, colour = "#555555") +
  geom_pointrange(aes(xmin = 100 * lo, xmax = 100 * hi), size = .5, linewidth = 1) +
  geom_text(aes(label = pp(100 * est, 0)), vjust = -.8, size = 3.4, show.legend = FALSE) +
  facet_wrap(~ kelompok, nrow = 1) +
  scale_colour_manual(values = c("#c0392b", "#8e44ad", "#1f4e79"), guide = "none") +
  labs(title = "Jangan bandingkan 'yang lihat iklan' vs 'yang tidak'",
       subtitle = "Efek terhadap % membeli Sejuk dalam 3 bulan. Algoritma iklan menyasar calon pembeli,\nsehingga perbandingan naif membesar-besarkan efek",
       x = "Efek (poin persen), rentang 95% bootstrap", y = NULL, caption = CAP) + tema
simpan(g8, "did-g8-naif-vs-did.png", w = 12, h = 5)

tot_benar <- read.csv(file.path(DIR_DATA, "kunci_jawaban_survei.csv")) %>% select(kelompok, tot_beli_3bln_pp, itt_beli_3bln_pp)
tulis_tabel(trio %>% left_join(tot_benar, by = "kelompok") %>%
              transmute(Campaign = kelompok, `Naif (ingat vs tidak)` = pp(100 * naif),
                               `DID / ITT` = pp(100 * itt), `Kenaikan recall` = pp(100 * kenaikan_recall),
                               `TOT = ITT / recall` = pp(100 * tot),
                               `ITT sebenarnya` = pp(itt_beli_3bln_pp), `TOT sebenarnya` = pp(tot_beli_3bln_pp)),
            "Beli Sejuk 3 bulan: naif vs DID vs TOT")

# =============================================================================
# 10. EFISIENSI: tambahan nilai sell-out per Rp 1 anggaran
#     tambahan = aktual - aktual/exp(delta) di wilayah treatment (selama + pasca)
# =============================================================================
eff <- panel %>% filter(kelompok != "Kontrol", fase != "pra") %>%
  mutate(var = paste0(substr(kelompok, 10, 10), "_", fase)) %>%
  left_join(hasil_so %>% select(var, est, se), by = "var") %>%
  group_by(kelompok) %>%
  summarise(tambahan     = sum(nilai - nilai / exp(est)),
            tambahan_lo  = sum(nilai - nilai / exp(est - 1.96 * se)),
            tambahan_hi  = sum(nilai - nilai / exp(est + 1.96 * se)), .groups = "drop") %>%
  left_join(rencana %>% transmute(kelompok, anggaran = anggaran_juta_per_wilayah * 5 * 1e6), by = "kelompok") %>%
  mutate(rasio = tambahan / anggaran, rasio_lo = tambahan_lo / anggaran, rasio_hi = tambahan_hi / anggaran)

tulis_tabel(eff %>% transmute(Campaign = kelompok, `Anggaran (5 wilayah)` = paste0("Rp ", koma(anggaran / 1e6, 1), " jt"),
                              `Tambahan sell-out (Jun-Okt)` = paste0("Rp ", koma(tambahan / 1e6), " jt"),
                              `Per Rp 1 anggaran` = paste0("Rp ", koma(rasio, 2)),
                              `Rentang 95%` = paste0("Rp ", koma(rasio_lo, 2), " s.d. Rp ", koma(rasio_hi, 2))),
            "Efisiensi: tambahan nilai sell-out per rupiah anggaran (selama + pasca campaign)")

g9 <- ggplot(eff, aes(rasio, kelompok, colour = kelompok)) +
  geom_vline(xintercept = 1, linetype = 2, colour = "#555555") +
  geom_pointrange(aes(xmin = rasio_lo, xmax = rasio_hi), size = .7, linewidth = 1.1) +
  geom_text(aes(label = paste0("Rp ", koma(rasio, 2))), vjust = -1, size = 4, show.legend = FALSE) +
  scale_colour_manual(values = WARNA, guide = "none") + scale_y_discrete(limits = rev(KAMP)) +
  labs(title = "Setiap Rp 1 anggaran campaign menghasilkan berapa tambahan sell-out?",
       subtitle = "Jun-Okt 2027, rentang keyakinan 95%. Garis putus = impas secara nilai penjualan (belum memperhitungkan margin)",
       x = "Tambahan nilai sell-out per Rp 1 anggaran", y = NULL, caption = CAP) + tema
simpan(g9, "did-g9-efisiensi.png", h = 4.6)

# =============================================================================
# 11. COCOKKAN DENGAN KUNCI JAWABAN
# =============================================================================
kunci_so <- read.csv(file.path(DIR_DATA, "kunci_jawaban_sellout_total.csv")) %>%
  mutate(fase = ifelse(grepl("selama", fase), "Selama (Jun-Agu)", "Pasca (Sep-Okt)"))
kunci_sv <- read.csv(file.path(DIR_DATA, "kunci_jawaban_survei.csv"))
cocok <- bind_rows(
  hasil_so %>% left_join(kunci_so, by = c("kelompok", "fase")) %>%
    transmute(Campaign = kelompok, Indikator = paste("Sell-out", tolower(fase)),
              Sebenarnya = persen(efek_persen_nilai_sellout), Estimasi = persen(efek),
              `Rentang 95%` = paste0(persen(lo), " s.d. ", persen(hi)),
              `Tertangkap?` = ifelse(efek_persen_nilai_sellout >= lo & efek_persen_nilai_sellout <= hi, "ya", "tidak")),
  hasil_sv %>% filter(outcome %in% c("kenal_sejuk_dibantu", "beli_sejuk_3bln")) %>%
    left_join(kunci_sv, by = "kelompok") %>%
    mutate(benar = ifelse(outcome == "kenal_sejuk_dibantu", itt_kenal_pp, itt_beli_3bln_pp),
           lo = 100 * (est - 1.96 * se), hi = 100 * (est + 1.96 * se)) %>%
    transmute(Campaign = kelompok, Indikator = as.character(label), Sebenarnya = pp(benar), Estimasi = pp(100 * est),
              `Rentang 95%` = paste0(pp(lo), " s.d. ", pp(hi)),
              `Tertangkap?` = ifelse(benar >= lo & benar <= hi, "ya", "tidak"))
) %>% arrange(Campaign)
tulis_tabel(cocok, "Cek ke kunci jawaban: apakah DID menemukan efek yang ditanam?")

message("\nselesai. tabel: ", TABEL)
cat(readLines(TABEL), sep = "\n")
