# =============================================================================
# 01_bangkitkan_data.R
# Data rekaan untuk studi DID: "3 campaign digital, mana yang paling berefek?"
#
# SEMUA DATA DI SINI FIKTIF (dummy), dibangkitkan dengan R.
# Merek "Sejuk" (PT Kira-Kira Makmur) serta pesaing "Oranyo" & "Jusbro" tidak nyata.
# Nama kabupaten/kota juga fiktif.
#
# Alur cerita:
#   - 40 kabupaten/kota kandidat, sell-out bulanan per outlet x SKU
#     sejak Jan 2024 (riwayat 3 tahun s.d. Des 2026)
#   - Desember 2026 (= "hari ini"): tim memilih 20 wilayah yang mirip
#     (demografi + tren sell-out 2024-2026), dikelompokkan jadi 5 blok @4 wilayah,
#     lalu DIACAK di dalam blok: Campaign A / B / C / Kontrol
#   - Campaign digital berjalan Jun-Agu 2027 (menghindari Ramadan Feb-Mar 2027),
#     pengamatan pasca-campaign Sep-Okt 2027  -> data sell-out s.d. Okt 2027
#   - Survei konsumen 2 gelombang (repeated cross-section) di 20 wilayah studi:
#       W1 (baseline) Mei 2027, W2 (endline) akhir Agu 2027
#
# Menjalankan:  Rscript 01_bangkitkan_data.R
# Luaran (folder ../data):
#   wilayah.csv, rencana_campaign.csv, sellout_bulanan.csv.gz (terkompresi),
#   survei_konsumen.csv, kunci_jawaban.csv  (efek "sebenarnya" -> untuk cek analisis)
# =============================================================================
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(purrr) })
set.seed(2027)
options(scipen = 999)

arg_file  <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR_SKRIP <- if (length(arg_file)) dirname(normalizePath(arg_file)) else getwd()
DIR_DATA  <- file.path(dirname(DIR_SKRIP), "data")
dir.create(DIR_DATA, showWarnings = FALSE)
tulis <- function(df, nama) {
  # file berakhiran .gz otomatis dikompres (sell-out ~21 MB -> beberapa MB)
  tujuan <- file.path(DIR_DATA, nama)
  con <- if (grepl("\\.gz$", nama)) gzfile(tujuan, "w") else file(tujuan, "w")
  write.csv(df, con, row.names = FALSE, na = ""); close(con)
  message(sprintf("tersimpan: %-22s %8s baris", nama, format(nrow(df), big.mark = ".", decimal.mark = ",")))
}
z <- function(x) (x - mean(x)) / sd(x)

# =============================================================================
# 1. DATA WILAYAH (40 kandidat kabupaten/kota)
# =============================================================================
nama_wil <- c("Sukamaju","Tirtamulya","Karangsari","Wanareja","Cipta Asri","Sumberlaras",
              "Mekarjaya","Gunungsari","Rawabening","Talaga Biru","Sindangkasih","Banyuasri",
              "Lembah Hijau","Pasirwangi","Mulyorejo","Tanjung Sepi","Purwadana","Bukit Raya",
              "Sidomakmur","Teluk Indah","Batu Kencana","Sungai Lestari","Padang Teduh","Rimbajaya",
              "Lubuk Damai","Sekarwangi","Kedungasri","Majasari","Wonoasih","Tegal Permai",
              "Sukaresmi","Cikembang","Selaras","Dharmaraya","Ponorawa","Kertajaya",
              "Giri Mulya","Seruni","Arga Pura","Muara Tenang")
N_WIL <- length(nama_wil)

