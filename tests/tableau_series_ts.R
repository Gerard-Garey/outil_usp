###############################################################################
#  tests/tableau_series_ts.R  --  TABLEAU AVANT / APRES DE L'ISSUE #732 :
#  serie ts ou matrice a une colonne lue comme un vecteur, triangle mts lu
#  comme une matrice, complexe et liste imbriquee refuses sans erreur R ; refus
#  motives d'une matrice a plusieurs colonnes, d'une serie ts non annuelle, de
#  series ts de periodes differentes, d'une serie ts en ordre inverse et d'une
#  serie zoo ou xts ; integer64 converti par valeur, ou refuse s'il est illisible
#
#  OUTIL HORS CI : ni batterie de tests, ni generateur de references. Lance ni
#  par la CI, ni par test_unitaires.R (nom sans prefixe test_). R base + stats ;
#  tools::md5sum(), parallel (livres avec R). Il ne modifie ni R/, ni app.R, ni
#  tests/reference/. Fichier source ASCII ; sortie en UTF-8.
#
#  Moteurs :
#    avant : R/engine.R du commit AVANT, extrait par "git show" et controle par
#            MD5_AVANT, sans quoi le script s'arrete. AVANT est le commit qui
#            precede celui de l'issue ; --avant SHA --md5-avant MD5, toujours
#            ensemble, remplacent les deux constantes ;
#    apres : R/engine.R de l'arbre de travail, md5 imprime ; refuse s'il est
#            celui d'avant. Le releve vaut pour ce md5 seul.
#  Chaque calcul charge son propre moteur par charger_moteur() (ADR 0016) : le
#  cache de usp_puissance_enveloppe_h2() y est vide, comme en session neuve.
#  Session "apres calcul" : les memes valeurs simples sont calculees d'abord
#  par ce moteur.
#
#  Attentes (champ attente de CAS_732), une fonction de jugement chacune :
#    sigma   : refus ou erreur R avant ; apres, objet identical() a celui des valeurs
#              simples ;
#    ligne   : calcul avant, ligne "Nullite de la constante" non applicable ;
#              apres, objet des valeurs simples ; meme sigma_USP ;
#    entier64: calcul avant, meme sigma_USP, des lignes sans verdict ; apres,
#              objet des memes valeurs en doubles ;
#    corrige : calcul avant, sigma_USP faux ; apres, objet des memes valeurs en
#              doubles ;
#    retrait : calcul avant ; apres, refus au motif attendu (sigma_USP devenu
#              refus, decisions du mainteneur du 31/12/2026) ;
#    objet   : calcul avant, meme sigma_USP, memes types, verdicts et p
#              retenues ; seuls des attributs changent ; apres, objet des
#              valeurs simples ;
#    inchange: calcul avant et apres, objets identical() ;
#    motif   : refus ou erreur R avant ; apres, refus au motif attendu ;
#    refus   : refus avant et apres, memes motifs.
#  JUSTES : cas "retrait" dont sigma_USP et les verdicts d'avant etaient ceux
#  des valeurs simples ; l'introduction le dit, juger_juste() le controle.
#  zoo, xts et integer64 sont simules par tests/outils_classes_simulees.R, qui
#  dit ce qui a ete verifie contre les vrais paquets.
#  Les valeurs simples elles-memes sont des cas "inchange".
#
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou presque vide ;
#  nombre de cas compare au nombre attendu ; chaque motif de jugement a au moins
#  un cas negatif execute par la meme fonction, dont les motifs rendus sont
#  compares exactement a l'attendu.
#
#  Duree : au moins celle du plus long calcul d'avant (1 min 35 mesuree ; 92 %
#  du temps dans Ops.ts(), l'arithmetique des series ts). Trois cas en ont besoin
#  (refus en session neuve, lignes perdues apres calcul, frequence 12 apres
#  calcul) : ils tournent en parallele. Aucun calcul n'est fait deux fois, hors la preparation de la
#  session "apres calcul". Trois processus par defaut : quatre n'ont
#  pas ete plus rapides sur une machine a quatre coeurs.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_series_ts.R [--avant SHA --md5-avant MD5]
#          [--coeurs N] [--sortie docs/tableaux/<aaaammjj>-issue732-series-ts.md
#          [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans le fichier,
#  apres garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code
#  de sortie 0 ou 1. L'historique git doit contenir le commit d'avant.
###############################################################################

AVANT     <- "5bdf406c"                          # dernier commit de R/engine.R avant #732
MD5_AVANT <- "e2b23f076535dc173c535e2a3da7fdec"  # md5 de son R/engine.R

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
if (!grepl("^[0-9a-f]{8,40}$", AVANT)) refuser("commit d'avant : SHA attendu")
if (!grepl("^[0-9a-f]{32}$", MD5_AVANT)) refuser("md5 d'avant : 32 caracteres attendus")
COEURS <- if (is.null(OPT[["--coeurs"]])) min(3L, parallel::detectCores(), na.rm = TRUE) else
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
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show",
                                            shQuote(paste0(AVANT, ":R/engine.R"))),
                                   stdout = F_AVANT, stderr = FALSE))
  if (!identical(as.integer(code), 0L))
    refuser("git show ", AVANT, ":R/engine.R a echoue (clone superficiel ?)")
  if (!identical(md5(F_AVANT), MD5_AVANT))
    refuser("md5 du moteur d'avant : ", md5(F_AVANT), " au lieu de ", MD5_AVANT)
})
MD5_APRES <- md5(F_APRES)
if (identical(MD5_APRES, MD5_AVANT)) refuser("le moteur de l'arbre de travail est celui d'avant")

# --- Cas ---------------------------------------------------------------------------
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
B_MESURE <- 99L          # reduit (999 au dossier) : minimum admis par le moteur
N_FEUILLES_MIN <- 1000L  # sous ce nombre de feuilles, resultat presque vide
X <- OT$.ln$xt; Y <- OT$.ln$yt; TRI <- OT$.tri
XI <- as.integer(round(X)); YI <- as.integer(round(Y))
TRI_NOMS <- TRI; dimnames(TRI_NOMS) <- list(2010:2017, paste0("j", 0:7))
NUM <- "xt et yt doivent etre numeriques."
NUM_TRI <- "Le triangle doit etre une matrice numerique."
TABLEAU <- "une seule serie est attendue"
PERIODES <- "Series ts de periodes differentes (x_t : 2010 a 2017, y_t : 2011 a 2018)"
FREQUENCE <- "Serie ts de frequence 12 (x_t)"
ORDRE <- "Ordre declare contraire aux dates d'une serie ts (x_t : 2010 a 2017, y_t : 2010 a 2017)"
X10 <- ts(X, start = 2010); Y10 <- ts(Y, start = 2010); Y11 <- ts(Y, start = 2011)
X12 <- ts(X, start = 2010, frequency = 12); Y12 <- ts(Y, start = 2010, frequency = 12)
XG <- round(X * 1e8); YG <- round(Y * 1e8); TRI_G <- as.data.frame(round(TRI * 1e8))   # au-dela de 2^31
TRI_I <- TRI_G; TRI_I[] <- lapply(TRI_G, simuler_integer64)
I64 <- "de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas etre lues"
YD <- Y + 0.37           # pertes decimales, face a des volumes entiers
XX <- cbind(X, X * 1.1); YY <- cbind(Y, Y * 0.9)
# simple : nom du cas "inchange" aux valeurs simples, dont l'objet est attendu.
ln <- function(libelle, attente, x, y, simple = NA, session = "neuve", methode = "premium", T = NULL,
               motif = NA, inverse = FALSE, methodes = NULL)
  list(libelle = libelle, attente = attente, methode = methode, x = x, y = y, simple = simple,
       session = session, T = T, motif = motif, inverse = inverse, methodes = methodes)
