###############################################################################
#  tests/unitaires/test_series_ts.R  --  FORME DES ENTREES NUMERIQUES
#  (issue #732 ; mineurs 1 m-1 et 9 m-7 de #736)
#
#  Une serie ts, une matrice a une colonne, un tableau a une dimension ou un
#  vecteur nomme rend l'objet des valeurs simples, au bit pres hors horodatage
#  et duree, en session neuve ou apres le calcul des memes valeurs ; un
#  triangle mts, celui de la matrice, avec son graphique des reserves. Un
#  complexe, une liste, meme imbriquee, rendent ok = FALSE avec un motif, sans
#  erreur R. Refus motives, avec et sans T : matrice a plusieurs colonnes, serie
#  ts non annuelle, series ts de periodes differentes, serie ts avec
#  plus_recent_en_dernier = FALSE, serie zoo ou xts, integer64 sans methode
#  as.double(). Profondeur T et marges delta_equiv et theta_equiv de classe
#  integer64 : refus, methodes posees ou non (#771). Les classes zoo, xts et integer64 sont simulees
#  (tests/outils_classes_simulees.R), sans dependance. zoo ou xts deja charge par un fichier anterieur
#  de la batterie : ses vraies methodes sont eprouvees a la place des simulees, et le triangle xts porte
#  les noms que son as.matrix() pose. Session neuve : moteur charge a nouveau, cache de
#  usp_puissance_enveloppe_h2() vide. Cas negatifs : comparaison de resultats
#  vides, moteurs dont .engine_valeurs_simples() ou .engine_defauts_forme() est
#  neutralisee.
#  B = 99 (B_MIN_USAGE).
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_series_ts.R")

local({
source(file.path(RACINE, "tests", "outils_classes_simulees.R"), local = TRUE)
d732 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
X <- d732$xt; Y <- d732$yt
TRI <- unname(as.matrix(utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))[, -1L]))
TRI_NOMS <- TRI; dimnames(TRI_NOMS) <- list(2010:2017, paste0("j", 0:7))
neuf <- function() {
  e <- new.env(parent = globalenv())
  charger_moteur(file.path(RACINE, "R", "engine.R"), dans = e)
  e
}
sans_execution <- function(r) { r$metadata[c("horodatage", "duree_sec")] <- NULL; r }
ln <- function(x, y, m = neuf(), methode = "premium", ...) sans_execution(suppressWarnings(
  m$run_engine(x, y, methode = methode, segment = 1, B = 99, date_reference = DATE_REFERENCE_TESTS,
               nature_donnees = if (methode == "premium") "brutes", ...)))
mw <- function(tri, m = neuf()) sans_execution(suppressWarnings(
  m$run_engine(methode = "reserve2", triangle = tri, segment = 1, B = 99,
               date_reference = DATE_REFERENCE_TESTS)))
# Identite de deux resultats rendus : FALSE si l'un est vide, refuse ou reduit.
plein <- function(r) isTRUE(r$ok) && isTRUE(is.finite(r$parametre_final$sigma_usp)) &&
  length(unlist(r, use.names = FALSE)) > 1000L
memes <- function(a, b) plein(a) && plein(b) && identical(a, b)
# Refus motive, sans defaut de calcul intercepte ; une erreur R fait echouer
# verifier().
refuse <- function(r, motif) identical(r$ok, FALSE) && is.null(r$validation$erreur_r) &&
  any(grepl(motif, r$validation$erreurs, fixed = TRUE))
NUM <- "xt et yt doivent etre numeriques."
NUM_TRI <- "Le triangle doit etre une matrice numerique."

## --- Regle commune -----------------------------------------------------------
f <- .engine_valeurs_simples
verifier("#732 serie : classe, tsp, dimensions et noms retires, type double garde",
         all(vapply(list(ts(X, start = 2010), matrix(X), matrix(X, 1L), array(X, 8L), stats::setNames(X, 2010:2017),
                         structure(X, class = "maison", source = "s")),
                    function(v) !identical(v, X) && identical(f(v), X), NA)))
verifier("#732 serie d'entiers : type entier garde",
         all(vapply(list(ts(1:8), matrix(1:8)), function(v) identical(f(v), 1:8), NA)))
verifier("#732 vecteur simple et matrice a plusieurs lignes et colonnes : rendus tels quels",
         identical(f(X), X) && identical(f(cbind(X, Y)), cbind(X, Y)))
