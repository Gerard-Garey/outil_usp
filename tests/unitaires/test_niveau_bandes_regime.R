###############################################################################
#  tests/unitaires/test_niveau_bandes_regime.R  --  FONCTIONS PURES DE
#  tests/outils_mesure_enveloppes.R ET CONTROLES DE
#  tests/niveau_bandes_regime_t8.R (issue #667)
#
#  Sans calcul de mesure : les definitions du script sont extraites par
#  parse(), le script n'etant execute que pour ses refus (usage, et --ecrire
#  avec le fichier partage non suivi, dans un depot git temporaire). Courbes de
#  la reference premium_interieur confrontees au compte (4.17) de ses bandes
#  et, sur un bootstrap recalcule, enveloppes conditionnelles a la reference ;
#  propriete (4.17) a rang fixe ; estimateur et classes de lecture ; controles
#  (1) a (6) du script, avec un cas negatif chacun et garde contre la
#  comparaison vide. Aucune graine officielle de la mesure n'est tiree.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_niveau_bandes_regime.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
SCRIPT_NB <- file.path(.dossier, "..", "niveau_bandes_regime_t8.R")
ENB <- local({
  env <- new.env(parent = globalenv())
  sys.source(file.path(.dossier, "..", "outils_mesure_enveloppes.R"), envir = env)
  noms <- c("NB_GRAINE_BASE", "NB_ESSAIS_MAX", "NB_DELTA_SIMULE", "NB_COURBES", "nb_graines", "nb_ecarts_graines",
            "nb_lignes_communes", "NB_PART_TIRAGES", "NB_PART_MIN", "nb_compter_interieurs",
            "nb_simuler_jeu", "nb_mention_plafond", "nb_bande", "nb_bandes", "nb_ecarts_reference",
            "nb_compte_conforme", "nb_ecarts_417", "nb_ecarts_md5", "nb_ecarts_effectifs", "nb_indicatrices",
            "nb_ecarts_negatif")
  for (e in as.list(parse(SCRIPT_NB, keep.source = FALSE, encoding = "UTF-8")))
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) && as.character(e[[2L]]) %in% noms) eval(e, env)
  manquants <- noms[!vapply(noms, exists, logical(1), envir = env, inherits = FALSE)]
  if (length(manquants)) stop("definitions absentes du script : ", paste(manquants, collapse = ", "))
  env
})
OT_NB <- new.env()
sys.source(file.path(.dossier, "..", "outils_tests.R"), envir = OT_NB)

## --- Courbes de la reference premium_interieur -------------------------------
j2_nb <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
ref_nb <- readRDS(OT_NB$chemin_reference("premium_interieur"))
x_nb <- j2_nb$xt
er_nb <- ref_nb$plots_data$enveloppes_regime
Z_nb <- ref_nb$bootstrap$z_boot_regime
Lq_nb <- ENB$env_courbes_qq(Z_nb)
Ls_nb <- ENB$env_courbes_spread(Z_nb, x_nb)
bq_nb <- er_nb$qq$bandes
bs_nb <- er_nb$spread$bandes
verifier("Bandes de la reference premium_interieur : compte (4.17) des courbes recalculees = taux restitue (95 et 91 sur 999)",
         nrow(Lq_nb) == 999L && ENB$env_compte_417(Lq_nb, bq_nb$sim_bas, bq_nb$sim_haut) == 95 &&
           ENB$env_compte_417(Ls_nb, bs_nb$sim_bas, bs_nb$sim_haut) == 91 &&
           ENB$nb_compte_conforme(Lq_nb, ENB$nb_bande(er_nb$qq)) && ENB$nb_compte_conforme(Ls_nb, ENB$nb_bande(er_nb$spread)))
verifier("Negatif : lissage f = 0,5 au lieu de 2/3, compte different",
         { L <- ENB$env_courbes_spread(Z_nb, x_nb, f = 0.5)
           ENB$env_compte_417(L, bs_nb$sim_bas, bs_nb$sim_haut) != 91 && !ENB$nb_compte_conforme(L, ENB$nb_bande(er_nb$spread)) })
