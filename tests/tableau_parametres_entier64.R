###############################################################################
#  tests/tableau_parametres_entier64.R  --  TABLEAU AVANT / APRES DE L'ISSUE
#  #771 : profondeur T et marges delta_equiv et theta_equiv de classe integer64
#  (paquet bit64) refusees en appel direct
#
#  OUTIL HORS CI, sur le modele de tests/tableau_series_ts.R et de
#  tests/tableau_lecture_fichiers.R : ni batterie de tests, ni generateur de
#  references ; lance ni par la CI, ni par test_unitaires.R. R base + stats ;
#  tools::md5sum(), parallel (livres avec R). Il ne modifie ni R/, ni app.R, ni
#  tests/reference/. Fichier source ASCII ; sortie en UTF-8.
#
#  Moteurs :
#    avant : R/engine.R du commit AVANT, extrait par "git show" et controle par
#            MD5_AVANT, sans quoi le script s'arrete. AVANT est le commit qui
#            precede celui de #771 : le recaler, avec MD5_AVANT, sur le commit
#            d'entree de #764 dans la branche de travail (skill
#            verifier-reproductibilite, visas groupes). --avant SHA --md5-avant
#            MD5, toujours ensemble, remplacent les deux constantes ;
#    apres : R/engine.R de l'arbre de travail, md5 imprime ; refuse s'il est
#            celui d'avant. Le releve vaut pour ce md5 seul.
#
#  Types de cas (champ type de CAS_771), une fonction de jugement chacun :
#    retrait  : calcul avant, refus apres au motif exact ; effet declare et
#               controle contre le calcul des memes valeurs en nombres
#               ordinaires : "sigma" (sigma_USP d'avant different), "tost" (meme
#               sigma_USP, p du TOST differente), "juste" (les deux egaux au bit).
#               "tost" : la p d'avant est aussi recalculee selon sa cause,
#               bit64 non charge, marge nulle ; charge, constante estimee a sans
#               ses decimales (les sommes a + Delta, a - Delta sont des integer64) ;
#    theta    : theta_equiv = 1, hors de 0 < theta < 1, calculee avant, refusee
#               apres ; le meme nombre ordinaire est refuse avant et apres ;
#    motif    : refus avant et apres, motif d'apres exact ;
#    inchange : nombres ordinaires, objets identical() avant et apres.
#  Voies : run_engine() ; "charger", deux fichiers lus par usp_charger() avec T,
#  puis run_engine() sur la serie rendue.
#  integer64 est simule par tests/outils_classes_simulees.R, qui dit ce qui a ete
#  verifie contre le vrai paquet : bit64 "charge", methodes S3 posees ; "non
#  charge", objet sans methode.
#
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou presque vide ;
#  nombre de cas compare au nombre attendu ; chaque motif de jugement a au moins
#  un cas negatif execute par la meme fonction, dont les motifs rendus sont
#  compares exactement a l'attendu.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_parametres_entier64.R [--avant SHA --md5-avant MD5]
#          [--coeurs N] [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les controles
#  passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code de sortie 0
#  ou 1. L'historique git doit contenir le commit d'avant.
###############################################################################

AVANT     <- "588a9a28110d73207f02f03a5af9b9c3dd658a0a"  # a recaler : commit d'entree de #764
MD5_AVANT <- "24daec703d0d5fb699e14cceff8c266b"          # md5 de son R/engine.R

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Options -------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
refuser <- function(...) { message("REFUS : ", ...); quit(status = 1L) }
OPT <- local({
  o <- list(); i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (!is.null(o[[a]])) refuser("option ", a, " donnee plusieurs fois")
    if (a %in% c("--avant", "--md5-avant", "--coeurs", "--sortie")) {
      if (i == length(ARGS) || startsWith(ARGS[i + 1L], "--")) refuser("option ", a, " sans valeur")
      o[[a]] <- ARGS[i + 1L]; i <- i + 2L
    } else if (identical(a, "--remplacer")) { o[[a]] <- TRUE; i <- i + 1L }
    else refuser("option inconnue : ", a)
  }
  o
})
SORTIE <- OPT[["--sortie"]]
if (is.null(OPT[["--avant"]]) != is.null(OPT[["--md5-avant"]]))
  refuser("--avant et --md5-avant se donnent ensemble")