verifier("#732 objets non numeriques : rendus tels quels, codes internes jamais lus",
         all(vapply(list(factor(X), as.Date(X), as.difftime(X, units = "days"), as.complex(X), as.list(X),
                         data.frame(X), as.character(X), NULL, mean),
                    function(v) identical(f(v), v) && identical(f(v, triangle = TRUE), v), NA)))
verifier("#732 triangle : matrice, nommee ou non, rendue a l'identique, serialisation comprise",
         all(vapply(list(TRI, TRI_NOMS), function(v)
           identical(serialize(f(v, triangle = TRUE), NULL), serialize(v, NULL)), NA)))
verifier("#732 triangle mts : noms de l'appelant gardes, noms \"Series k\" de ts() retires",
         { nom <- TRI; colnames(nom) <- paste0("j", 0:7)
           identical(colnames(ts(TRI))[1L], "Series 1") &&
             identical(f(ts(TRI), triangle = TRUE), TRI) && identical(f(ts(nom), triangle = TRUE), nom) })
verifier("#732 triangle mts d'entiers : type entier garde",
         identical(f(ts(matrix(1:36, 6L)), triangle = TRUE), matrix(1:36, 6L)))

## --- Methodes lognormales ----------------------------------------------------
for (methode in c("premium", "reserve1")) {
  m <- neuf()
  simple <- ln(X, Y, m, methode)
  verifier(sprintf("#732 %s : series ts, session neuve, objet des vecteurs", methode),
           memes(ln(ts(X, start = 2010), ts(Y, start = 2010), methode = methode), simple))
  verifier(sprintf("#732 %s : series ts apres le calcul des memes valeurs, objet des vecteurs", methode),
           memes(ln(ts(X, start = 2010), ts(Y, start = 2010), m, methode), simple))
  verifier(sprintf("#732 %s : matrices a une colonne, session neuve, objet des vecteurs", methode),
           memes(ln(matrix(X), matrix(Y), methode = methode), simple))
  verifier(sprintf("#732 %s : ligne \"Nullite de la constante\" testee avec des series ts apres calcul", methode),
           { l <- Filter(function(l) startsWith(l$test, "Nullite de la constante"),
                         ln(ts(X), ts(Y), m, methode)$tests)
             length(l) == 1L && identical(l[[1L]]$type, "test") && is.finite(l[[1L]]$p_retenue) })
}
m <- neuf(); simple <- ln(X, Y, m)
verifier("#732 matrice a une ligne, tableau a une dimension, vecteur nomme, une seule serie en ts : objet des vecteurs",
         memes(ln(matrix(X, 1L), matrix(Y, 1L), m), simple) && memes(ln(array(X, 8L), array(Y, 8L), m), simple) &&
           memes(ln(stats::setNames(X, 2010:2017), Y, m), simple) && memes(ln(X, ts(Y), m), simple))
verifier("#732 profondeur T et ordre inverse : objet des vecteurs",
         memes(ln(matrix(X), ts(Y), m, T = 6), ln(X, Y, m, T = 6)) &&
           memes(ln(matrix(rev(X)), array(rev(Y), 8L), m, plus_recent_en_dernier = FALSE), simple))
verifier("#732 matrices d'entiers : objet des vecteurs d'entiers, volumes restes entiers",
         { xi <- as.integer(round(X)); yi <- as.integer(round(Y)); a <- ln(matrix(xi), ts(yi), m)
           memes(a, ln(xi, yi, m)) && is.integer(a$donnees$xt) && is.integer(a$ajustement$x) })

## --- Controles appeles directement (application) -------------------------------
verifier("#732 engine_valider_donnees() et engine_valider_serie_retenue() : resultat des vecteurs, serie rendue simple",
         { a <- engine_valider_donnees(X, Y); b <- engine_valider_serie_retenue(X, Y)
           a$ok && identical(engine_valider_donnees(ts(X), matrix(Y)), a) &&
             identical(engine_valider_serie_retenue(ts(X), matrix(Y)), b) && identical(b$xt, X) })
verifier("#732 mw_valider_triangle() : resultat de la matrice pour un triangle mts",
         { a <- mw_valider_triangle(TRI); a$ok && identical(mw_valider_triangle(ts(TRI)), a) })

## --- Refus motives, sans erreur R ----------------------------------------------
imbriquee <- c(list(list(1, 2)), as.list(X[-1L]))
IRRECEVABLES <- list(complexe = as.complex(X), liste = as.list(X), "liste imbriquee" = imbriquee,
                     data.frame = data.frame(X), facteur = factor(X), Date = as.Date(X), fonction = mean)