verifier("Negatif : bande non formee (k NA) ou courbe en moins, compte non conforme",
         !ENB$nb_compte_conforme(Lq_nb, utils::modifyList(ENB$nb_bande(er_nb$qq), list(k = NA_integer_))) &&
           !ENB$nb_compte_conforme(Lq_nb[-1L, ], ENB$nb_bande(er_nb$qq)))
verifier("nb_bandes() sur le bootstrap de la reference : bandes conditionnelles = enveloppes_regime, inconditionnelle du QQ-plot = qqnorm",
         { b <- ENB$nb_bandes(ref_nb$bootstrap, x_nb); o <- order(order(ref_nb$plots_data$qqnorm$theorique))
           identical(b$qq$cond$bandes$sim_bas, bq_nb$sim_bas) && identical(b$qq$cond$bandes$sim_haut, bq_nb$sim_haut) &&
             identical(b$spread$cond$bandes$sim_haut, bs_nb$sim_haut) && identical(b$qq$cond$k, er_nb$qq$k) &&
             identical(b$qq$incond$bandes$sim_bas[o], ref_nb$plots_data$qqnorm$env_sim_bas) &&
             identical(b$qq$incond$k, ref_nb$plots_data$qq_enveloppe$k) &&
             identical(b$spread$incond$k, ref_nb$plots_data$spread_enveloppe$k) })
verifier("nb_bandes() sans regime interieur (V1) : bandes conditionnelles absentes, k NA",
         { b <- ENB$nb_bandes(utils::modifyList(ref_nb$bootstrap, list(p_mc_regime = list(variante = "V1"))), x_nb)
           is.null(b$qq$cond$bandes) && is.na(b$qq$cond$k) && is.na(b$spread$cond$k) && !is.na(b$qq$incond$k) })

## --- Sorties strictes et compte (4.17) a rang fixe ----------------------------
verifier("env_sorties() : une valeur egale a une borne ne sort pas, elle compte dans env_compte_417()",
         { L <- rbind(c(0, 1), c(0, 2), c(3, 1))
           identical(ENB$env_sorties(L, c(0, 0), c(3, 2)), c(FALSE, FALSE, FALSE)) &&
             ENB$env_compte_417(L, c(0, 0), c(3, 2)) == 3L &&
             identical(ENB$env_sorties(L, c(1, 0), c(3, 2)), c(TRUE, TRUE, FALSE)) })
L_nb <- Lq_nb[1:120, ]
SC_nb <- apply(L_nb, 2L, sort)
hors_nb <- function(k) vapply(1:120, function(i) {
  S <- apply(L_nb[-i, ], 2L, sort)
  ENB$env_sorties(L_nb[i, , drop = FALSE], S[k, ], S[120L - k, ])
}, logical(1))
verifier("Rang fixe : compte (4.17) = nombre de courbes hors de la bande de meme rang construite sur les autres, k = 1 a 4",
         all(vapply(1:4, function(k) {
           n <- sum(hors_nb(k)); n > 0 && n == ENB$env_compte_417(L_nb, SC_nb[k, ], SC_nb[121L - k, ])
         }, logical(1))))
verifier("Negatif : compte strict sur les courbes de construction, different",
         sum(ENB$env_sorties(L_nb, SC_nb[2L, ], SC_nb[119L, ])) != ENB$env_compte_417(L_nb, SC_nb[2L, ], SC_nb[119L, ]))
verifier("env_courbes_qq() : lignes non finies ecartees, statistiques d'ordre par ligne",
         identical(unname(ENB$env_courbes_qq(rbind(c(3, 1, 2), c(NA, 1, 2), c(2, Inf, 0), c(0, -1, 5)))),
                   rbind(c(1, 2, 3), c(-1, 0, 5))))
verifier("env_taux_hors_echantillon() : proportion des courbes hors bande, NA si la bande n'est pas formee",
         { S <- rbind(c(0, 1), c(-2, 1), c(0, 3), c(0, 0))
           identical(ENB$env_taux_hors_echantillon(S, list(k = 1L, sim_bas = c(-1, 0), sim_haut = c(1, 2))), 0.5) &&
             identical(ENB$env_taux_hors_echantillon(S, list(k = NA_integer_)), NA_real_) })

