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
#    ou non ; deux dates) : objet complet identical() au moteur avant,
#    parametre_final identical() a v400 ; objets PRODUITS PAR v400, enregistres
#    et relus, acceptes par engine_parametre_standard(), engine_derogations()
#    et rapport_html(), les deux tables identical() a celles que rend v400 ;
#    refus maintenus ; valeurs rendues par engine_valider_declarations() ; les
#    cas de tests/reference/.
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou vide ; nombre
#  de cas imprime, compare au nombre attendu ; cas negatifs executes, qui
#  doivent etre detectes par les memes fonctions de jugement.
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

# --- Jugements (vecteur des motifs d'echec, vide si l'attendu est tenu) --------
n_feuilles <- function(r) length(unlist(r, use.names = FALSE))
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
motif_refus <- function(r)
  if (isFALSE(r$ok) && is.null(r$parametre_final) && length(r$validation$erreurs)) r$validation$erreurs else NULL
sigma_de <- function(r) r$parametre_final$sigma_usp
terme_estime <- function(r) r$parametre_final$sigma_estime
# Partie 1.
juger_change <- function(neuf, faux_v400, methode, T, refus) {
  if (!rendu(neuf) || !rendu(faux_v400)) return("pas de sigma_USP rendu")
  e <- character(0)
  if (length(refus) != 4L || any(vapply(refus, is.null, logical(1))))
    e <- c(e, "un moteur anterieur ne refuse pas")
  c0 <- CREDIBILITE[[as.character(T)]]
  acte <- SIGMA_ACTE[[methode]]; annexe <- SIGMA_ANNEXE[[methode]]
  if (!identical(neuf$parametre_final$credibilite, c0)) e <- c(e, "c inattendu")
  if (!identical(neuf$parametre_final$sigma_standard, acte)) e <- c(e, "sigma standard inattendu")
  if (!identical(faux_v400$parametre_final$sigma_standard, annexe)) e <- c(e, "sigma de l'annexe inattendu")
  if (!identical(terme_estime(neuf), terme_estime(faux_v400))) e <- c(e, "terme estime different")
  if (abs(sigma_de(neuf) - (c0 * terme_estime(faux_v400) + (1 - c0) * acte)) > TOL) e <- c(e, "formule")
  if (abs(sigma_de(neuf) - sigma_de(faux_v400) - (1 - c0) * (acte - annexe)) > TOL) e <- c(e, "ecart")
  e
}
# Partie 3 : objet complet contre la tete d'avant #670, parametre_final contre
# v4.0.0.
juger_inchange <- function(r_v400, r_avant, r_apres) {
  if (is.null(r_v400) || is.null(r_avant) || is.null(r_apres)) return("resultat NULL")
  if (!rendu(r_v400) || !rendu(r_avant) || !rendu(r_apres)) return("pas de sigma_USP rendu")
  if (n_feuilles(r_avant) < 1000L || !length(r_v400$parametre_final)) return("resultat presque vide")
  c(if (!identical(OT$nettoyer(r_avant), OT$nettoyer(r_apres))) "objet complet different de la tete",
    if (!identical(r_v400$parametre_final, r_apres$parametre_final)) "parametre_final different de v4.0.0")
}
# Objet produit par v4.0.0, enregistre et relu, donne aux fonctions de trace
# et au rapport fige du moteur `moteur` ; tables de reference : celles que
# v4.0.0 rend pour l'objet d'origine (distinct de `objet` dans les seuls cas
# negatifs).
juger_relu <- function(objet, moteur, origine = objet) {
  if (is.null(objet) || !rendu(objet)) return("objet absent ou sans sigma_USP")
  f <- tempfile(fileext = ".rds"); h <- tempfile(fileext = ".html")
  on.exit(unlink(c(f, h)))
  saveRDS(objet, f)
  o <- readRDS(f)
  lire <- function(expr) tryCatch(expr, error = function(e) conditionMessage(e))
  p <- lire(moteur$engine_parametre_standard(o)); d <- lire(moteur$engine_derogations(o))
  p0 <- V400$engine_parametre_standard(origine); d0 <- V400$engine_derogations(origine)
  x <- lire({ moteur$rapport_html(o, NULL, h, interactif = FALSE); TRUE })
  c(if (!is.data.frame(p) || nrow(p) < 10L) paste("trace refusee :", p[1L])
    else if (!identical(p, p0)) "table du parametre standard differente",
    if (!is.data.frame(d)) paste("derogations refusees :", d[1L])
    else if (!identical(d, d0)) "derogations differentes",
    if (!isTRUE(x)) paste("rapport fige refuse :", x)
    else if (!isTRUE(file.size(h) > 10000)) "rapport fige vide")
}
juger_refus <- function(r, marque) {
  m <- motif_refus(r)
  if (is.null(m)) return("pas de refus")
  if (length(m) != 1L || !grepl(marque, m, fixed = TRUE)) "motif inattendu" else character(0)
}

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
  refus <- list(motif_refus(u(V400, TRUE)), motif_refus(u(AVANT, TRUE)),
                motif_refus(u(V400, "entierement")), motif_refus(u(AVANT, "entierement")))
  neuf <- u(APRES, "entierement"); faux <- u(V400, FALSE); faux_apres <- u(APRES, FALSE)
  methode <- VARIANTES[[k$variante]]$methode
  liees <- if (k$T == 8L) {
    ta <- APRES$engine_table_tests(faux_apres); tb <- APRES$engine_table_tests(neuf)
    cols <- names(ta)[!mapply(identical, ta, tb[names(ta)])]
    diag <- do.call(rbind, lapply(cols, function(co) {
      i <- which(!mapply(identical, ta[[co]], tb[[co]]))
      data.frame(test = ta$test[i], colonne = co, faux = ta[[co]][i], neuf = tb[[co]][i],
                 stringsAsFactors = FALSE)
    }))
    ic <- function(r) unlist(r$ic_bootstrap)
    list(n_lignes = nrow(ta), memes_lignes = identical(ta$test, tb$test), colonnes = cols, diag = diag,
         verdicts = identical(ta$verdict, tb$verdict),
         p = identical(ta[grep("^p_", names(ta))], tb[grep("^p_", names(ta))]),
         n_col_p = length(grep("^p_", names(ta))),
         ic = rbind(ic(faux_apres), ic(neuf)),
         variation = c(faux_apres$parametre_final$variation_relative, neuf$parametre_final$variation_relative),
         elements = names(neuf)[!mapply(identical, neuf, faux_apres[names(neuf)])])
  }
  list(cas = k, methode = methode, sigma = sigma_de(neuf), annexe = sigma_de(faux),
       est = terme_estime(neuf), c = neuf$parametre_final$credibilite,
       liees = liees, echecs = juger_change(neuf, faux, methode, k$T, refus))
})
juger_liees <- function(l, methode, ecart) {
  if (is.null(l) || !isTRUE(l$n_lignes > 10L) || !isTRUE(l$n_col_p > 3L)) return("table de tests vide")
  c(if (!l$memes_lignes) "lignes differentes", if (!l$verdicts) "verdicts differents",
    if (!l$p) "p-values differentes",
    if (!identical(l$colonnes, if (methode == "reserve2") character(0) else "estimation"))
      "colonnes changees inattendues",
    if (!is.numeric(l$ic) || !identical(ncol(l$ic), 5L) || any(abs(l$ic[2L, ] - l$ic[1L, ] - ecart) > TOL))
      "intervalle non translate")
}
E2 <- unlist(lapply(Filter(function(r) r$cas$T == 8L, R1), function(r)
  paste(r$cas$nom, juger_liees(r$liees, r$methode, r$sigma - r$annexe), sep = " -- ", recycle0 = TRUE)))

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
       inchange = juger_inchange(o, a, b), relu = juger_relu(o, APRES), echecs = character(0))
})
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
  list(cas = k, echecs = c(juger_refus(u(APRES), k$marque),
                           if (is.null(motif_refus(u(V400)))) "v4.0.0 ne refuse pas"))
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
    n_decl <- n_decl + 1L
    h <- if (a$ok) names(a) else setdiff(names(a), "erreurs")
    ok <- length(a) == 11L && identical(names(b)[seq_along(a)], names(a)) && identical(a[h], b[h])
    if (a$ok) {
      x <- g(AVANT, "usp_parametre_standard"); y <- g(APRES, "usp_parametre_standard")
      ok <- ok && length(x) > 15L && identical(x, y[seq_along(x)])
    }
    if (!ok) e_decl <- c(e_decl, paste(v$methode, APRES$SEGMENTS$cle[i], d, format(p)))
  }

