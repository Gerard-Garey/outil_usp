setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R", dans = NULL)
L <- m$.bartels_loi(8); Fl <- cumsum(L$n); Fu <- rev(cumsum(rev(L$n))); pv <- pmin(1, 2 * pmin(Fl, Fu) / L$total)
set.seed(987654321); R <- 400000L
E <- matrix(rnorm(R * 8), R, 8, byrow = TRUE); Rk <- t(apply(E, 1, rank))
N <- rowSums((Rk[, -1] - Rk[, -8])^2); p <- pv[match(N, L$N)]
for (a in c(0.10, 0.05)) { k <- sum(p < a); ic <- binom.test(k, R)$conf.int
  cat(sprintf("temoin R = %d, alpha = %.2f : %d rejets, taux %.5f [%.5f ; %.5f]\n", R, a, k, k / R, ic[1], ic[2])) }
# memes graines que selection.R : temoin par scenario (pid sur toutes les replications)
for (i in 1:4) { set.seed(20261223 + i); E <- matrix(rnorm(12000 * 8), 12000, 8, byrow = TRUE)
  N <- apply(E, 1, function(e) sum(diff(rank(e))^2)); p <- pv[match(N, L$N)]
  cat(sprintf("graine %d : %d / 12000 a 0,10 ; %d a 0,05\n", 20261223 + i, sum(p < 0.10), sum(p < 0.05))) }
