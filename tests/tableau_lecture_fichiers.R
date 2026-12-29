###############################################################################
#  tests/tableau_lecture_fichiers.R  --  TABLEAUX AVANT / APRES DE LA BRANCHE
#  C2-3 (lecture des fichiers) : une section par issue (#717 ; #718 a #721 a
#  venir)
#
#  OUTIL HORS CI, sur le modele de tests/tableau_p_values_et_lois.R : ni
#  batterie de tests, ni generateur de references ; lance ni par la CI, ni par
#  test_unitaires.R. R base + stats ; tools::md5sum() pour les empreintes,
#  parallel (livre avec R). Il ne modifie ni R/, ni app.R, ni
#  tests/reference/ ; les fichiers essayes sont construits dans un dossier
#  temporaire. Fichier source ASCII : libelles non ASCII en echappements \u ;
#  sortie en UTF-8.
#
#  Moteurs :
#    avant : R/engine.R du commit fige dans la section (SHA et md5, champs
#            avant et md5 de SECTIONS), extrait par "git show" et controle par
#            son md5, sans quoi le script s'arrete. --avant SHA --md5-avant MD5,
#            toujours ensemble, remplacent ces deux valeurs. Le commit fige est
#            atteignable depuis main, jamais depuis la seule branche de
#            regeneration ;
#    apres : R/engine.R de l'arbre de travail, md5 imprime ; refuse s'il est
#            celui d'avant. Le releve vaut pour ce md5 seul.
#  Chacun est charge par charger_moteur(fichier, dans) (ADR 0016) dans un
#  environnement propre.
#  Lecture d'un CSV : engine_lire_csv() si le moteur la porte ; sinon (moteur
#  d'avant #717), lire_tableau() d'app.R au meme commit, controle par son md5
#  (champ md5_app). Le releve ne depend donc pas de l'app.R de l'arbre de
#  travail ; que l'application et le README appellent engine_lire_csv() est
#  verifie par tests/unitaires/test_application.R.
#
#  Isoler l'effet d'une issue des precedentes, et rejouer une section :
#    - section 717 : moteur d'avant a3d7f5c2 (main) ; arbre de travail du commit
#      de #717. Sur un arbre posterieur (confirmation au moteur final d'un
#      groupe de visas), le releve porte l'effet cumule des issues suivantes ;
#    - sections suivantes : le moteur d'avant est celui du commit de l'issue
#      precedente sur la branche de travail, atteignable depuis main apres la
#      fusion (commit de fusion, jamais squash). Tant que ce commit n'existe
#      pas (visas groupes sur la branche de regeneration), passer le commit
#      provisoire par --avant et --md5-avant ; le SHA fige dans SECTIONS est
#      pose quand l'issue precedente entre dans la branche de travail. Le md5,
#      identique dans les deux cas, fait foi ;
#    - rejeu : git worktree add --detach DOSSIER COMMIT_DE_L_ISSUE, puis la
#      commande imprimee au paragraphe Provenance, lancee dans DOSSIER.
#
#  Section #717 (lecture d'un CSV). Une ligne par fichier essaye, trois types :
#    sain : lu avant et apres, tableau et resultat de run_engine() identical() ;
#    fautif : refuse apres, par une erreur de classe usp_refus_lecture et par le
#      motif attendu ; etat d'avant declare et controle : "faux" (sigma_USP
#      rendu, different de celui du fichier sans la faute), "juste" (egal au
#      bit), "refuse" ;
#    corrige : sigma_USP faux avant, juste apres.
#  Voies : "application" (lecture, engine_lire_donnees_csv() ou
#  engine_lire_triangle(), run_engine()) ; "vecteur" (deux fichiers, une serie
#  chacun, lus par usp_charger(), puis run_engine()).
#
#  Ajouter une section : un element de SECTIONS nomme par le numero de l'issue,
#  liste(titre, avant, md5, md5_app, executer) ; md5_app NULL si le moteur
#  d'avant porte engine_lire_csv(). executer(AVANT, APRES), deux lecteurs
#  rendus par lecteur(), rend list(lignes, blocs, temoins, negatifs, jugements,
#  parametres) : corps markdown ; blocs de controles list(n, attendu, echecs) ;
#  jugements rendus sur des entrees non alterees (aucun motif attendu) ; cas
#  negatifs neg(motifs attendus, motifs rendus) ; fonctions de jugement, dont
#  chaque motif doit figurer dans un cas negatif.
#
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou presque vide ;
#  nombre de cas compare au nombre attendu ; chaque motif de jugement a au
#  moins un cas negatif execute par la meme fonction, dont les motifs rendus
#  sont compares exactement a l'attendu.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_lecture_fichiers.R --issue N
#          [--avant SHA --md5-avant MD5] [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code
#  de sortie 0 ou 1. L'historique git doit contenir le commit d'avant.
###############################################################################

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Options -------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
pv_refuser <- function(...) { message("REFUS : ", ...); quit(status = 1L) }
AVEC_VALEUR <- c("--issue", "--avant", "--md5-avant", "--sortie")
OPT <- local({
  o <- list(); i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (!is.null(o[[a]])) pv_refuser("option ", a, " donnee plusieurs fois")
    if (a %in% AVEC_VALEUR) {
      if (i == length(ARGS) || startsWith(ARGS[i + 1L], "--")) pv_refuser("option ", a, " sans valeur")
      o[[a]] <- ARGS[i + 1L]; i <- i + 2L
    } else if (identical(a, "--remplacer")) { o[[a]] <- TRUE; i <- i + 1L }
    else pv_refuser("option inconnue : ", a)
  }
  o
})
ISSUE <- OPT[["--issue"]]; SORTIE <- OPT[["--sortie"]]
if (is.null(OPT[["--avant"]]) != is.null(OPT[["--md5-avant"]]))
  pv_refuser("--avant et --md5-avant se donnent ensemble")
