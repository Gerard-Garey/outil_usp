###############################################################################
#  tests/unitaires/test_enveloppe_qq.R  --  ENVELOPPE DU QQ-PLOT SOUS LE
#  MODELE AJUSTE (issue #47, note d'actuary du 28/09/2026, par. 2 et 4,
#  tests (i) a (vii) ; decisions du mainteneur du 28/09/2026 : option A,
#  deux bandes, niveau fixe de 90 %)
#
#  Champ z_boot de usp_bootstrap(), engine_enveloppe_qq(), colonnes env_bas,
#  env_haut, env_sim_bas, env_sim_haut de plots_data$qqnorm et champ
#  plots_data$qq_enveloppe de engine_plots_data(), retrait de
#  SEED_ENVELOPPE_QQ et de metadata$seed_enveloppe_qq.
#  Issue #385 (option (a), decisions du mainteneur du 28/10/2026) : rang k*
#  de la bande simultanee selon l'eq. (4.17) de Davison et Hinkley (1997)
#  (engine_rang_simultane_dh() sur les lignes de S), champs regle_rang et
#  motif de plots_data$qq_enveloppe, cas k* NA (aucun rang admissible) et
#  sous-titre du QQ-plot (.qq_sous_titre(), R/display_helpers.R), qui
#  restitue le motif du moteur.
#  References independantes :
#    - residus reajustes recalcules replication par replication sous la meme
#      graine (usp_simuler(), usp_ajuster_rapide() ou usp_noyau()) ;
#    - quantiles et taux de sortie recalcules a la main a partir de z_boot ;
#    - taux (4.17) recalcule par les rangs "min" et "max" de rank(), sans
#      balayage des bornes ;
#    - valeurs de boot::envelope() 1.3.30 ecrites en dur (k.ov = (7, 993),
#      err.ov[2] = 0,092 et 0,090 sur les references premium et
#      premium_interieur ; provenance : tests/unitaires/generer_valeurs_externes.R),
#      et comparaison directe si le paquet boot est installe.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_enveloppe_qq.R")

# J1 : jeu de test du depot (tests/donnees/donnees_ln.csv)
x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
GRAINE <- 20260831
f1 <- usp_ajuster(x, y); T1 <- length(x)
prof1 <- usp_profil(f1)

# Statistiques d'ordre des lignes entierement finies, et taux de sortie
# stricte d'une bande (recalcul independant de engine_enveloppe_qq()).
ordres <- function(zb) t(apply(zb[apply(is.finite(zb), 1, all), , drop = FALSE], 1, sort))
taux_sortie <- function(S, bas, haut) {
  hors <- vapply(seq_len(nrow(S)), function(i) any(S[i, ] < bas | S[i, ] > haut), logical(1))
  mean(hors)
}
# Taux de sortie de l'eq. (4.17) au rang k, ecriture independante de
# engine_rang_simultane_dh() : une ligne sort au rang k si, dans une colonne,
# son rang "min" est <= k ou son rang "max" est >= B + 1 - k.
taux_417 <- function(S, k) {
  B <- nrow(S)
  rmin <- apply(S, 2, rank, ties.method = "min")
  rmax <- apply(S, 2, rank, ties.method = "max")
  m <- pmin(apply(rmin, 1, min), B + 1 - apply(rmax, 1, max))
  mean(m <= k)
}

# --- (i) z_boot : dimension B x T, lignes retenues, valeurs ---------------
b199 <- usp_bootstrap(f1, B = 199, seed = GRAINE)
# z_boot n'est plus le dernier champ depuis #240 : p_mc_regime le suit.
verifier("(i) usp_bootstrap() : z_boot matrice B x T, apres n_echec_restreint, suivi de p_mc_regime (#240), p_min_mc (#125), stats_boot (#297) et z_boot_regime (#386)",
         is.matrix(b199$z_boot) && identical(dim(b199$z_boot), c(199L, T1)) &&
           is.double(b199$z_boot) &&
           identical(tail(names(b199), 6),
                     c("n_echec_restreint", "z_boot", "p_mc_regime", "p_min_mc", "stats_boot",
                       "z_boot_regime")))
verifier("(i) z_boot : lignes finies en nombre egal au B effectif de AD (statistique toujours finie)",
         sum(apply(is.finite(b199$z_boot), 1, all)) == b199$B_effectif[["AD"]] &&
           all(apply(is.finite(b199$z_boot), 1, all) | apply(is.na(b199$z_boot), 1, all)))
verifier("(i) z_boot : lignes 1 a 5 = residus reajustes recalcules sous la meme graine (usp_ajuster_rapide())",
         {
           z_ref <- engine_sous_graine(GRAINE, t(vapply(1:5, function(b) {
             yb <- usp_simuler(f1)
             usp_ajuster_rapide(x, yb, f1$delta, f1$gamma)$z
           }, numeric(T1))))
           identical(b199$z_boot[1:5, ], z_ref)
         })
verifier("(i) refit = FALSE : lignes de z_boot = residus de usp_noyau() aux parametres ajustes",
         {
           b_nr <- usp_bootstrap(f1, B = 20, seed = GRAINE, refit = FALSE)
           z_ref <- engine_sous_graine(GRAINE, t(vapply(1:20, function(b) {
             yb <- usp_simuler(f1)
             usp_noyau(f1$delta, f1$gamma, x, yb, f1$xbar)$z
           }, numeric(T1))))
           identical(dim(b_nr$z_boot), c(20L, T1)) && identical(b_nr$z_boot, z_ref)
         })
verifier("(i) echec reel du reajustement de la replication 3 (usp_ajuster_rapide() remplace localement) : ligne 3 de z_boot NA, autres identiques au bootstrap ordinaire, B_eff = B - 1",
         {
           # Copie locale de usp_bootstrap() dont l'environnement masque
           # usp_ajuster_rapide() par une version qui echoue au 3e appel ;
           # le moteur n'est pas modifie. L'echec intervient apres
           # usp_simuler() : les tirages des autres replications sont les memes.
           env_echec <- new.env(parent = environment(usp_bootstrap))
           env_echec$n_appels <- 0L
           env_echec$usp_ajuster_rapide <- function(...) {
             env_echec$n_appels <- env_echec$n_appels + 1L
             if (env_echec$n_appels == 3L) stop("echec simule")
             get("usp_ajuster_rapide", envir = environment(usp_bootstrap))(...)
           }
           boot_echec <- usp_bootstrap; environment(boot_echec) <- env_echec
           b_e <- boot_echec(f1, B = 30, seed = GRAINE)
           b_o <- usp_bootstrap(f1, B = 30, seed = GRAINE)
           e <- engine_enveloppe_qq(b_e$z_boot, T1)
           env_echec$n_appels == 30L &&
             all(is.na(b_e$z_boot[3, ])) && all(is.finite(b_e$z_boot[-3, ])) &&
             identical(b_e$z_boot[-3, ], b_o$z_boot[-3, ]) &&
             identical(e$info$B_eff, 29L)
         })
verifier("(i) engine_enveloppe_qq() : lignes NA ecartees du B effectif et des bandes",
         {
           zb <- b199$z_boot; zb[c(3, 50, 120), ] <- NA
           e <- engine_enveloppe_qq(zb, T1)
           S <- ordres(zb)
           q <- apply(S, 2, stats::quantile, probs = c(0.05, 0.95), type = 7, names = FALSE)
           e$info$B_eff == 196L && nrow(S) == 196L &&
             identical(unname(e$bandes[, "bas"]), q[1, ]) && identical(unname(e$bandes[, "haut"]), q[2, ])
         })

# --- (ii) enveloppe recalculable depuis res$bootstrap$z_boot --------------
r1 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                 B = 199, seed = GRAINE, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("(ii) env_bas / env_haut = quantiles 5 % et 95 % (type 7) des colonnes triees de z_boot, apres order(order(theorique))",
         {
           S <- ordres(r1$bootstrap$z_boot)
           q <- apply(S, 2, stats::quantile, probs = c(0.05, 0.95), type = 7, names = FALSE)
           d <- r1$plots_data$qqnorm; o <- order(order(d$theorique))
           identical(d$env_bas, q[1, o]) && identical(d$env_haut, q[2, o])
         })
verifier("(ii) B = 199 (B_eff < ENVELOPPE_QQ_B_MIN_SIM = 500) : env_sim_bas / env_sim_haut NA, k NA, taux simultane NA",
         {
           d <- r1$plots_data$qqnorm; e <- r1$plots_data$qq_enveloppe
           identical(ENVELOPPE_QQ_B_MIN_SIM, 500L) &&
             all(is.na(d$env_sim_bas)) && all(is.na(d$env_sim_haut)) &&
             identical(e$k, NA_integer_) && is.na(e$taux_global_simultane) &&
             identical(e$B_eff, 199L) && is.finite(e$taux_global_ponctuel) &&
             identical(e$motif, "moins de 500 replications retenues : bande simultanee non calculee")
         })
