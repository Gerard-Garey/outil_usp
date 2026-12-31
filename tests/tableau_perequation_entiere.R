###############################################################################
#  tests/tableau_perequation_entiere.R  --  TABLEAU DE VISA DE L'ACTIVITE
#  ENTIEREMENT SOUMISE A PEREQUATION, XIV-1 (declaration activite_perequation ;
#  issue #670, decision CV-10, ADR 0024)
#
#  OUTIL HORS CI : ce script n'est ni une batterie de tests ni un generateur
#  de references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom
#  sans prefixe test_), ni par test_reproductibilite.R. R base + stats ;
#  tools::md5sum() pour les empreintes, parallel (livre avec R). Il ne
#  modifie ni R/, ni app.R, ni tests/reference/. Fichier source ASCII : les
#  libelles non ASCII sont ecrits en echappements \u ; sortie en UTF-8.
#
#  Moteurs :
#    v400  : R/engine.R de e25dc06 (cible de l'etiquette v4.0.0), md5 controle ;
#    avant : R/engine.R de e6381bc, tete d'avant #670 (ADR 0024, "Condition de
#            la version 4.1.0"), md5 controle ;
#    apres : R/engine.R de l'arbre de travail, md5 imprime. Le releve vaut pour
#            ce md5 seul : un moteur modifie depuis demande un nouveau releve.
#  Les deux premiers sont extraits par "git show" vers un repertoire
#  temporaire ; chacun est charge par charger_moteur(fichier, dans) (ADR 0016)
#  dans un environnement propre, avec R/display_helpers.R de l'arbre de travail
#  (rapport_html()). Le calcul passe par run_engine() seul.
#
#  Partie 1, resultats changes (refus -> sigma_USP) : 4 variantes (primes
#    brutes, primes nettes, reserve 1, reserve 2) x 2 dates (une par texte
#    applicable) a T = 8, puis primes brutes et reserve 1 a T = 5, 6 et 7,
#    soit 14 lignes. Controles : les moteurs v400 et avant refusent TRUE et
#    "entierement" ; sigma_USP nouveau = c x terme estime + (1 - c) x ecart
#    type de l'acte, le terme estime etant lu dans le resultat du moteur v400
#    avec FALSE ; ecart au calcul avec l'annexe XIV = (1 - c) x (acte -
#    annexe), a 1e-12.
#  Partie 2, grandeurs liees, a T = 8 : verdicts et p-values identiques entre
#    FALSE et "entierement" ; colonnes de tests qui changent ; intervalles
#    bootstrap translates de l'ecart ; variation affichee par rapport au
#    standard.
#  Partie 3, non-changements et condition de la version 4.1.0 : appels valables
#    sous 4.0.0 (FALSE en XIV-1 ; absente, FALSE et TRUE ailleurs ; sigma saisi
#    ou non ; deux dates) : objet complet identical() au moteur avant, une
#    fois posees les SUBSTITUTIONS de texte, parametre_final identical() a
#    v400 ; objets PRODUITS PAR v400, enregistres
#    et relus, acceptes par engine_parametre_standard(), engine_derogations()
#    et rapport_html(), les deux tables identical() a celles que rend v400 ;
#    refus maintenus ; valeurs rendues par engine_valider_declarations() ; les
#    cas de tests/reference/.
#  Textes changes depuis e6381bc (#702) : liste FERMEE de SUBSTITUTIONS
#    (methodes, champ, lignes, ancien texte, nouveau texte, issue), posees sur
#    le resultat du moteur avant, avant identical(). Chacune doit agir une
#    fois et une seule sur chaque ligne qu'elle vise, dans chaque cas des
#    methodes qu'elle vise. Aucun nombre n'y entre : champs de texte seuls, et
#    memes nombres dans l'ancien et le nouveau texte ; la cellule que nomme
#    #733 y est une marque (<i>, <j>), remplie par un calcul independant sur
#    le triangle. Un nombre, un verdict ou un texte change hors de la liste
#    fait echouer le script : a expliquer, non a contourner. parametre_final
#    est compare a v400 sans substitution.
#  Fraicheur (#702) : tests/unitaires/test_fraicheur_preuves.R echoue tant que
#    le releve le plus recent de docs/tableaux/ ne cite pas les md5 de
#    R/engine.R et de R/display_helpers.R de l'arbre. Tout commit qui change
#    l'un des deux relance donc ce script et verse un nouveau releve date
#    (AAAAMMJJ-issue<N>-perequation-entiere.md) ; les releves anterieurs ne se
#    modifient pas. Duree : une dizaine de minutes.
#  Valeurs visees (#697) : les 14 sigma_USP de la partie 1 du tableau vise le
#    25/12/2026 (commit 2d41b4a, verse tel quel dans PIECE_VISEE) sont ecrits
#    dans VISE avec leur cle (methode, date, T) et compares aux sigma_USP
#    calcules, a la tolerance du comparateur des references (TOLERANCE de
#    tests/outils_tests.R). La phrase du visa n'est ecrite que s'ils
#    concordent ; sinon le controle echoue (code 1).
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou vide ; nombre
#  de cas imprime, compare au nombre attendu. Chaque controle est un motif
#  nomme d'une fonction de jugement (motifs()) ; chaque motif a au moins un cas
#  negatif execute par cette meme fonction, dont l'ensemble des motifs rendus
#  est compare exactement a l'attendu : un controle neutralise fait echouer le
#  script. La couverture (tout motif ecrit dans un jugement figure dans un cas
#  negatif) est verifiee sur le code des jugements.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_perequation_entiere.R [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code
#  de sortie 0 ou 1. L'historique git doit contenir les deux commits (un clone
#  trop superficiel est refuse).
###############################################################################

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Constantes figees ---------------------------------------------------------
SHA_V400  <- "e25dc06e789aee384cdbacf3ee3383aa8bf3d5df"
SHA_AVANT <- "e6381bce0630e6d27ab53ef2e3f83b23f6649b55"
MD5_V400  <- "393cfe9d2ff8b4c1f355baf681a83740"
MD5_AVANT <- "4288b3a7f715fc987db962dce2af1cdb"
B_MESURE <- 99L          # reduit (999 au dossier) ; sigma_USP n'en depend pas
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
DATES <- c("2026-12-31" = "2019/981", "2027-01-30" = "2026/269")
# Ecarts types attendus, ecrits ici et non lus dans le moteur : reglement
# d'execution (UE) 2015/2013, article 1er, a) et b) ; annexe XIV, segment 1.
SIGMA_ACTE   <- c(premium = 0.027, reserve1 = 0.05, reserve2 = 0.05)
SIGMA_ANNEXE <- c(premium = 0.05, reserve1 = 0.057, reserve2 = 0.057)
CREDIBILITE  <- c("5" = 0.34, "6" = 0.51, "7" = 0.67, "8" = 0.81)
TOL <- 1e-12
# Valeurs visees : partie 1 du tableau sur lequel le mainteneur a accorde son
# visa (releve a dix decimales). Ecrites ici, jamais tirees d'un resultat ;
# une valeur ne change qu'avec un nouveau visa.
PIECE_VISEE <- "docs/revues/20261225-b6-perequation/tableau-670-vise-commit-2d41b4a.md"
N_VISE <- 14L
VISE <- data.frame(
  variante = c(rep(c("Primes, brutes", "Primes, nettes", "R\u00e9serve 1", "R\u00e9serve 2"), each = 2L),
               rep(c("Primes, brutes", "R\u00e9serve 1"), each = 3L)),
  date = c(rep(c("2026-12-31", "2027-01-30"), 4L), rep("2026-12-31", 6L)),
  T = c(rep(8L, 8L), rep(5:7, 2L)),
  sigma = c(0.1018528021, 0.1018528021, 0.1018528021, 0.1018528021,
            0.1062228021, 0.1062228021, 0.0271778536, 0.0271778536,
            0.0714720418, 0.0853457669, 0.0949240681,
            0.0866520418, 0.0966157669, 0.1025140681))
# Textes changes depuis e6381bc (#702) ; liste fermee, voir l'en-tete. lignes :
# champ `test` des lignes visees de res[[bloc]].
N_SUBSTITUTIONS <- 4L
LIGNES_H4 <- c("Autocorrelation d'ordre 1 (Durbin-Watson)", "Ljung-Box (retard 2)",
               "Test des suites (aleatoire des signes)", "Test de Bartels (rangs de von Neumann)",
               "Centrage des residus standardises", "Variance unitaire des residus standardises",
               "Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts",
               "Test des suites sur ratios bruts", "p de famille (minP, lecture conjointe)")
SUBSTITUTIONS <- list(
  "famille H4" = list(
    issue = "#694", methodes = c("premium", "reserve1"), bloc = "tests", champ = "famille",
    lignes = LIGNES_H4,
    ancien = "E. H4 - independance et validite du MV (annexe XVII ",
    nouveau = "E. H4 - independance (lecture de l'outil) et validite du MV (annexe XVII "),
  "amplitude du volume" = list(
    issue = "#694", methodes = c("premium", "reserve1"), bloc = "controles", champ = "detail",
    lignes = "Amplitude du volume (stabilite du perimetre)",
    ancien = "une amplitude elevee signale une rupture de perimetre",
    nouveau = "une amplitude elevee peut signaler une rupture de perimetre"),
  "loi sur ratios bruts" = list(
    issue = "#694, #736", methodes = c("premium", "reserve1"), bloc = "tests", champ = "loi",
    lignes = c("Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts",
               "Valeur aberrante isolee (Grubbs) sur ratios bruts"),
    ancien = "loi classique INDICATIVE (ratios heteroscedastiques) -> Monte-Carlo",
    nouveau = paste("loi classique INDICATIVE (pi_t constant : r_t i.i.d., mais lognormaux et",
                    "non normaux) -> Monte-Carlo")),
  "cellule aberrante" = list(
    issue = "#733, #736", methodes = "reserve2", bloc = "tests", champ = "detail",
    lignes = "Cellule aberrante du triangle (residus studentises externes)",
    ancien = paste("aberrante du triangle (plus petit residu studentise externe) parmi les N_t = 22",
                   "cellules des colonnes n_j >= 4, 3 cellule(s) des colonnes n_j = 3 non",
                   "couverte(s). A lire"),
    nouveau = paste("aberrante du triangle parmi les N_t = 22 cellules des colonnes n_j >= 4 (les 3",
                    "cellules de la colonne n_j = 3 ne sont pas couvertes), la plus petite p-value de",
                    "Student des residus studentises externes etant celle de la cellule (i = <i>, j =",
                    "<j>), facteur C(i,j+1)/C(i,j). A lire")))

