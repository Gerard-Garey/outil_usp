###############################################################################
#  tests/unitaires/test_merz_wuthrich_trapeze.R  --  METHODE DU RISQUE DE
#  RESERVE No 2 SUR UN TRAPEZE I > J (issue #567)
#
#  Etape 3 de S6 : les fonctions de Merz-Wuthrich sont generalisees a I >= J
#  (convention (B), forme consolidee, specification d'actuary 2a,
#  docs/revues/20261120-s6-trapeze/actuary-2a-specification-567.md ; decisions
#  du mainteneur du 20/11/2026 : D1', Q-2a-1 (c), Q-2a-2, Q-2a-4, Q-2a-5).
#  Jusqu'a l'etape 6, C3, mw_valider_triangle() emettait MW-04 et
#  run_engine() refusait un trapeze : les blocs ecrits avant la levee
#  testent donc les trapezes par les fonctions internes (chemin P1 de la
#  specification, par. 9).
#    - C1 (par. 1.3) : MSEP et reserve egales, a 1e-12 relatif, aux valeurs
#      de CL_MSEPs (ChainLadder 0.2.21, implementation de M. Wuthrich, non
#      formule publiee) ; sigma2_(J-1) (regle et estimateur direct) egaux aux
#      valeurs de la transcription independante du script hors CI (entrees de
#      CL_MSEPs, non sorties) ; valeurs recalculees hors CI par
#      tests/unitaires/generer_valeurs_externes.R (section "Trapezes I > J")
#      et ecrites en dur ; et une transcription independante de la
#      convention (B) ecrite ici, sans le moteur ;
#    - geometrie : derniers cumuls bornes a la colonne J, reserve exactement
#      nulle et cumul ultime observe pour les annees i <= I-J ;
#    - critere (o) (par. 8, P6) : statistiques observees du 8 x 7 tire de
#      tests/donnees/triangle_mw.csv identiques au bit a celles du 8 x 8
#      (13 cles de MW_CATALOGUE_MC) ;
#    - option (c) : residus de la colonne J-1 reduits par l'estimateur direct ;
#      MSEP sur la valeur de la regle de minimum ;
#    - cas speciaux (s1) a (s8) du par. 9 ; chemins P5 (bootstrap) et P6
#      (mw_sensibilite_sigma2_dernier()) ;
#    - etape 6, C1 (consigne d'architect, par. 1.2 ; textes (t2) et (t3) de
#      T0) : colonnes sigma_residus et sigma_residus_direct de
#      plots_data$facteurs, feuille usage_sigma, mention M23 du detail M6
#      d'un trapeze (verifier_detail()), detail M6 d'un carre inchange,
#      mw_cellules_observees() ;
#    - etape 6, C3 (consigne d'architect, par. 1.4 ; texte (t1) de T0) :
#      levee de MW-04 (decision D2 (a') du mainteneur, ADR 0005 annote le
#      21/11/2026) ; run_engine() calcule un trapeze, avec l'avertissement de
#      geometrie (t1), une fois ; sigma_USP du 8 x 6 (cas reserve2_trapeze)
#      ecrit en dur ; I < J toujours refuse par MW-03 seul ;
#    - constats M-1 et m-1 de la revue finale (avis d'actuary
#      actuary-10-avis-m1-bootstrap-jm1.md, option (b), decision du
#      mainteneur du 22/11/2026), repris par la variante V2 de #612
#      (decision du mainteneur du 25/11/2026, PA-2 ; ADR 0005, annotation du
#      25/11/2026) : predicat .mw_simulation_sigma_direct() a deux conditions
#      (trapeze, colonne J-1 non degeneree ; cas (s2), variante J-2
#      degeneree, clause numerique de l'ancienne derogation, trapezes
#      ordinaires, temoins), bootstrap du cas (s2) et du 8 x 6 de
#      reserve2_trapeze (r = 1,458) sur l'estimateur direct, mentions M6 et
#      legendes usage_sigma par cas (.mw_cas_sigma_direct(), trois cas) ;
#    - #620, piste (b) (decision du mainteneur au point d'arret PA-2 d'A3,
#      26/11/2026 ; ADR 0005, annotation du 26/11/2026) : predicat
#      .mw_simulation_sigma_direct() reduit a "trapeze", colonne J-1
#      degeneree comprise (corps identique au prototype Vb de
#      docs/revues/20261125-a3-creneau/mesure-620/mesure_620.R) ; cas
#      "degenere" lu par .mw_colonne_degeneree() ; textes du cas "degenere"
#      reecrits ; non-regression sur (s1) : colonne J-1 degeneree dans chaque
#      replication, calcul observe et sigma_USP inchanges.
#    - #665 (CV-7 ; decision du mainteneur du 23/12/2026) : trapeze a colonne
#      J-1 degeneree compare au trapeze prive de sa derniere colonne, a
#      tirages alignes (douze statistiques au bit, Alpha au facteur pres,
#      p_mc et lignes de mw_tests()), avec cinq cas negatifs.
#    - #691 (CV-5 ; AR-2) : carre n x n compare au trapeze n x (n-1), a
#      tirages alignes (13 statistiques et p_mc au bit, lignes de mw_tests()),
#      hors MSEP et sigma_boot ; temoin negatif : 8 x 7 contre 8 x 6.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_merz_wuthrich_trapeze.R")

## --- Donnees -----------------------------------------------------------------
# Triangle 8 x 8 du cas reserve2 (tests/donnees/triangle_mw.csv, lu comme
# tests/outils_tests.R) et triangle de Taylor & Ashe (jeu GenIns de
# ChainLadder, celui de test_merz_wuthrich.R).
tz_carre <- local({
  df <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")])
  storage.mode(m) <- "double"
  unname(m)
})
tz_ta <- matrix(c(357848, 352118, 290507, 310608, 443160, 396132, 440832, 359480, 376686, 344014,
  1124788, 1236139, 1292306, 1418858, 1136350, 1333217, 1288463, 1421128, 1363294, NA,
  1735330, 2170033, 2218525, 2195047, 2128333, 2180715, 2419861, 2864498, NA, NA,
  2218270, 3353322, 3235179, 3757447, 2897821, 2985752, 3483130, NA, NA, NA,
  2745596, 3799067, 3985995, 4029929, 3402672, 3691712, NA, NA, NA, NA,
  3319994, 4120063, 4132918, 4381982, 3873311, NA, NA, NA, NA, NA,
  3466336, 4647867, 4628910, 4588268, NA, NA, NA, NA, NA, NA,
  3606286, 4914039, 4909315, NA, NA, NA, NA, NA, NA, NA,
  3833515, 5339085, NA, NA, NA, NA, NA, NA, NA, NA,
  3901463, NA, NA, NA, NA, NA, NA, NA, NA, NA), 10, 10)
# Trapezes : dernieres colonnes retirees (illustratifs, D(2)(d) n'y est pas
# juge), plus un 6 x 5 (I - J = 1, T = 6) : lignes 2 a 7 et colonnes 0 a 4
# du 8 x 8, dont la partie observee est exactement i + j <= 5.
tz_jeux <- list(
  "8x7" = tz_carre[, 1:7], "8x6" = tz_carre[, 1:6], "8x5" = tz_carre[, 1:5],
  "10x9" = tz_ta[, 1:9], "10x7" = tz_ta[, 1:7], "10x5" = tz_ta[, 1:5],
  "6x5" = local({
    m <- tz_carre[3:8, 1:5]
    m[row(m) + col(m) - 2L > 5L] <- NA
    m
  }))
tz_aj <- lapply(tz_jeux, mw_ajuster)

## --- Donnees du cas reserve2_trapeze (decision Q-F1 (a), etape 6, C3) --------
# tests/donnees/triangle_mw_trapeze.csv : colonnes i et j0 a j5 de
# triangle_mw.csv, texte des cellules repris a l'identique ; lu comme
# tests/outils_tests.R lit le cas (.tri_trapeze), il donne le 8 x 6 tz_jeux.
local({
  src <- readLines(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  trp <- readLines(file.path(RACINE, "tests", "donnees", "triangle_mw_trapeze.csv"))
  sept <- vapply(strsplit(src, ",", fixed = TRUE), function(x) {
    x <- c(x, rep("", 9L - length(x)))           # champs vides de fin rendus par strsplit()
    paste(x[1:7], collapse = ",")
  }, character(1))
  df <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw_trapeze.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"
  verifier("triangle_mw_trapeze.csv = sept premiers champs de chaque ligne de triangle_mw.csv (texte), 8 x 6 lu = tz_carre[, 1:6]",
           identical(trp, sept) && length(trp) == 9L &&
             identical(utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))[, 1:7], df) &&
             identical(unname(m), tz_jeux[["8x6"]]))
})

## --- C1 : valeurs de CL_MSEPs (ChainLadder 0.2.21), ecrites en dur ----------
# Colonnes : MSEP, reserve (sorties de CL_MSEPs), sigma2_(J-1) de la regle de
# minimum, sigma2_(J-1) estimateur direct (transcription independante du
# script hors CI, entrees de CL_MSEPs). Specification d'actuary 2a, par. 1.3 (tableau des
# valeurs mesurees par le prototype, egales a CL_MSEPs a 2,2e-16 pres) ;
# recalculees le 20/11/2026 par la section "Trapezes I > J" de
# generer_valeurs_externes.R (archive de md5 2a1fc0fcc593ec99529a40399274a088),
# memes 15 chiffres significatifs.
tz_c1 <- list(
  "8x7"  = c(19915.3947059509, 8490.81633282289, 0.0300913181729469, 0.189673662669698),
  "8x6"  = c(17334.2597283566, 7273.53169003966, 0.141927830391250, 0.0973247604368617),
  "8x5"  = c(15763.5410314709, 5885.87803675476, 0.684464137043688, 0.314778798976253),
  "10x9" = c(2764721031511.53, 17825075.6984623, 24.3674453780781, 1147.36596842866),
  "10x7" = c(2220973209004.33, 12983205.6743162, 12418.5249545645, 8185.77162000963),
  "10x5" = c(1405527865679.78, 8599219.11811852, 37736.8550479964, 15182.9026809764))
for (g in names(tz_c1)) local({
  a <- tz_aj[[g]]
  verifier(sprintf("C1 %s : MSEP et reserve = CL_MSEPs, sigma2_(J-1) regle et direct = transcription hors CI, a 1e-12", g),
           proche(c(mw_msep(a)$msep, a$reserve, a$sigma2[a$J], a$sigma2_Jm1_direct),
                  tz_c1[[g]], rel = 1e-12))
})