verifier("(ii) plots_data$qq_enveloppe : champs, source, B_eff, niveaux fixes, seuil, regle DH1997_4.17 (#385), taux ponctuel recalcule ; suivi de spread_enveloppe (#306) puis des trois champs de #305 en fin de plots_data",
         {
           e <- r1$plots_data$qq_enveloppe
           S <- ordres(r1$bootstrap$z_boot)
           d <- r1$plots_data$qqnorm; o <- order(d$theorique)
           identical(names(e), c("source", "B_eff", "niveau_ponctuel", "niveau_simultane", "k",
                                 "taux_global_ponctuel", "taux_global_simultane",
                                 "B_min_simultane", "regle_rang", "motif")) &&
             identical(e$regle_rang, "DH1997_4.17") &&
             identical(e$source, "bootstrap") && identical(e$B_eff, nrow(S)) &&
             identical(e$niveau_ponctuel, 0.90) && identical(e$niveau_simultane, 0.90) &&
             identical(e$B_min_simultane, ENVELOPPE_QQ_B_MIN_SIM) &&
             isTRUE(all.equal(e$taux_global_ponctuel, taux_sortie(S, d$env_bas[o], d$env_haut[o]),
                              tolerance = 0)) &&
             identical(tail(names(r1$plots_data), 6), c("qq_enveloppe", "spread_enveloppe", "sigma_usp_boot",
                                                       "regime_boot", "boot_reperes",
                                                       "enveloppes_regime")) &&
             identical(names(d), c("theorique", "empirique", "env_bas", "env_haut",
                                   "env_sim_bas", "env_sim_haut"))
         })
# Bande simultanee : run_engine() a B = 999 (B_eff >= 500).
r999 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                   B = 999, seed = GRAINE, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("(ii) B = 999 : env_sim_bas / env_sim_haut = k*-iemes plus petite et plus grande valeurs de chaque colonne, apres order(order(theorique))",
         {
           S <- ordres(r999$bootstrap$z_boot); Sc <- apply(S, 2, sort)
           k <- r999$plots_data$qq_enveloppe$k; n <- nrow(S)
           d <- r999$plots_data$qqnorm; o <- order(order(d$theorique))
           is.integer(k) && k >= 1L && n >= ENVELOPPE_QQ_B_MIN_SIM &&
             identical(d$env_sim_bas, Sc[k, o]) && identical(d$env_sim_haut, Sc[n + 1L - k, o])
         })
verifier("(ii) B = 999 : taux_global_simultane = taux (4.17) recalcule par les rangs sur les lignes de S au rang k ; motif NA, regle DH1997_4.17",
         {
           e <- r999$plots_data$qq_enveloppe
           S <- ordres(r999$bootstrap$z_boot)
           isTRUE(all.equal(e$taux_global_simultane, taux_417(S, e$k), tolerance = 0)) &&
             identical(e$motif, NA_character_) && identical(e$regle_rang, "DH1997_4.17")
         })
verifier("(ii) niveau fixe : alpha = 0,05 ne change ni les bandes ni qq_enveloppe",
         {
           r1a <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                             B = 199, seed = GRAINE, nature_donnees = "brutes", alpha = 0.05,
                             date_reference = DATE_REFERENCE_TESTS)
           identical(r1a$plots_data$qqnorm, r1$plots_data$qqnorm) &&
             identical(r1a$plots_data$qq_enveloppe, r1$plots_data$qq_enveloppe)
         })

# --- (iii) et (iv) : maximalite de k* et emboitement, B = 999 -------------
b999 <- r999$bootstrap
e999 <- engine_enveloppe_qq(b999$z_boot, T1)
S999 <- ordres(b999$z_boot); Sc999 <- apply(S999, 2, sort); n999 <- nrow(S999)
verifier("(iii) maximalite de k* (B = 999) selon l'eq. (4.17) : taux (4.17) <= 0,10 a k*, > 0,10 a k* + 1 (recalcul par les rangs) ; k* = 7",
         {
           k <- e999$info$k
           t_k <- taux_417(S999, k); t_k1 <- taux_417(S999, k + 1L)
           identical(k, 7L) && t_k <= 0.10 && t_k1 > 0.10 &&
             isTRUE(all.equal(e999$info$taux_global_simultane, t_k, tolerance = 0)) &&
             identical(unname(e999$bandes[, "sim_bas"]), Sc999[k, ]) &&
             identical(unname(e999$bandes[, "sim_haut"]), Sc999[n999 + 1L - k, ])
         })
verifier("(iii) k* = celui de engine_rang_simultane_dh() sur les lignes de S (bornes identical())",
         {
           r <- engine_rang_simultane_dh(S999)
           identical(e999$info$k, r$k) && identical(e999$info$taux_global_simultane, r$taux) &&
             identical(unname(e999$bandes[, "sim_bas"]), r$sim_bas) &&
             identical(unname(e999$bandes[, "sim_haut"]), r$sim_haut)
         })
verifier("(iii) regle anterieure a #385 (sortie stricte de la bande de toutes les lignes) : elle admettait k* + 1, au taux (4.17) de k* (aucun ex aequo dans S)",
         {
           k <- e999$info$k
           t_strict <- function(kk) taux_sortie(S999, Sc999[kk, ], Sc999[n999 + 1L - kk, ])
           !any(apply(S999, 2, anyDuplicated) > 0L) &&
             t_strict(k + 1L) <= 0.10 && t_strict(k + 2L) > 0.10 &&
             identical(t_strict(k + 1L), taux_417(S999, k)) &&
             t_strict(1L) == 0 && taux_417(S999, 1L) > 0
         })
# Cas k* NA (#385, T >= 26, B_eff = 500) : S construite, colonne j =
# 1000 j + rang, rangs decales circulairement d'une colonne a l'autre
# (rang ((i - (2j - 1)) mod 500) + 1 a la ligne i) : le minimum de la
# colonne j est a la ligne 2j - 1, son maximum a la ligne 2j - 2 (500 pour
# j = 1), toutes distinctes. A k = 1, 2T lignes sortent : 52/500 > 0,10 a
# T = 26 (k* NA), 50/500 = 0,10 a T = 25 (k = 1 admissible). Les lignes de
# z_boot sont passees en ordre decroissant : engine_enveloppe_qq() les trie.
S_construite <- function(T, B = 500L)
  vapply(seq_len(T), function(j) 1000 * j + ((seq_len(B) - (2L * j - 1L)) %% B) + 1, numeric(B))
verifier("(iii) k* NA atteignable (#385) : T = 26, B_eff = 500, 52 lignes sortent a k = 1 -> bornes simultanees NA, k et taux NA, bande ponctuelle finie, motif 'aucun rang k admissible' ; T = 25 : k* = 1, taux 0,10",
         {
           S26 <- S_construite(26L); S25 <- S_construite(25L)
           e26 <- engine_enveloppe_qq(S26[, 26:1], 26L); e25 <- engine_enveloppe_qq(S25[, 25:1], 25L)
           identical(taux_417(S26, 1L), 52 / 500) && identical(taux_417(S25, 1L), 0.10) &&
             identical(e26$info$B_eff, 500L) && identical(e26$info$k, NA_integer_) &&
             identical(e26$info$taux_global_simultane, NA_real_) &&
             all(is.na(e26$bandes[, c("sim_bas", "sim_haut")])) &&
             all(is.finite(e26$bandes[, c("bas", "haut")])) &&
             is.finite(e26$info$taux_global_ponctuel) &&
             identical(e26$info$motif,
                       paste("aucun rang k admissible : taux de sortie (4.17) superieur a 0.10",
                             "au rang k = 1 ; bande simultanee non disponible")) &&
             identical(e26$info$regle_rang, "DH1997_4.17") &&
             identical(e25$info$k, 1L) && identical(e25$info$taux_global_simultane, 0.10) &&
             identical(e25$info$motif, NA_character_) &&
             identical(unname(e25$bandes[, "sim_bas"]), apply(S25, 2, min)) &&
             identical(unname(e25$bandes[, "sim_haut"]), apply(S25, 2, max))
         })
verifier("(iv) emboitement env_sim_bas <= env_bas <= env_haut <= env_sim_haut quand 2 k* < 0,05 (B_eff + 1)",
         {
           k <- e999$info$k; b <- e999$bandes
           2 * k < 0.05 * (e999$info$B_eff + 1) &&
             all(b[, "sim_bas"] <= b[, "bas"]) && all(b[, "bas"] <= b[, "haut"]) &&
             all(b[, "haut"] <= b[, "sim_haut"])
         })

# --- (v) degenerescence -----------------------------------------------------
# run_engine() refuse B < B_MIN_USAGE : appel direct de engine_plots_data().
pd10 <- engine_plots_data(f1, usp_bootstrap(f1, B = 10, seed = GRAINE), prof1)
pd60 <- engine_plots_data(f1, usp_bootstrap(f1, B = 60, seed = GRAINE), prof1)
verifier("(v) B = 10 (B_eff < 20) : quatre colonnes NA, k NA, taux NA",
         {
           d <- pd10$qqnorm; e <- pd10$qq_enveloppe
           all(is.na(d$env_bas)) && all(is.na(d$env_haut)) &&
             all(is.na(d$env_sim_bas)) && all(is.na(d$env_sim_haut)) &&
             identical(e$B_eff, 10L) && identical(e$k, NA_integer_) &&
             is.na(e$taux_global_ponctuel) && is.na(e$taux_global_simultane) &&
             identical(e$motif, "moins de 20 replications retenues : enveloppe non disponible")
         })
