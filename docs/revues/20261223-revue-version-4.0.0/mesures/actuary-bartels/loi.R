# Controle independant de la loi exacte de Bartels (relecture de fond, AB)
setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R", dans = NULL)
perms <- function(n) { if (n == 1L) return(matrix(1L, 1, 1)); p <- perms(n - 1L)
  do.call(rbind, lapply(seq_len(n), function(k) cbind(k, ifelse(p >= k, p + 1L, p)))) }
cat("T_MAX_ENUM_PERMUTATION =", m$T_MAX_ENUM_PERMUTATION, "\n")
for (T in 2:9) {
  P <- perms(T); stopifnot(nrow(P) == factorial(T), nrow(unique(P)) == factorial(T))
  N <- rowSums((P[, -1, drop = FALSE] - P[, -T, drop = FALSE])^2)
  tb <- table(N); Nv <- as.integer(names(tb)); cnt <- as.numeric(tb)
  L <- m$.bartels_loi(T)
  ok_loi <- identical(Nv, as.integer(L$N)) && identical(cnt, as.numeric(L$n)) && L$total == factorial(T)
  Fl <- cumsum(cnt); Fu <- rev(cumsum(rev(cnt)))
  pv <- pmin(1, 2 * pmin(Fl, Fu) / factorial(T))        # p bilaterale par doublement, brute
  p_perm <- pv[match(N, Nv)]
  # p du moteur sur un echantillon d'ordres (tous si T <= 7)
  idx <- if (T <= 7) seq_len(nrow(P)) else { set.seed(1); sample(nrow(P), 3000) }
  pe <- vapply(idx, function(i) m$bartels_p_exacte(as.numeric(P[i, ]) * 0.37 - 2), 0)
  sb <- vapply(idx, function(i) m$stat_bartels(as.numeric(P[i, ]) * 0.37 - 2), 0)
  D <- T * (T^2 - 1) / 12
  ok_p <- isTRUE(all.equal(pe, p_perm[idx], tolerance = 1e-14))
  ok_s <- isTRUE(all.equal(sb, N[idx] / D, tolerance = 1e-14))
  cat(sprintf("T=%d  T!=%d  atomes=%d  loi_PD==brute:%s  p_moteur==p_brute:%s  RVN==N/D:%s  Nmin=%d(x%d) Nmax=%d(x%d)  pmin_brute=%.6e  4/T!=%.6e  bartels_p_min=%.6e\n",
              T, factorial(T), length(Nv), ok_loi, ok_p, ok_s, min(Nv), cnt[1], max(Nv), cnt[length(cnt)],
              min(pv), min(1, 4 / factorial(T)), m$bartels_p_min(T)))
  for (a in c(0.10, 0.05, 0.01))
    cat(sprintf("      alpha=%.2f  P(p<a)=%.5f  P(p<=a)=%.5f  nb ordres p<a=%d\n", a,
                mean(p_perm < a), mean(p_perm <= a), sum(p_perm < a)))
  if (T == 8) {
    R <- N / D
    cat(sprintf("      T=8 : P(RVN<=1)=%.5f  P(RVN>=3)=%.5f  E[RVN]=%.6f  Var=%.6f  nb p distinctes=%d  p==1 en N=%s\n",
                mean(R <= 1), mean(R >= 3), mean(R), mean((R - mean(R))^2), length(unique(pv)),
                paste(Nv[pv >= 1], collapse = ",")))
    for (v in list(1:8, 8:1, c(4,6,2,8,1,7,3,5), c(1,8,2,7,3,6,4,5), c(2,1,4,3,6,5,8,7), c(3,4,6,7,5,1,2,8)))
      cat(sprintf("      ordre %s : N=%d  p_moteur=%.7g\n", paste(v, collapse = ""), sum(diff(v)^2), m$bartels_p_exacte(v)))
  }
}
# ex aequo, T = 10, constantes
cat("ex aequo :", m$bartels_p_exacte(c(1,2,2,4,5,6,7,8)), m$stat_bartels(c(1,2,2,4,5,6,7,8)), "\n")
cat("quasi ex aequo 1e-13 :", m$bartels_p_exacte(c(1,2,2+1e-13,4,5,6,7,8)), "\n")
cat("T=10 :", m$bartels_p_exacte(as.numeric(1:10)), m$bartels_p_min(10), "\n")
cat("constant :", m$stat_bartels(rep(3, 8)), "\n")
cat("bartels_p_min(2..4) :", sapply(2:4, m$bartels_p_min), "\n")
