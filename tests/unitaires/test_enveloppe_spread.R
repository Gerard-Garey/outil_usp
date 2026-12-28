###############################################################################
#  tests/unitaires/test_enveloppe_spread.R  --  ENVELOPPE DE SIMULATION DU
#  GRAPHIQUE DISPERSION-NIVEAU (issue #306 ; specification
#  docs/specifications/fn-incertitude-bootstrap.md, par. 1.4 a 1.6 et 8 ;
#  decisions du mainteneur du 27/10/2026 : Q-D1-Fn-1 (A), bandes ponctuelle et
#  simultanee a 90 % tirees de z_boot ; Q-D1-Fn-2, regle de rang de l'eq.
#  (4.17) de Davison et Hinkley ; Q-D1-Fn-3, bande inconditionnelle)
#
#  Constantes SPREAD_LOWESS_F et SPREAD_LOWESS_ITER, engine_rang_simultane_dh(),
#  engine_enveloppe_spread(), champ plots_data$spread_enveloppe de
#  engine_plots_data(), et plot_spread() (R/display_helpers.R, base R et
#  plotly).
#  References independantes :
#    - k* et taux de sortie de l'eq. (4.17) calcules a la main sur des
#      matrices de rangs connus, et recalcules sur les cas reels par une
#      ecriture independante (rangs "min" et "max" de rank(), sans balayage
#      des bornes) ;
#    - quantiles de type 7 recalcules par interpolation en clair ;
#    - si le paquet boot est installe : bornes de boot::envelope().
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_enveloppe_spread.R")

# J1 : jeu de test du depot (tests/donnees/donnees_ln.csv)
x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
GRAINE <- 20260831
f1 <- usp_ajuster(x, y); T1 <- length(x)
prof1 <- usp_profil(f1)

# Courbes simulees recalculees (lowess() aux valeurs par defaut de R).
courbes <- function(zb, xx = x) {
  zb <- zb[apply(is.finite(zb), 1, all), , drop = FALSE]
  t(apply(zb, 1, function(z) stats::lowess(xx, sqrt(abs(z)))$y))
}
# Taux de sortie de l'eq. (4.17) au rang k, ecriture independante : une
# ligne sort au rang k si, dans une colonne, son rang "min" est <= k ou son
# rang "max" est >= B + 1 - k (ex aequo compris).
taux_417 <- function(L, k) {
  B <- nrow(L)
  rmin <- apply(L, 2, rank, ties.method = "min")
  rmax <- apply(L, 2, rank, ties.method = "max")
  m <- pmin(apply(rmin, 1, min), B + 1 - apply(rmax, 1, max))
  mean(m <= k)
}
k_etoile_417 <- function(L) {
  ks <- seq_len(nrow(L) %/% 2)
  ok <- ks[vapply(ks, function(k) taux_417(L, k) <= 0.10, logical(1))]
  if (length(ok)) max(ok) else NA_integer_
}
# Quantile de type 7 en clair : h = 1 + (n - 1) p, interpolation entre les
# statistiques d'ordre floor(h) et floor(h) + 1.
q7 <- function(v, p) {
  v <- sort(v); n <- length(v); h <- 1 + (n - 1) * p; lo <- floor(h)
  if (lo >= n) return(v[n])
  v[lo] + (h - lo) * (v[lo + 1] - v[lo])
}

# --- Constantes du lissage et courbe observee --------------------------------
verifier("SPREAD_LOWESS_F = 2/3 et SPREAD_LOWESS_ITER = 3L, identiques aux defauts de stats::lowess()",
         identical(SPREAD_LOWESS_F, 2/3) && identical(SPREAD_LOWESS_ITER, 3L) &&
           identical(SPREAD_LOWESS_F, eval(formals(stats::lowess)$f)) &&
           identical(SPREAD_LOWESS_ITER, eval(formals(stats::lowess)$iter)))
b199 <- usp_bootstrap(f1, B = 199, seed = GRAINE)
pd199 <- engine_plots_data(f1, b199, prof1)
verifier("Courbe observee spread_lisse identical() a lowess(x, sqrt(|z|)) aux arguments par defaut (avant le passage aux constantes)",
         {
           lo <- stats::lowess(x, sqrt(abs(f1$z)))
           identical(pd199$spread_lisse, data.frame(x = lo$x, y = lo$y))
         })

# --- engine_rang_simultane_dh() : jeux de rangs connus -----------------------
# B = 60, deux colonnes de rangs 1:60 sur les memes lignes : 2k lignes sortent
# au rang k, taux 2k/60 ; k* = 3 (taux 6/60 = 0,10), k = 4 donne 8/60.
L60 <- cbind(1:60, 1:60) + 0
r60 <- engine_rang_simultane_dh(L60)
verifier("(4.17) rangs connus, B = 60, colonnes alignees : k* = 3, taux 0,10, bornes Sc[3, ] = 3 et Sc[58, ] = 58",
         identical(r60$k, 3L) && identical(r60$taux, 6 / 60) &&
           identical(r60$sim_bas, c(3, 3)) && identical(r60$sim_haut, c(58, 58)) &&
           identical(taux_417(L60, 3), 0.10) && taux_417(L60, 4) > 0.10)
verifier("(4.17) contre la regle stricte du QQ-plot sur le meme jeu : la regle stricte admet k = 4 (taux 6/60), (4.17) s'arrete a k = 3",
         {
           strict <- function(k) mean(rowSums(L60 < rep(c(k, k), each = 60) |
                                              L60 > rep(c(61 - k, 61 - k), each = 60)) > 0)
           identical(strict(4), 0.10) && strict(5) > 0.10 && identical(r60$k, 3L)
         })
# B = 40, extremes de la colonne 2 sur d'autres lignes que ceux de la
# colonne 1 : a k = 1, lignes 1, 40 (colonne 1) et 3, 38 (colonne 2), 4/40 ;
# a k = 2, lignes 1 a 4 et 37 a 40, 8/40.
L40 <- cbind(1:40, c(3, 4, 1, 2, 5:36, 39, 40, 37, 38)) + 0
r40 <- engine_rang_simultane_dh(L40)
verifier("(4.17) rangs connus, B = 40, extremes croises : k* = 1, taux 4/40, bornes Sc[1, ] et Sc[40, ]",
         identical(r40$k, 1L) && identical(r40$taux, 4 / 40) &&
           identical(r40$sim_bas, c(1, 1)) && identical(r40$sim_haut, c(40, 40)) &&
           identical(taux_417(L40, 1), 0.10) && identical(taux_417(L40, 2), 0.20))
verifier("(4.17) aucun k admissible : B = 10 (taux 2/10 a k = 1 sur colonnes alignees ; 4/10 sur extremes croises) -> k, taux et bornes NA",
         {
           a <- engine_rang_simultane_dh(cbind(1:10, 1:10) + 0)
           b <- engine_rang_simultane_dh(cbind(1:10, c(2, 1, 3:8, 10, 9)) + 0)
           all(vapply(list(a, b), function(r)
             identical(r$k, NA_integer_) && identical(r$taux, NA_real_) &&
               all(is.na(r$sim_bas)) && all(is.na(r$sim_haut)), logical(1))) &&
             taux_417(cbind(1:10, 1:10), 1) == 0.2
         })