## --- Transcription independante de la convention (B), sans le moteur --------
# D(4)(c) et D(5)(d)(ii) en indices 0, sommes de la MSEP restreintes aux
# annees i, k = I-J+1..I, termes croises par le crochet de l'annee min(i, k)
# (forme consolidee) ; derniers cumuls C(i, min(I-i, J)). Ecrite a partir du
# texte, sans lire d'objet du moteur.
tz_transcrire <- function(tri) {
  I <- nrow(tri) - 1; J <- ncol(tri) - 1
  f <- s2 <- numeric(J)
  for (j in 0:(J - 1)) { r <- 0:(I - j - 1)
    f[j + 1] <- sum(tri[r + 1, j + 2]) / sum(tri[r + 1, j + 1]) }
  for (j in 0:(J - 2)) { r <- 0:(I - j - 1)
    s2[j + 1] <- sum(tri[r + 1, j + 1] * (tri[r + 1, j + 2] / tri[r + 1, j + 1] - f[j + 1])^2) /
      (I - j - 1) }
  s2[J] <- min(s2[J - 1], s2[J - 2], s2[J - 1]^2 / s2[J - 2])
  r <- 0:(I - J)
  s2d <- if (I > J) sum(tri[r + 1, J] * (tri[r + 1, J + 1] / tri[r + 1, J] - f[J])^2) / (I - J)
         else NA_real_
  Q <- s2 / f^2
  S  <- vapply(0:(J - 1), function(j) sum(tri[(0:(I - j - 1)) + 1, j + 1]), numeric(1))
  Sp <- vapply(0:(J - 1), function(j) sum(tri[(0:(I - j)) + 1, j + 1]), numeric(1))
  der <- vapply(0:I, function(i) tri[i + 1, min(I - i, J) + 1], numeric(1))
  ult <- vapply(0:I, function(i) {
    d <- min(I - i, J); v <- der[i + 1]
    if (d < J) for (j in d:(J - 1)) v <- v * f[j + 1]
    v }, numeric(1))
  ii <- (I - J + 1):I
  D <- vapply(ii, function(i) {
    k <- I - i; v <- Q[k + 1] / S[k + 1]
    if (k + 1 <= J - 1) for (j in (k + 1):(J - 1))
      v <- v + tri[I - j + 1, j + 1] / Sp[j + 1] * Q[j + 1] / S[j + 1]
    v }, numeric(1))
  t1 <- sum(vapply(ii, function(i) ult[i + 1]^2 * Q[I - i + 1] / der[i + 1], numeric(1)))
  t2 <- 0
  for (a in seq_along(ii)) for (b in seq_along(ii))
    t2 <- t2 + ult[ii[a] + 1] * ult[ii[b] + 1] * D[min(a, b)]
  list(f = f, s2 = s2, s2d = s2d, der = der, ult = ult, msep = t1 + t2,
       reserve = sum(ult - der))
}
for (g in names(tz_jeux)) local({
  a <- tz_aj[[g]]; t <- tz_transcrire(tz_jeux[[g]])
  verifier(sprintf("Transcription (B) %s : f, sigma2 (regle), estimateur direct a 1e-12", g),
           isTRUE(proche(a$f, t$f, rel = 1e-12)) && isTRUE(proche(a$sigma2, t$s2, rel = 1e-12)) &&
             isTRUE(proche(a$sigma2_Jm1_direct, t$s2d, rel = 1e-12)))
  verifier(sprintf("Transcription (B) %s : derniers cumuls, ultimes, reserve et MSEP a 1e-12", g),
           isTRUE(proche(a$dernier_observe, t$der, rel = 1e-12)) &&
             isTRUE(proche(a$ultime, t$ult, rel = 1e-12)) &&
             isTRUE(proche(a$reserve, t$reserve, rel = 1e-12)) &&
             isTRUE(proche(mw_msep(a)$msep, t$msep, rel = 1e-12)))
})
# Sur les carres, la meme transcription redonne mw_msep() : la restriction
# des sommes y est 1..I.
verifier("Transcription (B) sur les carres 8 x 8 et 10 x 10 = mw_msep() a 1e-12",
         isTRUE(proche(mw_msep(mw_ajuster(tz_carre))$msep, tz_transcrire(tz_carre)$msep, rel = 1e-12)) &&
           isTRUE(proche(mw_msep(mw_ajuster(tz_ta))$msep, tz_transcrire(tz_ta)$msep, rel = 1e-12)))

## --- Objet d'ajustement : champ de l'estimateur direct -----------------------
noms_carre <- c("I", "J", "tri", "f", "sigma2", "Q", "S", "Sp", "C_chapeau", "dernier_observe",
                "ultime", "reserve_par_annee", "reserve")
verifier("Carre : objet d'ajustement sans champ nouveau (noms et ordre historiques)",
         identical(names(mw_ajuster(tz_carre)), noms_carre) &&
           identical(names(mw_ajuster(tz_ta)), noms_carre))
verifier("Carre : variances des residus = aj$sigma2 (identical)",
         identical(.mw_sigma2_residus(mw_ajuster(tz_carre)), mw_ajuster(tz_carre)$sigma2))
verifier("Trapeze : champ sigma2_Jm1_direct ajoute en fin de liste, seul",
         all(vapply(tz_aj, function(a) identical(names(a), c(noms_carre, "sigma2_Jm1_direct")),
                    logical(1))))
verifier("Trapeze : variances des residus = aj$sigma2 sauf sigma2_(J-1) = estimateur direct",
         all(vapply(tz_aj, function(a) {
           s <- .mw_sigma2_residus(a)
           identical(s[-a$J], a$sigma2[-a$J]) && identical(s[a$J], a$sigma2_Jm1_direct)
         }, logical(1))))
# Troncature du 8 x 8 : f_j et sigma2_j (j <= J-2) sont les memes sommes ;
# l'estimateur direct de la colonne J-1 du trapeze est le sigma2_(J-1) de la
# premiere ligne de D(5)(d)(ii) du carre, meme expression : egalite au bit.
local({
  a8 <- mw_ajuster(tz_carre)
  for (g in c("8x7", "8x6", "8x5")) local({
    a <- tz_aj[[g]]; J <- a$J
    verifier(sprintf("Troncature %s du 8 x 8 : f, sigma2_j (j <= J-2) et estimateur direct identical", g),
             identical(a$f, a8$f[1:J]) && identical(a$sigma2[1:(J - 1)], a8$sigma2[1:(J - 1)]) &&
               identical(a$sigma2_Jm1_direct, a8$sigma2[J]))
  })
})

## --- Geometrie : annees i <= I-J et (s8) -------------------------------------
for (g in names(tz_jeux)) local({
  a <- tz_aj[[g]]; tri <- tz_jeux[[g]]; I <- a$I; J <- a$J; k <- seq_len(I - J)
  verifier(sprintf("%s : dernier cumul observe C(i, min(I-i, J))", g),
           identical(unname(a$dernier_observe),
                     vapply(0:I, function(i) tri[i + 1, min(I - i, J) + 1], numeric(1))))
  verifier(sprintf("%s (s8) : C^(i,J) = C(i,J), lignes non projetees et reserve identical(0) pour i <= I-J", g),
           identical(unname(a$ultime[k]), tri[k, J + 1]) &&
             identical(a$C_chapeau[k, , drop = FALSE], tri[k, , drop = FALSE]) &&
             identical(unname(a$reserve_par_annee[k]), rep(0, I - J)))
  verifier(sprintf("%s (s8) : contributions nulles pour i <= I-J, somme = terme de variance", g), {
    m <- mw_msep(a); ct <- mw_contributions(a, m)
    identical(ct$terme_variance[k], rep(0, I - J)) && identical(ct$reserve[k], rep(0, I - J)) &&
      isTRUE(proche(sum(ct$terme_variance), m$terme_variance, rel = 1e-12))
  })
})
verifier("(s8) mw_plots_data() sur 8 x 6 : contributions et reserves par annee nulles pour i <= I-J ; deux sigma de J-1 (#567, etape 6)", {
  a <- tz_aj[["8x6"]]; m <- mw_msep(a); rs <- mw_residus(a)
  pd <- mw_plots_data(a, rs, list(sigma_boot = numeric(0)), m, alpha = 0.10)
  identical(pd$contributions, mw_contributions(a, m)) &&
    identical(pd$reserve_par_annee$reserve[1:2], c(0, 0)) &&
    identical(pd$facteurs$sigma_regle_minimum, c(FALSE, FALSE, FALSE, FALSE, TRUE)) &&
    identical(pd$facteurs$sigma, sqrt(a$sigma2)) &&
    identical(pd$facteurs$sigma_residus_direct, c(FALSE, FALSE, FALSE, FALSE, TRUE)) &&
    identical(pd$facteurs$sigma_residus, sqrt(.mw_sigma2_residus(a)))
})

## --- Restitution des deux sigma de J-1 et mention M6 (etape 6, C1) ------------
# Forme (ii) de Q-A1 (consigne d'architect, par. 1.2, points 1 a 3 et 7 ;
# textes (t2) et (t3) de T0) : colonnes sigma_residus et sigma_residus_direct
# en fin de plots_data$facteurs, feuille usage_sigma en fin de liste, mention
# M23 en fin du detail M6 d'un trapeze, detail d'un carre inchange. Par les
# fonctions internes, bootstrap a B = 19 : le detail
# M6 ne lit pas le bootstrap.
tz_pd_tests <- function(a) {
  fg <- .mw_ensembles_figes(a); rs <- mw_residus(a)
  bt <- mw_bootstrap(a, B = 19, seed = 20260831, figes = fg)
  ts <- mw_tests(a, bt, 0.10, figes = fg)
  list(pd = mw_plots_data(a, rs, bt, mw_msep(a), alpha = 0.10), ts = ts,
       m6 = Filter(function(x) identical(x$test,
         "Extrapolation de sigma pour la derniere annee de developpement"), ts)[[1]])
}
NOMS_FACTEURS <- c("j", "f", "sigma", "sigma_regle_minimum", "sigma_residus", "sigma_residus_direct")
tz_5x5 <- tz_carre[4:8, 1:5]                      # partie observee exactement i + j <= 4
for (g in c("reserve2 8x8", "5x5", "GenIns 10x10")) local({
  a <- mw_ajuster(switch(g, "reserve2 8x8" = tz_carre, "5x5" = tz_5x5, "GenIns 10x10" = tz_ta))
  o <- tz_pd_tests(a); f <- o$pd$facteurs
  verifier(sprintf("Carre %s : sigma_residus identical a sigma, drapeau direct FALSE partout, colonnes en fin", g),
           identical(names(f), NOMS_FACTEURS) && identical(f$sigma_residus, f$sigma) &&
             is.logical(f$sigma_residus_direct) && !any(f$sigma_residus_direct) &&
             !anyNA(f$sigma_residus_direct))
  verifier(sprintf("Carre %s : usage_sigma = MW_USAGE_SIGMA, derniere feuille ; detail M6 sans mention M23", g),
           identical(o$pd$usage_sigma, MW_USAGE_SIGMA) &&
             identical(utils::tail(names(o$pd), 1), "usage_sigma") &&
             identical(names(MW_USAGE_SIGMA), c("sigma", "sigma_residus")) &&
             identical(o$m6$detail, .mw_detail_extrapolation(mw_extrapolation_sigma2(a))) &&
             !any(startsWith(mentions_presentes(o$m6$detail), "M23")) &&
             identical(o$m6$estim, a$sigma2[a$J]))
})
for (g in c("8x5", "8x6", "8x7")) local({
  a <- tz_aj[[g]]; J <- a$J
  o <- tz_pd_tests(a); f <- o$pd$facteurs
  verifier(sprintf("%s : sigma_residus[J] = sqrt(sigma2_Jm1_direct), sigma_residus[-J] = sigma[-J], sigma inchange, un seul drapeau TRUE en j = J-1", g),
           identical(names(f), NOMS_FACTEURS) &&
             identical(f$sigma_residus[J], sqrt(a$sigma2_Jm1_direct)) &&
             identical(f$sigma_residus[-J], f$sigma[-J]) && identical(f$sigma, sqrt(a$sigma2)) &&
             is.logical(f$sigma_residus_direct) && sum(f$sigma_residus_direct) == 1L &&
             identical(f$j[f$sigma_residus_direct], J - 1L) &&
             identical(o$pd$usage_sigma, MW_USAGE_SIGMA_SIMULATION) &&
             identical(utils::tail(names(o$pd), 1), "usage_sigma"))
  mention <- sprintf(FORMAT_MENTION_MW_SIGMA_DIRECT_SIMULATION, a$I - J + 1L,
                     format(a$sigma2_Jm1_direct, digits = 6, decimal.mark = "."), a$I - J)
  base <- .mw_detail_extrapolation(mw_extrapolation_sigma2(a))
  verifier(sprintf("%s : detail M6 = detail du carre puis mention M23_simulation (.engine_joindre), estim = valeur de la regle", g),
           identical(o$m6$detail, paste(base, mention)) &&
             identical(o$m6$detail, .engine_joindre(base, mention)) &&
             grepl(sprintf("porte %d facteurs", a$I - J + 1L), mention, fixed = TRUE) &&
             grepl(sprintf("a %d degre(s) de liberte", a$I - J), mention, fixed = TRUE) &&
             identical(o$m6$estim, a$sigma2[J]) &&
             identical(mentions_presentes(o$m6$detail), "M23_simulation") &&
             identical(texte_propre(o$m6$detail), base))
  verifier_detail(o$ts, sprintf("mw_tests() sur le trapeze %s (mention M23_simulation)", g))
})

## --- mw_cellules_observees() : partie observee i + j <= I ---------------------
verifier("mw_cellules_observees() : matrice logique de la dimension du triangle, = !is.na() des jeux (carres et trapezes)",
         all(vapply(c(tz_jeux, list(tz_carre, tz_ta, tz_5x5)), function(t) {
           m <- mw_cellules_observees(t)
           is.logical(m) && is.matrix(m) && identical(dim(m), dim(t)) && identical(m, !is.na(t))
         }, logical(1))))