if (!is.null(OPT[["--remplacer"]]) && is.null(SORTIE)) pv_refuser("--remplacer : reserve a --sortie")

# --- Outils communs aux sections -------------------------------------------------
# outils_tests.R fournit nettoyer(), garde_ecrasement(), commit_depot(),
# DATE_REFERENCE_TESTS et RACINE.
OT <- new.env(parent = globalenv())
sys.source(if (file.exists("tests/outils_tests.R")) "tests/outils_tests.R" else "outils_tests.R",
           envir = OT)
RACINE <- OT$RACINE
source(file.path(RACINE, "R", "charger_moteur.R"), local = TRUE)
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
B_MESURE <- 99L          # reduit (999 au dossier) : sigma_USP n'en depend pas
N_FEUILLES_MIN <- 1000L  # sous ce nombre de feuilles, resultat presque vide
DOSSIER <- tempfile("lecture_"); dir.create(DOSSIER)
md5 <- function(f) unname(tools::md5sum(f))

# motifs("motif" = condition d'echec, ...) : noms des conditions qui ne valent
# pas FALSE (TRUE, NA et resultat de longueur differente de 1 compris).
motifs <- function(...) {
  x <- list(...)
  names(x)[!vapply(x, identical, logical(1), FALSE)]
}
relever <- function(nom, m) paste(nom, m, sep = " -- ", recycle0 = TRUE)
neg <- function(attendu, obtenu) list(attendu = attendu, obtenu = as.vector(obtenu))
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
n_feuilles <- function(r) length(unlist(r, use.names = FALSE))
# Objet dont l'element de chemin (vecteur de noms ou de rangs) vaut valeur.
modifier <- function(o, chemin, valeur) {
  k <- chemin[[1L]]
  if (length(chemin) > 1L) o[[k]] <- modifier(o[[k]], chemin[-1L], valeur)
  else if (is.list(o)) o[k] <- list(valeur)
  else o[[k]] <- valeur
  o
}
# Chaque appel pose sa graine : le resultat ne depend ni du nombre de processus
# ni de l'ordre des cas.
COEURS <- if (.Platform$OS.type == "windows") 1L else
  max(1L, min(4L, parallel::detectCores(), na.rm = TRUE))
executer_tout <- function(liste, f) {
  r <- parallel::mclapply(liste, f, mc.cores = COEURS, mc.preschedule = FALSE)
  rates <- !vapply(r, is.list, logical(1))
  if (length(r) != length(liste) || any(rates)) {
    for (i in which(rates)) message(names(liste)[i], " : ", paste(as.character(r[[i]]), collapse = " "))
    pv_refuser("execution de ", sum(rates), " cas en echec")
  }
  stats::setNames(r, names(liste))
}

ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
cel <- function(x, d = 4) if (is.null(x) || !length(x) || is.na(x)) "\u2014" else
  sub("^-", "\u2212", trimws(formatC(x, digits = d, format = "g", decimal.mark = ",")))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"

# --- Lecteurs ---------------------------------------------------------------------
# Lecture et calcul d'un moteur : list(moteur, lire). lire(fichier) rend le
# tableau, ou leve l'erreur que l'utilisateur recoit ; f_app : app.R d'avant
# #717, dont lire_tableau() portait la lecture.
lecteur <- function(moteur, f_app = NULL) {
  if (is.null(f_app)) return(list(moteur = moteur, lire = moteur$engine_lire_csv))
  if (exists("engine_lire_csv", envir = moteur, inherits = FALSE)) pv_refuser("md5_app inutile : le moteur d'avant lit le CSV")
  app <- new.env(parent = moteur); app$journaliser <- function(...) invisible(NULL)
  for (x in parse(f_app, keep.source = FALSE))
    if (is.call(x) && identical(x[[1L]], as.name("<-")) &&
        as.character(x[[2L]])[1L] %in% c("lire_tableau", "MESSAGE_ILLISIBLE")) eval(x, app)
  if (!is.function(app$lire_tableau)) pv_refuser("lire_tableau() introuvable dans l'app.R d'avant")
  list(moteur = moteur, lire = function(f) {
    r <- suppressWarnings(app$lire_tableau(f, FALSE))
    if (is.null(r$erreur)) r$df else stop(r$erreur, call. = FALSE)
  })
}
# Essai d'un cas k = list(voie, objet, fichiers) par un lecteur : list(lu,
# tableau, resultat, T, sigma, motif, motive). motive : erreur de classe
# usp_refus_lecture. Un refus de l'interpretation ou du calcul garde lu = TRUE.
essayer <- function(L, k) {
  m <- L$moteur; mw <- k$objet == "triangle"
  vide <- list(lu = FALSE, tableau = NULL, resultat = NULL, T = NA_character_, sigma = NA_real_, motif = NA_character_, motive = FALSE)
  lu <- tryCatch(if (k$voie == "vecteur") suppressWarnings(m$usp_charger(k$fichiers[1L], k$fichiers[2L], sep = k$sep, dec = k$dec))
                 else L$lire(k$fichiers), error = identity)
  if (inherits(lu, "error")) {
    # Chemins temporaires retires du motif : le releve se rejoue a l'identique.
    vide$motif <- gsub(paste0(DOSSIER, "/"), "", conditionMessage(lu), fixed = TRUE)
    vide$motive <- inherits(lu, "usp_refus_lecture"); return(vide)
  }
  r <- utils::modifyList(vide, list(lu = TRUE, tableau = lu))
  if (k$objet == "table") return(r)
  v <- if (k$voie == "vecteur") list(ok = TRUE, xt = lu$x, yt = lu$y) else
    if (mw) m$engine_lire_triangle(lu) else m$engine_lire_donnees_csv(lu)
  if (!v$ok) { r$motif <- paste(v$erreurs, collapse = " "); return(r) }
  commun <- list(segment = 1, annexe = "II", B = B_MESURE, seed = GRAINE, date_reference = OT$DATE_REFERENCE_TESTS)
  res <- OT$nettoyer(suppressWarnings(do.call(m$run_engine, c(commun, if (mw) list(methode = "reserve2", triangle = v$triangle) else
    list(methode = "premium", nature_donnees = "brutes", xt = v$xt, yt = v$yt)))))
  r["resultat"] <- list(res)
  r$T <- if (mw) paste(dim(v$triangle), collapse = " \u00d7 ") else as.character(length(v$xt))
  if (isTRUE(res$ok)) r$sigma <- res$parametre_final$sigma_usp else r$motif <- paste(res$validation$erreurs, collapse = " ")
  r
}