wilayah <- tibble(
  kode_wilayah = sprintf("KW%02d", 1:N_WIL),
  tipe         = sample(c("Kota", "Kabupaten"), N_WIL, TRUE, prob = c(.35, .65)),
  pulau        = sample(c("Jawa","Sumatera","Kalimantan","Sulawesi"), N_WIL, TRUE, prob = c(.6,.2,.1,.1))
) %>%
  mutate(
    nama_wilayah          = paste(ifelse(tipe == "Kota", "Kota", "Kab."), nama_wil),
    populasi_ribu         = round(ifelse(tipe == "Kota", rlnorm(n(), log(650), .45), rlnorm(n(), log(1100), .45))),
    persen_urban          = round(pmin(98, ifelse(tipe == "Kota", rnorm(n(), 88, 6), rnorm(n(), 45, 14))), 1),
    penetrasi_internet    = round(pmin(95, 40 + .45 * persen_urban + rnorm(n(), 0, 5)), 1),
    persen_ses_ab         = round(pmax(5, 8 + .22 * persen_urban + rnorm(n(), 0, 4)), 1),
    usia_median           = round(rnorm(n(), 31, 2.5) - .03 * (persen_urban - 60), 1),
    persen_pengguna_medsos= round(pmin(92, penetrasi_internet - rnorm(n(), 6, 3)), 1),
    persen_muslim         = round(pmin(99, ifelse(pulau %in% c("Jawa","Sumatera"), rnorm(n(), 92, 4), rnorm(n(), 72, 12))), 1)
  ) %>%
  select(kode_wilayah, nama_wilayah, tipe, pulau, everything())

# =============================================================================
# 2. MASTER SKU, OUTLET, DAN KALENDER
# =============================================================================
sku <- tribble(
  ~kode_sku, ~nama_sku,                         ~kategori,          ~harga_rp, ~kemasan_besar, ~mulai,
  "SJ-S25",  "Sejuk Serbuk Jeruk 25g (sachet)", "Serbuk",           2500,      FALSE,          "2024-01",
  "SJ-R10",  "Sejuk Serbuk Jeruk Renceng 10x25g","Serbuk",          23000,     TRUE,           "2024-01",
  "SJ-B500", "Sejuk Serbuk Jeruk Box 500g",     "Serbuk",           45000,     TRUE,           "2024-01",
  "SJ-M25",  "Sejuk Serbuk Mangga 25g (sachet)","Serbuk",           2500,      FALSE,          "2025-07",  # varian baru
  "SJ-RTD25","Sejuk Siap Minum 250ml",          "Siap Minum",       5000,      FALSE,          "2024-01",
  "SJ-RTD1L","Sejuk Siap Minum 1L",             "Siap Minum",       15000,     TRUE,           "2024-01",
  "SJ-SR460","Sejuk Sirup Jeruk 460ml",         "Sirup",            22000,     TRUE,           "2024-01"
)
# rata-rata unit/bulan per outlet "ukuran 1" menurut tipe outlet
basis_qty <- tribble(
  ~kode_sku,  ~Tradisional, ~Modern, ~Online,
  "SJ-S25",    110,          180,     25,
  "SJ-R10",     22,           60,     70,
  "SJ-B500",     0,           14,     30,
  "SJ-M25",     45,           70,     12,
  "SJ-RTD25",   55,          120,     10,
  "SJ-RTD1L",    0,           30,     25,
  "SJ-SR460",    5,           18,     15
) %>% pivot_longer(-kode_sku, names_to = "tipe_outlet", values_to = "qty_basis") %>%
  filter(qty_basis > 0)

bulan  <- seq(as.Date("2024-01-01"), as.Date("2027-10-01"), by = "month")
kal    <- tibble(bulan = bulan, t = seq_along(bulan),
                 ym = format(bulan, "%Y-%m"), m = as.integer(format(bulan, "%m")))

# porsi hari Ramadan per bulan (perkiraan tanggal)
ramadan <- list(c("2024-03-11","2024-04-09"), c("2025-03-01","2025-03-30"),
                c("2026-02-18","2026-03-19"), c("2027-02-08","2027-03-09"))
hari_ramadan <- unlist(map(ramadan, ~ seq(as.Date(.x[1]), as.Date(.x[2]), by = "day")))
kal$porsi_ramadan <- map_dbl(kal$bulan, function(b) {
  hari <- seq(b, seq(b, by = "month", length.out = 2)[2] - 1, by = "day")
  mean(hari %in% hari_ramadan)
})
# musim: kemarau (Jul-Okt) minuman buah lebih laku, Des libur akhir tahun
musim <- c(-.04,-.05,-.02,-.01,.00,.02,.05,.07,.06,.03,-.01,.03)
kal <- kal %>% mutate(efek_musim = musim[m] + .22 * porsi_ramadan,
                      efek_harga = ifelse(bulan >= as.Date("2026-01-01"), -.03, 0))  # naik harga 5% Jan 2026

