setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
E <- environment(run_engine)
boot_zcond <- function(fit, B = 999, seed = 20260831) {
  graine_flux <- usp_graine_flux_regime(seed)
  noms <- names(USP_CATALOGUE_MC)
  zb <- matrix(NA_real_, B, length(fit$x)); del <- rep(NA_real_, B); ret <- rep(FALSE, B)
  sim <- matrix(NA_real_, B, length(noms))
  engine_sous_graine(seed, for (b in seq_len(B)) {
    yb <- usp_simuler(fit)
    f <- try(usp_ajuster_rapide(fit$x, yb, fit$delta, fit$gamma), silent = TRUE); if (inherits(f, "try-error")) next
    sb <- try(.stats_bootstrapables(fit$x, yb, f$z, f$pi), silent = TRUE); if (inherits(sb, "try-error")) next
    sim[b, ] <- sb[noms]; ret[b] <- TRUE; zb[b, ] <- f$z; del[b] <- f$delta
    fr <- try(usp_ajuster_contraint(fit$x, yb, fit$delta, fit$gamma), silent = TRUE)
  })
  interieur <- function(d) is.finite(d) && !usp_regime(d, fit$x)$delta_au_bord
  int_v1 <- ret & vapply(del, interieur, logical(1))
  Z <- zb[int_v1, , drop = FALSE]; S <- sim[int_v1, , drop = FALSE]; n <- nrow(Z); tir <- B
  engine_sous_graine(graine_flux, while (n < B && tir < 25 * (B + 1)) {
    tir <- tir + 1; yb <- usp_simuler(fit)
    f <- try(usp_ajuster_rapide(fit$x, yb, fit$delta, fit$gamma), silent = TRUE)
    if (inherits(f, "try-error") || !is.finite(f$delta)) next
    if (usp_regime(f$delta, fit$x)$delta_au_bord) next
    sb <- try(.stats_bootstrapables(fit$x, yb, f$z, f$pi), silent = TRUE); if (inherits(sb, "try-error")) next
    n <- n + 1; Z <- rbind(Z, f$z); S <- rbind(S, sb[noms])
  })
  list(Zc = Z, Sc = S, zb = zb, a = sum(int_v1))
}; environment(boot_zcond) <- E
d <- read.csv("tests/donnees/donnees_ln_interieur.csv"); fit <- E$usp_ajuster(d$xt, d$yt)
ref <- readRDS("tests/reference/premium_interieur.rds")
r <- boot_zcond(fit)
dimnames(r$Sc) <- NULL; S_ref <- ref$bootstrap$stats_boot; dimnames(S_ref) <- NULL
cat("controle: stats_boot reproduit =", isTRUE(all.equal(r$Sc, S_ref, tolerance = 1e-6)), "; z_boot V1 =", isTRUE(all.equal(r$zb, ref$bootstrap$z_boot, tolerance=1e-6)), "; a =", r$a, "; n =", nrow(r$Zc), "\n")
T <- length(fit$z); zo <- sort(fit$z)
qu <- E$engine_enveloppe_qq(r$zb, T); qc <- E$engine_enveloppe_qq(r$Zc, T)
show <- function(nm, q) { b <- q$bandes; cat(nm, ": B_eff", q$info$B_eff, "k", q$info$k, "taux_sim", signif(q$info$taux_global_simultane,3),
  "| hors ponctuelle:", sum(zo < b[,"bas"] | zo > b[,"haut"]), "| hors simultanee:", sum(zo < b[,"sim_bas"] | zo > b[,"sim_haut"]),
  "| largeur sim moyenne:", signif(mean(b[,"sim_haut"]-b[,"sim_bas"]),4), "\n"); print(round(cbind(obs=zo, b),3)) }
show("QQ inconditionnelle", qu); show("QQ conditionnelle", qc)
# rang de la courbe observee (taux 4.17 de l'observee) dans chaque loi
rg <- function(M) { S <- t(apply(M[apply(is.finite(M),1,all),,drop=FALSE],1,sort)); Bn <- nrow(S)
  rk <- sapply(1:T, function(j) mean(S[,j] <= zo[j])); c(min=min(rk), max=max(rk)) }
cat("rang ponctuel min/max de l'observee, inconditionnelle:", round(rg(r$zb),3), " conditionnelle:", round(rg(r$Zc),3), "\n")
su <- E$engine_enveloppe_spread(r$zb, fit$x); sc <- E$engine_enveloppe_spread(r$Zc, fit$x)
obs <- stats::lowess(fit$x, sqrt(abs(fit$z)), f = E$SPREAD_LOWESS_F, iter = E$SPREAD_LOWESS_ITER)$y
for (nm in c("u","c")) { s <- if (nm=="u") su else sc; b <- s$bandes
  cat("spread", nm, ": B_eff", s$B_eff, "k", s$k, "| hors ponct:", sum(obs < b$bas | obs > b$haut), "| hors sim:", sum(obs < b$sim_bas | obs > b$sim_haut), "\n") }
print(round(cbind(x=su$bandes$x, obs=obs, u_sb=su$bandes$sim_bas, u_sh=su$bandes$sim_haut, c_sb=sc$bandes$sim_bas, c_sh=sc$bandes$sim_haut),3))
