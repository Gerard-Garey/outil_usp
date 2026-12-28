###############################################################################
#  tests/tableau_refus_xiv1.R  --  TABLEAU AVANT / APRES DU REFUS EN XIV-1
#  (declaration activite_perequation ; issue #669, decision CV-12 ; #634,
#  ADR 0022)
#
#  OUTIL HORS CI : ce script n'est ni une batterie de tests ni un generateur
#  de references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom
#  sans prefixe test_), ni par test_reproductibilite.R. R base + stats ;
#  tools::md5sum() pour les empreintes, parallel (livre avec R). Il ne
#  modifie ni R/, ni app.R, ni tests/reference/. Fichier source ASCII : les
#  libelles non ASCII sont ecrits en echappements \u ; sortie en UTF-8.
#
#  Moteurs, figes en constantes (aucune option ne les remplace) :
#    avant : R/engine.R de 46d4972 (fusion de S11, PR #633), md5 cite par
#            l'ADR 0022 ;
#    apres : R/engine.R de 5320788, commit de fusion d'A5 (PR #638) sur main ;
#            son premier parent est 46d4972 (controle par le script) : les
#            deux moteurs ne different que par la branche A5 ;
#    main  : R/engine.R de 1740d01 (fusion de B5, PR #683), tete de main avant
#            les changements de moteur de la branche de #669 : il mesure, sur
#            les 16 cas XIV-1, que le refus est en service sur main. Fige par
#            SHA et non lu dans l'arbre de travail, pour que le script reste
#            rejouable apres les changements de moteur suivants (#670).
#  Chacun est extrait par "git show" vers un repertoire temporaire, controle
#  par son md5 et charge par charger_moteur(fichier, dans) (ADR 0016) dans un
#  environnement propre. Le calcul passe par run_engine() seul.
#
#  Cas :
#    XIV-1 : 4 variantes de methode (primes brutes, primes nettes, reserve 1,
#      reserve 2) x 2 sigma standard (annexe XIV ; saisi a la valeur du
#      reglement d'execution (UE) 2015/2013 : 2,7 % primes, 5 % reserve) x
#      2 dates (une par texte applicable), soit 16 cas ;
#    hors XIV-1 : 4 variantes x 5 lieux x 2 dates, soit 40 cas. La grille de
#      la revue finale d'A5 (4 x 5 x 2, revue-finale-a5.md) n'a pas de script
#      versionne et ne nomme pas ses lieux : ceux d'ici sont choisis par ce
#      script (II-1, II-4, XIV-2, XIV-4, aucun segment avec sigma saisi).
#  A la date du texte 2026/269, les declarations que ce texte demande sont
#  fournies aux deux moteurs : reassurance_np = TRUE (primes nettes),
#  cdd_qualifiante = FALSE (reserve).
#
#  Attendus (le script echoue sinon) :
#    XIV-1 : avant, un sigma_USP est rendu ; apres sans declaration et avec
#      TRUE : ok = FALSE, sans sigma_USP, un seul motif, qui cite l'art. 149
#      et le reglement 2015/2013 ; apres avec FALSE : sigma_USP et resultat
#      complet identical() a l'avant ;
#    hors XIV-1 : apres sans declaration, avec FALSE et avec TRUE :
#      sigma_USP et resultat complet identical() a l'avant ;
#    XIV-1, moteur main : sans declaration et avec TRUE, meme refus que
#      ci-dessus ; avec FALSE, sigma_USP identical() a l'avant (le resultat
#      complet n'est pas compare : le moteur a change depuis A5) ;
#    XIV-1, primes brutes et nettes : facteur NP 1 aux deux dates et sigma_USP
#      identical() entre les deux natures.
#  Valeurs visees (#697) : les 16 passages au refus du tableau vise le
#    25/12/2026 (commit e6381bc) sont ecrits dans VISE avec leur cle (methode,
#    sigma standard, date) et leur sigma_USP d'avant. juger_vise() les compare
#    au calcul : sigma_USP d'avant a la tolerance du comparateur des references
#    (TOLERANCE de tests/outils_tests.R), refus sans declaration et avec TRUE.
#    La phrase du visa n'est ecrite que s'ils concordent ; sinon le controle
#    echoue (code 1).
#  Champs ecartes de la comparaison, liste fermee : les trois champs
#  d'execution de metadata (horodatage, duree_sec, version_R, retires par
#  nettoyer()) et le champ ajoute par A5, metadata$activite_perequation, dont
#  la presence (apres), l'absence (avant) et la valeur sont controlees.
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou vide ; cas
#  negatifs executes, qui doivent etre detectes par les memes fonctions de
#  jugement que les controles reels : alterations du resultat et du moteur
#  d'apres, des resultats du moteur main (juger_main()), du facteur NP et de
#  sigma_USP entre natures (juger_brutes_nettes()), du sigma_USP d'ancrage
#  (juger_ancrage()) et des valeurs visees (juger_vise()).
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_refus_xiv1.R [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code
#  de sortie 0 ou 1. L'historique git doit contenir les trois commits (un
#  clone trop superficiel est refuse).
###############################################################################

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Constantes figees ---------------------------------------------------------
SHA_AVANT <- "46d49723c5aa8d53945d0f08c54fa2a871593236"
SHA_APRES <- "53207887fdae26a6e7fd73b79dd2d37bfad33096"
SHA_MAIN  <- "1740d01ae9701c87c02a7f170f3899e76fad483c"
MD5_AVANT <- "16432601f4a6fb292e46e77f1de9e691"   # cite par l'ADR 0022
MD5_APRES <- "393cfe9d2ff8b4c1f355baf681a83740"
MD5_MAIN  <- "4288b3a7f715fc987db962dce2af1cdb"
B_MESURE <- 99L          # reduit (999 au dossier) ; sigma_USP n'en depend pas
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
DATES <- c("2026-12-31" = "2019/981", "2027-12-31" = "2026/269")
# Valeurs visees : annexe XIV, segment 1, du tableau sur lequel le mainteneur a
# accorde son visa (sigma_USP d'avant, releve a dix chiffres significatifs ;
# apres : refus sans declaration et avec TRUE). sigma_standard : NA pour la
# valeur de l'annexe, sinon la valeur saisie. Ecrites ici, jamais tirees d'un
# resultat ; une valeur ne change qu'avec un nouveau visa.
N_VISE <- 16L
VISE <- data.frame(
  variante = rep(c("Primes, brutes", "Primes, nettes", "R\u00e9serve 1", "R\u00e9serve 2"), each = 4L),
  sigma_standard = c(rep(c(NA, NA, 0.027, 0.027), 2L), rep(c(NA, NA, 0.05, 0.05), 2L)),
  date = rep(c("2026-12-31", "2027-12-31"), 8L),
  sigma = c(0.1062228021, 0.1062228021, 0.1018528021, 0.1018528021,
            0.1062228021, 0.1062228021, 0.1018528021, 0.1018528021,
            0.1075528021, 0.1075528021, 0.1062228021, 0.1062228021,
            0.02850785363, 0.02850785363, 0.02717785363, 0.02717785363))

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
# outils_tests.R fournit les jeux (.ln, .tri), nettoyer(), TOLERANCE,
# chemin_reference(), garde_ecrasement(), commit_depot() et RACINE. Le moteur
# de l'arbre de travail qu'il charge n'est pas employe pour les calculs.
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

# --- Moteurs : git show <SHA>:R/engine.R ---------------------------------------
md5 <- function(f) unname(tools::md5sum(f))
rx_git <- function(...) {
  s <- tryCatch(suppressWarnings(system2("git", c("-C", shQuote(RACINE), ...), stdout = TRUE,
                                         stderr = FALSE)), error = function(e) character(0))
  if (!is.null(attr(s, "status"))) character(0) else s
}
DOSSIER_TMP <- tempfile("moteurs_669_")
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
F_AVANT <- extraire_moteur(SHA_AVANT, MD5_AVANT, "avant")
F_APRES <- extraire_moteur(SHA_APRES, MD5_APRES, "apres")
F_MAIN  <- extraire_moteur(SHA_MAIN, MD5_MAIN, "main")
PARENT_APRES <- rx_git("rev-parse", shQuote(paste0(SHA_APRES, "^1")))
if (!identical(PARENT_APRES, SHA_AVANT))
  rx_refuser("le premier parent de ", SHA_APRES, " n'est pas ", SHA_AVANT)
SUJET_APRES <- rx_git("log", "-1", "--format=%s", SHA_APRES)
if (length(SUJET_APRES) != 1L || !grepl("#638", SUJET_APRES, fixed = TRUE))
  rx_refuser("le sujet de ", SHA_APRES, " ne cite pas la PR #638")
# Date de la fusion, lue par git (date du commit de fusion).
DATE_FUSION <- rx_git("log", "-1", "--format=%cs", SHA_APRES)
if (length(DATE_FUSION) != 1L || !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", DATE_FUSION))
  rx_refuser("date du commit de fusion d'A5 illisible")
if (!identical(rx_git("merge-base", shQuote(SHA_APRES), shQuote(SHA_MAIN)), SHA_APRES))
  rx_refuser(SHA_APRES, " n'est pas un ancetre de ", SHA_MAIN)

charger <- function(f) { e <- new.env(parent = globalenv()); charger_moteur(f, dans = e); e }
AVANT <- charger(F_AVANT)
APRES <- charger(F_APRES)
MAIN  <- charger(F_MAIN)
if ("activite_perequation" %in% names(formals(AVANT$run_engine)) ||
    !"activite_perequation" %in% names(formals(APRES$run_engine)) ||
    !"activite_perequation" %in% names(formals(MAIN$run_engine)))
  rx_refuser("signatures de run_engine() inattendues")

# --- Cas -----------------------------------------------------------------------
VARIANTES <- list(
  "Primes, brutes"  = list(methode = "premium", nature = "brutes"),
  "Primes, nettes"  = list(methode = "premium", nature = "nettes"),
  "R\u00e9serve 1"  = list(methode = "reserve1"),
  "R\u00e9serve 2"  = list(methode = "reserve2"))
LIEUX_HORS <- list(
  "II-1"  = list(annexe = "II",  segment = 1L),
  "II-4"  = list(annexe = "II",  segment = 4L),
  "XIV-2" = list(annexe = "XIV", segment = 2L),
  "XIV-4" = list(annexe = "XIV", segment = 4L),
  "aucun segment (annexe XIV)" = list(annexe = "XIV", sigma = 0.07))
SIGMA_ACTE <- c(premium = 0.027, reserve1 = 0.05, reserve2 = 0.05)

construire_cas <- function(variante, lieu, l, date, sigma) {
  v <- VARIANTES[[variante]]
  list(variante = variante, lieu = lieu, methode = v$methode, nature = v$nature,
       annexe = l$annexe, segment = l$segment, sigma = sigma, date = date,
       xiv1 = identical(l$annexe, "XIV") && identical(l$segment, 1L))
}
CAS_XIV1 <- list()
for (v in names(VARIANTES)) for (saisi in c(FALSE, TRUE)) for (d in names(DATES))
  CAS_XIV1[[length(CAS_XIV1) + 1L]] <-
    construire_cas(v, "XIV-1", list(annexe = "XIV", segment = 1L), d,
                   if (saisi) SIGMA_ACTE[[VARIANTES[[v]]$methode]] else NULL)
CAS_HORS <- list()
for (v in names(VARIANTES)) for (l in names(LIEUX_HORS)) for (d in names(DATES))
  CAS_HORS[[length(CAS_HORS) + 1L]] <-
    construire_cas(v, l, LIEUX_HORS[[l]], d, LIEUX_HORS[[l]]$sigma)
stopifnot(length(CAS_XIV1) == 16L, length(CAS_HORS) == 40L)

# declaration : NULL (argument non transmis), FALSE ou TRUE
appel <- function(moteur, cas, declaration = NULL) {
  a <- list(methode = cas$methode, annexe = cas$annexe, B = B_MESURE, seed = GRAINE,
            date_reference = cas$date)
  if (cas$methode == "reserve2") a$triangle <- OT$.tri
  else { a$xt <- OT$.ln$xt; a$yt <- OT$.ln$yt }
  a$segment <- cas$segment
  a$sigma_standard <- cas$sigma
  a$nature_donnees <- cas$nature
  if (identical(DATES[[cas$date]], "2026/269")) {
    if (identical(cas$nature, "nettes")) a$reassurance_np <- TRUE
    if (cas$methode != "premium") a$cdd_qualifiante <- FALSE
  }
  a$activite_perequation <- declaration
  do.call(moteur$run_engine, a)
}

# --- Jugements (vecteur des motifs d'echec, vide si l'attendu est tenu) --------
non_vide <- function(r) !is.null(r) && length(r) > 0L && length(unlist(r, use.names = FALSE)) > 0L
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
juger_identite <- function(r_av, r_ap, valeur_declaree, date) {
  if (!non_vide(r_av) || !non_vide(r_ap)) return("resultat NULL ou vide")
  if (!rendu(r_av) || !rendu(r_ap)) return("pas de sigma_USP rendu")
  e <- character(0)
  if ("activite_perequation" %in% names(r_av$metadata)) e <- c(e, "champ ajoute present avant")
  if (!"activite_perequation" %in% names(r_ap$metadata) ||
      !identical(r_ap$metadata$activite_perequation, valeur_declaree))
    e <- c(e, "champ ajoute absent apres ou de valeur inattendue")
  if (!identical(r_ap$metadata$texte_applicable, DATES[[date]]))
    e <- c(e, "texte applicable inattendu")
  a <- OT$nettoyer(r_av)
  b <- OT$nettoyer(r_ap)
  b$metadata$activite_perequation <- NULL
  if (!identical(r_av$parametre_final$sigma_usp, r_ap$parametre_final$sigma_usp))
    e <- c(e, "sigma_USP different")
  if (!identical(a, b)) e <- c(e, "resultat complet different")
  e
}
MARQUE <- c(sans = "(activite_perequation absente)", vrai = "(activite_perequation = TRUE)")
juger_refus <- function(r, type) {
  if (!non_vide(r)) return("resultat NULL ou vide")
  e <- character(0)
  if (!isFALSE(r$ok)) e <- c(e, "pas de refus (ok different de FALSE)")
  if (!is.null(r$parametre_final)) e <- c(e, "un parametre final est rendu")
  if (!identical(names(r), c("ok", "validation", "metadata"))) e <- c(e, "forme du refus inattendue")
  m <- r$validation$erreurs
  if (length(m) != 1L) return(c(e, "nombre de motifs different de 1"))
  for (t in c("149", "2015/2013", MARQUE[[type]]))
    if (!grepl(t, m, fixed = TRUE)) e <- c(e, paste("motif sans", t))
  e
}

# Moteur de main, cas XIV-1 : memes refus ; avec FALSE, meme sigma_USP (le
# resultat complet n'est pas compare).
juger_main <- function(r_av, r_sans, r_faux, r_vrai, date) {
  e <- c(paste("sans declaration :", juger_refus(r_sans, "sans"), recycle0 = TRUE),
         paste("TRUE :", juger_refus(r_vrai, "vrai"), recycle0 = TRUE))
  if (!non_vide(r_av) || !non_vide(r_faux) || !rendu(r_av) || !rendu(r_faux))
    return(c(e, "FALSE : pas de sigma_USP rendu"))
  if (!identical(r_faux$metadata$activite_perequation, FALSE) ||
      !identical(r_faux$metadata$texte_applicable, DATES[[date]]))
    e <- c(e, "FALSE : declaration ou texte applicable inattendu")
  if (!identical(r_av$parametre_final$sigma_usp, r_faux$parametre_final$sigma_usp))
    e <- c(e, "FALSE : sigma_USP different")
  e
}

# Valeurs visees contre valeurs calculees, appariees par leur cle (methode,
# sigma standard, date). calcule : memes colonnes, sigma = sigma_USP d'avant,
# sans et vrai = cellules d'apres sans declaration et avec TRUE.
cle_vise <- function(t) paste(t$variante, t$sigma_standard, t$date)
juger_vise <- function(vise, calcule) {
  if (!is.data.frame(vise) || nrow(vise) < 1L || nrow(vise) != N_VISE)
    return("table visee vide ou de longueur inattendue")
  kv <- cle_vise(vise); kc <- cle_vise(calcule)
  if (anyDuplicated(kv) || anyDuplicated(kc) || !setequal(kv, kc))
    return("cles calculees differentes des cles visees")
  calc <- calcule[match(kv, kc), ]
  cmp <- OT$comparer_objets(vise$sigma, calc$sigma, tol = OT$TOLERANCE)
  e <- character(0)
  if (!isTRUE(cmp$conforme)) e <- c(e, "valeur visee non retrouvee")
  if (!identical(c(calc$sans, calc$vrai), rep("refus", 2L * N_VISE)))
    e <- c(e, "passage au refus vise non retrouve")
  structure(e, ecart_max = cmp$ecart_max)
}

# --- Execution d'un cas --------------------------------------------------------
fmt <- function(x) trimws(formatC(x, digits = 10, format = "g", decimal.mark = ","))
cellule_res <- function(r) if (rendu(r)) fmt(r$parametre_final$sigma_usp) else
  if (isFALSE(r$ok)) "refus" else "?"
nom_cas <- function(c) sprintf("%s, %s, %s, %s", c$variante, c$lieu,
                               if (is.null(c$sigma)) "annexe" else fmt(c$sigma), c$date)
executer <- function(cas) {
  av <- appel(AVANT, cas)
  sans <- appel(APRES, cas)
  faux <- appel(APRES, cas, FALSE)
  vrai <- appel(APRES, cas, TRUE)
  e_main <- if (cas$xiv1)
    juger_main(av, appel(MAIN, cas), appel(MAIN, cas, FALSE), appel(MAIN, cas, TRUE), cas$date) else
    character(0)
  if (cas$xiv1) {
    e <- c(if (!non_vide(av) || !rendu(av)) "avant : pas de sigma_USP rendu",
           paste("sans declaration :", juger_refus(sans, "sans"), recycle0 = TRUE),
           paste("FALSE :", juger_identite(av, faux, FALSE, cas$date), recycle0 = TRUE),
           paste("TRUE :", juger_refus(vrai, "vrai"), recycle0 = TRUE))
  } else {
    e <- c(paste("sans declaration :", juger_identite(av, sans, NA, cas$date), recycle0 = TRUE),
           paste("FALSE :", juger_identite(av, faux, FALSE, cas$date), recycle0 = TRUE),
           paste("TRUE :", juger_identite(av, vrai, TRUE, cas$date), recycle0 = TRUE))
  }
  list(cas = cas, avant = cellule_res(av), sans = cellule_res(sans), faux = cellule_res(faux),
       vrai = cellule_res(vrai), sigma_avant = av$parametre_final$sigma_usp,
       n_feuilles = length(unlist(OT$nettoyer(av), use.names = FALSE)),
       motif_sans = if (isFALSE(sans$ok)) sans$validation$erreurs else character(0),
       motif_vrai = if (isFALSE(vrai$ok)) vrai$validation$erreurs else character(0),
       echecs = e, echecs_main = e_main)
}

# Chaque appel pose sa graine (seed explicite, engine_sous_graine()) : le
# resultat ne depend ni du nombre de processus ni de l'ordre des cas.
COEURS <- if (.Platform$OS.type == "windows") 1L else
  max(1L, min(4L, parallel::detectCores(), na.rm = TRUE))
TOUS <- c(CAS_XIV1, CAS_HORS)
RES <- parallel::mclapply(TOUS, executer, mc.cores = COEURS, mc.preschedule = FALSE)
rates <- !vapply(RES, function(r) is.list(r) && !is.null(r$echecs), logical(1))
if (length(RES) != length(TOUS) || any(rates)) {
  for (i in which(rates)) message(nom_cas(TOUS[[i]]), " : ", paste(as.character(RES[[i]]), collapse = " "))
  rx_refuser("execution de ", sum(rates), " cas en echec")
}
R_XIV1 <- RES[seq_along(CAS_XIV1)]
R_HORS <- RES[-seq_along(CAS_XIV1)]

# --- Ancrage : sigma_USP d'avant contre les references versionnees -------------
# II-1, date des references : meme sigma_USP que tests/reference/ (B n'entre
# pas dans sigma_USP).
ANCRES <- c("Primes, brutes" = "premium", "Primes, nettes" = "premium_net",
            "R\u00e9serve 1" = "reserve1", "R\u00e9serve 2" = "reserve2")
# Jugements d'ensemble, partages avec les cas negatifs.
juger_ancrage <- function(sigmas, ref)
  length(sigmas) == 1L && is.numeric(ref) && length(ref) == 1L &&
    isTRUE(abs(sigmas / ref - 1) <= OT$TOLERANCE)
juger_brutes_nettes <- function(facteurs, brutes, nettes)
  length(facteurs) == length(DATES) &&
    all(vapply(facteurs, function(f) identical(as.numeric(f), 1), logical(1))) &&
    length(brutes) == 4L && identical(brutes, nettes)

sigma_de <- function(liste, variante, lieu = NULL, date = NULL)
  unlist(lapply(Filter(function(r) r$cas$variante == variante &&
                         (is.null(lieu) || r$cas$lieu == lieu) &&
                         (is.null(date) || r$cas$date == date), liste), `[[`, "sigma_avant"))
sigma_ancre <- lapply(stats::setNames(names(ANCRES), names(ANCRES)), sigma_de, liste = R_HORS,
                      lieu = "II-1", date = OT$DATE_REFERENCE_TESTS)
ref_ancre <- lapply(ANCRES, function(a) readRDS(OT$chemin_reference(a))$parametre_final$sigma_usp)
ancrage <- vapply(names(ANCRES), function(v) juger_ancrage(sigma_ancre[[v]], ref_ancre[[v]]),
                  logical(1))

# Primes brutes et nettes en XIV-1 (phrase du par. 2) : memes series de test
# pour les deux (.ln), facteur NP 1 aux deux dates (moteur d'apres) et
# sigma_USP d'avant identical() entre les deux natures.
FACTEURS_NP <- lapply(names(DATES), function(d)
  APRES$engine_valider_declarations("premium", 1L, "XIV", "nettes", d,
                                    reassurance_np = TRUE,
                                    activite_perequation = FALSE)$facteur_np)
S_BRUTES <- sigma_de(R_XIV1, "Primes, brutes")
S_NETTES <- sigma_de(R_XIV1, "Primes, nettes")
brutes_nettes <- juger_brutes_nettes(FACTEURS_NP, S_BRUTES, S_NETTES)

CALCULE <- do.call(rbind, lapply(R_XIV1, function(r)
  data.frame(variante = r$cas$variante,
             sigma_standard = if (is.null(r$cas$sigma)) NA_real_ else r$cas$sigma,
             date = r$cas$date,
             sigma = if (is.null(r$sigma_avant)) NA_real_ else r$sigma_avant,
             sans = r$sans, vrai = r$vrai)))
E_VISE <- juger_vise(VISE, CALCULE)
CONCORDE <- !length(E_VISE)
ECART_VISE <- attr(E_VISE, "ecart_max")

# --- Cas negatifs executes (Q-79-5) --------------------------------------------
# Les memes fonctions de jugement doivent signaler chaque alteration.
cas_n <- function(liste, variante, lieu, date)
  Filter(function(c) c$variante == variante && c$lieu == lieu && c$date == date &&
           is.null(c$sigma), liste)[[1L]]
n_xiv1 <- cas_n(CAS_XIV1, "Primes, brutes", "XIV-1", "2026-12-31")
n_ii1 <- cas_n(CAS_HORS, "Primes, brutes", "II-1", "2026-12-31")
av_n <- appel(AVANT, n_ii1)
ap_n <- appel(APRES, n_ii1)
temoin <- !length(juger_identite(av_n, ap_n, NA, n_ii1$date))

alt_sigma <- ap_n
alt_sigma$parametre_final$sigma_usp <- alt_sigma$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)
alt_feuille <- ap_n
alt_feuille$bootstrap$sigma_boot[1L] <- alt_feuille$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)

