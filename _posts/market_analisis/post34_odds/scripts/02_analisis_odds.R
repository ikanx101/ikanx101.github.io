# =============================================================================
# 02_analisis_odds.R
# Regresi logistik: odds ratio atribut makanan olahan terhadap persepsi aman,
# lalu simulasi formula untuk food scientist.
# SEMUA DATA REKAAN (lihat 01_bangkitkan_data.R).
# Menjalankan:  Rscript 02_analisis_odds.R
# Luaran: PNG di folder induk, angka di scripts/hasil.txt
# =============================================================================
suppressPackageStartupMessages({ library(ggplot2); library(patchwork); library(parallel) })
INTI <- min(4, detectCores())   # simulasi diparalelkan; hasil tetap sama karena tiap sampel punya seed sendiri
arg <- sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))
DIR <- dirname(normalizePath(arg)); OUT <- dirname(DIR)
source(file.path(DIR, "01_bangkitkan_data.R"))
sink(file.path(DIR, "hasil.txt"), split = TRUE)

df <- read.csv(file.path(OUT, "data", "survei_persepsi_makanan.csv"))[, -1]
V <- setdiff(names(df), "aman")
tabel_or <- function(m) {
  s <- coef(summary(m)); ci <- confint.default(m)
  data.frame(OR = exp(s[, 1]), lo = exp(ci[, 1]), hi = exp(ci[, 2]), p = s[, 4])[-1, , drop = FALSE]
}

cat("== Profil (%)\n"); print(round(colMeans(df) * 100, 1))
cat("\n== Tabel silang\n")
print(table(enak = df$enak_sekali, aman = df$aman)); print(table(pengawet = df$pengawet, aman = df$aman))

# ---- 1. satu per satu vs gabungan -------------------------------------------
satu <- do.call(rbind, lapply(V, function(v) tabel_or(glm(reformulate(v, "aman"), binomial, df))))
model <- glm(aman ~ ., binomial, df)
penuh <- tabel_or(model)
cat("\n== Satu per satu\n"); print(round(satu, 3))
cat("\n== Gabungan\n"); print(round(penuh, 3))

# ---- 2. mengapa berubah: siapa yang ikut terbawa ----------------------------
cat("\n== Profil menurut rasa (%)\n")
print(round(aggregate(cbind(alami, garam_pas, gula_pas, pewarna, penguat_rasa) ~ enak_sekali, df, mean) * 100, 1))
cat("\n== Profil menurut pengawet (%)\n")
print(round(aggregate(cbind(alami, garam_pas, gula_pas, pewarna, penguat_rasa) ~ pengawet, df, mean) * 100, 1))
jalur <- function(target, tambah, label) {
  do.call(rbind, lapply(0:length(tambah), function(i) {
    r <- tabel_or(glm(reformulate(c(target, unlist(tambah[seq_len(i)])), "aman"), binomial, df))[target, ]
    cbind(langkah = c("Sendirian", label)[i + 1], r)
  }))
}
j_enak <- jalur("enak_sekali", list("alami", "garam_pas", "gula_pas", "pewarna", "penguat_rasa", c("pengawet", "berlemak", "mahal", "porsi_besar")),
                c("+ alami", "+ asinnya pas", "+ manisnya pas", "+ pewarna", "+ penguat rasa", "+ sisanya"))
j_awet <- jalur("pengawet", list("alami", "pewarna", "penguat_rasa", c("enak_sekali", "garam_pas", "gula_pas", "berlemak", "mahal", "porsi_besar")),
                c("+ alami", "+ pewarna", "+ penguat rasa", "+ sisanya"))
cat("\n== Jalur OR 'enak sekali'\n"); print(j_enak, digits = 3, row.names = FALSE)
cat("\n== Jalur OR 'pengawet'\n"); print(j_awet, digits = 3, row.names = FALSE)
inti <- subset(df, alami == 1 & garam_pas == 1 & gula_pas == 1)
cat("\n== Produk alami + asin pas + manis pas: jumlah & aman, menurut rasa\n"); print(table(enak = inti$enak_sekali, aman = inti$aman))

