# Loi exacte du numerateur N = sum diff(perm)^2 par programmation dynamique
loiN <- function(T) {
  # etat : masque, dernier ; valeur : table (somme -> compte)
  Mx <- (T-1)^2*(T-1)
  st <- vector("list", 2^T * T)
  idx <- function(m, l) m * T + l
  for (l in 1:T) { v <- numeric(Mx+1); v[1] <- 1; st[[idx(bitwShiftL(1L, l-1L), l)]] <- v }
  for (m in 1:(2^T-1)) for (l in 1:T) {
    v <- st[[idx(m, l)]]; if (is.null(v)) next
    for (k in 1:T) if (bitwAnd(m, bitwShiftL(1L,k-1L)) == 0) {
      m2 <- bitwOr(m, bitwShiftL(1L,k-1L)); d <- (k-l)^2
      w <- st[[idx(m2,k)]]; if (is.null(w)) w <- numeric(Mx+1)
      w[(1+d):(Mx+1)] <- w[(1+d):(Mx+1)] + v[1:(Mx+1-d)]
      st[[idx(m2,k)]] <- w } }
  full <- 2^T-1; tot <- numeric(Mx+1)
  for (l in 1:T) tot <- tot + st[[idx(full,l)]]
  N <- which(tot>0)-1; list(N=N, cnt=tot[N+1])
}
for (T in 4:10) {
  L <- loiN(T); D <- T*(T^2-1)/12; tot <- sum(L$cnt)
  stopifnot(tot == factorial(T))
  F <- cumsum(L$cnt)/tot; G <- rev(cumsum(rev(L$cnt)))/tot
  p <- pmin(1, 2*pmin(F, G))
  ev <- sum(L$N*L$cnt)/tot/D
  vv <- sum((L$N/D)^2*L$cnt)/tot - ev^2
  vB <- 4*(T-2)*(5*T^2-2*T-9)/(5*T*(T+1)*(T-1)^2)
  cat(sprintf("T=%d D=%g distincts=%d Nmin=%d (cnt %d) Nmax=%d (cnt %d) pmin=%.4g E=%.6f Var=%.6f formule=%.6f\n",
     T, D, length(L$N), min(L$N), L$cnt[1], max(L$N), L$cnt[length(L$cnt)], min(p), ev, vv, vB))
  if (T==8) {
    ps <- sort(unique(p)); cat("p atteignables les plus petites:", signif(head(ps,8),4), "\n")
    cat("plus grande p < 0.05:", max(ps[ps<0.05]), " plus grande p < 0.10:", max(ps[ps<0.10]), " plus grande p<0.01:", max(ps[ps<0.01]), "\n")
    cat("nb de p distinctes:", length(ps), "\n")
    # taille exacte des tests a alpha: P(p < alpha)
    pr <- L$cnt/tot
    for (a in c(0.01,0.05,0.10)) cat("alpha", a, "taille exacte P(p<alpha)=", sum(pr[p<a]), "\n")
    # symetrie autour de 2 ?
    s <- L$N/D; cat("symetrie: P(RVN<=2-c) vs P(RVN>=2+c), c=1:", sum(pr[s<=1]), sum(pr[s>=3]), "\n")
    cat("Nmax cnt:", L$cnt[length(L$cnt)], " min upper tail p:", min(2*G), " min lower:", min(2*F),"\n")
    saveRDS(L, "loi8.rds")
  }
}