# Moteur d'apres altere : usp_parametre() decale sigma_USP de 1e-12 en relatif
# (substitution dans l'environnement du moteur, ADR 0016).
MUTANT_SIGMA <- charger(F_APRES)
local({
  env <- environment(MUTANT_SIGMA$run_engine)
  origine <- get("usp_parametre", envir = env)
  assign("usp_parametre", function(...) {
    p <- origine(...)
    p$sigma_usp <- p$sigma_usp * (1 + 1e-12)
    p
  }, envir = env)
})
# Moteur d'apres altere : table des systemes de perequation videe.
MUTANT_TABLE <- charger(F_APRES)
local({
  env <- environment(MUTANT_TABLE$run_engine)
  assign("SYSTEMES_PEREQUATION", get("SYSTEMES_PEREQUATION", envir = env)[0L, ], envir = env)
})

# Moteur main, cas XIV-1 : resultats reels puis alteres, juges par juger_main().
av_x <- appel(AVANT, n_xiv1)
m_sans <- appel(MAIN, n_xiv1)
m_faux <- appel(MAIN, n_xiv1, FALSE)
m_vrai <- appel(MAIN, n_xiv1, TRUE)
detecte_main <- function(faux_altere, motif)
  !identical(faux_altere, m_faux) &&
    !length(juger_main(av_x, m_sans, m_faux, m_vrai, n_xiv1$date)) &&
    identical(juger_main(av_x, m_sans, faux_altere, m_vrai, n_xiv1$date), motif)