verifier("(v) B = 60 (20 <= B_eff < 500) : bande ponctuelle finie, simultanee NA, k NA",
         {
           d <- pd60$qqnorm; e <- pd60$qq_enveloppe
           all(is.finite(d$env_bas)) && all(is.finite(d$env_haut)) &&
             all(is.na(d$env_sim_bas)) && all(is.na(d$env_sim_haut)) &&
             identical(e$B_eff, 60L) && identical(e$k, NA_integer_) &&
             is.finite(e$taux_global_ponctuel) && is.na(e$taux_global_simultane) &&
             identical(e$motif, "moins de 500 replications retenues : bande simultanee non calculee")
         })
verifier("(v) B = 199 (20 <= B_eff < 500) : bande ponctuelle finie, simultanee NA, k NA",
         {
           pd199 <- engine_plots_data(f1, b199, prof1)
           d <- pd199$qqnorm; e <- pd199$qq_enveloppe
           all(is.finite(d$env_bas)) && all(is.finite(d$env_haut)) &&
             all(is.na(d$env_sim_bas)) && all(is.na(d$env_sim_haut)) &&
             identical(e$B_eff, 199L) && identical(e$k, NA_integer_) &&
             is.finite(e$taux_global_ponctuel) && is.na(e$taux_global_simultane)
         })
verifier("(v) seuil de la bande simultanee : B_eff = 499 -> sim NA, k NA ; B_eff = 500 -> sim finie, k entier (appel direct sur les lignes de z_boot a B = 999)",
         {
           e499 <- engine_enveloppe_qq(b999$z_boot[1:499, ], T1)
           e500 <- engine_enveloppe_qq(b999$z_boot[1:500, ], T1)
           e499$info$B_eff == 499L && all(is.na(e499$bandes[, c("sim_bas", "sim_haut")])) &&
             identical(e499$info$k, NA_integer_) && all(is.finite(e499$bandes[, c("bas", "haut")])) &&
             e500$info$B_eff == 500L && all(is.finite(e500$bandes[, c("sim_bas", "sim_haut")])) &&
             is.integer(e500$info$k) && e500$info$k >= 1L
         })
verifier("(v) z_boot absent (objet bootstrap sans le champ) : quatre colonnes NA, B_eff = 0",
         {
           b <- usp_bootstrap(f1, B = 10, seed = GRAINE); b$z_boot <- NULL
           pd <- engine_plots_data(f1, b, prof1)
           all(is.na(unlist(pd$qqnorm[c("env_bas", "env_haut", "env_sim_bas", "env_sim_haut")]))) &&
             identical(pd$qq_enveloppe$B_eff, 0L)
         })

# --- Concordance avec boot::envelope() (#385) ----------------------------------
# Valeurs de boot::envelope(mat = S, level = c(0.90, 0.90)) ecrites en dur
# (boot 1.3.30, R 4.3.3, 29/10/2026 ; tests/unitaires/generer_valeurs_externes.R),
# S = statistiques d'ordre de bootstrap$z_boot des references premium et
# premium_interieur (B_eff = 999) : k.ov = (7, 993), err.ov[2] = 0,092 et
# 0,090, taux rapporte a B_eff + 1 (taux du moteur = err.ov[2] (B_eff + 1) /
# B_eff). Le bootstrap des references n'est pas touche par #385.
.racine385 <- if (exists("RACINE", inherits = TRUE)) RACINE else
              if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."
BOOT_ENVELOPE <- list(premium = list(k_ov = c(7, 993), err_ov2 = 0.092),
                      premium_interieur = list(k_ov = c(7, 993), err_ov2 = 0.090))
for (cas in names(BOOT_ENVELOPE)) {
  zb_ref <- readRDS(file.path(.racine385, "tests", "reference", paste0(cas, ".rds")))$bootstrap$z_boot
  e_ref <- engine_enveloppe_qq(zb_ref, ncol(zb_ref)); n_ref <- e_ref$info$B_eff
  v <- BOOT_ENVELOPE[[cas]]
  verifier(sprintf("boot::envelope() en dur (%s, B_eff = 999) : k = k.ov[1] = 7, B_eff + 1 - k = k.ov[2] = 993, taux = err.ov[2] x (B_eff + 1) / B_eff",
                   cas),
           identical(n_ref, 999L) && identical(e_ref$info$k, as.integer(v$k_ov[1])) &&
             identical(n_ref + 1L - e_ref$info$k, as.integer(v$k_ov[2])) &&
             isTRUE(all.equal(e_ref$info$taux_global_simultane, v$err_ov2 * (n_ref + 1) / n_ref,
                              tolerance = 1e-12)))
  if (requireNamespace("boot", quietly = TRUE))
    verifier(sprintf("boot::envelope() installe (%s) : k.ov, bornes $overall (sim_haut, sim_bas) identical() et err.ov[2] x (B_eff + 1) / B_eff",
                     cas),
             {
               ev <- boot::envelope(mat = ordres(zb_ref), level = c(0.90, 0.90))
               identical(as.integer(ev$k.ov), c(e_ref$info$k, n_ref + 1L - e_ref$info$k)) &&
                 identical(unname(ev$overall[1, ]), unname(e_ref$bandes[, "sim_haut"])) &&
                 identical(unname(ev$overall[2, ]), unname(e_ref$bandes[, "sim_bas"])) &&
                 isTRUE(all.equal(ev$err.ov[2] * (n_ref + 1) / n_ref, e_ref$info$taux_global_simultane,
                                  tolerance = 1e-12))
             })
}
if (!requireNamespace("boot", quietly = TRUE))
  cat("  [saute] paquet boot absent : comparaison directe a boot::envelope() non exercee.\n")

# --- Sous-titre du QQ-plot : motif du moteur (#385) -----------------------------
# .qq_sous_titre() (R/display_helpers.R) rend un vecteur de une ou deux
# lignes, sur le modele de .spread_sous_titre() : bandes tracees, puis le
# motif du moteur seul, tel quel, en seconde ligne, sans cause reconstruite ;
# objet sans motif (anterieur a #385) : une ligne, aucune cause ecrite.
# Aucune redite (R2 d'app-review) : avec un motif, la premiere ligne ne dit que
# ce qui est trace, sans "indisponible" que le motif redirait ; sans motif,
# l'ancien libelle est conserve.
# plot_qqnorm() trace une ligne par element (mtext() en base R, <sup> par
# ligne en plotly, marge haute de 80 px a deux lignes).
source(file.path(.racine385, "R", "display_helpers.R"), local = TRUE)
ST0 <- "bootstrap param\u00e9trique sous le mod\u00e8le ajust\u00e9, "
PONCT199 <- paste0(ST0, "bande ponctuelle seule sur 199 r\u00e9plications")
PONCT199_SANS_MOTIF <- paste0(PONCT199, ", bande simultan\u00e9e indisponible")
MOTIF500 <- "moins de 500 replications retenues : bande simultanee non calculee"
MOTIF_K <- paste("aucun rang k admissible : taux de sortie (4.17) superieur a 0.10",
                 "au rang k = 1 ; bande simultanee non disponible")
e26_st <- engine_enveloppe_qq(S_construite(26L), 26L)
pd26 <- r1$plots_data
pd26$qq_enveloppe <- e26_st$info
pd26$qqnorm <- data.frame(theorique = stats::qnorm(stats::ppoints(26L)), empirique = sort(S_construite(26L)[1, ] / 1000),
                          env_bas = e26_st$bandes[, "bas"] / 1000, env_haut = e26_st$bandes[, "haut"] / 1000,
                          env_sim_bas = e26_st$bandes[, "sim_bas"], env_sim_haut = e26_st$bandes[, "sim_haut"])
verifier("Sous-titre QQ, B = 999 : une ligne, bandes ponctuelle et simultanee, rang k = 7, sans motif",
         identical(.qq_sous_titre(r999$plots_data),
                   paste0(ST0, "bande ponctuelle et bande simultan\u00e9e (rang k = 7 sur 999 r\u00e9plications)")))
verifier("Sous-titre QQ, B = 199 : deux lignes, bande ponctuelle seule puis motif du moteur (seuil de 500) ; plus de '(B_eff < 500)' reconstruit",
         {
           st <- .qq_sous_titre(r1$plots_data)
           identical(st, c(PONCT199, MOTIF500)) && !any(grepl("B_eff <", st, fixed = TRUE))
         })
verifier("Sous-titre QQ, B = 10 : deux lignes, aucune bande tracee puis motif du seuil de 20 (aucune redite)",
         identical(.qq_sous_titre(pd10),
                   c(paste0(ST0, "aucune bande (10 r\u00e9plications)"),
                     "moins de 20 replications retenues : enveloppe non disponible")))
