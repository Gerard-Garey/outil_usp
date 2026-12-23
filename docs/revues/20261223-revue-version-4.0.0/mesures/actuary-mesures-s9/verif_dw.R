# Verification independante des limites de Durbin-Watson (D-16, D-36) -- hors depot
source("/home/user/outil_usp/R/charger_moteur.R"); m <- charger_moteur("/home/user/outil_usp/R/engine.R")
env <- environment(m$run_engine)
dw_p_exacte <- get("dw_p_exacte", env); dw_puissance_ar1 <- get("dw_puissance_ar1", env); stat_dw <- get("stat_dw", env)
options(digits = 10)
cat("== 1. DW(v_T) et p_v par le moteur\n")
for (T in c(4,5,6,7,8)) { v <- (-1)^(1:T); cat(T, stat_dw(v), if (T %% 2 == 0) 4*(T-1)/T else 4*T/(T+1), dw_p_exacte(v), "\n") }
cat("== 2. p_v independante : valeurs propres analytiques + Rao-Blackwell (aucun appel a Imhof du moteur)\n")
pv_rb <- function(T, N, seed) {
  set.seed(seed)
  lam <- 2 - 2*cos(pi*(1:(T-1))/T)            # valeurs propres analytiques de MAM
  d <- if (T %% 2 == 0) 4*(T-1)/T else 4*T/(T+1)
  a <- lam - d; pos <- which(a > 0); neg <- which(a < 0)
  stopifnot(length(pos) == 1)                  # une seule valeur propre au-dessus de d*
  X <- as.vector(matrix(rnorm(N*length(neg))^2, N) %*% abs(a[neg]))
  g <- 2*pnorm(-sqrt(X/a[pos]))                # P(a_pos xi^2 > X | X)
  c(p_sup = mean(g), et = sd(g)/sqrt(N), p_bilat = 2*mean(g), et_bilat = 2*sd(g)/sqrt(N))
}
print(rbind(T4 = pv_rb(4, 4e6, 1), T5 = pv_rb(5, 2e7, 2)))
r5 <- pv_rb(5, 2e7, 3); cat("T=5 (2e graine) p_bilat =", r5["p_bilat"], "+/-", r5["et_bilat"], " ; marge a 0,05 :", r5["p_bilat"] - 0.05, " soit", (r5["p_bilat"]-0.05)/r5["et_bilat"], "ET\n")
lam8 <- 2 - 2*cos(pi*(1:7)/8); cat("T=8 : nb valeurs propres > 3,5 :", sum(lam8 > 3.5), "\n")
cat("== 3. Simulation brute T=8 de p_v (P0(DW >= 3,5))\n")
set.seed(4); N <- 4e6; Z <- matrix(rnorm(N*8), N); Zc <- Z - rowMeans(Z)
dw <- rowSums((Zc[,-1]-Zc[,-8])^2)/rowSums(Zc^2); k <- sum(dw >= 3.5)
cat("2*P0(DW>=3.5) =", 2*k/N, "+/-", 2*sqrt(k/N*(1-k/N)/N), "\n")
qs <- quantile(dw, c(0.05, 0.95)); cat("quantiles simules 5% / 95% a T=8 :", qs, "\n")
cat("== 4. L+ a T=8, alpha=0,10 : marche aleatoire, points critiques simules independamment\n")
set.seed(5); E <- matrix(rnorm(N*8), N); W <- t(apply(E, 1, cumsum)); Wc <- W - rowMeans(W)
dww <- rowSums((Wc[,-1]-Wc[,-8])^2)/rowSums(Wc^2)
lp <- mean(dww < qs[1] | dww > qs[2]); cat("L+ simule =", lp, "+/-", sqrt(lp*(1-lp)/N), " ; moteur a 1-1e-10 :", dw_puissance_ar1(8, 1-1e-10, 0.10), "\n")
cat("== 5. Moteur : T=4 alpha=0,10 ; T=5 alpha=0,05 ; T=8\n")
g <- c(-0.95,-0.98,-0.99,-0.999,-0.9999,-0.99999,-1+1e-6)
print(rbind(rho = g, T4_a10 = sapply(g, function(r) dw_puissance_ar1(4, r, 0.10)), T5_a05 = sapply(g, function(r) dw_puissance_ar1(5, r, 0.05)),
            T5_a10 = sapply(g, function(r) dw_puissance_ar1(5, r, 0.10)), T8_a10 = sapply(g, function(r) dw_puissance_ar1(8, r, 0.10))))
for (a in c(0.10, 0.05)) { e <- c(1e-4,1e-5,1e-6); cat("T=8 alpha", a, "coef deficit/(1-|rho|)^.5 :", sapply(e, function(x) (1-dw_puissance_ar1(8, -1+x, a))/sqrt(x)), "\n") }
cat("== 6. Simulation directe a la garde, T=5, alpha=0,05 (recursion AR(1), independante de Sigma^(1/2))\n")
set.seed(6); N <- 2e6; rho <- -1+1e-6; z <- matrix(0, N, 5); z[,1] <- rnorm(N); for (t in 2:5) z[,t] <- rho*z[,t-1] + sqrt(1-rho^2)*rnorm(N)
zc <- z - rowMeans(z); d5 <- rowSums((zc[,-1]-zc[,-5])^2)/rowSums(zc^2)
Z0 <- matrix(rnorm(4e6*5), 4e6); Z0c <- Z0 - rowMeans(Z0); d0 <- rowSums((Z0c[,-1]-Z0c[,-5])^2)/rowSums(Z0c^2); q <- quantile(d0, c(0.025, 0.975))
cat("quantiles nuls 2,5% / 97,5% a T=5 :", q, " ; d* = 10/3 ; taux de rejet a la garde :", mean(d5 < q[1] | d5 > q[2]), " ; mediane DW a la garde :", median(d5), "\n")
