# MA-4 : egalites a l'observe, comptage exact / tolerant / 1e-9 / 1e-7, toutes statistiques, references et coins du triangle
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
analyse <- function(nom, b, cat_mc, verbeux = FALSE) {
  S <- b$stats_boot; n <- 0
  for (k in colnames(S)) {
    o <- b$stats_obs[[k]]; s <- S[, k]; s <- s[is.finite(s)]
    if (!is.finite(o) || !length(s)) next
    e <- max(1, abs(o)); d <- s - o
    c0 <- sum(d == 0); c12 <- sum(abs(d) <= 1e-12 * e); c9 <- sum(abs(d) <= 1e-9 * e); c7 <- sum(abs(d) <= 1e-7 * e)
    u <- sort(unique(s)); g <- diff(u) / pmax(1, abs(u[-1])); fus <- sum(g <= 1e-12); proches <- sum(g > 1e-12 & g <= 1e-9)
    if (c12 != c9 || proches > 0 || (c0 != c12) || (verbeux && fus)) { n <- n + 1
      cat(sprintf("  %-22s %-12s obs %.6g : egales exact %d, 1e-12 %d, 1e-9 %d, 1e-7 %d ; ecarts entre simulees <=1e-12 : %d, ]1e-12;1e-9] : %d ; etendue %.3g a %.3g\n", nom, k, o, c0, c12, c9, c7, fus, proches, u[1], u[length(u)])) }
  }
  cat(sprintf("%s : %d statistique(s) relevee(s) sur %d\n", nom, n, ncol(S)))
}
for (f in list.files("tests/reference", "rds$", full.names=TRUE)) { r <- readRDS(f); analyse(sub(".rds","",basename(f)), r$bootstrap, if (grepl("reserve2", f)) MW_CATALOGUE_MC else USP_CATALOGUE_MC) }
T0 <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1])); TV <- unname(as.matrix(read.csv("tests/donnees/triangle_mw_volatil.csv")[-1]))
for (nm in c("mw","volatil")) for (n in 5:7) { t <- (if (nm=="mw") T0 else TV)[1:n,1:n]; t[row(t)+col(t) > n+1] <- NA
  a <- mw_ajuster(t); for (g in c(3, 12)) analyse(sprintf("%s %dx%d g%d", nm, n, n, g), mw_bootstrap(a, B=999, seed=g), MW_CATALOGUE_MC) }
x <- c(50,80,120,200,300,150,90,60,240,110,70,180,100,130,95); set.seed(1)
for (n in c(9,11,12,13,15)) { y <- x[1:n]*exp(rnorm(n, -0.4, 0.1)); analyse(sprintf("ln T=%d", n), usp_bootstrap(usp_ajuster(x[1:n], y), B=999, progres=FALSE), USP_CATALOGUE_MC) }