verifier("Sous-titre QQ, k* NA a B_eff = 500 (T = 26, S construite) : deux lignes, bande ponctuelle seule puis motif 'aucun rang k admissible', aucun '(B_eff < 500)'",
         {
           st <- .qq_sous_titre(pd26)
           identical(st, c(paste0(ST0, "bande ponctuelle seule sur 500 r\u00e9plications"),
                           MOTIF_K)) && !any(grepl("B_eff <", st, fixed = TRUE))
         })
verifier("Sous-titre QQ, objet anterieur a #385 (qq_enveloppe sans motif ni regle_rang, B = 199 et B = 10) : une ligne, ancien libelle 'indisponible', aucune cause ecrite ; sans qq_enveloppe : aucune ligne",
         {
           pd <- r1$plots_data; pd$qq_enveloppe$motif <- NULL; pd$qq_enveloppe$regle_rang <- NULL
           pd0 <- r1$plots_data; pd0$qq_enveloppe <- NULL
           pd10s <- pd10; pd10s$qq_enveloppe$motif <- NULL
           identical(.qq_sous_titre(pd), PONCT199_SANS_MOTIF) &&
             identical(.qq_sous_titre(pd10s), paste0(ST0, "enveloppe indisponible (10 r\u00e9plications)")) &&
             identical(.qq_sous_titre(pd0), character(0))
         })
# Rendu base R (pdf(NULL)) : textes de mtext() releves dans l'ordre d'appel,
# avec leur argument line (une ligne par element, la derniere au ras du cadre).
releve_mtext385 <- function(pd) {
  r <- new.env(); r$mt <- list(); ns <- asNamespace("graphics")
  suppressMessages(trace("mtext", tracer = bquote(assign("mt", c(get("mt", envir = .(r)),
                                                     list(list(text = text, line = line))), envir = .(r))),
                         where = ns, print = FALSE))
  on.exit(suppressMessages(untrace("mtext", where = ns)))
  option <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  suppressWarnings(plot_qqnorm(pd))
  r$mt
}
verifier("plot_qqnorm(), base R : B = 199 et k* NA, sous-titre sur deux lignes (bandes tracees en ligne 0,9, motif en ligne 0,15) ; B = 999, une ligne en 0,15",
         {
           m199 <- releve_mtext385(r1$plots_data); m26 <- releve_mtext385(pd26); m999 <- releve_mtext385(r999$plots_data)
           length(m199) == 1L && identical(m199[[1]]$text, c(PONCT199, MOTIF500)) &&
             isTRUE(all.equal(m199[[1]]$line, c(0.9, 0.15))) &&
             length(m26) == 1L && identical(m26[[1]]$text[2], MOTIF_K) &&
             length(m999) == 1L && length(m999[[1]]$text) == 1L && isTRUE(all.equal(m999[[1]]$line, 0.15))
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  construit385 <- function(pd) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    plotly::plotly_build(plot_qqnorm(pd))$x$layout
  }
  # #500 : a 330 px de large, une ligne de <sup> de plus de 66 caracteres sort de
  # la figure ; .coupe_mots() replie chaque element du sous-titre (jamais le
  # motif du moteur, de 65 caracteres, qui tient), et la marge haute suit le
  # nombre de lignes (60 pour une ligne de <sup>, 20 de plus par ligne).
  verifier("plot_qqnorm(), plotly : B = 199, titre suivi de deux <sup> (bandes tracees repliees en deux lignes, motif) et marge haute de 100 (trois lignes) ; B = 999, un <sup> replie en deux lignes et marge de 80 ; chacune augmentee de la reserve de la barre d'outils plotly (.marge_haute(), #481, #500)",
           {
             l199 <- construit385(r1$plots_data); l999 <- construit385(r999$plots_data)
             t199 <- if (is.list(l199$title)) l199$title$text else l199$title
             t999 <- if (is.list(l999$title)) l999$title$text else l999$title
             endsWith(t199, paste0("<br><sup>bootstrap param\u00e9trique sous le mod\u00e8le ajust\u00e9,<br>",
                                   "bande ponctuelle seule sur 199 r\u00e9plications</sup>",
                                   "<br><sup>", MOTIF500, "</sup>")) &&
               identical(l199$margin$t, .marge_haute(100)) &&
               lengths(regmatches(t999, gregexpr("<sup>", t999, fixed = TRUE))) == 1L &&
               lengths(regmatches(t999, gregexpr("<br>", t999, fixed = TRUE))) == 2L &&
               identical(l999$margin$t, .marge_haute(80)) &&
               identical(l199$title$font$size, 12) && identical(l999$title$font$size, 12)
           })
} else cat("  [saute] plotly absent : sous-titre plotly du QQ-plot non exerce (#385).\n")

# --- Enveloppes conditionnelles au regime interieur de delta estime (#386) ------
# Forme d'architect (docs/revues/20261128-s10-bartels-enveloppes/
# architect-fable-forme-386.md, par. 5.1, criteres 1 et 4 a 7) ; ADR 0014
# annote le 28/11/2026. Jeu J2 (delta estime interieur, cas premium_interieur
# de tests/outils_tests.R), B = 999 : variante V3b, z_boot_regime aligne ligne
# a ligne sur stats_boot. Chaque controle d'integrite porte une garde contre la
# comparaison vide et un cas negatif execute (regle Q-79-5). Criteres 8 et 9
# (V1, objet anterieur, regime rare) : test_enveloppe_spread.R.
J2_386 <- utils::read.csv(file.path(.racine385, "tests", "donnees", "donnees_ln_interieur.csv"))
x386 <- J2_386$xt; y386 <- J2_386$yt
f386 <- usp_ajuster(x386, y386)
r386 <- run_engine(xt = x386, yt = y386, methode = "premium", segment = 1, annexe = "II",
                   B = 999, seed = GRAINE, nature_donnees = "brutes",
                   date_reference = DATE_REFERENCE_TESTS)
b386 <- r386$bootstrap; pd386 <- r386$plots_data
Z386 <- b386$z_boot_regime; SB386 <- b386$stats_boot; er386 <- pd386$enveloppes_regime
# Noms d'avant #386, ecrits en dur : 17 champs du bootstrap, 24 elements de
# plots_data (cas lognormal de run_engine()).
NOMS_BOOT_17 <- c("stats_obs", "p_mc", "err_mc", "B_effectif", "granularite", "sigma_boot",
                  "delta_boot", "gamma_boot", "B", "granularite_stat", "motif_mc",
                  "sigma_boot_restreint", "n_echec_restreint", "z_boot", "p_mc_regime",
                  "p_min_mc", "stats_boot")
NOMS_PD_24 <- c("ajustement", "beta", "ratio", "qqnorm", "qqline", "qq2ech", "spread",
                "spread_lisse", "residus", "profil_delta", "profil_gamma", "surface",
                "influence", "contours_cook", "delta_estime", "gamma_estime", "sigma_boot",
                "delta_boot", "lr_delta", "qq_enveloppe", "spread_enveloppe",
                "sigma_usp_boot", "regime_boot", "boot_reperes")
verifier("#386 J2, B = 999 : bootstrap = 17 champs d'avant (ecrits en dur) puis z_boot_regime ; plots_data = 24 elements d'avant puis enveloppes_regime ; variante V3b",
         identical(names(b386), c(NOMS_BOOT_17, "z_boot_regime")) &&
           identical(names(pd386), c(NOMS_PD_24, "enveloppes_regime")) &&
           identical(b386$p_mc_regime$variante, "V3b"))

# Critere 1 : les 17 champs ne dependent pas de la conservation des z*. Copie
# de usp_bootstrap() dont les deux ecritures dans Zc sont neutralisees (texte
# remplace par NULL) : memes 17 champs au bit pres. Garde : deux lignes
# remplacees exactement, z_boot_regime de la copie entierement NA. Cas
# negatif : une valeur de stats_boot alteree dans une copie fait echouer le
# controle. J2, B = 199 (flux pose). Sous V1 (J1), usp_bootstrap() n'ecrit
# pas dans Zc (z_boot_regime NULL) : ce cas est couvert par la comparaison
# des sept cas de CAS entre le moteur d'avant #386 et celui-ci (preuve
# d'audit de l'etape 6a), non par ce controle.
local({
  txt <- deparse(body(usp_bootstrap), width.cutoff = 500L)
  cibles <- c("Zc[n, ] <- f$z", "Zc[seq_len(a), ] <- zb[int_v1, , drop = FALSE]")
  k <- which(trimws(txt) %in% cibles)
  txt[k] <- "NULL"
  sans_zc <- usp_bootstrap
  body(sans_zc) <- parse(text = paste(txt, collapse = "\n"))[[1]]
  b <- usp_bootstrap(f386, B = 199, seed = GRAINE)
  b0 <- sans_zc(f386, B = 199, seed = GRAINE)
  ctrl <- function(a, c) identical(a[NOMS_BOOT_17], c[NOMS_BOOT_17])
  b_alt <- b; b_alt$stats_boot[1L, "AD"] <- b_alt$stats_boot[1L, "AD"] + 1e-12
  verifier("#386 critere 1 : 17 champs identical() avec et sans conservation des z* (copie neutralisee, J2, B = 199) ; cas negatif : stats_boot altere",
           length(k) == 2L && b$p_mc_regime$tirages > 199 &&
             all(is.na(b0$z_boot_regime)) && all(is.finite(b$z_boot_regime)) &&
             ctrl(b, b0) && !ctrl(b_alt, b0))
})