# --- Options -------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
rx_refuser <- function(...) { message("REFUS : ", ...); quit(status = 1L) }
local({
  i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (identical(a, "--sortie")) {
      if (sum(ARGS == a) > 1L) rx_refuser("option ", a, " donnee plusieurs fois")
      if (i == length(ARGS)) rx_refuser("option ", a, " sans valeur")
      i <- i + 2L
    } else if (a == "--remplacer") i <- i + 1L
    else rx_refuser("option inconnue : ", a)
  }
})
OPT_SORTIE <- if ("--sortie" %in% ARGS) ARGS[match("--sortie", ARGS) + 1L] else NA_character_
OPT_REMPL  <- "--remplacer" %in% ARGS
if (OPT_REMPL && is.na(OPT_SORTIE)) rx_refuser("--remplacer : reserve a --sortie")

# --- Outils communs ------------------------------------------------------------
# outils_tests.R fournit les jeux (.ln, .tri), nettoyer(), les cas des
# references et leur comparateur, garde_ecrasement(), commit_depot() et RACINE.
OT <- new.env(parent = globalenv())
sys.source(if (file.exists("tests/outils_tests.R")) "tests/outils_tests.R" else "outils_tests.R",
           envir = OT)
RACINE <- OT$RACINE
if (!is.na(OPT_SORTIE)) {
  dir_s <- dirname(OPT_SORTIE)
  if (!dir.exists(dir_s)) rx_refuser("dossier de --sortie introuvable : ", dir_s)
  invisible(OT$garde_ecrasement(OPT_SORTIE, OPT_REMPL, RACINE))
}
source(file.path(RACINE, "R", "charger_moteur.R"), local = TRUE)

# --- Moteurs -------------------------------------------------------------------
md5 <- function(f) unname(tools::md5sum(f))
DOSSIER_TMP <- tempfile("moteurs_670_")
dir.create(DOSSIER_TMP)
extraire_moteur <- function(sha, md5_attendu, nom) {
  f <- file.path(DOSSIER_TMP, paste0("engine_", nom, ".R"))
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show",
                                            shQuote(paste0(sha, ":R/engine.R"))),
                                   stdout = f, stderr = FALSE))
  if (!identical(as.integer(code), 0L))
    rx_refuser("git show ", sha, ":R/engine.R a echoue (clone superficiel ?)")
  if (!identical(md5(f), md5_attendu))
    rx_refuser("md5 du moteur ", nom, " : ", md5(f), " au lieu de ", md5_attendu)
  f
}
F_V400  <- extraire_moteur(SHA_V400, MD5_V400, "v400")
F_AVANT <- extraire_moteur(SHA_AVANT, MD5_AVANT, "avant")
F_APRES <- file.path(RACINE, "R", "engine.R")
MD5_APRES <- md5(F_APRES)
if (MD5_APRES %in% c(MD5_V400, MD5_AVANT))
  rx_refuser("le moteur de l'arbre de travail est celui d'avant #670")
charger <- function(f) {
  e <- new.env(parent = globalenv())
  charger_moteur(f, dans = e)
  suppressWarnings(sys.source(file.path(RACINE, "R", "display_helpers.R"), envir = e))
  e
}
V400  <- charger(F_V400)
AVANT <- charger(F_AVANT)
APRES <- charger(F_APRES)

# --- Appels --------------------------------------------------------------------
VARIANTES <- list(
  "Primes, brutes"  = list(methode = "premium", nature = "brutes"),
  "Primes, nettes"  = list(methode = "premium", nature = "nettes"),
  "R\u00e9serve 1"  = list(methode = "reserve1"),
  "R\u00e9serve 2"  = list(methode = "reserve2"))
XIV1 <- list(annexe = "XIV", segment = 1L)
LIEUX_HORS <- list(
  "II-1"  = list(annexe = "II",  segment = 1L),
  "II-4"  = list(annexe = "II",  segment = 4L),
  "XIV-2" = list(annexe = "XIV", segment = 2L),
  "XIV-4" = list(annexe = "XIV", segment = 4L),
  "aucun segment" = list(annexe = "XIV", sigma = 0.07))
# declaration : NULL (argument non transmis), FALSE, TRUE ou une chaine.
appel <- function(moteur, variante, lieu, date, declaration = NULL, sigma = lieu$sigma, T = NULL) {
  v <- VARIANTES[[variante]]
  a <- list(methode = v$methode, annexe = lieu$annexe, B = B_MESURE, seed = GRAINE,
            date_reference = date)
  if (v$methode == "reserve2") a$triangle <- OT$.tri
  else { a$xt <- OT$.ln$xt; a$yt <- OT$.ln$yt }
  a$segment <- lieu$segment
  a$sigma_standard <- sigma
  a$nature_donnees <- v$nature
  a$T <- T
  if (identical(DATES[[date]], "2026/269")) {
    if (identical(v$nature, "nettes")) a$reassurance_np <- TRUE
    if (v$methode != "premium") a$cdd_qualifiante <- FALSE
  }
  a$activite_perequation <- declaration
  do.call(moteur$run_engine, a)
}

# --- Jugements -----------------------------------------------------------------
# motifs("motif" = condition d'echec, ...) : noms des conditions qui ne valent
# pas FALSE (TRUE, NA et resultat de longueur differente de 1 compris).
motifs <- function(...) {
  x <- list(...)
  names(x)[!vapply(x, identical, logical(1), FALSE)]
}
# Echecs releves d'un cas : un nom unique devant chaque motif ; aucun motif,
# aucun element. Un nom vide est une erreur : il ferait taire les motifs.
relever <- function(nom, m) {
  stopifnot(is.character(nom), length(nom) == 1L, nzchar(nom))
  paste(nom, m, sep = " -- ", recycle0 = TRUE)
}
noms_echecs <- function(liste, champ) unlist(lapply(liste, function(r)
  relever(r$cas$nom, r[[champ]])))
n_feuilles <- function(r) length(unlist(r, use.names = FALSE))
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
motif_refus <- function(r)
  if (isFALSE(r$ok) && is.null(r$parametre_final) && length(r$validation$erreurs)) r$validation$erreurs else NULL
sigma_de <- function(r) r$parametre_final$sigma_usp
terme_estime <- function(r) r$parametre_final$sigma_estime
# Partie 1 : resultat nouveau, calcul avec l'annexe XIV (v4.0.0) et resultats
# des quatre appels anterieurs, qui doivent etre des refus.
juger_change <- function(neuf, faux_v400, methode, T, refus) {
  e <- motifs("sigma_USP nouveau absent" = !rendu(neuf),
              "sigma_USP de l'annexe absent" = !rendu(faux_v400))
  if (length(e)) return(e)
  c0 <- CREDIBILITE[[as.character(T)]]
  acte <- SIGMA_ACTE[[methode]]; annexe <- SIGMA_ANNEXE[[methode]]
  p <- neuf$parametre_final
  motifs("quatre refus anterieurs attendus" = length(refus) != 4L,
         "un moteur anterieur ne refuse pas" =
           any(vapply(refus, function(x) is.null(motif_refus(x)), logical(1))),
         "facteur c inattendu" = !identical(p$credibilite, c0),
         "sigma standard inattendu" = !identical(p$sigma_standard, acte),
         "sigma de l'annexe inattendu" = !identical(faux_v400$parametre_final$sigma_standard, annexe),
         "terme estime different" = !identical(terme_estime(neuf), terme_estime(faux_v400)),
         "formule non retrouvee" =
           abs(p$sigma_usp - (c0 * terme_estime(faux_v400) + (1 - c0) * acte)) > TOL,
         "ecart inattendu" =
           abs(p$sigma_usp - sigma_de(faux_v400) - (1 - c0) * (acte - annexe)) > TOL)
}
# Partie 2 : tables de tests (engine_table_tests()) et intervalles bootstrap du
# calcul avec l'annexe XIV et du calcul "entierement", compares ici.
colonnes_changees <- function(ta, tb) {
  n <- union(names(ta), names(tb))
  n[!vapply(n, function(co) identical(ta[[co]], tb[[co]]), logical(1))]
}
juger_liees <- function(ta, tb, ic_a, ic_b, methode, ecart) {
  cp <- grep("^p_", names(ta), value = TRUE)
  e <- motifs("table de tests vide" = !is.data.frame(ta) || !is.data.frame(tb) ||
                nrow(ta) <= 10L || nrow(tb) <= 10L,
              "colonnes de p-values absentes" = length(cp) <= 3L,
              "intervalle absent" = !is.numeric(ic_a) || !is.numeric(ic_b) ||
                length(ic_a) != 5L || length(ic_b) != 5L)
  if (length(e)) return(e)
  motifs("lignes differentes" = !identical(ta$test, tb$test),
         "verdicts differents" = !identical(ta$verdict, tb$verdict),
         "p-values differentes" = !all(cp %in% names(tb)) || !identical(ta[cp], tb[cp]),
         "colonnes changees inattendues" =
           !identical(colonnes_changees(ta, tb), if (methode == "reserve2") character(0) else "estimation"),
         "intervalle non translate" = any(abs(ic_b - ic_a - ecart) > TOL))
}
# Liste des substitutions (#702). Nombres d'un texte : toute suite de chiffres,
# hors la notation du facteur de developpement ; les memes, en meme nombre, des
# deux cotes.
CHAMPS_TEXTE <- c("famille", "loi", "detail")
nombres <- function(x) {
  x <- gsub("C(i,j+1)/C(i,j)", "", x, fixed = TRUE)
  sort(regmatches(x, gregexpr("[0-9]+([.,][0-9]+)?", x))[[1L]], method = "radix")
}
est_texte <- function(x) is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
juger_liste <- function(liste) {
  e <- motifs("liste de substitutions vide" = !is.list(liste) || !length(liste))
  if (length(e)) return(e)
  textes <- all(vapply(liste, function(s) est_texte(s$ancien) && est_texte(s$nouveau), logical(1)))
  c(motifs("substitution d'une valeur qui n'est pas un texte" = !textes,
           "champ non textuel" = !all(vapply(liste, function(s) s$champ %in% CHAMPS_TEXTE, logical(1)))),
    if (textes) motifs("nombre change par une substitution" = !all(vapply(liste, function(s)
      identical(nombres(s$ancien), nombres(s$nouveau)), logical(1)))))
}
# Cellule (i, j), indices de base 0, de plus petite p-value de Student de son
# residu studentise externe, parmi les colonnes d'au moins quatre facteurs :
# refaite ici par lm() et rstudent(), sans le moteur.
cellule_du_minimum <- function(tri) {
  l <- do.call(rbind, lapply(seq_len(ncol(tri) - 1L), function(j) {
    i <- which(!is.na(tri[, j + 1L])); n <- length(i)
    if (n < 4L) return(NULL)
    x <- tri[i, j]; y <- tri[i, j + 1L]
    t <- stats::rstudent(stats::lm(y ~ 0 + x, weights = 1 / x))
    data.frame(i = i - 1L, j = j - 1L, p = 2 * stats::pt(-abs(t), n - 2L))
  }))
  l[which.min(l$p), ]
}
CELLULE <- cellule_du_minimum(OT$.tri)
remplir <- function(x) gsub("<j>", CELLULE$j, gsub("<i>", CELLULE$i, x, fixed = TRUE), fixed = TRUE)
# Pose la liste sur un resultat du moteur avant. n : poses par substitution ;
# manques : substitutions qui n'agissent pas une fois et une seule sur chaque
# ligne visee (plusieurs lignes peuvent porter le meme nom de test : une seule
# doit contenir l'ancien texte).
substituer <- function(r, methode, liste) {
  n <- stats::setNames(integer(length(liste)), names(liste)); manques <- character(0)
  for (k in names(liste)) {
    s <- liste[[k]]
    if (!(methode %in% s$methodes)) next
    noms <- vapply(r[[s$bloc]], function(x) as.character(x$test)[1L], "")
    for (l in s$lignes) {
      i <- Filter(function(i) {
        x <- r[[s$bloc]][[i]][[s$champ]]
        est_texte(x) && est_texte(s$ancien) && grepl(s$ancien, x, fixed = TRUE)
      }, which(noms == l))
      x <- if (length(i) == 1L) r[[s$bloc]][[i]][[s$champ]]
      if (is.null(x) || length(gregexpr(s$ancien, x, fixed = TRUE)[[1L]]) != 1L) {
        manques <- c(manques, k)
        next
      }
      r[[s$bloc]][[i]][[s$champ]] <- sub(s$ancien, remplir(s$nouveau), x, fixed = TRUE)
      n[[k]] <- n[[k]] + 1L
    }
  }
  list(objet = r, n = n, manques = manques)
}
# Usage de la liste sur l'ensemble des cas : poses par substitution.
juger_usage <- function(n)
  motifs("substitution jamais utilisee" = length(n) < 1L || any(n < 1L))