verifier("mw_cellules_observees() : 8 x 6, 8, 7, 6, 5, 4, 3 cellules observees dans les colonnes j = 0 a 5",
         identical(colSums(mw_cellules_observees(tz_jeux[["8x6"]])), c(8, 7, 6, 5, 4, 3)))
verifier("mw_cellules_observees() : forme seule lue (valeurs NA ou renseignees sous la diagonale sans effet)", {
  t <- tz_jeux[["8x6"]]; t2 <- t; t2[8, 6] <- 1; t2[is.na(t2)] <- 7; t2[1, 1] <- NA
  identical(mw_cellules_observees(t), mw_cellules_observees(t2))
})

## --- Critere (o) : 8 x 7 et 8 x 8 ont les memes statistiques observees -------
# Specification 2a, par. 8, P6, (o) : sous l'option (c), la colonne J-1 = 5
# du 8 x 7 est la colonne 5 du 8 x 8 (deux facteurs, sigma2_5 direct), et la
# colonne 6 du 8 x 8 (un facteur, degeneree) n'a ni residu ni etiquette. La
# comparaison a tests/reference/reserve2.rds (meme egalite, mesuree a l'etape
# 3) n'est pas faite ici : la reference est produite par la CI et
# l'egalite au bit entre plateformes n'est pas garantie.
local({
  a8 <- mw_ajuster(tz_carre); a7 <- tz_aj[["8x7"]]
  obs <- function(a) as.list(.mc_evaluer(MW_CATALOGUE_MC,
    .mw_contexte_mc(a, .mw_ensembles_figes(a), new.env(parent = emptyenv()))))
  o8 <- obs(a8); o7 <- obs(a7)
  verifier("(o) 8 x 7 : statistiques observees des 13 cles identical a celles du 8 x 8",
           length(o8) == 13L && identical(o7, o8))
  verifier("(o) 8 x 7 : residus, influence et identifiabilite intra identical a ceux du 8 x 8",
           identical(mw_residus(a7), mw_residus(a8)) &&
             identical(mw_influence(a7), mw_influence(a8)) &&
             identical(mw_identifiabilite_intra(a7), mw_identifiabilite_intra(a8)))
  verifier("Ensembles figes : colonne J-1 dans degeneres pour le carre, pas pour le 8 x 7",
           identical(.mw_ensembles_figes(a8)$degeneres, 6L) &&
             identical(.mw_ensembles_figes(a7)$degeneres, integer(0)))
})

## --- Option (c) : residus de la colonne J-1 ----------------------------------
local({
  a <- tz_aj[["8x6"]]; J <- a$J; n <- a$I - J + 1          # n = 3 facteurs
  rs <- mw_residus(a); r <- rs[rs$j == J - 1, ]
  verifier("(c) 8 x 6 : n_(J-1) residus, reduits par l'estimateur direct, somme des carres = n - 1",
           nrow(r) == n && isTRUE(proche(r$sigma_j, rep(sqrt(a$sigma2_Jm1_direct), n), rel = 0)) &&
             isTRUE(proche(sum(r$residu^2), n - 1, rel = 1e-12)))
  inf <- mw_influence(a)
  verifier("(c) 8 x 6 : residu de mw_influence() de la colonne J-1 = celui de mw_residus()",
           identical(inf$residu[inf$j == J - 1], r$residu))
  verifier("(c) 8 x 6 : e_a de la colonne J-1 lu sur l'estimateur direct", {
    det <- mw_identifiabilite_intra(a)$detail
    C0 <- a$tri[1:n, J]; C1 <- a$tri[1:n, J + 1]
    D <- 0; for (u in 1:(n - 1)) for (v in (u + 1):n)
      D <- D + ((C0[u] - C0[v]) / sqrt(C0[u]) / sqrt(C0[v]))^2
    isTRUE(proche(det$e_a[det$j == J - 1],
                  sqrt(a$sigma2_Jm1_direct) * sqrt(sum(C0) / D) / mean(C1), rel = 1e-12))
  })
  # Le champ de l'estimateur direct n'entre ni dans la MSEP ni dans
  # .mw_simuler_triangle_etat(), qui lit aj$sigma2 tel que l'appelant le
  # passe : objets identiques sans lui. C'est mw_bootstrap() qui choisit
  # l'ecart-type simule de la colonne J-1 (variante V2 de #612, bloc M-1
  # ci-dessous).
  b <- a; b$sigma2_Jm1_direct <- NULL
  pool <- .mw_pool_residus(a)
  verifier("(c) MSEP et triangle simule identical sans le champ de l'estimateur direct",
           identical(mw_msep(a), mw_msep(b)) &&
             identical(engine_sous_graine(567L, .mw_simuler_triangle_etat(a, pool)),
                       engine_sous_graine(567L, .mw_simuler_triangle_etat(b, pool))))
  verifier("(c) vivier : n_(J-1) residus redresses de la colonne J-1, de valeur absolue <= sqrt(n - 1)",
           length(pool) == nrow(rs) &&
             all(abs(mw_residus_redresses(a, rs)[rs$j == J - 1]) <= sqrt(n - 1) + 1e-12))
})

## --- .mw_triangle_incomplet() : partie observee i + j <= I -----------------
local({
  ancien <- function(tb) anyNA(tb[upper.tri(tb, diag = TRUE)[, rev(seq_len(ncol(tb)))]])
  t8 <- tz_carre; t8b <- t8; t8b[3, 4] <- NA; t8c <- t8; t8c[8, 2] <- 5
  verifier("Triangle incomplet, carre : meme decision que l'ancien masque",
           identical(.mw_triangle_incomplet(t8), ancien(t8)) &&
             identical(.mw_triangle_incomplet(t8b), ancien(t8b)) &&
             !.mw_triangle_incomplet(t8) && .mw_triangle_incomplet(t8b) &&
             !.mw_triangle_incomplet(t8c))
  t7 <- tz_jeux[["8x7"]]; t7b <- t7; t7b[2, 7] <- NA        # (i, j) = (1, 6) : 1 + 6 <= 7
  verifier("Triangle incomplet, 8 x 7 : complet ; cellule (1, 6) manquante detectee (i + j <= I, j > I - J)",
           !.mw_triangle_incomplet(t7) && .mw_triangle_incomplet(t7b))
  a <- tz_aj[["8x7"]]
  s <- engine_sous_graine(20260831L, .mw_simuler_triangle_etat(a, .mw_pool_residus(a)))
  verifier("Triangle simule d'un 8 x 7 : complet selon les deux controles, partie non observee NA",
           isTRUE(s$complet) && !.mw_triangle_incomplet(s$tri) &&
             all(is.na(s$tri[row(s$tri) + col(s$tri) - 2L > 7L])) &&
             identical(dim(s$tri), dim(t7)))
})

## --- Cas speciaux (s1) a (s7) ------------------------------------------------
# (s1) Colonne J-1 degeneree : C(i,J) = 2 C(i,J-1) pour i <= I-J (facteurs
# exactement 2, f_(J-1) = 2 exactement) : estimateur direct nul, colonne
# J-1 dans l'ensemble des colonnes degenerees, aucun residu, colonne comptee
# comme exclue.
local({
  t <- tz_jeux[["8x6"]]; t[1:3, 6] <- 2 * t[1:3, 5]
  a <- mw_ajuster(t); J <- a$J; rs <- mw_residus(a); ex <- attr(rs, "colonnes_exclues")
  verifier("(s1) colonne J-1 degeneree : estimateur direct nul, colonne degeneree, sans residu",
           identical(a$sigma2_Jm1_direct, 0) && (J - 1L) %in% .mw_colonnes_degenerees(a) &&
             !any(rs$j == J - 1) && identical(ex$j, J - 1L) && identical(ex$n_facteurs, 3L) &&
             all(is.na(mw_influence(a)$residu[mw_influence(a)$j == J - 1])))
  verifier("(s1) regle de minimum inchangee (colonnes J-2, J-3 non degenerees) ; avertissement de colonne exclue",
           identical(a$sigma2[J], tz_aj[["8x6"]]$sigma2[J]) &&
             any(grepl("j = 4 (3 facteurs)", mw_valider_ajustement(a, mw_msep(a)$msep)$avertissements,
                       fixed = TRUE)))
})
# (s2) sigma2_(J-3) = 0 (colonne J-3 a facteurs exactement 2) : regle de
# minimum nulle, estimateur direct > 0, residus de la colonne J-1 gardes.
local({
  t <- tz_jeux[["8x6"]]; t[1:5, 4] <- 2 * t[1:5, 3]           # colonne j = 2 = J-3
  a <- mw_ajuster(t); J <- a$J; rs <- mw_residus(a)
  verifier("(s2) sigma2_(J-3) = 0 : regle de minimum nulle, estimateur direct > 0, residus de J-1 gardes",
           identical(a$sigma2[J - 2], 0) && identical(a$sigma2[J], 0) &&
             a$sigma2_Jm1_direct > 0 && sum(rs$j == J - 1) == 3L &&
             isTRUE(mw_extrapolation_sigma2(a)$degeneree_Jm3))
})
## --- Simulation de la colonne J-1 : variante V2 de #612 ------------------
# Constat M-1 de la revue finale de #567 (avis d'actuary
# docs/revues/20261120-s6-trapeze/actuary-10-avis-m1-bootstrap-jm1.md,
# option (b), derogation du 22/11/2026), absorbe par la variante V2 de #612
# (decision du mainteneur du 25/11/2026, PA-2, Q-PA2-1 et Q-PA2-2 (a) ;
# ADR 0005, annotation du 25/11/2026), etendue par #620 (piste (b),
# decision du mainteneur du 26/11/2026, PA-2-1 (b) ; ADR 0005, annotation
# du 26/11/2026) : .mw_simulation_sigma_direct() vrai si et seulement si le
# triangle est un trapeze (estimateur direct present), colonne J-1
# degeneree comprise, quelle que soit la valeur de la regle de minimum ;
# mw_bootstrap() tire alors la colonne J-1 avec l'estimateur direct ;
# calcul observe, MSEP et sigma_USP inchanges. Mentions M6 et legendes
# usage_sigma par cas (constat m-1, .mw_cas_sigma_direct(), trois cas, le
# cas "degenere" lu par .mw_colonne_degeneree()).
# tz_fixer() : facteurs de la colonne jc (0..J-1) poses a Fv (longueur
# I - jc), colonnes suivantes reconstruites avec les facteurs individuels
# d'origine de t0, partie non observee a NA.
tz_fixer <- function(t0, jc, Fv) {
  t <- t0; I <- nrow(t0) - 1L; J <- ncol(t0) - 1L
  idx <- seq_len(I - jc)
  t[idx, jc + 2] <- Fv * t[idx, jc + 1]
  if (jc + 2L <= J) for (j in (jc + 2L):J) {
    id <- which(!is.na(t0[, j + 1]))
    t[id, j + 1] <- t[id, j] * (t0[id, j + 1] / t0[id, j])
  }
  t[row(t) + col(t) - 2L > I] <- NA
  t
}
# Cas (s2) de l'audit : colonne J-3 = 2 a facteurs exactement 1,07 ;
# variante J-2 degeneree : colonne J-2 = 3 a facteurs exactement 1,03 ;
# ancienne clause numerique : colonne J-2 a facteurs 1,03 (1 + 1e-9 u),
# ecart relatif de l'ordre de 1e-9, non degeneree.
tz_m1 <- list(
  s2 = tz_fixer(tz_jeux[["8x6"]], 2L, rep(1.07, 5)),
  jm2 = tz_fixer(tz_jeux[["8x6"]], 3L, rep(1.03, 4)),
  num = tz_fixer(tz_jeux[["8x6"]], 3L, 1.03 * (1 + 1e-9 * c(1, -1, 0.5, -0.5))))
tz_m1_aj <- lapply(tz_m1, mw_ajuster)
verifier("V2 : MW_TOL_SIGMA_SIMULATION retiree du moteur (clause numerique absorbee)",
         !exists("MW_TOL_SIGMA_SIMULATION", envir = environment(run_engine), inherits = FALSE))