# Ex aequo : trois lignes ex aequo au minimum de la colonne sortent toutes a
# k = 1 (valeur <= Sc[1, ]), avec la ligne du maximum : 4/40 ; a k = 2,
# Sc[2, ] vaut encore 1 et la ligne de 39 s'ajoute : 5/40.
L_ea <- cbind(c(1, 1, 1, 4:40)) + 0
r_ea <- engine_rang_simultane_dh(L_ea)
verifier("(4.17) ex aequo au minimum (trois lignes a 1, B = 40, T = 1) : toutes sortent a k = 1, k* = 1, taux 4/40",
         identical(r_ea$k, 1L) && identical(r_ea$taux, 4 / 40) &&
           identical(r_ea$sim_bas, 1) && identical(r_ea$sim_haut, 40) &&
           identical(taux_417(L_ea, 1), 0.10) && identical(taux_417(L_ea, 2), 5 / 40))
verifier("(4.17) ex aequo rendant k = 1 non admissible (cinq lignes a 1, B = 40) : taux 6/40 a k = 1, k* NA",
         {
           r <- engine_rang_simultane_dh(cbind(c(rep(1, 5), 6:40)) + 0)
           identical(r$k, NA_integer_) && identical(taux_417(cbind(c(rep(1, 5), 6:40)), 1), 6 / 40)
         })

# --- Bande ponctuelle sur une matrice jouet ----------------------------------
# 30 lignes deterministes, deux lignes non finies ecartees.
z_jouet <- sin(outer(1:30, 1:T1) * 0.7) * 2
z_jouet[c(5, 17), 2] <- c(NA, Inf)
e_jouet <- engine_enveloppe_spread(z_jouet, x)
L_jouet <- courbes(z_jouet)
verifier("Matrice jouet (30 lignes, 2 non finies) : B_eff = 28, bornes ponctuelles = quantiles 5 % et 95 % de type 7 recalcules en clair, x = sort(x), bande simultanee NA (B_eff < 500) avec motif",
         {
           bas <- apply(L_jouet, 2, q7, p = 0.05); haut <- apply(L_jouet, 2, q7, p = 0.95)
           identical(e_jouet$B_eff, 28L) && nrow(L_jouet) == 28L &&
             isTRUE(proche(e_jouet$bandes$bas, bas, rel = 1e-12)) &&
             isTRUE(proche(e_jouet$bandes$haut, haut, rel = 1e-12)) &&
             identical(e_jouet$bandes$x, sort(x)) &&
             all(is.na(e_jouet$bandes$sim_bas)) && all(is.na(e_jouet$bandes$sim_haut)) &&
             identical(e_jouet$k, NA_integer_) && is.na(e_jouet$taux_global_simultane) &&
             identical(e_jouet$motif, "moins de 500 replications retenues : bande simultanee non calculee")
         })
verifier("Matrice jouet : taux_global_ponctuel = proportion des lignes ayant une valeur strictement hors de [bas, haut]",
         {
           hors <- vapply(seq_len(nrow(L_jouet)), function(i)
             any(L_jouet[i, ] < e_jouet$bandes$bas | L_jouet[i, ] > e_jouet$bandes$haut), logical(1))
           identical(e_jouet$taux_global_ponctuel, mean(hors))
         })

# --- Cas reel, B = 599 : champ plots_data$spread_enveloppe -------------------
# B = 599 (et non 999) : ces assertions recalculent les bandes en clair sur les
# courbes obtenues (quantiles de type 7, k* par (4.17), boot::envelope,
# emboitement) et ne figent aucune valeur propre au tirage ; elles exigent
# seulement B_eff >= ENVELOPPE_QQ_B_MIN_SIM = 500 pour que la bande simultanee
# existe, avec une marge de 99 lignes au-dessus du seuil. La comparaison aux
# references .rds (B = 999 par construction) n'est plus faite ici : elle est
# portee par tests/test_reproductibilite.R, qui compare l'objet entier des
# sept cas (plots_data compris) a TOLERANCE (retrait de #561).
B_SPREAD <- 599L
rB <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                   B = B_SPREAD, seed = GRAINE, nature_donnees = "brutes",
                 date_reference = DATE_REFERENCE_TESTS)
eB <- rB$plots_data$spread_enveloppe
LB <- courbes(rB$bootstrap$z_boot)
verifier("plots_data$spread_enveloppe : suivi des trois champs de #305 en fin de plots_data, champs dans l'ordre du par. 1.5, constantes du QQ-plot, regle DH1997_4.17, motif NA",
         identical(tail(names(rB$plots_data), 6), c("qq_enveloppe", "spread_enveloppe", "sigma_usp_boot",
                                                       "regime_boot", "boot_reperes",
                                                       "enveloppes_regime")) &&
           identical(names(eB), c("bandes", "source", "B_eff", "niveau_ponctuel", "niveau_simultane",
                                    "k", "taux_global_ponctuel", "taux_global_simultane",
                                    "B_min_simultane", "regle_rang", "motif")) &&
           is.data.frame(eB$bandes) &&
           identical(names(eB$bandes), c("x", "bas", "haut", "sim_bas", "sim_haut")) &&
           identical(eB$source, "bootstrap") &&
           identical(eB$niveau_ponctuel, ENVELOPPE_QQ_NIVEAU) &&
           identical(eB$niveau_simultane, ENVELOPPE_QQ_NIVEAU) &&
           identical(eB$B_min_simultane, ENVELOPPE_QQ_B_MIN_SIM) &&
           identical(eB$regle_rang, "DH1997_4.17") && identical(eB$motif, NA_character_))
verifier("B = 599 : x des bandes identical() a spread_lisse$x ; B_eff = lignes finies de z_boot",
         identical(eB$bandes$x, rB$plots_data$spread_lisse$x) &&
           identical(eB$B_eff, nrow(LB)) && nrow(LB) == B_SPREAD)
verifier("B = 599 : bornes ponctuelles = quantiles de type 7 recalcules en clair sur les courbes simulees",
         isTRUE(proche(eB$bandes$bas, apply(LB, 2, q7, p = 0.05), rel = 1e-12)) &&
           isTRUE(proche(eB$bandes$haut, apply(LB, 2, q7, p = 0.95), rel = 1e-12)))
verifier(sprintf("B = 599 : k* (%s) = plus grand k de taux (4.17) <= 0,10, recalcule par les rangs ; taux a k* + 1 > 0,10 ; bornes Sc[k*, ] et Sc[B + 1 - k*, ]",
                 eB$k),
         {
           k <- eB$k; Sc <- apply(LB, 2, sort); B <- nrow(LB)
           is.integer(k) && identical(k, as.integer(k_etoile_417(LB))) &&
             identical(eB$taux_global_simultane, taux_417(LB, k)) &&
             taux_417(LB, k + 1L) > 0.10 &&
             identical(eB$bandes$sim_bas, Sc[k, ]) && identical(eB$bandes$sim_haut, Sc[B + 1L - k, ])
         })
if (requireNamespace("boot", quietly = TRUE)) {
  verifier("B = 599 : bornes simultanees identical() a celles de boot::envelope(level = c(0,90 ; 0,90)) (meme k*)",
           {
             ev <- boot::envelope(mat = LB, level = c(0.90, 0.90))
             identical(as.integer(ev$k.ov[1]), eB$k) &&
               identical(unname(ev$overall[2, ]), eB$bandes$sim_bas) &&
               identical(unname(ev$overall[1, ]), eB$bandes$sim_haut)
           })
} else cat("  [saute] paquet boot absent : comparaison a boot::envelope() non exercee.\n")
verifier("B = 599 : emboitement sim_bas <= bas <= haut <= sim_haut",
         with(eB$bandes, all(sim_bas <= bas) && all(bas <= haut) && all(haut <= sim_haut)))