mw <- function(libelle, attente, triangle, simple = NA, motif = NA, methodes = NULL)
  list(libelle = libelle, attente = attente, methode = "reserve2", triangle = triangle, simple = simple,
       session = "neuve", motif = motif, methodes = methodes)
CAS_732 <- list(
  ts_neuve = ln("s\u00e9ries `ts`", "sigma", ts(X), ts(Y), "vecteur"),
  colonne = ln("matrices 8 \u00d7 1", "sigma", matrix(X), matrix(Y), "vecteur"),
  ligne = ln("matrices 1 \u00d7 8", "sigma", matrix(X, 1L), matrix(Y, 1L), "vecteur"),
  tableau1 = ln("tableaux \u00e0 une dimension", "sigma", array(X, 8L), array(Y, 8L), "vecteur"),
  colonne_int = ln("matrices 8 \u00d7 1, entiers", "sigma", matrix(XI), matrix(YI), "vecteur_int"),
  colonne_r1 = ln("matrices 8 \u00d7 1", "sigma", matrix(X), matrix(Y), "vecteur_r1", methode = "reserve1"),
  tri_i64 = mw("triangle, `data.frame` de colonnes `integer64`, `bit64` charg\u00e9 (simul\u00e9)", "sigma", TRI_I,
               "triangle_grand", methodes = "integer64"),
  ts_apres = ln("s\u00e9ries `ts`", "ligne", ts(X), ts(Y), "vecteur", session = "apr\u00e8s calcul"),
  decalees_T8 = ln("s\u00e9ries `ts` d\u00e9cal\u00e9es d'un an (2010 et 2011), T = 8", "retrait", X10, Y11, T = 8,
                   motif = PERIODES),
  sans_date_T8 = ln("`ts` sans date (1 \u00e0 8) face \u00e0 une `ts` dat\u00e9e de 2010, T = 8", "retrait", ts(X), Y10, T = 8,
                    motif = "Series ts de periodes differentes (x_t : 1 a 8, y_t : 2010 a 2017)"),
  ouverture_T8 = ln("`xt` (montant d'ouverture) dat\u00e9 de 2009, `yt` de 2010, T = 8", "retrait", ts(X, start = 2009), Y10,
                    T = 8, methode = "reserve1",
                    motif = "Series ts de periodes differentes (x_t : 2009 a 2016, y_t : 2010 a 2017)"),
  freq12_T8 = ln("s\u00e9ries `ts` de fr\u00e9quence 12, T = 8", "retrait", X12, Y12, T = 8, motif = FREQUENCE),
  freq12_apres = ln("s\u00e9ries `ts` de fr\u00e9quence 12", "retrait", X12, Y12, "vecteur", session = "apr\u00e8s calcul",
                    motif = FREQUENCE),
  deux_col_T8 = ln("matrices 8 \u00d7 2, T = 8 (seule la derni\u00e8re colonne \u00e9tait lue)", "retrait", XX, YY, T = 8,
                   motif = TABLEAU),
  deux_col_inv = ln("matrices 8 \u00d7 2, ordre inverse (16 valeurs \u00e9taient lues comme 16 ann\u00e9es)", "retrait", XX, YY,
                    motif = TABLEAU, inverse = TRUE),
  ts_inv = ln("s\u00e9ries `ts`, ordre inverse", "retrait", X10, Y10, motif = ORDRE, inverse = TRUE),
  ts_inv_T5 = ln("s\u00e9ries `ts`, ordre inverse, T = 5 (les 5 ann\u00e9es les plus anciennes \u00e9taient retenues)", "retrait",
                 X10, Y10, T = 5, motif = ORDRE, inverse = TRUE),
  zoo_nc = ln("s\u00e9ries `zoo`, paquet non charg\u00e9", "retrait", simuler_zoo(X), simuler_zoo(Y), motif = "Serie de classe zoo (x_t)"),
  zoo_nc_T8 = ln("s\u00e9ries `zoo` d\u00e9cal\u00e9es d'un an, paquet non charg\u00e9, T = 8", "retrait", simuler_zoo(X), simuler_zoo(Y, 2011),
                 T = 8, motif = "Serie de classe zoo (x_t)"),
  zoo_nc_x = ln("`xt` seule en `zoo`, paquet non charg\u00e9", "retrait", simuler_zoo(X), Y, motif = "Serie de classe zoo (x_t)"),
  xts_nc_T8 = ln("s\u00e9ries `xts`, paquet non charg\u00e9, T = 8", "retrait", simuler_xts(X), simuler_xts(Y), T = 8,
                 motif = "Serie de classe xts (x_t)"),
  xts_nc_y = ln("`yt` seule en `xts`, paquet non charg\u00e9", "retrait", X, simuler_xts(Y), motif = "Serie de classe xts (y_t)"),
  i64 = ln("`integer64`, `bit64` charg\u00e9 (simul\u00e9)", "entier64", simuler_integer64(XG), simuler_integer64(YG), "vecteur_grand",
           methodes = "integer64"),
  i64_T5 = ln("`integer64`, `bit64` charg\u00e9 (simul\u00e9), T = 5", "entier64", simuler_integer64(XG), simuler_integer64(YG),
              "vecteur_grand_T5", T = 5, methodes = "integer64"),
  i64_dec = ln("`xt` en `integer64`, `yt` d\u00e9cimale, `bit64` charg\u00e9 (simul\u00e9)", "corrige", simuler_integer64(XI), YD,
               "vecteur_dec", methodes = "integer64"),
  noms = ln("vecteurs nomm\u00e9s (2010 \u00e0 2017)", "objet", stats::setNames(X, 2010:2017),
            stats::setNames(Y, 2010:2017), "vecteur"),
  y_ts = ln("`yt` seule en `ts`", "objet", X, ts(Y), "vecteur"),
  mts = mw("triangle `mts`", "objet", ts(TRI, start = 2010), "triangle"),
  vecteur = ln("vecteurs (valeurs simples)", "inchange", X, Y),
  vecteur_int = ln("vecteurs d'entiers", "inchange", XI, YI),
  vecteur_r1 = ln("vecteurs (valeurs simples)", "inchange", X, Y, methode = "reserve1"),
  vecteur_dec = ln("vecteurs, `xt` enti\u00e8re et `yt` d\u00e9cimale", "inchange", as.double(XI), YD),
  vecteur_grand = ln("vecteurs, montants au-del\u00e0 de 2^31", "inchange", XG, YG),
  vecteur_grand_T5 = ln("vecteurs, montants au-del\u00e0 de 2^31, T = 5", "inchange", XG, YG, T = 5),
  tsp_na = ln("s\u00e9ries `ts` \u00e0 bornes `NA`, T = 8", "inchange", forger_tsp(X, c(NA, NA, 1)), forger_tsp(Y, c(NA, NA, 1)), T = 8),
  ts_T8 = ln("s\u00e9ries `ts`, T = 8 demand\u00e9", "inchange", ts(X), ts(Y), T = 8),
  triangle = mw("triangle, matrice", "inchange", TRI),
  triangle_noms = mw("triangle, matrice nomm\u00e9e", "inchange", TRI_NOMS),
  triangle_df = mw("triangle, `data.frame`", "inchange", as.data.frame(TRI)),
  triangle_grand = mw("triangle, `data.frame`, montants au-del\u00e0 de 2^31", "inchange", TRI_G),
  deux_col = ln("matrices 8 \u00d7 2", "motif", XX, YY, motif = TABLEAU),
  ts_decalees = ln("s\u00e9ries `ts` d\u00e9cal\u00e9es d'un an (2010 et 2011)", "motif", X10, Y11, motif = PERIODES),
  zoo_T8 = ln("s\u00e9ries `zoo`, paquet charg\u00e9 (simul\u00e9), T = 8", "motif", simuler_zoo(X), simuler_zoo(Y), T = 8,
              motif = "Serie de classe zoo (x_t)", methodes = "zoo"),
  xts_T8 = ln("s\u00e9ries `xts`, paquet charg\u00e9 (simul\u00e9), T = 8", "motif", simuler_xts(X), simuler_xts(Y), T = 8,
              motif = "Serie de classe xts (x_t)", methodes = "zoo"),
  xts_nc = ln("s\u00e9ries `xts`, paquet non charg\u00e9", "motif", simuler_xts(X), simuler_xts(Y), motif = "Serie de classe xts (x_t)"),
  i64_nc = ln("`integer64`, `bit64` non charg\u00e9", "motif", simuler_integer64(XG), simuler_integer64(YG), motif = I64),
  i64_nc_T5 = ln("`integer64`, `bit64` non charg\u00e9, T = 5", "motif", simuler_integer64(XG), simuler_integer64(YG), T = 5,
                 motif = I64),
  complexe = ln("`xt` complexe", "motif", as.complex(X), Y, motif = NUM),
  imbriquee = ln("`xt`, liste imbriqu\u00e9e", "motif", c(list(list(1, 2)), as.list(X[-1L])), Y, motif = NUM),
  liste = ln("`xt`, liste", "refus", as.list(X), Y, motif = NUM),
  df = ln("`xt` et `yt`, `data.frame`", "refus", data.frame(X), data.frame(Y), motif = NUM),
  facteur = ln("`xt`, facteur", "refus", factor(X), Y, motif = NUM),
  date = ln("`xt`, Date", "refus", as.Date(X), Y, motif = NUM),
  tri_complexe = mw("triangle complexe", "refus", TRI + 0i, motif = NUM_TRI),
  tri_liste = mw("triangle, liste imbriqu\u00e9e", "refus", list(list(1, 2), 3), motif = NUM_TRI))
