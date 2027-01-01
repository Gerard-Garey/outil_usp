###############################################################################
#  tests/tableau_lecture_fichiers.R  --  TABLEAUX AVANT / APRES DE LA BRANCHE
#  C2-3 (lecture des fichiers) : une section par issue (#717 a #721), et une
#  seconde pour #718 (718-colonne-en-plus) ; puis #749 et #764 (troisieme revue
#  de la version 4.0.0)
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
#    - sections suivantes : meme moteur d'avant, a3d7f5c2, seul atteignable
#      depuis main tant que la branche n'est pas fusionnee. L'effet des issues
#      deja entrees peut donc s'y meler : chaque section controle qu'il ne le
#      fait pas (#718 : tableau lu identique au bit, avant et apres, pour chaque
#      fichier ; seule l'interpretation differe) ou dit en quoi il le fait ;
#    - 718-colonne-en-plus : meme moteur d'avant ; tableau lu identique au bit,
#      et la regle passe apres les autres de #718 : un refus a son motif n'est du
#      a aucune autre. L'exception (regle = "annees") a son paragraphe ;
#    - rejeu : git worktree add --detach DOSSIER COMMIT_DE_L_ISSUE, puis la
#      commande imprimee au paragraphe Provenance, lancee dans DOSSIER.
#
#  Section #717 (lecture d'un CSV). Une ligne par fichier essaye, trois types :
#    sain : lu avant et apres, tableau et resultat de run_engine() identical() ;
#    refuse_apres : refuse apres, par une erreur de classe usp_refus_lecture et par le
#      motif attendu ; etat d'avant declare et controle : "faux" (sigma_USP
#      rendu, different de celui du fichier sans la faute), "juste" (egal au
#      bit), "refuse" ;
#    corrige : sigma_USP faux avant, juste apres.
#  Voies : "application" (lecture, engine_lire_donnees_csv() ou
#  engine_lire_triangle(), run_engine()) ; "vecteur" (deux fichiers, une serie
#  chacun, lus par usp_charger(), puis run_engine()).
#
#  Section #718 (en-tetes des annees de developpement d'un triangle), CSV et
#  classeur (voie "classeur", engine_lire_xlsx()) :
#    sain : tableau, resultat et avertissements de lecture identical() ;
#    averti : de meme, a l'avertissement des millesimes pres ;
#    refuse_inchange : refuse avant comme apres, au meme motif ;
#    refuse_apres : refuse apres par le motif des en-tetes, ou par celui de la
#      colonne d'annees sous un autre en-tete que i (regle = "annees") ; etat
#      d'avant declare et controle comme au #717.
#
#  Section 718-colonne-en-plus (total, primes, charge ultime... a cote d'un
#  triangle ; seconde extension de #718), CSV et classeur :
#    sain : tableau, resultat et avertissements de lecture identical() ;
#    refuse_apres : refuse apres par le motif de la colonne en plus, aux positions
#      declarees ; etat d'avant declare et controle comme au #717 ("juste" :
#      sigma_USP egal au bit a celui du meme fichier, colonne renommee) ;
#    limite : sigma_USP faux, identique avant et apres.
#  Depuis cette regle, la phrase de la section #718 sur les annees non
#  consecutives ne vaut plus que si aucun autre en-tete ne porte de chiffre ;
#  elle est gardee, le tableau vise la portant.
#
#  Section #719 (integrite de l'archive d'un classeur), voie "classeur" :
#    sain : corpus, exports de l'outil, formes d'archive legitimes ; identical() ;
#    refuse_apres : comme au #717, motif de #719. Classeurs alteres par
#      remplacement d'octets dans une archive non compressee (commande zip) ;
#    bits : chaque bit du flux compresse d'une feuille, change seul, lu par les
#      deux moteurs.
#
#  Section #720 (feuille a lire masquee), voie "classeur" :
#    sain : corpus, exports de l'outil, classeur d'une feuille ; identical() ;
#    nomme : plusieurs feuilles, la premiere feuille de calcul visible ; de
#      meme, a l'attribut "feuille_lue" du tableau pres ;
#    refuse_apres : comme au #717, motif de #720.
#
#  Section #721 (tabulation et saut de ligne ecrits &#9; et &#10;), voie
#  "classeur" ; chaque texte dans deux fichiers, en reference et en clair :
#    sain, clair : corpus, exports, textes en clair ; identical(), a l'attribut
#      "feuille_lue" de #720 pres ;
#    admis : refuse avant par la regle des references ; apres, tableau,
#      resultat et motif identical() a ceux du fichier en clair ;
#    refuse : refuse avant et apres, meme reference citee.
#
#  Section #749 (lignes et colonnes masquees), voie "classeur" ; moteur d'avant
#  f6c08ce5 (main), seul ecart de l'arbre #749 :
#    sain : corpus, exports de l'outil, masquages sans effet ; identical() ;
#    note : colonne masquee non lue ; de meme, a l'attribut "colonnes_masquees"
#      du tableau pres ;
#    refuse_apres : comme au #717, motif exact de #749, a la lecture (ligne,
#      forme) ou a l'interpretation (colonne).
#
#  Section #764 (formules sans resultat enregistre), voie "classeur" ; moteur
#  d'avant AVANT_764 et MD5_AVANT_764, en tete de la section : celui du commit qui
#  precede #764 sur la branche de travail :
#    sain : corpus, exports de l'outil, formules a resultat, meme vide ;
#      identical() ;
#    refuse_apres : comme au #717, motif exact de #764, a la lecture. Les
#      classeurs lus justement avant (cout de la regle) viennent en tete.
#
#  Ajouter une section : un element de SECTIONS nomme par le numero de l'issue
#  (suivi d'un tiret et d'un objet pour une seconde section de la meme issue),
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
#      Rscript tests/tableau_lecture_fichiers.R --issue SECTION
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
# Essai d'un cas k = list(voie, objet, fichiers ; methode d'une serie, primes si
# absente) par un lecteur : list(lu,
# tableau, resultat, T, sigma, motif, motive, avert). avert : avertissements de
# lecture du moteur. objet "table" : lecture seule ; "triangle_lu" : lecture et
# interpretation, sans calcul. motive : erreur de classe
# usp_refus_lecture. Un refus de l'interpretation ou du calcul garde lu = TRUE.
essayer <- function(L, k) {
  m <- L$moteur; mw <- k$objet %in% c("triangle", "triangle_lu")
  vide <- list(lu = FALSE, tableau = NULL, resultat = NULL, T = NA_character_, sigma = NA_real_, motif = NA_character_, motive = FALSE,
               avert = character(0))
  lu <- tryCatch(if (k$voie == "vecteur") suppressWarnings(m$usp_charger(k$fichiers[1L], k$fichiers[2L], sep = k$sep, dec = k$dec))
                 else if (k$voie == "classeur") m$engine_lire_xlsx(k$fichiers) else L$lire(k$fichiers), error = identity)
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
  r$avert <- as.character(v$avertissements_lecture)
  if (k$objet == "triangle_lu") { r["resultat"] <- list(v); return(r) }
  commun <- list(segment = 1, annexe = "II", B = B_MESURE, seed = GRAINE, date_reference = OT$DATE_REFERENCE_TESTS)
  res <- OT$nettoyer(suppressWarnings(do.call(m$run_engine, c(commun, if (mw) list(methode = "reserve2", triangle = v$triangle) else
    if (is.null(k$methode)) list(methode = "premium", nature_donnees = "brutes", xt = v$xt, yt = v$yt) else
      list(methode = k$methode, xt = v$xt, yt = v$yt)))))
  r["resultat"] <- list(res)
  r$T <- if (mw) paste(dim(v$triangle), collapse = " \u00d7 ") else as.character(length(v$xt))
  if (isTRUE(res$ok)) r$sigma <- res$parametre_final$sigma_usp else r$motif <- paste(res$validation$erreurs, collapse = " ")
  r
}