# Prototype Vb de #620 lu dans le script de mesure par parse(), sans
# l'executer : unique affectation de premier niveau
# "sim_direct_vb <- function(...) ..." du fichier. Il remplace, depuis
# #620, le corps F_V2 de tests/simulation_jm1_trapeze_t8.R (V2 de #612,
# predicat a deux conditions), que le moteur ne suit plus pour une colonne
# J-1 degeneree.
tz_f_vb <- local({
  ex <- parse(file.path(RACINE, "docs", "revues", "20261125-a3-creneau", "mesure-620",
                        "mesure_620.R"), keep.source = FALSE, encoding = "UTF-8")
  aff <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) &&
                  identical(e[[2]], as.name("sim_direct_vb")), as.list(ex))
  if (length(aff) == 1L && is.call(aff[[1]][[3]]) &&
      identical(aff[[1]][[3]][[1]], as.name("function"))) aff[[1]][[3]] else NULL
})
verifier("#620 : corps et arguments de .mw_simulation_sigma_direct() identiques a ceux du prototype Vb (sim_direct_vb), extrait par parse() du script de mesure (docs/revues/20261125-a3-creneau/mesure-620/mesure_620.R)",
         !is.null(tz_f_vb) &&
           identical(body(.mw_simulation_sigma_direct), tz_f_vb[[3]]) &&
           identical(names(formals(.mw_simulation_sigma_direct)), names(tz_f_vb[[2]])))
local({
  a <- tz_m1_aj$s2; J <- a$J; ex <- mw_extrapolation_sigma2(a)
  verifier("M-1 (s2) : regle nulle par la colonne J-3, colonne J-1 non degeneree, estimateur direct > 0, predicat vrai, cas \"simulation\"",
           isTRUE(ex$degeneree_Jm3) && !isTRUE(ex$degeneree_Jm2) && identical(a$sigma2[J], 0) &&
             !.mw_colonne_degeneree(a, J - 1L) && a$sigma2_Jm1_direct > 0 &&
             isTRUE(.mw_simulation_sigma_direct(a)) &&
             identical(.mw_cas_sigma_direct(a), "simulation"))
  a <- tz_m1_aj$jm2; ex <- mw_extrapolation_sigma2(a)
  verifier("M-1 variante J-2 degeneree : degeneree_Jm2, regle nulle, predicat vrai",
           isTRUE(ex$degeneree_Jm2) && !isTRUE(ex$degeneree_Jm3) && identical(a$sigma2[J], 0) &&
             isTRUE(.mw_simulation_sigma_direct(a)))
  a <- tz_m1_aj$num; ex <- mw_extrapolation_sigma2(a)
  verifier("M-1 ancienne clause numerique : colonne J-2 d'ecart relatif ~1e-9 non degeneree, regle > 0 negligeable devant l'estimateur direct, predicat toujours vrai",
           !isTRUE(ex$degeneree) && ex$ecart_relatif_Jm2 > 1e-10 && ex$ecart_relatif_Jm2 < 1e-8 &&
             a$sigma2[J] > 0 && a$sigma2[J] < 1e-20 * a$sigma2_Jm1_direct &&
             isTRUE(.mw_simulation_sigma_direct(a)))
})
# Le predicat ne lit plus la valeur de la regle : 8 x 6 ordinaire (cas
# reserve2_trapeze) dont sigma2_(J-1) est force a 0, a une valeur
# negligeable, a l'estimateur direct et a 100 fois celui-ci.
local({
  a <- tz_aj[["8x6"]]; J <- a$J
  v <- c(0, 1e-30, a$sigma2_Jm1_direct, 100 * a$sigma2_Jm1_direct, a$sigma2[J])
  verifier("V2 : predicat vrai et cas \"simulation\" pour toute valeur de la regle (0, 1e-30, estimateur direct, 100 fois celui-ci, valeur calculee)",
           all(vapply(v, function(x) { b <- a; b$sigma2[J] <- x
             isTRUE(.mw_simulation_sigma_direct(b)) && identical(.mw_cas_sigma_direct(b), "simulation")
           }, logical(1))))
})
verifier("V2 et #620 temoins : predicat faux sur les carres (8 x 8, 5 x 5, GenIns), vrai sur (s1) (colonne J-1 degeneree, #620) et sur les sept trapezes ordinaires ; trois cas seulement, (s1) en cas \"degenere\"",
         {
           t1 <- tz_jeux[["8x6"]]; t1[1:3, 6] <- 2 * t1[1:3, 5]
           l0 <- list(mw_ajuster(tz_carre), mw_ajuster(tz_5x5), mw_ajuster(tz_ta))
           a1 <- mw_ajuster(t1)
           all(vapply(l0, function(a) identical(.mw_simulation_sigma_direct(a), FALSE), logical(1))) &&
             identical(.mw_simulation_sigma_direct(a1), TRUE) &&
             all(vapply(tz_aj, function(a) identical(.mw_simulation_sigma_direct(a), TRUE), logical(1))) &&
             identical(unname(vapply(c(l0, list(a1), tz_aj), .mw_cas_sigma_direct, character(1))),
                       c("carre", "carre", "carre", "degenere", rep("simulation", length(tz_aj))))
         })
# Cas reserve2_trapeze (8 x 6, tests/donnees/triangle_mw_trapeze.csv = 8 x 8
# prive de ses colonnes 6 et 7) : regle de minimum grande devant
# l'estimateur direct (r = sigma2_regle / sigma2_direct = 1,458, mesure du
# 25/11/2026). Le predicat de la derogation M-1 (b) (V0 : trapeze, colonne
# J-1 non degeneree, regle nulle par degenerescence ou sigma_(J-1) <=
# 1e-10 f_(J-1) racine(min C(i,J-1))), recopie ici, etait faux : V0
# simulait la colonne J-1 avec la regle. V2 la simule avec l'estimateur
# direct : bootstrap identical a celui de aj dont sigma2_(J-1) est remplace
# par l'estimateur direct, et distinct de celui que donne le seam force a
# FALSE (simulation sur la regle, comportement de V0 sur ce triangle),
# substitue dans environment(run_engine) (ADR 0016) puis restaure.
local({
  a <- tz_aj[["8x6"]]; J <- a$J; fg <- .mw_ensembles_figes(a); B <- 99L
  r <- a$sigma2[J] / a$sigma2_Jm1_direct
  v0 <- !is.null(a[["sigma2_Jm1_direct"]]) && !.mw_colonne_degeneree(a, J - 1L) &&
    (isTRUE(mw_extrapolation_sigma2(a)$degeneree) ||
       isTRUE(sqrt(a$sigma2[J]) <= 1e-10 * a$f[J] * sqrt(min(a$tri[seq_len(a$I - J + 1), J]))))
  verifier("V2 reserve2_trapeze : r = 1,458 (regle grande devant l'estimateur direct), predicat de V0 faux, predicat de V2 vrai",
           abs(r - 1.458) < 5e-4 && identical(v0, FALSE) && isTRUE(.mw_simulation_sigma_direct(a)))
  bt <- mw_bootstrap(a, B = B, seed = 20260831, figes = fg)
  aB <- a; aB$sigma2[J] <- a$sigma2_Jm1_direct
  btB <- mw_bootstrap(aB, B = B, seed = 20260831, figes = fg)
  e <- environment(run_engine)
  orig <- get(".mw_simulation_sigma_direct", envir = e, inherits = FALSE)
  assign(".mw_simulation_sigma_direct", function(aj) FALSE, envir = e)
  bt0 <- tryCatch(mw_bootstrap(a, B = B, seed = 20260831, figes = fg),
                  finally = assign(".mw_simulation_sigma_direct", orig, envir = e))
  verifier("V2 reserve2_trapeze mw_bootstrap(B = 99) : identical a celui de aj dont sigma2_(J-1) est l'estimateur direct (objet entier)",
           identical(bt, btB))
  verifier("V2 reserve2_trapeze : distinct du bootstrap sur la regle (seam force a FALSE) par sigma_boot et par les replications de PenteIntra et d'Alpha ; statistiques observees identiques ; seam restaure",
           !identical(bt$sigma_boot, bt0$sigma_boot) &&
             !identical(bt$stats_boot[, "PenteIntra"], bt0$stats_boot[, "PenteIntra"]) &&
             !identical(bt$stats_boot[, "Alpha"], bt0$stats_boot[, "Alpha"]) &&
             identical(bt$stats_obs, bt0$stats_obs) &&
             identical(get(".mw_simulation_sigma_direct", envir = e, inherits = FALSE), orig))
})
# Bootstrap du cas (s2), B = 99 : boucle de mw_bootstrap() reproduite
# (memes appels, meme graine), avec la copie de simulation et, en temoin,
# avec aj lui-meme (comportement anterieur au correctif).
local({
  a <- tz_m1_aj$s2; J <- a$J; fg <- .mw_ensembles_figes(a); B <- 99L
  bt <- mw_bootstrap(a, B = B, seed = 20260831, figes = fg)
  verifier("M-1 (s2) mw_bootstrap(B = 99) : B effectif = B sur les 13 cles, p_mc d'Origine finie, aucun motif",
           length(bt$B_effectif) == 13L && all(unlist(bt$B_effectif) == B) &&
             is.finite(bt$p_mc[["Origine"]]) && all(is.na(unlist(bt$motif_mc))))
  verifier("M-1 (s2) : statistiques observees = celles du contexte observe de aj (calcul observe inchange)",
           identical(bt$stats_obs, as.list(.mc_evaluer(MW_CATALOGUE_MC,
             .mw_contexte_mc(a, fg, new.env(parent = emptyenv()))))))
  aB <- a; aB$sigma2[J] <- a$sigma2_Jm1_direct
  btB <- mw_bootstrap(aB, B = B, seed = 20260831, figes = fg)
  verifier("M-1 (s2) : bootstrap identical a celui de aj dont sigma2_(J-1) est remplace par l'estimateur direct (p_mc, stats_boot, objet entier)",
           identical(bt$p_mc, btB$p_mc) && identical(bt$stats_boot, btB$stats_boot) && identical(bt, btB))
  boucle <- function(a_tirage) engine_sous_graine(20260831, {
    combn <- new.env(parent = emptyenv())
    pool <- .mw_pool_residus(a, fg$degeneres)
    n_max <- FACTEUR_B_MAX_MW * (B + 1); n <- 0
    sim <- matrix(NA_real_, B, length(bt$stats_obs), dimnames = list(NULL, names(bt$stats_obs)))
    deg <- logical(B); nres <- integer(B)
    for (b in seq_len(B)) {
      tir <- .mw_tirer_triangle_valide(a_tirage, pool, n_max - n); n <- n + tir$n
      ab <- mw_ajuster(tir$tri)
      sim[b, ] <- .mw_stats(ab, fg, replique = TRUE, combn = combn)[colnames(sim)]
      deg[b] <- .mw_colonne_degeneree(ab, J - 1L)
      nres[b] <- sum(mw_residus(ab, fg$degeneres)$j == J - 1L)
    }
    list(sim = sim, deg = deg, nres = nres)
  })
  apres <- boucle(aB)
  verifier("M-1 (s2) boucle reproduite : replications identical a bt$stats_boot ; aucune replication a colonne J-1 degeneree ou sans ses 3 residus",
           identical(apres$sim, bt$stats_boot) && !any(apres$deg) && all(apres$nres == 3L))
  avant <- boucle(a)
  verifier("M-1 (s2) temoin, tirage sur la regle nulle (avant le correctif) : colonne J-1 degeneree dans chaque replication",
           all(avant$deg))
})
# run_engine() sur (s2) : Origine a une p-value ; mention M6 et legendes du
# cas "simulation" ; (s1) : mention et legendes du cas "degenere".
local({
  r <- run_engine(methode = "reserve2", triangle = tz_m1$s2, segment = 1, annexe = "II",
                  date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831)
  o <- Filter(function(x) identical(x$test, "Nullite de l'ordonnee a l'origine, colonne par colonne"),
              r$tests)[[1]]
  m6 <- Filter(function(x) identical(x$test,
    "Extrapolation de sigma pour la derniere annee de developpement"), r$tests)[[1]]
  a <- r$ajustement; J <- a$J
  base <- .mw_detail_extrapolation(mw_extrapolation_sigma2(a))
  mention <- sprintf(FORMAT_MENTION_MW_SIGMA_DIRECT_SIMULATION, a$I - J + 1L,
                     format(a$sigma2_Jm1_direct, digits = 6, decimal.mark = "."), a$I - J)
  verifier("M-1 (s2) run_engine(B = 99) : ok, ligne Origine a p Monte-Carlo retenue (B effectif = B)",
           identical(r$ok, TRUE) && is.finite(o$p_mc) && identical(o$p_retenue, o$p_mc) &&
             identical(r$bootstrap$B_effectif[["Origine"]], 99))
  verifier("m-1 (s2) : detail M6 = detail de la regle puis mention du cas \"simulation\" (M23_simulation seule), estim = valeur de la regle ; usage_sigma = MW_USAGE_SIGMA_SIMULATION",
           identical(m6$detail, .engine_joindre(base, mention)) &&
             identical(mentions_presentes(m6$detail), "M23_simulation") &&
             identical(texte_propre(m6$detail), base) && identical(m6$estim, a$sigma2[J]) &&
             identical(r$plots_data$usage_sigma, MW_USAGE_SIGMA_SIMULATION) &&
             identical(utils::tail(names(r$plots_data), 1), "usage_sigma"))
  verifier_detail(r, "run_engine() sur (s2) (mention M23_simulation)")
})
local({
  t1 <- tz_jeux[["8x6"]]; t1[1:3, 6] <- 2 * t1[1:3, 5]
  a <- mw_ajuster(t1); J <- a$J; o <- tz_pd_tests(a)
  base <- .mw_detail_extrapolation(mw_extrapolation_sigma2(a))
  mention <- sprintf(FORMAT_MENTION_MW_SIGMA_DIRECT_DEGENERE, a$I - J + 1L,
                     format(a$sigma2_Jm1_direct, digits = 6, decimal.mark = "."), a$I - J)
  verifier("m-1 (s1) : detail M6 = detail de la regle puis mention du cas \"degenere\" (M23_degenere seule) ; usage_sigma = MW_USAGE_SIGMA_DEGENERE",
           identical(o$m6$detail, .engine_joindre(base, mention)) &&
             identical(mentions_presentes(o$m6$detail), "M23_degenere") &&
             identical(texte_propre(o$m6$detail), base) &&
             identical(o$pd$usage_sigma, MW_USAGE_SIGMA_DEGENERE))
  verifier_detail(o$ts, "mw_tests() sur (s1) (mention M23_degenere)")
})
# #620, piste (b) (ADR 0005, annotation du 26/11/2026) : non-regression sur
# (s1) (8 x 6, colonne J-1 = 4 degeneree, 3 facteurs exactement 2,
# estimateur direct nul, regle de minimum > 0). mw_bootstrap() tire la
# colonne J-1 avec l'estimateur direct : bootstrap identical a celui de aj
# dont sigma2_(J-1) est remplace par l'estimateur direct ; boucle de
# mw_bootstrap() reproduite (memes appels, meme graine) : colonne J-1
# degeneree dans chaque replication. Temoin, comportement anterieur a #620 :
# seam remplace par le predicat a deux conditions de la variante V2 de #612
# (colonne J-1 degeneree simulee avec la regle), substitue dans
# environment(run_engine) (ADR 0016) puis restaure. sigma_USP, statistiques
# observees, ligne M6 et legendes usage_sigma ne dependent pas du seam (cas
# "degenere" lu par .mw_colonne_degeneree()) ; sigma_boot et replications
# d'Alpha en dependent ; les douze autres colonnes de stats_boot sont
# identiques sur ce triangle (constat, aucun triangle retire).
local({
  t1 <- tz_jeux[["8x6"]]; t1[1:3, 6] <- 2 * t1[1:3, 5]
  a <- mw_ajuster(t1); J <- a$J; fg <- .mw_ensembles_figes(a); B <- 99L
  bt <- mw_bootstrap(a, B = B, seed = 20260831, figes = fg)
  aB <- a; aB$sigma2[J] <- a$sigma2_Jm1_direct
  verifier("#620 (s1) mw_bootstrap(B = 99) : identical a celui de aj dont sigma2_(J-1) est l'estimateur direct (nul, regle > 0)",
           identical(a$sigma2_Jm1_direct, 0) && a$sigma2[J] > 0 &&
             identical(bt, mw_bootstrap(aB, B = B, seed = 20260831, figes = fg)))
  deg <- engine_sous_graine(20260831, {
    combn <- new.env(parent = emptyenv())
    pool <- .mw_pool_residus(a, fg$degeneres)
    n_max <- FACTEUR_B_MAX_MW * (B + 1); n <- 0
    sim <- matrix(NA_real_, B, length(bt$stats_obs), dimnames = list(NULL, names(bt$stats_obs)))
    d <- logical(B)
    for (b in seq_len(B)) {
      tir <- .mw_tirer_triangle_valide(aB, pool, n_max - n); n <- n + tir$n
      ab <- mw_ajuster(tir$tri)
      sim[b, ] <- .mw_stats(ab, fg, replique = TRUE, combn = combn)[colnames(sim)]
      d[b] <- .mw_colonne_degeneree(ab, J - 1L)
    }
    list(sim = sim, d = d)
  })
  verifier("#620 (s1) boucle reproduite : replications identical a bt$stats_boot ; colonne J-1 degeneree dans chaque replication",
           identical(deg$sim, bt$stats_boot) && all(deg$d))
  e <- environment(run_engine)
  orig <- get(".mw_simulation_sigma_direct", envir = e, inherits = FALSE)
  pred_v2 <- function(aj)
    !is.null(aj[["sigma2_Jm1_direct"]]) && !.mw_colonne_degeneree(aj, aj$J - 1L)
  environment(pred_v2) <- e
  appel <- function() run_engine(methode = "reserve2", triangle = t1, segment = 1, annexe = "II",
                                 date_reference = DATE_REFERENCE_TESTS, B = B, seed = 20260831)
  r <- appel()
  assign(".mw_simulation_sigma_direct", pred_v2, envir = e)
  r0 <- tryCatch(appel(), finally = assign(".mw_simulation_sigma_direct", orig, envir = e))
  m6 <- function(x) Filter(function(l) identical(l$test,
    "Extrapolation de sigma pour la derniere annee de developpement"), x$tests)[[1]]
  autres <- setdiff(colnames(r$bootstrap$stats_boot), "Alpha")
  verifier("#620 (s1) run_engine(B = 99) : ok ; sigma_USP, statistiques observees, ligne M6 (mention M23_degenere) et usage_sigma (MW_USAGE_SIGMA_DEGENERE) identiques sous le predicat de V2 (temoin) ; seam restaure",
           identical(r$ok, TRUE) && identical(r0$ok, TRUE) &&
             identical(r$parametre_final$sigma_usp, r0$parametre_final$sigma_usp) &&
             identical(r$bootstrap$stats_obs, r0$bootstrap$stats_obs) &&
             identical(m6(r), m6(r0)) &&
             identical(mentions_presentes(m6(r)$detail), "M23_degenere") &&
             identical(r$plots_data$usage_sigma, MW_USAGE_SIGMA_DEGENERE) &&
             identical(r0$plots_data$usage_sigma, MW_USAGE_SIGMA_DEGENERE) &&
             identical(get(".mw_simulation_sigma_direct", envir = e, inherits = FALSE), orig))
  verifier("#620 (s1) : sigma_boot et replications d'Alpha distincts du temoin (colonne J-1 simulee avec la regle) ; douze autres colonnes de stats_boot identiques",
           !identical(r$bootstrap$sigma_boot, r0$bootstrap$sigma_boot) &&
             !identical(r$bootstrap$stats_boot[, "Alpha"], r0$bootstrap$stats_boot[, "Alpha"]) &&
             length(autres) == 12L &&
             identical(r$bootstrap$stats_boot[, autres], r0$bootstrap$stats_boot[, autres]))
})