# Critere 4 : alignement de z_boot_regime sur stats_boot (J2, B = 999).
# Colonnes lues par leur nom ; DW et AD continues. DW, AD, Runs et Bartels
# sont invariantes par renversement de l'ordre des annees (mesure : un
# mutant qui range rev(f$z) passe ces quatre controles) ; BP (regression de
# z^2 sur x, continue) lie chaque z_t a son volume x_t et detecte un ordre
# des colonnes faux.
stat_ligne386 <- function(Z, f) vapply(seq_len(nrow(Z)), function(i) f(Z[i, ]), numeric(1))
aligne386 <- function(Z, S)
  identical(stat_ligne386(Z, stat_dw), unname(S[, "DW"])) &&
    identical(stat_ligne386(Z, stat_ad), unname(S[, "AD"])) &&
    identical(stat_ligne386(Z, function(z) test_runs(z)$stat), unname(S[, "Runs"])) &&
    identical(stat_ligne386(Z, stat_bartels), unname(S[, "Bartels"])) &&
    identical(stat_ligne386(Z, function(z) test_breusch_pagan(z^2, x386)$stat), unname(S[, "BP"]))
verifier("#386 critere 4 : stat_dw(), stat_ad(), test_runs()$stat, stat_bartels() et test_breusch_pagan(z^2, x)$stat de chaque ligne de z_boot_regime identical() aux colonnes DW, AD, Runs, Bartels, BP de stats_boot (J2, B = 999)",
         is.matrix(Z386) && nrow(Z386) > 0L && nrow(Z386) == nrow(SB386) &&
           ncol(Z386) == length(x386) &&
           all(c("DW", "AD", "Runs", "Bartels", "BP") %in% colnames(SB386)) &&
           aligne386(Z386, SB386))
verifier("#386 critere 4 : lignes 1 a retenus_v1 de z_boot_regime = lignes de z_boot retenues a delta** interieur (b croissant) ; precondition length(delta_boot) = lignes finies de z_boot",
         {
           fin <- apply(is.finite(b386$z_boot), 1L, all)
           int <- vapply(b386$delta_boot, function(d) is.finite(d) && !usp_regime(d, x386)$delta_au_bord,
                         logical(1))
           a <- b386$p_mc_regime$retenus_v1
           length(b386$delta_boot) == sum(fin) && a > 0 && a < nrow(Z386) && sum(int) == a &&
             identical(Z386[seq_len(a), , drop = FALSE], b386$z_boot[fin, , drop = FALSE][int, , drop = FALSE])
         })
verifier("#386 critere 4, cas negatif : deux lignes distinctes de z_boot_regime permutees (une de V1, une du flux) -> controle d'alignement en echec",
         {
           i <- 1L; j <- nrow(Z386)
           Zp <- Z386; Zp[c(i, j), ] <- Zp[c(j, i), ]
           !identical(Z386[i, ], Z386[j, ]) && !aligne386(Zp, SB386) &&
             (!identical(stat_ligne386(Zp, stat_dw), unname(SB386[, "DW"])) ||
                !identical(stat_ligne386(Zp, stat_ad), unname(SB386[, "AD"])))
         })

# Critere 5 : aucun tirage nouveau. Copie de usp_bootstrap() dont
# l'environnement compte les appels de usp_simuler() : nombre = tirages, objet
# identical() a celui du moteur ; engine_enveloppes_regime() et
# engine_plots_data() laissent .Random.seed intact et n'appellent pas
# engine_sous_graine().
local({
  env <- new.env(parent = environment(usp_bootstrap)); env$n <- 0L
  sim0 <- get("usp_simuler", envir = environment(usp_bootstrap))
  env$usp_simuler <- function(...) { env$n <- env$n + 1L; sim0(...) }
  f <- usp_bootstrap; environment(f) <- env
  b <- f(f386, B = 199, seed = GRAINE)
  set.seed(386); avant <- .Random.seed
  er <- engine_enveloppes_regime(b386, x386, sort(pd386$qqnorm$theorique))
  pd <- engine_plots_data(f386, b, r386$profil)
  apres <- .Random.seed
  verifier("#386 critere 5 : appels de usp_simuler() = p_mc_regime$tirages (J2, B = 199, flux pose), copie comptee identical() au moteur ; .Random.seed intact, pas d'engine_sous_graine()",
           env$n > 199L && identical(as.numeric(env$n), b$p_mc_regime$tirages) &&
             identical(b, usp_bootstrap(f386, B = 199, seed = GRAINE)) &&
             identical(avant, apres) && identical(er, er386) &&
             !("engine_sous_graine" %in% all.names(body(engine_enveloppes_regime))) &&
             !("engine_sous_graine" %in% all.names(body(engine_plots_data))))
})

# Critere 6 : plots_data. Elements existants inchanges : engine_plots_data()
# et une copie dont engine_enveloppes_regime() rend NULL (element non pose)
# donnent les memes autres elements au bit pres ; cas negatif : un element
# altere. Puis enveloppes_regime : forme, sorties directes des deux fonctions
# sur z_boot_regime, recalcul independant.
local({
  env <- new.env(parent = environment(engine_plots_data))
  env$engine_enveloppes_regime <- function(...) NULL
  epd <- engine_plots_data; environment(epd) <- env
  pd <- engine_plots_data(f386, b386, r386$profil)
  pd0 <- epd(f386, b386, r386$profil)
  pd_alt <- pd0; pd_alt$qqnorm$env_bas[1L] <- pd_alt$qqnorm$env_bas[1L] + 1e-12
  avant <- function(p) p[setdiff(names(p), "enveloppes_regime")]
  verifier("#386 critere 6 : elements de plots_data autres qu'enveloppes_regime identical() avec et sans engine_enveloppes_regime() (appel direct) ; enveloppes_regime en dernier ; cas negatif : qqnorm altere",
           length(pd0) > 0L && identical(names(pd), c(names(pd0), "enveloppes_regime")) &&
             identical(avant(pd), pd0) && !identical(avant(pd), pd_alt) &&
             identical(pd$enveloppes_regime, er386))
})
verifier("#386 critere 6 : enveloppes_regime = (variante, motif, qq, spread) ; V3b, motif NA ; qq = bandes (theorique, bas, haut, sim_bas, sim_haut) puis les dix champs d'engine_enveloppe_qq()$info ; spread = engine_enveloppe_spread(z_boot_regime, x) telle quelle",
         {
           eq <- engine_enveloppe_qq(Z386, length(x386))
           identical(names(er386), c("variante", "motif", "qq", "spread")) &&
             identical(er386$variante, "V3b") && identical(er386$motif, NA_character_) &&
             identical(names(er386$qq), c("bandes", names(eq$info))) && length(eq$info) == 10L &&
             identical(er386$qq[names(eq$info)], eq$info) &&
             identical(names(er386$qq$bandes), c("theorique", "bas", "haut", "sim_bas", "sim_haut")) &&
             identical(unname(as.matrix(er386$qq$bandes[, -1L])), unname(eq$bandes)) &&
             identical(er386$spread, engine_enveloppe_spread(Z386, x386)) &&
             identical(er386$qq$bandes$theorique, sort(pd386$qqnorm$theorique))
         })
verifier("#386 critere 6 : bandes conditionnelles du QQ-plot recalculees (quantiles de type 7 des statistiques d'ordre, taux par les rangs, k* maximal, bornes Sc[k*, ] et Sc[B + 1 - k*, ])",
         {
           S <- ordres(Z386); Sc <- apply(S, 2, sort); n <- nrow(S); q <- er386$qq; k <- q$k
           qq7 <- apply(S, 2, stats::quantile, probs = c(0.05, 0.95), type = 7, names = FALSE)
           n == nrow(Z386) && is.integer(k) && k >= 1L &&
             identical(q$bandes$bas, qq7[1, ]) && identical(q$bandes$haut, qq7[2, ]) &&
             isTRUE(all.equal(q$taux_global_ponctuel, taux_sortie(S, qq7[1, ], qq7[2, ]), tolerance = 0)) &&
             taux_417(S, k) <= 0.10 && taux_417(S, k + 1L) > 0.10 &&
             isTRUE(all.equal(q$taux_global_simultane, taux_417(S, k), tolerance = 0)) &&
             identical(q$bandes$sim_bas, Sc[k, ]) && identical(q$bandes$sim_haut, Sc[n + 1L - k, ])
         })