# Jugement d'un fichier lu et calcule de la meme facon avant et apres.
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
# Jugement d'un fichier refuse a la lecture apres. ref : essai d'apres du
# fichier sans la faute.
juger_refuse_apres <- function(a, b, ref, avant, motif) {
  e <- motifs("fichier sans la faute sans sigma_USP" = !is.finite(ref$sigma))
  if (length(e)) return(e)
  etat <- if (!is.finite(a$sigma)) "refuse" else if (identical(a$sigma, ref$sigma)) "juste" else "faux"
  e <- motifs("etat d'avant autre que declare" = !identical(etat, avant),
              "lu apres" = isTRUE(b$lu))
  if (isTRUE(b$lu)) return(e)
  c(e, motifs("refus sans la classe usp_refus_lecture" = !isTRUE(b$motive),
              "motif de refus inattendu" = !grepl(motif, b$motif, fixed = TRUE)))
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
    "note `5\" tuyau`, ligne 6" = app("refuse_apres", "series", modifier_ligne(NOTE, 6L, "stable", "5\" tuyau"),
      avant = "faux", motif = "nombre impair de guillemets", sans_faute = "colonne nomm\u00e9e en plus"),
    "notes `5\"` et `6\"`, lignes 3 et 6, sans colonne t" = app("refuse_apres", "series",
      modifier_ligne(modifier_ligne(SANS_T, 3L, "stable", "5\" tuyau"), 6L, "stable", "6\" tuyau"),
      avant = "faux", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 3 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "notes `5\"` et `6\"`, lignes 7 et 9" = app("refuse_apres", "series",
      modifier_ligne(modifier_ligne(NOTE, 7L, "stable", "5\" tuyau"), 9L, "stable", "6\" tuyau"),
      avant = "faux", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 7 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "octet nul dans `118.41`, ligne 6" = app("refuse_apres", "series", local({
      z <- octets(modifier_ligne(L, 6L, "118.41", "118@.41")); z[z == charToRaw("@")] <- as.raw(0); z }),
      avant = "faux", motif = "octet nul (octet ", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "xt absent de la ligne 8, colonne en plus : ligne plus courte" = app("refuse_apres", "series", modifier_ligne(EFF, 8L, paste0(X[7L], ","), ""),
      avant = "faux", motif = "la ligne 1 du fichier compte 3 valeur(s)", sans_faute = "colonne nomm\u00e9e en plus"),
    "vecteurs, virgule d\u00e9cimale d\u00e8s la ligne 7" = vec("refuse_apres",
      c("x", 104, 102, 109, 115, 118, "121,28", "132,40", "131,22"), c("y", 69, 77, 83, 95, 89, "70,22", "78,89", "117,37"),
      avant = "faux", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "vecteurs, m\u00eames valeurs, point d\u00e9cimal"),
    # Lus justement.
    "note de deux lignes, ligne 5" = app("refuse_apres", "series", modifier_ligne(NOTE, 5L, "stable", "\"deux\nlignes\""),
      avant = "juste", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 5 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "titre de colonne sur deux lignes" = app("refuse_apres", "series", modifier_ligne(NOTE, 1L, "note", "\"note\ninterne\""),
      avant = "juste", motif = "une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 1 ", sans_faute = "colonne nomm\u00e9e en plus"),
    "note omise avec sa virgule, ligne 8" = app("refuse_apres", "series", modifier_ligne(NOTE, 8L, ",stable", ""),
      avant = "juste", motif = "la ligne 1 du fichier compte 4 valeur(s)", sans_faute = "colonne nomm\u00e9e en plus"),
    "triangle sans les virgules de fin de ligne" = app("refuse_apres", "triangle", sub(",+$", "", TRI),
      avant = "juste", motif = "la ligne 1 du fichier compte 9 valeur(s)", sans_faute = "`tests/donnees/triangle_mw.csv`"),
    "vecteurs, virgule en trop \u00e0 la derni\u00e8re ligne" = vec("refuse_apres", replace(c("x", X), 9L, paste0(X[8L], ",")), c("y", Y),
      avant = "juste", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "vecteurs en colonne, avec en-t\u00eate"),
    # Deja refuses.
    "virgule d\u00e9cimale, ligne 7" = app("refuse_apres", "series", modifier_ligne(L, 7L, "121.28", "121,28"),
      avant = "refuse", motif = "la ligne 1 du fichier compte 3 valeur(s)", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "s\u00e9parateur \u00ab ; \u00bb, virgule d\u00e9cimale" = app("refuse_apres", "series", chartr(".,", ",;", L),
      avant = "refuse", motif = "la ligne 1 du fichier compte 1 valeur(s)", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "ligne 1 vide" = app("refuse_apres", "series", c("", L),
      avant = "refuse", motif = "Ligne 1 du fichier sans aucune valeur", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    "texte Unicode (UTF-16)" = app("refuse_apres", "series", c(as.raw(c(0xff, 0xfe)), as.raw(rbind(as.integer(octets(L)), 0L))),
      avant = "refuse", motif = "octet nul (octet ", sans_faute = "`tests/donnees/donnees_ln.csv`"),
    # Lu faux avant, juste apres.
    "vecteurs en ligne sous leurs ann\u00e9es, six lignes de blancs au-dessus" = vec("corrige",
      c(rep("  ", 6L), paste(2017:2024, collapse = ","), paste(X, collapse = ",")),
      c(rep("  ", 6L), paste(2017:2024, collapse = ","), paste(Y, collapse = ",")), sans_faute = "vecteurs en ligne"),
    # Reference du cas des vecteurs a virgule decimale.
    "vecteurs, m\u00eames valeurs, point d\u00e9cimal" = vec("sain",
      c("x", 104, 102, 109, 115, 118, 121.28, "132.40", 131.22), c("y", 69, 77, 83, 95, 89, 70.22, 78.89, 117.37)))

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
    refuse_apres = juger_refuse_apres(A(n), P(n), P(k$sans_faute), k$avant, k$motif),
    corrige = juger_corrige(A(n), P(n), P(k$sans_faute))) }
  releve <- function(ns) unlist(lapply(ns, function(n) relever(n, juger_cas(n))))
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  SAINS <- du_type("sain"); REFUSES <- du_type("refuse_apres")
  etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  blocs <- list(
    "fichiers sains : tableau lu et r\u00e9sultat identiques au bit" = list(n = length(SAINS), attendu = 28L, echecs = releve(SAINS)),
    "dont fichiers sains \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 25L, echecs = NULL),
    "lus faux avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "faux"), attendu = 6L, echecs = releve(REFUSES[etat == "faux"])),
    "lus justement avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "juste"), attendu = 5L, echecs = releve(REFUSES[etat == "juste"])),
    "d\u00e9j\u00e0 refus\u00e9s : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "refuse"), attendu = 4L, echecs = releve(REFUSES[etat == "refuse"])),
    "fichier lu faux avant, juste apr\u00e8s" = list(n = length(du_type("corrige")), attendu = 1L, echecs = releve(du_type("corrige"))))

  # Cas negatifs : essais reels alteres d'une seule chose, ou pris l'un pour l'autre.
  n0 <- "`tests/donnees/donnees_ln.csv`"; nf <- REFUSES[1L]; kf <- CAS[[nf]]; nc <- du_type("corrige")
  refuse_apres <- function(a = A(nf), b = P(nf), ref = P(kf$sans_faute), avant = kf$avant, motif = kf$motif)
    juger_refuse_apres(a, b, ref, avant, motif)
  negatifs <- list(
    "fichier refus\u00e9 apr\u00e8s, jug\u00e9 comme sain" = neg("lecture refusee apres", juger_sain(A(nf), P(nf))),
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
    "fichier \u00e0 refuser, lu apr\u00e8s comme avant" = neg("lu apres", refuse_apres(b = A(nf))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", refuse_apres(avant = "juste")),
    "refus rendu par une erreur ordinaire" = neg("refus sans la classe usp_refus_lecture", refuse_apres(b = modifier(P(nf), "motive", FALSE))),
    "refus au motif d'une autre faute" = neg("motif de refus inattendu", refuse_apres(b = P("virgule d\u00e9cimale, ligne 7"))),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", refuse_apres(ref = P(nf))),
    "correction : essai d'avant des deux c\u00f4t\u00e9s" = neg("sigma_USP d'apres faux", juger_corrige(A(nc), A(nc), P(CAS[[nc]]$sans_faute))),
    "correction : essai d'apr\u00e8s des deux c\u00f4t\u00e9s" = neg("sigma_USP d'avant absent ou deja juste", juger_corrige(P(nc), P(nc), P(CAS[[nc]]$sans_faute))))
  temoins <- list(juger_sain(A(n0), P(n0)), refuse_apres(), juger_corrige(A(nc), P(nc), P(CAS[[nc]]$sans_faute)))

  # Mise en forme.
  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else if (e$lu && is.na(e$motif)) "lu (table, sans calcul)" else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  cite <- function(e) if (is.na(e$motif)) "\u2014" else gsub("|", "\\|", e$motif, fixed = TRUE)
  # Premiere proposition du motif ; textes complets au paragraphe 6.
  court <- function(e) sub(" ; .*$", "", cite(e))
  voie <- function(n) if (CAS[[n]]$voie == "vecteur") "`usp_charger()`" else "application, README"
  table_refuses <- function(ns) c(
    entete("Fichier", "Voie", "T avant", "\u03c3_USP avant", "\u03c3_USP sans la faute", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(ns, function(n) ligne_md(n, voie(n), Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10),
                                    paste0(resultat(P(n)), if (P(n)$lu) sprintf(" (T = %s)", Tn(P(n)))), court(P(n))), ""), "")
  # Un fichier par motif attendu (premiers mots), dans l'ordre des paragraphes.
  complets <- REFUSES[!duplicated(substr(vapply(CAS[REFUSES], `[[`, "", "motif"), 1L, 12L))]
  lignes <- c(
    "## Ce qui change",
    "",
    "Un fichier CSV dont les lignes ne se lisent pas une \u00e0 une est refus\u00e9, par un motif propre : octet nul, nombre impair de guillemets, cellule \u00e9tendue sur plusieurs lignes, ligne plus longue ou plus courte que la premi\u00e8re. Avant, une partie de ces fichiers \u00e9tait lue avec des ann\u00e9es perdues, ajout\u00e9es ou fausses, sans message (paragraphe 1).",
    "",
    "**Deux points \u00e0 regarder** : des fichiers lus justement jusqu'ici sont refus\u00e9s aussi (paragraphe 2) ; un fichier lu faux est maintenant lu juste (paragraphe 4).",
    "",
    "Les fichiers sains sont lus comme avant et donnent le m\u00eame r\u00e9sultat au bit : \u03c3_USP, p-values et verdicts (paragraphe 5).",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "", table_refuses(REFUSES[etat == "faux"]),
    "## 2. Lus justement avant, refus\u00e9s apr\u00e8s", "",
    "La r\u00e8gle ne distingue pas ces fichiers de ceux du paragraphe 1 : une ligne plus courte peut avoir perdu une valeur du milieu, et deux guillemets isol\u00e9s ont la forme d'une note de deux lignes.", "",
    table_refuses(REFUSES[etat == "juste"]),
    "## 3. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
    paste("Motif avant, le m\u00eame pour tous :", paste(unique(vapply(REFUSES[etat == "refuse"], function(n) cite(A(n)), "")), collapse = " / ")), "",
    entete("Fichier", "Motif apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, court(P(n))), ""), "",
    "## 4. Lu faux avant, juste apr\u00e8s", "", table_refuses(nc),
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
       jugements = list(juger_sain, juger_refuse_apres, juger_corrige))
}

# --- Section #718 : en-tetes des annees de developpement d'un triangle ------------------
section_718 <- function(AVANT, APRES) {
  n_f <- 0L
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  # l : lignes CSV ; memes octets sur tout systeme.
  csv <- function(type, l, ...) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("t%02d.csv", n_f))
    writeBin(charToRaw(paste0(paste(l, collapse = "\n"), "\n")), f)
    list(type = type, voie = "application", objet = "triangle", fichiers = f, ...)
  }
  # Classeur ecrit par le moteur d'avant depuis les memes lignes : cellules et
  # en-tetes ; les en-tetes numeriques deviennent des cellules nombre, comme dans
  # un tableur (l'ecrivain du moteur les ecrit en texte).
  classeur <- function(type, l, ...) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("t%02d.xlsx", n_f)); d <- file.path(DOSSIER, sprintf("x%02d", n_f))
    z <- utils::read.csv(text = l, check.names = FALSE)
    AVANT$moteur$engine_ecrire_xlsx(z, f); utils::unzip(f, exdir = d); unlink(f)
    p <- file.path(d, "xl", "worksheets", "sheet1.xml")
    x <- paste(readLines(p, warn = FALSE), collapse = "\n")
    y <- gsub("(<c r=\"[A-Z]+1\") t=\"inlineStr\"><is><t>([0-9.]+)</t></is></c>", "\\1><v>\\2</v></c>", x)
    writeBin(charToRaw(y), p)
    wd <- setwd(d); on.exit(setwd(wd))
    if (utils::zip(f, list.files(".", recursive = TRUE, all.files = TRUE), flags = "-r9Xq") != 0L) pv_refuser("commande zip en echec")
    list(type = type, voie = "classeur", objet = "triangle", fichiers = f, ...)
  }
  existant <- function(f, voie = "application", objet = "triangle") list(type = "sain", voie = voie, objet = objet, fichiers = f)
  TRI <- readLines(don("triangle_mw.csv")); TRA <- readLines(don("triangle_mw_trapeze.csv"))
  if (length(TRA) != 9L || length(TRI) != 9L) pv_refuser("triangles de 8 annees d'accident attendus")
  sans_i <- function(l) sub("^[^,]*,", "", l)
  titrer <- function(l, h) c(paste(c("i", h), collapse = ","), l[-1L])
  # Colonne d'annees (titre, valeurs v) au lieu de la colonne i, apres elle, ou en fin sans elle.
  annees <- function(l, titre, v, place = "i") {
    v <- c(titre, v)
    switch(place, i = paste(v, sans_i(l), sep = ","), apres = paste(sub(",.*$", "", l), v, sans_i(l), sep = ","), fin = paste(sans_i(l), v, sep = ","))
  }
  TRA_SANS_J0 <- paste(sub(",.*$", "", TRA), sans_i(sans_i(TRA)), sep = ",")
  JOURS <- c(365, 730, 1095, 1461, 1826, 2191, 2556, 2922)
  transpose <- function(l, h) {
    m <- t(as.matrix(utils::read.csv(text = l)[, -1L])); m <- ifelse(is.na(m), "", trimws(format(m, digits = 15)))
    c(paste(c("i", h), collapse = ","), paste(seq_len(nrow(m)), apply(m, 1L, paste, collapse = ","), sep = ","))
  }
  sans_colonne <- function(l, k) vapply(strsplit(sub(",$", ",\u0020", l), ",", fixed = TRUE), function(z) paste(trimws(z[-k]), collapse = ","), "")
  exporte <- function(n, ext) {
    f <- file.path(DOSSIER, paste0("export_", sub("csv$", ext, n)))
    d <- utils::read.csv(don(n))
    if (ext == "csv") AVANT$moteur$engine_ecrire_csv(d, f) else AVANT$moteur$engine_ecrire_xlsx(d, f); f
  }
  rev <- function(...) file.path(RACINE, "docs", "revues", ...)
  corpus <- sort(grep("triangle", list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), value = TRUE))
  CORPUS <- stats::setNames(lapply(don("classeurs", corpus), existant, voie = "classeur", objet = "triangle_lu"),
                            sprintf("`%s`", corpus))
  ref_tra <- "`tests/donnees/triangle_mw_trapeze.csv`"; ref_tri <- "`tests/donnees/triangle_mw.csv`"
  CAS <- c(list(
    "`tests/donnees/triangle_mw.csv`" = existant(don("triangle_mw.csv")),
    "`tests/donnees/triangle_mw_trapeze.csv`" = existant(don("triangle_mw_trapeze.csv")),
    "`tests/donnees/triangle_mw_volatil.csv`" = existant(don("triangle_mw_volatil.csv")),
    "`tri_x13.csv` (revue du 29/11/2026)" = existant(rev("20261129-a5-cloture", "mesures", "pa3", "tri_x13.csv")),
    "`tri_x16.csv` (revue du 29/11/2026)" = existant(rev("20261129-a5-cloture", "mesures", "pa3", "tri_x16.csv")),
    "`trapeze_degenere.csv` (revue du 26/12/2026)" = existant(rev("20261226-revue-version-4.0.0-2", "mesures", "interface", "trapeze_degenere.csv")),
    "export CSV du triangle" = existant(exporte("triangle_mw.csv", "csv")),
    "export CSV du trap\u00e8ze" = existant(exporte("triangle_mw_trapeze.csv", "csv")),
    "export Excel du triangle" = existant(exporte("triangle_mw.csv", "xlsx"), "classeur"),
    "export Excel du trap\u00e8ze" = existant(exporte("triangle_mw_trapeze.csv", "xlsx"), "classeur"),
    "trap\u00e8ze, titres 0 \u00e0 5" = csv("sain", titrer(TRA, 0:5)),
    "trap\u00e8ze, titres 1 \u00e0 6" = csv("sain", titrer(TRA, 1:6)),
    "trap\u00e8ze, titres 12, 24\u2026 72" = csv("sain", titrer(TRA, 12L * 1:6)),
    "trap\u00e8ze, titres 0,5 ; 1,5\u2026 5,5" = csv("sain", titrer(TRA, 0:5 + 0.5)),
    "trap\u00e8ze, titres 0 \u00e0 4 puis \u00ab 5+ \u00bb" = csv("sain", titrer(TRA, c(0:4, "5+"))),
    "trap\u00e8ze sans colonne i, titres 0 \u00e0 5" = csv("sain", sans_i(titrer(TRA, 0:5))),
    "classeur, trap\u00e8ze, titres 0,5 ; 1,5\u2026 5,5 (cellules nombre)" = classeur("sain", titrer(TRA, 0:5 + 0.5)),
    # Avertis.
    "triangle, titres 2017 \u00e0 2024" = csv("averti", titrer(TRI, 2017:2024), sans_faute = ref_tri),
    "triangle **transpos\u00e9**, titres 2017 \u00e0 2024" = csv("averti", transpose(TRI, 2017:2024), sans_faute = ref_tri),
    "classeur, triangle, titres 2017 \u00e0 2024 (cellules nombre)" = classeur("averti", titrer(TRI, 2017:2024), sans_faute = ref_tri),
    # Refuses apres.
    "trap\u00e8ze sans en-t\u00eate ni colonne i" = csv("refuse_apres", sans_i(TRA)[-1L], avant = "faux", sans_faute = ref_tra),
    "trap\u00e8ze sans en-t\u00eate, colonne d'ann\u00e9es gard\u00e9e" = csv("refuse_apres", TRA[-1L], avant = "faux", sans_faute = ref_tra),
    "classeur, trap\u00e8ze sans en-t\u00eate ni colonne i" = classeur("refuse_apres", sans_i(TRA)[-1L], avant = "faux", sans_faute = ref_tra),
    "trap\u00e8ze, colonne de l'ann\u00e9e 2 omise, titres 0, 1, 3, 4, 5" = csv("refuse_apres", sans_colonne(titrer(TRA, 0:5), 4L), avant = "refuse", sans_faute = ref_tra),
    "trap\u00e8ze complet, titres d\u00e9croissants 5 \u00e0 0" = csv("refuse_apres", titrer(TRA, 5:0), avant = "juste", sans_faute = ref_tra),
    "trap\u00e8ze complet, titre r\u00e9p\u00e9t\u00e9 (0, 1, 1, 2, 3, 4)" = csv("refuse_apres", titrer(TRA, c(0, 1, 1:4)), avant = "juste", sans_faute = ref_tra),
    "trap\u00e8ze complet, titres tous \u00e9gaux \u00e0 500" = csv("refuse_apres", titrer(TRA, rep(500, 6L)), avant = "juste", sans_faute = ref_tra),
    "trap\u00e8ze complet, titres en jours cumul\u00e9s 365, 730, 1095, 1461, 1826, 2191" = csv("refuse_apres", titrer(TRA, JOURS[1:6]), avant = "juste", sans_faute = ref_tra),
    "triangle carr\u00e9 complet, titres en jours cumul\u00e9s 365, 730, 1095, 1461\u2026 2922" = csv("refuse_apres", titrer(TRI, JOURS), avant = "juste", sans_faute = ref_tri),
    "classeur, trap\u00e8ze complet, titres en dates de fin d'ann\u00e9e (num\u00e9ros de s\u00e9rie 43100, 43465\u2026)" =
      classeur("refuse_apres", titrer(TRA, c(43100, 43465, 43830, 44196, 44561, 44926)), avant = "juste", sans_faute = ref_tra),
    # Colonne d'annees sous un autre en-tete que i.
    "trap\u00e8ze, colonne \u00ab annee \u00bb, 1 \u00e0 8" = csv("refuse_apres", annees(TRA, "annee", 1:8), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, colonne d'ann\u00e9es sans titre, 1 \u00e0 8" = csv("refuse_apres", annees(TRA, "", 1:8), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, colonne \u00ab annee \u00bb, 2017 \u00e0 2024" = csv("refuse_apres", annees(TRA, "annee", 2017:2024), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, colonne d'ann\u00e9es sans titre, 2017 \u00e0 2024" = csv("refuse_apres", annees(TRA, "", 2017:2024), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, colonne i puis \u00ab annee \u00bb, 2017 \u00e0 2024" = csv("refuse_apres", annees(TRA, "annee", 2017:2024, "apres"), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, \u00ab annee \u00bb en derni\u00e8re colonne, 2017 \u00e0 2024" = csv("refuse_apres", annees(TRA, "annee", 2017:2024, "fin"), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "classeur, trap\u00e8ze, colonne \u00ab annee \u00bb, 2017 \u00e0 2024" = classeur("refuse_apres", annees(TRA, "annee", 2017:2024), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "classeur, trap\u00e8ze, colonne d'ann\u00e9es sans titre, 2017 \u00e0 2024" = classeur("refuse_apres", annees(TRA, "", 2017:2024), avant = "faux", sans_faute = ref_tra, regle = "annees"),
    "trap\u00e8ze, montants 10 \u00e0 17 sous \u00ab j0 \u00bb" = csv("sain", annees(TRA_SANS_J0, "j0", 10:17, "apres")),
    "trap\u00e8ze, montants 10 \u00e0 17 sous \u00ab dev \u00bb" = csv("refuse_apres", annees(TRA_SANS_J0, "dev", 10:17, "apres"), avant = "juste",
      sans_faute = "trap\u00e8ze, montants 10 \u00e0 17 sous \u00ab j0 \u00bb", regle = "annees"),
    "triangle carr\u00e9, colonne \u00ab annee \u00bb, 1 \u00e0 8" = csv("refuse_apres", annees(TRI, "annee", 1:8), avant = "refuse", sans_faute = ref_tri, regle = "annees"),
    "triangle carr\u00e9, colonne \u00ab annee \u00bb, 2017 \u00e0 2024" = csv("refuse_apres", annees(TRI, "annee", 2017:2024), avant = "refuse", sans_faute = ref_tri, regle = "annees"),
    "trap\u00e8ze **transpos\u00e9**, titres 2017 \u00e0 2024" = csv("refuse_inchange", transpose(TRA, 2017:2024)),
    "triangle carr\u00e9 sans en-t\u00eate ni colonne i" = csv("refuse_inchange", sans_i(TRI)[-1L]),
    "triangle carr\u00e9 sans en-t\u00eate, colonne d'ann\u00e9es gard\u00e9e" = csv("refuse_inchange", TRI[-1L])),
    CORPUS)

  MOTIFS <- c(entetes = "ces nombres ne forment pas une suite strictement croissante a pas constant. La ligne 1 est toujours lue comme l'en-tete.",
              annees = "sous un en-tete vide ou sans chiffre. Cette colonne semble porter des annees, non des montants.")
  regle <- function(n) if (is.null(CAS[[n]]$regle)) "entetes" else CAS[[n]]$regle
  MILLESIMES <- "Colonnes titrees par des millesimes : elles sont lues comme annees de developpement ; verifier que le triangle n'est pas transpose."
  juger_avert <- function(a, b, ajout) c(juger_sain(a, b), motifs(
    "avertissements de lecture autres qu'attendus" = !identical(b$avert, c(a$avert, ajout))))
  # ref : essai d'apres du fichier a en-tetes corrects.
  juger_refus <- function(a, b, ref, avant, quoi = "entetes") {
    e <- motifs("fichier sans la faute sans sigma_USP" = !is.finite(ref$sigma),
                "tableau non lu ou lu autrement : effet de #717 mele" = !isTRUE(a$lu) || presque_vide(a) || !identical(a$tableau, b$tableau))
    if (length(e)) return(e)
    etat <- if (!is.finite(a$sigma)) "refuse" else if (identical(a$sigma, ref$sigma)) "juste" else "faux"
    motifs("etat d'avant autre que declare" = !identical(etat, avant),
           "motif de refus inattendu" = is.finite(b$sigma) || !grepl(MOTIFS[[quoi]], b$motif, fixed = TRUE))
  }

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]]))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); AVERTIS <- du_type("averti"); REFUSES <- du_type("refuse_apres"); INCHANGES <- du_type("refuse_inchange")
  etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  de_annees <- vapply(REFUSES, regle, "") == "annees"
  sain <- function(n) juger_avert(A(n), P(n), character(0))
  refus <- function(n) juger_refus(A(n), P(n), P(CAS[[n]]$sans_faute), CAS[[n]]$avant, regle(n))
  lus <- names(CORPUS)[vapply(names(CORPUS), function(n) isTRUE(P(n)$resultat$ok), NA)]
  blocs <- list(
    "triangles sains : tableau, r\u00e9sultat et avertissements identiques au bit" = list(n = length(SAINS), attendu = 18L, echecs = releve(SAINS, sain)),
    "dont triangles sains \u00e0 \u03c3_USP rendu" = list(n = sum(vapply(SAINS, function(n) is.finite(P(n)$sigma), NA)), attendu = 18L, echecs = NULL),
    "classeurs de triangle du corpus : tableau et interpr\u00e9tation identiques au bit" = list(n = length(CORPUS), attendu = 7L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs accept\u00e9s" = list(n = length(lus), attendu = 5L, echecs = NULL),
    "titres en mill\u00e9simes : r\u00e9sultat identique, avertissement ajout\u00e9" = list(n = length(AVERTIS), attendu = 3L, echecs = releve(AVERTIS, function(n) juger_avert(A(n), P(n), MILLESIMES))),
    "lus faux avant, sans en-t\u00eate : refus\u00e9s, tableau lu identique" = list(n = sum(etat == "faux" & !de_annees), attendu = 3L, echecs = releve(REFUSES[etat == "faux" & !de_annees], refus)),
    "lus faux avant, colonne d'ann\u00e9es : refus\u00e9s, tableau lu identique" = list(n = sum(etat == "faux" & de_annees), attendu = 8L, echecs = releve(REFUSES[etat == "faux" & de_annees], refus)),
    "lus justement avant : refus\u00e9s, tableau lu identique" = list(n = sum(etat == "juste"), attendu = 7L, echecs = releve(REFUSES[etat == "juste"], refus)),
    "d\u00e9j\u00e0 refus\u00e9s : motif nouveau, tableau lu identique" = list(n = sum(etat == "refuse"), attendu = 3L, echecs = releve(REFUSES[etat == "refuse"], refus)),
    "d\u00e9j\u00e0 refus\u00e9s : tableau et motif inchang\u00e9s" = list(n = length(INCHANGES), attendu = 3L, echecs = releve(INCHANGES, function(n)
      c(sain(n), motifs("etat d'avant autre que declare" = is.finite(A(n)$sigma))))))

  n0 <- ref_tra; nf <- REFUSES[1L]; na <- AVERTIS[1L]; rf <- P(CAS[[nf]]$sans_faute)
  vide <- function(e) modifier(e, "tableau", e$tableau[0L, ])
  illisible <- list(lu = FALSE, sigma = NA_real_, motif = "x")
  negatifs <- list(
    "fichier non lu apr\u00e8s" = neg(c("lecture refusee apres", "avertissements de lecture autres qu'attendus"), juger_avert(A(n0), illisible, character(0))),
    "fichier non lu avant" = neg("lecture refusee avant", juger_avert(illisible, P(n0), character(0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide", juger_avert(vide(A(n0)), vide(P(n0)), character(0))),
    "une cellule lue autrement" = neg("tableaux lus differents", juger_avert(A(n0), modifier(P(n0), list("tableau", "j0", 2L), "310"), character(0))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_avert(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)), character(0))),
    "mill\u00e9simes jug\u00e9s sans avertissement attendu" = neg("avertissements de lecture autres qu'attendus", juger_avert(A(na), P(na), character(0))),
    "avertissement attendu sur des titres j0, j1\u2026" = neg("avertissements de lecture autres qu'attendus", juger_avert(A(n0), P(n0), MILLESIMES)),
    "refus : essai d'avant des deux c\u00f4t\u00e9s" = neg("motif de refus inattendu", juger_refus(A(nf), A(nf), rf, "faux")),
    "refus au motif de l'autre r\u00e8gle" = neg("motif de refus inattendu", juger_refus(A(nf), P(nf), rf, "faux", "annees")),
    "refus : lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", juger_refus(A(nf), P(nf), rf, "juste")),
    "refus venu de la lecture du fichier (#717)" = neg("tableau non lu ou lu autrement : effet de #717 mele", juger_refus(A(nf), illisible, rf, "faux")),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", juger_refus(A(nf), P(nf), P(nf), "faux")))
  temoins <- list(sain(n0), juger_avert(A(na), P(na), MILLESIMES), refus(nf), refus(REFUSES[de_annees][1L]))

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  cite <- function(n) if (regle(n) == "annees") sub("^(Colonne [0-9]+) du fichier : .*, de ([0-9]+) a ([0-9]+), .*$", "\\1, valeurs \\2 \u00e0 \\3", P(n)$motif) else entetes_cites(n)
  entetes_cites <- function(n) sub("^[^(]*\\((.*)\\) : ces nombres.*$", "\\1", P(n)$motif)
  table_refus <- function(ns, titre = "En-t\u00eates cit\u00e9s par le motif") c(
    entete("Fichier", "Triangle lu avant", "\u03c3_USP avant", "\u03c3_USP, en-t\u00eates corrects", "Apr\u00e8s", titre),
    vapply(ns, function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10), resultat(P(n)), cite(n)), ""), "")
  lignes <- c(
    "## Ce qui change",
    "",
    "La ligne 1 d'un triangle est toujours lue comme l'en-t\u00eate. Sans en-t\u00eate, un triangle \u00e0 plus d'ann\u00e9es d'accident que de d\u00e9veloppement (trap\u00e8ze) perdait donc sa premi\u00e8re ann\u00e9e d'accident, sans qu'aucun message en dise la cause (paragraphe 1 ; avec la colonne d'ann\u00e9es, seul l'avertissement des cellules sous la diagonale \u00e9tait \u00e9mis) ; un triangle carr\u00e9 \u00e9tait d\u00e9j\u00e0 refus\u00e9 (paragraphe 3). Le trap\u00e8ze est maintenant refus\u00e9 aussi : si tous les titres des ann\u00e9es de d\u00e9veloppement sont des nombres, leur pas doit \u00eatre constant et strictement positif.",
    "",
    "Autre erreur corrig\u00e9e : seule une colonne titr\u00e9e \u00ab i \u00bb est reconnue comme la colonne des ann\u00e9es d'accident. Sous un autre titre, ou sans titre, un trap\u00e8ze \u00e9tait lu avec ces ann\u00e9es pour montants, et rendait un \u03c3_USP faux avec le seul avertissement des cellules sous la diagonale (paragraphe 1 bis). Une colonne au titre vide ou sans chiffre, qui porte sur toutes les lignes, cinq au moins, des entiers se suivant de 1 en 1, est maintenant refus\u00e9e.",
    "",
    "**Un point \u00e0 regarder** : des triangles complets et bien rang\u00e9s sont refus\u00e9s aussi (paragraphe 2). Les uns ont des titres mal saisis ; les autres ont des titres justes, mais dont le pas n'est pas constant (jours cumul\u00e9s, dates de fin d'ann\u00e9e lues en num\u00e9ros de s\u00e9rie ; un \u00e2ge arrondi, 0,33, 0,67, 1, le serait de m\u00eame), ou des montants qui se suivent de 1 en 1 sous un titre sans chiffre. Le motif dit quoi corriger.",
    "",
    "Des titres en mill\u00e9simes (1900 \u00e0 2100) sont admis, avec un avertissement (paragraphe 4). Les autres triangles sont lus comme avant et donnent le m\u00eame r\u00e9sultat au bit (paragraphe 5).",
    "",
    "**L'effet de #717 ne se m\u00eale pas \u00e0 celui-ci** : le moteur d'avant est celui de `main`, sans #717, mais le tableau lu est identique avant et apr\u00e8s pour chaque fichier (contr\u00f4l\u00e9). Seule son interpr\u00e9tation change.",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "", table_refus(REFUSES[etat == "faux" & !de_annees]),
    "## 1 bis. Colonne d'ann\u00e9es sous un autre titre que \u00ab i \u00bb : lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "",
    table_refus(REFUSES[etat == "faux" & de_annees], "Colonne cit\u00e9e par le motif"),
    "La faute demeure, avec un \u03c3_USP faux, sous un en-t\u00eate avec chiffre (\u00ab annee1 \u00bb) ou avec des ann\u00e9es non cons\u00e9cutives : ces colonnes ne sont pas reconnues.", "",
    "## 2. Lus justement avant, refus\u00e9s apr\u00e8s", "", table_refus(REFUSES[etat == "juste"], "En-t\u00eates ou colonne cit\u00e9s par le motif"),
    "## 3. D\u00e9j\u00e0 refus\u00e9s", "",
    entete("Fichier", "Motif avant", "Motif apr\u00e8s"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, A(n)$motif, sprintf(if (regle(n) == "annees") "motif de la colonne d'ann\u00e9es (%s)" else "motif des en-t\u00eates (%s)", cite(n))), ""),
    vapply(INCHANGES, function(n) ligne_md(n, A(n)$motif, "inchang\u00e9"), ""), "",
    "## 4. Titres en mill\u00e9simes : avertissement ajout\u00e9, r\u00e9sultat inchang\u00e9", "",
    entete("Fichier", "Triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "\u03c3_USP du triangle droit"),
    vapply(AVERTIS, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10)), ""), "",
    paste("Avertissement ajout\u00e9 :", MILLESIMES), "",
    "Un triangle carr\u00e9 transpos\u00e9 n'est pas reconnu : rien ne le distingue d'un triangle droit. Un trap\u00e8ze transpos\u00e9 est refus\u00e9, avant comme apr\u00e8s (paragraphe 3).", "",
    "## 5. Triangles sains", "",
    entete("Fichier", "Triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et avertissements identiques"),
    vapply(SAINS, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "",
    sprintf("Classeurs de triangle du corpus (`tests/donnees/classeurs/`) : %d lus, dont %d accept\u00e9s et %d refus\u00e9s, avant comme apr\u00e8s ; tableau et interpr\u00e9tation identiques, sans calcul.",
            length(CORPUS), length(lus), length(CORPUS) - length(lus)), "",
    "## 6. Texte complet des motifs", "", "**En-t\u00eates**", "", P(nf)$motif, "", "**Colonne d'ann\u00e9es**", "", P(REFUSES[de_annees][1L])$motif, "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s", B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_avert, juger_refus))
}

