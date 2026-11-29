setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
E <- environment(run_engine)
stat_bartels <- function(z) { za <- E$engine_aplatir_ex_aequo(z); r <- rank(za); d <- sum((r - mean(r))^2)
  if (!(d > 0)) return(NA_real_); sum(diff(r)^2) / d }
L <- readRDS("/tmp/claude-0/-home-user-outil-usp/317afa10-50e3-534e-8c05-c635c84add03/scratchpad/loi8.rds"); tot <- sum(L$cnt)
cat0 <- E$USP_CATALOGUE_MC
cat1 <- c(cat0, list(Bartels = E$.mc_entree(function(e) stat_bartels(e$z), "deux")))
for (f in c("donnees_ln.csv", "donnees_ln_interieur.csv")) {
  d <- read.csv(file.path("tests/donnees", f)); fit <- E$usp_ajuster(d$xt, d$yt)
  assign("USP_CATALOGUE_MC", cat0, envir = E)
  t0 <- system.time(b0 <- E$usp_bootstrap(fit))[3]
  assign("USP_CATALOGUE_MC", cat1, envir = E)
  t1 <- system.time(b1 <- E$usp_bootstrap(fit))[3]
  assign("USP_CATALOGUE_MC", cat0, envir = E)
  old <- colnames(b0$stats_boot)
  ok <- c(stats_boot = identical(b0$stats_boot, b1$stats_boot[, old, drop = FALSE]),
          z_boot = identical(b0$z_boot, b1$z_boot), regime = identical(b0$p_mc_regime, b1$p_mc_regime),
          p_mc = identical(b0$p_mc, b1$p_mc[old]), B_eff = identical(b0$B_effectif, b1$B_effectif[old]),
          sigma = identical(b0$sigma_boot, b1$sigma_boot))
  zb <- fit$z; rk <- rank(zb); N <- sum(diff(rk)^2)
  pex <- min(1, 2*min(sum(L$cnt[L$N<=N]), sum(L$cnt[L$N>=N]))/tot)
  cat(f, ": delta =", round(fit$delta,4), "variante", b1$p_mc_regime$variante, "retenus", b1$p_mc_regime$retenus,
      "\n  invariance:", paste(names(ok), ok, collapse=" ; "), "\n  ncol old/new:", length(old), ncol(b1$stats_boot),
      "; NA Bartels dans stats_boot:", sum(!is.finite(b1$stats_boot[, "Bartels"])), "sur", nrow(b1$stats_boot),
      "\n  RVN obs =", round(b1$stats_obs$Bartels, 5), "; p_exacte (si pi constant) =", signif(pex,4),
      "; p_mc =", signif(b1$p_mc[["Bartels"]],4), "err", signif(b1$err_mc[["Bartels"]],3),
      "\n  temps", t0, t1, "\n")
}
