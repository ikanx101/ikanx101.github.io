# =============================================================================
# simulasi_maxdiff.R
# Simulasi untuk tulisan "MaxDiff: Ketika Semua Atribut Dibilang 'Penting'".
# Semua data adalah SIMULASI (minuman siap minum fiktif, responden fiktif).
#
# Isi:
#   0. Setup & "kebenaran" (true utility) dua segmen konsumen
#   1. Desain MaxDiff: mencari Balanced Incomplete Block Design (10 atribut, 4 per set, 15 set)
#   2. Membangkitkan jawaban Likert (dengan gaya menjawab + efek plafon)
#   3. Membangkitkan jawaban MaxDiff (best lalu worst, model logit)
#   4. Analisis Likert: mean & top-2-box
#   5. Analisis MaxDiff level 1: counting (skor best-worst)
#   6. Analisis MaxDiff level 2: conditional logit -> utility -> share of preference (+ bootstrap)
#   7. Daya beda: berapa pasang atribut yang bisa dibedakan secara statistik
#   8. Dua wilayah dengan preferensi identik tapi gaya menjawab berbeda
#   9. Segmentasi: Likert vs MaxDiff menemukan segmen yang sebenarnya?
#  10. Replikasi: seberapa sering setiap metode menemukan urutan yang benar (berbagai n)
#
# Paket: dplyr, tidyr, ggplot2, patchwork, scales, survival (semua dari CRAN)
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2); library(patchwork)
  library(scales); library(survival)
})

OUT <- "/Users/ikanx101/Documents/ikanx101.github.io/_posts/market_analisis/post29_maxdiff"
HASIL <- file.path(OUT, "scripts", "hasil_simulasi.txt")
sink(HASIL, split = TRUE)

BIRU <- "#2a78d6"; MERAH <- "#d64545"; ABU <- "#a3a3a3"; GELAP <- "#333333"; HIJAU <- "#2e9e6a"
ORANYE <- "#e08a1e"
koma <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
persen <- function(x, d = 0) paste0(koma(100 * x, d), "%")
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#555555", hjust = 0),
        axis.text = element_text(colour = "#555555"),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, nama, w = 10, h = 5.6) {
  ggsave(file.path(OUT, nama), g, width = w, height = h, dpi = 160, bg = "white")
  message("tersimpan: ", nama)
}
judul <- function(x) cat("\n\n==================== ", x, " ====================\n")

# =============================================================================
# 0. SETUP & KEBENARAN
# =============================================================================
set.seed(2912)
ATRIBUT <- c("Rasa enak", "Rendah gula", "Harga terjangkau", "Halal",
             "Kemasan menarik", "Mudah dicari di warung", "Tinggi protein",
             "Merek terpercaya", "Tanpa pengawet", "Ukuran praktis")
K <- length(ATRIBUT)

# Dua segmen konsumen dengan prioritas berbeda (utility relatif, skala logit)
U_SEG <- rbind(
  "Praktis-Hemat"    = c(1.6, 0.0, 1.2, 0.6, -0.9, 0.7, -0.4, 0.5, -0.2,  0.0),
  "Sadar Kesehatan"  = c(1.0, 1.6, 0.2, 0.6, -1.0, 0.0,  1.0, 0.5,  0.9, -0.6)
)
colnames(U_SEG) <- ATRIBUT
PROP_SEG <- c(0.6, 0.4)
SD_INDIVIDU <- 0.4      # variasi selera antar-individu di dalam segmen

U_POP <- colSums(U_SEG * PROP_SEG)   # rata-rata utility populasi = "kebenaran" agregat
judul("0. KEBENARAN (utility rata-rata populasi)")
print(round(sort(U_POP, decreasing = TRUE), 2))

bangkit_responden <- function(n, gaya_mean = 0) {
  seg <- sample(1:2, n, replace = TRUE, prob = PROP_SEG)
  U <- U_SEG[seg, , drop = FALSE] + matrix(rnorm(n * K, 0, SD_INDIVIDU), n, K)
  colnames(U) <- ATRIBUT
  # gaya menjawab Likert: ada yang "royal" nilai, ada yang "pelit"
  gaya <- rnorm(n, gaya_mean, 0.6)
  list(seg = seg, U = U, gaya = gaya)
}