# --- Section #718-colonne-en-plus : total, primes... a cote d'un triangle -----------------
section_718_colonne_en_plus <- function(AVANT, APRES) {
  n_f <- 0L
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  # m : cellules en texte, titres en ligne 1 ; memes octets sur tout systeme.
  lignes_csv <- function(m) apply(m, 1L, paste, collapse = ",")
  csv <- function(type, m, ...) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("p%02d.csv", n_f))
    writeBin(charToRaw(paste0(paste(lignes_csv(m), collapse = "\n"), "\n")), f)
    list(type = type, voie = "application", objet = "triangle", fichiers = f, ...)
  }
  # Classeur ecrit par le moteur d'avant depuis les memes cellules.
  classeur <- function(type, m, ...) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("p%02d.xlsx", n_f))
    AVANT$moteur$engine_ecrire_xlsx(utils::read.csv(text = lignes_csv(m), check.names = FALSE), f)
    list(type = type, voie = "classeur", objet = "triangle", fichiers = f, ...)
  }
  existant <- function(f, voie = "application", objet = "triangle") list(type = "sain", voie = voie, objet = objet, fichiers = f)
  cellules <- function(n) {
    m <- do.call(rbind, strsplit(paste0(gsub("\"", "", readLines(don(n)), fixed = TRUE), ",$"), ",", fixed = TRUE))
    if (nrow(m) != 9L || !identical(m[1L, 1L], "i")) pv_refuser(n, " : 8 annees d'accident et une colonne i attendues")
    m[, -ncol(m)]
  }
  TRI <- cellules("triangle_mw.csv"); TRA <- cellules("triangle_mw_trapeze.csv")
  T87 <- TRI[, 1:8]; V86 <- cellules("triangle_mw_volatil.csv")[, 1:7]
  # Colonne (titre, valeurs v) placee apres la colonne k ; en fin par defaut.
  ajouter <- function(m, titre, v, k = ncol(m)) cbind(m[, seq_len(k)], c(titre, v), m[, -seq_len(k)], deparse.level = 0)
  titrer <- function(m, h) { m[1L, -1L] <- h; m }
  # Colonne i remplacee par une colonne d'annees v, sous le titre donne.
  annees <- function(m, titre, v) { m[, 1L] <- c(titre, v); m }
  nombres <- function(m) { x <- suppressWarnings(as.numeric(m[-1L, -1L])); dim(x) <- dim(m[-1L, -1L]); x }
  en_texte <- function(x) format(x, digits = 15, trim = TRUE)
  total <- function(m) en_texte(rowSums(nombres(m), na.rm = TRUE))
  dernier <- function(m) apply(nombres(m), 1L, function(x) utils::tail(x[!is.na(x)], 1L))
  # Triangle complete de ses projections (Chain-Ladder) ou ou(ligne, colonne, nombre de lignes) est vrai ; partout par defaut.
  completer <- function(m, ou = NULL) {
    x <- nombres(m); n <- nrow(x); p <- x
    for (j in 2:ncol(x)) { k <- which(!is.na(x[, j])); v <- which(is.na(x[, j]))
      p[v, j] <- round(p[v, j - 1L] * sum(x[k, j]) / sum(x[k, j - 1L]), 2) }
    pose <- is.na(x) & (if (is.null(ou)) TRUE else ou(row(x), col(x), n))
    y <- m[-1L, -1L]; y[pose] <- en_texte(p[pose]); m[-1L, -1L] <- y; m
  }
  diagonale <- function(l, k, n) l + k == n + 2L
  derniere <- function(l, k, n) k == max(k)
  PRIMES <- c(5000, 5200, 5100, 5400, 5600, 5500, 5900, 6100); ULTIME <- en_texte(round(dernier(TRA) * 1.02, 2))
  NON_SUIVIES <- c(2015, 2017:2023)
  J <- function(k, fin = NULL) c(paste0("j", 0:k), fin)
  N <- function(k, premier = "N") c(premier, paste0("N+", 1:k))
  exporte <- function(n, ext) {
    f <- file.path(DOSSIER, paste0("export_plus_", sub("csv$", ext, n))); d <- utils::read.csv(don(n))
    if (ext == "csv") AVANT$moteur$engine_ecrire_csv(d, f) else AVANT$moteur$engine_ecrire_xlsx(d, f); f
  }
  rev <- function(...) file.path(RACINE, "docs", "revues", ...)
  corpus <- sort(grep("triangle", list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), value = TRUE))
  CORPUS <- stats::setNames(lapply(don("classeurs", corpus), existant, voie = "classeur", objet = "triangle_lu"), sprintf("`%s`", corpus))
  ref_tra <- "`tests/donnees/triangle_mw_trapeze.csv`"; ref_tri <- "`tests/donnees/triangle_mw.csv`"
  # Refus apres : etat d'avant, positions citees, fichier de reference.
  faux <- function(m, pos, ref = ref_tra, f = csv, ...) f("refuse_apres", m, avant = "faux", pos = pos, sans_faute = ref, ...)
  juste <- function(m, pos, ref, f = csv) f("refuse_apres", m, avant = "juste", pos = pos, sans_faute = ref)
  deja <- function(m, pos, ref = ref_tri, f = csv) f("refuse_apres", m, avant = "refuse", pos = pos, sans_faute = ref)
  limite <- function(m, avert) csv("limite", m, avert = avert, sans_faute = ref_tra)
  CAS <- c(list(
    # Lus faux avant.
    "trap\u00e8ze 8 \u00d7 6 du d\u00e9p\u00f4t, \u00ab Total \u00bb en fin" = faux(ajouter(TRA, "Total", total(TRA)), "8"),
    "classeur, m\u00eame trap\u00e8ze, \u00ab Total \u00bb en fin" = faux(ajouter(TRA, "Total", total(TRA)), "8", f = classeur),
    "trap\u00e8ze 8 \u00d7 7, \u00ab Total \u00bb en fin" = faux(ajouter(T87, "Total", total(T87)), "9", "trap\u00e8ze 8 \u00d7 7, sans colonne en plus"),
    "trap\u00e8ze 8 \u00d7 6 volatil, \u00ab Total \u00bb en fin" = faux(ajouter(V86, "Total", total(V86)), "8", "trap\u00e8ze 8 \u00d7 6 volatil, sans colonne en plus"),
    "trap\u00e8ze, \u00ab Primes \u00bb en fin" = faux(ajouter(TRA, "Primes", PRIMES), "8"),
    "trap\u00e8ze, \u00ab Primes \u00bb juste apr\u00e8s i" = faux(ajouter(TRA, "Primes", PRIMES, 1L), "2"),
    "trap\u00e8ze, \u00ab Primes \u00bb avant i" = faux(cbind(c("Primes", PRIMES), TRA), "1"),
    "trap\u00e8ze, \u00ab Provisions \u00bb au milieu" = faux(ajouter(TRA, "Provisions", PRIMES, 4L), "5"),
    "trap\u00e8ze, \u00ab Ultime \u00bb en fin (dernier cumul \u00d7 1,02)" = faux(ajouter(TRA, "Ultime", ULTIME), "8"),
    "trap\u00e8ze, colonne sans titre en fin (dernier cumul r\u00e9p\u00e9t\u00e9)" = faux(ajouter(TRA, "", en_texte(dernier(TRA))), "8"),
    "classeur, trap\u00e8ze, colonne sans titre en fin (dernier cumul r\u00e9p\u00e9t\u00e9)" = faux(ajouter(TRA, "", en_texte(dernier(TRA))), "8", f = classeur),
    "trap\u00e8ze, \u00ab Total \u00bb puis \u00ab Primes \u00bb" = faux(ajouter(ajouter(TRA, "Total", total(TRA)), "Primes", PRIMES), "8, 9"),
    "trap\u00e8ze, titres 0 \u00e0 5, \u00ab Total \u00bb en fin" = faux(ajouter(titrer(TRA, 0:5), "Total", total(TRA)), "8"),
    "trap\u00e8ze sans colonne i, \u00ab Total \u00bb en fin" = faux(ajouter(TRA, "Total", total(TRA))[, -1L], "7"),
    "trap\u00e8ze, titres N, N+1\u2026 N+5, \u00ab Total \u00bb en fin" = faux(ajouter(titrer(TRA, N(5)), "Total", total(TRA)), "2, 8"),
    "trap\u00e8ze, colonne \u00ab annee \u00bb au lieu de i, ann\u00e9es non cons\u00e9cutives (2015, puis 2017 \u00e0 2023)" = faux(annees(TRA, "annee", NON_SUIVIES), "1"),
    "trap\u00e8ze, colonne \u00ab annee \u00bb au lieu de i, 1 \u00e0 8, et \u00ab Total \u00bb en fin" = faux(ajouter(annees(TRA, "annee", 1:8), "Total", total(TRA)), "1", regle = "annees"),
    # Contrepartie : lus justement avant.
    "trap\u00e8ze compl\u00e9t\u00e9, titres N, N+1\u2026 N+5" = juste(titrer(completer(TRA), N(5)), "2", "trap\u00e8ze compl\u00e9t\u00e9, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb"),
    "classeur, trap\u00e8ze compl\u00e9t\u00e9, titres N, N+1\u2026 N+5" = juste(titrer(completer(TRA), N(5)), "2", "trap\u00e8ze compl\u00e9t\u00e9, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb", classeur),
    "trap\u00e8ze, seule la diagonale suivante projet\u00e9e, titres N, N+1\u2026 N+5" = juste(titrer(completer(TRA, diagonale), N(5)), "2", "trap\u00e8ze, seule la diagonale suivante projet\u00e9e, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb"),
    "trap\u00e8ze compl\u00e9t\u00e9, titres j0\u2026 j4, ultime" = juste(titrer(completer(TRA), J(4, "ultime")), "7", "trap\u00e8ze compl\u00e9t\u00e9, titres j0 \u00e0 j5"),
    "trap\u00e8ze, seule la derni\u00e8re colonne compl\u00e9t\u00e9e, titres j0\u2026 j4, ultime" = juste(titrer(completer(TRA, derniere), J(4, "ultime")), "7", "trap\u00e8ze, seule la derni\u00e8re colonne compl\u00e9t\u00e9e, titres j0 \u00e0 j5"),
    "triangle carr\u00e9 compl\u00e9t\u00e9, titres N, N+1\u2026 N+7" = juste(titrer(completer(TRI), N(7)), "2", "triangle carr\u00e9 compl\u00e9t\u00e9, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb"),
    "triangle carr\u00e9 compl\u00e9t\u00e9, titres j0\u2026 j6, ultime" = juste(titrer(completer(TRI), J(6, "ultime")), "9", "triangle carr\u00e9 compl\u00e9t\u00e9, titres j0 \u00e0 j7"),
    # Deja refuses.
    "triangle carr\u00e9, \u00ab Total \u00bb en fin" = deja(ajouter(TRI, "Total", total(TRI)), "10"),
    "classeur, triangle carr\u00e9, \u00ab Total \u00bb en fin" = deja(ajouter(TRI, "Total", total(TRI)), "10", f = classeur),
    "triangle carr\u00e9, \u00ab Primes \u00bb juste apr\u00e8s i" = deja(ajouter(TRI, "Primes", PRIMES, 1L), "2"),
    # Limites.
    "trap\u00e8ze, \u00ab Total 2024 \u00bb en fin" = limite(ajouter(TRA, "Total 2024", total(TRA)), TRUE),
    "trap\u00e8ze, \u00ab Colonne8 \u00bb en fin (total)" = limite(ajouter(TRA, "Colonne8", total(TRA)), TRUE),
    "trap\u00e8ze, \u00ab annee1 \u00bb au lieu de i, 2017 \u00e0 2024" = limite(annees(TRA, "annee1", 2017:2024), TRUE),
    "trap\u00e8ze, \u00ab Total \u00bb avec une case vide" = limite(ajouter(TRA, "Total", replace(total(TRA), 8L, "")), TRUE),
    "trap\u00e8ze, \u00ab Ultime \u00bb rempli sur les deux premi\u00e8res lignes" = limite(ajouter(TRA, "Ultime", replace(ULTIME, 3:8, "")), FALSE),
    "trap\u00e8ze, titres a \u00e0 f, sans chiffre, et \u00ab Total \u00bb" = limite(ajouter(titrer(TRA, letters[1:6]), "Total", total(TRA)), TRUE),
    "trap\u00e8ze, titres a \u00e0 f, sans chiffre, et \u00ab annee \u00bb non cons\u00e9cutive" = limite(titrer(annees(TRA, "annee", NON_SUIVIES), letters[1:6]), TRUE),
    # Sains.
    "`tests/donnees/triangle_mw.csv`" = existant(don("triangle_mw.csv")),
    "`tests/donnees/triangle_mw_trapeze.csv`" = existant(don("triangle_mw_trapeze.csv")),
    "`tests/donnees/triangle_mw_volatil.csv`" = existant(don("triangle_mw_volatil.csv")),
    "`tri_x13.csv` (revue du 29/11/2026)" = existant(rev("20261129-a5-cloture", "mesures", "pa3", "tri_x13.csv")),
    "`tri_x16.csv` (revue du 29/11/2026)" = existant(rev("20261129-a5-cloture", "mesures", "pa3", "tri_x16.csv")),
    "`trapeze_degenere.csv` (revue du 26/12/2026)" = existant(rev("20261226-revue-version-4.0.0-2", "mesures", "interface", "trapeze_degenere.csv")),
    "export CSV du triangle" = existant(exporte("triangle_mw.csv", "csv")),
    "export CSV du trap\u00e8ze" = existant(exporte("triangle_mw_trapeze.csv", "csv")),
    "export Excel du triangle" = existant(exporte("triangle_mw.csv", "xlsx"), "classeur"),
    "export Excel du trap\u00e8ze" = existant(exporte("triangle_mw_trapeze.csv", "xlsx"), "classeur"),
    "trap\u00e8ze 8 \u00d7 7, sans colonne en plus" = csv("sain", T87),
    "trap\u00e8ze 8 \u00d7 6 volatil, sans colonne en plus" = csv("sain", V86),
    "trap\u00e8ze sans colonne i" = csv("sain", TRA[, -1L]),
    "trap\u00e8ze, titres 0 \u00e0 5" = csv("sain", titrer(TRA, 0:5)),
    "trap\u00e8ze, titres N, N+1\u2026 N+5" = csv("sain", titrer(TRA, N(5))),
    "classeur, trap\u00e8ze, titres N, N+1\u2026 N+5" = classeur("sain", titrer(TRA, N(5))),
    "triangle carr\u00e9, titres N, N+1\u2026 N+7" = csv("sain", titrer(TRI, N(7))),
    "trap\u00e8ze, titres j0\u2026 j4, ultime" = csv("sain", titrer(TRA, J(4, "ultime"))),
    "trap\u00e8ze, titres 0 \u00e0 4, ultime" = csv("sain", titrer(TRA, c(0:4, "ultime"))),
    "trap\u00e8ze, titres a \u00e0 f, sans chiffre" = csv("sain", titrer(TRA, letters[1:6])),
    "trap\u00e8ze, un titre vide au milieu" = csv("sain", titrer(TRA, c(0, 1, "", 3:5))),
    "trap\u00e8ze sans colonne i, premier titre vide" = csv("sain", titrer(TRA, c("", 1:5))[, -1L]),
    "trap\u00e8ze compl\u00e9t\u00e9, titres j0 \u00e0 j5" = csv("sain", completer(TRA)),
    "trap\u00e8ze compl\u00e9t\u00e9, titres a \u00e0 f, sans chiffre" = csv("sain", titrer(completer(TRA), letters[1:6])),
    "trap\u00e8ze, seule la diagonale suivante projet\u00e9e, titres j0 \u00e0 j5" = csv("sain", completer(TRA, diagonale)),
    "trap\u00e8ze, seule la derni\u00e8re colonne compl\u00e9t\u00e9e, titres j0 \u00e0 j5" = csv("sain", completer(TRA, derniere)),
    "triangle carr\u00e9 compl\u00e9t\u00e9, titres j0 \u00e0 j7" = csv("sain", completer(TRI)),
    # Fichiers de la contrepartie, colonne renommee.
    "trap\u00e8ze compl\u00e9t\u00e9, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb" = csv("sain", titrer(completer(TRA), N(5, "j0"))),
    "trap\u00e8ze, seule la diagonale suivante projet\u00e9e, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb" = csv("sain", titrer(completer(TRA, diagonale), N(5, "j0"))),
    "triangle carr\u00e9 compl\u00e9t\u00e9, \u00ab N \u00bb renomm\u00e9 \u00ab j0 \u00bb" = csv("sain", titrer(completer(TRI), N(7, "j0")))),
    CORPUS)

  attendu <- function(k) if (identical(k$regle, "annees"))
    sprintf("Colonne %s du fichier : des entiers qui se suivent, ", k$pos) else
    sprintf("Colonne(s) %s du fichier : une valeur sur toutes les lignes, sous un en-tete vide ou sans chiffre, ", k$pos)
  juger_avert <- function(a, b) c(juger_sain(a, b), motifs("avertissements de lecture differents" = !identical(a$avert, b$avert)))
  # k : cas ; ref : essai d'apres du fichier sans la colonne en plus, ou renommee.
  juger_refus <- function(a, b, ref, k) {
    e <- motifs("fichier de reference sans sigma_USP" = !is.finite(ref$sigma),
                "tableau non lu ou lu autrement : effet d'une autre issue mele" = !isTRUE(a$lu) || presque_vide(a) || !identical(a$tableau, b$tableau))
    if (length(e)) return(e)
    etat <- if (!is.finite(a$sigma)) "refuse" else if (identical(a$sigma, ref$sigma)) "juste" else "faux"
    motifs("etat d'avant autre que declare" = !identical(etat, k$avant),
           "avertissement de la diagonale absent avant" = etat != "refuse" && !isTRUE(startsWith(a$avert, "Cellule(s) renseignee(s) sous la diagonale")),
           "motif ou colonnes cites inattendus" = is.finite(b$sigma) || !isTRUE(startsWith(b$motif, attendu(k))))
  }
  juger_limite <- function(a, b, ref, avert) c(juger_avert(a, b), motifs(
    "sigma_USP absent ou juste : n'est pas une limite" = !is.finite(b$sigma) || identical(b$sigma, ref$sigma),
    "avertissement autre que declare" = !identical(length(b$avert) > 0L, avert)))

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]]))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  R <- function(n) P(CAS[[n]]$sans_faute)
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); REFUSES <- du_type("refuse_apres"); LIMITES <- du_type("limite")
  etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  FAUX <- REFUSES[etat == "faux"]; JUSTES <- REFUSES[etat == "juste"]; DEJA <- REFUSES[etat == "refuse"]
  autre <- vapply(FAUX, function(n) identical(CAS[[n]]$regle, "annees"), NA)
  sain <- function(n) juger_avert(A(n), P(n))
  refus <- function(n) juger_refus(A(n), P(n), R(n), CAS[[n]])
  reste <- function(n) juger_limite(A(n), P(n), R(n), CAS[[n]]$avert)
  lus <- names(CORPUS)[vapply(names(CORPUS), function(n) isTRUE(P(n)$resultat$ok), NA)]
  blocs <- list(
    "lus faux avant : refus\u00e9s par la nouvelle r\u00e8gle, colonnes cit\u00e9es exactes" = list(n = sum(!autre), attendu = 16L, echecs = releve(FAUX[!autre], refus)),
    "lu faux avant : refus\u00e9 par la r\u00e8gle de la colonne d'ann\u00e9es" = list(n = sum(autre), attendu = 1L, echecs = releve(FAUX[autre], refus)),
    "lus justement avant : refus\u00e9s, m\u00eame \u03c3_USP au bit une fois la colonne renomm\u00e9e" = list(n = length(JUSTES), attendu = 7L, echecs = releve(JUSTES, refus)),
    "d\u00e9j\u00e0 refus\u00e9s : motif nouveau" = list(n = length(DEJA), attendu = 3L, echecs = releve(DEJA, refus)),
    "limites : encore lus faux, r\u00e9sultat et avertissements identiques au bit" = list(n = length(LIMITES), attendu = 7L, echecs = releve(LIMITES, reste)),
    "triangles sains : tableau, r\u00e9sultat et avertissements identiques au bit" = list(n = length(SAINS), attendu = 30L, echecs = releve(SAINS, sain)),
    "dont triangles sains \u00e0 \u03c3_USP rendu" = list(n = sum(vapply(SAINS, function(n) is.finite(P(n)$sigma), NA)), attendu = 30L, echecs = NULL),
    "classeurs de triangle du corpus : tableau et interpr\u00e9tation identiques au bit" = list(n = length(CORPUS), attendu = 7L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs accept\u00e9s" = list(n = length(lus), attendu = 5L, echecs = NULL))

  # Cas negatifs : essais reels alteres d'une seule chose, ou pris l'un pour l'autre.
  n0 <- ref_tra; nf <- FAUX[1L]; kf <- CAS[[nf]]; nl <- LIMITES[1L]
  vide <- function(e) modifier(e, "tableau", e$tableau[0L, ])
  illisible <- list(lu = FALSE, sigma = NA_real_, motif = "x", avert = character(0))
  negatifs <- list(
    "fichier non lu apr\u00e8s" = neg("lecture refusee apres", juger_avert(A(n0), illisible)),
    "fichier non lu avant" = neg("lecture refusee avant", juger_avert(illisible, P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide", juger_avert(vide(A(n0)), vide(P(n0)))),
    "une cellule lue autrement" = neg("tableaux lus differents", juger_avert(A(n0), modifier(P(n0), list("tableau", "j0", 2L), "310"))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_avert(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)))),
    "avertissement perdu apr\u00e8s" = neg("avertissements de lecture differents", juger_avert(A(nl), modifier(P(nl), "avert", character(0)))),
    "fichier \u00e0 refuser, lu apr\u00e8s comme avant" = neg("motif ou colonnes cites inattendus", juger_refus(A(nf), A(nf), R(nf), kf)),
    "refus citant une autre colonne" = neg("motif ou colonnes cites inattendus", juger_refus(A(nf), P(nf), R(nf), modifier(kf, "pos", "7"))),
    "refus au motif de l'autre r\u00e8gle" = neg("motif ou colonnes cites inattendus", juger_refus(A(nf), P(nf), R(nf), c(kf, regle = "annees"))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", juger_refus(A(nf), P(nf), R(nf), modifier(kf, "avant", "juste"))),
    "avertissement d'avant absent" = neg("avertissement de la diagonale absent avant", juger_refus(modifier(A(nf), "avert", character(0)), P(nf), R(nf), kf)),
    "refus venu de la lecture du fichier (autre issue)" = neg("tableau non lu ou lu autrement : effet d'une autre issue mele", juger_refus(A(nf), illisible, R(nf), kf)),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier de reference sans sigma_USP", juger_refus(A(nf), P(nf), P(nf), kf)),
    "fichier juste d\u00e9clar\u00e9 limite" = neg(c("sigma_USP absent ou juste : n'est pas une limite", "avertissement autre que declare"), juger_limite(A(n0), P(n0), P(n0), TRUE)))
  temoins <- list(sain(n0), sain(nl), refus(nf), refus(JUSTES[1L]), refus(DEJA[1L]), reste(nl))

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  citees <- function(n) paste(if (grepl(",", CAS[[n]]$pos, fixed = TRUE)) "colonnes" else "colonne", sub(", ", " et ", CAS[[n]]$pos, fixed = TRUE))
  table_refus <- function(ns, sans) c(
    entete("Fichier", "Triangle lu avant", "\u03c3_USP avant", sans, "Apr\u00e8s", "Colonnes cit\u00e9es par le motif"),
    vapply(ns, function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(R(n)$sigma, 10), resultat(P(n)), citees(n)), ""), "")
  SANS <- "\u03c3_USP sans la colonne en plus"; vol <- FAUX[4L]
  lignes <- c(
    "## Ce qui change",
    "",
    "Une colonne \u00ab Total \u00bb, \u00ab Primes \u00bb ou \u00ab Ultime \u00bb laiss\u00e9e \u00e0 c\u00f4t\u00e9 d'un triangle \u00e9tait lue comme une ann\u00e9e de d\u00e9veloppement de plus. Quand le triangle a plus d'ann\u00e9es d'accident que de d\u00e9veloppement (trap\u00e8ze), l'outil rendait un \u03c3_USP faux.",
    "",
    sprintf("**\u03c3_USP faux jusqu'\u00e0 quatre fois trop bas** dans ces essais : %s au lieu de %s, avec \u00ab Total \u00bb \u00e0 c\u00f4t\u00e9 d'un triangle volatil (paragraphe 1). Le seul avertissement de lecture \u00e9tait celui des cellules sous la diagonale, qui n'en dit pas la cause.", cel(A(vol)$sigma), cel(R(vol)$sigma)),
    "",
    "**Ces fichiers sont maintenant refus\u00e9s.** Une colonne est refus\u00e9e si les quatre conditions sont r\u00e9unies :", "",
    "1. son titre est vide ou ne contient aucun chiffre ;",
    "2. un autre titre au moins contient un chiffre ;",
    "3. elle est remplie sur toutes les lignes, cinq au moins ;",
    "4. une autre colonne au moins est remplie aussi sur toutes les lignes.", "",
    "Raison : dans un triangle, seule la premi\u00e8re ann\u00e9e de d\u00e9veloppement est remplie sur toutes les lignes.",
    "",
    "**La contrepartie, \u00e0 regarder** : des triangles justes sont refus\u00e9s aussi, quand des valeurs projet\u00e9es y remplissent une seconde colonne et qu'une colonne pleine a un titre sans chiffre, comme \u00ab N \u00bb ou \u00ab ultime \u00bb (paragraphe 2). Il suffit de renommer cette colonne, comme le motif le dit, pour retrouver le m\u00eame \u03c3_USP au bit.",
    "",
    "Certaines colonnes en plus ne sont pas reconnues et donnent encore un \u03c3_USP faux (paragraphe 4). Hors ces deux cas, colonne en plus et contrepartie du paragraphe 2, les triangles essay\u00e9s sont lus comme avant, avec le m\u00eame r\u00e9sultat au bit (paragraphe 5).",
    "",
    "**L'effet des autres corrections de la branche ne se m\u00eale pas \u00e0 celui-ci** : le moteur d'avant est celui de `main`, mais le tableau lu est identique avant et apr\u00e8s pour chaque fichier (contr\u00f4l\u00e9). La nouvelle r\u00e8gle passe apr\u00e8s celles des titres et de la colonne d'ann\u00e9es (tableau de #718) : un fichier refus\u00e9 par son motif ne l'\u00e9tait donc par aucune autre. Un seul fichier rel\u00e8ve d'une autre r\u00e8gle, celui du paragraphe 1 bis.",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "", table_refus(FAUX[!autre], SANS),
    "- \u00ab N \u00bb, premi\u00e8re ann\u00e9e de d\u00e9veloppement, est cit\u00e9 avec \u00ab Total \u00bb : son titre n'a pas de chiffre non plus. Seule la colonne en plus est \u00e0 retirer.",
    "- La colonne \u00ab annee \u00bb aux ann\u00e9es non cons\u00e9cutives est refus\u00e9e par cette nouvelle r\u00e8gle. Le tableau de #718 la donnait pour non reconnue ; ce n'est plus vrai quand un autre titre contient un chiffre.", "",
    "## 1 bis. Refus\u00e9 par une autre r\u00e8gle", "", table_refus(FAUX[autre], SANS),
    "Les ann\u00e9es s'y suivent de 1 en 1 : le motif de la colonne d'ann\u00e9es (tableau de #718) sort d'abord. Une fois cette colonne titr\u00e9e \u00ab i \u00bb, \u00ab Total \u00bb est refus\u00e9 \u00e0 son tour, comme \u00e0 la premi\u00e8re ligne du paragraphe 1.", "",
    "## 2. Contrepartie : lus justement avant, refus\u00e9s apr\u00e8s", "", table_refus(JUSTES, "\u03c3_USP apr\u00e8s, colonne renomm\u00e9e"),
    "Colonne renomm\u00e9e : \u00ab N \u00bb en \u00ab j0 \u00bb ; \u00ab ultime \u00bb en \u00ab j5 \u00bb (trap\u00e8ze) ou \u00ab j7 \u00bb (triangle carr\u00e9).", "",
    "## 3. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
    entete("Fichier", "Motif avant", "Apr\u00e8s, colonnes cit\u00e9es par le nouveau motif"),
    vapply(DEJA, function(n) ligne_md(n, A(n)$motif, citees(n)), ""), "",
    "Le motif d'avant ne disait pas que la colonne en plus \u00e9tait la cause.", "",
    "## 4. Limites : encore lus avec une valeur fausse", "",
    entete("Fichier", "Triangle lu", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", SANS, "Avertissement \u00e0 la lecture"),
    vapply(LIMITES, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), cel(R(n)$sigma, 10),
                                         if (length(P(n)$avert)) "cellules sous la diagonale" else "**aucun**"), ""), "",
    "Trois causes : un titre avec chiffre, une colonne incompl\u00e8te, ou aucun titre avec chiffre dans tout le fichier.", "",
    "## 5. Triangles sains", "",
    entete("Fichier", "Triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et avertissements identiques"),
    vapply(SAINS, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "",
    sprintf("Classeurs de triangle du corpus (`tests/donnees/classeurs/`) : %d lus, dont %d accept\u00e9s et %d refus\u00e9s, avant comme apr\u00e8s ; tableau et interpr\u00e9tation identiques, sans calcul.",
            length(CORPUS), length(lus), length(CORPUS) - length(lus)), "",
    "## 6. Texte complet du motif", "", P(nf)$motif, "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s", B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_avert, juger_refus, juger_limite))
}

