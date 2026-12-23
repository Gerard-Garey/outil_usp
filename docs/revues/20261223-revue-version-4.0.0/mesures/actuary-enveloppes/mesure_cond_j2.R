# Mesure indicative (relecture AE, hors depot, non versionnee) : niveau hors
# echantillon, dans le monde du bootstrap, des bandes simultanees
# conditionnelle et inconditionnelle sur J2 (donnees_ln_interieur.csv).
t0 <- Sys.time()
OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT)
j2 <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv"); x <- j2$xt
fit <- OT$usp_ajuster(j2$xt, j2$yt)
cat("delta estime :", fit$delta, "; md5 engine :", unname(tools::md5sum("R/engine.R")), "\n")
fin <- function(Z) Z[apply(is.finite(Z), 1L, all), , drop = FALSE]
ordres <- function(Z) t(apply(fin(Z), 1L, sort))
courbes <- function(Z) t(apply(fin(Z), 1L, function(z) stats::lowess(x, sqrt(abs(z)), f = 2/3, iter = 3L)$y))
hors <- function(M, bas, haut) { n <- nrow(M); mean(rowSums(M < rep(bas, each = n) | M > rep(haut, each = n)) > 0) }
B_IND <- 3999L
ind <- OT$usp_bootstrap(fit, B = B_IND, seed = 424242L)
cat("independant : tirages", ind$p_mc_regime$tirages, "retenus", ind$p_mc_regime$retenus, "arret", ind$p_mc_regime$arret,
    "; duree", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s\n")
int_ind <- vapply(ind$delta_boot, function(d) !OT$usp_regime(d, fit$x)$delta_au_bord, logical(1))
stopifnot(length(int_ind) == nrow(fin(ind$z_boot)))
cat("part interieure des tirages V1 independants :", mean(int_ind), "\n")
I <- list(qq = list(c = ordres(ind$z_boot_regime), u = ordres(ind$z_boot)),
          sp = list(c = courbes(ind$z_boot_regime), u = courbes(ind$z_boot)))
I$qq$u_int <- I$qq$u[int_ind, , drop = FALSE]; I$qq$u_bord <- I$qq$u[!int_ind, , drop = FALSE]
I$sp$u_int <- I$sp$u[int_ind, , drop = FALSE]; I$sp$u_bord <- I$sp$u[!int_ind, , drop = FALSE]
res <- list()
for (g in 1001:1008) {
  b <- OT$usp_bootstrap(fit, B = 999L, seed = g)
  for (gr in c("qq", "sp")) {
    ec <- if (gr == "qq") { e <- OT$engine_enveloppe_qq(b$z_boot_regime, 8L); c(list(b = as.data.frame(e$bandes)), e$info) }
          else { e <- OT$engine_enveloppe_spread(b$z_boot_regime, x); c(list(b = e$bandes), e[c("k", "taux_global_simultane", "B_eff")]) }
    eu <- if (gr == "qq") { e <- OT$engine_enveloppe_qq(b$z_boot, 8L); c(list(b = as.data.frame(e$bandes)), e$info) }
          else { e <- OT$engine_enveloppe_spread(b$z_boot, x); c(list(b = e$bandes), e[c("k", "taux_global_simultane", "B_eff")]) }
    res[[length(res) + 1L]] <- data.frame(graine = g, graphique = gr,
      k_c = ec$k, auto_c = ec$taux_global_simultane, k_u = eu$k, auto_u = eu$taux_global_simultane,
      larg_c = mean(ec$b$sim_haut - ec$b$sim_bas), larg_u = mean(eu$b$sim_haut - eu$b$sim_bas),
      cond_sur_cond = hors(I[[gr]]$c, ec$b$sim_bas, ec$b$sim_haut),
      incond_sur_incond = hors(I[[gr]]$u, eu$b$sim_bas, eu$b$sim_haut),
      incond_sur_cond = hors(I[[gr]]$c, eu$b$sim_bas, eu$b$sim_haut),
      incond_sur_int_v1 = hors(I[[gr]]$u_int, eu$b$sim_bas, eu$b$sim_haut),
      incond_sur_bord = hors(I[[gr]]$u_bord, eu$b$sim_bas, eu$b$sim_haut),
      cond_sur_incond = hors(I[[gr]]$u, ec$b$sim_bas, ec$b$sim_haut),
      p_cond_sur_cond = hors(I[[gr]]$c, ec$b$bas, ec$b$haut),
      p_incond_sur_cond = hors(I[[gr]]$c, eu$b$bas, eu$b$haut))
  }
  cat("graine", g, "faite ;", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s\n")
}
D <- do.call(rbind, res)
options(width = 250); print(format(D, digits = 4), row.names = FALSE)
cat("\nMoyennes par graphique (8 graines) et ecart-type entre graines :\n")
num <- setdiff(names(D), c("graine", "graphique"))
for (gr in c("qq", "sp")) { d <- D[D$graphique == gr, num]
  cat(gr, ":\n"); print(round(rbind(moyenne = colMeans(d), ecart_type = apply(d, 2, sd), min = apply(d, 2, min), max = apply(d, 2, max)), 4)) }
cat("effectifs independants : cond", nrow(I$qq$c), "incond", nrow(I$qq$u), "int_v1", nrow(I$qq$u_int), "bord", nrow(I$qq$u_bord), "\n")
cat("duree totale", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s\n")