# =============================================================================
# 1. DESAIN MAXDIFF (BIBD: v = 10, k = 4, b = 15, r = 6, lambda = 2)
# =============================================================================
cari_bibd <- function(v = 10, k = 4, b = 15, iter = 200000) {
  r <- b * k / v
  lambda_target <- r * (k - 1) / (v - 1)
  hitung_pasangan <- function(D) {
    M <- matrix(0, v, v)
    for (i in seq_len(nrow(D))) {
      cb <- combn(D[i, ], 2)
      M[cbind(cb[1, ], cb[2, ])] <- M[cbind(cb[1, ], cb[2, ])] + 1
      M[cbind(cb[2, ], cb[1, ])] <- M[cbind(cb[2, ], cb[1, ])] + 1
    }
    M
  }
  skor <- function(D) { M <- hitung_pasangan(D); sum((M[upper.tri(M)] - lambda_target)^2) }
  # awal: setiap atribut muncul tepat r kali, tanpa atribut ganda di satu set
  repeat {
    D <- matrix(sample(rep(1:v, r)), b, k, byrow = TRUE)
    if (all(apply(D, 1, function(x) length(unique(x)) == k))) break
  }
  s <- skor(D)
  for (it in seq_len(iter)) {
    if (s == 0) break
    i <- sample(b, 2); a <- sample(k, 1); c2 <- sample(k, 1)
    D2 <- D
    tmp <- D2[i[1], a]; D2[i[1], a] <- D2[i[2], c2]; D2[i[2], c2] <- tmp
    if (any(duplicated(D2[i[1], ])) || any(duplicated(D2[i[2], ]))) next
    s2 <- skor(D2)
    if (s2 <= s || runif(1) < 0.01) { D <- D2; s <- s2 }
  }
  list(desain = t(apply(D, 1, sort)), skor = s, pasangan = hitung_pasangan(D))
}
bibd <- cari_bibd()
DESAIN <- bibd$desain
judul("1. DESAIN MAXDIFF")
cat("Skor ketidakseimbangan (0 = BIBD sempurna):", bibd$skor, "\n")
cat("Frekuensi kemunculan tiap atribut:", tabulate(DESAIN, K), "\n")
cat("Frekuensi pasangan (min, max):", range(bibd$pasangan[upper.tri(bibd$pasangan)]), "\n")
desain_tbl <- apply(DESAIN, 1, function(x) paste(ATRIBUT[x], collapse = " | "))
for (i in seq_along(desain_tbl)) cat(sprintf("Set %2d: %s\n", i, desain_tbl[i]))
S <- nrow(DESAIN)

pas <- bibd$pasangan; diag(pas) <- NA
pas_df <- expand.grid(a = 1:K, b = 1:K) |>
  mutate(n = as.vector(pas),
         a = factor(ATRIBUT[a], levels = ATRIBUT), b = factor(ATRIBUT[b], levels = rev(ATRIBUT)))
g_desain <- ggplot(pas_df, aes(a, b, fill = n)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = ifelse(is.na(n), "", n)), colour = "white", size = 4.2, fontface = "bold") +
  scale_fill_gradient(low = BIRU, high = BIRU, na.value = "#f0f0f0", guide = "none") +
  labs(title = "Desain yang seimbang: setiap pasangan atribut bertemu tepat 2 kali",
       subtitle = "10 atribut, 4 atribut per set, 15 set. Setiap atribut muncul 6 kali",
       x = NULL, y = NULL) +
  tema + theme(axis.text.x = element_text(angle = 35, hjust = 1), panel.grid = element_blank())
simpan(g_desain, "desain-pasangan.png", w = 9, h = 7.5)

