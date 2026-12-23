# Lecture seule de references extraites de git (aucun calcul du moteur)
args <- commandArgs(TRUE); d <- args[1]
cas <- c("premium","reserve1","reserve2","premium_ii6","premium_net","premium_interieur","reserve2_trapeze")
for (k in cas) {
  a <- readRDS(file.path(d, "v310", paste0(k, ".rds"))); b <- readRDS(file.path(d, "v400", paste0(k, ".rds")))
  sa <- a$parametre_final$sigma_usp; sb <- b$parametre_final$sigma_usp
  cat(sprintf("%-18s sigma_usp v3.1.0 = %.17g ; v4.0.0 = %.17g ; identical = %s\n", k, sa, sb, identical(sa, sb)))
}
b <- readRDS(file.path(d, "v400", "premium_interieur.rds"))
sb <- b$bootstrap$stats_boot; so <- b$bootstrap$stats_obs
cat("dim stats_boot :", dim(sb), "\n")
ij <- arrayInd(c(13470, 14469), dim(sb)); print(ij); print(colnames(sb)[ij[,2]])
for (nm in c("BP","BP79")) {
  o <- so[[nm]]; if (is.null(o)) o <- so[nm]
  r <- sb[, nm]; cat(sprintf("%s : observee %.8f ; replication 483 = %.10g ; ecart relatif minimal a l'observee sur les replications = %.3g\n", nm, o, r[483], min(abs(r - o) / abs(o), na.rm = TRUE)))
}
