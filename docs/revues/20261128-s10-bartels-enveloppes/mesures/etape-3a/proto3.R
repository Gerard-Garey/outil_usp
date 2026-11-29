S <- "/tmp/claude-0/-home-user-outil-usp/317afa10-50e3-534e-8c05-c635c84add03/scratchpad"
source("R/charger_moteur.R")
P <- new.env(); charger_moteur(file.path(S, "engine_proto.R"), P)
d2 <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv"); x <- d2$xt
f <- P$usp_ajuster(d2$xt, d2$yt); b <- P$usp_bootstrap(f, B = 999, seed = 20260831)
Z <- b$z_boot_regime
qc <- P$engine_enveloppe_qq(Z, 8L); sc <- P$engine_enveloppe_spread(Z, x)
qi <- P$engine_enveloppe_qq(b$z_boot, 8L); si <- P$engine_enveloppe_spread(b$z_boot, x)
cat(sprintf("QQ cond: taux sim x B_eff = %.6f ; taux ponct = %.6f ; largeur sim = %.6f ; largeur ponct = %.6f\n", qc$info$taux_global_simultane * 999, qc$info$taux_global_ponctuel, mean(qc$bandes[, 4] - qc$bandes[, 3]), mean(qc$bandes[, 2] - qc$bandes[, 1])))
cat(sprintf("QQ incond: taux sim x B_eff = %.6f ; taux ponct = %.6f ; largeur sim = %.6f ; largeur ponct = %.6f\n", qi$info$taux_global_simultane * 999, qi$info$taux_global_ponctuel, mean(qi$bandes[, 4] - qi$bandes[, 3]), mean(qi$bandes[, 2] - qi$bandes[, 1])))
cat(sprintf("Spread cond: taux sim x B_eff = %.6f ; taux ponct = %.6f | incond: %.6f ; %.6f\n", sc$taux_global_simultane * 999, sc$taux_global_ponctuel, si$taux_global_simultane * 999, si$taux_global_ponctuel))
cat("p_mc_regime rejets:", b$p_mc_regime$rejets_flux, " arret:", b$p_mc_regime$arret, "\n")
cat("z-only stats exactes sur toutes les lignes ? SW:", identical(vapply(seq_len(nrow(Z)), function(i) P$.shapiro_sur(Z[i, ])$stat, 0), unname(b$stats_boot[, "SW"])), "\n")
# compteur d'appels de usp_simuler
env <- new.env(parent = environment(P$usp_bootstrap)); n <- 0L
assign("usp_simuler", function(...) { n <<- n + 1L; get("usp_simuler", envir = environment(P$usp_bootstrap))(...) }, envir = env)
ub <- P$usp_bootstrap; environment(ub) <- env
b2 <- ub(f, B = 199, seed = 20260831)
cat("B = 199 : appels de usp_simuler", n, "= tirages", b2$p_mc_regime$tirages, " dim Zc:", dim(b2$z_boot_regime), "\n")