## --- Estimateur ---------------------------------------------------------------
H_nb <- matrix(FALSE, 1000L, 10L)
H_nb[1:100, ] <- TRUE
verifier("env_estimer() : 100 courbes sur 1 000 hors des dix bandes : taux 0,1, erreur racine(var / 1 000)",
         proche(ENB$env_estimer(H_nb)[c("taux", "err")], c(0.1, sqrt(stats::var(rep(1:0, c(100, 900))) / 1000)), rel = 1e-12))
verifier("env_estimer() : erreur composee des deux aleas et Student a G - 1 degres de liberte (difference appariee)",
         { D <- rbind(c(1, 0, 0), c(0, -1, 0), c(1, 1, 0), c(0, 0, 0))
           se <- sqrt(stats::var(c(0.5, 0, 0)) / 3 + stats::var(c(1 / 3, -1 / 3, 2 / 3, 0)) / 4)
           proche(ENB$env_estimer(D), c(1 / 6, se, 1 / 6 - stats::qt(0.975, 2) * se, 1 / 6 + stats::qt(0.975, 2) * se, 0, 0.5),
                  rel = 1e-12, abs = 1e-12) })
verifier("env_estimer() refuse une matrice vide ou d'une seule graine",
         leve_erreur(ENB$env_estimer(H_nb[0L, ])) && leve_erreur(ENB$env_estimer(H_nb[, 1L, drop = FALSE])))
classes_nb <- function(bas, haut) c(bas = bas, haut = haut)
verifier("Classes K1 (au niveau, non tranche, hors niveau des deux cotes) et K2",
         identical(c(ENB$env_classer_niveau(classes_nb(.086, .102)), ENB$env_classer_niveau(classes_nb(.07, .09)),
                     ENB$env_classer_niveau(classes_nb(.05, .07)), ENB$env_classer_niveau(classes_nb(.16, .19)),
                     ENB$env_classer_ecart(classes_nb(-.02, -.01)), ENB$env_classer_ecart(classes_nb(-.01, .01)),
                     ENB$env_classer_ecart(classes_nb(.01, .02))),
                   c("au niveau", "non tranche", "hors niveau", "hors niveau", "sort moins souvent", "ecart non etabli",
                     "sort plus souvent")))

verifier("Marge de K1 figee a [0,08 ; 0,12] ; un intervalle qui depasse 0,12 ou passe sous 0,08 de peu n'est pas au niveau",
         identical(ENB$ENV_MARGE_NIVEAU, c(0.08, 0.12)) &&
           identical(c(ENB$env_classer_niveau(classes_nb(0.09, 0.121)), ENB$env_classer_niveau(classes_nb(0.079, 0.11)),
                       ENB$env_classer_niveau(classes_nb(0.08, 0.12))),
                     c("non tranche", "non tranche", "au niveau")))

## --- Indicatrices Q1 a Q7 ----------------------------------------------------
# Une dimension : bande conditionnelle [0, 2], inconditionnelle [1, 3].
bande_nb <- function(bas, haut) list(bandes = data.frame(bas = bas + 0.5, haut = haut - 0.5, sim_bas = bas, sim_haut = haut))
IND_nb <- ENB$nb_indicatrices(Lc = matrix(c(-1, 0.5, 1.5, 2.5, 4), 5L), Lu = matrix(c(-1, 0.5, 2.5, 4), 4L),
                              interieur = c(TRUE, TRUE, FALSE, FALSE),
                              bandes = rep(list(list(cond = bande_nb(0, 2), incond = bande_nb(1, 3))), 2L))