# --- Section #719 : somme de controle et taille des parties d'un classeur ----------------
section_719 <- function(AVANT, APRES) {
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  octets <- function(f) readBin(f, "raw", file.size(f))
  n_f <- 0L
  poser <- function(o) { n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("a%02d.xlsx", n_f)); writeBin(o, f); f }
  cas <- function(type, o, ...) list(type = type, voie = "classeur", objet = "series", fichiers = poser(o), ...)
  # Contenu d'un classeur, plus des fichiers, remis en archive par la commande zip :
  # sans compression (-0) sauf mention, une alteration se posant alors en clair.
  archiver <- function(source, options = "-0rXq", ajout = list()) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("z%02d.xlsx", n_f)); d <- file.path(DOSSIER, sprintf("d%02d", n_f))
    utils::unzip(source, exdir = d)
    for (n in names(ajout)) { dir.create(dirname(file.path(d, n)), showWarnings = FALSE); writeBin(ajout[[n]], file.path(d, n)) }
    wd <- setwd(d); on.exit(setwd(wd))
    if (utils::zip(f, sort(list.files(".", recursive = TRUE, all.files = TRUE), method = "radix"), flags = options) != 0L) pv_refuser("commande zip en echec")
    octets(f)
  }
  # Remplace de par vers (raw ou texte, meme longueur) a ses n occurrences.
  remplacer <- function(o, de, vers, n = 1L) {
    if (is.character(de)) de <- charToRaw(de)
    if (is.character(vers)) vers <- charToRaw(vers)
    k <- grepRaw(de, o, fixed = TRUE, all = TRUE)
    if (length(k) != n || length(de) != length(vers)) pv_refuser("alteration non posee : ", length(k), " occurrence(s) pour ", n)
    for (p in k) o[p - 1L + seq_along(vers)] <- vers
    o
  }
  # Position, dans le repertoire central, de l'entree d'une partie.
  entree <- function(o, partie) {
    k <- grepRaw(charToRaw(partie), o, fixed = TRUE, all = TRUE) - 46L
    k <- k[vapply(k, function(p) p > 0L && identical(o[p + 0:3], as.raw(c(0x50, 0x4b, 1, 2))), NA)]
    if (length(k) != 1L) pv_refuser("entree introuvable : ", partie); k
  }
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_xlsx(d, f); f }
  LN <- utils::read.csv(don("donnees_ln.csv")); dix_sept <- LN; dix_sept$xt <- LN$xt / 3; dix_sept$yt <- LN$yt / 3
  f_ln <- exporte(LN, "e_series.xlsx"); f_ss <- don("classeurs", "poste-windows", "xlsxwriter-defaut_series_temoin.xlsx")
  FE <- "xl/worksheets/sheet1.xml"
  NU <- archiver(f_ln); FLUX <- archiver(f_ln, "-0rXq -fd"); NU_SS <- archiver(f_ss)
  feuille <- function(o) { d <- tempfile("f", DOSSIER); f <- poser(o); utils::unzip(f, FE, exdir = d); octets(file.path(d, FE)) }
  AUTRE <- remplacer(feuille(NU), "<v>104.2</v>", "<v>904.2</v>")
  double <- function(ajoute, vers, contenu) remplacer(archiver(f_ln, ajout = stats::setNames(list(contenu), ajoute)), ajoute, vers, 2L)
  existant <- function(f, objet) list(type = "sain", voie = "classeur", objet = objet, fichiers = f)
  corpus <- sort(list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), method = "radix")
  CORPUS <- stats::setNames(lapply(corpus, function(n) existant(don("classeurs", n), if (grepl("triangle", n)) "triangle" else "series")), sprintf("`%s`", corpus))
  ref <- "export Excel des s\u00e9ries"; ref_ss <- "`poste-windows/xlsxwriter-defaut_series_temoin.xlsx`"

  # Chaque bit du flux compresse de la feuille, change tour a tour : etat de la
  # lecture par chaque moteur. Rend un cas dont une valeur lue est fausse.
  o9 <- archiver(f_ln, "-9rXq"); k <- entree(o9, FE)
  nb <- function(p, n) sum(as.integer(o9[p + seq_len(n) - 1L]) * 256^(seq_len(n) - 1L))
  local_ <- nb(k + 42L, 4L) + 1L; flux <- local_ + 30L + nb(local_ + 26L, 2L) + nb(local_ + 28L, 2L) - 1L + seq_len(nb(k + 20L, 4L))
  juste <- AVANT$moteur$engine_lire_xlsx(f_ln)
  bit <- function(p, b) { o9[p] <- xor(o9[p], as.raw(2^b)); o9 }
  etats <- executer_tout(stats::setNames(flux, flux), function(p) lapply(list(avant = AVANT, apres = APRES), function(L) vapply(0:7, function(b) {
    f <- tempfile("b", DOSSIER); on.exit(unlink(f)); writeBin(bit(p, b), f)
    z <- tryCatch(suppressWarnings(L$moteur$engine_lire_xlsx(f)), error = identity)
    if (inherits(z, "usp_refus_lecture")) "refuse, motif" else if (inherits(z, "error")) "refuse, erreur" else
      if (identical(z, juste)) "juste" else if (is.numeric(z$xt) && is.numeric(z$yt) && isTRUE(AVANT$moteur$engine_lire_donnees_csv(z)$ok)) "faux, accepte" else "faux"
  }, "")))
  e_avant <- unlist(lapply(etats, `[[`, "avant")); e_apres <- unlist(lapply(etats, `[[`, "apres"))
  k1 <- which(e_avant == "faux, accepte")[1L] - 1L
  if (is.na(k1)) pv_refuser("aucun bit change ne fausse une valeur")

  MOT <- function(constat) sprintf("Classeur illisible : %s ; le fichier est incomplet ou altere", constat)
  SOMME <- function(p) MOT(sprintf("la partie %s n'a pas la somme de controle (CRC-32) inscrite dans l'archive", p))
  DEUX <- function(p) sprintf("l'archive contient deux fois la partie %s (meme nom, a la casse pres)", p)
  crc <- NU[entree(NU, FE) + 16:19]; t_f <- entree(FLUX, FE) + 24L
  CAS <- c(list(
    "export Excel des s\u00e9ries" = existant(f_ln, "series"),
    "export Excel des s\u00e9ries, 17 chiffres" = existant(exporte(dix_sept, "e_17.xlsx"), "series"),
    "export Excel du triangle" = existant(exporte(utils::read.csv(don("triangle_mw.csv")), "e_tri.xlsx"), "triangle"),
    "export Excel du trap\u00e8ze" = existant(exporte(utils::read.csv(don("triangle_mw_trapeze.csv")), "e_tra.xlsx"), "triangle"),
    "archive sans compression" = cas("sain", NU),
    "archive \u00e9crite au fil de l'eau (somme et taille apr\u00e8s chaque partie)" = cas("sain", archiver(f_ln, "-9rXq -fd")),
    "archive au format ZIP64" = cas("sain", archiver(f_ln, "-9rXq -fz")),
    "archive avec commentaire" = cas("sain", c(utils::head(NU, -2L), as.raw(c(5, 0)), charToRaw("texte"))),
    "octet chang\u00e9 dans les styles, partie non lue" = cas("sain", remplacer(NU_SS, "<fonts count=\"1\"", "<fonts count=\"9\"")),
    # Lus avec une valeur fausse.
    "feuille, un octet : 104,2 devenu 904,2" = cas("refuse_apres", remplacer(NU, "<v>104.2</v>", "<v>904.2</v>"), avant = "faux", motif = SOMME(FE), sans_faute = ref),
    "feuille compress\u00e9e, un seul bit chang\u00e9" = cas("refuse_apres", bit(flux[k1 %/% 8L + 1L], k1 %% 8L), avant = "faux", motif = SOMME(FE), sans_faute = ref),
    "table des textes, deux octets : titres xt et yt \u00e9chang\u00e9s" = cas("refuse_apres",
      remplacer(NU_SS, "<si><t>xt</t></si><si><t>yt</t></si>", "<si><t>yt</t></si><si><t>xt</t></si>"), avant = "faux", motif = SOMME("xl/sharedStrings.xml"), sans_faute = ref_ss),
    "feuille pr\u00e9sente deux fois, la seconde fausse" = cas("refuse_apres", double("xl/worksheets/sheet2.xml", FE, AUTRE), avant = "faux", motif = DEUX(FE), sans_faute = ref),
    # Lus justement.
    "somme inscrite fausse, contenu sain" = cas("refuse_apres", remplacer(NU, crc, rev(crc), 2L), avant = "juste", motif = SOMME(FE), sans_faute = ref),
    "taille inscrite trop grande d'un octet, contenu sain" = cas("refuse_apres", local({ o <- FLUX; o[t_f] <- as.raw(as.integer(o[t_f]) + 1L); o }),
      avant = "juste", motif = "octet(s), et non ", sans_faute = ref),
    "deux parties `sheet1.xml` et `Sheet1.xml`, la seconde fausse" = cas("refuse_apres", double("xl/worksheets/Sheet2.xml", "xl/worksheets/Sheet1.xml", AUTRE),
      avant = "juste", motif = DEUX(FE), sans_faute = ref),
    "partie non lue pr\u00e9sente deux fois" = cas("refuse_apres", remplacer(archiver(f_ln, ajout = list("docProps/ap1.xml" = charToRaw("<a/>"), "docProps/ap2.xml" = charToRaw("<b/>"))),
      "docProps/ap2.xml", "docProps/ap1.xml", 2L), avant = "juste", motif = DEUX("docprops/ap1.xml"), sans_faute = ref),
    # Deja refuses.
    "fichier coup\u00e9 \u00e0 la moiti\u00e9" = cas("refuse_apres", utils::head(NU, length(NU) %/% 2L), avant = "refuse", motif = MOT("la fin de l'archive manque"), sans_faute = ref),
    "r\u00e9pertoire de l'archive, un octet" = cas("refuse_apres", local({ o <- NU; o[entree(o, FE)] <- as.raw(0); o }), avant = "refuse",
      motif = MOT("le repertoire de l'archive ne se lit pas en entier"), sans_faute = ref)),
    CORPUS)

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    suppressWarnings(essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]])))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); REFUSES <- du_type("refuse_apres"); etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  sain <- function(n) juger_sain(A(n), P(n))
  refus <- function(n) { k <- CAS[[n]]; juger_refuse_apres(A(n), P(n), P(k$sans_faute), k$avant, k$motif) }
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  juger_bits <- function(a, b) motifs("etats de lecture absents" = !length(a) || length(a) != length(b),
    "aucune lecture fausse avant" = !any(a == "faux, accepte"), "contenu altere lu apres" = any(grepl("^faux", b)),
    "refus sans motif apres" = any(b == "refuse, erreur"))
  blocs <- list(
    "classeurs du corpus : tableau, r\u00e9sultat et motif identiques au bit" = list(n = length(CORPUS), attendu = 38L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(names(CORPUS)), attendu = 36L, echecs = NULL),
    "exports de l'outil et formes d'archive l\u00e9gitimes : identiques au bit, \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 9L, echecs = releve(SAINS, sain)),
    "lus faux avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "faux"), attendu = 4L, echecs = releve(REFUSES[etat == "faux"], refus)),
    "lus justement avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "juste"), attendu = 4L, echecs = releve(REFUSES[etat == "juste"], refus)),
    "d\u00e9j\u00e0 refus\u00e9s : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "refuse"), attendu = 2L, echecs = releve(REFUSES[etat == "refuse"], refus)),
    "bits du flux compress\u00e9 de la feuille chang\u00e9s un \u00e0 un" = list(n = length(e_apres), attendu = 8L * length(flux), echecs = relever("bits", juger_bits(e_avant, e_apres))))

  n0 <- ref; nf <- REFUSES[1L]; kf <- CAS[[nf]]; rf <- P(kf$sans_faute)
  refuse_apres <- function(a = A(nf), b = P(nf), ref = rf, avant = kf$avant, motif = kf$motif) juger_refuse_apres(a, b, ref, avant, motif)
  negatifs <- list(
    "fichier refus\u00e9 apr\u00e8s, jug\u00e9 comme sain" = neg("lecture refusee apres", juger_sain(A(nf), P(nf))),
    "refus d'avant jug\u00e9 comme sain" = neg("lecture refusee avant", juger_sain(P(nf), P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "tableau", A(n0)$tableau[0L, ]), modifier(P(n0), "tableau", P(n0)$tableau[0L, ]))),
    "une cellule lue autrement" = neg("tableaux lus differents", juger_sain(A(n0), modifier(P(n0), list("tableau", "xt", 7L), 121.29))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_sain(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)))),
    "fichier \u00e0 refuser, lu apr\u00e8s comme avant" = neg("lu apres", refuse_apres(b = A(nf))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", refuse_apres(avant = "juste")),
    "refus rendu par une erreur ordinaire" = neg("refus sans la classe usp_refus_lecture", refuse_apres(b = modifier(P(nf), "motive", FALSE))),
    "refus au motif d'une autre faute" = neg("motif de refus inattendu", refuse_apres(b = P("fichier coup\u00e9 \u00e0 la moiti\u00e9"))),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", refuse_apres(ref = P(nf))),
    "bits : \u00e9tats d'avant des deux c\u00f4t\u00e9s" = neg(c("contenu altere lu apres", if (any(e_avant == "refuse, erreur")) "refus sans motif apres"), juger_bits(e_avant, e_avant)),
    "bits : un refus sans motif propre" = neg("refus sans motif apres", juger_bits(e_avant, replace(e_apres, 1L, "refuse, erreur"))),
    "bits : \u00e9tats d'apr\u00e8s des deux c\u00f4t\u00e9s" = neg("aucune lecture fausse avant", juger_bits(e_apres, e_apres)),
    "bits : un \u00e9tat manquant" = neg("etats de lecture absents", juger_bits(e_avant, e_apres[-1L])))
  temoins <- list(juger_sain(A(n0), P(n0)), refuse_apres(), juger_bits(e_avant, e_apres))

  # Duree : mediane, hors des processus paralleles.
  plus_gros <- corpus[which.max(file.size(don("classeurs", corpus)))]
  duree <- function(f, k) stats::median(vapply(seq_len(k), function(i) system.time(f())[["elapsed"]], 0))
  un_mo <- as.raw((seq_len(2^20) * 7919) %/% 13 %% 256)
  ms <- function(x) sprintf("%.0f ms", 1000 * x)
  lire_gros <- function(L) duree(function() L$moteur$engine_lire_xlsx(don("classeurs", plus_gros)), 21L)

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  court <- function(e) sub(" ; .*$", "", e$motif)
  table_refus <- function(ns) c(
    entete("Fichier", "T avant", "\u03c3_USP avant", "\u03c3_USP sans la faute", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(ns, function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10), resultat(P(n)), court(P(n))), ""), "")
  table_sains <- function(ns) c(
    entete("Fichier", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(ns, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "")
  compte <- function(e, m) sum(e %in% m)
  complets <- c(nf, "feuille pr\u00e9sente deux fois, la seconde fausse")
  lignes <- c(
    "## Ce qui change",
    "",
    "Un classeur `.xlsx` est une archive ZIP, qui porte la taille et une somme de contr\u00f4le (CRC-32) de chacune de ses parties. Le moteur ne les v\u00e9rifiait pas : un fichier ab\u00eem\u00e9 pouvait \u00eatre lu avec une valeur chang\u00e9e, sans message (paragraphe 1). Elles sont maintenant v\u00e9rifi\u00e9es pour chaque partie lue, et un \u00e9cart fait refuser le classeur. Une archive qui porte deux fois la m\u00eame partie est refus\u00e9e aussi.",
    "",
    "**Un point \u00e0 regarder** : un classeur dont les valeurs sont intactes, mais dont l'archive est fausse ou ambigu\u00eb, est refus\u00e9 aussi (paragraphe 2). Aucun des 38 classeurs du d\u00e9p\u00f4t ni aucun export de l'outil n'est dans ce cas (paragraphes 4 et 5).",
    "",
    "Les effets de #717 (lecture d'un CSV) et de #718 (titres d'un triangle) ne se m\u00ealent pas \u00e0 celui-ci : tous les fichiers essay\u00e9s sont des classeurs, et chaque refus nouveau est rendu \u00e0 la lecture, par un motif propre \u00e0 #719 (contr\u00f4l\u00e9).",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "", table_refus(REFUSES[etat == "faux"]),
    sprintf("Essai complet : chacun des %d bits du flux compress\u00e9 de la feuille de l'export des s\u00e9ries, chang\u00e9 seul.", length(e_avant)), "",
    entete("Lecture", "Avant", "Apr\u00e8s"),
    ligne_md("tableau juste", compte(e_avant, "juste"), compte(e_apres, "juste")),
    ligne_md("**tableau faux, accept\u00e9 par l'outil sans message**", compte(e_avant, "faux, accepte"), compte(e_apres, "faux, accepte")),
    ligne_md("tableau faux, refus\u00e9 ensuite", compte(e_avant, "faux"), compte(e_apres, "faux")),
    ligne_md("classeur refus\u00e9 \u00e0 la lecture", compte(e_avant, c("refuse, motif", "refuse, erreur")), compte(e_apres, c("refuse, motif", "refuse, erreur"))), "",
    sprintf("%d alt\u00e9rations sans effet sur les valeurs, lues justement avant, sont donc refus\u00e9es aussi : le contenu extrait n'est plus celui que l'archive d\u00e9crit.", sum(e_avant == "juste" & e_apres != "juste")), "",
    "## 2. Lus justement avant, refus\u00e9s apr\u00e8s", "", table_refus(REFUSES[etat == "juste"]),
    "Deux noms qui ne diff\u00e8rent que par la casse : sous Linux, deux fichiers distincts, et la bonne feuille \u00e9tait lue ; sous Windows, qui les confond, la seconde l'emporterait (raisonnement, non mesur\u00e9).", "",
    "## 3. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
    entete("Fichier", "Motif avant", "Motif apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, A(n)$motif, court(P(n))), ""), "",
    "## 4. Exports de l'outil et formes d'archive l\u00e9gitimes", "", table_sains(SAINS),
    "La derni\u00e8re ligne montre la port\u00e9e du contr\u00f4le : une alt\u00e9ration d'une partie que l'outil ne lit pas n'est pas cherch\u00e9e.", "",
    "## 5. Classeurs du d\u00e9p\u00f4t (`tests/donnees/classeurs/`)", "", table_sains(names(CORPUS)),
    sprintf("Les %d classeurs refus\u00e9s le sont avant comme apr\u00e8s, au m\u00eame motif.", length(CORPUS) - avec_sigma(names(CORPUS))), "",
    "## 6. Textes complets des motifs", "",
    unlist(lapply(complets, function(n) c(sprintf("**%s**", n), "", P(n)$motif, ""))),
    "## 7. Dur\u00e9e", "",
    entete("Mesure (m\u00e9diane)", "Avant", "Apr\u00e8s"),
    ligne_md(sprintf("lecture du plus gros classeur du d\u00e9p\u00f4t, `%s` (%d octets), 21 fois", plus_gros, file.size(don("classeurs", plus_gros))), ms(lire_gros(AVANT)), ms(lire_gros(APRES))),
    ligne_md("somme de contr\u00f4le de 1 Mo d\u00e9compress\u00e9, 5 fois", "\u2014", ms(duree(function() APRES$moteur$.crc32(un_mo), 5L))), "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, segment II-1, donn\u00e9es brutes ; triangles : r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_refuse_apres, juger_bits))
}

# --- Section #720 : feuille a lire masquee -----------------------------------------------
section_720 <- function(AVANT, APRES) {
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  n_f <- 0L
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_xlsx(d, f); f }
  LN <- utils::read.csv(don("donnees_ln.csv")); TRI <- utils::read.csv(don("triangle_mw.csv"))
  # Seconde serie (brouillon) : premiere valeur de xt remplacee, autres egales.
  ANCIEN <- LN; ANCIEN$xt[1L] <- 904.2; TRI_ANCIEN <- TRI; TRI_ANCIEN[1L, "j1"] <- 1962.71
  TYPE <- "http://schemas.openxmlformats.org/officeDocument/2006/relationships/"
  # Classeur de plusieurs feuilles : liste de list(nom, etat (NULL : attribut
  # absent), donnees (NULL : feuille de graphique)), chaque feuille ecrite par
  # l'ecrivain d'avant, puis remises ensemble par la commande zip.
  classeur <- function(feuilles) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("m%02d.xlsx", n_f)); d <- file.path(DOSSIER, sprintf("dm%02d", n_f))
    utils::unzip(exporte(LN, "gabarit.xlsx"), exdir = d)
    remplacer <- function(p, motif, par) { p <- file.path(d, p); s <- paste(readLines(p, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
      if (lengths(regmatches(s, gregexpr(motif, s))) != 1L) pv_refuser("classeur non construit : ", motif)
      m <- regexpr(motif, s); regmatches(s, m) <- par; writeLines(enc2utf8(s), p, useBytes = TRUE) }
    liens <- balises <- ""
    for (i in seq_along(feuilles)) {
      fe <- feuilles[[i]]; graphique <- is.null(fe$donnees); cible <- sprintf(if (graphique) "chartsheets/c%d.xml" else "worksheets/f%d.xml", i)
      dir.create(dirname(file.path(d, "xl", cible)), showWarnings = FALSE)
      if (graphique) writeLines('<chartsheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"/>', file.path(d, "xl", cible)) else {
        x <- tempfile("x", DOSSIER); utils::unzip(exporte(fe$donnees, "une.xlsx"), "xl/worksheets/sheet1.xml", exdir = x)
        file.copy(file.path(x, "xl/worksheets/sheet1.xml"), file.path(d, "xl", cible)) }
      balises <- paste0(balises, sprintf('<sheet name="%s" sheetId="%d"%s r:id="rId5%d"/>', fe$nom, i, if (is.null(fe$etat)) "" else sprintf(' state="%s"', fe$etat), i))
      liens <- paste0(liens, sprintf('<Relationship Id="rId5%d" Type="%s%s" Target="%s"/>', i, TYPE, if (graphique) "chartsheet" else "worksheet", cible))
    }
    remplacer("xl/workbook.xml", "<sheet [^>]*>", balises)
    remplacer("xl/_rels/workbook.xml.rels", "</Relationships>", paste0(liens, "</Relationships>"))
    wd <- setwd(d); on.exit(setwd(wd))
    if (utils::zip(f, sort(list.files(".", recursive = TRUE, all.files = TRUE), method = "radix"), flags = "-9rXq") != 0L) pv_refuser("commande zip en echec")
    f
  }
  fe <- function(nom, donnees, etat = NULL) list(nom = nom, etat = etat, donnees = donnees)
  cas <- function(type, objet, feuilles, ...) list(type = type, voie = "classeur", objet = objet, fichiers = classeur(feuilles), ...)
  existant <- function(f, objet) list(type = "sain", voie = "classeur", objet = objet, fichiers = f)
  corpus <- sort(list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), method = "radix")
  CORPUS <- stats::setNames(lapply(corpus, function(n) existant(don("classeurs", n), if (grepl("triangle", n)) "triangle" else "series")), sprintf("`%s`", corpus))
  MASQUEE <- function(nom, etat) sprintf("Classeur refuse : la premiere feuille de calcul, \"%s\", est masquee (state=\"%s\").", nom, etat)
  ref <- "export Excel des s\u00e9ries"; ref_tri <- "export Excel du triangle"
  CAS <- c(list(
    "export Excel des s\u00e9ries" = existant(exporte(LN, "e_series.xlsx"), "series"),
    "export Excel du triangle" = existant(exporte(TRI, "e_tri.xlsx"), "triangle"),
    "export Excel du trap\u00e8ze" = existant(exporte(utils::read.csv(don("triangle_mw_trapeze.csv")), "e_tra.xlsx"), "triangle"),
    "une feuille, `visible` \u00e9crit" = cas("sain", "series", list(fe("Donnees", LN, "visible"))),
    # Autre feuille que la premiere : sans effet.
    "donn\u00e9es, puis brouillon visible" = cas("nomme", "series", list(fe("Donnees", LN), fe("Ancien", ANCIEN)), nom = "Donnees"),
    "les deux `visible` \u00e9crits" = cas("nomme", "series", list(fe("Donnees", LN, "visible"), fe("Ancien", ANCIEN, "visible")), nom = "Donnees"),
    "donn\u00e9es, puis brouillon `hidden`" = cas("nomme", "series", list(fe("Donnees", LN), fe("Ancien", ANCIEN, "hidden")), nom = "Donnees"),
    "donn\u00e9es, puis brouillon `veryHidden`" = cas("nomme", "series", list(fe("Donnees", LN), fe("Ancien", ANCIEN, "veryHidden")), nom = "Donnees"),
    "graphique `hidden`, puis donn\u00e9es" = cas("nomme", "series", list(fe("Graphique", NULL, "hidden"), fe("Donnees", LN)), nom = "Donnees"),
    "triangle, puis brouillon `hidden`" = cas("nomme", "triangle", list(fe("Triangle", TRI), fe("Ancien", TRI_ANCIEN, "hidden")), nom = "Triangle"),
    "brouillon visible, puis donn\u00e9es" = cas("nomme", "series", list(fe("Ancien", ANCIEN), fe("Donnees", LN)), nom = "Ancien"),
    # Premiere feuille masquee.
    "brouillon `hidden`, puis donn\u00e9es" = cas("refuse_apres", "series", list(fe("Ancien", ANCIEN, "hidden"), fe("Donnees", LN)),
      avant = "faux", motif = MASQUEE("Ancien", "hidden"), sans_faute = ref),
    "brouillon `veryHidden`, puis donn\u00e9es" = cas("refuse_apres", "series", list(fe("Ancien", ANCIEN, "veryHidden"), fe("Donnees", LN)),
      avant = "faux", motif = MASQUEE("Ancien", "veryHidden"), sans_faute = ref),
    "brouillon de triangle `hidden`, puis triangle" = cas("refuse_apres", "triangle", list(fe("Ancien", TRI_ANCIEN, "hidden"), fe("Triangle", TRI)),
      avant = "faux", motif = MASQUEE("Ancien", "hidden"), sans_faute = ref_tri),
    "donn\u00e9es `hidden`, puis feuille de notes" = cas("refuse_apres", "series", list(fe("Donnees", LN, "hidden"), fe("Notes", data.frame(note = "a"))),
      avant = "juste", motif = MASQUEE("Donnees", "hidden"), sans_faute = ref),
    "donn\u00e9es, `state` de valeur inconnue (`Hidden`)" = cas("refuse_apres", "series", list(fe("Donnees", LN, "Hidden"), fe("Ancien", ANCIEN)),
      avant = "juste", motif = "attribut state repete, prefixe, illisible ou de valeur non prevue", sans_faute = ref),
    "feuille de notes `hidden`, puis donn\u00e9es" = cas("refuse_apres", "series", list(fe("Notes", data.frame(note = "a"), "hidden"), fe("Donnees", LN)),
      avant = "refuse", motif = MASQUEE("Notes", "hidden"), sans_faute = ref)),
    CORPUS)

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    suppressWarnings(essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]])))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  # Classeur de plusieurs feuilles : seul ecart admis, le nom de la feuille lue,
  # porte par l'attribut "feuille_lue" du tableau d'apres.
  juger_nomme <- function(a, b, nom) {
    lue <- attr(b$tableau, "feuille_lue"); if (!is.null(b$tableau)) attr(b$tableau, "feuille_lue") <- NULL
    c(juger_sain(a, b), motifs("feuille lue autre que declaree" = !identical(lue, sprintf("\"%s\"", nom))))
  }
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); NOMMES <- du_type("nomme"); REFUSES <- du_type("refuse_apres"); etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  sain <- function(n) juger_sain(A(n), P(n))
  nomme <- function(n) juger_nomme(A(n), P(n), CAS[[n]]$nom)
  refus <- function(n) { k <- CAS[[n]]; juger_refuse_apres(A(n), P(n), P(k$sans_faute), k$avant, k$motif) }
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  blocs <- list(
    "classeurs du corpus : tableau, r\u00e9sultat et motif identiques au bit" = list(n = length(CORPUS), attendu = 38L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(names(CORPUS)), attendu = 36L, echecs = NULL),
    "classeurs d'une feuille visible : identiques au bit, \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 4L, echecs = releve(SAINS, sain)),
    "premi\u00e8re feuille visible, plusieurs feuilles : identiques au bit, feuille nomm\u00e9e, \u03c3_USP rendu" = list(n = avec_sigma(NOMMES), attendu = 7L, echecs = releve(NOMMES, nomme)),
    "lus faux avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "faux"), attendu = 3L, echecs = releve(REFUSES[etat == "faux"], refus)),
    "lus justement avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "juste"), attendu = 2L, echecs = releve(REFUSES[etat == "juste"], refus)),
    "d\u00e9j\u00e0 refus\u00e9 : refus\u00e9 apr\u00e8s" = list(n = sum(etat == "refuse"), attendu = 1L, echecs = releve(REFUSES[etat == "refuse"], refus)))

  n0 <- ref; nn <- NOMMES[1L]; nf <- REFUSES[1L]; kf <- CAS[[nf]]; rf <- P(kf$sans_faute)
  refuse_apres <- function(a = A(nf), b = P(nf), ref = rf, avant = kf$avant, motif = kf$motif) juger_refuse_apres(a, b, ref, avant, motif)
  negatifs <- list(
    "fichier refus\u00e9 apr\u00e8s, jug\u00e9 comme sain" = neg("lecture refusee apres", juger_sain(A(nf), P(nf))),
    "refus d'avant jug\u00e9 comme sain" = neg("lecture refusee avant", juger_sain(P(nf), P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "tableau", A(n0)$tableau[0L, ]), modifier(P(n0), "tableau", P(n0)$tableau[0L, ]))),
    "nom de la feuille lue jug\u00e9 comme un \u00e9cart de tableau" = neg("tableaux lus differents", juger_sain(A(nn), P(nn))),
    "brouillon lu \u00e0 la place des donn\u00e9es" = neg(c("tableaux lus differents", "resultats ou motifs differents", "feuille lue autre que declaree"),
      juger_nomme(A(nn), P("brouillon visible, puis donn\u00e9es"), "Donnees")),
    "feuille lue non nomm\u00e9e" = neg("feuille lue autre que declaree", juger_nomme(A(nn), A(nn), "Donnees")),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_sain(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)))),
    "fichier \u00e0 refuser, lu apr\u00e8s comme avant" = neg("lu apres", refuse_apres(b = A(nf))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", refuse_apres(avant = "juste")),
    "refus rendu par une erreur ordinaire" = neg("refus sans la classe usp_refus_lecture", refuse_apres(b = modifier(P(nf), "motive", FALSE))),
    "refus d'un autre \u00e9tat (`veryHidden`)" = neg("motif de refus inattendu", refuse_apres(b = P(REFUSES[2L]))),
    "r\u00e9f\u00e9rence sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", refuse_apres(ref = P(nf))))
  temoins <- list(juger_sain(A(n0), P(n0)), nomme(nn), refuse_apres())

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  court <- function(e) sub("\\. .*$", "", e$motif)
  table_refus <- function(ns) c(
    entete("Feuilles du classeur, dans l'ordre", "T ou triangle avant", "\u03c3_USP avant", "\u03c3_USP des donn\u00e9es voulues", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(ns, function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10), resultat(P(n)), court(P(n))), ""), "")
  table_sains <- function(ns) c(
    entete("Fichier", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(ns, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "")
  lignes <- c(
    "## Ce qui change",
    "",
    "L'outil lit la premi\u00e8re feuille de calcul du classeur. Si elle \u00e9tait masqu\u00e9e, il en calculait les donn\u00e9es sans le dire, alors que l'utilisateur en voyait une autre (paragraphe 1). Ce classeur est maintenant refus\u00e9 ; le motif nomme la feuille masqu\u00e9e et dit quoi faire. Une feuille masqu\u00e9e qui n'est pas la premi\u00e8re reste sans effet (paragraphe 4).",
    "",
    "**Un point \u00e0 regarder** : un classeur dont les bonnes donn\u00e9es sont elles-m\u00eames dans la premi\u00e8re feuille, masqu\u00e9e, est refus\u00e9 aussi (paragraphe 2).",
    "",
    "La r\u00e8gle ne change pas pour une premi\u00e8re feuille visible : un brouillon plac\u00e9 en t\u00eate est toujours lu (derni\u00e8re ligne du paragraphe 4). D\u00e8s que le classeur a plusieurs feuilles, le message d'import nomme maintenant celle qui est lue ; seuls les refus de la lecture elle-m\u00eame, motif de #720 except\u00e9, ne la nomment pas.",
    "",
    "Les effets de #717, #718 et #719 ne se m\u00ealent pas \u00e0 celui-ci : tous les fichiers essay\u00e9s sont des classeurs, et chaque refus nouveau est rendu \u00e0 la lecture, par un motif propre \u00e0 #720 (contr\u00f4l\u00e9).",
    "",
    "## 1. Lus avec une valeur fausse avant, refus\u00e9s apr\u00e8s", "",
    "Dans le brouillon des s\u00e9ries, la premi\u00e8re valeur de xt est 904,2 au lieu de 104,2 ; dans celui du triangle, la premi\u00e8re valeur de j1 est 1962,71.", "",
    table_refus(REFUSES[etat == "faux"]),
    "## 2. Lus justement avant, refus\u00e9s apr\u00e8s", "", table_refus(REFUSES[etat == "juste"]),
    "## 3. D\u00e9j\u00e0 refus\u00e9 : le motif seul change", "",
    entete("Feuilles du classeur, dans l'ordre", "Motif avant", "Motif apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, A(n)$motif, court(P(n))), ""), "",
    "## 4. Plusieurs feuilles, la premi\u00e8re visible : m\u00eame r\u00e9sultat, feuille nomm\u00e9e", "",
    entete("Feuilles du classeur, dans l'ordre", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Feuille nomm\u00e9e \u00e0 l'import", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(NOMMES, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), attr(P(n)$tableau, "feuille_lue"), oui(!length(nomme(n)))), ""), "",
    "## 5. Exports de l'outil et classeur d'une feuille", "", table_sains(SAINS),
    "## 6. Classeurs du d\u00e9p\u00f4t (`tests/donnees/classeurs/`)", "", table_sains(names(CORPUS)),
    sprintf("Les %d classeurs refus\u00e9s le sont avant comme apr\u00e8s, au m\u00eame motif.", length(CORPUS) - avec_sigma(names(CORPUS))), "",
    "## 7. Texte complet du motif", "", P(nf)$motif, "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, segment II-1, donn\u00e9es brutes ; triangles : r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_nomme, juger_refuse_apres))
}

# --- Section #721 : tabulation et saut de ligne ecrits par reference ---------------------
section_721 <- function(AVANT, APRES) {
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  n_f <- 0L
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_xlsx(d, f); f }
  SS <- "xl/sharedStrings.xml"; FE <- "xl/worksheets/sheet1.xml"
  # Classeur du corpus, retouche : changements, liste de c(partie, de, vers) ;
  # notes, texte d'une seconde feuille "Notes" (NULL : pas de seconde feuille).
  forger <- function(source, changements, notes = NULL) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("r%02d.xlsx", n_f)); d <- file.path(DOSSIER, sprintf("dr%02d", n_f))
    utils::unzip(don("classeurs", "poste-windows", source), exdir = d)
    if (!is.null(notes)) {
      writeBin(charToRaw(paste0('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData><row r="1"><c r="A1" t="s"><v>0</v></c></row></sheetData></worksheet>')),
               file.path(d, "xl/worksheets/sheet2.xml"))
      changements <- c(changements, list(c("xl/workbook.xml", "</sheets>", '<sheet name="Notes" sheetId="2" r:id="rId72"/></sheets>'), c(SS, "</sst>", sprintf("<si><t>%s</t></si></sst>", notes)),
        c("xl/_rels/workbook.xml.rels", "</Relationships>", '<Relationship Id="rId72" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/></Relationships>')))
    }
    for (k in changements) {
      p <- file.path(d, k[1L]); s <- readChar(p, file.size(p), useBytes = TRUE)
      if (lengths(regmatches(s, gregexpr(k[2L], s, fixed = TRUE))) != 1L) pv_refuser("changement non pose : ", k[2L])
      writeBin(charToRaw(sub(k[2L], k[3L], s, fixed = TRUE)), p)
    }
    wd <- setwd(d); on.exit(setwd(wd))
    if (utils::zip(f, sort(list.files(".", recursive = TRUE, all.files = TRUE), method = "radix"), flags = "-9rXq") != 0L) pv_refuser("commande zip en echec")
    f
  }
  en_reference <- function(x) gsub("\n", "&#10;", gsub("\t", "&#9;", x, fixed = TRUE), fixed = TRUE)
  PART <- "xlsxwriter-defaut_series_temoin.xlsx"; LIGNE <- "openpyxl_series_temoin.xlsx"; TRI <- "xlsxwriter-defaut_triangle_temoin.xlsx"
  # Deux fichiers par texte : references, et caracteres en clair (cas "clair").
  paire <- function(objet, source, changements, notes = NULL, lu = TRUE) lapply(list(reference = en_reference, clair = identity), function(f)
    list(type = if (identical(f, identity)) "clair" else "admis", voie = "classeur", objet = objet, lu_apres = lu,
         fichiers = forger(source, lapply(changements, function(k) c(k[1:2], f(k[3L]))), if (!is.null(notes)) f(notes))))
  partage <- function(de, vers) list(c(SS, sprintf("<si><t>%s</t></si>", de), vers))
  refuse <- function(vers, cite) list(type = "refuse", voie = "classeur", objet = "series", cite = cite, fichiers = forger(PART, partage("debut blanc", sprintf("<si><t>%s</t></si>", vers))))
  existant <- function(f, objet) list(type = "sain", voie = "classeur", objet = objet, fichiers = f)
  corpus <- sort(list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), method = "radix")
  CORPUS <- stats::setNames(lapply(corpus, function(n) existant(don("classeurs", n), if (grepl("triangle", n)) "triangle" else "series")), sprintf("`%s`", corpus))
  PAIRES <- list(
    "note de deux lignes, forme \u00e9crite par LibreOffice" = paire("series", PART, partage("debut blanc", "<si><t xml:space=\"preserve\">deux\nlignes</t></si>")),
    "note \u00e0 tabulation" = paire("series", PART, partage("debut blanc", "<si><t>a\tb</t></si>")),
    "note de deux lignes, dans une autre feuille" = paire("series", PART, list(), "deux\nlignes"),
    "triangle, note de deux lignes dans une autre feuille" = paire("triangle", TRI, list(), "deux\nlignes"),
    "note en texte enrichi" = paire("series", PART, partage("debut blanc", "<si><r><rPr><b/></rPr><t>deux</t></r><r><rPr><i/></rPr><t xml:space=\"preserve\">\nlignes</t></r></si>")),
    "note en cha\u00eene en ligne" = paire("series", LIGNE, list(c(FE, "<is><t>debut blanc</t></is>", "<is><t>deux\nlignes</t></is>"))),
    "note, r\u00e9sultat d'une formule" = paire("series", LIGNE, list(c(FE, "<c r=\"D2\" t=\"inlineStr\"><is><t>debut blanc</t></is></c>", "<c r=\"D2\" t=\"str\"><f>A1</f><v>deux\nlignes</v></c>"))),
    "titre de la colonne note sur deux lignes" = paire("series", PART, partage("note", "<si><t>note\ninterne</t></si>")),
    "titre xt suivi d'un saut de ligne" = paire("series", PART, partage("xt", "<si><t>xt\n</t></si>")),
    "valeur 104,2 en texte, suivie d'une tabulation" = paire("series", PART, list(c(FE, "<c r=\"B2\"><v>104.2</v></c>", "<c r=\"B2\" t=\"s\"><v>4</v></c>"), partage("debut blanc", "<si><t>104.2\t</t></si>")[[1L]])),
    "titre xt coup\u00e9 par un saut de ligne" = paire("series", PART, partage("xt", "<si><t>x\nt</t></si>"), lu = FALSE),
    "valeur 104,2 coup\u00e9e par un saut de ligne" = paire("series", PART, list(c(FE, "<c r=\"B2\"><v>104.2</v></c>", "<c r=\"B2\" t=\"s\"><v>4</v></c>"), partage("debut blanc", "<si><t>10\n4.2</t></si>")[[1L]]), lu = FALSE))
  ADMIS <- names(PAIRES); clair_de <- function(n) paste0(n, ", en clair")
  CAS <- c(stats::setNames(lapply(PAIRES, `[[`, "reference"), ADMIS), stats::setNames(lapply(PAIRES, `[[`, "clair"), clair_de(ADMIS)), list(
    "retour chariot, `&#13;`" = refuse("a&#13;b", "chaine no 4 : &#13;"),
    "`&#13;` et `&#10;` c\u00f4te \u00e0 c\u00f4te" = refuse("a&#13;&#10;b", "chaine no 4 : &#13;"),
    "s\u00e9parateur de ligne Unicode, `&#8232;`" = refuse("a&#8232;b", "chaine no 4 : &#8232;"),
    "marque d'ordre des octets, `&#xFEFF;`" = refuse("&#xFEFF;ab", "chaine no 4 : &#xFEFF;"),
    "chiffre, `&#48;`" = refuse("1&#48;4.2", "chaine no 4 : &#48;"),
    "export Excel des s\u00e9ries" = existant(exporte(utils::read.csv(don("donnees_ln.csv")), "e_series.xlsx"), "series"),
    "export Excel du triangle" = existant(exporte(utils::read.csv(don("triangle_mw.csv")), "e_tri.xlsx"), "triangle"),
    "export Excel du trap\u00e8ze" = existant(exporte(utils::read.csv(don("triangle_mw_trapeze.csv")), "e_tra.xlsx"), "triangle")), CORPUS)

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    suppressWarnings(essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]])))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  REGLE <- "sous forme de reference numerique ("
  # Attribut du nom de la feuille lue (#720) retire : seul ecart de #720 ici.
  nu <- function(e) { if (!is.null(e$tableau)) attr(e$tableau, "feuille_lue") <- NULL; e }
  par_regle <- function(e, cite = "") !isTRUE(e$lu) && isTRUE(e$motive) && grepl(paste0(REGLE, cite), e$motif, fixed = TRUE)
  # Fichier a references, refuse avant, lu apres comme le meme fichier en clair.
  juger_admis <- function(a, b, clair, lu) {
    e <- motifs("non refuse avant par la regle des references" = !par_regle(a), "lecture refusee apres" = !isTRUE(b$lu))
    if (length(e)) return(e)
    motifs("tableau ou resultat presque vide" = presque_vide(b) || presque_vide(clair), "tableau autre qu'en clair" = !identical(b$tableau, clair$tableau),
           "resultat ou motif autre qu'en clair" = !identical(b[c("resultat", "T", "sigma", "motif", "avert")], clair[c("resultat", "T", "sigma", "motif", "avert")]),
           "sigma_USP rendu ou refus, autre que declare" = !identical(is.finite(b$sigma), lu))
  }
  juger_refus_garde <- function(a, b, cite) motifs("non refuse avant par la regle des references" = !par_regle(a),
    "non refuse apres pour la reference declaree" = !par_regle(b, paste0(cite, ")")))
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); CLAIRS <- du_type("clair"); REFUSES <- du_type("refuse")
  sain <- function(n) juger_sain(nu(A(n)), nu(P(n)))
  admis <- function(n) juger_admis(A(n), P(n), P(clair_de(n)), CAS[[n]]$lu_apres)
  garde <- function(n) juger_refus_garde(A(n), P(n), CAS[[n]]$cite)
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  blocs <- list(
    "classeurs du corpus : tableau, r\u00e9sultat et motif identiques au bit" = list(n = length(CORPUS), attendu = 38L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(names(CORPUS)), attendu = 36L, echecs = NULL),
    "exports de l'outil : identiques au bit, \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 3L, echecs = releve(SAINS, sain)),
    "caract\u00e8re en clair : identique au bit avant et apr\u00e8s" = list(n = length(CLAIRS), attendu = 12L, echecs = releve(CLAIRS, sain)),
    "r\u00e9f\u00e9rence : refus\u00e9 avant, m\u00eame lecture et m\u00eame r\u00e9sultat qu'en clair apr\u00e8s" = list(n = length(ADMIS), attendu = 12L, echecs = releve(ADMIS, admis)),
    "dont \u03c3_USP rendu apr\u00e8s" = list(n = avec_sigma(ADMIS), attendu = 10L, echecs = NULL),
    "autres r\u00e9f\u00e9rences : refus\u00e9es avant et apr\u00e8s, au m\u00eame constat" = list(n = length(REFUSES), attendu = 5L, echecs = releve(REFUSES, garde)))

  n0 <- SAINS[1L]; na <- ADMIS[1L]; nc <- clair_de(na); coupe <- ADMIS[11L]; nr <- REFUSES[1L]
  decale <- function(e) modifier(e, "sigma", e$sigma * (1 + 2 * .Machine$double.eps))
  vide <- function(e) modifier(e, "tableau", e$tableau[0L, ])
  negatifs <- list(
    "r\u00e9f\u00e9rence jug\u00e9e comme un fichier sain" = neg("lecture refusee avant", juger_sain(A(na), P(na))),
    "refus gard\u00e9, jug\u00e9 comme admis" = neg("lecture refusee apres", juger_admis(A(nr), P(nr), P(nc), TRUE)),
    "fichier sain refus\u00e9 apr\u00e8s" = neg("lecture refusee apres", juger_sain(A(n0), P(nr))),
    "fichiers sains sans ligne" = neg("tableau ou resultat presque vide", juger_sain(vide(A(n0)), vide(P(n0)))),
    "une cellule d'un fichier sain lue autrement" = neg("tableaux lus differents", juger_sain(A(n0), modifier(P(n0), list("tableau", "xt", 7L), 121.29))),
    "\u03c3_USP d'un fichier sain d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents", juger_sain(A(n0), decale(P(n0)))),
    "fichier en clair jug\u00e9 comme refus\u00e9 avant" = neg("non refuse avant par la regle des references", juger_admis(A(nc), P(nc), P(nc), TRUE)),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide", juger_admis(A(na), vide(P(na)), vide(P(nc)), TRUE)),
    "saut de ligne lu comme une espace" = neg("tableau autre qu'en clair", juger_admis(A(na), modifier(P(na), list("tableau", "note", 1L), "deux lignes"), P(nc), TRUE)),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultat ou motif autre qu'en clair", juger_admis(A(na), decale(P(na)), P(nc), TRUE)),
    "titre coup\u00e9 d\u00e9clar\u00e9 \u00e0 \u03c3_USP rendu" = neg("sigma_USP rendu ou refus, autre que declare", juger_admis(A(coupe), P(coupe), P(clair_de(coupe)), TRUE)),
    "r\u00e9f\u00e9rence admise jug\u00e9e comme refus gard\u00e9" = neg("non refuse apres pour la reference declaree", juger_refus_garde(A(na), P(na), "chaine no 4 : &#10;")),
    "refus pour une autre r\u00e9f\u00e9rence" = neg("non refuse apres pour la reference declaree", juger_refus_garde(A(nr), P(REFUSES[3L]), CAS[[nr]]$cite)),
    "refus d'avant remplac\u00e9 par une lecture" = neg("non refuse avant par la regle des references", juger_refus_garde(A(nc), P(nr), CAS[[nr]]$cite)))
  temoins <- list(juger_sain(A(n0), P(n0)), admis(na), admis(coupe), garde(nr))

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  cite <- function(e) sub("^.*reference numerique \\((.*)\\) ; l'outil.*$", "\\1", e$motif)
  table_sains <- function(ns) c(
    entete("Fichier", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(ns, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "")
  lues <- ADMIS[vapply(ADMIS, function(n) CAS[[n]]$lu_apres, NA)]; coupes <- setdiff(ADMIS, lues)
  lignes <- c(
    "## Ce qui change",
    "",
    "Dans le texte d'une cellule, un saut de ligne ou une tabulation peut \u00eatre \u00e9crit en clair, ou par un code : `&#10;`, `&#9;`. LibreOffice \u00e9crit le code (mesur\u00e9 \u00e0 l'audit, N4-5). L'outil refusait ce code partout : une seule note de deux lignes, m\u00eame dans une autre feuille, faisait refuser tout le classeur, et le r\u00e9enregistrer n'y changeait rien. Le code est maintenant lu comme le caract\u00e8re en clair, d\u00e9j\u00e0 admis.",
    "",
    "**Des classeurs refus\u00e9s deviennent lus (paragraphe 1). Aucun classeur d\u00e9j\u00e0 lu ne change de r\u00e9sultat (paragraphes 4 \u00e0 6).** Un titre ou une valeur coup\u00e9s par un saut de ligne restent refus\u00e9s, comme en clair (paragraphe 2). Toutes les autres \u00e9critures par code qui \u00e9taient refus\u00e9es le restent (paragraphe 3).",
    "",
    "Les effets de #717 \u00e0 #720 ne se m\u00ealent pas \u00e0 celui-ci : chaque fichier des paragraphes 1 \u00e0 3 \u00e9tait refus\u00e9 par la r\u00e8gle modifi\u00e9e ici (contr\u00f4l\u00e9). Seul le nom de la feuille lue, ajout\u00e9 par #720 aux classeurs de plusieurs feuilles, est retir\u00e9 avant la comparaison du paragraphe 4.",
    "",
    "## 1. Refus\u00e9s avant, lus apr\u00e8s", "",
    entete("Texte \u00e9crit par code", "Code cit\u00e9 par le refus d'avant", "\u03c3_USP avant", "T ou triangle", "\u03c3_USP apr\u00e8s", "\u03c3_USP, m\u00eame texte en clair", "Tableau et r\u00e9sultat identiques au texte en clair"),
    vapply(lues, function(n) ligne_md(n, sprintf("`%s`", cite(A(n))), resultat(A(n)), Tn(P(n)), resultat(P(n)), resultat(P(clair_de(n))), oui(!length(admis(n)))), ""), "",
    "## 2. Refus\u00e9s avant, toujours refus\u00e9s, comme en clair", "",
    entete("Texte \u00e9crit par code", "Motif apr\u00e8s, le m\u00eame qu'en clair"),
    vapply(coupes, function(n) ligne_md(n, P(n)$motif), ""), "",
    "## 3. Autres codes : toujours refus\u00e9s", "",
    entete("Note \u00e9crite par code", "Code cit\u00e9 avant", "Code cit\u00e9 apr\u00e8s"),
    vapply(REFUSES, function(n) ligne_md(n, sprintf("`%s`", cite(A(n))), sprintf("`%s`", cite(P(n)))), ""), "",
    "La fin du motif change : LibreOffice \u00e9crit lui-m\u00eame `&#13;` pour un retour chariot, et r\u00e9enregistrer ne le retire pas (essai \u00e0 la main, LibreOffice 24.2, hors de ce relev\u00e9). Texte complet au paragraphe 7.", "",
    "## 4. M\u00eames textes en clair : inchang\u00e9s", "", table_sains(CLAIRS),
    "## 5. Exports de l'outil", "", table_sains(SAINS),
    "## 6. Classeurs du d\u00e9p\u00f4t (`tests/donnees/classeurs/`)", "", table_sains(names(CORPUS)),
    sprintf("Les %d classeurs refus\u00e9s le sont avant comme apr\u00e8s, au m\u00eame motif.", length(CORPUS) - avec_sigma(names(CORPUS))), "",
    "## 7. Texte complet du motif", "", "**Avant**", "", A(nr)$motif, "", "**Apr\u00e8s**", "", P(nr)$motif, "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, segment II-1, donn\u00e9es brutes ; triangles : r\u00e9serve n\u00b0 2, segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_admis, juger_refus_garde))
}

# --- Section #749 : lignes et colonnes masquees d'un classeur -----------------------------
section_749 <- function(AVANT, APRES) {
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  n_f <- 0L
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_xlsx(d, f); f }
  LN <- utils::read.csv(don("donnees_ln.csv")); TRI <- utils::read.csv(don("triangle_mw.csv"))
  TRA <- utils::read.csv(don("triangle_mw_trapeze.csv"))
  # Deux annees plus anciennes, placees en lignes 2 et 3 ; huit lignes d'un
  # autre segment, de meme ; colonne de notes.
  ANCIEN <- rbind(data.frame(t = -1:0, xt = c(95, 99), yt = c(85, 60)), LN)
  FILTRE <- rbind(data.frame(segment = "B", xt = LN$xt * 3, yt = LN$yt * 1.7), data.frame(segment = "A", xt = LN$xt, yt = LN$yt))
  NOTE <- cbind(LN, note = 41:48)
  # Classeur de l'ecrivain d'avant, puis attributs poses dans la feuille :
  # lignes, attributs de <row> nommes par la ligne ("*" : toutes les autres) ; tete,
  # XML place avant <sheetData> ; fin, <row> ajoutees ; suite, XML place apres.
  classeur <- function(d, lignes = character(0), tete = "", fin = "", suite = "") {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("m%02d.xlsx", n_f)); x <- file.path(DOSSIER, sprintf("dm%02d", n_f))
    utils::unzip(exporte(d, "gabarit.xlsx"), exdir = x); p <- file.path(x, "xl", "worksheets", "sheet1.xml")
    s <- paste(readLines(p, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    remplacer <- function(de, par) {
      if (lengths(regmatches(s, gregexpr(de, s, fixed = TRUE))) != 1L) pv_refuser("classeur non construit : ", de)
      s <<- sub(de, par, s, fixed = TRUE)
    }
    if ("*" %in% names(lignes)) { autres <- setdiff(seq_len(nrow(d) + 1L), names(lignes))
      lignes <- c(lignes[names(lignes) != "*"], stats::setNames(rep(lignes[["*"]], length(autres)), autres)) }
    for (k in names(lignes)) remplacer(sprintf('<row r="%s">', k), sprintf('<row r="%s" %s>', k, lignes[[k]]))
    if (nzchar(tete)) remplacer("<sheetData>", paste0(tete, "<sheetData>"))
    if (nzchar(fin) || nzchar(suite)) remplacer("</sheetData>", paste0(fin, "</sheetData>", suite))
    writeLines(enc2utf8(s), p, useBytes = TRUE)
    wd <- setwd(x); on.exit(setwd(wd))
    if (utils::zip(f, sort(list.files(".", recursive = TRUE, all.files = TRUE), method = "radix"), flags = "-9rXq") != 0L) pv_refuser("commande zip en echec")
    f
  }
  H <- 'hidden="1"'; deux <- function(a) c("2" = a, "3" = a)
  cols <- function(...) paste0("<cols>", paste0("<col ", c(...), "/>", collapse = ""), "</cols>")
  # Attributs que LibreOffice 24.2 ecrit sur chaque ligne (releve a la main sur un
  # classeur reenregistre, hors de ce script).
  lo <- function(h) sprintf('customFormat="false" ht="15" hidden="%s" customHeight="false" outlineLevel="0" collapsed="false"', h)
  LO_COL <- '<cols><col collapsed="false" customWidth="false" hidden="false" outlineLevel="0" max="16384" min="1" style="0" width="8.68"/></cols>'
  L <- function(k) sprintf(APRES$moteur$TEXTE_REFUS_LIGNES_MASQUEES, k)
  K <- function(k) sprintf(APRES$moteur$MOTIF_COLONNES_MASQUEES, k)
  cas <- function(type, objet, f, ...) list(type = type, voie = "classeur", objet = objet, fichiers = f, ...)
  # refus : lecture, vrai si le refus est leve a la lecture (lignes, forme).
  refuse <- function(objet, f, avant, motif, sans_faute, lecture = TRUE, ...)
    cas("refuse_apres", objet, f, avant = avant, motif = motif, sans_faute = sans_faute, lecture = lecture, ...)
  corpus <- sort(list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), method = "radix")
  CORPUS <- stats::setNames(lapply(corpus, function(n) cas("sain", if (grepl("triangle", n)) "triangle" else "series", don("classeurs", n))), sprintf("`%s`", corpus))
  ls8 <- "export Excel des s\u00e9ries"; lr8 <- "export Excel des s\u00e9ries, r\u00e9serve n\u00b0 1"; lt <- "export Excel du triangle"; lv <- "trap\u00e8ze sans ses deux premi\u00e8res lignes"
  CAS <- c(list(
    "export Excel des s\u00e9ries" = cas("sain", "series", exporte(LN, "e_series.xlsx")),
    "export Excel du triangle" = cas("sain", "triangle", exporte(TRI, "e_tri.xlsx")),
    "export Excel du trap\u00e8ze" = cas("sain", "triangle", exporte(TRA, "e_tra.xlsx")),
    "export Excel des s\u00e9ries, r\u00e9serve n\u00b0 1" = cas("sain", "series", exporte(LN, "e_res.xlsx"), methode = "reserve1"),
    "trap\u00e8ze sans ses deux premi\u00e8res lignes" = cas("sain", "triangle", exporte(TRA[-(1:2), ], "e_trv.xlsx")),
    "s\u00e9ries, `hidden=\"false\"` sur toutes les lignes et colonnes (forme de LibreOffice)" = cas("sain", "series", classeur(LN, c("*" = lo("false")), LO_COL)),
    "s\u00e9ries, `zeroHeight` et colonnes D \u00e0 XFD masqu\u00e9es (forme de XlsxWriter)" = cas("sain", "series",
      classeur(LN, tete = paste0('<sheetFormatPr defaultRowHeight="15" zeroHeight="1"/>', cols('min="4" max="16384" width="0" hidden="1" customWidth="1"')))),
    "triangle, colonnes J \u00e0 XFD masqu\u00e9es" = cas("sain", "triangle", classeur(TRI, tete = cols('min="10" max="16384" hidden="1"'))),
    "s\u00e9ries, ligne 10 masqu\u00e9e, formule de r\u00e9sultat vide" = cas("sain", "series",
      classeur(LN, fin = '<row r="10" hidden="1"><c r="A10" t="str"><f>A9</f><v></v></c></row>')),
    "s\u00e9ries, colonne de notes visible" = cas("sain", "series", classeur(NOTE)),
    "s\u00e9ries, colonne de notes masqu\u00e9e" = cas("note", "series", classeur(NOTE, tete = cols('min="4" max="4" hidden="1"')), colonnes = 4L),
    # Lus avant sur d'autres donnees que celles vues.
    "primes, 2 ann\u00e9es anciennes masqu\u00e9es" = refuse("series", classeur(ANCIEN, deux(H)), "faux", L("2, 3"), ls8),
    "r\u00e9serve n\u00b0 1, m\u00eame classeur" = refuse("series", classeur(ANCIEN, deux(H)), "faux", L("2, 3"), lr8, methode = "reserve1"),
    "primes, m\u00eames ann\u00e9es, plan repli\u00e9" = refuse("series", classeur(ANCIEN, c(deux('hidden="1" outlineLevel="1"'), "4" = 'collapsed="1"')), "faux", L("2, 3"), ls8),
    "primes, m\u00eames ann\u00e9es, `ht=\"0\"`" = refuse("series", classeur(ANCIEN, deux('ht="0" customHeight="1"')), "faux", L("2, 3"), ls8),
    "primes, m\u00eames ann\u00e9es, forme de LibreOffice" = refuse("series", classeur(ANCIEN, c(deux(lo("true")), "*" = lo("false")), LO_COL), "faux", L("2, 3"), ls8),
    "primes, 8 lignes d'un autre segment filtr\u00e9es" = refuse("series",
      classeur(FILTRE, stats::setNames(rep(H, 8L), 2:9), suite = '<autoFilter ref="A1:C17"/>'), "faux", L("2, 3, 4, 5, 6 et 3 autre(s)"), ls8),
    "triangle, j6 et j7 masqu\u00e9es" = refuse("triangle", classeur(TRI, tete = cols('min="8" max="9" hidden="1"')), "faux", K("H, I"), "export Excel du trap\u00e8ze", lecture = FALSE),
    "trap\u00e8ze, deux premi\u00e8res lignes masqu\u00e9es" = refuse("triangle", classeur(TRA, deux(H)), "faux", L("2, 3"), lv),
    # Lus justement avant.
    "s\u00e9ries, ligne d'en-t\u00eate masqu\u00e9e" = refuse("series", classeur(LN, c("1" = H)), "juste", L("1"), ls8),
    "s\u00e9ries, colonne yt masqu\u00e9e" = refuse("series", classeur(LN, tete = cols('min="3" max="3" hidden="1"')), "juste", K("C"), ls8, lecture = FALSE),
    "s\u00e9ries, colonne t masqu\u00e9e" = refuse("series", classeur(LN, tete = cols('min="1" max="1" hidden="1"')), "juste", K("A"), ls8, lecture = FALSE),
    "s\u00e9ries, colonne yt de largeur nulle (`width=\"0\"`, forme de XlsxWriter)" = refuse("series", classeur(LN, tete = cols('min="3" max="3" width="0" customWidth="1"')), "juste", K("C"), ls8, lecture = FALSE),
    "triangle, colonne i masqu\u00e9e" = refuse("triangle", classeur(TRI, tete = cols('min="1" max="1" hidden="1"')), "juste", K("A"), lt, lecture = FALSE),
    "triangle, derni\u00e8re ligne masqu\u00e9e" = refuse("triangle", classeur(TRI, c("9" = H)), "juste", L("9"), lt),
    "s\u00e9ries, `hidden=\"TRUE\"` sur la ligne 2 (forme non pr\u00e9vue)" = refuse("series", classeur(LN, c("2" = 'hidden="TRUE"')), "juste",
      sprintf(APRES$moteur$TEXTE_REFUS_FORME_MASQUAGE, "ligne 2 : hidden"), ls8),
    # Deja refuse.
    "s\u00e9ries, note seule en ligne 10 masqu\u00e9e" = refuse("series", classeur(LN, fin = '<row r="10" hidden="1"><c r="D10" t="inlineStr"><is><t>total</t></is></c></row>'),
      "refuse", L("10"), ls8)),
    CORPUS)

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    suppressWarnings(essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]])))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  # Colonne masquee non lue : seul ecart admis, l'attribut "colonnes_masquees".
  juger_note <- function(a, b, colonnes) {
    k <- attr(b$tableau, "colonnes_masquees"); if (!is.null(b$tableau)) attr(b$tableau, "colonnes_masquees") <- NULL
    c(juger_sain(a, b), motifs("colonnes masquees autres que declarees" = !identical(k, colonnes)))
  }
  # Refus au motif exact, a la lecture (erreur de classe usp_refus_lecture) ou a
  # l'interpretation ; ref : essai d'apres du fichier des donnees voulues.
  juger_refus <- function(a, b, ref, avant, motif, lecture) {
    e <- motifs("fichier des donnees voulues sans sigma_USP" = !is.finite(ref$sigma),
                "tableau d'avant presque vide" = !isTRUE(a$lu) || presque_vide(a))
    if (length(e)) return(e)
    etat <- if (!is.finite(a$sigma)) "refuse" else if (identical(a$sigma, ref$sigma)) "juste" else "faux"
    e <- motifs("etat d'avant autre que declare" = !identical(etat, avant), "calcule apres" = is.finite(b$sigma) || !is.null(b$resultat))
    if ("calcule apres" %in% e) return(e)
    c(e, motifs("refus sans la classe usp_refus_lecture" = lecture && !isTRUE(b$motive),
                "refus a la lecture d'une colonne" = !lecture && !isTRUE(b$lu),
                "motif de refus inattendu" = !identical(b$motif, motif)))
  }
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); NOTES <- du_type("note"); REFUSES <- du_type("refuse_apres"); etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  sain <- function(n) juger_sain(A(n), P(n))
  note <- function(n) juger_note(A(n), P(n), CAS[[n]]$colonnes)
  refus <- function(n, a = A(n), b = P(n), k = CAS[[n]], ref = P(k$sans_faute)) juger_refus(a, b, ref, k$avant, k$motif, k$lecture)
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  blocs <- list(
    "lus avant sur d'autres donn\u00e9es que celles vues : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "faux"), attendu = 8L, echecs = releve(REFUSES[etat == "faux"], refus)),
    "lus justement avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "juste"), attendu = 7L, echecs = releve(REFUSES[etat == "juste"], refus)),
    "d\u00e9j\u00e0 refus\u00e9 : refus\u00e9 apr\u00e8s" = list(n = sum(etat == "refuse"), attendu = 1L, echecs = releve(REFUSES[etat == "refuse"], refus)),
    "exports de l'outil et masquages sans effet : identiques au bit, \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 10L, echecs = releve(SAINS, sain)),
    "colonne masqu\u00e9e non lue : identique au bit \u00e0 l'attribut pr\u00e8s, \u03c3_USP rendu" = list(n = avec_sigma(NOTES), attendu = 1L, echecs = releve(NOTES, note)),
    "classeurs du corpus : tableau, r\u00e9sultat et motif identiques au bit" = list(n = length(CORPUS), attendu = 38L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(names(CORPUS)), attendu = 36L, echecs = NULL))

  n0 <- ls8; nn <- NOTES[1L]; nl <- REFUSES[1L]; nk <- "triangle, j6 et j7 masqu\u00e9es"
  declare <- function(n, ...) utils::modifyList(CAS[[n]], list(...))
  negatifs <- list(
    "fichier masqu\u00e9, lu apr\u00e8s comme avant" = neg("calcule apres", refus(nl, b = A(nl))),
    "colonne masqu\u00e9e, lue apr\u00e8s comme avant" = neg("calcule apres", refus(nk, b = A(nk))),
    "fichier refus\u00e9 apr\u00e8s, jug\u00e9 comme sain" = neg("lecture refusee apres", sain(nl)),
    "refus d'avant jug\u00e9 comme sain" = neg("lecture refusee avant", juger_sain(P(nl), P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "tableau", A(n0)$tableau[0L, ]), modifier(P(n0), "tableau", P(n0)$tableau[0L, ]))),
    "tableau d'avant sans ligne, jug\u00e9 refus\u00e9" = neg("tableau d'avant presque vide", refus(nl, a = modifier(A(nl), "tableau", A(nl)$tableau[0L, ]))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_sain(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)))),
    "attribut jug\u00e9 comme un \u00e9cart de tableau" = neg("tableaux lus differents", sain(nn)),
    "attribut absent alors qu'une colonne est masqu\u00e9e" = neg("colonnes masquees autres que declarees", juger_note(A(nn), A(nn), CAS[[nn]]$colonnes)),
    "colonne de notes masqu\u00e9e, jug\u00e9e refus\u00e9e" = neg("calcule apres",
      juger_refus(A(nn), P(nn), P(n0), "juste", K("D"), FALSE)),
    "refus d'une ligne sans la classe `usp_refus_lecture`" = neg("refus sans la classe usp_refus_lecture", refus(nl, b = modifier(P(nl), "motive", FALSE))),
    "refus d'une colonne lev\u00e9 \u00e0 la lecture" = neg("refus a la lecture d'une colonne", refus(nk, b = modifier(P(nk), "lu", FALSE))),
    "refus d'autres lignes" = neg("motif de refus inattendu", refus(nl, k = declare(nl, motif = L("2")))),
    "lecture d\u00e9cal\u00e9e d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", refus(nl, k = declare(nl, avant = "juste"))),
    "donn\u00e9es voulues sans \u03c3_USP" = neg("fichier des donnees voulues sans sigma_USP", refus(nl, ref = P(nl))))
  temoins <- list(sain(n0), note(nn), refus(nl), refus(nk))

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  court <- function(e) sub(" (L'outil lit toutes|Leurs valeurs seraient|;) .*$", "", e$motif)
  table_sains <- function(ns, juge = sain) c(
    entete("Classeur", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(ns, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(juge(n)))), ""), "")
  lignes <- c(
    "## Ce qui change",
    "",
    "L'outil lisait toutes les lignes et toutes les colonnes utiles d'un classeur, m\u00eame masqu\u00e9es, filtr\u00e9es ou repli\u00e9es, sans le dire. Il refuse maintenant le classeur si une ligne qui porte une valeur, ou une colonne qu'il lit, est masqu\u00e9e ou de dimension nulle. Le motif cite les lignes ou les colonnes et dit quoi faire.",
    "",
    "**\u00c0 regarder d'abord : le paragraphe 1.** Des classeurs dont les donn\u00e9es \u00e9taient justes, mais en partie masqu\u00e9es, donnaient le bon \u03c3_USP et sont refus\u00e9s aussi. Il suffit d'afficher la ligne ou la colonne et d'enregistrer. LibreOffice 24.2 affiche une ligne ou une colonne de dimension nulle sans `hidden` (essai \u00e0 la main, hors de ce relev\u00e9) ; elle est refus\u00e9e quand m\u00eame, Excel n'ayant pas \u00e9t\u00e9 essay\u00e9.",
    "",
    "**Un \u00e9cart avec la r\u00e8gle retenue en s\u00e9ance** : elle citait `zeroHeight` ; il reste sans effet. Cet attribut ne masque que les lignes absentes du fichier : LibreOffice 24.2 affiche les lignes \u00e9crites (essai \u00e0 la main, hors de ce relev\u00e9), et XlsxWriter l'emploie pour cacher les lignes inutilis\u00e9es (paragraphe 4).",
    "",
    "Une colonne masqu\u00e9e que l'outil ne lit pas (notes) et une ligne masqu\u00e9e sans valeur restent sans effet (paragraphe 4).",
    "",
    "## 1. Lus justement avant, refus\u00e9s apr\u00e8s", "",
    entete("Classeur", "T ou triangle avant", "\u03c3_USP avant", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "juste"], function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), resultat(P(n)), court(P(n))), ""), "",
    "## 2. Lus avant sur d'autres donn\u00e9es que celles vues, refus\u00e9s apr\u00e8s", "",
    entete("Classeur", "T ou triangle avant", "\u03c3_USP avant", "\u03c3_USP des donn\u00e9es visibles", "Apr\u00e8s", "Motif rendu apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "faux"], function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10), resultat(P(n)), court(P(n))), ""), "",
    "Les donn\u00e9es visibles du triangle sans j6 ni j7 sont celles de `tests/donnees/triangle_mw_trapeze.csv`.", "",
    "## 3. D\u00e9j\u00e0 refus\u00e9 : le motif seul change", "",
    entete("Classeur", "Motif avant", "Motif apr\u00e8s (d\u00e9but)"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, A(n)$motif, court(P(n))), ""), "",
    "## 4. Inchang\u00e9s : exports de l'outil, masquages sans effet", "", table_sains(SAINS),
    "Colonne masqu\u00e9e que l'outil ne lit pas : le tableau lu porte en plus sa position (attribut `colonnes_masquees`).", "", table_sains(NOTES, note),
    "## 5. Classeurs du d\u00e9p\u00f4t (`tests/donnees/classeurs/`)", "", table_sains(names(CORPUS)),
    sprintf("Les %d classeurs refus\u00e9s le sont avant comme apr\u00e8s, au m\u00eame motif.", length(CORPUS) - avec_sigma(names(CORPUS))), "",
    "## 6. Textes complets des motifs", "", paste("-", c(P(nl)$motif, P(nk)$motif, P("s\u00e9ries, `hidden=\"TRUE\"` sur la ligne 2 (forme non pr\u00e9vue)")$motif)), "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, donn\u00e9es brutes, sauf mention de la r\u00e9serve n\u00b0 1 ; triangles : r\u00e9serve n\u00b0 2 ; segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_note, juger_refus))
}

