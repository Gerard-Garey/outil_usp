###############################################################################
#  tests/unitaires/test_controles_entree.R  --  CONTROLES D'ENTREE
#
#  engine_valider_donnees(), mw_valider_triangle(), engine_lire_donnees_csv(),
#  usp_controle_donnees(), usp_lire_vecteur() / usp_charger() ; exports de
#  donnees engine_ecrire_csv() et engine_ecrire_xlsx() relus au bit (#488).
#  Cas valides, valeurs negatives ou nulles, NA, valeurs infinies, longueurs
#  differentes, T < 5, triangle non carre.
#  Reference : exigences de l'annexe XVII (B(2)(b) et D(2)(b), (c), (e) :
#  au moins 5 annees ; strict positivite requise par la loi lognormale et par
#  les rapports C(i,j+1)/C(i,j)) et article 219, paragraphe 1, point a),
#  renvoyant a l'article 19, paragraphe 1 (donnees completes).
#
#  Coupe en deux fichiers (issue #561, etape 4 de S8), sans perte : ce fichier
#  garde les sections engine_valider_donnees a mw_valider_triangle,
#  engine_lire_donnees_csv et suivantes (lectures de fichiers, temoin openxlsx,
#  exports) ; test_controles_entree_partie_2.R porte les sections "Donnees a
#  l'echelle extreme" (#88, #145), "Distance de Cook a toute echelle" (#153)
#  et "Pertes constantes" a "Avertissement volumes constants" (#189, #188,
#  #227, #213), qui partagent leurs aides (avec_injection, motifs, lignes de
#  reference). Seule definition lue par les deux : tri_usage, recopiee ici.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_controles_entree.R")

x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
contient <- function(txt, motif) any(grepl(motif, txt, fixed = TRUE))

## --- engine_valider_donnees ---------------------------------------------------
v <- engine_valider_donnees(x, y)
verifier("Validation : jeu de test valide (ok, aucune erreur, T = 8)",
         isTRUE(v$ok) && !length(v$erreurs) && v$T == 8)
verifier("Validation : T = 8 < 10 -> avertissement de credibilite partielle",
         contient(v$avertissements, "credibilite partielle"))
verifier("Validation : T = 5 accepte, T = 4 refuse (annexe XVII, B/C(2)(b))",
         isTRUE(engine_valider_donnees(x[1:5], y[1:5])$ok) &&
         !engine_valider_donnees(x[1:4], y[1:4])$ok &&
         contient(engine_valider_donnees(x[1:4], y[1:4])$erreurs, "au moins 5"))
verifier("Validation : x negatif ou nul refuse",
         !engine_valider_donnees(replace(x, 3, -1), y)$ok &&
         !engine_valider_donnees(replace(x, 3, 0), y)$ok)
verifier("Validation : y nul ou negatif refuse (lognormale)",
         !engine_valider_donnees(x, replace(y, 2, 0))$ok &&
         !engine_valider_donnees(x, replace(y, 2, -5))$ok)
verifier("Validation : NA dans x ou y refuse (art. 219(1)(a) -> art. 19(1)), sans erreur R",
         {
           a <- engine_valider_donnees(replace(x, 1, NA), y)
           b <- engine_valider_donnees(x, replace(y, 8, NaN))
           !a$ok && !b$ok && contient(a$erreurs, "manquantes")
         })
# Texte entier du motif (issue #585) : ancrage art. 219(1)(a) renvoyant a
# l'art. 19(1), et annexe XVII, B/C(1) et B/C(2)(b), au lieu de "art. 19"
# seul. Motif seul refuse : aucun autre controle ne se declenche sur ces
# series. Meme validation par run_engine() (ok = FALSE, sans erreur R).
motif_na585 <- paste0("Valeurs manquantes : le calibrage exige des series completes ",
                      "(art. 219, paragraphe 1, point a), renvoyant a l'art. 19, ",
                      "paragraphe 1 ; annexe XVII, B/C(1) et B/C(2)(b)).")
verifier("Validation : NA ou NaN dans x ou y, texte entier du motif (#585), appel direct et run_engine()",
         all(vapply(list(list(replace(x, 1, NA), y), list(x, replace(y, 8, NaN))), function(d) {
           v <- engine_valider_donnees(d[[1]], d[[2]])
           r <- run_engine(xt = d[[1]], yt = d[[2]], methode = "premium", segment = 1,
                           annexe = "II", B = B_MIN_USAGE, nature_donnees = "brutes",
                           date_reference = DATE_REFERENCE_TESTS)
           !v$ok && identical(v$erreurs, motif_na585) &&
             identical(r$ok, FALSE) && identical(r$validation$erreurs, motif_na585)
         }, logical(1))))
verifier("Validation : longueurs differentes refusees",
         {
           a <- engine_valider_donnees(x, y[-1])
           !a$ok && contient(a$erreurs, "meme longueur")
         })
verifier("Validation : vecteurs non numeriques refuses",
         !engine_valider_donnees(as.character(x), y)$ok &&
         !engine_valider_donnees(x > 110, y)$ok)
verifier("Validation : vecteurs vides refuses", !engine_valider_donnees(numeric(0), numeric(0))$ok)
verifier("Validation : avertissements ratio >= 5, amplitude >= 10, doublons",
         contient(engine_valider_donnees(x, replace(y, 1, 600))$avertissements, "Ratio") &&
         contient(engine_valider_donnees(replace(x, 1, 10), y)$avertissements, "Amplitude") &&
         contient(engine_valider_donnees(c(x, x[1]), c(y, y[1]))$avertissements, "Couples (x_t, y_t) dupliques detectes."))
verifier("Validation : T_min parametrable",
         !engine_valider_donnees(x, y, T_min = 9)$ok &&
         isTRUE(engine_valider_donnees(x[1:3], y[1:3], T_min = 3)$ok))
# Issue #33 (defaut releve par audit, repris de l'issue #7), corrige : Inf
# passait les controles (anyNA(Inf) est FALSE, Inf > 0) et run_engine()
# s'arretait sur une erreur R au lieu de renvoyer ok = FALSE.
verifier("Validation : valeur infinie dans y ou x refusee (#33)",
         !engine_valider_donnees(x, replace(y, 3, Inf))$ok &&
         !engine_valider_donnees(replace(x, 2, Inf), y)$ok &&
         !engine_valider_donnees(x, replace(y, 3, -Inf))$ok &&
         contient(engine_valider_donnees(x, replace(y, 3, Inf))$erreurs, "infinies"))
verifier("run_engine : valeur infinie -> ok = FALSE avec motif, sans erreur R (#33)",
         {
           r <- run_engine(xt = x, yt = replace(y, 3, Inf), methode = "premium",
                           segment = 1, annexe = "II", B = B_MIN_USAGE, nature_donnees = "brutes",
                           date_reference = DATE_REFERENCE_TESTS)
           identical(r$ok, FALSE) && contient(r$validation$erreurs, "infinies")
         })
## --- Marge du test d'equivalence (#33, complement d'audit de #58) ------------
# Avis d'actuary du 24/09/2026 : theta reel fini, 0 < theta < 1 ; delta_equiv
# (s'il est fourni) reel fini, 0 < Delta < moyenne(yt), theta alors ignore.
# Hors domaine : ok = FALSE avec un motif nommant le parametre.
marge_refusee <- function(th = 0.10, de = NULL, motif) {
  v <- engine_valider_donnees(x, y, theta_equiv = th, delta_equiv = de)
  !v$ok && contient(v$erreurs, motif)
}
verifier("Marge theta : NA, vide, multiple, texte, Inf, 0, negative, 1 et plus refuses",
         all(vapply(list(NA, NA_real_, numeric(0), NULL, c(0.1, 0.2), "0.1", Inf, -Inf, 0, -0.1, 1, 1.5),
                    function(th) marge_refusee(th = th, motif = "theta_equiv"), logical(1))))
verifier("Marge theta : 0 < theta < 1 accepte (0,10 ; 0,999 ; 1e-6), jeu valide inchange",
         all(vapply(c(0.10, 0.999, 1e-6), function(th)
           isTRUE(engine_valider_donnees(x, y, theta_equiv = th)$ok), logical(1))) &&
         identical(engine_valider_donnees(x, y), engine_valider_donnees(x, y, theta_equiv = 0.10)))
# Audit de #33 (C2) : la valeur refusee est restituee telle qu'elle a ete
# fournie (deparse), guillemets d'un texte compris.
verifier("Marge : valeur refusee restituee par deparse() (texte entre guillemets, vecteur en c(...)) (#33)",
         {
           e1 <- engine_valider_donnees(x, y, theta_equiv = "0.1")$erreurs
           e2 <- engine_valider_donnees(x, y, theta_equiv = c(0.1, 0.2))$erreurs
           e3 <- engine_valider_donnees(x, y, delta_equiv = "8")$erreurs
           e4 <- engine_valider_donnees(x, y, theta_equiv = NULL)$erreurs
           contient(e1, "(theta_equiv) = \"0.1\" :") && contient(e2, "(theta_equiv) = c(0.1, 0.2) :") &&
             contient(e3, "(delta_equiv) = \"8\" :") && contient(e4, "(theta_equiv) = vide :")
         })
# Issue #180 : la saisie() locale citait la marge refusee par deparse() a 15
# chiffres (1 + 2^-52 cite 1, -(1 + 2^-52) cite -1) ; .engine_saisie() la
# cite a 17 chiffres quand 15 ne la restituent pas, et garde "vide", les
# guillemets d'un texte et la forme c(...) d'un vecteur.
verifier("Marge : valeur refusee qui exige 17 chiffres citee a 17 chiffres (theta = 1 + 2^-52, Delta = -(1 + 2^-52)) (#180)",
         {
           e1 <- engine_valider_donnees(x, y, theta_equiv = 1 + 2^-52)$erreurs
           e2 <- engine_valider_donnees(x, y, delta_equiv = -(1 + 2^-52))$erreurs
           contient(e1, "(theta_equiv) = 1.0000000000000002 :") &&
             contient(e2, "(delta_equiv) = -1.0000000000000002 :")
         })
verifier("Marge : vide, texte entre guillemets, vecteur en c(...) et valeurs a 15 chiffres conserves (#180)",
         {
           cite <- function(th = 0.10, de = NULL)
             engine_valider_donnees(x, y, theta_equiv = th, delta_equiv = de)$erreurs
           contient(cite(th = NULL), "(theta_equiv) = vide :") &&
             contient(cite(th = numeric(0)), "(theta_equiv) = vide :") &&
             contient(cite(de = numeric(0)), "(delta_equiv) = vide :") &&
             contient(cite(th = "0.1"), "(theta_equiv) = \"0.1\" :") &&
             contient(cite(th = c(0.1, 0.2)), "(theta_equiv) = c(0.1, 0.2) :") &&
             contient(cite(de = c(1, 2)), "(delta_equiv) = c(1, 2) :") &&
             contient(cite(th = 1.5), "(theta_equiv) = 1.5 :") &&
             contient(cite(de = -0.3), "(delta_equiv) = -0.3 :") &&
             contient(cite(th = 5L), "(theta_equiv) = 5 :") &&       # entier scalaire cite comme le double (#583)
             contient(cite(th = c(a = 5L)), "(theta_equiv) = c(a = 5L) :") &&
             contient(cite(th = TRUE), "(theta_equiv) = TRUE :") &&
             contient(cite(th = NA_real_), "(theta_equiv) = NA (valeur manquante) :")
         })
# Issue #198 : le refus Delta >= moyenne(yt) citait Delta par format()
# (7 chiffres) et la moyenne par format(digits = 6) : Delta = moyenne =
# 80.999951 etait cite "80.99995" et "81", Delta < moyenne en apparence.
# Les deux valeurs sont desormais citees par .engine_saisie(), a 17
# chiffres quand 15 ne les restituent pas (u = 2^-46, ecart entre 81 et
# le double suivant : 81 + u et 81 + 2u sont cites "81" a 15 chiffres) ;
# une valeur que 15 chiffres restituent reste citee a 15 (170.01, 85.005).
verifier("Marge Delta >= moyenne(y) : Delta et moyenne cites par .engine_saisie(), 17 chiffres si necessaire (#198)",
         {
           u <- 2^-46
           cite <- function(yy, de) engine_valider_donnees(x, yy, delta_equiv = de)$erreurs
           e1 <- cite(rep(81 + u, 8), 81 + 2 * u)
           e2 <- cite(rep(81 + u, 8), 81 + u)
           e3 <- cite(rep(81, 8), 81 + u)
           e4 <- cite(rep(80.999951, 8), 80.999951)
           e5 <- cite(y, 2 * mean(y))
           identical(mean(rep(81 + u, 8)), 81 + u) &&
             contient(e1, "(delta_equiv) = 81.000000000000028, superieure ou egale a la perte moyenne (81.000000000000014)") &&
             contient(e2, "(delta_equiv) = 81.000000000000014, superieure ou egale a la perte moyenne (81.000000000000014)") &&
             contient(e3, "(delta_equiv) = 81.000000000000014, superieure ou egale a la perte moyenne (81)") &&
             contient(e4, "(delta_equiv) = 80.999951, superieure ou egale a la perte moyenne (80.999951)") &&
             contient(e5, "(delta_equiv) = 170.01, superieure ou egale a la perte moyenne (85.005)")
         })
verifier("Marge Delta : NA, vide, multiple, Inf, 0, negative, >= moyenne(y) refuses",
         all(vapply(list(NA, numeric(0), c(1, 2), Inf, 0, -1, mean(y), 2 * mean(y)),
                    function(de) marge_refusee(de = de, motif = "delta_equiv"), logical(1))))
verifier("Marge Delta fournie : theta ignore (theta = 5 ou NA accepte avec Delta = 8)",
         isTRUE(engine_valider_donnees(x, y, theta_equiv = 5, delta_equiv = 8)$ok) &&
         isTRUE(engine_valider_donnees(x, y, theta_equiv = NA, delta_equiv = 8)$ok))
verifier("run_engine : theta_equiv NA ou 1, delta_equiv vide -> ok = FALSE, sans erreur R",
         {
           r1 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                            theta_equiv = NA, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           r2 <- run_engine(xt = x, yt = y, methode = "reserve1", segment = 1, B = B_MIN_USAGE,
                            theta_equiv = 1, date_reference = DATE_REFERENCE_TESTS)
           r3 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                            delta_equiv = numeric(0), nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           identical(r1$ok, FALSE) && identical(r2$ok, FALSE) && identical(r3$ok, FALSE) &&
             contient(r1$validation$erreurs, "theta_equiv") &&
             contient(r3$validation$erreurs, "delta_equiv")
         })

## --- Profondeur T (issue #87) ------------------------------------------------
# Defaut releve par audit (audit leger de #33) : T = 5.5 donnait l'indice
# (n - T + 1):n = 3.5:8, soit les annees 3 a 7 (l'annee la plus recente
# ecartee en silence, sigma_USP 0,108587 au lieu de 0,111452) ; NA, Inf et un
# texte etaient ignores (T = 8) ; c(5, 6) et T = 9.5 > n levaient une erreur
# R. Attendu : ok = FALSE avec un motif, sans troncature ni erreur R.
T_refuses <- list(5.5, 7.5, 9.5, NA, NA_real_, Inf, -Inf, c(5, 6), "6", numeric(0), TRUE)
verifier("engine_valider_profondeur : NULL et entiers de [5 ; n] acceptes (5, 8, 6L)",
         identical(engine_valider_profondeur(NULL, 8), character(0)) &&
         all(vapply(list(5, 8, 6L, 7), function(t)
           identical(engine_valider_profondeur(t, 8), character(0)), logical(1))))
verifier("engine_valider_profondeur : non entier, NA, infini, multiple, texte, vide, logique refuses (motif 'entier')",
         all(vapply(T_refuses, function(t) {
           e <- engine_valider_profondeur(t, 8)
           length(e) == 1L && contient(e, "nombre entier d'annees")
         }, logical(1))))
# Issue #180 (extension Q-R9-2 (A)) : T = 8 + 1.8e-15, refuse comme non
# entier, etait cite "T = 8" par deparse() a 15 chiffres ; .engine_saisie()
# le cite a 17 chiffres, et garde "vide", "6" et c(5, 6).
verifier("engine_valider_profondeur : T refuse qui exige 17 chiffres cite a 17 chiffres ; vide, texte, vecteur conserves (#180)",
         contient(engine_valider_profondeur(8 + 1.8e-15, 10), "Profondeur T = 8.0000000000000018 :") &&
         contient(engine_valider_profondeur(5.5, 8), "Profondeur T = 5.5 :") &&
         contient(engine_valider_profondeur(numeric(0), 8), "Profondeur T = vide :") &&
         contient(engine_valider_profondeur("6", 8), "Profondeur T = \"6\" :") &&
         contient(engine_valider_profondeur(c(5, 6), 8), "Profondeur T = c(5, 6) :"))
verifier("engine_valider_profondeur : T > n et T < 5 refuses ; T_min parametrable",
         contient(engine_valider_profondeur(9, 8), "superieure au nombre d'annees fournies (8)") &&
         all(vapply(c(4, 0, -1), function(t)
           contient(engine_valider_profondeur(t, 8), "au moins 5"), logical(1))) &&
         identical(engine_valider_profondeur(3, 8, T_min = 1), character(0)))
verifier("run_engine : T refuse (5.5, NA, Inf, c(5, 6), '6', T > n entier ou non) -> ok = FALSE avec motif, sans erreur R (#87)",
         all(vapply(c(T_refuses[c(1, 3, 4, 6, 8, 9)], list(9)), function(t) {
           r <- tryCatch(run_engine(xt = x, yt = y, methode = "premium", segment = 1,
                                    B = B_MIN_USAGE, T = t, nature_donnees = "brutes",
                                    date_reference = DATE_REFERENCE_TESTS),
                         error = function(e) e)
           !inherits(r, "error") && identical(r$ok, FALSE) &&
             contient(r$validation$erreurs, "Profondeur T")
         }, logical(1))))
verifier("run_engine : T = 6 retient les 6 annees les plus recentes (metadata$T = 6), T = 8 equivaut a T absent",
         {
           r6 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                            T = 6, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           r8 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                            T = 8, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           r0 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                            nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           isTRUE(r6$ok) && identical(r6$metadata$T, 6L) &&
             identical(r6$donnees$xt, x[3:8]) && identical(r6$donnees$yt, y[3:8]) &&
             identical(r8$parametre_final, r0$parametre_final) && identical(r8$metadata$T, 8L)
         })
verifier("usp_charger : T non entier ou NA refuse (erreur explicite, pas de troncature) (#87)",
         {
           fx3 <- tempfile(fileext = ".csv"); fy3 <- tempfile(fileext = ".csv")
           writeLines(as.character(x), fx3); writeLines(as.character(y), fy3)
           e <- tryCatch(usp_charger(fx3, fy3, T = 5.5), error = function(e) conditionMessage(e))
           is.character(e) && grepl("nombre entier", e, fixed = TRUE) &&
             leve_erreur(usp_charger(fx3, fy3, T = NA))
         })

verifier("run_engine : T refuse -> aucun avertissement de serie retenue, validation$T = NA (#87, audit)",
         {
           r <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, B = B_MIN_USAGE,
                           T = 5.5, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           identical(r$ok, FALSE) && identical(r$validation$avertissements, character(0)) &&
             identical(r$validation$T, NA_integer_)
         })
verifier("engine_valider_profondeur : annexe XVII citee si T_min >= 5 seulement ; motif neutre sinon",
         contient(engine_valider_profondeur(5.5, 8), "annexe XVII") &&
         !contient(engine_valider_profondeur(5.5, 8, T_min = 1), "annexe XVII") &&
         identical(engine_valider_profondeur(0, 8, T_min = 1), "Profondeur T = 0 : T >= 1 attendu."))

# Matrice du triangle d'usage : copie des trois lignes de la section des controles
# d'usage (distance de Cook, deplacee dans test_controles_entree_partie_2.R lors
# de la coupe de #561), lue par les sections qui suivent ; a tenir identique.
tri_usage <- as.matrix(read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv")))
tri_usage <- unname(tri_usage[, colnames(tri_usage) != "i"])
storage.mode(tri_usage) <- "double"

## --- mw_valider_triangle -----------------------------------------------------
triangle <- function(n, f = 1.3, base = 100) {
  m <- matrix(NA_real_, n, n)
  for (i in 1:n) for (j in 1:(n - i + 1)) m[i, j] <- (base + 10 * i + j) * f^(j - 1)
  m
}
t5 <- triangle(5)
verifier("Triangle 5 x 5 valide : ok, I = J = 4",
         {
           r <- mw_valider_triangle(t5)
           isTRUE(r$ok) && r$I == 4 && r$J == 4 && !length(r$erreurs)
         })
verifier("Triangle : moins de 10 annees -> avertissement",
         contient(mw_valider_triangle(t5)$avertissements, "credibilite partielle"))
verifier("Triangle 4 x 4 refuse (D(2)(b) et (c))",
         {
           r <- mw_valider_triangle(triangle(4))
           !r$ok && contient(r$erreurs, "D(2)(b)") && contient(r$erreurs, "D(2)(c)")
         })
# #567, etape 6 de S6, C3 : le motif MW-04 ("Triangle non carre") est
# retire ; un triangle I > J est recevable, avec l'avertissement de
# geometrie (t1) en tete des avertissements (texte complet plus bas, #527).
verifier("Triangle 6 x 5 (I > J) recevable depuis #567 : aucun motif, avertissement de geometrie en tete",
         {
           r <- mw_valider_triangle(triangle(6)[, 1:5])
           isTRUE(r$ok) && !length(r$erreurs) && r$I == 5L && r$J == 4L &&
             startsWith(r$avertissements[1],
                        "Triangle a 6 annees d'accident et 5 annees de developpement : ") &&
             sum(startsWith(r$avertissements, "Triangle a ")) == 1L &&
             !contient(r$avertissements, "non carre")
         })
verifier("Triangle 5 x 6 (moins d'annees d'accident que de developpement) refuse (D(2)(e))",
         {
           r <- mw_valider_triangle(cbind(triangle(5), NA))
           !r$ok && contient(r$erreurs, "D(2)(e)")
         })
# #540, remarque R-1 : un triangle I < J ne recoit que le motif D(2)(e)
# (MW-03), sans "Triangle non carre" (motif MW-04, retire par #567) ni
# avertissement de geometrie.
verifier("Triangle 5 x 6 (I < J) : un seul motif, D(2)(e), sans \"non carre\" (#540, R-1)",
         {
           r <- mw_valider_triangle(cbind(triangle(5), NA))
           !r$ok && length(r$erreurs) == 1L && startsWith(r$erreurs, "D(2)(e)") &&
             !contient(r$erreurs, "non carre")
         })
verifier("Triangle : cellule observee manquante refusee",
         {
           m <- t5; m[2, 3] <- NA
           r <- mw_valider_triangle(m)
           !r$ok && contient(r$erreurs, "Cellule observee manquante : annee d'accident i = 1, annee de developpement j = 2.")
         })
verifier("Triangle : cumul nul ou negatif refuse",
         {
           m0 <- t5; m0[3, 1] <- 0; mn <- t5; mn[1, 5] <- -4
           !mw_valider_triangle(m0)$ok && !mw_valider_triangle(mn)$ok
         })
verifier("Triangle : cellule observee infinie refusee",
         {
           m <- t5; m[1, 2] <- Inf
           !mw_valider_triangle(m)$ok
         })
# Audit de #33 (C3) : une valeur non finie n'est pas une cellule manquante ;
# motif distinct, avec la position et la valeur.
verifier("Triangle : Inf, -Inf, NaN signales 'valeur non finie' (pas 'manquante'), NA reste 'manquante' (#33)",
         {
           m <- t5; m[1, 2] <- Inf; m[2, 1] <- -Inf; m[3, 2] <- NaN; m[1, 4] <- NA
           e <- mw_valider_triangle(m)$erreurs
           contient(e, "Valeur non finie en annee d'accident i = 0, annee de developpement j = 1 : Inf") &&
             contient(e, "Valeur non finie en annee d'accident i = 1, annee de developpement j = 0 : -Inf") &&
             contient(e, "Valeur non finie en annee d'accident i = 2, annee de developpement j = 1 : NaN") &&
             contient(e, "Cellule observee manquante : annee d'accident i = 0, annee de developpement j = 3.") &&
             !contient(e, "manquante : annee d'accident i = 0, annee de developpement j = 1.") && length(e) == 4L
         })
# Issue #527, groupe Merz-Wuthrich (MW-04 a MW-08 ; MW-04 retire par #567,
# remplace par l'avertissement de geometrie (t1), numeros non decales) :
# texte complet de chaque motif change, sur le gabarit du tableau du par.
# 7.2 de l'avis amont d'actuary, declenche par run_engine(methode = "reserve2") sur le triangle
# de tests/donnees (refus ok = FALSE, motif dans validation$erreurs, aucune
# erreur levee). Cellule designee par son annee d'accident i et son annee de
# developpement j.
refus_mw_527 <- function(t) {
  r <- tryCatch(run_engine(methode = "reserve2", triangle = t, segment = 1, annexe = "II",
                           B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS), error = function(e) e)
  if (inherits(r, "usp_engine") && identical(r$ok, FALSE) && is.null(r$validation$erreur_r))
    r$validation$erreurs else NA_character_
}
cellule_527 <- function(i, j, v) { t <- tri_usage; t[i + 1L, j + 1L] <- v; t }
# #567, etape 6 de S6, C3 : MW-04 retire ; le triangle 8 x 6 est calcule et
# recoit l'avertissement de geometrie, texte (t1) fixe en T0
# (docs/revues/20261120-s6-trapeze/t0-textes-etape6.md), une fois, en tete
# des avertissements de la validation.
verifier("run_engine reserve2 : triangle 8 x 6 (I > J) calcule depuis #567 (ancien MW-04) -> avertissement de geometrie (t1), texte complet, une fois, en tete",
         {
           r <- run_engine(methode = "reserve2", triangle = tri_usage[, 1:6], segment = 1, annexe = "II",
                           B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           t1 <- paste("Triangle a 8 annees d'accident et 6 annees de developpement : verifier qu'aucune",
                       "annee de developpement ne manque en fin de tableau (un triangle carre prive de ses",
                       "dernieres colonnes a la meme forme). Le calcul tient pour acheve a la derniere annee",
                       "de developpement fournie le developpement des annees d'accident i = 0 a 2 (reserve",
                       "nulle) : hypothese a justifier par l'entreprise, l'annexe XVII, section D, point",
                       "(2)(d), ne l'exigeant que de la premiere annee d'accident.")
           identical(r$ok, TRUE) && !length(r$validation$erreurs) &&
             identical(r$validation$avertissements[1], t1) &&
             sum(r$validation$avertissements == t1) == 1L
         })
# #540, remarque R-1 : triangle I < J (8 x 9) par run_engine() : refus ok = FALSE,
# un seul motif (MW-03), aucun "Triangle non carre".
verifier("run_engine reserve2 : triangle 8 x 9 (I < J) -> ok = FALSE, un seul motif D(2)(e), sans \"non carre\" (#540, R-1)",
         {
           e <- refus_mw_527(cbind(tri_usage, NA_real_))
           length(e) == 1L && !anyNA(e) && startsWith(e, "D(2)(e)") && !grepl("non carre", e, fixed = TRUE)
         })
verifier("run_engine reserve2 : MW-05, cellule observee vide -> texte complet du motif (#527)",
         identical(refus_mw_527(cellule_527(0, 2, NA)),
                   paste("Cellule observee manquante : annee d'accident i = 0, annee de",
                         "developpement j = 2.")))
verifier("run_engine reserve2 : MW-06, cellule Inf -> texte complet du motif (#527)",
         identical(refus_mw_527(cellule_527(0, 2, Inf)),
                   paste("Valeur non finie en annee d'accident i = 0, annee de developpement j = 2 :",
                         "Inf.")))
verifier("run_engine reserve2 : MW-07, cumul negatif -> texte complet du motif (#527)",
         identical(refus_mw_527(cellule_527(0, 2, -5)),
                   paste("Cumul non strictement positif : annee d'accident i = 0, annee de",
                         "developpement j = 2.")))
verifier("run_engine reserve2 : MW-08, une cellule 1e120, puis tout le triangle x 1e-110 (17 chiffres, decompte) -> textes complets (#527)",
         {
           fin <- paste("sigma_USP et les tests sont invariants par un changement d'unite commun a",
                        "toutes les cellules du triangle : exprimer les cumuls dans une unite qui les",
                        "ramene dans le domaine.")
           identical(refus_mw_527(cellule_527(0, 2, 1e120)),
                     paste("Cumul hors du domaine numerique [1e-50 ; 1e+50] en annee d'accident i = 0,",
                           "annee de developpement j = 2 : 1e+120 (> 1e+50, borne superieure).", fin)) &&
             identical(refus_mw_527(tri_usage * 1e-110),
                       paste("Cumul hors du domaine numerique [1e-50 ; 1e+50] en annee d'accident i = 0,",
                             "annee de developpement j = 0 : 3.0000000000000003e-108 (< 1e-50, borne",
                             "inferieure) ; 36 cellules observees hors du domaine.", fin))
         })
verifier("Triangle : data.frame ou matrice de caracteres refuses",
         !mw_valider_triangle(as.data.frame(t5))$ok &&
         !mw_valider_triangle(matrix(as.character(t5), 5))$ok)
verifier("Triangle : cumul decroissant accepte avec avertissement",
         {
           m <- t5; m[1, 3] <- m[1, 2] - 1
           r <- mw_valider_triangle(m)
           isTRUE(r$ok) && contient(r$avertissements, "cumul decroissant")
         })
# Issue #491 (decision du mainteneur du 08/11/2026, Q-55-3 (ii)) : toute
# cellule i + j > I non NA est signalee par un avertissement non bloquant,
# quelle que soit sa valeur ; .run_engine_mw() la met a NA avant le calcul
# (triangle restitue et decompte des cellules observees restreints).
tri491 <- local({
  m <- as.matrix(read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv")))
  m <- m[, colnames(m) != "i", drop = FALSE]
  storage.mode(m) <- "double"
  unname(m)
})
cel491 <- function(r) with(r$statistiques_descriptives, valeur[grandeur == "Cellules observees"])
verifier("Triangle de reference : aucune cellule sous la diagonale signalee, 36 cellules observees (#491)",
         {
           r <- run_engine(methode = "reserve2", triangle = tri491, segment = 1,
                           annexe = "II", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           isTRUE(r$ok) && !contient(r$validation$avertissements, "sous la diagonale") &&
             cel491(r) == 36 && contient(r$controles[[1]]$detail, "36 cellules observees")
         })
verifier("Rectangle 8 x 8 complete par C_chapeau : avertissement, 36 cellules, triangle restitue restreint, sigma_USP inchange (#491)",
         {
           rect <- mw_ajuster(tri491)$C_chapeau
           r0 <- run_engine(methode = "reserve2", triangle = tri491, segment = 1,
                            annexe = "II", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           r <- run_engine(methode = "reserve2", triangle = rect, segment = 1,
                           annexe = "II", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           av <- r$validation$avertissements
           isTRUE(r$ok) && !anyNA(rect) &&
             sum(grepl("sous la diagonale", av, fixed = TRUE)) == 1L &&
             contient(av, "(i = 1, j = 7), (i = 2, j = 6), (i = 2, j = 7), (i = 3, j = 5), (i = 3, j = 6) et 23 autre(s) (i : annee d'accident, j : annee de developpement)") &&
             cel491(r) == 36 && contient(r$controles[[1]]$detail, "36 cellules observees") &&
             identical(r$triangle, tri491) &&
             identical(r$parametre_final$sigma_usp, r0$parametre_final$sigma_usp) &&
             abs(r$parametre_final$sigma_usp - 0.04977646) < 5e-9
         })
verifier("Deux cellules sous la diagonale dont une negative : avertissement, pas de refus, 36 cellules (#491)",
         {
           m <- tri491; m[8, 2] <- -3; m[5, 6] <- 1000
           v <- mw_valider_triangle(m)
           l <- engine_lire_triangle(as.data.frame(m))
           r <- run_engine(methode = "reserve2", triangle = m, segment = 1,
                           annexe = "II", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           isTRUE(v$ok) && !length(v$erreurs) &&
             contient(v$avertissements, "sous la diagonale (i + j > I) en (i = 4, j = 5), (i = 7, j = 1) (i : annee d'accident, j : annee de developpement) :") &&
             isTRUE(l$ok) && contient(l$avertissements, "(i = 4, j = 5), (i = 7, j = 1)") &&
             isTRUE(r$ok) && cel491(r) == 36 && identical(r$triangle, tri491)
         })
verifier("Cellule NaN sous la diagonale signalee et remise a NA (#491)",
         {
           m <- tri491; m[8, 3] <- NaN
           v <- mw_valider_triangle(m)
           r <- run_engine(methode = "reserve2", triangle = m, segment = 1,
                           annexe = "II", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           isTRUE(v$ok) && contient(v$avertissements, "sous la diagonale (i + j > I) en (i = 7, j = 2) (i : annee d'accident, j : annee de developpement) :") &&
             isTRUE(r$ok) && cel491(r) == 36 && identical(r$triangle, tri491)
         })
verifier("Cellules sous la diagonale : 5 positions citees sans suffixe, 6 avec \"et 1 autre(s)\" (#491)",
         {
           m5 <- tri491; m5[8, 2:6] <- 1
           m6 <- tri491; m6[8, 2:7] <- 1
           a5 <- mw_valider_triangle(m5)$avertissements
           a6 <- mw_valider_triangle(m6)$avertissements
           contient(a5, "(i = 7, j = 1), (i = 7, j = 2), (i = 7, j = 3), (i = 7, j = 4), (i = 7, j = 5) (i : annee d'accident, j : annee de developpement) : hors") &&
             !contient(a5, "autre(s)") &&
             contient(a6, "(i = 7, j = 1), (i = 7, j = 2), (i = 7, j = 3), (i = 7, j = 4), (i = 7, j = 5) et 1 autre(s) (i : annee d'accident, j : annee de developpement) : hors")
         })

## --- engine_lire_donnees_csv --------------------------------------------------
df <- data.frame(t = c(2003, 2001, 2002, 2004, 2005), xt = c(3, 1, 2, 4, 5) * 100,
                 yt = c(3, 1, 2, 4, 5) * 70)
verifier("Lecture : colonnes t, xt, yt ; tri par t",
         {
           r <- engine_lire_donnees_csv(df)
           isTRUE(r$ok) && identical(r$xt, c(1, 2, 3, 4, 5) * 100) &&
             identical(r$yt, c(1, 2, 3, 4, 5) * 70) && r$n == 5
         })
verifier("Lecture : sans colonne t, ordre du fichier conserve",
         identical(engine_lire_donnees_csv(df[, c("xt", "yt")])$xt, df$xt))
verifier("Lecture : colonne manquante refusee avec message explicite",
         {
           r <- engine_lire_donnees_csv(df[, c("t", "xt")])
           !r$ok && contient(r$erreurs, "yt")
         })
verifier("Lecture : valeur non numerique refusee",
         !engine_lire_donnees_csv(data.frame(t = 1:5, xt = c("1", "2", "a", "4", "5"),
                                             yt = 1:5, stringsAsFactors = FALSE))$ok)
verifier("Lecture : tableau vide ou objet non tabulaire refuse",
         !engine_lire_donnees_csv(df[0, ])$ok && !engine_lire_donnees_csv(list(xt = 1))$ok)
# Issue #33 (defaut releve par audit, repris de l'issue #7), corrige :
# lecture d'un fichier d'echange.
verifier("Lecture : colonne facteur convertie par ses valeurs, non par ses codes (#33)",
         {
           f <- factor(c("104.2", "102.25", "109.34", "114.64", "118.41"))
           r <- engine_lire_donnees_csv(data.frame(t = factor(2001:2005), xt = f,
                                                   yt = factor(c("70", "80", "85", "90", "99"))))
           isTRUE(r$ok) && identical(r$xt, c(104.2, 102.25, 109.34, 114.64, 118.41)) &&
             identical(r$yt, c(70, 80, 85, 90, 99))
         })
# Avis d'actuary du 24/09/2026 : annees consecutives (lecture de l'outil,
# annexe XVII, B(3)(a)-(b) et C(3)(a)-(b)) ; doublon, trou, annee non
# entiere ou manquante : refus.
verifier("Lecture : annees t dupliquees ou non consecutives refusees (#33)",
         {
           a <- engine_lire_donnees_csv(data.frame(t = c(2001, 2001, 2002, 2003, 2004), xt = 1:5, yt = 1:5))
           b <- engine_lire_donnees_csv(data.frame(t = c(2001, 2003, 2005, 2007, 2009), xt = 1:5, yt = 1:5))
           c <- engine_lire_donnees_csv(data.frame(t = c(2001.5, 2002.5, 2003.5, 2004.5, 2005.5),
                                                   xt = 1:5, yt = 1:5))
           !a$ok && contient(a$erreurs, "dupliquee") && !b$ok &&
             contient(b$erreurs, "non consecutives") && !c$ok && contient(c$erreurs, "entiers")
         })
verifier("Lecture : colonne t incomplete ou non numerique refusee (tri non effectue en silence) (#33)",
         {
           a <- engine_lire_donnees_csv(data.frame(t = c(3, 1, NA, 2, 5), xt = 1:5, yt = 1:5))
           b <- engine_lire_donnees_csv(data.frame(t = c("2001", "2002", "x", "2004", "2005"),
                                                   xt = 1:5, yt = 1:5, stringsAsFactors = FALSE))
           !a$ok && contient(a$erreurs, "(ligne(s) de donnees 3)") && !b$ok
         })
verifier("Lecture : t consecutive dans le desordre -> triee en croissant",
         {
           r <- engine_lire_donnees_csv(data.frame(t = c(2005, 2003, 2004, 2001, 2002),
                                                   xt = c(5, 3, 4, 1, 2), yt = c(50, 30, 40, 10, 20)))
           isTRUE(r$ok) && identical(r$xt, c(1, 2, 3, 4, 5)) && identical(r$yt, c(10, 20, 30, 40, 50))
         })
# Issue #579 (decision D-S1-3) : colonne ni numerique, ni texte, ni facteur
# (logique, apres read.csv() par defaut ; Date ; POSIXct) lue NA par
# .en_numerique(), refusee avec ses positions (as.numeric() lisait TRUE 1 et
# une date en jours : sigma_USP rendu). Une colonne logique hors de t, xt et
# yt reste ignoree.
motif579d <- paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques",
                   "(colonne xt : ligne(s) de donnees 1, 2, 3, 4, 5 et 3 autre(s)).")
verifier("Lecture (#579) : colonne xt logique, Date ou POSIXct refusee avec ses positions (appel direct)",
         all(vapply(list(rep(TRUE, 8), as.Date("2020-01-01") + 0:7,
                         as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (0:7)), function(v) {
           r <- engine_lire_donnees_csv(data.frame(t = 1:8, xt = v, yt = y))
           !r$ok && identical(r$erreurs, motif579d)
         }, logical(1))))
verifier("Lecture (#579) : colonne t en Date refusee comme non numerique (appel direct)",
         {
           r <- engine_lire_donnees_csv(data.frame(t = as.Date("2020-01-01") + 0:7, xt = x, yt = y))
           !r$ok && contient(r$erreurs, "Colonne t incomplete ou non numerique (ligne(s) de donnees 1, 2, 3, 4, 5 et 3 autre(s))")
         })
verifier("Lecture (#579) : colonne logique hors de t, xt et yt ignoree (series lues a l'identique)",
         identical(engine_lire_donnees_csv(data.frame(t = 1:8, xt = x, yt = y, drapeau = c(TRUE, FALSE))),
                   engine_lire_donnees_csv(data.frame(t = 1:8, xt = x, yt = y))))

## --- engine_lire_triangle (#33, #4 piste 3) -----------------------------------
# Conversion fichier -> triangle en une fonction du moteur, puis
# mw_valider_triangle().
fichier_tri <- function(m) {
  d <- as.data.frame(m); names(d) <- paste0("j", seq_len(ncol(m)) - 1L)
  cbind(i = seq_len(nrow(m)), d)
}
verifier("engine_lire_triangle : colonne i ignoree, triangle 5 x 5 rendu tel quel",
         {
           r <- engine_lire_triangle(fichier_tri(t5))
           isTRUE(r$ok) && identical(r$triangle, t5) && r$I == 4 && r$J == 4
         })
verifier("engine_lire_triangle : colonnes facteur ou texte converties par leurs valeurs",
         {
           d <- fichier_tri(t5)
           d[] <- lapply(d, function(v) factor(ifelse(is.na(v), "", format(v, digits = 17))))
           r <- engine_lire_triangle(d)
           isTRUE(r$ok) && isTRUE(all.equal(r$triangle, t5, tolerance = 1e-15))
         })
verifier("engine_lire_triangle : cellule non numerique refusee (pas lue comme NA), avec sa position",
         {
           d <- fichier_tri(t5); d$j1 <- as.character(d$j1); d$j1[3] <- "abc"
           r <- engine_lire_triangle(d)
           !r$ok && contient(r$erreurs, "Cellule(s) non numerique(s) en (i = 2, j = 1)") && is.null(r$triangle)
         })
verifier("engine_lire_triangle : cellule texte \"Inf\" signalee 'valeur non finie', non 'manquante' (#33)",
         {
           d <- fichier_tri(t5); d$j1 <- as.character(d$j1); d$j1[1] <- "Inf"
           r <- engine_lire_triangle(d)
           !r$ok && contient(r$erreurs, "Valeur non finie en annee d'accident i = 0, annee de developpement j = 1 : Inf.") &&
             !contient(r$erreurs, "manquante") && is.null(r$triangle)
         })
verifier("engine_lire_triangle : erreurs de recevabilite de mw_valider_triangle() restituees",
         {
           d <- fichier_tri(t5); d$j2[2] <- NA
           r1 <- engine_lire_triangle(d)
           r2 <- engine_lire_triangle(fichier_tri(triangle(4)))
           !r1$ok && contient(r1$erreurs, "Cellule observee manquante : annee d'accident i = 1, annee de developpement j = 2.") && !r2$ok && contient(r2$erreurs, "D(2)(b)") &&
             !engine_lire_triangle(data.frame())$ok && !engine_lire_triangle(list(a = 1))$ok
         })
# Issue #518 : avertissements_lecture, sous-ensemble des avertissements propre
# au fichier lu (cellules renseignees sous la diagonale, #491), seul restitue
# par l'application au statut de demarrage et d'import ; le champ
# avertissements, calcule sans segment, reste inchange.
sous518 <- function(m) { m[nrow(m), 2] <- 1000; m[nrow(m) - 1L, 3:4] <- c(-3, NaN); m }
verifier("engine_lire_triangle : avertissements_lecture vide sans cellule sous la diagonale (8 x 8 et 10 x 10), avertissements inchanges (#518)",
         {
           r8 <- engine_lire_triangle(fichier_tri(triangle(8)))
           r10 <- engine_lire_triangle(fichier_tri(triangle(10)))
           isTRUE(r8$ok) && identical(r8$avertissements_lecture, character(0)) &&
             identical(r8$avertissements, mw_valider_triangle(triangle(8))$avertissements) &&
             length(r8$avertissements) == 2L && contient(r8$avertissements, "credibilite partielle") &&
             isTRUE(r10$ok) && identical(r10$avertissements_lecture, character(0)) &&
             identical(r10$avertissements, mw_valider_triangle(triangle(10))$avertissements)
         })
verifier("engine_lire_triangle : avertissements_lecture = le seul motif des cellules sous la diagonale (8 x 8 et 10 x 10), meme texte que mw_valider_triangle() avec ou sans segment (#518)",
         all(vapply(c(8L, 10L), function(n) {
           m <- sous518(triangle(n))
           r <- engine_lire_triangle(fichier_tri(m))
           av_seg <- mw_valider_triangle(m, segment = 1)$avertissements
           sd <- grep("sous la diagonale", r$avertissements, fixed = TRUE, value = TRUE)
           isTRUE(r$ok) && length(r$avertissements_lecture) == 1L && identical(r$avertissements_lecture, sd) &&
             identical(r$avertissements_lecture, grep("sous la diagonale", av_seg, fixed = TRUE, value = TRUE)) &&
             contient(r$avertissements_lecture, sprintf("(i = %d, j = 2), (i = %d, j = 3), (i = %d, j = 1) (i : annee d'accident, j : annee de developpement) :", n - 2L, n - 2L, n - 1L)) &&
             !contient(r$avertissements_lecture, "credibilite") && !contient(r$avertissements_lecture, "bruites") &&
             identical(r$avertissements, mw_valider_triangle(m)$avertissements)
         }, logical(1))))
verifier("engine_lire_triangle : avertissements_lecture vide sur un refus, meme a cellules sous la diagonale (#518)",
         {
           d <- fichier_tri(sous518(triangle(8))); d$j2[2] <- NA
           r <- engine_lire_triangle(d)
           !r$ok && identical(r$avertissements_lecture, character(0)) &&
             identical(engine_lire_triangle(data.frame())$avertissements_lecture, character(0))
         })

## --- Repere de profondeur : champ validation$repere_profondeur (#499) ---------
# Champ lu par l'affichage (en tete de l'onglet Tests et de la section 5 du
# rapport fige) : la chaine du repere non reglementaire (T < 10, I + 1 < 10),
# la meme que dans les avertissements, character(0) sinon et sur un refus
# sans avertissement.
REPERE_T8 <- paste("T = 8 : lois asymptotiques peu fiables.",
                   "Privilegier les p-values exactes ou Monte-Carlo.",
                   "Une p-value elevee ne demontre pas la validite de l'hypothese :",
                   "elle ne permet pas de la rejeter.")
REPERE_I8 <- paste("I + 1 = 8 annees d'accident : estimateurs de variance tres bruites en fin de triangle.",
                   "Une p-value elevee ne demontre pas la validite de l'hypothese :",
                   "elle ne permet pas de la rejeter.")
tri499 <- local({
  df <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
})
x12 <- c(x, 133.5, 136.0, 140.2, 141.8); y12 <- c(y, 90.1, 84.3, 101.7, 95.2)
verifier("repere_profondeur : premium T = 8 pose (texte exact, present une fois dans les avertissements), dans res$validation de run_engine() (#499)",
         {
           v <- engine_valider_donnees(x, y)
           r <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                           nature_donnees = "brutes", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           identical(v$repere_profondeur, REPERE_T8) && sum(v$avertissements == REPERE_T8) == 1L &&
             isTRUE(r$ok) && identical(r$validation$repere_profondeur, REPERE_T8) &&
             sum(r$validation$avertissements == REPERE_T8) == 1L
         })
verifier("repere_profondeur : T >= 10 vide (character(0)), y compris sur le bareme long a credibilite partielle (#499)",
         {
           v10 <- engine_valider_donnees(x12[1:10], y12[1:10], segment = 1)
           v12 <- engine_valider_donnees(x12, y12)
           isTRUE(v10$ok) && identical(v10$repere_profondeur, character(0)) &&
             contient(v10$avertissements, "credibilite partielle") &&
             isTRUE(v12$ok) && identical(v12$repere_profondeur, character(0)) &&
             !contient(v12$avertissements, "lois asymptotiques")
         })
verifier("repere_profondeur : reserve2 I + 1 = 8 pose dans res$validation de run_engine(), I + 1 = 10 vide (#499)",
         {
           r <- suppressWarnings(run_engine(methode = "reserve2", triangle = tri499, segment = 1,
                                            annexe = "II", B = B_MIN_USAGE,
                                            date_reference = DATE_REFERENCE_TESTS))
           v10 <- mw_valider_triangle(triangle(10))
           identical(mw_valider_triangle(tri499)$repere_profondeur, REPERE_I8) &&
             isTRUE(r$ok) && identical(r$validation$repere_profondeur, REPERE_I8) &&
             sum(r$validation$avertissements == REPERE_I8) == 1L &&
             isTRUE(v10$ok) && identical(v10$repere_profondeur, character(0))
         })
verifier("repere_profondeur : refus (ok = FALSE) -- champ present, character(0) sans avertissement (nature absente, T non entier, donnees refusees, triangle non numerique) ; refus de nature du triangle : garde, comme les avertissements (#499)",
         {
           rn <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II", B = B_MIN_USAGE,
                            date_reference = DATE_REFERENCE_TESTS)
           rt <- run_engine(xt = x12, yt = y12, methode = "premium", segment = 1, annexe = "II",
                            nature_donnees = "brutes", T = 8.5, B = B_MIN_USAGE,
                            date_reference = DATE_REFERENCE_TESTS)
           vd <- engine_valider_donnees(replace(x, 3, -1), y)
           vs <- engine_valider_serie_retenue(x12, y12, T = 8.5)
           rc <- run_engine(methode = "reserve2", triangle = matrix("a", 6, 6), segment = 1, annexe = "II",
                            date_reference = DATE_REFERENCE_TESTS)
           rb <- run_engine(methode = "reserve2", triangle = tri499, segment = 1, annexe = "II",
                            nature_donnees = "brutes", B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS)
           vide <- function(v) "repere_profondeur" %in% names(v) && identical(v$repere_profondeur, character(0))
           !rn$ok && vide(rn$validation) && !rt$ok && vide(rt$validation) &&
             !vd$ok && vide(vd) && !vs$validation$ok && vide(vs$validation) &&
             !rc$ok && vide(rc$validation) && vide(mw_valider_triangle("a")) &&
             !rb$ok && identical(rb$validation$repere_profondeur, REPERE_I8) &&
             REPERE_I8 %in% rb$validation$avertissements
         })

## --- Lignes et colonnes vides des fichiers lus (#483) -------------------------
# Regle commune aux series et au triangle, posee par
# .retirer_lignes_colonnes_vides() : lignes vides de fin retirees ; ligne vide
# intercalee ou en tete refusee (motifs distincts) ; colonne vide sans en-tete
# en bord retiree, sauf au bord gauche du triangle, apres i s'il existe et
# precede les donnees (#520) ; triangle : colonne vide intercalee ou portant
# un en-tete refusee ; meme motif quel que soit le chemin (openxlsx, lecteur
# interne, data.frame d'un CSV lu en texte avec ses lignes vides).
xt483 <- 100:108; yt483 <- 60 + (0:8)
ser483 <- data.frame(xt = xt483, yt = yt483)
avec_vide <- function(d, k) d[append(seq_len(nrow(d)), NA, after = k - 1), , drop = FALSE]
# Forme d'un CSV lu en texte (colClasses = "character", blank.lines.skip = FALSE)
en_texte <- function(d) { d[] <- lapply(d, function(v) ifelse(is.na(v), "", as.character(v))); d }
# Colonne vide de nom nom inseree apres la colonne k
col_vide <- function(d, k, nom) {
  d2 <- cbind(d[, seq_len(k), drop = FALSE], NA, d[, setdiff(seq_len(ncol(d)), seq_len(k)), drop = FALSE])
  names(d2)[k + 1] <- nom; d2
}
MOTIF483 <- "Ligne(s) vide(s) intercalee(s) (ligne(s) de donnees 4) : une ligne vide est refusee comme annee manquante presumee"
verifier("Lignes vides (#483) : ligne vide intercalee dans des series sans t refusee, motif citant B(3)(a) et (b), C(3)(a) et (b)",
         {
           r <- engine_lire_donnees_csv(avec_vide(ser483, 4))
           !r$ok && length(r$erreurs) == 1 && contient(r$erreurs, MOTIF483) &&
             contient(r$erreurs, "(B(3)(a) et (b), C(3)(a) et (b))") && !contient(r$erreurs, "(2)(b)") && is.null(r$xt)
         })
verifier("Lignes vides (#483) : meme motif pour un data.frame de chaines (CSV lu en texte, cellules vides ou blanches)",
         {
           d <- en_texte(avec_vide(ser483, 4)); d$yt[4] <- "  "
           identical(engine_lire_donnees_csv(d)$erreurs,
                     engine_lire_donnees_csv(avec_vide(ser483, 4))$erreurs)
         })
verifier("Lignes vides (#483) : ligne vide en tete (sous l'en-tete) refusee par un motif distinct (\"en tete\")",
         {
           e <- engine_lire_donnees_csv(avec_vide(ser483, 1))$erreurs
           length(e) == 1 && contient(e, "Ligne(s) vide(s) en tete, sous l'en-tete (ligne(s) de donnees 1)") &&
             !contient(e, "intercalee")
         })
verifier("Lignes vides (#483) : lignes vides de fin retirees sans refus, series identiques",
         {
           r0 <- engine_lire_donnees_csv(ser483)
           d <- rbind(ser483, NA, NA)
           identical(engine_lire_donnees_csv(d), r0) &&
             identical(engine_lire_donnees_csv(en_texte(d)), r0)
         })
verifier("Lignes vides (#483) : fichier avec colonne t sans ligne vide inchange (tri, trou d'annee refuse)",
         {
           d <- data.frame(t = c(2003, 2001, 2002, 2004:2009), xt = xt483, yt = yt483)
           r <- engine_lire_donnees_csv(d)
           b <- engine_lire_donnees_csv(data.frame(t = c(2001:2003, 2005:2010), xt = xt483, yt = yt483))
           isTRUE(r$ok) && identical(r$xt, c(101, 102, 100, 103:108)) &&
             !b$ok && contient(b$erreurs, "non consecutives")
         })
verifier("Lignes vides (#483) : fichier avec colonne t a ligne vide intercalee refuse par le meme motif",
         {
           d <- avec_vide(data.frame(t = 2001:2009, xt = xt483, yt = yt483), 4)
           identical(engine_lire_donnees_csv(d)$erreurs,
                     engine_lire_donnees_csv(avec_vide(ser483, 4))$erreurs)
         })
verifier("Lignes vides (#483) : tableau fait de lignes vides seules refuse comme vide",
         contient(engine_lire_donnees_csv(ser483[1:2, ][NA_integer_, ])$erreurs, "Fichier vide"))
verifier("Colonnes vides (#483) : series, colonne vide sans en-tete retiree (bord ou intercalee), series identiques",
         {
           r0 <- engine_lire_donnees_csv(ser483)
           all(vapply(list(col_vide(ser483, 0, "X1"), col_vide(ser483, 1, "X2"), col_vide(ser483, 2, "V3"),
                           en_texte(col_vide(ser483, 1, ""))),
                      function(d) identical(engine_lire_donnees_csv(d), r0), logical(1)))
         })
tri483 <- fichier_tri(triangle(6))
verifier("Lignes vides (#483) : triangle a ligne vide intercalee refuse (colonne i comprise), D(1) et D(3)(a)-(b) cites, CSV texte compris",
         {
           r <- engine_lire_triangle(avec_vide(tri483, 4))
           r2 <- engine_lire_triangle(en_texte(avec_vide(tri483, 4)))
           !r$ok && is.null(r$triangle) &&
             contient(r$erreurs, "Ligne(s) vide(s) intercalee(s) dans le triangle (ligne(s) de donnees 4)") &&
             contient(r$erreurs, "(D(1), D(3)(a) et (b))") && !contient(r$erreurs, "D(2)(b)") && identical(r2$erreurs, r$erreurs)
         })
verifier("Lignes vides (#483) : triangle a ligne vide en tete refuse par le motif \"en tete\"",
         contient(engine_lire_triangle(avec_vide(tri483, 1))$erreurs,
                  "Ligne(s) vide(s) en tete dans le triangle, sous l'en-tete (ligne(s) de donnees 1)"))
verifier("Lignes vides (#483) : triangle a lignes vides de fin lu comme sans elles",
         {
           r0 <- engine_lire_triangle(tri483)
           isTRUE(r0$ok) && identical(engine_lire_triangle(rbind(tri483, NA, NA)), r0) &&
             isTRUE(all.equal(engine_lire_triangle(en_texte(rbind(tri483, NA)))$triangle, r0$triangle,
                              tolerance = 1e-15))
         })
# Bord gauche du triangle (#520, regle R-a) : une colonne vide sans en-tete
# entre i et j0 n'est plus retiree (cas col_vide(tri483, 1, "V2"), accepte
# par #483, desormais refuse par le motif de #520, test suivant).
verifier("Colonnes vides (#483, #520) : triangle, colonne vide sans en-tete en bord (gauche avant i, droite) retiree",
         {
           r0 <- engine_lire_triangle(tri483)
           # forme texte : valeurs ecrites par as.character() (15 chiffres), d'ou all.equal()
           all(vapply(list(col_vide(tri483, 0, "X1"), col_vide(tri483, 7, "X8")),
                      function(d) identical(engine_lire_triangle(d), r0), logical(1))) &&
             isTRUE(all.equal(engine_lire_triangle(en_texte(col_vide(tri483, 7, ""))), r0,
                              tolerance = 1e-15)) &&
             isTRUE(all.equal(engine_lire_triangle(en_texte(col_vide(tri483, 0, ""))), r0,
                              tolerance = 1e-15))
         })
# Issue #520 (regle R-a, decision du mainteneur D1 du 11/11/2026 ; texte fixe
# par l'avis amont d'actuary sur K2, par. 1.1) : colonne vide sans en-tete
# avant la premiere colonne de developpement renseignee, et apres i si i
# existe, refusee comme annee de developpement 0 manquante presumee, avec ou
# sans colonne i ; le motif tenait lieu de "Triangle non carre" (MW-04,
# retire par #567). Colonne numerotee par sa position dans le tableau lu,
# colonne i comprise.
motif520 <- function(cols)
  sprintf(paste("Colonne(s) vide(s) sans en-tete avant la premiere colonne renseignee du triangle (colonne(s) %s) :",
                "annee de developpement 0 manquante presumee ; la renseigner, ou retirer la colonne vide",
                "si le triangle commence bien a l'annee de developpement 0."), cols)
tri520 <- fichier_tri(triangle(8))
# Colonne j0 videe, sans en-tete ("" : CSV lu avec check.names = FALSE)
c0_520 <- function(avec_i = TRUE, nom = "") {
  d <- tri520; d$j0 <- NA; names(d)[2] <- nom
  if (avec_i) d else d[, -1, drop = FALSE]
}
# n colonnes vides sans en-tete inserees apres la colonne k
vides520 <- function(d, k, n) {
  v <- as.data.frame(matrix(NA, nrow(d), n))
  d2 <- cbind(d[, seq_len(k), drop = FALSE], v, d[, setdiff(seq_len(ncol(d)), seq_len(k)), drop = FALSE])
  names(d2) <- append(names(d), rep("", n), after = k); d2
}
verifier("Colonne 0 vide (#520) : triangle 8 x 8 a colonne 0 vide sans en-tete refuse, sans i (colonne 1) et avec i (colonne 2), motif seul, CSV texte compris",
         {
           a <- engine_lire_triangle(c0_520(FALSE)); b <- engine_lire_triangle(c0_520(TRUE))
           !a$ok && is.null(a$triangle) && identical(a$erreurs, motif520("1")) &&
             !b$ok && is.null(b$triangle) && identical(b$erreurs, motif520("2")) &&
             identical(engine_lire_triangle(en_texte(c0_520(FALSE)))$erreurs, a$erreurs) &&
             identical(engine_lire_triangle(en_texte(c0_520(TRUE)))$erreurs, b$erreurs) &&
             identical(engine_lire_triangle(c0_520(FALSE, "X1"))$erreurs, a$erreurs) &&
             identical(engine_lire_triangle(c0_520(TRUE, "V2"))$erreurs, b$erreurs)
         })
verifier("Colonne 0 vide (#520) : colonne vide sans en-tete entre i et j0 refusee (accepte par #483), triangle 8 x 8 complet decale sans i refuse",
         {
           identical(engine_lire_triangle(col_vide(tri483, 1, "V2"))$erreurs, motif520("2")) &&
             identical(engine_lire_triangle(vides520(tri520[, -1], 0, 1))$erreurs, motif520("1"))
         })
verifier("Colonne 0 vide (#520) : deux colonnes vides sans en-tete a gauche refusees et citees, sans i (1, 2) et avec i (2, 3) ; colonne avant i seule non citee",
         {
           identical(engine_lire_triangle(vides520(tri520[, -1], 0, 2))$erreurs, motif520("1, 2")) &&
             identical(engine_lire_triangle(vides520(tri520, 1, 2))$erreurs, motif520("2, 3")) &&
             identical(engine_lire_triangle(vides520(vides520(tri520, 1, 1), 0, 1))$erreurs, motif520("3"))
         })
verifier("Colonne 0 vide (#520) : colonne vide avant i retiree sans message ; colonne 0 vide portant un en-tete refusee par LE-06 inchange, sans le motif de #520",
         {
           r0 <- engine_lire_triangle(tri520)
           e_i <- engine_lire_triangle(c0_520(TRUE, "j0"))$erreurs
           e_s <- engine_lire_triangle(c0_520(FALSE, "j0"))$erreurs
           isTRUE(r0$ok) && identical(engine_lire_triangle(vides520(tri520, 0, 1)), r0) &&
             identical(e_i, paste("Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 2,",
                                  "d'en-tete(s) j0) : annee de developpement sans valeur ; la renseigner",
                                  "ou retirer la colonne.")) &&
             identical(e_s, sub("colonne(s) 2,", "colonne(s) 1,", e_i, fixed = TRUE))
         })
# Precision (B) d'actuary sur R-a : seule une colonne placee avant une
# colonne i qui precede elle-meme les donnees est retiree sans message ; i en
# fin de tableau ne protege aucune colonne vide de gauche.
verifier("Colonne 0 vide (#520, precision (B)) : i en fin de tableau, colonne 0 vide sans en-tete (\"\", j1..j7, i) refusee colonne 1, au lieu de \"Triangle non carre\"",
         {
           d <- c0_520(TRUE); d <- d[, c(2:9, 1)]
           identical(names(d), c("", paste0("j", 1:7), "i")) &&
             identical(engine_lire_triangle(d)$erreurs, motif520("1"))
         })
verifier("Colonne 0 vide (#520, precision (B)) : 8 x 8 complet, i en fin, colonne vide a gauche refusee (colonne 1)",
         identical(engine_lire_triangle(vides520(tri520[, c(2:9, 1)], 0, 1))$erreurs, motif520("1")))
verifier("Colonne 0 vide (#520, precision (B)) : colonne vide a gauche, i entre j6 et j7 (\"\", j0..j6, i, j7) refusee (colonne 1)",
         {
           d <- vides520(tri520[, c(2:8, 1, 9)], 0, 1)
           identical(names(d), c("", paste0("j", 0:6), "i", "j7")) &&
             identical(engine_lire_triangle(d)$erreurs, motif520("1"))
         })
# #567, etape 6 de S6, C3 (inventaire de la consigne d'architect, par. 1.4,
# point 4 ; decision du mainteneur du 21/11/2026) : depuis le retrait de
# MW-04, le carre 8 x 8 prive de sa colonne j7 a la forme d'un trapeze 8 x 7
# et en est indiscernable ; il est accepte, l'avertissement de geometrie
# (t1) etant son seul signal (aucun motif dedie).
verifier("Colonne 0 vide (#520) : carre 8 x 8 prive de sa colonne j7 accepte depuis #567 (ancien motif \"Triangle non carre\"), aucun motif, avertissement de geometrie (t1) une fois",
         {
           r <- engine_lire_triangle(tri520[, -9])
           isTRUE(r$ok) && !length(r$erreurs) && identical(dim(r$triangle), c(8L, 7L)) &&
             sum(startsWith(r$avertissements,
                            "Triangle a 8 annees d'accident et 7 annees de developpement : ")) == 1L &&
             sum(startsWith(r$avertissements, "Triangle a ")) == 1L
         })
verifier("Colonnes vides (#483) : triangle, colonne vide intercalee refusee (annee de developpement manquante), en-tete ou non",
         {
           a <- engine_lire_triangle(col_vide(tri483, 3, "X4"))
           b <- engine_lire_triangle(col_vide(tri483, 3, "j9"))
           !a$ok && contient(a$erreurs, "Colonne(s) vide(s) intercalee(s) dans le triangle (colonne(s) 4)") &&
             contient(a$erreurs, "annee de developpement manquante presumee") && identical(b$erreurs, a$erreurs)
         })
verifier("Colonnes vides (#483) : triangle, colonne vide en bord portant un en-tete refusee, en-tete cite",
         {
           r <- engine_lire_triangle(col_vide(tri483, 7, "j6"))
           !r$ok && contient(r$erreurs, "Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 8, d'en-tete(s) j6)")
         })
# Reserve de la revue de #483 : "X<n>" / "V<n>" n'est un en-tete genere qu'a
# sa position n. Un triangle CSV a en-tetes "0" a "6", colonne "6" vide, lu
# par read.csv avec check.names = TRUE ("X6" en 8e colonne), etait retire sans
# message alors que le meme tableau en xlsx (en-tete "6") etait refuse.
verifier("Colonnes vides (#483) : en-tete \"X<n>\" hors de sa position (en-tete \"6\" lu \"X6\" par read.csv) refuse comme en-tete reel, comme en xlsx",
         {
           d <- col_vide(tri483, 7, "6"); names(d) <- c("i", 0:5, "6")
           f <- tempfile(fileext = ".csv")
           utils::write.csv(d, f, row.names = FALSE, na = "")
           a <- utils::read.csv(f, stringsAsFactors = FALSE)          # check.names = TRUE
           b <- utils::read.csv(f, colClasses = "character", blank.lines.skip = FALSE,
                                check.names = FALSE, na.strings = character(0))
           unlink(f)
           ra <- engine_lire_triangle(a); rb <- engine_lire_triangle(b); rd <- engine_lire_triangle(d)
           identical(names(a)[8], "X6") && identical(names(b)[8], "6") &&
             !ra$ok && contient(ra$erreurs, "Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 8, d'en-tete(s) X6)") &&
             !rb$ok && identical(rb$erreurs, rd$erreurs) &&
             contient(rd$erreurs, "Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 8, d'en-tete(s) 6)") &&
             identical(.entete_absent(c("X1", "V2", "X2", "V1", "X", "X.1", "", NA)),
                       c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE))
         })
# En-tetes non UTF-8 (#483, avec #99) : un CSV lu en texte avec
# check.names = FALSE (application) garde un en-tete Windows-1252 ou les
# octets d'un fichier binaire ; les motifs qui le citent restent de l'UTF-8
# valide en locale UTF-8 (en-tete declare Latin-1, octets inchanges), sans
# avertissement R. Hors locale UTF-8, comportement inchange (non verifie ici).
if (isTRUE(l10n_info()[["UTF-8"]])) {
  e1252_483 <- rawToChar(c(charToRaw("ann"), as.raw(0xe9), charToRaw("e")))
  sans_car_483 <- rawToChar(as.raw(c(0x61, 0x81, 0x62)))
  avert483 <- function(expr) {
    w <- character(0)
    v <- withCallingHandlers(expr, warning = function(x) {
      w <<- c(w, conditionMessage(x)); invokeRestart("muffleWarning") })
    list(v = v, w = w)
  }
  verifier("En-tetes non UTF-8 (#483, #99) : motifs \"Colonnes presentes\" et \"portant un en-tete\" en UTF-8 valide, en-tete Windows-1252 cite \"annee\" accentue, sans avertissement",
           {
             d <- data.frame(a = c("1", "2"), b = c("3", "4"), stringsAsFactors = FALSE)
             names(d) <- c(e1252_483, "primes")
             s1 <- avert483(engine_lire_donnees_csv(d))
             tri <- en_texte(col_vide(tri483, 7, sans_car_483)); names(tri)[8] <- e1252_483
             s2 <- avert483(engine_lire_triangle(tri))
             tri[2, 8] <- "x"; names(tri)[8] <- sans_car_483
             s3 <- avert483(engine_lire_triangle(tri))
             !s1$v$ok && validUTF8(s1$v$erreurs) &&
               contient(s1$v$erreurs, "Colonnes presentes : année, primes.") &&
               !s2$v$ok && validUTF8(s2$v$erreurs) &&
               contient(s2$v$erreurs, "(colonne(s) 8, d'en-tete(s) année)") &&
               !s3$v$ok && validUTF8(s3$v$erreurs) && contient(s3$v$erreurs, "Cellule(s) non numerique(s)") &&
               !length(c(s1$w, s2$w, s3$w))
           })
  verifier("En-tetes non UTF-8 (#483) : triangle accepte a en-tete de developpement \"a<81>b\", lu comme l'application, sans avertissement et identique au triangle a en-tetes ASCII",
           {
             f <- tempfile(fileext = ".csv")
             d <- tri483; names(d)[4] <- "ZZ"
             utils::write.csv(d, f, row.names = FALSE, na = "")
             l <- readLines(f); l[1] <- sub("\"ZZ\"", sans_car_483, l[1], fixed = TRUE, useBytes = TRUE)
             writeLines(l, f, useBytes = TRUE)
             lu <- engine_lire_csv(f)
             unlink(f)
             s4 <- avert483(engine_lire_triangle(lu))
             !validUTF8(names(lu)[4]) && isTRUE(s4$v$ok) && !length(s4$w) &&
               isTRUE(all.equal(s4$v$triangle, engine_lire_triangle(tri483)$triangle, tolerance = 1e-15))
           })
} else cat("  [saute] en-tetes non UTF-8 (#483, #99) : locale de la batterie non UTF-8\n")
# Cellule texte "NA" (#483, decision par defaut de la session, soumise au
# mainteneur) : toujours refusee (alignee sur xlsx, na.strings =
# character(0)), le motif le dit par une phrase fixe ; absente sans "NA".
verifier("Cellule texte \"NA\" (#483) : refus motive par une phrase fixe, series et triangle ; phrase absente pour une autre cellule non numerique",
         {
           s_na <- engine_lire_donnees_csv(data.frame(xt = c("100", " NA ", "102", "103", "104"),
                                                      yt = c("60", "61", "62", "63", "64"), stringsAsFactors = FALSE))
           s_x <- engine_lire_donnees_csv(data.frame(xt = c("100", "x", "102", "103", "104"),
                                                     yt = c("60", "61", "62", "63", "64"), stringsAsFactors = FALSE))
           t_txt <- en_texte(tri483); t_txt$j2[2] <- "NA"
           t_x <- en_texte(tri483); t_x$j2[2] <- "x"
           r_na <- engine_lire_triangle(t_txt); r_x <- engine_lire_triangle(t_x)
           identical(s_na$erreurs, paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2).",
                                         "Une cellule \"NA\" est lue comme du texte, non comme une valeur manquante : renseigner la valeur.")) &&
             identical(s_x$erreurs, "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2).") &&
             identical(r_na$erreurs, paste("Cellule(s) non numerique(s) en (i = 1, j = 2) (i : annee d'accident, j : annee de developpement).",
                                           "Une cellule \"NA\" est lue comme du texte : renseigner la valeur, ou laisser vide une cellule non observee.")) &&
             identical(r_x$erreurs, "Cellule(s) non numerique(s) en (i = 1, j = 2) (i : annee d'accident, j : annee de developpement).")
         })
# Issue #527, groupe lecteurs (LE-06, LE-07, LE-13) : texte complet de chaque
# motif change, sur le gabarit du tableau du par. 7.2 de l'avis amont
# d'actuary, par appel reel du lecteur (engine_lire_donnees_csv(),
# engine_lire_triangle()) sur un tableau lu en texte, comme a l'import.
ser_527 <- data.frame(t = as.character(2015:2022),
                      xt = as.character(c(100, 110, 125, 130, 145, 150, 165, 170)),
                      yt = as.character(c(70, 80, 85, 95, 100, 102, 120, 118)),
                      stringsAsFactors = FALSE)
tri_527 <- local({
  d <- as.data.frame(tri_usage); names(d) <- as.character(0:7)
  d[] <- lapply(d, function(v) ifelse(is.na(v), "", as.character(v)))
  cbind(i = as.character(0:7), d, stringsAsFactors = FALSE)
})
PHRASE_NA_SERIE_527 <- paste("Une cellule \"NA\" est lue comme du texte, non comme une valeur",
                             "manquante : renseigner la valeur.")
PHRASE_NA_TRI_527 <- paste("Une cellule \"NA\" est lue comme du texte : renseigner la valeur, ou",
                           "laisser vide une cellule non observee.")
verifier("engine_lire_triangle : LE-06, une puis deux colonnes vides a en-tete au bord -> textes complets (#527)",
         {
           d1 <- tri_527; d1[["7"]] <- ""
           d2 <- tri_527; d2[["8"]] <- ""; d2[["9"]] <- ""
           identical(engine_lire_triangle(d1)$erreurs,
                     paste("Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 9,",
                           "d'en-tete(s) 7) : annee de developpement sans valeur ; la renseigner ou",
                           "retirer la colonne.")) &&
             identical(engine_lire_triangle(d2)$erreurs,
                       paste("Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 10, 11,",
                             "d'en-tete(s) 8, 9) : annee de developpement sans valeur ; la renseigner ou",
                             "retirer la colonne."))
         })
# #550 (O2) : la liste des en-tetes de LE-06 est coupee a cinq par liste(),
# comme celle des numeros de colonne, et le reste est dit (" et N autre(s)") ;
# chaque en-tete est echappe par .echapper_texte() (tabulation -> \t, espace
# insecable -> \u00a0). Six colonnes vides a en-tete : "10, 11, 12, 13, 14 et
# 1 autre(s)" deux fois ; sept : "et 2 autre(s)" deux fois.
verifier("engine_lire_triangle : LE-06, six puis sept colonnes vides a en-tete au bord -> les deux listes signalent le reste ; en-tetes echappes (#550)",
         {
           ajoute <- function(noms) {
             d <- tri_527
             for (n in noms) d[[n]] <- ""
             d
           }
           suite <- function(col, ent) paste0("Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) ",
                                              col, ", d'en-tete(s) ", ent, ") : annee de developpement sans valeur ; ",
                                              "la renseigner ou retirer la colonne.")
           plain <- paste0("vide", 1:5)
           e6 <- engine_lire_triangle(ajoute(c(plain, "vide6")))$erreurs
           e7 <- engine_lire_triangle(ajoute(c(plain, "vide6", "vide7")))$erreurs
           ec <- engine_lire_triangle(ajoute(c("vide1", "v\tide2", paste0("vide3", intToUtf8(0xA0)),
                                               "vide4", "vide5", "vide6")))$erreurs
           identical(e6, suite("10, 11, 12, 13, 14 et 1 autre(s)", "vide1, vide2, vide3, vide4, vide5 et 1 autre(s)")) &&
             identical(e7, suite("10, 11, 12, 13, 14 et 2 autre(s)", "vide1, vide2, vide3, vide4, vide5 et 2 autre(s)")) &&
             identical(ec, suite("10, 11, 12, 13, 14 et 1 autre(s)",
                                 "vide1, v\\tide2, vide3\\u00a0, vide4, vide5 et 1 autre(s)"))
         })
verifier("engine_lire_donnees_csv : LE-07, une colonne, puis deux colonnes a plus de cinq cellules et cellule \"NA\" -> textes complets (#527)",
         {
           s1 <- ser_527; s1$xt[3] <- "abc"
           s2 <- ser_527; s2$xt[c(1, 2, 3, 5, 6, 7, 8)] <- "x"; s2$yt[4] <- "NA"
           identical(engine_lire_donnees_csv(s1)$erreurs,
                     paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt :",
                           "ligne(s) de donnees 3).")) &&
             identical(engine_lire_donnees_csv(s2)$erreurs,
                       paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt :",
                             "ligne(s) de donnees 1, 2, 3, 5, 6 et 2 autre(s) ; colonne yt : ligne(s) de",
                             "donnees 4).", PHRASE_NA_SERIE_527))
         })
verifier("engine_lire_triangle : LE-13, une cellule, puis sept cellules dont une \"NA\" -> textes complets (#527)",
         {
           d1 <- tri_527; d1[2, "3"] <- "xyz"
           d2 <- tri_527; d2[2, "3"] <- "a"; d2[3, "0"] <- "b"; d2[1, "5"] <- "c"; d2[4, "1"] <- "d"
           d2[5, "2"] <- "e"; d2[6, "1"] <- "f"; d2[3, "4"] <- "NA"
           identical(engine_lire_triangle(d1)$erreurs,
                     paste("Cellule(s) non numerique(s) en (i = 1, j = 3) (i : annee d'accident, j :",
                           "annee de developpement).")) &&
             identical(engine_lire_triangle(d2)$erreurs,
                       paste("Cellule(s) non numerique(s) en (i = 2, j = 0), (i = 3, j = 1), (i = 5, j = 1),",
                             "(i = 4, j = 2), (i = 1, j = 3) et 2 autre(s) (i : annee d'accident, j : annee",
                             "de developpement).", PHRASE_NA_TRI_527))
         })
# #558 (4a) : les positions de "Colonne t incomplete" sont plafonnees a cinq
# par .liste_positions(), puis "et <n> autre(s)" (seul motif change ; avant :
# toutes les positions) ; les motifs des colonnes xt et yt et des cellules non
# numeriques du triangle, desormais construits par la meme fonction, gardent
# leur texte a l'octet, au seuil de cinq comme au-dela.
verifier("Positions (#558) : \"Colonne t incomplete\" plafonnee a cinq positions (5 : sans suffixe ; 6 et 8 : \"et n autre(s)\")",
         {
           motif_t <- function(pos) sprintf(paste("Colonne t incomplete ou non numerique (ligne(s) de donnees %s) :",
                                                  "chaque ligne doit porter son annee."), pos)
           t_vide <- function(k) { s <- ser_527; s$t[k] <- ""; engine_lire_donnees_csv(s)$erreurs }
           identical(t_vide(1:5), motif_t("1, 2, 3, 4, 5")) &&
             identical(t_vide(c(1:4, 6:7)), motif_t("1, 2, 3, 4, 6 et 1 autre(s)")) &&
             identical(t_vide(1:8), motif_t("1, 2, 3, 4, 5 et 3 autre(s)"))
         })
verifier("Positions (#558) : motifs des colonnes xt et yt et du triangle inchanges a l'octet, au seuil de cinq et a six",
         {
           s5 <- ser_527; s5$xt[1:5] <- "x"; s5$yt[2:7] <- "y"
           d5 <- tri_527; d5[1, as.character(0:4)] <- "z"
           d6 <- tri_527; d6[1, as.character(0:5)] <- "z"
           identical(engine_lire_donnees_csv(s5)$erreurs,
                     paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt :",
                           "ligne(s) de donnees 1, 2, 3, 4, 5 ; colonne yt : ligne(s) de donnees 2, 3, 4, 5, 6",
                           "et 1 autre(s)).")) &&
             identical(engine_lire_triangle(d5)$erreurs,
                       paste("Cellule(s) non numerique(s) en (i = 0, j = 0), (i = 0, j = 1), (i = 0, j = 2),",
                             "(i = 0, j = 3), (i = 0, j = 4) (i : annee d'accident, j : annee de developpement).")) &&
             identical(engine_lire_triangle(d6)$erreurs,
                       paste("Cellule(s) non numerique(s) en (i = 0, j = 0), (i = 0, j = 1), (i = 0, j = 2),",
                             "(i = 0, j = 3), (i = 0, j = 4) et 1 autre(s) (i : annee d'accident, j : annee",
                             "de developpement)."))
         })
# Issue #527, avertissements (AV-01, AV-03, AV-08) : texte complet de chaque
# avertissement change, sur le gabarit du tableau du par. 7.2 de l'avis amont
# d'actuary, par run_engine() reel (ok = TRUE, avertissement non bloquant) ;
# AV-08 aussi par engine_lire_triangle(), qui le rend dans
# avertissements_lecture (meme texte, #518).
avert_527 <- function(r, debut) grep(debut, r$validation$avertissements, fixed = TRUE, value = TRUE)
ln_527 <- function(xx, yy) run_engine(xt = xx, yt = yy, methode = "premium", segment = 1,
                                      B = B_MIN_USAGE, nature_donnees = "brutes",
                                      date_reference = DATE_REFERENCE_TESTS)
SUITE_AV08_527 <- paste("(i : annee d'accident, j : annee de developpement) : hors de la partie",
                        "observee du triangle, ces cellules ne sont ni lues par le calcul, ni",
                        "restituees dans son resultat, ni comptees parmi les cellules observees ;",
                        "verifier qu'il ne s'agit pas de valeurs projetees.")
verifier("run_engine : AV-01, ratio y_t/x_t hors de la plage plausible -> texte complet, calcul fait (#527)",
         {
           r <- ln_527(x, y * 1000)
           isTRUE(r$ok) && identical(avert_527(r, "Ratio"),
                                     "Ratio y_t/x_t hors de la plage plausible [0.1 ; 5[ : verifier les unites.")
         })
verifier("run_engine : AV-03, couples dupliques -> texte complet, calcul fait (#527)",
         {
           r <- ln_527(c(x, x[1]), c(y, y[1]))
           isTRUE(r$ok) && identical(avert_527(r, "Couples"), "Couples (x_t, y_t) dupliques detectes.")
         })
verifier("run_engine reserve2 et engine_lire_triangle : AV-08, une cellule puis sept cellules sous la diagonale -> texte complet, meme texte sur les deux chemins (#527)",
         {
           t1 <- tri_usage; t1[8, 8] <- 5
           t7 <- tri_usage
           for (k in list(c(2, 8), c(3, 7), c(3, 8), c(4, 6), c(4, 7), c(5, 5), c(8, 2))) t7[k[1], k[2]] <- 5
           a1 <- paste("Cellule(s) renseignee(s) sous la diagonale (i + j > I) en (i = 7, j = 7)",
                       SUITE_AV08_527)
           a7 <- paste("Cellule(s) renseignee(s) sous la diagonale (i + j > I) en (i = 1, j = 7),",
                       "(i = 2, j = 6), (i = 2, j = 7), (i = 3, j = 5), (i = 3, j = 6) et 2 autre(s)",
                       SUITE_AV08_527)
           en_df <- function(t) {
             d <- as.data.frame(t); names(d) <- as.character(0:7)
             d[] <- lapply(d, function(v) ifelse(is.na(v), "", as.character(v)))
             cbind(i = as.character(0:7), d, stringsAsFactors = FALSE)
           }
           r1 <- run_engine(methode = "reserve2", triangle = t1, segment = 1, B = B_MIN_USAGE,
                            date_reference = DATE_REFERENCE_TESTS)
           r7 <- run_engine(methode = "reserve2", triangle = t7, segment = 1, B = B_MIN_USAGE,
                            date_reference = DATE_REFERENCE_TESTS)
           isTRUE(r1$ok) && isTRUE(r7$ok) &&
             identical(avert_527(r1, "sous la diagonale"), a1) &&
             identical(avert_527(r7, "sous la diagonale"), a7) &&
             identical(engine_lire_triangle(en_df(t1))$avertissements_lecture, a1) &&
             identical(engine_lire_triangle(en_df(t7))$avertissements_lecture, a7)
         })
verifier("engine_lire_triangle : colonnes de nom duplique toutes gardees (selection par position, #483)",
         {
           d <- fichier_tri(t5); names(d) <- c("i", rep("j", 5))
           r <- engine_lire_triangle(d)
           isTRUE(r$ok) && identical(r$triangle, t5)
         })
## --- Temoin openxlsx et corpus naturel des classeurs (ADR 0020, #604) --------
# Depuis #604, engine_lire_xlsx() lit tout classeur par le seul lecteur
# interne (ADR 0020, point 1). openxlsx n'est plus qu'un temoin de test borne
# (point 3), limite a trois emplois : (1) lecture du corpus naturel
# tests/donnees/classeurs/ (classeurs d'openpyxl, de pandas et de XlsxWriter),
# comparee a la source CSV ; (2) relecture de ce qu'ecrit engine_ecrire_xlsx()
# (sections #488 et #580, plus bas) ; (3) absence de chargement de son espace
# de noms par engine_lire_xlsx(). Le temoin lit par l'aide temoin_openxlsx()
# ci-dessous ; openxlsx::write.xlsx() est en outre appele directement, comme
# ecrivain reel dont le classeur est lu par le seul lecteur interne (emploi 1
# de l'ADR 0020, point 3, qui inclut les classeurs d'openxlsx::write.xlsx() ;
# #574, plus bas). Le temoin n'est jamais employe sur un classeur forge : ces
# classeurs sont des tests du seul lecteur, a valeur attendue explicite.
# Le critere bloquant est l'accord du lecteur avec la source, sur tous les
# lots ; un ecart du temoin a la source n'est admis que s'il figure dans la
# liste fermee ECARTS_TEMOIN_OPENXLSX, datee de la version d'openxlsx.
AVEC_TEMOIN_OPENXLSX <- base::requireNamespace("openxlsx", quietly = TRUE)
VERSION_TEMOIN_OPENXLSX <- if (AVEC_TEMOIN_OPENXLSX) as.character(utils::packageVersion("openxlsx")) else NA_character_
# Aide unique d'appel du temoin : options de l'appel retire d'engine_lire_xlsx()
# (#604), feuille 1 (les classeurs du temoin n'ont pas de feuille de
# graphique en tete) ; quoi = "feuilles" rend les noms des feuilles.
temoin_openxlsx <- function(f, entete = TRUE, quoi = c("donnees", "feuilles")) {
  quoi <- match.arg(quoi)
  if (identical(quoi, "feuilles")) return(openxlsx::getSheetNames(f))
  openxlsx::read.xlsx(f, sheet = 1, colNames = entete, skipEmptyRows = FALSE, skipEmptyCols = FALSE,
                      na.strings = character(0), sep.names = " ")
}
# Liste fermee des ecarts attendus du temoin a la source, sur le corpus
# naturel, par version d'openxlsx (mesure du 18/11/2026, R 4.3.3, C.UTF-8 ;
# remesuree le 19/11/2026 apres #594, liste inchangee) : chaque classeur
# porte une chaine en ligne <t xml:space="preserve">, dont openxlsx garde
# 'xml:space="preserve">' dans le texte lu. Les onze autres classeurs du
# corpus a chaine en ligne <t xml:space="preserve"> (LUS_594_CORPUS), lus
# depuis #594, ne sont pas des ecarts : openxlsx y garde aussi l'attribut
# dans la note (colonne non employee, ou, pour le triangle, refusee aux
# memes positions que la source), mais la sortie d'engine_lire_donnees_csv()
# ou d'engine_lire_triangle() est celle de la source (ADR 0020, point 3 :
# le critere porte sur la sortie aval, non sur le data.frame).
ECARTS_TEMOIN_OPENXLSX <- list(
  "4.2.5.2" = c(
    # note faite de seuls blancs sur une ligne finale sans autre valeur : ligne
    # 9 lue, t, xt, yt manquants
    "blancs/ligne_finale_note_blanche.xlsx",
    # en-tete "xt " lu 'xml:space="preserve">xt' : colonne xt manquante
    "entete/openpyxl_entete_lu_blanc.xlsx"))
# Classeurs du corpus a chaine en ligne <t xml:space="preserve"> : refuses
# par la regle R3 jusqu'a #594 (decision D-S1-31), lus depuis (#594,
# decision du mainteneur du 18/11/2026, A-1 (a) ; tableau du par. 8 de la
# specification amendee). Aucun classeur du corpus n'est plus refuse.
LUS_594_CORPUS <- c(
  "blancs-sans-lxml/note_bordee_blancs.xlsx", "blancs/ligne_finale_note_blanche.xlsx",
  "blancs/note_tab.xlsx", "blancs/note_trois_blancs.xlsx", "blancs/note_un_blanc.xlsx",
  "entete/openpyxl_entete_lu_blanc.xlsx", "poste-windows/openpyxl_series_blancs.xlsx",
  "poste-windows/pandas-openpyxl_series_blancs.xlsx",
  "poste-windows/xlsxwriter-constant_memory_series_blancs.xlsx",
  "synthetiques/openpyxl_blancs.xlsx", "synthetiques/pandas_blancs.xlsx",
  "synthetiques/xlsxwriter_constant_memory_blancs.xlsx",
  "triangle/openpyxl_triangle_note_blancs.xlsx")
dossier_corpus <- file.path(RACINE, "tests", "donnees", "classeurs")
corpus_classeurs <- sort(list.files(dossier_corpus, pattern = "\\.xlsx$", recursive = TRUE))
# Source de chaque classeur (LISEZMOI.md du corpus) : series de
# donnees_ln.csv, triangle de triangle_mw.csv (plus une colonne note pour
# triangle/), lues comme l'application (en texte, aucune chaine NA), puis
# par engine_lire_donnees_csv() ou engine_lire_triangle().
lire_source_corpus <- function(n) utils::read.csv(file.path(RACINE, "tests", "donnees", n), colClasses = "character",
                                                  check.names = FALSE, na.strings = character(0))
tri_corpus <- lire_source_corpus("triangle_mw.csv")
tri_note_corpus <- tri_corpus; tri_note_corpus$note <- paste0("note", tri_corpus$i)
sources_corpus <- list(series = engine_lire_donnees_csv(lire_source_corpus("donnees_ln.csv")),
                       triangle = engine_lire_triangle(tri_corpus),
                       triangle_note = engine_lire_triangle(tri_note_corpus))
nature_corpus <- function(n) if (grepl("triangle_note", basename(n))) "triangle_note" else
  if (grepl("triangle", basename(n))) "triangle" else "series"
aval_corpus <- function(n, d) if (identical(nature_corpus(n), "series")) engine_lire_donnees_csv(d) else engine_lire_triangle(d)
verifier("Corpus naturel (ADR 0020, #604, #594) : 38 classeurs dans tests/donnees/classeurs/, 13 dans LUS_594_CORPUS, listes LUS_594_CORPUS et ECARTS_TEMOIN_OPENXLSX prises dans le corpus",
         identical(length(corpus_classeurs), 38L) && identical(length(unique(LUS_594_CORPUS)), 13L) &&
           all(LUS_594_CORPUS %in% corpus_classeurs) && all(unlist(ECARTS_TEMOIN_OPENXLSX) %in% corpus_classeurs))
# Emploi bloquant, sur tous les lots : lecteur contre la source. Lectures
# gardees pour la verification suivante (#594, T11).
lus_corpus <- list()
verifier("Corpus naturel (ADR 0020, #604, #594 T11) : lecteur : les 38 classeurs lus, sortie d'engine_lire_donnees_csv() ou d'engine_lire_triangle() identical() a celle de la source CSV, dont les 13 de LUS_594_CORPUS (refuses par R3 jusqu'a #594, D-S1-31)",
         {
           ko <- character(0)
           for (n in corpus_classeurs) {
             l <- tryCatch(engine_lire_xlsx(file.path(dossier_corpus, n)), error = function(e) e)
             lus_corpus[[n]] <- l
             if (!is.data.frame(l) || !identical(aval_corpus(n, l), sources_corpus[[nature_corpus(n)]])) ko <- c(ko, n)
           }
           if (length(ko)) paste("ecart a la source :", paste(ko, collapse = ", ")) else TRUE
         })
# Valeurs attendues explicites des 13 classeurs lus depuis #594 (T11),
# tirees des scripts generateurs (mesure-594/generer.py,
# blancs/generer_blancs.py, entete/generer_entete.py,
# triangle/generer_triangle.py, poste-windows/generer_corpus.py) : note
# lue avec ses blancs (texte tel quel, attribut xml:space ignore) ; note ""
# ou absente (None) non ecrite, lue NA ; ligne finale de note " " lue en
# neuvieme ligne puis ecartee comme vide (n = 8, sans avertissement) ;
# en-tete "xt " lu "xt" (.xlsx_blancs_entete()) ; triangle : note bordee
# lue, puis refus en aval "Cellule(s) non numerique(s)", meme sortie que la
# source a note sans blancs (positions seules citees).
verifier("Corpus naturel (#594, T11) : les 13 classeurs de LUS_594_CORPUS lus aux valeurs attendues explicites (notes bordees, notes de seuls blancs, ligne finale de note blanche, en-tete \"xt \", triangle a note bordee)",
         {
           bordee <- c(" debut blanc", "fin blanche ", " deux ", "sans", NA, "x ", " y", "z")
           ok8 <- c("ok", "ok", "ok", "ok", "ok", "ok", "ok")
           note <- function(n) lus_corpus[[n]]$note
           a_bordee <- c("blancs-sans-lxml/note_bordee_blancs.xlsx", "poste-windows/openpyxl_series_blancs.xlsx",
                         "poste-windows/pandas-openpyxl_series_blancs.xlsx",
                         "poste-windows/xlsxwriter-constant_memory_series_blancs.xlsx",
                         "synthetiques/openpyxl_blancs.xlsx", "synthetiques/pandas_blancs.xlsx",
                         "synthetiques/xlsxwriter_constant_memory_blancs.xlsx")
           lf <- lus_corpus[["blancs/ligne_finale_note_blanche.xlsx"]]
           tn <- lus_corpus[["triangle/openpyxl_triangle_note_blancs.xlsx"]]
           av_lf <- aval_corpus("blancs/ligne_finale_note_blanche.xlsx", lf)
           all(vapply(a_bordee, function(n) identical(names(lus_corpus[[n]]), c("t", "xt", "yt", "note")) &&
                        identical(note(n), bordee), NA)) &&
             identical(note("blancs/note_un_blanc.xlsx"), c(" ", ok8)) &&
             identical(note("blancs/note_trois_blancs.xlsx"), c("   ", ok8)) &&
             identical(note("blancs/note_tab.xlsx"), c("\t", ok8)) &&
             identical(dim(lf), c(9L, 4L)) && identical(lf$note, c("ok", ok8, " ")) && all(is.na(unlist(lf[9, 1:3]))) &&
             isTRUE(av_lf$ok) && identical(av_lf$n, 8L) && !length(av_lf$avertissements_lecture) &&
             identical(names(lus_corpus[["entete/openpyxl_entete_lu_blanc.xlsx"]]), c("t", "xt", "yt")) &&
             identical(tn$note, paste0(" note", 1:8, " ")) &&
             identical(engine_lire_triangle(tn), engine_lire_triangle(lus_corpus[["triangle/openpyxl_triangle_note_temoin.xlsx"]])) &&
             identical(engine_lire_triangle(tn)$erreurs, sources_corpus$triangle_note$erreurs) &&
             all(LUS_594_CORPUS %in% c(a_bordee, "blancs/note_un_blanc.xlsx", "blancs/note_trois_blancs.xlsx", "blancs/note_tab.xlsx",
                                       "blancs/ligne_finale_note_blanche.xlsx", "entete/openpyxl_entete_lu_blanc.xlsx",
                                       "triangle/openpyxl_triangle_note_blancs.xlsx"))
         })
# Emploi 1 du temoin : openxlsx contre la source, liste fermee des ecarts.
if (AVEC_TEMOIN_OPENXLSX && VERSION_TEMOIN_OPENXLSX %in% names(ECARTS_TEMOIN_OPENXLSX)) {
  verifier(sprintf("Temoin openxlsx %s (ADR 0020, emploi 1) : corpus naturel, ecarts a la source egaux a la liste fermee (%s)",
                   VERSION_TEMOIN_OPENXLSX, paste(ECARTS_TEMOIN_OPENXLSX[[VERSION_TEMOIN_OPENXLSX]], collapse = ", ")),
           {
             ecarts <- character(0)
             for (n in corpus_classeurs) {
               o <- tryCatch(temoin_openxlsx(file.path(dossier_corpus, n)), error = function(e) e)
               if (!is.data.frame(o) || !identical(aval_corpus(n, o), sources_corpus[[nature_corpus(n)]]))
                 ecarts <- c(ecarts, n)
             }
             if (identical(ecarts, ECARTS_TEMOIN_OPENXLSX[[VERSION_TEMOIN_OPENXLSX]])) TRUE else
               paste("ecarts mesures :", paste(ecarts, collapse = ", "))
           })
} else cat(sprintf("  [saute] temoin openxlsx, corpus naturel (ADR 0020) : %s\n",
                   if (AVEC_TEMOIN_OPENXLSX) paste("liste des ecarts non datee pour la version", VERSION_TEMOIN_OPENXLSX)
                   else "paquet non installe"))
# Emploi 3 du temoin : dans un processus R neuf ou openxlsx est installe,
# engine_lire_xlsx() ne charge pas son espace de noms.
if (AVEC_TEMOIN_OPENXLSX) {
  verifier("Temoin openxlsx (ADR 0020, emploi 3) : processus R neuf, openxlsx installe : engine_lire_xlsx() lit un classeur du corpus sans charger l'espace de noms openxlsx",
           {
             fils <- tempfile("absence604_", fileext = ".R"); on.exit(unlink(fils), add = TRUE)
             writeLines(c(
               "a <- commandArgs(TRUE)",
               "source(file.path(a[1], \"R\", \"charger_moteur.R\"))",
               "charger_moteur(file.path(a[1], \"R\", \"engine.R\"))",
               "cat(\"INSTALLE=\", nzchar(system.file(package = \"openxlsx\")), \"\\n\", sep = \"\")",
               "cat(\"AVANT=\", \"openxlsx\" %in% loadedNamespaces(), \"\\n\", sep = \"\")",
               "d <- engine_lire_xlsx(a[2])",
               "cat(\"LU=\", is.data.frame(d), \"\\n\", sep = \"\")",
               "cat(\"APRES=\", \"openxlsx\" %in% loadedNamespaces(), \"\\n\", sep = \"\")"), fils)
             out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                             shQuote(c(fils, normalizePath(RACINE, winslash = "/"),
                                                       file.path(dossier_corpus, "synthetiques", "openpyxl_temoin.xlsx"))),
                                             stdout = TRUE, stderr = TRUE, timeout = 120))
             attendu <- c("INSTALLE=TRUE", "AVANT=FALSE", "LU=TRUE", "APRES=FALSE")
             if (identical(grep("^(INSTALLE|AVANT|LU|APRES)=", out, value = TRUE), attendu)) TRUE else
               paste(out, collapse = " | ")
           })
} else cat("  [saute] temoin openxlsx, absence de chargement (ADR 0020) : paquet non installe\n")
# Lecture par engine_lire_xlsx(), seul lecteur depuis #604 (ADR 0020) :
# jusque-la, chaque classeur etait lu par le lecteur interne force
# (requireNamespace simule dans l'environnement du moteur) et, s'il etait
# installe, par openxlsx. Les assertions de parite sont converties en valeurs
# attendues explicites du lecteur, ou retirees quand une valeur explicite
# les couvrait deja (ADR 0020, point 3 : aucun classeur forge n'est compare
# au temoin openxlsx). Classeurs ecrits par l'ecrivain interne (commande
# zip), puis retouches dans leur XML (decalage de colonnes, cellules mises en
# forme sans valeur <c r=... s=.../>).
if (nzchar(Sys.which("zip"))) {
  # retouche : fonction appliquee au XML de la feuille (une chaine)
  xlsx483 <- function(d, retouche = identity) {
    f <- tempfile(fileext = ".xlsx")
    engine_ecrire_xlsx(d, f)
    x <- tempfile("x483_"); on.exit(unlink(x, recursive = TRUE), add = TRUE)
    utils::unzip(f, exdir = x)
    fs <- file.path(x, "xl", "worksheets", "sheet1.xml")
    writeLines(retouche(paste(readLines(fs, warn = FALSE), collapse = "")), fs, useBytes = TRUE)
    unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", "xl"), flags = "-r9Xq")
    f
  }
  # Decale d'une colonne vers la droite les cellules de colonne >= de
  # (lettres A a Y).
  decaler <- function(de = "A") function(s) {
    m <- gregexpr('r="[A-Z][0-9]+"', s)[[1]]
    regmatches(s, list(m)) <- list(vapply(regmatches(s, list(m))[[1]], function(r) {
      l <- substr(r, 4, 4)
      if (l >= de) sub(l, LETTERS[match(l, LETTERS) + 1L], r, fixed = TRUE) else r
    }, character(1)))
    s
  }
  # Cellules mises en forme sans valeur (<c r=... s="0"/>) : une colonne de fin
  # col sur chaque ligne, et deux lignes de fin apres la ligne nl.
  formes_fin <- function(col, nl) function(s) {
    s <- gsub('(<row r="([0-9]+)">.*?)</row>', paste0('\\1<c r="', col, '\\2" s="0"/></row>'), s, perl = TRUE)
    lignes <- paste0(vapply(nl + 1:2, function(i) sprintf('<row r="%d"><c r="A%d" s="0"/><c r="%s%d" s="0"/></row>',
                                                          i, i, col, i), character(1)), collapse = "")
    sub("</sheetData>", paste0(lignes, "</sheetData>"), s, fixed = TRUE)
  }
  # Lecture du classeur f par le lecteur, puis par lire ; liste a un seul
  # element nomme "interne" (forme gardee de la lecture par deux chemins,
  # retiree par #604), parcourue par tous() et tous487().
  chemins483 <- function(f, lire) {
    force(f)
    out <- list(interne = lire(engine_lire_xlsx(f)))
    unlink(f)
    out
  }
  tous <- function(rs, test) all(vapply(rs, test, logical(1)))
  ref_ser <- engine_lire_donnees_csv(ser483); ref_tri <- engine_lire_triangle(tri483)
  r7 <- chemins483(xlsx483(avec_vide(ser483, 4)), engine_lire_donnees_csv)
  r8 <- chemins483(xlsx483(rbind(ser483, NA, NA)), engine_lire_donnees_csv)
  rt <- chemins483(xlsx483(data.frame(t = c(2003, 2001, 2002, 2004:2009), xt = xt483, yt = yt483)),
                   engine_lire_donnees_csv)
  rforme <- chemins483(xlsx483(ser483, formes_fin("D", 10)), engine_lire_donnees_csv)
  rsdec <- chemins483(xlsx483(ser483, decaler("A")), engine_lire_donnees_csv)
  rv <- chemins483(xlsx483(avec_vide(tri483, 4)), engine_lire_triangle)
  rf <- chemins483(xlsx483(rbind(tri483, NA)), engine_lire_triangle)
  rtdec <- chemins483(xlsx483(tri483, decaler("A")), engine_lire_triangle)
  rtforme <- chemins483(xlsx483(tri483, formes_fin("J", 7)), engine_lire_triangle)
  rtinter <- chemins483(xlsx483(tri483, decaler("D")), engine_lire_triangle)
  rna <- chemins483(xlsx483(within(tri483, { j5 <- as.character(j5); j5[2] <- "NA" })), engine_lire_triangle)
  d6_483 <- col_vide(tri483, 7, "6"); names(d6_483) <- c("i", 0:5, "6")
  r6 <- chemins483(xlsx483(d6_483), engine_lire_triangle)
  verifier("Lignes vides (#483) : xlsx sans t a ligne vide intercalee (cas t7) refuse, meme motif",
           tous(r7, function(r) !r$ok && identical(r$erreurs,
                engine_lire_donnees_csv(avec_vide(ser483, 4))$erreurs)))
  verifier("Lignes vides (#483) : xlsx a lignes vides de fin accepte, series identiques",
           tous(r8, function(r) identical(r, ref_ser)))
  verifier("Lignes vides (#483) : xlsx avec colonne t lu et trie",
           tous(rt, function(r) isTRUE(r$ok) && identical(r$xt, c(101, 102, 100, 103:108))))
  verifier("Lignes et colonnes vides (#483) : xlsx de series a lignes et colonne de fin mises en forme sans valeur, accepte",
           tous(rforme, function(r) identical(r, ref_ser)))
  verifier("Colonnes vides (#483) : xlsx de series decale en colonne B, accepte",
           tous(rsdec, function(r) identical(r, ref_ser)))
  verifier("Lignes vides (#483) : xlsx de triangle a ligne vide intercalee refuse, meme motif ; lignes vides de fin retirees",
           tous(rv, function(r) !r$ok && identical(r$erreurs,
                engine_lire_triangle(avec_vide(tri483, 4))$erreurs)) &&
             tous(rf, function(r) identical(r, ref_tri)))
  # Temoin de #520 (precision (B)) : colonne A vide avant i en colonne B, i
  # precedant les donnees : toujours retiree sans message.
  verifier("Colonnes vides (#483, #520) : xlsx de triangle decale en colonne B (i en B), accepte",
           tous(rtdec, function(r) identical(r, ref_tri)))
  # Issue #520 : memes motifs que le CSV lu en texte. Un
  # triangle sans i decale en colonne B a les cellules d'un 8 x 8 a colonne 0
  # vide sans en-tete (mesure M1) : refuse.
  r520s <- chemins483(xlsx483(tri520[, 3:9], decaler("A")), engine_lire_triangle)
  r520i <- chemins483(xlsx483(tri520[, -2], decaler("B")), engine_lire_triangle)
  r520d <- chemins483(xlsx483(tri520[, 3:9], function(s) decaler("A")(decaler("A")(s))), engine_lire_triangle)
  r520e <- chemins483(xlsx483(c0_520(TRUE, "j0")), engine_lire_triangle)
  verifier("Colonne 0 vide (#520) : xlsx de triangle 8 x 8 a colonne 0 vide sans en-tete refuse, sans i (colonne A) et avec i (colonne B), motif du CSV",
           tous(r520s, function(r) !r$ok && identical(r$erreurs, engine_lire_triangle(c0_520(FALSE))$erreurs)) &&
             tous(r520i, function(r) !r$ok && identical(r$erreurs, engine_lire_triangle(c0_520(TRUE))$erreurs)))
  verifier("Colonne 0 vide (#520) : xlsx a deux colonnes vides a gauche sans i refuse (colonnes 1, 2)",
           tous(r520d, function(r) !r$ok && identical(r$erreurs, motif520("1, 2"))))
  verifier("Colonne 0 vide (#520) : xlsx a colonne 0 vide portant l'en-tete j0 refuse par LE-06, motif du CSV",
           tous(r520e, function(r) !r$ok && identical(r$erreurs, engine_lire_triangle(c0_520(TRUE, "j0"))$erreurs)))
  verifier("Lignes et colonnes vides (#483) : xlsx de triangle a lignes et colonne de fin mises en forme sans valeur, accepte",
           tous(rtforme, function(r) identical(r, ref_tri)))
  verifier("Colonnes vides (#483) : xlsx de triangle a colonne vide intercalee refuse, meme motif",
           tous(rtinter, function(r) !r$ok &&
                identical(r$erreurs, engine_lire_triangle(col_vide(tri483, 3, "X4"))$erreurs)))
  verifier("Colonnes vides (#483) : xlsx de triangle a colonne de fin vide d'en-tete \"6\" refuse, meme motif que le CSV lu en texte",
           tous(r6, function(r) !r$ok && identical(r$erreurs, engine_lire_triangle(d6_483)$erreurs)))
  verifier("xlsx (#483) : cellule texte \"NA\" lue en chaine, refusee avec sa position dans le triangle",
           tous(rna, function(r) !r$ok && contient(r$erreurs, "Cellule(s) non numerique(s) en (i = 1, j = 5)")))
  # Lecteur interne (#490) : seule une colonne de cellules nombre est rendue en
  # numerique ; une cellule texte (inlineStr ecrit par l'ecrivain interne, ou
  # t="str" pose par retouche) garde la colonne en caractere, et "0x10" est
  # refuse en aval par .cellules_en_nombre() avec sa position.
  ser490 <- data.frame(xt = c("100", "0x10", "102", "103", "104"), yt = 60:64, stringsAsFactors = FALSE)
  motif490 <- "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2)."
  d490 <- chemins483(xlsx483(ser490), identity)
  str490 <- function(s) {
    s <- sub('<c r="A3"><v>101</v></c>', '<c r="A3" t="str"><v>0x10</v></c>', s, fixed = TRUE)
    sub('<c r="B2"><v>60</v></c>', '<c r="B2" t="n"><v>60</v></c>', s, fixed = TRUE)
  }
  dstr490 <- chemins483(xlsx483(data.frame(xt = 100:104, yt = 60:64), str490), identity)
  dinf490 <- chemins483(xlsx483(data.frame(xt = c(100, Inf, 102), yt = c(60, 61, -Inf))), identity)
  verifier("xlsx, lecteur interne (#490) : colonne a cellule texte \"0x10\" rendue en caractere, colonne de nombres en numerique",
           identical(d490$interne$xt, ser490$xt) && identical(d490$interne$yt, as.numeric(60:64)))
  verifier("xlsx (#490) : \"0x10\" en cellule texte refuse avec sa position, meme motif que le CSV lu en texte",
           tous(d490, function(d) identical(engine_lire_donnees_csv(d)$erreurs, motif490)) &&
             identical(engine_lire_donnees_csv(ser490)$erreurs, motif490))
  verifier("xlsx, lecteur interne (#490) : cellule t=\"str\" \"0x10\" garde sa colonne en caractere, refusee ; cellule t=\"n\" lue en nombre",
           identical(dstr490$interne$xt, c("100", "0x10", "102", "103", "104")) &&
             identical(dstr490$interne$yt, as.numeric(60:64)) &&
             identical(engine_lire_donnees_csv(dstr490$interne)$erreurs, motif490))
  verifier("xlsx, lecteur interne (#490) : +-Inf ecrits en chaine gardent leur colonne en caractere, nombres de la colonne en chaine",
           identical(dinf490$interne$xt, c("100", "Inf", "102")) &&
             identical(dinf490$interne$yt, c("60", "61", "-Inf")))
  # Cellule booleenne t="b" : rendue "TRUE"/"FALSE" (valeur brute 1/0 lue
  # comme un nombre auparavant), refusee en aval.
  bool490 <- function(s) sub('<c r="A3"><v>101</v></c>', '<c r="A3" t="b"><v>1</v></c>', s, fixed = TRUE)
  dbool490 <- chemins483(xlsx483(data.frame(xt = 100:104, yt = 60:64), bool490), identity)
  verifier("xlsx, lecteur interne (#490) : cellule booleenne t=\"b\" rendue \"TRUE\", colonne en caractere, refusee",
           identical(dbool490$interne$xt, c("100", "TRUE", "102", "103", "104")) &&
             tous(dbool490, function(d) identical(engine_lire_donnees_csv(d)$erreurs,
                  "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2).")))
  # Issue #579 : colonne entierement booleenne (t="b") ou de textes "TRUE"
  # (chaines en ligne de l'ecrivain interne) : rendue en caractere par le
  # lecteur, cellules refusees en aval avec leurs positions. Idem pour C(0,4)
  # booleen. (openxlsx rendait ces colonnes en logique, refusees aux memes
  # positions par .en_numerique() : assertions retirees par #604 ; la
  # relecture par openxlsx de la colonne logique ecrite par l'ecrivain
  # interne reste figee par le temoin, section #488.)
  motif579 <- paste("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques",
                    "(colonne xt : ligne(s) de donnees 1, 2, 3, 4, 5).")
  b579 <- function(s) gsub('<c r="A([2-6])"><v>[0-9]+</v></c>', '<c r="A\\1" t="b"><v>1</v></c>', s)
  db579 <- chemins483(xlsx483(data.frame(xt = 100:104, yt = 60:64), b579), identity)
  dtxt579 <- chemins483(xlsx483(data.frame(xt = rep(TRUE, 5), yt = 60:64)), identity)
  tri579 <- data.frame(i = 0:4, j0 = c(100, 110, 115, 125, 150), j1 = c(150, 168, 169, 185, NA),
                       j2 = c(175, 192, 197, NA, NA), j3 = c(180, 198, NA, NA, NA), j4 = c(182, NA, NA, NA, NA))
  motif_tri579 <- paste("Cellule(s) non numerique(s) en (i = 0, j = 4) (i : annee d'accident,",
                        "j : annee de developpement).")
  dtri579 <- chemins483(xlsx483(tri579, function(s) sub('<c r="F2"><v>182</v></c>', '<c r="F2" t="b"><v>1</v></c>',
                                                       s, fixed = TRUE)), identity)
  verifier("xlsx (#579) : colonne xt entierement booleenne (t=\"b\") en caractere, refusee avec ses positions",
           is.character(db579$interne$xt) &&
             tous(db579, function(d) { r <- engine_lire_donnees_csv(d); !r$ok && identical(r$erreurs, motif579) }))
  verifier("xlsx (#579) : colonne xt de textes \"TRUE\" en caractere, refusee avec ses positions",
           identical(dtxt579$interne$xt, rep("TRUE", 5)) &&
             tous(dtxt579, function(d) { r <- engine_lire_donnees_csv(d); !r$ok && identical(r$erreurs, motif579) }))
  verifier("xlsx (#579) : triangle a C(0,4) booleen (t=\"b\") refuse avec sa position (openxlsx lisait 1 avant #579)",
           identical(dtri579$interne$j4, c("TRUE", NA, NA, NA, NA)) &&
             tous(dtri579, function(d) { r <- engine_lire_triangle(d); !r$ok && identical(r$erreurs, motif_tri579) }))
  # Cellule nombre forgee <v>0x10</v> : refusee a la lecture sur chaque
  # chemin par la regle R8 du contrat ferme (#574, lot C ; avant : colonne
  # laissee en caractere par le lecteur interne, refusee en aval, et lue 16
  # par openxlsx, ok = TRUE) ; exposants complets ("6E+1", "6.1e1") lus en
  # nombre.
  hex490 <- function(s) sub('<c r="A3"><v>101</v></c>', '<c r="A3"><v>0x10</v></c>', s, fixed = TRUE)
  exp490 <- function(s) {
    s <- sub('<c r="B2"><v>60</v></c>', '<c r="B2"><v>6E+1</v></c>', s, fixed = TRUE)
    sub('<c r="B3"><v>61</v></c>', '<c r="B3"><v>6.1e1</v></c>', s, fixed = TRUE)
  }
  dhex490 <- chemins483(xlsx483(data.frame(xt = 100:104, yt = 60:64), hex490),
                        function(d) tryCatch(d, error = function(e) conditionMessage(e)))
  dexp490 <- chemins483(xlsx483(data.frame(xt = 100:104, yt = 60:64), exp490), identity)
  verifier("xlsx (#490, #574 R8) : cellule nombre forgee \"0x10\" refusee a la lecture (\"A3 : 0x10\") ; exposants complets lus en nombre",
           tous(dhex490, function(m) identical(m, sprintf("Classeur illisible : cellule nombre dont la valeur n'est pas ecrite comme un nombre decimal (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", "A3 : 0x10"))) &&
             tous(dexp490, function(d) identical(d$yt, as.numeric(60:64)) && identical(as.numeric(d$xt), as.numeric(100:104))))

  # --- #487 : feuille lue, entites XML, chaine enrichie, cellule sans r, blancs
  # d'en-tete. Classeurs ecrits a la main (plusieurs feuilles, workbook.xml et
  # rels), lus par le lecteur (jusqu'a #604, par les deux chemins).
  # fichiers_partages, cible_partage : emplacement(s) de la table des chaines
  # partagees dans l'archive et cible de sa relation (#572, table hors de
  # xl/sharedStrings.xml ou en plusieurs exemplaires).
  classeur487 <- function(feuilles, shared = NULL, avant = "", fichiers_partages = "xl/sharedStrings.xml",
                          cible_partage = "sharedStrings.xml") {
    d <- tempfile("c487_"); dir.create(d)
    on.exit(unlink(d, recursive = TRUE), add = TRUE)
    ecrire <- function(rel, txt) {
      p <- file.path(d, rel); dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
      writeLines(txt, p, useBytes = TRUE)
    }
    h <- '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    ns <- 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"'
    rt <- 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
    rid <- seq_along(feuilles) + 10L
    ecrire("[Content_Types].xml", paste0(h, '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      '<Default Extension="xml" ContentType="application/xml"/></Types>'))
    ecrire("_rels/.rels", paste0(h, '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      '<Relationship Id="rId1" Type="', rt, '/officeDocument" Target="xl/workbook.xml"/></Relationships>'))
    ecrire("xl/workbook.xml", paste0(h, '<workbook ', ns, ' xmlns:r="', rt, '"><sheets>',
      paste(sprintf('<sheet name="%s" sheetId="%d" r:id="rId%d"/>',
                    vapply(feuilles, `[[`, "", "nom"), seq_along(feuilles), rid), collapse = ""),
      '</sheets></workbook>'))
    ecrire("xl/_rels/workbook.xml.rels", paste0(h, '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      paste(sprintf('<Relationship Id="rId%d" Type="%s/worksheet" Target="%s"/>',
                    rid, rt, vapply(feuilles, function(fe)
                      if (is.null(fe$cible)) paste0("worksheets/", fe$fichier) else fe$cible, "")), collapse = ""),
      if (!is.null(shared)) paste0('<Relationship Id="rId99" Type="', rt, '/sharedStrings" Target="', cible_partage, '"/>'),
      '</Relationships>'))
    for (fe in feuilles)
      if (!isTRUE(fe$absente))
        ecrire(file.path("xl", "worksheets", fe$fichier),
               paste0(h, '<worksheet ', ns, '>', avant, '<sheetData>', fe$xml, '</sheetData></worksheet>'))
    if (!is.null(shared)) for (fp in fichiers_partages) ecrire(fp, paste0(h, '<sst ', ns, '>', shared, '</sst>'))
    f <- tempfile(fileext = ".xlsx")
    od <- setwd(d); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", unique(c("xl", sub("/.*$", "", fichiers_partages)))), flags = "-r9Xq")
    f
  }
  # tous() sur une liste complete : une lecture qui rend NULL (element
  # supprime par l'affectation dans chemins483()) ne passe pas inapercue
  tous487 <- function(r, test) length(r) == 1L && tous(r, test)
  ligne487 <- function(i, cellules) sprintf('<row r="%d">%s</row>', i, paste(cellules, collapse = ""))
  nb487 <- function(ref, v) sprintf('<c r="%s"><v>%s</v></c>', ref, v)
  en487 <- function(ref, t) sprintf('<c r="%s" t="inlineStr"><is>%s</is></c>', ref, t)
  ps487 <- function(ref, k) sprintf('<c r="%s" t="s"><v>%d</v></c>', ref, k)   # chaine partagee k (base 0)
  # feuille de series t, xt, yt dont xt vaut base + 1 et base + 3
  donnees487 <- function(base) paste0(
    ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
    ligne487(2, c(nb487("A2", 2001), nb487("B2", base + 1), nb487("C2", base + 2))),
    ligne487(3, c(nb487("A3", 2002), nb487("B3", base + 3), nb487("C3", base + 4))))
  # lecture qui rend le message du refus au lieu de lever l'erreur (la promesse
  # est forcee dans tryCatch)
  lire487 <- function(d) tryCatch(d, error = function(e) conditionMessage(e))
  premier487 <- function(r) vapply(r, function(d) as.numeric(d$xt[1]), numeric(1))
  base487 <- function(r, b) tous487(r, function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt")) &&
                                                  identical(as.numeric(d$xt), b + c(1, 3)))
  CELLULE_SANS_R <- "Classeur illisible : cellule sans reference de position (attribut r) dans la feuille lue ; l'outil ne deduit pas sa position. Enregistrer de nouveau le classeur depuis un tableur."
  # Feuille : la premiere du classeur (xl/workbook.xml), non le premier fichier
  rA <- chemins483(classeur487(list(list(nom = "Donnees", fichier = "sheet2.xml", xml = donnees487(200)),
                                    list(nom = "Brouillon", fichier = "sheet1.xml", xml = donnees487(100)))), lire487)
  rB <- chemins483(classeur487(list(list(nom = "Donnees", fichier = "sheet2.xml", xml = donnees487(200)),
                                    list(nom = "Autre", fichier = "sheet10.xml", xml = donnees487(100)))), lire487)
  rC <- chemins483(classeur487(list(list(nom = "Donnees", fichier = "sheet10.xml", xml = donnees487(200)),
                                    list(nom = "Autre", fichier = "sheet2.xml", xml = donnees487(100)))), lire487)
  rD <- chemins483(classeur487(lapply(11:1, function(k) list(nom = paste0("F", k), fichier = sprintf("sheet%d.xml", k),
                                                            xml = donnees487(1000 * k)))), lire487)
  verifier("xlsx (#487) : donnees en sheet2.xml, premiere feuille du classeur, devant sheet1.xml : feuille du classeur lue (xt = 201)",
           base487(rA, 200))
  verifier("xlsx (#487) : sheet2.xml premiere et sheet10.xml deuxieme, puis l'inverse : feuille du classeur lue",
           base487(rB, 200) && base487(rC, 200))
  verifier("xlsx (#487) : onze feuilles en ordre inverse : la premiere du classeur (sheet11.xml) est lue (xt = 11001)",
           base487(rD, 11000))
  rS <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0), absente = TRUE))), lire487)
  verifier("xlsx (#487) : cible de la premiere feuille absente du classeur : refus \"aucune feuille trouvee\"",
           tous487(rS, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")))
  # Cellule sans attribut r (avec ou sans autres attributs) : refus commun, avant la lecture
  sans_r <- function(cellule, ...) {
    chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
      ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
      ligne487(2, c(nb487("A2", 2001), cellule, nb487("C2", 6)))))), ...), lire487)
  }
  verifier("xlsx (#487) : cellule <c><v>5</v></c> sans aucun attribut : refus au texte fixe (valeur auparavant perdue sans message)",
           tous487(sans_r("<c><v>5</v></c>"), function(d) identical(d, CELLULE_SANS_R)))
  verifier("xlsx (#487) : cellule sans r mais avec d'autres attributs (<c s=\"0\">, <c t=\"n\">, <c s=\"1\"/>) : meme refus",
           tous487(sans_r('<c s="0"><v>5</v></c>'), function(d) identical(d, CELLULE_SANS_R)) &&
             tous487(sans_r('<c t="n"><v>5</v></c>'), function(d) identical(d, CELLULE_SANS_R)) &&
             tous487(sans_r('<c s="1"/>'), function(d) identical(d, CELLULE_SANS_R)))
  rcols <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0))),
                                  avant = '<cols><col min="1" max="3" width="9" customWidth="1"/></cols>'), lire487)
  verifier("xlsx (#487) : la balise <cols><col .../> d'une feuille n'est pas prise pour une cellule : lecture inchangee",
           base487(rcols, 0))
  # Cible de la premiere feuille : un dossier n'est pas une feuille, et une
  # cible qui remonte (".." avec / ou \) n'est pas suivie : refus.
  rdos <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0),
                                           cible = "worksheets"))), lire487)
  rrem <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0),
                                           cible = "..\\..\\x.xml"))), lire487)
  rrem2 <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0),
                                            cible = "../../x.xml"))), lire487)
  verifier("xlsx (#487) : cible de la premiere feuille qui est un dossier, ou qui remonte (\"..\\\\..\\\\x.xml\", \"../../x.xml\") : refus \"aucune feuille trouvee\"",
           tous487(rdos, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")) &&
             tous487(rrem, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")) &&
             tous487(rrem2, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")))
  # Entree d'archive "../evil487.txt" : utils::unzip() (R 4.3.3, mesure) l'ecrit
  # hors du dossier d'extraction ; le lecteur la refuse avant toute extraction,
  # et rien n'est ecrit hors de son dossier temporaire.
  evil487 <- file.path(tempdir(), "evil487.txt")
  unlink(evil487)
  zslip487 <- function() {
    f <- classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0))))
    w <- tempfile("w487_"); dir.create(file.path(w, "sub"), recursive = TRUE)
    writeLines("x", file.path(w, "evil487.txt"))
    od <- setwd(file.path(w, "sub")); on.exit({ setwd(od); unlink(w, recursive = TRUE) })
    utils::zip(f, "../evil487.txt", flags = "-q")
    f
  }
  rsl <- chemins483(zslip487(), lire487)
  verifier("xlsx (#487) : classeur dont une entree d'archive remonte (\"../evil487.txt\") : refuse, aucun fichier ecrit hors du dossier de lecture",
           tous487(rsl, function(d) is.character(d) && grepl("sort du dossier de lecture", d, fixed = TRUE)) &&
             !file.exists(evil487))
  unlink(evil487)
  # Balise <c suivie d'un blanc autre que l'espace (TAB, CR, LF) : refusee d'un
  # texte propre, avant la lecture (openxlsx perdait la cellule sans
  # message, ou rendait NULL si toutes avaient cette forme) ; cas mixte compris.
  BALISE_C <- "Classeur illisible : balise de cellule de forme non reconnue (blanc autre qu'une espace apres \"<c\") dans la feuille lue. Enregistrer de nouveau le classeur depuis un tableur."
  rbl_c <- lapply(c(TAB = "\t", CR = "\r", LF = "\n"), function(bl) list(
    toutes = chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml",
                                              xml = gsub("<c r=", paste0("<c", bl, "r="), donnees487(0), fixed = TRUE)))), lire487),
    une = chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml",
                                           xml = sub('<c r="B2">', paste0("<c", bl, 'r="B2">'), donnees487(0), fixed = TRUE)))), lire487)))
  verifier("xlsx (#487) : balise <c suivie de TAB, CR ou LF (toutes les cellules, ou une seule) : refus au texte fixe",
           all(vapply(rbl_c, function(x) tous487(x$toutes, function(d) identical(d, BALISE_C)) &&
                                          tous487(x$une, function(d) identical(d, BALISE_C)), logical(1))))
  rapo <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = sub('<c r="B2">', "<c r='B2'>",
                                                                                    donnees487(0), fixed = TRUE)))), lire487)
  rbl <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = sub('<c r="B2">', '<c r = "B2">',
                                                                                   donnees487(0), fixed = TRUE)))), lire487)
  verifier("xlsx (#487) : attribut r sous la forme r='B2' ou r = \"B2\" (XML legal) refuse comme cellule sans reference, texte fixe",
           tous487(rapo, function(d) identical(d, CELLULE_SANS_R)) && tous487(rbl, function(d) identical(d, CELLULE_SANS_R)))
  # Revue finale de K2 (#487) : classeurs ecrits a la main, fichier par
  # fichier (workbook.xml et relations libres), lus par le lecteur.
  brut487 <- function(wbx, relsx, feuilles = list("xl/worksheets/sheet1.xml" = NULL)) {
    d <- tempfile("b487_"); dir.create(d)
    on.exit(unlink(d, recursive = TRUE), add = TRUE)
    h <- '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    ns <- "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
    fichiers <- c(list(
      "[Content_Types].xml" = paste0(h, '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
        '<Default Extension="xml" ContentType="application/xml"/></Types>'),
      "_rels/.rels" = paste0(h, '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'),
      "xl/workbook.xml" = paste0(h, wbx), "xl/_rels/workbook.xml.rels" = paste0(h, relsx)),
      lapply(feuilles, function(x) paste0(h, if (is.null(x)) paste0('<worksheet xmlns="', ns, '"><sheetData>', donnees487(0),
                                                                      '</sheetData></worksheet>') else x)))
    for (n in names(fichiers)) {
      q <- file.path(d, n); dir.create(dirname(q), recursive = TRUE, showWarnings = FALSE)
      writeLines(fichiers[[n]], q, useBytes = TRUE)
    }
    f <- tempfile(fileext = ".xlsx")
    od <- setwd(d); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", "xl"), flags = "-r9Xq")
    f
  }
  rt487 <- "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
  wb487 <- function(sheets, p = "") paste0('<', p, 'workbook xmlns', if (nzchar(p)) paste0(":", sub(":", "", p)),
    '="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="', rt487, '"><', p, 'sheets>', sheets,
    '</', p, 'sheets></', p, 'workbook>')
  rels487 <- function(liens, p = "") paste0('<', p, 'Relationships xmlns', if (nzchar(p)) paste0(":", sub(":", "", p)),
    '="http://schemas.openxmlformats.org/package/2006/relationships">', liens, '</', p, 'Relationships>')
  lien487 <- function(id, cible, type = "worksheet", p = "", q = '"')
    paste0('<', p, 'Relationship Id=', q, id, q, ' Type=', q, rt487, '/', type, q, ' Target=', q, cible, q, '/>')
  sh487 <- '<sheet name="D" sheetId="1" r:id="rId1"/>'
  li487 <- lien487("rId1", "worksheets/sheet1.xml")
  # Formes admises que le lecteur lit (openxlsx 4.2.9 s'y arretait sur une
  # erreur R, mesure ; assertion sur le chemin openxlsx retiree par #604).
  interne_seul487 <- function(r) is.data.frame(r$interne) && identical(names(r$interne), c("t", "xt", "yt")) &&
    identical(as.numeric(r$interne$xt), c(1, 3))
  rpx <- chemins483(brut487(wb487('<x:sheet name="D" sheetId="1" r:id="rId1"/>', "x:"), rels487(li487)), lire487)
  rpr <- chemins483(brut487(wb487(sh487), rels487(lien487("rId1", "worksheets/sheet1.xml", p = "p:"), "p:")), lire487)
  rap <- chemins483(brut487(wb487("<sheet name='D' sheetId='1' r:id='rId1'/>"), rels487(lien487("rId1", "worksheets/sheet1.xml", q = "'"))), lire487)
  reg <- chemins483(brut487(wb487('<sheet name="D" sheetId="1" r:id = "rId1"/>'), rels487(li487)), lire487)
  verifier("xlsx, lecteur interne (#487) : balises <x:sheet> et <p:Relationship> prefixees, attributs entre apostrophes, blancs autour de = : premiere feuille lue",
           all(vapply(list(rpx, rpr, rap, reg), interne_seul487, logical(1))))
  rnx <- chemins483(brut487(wb487('<sheet name="x id=" sheetId="1" r:id="rId1"/>'), rels487(li487)), lire487)
  rna2 <- chemins483(brut487(wb487('<sheet name="a r:id=\'rId2\' b" sheetId="1" r:id="rId1"/><sheet name="B" sheetId="2" r:id="rId2"/>'),
                             rels487(paste0(li487, lien487("rId2", "worksheets/sheet2.xml"))),
                             list("xl/worksheets/sheet1.xml" = NULL,
                                  "xl/worksheets/sheet2.xml" = paste0('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>',
                                                                      donnees487(500), '</sheetData></worksheet>'))), lire487)
  verifier("xlsx (#487) : attribut lu entier (name=\"x id=\" ne capte plus id=, r:id='rId2' dans la valeur de name ignore) : premiere feuille lue",
           base487(rnx, 0) && base487(rna2, 0) &&
             identical(.xlsx_attribut('<sheet name="x id=" sheetId="7" r:id="rId1"/>', "id"), "rId1") &&
             identical(.xlsx_attribut("<sheet name='a&amp;b' sheetId='7'/>", "name"), "a&b") &&
             identical(.xlsx_attribut('<sheet name="D" sheetId="7"/>', "id"), NA_character_))
  rabs <- chemins483(brut487(wb487(sh487), rels487(lien487("rId1", "/xl/worksheets/sheet1.xml"))), lire487)
  rdbl <- chemins483(brut487(wb487(sh487), rels487(lien487("rId1", "//xl/worksheets/sheet1.xml"))), lire487)
  verifier("xlsx (#487) : cible \"/xl/worksheets/sheet1.xml\" (nom de partie absolu, forme d'openpyxl) lue ; \"//xl/...\" refusee \"aucune feuille trouvee\" ; regle unique .xlsx_chemin_sort()",
           base487(rabs, 0) && tous487(rdbl, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")) &&
             identical(.xlsx_chemin_sort(c("xl/a.xml", "../a", "a/../b", "a\\..\\b", "/a", "\\a", "C:a", "a..b", "..a")),
                       c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE)))
  # Feuille de graphique en premier onglet : openxlsx::read.xlsx(sheet = 1) la
  # lit et rend NULL (mesure, openxlsx 4.2.9) ; le lecteur interne lit la
  # premiere feuille de calcul (.xlsx_fichier_feuille(), #487).
  cs487 <- '<chartsheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetViews><sheetView workbookViewId="0"/></sheetViews></chartsheet>'
  rch <- chemins483(brut487(wb487('<sheet name="G" sheetId="1" r:id="rId1"/><sheet name="G2" sheetId="2" r:id="rId3"/><sheet name="D" sheetId="3" r:id="rId2"/>'),
                            rels487(paste0(lien487("rId2", "worksheets/sheet1.xml"), lien487("rId1", "chartsheets/sheet1.xml", "chartsheet"),
                                           lien487("rId3", "chartsheets/sheet2.xml", "chartsheet"))),
                            list("xl/worksheets/sheet1.xml" = NULL, "xl/chartsheets/sheet1.xml" = cs487, "xl/chartsheets/sheet2.xml" = cs487)), lire487)
  rch0 <- chemins483(brut487(wb487('<sheet name="G" sheetId="1" r:id="rId1"/>'), rels487(lien487("rId1", "chartsheets/sheet1.xml", "chartsheet")),
                             list("xl/chartsheets/sheet1.xml" = cs487)), lire487)
  verifier("xlsx (#487) : deux feuilles de graphique avant la feuille de calcul : la feuille de calcul est lue ; classeur sans feuille de calcul refuse \"aucune feuille trouvee\"",
           base487(rch, 0) && tous487(rch0, function(d) identical(d, "Classeur illisible : aucune feuille trouvee.")))
  # Attributs r et t lus dans la seule balise ouvrante (.xlsx_cellules()) :
  # un texte r="B9" ou t="s" dans une chaine en ligne ne deplace ni ne retype
  # la cellule (le lecteur interne placait la valeur en B9).
  rgl <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, c(en487("A1", "<t>xt</t>"), en487("B1", "<t>yt</t>"))),
    ligne487(2, c(en487("A2", '<t>x r="B9"</t>'), nb487("B2", 2))),
    ligne487(3, c(en487("A3", '<t>q t="s"</t>'), nb487("B3", 4))))))), lire487)
  verifier("xlsx (#487) : chaine en ligne portant r=\"B9\" ou t=\"s\" lue a sa place et en texte (deux lignes de donnees)",
           tous487(rgl, function(d) is.data.frame(d) && identical(d$xt, c('x r="B9"', 'q t="s"')) &&
                     identical(as.numeric(d$yt), c(2, 4))))
  # Attributs de cellule compares par leur nom entier (revue de l'audit) : un
  # attribut prefixe x:r ou x:t place avant r et t n'est pas lu a leur place
  # par .xlsx_cellules() ; openxlsx 4.2.9 placait, lui, la valeur en Z9
  # (mesure). Depuis la regle R4 du contrat ferme (#574, lot B : attributs de
  # <c> pris dans la liste r, s, t, cm, vm, ph), la cellule est refusee
  # avant la lecture (avant R4 : lue 5 en A2 par le lecteur
  # interne).
  # (texte de TEXTE_REFUS_R3 repris par #594, A-3 (a) : quatrieme
  # qualification "ou ecrite sous une forme que l'outil n'admet pas")
  texte574r3 <- function(pos) sprintf("Classeur illisible : le bloc des donnees de la feuille lue (<sheetData>) contient une balise non prevue, mal imbriquee, a prefixe d'espace de noms ou ecrite sous une forme que l'outil n'admet pas (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r4 <- function(pos) sprintf("Classeur illisible : cellule portant un attribut non prevu, repete, ou ecrit sous une forme que l'outil ne lit pas (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue ou mal placee). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  # Segment de cellule lu par openxlsx (regle R3, texte propre : avis
  # d'actuary sur le lot B, Q1)
  texte574seg <- function(pos) sprintf("Classeur illisible : la feuille lue porte, apres une cellule, un texte qu'un lecteur de classeur peut prendre pour le type ou la valeur de cette cellule (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  rxr <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, c(en487("A1", "<t>xt</t>"), en487("B1", "<t>yt</t>"))),
    ligne487(2, c('<c x:r="Z9" r="A2" x:t="s" t="n"><v>5</v></c>', nb487("B2", 6))))))), lire487)
  verifier("xlsx (#487, #574 R4) : <c x:r=\"Z9\" r=\"A2\" x:t=\"s\" t=\"n\"> refusee (\"A2 : x:r, A2 : x:t\") ; .xlsx_cellules() et .xlsx_attribut() comparent les attributs par leur nom entier",
           tous487(rxr, function(m) identical(m, texte574r4("A2 : x:r, A2 : x:t"))) &&
             identical(.xlsx_cellules('<c x:r="Z9" r="A1" t="n"><v>1</v></c>')$ref, "A1") &&
             identical(.xlsx_attribut('<sheet x:id="rId4" name="D"/>', "id"), "rId4"))
  # Entites XML. Chaines partagees : entites nommees lues pareil par les deux
  # chemins ; le reste (references numeriques, chaines en ligne, "&amp;lt;" que
  # openxlsx decode deux fois) n'est lu juste que par le lecteur interne
  # (divergences nommees dans l'en-tete d'engine_lire_xlsx()). Depuis la
  # decision D-S1-18 (#574, lot E), une reference numerique d'un caractere
  # ASCII ordinaire est refusee : le temoin &#x41; ("A") des deux
  # verifications suivantes est remplace par &#x3A9; (omega), et la forme
  # refusee est verifiee plus loin (lot E).
  ent_ps <- c("a&amp;b", "s&lt;t&gt;", "q&quot;x&apos;y")
  rE <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, c(ps487("A1", 0), ps487("B1", 1), ps487("C1", 2))),
    ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3)))))),
    shared = paste0("<si><t>", ent_ps, "</t></si>", collapse = "")), function(d) names(d))
  verifier("xlsx (#487) : entites nommees des chaines partagees decodees, memes en-tetes",
           tous487(rE, function(n) identical(n, c("a&b", "s<t>", "q\"x'y"))))
  interne487 <- function(xml, shared = NULL)
    lire487(engine_lire_xlsx(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = xml)),
                                         shared = shared)))
  nI <- names(interne487(paste0(
    ligne487(1, c(en487("A1", "<t>a&amp;b</t>"), en487("B1", "<t>&#233;t&#xE9;</t>"),
                  en487("C1", "<t>&lt;x&gt; &quot;q&quot; &apos;a&apos;</t>"), en487("D1", "<t>&amp;lt;|&#38;lt;|&#x3A9;</t>"),
                  en487("E1", "<t>&#0;&#xD800;&#x110000;&#99999999999;</t>"))),
    ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3), nb487("D2", 4), nb487("E2", 5))))))
  nS <- names(interne487(paste0(ligne487(1, c(ps487("A1", 0), ps487("B1", 1))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))),
                         shared = "<si><t>&#233;t&#xE9;</t></si><si><t>&amp;lt;|&#38;lt;|&#x3A9;</t></si>"))
  verifier("xlsx, lecteur interne (#487) : entites nommees et references numeriques decodees (chaines en ligne et partagees), en une seule passe",
           identical(nI, c("a&b", "\u00e9t\u00e9", "<x> \"q\" 'a'", "&lt;|&lt;|\u03a9",
                           "&#0;&#xD800;&#x110000;&#99999999999;")) &&
             identical(nS, c("\u00e9t\u00e9", "&lt;|&lt;|\u03a9")))
  # Chaine enrichie en ligne (<is><r>...) : refusee par la
  # regle R3 du contrat ferme (#574, lot B : <is> ne porte qu'un <t>) ; avant
  # R3, segments concatenes par le lecteur interne et NA par openxlsx. En
  # chaine partagee, le lecteur concatene.
  enr <- '<r><t>x</t></r><r><rPr><b/></rPr><t>t</t></r>'
  renr <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, c(en487("A1", enr), en487("B1", "<r><t>y</t></r><r><t xml:space=\"preserve\"> t</t></r>"))),
    ligne487(2, c(en487("A2", "<r><t>ab</t></r><r><t>cd</t></r>"), nb487("B2", 2))))))), lire487)
  verifier("xlsx (#487, #574 R3) : chaine en ligne enrichie refusee, en en-tete comme en corps (positions A1, B1, A2)",
           tous487(renr, function(m) identical(m, texte574r3(paste(sprintf("balise <r>, dans la chaine en ligne de la cellule %s", c("A1", "B1", "A2")), collapse = ", ")))))
  rP <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, c(ps487("A1", 0), ps487("B1", 1))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))))),
    shared = paste0("<si>", enr, "</si><si><r><t>y</t></r><r><t>t</t></r></si>")), function(d) names(d))
  verifier("xlsx (#487) : chaine partagee enrichie lue entiere",
           tous487(rP, function(n) identical(n, c("xt", "yt"))))
  # Blancs d'en-tete : blancs de bord retires, suite de blancs ramenee a une
  # espace (regle mesuree sur openxlsx, sep.names = " ") ; l'espace insecable
  # n'est pas un blanc. Noms rendus uniques par un prefixe.
  nb <- intToUtf8(160L)   # espace insecable
  grille487 <- c("u1 x", "u2\tx", "u3\nx", "u4  x", "u5 \t x", "u6\r\nx", " u7", "u8 ", "\t u9\n ", paste0("u10", nb, "x"),
                 paste0(nb, "u11"), paste0("u12", nb), "u13 x y", " ")
  attendu487 <- c("u1 x", "u2 x", "u3 x", "u4 x", "u5 x", "u6 x", "u7", "u8", "u9", paste0("u10", nb, "x"),
                  paste0(nb, "u11"), paste0("u12", nb), "u13 x y", "V14")
  col487 <- function(k) if (k <= 26) LETTERS[k] else paste0("A", LETTERS[k - 26])
  rW <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    ligne487(1, vapply(seq_along(grille487), function(k) ps487(paste0(col487(k), "1"), k - 1L), "")),
    ligne487(2, vapply(seq_along(grille487), function(k) nb487(paste0(col487(k), "2"), k), ""))))),
    shared = paste0('<si><t xml:space="preserve">', grille487, '</t></si>', collapse = "")), function(d) names(d))
  verifier("xlsx, lecteur interne (#487) : blancs de bord retires et suite de blancs ramenee a une espace dans la ligne d'en-tete ; espace insecable gardee",
           identical(rW$interne, attendu487))
  # (Parite avec openxlsx sur cette grille forgee retiree par #604 : la
  # valeur attendue explicite attendu487 ci-dessus la couvre.)
  # En-tetes en chaine en ligne (classeur ecrit par l'ecrivain interne) : blancs mis en forme pareil
  ent487 <- function(s) sub('<t>yt</t>', '<t>yt  </t>', sub('<t>xt</t>', '<t> x  t </t>', s, fixed = TRUE), fixed = TRUE)
  rM <- chemins483(xlsx483(ser483, ent487), function(d) names(d))
  verifier("xlsx (#487) : en-tetes \" x  t \" et \"yt  \" lus \"x t\" et \"yt\"",
           tous487(rM, function(n) identical(n, c("x t", "yt"))))
  # Acceptation : un en-tete " xt" ou "yt  " est accepte en xlsx
  # (il est refuse en CSV : divergence CSV - xlsx nommee dans l'en-tete
  # d'engine_lire_xlsx(), decision D3 du mainteneur)
  rX <- chemins483(xlsx483(ser483, function(s) sub('<t>yt</t>', '<t>yt  </t>', sub('<t>xt</t>', '<t> xt</t>', s, fixed = TRUE), fixed = TRUE)),
                   engine_lire_donnees_csv)
  verifier("xlsx (#487) : en-tetes \" xt\" et \"yt  \" acceptes, series identiques",
           tous487(rX, function(r) identical(r, ref_ser)))

  # --- #522 : l'en-tete du tableau est en ligne 1. Une ligne 1 sans aucune
  # valeur (absente, ou cellules mises en forme sans valeur) est refusee au
  # texte fixe, series et triangle ; openxlsx sautait les
  # lignes vides de tete (il acceptait le fichier), le lecteur interne
  # prenait la ligne vide pour l'en-tete.
  LIGNE1_522 <- "Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus ; supprimer la ou les lignes vides au-dessus de l'en-tete."
  # Descend de n lignes toutes les lignes <row r="k"> et cellules <c r="Xk">
  descendre522 <- function(n) function(s) {
    m <- gregexpr('<(row|c) r="[A-Z]*[0-9]+"', s)
    regmatches(s, m) <- lapply(regmatches(s, m), function(tk) vapply(tk, function(t) {
      k <- as.integer(sub('.*[^0-9]([0-9]+)"$', "\\1", t))
      sub('[0-9]+"$', paste0(k + n, '"'), t)
    }, "", USE.NAMES = FALSE))
    s
  }
  avant522 <- function(xml) function(s) sub("<sheetData>", paste0("<sheetData>", xml), s, fixed = TRUE)
  forme1_522 <- '<row r="1"><c r="A1" s="1"/><c r="B1" s="1"/></row>'
  titre1_522 <- '<row r="1"><c r="A1" t="inlineStr"><is><t>Export ACME</t></is></c></row>'
  refus522 <- function(r) tous487(r, function(d) identical(d, LIGNE1_522))
  lire522 <- function(d) tryCatch(d, error = function(e) conditionMessage(e))
  verifier("xlsx (#522) : series dont l'en-tete est en ligne 2, puis en ligne 3 (ligne 1 absente) : refus au texte fixe",
           refus522(chemins483(xlsx483(ser483, descendre522(1)), lire522)) &&
             refus522(chemins483(xlsx483(ser483, descendre522(2)), lire522)))
  verifier("xlsx (#522) : triangle dont l'en-tete est en ligne 2, puis en ligne 3 (ligne 1 absente) : meme refus",
           refus522(chemins483(xlsx483(tri483, descendre522(1)), lire522)) &&
             refus522(chemins483(xlsx483(tri483, descendre522(2)), lire522)))
  verifier("xlsx (#522) : ligne 1 faite de cellules mises en forme sans valeur (<c r=\"A1\" s=\"1\"/>), en-tete en ligne 2 ou 3 : meme refus, series et triangle",
           refus522(chemins483(xlsx483(ser483, function(s) avant522(forme1_522)(descendre522(1)(s))), lire522)) &&
             refus522(chemins483(xlsx483(ser483, function(s) avant522(forme1_522)(descendre522(2)(s))), lire522)) &&
             refus522(chemins483(xlsx483(tri483, function(s) avant522(forme1_522)(descendre522(1)(s))), lire522)))
  # Hors du refus : en-tete en ligne 1 (lecture inchangee) ; titre seul en A1
  # (la ligne 1 porte une valeur : pas de motif propre, refus par colonne
  # manquante, meme texte, noms generes cites "(vide)") ;
  # feuille sans aucune cellule ; entete = FALSE (la ligne 1 est une ligne de
  # donnees, qui peut etre vide).
  ser3_522 <- data.frame(t = seq_along(xt483), xt = xt483, yt = yt483)
  rtitre <- chemins483(xlsx483(ser3_522, function(s) avant522(titre1_522)(descendre522(1)(s))), engine_lire_donnees_csv)
  verifier("xlsx (#522) : titre seul en A1, en-tete en ligne 2 : pas de refus de la ligne 1, refus par colonne manquante, memes noms \"(vide)\"",
           tous487(rtitre, function(r) !r$ok && identical(r$erreurs,
             "Colonne(s) manquante(s) : xt, yt. Colonnes attendues : t, xt, yt (format d'export de l'application). Colonnes presentes : Export ACME, (vide), (vide).")))
  verifier("xlsx (#522) : en-tete en ligne 1 : lecture inchangee, series et triangle identiques",
           tous487(chemins483(xlsx483(ser483), engine_lire_donnees_csv), function(r) identical(r, ref_ser)) &&
             tous487(chemins483(xlsx483(tri483), engine_lire_triangle), function(r) identical(r, ref_tri)))
  # Une lecture NULL (openxlsx la rendait pour une feuille sans cellule, et
  # l'element serait supprime par chemins483()) est representee par "NULL".
  rvide <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = ""))),
                      function(d) { d <- suppressWarnings(lire522(d)); if (is.null(d)) "NULL" else d })
  verifier("xlsx (#522) : feuille sans aucune cellule : pas le refus de la ligne 1 (tableau vide : \"Fichier vide ou illisible comme tableau.\")",
           tous487(rvide, function(d) !identical(d, LIGNE1_522) &&
                     identical(engine_lire_donnees_csv(if (identical(d, "NULL")) NULL else d)$erreurs,
                               "Fichier vide ou illisible comme tableau.")))
  f522 <- xlsx483(ser483, descendre522(2))
  e522 <- list(interne = lire522(engine_lire_xlsx(f522, entete = FALSE)))
  unlink(f522)
  verifier("xlsx (#522) : entete = FALSE : pas de refus de la ligne 1, un data.frame",
           tous487(e522, is.data.frame))
  # Ligne 1 de chaines vides ou de blancs (decision du mainteneur du
  # 12/11/2026, option (b)) : refusee au texte de #522,
  # chaines partagees comme chaines en ligne ; une cellule nombre ou
  # booleenne reste une valeur ; une feuille faite seulement de blancs garde
  # ses refus (tableau vide).
  corps522b <- paste0(ligne487(2, c(nb487("A2", 1), nb487("B2", 2))), ligne487(3, c(nb487("A3", 3), nb487("B3", 4))))
  bl522 <- function(ligne1, shared = NULL, corps = corps522b)
    chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(ligne487(1, ligne1), corps))), shared = shared), lire522)
  # (blanc ecrit en reference numerique, &#32; auparavant : refuse depuis
  # les decisions D-S1-18 et D-S1-23, #574, lot E, comme toute reference a
  # un blanc que retire la mise en forme des en-tetes ; remplace par une
  # tabulation ecrite telle quelle dans la chaine partagee ; espace en
  # chaine en ligne ecrite <t> </t>, la forme <t xml:space="preserve"> </t>
  # ayant ete refusee par la regle R3 de la decision D-S1-31, #574, lot F, a
  # #594 ; admise depuis, elle recoit le meme refus de la ligne 1 : #594, T4)
  verifier("xlsx (#522, option (b)) : ligne 1 de blancs en chaines partagees (\"  \", TAB), en chaines en ligne (espace, TAB) ou de chaines vides : refus au texte de #522",
           refus522(bl522(c(ps487("A1", 0), ps487("B1", 0)), shared = '<si><t xml:space="preserve">  </t></si>')) &&
             refus522(bl522(c(ps487("A1", 0), ps487("B1", 0)), shared = '<si><t xml:space="preserve">\t</t></si>')) &&
             refus522(bl522(c(en487("A1", "<t> </t>"), en487("B1", "<t>\t</t>")))) &&
             refus522(bl522(c(en487("A1", "<t></t>"), en487("B1", "<t></t>")))))
  verifier("xlsx (#522, option (b)) : ligne 1 portant un nombre 0 ou un booleen parmi des blancs : pas de refus de la ligne 1",
           tous487(bl522(c(nb487("A1", 0), en487("B1", "<t> </t>"))), is.data.frame) &&
             tous487(bl522(c('<c r="A1" t="b"><v>0</v></c>', en487("B1", "<t> </t>"))), is.data.frame))
  vide522b <- bl522(c(ps487("A1", 0), ps487("B1", 0)), shared = '<si><t xml:space="preserve"> </t></si>',
                    corps = ligne487(2, c(ps487("A2", 0), ps487("B2", 0))))
  verifier("xlsx (#522, option (b)) : feuille faite seulement de blancs : pas le refus de la ligne 1 ; triangle \"Fichier vide ou illisible comme tableau.\", series \"Colonne(s) manquante(s)\" (en-tetes (vide))",
           tous487(vide522b, is.data.frame) &&
             tous487(vide522b, function(d) identical(engine_lire_triangle(d)$erreurs, "Fichier vide ou illisible comme tableau.")) &&
             tous487(vide522b, function(d) identical(engine_lire_donnees_csv(d)$erreurs,
               "Colonne(s) manquante(s) : xt, yt. Colonnes attendues : t, xt, yt (format d'export de l'application). Colonnes presentes : (vide), (vide).")) &&
             identical(tryCatch(.xlsx_controler_ligne_entete('<row r="1"><c r="A1" t="s"><v>0</v></c></row><row r="2"><c r="A2"><v>1</v></c></row>',
                                                            partagees = " "), error = conditionMessage), LIGNE1_522) &&
             is.null(.xlsx_controler_ligne_entete('<row r="1"><c r="A1" t="s"><v>0</v></c></row><row r="2"><c r="A2"><v>1</v></c></row>',
                                                 partagees = "x")))
  # Indice de chaine partagee negatif ou non numerique (fichier forge) : NA,
  # compte comme une valeur par le controle de la ligne 1, sans erreur R ni
  # textes recycles hors de leur cellule (audit de la revue finale de K2).
  verifier("xlsx (#522) : indice de chaine partagee negatif ou non numerique -> NA, sans erreur R ni recyclage dans le controle de la ligne 1",
           identical(.xlsx_indice_partage(c("0", "2", "-1", "abc", NA)), c(1L, 3L, NA, NA, NA)) &&
             is.null(.xlsx_controler_ligne_entete('<row r="1"><c r="A1" t="s"><v>-1</v></c></row><row r="2"><c r="A2"><v>1</v></c></row>',
                                                 partagees = c(" ", "xt", "\t"))) &&
             identical(tryCatch(.xlsx_controler_ligne_entete(paste0('<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>-1</v></c>',
                                                                   '<c r="C1" t="s"><v>2</v></c></row><row r="2"><c r="A2"><v>1</v></c></row>'),
                                                            partagees = c(" ", "xt", "\t")),
                                warning = function(w) "avertissement", error = function(e) "erreur"), NULL))
  # Classe de la condition : les refus motives (ligne 1 #522, cellule sans r et
  # balise <c de #487) sont de classe "usp_refus_lecture", lue par
  # l'application ; feuille introuvable : erreur ordinaire.
  classe522 <- function(f) { force(f)
    out <- list(interne = tryCatch(engine_lire_xlsx(f), error = function(e) class(e)))
    unlink(f); out }
  REFUS522 <- c("usp_refus_lecture", "error", "condition")
  verifier("xlsx (#522, #487) : refus de la ligne 1, de la cellule sans r et de la balise <c TAB : classe usp_refus_lecture ; feuille introuvable : erreur sans cette classe",
           tous487(classe522(xlsx483(ser483, descendre522(1))), function(k) identical(k, REFUS522)) &&
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
               ligne487(1, c(en487("A1", "<t>xt</t>"), en487("B1", "<t>yt</t>"))),
               ligne487(2, c(nb487("A2", 1), "<c><v>5</v></c>"))))))), function(k) identical(k, REFUS522)) &&
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml",
               xml = sub('<c r="B2">', '<c\tr="B2">', donnees487(0), fixed = TRUE))))), function(k) identical(k, REFUS522)) &&
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = donnees487(0), absente = TRUE)))),
                     function(k) is.character(k) && "error" %in% k && !"usp_refus_lecture" %in% k))
  # Reference de cellule en minuscules (r="a1", reserve de l'audit) : refusee
  # comme reference de forme non attendue, texte de Q-A
  # (decision du mainteneur D-S1-9 du 15/11/2026, qui renverse Q-A sur ce
  # point ; avant : lue par le lecteur interne, erreur R brute d'openxlsx
  # 4.2.9 et 4.2.5.2, "missing value where TRUE/FALSE needed"). En appel
  # direct, .xlsx_controler_ligne_entete() reconnait toujours la ligne 1
  # (reference mise en majuscules par .xlsx_cellules()).
  rmin <- chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
    '<row r="1"><c r="a1" t="inlineStr"><is><t>xt</t></is></c><c r="b1" t="inlineStr"><is><t>yt</t></is></c></row>',
    '<row r="2"><c r="a2"><v>1</v></c><c r="b2"><v>2</v></c></row><row r="3"><c r="a3"><v>3</v></c><c r="b3"><v>4</v></c></row>')))),
    function(d) tryCatch(d, error = function(e) class(e)))
  verifier("xlsx (#522, #487, D-S1-9) : references en minuscules (r=\"a1\") : refus de classe usp_refus_lecture (reference de forme non attendue, pas le refus de la ligne 1) ; en appel direct, ligne 1 reconnue",
           tous487(rmin, function(k) identical(k, REFUS522)) &&
             identical(tryCatch(.xlsx_controler_ligne_entete('<row r="1"><c r="a1"><v>1</v></c></row><row r="2"><c r="a2"><v>2</v></c></row>'),
                                error = function(e) "refus"), NULL))

  # --- #557 : references de cellule, texte phonetique <rPh>, cellules t="str".
  # Mesures du rejeu de K2b et de l'etape 4 (openxlsx 4.2.9 et 4.2.5.2, memes
  # sorties) ; les limites propres a openxlsx sont figees quand il est installe.
  REF557 <- "Classeur illisible : cellule dont la reference de position (attribut r) n'a pas la forme attendue, lettres de colonne puis numero de ligne a partir de 1 (par exemple A2), dans la feuille lue ; l'outil ne deduit pas sa position. Enregistrer de nouveau le classeur depuis un tableur."
  feuille557 <- function(xml, shared = NULL, ...) chemins483(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = xml)),
                                                                         shared = shared, ...), lire487)
  # Reference de cellule hors ^[A-Z]+[1-9][0-9]*$ (decision du mainteneur du
  # 13/11/2026, minuscules refusees par D-S1-9 du 15/11/2026) : refus au texte fixe, avant la lecture
  # (auparavant : erreur R brute, ou valeur deplacee ou perdue sans message).
  formes557 <- c("", "1", "A0", "1A", " A2 ", "A", "A1:B2")
  rref557 <- lapply(formes557, function(rv) feuille557(paste0(
    ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
    ligne487(2, c(nb487("A2", 2001), sprintf('<c r="%s"><v>1.5</v></c>', rv), nb487("C2", 6))))))
  verifier("xlsx (#557) : reference de cellule r=\"\", \"1\", \"A0\", \"1A\", \" A2 \", \"A\", \"A1:B2\" : refus au texte fixe",
           all(vapply(rref557, function(r) tous487(r, function(d) identical(d, REF557)), logical(1))))
  rvide557 <- feuille557(paste0(donnees487(0), '<row r="4"><c r="" s="1"/></row>'))
  rent557 <- feuille557(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), '<c r="" t="inlineStr"><is><t>xt</t></is></c>',
                                             en487("C1", "<t>yt</t>"))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3)))))
  verifier("xlsx (#557) : cellule vide de style <c r=\"\" s=\"1\"/> (auparavant lue par openxlsx) et en-tete <c r=\"\"> : meme refus",
           tous487(rvide557, function(d) identical(d, REF557)) && tous487(rent557, function(d) identical(d, REF557)))
  rordre557 <- feuille557(paste0(ligne487(1, c(en487("A1", "<t>xt</t>"), en487("B1", "<t>yt</t>"))),
                                 ligne487(2, c('<c r="1"><v>1</v></c>', "<c><v>2</v></c>"))))
  verifier("xlsx (#557) : cellule sans r et reference mal formee dans la meme feuille : refus de la cellule sans r, texte inchange (controle place avant)",
           tous487(rordre557, function(d) identical(d, CELLULE_SANS_R)))
  verifier("xlsx (#557) : refus d'une reference mal formee de classe usp_refus_lecture",
           tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml",
                                                   xml = sub('<c r="B2">', '<c r="A0">', donnees487(0), fixed = TRUE))))),
                   function(k) identical(k, REFUS522)))
  # Minuscules refusees (decision D-S1-9 du 15/11/2026, renverse Q-A sur ce
  # point) ; reference lue par la regle du lecteur (.xlsx_attribut(), nom
  # entier) : x:r="Z9" avant r="A2" n'est pas la reference (refuse ensuite
  # par la regle R4, #574).
  verifier("xlsx (#557, D-S1-9) : .xlsx_controler_cellules() refuse r=\"a2\" (texte de Q-A), admet r=\"XFD1048576\" et <c x:r=\"Z9\" r=\"A2\"> ; refuse <c x:r=\"A2\" r=\"0\">",
           identical(tryCatch(.xlsx_controler_cellules('<row r="2"><c r="a2"><v>1</v></c></row>'), error = conditionMessage), REF557) &&
             is.null(.xlsx_controler_cellules('<row r="2"><c r="XFD1048576"><v>2</v></c></row>')) &&
             is.null(.xlsx_controler_cellules('<row r="2"><c x:r="Z9" r="A2"><v>1</v></c></row>')) &&
             identical(tryCatch(.xlsx_controler_cellules('<row r="2"><c x:r="A2" r="0"><v>1</v></c></row>'),
                                error = conditionMessage), REF557))
  # Texte phonetique <rPh> (decision du mainteneur du 13/11/2026) : non lu par
  # .xml_textes() ; chaine partagee : meme texte.
  rph557 <- '<rPh sb="0" eb="2"><t>ZZ</t></rPh>'
  verifier("xlsx (#557) : .xml_textes() ne lit pas le texte phonetique <rPh> (chaine simple, enrichie, plusieurs <rPh>)",
           identical(.xml_textes(paste0("<t>xt</t>", rph557)), "xt") &&
             identical(.xml_textes(paste0("<r><t>x</t></r>", rph557, "<r><t>t</t></r>", rph557, '<phoneticPr fontId="1"/>')), "xt") &&
             identical(.xml_textes(paste0("<t>11</t>", '<rPh sb="0" eb="1"><t>7</t></rPh>')), "11"))
  rphS557 <- feuille557(paste0(ligne487(1, c(ps487("A1", 0), ps487("B1", 1), ps487("C1", 2), ps487("D1", 3))),
                               ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3), ps487("D2", 4))),
                               ligne487(3, c(nb487("A3", 2), nb487("B3", 4), nb487("C3", 5), ps487("D3", 4)))),
                        shared = paste0("<si><t>t</t></si><si><t>xt</t>", rph557, "</si><si><t>yt</t></si><si><t>z</t></si>",
                                        "<si><t>abc</t>", rph557, "</si>"))
  verifier("xlsx (#557) : chaine partagee avec <rPh>, en-tete \"xt\" et corps \"abc\" : lus \"xt\" et \"abc\" (lecteur interne : auparavant \"xtZZ\", \"abcZZ\")",
           tous487(rphS557, function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt", "z")) &&
                     identical(d$z, c("abc", "abc")) && identical(as.numeric(d$xt), c(2, 4))))
  # Chaine en ligne avec <rPh> : refusee par la regle R3
  # (#574, lot B) ; avant R3, lue entiere par le lecteur interne, et openxlsx
  # en perdait l'en-tete (X2) et rendait NA la cellule du corps (limite
  # consignee, levee par R3).
  rphI557 <- feuille557(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", paste0("<t>xt</t>", rph557)),
                                             en487("C1", "<t>yt</t>"), en487("D1", "<t>z</t>"))),
                               ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3), en487("D2", paste0("<t>abc</t>", rph557)))),
                               ligne487(3, c(nb487("A3", 2), nb487("B3", 4), nb487("C3", 5), en487("D3", "<t>q</t>")))))
  verifier("xlsx (#557, #574 R3) : chaine en ligne avec <rPh>, en en-tete (B1) et en corps (D2) : refusee",
           tous487(rphI557, function(m) identical(m, texte574r3("balise <rPh>, dans la chaine en ligne de la cellule B1, balise <rPh>, dans la chaine en ligne de la cellule D2"))))
  # Chaine partagee enrichie (<r>) : table sans aucune balise <rPr>, refusee
  # avant la lecture (openxlsx n'en lisait que le premier segment)
  # (decision du mainteneur du 13/11/2026, Q-F) ; table qui porte un <rPr> :
  # lue entiere, <rPh> retire.
  QF557 <- "Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient du texte decoupe en segments (balises <r>) sans aucune mise en forme (balise <rPr>) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre tronquee). Enregistrer de nouveau le classeur depuis un tableur."
  entE557 <- function(shared) feuille557(paste0(ligne487(1, c(ps487("A1", 0), ps487("B1", 1), ps487("C1", 2))),
                                                ligne487(2, c(nb487("A2", 1), nb487("B2", 2), nb487("C2", 3)))),
                                         shared = paste0("<si><t>t</t></si><si>", shared, "</si><si><t>yt</t></si>"))
  verifier("xlsx (#557) : en-tete \"xt\" en segments <r> (avec <rPh>), table sans <rPr> : refus Q-F au texte fixe (openxlsx lisait \"x\")",
           tous487(entE557(paste0("<r><t>x</t></r><r><t>t</t></r>", rph557)), function(d) identical(d, QF557)))
  verifier("xlsx (#557) : en-tete \"xt\" en segments <r> dont un porte <rPr>, avec <rPh> : lu \"xt\"",
           tous487(entE557(paste0("<r><rPr><b/></rPr><t>x</t></r><r><t>t</t></r>", rph557)),
                   function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt"))))
  # Cas de bout en bout : xt = 11.5 ecrit "1" puis "1.5" en chaine partagee
  # (openxlsx lisait 1, ok = TRUE ; lecteur interne : 11.5).
  ser557 <- function(b3, shared, ...) feuille557(paste0(
    ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
    ligne487(2, c(nb487("A2", 1), nb487("B2", 10), nb487("C2", 2))), ligne487(3, c(nb487("A3", 2), b3, nb487("C3", 3))),
    ligne487(4, c(nb487("A4", 3), nb487("B4", 12), nb487("C4", 3))), ligne487(5, c(nb487("A5", 4), nb487("B5", 13), nb487("C5", 4))),
    ligne487(6, c(nb487("A6", 5), nb487("B6", 14), nb487("C6", 4)))), shared = shared, ...)
  verifier("xlsx (#557) : valeur 11.5 en segments <r> \"1\" et \"1.5\", table sans <rPr> (aussi <rPr/>, <rPr a=..>, <r >) : refus Q-F",
           all(vapply(c("<si><r><t>1</t></r><r><t>1.5</t></r></si>",
                        "<si><r><rPr/><t>1</t></r><r><t>1.5</t></r></si>",
                        "<si><r><t>1</t></r><r><t>1.5</t></r></si><si><r><rPr a=\"1\"><b/></rPr><t>a</t></r></si>",
                        "<si><r ><t>1</t></r><r ><t>1.5</t></r></si>"),
                      function(sh) tous487(ser557(ps487("B3", 0), sh), function(d) identical(d, QF557)), logical(1))))
  rqf557 <- ser557(ps487("B3", 0), "<si><r><t>1</t></r><r><t>1.5</t></r></si><si><r><rPr><b/></rPr><t>a</t></r></si>")
  verifier("xlsx (#557, temoin Q-F) : valeur 11.5 en segments <r>, <rPr> present dans la table : 11.5 lu (series acceptees)",
           tous487(rqf557, function(d) { v <- engine_lire_donnees_csv(d); isTRUE(v$ok) && identical(v$xt, c(10, 11.5, 12, 13, 14)) }))
  verifier("xlsx (#557) : refus Q-F de classe usp_refus_lecture",
           tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
             ligne487(1, c(ps487("A1", 0), en487("B1", "<t>xt</t>"))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))))),
             shared = "<si><r><t>t</t></r></si>")), function(k) identical(k, REFUS522)))
  # Attribut r repete ou ecrit avec une entite (extension de Q-A, decision du
  # mainteneur du 13/11/2026) : refus au texte fixe (openxlsx : erreur R brute
  # pour <c r='Z9' r="B3"> et r="&#66;3" ; <c r="B3" r='Z9'> lu en B3).
  verifier("xlsx (#557) : <c r='Z9' r=\"B3\">, <c r=\"B3\" r='Z9'>, <c r=\"Z9\" r=\"B3\"> et r=\"&#66;3\" : refus au texte fixe",
           all(vapply(c("<c r='Z9' r=\"B3\"><v>11</v></c>", "<c r=\"B3\" r='Z9'><v>11</v></c>",
                        "<c r=\"Z9\" r=\"B3\"><v>11</v></c>", "<c r=\"&#66;3\"><v>11</v></c>"),
                      function(b3) tous487(ser557(b3, NULL), function(d) identical(d, REF557)), logical(1))))
  # Blanc autre que l'espace apres <c (FF, VT, U+2003), classe [[:space:]] du
  # lecteur interne : refus de la balise, reference valide
  # ou non (auparavant : valeur lue ou deplacee par le lecteur interne, NA
  # chez openxlsx).
  verifier("xlsx (#557) : balise <c suivie de FF, VT ou U+2003 (r valide ou \"1\") : refus de la balise",
           all(vapply(c("<c\fr=\"B3\"><v>11</v></c>", "<c\vr=\"B3\"><v>11</v></c>", "<c\u2003r=\"B3\"><v>11</v></c>",
                        "<c\fr=\"1\"><v>11</v></c>", "<c\u2003r=\"1\"><v>11</v></c>"),
                      function(b3) tous487(ser557(b3, NULL), function(d) identical(d, BALISE_C)), logical(1))))
  # .xml_textes() : <rPh .../> auto-fermant (hors schema) retire seul, sans
  # le texte reel qui suit (revue de l'audit : "x" puis "t" lu "x") ; bloc
  # <rPh> sur plusieurs lignes retire.
  verifier("xlsx (#557) : .xml_textes() : <rPh sb=\"0\" eb=\"0\"/> suivi d'un vrai <rPh> lu \"xt\", bloc <rPh> avec sauts de ligne retire",
           identical(.xml_textes('<r><t>x</t></r><rPh sb="0" eb="0"/><r><t>t</t></r><rPh sb="1" eb="1"><t>Z</t></rPh>'), "xt") &&
             identical(.xml_textes('<t>11</t><rPh sb="0" eb="1">\n<t>7</t>\r\n</rPh><t>2</t>'), "112") &&
             identical(.xml_textes('<t>a</t><rPh/><t>b</t><rPh sb="a/b"><t>Z</t></rPh><t>c</t>'), "abc"))
  # --- #572 : P2 (balise <rPh .../> auto-fermante), M1 (">" dans une valeur
  # d'attribut de <rPh>) et X1 (plusieurs <t> directs) dans la table des
  # chaines partagees : refus au texte fixe, avant la lecture
  # (decision du mainteneur du 13/11/2026). Auparavant : openxlsx 4.2.9 lisait
  # 1 pour "1" puis "1.5" (ok = TRUE), le lecteur interne 11.5 (P2, X1) ou 1
  # (M1 suivi d'un vrai <rPh>).
  P2_572 <- "Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient une indication phonetique vide (balise <rPh .../> sans texte), forme non prevue par le format ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre tronquee). Enregistrer de nouveau le classeur depuis un tableur."
  X1_572 <- "Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient une chaine formee de plusieurs balises <t> successives, forme non prevue par le format ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre tronquee). Enregistrer de nouveau le classeur depuis un tableur."
  refus572 <- function(sh, texte) tous487(ser557(ps487("B3", 0), sh), function(d) identical(d, texte))
  rpr572 <- "<r><rPr><b/></rPr><t>1</t></r>"
  suivi572 <- '<rPh sb="1" eb="1"><t>Z</t></rPh>'
  verifier("xlsx (#572, P2) : chaine partagee \"1\" puis \"1.5\" avec <rPh sb=\"0\" eb=\"0\"/> ou <rPh/>, <rPr> present (avec ou sans vrai <rPh> ensuite) : refus P2 au texte fixe (openxlsx lisait 1)",
           all(vapply(c(paste0("<si>", rpr572, '<rPh sb="0" eb="0"/><r><t>1.5</t></r></si>'),
                        paste0("<si>", rpr572, '<rPh sb="0" eb="0"/><r><t>1.5</t></r>', suivi572, "</si>"),
                        paste0("<si>", rpr572, "<rPh/><r><t>1.5</t></r></si>"),
                        paste0("<si><t>11.5</t></si><si>", rpr572, '<rPh\tsb="0"\neb="0" /></si>')),
                      refus572, logical(1), texte = P2_572)))
  verifier("xlsx (#572, M1) : <rPh sb=\"0>\" eb=\"0\"/>, <rPh sb='0>' eb='0'/>, saut de ligne dans la valeur d'attribut, suivis d'un vrai <rPh> : refus P2 (lecteur interne : auparavant 1 lu)",
           all(vapply(c(paste0("<si>", rpr572, '<rPh sb="0>" eb="0"/><r><t>1.5</t></r>', suivi572, "</si>"),
                        paste0("<si>", rpr572, "<rPh sb='0>' eb='0'/><r><t>1.5</t></r>", suivi572, "</si>"),
                        paste0("<si>", rpr572, '<rPh\nsb="0>\n"\neb="0"/><r><t>1.5</t></r>', suivi572, "</si>")),
                      refus572, logical(1), texte = P2_572)))
  verifier("xlsx (#572, M1) : .xml_textes() lit \"11.5\" malgre un \">\" ou un saut de ligne dans une valeur d'attribut de <rPh> (auparavant \"1\")",
           identical(.xml_textes(paste0(rpr572, '<rPh sb="0>" eb="0"/><r><t>1.5</t></r>', suivi572)), "11.5") &&
             identical(.xml_textes(paste0(rpr572, "<rPh sb='0>' eb='0'/><r><t>1.5</t></r>", suivi572)), "11.5") &&
             identical(.xml_textes(paste0(rpr572, '<rPh sb="0>\n" eb="0"/><r><t>1.5</t></r>', suivi572)), "11.5") &&
             identical(.xml_textes('<t>11</t><rPh sb="a>b" eb="1"><t>7</t></rPh><t>.5</t>'), "11.5"))
  verifier("xlsx (#572, X1) : chaine partagee de plusieurs <t> directs (\"1\" puis \"1.5\" ; <t/> puis <t> ; <t xml:space> puis <t> ; <rPr> dans la table ; <t> autour d'un <r> et d'un <rPh>) : refus X1 au texte fixe (openxlsx lisait 1)",
           all(vapply(c("<si><t>1</t><t>1.5</t></si>",
                        "<si><t/><t>11.5</t></si>",
                        '<si><t xml:space="preserve">1</t><t>1.5</t></si>',
                        paste0("<si><t>1</t><t>1.5</t></si><si>", rpr572, "</si>"),
                        paste0("<si><t>1</t>", rpr572, '<rPh sb="0" eb="1"><t>Z</t></rPh><t>1.5</t></si>')),
                      refus572, logical(1), texte = X1_572)))
  verifier("xlsx (#572) : ordre des refus Q-F, puis P2, puis X1",
           refus572('<si><r><t>1</t></r><rPh sb="0" eb="0"/><r><t>1.5</t></r></si><si><t>a</t><t>b</t></si>', QF557) &&
             refus572(paste0("<si>", rpr572, '<rPh sb="0" eb="0"/><r><t>1.5</t></r></si><si><t>a</t><t>b</t></si>'), P2_572))
  verifier("xlsx (#572) : refus P2 et X1 de classe usp_refus_lecture",
           all(vapply(c(paste0("<si>", rpr572, '<rPh sb="0" eb="0"/></si>'), "<si><t>t</t><t/></si>"), function(sh)
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
               ligne487(1, c(ps487("A1", 0), en487("B1", "<t>xt</t>"))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))))),
               shared = sh)), function(k) identical(k, REFUS522)), logical(1))))
  # Formes admises, sans faux refus : valeur 11.5 lue.
  admis572 <- c(simple = "<si><t>11.5</t></si>",
                preserve = '<si><t xml:space="preserve">11.5</t></si>',
                vide = "<si><t>11.5</t></si><si><t/></si>",
                segments = '<si><r><rPr><b/></rPr><t>1</t></r><r><rPr><i/></rPr><t>1.</t></r><r><t>5</t></r></si>',
                japon = '<si><t>11.5</t><rPh sb="0" eb="1"><t>ZZ</t></rPh><phoneticPr fontId="1"/></si>',
                t_puis_r = "<si><t>1</t><r><rPr><b/></rPr><t>1.5</t></r></si>")
  verifier("xlsx (#572) : sans faux refus, 11.5 lu : <t> seul, xml:space=\"preserve\", <t/> seul, plusieurs <r> avec <rPr>, <rPh> ouvrant et <phoneticPr/>, <t> suivi de <r> (conforme)",
           all(vapply(admis572, function(sh) tous487(ser557(ps487("B3", 0), sh), function(d) {
             v <- engine_lire_donnees_csv(d); isTRUE(v$ok) && identical(v$xt, c(10, 11.5, 12, 13, 14)) }), logical(1))))
  # Trois formes de ce temoin, non visees par Q-F, P2 et X1 et lues 11.5
  # avant le lot D de #574, sont refusees par la regle generale de R9 (balise
  # non prevue ou prefixee ; decision D-S1-1).
  texte574r9 <- function(pos) sprintf("Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient une balise non prevue, mal imbriquee ou a prefixe d'espace de noms (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  verifier("xlsx (#572, #574 R9) : <rPhX/>, <tab/> et <tabx/>, <x:rPh .../> prefixe apres un <r> : refus R9 (lus 11.5 avant R9)",
           all(mapply(function(sh, pos) tous487(ser557(ps487("B3", 0), sh), function(d) identical(d, texte574r9(pos))),
                      c('<si><t>11.5</t><rPhX sb="0"/><phoneticPr fontId="1" type="noConversion"/></si>',
                        '<si><t>11.5</t><tab/><tabx a="1"/></si>',
                        paste0("<si>", rpr572, '<x:rPh sb="0" eb="0"/><r><t>1.5</t></r></si>')),
                      c("chaine no 0 : balise <rPhX/>", "chaine no 0 : balise <tab/>, chaine no 0 : balise <tabx/>",
                        "chaine no 0 : balise <x:rPh/>"))))
  # --- #572, revue finale de l'audit (decision du mainteneur du 14/11/2026).
  # M-1 : openxlsx 4.2.9 prend toute entree dont le nom finit par
  # sharedStrings.xml, quel que soit son dossier, alors que Q-F, P2 et X1 ne
  # lisent que xl/sharedStrings.xml ; table hors de xl/ ou en plusieurs
  # exemplaires refusee avant extraction, au texte fixe.
  # Auparavant (mesure) : table "1" puis "1.5" sans <rPr> en
  # xl/strings/sharedStrings.xml lue 1 par openxlsx (ok = TRUE), vide par le
  # lecteur interne ; deux tables : erreur R brute d'openxlsx.
  EMPL572 <- "Classeur illisible : l'archive contient une table des chaines partagees (fichier dont le nom finit par sharedStrings.xml) ailleurs qu'en xl/sharedStrings.xml, ou en contient plusieurs ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur."
  seg572 <- "<si><r><t>1</t></r><r><t>1.5</t></r></si>"
  verifier("xlsx (#572, M-1) : table \"1\" puis \"1.5\" en segments <r> placee en xl/strings/sharedStrings.xml (relation Target=\"strings/sharedStrings.xml\") : refus au texte fixe (openxlsx lisait 1)",
           tous487(ser557(ps487("B3", 0), seg572, fichiers_partages = "xl/strings/sharedStrings.xml",
                          cible_partage = "strings/sharedStrings.xml"), function(d) identical(d, EMPL572)))
  verifier("xlsx (#572, M-1) : deux tables (xl/sharedStrings.xml et a/sharedStrings.xml, ou xl/x/sharedStrings.xml), 11.5 dans chacune : refus au texte fixe (openxlsx : erreur R brute)",
           all(vapply(list(c("xl/sharedStrings.xml", "a/sharedStrings.xml"), c("xl/sharedStrings.xml", "xl/x/sharedStrings.xml")),
                      function(fp) tous487(ser557(ps487("B3", 0), "<si><t>11.5</t></si>", fichiers_partages = fp),
                                           function(d) identical(d, EMPL572)), logical(1))))
  verifier("xlsx (#572, M-1) : refus de classe usp_refus_lecture (table hors de xl/, deux tables)",
           all(vapply(list(list("xl/strings/sharedStrings.xml", "strings/sharedStrings.xml"),
                           list(c("xl/sharedStrings.xml", "a/sharedStrings.xml"), "sharedStrings.xml")), function(a)
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
               ligne487(1, c(ps487("A1", 0), en487("B1", "<t>xt</t>"))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))))),
               shared = "<si><t>t</t></si>", fichiers_partages = a[[1]], cible_partage = a[[2]])),
               function(k) identical(k, REFUS522)), logical(1))))
  # m-1 : X1 compte aussi les <t> prefixes (<x:t>), blocs <r> et <rPh>
  # prefixes retires. Auparavant (mesure) : <t>1</t><x:t>1.5</x:t> lu 1 par
  # les deux chemins (ok = TRUE), aucun des deux ne lisant le texte d'un
  # <x:t> ; <t> dans un <x:r> conforme compte et refuse X1 a tort.
  nsx572 <- 'xmlns:x="http://schemas.openxmlformats.org/spreadsheetml/2006/main"'
  verifier("xlsx (#572, X1) : chaine partagee de plusieurs <t> dont des <x:t> prefixes (<x:t> puis <x:t> ; <t> puis <x:t> ; <x:t xml:space> puis <x:t/>), et deux <t> entre deux blocs <r> (retrait des blocs non glouton) : refus X1 au texte fixe (auparavant <t>1</t><x:t>1.5</x:t> lu 1)",
           all(vapply(c(sprintf("<si><x:t %s>1</x:t><x:t %s>1.5</x:t></si>", nsx572, nsx572),
                        sprintf("<si><t>1</t><x:t %s>1.5</x:t></si>", nsx572),
                        sprintf('<si><x:t %s xml:space="preserve">1</x:t><x:t %s/></si>', nsx572, nsx572),
                        paste0("<si>", rpr572, "<t>1</t><t>1.5</t>", rpr572, "</si>")),
                      refus572, logical(1), texte = X1_572)) &&
             tous487(classe522(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(
               ligne487(1, c(ps487("A1", 0), en487("B1", "<t>xt</t>"))), ligne487(2, c(nb487("A2", 1), nb487("B2", 2)))))),
               shared = sprintf("<si><t>t</t><x:t %s/></si>", nsx572))), function(k) identical(k, REFUS522)))
  # Temoins sans faux refus : <t> dans des <x:r> (avec <x:rPr>, <rPr> litteral
  # ailleurs dans la table pour Q-F) et <x:tab/> apres <t> : 11.5 lu ; <x:t> dans des <x:r> : non refuse par X1, mais lu par
  # aucun des deux chemins (texte d'un <x:t> non lu), cellule refusee en aval
  # (mesure, limite consignee).
  xr572 <- function(t1, t2) sprintf("<si><x:r %s><x:rPr><x:b/></x:rPr>%s</x:r><x:r %s>%s</x:r></si>%s",
                                    nsx572, t1, nsx572, t2, "<si><r><rPr><b/></rPr><t>a</t></r></si>")
  # Depuis la regle generale de R9 (#574, lot D ; decision D-S1-1), ces
  # temoins, non refuses par X1 et lus 11.5 auparavant, et la limite
  # consignee (<x:t> dans des <x:r>, lu par aucun des deux chemins, refus en
  # aval) sont refuses par R9 (balise prefixee), a l'admission.
  verifier("xlsx (#572, #574 R9) : <t> dans des <x:r> conformes (avec <x:rPr>), <t> suivi de <x:tab/>, <x:t> dans des <x:r> : non refuses par X1, refus R9 \"balise <x:r>\" ou \"balise <x:tab/>\" (auparavant lus 11.5, ou refus en aval)",
           all(mapply(function(sh, pos) tous487(ser557(ps487("B3", 0), sh), function(d) identical(d, texte574r9(pos))),
                      c(xr572("<t>1</t>", "<t>1.5</t>"), sprintf("<si><t>11.5</t><x:tab %s/></si>", nsx572),
                        xr572("<x:t>1</x:t>", "<x:t>1.5</x:t>")),
                      c("chaine no 0 : balise <x:r>", "chaine no 0 : balise <x:tab/>", "chaine no 0 : balise <x:r>"))))
  # .xml_textes() retire aussi les blocs <x:rPh>...</x:rPh> et les balises
  # <x:rPh .../> prefixes (/code-review). Auparavant (mesure) : "11" suivi de
  # <x:rPh ...><t>7</t></x:rPh> lu 117 par le lecteur interne, sans message,
  # 11 par openxlsx 4.2.9 ; <x:rPh .../> suivi d'un bloc <x:rPh> : 117 / 11.
  xrph572 <- function(apres) sprintf("<si><t>11</t>%s</si>", apres)
  # Depuis la regle generale de R9 (#574, lot D), ces chaines, lues 11 par les deux
  # chemins apres le retrait des blocs prefixes, sont refusees (balise
  # prefixee <x:rPh>, forme du par. 8 B de l'avis amont d'actuary).
  verifier("xlsx (#572, #574 R9) : chaine partagee \"11\" suivie d'un bloc <x:rPh> (<t> ou <x:t> dedans), d'une balise <x:rPh .../> seule ou suivie d'un bloc <x:rPh> : refus R9 \"chaine no 0 : balise <x:rPh>\" (lu 11 avant R9)",
           all(mapply(function(sh, pos) tous487(ser557(ps487("B3", 0), sh), function(d) identical(d, texte574r9(pos))),
                      c(xrph572(sprintf('<x:rPh %s sb="0" eb="1"><t>7</t></x:rPh>', nsx572)),
                        xrph572(sprintf('<x:rPh %s sb="0" eb="1"><x:t>7</x:t></x:rPh>', nsx572)),
                        xrph572(sprintf('<x:rPh %s sb="0" eb="1"/>', nsx572)),
                        xrph572(sprintf('<x:rPh %s sb="0" eb="0"/><x:rPh %s sb="1" eb="1"><t>7</t></x:rPh>', nsx572, nsx572))),
                      c("chaine no 0 : balise <x:rPh>", "chaine no 0 : balise <x:rPh>", "chaine no 0 : balise <x:rPh/>",
                        "chaine no 0 : balise <x:rPh/>, chaine no 0 : balise <x:rPh>"))))
  verifier("xlsx (#572) : .xml_textes() retire <x:rPh .../> avant les blocs <x:rPh> (\"11.5\", auparavant \"11.5Z\"), blocs <x:rPh> sur plusieurs lignes, non gloutons, \">\" dans une valeur d'attribut ; <x:rPhX> garde",
           identical(.xml_textes(paste0(rpr572, '<x:rPh sb="0" eb="0"/><r><t>1.5</t></r><x:rPh sb="1" eb="1"><t>Z</t></x:rPh>')), "11.5") &&
             identical(.xml_textes('<t>11</t><x:rPh sb="0"\neb="1">\n<t>7</t>\r\n</x:rPh><t>2</t>'), "112") &&
             identical(.xml_textes('<t>1</t><rPh sb="0" eb="1"><t>7</t></rPh><t>2</t><x:rPh sb="1" eb="1"><t>8</t></x:rPh>'), "12") &&
             identical(.xml_textes('<t>11</t><x:rPh sb="a>b" eb="1"><t>7</t></x:rPh><t>.5</t>'), "11.5") &&
             identical(.xml_textes('<t>1</t><x:rPhX><t>7</t></x:rPhX>'), "17"))
  # Chaines en ligne (<is>) de forme P2 ou X1, et chaine en ligne avec <rPh>
  # dans le corps : refusees par la regle R3 (#574, lot B :
  # <is> ne porte qu'un <t>). Avant R3 (limites consignees, levees) :
  # lecteur interne, 11.5 (P2, X1) ou 11 (<rPh>) lu ; openxlsx, NA (P2,
  # <rPh>) ou texte non numerique (X1), cellule refusee en aval (mesure).
  is572 <- lapply(c('<r><rPr><b/></rPr><t>1</t></r><rPh sb="0" eb="0"/><r><t>1.5</t></r>', "<t>1</t><t>1.5</t>",
                    paste0("<t>11</t>", rph557)),
                  function(x) ser557(en487("B3", x), NULL))
  verifier("xlsx (#572, #557, #574 R3) : chaine en ligne de forme P2 (<r>), X1 (deux <t>) ou portant <rPh>, dans le corps : refusee",
           all(mapply(function(r, b) tous487(r, function(m) identical(m, texte574r3(paste(sprintf("balise <%s>, dans la chaine en ligne de la cellule B3", b), collapse = ", ")))),
                      is572, list(c("r", "rPh"), "t", "rPh"))))
  # Cellules t="str" (resultat de formule) : texte de <v> decode comme celui
  # des chaines partagees et en ligne, en en-tete et en corps (#606, D-1 (a),
  # option (ii), T13 de la specification ; avant : lu tel quel, en-tetes
  # "a&amp;b", "y&#233;", limite consignee de #557).
  rstr557 <- feuille557(paste0(
    ligne487(1, c('<c r="A1" t="str"><f>"t"</f><v>t</v></c>', '<c r="B1" t="str"><f>"xt"</f><v>xt</v></c>',
                  '<c r="C1" t="str"><v>a&amp;b</v></c>', '<c r="D1" t="str"><v>y&#233;</v></c>')),
    ligne487(2, c(nb487("A2", 1), '<c r="B2" t="str"><f>TEXT(1.5,"0.0")</f><v>1.5</v></c>',
                  '<c r="C2" t="str"><v>a&amp;b</v></c>', nb487("D2", 4))),
    ligne487(3, c(nb487("A3", 2), '<c r="B3" t="str"><v>3</v></c>', '<c r="C3" t="str"><v>x&lt;y</v></c>', nb487("D3", 5)))))
  verifier("xlsx (#557, #606 T13) : cellules t=\"str\" decodees (en-tete et corps) : en-tetes t, xt, a&b, y\u00e9 ; xt = \"1.5\", \"3\" ; a&b = \"a&b\", \"x<y\" (avant : \"a&amp;b\", \"y&#233;\", \"x&lt;y\" lus bruts)",
           tous487(rstr557, function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "a&b", "y\u00e9")) &&
                     identical(d$xt, c("1.5", "3")) && identical(d[["a&b"]], c("a&b", "x<y"))))

  # --- #575 : regle R10 du contrat ferme (indice de chaine partagee dans les
  # bornes de la table), avant la lecture. Avant correction
  # (rejeu S1, openxlsx 4.2.5.2) : lecture hors bornes par openxlsx, arret du
  # processus R (code 139) ou erreur R brute selon l'etat de la memoire ;
  # lecteur interne : data.frame (cellule NA). Chaque lecture tourne dans un
  # sous-processus Rscript (un arret n'interrompt pas la batterie). Jusqu'a
  # #604, la lecture tournait sur les deux chemins (openxlsx tel
  # qu'installe, et lecteur interne par substitution de requireNamespace),
  # avec controle du chemin suivi (OPENXLSX=) ; elle tourne depuis par le
  # seul lecteur. Succes si et seulement si : code 0,
  # CLASSE=usp_refus_lecture et message attendu (l'indice negatif recoit le
  # texte de R8, #574, evaluee avant R10).
  texte575 <- function(pos, n) sprintf("Classeur illisible : cellule renvoyant a une chaine partagee absente de la table (%s ; la table xl/sharedStrings.xml en compte %d) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (la cellule serait lue comme vide). Enregistrer de nouveau le classeur depuis un tableur.", pos, n)
  fils575 <- tempfile("fils575_", fileext = ".R")
  writeLines(c(
    "a <- commandArgs(TRUE)",
    "source(file.path(a[1], \"R\", \"charger_moteur.R\"))",
    "charger_moteur(file.path(a[1], \"R\", \"engine.R\"))",
    "r <- tryCatch(engine_lire_xlsx(a[2]), error = function(e) e)",
    "cat(\"CLASSE=\", class(r)[1], \"\\n\", sep = \"\")",
    "cat(\"MESSAGE=\", if (inherits(r, \"condition\")) conditionMessage(r) else \"\", \"\\n\", sep = \"\")"), fils575)
  racine575 <- normalizePath(RACINE, winslash = "/")
  lancer575 <- function(f) {
    out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(c(fils575, racine575, f)),
                                    stdout = TRUE, stderr = TRUE, timeout = 120))
    st <- attr(out, "status"); if (is.null(st)) st <- 0L
    list(st = as.integer(st), classe = grep("^CLASSE=", out, value = TRUE),
         message = sub("^MESSAGE=", "", grep("^MESSAGE=", out, value = TRUE)))
  }
  # Rend TRUE ou un texte qui decrit la lecture (code, classe, message), lu
  # dans le compte rendu de la batterie.
  # attendu = NULL : texte non fige (refus et classe seuls).
  refus575 <- function(f, attendu) {
    x <- lancer575(f)
    unlink(f)
    if (identical(x$st, 0L) && "CLASSE=usp_refus_lecture" %in% x$classe &&
          length(x$message) == 1L && nzchar(x$message) &&
          (is.null(attendu) || identical(x$message, attendu))) return(TRUE)
    sprintf("code %d, %s, MESSAGE=%s", x$st, c(x$classe, "CLASSE absente")[1L],
            paste(x$message, collapse = " | "))
  }
  feuille575 <- function(xml, shared) classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = xml)), shared = shared)
  verifier("xlsx (#575, R10) : table d'une seule <si>, A2 t=\"s\" d'indice 5 : refus R10 \"A2 : indice 5\" (table : 1 chaine), code 0, classe usp_refus_lecture, en sous-processus (avant : arret du processus ou erreur R brute par openxlsx, data.frame par le lecteur interne)",
           refus575(feuille575(paste0(ligne487(1, ps487("A1", 0)), ligne487(2, ps487("A2", 5))), "<si><t>annee</t></si>"),
                    texte575("A2 : indice 5", 1L)))
  # Table entierement en <x:si> : refusee par R10 a 0 chaine extraite
  # jusqu'au lot D de #574, par la regle generale de R9 depuis (balise
  # prefixee), avant R10. Avant R10 : erreur R brute par openxlsx (lecture
  # hors bornes, "index 0 >= vector size 0").
  verifier("xlsx (#575, #574 R9) : table entierement en <x:si>, B2 t=\"s\" d'indice 0 : refus R9 \"balise <x:si>, dans une table sans chaine\", code 0, classe usp_refus_lecture, en sous-processus (avant R10 : erreur R brute par openxlsx, lecture hors bornes)",
           refus575(feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
                                      ligne487(2, c(nb487("A2", 1), ps487("B2", 0), nb487("C2", 2)))),
                               '<x:si><x:t>11.5</x:t></x:si>'),
                    sprintf("Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient une balise non prevue, mal imbriquee ou a prefixe d'espace de noms (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.",
                            "balise <x:si>, dans une table sans chaine")))
  # Decompte des chaines (#574, lot D, R9) : une par balise <si>, <si/>
  # comprise ; ni openxlsx 4.2.5.2 ni le lecteur interne (avant R9) ne
  # comptaient une <si/> (mesure : <si/><si><t>9</t></si>, indice 0 lu 9 sur
  # les deux chemins au lieu de la chaine vide ; indice 1 : hors de la table
  # pour les deux lecteurs, refus R10 a 1 chaine). Refus R9 de la <si/>, avant
  # R10 (en sous-processus : un indice au-dela de ce
  # qu'openxlsx compte le menait hors bornes, #575).
  verifier("xlsx (#574 R9, decompte) : table <si/><si><t>9</t></si>, B2 d'indice 0 puis d'indice 1 : refus R9 \"chaine no 0 : balise <si/>\", code 0, en sous-processus (avant : indice 0 lu 9, indice 1 refuse par R10 a 1 chaine)",
           all(vapply(0:1, function(k) isTRUE(refus575(
             feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
                               ligne487(2, c(nb487("A2", 1), ps487("B2", k), nb487("C2", 2)))), "<si/><si><t>9</t></si>"),
             sprintf("Classeur illisible : la table des chaines partagees (xl/sharedStrings.xml) contient une balise non prevue, mal imbriquee ou a prefixe d'espace de noms (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.",
                     "chaine no 0 : balise <si/>"))), logical(1))))
  # Balise <v > (blanc avant ">") : vue par R10 (openxlsx 4.2.5.2 la lit et
  # s'arretait, code 139, mesure de l'audit) ; indice negatif (<v>-1</v>,
  # segfault d'openxlsx 4.2.5.2, mesure) : refus de R8 (#574), evaluee avant
  # R10.
  ser575 <- function(b2, shared) feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"))),
                                                   ligne487(2, c(nb487("A2", 1), b2))), shared)
  verifier("xlsx (#575, R10) : balise <v > (blanc), B2 t=\"s\" d'indice 5, table d'une chaine : refus R10 \"B2 : indice 5\", code 0, classe usp_refus_lecture, en sous-processus (avant : arret du processus par openxlsx, code 139)",
           refus575(ser575('<c r="B2" t="s"><v >5</v></c>', "<si><t>a</t></si>"), texte575("B2 : indice 5", 1L)))
  # Regle R8 du contrat ferme (#574, lot C), evaluee avant R10 : contenu de
  # la cellule conforme a son type ; l'indice d'une chaine partagee est en
  # chiffres seulement.
  texte574r8c <- function(pos) sprintf("Classeur illisible : cellule dont le contenu ne correspond pas a son type (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  verifier("xlsx (#575, #574 R8) : indice negatif <v>-1</v>, table d'une chaine : refus R8 \"B2 : indice de chaine non entier\", code 0, classe usp_refus_lecture, en sous-processus (avant R8 : refus R10 ; avant R10 : arret du processus par openxlsx, code 139)",
           refus575(ser575('<c r="B2" t="s"><v>-1</v></c>', "<si><t>a</t></si>"), texte574r8c("B2 : indice de chaine non entier")))
  # Cellule t="s" portant <is>, avec ou sans <v> (defaut connu, marque
  # echec_attendu() jusqu'au lot C de #574) : avant (185a3e7, openxlsx
  # 4.2.5.2, sonde sondes/sonde_574_lot_c.R, cas r8-s-is et r8-s-v-is), erreur
  # R brute d'openxlsx ("Value of SET_STRING_ELT() must be a 'CHARSXP' not a
  # 'NULL'"), data.frame par le lecteur interne (B2 NA).
  verifier("xlsx (#575, #574 R8) : cellule t=\"s\" portant <is>, sans <v> puis avec <v> : refus R8 \"B2 : t=\"s\" avec <is>\", code 0, classe usp_refus_lecture, en sous-processus (avant : erreur R brute par openxlsx, data.frame par le lecteur interne)",
           isTRUE(refus575(ser575('<c r="B2" t="s"><is><t>11</t></is></c>', "<si><t>a</t></si>"), texte574r8c("B2 : t=\"s\" avec <is>"))) &&
             isTRUE(refus575(ser575('<c r="B2" t="s"><v>0</v><is><t>11</t></is></c>', "<si><t>a</t></si>"), texte574r8c("B2 : t=\"s\" avec <is>"))))
  # --- #574, regle R1 du contrat ferme (lot A) : xl/workbook.xml,
  # xl/_rels/workbook.xml.rels, la feuille lue et xl/sharedStrings.xml sont
  # du texte UTF-8 valide sans octet nul, controle en octets avant toute
  # expression reguliere (.xlsx_texte()). Avant (e0ce07a, R 4.3.3, openxlsx
  # 4.2.5.2 ; sonde docs/revues/20261115-s1-rejeu/sondes/sonde_574_r1_r2.R) :
  # table en 0xFF qu'aucune cellule ne cite, erreur R brute d'openxlsx
  # ("invalid input ... in 'utf8towcs'") et lecture du lecteur interne avec
  # "stack imbalance" ; table citee, refus R10 a 0 chaine (controles Q-F, P2
  # et X1 sautes) ; feuille portant 0xFF, lue avec "stack imbalance" (ok par
  # openxlsx) ; octet nul, partie tronquee par readChar() sans refus ;
  # xl/workbook.xml ou ses relations, "aucune feuille trouvee". En
  # sous-processus (erreur R brute possible). Position
  # attendue : relevee dans la partie de l'archive (premier octet fautif),
  # independamment du moteur.
  texte574r1 <- function(partie, k) sprintf("Classeur illisible : la partie %s du classeur n'est pas du texte UTF-8 valide (premier octet fautif : octet %d) ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", partie, k)
  octets574 <- function(f, partie) {
    x <- tempfile("o574_"); on.exit(unlink(x, recursive = TRUE))
    utils::unzip(f, files = partie, exdir = x)
    p <- file.path(x, partie); readBin(p, "raw", file.info(p)$size)
  }
  # Remplace dans une partie de l'archive la premiere occurrence du texte
  # ASCII motif par les octets par (raw), puis recompresse.
  retoucher574 <- function(f, partie, motif, par) {
    x <- tempfile("r574_"); on.exit(unlink(x, recursive = TRUE))
    utils::unzip(f, exdir = x)
    p <- file.path(x, partie); b <- readBin(p, "raw", file.info(p)$size)
    m <- charToRaw(motif); n <- length(m)
    k <- which(vapply(seq_len(length(b) - n + 1L), function(i) identical(b[i:(i + n - 1L)], m), logical(1)))[1L]
    stopifnot(!is.na(k))
    writeBin(c(b[seq_len(k - 1L)], par, b[(k + n):length(b)]), p)
    unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", "xl"), flags = "-r9Xq")
    f
  }
  # Refus R1 attendu, position relevee dans la partie : premier octet de
  # valeur octet (0xFF, 0x00, 0xE9, 0xE2 de la sequence tronquee E2 82).
  r1_574 <- function(f, partie, octet) {
    k <- which(octets574(f, partie) == as.raw(octet))[1L]
    refus575(f, texte574r1(partie, k))
  }
  oct574 <- function(...) rawToChar(as.raw(c(...)))
  ent574 <- ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>")))
  ser574 <- function(b2 = nb487("B2", 11.5), d2 = NULL) paste0(ent574, ligne487(2, c(nb487("A2", 1), b2, nb487("C2", 2), d2)))
  verifier("xlsx (#574, R1, forme 5) : table en UTF-8 invalide (octet 0xFF) de forme Q-F, citee par B2 : refus R1 \"xl/sharedStrings.xml\" avec la position de l'octet 0xFF, code 0, classe usp_refus_lecture, en sous-processus (avant : refus R10 a 0 chaine, controles Q-F, P2, X1 sautes, \"stack imbalance\")",
           r1_574(feuille575(ser574(ps487("B2", 1)), paste0("<si><t>a", oct574(0xff), "b</t></si><si><r><t>1</t></r><r><t>1.5</t></r></si>")),
                  "xl/sharedStrings.xml", 0xff))
  verifier("xlsx (#574, R1, forme 5) : table en UTF-8 invalide (octet 0xFF) qu'aucune cellule ne cite : refus R1, code 0, classe usp_refus_lecture, en sous-processus (avant : erreur R brute d'openxlsx 4.2.5.2 \"invalid input ... in 'utf8towcs'\", lecture du lecteur interne)",
           r1_574(feuille575(ser574(), paste0("<si><t>a", oct574(0xff), "b</t></si>")), "xl/sharedStrings.xml", 0xff))
  verifier("xlsx (#574, R1) : table portant une sequence tronquee E2 82 : refus R1, position de l'octet E2, en sous-processus",
           r1_574(feuille575(ser574(ps487("B2", 0)), paste0("<si><t>11.5", oct574(0xe2, 0x82), "</t></si>")), "xl/sharedStrings.xml", 0xe2))
  verifier("xlsx (#574, R1) : feuille portant un octet nul dans une chaine en ligne : refus R1 \"xl/worksheets/sheet1.xml\", position de l'octet nul, en sous-processus (avant : partie tronquee par readChar(), sans refus)",
           r1_574(retoucher574(feuille575(ser574(d2 = en487("D2", "<t>zzz</t>")), NULL), "xl/worksheets/sheet1.xml", "zzz",
                               as.raw(c(0x61, 0x00, 0x62))), "xl/worksheets/sheet1.xml", 0x00))
  verifier("xlsx (#574, R1) : nom de feuille en Latin-1 (octet 0xE9) dans xl/workbook.xml : refus R1 \"xl/workbook.xml\", en sous-processus (avant : \"aucune feuille trouvee\", erreur ordinaire)",
           r1_574(classeur487(list(list(nom = paste0("Donn", oct574(0xe9), "es"), fichier = "sheet1.xml", xml = ser574()))),
                  "xl/workbook.xml", 0xe9))
  verifier("xlsx (#574, R1) : relation portant l'octet 0xFF dans xl/_rels/workbook.xml.rels : refus R1, en sous-processus",
           r1_574(retoucher574(feuille575(ser574(), NULL), "xl/_rels/workbook.xml.rels", "</Relationships>",
                               c(charToRaw('<Relationship Id="rId9" Type="http://example.org/x" Target="x'), as.raw(0xff),
                                 charToRaw('.xml"/></Relationships>'))), "xl/_rels/workbook.xml.rels", 0xff))
  # --- #574, lot B (regles R3, R4, R5, R6 et R11 du contrat ferme, et
  # lecteur interne dimensionne sur les seules cellules a valeur) : formes
  # qui menaient a une erreur R brute ou a l'arret du processus, en
  # sous-processus. Avant (1818b4d, R 4.3.3, openxlsx
  # 4.2.5.2 ; sonde docs/revues/20261115-s1-rejeu/sondes/sonde_574_lot_b.R) :
  # valeur en XFD1048576, erreur R d'allocation de 128 Go sur les deux
  # chemins ; A99999999999, erreur R brute sur les deux chemins ; B2 puis b2,
  # erreur R brute d'openxlsx (refus de la forme de r, decision D-S1-9) ;
  # attribut t="s" d'une ligne suivante, ou pied de page "&amp;C t="s""
  # apres la derniere cellule, lu par openxlsx comme le type de la cellule
  # (indice hors de la table : arret du processus) ; ligne 1 placee en fin de
  # bloc, erreur R brute d'openxlsx (regle R6b, decision D-S1-11) ; cellule
  # mise en forme sans valeur en XFD1048576, erreur R d'allocation du
  # lecteur interne.
  fe574b <- "xl/worksheets/sheet1.xml"
  texte574r6b <- function(pos) sprintf("Classeur illisible : cellules de la feuille lue placees hors de l'ordre de lecture (%s ; cellules attendues ligne par ligne, de haut en bas, puis de gauche a droite dans chaque ligne) ; l'outil ne lit pas cette forme de facon sure (une colonne pourrait etre mal nommee ou la lecture interrompue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r5 <- function(pos) sprintf("Classeur illisible : cellule de reference hors des limites d'une feuille de calcul (%s ; colonnes A a XFD, lignes 1 a 1048576) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure. Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r6 <- function(pos) sprintf("Classeur illisible : reference de cellule presente plusieurs fois dans la feuille lue (%s) ; l'outil ne choisit pas entre deux valeurs donnees pour la meme cellule. Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r11 <- function(l, c, pos) sprintf("Classeur illisible : la feuille lue porte des valeurs jusqu'a la ligne %d et jusqu'a la colonne %s (cellules %s), soit un tableau de plus de 1000000 de cellules ; l'outil lit un tableau de donnees, non une feuille de cette etendue. Retirer les valeurs eloignees du tableau, ou copier le tableau seul dans un nouveau classeur.", l, c, pos)
  verifier("xlsx (#574 forme 3, R11) : valeur en XFD1048576 : refus R11 (ligne 1048576, colonne XFD), code 0, classe usp_refus_lecture, en sous-processus (avant : erreur R d'allocation de 128 Go sur les deux chemins)",
           refus575(feuille575(paste0(ser574(), ligne487(1048576, nb487("XFD1048576", 1))), NULL),
                    texte574r11(1048576L, "XFD", "XFD1048576")))
  verifier("xlsx (#574 forme 3, R5) : reference A99999999999 : refus R5, code 0, classe usp_refus_lecture, en sous-processus (avant : erreur R brute sur les deux chemins)",
           refus575(feuille575(paste0(ser574(), '<row r="99999999999"><c r="A99999999999"><v>1</v></c></row>'), NULL),
                    texte574r5("A99999999999")))
  verifier("xlsx (#574, D-S1-9) : B2 puis b2 : refus de la reference en minuscules (texte de Q-A), code 0, en sous-processus (avant : 999 par le lecteur interne, erreur R brute d'openxlsx)",
           refus575(feuille575(ser574(paste0(nb487("B2", 11.5), nb487("b2", 999))), NULL),
                    "Classeur illisible : cellule dont la reference de position (attribut r) n'a pas la forme attendue, lettres de colonne puis numero de ligne a partir de 1 (par exemple A2), dans la feuille lue ; l'outil ne deduit pas sa position. Enregistrer de nouveau le classeur depuis un tableur."))
  verifier("xlsx (#574, R3, segment) : attribut t=\"s\" de la ligne 3, apres C2 sans t d'indice 5, table d'une chaine : refus du segment (\"cellule C2 : suite \" t=\", dans le bloc des donnees\"), code 0, en sous-processus (avant : arret d'openxlsx, segfault, code 139)",
           refus575(feuille575(paste0(ent574, ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 5))),
                                      '<row r="3" t="s">', nb487("A3", 2), nb487("B3", 12), nb487("C3", 3), "</row>"), "<si><t>a</t></si>"),
                    texte574seg("cellule C2 : suite \" t=\", dans le bloc des donnees")))
  verifier("xlsx (#574, R3, segment) : pied de page <headerFooter><oddHeader>&amp;C t=\"s\" apres la derniere cellule nombre (C2), sans table : refus du segment (\"cellule C2 : suite \" t=\", apres le bloc des donnees\"), code 0, en sous-processus (avant, openxlsx 4.2.5.2 : erreur R brute \"Value of SET_STRING_ELT() must be a 'CHARSXP' not a 'NULL'\" sur cette feuille, arret de R, code 139, apres C9 dans la sonde sonde_574_lot_b.R, cas entete-t-s, et dans la mesure d'actuary)",
           refus575(retoucher574(feuille575(ser574(), NULL), fe574b, "</sheetData>",
                                 charToRaw('</sheetData><headerFooter><oddHeader>&amp;C t="s"</oddHeader></headerFooter>')),
                    texte574seg("cellule C2 : suite \" t=\", apres le bloc des donnees")))
  verifier("xlsx (#574, R6b) : ligne 1 placee en fin de bloc : refus R6b (\"A1 apres C2\"), code 0, en sous-processus (avant : erreur R brute d'openxlsx, SET_STRING_ELT)",
           refus575(feuille575(paste0(ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2))), ent574), NULL),
                    texte574r6b("A1 apres C2")))
  # Regle R8 (#574, lot C ; amendement de l'avis d'actuary sur le lot B, Q5) :
  # cellule t="s" ou t="b" sans <v>, en XFD1048576 ; avant (185a3e7,
  # openxlsx 4.2.5.2, sonde sondes/sonde_574_lot_c.R), erreur R d'allocation
  # de 128 Go d'openxlsx ("cannot allocate vector of size 128.0 Gb"),
  # lecture du lecteur interne.
  verifier("xlsx (#574, R8, Q5) : cellule t=\"s\" puis t=\"b\" sans <v> en XFD1048576 : refus R8 \"XFD1048576 : t=\"s\" sans <v>\" (resp. t=\"b\"), code 0, classe usp_refus_lecture, en sous-processus (avant : erreur R d'allocation de 128 Go par openxlsx)",
           isTRUE(refus575(feuille575(paste0(ser574(), ligne487(1048576, '<c r="XFD1048576" t="s"/>')), "<si><t>a</t></si>"),
                           texte574r8c("XFD1048576 : t=\"s\" sans <v>"))) &&
             isTRUE(refus575(feuille575(paste0(ser574(), ligne487(1048576, '<c r="XFD1048576" t="b"/>')), NULL),
                             texte574r8c("XFD1048576 : t=\"b\" sans <v>"))))
  # Lecture en sous-processus : CLASSE= et, pour un data.frame, dimensions,
  # noms et colonne xt.
  fils574b <- tempfile("fils574b_", fileext = ".R")
  writeLines(c(head(readLines(fils575), -3L),
    "r <- tryCatch(engine_lire_xlsx(a[2]), error = function(e) e)",
    "cat(\"CLASSE=\", class(r)[1], \"\\n\", sep = \"\")",
    "if (is.data.frame(r)) cat(\"LU=\", nrow(r), \"x\", ncol(r), \" \", paste(names(r), collapse = \",\"), \" \", paste(format(as.numeric(r$xt), digits = 15), collapse = \";\"), \"\\n\", sep = \"\")"),
    fils574b)
  lu574b <- function(f, attendu) {
    out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(c(fils574b, racine575, f)),
                                    stdout = TRUE, stderr = TRUE, timeout = 120))
    st <- attr(out, "status"); if (is.null(st)) st <- 0L
    unlink(f)
    if (identical(as.integer(st), 0L) && identical(sub("^LU=", "", grep("^LU=", out, value = TRUE)), attendu)) return(TRUE)
    sprintf("code %d, %s", as.integer(st), paste(tail(out, 3), collapse = " | "))
  }
  verifier("xlsx (#574, lecteur interne dimensionne sur les cellules a valeur) : cellule mise en forme sans valeur en XFD1048576 : lue (1 x 3, xt = 11.5), en sous-processus (avant : erreur R d'allocation de 128 Go du lecteur interne)",
           lu574b(feuille575(paste0(ser574(), ligne487(1048576, '<c r="XFD1048576" s="1"/>')), NULL), "1x3 t,xt,yt 11.5"))
  unlink(fils574b)
  unlink(fils575)
  # Position du premier octet fautif (.xlsx_premier_octet_fautif()) : cas
  # connus, puis comparaison a une recherche exhaustive du plus long prefixe
  # valide sur 500 suites d'octets tirees (graine fixe, dans le processus).
  verifier("xlsx (#574, R1) : .xlsx_premier_octet_fautif() : 0xFF isole, sequence tronquee (son premier octet), sequence tronquee en fin, octet nul, le plus petit des deux, texte valide et vide (NA) ; egal a la recherche exhaustive sur 500 tirages",
           { pf <- .xlsx_premier_octet_fautif
             exh <- function(b) {
               nul <- which(b == as.raw(0)); n <- if (length(nul)) nul[1] - 1L else length(b)
               for (k in n:0) if (k == 0 || validUTF8(rawToChar(b[seq_len(k)]))) break
               if (k == n) (if (length(nul)) nul[1] else NA_integer_) else k + 1L
             }
             pool <- as.raw(c(0x41, 0x00, 0x80, 0xbf, 0xc3, 0xa9, 0xe2, 0x82, 0xac, 0xf0, 0x9f, 0x98, 0xff, 0xed, 0xa0, 0xc0, 0xf8))
             tirs <- local({ old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv())
                             on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, globalenv()))
                             set.seed(574); lapply(1:500, function(i) c(charToRaw(strrep("a\u00e9\u20ac", sample(0:3, 1))), sample(pool, sample(0:30, 1), TRUE))) })
             identical(pf(c(charToRaw("a"), as.raw(0xff), charToRaw("b"))), 2L) &&
               identical(pf(c(charToRaw("ab"), as.raw(c(0xe2, 0x82)), charToRaw("c"))), 3L) &&
               identical(pf(c(charToRaw("abc"), as.raw(0xf0))), 4L) &&
               identical(pf(c(charToRaw("a"), as.raw(0), charToRaw("b"))), 2L) &&
               identical(pf(as.raw(c(0x41, 0xff, 0x00))), 2L) && identical(pf(as.raw(c(0x41, 0x00, 0xff))), 2L) &&
               identical(pf(charToRaw("a\u00e9\u20ac")), NA_integer_) && identical(pf(raw(0)), NA_integer_) &&
               all(vapply(tirs, function(b) identical(pf(b), exh(b)), logical(1))) })
  # --- #574, regle R2 (lot A) : commentaire, section CDATA, declaration de
  # type de document, instruction de traitement autre que la declaration XML
  # initiale, dans la feuille lue ou dans la table, refuses avant les deux
  # chemins (dans le processus : aucune erreur R brute mesuree avant, sonde
  # sonde_574_r1_r2.R). Avant : <t>11<!-- x -->.5</t> en table lu 11.5 par le
  # lecteur interne et 11 par openxlsx 4.2.5.2 (deux valeurs differentes
  # acceptees) ; les autres formes lues juste, ou refusees en aval.
  texte574r2 <- function(partie) sprintf("Classeur illisible : la partie %s du classeur contient un commentaire, une section CDATA, une instruction de traitement ou une declaration de type de document ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", partie)
  r2_574 <- function(f, partie) { r <- chemins483(f, lire487); unlink(f)
                                  tous487(r, function(m) identical(m, texte574r2(partie))) }
  fe574 <- "xl/worksheets/sheet1.xml"; ta574 <- "xl/sharedStrings.xml"
  verifier("xlsx (#574, R2) : feuille portant un commentaire entre deux lignes, une section CDATA dans une chaine en ligne, une DTD, une instruction de traitement, une seconde declaration XML : refus R2 de la feuille, meme texte",
           r2_574(feuille575(paste0(ent574, "<!-- note -->", ligne487(2, nb487("A2", 1))), NULL), fe574) &&
             r2_574(feuille575(ser574(en487("B2", "<t><![CDATA[11.5]]></t>")), NULL), fe574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), fe574, "<worksheet", charToRaw('<!DOCTYPE worksheet [<!ENTITY v "11.5">]><worksheet')), fe574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), fe574, "<sheetData>", charToRaw("<sheetData><?mso note?>")), fe574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), fe574, "<worksheet", charToRaw('<?xml version="1.0"?><worksheet')), fe574))
  # Reprise apres l'audit leger du lot A : la declaration initiale n'est
  # retiree que jusqu'au PREMIER "?>". Avant la reprise, une declaration
  # fermee par "??>" puis une instruction de traitement plus loin faisaient
  # retirer tout le texte intermediaire : <t>11<!-- x -->.5</t> lu 11.5 en
  # interne et 11 par openxlsx (table, ok = TRUE), ou 11.5 en interne et
  # refus en aval par openxlsx (feuille). Declaration precedee d'un blanc ou
  # d'un saut de ligne : non initiale, refusee (avis d'actuary, Q2).
  verifier("xlsx (#574, R2, reprise de l'audit) : declaration fermee par \"??>\" suivie d'un commentaire et d'une instruction de traitement, dans la table puis dans la feuille ; declaration precedee d'une espace ou d'un saut de ligne : refus R2, meme texte",
           r2_574(retoucher574(feuille575(ser574(ps487("B2", 1)), "<si><t>a</t></si><si><t>11<!-- x -->.5</t></si><?z?>"),
                               ta574, 'standalone="yes"?>', charToRaw('standalone="yes"??>')), ta574) &&
             r2_574(retoucher574(retoucher574(feuille575(ser574(en487("B2", "<t>11<!-- x -->.5</t>")), NULL),
                                              fe574, 'standalone="yes"?>', charToRaw('standalone="yes"??>')),
                                 fe574, "</sheetData>", charToRaw("</sheetData><?z?>")), fe574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), fe574, "<?xml", charToRaw(" <?xml")), fe574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), fe574, "<?xml", charToRaw("\n<?xml")), fe574))
  # Seconde reprise : la declaration n'est retiree que si elle suit la
  # grammaire de XMLDecl. Avant : coupe au premier "?>", une declaration non
  # fermee englobait la partie jusqu'a un "?>" final (table : 11.5 en
  # interne, 11 par openxlsx, ok = TRUE ; feuille : 11.5 en interne).
  # Declaration fermee par "??>" et "?>" dans une valeur d'attribut : hors
  # grammaire, refusees (XML mal forme, cote sur ; avis d'actuary Q1, Q2).
  verifier("xlsx (#574, R2, seconde reprise de l'audit) : declaration non fermee englobant la table ou la feuille jusqu'a un \"?>\" final, declaration fermee par \"??>\", \"?>\" dans une valeur d'attribut : refus R2, meme texte",
           r2_574(retoucher574(feuille575(ser574(ps487("B2", 1)), "<si><t>a</t></si><si><t>11<!-- x -->.5</t></si>?>"),
                               ta574, 'standalone="yes"?>', charToRaw('standalone="yes" ')), ta574) &&
             r2_574(retoucher574(retoucher574(feuille575(ser574(en487("B2", "<t>11<!-- x -->.5</t>")), NULL),
                                              fe574, 'standalone="yes"?>', charToRaw('standalone="yes" ')),
                                 fe574, "</sheetData>", charToRaw("</sheetData>?>")), fe574) &&
             r2_574(retoucher574(feuille575(ser574(ps487("B2", 0)), "<si><t>11.5</t></si>"), ta574,
                                 'standalone="yes"?>', charToRaw('standalone="yes"??>')), ta574) &&
             r2_574(retoucher574(feuille575(ser574(ps487("B2", 1)), "<si><t>a</t></si><si><t>11<!-- x -->.5</t></si>"), ta574,
                                 'standalone="yes"?>', charToRaw('standalone="y?>es"?>')), ta574))
  verifier("xlsx (#574, R2) : feuille de cible \"./worksheets/sheet1.xml\" portant un commentaire : partie citee \"xl/worksheets/sheet1.xml\" (segment \"./\" retire), meme texte",
           r2_574(classeur487(list(list(nom = "D", fichier = "sheet1.xml", cible = "./worksheets/sheet1.xml",
                                        xml = paste0(ent574, "<!--x-->", ligne487(2, nb487("A2", 1)))))), fe574))
  verifier("xlsx (#574, R2) : table portant un commentaire dans un <t> (avant : 11.5 en interne, 11 par openxlsx), une section CDATA, une instruction de traitement : refus R2 de la table, meme texte",
           r2_574(feuille575(ser574(ps487("B2", 0)), "<si><t>11<!-- x -->.5</t></si>"), ta574) &&
             r2_574(feuille575(ser574(ps487("B2", 0)), "<si><t><![CDATA[11.5]]></t></si>"), ta574) &&
             r2_574(feuille575(ser574(ps487("B2", 0)), "<si><t>11.5</t></si><?x y?>"), ta574))
  # Decision D-S1-36 (/code-review de la revue finale de S1) : R2 etendue a
  # xl/workbook.xml et xl/_rels/workbook.xml.rels, avant le choix de la
  # feuille. Avant (moteur 261c45e, sonde sondes/sonde_574_lot_g.R) : une
  # <Relationship Id="rId1"> commentee, cible sheet2.xml, placee avant la
  # vraie, faisait lire sheet2.xml (B2 999 au lieu de 11.5) par les deux
  # chemins ; les autres formes lues juste. _rels/.rels, non lue : admise.
  wb574 <- "xl/workbook.xml"; rl574 <- "xl/_rels/workbook.xml.rels"
  h574 <- '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
  verifier("xlsx (#574, R2, D-S1-36) : commentaire, section CDATA, instruction de traitement, DTD dans xl/workbook.xml puis dans xl/_rels/workbook.xml.rels ; <Relationship> commentee de cible sheet2.xml avant la vraie (avant : sheet2.xml lue, 999 au lieu de 11.5) : refus R2 nommant la partie, meme texte",
           r2_574(retoucher574(feuille575(ser574(), NULL), wb574, "<sheets>", charToRaw("<sheets><!-- x -->")), wb574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), wb574, "</sheets>", charToRaw("</sheets><![CDATA[x]]>")), wb574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), wb574, h574, charToRaw(paste0(h574, "<?foo bar?>"))), wb574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), wb574, h574, charToRaw(paste0(h574, "<!DOCTYPE workbook>"))), wb574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), rl574, "<Relationship ", charToRaw("<!-- x --><Relationship ")), rl574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), rl574, "<Relationship ", charToRaw("<![CDATA[x]]><Relationship ")), rl574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), rl574, h574, charToRaw(paste0(h574, "<?foo bar?>"))), rl574) &&
             r2_574(retoucher574(feuille575(ser574(), NULL), rl574, h574, charToRaw(paste0(h574, "<!DOCTYPE Relationships>"))), rl574) &&
             r2_574(retoucher574(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = ser574()),
                                                  list(nom = "E", fichier = "sheet2.xml", xml = ser574(nb487("B2", 999))))),
                                 rl574, '<Relationship Id="rId11"',
                                 charToRaw(paste0('<!-- <Relationship Id="rId11" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/> -->',
                                                  '<Relationship Id="rId11"'))), rl574))
  verifier("xlsx (#574, R2, D-S1-36) : temoins lus (11.5) : commentaire dans _rels/.rels (partie non lue), classeur a deux feuilles sans commentaire (premiere feuille lue)",
           { lit574g <- function(f) { r <- chemins483(f, lire487); unlink(f); r }
             ok574g <- function(r) tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5))
             ok574g(lit574g(retoucher574(feuille575(ser574(), NULL), "_rels/.rels", "<Relationship ", charToRaw("<!-- x --><Relationship ")))) &&
               ok574g(lit574g(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = ser574()),
                                               list(nom = "E", fichier = "sheet2.xml", xml = ser574(nb487("B2", 999))))))) })
  verifier("xlsx (#574, R1, R2) : temoins lus : partie sans declaration XML, declaration precedee de la marque d'ordre des octets UTF-8, declaration \"<?xml<TAB>version\" (avis d'actuary, Q2), declaration a apostrophes et blancs autour de \"=\" (grammaire de XMLDecl), texte echappe \"&lt;!-- &lt;?x?&gt; &lt;![CDATA[\", caracteres non ASCII valides (e accentue, euro) en table",
           { lit574 <- function(f) { r <- chemins483(f, lire487); unlink(f); r }
             ok574 <- function(r) tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5))
             ok574(lit574(retoucher574(feuille575(ser574(), NULL), fe574, '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>', raw(0)))) &&
               ok574(lit574(retoucher574(feuille575(ser574(), NULL), fe574, "<?xml", c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("<?xml"))))) &&
               ok574(lit574(retoucher574(feuille575(ser574(), NULL), fe574, "<?xml version", charToRaw("<?xml\tversion")))) &&
               ok574(lit574(retoucher574(feuille575(ser574(), NULL), fe574, '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
                                         charToRaw("<?xml version = '1.0'\r\n encoding='UTF-8' ?>")))) &&
               ok574(lit574(feuille575(ser574(d2 = en487("D2", "<t>&lt;!-- &lt;?x?&gt; &lt;![CDATA[</t>")), NULL))) &&
               ok574(lit574(feuille575(ser574(d2 = ps487("D2", 0)), "<si><t>\u00e9\u20ac</t></si>"))) })
  # --- #574, lot B, dans le processus (aucune erreur R brute ni arret mesure
  # avant sur ces formes ; sonde sonde_574_lot_b.R et mesures du lot B,
  # 1818b4d, openxlsx 4.2.5.2) : meme refus.
  rb574 <- function(f, attendu) tous487(chemins483(f, lire487), function(m) identical(m, attendu))
  verifier("xlsx (#574 m1, R6) : deux <c r=\"B2\"> (11.5 puis 999) : refus R6 \"B2\" (avant : 999 lu par les deux chemins, ok = TRUE)",
           rb574(feuille575(ser574(paste0(nb487("B2", 11.5), nb487("B2", 999))), NULL), texte574r6("B2")))
  verifier("xlsx (#574, R4) : attribut hors liste, repete, de valeur ou d'ecriture non prevue : s=\"xr=_D2\" (avant : valeur placee en D2 par openxlsx, en B2 en interne), t='s' et t precede d'une tabulation (avant : chaine partagee 11.5 en interne, indice 0 par openxlsx), s repete, ph=\"2\", foo=\"1\" : refus R4",
           rb574(feuille575(ser574('<c s="xr=_D2" r="B2"><v>11.5</v></c>'), NULL), texte574r4("B2 : s")) &&
             rb574(feuille575(ser574("<c r=\"B2\" t='s'><v>0</v></c>"), "<si><t>11.5</t></si>"), texte574r4("B2 : t")) &&
             rb574(feuille575(ser574('<c r="B2"\tt="s"><v>0</v></c>'), "<si><t>11.5</t></si>"), texte574r4("B2 : t")) &&
             rb574(feuille575(ser574('<c r="B2" s="1" s="2"><v>11.5</v></c>'), NULL), texte574r4("B2 : s")) &&
             rb574(feuille575(ser574('<c r="B2" ph="2"><v>11.5</v></c>'), NULL), texte574r4("B2 : ph")) &&
             rb574(feuille575(ser574('<c r="B2" foo="1"><v>11.5</v></c>'), NULL), texte574r4("B2 : foo")))
  verifier("xlsx (#574, R3) : cellule apres </sheetData>, second <sheetData>, <sheetData > (avant : cellule hors du bloc lue par les deux chemins ; <sheetData > lu NULL par openxlsx) : refus R3",
           rb574(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>", charToRaw('</sheetData><c r="D2"><v>7</v></c>')),
                 texte574r3("balise <c>, apres la cellule C2")) &&
             rb574(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>",
                                charToRaw('</sheetData><sheetData><row r="5"><c r="D5"><v>7</v></c></row></sheetData>')),
                   texte574r3("balise <sheetData>, avant la premiere cellule, balise <sheetData>, apres la cellule C2")) &&
             rb574(retoucher574(feuille575(ser574(), NULL), fe574, "<sheetData>", charToRaw("<sheetData >")),
                   texte574r3("balise <sheetData>, avant la premiere cellule")))
  # Decision D-S1-35 (M1 de l'audit de la revue finale de S1) : balises
  # <sheetData> toutes fermantes refusees ; une fermante en surnombre est
  # citee, non l'ouvrante (mineur m1). Avant (moteur 261c45e, sonde
  # sondes/sonde_574_lot_g.R) : deux </sheetData> sans ouvrante, lues par le
  # lecteur interne (11.5), "Fichier vide" par openxlsx ; fermante en
  # surnombre refusee en citant <sheetData> ; fermante seule refusee en
  # citant les balises <c>.
  verifier("xlsx (#574, R3, D-S1-35) : deux </sheetData> sans ouvrante, </sheetData> seule en tete, <sheetData>...</sheetData></sheetData>, <sheetData/>...</sheetData> : refus R3, position citant la fermante en surnombre",
           rb574(retoucher574(feuille575(ser574(), NULL), fe574, "<sheetData>", charToRaw("</sheetData>")),
                 texte574r3("balise </sheetData>, avant la premiere cellule, balise </sheetData>, apres la cellule C2")) &&
             rb574(retoucher574(retoucher574(feuille575(ser574(), NULL), fe574, "<sheetData>", charToRaw("</sheetData>")),
                                fe574, "</sheetData></worksheet>", charToRaw("</worksheet>")),
                   texte574r3("balise </sheetData>, avant la premiere cellule")) &&
             rb574(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>", charToRaw("</sheetData></sheetData>")),
                   texte574r3("balise </sheetData>, apres la cellule C2")) &&
             rb574(retoucher574(feuille575(ser574(), NULL), fe574, "<sheetData>", charToRaw("<sheetData/>")),
                   texte574r3("balise <sheetData>, avant la premiere cellule, balise </sheetData>, apres la cellule C2")))
  # Mineur m1 de l'audit leger du lot G : </sheetData> puis <sheetData>
  # (permutees) ; l'ouvrante non fermee est citee avec la fermante en
  # surnombre (avant, moteur 5950e03 : </sheetData> seule citee).
  verifier("xlsx (#574, R3, m1 du lot G) : </sheetData> puis <sheetData> (permutees) : refus R3 citant la fermante en surnombre et l'ouvrante non fermee",
           rb574(retoucher574(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>", charToRaw("<sheetData>")),
                              fe574, "<sheetData>", charToRaw("</sheetData>")),
                 texte574r3("balise </sheetData>, avant la premiere cellule, balise <sheetData>, apres la cellule C2")))
  # Decision D-S1-37 (H1 de l'audit leger du lot G) : relations forgees qui
  # font lire a openxlsx une autre feuille que le lecteur interne. Avant
  # (moteur 5950e03, sonde sondes/sonde_574_lot_h.R, openxlsx 4.2.5.2) :
  # Id="rId11" dans la valeur d'un autre attribut, RelId="rId11", Id repete
  # ou x:Id dans une relation de cible sheet2.xml placee avant la vraie, nom
  # de feuille portant r:id="rId12", r:id de la premiere feuille entre
  # apostrophes (deux feuilles) : 11.5 en interne, 999 par openxlsx ; deux
  # relations rId11, sheet2.xml d'abord : 999 sur les deux chemins ;
  # id="rId12" r:id="rId11", nom de feuille portant ">" : 999 en interne
  # (ok = TRUE dans tous les cas). Refus, partie et
  # position citees.
  texte574h <- function(partie, pos) sprintf("Classeur illisible : la partie %s du classeur designe la feuille lue de facon ambigue (%s) ; l'outil ne lit pas cette forme de facon sure (une autre feuille pourrait etre lue). Enregistrer de nouveau le classeur depuis un tableur.", partie, pos)
  deux574h <- function() classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = ser574()),
                                          list(nom = "E", fichier = "sheet2.xml", xml = ser574(nb487("B2", 999)))))
  rel574h <- function(att) charToRaw(paste0('<Relationship ', att, ' Type="', rt487, '/worksheet" Target="worksheets/sheet2.xml"/><Relationship Id="rId11"'))
  avant574h <- function(att) retoucher574(deux574h(), rl574, '<Relationship Id="rId11"', rel574h(att))
  verifier("xlsx (#574, D-S1-37) : relation de cible sheet2.xml placee avant la vraie, portant Foo='Id=\"rId11\"', RelId=\"rId11\", Id=\"rId9\" Id=\"rId11\", x:Id=\"rId9\" Id=\"rId11\", ou de meme Id rId11 (avant : 999 lu par openxlsx, ou par les deux chemins) : refus nommant xl/_rels/workbook.xml.rels, meme texte",
           rb574(avant574h("Id=\"rIdQ\" Foo='Id=\"rId11\"'"),
                 texte574h(rl574, "texte Id=\"rId11\" hors de l'attribut Id de la relation de la feuille lue : balise <Relationship> 1")) &&
             rb574(avant574h('RelId="rId11" Id="rIdQ"'),
                   texte574h(rl574, "texte Id=\"rId11\" hors de l'attribut Id de la relation de la feuille lue : balise <Relationship> 1")) &&
             rb574(avant574h('Id="rId9" Id="rId11"'),
                   texte574h(rl574, "balise <Relationship> 1 : attribut Id absent, repete ou prefixe (Id, Id)")) &&
             rb574(avant574h('x:Id="rId9" Id="rId11"'),
                   texte574h(rl574, "balise <Relationship> 1 : attribut Id absent, repete ou prefixe (x:Id, Id)")) &&
             rb574(avant574h('Id="rId11"'), texte574h(rl574, "Id rId11 en double : balises <Relationship> 1 et 2")))
  verifier("xlsx (#574, D-S1-37) : premiere feuille de nom portant r:id=\"rId12\", d'attributs id=\"rId12\" r:id=\"rId11\", de nom \"a>b\" (balise coupee), de r:id entre apostrophes ou precede d'une tabulation (deux feuilles) : refus nommant xl/workbook.xml, meme texte",
           rb574(retoucher574(deux574h(), wb574, 'name="D"', charToRaw("name='a r:id=\"rId12\"'")),
                 texte574h(wb574, "texte r:id=\" hors d'un attribut r:id : balise <sheet> 1")) &&
             rb574(retoucher574(deux574h(), wb574, 'r:id="rId11"', charToRaw('id="rId12" r:id="rId11"')),
                   texte574h(wb574, "balise <sheet> 1 : attribut r:id absent, repete ou prefixe autrement que r: (id, r:id)")) &&
             rb574(retoucher574(deux574h(), wb574, 'name="D"', charToRaw('name="a>b"')),
                   texte574h(wb574, "balise <sheet> 1 : attribut r:id absent, repete ou prefixe autrement que r: (aucun)")) &&
             rb574(retoucher574(deux574h(), wb574, 'r:id="rId11"', charToRaw("r:id='rId11'")),
                   texte574h(wb574, "balise <sheet> 1 de la feuille lue : relation rId11, mais relation rId12 pour un autre lecteur de classeur, qui ne lit que les balises <sheet> sans prefixe et les attributs r:id=\"...\" a identifiant de lettres et de chiffres")) &&
             rb574(retoucher574(deux574h(), wb574, ' r:id="rId11"', charToRaw('\tr:id="rId11"')),
                   texte574h(wb574, "balise <sheet> 1 de la feuille lue : relation rId11, mais relation rId12 pour un autre lecteur de classeur, qui ne lit que les balises <sheet> sans prefixe et les attributs r:id=\"...\" a identifiant de lettres et de chiffres")))
  if (!base::requireNamespace("openxlsx", quietly = TRUE))
    cat("  [saute] xlsx (#574, D-S1-37), temoins lus (11.5) : classeur d'openxlsx::write.xlsx() a deux feuilles : paquet non installe\n")
  verifier("xlsx (#574, D-S1-37) : temoins lus (11.5) : r:id dans une autre balise que <sheet> (externalReference), r:id='rId12' dans un nom de feuille, Id de relation entre apostrophes (openxlsx s'y arretait sur une erreur R), classeur de l'ecrivain interne, classeur d'openxlsx::write.xlsx() a deux feuilles",
           { lit574h <- function(f) { r <- chemins483(f, lire487); unlink(f); r }
             ok574h <- function(r) tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5))
             rap574h <- lit574h(retoucher574(deux574h(), rl574, 'Id="rId11"', charToRaw("Id='rId11'")))
             ecr574h <- lit574h(xlsx483(data.frame(t = 1, xt = 11.5, yt = 2)))
             # Classeur ecrit par openxlsx::write.xlsx() (ecrivain reel), lu par le
             # lecteur ; seulement si openxlsx est installe.
             ox574h <- if (base::requireNamespace("openxlsx", quietly = TRUE)) {
               fo <- tempfile(fileext = ".xlsx")
               openxlsx::write.xlsx(list(D = data.frame(t = 1, xt = 11.5, yt = 2), E = data.frame(t = 1, xt = 999, yt = 2)), fo)
               ok574h(lit574h(fo)) } else TRUE
             ok574h(lit574h(retoucher574(deux574h(), wb574, "</sheets>", charToRaw('</sheets><externalReferences><externalReference r:id="rId99"/></externalReferences>')))) &&
               ok574h(lit574h(retoucher574(deux574h(), wb574, 'name="D"', charToRaw("name=\"a r:id='rId12' b\"")))) &&
               is.data.frame(rap574h$interne) && identical(as.numeric(rap574h$interne$xt), 11.5) &&
               ok574h(ecr574h) && ox574h })
  # M1 de l'audit leger du lot H : openxlsx 4.2.5.2 colle les lignes de
  # xl/workbook.xml et des relations (readLines() puis paste(collapse = ""))
  # avant d'y chercher ' r:id="' et Id="rIdN". Avant (tete 291a47c, sonde
  # sondes/sonde_574_lot_h.R) : nom de feuille name='a r:id<LF>="rId12"' (ou
  # <CR>), relation de cible sheet2.xml placee avant la vraie portant
  # Foo='Id<LF>="rId11"' : premiere feuille lue en interne, seconde (999)
  # par openxlsx, ok = TRUE ; <LF> seul devant r:id de la premiere feuille
  # (deux feuilles) : seconde feuille lue par openxlsx, refus deja pose ;
  # espace puis <LF> devant r:id : refuse a tort (premiere feuille lue sur
  # les deux chemins avant le lot H, moteur 5950e03).
  verifier("xlsx (#574, D-S1-37, M1 du lot H) : texte colle par openxlsx (fins de ligne retirees) : nom de feuille name='a r:id<LF>=\"rId12\"' ou <CR>, relation de cible sheet2.xml placee avant la vraie portant Foo='Id<LF>=\"rId11\"', <LF> seul devant r:id de la premiere feuille (deux feuilles) : refus nommant la partie, meme texte",
           rb574(retoucher574(deux574h(), wb574, 'name="D"', charToRaw("name='a r:id\n=\"rId12\"'")),
                 texte574h(wb574, "texte r:id=\" hors d'un attribut r:id : balise <sheet> 1")) &&
             rb574(retoucher574(deux574h(), wb574, 'name="D"', charToRaw("name='a r:id\r=\"rId12\"'")),
                   texte574h(wb574, "texte r:id=\" hors d'un attribut r:id : balise <sheet> 1")) &&
             rb574(avant574h("Id=\"rIdQ\" Foo='Id\n=\"rId11\"'"),
                   texte574h(rl574, "texte Id=\"rId11\" hors de l'attribut Id de la relation de la feuille lue : balise <Relationship> 1")) &&
             rb574(retoucher574(deux574h(), wb574, ' r:id="rId11"', charToRaw('\nr:id="rId11"')),
                   texte574h(wb574, "balise <sheet> 1 de la feuille lue : relation rId11, mais relation rId12 pour un autre lecteur de classeur, qui ne lit que les balises <sheet> sans prefixe et les attributs r:id=\"...\" a identifiant de lettres et de chiffres")))
  verifier("xlsx (#574, D-S1-37, M1 du lot H) : temoins lus (11.5, deux feuilles) : espace puis <LF> devant r:id de la premiere feuille (refus a tort avant), attribut Id<LF>=\"rId11\" de la relation retenue, xl/workbook.xml et relations ecrits en fins de ligne CRLF",
           { lit574l <- function(f) { r <- chemins483(f, lire487); unlink(f); r }
             ok574l <- function(r) tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5))
             crlf574l <- function(f) {
               for (m in list(c(wb574, "?><workbook", "?>\r\n<workbook"), c(wb574, "<sheets>", "\r\n<sheets>\r\n"),
                              c(wb574, '"/><sheet ', '"/>\r\n<sheet '), c(wb574, "</sheets>", "\r\n</sheets>\r\n"),
                              c(rl574, '"/><Relationship ', '"/>\r\n<Relationship '), c(rl574, "?><Relationships", "?>\r\n<Relationships")))
                 f <- retoucher574(f, m[1], m[2], charToRaw(m[3]))
               f }
             ok574l(lit574l(retoucher574(deux574h(), wb574, ' r:id="rId11"', charToRaw(' \nr:id="rId11"')))) &&
               ok574l(lit574l(retoucher574(deux574h(), rl574, 'Id="rId11"', charToRaw('Id\n="rId11"')))) &&
               ok574l(lit574l(crlf574l(deux574h()))) })
  # --- #595 (decisions D-S1-38 et D-S1-39 du mainteneur ; textes d'actuary
  # de l'etape 1 de S4) : relation de la feuille lue a cible ambigue,
  # attribut Type ambigu, balise <Relationship> de forme non reconnue.
  # Mesures avant (moteur 9440415, R 4.3.3, openxlsx 4.2.5.2, sonde
  # sonde_595.R de l'etape 3 de S4, classeur de la serie de reference dont
  # la feuille 2 porte 999 : 999 lu donnait sigma_USP 0.5064392336 au lieu
  # de 0.1114524114, ok = TRUE) :
  #  - x:Target="...sheet2.xml" Target='...sheet1.xml' : 999 sur les deux
  #    chemins ; Target="...sheet2.xml" Target="...sheet1.xml" (avec ou sans
  #    x:) : 999 en interne, erreur R d'openxlsx ; Target='...sheet1.xml'
  #    avec x:Target="...sheet2.xml", Foo='Target="...sheet2.xml"' (ou
  #    Target<LF>=") ou xTarget="...sheet2.xml" : premiere feuille en
  #    interne, 999 par openxlsx ; Target="...sheet&#49;.xml" avec une entree
  #    xl/worksheets/sheet&#49;.xml, ou Target="...sheet1.xml" Foo="z.xml"
  #    avec une entree xl/worksheets/sheet1.xml" Foo="z.xml (999) : premiere
  #    feuille en interne, 999 par openxlsx ; Target='...sheet1.xml
  #    Target="..."' : "aucune feuille trouvee" sur les deux chemins ;
  #  - relation de la premiere feuille x:Type="...chartsheet"
  #    Type="...worksheet" : 999 sur les deux chemins ;
  #  - <Relationship<TAB>, <LF> ou <CR> en premiere relation,
  #    <RelationshipX ...> placee avant : openxlsx ne rend jamais la main
  #    (code 124 sous timeout), premiere feuille en interne ;
  #    <Relationship<TAB> en seconde relation, <Relationship<CR><LF><espace> :
  #    lus juste par les deux chemins ; <Relation<LF>ship<TAB> : "aucune
  #    feuille trouvee" sur les deux chemins.
  # Refus, meme texte ; <Relationship<CR><LF><espace> et
  # la forme "un attribut par ligne" (fin de ligne puis espace apres le nom
  # de la balise), lues juste par les deux chemins, sont des temoins.
  texte595b <- function(pos) sprintf("Classeur illisible : la partie xl/_rels/workbook.xml.rels du classeur porte une balise <Relationship> de forme non reconnue (balise(s) <Relationship> %s : caractere autre qu'une espace, \"/\" ou \">\" apres le nom de la balise, par exemple une tabulation, ou une fin de ligne suivie directement d'un attribut) ; l'outil ne lit pas cette forme de facon sure (la lecture pourrait ignorer cette relation, et lire une autre feuille). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  lien595 <- "balise <Relationship> 1, relation de la feuille lue : "
  t1_595 <- 'Target="worksheets/sheet1.xml"'
  cible595 <- function(par) retoucher574(deux574h(), rl574, t1_595, charToRaw(par))
  # Ajoute a l'archive f l'entree entree, copie de la partie source.
  ajouter595 <- function(f, entree, source) {
    x <- tempfile("a595_"); on.exit(unlink(x, recursive = TRUE))
    utils::unzip(f, exdir = x)
    file.copy(file.path(x, source), file.path(x, entree))
    unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", "xl"), flags = "-r9Xq")
    f
  }
  verifier("xlsx (#595, a1) : relation de la feuille lue portant x:Target=\"...sheet2.xml\" Target='...sheet1.xml' (avant : 999 sur les deux chemins, ok = TRUE), Target=\"...sheet2.xml\" Target=\"...sheet1.xml\" (avant : 999 en interne), Target='...sheet1.xml' x:Target=\"...sheet2.xml\" (avant : 999 par openxlsx) : refus nommant xl/_rels/workbook.xml.rels, meme texte",
           rb574(cible595("x:Target=\"worksheets/sheet2.xml\" Target='worksheets/sheet1.xml'"),
                 texte574h(rl574, paste0(lien595, "attribut Target repete ou prefixe (x:Target, Target)"))) &&
             rb574(cible595('Target="worksheets/sheet2.xml" Target="worksheets/sheet1.xml"'),
                   texte574h(rl574, paste0(lien595, "attribut Target repete ou prefixe (Target, Target)"))) &&
             rb574(cible595("Target='worksheets/sheet1.xml' x:Target=\"worksheets/sheet2.xml\""),
                   texte574h(rl574, paste0(lien595, "attribut Target repete ou prefixe (Target, x:Target)"))))
  verifier("xlsx (#595, a2) : relation de la feuille lue portant Foo='Target=\"...sheet2.xml\"' avant ou apres Target='...sheet1.xml', Foo='Target<LF>=\"...\"' (texte colle), Target='...sheet1.xml Target=\"...\"', xTarget=\"...sheet2.xml\" (avant : 999 par openxlsx, ou aucune feuille) : refus nommant xl/_rels/workbook.xml.rels, meme texte",
           rb574(cible595("Foo='Target=\"worksheets/sheet2.xml\"' Target='worksheets/sheet1.xml'"),
                 texte574h(rl574, paste0(lien595, "texte Target= dans la valeur de l'attribut Foo"))) &&
             rb574(cible595("Target='worksheets/sheet1.xml' Foo='Target=\"worksheets/sheet2.xml\"'"),
                   texte574h(rl574, paste0(lien595, "texte Target= dans la valeur de l'attribut Foo"))) &&
             rb574(cible595("Foo='Target\n=\"worksheets/sheet2.xml\"' Target='worksheets/sheet1.xml'"),
                   texte574h(rl574, paste0(lien595, "texte Target= dans la valeur de l'attribut Foo"))) &&
             rb574(cible595("Target='worksheets/sheet1.xml Target=\"worksheets/sheet2.xml\"'"),
                   texte574h(rl574, paste0(lien595, "texte Target= dans la valeur de l'attribut Target"))) &&
             rb574(cible595("xTarget=\"worksheets/sheet2.xml\" Target='worksheets/sheet1.xml'"),
                   texte574h(rl574, paste0(lien595, "texte Target= ailleurs qu'au debut de l'attribut Target (par exemple a la fin du nom d'un autre attribut, ou apres la balise ouvrante)"))))
  # Entree d'archive au nom portant des guillemets : creee seulement hors
  # de Windows (nom de fichier interdit) ; la forme a entite vaut partout.
  verifier("xlsx (#595, a3) : Target=\"worksheets/sheet&#49;.xml\" avec une entree xl/worksheets/sheet&#49;.xml (999), et hors de Windows Target=\"...sheet1.xml\" Foo=\"z.xml\" avec une entree xl/worksheets/sheet1.xml\" Foo=\"z.xml (999) (avant : 999 par openxlsx, ok = TRUE) : refus nommant xl/_rels/workbook.xml.rels, meme texte",
           { a3_595 <- texte574h(rl574, paste0(lien595, "cible differente pour un autre lecteur de classeur, qui lit le texte de l'attribut Target=\"...\" tel quel, sans decoder les references de caracteres (&...;), jusqu'au dernier texte xml\" de la relation"))
             rb574(ajouter595(cible595('Target="worksheets/sheet&#49;.xml"'), "xl/worksheets/sheet&#49;.xml", "xl/worksheets/sheet2.xml"), a3_595) &&
               (.Platform$OS.type == "windows" ||
                  rb574(ajouter595(cible595(paste0(t1_595, ' Foo="z.xml"')), 'xl/worksheets/sheet1.xml" Foo="z.xml', "xl/worksheets/sheet2.xml"), a3_595)) })
  verifier("xlsx (#595, Type) : relation de la premiere feuille portant x:Type=\"...chartsheet\" Type=\"...worksheet\", ou Type repete (avant : 999 sur les deux chemins, ok = TRUE) : refus nommant xl/_rels/workbook.xml.rels, meme texte",
           rb574(retoucher574(deux574h(), rl574, paste0('Id="rId11" Type="', rt487, '/worksheet"'),
                              charToRaw(paste0('Id="rId11" x:Type="', rt487, '/chartsheet" Type="', rt487, '/worksheet"'))),
                 texte574h(rl574, "balise <Relationship> 1 : attribut Type repete ou prefixe (x:Type, Type)")) &&
             rb574(retoucher574(deux574h(), rl574, paste0('Id="rId11" Type="', rt487, '/worksheet"'),
                                charToRaw(paste0('Id="rId11" Type="', rt487, '/chartsheet" Type="', rt487, '/worksheet"'))),
                   texte574h(rl574, "balise <Relationship> 1 : attribut Type repete ou prefixe (Type, Type)")))
  verifier("xlsx (#595) : temoins lus (11.5) : Target unique entre apostrophes ou a blancs autour de = (openxlsx s'y arretait sur une erreur R, #487), <x:Relationship<TAB> prefixee (idem), relation sans attribut Type (cible sous worksheets/)",
           { lit595 <- function(f) { r <- chemins483(f, lire487); unlink(f); r }
             interne595 <- function(r) is.data.frame(r$interne) && identical(as.numeric(r$interne$xt), 11.5)
             interne595(lit595(cible595("Target='worksheets/sheet1.xml'"))) &&
               interne595(lit595(cible595('Target = "worksheets/sheet1.xml"'))) &&
               interne595(lit595(retoucher574(deux574h(), rl574, '<Relationship Id="rId11"', charToRaw('<x:Relationship\tId="rId11"')))) &&
               tous487(lit595(retoucher574(deux574h(), rl574, paste0('Id="rId11" Type="', rt487, '/worksheet" '), charToRaw('Id="rId11" '))),
                       function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5)) })
  # Balises <Relationship> : en sous-processus Rscript borne (timeout 60 s),
  # par le lecteur (jusqu'a #604, sur les deux chemins : openxlsx 4.2.5.2
  # pouvait ne pas rendre la main) ; un processus qui ne rend pas la main
  # (code 124) fait echouer le test.
  fils595 <- tempfile("fils595_", fileext = ".R")
  writeLines(c(
    "a <- commandArgs(TRUE)",
    "source(file.path(a[1], \"R\", \"charger_moteur.R\"))",
    "charger_moteur(file.path(a[1], \"R\", \"engine.R\"))",
    "r <- tryCatch(engine_lire_xlsx(a[2]), error = function(e) e)",
    "cat(\"CLASSE=\", class(r)[1], \"\\n\", sep = \"\")",
    "cat(\"MESSAGE=\", if (inherits(r, \"condition\")) conditionMessage(r) else \"\", \"\\n\", sep = \"\")",
    "if (is.data.frame(r)) cat(\"LU=\", paste(format(as.numeric(r$xt), digits = 15), collapse = \";\"), \"\\n\", sep = \"\")"), fils595)
  lancer595 <- function(f) {
    out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(c(fils595, racine575, f)),
                                    stdout = TRUE, stderr = TRUE, timeout = 60))
    st <- attr(out, "status"); if (is.null(st)) st <- 0L
    list(st = as.integer(st), classe = sub("^CLASSE=", "", grep("^CLASSE=", out, value = TRUE)),
         message = sub("^MESSAGE=", "", grep("^MESSAGE=", out, value = TRUE)),
         lu = sub("^LU=", "", grep("^LU=", out, value = TRUE)))
  }
  # attendu : message du refus (classe usp_refus_lecture), ou lu = valeurs
  # de xt attendues. Rend TRUE ou un texte qui decrit la lecture.
  sous595 <- function(f, attendu = NULL, lu = NULL) {
    x <- lancer595(f)
    unlink(f)
    if (identical(x$st, 0L) &&
          (if (is.null(lu)) identical(x$classe, "usp_refus_lecture") && identical(x$message, attendu)
           else identical(x$lu, lu))) return(TRUE)
    sprintf("code %d%s, CLASSE=%s, MESSAGE=%s, LU=%s", x$st,
            if (identical(x$st, 124L)) " (le processus n'a pas rendu la main en 60 s)" else "",
            paste(x$classe, collapse = "|"), paste(x$message, collapse = " | "),
            paste(x$lu, collapse = "|"))
  }
  rel1_595 <- '<Relationship Id="rId11"'
  balise595 <- function(par, motif = rel1_595) retoucher574(deux574h(), rl574, motif, charToRaw(par))
  verifier("xlsx (#595, b) : premiere relation <Relationship<TAB>, <LF> ou <CR> (avant : openxlsx ne rendait jamais la main), <RelationshipX ...> placee avant (idem), <Relation<LF>ship<TAB> (balise formee par le collage), seconde relation <Relationship<TAB>, apres une premiere relation sans prefixe ou prefixee (<x:Relationship ...>, comptee dans le rang) : refus nommant la balise, code 0, classe usp_refus_lecture, meme texte, en sous-processus borne (echec si le processus ne rend pas la main)",
           { res595 <- list(
               sous595(balise595('<Relationship\tId="rId11"'), texte595b("1")),
               sous595(balise595('<Relationship\nId="rId11"'), texte595b("1")),
               sous595(balise595('<Relationship\rId="rId11"'), texte595b("1")),
               sous595(balise595(paste0('<RelationshipX Id="rId9" Type="', rt487, '/worksheet" Target="worksheets/sheet2.xml"/>', rel1_595)),
                       texte595b("1")),
               sous595(balise595('<Relation\nship\tId="rId11"'), texte595b("1")),
               sous595(balise595('<Relationship\tId="rId12"', '<Relationship Id="rId12"'), texte595b("2")),
               sous595(retoucher574(balise595('<x:Relationship Id="rId11"'), rl574, '<Relationship Id="rId12"', charToRaw('<Relationship\tId="rId12"')),
                       texte595b("2")))
             if (all(vapply(res595, isTRUE, NA))) TRUE else paste(unlist(res595[!vapply(res595, isTRUE, NA)]), collapse = " // ") })
  # Relations des deux feuilles ecrites un attribut par ligne, fins de
  # ligne fl (forme lue juste par les deux chemins, mesure de l'audit leger
  # de l'etape 3 de S4).
  par_ligne595 <- function(fl) {
    f <- deux574h()
    for (k in 1:2) {
      av <- sprintf('<Relationship Id="rId1%d" Type="%s/worksheet" Target="worksheets/sheet%d.xml"/>', k, rt487, k)
      f <- retoucher574(f, rl574, av, charToRaw(gsub(" ", paste0(fl, " "), av, fixed = TRUE)))
    }
    f
  }
  verifier("xlsx (#595, b) : temoins lus (11.5), en sous-processus borne : racine <Relationships<TAB>xmlns, racine <Relationships<LF>xmlns (collee : <Relationshipsxmlns), relations ecrites une par ligne (<LF> avant <Relationship), <Relationship<CR><LF><espace>Id=, relations ecrites un attribut par ligne (<LF><espace> ou <CR><LF><espace> avant chaque attribut)",
           { res595t <- list(
               sous595(balise595('<Relationship\r\n Id="rId11"'), lu = "11.5"),
               sous595(par_ligne595("\n"), lu = "11.5"),
               sous595(par_ligne595("\r\n"), lu = "11.5"),
               sous595(balise595("<Relationships\txmlns", "<Relationships xmlns"), lu = "11.5"),
               sous595(balise595("<Relationships\nxmlns", "<Relationships xmlns"), lu = "11.5"),
               sous595(retoucher574(balise595(paste0("\n", rel1_595)), rl574, '"/><Relationship Id="rId12"', charToRaw('"/>\n<Relationship Id="rId12"')),
                       lu = "11.5"))
             if (all(vapply(res595t, isTRUE, NA))) TRUE else paste(unlist(res595t[!vapply(res595t, isTRUE, NA)]), collapse = " // ") })
  unlink(fils595)
  # Feuille a lire masquee (#720, decision du mainteneur) : avant, ses donnees
  # etaient calculees a la place de celles de la feuille visible, sans message.
  # deux720 : deux feuilles, D (11.5) puis E (999) ; par remplace, dans
  # xl/workbook.xml, les attributs de la balise <sheet> de D ou de E.
  deux720 <- function(par, motif = 'name="D" sheetId="1" r:id="rId11"') retoucher574(deux574h(), wb574, motif, charToRaw(enc2utf8(par)))
  brut720 <- function(f) { on.exit(unlink(f)); tryCatch(engine_lire_xlsx(f), error = identity) }
  masquee720 <- function(f, nom, etat) {
    r <- brut720(f)
    inherits(r, "usp_refus_lecture") && identical(conditionMessage(r), sprintf(TEXTE_REFUS_FEUILLE_MASQUEE, nom, etat))
  }
  verifier("xlsx (#720) : premiere feuille state=\"hidden\" ou \"veryHidden\" (avant : lue sans message) : refus motive, feuille et etat cites",
           masquee720(deux720('name="D" sheetId="1" state="hidden" r:id="rId11"'), "\"D\"", "hidden") &&
             masquee720(deux720('name="D" sheetId="1" state="veryHidden" r:id="rId11"'), "\"D\"", "veryHidden"))
  verifier("xlsx (#720) : ecritures XML du meme etat (state en tete ou en fin, apostrophes, blancs autour de =, tabulation, reference &#104;, feuille seule prefixee <x:sheet>) : meme refus",
           all(vapply(list('state="hidden" name="D" sheetId="1" r:id="rId11"', 'name="D" sheetId="1" r:id="rId11" state="hidden"',
                           "name=\"D\" sheetId=\"1\" state='hidden' r:id=\"rId11\"", 'name="D" sheetId="1" state = "hidden" r:id="rId11"',
                           'name="D" sheetId="1"\tstate="hidden" r:id="rId11"', 'name="D" sheetId="1" state="&#104;idden" r:id="rId11"'),
                      function(p) masquee720(deux720(p), "\"D\"", "hidden"), NA)) &&
             masquee720(retoucher574(feuille575(ser574(), NULL), wb574, "<sheet name=\"D\"", charToRaw("<x:sheet state=\"hidden\" name=\"D\"")), "\"D\"", "hidden"))
  verifier("xlsx (#720) : nom de la feuille masquee cite en clair (entites, reference numerique, accent), guillemet et tabulation echappes, 100 caracteres au plus ; \">\" en clair dans un nom place avant state",
           masquee720(deux720('name="R&amp;D &lt;2024&gt; &#233;t\u00e9" sheetId="1" state="hidden" r:id="rId11"'), "\"R&D <2024> \u00e9t\u00e9\"", "hidden") &&
             masquee720(deux720('name="a&quot;b&#9;c" sheetId="1" state="hidden" r:id="rId11"'), "\"a\\\"b\\tc\"", "hidden") &&
             masquee720(deux720(sprintf('name="%s" sheetId="1" state="hidden" r:id="rId11"', strrep("n", 101))), sprintf("\"%s\"", strrep("n", 100)), "hidden") &&
             masquee720(deux720('sheetId="1" r:id="rId11" name="a>b" state="hidden"'), "\"a>b\"", "hidden"))
  verifier("xlsx (#720) : attribut state de valeur non prevue (Hidden, vide, blanc en tete), repete ou prefixe : refus de designation",
           all(vapply(list('state="Hidden"', 'state=""', 'state=" hidden"', 'state="visible" state="hidden"', 'x:state="hidden"', 'state="visible" x:state="hidden"'),
                      function(p) rb574(deux720(paste('name="D" sheetId="1" r:id="rId11"', p)),
                                        texte574h(wb574, "balise <sheet> 1 de la feuille lue : attribut state repete, prefixe, illisible ou de valeur non prevue")), NA)))
  ref720 <- brut720(feuille575(ser574(), NULL))
  lue720 <- function(f, nom) { r <- brut720(f); identical(attr(r, "feuille_lue"), nom) && { attr(r, "feuille_lue") <- NULL; identical(r, ref720) } }
  E720 <- 'name="E" sheetId="2" r:id="rId12"'
  verifier("xlsx (#720) : classeurs admis, tableau identical() a celui d'un classeur d'une feuille : autre feuille hidden, veryHidden ou de state non prevu, state=\"visible\" explicite, texte state=\"hidden\" dans le nom ; feuille lue nommee des que le classeur en a plusieurs, sinon aucun attribut",
           is.data.frame(ref720) && identical(as.numeric(ref720$xt), 11.5) && is.null(attr(ref720, "feuille_lue")) &&
             lue720(deux574h(), "\"D\"") &&
             all(vapply(c("hidden", "veryHidden", "autre"), function(e) lue720(deux720(sprintf('%s state="%s"', E720, e), E720), "\"D\""), NA)) &&
             lue720(deux720('name="D" sheetId="1" state="visible" r:id="rId11"'), "\"D\"") &&
             lue720(deux720("name='x state=\"hidden\"' sheetId=\"1\" r:id=\"rId11\""), "\"x state=\\\"hidden\\\"\"") &&
             lue720(deux720('name="Donn\u00e9es &lt;2024&gt;" sheetId="1" r:id="rId11"'), "\"Donn\u00e9es <2024>\"") &&
             lue720(retoucher574(feuille575(ser574(), NULL), wb574, 'name="D"', charToRaw('name="D" state="visible"')), NULL))
  g720 <- function(etat) brut720(brut487(wb487(sprintf('<sheet name="G" sheetId="1" state="%s" r:id="rId1"/><sheet name="D" sheetId="3" r:id="rId2"/>', etat)),
    rels487(paste0(lien487("rId2", "worksheets/sheet1.xml"), lien487("rId1", "chartsheets/sheet1.xml", "chartsheet"))), list("xl/worksheets/sheet1.xml" = NULL, "xl/chartsheets/sheet1.xml" = cs487)))
  verifier("xlsx (#720) : feuille de graphique masquee avant la feuille de calcul, visible : sans effet, feuille de calcul lue et nommee",
           identical(g720("hidden"), g720("visible")) && identical(attr(g720("hidden"), "feuille_lue"), "\"D\"") && identical(as.numeric(g720("hidden")$xt), c(1, 3)))
  verifier("xlsx (#720) : le nom de la feuille lue ne change pas l'interpretation (series et triangle) ; premiere feuille vide d'un classeur de deux feuilles : tableau vide, feuille nommee",
           { s <- ser483; t <- tri483; attr(s, "feuille_lue") <- attr(t, "feuille_lue") <- "\"D\""
             f <- classeur487(list(list(nom = "Vide", fichier = "sheet1.xml", xml = ""), list(nom = "E", fichier = "sheet2.xml", xml = ser574())))
             v <- engine_lire_xlsx(f, entete = FALSE); unlink(f)
             isTRUE(ref_ser$ok) && isTRUE(ref_tri$ok) && identical(engine_lire_donnees_csv(s), ref_ser) && identical(engine_lire_triangle(t), ref_tri) &&
               identical(dim(v), c(0L, 0L)) && identical(attr(v, "feuille_lue"), "\"Vide\"") })
  # Lignes et colonnes masquees (#749, regle R13 et attribut colonnes_masquees ;
  # table du par. A.4 de la specification d'actuary du 31/12/2026). La lecture
  # est la meme pour les primes et la reserve no 1 (engine_lire_donnees_csv()).
  # feuille749 : tableau d en ligne 1 et suivantes ; att, attributs de <row>,
  # nommes par la ligne ; sup, cellules ajoutees en fin de ligne, de meme (une
  # ligne sans donnees est ajoutee) ; avant, XML place avant <sheetData> ; cel,
  # cellules ecrites a la place de celles du tableau, nommees par la reference.
  s749 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
  t749 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  anc749 <- rbind(data.frame(t = -1:0, xt = c(95, 99), yt = c(85, 60)), s749)
  note749 <- cbind(s749, note = 41:48)
  feuille749 <- function(d, att = character(0), avant = "", sup = character(0), cel = character(0)) {
    lettres <- LETTERS[seq_along(d)]
    n <- max(nrow(d) + 1L, as.integer(names(sup)))
    x <- vapply(seq_len(n), function(i) {
      v <- if (i == 1L) names(d) else if (i <= nrow(d) + 1L) unlist(d[i - 1L, ]) else numeric(0)
      ref <- paste0(lettres[seq_along(v)], rep(i, length(v)))
      x <- if (i == 1L) en487(ref, sprintf("<t>%s</t>", v)) else nb487(ref, sprintf("%.17g", v))
      x[is.na(v)] <- ""; x[ref %in% names(cel)] <- cel[intersect(ref, names(cel))]
      k <- as.character(i)
      sprintf('<row r="%d"%s>%s%s</row>', i, if (k %in% names(att)) paste0(" ", att[[k]]) else "",
              paste(x, collapse = ""), if (k %in% names(sup)) sup[[k]] else "")
    }, "")
    classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste(x, collapse = ""))), avant = avant)
  }
  partout749 <- function(a, n = 11L) stats::setNames(rep(a, n), seq_len(n))
  cols749 <- function(...) paste0("<cols>", paste0("<col ", c(...), "/>", collapse = ""), "</cols>")
  # Lecture puis interpretation : list(tab, int) ; tab, l'erreur si refus.
  lu749 <- function(f) {
    on.exit(unlink(f))
    tab <- tryCatch(engine_lire_xlsx(f), error = identity)
    list(tab = tab, int = if (is.data.frame(tab)) (if ("j0" %in% names(tab)) engine_lire_triangle else engine_lire_donnees_csv)(tab))
  }
  # Refus a la lecture, au motif exact ; refus de l'interpretation, colonnes
  # citees par leurs lettres ; lecture sans le masquage, attribut compris.
  leve749 <- function(f, texte) { r <- lu749(f)$tab; inherits(r, "usp_refus_lecture") && identical(conditionMessage(r), texte) }
  lignes749 <- function(f, k) leve749(f, sprintf(TEXTE_REFUS_LIGNES_MASQUEES, k))
  forme749 <- function(f, k) leve749(f, sprintf(TEXTE_REFUS_FORME_MASQUAGE, k))
  colonnes749 <- function(f, k) { r <- lu749(f); is.data.frame(r$tab) && identical(r$int$ok, FALSE) &&
    identical(r$int$erreurs, sprintf(MOTIF_COLONNES_MASQUEES, k)) }
  temoin749 <- list(s = lu749(feuille749(s749)), anc = lu749(feuille749(anc749)), note = lu749(feuille749(note749)), t = lu749(feuille749(t749)))
  pareil749 <- function(f, ref) identical(lu749(f), temoin749[[ref]])
  verifier("xlsx (#749) : temoins lus (8 et 10 annees, colonne note, triangle 8 x 8), sans attribut colonnes_masquees",
           all(vapply(temoin749, function(r) isTRUE(r$int$ok) && is.null(attr(r$tab, "colonnes_masquees")), NA)) &&
             identical(temoin749$s$int$xt, s749$xt) && identical(temoin749$anc$int$n, 10L) &&
             identical(names(temoin749$note$tab), names(note749)) && identical(dim(temoin749$t$int$triangle), c(8L, 8L)))
  verifier("xlsx (#749) : textes exacts des trois motifs",
           lignes749(feuille749(anc749, c("2" = 'hidden="1"')), "2") &&
             identical(sprintf(TEXTE_REFUS_LIGNES_MASQUEES, "2"), "Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2). L'outil lit toutes les lignes : ces valeurs seraient lues sans etre visibles dans le tableur. Afficher toutes les lignes (retirer le filtre, deplier le plan, puis afficher les lignes masquees), verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur. Si le tableur ne propose pas ces commandes, copier les donnees voulues dans un nouveau classeur et verifier qu'il ne porte rien d'autre.") &&
             identical(sprintf(MOTIF_COLONNES_MASQUEES, "C"), "Colonne(s) C de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. Leurs valeurs seraient lues sans etre visibles dans le tableur. Afficher ces colonnes, verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur.") &&
             identical(sprintf(TEXTE_REFUS_FORME_MASQUAGE, "ligne 2 : hidden"), "Classeur illisible : dans la feuille lue, le masquage ou la dimension d'une ligne ou d'une colonne est ecrit sous une forme que l'outil ne lit pas (ligne 2 : hidden) ; l'outil ne peut pas dire si les valeurs sont visibles. Enregistrer de nouveau le classeur depuis un tableur, puis verifier que toutes les lignes et colonnes utiles sont affichees."))
  verifier("xlsx (#749) : ligne a valeur masquee (hidden 1, true, apostrophes, &#49;), de hauteur nulle (0 avec ou sans customHeight, 0.0), avec zeroHeight : refus, ligne citee (avant : annee lue sans message)",
           all(vapply(c('hidden="1"', 'hidden="true"', "hidden='1'", 'hidden="&#49;"', 'ht="0"', 'ht="0" customHeight="1"', 'ht="0.0"', 'ht="15" hidden="1"'),
                      function(a) lignes749(feuille749(anc749, c("2" = a)), "2"), NA)) &&
             lignes749(feuille749(anc749, c("2" = 'hidden="1"'), '<sheetFormatPr defaultRowHeight="15" zeroHeight="1"/>'), "2"))
  verifier("xlsx (#749) : plan replie (hidden et outlineLevel, collapsed sur la ligne visible), lignes filtrees (hidden et <autoFilter>), en-tete masque, premiere et derniere lignes d'un triangle : refus, lignes citees",
           lignes749(feuille749(anc749, c("2" = 'hidden="1" outlineLevel="1"', "3" = 'hidden="1" outlineLevel="1"', "4" = 'collapsed="1"')), "2, 3") &&
             lignes749(retoucher574(feuille749(anc749, c("2" = 'hidden="1"', "3" = 'hidden="1"')), fe574, "</sheetData>",
                                    charToRaw('</sheetData><autoFilter ref="A1:C11"/>')), "2, 3") &&
             lignes749(feuille749(s749, c("1" = 'hidden="1"')), "1") && lignes749(feuille749(t749, c("1" = 'hidden="1"')), "1") &&
             lignes749(feuille749(t749, c("2" = 'hidden="1"')), "2") && lignes749(feuille749(t749, c("9" = 'hidden="1"')), "9"))
  verifier("xlsx (#749) : hidden=\"0\" ou \"false\" sur toutes les lignes (forme de LibreOffice), zeroHeight (lignes sans hidden, hidden=\"0\", ht=\"15\"), outlineLevel, collapsed seul (limite), ht=\"0.75\", x14ac:dyDescent, Hidden=\"1\" : tableau et interpretation identical() au classeur sans ces attributs",
           all(vapply(c('hidden="0"', 'hidden="false"', 'outlineLevel="1"', 'collapsed="1"', 'ht="0.75" customHeight="1"', 'spans="1:3" x14ac:dyDescent="0.25"', 'Hidden="1"'),
                      function(a) pareil749(feuille749(anc749, partout749(a)), "anc"), NA)) &&
             all(vapply(list(character(0), partout749('hidden="0"'), partout749('ht="15" customHeight="1"')),
                        function(a) pareil749(feuille749(anc749, a, '<sheetFormatPr defaultRowHeight="15" zeroHeight="1"/>'), "anc"), NA)))
  # Cellule qui compte : texte lu non vide (.nettoyer_cellules()). Ligne 10
  # sous les huit annees : le tableau garde sa ligne de fin, l'interpretation la retire.
  reserve749 <- function(cellules) lu749(feuille749(s749, c("10" = 'hidden="1"'), sup = c("10" = cellules)))$int
  verifier("xlsx (#749) : ligne masquee sans valeur (cellules stylees, <v/>, texte blanc ou vide, chaine partagee vide, formule de resultat \"\") : series identical() ; ligne masquee a note seule, zero, booleen ou formule de resultat non vide : refus",
           all(vapply(c('<c r="A10" s="0"/><c r="B10"><v/></c>', en487("A10", "<t> </t>"), en487("A10", "<t></t>"), '<c r="A10" t="str"><f>A1</f><v></v></c>',
                        '<c r="A10" t="str"><f>A1</f><v>&#10;</v></c>'),
                      function(x) identical(reserve749(x), temoin749$s$int), NA)) &&
             { f <- classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(ent574, ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2))),
                                                                                          '<row r="3" hidden="1">', ps487("A3", 0), "</row>"))), shared = "<si><t> </t></si>")
               identical(lu749(f)$int$n, 1L) } &&
             all(vapply(c(en487("D10", "<t>total</t>"), nb487("A10", 0), '<c r="A10" t="b"><v>0</v></c>', '<c r="A10" t="str"><f>A1</f><v>x</v></c>'),
                        function(x) lignes749(feuille749(s749, c("10" = 'hidden="1"'), sup = c("10" = x)), "10"), NA)))
  verifier("xlsx (#749) : <row> d'un <extLst>, dans la ligne masquee ou dans une ligne visible : sans effet sur la ligne de la cellule",
           { ext <- function(h) sprintf('<c r="D%s"><v>1</v><extLst><ext uri="u"><row hidden="%s"/></ext></extLst></c>', "%d", h)
             d <- cbind(anc749[0L, ], x = numeric(0))
             lignes749(feuille749(anc749, c("2" = 'hidden="1"'), sup = c("2" = paste0(sprintf(ext("0"), 2L), nb487("E2", 1)))), "2") &&
               isTRUE(lu749(feuille749(anc749, sup = c("2" = paste0(sprintf(ext("1"), 2L), nb487("E2", 1)))))$int$ok) })
  # Feuille aux lignes 1, 5 et 7 seules (att, attributs de la ligne 5) : le rang
  # d'une <row> n'est pas le numero de ligne de ses cellules.
  trous749 <- function(att = "") classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0(ent574,
    sprintf('<row r="5"%s>', att), nb487("A5", 1), nb487("B5", 11.5), nb487("C5", 2), "</row>",
    ligne487(7, c(nb487("A7", 2), nb487("B7", 12.5), nb487("C7", 3)))))))
  verifier("xlsx (#749) : lignes absentes du fichier (1, 5 et 7 seules ecrites) : ligne 5 masquee ou de forme non lue, refus citant la ligne 5 ; visible, tableau lu a ses lignes",
           lignes749(trous749(' hidden="1"'), "5") && forme749(trous749(' hidden="TRUE"'), "ligne 5 : hidden") &&
             identical(as.numeric(lu749(trous749())$tab$xt), c(NA, NA, NA, 11.5, NA, 12.5)))
  verifier("xlsx (#749) : hidden repete, prefixe, \"TRUE\", \"2\", vide ou borde de blancs, ht non decimal ou negatif, sur une ligne a valeur : refus de forme, position citee ; sur une ligne sans valeur : lu",
           all(vapply(c('hidden="0" hidden="1"', 'x:hidden="1"', 'hidden="TRUE"', 'hidden="2"', 'hidden=""', 'hidden=" 1 "', 'hidden="0" x:hidden="0"'),
                      function(a) forme749(feuille749(anc749, c("2" = a)), "ligne 2 : hidden"), NA)) &&
             all(vapply(c('ht="abc"', 'ht="-1"', 'ht=""', 'ht="0,5"', 'ht="15" ht="15"', 'x:ht="15"'),
                        function(a) forme749(feuille749(anc749, c("2" = a)), "ligne 2 : ht"), NA)) &&
             identical(lu749(feuille749(s749, c("10" = 'hidden="TRUE" ht="abc"'), sup = c("10" = '<c r="A10" s="0"/>')))$int, temoin749$s$int))
  verifier("xlsx (#749) : colonne lue masquee (hidden 1 ou true, avec ou sans width, plan replie) ou de largeur nulle (0, 0.0) : refus de l'interpretation, lettre citee, series (t, xt, yt) et triangle (i, derniere annee de developpement)",
           all(vapply(c('hidden="1"', 'width="9" hidden="true"', 'width="9" hidden="1" outlineLevel="1"', 'width="0"', 'width="0" customWidth="1"', 'width="0.0"'), function(a)
             all(vapply(1:3, function(k) colonnes749(feuille749(s749, avant = cols749(sprintf('min="%d" max="%d" %s', k, k, a))), LETTERS[k]), NA)) &&
               all(vapply(c(1L, 9L), function(k) colonnes749(feuille749(t749, avant = cols749(sprintf('min="%d" max="%d" %s', k, k, a))), LETTERS[k]), NA)), NA)))
  verifier("xlsx (#749) : plage de colonnes masquees 2 a 16384 : colonnes a valeur seules citees (cinq au plus) ; <col> qui se chevauchent, une seule masquee, dans les deux ordres : refus",
           colonnes749(feuille749(s749, avant = cols749('min="2" max="16384" hidden="1"')), "B, C") &&
             colonnes749(feuille749(t749, avant = cols749('min="2" max="16384" hidden="1"')), "B, C, D, E, F et 3 autre(s)") &&
             colonnes749(feuille749(s749, avant = cols749('min="2" max="3" width="9" hidden="1"', 'min="2" max="3" width="9"')), "B, C") &&
             colonnes749(feuille749(s749, avant = cols749('min="1" max="3" width="9"', 'min="3" max="3" hidden="1"')), "C"))
  verifier("xlsx (#749) : colonnes vides masquees jusqu'a 16384, hidden=\"0\" ou \"false\", defaultColWidth=\"0\", collapsed seul, <col> non masquee a bornes illisibles : tableau et interpretation identical()",
           all(vapply(c("s", "t"), function(r) { d <- list(s = s749, t = t749)[[r]]
             all(vapply(list(cols749(sprintf('min="%d" max="16384" width="0" hidden="1"', ncol(d) + 1L)), cols749('min="1" max="9" hidden="0"'),
                             cols749('min="1" max="9" width="9" hidden="false"'), cols749('min="1" max="9" collapsed="1"'), cols749('width="9"'),
                             cols749('min="9" max="1" width="9"'), '<sheetFormatPr defaultColWidth="0" defaultRowHeight="15"/>'),
                        function(a) pareil749(feuille749(d, avant = a), r), NA)) }, NA)))
  verifier("xlsx (#749) : colonne note masquee d'une serie : lue, attribut colonnes_masquees a sa position, tableau (attribut retire) et series identical() ; meme colonne dans un triangle : refus",
           { r <- lu749(feuille749(note749, avant = cols749('min="4" max="4" hidden="1"')))
             pos <- attr(r$tab, "colonnes_masquees"); attr(r$tab, "colonnes_masquees") <- NULL
             identical(pos, 4L) && identical(r, temoin749$note) } &&
             colonnes749(feuille749(cbind(t749, total = 41:48), avant = cols749('min="10" max="10" hidden="1"')), "J"))
  verifier("xlsx (#749) : colonne masquee a en-tete seul : sans effet dans une serie si elle n'est pas t ; colonne t vide : refus ; triangle : motif d'avant (colonne vide portant un en-tete)",
           isTRUE(lu749(feuille749(cbind(s749, note = NA), avant = cols749('min="4" max="4" hidden="1"')))$int$ok) &&
             colonnes749(feuille749(transform(s749, t = NA), avant = cols749('min="1" max="1" hidden="1"')), "A") &&
             { d <- cbind(t749, note = NA); a <- lu749(feuille749(d)); b <- lu749(feuille749(d, avant = cols749('min="10" max="10" hidden="1"')))
               identical(a$int, b$int) && startsWith(b$int$erreurs, "Colonne(s) vide(s) portant un en-tete") })
  verifier("xlsx (#749) : <col> a hidden repete, prefixe ou \"TRUE\", width non decimal ou negatif, couvrant une valeur ; <col> masquee a bornes absentes, non entieres, hors de 1 a 16384, inversees ou repetees ; <cols> ou <col> prefixe : refus de forme, position citee (series et triangle)",
           all(vapply(list(s749, t749), function(d) {
             f <- function(a, k) forme749(feuille749(d, avant = cols749('min="1" max="1" width="9"', a)), paste("balise <col> 2 :", k))
             all(vapply(c('hidden="0" hidden="1"', 'x:hidden="1"', 'hidden="TRUE"'), function(a) f(paste('min="2" max="2"', a), "hidden"), NA)) &&
               all(vapply(c('width="abc"', 'width="-1"', 'x:width="9"'), function(a) f(paste('min="2" max="2"', a), "width"), NA)) &&
               all(vapply(c('max="3"', 'min="x" max="3"', 'min="0" max="3"', 'min="2.0" max="3"', 'min="3" max="2"', 'min="2" min="2" max="3"'),
                          function(a) f(paste(a, 'hidden="1"'), "min"), NA)) &&
               all(vapply(c('min="2"', 'min="2" max="16385"', 'min="2" max="99999999999"', 'min="2" x:max="3"'), function(a) f(paste(a, 'width="0"'), "max"), NA)) &&
               forme749(feuille749(d, avant = '<x:cols><col min="3" max="3" hidden="1"/></x:cols>'), "balise <cols> prefixee") &&
               forme749(feuille749(d, avant = '<cols><x:col min="3" max="3"/></cols>'), "balise <col> prefixee") }, NA)))
  verifier("xlsx (#749) : forme non lue de hidden sur une <col> sans valeur : sans effet ; <xdr:col> et <xdr:row> apres </sheetData> : sans effet",
           pareil749(feuille749(s749, avant = cols749('min="4" max="9" hidden="TRUE" width="abc"')), "s") &&
             all(vapply(c("s", "t"), function(r) pareil749(retoucher574(feuille749(list(s = s749, t = t749)[[r]]), fe574, "</sheetData>",
               charToRaw('</sheetData><controls><anchor><from><xdr:col hidden="1">1</xdr:col><xdr:row hidden="1">1</xdr:row></from></anchor></controls>')), r), NA)))
  verifier("xlsx (#749) : combinaisons : lignes et colonnes masquees, motif des lignes seul ; forme non lue et ligne masquee, motif de forme seul ; sept lignes masquees, cinq citees ; ligne masquee sans en-tete (entete = FALSE) : refus",
           lignes749(feuille749(anc749, c("2" = 'hidden="1"'), cols749('min="3" max="3" hidden="1"')), "2") &&
             forme749(feuille749(anc749, c("2" = 'hidden="1"', "3" = 'hidden="TRUE" ht="x"'), cols749('min="3" max="3" hidden="TRUE"')),
                      "balise <col> 1 : hidden, ligne 3 : hidden, ligne 3 : ht") &&
             lignes749(feuille749(anc749, partout749('hidden="1"', 7L)), "1, 2, 3, 4, 5 et 2 autre(s)") &&
             { f <- feuille749(anc749, c("2" = 'hidden="1"')); e <- tryCatch(engine_lire_xlsx(f, entete = FALSE), error = identity); unlink(f)
               identical(class(e)[1L], "usp_refus_lecture") })
  verifier("xlsx (#749) : classeur deja refuse a l'admission et masque : motif d'avant (reference en double R6, ligne 1 vide R12, premiere feuille masquee #720)",
           rb574(retoucher574(feuille575(ser574(paste0(nb487("B2", 11.5), nb487("B2", 999))), NULL), fe574, '<row r="2">', charToRaw('<row r="2" hidden="1">')), texte574r6("B2")) &&
             leve749(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = paste0('<row r="2" hidden="1">', nb487("A2", 1), "</row>")))), MOTIF_LIGNE1_VIDE) &&
             leve749(retoucher574(feuille749(anc749, c("2" = 'hidden="1"')), wb574, '<sheet name="D"', charToRaw('<sheet state="hidden" name="D"')),
                     sprintf(TEXTE_REFUS_FEUILLE_MASQUEE, '"D"', "hidden")))
  verifier("xlsx (#749) : feuille masquee partout mais sans valeur, ou vide : meme lecture qu'avant (tableau vide)",
           { f <- classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = '<row r="1" hidden="1"><c r="A1" s="1"/></row>')), avant = '<x:cols><x:col min="1" max="1" hidden="1"/></x:cols>')
             r <- lu749(f); identical(dim(r$tab), c(0L, 0L)) && identical(r$int$erreurs, "Fichier vide ou illisible comme tableau.") })

  # Cellule a formule sans resultat enregistre (#764, regle R8 ; cas de test de
  # l'avis d'actuary, docs/revues/20261231-revue-version-4.0.0-3/
  # actuary-8-avis-seconde-seance.md, par. 1). formes764 : ecritures d'une
  # formule sans resultat ; f764, cellules nommees par leur reference.
  trap764 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw_trapeze.csv"))
  formes764 <- c('<c r="%s"><f>1+1</f></c>', '<c r="%s"><f>1+1</f><v/></c>', '<c r="%s"><f>1+1</f><v></v></c>', '<c r="%s" t="n"><f>1+1</f></c>',
                 '<c r="%s" t="str"><f>1+1</f></c>', '<c r="%s"><f t="shared" si="0"/></c>')
  f764 <- function(refs, forme = formes764[1L]) stats::setNames(sprintf(forme, refs), refs)
  formules764 <- function(f, k) leve749(f, sprintf(TEXTE_REFUS_FORMULES, k))
  verifier("xlsx (#764) : derniere annee d'une serie en formules sans resultat (sans <v>, <v/>, <v></v>, t=\"n\", t=\"str\" sans <v>, formule partagee) : refus, cellules citees, texte exact (avant : 7 annees lues pour 8, sans message, sauf <v></v>, refuse)",
           all(vapply(formes764, function(x) formules764(feuille749(s749, cel = f764(c("A9", "B9", "C9"), x)), "A9, B9, C9"), NA)) &&
             identical(sprintf(TEXTE_REFUS_FORMULES, "A9"), "Classeur refuse : cellule(s) a formule sans valeur calculee dans la feuille lue (A9). L'outil ne calcule pas les formules : il lirait ces cellules comme vides, et une annee pourrait manquer sans message. Ouvrir le classeur dans un tableur, verifier les valeurs calculees, l'enregistrer, puis le fournir de nouveau. Si le refus persiste, remplacer ces formules par leurs valeurs."))
  verifier("xlsx (#764) : formules sans resultat en derniere ligne d'un trapeze (i et montant), en derniere colonne du triangle 8 x 8 (en-tete et montant) : refus, cellules citees (avant : 7 x 6 et 8 x 7 lus)",
           identical(dim(trap764), c(8L, 7L)) && formules764(feuille749(trap764, cel = f764(c("A9", "B9"))), "A9, B9") &&
             formules764(feuille749(t749, cel = c(f764("I1", formes764[5L]), f764("I2"))), "I1, I2"))
  verifier("xlsx (#764) : formule sans resultat sous la diagonale, dans une colonne de notes non lue (cinq cellules citees puis le nombre des autres), sur une ligne de reserve, visible ou masquee (motif des formules, avant celui des lignes masquees) : refus",
           formules764(feuille749(t749, cel = f764("I9")), "I9") &&
             formules764(feuille749(note749, cel = f764(paste0("D", 2:9))), "D2, D3, D4, D5, D6 et 3 autre(s)") &&
             all(vapply(list(character(0), c("10" = 'hidden="1"')), function(a)
               formules764(feuille749(s749, a, sup = c("10" = paste(f764(c("A10", "B10")), collapse = ""))), "A10, B10"), NA)) &&
             formules764(feuille749(s749, c("9" = 'hidden="1"'), cel = f764("B9")), "B9"))
  verifier("xlsx (#764) : formule de resultat vide (t=\"str\", <v></v> ou <v/>), ligne masquee ou non ; formules a valeur enregistree, ou a chaine en ligne ; cellule stylee ou <v/> sans formule ; <f> dans un <extLst> : lus comme avant",
           all(vapply(c("<v></v>", "<v/>"), function(v) all(vapply(list(character(0), c("10" = 'hidden="1"')), function(a)
             identical(lu749(feuille749(s749, a, sup = c("10" = sprintf('<c r="A10" t="str"><f>A9</f>%s</c>', v))))$int, temoin749$s$int), NA)), NA)) &&
             pareil749(feuille749(s749, cel = c(A9 = '<c r="A9"><f>A8+1</f><v>8</v></c>', B9 = sprintf('<c r="B9"><f t="shared" si="0"/><v>%.17g</v></c>', s749$xt[8L]),
                                                C1 = '<c r="C1" t="str"><f>A1</f><v>yt</v></c>', B1 = '<c r="B1" t="inlineStr"><f>A1</f><is><t>xt</t></is></c>')), "s") &&
             all(vapply(c('<c r="D9" s="0"/>', '<c r="D9"><v/></c>', '<c r="D9" s="0"><extLst><ext uri="u"><f>A1</f></ext></extLst></c>'),
                        function(x) pareil749(feuille749(s749, sup = c("9" = x)), "s"), NA)) &&
             pareil749(feuille749(s749, cel = c(C9 = sprintf('<c r="C9"><v>%.17g</v><extLst><ext uri="u"><f>A1</f></ext></extLst></c>', s749$yt[8L]))), "s"))
  verifier("xlsx (#764) : ordre des refus : erreur de calcul (R7), contenu et type (t=\"s\" ou t=\"b\" sans <v>, formule comprise), formule sans resultat (t=\"b\" a <v></v> comprise), puis nombre",
           leve749(feuille749(s749, cel = c(f764("A9"), C9 = '<c r="C9" t="e"><f>1/0</f><v>#DIV/0!</v></c>')),
                   "Cellule(s) en erreur de calcul dans la feuille lue (C9 : #DIV/0!) : une cellule en erreur ne porte pas de donnee. Corriger ou effacer ces cellules, puis enregistrer de nouveau le classeur.") &&
             all(vapply(c("s", "b"), function(t) leve749(feuille749(s749, cel = c(f764("A9"), C9 = sprintf('<c r="C9" t="%s"><f>A1</f></c>', t))),
                                                         texte574r8c(sprintf('C9 : t="%s" sans <v>', t))), NA)) &&
             formules764(feuille749(s749, cel = c(A9 = '<c r="A9" t="b"><f>A1</f><v></v></c>', C9 = '<c r="C9"><v>0x10</v></c>')), "A9"))
  verifier("xlsx (#574, R3) : <x:c>, <v> dans l'<extLst> d'une cellule avant son <v> (avant : 9 lu par les deux chemins ; refus du segment), </v >, texte dans <is> hors de <t>, <is/>, \"<\" hors balise, texte dans <row> : refus R3, position citee",
           rb574(feuille575(ser574('<x:c r="B2"><x:v>11.5</x:v></x:c>'), NULL), texte574r3("balise <x:c>, apres la cellule A2")) &&
             rb574(feuille575(ser574('<c r="B2"><extLst><ext uri="u"><v>9</v></ext></extLst><v>11.5</v></c>'), NULL),
                   texte574seg("cellule B2 : balise <v>, dans le bloc des donnees")) &&
             rb574(feuille575(ser574('<c r="B2"><v>11.5</v ></c>'), NULL), texte574r3("balise </v>, dans la cellule B2")) &&
             rb574(feuille575(ser574(en487("B2", " <t>11.5</t>")), NULL), texte574r3("texte, dans la chaine en ligne de la cellule B2")) &&
             rb574(feuille575(ser574('<c r="B2" t="inlineStr"><is/></c>'), NULL), texte574r3("balise <is>, dans la cellule B2")) &&
             rb574(feuille575(ser574('<c r="B2"><v>1<2</v></c>'), NULL), texte574r3("caractere < hors d'une balise, dans la cellule B2")) &&
             rb574(feuille575(ser574(d2 = "x"), NULL), texte574r3("texte, apres la cellule C2")))
  # Regle du <t> d'une chaine en ligne (#594 ; specification amendee
  # d'actuary, docs/revues/20261118-a1-lecteur-interne/
  # specification-594-amendee.md ; decision du mainteneur du 18/11/2026,
  # A-1 a A-5 en (a), qui leve la decision D-S1-31 dans cette mesure
  # seulement) : formes exactes <t>, <t xml:space="preserve">, <t/> (blancs
  # admis avant "/>") et <t xml:space="preserve"/> admises, regle uniforme
  # (cellule, colonne, objet lu, argument entete) ; toute autre forme
  # refusee par R3. Jusqu'a #594 (D-S1-31, constat H1 de la validation du
  # .tex par actuary), tout <t> a attribut ou a blanc etait refuse :
  # openxlsx 4.2.5.2 en gardait l'attribut dans le texte lu (sonde
  # sondes/sonde_574_lot_f.R) ; openxlsx ne lit plus aucun classeur depuis
  # #604 (ADR 0020). Tests T1 a T14 de la specification : tests du seul
  # lecteur, a valeur attendue explicite (T6 et T8 retires ; T10 : batterie
  # de reproductibilite ; T11 et T15 : corpus naturel, plus haut).
  ent574f <- function(b1) ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", b1), en487("C1", "<t>yt</t>")))
  # Lecture d'une feuille forgee : data.frame, ou condition du refus
  lire594 <- function(xml, shared = NULL, entete = TRUE) {
    f <- feuille575(xml, shared); on.exit(unlink(f), add = TRUE)
    tryCatch(engine_lire_xlsx(f, entete = entete), error = function(e) e)
  }
  # Feuille donnee par ses lignes de cellules : I("...") nombre (<v>) ;
  # texte en chaine en ligne <is><t xml:space="preserve"> (mode "ligne") ou
  # en chaine partagee <si><t xml:space="preserve"> (mode "partagee") ;
  # brut594(l, p) contenu brut de <is> (mode "ligne") ou de <si> (mode
  # "partagee") ; NULL cellule absente. Rend list(xml, shared).
  brut594 <- function(ligne, partagee) structure(list(ligne = ligne, partagee = partagee), class = "brut594")
  feuille594 <- function(lignes, mode = c("ligne", "partagee")) {
    mode <- match.arg(mode); tab <- character(0)
    cel <- function(v, ref) {
      if (is.null(v)) return(NULL)
      if (inherits(v, "AsIs")) return(nb487(ref, v))
      if (mode == "ligne") return(en487(ref, if (inherits(v, "brut594")) v$ligne else sprintf('<t xml:space="preserve">%s</t>', v)))
      si <- sprintf("<si>%s</si>", if (inherits(v, "brut594")) v$partagee else sprintf('<t xml:space="preserve">%s</t>', v))
      k <- match(si, tab); if (is.na(k)) { tab <<- c(tab, si); k <- length(tab) }
      ps487(ref, k - 1L)
    }
    xml <- paste(vapply(seq_along(lignes), function(i)
      ligne487(i, unlist(lapply(seq_along(lignes[[i]]), function(k) cel(lignes[[i]][[k]], paste0(col487(k), i))))), ""), collapse = "")
    list(xml = xml, shared = if (length(tab)) paste(tab, collapse = ""))
  }
  # Lecture des deux variantes (chaine en ligne, chaine partagee)
  lp594 <- function(lignes, entete = TRUE)
    lapply(c(ligne = "ligne", partagee = "partagee"), function(m) do.call(lire594, c(feuille594(lignes, m), entete = entete)))
  # Series de donnees_ln.csv (t, xt, yt en nombres) et colonne note ; t et
  # xt : listes de cellules (I() nombre, sinon texte) ; fin : lignes ajoutees
  src594 <- lire_source_corpus("donnees_ln.csv")
  series594 <- function(note = as.list(rep("n", 8)), entete = c("t", "xt", "yt", "note"),
                        t = lapply(src594$t, I), xt = lapply(src594$xt, I), fin = NULL)
    c(list(as.list(entete)), lapply(1:8, function(i) list(t[[i]], xt[[i]], I(src594$yt[i]), note[[i]])), fin)
  # Triangle de triangle_mw.csv (cellules vides absentes) ; c13 : texte de
  # la cellule C2 (i = 1, j1), note : colonne note ajoutee
  tri594 <- function(c13 = NULL, note = NULL) {
    corps <- lapply(seq_len(nrow(tri_corpus)), function(i) {
      l <- lapply(unlist(tri_corpus[i, ], use.names = FALSE), function(v) if (nzchar(v)) I(v))
      if (i == 1L && !is.null(c13)) l[[3]] <- c13
      if (!is.null(note)) l <- c(l, note[i])
      l
    })
    c(list(as.list(c(names(tri_corpus), if (!is.null(note)) "note"))), corps)
  }
  xt594 <- function(v) { x <- lapply(src594$xt, I); x[[1]] <- v; x }
  bordee594 <- c(" debut blanc", "fin blanche ", " deux ", "sans", "\tt\t", "x ", " y", "z\n")
  vide594 <- brut594('<t xml:space="preserve"/>', '<t xml:space="preserve"/>')
  non_num594 <- "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 1)."
  # T5 (repris) : formes non exactes du par. 1 de la specification amendee
  # (dix ouvrantes et la forme vide a blanc), plus deux formes de meme
  # nature (saut de ligne pour separateur, blanc avant "="), en valeur (B2)
  # et en en-tete (B1) : refus R3, texte de TEXTE_REFUS_R3 repris (A-3 (a)).
  formes594 <- c('<t >', '<t\t>', '<t  xml:space="preserve">', '<t xml:space="preserve" >',
                 "<t xml:space='preserve'>", '<t xml:space="default">', '<t xml:space="PRESERVE">',
                 '<t space="preserve">', '<t x:space="preserve">', '<t xml:space="preserve" a="1">',
                 '<t\nxml:space="preserve">', '<t xml:space ="preserve">')
  verifier("xlsx (#594, T5) : <t> d'une chaine en ligne sous une forme non exacte (<t >, <t\\t>, deux espaces, blanc avant \">\", apostrophes, xml:space=\"default\" ou \"PRESERVE\", space=, x:space=, attribut en plus, saut de ligne pour separateur, blanc avant \"=\", forme vide <t xml:space=\"preserve\" />), en valeur (B2) et en en-tete (B1) : refus R3 \"balise <t>, dans la chaine en ligne de la cellule ...\", classe usp_refus_lecture, texte de TEXTE_REFUS_R3 repris (A-3 (a))",
           identical(texte574r3("%s"), TEXTE_REFUS_R3) &&
             all(vapply(c(paste0(formes594, "11.5</t>"), '<t xml:space="preserve" />'), function(t) {
               e <- lire594(ser574(en487("B2", t)))
               inherits(e, "usp_refus_lecture") && identical(conditionMessage(e), texte574r3("balise <t>, dans la chaine en ligne de la cellule B2"))
             }, NA)) &&
             all(vapply(c(paste0(formes594, "xt</t>"), '<t xml:space="preserve" />'), function(t) {
               e <- lire594(paste0(ent574f(t), ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))))
               inherits(e, "usp_refus_lecture") && identical(conditionMessage(e), texte574r3("balise <t>, dans la chaine en ligne de la cellule B1"))
             }, NA)))
  # T9 (repris, modifie) : temoins admis de D-S1-31, completes des formes
  # exactes admises par #594 (auparavant refusees : <t xml:space="preserve">
  # en valeur et en en-tete, <t xml:space="preserve"/>) ; signature
  # d'engine_lire_xlsx() inchangee (aucun argument nouveau, app.R non
  # touche : par. 9 de la specification amendee, T8 retire).
  verifier("xlsx (#594, T9) : temoins admis, lus (xt = 11.5, en-tete xt) : <is><t>11.5</t></is> et <is><t xml:space=\"preserve\">11.5</t></is> en B2, <is><t/></is>, <is><t /></is> et <is><t xml:space=\"preserve\"/></is> hors du tableau, <t xml:space=\"preserve\">xt</t> en en-tete (B1), chaine partagee <si><t xml:space=\"preserve\"> en valeur (B2) et en en-tete (B1) ; formals(engine_lire_xlsx) inchange (chemin, entete = TRUE)",
           local({ ok574f <- function(d) is.data.frame(d) && identical(names(d)[1:3], c("t", "xt", "yt")) && identical(as.numeric(d$xt), 11.5)
             ok574f(lire594(ser574(en487("B2", "<t>11.5</t>")))) &&
               ok574f(lire594(ser574(en487("B2", '<t xml:space="preserve">11.5</t>')))) &&
               ok574f(lire594(ser574(d2 = en487("D2", "<t/>")))) &&
               ok574f(lire594(ser574(d2 = en487("D2", "<t />")))) &&
               ok574f(lire594(ser574(d2 = en487("D2", '<t xml:space="preserve"/>')))) &&
               ok574f(lire594(paste0(ent574f('<t xml:space="preserve">xt</t>'), ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))))) &&
               ok574f(lire594(ser574(ps487("B2", 0)), '<si><t xml:space="preserve">11.5</t></si>')) &&
               ok574f(lire594(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), ps487("B1", 0), en487("C1", "<t>yt</t>"))),
                                     ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))),
                              '<si><t xml:space="preserve">xt</t></si>')) &&
               identical(formals(engine_lire_xlsx), as.pairlist(alist(chemin = , entete = TRUE))) }))
  verifier("xlsx (#594, T1) : note bordee de blancs en chaine en ligne <t xml:space=\"preserve\">, series (t, xt, yt, note) et triangle (i, j0 a j7, note), entete = TRUE et FALSE : lue, data.frame identical() a la variante en chaine partagee <si><t xml:space=\"preserve\"> ; note lue avec ses blancs ; series : sortie d'engine_lire_donnees_csv() identical() a celle de donnees_ln.csv ; triangle : sortie d'engine_lire_triangle() identical() a celle de la source a note sans blancs",
           {
             s1 <- lp594(series594(note = as.list(bordee594))); s0 <- lp594(series594(note = as.list(bordee594)), entete = FALSE)
             notes_tri <- paste0(" note", 1:8, " ")
             r1 <- lp594(tri594(note = notes_tri)); r0 <- lp594(tri594(note = notes_tri), entete = FALSE)
             all(vapply(list(s1, s0, r1, r0), function(p) is.data.frame(p$ligne) && identical(p$ligne, p$partagee), NA)) &&
               identical(s1$ligne$note, bordee594) && identical(engine_lire_donnees_csv(s1$ligne), sources_corpus$series) &&
               identical(dim(s0$ligne), c(9L, 4L)) && identical(s0$ligne[[4]], c("note", bordee594)) &&
               identical(r1$ligne$note, notes_tri) && identical(engine_lire_triangle(r1$ligne), sources_corpus$triangle_note) &&
               identical(dim(r0$ligne), c(9L, 10L)) && identical(r0$ligne[[10]], c("note", notes_tri))
           })
  verifier("xlsx (#594, T2) : en-tetes \"xt \", puis \" t \" et \"yt\\t\", en chaine en ligne <t xml:space=\"preserve\"> : lus t, xt, yt (blancs de bord retires, .xlsx_blancs_entete()), data.frame identical() a la variante en chaine partagee, sortie d'engine_lire_donnees_csv() identical() a celle de donnees_ln.csv (avant : refus R3, D-S1-31)",
           all(vapply(list(c("t", "xt ", "yt", "note"), c(" t ", "xt", "yt\t", "note")), function(en) {
             p <- lp594(series594(entete = en))
             is.data.frame(p$ligne) && identical(p$ligne, p$partagee) && identical(names(p$ligne), c("t", "xt", "yt", "note")) &&
               identical(engine_lire_donnees_csv(p$ligne), sources_corpus$series) }, NA)))
  verifier("xlsx (#594, T3) : \" 104.2 \" et \"104.2\\n\" en xt, \" 1 \" en t, en chaine en ligne <t xml:space=\"preserve\"> : lus tels quels, puis 104.2 et 1 en aval, sortie d'engine_lire_donnees_csv() identical() a celle de donnees_ln.csv ; \"<U+00A0>104.2\" (espace insecable, qui n'est pas un blanc retire) refuse en aval \"... non numeriques (colonne xt : ligne(s) de donnees 1)\" ; data.frame et sortie identical() a la variante en chaine partagee (avant : refus R3, D-S1-31)",
           {
             t1 <- lapply(src594$t, I); t1[[1]] <- " 1 "
             pa <- lp594(series594(xt = xt594(" 104.2 "))); pb <- lp594(series594(xt = xt594("104.2\n"))); pc <- lp594(series594(t = t1))
             pn <- lp594(series594(xt = xt594(paste0(intToUtf8(160L), "104.2"))))
             an <- engine_lire_donnees_csv(pn$ligne)
             all(vapply(list(pa, pb, pc, pn), function(p) is.data.frame(p$ligne) && identical(p$ligne, p$partagee) &&
                          identical(engine_lire_donnees_csv(p$ligne), engine_lire_donnees_csv(p$partagee)), NA)) &&
               identical(pa$ligne$xt[1], " 104.2 ") && identical(pb$ligne$xt[1], "104.2\n") && identical(pc$ligne$t[1], " 1 ") &&
               all(vapply(list(pa, pb, pc), function(p) identical(engine_lire_donnees_csv(p$ligne), sources_corpus$series), NA)) &&
               identical(engine_lire_donnees_csv(pa$ligne)$xt[1], 104.2) &&
               !an$ok && identical(an$erreurs, non_num594)
           })
  verifier("xlsx (#594, T4) : textes \" \", \"\\t\", \"\" et forme vide <t xml:space=\"preserve\"/> en chaine en ligne, admis : en note, lus \" \", \"\\t\", \"\", \"\" (forme vide lue comme <t/> et <t xml:space=\"preserve\"></t>), sortie d'engine_lire_donnees_csv() identical() a celle de donnees_ln.csv ; \" \" en xt : refus en aval \"... non numeriques (colonne xt : ligne(s) de donnees 1)\" ; en-tete de note \" \" : colonne nommee V4 ; ligne 1 de \" \", \"\\t\", \"\" et forme vide : refus MOTIF_LIGNE1_VIDE (classe usp_refus_lecture) ; chaque fois identical() a la variante en chaine partagee (avant : refus R3, D-S1-31)",
           {
             pn <- lp594(series594(note = c(list(" ", "\t", "", vide594), as.list(rep("n", 4)))))
             vt <- function(t) lire594(ser574(d2 = en487("D2", t)))
             px <- lp594(series594(xt = xt594(" ")))
             pe <- lp594(series594(entete = c("t", "xt", "yt", " ")))
             pl <- lp594(c(list(list(" ", "\t", "", vide594)), lapply(2:4, function(i) list(I(i), I(i + 1), I(i + 2)))))
             ax <- engine_lire_donnees_csv(px$ligne)
             all(vapply(list(pn, px, pe), function(p) is.data.frame(p$ligne) && identical(p$ligne, p$partagee) &&
                          identical(engine_lire_donnees_csv(p$ligne), engine_lire_donnees_csv(p$partagee)), NA)) &&
               identical(pn$ligne$note, c(" ", "\t", "", "", "n", "n", "n", "n")) &&
               identical(engine_lire_donnees_csv(pn$ligne), sources_corpus$series) &&
               identical(vt('<t xml:space="preserve"/>'), vt("<t/>")) && identical(vt('<t xml:space="preserve"/>'), vt('<t xml:space="preserve"></t>')) &&
               identical(vt('<t xml:space="preserve"/>')$V4, "") &&
               !ax$ok && identical(ax$erreurs, non_num594) &&
               identical(names(pe$ligne), c("t", "xt", "yt", "V4")) && identical(engine_lire_donnees_csv(pe$ligne), sources_corpus$series) &&
               all(vapply(pl, function(e) inherits(e, "usp_refus_lecture") && identical(conditionMessage(e), MOTIF_LIGNE1_VIDE), NA))
           })
  verifier("xlsx (#594, T7) : ligne finale qui ne porte qu'une note en chaine en ligne <t xml:space=\"preserve\"> : note \" \" : neuf lignes lues, la neuvieme ecartee comme vide, ok = TRUE, n = 8, sans avertissement, sortie identical() a celle de donnees_ln.csv ; note \" fin \" : refus en aval \"... non numeriques (colonne xt : ligne(s) de donnees 9 ; colonne yt : ...)\" et \"Colonne t incomplete ou non numerique (ligne(s) de donnees 9) ...\" ; data.frame et sortie identical() a la variante en chaine partagee",
           {
             pb <- lp594(series594(fin = list(list(NULL, NULL, NULL, " "))))
             pf <- lp594(series594(fin = list(list(NULL, NULL, NULL, " fin "))))
             ab <- engine_lire_donnees_csv(pb$ligne); af <- engine_lire_donnees_csv(pf$ligne)
             all(vapply(list(pb, pf), function(p) is.data.frame(p$ligne) && identical(p$ligne, p$partagee) &&
                          identical(engine_lire_donnees_csv(p$ligne), engine_lire_donnees_csv(p$partagee)), NA)) &&
               identical(dim(pb$ligne), c(9L, 4L)) && identical(pb$ligne$note[9], " ") &&
               identical(ab, sources_corpus$series) && isTRUE(ab$ok) && identical(ab$n, 8L) && !length(ab$avertissements_lecture) &&
               !af$ok && identical(af$erreurs, c("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 9 ; colonne yt : ligne(s) de donnees 9).",
                                                 "Colonne t incomplete ou non numerique (ligne(s) de donnees 9) : chaque ligne doit porter son annee."))
           })
  verifier("xlsx (#594, T12, critere C1) : uniformite avec la chaine partagee, par paires en ligne <t xml:space=\"preserve\"> / partagee <si><t xml:space=\"preserve\"> : en-tete \"xt \", valeur \" 104.2 \", note bordee, notes de seuls blancs, forme vide (<t xml:space=\"preserve\"/> / <si><t xml:space=\"preserve\"/></si>) : retour d'engine_lire_xlsx() et sortie d'engine_lire_donnees_csv() identical()",
           all(vapply(list(series594(entete = c("t", "xt ", "yt", "note")), series594(xt = xt594(" 104.2 ")),
                           series594(note = as.list(bordee594)), series594(note = c(list(" ", "\t", "   ", ""), as.list(rep("n", 4)))),
                           series594(note = c(list(vide594), as.list(rep("n", 7))))), function(g) {
             p <- lp594(g)
             is.data.frame(p$ligne) && identical(p$ligne, p$partagee) &&
               identical(engine_lire_donnees_csv(p$ligne), engine_lire_donnees_csv(p$partagee)) }, NA)))
  texte594e <- function(pos) sprintf("Classeur illisible : la partie xl/worksheets/sheet1.xml du classeur porte un caractere ordinaire ou un blanc ecrit sous forme de reference numerique (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur ou un en-tete pourrait etre mal lu). Enregistrer de nouveau le classeur depuis un tableur ; si le refus persiste (retour chariot, &#13;), effacer et ressaisir le texte de la cellule.", pos)
  verifier("xlsx (#594, T13) : references numeriques dans le texte d'un <t xml:space=\"preserve\"> en chaine en ligne (D2) : &#32; et &#13; refuses (complement de R8, D-S1-18 et D-S1-23 : \"D2 : &#32;\", \"D2 : &#13;\", classe usp_refus_lecture) ; &#233;, &amp; et, depuis #721, &#9; admis et decodes (\" f\\u00e9n \", \" a&b \", \" a\\tb \")",
           {
             note <- function(t) lire594(ser574(d2 = en487("D2", sprintf('<t xml:space="preserve">%s</t>', t))))
             r32 <- note(" a&#32;b "); r13 <- note(" a&#13;b ")
             inherits(r32, "usp_refus_lecture") && identical(conditionMessage(r32), texte594e("D2 : &#32;")) &&
               inherits(r13, "usp_refus_lecture") && identical(conditionMessage(r13), texte594e("D2 : &#13;")) && identical(note(" a&#9;b ")$V4, " a\tb ") &&
               identical(note(" f&#233;n ")$V4, " f\u00e9n ") && identical(note(" a&amp;b ")$V4, " a&b ")
           })
  verifier("xlsx (#594, T14) : triangle, \" 962.71 \" en C2 (i = 1, j1) en chaine en ligne <t xml:space=\"preserve\"> : lu tel quel, puis 962.71 en aval, triangle et sortie d'engine_lire_triangle() identical() a ceux de la variante en chaine partagee et de triangle_mw.csv ; colonne note bordee de blancs : sortie d'engine_lire_triangle() identical() a celle du temoin a note sans blancs (refus en aval \"Cellule(s) non numerique(s) en (i = 0, j = 8), ...\")",
           {
             pc <- lp594(tri594(c13 = " 962.71 "))
             pn <- lp594(tri594(note = paste0(" note", 1:8, " "))); tn <- lp594(tri594(note = paste0("note", 1:8)))
             ac <- engine_lire_triangle(pc$ligne); an <- engine_lire_triangle(pn$ligne)
             is.data.frame(pc$ligne) && identical(pc$ligne, pc$partagee) && identical(pc$ligne$j1[1], " 962.71 ") &&
               identical(ac, engine_lire_triangle(pc$partagee)) && identical(ac, sources_corpus$triangle) &&
               identical(ac$triangle[1, 2], 962.71) &&
               identical(an, engine_lire_triangle(tn$ligne)) && identical(an, engine_lire_triangle(pn$partagee)) && !an$ok &&
               identical(an$erreurs, "Cellule(s) non numerique(s) en (i = 0, j = 8), (i = 1, j = 8), (i = 2, j = 8), (i = 3, j = 8), (i = 4, j = 8) et 3 autre(s) (i : annee d'accident, j : annee de developpement).")
           })
  # Segment de cellule lu par openxlsx (de "<c " a "<c " suivant ou a la fin
  # de la feuille) : " t=", "</v>" et "</t></is>" hors de la cellule.
  verifier("xlsx (#574, R3, segment) : attribut t=\"s\" de la ligne 3 apres C2 = 0 sans t (avant : C2 lue 11.5 par openxlsx, 0 en interne, ok = TRUE), <v> et <is><t> d'un element place apres </sheetData> rattaches a la derniere cellule sans valeur, en-tete de page \"&amp;CMontant t=1\" apres la derniere cellule (avant : lu juste par les deux chemins ; refus accepte, decision D-S1-10, a) : refus du segment",
           rb574(feuille575(paste0(ent574, ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 0))),
                                   '<row r="3" t="s">', nb487("A3", 2), nb487("B3", 12), nb487("C3", 3), "</row>"), "<si><t>11.5</t></si>"),
                 texte574seg("cellule C2 : suite \" t=\", dans le bloc des donnees")) &&
             rb574(retoucher574(feuille575(ser574(d2 = '<c r="D2" s="1"/>'), NULL), fe574, "</sheetData>",
                                charToRaw('</sheetData><foo xmlns="urn:x"><v>9</v></foo>')), texte574seg("cellule D2 : balise </v>, apres le bloc des donnees")) &&
             rb574(retoucher574(feuille575(ser574(d2 = '<c r="D2" s="1"/>'), NULL), fe574, "</sheetData>",
                                charToRaw('</sheetData><foo xmlns="urn:x"><is><t>9</t></is></foo>')), texte574seg("cellule D2 : suite </t></is>, apres le bloc des donnees")) &&
             rb574(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>",
                                charToRaw('</sheetData><headerFooter><oddHeader>&amp;CMontant t=1</oddHeader></headerFooter>')),
                   texte574seg("cellule C2 : suite \" t=\", apres le bloc des donnees")))
  # Regle R6b (decision D-S1-11) : cellules dans l'ordre de lecture, avec
  # ou sans valeur, sur toute la feuille ; un doublon garde le refus R6.
  verifier("xlsx (#574, R6b) : en-tete A1 t, C1 yt, B1 xt (avant : xt et yt permutes par openxlsx, sigma_USP 0.1764544949 au lieu de 0.1114524114, ok = TRUE), lignes de donnees permutees (avant : lues juste), cellule sans valeur intercalee (C2 vide avant B2), A1 apres XFD1, six fautes (cinq citees) : refus R6b ; doublon : refus R6",
           rb574(feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("C1", "<t>yt</t>"), en487("B1", "<t>xt</t>"))),
                                   ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))), NULL), texte574r6b("B1 apres C1")) &&
             rb574(feuille575(paste0(ent574, ligne487(3, c(nb487("A3", 2), nb487("B3", 12), nb487("C3", 3))),
                                     ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))), NULL), texte574r6b("A2 apres C3")) &&
             rb574(feuille575(paste0(ent574, ligne487(2, c(nb487("A2", 1), '<c r="C2" s="1"/>', nb487("B2", 11.5)))), NULL),
                   texte574r6b("B2 apres C2")) &&
             rb574(feuille575(paste0('<row r="1"><c r="XFD1" s="1"/></row>', ent574, ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2)))), NULL),
                   texte574r6b("A1 apres XFD1")) &&
             rb574(feuille575(paste0(ent574, ligne487(2, rev(c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2), nb487("D2", 3), nb487("E2", 4), nb487("F2", 5), nb487("G2", 6))))), NULL),
                   texte574r6b("F2 apres G2, E2 apres F2, D2 apres E2, C2 apres D2, B2 apres C2 et 1 autre(s)")) &&
             rb574(feuille575(paste0(ent574, ligne487(2, c(nb487("B2", 11.5), nb487("A2", 1), nb487("B2", 9)))), NULL), texte574r6("B2")))
  verifier("xlsx (#574, R6b) : 10^5 cellules en ordre inverse : refus R6b en moins de 10 s, controle seul, cinq positions citees puis \"et 99994 autre(s)\" (seules les cinq premieres sont citees ; citer les 10^6 positions d'une feuille inversee prenait 142 s)",
           local({ r6b <- rev(paste0(rep(LETTERS[1:10], 1e4), rep(seq_len(1e4), each = 10)))
                   t0 <- proc.time()[["elapsed"]]
                   m6b <- tryCatch(.xlsx_controler_ordre(list(ref = r6b)), error = function(e) conditionMessage(e))
                   proc.time()[["elapsed"]] - t0 < 10 &&
                     identical(m6b, texte574r6b("I10000 apres J10000, H10000 apres I10000, G10000 apres H10000, F10000 apres G10000, E10000 apres F10000 et 99994 autre(s)")) }))
  # Feuille sans aucune balise (partie vide ou "abc") : refus R3 "balise
  # <sheetData> absente" (constat de l'audit leger : erreur R brute
  # "invalid substring arguments" avant la reprise ; avant le lot B :
  # data.frame() en interne, NULL par openxlsx, refus en aval).
  remplacer574 <- function(f, contenu) {
    x <- tempfile("v574_"); on.exit(unlink(x, recursive = TRUE))
    utils::unzip(f, exdir = x); p <- file.path(x, fe574); unlink(p); writeBin(charToRaw(contenu), p)
    unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE)
    utils::zip(f, c("[Content_Types].xml", "_rels", "xl"), flags = "-r9Xq")
    f
  }
  verifier("xlsx (#574, R3) : feuille de 0 octet, feuille \"abc\" sans balise : refus R3 \"balise <sheetData> absente\", aucune erreur R brute",
           rb574(remplacer574(feuille575(ser574(), NULL), ""), texte574r3("balise <sheetData> absente")) &&
             rb574(remplacer574(feuille575(ser574(), NULL), "abc"), texte574r3("balise <sheetData> absente")))
  verifier("xlsx (#574, R5) : cellule sans valeur en XFE10, cellule en A1048577 : refus R5 (avant : lues, 16 385 colonnes vides en interne pour XFE10)",
           rb574(feuille575(paste0(ser574(), ligne487(10, '<c r="XFE10" s="1"/>')), NULL), texte574r5("XFE10")) &&
             rb574(feuille575(paste0(ser574(), ligne487(1048577, '<c r="A1048577" s="1"/>')), NULL), texte574r5("A1048577")))
  verifier("xlsx (#574, R11, seuil 10^6, decision D-S1-5) : valeur en J100000 (10^6 cellules) lue (99999 x 10) ; en K100000 (1,1 x 10^6) : refus R11",
           tous487(chemins483(feuille575(paste0(ser574(), ligne487(100000, nb487("J100000", 1))), NULL), lire487),
                   function(d) is.data.frame(d) && identical(dim(d), c(99999L, 10L))) &&
             rb574(feuille575(paste0(ser574(), ligne487(100000, nb487("K100000", 1))), NULL), texte574r11(100000L, "K", "K100000")))
  verifier("xlsx (#574, lecteur interne dimensionne sur les cellules a valeur) : cellules mises en forme sans valeur en Z2 et en ligne 40 : memes noms et memes dimensions (t, xt, yt ; 1 ligne)",
           tous487(chemins483(feuille575(paste0(ser574(d2 = '<c r="Z2" s="1"/>'), ligne487(40, '<c r="A40" s="1"/>')), NULL), lire487),
                   function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt")) && identical(dim(d), c(1L, 3L))))
  verifier("xlsx (#574 forme 4, variante en ligne, R3) : chaine en ligne portant 64 000 balises <x:rPh> non fermees : refus R3 \"balise <x:rPh>\" en moins de 10 s, controle seul (cout lineaire ; avant : 3,57 s en interne des n = 4000, cout quadratique, rejeu S1)",
           local({ x4 <- paste0('<worksheet><sheetData><row r="1"><c r="A1" t="inlineStr"><is><t>11</t>', strrep('<x:rPh sb="0" eb="1">', 64000),
                                '</is></c></row></sheetData></worksheet>')
                   t0 <- proc.time()[["elapsed"]]
                   m4 <- tryCatch(.xlsx_controler_structure(x4), error = function(e) conditionMessage(e))
                   proc.time()[["elapsed"]] - t0 < 10 && identical(m4, texte574r3("balise <x:rPh>, dans la chaine en ligne de la cellule A1")) }))
  verifier("xlsx (#574, R3 a R6, R6b, R11) : temoins de forme XML legale lus (xt = 11.5) : attributs de ligne (spans, s, customFormat, x14ac:dyDescent), attributs s, t, cm, vm, ph de cellule, formule partagee <f t=\"shared\">, <v xml:space=\"preserve\">, <v > (avant : NA en interne, 11.5 par openxlsx), <extLst> de ligne au contenu prefixe, saut de ligne avant \">\", contenu apres </sheetData>, cellule sans valeur en XFD1 puis A2 (ordre de lecture)",
           local({ lit574b <- function(f) chemins483(f, lire487)
             ok574b <- function(r) tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5))
             ok574b(lit574b(feuille575(sub('<row r="1">', '<row r="1" spans="1:3" s="2" customFormat="1" x14ac:dyDescent="0.25">',
                                           ser574('<c r="B2" s="1" t="n" cm="1" vm="1" ph="true"><f t="shared" ref="B2:B3" si="0">1+1</f><v xml:space="preserve">11.5</v></c>'),
                                           fixed = TRUE), NULL))) &&
               ok574b(lit574b(feuille575(ser574('<c r="B2"><v >11.5</v></c>'), NULL))) &&
               ok574b(lit574b(feuille575(sub("</row>", '<c r="XFD1" s="1"/></row>', ser574(), fixed = TRUE), NULL))) &&
               ok574b(lit574b(feuille575(sub("</row>$", '<extLst><ext uri="{x}" xmlns:x14="urn:x14"><x14:a b="1"><x14:v>9</x14:v></x14:a></ext></extLst></row>',
                                             ser574(), perl = TRUE), NULL))) &&
               ok574b(lit574b(feuille575(ser574('<c r="B2"\n><v>11.5</v></c>'), NULL))) &&
               ok574b(lit574b(retoucher574(feuille575(ser574(), NULL), fe574, "</sheetData>",
                                           charToRaw('</sheetData><mergeCells count="1"><mergeCell ref="E1:F1"/></mergeCells><conditionalFormatting sqref="B2"><cfRule type="expression" priority="1"><formula>B2&gt;0</formula></cfRule></conditionalFormatting>')))) }))
  # --- #574, lot C (regles R7 et R8 du contrat ferme), dans le processus
  # (aucune erreur R brute ni arret mesure avant sur ces formes ; sonde
  # docs/revues/20261115-s1-rejeu/sondes/sonde_574_lot_c.R, 185a3e7,
  # openxlsx 4.2.5.2) : meme refus. Avant : t="d" lu 2020
  # par openxlsx (sigma_USP 0.8040317900) ; t="x", t="S" lus en nombre par
  # les deux chemins ; t="e" lu "#N/A" en interne, NA par openxlsx ; t="e"
  # en colonne non utilisee : lu, sigma_USP rendu (decision D-S1-2) ;
  # <v>0x10</v> lu 16, <v>1&#48;4.2</v>, <v>1&lt;2</v>, <v>1>2</v>, <v>1e</v>
  # lus 1, <v>104,2</v> lu 104 par openxlsx (ok = TRUE) ; <v></v> sans t lu 0
  # par openxlsx, "" en interne ; t="b" <v>2</v> et <v> 1</v> lus 2 et 1 en
  # interne (ok = TRUE) ; t="s" sans <v> (ou <v/>) lu 11.5 par openxlsx
  # (sigma_USP 0.2005042338) ; <is> sans t="inlineStr" lu 11.5.
  texte574r7x <- function(pos) sprintf("Classeur illisible : cellule de type non prevu par le format (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r7d <- function(pos) sprintf("Classeur illisible : cellule date au format ISO 8601 (attribut t=\"d\") dans la feuille lue (%s) ; l'outil ne lit pas cette forme de facon sure (une date pourrait etre lue comme un nombre). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r7e <- function(pos) sprintf("Cellule(s) en erreur de calcul dans la feuille lue (%s) : une cellule en erreur ne porte pas de donnee. Corriger ou effacer ces cellules, puis enregistrer de nouveau le classeur.", pos)
  texte574r8n <- function(pos) sprintf("Classeur illisible : cellule nombre dont la valeur n'est pas ecrite comme un nombre decimal (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  texte574r8b <- function(pos) sprintf("Classeur illisible : cellule booleenne de valeur autre que 0 ou 1 (%s) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur.", pos)
  sh574c <- "<si><t>x</t></si><si><t>11.5</t></si>"
  # cellule B2 de la serie, table sh574c si la cellule est t="s"
  b2_574c <- function(x, d2 = NULL) feuille575(ser574(x, d2), if (grepl('t="s"', paste(x, d2), fixed = TRUE)) sh574c)
  verifier("xlsx (#574, R7) : t=\"x\", t=\"S\", t=\"N\", t=\"Str\" (casse comparee exactement) : refus R7 \"B2 : t=\"x\"\" ; t=\"d\" : refus R7 date, valeur citee ; t=\"e\" dans le corps (#N/A), avec vm (#VALUE!), sans valeur (reference seule), en colonne non utilisee (D2, #DIV/0!) : refus R7 erreur de calcul (decision D-S1-2)",
           rb574(b2_574c('<c r="B2" t="x"><v>5</v></c>'), texte574r7x("B2 : t=\"x\"")) &&
             rb574(b2_574c('<c r="B2" t="S"><v>1</v></c>'), texte574r7x("B2 : t=\"S\"")) &&
             rb574(b2_574c('<c r="B2" t="N"><v>11.5</v></c>'), texte574r7x("B2 : t=\"N\"")) &&
             rb574(b2_574c('<c r="B2" t="Str"><v>11.5</v></c>'), texte574r7x("B2 : t=\"Str\"")) &&
             rb574(b2_574c('<c r="B2" t="d"><v>2020-01-01T00:00:00</v></c>'), texte574r7d("B2 : 2020-01-01T00:00:00")) &&
             rb574(b2_574c('<c r="B2" t="e"><v>#N/A</v></c>'), texte574r7e("B2 : #N/A")) &&
             rb574(b2_574c('<c r="B2" t="e" vm="1"><v>#VALUE!</v></c>'), texte574r7e("B2 : #VALUE!")) &&
             rb574(b2_574c('<c r="B2" t="e"/>'), texte574r7e("B2")) &&
             rb574(b2_574c(nb487("B2", 11.5), '<c r="D2" t="e"><v>#DIV/0!</v></c>'), texte574r7e("D2 : #DIV/0!")))
  verifier("xlsx (#574, R7) : ordre des refus (type inconnu avant t=\"d\", t=\"d\" avant t=\"e\") ; six cellules en erreur : cinq citees puis \"et 1 autre(s)\" ; valeur de plus de 20 caracteres tronquee",
           rb574(b2_574c('<c r="B2" t="e"><v>#N/A</v></c>', '<c r="D2" t="x"><v>1</v></c>'), texte574r7x("D2 : t=\"x\"")) &&
             rb574(b2_574c('<c r="B2" t="e"><v>#N/A</v></c>', '<c r="D2" t="d"><v>2020</v></c>'), texte574r7d("D2 : 2020")) &&
             rb574(b2_574c('<c r="B2" t="e"><v>#N/A</v></c>', paste(sprintf('<c r="%s2" t="e"><v>#REF!</v></c>', LETTERS[4:8]), collapse = "")),
                   texte574r7e("B2 : #N/A, D2 : #REF!, E2 : #REF!, F2 : #REF!, G2 : #REF! et 1 autre(s)")) &&
             rb574(b2_574c(sprintf('<c r="B2" t="e"><v>%s</v></c>', strrep("#", 25))), texte574r7e(paste0("B2 : ", strrep("#", 20), "..."))))
  verifier("xlsx (#574, R8, nombre) : 0x10, &#49;5, 1&#48;4.2, 1&lt;2, 1>2, INF, NaN, <v></v> sans t et t=\"n\" (\"valeur vide\"), \".\", 1e, chiffres pleine chasse, 104,2, 104 .2 : refus R8 nombre, valeur citee telle qu'ecrite",
           all(mapply(function(v, cite) rb574(b2_574c(sprintf('<c r="B2"><v>%s</v></c>', v)), texte574r8n(paste0("B2 : ", cite))),
                      c("0x10", "&#49;5", "1&#48;4.2", "1&lt;2", "1>2", "INF", "NaN", "", ".", "1e", "１１.5", "104,2", "104 .2"),
                      c("0x10", "&#49;5", "1&#48;4.2", "1&lt;2", "1>2", "INF", "NaN", "valeur vide", ".", "1e", "１１.5", "104,2", "104 .2"))) &&
             rb574(b2_574c('<c r="B2" t="n"><v></v></c>'), texte574r8n("B2 : valeur vide")))
  verifier("xlsx (#574, R8, booleen) : t=\"b\" <v>2</v> (avant : 2 en interne, ok = TRUE), <v>true</v>, <v> 1</v> (avant : 1 en interne, ok = TRUE), <v></v> : refus R8 booleen",
           rb574(b2_574c('<c r="B2" t="b"><v>2</v></c>'), texte574r8b("B2 : 2")) &&
             rb574(b2_574c('<c r="B2" t="b"><v>true</v></c>'), texte574r8b("B2 : true")) &&
             rb574(b2_574c('<c r="B2" t="b"><v> 1</v></c>'), texte574r8b("B2 :  1")) &&
             rb574(b2_574c('<c r="B2" t="b"><v></v></c>'), texte574r8b("B2 : valeur vide")))
  verifier("xlsx (#574, R8, contenu et type) : t=\"s\" ou t=\"b\" sans <v>, avec <v/>, avec <f> sans <v> (amendement Q5) ; t=\"s\" d'indice \" 1\", \"1\\n\", 1.0, +1, 1e0, <v></v> ; <is> sans t, t=\"n\" ou t=\"str\" avec <is> ; t=\"inlineStr\" avec <v> : refus R8 contenu et type, avant le refus nombre",
           rb574(b2_574c('<c r="B2" t="s"/>'), texte574r8c("B2 : t=\"s\" sans <v>")) &&
             rb574(b2_574c('<c r="B2" t="s"><v/></c>'), texte574r8c("B2 : t=\"s\" sans <v>")) &&
             rb574(b2_574c('<c r="B2" t="s"><f>A1</f></c>'), texte574r8c("B2 : t=\"s\" sans <v>")) &&
             rb574(b2_574c('<c r="B2" t="b"/>'), texte574r8c("B2 : t=\"b\" sans <v>")) &&
             rb574(b2_574c('<c r="B2" t="b"><v/></c>'), texte574r8c("B2 : t=\"b\" sans <v>")) &&
             rb574(b2_574c('<c r="B2" t="b"><f>TRUE()</f></c>'), texte574r8c("B2 : t=\"b\" sans <v>")) &&
             all(vapply(c(" 1", "1\n", "1.0", "+1", "1e0", ""), function(v)
               rb574(b2_574c(sprintf('<c r="B2" t="s"><v>%s</v></c>', v)), texte574r8c("B2 : indice de chaine non entier")), logical(1))) &&
             rb574(b2_574c('<c r="B2"><is><t>11.5</t></is></c>'), texte574r8c("B2 : <is> sans t=\"inlineStr\"")) &&
             rb574(b2_574c('<c r="B2" t="n"><is><t>11.5</t></is></c>'), texte574r8c("B2 : t=\"n\" avec <is>")) &&
             rb574(b2_574c('<c r="B2" t="str"><is><t>11.5</t></is></c>'), texte574r8c("B2 : t=\"str\" avec <is>")) &&
             rb574(b2_574c('<c r="B2" t="inlineStr"><v>11.5</v><is><t>11.5</t></is></c>'), texte574r8c("B2 : t=\"inlineStr\" avec <v>")) &&
             rb574(b2_574c('<c r="B2" t="inlineStr"><v>11.5</v></c>'), texte574r8c("B2 : t=\"inlineStr\" avec <v>")) &&
             rb574(b2_574c('<c r="B2" t="s"/>', '<c r="D2"><v>0x10</v></c>'), texte574r8c("B2 : t=\"s\" sans <v>")))
  verifier("xlsx (#574, R7, R8) : temoins lus (xt = 11.5) : blancs XML de bord, CR final, +1.15E+1, t=\"n\", <f> puis <v>, t=\"s\" d'indice 01, t=\"str\", t=\"inlineStr\" portant <v/> ; \"11.\" lu 11, \"+.5e-3\" lu 5e-4, 1e400 lu Inf ; B2 NA : <v/> sans t, t=\"str\" sans <v>, ou a formule avec <v/>, t=\"inlineStr\" sans <is> ou avec <v/> seul ; t=\"str\" <v></v> lu \"\"",
           local({ lit <- function(x) chemins483(b2_574c(x), lire487)
             val <- function(x, attendu) tous487(lit(x), function(d) is.data.frame(d) && identical(as.numeric(d$xt[1]), attendu))
             brut <- function(x, attendu) tous487(lit(x), function(d) is.data.frame(d) && identical(d$xt[1], attendu))
             all(vapply(c('<c r="B2"><v> \t11.5\n</v></c>', '<c r="B2"><v>11.5\r</v></c>', '<c r="B2"><v>+1.15E+1</v></c>',
                          '<c r="B2" t="n"><v>11.5</v></c>', '<c r="B2"><f>1+1</f><v>11.5</v></c>', '<c r="B2" t="s"><v>01</v></c>',
                          '<c r="B2" t="str"><f>A1</f><v>11.5</v></c>', '<c r="B2" t="inlineStr"><v/><is><t>11.5</t></is></c>'),
                        val, logical(1), attendu = 11.5)) &&
               val('<c r="B2"><v>11.</v></c>', 11) && val('<c r="B2"><v>+.5e-3</v></c>', 5e-4) && val('<c r="B2"><v>1e400</v></c>', Inf) &&
               all(vapply(c('<c r="B2"><v/></c>', '<c r="B2" t="str"/>',
                            '<c r="B2" t="str"><f>""</f><v/></c>', '<c r="B2" t="inlineStr"/>', '<c r="B2" t="inlineStr"><v/></c>'),
                          function(x) tous487(lit(x), function(d) is.data.frame(d) && is.na(d$xt[1])), logical(1))) &&
               brut('<c r="B2" t="str"><f>""</f><v></v></c>', "") }))
  verifier("xlsx (#574, R3, segment ; reprise de l'audit du lot B) : cellule sans attribut r (ligne 2) suivie de <row r=\"3\" t=\"s\"> : refus du segment \"cellule sans reference : suite \" t=\", dans le bloc des donnees\" (avant : \"cellule <NA>\")",
           rb574(feuille575(paste0(ser574(d2 = '<c s="1"/>'), '<row r="3" t="s">', nb487("A3", 2), nb487("B3", 12), nb487("C3", 3), "</row>"), sh574c),
                 texte574seg("cellule sans reference : suite \" t=\", dans le bloc des donnees")))
  verifier("xlsx (#574, R7, R8) : 10^6 cellules dont 2 x 10^5 fautives : refus R8 puis R7 en moins de 10 s chacun, controle seul, cinq positions citees puis \"et 199995 autre(s)\"",
           local({ n <- 1e6
             cc <- list(balise = rep("<c>", n), typ = rep(c(NA, "n", "str", "s", "b"), length.out = n),
                        v = rep(c("0x10", "1.5e3", "x", "12", "1"), length.out = n), is = rep(FALSE, n), r_brut = rep("A1", n),
                        formule = rep(TRUE, n), v_balise = rep(TRUE, n))
             t0 <- proc.time()[["elapsed"]]
             m8 <- tryCatch(.xlsx_controler_contenus(cc), error = function(e) conditionMessage(e))
             t8 <- proc.time()[["elapsed"]] - t0
             cc$typ[seq(1, n, 5)] <- "e"
             t0 <- proc.time()[["elapsed"]]
             m7 <- tryCatch(.xlsx_controler_types(cc), error = function(e) conditionMessage(e))
             t7 <- proc.time()[["elapsed"]] - t0
             t8 < 10 && t7 < 10 && identical(m8, texte574r8n(paste0(paste(rep("A1 : 0x10", 5), collapse = ", "), " et 199995 autre(s)"))) &&
               identical(m7, texte574r7e(paste0(paste(rep("A1 : 0x10", 5), collapse = ", "), " et 199995 autre(s)"))) }))
  # Lecteur interne, dans le processus (aucun appel a openxlsx) : bornes de
  # R10 ; indice au-dela de .Machine$integer.max (as.integer() rendrait NA),
  # indice cite tronque a 20 caracteres ; classeur sans table ; cinq positions
  # au plus ; indice n - 1 lu. Aucune forme non entiere (1.5, 0x10, 1e3, Inf,
  # blancs) n'est figee ici : R8 les refuse avant R10 (#574, lot C).
  int575 <- function(xml, shared = NULL) {
    f <- feuille575(xml, shared); on.exit(unlink(f))
    tryCatch(engine_lire_xlsx(f), error = function(e) conditionMessage(e))
  }
  ent575 <- ligne487(1, c(ps487("A1", 0), ps487("B1", 1)))
  verifier("xlsx, lecteur interne (#575, R10) : indice 1 pour une table de 2 chaines lu ; indice 2 refuse ; indice 99999999999 (au-dela de .Machine$integer.max) refuse ; indice de 25 chiffres cite tronque a 20 caracteres suivis de \"...\" ; sans table, indice 0 refuse (0 chaine)",
           { sh <- "<si><t>t</t></si><si><t>xt</t></si>"
             d1 <- int575(paste0(ent575, ligne487(2, c(nb487("A2", 1), ps487("B2", 1)))), sh)
             is.data.frame(d1) && identical(names(d1), c("t", "xt")) && identical(d1$xt, "xt") &&
               identical(int575(paste0(ent575, ligne487(2, c(nb487("A2", 1), ps487("B2", 2)))), sh), texte575("B2 : indice 2", 2L)) &&
               identical(int575(paste0(ent575, ligne487(2, c(nb487("A2", 1), '<c r="B2" t="s"><v>99999999999</v></c>'))), sh),
                         texte575("B2 : indice 99999999999", 2L)) &&
               identical(int575(paste0(ent575, ligne487(2, c(nb487("A2", 1), sprintf('<c r="B2" t="s"><v>%s</v></c>', strrep("9", 25))))), sh),
                         texte575(paste0("B2 : indice ", strrep("9", 20), "..."), 2L)) &&
               identical(int575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"))),
                                       ligne487(2, c(nb487("A2", 1), ps487("B2", 0)))), NULL), texte575("B2 : indice 0", 0L)) })
  verifier("xlsx, lecteur interne (#575, R10) : sept cellules hors bornes : cinq positions citees, dans l'ordre de la feuille, puis \"et 2 autre(s)\"",
           identical(int575(paste0(ent575, ligne487(2, vapply(1:7, function(k) ps487(paste0(LETTERS[k], 2), 10 + k), ""))),
                            "<si><t>t</t></si><si><t>xt</t></si>"),
                     texte575("A2 : indice 11, B2 : indice 12, C2 : indice 13, D2 : indice 14, E2 : indice 15 et 2 autre(s)", 2L)))
  # R10 (#575), reprise du lot D de #574 : seules les cinq premieres
  # positions sont citees (.xlsx_cinq()) ; chaque indice hors table etait
  # auparavant cite par .echapper_texte() (environ 0,14 ms par position).
  # Controle seul, cellules deja lues hors du temps mesure.
  verifier("xlsx (#575, R10, #574 lot D) : 100 000 cellules hors de la table : cinq positions citees puis \"et 99995 autre(s)\", controle en moins de 2 s (cellules deja lues)",
           local({ x10 <- paste0("<worksheet><sheetData><row r=\"1\">",
                                 paste(sprintf('<c r="A%d" t="s"><v>%d</v></c>', 1:100000, 1:100000), collapse = ""),
                                 "</row></sheetData></worksheet>")
                   cc10 <- .xlsx_cellules(x10)
                   t0 <- proc.time()[["elapsed"]]
                   m10 <- tryCatch(.xlsx_controler_indices_partages(x10, 1, cc10), error = function(e) conditionMessage(e))
                   proc.time()[["elapsed"]] - t0 < 2 &&
                     identical(m10, texte575("A1 : indice 1, A2 : indice 2, A3 : indice 3, A4 : indice 4, A5 : indice 5 et 99995 autre(s)", 1L)) }))
  # --- #574, lot D : regle generale R9 (structure de la table des chaines
  # partagees), apres Q-F, P2 et X1 et avant R10, dans le processus (aucune
  # erreur R brute ni arret mesure avant sur ces formes ; sonde
  # docs/revues/20261115-s1-rejeu/sondes/sonde_574_lot_d.R, 1c206a7,
  # openxlsx 4.2.5.2) : meme refus. Avant : #574 (1),
  # <x:si> mele a des <si>, indice 0 lu 11.5 par les deux chemins au lieu de
  # 9 ; #574 (2), <r> puis <x:rPh>, lu 11.57 par openxlsx ; second <rPh>
  # dans une table a <rPr> lu "117" par openxlsx ("11" en interne) ; deux
  # <rPh> sans <t> lus "7" par openxlsx ; <t/> dans un <r> : "1" par
  # openxlsx, "15" en interne ; element inconnu <tz> dans <rPr> : "91" par
  # openxlsx (mesures de la sonde).
  b2_574d <- function(sh, k = 1L) feuille575(ser574(ps487("B2", k)), sh)
  verifier("xlsx (#574 R9, formes 1 et 2) : <x:si><x:t>9</x:t></x:si><si><t>11.5</t></si> (B2 d'indice 0) : refus \"balise <x:si>, avant la chaine no 0\" ; <r><rPr><b/></rPr><t>1</t></r><r><t>1.5</t></r><x:rPh ..><t>7</t></x:rPh> : refus \"chaine no 0 : balise <x:rPh>\" ; (avant : 11.5 au lieu de 9 sur les deux chemins ; 11.57 par openxlsx)",
           rb574(b2_574d(sprintf("<x:si %s><x:t>9</x:t></x:si><si><t>11.5</t></si>", nsx572), 0L), texte574r9("balise <x:si>, avant la chaine no 0")) &&
             rb574(b2_574d(sprintf('<si><r><rPr><b/></rPr><t>1</t></r><r><t>1.5</t></r><x:rPh %s sb="0" eb="1"><t>7</t></x:rPh></si>', nsx572), 0L),
                   texte574r9("chaine no 0 : balise <x:rPh>")))
  verifier("xlsx (#574 R9) : formes lues autrement par openxlsx : second <rPh> (table a <rPr>), <rPh> sans <t> ni <r>, <t/> dans une chaine a <r>, element <tz> dans <rPr> : refus R9 cite",
           rb574(b2_574d(paste0("<si><t>x</t></si><si><t>11</t><rPh sb=\"0\" eb=\"1\"><t>a</t></rPh><rPh sb=\"1\" eb=\"2\"><t>7</t></rPh></si>",
                                "<si><r><rPr><b/></rPr><t>a</t></r></si>")), texte574r9("chaine no 1 : balise <rPh>")) &&
             rb574(b2_574d("<si><t>x</t></si><si><rPh sb=\"0\" eb=\"1\"><t>1</t></rPh><rPh sb=\"1\" eb=\"2\"><t>7</t></rPh></si>"),
                   texte574r9("chaine no 1 : balise <rPh>")) &&
             rb574(b2_574d("<si><t>x</t></si><si><r><rPr><b/></rPr><t>1</t></r><r><t/></r><r><t>5</t></r></si>"),
                   texte574r9("chaine no 1 : balise <t/>")) &&
             rb574(b2_574d("<si><t>x</t></si><si><r><rPr><b/><tz val=\"1\">9</tz></rPr><t>1</t></r></si>"),
                   texte574r9("chaine no 1 : balise <tz>")))
  verifier("xlsx (#574 R9) : <si >, </si >, texte hors de <t>, <si> dans un <extLst>, balise prefixee dans un <extLst>, <si> dans un <si>, deux <t>, <r> sans <t>, <t> apres <rPh>, majuscules <SI> : refus R9 cite",
           all(mapply(function(sh, pos) rb574(b2_574d(sh, 0L), texte574r9(pos)),
                      c("<si ><t>11.5</t></si>", "<si><t>11.5</t></si >", "<si><t>11.5</t>x</si>",
                        "<si><t>11.5</t></si><extLst><ext uri=\"u\"><si><t>7</t></si></ext></extLst>",
                        sprintf("<si><t>11.5</t></si><extLst><ext uri=\"u\"><x14:a %s/></ext></extLst>", 'xmlns:x14="urn:x14"'),
                        "<si><si><t>11.5</t></si></si>", "<si><t>11.5</t><r><rPr><b/></rPr></r></si>",
                        "<si><rPh sb=\"0\" eb=\"1\"><t>Z</t></rPh><t>11.5</t></si>", "<SI><t>11.5</t></SI>"),
                      c("chaine no 0 : balise <si>", "chaine no 0 : balise </si>", "chaine no 0 : texte",
                        "chaine no 1 : balise <si>", "balise <x14:a/>, apres la chaine no 0", "chaine no 1 : balise <si>",
                        "chaine no 0 : balise <r>", "chaine no 0 : balise <t>", "balise <SI>, dans une table sans chaine"))))
  # Partie entiere (racine, texte hors de la racine, marque d'ordre des
  # octets), cinq positions au plus, cout : controle seul
  # (.xlsx_controler_partagees(), apres R1 et R2).
  r9_574d <- function(x) tryCatch({ .xlsx_controler_partagees(x); "lu" }, error = function(e) conditionMessage(e))
  verifier("xlsx (#574 R9) : racine <x:sst>, deux racines, texte apres </sst>, partie sans <sst> : refus R9 ; marque d'ordre des octets, declaration et blancs autour de la racine, <sst/>, attributs de <sst> : lus",
           identical(r9_574d('<?xml version="1.0"?><x:sst xmlns:x="m"><si><t>1</t></si></x:sst>'), texte574r9("balise <x:sst>, avant la chaine no 0")) &&
             identical(r9_574d('<sst><si><t>1</t></si></sst><sst/>'), texte574r9("balise <sst/>, apres la chaine no 0")) &&
             identical(r9_574d('<sst><si><t>1</t></si></sst>z'), texte574r9("texte, apres la chaine no 0")) &&
             identical(r9_574d('<?xml version="1.0"?>'), texte574r9("balise <sst> absente")) &&
             identical(r9_574d('\ufeff<?xml version="1.0"?>\r\n<sst xmlns="m" count="2" uniqueCount="1">\n <si>\n  <t>1</t>\n </si>\n</sst>\n'), "lu") &&
             identical(r9_574d('\ufeff<sst/>'), "lu") && identical(.xlsx_controler_partagees("<sst/>"), character(0)))
  verifier("xlsx (#574 R9) : sept chaines fautives : cinq positions citees, dans l'ordre du texte, puis \"et 2 autre(s)\" ; nom de plus de 20 caracteres tronque",
           identical(r9_574d(paste0("<sst>", paste(sprintf("<si><t>%d</t><x:b/></si>", 0:6), collapse = ""), "</sst>")),
                     texte574r9("chaine no 0 : balise <x:b/>, chaine no 1 : balise <x:b/>, chaine no 2 : balise <x:b/>, chaine no 3 : balise <x:b/>, chaine no 4 : balise <x:b/> et 2 autre(s)")) &&
             identical(r9_574d(sprintf("<sst><si><t>1</t><%s/></si></sst>", strrep("z", 30))),
                       texte574r9(sprintf("chaine no 0 : balise <%s.../>", strrep("z", 20)))))
  # Controle seul (.xlsx_controler_partagees()) : mesure 0,12 s a 0,24 s
  # (lot D). Lecture complete avant R9 : sonde sondes/sonde_574_lot_d.R, cas
  # 574-4-n1000 a 574-4-n16000.
  verifier("xlsx (#574 forme 4, R9) : table portant 64 000 balises <x:rPh> non fermees : refus R9 \"chaine no 0 : balise <x:rPh>\" en moins de 10 s, controle seul (cout lineaire ; avant : 3,72 s en interne des n = 4000, cout quadratique)",
           local({ x4 <- paste0("<sst><si><t>11</t>", strrep('<x:rPh sb="0" eb="1">', 64000), "</si></sst>")
                   t0 <- proc.time()[["elapsed"]]
                   m4 <- r9_574d(x4)
                   proc.time()[["elapsed"]] - t0 < 10 && identical(m4, texte574r9("chaine no 0 : balise <x:rPh>")) }))
  # Lecture complete (X1 avant la regle generale de R9) : les retraits de
  # blocs <r> et <rPh> de X1 etaient de cout quadratique (#574, lot D).
  # Mesures avant, 1c206a7, lecture complete par engine_lire_xlsx() (sonde
  # sondes/sonde_574_lot_d.R, cas 574-4-n16000 et x1-rph-guillemet-n16000) :
  # 57,3 s (forme 4, 16 000 <x:rPh sb="0" eb="1"> non fermes) et 69,6 s
  # (16 000 <rPh a=") sur le chemin interne, 55,0 s et 70,5 s par openxlsx,
  # lus 11 ; apres, refus R9 en 0,17 s a 0,23 s par chemin.
  verifier("xlsx (#574 forme 4, X1 puis R9) : lecture complete d'une table portant 16 000 <x:rPh sb=\"0\" eb=\"1\"> non fermes, ou 16 000 <rPh a=\" : refus R9 en moins de 10 s (avant, lecture complete : 57 s et 70 s, lus 11)",
           all(mapply(function(forme, pos) { t0 <- proc.time()[["elapsed"]]
                        ok <- rb574(b2_574d(paste0("<si><t>11</t>", strrep(forme, 16000), "</si><si><r><rPr><b/></rPr><t>a</t></r></si>"), 0L), texte574r9(pos))
                        ok && proc.time()[["elapsed"]] - t0 < 10 },
                      c('<x:rPh sb="0" eb="1">', '<rPh a="'),
                      c("chaine no 0 : balise <x:rPh>",
                        "chaine no 0 : caractere < hors d'une balise"))))
  # Temoins lus : chaine riche d'Excel
  # (<rPr> complet), phonetique non prefixee (<rPh>, <phoneticPr>), <t
  # xml:space="preserve">, chaines vides (<si></si>, <si><t/></si>), blancs
  # entre les balises, attributs de <sst>, <extLst> a contenu non prefixe ;
  # chaque indice lit sa chaine (decompte de R9 = extraction).
  sh574d <- paste0('<si></si><si><t/></si>',
                   '<si>\n <t>t</t>\n <rPh sb="0" eb="1"><t>T</t></rPh><phoneticPr fontId="1" type="noConversion"/>\n</si>',
                   '<si><r><rPr><b/><i/><sz val="11"/><color rgb="FFFF0000"/><rFont val="Calibri"/><family val="2"/><charset val="1"/><scheme val="minor"/><u/><strike/><vertAlign val="baseline"/><outline/><shadow/><condense/><extend/></rPr><t>x</t></r><r><t xml:space="preserve">t</t></r></si>',
                   '<si><t xml:space="preserve">yt</t></si>',
                   '<si><r><rPr><b/></rPr><t>1</t></r><r><t>1.5</t></r></si>',
                   '<extLst><ext uri="{u}"><a b="1">z</a></ext></extLst>')
  verifier("xlsx (#574 R9, temoins) : chaine riche (<rPr> complet), phonetique <rPh> et <phoneticPr>, xml:space=\"preserve\", chaines vides, blancs entre balises, <extLst> non prefixe : en-tete t, xt, yt aux indices 2, 3, 4 et xt = 11.5 a l'indice 5, lus",
           local({ r <- chemins483(feuille575(paste0(ligne487(1, c(ps487("A1", 2), ps487("B1", 3), ps487("C1", 4))),
                                                     ligne487(2, c(nb487("A2", 1), ps487("B2", 5), nb487("C2", 2)))), sh574d), lire487)
                   tous487(r, function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt")) && identical(as.numeric(d$xt), 11.5)) &&
                     identical(.xlsx_controler_partagees(paste0('<sst count="6">', sh574d, '</sst>')), c("", "", "t", "xt", "yt", "11.5")) }))
  verifier("xlsx (#574 R9, temoin) : second <rPh> dans une chaine a <t>, table sans <rPr> (phonetique d'Excel) : lu (openxlsx ne lit que le premier <t>)",
           tous487(chemins483(b2_574d('<si><t>x</t></si><si><t>11.5</t><rPh sb="0" eb="1"><t>a</t></rPh><rPh sb="1" eb="2"><t>7</t></rPh></si>'), lire487),
                   function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5)))
  # <phoneticPr ...></phoneticPr> (ouvrante et fermante, sans contenu) :
  # admise comme <phoneticPr .../> (avis d'actuary sur le lot D, reserve b ;
  # avant la reprise, refus R9 « balise <phoneticPr> » ; lue 11.5 par openxlsx
  # 4.2.5.2, mesure).
  verifier("xlsx (#574 R9, temoin) : <phoneticPr ...></phoneticPr> sans contenu, table sans puis avec <rPr> : lue 11.5 ; avec un enfant ou du texte : refus R9",
           all(vapply(c("", "<si><r><rPr><b/></rPr><t>a</t></r></si>"), function(suite) {
             r <- chemins483(b2_574d(paste0('<si><t>x</t></si><si><t>11.5</t><rPh sb="0" eb="1"><t>a</t></rPh><phoneticPr fontId="1" type="noConversion"></phoneticPr></si>', suite)), lire487)
             tous487(r, function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5)) }, logical(1))) &&
             identical(r9_574d("<sst><si><t>1</t><phoneticPr><b/></phoneticPr></si></sst>"), texte574r9("chaine no 0 : balise <b/>")) &&
             identical(r9_574d("<sst><si><t>1</t><phoneticPr>x</phoneticPr></si></sst>"), texte574r9("chaine no 0 : texte")))
  # Classeur ecrit par openxlsx::write.xlsx() (ecrivain reel), lu par le
  # lecteur, valeurs comparees a celles ecrites ; seulement si openxlsx est
  # installe (job du temoin de la CI).
  if (base::requireNamespace("openxlsx", quietly = TRUE)) {
    verifier("xlsx (#574 R9, temoin) : classeur ecrit par openxlsx::write.xlsx() (table des chaines partagees, <t xml:space=\"preserve\">, colonne texte annexe) : valeurs ecrites relues",
             local({ f <- tempfile(fileext = ".xlsx")
                     openxlsx::write.xlsx(data.frame(t = 1:8, xt = x, yt = y, note = c("a b", "\u00e9&<", rep("n", 6))), f)
                     tous487(chemins483(f, lire487), function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt", "note")) &&
                               identical(as.numeric(d$xt), x) && identical(d$note[1:2], c("a b", "\u00e9&<"))) }))
  } else cat("  [saute] classeur ecrit par openxlsx::write.xlsx() (#574 R9) : paquet non installe\n")
  # --- #574, lot E : references numeriques de caracteres ordinaires
  # (decision D-S1-18 du mainteneur, Q7 de l'avis d'actuary sur le lot D) :
  # toute reference &#NNN; ou &#xHH; designant un caractere ASCII imprimable
  # (U+0020 a U+007E) autre que " & ' < > est refusee dans le texte d'une
  # chaine partagee (regle R9) et d'une chaine en ligne (complement de R8),
  # a l'admission (.xlsx_controler_references()). Mesures avant
  # (5a28380, openxlsx 4.2.5.2 ; sonde
  # docs/revues/20261115-s1-rejeu/sondes/sonde_574_lot_e.R) : B2 en chaine
  # partagee 1&#48;4.2, 1&#x30;4.2 ou 104&#46;2 lu 104.2 en interne
  # (sigma_USP 0.1114524114) et en texte par openxlsx, refuse en aval ;
  # en-tete B1 x&#116;, D1 xt (colonne D = 2 xt), en chaine partagee comme en
  # chaine en ligne : doublon refuse en interne, colonne D prise en silence
  # par openxlsx, sigma_USP 0.0762262056, ok = TRUE.
  texte574e <- function(partie, pos) sprintf("Classeur illisible : la partie %s du classeur porte un caractere ordinaire ou un blanc ecrit sous forme de reference numerique (%s) ; l'outil ne lit pas cette forme de facon sure (une valeur ou un en-tete pourrait etre mal lu). Enregistrer de nouveau le classeur depuis un tableur ; si le refus persiste (retour chariot, &#13;), effacer et ressaisir le texte de la cellule.", partie, pos)
  ss574e <- "xl/sharedStrings.xml"; fe574e <- "xl/worksheets/sheet1.xml"
  verifier("xlsx (#574 lot E) : valeur B2 en chaine partagee 1&#48;4.2, 1&#x30;4.2, 104&#46;2, 1&#00048;4.2, 1&#x0030;4.2, 1&#X30;4.2 : refus \"chaine no 0 : <reference>\" (avant : 104.2 en interne, sigma_USP 0.1114524114 ; texte par openxlsx ; X majuscule : texte sur les deux chemins)",
           all(mapply(function(v, ref) rb574(b2_574d(sprintf("<si><t>%s</t></si>", v), 0L), texte574e(ss574e, paste("chaine no 0 :", ref))),
                      c("1&#48;4.2", "1&#x30;4.2", "104&#46;2", "1&#00048;4.2", "1&#x0030;4.2", "1&#X30;4.2"),
                      c("&#48;", "&#x30;", "&#46;", "&#00048;", "&#x0030;", "&#X30;"))))
  verifier("xlsx (#574 lot E) : valeur B2 en chaine en ligne <t>1&#48;4.2</t> : refus \"B2 : &#48;\", partie xl/worksheets/sheet1.xml",
           rb574(feuille575(ser574(en487("B2", "<t>1&#48;4.2</t>")), NULL), texte574e(fe574e, "B2 : &#48;")))
  ent574e <- function(b1, doublon = FALSE)
    paste0(ligne487(1, c(en487("A1", "<t>t</t>"), b1, en487("C1", "<t>yt</t>"), if (doublon) en487("D1", "<t>xt</t>"))),
           paste(vapply(1:8, function(k) ligne487(k + 1L, c(nb487(paste0("A", k + 1L), k), nb487(paste0("B", k + 1L), x[k]),
                                                            nb487(paste0("C", k + 1L), y[k]),
                                                            if (doublon) nb487(paste0("D", k + 1L), 2 * x[k]))), ""), collapse = ""))
  verifier("xlsx (#574 lot E) : en-tete B1 x&#116;, en chaine partagee puis en chaine en ligne, avec ou sans en-tete D1 xt (doublon) : refus \"chaine no 0 : &#116;\" ou \"B1 : &#116;\" (avant, doublon : refus en interne, sigma_USP 0.0762262056 par openxlsx)",
           all(vapply(c(FALSE, TRUE), function(dbl)
             rb574(feuille575(ent574e(ps487("B1", 0), dbl), "<si><t>x&#116;</t></si>"), texte574e(ss574e, "chaine no 0 : &#116;")) &&
               rb574(feuille575(ent574e(en487("B1", "<t>x&#116;</t>"), dbl), NULL), texte574e(fe574e, "B1 : &#116;")), logical(1))))
  # Decision D-S1-23 (constat de l'audit du lot E) : reference a un blanc
  # que retire la mise en forme des en-tetes (.xlsx_blancs_entete(),
  # .nom_sans_bom()). Mesures avant (5a28380 et lot E premier etat, openxlsx
  # 4.2.5.2, sonde 574 lot E) : B1 xt&#9; et D1 xt, en chaine partagee comme
  # en ligne : doublon refuse en interne, colonne D prise en silence par
  # openxlsx (sigma_USP 0.0762262056, ok = TRUE) ; B2 104.2&#9; lu 104.2 en
  # interne, refuse en aval par openxlsx. &#9; et &#10; sont admis depuis #721
  # (plus bas) ; ces assertions portent sur &#13;.
  verifier("xlsx (#574 lot E, D-S1-23) : en-tete B1 xt&#13; (partagee, puis en ligne), &#xD;xt (partagee), xt&#12288; (en ligne), avec D1 xt (doublon) : refus \"chaine no 0 : <reference>\" ou \"B1 : <reference>\" (avant : refus du doublon en interne, sigma_USP 0.0762262056 par openxlsx)",
           rb574(feuille575(ent574e(ps487("B1", 0), TRUE), "<si><t>xt&#13;</t></si>"), texte574e(ss574e, "chaine no 0 : &#13;")) &&
             rb574(feuille575(ent574e(en487("B1", "<t>xt&#13;</t>"), TRUE), NULL), texte574e(fe574e, "B1 : &#13;")) &&
             rb574(feuille575(ent574e(ps487("B1", 0), TRUE), "<si><t>&#xD;xt</t></si>"), texte574e(ss574e, "chaine no 0 : &#xD;")) &&
             rb574(feuille575(ent574e(en487("B1", "<t>xt&#12288;</t>"), TRUE), NULL), texte574e(fe574e, "B1 : &#12288;")))
  verifier("xlsx (#574 lot E, D-S1-23) : valeur B2 en chaine partagee 104.2&#13; et en-tete A1 &#65279;t en chaine partagee : refus \"chaine no 0 : &#13;\" et \"chaine no 0 : &#65279;\" (avant : 104.2 en interne, texte refuse en aval par openxlsx ; colonne t lue en interne seulement)",
           rb574(b2_574d("<si><t>104.2&#13;</t></si>", 0L), texte574e(ss574e, "chaine no 0 : &#13;")) &&
             rb574(feuille575(sub(en487("A1", "<t>t</t>"), ps487("A1", 0), ent574e(en487("B1", "<t>xt</t>")), fixed = TRUE), "<si><t>&#65279;t</t></si>"),
                   texte574e(ss574e, "chaine no 0 : &#65279;")))
  # Temoins restant admis (D-S1-22) : U+00A0 n'est pas un blanc de
  # .xlsx_blancs_entete() ; en-tete B1 distinct de xt, seule colonne xt, la
  # colonne D (2 xt).
  verifier("xlsx (#574 lot E, D-S1-22, temoins) : en-tete B1 xt&#160; ou xt&#233; ou xt&#1; (partagee et en ligne) et D1 xt : lu, colonne xt = D (2 xt)",
           all(vapply(c("xt&#160;", "xt&#233;", "xt&#1;"), function(h)
             tous487(chemins483(feuille575(ent574e(ps487("B1", 0), TRUE), sprintf("<si><t>%s</t></si>", h)), lire487),
                     function(d) is.data.frame(d) && identical(as.numeric(d[, 4]), 2 * x) && identical(names(d)[4], "xt")) &&
               tous487(chemins483(feuille575(ent574e(en487("B1", sprintf("<t>%s</t>", h)), TRUE), NULL), lire487),
                       function(d) is.data.frame(d) && identical(as.numeric(d[, 4]), 2 * x) && identical(names(d)[4], "xt")), logical(1))))
  # --- #606, etape 6b d'A1 : <v> des cellules t="str" (decisions du
  # mainteneur du 18/11/2026, D-1 (a), option (ii), et D-2 (a)). Refus des
  # references de D-S1-18 et D-S1-23 etendu au <v>, dans tout le classeur,
  # meme texte et meme forme de position que pour une chaine en ligne ; puis
  # texte decode par .xml_decoder(). Tests T1 a T14 de la specification
  # (docs/revues/20261118-a1-lecteur-interne/specification-606.md, par. 4) ;
  # texte attendu construit depuis TEXTE_REFUS_REFERENCE_NUMERIQUE du moteur
  # charge, classe usp_refus_lecture verifiee. Mesure avant (a7f1af4,
  # lecteur interne, C.UTF-8) : en-tete B1 t="str" <v>x&#116;</v> et D1 xt,
  # lu, en-tetes t, x&#116;, yt, xt, colonne xt prise en D, sigma_USP
  # 0.0762262056 (ok = TRUE) ; B1 x&#116; seul : refus en aval "colonne
  # manquante" ; B2 1&#48;4.2 : refus en aval "non numeriques".
  str606 <- function(r, v, f = TRUE) sprintf('<c r="%s" t="str">%s<v>%s</v></c>', r, if (f) "<f>A1</f>" else "", v)
  ref606 <- function(f, pos) {
    e <- tryCatch(engine_lire_xlsx(f), error = function(e) e)
    unlink(f)
    inherits(e, "usp_refus_lecture") &&
      identical(conditionMessage(e), sprintf(TEXTE_REFUS_REFERENCE_NUMERIQUE, "la partie xl/worksheets/sheet1.xml du classeur", pos))
  }
  l1n606 <- ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"), en487("D1", "<t>note</t>")))
  verifier("xlsx (#606 T1) : en-tete B1 t=\"str\" <v>x&#116;</v> et D1 xt (doublon), puis sans <f> : refus \"B1 : &#116;\", classe usp_refus_lecture (avant : lu, colonne xt prise en D, sigma_USP 0.0762262056)",
           ref606(feuille575(ent574e(str606("B1", "x&#116;"), TRUE), NULL), "B1 : &#116;") &&
             ref606(feuille575(ent574e(str606("B1", "x&#116;", FALSE), TRUE), NULL), "B1 : &#116;"))
  verifier("xlsx (#606 T2, T5) : en-tete B1 t=\"str\" x&#116; ou x&#X74; seul : refus \"B1 : &#116;\" et \"B1 : &#X74;\" (avant : refus en aval \"colonne manquante : xt\")",
           ref606(feuille575(ent574e(str606("B1", "x&#116;")), NULL), "B1 : &#116;") &&
             ref606(feuille575(ent574e(str606("B1", "x&#X74;")), NULL), "B1 : &#X74;"))
  verifier("xlsx (#606 T3) : valeur B2 t=\"str\" 1&#48;4.2 : refus \"B2 : &#48;\", jamais lue 104.2 (avant : refus en aval \"non numeriques\")",
           ref606(feuille575(ser574(str606("B2", "1&#48;4.2")), NULL), "B2 : &#48;"))
  verifier("xlsx (#606 T4, D-S1-23) : en-tete B1 t=\"str\" xt&#13;, &#xD;xt, xt&#12288; avec D1 xt, et A1 t=\"str\" &#65279;t : refus, reference citee telle qu'ecrite",
           all(mapply(function(h, ref) ref606(feuille575(ent574e(str606("B1", h), TRUE), NULL), paste("B1 :", ref)),
                      c("xt&#13;", "&#xD;xt", "xt&#12288;"), c("&#13;", "&#xD;", "&#12288;"))) &&
             ref606(feuille575(sub(en487("A1", "<t>t</t>"), str606("A1", "&#65279;t"), ent574e(en487("B1", "<t>xt</t>")), fixed = TRUE), NULL),
                    "A1 : &#65279;"))
  verifier("xlsx (#606 T6, D-2 (a)) : note annexe D2 t=\"str\" &#65; : refus \"D2 : &#65;\" (avant : lu, xt = 11.5)",
           ref606(feuille575(paste0(l1n606, ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2), str606("D2", "&#65;")))), NULL),
                  "D2 : &#65;"))
  verifier("xlsx (#606 T7) : B1 en ligne x&#116; et D2 t=\"str\" &#65; : un seul refus, positions \"B1 : &#116;, D2 : &#65;\" (ordre du document)",
           ref606(feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>x&#116;</t>"), en487("C1", "<t>yt</t>"), en487("D1", "<t>note</t>"))),
                                    ligne487(2, c(nb487("A2", 1), nb487("B2", 11.5), nb487("C2", 2), str606("D2", "&#65;")))), NULL),
                  "B1 : &#116;, D2 : &#65;"))
  verifier("xlsx (#606, triangle) : en-tete C1 t=\"str\" j&#49; d'un triangle : refus \"C1 : &#49;\"",
           ref606(feuille575(paste0(ligne487(1, c(en487("A1", "<t>i</t>"), en487("B1", "<t>j0</t>"), str606("C1", "j&#49;"))),
                                    ligne487(2, c(nb487("A2", 0), nb487("B2", 100), nb487("C2", 150)))), NULL),
                  "C1 : &#49;"))
  # Texte decode (D-1 (a), option (ii)) : entites nommees et references
  # admises du <v> lues comme dans une chaine en ligne. F7, F8, F11 de la
  # specification ; feuille de deux lignes de donnees.
  l3_606 <- function(d1, d2, d3)
    paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"), d1)),
           ligne487(2, c(nb487("A2", 1), nb487("B2", 11), nb487("C2", 2), d2)),
           ligne487(3, c(nb487("A3", 2), nb487("B3", 13), nb487("C3", 4), d3)))
  lu606 <- function(xml) { f <- feuille575(xml, NULL); on.exit(unlink(f)); engine_lire_xlsx(f) }
  f7_606 <- lu606(l3_606(str606("D1", "R&amp;D"), str606("D2", "a&lt;b&gt;c"), en487("D3", "<t>a</t>")))
  av7_606 <- engine_lire_donnees_csv(f7_606)
  verifier("xlsx (#606 T8) : en-tete D1 t=\"str\" R&amp;D, valeur D2 t=\"str\" a&lt;b&gt;c : en-tete \"R&D\", note \"a<b>c\", \"a\" ; aval ok, xt = 11, 13 (avant : \"R&amp;D\", \"a&lt;b&gt;c\")",
           identical(names(f7_606), c("t", "xt", "yt", "R&D")) && identical(f7_606[[4]], c("a<b>c", "a")) &&
             isTRUE(av7_606$ok) && identical(av7_606$xt, c(11, 13)))
  f8_606 <- lu606(l3_606(en487("D1", "<t>note</t>"), str606("D2", "caf&#233;"), str606("D3", "&#38;&#0;")))
  f11_606 <- lu606(l3_606(str606("D1", "&amp;lt;"), nb487("D2", 5), nb487("D3", 6)))
  verifier("xlsx (#606 T9) : D2 t=\"str\" caf&#233;, D3 &#38;&#0; lus \"caf\u00e9\", \"&&#0;\" ; en-tete D1 &amp;lt; lu \"&lt;\" (une seule passe)",
           identical(f8_606$note, c("caf\u00e9", "&&#0;")) && identical(names(f11_606)[4], "&lt;"))
  verifier("xlsx (#606 T10) : memes textes en chaine en ligne (R&amp;D, a&lt;b&gt;c ; caf&#233;, &#38;&#0;) : data.frame identical() a celui des cellules t=\"str\"",
           identical(f7_606, lu606(l3_606(en487("D1", "<t>R&amp;D</t>"), en487("D2", "<t>a&lt;b&gt;c</t>"), en487("D3", "<t>a</t>")))) &&
             identical(f8_606, lu606(l3_606(en487("D1", "<t>note</t>"), en487("D2", "<t>caf&#233;</t>"), en487("D3", "<t>&#38;&#0;</t>")))))
  f9_606 <- lu606(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"))),
                         ligne487(2, c(nb487("A2", 1), str606("B2", "104.2&#160;"), nb487("C2", 2))),
                         ligne487(3, c(nb487("A3", 2), nb487("B3", 13), nb487("C3", 4)))))
  verifier("xlsx (#606 T11) : valeur B2 t=\"str\" 104.2&#160; : lue \"104.2\" suivi de U+00A0 ; refus en aval \"... non numeriques (colonne xt : ligne(s) de donnees 1).\", message identique a celui d'avant (texte \"104.2&#160;\")",
           identical(f9_606$xt, c("104.2\u00a0", "13")) &&
             identical(engine_lire_donnees_csv(f9_606)$erreurs,
                       "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 1)."))
  f10_606 <- lu606(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), str606("B1", "xt"), en487("C1", "<t>yt</t>"))),
                          ligne487(2, c(nb487("A2", 1), str606("B2", "104.2"), nb487("C2", 2))),
                          ligne487(3, c(nb487("A3", 2), nb487("B3", 13), nb487("C3", 4)))))
  verifier("xlsx (#606 T12, temoin) : en-tete B1 t=\"str\" xt, valeur B2 t=\"str\" 104.2 sans reference : lus, xt = 104.2, 13 (inchange)",
           identical(names(f10_606), c("t", "xt", "yt")) && identical(engine_lire_donnees_csv(f10_606)$xt, c(104.2, 13)))
  # R12 lit le texte decode : en lecture complete, seule cellule de la
  # ligne 1 t="str" &amp; (texte "&", non blanc), pas de refus de ligne 1
  # vide. En lecture complete, seules les references &#9; et &#10;, admises
  # depuis #721, se decodent en blanc (ligne 1 vide, plus bas). En appel
  # direct, hors admission : A1 t="str" &#32; decode en " " (blanc)
  # est une ligne 1 vide (avant : texte "&#32;", non blanc, pas de refus).
  verifier("xlsx (#606 T14) : ligne 1 dont la seule cellule est t=\"str\" &amp; : lue, en-tete \"&\", pas de MOTIF_LIGNE1_VIDE ; appel direct de .xlsx_controler_ligne_entete() sur A1 t=\"str\" &#32; : MOTIF_LIGNE1_VIDE (texte decode)",
           local({ d <- lu606(paste0(ligne487(1, str606("A1", "&amp;")), ligne487(2, nb487("A2", 1))))
                   x14 <- paste0("<sheetData>", ligne487(1, str606("A1", "&#32;")), ligne487(2, nb487("A2", 1)), "</sheetData>")
                   e <- tryCatch(.xlsx_controler_ligne_entete(x14), error = function(e) e)
                   is.data.frame(d) && identical(names(d), "&") &&
                     inherits(e, "usp_refus_lecture") && identical(conditionMessage(e), MOTIF_LIGNE1_VIDE) &&
                     is.null(.xlsx_controler_ligne_entete(sub("&#32;", "&amp;", x14, fixed = TRUE))) }))
  # Temoins admis : non ASCII, dont des espaces qui ne sont pas des blancs
  # de .xlsx_blancs_entete() (U+00A0, U+202F, U+200B, U+0085), echappements
  # des cinq caracteres XML, entites nommees, references hors domaine ou de
  # controle (laissees ou decodees par le lecteur interne comme avant ;
  # &#13; et &#xD;, auparavant temoins ici, sont refusees depuis la decision
  # D-S1-23 ; &#9; et &#10; : #721, plus bas).
  tem574e <- c("&#233;t&#xE9;", "a&#160;b&#x202F;c&#8203;d&#x85;e", "&#38;&#39;&#x27;&#34;&#60;&#62;",
               "&amp;&lt;&gt;&quot;&apos;", "&#0;&#127;&#31;&#x110000;")
  dec574e <- c("été", "a\u00a0b\u202fc\u200bd\u0085e", "&''\"<>", "&<>\"'", "&#0;\177\037&#x110000;")
  verifier("xlsx (#574 lot E, temoins) : &#160;, &#x202F;, &#8203;, &#x85;, &#233;, &#xE9;, &#38;, &#39;, &#x27;, &#34;, &#60;, &#62;, entites nommees, &#0;, &#127;, &#31;, &#x110000; en chaines partagees et en ligne (colonne annexe) : lus ; lecteur interne : textes decodes",
           local({ l1 <- ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>xt</t>"), en487("C1", "<t>yt</t>"), en487("D1", "<t>note</t>")))
                   corps <- paste(vapply(1:8, function(k) ligne487(k + 1L, c(nb487(paste0("A", k + 1L), k), nb487(paste0("B", k + 1L), x[k]),
                                                                            nb487(paste0("C", k + 1L), y[k]),
                                                                            if (k <= 5) ps487(paste0("D", k + 1L), k - 1L) else en487(paste0("D", k + 1L), paste0("<t>", tem574e[k - 5L], "</t>")))), ""),
                                  collapse = "")
                   r <- chemins483(feuille575(paste0(l1, corps), paste0("<si><t>", tem574e, "</t></si>", collapse = "")), lire487)
                   tous487(r, function(d) is.data.frame(d) && identical(names(d), c("t", "xt", "yt", "note")) && identical(as.numeric(d$xt), x)) &&
                     identical(r$interne$note, c(dec574e, dec574e[1:3])) &&
                     identical(.xlsx_controler_partagees(paste0("<sst>", paste0("<si><t>", tem574e, "</t></si>", collapse = ""), "</sst>")), dec574e) }))
  # Phonetique (<rPh>) non lue par le lecteur : non examinee.
  verifier("xlsx (#574 lot E, temoin) : &#48; dans le texte phonetique <rPh> d'une chaine : lu 11.5",
           tous487(chemins483(b2_574d('<si><t>x</t></si><si><t>11.5</t><rPh sb="0" eb="1"><t>&#48;</t></rPh></si>'), lire487),
                   function(d) is.data.frame(d) && identical(as.numeric(d$xt), 11.5)))
  r574e <- function(tx) tryCatch({ .xlsx_controler_references(tx, function(i) paste0("chaine no ", i - 1L), ss574e); "admis" },
                                 error = function(e) conditionMessage(e))
  verifier("xlsx (#574 lot E) : positions dans l'ordre du texte, chaque couple (chaine, reference) une fois, cinq au plus ; chaine non ASCII avant la reference ; references admises ignorees ; &#x0; hors domaine, &#xFFFFFFFFFF; illisible : admis ; controles hors &#11; a &#13;, U+0085, U+00A0, U+2007, U+200B, U+202F admis, et &#x0A; (#721) ; &#X9; (X majuscule), blancs &#11; a &#13;, U+1680, U+2000 a U+2006, U+2008 a U+200A, U+2028, U+2029, U+205F, U+3000 et U+FEFF refuses (D-S1-22, D-S1-23)",
           identical(r574e(c("é&#48;&#48;&#x31;", "zz", "&#233;&#38;", "&#32;", "a&#126;b&#127;", "&#X7E;", "&#x7e;")),
                     texte574e(ss574e, "chaine no 0 : &#48;, chaine no 0 : &#x31;, chaine no 3 : &#32;, chaine no 4 : &#126;, chaine no 5 : &#X7E; et 1 autre(s)")) &&
             identical(r574e(c("&#x0;&#xFFFFFFFFFF;&#99999999999999999999;", "&#31;&#127;&#128;", "&amp;#48;&#38;#48;")), "admis") &&
             identical(r574e(c("&#1;&#8;&#14;&#x85;&#160;&#x2007;&#x200B;&#x202F;&#xFEFE;", "a&#X9;", "&#x0A;&#11;&#12;&#xd;", "&#5760;&#x2000;&#8198;&#x2008;&#8202;",
                               "&#x2028;&#8233;&#x205F;&#12288;&#xFEFF;")),
                       texte574e(ss574e, "chaine no 1 : &#X9;, chaine no 2 : &#11;, chaine no 2 : &#12;, chaine no 2 : &#xd;, chaine no 3 : &#5760; et 9 autre(s)")) &&
             identical(r574e("&#x2028;&#8233;&#x205F;&#12288;&#xFEFF;"),
                       texte574e(ss574e, "chaine no 0 : &#x2028;, chaine no 0 : &#8233;, chaine no 0 : &#x205F;, chaine no 0 : &#12288;, chaine no 0 : &#xFEFF;")) &&
             identical(r574e(character(0)), "admis"))
  # Cout : un gregexpr() sur les textes joints, sans boucle par chaine ni
  # par caractere (mesure, lot E : 0,14 s a 0,27 s pour 10^5 chaines, 0,8 s
  # a 1,0 s pour 4 x 10^5).
  verifier("xlsx (#574 lot E) : 10^5 chaines portant chacune trois references admises, puis 10^5 chaines fautives : admis, puis refus a cinq positions \"et 99995 autre(s)\", chacun en moins de 5 s (controle seul)",
           local({ t0 <- proc.time()[["elapsed"]]
                   a <- r574e(paste("x&#233;&#160;&#38;", seq_len(1e5)))
                   t1 <- proc.time()[["elapsed"]]
                   b <- r574e(paste("1&#48;", seq_len(1e5)))
                   t2 <- proc.time()[["elapsed"]]
                   identical(a, "admis") && t1 - t0 < 5 && t2 - t1 < 5 &&
                     identical(b, texte574e(ss574e, "chaine no 0 : &#48;, chaine no 1 : &#48;, chaine no 2 : &#48;, chaine no 3 : &#48;, chaine no 4 : &#48; et 99995 autre(s)")) }))

  # --- #721 : &#9; et &#10; admis et decodes (decision du mainteneur, avis
  # d'actuary ; ecrits par LibreOffice 24.2, mesure). Chaque texte est lu en
  # reference et avec le caractere en clair : memes cellules, meme
  # interpretation. Cinq places : chaine partagee, segments <r>, chaine en
  # ligne sans et avec xml:space, <v> d'une cellule t="str".
  PLACES721 <- list(
    partagee = function(ref, tx) list(ps487(ref, 0), sprintf("<si><t>%s</t></si>", tx)),
    enrichie = function(ref, tx) list(ps487(ref, 0), sprintf('<si><r><rPr><b/></rPr><t xml:space="preserve">%s</t></r></si>', tx)),
    ligne = function(ref, tx) list(en487(ref, sprintf("<t>%s</t>", tx)), NULL),
    preserve = function(ref, tx) list(en487(ref, sprintf('<t xml:space="preserve">%s</t>', tx)), NULL),
    str = function(ref, tx) list(str606(ref, tx), NULL))
  # Series de ent574e(), la cellule ref (en-tete A1, B1, valeur B2 ou note D2) portant tx.
  lire721 <- function(place, ref, tx) {
    p <- PLACES721[[place]](ref, tx)
    x <- ent574e(en487("B1", "<t>xt</t>"))
    ancien <- switch(ref, A1 = en487("A1", "<t>t</t>"), B1 = en487("B1", "<t>xt</t>"), B2 = nb487("B2", 104.2), D2 = nb487("C2", y[1]))
    if (!grepl(ancien, x, fixed = TRUE)) stop("cellule absente")
    f <- feuille575(sub(ancien, paste0(if (ref == "D2") ancien, p[[1L]]), x, fixed = TRUE), p[[2L]]); on.exit(unlink(f))
    tryCatch(engine_lire_xlsx(f), error = identity)
  }
  FORMES721 <- list("\t" = c("&#9;", "&#0009;", "&#x9;", "&#x09;"), "\n" = c("&#10;", "&#00010;", "&#xA;", "&#x0a;"))
  # Meme tableau et meme interpretation que le caractere en clair, pour chaque forme.
  pareil721 <- function(place, ref, gabarit, juge) all(vapply(names(FORMES721), function(ch) {
    clair <- lire721(place, ref, sub("@", ch, gabarit, fixed = TRUE)); v <- if (is.data.frame(clair)) engine_lire_donnees_csv(clair)
    isTRUE(juge(clair, v, ch)) && all(vapply(FORMES721[[ch]], function(r) {
      d <- lire721(place, ref, sub("@", r, gabarit, fixed = TRUE))
      identical(d, clair) && identical(engine_lire_donnees_csv(d), v) }, NA)) }, NA))
  for (pl in names(PLACES721)) {
    verifier(sprintf("xlsx (#721, %s) : en-tete xt precede ou suivi de la reference, en-tete t suivi : tableau et series identical() a ceux du caractere en clair, xt lu", pl),
             all(vapply(list(c("B1", "@xt"), c("B1", "xt@"), c("A1", "t@")), function(k)
               pareil721(pl, k[1L], k[2L], function(d, v, ch) identical(names(d), c("t", "xt", "yt")) && v$ok && identical(v$xt, x)), NA)))
    verifier(sprintf("xlsx (#721, %s) : en-tete coupe x@t : meme refus en aval que le caractere en clair (colonne \"x t\", xt manquante)", pl),
             pareil721(pl, "B1", "x@t", function(d, v, ch) identical(names(d)[2L], "x t") && !v$ok && any(grepl("manquante(s) : xt", v$erreurs, fixed = TRUE))))
    verifier(sprintf("xlsx (#721, %s) : valeur 104.2 suivie de la reference, ou coupee 10@4.2 : meme lecture (104.2), meme refus en aval que le caractere en clair", pl),
             pareil721(pl, "B2", "104.2@", function(d, v, ch) v$ok && identical(v$xt[1L], 104.2)) &&
               pareil721(pl, "B2", "10@4.2", function(d, v, ch) !v$ok && any(grepl("numeriques (colonne xt : ligne(s) de donnees 1)", v$erreurs, fixed = TRUE))))
    verifier(sprintf("xlsx (#721, %s) : note de deux lignes : texte lu avec son caractere, series inchangees", pl),
             pareil721(pl, "D2", "deux@lignes", function(d, v, ch) identical(d[[4L]][1L], paste0("deux", ch, "lignes")) && v$ok && identical(v$xt, x)))
    verifier(sprintf("xlsx (#721, %s) : &#13;, &#xD;, &#11;, &#X0A;, &#X9;, &#8232;, &#12288;, &#65279;, &#48; et &#32; toujours refuses, meme a cote de &#10; admis ; motif limite a la reference refusee", pl),
             all(vapply(c("&#13;", "&#xD;", "&#11;", "&#X0A;", "&#X9;", "&#8232;", "&#12288;", "&#65279;", "&#48;", "&#32;"), function(r) {
               e <- lire721(pl, "D2", paste0("a&#10;b", r, "c"))
               inherits(e, "usp_refus_lecture") && grepl(sprintf("numerique (%s : %s) ;", if (pl %in% c("partagee", "enrichie")) "chaine no 0" else "D2", r), conditionMessage(e), fixed = TRUE) }, NA)))
  }
  verifier("xlsx (#721) : note de deux lignes dans la seconde feuille, ou en-tete de note sur deux lignes dans la feuille lue, ecrits par reference : series lues ; ligne 1 faite de &#10; et &#9; : MOTIF_LIGNE1_VIDE, comme en clair",
           local({ lire <- function(f) { on.exit(unlink(f)); tryCatch(engine_lire_xlsx(f), error = identity) }
                   deux <- lire(classeur487(list(list(nom = "D", fichier = "sheet1.xml", xml = ent574e(en487("B1", "<t>xt</t>"))),
                                                 list(nom = "Notes", fichier = "sheet2.xml", xml = ligne487(1, ps487("A1", 0)))), shared = "<si><t>deux&#10;lignes&#9;fin</t></si>"))
                   note <- lire(feuille575(sub("</row>", paste0(ps487("D1", 0), "</row>"), ent574e(en487("B1", "<t>xt</t>")), fixed = TRUE), "<si><t>note&#10;interne</t></si>"))
                   vide <- lapply(c("&#10;", "\n"), function(ch) lire(feuille575(paste0(ligne487(1, c(en487("A1", paste0("<t>", ch, "</t>")), str606("B1", sub("10", "9", ch)))),
                                                                                         ligne487(2, nb487("A2", 1))), NULL)))
                   identical(engine_lire_donnees_csv(deux)$xt, x) && identical(engine_lire_donnees_csv(note)$xt, x) && identical(names(note)[4L], "note interne") &&
                     all(vapply(vide, function(e) inherits(e, "usp_refus_lecture") && identical(conditionMessage(e), MOTIF_LIGNE1_VIDE), NA)) }))
  verifier("xlsx (#721) : cellule nombre <v>104.2&#10;</v> et indice de chaine <v>0&#9;</v> : refus de R8 inchange (contenus non vises)",
           local({ m <- function(xml, ss = NULL) { f <- feuille575(ser574(xml), ss); on.exit(unlink(f)); conditionMessage(tryCatch(engine_lire_xlsx(f), usp_refus_lecture = identity)) }
                   grepl("n'est pas ecrite comme un nombre decimal (B2 : 104.2&#10;)", m(nb487("B2", "104.2&#10;")), fixed = TRUE) &&
                     grepl("B2 : indice de chaine non entier", m('<c r="B2" t="s"><v>0&#9;</v></c>', "<si><t>11.5</t></si>"), fixed = TRUE) }))

  # --- #602, etape 3b d'A1 : fins de ligne litterales normalisees a l'entree
  # de chaque partie lue (XML 1.0, 2.11 : "\r\n", puis tout "\r" isole, lus
  # "\n"), avant le decodage des references (&#13; decode reste un retour
  # chariot). Avant : "a\r\nb" et "c\rd" lus tels quels. Les octets 0x0D du
  # texte sont poses par retoucher574() (writeBin), non par writeLines() :
  # ils sont les memes sous Windows.
  cr602 <- function(f, ...) { r <- list(...); for (k in seq_along(r)) f <- retoucher574(f, names(r)[k], r[[k]][1L], charToRaw(r[[k]][2L])); f }
  verifier("xlsx (#602, XML 1.0 2.11) : .xml_fins_de_ligne() : \"\\r\\n\", puis \"\\r\" isole, rendus \"\\n\" ; texte sans \"\\r\" rendu identique ; marque UTF-8 gardee",
           identical(.xml_fins_de_ligne("a\r\nb"), "a\nb") && identical(.xml_fins_de_ligne("c\rd"), "c\nd") &&
             identical(.xml_fins_de_ligne("e\r\r\nf\n\rg\r"), "e\n\nf\n\ng\n") &&
             identical(.xml_fins_de_ligne("h\n\ti &#13;"), "h\n\ti &#13;") &&
             identical(Encoding(.xml_fins_de_ligne("\u00e9\r\n")), "UTF-8") && identical(.xml_fins_de_ligne("\u00e9\r\n"), "\u00e9\n"))
  verifier("xlsx (#602, XML 1.0 2.11) : chaine en ligne portant une fin de ligne litterale \"a<CR><LF>b\", \"c<CR>d\", \"e<CR><CR><LF>f<LF><CR>g\" : lue \"a\\nb\", \"c\\nd\", \"e\\n\\nf\\n\\ng\" (avant : \"\\r\" garde)",
           local({ f <- feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>note</t>"))),
                                          ligne487(2, c(nb487("A2", 1), en487("B2", "<t>P602a</t>"))),
                                          ligne487(3, c(nb487("A3", 2), en487("B3", "<t>P602b</t>"))),
                                          ligne487(4, c(nb487("A4", 3), en487("B4", "<t>P602c</t>")))), NULL)
                   f <- cr602(f, "xl/worksheets/sheet1.xml" = c("P602a", "a\r\nb"))
                   f <- cr602(f, "xl/worksheets/sheet1.xml" = c("P602b", "c\rd"))
                   f <- cr602(f, "xl/worksheets/sheet1.xml" = c("P602c", "e\r\r\nf\n\rg"))
                   r <- chemins483(f, lire487)
                   tous487(r, function(d) is.data.frame(d) && identical(names(d), c("t", "note")) &&
                             identical(d$note, c("a\nb", "c\nd", "e\n\nf\n\ng")) && identical(as.numeric(d$t), c(1, 2, 3))) }))
  verifier("xlsx (#602, XML 1.0 2.11) : chaine partagee portant une fin de ligne litterale (\"a<CR><LF>b\" ; \"c<CR>\" puis \"d\" en segments <r>) : lue \"a\\nb\", \"c\\nd\" (avant : \"\\r\" garde)",
           local({ f <- feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>note</t>"))),
                                          ligne487(2, c(nb487("A2", 1), ps487("B2", 0L))),
                                          ligne487(3, c(nb487("A3", 2), ps487("B3", 1L)))),
                                   "<si><t>P602d</t></si><si><r><rPr><b/></rPr><t>P602e</t></r><r><t>d</t></r></si>")
                   f <- cr602(f, "xl/sharedStrings.xml" = c("P602d", "a\r\nb"))
                   f <- cr602(f, "xl/sharedStrings.xml" = c("P602e", "c\r"))
                   r <- chemins483(f, lire487)
                   tous487(r, function(d) is.data.frame(d) && identical(d$note, c("a\nb", "c\nd"))) }))
  # Le <v> d'une cellule t="str" est du texte de la feuille, normalise a
  # l'entree comme le reste, avant son decodage (#606).
  verifier("xlsx (#602, XML 1.0 2.11) : <v> d'une cellule t=\"str\" portant \"a<CR><LF>b\" : lu \"a\\nb\" (avant : \"a\\r\\nb\")",
           local({ f <- feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>note</t>"))),
                                          ligne487(2, c(nb487("A2", 1), '<c r="B2" t="str"><v>P602f</v></c>'))), NULL)
                   r <- chemins483(cr602(f, "xl/worksheets/sheet1.xml" = c("P602f", "a\r\nb")), lire487)
                   tous487(r, function(d) is.data.frame(d) && identical(d$note, "a\nb")) }))
  # Ordre : normalisation de la partie (.xlsx_texte()) puis decodage
  # (.xml_textes()) ; &#13; et &#xD; ne sont pas des octets 0x0D et restent
  # des retours chariot. Decoder d'abord aurait rendu "a\nb\nc\nd\ne" ; ne pas
  # normaliser, "a\rb\r\nc\rd\r\ne". Mesure sur la chaine d'analyse, la
  # reference &#13; etant refusee dans tout le classeur (D-S1-23, test
  # suivant).
  verifier("xlsx (#602, XML 1.0 2.11 et 4.4.2) : partie lue par .xlsx_texte() puis .xml_textes() : <is> et <si> \"a&#13;b<CR><LF>c<CR>d&#xD;&#xA;e\" lus \"a\\rb\\nc\\nd\\r\\ne\" (references decodees apres la normalisation)",
           local({ d <- tempfile("p602_"); dir.create(d); on.exit(unlink(d, recursive = TRUE))
                   brut <- "a&#13;b\r\nc\rd&#xD;&#xA;e"
                   writeBin(charToRaw(paste0("<is><t>", brut, "</t></is>")), file.path(d, "is.xml"))
                   writeBin(charToRaw(paste0("<si><r><rPr><b/></rPr><t>", brut, "</t></r></si>")), file.path(d, "si.xml"))
                   identical(.xml_textes(.xlsx_texte(d, "is.xml")), "a\rb\nc\nd\r\ne") &&
                     identical(.xml_textes(.xlsx_texte(d, "si.xml")), "a\rb\nc\nd\r\ne") }))
  verifier("xlsx (#602) : &#13; suivi d'une fin de ligne litterale, en chaine en ligne et en chaine partagee : refus inchange (D-S1-23), reference citee telle qu'ecrite",
           local({ fe <- feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>note</t>"))),
                                           ligne487(2, c(nb487("A2", 1), en487("B2", "<t>P602g</t>")))), NULL)
                   fs <- feuille575(paste0(ligne487(1, c(en487("A1", "<t>t</t>"), en487("B1", "<t>note</t>"))),
                                           ligne487(2, c(nb487("A2", 1), ps487("B2", 0L)))), "<si><t>P602h</t></si>")
                   rb574(cr602(fe, "xl/worksheets/sheet1.xml" = c("P602g", "a&#13;\r\nb")), texte574e(fe574e, "B2 : &#13;")) &&
                     rb574(cr602(fs, "xl/sharedStrings.xml" = c("P602h", "a&#xD;\r\nb")), texte574e(ss574e, "chaine no 0 : &#xD;")) }))
} else cat("  [saute] lignes et colonnes vides (#483), lecture xlsx : commande zip indisponible\n")

## --- CSV dont la ligne 1 ne porte que des separateurs (#522, extension aux CSV)
# Decision du mainteneur du 12/11/2026 : un CSV dont la ligne 1 ne contient
# que des separateurs (",,,,,") est refuse avec le texte du classeur, motif
# "erreurs" d'engine_lire_donnees_csv() et d'engine_lire_triangle()
# (.ligne1_sans_valeur()). Lecture par engine_lire_csv().
lire_csv522 <- function(txt) {
  f <- tempfile(fileext = ".csv"); on.exit(unlink(f))
  writeBin(charToRaw(enc2utf8(txt)), f)
  engine_lire_csv(f)
}
MOTIF522 <- "Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus ; supprimer la ou les lignes vides au-dessus de l'en-tete."
tri522 <- "i,j0,j1,j2,j3,j4\n0,100,150,170,180,185\n1,110,160,180,190,\n2,120,170,190,,\n3,130,180,,,\n4,140,,,,\n"
ser522 <- "t,xt,yt\n1,10,2\n2,11,2\n3,12,3\n4,13,3\n5,14,4\n"
num522 <- "100,150,170,180,185\n110,160,180,190,\n120,170,190,,\n130,180,,,\n140,,,,\n"
refuse522 <- function(df) identical(engine_lire_donnees_csv(df)$erreurs, MOTIF522) &&
  identical(engine_lire_triangle(df)$erreurs, MOTIF522) && !engine_lire_triangle(df)$ok
verifier("CSV (#522) : ligne 1 \",,,\" au-dessus d'un en-tete texte (series t,xt,yt ; triangle i,j0..) : refus au texte du classeur, series et triangle",
         refuse522(lire_csv522(paste0(",,\n", ser522))) && refuse522(lire_csv522(paste0(",,,,,\n", tri522))) &&
           identical(MOTIF522, MOTIF_LIGNE1_VIDE))
verifier("CSV (#522) : ligne 1 \",,,\" au-dessus d'un en-tete numerique (0,1,2,3,4) ou d'un triangle sans en-tete : refus (auparavant triangle non carre, ou triangle accepte) ; ligne 1 d'un separateur de plus que les autres : refusee des la lecture (#717)",
         refuse522(lire_csv522(paste0(",,,,\n0,1,2,3,4\n", num522))) && refuse522(lire_csv522(paste0(",,,,\n", num522))) &&
           grepl("la ligne 1 du fichier compte 6 valeur(s)", tryCatch(lire_csv522(paste0(",,,,,\n0,1,2,3,4\n", num522)),
                                                                     usp_refus_lecture = conditionMessage), fixed = TRUE))
verifier("CSV (#522) : ligne 1 \",,,\" avec BOM, de blancs \" , , \" ou de guillemets vides : meme refus",
         refuse522(lire_csv522(paste0("﻿,,\n", ser522))) && refuse522(lire_csv522(paste0(" , , \n", ser522))) &&
           refuse522(lire_csv522(paste0('"","",""\n', ser522))))
verifier("CSV (#522, option (b)) : en-tetes cites faits seulement de blancs [[:space:]] (\" \", TAB) : meme refus ; en-tetes faits d'une espace insecable (hors [[:space:]] sous C.UTF-8) : en-tetes reels, pas ce refus",
         refuse522(lire_csv522(paste0('" "," "," "\n', ser522))) &&
           refuse522(lire_csv522(paste0('"\t","  ",""\n', ser522))) &&
           !identical(engine_lire_triangle(lire_csv522(paste0('" "," "," "," "," "\n', num522)))$erreurs, MOTIF522))
verifier("CSV (#522) : ligne 1 \",,,\" sans aucune valeur dessous : pas ce refus (tableau vide : \"Fichier vide ou illisible comme tableau.\")",
         identical(engine_lire_donnees_csv(lire_csv522(",,\n"))$erreurs, "Fichier vide ou illisible comme tableau.") &&
           identical(engine_lire_triangle(lire_csv522(",,\n,,\n"))$erreurs, "Fichier vide ou illisible comme tableau."))
m522 <- as.matrix(utils::read.csv(text = tri522))[, -1]; dimnames(m522) <- NULL
x522 <- as.data.frame(m522); names(x522) <- paste0("X", 1:5)
verifier("CSV (#522) : pas de faux refus : series xt,yt sans t ; triangle i,j0.. ; en-tete \"i\" suivi d'en-tetes vides ; matrice sans noms et noms generes V<k> / X<k>",
         isTRUE(engine_lire_donnees_csv(lire_csv522(sub("t,xt,yt", "xt,yt", gsub("\n[0-9],", "\n", ser522))))$ok) &&
           isTRUE(engine_lire_triangle(lire_csv522(tri522))$ok) &&
           isTRUE(engine_lire_triangle(lire_csv522(sub("i,j0,j1,j2,j3,j4", "i,,,,,", tri522)))$ok) &&
           isTRUE(engine_lire_triangle(m522)$ok) && isTRUE(engine_lire_triangle(as.data.frame(m522))$ok) &&
           isTRUE(engine_lire_triangle(x522)$ok))
verifier("CSV (#522) : motifs LE-02, LE-03 et LE-13 inchanges (en-tete y, ligne vide sous l'en-tete, cellule non numerique)",
         grepl("^Colonne\\(s\\) manquante\\(s\\) : yt\\.", engine_lire_donnees_csv(lire_csv522("t,xt,y\n1,2,3\n"))$erreurs) &&
           grepl("^Ligne\\(s\\) vide\\(s\\) en tete, sous l'en-tete",
                 engine_lire_donnees_csv(lire_csv522(paste0("t,xt,yt\n,,\n", sub("^[^\n]*\n", "", ser522))))$erreurs) &&
           identical(engine_lire_triangle(lire_csv522(sub("185", "xyz", tri522)))$erreurs,
                     "Cellule(s) non numerique(s) en (i = 0, j = 4) (i : annee d'accident, j : annee de developpement)."))

## --- Colonnes presentes : caracteres echappes, noms absents cites "(vide)" (#522)
# Liste des en-tetes de engine_lire_donnees_csv() ecrite par .echapper_texte() :
# caracteres de controle ecrits \001, \t, \n, \033, blancs et controles non
# ASCII \uXXXX, octet 0x89 declare Latin-1 lu comme Windows-1252 (U+2030),
# octet 0x81 declare Latin-1 lu U+0081 et ecrit \u0081 (table fixe, #588) ;
# nom que
# .entete_absent() juge absent ("", NA, "X<k>" ou "V<k>" a sa position) cite
# "(vide)".
cols522 <- function(noms) {
  d <- as.data.frame(matrix("1", 1L, length(noms)), stringsAsFactors = FALSE)
  names(d) <- noms
  r <- engine_lire_donnees_csv(d)
  sub("^.*Colonnes presentes : (.*)\\.$", "\\1", r$erreurs)
}
octet89_522 <- rawToChar(as.raw(c(0x61, 0x89, 0x62)))          # "a<89>b", encodage non declare
latin1_522 <- octet89_522; Encoding(latin1_522) <- "latin1"    # declare Latin-1
verifier("Colonnes presentes (#522) : caracteres de controle ASCII ecrits \\001, \\t, \\n, \\033, sans guillemets",
         identical(cols522(c("a\001b", "x\tt\n", "y\033[31mt")), "a\\001b, x\\tt\\n, y\\033[31mt") &&
           identical(cols522(c("a\\b", "q\"r", "d\ref")), "a\\\\b, q\"r, d\\ref"))
# Octet 0x89 declare Latin-1 (ou non declare, en locale UTF-8, ou
# .declarer_latin1() le declare) : .vers_utf8() le lit comme Windows-1252,
# U+2030 (pour mille), caractere imprimable cite tel quel, et non comme le
# controle U+0089 ; 0xA0 devient l'espace insecable (ecrite \u00a0) ; 0x81,
# sans caractere en Windows-1252, devient le controle U+0081, ecrit \u0081
# sous toute plateforme (table fixe, #588, decision D-S1-7 du mainteneur ;
# avant : "<81>" sous Linux, \u0081 sous Windows). Le controle U+0089 lui-meme,
# en UTF-8 valide, est ecrit \u0089.
l1_522 <- function(b) { x <- rawToChar(as.raw(c(0x61, b, 0x62))); Encoding(x) <- "latin1"; x }
verifier("Colonnes presentes (#522, #588) : octet 0x89 declare Latin-1 lu comme Windows-1252 (U+2030, cite tel quel), 0xA0 ecrit \\u00a0, 0x81 ecrit \\u0081 ; \"e\" accentue inchange",
         identical(cols522(c(latin1_522, "ann\u00e9e", "x")), "a\u2030b, ann\u00e9e, x") &&
           identical(cols522(c(l1_522(0xa0), l1_522(0x81), l1_522(0xe9))), "a\\u00a0b, a\\u0081b, a\u00e9b") &&
           (!isTRUE(l10n_info()[["UTF-8"]]) ||
              identical(cols522(c(octet89_522, "x", "y")), "a\u2030b, x, y")))
verifier("Colonnes presentes (#522) : controle C1 U+0089 en UTF-8 valide ecrit \\u0089",
         identical(cols522(c("a\u0089b", "x", "y")), "a\\u0089b, x, y"))
verifier("Colonnes presentes (#522) : blancs, controles et caracteres de format non ASCII ecrits \\uXXXX (\\UXXXXXXXX au-dela de U+FFFF)",
         identical(cols522(c("a\u00a0b", "a\u200bb", "\u2028")), "a\\u00a0b, a\\u200bb, \\u2028") &&
           identical(cols522(c(intToUtf8(0xE0001), "\u00e9", "x")), "\\U000e0001, \u00e9, x"))
verifier("Colonnes presentes (#522) : nom absent cite \"(vide)\" (\"\", NA, \"X<k>\" et \"V<k>\" a leur position), nom reel \"X5\" ou \"V1\" hors position garde ; tous les noms \"\" : refus de la ligne 1 (extension aux CSV)",
         identical(cols522(c("Export ACME", "", NA)), "Export ACME, (vide), (vide)") &&
           identical(cols522(c("t", "X2", "V3")), "t, (vide), (vide)") &&
           identical(cols522(c("t", "X5", "V1")), "t, X5, V1") &&
           identical(cols522(c("", NA, "X3")), "(vide), (vide), (vide)") &&
           identical(cols522(c("", "", "")), MOTIF_LIGNE1_VIDE))
verifier("Colonnes presentes (#522) : en-tete a controle et nom absent dans la meme liste ; motif UTF-8 valide",
         {
           r <- engine_lire_donnees_csv(setNames(data.frame("1", "2", "3", stringsAsFactors = FALSE),
                                                 c("x\001", "", latin1_522)))
           validUTF8(r$erreurs) && contient(r$erreurs, "Colonnes presentes : x\\001, (vide), a\u2030b.")
         })
# Fonction partagee : avec guillemets, la forme de citer() de mw_valider_triangle()
verifier(".echapper_texte() (#522) : guillemets = TRUE rend la forme de citer() (guillemet echappe \\\", blancs non ASCII \\uXXXX), FALSE la meme sans guillemets",
         identical(.echapper_texte(c("a\"b\t", "2022\u00a0", "x"), guillemets = TRUE),
                   c("\"a\\\"b\\t\"", "\"2022\\u00a0\"", "\"x\"")) &&
           identical(.echapper_texte(c("a\"b\t", "2022\u00a0", "x")), c("a\"b\\t", "2022\\u00a0", "x")))

## --- Chaine declaree Latin-1 : table fixe de .vers_utf8() (#588) -----------
# Decisions D-S1-7 et D-S1-8 du mainteneur (avis amont d'actuary, par. 7) :
# une chaine declaree Latin-1 est ramenee en UTF-8 par une table fixe,
# independante de la plateforme et de la locale. Octets 0x80-0x9F : les 27
# positions definies en Windows-1252, et U+0081, U+008D, U+008F, U+0090,
# U+009D pour les cinq autres (forme de R sous Windows ; R sous Linux les
# ecrit "<81>"... en texte ASCII). Table attendue ecrite ici independamment
# de CP_WINDOWS_1252_80_9F : elle la fige.
table588 <- c(0x20AC, 0x0081, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021,
              0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x008D, 0x017D, 0x008F,
              0x0090, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
              0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x009D, 0x017E, 0x0178)
indefinis588 <- c(0x81, 0x8D, 0x8F, 0x90, 0x9D)
# Point de code attendu de l'octet b (0x80-0xFF) d'une chaine declaree Latin-1
cp588 <- function(b) if (b <= 0x9F) table588[b - 0x7F] else b
verifier(".vers_utf8() (#588) : table 0x80-0x9F complete (32 positions), chaine rendue UTF-8 declaree, NA conserve",
         identical(CP_WINDOWS_1252_80_9F, as.integer(table588)) &&
           all(vapply(0x80:0x9F, function(b) {
             u <- .vers_utf8(l1_522(b))
             identical(utf8ToInt(u), as.integer(c(0x61, cp588(b), 0x62))) && Encoding(u) == "UTF-8"
           }, NA)) &&
           identical(.vers_utf8(c(NA, l1_522(0x81))), c(NA, "a\u0081b")))
# Les 27 positions definies sont celles que rend la conversion de R (toute
# plateforme) ; les cinq autres, celles de R sous Windows, ou "<xx>" sous
# Linux. 0xA0-0xFF : identiques a enc2utf8() (U+00A0-U+00FF).
verifier(".vers_utf8() (#588) : identique a enc2utf8() hors des cinq octets sans caractere en Windows-1252",
         all(vapply(0x80:0xFF, function(b) {
           r <- enc2utf8(l1_522(b))
           if (b %in% indefinis588) identical(r, intToUtf8(c(0x61, b, 0x62))) ||
             identical(r, sprintf("a<%02x>b", b))
           else identical(.vers_utf8(l1_522(b)), r)
         }, NA)))
verifier(".echapper_texte() (#588) : cinq octets sans caractere en Windows-1252 ecrits \\u0081, \\u008d, \\u008f, \\u0090, \\u009d, avec ou sans guillemets",
         identical(.echapper_texte(vapply(indefinis588, l1_522, "")),
                   c("a\\u0081b", "a\\u008db", "a\\u008fb", "a\\u0090b", "a\\u009db")) &&
           identical(.echapper_texte(l1_522(0x81), guillemets = TRUE), "\"a\\u0081b\""))
# Independance a la locale : .echapper_texte() sur les 128 octets 0x80-0xFF
# declares Latin-1, dans un sous-processus Rscript lance sous LC_ALL = C puis
# C.UTF-8 ; attendu : le texte que rend .echapper_texte() pour la chaine UTF-8
# des points de code de la table. Le fils ecrit les points de code (ASCII
# seul, sans dependance a l'encodage de sortie) et son mode UTF-8 : une
# locale indisponible (mode UTF-8 autre que prevu) est signalee [saute].
fils588 <- tempfile("fils588_", fileext = ".R")
writeLines(c(
  "a <- commandArgs(TRUE)",
  "source(file.path(a[1], \"R\", \"charger_moteur.R\"))",
  "charger_moteur(file.path(a[1], \"R\", \"engine.R\"))",
  "cat(\"UTF8=\", isTRUE(l10n_info()[[\"UTF-8\"]]), \"\\n\", sep = \"\")",
  "for (b in 0x80:0xFF) { x <- rawToChar(as.raw(c(0x61, b, 0x62))); Encoding(x) <- \"latin1\"",
  "  cat(\"CP=\", paste(utf8ToInt(.echapper_texte(x)), collapse = \" \"), \"\\n\", sep = \"\") }"), fils588)
attendu588 <- vapply(0x80:0xFF, function(b)
  paste(utf8ToInt(.echapper_texte(intToUtf8(c(0x61, cp588(b), 0x62)))), collapse = " "), "")
locale588 <- function(loc) {
  ancien <- Sys.getenv("LC_ALL", unset = NA)
  Sys.setenv(LC_ALL = loc)
  on.exit(if (is.na(ancien)) Sys.unsetenv("LC_ALL") else Sys.setenv(LC_ALL = ancien))
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                  shQuote(c(fils588, normalizePath(RACINE, winslash = "/"))),
                                  stdout = TRUE, stderr = TRUE, timeout = 120))
  statut <- attr(out, "status")
  list(utf8 = sub("^UTF8=", "", grep("^UTF8=", out, value = TRUE)),
       cp = sub("^CP=", "", grep("^CP=", out, value = TRUE)),
       # Sortie brute si le fils s'est arrete sur une erreur, NULL sinon (#706).
       erreur = if (!is.null(statut) || length(grep("^UTF8=", out)) != 1L) paste(out, collapse = " | "))
}
for (loc588 in c("C", "C.UTF-8")) {
  r588 <- locale588(loc588)
  if (!is.null(r588$erreur)) {
    verifier(sprintf(".echapper_texte() (#588) : le processus fils sous LC_ALL = %s s'execute sans erreur", loc588),
             r588$erreur)
    next
  }
  if (!identical(r588$utf8, if (loc588 == "C") "FALSE" else "TRUE")) {
    cat(sprintf("  [saute] .echapper_texte() sous LC_ALL = %s (#588) : locale indisponible\n", loc588))
    next
  }
  verifier(sprintf(".echapper_texte() (#588) : 128 octets 0x80-0xFF declares Latin-1, meme texte sous LC_ALL = %s qu'attendu par la table", loc588),
           identical(r588$cp, attendu588))
}
unlink(fils588)
# D-S1-8 : mw_valider_triangle() compare les noms de ligne apres .vers_utf8().
# Avant : sous Linux, un nom Latin-1 "a\x81b" et un nom ASCII "a<81>b"
# etaient tous deux lus "a<81>b" et juges en double (triangle refuse a tort ;
# constat hors perimetre n. 1 de l'avis amont d'actuary). Le meme nom en
# Latin-1 et en UTF-8 ("a" U+0081 "b") devient un doublon sous Linux (deja
# juge tel sous Windows ; D-S1-30), cite \u0081.
noms588 <- function(n1, n2) { m <- triangle(5); rownames(m) <- c(n1, n2, "2", "3", "4"); mw_valider_triangle(m) }
verifier("mw_valider_triangle() (#588, D-S1-8) : nom Latin-1 a octet sans caractere en Windows-1252 et nom ASCII \"a<xx>b\" : pas de doublon, triangle accepte",
         all(vapply(indefinis588, function(b) {
           r <- noms588(l1_522(b), sprintf("a<%02x>b", b))
           isTRUE(r$ok) && !length(r$erreurs)
         }, NA)))
verifier("mw_valider_triangle() (#588, D-S1-8) : meme nom en Latin-1 et en UTF-8 (U+0081) : doublon cite \\u0081",
         {
           r <- noms588(l1_522(0x81), "a\u0081b")
           !isTRUE(r$ok) && identical(r$erreurs,
             "Annee d'accident en double : \"a\\u0081b\" (annees d'accident i = 0 et i = 1).")
         })

## --- Colonne i du triangle, colonne t et en-tetes en double des series (#555)
# Decisions du mainteneur 1, 2 et 5 a 10 du 12/11/2026 ; textes d'actuary
# (docs/revues/20261112-avis-amont-k3b/), verifies ici mot pour mot.
# Chemin CSV : lecture par engine_lire_csv() (en-tetes tels
# quels ; read.csv retire les blancs d'un en-tete non cite, d'ou les
# en-tetes cites "\" i \"" ci-dessous). Chemin classeur : ecrivain interne,
# puis engine_lire_xlsx() (jusqu'a #604, aussi par openxlsx s'il etait
# installe : parite, decision 10).
liste555 <- function(k) paste0(paste(utils::head(k, 5), collapse = ", "),
                               if (length(k) > 5) sprintf(" et %d autre(s)", length(k) - 5) else "")
H1_I555 <- function(cols, ents) sprintf(paste0("En-tete de la colonne i present plusieurs fois (colonnes %s, d'en-tetes %s) : ",
  "la colonne i, facultative, porte l'annee d'accident de chaque ligne et ne peut figurer qu'une fois ",
  "(en-tete i ou I, blancs de bord ignores) ; retirer ou renommer la colonne en trop."), liste555(cols), liste555(ents))
H1_T555 <- function(cols, ents) sprintf(paste0("En-tete de la colonne t present plusieurs fois (colonnes %s, d'en-tetes %s) : ",
  "la colonne t, facultative, porte l'annee de chaque ligne et ne peut figurer qu'une fois ",
  "(en-tete t ou T, blancs de bord ignores) ; retirer ou renommer la colonne en trop."), liste555(cols), liste555(ents))
DUP555 <- function(nom, cols) sprintf(paste0("En-tete %s present plusieurs fois (colonnes %s) : la colonne %s ne peut ",
  "figurer qu'une fois ; retirer ou renommer la colonne en trop."), nom, liste555(cols), nom)
V1_555 <- function(k) sprintf(paste0("Colonne i incomplete (ligne(s) de donnees %s sans valeur) : la colonne i, ",
  "facultative, numerote les annees d'accident ; la renseigner pour chaque ligne, ou la retirer."), liste555(k))
V2_555 <- function(k) sprintf(paste0("Colonne i non entiere ou non numerique (ligne(s) de donnees %s) : la colonne i, ",
  "facultative, numerote les annees d'accident par des entiers ; la corriger, ou la retirer."), liste555(k))
V3_555 <- function(k) sprintf(paste0("Colonne i a valeurs repetees (ligne(s) de donnees %s) : chaque ligne est une ",
  "annee d'accident distincte ; corriger la colonne i, ou la retirer."), liste555(k))
V4_555 <- function(k) sprintf(paste0("Colonne i non croissante (ligne(s) de donnees %s) : les annees d'accident sont ",
  "lues dans l'ordre des lignes, de la plus ancienne a la plus recente ; ordonner les lignes selon la ",
  "colonne i, ou la corriger."), liste555(k))
V5_555 <- function(paires) sprintf(paste0("Colonne i non consecutive (entre les lignes de donnees %s) : annee d'accident ",
  "manquante presumee ; le triangle de l'annexe XVII, section D, porte les montants de chaque annee ",
  "d'accident, numerotees par des nombres consecutifs de 0 a I (D(1), D(3)(a) et (b)). Renseigner l'annee ",
  "d'accident manquante, ou corriger la colonne i."), liste555(paires))
MANQ555 <- function(manq, pres) sprintf(paste0("Colonne(s) manquante(s) : %s. Colonnes attendues : t, xt, yt ",
  "(format d'export de l'application). Colonnes presentes : %s."), manq, pres)
# Lignes CSV -> data.frame lu comme par l'application
csv555 <- function(lignes) {
  f <- tempfile(fileext = ".csv"); on.exit(unlink(f)); writeLines(lignes, f)
  engine_lire_csv(f)
}
# Triangle n x n en lignes CSV ; icol : valeurs de la colonne i (NULL : sans
# colonne i), nom_i son en-tete ; extra : colonne ajoutee a droite.
tri555 <- function(icol = NULL, nom_i = "i", n = 6, extra = NULL) {
  m <- matrix("", n, n)
  for (a in 1:n) for (b in 1:(n - a + 1)) m[a, b] <- format(100 * 1.3^(b - 1) + a)
  ent <- paste0("j", 0:(n - 1)); corps <- apply(m, 1, paste, collapse = ",")
  if (!is.null(icol)) { ent <- c(nom_i, ent); corps <- paste(icol, corps, sep = ",") }
  if (!is.null(extra)) { ent <- c(ent, extra$nom); corps <- paste(corps, extra$val, sep = ",") }
  c(paste(ent, collapse = ","), corps)
}
ser555 <- function(ent, cols) c(paste(ent, collapse = ","), apply(do.call(cbind, cols), 1, paste, collapse = ","))
X555 <- c(3, 1, 2, 4, 5); XT555 <- c(103, 101, 102, 104, 105); YT555 <- c(63, 61, 62, 64, 65)
lt555 <- function(lignes) engine_lire_triangle(csv555(lignes))
ls555 <- function(lignes) engine_lire_donnees_csv(csv555(lignes))

verifier("Colonne i (#555) : nom de colonne NA traite comme un en-tete absent, sans erreur R (colonne de donnees, colonne vide de bord, colonne de series en surnombre)",
         {
           d <- csv555(tri555()); d2 <- d; names(d2)[3] <- NA; d3 <- d; names(d3)[3] <- ""
           e <- cbind(d, x = ""); names(e)[ncol(e)] <- NA
           s <- csv555(ser555(c("t", "xt", "yt"), list(1:5, 101:105, 61:65))); s2 <- cbind(s, z = "a"); names(s2)[4] <- NA
           r0 <- engine_lire_triangle(d)
           isTRUE(r0$ok) && identical(engine_lire_triangle(d2), engine_lire_triangle(d3)) &&
             identical(engine_lire_triangle(d2)$triangle, r0$triangle) &&
             identical(engine_lire_triangle(e), r0) &&
             identical(engine_lire_donnees_csv(s2), engine_lire_donnees_csv(s))
         })
verifier("Colonne i (#555) : en-tete i en double (i + i, i + I, i + \" i \") refuse par H1 seul, en-tetes cites tels que recus",
         identical(lt555(tri555(1:6, extra = list(nom = "i", val = 1:6)))$erreurs, H1_I555(c(1, 8), c("i", "i"))) &&
           identical(lt555(tri555(1:6, extra = list(nom = "I", val = 1:6)))$erreurs, H1_I555(c(1, 8), c("i", "I"))) &&
           identical(lt555(tri555(1:6, extra = list(nom = "\" i \"", val = 1:6)))$erreurs, H1_I555(c(1, 8), c("i", " i "))) &&
           identical(lt555(tri555(c(1, 1:5), extra = list(nom = "I", val = 1:6)))$erreurs, H1_I555(c(1, 8), c("i", "I"))))
verifier("Colonne i (#555) : en-tete I seul, ou \" i \" (CSV, en-tete cite) accepte, triangle identique a celui de l'en-tete i",
         {
           r0 <- lt555(tri555(1:6))
           isTRUE(r0$ok) && identical(lt555(tri555(1:6, "I")), r0) && identical(lt555(tri555(1:6, "\" i \"")), r0) &&
             identical(r0$triangle, lt555(tri555())$triangle)
         })
verifier("Colonne i (#555) : depart libre (0, 1, annee civile, valeur negative) accepte, triangle identique a celui sans colonne i",
         {
           r0 <- lt555(tri555())
           isTRUE(r0$ok) && all(vapply(list(0:5, 1:6, 2015:2020, -3:2), function(v) identical(lt555(tri555(v)), r0), logical(1)))
         })
verifier("Colonne i (#555) : V1 (vides) et V2 (texte, non entier, Inf) cumules, textes fixes",
         identical(lt555(tri555(c(1, "", 3:6)))$erreurs, V1_555(2)) &&
           identical(lt555(tri555(c(1, "x", 2.5, 4, 5, "Inf")))$erreurs, V2_555(c(2, 3, 6))) &&
           identical(lt555(tri555(c(1, "", "x", 4, "  ", 6)))$erreurs, c(V1_555(c(2, 5)), V2_555(3))))
verifier("Colonne i (#555) : V3, V4 et V5 exclusifs dans cet ordre, textes fixes",
         identical(lt555(tri555(c(1, 1:5)))$erreurs, V3_555(1:2)) &&
           identical(lt555(tri555(c(3, 3, 2, 7, 8, 9)))$erreurs, V3_555(1:2)) &&
           identical(lt555(tri555(6:1))$erreurs, V4_555(2:6)) &&
           identical(lt555(tri555(c(1, 2, 5, 4, 9, 10)))$erreurs, V4_555(4)) &&
           identical(lt555(tri555(c(1:3, 5:7)))$erreurs, V5_555("3 et 4")) &&
           identical(lt555(tri555(c(0, 2, 3, 5, 6, 9)))$erreurs, V5_555(c("1 et 2", "3 et 4", "5 et 6"))) &&
           identical(lt555(tri555(c(1, 1:5), "I"))$erreurs, V3_555(1:2)))
verifier("Colonne t (#555) : en-tete T (dans le desordre) trie comme t ; \" t \" (CSV, en-tete cite) identique",
         {
           r0 <- ls555(ser555(c("t", "xt", "yt"), list(X555, XT555, YT555)))
           isTRUE(r0$ok) && identical(r0$xt, sort(XT555)) &&
             identical(ls555(ser555(c("T", "xt", "yt"), list(X555, XT555, YT555))), r0) &&
             identical(ls555(ser555(c("\" t \"", "xt", "yt"), list(X555, XT555, YT555))), r0)
         })
verifier("Colonne t (#555) : t + T et t + t refuses (texte fixe), T vide refuse par \"Colonne t incomplete\", T a trou par le texte reancre",
         identical(ls555(ser555(c("t", "xt", "yt", "T"), list(1:5, 101:105, 61:65, 1:5)))$erreurs, H1_T555(c(1, 4), c("t", "T"))) &&
           identical(ls555(ser555(c("t", "xt", "yt", "t"), list(1:5, 101:105, 61:65, 1:5)))$erreurs, H1_T555(c(1, 4), c("t", "t"))) &&
           identical(ls555(ser555(c("T", "xt", "yt"), list(rep("", 5), 101:105, 61:65)))$erreurs,
                     "Colonne t incomplete ou non numerique (ligne(s) de donnees 1, 2, 3, 4, 5) : chaque ligne doit porter son annee.") &&
           identical(ls555(ser555(c("T", "xt", "yt"), list(c(1, 2, 3, 5, 6), 101:105, 61:65)))$erreurs,
                     paste("Colonne t : annees non consecutives (1, 2, 3, 5, 6), annee manquante presumee ; les annees d'accident",
                           "(annexe XVII, section B) ou exercices (section C) sont numerotes par des nombres consecutifs de 1 a T",
                           "(B(3)(a) et (b), C(3)(a) et (b)).")))
verifier("Colonne t (#555) : t en double et xt manquant cumules ; xt + xt et yt + yt refuses (comparaison exacte), colonnes presentes citees telles que recues",
         identical(ls555(ser555(c("t", "yt", "t"), list(1:5, 61:65, 1:5)))$erreurs,
                   c(H1_T555(c(1, 3), c("t", "t")), MANQ555("xt", "t, yt, t"))) &&
           identical(ls555(ser555(c("t", "xt", "yt", "xt"), list(1:5, 101:105, 61:65, 201:205)))$erreurs, DUP555("xt", c(2, 4))) &&
           identical(ls555(ser555(c("t", "xt", "yt", "yt"), list(1:5, 101:105, 61:65, 201:205)))$erreurs, DUP555("yt", c(3, 4))) &&
           identical(ls555(ser555(c("T", "yt"), list(1:5, 61:65)))$erreurs, MANQ555("xt", "T, yt")) &&
           identical(ls555(ser555(c("XT", "xt", "yt"), list(1:5, 101:105, 61:65)))$erreurs, character(0)))
verifier("Textes reancres (#555, decisions 5 et 6) : lignes vides des series et du triangle, colonne t non consecutive (cas b ci-dessus)",
         {
           s <- data.frame(xt = 100:108, yt = 60 + 0:8)
           vide <- function(d, k) d[append(seq_len(nrow(d)), NA, after = k - 1), , drop = FALSE]
           tri <- csv555(tri555(1:6)); tri[] <- lapply(tri, function(v) ifelse(v == "", NA, v))
           SB <- paste("les annees d'accident (annexe XVII, section B) ou exercices (section C) sont numerotes par des",
                       "nombres consecutifs de 1 a T (B(3)(a) et (b), C(3)(a) et (b)). Renseigner l'annee manquante ou",
                       "retirer la ligne vide.")
           SD <- paste("le triangle de l'annexe XVII, section D, porte les montants de chaque annee d'accident, numerotees",
                       "par des nombres consecutifs de 0 a I (D(1), D(3)(a) et (b)). Renseigner l'annee d'accident",
                       "manquante ou retirer la ligne vide.")
           identical(engine_lire_donnees_csv(vide(s, 1))$erreurs,
                     paste("Ligne(s) vide(s) en tete, sous l'en-tete (ligne(s) de donnees 1) : une ligne vide est refusee",
                           "comme annee manquante presumee ;", SB)) &&
             identical(engine_lire_donnees_csv(vide(s, 4))$erreurs,
                       paste("Ligne(s) vide(s) intercalee(s) (ligne(s) de donnees 4) : une ligne vide est refusee comme",
                             "annee manquante presumee ;", SB)) &&
             identical(engine_lire_triangle(vide(tri, 1))$erreurs,
                       paste("Ligne(s) vide(s) en tete dans le triangle, sous l'en-tete (ligne(s) de donnees 1) : une ligne",
                             "vide est refusee comme annee d'accident manquante presumee ;", SD)) &&
             identical(engine_lire_triangle(vide(tri, 4))$erreurs,
                       paste("Ligne(s) vide(s) intercalee(s) dans le triangle (ligne(s) de donnees 4) : une ligne vide est",
                             "refusee comme annee d'accident manquante presumee ;", SD)) &&
             identical(engine_lire_donnees_csv(data.frame(t = c(2001, 2003, 2005, 2007, 2009), xt = 1:5, yt = 1:5))$erreurs,
                       paste("Colonne t : annees non consecutives (2001, 2003, 2005, 2007, 2009), annee manquante presumee ;",
                             "les annees d'accident (annexe XVII, section B) ou exercices (section C) sont numerotes par des",
                             "nombres consecutifs de 1 a T (B(3)(a) et (b), C(3)(a) et (b))."))
         })
## --- En-tete d'encodage "bytes" des series (#570)
# Decision D-S1-4 du mainteneur (option a), texte d'actuary
# (docs/revues/20261115-s1-rejeu/actuary-avis-amont.md, par. 2 et 6) :
# tout en-tete declare "bytes" est refuse quelle que soit sa place, un motif
# par colonne, ok = FALSE sans erreur R ; aucun autre motif ne s'y ajoute.
# Avant : erreur R brute ("translating strings with "bytes" encoding is not
# allowed") si le nom precede xt ou yt, lecture acceptee s'il suit yt.
B570 <- function(k) sprintf(paste0("En-tete de la colonne %d declare d'encodage \"bytes\" : ses caracteres ne sont ",
                                   "pas determines ; fournir le nom en UTF-8 ou en Latin-1 declare."), k)
oct570 <- function(s) { z <- rawToChar(as.raw(s)); Encoding(z) <- "bytes"; z }
ser570 <- function(noms) {
  d <- data.frame(t = 1:8, xt = x, yt = y)
  d <- d[, match(ifelse(noms %in% c("t", "xt", "yt"), noms, "t"), names(d)), drop = FALSE]
  names(d) <- noms; d
}
lit570 <- function(noms) tryCatch(engine_lire_donnees_csv(ser570(noms)), error = function(e) e)
NB570 <- oct570(c(0x61, 0xff, 0x62)); NB570b <- oct570(c(0xe9, 0x74, 0xe9))
verifier("En-tete \"bytes\" (#570) : colonne non lue (apres yt) refusee, motif seul, ok = FALSE sans erreur R",
         {
           r <- lit570(c("t", "xt", "yt", NB570))
           is.list(r) && identical(r$ok, FALSE) && identical(r$erreurs, B570(4)) && is.null(r$xt) && is.null(r$yt)
         })
verifier("En-tete \"bytes\" (#570) : colonne placee avant xt ou yt (colonne 1, 2 ou 3) refusee, motif seul, sans erreur R",
         {
           r1 <- lit570(c(NB570, "xt", "yt")); r2 <- lit570(c("t", NB570, "xt", "yt")); r3 <- lit570(c("t", "xt", NB570, "yt"))
           all(vapply(list(r1, r2, r3), function(r) is.list(r) && identical(r$ok, FALSE), TRUE)) &&
             identical(r1$erreurs, B570(1)) && identical(r2$erreurs, B570(2)) && identical(r3$erreurs, B570(3))
         })
verifier("En-tete \"bytes\" (#570) : plusieurs colonnes -> un motif par colonne dans l'ordre ; yt manquant ou t en double non cumules",
         {
           r <- lit570(c(NB570, "t", "xt", "yt", NB570b))
           m <- lit570(c("t", "xt", NB570)); dd <- lit570(c("t", "xt", "yt", "t", NB570))
           is.list(r) && identical(r$ok, FALSE) && identical(r$erreurs, B570(c(1, 5))) &&
             is.list(m) && identical(m$erreurs, B570(3)) && is.list(dd) && identical(dd$erreurs, B570(5))
         })
verifier("En-tete \"bytes\" (#570) : temoins ASCII, UTF-8, Latin-1 declare ou non (colonne de plus) lus comme la serie seule",
         {
           l1 <- rawToChar(as.raw(c(0x61, 0x6e, 0x6e, 0xe9, 0x65)))
           l1d <- l1; Encoding(l1d) <- "latin1"
           ref <- engine_lire_donnees_csv(ser570(c("t", "xt", "yt")))
           ok <- isTRUE(ref$ok) && identical(ref$xt, x) && identical(ref$yt, y)
           for (n in list("abc", "année", l1d, l1)) {
             r <- lit570(c("t", "xt", "yt", n))
             ok <- ok && is.list(r) && isTRUE(r$ok) && identical(r$xt, ref$xt) && identical(r$yt, ref$yt)
           }
           ok
         })
# Decision D-S1-19 du mainteneur (option 2) : en colonne 1, un nom "bytes"
# commencant par un prefixe de BOM reconnu par .nom_sans_bom() (X..., octets
# EF 2E 2E, X.U.FEFF.) garde sa marque et est refuse. Avant : la marque
# etait perdue par rawToChar(), le nom declare Latin-1 et lu (ok = TRUE).
verifier("En-tete \"bytes\" (#570) : colonne 1 a prefixe de BOM (X..., EF 2E 2E, X.U.FEFF.) refusee, motif colonne 1",
         {
           pref <- list(charToRaw("X..."), as.raw(c(0xef, 0x2e, 0x2e)), charToRaw("X.U.FEFF."))
           all(vapply(pref, function(p) {
             r <- lit570(c(oct570(c(as.integer(p), 0x61, 0xff, 0x62)), "xt", "yt"))
             is.list(r) && identical(r$ok, FALSE) && identical(r$erreurs, B570(1)) && is.null(r$xt)
           }, TRUE))
         })
verifier("En-tete \"bytes\" (#570) : temoins colonne 1 BOM brut + t, X... non bytes, ASCII lus comme la serie seule",
         {
           ref <- engine_lire_donnees_csv(ser570(c("t", "xt", "yt")))
           bom_t <- rawToChar(as.raw(c(0xef, 0xbb, 0xbf, 0x74)))
           x3 <- rawToChar(as.raw(c(0x58, 0x2e, 0x2e, 0x2e, 0x61, 0xff, 0x62)))
           ok <- isTRUE(ref$ok)
           for (n in list(bom_t, x3, "t", "abc")) {
             r <- lit570(c(n, "xt", "yt"))
             ok <- ok && is.list(r) && isTRUE(r$ok) && identical(r$xt, ref$xt) && identical(r$yt, ref$yt)
           }
           ok && identical(.nom_sans_bom(bom_t), "t")
         })
## --- En-tete d'encodage "bytes" du triangle (#570, decision D-S1-26)
# engine_lire_triangle() refuse tout nom de colonne declare "bytes", quelle
# que soit sa place, un motif par colonne, meme texte que pour les series,
# retour immediat de la structure de refus du triangle. Avant : le nom etait
# lu (declare Latin-1) quand les autres noms etaient renseignes, ou faisait
# lever l'erreur R "translating strings with "bytes" encoding is not
# allowed" quand ils etaient vides. Triangle lu comme par l'application
# (cellules en texte, en-tetes tels quels).
tri570 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"), colClasses = "character",
                          check.names = FALSE, na.strings = character(0))
lt570 <- function(noms) {
  d <- tri570; names(d) <- noms
  tryCatch(engine_lire_triangle(d), error = function(e) e)
}
refus570 <- function(r, k) is.list(r) && identical(r$ok, FALSE) && identical(r$erreurs, B570(k)) &&
  identical(r$avertissements, character(0)) && identical(r$avertissements_lecture, character(0)) &&
  is.null(r$triangle) && identical(r$I, NA) && identical(r$J, NA) &&
  identical(names(r), c("ok", "erreurs", "avertissements", "avertissements_lecture", "triangle", "I", "J"))
noms570 <- names(tri570); vides570 <- rep("", length(noms570))
ref570 <- engine_lire_triangle(tri570)
verifier("En-tete \"bytes\" du triangle (#570, D-S1-26) : colonne 1 sans prefixe, autres noms renseignes ou vides, refusee, motif colonne 1, sans erreur R",
         {
           all(vapply(list(NB570, NB570b, oct570(c(0xe3, 0x80, 0x80)), oct570(c(0x69, 0xe3, 0x80, 0x80))), function(n)
             refus570(lt570(c(n, noms570[-1])), 1) && refus570(lt570(c(n, vides570[-1])), 1), TRUE))
         })
verifier("En-tete \"bytes\" du triangle (#570, D-S1-19, D-S1-26) : colonne 1 a prefixe de BOM (X..., EF 2E 2E, X.U.FEFF., BOM brut), autres noms renseignes ou vides, refusee",
         {
           pref <- list(charToRaw("X..."), as.raw(c(0xef, 0x2e, 0x2e)), charToRaw("X.U.FEFF."), as.raw(c(0xef, 0xbb, 0xbf)))
           reste <- list(c(0x61, 0xff, 0x62), c(0xc3, 0xa9), c(0xe3, 0x80, 0x80), c(0x69, 0xe3, 0x80, 0x80))
           ok <- TRUE
           for (p in pref) for (q in reste) {
             n <- oct570(c(as.integer(p), q))
             ok <- ok && refus570(lt570(c(n, noms570[-1])), 1) && refus570(lt570(c(n, vides570[-1])), 1)
           }
           ok
         })
verifier("En-tete \"bytes\" du triangle (#570, D-S1-26) : colonne > 1 et plusieurs colonnes, un motif par colonne dans l'ordre, colonne i presente ou non",
         {
           a <- noms570; a[4] <- NB570
           b <- noms570; b[c(2, 9)] <- c(NB570, NB570b)
           cc <- vides570; cc[c(1, 3)] <- c(NB570b, NB570)
           d <- noms570; d[1] <- "j"; d[9] <- NB570
           refus570(lt570(a), 4) && refus570(lt570(b), c(2, 9)) && refus570(lt570(cc), c(1, 3)) && refus570(lt570(d), 9)
         })
verifier("En-tete \"bytes\" du triangle (#570, D-S1-26) : temoins ASCII, ASCII declare bytes, UTF-8, Latin-1 declare ou non, BOM brut + i, EF 2E 2E + i declare bytes : triangle inchange",
         {
           asc <- "j7"; Encoding(asc) <- "bytes"
           l1 <- rawToChar(as.raw(c(0x61, 0x6e, 0x6e, 0xe9, 0x65))); Encoding(l1) <- "latin1"
           l1n <- rawToChar(as.raw(c(0x61, 0x6e, 0x6e, 0xe9, 0x65)))
           ok <- isTRUE(ref570$ok)
           for (n in list(asc, "année", l1, l1n)) {
             v <- noms570; v[9] <- n; r <- lt570(v)
             ok <- ok && is.list(r) && identical(r, ref570)
           }
           for (n in list(rawToChar(as.raw(c(0xef, 0xbb, 0xbf, 0x69))), oct570(c(0xef, 0x2e, 0x2e, 0x69)))) {
             r <- lt570(c(n, noms570[-1]))
             ok <- ok && is.list(r) && identical(r, ref570)
           }
           ok
         })
# Chemin matrice (branche is.matrix(df) d'engine_lire_triangle()) : meme refus.
# Autres noms NA : avant le correctif, erreur R (D-S1-26).
verifier("En-tete \"bytes\" du triangle (#570, D-S1-26) : matrice, colonne 5 avec autres noms renseignes, colonne 2 avec autres noms NA, refusee, motif de la colonne, sans erreur R",
         {
           lm570 <- function(noms) {
             m <- as.matrix(tri570); colnames(m) <- noms
             tryCatch(engine_lire_triangle(m), error = function(e) e)
           }
           a <- noms570; a[5] <- NB570
           b <- rep(NA_character_, length(noms570)); b[2] <- NB570
           refus570(lm570(a), 5) && refus570(lm570(b), 2)
         })
# Classeur : memes cas par le lecteur (jusqu'a #604, aussi par openxlsx
# s'il etait installe) ; en-tetes ecrits par l'ecrivain interne, blancs de
# bord retires a la lecture.
if (nzchar(Sys.which("zip")) || requireNamespace("zip", quietly = TRUE)) {
  # Lignes CSV -> classeur (cellules numeriques en nombres, vides en NA) ->
  # liste d'un tableau relu par le lecteur.
  xl555 <- function(lignes) {
    d <- csv555(lignes)
    d[] <- lapply(d, function(v) {
      n <- suppressWarnings(as.numeric(v))
      if (all(!is.na(n) | v == "")) ifelse(v == "", NA, n) else ifelse(v == "", NA, v)
    })
    f <- tempfile(fileext = ".xlsx"); on.exit(unlink(f))
    engine_ecrire_xlsx(d, f)
    list(interne = engine_lire_xlsx(f))
  }
  tous555 <- function(lignes, lire, test) all(vapply(xl555(lignes), function(d) test(lire(d)), logical(1)))
  verifier("Colonne i (#555), classeur : i + i et i + I refuses par H1, sans en-tete renomme \"i.1\" (parite CSV)",
           tous555(tri555(1:6, extra = list(nom = "i", val = 1:6)), engine_lire_triangle,
                   function(r) identical(r$erreurs, H1_I555(c(1, 8), c("i", "i")))) &&
             tous555(tri555(1:6, extra = list(nom = "I", val = 1:6)), engine_lire_triangle,
                     function(r) identical(r$erreurs, H1_I555(c(1, 8), c("i", "I")))) &&
             tous555(tri555(1:6, extra = list(nom = "\" i \"", val = 1:6)), engine_lire_triangle,
                     function(r) identical(r$erreurs, H1_I555(c(1, 8), c("i", "i")))))
  verifier("Colonne i (#555), classeur : I seul et \" i \" acceptes, triangle identique au CSV a en-tete i ; i = 0..5 (export de l'application) accepte",
           {
             r0 <- lt555(tri555(1:6))
             tous555(tri555(1:6, "I"), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri555(1:6, "\" i \""), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri555(0:5), engine_lire_triangle, function(r) identical(r, r0))
           })
  verifier("Colonne i (#555), classeur : V1, V3, V4 et V5 aux memes textes qu'en CSV",
           tous555(tri555(c(1, "", 3:6)), engine_lire_triangle, function(r) identical(r$erreurs, V1_555(2))) &&
             tous555(tri555(c(1, 1:5)), engine_lire_triangle, function(r) identical(r$erreurs, V3_555(1:2))) &&
             tous555(tri555(6:1), engine_lire_triangle, function(r) identical(r$erreurs, V4_555(2:6))) &&
             tous555(tri555(c(1:3, 5:7)), engine_lire_triangle, function(r) identical(r$erreurs, V5_555("3 et 4"))))
  verifier("Colonne t (#555), classeur : T trie comme t ; \" t \" identique au CSV ; t + T, t + t, xt + xt refuses aux textes du CSV",
           {
             r0 <- ls555(ser555(c("t", "xt", "yt"), list(X555, XT555, YT555)))
             tous555(ser555(c("T", "xt", "yt"), list(X555, XT555, YT555)), engine_lire_donnees_csv, function(r) identical(r, r0)) &&
               tous555(ser555(c("\" t \"", "xt", "yt"), list(X555, XT555, YT555)), engine_lire_donnees_csv,
                       function(r) identical(r, r0)) &&
               tous555(ser555(c("t", "xt", "yt", "T"), list(1:5, 101:105, 61:65, 1:5)), engine_lire_donnees_csv,
                       function(r) identical(r$erreurs, H1_T555(c(1, 4), c("t", "T")))) &&
               tous555(ser555(c("t", "xt", "yt", "t"), list(1:5, 101:105, 61:65, 1:5)), engine_lire_donnees_csv,
                       function(r) identical(r$erreurs, H1_T555(c(1, 4), c("t", "t")))) &&
               tous555(ser555(c("t", "xt", "yt", "xt"), list(1:5, 101:105, 61:65, 201:205)), engine_lire_donnees_csv,
                       function(r) identical(r$erreurs, DUP555("xt", c(2, 4))))
           })
} else cat("  [saute] colonne i et en-tetes en double (#555), classeur : aucune voie d'ecriture xlsx\n")

## --- En-tetes de developpement en chiffres romains (#568) --------------------
# Texte d'actuary (docs/revues/20261118-s4-lecteurs/actuary-textes-etape-1.md,
# (ii)), verifie ici mot pour mot. Deux configurations : (1) le I de la suite
# est la seule colonne designee i (I, II, ... sans colonne i ; colonne I
# d'annees suivie de II, ...) : le flux continue, le motif dedie remplace a
# l'etape B celui de la colonne i, et un triangle accepte avant #568 reste
# accepte ; (2) une colonne designee i existe hors de la suite (i, I, II, ...) :
# motif dedie avant H1. Les helpers de #555 (csv555(), tri555(), liste555(),
# xl555(), tous555()) sont reutilises.
ROM568 <- function(cols, ents) sprintf(paste0("En-tetes de colonnes en chiffres romains (colonnes %s, d'en-tetes %s) : ",
  "l'en-tete I designe la colonne i, facultative, qui porte l'annee d'accident de chaque ligne (en-tete i ou I, ",
  "blancs de bord ignores), et ne peut titrer une colonne d'annee de developpement ; renommer les colonnes d'annee ",
  "de developpement, par exemple j0, j1, j2, ... (format d'export de l'application)."), liste555(cols), liste555(ents))
# Triangle de tri555() dont la ligne d'en-tete est remplacee par ent (vecteur).
# Montants de j0 : 102, 104, ... au lieu de 101, 102, ..., suite d'entiers de 1
# en 1 que #718 refuse sous un en-tete sans chiffre ("II"). suivis = TRUE garde
# 101, 102, ... : sous l'en-tete I sans colonne i, .motifs_colonne_i() ne les
# refuse pas (residu documente dans engine_lire_triangle()). col1 : valeurs
# imposees a la premiere colonne en l'absence de colonne i (config. 1).
tri568 <- function(ent, icol = NULL, n = 6, col1 = NULL, suivis = FALSE) {
  l <- tri555(icol, n = n); l[1] <- paste(ent, collapse = ",")
  if (!suivis) {
    j0 <- if (is.null(icol)) "^[^,]*" else "^([^,]*,)[^,]*"
    l[-1] <- mapply(function(x, a) sub(j0, paste0(if (is.null(icol)) "" else "\\1", 100 + 2 * a), x), l[-1], seq_len(n))
  }
  if (!is.null(col1)) l[-1] <- paste0(col1, sub("^[^,]*", "", l[-1]))
  l
}
C568 <- (1:8) + 0.5        # premiere colonne non entiere : V2 sans le motif dedie
rom568 <- c("I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX")
r568 <- function(lignes) engine_lire_triangle(csv555(lignes))
refus568 <- function(r, cols, ents) !r$ok && is.null(r$triangle) && identical(r$erreurs, ROM568(cols, ents))
# Triangle de reference (en-tetes i, j0, ...) pour 6 annees, colonne i d'annees.
ref568 <- function(n = 6) r568(tri568(c("i", paste0("j", 0:(n - 1))), 1:n, n = n))
verifier("En-tetes romains (#568), CSV, configuration 1 : I, II, ... sans colonne i refuse au motif dedie, positions et en-tetes cites (cinq puis \"et n autre(s)\")",
         refus568(r568(tri568(rom568[1:6], col1 = C568[1:6])), 1:6, rom568[1:6]) &&
           refus568(r568(tri568(rom568[1:2], n = 2, col1 = C568[1:2])), 1:2, rom568[1:2]) &&
           refus568(r568(tri568(rom568[1:8], n = 8, col1 = C568)), 1:8, rom568[1:8]))
verifier("En-tetes romains (#568), CSV, configuration 2 : colonne i suivie de I, II, ... refusee au motif dedie (au lieu de H1 \"present plusieurs fois\"), positions de la suite seule",
         refus568(r568(tri568(c("i", rom568[1:6]), 1:6)), 2:7, rom568[1:6]) &&
           refus568(r568(tri568(c("I", rom568[1:6]), 1:6)), 2:7, rom568[1:6]) &&
           refus568(r568(tri568(c("i", rom568[1:8]), 1:8, n = 8)), 2:9, rom568[1:8]))
verifier("En-tetes romains (#568), CSV : minuscules (i, ii, ...) et blancs de bord (en-tetes cites tels que recus) reconnus comme par la regle N ; \"IIII\" n'est pas un chiffre romain canonique",
         refus568(r568(tri568(tolower(rom568[1:6]), col1 = C568[1:6])), 1:6, tolower(rom568[1:6])) &&
           refus568(r568(tri568(c("\" i \"", "\" ii \"", "\" iii \"", "iv", "v", "vi"), col1 = C568[1:6])), 1:6,
                    c(" i ", " ii ", " iii ", "iv", "v", "vi")) &&
           refus568(r568(tri568(c("I", "II", "III", "IIII", "V", "VI"), col1 = C568[1:6])), 1:3, rom568[1:3]))
verifier("En-tetes romains (#568), CSV, configuration 2 : refus place avant H1 et avant la colonne i (un seul motif, sans autre refus cumule)",
         {
           # colonne i fautive (valeurs repetees) derriere la suite : le motif dedie seul
           r <- r568(tri568(c("i", rom568[1:6]), c(1, 1:5)))
           length(r$erreurs) == 1L && refus568(r, 2:7, rom568[1:6])
         })
verifier("En-tetes romains (#568), CSV, configuration 1 : le motif dedie remplace celui de la colonne i (V1 vides, V2 non entiere, V3 repetees, V4 non croissante, V5 non consecutive) ; lignes vides en fin de fichier : motif dedie, pas \"Colonne i incomplete\"",
         {
           ent <- rom568[1:6]
           fin <- c(tri568(ent, col1 = C568[1:6]), ",,,,,", ",,,,,")
           vide <- tri568(ent, col1 = C568[1:6]); vide[3] <- sub("^[^,]*", "", vide[3])
           refus568(r568(tri568(ent, col1 = c(1, "", 3:6))), 1:6, ent) &&
             refus568(r568(tri568(ent, col1 = c(1, "x", 2.5, 4, 5, "Inf"))), 1:6, ent) &&
             refus568(r568(tri568(ent, col1 = c(1, 1:5))), 1:6, ent) &&
             refus568(r568(tri568(ent, col1 = 6:1)), 1:6, ent) &&
             refus568(r568(tri568(ent, col1 = c(1:3, 5:7))), 1:6, ent) &&
             refus568(r568(fin), 1:6, ent) && !grepl("incomplete", paste(r568(fin)$erreurs, collapse = "")) &&
             refus568(r568(vide), 1:6, ent)
         })
verifier("En-tetes romains (#568), CSV, configuration 1 : colonne I d'annees d'accident suivie de II, III, ... (ou de i, ii, ... en minuscules) acceptee, triangle identique a celui de l'en-tete i, j0, j1, ... (aussi avec lignes vides en fin de fichier)",
         {
           r0 <- ref568(); ent <- rom568[1:7]
           isTRUE(r0$ok) &&
             identical(r568(tri568(ent, 1:6)), r0) &&
             identical(r568(tri568(tolower(ent), 1:6)), r0) &&
             identical(r568(c(tri568(ent, 1:6), ",,,,,,", ",,,,,,")), r0) &&
             identical(r568(tri568(c("\" I \"", ent[-1]), 1:6)), r0)
         })
# Fichier du depot (9 colonnes : i, j0, ..., j7) : en-tete remplace par I a IX
# (colonne I d'annees, puis II a IX), ou i a ix ; meme triangle que i, j0, ...
mw568 <- readLines(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
ent568 <- function(ent) { l <- mw568; l[1] <- paste0('"', ent, '"', collapse = ","); l }
verifier("En-tetes romains (#568), CSV, configuration 1 : triangle_mw.csv avec les en-tetes I a IX (9 colonnes) ou i a ix accepte, triangle identique a celui des en-tetes i, j0, ..., j7 ; I a VIII sur les 8 colonnes de developpement (sans colonne i) refuse au motif dedie",
         {
           r0 <- r568(mw568)
           isTRUE(r0$ok) && r0$I == 7L &&
             identical(r568(ent568(rom568[1:9])), r0) && identical(r568(ent568(tolower(rom568[1:9]))), r0) &&
             identical(r568(ent568(c("i", rom568[2:9]))), r0) && identical(r568(ent568(c("I", tolower(rom568[2:9])))), r0) &&
             refus568(r568(c(paste0('"', rom568[1:8], '"', collapse = ","), sub("^[^,]*,", "", mw568[-1]))), 1:8, rom568[1:8])
         })
verifier("En-tetes romains (#568), CSV : casse uniforme sur toute la suite ; i, II, III, ... et I, ii, iii, ... ne sont pas une suite (acceptes, sans motif \"romains\", triangle identique)",
         {
           r0 <- ref568()
           a <- r568(tri568(c("i", rom568[2:7]), 1:6)); b <- r568(tri568(c("I", tolower(rom568[2:7])), 1:6))
           identical(a, r0) && identical(b, r0) &&
             identical(.suite_entetes_romains(c("i", "II", "III")), integer(0)) &&
             identical(.suite_entetes_romains(c("I", "ii", "iii")), integer(0)) &&
             identical(.suite_entetes_romains(c("i", "ii", "iii")), 1:3) &&
             identical(.suite_entetes_romains(c("I", "II", "iii")), 1:2) &&
             identical(.suite_entetes_romains(c("x", "i", "ii", "III")), 2:3)
         })
verifier("En-tetes romains (#568), CSV : un en-tete I sans II a sa droite garde ses motifs (colonne i) ; suite qui ne commence pas a I ou rompue avant II : aucune reconnaissance",
         {
           # I seul sans colonne i : lu comme la colonne i, motif actuel, comme l'en-tete i : cellules
           # observees manquantes (triangle 6 x 5 decale d'une colonne ; "Triangle non carre" jusqu'a #567)
           a <- r568(tri568(c("I", paste0("j", 1:5)), suivis = TRUE))
           # colonne I fautive (non entiere) suivie de j0, j1, ... : motif V2 de la colonne i
           b <- r568(tri568(c("I", paste0("j", 0:5)), c(1, 2, 3, 4.5, 5, 6)))
           # i, I, III : H1 inchange ; II, III, ... (sans I) : aucun motif romain, triangle lu
           c3 <- r568(tri568(c("i", "I", "III", paste0("j", 2:5)), 1:6))
           d <- r568(tri568(rom568[2:7]))
           !a$ok && length(a$erreurs) == 5L && all(startsWith(a$erreurs, "Cellule observee manquante : ")) &&
             identical(a, r568(tri568(c("i", paste0("j", 1:5)), suivis = TRUE))) &&
             identical(b$erreurs, V2_555(4)) &&
             identical(c3$erreurs, H1_I555(c(1, 2), c("i", "I"))) &&
             isTRUE(d$ok) && identical(d$triangle, r568(tri568(paste0("j", 0:5)))$triangle)
         })
verifier("En-tetes II, III, ... sans colonne i : montants de II en entiers de 1 en 1, sans motif \"romains\", refuses au motif de la colonne d'annees (#718) ; sous j0, lus",
         {
           r <- r568(tri568(rom568[2:7], suivis = TRUE))
           length(r$erreurs) == 1L && startsWith(r$erreurs, "Colonne 1 du fichier : des entiers qui se suivent, de 101 a 106,") &&
             isTRUE(r568(tri568(paste0("j", 0:5), suivis = TRUE))$ok)
         })
verifier("En-tetes romains (#568), CSV : triangle lu d'une matrice (colonnes I, II, ...) refuse au meme motif ; en-tetes NA ou non UTF-8 jamais pris pour des chiffres romains, sans erreur R",
         {
           m <- matrix(as.numeric(as.matrix(csv555(tri555()))), 6, 6)
           m[, 1] <- m[, 1] + 0.5
           colnames(m) <- rom568[1:6]
           d <- csv555(tri568(rom568[1:6])); names(d)[2] <- NA
           e <- csv555(tri568(rom568[1:6])); names(e)[2] <- "\xc9"
           Encoding(names(e)[2]) <- "latin1"
           # helper seul : un nom NA ou non UTF-8 rompt la suite sans lever d'erreur
           identical(.suite_entetes_romains(c("I", "II", NA, "\xc9")), 1:2) &&
             identical(.suite_entetes_romains(c("I", NA, "II")), integer(0)) &&
             identical(.suite_entetes_romains(c("\xc9", "I", "II")), 2:3) &&
             identical(.suite_entetes_romains(c("I", "\xc9", "II")), integer(0)) &&
             refus568(engine_lire_triangle(m), 1:6, rom568[1:6]) &&
             !inherits(tryCatch(engine_lire_triangle(d), error = function(e) e), "error") &&
             !inherits(tryCatch(engine_lire_triangle(e), error = function(e) e), "error") &&
             !grepl("chiffres romains", paste(engine_lire_triangle(d)$erreurs, collapse = "")) &&
             !grepl("chiffres romains", paste(engine_lire_triangle(e)$erreurs, collapse = ""))
         })
# Classeur : memes cas par le lecteur (comme #555) ; en-tetes ecrits par
# l'ecrivain interne, blancs de bord retires a la lecture.
if (nzchar(Sys.which("zip")) || requireNamespace("zip", quietly = TRUE)) {
  verifier("En-tetes romains (#568), classeur : configuration 1 (I, II, ... sans colonne i ; lignes vides en fin de fichier) et configuration 2 (colonne i suivie de I, II, ...) refusees au meme motif qu'en CSV",
           tous555(tri568(rom568[1:6], col1 = C568[1:6]), engine_lire_triangle, function(r) refus568(r, 1:6, rom568[1:6])) &&
             tous555(tri568(rom568[1:8], n = 8, col1 = C568), engine_lire_triangle, function(r) refus568(r, 1:8, rom568[1:8])) &&
             tous555(c(tri568(rom568[1:6], col1 = C568[1:6]), ",,,,,", ",,,,,"), engine_lire_triangle,
                     function(r) refus568(r, 1:6, rom568[1:6]) && !grepl("incomplete", paste(r$erreurs, collapse = ""))) &&
             tous555(tri568(c("i", rom568[1:6]), 1:6), engine_lire_triangle, function(r) refus568(r, 2:7, rom568[1:6])) &&
             tous555(tri568(c("I", rom568[1:6]), 1:6), engine_lire_triangle, function(r) refus568(r, 2:7, rom568[1:6])) &&
             tous555(tri568(tolower(rom568[1:6]), col1 = C568[1:6]), engine_lire_triangle, function(r) refus568(r, 1:6, tolower(rom568[1:6]))) &&
             tous555(tri568(c("\" i \"", "\" ii \"", "\" iii \"", "iv", "v", "vi"), col1 = C568[1:6]), engine_lire_triangle,
                     function(r) refus568(r, 1:6, tolower(rom568[1:6]))))
  verifier("En-tetes romains (#568), classeur : colonne I d'annees suivie de II, III, ... (ou i, ii, ... ; 9 colonnes de triangle_mw.csv) acceptee, triangle identique au CSV ; i, II, III, ... et I, ii, iii, ... acceptes ; I sans II, i + I + III et II, III, ... : memes resultats qu'en CSV",
           {
             r0 <- ref568(); ent <- rom568[1:7]; r9 <- r568(mw568)
             a <- tri568(c("I", paste0("j", 1:5)), suivis = TRUE); c3 <- tri568(c("i", "I", "III", paste0("j", 2:5)), 1:6)
             tous555(tri568(ent, 1:6), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri568(tolower(ent), 1:6), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri568(c("i", ent[-1]), 1:6), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri568(c("I", tolower(ent[-1])), 1:6), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(tri568(c("I", 0:5), 1:6), engine_lire_triangle, function(r) identical(r, r0)) &&
               tous555(ent568(rom568[1:9]), engine_lire_triangle, function(r) identical(r, r9)) &&
               tous555(ent568(tolower(rom568[1:9])), engine_lire_triangle, function(r) identical(r, r9)) &&
               tous555(ent568(c("i", rom568[2:9])), engine_lire_triangle, function(r) identical(r, r9)) &&
               tous555(ent568(c("I", tolower(rom568[2:9]))), engine_lire_triangle, function(r) identical(r, r9)) &&
               tous555(a, engine_lire_triangle, function(r) identical(r, r568(a))) &&
               tous555(c3, engine_lire_triangle, function(r) identical(r$erreurs, H1_I555(c(1, 2), c("i", "I")))) &&
               tous555(tri568(rom568[2:7]), engine_lire_triangle, function(r) isTRUE(r$ok) && identical(r$triangle, r0$triangle))
           })
} else cat("  [saute] en-tetes romains (#568), classeur : ni paquet zip ni commande zip\n")

## --- Information de lecture : lignes rangees par t (#569) -------------------
# Decision Q-66-6 (a) du mainteneur ; texte d'actuary
# (docs/revues/20261118-s4-lecteurs/actuary-textes-etape-1.md, (iii)),
# verifie ici mot pour mot. Champ avertissements_lecture
# d'engine_lire_donnees_csv() : un seul motif si et seulement si le tri par t
# change l'ordre des lignes (o <- order(t), any(o != seq_along(o))),
# character(0) sinon (fichier deja range, sans colonne t, refus) ; xt, yt, n
# et erreurs inchanges (valeurs du fichier range). Positions citees : lignes
# de donnees deplacees (points non fixes de la permutation, les memes que
# ceux de son inverse). Chemin CSV : lecture de l'application (csv555()) ;
# chemin classeur : ecrivain interne, puis engine_lire_xlsx(). Helpers de #555
# reutilises (liste555(), csv555(), ser555()).
TRI569 <- function(k) sprintf(paste0("Lignes du tableau rangees par annee t croissante pour le calcul (ligne(s) de ",
  "donnees %s deplacee(s)) : l'outil suit l'ordre de la colonne t, non celui des lignes du fichier ; cet ordre ",
  "determine notamment les p-values et verdicts des tests sensibles a l'ordre des annees et, si la profondeur T ",
  "retenue est inferieure au nombre de lignes, les annees retenues (les T plus recentes selon t). Verifier que la ",
  "colonne t porte l'annee de chaque ligne ; aucune action n'est requise si c'est le cas."), liste555(k))
# Lignes CSV d'un fichier dont la ligne de donnees k porte l'annee p[k]
# (t = t0 - 1 + p[k]) et les montants x[p[k]], y[p[k]].
lig569 <- function(p, t0 = 1, ent = c("t", "xt", "yt"))
  ser555(ent, list(t0 - 1 + p, x[p], y[p]))
NOMS569 <- c("ok", "erreurs", "xt", "yt", "n", "avertissements_lecture")
r0_569 <- ls555(lig569(1:8))
verifier("Lignes rangees par t (#569) : fichier deja range (t = 1..8) : avertissements_lecture = character(0), xt et yt du fichier, champ en dernier",
         isTRUE(r0_569$ok) && identical(r0_569$avertissements_lecture, character(0)) &&
           identical(names(r0_569), NOMS569) && identical(r0_569$xt, x) && identical(r0_569$yt, y) &&
           identical(r0_569$n, 8L))
verifier("Lignes rangees par t (#569) : les 120 ordres de 5 lignes : information presente si et seulement si l'ordre du fichier differe de celui de t, texte exact, lignes deplacees citees ; xt et yt toujours ceux du fichier range",
         {
           # base::c : un objet c (non fonction) de l'environnement global
           # (laisse par un test plus haut) serait pris par do.call(c, ...).
           perms <- function(v) if (length(v) <= 1) list(v) else
             do.call(base::c, lapply(seq_along(v), function(i) lapply(perms(v[-i]), function(q) c(v[i], q))))
           pp <- perms(1:5); r5 <- ls555(lig569(1:5))
           length(pp) == 120L && all(vapply(pp, function(p) {
             r <- ls555(lig569(p)); bouge <- which(p != seq_along(p))
             attendu <- if (length(bouge)) TRI569(bouge) else character(0)
             isTRUE(r$ok) && identical(r$avertissements_lecture, attendu) &&
               identical(r[c("ok", "erreurs", "xt", "yt", "n")], r5[c("ok", "erreurs", "xt", "yt", "n")])
           }, logical(1)))
         })
verifier("Lignes rangees par t (#569) : 8 lignes inversees (plus de cinq deplacees, liste plafonnee \"1, 2, 3, 4, 5 et 3 autre(s)\") ; cycle des lignes 3, 4, 5 ; annees 2015..2022 et en-tete T : meme regle",
         {
           ri <- ls555(lig569(8:1)); rc <- ls555(lig569(c(1, 2, 4, 5, 3, 6, 7, 8)))
           ra <- ls555(lig569(c(2, 1, 3:8), t0 = 2015)); rT <- ls555(lig569(c(2, 1, 3:8), ent = c("T", "xt", "yt")))
           identical(ri$avertissements_lecture, TRI569(1:8)) &&
             grepl("(ligne(s) de donnees 1, 2, 3, 4, 5 et 3 autre(s) deplacee(s))", ri$avertissements_lecture, fixed = TRUE) &&
             identical(rc$avertissements_lecture, TRI569(3:5)) &&
             identical(ra$avertissements_lecture, TRI569(1:2)) && identical(rT, ra) &&
             identical(ri$xt, x) && identical(rc$yt, y) && identical(ra$xt, x) &&
             identical(ls555(lig569(1:8, t0 = 2015))$avertissements_lecture, character(0))
         })
verifier("Lignes rangees par t (#569) : sans colonne t, aucun tri ni information (character(0)), lignes lues dans l'ordre du fichier",
         {
           p <- c(2, 1, 3:8); r <- ls555(ser555(c("xt", "yt"), list(x[p], y[p])))
           isTRUE(r$ok) && identical(r$avertissements_lecture, character(0)) && identical(r$xt, x[p]) &&
             identical(names(r), NOMS569)
         })
verifier("Lignes rangees par t (#569) : refus inchanges, avertissements_lecture = character(0) et champ present a chaque retour de refus (tableau vide, en-tete bytes, ligne 1 vide, colonne manquante, t en double, ligne vide intercalee, xt non numerique sur fichier permute, t en double, non consecutif, non entier)",
         {
           p <- c(2, 1, 3:8); l <- lig569(p)
           xt_txt <- l; xt_txt[4] <- sub("^([^,]*),[^,]*", "\\1,abc", xt_txt[4])
           refus <- list(engine_lire_donnees_csv(data.frame()),
                         engine_lire_donnees_csv(ser570(c("t", "xt", "yt", NB570))),
                         ls555(c(",,", l)),
                         ls555(ser555(c("t", "xt"), list(p, x[p]))),
                         ls555(ser555(c("t", "xt", "yt", "T"), list(p, x[p], y[p], p))),
                         ls555(append(l, "", after = 3)),
                         ls555(xt_txt),
                         ls555(ser555(c("t", "xt", "yt"), list(c(2, 1, 1, 4:8), x, y))),
                         ls555(ser555(c("t", "xt", "yt"), list(c(2, 1, 4:9), x, y))),
                         ls555(ser555(c("t", "xt", "yt"), list(c(2.5, 1, 3:8), x, y))))
           all(vapply(refus, function(r) identical(r$ok, FALSE) && length(r$erreurs) >= 1L &&
                        identical(names(r), NOMS569) &&
                        identical(r$avertissements_lecture, character(0)), logical(1))) &&
             contient(refus[[7]]$erreurs, "colonne xt : ligne(s) de donnees 3")
         })
if (nzchar(Sys.which("zip")) || requireNamespace("zip", quietly = TRUE)) {
  # Fichier d'ordre p ecrit en classeur (cellules en nombres) puis relu par
  # le lecteur et interprete par engine_lire_donnees_csv().
  xl569 <- function(p) {
    f <- tempfile(fileext = ".xlsx"); on.exit(unlink(f))
    engine_ecrire_xlsx(data.frame(t = p, xt = x[p], yt = y[p]), f)
    list(interne = engine_lire_donnees_csv(engine_lire_xlsx(f)))
  }
  verifier("Lignes rangees par t (#569), classeur : fichier permute (lignes 1 et 2, cycle 3-4-5, inverse) : meme information qu'en CSV, resultat identique au CSV, xt et yt du fichier range",
           all(vapply(list(c(2, 1, 3:8), c(1, 2, 4, 5, 3, 6, 7, 8), 8:1), function(p) {
             rc <- ls555(lig569(p))
             all(vapply(xl569(p), function(r) identical(r, rc) && identical(r$xt, x) && identical(r$yt, y) &&
                          length(r$avertissements_lecture) == 1L, logical(1)))
           }, logical(1))))
  verifier("Lignes rangees par t (#569), classeur : fichier deja range : avertissements_lecture = character(0), resultat identique au CSV",
           all(vapply(xl569(1:8), function(r) identical(r, r0_569) &&
                        identical(r$avertissements_lecture, character(0)), logical(1))))
} else cat("  [saute] lignes rangees par t (#569), classeur : aucune voie d'ecriture xlsx\n")

## --- Information de lecture : aucune colonne t (#770) ------------------------
# Decision CV-23 du mainteneur ; regle et texte d'actuary
# (docs/revues/20261231-revue-version-4.0.0-3/actuary-8-avis-seconde-seance.md,
# § 2), verifies ici mot pour mot. Information dans avertissements_lecture si,
# et seulement si, la serie est acceptee, aucune colonne n'est designee par t
# et une colonne autre que xt et yt porte une valeur ; xt, yt, n et erreurs
# inchanges. Chemins CSV (csv555()) et classeur.
SANS_T770 <- function(cols, n = 8L) sprintf(paste0("Aucune colonne t : les annees n'ont pas ete controlees. ",
  "Colonne(s) non lue(s) : %s. Les %d lignes ont ete prises pour %d annees consecutives, de la plus ancienne ",
  "a la plus recente. Verifier qu'il n'y a ni ligne de total, ni annee manquante ou repetee, ni ordre inverse. ",
  "Si une de ces colonnes porte les annees, lui donner l'en-tete t : l'outil les controlera."), cols, n, n)
ref770 <- ls555(ser555(c("xt", "yt"), list(x, y)))
meme770 <- function(r) identical(r[c("ok", "erreurs", "xt", "yt", "n")], ref770[c("ok", "erreurs", "xt", "yt", "n")])
verifier("Aucune colonne t (#770) : colonne \"annee\" : serie acceptee, information exacte citant \"1 (annee)\", series identiques a celles du fichier sans elle",
         {
           r <- ls555(ser555(c("annee", "xt", "yt"), list(2015:2022, x, y)))
           isTRUE(ref770$ok) && identical(ref770$avertissements_lecture, character(0)) &&
             identical(r$avertissements_lecture, SANS_T770("1 (annee)")) && meme770(r) &&
             identical(names(r), NOMS569)
         })
verifier("Aucune colonne t (#770) : aucune information pour \"xt,yt\" seuls, pour \"t,xt,yt,note\", pour une colonne \"annee\" vide ou faite de blancs, ni pour une colonne vide sans en-tete",
         all(vapply(list(ser555(c("xt", "yt"), list(x, y)),
                         ser555(c("t", "xt", "yt", "note"), list(1:8, x, y, rep("a", 8))),
                         ser555(c("T", "xt", "yt", "annee"), list(1:8, x, y, 2015:2022)),
                         ser555(c("annee", "xt", "yt"), list(rep("", 8), x, y)),
                         ser555(c("annee", "xt", "yt"), list(rep("  ", 8), x, y)),
                         ser555(c("", "xt", "yt"), list(rep("", 8), x, y))),
                    function(l) { r <- ls555(l)
                      meme770(r) && identical(r$avertissements_lecture, character(0)) }, logical(1))))
verifier("Aucune colonne t (#770) : colonne sans en-tete citee \"(sans en-tete)\" ; positions du tableau recu, colonne vide retiree comprise ; une seule valeur suffit ; en-tete en double cite tel que recu",
         identical(ls555(ser555(c("", "xt", "yt"), list(1:8, x, y)))$avertissements_lecture,
                   SANS_T770("1 (sans en-tete)")) &&
           identical(ls555(ser555(c("", "xt", "yt", "annee"), list(rep("", 8), x, y, 2015:2022)))$avertissements_lecture,
                     SANS_T770("4 (annee)")) &&
           identical(ls555(ser555(c("xt", "note", "yt"), list(x, c(rep("", 7), "a"), y)))$avertissements_lecture,
                     SANS_T770("2 (note)")) &&
           identical(ls555(ser555(c("note", "note", "xt", "yt"), list(rep("a", 8), rep("b", 8), x, y)))$avertissements_lecture,
                     SANS_T770("1 (note), 2 (note)")))
verifier("Aucune colonne t (#770) : cinq colonnes citees au plus (\"et 2 autre(s)\")",
         identical(ls555(ser555(c("xt", "yt", paste0("n", 1:7)), c(list(x, y), rep(list(rep("a", 8)), 7))))$avertissements_lecture,
                   SANS_T770("3 (n1), 4 (n2), 5 (n3), 6 (n4), 7 (n5) et 2 autre(s)")))
verifier("Aucune colonne t (#770) : ligne de total : lue comme une 9e annee, information a 9 lignes",
         {
           r <- ls555(ser555(c("annee", "xt", "yt"), list(c(2015:2022, "Total"), c(x, sum(x)), c(y, sum(y)))))
           isTRUE(r$ok) && identical(r$n, 9L) && identical(r$avertissements_lecture, SANS_T770("1 (annee)", 9L))
         })
verifier("Aucune colonne t (#770) : serie refusee (valeur non numerique) : avertissements_lecture = character(0)",
         {
           r <- ls555(ser555(c("annee", "xt", "yt"), list(2015:2022, c("abc", x[-1]), y)))
           !r$ok && identical(r$avertissements_lecture, character(0))
         })
if (nzchar(Sys.which("zip")) || requireNamespace("zip", quietly = TRUE)) {
  verifier("Aucune colonne t (#770), classeur : colonne \"annee\" en nombres, colonne vide : meme information qu'en CSV",
           {
             xl <- function(d) { f <- tempfile(fileext = ".xlsx"); on.exit(unlink(f))
               engine_ecrire_xlsx(d, f); engine_lire_donnees_csv(engine_lire_xlsx(f)) }
             r <- xl(data.frame(annee = 2015:2022, xt = x, yt = y))
             v <- xl(data.frame(annee = rep(NA_real_, 8), xt = x, yt = y))
             meme770(r) && identical(r$avertissements_lecture, SANS_T770("1 (annee)")) &&
               meme770(v) && identical(v$avertissements_lecture, character(0))
           })
} else cat("  [saute] aucune colonne t (#770), classeur : aucune voie d'ecriture xlsx\n")

## --- usp_controle_donnees ----------------------------------------------------
verifier("Controles qualite : 8 lignes ; jeu de test OK sauf credibilite pleine (T < 10)",
         {
           r <- usp_controle_donnees(x, y)
           verd <- vapply(r, function(l) l$verdict, "")
           length(r) == 8 && all(verd %in% c("OK", "ECHEC")) &&
             identical(unname(verd[8]), "ECHEC") && all(verd[1:7] == "OK")
         })
# Issue #33 (defaut releve par audit, repris de l'issue #7), corrige. Avis
# d'actuary du 24/09/2026 : un controle non etabli vaut ECHEC et le dit ;
# sous T = 5, la ligne de credibilite sort ECHEC, bareme non defini.
verifier("Controles qualite : T = 4 donne une ligne ECHEC (et non une erreur R) (#33)",
         {
           r <- usp_controle_donnees(x[1:4], y[1:4])
           l <- r[[8]]
           length(r) == 8 && identical(l$verdict, "ECHEC") &&
             grepl("bareme non defini sous T = 5", l$detail, fixed = TRUE) &&
             identical(r[[1]]$verdict, "ECHEC")
         })
verifier("Controles qualite : un NA donne une ligne ECHEC (et non une erreur R) (#33)",
         {
           r <- usp_controle_donnees(replace(x, 2, NA), y)
           verd <- vapply(r, function(l) l$verdict, "")
           det <- vapply(r, function(l) l$detail, "")
           nx <- c("Strict positivite de x_t", "Absence de doublons parfaits",
                   "Plausibilite du ratio y/x", "Amplitude du volume (stabilite du perimetre)")
           tests <- vapply(r, function(l) l$test, "")
           length(r) == 8 && all(verd[tests %in% nx] == "ECHEC") &&
             all(grepl("controle non etabli : valeur(s) manquante(s)", det[tests %in% nx], fixed = TRUE)) &&
             identical(unname(verd[tests == "Absence de valeurs manquantes"]), "ECHEC") &&
             identical(unname(verd[tests == "Strict positivite de y_t (requise par la lognormale)"]), "OK") &&
             !any(grepl("NA", det[tests %in% nx], fixed = TRUE))
         })
verifier("Controles qualite : jeu de test, huit lignes, aucun detail ne porte la mention 'non etabli'",
         {
           d <- vapply(usp_controle_donnees(x, y), function(l) l$detail, "")
           length(d) == 8L && all(nzchar(d)) && !any(grepl("non etabli", d, fixed = TRUE))
         })

## --- Credibilite pleine et credibilite partielle (issue #131) ----------------
# Lecture R1 de regulatory (commentaire 5927125080 de #131) et decisions du
# mainteneur du 01/10/2026 : le controle "Credibilite pleine atteinte" et
# les avertissements de credibilite partielle lisent c(duree, bareme
# applique), bareme qui entre dans sigma_USP (metadata$bareme) ; la duree est
# le T de l'estimation (I + 1 en reserve no 2), jamais le nombre d'annees
# fournies. Les reperes statistiques (T < 10, I + 1 < 10) sont inchanges.
xc <- 100 * 1.03^(1:20); yc <- 0.7 * xc * (1 + 0.05 * sin(1:20))
ligne_cred <- function(r) Filter(function(l) l$test == "Credibilite pleine atteinte", r)[[1]]
verifier("Credibilite pleine : verdict OK ssi usp_credibilite(T, bareme du segment) == 1, 16 segments, T = 5..20 (#131)",
         all(vapply(seq_len(nrow(SEGMENTS)), function(k) {
           s <- SEGMENTS$segment[k]; a <- SEGMENTS$annexe[k]
           b <- usp_bareme_segment(s, a)
           all(vapply(5:20, function(T) {
             l <- ligne_cred(usp_controle_donnees(xc[1:T], yc[1:T], segment = s, annexe = a))
             identical(l$verdict, if (usp_credibilite(T, b) == 1) "OK" else "ECHEC")
           }, logical(1)))
         }, logical(1))))
verifier("Credibilite pleine : grille de regulatory (II-1, II-5, II-6 : T = 10, 14 non, 15 oui ; II-2, XIV-1 : T = 9 non, 10 oui) (#131)",
         {
           v <- function(T, s, a = "II")
             ligne_cred(usp_controle_donnees(xc[1:T], yc[1:T], segment = s, annexe = a))$verdict
           all(vapply(c(1, 5, 6), function(s)
             v(10, s) == "ECHEC" && v(14, s) == "ECHEC" && v(15, s) == "OK", logical(1))) &&
             v(9, 2) == "ECHEC" && v(10, 2) == "OK" &&
             v(9, 1, "XIV") == "ECHEC" && v(10, 1, "XIV") == "OK"
         })
verifier("Credibilite pleine : detail du bareme applique (segment G(1) / G(2), convention sans segment, saisie #93) (#131)",
         {
           d <- function(...) ligne_cred(usp_controle_donnees(xc[1:10], yc[1:10], ...))$detail
           d1 <- d(segment = 1); d2 <- d(segment = 2); d0 <- d(); ds <- d(segment = 2, bareme = "long")
           grepl("c = 74% ; bareme long du segment II-1 (annexe XVII, G(1))", d1, fixed = TRUE) &&
             grepl("pleine a partir de T = 15", d1, fixed = TRUE) &&
             grepl("c = 100% ; bareme court du segment II-2 (annexe XVII, G(2))", d2, fixed = TRUE) &&
             grepl("court par convention, non determine par la section G", d0, fixed = TRUE) &&
             grepl(paste("bareme long saisi (valeurs de G(1)) : derogation au bareme de la section G",
                         "; bareme reglementaire du segment II-2 : court (G(2)), c = 100%"),
                   ds, fixed = TRUE) &&
             grepl(paste("bareme long saisi (valeurs de G(1)) : saisie declaree comme derogation,",
                         "egale au bareme reglementaire du segment II-1"),
                   d(segment = 1, bareme = "long"), fixed = TRUE) &&
             grepl(paste("bareme long saisi (valeurs de G(1)) : saisie declaree comme derogation,",
                         "bareme reglementaire non determine"), d(bareme = "long"), fixed = TRUE) &&
             identical(ligne_cred(usp_controle_donnees(xc[1:10], yc[1:10], segment = 2,
                                                      bareme = "long"))$verdict, "ECHEC") &&
             # Seul le bareme applique est nomme (ds cite le bareme
             # reglementaire "court (G(2))", sans les mots "bareme court").
             !any(grepl("bareme court", c(d1, ds), fixed = TRUE)) &&
             !any(grepl("bareme long", c(d2, d0), fixed = TRUE))
         })
# Resultat partage (#561) : meme appel run_engine(xc[1:16], yc[1:16], T = 10,
# B = 99) pour les deux assertions qui suivent (duree = T retenu ; serie
# retenue de engine_valider_serie_retenue()) ; lu, jamais modifie.
r_cred16 <- run_engine(xc[1:16], yc[1:16], methode = "premium", segment = 1, annexe = "II",
                       T = 10, B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("Credibilite pleine : duree = T retenu, pas n fourni (run_engine, II-1, n = 16, T = 10 : non atteinte) (#131)",
         {
           r <- r_cred16
           l <- ligne_cred(r$controles)
           r$metadata$T == 10 && r$metadata$n_fournies == 16 && identical(l$verdict, "ECHEC") &&
             grepl("T = 10 ; c = 74%", l$detail, fixed = TRUE) &&
             any(grepl("T = 10 : credibilite partielle, c = 74%", r$validation$avertissements, fixed = TRUE))
         })
verifier("engine_valider_donnees : credibilite partielle ssi c(T, bareme applique) < 1 ; repere T < 10 inchange (#131)",
         {
           a <- function(T, ...) engine_valider_donnees(xc[1:T], yc[1:T], ...)$avertissements
           cp <- function(v) any(grepl("credibilite partielle", v, fixed = TRUE))
           la <- function(v) any(grepl("lois asymptotiques peu fiables", v, fixed = TRUE))
           cp(a(10, segment = 1)) && cp(a(14, segment = 1)) && !cp(a(15, segment = 1)) &&
             !cp(a(10, segment = 2)) && cp(a(9, segment = 2)) && !cp(a(10, segment = 1, annexe = "XIV")) &&
             cp(a(10, segment = 2, bareme = "long")) && !cp(a(10)) && cp(a(8)) &&
             !la(a(10, segment = 1)) && la(a(9, segment = 2)) && la(a(8))
         })
verifier("engine_valider_donnees / mw_valider_triangle : bareme ou segment invalide refuse sans erreur R (#131)",
         {
           v1 <- engine_valider_donnees(x, y, bareme = "co")
           v2 <- engine_valider_donnees(x, y, segment = 7, annexe = "XIV")
           v3 <- mw_valider_triangle(t5, bareme = "lng")
           v4 <- engine_valider_donnees(x, y, bareme = c(a = "long"))
           v5 <- mw_valider_triangle(t5, bareme = structure("court", classe = "x"))
           !v1$ok && contient(v1$erreurs, "bareme = \"co\"") && !v2$ok &&
             contient(v2$erreurs, "Segment 7 inconnu dans l'annexe XIV") &&
             !v3$ok && contient(v3$erreurs, "bareme = \"lng\"") &&
             !v4$ok && contient(v4$erreurs, "(sans attribut)") &&
             !v5$ok && contient(v5$erreurs, "(sans attribut)")
         })
verifier("mw_valider_triangle : segment invalide ne masque pas une cellule manquante, les deux erreurs sont rapportees (#131)",
         {
           m <- triangle(6); m[1, 1] <- NA
           r <- mw_valider_triangle(m, segment = 99)
           !r$ok && length(r$erreurs) == 2L &&
             contient(r$erreurs, "Cellule observee manquante : annee d'accident i = 0, annee de developpement j = 0.") &&
             contient(r$erreurs, "Segment 99 inconnu dans l'annexe II.") &&
             !length(r$avertissements)
         })
verifier("engine_valider_serie_retenue : serie tronquee a T comme run_engine() (n = 16, T = 10, II-1 : c = 74%) (#131)",
         {
           sr <- engine_valider_serie_retenue(xc[1:16], yc[1:16], T = 10, methode = "premium",
                                              nature_donnees = "brutes", segment = 1)
           r <- r_cred16
           identical(sr$validation, r$validation) && identical(sr$xt, xc[7:16]) &&
             identical(sr$yt, yc[7:16]) &&
             contient(sr$validation$avertissements, "T = 10 : credibilite partielle, c = 74%")
         })
verifier("engine_valider_serie_retenue : T refuse = meme validation que run_engine() (serie non tronquee, avertissements retires) (#131, #87)",
         all(vapply(list(NA, 5.5, 20, 4), function(Tr) {
           sr <- engine_valider_serie_retenue(xc[1:16], yc[1:16], T = Tr, methode = "premium",
                                              nature_donnees = "brutes", segment = 1)
           r <- run_engine(xc[1:16], yc[1:16], methode = "premium", segment = 1, annexe = "II",
                           T = Tr, B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           identical(sr$validation, r$validation) && !sr$validation$ok &&
             length(sr$xt) == 16 && !length(sr$validation$avertissements)
         }, logical(1))))
# Series de longueurs differentes avec T (issue #482) : la troncature a T
# coupait les deux series sur les indices de xt ; yt plus long passait la
# validation (yt mal apparie, valeurs recentes ecartees), yt plus court etait
# refuse pour "Valeurs manquantes". Contrat : aucune troncature, refus par le
# motif de longueur, meme validation avec ou sans T, dans
# engine_valider_serie_retenue() (apercu de l'application) et run_engine().
verifier("#482 : xt et yt de longueurs differentes avec T valide : refus par le motif de longueur, meme validation que sans T, serie non tronquee, moteur et run_engine()",
         all(vapply(list(c(10L, 12L), c(10L, 9L), c(12L, 10L)), function(nn) {
           xt <- xc[seq_len(nn[1])]; yt <- yc[seq_len(nn[2])]
           motif <- sprintf("xt (%d valeurs) et yt (%d valeurs) doivent avoir la meme longueur.",
                            nn[1], nn[2])
           s8 <- engine_valider_serie_retenue(xt, yt, T = 8, methode = "premium",
                                              nature_donnees = "brutes", segment = 1)
           s0 <- engine_valider_serie_retenue(xt, yt, methode = "premium",
                                              nature_donnees = "brutes", segment = 1)
           r8 <- run_engine(xt, yt, methode = "premium", segment = 1, annexe = "II",
                            T = 8, B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           r0 <- run_engine(xt, yt, methode = "premium", segment = 1, annexe = "II",
                            B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           !s8$validation$ok && identical(s8$validation, s0$validation) &&
             identical(s8$xt, xt) && identical(s8$yt, yt) &&
             identical(s8$validation$erreurs, motif) &&
             !isTRUE(r8$ok) && !isTRUE(r0$ok) &&
             identical(r8$validation, s8$validation) &&
             identical(r0$validation, s0$validation)
         }, logical(1))))

## --- Validation des seules annees retenues (non-regression de #154) ---------
# Reproduction de l'issue #154 (resolue en code par #131, fcbef03 et
# 859ac7d) : n = 10 annees fournies, T = 8 retenues (les plus recentes) ; les
# deux annees ecartees portent des valeurs que engine_valider_donnees()
# refuserait ou signalerait sur la serie entiere. Le contrat fixe :
# engine_valider_serie_retenue() et run_engine() ne valident que les T
# annees retenues (lecture (A) de #104) ; la marge Delta et les
# avertissements portent sur ces seules annees.
x154 <- function(a) c(a, 100, x); y154 <- function(a) c(a, 50, y)
args154 <- list(T = 8, methode = "premium", nature_donnees = "brutes", segment = 1L)
sr154 <- function(xt, yt, ...)
  do.call(engine_valider_serie_retenue, c(list(xt, yt), args154, list(...)))
re154 <- function(xt, yt, ...)
  do.call(run_engine, c(list(xt, yt), args154, list(annexe = "II", B = 99, date_reference = DATE_REFERENCE_TESTS), list(...)))
verifier("#154 : annee refusable hors des T retenues (x_1 = NA, n = 10, T = 8) : moteur ok, run_engine() ok, serie entiere refusee",
         {
           xn <- x154(NA); yn <- y154(1e6)
           v <- engine_valider_donnees(xn, yn)
           sr <- sr154(xn, yn); r <- re154(xn, yn)
           !v$ok && contient(v$erreurs, "Valeurs manquantes") &&
             sr$validation$ok && identical(sr$validation$T, 8L) &&
             identical(sr$xt, x) && identical(sr$yt, y) &&
             isTRUE(r$ok) && identical(r$validation, sr$validation) &&
             r$metadata$T == 8 && r$metadata$n_fournies == 10
         })
verifier("#154 : toute valeur refusable de l'annee ecartee (NA, NaN, 0, -1, Inf, sur xt ou yt) laisse la serie retenue valide",
         all(vapply(list(NA_real_, NaN, 0, -1, Inf), function(a) {
           v1 <- sr154(x154(a), y154(50))$validation
           v2 <- sr154(x154(100), y154(a))$validation
           v1$ok && v2$ok && !engine_valider_donnees(x154(a), y154(50))$ok &&
             !engine_valider_donnees(x154(100), y154(a))$ok
         }, logical(1))))
verifier("#154 : marge Delta comparee a la moyenne des T retenues (85.005), dans les deux sens, moteur et run_engine()",
         {
           # Annees ecartees elevees : moyenne des n = 100073.0 ; Delta = 90 >=
           # 85.005 est refusee, alors qu'elle passerait sur les n annees.
           xh <- x154(100); yh <- y154(1e6)
           sh <- sr154(xh, yh, delta_equiv = 90); rh <- re154(xh, yh, delta_equiv = 90)
           # Annees ecartees faibles : moyenne des n = 68.204 ; Delta = 70 <
           # 85.005 est acceptee, alors qu'elle serait refusee sur les n annees.
           xb <- c(1, 1, x); yb <- c(1, 1, y)
           sb <- sr154(xb, yb, delta_equiv = 70); rb <- re154(xb, yb, delta_equiv = 70)
           proche(mean(y), 85.005) &&
             engine_valider_donnees(xh, yh, delta_equiv = 90)$ok &&
             !sh$validation$ok && contient(sh$validation$erreurs,
                                                   "perte moyenne (85.005)") &&
             !isTRUE(rh$ok) && identical(rh$validation, sh$validation) &&
             !engine_valider_donnees(xb, yb, delta_equiv = 70)$ok &&
             sb$validation$ok && isTRUE(rb$ok) && identical(rb$validation, sb$validation)
         })
verifier("#154 : avertissements calcules sur les T retenues (ratio et amplitude des annees ecartees absents, T = 8 affiche)",
         {
           xw <- c(1, 100, x); yw <- c(1e4, 50, y)
           an <- engine_valider_donnees(xw, yw)$avertissements
           at <- sr154(xw, yw)$validation$avertissements
           contient(an, "Ratio y_t/x_t hors de la plage") && contient(an, "Amplitude des volumes") &&
             !contient(an, "T = 8") &&
             !contient(at, "Ratio y_t/x_t hors de la plage") && !contient(at, "Amplitude des volumes") &&
             contient(at, "T = 8 : credibilite partielle") && contient(at, "T = 8 : lois asymptotiques") &&
             !contient(at, "T = 10")
         })
verifier("mw_valider_triangle : credibilite partielle ssi c(I + 1, bareme applique) < 1 ; repere I + 1 < 10 inchange (#131)",
         {
           a <- function(n, ...) mw_valider_triangle(triangle(n), ...)$avertissements
           cp <- function(v) any(grepl("credibilite partielle", v, fixed = TRUE))
           vb <- function(v) any(grepl("estimateurs de variance tres bruites", v, fixed = TRUE))
           all(vapply(c(10, 12, 14), function(n) cp(a(n, segment = 1)), logical(1))) &&
             !cp(a(15, segment = 1)) && cp(a(8, segment = 1)) && vb(a(8, segment = 1)) &&
             !cp(a(10, segment = 2)) && !vb(a(10, segment = 2)) &&
             cp(a(10, segment = 2, bareme = "long")) &&
             any(grepl("I + 1 = 10 annees d'accident (duree, G(3)(c)) : credibilite partielle, c = 74%",
                       a(10, segment = 1), fixed = TRUE))
         })

## --- usp_lire_vecteur / usp_charger ------------------------------------------
fx <- tempfile(fileext = ".csv"); fy <- tempfile(fileext = ".csv")
writeLines(c("x", "100", "110", "120", "130", "140"), fx)
writeLines(c("70", "80", "85", "90", "99"), fy)
verifier("Lecture vecteur : avec ou sans en-tete ; T = n dernieres annees",
         {
           r <- usp_charger(fx, fy)
           r2 <- usp_charger(fx, fy, T = 3)
           identical(r$x, c(100, 110, 120, 130, 140)) && identical(r$y, c(70, 80, 85, 90, 99)) &&
             identical(r2$x, c(120, 130, 140)) && r2$T == 3
         })
verifier("Lecture vecteur : longueurs differentes et T trop grand refuses",
         {
           fz <- tempfile(fileext = ".csv"); writeLines(c("1", "2", "3"), fz)
           leve_erreur(usp_charger(fx, fz)) && leve_erreur(usp_charger(fx, fy, T = 6))
         })
# Issue #33 (defaut releve par audit, repris de l'issue #7), corrige : une
# cellule vide etait retiree en silence ; deux vides a des annees differentes
# donnaient deux series de meme longueur mais DECALEES.
verifier("Lecture vecteur : cellule vide refusee (pas de decalage silencieux des annees) (#33)",
         {
           fx2 <- tempfile(fileext = ".csv"); fy2 <- tempfile(fileext = ".csv")
           writeLines(c("x", "100", "", "120", "130", "140", "150"), fx2)
           writeLines(c("y", "70", "80", "", "90", "95", "99"), fy2)
           e <- tryCatch(usp_charger(fx2, fy2), error = function(e) conditionMessage(e))
           is.character(e) && grepl("Cellule(s) vide(s) en position 2", e, fixed = TRUE)
         })
verifier("Lecture vecteur : valeur non numerique au milieu refusee ; separateur final et lignes vides finales toleres",
         {
           f1 <- tempfile(); writeLines(c("100", "110", "abc", "130"), f1)
           f2 <- tempfile(); writeLines(c("100,110,120,130,140,", "", ""), f2)
           f3 <- tempfile(); writeLines(c("x,100,110,,130,140"), f3)
           leve_erreur(usp_lire_vecteur(f1)) && leve_erreur(usp_lire_vecteur(f3)) &&
             identical(usp_lire_vecteur(f2), c(100, 110, 120, 130, 140))
         })
# Audit de #33 (C1) : l'ancien lecteur sautait les lignes vides ; celles de
# tete (avant l'en-tete ou entre l'en-tete et la premiere valeur) restent
# sans effet. Seule une cellule vide au milieu de la serie est refusee.
verifier("Lecture vecteur : lignes vides de tete ou apres l'en-tete ignorees, vide au milieu refuse avec sa position (#33)",
         {
           lit <- function(l) { f <- tempfile(); writeLines(l, f, useBytes = TRUE); usp_lire_vecteur(f) }
           msg <- function(l) tryCatch(lit(l), error = function(e) conditionMessage(e))
           identical(lit(c("", "100", "110")), c(100, 110)) &&
             identical(lit(c("x", "", "100", "110")), c(100, 110)) &&
             identical(lit(c("", "", "x", "", "100", "110", "")), c(100, 110)) &&
             identical(lit(c("", "100,110,120")), c(100, 110, 120)) &&
             identical(lit(c(",100,110")), c(100, 110)) &&
             grepl("Cellule(s) vide(s) en position 2", msg(c("", "x", "100", "", "110")), fixed = TRUE)
         })
verifier("Lecture vecteur : tableau a plusieurs lignes et colonnes refuse (format non reconnu)",
         {
           f <- tempfile(); writeLines(c("a,b", "1,2", "3,4"), f)
           leve_erreur(usp_lire_vecteur(f))
         })
# Revue finale de la branche (#33) : le format en ligne avec en-tete (ligne 1
# = en-tetes non numeriques, ligne 2 = la serie), lu par l'ancien lecteur,
# etait refuse comme tableau. Retabli par decision du mainteneur du
# 25/09/2026 ; tout autre tableau reste refuse, sans aplatissement.
verifier("Lecture vecteur : serie en ligne avec ligne d'en-tetes acceptee (sep ',' et ';', dec ',') (#33)",
         {
           lit <- function(l, sep = ",", dec = ".") {
             f <- tempfile(); writeLines(l, f, useBytes = TRUE); usp_lire_vecteur(f, sep, dec)
           }
           identical(lit(c("a2017,a2018,a2019,a2020", "104.2,102.25,109.34,114.64")),
                     c(104.2, 102.25, 109.34, 114.64)) &&
             identical(lit(c("a2017;a2018;a2019;a2020", "104,2;102,25;109,34;114,64"), ";", ","),
                       c(104.2, 102.25, 109.34, 114.64)) &&
             identical(lit("104.2,102.25,109.34,114.64"), c(104.2, 102.25, 109.34, 114.64))
         })
verifier("Lecture vecteur : 2 lignes numeriques ou 3 lignes x n refusees (tableau, pas d'aplatissement) (#33)",
         {
           msg <- function(l) {
             f <- tempfile(); writeLines(l, f, useBytes = TRUE)
             tryCatch(usp_lire_vecteur(f), error = function(e) conditionMessage(e))
           }
           grepl("Format non reconnu", msg(c("1,2,3", "4,5,6")), fixed = TRUE) &&
             grepl("Format non reconnu", msg(c("a,b,c", "1,2,3", "4,5,6")), fixed = TRUE) &&
             grepl("Format non reconnu", msg(c("a,2018,c", "1,2,3")), fixed = TRUE)
         })
verifier("Lecture vecteur : cellule vide au milieu d'une serie en ligne avec en-tetes refusee avec sa position (#33)",
         {
           f <- tempfile(); writeLines(c("a2017;a2018;a2019;a2020", "104,2;;109,34;114,64"), f)
           e <- tryCatch(usp_lire_vecteur(f, ";", ","), error = function(e) conditionMessage(e))
           is.character(e) && grepl("Cellule(s) vide(s) en position 2", e, fixed = TRUE)
         })
# Issue #95 : serie en ligne avec ligne d'en-tetes ; une valeur manquante de
# bord (cellule vide ecartee) ou en surnombre passait sans message. Decision
# du mainteneur : alignement colonne par colonne (en-tete non vide et valeur,
# ou rien) ; etiquette de ligne admise, sauf "NA", "-" ou nombre ecrit avec
# l'autre separateur decimal.
# useBytes = TRUE : les chaines non ASCII ("\u2013"...) sont ecrites en
# octets UTF-8 quelle que soit la locale (sous LC_ALL = C, writeLines() sans
# useBytes les ecrivait "<U+2013>" ; audit de la reprise de #102).
msg_ligne <- function(l, sep = ",", dec = ".") {
  f <- tempfile(); writeLines(l, f, useBytes = TRUE)
  tryCatch(usp_lire_vecteur(f, sep, dec), error = function(e) conditionMessage(e))
}
# is.character(txt) : une serie lue (numerique) au lieu d'un refus fait
# echouer le test proprement (audit de #102).
a_motif <- function(txt, ...)
  is.character(txt) && all(vapply(c(...), function(p) grepl(p, txt, fixed = TRUE), TRUE))
verifier("Lecture vecteur : serie en ligne, valeur manquante de bord ou en surnombre refusee, colonnes fautives et decomptes donnes (#95) ; lignes de longueurs differentes refusees des la lecture (#717)",
         a_motif(msg_ligne(c("a,b,c,d", "1,2,3,")),
                 "colonne 4 : en-tete \"d\" sans valeur", "3 valeur(s) pour 4 en-tete(s) non vide(s)") &&
           a_motif(msg_ligne(c("a,b,c,d", ",2,3,4")),
                   "colonne 1 : en-tete \"a\" sans valeur", "3 valeur(s) pour 4 en-tete(s) non vide(s)") &&
           a_motif(msg_ligne(c("a,b", "1,2,3")), "la ligne 1 du fichier compte 2 valeur(s)", "(ligne(s) 2 : 3)") &&
           a_motif(msg_ligne(c("a,b,", "1,2,3")),
                   "colonne 3 : valeur \"3\" sans en-tete", "3 valeur(s) pour 2 en-tete(s) non vide(s)"))
verifier("Lecture vecteur : serie en ligne, en-tetes et valeurs decales ou en-tete vide intercale refuses colonne par colonne (#95)",
         a_motif(msg_ligne(c("a,b,c,", ",2,3,4")),
                 "colonne 1 : en-tete \"a\" sans valeur ; colonne 4 : valeur \"4\" sans en-tete") &&
           a_motif(msg_ligne(c("a,b,,d", "1,2,3,4")), "colonne 3 : valeur \"3\" sans en-tete") &&
           a_motif(msg_ligne(c("a,,c", "1,2,3")), "colonne 2 : valeur \"2\" sans en-tete") &&
           a_motif(msg_ligne(c("serie,a2017,a2018", ",1,2")),
                   "colonne 1 : en-tete \"serie\" sans valeur", "retirer son en-tete"))
# Depuis #102 (regle stricte), ces trois cellules, sous un en-tete non vide,
# sont refusees par le message de la regle stricte, qui cite la cellule, sa
# colonne et, pour une cellule a l'allure d'un nombre, le separateur decimal
# attendu ; le predicat en position d'etiquette (sous une cellule d'angle
# vide) est exerce au test suivant.
verifier("Lecture vecteur : serie en ligne, etiquette \"NA\", \"-\" ou nombre a l'autre separateur decimal refusee (#95)",
         a_motif(msg_ligne(c("a,b,c", "NA,2,3")), "cellule \"NA\" (colonne 1)", "etiquette") &&
           a_motif(msg_ligne(c("a,b,c", "-,2,3")), "cellule \"-\" (colonne 1)", "etiquette") &&
           a_motif(msg_ligne(c("a2017;a2018;a2019", "1,5;2;3"), ";", "."),
                   "cellule \"1,5\" (colonne 1)", "separateur decimal"))
# Avis d'actuary : predicat unique .allure_manquante_ou_nombre(), applique a
# l'etiquette du format avec en-tetes et a l'en-tete des autres formats.
# Adapte a #102 (regle stricte) : l'etiquette n'est admise que sous une
# cellule d'angle vide ; la ligne d'en-tetes commence donc par une cellule
# vide pour que le predicat soit exerce en position d'etiquette.
verifier("Lecture vecteur : etiquette NaN, #N/A, N/A, n.d., 1 234, 1.234,5 (dec ',') ou 1,234.5 (dec '.') refusee (#95)",
         a_motif(msg_ligne(c(",b,c", "NaN,2,3")), "cellule \"NaN\" (colonne 1), en position d'etiquette") &&
           a_motif(msg_ligne(c(",b,c", "#N/A,2,3")), "cellule \"#N/A\"", "valeur manquante") &&
           a_motif(msg_ligne(c(",b,c", "N/A,2,3")), "cellule \"N/A\"", "etiquette") &&
           a_motif(msg_ligne(c(",b,c", "n.d.,2,3")), "cellule \"n.d.\"", "etiquette") &&
           a_motif(msg_ligne(c(",b,c", "1 234,2,3")), "cellule \"1 234\"", "etiquette") &&
           a_motif(msg_ligne(c(";b;c", "1.234,5;2;3"), ";", ","), "cellule \"1.234,5\"", "etiquette") &&
           a_motif(msg_ligne(c(";b;c", "1,234.5;2;3"), ";", "."), "cellule \"1,234.5\"", "etiquette"))
verifier("Lecture vecteur : en-tete NA, - ou NaN refuse en format ligne sans en-tetes et en format colonne (#95)",
         {
           en_tete <- "en position d'en-tete (premiere cellule non vide)"
           all(vapply(c("NA", "-", "NaN"), function(z)
             a_motif(msg_ligne(paste0(z, ",2,3")), paste0("cellule \"", z, "\" ", en_tete)) &&
               a_motif(msg_ligne(c(z, "2", "3")), paste0("cellule \"", z, "\" ", en_tete)), TRUE))
         })
# Adapte a #102 (decision du mainteneur du 28/09/2026) : "12a" (commence par
# un chiffre), "--" et "." (faits de tirets et de points) passent de la liste
# des cellules admises a celle des cellules refusees.
verifier("Predicat .allure_manquante_ou_nombre() : manquants et nombres refuses, TRUE et en-tetes ordinaires admis (#95, #102)",
         {
           # Espace insecable en UTF-8 (C2 A0) et en Windows-1252 (A0) ; deux
           # appels successifs (un litteral dans gsub() donnait un resultat
           # instable sous une locale Windows-1252).
           nbsp <- paste0("1", intToUtf8(160), "234")
           nbsp1252 <- rawToChar(as.raw(c(0x31, 0xa0, 0x32, 0x33, 0x34)))
           oui <- c("NA", "nan", "N/A", "#n/a", "N.D.", "-", "1,5", "1 234", nbsp, nbsp1252,
                    "1.234,5", "1,234.5", "'1'234", "+3", "12a", "--", ".")
           identical(.allure_manquante_ou_nombre(oui), rep(TRUE, 17)) &&
             identical(.allure_manquante_ou_nombre(oui), rep(TRUE, 17)) &&
             identical(.allure_manquante_ou_nombre(
               c("TRUE", "x", "a2017", "serie", "annee", "", "NA2", NA)), rep(FALSE, 8))
         })
verifier("Lecture vecteur : cellule d'espaces sous un en-tete refusee a l'alignement (colonne 1 : en-tete \"a\" sans valeur) (#95)",
         a_motif(msg_ligne(c("a,b,c", "\"   \",2,3")), "colonne 1 : en-tete \"a\" sans valeur"))
# Adapte a #102 : l'etiquette x est lue sous une cellule d'angle vide (sous
# "serie", elle est refusee : regle stricte) et l'en-tete "12a" est refuse
# (commence par un chiffre).
verifier("Lecture vecteur : formats sains inchanges (en-tete x en colonne, etiquette x, en-tetes a2017...) (#95, #102)",
         {
           lit <- function(l, sep = ",", dec = ".") { f <- tempfile(); writeLines(l, f, useBytes = TRUE); usp_lire_vecteur(f, sep, dec) }
           identical(lit(c("x", "1", "2", "3")), c(1, 2, 3)) &&
             identical(lit("x,1,2,3"), c(1, 2, 3)) &&
             identical(lit(c(",a2017,a2018", "x,1,2")), c(1, 2)) &&
             a_motif(msg_ligne(c("12a", "1", "2")), "cellule \"12a\" en position d'en-tete") &&
             identical(lit(c("a2017;a2018;a2019", "1,5;2;3"), ";", ","), c(1.5, 2, 3))
         })
# Audit (mineur 2) et avis d'actuary : espace fine insecable U+202F (octets
# E2 80 AF) traitee comme une espace ; exception des etiquettes d'exercice
# AAAA-AA / AAAA-AAAA ; valeurs non finies refusees des la lecture.
verifier("Predicat .allure_manquante_ou_nombre() : U+202F reconnue, 12.2017, +1 et '2017 refuses, 2017-2018 et 2017-18 admis (#95)",
         {
           fine <- rawToChar(as.raw(c(0x31, 0xe2, 0x80, 0xaf, 0x32, 0x33, 0x34)))
           identical(.allure_manquante_ou_nombre(c(fine, "12.2017", "+1", "'2017")), rep(TRUE, 4)) &&
             identical(.allure_manquante_ou_nombre(c("2017-2018", "2017-18")), c(FALSE, FALSE))
         })
# Adapte a #102 (regle stricte) : etiquettes lues sous une cellule d'angle vide.
verifier("Lecture vecteur : en-tete ou etiquette 1<U+202F>234 et '2017 refuses ; 2017-2018 et 2017-18 admis en en-tete et en etiquette (#95)",
         {
           lit_brut <- function(r, sep = ",") {
             f <- tempfile(); writeBin(r, f)
             tryCatch(usp_lire_vecteur(f, sep), error = function(e) conditionMessage(e))
           }
           fine <- as.raw(c(0x31, 0xe2, 0x80, 0xaf, 0x32, 0x33, 0x34))
           a_motif(lit_brut(c(fine, charToRaw("\n1\n2\n"))), "en position d'en-tete") &&
             a_motif(lit_brut(c(charToRaw(",b,c\n"), fine, charToRaw(",2,3\n"))),
                     "(colonne 1), en position d'etiquette") &&
             a_motif(msg_ligne(c("'2017", "1", "2")), "cellule \"'2017\" en position d'en-tete") &&
             identical(msg_ligne(c("2017-2018", "1", "2")), c(1, 2)) &&
             identical(msg_ligne(c("2017-18", "1", "2")), c(1, 2)) &&
             identical(msg_ligne(c(",b,c", "2017-2018,1,2")), c(1, 2)) &&
             identical(msg_ligne(c(",b,c", "2017-18,1,2")), c(1, 2)) &&
             # Variante au tiret demi-cadratin U+2013, admise (reprise de #102, C2)
             identical(msg_ligne(c("2017\u201318", "1", "2")), c(1, 2)) &&
             identical(msg_ligne(c(",b,c", "2017\u201318,1,2")), c(1, 2)) &&
             identical(.allure_manquante_ou_nombre(c("2017\u201318", "2017\u20132018")), c(FALSE, FALSE))
         })
verifier("Lecture vecteur : Inf, -Inf en tete ou au milieu de la serie refuses a la lecture avec leur position",
         a_motif(msg_ligne("Inf,2,3"), "non numerique(s) en position 1", "\"Inf\"") &&
           a_motif(msg_ligne(c("Inf", "2", "3")), "non numerique(s) en position 1", "\"Inf\"") &&
           a_motif(msg_ligne(c("x", "1", "-Inf", "3")), "non numerique(s) en position 2", "\"-Inf\"") &&
           a_motif(msg_ligne("1,2,Inf"), "non numerique(s) en position 3", "\"Inf\""))
verifier("Lecture vecteur : serie en ligne, vide au milieu de la ligne de valeurs : message #33 inchange (#95)",
         a_motif(msg_ligne(c("a,b,c", "1,,3")), "Cellule(s) vide(s) en position 2"))
# Adapte a #102 (regle stricte) : l'etiquette "x" sous l'en-tete "serie",
# admise depuis le 26/09, est refusee ; sous une cellule d'angle vide, elle
# reste admise.
verifier("Lecture vecteur : serie en ligne, colonnes alignees acceptees (colonne vide de bord, etiquette de ligne sous angle vide) (#95, #102)",
         {
           lit <- function(l) { f <- tempfile(); writeLines(l, f, useBytes = TRUE); usp_lire_vecteur(f) }
           identical(lit(c(",b,c,d", ",2,3,4")), c(2, 3, 4)) &&
             identical(lit(c("a,b,c,d,", "1,2,3,4,")), c(1, 2, 3, 4)) &&
             a_motif(msg_ligne(c("serie,a2017,a2018", "x,1,2")), "cellule \"x\" (colonne 1)",
                     "l'en-tete \"serie\" au-dessus d'elle n'est pas vide") &&
             identical(lit(c(",a2017,a2018", "x,1,2")), c(1, 2)) &&
             identical(lit(c("a,b,c", "1,2,3", "")), c(1, 2, 3))
         })
# Issue #96 : BOM UTF-8 (EF BB BF) en tete du fichier. Fichiers ecrits en
# binaire ; lecture dans la locale courante, puis, si le systeme l'accepte,
# sous LC_CTYPE = "C" (non UTF-8, ou le defaut se manifestait), la locale
# de l'appelant etant restauree en sortie.
bom_csv <- function(txt) {
  f <- tempfile(fileext = ".csv")
  writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw(txt)), f)
  f
}
lit_bom <- function() list(
  usp_lire_vecteur(bom_csv("1,2,3\n")),
  usp_lire_vecteur(bom_csv("1\n2\n3\n")),
  usp_lire_vecteur(bom_csv("x\n1\n2\n3\n")),
  usp_lire_vecteur(bom_csv("a2017;a2018;a2019\n1,5;2;3\n"), ";", ","))
attendu_bom <- list(c(1, 2, 3), c(1, 2, 3), c(1, 2, 3), c(1.5, 2, 3))
verifier("Lecture vecteur : CSV avec BOM ecrit en binaire lu sans perte dans la locale courante (#96)",
         identical(lit_bom(), attendu_bom))
# Evalue f() sous LC_CTYPE = "C" et restaure la locale de l'appelant ; rend
# "locale C indisponible" (avec un message visible) si le systeme refuse la
# locale ou si elle reste UTF-8, l'assertion etant alors neutre.
sous_locale_c <- function(f) {
  avant <- Sys.getlocale("LC_CTYPE")
  r <- tryCatch({
    pose <- suppressWarnings(Sys.setlocale("LC_CTYPE", "C"))
    if (!nzchar(pose) || isTRUE(l10n_info()[["UTF-8"]])) "locale C indisponible" else f()
  }, finally = suppressWarnings(Sys.setlocale("LC_CTYPE", avant)))
  if (!identical(Sys.getlocale("LC_CTYPE"), avant)) stop("locale LC_CTYPE non restauree")
  if (identical(r, "locale C indisponible"))
    cat("  [saute] assertion sous LC_CTYPE = C (#96, #99) : locale C indisponible ou UTF-8\n")
  r
}
verifier("Lecture vecteur : CSV avec BOM lu sans perte sous LC_CTYPE = C (non UTF-8), locale restauree (#96)",
         {
           r <- sous_locale_c(lit_bom)
           identical(r, "locale C indisponible") || identical(r, attendu_bom)
         })
# Lecteurs de l'application (read.csv avec en-tete, puis engine_lire_*) : hors
# locale UTF-8, le BOM altere le premier nom de colonne ("X...t" sous C).
verifier("Lecture t, xt, yt : CSV avec BOM lu par read.csv sous LC_CTYPE = C, colonne t reconnue et controlee (#96)",
         {
           r <- sous_locale_c(function() {
             ok <- engine_lire_donnees_csv(utils::read.csv(
               bom_csv("t,xt,yt\n2,11,21\n1,10,20\n3,12,22\n"), stringsAsFactors = FALSE))
             trou <- engine_lire_donnees_csv(utils::read.csv(
               bom_csv("t,xt,yt\n1,10,20\n3,12,22\n"), stringsAsFactors = FALSE))
             list(isTRUE(ok$ok) && identical(ok$xt, c(10, 11, 12)) && identical(ok$yt, c(20, 21, 22)),
                  !trou$ok && contient(trou$erreurs, "non consecutives"))
           })
           identical(r, "locale C indisponible") || identical(r, list(TRUE, TRUE))
         })
verifier("Lecture triangle : CSV 5 x 5 avec colonne i et BOM lu par read.csv sous LC_CTYPE = C, ok = TRUE (#96)",
         {
           tri <- paste0("i,d1,d2,d3,d4,d5\n1,100,150,170,180,185\n2,110,160,180,190,\n",
                         "3,120,175,195,,\n4,130,185,,,\n5,140,,,,\n")
           r <- sous_locale_c(function() {
             v <- engine_lire_triangle(utils::read.csv(bom_csv(tri), stringsAsFactors = FALSE,
                                                       row.names = NULL))
             isTRUE(v$ok) && identical(dim(v$triangle), c(5L, 5L)) && identical(v$triangle[1, 1], 100)
           })
           identical(r, "locale C indisponible") || isTRUE(r)
         })
verifier("Retrait du BOM d'un nom de colonne : formes brute, \"X...\", \"X.U.FEFF.\" et EF 2E 2E ; autres noms intacts (#96)",
         {
           b <- function(...) rawToChar(as.raw(c(...)))
           identical(.nom_sans_bom(b(0xef, 0xbb, 0xbf, 0x74)), "t") &&
             identical(.nom_sans_bom("X...t"), "t") && identical(.nom_sans_bom("X.U.FEFF.i"), "i") &&
             identical(.nom_sans_bom(b(0xef, 0x2e, 0x2e, 0x78, 0x74)), "xt") &&
             identical(.nom_sans_bom("t"), "t") && identical(.nom_sans_bom("X..."), "X...") &&
             identical(.nom_sans_bom("X.1"), "X.1") && identical(.nom_sans_bom(NA_character_), NA_character_)
         })
verifier("Retrait du BOM : .sans_bom() retire EF BB BF de tete seulement, laisse le reste intact (#96)",
         {
           s <- rawToChar(as.raw(c(0xef, 0xbb, 0xbf, 0x31, 0x32)))
           identical(.sans_bom(s), "12") && identical(.sans_bom("12"), "12") &&
             identical(.sans_bom(""), "") && identical(.sans_bom(NA_character_), NA_character_) &&
             identical(.sans_bom(rawToChar(as.raw(c(0x31, 0xef, 0xbb, 0xbf)))),
                       rawToChar(as.raw(c(0x31, 0xef, 0xbb, 0xbf))))
         })

# Issue #99 : CSV encode en Windows-1252 (octets non UTF-8) lu sous une locale
# UTF-8. trimws() puis as.numeric() levaient une erreur R brute ("input string
# 1 is invalid UTF-8") avant tout controle. Fichiers ecrits en binaire, lus
# dans la locale courante, sous LC_CTYPE = C et sous une locale UTF-8
# (C.UTF-8, sinon en_US.UTF-8), la locale de l'appelant etant restauree.
sous_locale_utf8 <- function(f) {
  avant <- Sys.getlocale("LC_CTYPE")
  r <- tryCatch({
    pose <- ""
    for (loc in c("C.UTF-8", "C.utf8", "en_US.UTF-8", "fr_FR.UTF-8")) {
      pose <- suppressWarnings(Sys.setlocale("LC_CTYPE", loc))
      if (nzchar(pose) && isTRUE(l10n_info()[["UTF-8"]])) break
    }
    if (!nzchar(pose) || !isTRUE(l10n_info()[["UTF-8"]])) "locale UTF-8 indisponible" else f()
  }, finally = suppressWarnings(Sys.setlocale("LC_CTYPE", avant)))
  if (!identical(Sys.getlocale("LC_CTYPE"), avant)) stop("locale LC_CTYPE non restauree")
  if (identical(r, "locale UTF-8 indisponible"))
    cat("  [saute] assertion sous locale UTF-8 (#99) : aucune locale UTF-8 disponible\n")
  r
}
csv_brut <- function(...) {
  f <- tempfile(fileext = ".csv")
  writeBin(unlist(lapply(list(...), function(z) if (is.raw(z)) z else charToRaw(z))), f)
  f
}
# Quatre fichiers Windows-1252 : en-tete "ann<E9>e" en colonne (lu 1, 2) ;
# "1<A0>2,2,3" (espace insecable A0 : en-tete a l'allure d'un nombre,
# refuse par le predicat, qui voit donc l'octet A0 isole) ; meme cellule en
# etiquette sous une ligne d'en-tetes ; cellule "<E9>" au milieu d'une serie
# en colonne (valeur non numerique, position 2). L'etiquette est placee sous
# une cellule d'angle vide (regle stricte de #102). Renvoie, pour chaque fichier,
# la serie lue ou le message d'erreur, et la validite UTF-8 des messages en
# locale UTF-8.
lit_1252 <- function() {
  lit <- function(f) tryCatch(usp_lire_vecteur(f), error = function(e) conditionMessage(e))
  r <- list(
    entete = lit(csv_brut("ann", as.raw(0xe9), "e\n1\n2\n")),
    nbsp   = lit(csv_brut("1", as.raw(0xa0), "2,2,3\n")),
    etiq   = lit(csv_brut(",b,c\n1", as.raw(0xa0), "2,2,3\n")),
    milieu = lit(csv_brut("x\n1\n", as.raw(0xe9), "\n3\n")))
  ok <- identical(r$entete, c(1, 2)) &&
    a_motif(r$nbsp, "en position d'en-tete (premiere cellule non vide)", "l'allure d'une valeur manquante") &&
    a_motif(r$etiq, "(colonne 1), en position d'etiquette de ligne") &&
    a_motif(r$milieu, "Valeur(s) non numerique(s) en position 2")
  if (isTRUE(l10n_info()[["UTF-8"]]))
    ok <- ok && all(validUTF8(unlist(r[c("nbsp", "etiq", "milieu")])))
  ok
}
verifier("Lecture vecteur : CSV Windows-1252 (ann<E9>e, 1<A0>2, <E9>) ecrit en binaire lu ou refuse avec motif dans la locale courante (#99)",
         isTRUE(lit_1252()))
verifier("Lecture vecteur : CSV Windows-1252 lu ou refuse avec motif sous LC_CTYPE = C, locale restauree (#99)",
         {
           r <- sous_locale_c(lit_1252)
           identical(r, "locale C indisponible") || isTRUE(r)
         })
verifier("Lecture vecteur : CSV Windows-1252 lu ou refuse avec motif sous une locale UTF-8, sans erreur R, messages UTF-8 valides ; octet A0 isole reconnu par le predicat (#99)",
         {
           r <- sous_locale_utf8(lit_1252)
           identical(r, "locale UTF-8 indisponible") || isTRUE(r)
         })
verifier("Lecture vecteur : formats sains inchanges sous une locale UTF-8 (colonne, ligne, en-tetes a2017, dec ',', BOM) (#99)",
         {
           r <- sous_locale_utf8(function() {
             lit <- function(l, sep = ",", dec = ".") { f <- tempfile(); writeLines(l, f, useBytes = TRUE); usp_lire_vecteur(f, sep, dec) }
             identical(lit(c("x", " 1 ", "2", "3")), c(1, 2, 3)) &&
               identical(lit("x,1,2,3"), c(1, 2, 3)) &&
               # Etiquette x sous une cellule d'angle vide (regle stricte, #102).
               identical(lit(c(",a2017,a2018", "x,1,2")), c(1, 2)) &&
               identical(lit(c("a2017;a2018;a2019", "1,5;2;3"), ";", ","), c(1.5, 2, 3)) &&
               identical(lit_bom(), attendu_bom)
           })
           identical(r, "locale UTF-8 indisponible") || isTRUE(r)
         })
# Lecteurs de l'application : une cellule non UTF-8 d'un data.frame (lu par
# read.csv quand la conversion de type l'admet, ex. "x<E9>" ; construit ici
# directement) est une cellule non numerique, refusee avec motif, sans
# erreur R.
verifier("Lecture t, xt, yt et triangle : cellule non UTF-8 sous une locale UTF-8 -> refus motive, sans erreur R (#99)",
         {
           r <- sous_locale_utf8(function() {
             e9 <- rawToChar(as.raw(c(0x78, 0xe9)))
             a0 <- rawToChar(as.raw(c(0x31, 0xa0, 0x32)))
             d <- tryCatch(engine_lire_donnees_csv(data.frame(t = 1:2, xt = c(a0, "2"), yt = c("3", e9),
                                                              stringsAsFactors = FALSE)),
                           error = function(e) conditionMessage(e))
             tri <- tryCatch(engine_lire_triangle(data.frame(i = 1:2, d1 = c(e9, "4"), d2 = c("3", ""),
                                                             stringsAsFactors = FALSE)),
                             error = function(e) conditionMessage(e))
             is.list(d) && !d$ok && contient(d$erreurs, "ne sont pas numeriques") &&
               is.list(tri) && !tri$ok && contient(tri$erreurs, "Cellule(s) non numerique(s) en (i = 0, j = 0)")
           })
           identical(r, "locale UTF-8 indisponible") || isTRUE(r)
         })
# Issue #490 (audit entrees-sorties, constats C6 et C11) : .cellules_en_nombre()
# refuse le point quand dec != ".", l'hexadecimal et l'exposant incomplet, que
# as.numeric() lit comme des nombres ("1.500" avec dec = "," valait 1,5 : facteur
# 1 000 sans refus ; "0x10" valait 16).
verifier(".cellules_en_nombre() : decimales ordinaires inchangees (dec = \".\" et dec = \",\", exposant complet, signe +, .5, 5.) (#490)",
         {
           ord <- c("1.5", "+1", "-2", "1e3", "1E-3", "1e+3", ".5", "5.", "0", "00012", "1.e3", " 7", "7 ")
           virg <- c("1,5", "980,5", "-0,25", "1e3", ",5", "5,", "42")
           identical(.cellules_en_nombre(ord), suppressWarnings(as.numeric(ord))) &&
             !anyNA(.cellules_en_nombre(ord)) &&
             identical(.cellules_en_nombre(virg, ","), c(1.5, 980.5, -0.25, 1000, 0.5, 5, 42)) &&
             identical(.cellules_en_nombre(c(NA, "x", ""), ","), rep(NA_real_, 3)) &&
             identical(.cellules_en_nombre(character(0), ","), numeric(0))
         })
verifier(".cellules_en_nombre() : point refuse quand dec != \".\", y compris avec exposant ; accepte quand dec = \".\" (#490)",
         {
           pts <- c("1.500", "980.5", "2.5e3", ".5", "5.")
           all(is.na(.cellules_en_nombre(pts, ","))) && !anyNA(.cellules_en_nombre(pts, ".")) &&
             identical(.cellules_en_nombre(c("1.500", "2,5"), ","), c(NA, 2.5))
         })
verifier(".cellules_en_nombre() : hexadecimal (signe, blancs de tete, exposant binaire) et exposant incomplet refuses ; Inf et NaN gardes (#490)",
         {
           hexa <- c("0x10", "0X1F", "-0x10", "+0x10", " 0x10", "\t0x1", "0x1p3", "0x.8", "0x", "0x1e3")
           incomplet <- c("1E", "1e+", "1e-", "1e ", "2.5e")
           all(is.na(.cellules_en_nombre(hexa))) && all(is.na(.cellules_en_nombre(hexa, ","))) &&
             all(is.na(.cellules_en_nombre(incomplet))) &&
             identical(.cellules_en_nombre(c("Inf", "-Inf", "NaN")), c(Inf, -Inf, NaN)) &&
             # 0 seul, "x0", "10x" : non concernes par le motif d'hexadecimal
             identical(.cellules_en_nombre(c("0", "0.5", "x0", "10x")), c(0, 0.5, NA, NA))
         })
verifier("Lecture vecteur : \"1.500;2.100;980,5\" avec dec = \",\" refuse (cellule citee), \"1500;2100;980,5\" lu ; point en milieu de serie refuse avec sa position (#490, C6)",
         {
           lit <- function(l, sep = ",", dec = ".") {
             f <- tempfile(); writeLines(l, f, useBytes = TRUE)
             tryCatch(usp_lire_vecteur(f, sep, dec), error = function(e) conditionMessage(e))
           }
           a <- lit("1.500;2.100;980,5", ";", ",")
           b <- lit(c("x", "1,5", "2.100", "3"), ";", ",")
           c <- lit(c("1.500", "2.100", "980,5"), ";", ",")
           identical(lit("1500;2100;980,5", ";", ","), c(1500, 2100, 980.5)) &&
             identical(lit(c("x", "1.5", "2.100", "3")), c(1.5, 2.1, 3)) &&
             is.character(a) && contient(a, "\"1.500\"") && contient(a, "separateur decimal attendu : \",\"") &&
             is.character(b) && contient(b, "position 2") && contient(b, "\"2.100\"") &&
             is.character(c) && contient(c, "\"1.500\"")
         })
verifier("Lecture vecteur : hexadecimal refuse dans toutes les formes (colonne, ligne, ligne avec en-tetes), avec la cellule citee (#490, C11)",
         {
           lit <- function(l, sep = ",", dec = ".") {
             f <- tempfile(); writeLines(l, f, useBytes = TRUE)
             tryCatch(usp_lire_vecteur(f, sep, dec), error = function(e) conditionMessage(e))
           }
           col <- lit(c("x", "10", "0x10", "30"))
           tete <- lit(c("0x10", "11", "12"))
           lig <- lit("10,0x10,30")
           ent <- lit(c("a2017,a2018,a2019", "10,0x10,30"))
           is.character(col) && contient(col, "position 2") && contient(col, "\"0x10\"") &&
             is.character(tete) && contient(tete, "\"0x10\"") && contient(tete, "en position d'en-tete") &&
             is.character(lig) && contient(lig, "\"0x10\"") &&
             is.character(ent) && contient(ent, "position 2") && contient(ent, "\"0x10\"")
         })
verifier("Lecture t, xt, yt et triangle : hexadecimal refuse avec la position de la cellule, decimale ordinaire inchangee (#490, C11)",
         {
           d <- engine_lire_donnees_csv(data.frame(t = 1:5, xt = c("1", "0x10", "3", "4", "5"),
                                                   yt = c("1", "2", "3", "4", "0X1"), stringsAsFactors = FALSE))
           ok <- engine_lire_donnees_csv(data.frame(t = 1:5, xt = c("1.5", "1e2", "3", "4", "5"),
                                                    yt = 1:5, stringsAsFactors = FALSE))
           tri <- fichier_tri(t5); tri$j1 <- as.character(tri$j1); tri$j1[3] <- "0x10"
           r <- engine_lire_triangle(tri)
           !d$ok && contient(d$erreurs, "colonne xt : ligne(s) de donnees 2") && contient(d$erreurs, "colonne yt : ligne(s) de donnees 5") &&
             isTRUE(ok$ok) && identical(ok$xt, c(1.5, 100, 3, 4, 5)) &&
             !r$ok && contient(r$erreurs, "Cellule(s) non numerique(s) en (i = 2, j = 1)") && is.null(r$triangle)
         })
verifier(".nettoyer_cellules() : identique a trimws() sur des cellules valides (blancs ASCII, U+00A0 conserve, NA, matrice) ; octets et dim conserves sur une cellule non UTF-8 (#99)",
         {
           x <- c(" a ", "\t\r\nb\n", "", NA, paste0(" ", intToUtf8(233), " "),
                  paste0(intToUtf8(160), "1", intToUtf8(160)), "1 2")
           m <- matrix(c(" 1", "2 ", " x ", ""), 2)
           brut <- rawToChar(as.raw(c(0x20, 0x31, 0xa0, 0x32, 0x20)))
           valides <- function() identical(.nettoyer_cellules(x), trimws(x)) &&
             identical(.nettoyer_cellules(m), trimws(m)) &&
             identical(charToRaw(.nettoyer_cellules(brut)), as.raw(c(0x31, 0xa0, 0x32)))
           r <- sous_locale_utf8(valides)
           valides() && (identical(r, "locale UTF-8 indisponible") || isTRUE(r))
         })
# Audit leger de #99 (constat C1) : Encoding<- refusait une entree de
# longueur nulle.
verifier(".nettoyer_cellules() et .en_numerique() : entree vide (character(0), matrice 0 x 3) sans erreur, identique a trimws() / numeric(0) (#99)",
         {
           vides <- function() {
             m0 <- matrix(character(0), 0, 3)
             identical(.nettoyer_cellules(character(0)), trimws(character(0))) &&
               identical(.nettoyer_cellules(m0), trimws(m0)) &&
               identical(.en_numerique(character(0)), numeric(0))
           }
           r <- sous_locale_utf8(vides)
           vides() && (identical(r, "locale UTF-8 indisponible") || isTRUE(r))
         })


# Issues #102 et #103 : regle commune d'actuary du 28/09/2026 (commentaire
# 5864139292 de #102) et decisions du mainteneur du meme jour (regle stricte
# pour l'etiquette ; refus de "12a" et de "." ; sens des annees fixe par
# plus_recent_en_dernier d'usp_charger()). Mesure sur le code anterieur
# (tete cf3bba8) : "#DIV/0!", "n/d", "N.D", "--", ".", "12a", "1O4.2",
# "104.2 EUR" en premiere cellule d'une colonne etaient ecartes comme en-tete
# (serie lue sans sa premiere valeur) ; "2017,2018,2019" / "1,2,3" etait
# refuse comme "Format non reconnu" sans cause.
marqueurs_102 <- c("NA", "NAN", "N/A", "N.A.", "N.A", "N.D.", "N.D", "ND", "N/D", "NR", "N.R.", "NULL",
                   "NONE", "S.O.", "S.O", "S/O", "NIL", "N.C.", "N.C", "NC", "N/C",
                   "n/d", "null", "s.o.", "n.c.", "nc",
                   "#N/A", "#DIV/0!", "#VALEUR!", "#VALUE!", "#REF!", "#NOM?", "#NAME?", "#NUM!",
                   "#NULL!", "#####", "#",
                   "-", "--", "---", ".", "?", "\u2013", "\u2014", "\u2026", "\u2212")
chiffre_102 <- c("1O4.2", "104.2 EUR", "2017 primes", "12a", "'104", "+104x", "-1O4")
# Signe ecrit avec U+2013 ou le signe moins U+2212 (reprise de #102, C3).
signe_unic_102 <- c("\u2013104.2", "\u2212104.2")
verifier("Predicat .allure_manquante_ou_nombre() : marqueurs (a1)-(a3) et cellules commencant par un chiffre refuses ; en-tetes ordinaires admis ; deux appels identiques (#102)",
         {
           oui <- c(marqueurs_102, chiffre_102, signe_unic_102, "104,2 \u20ac", "---.", "?-")
           non <- c("x", "xt", "a2017", "S1", "LoB12", "2017-18", "2017-2018", "TRUE", "serie",
                    "NA2", "a-", "N.D.x", "x#", "", NA)
           # Tirets et points de suspension en Windows-1252 (octets 96, 97, 85) ;
           # "\u00d6" (C3 96) ne doit pas etre pris pour un tiret.
           w1252 <- vapply(list(0x96, 0x97, 0x85, c(0x2d, 0x96)),
                           function(o) rawToChar(as.raw(o)), "")
           r1 <- .allure_manquante_ou_nombre(c(oui, w1252))
           identical(r1, rep(TRUE, length(oui) + 4)) &&
             identical(.allure_manquante_ou_nombre(c(oui, w1252)), r1) &&
             identical(.allure_manquante_ou_nombre(non), rep(FALSE, length(non))) &&
             identical(.allure_manquante_ou_nombre(c("\u00d6", "a\u2013")), c(FALSE, FALSE))
         })
verifier("Lecture vecteur : marqueur de valeur manquante ou cellule commencant par un chiffre en premiere cellule refuse en en-tete, formats colonne et ligne (#102)",
         {
           en_tete <- "en position d'en-tete (premiere cellule non vide)"
           ascii <- c(marqueurs_102[!grepl("[^ -~]", marqueurs_102)], chiffre_102)
           unic <- c(marqueurs_102[grepl("[^ -~]", marqueurs_102)], signe_unic_102)
           # Cellules ASCII : message citant la cellule ; cellules non ASCII
           # (tirets, points de suspension, dont les octets dependent de la
           # locale d'ecriture) : motif de position seulement.
           all(vapply(ascii, function(z)
             a_motif(msg_ligne(c(z, "102.25", "109.34")), paste0("cellule \"", z, "\" ", en_tete)) &&
               a_motif(msg_ligne(paste0(z, ",102.25,109.34")), paste0("cellule \"", z, "\" ", en_tete)),
             TRUE)) &&
             all(vapply(unic, function(z)
               a_motif(msg_ligne(c(z, "102.25", "109.34")), en_tete) &&
                 a_motif(msg_ligne(paste0(z, ",102.25,109.34")), en_tete), TRUE))
         })
verifier("Lecture vecteur : regle stricte, etiquette refusee sous un en-tete non vide (cellule, colonne, en-tete nommes), admise sous une cellule d'angle vide (#102)",
         {
           stricte <- function(z) a_motif(msg_ligne(c("a17,a18,a19", paste0(z, ",102.25,109.34"))),
                                          paste0("cellule \"", z, "\" (colonne 1) n'est pas numerique"),
                                          "l'en-tete \"a17\" au-dessus d'elle n'est pas vide",
                                          "laisser vide l'en-tete de sa colonne")
           stricte("1O4.2") && stricte("104.2 EUR") && stricte("abc") &&
             identical(msg_ligne(c(",a18,a19", "abc,102.25,109.34")), c(102.25, 109.34)) &&
             a_motif(msg_ligne(c(",a18,a19", "1O4.2,102.25,109.34")),
                     "cellule \"1O4.2\" (colonne 1), en position d'etiquette de ligne") &&
             a_motif(msg_ligne(c("serie,a2017,a2018", "x,1,2")),
                     "cellule \"x\" (colonne 1) n'est pas numerique", "l'en-tete \"serie\"") &&
             # Etiquette dans une colonne de bord gauche vide cote en-tetes, en colonne 2 du fichier
             a_motif(msg_ligne(c(",a,b,c", ",lab,1,2")), "cellule \"lab\" (colonne 2)", "l'en-tete \"a\"")
         })
verifier("Lecture vecteur : marqueurs N.A, S.O, N.C., N.C, NC, N/C refuses en en-tete et en etiquette sous angle vide (reprise de #102)",
         all(vapply(c("N.A", "S.O", "N.C.", "N.C", "NC", "N/C"), function(z)
           a_motif(msg_ligne(c(z, "1", "2")), paste0("cellule \"", z, "\" en position d'en-tete")) &&
             a_motif(msg_ligne(c(",b,c", paste0(z, ",1,2"))),
                     paste0("cellule \"", z, "\" (colonne 1), en position d'etiquette de ligne")), TRUE)))
# Audit de #103 (C1, majeur) : une premiere cellule prise pour une cellule
# d'angle ("2016r", "2016 (prov.)", "2016*", "NA", "a2016") faisait ecarter
# la valeur au-dessous comme etiquette (serie lue "1 2", une annee perdue sans
# message). Regle d'actuary : cellule d'angle vide, ou libelle non numerique
# sans aucun chiffre et hors predicat.
verifier("Lecture vecteur : ligne d'annees, premiere cellule ni vide ni libelle sans chiffre refusee avec sa cause ; annee, exercice, vide admis en angle (#103)",
         {
           cause_angle <- "ici : premiere cellule ni vide ni libelle sans chiffre."
           refus <- list(c("2016r,2017,2018", "abc,1,2"), c("2016 (prov.),2017,2018", "n.c.,1,2"),
                         c("2016*,2017,2018", "x,1,2"), c("2016*,2017,2018", "5,1,2"),
                         c("2016*,2017,2018", ",1,2"), c("NA,2017,2018", "x,1,2"),
                         c("a2016,2017,2018", "abc,1,2"), c("Segment 1,2017,2018", "x,1,2"),
                         c("2016 (prov.),2017,2018", "x,1,2"))
           all(vapply(refus, function(l) a_motif(msg_ligne(l), "Format non reconnu", cause_angle), TRUE)) &&
             identical(msg_ligne(c("annee,2017,2018", "xt,1,2")), c(1, 2)) &&
             identical(msg_ligne(c("exercice,2017,2018", "xt,1,2")), c(1, 2)) &&
             identical(msg_ligne(c(",2017,2018", "xt,1,2")), c(1, 2)) &&
             # Ligne entierement textuelle (H1) : regle stricte, inchangee
             a_motif(msg_ligne(c("a2016,a2017,a2018", "abc,1,2")), "l'en-tete \"a2016\" au-dessus d'elle")
         })
# Cas d'audit de la reprise de #102 (scratchpad/audit/p2.R), en
# non-regression.
verifier("Lecture vecteur : cas d'audit de #102 (signes U+2013 / U+2212, 1O4.2 avec sep ';', etiquette 1,234.5, NA au milieu)",
         a_motif(msg_ligne(c("\u2013104.2", "102.25", "109.34")), "en position d'en-tete") &&
           a_motif(msg_ligne(c("\u2212104.2", "102.25", "109.34")), "en position d'en-tete") &&
           a_motif(msg_ligne("\u2013104.2,102.25,109.34"), "en position d'en-tete") &&
           a_motif(msg_ligne("\u2212104.2,102.25,109.34"), "en position d'en-tete") &&
           a_motif(msg_ligne("1O4.2;102,25;109,34", ";", ","), "cellule \"1O4.2\" en position d'en-tete") &&
           a_motif(msg_ligne(c("a;b;c", "1O4.2;102,25;109,34"), ";", ","),
                   "cellule \"1O4.2\" (colonne 1) n'est pas numerique", "l'en-tete \"a\"") &&
           a_motif(msg_ligne(c(";b;c", "1,234.5;2;3"), ";", ","),
                   "cellule \"1,234.5\" (colonne 1), en position d'etiquette de ligne") &&
           a_motif(msg_ligne(c("x", "NA", "2")), "non numerique(s) en position 1", "\"NA\"") &&
           identical(msg_ligne(c("2017\u201318,2018\u201319", "1,2")), c(1, 2)) &&
           identical(.allure_manquante_ou_nombre(c("2017\u201318", "2017 - 18", "2017-18 ", "\u2013104")),
                     c(FALSE, TRUE, FALSE, TRUE)))
verifier("Lecture vecteur : ligne d'en-tetes d'annees a quatre chiffres consecutives (H2), serie lue dans l'ordre du fichier (#103)",
         identical(msg_ligne(c("2017,2018,2019", "1,2,3")), c(1, 2, 3)) &&
           identical(msg_ligne(c(",2017,2018", "xt,1,2")), c(1, 2)) &&
           identical(msg_ligne(c("annee,2017,2018", "xt,1,2")), c(1, 2)) &&
           identical(msg_ligne(c("2017;2018;2019", "1,5;2;3"), ";", ","), c(1.5, 2, 3)) &&
           identical(msg_ligne(c("2019,2018,2017", "3,2,1")), c(3, 2, 1)) &&
           identical(msg_ligne(c("2017,2018,2019,", "1,2,3,")), c(1, 2, 3)) &&
           identical(msg_ligne(c("1900,1901", "1,2")), c(1, 2)) &&
           identical(msg_ligne(c("2099,2100", "1,2")), c(1, 2)) &&
           a_motif(msg_ligne(c("2017,2018,2019", "1,2,")), "colonne 3 : en-tete \"2019\" sans valeur") &&
           # Cellule d'angle textuelle : pas un en-tete d'annee ; une valeur au-dessous est sans en-tete
           a_motif(msg_ligne(c("annee,2017,2018", "5,1,2")), "colonne 1 : valeur \"5\" sans en-tete") &&
           # Etiquette sous l'angle : predicat applique
           a_motif(msg_ligne(c(",2017,2018", "NA,1,2")), "cellule \"NA\" (colonne 1), en position d'etiquette"))
verifier("Lecture vecteur : sens des annees non interprete, fixe par plus_recent_en_dernier d'usp_charger() (#103)",
         {
           fa <- tempfile(); writeLines(c("2019,2018,2017", "3,2,1"), fa)
           fb <- tempfile(); writeLines(c("2019,2018,2017", "30,20,10"), fb)
           r <- usp_charger(fa, fb, plus_recent_en_dernier = FALSE)
           identical(r$x, c(1, 2, 3)) && identical(r$y, c(10, 20, 30))
         })
verifier("Lecture vecteur : tableau de deux lignes hors H1 et H2 refuse, message nommant la cause (#103)",
         {
           fnr <- function(l, cause) a_motif(msg_ligne(l), "Format non reconnu",
                                              "annees a quatre chiffres consecutives ; ici : ",
                                              paste0("ici : ", cause, "."))
           fnr(c("1,2,3", "4,5,6"), "deux lignes numeriques, la premiere sans annees a quatre chiffres") &&
             fnr(c("17,18,19", "1,2,3"), "deux lignes numeriques, la premiere sans annees a quatre chiffres") &&
             fnr(c("2017,2019,2021", "1,2,3"), "entiers non consecutifs") &&
             fnr(c("2017,2017", "1,2"), "entiers non consecutifs") &&
             fnr(c("2017,2018,2017", "1,2,3"), "entiers non consecutifs") &&
             fnr(c("1899,1900", "1,2"), "annees hors 1900-2100") &&
             fnr(c("2100,2101", "1,2"), "annees hors 1900-2100") &&
             fnr(c("a,2018,c", "1,2,3"), "cellules numeriques melees a du texte") &&
             fnr(c(",2017", "x,5"), "une seule annee") &&
             fnr(c("1.5,2", "a,b"), "cellules numeriques qui ne sont pas des annees a quatre chiffres") &&
             # Trois lignes : message sans phrase de cause (H1/H2 ne valent que pour deux lignes)
             (function(e) grepl("Format non reconnu", e, fixed = TRUE) && !grepl("ici :", e, fixed = TRUE))(
               msg_ligne(c("a,b,c", "1,2,3", "4,5,6")))
         })

# Issue #139 (constat M1 d'audit, revue finale d'E0b ; specification
# d'actuary, variante "predicat entier" decidee par le mainteneur le
# 28/09/2026) : (H1) ne vaut que si la premiere ligne n'a aucune cellule
# numerique ET aucune cellule non vide relevant de .allure_manquante_ou_nombre().
# Mesure sur le code anterieur (tete 496b357, LC_ALL=C.UTF-8) : les six
# fichiers refuses ci-dessous etaient lus sans message, la premiere ligne
# ecartee comme ligne d'en-tetes ("1 000;2 000;3 000" -> 104.2 102.5 109.3 ;
# "1O4.2,1O2.5" -> 1 2 ; "1 000,abc,x" -> 1 2 3 ; "NA,#N/A" -> 1 2 ;
# "2017 primes,2018 primes" -> 1 2 ; "x,2017 primes" -> 1 2).
verifier("Lecture vecteur : ligne d'en-tetes sans cellule numerique mais a cellule de valeur manquante ou de nombre refusee, cellule et colonne nommees (#139)",
         {
           h1 <- function(l, cel, col, sep = ",", dec = ".")
             a_motif(msg_ligne(l, sep, dec),
                     sprintf("cellule \"%s\" (colonne %d) dans la ligne d'en-tetes", cel, col),
                     sprintf("separateur decimal attendu : \"%s\"", dec))
           h1(c("1 000;2 000;3 000", "104,2;102,5;109,3"), "1 000", 1, ";", ",") &&
             h1(c("1O4.2,1O2.5", "1,2"), "1O4.2", 1) &&
             h1(c("1 000,abc,x", "1,2,3"), "1 000", 1) &&
             h1(c("NA,#N/A", "1,2"), "NA", 1) &&
             h1(c("a,#N/A", "1,2"), "#N/A", 2) &&
             # Refus de "2017 primes" : cout assume du predicat entier (#139)
             h1(c("2017 primes,2018 primes", "1,2"), "2017 primes", 1) &&
             h1(c("x,2017 primes", "1,2"), "2017 primes", 2) &&
             # Colonne du fichier, colonne de bord vide retiree comprise
             h1(c(",a,-,c", ",1,2,3"), "-", 3) &&
             # Premiere cellule fautive citee quand il y en a plusieurs
             h1(c("a,12a,N.D.", "1,2,3"), "12a", 2) &&
             # Consequence propre a la ligne d'en-tetes (avis d'actuary sur #139)
             a_motif(msg_ligne(c("1O4.2,1O2.5", "1,2")),
                     paste("ecarter la ligne d'en-tetes qui la contient ferait perdre sans message,",
                           "si cette ligne est une serie mal saisie, toutes ses valeurs.")) &&
             # Couts assumes du predicat entier : marqueurs dans une ligne d'en-tetes
             h1(c("x,-,z", "1,2,3"), "-", 2) &&
             h1(c("annee,ND", "1,2"), "ND", 2) &&
             # Refus d'etiquette : libelle d'origine inchange
             a_motif(msg_ligne(c(",a18,a19", "1O4.2,102.25,109.34")),
                     "l'ecarter comme en-tete ou etiquette ferait perdre une annee sans message.")
         })
verifier("Lecture vecteur : lignes d'en-tetes textuelles, vides de bord et etiquettes d'exercice AAAA-AA toujours admises en (H1) (#139)",
         identical(msg_ligne(c("a2017,a2018,a2019", "1,2,3")), c(1, 2, 3)) &&
           identical(msg_ligne(c(",a18,a19", "x,1,2")), c(1, 2)) &&
           identical(msg_ligne(c("2017-18,2018-19", "1,2")), c(1, 2)) &&
           identical(msg_ligne(c("2017-2018,2018-2019", "1,2")), c(1, 2)) &&
           identical(msg_ligne(c("a;b;c", "1,5;2;3"), ";", ","), c(1.5, 2, 3)))

## --- Exports de donnees relus au bit (#488) -----------------------------------
# engine_ecrire_csv() (export CSV des donnees de l'application) et
# engine_ecrire_xlsx() (ecrivain interne seul, avec ou sans openxlsx ;
# compression par le paquet zip s'il est installe, sinon utils::zip()). Le CSV
# est relu par engine_lire_csv(), le classeur par engine_lire_xlsx() et, s'il
# est installe, par le temoin openxlsx (ADR 0020, emploi 2 : seul lecteur OOXML tiers qui
# relise l'ecrivain interne), puis par engine_lire_donnees_csv() /
# engine_lire_triangle().
env488 <- environment(run_engine)
# Paquets declares absents pour le moteur (substitution de requireNamespace
# dans son environnement, ADR 0016), retiree en sortie.
sans488 <- function(paquets, expr) {
  assign("requireNamespace", function(package, ...)
    if (package %in% paquets) FALSE else base::requireNamespace(package, ...), envir = env488)
  on.exit(rm("requireNamespace", envir = env488), add = TRUE)
  force(expr)
}
lire_csv488 <- function(f) engine_lire_csv(f)
ecrire_csv488 <- function(d) { f <- tempfile(fileext = ".csv"); engine_ecrire_csv(d, f); f }
grille488 <- c(0.1, 1/3, 2001, 1e-300, 1.7976931348623157e308, 0.1 + 0.2, 5e-324, NA)
g488 <- data.frame(t = 1:8, xt = grille488, yt = c(7, rev(grille488[-8])))
lu488 <- engine_lire_donnees_csv(lire_csv488(f488 <- ecrire_csv488(g488)))
verifier("engine_ecrire_csv() : grille (0.1, 1/3, 2001, 1e-300, 1.7976931348623157e308, 0.1+0.2, 5e-324, NA) relue identical() par engine_lire_donnees_csv() (#488)",
         identical(lu488$xt, g488$xt) && identical(lu488$yt, g488$yt))
verifier("engine_ecrire_csv() : 15 chiffres si la relecture est exacte, sinon 17 ; 1.7976931348623157e308 ecrit en entier, NA en cellule vide (#488)",
         identical(readLines(f488)[c(1:3, 6, 9)],
                   c('"t","xt","yt"', "1,0.1,7", "2,0.33333333333333331,4.94065645841247e-324",
                     "5,1.7976931348623157e+308,1e-300", "8,,0.1")))
verifier("engine_ecrire_csv() : texte identique sous OutDec = \",\" (point decimal) (#488)",
         { op <- options(OutDec = ","); on.exit(options(op), add = TRUE)
           identical(readLines(ecrire_csv488(g488)), readLines(f488)) })
inf488 <- data.frame(t = 1:3, xt = c(Inf, -Inf, NaN), yt = c(1, 2, 3))
li488 <- engine_lire_donnees_csv(lire_csv488(fi488 <- ecrire_csv488(inf488)))
verifier("engine_ecrire_csv() : +-Inf ecrits \"Inf\" / \"-Inf\" et relus +-Inf ; NaN ecrit vide et relu NA (#488)",
         identical(readLines(fi488)[2:4], c("1,Inf,1", "2,-Inf,2", "3,,3")) &&
           identical(li488$xt, c(Inf, -Inf, NA)))
# Format de utils::write.csv(row.names = FALSE, na = "") garde : texte
# identique sur les donnees des sept cas (quatre fichiers de tests/donnees/)
# et sur un tableau a chaines (guillemet interne, NA, facteur, logique, entier).
donnees488 <- lapply(c("donnees_ln.csv", "donnees_ln_interieur.csv", "triangle_mw.csv",
                       "triangle_mw_trapeze.csv"),
                     function(n) utils::read.csv(file.path(RACINE, "tests", "donnees", n)))
chaines488 <- data.frame(a = c("x", 'di"t', NA), f = factor(c("u", NA, "v")), l = c(TRUE, NA, FALSE),
                         n = c(1L, NA, 3L), check.names = FALSE, stringsAsFactors = FALSE)
verifier("engine_ecrire_csv() : texte identique a celui de write.csv(row.names = FALSE, na = \"\") sur les donnees des sept cas et un tableau a chaines (#488)",
         all(vapply(c(donnees488, list(chaines488)), function(d) {
           g <- tempfile(fileext = ".csv"); utils::write.csv(d, g, row.names = FALSE, na = "")
           identical(readLines(ecrire_csv488(d)), readLines(g))
         }, logical(1))))
# Jeux relus : donnees des sept cas, en double ; serie et triangle perturbes
# (decimales a 17 chiffres, que write.csv ne restituait pas).
tri488 <- unname(as.matrix(donnees488[[3]][, -1])); storage.mode(tri488) <- "double"
trap488 <- unname(as.matrix(donnees488[[4]][, -1])); storage.mode(trap488) <- "double"
export_tri488 <- function(m) { d <- data.frame(i = 0:(nrow(m) - 1L), m)
                               names(d) <- c("i", paste0("j", 0:(ncol(m) - 1L))); d }
serie488 <- function(d) data.frame(t = seq_len(nrow(d)), xt = as.double(d$xt), yt = as.double(d$yt))
jeux488 <- list(ln = serie488(donnees488[[1]]), ln_interieur = serie488(donnees488[[2]]),
                ln_pert = data.frame(t = 1:8, xt = as.double(donnees488[[1]]$xt) * pi / 3,
                                     yt = as.double(donnees488[[1]]$yt) / 7),
                tri = export_tri488(tri488), tri_pert = export_tri488(tri488 * pi / 3),
                trapeze = export_tri488(trap488))
relu488 <- function(df, d) if ("i" %in% names(d)) {
  r <- engine_lire_triangle(df); m <- as.matrix(d[, -1]); dimnames(m) <- NULL
  isTRUE(r$ok) && identical(r$triangle, m)
} else { r <- engine_lire_donnees_csv(df); isTRUE(r$ok) && identical(r$xt, d$xt) && identical(r$yt, d$yt) }
verifier("engine_ecrire_csv() : donnees des sept cas et jeux perturbes relus identical() par engine_lire_donnees_csv() / engine_lire_triangle() (#488)",
         all(vapply(jeux488, function(d) relu488(lire_csv488(ecrire_csv488(d)), d), logical(1))))
# Voies d'ecriture xlsx : paquet zip (s'il est installe), utils::zip() (paquet
# zip declare absent, commande zip requise) ; lectures : engine_lire_xlsx()
# ("interne"), temoin openxlsx (s'il est installe, temoin_openxlsx()).
voies488 <- list()
if (base::requireNamespace("zip", quietly = TRUE)) voies488$paquet_zip <- character(0) else
  cat("  [saute] export xlsx (#488), voie du paquet zip : paquet non installe\n")
if (nzchar(Sys.which("zip"))) voies488$utils_zip <- "zip" else
  cat("  [saute] export xlsx (#488), voie utils::zip() : commande zip indisponible\n")
lecteurs488 <- list(interne = engine_lire_xlsx)
if (AVEC_TEMOIN_OPENXLSX) lecteurs488$temoin_openxlsx <- function(f) temoin_openxlsx(f) else
  cat("  [saute] export xlsx (#488), relecture par le temoin openxlsx : paquet non installe\n")
for (v488 in names(voies488)) {
  ecrire_x488 <- function(d) { f <- tempfile(fileext = ".xlsx"); sans488(voies488[[v488]], engine_ecrire_xlsx(d, f)); f }
  fg488 <- ecrire_x488(g488); fi488x <- ecrire_x488(inf488)
  verifier(sprintf("engine_ecrire_xlsx(), voie %s : [Content_Types].xml en premiere entree de l'archive (#488)", v488),
           identical(utils::unzip(fg488, list = TRUE)$Name[1], "[Content_Types].xml"))
  for (l488 in names(lecteurs488)) {
    lire_x488 <- function(f) lecteurs488[[l488]](f)
    verifier(sprintf("engine_ecrire_xlsx(), voie %s, lecture %s : grille relue identical(), +-Inf relus +-Inf, NaN relu NA (#488)", v488, l488),
             { r <- engine_lire_donnees_csv(lire_x488(fg488)); ri <- engine_lire_donnees_csv(lire_x488(fi488x))
               identical(r$xt, g488$xt) && identical(r$yt, g488$yt) && identical(ri$xt, c(Inf, -Inf, NA)) })
    verifier(sprintf("engine_ecrire_xlsx(), voie %s, lecture %s : donnees des sept cas et jeux perturbes relus identical() (#488)", v488, l488),
             all(vapply(jeux488, function(d) relu488(lire_x488(ecrire_x488(d)), d), logical(1))))
  }
}
# Divergence documentee (en-tetes d'engine_ecrire_xlsx() et d'engine_lire_xlsx()) :
# chaines en ligne portant &, <, > et colonne logique, relues differemment par
# le lecteur et par le temoin openxlsx (mesure, openxlsx 4.2.9 et 4.2.5.2).
# Comportement fige sur la premiere voie d'ecriture disponible.
if (length(voies488)) {
  div488 <- data.frame(c("a<b&c", "x>y", "simple"), c(TRUE, FALSE, NA), c(1.5, 2, 3),
                       stringsAsFactors = FALSE)
  names(div488) <- c("l&b", "l", "n")
  fd488 <- tempfile(fileext = ".xlsx")
  sans488(voies488[[1]], engine_ecrire_xlsx(div488, fd488))
  verifier("engine_ecrire_xlsx(), lecture interne : chaines et en-tete a &, <, > relus tels quels ; colonne logique relue en chaines \"TRUE\" / \"FALSE\" (#488)",
           identical(engine_lire_xlsx(fd488),
                     data.frame(`l&b` = div488[[1]], l = c("TRUE", "FALSE", NA), n = div488$n,
                                check.names = FALSE, stringsAsFactors = FALSE)))
  if (AVEC_TEMOIN_OPENXLSX) {
    verifier("engine_ecrire_xlsx(), relecture par le temoin openxlsx : chaines et en-tete a &, <, > relus echappes (a&lt;b&amp;c), colonne logique relue en logique (#488, ADR 0020)",
             { o <- temoin_openxlsx(fd488)
               identical(names(o), c("l&amp;b", "l", "n")) &&
                 identical(o[[1]], c("a&lt;b&amp;c", "x&gt;y", "simple")) &&
                 identical(o$l, c(TRUE, FALSE, NA)) && identical(o$n, div488$n) })
  } else cat("  [saute] divergence &, <, > et logique (#488), temoin openxlsx : paquet non installe\n")
}
verifier("engine_ecrire_xlsx() / engine_ecrire_csv() : requireNamespace() simule retire, moteur intact (#488)",
         !exists("requireNamespace", envir = env488, inherits = FALSE))
verifier("engine_ecrire_xlsx() : ni paquet zip ni commande zip -> erreur usp_refus_ecriture (pas usp_refus_lecture), motif nomme, aucun fichier ecrit (#488)",
         {
           f <- tempfile(fileext = ".xlsx")
           ancien <- Sys.getenv("R_ZIPCMD", unset = NA)
           Sys.setenv(R_ZIPCMD = "commande_zip_absente_usp488")
           on.exit(if (is.na(ancien)) Sys.unsetenv("R_ZIPCMD") else Sys.setenv(R_ZIPCMD = ancien), add = TRUE)
           e <- tryCatch(sans488("zip", engine_ecrire_xlsx(g488, f)), error = function(e) e)
           inherits(e, "error") && !inherits(e, "usp_refus_lecture") && !file.exists(f) &&
             grepl("ni le paquet R zip ni la commande zip du systeme ne sont disponibles",
                   conditionMessage(e), fixed = TRUE)
         })
# Classe usp_refus_ecriture (#556) : texte destine a l'utilisateur, que
# l'application montre tel quel ; textes inchanges octet pour octet.
verifier("engine_ecrire_xlsx() : ni paquet zip ni commande zip -> classe usp_refus_ecriture (puis error, condition), pas usp_refus_lecture, texte inchange octet pour octet (#556)",
         {
           f <- tempfile(fileext = ".xlsx")
           ancien <- Sys.getenv("R_ZIPCMD", unset = NA)
           Sys.setenv(R_ZIPCMD = "commande_zip_absente_usp488")
           on.exit(if (is.na(ancien)) Sys.unsetenv("R_ZIPCMD") else Sys.setenv(R_ZIPCMD = ancien), add = TRUE)
           e <- tryCatch(sans488("zip", engine_ecrire_xlsx(g488, f)), error = function(e) e)
           identical(class(e), c("usp_refus_ecriture", "error", "condition")) && is.null(conditionCall(e)) &&
             identical(conditionMessage(e), paste(
               "Ecriture du fichier .xlsx impossible : ni le paquet R zip ni la commande zip du systeme",
               "ne sont disponibles (installer le paquet zip, ou openxlsx qui l'importe)."))
         })
# Repli de compression (revue finale de K2) : zip::zipr() en echec (paquet
# zip ancien, sans l'argument include_directories), simule par une
# substitution de "::" dans l'environnement du moteur (ADR 0016), retiree en
# sortie ; utils::zip() prend le relais si la commande existe, sinon l'erreur
# nomme les deux echecs, sans fichier laisse.
zipr_en_echec488 <- function(expr) {
  assign("::", function(pkg, name) {
    pkg <- as.character(substitute(pkg)); name <- as.character(substitute(name))
    if (pkg == "zip" && name == "zipr") function(...) stop("unused argument (include_directories = FALSE)")
    else getExportedValue(pkg, name)
  }, envir = env488)
  on.exit(rm("::", envir = env488), add = TRUE)
  force(expr)
}
if (base::requireNamespace("zip", quietly = TRUE)) {
  if (nzchar(Sys.which("zip"))) {
    verifier("engine_ecrire_xlsx() : zip::zipr() en echec et commande zip presente -> repli sur utils::zip(), classeur relu identical() (#488)",
             { f <- tempfile(fileext = ".xlsx"); zipr_en_echec488(engine_ecrire_xlsx(g488, f))
               r <- engine_lire_donnees_csv(engine_lire_xlsx(f))
               identical(r$xt, g488$xt) && identical(r$yt, g488$yt) })
  } else cat("  [saute] repli de zip::zipr() sur utils::zip() (#488) : commande zip indisponible\n")
  verifier("engine_ecrire_xlsx() : zip::zipr() en echec et commande zip absente -> erreur usp_refus_ecriture (pas usp_refus_lecture) nommant les deux echecs, aucun fichier ecrit (#488)",
           {
             f <- tempfile(fileext = ".xlsx")
             ancien <- Sys.getenv("R_ZIPCMD", unset = NA)
             Sys.setenv(R_ZIPCMD = "commande_zip_absente_usp488")
             on.exit(if (is.na(ancien)) Sys.unsetenv("R_ZIPCMD") else Sys.setenv(R_ZIPCMD = ancien), add = TRUE)
             e <- tryCatch(zipr_en_echec488(engine_ecrire_xlsx(g488, f)), error = function(e) e)
             inherits(e, "error") && !inherits(e, "usp_refus_lecture") && !file.exists(f) &&
               identical(conditionMessage(e), paste("Echec de la creation du fichier .xlsx (paquet zip : unused argument",
                                                    "(include_directories = FALSE) ; commande zip indisponible)."))
           })
  verifier("engine_ecrire_xlsx() : echec de la creation de l'archive -> classe usp_refus_ecriture (puis error, condition), pas usp_refus_lecture (#556)",
           {
             f <- tempfile(fileext = ".xlsx")
             ancien <- Sys.getenv("R_ZIPCMD", unset = NA)
             Sys.setenv(R_ZIPCMD = "commande_zip_absente_usp488")
             on.exit(if (is.na(ancien)) Sys.unsetenv("R_ZIPCMD") else Sys.setenv(R_ZIPCMD = ancien), add = TRUE)
             e <- tryCatch(zipr_en_echec488(engine_ecrire_xlsx(g488, f)), error = function(e) e)
             identical(class(e), c("usp_refus_ecriture", "error", "condition")) && is.null(conditionCall(e)) &&
               !file.exists(f)
           })
  verifier("engine_ecrire_xlsx() : substitution de \"::\" retiree, moteur intact (#488)",
           !exists("::", envir = env488, inherits = FALSE))
} else cat("  [saute] repli de zip::zipr() (#488) : paquet zip non installe\n")
# Empreinte "donnees" du rapport fige (engine_empreinte()) egale apres
# reimport de chaque export (serie perturbee, premium, B = 99).
if (length(voies488)) {
  d488 <- jeux488$ln_pert
  calc488 <- function(xt, yt) run_engine(xt = xt, yt = yt, methode = "premium", segment = 1,
                                         annexe = "II", nature_donnees = "brutes", B = 99,
                                         date_reference = DATE_REFERENCE_TESTS)
  e0_488 <- engine_empreinte(calc488(d488$xt, d488$yt))$donnees
  rc488 <- engine_lire_donnees_csv(lire_csv488(ecrire_csv488(d488)))
  fx488 <- tempfile(fileext = ".xlsx"); engine_ecrire_xlsx(d488, fx488)
  rx488 <- engine_lire_donnees_csv(engine_lire_xlsx(fx488))
  verifier("Empreinte \"donnees\" (engine_empreinte()) egale apres reimport de l'export CSV et de l'export xlsx (#488)",
           is.character(e0_488) && !is.na(e0_488) &&
             identical(engine_empreinte(calc488(rc488$xt, rc488$yt))$donnees, e0_488) &&
             identical(engine_empreinte(calc488(rx488$xt, rx488$yt))$donnees, e0_488))
} else cat("  [saute] empreinte apres reimport xlsx (#488) : aucune voie d'ecriture xlsx\n")

## --- Ecrivain xlsx : chemin de sortie et caracteres hors XML 1.0 (#580) --------
# .xlsx_chemin_absolu() et .xlsx_chemin_sortie() sont purs (aucune ecriture ;
# normalizePath(mustWork = FALSE) seul touche au systeme de fichiers) : testes
# sans ecrire. "~" : HOME est redirige vers un dossier temporaire. Refus :
# classe usp_refus_ecriture, avant toute ecriture (aucun fichier cree, un
# fichier deja la n'est pas retire). L'ecriture exige une voie de compression.
sous_home580 <- function(h, expr) {
  ancien <- Sys.getenv("HOME", unset = NA)
  Sys.setenv(HOME = h)
  on.exit(if (is.na(ancien)) Sys.unsetenv("HOME") else Sys.setenv(HOME = ancien), add = TRUE)
  force(expr)
}
wd580 <- normalizePath(tempdir(), winslash = "/")
verifier("engine_ecrire_xlsx() : chemins reconnus absolus (racine, UNC en barres obliques ou inverses, lecteur X:), les autres relatifs (#580)",
         identical(unname(vapply(c("/a/f.xlsx", "//serveur/partage/f.xlsx", "\\\\serveur\\partage\\f.xlsx",
                                   "C:/a/f.xlsx", "c:\\a\\f.xlsx", "X:f.xlsx"),
                                 .xlsx_chemin_absolu, logical(1))), rep(TRUE, 6)) &&
           identical(unname(vapply(c("f.xlsx", "sub/f.xlsx", "./f.xlsx", "../f.xlsx", "~/f.xlsx"),
                                   .xlsx_chemin_absolu, logical(1))), rep(FALSE, 5)))
# Fonction pure : meme resultat depuis deux repertoires courants differents
# (wd est un argument, getwd() n'y entre pas). Elle ne refuse rien : le refus
# des formes de lecteur et d'UNC en barres inverses sous unix est celui
# d'engine_ecrire_xlsx() (tests plus bas).
h580 <- normalizePath(tempfile("home580_"), winslash = "/", mustWork = FALSE)
dir.create(h580)
h580 <- normalizePath(h580, winslash = "/")
cwd580_b <- normalizePath(tempfile("cwd580_"), winslash = "/", mustWork = FALSE)
dir.create(cwd580_b)
cwd580_b <- normalizePath(cwd580_b, winslash = "/")
depuis580 <- function(rep, expr) { ancien <- setwd(rep); on.exit(setwd(ancien)); force(expr) }
sortie580 <- function(chemin) .xlsx_chemin_sortie(chemin, wd580)
# Forme de la tete UNC : sous Windows, dirname() rend "\\\\serveur/partage" (deux
# barres inverses en tete, mesure du poste Windows de JS1, relevee dans
# docs/revues/20261118-js1-poste-windows/etape-2-i-controles-entree.md) ; le
# chemin rendu designe le meme partage. On compare donc les barres inverses
# lues comme des barres obliques (meme chemin, forme du systeme indifferente) :
# le test est juste sous Linux, ou le chemin est rendu tel quel, et sous Windows.
unc580 <- "//serveur/partage/f.xlsx"
uniforme580 <- function(x) gsub("\\", "/", x, fixed = TRUE)
verifier("engine_ecrire_xlsx() : .xlsx_chemin_sortie() garde un chemin UNC en barres obliques tel quel (absolu sur tout systeme ; barres inverses de la tete lues comme des barres obliques), sans le prefixer du repertoire courant, depuis deux repertoires courants ; temoin de l'aide uniforme580() (#580, #603)",
         identical(uniforme580(sortie580(unc580)), unc580) &&
           identical(uniforme580(depuis580(cwd580_b, sortie580(unc580))), unc580) &&
           identical(uniforme580("\\\\serveur/partage/f.xlsx"), unc580))
if (.Platform$OS.type == "windows") {
  verifier("engine_ecrire_xlsx() : sous Windows, .xlsx_chemin_sortie() garde un chemin de lecteur absolu tel quel, depuis deux repertoires courants (#580)",
           identical(sortie580("C:/a/f.xlsx"), "C:/a/f.xlsx") &&
             identical(depuis580(cwd580_b, sortie580("C:/a/f.xlsx")), "C:/a/f.xlsx"))
}
# Sous unix, la cible est toujours absolue : un chemin qui ne commence pas par
# "/" est resolu contre wd, formes de lecteur ("X:f.xlsx", "C:", "C:/a/f.xlsx")
# et d'UNC en barres inverses comprises (engine_ecrire_xlsx() les refuse avant ;
# avant : rendues telles quelles, donc relatives au dossier temporaire interne).
# Meme avec un dossier "C:/a" present dans le repertoire courant, wd l'emporte.
if (.Platform$OS.type == "unix") {
  verifier("engine_ecrire_xlsx() : sous unix, .xlsx_chemin_sortie() resout contre wd tout chemin ne commencant pas par une barre oblique (lecteur, UNC en barres inverses compris) : cible absolue, independante du repertoire courant (#580)",
           {
             cwd580_c <- normalizePath(tempfile("cwd580c_"), winslash = "/", mustWork = FALSE)
             dir.create(file.path(cwd580_c, "C:", "a"), recursive = TRUE)
             cwd580_c <- normalizePath(cwd580_c, winslash = "/")
             formes <- c("\\\\serveur\\partage\\f.xlsx", "X:f.xlsx", "C:", "C:/a/f.xlsx", "\\f.xlsx")
             all(vapply(formes, function(x) {
               attendu <- file.path(wd580, x)
               startsWith(attendu, "/") && identical(sortie580(x), attendu) &&
                 identical(depuis580(cwd580_b, sortie580(x)), attendu) &&
                 identical(depuis580(cwd580_c, sortie580(x)), attendu) &&
                 identical(depuis580(cwd580_c, .xlsx_chemin_sortie(x, cwd580_c)), file.path(cwd580_c, x))
             }, logical(1)))
           })
}
verifier("engine_ecrire_xlsx() : .xlsx_chemin_sortie() prend un chemin relatif par rapport au repertoire donne, sans creer le dossier (#580)",
         identical(.xlsx_chemin_sortie("nouveau/f.xlsx", wd580), file.path(wd580, "nouveau", "f.xlsx")) &&
           identical(.xlsx_chemin_sortie("f.xlsx", wd580), file.path(wd580, "f.xlsx")) &&
           identical(depuis580(cwd580_b, .xlsx_chemin_sortie("nouveau/f.xlsx", wd580)), file.path(wd580, "nouveau", "f.xlsx")) &&
           !dir.exists(file.path(wd580, "nouveau")) && !dir.exists(file.path(cwd580_b, "nouveau")))
if (identical(normalizePath(sous_home580(h580, path.expand("~")), winslash = "/", mustWork = FALSE), h580)) {
  verifier("engine_ecrire_xlsx() : .xlsx_chemin_sortie() developpe \"~\" (HOME redirige), sans le prefixer du repertoire courant (#580)",
           identical(sous_home580(h580, .xlsx_chemin_sortie("~/f.xlsx", wd580)), file.path(h580, "f.xlsx")))
} else cat("  [saute] chemin \"~\" (#580) : HOME non redirigeable sur ce systeme\n")
# Forme de lecteur sans barre sous Windows (#603) : .xlsx_defaut_chemin() est
# pure ; le systeme est son argument (defaut .Platform$OS.type), de sorte que la
# branche Windows se juge sous Linux. Texte attendu ecrit en clair.
txt603_windows <- paste("le chemin est de la forme X: sans barre (lecteur seul, ou fichier relatif au",
                        "dossier courant de ce lecteur) : la cible n'est pas resolue contre le dossier",
                        "de l'appelant et le fichier pourrait n'etre pas ecrit la ou on l'attend",
                        "(donner le chemin complet, X:/dossier/f.xlsx, ou un chemin relatif sans lecteur)")
txt603_unix <- paste("le chemin est un chemin de lecteur Windows (X:...) ou de partage en barres",
                     "inverses (\\\\serveur\\...) : ce n'est pas un chemin de ce systeme")
rep603 <- tempdir(); inv603 <- function() sort(list.files(rep603, all.files = TRUE, no.. = TRUE,
                                                           recursive = TRUE, include.dirs = TRUE))
inv603_avant <- inv603(); wd603_avant <- getwd()
verifier("engine_ecrire_xlsx() : systeme \"windows\" simule, \"X:f.xlsx\", \"c:f.xlsx\", \"X:\", \"a:b.xlsx\", \"C:sub/f.xlsx\" et \"C:f\" refuses par .xlsx_defaut_chemin(), texte du refus attendu (constat, cause, action), rien cree (#603)",
         all(vapply(c("X:f.xlsx", "c:f.xlsx", "X:", "a:b.xlsx", "C:sub/f.xlsx", "C:f"),
                    function(x) identical(.xlsx_defaut_chemin(x, "windows"), txt603_windows), logical(1))) &&
           identical(inv603(), inv603_avant) && identical(getwd(), wd603_avant))
verifier("engine_ecrire_xlsx() : systeme \"windows\" simule, \"C:/a/f.xlsx\", \"C:\\a\\f.xlsx\", \"c:/f.xlsx\" et les UNC (\"\\\\serveur\\partage\\f.xlsx\", \"//serveur/partage/f.xlsx\") admis par le controle de chemin (#603)",
         all(vapply(c("C:/a/f.xlsx", "C:\\a\\f.xlsx", "c:/f.xlsx", "\\\\serveur\\partage\\f.xlsx",
                      "//serveur/partage/f.xlsx"),
                    function(x) is.null(.xlsx_defaut_chemin(x, "windows")), logical(1))))
verifier("engine_ecrire_xlsx() : systeme \"windows\" simule, les autres controles de chemin restent ceux de tout systeme (\"X:/a/\" barre finale, \"X:/a/f.csv\" hors .xlsx, \"\", NA) (#603)",
         identical(.xlsx_defaut_chemin("X:/a/", "windows"),
                   "le chemin doit etre une chaine unique, non NA, non vide et ne pas finir par une barre") &&
           all(vapply(c("windows", "unix"), function(s)
             identical(.xlsx_defaut_chemin("", s), "le chemin doit etre une chaine unique, non NA, non vide et ne pas finir par une barre") &&
               identical(.xlsx_defaut_chemin(NA_character_, s), "le chemin doit etre une chaine unique, non NA, non vide et ne pas finir par une barre"),
             logical(1))) &&
           grepl("se termine par .xlsx", .xlsx_defaut_chemin("X:/a/f.csv", "windows"), fixed = TRUE))
verifier("engine_ecrire_xlsx() : systeme \"unix\", comportement inchange : \"X:f.xlsx\", \"c:f.xlsx\", \"X:\", \"C:/a/f.xlsx\", \"C:\\a\\f.xlsx\" et l'UNC en barres inverses refuses (texte propre a unix), l'UNC en barres obliques admis ; le defaut est le systeme courant (#580, #603)",
         all(vapply(c("X:f.xlsx", "c:f.xlsx", "X:", "C:/a/f.xlsx", "C:\\a\\f.xlsx", "\\\\serveur\\partage\\f.xlsx"),
                    function(x) identical(.xlsx_defaut_chemin(x, "unix"), txt603_unix), logical(1))) &&
           is.null(.xlsx_defaut_chemin("//serveur/partage/f.xlsx", "unix")) &&
           identical(eval(formals(.xlsx_defaut_chemin)$systeme), .Platform$OS.type) &&
           identical(.xlsx_defaut_chemin("X:f.xlsx"), .xlsx_defaut_chemin("X:f.xlsx", .Platform$OS.type)))
# Ecriture en octets du CSV (#602), hors de toute voie zip : la fin
# d'enregistrement et le saut de ligne d'une chaine sont ecrits 0x0A seul.
# Non discriminant sous Linux (l'ancien writeLines() en mode texte n'y
# ecrivait pas non plus 0x0D) ; garde sous Windows.
verifier("engine_ecrire_csv() : saut de ligne dans une chaine et fins d'enregistrement ecrits 0x0A seul, aucun octet 0x0D dans le fichier (#602)",
         {
           g <- ecrire_csv488(data.frame(a = c("a\nb", "c"), n = 1:2, stringsAsFactors = FALSE))
           b <- readBin(g, "raw", file.size(g))
           !any(b == as.raw(0x0D)) && identical(rawToChar(b), "\"a\",\"n\"\n\"a\nb\",1\n\"c\",2\n")
         })
# Chemin d'engine_ecrire_csv() : chaine unique non NA non vide seule (m-a de la
# revue finale d'A1). Depuis #602 writeBin() accepte une connexion binaire : sans
# garde, file(f, "wb") serait ecrite sans erreur.
verifier("engine_ecrire_csv() : une connexion (file(f, \"wb\")), NA, \"\", un vecteur de deux chemins, un nombre ou NULL sont refuses par un usp_refus_ecriture motive, aucun fichier cree ; une chaine est ecrite (#602)",
         {
           f602 <- tempfile(fileext = ".csv")
           d602 <- data.frame(a = 1)
           refus602 <- function(chemin) {
             e <- tryCatch(engine_ecrire_csv(d602, chemin), error = function(e) e)
             inherits(e, "usp_refus_ecriture") &&
               grepl("une chaine unique, non NA et non vide", conditionMessage(e), fixed = TRUE)
           }
           con602 <- file(f602, "wb")
           r_con602 <- refus602(con602)
           close(con602)
           # file(f, "wb") cree le fichier vide a l'ouverture : le refus n'y ecrit rien
           r_con602 && identical(file.size(f602), 0) && (unlink(f602) == 0) &&
             refus602(NA_character_) && refus602("") &&
             refus602(c(f602, f602)) && refus602(1) && refus602(NULL) && !file.exists(f602) &&
             identical(engine_ecrire_csv(d602, f602), f602) &&
             identical(rawToChar(readBin(f602, "raw", file.size(f602))), "\"a\"\n1\n")
         })
if (length(voies488)) {
  ecrire580 <- function(...) sans488(voies488[[1]], engine_ecrire_xlsx(...))
  d580 <- data.frame(a = c(0.1, 1/3), b = c("x", "y"), stringsAsFactors = FALSE)
  if (identical(normalizePath(sous_home580(h580, path.expand("~")), winslash = "/", mustWork = FALSE), h580)) {
    verifier("engine_ecrire_xlsx() : \"~/...\" ecrit sous HOME (redirige) et se relit identical(), sans creer de dossier \"~\" dans le repertoire courant (#580)",
             {
               r <- sous_home580(h580, ecrire580(d580, "~/export580.xlsx"))
               identical(r, file.path(h580, "export580.xlsx")) && file.exists(r) &&
                 !dir.exists(file.path(getwd(), "~")) && !file.exists(file.path(getwd(), "~", "export580.xlsx")) &&
                 identical(engine_lire_xlsx(r), d580)
             })
  }
  verifier("engine_ecrire_xlsx() : chemin relatif resolu avant le changement de repertoire interne, fichier ecrit sous le repertoire courant de l'appelant (#580)",
           {
             ancien <- setwd(h580); on.exit(setwd(ancien), add = TRUE)
             r <- ecrire580(d580, "relatif580.xlsx")
             setwd(ancien)
             identical(r, file.path(h580, "relatif580.xlsx")) && file.exists(file.path(h580, "relatif580.xlsx")) &&
               identical(engine_lire_xlsx(r), d580)
           })
  refus580 <- function(df, feuille = "Donnees") {
    f <- file.path(h580, "refus580.xlsx")
    if (file.exists(f)) unlink(f)
    e <- tryCatch(ecrire580(df, f, feuille), error = function(e) e)
    list(e = e, classe = identical(class(e), c("usp_refus_ecriture", "error", "condition")),
         cree = file.exists(f), msg = if (inherits(e, "error")) conditionMessage(e) else "")
  }
  motif580 <- function(r, ou, code)
    r$classe && !r$cree && grepl(ou, r$msg, fixed = TRUE) && grepl(code, r$msg, fixed = TRUE) &&
      grepl("aucun fichier ecrit", r$msg, fixed = TRUE) && !grepl("\001", r$msg, fixed = TRUE)
  verifier("engine_ecrire_xlsx() : \"x\\001y\" en cellule refuse (usp_refus_ecriture), cellule et code cites, aucun fichier cree (#580)",
           motif580(refus580(data.frame(a = 1:2, b = c("ok", "x\001y"), stringsAsFactors = FALSE)),
                    "la cellule B3", "U+0001"))
  verifier("engine_ecrire_xlsx() : \"x\\001y\" en en-tete refuse (usp_refus_ecriture), en-tete et code cites, aucun fichier cree (#580)",
           motif580(refus580(data.frame(`x\001y` = 1, check.names = FALSE)),
                    "l'en-tete de la colonne 1 (cellule A1)", "U+0001"))
  verifier("engine_ecrire_xlsx() : \"x\\001y\" dans le nom de la feuille refuse (usp_refus_ecriture), feuille et code cites, aucun fichier cree (#580)",
           motif580(refus580(d580, "x\001y"), "le nom de la feuille", "U+0001"))
  verifier("engine_ecrire_xlsx() : un fichier deja present n'est ni retire ni modifie par un refus (#580)",
           {
             f <- file.path(h580, "refus580.xlsx"); writeLines("existant", f)
             e <- tryCatch(ecrire580(data.frame(a = "x\001y"), f), error = function(e) e)
             inherits(e, "usp_refus_ecriture") && identical(readLines(f), "existant")
           })
  interdits580 <- c(0:8, 11L, 12L, 14:31, 0xFFFEL, 0xFFFFL)
  cr580 <- 13L   # admis par XML 1.0, refuse : relu en saut de ligne par un analyseur conforme
  verifier("engine_ecrire_xlsx() : les controles C0 hors tabulation et saut de ligne (retour chariot compris), U+FFFE et U+FFFF sont refuses en cellule, aucun fichier cree (#580)",
           all(vapply(setdiff(c(interdits580, cr580), 0L), function(cp) {   # U+0000 : impossible dans une chaine R
             r <- refus580(data.frame(a = paste0("a", intToUtf8(cp), "b"), stringsAsFactors = FALSE))
             motif580(r, "la cellule A2", sprintf("U+%04X", cp))
           }, logical(1))))
  verifier("engine_ecrire_xlsx() : UTF-8 invalide (octet 0xE9 isole, substitut U+D800 encode) refuse en cellule, en en-tete et dans le nom de la feuille, aucun fichier cree (#580)",
           {
             mauvais <- c(rawToChar(as.raw(c(0x61, 0xE9, 0x62))), rawToChar(as.raw(c(0xED, 0xA0, 0x80))))
             all(vapply(mauvais, function(m) {
               rc <- refus580(data.frame(a = m, stringsAsFactors = FALSE))
               dh <- data.frame(a = 1); names(dh) <- m
               rh <- refus580(dh); rf <- refus580(d580, m)
               motif580(rc, "la cellule A2", "UTF-8 valide") && motif580(rh, "l'en-tete de la colonne 1", "UTF-8 valide") &&
                 motif580(rf, "le nom de la feuille", "UTF-8 valide")
             }, logical(1)))
           })
  # En-tete : ecrit comme texte de cellule (<t>), non comme attribut : meme
  # regle que la cellule. Le lecteur interne relit les blancs d'un nom de
  # colonne en espaces (comportement du lecteur, hors de cette issue) :
  # l'en-tete est donc controle dans le XML ecrit, les cellules par la relecture.
  verifier("engine_ecrire_xlsx() : tabulation et saut de ligne admis en cellule (relus identical(), texte marque latin1 compris) et en en-tete (ecrits tels quels dans la feuille) (#580)",
           {
             f <- file.path(h580, "admis580.xlsx")
             txt <- c("a\tb", "a\nb", "c\u00e9")
             latin <- iconv("caf\u00e9", "UTF-8", "latin1")
             d <- data.frame(a = c(txt, latin), stringsAsFactors = FALSE)
             names(d) <- "e\tn\nt\u00e9te"
             ecrire580(d, f)
             l <- engine_lire_xlsx(f)
             rep580 <- tempfile("dec580_"); utils::unzip(f, exdir = rep580)
             xml580 <- rawToChar(readBin(file.path(rep580, "xl", "worksheets", "sheet1.xml"), "raw", 10000L))
             identical(l[[1]], enc2utf8(d[[1]])) &&
               grepl("<t>e\tn\nt\u00e9te</t>", xml580, fixed = TRUE)
           })
  # Ecriture en octets (#602) : aucune partie de l'archive ne porte l'octet
  # 0x0D pour un texte a saut de ligne (en mode texte, writeLines() ecrivait
  # "\r\n" sous Windows) ; le saut de ligne de la cellule et de l'en-tete est
  # ecrit 0x0A seul dans la feuille. Lecture brute des parties decompressees.
  # Non discriminant sous Linux (l'ancien writeLines() en mode texte n'y
  # ecrivait pas non plus 0x0D) ; garde sous Windows.
  verifier("engine_ecrire_xlsx() : saut de ligne en cellule et en en-tete, aucune des cinq parties de l'archive ne contient l'octet 0x0D, saut de ligne ecrit 0x0A seul (#602)",
           {
             f <- file.path(h580, "octets602.xlsx")
             d <- data.frame(a = c("a\nb", "c\n\nd\n"), stringsAsFactors = FALSE)
             names(d) <- "e\nt"
             ecrire580(d, f)
             rep602 <- tempfile("dec602_"); utils::unzip(f, exdir = rep602)
             parties <- list.files(rep602, recursive = TRUE, all.files = TRUE)
             brut <- lapply(file.path(rep602, parties), function(p) readBin(p, "raw", file.size(p)))
             feuille <- brut[[match("xl/worksheets/sheet1.xml", parties)]]
             a_trouver <- function(motif) grepl(motif, rawToChar(feuille), fixed = TRUE)
             unlink(rep602, recursive = TRUE)
             length(parties) == 5L && !any(vapply(brut, function(b) any(b == as.raw(0x0D)), logical(1))) &&
               a_trouver("<t>a\nb</t>") && a_trouver("<t>c\n\nd\n</t>") && a_trouver("<t>e\nt</t>")
           })
  verifier("engine_ecrire_xlsx() : retour chariot refuse en cellule et en en-tete (usp_refus_ecriture, emplacement et U+000D cites, caractere non conserve a la relecture, aucun fichier cree) (#580)",
           {
             rc <- refus580(data.frame(a = c("ok", "x\ry"), stringsAsFactors = FALSE))
             dh <- data.frame(a = 1); names(dh) <- "x\ry"
             rh <- refus580(dh)
             motif580(rc, "la cellule A3", "U+000D") && motif580(rh, "l'en-tete de la colonne 1 (cellule A1)", "U+000D") &&
               grepl("ne conserve pas a la relecture", rc$msg, fixed = TRUE) &&
               grepl("ne conserve pas a la relecture", rh$msg, fixed = TRUE)
           })
  verifier("engine_ecrire_xlsx() : tabulation, saut de ligne et retour chariot refuses dans le nom de la feuille (usp_refus_ecriture, U+0009, U+000A, U+000D cites, aucun fichier cree) (#580)",
           all(vapply(c(9L, 10L, 13L), function(cp) {
             r <- refus580(d580, paste0("a", intToUtf8(cp), "b"))
             motif580(r, "le nom de la feuille", sprintf("U+%04X", cp)) &&
               grepl("ne conserve pas a la relecture", r$msg, fixed = TRUE)
           }, logical(1))))
  verifier("engine_ecrire_xlsx() : un nom de feuille ordinaire (accent, espace, &, <) est admis, le fichier est cree (#580)",
           {
             f <- file.path(h580, "feuille580.xlsx"); if (file.exists(f)) unlink(f)
             e <- tryCatch(ecrire580(d580, f, "Donn\u00e9es & <1>"), error = function(e) e)
             !inherits(e, "error") && file.exists(f)
           })
  verifier("engine_ecrire_xlsx() : feuille = 1 (nombre fini seul) ecrit la feuille \"1\", comme avant le controle (#580)",
           {
             f <- file.path(h580, "feuille1_580.xlsx"); if (file.exists(f)) unlink(f)
             e <- tryCatch(ecrire580(d580, f, 1), error = function(e) e)
             rep <- tempfile("fe580_"); if (!inherits(e, "error")) utils::unzip(f, exdir = rep)
             !inherits(e, "error") && file.exists(f) &&
               grepl('<sheet name="1" ', paste(readLines(file.path(rep, "xl", "workbook.xml"), warn = FALSE), collapse = ""), fixed = TRUE)
           })
  verifier("engine_ecrire_xlsx() : feuille NA, NA_character_, vide, vecteur, Inf, liste, NULL ou facteur refusee par un usp_refus_ecriture motive, jamais par une erreur R brute, aucun fichier cree (#580)",
           all(vapply(list(NA, NA_character_, NA_real_, "", c("a", "b"), Inf, list("a"), NULL, factor("a")), function(fe) {
             r <- refus580(d580, fe)
             r$classe && !r$cree && grepl("nom de la feuille doit etre une chaine unique", r$msg, fixed = TRUE) &&
               grepl("aucun fichier ecrit", r$msg, fixed = TRUE)
           }, logical(1))))
  # Chemin vide, non chaine, vecteur, NA ou finissant par une barre : refus
  # avant toute ecriture, depuis un repertoire courant vide (avant : "sub/"
  # ecrivait "sub.zip", "" ecrivait "<repertoire courant>.zip")
  verifier("engine_ecrire_xlsx() : chemin vide, NA, vecteur, non chaine ou finissant par une barre (oblique ou inverse) refuse par un usp_refus_ecriture motive, aucun fichier cree (#580)",
           {
             rep580c <- normalizePath(tempfile("chemin580_"), winslash = "/", mustWork = FALSE)
             dir.create(rep580c); rep580c <- normalizePath(rep580c, winslash = "/")
             zip580c <- paste0(rep580c, ".zip")
             all(vapply(list("", NA, NA_character_, c("a", "b"), "sub/", "sub\\", "sub//", 1, NULL, list("a.xlsx")), function(ch) {
               e <- depuis580(rep580c, tryCatch(ecrire580(d580, ch), error = function(e) e))
               identical(class(e), c("usp_refus_ecriture", "error", "condition")) &&
                 grepl("le chemin doit etre une chaine unique", conditionMessage(e), fixed = TRUE) &&
                 grepl("aucun fichier ecrit", conditionMessage(e), fixed = TRUE) &&
                 !length(list.files(rep580c, all.files = TRUE, no.. = TRUE, recursive = TRUE, include.dirs = TRUE)) &&
                 !file.exists(zip580c)
             }, logical(1)))
           })
  verifier("engine_ecrire_xlsx() : un chemin ordinaire (sans barre finale) reste admis (#580)",
           {
             f <- file.path(h580, "chemin_ok580.xlsx"); if (file.exists(f)) unlink(f)
             r <- tryCatch(ecrire580(d580, f), error = function(e) e)
             !inherits(r, "error") && identical(r, f) && file.exists(f)
           })
  # Chemin de sortie, troisieme reprise (#580) : chemin de la plateforme, fichier
  # designe, encodage. Chaque refus est juge depuis un repertoire courant propre
  # (contenant un dossier "sub" et un dossier "dos.xlsx"), classe
  # usp_refus_ecriture, motif cite, aucun avertissement R, et inventaire de
  # tempdir() (repertoire courant, HOME redirige et autres dossiers de ce
  # fichier compris) inchange : rien de cree ni retire, nulle part.
  inventaire580 <- function() sort(list.files(tempdir(), all.files = TRUE, no.. = TRUE,
                                              recursive = TRUE, include.dirs = TRUE))
  nouveau_rep580 <- function(pref) {
    rep <- normalizePath(tempfile(pref), winslash = "/", mustWork = FALSE)
    dir.create(file.path(rep, "sub"), recursive = TRUE); dir.create(file.path(rep, "dos.xlsx"))
    normalizePath(rep, winslash = "/")
  }
  refus580p <- function(chemin, motif) {
    rep <- nouveau_rep580("chp580_")
    avant <- inventaire580(); wd_avant <- getwd(); n_avert <- 0L
    e <- depuis580(rep, withCallingHandlers(
      tryCatch(ecrire580(d580, chemin), error = function(e) e),
      warning = function(w) { n_avert <<- n_avert + 1L; invokeRestart("muffleWarning") }))
    msg <- if (inherits(e, "error")) conditionMessage(e) else ""
    identical(class(e), c("usp_refus_ecriture", "error", "condition")) && n_avert == 0L &&
      grepl(motif, msg, fixed = TRUE) && grepl("aucun fichier ecrit", msg, fixed = TRUE) &&
      identical(inventaire580(), avant) && identical(getwd(), wd_avant) &&
      dir.exists(file.path(rep, "sub")) && dir.exists(file.path(rep, "dos.xlsx"))
  }
  if (.Platform$OS.type == "unix") {
    verifier("engine_ecrire_xlsx() : sous unix, \"X:f.xlsx\", \"C:f.xlsx\", \"C:\", \"\\\\srv\\p\\f.xlsx\" et \"C:/a/f.xlsx\" refuses (usp_refus_ecriture, pas un chemin de ce systeme), aucun fichier cree nulle part, aucun avertissement (#580)",
             all(vapply(c("X:f.xlsx", "C:f.xlsx", "C:", "\\\\srv\\p\\f.xlsx", "C:/a/f.xlsx", "c:\\a\\f.xlsx"),
                        refus580p, logical(1), motif = "n'est pas un chemin de ce systeme")))
    verifier("engine_ecrire_xlsx() : sous unix, un chemin en \"//serveur/...\" reste un chemin absolu (non refuse comme chemin de plateforme), et un nom a deux-points interne reste admis (#580)",
             {
               e1 <- tryCatch(ecrire580(d580, "//serveur_inexistant580/p/f.xlsx"), error = function(e) e)
               f2 <- file.path(h580, "a:b580.xlsx"); if (file.exists(f2)) unlink(f2)
               e2 <- tryCatch(ecrire580(d580, f2), error = function(e) e)
               inherits(e1, "usp_refus_ecriture") &&
                 !grepl("n'est pas un chemin de ce systeme", conditionMessage(e1), fixed = TRUE) &&
                 !inherits(e2, "error") && file.exists(f2)
             })
  }
  # Forme "X:" sans barre sous Windows (#603), de bout en bout : le systeme
  # "windows" est simule en remplacant, dans l'environnement du moteur (ADR 0016),
  # .xlsx_defaut_chemin() par un appel de l'original avec systeme = "windows" ;
  # restauree en sortie. Le refus precede toute ecriture : classe
  # usp_refus_ecriture, texte attendu en entier, aucun avertissement, inventaire
  # de tempdir() et repertoire courant inchanges.
  en_windows603 <- function(expr) {
    orig <- get(".xlsx_defaut_chemin", envir = env488)
    assign(".xlsx_defaut_chemin", function(chemin) orig(chemin, "windows"), envir = env488)
    on.exit(assign(".xlsx_defaut_chemin", orig, envir = env488), add = TRUE)
    force(expr)
  }
  verifier("engine_ecrire_xlsx() : systeme \"windows\" simule, \"X:f.xlsx\", \"c:f.xlsx\" et \"X:\" refuses (usp_refus_ecriture) avec le texte attendu en entier, aucun fichier cree nulle part, aucun avertissement (#603)",
           all(vapply(c("X:f.xlsx", "c:f.xlsx", "X:"), function(ch) {
             rep <- nouveau_rep580("chw603_")
             avant <- inventaire580(); wd_avant <- getwd(); n_avert <- 0L
             e <- en_windows603(depuis580(rep, withCallingHandlers(
               tryCatch(ecrire580(d580, ch), error = function(e) e),
               warning = function(w) { n_avert <<- n_avert + 1L; invokeRestart("muffleWarning") })))
             identical(class(e), c("usp_refus_ecriture", "error", "condition")) && n_avert == 0L &&
               identical(conditionMessage(e),
                         paste0("Ecriture du fichier .xlsx impossible : ", txt603_windows, " ; aucun fichier ecrit.")) &&
               identical(inventaire580(), avant) && identical(getwd(), wd_avant) &&
               !file.exists(file.path(rep, "f.xlsx"))
           }, logical(1))) &&
             identical(get(".xlsx_defaut_chemin", envir = env488)("X:f.xlsx"),
                       if (.Platform$OS.type == "unix") txt603_unix else txt603_windows))
  verifier("engine_ecrire_xlsx() : un dossier existant (\"dos.xlsx\"), \".\", \"..\", \"sub/..\", \"sub/.\", \"sub\", \"f\", \"f.csv\" et \"f.xlsx.zip\" refuses, motif .xlsx ou dossier existant, rien cree (ni sub.zip, ni f.zip) (#580)",
           refus580p("dos.xlsx", "designe un dossier existant") &&
             all(vapply(c(".", "..", "sub/..", "sub/.", "sub", "f", "f.csv", "f.xlsx.zip", "f.xlsx.", "xlsx"),
                        refus580p, logical(1), motif = "se termine par .xlsx")))
  verifier("engine_ecrire_xlsx() : un dossier existant donne en chemin absolu est refuse de meme (#580)",
           {
             rep <- nouveau_rep580("chd580_"); avant <- inventaire580()
             e1 <- tryCatch(ecrire580(d580, file.path(rep, "dos.xlsx")), error = function(e) e)
             e2 <- tryCatch(ecrire580(d580, file.path(rep, "sub")), error = function(e) e)
             inherits(e1, "usp_refus_ecriture") && grepl("designe un dossier existant", conditionMessage(e1), fixed = TRUE) &&
               inherits(e2, "usp_refus_ecriture") && identical(inventaire580(), avant)
           })
  verifier("engine_ecrire_xlsx() : \"F.XLSX\" et \"g.XlSx\" (casse indifferente) admis et ecrits, valeur rendue = fichier existant, relus identical() (#580)",
           {
             rep <- nouveau_rep580("chm580_")
             all(vapply(c("F.XLSX", "g.XlSx"), function(ch) {
               r <- depuis580(rep, ecrire580(d580, ch))
               identical(r, file.path(rep, ch)) && file.exists(r) &&
                 identical(engine_lire_xlsx(r), d580)
             }, logical(1)))
           })
  octets580 <- function(s) { Encoding(s) <- "bytes"; s }
  # Chemin "bytes" non ASCII ou UTF-8 invalide : refus motive, sans erreur R
  # brute ni avertissement (avant : simpleError "translating strings with
  # bytes encoding is not allowed" ; avec le paquet zip, "caf\xe9.xlsx" ecrivait
  # un fichier au nom invalide)
  verifier("engine_ecrire_xlsx() : chemin \"bytes\" non ASCII refuse (motif \"bytes\"), chemin \"bytes\" ASCII admis, sans avertissement, rien cree (#580)",
           {
             m <- octets580("caf\xc3\xa9.xlsx")
             rep <- nouveau_rep580("chb580_")
             asc <- octets580("bytes_ascii_chemin580.xlsx")
             r <- tryCatch(depuis580(rep, ecrire580(d580, asc)), error = function(e) e)
             identical(Encoding(m), "bytes") && refus580p(m, "\"bytes\"") &&
               !inherits(r, "error") && file.exists(file.path(rep, "bytes_ascii_chemin580.xlsx"))
           })
  if (isTRUE(l10n_info()[["UTF-8"]])) {
    verifier("engine_ecrire_xlsx() : chemin \"caf\\xe9.xlsx\" non marque (UTF-8 invalide) refuse (motif UTF-8 valide), sans avertissement, rien cree ; NA et non chaine refuses sans avertissement (#580)",
             {
               n_avert <- 0L
               autres <- withCallingHandlers(
                 vapply(list(NA, NA_character_, 1, NULL, c("a.xlsx", "b.xlsx"), list("a.xlsx"), ""), function(ch) {
                   e <- tryCatch(ecrire580(d580, ch), error = function(e) e)
                   identical(class(e), c("usp_refus_ecriture", "error", "condition")) &&
                     grepl("le chemin doit etre une chaine unique", conditionMessage(e), fixed = TRUE)
                 }, logical(1)),
                 warning = function(w) { n_avert <<- n_avert + 1L; invokeRestart("muffleWarning") })
               refus580p("caf\xe9.xlsx", "UTF-8 valide") && all(autres) && n_avert == 0L
             })
  } else cat("  [saute] chemin \"caf\\xe9.xlsx\" non marque (#580) : locale de la batterie non UTF-8\n")
  verifier("engine_ecrire_xlsx() : appels legitimes admis (tempfile(fileext = \".xlsx\"), relatif, relatif avec dossier existant, \"~\"), valeur rendue = fichier existant (#580)",
           {
             rep <- nouveau_rep580("chl580_")
             f1 <- tempfile(fileext = ".xlsx")
             r1 <- ecrire580(d580, f1)
             r2 <- depuis580(rep, ecrire580(d580, "rel580.xlsx"))
             r3 <- depuis580(rep, ecrire580(d580, "./sub/rel580.xlsx"))
             ok <- identical(r1, normalizePath(f1, winslash = "/")) && file.exists(r1) &&
               identical(r2, file.path(rep, "rel580.xlsx")) && file.exists(r2) &&
               identical(r3, file.path(rep, "sub", "rel580.xlsx")) && file.exists(r3)
             if (identical(normalizePath(sous_home580(h580, path.expand("~")), winslash = "/", mustWork = FALSE), h580)) {
               r4 <- sous_home580(h580, ecrire580(d580, "~/legitime580.xlsx"))
               ok <- ok && identical(r4, file.path(h580, "legitime580.xlsx")) && file.exists(r4)
             }
             ok
           })
  # Valeur rendue seulement si le fichier existe : archive absente apres un
  # retour sans erreur (zip::zipr(), puis utils::zip() rendant 0), simule par
  # une substitution de "::" dans l'environnement du moteur (ADR 0016)
  sans_archive580 <- function(pkg_nom, nom, valeur, expr) {
    assign("::", function(pkg, name) {
      pkg <- as.character(substitute(pkg)); name <- as.character(substitute(name))
      if (pkg == pkg_nom && name == nom) function(...) valeur else getExportedValue(pkg, name)
    }, envir = env488)
    on.exit(rm("::", envir = env488), add = TRUE)
    force(expr)
  }
  if (base::requireNamespace("zip", quietly = TRUE)) {
    verifier("engine_ecrire_xlsx() : zip::zipr() rendant sans erreur ni archive, sans commande zip -> usp_refus_ecriture \"archive absente\", aucune valeur rendue (#580)",
             {
               f <- file.path(h580, "absente580.xlsx"); if (file.exists(f)) unlink(f)
               ancien <- Sys.getenv("R_ZIPCMD", unset = NA)
               Sys.setenv(R_ZIPCMD = "commande_zip_absente_usp580")
               on.exit(if (is.na(ancien)) Sys.unsetenv("R_ZIPCMD") else Sys.setenv(R_ZIPCMD = ancien), add = TRUE)
               e <- tryCatch(sans_archive580("zip", "zipr", NULL, engine_ecrire_xlsx(d580, f)), error = function(e) e)
               identical(class(e), c("usp_refus_ecriture", "error", "condition")) && !file.exists(f) &&
                 grepl("paquet zip : archive absente apres l'ecriture", conditionMessage(e), fixed = TRUE)
             })
  } else cat("  [saute] archive absente apres zip::zipr() (#580) : paquet zip non installe\n")
  if (nzchar(Sys.which("zip"))) {
    verifier("engine_ecrire_xlsx() : utils::zip() rendant 0 sans archive -> usp_refus_ecriture \"statut 0 mais archive absente\", aucune valeur rendue (#580)",
             {
               f <- file.path(h580, "absente580b.xlsx"); if (file.exists(f)) unlink(f)
               e <- tryCatch(sans488("zip", sans_archive580("utils", "zip", 0L, engine_ecrire_xlsx(d580, f))),
                             error = function(e) e)
               identical(class(e), c("usp_refus_ecriture", "error", "condition")) && !file.exists(f) &&
                 grepl("statut 0 mais archive absente", conditionMessage(e), fixed = TRUE)
             })
  } else cat("  [saute] archive absente apres utils::zip() (#580) : commande zip indisponible\n")
  # Guillemet double d'un nom de feuille : echappe &quot; dans l'attribut name
  # (avant : XML mal forme, classeur refuse par le lecteur interne) ; dans le
  # texte d'une cellule il reste ecrit tel quel.
  verifier("engine_ecrire_xlsx() : nom de feuille a guillemet double ecrit &quot; dans workbook.xml, classeur relu intact par le lecteur interne, guillemet de cellule inchange (#580)",
           {
             f <- file.path(h580, "guillemet580.xlsx"); if (file.exists(f)) unlink(f)
             dq <- data.frame(a = c(0.1, 1/3), b = c('di"t', "y"), stringsAsFactors = FALSE)
             e <- tryCatch(ecrire580(dq, f, 'a"b'), error = function(e) e)
             if (inherits(e, "error")) FALSE else {
               rep <- tempfile("gui580_"); utils::unzip(f, exdir = rep)
               lire_txt <- function(...) paste(readLines(file.path(rep, ...), warn = FALSE), collapse = "")
               grepl('<sheet name="a&quot;b" ', lire_txt("xl", "workbook.xml"), fixed = TRUE) &&
                 grepl('<t>di"t</t>', lire_txt("xl", "worksheets", "sheet1.xml"), fixed = TRUE) &&
                 identical(engine_lire_xlsx(f), dq)
             }
           })
  if (AVEC_TEMOIN_OPENXLSX) {
    verifier("engine_ecrire_xlsx() : nom de feuille a guillemet double relu a l'identique par le temoin openxlsx (getSheetNames()), donnees intactes (read.xlsx()) (#580, ADR 0020)",
             {
               f <- file.path(h580, "guillemet580.xlsx")
               dq <- data.frame(a = c(0.1, 1/3), b = c('di"t', "y"), stringsAsFactors = FALSE)
               identical(temoin_openxlsx(f, quoi = "feuilles"), 'a"b') &&
                 identical(temoin_openxlsx(f), dq)
             })
  } else cat("  [saute] nom de feuille a guillemet relu par le temoin openxlsx (#580) : paquet non installe\n")
  # Chaine marquee "bytes" : refusee a tous les emplacements des qu'elle est
  # non ASCII, meme UTF-8 valide (avant : erreur R brute de sprintf() en cellule
  # et en en-tete, admise en nom de feuille) ; une chaine bytes ASCII reste admise.
  verifier("engine_ecrire_xlsx() : chaine \"caf\\xc3\\xa9\" marquee bytes (UTF-8 valide, non ASCII) refusee en cellule, en en-tete et en nom de feuille, motif \"bytes\", aucun fichier cree (#580)",
           {
             m <- octets580("caf\xc3\xa9")
             rc <- refus580(data.frame(a = m, stringsAsFactors = FALSE))
             dh <- data.frame(a = 1); names(dh) <- m
             rh <- refus580(dh); rf <- refus580(d580, m)
             identical(Encoding(m), "bytes") && validUTF8(m) &&
               motif580(rc, "la cellule A2", "\"bytes\"") &&
               motif580(rh, "l'en-tete de la colonne 1 (cellule A1)", "\"bytes\"") &&
               motif580(rf, "le nom de la feuille", "\"bytes\"")
           })
  verifier("engine_ecrire_xlsx() : chaine \"abc\" marquee bytes (ASCII) admise en cellule, en en-tete et en nom de feuille, fichier cree et relu (#580)",
           {
             f <- file.path(h580, "bytes_ascii580.xlsx"); if (file.exists(f)) unlink(f)
             m <- octets580("abc")
             d <- data.frame(a = m, stringsAsFactors = FALSE); names(d) <- m
             e <- tryCatch(ecrire580(d, f, m), error = function(e) e)
             !inherits(e, "error") && file.exists(f) &&
               identical(engine_lire_xlsx(f), data.frame(abc = "abc", stringsAsFactors = FALSE))
           })
} else cat("  [saute] refus et ecriture xlsx (#580) : aucune voie d'ecriture xlsx\n")

fin_fichier()
