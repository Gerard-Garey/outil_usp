###############################################################################
#  tests/unitaires/test_transmission_arguments.R  --  ARGUMENTS DE run_engine()
#  (issue #708, decision CV-50 ; constat N9-3 et m-3 du lot 1 de la seconde
#  revue de version 4.0.0)
#
#  Pour CHAQUE argument de run_engine() : une valeur non par defaut, dont
#  l'effet sur le resultat est compare a l'appel direct de la fonction du
#  moteur qui la recoit ; puis la preuve que cette valeur change quelque chose
#  (sans quoi l'egalite ne prouverait pas la transmission). La derniere
#  assertion compare la liste des arguments controles a formals(run_engine) :
#  un argument ajoute au moteur et non couvert ici fait echouer le fichier.
#  Les comparaisons portent sur des objets calcules dans la meme session, jamais
#  sur des nombres ecrits : elles ne dependent pas de la plateforme.
#  La completude porte sur les NOMS des arguments : la validation de leurs
#  valeurs (refus, domaines) n'est pas l'objet de ce fichier, voir
#  test_controles_entree.R et test_calibration.R.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_transmission_arguments.R")

couverts708 <- character(0)
# arg : nom de l'argument de run_engine() ; egal : resultat de run_engine()
# contre l'appel direct ; differe : la valeur non par defaut change le resultat
# de cet appel direct.
transmis708 <- function(arg, quoi, egal, differe) {
  couverts708 <<- union(couverts708, arg)
  verifier(sprintf("#708 %s : %s, egal a l'appel direct", arg, quoi), egal)
  verifier(sprintf("#708 %s : %s, la valeur non par defaut change le resultat", arg, quoi), differe)
}
# Lignes de test comparees : celles du jackknife et de la largeur des IC, qui
# n'existent qu'avec les elements que run_engine() calcule lui-meme
# (robustesse), sont retirees des deux cotes ; detail et estimation non compares.
champs708 <- function(L)
  lapply(Filter(function(l) !grepl("jackknife|Largeur relative de l'IC", l$test), L), `[`,
         c("famille", "test", "variante", "type", "verdict", "stat", "p_exacte", "p_asymptotique",
           "p_mc", "p_retenue"))
ligne708 <- function(L, nom) champs708(Filter(function(l) identical(l$test, nom), L))
NOM_TOST_708 <- "Equivalence de la constante a zero (TOST)"
std708 <- function(...) usp_parametre_standard(...)$sigma_standard
quantiles708 <- c(.025, .05, .5, .95, .975)

# Douze annees, de la plus ancienne a la plus recente.
x708 <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22, 140.50, 138.10, 150.20, 149.30)
y708 <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37, 99.10, 104.60, 93.80, 121.50)

## --- Appel 1 : primes, serie renversee et tronquee, saisies non par defaut ------
# Dix annees fournies de la plus recente a la plus ancienne, T = 8 retenues ;
# reglement 2026/269 (date de 2027), reassurance non proportionnelle declaree
# presente ; segment II-1 (bareme long par defaut) avec le bareme court saisi.
xi <- rev(x708[1:10]); yi <- rev(y708[1:10])
xr <- x708[3:10]; yr <- y708[3:10]
DATE_2027 <- "2027-06-30"
r1 <- run_engine(xi, yi, methode = "premium", segment = 1, T = 8, B = 99, alpha = 0.25,
                 theta_equiv = 0.05, seed = 7, bareme = "court", plus_recent_en_dernier = FALSE,
                 nature_donnees = "nettes", date_reference = DATE_2027, reassurance_np = TRUE)
verifier("#708 appel 1 (premium) abouti", isTRUE(r1$ok))
s1 <- std708("premium", 1, "II", "nettes", NULL, DATE_2027, TRUE)
fit1 <- usp_ajuster(xr, yr)
boot1 <- usp_bootstrap(fit1, B = 99, seed = 7, progres = FALSE)
lrd1 <- usp_lr_delta(fit1, B = 99, seed = 7)
tests1 <- usp_tests(fit1, boot1, 0.25, theta_equiv = 0.05, methode = "premium", lr_delta = lrd1)