N_ATTENDUS <- c(sigma = 7L, ligne = 1L, entier64 = 2L, corrige = 1L, retrait = 14L, objet = 3L, inchange = 12L,
                motif = 9L, refus = 6L)
# Cas "retrait" dont le sigma_USP et les verdicts d'avant etaient justes : nom
# du cas aux valeurs simples. Les deux premiers sont dates autrement.
JUSTES <- c(sans_date_T8 = "vecteur", ouverture_T8 = "vecteur_r1", ts_inv = "vecteur")
METHODES <- list(zoo = METHODES_ZOO, integer64 = METHODES_INTEGER64)
# Verdicts retrouves sur integer64 avec le vrai paquet bit64 (4.x), releves a la
# main le 31/12/2026 sur les deux memes cas : la simulation doit les redonner.
VERDICTS_BIT64 <- c(i64 = 14L, i64_T5 = 12L)

# Resultat nettoye, ou list(erreur = message) si run_engine() leve une erreur R.
# graphique (reserve2) : "trace" ou message de l'erreur de plot_mw_reserve().
appeler <- function(m, k) {
  communs <- list(methode = k$methode, segment = 1, annexe = "II", B = B_MESURE, seed = GRAINE,
                  date_reference = OT$DATE_REFERENCE_TESTS)
  propres <- if (k$methode == "reserve2") list(triangle = k$triangle) else
    c(list(xt = k$x, yt = k$y), if (!is.null(k$T)) list(T = k$T),
      if (k$inverse) list(plus_recent_en_dernier = FALSE),
      if (k$methode == "premium") list(nature_donnees = "brutes"))
  calcul <- function() tryCatch(OT$nettoyer(suppressWarnings(do.call(m$run_engine, c(propres, communs)))),
                                error = function(e) list(erreur = conditionMessage(e)))
  if (is.null(k$methodes)) calcul() else avec_methodes(METHODES[[k$methodes]], calcul())
}
tracer <- function(m, r) {
  a <- new.env(parent = m)
  sys.source(file.path(RACINE, "R", "display_helpers.R"), envir = a)
  a$.plotly_dispo <- function() FALSE
  grDevices::pdf(NULL); on.exit(grDevices::dev.off())
  tryCatch({ a$plot_mw_reserve(r$plots_data); "trac\u00e9" }, error = function(e) "indisponible")
}
calculer <- function(cle) {
  k <- CAS_732[[sub("^[^ ]* ", "", cle)]]
  m <- new.env(parent = globalenv())
  charger_moteur(if (startsWith(cle, "avant ")) F_AVANT else F_APRES, dans = m)
  if (k$session != "neuve") appeler(m, CAS_732[[k$simple]])
  r <- appeler(m, k)
  list(r = r, graphique = if (k$methode == "reserve2" && isTRUE(r$ok)) tracer(m, r) else NA_character_)
}
# Les calculs longs d'abord, chacun sur un processus.
LONGS <- paste("avant", c("ts_neuve", "ts_apres", "freq12_apres", "ts_decalees"))
PLAN <- c(paste("avant", names(CAS_732)), paste("apres", names(CAS_732)))
PLAN <- c(LONGS, setdiff(PLAN, LONGS))
RES <- parallel::mclapply(stats::setNames(PLAN, PLAN), calculer, mc.cores = COEURS, mc.preschedule = FALSE)
for (n in PLAN) if (!is.list(RES[[n]]) || !is.list(RES[[n]]$r))
  refuser("execution en echec : ", n, " : ", paste(as.character(RES[[n]]), collapse = " "))