if (!is.null(OPT[["--remplacer"]]) && is.null(SORTIE)) refuser("--remplacer : reserve a --sortie")
if (!is.null(OPT[["--avant"]])) { AVANT <- OPT[["--avant"]]; MD5_AVANT <- OPT[["--md5-avant"]] }
if (!grepl("^[0-9a-f]{40}$", AVANT)) refuser("commit d'avant : SHA complet (40 caracteres) attendu")
if (!grepl("^[0-9a-f]{32}$", MD5_AVANT)) refuser("md5 d'avant : 32 caracteres attendus")
COEURS <- if (is.null(OPT[["--coeurs"]])) min(4L, parallel::detectCores(), na.rm = TRUE) else
  suppressWarnings(as.integer(OPT[["--coeurs"]]))
if (is.na(COEURS) || COEURS < 1L) refuser("--coeurs : entier au moins egal a 1 attendu")
if (.Platform$OS.type == "windows") COEURS <- 1L

OT <- new.env(parent = globalenv())
sys.source(if (file.exists("tests/outils_tests.R")) "tests/outils_tests.R" else "outils_tests.R",
           envir = OT)
RACINE <- OT$RACINE
source(file.path(RACINE, "R", "charger_moteur.R"), local = TRUE)
source(file.path(RACINE, "tests", "outils_classes_simulees.R"), local = TRUE)
md5 <- function(f) unname(tools::md5sum(f))
if (!is.null(SORTIE)) {
  if (!dir.exists(dirname(SORTIE))) refuser("dossier de --sortie introuvable : ", dirname(SORTIE))
  invisible(OT$garde_ecrasement(SORTIE, isTRUE(OPT[["--remplacer"]]), RACINE))
}

# --- Moteurs -----------------------------------------------------------------------
F_AVANT <- tempfile("engine_avant_", fileext = ".R")
F_APRES <- file.path(RACINE, "R", "engine.R")
local({
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show", shQuote(paste0(AVANT, ":R/engine.R"))),
                                   stdout = F_AVANT, stderr = FALSE))
  if (!identical(as.integer(code), 0L)) refuser("git show ", AVANT, ":R/engine.R a echoue (clone superficiel ?)")
  if (!identical(md5(F_AVANT), MD5_AVANT)) refuser("md5 du moteur d'avant : ", md5(F_AVANT), " au lieu de ", MD5_AVANT)
})
MD5_APRES <- md5(F_APRES)
if (identical(MD5_APRES, MD5_AVANT)) refuser("le moteur de l'arbre de travail est celui d'avant")
charger <- function(f) { e <- new.env(parent = globalenv()); charger_moteur(f, dans = e); e }
MOTEURS <- list(avant = charger(F_AVANT), apres = charger(F_APRES))

# --- Cas ---------------------------------------------------------------------------
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
B_MESURE <- 99L          # reduit (999 au dossier) : ni sigma_USP ni la p du TOST n'en dependent
N_FEUILLES_MIN <- 1000L  # sous ce nombre de feuilles, resultat presque vide
don <- function(n) utils::read.csv(file.path(RACINE, "tests", "donnees", n))
JEUX <- list(bord = don("donnees_ln.csv"), interieur = don("donnees_ln_interieur.csv"))
NOM_JEU <- c(bord = "`donnees_ln.csv`", interieur = "`donnees_ln_interieur.csv`")
TRIANGLE <- unname(as.matrix(don("triangle_mw.csv")[, -1L]))
i64 <- simuler_integer64
motif64 <- function(objet, nom) MOTEURS$apres$.engine_motif_parametre_entier64(objet, nom)
M_T <- paste(motif64("Profondeur T", "T"), "La serie n'est pas tronquee.")
M_DELTA <- motif64("Marge Delta du test d'equivalence (delta_equiv)", "delta_equiv")
m_theta <- function(v) sprintf("Marge theta du test d'equivalence (theta_equiv) = %s : un nombre fini, 0 < theta < 1 (fraction de la perte moyenne), est attendu.",
                               MOTEURS$apres$.engine_saisie_lisible(v))
# args : arguments de run_engine() ; simple : nom du cas "inchange" aux memes
# valeurs en nombres ordinaires ; charge : methodes de bit64 posees.
cas <- function(type, args = list(), jeu = "bord", methode = "premium", voie = "run_engine", charge = TRUE, ...)
  list(type = type, args = args, jeu = jeu, methode = methode, voie = voie, charge = charge, ...)
