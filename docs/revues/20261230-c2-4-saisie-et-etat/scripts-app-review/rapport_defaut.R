# Rapport fige par defaut (selection NULL), avant et apres : meme contenu, hors instants.
# Usage : Rscript rapport_defaut.R <copie avant> <copie apres>
a <- commandArgs(TRUE); fic <- character(0)
for (d in a) { f <- tempfile(fileext = ".html"); fic <- c(fic, f)
  code <- sprintf('setwd("%s"); source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R"); d <- read.csv("tests/donnees/donnees_ln.csv"); r <- run_engine(xt = d$xt, yt = d$yt, methode = "premium", segment = 1, annexe = "II", T = 8, B = 99, date_reference = "2026-12-31", nature_donnees = "brutes"); r$metadata$horodatage <- as.POSIXct("2026-12-30 12:00:00", tz = "UTC"); rapport_html(r, NULL, "%s", interactif = FALSE)', d, f)
  stopifnot(system2("Rscript", c("-e", shQuote(code))) == 0) }
l <- lapply(fic, readLines, warn = FALSE); stopifnot(length(l[[1]]) > 100)
if (length(l[[1]]) != length(l[[2]])) cat("nombre de lignes different\n") else {
  k <- which(l[[1]] != l[[2]]); cat(length(l[[1]]), "lignes,", length(k), "differentes\n")
  for (i in k) { c1 <- strsplit(l[[1]][i], "<tr>|<br>|<hr>")[[1]]; c2 <- strsplit(l[[2]][i], "<tr>|<br>|<hr>")[[1]]
    j <- which(c1 != c2); cat(rbind(c1[j], c2[j]), sep = "\n") } }