# Partie 3 : objet complet contre la tete d'avant #670, substitutions posees ;
# parametre_final contre v4.0.0, sans substitution. Les attributs du jugement
# portent les poses et, en cas d'ecart, sa description.
juger_inchange <- function(r_v400, r_avant, r_apres, methode, liste = SUBSTITUTIONS) {
  e <- motifs("v4.0.0 sans sigma_USP" = !rendu(r_v400), "avant sans sigma_USP" = !rendu(r_avant),
              "apres sans sigma_USP" = !rendu(r_apres))
  if (length(e)) return(e)
  e <- motifs("resultat presque vide" = n_feuilles(r_avant) < 1000L)
  if (length(e)) return(e)
  s <- substituer(r_avant, methode, liste)
  a <- OT$nettoyer(s$objet); b <- OT$nettoyer(r_apres)
  m <- motifs("substitution sans effet" = length(s$manques) > 0L,
              "objet complet different de la tete" = !identical(a, b),
              "parametre_final different de v4.0.0" =
                !identical(r_v400$parametre_final, r_apres$parametre_final))
  structure(m, n = s$n, ecarts = if (length(m))
    c(if (length(s$manques)) paste("substitution sans effet :", unique(s$manques)),
      OT$resumer_comparaison(OT$comparer_objets(a, b, tol = 0))))
}
# Objet produit par v4.0.0, enregistre et relu, donne aux fonctions de trace
# et au rapport fige du moteur `moteur` ; tables de reference : celles que
# v4.0.0 rend pour l'objet d'origine (distinct de `objet` dans les seuls cas
# negatifs).
juger_relu <- function(objet, moteur, origine = objet) {
  e <- motifs("objet absent ou sans sigma_USP" = !rendu(objet))
  if (length(e)) return(e)
  f <- tempfile(fileext = ".rds"); h <- tempfile(fileext = ".html")
  on.exit(unlink(c(f, h)))
  saveRDS(objet, f)
  o <- readRDS(f)
  lire <- function(expr) tryCatch(expr, error = function(e) conditionMessage(e))
  p <- lire(moteur$engine_parametre_standard(o)); d <- lire(moteur$engine_derogations(o))
  p0 <- V400$engine_parametre_standard(origine); d0 <- V400$engine_derogations(origine)
  x <- lire({ moteur$rapport_html(o, NULL, h, interactif = FALSE); TRUE })
  motifs("trace refusee" = !is.data.frame(p),
         "derogations refusees" = !is.data.frame(d),
         "rapport fige refuse" = !isTRUE(x),
         "table du parametre standard presque vide" = is.data.frame(p) && nrow(p) < 10L,
         "table du parametre standard differente" = is.data.frame(p) && !identical(p, p0),
         "derogations differentes" = is.data.frame(d) && !identical(d, d0),
         "rapport fige vide" = isTRUE(x) && !isTRUE(file.size(h) > 10000))
}
# Refus maintenu : moteur nouveau (un motif, portant la marque) et v4.0.0.
juger_refus <- function(r_apres, r_v400, marque) {
  m <- motif_refus(r_apres)
  c(motifs("pas de refus" = is.null(m), "v4.0.0 ne refuse pas" = is.null(motif_refus(r_v400))),
    if (!is.null(m)) motifs("plusieurs motifs" = length(m) != 1L,
                            "motif inattendu" = !all(grepl(marque, m, fixed = TRUE))))
}
# Valeurs rendues : a et b par engine_valider_declarations(), x et y par
# usp_parametre_standard() (NULL si la declaration est refusee), avant et apres
# #670. Motifs de refus (erreurs) exceptes la ou il y en a.
juger_decl <- function(a, b, x, y) {
  h <- if (isTRUE(a$ok)) names(a) else setdiff(names(a), "erreurs")
  c(motifs("declarations : onze elements attendus" = length(a) != 11L,
           "declarations : noms ou ordre differents" = !identical(names(b)[seq_along(a)], names(a)),
           "declarations : valeurs differentes" = !identical(a[h], b[h]),
           "parametre standard : presence inattendue" = isTRUE(a$ok) != !is.null(x)),
    if (!is.null(x)) motifs(
      "parametre standard : presque vide" = length(x) <= 15L,
      "parametre standard : elements differents" = !identical(x, y[seq_along(x)])))
}
# Reference versionnee contre l'objet recalcule.
juger_reference <- function(ref, obtenu) {
  cmp <- OT$comparer_objets(OT$neutraliser_instables(ref), OT$neutraliser_instables(obtenu),
                            tol = OT$TOLERANCE)
  structure(motifs("reference non conforme" = !isTRUE(cmp$conforme),
                   "reference presque vide" = cmp$n_feuilles < 1000L), ecart_max = cmp$ecart_max)
}
# Valeurs visees contre valeurs calculees, appariees par leur cle (methode,
# date, T), a la tolerance du comparateur des references.
cle_vise <- function(t) paste(t$variante, t$date, t$T)
juger_vise <- function(vise, calcule) {
  e <- motifs("table visee vide ou de longueur inattendue" =
                !is.data.frame(vise) || nrow(vise) < 1L || nrow(vise) != N_VISE)
  if (length(e)) return(e)
  kv <- cle_vise(vise); kc <- cle_vise(calcule)
  e <- motifs("cles calculees differentes des cles visees" =
                anyDuplicated(kv) > 0L || anyDuplicated(kc) > 0L || !setequal(kv, kc))
  if (length(e)) return(e)
  cmp <- OT$comparer_objets(vise$sigma, calcule$sigma[match(kv, kc)], tol = OT$TOLERANCE)
  structure(motifs("valeur visee non retrouvee" = !isTRUE(cmp$conforme)), ecart_max = cmp$ecart_max)
}
# Ensemble : par bloc de controles, cas faits, cas attendus et echecs releves.
juger_ensemble <- function(blocs) unlist(lapply(names(blocs), function(n) {
  b <- blocs[[n]]
  m <- motifs("nombre de cas inattendu" = !identical(as.integer(b$n), as.integer(b$attendu)) || b$n < 1,
              "echec releve" = length(b$echecs) > 0L)
  relever(n, m)
}))

# --- Execution en parallele ----------------------------------------------------
# Chaque appel pose sa graine : le resultat ne depend ni du nombre de processus
# ni de l'ordre des cas.
COEURS <- if (.Platform$OS.type == "windows") 1L else
  max(1L, min(4L, parallel::detectCores(), na.rm = TRUE))
executer <- function(liste, f) {
  r <- parallel::mclapply(liste, f, mc.cores = COEURS, mc.preschedule = FALSE)
  rates <- !vapply(r, function(x) is.list(x) && !is.null(x$echecs), logical(1))
  if (length(r) != length(liste) || any(rates)) {
    for (i in which(rates)) message(liste[[i]]$nom, " : ", paste(as.character(r[[i]]), collapse = " "))
    rx_refuser("execution de ", sum(rates), " cas en echec")
  }
  r
}
signe <- function(t) sub("^-", "\u2212", trimws(t))
fmt <- function(x, n = 10) signe(formatC(x, digits = n, format = "f", decimal.mark = ","))
court <- function(x) signe(formatC(x, digits = 6, format = "g", decimal.mark = ","))
pct <- function(x) paste0(signe(formatC(100 * x, digits = 1, format = "f", flag = "+", decimal.mark = ",")), " %")

# --- Partie 1 ------------------------------------------------------------------
CAS_1 <- list()
ajouter <- function(l, ...) { x <- list(...); x$nom <- paste(x$variante, x$date, x$T, x$lieu); c(l, list(x)) }
for (v in names(VARIANTES)) for (d in names(DATES)) CAS_1 <- ajouter(CAS_1, variante = v, date = d, T = 8L)
for (v in names(VARIANTES)[c(1L, 3L)]) for (t in 5:7)
  CAS_1 <- ajouter(CAS_1, variante = v, date = names(DATES)[1L], T = t)