for (n in names(IRRECEVABLES)) {
  v <- IRRECEVABLES[[n]]
  verifier(sprintf("#732 %s en xt, puis en yt, avec ou sans T : ok = FALSE, motif, sans erreur R", n),
           refuse(ln(v, Y, m), NUM) && refuse(ln(X, v, m), NUM) && refuse(ln(v, Y, m, T = 5), NUM) &&
             refuse(ln(X, v, m, methode = "reserve1"), NUM))
}
for (n in c("complexe", "liste", "liste imbriquee"))
  verifier(sprintf("#732 triangle, %s : ok = FALSE, motif, sans erreur R", n),
           { t <- switch(n, complexe = TRI + 0i, liste = as.list(TRI), "liste imbriquee" = list(list(1, 2), 3))
             refuse(mw(t, m), NUM_TRI) && identical(mw_valider_triangle(t)$ok, FALSE) })
verifier("#732 triangle, matrice de liste : ok = FALSE, motif, sans erreur R",
         refuse(mw(matrix(as.list(TRI), 8L), m), NUM_TRI))

## --- Defauts de forme : refus avec et sans T (decisions du 31/12/2026) ----------
# r : refus dont les motifs sont exactement attendus, dans l'ordre et sans
# doublon, sans avertissement ni defaut de calcul intercepte.
refus_exact <- function(r, attendus) identical(r$ok, FALSE) && is.null(r$validation$erreur_r) &&
  length(attendus) > 0L && identical(r$validation$erreurs, attendus) && !length(r$validation$avertissements)
P_DE <- function(b) paste0("Series ts de periodes differentes (", b, ") : x_t et y_t de meme rang doivent porter ",
  "sur le meme exercice. Si les exercices different, ne garder que les exercices communs aux deux series. Si ",
  "seules les dates different (en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent), ",
  "dater les deux series des memes exercices.")
P_XY <- P_DE("x_t : 2010 a 2017, y_t : 2011 a 2018")
F_12 <- function(s) paste0("Serie ts de frequence 12 (", s, ") : une valeur par annee d'accident (primes) ou par ",
  "exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle.")
Z_DE <- function(classe, s) paste0("Serie de classe ", classe, " (", s, ") : l'outil ne lit pas ses dates. Verifier ",
  "d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme ",
  "exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ",
  "ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates).")
I_64 <- function(objet) paste0(objet, " de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas ",
  "etre lues, bit64 n'etant pas charge. Charger bit64 (loadNamespace(\"bit64\")), ou convertir d'abord ces valeurs ",
  "en nombres ordinaires par as.double(), bit64 charge.")
D_82 <- function(s) paste(s, "est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur",
                          "ou une matrice a une colonne.")
O_TS <- function(b) paste0("Ordre declare contraire aux dates d'une serie ts (", b, ") : une serie ts va de ",
  "l'exercice le plus ancien au plus recent, et plus_recent_en_dernier = FALSE declare l'inverse. Retirer ",
  "plus_recent_en_dernier = FALSE si les deux series vont du plus ancien au plus recent, ou fournir deux ",
  "vecteurs qui commencent par l'exercice le plus recent.")