verifier("#386 critere 6 : bandes conditionnelles dispersion-niveau recalculees (courbes lowess de sqrt|z*|, quantiles de type 7, taux (4.17) par les rangs, k* maximal)",
         {
           L <- t(apply(Z386, 1L, function(z) stats::lowess(x386, sqrt(abs(z)), f = 2/3, iter = 3L)$y))
           Lc <- apply(L, 2, sort); n <- nrow(L); s <- er386$spread; k <- s$k
           q7 <- apply(L, 2, stats::quantile, probs = c(0.05, 0.95), type = 7, names = FALSE)
           n == nrow(Z386) && identical(s$B_eff, n) && is.integer(k) && k >= 1L &&
             identical(s$bandes$x, as.double(sort(x386))) &&
             identical(s$bandes$bas, q7[1, ]) && identical(s$bandes$haut, q7[2, ]) &&
             taux_417(L, k) <= 0.10 && taux_417(L, k + 1L) > 0.10 &&
             isTRUE(all.equal(s$taux_global_simultane, taux_417(L, k), tolerance = 0)) &&
             identical(s$bandes$sim_bas, Lc[k, ]) && identical(s$bandes$sim_haut, Lc[n + 1L - k, ])
         })

# Critere 7 : valeurs sur premium_interieur (B = 999), mesurees au prototype
# d'architect (par. 2.4) : QQ-plot k = 7, taux 95/999, largeur moyenne de la
# bande simultanee 1,2394 ; dispersion-niveau k = 7, taux 91/999. Constat sur
# un jeu, non un resultat. Tolerances (revue finale S10) : sous Windows,
# stats_boot de premium_interieur derive jusqu'a 1,8e-6 (ADR 0006 annote le
# 14/11/2026) ; une sortie de bande peut alors basculer, d'ou une tolerance
# d'un comptage (1/999) sur chaque taux (hypothese non mesuree sous Windows :
# si la derive en faisait basculer deux, le test echouerait a tort, sans rien
# laisser passer). k reste fige : mesure sur la CI et en session Linux, les
# comptages de sortie (4.17) aux rangs 7 et 8 valent 95 et 109 (QQ-plot), 91
# et 103 (dispersion-niveau) ; k* = 7 tant que le comptage au rang 7 reste
# <= 99 et celui du rang 8 > 99 (seuil 0,10 x 999 ; marges mesurees : 4 et 10
# pour le QQ-plot, 8 et 4 pour dispersion-niveau) : un comptage de derive ne
# deplace pas k*. La
# largeur est une moyenne de statistiques d'ordre, continue dans les donnees :
# a k fixe, la derive la deplace de l'ordre de 1e-6, la tolerance 1e-4 reste
# large (largeur mesuree 1,23941). Cas negatif contre le repli silencieux sur
# l'enveloppe inconditionnelle : bornes conditionnelles finies (garde) et
# differentes des inconditionnelles.
crit7_386 <- function(B_q, k_q, taux_q, larg_q, B_s, k_s, taux_s)
  identical(B_q, 999L) && identical(k_q, 7L) &&
    abs(taux_q * 999 - 95) <= 1 + 1e-9 && abs(larg_q - 1.2394) < 1e-4 &&
    identical(B_s, 999L) && identical(k_s, 7L) && abs(taux_s * 999 - 91) <= 1 + 1e-9
verifier("#386 critere 7 : premium_interieur (B = 999) : QQ B_eff 999, k 7, taux 95/999 (+/- 1/999), largeur simultanee 1,2394 (1e-4) ; dispersion-niveau B_eff 999, k 7, taux 91/999 (+/- 1/999)",
         {
           q <- er386$qq; s <- er386$spread
           crit7_386(q$B_eff, q$k, q$taux_global_simultane, mean(q$bandes$sim_haut - q$bandes$sim_bas),
                     s$B_eff, s$k, s$taux_global_simultane)
         })
verifier("#386 critere 7, tolerances : un comptage d'ecart (94/999, 96/999, 90/999, 92/999) accepte ; deux comptages, un rang de plus ou une largeur decalee de 2e-4 refuses",
         {
           l <- 1.2394
           crit7_386(999L, 7L, 94 / 999, l, 999L, 7L, 92 / 999) &&
             crit7_386(999L, 7L, 96 / 999, l, 999L, 7L, 90 / 999) &&
             !crit7_386(999L, 7L, 97 / 999, l, 999L, 7L, 91 / 999) &&
             !crit7_386(999L, 7L, 93 / 999, l, 999L, 7L, 91 / 999) &&
             !crit7_386(999L, 7L, 95 / 999, l, 999L, 7L, 89 / 999) &&
             !crit7_386(999L, 7L, 95 / 999, l, 999L, 7L, 93 / 999) &&
             !crit7_386(999L, 8L, 95 / 999, l, 999L, 7L, 91 / 999) &&
             !crit7_386(999L, 7L, 95 / 999, l, 999L, 6L, 91 / 999) &&
             !crit7_386(999L, 7L, 95 / 999, l + 2e-4, 999L, 7L, 91 / 999) &&
             !crit7_386(998L, 7L, 95 / 999, l, 999L, 7L, 91 / 999)
         })
verifier("#386 critere 7, cas negatif : bandes conditionnelles finies et non identical() aux inconditionnelles (QQ-plot et dispersion-niveau)",
         {
           q <- er386$qq$bandes; s <- er386$spread$bandes; d <- pd386$qqnorm[order(pd386$qqnorm$theorique), ]
           u <- pd386$spread_enveloppe$bandes
           all(is.finite(unlist(q[, -1L]))) && all(is.finite(unlist(s[, -1L]))) &&
             all(is.finite(unlist(d[, c("env_bas", "env_haut", "env_sim_bas", "env_sim_haut")]))) &&
             !identical(q$bas, d$env_bas) && !identical(q$sim_bas, d$env_sim_bas) &&
             !identical(q$sim_haut, d$env_sim_haut) &&
             !identical(s$bas, u$bas) && !identical(s$sim_bas, u$sim_bas)
         })