# --- Section #717 : lecture d'un CSV --------------------------------------------------
section_717 <- function(AVANT, APRES) {
  # Ecriture en octets : le fichier essaye est le meme sur tout systeme.
  ecrire <- function(nom, o) {
    f <- file.path(DOSSIER, nom)
    writeBin(if (is.raw(o)) o else charToRaw(paste0(paste(o, collapse = "\n"), "\n")), f); f
  }
  n_f <- 0L
  app <- function(type, objet, o, ...) { n_f <<- n_f + 1L
    list(type = type, voie = "application", objet = objet, fichiers = ecrire(sprintf("f%02d.csv", n_f), o), ...) }
  vec <- function(type, ox, oy, sep = ",", dec = ".", ...) { n_f <<- n_f + 1L
    list(type = type, voie = "vecteur", objet = "series", sep = sep, dec = dec, ...,
         fichiers = c(ecrire(sprintf("x%02d.csv", n_f), ox), ecrire(sprintf("y%02d.csv", n_f), oy))) }
  existant <- function(type, objet, f) list(type = type, voie = "application", objet = objet, fichiers = f)
  octets <- function(l) charToRaw(paste0(paste(l, collapse = "\n"), "\n"))
  modifier_ligne <- function(l, k, de, vers) {
    if (!grepl(de, l[k], fixed = TRUE)) pv_refuser("faute non posee : ", de, " absent de la ligne ", k)
    l[k] <- sub(de, vers, l[k], fixed = TRUE); l
  }
  don <- function(n) file.path(RACINE, "tests", "donnees", n)
  L <- readLines(don("donnees_ln.csv")); TRI <- readLines(don("triangle_mw.csv"))
  colonnes <- strsplit(L, ",", fixed = TRUE)
  if (length(L) != 9L || any(lengths(colonnes) != 3L)) pv_refuser("donnees_ln.csv : 9 lignes de 3 valeurs attendues")
  X <- vapply(colonnes[-1L], `[`, "", 2L); Y <- vapply(colonnes[-1L], `[`, "", 3L)
  NOTE <- paste0(L, c(",note", rep(",stable", 8L)))
  SANS_T <- sub("^[^,]*,", "", NOTE)
  EFF <- c("xt,yt,effectif", paste(X, Y, 41:48, sep = ","))

  # Exports de l'outil : engine_ecrire_csv() (donnees) et write.csv() (tables),
  # ecrits par le moteur d'avant.
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_csv(d, f); f }
  lire_ref <- function(n) utils::read.csv(don(n))
  dix_sept <- lire_ref("donnees_ln.csv"); dix_sept$xt <- dix_sept$xt / 3; dix_sept$yt <- dix_sept$yt / 3
  res <- essayer(AVANT, existant("sain", "series", don("donnees_ln.csv")))$resultat
  f_tests <- file.path(DOSSIER, "tests.csv"); f_calib <- file.path(DOSSIER, "calibration.csv")
  utils::write.csv(AVANT$moteur$engine_table_tests(res), f_tests, row.names = FALSE, fileEncoding = "UTF-8")
  utils::write.csv(res$calibration, f_calib, row.names = FALSE, fileEncoding = "UTF-8")

  rev1 <- file.path(RACINE, "docs", "revues", "20261129-a5-cloture", "mesures", "pa3")
  CAS <- list(
    # Fichiers du depot.
    "`tests/donnees/donnees_ln.csv`" = existant("sain", "series", don("donnees_ln.csv")),
    "`tests/donnees/donnees_ln_interieur.csv`" = existant("sain", "series", don("donnees_ln_interieur.csv")),
    "`tests/donnees/triangle_mw.csv`" = existant("sain", "triangle", don("triangle_mw.csv")),
    "`tests/donnees/triangle_mw_trapeze.csv`" = existant("sain", "triangle", don("triangle_mw_trapeze.csv")),
    "`tests/donnees/triangle_mw_volatil.csv`" = existant("sain", "triangle", don("triangle_mw_volatil.csv")),
    "`series_10.csv` (revue du 29/11/2026)" = existant("sain", "series", file.path(rev1, "series_10.csv")),
    "`tri_x13.csv` (revue du 29/11/2026)" = existant("sain", "triangle", file.path(rev1, "tri_x13.csv")),
    "`tri_x16.csv` (revue du 29/11/2026)" = existant("sain", "triangle", file.path(rev1, "tri_x16.csv")),
    "`trapeze_degenere.csv` (revue du 26/12/2026)" = existant("sain", "triangle", file.path(
      RACINE, "docs", "revues", "20261226-revue-version-4.0.0-2", "mesures", "interface", "trapeze_degenere.csv")),
    # Exports de l'outil.
    "export des s\u00e9ries, 17 chiffres" = existant("sain", "series", exporte(dix_sept, "e1.csv")),
    "export du triangle" = existant("sain", "triangle", exporte(lire_ref("triangle_mw.csv"), "e2.csv")),
    "export du trap\u00e8ze" = existant("sain", "triangle", exporte(lire_ref("triangle_mw_trapeze.csv"), "e3.csv")),
    "export d'une note \u00e0 guillemets et virgules" = existant("sain", "series", exporte(cbind(
      lire_ref("donnees_ln.csv"), note = c("tuyau de 5\"", "a, b", "", "6\" ; 7\"", "c", "d", "e", "f")), "e4.csv")),
    "export de la table des tests" = existant("sain", "table", f_tests),
    "export de la calibration" = existant("sain", "table", f_calib),
    # Formes legitimes.
    "fins de ligne CRLF" = app("sain", "series", charToRaw(paste0(L, "\r\n", collapse = ""))),
    "fins de ligne CR" = app("sain", "series", charToRaw(paste0(L, "\r", collapse = ""))),
    "sans fin de ligne finale" = app("sain", "series", charToRaw(paste(L, collapse = "\n"))),
    "marque UTF-8 en t\u00eate (BOM)" = app("sain", "series", c(as.raw(c(0xef, 0xbb, 0xbf)), octets(L))),
    "en-t\u00eate \u00ab ann\u00e9e \u00bb en Windows-1252" = app("sain", "series", c(charToRaw("t,xt,yt,ann"), as.raw(0xe9), octets(c("e", paste0(L[-1L], ",2020"))))),
    "lignes vides et ligne de blancs en fin de fichier" = app("sain", "series", c(L, "", "  ", "")),
    "colonne de fin vide, sans en-t\u00eate" = app("sain", "series", paste0(L, ",")),
    "colonne nomm\u00e9e en plus" = app("sain", "series", NOTE),
    "ligne vide au milieu (refus\u00e9e par `engine_lire_donnees_csv()`, avant comme apr\u00e8s)" = app("sain", "series", append(L, "", 5L)),
    "vecteurs en colonne, avec en-t\u00eate" = vec("sain", c("x", X), c("y", Y)),
    "vecteurs en ligne" = vec("sain", paste(X, collapse = ","), paste(Y, collapse = ",")),
    "vecteurs, s\u00e9parateur \u00ab ; \u00bb, virgule d\u00e9cimale" = vec("sain", sub(".", ",", X, fixed = TRUE), sub(".", ",", Y, fixed = TRUE), sep = ";", dec = ","),
    # Lus avec une valeur fausse.
    "note `5\" tuyau`, ligne 6" = app("fautif", "series", modifier_ligne(NOTE, 6L, "stable", "5\" tuyau"),
      avant = "faux", motif = "nombre impair de guillemets", sans_faute = "colonne nomm\u00e9e en plus"),
    "notes `5\"` et `6\"`, lignes 3 et 6, sans colonne t" = app("fautif", "series",
      modifier_ligne(modifier_ligne(SANS_T, 3L, "stable", "5\" tuyau"), 6L, "stable", "6\" tuyau"),
      avant = "faux", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 3 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "notes `5\"` et `6\"`, lignes 7 et 9" = app("fautif", "series",
      modifier_ligne(modifier_ligne(NOTE, 7L, "stable", "5\" tuyau"), 9L, "stable", "6\" tuyau"),
      avant = "faux", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 7 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "octet nul dans `118.41`, ligne 6" = app("fautif", "series", local({
      z <- octets(modifier_ligne(L, 6L, "118.41", "118@.41")); z[z == charToRaw("@")] <- as.raw(0); z }),
      avant = "faux", motif = "octet nul (octet ", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "xt absent de la ligne 8, colonne en plus : ligne plus courte" = app("fautif", "series", modifier_ligne(EFF, 8L, paste0(X[7L], ","), ""),
      avant = "faux", motif = "la ligne 1 du fichier compte 3 valeur(s)", sans_faute = "colonne nomm\u00e9e en plus"),
    "vecteurs, virgule d\u00e9cimale d\u00e8s la ligne 7" = vec("fautif",
      c("x", 104, 102, 109, 115, 118, "121,28", "132,40", "131,22"), c("y", 69, 77, 83, 95, 89, "70,22", "78,89", "117,37"),
      avant = "faux", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "vecteurs, m\u00eames valeurs, point d\u00e9cimal"),
    # Lus justement.
    "note de deux lignes, ligne 5" = app("fautif", "series", modifier_ligne(NOTE, 5L, "stable", "\"deux\nlignes\""),
      avant = "juste", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 5 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "titre de colonne sur deux lignes" = app("fautif", "series", modifier_ligne(NOTE, 1L, "note", "\"note\ninterne\""),
      avant = "juste", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 1 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "note omise avec sa virgule, ligne 8" = app("fautif", "series", modifier_ligne(NOTE, 8L, ",stable", ""),
      avant = "juste", motif = "la ligne 1 du fichier compte 4 valeur(s)", sans_faute = "colonne nomm\u00e9e en plus"),
    "triangle sans les virgules de fin de ligne" = app("fautif", "triangle", sub(",+$", "", TRI),
      avant = "juste", motif = "la ligne 1 du fichier compte 9 valeur(s)", sans_faute = "`tests/donnees/triangle_mw.csv`"),
    "vecteurs, virgule en trop \u00e0 la derni\u00e8re ligne" = vec("fautif", replace(c("x", X), 9L, paste0(X[8L], ",")), c("y", Y),
      avant = "juste", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "vecteurs en colonne, avec en-t\u00eate"),
    # Deja refuses.
    "virgule d\u00e9cimale, ligne 7" = app("fautif", "series", modifier_ligne(L, 7L, "121.28", "121,28"),
      avant = "refuse", motif = "la ligne 1 du fichier compte 3 valeur(s)", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "s\u00e9parateur \u00ab ; \u00bb, virgule d\u00e9cimale" = app("fautif", "series", chartr(".,", ",;", L),
      avant = "refuse", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "ligne 1 vide" = app("fautif", "series", c("", L),
      avant = "refuse", motif = "Ligne 1 du fichier sans aucune valeur", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "texte Unicode (UTF-16)" = app("fautif", "series", c(as.raw(c(0xff, 0xfe)), as.raw(rbind(as.integer(octets(L)), 0L))),
      avant = "refuse", motif = "octet nul (octet ", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    # Lu faux avant, juste apres.
    "vecteurs en ligne sous leurs ann\u00e9es, six lignes de blancs au-dessus" = vec("corrige",
      c(rep("  ", 6L), paste(2017:2024, collapse = ","), paste(X, collapse = ",")),
      c(rep("  ", 6L), paste(2017:2024, collapse = ","), paste(Y, collapse = ",")), sans_faute = "vecteurs en ligne"),
    # Reference du cas des vecteurs a virgule decimale.
    "vecteurs, m\u00eames valeurs, point d\u00e9cimal" = vec("sain",
      c("x", 104, 102, 109, 115, 118, 121.28, "132.40", 131.22), c("y", 69, 77, 83, 95, 89, 70.22, 78.89, 117.37)))

  presque_vide <- function(a) is.null(a$tableau) || !length(a$tableau) || !length(a$tableau[[1L]]) ||
    (is.finite(a$sigma) && n_feuilles(a$resultat) < N_FEUILLES_MIN)
  juger_sain <- function(a, b) {
    e <- motifs("lecture refusee avant" = !isTRUE(a$lu), "lecture refusee apres" = !isTRUE(b$lu))
    if (length(e)) return(e)
    e <- motifs("tableau ou resultat presque vide" = presque_vide(a) || presque_vide(b))
    if (length(e)) return(e)
    motifs("tableaux lus differents" = !identical(a$tableau, b$tableau),
           "resultats ou motifs differents" = !identical(a[c("resultat", "T", "sigma", "motif")], b[c("resultat", "T", "sigma", "motif")]))
  }
  # ref : essai d'apres du fichier sans la faute.
  juger_fautif <- function(a, b, ref, avant, motif) {
    e <- motifs("fichier sans la faute sans sigma_USP" = !is.finite(ref$sigma))
    if (length(e)) return(e)
    etat <- if (!is.finite(a$sigma)) "refuse" else if (identical(a$sigma, ref$sigma)) "juste" else "faux"
    e <- motifs("etat d'avant autre que declare" = !identical(etat, avant),
                "lu apres" = isTRUE(b$lu))
    if (isTRUE(b$lu)) return(e)
    c(e, motifs("refus sans la classe usp_refus_lecture" = !isTRUE(b$motive),
                "motif de refus inattendu" = !grepl(motif, b$motif, fixed = TRUE)))
  }
  juger_corrige <- function(a, b, ref) motifs(
    "sigma_USP d'avant absent ou deja juste" = !is.finite(a$sigma) || identical(a$sigma, ref$sigma),
    "sigma_USP d'apres faux" = !is.finite(b$sigma) || !identical(b$sigma, ref$sigma))

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]]))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  du_type <- function(t) noms[vapply(CAS, `[[`, "", "type") == t]
  juger_cas <- function(n) { k <- CAS[[n]]; switch(k$type,
    sain = juger_sain(A(n), P(n)),
    fautif = juger_fautif(A(n), P(n), P(k$sans_faute), k$avant, k$motif),
    corrige = juger_corrige(A(n), P(n), P(k$sans_faute))) }
  releve <- function(ns) unlist(lapply(ns, function(n) relever(n, juger_cas(n))))
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  SAINS <- du_type("sain"); FAUTIFS <- du_type("fautif")
  etat <- vapply(CAS[FAUTIFS], `[[`, "", "avant")
  blocs <- list(
    "fichiers sains : tableau lu et r\u00e9sultat identiques au bit" = list(n = length(SAINS), attendu = 28L, echecs = releve(SAINS)),
    "dont fichiers sains \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 25L, echecs = NULL),
    "fichiers fautifs, lus faux avant : refus\u00e9s" = list(n = sum(etat == "faux"), attendu = 6L, echecs = releve(FAUTIFS[etat == "faux"])),
    "fichiers fautifs, lus justement avant : refus\u00e9s" = list(n = sum(etat == "juste"), attendu = 5L, echecs = releve(FAUTIFS[etat == "juste"])),
    "fichiers fautifs, d\u00e9j\u00e0 refus\u00e9s : refus\u00e9s" = list(n = sum(etat == "refuse"), attendu = 4L, echecs = releve(FAUTIFS[etat == "refuse"])),
    "fichier lu faux avant, juste apr\u00e8s" = list(n = length(du_type("corrige")), attendu = 1L, echecs = releve(du_type("corrige"))))

  # Cas negatifs : essais reels alteres d'une seule chose, ou pris l'un pour l'autre.
  n0 <- "`tests/donnees/donnees_ln.csv`"; nf <- FAUTIFS[1L]; kf <- CAS[[nf]]; nc <- du_type("corrige")
  fautif <- function(a = A(nf), b = P(nf), ref = P(kf$sans_faute), avant = kf$avant, motif = kf$motif)
    juger_fautif(a, b, ref, avant, motif)
  negatifs <- list(
    "fichier fautif jug\u00e9 comme sain" = neg("lecture refusee apres", juger_sain(A(nf), P(nf))),
    "refus d'avant jug\u00e9 comme sain" = neg("lecture refusee avant", juger_sain(P(nf), P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "tableau", A(n0)$tableau[0L, ]), modifier(P(n0), "tableau", P(n0)$tableau[0L, ]))),
    "r\u00e9sultats r\u00e9duits \u00e0 leur \u03c3_USP" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "resultat", NULL), modifier(P(n0), "resultat", NULL))),
    "une cellule lue autrement" = neg("tableaux lus differents",
      juger_sain(A(n0), modifier(P(n0), list("tableau", "xt", 7L), "121.29"))),
    "une p-value d\u00e9cal\u00e9e de deux \u00e9carts machine" = neg("resultats ou motifs differents", local({
      p <- which(vapply(P(n0)$resultat$tests, function(t) is.finite(t$p_retenue), NA))[1L]
      juger_sain(A(n0), modifier(P(n0), list("resultat", "tests", p, "p_retenue"),
                                 P(n0)$resultat$tests[[p]]$p_retenue * (1 + 2 * .Machine$double.eps))) })),
    "fichier fautif lu apr\u00e8s comme avant" = neg("lu apres", fautif(b = A(nf))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", fautif(avant = "juste")),
    "refus rendu par une erreur ordinaire" = neg("refus sans la classe usp_refus_lecture", fautif(b = modifier(P(nf), "motive", FALSE))),
    "refus au motif d'une autre faute" = neg("motif de refus inattendu", fautif(b = P("virgule d\u00e9cimale, ligne 7"))),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", fautif(ref = P(nf))),
    "correction : essai d'avant des deux c\u00f4t\u00e9s" = neg("sigma_USP d'apres faux", juger_corrige(A(nc), A(nc), P(CAS[[nc]]$sans_faute))),
    "correction : essai d'apr\u00e8s des deux c\u00f4t\u00e9s" = neg("sigma_USP d'avant absent ou deja juste", juger_corrige(P(nc), P(nc), P(CAS[[nc]]$sans_faute))))
  temoins <- list(juger_sain(A(n0), P(n0)), fautif(), juger_corrige(A(nc), P(nc), P(CAS[[nc]]$sans_faute)))

  # Mise en forme.
  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else if (e$lu && is.na(e$motif)) "lu (table, sans calcul)" else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  cite <- function(e) if (is.na(e$motif)) "\u2014" else gsub("|", "\\|", e$motif, fixed = TRUE)
  # Premiere proposition du motif ; textes complets au paragraphe 6.
  court <- function(e) sub(" ; .*$", "", cite(e))
  voie <- function(n) if (CAS[[n]]$voie == "vecteur") "`usp_charger()`" else "application, README"
  table_fautifs <- function(ns) c(
    entete("Fichier", "Voie", "T avant", "\u03c3_USP avant", "\u03c3_USP sans la faute", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(ns, function(n) ligne_md(n, voie(n), Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10),
                                    paste0(resultat(P(n)), if (P(n)$lu) sprintf(" (T = %s)", Tn(P(n)))), court(P(n))), ""), "")
  # Un fichier par motif attendu (premiers mots), dans l'ordre des paragraphes.
  complets <- FAUTIFS[!duplicated(substr(vapply(CAS[FAUTIFS], `[[`, "", "motif"), 1L, 12L))]
  lignes <- c(
    "## Ce qui change",
    "",
    "Un fichier CSV dont les lignes ne se lisent pas une \u00e0 une est refus\u00e9, par un motif propre : octet nul, nombre impair de guillemets, cellule \u00e9tendue sur plusieurs lignes, ligne plus longue ou plus courte que la premi\u00e8re. Avant, une partie de ces fichiers \u00e9tait lue avec des ann\u00e9es perdues, ajout\u00e9es ou fausses, sans message (paragraphe 1).",
    "",
    "**Deux points \u00e0 regarder** : des fichiers lus justement jusqu'ici sont refus\u00e9s aussi (paragraphe 2) ; un fichier lu faux est maintenant lu juste (paragraphe 4).",
    "",
    "Les fichiers sains sont lus comme avant et donnent le m\u00eame r\u00e9sultat au bit : \u03c3_USP, p-values et verdicts (paragraphe 5).",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "", table_fautifs(FAUTIFS[etat == "faux"]),
    "## 2. Lus justement avant, refus\u00e9s apr\u00e8s", "",
    "La r\u00e8gle ne distingue pas ces fichiers de ceux du paragraphe 1 : une ligne plus courte peut avoir perdu une valeur du milieu, et deux guillemets isol\u00e9s ont la forme d'une note de deux lignes.", "",
    table_fautifs(FAUTIFS[etat == "juste"]),
    "## 3. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
    paste("Motif avant, le m\u00eame pour tous :", paste(unique(vapply(FAUTIFS[etat == "refuse"], function(n) cite(A(n)), "")), collapse = " / ")), "",
    entete("Fichier", "Motif apr\u00e8s (d\u00e9but)"),
    vapply(FAUTIFS[etat == "refuse"], function(n) ligne_md(n, court(P(n))), ""), "",
    "## 4. Lu faux avant, juste apr\u00e8s", "", table_fautifs(nc),
    "Avant, `read.csv()` comptait les colonnes sur les cinq premi\u00e8res lignes, de blancs : les ann\u00e9es et les valeurs \u00e9taient lues bout \u00e0 bout.", "",
    "## 5. Fichiers sains", "",
    entete("Fichier", "Voie", "T avant", "\u03c3_USP avant", "T apr\u00e8s", "\u03c3_USP apr\u00e8s", "Tableau lu identique", "R\u00e9sultat identique"),
    vapply(SAINS, function(n) ligne_md(n, voie(n), Tn(A(n)), resultat(A(n)), Tn(P(n)), resultat(P(n)),
                                       oui(identical(A(n)$tableau, P(n)$tableau)), oui(identical(A(n)$resultat, P(n)$resultat) && identical(A(n)$motif, P(n)$motif))), ""), "",
    "## 6. Textes complets des motifs", "",
    unlist(lapply(complets, function(n) c(sprintf("**%s**", n), "", cite(P(n)), ""))))
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, segment II-1, donn\u00e9es brutes ; triangles : r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_fautif, juger_corrige))
}