# =============================================================================
# 2 & 3. MEMBANGKITKAN JAWABAN
# =============================================================================
# Likert 1-5: skor laten = 4,15 + 0,35 x utility + gaya + noise, lalu dipotong ke 1..5.
# Konstanta 4,15 menggambarkan kecenderungan "semua penting"; koefisien 0,35 yang kecil
# menggambarkan bahwa skala 1-5 tidak memaksa responden membedakan.
jawab_likert <- function(resp) {
  n <- nrow(resp$U)
  laten <- 4.15 + 0.35 * resp$U + resp$gaya + matrix(rnorm(n * K, 0, 0.6), n, K)
  L <- pmin(pmax(round(laten), 1), 5)
  colnames(L) <- ATRIBUT
  L
}
# MaxDiff: best ~ softmax(u) dari 4 item; worst ~ softmax(-u) dari 3 item sisanya
jawab_maxdiff <- function(resp, desain = DESAIN) {
  n <- nrow(resp$U); S <- nrow(desain)
  best <- worst <- matrix(NA_integer_, n, S)
  for (r in seq_len(n)) for (s in seq_len(S)) {
    it <- desain[s, ]; u <- resp$U[r, it]
    b <- it[sample.int(length(it), 1, prob = exp(u))]
    sisa <- setdiff(it, b); us <- resp$U[r, sisa]
    w <- sisa[sample.int(length(sisa), 1, prob = exp(-us))]
    best[r, s] <- b; worst[r, s] <- w
  }
  list(best = best, worst = worst)
}

N <- 300
resp <- bangkit_responden(N)
LIK <- jawab_likert(resp)
MD <- jawab_maxdiff(resp)

# contoh satu responden
judul("2-3. CONTOH JAWABAN RESPONDEN 1")
cat("Segmen:", rownames(U_SEG)[resp$seg[1]], "| gaya:", round(resp$gaya[1], 2), "\n")
print(LIK[1, ])
for (s in 1:3) cat(sprintf("Set %d: [%s] -> BEST: %s | WORST: %s\n", s,
  paste(ATRIBUT[DESAIN[s, ]], collapse = ", "), ATRIBUT[MD$best[1, s]], ATRIBUT[MD$worst[1, s]]))

# =============================================================================
# 4. ANALISIS LIKERT
# =============================================================================
lik_ring <- tibble(atribut = ATRIBUT,
                   mean = colMeans(LIK),
                   t2b = colMeans(LIK >= 4),
                   top1 = colMeans(LIK == 5),
                   u_benar = U_POP) |>
  arrange(desc(t2b))
judul("4. LIKERT")
print(lik_ring |> mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf)
cat("Rata-rata skor seluruh atribut:", round(mean(LIK), 2), "\n")
cat("Proporsi responden yang memberi skor 4/5 untuk SEMUA atribut:",
    round(mean(apply(LIK >= 4, 1, all)), 3), "\n")
cat("Proporsi responden yang memberi skor 4/5 untuk >= 8 atribut:",
    round(mean(rowSums(LIK >= 4) >= 8), 3), "\n")
# distribusi skor
dist_lik <- as.data.frame(table(skor = as.vector(LIK))) |> mutate(p = Freq / sum(Freq))
print(dist_lik)

g_lik <- lik_ring |>
  mutate(atribut = reorder(atribut, t2b)) |>
  ggplot(aes(t2b, atribut)) +
  geom_col(fill = ABU, width = 0.7) +
  geom_text(aes(label = persen(t2b)), hjust = 1.15, colour = "white", fontface = "bold", size = 4) +
  geom_text(aes(x = 1.02, label = paste0("rata-rata ", koma(mean, 2))), hjust = 0,
            colour = GELAP, size = 3.6) +
  scale_x_continuous(labels = percent, limits = c(0, 1.28), breaks = seq(0, 1, 0.2)) +
  labs(title = "Skala Likert: semuanya \"penting\"",
       subtitle = "% responden yang menjawab 4 (penting) atau 5 (sangat penting), n = 300",
       x = "top-2-box", y = NULL,
       caption = "Data simulasi.") + tema
simpan(g_lik, "likert-semua-penting.png")