verifier("Niveau fixe : alpha = 0,05 ne change pas spread_enveloppe (B = 99)",
         {
           ra <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                            B = 99, seed = GRAINE, nature_donnees = "brutes", alpha = 0.05,
                            date_reference = DATE_REFERENCE_TESTS)
           rb <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                            B = 99, seed = GRAINE, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           identical(ra$plots_data$spread_enveloppe, rb$plots_data$spread_enveloppe)
         })

# --- Aucun tirage -------------------------------------------------------------
verifier("engine_enveloppe_spread() et engine_plots_data() laissent .Random.seed intact et n'appellent pas engine_sous_graine()",
         {
           set.seed(7); avant <- .Random.seed
           engine_enveloppe_spread(rB$bootstrap$z_boot, x)
           engine_plots_data(f1, b199, prof1)
           identical(.Random.seed, avant) &&
             !any(grepl("engine_sous_graine", deparse(body(engine_enveloppe_spread)), fixed = TRUE)) &&
             !any(grepl("engine_sous_graine", deparse(body(engine_rang_simultane_dh)), fixed = TRUE))
         })

# --- Degenerescences -----------------------------------------------------------
pd10 <- engine_plots_data(f1, usp_bootstrap(f1, B = 10, seed = GRAINE), prof1)
verifier("B = 10 (B_eff < ENVELOPPE_QQ_B_MIN = 20) : quatre bornes NA, k et taux NA, motif",
         {
           e <- pd10$spread_enveloppe
           identical(ENVELOPPE_QQ_B_MIN, 20L) && identical(e$B_eff, 10L) &&
             all(is.na(unlist(e$bandes[c("bas", "haut", "sim_bas", "sim_haut")]))) &&
             identical(e$k, NA_integer_) && is.na(e$taux_global_ponctuel) &&
             is.na(e$taux_global_simultane) &&
             identical(e$motif, "moins de 20 replications retenues : enveloppe non disponible")
         })
verifier("B = 199 (20 <= B_eff < 500) : bande ponctuelle finie, simultanee NA, k NA, motif",
         {
           e <- pd199$spread_enveloppe
           identical(e$B_eff, 199L) && all(is.finite(e$bandes$bas)) && all(is.finite(e$bandes$haut)) &&
             all(is.na(e$bandes$sim_bas)) && all(is.na(e$bandes$sim_haut)) &&
             identical(e$k, NA_integer_) && is.finite(e$taux_global_ponctuel) &&
             identical(e$motif, "moins de 500 replications retenues : bande simultanee non calculee")
         })
verifier("Seuils sur les lignes de z_boot a B = 599 : B_eff = 19 -> tout NA ; 20 -> ponctuelle ; 499 -> ponctuelle seule ; 500 -> simultanee, k entier, motif NA",
         {
           zb <- rB$bootstrap$z_boot
           e19 <- engine_enveloppe_spread(zb[1:19, ], x); e20 <- engine_enveloppe_spread(zb[1:20, ], x)
           e499 <- engine_enveloppe_spread(zb[1:499, ], x); e500 <- engine_enveloppe_spread(zb[1:500, ], x)
           all(is.na(e19$bandes$bas)) && all(is.finite(e20$bandes$bas)) &&
             all(is.na(e20$bandes$sim_bas)) &&
             all(is.finite(e499$bandes$bas)) && all(is.na(e499$bandes$sim_bas)) &&
             identical(e499$k, NA_integer_) &&
             all(is.finite(e500$bandes$sim_bas)) && is.integer(e500$k) && e500$k >= 1L &&
             identical(e500$motif, NA_character_)
         })
verifier("Aucun k admissible a B_eff = 500 (60 lignes identiques de z_boot, a 1000 partout, ex aequo au maximum de chaque colonne : taux >= 60/500 a k = 1, lignes du minimum en plus) : bande ponctuelle seule, k NA, motif",
         {
           zb <- rB$bootstrap$z_boot[1:500, ]; zb[1:60, ] <- 1000
           e <- engine_enveloppe_spread(zb, x)
           identical(e$B_eff, 500L) && all(is.finite(e$bandes$bas)) &&
             all(is.na(e$bandes$sim_bas)) && all(is.na(e$bandes$sim_haut)) &&
             identical(e$k, NA_integer_) && is.na(e$taux_global_simultane) &&
             taux_417(courbes(zb), 1) >= 60 / 500 &&
             identical(e$motif, paste("aucun rang k admissible : taux de sortie (4.17) superieur a 0.10",
                                      "au rang k = 1 ; bande simultanee non disponible"))
         })
verifier("Lignes NA de z_boot ecartees du B effectif et des bandes",
         {
           zb <- rB$bootstrap$z_boot; zb[c(3, 50, 120), ] <- NA
           e <- engine_enveloppe_spread(zb, x); L <- courbes(zb)
           identical(e$B_eff, B_SPREAD - 3L) &&
             isTRUE(proche(e$bandes$bas, apply(L, 2, q7, p = 0.05), rel = 1e-12)) &&
             identical(e$k, as.integer(k_etoile_417(L)))
         })
verifier("z_boot absent : B_eff = 0, bornes NA, motif du seuil de 20",
         {
           e <- engine_enveloppe_spread(NULL, x)
           identical(e$B_eff, 0L) && all(is.na(e$bandes$bas)) &&
             identical(e$motif, "moins de 20 replications retenues : enveloppe non disponible")
         })