# ---- 3. kesehatan model ------------------------------------------------------
cat("\n== Kesehatan model\n")
X <- as.matrix(df[V])
vif <- sapply(V, function(k) 1 / (1 - summary(lm(X[, k] ~ X[, V != k]))$r.squared))
cat("VIF maks:", round(max(vif), 2), "\n")
auc <- function(y, p) { r <- rank(p); n1 <- sum(y); (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * sum(y == 0)) }
set.seed(1)
cv <- replicate(50, { f <- sample(rep(1:10, length.out = nrow(df))); p <- numeric(nrow(df))
  for (k in 1:10) p[f == k] <- predict(glm(reformulate(V, "aman"), binomial, df[f != k, ]), df[f == k, ], type = "response")
  auc(df$aman, p) })
cat("AUC di data sendiri:", round(auc(df$aman, fitted(model)), 3), " AUC 10-fold CV:", round(mean(cv), 3), "\n")
inter <- update(model, . ~ . + enak_sekali:(alami + garam_pas + gula_pas + pewarna + penguat_rasa))
cat("Uji interaksi enak x (alami, garam, gula, pewarna, penguat): p =", round(anova(model, inter, test = "LRT")[2, 5], 3), "\n")

# ---- 3b. akurasi: data sendiri vs validasi silang vs 200 responden baru ------
metrik <- function(y, p) { k <- p >= .5
  c(akurasi = mean(k == y), sensitivitas = mean(k[y == 1]), spesifisitas = mean(!k[y == 0]),
    ppv = mean(y[k] == 1), npv = mean(y[!k] == 0), AUC = auc(y, p), brier = mean((p - y)^2)) }
p_cv <- function(form, k = 10) { f <- sample(rep(1:k, length.out = nrow(df))); p <- numeric(nrow(df))
  for (j in 1:k) p[f == j] <- predict(glm(form, binomial, df[f != j, ]), df[f == j, ], type = "response")
  p }
set.seed(7)
F_PENUH <- reformulate(V, "aman")
PCV <- replicate(200, p_cv(F_PENUH))
cat("\n== Akurasi (%)\nTebakan mayoritas:", 100 * max(mean(df$aman), 1 - mean(df$aman)), "\n")
cat("Data sendiri:\n"); print(round(100 * metrik(df$aman, fitted(model)), 1))
cat("Validasi silang 10-fold, rata-rata 200 ulangan:\n"); print(round(100 * rowMeans(apply(PCV, 2, metrik, y = df$aman)), 1))
baru <- sapply(20001:21000, function(i) { d <- bangkitkan(i); metrik(d$aman, predict(model, d, type = "response")) })
cat("1.000 survei baru @200 responden, model tidak dilatih ulang (rata-rata, 2,5%, 97,5%):\n")
print(round(100 * cbind(rata = rowMeans(baru), t(apply(baru, 1, quantile, c(.025, .975)))), 1))
cat("Akurasi CV model satu atribut:\n")
for (v in c("alami", "enak_sekali", "pengawet")) cat(v, round(100 * mean(replicate(50, metrik(df$aman, p_cv(reformulate(v, "aman")))["akurasi"])), 1), "\n")
cat("Akurasi CV tanpa 'enak_sekali':", round(100 * mean(replicate(200, metrik(df$aman, p_cv(reformulate(setdiff(V, "enak_sekali"), "aman")))["akurasi"])), 1), "\n")

pm <- rowMeans(PCV)
kls <- cut(pm, c(0, .2, .4, .6, .8, 1), labels = c("0-20%", "20-40%", "40-60%", "60-80%", "80-100%"), include.lowest = TRUE)
kal <- data.frame(kelas = levels(kls), n = as.integer(table(kls)), prediksi = tapply(pm, kls, mean) * 100,
                  aktual = tapply(df$aman, kls, mean) * 100, benar = tapply((pm >= .5) == df$aman, kls, mean) * 100)
