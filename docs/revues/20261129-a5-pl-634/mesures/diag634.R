# Script de mesure archive (PL de #634, 29/11/2026), ecrit pour 46d4972, anterieur
# a la declaration activite_perequation (ADR 0022). A la tete de la branche, un appel
# en annexe XIV, segment 1, est refuse sans activite_perequation = FALSE : l'ajouter
# pour rejouer la mesure. Lancer depuis la racine du depot.
# setwd() retire : lancer depuis la racine du depot
source("R/charger_moteur.R"); m <- charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv")
run <- function(meth, sig=NULL) {
  a <- list(xt=d$xt, yt=d$yt, methode=meth, segment=1, annexe="XIV",
            nature_donnees=if (meth=="premium") "brutes" else "nettes",
            date_reference="2026-12-31", B=99)
  if (!is.null(sig)) a$sigma_standard <- sig
  do.call(run_engine, a)
}
for (mm in list(c("premium", 0.027), c("reserve1", 0.05))) {
  r0 <- run(mm[1]); r1 <- run(mm[1], as.numeric(mm[2]))
  t0 <- engine_table_tests(r0); t1 <- engine_table_tests(r1)
  cols <- setdiff(names(t0), "estimation"); cat(paste(names(t0), collapse=" "), "\n")
  cat(mm[1], "colonnes", paste(cols, collapse=","), "identiques :", identical(t0[cols], t1[cols]), "\n")
  diff_est <- which(!mapply(identical, t0$estim, t1$estim))
  print(data.frame(test=t0[[grep("^test$|^nom$", names(t0))[1]]][diff_est], estim_outil=t0$estim[diff_est], estim_b=t1$estim[diff_est],
    ratio=t1$estim[diff_est]/t0$estim[diff_est]))
  cat("ratio sigma_USP outil/(b) :", r0$parametre_final$sigma_usp / r1$parametre_final$sigma_usp, "\n")
  i0 <- r0$plots_data$influence; i1 <- r1$plots_data$influence
  cat("fort_ecart_sigma identiques :", identical(i0$fort_ecart_sigma, i1$fort_ecart_sigma), " plus_influente :", identical(i0$plus_influente, i1$plus_influente), "\n")
  cat("controles identiques :", identical(r0$controles, r1$controles), "\n")
}
