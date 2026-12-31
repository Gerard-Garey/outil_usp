# Rscript rap.R <copie> <dossier> <cas> : rapport interactif et PNG d'un cas
a <- commandArgs(TRUE); setwd(a[1]); out <- a[2]; n <- a[3]
source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
e <- new.env(); app <- source("app.R", local = e)
lire <- function(f) engine_lire_triangle(read.csv(f, colClasses = "character", check.names = FALSE))$triangle
i <- read.csv("tests/donnees/donnees_ln_interieur.csv"); j <- read.csv("tests/donnees/donnees_ln.csv")
arg <- switch(n,
  premium = list(methode = "premium", xt = i$xt, yt = i$yt, nature_donnees = "brutes", B = 999),
  reserve1 = list(methode = "reserve1", xt = j$xt, yt = j$yt, B = 999),
  reserve2 = list(methode = "reserve2", triangle = e$triangle_defaut(8), B = 199),
  trapeze = list(methode = "reserve2", triangle = lire("tests/donnees/triangle_mw_trapeze.csv"), B = 199))
r <- do.call(run_engine, c(arg, list(segment = 1L, annexe = "II", date_reference = "2026-12-31"))); stopifnot(r$ok)
for (m in c(TRUE, FALSE)) rapport_html(r, NULL, file.path(out, sprintf("%s_%s.html", n, if (m) "inter" else "png")), interactif = m)