if (!identical(md5(F_APRES), MD5_APRES)) refuser("moteur modifie en cours de route")
A <- function(n) RES[[paste("avant", n)]]$r
P <- function(n) RES[[paste("apres", n)]]$r

# --- Jugements ----------------------------------------------------------------------
motifs <- function(...) {
  x <- list(...)
  names(x)[!vapply(x, identical, logical(1), FALSE)]
}
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
refus <- function(r) identical(r$ok, FALSE) && length(r$validation$erreurs) > 0L
vide <- function(r) length(unlist(r, use.names = FALSE)) < N_FEUILLES_MIN
sigma <- function(r) r$parametre_final$sigma_usp
N_NULLITE <- "Nullite de la constante (proportionnalite stricte)"
nullite <- function(r) Filter(function(l) identical(l$test, N_NULLITE), r$tests)
# Toutes les valeurs numeriques et logiques, dans l'ordre, sans nom ni attribut.
valeurs <- function(o) if (is.list(o)) unlist(lapply(unname(unclass(o)), valeurs), use.names = FALSE) else
  if (is.numeric(o) || is.logical(o)) as.double(o) else NULL
verdicts <- function(r) lapply(r$tests, `[`, c("famille", "test", "type", "verdict", "nature_p", "p_retenue"))

# a : avant ; b : apres ; s : apres, valeurs simples.
juger_simple <- function(b, s) {
  e <- motifs("apres sans sigma_USP" = !rendu(b), "valeurs simples sans sigma_USP" = !rendu(s))
  if (length(e)) return(e)
  motifs("resultat presque vide" = vide(b) || vide(s),
         "objet different de celui des valeurs simples" = !identical(b, s))
}
juger_sigma <- function(a, b, s)
  c(motifs("avant n'est ni un refus ni une erreur R" = !refus(a) && is.null(a$erreur)), juger_simple(b, s))
etats <- function(r) vapply(r$tests, function(l) paste(l$test, l$type, l$verdict), "")
avec_verdict <- function(r) sum(vapply(r$tests, function(l) !identical(l$verdict, "INFO"), NA))
retrouves <- function(a, b) avec_verdict(b) - avec_verdict(a)
juger_entier64 <- function(a, b, s, attendu) {
  e <- c(motifs("avant sans sigma_USP" = !rendu(a)), juger_simple(b, s))
  if (length(e)) return(e)
  motifs("sigma_USP d'avant different" = !identical(sigma(a), sigma(b)),
         "verdicts retrouves : nombre different du releve" = attendu < 1L || retrouves(a, b) != attendu)
}
# tronque : apres, memes valeurs sans leurs decimales.
juger_corrige <- function(a, b, s, tronque) {
  e <- c(motifs("avant sans sigma_USP" = !rendu(a) || !rendu(tronque)), juger_simple(b, s))
  if (length(e)) return(e)
  motifs("sigma_USP d'avant deja exact" = abs(sigma(a) / sigma(b) - 1) < 1e-6,
         "sigma_USP d'avant autre que celui des valeurs sans decimales" = !(abs(sigma(a) / sigma(tronque) - 1) < 1e-12))
}
# a : avant, cas de JUSTES ; s : apres, valeurs simples.
juger_juste <- function(a, s) {
  e <- motifs("avant sans sigma_USP" = !rendu(a), "valeurs simples sans sigma_USP" = !rendu(s))
  if (length(e)) return(e)
  motifs("sigma_USP d'avant different" = !identical(sigma(a), sigma(s)),
         "un verdict d'avant different" = !length(etats(s)) || !identical(etats(a), etats(s)))
}
juger_ligne <- function(a, b, s) {
  e <- c(motifs("avant sans sigma_USP" = !rendu(a)), juger_simple(b, s))
  if (length(e)) return(e)
  motifs("sigma_USP d'avant different" = !identical(sigma(a), sigma(b)),
         "ligne de la constante non perdue avant" =
           length(nullite(a)) != 1L || !identical(nullite(a)[[1L]]$type, "non applicable"),
         "ligne de la constante non retrouvee apres" =
           length(nullite(b)) != 1L || !identical(nullite(b)[[1L]]$type, "test"))
}
juger_objet <- function(a, b, s) {
  e <- c(motifs("avant sans sigma_USP" = !rendu(a)), juger_simple(b, s))
  if (length(e)) return(e)
  motifs("sigma_USP d'avant different" = !identical(sigma(a), sigma(b)),
         "types, verdicts ou p retenues differents" = !length(verdicts(b)) || !identical(verdicts(a), verdicts(b)),
         "objet d'avant deja identique" = identical(a, b),
         "une valeur a change" = !identical(valeurs(a), valeurs(b)))
}
juger_inchange <- function(a, b) {
  e <- motifs("avant sans sigma_USP" = !rendu(a), "apres sans sigma_USP" = !rendu(b))
  if (length(e)) return(e)
  motifs("resultat presque vide" = vide(a) || vide(b), "objets differents" = !identical(a, b))
}
porte <- function(b, motif) is.character(motif) && !is.na(motif) &&
  any(grepl(motif, b$validation$erreurs, fixed = TRUE))
juger_motif <- function(a, b, motif) {
  e <- motifs("avant n'est ni un refus ni une erreur R" = !refus(a) && is.null(a$erreur),
              "apres n'est pas un refus" = !refus(b))
  if (length(e)) return(e)
  motifs("motif attendu absent" = !porte(b, motif),
         "defaut de calcul intercepte" = !is.null(b$validation$erreur_r))
}
juger_retrait <- function(a, b, motif) {
  e <- motifs("avant sans sigma_USP" = !rendu(a), "apres n'est pas un refus" = !refus(b))
  if (length(e)) return(e)
  motifs("motif attendu absent" = !porte(b, motif),
         "defaut de calcul intercepte" = !is.null(b$validation$erreur_r))
}
juger_refus <- function(a, b, motif) {
  e <- motifs("avant n'est pas un refus" = !refus(a), "apres n'est pas un refus" = !refus(b))
  if (length(e)) return(e)
  motifs("motif attendu absent" = !porte(b, motif),
         "motifs du refus changes" = !identical(a$validation, b$validation))
}
juger_graphique <- function(avant, apres)
  motifs("graphique d'avant deja disponible" = !identical(avant, "indisponible"),
         "graphique d'apres indisponible" = !identical(apres, "trac\u00e9"))
