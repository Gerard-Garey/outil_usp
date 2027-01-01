suppressMessages(library(shiny))
DATE_REFERENCE_TESTS <- "2026-12-31"
ea <- new.env(); app <- source("app.R", local = ea)$value
# Navigateur simule (issue #637) : apres chaque setInputs() qui ne fixe pas
# lui-meme le champ cache de version, la grille courante est tenue pour
# liee (champ de version mis a version_grille(), puis un cycle), comme le
# supposaient les blocs anterieurs a #637, ou la grille etait relue
# aussitot. Les blocs de #637 posent liaison_auto <- FALSE pour exercer la
# fenetre ou la grille n'est pas encore liee.
liaison_auto <- TRUE
shiny:::MockShinySession$set("public", "setInputs_brut",
                             shiny:::MockShinySession$public_methods$setInputs, overwrite = TRUE)
shiny:::MockShinySession$set("public", "setInputs", overwrite = TRUE, function(...) {
  noms <- names(rlang::dots_list(..., .homonyms = "error"))
  self$setInputs_brut(...)
  champ <- get("ea", envir = globalenv())$CHAMP_VERSION_GRILLE
  if (isTRUE(get("liaison_auto", envir = globalenv())) && is.character(champ) && !(champ %in% noms) &&
      is.function(self$env$version_grille)) {
    v <- shiny::isolate(self$env$version_grille())
    if (!identical(shiny::isolate(self$input[[champ]]), v)) do.call(self$setInputs_brut, setNames(list(v), champ))
  }
  invisible()
})
a <- function(nom, ok) cat(sprintf("ASSERT\t%s\t%s\n", nom, isTRUE(ok)))
xt <- c(98.10, 101.30, 104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
yt <- c(71.05,  66.40,  68.97,  76.76,  83.49,  95.38,  88.96,  70.22,  78.89, 117.37)
# Fichier CSV de n annees, au format de l'import (colonnes t, xt, yt).
fichier <- function(n) {
  f <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(t = seq_len(n), xt = round(100 * 1.03^seq_len(n), 2),
                              yt = round(70 * 1.03^seq_len(n) + 5 * (-1)^seq_len(n), 2)),
                   f, row.names = FALSE)
  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,
             stringsAsFactors = FALSE)
}
# Le navigateur rend la grille de n lignes apres l'import : ses champs
# x_i, y_i sont relus, sans evenement du champ T.
grille <- function(session, n) { d <- read.csv(fichier(n)$datapath)
  do.call(session$setInputs, c(setNames(as.list(d$xt), paste0("x_", seq_len(n))),
                               setNames(as.list(d$yt), paste0("y_", seq_len(n))))) }
# Rendu de l'apercu ; condition si le rendu est annule (req(cancelOutput)).
apercu <- function(output) tryCatch(as.character(output$validation_live$html),
                                    error = function(e) e)
garde <- function(avant, apres) inherits(apres, "shiny.output.cancel") || identical(apres, avant)
base <- list(annexe = "II", segment = "II-1", sigma_manuel = FALSE, B = 99, alpha = 0.10,
             seed = 20260831, delta_apriori = FALSE, theta_equiv = 0.10,
             methode = "premium", nature_donnees = "brutes", profondeur = 8,
             date_reference = DATE_REFERENCE_TESTS)
fichier_tri <- function(tri) {
  f <- tempfile(fileext = ".csv"); n <- nrow(tri)
  utils::write.csv(data.frame(i = seq_len(n) - 1L,
                              setNames(as.data.frame(tri), paste0("j", seq_len(n) - 1L))),
                   f, row.names = FALSE, na = "")
  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,
             stringsAsFactors = FALSE)
}
depot <- function(lignes = NULL, d = NULL) {
  f <- tempfile(fileext = if (is.null(d)) ".csv" else ".xlsx")
  if (is.null(d)) writeLines(lignes, f) else engine_ecrire_xlsx(d, f)
  data.frame(name = basename(f), size = file.size(f), type = "", datapath = f,
             stringsAsFactors = FALSE)
}
H <- function(o) as.character(o$import_statut$html)
ser <- function(tot=TRUE) c("<b>an</b>,xt,yt", paste(c(2015:2022, if (tot) "Total"), c(100:107, if (tot) 828), c(60:67, if (tot) 508), sep=","))
testServer(app, {
  n <- 0L; observe({ statuts_import(); n <<- n + 1L })
  do.call(session$setInputs, c(base, list(reinit=1)))
  session$setInputs(fichier_import=depot(ser())); cat("ACCEPTE\n", H(output), "\n")
  r <- depot(c("xt,zz","1,2")); r$name <- "<script>x</script>.csv"
  n0 <- n; session$setInputs(fichier_import=r); cat("executions par refus:", n-n0, "\n", H(output), "\n")
  session$setInputs(methode="reserve2"); cat("MW:", is.null(output$import_statut$html) || !nzchar(H(output)), "\n")
  session$setInputs(methode="reserve1"); cat("reserve1 garde:", grepl("conservees :</b>", H(output)), "\n")
  # retouche : retirer la ligne Total de la grille, puis refus
  do.call(session$setInputs, c(setNames(as.list(donnees()$xt), paste0("x_",1:9)), setNames(as.list(donnees()$yt), paste0("y_",1:9))))
  av0 <- statut_import()$avertissements
  session$setInputs(retirer_annee=1); cat("lignes:", nrow(donnees()), " avert apres retouche:", length(statut_import()$avertissements), "\n")
  session$setInputs(fichier_import=r); cat("idem apres refus:", identical(av0, statut_import()$avertissements), "\n")
  # accepte avec un autre avertissement
  session$setInputs(fichier_import=depot(c("t,xt,yt", paste(8:1, 100:107, 60:67, sep=",")))); print(statut_import()$avertissements)
  session$setInputs(fichier_import=r); cat("nombre:", length(statut_import()$avertissements), "\n"); print(statut_import()$avertissements)
  # > 40 annees
  session$setInputs(fichier_import=fichier(41)); cat(H(output), "\n")
})
testServer(app, { do.call(session$setInputs, base); session$setInputs(fichier_import=depot(c("xt,zz","1,2"))); cat("demarrage puis refus:\n", H(output), "\n") })
