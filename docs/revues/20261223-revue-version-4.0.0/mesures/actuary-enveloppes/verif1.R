# Verifications courtes (relecture AE) : aucun fichier ecrit dans le depot.
OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT)
cat("md5 engine:", unname(tools::md5sum("R/engine.R")), "\n")
cat("== A. Catalogue et references ==\n")
cat("length(USP_CATALOGUE_MC) =", length(OT$USP_CATALOGUE_MC), "\n")
for (cas in c("premium", "premium_interieur", "reserve2")) {
  ref <- readRDS(OT$chemin_reference(cas))
  tt <- OT$engine_table_tests(ref)
  cat(cas, ": lignes table =", nrow(tt), "; mc_nom renseigne =", sum(!is.na(tt$mc_nom)),
      "; p_min_mc fini =", sum(is.finite(tt$p_min_mc)),
      "; dim stats_boot =", paste(dim(ref$bootstrap$stats_boot), collapse = "x"),
      "; controles =", length(ref$controles), "\n")
  if (cas == "premium_interieur") {
    k <- which(is.finite(tt$p_min_mc)); print(tt[k, c("test", "type", "p_min_mc")], row.names = FALSE)
  }
}
cat("== B. Enveloppes de premium_interieur (reference) ==\n")
ref <- readRDS(OT$chemin_reference("premium_interieur"))
x <- ref$donnees$xt; Zc <- ref$bootstrap$z_boot_regime; Zu <- ref$bootstrap$z_boot
ordres <- function(zb) t(apply(zb[apply(is.finite(zb), 1L, all), , drop = FALSE], 1L, sort))
compte417 <- function(L, k) { B <- nrow(L); Sc <- apply(L, 2L, sort)
  sum(rowSums(L <= rep(Sc[k, ], each = B) | L >= rep(Sc[B + 1L - k, ], each = B)) > 0) }
lowess_mat <- function(Z) t(apply(Z[apply(is.finite(Z), 1L, all), , drop = FALSE], 1L, function(z)
  stats::lowess(x, sqrt(abs(z)), f = 2/3, iter = 3L)$y))
for (nm in c("cond", "incond")) {
  Z <- if (nm == "cond") Zc else Zu
  S <- ordres(Z); L <- lowess_mat(Z)
  e <- OT$engine_enveloppe_qq(Z, ncol(Z)); s <- OT$engine_enveloppe_spread(Z, x)
  cat(nm, ": QQ B_eff", e$info$B_eff, "k", e$info$k, "taux*999", e$info$taux_global_simultane * 999,
      "larg.sim.moy", mean(e$bandes[, "sim_haut"] - e$bandes[, "sim_bas"]),
      "| comptes (4.17) rangs 6,7,8,9 :", paste(sapply(6:9, function(k) compte417(S, k)), collapse = ","), "\n")
  cat(nm, ": spread B_eff", s$B_eff, "k", s$k, "taux*999", s$taux_global_simultane * 999,
      "| comptes rangs 6,7,8,9 :", paste(sapply(6:9, function(k) compte417(L, k)), collapse = ","), "\n")
}
er <- ref$plots_data$enveloppes_regime
cat("reference : variante", er$variante, "qq k", er$qq$k, "taux*999", er$qq$taux_global_simultane * 999,
    "spread k", er$spread$k, "taux*999", er$spread$taux_global_simultane * 999, "\n")
qq <- ref$plots_data$qqnorm; o <- order(qq$theorique); zs <- qq$z[o]
if (is.null(zs)) zs <- sort(ref$plots_data$influence$z)
b <- er$qq$bandes
cat("QQ courbe obs dans bande sim cond :", all(zs >= b$sim_bas & zs <= b$sim_haut),
    "; dans ponct cond :", all(zs >= b$bas & zs <= b$haut),
    "; dans sim incond :", all(zs >= qq$env_sim_bas[o] & zs <= qq$env_sim_haut[o]), "\n")
print(names(qq))
sl <- ref$plots_data$spread_lisse; sb <- er$spread$bandes; su <- ref$plots_data$spread_enveloppe$bandes
print(data.frame(x = sb$x, obs = if (is.list(sl)) sl$y else NA, c_bas = sb$bas, c_haut = sb$haut,
                 c_sbas = sb$sim_bas, c_shaut = sb$sim_haut, u_bas = su$bas, u_sbas = su$sim_bas), digits = 4)
cat("p_mc_regime : tirages", ref$bootstrap$p_mc_regime$tirages, "retenus_v1", ref$bootstrap$p_mc_regime$retenus_v1,
    "retenus", ref$bootstrap$p_mc_regime$retenus, "\n")
cat("== C. Formules des fiches ==\n")
T <- 8
cat("Grubbs borne exacte seuil : T=5,8,10 :", sapply(c(5, 8, 10), function(n) { g2 <- (n - 1) / 2
  ts <- sqrt(n * (n - 2) * g2 / ((n - 1)^2 - n * g2)); 2 * n * (1 - pt(ts, n - 2)) }), "\n")