m_sigma <- m_faux
m_sigma$parametre_final$sigma_usp <- m_sigma$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)
m_champ <- m_faux
m_champ$metadata$activite_perequation <- NULL
m_texte <- m_faux
m_texte$metadata$texte_applicable <- "2026/269"
ancre_1 <- names(ANCRES)[1L]

NEGATIFS <- list(
  "\u03c3_USP du r\u00e9sultat d'apr\u00e8s d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    !identical(alt_sigma$parametre_final$sigma_usp, ap_n$parametre_final$sigma_usp) &&
    "sigma_USP different" %in% juger_identite(av_n, alt_sigma, NA, n_ii1$date),
  "Une r\u00e9plication `bootstrap$sigma_boot[1]` d\u00e9cal\u00e9e de deux \u00e9carts machine" =
    !identical(alt_feuille$bootstrap$sigma_boot, ap_n$bootstrap$sigma_boot) &&
    identical(juger_identite(av_n, alt_feuille, NA, n_ii1$date), "resultat complet different"),
  "Moteur d'apr\u00e8s alt\u00e9r\u00e9 : `usp_parametre()` d\u00e9cale \u03c3_USP de 1e-12 en relatif (II-1)" =
    "sigma_USP different" %in% juger_identite(av_n, appel(MUTANT_SIGMA, n_ii1), NA, n_ii1$date),
  "Moteur d'apr\u00e8s alt\u00e9r\u00e9 : `SYSTEMES_PEREQUATION` vid\u00e9e, XIV-1 sans d\u00e9claration" =
    "pas de refus (ok different de FALSE)" %in% juger_refus(appel(MUTANT_TABLE, n_xiv1), "sans"),
  "Moteur d'apr\u00e8s alt\u00e9r\u00e9 : `SYSTEMES_PEREQUATION` vid\u00e9e, XIV-1 avec TRUE" =
    "pas de refus (ok different de FALSE)" %in% juger_refus(appel(MUTANT_TABLE, n_xiv1, TRUE), "vrai"),
  "Comparaison vide : deux r\u00e9sultats NULL, puis deux listes vides, puis un refus NULL" =
    identical(juger_identite(NULL, NULL, NA, n_ii1$date), "resultat NULL ou vide") &&
    identical(juger_identite(list(), list(), NA, n_ii1$date), "resultat NULL ou vide") &&
    identical(juger_refus(NULL, "sans"), "resultat NULL ou vide"),
  "Moteur de `main` : \u03c3_USP avec FALSE d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    detecte_main(m_sigma, "FALSE : sigma_USP different"),
  "Moteur de `main` : champ `activite_perequation` retir\u00e9 du r\u00e9sultat avec FALSE" =
    detecte_main(m_champ, "FALSE : declaration ou texte applicable inattendu"),
  "Moteur de `main` : texte applicable du r\u00e9sultat avec FALSE chang\u00e9" =
    detecte_main(m_texte, "FALSE : declaration ou texte applicable inattendu"),
  "Primes brutes et nettes : facteur NP \u00e0 0,9 \u00e0 la premi\u00e8re date" =
    !juger_brutes_nettes(c(list(0.9), FACTEURS_NP[-1L]), S_BRUTES, S_NETTES),
  "Primes brutes et nettes : facteur NP absent \u00e0 la premi\u00e8re date" =
    !juger_brutes_nettes(c(list(NULL), FACTEURS_NP[-1L]), S_BRUTES, S_NETTES),
  "Primes brutes et nettes : un \u03c3_USP des primes nettes d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    !juger_brutes_nettes(FACTEURS_NP, S_BRUTES,
                         S_NETTES * c(1 + 2 * .Machine$double.eps, 1, 1, 1)),
  "Ancrage : \u03c3_USP d'avant d\u00e9cal\u00e9 de 2e-6 en relatif" =
    !juger_ancrage(sigma_ancre[[ancre_1]] * (1 + 2e-6), ref_ancre[[ancre_1]]),
  "Valeurs vis\u00e9es : table vide, puis table amput\u00e9e d'une ligne" =
    "table visee vide ou de longueur inattendue" %in% juger_vise(VISE[0L, ], CALCULE) &&
    "table visee vide ou de longueur inattendue" %in% juger_vise(VISE[-1L, ], CALCULE),
  "Valeurs vis\u00e9es : date d'un cas calcul\u00e9 chang\u00e9e, puis cas calcul\u00e9 r\u00e9p\u00e9t\u00e9" =
    "cles calculees differentes des cles visees" %in%
      juger_vise(VISE, local({ t <- CALCULE; t$date[1L] <- "2028-12-31"; t })) &&
    "cles calculees differentes des cles visees" %in% juger_vise(VISE, rbind(CALCULE, CALCULE[1L, ])),
  "Valeurs vis\u00e9es : une valeur vis\u00e9e d\u00e9cal\u00e9e de 2e-6 en relatif" =
    "valeur visee non retrouvee" %in%
      juger_vise(local({ t <- VISE; t$sigma[1L] <- t$sigma[1L] * (1 + 2e-6); t }), CALCULE),
  "Valeurs vis\u00e9es : un \u03c3_USP d'avant d\u00e9cal\u00e9 de 2e-6 en relatif" =
    "valeur visee non retrouvee" %in%
      juger_vise(VISE, local({ t <- CALCULE; t$sigma[1L] <- t$sigma[1L] * (1 + 2e-6); t })),
  "Valeurs vis\u00e9es : un \u03c3_USP rendu \u00e0 la place d'un refus, sans d\u00e9claration puis avec TRUE" =
    "passage au refus vise non retrouve" %in%
      juger_vise(VISE, local({ t <- CALCULE; t$sans[1L] <- "0,1"; t })) &&
    "passage au refus vise non retrouve" %in%
      juger_vise(VISE, local({ t <- CALCULE; t$vrai[1L] <- "0,1"; t })))
