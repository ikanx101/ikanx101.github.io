# =============================================================================
# 01_bangkitkan_data.R
# Data REKAAN: survei persepsi makanan olahan, 200 responden, 1 responden = 1 produk.
# Semua atribut adalah PERSEPSI responden (termasuk ada/tidaknya bahan tambahan).
#
# Skenario yang sengaja ditanam:
#   - Produk alami, asinnya pas, manisnya pas cenderung dinilai "enak sekali".
#     Ketiganya menaikkan rasa aman, tetapi "enak sekali" sendiri MENURUNKANNYA.
#   - Pengawet sering hadir bersama pewarna & penguat rasa, dan jarang di produk
#     alami, tetapi pengawet sendiri TIDAK berpengaruh terhadap rasa aman.
#   - Harga dan porsi tidak berpengaruh.
# SEED dipilih karena polanya terlihat jelas; frekuensi kemunculan pola di
# 1.000 sampel lain dihitung di 02_analisis_odds.R.
#
# Menjalankan:  Rscript 01_bangkitkan_data.R
# =============================================================================
SEED <- 62

# kunci jawaban: koefisien sebenarnya (skala log-odds)
KUNCI <- c(alami = 2.1, garam_pas = 1.2, gula_pas = 1.2, berlemak = -0.4,
           enak_sekali = -1.2, mahal = 0, porsi_besar = 0,
           pewarna = -1.0, pengawet = 0, penguat_rasa = -1.2)
INTERSEP <- -0.7

bangkitkan <- function(seed, n = 200) {
  set.seed(seed)
  r <- function(p) rbinom(n, 1, p)
  alami        <- r(rep(.5, n))
  pewarna      <- r(.60 - .25 * alami)
  penguat_rasa <- r(.60 - .25 * alami)
  pengawet     <- r(plogis(-0.7 - 0.9 * alami + 1.2 * pewarna + 1.2 * penguat_rasa))
  garam_pas    <- r(.42 + .22 * alami)
  gula_pas     <- r(.42 + .22 * alami)
  berlemak     <- r(.6 - .2 * alami)
  enak_sekali  <- r(plogis(-2.5 + 2.3 * alami + 1.1 * garam_pas + 1.1 * gula_pas + 0.4 * penguat_rasa))
  mahal        <- r(.35 + .2 * alami)
  porsi_besar  <- r(rep(.5, n))
  d <- data.frame(alami, garam_pas, gula_pas, berlemak, enak_sekali, mahal, porsi_besar,
                  pewarna, pengawet, penguat_rasa)
  d$aman <- r(plogis(INTERSEP + drop(as.matrix(d[names(KUNCI)]) %*% KUNCI)))
  d
}

if (sys.nframe() == 0) {
  arg <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
  dir_data <- file.path(dirname(dirname(normalizePath(arg))), "data")
  d <- bangkitkan(SEED)
  write.csv(cbind(id = seq_len(nrow(d)), d), file.path(dir_data, "survei_persepsi_makanan.csv"), row.names = FALSE)
  write.csv(data.frame(parameter = names(KUNCI), log_odds = KUNCI, OR = round(exp(KUNCI), 2)),
            file.path(dir_data, "kunci_jawaban.csv"), row.names = FALSE)
}
