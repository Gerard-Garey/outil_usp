# Usage : Rscript rap769.R <racine du depot> <sortie.html>
a <- commandArgs(TRUE); setwd(a[1])
source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
d <- read.csv("tests/donnees/donnees_ln.csv")
res <- run_engine(d$xt, d$yt, methode = "premium", segment = 1, B = 99,
                  nature_donnees = "brutes", date_reference = "2026-12-31")
rapport_html(res, NULL, a[2], interactif = FALSE, identite = identite_code("."))