cat("\n== Kalibrasi (prediksi validasi silang)\n"); print(kal, digits = 3, row.names = FALSE)

cat("\n== Kestabilan kesimpulan di 1.000 sampel (%)\n")
stab <- mclapply(1:1000, function(i) coef(summary(glm(F_PENUH, binomial, bangkitkan(i))))[V, c(1, 4)], mc.cores = INTI)
est <- sapply(stab, function(x) x[, 1]); pv <- sapply(stab, function(x) x[, 2])
print(data.frame(OR_benar = round(exp(KUNCI[V]), 2), or_naik = round(100 * rowMeans(est > 0), 1), or_turun = round(100 * rowMeans(est < 0), 1),
                 signifikan = round(100 * rowMeans(pv < .05), 1)))

# ---- 4. simulasi formula: peluang aman, dirata-rata atas lemak/harga/porsi ---
set.seed(2026)
B <- 5000; b <- coef(model)
draw <- matrix(rnorm(B * length(b)), B) %*% chol(vcov(model)) + rep(b, each = B)
sim <- function(s) {
  d <- df[V]; for (k in names(s)) d[[k]] <- s[[k]]
  M <- cbind(1, as.matrix(d))
  list(p = mean(plogis(M %*% b)), d = colMeans(plogis(M %*% t(draw))))
}
ring <- function(s) round(c(p = s$p, quantile(s$d, c(.025, .975))) * 100, 1)
L <- c("enak_sekali", "alami", "garam_pas", "gula_pas", "pewarna", "penguat_rasa", "pengawet")
grid <- expand.grid(rep(list(0:1), 7)); names(grid) <- L
S <- lapply(seq_len(nrow(grid)), function(i) sim(as.list(grid[i, ])))
R <- t(sapply(S, ring)); colnames(R) <- c("p", "lo", "hi")
kunci <- function(d) do.call(paste0, d[L])
grid <- cbind(grid, R, n = as.integer(table(factor(kunci(df), levels = kunci(grid)))))
rownames(grid) <- kunci(grid)
cat("\n== 64 formula DENGAN pengawet, urut peluang\n")
print(grid[grid$pengawet == 1, ][order(-grid$p[grid$pengawet == 1]), ], row.names = FALSE)

cat("\n== Formula pilihan (enak, alami, garam, gula, pewarna, penguat, pengawet)\n")
FML <- c(A = "0111001", B = "1111001", C = "0101001", D = "0011001", E = "1111111", F = "1000111", G = "1111000", H = "0111000")
print(cbind(f = names(FML), grid[FML, ]), row.names = FALSE)
beda <- function(x, y) { i <- match(c(x, y), rownames(grid))
  round(c(S[[i[1]]]$p - S[[i[2]]]$p, quantile(S[[i[1]]]$d - S[[i[2]]]$d, c(.025, .975))) * 100, 1) }
cat("A - B:", beda(FML["A"], FML["B"]), "\nA - H (efek pengawet di formula A):", beda(FML["A"], FML["H"]),
    "\nB - E (buang pewarna & penguat):", beda(FML["B"], FML["E"]), "\n")

cat("\n== Perbaikan bertahap dari produk lama (enak + 3 bahan tambahan, tanpa modal)\n")
now <- setNames(c(1, 0, 0, 0, 1, 1, 1), L); baik <- c(enak_sekali = 0, alami = 1, garam_pas = 1, gula_pas = 1, pewarna = 0, penguat_rasa = 0, pengawet = 0)
tahap <- data.frame(langkah = "awal", p = sim(as.list(now))$p * 100)
sisa <- setdiff(names(baik), "pengawet")
while (length(sisa)) {
  q <- sapply(sisa, function(k) { z <- now; z[k] <- baik[k]; sim(as.list(z))$p })
  k <- names(which.max(q)); now[k] <- baik[k]; sisa <- setdiff(sisa, k)
  tahap <- rbind(tahap, data.frame(langkah = k, p = max(q) * 100))
}
print(tahap, digits = 3)

