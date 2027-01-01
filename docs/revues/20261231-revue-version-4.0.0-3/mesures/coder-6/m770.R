setwd("/tmp/claude-0/s/692414190370/scratchpad/lotA/depot")
source("R/charger_moteur.R")
charger <- function(f) { e <- new.env(); charger_moteur(f, e); e }
av <- charger("/tmp/claude-0/s/692414190370/scratchpad/lotA/mes/engine_avant.R"); ap <- charger("R/engine.R")
d <- read.csv("tests/donnees/donnees_ln.csv")
x <- d$xt; y <- d$yt; n <- length(x)
csv <- function(df) { f <- tempfile(fileext = ".csv"); ap$engine_ecrire_csv(df, f); ap$engine_lire_csv(f) }
cas <- list("xt,yt" = data.frame(xt = x, yt = y), "t,xt,yt,note" = data.frame(t = seq_len(n), xt = x, yt = y, note = "a"),
  "annee,xt,yt" = data.frame(annee = 2014 + seq_len(n), xt = x, yt = y),
  "annee vide" = data.frame(annee = "", xt = x, yt = y),
  "annee + Total" = data.frame(annee = c(2014 + seq_len(n), "Total"), xt = c(x, sum(x)), yt = c(y, sum(y))))
for (nm in names(cas)) {
  lu <- csv(cas[[nm]]); a <- av$engine_lire_donnees_csv(lu); b <- ap$engine_lire_donnees_csv(lu)
  s <- ap$run_engine(b$xt, b$yt, methode = "premium", annexe = "II", segment = 1, date_reference = "2026-12-31", B = 99,
                     nature_donnees = "brutes")
  cat(sprintf("%-14s n=%d ; hors avertissements identique a l'avant : %s ; sigma_USP %s ; information : %s\n", nm, b$n,
      identical(a[setdiff(names(a), "avertissements_lecture")], b[setdiff(names(b), "avertissements_lecture")]),
      if (isTRUE(s$ok)) sprintf("%.10f", s$parametre$sigma_usp) else paste("refus", s$validation$erreurs[1]),
      if (length(b$avertissements_lecture)) b$avertissements_lecture else "(aucune)"))
}