verifier("nb_indicatrices() : Q1 a Q7 sur des courbes fabriquees",
         identical(unname(colSums(IND_nb$cond_int)), c(3, 3)) && identical(unname(colSums(IND_nb$incond_int)), c(3, 3)) &&
           identical(unname(IND_nb$diff[, 1L]), c(0L, 1L, 0L, -1L, 0L)) &&
           identical(which(IND_nb$cond_seule[, 1L]), 4L) && identical(which(IND_nb$incond_seule[, 1L]), 2L) &&
           identical(which(IND_nb$des_deux[, 1L]), c(1L, 5L)) && identical(which(IND_nb$une_ou_autre[, 1L]), c(1L, 2L, 4L, 5L)) &&
           identical(which(IND_nb$incond_tous[, 1L]), c(1L, 2L, 4L)) && identical(nrow(IND_nb$incond_bord), 2L) &&
           identical(which(IND_nb$incond_bord[, 1L]), 2L) && identical(which(IND_nb$ponct_cond_int[, 1L]), c(1L, 4L, 5L)) &&
           identical(which(IND_nb$cond_tous[, 1L]), c(1L, 3L, 4L)))
verifier("nb_indicatrices() refuse un regime de longueur differente des courbes",
         leve_erreur(ENB$nb_indicatrices(matrix(0:1, 2L), matrix(0:1, 2L), TRUE,
                                         list(list(cond = bande_nb(0, 2), incond = bande_nb(1, 3))))))

## --- Controles du script : cas conforme et cas negatifs ----------------------
GR_nb <- ENB$nb_graines(ENB$NB_GRAINE_BASE, 20L)
verifier("nb_graines() : 3 x 20 graines de bandes, 3 independantes, 2 x 1 000 de choix et de part interieure ; aux bases du protocole, toutes distinctes, flux compris",
         identical(dim(GR_nb$bandes), c(3L, 20L)) && GR_nb$bandes[1L, 1L] == 667001001 && GR_nb$bandes[3L, 20L] == 667003020 &&
           identical(GR_nb$independant, ENB$NB_GRAINE_BASE + 900000 + 1:3) && identical(dim(GR_nb$choix), c(2L, 1000L)) &&
           identical(dim(GR_nb$part), c(2L, 1000L)) && GR_nb$part[1L, 1L] == 667802001 && GR_nb$part[2L, 1000L] == 667804000 &&
           GR_nb$choix[1L, 1L] == 667502001 && GR_nb$choix[2L, 1000L] == 667504000 &&
           !length(ENB$nb_ecarts_graines(GR_nb)))
verifier("Controle (5), negatif : graine en double",
         { g <- GR_nb; g$independant[2L] <- g$bandes[2L, 3L]
           any(grepl(sprintf("graine %.0f employee deux fois", g$bandes[2L, 3L]), ENB$nb_ecarts_graines(g), fixed = TRUE)) })
verifier("Controle (5), negatif : graine de choix egale au flux complementaire d'une graine de bande",
         { g <- GR_nb; g$choix[1L, 1L] <- usp_graine_flux_regime(g$bandes[1L, 1L])
           length(ENB$nb_ecarts_graines(g)) == 1L })
verifier("Controle (5), negatif : graine de part egale a une graine de choix",
         { g <- GR_nb; g$part[2L, 5L] <- g$choix[1L, 7L]
           identical(ENB$nb_ecarts_graines(g), sprintf("graine %.0f employee deux fois", g$choix[1L, 7L])) })
verifier("Controle (5) : aucune graine, ecart signale (pas de comparaison vide)",
         length(ENB$nb_ecarts_graines(list(bandes = numeric(0), independant = numeric(0), choix = numeric(0), part = numeric(0)))) == 1L)
verifier("nb_lignes_communes() : 0 entre echantillons distincts, lignes communes comptees au bit pres, comparaison vide refusee",
         { A <- Z_nb[1:50, ]; B <- Z_nb[51:100, ]
           ENB$nb_lignes_communes(A, B) == 0 && ENB$nb_lignes_communes(A, rbind(B, A[c(3L, 7L), ])) == 2 &&
             ENB$nb_lignes_communes(A, B + 1e-12) == 0 &&
             leve_erreur(ENB$nb_lignes_communes(A[0L, ], B)) && leve_erreur(ENB$nb_lignes_communes(A, B * NA)) })