# References versionnees, moteur de l'arbre de travail (celui que charge
# outils_tests.R).
if (!identical(md5(file.path(OT$RACINE, "R", "engine.R")), MD5_APRES)) rx_refuser("moteur modifie en cours de route")
RF <- executer(lapply(names(OT$CAS), function(n) list(nom = n)), function(k) {
  ref <- readRDS(OT$chemin_reference(k$nom))
  cmp <- OT$comparer_objets(OT$neutraliser_instables(ref),
                            OT$neutraliser_instables(OT$executer_cas(k$nom)), tol = OT$TOLERANCE)
  list(nom = k$nom, n = cmp$n_feuilles, max = cmp$ecart_max,
       echecs = if (!isTRUE(cmp$conforme) || cmp$n_feuilles < 1000L) "non conforme" else character(0))
})

# --- Cas negatifs executes (Q-79-5) --------------------------------------------
d1 <- names(DATES)[1L]; pb <- "Primes, brutes"
n_v400 <- appel(V400, pb, XIV1, d1, FALSE); n_avant <- appel(AVANT, pb, XIV1, d1, FALSE)
n_faux <- appel(APRES, pb, XIV1, d1, FALSE); n_neuf <- appel(APRES, pb, XIV1, d1, "entierement")
n_refus <- rep(list("refus"), 4L)
temoin <- !length(juger_inchange(n_v400, n_avant, n_faux)) && !length(juger_relu(n_v400, APRES)) &&
  !length(juger_change(n_neuf, n_v400, "premium", 8L, n_refus))