# --- Sections ----------------------------------------------------------------------
SECTIONS <- list(
  "717" = list(titre = "lecture d'un CSV, refus d'un fichier dont les lignes ne se lisent pas une \u00e0 une (issue #717)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174", md5_app = "d39c79ca9dec8d34c7c622912589f25c",
               executer = section_717))
if (is.null(ISSUE) || !ISSUE %in% names(SECTIONS))
  pv_refuser("--issue obligatoire, parmi : ", paste(names(SECTIONS), collapse = ", "))
SECTION <- SECTIONS[[ISSUE]]
if (!is.null(OPT[["--avant"]])) {
  SECTION$avant <- OPT[["--avant"]]; SECTION$md5 <- OPT[["--md5-avant"]]
}
if (!grepl("^[0-9a-f]{40}$", SECTION$avant)) pv_refuser("--avant : SHA complet (40 caracteres) attendu")
if (!grepl("^[0-9a-f]{32}$", SECTION$md5)) pv_refuser("--md5-avant : md5 de 32 caracteres attendu")
if (!is.null(SORTIE)) {
  if (!dir.exists(dirname(SORTIE))) pv_refuser("dossier de --sortie introuvable : ", dirname(SORTIE))
  invisible(OT$garde_ecrasement(SORTIE, isTRUE(OPT[["--remplacer"]]), RACINE))
}