MD5_nb <- c("R/engine.R" = "aa", script = "bb")
verifier("Controle (1) : md5 egaux, aucun ecart ; md5 altere, absent ou liste vide signales",
         !length(ENB$nb_ecarts_md5(MD5_nb, MD5_nb)) &&
           identical(ENB$nb_ecarts_md5(MD5_nb, replace(MD5_nb, 2L, "cc")), "script : md5 bb au debut, cc a la fin") &&
           length(ENB$nb_ecarts_md5(MD5_nb, replace(MD5_nb, 1L, NA_character_))) == 1L &&
           length(ENB$nb_ecarts_md5(MD5_nb, MD5_nb[1L])) == 1L &&
           length(ENB$nb_ecarts_md5(character(0), character(0))) == 1L)

# Controle (2) : bootstrap recalcule a la graine de la reference (B = 999).
C2_nb <- local({
  fit <- usp_ajuster(j2_nb$xt, j2_nb$yt)
  b <- usp_bootstrap(fit, B = 999, seed = 20260831)
  OT_NB$comparer_objets(er_nb, engine_enveloppes_regime(b, x_nb, bq_nb$theorique))
})
verifier("Controle (2) : enveloppes recalculees conformes a la reference premium_interieur, comparaison non vide",
         C2_nb$n_feuilles > 0L && !length(ENB$nb_ecarts_reference(C2_nb)))
verifier("Controle (2), negatif : une borne de la reference deplacee de 1e-3, et comparaison de zero feuille",
         { faux <- er_nb; faux$qq$bandes$sim_haut[1L] <- faux$qq$bandes$sim_haut[1L] + 1e-3
           length(ENB$nb_ecarts_reference(OT_NB$comparer_objets(faux, er_nb))) == 1L &&
             length(ENB$nb_ecarts_reference(OT_NB$comparer_objets(list(), list()))) == 1L })

verifier("Controle (3) : bilan ; bande non conforme ou NA signalee, nombre de bandes faux ou nul signale",
         { c3 <- c(a = TRUE, b = TRUE)
           !length(ENB$nb_ecarts_417(c3, 2L)) && grepl("^b :", ENB$nb_ecarts_417(c(a = TRUE, b = FALSE), 2L)) &&
             length(ENB$nb_ecarts_417(c(a = NA, b = TRUE), 2L)) == 1L && length(ENB$nb_ecarts_417(c3, 4L)) == 1L &&
             length(ENB$nb_ecarts_417(logical(0), 0L)) == 1L })

CEL_nb <- data.frame(jeu = rep(c("J2", "S2"), each = 2L), g = rep(1:2, 2L), variante = "V3b", retenus = 999,
                     k_qq_cond = 7, k_qq_incond = 7, k_spread_cond = 8, k_spread_incond = 8)
IN_nb <- data.frame(jeu = c("J2", "S2"), variante = "V3b", n_int = 8000, n_tous = 8000, n_regime = 8000, n_bord = 6000)
eff_nb <- function(cel = CEL_nb, ind = IN_nb) ENB$nb_ecarts_effectifs(cel, ind, c("J2", "S2"), 2L, 500L, 4000L)
verifier("Controle (4) : effectifs suffisants, aucun ecart", !length(eff_nb()))
verifier("Controle (4), negatif : 499 tirages retenus, k* non defini, variante V1",
         { a <- CEL_nb; a$retenus[3L] <- 499; b <- CEL_nb; b$k_spread_cond[2L] <- NA; v <- CEL_nb; v$variante[1L] <- "V1"
           grepl("499 tirages retenus", eff_nb(a)) && grepl("jeu J2, g = 2", eff_nb(b)) && grepl("variante V1", eff_nb(v)) })
verifier("Controle (4), negatif : 3 999 courbes independantes, regimes manquants, moins de deux courbes au bord",
         { a <- IN_nb; a$n_int[2L] <- 3999; b <- IN_nb; b$n_regime[1L] <- 7999; d <- IN_nb; d$n_bord[1L] <- 1
           grepl("3999 courbes interieures", eff_nb(ind = a)) && length(eff_nb(ind = b)) == 1L && length(eff_nb(ind = d)) == 1L })