# --- Affichage des enveloppes conditionnelles au regime (#386, etape 6b) -------
# plot_qqnorm() (R/display_helpers.R) : forme d'architect, par. 3 et par. 5.2,
# criteres 12 a 16 ; decisions du mainteneur Q-S10-7 (a) (sous V1, rien de
# plus n'est trace ni ecrit) et Q-S10-8 (a) (superposition : contours
# conditionnels, tirets pour la bande simultanee, pointilles pour la bande
# ponctuelle, sur les aplats inconditionnels inchanges) ; textes de la relance
# d'app-review (majeur 1, mineurs M2 et M3) et decision du mainteneur du
# 28/11/2026 (R1, R2) : libelle de conditionnement en sous-titre, puis k,
# B_eff et libelle de la loi sur une seconde ligne ; legende des contours sur
# une ligne ; motif conditionnel non repete quand il est celui de
# l'enveloppe inconditionnelle.
# Releve en base R sur pdf(NULL) : chaque appel de plot.window() (etendue des
# axes), title(), mtext(), polygon(), lines.default(), points.default(),
# abline() et legend(), avec la valeur de ses arguments fournis. Chaque
# controle porte une garde contre la comparaison vide et un cas negatif
# execute (regle Q-79-5). Le graphique dispersion-niveau :
# test_enveloppe_spread.R.
releve_appels386 <- function(trace_fn, pd) {
  r <- new.env(); r$a <- list(); ns <- asNamespace("graphics")
  fs <- c("plot.window", "title", "mtext", "polygon", "lines.default", "points.default",
          "abline", "legend")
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
sans_er386 <- function(pd) { pd$enveloppes_regime <- NULL; pd }
avec_er386 <- function(pd, er) { pd$enveloppes_regime <- er; pd }
er_fictif386 <- function(Z) engine_enveloppes_regime(list(p_mc_regime = list(variante = "V3b"),
                                                          z_boot_regime = Z),
                                                     x386, sort(pd386$qqnorm$theorique))
TITRE386 <- "contours conditionnels au r\u00e9gime int\u00e9rieur de delta estim\u00e9"
LOI386 <- "(loi de r\u00e9f\u00e9rence des p Monte-Carlo)"
LEG386 <- "tirets : simultan\u00e9e 90 % ; pointill\u00e9s : ponctuelle 90 %"
LEG_PONCT386 <- "pointill\u00e9s : ponctuelle 90 %"
MOTIF500_386 <- "moins de 500 replications retenues : bande simultanee non calculee"
pd999 <- r999$plots_data
rec386 <- releve_appels386(plot_qqnorm, pd386)
rec386_sans <- releve_appels386(plot_qqnorm, sans_er386(pd386))

# Critere 12 : sous V1 (J1, delta estime au bord, B = 999) et pour un objet
# sans p_mc_regime (variante NA, motif fixe), suite d'appels identical() a
# celle de l'objet sans enveloppes_regime ; cas negatif : sous V3b (J2), la
# suite differe.
verifier("#386 critere 12, plot_qqnorm() base R : V1 (J1 au bord, motif dans l'objet) et variante NA : appels identical() a ceux d'un pd sans enveloppes_regime ; cas negatif : V3b (J2) different",
         {
           er1 <- pd999$enveloppes_regime
           erna <- engine_enveloppes_regime(list(z_boot = r999$bootstrap$z_boot), x,
                                            sort(pd999$qqnorm$theorique))
           r_sans <- releve_appels386(plot_qqnorm, sans_er386(pd999))
           identical(er1$variante, "V1") && length(er1$motif) == 1L && !is.na(er1$motif) &&
             identical(erna$variante, NA_character_) && !is.na(erna$motif) &&
             length(appels386(r_sans, "polygon")) == 2L && length(appels386(r_sans, "mtext")) == 1L &&
             identical(releve_appels386(plot_qqnorm, pd999), r_sans) &&
             identical(releve_appels386(plot_qqnorm, avec_er386(pd999, erna)), r_sans) &&
             !identical(rec386, rec386_sans)
         })

# Critere 13 : sous V3b (J2, B = 999), aplats inconditionnels identical() a
# ceux de l'objet sans l'element ; quatre contours (tirets : sim_bas, sim_haut ;
# pointilles : bas, haut), lus dans enveloppes_regime$qq$bandes, traces apres
# les aplats et avant le nuage ; sous-titre d'une ligne (k et B_eff du
# moteur) ; legende des contours sur une ligne, sous celle des aplats.
verifier("#386 critere 13, plot_qqnorm() base R, J2 V3b : deux aplats inchanges, quatre contours (lty 2 puis 3) aux bornes du moteur entre aplats et nuage, sous-titre \u00ab contours conditionnels au regime interieur de delta estime \u00bb puis \u00ab k = 7 sur 999 tirages retenus (loi de reference des p Monte-Carlo) \u00bb, legende des contours sur une ligne, a 90 %",
         {
           q <- er386$qq$bandes; li <- appels386(rec386, "lines.default")
           mt <- appels386(rec386, "mtext"); lg <- appels386(rec386, "legend")
           identical(er386$variante, "V3b") && all(is.finite(unlist(q[, -1L]))) &&
             length(appels386(rec386, "polygon")) == 2L &&
             identical(appels386(rec386, "polygon"), appels386(rec386_sans, "polygon")) &&
             length(appels386(rec386_sans, "lines.default")) == 0L && length(li) == 4L &&
             identical(vapply(li, function(a) as.integer(a$v$lty), 1L), c(2L, 2L, 3L, 3L)) &&
             all(vapply(li, function(a) identical(a$v$x, q$theorique), NA)) &&
             identical(lapply(li, function(a) a$v$y), list(q$sim_bas, q$sim_haut, q$bas, q$haut)) &&
             min(rang386(rec386, "lines.default")) > max(rang386(rec386, "polygon")) &&
             max(rang386(rec386, "lines.default")) < min(rang386(rec386, "points.default")) &&
             length(mt) == 1L &&
             identical(mt[[1]]$v$text, c(.qq_sous_titre(pd386), TITRE386,
                                         paste("k = 7 sur 999 tirages retenus", LOI386))) &&
             length(lg) == 2L && identical(lg[[2]]$v$legend, LEG386) && is.null(lg[[2]]$v$lty) &&
             identical(lg[[1]]$v$legend, appels386(rec386_sans, "legend")[[1]]$v$legend)
         })
verifier("#386 critere 13, cas negatifs : k, B_eff et niveaux forges dans enveloppes_regime$qq (k 5, B_eff 777, 0,80 ponctuel, 0,95 simultane) restitues ; aucun 90 % dans la legende des contours ; borne simultanee haute forgee (+10) : etendue des ordonnees jusqu'a elle",
         {
           er <- er386; er$qq$k <- 5L; er$qq$B_eff <- 777L
           er$qq$niveau_ponctuel <- 0.80; er$qq$niveau_simultane <- 0.95
           er$qq$bandes$sim_haut <- er$qq$bandes$sim_haut + 10
           r <- releve_appels386(plot_qqnorm, avec_er386(pd386, er))
           lg <- appels386(r, "legend")[[2]]$v$legend; mt <- appels386(r, "mtext")[[1]]$v$text
           yl <- appels386(r, "plot.window")[[1]]$v$ylim
           yl0 <- appels386(rec386, "plot.window")[[1]]$v$ylim
           identical(lg, "tirets : simultan\u00e9e 95 % ; pointill\u00e9s : ponctuelle 80 %") &&
             !any(grepl("90 %", lg, fixed = TRUE)) &&
             identical(mt[length(mt)], paste("k = 5 sur 777 tirages retenus", LOI386)) &&
             identical(yl[2], max(er$qq$bandes$sim_haut)) && yl0[2] < yl[2]
         })

# Critere 14 : regime rare, par engine_enveloppes_regime() sur un objet
# fictif (lignes de z_boot_regime de J2) ; enveloppe inconditionnelle de J2 a
# B = 999 sans motif, donc motif conditionnel ecrit. 499 lignes : contour
# ponctuel seul et motif ; 19 lignes : aucun contour, motif. Sous-titre de
# quatre lignes : marge et titre releves de 0,75 ligne par ligne au-dela de
# deux (titre en ligne 3,7).
# V3b sans matrice : motif de enveloppes_regime seul, tel quel, sans prefixe
# (M3).
verifier("#386 critere 14, plot_qqnorm() base R : 499 tirages retenus -> deux contours pointilles seuls, legende ponctuelle seule, motif du seuil de 500 ; 19 -> aucun contour ni legende de contour, motif du seuil de 20 ; titre en ligne 3,7 ; V3b sans matrice : motif fixe seul, sans prefixe",
         {
           r499 <- releve_appels386(plot_qqnorm, avec_er386(pd386, er_fictif386(Z386[1:499, ])))
           r19 <- releve_appels386(plot_qqnorm, avec_er386(pd386, er_fictif386(Z386[1:19, ])))
           rnc <- releve_appels386(plot_qqnorm, avec_er386(pd386, er_fictif386(NULL)))
           li <- appels386(r499, "lines.default"); ti <- .qq_titre(pd386)
           ligne_ti <- function(r) Filter(function(a) identical(a$v$main, ti), appels386(r, "title"))[[1]]$v$line
           st <- .qq_sous_titre(pd386)
           nrow(Z386) >= 499L && is.na(pd386$qq_enveloppe$motif) && length(li) == 2L &&
             identical(vapply(li, function(a) as.integer(a$v$lty), 1L), c(3L, 3L)) &&
             identical(appels386(r499, "legend")[[2]]$v$legend, LEG_PONCT386) &&
             identical(appels386(r499, "mtext")[[1]]$v$text,
                       c(st, TITRE386, paste("499 tirages retenus", LOI386),
                         paste("enveloppe conditionnelle :", MOTIF500_386))) &&
             isTRUE(all.equal(ligne_ti(r499), 3.7)) &&
             length(appels386(r19, "lines.default")) == 0L && length(appels386(r19, "legend")) == 1L &&
             identical(appels386(r19, "mtext")[[1]]$v$text,
                       c(st, TITRE386, "aucun contour (19 tirages retenus)",
                         paste("enveloppe conditionnelle :",
                               "moins de 20 replications retenues : enveloppe non disponible"))) &&
             length(appels386(rnc, "lines.default")) == 0L &&
             identical(appels386(rnc, "mtext")[[1]]$v$text,
                       c(st, paste("tirages du regime interieur non conserves :",
                                   "enveloppe conditionnelle non disponible")))
         })
# Motif conditionnel egal au motif inconditionnel (champs motif de
# enveloppes_regime$qq et de qq_enveloppe) : non repete. Cas negatif : un
# motif inconditionnel different laisse le motif conditionnel ecrit.
verifier("#386 relance (b), plot_qqnorm() : motif conditionnel identique au champ qq_enveloppe$motif -> non repete ; cas negatif : motif inconditionnel different -> motif conditionnel ecrit",
         {
           er <- er_fictif386(Z386[1:499, ])
           p_eg <- avec_er386(pd386, er); p_eg$qq_enveloppe$motif <- MOTIF500_386
           p_di <- avec_er386(pd386, er); p_di$qq_enveloppe$motif <- "autre motif"
           c_eg <- .cond_sous_titre(p_eg, "qq"); c_di <- .cond_sous_titre(p_di, "qq")
           identical(er$qq$motif, MOTIF500_386) &&
             identical(c_eg, c(TITRE386, paste("499 tirages retenus", LOI386))) &&
             identical(c_di, c(TITRE386, paste("499 tirages retenus", LOI386),
                               paste("enveloppe conditionnelle :", MOTIF500_386)))
         })

# Critere 15 : aucun calcul. Les deux traces et leurs aides conditionnelles
# n'appellent ni quantile, ni tri, ni lissage, ni statistique de bornes ;
# cas negatif : une copie qui trie des bornes est detectee.
INTERDITS386 <- c("quantile", "sort", "order", "rank", "lowess", "loess", "mean", "median",
                  "apply", "approx", "spline")
appels_interdits386 <- function(f) intersect(all.names(body(f)), INTERDITS386)
FONCTIONS_TRACE386 <- list(plot_qqnorm, plot_spread, .cond_env, .cond_bandes, .cond_sous_titre,
                           .cond_legende, .cond_ordonnees, .cond_lignes_base, .cond_contours_base,
                           .cond_contours_plotly, .cond_legende_base, .cond_annotations, .spread_ylim,
                           .annotation_empilee, .cond_lignes_legende)
verifier("#386 critere 15 : plot_qqnorm(), plot_spread() et leurs aides (.cond_*(), .spread_ylim(), .annotation_empilee() ; 15 fonctions) n'appellent ni quantile, ni sort, ni order, ni lowess, ni mean... ; cas negatif : copie triant des bornes detectee",
         {
           f_alt <- .cond_ordonnees
           body(f_alt) <- bquote({ sort(.(body(.cond_ordonnees))) })
           length(FONCTIONS_TRACE386) == 15L &&
             all(vapply(FONCTIONS_TRACE386, function(f) length(appels_interdits386(f)) == 0L, NA)) &&
             identical(appels_interdits386(f_alt), "sort")
         })

# Critere 16 : rapport fige, branche PNG, sur le resultat V3b fraichement
# calcule (J2, B = 999) : produit sans erreur, aucun graphique indisponible ;
# cas negatif : un plot_qqnorm() qui echoue produit un bandeau.
if (isTRUE(capabilities("png"))) {
  rapport386 <- function() {
    f <- tempfile(fileext = ".html"); on.exit(unlink(f))
    rapport_html(r386, NULL, f, interactif = FALSE, identite = identite_code(.racine385))
    t <- rawToChar(readBin(f, "raw", file.info(f)$size)); Encoding(t) <- "UTF-8"; t
  }
  n386 <- function(t, m) lengths(regmatches(t, gregexpr(m, t, fixed = TRUE)))
  t386 <- rapport386()
  plot_qqnorm_386 <- plot_qqnorm
  plot_qqnorm <- function(pd) stop("trace force en echec (#386)")
  t386_echec <- rapport386()
  plot_qqnorm <- plot_qqnorm_386
  verifier("#386 critere 16 : rapport fige PNG du resultat V3b (J2, B = 999) produit sans graphique indisponible ; cas negatif : plot_qqnorm() en echec -> un bandeau",
           identical(r386$plots_data$enveloppes_regime$variante, "V3b") &&
             n386(t386, "<img class='graphe'") >= 2L && n386(t386, "Graphique indisponible") == 0L &&
             n386(t386_echec, "Graphique indisponible") == 1L)
} else cat("  [saute] capabilities(\"png\") vaut FALSE : rapport fige PNG de #386 non exerce.\n")

# Branche plotly (non exercee sans plotly ; attendu en CI, issue #53) :
# memes conditions et memes textes qu'en base R. Les annotations existantes
# du QQ-plot (y = 0,99 et 0,92 au papier) sont inchangees ; celles des
# contours (une ligne) suit la derniere, decalee de 16 px
# (.annotation_empilee()).
if (requireNamespace("plotly", quietly = TRUE)) {
  construit386 <- function(pd) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    plotly::plotly_build(plot_qqnorm(pd))$x
  }
  # Projection des traces et de la mise en page fixees par plot_qqnorm().
  proj386 <- function(b) list(
    data = lapply(b$data, function(t) t[intersect(c("type", "mode", "x", "y", "fill", "fillcolor",
                                                    "line", "marker", "hoverinfo"), names(t))]),
    layout = b$layout[intersect(c("title", "margin", "annotations", "xaxis", "yaxis"), names(b$layout))])
  pointilles386 <- function(b, dash) Filter(function(t) identical(t$line$dash, dash), b$data)
  plat386 <- function(t) gsub("<br>", " ", gsub("</?sup>", "", t), fixed = TRUE)
  textes_ann386 <- function(b) vapply(b$layout$annotations, function(a) a$text, character(1))
  verifier("#386 criteres 12 et 13, plot_qqnorm() plotly : V1 (J1) identique a l'objet sans l'element ; V3b (J2) : memes traces remplies, deux contours dash (sim_bas, sim_haut) et deux dot (bas, haut), sous-titre (libelle, puis k, B_eff et loi), annotation des contours sur une ligne sous les deux existantes, decalee de 16 px",
           {
             b1 <- construit386(pd999); b1s <- construit386(sans_er386(pd999))
             b3 <- construit386(pd386); b3s <- construit386(sans_er386(pd386)); q <- er386$qq$bandes
             remplies <- function(b) Filter(function(t) identical(t$fill, "tonexty"), b$data)
             an <- b3$layout$annotations
             length(b1$data) > 0L && identical(proj386(b1), proj386(b1s)) &&
               !identical(proj386(b3), proj386(b3s)) &&
               length(remplies(b3)) == 2L && identical(remplies(b3), remplies(b3s)) &&
               identical(lapply(pointilles386(b3, "dash"), function(t) as.numeric(t$y)), list(q$sim_bas, q$sim_haut)) &&
               identical(lapply(pointilles386(b3, "dot"), function(t) as.numeric(t$y)), list(q$bas, q$haut)) &&
               grepl(paste(TITRE386, "k = 7 sur 999 tirages retenus", LOI386),
                     plat386(b3$layout$title$text), fixed = TRUE) &&
               identical(textes_ann386(b3), c(.qq_lib_sim(pd386$qq_enveloppe),
                                              .qq_lib_ponct(pd386$qq_enveloppe), LEG386)) &&
               identical(vapply(an, function(a) as.numeric(a$y), 1), c(0.99, 0.92, 0.92)) &&
               identical(as.numeric(an[[3]]$yshift), -16)
           })
  verifier("#386 criteres 13 et 14, plot_qqnorm() plotly : niveaux forges (0,80 ; 0,95) restitues sans 90 % ; 499 tirages : deux contours dot seuls et motif ; 19 : aucun contour, motif",
           {
             er <- er386; er$qq$niveau_ponctuel <- 0.80; er$qq$niveau_simultane <- 0.95
             tx <- utils::tail(textes_ann386(construit386(avec_er386(pd386, er))), 1L)
             b499 <- construit386(avec_er386(pd386, er_fictif386(Z386[1:499, ])))
             b19 <- construit386(avec_er386(pd386, er_fictif386(Z386[1:19, ])))
             identical(tx, "tirets : simultan\u00e9e 95 % ; pointill\u00e9s : ponctuelle 80 %") &&
               length(pointilles386(b499, "dash")) == 0L && length(pointilles386(b499, "dot")) == 2L &&
               grepl(paste("enveloppe conditionnelle :", MOTIF500_386), plat386(b499$layout$title$text),
                     fixed = TRUE) &&
               length(pointilles386(b19, "dash")) == 0L && length(pointilles386(b19, "dot")) == 0L &&
               grepl("aucun contour (19 tirages retenus)", plat386(b19$layout$title$text), fixed = TRUE)
           })
} else cat("  [saute] plotly absent : branche plotly des contours conditionnels du QQ-plot non exercee (#386, attendu en CI).\n")