mutant <- function(...) {
  e <- charger(F_APRES); s <- list(...)
  for (n in names(s)) assign(n, s[[n]], envir = environment(e$run_engine))
  e
}
table_mutee <- function(primes, reserve) {
  t <- APRES$SYSTEMES_PEREQUATION; t$sigma_primes <- primes; t$sigma_reserve <- reserve; t
}
PERMUTE <- mutant(SYSTEMES_PEREQUATION = table_mutee(0.05, 0.027))
NAIF <- mutant(.engine_etat_perequation = function(v, relu = FALSE)
  if (is.character(v)) "entierement" else NA_character_)
sans_champ <- n_v400; sans_champ$metadata$activite_perequation <- NULL
alt <- n_faux; alt$bootstrap$sigma_boot[1L] <- alt$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)
alt_s <- n_faux; alt_s$parametre_final$sigma_usp <- sigma_de(alt_s) * (1 + 2 * .Machine$double.eps)
l8 <- R1[[1L]]$liees; l_v <- l8; l_v$verdicts <- FALSE; l_ic <- l8; l_ic$ic[2L, 1L] <- l_ic$ic[2L, 1L] + 1e-9
NEGATIFS <- list(
  "Une r\u00e9plication du r\u00e9sultat FALSE d\u00e9cal\u00e9e de deux \u00e9carts machine" =
    identical(juger_inchange(n_v400, n_avant, alt), "objet complet different de la tete"),
  "\u03c3_USP du r\u00e9sultat FALSE d\u00e9cal\u00e9 de deux \u00e9carts machine" =
    length(juger_inchange(n_v400, n_avant, alt_s)) == 2L,
  "R\u00e9sultats NULL, puis refus, donn\u00e9s au jugement d'identit\u00e9" =
    identical(juger_inchange(NULL, NULL, NULL), "resultat NULL") &&
    identical(juger_inchange(n_v400, n_avant, appel(APRES, pb, XIV1, d1, TRUE)), "pas de sigma_USP rendu"),
  "Table de l'acte aux valeurs permut\u00e9es (0,05 en primes, 0,027 en r\u00e9serve), primes et r\u00e9serves" =
    all(vapply(names(VARIANTES), function(v) all(c("sigma standard inattendu", "formule", "ecart") %in%
      juger_change(appel(PERMUTE, v, XIV1, d1, "entierement"), appel(V400, v, XIV1, d1, FALSE),
                   VARIANTES[[v]]$methode, 8L, n_refus)), logical(1))),
  "R\u00e9sultat FALSE pris pour \u00ab enti\u00e8rement \u00bb" =
    "sigma standard inattendu" %in% juger_change(n_faux, n_v400, "premium", 8L, n_refus),
  "Un moteur ant\u00e9rieur qui ne refuserait pas" =
    "un moteur anterieur ne refuse pas" %in%
      juger_change(n_neuf, n_v400, "premium", 8L, list("refus", "refus", NULL, "refus")),
  "Objet 4.0.0 priv\u00e9 de son champ `activite_perequation`" =
    sum(grepl("activite_perequation absent ou invalide", juger_relu(sans_champ, APRES, n_v400),
              fixed = TRUE)) == 3L,
  "Moteur nouveau qui ne reconna\u00eetrait plus un champ logique" = length(juger_relu(n_v400, NAIF)) == 3L,
  "Verdict chang\u00e9, puis borne d'intervalle d\u00e9cal\u00e9e de 1e-9" =
    "verdicts differents" %in% juger_liees(l_v, "premium", -0.00437) &&
    identical(juger_liees(l_ic, "premium", -0.00437), "intervalle non translate"),
  "Calcul abouti donn\u00e9 au jugement des refus, puis refus d'un autre motif" =
    identical(juger_refus(n_faux, "(activite_perequation"), "pas de refus") &&
    identical(juger_refus(appel(APRES, pb, XIV1, d1, TRUE), "\"en_partie\")"), "motif inattendu"))