verifier("Controle (4), negatif : graine manquante, echantillon independant absent, table vide",
         length(eff_nb(cel = CEL_nb[-4L, ])) == 1L && length(eff_nb(ind = IN_nb[1L, ])) == 1L &&
           length(eff_nb(cel = CEL_nb[0L, ])) == 1L && length(eff_nb(ind = IN_nb[0L, ])) == 1L)

CL_nb <- stats::setNames(rep("hors niveau", 6L), paste("cellule", 1:6))
verifier("Controle (6) : six cellules hors niveau, aucun ecart ; une cellule non tranchee, cinq cellules ou aucune signalees",
         !length(ENB$nb_ecarts_negatif(CL_nb)) &&
           grepl("cellule 4 : Q7 non tranche", ENB$nb_ecarts_negatif(replace(CL_nb, 4L, "non tranche")), fixed = TRUE) &&
           length(ENB$nb_ecarts_negatif(CL_nb[-1L])) == 1L && length(ENB$nb_ecarts_negatif(CL_nb[0L])) == 1L)

## --- Jeu simule --------------------------------------------------------------
# Graines du test, etrangeres a la mesure.
# compter() factice : la condition (b) est acceptee partout, puis refusee pour
# le premier jeu a delta chapeau interieur, puis pour tous.
JS_nb <- ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:200, 667902001 + 1:200, compter = function(h, g) 120L)
verifier("nb_simuler_jeu(), condition (b) : 119 tirages interieurs sur 4 000 refuses, graine suivante essayee ; refus comptes ; graine de part appariee a l'essai",
         { vues <- numeric(0)
           J <- ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:200, 667902001 + 1:200,
                                   compter = function(h, g) { vues <<- c(vues, g); if (length(vues) == 1L) 119L else 120L })
           identical(c(ENB$NB_PART_TIRAGES, ENB$NB_PART_MIN), c(4000L, 120L)) &&
             J$essai > JS_nb$essai && identical(vues, 667902001 + c(JS_nb$essai, J$essai)) &&
             identical(J$refus, c(a = J$essai - 2L, b = 1L)) && identical(JS_nb$refus, c(a = JS_nb$essai - 1L, b = 0L)) })
verifier("nb_simuler_jeu() : erreur si la condition (b) refuse toutes les graines",
         leve_erreur(ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:5, 667902001 + 1:5, compter = function(h, g) 0L)))
verifier("nb_compter_interieurs() : deux appels identiques, compte entre 0 et n ; 0 a delta** toujours au bord (seuil du regime remplace)",
         { h <- usp_ajuster(j2_nb$xt, j2_nb$yt)
           n1 <- ENB$nb_compter_interieurs(h, 667902999, 100L)
           f <- ENB$nb_compter_interieurs
           environment(f) <- list2env(list(usp_regime = function(...) list(delta_au_bord = TRUE)), parent = environment(f))
           identical(n1, ENB$nb_compter_interieurs(h, 667902999, 100L)) && n1 > 0L && n1 < 100L &&
             f(h, 667902999, 100L) == 0L })
verifier("nb_mention_plafond() : cibles atteintes ; bootstrap et echantillon independant sous la cible nommes avec leurs effectifs",
         { ce <- data.frame(jeu = rep(c("J2", "S1"), each = 2L), retenus = c(999, 999, 999, 938))
           id <- data.frame(jeu = c("J2", "S1"), n_int = c(8000, 7900))
           m <- ENB$nb_mention_plafond(ce, id, 999L, 8000L)
           grepl("atteint par aucun bootstrap", ENB$nb_mention_plafond(ce[1:3, ], transform(id, n_int = 8000), 999L, 8000L), fixed = TRUE) &&
             grepl("jeu S1, 1 bootstrap(s) de bandes sur 2 (minimum 938 tirages retenus au lieu de 999)", m, fixed = TRUE) &&
             grepl("(7900 courbes int\u00e9rieures au lieu de 8000)", m, fixed = TRUE) && !grepl("J2", m, fixed = TRUE) })