X10 <- ts(X, start = 2010); Y10 <- ts(Y, start = 2010); Y11 <- ts(Y, start = 2011)
X12 <- ts(X, start = 2010, frequency = 12); Y12 <- ts(Y, start = 2010, frequency = 12)
XG <- round(X * 1e8); YG <- round(Y * 1e8)     # au-dela de 2^31
XX <- cbind(X, X * 1.1); YY <- cbind(Y, Y * 0.9)
FORMES <- list(
  "periodes differentes" = list(X10, Y11, P_XY),
  "frequence 12 en xt, yt en vecteur" = list(X12, Y, F_12("x_t")),
  "frequence 12 en yt, xt en ts annuelle" = list(X10, Y12, F_12("y_t")),
  "frequence 12 des deux series" = list(X12, Y12, c(F_12("x_t"), F_12("y_t"))),
  "ts sans date face a une ts datee" = list(ts(X), Y10, P_DE("x_t : 1 a 8, y_t : 2010 a 2017")),
  "ouverture x_t datee de l'exercice precedent" = list(ts(X, start = 2009), Y10,
                                                       P_DE("x_t : 2009 a 2016, y_t : 2010 a 2017")),
  "bornes a huit chiffres" = list(ts(X, start = 20100101), ts(Y, start = 20100102),
                                  P_DE("x_t : 20100101 a 20100108, y_t : 20100102 a 20100109")),
  "zoo des deux series" = list(simuler_zoo(X), simuler_zoo(Y, 2011), c(Z_DE("zoo", "x_t"), Z_DE("zoo", "y_t"))),
  "zoo en xt, yt en vecteur" = list(simuler_zoo(X), Y, Z_DE("zoo", "x_t")),
  "xts en yt, xt en vecteur" = list(X, simuler_xts(Y), Z_DE("xts", "y_t")),
  "integer64 illisible des deux series" = list(simuler_integer64(XG), simuler_integer64(YG),
                                               c(I_64("Serie x_t"), I_64("Serie y_t"))),
  "integer64 negatif illisible en yt" = list(X, simuler_integer64(-YG), I_64("Serie y_t")),
  "matrices 8 x 2" = list(XX, YY, c(D_82("x_t"), D_82("y_t"))),
  "matrice 8 x 2 en xt, vecteur de 16 en yt" = list(XX, c(Y, Y), D_82("x_t")),
  "matrice 8 x 2 en yt, vecteur de 16 en xt" = list(c(X, X), YY, D_82("y_t")))
for (n in names(FORMES)) {
  k <- FORMES[[n]]
  verifier(sprintf("#732 %s : refus au motif exact, sans T, a T = 5 et a T = 8, primes et reserve no 1", n),
           refus_exact(ln(k[[1L]], k[[2L]], m), k[[3L]]) && refus_exact(ln(k[[1L]], k[[2L]], m, T = 5), k[[3L]]) &&
             refus_exact(ln(k[[1L]], k[[2L]], m, T = 8), k[[3L]]) &&
             refus_exact(ln(k[[1L]], k[[2L]], m, methode = "reserve1", T = 5), k[[3L]]))
  verifier(sprintf("#732 %s : meme motif des deux validateurs appeles directement", n),
           identical(engine_valider_donnees(k[[1L]], k[[2L]])$erreurs, k[[3L]]) &&
             identical(engine_valider_serie_retenue(k[[1L]], k[[2L]], T = 5)$validation$erreurs, k[[3L]]))
}
verifier("#732 matrices 8 x 2 en ordre inverse, avec et sans T : refus au meme motif",
         refus_exact(ln(XX, YY, m, plus_recent_en_dernier = FALSE), c(D_82("x_t"), D_82("y_t"))) &&
           refus_exact(ln(XX, YY, m, T = 8, plus_recent_en_dernier = FALSE), c(D_82("x_t"), D_82("y_t"))))
verifier("#732 serie ts en ordre inverse, xt, yt ou les deux, avec et sans T : refus motive",
         { inv <- function(x, y, ...) ln(x, y, m, plus_recent_en_dernier = FALSE, ...)
           bx <- "x_t : 2010 a 2017"; by <- "y_t : 2010 a 2017"
           refus_exact(inv(X10, Y10), O_TS(paste(bx, by, sep = ", "))) && refus_exact(inv(X10, Y), O_TS(bx)) &&
             refus_exact(inv(X, Y10), O_TS(by)) && refus_exact(inv(X10, Y10, T = 5), O_TS(paste(bx, by, sep = ", "))) })
verifier("#732 defauts cumules : un motif chacun, sans doublon ; T refuse cite en plus",
         { r <- ln(X12, Y12, m, plus_recent_en_dernier = FALSE)
           t <- ln(X10, Y11, m, T = 3)$validation$erreurs
           length(r$validation$erreurs) == 3L && !anyDuplicated(r$validation$erreurs) &&
             all(c(F_12("x_t"), F_12("y_t")) %in% r$validation$erreurs) &&
             length(t) == 2L && startsWith(t[1L], "Profondeur T = 3") && identical(t[2L], P_XY) })
verifier("#732 longueurs differentes : motif de longueur de #482 seul",
         { r <- ln(X10, ts(c(Y, 90), start = 2010), m, T = 5)$validation$erreurs
           length(r) == 1L && grepl("doivent avoir la meme longueur", r, fixed = TRUE) })