# --- Moteurs -----------------------------------------------------------------------
F_AVANT <- file.path(DOSSIER, "engine_avant.R")
F_APP <- file.path(DOSSIER, "app_avant.R")
F_APRES <- file.path(RACINE, "R", "engine.R")
extraire <- function(chemin, vers, md5_attendu) {
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show",
                                            shQuote(paste0(SECTION$avant, ":", chemin))),
                                   stdout = vers, stderr = FALSE))
  if (!identical(as.integer(code), 0L))
    pv_refuser("git show ", SECTION$avant, ":", chemin, " a echoue (clone superficiel ?)")
  if (!identical(md5(vers), md5_attendu))
    pv_refuser("md5 de ", chemin, " d'avant : ", md5(vers), " au lieu de ", md5_attendu)
}
extraire("R/engine.R", F_AVANT, SECTION$md5)
if (!is.null(SECTION$md5_app)) extraire("app.R", F_APP, SECTION$md5_app)
MD5_APRES <- md5(F_APRES)
if (identical(MD5_APRES, SECTION$md5)) pv_refuser("le moteur de l'arbre de travail est celui d'avant")
charger <- function(f) { e <- new.env(parent = globalenv()); charger_moteur(f, dans = e); e }
RES <- SECTION$executer(lecteur(charger(F_AVANT), if (!is.null(SECTION$md5_app)) F_APP),
                        lecteur(charger(F_APRES)))
