# MA-5 : statistique Alpha (echelle non unitaire) sous la tolerance absolue 1e-12 de #712
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
T0 <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1])); n <- 8
f <- vapply(1:7, function(j) sum(T0[1:(8-j), j+1])/sum(T0[1:(8-j), j]), 0)
resserre <- function(s) { t <- T0; for (j in 1:7) for (i in 1:(8-j)) t[i,j+1] <- t[i,j]*(f[j] + s*(T0[i,j+1]/T0[i,j]-f[j])); t }
exact <- function(sim, o) { s <- sim[is.finite(sim)]; (1+sum(s>=o))/(length(s)+1) }
for (s in c(1, 1e-1, 1e-2, 1e-3, 1e-4, 1e-5, 1e-6)) {
  b <- mw_bootstrap(mw_ajuster(resserre(s)), B=999, seed=20260831)
  A <- b$stats_boot[,"Alpha"]
  cat(sprintf("dispersion x %g : Alpha obs %.3g, etendue simulee %.3g, p_mc %.4f, comptage exact %.4f, motif %s\n", s, b$stats_obs$Alpha, diff(range(A, na.rm=TRUE)), b$p_mc[["Alpha"]], exact(A, b$stats_obs$Alpha), b$motif_mc[["Alpha"]]))
  autres <- setdiff(colnames(b$stats_boot), "Alpha")
}