verifier("#732 cas voisins admis : meme periode, une seule ts annuelle, ecart de date de 1e-6, avec et sans T",
         memes(ln(X10, Y10, m), simple) && memes(ln(X10, Y, m), simple) && memes(ln(X, Y11, m, T = 8), simple) &&
           memes(ln(X10, ts(Y, start = 2010 + 1e-6), m), simple) && memes(ln(X10, Y10, m, T = 5), ln(X, Y, m, T = 5)))
verifier("#732 cas voisin admis : ts de meme periode dont la classe est retiree, en ordre inverse",
         memes(ln(rev(as.vector(X10)), rev(as.vector(Y10)), m, plus_recent_en_dernier = FALSE), simple))
verifier("#732 ecart de date : 1e-5 est la tolerance (2e-5 refuse)",
         length(.engine_defauts_forme(X10, ts(Y, start = 2010 + 2e-5))) == 1L &&
           !length(.engine_defauts_forme(X10, ts(Y, start = 2010 + 0.5e-5))))

# Paquet charge : ses methodes sont deja inscrites, et eprouvees ; seules celles
# d'un paquet non charge sont simulees (ici, classe et paquet ont le meme nom).
simulees <- function() Filter(length, lapply(METHODES_ZOO, function(m) m[!vapply(names(m), isNamespaceLoaded, NA)]))
verifier("#732 series zoo et xts, methodes des paquets posees, ordre inverse compris : memes motifs, sans erreur R",
         avec_methodes(simulees(),
           refus_exact(ln(simuler_zoo(X), simuler_zoo(Y), m, T = 8), c(Z_DE("zoo", "x_t"), Z_DE("zoo", "y_t"))) &&
             refus_exact(ln(simuler_xts(X), simuler_xts(Y), m), c(Z_DE("xts", "x_t"), Z_DE("xts", "y_t"))) &&
             refus_exact(ln(simuler_zoo(X), Y, m, plus_recent_en_dernier = FALSE), Z_DE("zoo", "x_t"))))
verifier("#732 tsp a borne NA ou infinie : lue comme une serie non datee, sans erreur R",
         { all(vapply(list(c(NA, NA, 1), c(2010, Inf, 1), c(2010, 2017, NA)), function(b)
             !length(.engine_defauts_forme(forger_tsp(X, b), Y11)), NA)) &&
             memes(ln(forger_tsp(X, c(NA, NA, 1)), Y11, m, T = 8), simple) })

## --- integer64 -------------------------------------------------------------------
verifier("#732 integer64, methode as.double() posee : objet des doubles, deux series ou une, avec et sans T",
         { g <- ln(XG, YG, m); g5 <- ln(XG, YG, m, T = 5)
           avec_methodes(METHODES_INTEGER64["as.double"], {
             xi <- simuler_integer64(XG); yi <- simuler_integer64(YG)
             memes(ln(xi, yi, m), g) && memes(ln(xi, YG, m), g) && memes(ln(XG, yi, m), g) &&
               memes(ln(xi, yi, m, T = 5), g5) &&
               memes(ln(simuler_integer64(rev(XG)), simuler_integer64(rev(YG)), m, plus_recent_en_dernier = FALSE), g) }) })
verifier("#732 integer64 en xt, yt decimale : objet des doubles, decimales de yt gardees, methodes de bit64 posees",
         { xi <- round(X); yd <- Y + 0.37
           a <- avec_methodes(METHODES_INTEGER64, ln(simuler_integer64(xi), yd, m))
           memes(a, ln(xi, yd, m)) && identical(a$donnees$yt, yd) &&
             !identical(a$parametre_final$sigma_usp, ln(xi, trunc(yd), m)$parametre_final$sigma_usp) })
verifier("#732 integer64 : valeurs exactes, dimensions et noms du triangle gardes ; valeur manquante lue NA",
         avec_methodes(METHODES_INTEGER64["as.double"], {
           v <- c(1, 2^31, 2^32 + 5, 2^53, -3)
           t <- round(TRI_NOMS * 1e8)
           identical(f(simuler_integer64(v)), v) && identical(f(simuler_integer64(t), triangle = TRUE), t) &&
             identical(f(simuler_integer64(c(1, NA))), c(1, NA)) }))
verifier("#732 integer64 : matrice 8 x 2 refusee sur ses dimensions, valeur negative sur son signe",
         avec_methodes(METHODES_INTEGER64["as.double"],
           refus_exact(ln(simuler_integer64(round(XX * 1e8)), c(YG, YG), m), D_82("x_t")) &&
             refuse(ln(simuler_integer64(-XG), YG, m), "Toutes les valeurs de x_t doivent etre strictement positives.")))