retrait <- function(effet, simple, motif, ...) cas("retrait", effet = effet, simple = simple, motif = motif, ...)
CAS_771 <- list(
  # Nombres ordinaires.
  tout = cas("inchange"), T6 = cas("inchange", list(T = 6)), T6L = cas("inchange", list(T = 6L)), T8 = cas("inchange", list(T = 8)),
  T5 = cas("inchange", list(T = 5)), D9 = cas("inchange", list(delta_equiv = 9)), D9L = cas("inchange", list(delta_equiv = 9L)),
  D20 = cas("inchange", list(delta_equiv = 20)), T6D9 = cas("inchange", list(T = 6, delta_equiv = 9)),
  r1_T6 = cas("inchange", list(T = 6), methode = "reserve1"), r1_D9 = cas("inchange", list(delta_equiv = 9), methode = "reserve1"),
  int_tout = cas("inchange", jeu = "interieur"), int_T6 = cas("inchange", list(T = 6), "interieur"),
  int_D9 = cas("inchange", list(delta_equiv = 9), "interieur"), ch_T6 = cas("inchange", list(T = 6), voie = "charger"),
  tri = cas("inchange", methode = "reserve2"),
  # T : avant, ignore.
  T6_64 = retrait("sigma", "T6", M_T, list(T = i64(6))),
  T5_64 = retrait("sigma", "T5", M_T, list(T = i64(5))),
  r1_T6_64 = retrait("sigma", "r1_T6", M_T, list(T = i64(6)), methode = "reserve1"),
  int_T6_64 = retrait("sigma", "int_T6", M_T, list(T = i64(6)), "interieur"),
  ch_T6_64 = retrait("sigma", "ch_T6", M_T, list(T = i64(6)), voie = "charger"),
  T8_64 = retrait("juste", "T8", M_T, list(T = i64(8))),
  # Marge Delta : avant, p du TOST fausse, pour une cause qui depend de bit64.
  D9_64 = retrait("tost", "D9", M_DELTA, list(delta_equiv = i64(9))),
  D9_64n = retrait("tost", "D9", M_DELTA, list(delta_equiv = i64(9)), charge = FALSE),
  D20_64 = retrait("tost", "D20", M_DELTA, list(delta_equiv = i64(20))),
  r1_D9_64 = retrait("tost", "r1_D9", M_DELTA, list(delta_equiv = i64(9)), methode = "reserve1"),
  int_D9_64 = retrait("tost", "int_D9", M_DELTA, list(delta_equiv = i64(9)), "interieur"),
  int_D9_64n = retrait("tost", "int_D9", M_DELTA, list(delta_equiv = i64(9)), "interieur", charge = FALSE),
  # Marge theta : avant, 1 accepte et tenu pour presque nul, bit64 non charge.
  TH1 = cas("simple_theta", list(theta_equiv = 1)), int_TH1 = cas("simple_theta", list(theta_equiv = 1), "interieur"),
  TH1_64n = cas("theta", list(theta_equiv = i64(1)), charge = FALSE, simple = "TH1", defaut = "tout"),
  int_TH1_64n = cas("theta", list(theta_equiv = i64(1)), "interieur", charge = FALSE, simple = "int_TH1", defaut = "int_tout"),
  # Deja refuses.
  T6_64n = cas("motif", list(T = i64(6)), charge = FALSE, motif = M_T),
  ch_T6_64n = cas("motif", list(T = i64(6)), voie = "charger", charge = FALSE, motif = M_T),
  T12_64 = cas("motif", list(T = i64(12)), motif = M_T))

# Essai d'un cas par un moteur : list(ok, resultat, T, sigma, p, verdict, motif).
# p et verdict : ligne du TOST. motif : motifs de la validation, ou message de
# l'erreur (usp_charger()).
essayer <- function(m, k) {
  r <- list(ok = FALSE, resultat = NULL, T = NA_integer_, sigma = NA_real_, p = NA_real_, verdict = NA_character_, motif = character(0),
            intercepte = FALSE)
  d <- JEUX[[k$jeu]]; a <- k$args
  calcul <- function() {
    x <- d$xt; y <- d$yt
    if (k$voie == "charger") {
      f <- tempfile(c("x", "y"), fileext = ".csv"); on.exit(unlink(f))
      writeLines(sprintf("%.17g", x), f[1L]); writeLines(sprintf("%.17g", y), f[2L])
      s <- m$usp_charger(f[1L], f[2L], T = a$T); x <- s$x; y <- s$y; a$T <- NULL
    }
    commun <- list(methode = k$methode, segment = 1, annexe = "II", B = B_MESURE, seed = GRAINE, date_reference = OT$DATE_REFERENCE_TESTS)
    do.call(m$run_engine, c(commun, a, if (k$methode == "reserve2") list(triangle = TRIANGLE) else list(xt = x, yt = y),
                            if (k$methode == "premium") list(nature_donnees = "brutes")))
  }
  z <- tryCatch(suppressWarnings(if (k$charge) avec_methodes(METHODES_INTEGER64, calcul()) else calcul()), error = identity)
  if (inherits(z, "error")) { r$motif <- conditionMessage(z); return(r) }
  r$ok <- isTRUE(z$ok); r["resultat"] <- list(OT$nettoyer(z)); r$intercepte <- !is.null(z$validation$erreur_r)
  if (!r$ok) { r$motif <- z$validation$erreurs; return(r) }
  r$T <- as.integer(z$metadata$T); r$sigma <- z$parametre_final$sigma_usp
  l <- Filter(function(l) grepl("TOST", l$test, fixed = TRUE), z$tests)
  if (length(l) == 1L) { r$p <- as.vector(unclass(l[[1L]]$p_asymptotique)); r$verdict <- l[[1L]]$verdict }
  r
}
noms <- names(CAS_771)
plan <- expand.grid(cas = noms, moteur = names(MOTEURS), stringsAsFactors = FALSE)
RES <- parallel::mclapply(seq_len(nrow(plan)), function(i) essayer(MOTEURS[[plan$moteur[i]]], CAS_771[[plan$cas[i]]]),
                          mc.cores = COEURS, mc.preschedule = FALSE)