serie1 <- identical(r1$donnees$xt, xr) && identical(r1$donnees$yt, yr) &&
  identical(r1$ajustement$sigma, fit1$sigma)
transmis708("xt", "serie retenue et ajustement", serie1,
            !identical(usp_ajuster(y708[3:10] * 1.3, yr)$sigma, fit1$sigma))
transmis708("yt", "serie retenue et ajustement", serie1,
            !identical(usp_ajuster(xr, xr * 0.7)$sigma, fit1$sigma))
transmis708("plus_recent_en_dernier", "xt et yt renverses ensemble", serie1,
            # Sans renversement, les huit dernieres valeurs fournies.
            !identical(usp_ajuster(utils::tail(xi, 8), utils::tail(yi, 8))$sigma, fit1$sigma) &&
              !identical(utils::tail(yi, 8), yr))
transmis708("T", "les huit annees les plus recentes", serie1 && identical(r1$metadata$T, 8L),
            !identical(usp_ajuster(rev(xi), rev(yi))$sigma, fit1$sigma))
transmis708("segment", "sigma standard et controles A du segment",
            identical(r1$parametre_final$sigma_standard, s1) && identical(r1$metadata$segment, 1) &&
              identical(r1$controles, c(usp_controle_donnees(xr, yr, 0.25, bareme = "court",
                                                             segment = 1, annexe = "II"),
                                        usp_controles_numeriques(fit1))),
            # II-3, et non II-2 dont le sigma net (8 %) egale celui de II-1 a l'arrondi pres.
            abs(std708("premium", 3, "II", "nettes", NULL, DATE_2027, TRUE) - s1) > 0.01)
transmis708("nature_donnees", "facteur NP sur donnees nettes",
            identical(r1$metadata$nature_donnees, "nettes") &&
              identical(r1$parametre_final$sigma_standard, s1),
            !identical(std708("premium", 1, "II", "brutes", NULL, DATE_2027, TRUE), s1))
texte <- function(date) engine_valider_declarations("premium", 1, "II", "nettes", date,
                                                    TRUE)$texte_applicable
transmis708("date_reference", "texte applicable",
            identical(r1$metadata$date_reference, DATE_2027) &&
              identical(r1$metadata$texte_applicable, texte(DATE_2027)),
            !identical(texte(DATE_REFERENCE_TESTS), texte(DATE_2027)))
transmis708("reassurance_np", "facteur NP sous le texte 2026/269",
            identical(r1$metadata$reassurance_np, TRUE) &&
              identical(r1$parametre_final$sigma_standard, s1),
            !identical(std708("premium", 1, "II", "nettes", NULL, DATE_2027, FALSE), s1))
transmis708("B", "replications du bootstrap et du rapport de vraisemblance",
            identical(r1$bootstrap, boot1) && identical(r1$lr_delta$B, 99) &&
              identical(r1$metadata$B, 99),
            # La valeur par defaut (999) donnerait des vecteurs de 999 valeurs.
            length(boot1$sigma_boot) == 99L && eval(formals(run_engine)$B) != 99)
transmis708("seed", "bootstrap", identical(r1$metadata$seed, 7) && identical(r1$bootstrap, boot1),
            !identical(usp_bootstrap(fit1, B = 99, progres = FALSE)$sigma_boot, boot1$sigma_boot))
transmis708("seed", "rapport de vraisemblance aux bornes de delta", identical(r1$lr_delta, lrd1),
            !identical(usp_lr_delta(fit1, B = 99)$borne0$lr_boot, lrd1$borne0$lr_boot))
transmis708("alpha", "lignes de la batterie au seuil saisi",
            identical(r1$metadata$alpha, 0.25) && identical(champs708(r1$tests), champs708(tests1)),
            !identical(champs708(usp_tests(fit1, boot1, 0.10, theta_equiv = 0.05, methode = "premium",
                                           lr_delta = lrd1)), champs708(tests1)))