stopifnot(length(CAS_1) == 14L)
R1 <- executer(CAS_1, function(k) {
  T <- if (k$T < 8L) k$T
  u <- function(m, p) appel(m, k$variante, XIV1, k$date, p, T = T)
  refus <- list(u(V400, TRUE), u(AVANT, TRUE), u(V400, "entierement"), u(AVANT, "entierement"))
  neuf <- u(APRES, "entierement"); faux <- u(V400, FALSE); faux_apres <- u(APRES, FALSE)
  methode <- VARIANTES[[k$variante]]$methode
  # Tables et intervalles bruts : compares par juger_liees() seule.
  ic <- function(r) unname(unlist(r$ic_bootstrap))
  liees <- if (k$T == 8L) list(
    ta = APRES$engine_table_tests(faux_apres), tb = APRES$engine_table_tests(neuf),
    ic_a = ic(faux_apres), ic_b = ic(neuf),
    variation = c(faux_apres$parametre_final$variation_relative, neuf$parametre_final$variation_relative))
  list(cas = k, methode = methode, sigma = sigma_de(neuf), annexe = sigma_de(faux),
       est = terme_estime(neuf), c = neuf$parametre_final$credibilite,
       liees = liees, echecs = juger_change(neuf, faux, methode, k$T, refus))
})
motifs_liees <- function(r) with(r$liees, juger_liees(ta, tb, ic_a, ic_b, r$methode, r$sigma - r$annexe))
E2 <- unlist(lapply(Filter(function(r) r$cas$T == 8L, R1), function(r)
  relever(r$cas$nom, motifs_liees(r))))
CALCULE <- do.call(rbind, lapply(R1, function(r)
  data.frame(variante = r$cas$variante, date = r$cas$date, T = r$cas$T,
             sigma = if (is.null(r$sigma)) NA_real_ else r$sigma)))
E_VISE <- juger_vise(VISE, CALCULE)
CONCORDE <- !length(E_VISE)
ECART_VISE <- attr(E_VISE, "ecart_max")

# --- Partie 3 : appels valables sous 4.0.0 -------------------------------------
CAS_3 <- list()
for (v in names(VARIANTES)) for (d in names(DATES)) {
  m <- VARIANTES[[v]]$methode
  for (s in list(NULL, SIGMA_ACTE[[m]]))
    CAS_3 <- c(CAS_3, list(list(variante = v, date = d, lieu = "XIV-1", l = XIV1, sigma = s,
                                declaration = FALSE, decl = "FALSE", nom = paste(v, d, "XIV-1 FALSE"))))
  for (n in names(LIEUX_HORS)) for (p in list(NULL, FALSE, TRUE))
    CAS_3 <- c(CAS_3, list(list(variante = v, date = d, lieu = n, l = LIEUX_HORS[[n]],
                                sigma = LIEUX_HORS[[n]]$sigma, declaration = p,
                                decl = if (is.null(p)) "absente" else as.character(p),
                                nom = paste(v, d, n, format(p)))))
}
stopifnot(length(CAS_3) == 16L + 120L)
R3 <- executer(CAS_3, function(k) {
  u <- function(m) appel(m, k$variante, k$l, k$date, k$declaration, sigma = k$sigma)
  o <- u(V400); a <- u(AVANT); b <- u(APRES)
  list(cas = k, n = n_feuilles(OT$nettoyer(a)),
       inchange = juger_inchange(o, a, b, VARIANTES[[k$variante]]$methode), relu = juger_relu(o, APRES), echecs = character(0))
})
POSES <- colSums(do.call(rbind, lapply(R3, function(r) attr(r$inchange, "n"))))
E_SUBST <- c(juger_liste(SUBSTITUTIONS), juger_usage(POSES))
ECARTS_3 <- unlist(lapply(R3, function(r) relever(r$cas$nom, attr(r$inchange, "ecarts"))))
CAS_R <- list()
for (v in names(VARIANTES)) for (d in names(DATES)) for (saisi in c(FALSE, TRUE))
  for (p in list(list(NULL, "(activite_perequation absente)"),
                 list(TRUE, "(activite_perequation = TRUE)"),
                 list("en_partie", "(activite_perequation = \"en_partie\")")))
    CAS_R <- c(CAS_R, list(list(variante = v, date = d, declaration = p[[1L]], marque = p[[2L]],
                                sigma = if (saisi) SIGMA_ACTE[[VARIANTES[[v]]$methode]],
                                nom = paste(v, d, p[[2L]], if (saisi) "sigma saisi"))))
stopifnot(length(CAS_R) == 48L)
RR <- executer(CAS_R, function(k) {
  u <- function(m) appel(m, k$variante, XIV1, k$date, k$declaration, sigma = k$sigma)
  list(cas = k, echecs = juger_refus(u(APRES), u(V400), k$marque))
})

# Valeurs rendues par engine_valider_declarations() et usp_parametre_standard() :
# elements d'avant #670 identical(), en tete et dans le meme ordre, pour les
# trois declarations deja admises (motifs de refus exceptes en XIV-1).
n_decl <- 0L; e_decl <- character(0)
for (v in VARIANTES) for (i in seq_len(nrow(APRES$SEGMENTS))) for (d in names(DATES))
  for (p in list(NULL, FALSE, TRUE)) {
    g <- function(m, f) m[[f]](v$methode, APRES$SEGMENTS$segment[i], APRES$SEGMENTS$annexe[i],
                               nature_donnees = v$nature, date_reference = d, reassurance_np = FALSE,
                               cdd_qualifiante = FALSE, activite_perequation = p)
    a <- g(AVANT, "engine_valider_declarations"); b <- g(APRES, "engine_valider_declarations")
    x <- y <- NULL
    if (isTRUE(a$ok)) { x <- g(AVANT, "usp_parametre_standard"); y <- g(APRES, "usp_parametre_standard") }
    n_decl <- n_decl + 1L
    e_decl <- c(e_decl, relever(paste(v$methode, APRES$SEGMENTS$cle[i], d,
                                      if (is.null(p)) "absente" else p), juger_decl(a, b, x, y)))
  }

# References versionnees, moteur de l'arbre de travail (celui que charge
# outils_tests.R).
if (!identical(md5(file.path(OT$RACINE, "R", "engine.R")), MD5_APRES)) rx_refuser("moteur modifie en cours de route")
RF <- executer(lapply(names(OT$CAS), function(n) list(nom = n)), function(k) {
  e <- juger_reference(readRDS(OT$chemin_reference(k$nom)), OT$executer_cas(k$nom))
  list(nom = k$nom, max = attr(e, "ecart_max"), echecs = as.vector(e))
})

# --- Cas negatifs executes (Q-79-5) --------------------------------------------
# Objets de depart : resultats reels, jugement vide (temoin). neg(attendu,
# obtenu) : le cas est detecte si les motifs rendus sont exactement ceux
# attendus.
d1 <- names(DATES)[1L]; pb <- "Primes, brutes"
n_v400 <- appel(V400, pb, XIV1, d1, FALSE); n_avant <- appel(AVANT, pb, XIV1, d1, FALSE)
n_faux <- appel(APRES, pb, XIV1, d1, FALSE); n_neuf <- appel(APRES, pb, XIV1, d1, "entierement")
n_refuse <- appel(APRES, pb, XIV1, d1, TRUE); n_refuse_v400 <- appel(V400, pb, XIV1, d1, TRUE)
QUATRE <- list(n_refuse_v400, appel(AVANT, pb, XIV1, d1, TRUE),
               appel(V400, pb, XIV1, d1, "entierement"), appel(AVANT, pb, XIV1, d1, "entierement"))
l8 <- R1[[1L]]$liees
decl_n <- function(m, f, segment = 1L) m[[f]]("premium", segment, "II", nature_donnees = "brutes",
                                              date_reference = d1)
da <- decl_n(AVANT, "engine_valider_declarations"); db <- decl_n(APRES, "engine_valider_declarations")
dx <- decl_n(AVANT, "usp_parametre_standard"); dy <- decl_n(APRES, "usp_parametre_standard")
ref_n <- readRDS(OT$chemin_reference("reserve2"))
modifier <- function(o, chemin, valeur) {
  if (length(chemin) == 1L) o[chemin] <- list(valeur) else
    o[[chemin[1L]]] <- modifier(o[[chemin[1L]]], chemin[-1L], valeur)
  o
}
pf <- function(o, champ, valeur) modifier(o, c("parametre_final", champ), valeur)
EPS2 <- 1 + 2 * .Machine$double.eps
mutant <- function(..., copie = list()) {
  e <- charger(F_APRES); m <- list(...)
  for (n in names(m)) assign(n, m[[n]], envir = environment(e$run_engine))
  for (n in names(copie)) assign(n, copie[[n]], envir = e)
  e
}
table_mutee <- function(primes, reserve) {
  t <- APRES$SYSTEMES_PEREQUATION; t$sigma_primes <- primes; t$sigma_reserve <- reserve; t
}
PERMUTE <- mutant(SYSTEMES_PEREQUATION = table_mutee(0.05, 0.027))
NAIF <- mutant(.engine_etat_perequation = function(v, relu = FALSE)
  if (is.character(v)) "entierement" else NA_character_)
EPS_T <- APRES$engine_parametre_standard; EPS_D <- APRES$engine_derogations
TRACE_AUTRE <- mutant(copie = list(engine_parametre_standard = function(res) {
  t <- EPS_T(res); t$texte[2L] <- "altere"; t }))
TRACE_COURTE <- mutant(copie = list(engine_parametre_standard = function(res) EPS_T(res)[1:5, ]))
DEROG_AUTRE <- mutant(copie = list(engine_derogations = function(res) {
  t <- EPS_D(res); t$altere <- rep(1, nrow(t)); t }))
RAPPORT_VIDE <- mutant(copie = list(rapport_html = function(o, x, h, ...) cat("", file = h)))
sans_champ <- n_v400; sans_champ$metadata$activite_perequation <- NULL
TROIS_REFUS <- c("trace refusee", "derogations refusees", "rapport fige refuse")
FE <- c("formule non retrouvee", "ecart inattendu")
change <- function(neuf = n_neuf, faux = n_v400, refus = QUATRE) juger_change(neuf, faux, "premium", 8L, refus)
# Vraies tables du premier cas ; tb ou ta altere, une valeur a la fois.
liees <- function(ta = l8$ta, tb = l8$tb, ic_a = l8$ic_a, ic_b = l8$ic_b)
  juger_liees(ta, tb, ic_a, ic_b, "premium", l8_ecart)