if (length(RES) != nrow(plan) || !all(vapply(RES, is.list, NA))) refuser("execution d'un cas en echec")
names(RES) <- paste(plan$moteur, plan$cas)
A <- function(n) RES[[paste("avant", n)]]; P <- function(n) RES[[paste("apres", n)]]

# --- Jugements ---------------------------------------------------------------------
# motifs("motif" = condition d'echec, ...) : noms des conditions qui ne valent
# pas FALSE (TRUE, NA et resultat de longueur differente de 1 compris).
motifs <- function(...) { x <- list(...); names(x)[!vapply(x, identical, logical(1), FALSE)] }
neg <- function(attendu, obtenu) list(attendu = attendu, obtenu = as.vector(obtenu))
plein <- function(e) isTRUE(e$ok) && isTRUE(is.finite(e$sigma)) && length(unlist(e$resultat, use.names = FALSE)) >= N_FEUILLES_MIN
juger_inchange <- function(a, b) {
  e <- motifs("resultat absent ou presque vide" = !plein(a) || !plein(b))
  if (length(e)) return(e)
  motifs("objets differents" = !identical(a$resultat, b$resultat))
}
# Effet d'avant, contre ref : calcul des memes valeurs en nombres ordinaires.
effet_avant <- function(a, ref) if (!identical(a$sigma, ref$sigma)) "sigma" else if (!identical(a$p, ref$p)) "tost" else "juste"
juger_refus <- function(b, motif) motifs("calcule apres" = !identical(b$ok, FALSE), "defaut de calcul intercepte" = b$intercepte,
                                         "motif de refus inattendu" = !identical(b$motif, motif))
juger_retrait <- function(a, b, ref, effet, motif) {
  e <- motifs("calcul d'avant ou de comparaison presque vide" = !plein(a) || !plein(ref) || !is.finite(a$p) || !is.finite(ref$p))
  if (length(e)) return(e)
  c(motifs("effet d'avant autre que declare" = !identical(effet_avant(a, ref), effet)), juger_refus(b, motif))
}
juger_motif <- function(a, b, motif)
  c(motifs("calcule avant" = !identical(a$ok, FALSE), "motif inchange" = identical(a$motif, b$motif)), juger_refus(b, motif))
