L <- readRDS("loi8.rds"); T <- 8; D <- T*(T^2-1)/12; tot <- sum(L$cnt)
F <- cumsum(L$cnt)/tot; G <- rev(cumsum(rev(L$cnt)))/tot
pex <- pmin(1, 2*pmin(F,G)); s <- L$N/D
sd <- sqrt(4*(T-2)*(5*T^2-2*T-9)/(5*T*(T+1)*(T-1)^2))
pn <- pmin(1, 2*pnorm(-abs(s-2)/sd))
i <- which(pex < 0.2)
print(round(cbind(RVN=s, p_exacte=pex, p_normale=pn)[i,][order(pex[i]),][1:25,],5))
cat("nb valeurs ou (pex<0.10) != (pn<0.10):", sum((pex<0.10)!=(pn<0.10)), " ; prob:", sum(L$cnt[(pex<0.10)!=(pn<0.10)])/tot, "\n")
cat("taille normale a 0.10:", sum(L$cnt[pn<0.10])/tot, " a 0.05:", sum(L$cnt[pn<0.05])/tot, "\n")
# p unilaterale gauche minimale
cat("p unilaterale gauche min:", min(F), " ; queue gauche P(RVN<=1):", sum(L$cnt[s<=1])/tot, "\n")