## --- T, delta_equiv et theta_equiv de classe integer64 (#771) ----------------------
# Refus que bit64 soit charge (methodes simulees) ou non : les_deux() evalue
# essai() dans les deux etats et exige TRUE deux fois.
P_64 <- function(objet, nom) paste0(objet, " de classe integer64 (entiers du paquet bit64) : ce format n'est pas admis ",
  "pour ce parametre. Charger d'abord bit64 (loadNamespace(\"bit64\")), puis fournir un nombre ordinaire, as.double(", nom,
  ") ; sans bit64, cette conversion rend une valeur fausse.")
T_64 <- paste(P_64("Profondeur T", "T"), "La serie n'est pas tronquee.")
DELTA_64 <- P_64("Marge Delta du test d'equivalence (delta_equiv)", "delta_equiv")
les_deux <- function(essai) isTRUE(essai()) && isTRUE(avec_methodes(METHODES_INTEGER64, essai()))
i64 <- simuler_integer64
verifier("#771 run_engine(), primes et reserve no 1 : T, delta_equiv, puis les deux en integer64 : refus aux motifs exacts, sans avertissement",
         les_deux(function() all(vapply(c("premium", "reserve1"), function(k)
           refus_exact(ln(X, Y, m, k, T = i64(6)), T_64) && refus_exact(ln(X, Y, m, k, delta_equiv = i64(9)), DELTA_64) &&
             refus_exact(ln(X, Y, m, k, T = i64(6), delta_equiv = i64(9)), c(T_64, DELTA_64)) &&
             refus_exact(ln(rev(X), rev(Y), m, k, T = i64(6), plus_recent_en_dernier = FALSE), T_64), NA))))
verifier("#771 engine_valider_profondeur() : T integer64 valide, trop grand, nul, manquant, multiple ou nomme, toute borne T_min : meme motif",
         les_deux(function() all(vapply(list(i64(6), i64(9), i64(0), i64(NA), i64(c(5, 6)), i64(c(a = 6))), function(t)
           identical(engine_valider_profondeur(t, 8), T_64) && identical(engine_valider_profondeur(t, 8, T_min = 1), T_64), NA))))
verifier("#771 engine_valider_serie_retenue() et engine_valider_donnees() : refus, serie non tronquee",
         les_deux(function() {
           a <- engine_valider_serie_retenue(X, Y, T = i64(6)); b <- engine_valider_serie_retenue(X, Y, delta_equiv = i64(9))
           identical(a$validation$ok, FALSE) && identical(a$validation$erreurs, T_64) && identical(a$xt, X) && identical(a$yt, Y) &&
             identical(b$validation$erreurs, DELTA_64) &&
             identical(engine_valider_donnees(X, Y, delta_equiv = i64(9))[c("ok", "erreurs")], list(ok = FALSE, erreurs = DELTA_64)) }))
# Un entier n'est jamais dans ]0 ; 1[ : motif du domaine, celui du nombre
# ordinaire (valeur citee par deparse()). delta_equiv fournie : theta ignoree.
verifier("#771 theta_equiv integer64 (1, 0, 5) : refus au motif du domaine, par run_engine(), engine_valider_donnees() et engine_valider_serie_retenue() (avant : 1 accepte sans bit64)",
         les_deux(function() all(vapply(c(1, 0, 5), function(v) {
           attendu <- sprintf("Marge theta du test d'equivalence (theta_equiv) = %s : un nombre fini, 0 < theta < 1 (fraction de la perte moyenne), est attendu.",
                              .engine_saisie_lisible(i64(v)))
           refus_exact(ln(X, Y, m, theta_equiv = i64(v)), attendu) && refus_exact(ln(X, Y, m, "reserve1", theta_equiv = i64(v)), attendu) &&
             identical(engine_valider_donnees(X, Y, theta_equiv = i64(v))$erreurs, attendu) &&
             identical(engine_valider_serie_retenue(X, Y, theta_equiv = i64(v))$validation$erreurs, attendu) }, NA)) &&
           engine_valider_donnees(X, Y, theta_equiv = i64(1), delta_equiv = 9)$ok))