# --- (vi) graine de l'enveloppe retiree ---------------------------------------
r_res1 <- run_engine(xt = x, yt = y, methode = "reserve1", segment = 1, annexe = "II",
                     B = B_MIN_USAGE, seed = GRAINE, date_reference = DATE_REFERENCE_TESTS)
verifier("(vi) SEED_ENVELOPPE_QQ absent du moteur ; metadata sans seed_enveloppe_qq ni seed_loi_nulle_sw (#351) (premium, reserve1)",
         !exists("SEED_ENVELOPPE_QQ") &&
           !"seed_enveloppe_qq" %in% names(r1$metadata) &&
           !"seed_enveloppe_qq" %in% names(r_res1$metadata) &&
           !"seed_loi_nulle_sw" %in% names(r1$metadata) &&
           !"seed_loi_nulle_sw" %in% names(r_res1$metadata))
verifier("(vi) engine_plots_data() ne tire plus : n'appelle pas engine_sous_graine() et laisse .Random.seed intact",
         {
           set.seed(11); avant <- .Random.seed
           engine_plots_data(f1, b199, prof1)
           !any(grepl("engine_sous_graine", deparse(body(engine_plots_data)), fixed = TRUE)) &&
             identical(.Random.seed, avant)
         })

# --- (vii) reproductibilite -------------------------------------------------
verifier("(vii) deux appels a graine egale : enveloppes, qq_enveloppe et z_boot identiques ; autre graine : enveloppe differente",
         {
           r2 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                            B = 199, seed = GRAINE, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           r3 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                            B = 199, seed = GRAINE + 1, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           identical(r2$plots_data$qqnorm, r1$plots_data$qqnorm) &&
             identical(r2$plots_data$qq_enveloppe, r1$plots_data$qq_enveloppe) &&
             identical(r2$bootstrap$z_boot, r1$bootstrap$z_boot) &&
             !identical(r3$plots_data$qqnorm$env_bas, r1$plots_data$qqnorm$env_bas)
         })

fin_fichier()