cat("\n== Efek rata-rata tiap atribut (poin persentase)\n")
for (v in V) { a <- sim(setNames(list(1), v)); z <- sim(setNames(list(0), v))
  cat(sprintf("%-13s", v), round(c(a$p - z$p, quantile(a$d - z$d, c(.025, .975))) * 100, 1), "\n") }

# ---- 4b. kombinasi dengan peluang aman tertinggi & terendah (128 kombinasi) ---
urut <- grid[order(-sapply(S, `[[`, "p")), ]; urut$urut <- seq_len(nrow(urut))
cat("\n== 8 kombinasi TERTINGGI & 8 TERENDAH peluang aman\n"); print(urut[c(1:8, 121:128), ], row.names = FALSE)
urut$modal <- urut$alami + urut$garam_pas + urut$gula_pas
cat("\n== Rentang peringkat & peluang menurut jumlah modal\n")
print(do.call(rbind, lapply(3:0, function(k) with(urut[urut$modal == k, ], data.frame(modal = k, jumlah = length(p), p_min = min(p), p_maks = max(p), n = sum(n))))), row.names = FALSE)
mm <- df$alami + df$garam_pas + df$gula_pas
cat("\n== Data mentah: jumlah modal vs aman\n"); print(table(modal = mm, aman = df$aman))

# ---- 5. seberapa sering pola ini muncul di 1.000 sampel lain? ----------------
u <- do.call(rbind, mclapply(1:1000, function(i) { d <- bangkitkan(i); m <- glm(aman ~ ., binomial, d)
  k <- function(m, v) coef(summary(m))[v, c(1, 4)]
  c(k(glm(aman ~ enak_sekali, binomial, d), 2), k(m, "enak_sekali"), k(glm(aman ~ pengawet, binomial, d), 2), k(m, "pengawet")) }, mc.cores = INTI))
cat("\n== 1.000 sampel (%)\nenak berbalik arah:", 100 * mean(u[, 1] > 0 & u[, 3] < 0),
    "\nenak berbalik & keduanya signifikan:", 100 * mean(u[, 1] > 0 & u[, 2] < .05 & u[, 3] < 0 & u[, 4] < .05),
    "\npengawet signifikan negatif saat sendiri, tidak signifikan saat gabungan:", 100 * mean(u[, 5] < 0 & u[, 6] < .05 & u[, 8] > .05), "\n")
kj <- data.frame(sebenarnya = exp(KUNCI)[V], satu = satu[V, "OR"], penuh[V, 1:3])
cat("\n== Kunci jawaban\n"); print(cbind(round(kj, 2), tertangkap = kj$sebenarnya >= kj$lo & kj$sebenarnya <= kj$hi))
sink()

# ---- grafik ------------------------------------------------------------------
ORANYE <- "#e07b39"; BIRU <- "#1f77b4"; ABU <- "#9aa5b1"
CAP <- "Data rekaan (dummy) untuk ilustrasi. n = 200 responden."
tema <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 15),
        plot.title.position = "plot", plot.subtitle = element_text(colour = "#555555"),
        plot.caption = element_text(colour = "#777777", hjust = 0, size = 9),
        axis.text = element_text(colour = "#555555"), strip.text = element_text(face = "bold", size = 12),
        legend.position = "top", legend.title = element_blank())
simpan <- function(g, f, h = 5.8) ggsave(file.path(OUT, f), g, width = 11, height = h, dpi = 160, bg = "white")