lam <- function(n, a) { tc <- qt(1 - a / (2 * n), n - 2); (n - 1) * tc / sqrt((n - 2 + tc^2) * n) }
cat("Rosner lambda1, lambda2 (T=8) a 0.10 :", lam(8, .10), lam(7, .10), "; a 0.05 :", lam(8, .05), lam(7, .05), "\n")
cat("2 lambda1^2 T=8 :", 2 * lam(8, .10)^2, 2 * lam(8, .05)^2, "; T=5,6,7 a 0.10 :", sapply(5:7, function(n) 2 * lam(n, .10)^2), "\n")
astar <- function(n) uniroot(function(a) 2 * lam(n, a)^2 - (n - 1), c(1e-6, 0.99))$root
cat("alpha* T=5..8 :", sapply(5:8, astar), "\n")
cat("mediane F(1,7) :", qf(.5, 1, 7), "; qchisq(.8,1) :", qchisq(.8, 1), "; qchisq(.05/.95, 8) :", qchisq(c(.05, .95), 8), "\n")
cat("melange p(0.551), p(0.165), p(0.141) :", 0.5 * (1 - pchisq(c(0.551, 0.165, 0.141), 1)), "\n")
cat("largeur rel. 5-95 nu=7,6 :", sapply(c(7, 6), function(v) sqrt(qchisq(.95, v) / v) - sqrt(qchisq(.05, v) / v)), "\n")
cat("DFBETAS proba n_j=7..3 :", sapply(7:3, function(n) 2 * (1 - pt(2 * sqrt((n - 1) / n), n - 2))), "\n")
cat("supF K a T=8 :", paste(max(2, floor(.15 * 8)):min(8 - 2, 8 - floor(.15 * 8)), collapse = ","),
    "; premier T ou tau restreint :", min(which(sapply(5:60, function(n) max(2, floor(.15 * n)) > 2)) + 4), "\n")
cat("== C7.a Rosner (2e5 echantillons N(0,1), T = 8, k = 2, alpha = 0.10) ==\n")
set.seed(123); n <- 2e5; Z <- matrix(rnorm(8 * n), n, 8)
R1 <- apply(Z, 1, function(z) max(abs(z - mean(z))) / sd(z))
R2 <- apply(Z, 1, function(z) { i <- which.max(abs(z - mean(z))); w <- z[-i]; max(abs(w - mean(w))) / sd(w) })
l1 <- lam(8, .10); l2 <- lam(7, .10)
cat("P(R1>l1) =", mean(R1 > l1), "; P(R2>l2, R1<=l1) =", mean(R2 > l2 & R1 <= l1), "; P(khat>=1) =", mean(R1 > l1 | R2 > l2),
    "; P(khat=2) =", mean(R2 > l2), "\n")
cat("== D. qqnorm et Shapiro-Francia a T = 8 et T = 12 ==\n")
for (n in c(8, 12)) { set.seed(n); z <- rnorm(n); q <- stats::qqnorm(z, plot.it = FALSE)
  cat("T =", n, ": qqnorm = Blom(3/8) :", isTRUE(all.equal(sort(q$x), qnorm((1:n - 3/8) / (n + 1/4)))),
      "; W' =", OT$test_shapiro_francia(z)$stat, "; cor^2 du nuage qqnorm =", cor(q$x, q$y)^2, "\n") }
cat("== E. engine_valider_donnees ==\n")
ln <- utils::read.csv("tests/donnees/donnees_ln.csv")
v <- function(...) { r <- OT$engine_valider_donnees(...); cat(" ok =", r$ok, "| err:", length(r$erreurs), "| avt:", length(r$avertissements), "\n"); invisible(r) }
cat("base:"); v(ln$xt, ln$yt)
y2 <- ln$yt; y2[1] <- 0.09 * ln$xt[1]; cat("ratio 0.09:"); v(ln$xt, y2)
y2[1] <- 0.1 * ln$xt[1]; cat("ratio 0.1:"); r <- v(ln$xt, y2); print(grep("plausible", r$avertissements, value = TRUE))
y2[1] <- 5 * ln$xt[1]; cat("ratio 5:"); r <- v(ln$xt, y2); print(grepl("plausible", r$avertissements))
x2 <- ln$xt; x2[1] <- 10 * min(ln$xt[-1]); y3 <- ln$yt; y3[1] <- 0.7 * x2[1]; cat("amplitude:", max(x2) / min(x2)); r <- v(x2, y3); print(grep("Amplitude", r$avertissements, value = TRUE))
cat("theta=1:"); v(ln$xt, ln$yt, theta_equiv = 1); cat("Delta=ybar:"); v(ln$xt, ln$yt, delta_equiv = mean(ln$yt))
cat("x 1e50:"); v(ln$xt * 1e50 / max(ln$xt), ln$yt * 1e50 / max(ln$xt)); cat("x 1e51:"); v(ln$xt * 1e51, ln$yt * 1e51)
cat("T=4:"); v(ln$xt[1:4], ln$yt[1:4]); cat("NA:"); v(c(NA, ln$xt[-1]), ln$yt); cat("Inf:"); v(c(Inf, ln$xt[-1]), ln$yt)