# =============================================================================
# 5. MAXDIFF LEVEL 1: COUNTING
# =============================================================================
hitung_bw <- function(MD, desain = DESAIN) {
  muncul <- tabulate(desain, K) * nrow(MD$best)
  nb <- tabulate(MD$best, K); nw <- tabulate(MD$worst, K)
  tibble(atribut = ATRIBUT, best = nb, worst = nw, muncul = muncul,
         skor_bw = (nb - nw) / muncul)
}
bw_ind <- function(MD, desain = DESAIN) {   # skor BW per individu
  n <- nrow(MD$best); f <- tabulate(desain, K)
  t(sapply(seq_len(n), function(r) (tabulate(MD$best[r, ], K) - tabulate(MD$worst[r, ], K)) / f))
}
bw <- hitung_bw(MD) |> arrange(desc(skor_bw))
judul("5. MAXDIFF COUNTING")
print(bw |> mutate(skor_bw = round(skor_bw, 3)), n = Inf)

g_bw <- bw |>
  mutate(atribut = reorder(atribut, skor_bw), arah = skor_bw > 0) |>
  ggplot(aes(skor_bw, atribut, fill = arah)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = koma(skor_bw, 2), hjust = ifelse(arah, -0.15, 1.15)), size = 4, colour = GELAP) +
  geom_vline(xintercept = 0, colour = GELAP) +
  scale_fill_manual(values = c(`TRUE` = BIRU, `FALSE` = MERAH), guide = "none") +
  scale_x_continuous(limits = c(-0.75, 0.75), breaks = seq(-0.6, 0.6, 0.3), labels = function(x) koma(x, 1)) +
  labs(title = "MaxDiff (counting): sekarang terlihat siapa juara, siapa juru kunci",
       subtitle = "Skor BW = (jumlah dipilih paling penting - jumlah dipilih paling tidak penting) / jumlah tampil",
       x = "skor best-worst (-1 sampai +1)", y = NULL, caption = "n = 300, data simulasi.") + tema
simpan(g_bw, "maxdiff-counting.png")

# =============================================================================
# 6. MAXDIFF LEVEL 2: CONDITIONAL LOGIT
# =============================================================================
susun_long <- function(MD, desain = DESAIN) {
  n <- nrow(MD$best); S <- nrow(desain)
  out <- vector("list", n * S * 2); idx <- 0
  for (r in seq_len(n)) for (s in seq_len(S)) {
    it <- desain[s, ]
    idx <- idx + 1
    out[[idx]] <- data.frame(id = r, strata = paste(r, s, "B"), item = it, tanda = 1,
                             pilih = as.integer(it == MD$best[r, s]))
    sisa <- setdiff(it, MD$best[r, s])
    idx <- idx + 1
    out[[idx]] <- data.frame(id = r, strata = paste(r, s, "W"), item = sisa, tanda = -1,
                             pilih = as.integer(sisa == MD$worst[r, s]))
  }
  long <- do.call(rbind, out)
  X <- outer(long$item, 1:K, "==") * long$tanda
  colnames(X) <- paste0("a", 1:K)
  cbind(long, X)
}
fit_logit <- function(long) {
  # atribut terakhir (Ukuran praktis) sebagai referensi = 0, lalu dipusatkan ke rata-rata 0
  f <- as.formula(paste("pilih ~", paste0("a", 1:(K - 1), collapse = " + "), "+ strata(strata)"))
  m <- clogit(f, data = long, method = "breslow")
  u <- c(coef(m), 0); u - mean(u)
}
share <- function(u) exp(u) / sum(exp(u))

long <- susun_long(MD)
u_hat <- fit_logit(long); names(u_hat) <- ATRIBUT
sh_hat <- share(u_hat)

# bootstrap responden untuk interval
B <- 200
boot_sh <- replicate(B, {
  ids <- sample(N, N, replace = TRUE)
  MDb <- list(best = MD$best[ids, ], worst = MD$worst[ids, ])
  share(fit_logit(susun_long(MDb)))
})
sh_tbl <- tibble(atribut = ATRIBUT, utility = u_hat, share = sh_hat,
                 lo = apply(boot_sh, 1, quantile, 0.025), hi = apply(boot_sh, 1, quantile, 0.975),
                 skor_bw = bw$skor_bw[match(ATRIBUT, bw$atribut)],
                 u_benar = U_POP) |>
  arrange(desc(share))