cellule <- function(colonne, f) {
  t <- l8$tb; i <- which(!is.na(t[[colonne]]))[1L]
  t[[colonne]][i] <- f(t[[colonne]][i])
  t
}
COL <- "colonnes changees inattendues"
l8_ecart <- R1[[1L]]$sigma - R1[[1L]]$annexe
inchange <- function(o = n_v400, a = n_avant, b = n_faux, liste = SUBSTITUTIONS)
  as.vector(juger_inchange(o, a, b, "premium", liste))
# Resultat nouveau dont un champ d'une ligne de test est altere.
ligne_alteree <- function(test, champ, f) {
  b <- n_faux; i <- which(vapply(b$tests, `[[`, "", "test") == test)[1L]
  b$tests[[i]][[champ]] <- f(b$tests[[i]][[champ]])
  b
}
# Liste dont la substitution k est alteree.
liste_alteree <- function(k, champ, valeur) modifier(SUBSTITUTIONS, c(k, champ), valeur)
AMPLITUDE <- "amplitude du volume"
ensemble_ok <- list(temoin = list(n = 2L, attendu = 2L, echecs = character(0)))
MARQUE_VRAI <- "(activite_perequation = TRUE)"
TEMOINS <- list(change(), liees(), inchange(), juger_relu(n_v400, APRES),
                juger_refus(n_refuse, n_refuse_v400, MARQUE_VRAI), juger_decl(da, db, dx, dy),
                as.vector(juger_reference(ref_n, ref_n)), juger_ensemble(ensemble_ok),
                as.vector(juger_vise(VISE, CALCULE)), juger_liste(SUBSTITUTIONS),
                juger_usage(c(a = 1L, b = 2L)))
neg <- function(attendu, obtenu) list(attendu = attendu, obtenu = as.vector(obtenu))
NEGATIFS <- c(
  # sigma_USP absent : une forme par condition de rendu().
  lapply(list("ok = FALSE" = modifier(n_neuf, "ok", FALSE),
              "\u03c3_USP non num\u00e9rique" = pf(n_neuf, "sigma_usp", "0,1"),
              "deux \u03c3_USP" = pf(n_neuf, "sigma_usp", c(0.1, 0.1)),
              "\u03c3_USP infini" = pf(n_neuf, "sigma_usp", Inf)),
         function(o) neg("sigma_USP nouveau absent", change(neuf = o))),
  list(
  "calcul avec l'annexe refus\u00e9" = neg("sigma_USP de l'annexe absent", change(faux = n_refuse_v400)),
  "trois refus ant\u00e9rieurs au lieu de quatre" =
    neg("quatre refus anterieurs attendus", change(refus = QUATRE[1:3])),
  "un moteur ant\u00e9rieur qui ne refuse pas" =
    neg("un moteur anterieur ne refuse pas", change(refus = c(QUATRE[1:3], list(n_v400)))),
  "facteur c \u00e0 0,80" = neg("facteur c inattendu", change(neuf = pf(n_neuf, "credibilite", 0.80))),
  "\u03c3 standard du r\u00e9sultat \u00e0 0,05" =
    neg("sigma standard inattendu", change(neuf = pf(n_neuf, "sigma_standard", 0.05))),
  "\u03c3 de l'annexe \u00e0 0,06" =
    neg("sigma de l'annexe inattendu", change(faux = pf(n_v400, "sigma_standard", 0.06))),
  "terme estim\u00e9 d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    neg("terme estime different", change(neuf = pf(n_neuf, "sigma_estime", terme_estime(n_neuf) * EPS2))),
  "\u03c3_USP nouveau d\u00e9cal\u00e9 de 1e-9" =
    neg(FE, change(neuf = pf(n_neuf, "sigma_usp", sigma_de(n_neuf) + 1e-9))),
  "\u03c3_USP de l'annexe d\u00e9cal\u00e9 de 1e-9" =
    neg("ecart inattendu", change(faux = pf(n_v400, "sigma_usp", sigma_de(n_v400) + 1e-9))),
  "r\u00e9sultat FALSE pris pour \u00ab enti\u00e8rement \u00bb" =
    neg(c("sigma standard inattendu", FE), change(neuf = n_faux))),
  stats::setNames(lapply(names(VARIANTES), function(v)
    neg(c("sigma standard inattendu", FE),
        juger_change(appel(PERMUTE, v, XIV1, d1, "entierement"), appel(V400, v, XIV1, d1, FALSE),
                     VARIANTES[[v]]$methode, 8L, QUATRE))),
    paste("table de l'acte aux valeurs permut\u00e9es,", names(VARIANTES))),
  list(
  "tables de tests et intervalles absents" =
    neg(c("table de tests vide", "colonnes de p-values absentes", "intervalle absent"),
        juger_liees(NULL, NULL, NULL, NULL, "premium", l8_ecart)),
  "table de tests de l'annexe sans ligne" = neg("table de tests vide", liees(ta = l8$ta[0L, ])),
  "table de tests nouvelle sans ligne" = neg("table de tests vide", liees(tb = l8$tb[0L, ])),
  "tables sans colonne de p-value" = neg("colonnes de p-values absentes", local({
    sans <- function(t) t[!grepl("^p_", names(t))]; liees(ta = sans(l8$ta), tb = sans(l8$tb)) })),
  "quatre bornes d'intervalle" = neg("intervalle absent", liees(ic_b = l8$ic_b[1:4])),
  "nom d'une ligne de test chang\u00e9" =
    neg(c("lignes differentes", COL), liees(tb = cellule("test", function(x) paste0(x, " ")))),
  "verdict d'une ligne chang\u00e9" =
    neg(c("verdicts differents", COL),
        liees(tb = cellule("verdict", function(x) if (x == "OK") "ALERTE" else "OK"))),
  "p-value retenue d'une ligne d\u00e9cal\u00e9e de 1e-9" =
    neg(c("p-values differentes", COL), liees(tb = cellule("p_retenue", function(x) x + 1e-9))),
  "p-value Monte-Carlo d'une ligne d\u00e9cal\u00e9e de 1e-9" =
    neg(c("p-values differentes", COL), liees(tb = cellule("p_monte_carlo", function(x) x + 1e-9))),
  "statistique d'une ligne d\u00e9cal\u00e9e de 1e-9" =
    neg(COL, liees(tb = cellule("statistique", function(x) x + 1e-9))),
  "colonne ajout\u00e9e \u00e0 la table nouvelle" = neg(COL, liees(tb = cbind(l8$tb, ajout = 1))),
  "borne d'intervalle d\u00e9cal\u00e9e de 1e-9" =
    neg("intervalle non translate", liees(ic_b = l8$ic_b + c(1e-9, 0, 0, 0, 0))),
  "r\u00e9sultat de la 4.0.0 absent" = neg("v4.0.0 sans sigma_USP", inchange(o = NULL)),
  "r\u00e9sultat d'avant #670 refus\u00e9" = neg("avant sans sigma_USP", inchange(a = n_refuse)),
  "r\u00e9sultat nouveau refus\u00e9" = neg("apres sans sigma_USP", inchange(b = n_refuse)),
  "trois r\u00e9sultats NULL" =
    neg(c("v4.0.0 sans sigma_USP", "avant sans sigma_USP", "apres sans sigma_USP"), inchange(NULL, NULL, NULL)),
  "objets r\u00e9duits \u00e0 leur param\u00e8tre final" =
    neg("resultat presque vide", local({ r <- n_v400[c("ok", "parametre_final")]; inchange(r, r, r) })),
  "une r\u00e9plication bootstrap d\u00e9cal\u00e9e de deux \u00e9carts machine" =
    neg("objet complet different de la tete", local({
      b <- n_faux; b$bootstrap$sigma_boot[1L] <- b$bootstrap$sigma_boot[1L] * EPS2; inchange(b = b) })),
  "param\u00e8tre final de la 4.0.0 d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    neg("parametre_final different de v4.0.0", inchange(o = pf(n_v400, "sigma_usp", sigma_de(n_v400) * EPS2))),
  "texte chang\u00e9 hors de la liste (`detail` de Shapiro-Francia)" =
    neg("objet complet different de la tete",
        inchange(b = ligne_alteree("Shapiro-Francia", "detail", function(x) paste0(x, " ")))),
  "texte chang\u00e9 dans un champ vis\u00e9 par la liste (`famille`)" =
    neg("objet complet different de la tete",
        inchange(b = ligne_alteree(LIGNES_H4[1L], "famille", function(x) sub("validite", "valeur", x)))),
  "nombre chang\u00e9 dans un texte vis\u00e9 par la liste (amplitude 1,29 \u2192 1,30)" =
    neg("objet complet different de la tete", local({
      b <- n_faux
      i <- which(vapply(b$controles, `[[`, "", "test") == SUBSTITUTIONS[[AMPLITUDE]]$lignes)
      b$controles[[i]]$detail <- sub("1.29", "1.30", b$controles[[i]]$detail, fixed = TRUE)
      inchange(b = b) })),
  "verdict d'une ligne chang\u00e9 dans le r\u00e9sultat nouveau" =
    neg("objet complet different de la tete",
        inchange(b = ligne_alteree("Shapiro-Francia", "verdict", function(x) if (x == "OK") "ALERTE" else "OK"))),
  "substitution retir\u00e9e de la liste" =
    neg("objet complet different de la tete",
        inchange(liste = SUBSTITUTIONS[names(SUBSTITUTIONS) != AMPLITUDE])),
  "substitution inutile (ancien texte absent des r\u00e9sultats)" =
    neg("substitution sans effet",
        inchange(liste = c(SUBSTITUTIONS, list(inutile = modifier(SUBSTITUTIONS[[AMPLITUDE]], "ancien", "absent"))))),
  "substitution visant une ligne de plus" =
    neg("substitution sans effet",
        inchange(liste = liste_alteree("famille H4", "lignes", c(LIGNES_H4, "Shapiro-Francia")))),
  "liste de substitutions vide" = neg("liste de substitutions vide", juger_liste(list())),
  "nombre donn\u00e9 comme ancienne valeur" =
    neg("substitution d'une valeur qui n'est pas un texte",
        juger_liste(liste_alteree(AMPLITUDE, "ancien", 0.1))),
  "substitution d'un champ num\u00e9rique (`p_mc`)" =
    neg("champ non textuel", juger_liste(liste_alteree(AMPLITUDE, "champ", "p_mc"))),
  "nombre ajout\u00e9 au nouveau texte" =
    neg("nombre change par une substitution",
        juger_liste(liste_alteree(AMPLITUDE, "nouveau", "une amplitude de 10 signale une rupture"))),
  "nombre du texte remplac\u00e9 par un autre (N_t = 22 \u2192 21)" =
    neg("nombre change par une substitution",
        juger_liste(liste_alteree("cellule aberrante", "nouveau",
                                  sub("22", "21", SUBSTITUTIONS[["cellule aberrante"]]$nouveau)))),
  "substitution jamais pos\u00e9e sur l'ensemble des cas" =
    neg("substitution jamais utilisee", juger_usage(c(a = 0L, b = 2L))),
  "objet 4.0.0 absent" = neg("objet absent ou sans sigma_USP", juger_relu(NULL, APRES)),
  "objet 4.0.0 priv\u00e9 de son champ `activite_perequation`" =
    neg(TROIS_REFUS, juger_relu(sans_champ, APRES, n_v400)),
  "moteur nouveau qui ne reconna\u00eetrait plus un champ logique" = neg(TROIS_REFUS, juger_relu(n_v400, NAIF)),
  "une cellule de la table du param\u00e8tre standard chang\u00e9e" =
    neg("table du parametre standard differente", juger_relu(n_v400, TRACE_AUTRE)),
  "table du param\u00e8tre standard r\u00e9duite \u00e0 cinq lignes" =
    neg(c("table du parametre standard presque vide", "table du parametre standard differente"),
        juger_relu(n_v400, TRACE_COURTE)),
  "colonne ajout\u00e9e aux d\u00e9rogations" = neg("derogations differentes", juger_relu(n_v400, DEROG_AUTRE)),
  "rapport fig\u00e9 vide" = neg("rapport fige vide", juger_relu(n_v400, RAPPORT_VIDE)),
  "calcul abouti pris pour un refus" = neg("pas de refus", juger_refus(n_faux, n_refuse_v400, MARQUE_VRAI)),
  "refus portant un param\u00e8tre final" =
    neg("pas de refus", juger_refus(modifier(n_refuse, "parametre_final", list(sigma_usp = 0.1)),
                                    n_refuse_v400, MARQUE_VRAI)),
  "refus dont `ok` vaut TRUE" =
    neg("pas de refus", juger_refus(modifier(n_refuse, "ok", TRUE), n_refuse_v400, MARQUE_VRAI)),
  "refus sans motif" =
    neg("pas de refus", juger_refus(modifier(n_refuse, c("validation", "erreurs"), character(0)),
                                    n_refuse_v400, MARQUE_VRAI)),
  "4.0.0 qui calculerait" = neg("v4.0.0 ne refuse pas", juger_refus(n_refuse, n_v400, MARQUE_VRAI)),
  "deux motifs de refus" =
    neg("plusieurs motifs", juger_refus(modifier(n_refuse, c("validation", "erreurs"),
                                                 rep(n_refuse$validation$erreurs, 2L)),
                                        n_refuse_v400, MARQUE_VRAI)),
  "refus pour un autre motif" = neg("motif inattendu", juger_refus(n_refuse, n_refuse_v400, "\"en_partie\")")),
  "d\u00e9claration rendue avec dix \u00e9l\u00e9ments" =
    neg("declarations : onze elements attendus", juger_decl(da[1:10], db, dx, dy)),
  "\u00e9l\u00e9ments rendus dans un autre ordre" =
    neg("declarations : noms ou ordre differents", juger_decl(da, db[c(2:1, 3:13)], dx, dy)),
  "facteur NP rendu chang\u00e9" =
    neg("declarations : valeurs differentes", juger_decl(da, modifier(db, "facteur_np", 0.8), dx, dy)),
  "param\u00e8tre standard absent" =
    neg("parametre standard : presence inattendue", juger_decl(da, db, NULL, NULL)),
  "param\u00e8tre standard r\u00e9duit \u00e0 cinq \u00e9l\u00e9ments" =
    neg("parametre standard : presque vide", juger_decl(da, db, dx[1:5], dy)),
  "\u03c3 standard d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    neg("parametre standard : elements differents",
        juger_decl(da, db, dx, modifier(dy, "sigma_standard", dy$sigma_standard * EPS2))),
  "r\u00e9f\u00e9rence dont \u03c3_USP est d\u00e9cal\u00e9 de 2e-6 en relatif" =
    neg("reference non conforme", juger_reference(ref_n, pf(ref_n, "sigma_usp", sigma_de(ref_n) * (1 + 2e-6)))),
  "r\u00e9f\u00e9rence r\u00e9duite \u00e0 son param\u00e8tre final" =
    neg("reference presque vide", juger_reference(ref_n["parametre_final"], ref_n["parametre_final"])),
  "\u00e9chec d'un cas, relev\u00e9 sous le nom du cas" =
    neg("cas -- motif", noms_echecs(list(list(cas = list(nom = "autre"), echecs = character(0)),
                                         list(cas = list(nom = "cas"), echecs = "motif")), "echecs")),
  "bloc de contr\u00f4les auquel manque un cas" =
    neg("temoin -- nombre de cas inattendu",
        juger_ensemble(list(temoin = list(n = 1L, attendu = 2L, echecs = character(0))))),
  "bloc de contr\u00f4les vide" =
    neg("temoin -- nombre de cas inattendu",
        juger_ensemble(list(temoin = list(n = 0L, attendu = 0L, echecs = character(0))))),
  "bloc de contr\u00f4les portant un \u00e9chec" =
    neg("temoin -- echec releve", juger_ensemble(list(temoin = list(n = 2L, attendu = 2L, echecs = "x")))),
  "table des valeurs vis\u00e9es vide" =
    neg("table visee vide ou de longueur inattendue", juger_vise(VISE[0L, ], CALCULE)),
  "table des valeurs vis\u00e9es amput\u00e9e d'une ligne" =
    neg("table visee vide ou de longueur inattendue", juger_vise(VISE[-1L, ], CALCULE)),
  "cl\u00e9 d'une valeur calcul\u00e9e chang\u00e9e (T)" =
    neg("cles calculees differentes des cles visees",
        juger_vise(VISE, local({ t <- CALCULE; t$T[1L] <- 4L; t }))),
  "cl\u00e9 r\u00e9p\u00e9t\u00e9e dans les valeurs calcul\u00e9es" =
    neg("cles calculees differentes des cles visees", juger_vise(VISE, rbind(CALCULE, CALCULE[1L, ]))),
  "valeur vis\u00e9e d\u00e9cal\u00e9e de 2e-6 en relatif" =
    neg("valeur visee non retrouvee",
        juger_vise(local({ t <- VISE; t$sigma[1L] <- t$sigma[1L] * (1 + 2e-6); t }), CALCULE)),
  "\u03c3_USP calcul\u00e9 d\u00e9cal\u00e9 de 2e-6 en relatif" =
    neg("valeur visee non retrouvee",
        juger_vise(VISE, local({ t <- CALCULE; t$sigma[1L] <- t$sigma[1L] * (1 + 2e-6); t })))))
