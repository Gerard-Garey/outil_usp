# Q2(a) : Bartels contre suites a taille egale, reference idealisee (pi connu,
# rangs des innovations), T = 8. Tests randomises de taille exacte alpha
# (puissance = E[phi], calculee sans tirage supplementaire).
source("R/charger_moteur.R"); charger_moteur()
T <- 8L
perms <- engine_permutations(T)  # 8! x 8
pB0 <- apply(perms, 1, bartels_p_exacte)
pR0 <- apply(perms, 1, function(v) runs_p_exacte(v))
cat("atomes suites :", format(sort(unique(round(pR0, 6)))), "\n")
cat("taille nominale 0,10 : Bartels", mean(pB0 < 0.10), " suites", mean(pR0 < 0.10), "\n")
cat("taille nominale 0,05 : Bartels", mean(pB0 < 0.05), " suites", mean(pR0 < 0.05), "\n")
phi_fun <- function(p0, alpha) {
  a <- sort(unique(p0)); F <- sapply(a, function(c) mean(p0 <= c + 1e-12))
  i <- max(c(0, which(F <= alpha + 1e-12)))
  cstar <- if (i > 0) a[i] else -Inf; F0 <- if (i > 0) F[i] else 0
  cplus <- a[i + 1]; mplus <- mean(abs(p0 - cplus) < 1e-12)
  g <- (alpha - F0) / mplus
  function(p) (p <= cstar + 1e-12) + g * (abs(p - cplus) < 1e-12)
}
set.seed(48002)
R <- as.integer(commandArgs(TRUE)[1]); if (is.na(R)) R <- 20000L
alts <- list(
  N = function(e) e,
  A05 = function(e) { v <- e; for (t in 2:T) v[t] <- 0.5 * v[t-1] + sqrt(1 - 0.25) * e[t]; v },
  T2 = function(e) e + 2 * (seq_len(T) - (T + 1) / 2) / (T - 1),
  R4_2 = function(e) e + 2 * (seq_len(T) > 4))
E <- matrix(rnorm(R * T), R, T)
out <- NULL
for (nm in names(alts)) {
  X <- t(apply(E, 1, alts[[nm]]))
  pB <- apply(X, 1, bartels_p_exacte); pR <- apply(X, 1, function(v) runs_p_exacte(v))
  row <- c(B_nom10 = mean(pB < 0.10), R_nom10 = mean(pR < 0.10),
           B_rand10 = mean(phi_fun(pB0, 0.10)(pB)), R_rand10 = mean(phi_fun(pR0, 0.10)(pR)),
           B_rand0571 = mean(phi_fun(pB0, 4/70)(pB)), R_nom0571 = mean(pR <= 4/70 + 1e-12),
           B_rand05 = mean(phi_fun(pB0, 0.05)(pB)), R_rand05 = mean(phi_fun(pR0, 0.05)(pR)))
  out <- rbind(out, row); rownames(out)[nrow(out)] <- nm
}
print(round(out, 4))
cat("R =", R, "; demi-largeur IC95 max ~", round(1.96 * sqrt(0.25 / R), 4), "\n")
