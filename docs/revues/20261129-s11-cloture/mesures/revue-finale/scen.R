suppressMessages(library(shiny))
DATE_REFERENCE_TESTS <- "2026-12-31"
ea <- new.env(); app <- source("app.R", local = ea)$value
base <- list(annexe = "II", segment = "1", sigma_manuel = FALSE, B = 99, alpha = 0.10,
             seed = 20260831, delta_apriori = FALSE, theta_equiv = 0.10,
             methode = "premium", nature_donnees = "brutes", profondeur = 8,
             date_reference = DATE_REFERENCE_TESTS)
assign("showNotification", function(...) invisible(NULL), envir = ea)
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1)))
  sa <- lire_saisie(); cat("S1 series non liees: NA x =", sum(is.na(sa$xt)), "NA y =", sum(is.na(sa$yt)), "\n")
  session$setInputs(go = 1)
  cat("S1 resultat NULL:", is.null(resultat()), " motifs:", length(dernier_refus()$motifs), "\n")
  print(head(dernier_refus()$motifs, 3))
  d <- donnees()
  do.call(session$setInputs, c(setNames(as.list(d$xt), paste0("x_", seq_len(nrow(d)))),
                               setNames(as.list(d$yt), paste0("y_", seq_len(nrow(d))))))
  session$setInputs(go = 2)
  cat("S2 series liees: ok =", isTRUE(resultat()$ok), "\n")
  # x_3 vide au clavier (NA) : refus
  session$setInputs(x_3 = NA_real_); session$setInputs(go = 3)
  cat("S3 x_3 vide: resultat NULL:", is.null(resultat()), " motifs:", paste(dernier_refus()$motifs, collapse=" | "), "\n")
  # Changement premium -> reserve2 grille triangle non liee
  session$setInputs(x_3 = d$xt[3]); session$setInputs(methode = "reserve2")
  cat("S4 donnees() conservee apres recopie:", identical(donnees()$xt, d$xt), "\n")
  session$setInputs(go = 4)
  cat("S4 reserve2 non liee: refus motifs =", sum(grepl("^Cellule observee manquante", dernier_refus()$motifs)), "\n")
  # Grille html rendue (series -> triangle) : ids c_ presents
  h <- as.character(output$grille_donnees$html)
  cat("S5 grille triangle rendue: c_0_0 present", grepl('id="c_0_0"', h), " x_1 absent", !grepl('id="x_1"', h), "\n")
})
