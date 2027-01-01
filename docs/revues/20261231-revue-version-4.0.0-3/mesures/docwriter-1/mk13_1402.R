# Mesure indicative (relecture de fond, lot actuary-2) : taux de rejet de la p
# exacte de Mann-Kendall sachant pi estime constant, a T = 8 (controle contre
# le tableau de #661) et a T = 13, r_t i.i.d. (delta = 1 vrai, plan P3).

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
mesure <- function(nom, T, xs, ordres, N, t_max, graine, n_alea = 10L, arret = Inf) {
  t0 <- Sys.time()
  pi <- usp_pi(1, f2$gamma, xs)
  eps <- engine_sous_graine(graine, matrix(stats::rnorm(N * T), N, T))
  perms <- engine_sous_graine(graine + 1L, t(replicate(N * n_alea, sample.int(T))))
  s10 <- seuil_S(T, 0.10); s05 <- seuil_S(T, 0.05)
  k10 <- k05 <- u10 <- stats::setNames(numeric(length(ordres)), names(ordres))
  n_cst <- n_tot <- echec <- 0L; ka10 <- 0; na <- 0L; accord <- 0L; n_accord <- 0L
  for (b in seq_len(N)) {
    if (n_tot >= arret) break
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
x13 <- 50 * 6^((0:12) / 12)
ord <- list(creux = ordre_creux(13L), bosse = 14L - ordre_creux(13L), croissant = 1:13)
mesure("T = 13, arret a 1402 jeux", 13L, x13, ord, N = 12000L, t_max = Inf, graine = 71300001L, arret = 1402L)