judul("6. CONDITIONAL LOGIT + SHARE OF PREFERENCE")
print(sh_tbl |> mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf)
cat("Korelasi utility logit vs skor BW counting:", round(cor(sh_tbl$utility, sh_tbl$skor_bw), 4), "\n")
cat("Rasio share Rasa enak / Halal:", round(sh_hat["Rasa enak"] / sh_hat["Halal"], 2), "\n")
cat("Rasio share Rasa enak / Kemasan:", round(sh_hat["Rasa enak"] / sh_hat["Kemasan menarik"], 2), "\n")

g_share <- sh_tbl |>
  mutate(atribut = reorder(atribut, share)) |>
  ggplot(aes(share, atribut)) +
  geom_col(fill = BIRU, width = 0.7) +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = 0.25, orientation = "y", colour = GELAP) +
  geom_text(aes(x = hi, label = persen(share, 1)), hjust = -0.25, size = 4, colour = GELAP) +
  geom_vline(xintercept = 0.1, linetype = "dashed", colour = ABU) +
  annotate("text", x = 0.17, y = 3, label = "garis putus-putus = 10%:\nkalau semua atribut sama penting",
           hjust = 0, size = 3.3, colour = "#777777", lineheight = 0.9) +
  scale_x_continuous(labels = percent, limits = c(0, 0.3)) +
  labs(title = "Share of preference: kepentingan relatif yang totalnya 100%",
       subtitle = "Hasil conditional logit. Garis hitam = interval bootstrap 95% (200 kali resampling responden)",
       x = "share of preference", y = NULL, caption = "n = 300, data simulasi.") + tema
simpan(g_share, "share-of-preference.png")

# =============================================================================
# 7. DAYA BEDA: berapa pasangan atribut yang berbeda signifikan?
# =============================================================================
pasangan_signif <- function(skor_ind) {   # uji t berpasangan (dalam-responden) untuk 45 pasang
  cb <- combn(K, 2)
  p <- apply(cb, 2, function(x) {
    d <- skor_ind[, x[1]] - skor_ind[, x[2]]
    if (sd(d) == 0) return(1)
    t.test(d)$p.value
  })
  mean(p.adjust(p, "holm") < 0.05)
}
BW_IND <- bw_ind(MD)
ds_lik <- pasangan_signif(LIK); ds_md <- pasangan_signif(BW_IND)
judul("7. DAYA BEDA (45 pasangan, uji t berpasangan + koreksi Holm)")
cat("Likert  :", round(ds_lik, 3), "\nMaxDiff :", round(ds_md, 3), "\n")

# selisih antar peringkat berdekatan (seberapa "rapat")
rentang <- tibble(metode = c("Likert (top-2-box)", "MaxDiff (share)"),
  tertinggi = c(max(lik_ring$t2b), max(sh_tbl$share)),
  terendah = c(min(lik_ring$t2b), min(sh_tbl$share))) |>
  mutate(rasio = tertinggi / terendah)
print(rentang)

# grafik perbandingan langsung: posisi relatif (indeks: rata-rata = 100)
banding <- bind_rows(
  tibble(atribut = lik_ring$atribut, nilai = lik_ring$t2b / mean(lik_ring$t2b) * 100, metode = "Likert (top-2-box)"),
  tibble(atribut = sh_tbl$atribut, nilai = sh_tbl$share / mean(sh_tbl$share) * 100, metode = "MaxDiff (share of preference)")
) |> mutate(atribut = factor(atribut, levels = rev(sh_tbl$atribut)))
g_banding <- ggplot(banding, aes(nilai, atribut, colour = metode)) +
  geom_vline(xintercept = 100, colour = ABU) +
  geom_line(aes(group = atribut), colour = "#dddddd", linewidth = 1.5) +
  geom_point(size = 4) +
  scale_colour_manual(values = c(ABU, BIRU)) +
  scale_x_continuous(limits = c(0, 270), breaks = seq(0, 250, 50)) +
  labs(title = "Data yang sama, dua lensa berbeda",
       subtitle = "Indeks terhadap rata-rata (100 = rata-rata atribut). Likert menumpuk di 100, MaxDiff menyebar",
       x = "indeks (rata-rata = 100)", y = NULL, caption = "Responden yang sama (n = 300) menjawab kedua instrumen. Data simulasi.") + tema
