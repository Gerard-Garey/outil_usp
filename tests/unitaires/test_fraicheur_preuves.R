###############################################################################
#  tests/unitaires/test_fraicheur_preuves.R  --  FRAICHEUR DE LA PREUVE DE
#                         COMPATIBILITE AVEC LA VERSION 4.0.0 (#702)
#
#  La condition de la version 4.1.0 (ADR 0024 : tout appel et tout objet
#  valables sous 4.0.0 le restent, avec le meme sigma_USP) est prouvee par
#  tests/tableau_perequation_entiere.R, hors CI. Son releve ne vaut que pour
#  les fichiers dont il cite le md5. Ce test lit le releve le plus recent de
#  docs/tableaux/ et exige que les md5 de R/engine.R et de
#  R/display_helpers.R qu'il cite soient ceux de l'arbre : tout commit qui
#  change l'un des deux fichiers doit donc verser un nouveau releve.
#
#  Regle de choix de la piece : fichiers AAAAMMJJ-issue<N>-perequation-
#  entiere.md, date du nom la plus recente ; date impossible, ou deux pieces a
#  cette date : echec, jamais un choix silencieux. Le releve n'est pas rejoue
#  ici : le test ne lit que ses md5 et sa derniere ligne (CONTROLES OK).
#
#  Chaque motif a son cas negatif, execute par la meme fonction sur un depot
#  factice (repertoire temporaire) : ils restent verts quand la preuve est
#  perimee.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_fraicheur_preuves.R")

FICHIERS_CITES <- c("R/engine.R", "R/display_helpers.R")
NOM_PIECE <- "^[0-9]{8}-issue[0-9]+-perequation-entiere[.]md$"

md5_arbre <- function(racine, f) unname(tools::md5sum(file.path(racine, f)))

# md5 cites pour le fichier f de l'arbre de travail : "`f` md5 `...`" ou
# "`f` de l'arbre de travail, md5 `...`". Les moteurs anterieurs, cites
# "de `<commit>`", ne sont pas retenus.
md5_cites <- function(lignes, f) {
  motif <- sprintf("`%s`( de l'arbre de travail,)? md5 `[^`]*`", gsub(".", "[.]", f, fixed = TRUE))
  m <- unlist(regmatches(lignes, gregexpr(motif, lignes)))
  sub("^.* md5 `([^`]*)`$", "\\1", m)
}

# Motifs d'echec de la preuve du depot `racine` ; character(0) si elle est a
# jour. L'attribut "piece" porte le nom du releve lu.
juger_fraicheur <- function(racine) {
  noms <- list.files(file.path(racine, "docs", "tableaux"), pattern = NOM_PIECE)
  if (!length(noms)) return("piece absente")
  jours <- as.Date(substr(noms, 1L, 8L), format = "%Y%m%d")
  if (anyNA(jours)) return("date impossible dans un nom de piece")
  piece <- noms[jours == max(jours)]
  if (length(piece) != 1L) return("plusieurs pieces a la date la plus recente")
  l <- readLines(file.path(racine, "docs", "tableaux", piece), encoding = "UTF-8", warn = FALSE)
  m <- if (!identical(utils::tail(l[nzchar(l)], 1L), "CONTROLES OK")) "releve sans CONTROLES OK"
  for (f in FICHIERS_CITES) {
    cite <- md5_cites(l, f)
    m <- c(m, if (length(cite) != 1L || !grepl("^[0-9a-f]{32}$", cite))
                paste("md5 introuvable, malforme ou cite plusieurs fois :", f)
              else if (!identical(cite, md5_arbre(racine, f))) paste("md5 perime :", f))
  }
  structure(as.character(m), piece = piece)
}

# --- Preuve du depot -----------------------------------------------------------
verifier("#702 le releve de compatibilite 4.0.0 le plus recent cite les md5 de R/engine.R et de R/display_helpers.R de l'arbre", {
  m <- juger_fraicheur(RACINE)
  if (!length(m)) TRUE else paste0(
    "preuve de compatibilite avec la version 4.0.0 perimee ou illisible (",
    if (is.null(attr(m, "piece"))) "docs/tableaux/" else attr(m, "piece"), ") : ",
    paste(m, collapse = " ; "),
    ". A FAIRE, dans le commit qui change R/engine.R ou R/display_helpers.R : relancer, depuis la racine du depot",
    " (historique git complet ; une dizaine de minutes),\n",
    "             LC_ALL=C.UTF-8 Rscript tests/tableau_perequation_entiere.R --sortie docs/tableaux/",
    format(Sys.time(), "%Y%m%d", tz = "UTC"), "-issue<N>-perequation-entiere.md\n",
    "          (<N> : issue du commit ; une seule piece par jour : la meme, avec --remplacer, si elle existe deja).",
    " Si le script finit par CONTROLES ECHEC, un resultat ou un texte a change hors de sa liste SUBSTITUTIONS :",
    " l'expliquer avant tout commit.")
})