verifier("#771 usp_charger() : T integer64, erreur au motif exact ; T = 6 et 6L, six annees",
         { fx <- tempfile(fileext = ".csv"); fy <- tempfile(fileext = ".csv")
           writeLines(as.character(X), fx); writeLines(as.character(Y), fy)
           ok <- les_deux(function() identical(tryCatch(usp_charger(fx, fy, T = i64(6)), error = conditionMessage), T_64)) &&
             all(vapply(list(6, 6L), function(t) identical(usp_charger(fx, fy, T = t)[c("x", "y")], list(x = X[3:8], y = Y[3:8])), NA))
           unlink(c(fx, fy)); ok })
verifier("#771 test_tost_intercept() et usp_tests() en appel direct : marge delta ou theta integer64 non applicable, motif exact",
         { a <- m$usp_ajuster(X, Y); b <- m$usp_bootstrap(a, B = 99, progres = FALSE)
           les_deux(function() {
             ligne <- function(...) Filter(function(l) grepl("TOST", l$test, fixed = TRUE), m$usp_tests(a, b, methode = "premium", ...))
             identical(m$test_tost_intercept(X, Y, a$pi, delta_abs = i64(9))$non_applicable, "marge") &&
               identical(m$test_tost_intercept(X, Y, a$pi, theta = i64(1))$non_applicable, "marge") &&
               all(vapply(list(ligne(delta_equiv = i64(9)), ligne(theta_equiv = i64(1))), function(l) length(l) == 1L &&
                 identical(l[[1L]]$type, "non applicable") && is.na(l[[1L]]$p_retenue) &&
                 identical(l[[1L]]$detail, paste("marge Delta invalide (sans delta_equiv : theta_equiv non fini, <= 0 ou de classe integer64 ;",
                                                 "ou delta_equiv non fini, <= 0 ou de classe integer64) : test non applicable")), NA)) }) })
verifier("#771 T et delta_equiv convertis par as.double(), methode posee : objet des nombres ordinaires",
         { r <- ln(X, Y, m, T = 6, delta_equiv = 9)
           identical(r$metadata$T, 6L) &&
             avec_methodes(METHODES_INTEGER64, memes(ln(X, Y, m, T = as.double(i64(6)), delta_equiv = as.double(i64(9))), r)) })
mutant_64 <- neuf()
assign("inherits", function(x, what, ...) !"integer64" %in% what && base::inherits(x, what, ...), envir = environment(mutant_64$run_engine))
verifier("#771 cas negatif : classe non controlee, methodes posees, T est ignore (8 annees, sigma_USP de la serie entiere) et delta_equiv calculee",
         { s <- ln(X, Y, m)$parametre_final$sigma_usp
           avec_methodes(METHODES_INTEGER64, {
             a <- ln(X, Y, mutant_64, T = i64(6)); b <- ln(X, Y, mutant_64, delta_equiv = i64(9))
             plein(a) && identical(a$metadata$T, 8L) && identical(a$parametre_final$sigma_usp, s) &&
               !identical(s, ln(X, Y, m, T = 6)$parametre_final$sigma_usp) && plein(b) }) })

## --- Triangle ------------------------------------------------------------------
m <- neuf(); simple_mw <- mw(TRI, m)
verifier("#732 reserve2 : triangle mts, session neuve puis apres calcul, objet de la matrice",
         memes(mw(ts(TRI, start = 2010)), simple_mw) && memes(mw(ts(TRI), m), simple_mw))
verifier("#732 reserve2 : noms de lignes et de colonnes d'une matrice gardes",
         { a <- mw(TRI_NOMS, m); plein(a) && identical(dimnames(a$triangle), dimnames(TRI_NOMS)) })
verifier("#732 reserve2 : data.frame lu comme la matrice de memes noms",
         memes(mw(as.data.frame(TRI), m), mw(as.matrix(as.data.frame(TRI)), m)))
verifier("#732 reserve2 : triangle integer64, matrice ou colonnes d'un data.frame : objet des doubles, ou refus motive",
         { g <- round(TRI * 1e8); d <- as.data.frame(g); di <- d
           di[] <- lapply(d, simuler_integer64); un <- d; un[[3L]] <- di[[3L]]
           ref_m <- mw(g, m); ref_d <- mw(d, m)
           avec_methodes(METHODES_INTEGER64["as.double"],
             memes(mw(simuler_integer64(g), m), ref_m) && memes(mw(di, m), ref_d) && memes(mw(un, m), ref_d)) &&
             all(vapply(list(simuler_integer64(g), di, un), function(t)
               identical(mw(t, m)$validation$erreurs, I_64("Triangle")), NA)) &&
             identical(mw_valider_triangle(simuler_integer64(g))$erreurs, I_64("Triangle")) })