# p du TOST d'avant recalculee selon sa cause : constante a et erreur type du
# calcul d'apres ; d, marge employee ; a0, constante employee.
p_cause <- function(k, charge = k$charge) {
  m <- MOTEURS$apres; d <- JEUX[[k$jeu]]; aj <- m$usp_ajuster(d$xt, d$yt)
  t <- m$test_tost_intercept(aj$x, aj$y, aj$pi); n <- length(d$xt) - 2
  a0 <- if (charge) trunc(t$a) else t$a; delta <- if (charge) lire_integer64(k$args$delta_equiv) else 0
  max(stats::pt((a0 + delta) / t$se, n, lower.tail = FALSE), stats::pt((a0 - delta) / t$se, n))
}
juger_cause <- function(a, p) motifs("p d'avant autre que la cause declaree" = !(is.finite(a$p) && is.finite(p) && abs(a$p - p) <= 1e-12))
# defaut : calcul sans marge, dont le sigma_USP ne depend pas ; simple_a et
# simple_b : theta = 1 en nombre ordinaire, avant et apres.
juger_theta <- function(a, b, defaut, simple_a, simple_b, motif) {
  e <- motifs("calcul d'avant ou de comparaison presque vide" = !plein(a) || !plein(defaut) || !is.finite(a$p))
  if (length(e)) return(e)
  c(motifs("sigma_USP d'avant autre que sans marge" = !identical(a$sigma, defaut$sigma),
           "nombre ordinaire non refuse, ou motif change" = simple_a$ok || simple_b$ok || !identical(simple_a$motif, simple_b$motif) ||
             !identical(simple_b$motif, m_theta(1))),
    juger_refus(b, motif))
}
du_type <- function(t) noms[vapply(CAS_771, `[[`, "", "type") == t]
INCHANGES <- du_type("inchange"); RETRAITS <- du_type("retrait"); MOTIFS_SEULS <- du_type("motif"); THETAS <- du_type("theta")
EFFET <- vapply(CAS_771[RETRAITS], `[[`, "", "effet")
inchange <- function(n) juger_inchange(A(n), P(n))
ret <- function(n, a = A(n), b = P(n), ref = P(CAS_771[[n]]$simple), effet = CAS_771[[n]]$effet, motif = CAS_771[[n]]$motif) juger_retrait(a, b, ref, effet, motif)
mot <- function(n, a = A(n), b = P(n)) juger_motif(a, b, CAS_771[[n]]$motif)
cause <- function(n, charge = CAS_771[[n]]$charge) juger_cause(A(n), p_cause(CAS_771[[n]], charge))
theta <- function(n, a = A(n), simple = CAS_771[[n]]$simple, defaut = CAS_771[[n]]$defaut, motif = m_theta(i64(1)))
  juger_theta(a, P(n), P(defaut), A(simple), P(simple), motif)
releve <- function(ns, juge) unlist(lapply(ns, function(n) paste(n, juge(n), sep = " -- ", recycle0 = TRUE)))
BLOCS <- list(
  "T ignor\u00e9 avant, \u03c3_USP faux : refus\u00e9 apr\u00e8s" = list(n = sum(EFFET == "sigma"), attendu = 5L, echecs = releve(RETRAITS[EFFET == "sigma"], ret)),
  "T \u00e9gal au nombre d'ann\u00e9es, r\u00e9sultat juste avant : refus\u00e9 apr\u00e8s" = list(n = sum(EFFET == "juste"), attendu = 1L, echecs = releve(RETRAITS[EFFET == "juste"], ret)),
  "marge Delta, p du TOST fausse et \u03c3_USP juste avant : refus\u00e9 apr\u00e8s" = list(n = sum(EFFET == "tost"), attendu = 6L, echecs = releve(RETRAITS[EFFET == "tost"], ret)),
  "p du TOST d'avant expliqu\u00e9e : marge nulle sans `bit64`, constante sans ses d\u00e9cimales avec lui (\u00e0 1e-12)" =
    list(n = sum(EFFET == "tost"), attendu = 6L, echecs = releve(RETRAITS[EFFET == "tost"], cause)),
  "marge theta = 1, calcul\u00e9e avant : refus\u00e9 apr\u00e8s, comme le nombre ordinaire" = list(n = length(THETAS), attendu = 2L, echecs = releve(THETAS, theta)),
  "d\u00e9j\u00e0 refus\u00e9s : motif nouveau" = list(n = length(MOTIFS_SEULS), attendu = 3L, echecs = releve(MOTIFS_SEULS, mot)),
  "nombres ordinaires : objets identiques au bit" = list(n = length(INCHANGES), attendu = 16L, echecs = releve(INCHANGES, inchange)))