if (!identical(md5(F_APRES), MD5_APRES)) pv_refuser("moteur modifie en cours de route")

# --- Controles d'ensemble ------------------------------------------------------------
motifs_ecrits <- function(e) if (is.call(e)) c(if (identical(e[[1L]], quote(motifs))) names(e)[-1L],
                                               unlist(lapply(as.list(e), motifs_ecrits)))
MOTIFS <- unique(unlist(lapply(RES$jugements, function(f) motifs_ecrits(body(f)))))
sans_negatif <- setdiff(MOTIFS, unlist(lapply(RES$negatifs, `[[`, "attendu")))
negatifs_ok <- vapply(RES$negatifs, function(x) length(x$attendu) > 0L &&
                        identical(sort(x$attendu), sort(x$obtenu)), logical(1))
blocs_ok <- vapply(RES$blocs, function(b) b$n > 0L && identical(as.integer(b$n), as.integer(b$attendu)) &&
                     !length(b$echecs), logical(1))
temoins_ok <- lengths(RES$temoins) == 0L
OK <- length(blocs_ok) > 0L && all(blocs_ok) && length(temoins_ok) > 0L && all(temoins_ok) &&
  length(negatifs_ok) > 0L && all(negatifs_ok) && length(MOTIFS) > 0L && !length(sans_negatif)
