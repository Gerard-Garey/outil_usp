# voie de l'application : lire_tableau() d'app.R puis engine_lire_donnees_csv()
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b")
source("_mes/commun.R")
p <- parse("app.R", keep.source=FALSE); k <- Filter(function(e) is.call(e) && identical(e[[1]], quote(`<-`)) && as.character(e[[2]])[1] %in% c("lire_tableau","MESSAGE_ILLISIBLE","journaliser"), as.list(p)); e <- new.env(parent=globalenv()); for (x in k) eval(x, e)
for (f in c("_mes/f_sanslxml/formule_derniere_annee.xlsx","_mes/f_sanslxml/formule_2_dernieres.xlsx")) { r <- e$lire_tableau(f, TRUE); l <- engine_lire_donnees_csv(r$df); cat(f, ": erreur", is.null(r$erreur), "; ok", l$ok, "; statut affiche :", sprintf("%d annees importees", l$n), "; avertissements :", length(l$avertissements_lecture), "\n") }