simpan(g_banding, "likert-vs-maxdiff.png")

# =============================================================================
# 8. DUA WILAYAH: preferensi identik, gaya menjawab berbeda
# =============================================================================
set.seed(88)
wA <- bangkit_responden(300, gaya_mean = 0)      # wilayah A
wB <- bangkit_responden(300, gaya_mean = 0.5)    # wilayah B: lebih "royal" memberi nilai
LA <- jawab_likert(wA); LB <- jawab_likert(wB)
MA <- jawab_maxdiff(wA); MB <- jawab_maxdiff(wB)
wil <- bind_rows(
  tibble(wilayah = "Wilayah A", atribut = ATRIBUT, t2b = colMeans(LA >= 4), mean = colMeans(LA),
         share = share(fit_logit(susun_long(MA)))),
  tibble(wilayah = "Wilayah B", atribut = ATRIBUT, t2b = colMeans(LB >= 4), mean = colMeans(LB),
         share = share(fit_logit(susun_long(MB))))
)
judul("8. DUA WILAYAH (preferensi sama, wilayah B lebih royal memberi nilai)")
wil_lebar <- wil |> pivot_wider(names_from = wilayah, values_from = c(t2b, mean, share))
print(wil_lebar |> mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf)
uji_t2b <- sapply(1:K, function(j) prop.test(c(sum(LA[, j] >= 4), sum(LB[, j] >= 4)), c(300, 300))$p.value)
cat("Jumlah atribut dengan T2B berbeda signifikan (p<0,05) antar wilayah:", sum(uji_t2b < 0.05), "dari", K, "\n")
cat("Rata-rata T2B: A =", round(mean(colMeans(LA >= 4)), 3), "| B =", round(mean(colMeans(LB >= 4)), 3), "\n")
cat("Selisih share maksimum antar wilayah:", round(max(abs(wil_lebar$`share_Wilayah A` - wil_lebar$`share_Wilayah B`)), 3), "\n")
# uji formal perbedaan utility MaxDiff antar wilayah (likelihood ratio, interaksi wilayah)
lA <- susun_long(MA); lB <- susun_long(MB); lB$strata <- paste0("B", lB$strata)
lAB <- rbind(cbind(lA, wB = 0), cbind(lB, wB = 1))
for (j in 1:(K - 1)) lAB[[paste0("i", j)]] <- lAB[[paste0("a", j)]] * lAB$wB
m0 <- clogit(as.formula(paste("pilih ~", paste0("a", 1:(K - 1), collapse = "+"), "+ strata(strata)")), lAB, method = "breslow")
m1 <- clogit(as.formula(paste("pilih ~", paste0("a", 1:(K - 1), collapse = "+"), "+",
                              paste0("i", 1:(K - 1), collapse = "+"), "+ strata(strata)")), lAB, method = "breslow")
lr <- 2 * (m1$loglik[2] - m0$loglik[2]); p_lr <- pchisq(lr, K - 1, lower.tail = FALSE)
cat("Uji LR beda preferensi MaxDiff antar wilayah: chi2 =", round(lr, 2), "df =", K - 1, "p =", round(p_lr, 3), "\n")

urut <- sh_tbl$atribut
g_wil1 <- wil |> mutate(atribut = factor(atribut, levels = rev(urut))) |>
  ggplot(aes(t2b, atribut, colour = wilayah)) +
  geom_line(aes(group = atribut), colour = "#dddddd", linewidth = 1.5) +
  geom_point(size = 3.5) +
  scale_colour_manual(values = c(ABU, ORANYE)) +
  scale_x_continuous(labels = percent, limits = c(0.5, 1)) +
  labs(title = "Likert", subtitle = "Wilayah B tampak \"lebih peduli\" pada semua hal",
       x = "top-2-box", y = NULL) + tema