# outlet per wilayah
outlet <- wilayah %>%
  mutate(n_trad = pmax(6, round(populasi_ribu / 85)),
         n_mod  = pmax(3, round(populasi_ribu / 85 * (.15 + persen_urban / 250)))) %>%
  select(kode_wilayah, nama_wilayah, n_trad, n_mod) %>%
  pmap_dfr(function(kode_wilayah, nama_wilayah, n_trad, n_mod) {
    nm <- sub("^(Kota|Kab\\.) ", "", nama_wilayah)
    nama_trad <- paste("Toko", sample(c("Berkah","Rejeki","Sumber Jaya","Makmur","Barokah","Sentosa",
                                         "Lancar","Abadi","Harapan","Mulia","Sinar","Maju"), n_trad, TRUE))
    nama_mod  <- paste(sample(c("SerbaMart","HematMart","Pasar Swalayan Ceria","KitaMart"), n_mod, TRUE), nm)
    tibble(kode_wilayah,
           tipe_outlet = c(rep("Tradisional", n_trad), rep("Modern", n_mod), "Online"),
           nama_outlet = c(make.unique(nama_trad, sep = " "), make.unique(nama_mod, sep = " "),
                           paste0("Sejuk Official Store (kirim ke ", nm, ")")),
           ukuran      = c(rlnorm(n_trad, 0, .45), rlnorm(n_mod, 0, .35), 1))
  }) %>%
  group_by(kode_wilayah) %>%
  mutate(kode_outlet = paste0(kode_wilayah, "-", sprintf("%03d", row_number()))) %>% ungroup() %>%
  # outlet bisa mulai aktif belakangan / tutup (dinamika normal)
  mutate(mulai_t = ifelse(tipe_outlet != "Online" & runif(n()) < .08, sample(4:30, n(), TRUE), 1),
         akhir_t = ifelse(tipe_outlet != "Online" & runif(n()) < .05, sample(12:44, n(), TRUE), length(bulan)))

# ---- dua "jebakan" kualitas data (harus tertangkap saat pengecekan) ----------
WIL_STOKOUT <- "KW07"   # ganti distributor: toko tradisional kosong Jul-Agu 2025
WIL_EKSPANSI <- "KW22"  # ekspansi: banyak outlet modern baru masuk sistem Jan 2026
outlet <- outlet %>%
  mutate(mulai_t = ifelse(kode_wilayah == WIL_EKSPANSI & tipe_outlet == "Modern" &
                            row_number() %% 2 == 0, 25, mulai_t))
outlet <- bind_rows(outlet,
  tibble(kode_wilayah = WIL_EKSPANSI, tipe_outlet = "Modern",
         nama_outlet = paste("HematMart Sekarwangi", 11:16), ukuran = rlnorm(6, 0, .35),
         kode_outlet = paste0(WIL_EKSPANSI, "-", 901:906), mulai_t = 25, akhir_t = length(bulan)))

# =============================================================================
# 3. PEMILIHAN & PENGACAKAN WILAYAH (dilakukan Des 2026, pakai data s.d. Des 2026)
#    -> parameter wilayah dibuat dulu supaya sell-out historis bisa dibangkitkan
# =============================================================================
wil_par <- wilayah %>%
  mutate(level_r   = .25 * z(persen_ses_ab) + .1 * z(persen_urban) + rnorm(n(), 0, .15),
         tumbuh_r  = .05 + .025 * z(persen_urban) + .02 * z(penetrasi_internet) + rnorm(n(), 0, .015),
         sens_ramadan = .6 + .4 * persen_muslim / 100)

# guncangan wilayah-bulan AR(1)
guncang <- wil_par %>% select(kode_wilayah) %>%
  mutate(g = map(kode_wilayah, ~ as.numeric(arima.sim(list(ar = .5), n = length(bulan), sd = .035))),
         t = list(seq_along(bulan))) %>% unnest(c(g, t))