verifier("Volumes constants (usp_volumes_constants()) : bornes NA, k NA, B_eff = 0 (aucune courbe calculee), motif 'volumes constants : graphique dispersion-niveau sans objet' ; run_engine() a x constant pose le meme motif",
         {
           xc <- rep(100, T1)
           e <- engine_enveloppe_spread(rB$bootstrap$z_boot, xc)
           rc <- run_engine(xt = xc, yt = y, methode = "premium", segment = 1, annexe = "II",
                            B = 99, seed = GRAINE, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           motif <- "volumes constants : graphique dispersion-niveau sans objet"
           usp_volumes_constants(xc) && identical(e$motif, motif) && identical(e$B_eff, 0L) &&
             identical(rc$plots_data$spread_enveloppe$B_eff, 0L) &&
             all(is.na(unlist(e$bandes[c("bas", "haut", "sim_bas", "sim_haut")]))) &&
             identical(e$k, NA_integer_) && isTRUE(rc$ok) &&
             identical(rc$plots_data$spread_enveloppe$motif, motif)
         })

# --- Enveloppes conditionnelles au regime interieur de delta estime (#386) ------
# engine_enveloppes_regime() (forme d'architect, par. 5.1, criteres 8 et 9 ;
# ADR 0014 annote le 28/11/2026) : sous V1 et pour un objet anterieur, ni
# bande ni calcul, motif restitue ; sous V3b, seuils des deux fonctions
# d'enveloppe reemployees (ENVELOPPE_QQ_B_MIN = 20, ENVELOPPE_QQ_B_MIN_SIM =
# 500), par des objets bootstrap fictifs dont z_boot_regime est fait de lignes
# de z_boot (B = 599) ; bout en bout sur J2 a B = 99. Criteres 1 et 4 a 7 :
# test_enveloppe_qq.R. Chaque garde d'integrite a un cas negatif execute
# (regle Q-79-5).
.racine386 <- if (exists("RACINE", inherits = TRUE)) RACINE else
              if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."
J2_386 <- utils::read.csv(file.path(.racine386, "tests", "donnees", "donnees_ln_interieur.csv"))
x386 <- J2_386$xt; f386 <- usp_ajuster(x386, J2_386$yt)
theo386 <- function(fit) sort(stats::qqnorm(fit$z, plot.it = FALSE)$x)
MOTIF_NON_CONSERVE <- "tirages du regime interieur non conserves : enveloppe conditionnelle non disponible"
sans_bande <- function(er, motif) identical(er$motif, motif) && is.null(er$qq) && is.null(er$spread) &&
  identical(names(er), c("variante", "motif", "qq", "spread"))
verifier("#386 critere 8 : V1, J1 au bord (run_engine(), B = 599) : enveloppes_regime en dernier, variante V1, motif = motif_v1 ('delta estime au bord'), qq et spread NULL, enveloppes inconditionnelles presentes",
         {
           er <- rB$plots_data$enveloppes_regime
           identical(utils::tail(names(rB$plots_data), 1L), "enveloppes_regime") &&
             identical(er$variante, "V1") && is.null(rB$bootstrap$z_boot_regime) &&
             identical(rB$bootstrap$p_mc_regime$motif_v1, "delta estime au bord") &&
             sans_bande(er, rB$bootstrap$p_mc_regime$motif_v1) &&
             all(is.finite(rB$plots_data$spread_enveloppe$bandes$bas))
         })
verifier("#386 critere 8 : V1 a volumes constants et sous refit = FALSE (appels directs, B = 20) : variante V1, motif = motif_v1 tel quel, qq et spread NULL",
         {
           yc <- J2_386$yt; xc <- rep(100, length(yc)); fc <- usp_ajuster(xc, yc)
           bc <- usp_bootstrap(fc, B = 20, seed = GRAINE)
           bf <- usp_bootstrap(f386, B = 20, seed = GRAINE, refit = FALSE)
           ec <- engine_enveloppes_regime(bc, xc, theo386(fc))
           ef <- engine_enveloppes_regime(bf, x386, theo386(f386))
           identical(bc$p_mc_regime$motif_v1, "volumes constants : regime de delta non identifie") &&
             identical(bf$p_mc_regime$motif_v1, "refit = FALSE : delta** non reestime") &&
             identical(ec$variante, "V1") && sans_bande(ec, bc$p_mc_regime$motif_v1) &&
             identical(ef$variante, "V1") && sans_bande(ef, bf$p_mc_regime$motif_v1)
         })
verifier("#386 critere 8 : objet sans p_mc_regime (variante NA) ou V3b sans matrice : motif fixe 'regime_non_conserve', qq et spread NULL ; garde : la meme matrice sous V3b donne des bandes",
         {
           zb <- rB$bootstrap$z_boot
           e_sans <- engine_enveloppes_regime(list(z_boot = zb), x, theo386(f1))
           e_nul <- engine_enveloppes_regime(list(p_mc_regime = list(variante = "V3b"), z_boot_regime = NULL),
                                             x, theo386(f1))
           e_ok <- engine_enveloppes_regime(list(p_mc_regime = list(variante = "V3b"), z_boot_regime = zb),
                                            x, theo386(f1))
           identical(.engine_motif_enveloppe("regime_non_conserve"), MOTIF_NON_CONSERVE) &&
             !grepl("[^ -~]", MOTIF_NON_CONSERVE) &&
             identical(e_sans$variante, NA_character_) && sans_bande(e_sans, MOTIF_NON_CONSERVE) &&
             identical(e_nul$variante, "V3b") && sans_bande(e_nul, MOTIF_NON_CONSERVE) &&
             is.list(e_ok$qq) && is.list(e_ok$spread) && identical(e_ok$motif, NA_character_)
         })
# Objets fictifs sous V3b : n premieres lignes finies de z_boot (B = 599).
zf386 <- rB$bootstrap$z_boot[apply(is.finite(rB$bootstrap$z_boot), 1L, all), , drop = FALSE]
er_n <- function(n) engine_enveloppes_regime(
  list(p_mc_regime = list(variante = "V3b"), z_boot_regime = zf386[seq_len(n), , drop = FALSE]),
  x, theo386(f1))
bandes_qq <- function(er) er$qq$bandes[, c("bas", "haut", "sim_bas", "sim_haut")]
MOTIF_B_MIN <- "moins de 20 replications retenues : enveloppe non disponible"
MOTIF_B_MIN_SIM <- "moins de 500 replications retenues : bande simultanee non calculee"
verifier("#386 critere 9 : regime rare, 0 et 19 tirages retenus : aucune bande (QQ-plot et dispersion-niveau), motif du seuil de 20 dans qq et spread",
         nrow(zf386) >= 500L &&
           all(vapply(c(0L, 19L), function(n) {
             er <- er_n(n)
             identical(er$motif, NA_character_) && identical(er$qq$B_eff, n) &&
               all(is.na(unlist(bandes_qq(er)))) &&
               all(is.na(unlist(er$spread$bandes[c("bas", "haut", "sim_bas", "sim_haut")]))) &&
               identical(er$qq$motif, MOTIF_B_MIN) && identical(er$spread$motif, MOTIF_B_MIN)
           }, logical(1))))
verifier("#386 critere 9 : regime rare, 20, 49 et 499 tirages retenus : bande ponctuelle seule, motif du seuil de 500 ; sorties identical() aux appels directs",
         all(vapply(c(20L, 49L, 499L), function(n) {
           er <- er_n(n); Z <- zf386[seq_len(n), , drop = FALSE]
           b <- bandes_qq(er); s <- er$spread$bandes
           all(is.finite(b$bas)) && all(is.finite(b$haut)) && all(is.na(b$sim_bas)) && all(is.na(b$sim_haut)) &&
             all(is.finite(s$bas)) && all(is.na(s$sim_bas)) &&
             identical(er$qq$k, NA_integer_) && identical(er$spread$k, NA_integer_) &&
             identical(er$qq$motif, MOTIF_B_MIN_SIM) && identical(er$spread$motif, MOTIF_B_MIN_SIM) &&
             identical(er$spread, engine_enveloppe_spread(Z, x)) &&
             identical(unname(as.matrix(b)), unname(engine_enveloppe_qq(Z, T1)$bandes))
         }, logical(1))))
verifier("#386 critere 9 : 500 tirages retenus : bandes ponctuelle et simultanee (QQ-plot et dispersion-niveau), k entier, motifs NA",
         {
           er <- er_n(500L); b <- bandes_qq(er); s <- er$spread$bandes
           all(is.finite(unlist(b))) && all(is.finite(unlist(s[c("bas", "haut", "sim_bas", "sim_haut")]))) &&
             is.integer(er$qq$k) && er$qq$k >= 1L && is.integer(er$spread$k) && er$spread$k >= 1L &&
             identical(er$qq$motif, NA_character_) && identical(er$spread$motif, NA_character_)
         })
verifier("#386 critere 9, bout en bout : J2 a B = 99 (V3b) : 99 tirages retenus, z_boot_regime 99 x 8, bande ponctuelle seule et motif du seuil de 500",
         {
           b <- usp_bootstrap(f386, B = 99, seed = GRAINE)
           pd <- engine_plots_data(f386, b, usp_profil(f386)); er <- pd$enveloppes_regime
           identical(b$p_mc_regime$variante, "V3b") && identical(b$p_mc_regime$retenus, 99) &&
             identical(dim(b$z_boot_regime), c(99L, length(x386))) &&
             identical(er$variante, "V3b") && identical(er$motif, NA_character_) &&
             identical(er$qq$B_eff, 99L) && identical(er$spread$B_eff, 99L) &&
             all(is.finite(er$qq$bandes$bas)) && all(is.na(er$qq$bandes$sim_bas)) &&
             identical(er$qq$motif, MOTIF_B_MIN_SIM) && identical(er$spread$motif, MOTIF_B_MIN_SIM)
         })
verifier("#386 gardes d'integrite d'engine_enveloppes_regime() : theorique de longueur differente de x, z_boot_regime d'un nombre de colonnes different -> erreur ; garde : appel conforme sans erreur",
         {
           bo <- list(p_mc_regime = list(variante = "V3b"), z_boot_regime = zf386[1:30, ])
           err <- function(e) tryCatch({ e; FALSE }, error = function(c)
             grepl("^engine_enveloppes_regime\\(\\) : ", conditionMessage(c)))
           ok <- tryCatch({ engine_enveloppes_regime(bo, x, theo386(f1)); TRUE }, error = function(c) FALSE)
           bo2 <- bo; bo2$z_boot_regime <- bo2$z_boot_regime[, -1L]
           ok && err(engine_enveloppes_regime(bo, x, theo386(f1)[-1L])) &&
             err(engine_enveloppes_regime(bo2, x, theo386(f1)))
         })

# --- Affichage : plot_spread() (R/display_helpers.R) --------------------------
.racine306 <- if (exists("RACINE", inherits = TRUE)) RACINE else
              if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."
source(file.path(.racine306, "R", "display_helpers.R"), local = TRUE)
pdB <- rB$plots_data
forge_niveau <- function(pd, np, ns) {
  pd$spread_enveloppe$niveau_ponctuel <- np; pd$spread_enveloppe$niveau_simultane <- ns; pd
}
# Releve, en base R sur pdf(NULL), des libelles de legende, du sous-titre et
# de l'ordre des traces (polygones, points, lignes).
releve_base306 <- function(pd) {
  r <- new.env(); r$leg <- character(0); r$mt <- character(0); r$seq <- character(0)
  r$titres <- list()
  ns <- asNamespace("graphics")
  suppressMessages({
    # title() : titre et ligne de pose (NA : position par defaut), #392.
    trace("title", tracer = bquote(assign("titres", c(get("titres", envir = .(r)),
            list(list(main = main, line = line))), envir = .(r))), where = ns, print = FALSE)
    trace("legend", tracer = bquote(assign("leg", c(get("leg", envir = .(r)), legend), envir = .(r))),
          where = ns, print = FALSE)
    trace("mtext", tracer = bquote(assign("mt", c(get("mt", envir = .(r)), text), envir = .(r))),
          where = ns, print = FALSE)
    for (f in c("polygon", "points.default", "lines.default"))
      trace(f, tracer = bquote(assign("seq", c(get("seq", envir = .(r)), .(f)), envir = .(r))),
            where = ns, print = FALSE)
  })
  on.exit(suppressMessages(for (f in c("title", "legend", "mtext", "polygon", "points.default", "lines.default"))
    untrace(f, where = ns)))
  option <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  suppressWarnings(plot_spread(pd))
  as.list(r)
}
LIB_SIM90 <- "bande simultan\u00e9e 90 % (tous les points \u00e0 la fois)"
LIB_PONCT90 <- "bande ponctuelle 90 % (point par point)"
rbB <- releve_base306(pdB)
verifier("plot_spread(), base R, B = 599 : deux aplats (simultane puis ponctuel) traces avant le nuage et la courbe ; legende au niveau du moteur (90 %)",
         identical(rbB$seq[1:2], c("polygon", "polygon")) &&
           max(which(rbB$seq == "polygon")) < min(which(rbB$seq %in% c("points.default", "lines.default"))) &&
           identical(rbB$leg, c(LIB_SIM90, LIB_PONCT90)) &&
           identical(rbB$mt, sprintf("bootstrap param\u00e9trique ; bandes ponctuelle et simultan\u00e9e (k = %s sur %d r\u00e9plications)",
                                       pdB$spread_enveloppe$k, B_SPREAD)))
rb_95 <- releve_base306(forge_niveau(pdB, 0.80, 0.95))
verifier("plot_spread(), base R, niveaux forges (0,80 ponctuel ; 0,95 simultane) : legende lue dans niveau_*, aucun 90 %",
         identical(rb_95$leg, c("bande simultan\u00e9e 95 % (tous les points \u00e0 la fois)",
                                "bande ponctuelle 80 % (point par point)")) &&
           !any(grepl("90 %", rb_95$leg, fixed = TRUE)))
rb199 <- releve_base306(pd199)
verifier("plot_spread(), base R, B = 199 : un seul aplat (ponctuel), legende ponctuelle seule, sous-titre sur deux lignes (bandes tracees, puis motif du moteur seul)",
         sum(rb199$seq == "polygon") == 1L && identical(rb199$leg, LIB_PONCT90) &&
           identical(rb199$mt, c("bootstrap param\u00e9trique ; bande ponctuelle (199 r\u00e9plications)",
                                 "moins de 500 replications retenues : bande simultanee non calculee")))
# Titre : a la position par defaut quand le sous-titre tient sur une ligne ;
# pose a la ligne 2,2 quand un motif ajoute une seconde ligne au sous-titre,
# pour ne pas toucher la premiere (rendu a 560 x 330 px, #392).
verifier("plot_spread(), base R : titre « Dispersion-niveau » a la position par defaut avec un sous-titre d'une ligne (B = 599), pose par title(line = 2,2) avec un sous-titre de deux lignes (B = 199, motif)",
         identical(vapply(rbB$titres, function(t) t$main, ""), "Dispersion-niveau") &&
           is.na(rbB$titres[[1]]$line) &&
           identical(vapply(rb199$titres, function(t) t$main, ""), c("", "Dispersion-niveau")) &&
           identical(rb199$titres[[2]]$line, 2.2))
verifier("plot_spread(), base R, sans spread_enveloppe (objet anterieur a #306) et a volumes constants : aucun aplat ni legende, sans erreur",
         {
           pd_ancien <- pdB; pd_ancien$spread_enveloppe <- NULL
           pd_vc <- pdB; pd_vc$spread_enveloppe <- engine_enveloppe_spread(rB$bootstrap$z_boot, rep(100, T1))
           ra <- releve_base306(pd_ancien); rv <- releve_base306(pd_vc)
           !any(ra$seq == "polygon") && !length(ra$leg) && !length(ra$mt) &&
             !any(rv$seq == "polygon") && !length(rv$leg) &&
             any(grepl("volumes constants : graphique dispersion-niveau sans objet", rv$mt, fixed = TRUE))
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  construit306 <- function(pd) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    plotly::plotly_build(plot_spread(pd))$x
  }
  textes_ann <- function(b) vapply(b$layout$annotations, function(a) a$text, character(1))
  verifier("plot_spread(), plotly, B = 599 : aplats (traces remplies) avant la courbe et le nuage, annotations au niveau du moteur, sous-titre au titre",
           {
             b <- construit306(pdB)
             remplie <- vapply(b$data, function(d) identical(d$fill, "tonexty"), logical(1))
             mode <- vapply(b$data, function(d) if (is.null(d$mode)) "" else d$mode, character(1))
             sum(remplie) == 2L && max(which(remplie)) < min(which(mode %in% c("lines", "markers") & !remplie &
                                                                 vapply(b$data, function(d) !identical(d$line$width, 0), logical(1)))) &&
               identical(textes_ann(b), c(LIB_SIM90, LIB_PONCT90)) &&
               endsWith(b$layout$title$text,
                        sprintf("<br><sup>bootstrap param\u00e9trique ; bandes ponctuelle<br>et simultan\u00e9e (k = %s sur %d r\u00e9plications)</sup>",
                                pdB$spread_enveloppe$k, B_SPREAD)) &&
               # Marge haute pour la legende : meme etendue des ordonnees qu'en base R.
               identical(as.numeric(b$layout$yaxis$range), .spread_ylim(pdB, TRUE, TRUE)) &&
               b$layout$yaxis$range[2] > max(pdB$spread_enveloppe$bandes$sim_haut)
           })
  verifier("plot_spread(), plotly, niveaux forges (0,80 ; 0,95) : annotations lues dans niveau_*, aucun 90 %",
           {
             tx <- textes_ann(construit306(forge_niveau(pdB, 0.80, 0.95)))
             identical(tx, c("bande simultan\u00e9e 95 % (tous les points \u00e0 la fois)",
                             "bande ponctuelle 80 % (point par point)")) &&
               !any(grepl("90 %", tx, fixed = TRUE))
           })
  verifier("plot_spread(), plotly, B = 199 et objet sans spread_enveloppe : une bande puis aucune, sans erreur",
           {
             pd_ancien <- pdB; pd_ancien$spread_enveloppe <- NULL
             b1 <- construit306(pd199); b0 <- construit306(pd_ancien)
             sum(vapply(b1$data, function(d) identical(d$fill, "tonexty"), logical(1))) == 1L &&
               identical(textes_ann(b1), LIB_PONCT90) &&
               !any(vapply(b0$data, function(d) identical(d$fill, "tonexty"), logical(1))) &&
               !length(b0$layout$annotations) &&
               endsWith(b1$layout$title$text,
                        paste0("<br><sup>bootstrap param\u00e9trique ; bande ponctuelle (199 r\u00e9plications)</sup>",
                               "<br><sup>moins de 500 replications retenues : bande simultanee non calculee</sup>")) &&
               identical(b0$layout$title$text, "Dispersion-niveau (H2) \u2014 lissage local")
           })
} else cat("  [saute] plotly absent : branche plotly de plot_spread() non exercee (attendu en CI, issue #53).\n")

# --- Affichage des enveloppes conditionnelles au regime (#386, etape 6b) -------
# plot_spread() : forme d'architect, par. 3 et par. 5.2, criteres 12 a 14 ;
# decisions du mainteneur Q-S10-7 (a) et Q-S10-8 (a) ; relance d'app-review
# (majeur 1, majeur 1 bis : annotations empilees a pas fixe en pixels) et
# decision du mainteneur du 28/11/2026 (R1 : legende des contours sur une
# ligne ; R2 : libelle de conditionnement en sous-titre ; sous-titre plotly
# de quatre lignes quand le motif conditionnel est absent (B_eff >= 500) ou
# egal au motif inconditionnel (B < 500) ; six lignes quand B >= 500 et que
# moins de 500 tirages sont retenus au regime interieur, cas atteignable
# decrit avant le controle de la relance, majeur 1). Objets V3b fictifs : la
# sortie d'engine_enveloppes_regime() sur n lignes finies de z_boot (J1,
# B = 599 ; er_n() ci-dessus), posee dans plots_data de rB (V1). Releve en
# base R sur pdf(NULL) de chaque appel de plot.window() (etendue des axes),
# title(), mtext(), polygon(), lines.default(), points.default() et legend(),
# avec la valeur de ses arguments fournis. Chaque controle porte une garde
# contre la comparaison vide et un cas negatif execute (regle Q-79-5).
# Criteres 15 et 16 (aucun calcul, rapport fige) et QQ-plot :
# test_enveloppe_qq.R.
releve_appels386 <- function(trace_fn, pd) {
  r <- new.env(); r$a <- list(); ns <- asNamespace("graphics")
  fs <- c("plot.window", "title", "mtext", "polygon", "lines.default", "points.default", "legend")
  # Arguments formels fournis (non manquants), forces dans le cadre de la
  # fonction tracee, et ceux de ... par list(...).
  suppressMessages(for (g in fs) {
    fo <- setdiff(names(formals(get(g, envir = ns))), "...")
    dots <- "..." %in% names(formals(get(g, envir = ns)))
    trace(g, where = ns, print = FALSE, tracer = bquote({
      .v386 <- list()
      for (.n386 in .(fo))
        if (!eval(call("missing", as.name(.n386)))) .v386[[.n386]] <- get(.n386)
      if (.(dots)) .v386 <- c(.v386, list(...))
      assign("a", c(get("a", envir = .(r)), list(list(f = .(g), v = .v386))), envir = .(r))
    }))
  })
  on.exit(suppressMessages(for (g in fs) untrace(g, where = ns)))
  option <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  suppressWarnings(trace_fn(pd))
  r$a
}
appels386 <- function(rec, f) Filter(function(a) identical(a$f, f), rec)
rang386 <- function(rec, f) which(vapply(rec, function(a) identical(a$f, f), logical(1)))
avec_er386 <- function(pd, er) { pd$enveloppes_regime <- er; pd }
sans_er386 <- function(pd) { pd$enveloppes_regime <- NULL; pd }
TITRE386 <- "contours conditionnels au r\u00e9gime int\u00e9rieur de delta estim\u00e9"
LOI386 <- "(loi de r\u00e9f\u00e9rence des p Monte-Carlo)"
LEG386 <- "tirets : simultan\u00e9e 90 % ; pointill\u00e9s : ponctuelle 90 %"
LEG_PONCT386 <- "pointill\u00e9s : ponctuelle 90 %"
er500 <- er_n(500L); pd500 <- avec_er386(pdB, er500)
rs_sans <- releve_appels386(plot_spread, sans_er386(pdB))
rs500 <- releve_appels386(plot_spread, pd500)

verifier("#386 critere 12, plot_spread() base R : V1 (J1 au bord, motif dans l'objet) et variante NA : appels identical() a ceux d'un pd sans enveloppes_regime ; cas negatif : V3b (500 tirages) different",
         {
           er1 <- pdB$enveloppes_regime
           erna <- engine_enveloppes_regime(list(z_boot = rB$bootstrap$z_boot), x, theo386(f1))
           identical(er1$variante, "V1") && length(er1$motif) == 1L && !is.na(er1$motif) &&
             identical(erna$variante, NA_character_) &&
             length(appels386(rs_sans, "polygon")) == 2L && length(appels386(rs_sans, "lines.default")) == 1L &&
             identical(releve_appels386(plot_spread, pdB), rs_sans) &&
             identical(releve_appels386(plot_spread, avec_er386(pdB, erna)), rs_sans) &&
             !identical(rs500, rs_sans)
         })
verifier("#386 critere 13, plot_spread() base R, V3b (500 tirages) : deux aplats inchanges, quatre contours (lty 2 puis 3) aux bornes du moteur entre aplats et nuage, sous-titre (libelle, puis k, B_eff et loi), legende des contours sur une ligne a 90 %, etendue des ordonnees avec les contours et reserve de 0,75 (trois lignes de legende)",
         {
           s <- er500$spread$bandes; li <- appels386(rs500, "lines.default")
           cont <- Filter(function(a) !is.null(a$v$lty), li)
           mt <- appels386(rs500, "mtext")[[1]]$v$text; lg <- appels386(rs500, "legend")
           yl <- appels386(rs500, "plot.window")[[1]]$v$ylim
           cb <- c(sim = TRUE, ponct = TRUE)
           y0 <- range(c(pdB$spread$racine_abs_z, pdB$spread_lisse$y, unlist(pdB$spread_enveloppe$bandes[-1L]),
                         unlist(s[c("bas", "haut", "sim_bas", "sim_haut")])), na.rm = TRUE)
           all(is.finite(unlist(s[c("bas", "haut", "sim_bas", "sim_haut")]))) && is.integer(er500$spread$k) &&
             identical(appels386(rs500, "polygon"), appels386(rs_sans, "polygon")) &&
             length(li) == 5L && length(cont) == 4L &&
             identical(vapply(cont, function(a) as.integer(a$v$lty), 1L), c(2L, 2L, 3L, 3L)) &&
             all(vapply(cont, function(a) identical(a$v$x, s$x), NA)) &&
             identical(lapply(cont, function(a) a$v$y), list(s$sim_bas, s$sim_haut, s$bas, s$haut)) &&
             min(rang386(rs500, "lines.default")) > max(rang386(rs500, "polygon")) &&
             rang386(rs500, "lines.default")[4L] < min(rang386(rs500, "points.default")) &&
             identical(mt, c(.spread_sous_titre(pdB), TITRE386,
                             paste(sprintf("k = %d sur 500 tirages retenus", er500$spread$k), LOI386))) &&
             length(lg) == 2L && identical(lg[[2]]$v$legend, LEG386) && is.null(lg[[2]]$v$lty) &&
             identical(yl, .spread_ylim(pdB, TRUE, TRUE, er500$spread, cb)) &&
             isTRUE(all.equal(yl, c(y0[1], y0[2] + 0.75 * diff(y0)))) &&
             !identical(yl, .spread_ylim(pdB, TRUE, TRUE))
         })
verifier("#386 critere 13, cas negatifs : k, B_eff et niveaux forges dans enveloppes_regime$spread (k 5, B_eff 777, 0,80 ; 0,95) restitues ; aucun 90 % dans la legende des contours",
         {
           er <- er500; er$spread$k <- 5L; er$spread$B_eff <- 777L
           er$spread$niveau_ponctuel <- 0.80; er$spread$niveau_simultane <- 0.95
           r <- releve_appels386(plot_spread, avec_er386(pdB, er))
           lg <- appels386(r, "legend")[[2]]$v$legend; mt <- appels386(r, "mtext")[[1]]$v$text
           identical(lg, "tirets : simultan\u00e9e 95 % ; pointill\u00e9s : ponctuelle 80 %") &&
             !any(grepl("90 %", lg, fixed = TRUE)) &&
             identical(mt[length(mt)], paste("k = 5 sur 777 tirages retenus", LOI386))
         })
verifier("#386 critere 14, plot_spread() base R : 499 tirages retenus (enveloppe inconditionnelle sans motif) -> deux contours pointilles seuls, legende ponctuelle seule, motif du seuil de 500 ecrit ; 19 -> aucun contour, une seule legende, motif du seuil de 20",
         {
           r499 <- releve_appels386(plot_spread, avec_er386(pdB, er_n(499L)))
           r19 <- releve_appels386(plot_spread, avec_er386(pdB, er_n(19L)))
           c499 <- Filter(function(a) !is.null(a$v$lty), appels386(r499, "lines.default"))
           m499 <- appels386(r499, "mtext")[[1]]$v$text; m19 <- appels386(r19, "mtext")[[1]]$v$text
           st <- .spread_sous_titre(pdB)
           is.na(pdB$spread_enveloppe$motif) &&
             length(c499) == 2L && identical(vapply(c499, function(a) as.integer(a$v$lty), 1L), c(3L, 3L)) &&
             identical(appels386(r499, "legend")[[2]]$v$legend, LEG_PONCT386) &&
             identical(m499, c(st, TITRE386, paste("499 tirages retenus", LOI386),
                               paste("enveloppe conditionnelle : moins de 500 replications retenues :",
                                     "bande simultanee non calculee"))) &&
             length(appels386(r19, "lines.default")) == 1L && length(appels386(r19, "legend")) == 1L &&
             identical(m19, c(st, TITRE386, "aucun contour (19 tirages retenus)",
                              paste("enveloppe conditionnelle : moins de 20 replications retenues :",
                                    "enveloppe non disponible")))
         })

# Relance d'app-review, majeur 1, et decision du mainteneur du 28/11/2026 :
# a B < 500 (J2, B = 99, bout en bout), le motif conditionnel est celui de
# l'enveloppe inconditionnelle (meme seuil de 500) et n'est pas repete ; le
# sous-titre plotly de plot_spread() (elements replies par .coupe_mots(),
# comme dans plot_spread()) tient en quatre lignes (inconditionnel : deux ;
# conditionnel : libelle, puis k, B_eff et loi), comme sur l'objet V3b a 500
# tirages ; la legende des contours tient sur une ligne. Les trois lignes
# visees ne sont pas atteignables avec ces textes : le libelle de
# conditionnement (58 caracteres) et la ligne "k = 7 sur 999 tirages retenus
# (loi de reference des p Monte-Carlo)" (66) occupent chacun une ligne de 66
# caracteres. Cas negatif : un champ motif inconditionnel different fait
# ecrire le motif conditionnel, et le sous-titre passe a six lignes (motif
# replie en deux) ; le compte ne vient donc pas d'un texte absent.
# Ce cas n'est pas seulement forge : il est atteignable par le mecanisme de
# usp_bootstrap() (V3b). A B >= 500, l'enveloppe inconditionnelle peut
# porter B_eff >= 500 (motif NA) alors que le flux du regime interieur
# s'arrete au plafond B_max = FACTEUR_B_MAX_REGIME (B + 1) = 25 (B + 1)
# tirages avec moins de 500 tirages retenus (probabilite du regime interieur
# sous le modele ajuste inferieure a 500 / (25 (B + 1)), environ 2 % a
# B = 999) : le motif conditionnel du seuil de 500 est alors ecrit et le
# sous-titre plotly de plot_spread() tient en six lignes (hauteur du
# graphique 330 px). Sous-titre de six lignes accepte par le mainteneur le
# 28/11/2026 au titre du visa de session, a reconfirmer.
b99_386 <- usp_bootstrap(f386, B = 99, seed = GRAINE)
pd99_386 <- engine_plots_data(f386, b99_386, usp_profil(f386))
lignes_plotly386 <- function(pd) .nb_lignes(.coupe_mots(c(.spread_sous_titre(pd), .cond_sous_titre(pd, "spread"))))
verifier("#386 relance (majeur 1), plot_spread() : J2 a B = 99 (V3b) : motif conditionnel egal au motif inconditionnel non repete, sous-titre plotly de 4 lignes ; V3b a 500 tirages : 4 lignes ; legende des contours d'une ligne ; cas negatif : motif inconditionnel force different -> motif conditionnel ecrit (replie en deux lignes), 6 lignes",
         {
           e <- pd99_386$enveloppes_regime$spread
           p_di <- pd99_386; p_di$spread_enveloppe$motif <- "autre motif"
           identical(pd99_386$enveloppes_regime$variante, "V3b") && identical(e$B_eff, 99L) &&
             identical(e$motif, pd99_386$spread_enveloppe$motif) && !is.na(e$motif) &&
             identical(.cond_sous_titre(pd99_386, "spread"), c(TITRE386, paste("99 tirages retenus", LOI386))) &&
             lignes_plotly386(pd99_386) == 4L && lignes_plotly386(pd500) == 4L &&
             .nb_lignes(.cond_legende(er500$spread, c(sim = TRUE, ponct = TRUE))) == 1L &&
             identical(.cond_legende(er500$spread, c(sim = TRUE, ponct = TRUE)), LEG386) &&
             identical(.cond_legende(e, c(sim = FALSE, ponct = TRUE)), LEG_PONCT386) &&
             identical(.cond_sous_titre(p_di, "spread"),
                       c(TITRE386, paste("99 tirages retenus", LOI386),
                         paste("enveloppe conditionnelle :", e$motif))) &&
             lignes_plotly386(p_di) == 6L
         })
# Majeur 1 bis : .annotation_empilee() pose chaque annotation a y = 0,99 au
# papier et la decale de 16 px par ligne des precedentes (pas fixe, sans lien
# avec la hauteur de la zone de trace) ; une annotation de deux lignes
# (<br>) decale la suivante de 32 px. Cas negatif : l'ancien pas relatif
# (0,92 au papier) n'est plus produit.
verifier("#386 relance (majeur 1 bis) : .annotation_empilee() -> y = 0,99 pour toutes, yshift 0, -16, -48 (une annotation de deux lignes entre les deux dernieres) ; aucun y a 0,92",
         {
           a <- .annotation_empilee(list(), "un", COUL$env_sim)
           a <- .annotation_empilee(a, "deux<br>lignes", COUL$env)
           a <- .annotation_empilee(a, "trois", COUL$fond)
           identical(vapply(a, function(z) z$y, 1), c(0.99, 0.99, 0.99)) &&
             identical(vapply(a, function(z) z$yshift, 1), c(0, -16, -48)) &&
             identical(vapply(a, function(z) z$bgcolor, ""), c(COUL$env_sim, COUL$env, COUL$fond)) &&
             !any(vapply(a, function(z) identical(z$y, 0.92), NA))
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  construit386 <- function(pd) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    plotly::plotly_build(plot_spread(pd))$x
  }
  proj386 <- function(b) list(
    data = lapply(b$data, function(t) t[intersect(c("type", "mode", "x", "y", "fill", "fillcolor",
                                                    "line", "marker", "hoverinfo"), names(t))]),
    layout = b$layout[intersect(c("title", "margin", "annotations", "xaxis", "yaxis"), names(b$layout))])
  pointilles386 <- function(b, dash) Filter(function(t) identical(t$line$dash, dash), b$data)
  plat386 <- function(t) gsub("<br>", " ", gsub("</?sup>", "", t), fixed = TRUE)
  textes_ann386 <- function(b) vapply(b$layout$annotations, function(a) a$text, character(1))
  verifier("#386 criteres 12 et 13, plot_spread() plotly : V1 (J1) identique a l'objet sans l'element ; V3b (500 tirages) : memes traces remplies, deux contours dash et deux dot aux bornes du moteur, sous-titre (libelle, puis k, B_eff et loi), annotations (deux aplats, une ligne de contours) a y = 0,99 decalees de 0, 16 et 32 px, etendue des ordonnees de la base R",
           {
             b1 <- construit386(pdB); b1s <- construit386(sans_er386(pdB))
             b5 <- construit386(pd500); s <- er500$spread$bandes
             remplies <- function(b) Filter(function(t) identical(t$fill, "tonexty"), b$data)
             an <- b5$layout$annotations
             length(b1$data) > 0L && identical(proj386(b1), proj386(b1s)) &&
               !identical(proj386(b5), proj386(b1s)) &&
               length(remplies(b5)) == 2L && identical(remplies(b5), remplies(b1s)) &&
               identical(lapply(pointilles386(b5, "dash"), function(t) as.numeric(t$y)), list(s$sim_bas, s$sim_haut)) &&
               identical(lapply(pointilles386(b5, "dot"), function(t) as.numeric(t$y)), list(s$bas, s$haut)) &&
               grepl(paste(TITRE386, sprintf("k = %d sur 500 tirages retenus", er500$spread$k), LOI386),
                     plat386(b5$layout$title$text), fixed = TRUE) &&
               identical(textes_ann386(b5)[3], LEG386) && length(an) == 3L &&
               identical(vapply(an, function(a) as.numeric(a$y), 1), rep(0.99, 3L)) &&
               identical(vapply(an, function(a) as.numeric(a$yshift), 1), c(0, -16, -32)) &&
               identical(as.numeric(b5$layout$yaxis$range),
                         .spread_ylim(pdB, TRUE, TRUE, er500$spread, c(sim = TRUE, ponct = TRUE)))
           })
  verifier("#386 criteres 13 et 14, relance (majeur 1), plot_spread() plotly : niveaux forges (0,80 ; 0,95) restitues sans 90 % ; 499 tirages : deux contours dot seuls et motif ; 19 : aucun contour, motif ; J2 a B = 99 : quatre lignes de <sup> au titre",
           {
             er <- er500; er$spread$niveau_ponctuel <- 0.80; er$spread$niveau_simultane <- 0.95
             tx <- utils::tail(textes_ann386(construit386(avec_er386(pdB, er))), 1L)
             b499 <- construit386(avec_er386(pdB, er_n(499L))); b19 <- construit386(avec_er386(pdB, er_n(19L)))
             t99 <- construit386(pd99_386)$layout$title$text
             sup <- sub("^[^<]*<br>", "", t99)
             identical(tx, "tirets : simultan\u00e9e 95 % ; pointill\u00e9s : ponctuelle 80 %") &&
               length(pointilles386(b499, "dash")) == 0L && length(pointilles386(b499, "dot")) == 2L &&
               grepl("enveloppe conditionnelle : moins de 500 replications retenues",
                     plat386(b499$layout$title$text), fixed = TRUE) &&
               length(pointilles386(b19, "dash")) == 0L && length(pointilles386(b19, "dot")) == 0L &&
               grepl("aucun contour (19 tirages retenus)", plat386(b19$layout$title$text), fixed = TRUE) &&
               .nb_lignes(sup) == 4L
           })
} else cat("  [saute] plotly absent : branche plotly des contours conditionnels de plot_spread() non exercee (#386, attendu en CI).\n")

fin_fichier()