g_wil2 <- wil |> mutate(atribut = factor(atribut, levels = rev(urut))) |>
  ggplot(aes(share, atribut, colour = wilayah)) +
  geom_line(aes(group = atribut), colour = "#dddddd", linewidth = 1.5) +
  geom_point(size = 3.5) +
  scale_colour_manual(values = c(ABU, ORANYE)) +
  scale_x_continuous(labels = percent, limits = c(0, 0.3)) +
  labs(title = "MaxDiff", subtitle = "Prioritas kedua wilayah praktis sama",
       x = "share of preference", y = NULL) + tema + theme(axis.text.y = element_blank())
g_wil <- (g_wil1 | g_wil2) + plot_annotation(
  title = "Dua wilayah dengan selera IDENTIK, hanya beda gaya memberi nilai",
  caption = "Masing-masing n = 300. Wilayah B disimulasikan lebih \"royal\" memberi nilai (+0,5 skala). Data simulasi.",
  theme = theme(plot.title = element_text(face = "bold", size = 15), plot.caption = element_text(colour = "#555555", hjust = 0)))
simpan(g_wil, "dua-wilayah.png", w = 11, h = 5.8)

# =============================================================================
# 9. SEGMENTASI: k-means 2 kelompok
# =============================================================================
akurasi <- function(cl, seg) max(mean(cl == seg), mean(cl == 3 - seg))
set.seed(9)
km_lik  <- kmeans(LIK, 2, nstart = 25)
km_lik_c <- kmeans(LIK - rowMeans(LIK), 2, nstart = 25)   # Likert yang sudah dipusatkan per responden
km_md   <- kmeans(BW_IND, 2, nstart = 25)
judul("9. SEGMENTASI (akurasi menebak segmen sebenarnya)")
cat("Likert mentah        :", round(akurasi(km_lik$cluster, resp$seg), 3), "\n")
cat("Likert dipusatkan    :", round(akurasi(km_lik_c$cluster, resp$seg), 3), "\n")
cat("MaxDiff (skor BW ind):", round(akurasi(km_md$cluster, resp$seg), 3), "\n")
# apa yang ditangkap k-means Likert mentah? korelasi klaster dengan gaya menjawab
cat("Rata-rata gaya menjawab per klaster Likert mentah:",
    round(tapply(resp$gaya, km_lik$cluster, mean), 2), "\n")
cat("Rata-rata skor Likert per klaster Likert mentah:",
    round(tapply(rowMeans(LIK), km_lik$cluster, mean), 2), "\n")
cat("Ukuran klaster Likert mentah:", table(km_lik$cluster), "| MaxDiff:", table(km_md$cluster), "\n")

prof_lik <- as.data.frame(km_lik$centers) |> mutate(klaster = paste("Klaster", 1:2)) |>
  pivot_longer(-klaster, names_to = "atribut", values_to = "nilai")
prof_md <- as.data.frame(km_md$centers); names(prof_md) <- ATRIBUT
prof_md <- prof_md |> mutate(klaster = paste("Klaster", 1:2)) |>
  pivot_longer(-klaster, names_to = "atribut", values_to = "nilai")
g_seg1 <- prof_lik |> mutate(atribut = factor(atribut, levels = rev(urut))) |>
  ggplot(aes(nilai, atribut, colour = klaster)) +
  geom_line(aes(group = atribut), colour = "#dddddd", linewidth = 1.5) + geom_point(size = 3.5) +
  scale_colour_manual(values = c(ABU, ORANYE)) +
  labs(title = "Klaster dari Likert", subtitle = "Yang terpisah: 'royal' vs 'pelit' memberi nilai",
       x = "rata-rata skor (1-5)", y = NULL) + tema
g_seg2 <- prof_md |> mutate(atribut = factor(atribut, levels = rev(urut))) |>
  ggplot(aes(nilai, atribut, colour = klaster)) +
  geom_vline(xintercept = 0, colour = ABU) +
  geom_line(aes(group = atribut), colour = "#dddddd", linewidth = 1.5) + geom_point(size = 3.5) +
  scale_colour_manual(values = c(BIRU, HIJAU)) +
  labs(title = "Klaster dari MaxDiff", subtitle = "Yang terpisah: prioritas yang berbeda",
       x = "rata-rata skor BW individu", y = NULL) + tema + theme(axis.text.y = element_blank())