## --- #665 : colonne J-1 degeneree, reduction au trapeze sans elle ------------
# CV-7 (docs/revues/20261225-b5-document-et-mesures/
# actuary-1-specification-mesures.md, par. 1) : un trapeze I > J dont la
# colonne J-1 est degeneree rend la meme batterie de tests que le meme trapeze
# prive de sa derniere colonne. Les deux bootstraps du moteur sont lances avec
# la meme graine ; .mw_simuler_triangle_etat() du trapeze prive, substituee
# dans environment(run_engine) (ADR 0016) puis restauree, consomme apres
# chaque triangle complet le sample() de la colonne retiree, seul tirage qui
# distingue les deux flux (tirages alignes). Attendu : douze statistiques
# (toutes sauf Alpha) identical() a l'observe et dans chaque replication ;
# Alpha au facteur somme' n_j / somme n_j pres (colonnes n_j >= 3 ; somme'
# sans J-1) ; treize p_mc identical().
# tol (Alpha, relative) : mw_famille_alpha() est la moyenne, ponderee par n_j,
# d'amplitudes par colonne ; l'ecart au facteur est donc la contribution de la
# colonne J-1 rapportee a celle des autres. Colonne degeneree exactement ou a
# l'arrondi machine pres : arrondi, 3,8e-13 au plus mesure sur les triangles
# ci-dessous, tol = 1e-11. A la tolerance 1e-12 du predicat : de l'ordre de
# cette tolerance rapportee aux autres amplitudes, 5e-11 au plus mesure sur ces
# triangles, tol = 1e-8. Pas de borne relative generale : l'ecart croit quand les
# autres colonnes sont peu dispersees ; la p_mc d'Alpha est la meme tant
# qu'aucune replication n'est a cet ecart de l'observee.

