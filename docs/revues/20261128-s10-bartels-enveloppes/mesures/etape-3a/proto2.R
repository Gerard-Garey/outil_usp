S <- "/tmp/claude-0/-home-user-outil-usp/317afa10-50e3-534e-8c05-c635c84add03/scratchpad"
source("R/charger_moteur.R")
P <- new.env(); charger_moteur(file.path(S, "engine_proto.R"), P)
d2 <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv"); x <- d2$xt
f <- P$usp_ajuster(d2$xt, d2$yt); b <- P$usp_bootstrap(f, B = 999, seed = 20260831)
sc <- P$engine_enveloppe_spread(b$z_boot_regime, x); si <- P$engine_enveloppe_spread(b$z_boot, x)
lo <- stats::lowess(x, sqrt(abs(f$z)), f = P$SPREAD_LOWESS_F, iter = P$SPREAD_LOWESS_ITER)
print(round(data.frame(x = lo$x, obs = lo$y, c_bas = sc$bandes$bas, c_haut = sc$bandes$haut, c_sbas = sc$bandes$sim_bas, c_shaut = sc$bandes$sim_haut,
                 i_bas = si$bandes$bas, i_haut = si$bandes$haut, i_sbas = si$bandes$sim_bas, i_shaut = si$bandes$sim_haut), 3))
cat("hors ponct cond:", which(lo$y < sc$bandes$bas | lo$y > sc$bandes$haut), " hors sim cond:", which(lo$y < sc$bandes$sim_bas | lo$y > sc$bandes$sim_haut),
    " hors ponct incond:", which(lo$y < si$bandes$bas | lo$y > si$bandes$haut), "\n")
ref <- readRDS("tests/reference/premium_interieur.rds")
cat("bandes incond identiques a la reference (1e-6):", isTRUE(all.equal(si$bandes, ref$plots_data$spread_enveloppe$bandes, tolerance = 1e-6)), "\n")
qc <- P$engine_enveloppe_qq(b$z_boot_regime, 8L)
zs <- sort(f$z)
cat("QQ obs dans bande ponct cond:", all(zs >= qc$bandes[, "bas"] & zs <= qc$bandes[, "haut"]), " dans sim cond:", all(zs >= qc$bandes[, "sim_bas"] & zs <= qc$bandes[, "sim_haut"]), "\n")
cat("x:", x, "\n")
