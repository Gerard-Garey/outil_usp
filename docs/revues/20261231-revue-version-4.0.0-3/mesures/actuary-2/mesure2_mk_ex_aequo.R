# Calcul exact, hors bootstrap (lot actuary-2) : Mann-Kendall avec ex aequo, ordres equiprobables.
# p de reference = loi de S sans ex aequo (limite de la p Monte-Carlo quand B croit) ;
# comparaison des Z (moteur : variance corrigee des ex aequo a l'observe seulement) ou des S.
setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
pm <- function(a, b) { r <- numeric(length(a) + length(b) - 1)
  for (i in seq_along(a)) r[i:(i + length(b) - 1)] <- r[i:(i + length(b) - 1)] + a[i] * b; r }
gf <- function(facteurs) { g <- 1; for (f in facteurs) g <- pm(g, f); g }
q <- function(k) rep(1, k)
cas <- function(T, nom, facteurs, groupes) {
  g <- gf(facteurs); M <- T * (T - 1) / 2 - sum(groupes * (groupes - 1) / 2)
  stopifnot(length(g) == M + 1, isTRUE(all.equal(sum(g), factorial(T) / prod(factorial(groupes)))))
  St <- M - 2 * (0:M); pt <- g / sum(g); d0 <- .mk_loi_exacte(T)
  tt <- sum(groupes * (groupes - 1) * (2 * groupes + 5))
  zt <- vapply(St, function(s) abs(.mk_z(s, T, tt)), 0); z0 <- vapply(d0$S, function(s) abs(.mk_z(s, T, 0)), 0)
  pz <- vapply(zt, function(z) sum(d0$prob[z0 >= z - 1e-12]), 0)
  ps <- vapply(abs(St), function(s) sum(d0$prob[abs(d0$S) >= s]), 0)
  cat(sprintf("T = %2d, %-12s : taux de p < 0,10, comparaison des Z %.4f, des S %.4f ; p < 0,05 : Z %.4f, S %.4f\n",
              T, nom, sum(pt[pz < 0.10]), sum(pt[ps < 0.10]), sum(pt[pz < 0.05]), sum(pt[ps < 0.05])))
}
cas(8L, "une paire", lapply(c(1, 3:8), q), c(2, rep(1, 6)))
cas(8L, "deux paires", c(lapply(c(1, 3, 5:8), q), list(c(1, 0, 1))), c(2, 2, rep(1, 4)))
cas(8L, "un triplet", lapply(c(1, 4:8), q), c(3, rep(1, 5)))
cas(13L, "une paire", lapply(c(1, 3:13), q), c(2, rep(1, 11)))
cas(13L, "deux paires", c(lapply(c(1, 3, 5:13), q), list(c(1, 0, 1))), c(2, 2, rep(1, 9)))
cas(13L, "un triplet", lapply(c(1, 4:13), q), c(3, rep(1, 10)))
for (T in 8:15) { d <- .mk_loi_exacte(T); ss <- sort(unique(abs(d$S)))
  p <- vapply(ss, function(s) sum(d$prob[abs(d$S) >= s]), 0)
  cat(sprintf("T = %2d sans ex aequo : taille exacte de p < 0,10 = %.5f ; de p < 0,05 = %.5f\n", T, max(p[p < 0.10]), max(p[p < 0.05]))) }
# Signalement 1 de coder-1 : chaine d'ecarts sous la tolerance, moteur (chainage) contre comptage par boule
sim <- c(9e-13, 1.8e-12, seq(1, 2, length.out = 60)); obs <- 0
boule <- (1 + sum(sim <= obs + 1e-12 * max(1, abs(obs)))) / (length(sim) + 1)
cat(sprintf("chaine 0 ; 9e-13 ; 1,8e-12, queue basse : engine_p_mc() = %.6f ; comptage par boule (fk_recalcul) = %.6f\n",
            engine_p_mc(sim, obs, "bas")$p_mc, boule))
