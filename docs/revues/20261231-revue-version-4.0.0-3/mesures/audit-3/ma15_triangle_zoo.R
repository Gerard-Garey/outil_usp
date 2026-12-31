# MA-15 : triangle zoo ou xts, paquet charge : ce qui differe de la matrice (a lancer depuis la racine du clone, paquets dans lib-tmp)
.libPaths(c("lib-tmp", .libPaths())); source("R/charger_moteur.R"); charger_moteur()
suppressMessages({library(bit64); library(zoo); library(xts)}); for (p in c("bit64","zoo","xts")) cat(p, as.character(packageVersion(p)), "\n")
TRI <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1])); sn <- function(o) { a <- attributes(o); attributes(o) <- NULL; if (is.list(o)) lapply(o, sn) else o }
mw <- function(t) { r <- suppressWarnings(run_engine(methode="reserve2", triangle=t, segment=1, B=99, date_reference="2026-12-31")); r$metadata[c("horodatage","duree_sec")] <- NULL; r }
a <- mw(TRI); for (t in list(zoo(TRI, 2010:2017), xts(TRI, as.Date(sprintf("%d-12-31", 2010:2017))))) { b <- mw(t); cat(class(t)[1], ": identical", identical(a, b), "; valeurs seules, sans attribut", identical(sn(a), sn(b)), "; noms de ligne", head(rownames(b$triangle), 2), "; noms de colonne", head(colnames(b$triangle), 2), "\n") }