# fungsi pembangkit sell-out (efek campaign diisi belakangan lewat `efek`)
bangkitkan_sellout <- function(efek = NULL) {
  d <- outlet %>%
    inner_join(basis_qty, by = "tipe_outlet", relationship = "many-to-many") %>%
    inner_join(sku %>% select(kode_sku, nama_sku, kategori, harga_rp, kemasan_besar, mulai), by = "kode_sku") %>%
    crossing(kal %>% select(t, ym, efek_musim, efek_harga, porsi_ramadan)) %>%
    filter(t >= mulai_t, t <= akhir_t, ym >= mulai) %>%
    left_join(wil_par %>% select(kode_wilayah, level_r, tumbuh_r, sens_ramadan, populasi_ribu), by = "kode_wilayah") %>%
    left_join(guncang, by = c("kode_wilayah", "t")) %>%
    mutate(skala_pop = ifelse(tipe_outlet == "Online", (populasi_ribu / 900)^.8, 1),
           log_mu = log(qty_basis * ukuran * skala_pop) + level_r + tumbuh_r * (t - 1) / 12 +
             efek_musim + (sens_ramadan - 1) * .22 * porsi_ramadan + efek_harga + g +
             ifelse(tipe_outlet == "Online", .012 * (t - 1), 0))      # e-commerce tumbuh ~15%/th
  if (!is.null(efek)) d <- d %>% left_join(efek, by = c("kode_wilayah","t","tipe_outlet","kemasan_besar")) %>%
      mutate(log_mu = log_mu + coalesce(dlog, 0))
  d %>% mutate(qty = rnbinom(n(), size = 15, mu = exp(log_mu)),
               qty = ifelse(kode_wilayah == WIL_STOKOUT & tipe_outlet == "Tradisional" &
                              ym %in% c("2025-07","2025-08"), 0L, qty),
               harga = round(harga_rp * ifelse(ym >= "2026-01", 1.05, 1)),
               nilai_rp = qty * harga)
}

so_hist <- bangkitkan_sellout() %>% filter(ym <= "2026-12")

# ---- 3a. cek kualitas data per wilayah -------------------------------------
agr <- so_hist %>% group_by(kode_wilayah, ym) %>%
  summarise(nilai = sum(nilai_rp), n_outlet = n_distinct(kode_outlet[qty > 0]), .groups = "drop")
# lonjakan dihitung relatif terhadap rata-rata semua wilayah di bulan yang sama,
# supaya musim/Ramadan (dialami semua wilayah) tidak ikut dianggap anomali
cek <- agr %>% group_by(ym) %>% mutate(dev = log(nilai) - mean(log(nilai))) %>%
  group_by(kode_wilayah) %>% arrange(ym, .by_group = TRUE) %>%
  summarise(lonjakan_max = round(max(abs(diff(dev))), 3),
            perubahan_outlet = max(n_outlet) / min(n_outlet), .groups = "drop") %>%
  mutate(perubahan_outlet = round(perubahan_outlet, 2),
         lolos_cek_data = lonjakan_max < .40 & perubahan_outlet < 1.35)

# ---- 3b. fitur pemadanan: demografi + tren sell-out 2024-2026 ---------------
tren <- agr %>% mutate(tt = match(ym, sort(unique(ym)))) %>% group_by(kode_wilayah) %>%
  summarise(tumbuh_tahunan_sellout = 12 * coef(lm(log(nilai) ~ tt))[2],
            nilai_2026_juta = sum(nilai[substr(ym, 1, 4) == "2026"]) / 1e6, .groups = "drop")
wilayah <- wilayah %>% left_join(tren, by = "kode_wilayah") %>% left_join(cek, by = "kode_wilayah") %>%
  mutate(sellout_per_kapita_2026 = round(nilai_2026_juta * 1e6 / (populasi_ribu * 1e3)),
         tumbuh_tahunan_sellout = round(tumbuh_tahunan_sellout, 4),
         nilai_2026_juta = round(nilai_2026_juta, 1))

fitur <- wilayah %>% filter(lolos_cek_data) %>%
  transmute(kode_wilayah, z(persen_urban), z(penetrasi_internet), z(persen_ses_ab), z(usia_median),
            z(persen_pengguna_medsos), z(log(populasi_ribu)), z(sellout_per_kapita_2026),
            2 * z(tumbuh_tahunan_sellout))            # bobot ganda untuk tren (parallel trends!)
D <- as.matrix(dist(fitur[, -1])); dimnames(D) <- list(fitur$kode_wilayah, fitur$kode_wilayah)