vide <- A("T6"); vide$resultat <- list(ok = TRUE)
NEGATIFS <- list(
  "objet r\u00e9duit, jug\u00e9 inchang\u00e9" = neg("resultat absent ou presque vide", juger_inchange(vide, vide)),
  "refus jug\u00e9 inchang\u00e9" = neg("resultat absent ou presque vide", juger_inchange(A("T6_64n"), P("T6_64n"))),
  "T ignor\u00e9, jug\u00e9 inchang\u00e9" = neg("objets differents", juger_inchange(P("T6"), A("T6_64"))),
  "entier64 calcul\u00e9 apr\u00e8s comme avant" = neg(c("calcule apres", "motif de refus inattendu"), ret("T6_64", b = A("T6_64"))),
  "T ignor\u00e9, d\u00e9clar\u00e9 juste" = neg("effet d'avant autre que declare", ret("T6_64", effet = "juste")),
  "marge Delta, d\u00e9clar\u00e9e \u00e0 \u03c3_USP faux" = neg("effet d'avant autre que declare", ret("D9_64", effet = "sigma")),
  "refus d'avant, jug\u00e9 comme un calcul" = neg("calcul d'avant ou de comparaison presque vide", ret("T6_64", a = A("T6_64n"))),
  "refus de T au motif de la marge" = neg("motif de refus inattendu", ret("T6_64", motif = M_DELTA)),
  "refus par un d\u00e9faut de calcul" = neg("defaut de calcul intercepte", ret("T6_64", b = utils::modifyList(P("T6_64"), list(intercepte = TRUE)))),
  "marge lue avec `bit64`, d\u00e9clar\u00e9e presque nulle" = neg("p d'avant autre que la cause declaree", cause("D9_64", charge = FALSE)),
  "theta, calcul d'avant d'un autre jeu" = neg("sigma_USP d'avant autre que sans marge", theta("TH1_64n", a = A("int_TH1_64n"))),
  "theta ordinaire recevable, d\u00e9clar\u00e9 refus\u00e9" = neg("nombre ordinaire non refuse, ou motif change", theta("TH1_64n", simple = "tout")),
  "calcul d'avant, jug\u00e9 d\u00e9j\u00e0 refus\u00e9" = neg("calcule avant", mot("T6_64")),
  "motif d'avant gard\u00e9" = neg(c("motif inchange", "motif de refus inattendu"), mot("T6_64n", b = A("T6_64n"))))
TEMOINS <- list(inchange("T6"), ret("T6_64"), ret("D9_64"), mot("T6_64n"), cause("D9_64"), cause("D9_64n"), theta("TH1_64n"))

motifs_ecrits <- function(e) if (is.call(e)) c(if (identical(e[[1L]], quote(motifs))) names(e)[-1L], unlist(lapply(as.list(e), motifs_ecrits)))
MOTIFS <- unique(unlist(lapply(list(juger_inchange, juger_refus, juger_retrait, juger_motif, juger_cause, juger_theta), function(f) motifs_ecrits(body(f)))))
sans_negatif <- setdiff(MOTIFS, unlist(lapply(NEGATIFS, `[[`, "attendu")))
negatifs_ok <- vapply(NEGATIFS, function(x) length(x$attendu) > 0L && identical(sort(x$attendu), sort(x$obtenu)), NA)
blocs_ok <- vapply(BLOCS, function(b) b$n > 0L && identical(as.integer(b$n), b$attendu) && !length(b$echecs), NA)
temoins_ok <- lengths(TEMOINS) == 0L
if (!identical(md5(F_APRES), MD5_APRES)) refuser("moteur modifie en cours de route")
OK <- all(blocs_ok) && all(temoins_ok) && all(negatifs_ok) && length(MOTIFS) > 0L && !length(sans_negatif)
ECHECS <- c(unlist(lapply(names(BLOCS)[!blocs_ok], function(n) c(sprintf("%s : %d cas pour %d attendus", n, BLOCS[[n]]$n, BLOCS[[n]]$attendu), BLOCS[[n]]$echecs))),
            paste("t\u00e9moin --", unlist(TEMOINS), recycle0 = TRUE),
            unlist(lapply(names(NEGATIFS)[!negatifs_ok], function(n) sprintf("cas n\u00e9gatif \u00ab %s \u00bb : rendu %s", n, paste(NEGATIFS[[n]]$obtenu, collapse = " ; ")))),
            paste("motif sans cas n\u00e9gatif --", sans_negatif, recycle0 = TRUE))

