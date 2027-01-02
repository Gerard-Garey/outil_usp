# Mesure du relecteur (hors depot) : identite carre 8 x 8 / trapeze 8 x 7 a tirages
# alignes, sur des triangles simules a faible r = s2_regle / s2_dir (premier quartile
# du plan de #612 : r <= 0,0287), moteur courant. Outils tz_avec / tz_reduction repris
# tels quels de tests/unitaires/test_merz_wuthrich_trapeze.R (lignes 731-775).
args <- commandArgs(TRUE); racine <- args[1]; outils <- args[2]
setwd(racine)
source("R/charger_moteur.R"); charger_moteur()
cat("md5 R/engine.R :", unname(tools::md5sum("R/engine.R")), "\n")
source(outils)
df <- utils::read.csv("tests/donnees/triangle_mw.csv")
m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; m <- unname(m)
a0 <- mw_ajuster(m); I <- a0$I; J <- a0$J
simuler <- function() {
  tri <- matrix(NA_real_, I + 1, J + 1); tri[, 1] <- m[, 1]
  for (j in 0:(J - 1)) { idx <- 0:(I - j - 1); C <- tri[idx + 1, j + 1]
    tri[idx + 1, j + 2] <- C * a0$f[j + 1] + rnorm(length(idx)) * sqrt(a0$sigma2[j + 1]) * sqrt(C) }
  tri
}
set.seed(31122026)
t0 <- proc.time()[["elapsed"]]; n_tires <- 0L; res <- list()
while (proc.time()[["elapsed"]] - t0 < 80 && length(res) < 40L) {
  tri <- simuler(); n_tires <- n_tires + 1L
  if (any(!is.finite(tri[row(tri) + col(tri) - 2L <= I]) | tri[row(tri) + col(tri) - 2L <= I] <= 0)) next
  at <- tryCatch(mw_ajuster(tri[, 1:J, drop = FALSE]), error = function(e) NULL)
  if (is.null(at)) next
  r <- at$sigma2[at$J] / at$sigma2_Jm1_direct
  if (!is.finite(r) || r > 0.0287) next
  x <- tryCatch(tz_reduction(tri), error = function(e) conditionMessage(e))
  if (is.character(x)) { res[[length(res) + 1L]] <- list(r = r, err = x); next }
  res[[length(res) + 1L]] <- list(r = r, ok = x$ok, ret = c(x$b$cumuls_retires, x$bt$cumuls_retires),
    obs = identical(x$b$stats_obs, x$bt$stats_obs), boot = identical(x$b$stats_boot, x$bt$stats_boot),
    pmc = identical(x$b$p_mc, x$bt$p_mc))
}
cat("triangles tires :", n_tires, " ; retenus (r <= 0,0287) :", length(res), " ; duree :",
    round(proc.time()[["elapsed"]] - t0, 1), "s\n")
err <- vapply(res, function(z) !is.null(z$err), logical(1))
cat("erreurs :", sum(err), "\n"); if (any(err)) print(unique(vapply(res[err], function(z) z$err, "")))
ok <- res[!err]
cat("r : min", signif(min(vapply(ok, function(z) z$r, 0)), 3), " max", signif(max(vapply(ok, function(z) z$r, 0)), 3), "\n")
cat("garde et substitution tenues :", sum(vapply(ok, function(z) all(z$ok[c("garde", "seam")]), logical(1))), "/", length(ok), "\n")
cat("triangle retire (carre, trapeze) :", sum(vapply(ok, function(z) any(z$ret), logical(1))), "/", length(ok), "\n")
cat("13 statistiques observees identical() :", sum(vapply(ok, function(z) z$obs, logical(1))), "/", length(ok), "\n")
cat("13 statistiques x 99 replications identical() :", sum(vapply(ok, function(z) z$boot, logical(1))), "/", length(ok), "\n")
cat("13 p_mc identical() :", sum(vapply(ok, function(z) z$pmc, logical(1))), "/", length(ok), "\n")