# greedy: ambil kuartet paling rapat, buang, ulangi sampai 5 blok
blok <- list(); sisa <- fitur$kode_wilayah
for (b in 1:5) {
  kandidat <- map(sisa, function(k) { tetangga <- names(sort(D[k, setdiff(sisa, k)]))[1:3]
                                      c(k, tetangga) })
  jarak <- map_dbl(kandidat, ~ sum(D[.x, .x]) / 2)
  blok[[b]] <- kandidat[[which.min(jarak)]]
  sisa <- setdiff(sisa, blok[[b]])
}
penugasan <- imap_dfr(blok, ~ tibble(kode_wilayah = .x, blok = paste0("Blok ", .y),
                                     kelompok = sample(c("Campaign A","Campaign B","Campaign C","Kontrol"))))
wilayah <- wilayah %>% left_join(penugasan, by = "kode_wilayah") %>%
  mutate(terpilih_studi = !is.na(blok))

# =============================================================================
# 4. RENCANA CAMPAIGN & EFEK "SEBENARNYA" (kunci jawaban)
# =============================================================================
rencana <- tribble(
  ~kelompok,    ~nama_campaign,            ~mekanisme,                                                     ~kanal_digital,             ~anggaran_juta_per_wilayah,
  "Campaign A", "Sejuk Segarnya Nyata",    "Video pendek kreator lokal, ajakan mencoba (trial)",           "TikTok, Instagram Reels",  10,
  "Campaign B", "Sejuk Hemat Belanja",     "Voucher & gratis ongkir e-commerce untuk kemasan besar",       "Marketplace, Meta Ads",    7.5,
  "Campaign C", "Cerita Buah Sejuk",       "Konten edukasi kandungan buah (brand awareness)",              "YouTube, Instagram Feed",  5,
  "Kontrol",    "(tanpa campaign baru)",   "Hanya aktivitas rutin yang juga berjalan di semua wilayah",    "-",                        0
) %>% mutate(mulai = "2027-06", selesai = "2027-08", pengamatan_pasca = "2027-09 s.d. 2027-10")

# efek pada log(qty) per bulan relatif: 1-3 = selama campaign, 4-5 = pasca
t_awal <- kal$t[kal$ym == "2027-06"]
efek_tbl <- bind_rows(
  # A: menaikkan penjualan semua SKU, terutama sachet (trial); bertahan sebagian
  crossing(kelompok = "Campaign A", rel = 1:5, tipe_outlet = c("Tradisional","Modern","Online"), kemasan_besar = c(TRUE, FALSE)) %>%
    mutate(dlog = c(.06, .09, .10, .05, .03)[rel] * ifelse(kemasan_besar, .8, 1.15)),
  # B: lonjakan di online & kemasan besar; pasca-campaign online turun (pull-forward)
  crossing(kelompok = "Campaign B", rel = 1:5, tipe_outlet = c("Tradisional","Modern","Online"), kemasan_besar = c(TRUE, FALSE)) %>%
    mutate(dlog = case_when(tipe_outlet == "Online" & kemasan_besar  ~ c(.40, .45, .45, -.08, -.04)[rel],
                            tipe_outlet == "Online"                  ~ c(.10, .12, .12, -.02, 0)[rel],
                            kemasan_besar                            ~ c(.06, .08, .08, 0, 0)[rel],
                            TRUE                                     ~ c(.01, .01, .01, 0, 0)[rel])),
  # C: efek kecil dan lambat (awareness dulu), tapi bertahan
  crossing(kelompok = "Campaign C", rel = 1:5, tipe_outlet = c("Tradisional","Modern","Online"), kemasan_besar = c(TRUE, FALSE)) %>%
    mutate(dlog = c(.01, .02, .03, .03, .03)[rel])
)
efek <- penugasan %>% inner_join(efek_tbl, by = "kelompok", relationship = "many-to-many") %>%
  mutate(t = t_awal + rel - 1) %>% select(kode_wilayah, t, tipe_outlet, kemasan_besar, dlog)

# =============================================================================
# 5. SELL-OUT LENGKAP Jan 2024 - Okt 2027
#    historis (s.d. Des 2026) dipertahankan persis; 2027 dibangkitkan + efek campaign
# =============================================================================
so_2027 <- bangkitkan_sellout(efek) %>% filter(ym >= "2027-01")
kolom <- c("ym","kode_wilayah","kode_outlet","nama_outlet","tipe_outlet","kategori","kode_sku","nama_sku","harga","qty","nilai_rp")
sellout <- bind_rows(so_hist, so_2027) %>% select(all_of(kolom)) %>%
  rename(bulan = ym, harga_rp = harga, qty_unit = qty) %>% arrange(bulan, kode_wilayah, kode_outlet, kode_sku)