negatifs_ok <- vapply(NEGATIFS, isTRUE, logical(1))

# --- Controles d'ensemble ------------------------------------------------------
echecs <- unlist(lapply(RES, function(r)
  c(paste(nom_cas(r$cas), r$echecs, sep = " -- ", recycle0 = TRUE),
    paste(nom_cas(r$cas), "moteur de main", r$echecs_main, sep = " -- ", recycle0 = TRUE))))
echecs <- c(echecs, paste("valeurs visees", E_VISE, sep = " -- ", recycle0 = TRUE))
n_main <- sum(vapply(R_XIV1, function(r) !length(r$echecs_main), logical(1)))
motifs_sans <- unique(unlist(lapply(R_XIV1, `[[`, "motif_sans")))
motifs_vrai <- unique(unlist(lapply(R_XIV1, `[[`, "motif_vrai")))
n_feuilles <- vapply(RES, `[[`, numeric(1), "n_feuilles")
OK <- !length(echecs) && CONCORDE && all(ancrage) && temoin && length(negatifs_ok) > 0L &&
  all(negatifs_ok) && length(motifs_sans) == 1L && length(motifs_vrai) == 1L &&
  all(n_feuilles > 0) && n_main == length(R_XIV1) && brutes_nettes

# --- Mise en forme -------------------------------------------------------------
ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
n_tenus <- function(liste) sum(vapply(liste, function(r) !length(r$echecs), logical(1)))
ligne_cas <- function(r, motif)
  ligne_md(r$cas$variante, r$cas$lieu,
           if (is.null(r$cas$sigma)) "annexe" else paste("saisi", fmt(r$cas$sigma)),
           sprintf("%s (%s)", r$cas$date, DATES[[r$cas$date]]),
           r$avant, r$sans, r$faux, r$vrai, motif)