negatifs_ok <- vapply(NEGATIFS, isTRUE, logical(1))

# --- Controles d'ensemble ------------------------------------------------------
noms_echecs <- function(liste, champ) unlist(lapply(liste, function(r)
  paste(r$cas$nom, r[[champ]], sep = " -- ", recycle0 = TRUE)))
tenus <- function(liste, champ = "echecs") sum(vapply(liste, function(r) !length(r[[champ]]), logical(1)))
echecs <- c(noms_echecs(R1, "echecs"), E2, noms_echecs(R3, "inchange"), noms_echecs(R3, "relu"),
            noms_echecs(RR, "echecs"), e_decl,
            unlist(lapply(RF, function(r) paste(r$nom, r$echecs, sep = " -- ", recycle0 = TRUE))))
feuilles <- vapply(R3, `[[`, numeric(1), "n")
OK <- !length(echecs) && temoin && length(negatifs_ok) == 10L && all(negatifs_ok) &&
  length(R1) == 14L && length(R3) == 136L && length(RR) == 48L && n_decl == 384L &&
  length(RF) == 7L && all(feuilles > 1000)
condition <- !length(noms_echecs(R3, "inchange")) && !length(noms_echecs(R3, "relu")) &&
  !length(noms_echecs(RR, "echecs")) && !length(e_decl)

