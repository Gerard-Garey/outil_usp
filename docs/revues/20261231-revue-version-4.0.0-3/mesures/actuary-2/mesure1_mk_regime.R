# Mesure indicative (relecture de fond, lot actuary-2) : taux de rejet de la p
# exacte de Mann-Kendall sachant pi estime constant, a T = 8 (controle contre
# le tableau de #661) et a T = 13, r_t i.i.d. (delta = 1 vrai, plan P3).
setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
t00 <- Sys.time()
ln_int <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv")
f2 <- usp_ajuster(ln_int$xt, ln_int$yt)
cat(sprintf("J2 : x = %s ; delta = %.4f ; gamma = %.5f ; beta = %.5f\n",
            paste(ln_int$xt, collapse = " "), f2$delta, f2$gamma, f2$beta))
S_de <- function(v) { n <- length(v); s <- 0
  for (i in 1:(n - 1)) s <- s + sum(sign(v[(i + 1):n] - v[i])); s }
seuil_S <- function(T, a) { d <- .mk_loi_exacte(T); ss <- sort(unique(abs(d$S)))
  p <- vapply(ss, function(s) sum(d$prob[abs(d$S) >= s]), 0)
  list(s = min(ss[p < a]), taille = max(p[p < a])) }
ordre_creux <- function(T) { pos <- order(abs(seq_len(T) - (T + 1) / 2), seq_len(T))
  o <- integer(T); o[pos] <- seq_len(T); o }