# --- Section #764 : formules sans resultat enregistre --------------------------------------
AVANT_764 <- "0c9fe846f6773d1b89bcc7d6eac48c28d7f171c4"
MD5_AVANT_764 <- "7de1b82b34770ee2c8bc5d91e3c87927"
section_764 <- function(AVANT, APRES) {
  don <- function(...) file.path(RACINE, "tests", "donnees", ...)
  n_f <- 0L
  exporte <- function(d, nom) { f <- file.path(DOSSIER, nom); AVANT$moteur$engine_ecrire_xlsx(d, f); f }
  LN <- utils::read.csv(don("donnees_ln.csv")); TRI <- utils::read.csv(don("triangle_mw.csv"))
  TRA <- utils::read.csv(don("triangle_mw_trapeze.csv")); NOTE <- cbind(LN, note = 41:48)
  # Classeur de l'ecrivain d'avant dont les cellules cel (XML nomme par la
  # reference, en ordre de lecture) remplacent celles du tableau ; absentes de
  # lui, elles sont ajoutees en fin de ligne, ou dans une ligne nouvelle.
  classeur <- function(d, cel) {
    n_f <<- n_f + 1L; f <- file.path(DOSSIER, sprintf("g%02d.xlsx", n_f)); x <- file.path(DOSSIER, sprintf("dg%02d", n_f))
    utils::unzip(exporte(d, "gabarit.xlsx"), exdir = x); p <- file.path(x, "xl", "worksheets", "sheet1.xml")
    s <- paste(readLines(p, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    for (ref in names(cel)) {
      k <- sub("^[A-Z]+", "", ref); ligne <- sprintf('<row r="%s">', k)
      if (!grepl(ligne, s, fixed = TRUE)) s <- sub("</sheetData>", paste0(ligne, "</row></sheetData>"), s, fixed = TRUE)
      m <- regexpr(sprintf('<c r="%s"[^>]*>.*?</c>', ref), s, perl = TRUE)
      if (m > 0L) regmatches(s, m) <- cel[[ref]] else {
        m <- regexpr(paste0(ligne, ".*?(?=</row>)"), s, perl = TRUE); regmatches(s, m) <- paste0(regmatches(s, m), cel[[ref]]) }
      if (lengths(regmatches(s, gregexpr(cel[[ref]], s, fixed = TRUE))) != 1L) pv_refuser("classeur non construit : ", ref)
    }
    writeLines(enc2utf8(s), p, useBytes = TRUE)
    wd <- setwd(x); on.exit(setwd(wd))
    if (utils::zip(f, sort(list.files(".", recursive = TRUE, all.files = TRUE), method = "radix"), flags = "-9rXq") != 0L) pv_refuser("commande zip en echec")
    f
  }
  # Formule sans resultat, et avec : ecritures essayees ; %s, la reference.
  SANS <- '<c r="%s"><f>1+1</f></c>'; VIDE <- '<c r="%s"><f>1+1</f><v/></c>'; LXML <- '<c r="%s"><f>1+1</f><v></v></c>'
  TEXTE <- '<c r="%s" t="str"><f>1+1</f></c>'; PARTAGEE <- '<c r="%s"><f t="shared" si="0"/></c>'
  fo <- function(refs, forme = SANS) stats::setNames(sprintf(forme, refs), refs)
  avec_valeur <- function(ref, v) stats::setNames(sprintf('<c r="%s"><f>1+1</f><v>%s</v></c>', ref, sprintf("%.15g", v)), ref)
  PROJECTIONS <- unlist(lapply(3:9, function(i) paste0(LETTERS[(12L - i):9L], i)))
  L <- function(k) sprintf(APRES$moteur$TEXTE_REFUS_FORMULES, k)
  cas <- function(type, objet, f, ...) list(type = type, voie = "classeur", objet = objet, fichiers = f, ...)
  refuse <- function(objet, f, avant, positions, sans_faute, ...)
    cas("refuse_apres", objet, f, avant = avant, motif = L(positions), positions = positions, sans_faute = sans_faute, ...)
  corpus <- sort(list.files(don("classeurs"), "\\.xlsx$", recursive = TRUE), method = "radix")
  CORPUS <- stats::setNames(lapply(corpus, function(n) cas("sain", if (grepl("triangle", n)) "triangle" else "series", don("classeurs", n))), sprintf("`%s`", corpus))
  ls8 <- "export Excel des s\u00e9ries"; lr8 <- "export Excel des s\u00e9ries, r\u00e9serve n\u00b0 1"; lt <- "export Excel du triangle"; lz <- "export Excel du trap\u00e8ze"
  CAS <- c(list(
    "export Excel des s\u00e9ries" = cas("sain", "series", exporte(LN, "e_series.xlsx")),
    "export Excel du triangle" = cas("sain", "triangle", exporte(TRI, "e_tri.xlsx")),
    "export Excel du trap\u00e8ze" = cas("sain", "triangle", exporte(TRA, "e_tra.xlsx")),
    "export Excel des s\u00e9ries, r\u00e9serve n\u00b0 1" = cas("sain", "series", exporte(LN, "e_res.xlsx"), methode = "reserve1"),
    "s\u00e9ries, derni\u00e8re ann\u00e9e en formules, valeurs enregistr\u00e9es" = cas("sain", "series",
      classeur(LN, c(avec_valeur("A9", LN$t[8L]), avec_valeur("B9", LN$xt[8L]), avec_valeur("C9", LN$yt[8L])))),
    "s\u00e9ries, colonne de notes en formules, valeurs enregistr\u00e9es" = cas("sain", "series",
      classeur(NOTE, unlist(lapply(2:9, function(i) avec_valeur(paste0("D", i), i))))),
    "s\u00e9ries, ligne de r\u00e9serve, formules de r\u00e9sultat vide (`t=\"str\"`, `<v></v>`, forme de LibreOffice)" = cas("sain", "series",
      classeur(LN, fo(c("A10", "B10", "C10"), '<c r="%s" t="str"><f>1+1</f><v></v></c>'))),
    "s\u00e9ries, ligne de r\u00e9serve, formules de r\u00e9sultat vide (`t=\"str\"`, `<v/>`)" = cas("sain", "series",
      classeur(LN, fo(c("A10", "B10", "C10"), '<c r="%s" t="str"><f>1+1</f><v/></c>'))),
    "s\u00e9ries, ligne mise en forme sans valeur ni formule" = cas("sain", "series", classeur(LN, fo(c("A10", "B10", "C10"), '<c r="%s"><v/></c>'))),
    # Lus justement avant : cout de la regle.
    "s\u00e9ries, colonne de notes en formules" = refuse("series", classeur(NOTE, fo(paste0("D", 2:9))), "juste", "D2, D3, D4, D5, D6 et 3 autre(s)", ls8),
    "r\u00e9serve n\u00b0 1, m\u00eame classeur" = refuse("series", classeur(NOTE, fo(paste0("D", 2:9))), "juste", "D2, D3, D4, D5, D6 et 3 autre(s)", lr8, methode = "reserve1"),
    "s\u00e9ries, ligne de r\u00e9serve (ligne 10) en formules" = refuse("series", classeur(LN, fo(c("A10", "B10", "C10"))), "juste", "A10, B10, C10", ls8),
    "s\u00e9ries, une formule \u00e0 l'\u00e9cart du tableau (F12)" = refuse("series", classeur(LN, fo("F12")), "juste", "F12", ls8),
    "triangle, projections sous la diagonale en formules" = refuse("triangle", classeur(TRI, fo(PROJECTIONS)), "juste", "I3, H4, I4, G5, H5 et 23 autre(s)", lt),
    # Lus faux avant.
    "primes, derni\u00e8re ann\u00e9e en formules (sans `<v>`)" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"))), "faux", "A9, B9, C9", ls8),
    "r\u00e9serve n\u00b0 1, derni\u00e8re ann\u00e9e en formules" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"))), "faux", "A9, B9, C9", lr8, methode = "reserve1"),
    "primes, m\u00eame ann\u00e9e, `<v/>` (forme d'openpyxl sans `lxml`)" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"), VIDE)), "faux", "A9, B9, C9", ls8),
    "primes, m\u00eame ann\u00e9e, `t=\"str\"` sans `<v>`" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"), TEXTE)), "faux", "A9, B9, C9", ls8),
    "primes, m\u00eame ann\u00e9e, formules partag\u00e9es" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"), PARTAGEE)), "faux", "A9, B9, C9", ls8),
    "primes, deux derni\u00e8res ann\u00e9es en formules" = refuse("series", classeur(LN, fo(c("A8", "B8", "C8", "A9", "B9", "C9"))), "faux", "A8, B8, C8, A9, B9 et 1 autre(s)", ls8),
    "trap\u00e8ze, derni\u00e8re ligne en formules" = refuse("triangle", classeur(TRA, fo(c("A9", "B9"))), "faux", "A9, B9", lz),
    "triangle, derni\u00e8re colonne en formules (en-t\u00eate et montant)" = refuse("triangle", classeur(TRI, fo(c("I1", "I2"))), "faux", "I1, I2", lt),
    # Deja refuses.
    "primes, derni\u00e8re ann\u00e9e en formules, `<v></v>` (forme d'openpyxl avec `lxml`)" = refuse("series", classeur(LN, fo(c("A9", "B9", "C9"), LXML)), "refuse", "A9, B9, C9", ls8),
    "primes, dernier montant y_t seul en formule" = refuse("series", classeur(LN, fo("C9")), "refuse", "C9", ls8),
    "triangle, montant seul de la derni\u00e8re colonne en formule" = refuse("triangle", classeur(TRI, fo("I2")), "refuse", "I2", lt)),
    CORPUS)

  noms <- names(CAS)
  if (anyDuplicated(noms)) pv_refuser("cas en double")
  plan <- expand.grid(cas = noms, moteur = c("avant", "apres"), stringsAsFactors = FALSE)
  cles <- paste(plan$moteur, plan$cas)
  r <- executer_tout(stats::setNames(seq_along(cles), cles), function(i)
    suppressWarnings(essayer(if (plan$moteur[i] == "avant") AVANT else APRES, CAS[[plan$cas[i]]])))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  # Refus a la lecture, au motif exact ; ref : essai d'apres du fichier des memes
  # donnees en valeurs. Un fichier calcule avant ne l'est pas sur un tableau vide.
  juger_refus <- function(a, b, ref, avant, motif) {
    e <- motifs("tableau d'avant presque vide" = is.finite(a$sigma) && presque_vide(a))
    if (length(e)) return(e)
    c(juger_refuse_apres(a, b, ref, avant, motif), motifs("texte du motif non exact" = !isTRUE(b$lu) && !identical(b$motif, motif)))
  }
  du_type <- function(t) setdiff(noms[vapply(CAS, `[[`, "", "type") == t], names(CORPUS))
  releve <- function(ns, juge) unlist(lapply(ns, function(n) relever(n, juge(n))))
  SAINS <- du_type("sain"); REFUSES <- du_type("refuse_apres"); etat <- vapply(CAS[REFUSES], `[[`, "", "avant")
  sain <- function(n) juger_sain(A(n), P(n))
  refus <- function(n, a = A(n), b = P(n), k = CAS[[n]], ref = P(k$sans_faute)) juger_refus(a, b, ref, k$avant, k$motif)
  avec_sigma <- function(ns) sum(vapply(ns, function(n) is.finite(P(n)$sigma), NA))
  blocs <- list(
    "lus justement avant : refus\u00e9s apr\u00e8s (co\u00fbt)" = list(n = sum(etat == "juste"), attendu = 5L, echecs = releve(REFUSES[etat == "juste"], refus)),
    "lus faux avant : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "faux"), attendu = 8L, echecs = releve(REFUSES[etat == "faux"], refus)),
    "d\u00e9j\u00e0 refus\u00e9s : refus\u00e9s apr\u00e8s" = list(n = sum(etat == "refuse"), attendu = 3L, echecs = releve(REFUSES[etat == "refuse"], refus)),
    "exports de l'outil et formules \u00e0 r\u00e9sultat : identiques au bit, \u03c3_USP rendu" = list(n = avec_sigma(SAINS), attendu = 9L, echecs = releve(SAINS, sain)),
    "classeurs du corpus : tableau, r\u00e9sultat et motif identiques au bit" = list(n = length(CORPUS), attendu = 38L, echecs = releve(names(CORPUS), sain)),
    "dont classeurs \u00e0 \u03c3_USP rendu" = list(n = avec_sigma(names(CORPUS)), attendu = 36L, echecs = NULL))

  n0 <- ls8; nl <- REFUSES[etat == "faux"][1L]; nj <- REFUSES[etat == "juste"][1L]
  declare <- function(n, ...) utils::modifyList(CAS[[n]], list(...))
  negatifs <- list(
    "ann\u00e9e en formules, lue apr\u00e8s comme avant" = neg("lu apres", refus(nl, b = A(nl))),
    "fichier refus\u00e9 apr\u00e8s, jug\u00e9 comme sain" = neg("lecture refusee apres", sain(nl)),
    "refus d'avant jug\u00e9 comme sain" = neg("lecture refusee avant", juger_sain(P(nl), P(n0))),
    "tableaux sans ligne" = neg("tableau ou resultat presque vide",
      juger_sain(modifier(A(n0), "tableau", A(n0)$tableau[0L, ]), modifier(P(n0), "tableau", P(n0)$tableau[0L, ]))),
    "tableau d'avant sans ligne, jug\u00e9 refus\u00e9" = neg("tableau d'avant presque vide", refus(nl, a = modifier(A(nl), "tableau", A(nl)$tableau[0L, ]))),
    "derni\u00e8re ann\u00e9e perdue, jug\u00e9e saine" = neg(c("tableaux lus differents", "resultats ou motifs differents"), juger_sain(A(n0), A(nl))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg("resultats ou motifs differents",
      juger_sain(A(n0), modifier(P(n0), "sigma", P(n0)$sigma * (1 + 2 * .Machine$double.eps)))),
    "lecture fausse d\u00e9clar\u00e9e juste" = neg("etat d'avant autre que declare", refus(nl, k = declare(nl, avant = "juste"))),
    "refus sans la classe `usp_refus_lecture`" = neg("refus sans la classe usp_refus_lecture", refus(nl, b = modifier(P(nl), "motive", FALSE))),
    "refus d'autres cellules" = neg(c("motif de refus inattendu", "texte du motif non exact"), refus(nl, k = declare(nl, motif = L("A9")))),
    "motif suivi d'un autre texte" = neg("texte du motif non exact", refus(nl, b = modifier(P(nl), "motif", paste(P(nl)$motif, "x")))),
    "donn\u00e9es en valeurs sans \u03c3_USP" = neg("fichier sans la faute sans sigma_USP", refus(nl, ref = P(nl))))
  temoins <- list(sain(n0), refus(nl), refus(nj))

  resultat <- function(e) if (is.finite(e$sigma)) cel(e$sigma, 10) else "refus\u00e9"
  Tn <- function(e) if (is.na(e$T)) "\u2014" else e$T
  table_sains <- function(ns) c(
    entete("Classeur", "T ou triangle", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Tableau, r\u00e9sultat et motif identiques"),
    vapply(ns, function(n) ligne_md(n, Tn(P(n)), resultat(A(n)), resultat(P(n)), oui(!length(sain(n)))), ""), "")
  lignes <- c(
    "## Ce qui change",
    "",
    "Un classeur \u00e9crit par un script, et jamais ouvert dans un tableur, peut contenir des formules sans leur r\u00e9sultat. L'outil ne calcule pas les formules : il lisait ces cellules comme vides, et une ann\u00e9e enti\u00e8re pouvait dispara\u00eetre sans message (paragraphe 2). Il refuse maintenant le classeur d\u00e8s qu'une formule de la feuille lue n'a pas de r\u00e9sultat enregistr\u00e9. Le motif cite les cellules et dit quoi faire.",
    "",
    "**\u00c0 regarder d'abord, le co\u00fbt : le paragraphe 1.** Des classeurs jamais calcul\u00e9s, dont les donn\u00e9es \u00e9taient des valeurs et les seules formules des notes, des lignes de r\u00e9serve ou des projections, donnaient le bon \u03c3_USP et sont refus\u00e9s aussi. Il suffit d'ouvrir le classeur dans un tableur et de l'enregistrer (essai \u00e0 la main avec LibreOffice 24.2, hors de ce relev\u00e9), ou de remplacer ces formules par leurs valeurs.",
    "",
    "Une formule dont le r\u00e9sultat est enregistr\u00e9 est lue comme avant, m\u00eame si ce r\u00e9sultat est un texte vide (paragraphe 4). Limite : XlsxWriter enregistre 0 comme r\u00e9sultat d'une formule qu'il n'a pas calcul\u00e9e ; cette r\u00e8gle ne le voit pas (un montant nul est refus\u00e9 par une autre ; essai \u00e0 la main).",
    "",
    "## 1. Lus justement avant, refus\u00e9s apr\u00e8s (co\u00fbt)", "",
    entete("Classeur jamais calcul\u00e9", "T ou triangle avant", "\u03c3_USP avant", "Apr\u00e8s", "Cellules cit\u00e9es par le refus"),
    vapply(REFUSES[etat == "juste"], function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), resultat(P(n)), CAS[[n]]$positions), ""), "",
    "## 2. Lus avec une ou deux ann\u00e9es en moins avant, refus\u00e9s apr\u00e8s", "",
    entete("Classeur jamais calcul\u00e9", "T ou triangle avant", "\u03c3_USP avant", "\u03c3_USP des m\u00eames donn\u00e9es en valeurs", "Apr\u00e8s", "Cellules cit\u00e9es par le refus"),
    vapply(REFUSES[etat == "faux"], function(n) ligne_md(n, Tn(A(n)), resultat(A(n)), cel(P(CAS[[n]]$sans_faute)$sigma, 10), resultat(P(n)), CAS[[n]]$positions), ""), "",
    "## 3. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
    entete("Classeur jamais calcul\u00e9", "Motif avant", "Cellules cit\u00e9es apr\u00e8s"),
    vapply(REFUSES[etat == "refuse"], function(n) ligne_md(n, A(n)$motif, CAS[[n]]$positions), ""), "",
    "## 4. Inchang\u00e9s : exports de l'outil, formules \u00e0 r\u00e9sultat enregistr\u00e9", "", table_sains(SAINS),
    "## 5. Classeurs du d\u00e9p\u00f4t (`tests/donnees/classeurs/`)", "", table_sains(names(CORPUS)),
    sprintf("Les %d classeurs refus\u00e9s le sont avant comme apr\u00e8s, au m\u00eame motif.", length(CORPUS) - avec_sigma(names(CORPUS))), "",
    "## 6. Texte complet du motif", "", P(nl)$motif, "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("s\u00e9ries : primes, donn\u00e9es brutes, sauf mention de la r\u00e9serve n\u00b0 1 ; triangles : r\u00e9serve n\u00b0 2 ; segment II-1 ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(juger_sain, juger_refuse_apres, juger_refus))
}

# --- Sections ----------------------------------------------------------------------
SECTIONS <- list(
  "717" = list(titre = "lecture d'un CSV, refus d'un fichier dont les lignes ne se lisent pas une \u00e0 une (issue #717)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174", md5_app = "d39c79ca9dec8d34c7c622912589f25c",
               executer = section_717),
  "718" = list(titre = "triangle, refus d'un fichier sans ligne d'en-t\u00eate (issue #718)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174",
               md5_app = "d39c79ca9dec8d34c7c622912589f25c", executer = section_718),
  "718-colonne-en-plus" = list(titre = "triangle, refus d'une colonne en plus : total, primes, charge ultime\u2026 (issue #718)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174",
               md5_app = "d39c79ca9dec8d34c7c622912589f25c", executer = section_718_colonne_en_plus),
  "719" = list(titre = "classeur alt\u00e9r\u00e9, somme de contr\u00f4le et taille des parties lues (issue #719)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174",
               md5_app = "d39c79ca9dec8d34c7c622912589f25c", executer = section_719),
  "720" = list(titre = "classeur dont la feuille \u00e0 lire est masqu\u00e9e (issue #720)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174",
               md5_app = "d39c79ca9dec8d34c7c622912589f25c", executer = section_720),
  "721" = list(titre = "classeur, saut de ligne et tabulation \u00e9crits par r\u00e9f\u00e9rence num\u00e9rique (issue #721)",
               avant = "a3d7f5c2018d88f8b867fe9a156c9213467c9008", md5 = "72cb92b59a10ca68718f6bebde8f2174",
               md5_app = "d39c79ca9dec8d34c7c622912589f25c", executer = section_721),
  "749" = list(titre = "classeur dont des lignes ou des colonnes lues sont masqu\u00e9es (issue #749)",
               avant = "f6c08ce542d21647f52d3ac93bf319ffcbc4baf5", md5 = "628769146d46e15757a2a46365c1a0d4", executer = section_749),
  "764" = list(titre = "classeur \u00e0 formules sans r\u00e9sultat enregistr\u00e9 (issue #764)",
               avant = AVANT_764, md5 = MD5_AVANT_764, executer = section_764))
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