ECHECS <- c(unlist(lapply(names(RES$blocs), function(n) if (!blocs_ok[[n]])
              c(sprintf("%s : %d cas pour %d attendus", n, RES$blocs[[n]]$n, RES$blocs[[n]]$attendu), RES$blocs[[n]]$echecs))),
            relever("t\u00e9moin", unlist(RES$temoins)),
            unlist(lapply(names(RES$negatifs)[!negatifs_ok], function(n)
              sprintf("cas n\u00e9gatif \u00ab %s \u00bb : rendu %s", n, paste(RES$negatifs[[n]]$obtenu, collapse = " ; ")))),
            relever("motif sans cas n\u00e9gatif", sans_negatif))
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
out <- c(
  paste("# Tableau avant / apr\u00e8s \u2014", SECTION$titre),
  "",
  RES$lignes,
  "## Contr\u00f4les",
  "",
  entete("Contr\u00f4le", "Cas", "R\u00e9sultat"),
  vapply(names(RES$blocs), function(n) ligne_md(n, sprintf("%d / %d attendus", RES$blocs[[n]]$n, RES$blocs[[n]]$attendu),
                                                if (blocs_ok[[n]]) "tenu" else "\u00c9CHEC"), ""),
  ligne_md("T\u00e9moins des cas n\u00e9gatifs (entr\u00e9es non alt\u00e9r\u00e9es, aucun motif)", length(temoins_ok), oui(all(temoins_ok))),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s (motifs rendus exactement \u00e9gaux aux attendus)", length(negatifs_ok), oui(all(negatifs_ok))),
  ligne_md("Motifs de jugement couverts par un cas n\u00e9gatif", length(MOTIFS), oui(!length(sans_negatif))),
  "",
  entete("Alt\u00e9ration", "Motifs attendus", "D\u00e9tect\u00e9e"),
  vapply(names(RES$negatifs), function(n)
    ligne_md(n, paste(RES$negatifs[[n]]$attendu, collapse = " ; "), oui(negatifs_ok[[n]])), ""),
  "",
  "## Provenance",
  "",
  entete("Grandeur", "Valeur"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R %s` (racine du d\u00e9p\u00f4t)",
                               paste(ARGS, collapse = " "))),
  ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SECTION$avant, md5(F_AVANT))),
  if (!is.null(SECTION$md5_app))
    ligne_md("Lecture d'avant", sprintf("`lire_tableau()` d'`app.R` au m\u00eame commit, md5 `%s`", md5(F_APP))),
  ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de l'arbre de travail, md5 `%s` (le relev\u00e9 ne vaut que pour ce fichier)", MD5_APRES)),
  ligne_md("Autres fichiers (arbre de travail)", paste(vapply(
    c("R/charger_moteur.R", "tests/outils_tests.R", "tests/tableau_lecture_fichiers.R"),
    function(f) sprintf("`%s` md5 `%s`", f, md5(file.path(RACINE, f))), ""), collapse = " ; ")),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_lecture_fichiers.R", RACINE))),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string, utils::sessionInfo()$running, blas)),
  ligne_md("Param\u00e8tres", RES$parametres),
  ligne_md("Processus, dur\u00e9e", sprintf("%d ; %.0f s", COEURS, as.numeric(difftime(Sys.time(), t_debut, units = "secs")))),
  "",
  if (length(ECHECS)) c("## \u00c9checs", "", paste("-", ECHECS), ""),
  if (OK) "CONTROLES OK" else "CONTROLES ECHEC")
out <- enc2utf8(unname(out))
writeLines(out, useBytes = TRUE)
if (!is.null(SORTIE)) {
  if (OK) {
    con <- file(SORTIE, open = "wb")
    writeLines(out, con, useBytes = TRUE)
    close(con)
    message("Ecrit : ", SORTIE)
  } else message("Controles en echec : ", SORTIE, " n'est pas ecrit.")
}
unlink(DOSSIER, recursive = TRUE)
quit(status = if (OK) 0L else 1L)