LAB <- c(alami = "Alami", garam_pas = "Asinnya pas", gula_pas = "Manisnya pas", porsi_besar = "Porsi besar",
         mahal = "Mahal", berlemak = "Berlemak", enak_sekali = "Enak sekali", pengawet = "Ada pengawet",
         pewarna = "Ada pewarna", penguat_rasa = "Ada penguat rasa")
MD <- c("Satu per satu", "Semua atribut sekaligus")
g1 <- rbind(cbind(satu, m = MD[1], v = rownames(satu)), cbind(penuh, m = MD[2], v = rownames(penuh)))
g1$v <- factor(LAB[g1$v], levels = rev(LAB)); g1$m <- factor(g1$m, levels = rev(MD))
simpan(ggplot(g1, aes(OR, v, colour = m)) +
  annotate("rect", xmin = .06, xmax = 30, ymin = 2.5, ymax = 4.5, fill = ORANYE, alpha = .10) +
  geom_vline(xintercept = 1, linetype = 2, colour = "#777777") +
  geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = .25, position = position_dodge(.6)) +
  geom_point(size = 3, position = position_dodge(.6)) +
  scale_x_log10(breaks = c(.1, .25, .5, 1, 2, 5, 10, 25), labels = c("0,1", "0,25", "0,5", "1", "2", "5", "10", "25"), expand = c(0, 0)) +
  scale_colour_manual(values = setNames(c(ABU, BIRU), MD), breaks = MD) +
  labs(title = "\"Enak sekali\" berbalik arah, dan pengawet ternyata tidak terbukti bersalah",
       subtitle = "Odds ratio terhadap persepsi aman, dengan rentang keyakinan 95% (skala log)",
       x = "Odds ratio (kanan = lebih aman, kiri = kurang aman)", y = NULL, caption = CAP) + tema,
  "odds-g1-satu-vs-gabungan.png", 6.8)

RS <- c("Rasa standar", "Enak sekali")
g2 <- rbind(cbind(j_enak, t = "Enak sekali"), cbind(j_awet, t = "Ada pengawet"))
g2$t <- factor(g2$t, levels = c("Enak sekali", "Ada pengawet"))
g2$langkah <- factor(g2$langkah, levels = unique(j_enak$langkah))
g2$arah <- ifelse(g2$lo > 1, "Menaikkan rasa aman", ifelse(g2$hi < 1, "Menurunkan rasa aman", "Tidak bisa dibedakan dari 1"))
simpan(ggplot(g2, aes(langkah, OR)) +
  geom_hline(yintercept = 1, linetype = 2, colour = "#777777") +
  geom_line(aes(group = 1), colour = "#cccccc", linewidth = 1) +
  geom_errorbar(aes(ymin = lo, ymax = hi, colour = arah), width = .12) + geom_point(aes(colour = arah), size = 3.6) +
  geom_label(aes(y = hi, label = formatC(OR, format = "f", digits = 2, decimal.mark = ",")), vjust = -.15, size = 4, fontface = "bold", fill = "white", linewidth = 0) +
  facet_wrap(~t, scales = "free_x") +
  scale_y_log10(limits = c(.09, 5), breaks = c(.1, .25, .5, 1, 2, 4), labels = c("0,1", "0,25", "0,5", "1", "2", "4")) +
  scale_colour_manual(values = c("Menaikkan rasa aman" = BIRU, "Menurunkan rasa aman" = ORANYE, "Tidak bisa dibedakan dari 1" = ABU)) +
  labs(title = "OR yang sama, berubah setiap kali satu atribut lain ikut dihitung",
       subtitle = "Atribut ditambahkan ke model secara bertahap dari kiri ke kanan, rentang keyakinan 95%",
       x = NULL, y = "Odds ratio (skala log)", caption = CAP) + tema + theme(axis.text.x = element_text(angle = 25, hjust = 1)),
  "odds-g2-jalur-or.png", 6.4)