juger <- function(n) {
  k <- CAS_732[[n]]
  switch(k$attente, sigma = juger_sigma(A(n), P(n), P(k$simple)), ligne = juger_ligne(A(n), P(n), P(k$simple)),
         objet = juger_objet(A(n), P(n), P(k$simple)), entier64 = juger_entier64(A(n), P(n), P(k$simple), VERDICTS_BIT64[[n]]),
         corrige = juger_corrige(A(n), P(n), P(k$simple), P("vecteur_int")), inchange = juger_inchange(A(n), P(n)),
         retrait = juger_retrait(A(n), P(n), k$motif), motif = juger_motif(A(n), P(n), k$motif), refus = juger_refus(A(n), P(n), k$motif),
         "attente inconnue")
}
MOTIFS_CAS <- lapply(stats::setNames(nm = names(CAS_732)), juger)
ATTENTES <- vapply(CAS_732, `[[`, "", "attente")
MOTIFS_JUSTES <- lapply(stats::setNames(nm = names(JUSTES)), function(n) juger_juste(A(n), P(JUSTES[[n]])))
GRAPHIQUE <- juger_graphique(RES[["avant mts"]]$graphique, RES[["apres mts"]]$graphique)

# --- Cas negatifs : resultats reels alteres d'une seule chose -------------------------
modifier <- function(o, chemin, valeur) {
  k <- chemin[[1L]]
  if (length(chemin) > 1L) o[[k]] <- modifier(o[[k]], chemin[-1L], valeur)
  else if (is.list(o)) o[k] <- list(valeur)
  else o[[k]] <- valeur
  o
}
neg <- function(attendu, obtenu) list(attendu = attendu, obtenu = as.vector(obtenu))
v <- P("vecteur")
decale <- function(r) modifier(r, list("parametre_final", "sigma_usp"), sigma(r) * (1 + 2 * .Machine$double.eps))
court <- v[c("ok", "parametre_final")]
DIFF <- "objet different de celui des valeurs simples"
NEGATIFS <- list(
  "\u03c3_USP d'apr\u00e8s d\u00e9cal\u00e9 de deux \u00e9carts machine" = neg(DIFF, juger_sigma(A("colonne"), decale(v), v)),
  "refus d'avant remplac\u00e9 par un r\u00e9sultat" = neg("avant n'est ni un refus ni une erreur R", juger_sigma(v, v, v)),
  "refus d'avant pris pour un calcul (motifs inchang\u00e9s attendus)" =
    neg("avant n'est pas un refus", juger_refus(v, P("liste"), NUM)),
  "integer64 : aucune ligne perdue avant" =
    neg("verdicts retrouves : nombre different du releve", juger_entier64(P("i64"), P("i64"), P("vecteur_grand"), 14L)),
  "integer64 : relev\u00e9 attendu d'un autre cas" =
    neg("verdicts retrouves : nombre different du releve", juger_entier64(A("i64"), P("i64"), P("vecteur_grand"), 12L)),
  "\u03c3_USP corrig\u00e9 : r\u00e9sultat d'apr\u00e8s pris pour celui d'avant" =
    neg(c("sigma_USP d'avant deja exact", "sigma_USP d'avant autre que celui des valeurs sans decimales"),
        juger_corrige(P("i64_dec"), P("i64_dec"), P("vecteur_dec"), P("vecteur_int"))),
  "\u03c3_USP corrig\u00e9 : r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" =
    neg("objet different de celui des valeurs simples",
        juger_corrige(A("i64_dec"), A("i64_dec"), P("vecteur_dec"), P("vecteur_int"))),
  "integer64 : bits lus comme des valeurs (refus d'avant, bit64 non charg\u00e9)" =
    neg("avant sans sigma_USP", juger_entier64(A("i64_nc"), P("i64"), P("vecteur_grand"), 14L)),
  "couple juste : ordre inverse avec T = 5" =
    neg(c("sigma_USP d'avant different", "un verdict d'avant different"), juger_juste(A("ts_inv_T5"), v)),
  "couple juste : refus avant" = neg("avant sans sigma_USP", juger_juste(A("colonne"), v)),
  "refus aussi apr\u00e8s" = neg("apres sans sigma_USP", juger_sigma(A("colonne"), A("colonne"), v)),
  "deux r\u00e9sultats NULL" = neg(c("apres sans sigma_USP", "valeurs simples sans sigma_USP"), juger_simple(NULL, NULL)),
  "objets r\u00e9duits \u00e0 leur param\u00e8tre final" = neg("resultat presque vide", juger_simple(court, court)),
  "ligne : r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" =
    neg("ligne de la constante non retrouvee apres", juger_ligne(A("ts_apres"), A("ts_apres"), A("ts_apres"))),
  "ligne : ligne d\u00e9j\u00e0 pr\u00e9sente avant" = neg("ligne de la constante non perdue avant", juger_ligne(v, v, v)),
  "ligne : \u03c3_USP d'avant d\u00e9cal\u00e9" = neg("sigma_USP d'avant different", juger_ligne(decale(A("ts_apres")), v, v)),
  "ligne : refus avant" = neg("avant sans sigma_USP", juger_ligne(A("colonne"), v, v)),
  "objet : ligne perdue avant" =
    neg(c("types, verdicts ou p retenues differents", "une valeur a change"), juger_objet(A("ts_apres"), v, v)),
  "objet : une r\u00e9plication d\u00e9cal\u00e9e avant" =
    neg("une valeur a change", juger_objet(modifier(A("noms"), list("bootstrap", "sigma_boot", 1L),
      v$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)), v, v)),
  "objet : aucun changement" = neg("objet d'avant deja identique", juger_objet(v, v, v)),
  "inchang\u00e9 : une r\u00e9plication d\u00e9cal\u00e9e de deux \u00e9carts machine" =
    neg("objets differents", juger_inchange(A("vecteur"), modifier(v, list("bootstrap", "sigma_boot", 1L),
      v$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)))),
  "retrait : \u03c3_USP rendu aussi apr\u00e8s" =
    neg("apres n'est pas un refus", juger_retrait(A("decalees_T8"), A("decalees_T8"), PERIODES)),
  "retrait : refus avant" =
    neg("avant sans sigma_USP", juger_retrait(A("deux_col"), P("deux_col_T8"), TABLEAU)),
  "retrait : refus pour un autre motif (d\u00e9faut de calcul)" =
    neg(c("motif attendu absent", "defaut de calcul intercepte"),
        juger_retrait(A("deux_col_T8"), A("deux_col"), TABLEAU)),
  "motif : r\u00e9sultat d'avant pris pour celui d'apr\u00e8s (matrices 8 \u00d7 2)" =
    neg(c("motif attendu absent", "defaut de calcul intercepte"),
        juger_motif(A("deux_col"), A("deux_col"), TABLEAU)),
  "motif : erreur R aussi apr\u00e8s (complexe)" =
    neg("apres n'est pas un refus", juger_motif(A("complexe"), A("complexe"), NUM)),
  "motif : calcul rendu avant" =
    neg("avant n'est ni un refus ni une erreur R", juger_motif(v, P("complexe"), NUM)),
  "refus : un motif ajout\u00e9 apr\u00e8s" =
    neg("motifs du refus changes", juger_refus(A("liste"), modifier(P("liste"), list("validation", "erreurs"),
      c(P("liste")$validation$erreurs, "autre")), NUM)),
  "graphique : disponible avant, indisponible apr\u00e8s" =
    neg(c("graphique d'avant deja disponible", "graphique d'apres indisponible"),
        juger_graphique("trac\u00e9", "indisponible")))