# --- Cas negatifs, sur un depot factice ----------------------------------------
# pieces : liste nommee par nom de fichier ; chaque element est une fonction
# des deux md5 vrais, qui rend les lignes du releve.
lignes_piece <- function(moteur, affichage, fin = "CONTROLES OK") c(
  "| Moteur 4.0.0 | `R/engine.R` de `e25dc06` (`git show`), md5 `393cfe9d2ff8b4c1f355baf681a83740` |",
  sprintf("| Moteur nouveau | `R/engine.R` de l'arbre de travail, md5 `%s` (le releve ne vaut que pour ce fichier) |", moteur),
  sprintf("| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `%s` ; `R/display_helpers.R` md5 `%s` |",
          strrep("0", 32L), affichage), "", fin)
juger_factice <- function(pieces, avant_lecture = function(d) NULL) {
  d <- tempfile("depot_"); on.exit(unlink(d, recursive = TRUE))
  dir.create(file.path(d, "docs", "tableaux"), recursive = TRUE); dir.create(file.path(d, "R"))
  writeLines("moteur <- 1", file.path(d, "R", "engine.R"))
  writeLines("affichage <- 1", file.path(d, "R", "display_helpers.R"))
  for (n in names(pieces))
    writeLines(pieces[[n]](md5_arbre(d, "R/engine.R"), md5_arbre(d, "R/display_helpers.R")),
               file.path(d, "docs", "tableaux", n))
  avant_lecture(d)
  as.vector(juger_fraicheur(d))
}
P1 <- "20270101-issue1-perequation-entiere.md"; P2 <- "20270102-issue2-perequation-entiere.md"
altere <- function(x) paste0(if (substr(x, 1L, 1L) == "0") "1" else "0", substring(x, 2L))
ILLISIBLE <- "md5 introuvable, malforme ou cite plusieurs fois :"
verifier("#702 temoin : releve a jour, aucun motif",
         identical(juger_factice(stats::setNames(list(lignes_piece), P1)), character(0)))
verifier("#702 seul le releve le plus recent est lu : ancien perime accepte, recent perime refuse", {
  perime <- function(m, a) lignes_piece(altere(m), a)
  identical(juger_factice(stats::setNames(list(perime, lignes_piece), c(P1, P2))), character(0)) &&
    identical(juger_factice(stats::setNames(list(lignes_piece, perime), c(P1, P2))), "md5 perime : R/engine.R")
})
verifier("#702 cas negatif : R/engine.R, puis R/display_helpers.R, modifie d'un commentaire apres le releve", {
  modifie <- function(f) juger_factice(stats::setNames(list(lignes_piece), P1), function(d)
    cat("# commentaire\n", file = file.path(d, f), append = TRUE))
  identical(modifie("R/engine.R"), "md5 perime : R/engine.R") &&
    identical(modifie("R/display_helpers.R"), "md5 perime : R/display_helpers.R")
})
verifier("#702 cas negatif : aucune piece ; piece au nom voisin non retenue",
         identical(juger_factice(list()), "piece absente") &&
           identical(juger_factice(list("20270101-issue1-autre.md" = lignes_piece)), "piece absente"))
verifier("#702 cas negatif : deux pieces a la date la plus recente ; date impossible",
         identical(juger_factice(stats::setNames(list(lignes_piece, lignes_piece),
                                                 c(P1, sub("issue1", "issue2", P1)))),
                   "plusieurs pieces a la date la plus recente") &&
           identical(juger_factice(stats::setNames(list(lignes_piece), sub("0101", "1301", P1))),
                     "date impossible dans un nom de piece"))
verifier("#702 cas negatif : md5 absent, malforme ou cite deux fois", {
  sans <- function(m, a) lignes_piece(m, a)[-2L]
  court <- function(m, a) lignes_piece(m, substr(a, 1L, 31L))
  double <- function(m, a) lignes_piece(m, a)[c(1L, 2L, 2L, 3:5)]
  un <- function(f) juger_factice(stats::setNames(list(f), P1))
  identical(un(sans), paste(ILLISIBLE, "R/engine.R")) &&
    identical(un(court), paste(ILLISIBLE, "R/display_helpers.R")) &&
    identical(un(double), paste(ILLISIBLE, "R/engine.R"))
})
verifier("#702 cas negatif : releve qui finit par CONTROLES ECHEC",
         identical(juger_factice(stats::setNames(list(function(m, a) lignes_piece(m, a, "CONTROLES ECHEC")), P1)),
                   "releve sans CONTROLES OK"))

fin_fichier()
