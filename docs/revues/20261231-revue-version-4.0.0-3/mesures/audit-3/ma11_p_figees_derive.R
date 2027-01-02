# MA-11 (D-187) : les trois p Monte-Carlo figees par identical() resistent-elles a une derive de plateforme ?
# Smirnov : valeurs z* deplacees de 2e-6 en relatif (derive maximale relevee sous Windows : 1,8e-6 sur stats_boot).
# Merz-Wuthrich (aucun optimiseur) : statistiques deplacees de 1e-14 puis 1e-13 en relatif.
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a"); source("R/charger_moteur.R"); charger_moteur()
x <- c(100, 140, 90, 180, 120, 220, 160, 250, 200, 280, 240); y <- c(69.15, 116.91, 57.92, 134.37, 85.29, 126.85, 107.54, 191.02, 131.96, 164.97, 178.26)
f <- usp_ajuster(x, y); b <- usp_bootstrap(f, B=99); cat("Smirnov p", b$p_mc[["Smirnov"]], " dim z_boot", dim(b$z_boot), "\n")
Z <- b$z_boot; if (ncol(Z) != 11) Z <- t(Z); g <- x > median(x)
D <- function(z) .usp_smirnov_D(engine_aplatir_ex_aequo(z)[g], engine_aplatir_ex_aequo(z)[!g])
stopifnot(isTRUE(all.equal(unname(apply(Z, 1, D)), unname(b$stats_boot[,"Smirnov"]))))
ecart <- min(apply(Z, 1, function(z) { o <- order(z); s <- z[o]; h <- g[o]; min(diff(s)[h[-1] != h[-11]]) })); cat("plus petit ecart entre deux z* voisins de groupes differents, sur 99 replications :", ecart, "\n")
set.seed(1); p <- replicate(300, { ZZ <- Z * (1 + 2e-6 * runif(length(Z), -1, 1)); engine_p_mc(apply(ZZ, 1, D), D(f$z * (1 + 2e-6 * runif(11, -1, 1))), "haut")$p_mc }); print(table(p))
T0 <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1])); coin <- function(n) { t <- T0[1:n,1:n]; t[row(t)+col(t) > n+1] <- NA; t }
b7 <- mw_bootstrap(mw_ajuster(coin(7)), B=999, seed=12)
for (e in c(1e-14, 1e-13)) { p <- replicate(300, { s <- b7$stats_boot[,"CorrDev"]; engine_p_mc(s*(1+e*runif(length(s),-1,1)), b7$stats_obs$CorrDev*(1+e*runif(1,-1,1)), "deux")$p_mc }); cat("CorrDev, derive", e, ":"); print(table(p)) }
r <- run_engine(methode="reserve2", triangle=coin(6), segment=1, B=199, seed=3, date_reference="2026-12-31")
lc <- function(b) { l <- engine_p_famille(Filter(function(l) !identical(l$fonction, "engine_p_famille"), r$tests), b, MW_CATALOGUE_MC); l[[length(l)]]$args$p_mc_ext }
cat("p globale", lc(r$bootstrap), "\n")
for (e in c(1e-14, 1e-13)) { p <- replicate(100, { b <- r$bootstrap; b$stats_boot <- b$stats_boot*(1+e*runif(length(b$stats_boot),-1,1)); b$stats_obs[] <- lapply(b$stats_obs, function(v) v*(1+e*runif(1,-1,1))); lc(b) }); cat("p globale, derive", e, ":"); print(table(p)) }
