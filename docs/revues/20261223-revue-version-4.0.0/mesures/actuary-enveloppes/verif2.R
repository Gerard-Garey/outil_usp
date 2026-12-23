OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT)
ess <- function(lib, e) { r <- tryCatch(e, error = function(c) paste("ERREUR:", conditionMessage(c))); cat(lib, ":", paste(format(r, digits = 4), collapse = " "), "\n") }
ordres <- function(zb) t(apply(zb[apply(is.finite(zb), 1L, all), , drop = FALSE], 1L, sort))
for (cas in c("premium", "premium_interieur")) {
  cat("=====", cas, "=====\n")
  ref <- readRDS(OT$chemin_reference(cas)); x <- ref$donnees$xt; y <- ref$donnees$yt
  inf <- ref$plots_data$influence
  ess("max levier / annee", c(max(inf$levier), inf$t[which.max(inf$levier)], sum(inf$fort_levier)))
  ess("max Cook / annee / nb > 4/T", c(max(inf$cook), inf$t[which.max(inf$cook)], sum(inf$influent)))
  z <- inf$z; ess("Grubbs z", OT$test_grubbs(z)$stat); ess("Grubbs ln r", OT$test_grubbs(log(y / x))$stat)
  ess("ecart sigma jackknife (min, annee)", c(min(inf$ecart_sigma), inf$t[which.min(inf$ecart_sigma)], max(abs(inf$ecart_sigma))))
  ess("LR borne0 (lr, p_mc, p_as)", unlist(ref$lr_delta$borne0[c("lr", "p_mc", "p_asymptotique")]))
  ess("LR borne1 (lr, p_mc, p_as)", unlist(ref$lr_delta$borne1[c("lr", "p_mc", "p_asymptotique")]))
  ess("noms lr_delta$borne0", names(ref$lr_delta$borne0))
  sb <- ref$bootstrap$sigma_boot; s <- ref$ajustement$sigma
  ess("biais moyen boot (1 - mean/sigma), z0", c(1 - mean(sb) / s, qnorm(mean(sb < s))))
  ess("ic percentile", ref$ic_bootstrap); ess("ic basic log", unlist(ref$ic_bootstrap_basic_log))
  ess("rapport largeurs basic log / percentile", diff(range(unlist(ref$ic_bootstrap_basic_log)[1:2])) / diff(range(ref$ic_bootstrap)))
  ess("L_est", diff(quantile(sb, c(.05, .95), type = 7)) / s)
  Z <- ref$bootstrap$z_boot; S <- ordres(Z); e <- OT$engine_enveloppe_qq(Z, 8L)
  ess("QQ incond : largeur ponct (min,max), sim (min,max), taux sim, taux ponct",
      c(range(e$bandes[, "haut"] - e$bandes[, "bas"]), range(e$bandes[, "sim_haut"] - e$bandes[, "sim_bas"]),
        e$info$taux_global_simultane, e$info$taux_global_ponctuel))
  zs <- sort(z); ess("resid. obs hors ponct / hors sim", c(sum(zs < e$bandes[, "bas"] | zs > e$bandes[, "haut"]),
                                                          sum(zs < e$bandes[, "sim_bas"] | zs > e$bandes[, "sim_haut"])))
  L <- t(apply(Z[apply(is.finite(Z), 1L, all), , drop = FALSE], 1L, function(v) stats::lowess(x, sqrt(abs(v)), f = 2/3, iter = 3L)$y))
  amp <- apply(L, 1, function(l) diff(range(l))); ext <- abs(L[, ncol(L)] - L[, 1])
  obs <- stats::lowess(x, sqrt(abs(z)), f = 2/3, iter = 3L)$y
  ess("spread : part ecart extremites > 0.3, amplitude mediane, q90, amplitude obs", c(mean(ext > 0.3), median(amp), quantile(amp, .9), diff(range(obs))))
  sp <- ref$plots_data$spread_enveloppe
  ess("spread incond : k, taux sim*999, taux ponct, larg ponct (min,max), larg sim (min,max)",
      c(sp$k, sp$taux_global_simultane * 999, sp$taux_global_ponctuel, range(sp$bandes$haut - sp$bandes$bas), range(sp$bandes$sim_haut - sp$bandes$sim_bas)))
  if (!is.null(ref$bootstrap$z_boot_regime)) {
    Zc <- ref$bootstrap$z_boot_regime
    Lc <- t(apply(Zc, 1L, function(v) stats::lowess(x, sqrt(abs(v)), f = 2/3, iter = 3L)$y))
    ess("rang de la courbe obs en x max : loi cond (999), loi incond", c(mean(Lc[, ncol(Lc)] <= obs[length(obs)]), mean(L[, ncol(L)] <= obs[length(obs)])))
    ec <- ref$plots_data$enveloppes_regime
    ess("taux ponct cond QQ, spread", c(ec$qq$taux_global_ponctuel, ec$spread$taux_global_ponctuel))
    ess("part des tirages V1 interieurs", mean(vapply(ref$bootstrap$delta_boot, function(d) !OT$usp_regime(d, x)$delta_au_bord, logical(1))))
  }
}
