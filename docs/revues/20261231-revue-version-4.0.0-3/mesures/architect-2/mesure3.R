source("R/charger_moteur.R"); m <- new.env(); charger_moteur(dans = m)
f <- tempfile(fileext = ".csv"); file.create(f)
essai <- function(expr) tryCatch({ r <- expr; sprintf("rendu : %s, %d ligne(s), %d colonne(s)", class(r)[1], NROW(r), NCOL(r)) },
  usp_refus_lecture = function(e) paste("refus motive :", conditionMessage(e)), error = function(e) paste("erreur ordinaire :", conditionMessage(e)))
cat("fichier vide, entete = TRUE  :", essai(m$engine_lire_csv(f)), "\n")
cat("fichier vide, entete = FALSE :", essai(m$engine_lire_csv(f, entete = FALSE)), "\n")
cat("usp_lire_vecteur(fichier vide) :", essai(m$usp_lire_vecteur(f)), "\n")