# --- Mise en forme -------------------------------------------------------------
ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
duree <- as.numeric(difftime(Sys.time(), t_debut, units = "secs"))
R8 <- Filter(function(r) r$cas$T == 8L && r$cas$date == d1, R1)
diagnostics <- unlist(lapply(R8, function(r) if (!is.null(r$liees$diag)) vapply(seq_len(nrow(r$liees$diag)),
  function(i) ligne_md(r$cas$variante, r$liees$diag$test[i], court(r$liees$diag$faux[i]),
                       court(r$liees$diag$neuf[i])), "")))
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
  "**VISA DEMAND\u00c9 au mainteneur. Aucun visa n'a encore \u00e9t\u00e9 donn\u00e9 sur les \u03c3_USP ci-dessous.**",
  "",
  "## En bref",
  "",
  "**Ce qui change.** Pour le segment 1 de l'annexe XIV (frais m\u00e9dicaux et r\u00e9assurance proportionnelle), l'outil refusait tout calcul d\u00e8s que l'activit\u00e9 \u00e9tait d\u00e9clar\u00e9e soumise \u00e0 un syst\u00e8me de p\u00e9r\u00e9quation. Il rend maintenant un \u03c3_USP si l'activit\u00e9 est d\u00e9clar\u00e9e **enti\u00e8rement** soumise. Le param\u00e8tre standard du m\u00e9lange est alors celui du r\u00e8glement d'ex\u00e9cution (UE) 2015/2013 : 2,7 % pour les primes et 5 % pour la r\u00e9serve, au lieu de 5 % et 5,7 % \u00e0 l'annexe XIV.",
  "",
  "**Ce qui ne change pas.** Une activit\u00e9 non soumise garde exactement son r\u00e9sultat. Sans d\u00e9claration, avec l'ancienne r\u00e9ponse TRUE, ou pour une activit\u00e9 soumise en partie seulement, l'outil refuse toujours. Aucun autre segment n'est touch\u00e9. Les verdicts et les p-values sont ceux du calcul fait avec l'annexe XIV.",
  "",
  "**Comment lire les \u00e9carts.** \u00c0 T = 8, \u22120,00437 en primes et \u22120,00133 en r\u00e9serve comparent le nouveau \u03c3_USP au calcul fait avec l'annexe XIV. Ils **ne se comparent pas \u00e0 la version 4.0.0, qui refusait** : le changement soumis au visa est \u00ab refus \u2192 \u03c3_USP \u00bb. Ces \u00e9carts ne d\u00e9pendent pas des donn\u00e9es : ils ne tiennent qu'au risque (primes ou r\u00e9serve) et \u00e0 T, par le facteur de cr\u00e9dibilit\u00e9 c. Ils sont plus grands quand T est plus petit (partie 1) et nuls d\u00e8s T = 10, o\u00f9 c = 1.",
  "",
  "**Point d'attention.** L'outil ne peut pas v\u00e9rifier la d\u00e9claration. Faite \u00e0 tort, elle abaisse \u03c3_USP des m\u00eames montants, plus grands encore si T est inf\u00e9rieur \u00e0 8 ; le r\u00e9sultat porte un avertissement.",
  "",
  sprintf("**Condition de la version 4.1.0** (tout appel et tout objet valables sous 4.0.0 le restent, avec le m\u00eame \u03c3_USP) : **%s** (partie 3).",
          if (condition) "tenue" else "NON TENUE"),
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
  vapply(R8, function(r) ligne_md(r$cas$variante, r$liees$n_lignes, oui(r$liees$verdicts), oui(r$liees$p),
    if (length(r$liees$colonnes)) paste0("`", r$liees$colonnes, "`", collapse = ", ") else "aucune",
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
    ligne_md(r$cas$variante, "annexe XIV", fmt(r$liees$ic[1L, ], 6)),
    ligne_md(r$cas$variante, "enti\u00e8rement soumise", fmt(r$liees$ic[2L, ], 6))))),
  "",
  sprintf("Contr\u00f4les tenus aux deux dates : %s.", oui(!length(E2))),
  "",
  "## 3. Non-changements et condition de la version 4.1.0",
  "",
  "Colonne \u00ab identiques \u00bb : objet complet `identical()` au moteur d'avant #670, hors horodatage, dur\u00e9e et version de R, **et** `parametre_final` (donc \u03c3_USP) `identical()` \u00e0 la version 4.0.0. Colonne \u00ab relus \u00bb : objet **produit par la version 4.0.0**, enregistr\u00e9, relu par le moteur nouveau ; `engine_parametre_standard()`, `engine_derogations()` et `rapport_html()` l'acceptent, et les deux tables sont `identical()` \u00e0 celles de la version 4.0.0.",
  "",
  entete("Segment", "Date (texte)", "D\u00e9claration", "Cas", "Identiques", "Relus"),
  lignes_3,
  ligne_md("**Total**", "", "", length(R3), tenus(R3, "inchange"), tenus(R3, "relu")),
  "",
  "L'objet complet n'est pas compar\u00e9 \u00e0 la version 4.0.0 : il en diff\u00e8re d\u00e9j\u00e0 avant #670 (verdict de Bartels et plusieurs `detail` depuis B4), ce que le mainteneur a accept\u00e9 (ADR 0024, \u00ab Condition de la version 4.1.0 \u00bb).",
  "",
  entete("Autre contr\u00f4le", "R\u00e9sultat"),
  ligne_md("Refus en XIV-1 : sans d\u00e9claration, TRUE, `\"en_partie\"` ; \u03c3 standard saisi ou non ; deux dates (la version 4.0.0 refuse aussi)",
           sprintf("%d / %d cas", tenus(RR), length(RR))),
  ligne_md("`engine_valider_declarations()` et `usp_parametre_standard()` : \u00e9l\u00e9ments d'avant #670 `identical()`, en t\u00eate, pour les trois d\u00e9clarations d\u00e9j\u00e0 admises (4 variantes \u00d7 16 segments \u00d7 2 textes ; texte des motifs de refus except\u00e9)",
           sprintf("%d / %d cas", n_decl - length(e_decl), n_decl)),
  ligne_md(sprintf("R\u00e9f\u00e9rences de `tests/reference/` conformes sans patch (seuil %g ; \u00e9cart maximal %s)",
                   OT$TOLERANCE, court(max(vapply(RF, `[[`, numeric(1), "max")))),
           sprintf("%d / %d", tenus(RF), length(RF))),
  ligne_md("Feuilles par objet compar\u00e9 (aucun vide)",
           sprintf("de %d \u00e0 %d", as.integer(min(feuilles)), as.integer(max(feuilles)))),
  ligne_md("T\u00e9moin des cas n\u00e9gatifs (r\u00e9sultats non alt\u00e9r\u00e9s jug\u00e9s conformes)", oui(temoin)),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s", sprintf("%d / %d", sum(negatifs_ok), length(negatifs_ok))),
  "",
  "Cas n\u00e9gatifs ex\u00e9cut\u00e9s, jug\u00e9s par les m\u00eames fonctions que les contr\u00f4les :",
  "",
  entete("Alt\u00e9ration", "D\u00e9tect\u00e9e"),
  vapply(names(NEGATIFS), function(n) ligne_md(n, oui(negatifs_ok[[n]])), ""),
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