# Execute expr (evaluee apres la substitution) avec la fonction nom du moteur
# remplacee par f, qui lit l'originale sous le nom orig et garde les variables
# du lieu ou elle est ecrite ; restauration par on.exit(), erreur comprise.
tz_avec <- function(nom, f, expr) {
  e <- environment(run_engine)
  o <- get(nom, envir = e, inherits = FALSE)
  environment(f) <- list2env(list(orig = o), parent = environment(f))
  on.exit(assign(nom, o, envir = e))
  assign(nom, f, envir = e)
  expr
}
# Rend les deux ajustements et bootstraps, et ok, vecteur de booleens nomme.
# garde : la comparaison porte sur quelque chose (13 statistiques du catalogue,
# B replications, valeurs finies, Alpha > 0) ; seam : substitution retablie.
tz_reduction <- function(tri, figes = NULL, B = 99L, seed = 20260831, tol = 1e-11) {
  e <- environment(run_engine); nom <- ".mw_simuler_triangle_etat"
  a <- mw_ajuster(tri); n_der <- a$I - a$J + 1L
  at <- mw_ajuster(tri[, seq_len(a$J), drop = FALSE])
  b <- mw_bootstrap(a, B = B, seed = seed, figes = figes)
  orig_etat <- get(nom, envir = e, inherits = FALSE)
  bt <- tz_avec(nom, function(aj, res_pool) {
    r <- orig(aj, res_pool)
    if (isTRUE(r$complet)) sample(res_pool, n_der, replace = TRUE)
    r
  }, mw_bootstrap(at, B = B, seed = seed))
  cles <- names(MW_CATALOGUE_MC); k <- setdiff(cles, "Alpha")
  nj <- a$I - 0:(a$J - 1L); nj <- nj[nj >= 3L]
  fact <- (sum(nj) - if (n_der >= 3L) n_der else 0) / sum(nj)
  pres <- function(x, y) length(x) > 0L && all(abs(x / (fact * y) - 1) <= tol)
  o <- unlist(b$stats_obs); ot <- unlist(bt$stats_obs)
  complet <- function(s) identical(dim(s), c(as.integer(B), 13L)) && identical(colnames(s), cles) &&
    all(is.finite(s))
  list(a = a, at = at, b = b, bt = bt,
       ok = c(garde = length(cles) == 13L && length(k) == 12L && complet(b$stats_boot) &&
                complet(bt$stats_boot) && identical(names(o), cles) && identical(names(ot), cles) &&
                all(is.finite(c(o, ot))) && all(b$stats_boot[, "Alpha"] > 0),
              seam = identical(get(nom, envir = e, inherits = FALSE), orig_etat),
              observe_12 = identical(o[k], ot[k]),
              repliques_12 = identical(b$stats_boot[, k], bt$stats_boot[, k]),
              Alpha_observe = pres(o[["Alpha"]], ot[["Alpha"]]),
              Alpha_repliques = pres(b$stats_boot[, "Alpha"], bt$stats_boot[, "Alpha"]),
              p_mc = identical(b$p_mc, bt$p_mc) && length(b$p_mc) == 13L &&
                all(is.finite(unlist(b$p_mc)))))
}
local({
  derniere <- function(tri, facteurs) {
    J <- ncol(tri) - 1L; i <- seq_along(facteurs)
    tri[i, J + 1L] <- facteurs * tri[i, J]
    tri
  }
  t86 <- derniere(tz_jeux[["8x6"]], c(2, 2, 2))                  # 3 facteurs egaux
  t85 <- derniere(tz_jeux[["8x5"]], c(1.1, 1.1, 1.1, 1.1))       # 4 facteurs egaux a l'arrondi pres
  ttol <- derniere(tz_jeux[["8x6"]], 2 * (1 + c(-0.9, 0, 0.9) * 1e-12))  # a la tolerance
  tret <- tz_jeux[["8x6"]]                        # lignes de poids faible : retirage
  tret[8, 1] <- tret[8, 1] / 5000
  tret[7, 1:2] <- tret[7, 1:2] / 5000
  tret <- derniere(tret, c(2, 2, 2))
  tous <- function(r) all(r$ok)
  deg <- function(r) .mw_colonne_degeneree(r$a, r$a$J - 1L)
  r86 <- tz_reduction(t86); r85 <- tz_reduction(t85)
  rtol <- tz_reduction(ttol, tol = 1e-8); rret <- tz_reduction(tret)
  verifier("#665 8 x 6 a colonne J-1 degeneree = 8 x 5 : garde, 12 statistiques identical() (observe et 99 replications), Alpha au facteur 22/25, 13 p_mc",
           deg(r86) && r86$at$J == 4L && identical(length(r86$ok), 7L) && tous(r86))
  verifier("#665 8 x 5 a colonne J-1 degeneree = 8 x 4 (fonctions internes ; run_engine() refuse un 8 x 4), Alpha au facteur 18/22",
           deg(r85) && r85$at$J == 3L && tous(r85))
  verifier("#665 colonne J-1 degeneree a la tolerance (estimateur direct non nul) : memes egalites, Alpha a 1e-8 pres",
           deg(rtol) && rtol$a$sigma2_Jm1_direct > 0 && tous(rtol))
  verifier("#665 triangles simules retires (cumul non strictement positif) dans les deux bootstraps : memes egalites",
           deg(rret) && isTRUE(rret$b$cumuls_retires) && isTRUE(rret$bt$cumuls_retires) && tous(rret))
  # Lignes de mw_tests() des deux trapezes, champ par champ ; garde : 25
  # lignes de chaque cote, les sept champs presents dans chacune (un champ
  # absent rendrait NULL des deux cotes, donc identical()) et au moins une
  # p_retenue finie.
  champs <- c("famille", "test", "type", "p_mc", "p_retenue", "nature_p", "verdict")
  lignes <- function(r) {
    x <- mw_tests(r$a, r$b); y <- mw_tests(r$at, r$bt)
    champ <- function(ts, nm) lapply(ts, `[[`, nm)
    c(garde = length(x) == 25L && length(y) == 25L &&
        all(vapply(c(x, y), function(l) all(champs %in% names(l)), logical(1))) &&
        sum(is.finite(unlist(champ(x, "p_retenue")))) > 0L,
      vapply(setNames(champs, champs), function(nm) identical(champ(x, nm), champ(y, nm)), logical(1)))
  }
  verifier("#665 8 x 6 : mw_tests(), memes lignes que le 8 x 5 ; type, p_mc, p_retenue, nature_p et verdict identical() ligne a ligne, p de famille et p globale comprises",
           { x <- lignes(r86); length(x) == 8L && all(x) })
  # Cas negatifs, executes par la meme fonction : la comparaison echoue quand
  # la colonne n'est pas degeneree, et quand l'une des trois regles du moteur
  # dont depend la propriete est retiree (simulation de la colonne J-1 avec
  # l'estimateur direct, ensemble fige, vivier sans ses residus). Les deux
  # dernieres demandent la degenerescence a la tolerance : exacte, sigma2
  # direct est nul et mw_residus() ecarte deja la colonne (l'ensemble fige
  # vide n'y ferait echouer les douze statistiques que par Origine, non
  # definie a l'observe et dans les replications).
  faux <- function(r) names(r$ok)[!r$ok]
  rn <- tz_reduction(tz_jeux[["8x6"]])
  verifier("#665 negatif : 8 x 6 a colonne J-1 non degeneree, les cinq comparaisons echouent",
           !deg(rn) && identical(faux(rn), c("observe_12", "repliques_12", "Alpha_observe",
                                             "Alpha_repliques", "p_mc")))
  verifier("#665 negatif, lignes de mw_tests() : sur le 8 x 6 non degenere, p_mc, p_retenue et verdict different de ceux du 8 x 5",
           { x <- lignes(rn); identical(names(x)[!x], c("p_mc", "p_retenue", "verdict")) })
  verifier("#665 negatif, simulation : colonne J-1 tiree avec la regle de minimum (predicat anterieur a #620), replications d'Alpha seules differentes",
           identical(faux(tz_avec(".mw_simulation_sigma_direct", function(aj)
             orig(aj) && !.mw_colonne_degeneree(aj, aj$J - 1L), tz_reduction(t86))), "Alpha_repliques"))
  # Ensemble fige vide : la comparaison des douze statistiques echoue, a
  # l'observe et dans les replications. La garde echoue aussi (Origine non
  # definie a l'observe) : BP, finie des deux cotes, doit differer elle aussi,
  # pour que l'echec a l'observe ne tienne pas a cette seule valeur manquante.
  verifier("#665 negatif, ensemble fige : colonnes degenerees non exclues, bloc des 12 statistiques different (observe et replications)",
           {
             vide <- .mw_ensembles_figes(rtol$a)
             exclu <- identical(vide$degeneres, 4L)
             vide$degeneres <- integer(0)
             r <- tz_reduction(ttol, figes = vide, tol = 1e-8)
             x <- faux(r)
             bp <- c(r$b$stats_obs[["BP"]], r$bt$stats_obs[["BP"]])
             exclu && all(c("observe_12", "repliques_12") %in% x) && !"seam" %in% x &&
               all(is.finite(bp)) && bp[1L] != bp[2L]
           })
  verifier("#665 negatif, vivier : residus de la colonne J-1 gardes dans le vivier, replications differentes, observe inchange",
           {
             x <- faux(tz_avec(".mw_pool_residus", function(aj, j_degeneres = NULL) orig(aj, integer(0)),
                               tz_reduction(ttol, tol = 1e-8)))
             "repliques_12" %in% x && !any(c("garde", "seam", "observe_12", "Alpha_observe") %in% x)
           })

  ## --- #691 : carre n x n et trapeze n x (n-1) -------------------------------
  # CV-5 (docs/revues/20261226-revue-version-4.0.0-2/
  # actuary-4-relecture-reserve1-trapeze-bandes-sources.md, AR-2) : un carre
  # et le meme triangle prive de sa derniere colonne rendent la meme batterie
  # de tests a tirages alignes (le 8 x 8 ne tire qu'une cellule dans sa
  # derniere colonne, apres toutes les autres ; tz_reduction() la consomme sur
  # le 8 x 7). L'egalite demande la colonne J-1 du trapeze simulee avec
  # l'estimateur direct (variante V2 de #612). Elle ne vaut ni pour la MSEP,
  # donc ni pour sigma_USP, ni pour sigma_boot (intervalle bootstrap). Elle
  # demande aussi qu'aucun triangle simule du carre ne soit retire (#257) sur
  # sa seule derniere cellule, que le trapeze ne tire pas : l'assertion exige
  # ici aucun retirage.
  # Temoin negatif : 8 x 7 contre 8 x 6, deux colonnes d'ecart avec le carre ;
  # l'observe d'Alpha y reste le meme (memes colonnes n_j >= 3).
  rc <- tz_reduction(tz_carre); rc7 <- tz_reduction(tz_jeux[["8x7"]])
  verifier("#691 8 x 8 = 8 x 7, sans triangle retire : garde, substitution retablie, 13 statistiques (Alpha comprise) identical() a l'observe et dans les 99 replications, 13 p_mc identical()",
           rc$a$I == rc$a$J && rc$at$J == rc$a$J - 1L && identical(length(rc$ok), 7L) && tous(rc) &&
             isFALSE(rc$b$cumuls_retires) && isFALSE(rc$bt$cumuls_retires) &&
             identical(rc$b$stats_obs, rc$bt$stats_obs) &&
             identical(rc$b$stats_boot, rc$bt$stats_boot))
  verifier("#691 8 x 8 = 8 x 7 : mw_tests(), 25 lignes ; famille, test, type, p_mc, p_retenue, nature_p et verdict identical() ligne a ligne",
           { x <- lignes(rc); length(x) == 8L && all(x) })
  verifier("#691 hors de la propriete : MSEP observee et sigma_boot du 8 x 8 differents de ceux du 8 x 7",
           mw_msep(rc$a)$msep != mw_msep(rc$at)$msep &&
             length(rc$b$sigma_boot) > 0L && length(rc$bt$sigma_boot) > 0L &&
             !identical(rc$b$sigma_boot, rc$bt$sigma_boot))
  verifier("#691 negatif : 8 x 7 contre 8 x 6, garde et substitution retablie ; 12 statistiques a l'observe, 12 statistiques et Alpha dans les replications, p_mc different (Alpha observe, a 1e-11, inchange)",
           identical(faux(rc7), c("observe_12", "repliques_12", "Alpha_repliques", "p_mc")))
  verifier("#691 negatif, lignes de mw_tests() : entre 8 x 7 et 8 x 6, p_mc, p_retenue et verdict different",
           { x <- lignes(rc7); identical(names(x)[!x], c("p_mc", "p_retenue", "verdict")) })
})

verifier("m-1 et #620 : legendes usage_sigma des trois cas, noms sigma et sigma_residus, ASCII, coupees au premier \" : \" ; cas degenere : legende sigma du cas simulation (colonne simulee avec l'estimateur direct, #620)",
         all(vapply(list(MW_USAGE_SIGMA, MW_USAGE_SIGMA_SIMULATION, MW_USAGE_SIGMA_DEGENERE), function(u)
           identical(names(u), c("sigma", "sigma_residus")) && !any(grepl("[^ -~]", u)) &&
             all(grepl(" : ", u, fixed = TRUE)), logical(1))) &&
           identical(MW_USAGE_SIGMA_DEGENERE[["sigma"]], MW_USAGE_SIGMA_SIMULATION[["sigma"]]))
# Legende du carre enregistree dans tests/reference/reserve2.rds : la
# variante V2 de #612 ne la change pas (ADR 0005, annotation du 25/11/2026,
# Consequences).
verifier("V2 : legende du carre MW_USAGE_SIGMA inchangee au caractere pres",
         identical(MW_USAGE_SIGMA, c(
           sigma = "sigma_(J-1) de la regle de minimum (D(5)(d)(ii)) : MSEP et simulation",
           sigma_residus = "sigma_(J-1) estime directement : residus de Mack et tests")))
verifier("V2 : gabarit M6 et legendes du cas \"simulation\" sans \"nulle ou negligeable\" ; gabarit general retire",
         !grepl("negligeable", FORMAT_MENTION_MW_SIGMA_DIRECT_SIMULATION, fixed = TRUE) &&
           !exists("FORMAT_MENTION_MW_SIGMA_DIRECT", envir = environment(run_engine), inherits = FALSE))
verifier("m-1 : deux gabarits M23 a trois conversions (%d, %s, %d), chacun reconnu par sa seule expression",
         {
           g <- list(M23_degenere = FORMAT_MENTION_MW_SIGMA_DIRECT_DEGENERE,
                     M23_simulation = FORMAT_MENTION_MW_SIGMA_DIRECT_SIMULATION)
           all(vapply(names(g), function(k) {
             conv <- regmatches(g[[k]], gregexpr("%[a-z]", g[[k]]))[[1]]
             x <- sprintf(g[[k]], 3L, "0.0786829", 2L)
             identical(conv, c("%d", "%s", "%d")) &&
               identical(intersect(mentions_presentes(x), names(g)), k)
           }, logical(1)))
         })

