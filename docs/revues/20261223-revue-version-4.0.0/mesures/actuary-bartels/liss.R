setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R", dans = NULL)
L <- m$.bartels_loi(8); pr <- L$n / L$total; Fl <- cumsum(pr); Fu <- rev(cumsum(rev(pr))); B <- 999
for (a in c(0.10, 0.05)) { k <- ceiling(a * (B + 1) / 2) - 2   # 2(1+K)/(B+1) < a  <=>  K <= k
  cat(sprintf("alpha=%.2f : taille lissee a B=999 = %.5f (K <= %d)\n", a, sum(pr * (pbinom(k, B, Fl) + pbinom(k, B, Fu))), k)) }
