# Mesure E (relecture AM) : les statistiques simulees MW du moteur de tete sont-elles celles du moteur
# de depart de la version (3dae8bb) et de la fusion d'A2 (1abac22, V2) ? Hors depot, lecture seule.
S <- "/tmp/claude-0/s/684373063455/scratchpad/am"
source("R/charger_moteur.R")
mt <- charger_moteur("R/engine.R", dans = NULL)
md <- charger_moteur(file.path(S, "engine_depart.R"), dans = NULL)
ma <- charger_moteur(file.path(S, "engine_a2.R"), dans = NULL)
lire <- function(f) { df <- utils::read.csv(file.path("tests", "donnees", f))
  x <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(x) <- "double"; unname(x) }
tm <- lire("triangle_mw.csv")
TR <- list("8x8 (reserve2)" = tm, "8x7" = tm[, 1:7], "8x6 (reserve2_trapeze)" = lire("triangle_mw_trapeze.csv"),
           "8x6 tronque" = tm[, 1:6], "8x5" = tm[, 1:5])
B <- 499L
for (nm in names(TR)) {
  bt <- mt$mw_bootstrap(mt$mw_ajuster(TR[[nm]]), B = B, seed = 20260831)
  for (v in list(list("depart 3dae8bb", md), list("A2 1abac22", ma))) {
    bo <- v[[2]]$mw_bootstrap(v[[2]]$mw_ajuster(TR[[nm]]), B = B, seed = 20260831)
    com <- intersect(colnames(bt$stats_boot), colnames(bo$stats_boot))
    cat(sprintf("%-24s | tete contre %-15s | cles : %d / %d | stats_boot identical : %s | p_mc identical : %s | sigma_boot identical : %s\n",
                nm, v[[1]], length(com), ncol(bt$stats_boot),
                identical(bt$stats_boot[, com], bo$stats_boot[, com]),
                identical(unlist(bt$p_mc)[com], unlist(bo$p_mc)[com]), identical(bt$sigma_boot, bo$sigma_boot)))
  }
}
