source("R/charger_moteur.R"); charger_moteur()
a <- commandArgs(TRUE)[1]
d <- read.csv("tests/donnees/donnees_ln.csv"); t <- read.csv("tests/donnees/triangle_mw.csv"); t <- as.matrix(t[,-1])
f <- function(...) { r <- run_engine(segment = 1, B = 99, date_reference = "2026-12-31", bareme = "court", ...); cat(r$parametre_final$sigma_usp, "|", grep("redib", r$validation$avertissements, value = TRUE), "\n") }
f(xt = d$xt, yt = d$yt, nature_donnees = "brutes"); f(methode = "reserve2", triangle = t)