g_seg <- (g_seg1 | g_seg2) + plot_annotation(
  title = "Segmentasi: Likert menemukan gaya menjawab, MaxDiff menemukan selera",
  caption = "k-means 2 klaster pada responden yang sama (n = 300). Data simulasi.",
  theme = theme(plot.title = element_text(face = "bold", size = 15), plot.caption = element_text(colour = "#555555", hjust = 0)))
simpan(g_seg, "segmentasi.png", w = 11, h = 5.8)

# =============================================================================
# 10. REPLIKASI: seberapa sering urutan yang benar ditemukan?
# =============================================================================
set.seed(1010)
REP <- 200
NS <- c(50, 100, 200, 400)
top3_benar <- names(sort(U_POP, decreasing = TRUE))[1:3]
juru_kunci <- names(sort(U_POP))[1]
rep_res <- list()
for (n in NS) for (rr in seq_len(REP)) {
  rs <- bangkit_responden(n); L <- jawab_likert(rs); M <- jawab_maxdiff(rs)
  sk <- list(`Likert (rata-rata)` = colMeans(L), `Likert (top-2-box)` = colMeans(L >= 4),
             `MaxDiff (counting)` = hitung_bw(M)$skor_bw)
  for (nm in names(sk)) {
    x <- sk[[nm]]; names(x) <- ATRIBUT
    rep_res[[length(rep_res) + 1]] <- tibble(n = n, rep = rr, metode = nm,
      spearman = cor(x, U_POP, method = "spearman"),
      top3 = setequal(names(sort(x, decreasing = TRUE))[1:3], top3_benar),
      juara = names(which.max(x)) == top3_benar[1],
      # ada seri di posisi teratas?
      seri_atas = sum(x == max(x)) > 1)
  }
}
rep_res <- bind_rows(rep_res)
ring_rep <- rep_res |> group_by(metode, n) |>
  summarise(spearman = mean(spearman), top3 = mean(top3), juara = mean(juara),
            seri = mean(seri_atas), .groups = "drop")
judul("10. REPLIKASI (200 kali per ukuran sampel)")
print(ring_rep |> mutate(across(where(is.numeric) & !n, ~ round(.x, 3))), n = Inf)

warna3 <- c(`Likert (rata-rata)` = ABU, `Likert (top-2-box)` = "#6e6e6e", `MaxDiff (counting)` = BIRU)
g_rep1 <- ggplot(ring_rep, aes(n, spearman, colour = metode)) +
  geom_line(linewidth = 1.1) + geom_point(size = 3) +
  scale_colour_manual(values = warna3) + scale_x_continuous(breaks = NS) +
  scale_y_continuous(limits = c(0.5, 1), labels = function(x) koma(x, 1)) +
  labs(title = "Kemiripan urutan dengan kebenaran", subtitle = "rata-rata korelasi Spearman",
       x = "jumlah responden", y = NULL) + tema
g_rep2 <- ggplot(ring_rep, aes(n, top3, colour = metode)) +
  geom_line(linewidth = 1.1) + geom_point(size = 3) +
  scale_colour_manual(values = warna3) + scale_x_continuous(breaks = NS) +
  scale_y_continuous(labels = percent, limits = c(0, 1)) +
  labs(title = "Tiga besar ditebak dengan benar", subtitle = "% dari 200 simulasi",
       x = "jumlah responden", y = NULL) + tema
g_rep <- (g_rep1 | g_rep2) + plot_layout(guides = "collect") & theme(legend.position = "top")
g_rep <- g_rep + plot_annotation(
  title = "Diulang 200 kali: metode mana yang lebih sering menemukan urutan yang benar?",
  caption = "Setiap simulasi: responden baru, menjawab Likert dan MaxDiff (15 set). Data simulasi.",
  theme = theme(plot.title = element_text(face = "bold", size = 15), plot.caption = element_text(colour = "#555555", hjust = 0)))
simpan(g_rep, "replikasi.png", w = 11, h = 5.8)

sink()