mesure <- function(nom, T, xs, ordres, N, t_max, graine, n_alea = 10L) {
  t0 <- Sys.time()
  pi <- usp_pi(1, f2$gamma, xs)
  eps <- engine_sous_graine(graine, matrix(stats::rnorm(N * T), N, T))
  perms <- engine_sous_graine(graine + 1L, t(replicate(N * n_alea, sample.int(T))))
  s10 <- seuil_S(T, 0.10); s05 <- seuil_S(T, 0.05)
  k10 <- k05 <- u10 <- stats::setNames(numeric(length(ordres)), names(ordres))
  n_cst <- n_tot <- echec <- 0L; ka10 <- 0; na <- 0L; accord <- 0L; n_accord <- 0L
  for (b in seq_len(N)) {
    if (as.numeric(difftime(Sys.time(), t0, units = "secs")) > t_max) break
    y <- exp(log(f2$beta * xs) - 1 / (2 * pi) + eps[b, ] / sqrt(pi))
    f <- tryCatch(usp_ajuster(xs, y), error = function(e) NULL)
    if (is.null(f)) { echec <- echec + 1L; next }
    n_tot <- n_tot + 1L
    cst <- isTRUE(usp_regime(f$delta, f$x)$pi_constant)
    r <- y / xs
    Ss <- vapply(ordres, function(o) S_de(r[o]), 0)
    u10 <- u10 + (abs(Ss) >= s10$s)
    if (!cst) next
    n_cst <- n_cst + 1L
    k10 <- k10 + (abs(Ss) >= s10$s); k05 <- k05 + (abs(Ss) >= s05$s)
    if (n_accord < 150L) { n_accord <- n_accord + 1L
      pe <- vapply(ordres, function(o) mk_p_exacte(r[o], plancher = 0), 0)
      accord <- accord + all((pe < 0.10) == (abs(Ss) >= s10$s)) }
    for (k in seq_len(n_alea)) { ka10 <- ka10 + (abs(S_de(r[perms[(b - 1L) * n_alea + k, ]])) >= s10$s); na <- na + 1L }
  }
  ic <- function(k, n) { z <- stats::binom.test(round(k), n)$conf.int; sprintf("%.4f [%.4f ; %.4f]", k / n, z[1], z[2]) }
  cat(sprintf("\n== %s : T = %d ; volumes tries = %s\n", nom, T, paste(signif(xs, 4), collapse = " ")))
  cat(sprintf("   pi constant sous delta = 1 : etendue %.3g ; jeux ajustes %d, echecs %d, a pi estime constant %d (%.3f)\n",
              diff(range(pi)), n_tot, echec, n_cst, n_cst / n_tot))
  cat(sprintf("   region p < 0,10 : |S| >= %d, taille exacte %.5f ; p < 0,05 : |S| >= %d, taille %.5f\n",
              s10$s, s10$taille, s05$s, s05$taille))
  cat(sprintf("   accord mk_p_exacte() / region sur %d jeux : %d\n", n_accord, accord))
  for (nm in names(ordres))
    cat(sprintf("   ordre %-10s (%s) : sachant pi constant, 0,10 : %s ; 0,05 : %s ; tous jeux 0,10 : %.4f\n",
                nm, paste(ordres[[nm]], collapse = ","), ic(k10[[nm]], n_cst), ic(k05[[nm]], n_cst), u10[[nm]] / n_tot))
  cat(sprintf("   ordres au hasard (%d par jeu), sachant pi constant, 0,10 : %.4f (controle : taille exacte)\n", n_alea, ka10 / na))
  cat(sprintf("   duree %.0f s\n", as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}
# T = 8 : volumes de J2 ; ordre reel de J2 = rangs 1,3,5,7,8,6,4,2
x8 <- sort(ln_int$xt)
mesure("controle T = 8 (J2, P3)", 8L, x8, list(reel_J2 = match(ln_int$xt, x8), creux = ordre_creux(8L),
       bosse = 9L - ordre_creux(8L), croissant = 1:8), N = 3000L, t_max = 14, graine = 71200001L)
# T = 13 : 13 volumes en progression geometrique de 50 a 300
x13 <- 50 * 6^((0:12) / 12)
mesure("T = 13 (volumes 50 a 300, P3)", 13L, x13, list(creux = ordre_creux(13L), bosse = 14L - ordre_creux(13L),
       croissant = 1:13), N = 12000L, t_max = 48, graine = 71300001L)
# Verification de l'enonce du document (sec:ex-aequo) : T = 13, deux paires d'ex aequo
pm <- function(a, b) { r <- numeric(length(a) + length(b) - 1)
  for (i in seq_along(a)) r[i:(i + length(b) - 1)] <- r[i:(i + length(b) - 1)] + a[i] * b; r }
g <- 1; for (k in c(1, 3, 5:13)) g <- pm(g, rep(1, k)); g <- pm(g, c(1, 0, 1))   # [13]!_q / ([2]_q)^2
M <- 78 - 2; inv <- 0:(length(g) - 1); St <- M - 2 * inv; pt <- g / sum(g)
d0 <- .mk_loi_exacte(13L); V0 <- 13 * 12 * 31 / 18; Vt <- (13 * 12 * 31 - 36) / 18
z0 <- (abs(d0$S) - (d0$S != 0)) / sqrt(V0); zt <- (abs(St) - (St != 0)) / sqrt(Vt)
pz <- vapply(zt, function(z) sum(d0$prob[z0 >= z - 1e-12]), 0)
ps <- vapply(abs(St), function(s) sum(d0$prob[abs(d0$S) >= s]), 0)
cat(sprintf("\n== T = 13, deux paires d'ex aequo, ordres equiprobables : longueur %d (attendu %d), somme %g\n", length(g), M + 1, sum(g)))
cat(sprintf("   taux de p < 0,10 : comparaison des Z %.4f ; des S %.4f ; p <= 0,10 : Z %.4f, S %.4f ; sans ex aequo %.4f\n",
            sum(pt[pz < 0.10]), sum(pt[ps < 0.10]), sum(pt[pz <= 0.10]), sum(pt[ps <= 0.10]), seuil_S(13L, 0.10)$taille))
cat(sprintf("duree totale %.0f s\n", as.numeric(difftime(Sys.time(), t00, units = "secs"))))