JUGEMENTS <- list(juger_simple, juger_sigma, juger_ligne, juger_objet, juger_inchange, juger_retrait,
                  juger_entier64, juger_corrige, juger_juste, juger_motif, juger_refus, juger_graphique)
motifs_ecrits <- function(e) if (is.call(e)) c(if (identical(e[[1L]], quote(motifs))) names(e)[-1L],
                                               unlist(lapply(as.list(e), motifs_ecrits)))
MOTIFS <- unique(unlist(lapply(JUGEMENTS, function(f) motifs_ecrits(body(f)))))
SANS_NEGATIF <- setdiff(MOTIFS, unlist(lapply(NEGATIFS, `[[`, "attendu")))
negatifs_ok <- vapply(NEGATIFS, function(x) length(x$attendu) > 0L &&
                        identical(sort(x$attendu), sort(x$obtenu)), logical(1))
effectifs <- vapply(names(N_ATTENDUS), function(t) sum(ATTENTES == t), 0L)
OK <- length(MOTIFS_CAS) == sum(N_ATTENDUS) && identical(effectifs, N_ATTENDUS) &&
  all(lengths(MOTIFS_CAS) == 0L) && !length(GRAPHIQUE) &&
  all(lengths(MOTIFS_JUSTES) == 0L) && all(negatifs_ok) &&
  length(MOTIFS) > 0L && !length(SANS_NEGATIF)

# --- Mise en forme --------------------------------------------------------------------
ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
nombre <- function(x, d = 10) if (is.null(x) || !length(x) || is.na(x)) "\u2014" else
  trimws(formatC(x, digits = d, format = "g", decimal.mark = ","))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
fleche <- function(a, b) if (identical(a, b)) paste(a, "(inchang\u00e9)") else paste(a, "\u2192", b)
issue_md <- function(r) if (!is.null(r$erreur)) "erreur R" else if (rendu(r)) nombre(sigma(r)) else
  if (!is.null(r$validation$erreur_r)) "refus (d\u00e9faut de calcul)" else "refus"
constante_md <- function(r) if (!rendu(r) || !length(nullite(r))) "\u2014" else {
  l <- nullite(r)[[1L]]
  if (identical(l$type, "test")) sprintf("%s, p = %s", l$verdict, nombre(l$p_retenue, 3)) else l$type
}
# Lignes appariees par famille et test (l'ancien moteur en omettait).
cles <- function(r) make.unique(vapply(r$tests, function(l) paste(l$famille, l$test), ""))
n_verdicts <- function(a, b) if (!rendu(a) || !rendu(b)) "\u2014" else {
  j <- match(cles(b), cles(a))
  sum(is.na(j) | etats(b) != etats(a)[j], na.rm = TRUE) + sum(!cles(a) %in% cles(b))
}
LIBELLES <- c(sigma = "refus ou erreur avant, \u03c3_USP apr\u00e8s", ligne = "lignes de H1 retrouv\u00e9es",
              entier64 = "verdicts retrouv\u00e9s, m\u00eame \u03c3_USP", corrige = "\u03c3_USP corrig\u00e9",
              retrait = "\u03c3_USP devenu refus",
              objet = "attributs seuls", inchange = "inchang\u00e9 (objet identique au bit)",
              motif = "refus motiv\u00e9 au lieu d'une erreur, d'un d\u00e9faut ou d'un motif faux", refus = "refus inchang\u00e9")
lignes_cas <- vapply(names(CAS_732), function(n) {
  k <- CAS_732[[n]]
  ligne_md(k$libelle, k$methode, k$session, issue_md(A(n)), issue_md(P(n)),
           if (k$methode == "reserve2") "sans objet" else fleche(constante_md(A(n)), constante_md(P(n))),
           n_verdicts(A(n), P(n)),
           if (is.na(k$simple) || k$attente == "retrait") "\u2014" else oui(identical(P(n), P(k$simple))),
           LIBELLES[[k$attente]], if (length(MOTIFS_CAS[[n]])) "\u00c9CHEC" else "tenu")
}, "")
lignes_changees <- function(n) {
  a <- A(n); b <- P(n)
  ch <- c("type", "verdict", "p_retenue", "p_mc", "estim")
  if (length(setdiff(cles(a), cles(b)))) refuser("ligne disparue apres : ", n)
  rang <- match(cles(b), cles(a))
  i <- which(!vapply(seq_along(rang), function(j) !is.na(rang[j]) &&
                       identical(a$tests[[rang[j]]][ch], b$tests[[j]][ch]), NA))
  vapply(i, function(j) {
    u <- if (is.na(rang[j])) list(type = "absente", verdict = "absente") else a$tests[[rang[j]]]
    w <- b$tests[[j]]
    ligne_md(w$test, fleche(u$type, w$type), fleche(u$verdict, w$verdict),
             fleche(nombre(u$p_retenue, 4), nombre(w$p_retenue, 4)), fleche(nombre(u$p_mc, 4), nombre(w$p_mc, 4)),
             fleche(nombre(u$estim, 4), nombre(w$estim, 4)))
  }, "")
}
# p conjointe de ts_apres : p_mc et nombre de tests, avant et apres. H1 est la
# famille de la ligne de la constante.
conjointe <- function(r, debut, h1) {
  l <- Filter(function(l) startsWith(l$test, debut) && (!h1 || identical(l$famille, nullite(r)[[1L]]$famille)), r$tests)
  if (length(l) != 1L) refuser("p conjointe introuvable : ", debut)
  c(p = l[[1L]]$p_mc, n = l[[1L]]$estim)
}
CJ <- lapply(list(fa = list(A, "p de famille", TRUE), fb = list(P, "p de famille", TRUE),
                  ga = list(A, "p globale", FALSE), gb = list(P, "p globale", FALSE)),
             function(z) conjointe(z[[1L]]("ts_apres"), z[[2L]], z[[3L]]))