# --- Sortie ------------------------------------------------------------------------
ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
cel <- function(x, d = 4) if (!length(x) || is.na(x)) "\u2014" else trimws(formatC(x, digits = d, format = "g", decimal.mark = ","))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
libelle <- function(n) {
  k <- CAS_771[[n]]; v <- function(x) if (inherits(x, "integer64")) sprintf("as.integer64(%g)", lire_integer64(x)) else if (is.integer(x)) paste0(x, "L") else sprintf("%g", x)
  c(NOM_JEU[[k$jeu]], switch(k$methode, premium = "primes", reserve1 = "r\u00e9serve n\u00b0 1", reserve2 = "r\u00e9serve n\u00b0 2"),
    paste0(if (k$voie == "charger") "`usp_charger()`, " else "", if (!length(k$args)) "ni T ni marge" else
      paste0("`", paste(names(k$args), vapply(k$args, v, ""), sep = " = ", collapse = "`, `"), "`")))
}
paquet <- function(n) if (CAS_771[[n]]$charge) "charg\u00e9" else "non charg\u00e9"
TCOL <- c("Jeu", "M\u00e9thode", "Param\u00e8tre")
sigma <- function(e) if (isTRUE(e$ok)) cel(e$sigma, 10) else "refus\u00e9"
tost <- function(e) if (isTRUE(e$ok)) sprintf("%s, %s", cel(e$p), e$verdict) else "refus\u00e9"
verdicts_changes <- function(g) sum(vapply(RETRAITS[g], function(n) !identical(A(n)$verdict, P(CAS_771[[n]]$simple)$verdict), NA))
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
out <- c(
  "# Tableau avant / apr\u00e8s \u2014 T, delta_equiv et theta_equiv au format integer64, refus\u00e9s en appel direct (issue #771)",
  "",
  "## Ce qui change",
  "",
  "Le paquet `bit64` code les grands entiers dans un format propre, `integer64` (par exemple un d\u00e9compte lu dans une base de donn\u00e9es). Le moteur acceptait ce format, sans message, pour trois param\u00e8tres d'un appel direct :",
  "",
  "- le nombre d'ann\u00e9es T, avec `bit64` charg\u00e9 : il \u00e9tait ignor\u00e9, et toutes les ann\u00e9es \u00e9taient lues (\u03c3_USP faux, paragraphe 1) ;",
  "- la marge `delta_equiv` du test d'\u00e9quivalence (p-value fausse, paragraphe 2). Sans `bit64`, elle \u00e9tait lue comme presque nulle. Avec lui, elle \u00e9tait bien lue, mais la constante estim\u00e9e \u00e0 laquelle on l'ajoute perdait ses d\u00e9cimales ;",
  "- la marge `theta_equiv`, sans `bit64` : 1, valeur non admise, \u00e9tait accept\u00e9 et lu comme presque nul (p-value fausse, paragraphe 3).",
  "",
  "L'outil refuse maintenant ce format pour ces trois param\u00e8tres, que `bit64` soit charg\u00e9 ou non. Il le refusait d\u00e9j\u00e0 pour B, la graine, le seuil, l'\u00e9cart-type standard et le segment. Le motif de T et de `delta_equiv` dit de charger `bit64` avant de convertir la valeur : sans lui, `as.double()` rend une valeur fausse.",
  "",
  "L'application n'est pas concern\u00e9e : elle ne transmet que des nombres ordinaires. Avec des nombres ordinaires, aucun r\u00e9sultat ne change (paragraphe 5).",
  "",
  "**Le co\u00fbt** : des appels qui rendaient le bon \u03c3_USP sont refus\u00e9s aussi, une marge en `integer64` (paragraphes 2 et 3), et un T en `integer64` \u00e9gal au nombre d'ann\u00e9es fournies (derni\u00e8re ligne du paragraphe 1).",
  "",
  "## 1. Nombre d'ann\u00e9es T en `integer64`, `bit64` charg\u00e9", "",
  entete(TCOL, "Ann\u00e9es lues avant", "\u03c3_USP avant", "\u03c3_USP du m\u00eame T en nombre ordinaire", "TOST avant (p, verdict)", "TOST du m\u00eame T en nombre ordinaire", "Apr\u00e8s"),
  vapply(RETRAITS[EFFET != "tost"], function(n) { s <- P(CAS_771[[n]]$simple); a <- A(n)
    ligne_md(libelle(n), a$T, sigma(a), sigma(s), tost(a), tost(s), sigma(P(n))) }, ""), "",
  "## 2. Marge `delta_equiv` en `integer64`", "",
  entete(TCOL, "`bit64`", "\u03c3_USP avant", "TOST avant (p, verdict)", "TOST de la m\u00eame marge en nombre ordinaire", "Apr\u00e8s"),
  vapply(RETRAITS[EFFET == "tost"], function(n) ligne_md(libelle(n), paquet(n), sigma(A(n)), tost(A(n)), tost(P(CAS_771[[n]]$simple)), sigma(P(n))), ""), "",
  sprintf("Le verdict du TOST d'avant diff\u00e9rait de celui du nombre ordinaire dans %d ligne(s) du paragraphe 1 et %d ligne(s) du paragraphe 2.",
          verdicts_changes(EFFET != "tost"), verdicts_changes(EFFET == "tost")), "",
  "## 3. Marge `theta_equiv` en `integer64`, `bit64` non charg\u00e9", "",
  entete(TCOL, "\u03c3_USP avant", "TOST avant (p, verdict)", "TOST sans marge fournie (theta = 0,10)", "theta = 1 en nombre ordinaire", "Apr\u00e8s"),
  vapply(THETAS, function(n) ligne_md(libelle(n), sigma(A(n)), tost(A(n)), tost(P(CAS_771[[n]]$defaut)), sigma(P(CAS_771[[n]]$simple)), sigma(P(n))), ""), "",
  "`bit64` charg\u00e9, `theta_equiv` en `integer64` \u00e9tait d\u00e9j\u00e0 refus\u00e9e, par le m\u00eame motif (test unitaire de #771).", "",
  "## 4. D\u00e9j\u00e0 refus\u00e9s : le motif seul change", "",
  entete(TCOL, "`bit64`", "Motif avant"),
  vapply(MOTIFS_SEULS, function(n) ligne_md(libelle(n), paquet(n), paste(A(n)$motif, collapse = " ")), ""), "",
  "## 5. Nombres ordinaires : inchang\u00e9s", "",
  entete(TCOL, "T ou ann\u00e9es", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "TOST (p, verdict)", "Objets identiques"),
  vapply(INCHANGES, function(n) { l <- libelle(n); if (CAS_771[[n]]$methode == "reserve2") l[1L] <- "`triangle_mw.csv`"
    ligne_md(l, if (is.na(P(n)$T)) "8 \u00d7 8" else P(n)$T, sigma(A(n)), sigma(P(n)), if (is.na(P(n)$p)) "\u2014" else tost(P(n)), oui(!length(inchange(n)))) }, ""), "",
  "## 6. Textes complets des motifs", "", paste("-", c(M_T, M_DELTA, m_theta(i64(1)))), "",
  "## Contr\u00f4les", "",
  entete("Contr\u00f4le", "Cas", "R\u00e9sultat"),
  vapply(names(BLOCS), function(n) ligne_md(n, sprintf("%d / %d attendus", BLOCS[[n]]$n, BLOCS[[n]]$attendu), if (blocs_ok[[n]]) "tenu" else "\u00c9CHEC"), ""),
  ligne_md("T\u00e9moins des cas n\u00e9gatifs (entr\u00e9es non alt\u00e9r\u00e9es, aucun motif)", length(temoins_ok), oui(all(temoins_ok))),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s (motifs rendus exactement \u00e9gaux aux attendus)", length(negatifs_ok), oui(all(negatifs_ok))),
  ligne_md("Motifs de jugement couverts par un cas n\u00e9gatif", length(MOTIFS), oui(!length(sans_negatif))), "",
  entete("Alt\u00e9ration", "Motifs attendus", "D\u00e9tect\u00e9e"),
  vapply(names(NEGATIFS), function(n) ligne_md(n, paste(NEGATIFS[[n]]$attendu, collapse = " ; "), oui(negatifs_ok[[n]])), ""), "",
  "## Provenance", "",
  entete("Grandeur", "Valeur"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_parametres_entier64.R %s` (racine du d\u00e9p\u00f4t)", paste(ARGS, collapse = " "))),
  ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", AVANT, md5(F_AVANT))),
  ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de l'arbre de travail, md5 `%s` (le relev\u00e9 ne vaut que pour ce fichier)", MD5_APRES)),
  ligne_md("Autres fichiers (arbre de travail)", paste(vapply(
    c("R/charger_moteur.R", "tests/outils_tests.R", "tests/outils_classes_simulees.R", "tests/tableau_parametres_entier64.R"),
    function(f) sprintf("`%s` md5 `%s`", f, md5(file.path(RACINE, f))), ""), collapse = " ; ")),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_parametres_entier64.R", RACINE))),
  ligne_md("Format `integer64`", "simul\u00e9 (`tests/outils_classes_simulees.R`) ; \u00ab charg\u00e9 \u00bb : m\u00e9thodes de `bit64` r\u00e9duites, pos\u00e9es le temps du calcul"),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string, utils::sessionInfo()$running, blas)),
  ligne_md("Param\u00e8tres", sprintf("segment II-1 ; primes, donn\u00e9es brutes ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s", B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS)),
  ligne_md("Processus, dur\u00e9e", sprintf("%d ; %.0f s", COEURS, as.numeric(difftime(Sys.time(), t_debut, units = "secs")))), "",
  if (length(ECHECS)) c("## \u00c9checs", "", paste("-", ECHECS), ""),
  if (OK) "CONTROLES OK" else "CONTROLES ECHEC")
out <- enc2utf8(unname(out))
writeLines(out, useBytes = TRUE)
if (!is.null(SORTIE)) {
  if (OK) { con <- file(SORTIE, open = "wb"); writeLines(out, con, useBytes = TRUE); close(con); message("Ecrit : ", SORTIE) }
  else message("Controles en echec : ", SORTIE, " n'est pas ecrit.")
}
unlink(F_AVANT)
quit(status = if (OK) 0L else 1L)
