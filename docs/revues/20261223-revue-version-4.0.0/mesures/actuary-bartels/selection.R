# Relecture de fond (AB) : niveau de la p "exacte" de Bartels du moteur, a T = 8,
# conditionnellement a l'evenement qui la fait attribuer (pi estime constant,
# delta estime au bord 1), sous H0 du modele reglementaire. Hors depot, hors tests/.
setwd("/home/user/outil_usp")
suppressMessages(library(parallel))
source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R", dans = NULL)
d <- read.csv("tests/donnees/donnees_ln.csv")
l <- readLines("tests/unitaires/test_controles_numeriques.R"); e <- new.env()
for (v in c("xi", "yi")) eval(parse(text = grep(sprintf("^%s <- c\\(", v), l, value = TRUE)), envir = e)
f1 <- m$usp_ajuster(d$xt, d$yt); f2 <- m$usp_ajuster(e$xi, e$yi)
pi_de <- function(delta, gamma, x) 1 / log(1 + ((1 - delta) * mean(x) / x + delta) * exp(2 * gamma))
stopifnot(isTRUE(all.equal(pi_de(f1$delta, f1$gamma, f1$x), f1$pi, tolerance = 1e-8)),
          isTRUE(all.equal(pi_de(f2$delta, f2$gamma, f2$x), f2$pi, tolerance = 1e-8)))
R <- as.integer(Sys.getenv("AB_R", "12000"))
SC <- list(
  S1 = list(lib = "J1 (volumes 102-132), generateur = modele ajuste, delta = 1 (pi vrai constant)", x = f1$x, beta = f1$beta, pi = f1$pi),
  S2 = list(lib = "J2 (volumes 50-300), generateur = modele ajuste, delta = 0,664 (pi vrai variable)", x = f2$x, beta = f2$beta, pi = f2$pi),
  S3 = list(lib = "J2, volumes et gamma de J2, delta vrai = 1 (pi vrai constant)", x = f2$x, beta = f2$beta, pi = pi_de(1, f2$gamma, f2$x)),
  S4 = list(lib = "J2, volumes et gamma de J2, delta vrai = 0 (pi vrai tres variable)", x = f2$x, beta = f2$beta, pi = pi_de(0, f2$gamma, f2$x)))
une <- function(sc, eps) {
  y <- exp(log(sc$beta * sc$x) - 1 / (2 * sc$pi) + eps / sqrt(sc$pi))
  f <- tryCatch(m$usp_ajuster(sc$x, y), error = function(c) NULL)
  if (is.null(f)) return(c(ok = 0, pic = NA, delta = NA, p = NA, pid = m$bartels_p_exacte(eps), prr = NA))
  rg <- m$usp_regime(f$delta, f$x)
  c(ok = 1, pic = as.numeric(isTRUE(rg$pi_constant)), delta = f$delta,
    p = m$bartels_p_exacte(f$z),            # p que le moteur attribue si pi estime constant
    pid = m$bartels_p_exacte(eps),          # p ideale : rangs des innovations
    prr = m$bartels_p_exacte(y / sc$x))     # p sur les rangs des ratios bruts
}
cp <- function(k, n) stats::binom.test(k, n)$conf.int
for (i in seq_along(SC)) {
  sc <- SC[[i]]; set.seed(20261223 + i); E <- matrix(rnorm(R * 8), R, 8, byrow = TRUE)
  t0 <- Sys.time()
  M <- do.call(rbind, mclapply(seq_len(R), function(b) une(sc, E[b, ]), mc.cores = 4, mc.preschedule = TRUE))
  ok <- M[, "ok"] == 1; b1 <- ok & M[, "pic"] == 1
  cat(sprintf("\n== %s : %s\n   R = %d, echecs d'ajustement = %d, pi estime constant = %d (%.3f), delta estime <= 1e-6 : %d, duree %.0f s\n",
              names(SC)[i], sc$lib, R, sum(!ok), sum(b1), mean(b1), sum(ok & M[, "delta"] <= 1e-6), as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  cat(sprintf("   identite rangs(z) = rangs(ratios) sur pi estime constant : p == prr sur %d / %d\n", sum(M[b1, "p"] == M[b1, "prr"]), sum(b1)))
  cat(sprintf("   identite p == pid (rangs des innovations) sur pi estime constant : %d / %d\n", sum(M[b1, "p"] == M[b1, "pid"]), sum(b1)))
  for (a in c(0.10, 0.05)) {
    ex <- if (a == 0.10) 3876 / 40320 else 1896 / 40320
    k <- sum(M[b1, "p"] < a); n <- sum(b1); ic <- cp(k, n)
    k0 <- sum(M[, "pid"] < a); ic0 <- cp(k0, R)
    kc <- sum(M[ok & !b1, "pid"] < a); nc <- sum(ok & !b1)
    cat(sprintf("   alpha = %.2f (taille exacte %.5f) : p du moteur sachant pi estime constant %d / %d = %.4f [%.4f ; %.4f], binomial contre taille exacte p = %.4g\n",
                a, ex, k, n, k / n, ic[1], ic[2], stats::binom.test(k, n, ex)$p.value))
    cat(sprintf("        temoin, p ideale sur toutes les replications : %d / %d = %.4f [%.4f ; %.4f] ; p ideale hors pi estime constant : %d / %d = %.4f ; sur pi estime constant : %d / %d = %.4f\n",
                k0, R, k0 / R, ic0[1], ic0[2], kc, nc, kc / nc, sum(M[b1, "pid"] < a), n, mean(M[b1, "pid"] < a)))
  }
  saveRDS(M, sprintf("/tmp/claude-0/s/684373063455/scratchpad/ab/selection-%s.rds", names(SC)[i]))
}
