# Q2(b) : effet de selection par le regime (delta** au bord 1, pi estime
# constant) sur la taille de la p EXACTE attribuee (Bartels, DW, suites),
# sous le modele ajuste, sans bootstrap (un reajustement par replication).
source("R/charger_moteur.R"); charger_moteur()
args <- commandArgs(TRUE); fichier <- args[1]; R <- as.integer(args[2])
d <- utils::read.csv(fichier)
fit <- usp_ajuster(d$xt, d$yt)
cat(fichier, ": delta =", fit$delta, " gamma =", fit$gamma, " T =", fit$T, "\n")
res <- engine_sous_graine(48003, {
  t(vapply(seq_len(R), function(b) {
    yb <- usp_simuler(fit)
    f <- try(usp_ajuster_rapide(fit$x, yb, fit$delta, fit$gamma), silent = TRUE)
    if (inherits(f, "try-error")) return(rep(NA_real_, 6))
    reg <- usp_regime(f$delta, fit$x)
    c(pc = as.numeric(reg$pi_constant), pce = as.numeric(isTRUE(reg$pi_constant_exact)),
      pB = bartels_p_exacte(f$z), pD = dw_p_exacte(f$z), pR = runs_p_exacte(f$z), pBe = bartels_p_exacte((log(yb) - (log(fit$beta * fit$x) - 1 / (2 * fit$pi))) * sqrt(fit$pi)))
  }, numeric(6)))
})
colnames(res) <- c("pc", "pce", "pB", "pD", "pR", "pBe")
res <- res[stats::complete.cases(res[, 1:2]), , drop = FALSE]
cat("replications retenues :", nrow(res), " ; part pi constant (bande) :", mean(res[, "pc"] == 1),
    " ; exact :", mean(res[, "pce"] == 1), "\n")
ic <- function(k, n) sprintf("%.4f [%.4f ; %.4f] (n = %d)", k / n, stats::binom.test(k, n)$conf.int[1],
                             stats::binom.test(k, n)$conf.int[2], n)
for (sub in c("tous", "pi_constant", "autre")) {
  s <- switch(sub, tous = rep(TRUE, nrow(res)), pi_constant = res[, "pc"] == 1, autre = res[, "pc"] == 0)
  if (!any(s)) next
  for (a in c(0.10, 0.05)) for (k in c("pB", "pD", "pR", "pBe")) {
    v <- res[s, k]; v <- v[is.finite(v)]
    cat(sprintf("%-11s alpha=%.2f %s : %s\n", sub, a, k, ic(sum(v < a), length(v))))
  }
}
cat("tailles exactes : Bartels 0,0961 / 0,0470 ; suites 0,0571 / 0 ; DW 0,10 / 0,05 (Imhof, normalite)\n")