negatifs_ok <- vapply(NEGATIFS, function(x) length(x$attendu) > 0L && setequal(x$attendu, x$obtenu) &&
                        length(x$attendu) == length(x$obtenu), logical(1))
# Couverture : noms des arguments de motifs() dans chaque jugement.
motifs_ecrits <- function(e) if (is.call(e)) c(if (identical(e[[1L]], quote(motifs))) names(e)[-1L],
                                               unlist(lapply(as.list(e), motifs_ecrits)))
JUGEMENTS <- list(juger_change, juger_liees, juger_inchange, juger_relu, juger_refus, juger_decl,
                  juger_reference, juger_ensemble, juger_vise, juger_liste, juger_usage)
MOTIFS <- unlist(lapply(JUGEMENTS, function(f) motifs_ecrits(body(f))))
attendus <- sub("^temoin -- ", "", unlist(lapply(NEGATIFS, `[[`, "attendu")))
sans_negatif <- setdiff(MOTIFS, attendus)

# --- Controles d'ensemble ------------------------------------------------------
tenus <- function(liste, champ = "echecs") sum(vapply(liste, function(r) !length(r[[champ]]), logical(1)))
feuilles <- vapply(R3, `[[`, numeric(1), "n")
N_NEGATIFS <- 82L; N_MOTIFS <- 55L
BLOCS <- list(
  "partie 1" = list(n = length(R1), attendu = 14L, echecs = noms_echecs(R1, "echecs")),
  "partie 2" = list(n = sum(vapply(R1, function(r) r$cas$T == 8L, logical(1))), attendu = 8L, echecs = E2),
  "objets inchanges" = list(n = length(R3), attendu = 136L, echecs = noms_echecs(R3, "inchange")),
  "substitutions" = list(n = length(SUBSTITUTIONS), attendu = N_SUBSTITUTIONS, echecs = E_SUBST),
  "objets relus" = list(n = length(R3), attendu = 136L, echecs = noms_echecs(R3, "relu")),
  "refus maintenus" = list(n = length(RR), attendu = 48L, echecs = noms_echecs(RR, "echecs")),
  "declarations" = list(n = n_decl, attendu = 384L, echecs = e_decl),
  "references" = list(n = length(RF), attendu = 7L, echecs = unlist(lapply(RF, function(r)
    relever(r$nom, r$echecs)))),
  "temoins" = list(n = length(TEMOINS), attendu = length(JUGEMENTS), echecs = unlist(TEMOINS)),
  "valeurs visees" = list(n = nrow(CALCULE), attendu = N_VISE, echecs = as.vector(E_VISE)),
  "cas negatifs" = list(n = length(NEGATIFS), attendu = N_NEGATIFS, echecs = names(NEGATIFS)[!negatifs_ok]),
  "motifs sans cas negatif" = list(n = length(unique(MOTIFS)), attendu = N_MOTIFS, echecs = sans_negatif))