# (s3) R <= 0 (cumuls decroissants, facteurs < 1) : refus M4 inchange, reserve
# des annees i <= I-J nulle.
local({
  g <- c(1, 0.9, 0.8, 0.7, 0.6)
  t <- outer(tz_carre[, 1], g) * (1 + 0.01 * sin(outer(1:8, 1:5)))
  t[row(t) + col(t) - 2L > 7L] <- NA
  a <- mw_ajuster(t); v <- mw_valider_ajustement(a, mw_msep(a)$msep)
  verifier("(s3) 8 x 5 a reserve negative : refus M4, reserve des annees i <= I-J identical(0)",
           a$reserve < 0 && !v$ok && any(grepl("negative ou nulle", v$erreurs)) &&
             identical(unname(a$reserve_par_annee[1:3]), c(0, 0, 0)))
})
# (s4) Annee i <= I-J a cumul decroissant : reserve de la ligne nulle ; le
# triangle est recevable depuis la levee de MW-04 (C3) et recoit
# l'avertissement de cumul decroissant de la ligne (i = 1, lue jusqu'a
# j = min(I - i, J) = J), apres l'avertissement de geometrie (t1).
local({
  t <- tz_jeux[["8x5"]]; t[2, 5] <- t[2, 4] * 0.95
  a <- mw_ajuster(t); v <- mw_valider_triangle(t)
  verifier("(s4) ligne i <= I-J a cumul decroissant : reserve identical(0) ; recevable, avertissements (t1) puis cumul decroissant de l'annee 1",
           identical(unname(a$reserve_par_annee[2]), 0) && isTRUE(v$ok) && !length(v$erreurs) &&
             startsWith(v$avertissements[1], "Triangle a 8 annees d'accident et 5 annees de developpement") &&
             sum(v$avertissements == "Annee d'accident 1 : cumul decroissant (recouvrement ou boni).") == 1L)
})
# (s5) Colonnes 0..J-2 degenerees (facteurs exactement 2), colonne J-1 non :
# regle de minimum nulle, MSEP nulle, refus du triangle totalement degenere.
# Motif conditionne a la geometrie (constat m1 de l'etape 7 de S6, avis
# d'actuary docs/revues/20261120-s6-trapeze/actuary-7-avis-m1-motif-degenere.md,
# par. 4 ; decision du mainteneur du 21/11/2026, option (i)) : mw_residus()
# retient les residus de la colonne J-1, le motif le dit (variante du
# trapeze) ; une colonne J-1 aussi degeneree garde le motif du carre.
tz_s5 <- function(f_Jm1) {
  t <- matrix(NA_real_, 8, 5)
  t[, 1] <- tz_carre[, 1]
  for (j in 1:3) t[, j + 1] <- 2 * t[, j]
  t[1:4, 5] <- t[1:4, 4] * f_Jm1
  t[row(t) + col(t) - 2L > 7L] <- NA
  t
}
tz_frag_carre <- "aucun residu de Mack n'est retenu et, par D(4)"
tz_frag_trapeze <- c("aucun residu de Mack n'est retenu sur les annees j = 0..J-2",
                     "Seule l'annee de developpement J-1 (4 facteurs individuels, I - J + 1)",
                     "absente de la MSEP")
tz_contient <- function(e, x) vapply(x, grepl, logical(1), x = e, fixed = TRUE)
local({
  t <- tz_s5(c(1.10, 1.12, 1.07, 1.15))
  a <- mw_ajuster(t); m <- mw_msep(a); v <- mw_valider_ajustement(a, m$msep)
  verifier("(s5) colonnes 0..J-2 degenerees, J-1 non : MSEP nulle, refus totalement degenere",
           identical(a$sigma2[a$J], 0) && identical(m$msep, 0) && a$sigma2_Jm1_direct > 0 &&
             !((a$J - 1L) %in% .mw_colonnes_degenerees(a)) && .mw_triangle_totalement_degenere(a) &&
             !v$ok && any(grepl("Triangle totalement degenere", v$erreurs)))
  rs <- mw_residus(a)
  verifier("(s5) motif du trapeze : residus de la colonne J-1 retenus et dits ; un seul motif, aucun avertissement de colonnes",
           nrow(rs) == 4L && all(rs$j == a$J - 1L) && length(v$erreurs) == 1L &&
             !length(v$avertissements) && all(tz_contient(v$erreurs, tz_frag_trapeze)) &&
             !tz_contient(v$erreurs, tz_frag_carre))
  r <- run_engine(methode = "reserve2", triangle = t, segment = 1, annexe = "II",
                  date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831)
  verifier("(s5) run_engine() : ok = FALSE, le seul motif est celui de mw_valider_ajustement(), sans avertissement de colonnes",
           identical(r$ok, FALSE) && identical(r$validation$erreurs, v$erreurs) &&
             !any(grepl("sigma2_(J-1) = min", r$validation$avertissements, fixed = TRUE)) &&
             !any(grepl(paste0("a facteurs individuels egaux a f_j a la tolerance relative 1e-12 de l'outil (",
                               .MW_PREDICAT_DEGENERE_TEXTE), r$validation$avertissements, fixed = TRUE)))
})
# (s5 bis) Meme trapeze, colonne J-1 aussi degeneree (facteurs exactement
# 1,10) : aucun residu retenu, motif du carre, sans fragment du trapeze.
local({
  t <- tz_s5(rep(1.10, 4))
  a <- mw_ajuster(t); v <- mw_valider_ajustement(a, mw_msep(a)$msep)
  verifier("(s5 bis) colonne J-1 aussi degeneree : aucun residu, motif du carre, un seul motif, aucun avertissement de colonnes",
           .mw_triangle_totalement_degenere(a) && (a$J - 1L) %in% .mw_colonnes_degenerees(a) &&
             nrow(mw_residus(a)) == 0L && !v$ok && length(v$erreurs) == 1L &&
             !length(v$avertissements) && tz_contient(v$erreurs, tz_frag_carre) &&
             !any(tz_contient(v$erreurs, c(tz_frag_trapeze, "Seule l'annee", "ne suffit pas a eprouver"))))
})
# (s6) Noms de ligne : sans effet sur le calcul ; MSEP sans nom (#319).
local({
  t <- tz_jeux[["8x7"]]; rownames(t) <- 2017:2024
  a <- mw_ajuster(t); a0 <- tz_aj[["8x7"]]
  verifier("(s6) noms de ligne sur un 8 x 7 : MSEP identical, reserves par annee nommees et nulles avant 2018",
           identical(mw_msep(a), mw_msep(a0)) &&
             identical(names(a$reserve_par_annee)[1], "2017") &&
             identical(unname(a$reserve_par_annee), unname(a0$reserve_par_annee)) &&
             identical(mw_residus(a)$residu, mw_residus(a0)$residu))
})
# (s7) Cellules renseignees sous la diagonale : signalees, sans effet sur le
# calcul (seule la partie i + j <= I est lue).
local({
  t <- tz_jeux[["8x7"]]; t[8, 2] <- 999; t[3, 7] <- 999
  a <- mw_ajuster(t); a0 <- tz_aj[["8x7"]]
  verifier("(s7) cellules sous la diagonale d'un 8 x 7 : avertissement, calcul inchange",
           length(.mw_avert_sous_diagonale(t)) == 1L &&
             grepl("(i = 2, j = 6)", .mw_avert_sous_diagonale(t), fixed = TRUE) &&
             identical(a[c("f", "sigma2", "sigma2_Jm1_direct", "C_chapeau", "reserve")],
                       a0[c("f", "sigma2", "sigma2_Jm1_direct", "C_chapeau", "reserve")]) &&
             identical(mw_msep(a), mw_msep(a0)) && identical(mw_residus(a), mw_residus(a0)))
})

## --- Credibilite, validation de l'ajustement, P6 -----------------------------
verifier("8 x 5 : duree de credibilite I + 1 = 8 (G(3)(c)), c(8) du bareme applique", {
  a <- tz_aj[["8x5"]]; p <- mw_parametre(a, mw_msep(a)$msep, 0.09, "long")
  identical(p$duree_credibilite, 8L) && identical(p$credibilite, usp_credibilite(8L, "long"))
})
verifier("Trapezes de triangle_mw : mw_valider_ajustement() sans refus ni avertissement",
         all(vapply(c("8x7", "8x6", "8x5"), function(g) {
           v <- mw_valider_ajustement(tz_aj[[g]], mw_msep(tz_aj[[g]])$msep)
           v$ok && !length(v$avertissements)
         }, logical(1))))
verifier("P6 mw_sensibilite_sigma2_dernier() sur 8 x 6 : applicable, racine(MSEP) de la regle identical", {
  a <- tz_aj[["8x6"]]; s <- mw_sensibilite_sigma2_dernier(a)
  isTRUE(s$applicable) && identical(s$valeur_regle, a$sigma2[a$J]) &&
    identical(s$racine_msep_regle, sqrt(mw_msep(a)$msep)) &&
    all(is.finite(s$racine_msep_arguments)) && is.finite(s$racine_msep_zero)
})

## --- P5 : bootstrap et tests d'un 8 x 7 par les fonctions internes -----------
local({
  a <- tz_aj[["8x7"]]; fg <- .mw_ensembles_figes(a)
  bt <- mw_bootstrap(a, B = 99, seed = 20260831, figes = fg)
  ts <- mw_tests(a, bt, 0.10, figes = fg)
  a8 <- mw_ajuster(tz_carre); fg8 <- .mw_ensembles_figes(a8)
  verifier("P5 8 x 7 : bootstrap complet (B effectif = B, sigma* finis), statistiques observees = (o)",
           all(unlist(bt$B_effectif) == 99) && length(bt$sigma_boot) == 99L &&
             all(bt$sigma_boot > 0) && identical(bt$n_sans_sigma, 0L) &&
             identical(bt$stats_obs, as.list(.mc_evaluer(MW_CATALOGUE_MC,
               .mw_contexte_mc(a8, fg8, new.env(parent = emptyenv()))))))
  verifier("P5 8 x 7 : memes lignes de mw_tests() que le carre, estimation M6 = valeur de la regle", {
    noms <- function(l) vapply(l, function(x) x$test, character(1))
    l8 <- noms(mw_tests(a8, mw_bootstrap(a8, B = 99, seed = 1, figes = fg8), 0.10, figes = fg8))
    m6 <- Filter(function(x) identical(x$test,
      "Extrapolation de sigma pour la derniere annee de developpement"), ts)[[1]]
    identical(noms(ts), l8) && identical(m6$estim, a$sigma2[a$J])
  })
})

## --- Levee de MW-04 (etape 6, C3) : run_engine() calcule un trapeze --------
# Consigne d'architect, par. 1.4 ; texte (t1) de T0 (texte complet teste dans
# test_controles_entree.R). Les cinq geometries de l'ancienne garde, B = 99,
# graine 20260831 : ok = TRUE, aucun motif, avertissement de geometrie (t1)
# present une fois, en tete des avertissements de la validation. sigma_USP
# ne lit pas le bootstrap (D(4) : c x racine(MSEP) / R + (1 - c) x sigma
# standard) : celui du 8 x 6, cas reserve2_trapeze de tests/outils_tests.R,
# est ecrit en dur (mesure du 21/11/2026, valeur du tableau
# docs/tableaux/20261121-issue567-levee-mw04.md, egale a B = 99 et a
# B = 999). Etape 6, C4 : les deux troncatures 10 x 7 et 10 x 9 de GenIns
# s'ajoutent aux cinq geometries ; les resultats sont gardes dans tz_r pour
# les tests du moteur de C4 (plus bas), sans second appel.
SIGMA_USP_8X6 <- 0.0475797067089398
tz_r <- list()
for (g in c("8x7", "8x6", "8x5", "10x5", "6x5", "10x7", "10x9")) local({
  t <- tz_jeux[[g]]
  r <- run_engine(methode = "reserve2", triangle = t, segment = 1, annexe = "II",
                  date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831)
  tz_r[[g]] <<- r
  debut <- sprintf("Triangle a %d annees d'accident et %d annees de developpement : ", nrow(t), ncol(t))
  av <- r$validation$avertissements
  verifier(sprintf("Levee de MW-04 : run_engine() sur %s rend ok = TRUE, sans motif, avertissement (t1) une fois, en tete", g),
           identical(r$ok, TRUE) && !length(r$validation$erreurs) &&
             sum(startsWith(av, "Triangle a ")) == 1L && startsWith(av[1], debut) &&
             grepl(sprintf("annees d'accident i = 0 a %d (reserve nulle)", nrow(t) - ncol(t)), av[1],
                   fixed = TRUE))
  if (g == "8x6")
    verifier("Levee de MW-04 : sigma_USP du 8 x 6 (reserve2_trapeze) = valeur du tableau, a 1e-12",
             proche(r$parametre_final$sigma_usp, SIGMA_USP_8X6, rel = 1e-12))
})
verifier("Refus inchange : 5 x 6 (I < J) recoit MW-03 seul", {
  t <- matrix(NA_real_, 5, 6); t[, 1] <- c(100, 110, 120, 130, 140)
  for (j in 2:6) t[, j] <- t[, j - 1] * 1.1
  v <- mw_valider_triangle(t)
  !v$ok && length(v$erreurs) == 1L && startsWith(v$erreurs, "D(2)(e)")
})