# =============================================================================
# 6. SURVEI KONSUMEN (20 wilayah studi, 2 gelombang, 120 responden/wilayah/gelombang)
#    Populasi: pengguna kategori minuman buah 18-45 th, aktif medsos -> bukan hanya
#    yang melihat iklan. Paparan iklan DITANYAKAN, tidak dipakai menyaring.
# =============================================================================
N_RESP <- 120
studi  <- wilayah %>% filter(terpilih_studi) %>% left_join(wil_par %>% select(kode_wilayah, level_r), by = "kode_wilayah")
gel    <- tibble(gelombang = c("W1 (baseline)", "W2 (endline)"), post = c(0, 1),
                 tgl_awal = as.Date(c("2027-05-10", "2027-08-23")))

survei <- studi %>% crossing(gel) %>% uncount(N_RESP) %>%
  mutate(
    # kuota identik di semua wilayah & gelombang
    jenis_kelamin = rep(rep(c("Perempuan","Laki-laki"), c(66, 54)), length.out = n()),
    kelompok_usia = rep(rep(c("18-24","25-34","35-45"), c(36, 48, 36)), length.out = n()),
    usia          = case_when(kelompok_usia == "18-24" ~ sample(18:24, n(), TRUE),
                              kelompok_usia == "25-34" ~ sample(25:34, n(), TRUE),
                              TRUE                     ~ sample(35:45, n(), TRUE)),
    ses           = sample(c("A","B","C1","C2"), n(), TRUE, prob = c(.12,.28,.35,.25)),
    jam_medsos_per_hari = round(pmax(.5, rlnorm(n(), log(3.2) - .02 * (usia - 30), .45)), 1),
    tanggal_wawancara = tgl_awal + sample(0:9, n(), TRUE),
    metode = "Tatap muka (CLT)",
    trA = as.numeric(kelompok == "Campaign A") * post,
    trB = as.numeric(kelompok == "Campaign B") * post,
    trC = as.numeric(kelompok == "Campaign C") * post,
    # sifat laten: kedekatan dengan merek Sejuk (sebelum campaign)
    afinitas = level_r * 1.5 + .25 * (ses %in% c("A","B")) + rnorm(n(), 0, 1),
    # ---- paparan iklan: algoritma lebih sering menyasar pengguna medsos berat
    #      & orang yang sudah dekat dengan merek  -> sumber bias seleksi!
    p_papar = plogis(-1.4 + .45 * (jam_medsos_per_hari - 3) + 1.1 * afinitas),
    terpapar_A = rbinom(n(), 1, trA * p_papar * .95),
    terpapar_B = rbinom(n(), 1, trB * p_papar * .75),
    terpapar_C = rbinom(n(), 1, trC * p_papar * .70),
    bocor      = rbinom(n(), 1, .05 * post),            # kebocoran geo-targeting / ingatan keliru
    # ---- recall (aided, dengan potongan materi iklan) + iklan palsu
    ingat_iklan_A     = pmax(terpapar_A * rbinom(n(), 1, .85), bocor * rbinom(n(), 1, .5), rbinom(n(), 1, .04)),
    ingat_iklan_B     = pmax(terpapar_B * rbinom(n(), 1, .80), bocor * rbinom(n(), 1, .5), rbinom(n(), 1, .04)),
    ingat_iklan_C     = pmax(terpapar_C * rbinom(n(), 1, .75), bocor * rbinom(n(), 1, .5), rbinom(n(), 1, .04)),
    ingat_iklan_palsu = rbinom(n(), 1, .06),
    # ---- tren umum W1 -> W2 (musim kemarau) yang dialami SEMUA wilayah
    musim = .15 * post,
    # ---- awareness
    kenal_sejuk_dibantu = rbinom(n(), 1, plogis(.5 + .8 * afinitas + musim/2 + 1.0 * terpapar_A + 2.4 * terpapar_C + .4 * terpapar_B)),
    skor_tom = .6 * afinitas - .9 + .9 * terpapar_A + 1.4 * terpapar_C + .3 * terpapar_B + rnorm(n(), 0, .8),
    top_of_mind = case_when(skor_tom > .25 ~ "Sejuk",
                            runif(n()) < .55 ~ "Oranyo", runif(n()) < .7 ~ "Jusbro", TRUE ~ "Lainnya"),
    # ---- pembelian
    beli_sejuk_3bln = ifelse(kenal_sejuk_dibantu == 1,
                             rbinom(n(), 1, plogis(-.3 + .9 * afinitas + musim + 1.0 * terpapar_A + .45 * terpapar_B + .05 * terpapar_C)), 0),
    pembeli_baru_sejuk = ifelse(beli_sejuk_3bln == 1,
                                rbinom(n(), 1, plogis(-2.4 - .3 * afinitas + 1.4 * terpapar_A + .4 * terpapar_B + .3 * terpapar_C)), NA),
    frek_beli_kategori_sebulan = rpois(n(), exp(1.25 + .1 * (ses %in% c("A","B")) + musim)),
    frek_beli_sejuk_sebulan = ifelse(beli_sejuk_3bln == 1,
                                     pmin(frek_beli_kategori_sebulan, rpois(n(), exp(.5 + .2 * afinitas + .15 * terpapar_A + .35 * terpapar_B))), 0),
    merek_paling_sering = case_when(
      beli_sejuk_3bln == 1 & frek_beli_sejuk_sebulan >= .5 * frek_beli_kategori_sebulan ~ "Sejuk",
      runif(n()) < .55 ~ "Oranyo", runif(n()) < .75 ~ "Jusbro", TRUE ~ "Lainnya"),
    # kanal & kemasan (hanya pembeli Sejuk)
    u_online = -1.6 + .3 * (jam_medsos_per_hari - 3) + .4 * (ses %in% c("A","B")) + .12 * post + 1.6 * terpapar_B,
    u_mod    = -.2 + .5 * (ses %in% c("A","B")),
    kanal_beli_sejuk = ifelse(beli_sejuk_3bln == 1,
                              map2_chr(u_online, u_mod, ~ sample(c("Warung/toko kelontong","Minimarket/supermarket","E-commerce/aplikasi"),
                                                                  1, prob = exp(c(0, .y, .x)))), NA),
    kemasan_sejuk = ifelse(beli_sejuk_3bln == 1,
                           sample(c("Sachet","Renceng/box","Botol siap minum","Sirup"), n(), TRUE), NA),
    kemasan_sejuk = ifelse(beli_sejuk_3bln == 1 & runif(n()) < plogis(-2.2 + 1.5 * terpapar_B + .8 * (kanal_beli_sejuk %in% "E-commerce/aplikasi")),
                           "Renceng/box", kemasan_sejuk)
  )