verifier("nb_simuler_jeu() : premiere graine dont le delta chapeau est interieur, les precedentes au bord",
         { f <- usp_ajuster(j2_nb$xt, j2_nb$yt); f$delta <- ENB$NB_DELTA_SIMULE
           f$pi <- usp_noyau(f$delta, f$gamma, f$x, f$y, f$xbar)$pi
           au_bord <- vapply(seq_len(JS_nb$essai), function(e) {
             y <- engine_sous_graine(667901001 + e, usp_simuler(f))
             usp_regime(usp_ajuster(f$x, y)$delta, f$x)$delta_au_bord
           }, logical(1))
           identical(JS_nb$graine, 667901001 + JS_nb$essai) && !au_bord[JS_nb$essai] && all(au_bord[-JS_nb$essai]) })
verifier("nb_simuler_jeu() : erreur si aucune graine ne convient",
         leve_erreur(ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, numeric(0), numeric(0))))

## --- Refus d'usage du script, avant tout calcul -------------------------------
refus_nb <- function(args, motif) {
  o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(SCRIPT_NB), args), stdout = TRUE, stderr = TRUE))
  identical(attr(o, "status"), 1L) && any(grepl(motif, o, fixed = TRUE)) && !any(grepl("^## ", o))
}
verifier("Refus d'usage : --ecrire avec --essai", refus_nb(c("--essai", "--ecrire"), "--ecrire refuse : sortie d'essai"))
verifier("Refus d'usage : option inconnue, --processus sans valeur ou nul",
         refus_nb("--B", "option inconnue : --B") && refus_nb("--processus", "--processus : valeur manquante") &&
           refus_nb(c("--processus", "0"), "--processus : entier >= 1 attendu"))

## --- --ecrire : fichier partage non suivi par git ----------------------------
# Depot git temporaire qui porte le script, le moteur, les outils et les
# donnees, tous suivis sauf tests/outils_mesure_enveloppes.R, et sans
# docs/tableaux/ : le script s'arrete avant tout calcul dans tous les cas, et
# le message dit quelle garde a refuse.
if (nzchar(Sys.which("git"))) {
  local({
    d <- file.path(tempfile("nb667_"), "depot avec espace")
    for (s in c("R", "tests/donnees")) dir.create(file.path(d, s), recursive = TRUE)
    f <- c("R/engine.R", "R/charger_moteur.R", "tests/outils_tests.R", "tests/outils_mesure_dw.R",
           "tests/outils_mesure_enveloppes.R", "tests/niveau_bandes_regime_t8.R",
           file.path("tests/donnees", c("donnees_ln.csv", "triangle_mw.csv", "donnees_ln_interieur.csv",
                                        "triangle_mw_trapeze.csv")))
    copies <- file.copy(file.path(RACINE, f), file.path(d, f))
    git <- function(...) suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = FALSE, stderr = FALSE))
    init <- all(copies) && identical(git("init", "-q"), 0L) &&
      identical(git("add", "--", shQuote(setdiff(f, "tests/outils_mesure_enveloppes.R"))), 0L) &&
      identical(git("-c", "user.name=test", "-c", "user.email=test@example.invalid", "-c", "commit.gpgsign=false",
                    "commit", "-q", "-m", "init"), 0L)
    o <- local({
      ancien <- setwd(d)
      on.exit(setwd(ancien))
      suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("tests/niveau_bandes_regime_t8.R", "--ecrire"),
                               stdout = TRUE, stderr = TRUE))
    })
    verifier("--ecrire, tests/outils_mesure_enveloppes.R non suivi : refus (code 1) qui le nomme, avant tout calcul",
             init && identical(attr(o, "status"), 1L) &&
               any(grepl("tests/outils_mesure_enveloppes.R non suivi par git", o, fixed = TRUE)) &&
               !any(grepl("^## ", o)) && !dir.exists(file.path(d, "docs")))
  })
} else {
  cat("  [saute] --ecrire, fichier partage non suivi : git introuvable\n")
}

fin_fichier()