echecs <- juger_ensemble(BLOCS)
# Temoins, cas negatifs et couverture sont relus ici sans passer par
# juger_ensemble() : ils jugent aussi cette fonction.
OK <- !length(echecs) && CONCORDE && length(negatifs_ok) == N_NEGATIFS && all(negatifs_ok) &&
  length(TEMOINS) == 11L && all(lengths(TEMOINS) == 0L) && !length(sans_negatif)
condition <- !length(juger_ensemble(BLOCS[c("objets inchanges", "substitutions", "objets relus", "refus maintenus",
                                            "declarations")]))

# --- Mise en forme -------------------------------------------------------------
ligne_md <- function(..., par_ligne = FALSE)
  paste0("| ", if (par_ligne) paste(..., sep = " | ") else paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
duree <- as.numeric(difftime(Sys.time(), t_debut, units = "secs"))
R8 <- Filter(function(r) r$cas$T == 8L && r$cas$date == d1, R1)
# Lu sur le jugement : ni "table vide" (aucune comparaison faite), ni le motif.
sans_motif <- function(r, m) oui(!any(c("table de tests vide", "colonnes de p-values absentes",
                                        "intervalle absent", m) %in% motifs_liees(r)))
cas_1 <- function(variante, t) Filter(function(r) r$cas$variante == variante && r$cas$T == t &&
                                        r$cas$date == d1, R1)[[1L]]
relatif <- function(variante, t) { r <- cas_1(variante, t); pct(r$sigma / r$annexe - 1) }
ecart_t5 <- local({ r <- cas_1(pb, 5L); fmt(r$sigma - r$annexe, 5) })
diagnostics <- unlist(lapply(R8, function(r) with(r$liees, unlist(lapply(colonnes_changees(ta, tb), function(co) {
  i <- which(!mapply(identical, ta[[co]], tb[[co]]))
  ligne_md(r$cas$variante, ta$test[i], court(ta[[co]][i]), court(tb[[co]][i]), par_ligne = TRUE)
})))))
par_lieu <- function(sel) c(length(sel), tenus(sel, "inchange"), tenus(sel, "relu"))
lignes_3 <- unlist(lapply(c("XIV-1", names(LIEUX_HORS)), function(l) vapply(names(DATES), function(d) {
  s <- Filter(function(r) r$cas$lieu == l && r$cas$date == d, R3); n <- par_lieu(s)
  ligne_md(l, sprintf("%s (%s)", d, DATES[[d]]),
           if (l == "XIV-1") "FALSE, \u03c3 standard saisi ou non" else "absente, FALSE, TRUE",
           n[1L], n[2L], n[3L])
}, "")))
out <- c(
  "# Tableau avant / apr\u00e8s \u2014 \u03c3_USP d'une activit\u00e9 enti\u00e8rement soumise \u00e0 un syst\u00e8me de p\u00e9r\u00e9quation, segment 1 de l'annexe XIV (issue #670, d\u00e9cision CV-10, ADR 0024)",
  "",
  if (CONCORDE)
    "**Le mainteneur a accord\u00e9 le 25/12/2026, sur le tableau du commit `2d41b4a`, son visa aux \u03c3_USP ci-dessous.**"
  else "**Les \u03c3_USP calcul\u00e9s ne concordent pas avec les valeurs vis\u00e9es le 25/12/2026 : ce tableau ne porte aucun visa.**",
  "",
  "## En bref",
  "",
  "**Ce qui change.** Pour le segment 1 de l'annexe XIV (frais m\u00e9dicaux et r\u00e9assurance proportionnelle), l'outil refusait tout calcul d\u00e8s que l'activit\u00e9 \u00e9tait d\u00e9clar\u00e9e soumise \u00e0 un syst\u00e8me de p\u00e9r\u00e9quation. Il rend maintenant un \u03c3_USP si l'activit\u00e9 est d\u00e9clar\u00e9e **enti\u00e8rement** soumise. Le param\u00e8tre standard du m\u00e9lange est alors celui du r\u00e8glement d'ex\u00e9cution (UE) 2015/2013 : 2,7 % pour les primes et 5 % pour la r\u00e9serve, au lieu de 5 % et 5,7 % \u00e0 l'annexe XIV.",
  "",
  "**Lecture retenue par l'outil** (d\u00e9cision CV-10). L'article 149, paragraphe 5, du r\u00e8glement d\u00e9l\u00e9gu\u00e9 permet de remplacer l'\u00e9cart-type des activit\u00e9s soumises par un param\u00e8tre propre, et l'autorit\u00e9 de contr\u00f4le peut l'exiger. Les articles 218 et 220 et l'annexe XVII ne citent pas l'article 149 : appliquer la m\u00e9thode de l'annexe XVII avec l'\u00e9cart-type du r\u00e8glement d'ex\u00e9cution est une lecture, non une prescription.",
  "",
  "**Ce qui ne change pas.** Dans tous les cas compar\u00e9s en partie 3, une activit\u00e9 non soumise garde exactement ses valeurs, ses p-values et ses verdicts ; seuls quelques textes, qui y sont \u00e9num\u00e9r\u00e9s, ont chang\u00e9 depuis. Sans d\u00e9claration, avec l'ancienne r\u00e9ponse TRUE, ou pour une activit\u00e9 soumise en partie seulement, l'outil refuse toujours. Aucun autre segment n'est touch\u00e9. Les verdicts et les p-values sont ceux du calcul fait avec l'annexe XIV. Trois diagnostics sans verdict et les intervalles bootstrap changent un peu (partie 2).",
  "",
  sprintf("**Comment lire les \u00e9carts.** \u00c0 T = 8, \u22120,00437 en primes et \u22120,00133 en r\u00e9serve comparent le nouveau \u03c3_USP au calcul fait avec l'annexe XIV. Ils **ne se comparent pas \u00e0 la version 4.0.0, qui refusait** : le changement soumis au visa est \u00ab refus \u2192 \u03c3_USP \u00bb. Ces \u00e9carts ne d\u00e9pendent pas des donn\u00e9es : ils ne tiennent qu'au risque et \u00e0 T, sans bar\u00e8me ni \u03c3 standard saisis. En relatif, le m\u00eame \u00e9cart absolu p\u00e8se %s en r\u00e9serve n\u00b0 2 contre %s en r\u00e9serve n\u00b0 1, dont le \u03c3_USP est plus grand sur ces jeux.",
          relatif("R\u00e9serve 2", 8L), relatif("R\u00e9serve 1", 8L)),
  "",
  sprintf("**Point d'attention.** L'outil ne peut pas v\u00e9rifier la d\u00e9claration. Faite \u00e0 tort pour une activit\u00e9 non soumise, elle abaisse \u03c3_USP de ces montants : jusqu'\u00e0 %s en primes \u00e0 T = 5, rien d\u00e8s T = 10. Le r\u00e9sultat porte un avertissement : dans l'application, le r\u00e9sum\u00e9 du bandeau repli\u00e9 signale la d\u00e9claration, et le texte entier se lit une fois le bandeau d\u00e9pli\u00e9. L'outil ne v\u00e9rifie pas non plus les donn\u00e9es : ann\u00e9es relevant toutes de ce r\u00e9gime, montants apr\u00e8s effets du syst\u00e8me, flux trait\u00e9s comme dans la mesure de volume.",
          ecart_t5),
  "",
  sprintf("**Condition de la version 4.1.0** (tout appel et tout objet valables sous 4.0.0 le restent, avec le m\u00eame \u03c3_USP) : **%s, sur %d cas compar\u00e9s** (partie 3).",
          if (condition) "tenue" else "NON TENUE", length(R3)),
  "",
  "## 1. R\u00e9sultats chang\u00e9s : refus \u2192 \u03c3_USP",
  "",
  "Jeux de test du d\u00e9p\u00f4t, non des donn\u00e9es d'entreprise. \u00ab \u03c3 estim\u00e9 \u00bb est le terme propre \u00e0 l'entreprise dans le m\u00e9lange (correction de taille comprise) : \u03c3_USP = c \u00d7 \u03c3 estim\u00e9 + (1 \u2212 c) \u00d7 \u03c3 standard.",
  "",
  entete("M\u00e9thode", "Date (texte)", "T", "R\u00e9sultat 4.0.0", "\u03c3_USP nouveau", "c", "\u03c3 estim\u00e9",
         "\u03c3 standard", "Calcul avec l'annexe XIV", "\u00c9cart", "\u00c9cart relatif"),
  vapply(R1, function(r) ligne_md(
    r$cas$variante, sprintf("%s (%s)", r$cas$date, DATES[[r$cas$date]]), r$cas$T,
    if (!length(r$echecs)) "refus" else "?", paste0("**", fmt(r$sigma), "**"), fmt(r$c, 2), fmt(r$est),
    sprintf("%s (annexe : %s)", fmt(SIGMA_ACTE[[r$methode]], 3), fmt(SIGMA_ANNEXE[[r$methode]], 3)),
    fmt(r$annexe), fmt(r$sigma - r$annexe, 5), pct(r$sigma / r$annexe - 1)), ""),
  "",
  "- \u00ab R\u00e9sultat 4.0.0 \u00bb : r\u00e9ponse TRUE, la seule que la version 4.0.0 admettait pour une activit\u00e9 soumise ; `\"entierement\"` y est aussi refus\u00e9.",
  "- \u00ab Calcul avec l'annexe XIV \u00bb : moteur 4.0.0, activit\u00e9 d\u00e9clar\u00e9e non soumise (FALSE).",
  "- Primes brutes et nettes ont les m\u00eames valeurs : m\u00eames s\u00e9ries de test, et facteur de r\u00e9assurance non proportionnelle de 100 % en annexe XIV.",
  "- La r\u00e9serve 1 \u00ab enti\u00e8rement \u00bb et les primes avec l'annexe XIV donnent le m\u00eame nombre : le param\u00e8tre standard y vaut 5 % dans les deux cas.",
  sprintf("- Contr\u00f4les tenus : %d lignes sur %d (refus des deux moteurs ant\u00e9rieurs, \u03c3 standard, facteur c, formule et \u00e9cart refaits \u00e0 1e-12).",
          tenus(R1), length(R1)),
  "",
  "## 2. Grandeurs li\u00e9es, \u00e0 T = 8",
  "",
  sprintf("Comparaison du calcul \u00ab enti\u00e8rement soumise \u00bb au calcul avec l'annexe XIV, moteur nouveau, B = %d.", B_MESURE),
  "",
  entete("M\u00e9thode", "Lignes de tests", "Verdicts identiques", "p-values identiques", "Colonnes chang\u00e9es",
         "Variation affich\u00e9e par rapport au standard"),
  vapply(R8, function(r) ligne_md(r$cas$variante, nrow(r$liees$tb), sans_motif(r, "verdicts differents"),
    sans_motif(r, "p-values differentes"), local({
      co <- colonnes_changees(r$liees$ta, r$liees$tb)
      if (length(co)) paste0("`", co, "`", collapse = ", ") else "aucune" }),
    paste(pct(r$liees$variation), collapse = " \u2192 ")), ""),
  "",
  "La variation affich\u00e9e change surtout par son d\u00e9nominateur : elle se mesure au param\u00e8tre standard, qui passe de 5 % \u00e0 2,7 % (primes) ou de 5,7 % \u00e0 5 % (r\u00e9serve).",
  "",
  "Seuls diagnostics dont une valeur change (colonne `estimation`, sans verdict de test) :",
  "",
  entete("M\u00e9thode", "Diagnostic", "Avec l'annexe XIV", "Enti\u00e8rement soumise"),
  diagnostics,
  "",
  "Intervalles bootstrap de \u03c3_USP (percentile), translat\u00e9s de l'\u00e9cart :",
  "",
  entete("M\u00e9thode", "Calcul", "2,5 %", "5 %", "50 %", "95 %", "97,5 %"),
  unlist(lapply(R8, function(r) c(
    ligne_md(r$cas$variante, "annexe XIV", fmt(r$liees$ic_a, 6)),
    ligne_md(r$cas$variante, "enti\u00e8rement soumise", fmt(r$liees$ic_b, 6))))),
  "",
  sprintf("Contr\u00f4les tenus aux deux dates : %s.", oui(!length(E2))),
  "",
  "## 3. Non-changements et condition de la version 4.1.0",
  "",
  "Colonne \u00ab identiques \u00bb : objet complet `identical()` au moteur d'avant #670, hors horodatage, dur\u00e9e et version de R, une fois pos\u00e9es les substitutions de texte ci-dessous, **et** `parametre_final` (donc \u03c3_USP) `identical()` \u00e0 la version 4.0.0. Colonne \u00ab relus \u00bb : objet **produit par la version 4.0.0**, enregistr\u00e9, relu par le moteur nouveau ; `engine_parametre_standard()`, `engine_derogations()` et `rapport_html()` l'acceptent, et les deux tables sont `identical()` \u00e0 celles de la version 4.0.0.",
  "",
  entete("Segment", "Date (texte)", "D\u00e9claration", "Cas", "Identiques", "Relus"),
  lignes_3,
  ligne_md("**Total**", "", "", length(R3), tenus(R3, "inchange"), tenus(R3, "relu")),
  "",
  "**Textes chang\u00e9s depuis le moteur d'avant #670, dans les r\u00e9sultats compar\u00e9s** (#702). Liste ferm\u00e9e : chaque ancien texte est remplac\u00e9 par le nouveau dans le r\u00e9sultat ancien, sur les seules lignes vis\u00e9es, puis les deux objets sont compar\u00e9s en entier. Aucun nombre n'y change ; la cellule que nomme le nouveau texte de la ligne \u00ab Cellule aberrante \u00bb est recalcul\u00e9e par le script, sans le moteur. Tout autre \u00e9cart ferait \u00e9chouer le contr\u00f4le. `parametre_final` est compar\u00e9 \u00e0 la version 4.0.0 sans substitution.",
  "",
  entete("Substitution", "Issue", "M\u00e9thodes", "Champ", "Lignes par r\u00e9sultat", "Remplacements faits", "Ancien texte", "Nouveau texte"),
  vapply(names(SUBSTITUTIONS), function(k) { s <- SUBSTITUTIONS[[k]]; ligne_md(
    k, s$issue, paste0("`", s$methodes, "`", collapse = ", "), sprintf("`%s$%s`", s$bloc, s$champ),
    length(s$lignes), POSES[[k]], s$ancien, remplir(s$nouveau)) }, ""),
  "",
  sprintf("La cellule nomm\u00e9e (i = %d, j = %d) n'est pas \u00e9crite dans la liste : elle est refaite sur le triangle par `lm()` et `rstudent()`, sans le moteur.", CELLULE$i, CELLULE$j),
  "",
  "L'objet complet n'est pas compar\u00e9 \u00e0 la version 4.0.0 : il en diff\u00e8re d\u00e9j\u00e0 avant #670 (verdict de Bartels et plusieurs `detail` depuis B4), ce que le mainteneur a accept\u00e9 (ADR 0024, \u00ab Condition de la version 4.1.0 \u00bb).",
  "",
  entete("Autre contr\u00f4le", "R\u00e9sultat"),
  ligne_md(sprintf("Valeurs vis\u00e9es : les %d \u03c3_USP de la partie 1 du tableau de `2d41b4a` (vers\u00e9 tel quel : `%s`), retrouv\u00e9s par leur cl\u00e9 (m\u00e9thode, date, T), \u00e0 %g pr\u00e8s ; \u00e9cart relatif maximal %s",
                   N_VISE, PIECE_VISEE, OT$TOLERANCE,
                   if (is.null(ECART_VISE)) "non calcul\u00e9" else court(ECART_VISE)),
           oui(CONCORDE)),
  ligne_md("Refus en XIV-1 : sans d\u00e9claration, TRUE, `\"en_partie\"` ; \u03c3 standard saisi ou non ; deux dates (la version 4.0.0 refuse aussi)",
           sprintf("%d / %d cas", tenus(RR), length(RR))),
  ligne_md("`engine_valider_declarations()` et `usp_parametre_standard()` : \u00e9l\u00e9ments d'avant #670 `identical()`, en t\u00eate, pour les trois d\u00e9clarations d\u00e9j\u00e0 admises (4 variantes \u00d7 16 segments \u00d7 2 textes ; texte des motifs de refus except\u00e9)",
           sprintf("%d / %d cas", n_decl - length(e_decl), n_decl)),
  ligne_md(sprintf("R\u00e9f\u00e9rences de `tests/reference/` conformes sans patch (seuil %g ; \u00e9cart maximal %s)",
                   OT$TOLERANCE, court(max(vapply(RF, `[[`, numeric(1), "max")))),
           sprintf("%d / %d", tenus(RF), length(RF))),
  ligne_md("Feuilles par objet compar\u00e9 (aucun vide)",
           sprintf("de %d \u00e0 %d", as.integer(min(feuilles)), as.integer(max(feuilles)))),
  ligne_md("T\u00e9moins des cas n\u00e9gatifs (r\u00e9sultats non alt\u00e9r\u00e9s, aucun motif rendu), un par jugement",
           sprintf("%d / %d", sum(lengths(TEMOINS) == 0L), length(TEMOINS))),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s", sprintf("%d / %d", sum(negatifs_ok), length(negatifs_ok))),
  ligne_md("Motifs de jugement couverts par au moins un cas n\u00e9gatif",
           sprintf("%d / %d", length(unique(MOTIFS)) - length(sans_negatif), length(unique(MOTIFS)))),
  "",
  "Cas n\u00e9gatifs ex\u00e9cut\u00e9s par les m\u00eames fonctions que les contr\u00f4les ; un cas est d\u00e9tect\u00e9 si les motifs rendus sont exactement ceux attendus :",
  "",
  entete("Alt\u00e9ration", "Motifs attendus", "D\u00e9tect\u00e9e"),
  vapply(names(NEGATIFS), function(n) ligne_md(n, paste(NEGATIFS[[n]]$attendu, collapse = " ; "),
                                               oui(negatifs_ok[[n]])), ""),
  "",
  "## Provenance",
  "",
  entete("Grandeur", "Valeur"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_perequation_entiere.R%s` (racine du d\u00e9p\u00f4t)",
                               paste0(if (length(ARGS)) " " else "", paste(ARGS, collapse = " ")))),
  ligne_md("Moteur 4.0.0", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SHA_V400, md5(F_V400))),
  ligne_md("Moteur d'avant #670", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SHA_AVANT, md5(F_AVANT))),
  ligne_md("Moteur nouveau", sprintf("`R/engine.R` de l'arbre de travail, md5 `%s` (le relev\u00e9 ne vaut que pour ce fichier)", MD5_APRES)),
  ligne_md("Autres fichiers (arbre de travail)", paste(vapply(
    c("R/charger_moteur.R", "R/display_helpers.R", "tests/outils_tests.R", "tests/tableau_perequation_entiere.R"),
    function(f) sprintf("`%s` md5 `%s`", f, md5(file.path(RACINE, f))), ""), collapse = " ; ")),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_perequation_entiere.R", RACINE))),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string,
                                    utils::sessionInfo()$running, blas)),
  ligne_md("Param\u00e8tres", sprintf("B = %d (r\u00e9duit : 999 par d\u00e9faut, \u03c3_USP n'en d\u00e9pend pas ; r\u00e9f\u00e9rences \u00e0 999) ; graine %d ; alpha = 0,10 ; jeux `tests/donnees/donnees_ln.csv` et `triangle_mw.csv` ; \u00e0 la date du texte 2026/269, `reassurance_np = TRUE` (primes nettes) et `cdd_qualifiante = FALSE` (r\u00e9serve)",
                                         B_MESURE, GRAINE)),
  ligne_md("Processus, dur\u00e9e", sprintf("%d ; %.0f s", COEURS, duree)),
  "",
  if (length(echecs)) c("## \u00c9checs", "", paste("- ", c(echecs, unlist(lapply(BLOCS, `[[`, "echecs"))), sep = ""),
                      if (length(ECARTS_3)) c("", "Premiers \u00e9carts de la partie 3 :", "",
                                              paste("- ", utils::head(ECARTS_3, 20L), sep = "")), ""),
  if (OK) "CONTROLES OK" else "CONTROLES ECHEC")
out <- enc2utf8(unname(out))
writeLines(out, useBytes = TRUE)
if (!is.na(OPT_SORTIE)) {
  if (OK) {
    con <- file(OPT_SORTIE, open = "wb")
    writeLines(out, con, useBytes = TRUE)
    close(con)
    message("Ecrit : ", OPT_SORTIE)
  } else message("Controles en echec : ", OPT_SORTIE, " n'est pas ecrit.")
}
quit(status = if (OK) 0L else 1L)