entete <- c(ligne_md("M\u00e9thode", "Lieu", "\u03c3 standard", "Date (texte)", "\u03c3_USP avant",
                     "Apr\u00e8s, sans d\u00e9claration", "Apr\u00e8s, FALSE", "Apr\u00e8s, TRUE",
                     "Motif du refus"),
            ligne_md(rep("---", 9)))
code_motif <- function(r) {
  m <- c(if (length(r$motif_sans)) "sans d\u00e9claration : M1", if (length(r$motif_vrai)) "TRUE : M2")
  if (length(m)) paste(m, collapse = " ; ") else "\u2014"
}
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
duree <- as.numeric(difftime(Sys.time(), t_debut, units = "secs"))
out <- c(
  "# Tableau avant / apr\u00e8s \u2014 refus en XIV-1 pour une activit\u00e9 soumise \u00e0 un syst\u00e8me de p\u00e9r\u00e9quation (issue #669, d\u00e9cision CV-12 ; #634, ADR 0022)",
  "",
  if (CONCORDE)
    paste("**Le mainteneur a accord\u00e9 le 25/12/2026, sur le tableau du commit `e6381bc`, son visa au passage, en XIV-1, d'un \u03c3_USP rendu \u00e0 un refus (sans d\u00e9claration, ou d\u00e9claration TRUE), qui est un changement de r\u00e9sultat.**",
          sprintf("**Le refus est en service sur `main` depuis la fusion de la PR #638 (%s) ; le visa r\u00e9gularise ce changement (CV-12).**",
                  format(as.Date(DATE_FUSION), "%d/%m/%Y")))
  else "**Les valeurs calcul\u00e9es ne concordent pas avec les valeurs vis\u00e9es le 25/12/2026 : ce tableau ne porte aucun visa.**",
  "",
  ligne_md("Grandeur", "Valeur"), ligne_md("---", "---"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_refus_xiv1.R%s` (racine du d\u00e9p\u00f4t)",
                               paste0(if (length(ARGS)) " " else "", paste(ARGS, collapse = " ")))),
  ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s` (cit\u00e9 par l'ADR 0022)",
                                   SHA_AVANT, md5(F_AVANT))),
  ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s` ; commit de fusion d'A5 sur `main` (\u00ab %s \u00bb), dont le premier parent est le moteur d'avant",
                                       SHA_APRES, md5(F_APRES), SUJET_APRES)),
  ligne_md("Moteur de `main` (XIV-1 seulement)", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s` ; t\u00eate de `main` avant les changements de moteur suivants",
                                              SHA_MAIN, md5(F_MAIN))),
  ligne_md("Chargeur et outils (arbre de travail)", sprintf("`R/charger_moteur.R` md5 `%s` ; `tests/outils_tests.R` md5 `%s` ; `tests/tableau_refus_xiv1.R` md5 `%s`",
                                                            md5(file.path(RACINE, "R", "charger_moteur.R")),
                                                            md5(file.path(RACINE, "tests", "outils_tests.R")),
                                                            md5(file.path(RACINE, "tests", "tableau_refus_xiv1.R")))),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_refus_xiv1.R", RACINE))),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string,
                                    utils::sessionInfo()$running, blas)),
  ligne_md("Param\u00e8tres", sprintf("B = %d (r\u00e9duit : 999 par d\u00e9faut ; \u03c3_USP ne d\u00e9pend pas de B, les sorties du bootstrap en d\u00e9pendent) ; graine %d ; alpha = 0,10 ; jeux `tests/donnees/donnees_ln.csv` et `triangle_mw.csv`",
                                    B_MESURE, GRAINE)),
  ligne_md("Processus", as.character(COEURS)),
  ligne_md("Dur\u00e9e", sprintf("%.0f s", duree)),
  "",
  "## 1. Synth\u00e8se",
  "",
  ligne_md("Contr\u00f4le", "R\u00e9sultat"), ligne_md("---", "---"),
  ligne_md("XIV-1 : \u03c3_USP rendu avant ; refus sans d\u00e9claration et avec TRUE ; r\u00e9sultat `identical()` avec FALSE",
           sprintf("%d / %d cas", n_tenus(R_XIV1), length(R_XIV1))),
  ligne_md("Hors XIV-1 : r\u00e9sultat `identical()` sans d\u00e9claration, avec FALSE et avec TRUE",
           sprintf("%d / %d cas", n_tenus(R_HORS), length(R_HORS))),
  ligne_md(sprintf("XIV-1, moteur de `main` (md5 `%s`) : refus sans d\u00e9claration et avec TRUE ; \u03c3_USP `identical()` \u00e0 l'avant avec FALSE", md5(F_MAIN)),
           sprintf("%d / %d cas", n_main, length(R_XIV1))),
  ligne_md("XIV-1, primes brutes et nettes : facteur NP = 1 aux deux dates et \u03c3_USP d'avant `identical()`", oui(brutes_nettes)),
  ligne_md("Feuilles par r\u00e9sultat compar\u00e9 (aucun vide)",
           sprintf("de %d \u00e0 %d", as.integer(min(n_feuilles)), as.integer(max(n_feuilles)))),
  ligne_md(sprintf("Ancrage : \u03c3_USP d'avant (II-1, %s) \u00e9gal \u00e0 `tests/reference/` \u00e0 %g pr\u00e8s en relatif",
                   OT$DATE_REFERENCE_TESTS, OT$TOLERANCE),
           sprintf("%d / %d variantes", sum(ancrage), length(ancrage))),
  ligne_md(sprintf("Valeurs vis\u00e9es : les %d passages au refus du tableau de `e6381bc`, retrouv\u00e9s par leur cl\u00e9 (m\u00e9thode, \u03c3 standard, date), \u03c3_USP d'avant \u00e0 %g pr\u00e8s ; \u00e9cart relatif maximal %s",
                   N_VISE, OT$TOLERANCE,
                   if (is.null(ECART_VISE)) "non calcul\u00e9" else
                     formatC(ECART_VISE, digits = 6, format = "g", decimal.mark = ",")),
           oui(CONCORDE)),
  ligne_md("T\u00e9moin des cas n\u00e9gatifs (II-1 non alt\u00e9r\u00e9 jug\u00e9 identique)", oui(temoin)),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s", sprintf("%d / %d", sum(negatifs_ok), length(negatifs_ok))),
  "",
  "Champs \u00e9cart\u00e9s de la comparaison (liste ferm\u00e9e) : `metadata$horodatage`, `metadata$duree_sec`, `metadata$version_R` (ex\u00e9cution) et `metadata$activite_perequation` (ajout\u00e9 par A5 ; son absence avant, sa pr\u00e9sence et sa valeur apr\u00e8s sont contr\u00f4l\u00e9es).",
  "",
  "\u00c0 la date du texte 2026/269, les deux moteurs re\u00e7oivent `reassurance_np = TRUE` (primes nettes) et `cdd_qualifiante = FALSE` (r\u00e9serve).",
  "",
  "## 2. Annexe XIV, segment 1",
  "",
  "Le \u03c3 standard saisi est celui du r\u00e8glement d'ex\u00e9cution (UE) 2015/2013 (2,7 % pour les primes, 5 % pour la r\u00e9serve).",
  "",
  entete,
  vapply(R_XIV1, function(r) ligne_cas(r, code_motif(r)), ""),
  "",
  "Primes brutes et nettes donnent les m\u00eames valeurs parce que les m\u00eames s\u00e9ries de test servent aux deux et que le facteur NP vaut 1 en XIV-1 sous les deux textes ; ce sont des jeux de test (T = 8), non des donn\u00e9es d'entreprise.",
  "",
  "## 3. Motifs de refus (texte du moteur, identique sur tous les cas XIV-1)",
  "",
  paste0("- **M", seq_along(c(motifs_sans, motifs_vrai)), "** : ", c(motifs_sans, motifs_vrai)),
  "",
  "## 4. Hors XIV-1",
  "",
  "La grille de 40 cas de la revue finale d'A5 (4 variantes \u00d7 5 lieux \u00d7 2 dates) n'a pas de script versionn\u00e9 et ses lieux ne sont pas nomm\u00e9s : ceux-ci sont choisis par le script.",
  "",
  entete,
  vapply(R_HORS, function(r) ligne_cas(r, code_motif(r)), ""),
  "",
  "## 5. Cas n\u00e9gatifs ex\u00e9cut\u00e9s",
  "",
  ligne_md("Alt\u00e9ration", "D\u00e9tect\u00e9e"), ligne_md("---", "---"),
  vapply(names(NEGATIFS), function(n) ligne_md(n, oui(negatifs_ok[[n]])), ""),
  "",
  if (length(echecs)) c("## \u00c9checs", "", paste("-", echecs), ""),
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
