# Script de mesure archive (PL de #634, 29/11/2026), ecrit pour 46d4972, anterieur
# a la declaration activite_perequation (ADR 0022). A la tete de la branche, un appel
# en annexe XIV, segment 1, est refuse sans activite_perequation = FALSE : l'ajouter
# pour rejouer la mesure. Lancer depuis la racine du depot.
source("R/charger_moteur.R"); m <- charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv")
print(names(d))
xt <- d[[2]]; yt <- d[[3]]
run <- function(meth, sig=NULL, date="2026-12-31", cdd=NULL) {
  args <- list(xt = xt, yt = yt, methode = meth, segment = 1, annexe = "XIV",
       nature_donnees = if (meth=="premium") "brutes" else "nettes",
       date_reference = date, B = 99)
  if (!is.null(sig)) args$sigma_standard <- sig
  if (!is.null(cdd)) args$cdd_qualifiante <- cdd
  r <- do.call(run_engine, args)
  if (!isTRUE(r$ok)) { print(r$validation$erreurs); return(invisible(NULL)) }
  cat(meth, "sigma_std=", format(if (is.null(sig)) NA else sig), " sigma_USP=", format(r$parametre_final$sigma_usp, digits=10), "\n")
  print(engine_derogations(r))
  invisible(r)
}
r1 <- run("premium"); r2 <- run("premium", 0.027)
r3 <- run("reserve1"); r4 <- run("reserve1", 0.05)
r5 <- run("reserve1", NULL, "2027-01-30", FALSE); r6 <- run("reserve1", 0.05, "2027-01-30", FALSE)