transmis708("theta_equiv", "ligne TOST",
            identical(r1$metadata$theta_equiv, 0.05) &&
              identical(ligne708(r1$tests, NOM_TOST_708), ligne708(tests1, NOM_TOST_708)) &&
              length(ligne708(tests1, NOM_TOST_708)) == 1L,
            !identical(ligne708(usp_tests(fit1, boot1, 0.25, methode = "premium", lr_delta = lrd1),
                                NOM_TOST_708), ligne708(tests1, NOM_TOST_708)))
par1 <- usp_parametre(fit1, s1, "court")
jack1 <- usp_jackknife(fit1, s1, "court")
transmis708("bareme", "parametre final",
            identical(r1$metadata$bareme, "court") && identical(r1$parametre_final, par1),
            !identical(usp_parametre(fit1, s1, "long")$sigma_usp, par1$sigma_usp))
transmis708("bareme", "jackknife", identical(r1$jackknife, jack1),
            !identical(usp_jackknife(fit1, s1, "long"), jack1))

## --- Appel 2 : douze annees, sigma standard et marge Delta saisis ---------------
# T = 12 > T_MAX_ENUM_PERMUTATION : le test de Pitman tire des permutations.
r2 <- run_engine(x708, y708, segment = 1, sigma_standard = 0.07, B = 99, delta_equiv = 30, seed = 7,
                 nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("#708 appel 2 (sigma et Delta saisis) abouti", isTRUE(r2$ok))
fit2 <- usp_ajuster(x708, y708)
par2 <- usp_parametre(fit2, 0.07, "long")
perm2 <- usp_permutation_pente(x708, y708, B = 99, seed = 7, unilateral = .pitman_unilateral())
boot2 <- usp_bootstrap(fit2, B = 99, seed = 7, progres = FALSE)
tests2 <- usp_tests(fit2, boot2, delta_equiv = 30, methode = "premium", permutation_pente = perm2)
transmis708("sigma_standard", "parametre final et jackknife",
            identical(r2$parametre_final, par2) && isTRUE(r2$metadata$sigma_standard_saisi) &&
              identical(r2$jackknife, usp_jackknife(fit2, 0.07, "long")),
            !identical(usp_parametre(fit2, std708("premium", 1, "II", "brutes", NULL,
                                                  DATE_REFERENCE_TESTS), "long")$sigma_usp,
                       par2$sigma_usp))
transmis708("delta_equiv", "ligne TOST",
            identical(r2$metadata$delta_equiv, 30) &&
              identical(ligne708(r2$tests, NOM_TOST_708), ligne708(tests2, NOM_TOST_708)) &&
              length(ligne708(tests2, NOM_TOST_708)) == 1L,
            !identical(ligne708(usp_tests(fit2, boot2, methode = "premium", permutation_pente = perm2),
                                NOM_TOST_708), ligne708(tests2, NOM_TOST_708)))
champs_perm <- c("methode", "B", "p_bilateral")
transmis708("seed", "permutations du test de Pitman",
            identical(r2$metadata$permutation_pente, perm2[champs_perm]),
            perm2$methode == "aleatoire" &&
              !identical(usp_permutation_pente(x708, y708, B = 99,
                                               unilateral = .pitman_unilateral())$p_bilateral,
                         perm2$p_bilateral))
transmis708("B", "permutations du test de Pitman",
            identical(r2$metadata$permutation_pente$B, 99), eval(formals(run_engine)$B) != 99)

## --- Appel 3 : reserve no 1, XIV-1, activite entierement perequee ---------------
r3 <- run_engine(xr, yr, methode = "reserve1", segment = 1, annexe = "XIV", B = 99,
                 date_reference = DATE_2027, cdd_qualifiante = FALSE,
                 activite_perequation = "entierement")
verifier("#708 appel 3 (reserve1, XIV-1) abouti", isTRUE(r3$ok))
ps3 <- usp_parametre_standard("reserve1", 1, "XIV", date_reference = DATE_2027,
                              cdd_qualifiante = FALSE, activite_perequation = "entierement")
s3 <- ps3$sigma_standard
fit3 <- usp_ajuster(xr, yr)
boot3 <- usp_bootstrap(fit3, B = 99, progres = FALSE)
lrd3 <- usp_lr_delta(fit3, B = 99)
tests3 <- usp_tests(fit3, boot3, methode = "reserve1", lr_delta = lrd3)
transmis708("methode", "lignes de la methode (familles au point C(2)(e))",
            identical(r3$metadata$methode, "reserve1") &&
              identical(champs708(r3$tests), champs708(tests3)),
            !identical(champs708(usp_tests(fit3, boot3, methode = "premium", lr_delta = lrd3)),
                       champs708(tests3)))
transmis708("annexe", "sigma standard de l'annexe XIV",
            identical(r3$metadata$annexe, "XIV") && identical(r3$parametre_final$sigma_standard, s3),
            !identical(std708("reserve1", 1, "II", date_reference = DATE_2027,
                              cdd_qualifiante = FALSE), s3))
transmis708("activite_perequation", "ecart type de l'acte d'execution",
            identical(r3$metadata$activite_perequation, "entierement") &&
              identical(s3, ps3$sigma_acte) &&
              identical(r3$parametre_final, usp_parametre(fit3, s3, "court")),
            !identical(std708("reserve1", 1, "XIV", date_reference = DATE_2027,
                              cdd_qualifiante = FALSE, activite_perequation = FALSE), s3))
# Annexe transmise aux controles A et a la validation de la serie : la ligne et
# l'avertissement de credibilite lisent le bareme du segment de l'annexe.
ctl3 <- function(annexe) usp_controle_donnees(xr, yr, 0.10, segment = 1, annexe = annexe)
avt3 <- function(annexe) engine_valider_serie_retenue(xr, yr, methode = "reserve1", segment = 1,
                                                      annexe = annexe)$validation$avertissements
transmis708("annexe", "reserve1, controles de qualite",
            identical(r3$controles, c(ctl3("XIV"), usp_controles_numeriques(fit3))),
            !identical(ctl3("II"), ctl3("XIV")))
transmis708("annexe", "reserve1, avertissements de la serie",
            length(avt3("XIV")) > 0L && all(avt3("XIV") %in% r3$validation$avertissements),
            !identical(avt3("II"), avt3("XIV")))
# cdd_qualifiante : TRUE est refusee par la regle du texte, NULL aussi. Les
# refus se comparent a engine_valider_declarations(), sans calcul.
r3v <- run_engine(xr, yr, methode = "reserve1", segment = 1, B = 99, date_reference = DATE_2027,
                  cdd_qualifiante = TRUE)
transmis708("cdd_qualifiante", "declaration consignee (FALSE) et refus (TRUE)",
            identical(r3$metadata$cdd_qualifiante, FALSE) && !r3v$ok &&
              identical(r3v$validation$erreurs,
                        engine_valider_declarations("reserve1", 1, "II", date_reference = DATE_2027,
                                                    cdd_qualifiante = TRUE)$erreurs),
            !engine_valider_declarations("reserve1", 1, "II", date_reference = DATE_2027)$ok &&
              engine_valider_declarations("reserve1", 1, "II", date_reference = DATE_2027,
                                          cdd_qualifiante = FALSE)$ok)

## --- Branche Merz-Wuthrich : arguments transmis par .run_engine_mw() ------------
lire_tri708 <- function(nom) {
  df <- utils::read.csv(file.path(RACINE, "tests", "donnees", nom))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
}
tri708 <- lire_tri708("triangle_mw.csv")
tri708v <- lire_tri708("triangle_mw_volatil.csv")
m1 <- run_engine(methode = "reserve2", triangle = tri708, segment = 1, sigma_standard = 0.07,
                 B = 99, alpha = 0.25, seed = 7, bareme = "court",
                 date_reference = DATE_REFERENCE_TESTS)
verifier("#708 appel 4 (reserve2) abouti", isTRUE(m1$ok))
aj <- mw_ajuster(tri708)
msep <- mw_msep(aj)
parm <- mw_parametre(aj, msep$msep, 0.07, "court")
figes <- .mw_ensembles_figes(aj)
bootm <- mw_bootstrap(aj, B = 99, seed = 7, figes = figes)
testsm <- mw_tests(aj, bootm, 0.25, figes = figes)
resm <- mw_residus(aj); attr(resm, "colonnes_exclues") <- NULL
usp_bm <- parm$credibilite * bootm$sigma_boot + (1 - parm$credibilite) * 0.07
pdm <- function(alpha) mw_plots_data(aj, resm, bootm, msep, sigma_usp_boot = usp_bm,
                                     ic = .engine_quantile(usp_bm, quantiles708),
                                     sigma_usp = parm$sigma_usp, sigma_standard = 0.07, alpha = alpha)
transmis708("triangle", "ajustement et MSEP",
            identical(m1$ajustement, aj) && identical(m1$msep, msep),
            !identical(mw_ajuster(tri708v)$reserve, aj$reserve))
transmis708("methode", "branche reserve2", identical(m1$metadata$methode, "reserve2"),
            # Sans methode (primes), un triangle fourni est une erreur d'usage.
            leve_erreur(run_engine(triangle = tri708, segment = 1, B = 99,
                                   date_reference = DATE_REFERENCE_TESTS)))
transmis708("sigma_standard", "reserve2, parametre final",
            identical(m1$parametre_final$sigma_usp, parm$sigma_usp) &&
              identical(m1$parametre_final$sigma_standard, 0.07),
            !identical(mw_parametre(aj, msep$msep, std708("reserve2", 1,
                                                          date_reference = DATE_REFERENCE_TESTS),
                                    "court")$sigma_usp, parm$sigma_usp))
transmis708("bareme", "reserve2, parametre final",
            identical(m1$parametre_final$credibilite, parm$credibilite) &&
              identical(m1$parametre_final$sigma_usp, parm$sigma_usp),
            !identical(mw_parametre(aj, msep$msep, 0.07, "long")$sigma_usp, parm$sigma_usp))
transmis708("B", "reserve2, bootstrap",
            identical(m1$metadata$B, 99) && identical(m1$bootstrap, bootm),
            length(bootm$sigma_boot) <= 99L && eval(formals(run_engine)$B) != 99)
transmis708("seed", "reserve2, bootstrap",
            identical(m1$metadata$seed, 7) && identical(m1$bootstrap, bootm),
            !identical(mw_bootstrap(aj, B = 99, figes = figes)$sigma_boot, bootm$sigma_boot))
transmis708("alpha", "reserve2, verdicts",
            identical(m1$metadata$alpha, 0.25) && identical(m1$tests, testsm),
            !identical(champs708(mw_tests(aj, bootm, 0.10, figes = figes)), champs708(testsm)))
transmis708("alpha", "reserve2, graphiques", identical(m1$plots_data, pdm(0.25)),
            !identical(pdm(0.10), pdm(0.25)))

# XIV-1 et declarations par la branche reserve2.
m2 <- run_engine(methode = "reserve2", triangle = tri708, segment = 1, annexe = "XIV", B = 99,
                 nature_donnees = "nettes", date_reference = DATE_2027, reassurance_np = TRUE,
                 cdd_qualifiante = FALSE, activite_perequation = "entierement")
verifier("#708 appel 5 (reserve2, XIV-1) abouti", isTRUE(m2$ok))
psm <- usp_parametre_standard("reserve2", 1, "XIV", "nettes", NULL, DATE_2027, TRUE, FALSE, "entierement")
transmis708("annexe", "reserve2, sigma standard et declarations",
            identical(m2$metadata$annexe, "XIV") && identical(m2$metadata$segment, 1) &&
              identical(m2$parametre_final$sigma_standard, psm$sigma_standard) &&
              identical(m2$metadata$activite_perequation, "entierement") &&
              identical(m2$metadata$cdd_qualifiante, FALSE) &&
              identical(m2$metadata$reassurance_np, TRUE) &&
              identical(m2$metadata$date_reference, DATE_2027) &&
              identical(m2$metadata$texte_applicable, psm$texte_applicable),
            !identical(std708("reserve2", 1, "II", date_reference = DATE_2027,
                              cdd_qualifiante = FALSE), psm$sigma_standard))
avt5 <- function(annexe) mw_valider_triangle(tri708, segment = 1, annexe = annexe)$avertissements
transmis708("annexe", "reserve2, avertissements du triangle",
            length(avt5("XIV")) > 0L && all(avt5("XIV") %in% m2$validation$avertissements),
            !identical(avt5("II"), avt5("XIV")))
m3 <- run_engine(methode = "reserve2", triangle = tri708, segment = 1, B = 99,
                 nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
transmis708("nature_donnees", "reserve2, refus des donnees brutes",
            !m3$ok && all(.nature_erreurs("reserve2", "brutes") %in% m3$validation$erreurs),
            length(.nature_erreurs("reserve2", "brutes")) > 0L &&
              !length(.nature_erreurs("reserve2", NULL)))

# Segment autre que 1, sans saisie : sigma standard, bareme (court en II-4,
# long en II-1) et avertissements du triangle viennent du segment transmis.
m4 <- run_engine(methode = "reserve2", triangle = tri708, segment = 4, B = 99,
                 date_reference = DATE_REFERENCE_TESTS)
verifier("#708 appel 6 (reserve2, II-4) abouti", isTRUE(m4$ok))
s4 <- std708("reserve2", 4, date_reference = DATE_REFERENCE_TESTS)
par4 <- mw_parametre(aj, msep$msep, s4, usp_bareme_segment(4, "II"))
avt4 <- function(segment) mw_valider_triangle(tri708, segment = segment, annexe = "II")$avertissements
transmis708("segment", "reserve2, sigma standard, bareme et avertissements du segment",
            identical(m4$metadata$segment, 4) &&
              identical(m4$parametre_final$sigma_standard, s4) &&
              identical(m4$parametre_final$sigma_usp, par4$sigma_usp) &&
              identical(m4$validation$avertissements[seq_along(avt4(4))], avt4(4)),
            abs(std708("reserve2", 1, date_reference = DATE_REFERENCE_TESTS) - s4) > 0.005 &&
              !identical(avt4(1), avt4(4)))

## --- Controles de qualite : ECHEC d'amplitude et de doublons (m-3, lot 1) ------
verdict708 <- function(x, y, nom) {
  l <- Filter(function(c) startsWith(c$test, nom), usp_controle_donnees(x, y))
  vapply(l, `[[`, "", "verdict")
}
y_amp <- rep(7, 8) + seq_len(8) / 10
verifier("#708 amplitude du volume : ECHEC a max(x)/min(x) = 10 et au-dela, OK juste en dessous",
         identical(verdict708(c(10, 20, 30, 40, 50, 60, 70, 100), y_amp, "Amplitude du volume"), "ECHEC") &&
           identical(verdict708(c(10, 20, 30, 40, 50, 60, 70, 500), y_amp, "Amplitude du volume"), "ECHEC") &&
           identical(verdict708(c(10, 20, 30, 40, 50, 60, 70, 99.9), y_amp, "Amplitude du volume"), "OK"))
verifier("#708 doublons parfaits : ECHEC sur un couple (x, y) repete, OK quand seul x se repete",
         identical(verdict708(c(100, 100, 30, 40, 50, 60, 70, 80), c(60, 60, 1:6), "Absence de doublons"),
                   "ECHEC") &&
           identical(verdict708(c(100, 100, 30, 40, 50, 60, 70, 80), c(60, 61, 1:6), "Absence de doublons"),
                     "OK"))

## --- Completude ----------------------------------------------------------------
verifier("#708 completude : chaque argument de run_engine() est controle ci-dessus, et eux seuls",
         {
           manquants <- setdiff(names(formals(run_engine)), couverts708)
           en_trop <- setdiff(couverts708, names(formals(run_engine)))
           if (!length(manquants) && !length(en_trop)) TRUE else
             sprintf("argument(s) non controle(s) : %s ; inconnu(s) de run_engine() : %s",
                     paste(manquants, collapse = ", "), paste(en_trop, collapse = ", "))
         })

fin_fichier()
