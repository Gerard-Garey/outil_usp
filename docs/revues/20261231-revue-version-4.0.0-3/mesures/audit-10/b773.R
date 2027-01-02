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

## Refus d'import : avertissements des donnees conservees ; virgule sous sigma standard (issue #773)
TITRE773 <- "Avertissements sur les donnees conservees :"
html773 <- function(output) as.character(output$import_statut$html)
li773 <- function(x) paste0("<li>", htmltools::htmlEscape(x), "</li>")
# Nombre de motifs de refus a l'ecran.
n773 <- function(h) lengths(regmatches(h, gregexpr("refuse ; donnees courantes conservees", h, fixed = TRUE)))
total773 <- c("annee,xt,yt", paste(c(2015:2022, "Total"), c(100:107, sum(100:107)),
                                   c(60:67, sum(60:67)), sep = ","))
garde773 <- function(output, st, av, d) {
  h <- html773(output)
  identical(st$ok, FALSE) && identical(st$avertissements, av) && n773(h) == 1L &&
    grepl(d$name, h, fixed = TRUE) && grepl(htmltools::htmlEscape(st$msg), h, fixed = TRUE) &&
    grepl(li773(av), h, fixed = TRUE) && !grepl("1E8449", h, fixed = TRUE) &&
    regexpr("Motif :", h, fixed = TRUE) < regexpr(TITRE773, h, fixed = TRUE)
}
sans773 <- function(output, st) identical(st$ok, FALSE) && !length(st$avertissements) &&
  !grepl("Avertissements", html773(output), fixed = TRUE)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(fichier_import = depot(total773))
  av <- statut_import()$avertissements; d <- donnees()
  r1 <- depot(c("xt,zz", "100,60")); session$setInputs(fichier_import = r1)
  a("series : import sans colonne t avec une ligne de total, puis import refuse : motif du refus, information de lecture des donnees conservees dessous, 9 lignes gardees (#773)",
    length(av) == 1L && grepl("Aucune colonne t", av, fixed = TRUE) && nrow(d) == 9L &&
      identical(donnees(), d) && garde773(output, statut_import(), av, r1))
  r2 <- depot(character(0)); suppressMessages(session$setInputs(fichier_import = r2))
  a("series : second refus (fichier illisible) : un seul motif affiche, le dernier, information toujours la (#773)",
    garde773(output, statut_import(), av, r2) && !grepl(r1$name, html773(output), fixed = TRUE))
  session$setInputs(methode = "reserve2")
  session$setInputs(fichier_import = depot(c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,")))
  a("triangle refuse apres un avertissement des series : aucune information des series sous le triangle (#773)",
    sans773(output, statut_import()))
  session$setInputs(methode = "reserve1")
  a("retour aux series : refus et information des series intacts (#773)",
    garde773(output, statut_import(), av, r2))
  session$setInputs(fichier_import = depot(c("xt,yt", paste(100:107, 60:67, sep = ","))))
  ok <- identical(statut_import()$ok, TRUE) && !length(statut_import()$avertissements)
  session$setInputs(fichier_import = r1)
  a("series : import accepte sans avertissement, puis refus : l'ancienne information n'est plus affichee (#773)",
    ok && sans773(output, statut_import()))
  session$setInputs(fichier_import = depot(total773))
  session$setInputs(reinit = 2)
  efface <- is.null(statut_import())
  session$setInputs(fichier_import = r1)
  a("series : reinitialisation puis refus : information effacee (#773)",
    efface && sans773(output, statut_import()))
})
tri773 <- ea$triangle_defaut(8); tri773[row(tri773) + col(tri773) - 2L > 7L] <- 1000
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  session$setInputs(fichier_import = fichier_tri(tri773))
  av <- statut_import()$avertissements; t0 <- triangle()
  r1 <- depot(c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,"))
  session$setInputs(fichier_import = r1)
  g1 <- garde773(output, statut_import(), av, r1)
  r2 <- fichier_tri(ea$triangle_defaut(41)); session$setInputs(fichier_import = r2)
  a("triangle : cellules sous la diagonale, puis deux refus (recevabilite, dimension) : un seul motif, avertissement garde, triangle garde (#773)",
    length(av) == 1L && grepl("sous la diagonale", av, fixed = TRUE) && g1 &&
      garde773(output, statut_import(), av, r2) && identical(triangle(), t0))
  session$setInputs(reinit = 3)
  session$setInputs(fichier_import = r1)
  a("triangle : reinitialisation puis refus : avertissement efface (#773)",
    sans773(output, statut_import()))
})
# Demarrage : l'information du fichier lu reste dans le statut de demarrage, et
# le refus ne la repete pas.
tmp <- tempfile("app773_"); dir.create(file.path(tmp, "R"), recursive = TRUE)
invisible(file.copy(c("app.R", "DESCRIPTION"), tmp))
invisible(file.copy(file.path("R", c("engine.R", "charger_moteur.R", "display_helpers.R")), file.path(tmp, "R")))
writeLines(total773, file.path(tmp, "usp_donnees_LN.csv"))
ici <- setwd(tmp); ed <- new.env(); app_d <- source("app.R", local = ed)$value; setwd(ici)
ea773 <- ea; ea <- ed
testServer(app_d, {
  do.call(session$setInputs, base)
  session$setInputs(fichier_import = depot(c("xt,zz", "100,60")))
  av <- statut_demarrage()$LN$avertissements
  a("demarrage a information de lecture, puis import refuse : information une seule fois, au statut de demarrage (#773)",
    length(av) == 1L && grepl(li773(av), as.character(output$statut_demarrage$html), fixed = TRUE) &&
      sans773(output, statut_import()))
})
ea <- ea773
ui773 <- paste(as.character(ea$ui), collapse = "")
bloc773 <- substring(ui773, regexpr('id="sigma_std"', ui773, fixed = TRUE),
                     regexpr('id="profondeur"', ui773, fixed = TRUE))
a("aide sur la virgule affichee sous le champ sigma standard, meme texte que sous les grilles (#773)",
  grepl("Dans un champ de nombre, un navigateur en anglais ne lit pas la virgule decimale (&laquo; 110,5 &raquo; devient 1105) : taper un point.",
        bloc773, fixed = TRUE) && grepl(ea$AIDE_VIRGULE, bloc773, fixed = TRUE))