survei_out <- survei %>%
  group_by(gelombang) %>% mutate(id_responden = sprintf("%s-%04d", substr(gelombang, 1, 2), row_number())) %>% ungroup() %>%
  select(id_responden, gelombang, tanggal_wawancara, kode_wilayah, nama_wilayah, metode,
         jenis_kelamin, usia, kelompok_usia, ses, jam_medsos_per_hari,
         kenal_sejuk_dibantu, top_of_mind, beli_sejuk_3bln, pembeli_baru_sejuk,
         frek_beli_kategori_sebulan, frek_beli_sejuk_sebulan, merek_paling_sering,
         kanal_beli_sejuk, kemasan_sejuk,
         ingat_iklan_A, ingat_iklan_B, ingat_iklan_C, ingat_iklan_palsu)

# =============================================================================
# 7. KUNCI JAWABAN (efek sebenarnya yang ditanam) -> untuk menguji analisis nanti
# =============================================================================
# efek ITT survei dihitung ulang secara counterfactual: data W2 sama, paparan = 0
cf <- survei %>% filter(post == 1, kelompok != "Kontrol")
set.seed(99)
p_kenal <- function(d, A, B, C) plogis(.5 + .8*d$afinitas + d$musim/2 + 1.0*A + 2.4*C + .4*B)
p_beli  <- function(d, A, B, C) p_kenal(d, A, B, C) * plogis(-.3 + .9*d$afinitas + d$musim + 1.0*A + .45*B + .05*C)
p_onl   <- function(d, B) { e <- exp(cbind(0, -.2 + .5*(d$ses %in% c("A","B")),
                              -1.6 + .3*(d$jam_medsos_per_hari - 3) + .4*(d$ses %in% c("A","B")) + .12*d$post + 1.6*B)); e[,3] / rowSums(e) }