# Noms que as.matrix() donne au triangle xts quand zoo est charge (xts le charge
# aussi) : colonnes "triangle.j", d'apres le nom de l'argument du moteur ; lignes,
# les dates de fin d'annee de simuler_xts() (xts) ou, lues comme un index zoo,
# leurs secondes depuis 1970 (zoo sans xts). Sans paquet : matrice nue.
verifier("#732 reserve2 : triangle xts, paquet non charge ou charge, objet de la matrice de memes noms",
         { attendu <- if (!isNamespaceLoaded("zoo")) simple_mw else {
             jours <- as.Date(sprintf("%d-12-31", 2010:2017))
             lignes <- if (isNamespaceLoaded("xts")) jours else as.numeric(jours) * 86400
             mw(structure(TRI, dimnames = list(as.character(lignes), paste0("triangle.", 1:8))), m) }
           memes(mw(simuler_xts(TRI), m), attendu) })
trace <- function(r, m) {
  a <- new.env(parent = m)
  sys.source(file.path(RACINE, "R", "display_helpers.R"), envir = a)
  a$.plotly_dispo <- function() FALSE
  grDevices::pdf(NULL); on.exit(grDevices::dev.off())
  a$plot_mw_reserve(r$plots_data)
  TRUE
}
verifier("#732 graphique des reserves trace pour un triangle mts", trace(mw(ts(TRI), m), m))

## --- Cas negatifs ----------------------------------------------------------------
verifier("#732 cas negatif : ni deux resultats NULL, ni deux refus, ni deux objets reduits ne sont dits identiques",
         !memes(NULL, NULL) && !memes(ln(as.list(X), Y, m), ln(as.list(X), Y, m)) &&
           !memes(simple[c("ok", "parametre_final")], simple[c("ok", "parametre_final")]))
verifier("#732 cas negatif : une replication decalee de deux ecarts machine est vue",
         { b <- simple; b$bootstrap$sigma_boot[1L] <- b$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)
           !memes(b, simple) })
mutant <- neuf()
assign(".engine_valeurs_simples", function(v, triangle = FALSE) v, envir = environment(mutant$run_engine))
verifier("#732 cas negatif : regle neutralisee, la matrice a une colonne et le triangle mts sont en defaut",
         { a <- ln(matrix(X), matrix(Y), mutant); b <- mw(ts(TRI), mutant)
           !memes(a, simple) && !refuse(a, NUM) && plein(b) && !memes(b, simple_mw) && leve_erreur(trace(b, mutant)) })
mutant_f <- neuf()
assign(".engine_defauts_forme", function(...) character(0), envir = environment(mutant_f$run_engine))
verifier("#732 cas negatif : controle de forme neutralise, un sigma_USP est rendu la ou un refus est attendu",
         { a <- list(ln(X10, Y11, mutant_f, T = 8), ln(X12, Y12, mutant_f), ln(XX, YY, mutant_f, T = 8),
                     ln(X10, Y10, mutant_f, plus_recent_en_dernier = FALSE))
           all(vapply(a, plein, NA)) && !any(vapply(a, function(r) refus_exact(r, P_XY), NA)) })
mutant_i <- neuf()
assign(".engine_entier64_illisible", function(v) FALSE, envir = environment(mutant_i$run_engine))
verifier("#732 cas negatif : lecture d'integer64 non controlee, les bits sont lus comme des valeurs",
         { a <- ln(simuler_integer64(XG), simuler_integer64(YG), mutant_i)
           !refus_exact(a, c(I_64("Serie x_t"), I_64("Serie y_t"))) && refuse(a, "hors du domaine numerique") })
verifier("#732 cas negatif : les methodes simulees sont retirees apres usage",
         { v <- simuler_integer64(1); avec_methodes(METHODES_INTEGER64["as.double"], identical(as.double(v), 1)) &&
             !identical(as.double(v), 1) })
verifier("#732 cas negatif : refus_exact() voit un motif change, double ou absent",
         { r <- ln(X10, Y11, m); d <- r; d$validation$erreurs <- c(P_XY, P_XY)
           refus_exact(r, P_XY) && !refus_exact(r, sub("2018", "2019", P_XY)) && !refus_exact(d, P_XY) &&
             !refus_exact(r, character(0)) && !refus_exact(NULL, P_XY) })
})

fin_fichier()
