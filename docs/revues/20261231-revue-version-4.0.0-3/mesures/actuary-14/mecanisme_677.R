# Mecanisme de l'ecart entre les mesures du 26/12/2026 et du 01/01/2027 (#677) : replication b = 96 de J1.
# Usage : Rscript mecanisme_677.R <clone du depot au moteur de la tete>
Sys.setlocale("LC_ALL", "C.UTF-8"); setwd(commandArgs(TRUE)[1])
source("R/charger_moteur.R"); charger_moteur()
cat("moteur", tools::md5sum("R/engine.R"), "\n")
d <- read.csv2("tests/donnees/donnees_ln.csv"); if (ncol(d) < 2) d <- read.csv("tests/donnees/donnees_ln.csv")
names(d) <- tolower(names(d)); xJ1 <- d[[grep("x", names(d))[1]]]; yJ1 <- d[[grep("y", names(d))[1]]]
l <- parse("tests/unitaires/test_controles_numeriques.R"); l2 <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) && as.character(e[[2]])[1] %in% c("xi","yi"), as.list(l)); for (e in l2) eval(e)
plans <- list(J1 = list(xJ1, yJ1), J2 = list(xi, yi))
for (J in names(plans)) {
  x <- plans[[J]][[1]]; f0 <- usp_ajuster(x, plans[[J]][[2]])
  Y <- engine_sous_graine(20260927, t(vapply(1:2000, function(b) usp_simuler(f0), numeric(8))))
  # jeux a ex aequo (z ou ratios) : conditions de #713
  n_ex <- 0L; ecart_min <- Inf
  for (b in 1:2000) { z <- sort(log(Y[b, ] / x)); ecart_min <- min(ecart_min, diff(z)); n_ex <- n_ex + (min(diff(z)) <= 1e-12) }
  cat(J, ": delta0 =", f0$delta, "; jeux a ratios ex aequo a 1e-12 :", n_ex, "sur 2000 ; plus petit ecart de ln(y/x) :", ecart_min, "\n")
  f <- usp_ajuster(x, Y[96, ]); cat("  b = 96 : delta* =", f$delta, "\n")
  bt <- usp_bootstrap(f, B = 999, seed = 20260831 + 96)
  S <- bt$stats_boot; o <- vapply(bt$stats_obs, function(v) if (is.null(v)) NA_real_ else as.numeric(v)[1], 1)
  y96 <- engine_sous_graine(20260927, { for (k in 1:95) usp_simuler(f); usp_simuler(f) })
  cat("  ecart max entre ln(y**_96/x) centre-reduit et ln(y*_96/x) centre-reduit :",
      max(abs(scale(log(y96 / x)) - scale(log(Y[96, ] / x)))), "\n")
  if (J == "J1") {
    q <- vapply(USP_CATALOGUE_MC[colnames(S)], function(e) e$queue, "")
    t <- data.frame(queue = q, obs = o[colnames(S)], diff_96 = S[96, ] - o[colnames(S)],
      exact = vapply(colnames(S), function(s) { v <- S[, s]; v <- v[is.finite(v)]; h <- 1 + sum(v >= o[s]); b <- 1 + sum(v <= o[s])
        if (!is.finite(o[s])) NA else switch(q[s], haut = h, bas = b, deux = 2 * min(h, b)) / (length(v) + 1) }, 1),
      tolerant = vapply(colnames(S), function(s) engine_p_mc(S[, s], o[s], q[s])$p_mc, 1),
      autres_a_1e12 = vapply(colnames(S), function(s) sum(abs(S[-96, s] - o[s]) <= 1e-12 * pmax(1, abs(o[s]), abs(S[-96, s])), na.rm = TRUE), 1),
      autres_au_bit = vapply(colnames(S), function(s) sum(S[-96, s] == o[s], na.rm = TRUE), 1))
    t$change <- ifelse(t$exact != t$tolerant, "<<", ""); print(t, digits = 6)
  } else { dd <- abs(S - rep(o[colnames(S)], each = nrow(S))); cat("  simulations proches sans etre egales (1e-12) :", sum(dd <= 1e-12 & dd > 0, na.rm = TRUE), "\n") }
}