itt <- cf %>% group_by(kelompok) %>% group_modify(function(d, k) tibble(
  persen_terpapar      = 100 * mean(d$terpapar_A + d$terpapar_B + d$terpapar_C),
  itt_kenal_pp         = 100 * mean(p_kenal(d, d$terpapar_A, d$terpapar_B, d$terpapar_C) - p_kenal(d, 0, 0, 0)),
  itt_beli_3bln_pp     = 100 * mean(p_beli(d, d$terpapar_A, d$terpapar_B, d$terpapar_C) - p_beli(d, 0, 0, 0)),
  itt_online_pp_pembeli= 100 * mean(p_onl(d, d$terpapar_B) - p_onl(d, 0)),
  tot_beli_3bln_pp     = { e <- (d$terpapar_A + d$terpapar_B + d$terpapar_C) == 1
                           100 * mean(p_beli(d[e, ], d$terpapar_A[e], d$terpapar_B[e], d$terpapar_C[e]) - p_beli(d[e, ], 0, 0, 0)) })) %>% ungroup()

kunci <- efek_tbl %>% mutate(fase = ifelse(rel <= 3, "selama", "pasca")) %>%
  group_by(kelompok, fase, tipe_outlet, kemasan_besar) %>% summarise(rata2_dlog = mean(dlog), .groups = "drop") %>%
  pivot_wider(names_from = fase, values_from = rata2_dlog, names_prefix = "efek_log_") %>%
  mutate(across(starts_with("efek_log_"), ~ round(100 * (exp(.x) - 1), 1), .names = "{sub('efek_log_', 'persen_', .col)}")) %>%
  select(-starts_with("efek_log_"))
# efek total pada NILAI sell-out per wilayah (gabungan semua outlet & SKU):
# nilai harapan dengan campaign vs tanpa campaign, di wilayah treatment
kunci_total <- so_2027 %>% filter(!is.na(dlog)) %>%
  mutate(fase = ifelse(ym <= "2027-08", "selama (Jun-Agu 2027)", "pasca (Sep-Okt 2027)")) %>%
  left_join(penugasan %>% select(kode_wilayah, kelompok), by = "kode_wilayah") %>%
  group_by(kelompok, fase) %>%
  summarise(efek_persen_nilai_sellout = round(100 * (sum(exp(log_mu) * harga) / sum(exp(log_mu - dlog) * harga) - 1), 1),
            .groups = "drop") %>% arrange(kelompok, desc(fase))
kunci <- kunci %>% mutate(kemasan = ifelse(kemasan_besar, "Kemasan besar", "Kemasan kecil")) %>%
  select(kelompok, tipe_outlet, kemasan, persen_selama, persen_pasca)
tulis(kunci_total, "kunci_jawaban_sellout_total.csv")
tulis(kunci, "kunci_jawaban_sellout_rinci.csv")
tulis(itt %>% mutate(across(where(is.numeric), ~ round(.x, 1))), "kunci_jawaban_survei.csv")

# =============================================================================
# 8. SIMPAN
# =============================================================================
tulis(wilayah, "wilayah.csv")
tulis(rencana, "rencana_campaign.csv")
tulis(sellout, "sellout_bulanan.csv.gz")
tulis(survei_out, "survei_konsumen.csv")

# ---- ringkasan cepat --------------------------------------------------------
cat("\nWilayah gagal cek kualitas data:\n"); print(wilayah %>% filter(!lolos_cek_data) %>% select(kode_wilayah, nama_wilayah, lonjakan_max, perubahan_outlet))
cat("\nPenugasan wilayah studi:\n"); print(wilayah %>% filter(terpilih_studi) %>% arrange(blok, kelompok) %>%
  select(blok, kelompok, kode_wilayah, nama_wilayah, persen_urban, penetrasi_internet, tumbuh_tahunan_sellout))
cat("\nKunci jawaban survei (ITT, poin persen):\n"); print(itt)