passage <- function(a, b) if (identical(a, b)) paste0(nombre(a, 4), ", inchang\u00e9e") else
  paste(nombre(a, 4), "\u2192", nombre(b, 4))
texte_issue <- function(r) if (!is.null(r$erreur)) paste("erreur R :", r$erreur) else
  if (rendu(r)) paste("\u03c3_USP =", nombre(sigma(r))) else paste(r$validation$erreurs, collapse = " / ")
lignes_motifs <- vapply(names(CAS_732)[ATTENTES %in% c("sigma", "retrait", "motif", "refus")], function(n)
  ligne_md(CAS_732[[n]]$libelle, texte_issue(A(n)), texte_issue(P(n))), "")
ECHECS <- c(unlist(lapply(names(MOTIFS_CAS), function(n) paste(n, MOTIFS_CAS[[n]], sep = " -- ", recycle0 = TRUE))),
            unlist(lapply(names(JUSTES), function(n) paste("couple juste", n, MOTIFS_JUSTES[[n]], sep = " -- ", recycle0 = TRUE))),
            paste("graphique", GRAPHIQUE, sep = " -- ", recycle0 = TRUE),
            unlist(lapply(names(NEGATIFS)[!negatifs_ok], function(n)
              sprintf("cas n\u00e9gatif \u00ab %s \u00bb : rendu %s", n, paste(NEGATIFS[[n]]$obtenu, collapse = " ; ")))),
            paste("motif sans cas n\u00e9gatif", SANS_NEGATIF, sep = " -- ", recycle0 = TRUE))
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
out <- c(
  "# Tableau avant / apr\u00e8s \u2014 s\u00e9rie `ts` ou matrice \u00e0 une colonne lue comme un vecteur (issue #732 ; mineurs 1 m-1 et 9 m-7 de #736)",
  "",
  "## Ce qui change",
  "",
  "Une s\u00e9rie `ts`, une matrice \u00e0 une colonne ou un tableau \u00e0 une dimension, fournis sans T, \u00e9taient refus\u00e9s par un d\u00e9faut de calcul ; une s\u00e9rie `ts` d\u00e9j\u00e0 calcul\u00e9e en vecteurs dans la m\u00eame session rendait un r\u00e9sultat o\u00f9 deux lignes de H1 manquaient. Le moteur lit d'abord la forme et la p\u00e9riode des s\u00e9ries, puis retire la classe et les attributs : une s\u00e9rie `ts` annuelle, une matrice \u00e0 une colonne ou un vecteur nomm\u00e9 rend l'objet des valeurs simples, en session neuve ou non. Des entiers `integer64` sont convertis par valeur, ou refus\u00e9s si `bit64` n'est pas charg\u00e9.",
  "",
  sprintf(paste("**Dans %d cas, un \u03c3_USP rendu devient un refus** : matrice \u00e0 plusieurs colonnes avec T ou en ordre inverse,",
    "s\u00e9ries `ts` de p\u00e9riodes diff\u00e9rentes avec T, s\u00e9rie `ts` non annuelle avec T ou apr\u00e8s calcul des m\u00eames valeurs,",
    "s\u00e9rie `ts` avec `plus_recent_en_dernier = FALSE`, avec ou sans T, s\u00e9rie `zoo` ou `xts` dont le paquet n'est pas charg\u00e9 (objet relu d'un fichier, par exemple).",
    "La forme, les dates ou l'ordre d\u00e9clar\u00e9s y contredisent la lecture par rang, ou ne permettent pas de la contr\u00f4ler."),
    effectifs[["retrait"]]),
  "",
  paste("Certains de ces \u03c3_USP \u00e9taient justes.",
    sprintf("Parmi eux, %d couples justes mais dat\u00e9s autrement : une s\u00e9rie `ts` sans date face \u00e0 une s\u00e9rie dat\u00e9e, et en r\u00e9serve n\u00b0 1 un montant d'ouverture dat\u00e9 de l'exercice pr\u00e9c\u00e9dent. \u03c3_USP et les verdicts y \u00e9taient ceux des valeurs simples ; il suffit de dater les deux s\u00e9ries des m\u00eames exercices.", length(JUSTES) - 1L),
    "Pour les s\u00e9ries d\u00e9cal\u00e9es d'un an, la valeur d'avant \u00e9gale celle du jeu de base parce que seules les dates d\u00e9clar\u00e9es changent ici ; elle apparie par rang des exercices diff\u00e9rents, sans signal.",
    "Pour les deux s\u00e9ries `ts` en ordre inverse sans T, \u03c3_USP \u00e9tait juste, car il ne d\u00e9pend pas de l'ordre des exercices ; des p-values Monte-Carlo diff\u00e9raient, soit par la statistique (tests de tendance), soit par les seuls tirages, sans changement de verdict sur ce jeu.",
    "Pour les s\u00e9ries `zoo` et `xts` de m\u00eames dates, \u03c3_USP \u00e9tait celui des valeurs simples, sans que leurs dates aient \u00e9t\u00e9 lues."),
  "",
  sprintf(paste("**Dans %d cas, un refus ou une erreur devient un \u03c3_USP.**",
    "**Dans %d cas, un \u03c3_USP rendu change de valeur** : `xt` en `integer64` et `yt` d\u00e9cimale (%s \u2192 %s, soit %s %%). L'ancien moteur perdait les d\u00e9cimales de y_t ; le nouveau rend le \u03c3_USP des m\u00eames valeurs en doubles. L'effet, visible sur de petits montants, est n\u00e9gligeable en euros.",
    "Aucun autre \u03c3_USP du tableau ne change.",
    "**Dans %d cas, des verdicts changent \u00e0 \u03c3_USP \u00e9gal** : \u00ab Nullite de la constante \u00bb passe de non applicable (INFO) \u00e0 OK pour une s\u00e9rie `ts` calcul\u00e9e apr\u00e8s les m\u00eames valeurs (section 2) ;",
    "des lignes sans verdict (INFO) en retrouvent un, ALERTE et ECHEC compris, pour deux s\u00e9ries `integer64` (section 3). Le cas \u00e0 \u03c3_USP corrig\u00e9 en retrouve aussi (%d)."),
    effectifs[["sigma"]], effectifs[["corrige"]], nombre(sigma(A("i64_dec"))), nombre(sigma(P("i64_dec"))),
    nombre(100 * (sigma(P("i64_dec")) / sigma(A("i64_dec")) - 1), 2), effectifs[["ligne"]] + effectifs[["entier64"]],
    retrouves(A("i64_dec"), P("i64_dec"))),
  "",
  "## 1. Cas",
  "",
  sprintf("\u03c3_USP \u00e0 10 chiffres. \u00ab Session apr\u00e8s calcul \u00bb : les m\u00eames valeurs, en vecteurs, ont \u00e9t\u00e9 calcul\u00e9es avant dans la m\u00eame session. B = %d.", B_MESURE),
  "",
  entete("Entr\u00e9e", "M\u00e9thode", "Session", "Avant", "Apr\u00e8s", "Nullit\u00e9 de la constante", "Types ou verdicts chang\u00e9s",
         "Objet des valeurs simples", "Nature", "Contr\u00f4le"),
  unname(lignes_cas),
  "",
  sprintf("Graphique des r\u00e9serves du triangle `mts` : %s \u2192 %s.", RES[["avant mts"]]$graphique, RES[["apres mts"]]$graphique),
  "",
  "## 2. S\u00e9ries `ts` apr\u00e8s un calcul des m\u00eames valeurs : lignes chang\u00e9es",
  "",
  entete("Ligne", "Type", "Verdict", "p retenue", "p Monte-Carlo", "Estimation"),
  lignes_changees("ts_apres"),
  "",
  paste("Avant, x \u00e9tait d\u00e9clar\u00e9 \u00e0 tort \u00e9cart\u00e9 pour colin\u00e9arit\u00e9 : la constante et le TOST \u00e9taient non applicables.",
        "Apr\u00e8s, la constante est de nouveau test\u00e9e ; le TOST est un diagnostic, l'\u00e9quivalence n'\u00e9tant pas d\u00e9montrable avec ces donn\u00e9es.",
        sprintf("La constante redevient membre des deux p conjointes : la p de famille de H1 porte sur %d tests au lieu de %d (%s), la p globale sur %d au lieu de %d (%s).",
                CJ$fb[["n"]], CJ$fa[["n"]], passage(CJ$fa[["p"]], CJ$fb[["p"]]),
                CJ$gb[["n"]], CJ$ga[["n"]], passage(CJ$ga[["p"]], CJ$gb[["p"]])),
        "Pour ces deux lignes, la colonne \u00ab Estimation \u00bb donne le nombre de tests."),
  "",
  "## 3. Deux s\u00e9ries `integer64`, `bit64` charg\u00e9 (simul\u00e9), sans T : lignes chang\u00e9es",
  "",
  entete("Ligne", "Type", "Verdict", "p retenue", "p Monte-Carlo", "Estimation"),
  lignes_changees("i64"),
  "",
  sprintf("Pour deux s\u00e9ries `integer64`, l'ancien moteur rendait le \u03c3_USP des m\u00eames valeurs en doubles, mais des tests n'avaient pas de verdict et des lignes \u00e9taient absentes, dont les p conjointes. %d verdicts sont retrouv\u00e9s sans T, %d avec T = 5 ; les nombres relev\u00e9s \u00e0 la main avec le vrai paquet `bit64`, le 31/12/2026, sont les m\u00eames. Apr\u00e8s, l'objet est celui des m\u00eames valeurs en doubles.",
          retrouves(A("i64"), P("i64")), retrouves(A("i64_T5"), P("i64_T5"))),
  "",
  "## 4. Motifs",
  "",
  entete("Entr\u00e9e", "Avant", "Apr\u00e8s"),
  unname(lignes_motifs),
  "",
  "## Contr\u00f4les",
  "",
  entete("Contr\u00f4le", "Cas", "R\u00e9sultat"),
  vapply(names(N_ATTENDUS), function(t) ligne_md(LIBELLES[[t]], sprintf("%d / %d attendus", effectifs[[t]], N_ATTENDUS[[t]]),
    if (effectifs[[t]] == N_ATTENDUS[[t]] && !any(lengths(MOTIFS_CAS[ATTENTES == t]))) "tenu" else "\u00c9CHEC"), ""),
  ligne_md("Refus dont le \u03c3_USP et les verdicts d'avant \u00e9taient ceux des valeurs simples (introduction)", length(JUSTES),
           if (any(lengths(MOTIFS_JUSTES))) "\u00c9CHEC" else "tenu"),
  ligne_md("Graphique des r\u00e9serves du triangle `mts`", 1, if (length(GRAPHIQUE)) "\u00c9CHEC" else "tenu"),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s (motifs rendus exactement \u00e9gaux aux attendus)", length(negatifs_ok), oui(all(negatifs_ok))),
  ligne_md("Motifs de jugement couverts par un cas n\u00e9gatif", length(MOTIFS), oui(!length(SANS_NEGATIF))),
  "",
  entete("Alt\u00e9ration", "Motifs attendus", "D\u00e9tect\u00e9e"),
  vapply(names(NEGATIFS), function(n)
    ligne_md(n, paste(NEGATIFS[[n]]$attendu, collapse = " ; "), oui(negatifs_ok[[n]])), ""),
  "",
  "## Provenance",
  "",
  entete("Grandeur", "Valeur"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 %s` (racine du d\u00e9p\u00f4t)",
                               paste(c("Rscript tests/tableau_series_ts.R", ARGS), collapse = " "))),
  ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", AVANT, md5(F_AVANT))),
  ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de l'arbre de travail, md5 `%s` (le relev\u00e9 ne vaut que pour ce fichier)", MD5_APRES)),
  ligne_md("Autres fichiers (arbre de travail)", paste(vapply(
    c("R/charger_moteur.R", "R/display_helpers.R", "tests/outils_tests.R", "tests/outils_classes_simulees.R",
      "tests/tableau_series_ts.R"),
    function(f) sprintf("`%s` md5 `%s`", f, md5(file.path(RACINE, f))), ""), collapse = " ; ")),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_series_ts.R", RACINE))),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string, utils::sessionInfo()$running, blas)),
  ligne_md("Classes simul\u00e9es", "`zoo`, `xts`, `integer64` : objets identiques \u00e0 ceux des paquets (bits et attributs) ; \u00ab charg\u00e9 (simul\u00e9) \u00bb : m\u00e9thodes S3 r\u00e9duites, m\u00eame issue de l'ancien moteur qu'avec les vrais paquets (v\u00e9rifi\u00e9 \u00e0 la main le 31/12/2026, `tests/outils_classes_simulees.R`)"),
  ligne_md("Param\u00e8tres", sprintf("segment II-1, primes sur donn\u00e9es brutes ; B = %d (\u03c3_USP n'en d\u00e9pend pas) ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s ; jeux `donnees_ln.csv` et `triangle_mw.csv`",
                                      B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS)),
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
quit(status = if (OK) 0L else 1L)