## --- Etape 6, C4 : tests du moteur sur trapezes -------------------------------
# Consigne d'architect, par. 1.5 (docs/revues/20261120-s6-trapeze/
# architect-6-forme-etape6-fable.md). Resultats tz_r de la levee de MW-04
# (B = 99, graine 20260831, segment II-1). sigma_USP recompose (D(4) :
# racine(MSEP) / R ; melange c x racine(MSEP) / R + (1 - c) x sigma standard,
# c a la duree I + 1, G(3)(c) ; facteur de taille 1 en reserve no 2, verifie
# par correction_taille), depuis des valeurs ecrites en dur : MSEP et R de
# tz_c1 (CL_MSEPs) ; pour le 6 x 5, absent du tableau C1, MSEP et R mesures le
# 21/11/2026 par le moteur de f9eaff7, recoupes ci-dessous par la
# transcription independante tz_transcrire() a 1e-12 ; credibilite c du
# bareme long du segment II-1 a la duree I + 1 (6, 8 et 10 annees :
# 0,43, 0,59 et 0,74) et sigma standard 0,09 du segment II-1, ecrits en dur.
tz_c4_6x5 <- c(5875.32255074124, 6086.0858807025)       # MSEP, R du 6 x 5
verifier("C4 6 x 5 : MSEP et R ecrits en dur = transcription independante (B), a 1e-12", {
  t <- tz_transcrire(tz_jeux[["6x5"]])
  isTRUE(proche(c(t$msep, t$reserve), tz_c4_6x5, rel = 1e-12))
})
tz_c4 <- list(                                          # MSEP, R, c
  "8x7"  = c(tz_c1[["8x7"]][1:2], 0.59), "8x6"  = c(tz_c1[["8x6"]][1:2], 0.59),
  "8x5"  = c(tz_c1[["8x5"]][1:2], 0.59), "6x5"  = c(tz_c4_6x5, 0.43),
  "10x5" = c(tz_c1[["10x5"]][1:2], 0.74), "10x7" = c(tz_c1[["10x7"]][1:2], 0.74),
  "10x9" = c(tz_c1[["10x9"]][1:2], 0.74))
for (g in names(tz_c4)) local({
  r <- tz_r[[g]]; t <- tz_jeux[[g]]; v <- tz_c4[[g]]; p <- r$parametre_final
  verifier(sprintf("C4 %s : metadata$T = I + 1 = %d (nombre d'annees d'accident), I = %d, J = %d, sigma standard 0,09, credibilite %.2f",
                   g, nrow(t), nrow(t) - 1L, ncol(t) - 1L, v[3]),
           identical(r$ok, TRUE) && identical(r$metadata$T, nrow(t)) &&
             identical(r$metadata$I, nrow(t) - 1L) && identical(r$metadata$J, ncol(t) - 1L) &&
             identical(r$metadata$sigma_standard, 0.09) && identical(p$sigma_standard, 0.09) &&
             identical(p$credibilite, v[3]) && identical(p$correction_taille, 1))
  verifier(sprintf("C4 %s : sigma_USP = c x racine(MSEP) / R + (1 - c) x 0,09 recompose depuis MSEP et R ecrits en dur, a 1e-12 ; MSEP, R et sigma estime du resultat idem", g),
           isTRUE(proche(r$msep$msep, v[1], rel = 1e-12)) &&
             isTRUE(proche(r$ajustement$reserve, v[2], rel = 1e-12)) &&
             isTRUE(proche(p$sigma_estime, sqrt(v[1]) / v[2], rel = 1e-12)) &&
             isTRUE(proche(p$sigma_usp, v[3] * sqrt(v[1]) / v[2] + (1 - v[3]) * 0.09, rel = 1e-12)))
})
# Reproductibilite sur une meme machine : deux appels a graine egale rendent
# des objets identiques, hors horodatage et duree (champs retires par
# nettoyer() de tests/outils_tests.R). Le 8 x 6 l'est deja par
# test_reproductibilite.R (cas reserve2_trapeze, B par defaut) : ici le
# 6 x 5 (I - J = 1) et le 10 x 5 (GenIns, I - J = 5), B = 99.
for (g in c("6x5", "10x5")) local({
  net <- function(r) { r$metadata[c("horodatage", "duree_sec")] <- NULL; r }
  r2 <- run_engine(methode = "reserve2", triangle = tz_jeux[[g]], segment = 1, annexe = "II",
                   date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831)
  verifier(sprintf("C4 %s : deux appels de run_engine() a graine egale identical() (hors horodatage et duree)", g),
           identical(net(tz_r[[g]]), net(r2)))
})
# R <= 0 sur un trapeze (cas (s3)) : run_engine() refuse par le motif M4,
# seul, sans erreur levee ; l'avertissement de geometrie (t1) reste emis une
# fois (la validation du triangle precede l'ajustement).
verifier("C4 8 x 5 a reserve negative : run_engine() rend ok = FALSE, motif M4 seul (R <= 0), sans erreur R ; (t1) une fois", {
  g <- c(1, 0.9, 0.8, 0.7, 0.6)
  t <- outer(tz_carre[, 1], g) * (1 + 0.01 * sin(outer(1:8, 1:5)))
  t[row(t) + col(t) - 2L > 7L] <- NA
  r <- tryCatch(run_engine(methode = "reserve2", triangle = t, segment = 1, annexe = "II",
                           date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831),
                error = function(e) e)
  !inherits(r, "error") && identical(r$ok, FALSE) && length(r$validation$erreurs) == 1L &&
    startsWith(r$validation$erreurs, "Reserve chain-ladder totale negative ou nulle (R = ") &&
    sum(startsWith(r$validation$avertissements,
                   "Triangle a 8 annees d'accident et 5 annees de developpement : ")) == 1L
})

## --- Etape 6, C4 : tests du lecteur sur trapezes ------------------------------
# Export des donnees de l'application (tableau i, j0..jJ, engine_ecrire_csv()
# et engine_ecrire_xlsx(), comme tableau_export() d'app.R) puis import (CSV
# relu par engine_lire_csv() ; classeur par
# engine_lire_xlsx()) et engine_lire_triangle() : triangle relu identical(),
# avertissement de geometrie (t1) une fois, absent d'avertissements_lecture
# (#518 : ce que la validation d'une saisie ne voit pas). Jeux : les sept
# trapezes et deux trapezes perturbes (cellules a 17 chiffres).
tz_export <- function(m) { d <- data.frame(i = 0:(nrow(m) - 1L), m)
                           names(d) <- c("i", paste0("j", 0:(ncol(m) - 1L))); d }
tz_lire_csv <- function(f) engine_lire_csv(f)
tz_ecrire <- function(m, ext) {
  f <- tempfile(fileext = ext)
  if (identical(ext, ".csv")) engine_ecrire_csv(tz_export(m), f) else engine_ecrire_xlsx(tz_export(m), f)
  f
}
tz_relu <- function(m, ext) {
  f <- tz_ecrire(m, ext)
  engine_lire_triangle(if (identical(ext, ".csv")) tz_lire_csv(f) else engine_lire_xlsx(f))
}
tz_jeux_lecteur <- c(tz_jeux[names(tz_c4)],
                     list("8x6 x pi/3" = tz_jeux[["8x6"]] * pi / 3, "6x5 / 7" = tz_jeux[["6x5"]] / 7))
tz_aller_retour <- function(ext) all(vapply(names(tz_jeux_lecteur), function(g) {
  m <- tz_jeux_lecteur[[g]]; r <- tz_relu(m, ext)
  isTRUE(r$ok) && identical(r$triangle, m) && identical(c(r$I, r$J), dim(m) - 1L) &&
    sum(startsWith(r$avertissements, sprintf("Triangle a %d annees d'accident et %d annees de developpement : ",
                                             nrow(m), ncol(m)))) == 1L &&
    sum(startsWith(r$avertissements, "Triangle a ")) == 1L && !length(r$avertissements_lecture)
}, logical(1)))
verifier("C4 lecteur, aller-retour export CSV -> import : sept trapezes et deux perturbes relus identical(), (t1) une fois, avertissements_lecture vide",
         tz_aller_retour(".csv"))
if (base::requireNamespace("zip", quietly = TRUE) || nzchar(Sys.which("zip"))) {
  verifier("C4 lecteur, aller-retour export xlsx -> import (engine_lire_xlsx()) : sept trapezes et deux perturbes relus identical(), (t1) une fois, avertissements_lecture vide",
           tz_aller_retour(".xlsx"))
} else cat("  [saute] aller-retour xlsx des trapezes : ni paquet zip ni commande zip\n")
# Carre 8 x 8 prive de sa derniere colonne (colonne j7 retiree du fichier) :
# accepte depuis la levee de MW-04 (decision du mainteneur du 21/11/2026),
# l'avertissement (t1) etant son seul signal ; relu comme le trapeze 8 x 7.
verifier("C4 lecteur : carre 8 x 8 du cas reserve2 prive de sa colonne j7, relu d'un CSV : accepte, triangle = 8 x 7 tronque, (t1) une fois, avertissements_lecture vide, meme lecture que le trapeze 8 x 7", {
  d <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  f <- tempfile(fileext = ".csv"); engine_ecrire_csv(d[, setdiff(names(d), "j7")], f)
  r <- engine_lire_triangle(tz_lire_csv(f))
  isTRUE(r$ok) && !length(r$erreurs) && identical(r$triangle, tz_jeux[["8x7"]]) &&
    sum(startsWith(r$avertissements, "Triangle a 8 annees d'accident et 7 annees de developpement : ")) == 1L &&
    !length(r$avertissements_lecture) && identical(r, tz_relu(tz_jeux[["8x7"]], ".csv"))
})
# Rectangle 8 x 6 entierement rempli (triangle complete C_chapeau du 8 x 6) :
# accepte avec les deux avertissements, (t1) puis cellules sous la diagonale
# (#491), seul ce dernier dans avertissements_lecture ; le calcul ne lit que
# la partie i + j <= I : sigma_USP du 8 x 6.
local({
  rect <- tz_aj[["8x6"]]$C_chapeau
  r <- tz_relu(rect, ".csv")
  av <- r$avertissements
  i_t1 <- which(startsWith(av, "Triangle a 8 annees d'accident et 6 annees de developpement : "))
  i_sd <- which(startsWith(av, "Cellule(s) renseignee(s) sous la diagonale (i + j > I) en "))
  verifier("C4 lecteur : rectangle 8 x 6 rempli relu d'un CSV : accepte, deux avertissements, (t1) puis cellules sous la diagonale, une fois chacun ; avertissements_lecture = le second seul",
           !anyNA(rect) && isTRUE(r$ok) && identical(r$triangle, rect) &&
             length(i_t1) == 1L && length(i_sd) == 1L && i_t1 < i_sd &&
             identical(r$avertissements_lecture, av[i_sd]))
  e <- run_engine(methode = "reserve2", triangle = r$triangle, segment = 1, annexe = "II",
                  date_reference = DATE_REFERENCE_TESTS, B = 99, seed = 20260831)
  verifier("C4 rectangle 8 x 6 rempli : run_engine() calcule le 8 x 6 (triangle restitue restreint, sigma_USP du 8 x 6 a 1e-12), deux avertissements une fois chacun",
           identical(e$ok, TRUE) && identical(e$triangle, tz_jeux[["8x6"]]) &&
             isTRUE(proche(e$parametre_final$sigma_usp, SIGMA_USP_8X6, rel = 1e-12)) &&
             sum(startsWith(e$validation$avertissements, "Triangle a ")) == 1L &&
             sum(startsWith(e$validation$avertissements, "Cellule(s) renseignee(s) sous la diagonale")) == 1L)
})

fin_fichier()