GR <- c("8 peluang aman TERTINGGI", "8 peluang aman TERENDAH")
g3 <- urut[c(1:8, 121:128), ]; g3$g <- factor(rep(GR, each = 8), levels = GR); g3$y <- factor(g3$urut, levels = rev(g3$urut))
LK <- c(alami = "alami", garam_pas = "asin\npas", gula_pas = "manis\npas", enak_sekali = "enak\nsekali", pewarna = "pewarna", penguat_rasa = "penguat\nrasa", pengawet = "pengawet")
mat <- do.call(rbind, lapply(names(LK), function(v) data.frame(y = g3$y, g = g3$g, v = LK[[v]], ada = g3[[v]] == 1)))
mat$v <- factor(mat$v, levels = LK)
kiri <- ggplot(mat, aes(v, y)) + geom_point(aes(fill = ada), shape = 21, size = 6, colour = "#b5bec8") +
  geom_vline(xintercept = c(3.5, 4.5), colour = "#cccccc") + facet_wrap(~g, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = c("TRUE" = "#33475b", "FALSE" = "white"), labels = c("TRUE" = "ya / ada", "FALSE" = "tidak"), breaks = c("TRUE", "FALSE")) +
  labs(x = NULL, y = "Peringkat dari 128 kombinasi") + tema + theme(panel.grid = element_blank(), axis.title.y = element_text(margin = margin(r = 12)))
kanan <- ggplot(g3, aes(p, y, colour = g)) + geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = .25, alpha = .6) +
  geom_point(size = 3.6) + geom_text(aes(x = 103, label = paste0(formatC(p, format = "f", digits = 1, decimal.mark = ","), "%")), hjust = 0, fontface = "bold", size = 4, show.legend = FALSE) +
  facet_wrap(~g, ncol = 1, scales = "free_y") + scale_colour_manual(values = setNames(c(BIRU, ORANYE), GR)) +
  scale_x_continuous(limits = c(0, 118), breaks = seq(0, 100, 25), labels = function(x) paste0(x, "%")) +
  labs(x = "Peluang dianggap aman (rentang 95%)", y = NULL) + tema +
  theme(axis.text.y = element_blank(), legend.position = "none", strip.text = element_text(colour = "white"))
simpan(kiri + kanan + plot_layout(widths = c(1.25, 1)) +
  plot_annotation(title = "Yang paling dianggap aman: alami, asinnya pas, dan manisnya pas",
    subtitle = "Kombinasi dengan peluang dianggap aman tertinggi dan terendah, menurut model gabungan",
    caption = CAP, theme = tema), "odds-g3-peluang-aman.png", 8)

kal$kelas <- factor(kal$kelas, levels = kal$kelas)
ci <- t(mapply(function(x, n) binom.test(round(x * n / 100), n)$conf.int * 100, kal$aktual, kal$n)); kal$lo <- ci[, 1]; kal$hi <- ci[, 2]
simpan(ggplot(kal, aes(prediksi, aktual)) +
  geom_abline(linetype = 2, colour = "#777777") +
  geom_errorbar(aes(ymin = lo, ymax = hi), width = 1.5, colour = BIRU, alpha = .6) + geom_point(aes(size = n), colour = BIRU) +
  geom_text(aes(label = paste0("n=", n)), nudge_x = 4.5, size = 3.8, colour = "#333333") +
  scale_size_area(max_size = 9, guide = "none") + coord_cartesian(xlim = c(0, 100), ylim = c(0, 100)) +
  scale_x_continuous(labels = function(x) paste0(x, "%")) + scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "Apakah angka peluang dari model bisa dipercaya?",
       subtitle = "Garis putus-putus = prediksi sempurna. Prediksi dari validasi silang, dikelompokkan per 20 poin, rentang 95%",
       x = "Peluang aman menurut model", y = "Yang benar-benar menjawab aman", caption = CAP) + tema,
  "odds-g4-kalibrasi.png", 6)
