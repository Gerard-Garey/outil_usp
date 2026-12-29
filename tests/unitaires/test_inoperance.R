###############################################################################
#  tests/unitaires/test_inoperance.R  --  TESTS INOPERANTS, MOTIFS MONTE-CARLO,
#                                         P-VALUES RETENUES (ISSUE #44)
#
#  Specification commune #44 / #70 / #59 d'actuary (26/09/2026), section 1.9 :
#    - p minimale atteignable des lois de reference discretes (regle R1) ;
#    - regle d'inoperance de add() (engine_registre_tests()) ;
#    - motif d'indisponibilite de la p Monte-Carlo, conditions `degenere` et
#      `non_definie` du catalogue (regles R2, R3 ; ADR 0003 point 5) ;
#    - constante et TOST (regle R5), pente et Fisher (regle R4, option E,
#      retiree par D1-Fb, #218, #230),
#      Anderson-Darling et Cramer-von Mises (regle R6).
#  References : enumeration exhaustive (suites), stats::binom.test,
#  stats::ks.test, stats::cor.test (Kendall et Spearman exacts), stats::pt,
#  calcul a la main de l'indice lambda.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_inoperance.R")
# Ancien renvoi generique a nature_p (#214, #292), retire des detail et du
# moteur par #514 : garde ici comme texte, pour les controles d'absence.
RENVOI_NATURE_P_514 <- "la p-value retenue, s'il en est une, est nommee par nature_p"

x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
fit <- usp_ajuster(x, y)                       # delta = 1, pi_t constant

# Objet bootstrap fictif (aucune simulation) : p Monte-Carlo a 0,5, aucun
# motif ; `motif` permet d'en poser un sur une statistique.
boot_fictif <- function(f, p = 0.5, motif = NULL) {
  s <- .stats_bootstrapables(f$x, f$y, f$z, f$pi)
  pm <- stats::setNames(rep(p, length(s)), names(s))
  mm <- stats::setNames(rep(NA_character_, length(s)), names(s))
  if (!is.null(motif)) { pm[names(motif)] <- NA_real_; mm[names(motif)] <- motif }
  list(stats_obs = as.list(s), p_mc = pm, err_mc = pm * 0 + 0.01, motif_mc = mm)
}
ligne <- function(tt, nom) Filter(function(l) identical(l$test, nom), tt)[[1]]

## --- 1. p minimale atteignable (regle R1) -------------------------------------
# Suites : enumeration exhaustive des arrangements de n1 signes + et n2 signes -,
# loi de R, puis minimum sur le support de 2 min(P(R <= r), P(R >= r)).
runs_p_min_enum <- function(n1, n2) {
  n <- n1 + n2
  pos <- utils::combn(n, n1)
  R <- apply(pos, 2, function(p) { s <- rep(-1, n); s[p] <- 1; 1 + sum(diff(s) != 0) })
  sup <- sort(unique(R))
  min(1, min(vapply(sup, function(r) 2 * min(mean(R <= r), mean(R >= r)), numeric(1))))
}
verifier("runs_p_min : enumeration exhaustive, n1 = n2 = floor(T/2), T = 5..12",
         {
           ok <- vapply(5:12, function(T) {
             k <- T %/% 2
             isTRUE(proche(runs_p_min(k, k), runs_p_min_enum(k, k), abs = 1e-12))
           }, logical(1))
           if (all(ok)) TRUE else paste("T en defaut :", paste((5:12)[!ok], collapse = ", "))
         })
verifier("runs_p_min : valeurs de la specification (0,667 ; 0,200 ; 0,057 ; 0,016 ; 0,004)",
         proche(runs_p_min(2, 2), 2 / 3, rel = 1e-12) && proche(runs_p_min(3, 3), 0.2, rel = 1e-12) &&
         proche(runs_p_min(4, 4), 4 / 70, rel = 1e-12) &&
         round(runs_p_min(5, 5), 3) == 0.016 && round(runs_p_min(6, 6), 3) == 0.004)
verifier("runs_p_min : effectifs desequilibres (n1 = 5, n2 = 3) = enumeration ; NA si un seul cote",
         proche(runs_p_min(5, 3), runs_p_min_enum(5, 3), abs = 1e-12) &&
         is.na(runs_p_min(0, 8)) && is.na(runs_p_min(8, 0)))
verifier("cox_stuart_p_min : = binom.test(0, m) pour m = 2..6 ; m = 3 -> 0,25 ; m = 0 -> 1",
         all(vapply(2:6, function(m) isTRUE(proche(cox_stuart_p_min(m),
                                                   stats::binom.test(0, m, 0.5)$p.value,
                                                   rel = 1e-12)), logical(1))) &&
         identical(cox_stuart_p_min(3), 0.25) && identical(cox_stuart_p_min(0), 1))
verifier("smirnov_p_min : = ks.test(1:n, (n+1):(2n)) exact, n = 3..6 (2/70 a n = 4)",
         all(vapply(3:6, function(n) isTRUE(proche(smirnov_p_min(n, n),
                                                   stats::ks.test(1:n, (n + 1):(2 * n))$p.value,
                                                   rel = 1e-12)), logical(1))) &&
         proche(smirnov_p_min(4, 4), 2 / 70, rel = 1e-12))
verifier("mk_p_min : = cor.test exact (Kendall et Spearman) sur la permutation extreme, T = 5..9",
         all(vapply(5:9, function(T) {
           k <- stats::cor.test(1:T, 1:T, method = "kendall", exact = TRUE)$p.value
           s <- suppressWarnings(stats::cor.test(1:T, 1:T, method = "spearman", exact = TRUE)$p.value)
           isTRUE(proche(mk_p_min(T), k, rel = 1e-10)) && isTRUE(proche(mk_p_min(T), s, rel = 1e-10))
         }, logical(1))))

## --- 2. Regle d'inoperance dans add() -----------------------------------------
reg_fictif <- function(alpha = 0.10, p_mc = 0.5) {
  engine_registre_tests(list(p_mc = c(A = p_mc), err_mc = c(A = 0.01)),
                        list(A = .mc_entree(function(e) 1, "haut")), alpha, "Monte-Carlo")
}
verifier("add() : p_min >= alpha -> diagnostic INFO, p_retenue NA, p_exacte conservee, detail TEST INOPERANT",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.9, p_min = 0.125,
                                    effectifs = "m = 4", detail = "d")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") &&
             is.na(l$p_retenue) && is.na(l$nature_p) && is.na(l$sens) &&
             identical(l$p_exacte, 0.9) && identical(l$p_min, 0.125) &&
             startsWith(l$detail, "TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = 0.1250 (m = 4)") &&
             endsWith(l$detail, " d")
         })
verifier("add() : p_min = alpha (borne incluse) -> inoperant",
         { r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.9, p_min = 0.10)
           identical(r$lignes()[[1]]$type, "diagnostic") })
verifier("add() : alpha/2 <= p_min < alpha -> test maintenu, ECHEC inatteignable dans detail",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.06, p_min = 4 / 70, detail = "d.")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "ALERTE") &&
             grepl("ECHEC inatteignable : p_min = 0.0571 >= alpha/2 = 0.05", l$detail, fixed = TRUE)
         })
# p exacte absente (pi_t variable, regle R7) : p_min est celle de la loi de
# reference echangeable, pas une borne de la p Monte-Carlo retenue (#44,
# option 3 d'actuary, 27/09/2026). Cas construit : p_mc = 0,048 < alpha/2
# alors que p_min = 4/70 = 0,0571 >= alpha/2.
verifier("add() : p_ex NA, p_min = 0,0571, p_mc = 0,048 -> ECHEC, detail 'ECHEC possible' sans 'ECHEC inatteignable'",
         {
           r <- reg_fictif(p_mc = 0.048)
           r$add("F", "t", "ref", fonction = "usp_tests", p_min = 4 / 70, mc_nom = "A", effectifs = "n1 = 4, n2 = 4",
                 detail = "d.")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "ECHEC") && identical(l$p_retenue, 0.048) &&
             !grepl("ECHEC inatteignable", l$detail, fixed = TRUE) &&
             identical(l$detail, paste("d. p_min de la loi de reference echangeable = 0.0571 >= alpha/2 = 0.05",
                                       "(n1 = 4, n2 = 4), mais la p-value Monte-Carlo retenue, simulee sous le",
                                       "modele ajuste, peut lui etre inferieure (erreur Monte-Carlo,",
                                       "non-echangeabilite) : ECHEC possible ;",
                                       # p = 0,048 a moins de 2 err_mc = 0,02 de alpha/2 (#244)
                                       PHRASE_VERDICT_SENSIBLE_MC))
         })
verifier("add() : p_ex NA, alpha/2 <= p_min < alpha, p_mc = 0,5 -> test OK, meme texte 'ECHEC possible'",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_min = 4 / 70, mc_nom = "A")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "OK") &&
             startsWith(l$detail, "p_min de la loi de reference echangeable = 0.0571 >= alpha/2 = 0.05, mais") &&
             endsWith(l$detail, ": ECHEC possible") && !grepl("inatteignable", l$detail, fixed = TRUE)
         })
# Branche "p-value asymptotique retenue" de R1 retiree (#181) : p_min
# associee a une p non simulee seule est refusee (avis d'actuary) ; aucun
# appel d'add() du moteur ne le fait.
verifier("add() : p_ex NA, p non simulee seule, p_min finie -> erreur (#181)",
         {
           m <- tryCatch({ r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3,
                                                    p_min = 4 / 70); "" },
                         error = function(e) conditionMessage(e))
           identical(m, "add() : p_min associee a une p non simulee seule (ni p exacte ni p Monte-Carlo) : t")
         })
verifier("add() : p non simulee seule et p_min, ligne non applicable ou diagnostic -> pas d'erreur (R1 sans objet)",
         {
           r <- reg_fictif()
           r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, p_min = 4 / 70, type = "diagnostic")
           r$add("F", "u", "ref", fonction = "usp_tests", p_as = 0.3, p_min = 4 / 70, type = "non applicable")
           length(r$lignes()) == 2L
         })
# #128, point 2' (decision du mainteneur du 01/10/2026) : sans aucune p, la
# phrase "ECHEC inatteignable" n'est plus ajoutee ; le detail dit qu'aucun
# verdict n'est possible. Type, verdict, sens et p_retenue inchanges.
verifier("add() : aucune p (exacte, Monte-Carlo, asymptotique), alpha/2 <= p_min < alpha -> test INFO, phrase 'aucune p-value disponible', sans 'ECHEC inatteignable'",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_min = 4 / 70)
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             identical(l$sens, "ne pas rejeter") &&
             identical(l$detail, "aucune p-value disponible sur ces donnees : aucun verdict.")
         })
verifier("add() : p_ex NA, p_min >= alpha -> TEST INOPERANT en tete, p_min 'sous la loi de reference echangeable'",
         {
           r <- reg_fictif(p_mc = 0.048)
           r$add("F", "t", "ref", fonction = "usp_tests", p_min = 0.125, mc_nom = "A", effectifs = "m = 4", detail = "d")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             identical(l$p_mc, 0.048) &&
             identical(l$detail, paste("TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable",
                                       "sous la loi de reference echangeable = 0.1250 (m = 4), aucun",
                                       "verdict. d"))
         })
verifier("add() : p_min NA -> comportement inchange (verdict, detail)",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.01, detail = "d")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "ECHEC") && identical(l$detail, "d") &&
             is.na(l$p_min)
         })
verifier("add() : sens = 'rejeter' et p_min >= alpha -> inoperant",
         { r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.01, p_min = 0.2, sens = "rejeter")
           identical(r$lignes()[[1]]$verdict, "INFO") })
verifier("add() : p_min < alpha/2 -> test, detail inchange",
         { r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.01, p_min = 0.02, detail = "d")
           l <- r$lignes()[[1]]; identical(l$verdict, "ECHEC") && identical(l$detail, "d") })

## --- 3. Motifs d'indisponibilite Monte-Carlo (regles R2, R3) ------------------
verifier("engine_p_mc : motifs (observee non finie > aucune replication > replications insuffisantes > dispersion nulle), p_mc NA",
         {
           a <- engine_p_mc(1:9, NA_real_, "haut")
           b <- engine_p_mc(c(NA, NaN), 1, "haut")
           c0 <- engine_p_mc(rep(2, 50), 2, "deux")
           d <- engine_p_mc(1:99, 70, "haut")
           e <- engine_p_mc(1:9, 7, "haut")
           identical(a$motif, MOTIF_MC_OBS_NON_FINIE) && identical(b$motif, MOTIF_MC_AUCUNE_REPLIC) &&
             identical(c0$motif, MOTIF_MC_DISPERSION_NULLE) && is.na(c0$p_mc) && is.na(c0$err_mc) &&
             identical(c0$B_effectif, 50) && is.na(d$motif) && proche(d$p_mc, 0.31) &&
             identical(e$motif, MOTIF_MC_REPLIC_INSUFFISANTES)
         })
verifier("engine_p_mc : dispersion tout juste au-dessus du seuil relatif (50 simulations) -> p_mc calculee",
         is.na(engine_p_mc(c(rep(1e6, 49), 1e6 + 1e-3), 1e6, "haut")$motif) &&
         identical(engine_p_mc(c(rep(1e6, 49), 1e6 + 1e-7), 1e6, "haut")$motif, MOTIF_MC_DISPERSION_NULLE))
# #128, point 1 : 0 < B_eff < B_MIN_DEGENERESCENCE = 50 -> motif
# MOTIF_MC_REPLIC_INSUFFISANTES, p_mc et err_mc NA (motif pose si et
# seulement si p_mc est absente), B_effectif rendu ; B_eff = 50 : p_mc
# calculee, sans motif ; B_eff = 0 : motif existant MOTIF_MC_AUCUNE_REPLIC.
# Les simulations non finies ne comptent pas dans B_eff.
verifier("engine_p_mc : B_eff = 1 et 49 -> motif replications insuffisantes, p_mc NA ; 50 -> p_mc calculee ; 0 -> aucune replication",
         {
           insuff <- function(o, b) identical(o$motif, MOTIF_MC_REPLIC_INSUFFISANTES) &&
             is.na(o$p_mc) && is.na(o$err_mc) && identical(o$B_effectif, b)
           o1 <- engine_p_mc(c(3, NA, Inf), 2, "haut")
           o49 <- engine_p_mc(c(1:49, rep(NA, 50)), 20, "deux")
           o49c <- engine_p_mc(rep(2, 49), 2, "deux")
           o50 <- engine_p_mc(c(1:50, rep(NaN, 49)), 20, "deux")
           o0 <- engine_p_mc(rep(NA_real_, 99), 2, "haut")
           B_MIN_DEGENERESCENCE == 50 &&
             grepl("B_MIN_DEGENERESCENCE = 50", MOTIF_MC_REPLIC_INSUFFISANTES, fixed = TRUE) &&
             insuff(o1, 1) && insuff(o49, 49) && insuff(o49c, 49) &&
             is.na(o50$motif) && identical(o50$B_effectif, 50) &&
             proche(o50$p_mc, 2 * 21 / 51) && proche(o50$granularite, 2 / 51) &&
             identical(o0$motif, MOTIF_MC_AUCUNE_REPLIC) && identical(o0$B_effectif, 0)
         })
verifier("engine_p_mc : loi ponctuelle, observee hors de l'atome -> motif atome hors obs, p_mc NA",
         {
           o <- engine_p_mc(rep(2, 50), 3, "haut")
           identical(o$motif, MOTIF_MC_ATOME_HORS_OBS) && is.na(o$p_mc) && is.na(o$err_mc)
         })
# run_engine() refuse B < B_MIN_USAGE = 99 (constat C1 de la revue finale
# d'E1) : la branche "sous B_MIN_DEGENERESCENCE" est exercee par
# usp_bootstrap() et usp_tests() appeles directement, non bornes.
# B = 2 (#128) : toutes les p_mc absentes, motif replications insuffisantes ;
# Smirnov et Cox-Stuart gardent leur p exacte (motif sans degenerescence) ;
# une ligne sans p exacte avec p non simulee devient un diagnostic, sans
# repli (RESET, #181) ;
# une ligne sans aucune p reste un test INFO avec la phrase de #128 (sup-F).
verifier("usp_bootstrap(B = 2) + usp_tests() : motif replications insuffisantes ; p exactes gardees, diagnostic sans repli (#181), test sans p-value",
         {
           b2 <- usp_bootstrap(fit, B = 2, seed = 20260831)
           t2 <- usp_tests(fit, b2, methode = "premium")
           # p exacte gardee : Durbin-Watson (Smirnov, temoin avant #299, est
           # depuis un diagnostic par decision, sans p retenue).
           sm <- ligne(t2, "Autocorrelation d'ordre 1 (Durbin-Watson)")
           cs <- ligne(t2, "Tendance par signes du ratio S/P")
           rs <- ligne(t2, "RESET (forme fonctionnelle)")
           sf <- ligne(t2, "Rupture de niveau (sup-F)")
           identical(sm$nature_p, "exacte") && is.finite(sm$p_retenue) &&
             is.finite(cs$p_exacte) && identical(cs$type, "diagnostic") &&
             all(b2$motif_mc == MOTIF_MC_REPLIC_INSUFFISANTES) && all(is.na(b2$p_mc)) &&
             identical(rs$type, "diagnostic") && identical(rs$verdict, "INFO") &&
             is.na(rs$p_retenue) && is.na(rs$nature_p) && is.finite(rs$p_asymptotique) &&
             startsWith(rs$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_REPLIC_INSUFFISANTES,
                                          ", p non simulee (loi du champ loi) non retenue.")) &&
             identical(sf$type, "test") && identical(sf$verdict, "INFO") && is.na(sf$p_retenue) &&
             startsWith(sf$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_REPLIC_INSUFFISANTES,
                                          ", aucune p-value disponible sur ces donnees : aucun verdict."))
         })
verifier("run_engine(B = 2) refuse : erreur d'usage citant B_MIN_USAGE",
         {
           e <- tryCatch(run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                                    nature_donnees = "brutes", B = 2, seed = 20260831,
                                    date_reference = DATE_REFERENCE_TESTS),
                         error = function(e) e)
           inherits(e, "error") && startsWith(conditionMessage(e), "B = 2 : ") &&
             grepl("au moins egal a 99 (B_MIN_USAGE)", conditionMessage(e), fixed = TRUE)
         })
cat_synth <- list(
  A = .mc_entree(function(e) e$v, "haut", degenere = function(e) TRUE),
  B = .mc_entree(function(e) e$v, "haut", degenere = function(e) FALSE),
  C = .mc_entree(function(e) NA_real_, "haut", non_definie = function(e) "motif du catalogue"),
  D = .mc_entree(function(e) NA_real_, "haut"))
sim_synth <- matrix(rep(1:99, 4), 99, 4, dimnames = list(NULL, c("A", "B", "C", "D")))
obs_synth <- c(A = 70, B = 70, C = NA_real_, D = NA_real_)
mc_synth <- .mc_p_values(sim_synth, obs_synth, cat_synth, e = list(v = 70))
verifier(".mc_p_values : degenere(e) TRUE -> p_mc NA, motif de la condition du catalogue ; FALSE -> inchange",
         is.na(mc_synth$p_mc[["A"]]) && is.na(mc_synth$err_mc[["A"]]) &&
         identical(mc_synth$motif_mc[["A"]], MOTIF_MC_CONDITION) &&
         proche(mc_synth$p_mc[["B"]], 0.31) && is.na(mc_synth$motif_mc[["B"]]))
verifier(".mc_p_values : non_definie remplace le motif generique ; sans elle, motif generique",
         identical(mc_synth$motif_mc[["C"]], "motif du catalogue") &&
         identical(mc_synth$motif_mc[["D"]], MOTIF_MC_OBS_NON_FINIE))
verifier(".mc_p_values : sans contexte, conditions du catalogue non evaluees (compatibilite)",
         proche(.mc_p_values(sim_synth, obs_synth, cat_synth)$p_mc[["A"]], 0.31))
verifier(".mc_entree : degenere ou non_definie autre qu'une fonction refuse ; degenere non logique refuse",
         leve_erreur(.mc_entree(function(e) 1, "haut", degenere = TRUE)) &&
         leve_erreur(.mc_entree(function(e) 1, "haut", non_definie = "x")) &&
         leve_erreur(.mc_p_values(sim_synth[, "A", drop = FALSE], c(A = 7),
                                  list(A = .mc_entree(function(e) 1, "haut",
                                                      degenere = function(e) NA)), e = list())))
reg_motif <- function(motif) engine_registre_tests(
  list(p_mc = c(S = NA_real_), err_mc = c(S = NA_real_), motif_mc = c(S = motif)),
  list(S = .mc_entree(function(e) 1, "haut")), 0.10, "Monte-Carlo")
verifier("add() : motif de degenerescence -> diagnostic INFO, aucune p retenue meme avec p exacte ou asymptotique",
         {
           ok <- vapply(c(MOTIF_MC_CONDITION, MOTIF_MC_DISPERSION_NULLE, MOTIF_MC_ATOME_HORS_OBS),
                        function(m) {
             r <- reg_motif(m); r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.5, p_as = 0.3, mc_nom = "S")
             l <- r$lignes()[[1]]
             identical(l$type, "diagnostic") && identical(l$verdict, "INFO") &&
               is.na(l$p_retenue) && startsWith(l$detail, m)
           }, logical(1))
           all(ok)
         })
# Cas construit (#126, point 1) : 60 simulations toutes egales a 2, observee
# 3 ; le motif est produit par engine_p_mc() via .mc_p_values(), puis lu par
# add(). Le detail porte le motif, la phrase de DETAIL_MC_ATOME_HORS_OBS et le
# detail de l'appelant, sans l'ecart observee - atome (grandeur de bruit).
verifier("add() : loi simulee ponctuelle hors de l'atome -> diagnostic INFO, detail complete (#126)",
         {
           cat_at <- list(S = .mc_entree(function(e) e$v, "haut"))
           mc_at <- .mc_p_values(matrix(2, 60, 1, dimnames = list(NULL, "S")), c(S = 3),
                                 cat_at, e = list(v = 3))
           r <- engine_registre_tests(mc_at, cat_at, 0.10, "Monte-Carlo")
           r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.5, mc_nom = "S", detail = "detail appelant")
           l <- r$lignes()[[1]]
           attendu <- paste0(MOTIF_MC_ATOME_HORS_OBS, " : aucune p-value retenue. ",
                             DETAIL_MC_ATOME_HORS_OBS, " detail appelant")
           identical(mc_at$motif_mc[["S"]], MOTIF_MC_ATOME_HORS_OBS) &&
             identical(l$type, "diagnostic") && identical(l$verdict, "INFO") &&
             is.na(l$p_retenue) && identical(l$detail, attendu) &&
             grepl(paste("Aucune simulation sous le modele ajuste ne reproduit la valeur",
                         "observee : incompatibilite du modele avec les donnees ou asymetrie",
                         "de calcul entre observe et simule, a examiner avant toute conclusion."),
                   l$detail, fixed = TRUE) &&
             !grepl("(loi simulee ponctuelle)", l$detail, fixed = TRUE)
         })
# Controle negatif (#126, constat C2 d'audit) : les autres motifs de
# degenerescence et une ligne sans motif ne recoivent pas la phrase ; detail
# inchange pour eux (prefixe du motif puis detail de l'appelant).
verifier("add() : dispersion nulle, condition du catalogue, ligne sans motif -> detail sans la phrase de l'atome hors obs",
         {
           ok <- vapply(c(MOTIF_MC_DISPERSION_NULLE, MOTIF_MC_CONDITION), function(m) {
             r <- reg_motif(m); r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", detail = "d")
             identical(r$lignes()[[1]]$detail,
                       paste0(m, " : aucune p-value retenue. d"))
           }, logical(1))
           r0 <- engine_registre_tests(list(p_mc = c(S = 0.4), err_mc = c(S = 0.01),
                                            motif_mc = c(S = NA_character_)),
                                       list(S = .mc_entree(function(e) 1, "haut")),
                                       0.10, "Monte-Carlo")
           r0$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", detail = "d")
           l0 <- r0$lignes()[[1]]
           all(ok) && identical(l0$detail, "d") && identical(l0$type, "test") &&
             !grepl(DETAIL_MC_ATOME_HORS_OBS, l0$detail, fixed = TRUE) &&
             identical(.complement_motif_mc(NA_character_), character(0))
         })
verifier("add() : statistique observee non finie sans p exacte -> non applicable avec le motif",
         {
           r <- reg_motif(MOTIF_MC_OBS_NON_FINIE); r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S")
           l <- r$lignes()[[1]]
           identical(l$type, "non applicable") && identical(l$verdict, "INFO") &&
             startsWith(l$detail, MOTIF_MC_OBS_NON_FINIE)
         })
verifier("add() : aucune replication finie avec p non simulee -> diagnostic, libelle par defaut, aucun repli (#181)",
         {
           r <- reg_motif(MOTIF_MC_AUCUNE_REPLIC)
           r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S", detail = "d.")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             is.na(l$nature_p) && identical(l$p_asymptotique, 0.3) && identical(l$inoperant, FALSE) &&
             identical(l$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_AUCUNE_REPLIC,
                                        ", p non simulee (loi du champ loi) non retenue. d."))
         })
verifier("add() : libelle_p_as fourni, aucune replication finie -> diagnostic au libelle de l'appelant",
         {
           r <- reg_motif(MOTIF_MC_AUCUNE_REPLIC)
           r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S",
                 libelle_p_as = "p de Student sous le modele auxiliaire MCO")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             identical(l$p_asymptotique, 0.3) &&
             startsWith(l$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_AUCUNE_REPLIC,
                                         ", p de Student sous le modele auxiliaire MCO non retenue"))
         })
verifier("add() : motif present et p exacte finie (hors degenerescence) -> p exacte retenue",
         {
           r <- reg_motif("statistique observee non definie : ex aequo")
           r$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.5, mc_nom = "S")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$nature_p, "exacte") && identical(l$p_retenue, 0.5)
         })
# #469 (avis amont d'actuary sur K3, section 2, point 1) : test inoperant par
# R1 (p_min >= alpha) sans p exacte ni p non simulee, p Monte-Carlo absente
# avec un motif non degenere : le motif suit la phrase "TEST INOPERANT", une
# fois ; avec une p exacte finie (cas (a)), aucun motif.
verifier("add() : inoperant par R1 sans p exacte ni p non simulee, motif non degenere -> motif apres TEST INOPERANT, une fois (#469)",
         {
           ok <- vapply(c(MOTIF_MC_AUCUNE_REPLIC, MOTIF_MC_REPLIC_INSUFFISANTES, MOTIF_MC_REGIME_RARE),
                        function(m) {
             r <- reg_motif(m)
             r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_min = 0.125,
                   effectifs = "m = 4", detail = "d.")
             r$add("F", "t2", "ref", fonction = "usp_tests", mc_nom = "S", p_min = 0.125,
                   detail = paste0("deja : ", m, "."))
             l <- r$lignes()
             identical(l[[1]]$type, "diagnostic") && identical(l[[1]]$verdict, "INFO") &&
               identical(l[[1]]$inoperant, TRUE) && is.na(l[[1]]$p_retenue) &&
               identical(l[[1]]$detail, paste0(
                 "TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = 0.1250",
                 " (m = 4), aucun verdict. Monte-Carlo indisponible : ", m, ". d.")) &&
               identical(l[[2]]$detail, paste0(
                 "TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = 0.1250,",
                 " aucun verdict. deja : ", m, "."))
           }, logical(1))
           all(ok)
         })
verifier("add() : inoperant par R1 avec p exacte finie et motif non degenere -> aucun motif (#469, cas (a))",
         {
           r <- reg_motif(MOTIF_MC_REPLIC_INSUFFISANTES)
           r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_ex = 1, p_min = 0.125,
                 detail = "d.")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$inoperant, TRUE) &&
             identical(l$detail, paste("TEST INOPERANT au seuil alpha = 0.1 : p-value minimale",
                                       "atteignable = 0.1250, aucun verdict. d.")) &&
             !grepl("Monte-Carlo indisponible", l$detail, fixed = TRUE)
         })
# Fixture du cas (b) par usp_tests() et mw_tests() (appel direct, B = 20 <
# B_MIN_DEGENERESCENCE : motif MOTIF_MC_REPLIC_INSUFFISANTES) : Cox-Stuart sur
# donnees_ln_interieur.csv (pi_t variable, pas de p exacte ; p_min = 0,125 a
# m = 4) et correlation entre colonnes adjacentes sur un triangle 5 x 5
# (p_min = 1/3). Temoin du cas (a) : Cox-Stuart sur donnees_ln.csv (delta a la
# borne 1, p exacte finie).
verifier("usp_tests() et mw_tests(), B = 20 : Cox-Stuart (pi_t variable) et CorrDev inoperants avec le motif ; Cox-Stuart a p exacte sans motif (#469)",
         {
           ph <- function(pm, eff) paste0(
             "TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = ", pm, " (",
             eff, "), aucun verdict. Monte-Carlo indisponible : ", MOTIF_MC_REPLIC_INSUFFISANTES, ". ")
           cs <- function(f) {
             b <- usp_bootstrap(f, B = 20, seed = 20260831)
             ligne(usp_tests(f, b, 0.10, methode = "premium"), "Tendance par signes du ratio S/P")
           }
           j2 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
           j1 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
           l2 <- cs(usp_ajuster(j2$xt, j2$yt)); l1 <- cs(usp_ajuster(j1$xt, j1$yt))
           t5 <- matrix(NA_real_, 5, 5)
           t5[1, ] <- c(100, 150, 180, 190, 195); t5[2, 1:4] <- c(110, 160, 190, 200)
           t5[3, 1:3] <- c(120, 185, 220); t5[4, 1:2] <- c(130, 200); t5[5, 1] <- 140
           a5 <- mw_ajuster(t5)
           lc <- ligne(mw_tests(a5, mw_bootstrap(a5, B = 20, seed = 20260831), 0.10),
                       "Correlation entre annees de developpement adjacentes")
           un <- function(l) lengths(regmatches(l$detail, gregexpr(MOTIF_MC_REPLIC_INSUFFISANTES,
                                                                    l$detail, fixed = TRUE))) == 1L
           !is.finite(l2$p_exacte) && !is.finite(l2$p_asymptotique) && identical(l2$inoperant, TRUE) &&
             identical(l2$verdict, "INFO") &&
             startsWith(l2$detail, ph("0.1250", "m = 4 differences non nulles")) && un(l2) &&
             !is.finite(lc$p_exacte) && !is.finite(lc$p_asymptotique) && identical(lc$inoperant, TRUE) &&
             startsWith(lc$detail, ph("0.3333", "paires de colonnes n_k = 3")) && un(lc) &&
             is.finite(l1$p_exacte) && identical(l1$inoperant, TRUE) &&
             startsWith(l1$detail, "TEST INOPERANT") &&
             !grepl("Monte-Carlo indisponible", l1$detail, fixed = TRUE)
         })
# #181 (avis d'actuary, option c) : une p Monte-Carlo absente sans motif lu
# est refusee, le motif n'etant jamais devine ; une p Monte-Carlo presente
# reste lue sans motif_mc.
verifier("add() : bootstrap sans champ motif_mc (objet anterieur), p_mc absente -> erreur",
         {
           r <- engine_registre_tests(list(p_mc = c(S = NA_real_), err_mc = c(S = NA_real_)),
                                      list(S = .mc_entree(function(e) 1, "haut")), 0.10, "MC")
           m <- tryCatch({ r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S"); "" },
                         error = function(e) conditionMessage(e))
           identical(m, "add() : p Monte-Carlo absente sans motif d'indisponibilite dans le bootstrap : S (t)")
         })
verifier("add() : motif_mc present mais NA pour une p_mc absente -> erreur ; p_mc presente sans motif_mc -> lue",
         {
           r <- engine_registre_tests(list(p_mc = c(S = NA_real_), err_mc = c(S = NA_real_),
                                           motif_mc = c(S = NA_character_)),
                                      list(S = .mc_entree(function(e) 1, "haut")), 0.10, "MC")
           e1 <- tryCatch({ r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S"); FALSE },
                          error = function(e) TRUE)
           r2 <- engine_registre_tests(list(p_mc = c(S = 0.4), err_mc = c(S = 0.01)),
                                       list(S = .mc_entree(function(e) 1, "haut")), 0.10, "MC")
           r2$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S")
           e1 && identical(r2$lignes()[[1]]$nature_p, "MC") && identical(r2$lignes()[[1]]$p_retenue, 0.4)
         })

## --- 4. usp_tests() : constante, TOST, pente, Fisher, AD, CvM ---------------
tt <- usp_tests(fit, boot_fictif(fit), methode = "premium")
verifier("usp_tests : 44 lignes sans jackknife, IC ni LR sur delta (49 par run_engine() ; LB1r retiree, #303 ; trois lignes retirees, #302 ; ligne Student ajoutee, #423 ; ligne de Bartels ajoutee, #48) ; toute ligne non-test sort INFO (M7)",
         length(tt) == 44L &&
         all(vapply(Filter(function(l) !identical(l$type, "test"), tt),
                    function(l) identical(l$verdict, "INFO") && is.na(l$sens), logical(1))))
verifier("usp_tests : chaque ligne porte un champ p_min (NA pour une loi continue)",
         all(vapply(tt, function(l) "p_min" %in% names(l), logical(1))) &&
         is.na(ligne(tt, "Shapiro-Wilk sur residus standardises")$p_min))
verifier("Constante (R5) : p_exacte NA, p_asymptotique = p de Student de test_intercept(), p Monte-Carlo retenue",
         {
           l <- ligne(tt, "Nullite de la constante (proportionnalite stricte)")
           is.na(l$p_exacte) && identical(l$p_asymptotique, test_intercept(x, y, fit$pi)$p) &&
             identical(l$p_retenue, 0.5) && identical(l$nature_p, "Monte-Carlo (bootstrap parametrique)")
         })
verifier("Constante sans p Monte-Carlo (motif aucune replication finie) : INFO, p_retenue NA, p_asymptotique conservee",
         {
           t0 <- usp_tests(fit, boot_fictif(fit, motif = c(Intercept = MOTIF_MC_AUCUNE_REPLIC)),
                           methode = "premium")
           l <- ligne(t0, "Nullite de la constante (proportionnalite stricte)")
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             identical(l$p_asymptotique, test_intercept(x, y, fit$pi)$p) && grepl("non retenue", l$loi, fixed = TRUE)
         })
verifier("Spearman et Mann-Kendall : un ex aequo dans r -> p_min NA ; Spearman-volume : ex aequo dans x -> NA",
         {
           y2 <- y; y2[2] <- x[2] * y[1] / x[1]          # r_2 = r_1
           f2 <- usp_ajuster(x, y2); t2 <- usp_tests(f2, boot_fictif(f2), methode = "premium")
           x3 <- x; x3[2] <- x[1]; y3 <- y * x3 / x       # x_2 = x_1, ratios conserves
           f3 <- usp_ajuster(x3, y3); t3 <- usp_tests(f3, boot_fictif(f3), methode = "premium")
           anyDuplicated(y2 / x) > 0 &&
             all(vapply(c("Independance ratio S/P vs volume", "Correlation ratio S/P vs temps",
                          "Tendance monotone du ratio S/P"),
                        function(n) is.na(ligne(t2, n)$p_min), logical(1))) &&
             is.na(ligne(t3, "Independance ratio S/P vs volume")$p_min) &&
             isTRUE(proche(ligne(t3, "Correlation ratio S/P vs temps")$p_min, 2 / factorial(8), rel = 1e-12))
         })
# #215 (decision P3 du mainteneur du 07/10/2026) : modele auxiliaire pondere,
# poids estimes ; p exacte NA dans les deux branches de marge, p rangee dans
# p_asymptotique et retenue hors hierarchie.
# Marges theta_equiv = 1,5 (rho = 0.61) et delta_equiv = 150 (rho = 0.52) :
# la ligne reste un test ; aux marges par defaut et delta_equiv = 5, elle est
# un diagnostic depuis #298 (regle R14), sans p retenue (section 4 ter).
verifier("TOST (R5, #215) : nature 'modele auxiliaire pondere' dans les deux branches de marge, p_exacte NA, p retenue = p_asymptotique",
         {
           a <- ligne(usp_tests(fit, boot_fictif(fit), theta_equiv = 1.5, methode = "premium"),
                      "Equivalence de la constante a zero (TOST)")
           t2 <- usp_tests(fit, boot_fictif(fit), delta_equiv = 150, methode = "premium")
           b <- ligne(t2, "Equivalence de la constante a zero (TOST)")
           identical(a$nature_p, paste("sous le modele auxiliaire pondere : loi de Student (poids estimes),",
                                       "marge estimee sur les donnees")) &&
             identical(b$nature_p, paste("sous le modele auxiliaire pondere : loi de Student (poids estimes),",
                                         "marge fixee a priori")) &&
             is.na(a$p_exacte) && is.na(b$p_exacte) &&
             is.finite(a$p_asymptotique) && identical(a$p_retenue, a$p_asymptotique) &&
             is.finite(b$p_asymptotique) && identical(b$p_retenue, b$p_asymptotique)
         })
verifier("usp_identifiabilite_pente : lambda = sqrt(T-1) CV(x) beta / sigma et puissance = pt(, ncp) recalcules",
         {
           ip <- usp_identifiabilite_pente(x, fit$beta, fit$sigma, 0.10)
           lam <- sqrt(7) * stats::sd(x) / mean(x) * fit$beta / fit$sigma
           q <- stats::qt(0.95, 6)
           pw <- stats::pt(-q, 6, ncp = lam) + 1 - stats::pt(q, 6, ncp = lam)
           proche(ip$lambda, lam, rel = 1e-12) && proche(ip$puissance, pw, rel = 1e-10) &&
             round(ip$lambda, 2) == 1.78 && round(ip$puissance, 2) == 0.47
         })
# Volumes resserres (CV 3 %) ou disperses (CV 30 %), ratios S/P conserves.
fit_cv <- function(cv) {
  xc <- mean(x) * (1 + cv * as.numeric(scale(x)))
  usp_ajuster(xc, xc * y / x)
}
f03 <- fit_cv(0.03); f30 <- fit_cv(0.30)
t03 <- usp_tests(f03, boot_fictif(f03), methode = "premium")
t30 <- usp_tests(f30, boot_fictif(f30), methode = "premium")
pente <- "Test de Pitman sur la pente (lien positif pertes / volume)"
fisher <- "Test de Fisher (significativite globale)"
NAT_PITMAN <- "exacte par permutation (H0 : y independant de x, hors modele reglementaire)"
NAT_PITMAN_MC <- "Monte-Carlo (permutations aleatoires ; H0 : y independant de x)"
verifier("usp_identifiabilite_pente(unilateral = TRUE) : puissance = P(t > t(1-alpha, T-2) | ncp) ; J1 0,6461 (#169)",
         {
           ip <- usp_identifiabilite_pente(x, fit$beta, fit$sigma, 0.10, unilateral = TRUE)
           lam <- sqrt(7) * stats::sd(x) / mean(x) * fit$beta / fit$sigma
           proche(ip$puissance, stats::pt(stats::qt(0.90, 6), 6, ncp = lam, lower.tail = FALSE),
                  rel = 1e-12) && round(ip$puissance, 4) == 0.6461
         })
# Regle R4 retiree par D1-Fb (#218, #230) : la ligne de la pente est un test
# des qu'elle est applicable (seule R1 la bascule) ; la puissance approchee a
# posteriori n'est plus qu'une phrase de contexte, sans repere.
# Depuis #514 (specification finale d'actuary, U3) : la puissance est une
# parenthese de la phrase d'usage, lambda et sa definition sont dans la fiche ;
# a lien observe nul ou negatif, aucune parenthese.
PHRASE_PUISSANCE <- "\\(puissance approchee a posteriori = ([0-9]+\\.[0-9]{2})\\)"
FIN_PITMAN_514 <- paste("une ALERTE ou un ECHEC un lien non demontre. A lire avec \"Test de",
                        "Student sur la pente (modele auxiliaire MCO)\" et \"Coefficient de",
                        "determination R2\".")
# Valeur imprimee de la puissance ; NULL si absente.
puissance_imprimee <- function(d) {
  m <- regmatches(d, regexec(PHRASE_PUISSANCE, d))[[1]]
  if (length(m) == 2L) as.numeric(m[2]) else NULL
}
sans_repere_r4 <- function(d)
  !grepl("IDENTIFIABLE", d, ignore.case = TRUE) && !grepl("repere conventionnel", d, fixed = TRUE) &&
    !grepl(">= 0.5", d, fixed = TRUE) && !grepl("< 0.5", d, fixed = TRUE)
verifier("Pente (R4 retiree, #218) et Fisher : CV(x) = 3 %, CV(x) = 30 % et J1 -> pente test ; Fisher toujours diagnostic",
         {
           identical(ligne(t03, pente)$type, "test") &&
             identical(ligne(t30, pente)$type, "test") && identical(ligne(tt, pente)$type, "test") &&
             all(vapply(list(tt, t03, t30), function(t)
               identical(ligne(t, fisher)$type, "diagnostic") &&
                 identical(ligne(t, fisher)$verdict, "INFO") && is.na(ligne(t, fisher)$p_retenue) &&
                 is.na(ligne(t, fisher)$nature_p) && is.finite(ligne(t, fisher)$p_asymptotique) &&
                 grepl("porte la meme p (F = t^2)", ligne(t, fisher)$detail, fixed = TRUE),
               logical(1)))
         })
verifier("Pente CV(x) = 3 % (D1-Fb, critere (b)) : type test, phrase de contexte avec puissance approchee < 0,5 imprimee, aucun repere",
         {
           d <- ligne(t03, pente); v <- puissance_imprimee(d$detail)
           ip <- usp_identifiabilite_pente(f03$x, f03$beta, f03$sigma, 0.10, unilateral = TRUE)
           identical(d$type, "test") && identical(d$inoperant, FALSE) && !is.null(v) && v[1] < 0.5 &&
             identical(v, round(ip$puissance, 2)) && sans_repere_r4(d$detail) &&
             !grepl("lambda", d$detail, fixed = TRUE)
         })
verifier("Pente (J1, critere (c)) : p exacte 4462/40320, nature de la permutation, p de Student unilaterale restituee non retenue, ALERTE, parenthese de contexte 0.65 (#169, #218, #514)",
         {
           l <- ligne(tt, pente)
           identical(l$p_exacte, 4462 / 40320) && identical(l$p_retenue, l$p_exacte) &&
             identical(l$nature_p, NAT_PITMAN) && identical(l$verdict, "ALERTE") &&
             identical(l$type, "test") &&
             identical(l$fonction, "usp_permutation_pente") && identical(l$p_min, 1 / 40320) &&
             proche(l$p_asymptotique, stats::pt(l$stat, 6, lower.tail = FALSE), rel = 1e-12) &&
             identical(puissance_imprimee(l$detail), 0.65) &&
             grepl("= 0.65", l$detail, fixed = TRUE) && !grepl("lambda", l$detail, fixed = TRUE) &&
             sans_repere_r4(l$detail)
         })
# Lien negatif (#230, critere (a)) : y positifs decroissants en x, r = -0,87 ;
# usp_ajuster() converge (code 0). Avant D1-Fb : diagnostic "PENTE NON
# IDENTIFIABLE" ; desormais test, ECHEC, sans puissance restituee.
x_neg <- c(100, 150, 200, 300, 400, 500, 600, 700)
y_neg <- c(95, 110, 80, 90, 75, 70, 60, 65)
f_neg <- usp_ajuster(x_neg, y_neg)
t_neg <- usp_tests(f_neg, boot_fictif(f_neg), methode = "premium")
verifier("Pente a r < 0 (#230, critere (a)) : usp_ajuster() converge, ligne test, ECHEC, sans parenthese de puissance (#514), ni IDENTIFIABLE ni puissance a posteriori",
         {
           l <- ligne(t_neg, pente)
           identical(f_neg$convergence, 0L) && stats::cor(x_neg, y_neg) < 0 && l$stat < 0 &&
             identical(l$type, "test") && identical(l$verdict, "ECHEC") && identical(l$inoperant, FALSE) &&
             identical(l$p_retenue, l$p_exacte) &&
             endsWith(l$detail, paste0("lien positif pertes / volume, qui peut aussi venir d'une ",
                                       "dispersion liee au volume ou d'une tendance commune, ",
                                       FIN_PITMAN_514)) &&
             !grepl("IDENTIFIABLE", l$detail, ignore.case = TRUE) &&
             !grepl("puissance approchee a posteriori", l$detail, fixed = TRUE)
         })
# Jeu (xi, yi) de test_controles_numeriques.R (J2, delta interieur).
xi <- c(50, 80, 120, 200, 300, 150, 90, 60)
yi <- c(29.92, 56.9, 101.25, 123.06, 207.23, 105.91, 68.59, 40.05)
f_i <- usp_ajuster(xi, yi)
t_i <- usp_tests(f_i, boot_fictif(f_i), methode = "premium")
verifier("Pente et Fisher (#169) : jeu J2, p = p_min = 1/40320, OK ; Fisher diagnostic, loi F(1,6), p F bilaterale restituee",
         {
           m <- ligne(t_i, pente); f <- ligne(t_i, fisher)
           identical(m$type, "test") && identical(m$p_exacte, 1 / 40320) && identical(m$p_min, 1 / 40320) &&
             identical(m$verdict, "OK") && identical(m$nature_p, NAT_PITMAN) &&
             identical(f$type, "diagnostic") && grepl("^F\\(1,6\\)", f$loi) &&
             proche(f$p_asymptotique, stats::pf(f$stat, 1, 6, lower.tail = FALSE), rel = 1e-10)
         })
## --- 4 ter. Ligne Student sur la pente (#423) ---------------------------------
# Specification d'actuary (commentaire 6588872570 de #423), decisions Q-46-13
# a Q-46-18 du mainteneur (02/11/2026) : ligne diagnostic entre Pitman et
# Fisher, verdict INFO sans p retenue, p de Student t(T-2) bilaterale en
# p_asymptotique, egale a la p de Fisher (F = t^2) ; la p de Student
# unilaterale de la ligne Pitman est gardee, et qualifiee dans le detail.
# Textes ecrits en dur.
student <- "Test de Student sur la pente (modele auxiliaire MCO)"
# Textes de #514 (specification finale d'actuary, U3 a U5 : usage, lignes
# liees) ; la justification de la p de Student unilaterale de Pitman
# (theoreme central limite combinatoire, queue sous p_min) est dans la fiche.
TXT_STUDENT423 <- paste(
  "Signe et intensite du lien pertes / volume sous le modele auxiliaire MCO (non",
  "reglementaire), pour information. Diagnostic sans verdict : la ligne \"Test de",
  "Pitman sur la pente (lien positif pertes / volume)\" fait foi, \"Test de Fisher",
  "(significativite globale)\" porte la meme p (F = t^2).")
TXT_PITMAN_STUDENT423 <- "A lire avec \"Test de Student sur la pente (modele auxiliaire MCO)\""
TXT_FISHER423 <- paste(
  "Significativite globale de la regression de y sur x sous le modele auxiliaire",
  "MCO, pour information. Diagnostic sans verdict : la ligne \"Test de Pitman sur",
  "la pente (lien positif pertes / volume)\" fait foi, \"Test de Student sur la",
  "pente (modele auxiliaire MCO)\" porte la meme p (F = t^2).")
# Jeux applicables : J1, CV(x) = 3 % et 30 %, J2 (delta interieur), lien
# negatif (t < 0).
jeux423 <- list(J1 = list(t = tt, x = x, y = y), CV3 = list(t = t03, x = f03$x, y = f03$y),
                CV30 = list(t = t30, x = f30$x, y = f30$y), J2 = list(t = t_i, x = xi, y = yi),
                neg = list(t = t_neg, x = x_neg, y = y_neg))
verifier("Student (#423) : J1, CV 3 %, CV 30 %, J2, lien negatif -> ligne entre Pitman et Fisher, diagnostic INFO, p_retenue NA, champs de la specification, detail exact",
         {
           pb <- character(0)
           for (k in names(jeux423)) {
             tk <- jeux423[[k]]$t; noms <- vapply(tk, function(l) l$test, "")
             i <- match(pente, noms)
             l <- ligne(tk, student); m <- ligne(tk, pente)
             if (!(identical(noms[i + 1L], student) && identical(noms[i + 2L], fisher) &&
                   sum(noms == student) == 1L &&
                   identical(l$famille, m$famille) && identical(l$type, "diagnostic") &&
                   identical(l$verdict, "INFO") && is.na(l$p_retenue) && is.na(l$nature_p) &&
                   is.na(l$sens) && identical(l$inoperant, FALSE) &&
                   identical(l$fonction, "test_lm_complet") &&
                   identical(l$reference, "Student (1908), Biometrika 6 ; Fisher (1922), JRSS 85") &&
                   identical(l$base, ligne(tk, fisher)$base) && identical(l$variante, ligne(tk, fisher)$variante) &&
                   identical(l$H0, "b = 0") && identical(l$H1, "b != 0") &&
                   identical(l$stat_nom, "t") && identical(l$stat, m$stat) &&
                   identical(l$loi, "t(6) exacte sous le modele auxiliaire MCO (erreurs i.i.d. normales homoscedastiques)") &&
                   is.na(l$estim_nom) && is.na(l$estim) &&
                   is.na(l$p_exacte) && is.na(l$p_mc) && is.na(l$err_mc) &&
                   is.na(l$p_min) && is.na(l$p_min_mc) && is.na(l$mc_nom) &&
                   identical(l$detail, TXT_STUDENT423)))
               pb <- c(pb, k)
           }
           if (length(pb)) paste("jeux :", paste(pb, collapse = ", ")) else TRUE
         })
verifier("Student (#423) : p = 2 pt(-|t|, T-2) = Pr(>|t|) de summary.lm et = p de Fisher a 1e-12 pres, sur les cinq jeux",
         all(vapply(jeux423, function(j) {
           l <- ligne(j$t, student); fi <- ligne(j$t, fisher)
           xx <- j$x; yy <- j$y
           pr <- summary(stats::lm(yy ~ xx))$coefficients["xx", "Pr(>|t|)"]
           is.finite(l$p_asymptotique) &&
             isTRUE(proche(l$p_asymptotique, 2 * stats::pt(-abs(l$stat), 6), rel = 0, abs = 1e-12)) &&
             isTRUE(proche(l$p_asymptotique, fi$p_asymptotique, rel = 0, abs = 1e-12)) &&
             identical(l$p_asymptotique, pr)
         }, logical(1))))
verifier("Pitman (#423) : p asymptotique inchangee = pt(t, T-2, lower.tail = FALSE) (meme expression qu'avant #423), moitie de la p de Student bilaterale a t > 0 ; p retenue, nature, p_min inchanges ; nouvelle phrase, ancienne absente",
         all(vapply(jeux423, function(j) {
           m <- ligne(j$t, pente); l <- ligne(j$t, student)
           t0 <- test_lm_complet(j$x, j$y)$t_pente
           demi <- if (m$stat > 0) l$p_asymptotique / 2 else 1 - l$p_asymptotique / 2
           identical(m$p_asymptotique, stats::pt(t0, 6, lower.tail = FALSE)) &&
             isTRUE(proche(m$p_asymptotique, demi, rel = 1e-10)) &&
             identical(m$p_retenue, m$p_exacte) && identical(m$nature_p, NAT_PITMAN) &&
             identical(m$p_min, 1 / 40320) &&
             grepl(TXT_PITMAN_STUDENT423, m$detail, fixed = TRUE) &&
             !grepl("(t(T-2) exacte sous le modele auxiliaire MCO seulement)", m$detail, fixed = TRUE)
         }, logical(1))))
verifier("Fisher (#423) : detail applicable = texte de la specification (egalite avec la ligne Student), type, loi et p inchanges",
         all(vapply(jeux423, function(j) {
           fi <- ligne(j$t, fisher)
           identical(fi$detail, TXT_FISHER423) && identical(fi$type, "diagnostic") &&
             identical(fi$verdict, "INFO") && identical(fi$loi, "F(1,6) exacte sous le modele auxiliaire MCO")
         }, logical(1))))
## --- 4 bis. Test de Pitman : usp_permutation_pente() (#169) ------------------
# Enumeration independante : boucle naive sur les T! appariements (stats::cor).
naive_perm <- function(x, y, uni) {
  P <- as.matrix(expand.grid(rep(list(seq_along(x)), length(x))))
  P <- P[apply(P, 1, function(v) !anyDuplicated(v)), , drop = FALSE]
  r0 <- stats::cor(x, y); r <- apply(P, 1, function(p) stats::cor(x, y[p]))
  (if (uni) sum(r >= r0 - 1e-12) else sum(abs(r) >= abs(r0) - 1e-12)) / nrow(P)
}
verifier("usp_permutation_pente : enumeration = boucle naive (T = 4, 5 ; unilateral et bilateral ; ex aequo compris)",
         {
           ok <- TRUE
           for (T_ in 4:5) for (i in 1:12) {
             xs <- 50 + 30 * ((i * seq_len(T_) * 7) %% 11); ys <- round(xs * (1 + ((i + seq_len(T_)) %% 5) / 7) / 20)
             if (stats::sd(xs) == 0 || stats::sd(ys) == 0) next
             for (u in c(TRUE, FALSE))
               ok <- ok && proche(usp_permutation_pente(xs, ys, unilateral = u)$p, naive_perm(xs, ys, u), rel = 1e-12)
           }
           ok
         })
verifier("usp_permutation_pente : J1 4462/40320 unilateral, 8515/40320 bilateral ; p >= 1/T! ; invariances d'echelle et de translation",
         {
           u <- usp_permutation_pente(x, y); b <- usp_permutation_pente(x, y, unilateral = FALSE)
           identical(u$p, 4462 / 40320) && identical(b$p, 8515 / 40320) && u$p >= 1 / 40320 &&
             identical(u$methode, "enumeration") && identical(u$n_perm, 40320) &&
             all(vapply(list(usp_permutation_pente(x, 1e3 * y), usp_permutation_pente(x, 1e-3 * y),
                             usp_permutation_pente(x, y + 50), usp_permutation_pente(1e3 * x, y)),
                        function(v) identical(v$p, u$p), logical(1)))
         })
verifier("usp_permutation_pente : p_min avec ex aequo, formule (T >= 10) = enumeration (T = 5) ; y = (1,1,1,1,2) -> 0,2",
         {
           ok <- TRUE
           for (i in 1:40) {
             xs <- 10 * (1 + (i * c(1, 3, 5, 7, 9)) %% 4); ys <- 1 + (i * c(2, 3, 5, 7, 11)) %% 3
             if (stats::sd(xs) == 0 || stats::sd(ys) == 0) next
             xa <- engine_aplatir_ex_aequo(xs, plancher = 0); o <- order(xa)
             f <- .usp_nb_appariements(xa[o], sort(engine_aplatir_ex_aequo(ys, plancher = 0))) / 120
             ok <- ok && proche(usp_permutation_pente(xs, ys)$p_min, f, rel = 1e-12)
           }
           ok && proche(usp_permutation_pente(c(10, 20, 30, 40, 50), c(1, 1, 1, 1, 2))$p_min, 0.2, rel = 1e-12)
         })
verifier("usp_permutation_pente : T = 9 enumeration (362880) ; T = 10 et 12 permutations aleatoires reproductibles, etat RNG restaure, p sur la grille (1+k)/(B+1)",
         {
           x9 <- 100 + 10 * (1:9) + (1:9)^2; y9 <- x9 * (1 + ((1:9) %% 4) / 10)
           p9 <- usp_permutation_pente(x9, y9)
           ok <- identical(p9$methode, "enumeration") && identical(p9$n_perm, 362880)
           for (T_ in c(10, 12)) {
             xs <- 100 + 7 * seq_len(T_) + (seq_len(T_) %% 3) * 5; ys <- xs * (1 + (seq_len(T_) %% 4) / 10)
             set.seed(7); s0 <- .Random.seed; k0 <- RNGkind()
             a <- usp_permutation_pente(xs, ys, B = 199, seed = 3); b <- usp_permutation_pente(xs, ys, B = 199, seed = 3)
             ok <- ok && identical(a, b) && identical(s0, .Random.seed) && identical(k0, RNGkind()) &&
               identical(a$methode, "aleatoire") && identical(a$B, 199) &&
               proche(a$p * 200, round(a$p * 200), rel = 1e-12) && a$p >= 1 / 200 &&
               proche(a$err_mc, sqrt(a$p * (1 - a$p) / 199), rel = 1e-12)
           }
           ok
         })
# Calcul par blocs (#222, point 4) : memes r, dans le meme ordre, que le
# produit de la matrice entiere engine_permutations(T) ; seule
# engine_permutations(T - 1) reste en cache apres une enumeration a T = 9.
verifier(".usp_r_permutations() = produit de la matrice entiere engine_permutations(T) par xc (T = 3 a 9, ordre des lignes compris, ligne 1 = identite) ; apres usp_permutation_pente() a T = 9, cache T8 et non T9 (#222)",
         {
           ok <- TRUE
           t9_avant <- !is.null(.cache_permutations[["T9"]])
           for (T_ in 3:9) {
             xs <- 100 + 7 * seq_len(T_) + (seq_len(T_) %% 3) * 5; ys <- xs * (1 + (seq_len(T_) %% 4) / 10)
             xc <- xs - mean(xs); yc <- ys - mean(ys)
             xc <- xc / sqrt(sum(xc^2)); yc <- yc / sqrt(sum(yc^2))
             P <- engine_permutations(T_)
             ref <- as.vector(matrix(yc[P], nrow(P)) %*% xc)
             rp <- .usp_r_permutations(xc, yc)
             # Tolerance 1e-12 voulue pour la portabilite : l'identite au bit
             # pres n'est mesuree que sous le BLAS de reference (celui de la
             # CI) ; sous un autre BLAS, l'ordre de sommation peut dependre du
             # nombre de lignes du produit (audit leger de #222, constat C1).
             ok <- ok && isTRUE(proche(rp, ref, rel = 0, abs = 1e-12)) &&
               isTRUE(proche(rp[1], sum(xc * yc), rel = 0, abs = 1e-12))
           }
           if (!t9_avant) rm("T9", envir = .cache_permutations)
           x9 <- 100 + 10 * (1:9) + (1:9)^2; y9 <- x9 * (1 + ((1:9) %% 4) / 10)
           invisible(usp_permutation_pente(x9, y9))
           ok && !is.null(.cache_permutations[["T8"]]) &&
             (t9_avant || is.null(.cache_permutations[["T9"]]))
         })
verifier("Pente T = 10 : nature Monte-Carlo des permutations (p_mc_ext), p exacte NA ; B <= 9 -> OK inatteignable dans le detail (#169)",
         {
           xs <- 100 + 7 * (1:10) + ((1:10) %% 3) * 5; ys <- xs * (1 + ((1:10) %% 4) / 10)
           f10 <- usp_ajuster(xs, ys)
           l <- ligne(usp_tests(f10, boot_fictif(f10), methode = "premium",
                                permutation_pente = usp_permutation_pente(xs, ys, B = 199)), pente)
           l9 <- ligne(usp_tests(f10, boot_fictif(f10), methode = "premium",
                                 permutation_pente = usp_permutation_pente(xs, ys, B = 9)), pente)
           identical(l$nature_p, NAT_PITMAN_MC) && is.na(l$p_exacte) && identical(l$p_retenue, l$p_mc) &&
             is.finite(l$err_mc) && !grepl("OK inatteignable", l$detail, fixed = TRUE) &&
             grepl("OK inatteignable", l9$detail, fixed = TRUE) && !identical(l9$verdict, "OK")
         })
verifier("Garde-fou (ADR 0002, point 4) : p de permutation absente sur une ligne applicable -> erreur, jamais la p de Student sous la nature de la permutation",
         {
           pp <- usp_permutation_pente(x, y); pp$p <- NA_real_
           e <- tryCatch(usp_tests(fit, boot_fictif(fit), methode = "premium", permutation_pente = pp),
                         error = function(e) conditionMessage(e))
           is.character(e) && grepl("repli sur la p de Student interdit", e, fixed = TRUE)
         })
verifier("Garde-fou de sens : permutation_pente bilaterale passee a usp_tests() -> erreur (SENS_PITMAN_PENTE)",
         {
           e <- tryCatch(usp_tests(fit, boot_fictif(fit), methode = "premium",
                                   permutation_pente = usp_permutation_pente(x, y, unilateral = FALSE)),
                         error = function(e) conditionMessage(e))
           is.character(e) &&
             grepl("sens de la p de permutation de la pente different de SENS_PITMAN_PENTE", e, fixed = TRUE)
         })
# Sens du test (SENS_PITMAN_PENTE, seule definition, #169) : verrou sur
# "unilateral" (decision du mainteneur du 06/10/2026) ; p bilaterale de
# permutation restituee pour information dans le detail (libelle neutre :
# la p unilaterale n'est pas toujours retenue, R1).
verifier("SENS_PITMAN_PENTE : verrou unilateral (toute autre valeur refusee) ; p bilaterale J1 8515/40320 = 0,2112 hors du detail (#514), p de Student unilaterale",
         {
           e <- tryCatch(.pitman_unilateral("bilateral"), error = function(e) conditionMessage(e))
           l <- ligne(tt, pente); pp <- usp_permutation_pente(x, y)
           identical(SENS_PITMAN_PENTE, "unilateral") && isTRUE(.pitman_unilateral()) &&
             is.character(e) && grepl("n'admet que", e, fixed = TRUE) &&
             !"SENS_PITMAN_PENTE" %in% names(formals(run_engine)) &&
             identical(pp$p_bilateral, 8515 / 40320) &&
             identical(usp_permutation_pente(x, y, unilateral = FALSE)$p, pp$p_bilateral) &&
             # #514 (specification finale d'actuary, U3) : la p bilaterale n'est
             # plus imprimee (metadata$permutation_pente$p_bilateral).
             !grepl("0.2112", l$detail, fixed = TRUE) && !grepl("bilaterale", l$detail, fixed = TRUE) &&
             !grepl("unilaterale retenue", l$detail, fixed = TRUE)
         })
# run_engine() a T = 10 (#169, constat C1 d'audit) : la ligne recoit la
# permutation calculee avec le B et la graine de l'execution. Donnees choisies
# pour que p depende de B et de la graine (p = 0,16 a B = 199, graine 11 ;
# 0,146 a B = 999 ; 0,135 a la graine par defaut).
x10p <- 100 + 7 * (1:10) + ((1:10) %% 3) * 5
y10p <- c(80, 95, 70, 110, 90, 85, 120, 75, 100, 105)
res10p <- run_engine(xt = x10p, yt = y10p, methode = "premium", segment = 1, annexe = "II",
                     nature_donnees = "brutes", B = 199, seed = 11, date_reference = DATE_REFERENCE_TESTS)
verifier("run_engine(T = 10, B = 199, seed = 11) : p_mc de la pente = usp_permutation_pente(B = 199, seed = 11)$p ; metadata$permutation_pente (aleatoire, 199, p_bilateral)",
         {
           pp <- usp_permutation_pente(x10p, y10p, B = 199, seed = 11)
           l <- ligne(res10p$tests, pente); m <- res10p$metadata$permutation_pente
           isTRUE(res10p$ok) && identical(l$p_mc, pp$p) && identical(l$p_retenue, pp$p) &&
             identical(l$err_mc, pp$err_mc) && is.na(l$p_exacte) &&
             !identical(pp$p, usp_permutation_pente(x10p, y10p)$p) &&
             identical(m, list(methode = "aleatoire", B = 199, p_bilateral = pp$p_bilateral)) &&
             startsWith(l$detail, MENTION_PERMUTATIONS_ALEATOIRES)
         })
verifier("run_engine(T = 8) : metadata$permutation_pente = enumeration, B NA, p_bilateral = celle du detail ; volumes constants -> non calcule",
         {
           r8 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                            nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                            date_reference = DATE_REFERENCE_TESTS)
           rc <- run_engine(xt = rep(100, 8), yt = y, methode = "premium", segment = 1, annexe = "II",
                            nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                            date_reference = DATE_REFERENCE_TESTS)
           identical(r8$metadata$permutation_pente,
                     list(methode = "enumeration", B = NA_real_, p_bilateral = 8515 / 40320)) &&
             identical(rc$metadata$permutation_pente,
                       list(methode = "non calcule", B = NA_real_, p_bilateral = NA_real_))
         })
verifier("Pente : y = (1,1,1,1,2) a T = 5 -> p_min = 0,2 >= alpha, test inoperant (R1)",
         {
           x5 <- c(10, 20, 30, 40, 50); y5 <- c(1, 1, 1, 1, 2)
           f5 <- usp_ajuster(x5, y5)
           l <- ligne(usp_tests(f5, boot_fictif(f5), methode = "premium"), pente)
           identical(l$type, "diagnostic") && isTRUE(l$inoperant) && proche(l$p_min, 0.2, rel = 1e-12) &&
             identical(l$verdict, "INFO") && startsWith(l$detail, "TEST INOPERANT")
         })
# Reprise de la revue finale (#169, decisions du mainteneur du 07/10/2026).
# avec_avert() rend la valeur et les avertissements emis (verifier() les
# neutralise sans les compter).
avec_avert <- function(expr) {
  w <- character(0)
  v <- withCallingHandlers(expr, warning = function(e) {
    w <<- c(w, conditionMessage(e)); invokeRestart("muffleWarning")
  })
  list(v = v, w = w)
}
verifier("usp_permutation_pente : y = 0,5 x (|r_obs| > 1 a l'arrondi) -> t = Inf, sans NaN ni avertissement ; p = 1/8!",
         {
           a <- avec_avert(usp_permutation_pente(seq(100, 170, 10), 0.5 * seq(100, 170, 10)))
           length(a$w) == 0L && identical(a$v$t, Inf) && identical(a$v$p, 1 / 40320) &&
             identical(a$v$p_min, 1 / 40320)
         })
verifier("usp_permutation_pente : p_min a T = 200 (factorial() deborde) fini dans ]0, 1], sans avertissement, = 1/C(200,100) et 2/C(200,100) en bilateral",
         {
           x200 <- rep(c(100, 150), each = 100); y200 <- rep(c(50, 80, 60, 70), 50)
           u <- avec_avert(usp_permutation_pente(x200, y200, B = 9))
           b <- avec_avert(usp_permutation_pente(x200, y200, B = 9, unilateral = FALSE))
           length(u$w) == 0L && length(b$w) == 0L &&
             is.finite(u$v$p_min) && u$v$p_min > 0 && u$v$p_min <= 1 &&
             isTRUE(proche(u$v$p_min, 1 / choose(200, 100), rel = 1e-10)) &&
             isTRUE(proche(b$v$p_min, 2 / choose(200, 100), rel = 1e-10))
         })
verifier("usp_permutation_pente : p_min a T <= 170 = nombre arrondi / factorial(T) au bit pres (9!/10! = 0,1 exactement ; T = 170)",
         {
           x10 <- c(rep(100, 9), 200); y10 <- c(50, 55, 60, 52, 58, 62, 54, 57, 61, 120)
           x170 <- rep(c(100, 150), each = 85); y170 <- rep(c(50, 80), 85)
           xa <- engine_aplatir_ex_aequo(x170, plancher = 0); o <- order(xa)
           n170 <- .usp_nb_appariements(xa[o], sort(engine_aplatir_ex_aequo(y170, plancher = 0)))
           identical(usp_permutation_pente(x10, y10, B = 9)$p_min, 0.1) &&
             identical(usp_permutation_pente(x170, y170, B = 9)$p_min, n170 / factorial(170))
         })
verifier("Pente et Fisher : ajustement exact (x = 1:8, y = 2 x, t = F = Inf) -> non applicables, motifs 'statistique t non finie' et 'statistique F non finie' seuls",
         {
           f_ex <- usp_ajuster(1:8, 2 * (1:8))
           t_ex <- usp_tests(f_ex, boot_fictif(f_ex), methode = "premium")
           l <- ligne(t_ex, pente); fi <- ligne(t_ex, fisher)
           identical(l$type, "non applicable") && !is.finite(l$stat) && is.na(l$p_retenue) &&
             identical(l$detail, paste("statistique t non finie (erreur-type de la pente de la",
                                       "regression de y sur x nulle : ajustement exact, ou non",
                                       "calculable) : test non applicable")) &&
             identical(fi$type, "non applicable") && !is.finite(fi$stat) && is.na(fi$p_retenue) &&
             identical(fi$detail, paste("statistique F non finie (somme des carres residuelle de la",
                                        "regression de y sur x nulle : ajustement exact, ou non",
                                        "calculable) : non applicable"))
         })
verifier("Student (#423) : ajustement exact (x = 1:8, y = 2 x, t = Inf) -> non applicable, INFO, p_asymptotique NA, loi NA, motif 'statistique t non finie ... : non applicable' sans 'test'",
         {
           f_ex <- usp_ajuster(1:8, 2 * (1:8))
           t_ex <- usp_tests(f_ex, boot_fictif(f_ex), methode = "premium")
           l <- ligne(t_ex, student)
           identical(l$type, "non applicable") && identical(l$verdict, "INFO") &&
             !is.finite(l$stat) && is.na(l$p_asymptotique) && is.na(l$p_retenue) &&
             identical(l$loi, NA_character_) && identical(l$fonction, "test_lm_complet") &&
             identical(l$detail, paste("statistique t non finie (erreur-type de la pente de la",
                                       "regression de y sur x nulle : ajustement exact, ou non",
                                       "calculable) : non applicable"))
         })
verifier("Pente T = 10, B = 9 (critere (e)) : mention 'OK inatteignable' sur la ligne a CV(x) = 3 %, desormais test (R4 retiree) ; aucune sous R1 (p_min = 0,1 >= alpha)",
         {
           xs <- 100 + 7 * (1:10) + ((1:10) %% 3) * 5; ys <- xs * (1 + ((1:10) %% 4) / 10)
           xc <- mean(xs) * (1 + 0.03 * as.numeric(scale(xs))); yc <- xc * ys / xs
           f4 <- usp_ajuster(xc, yc)
           l4 <- ligne(usp_tests(f4, boot_fictif(f4), methode = "premium",
                                 permutation_pente = usp_permutation_pente(xc, yc, B = 9)), pente)
           x1 <- c(rep(100, 9), 200); y1 <- c(50, 55, 60, 52, 58, 62, 54, 57, 61, 120)
           f1 <- usp_ajuster(x1, y1)
           l1 <- ligne(usp_tests(f1, boot_fictif(f1), methode = "premium",
                                 permutation_pente = usp_permutation_pente(x1, y1, B = 9)), pente)
           identical(l4$type, "test") && identical(l4$inoperant, FALSE) &&
             # #514 (U3) : la parenthese du plancher remplace celle de la puissance.
             grepl("(plancher 1/(B + 1) >= alpha : OK inatteignable)", l4$detail, fixed = TRUE) &&
             is.null(puissance_imprimee(l4$detail)) &&
             sans_repere_r4(l4$detail) &&
             identical(l1$type, "diagnostic") && isTRUE(l1$inoperant) &&
             startsWith(l1$detail, "TEST INOPERANT") &&
             !grepl("OK inatteignable", l1$detail, fixed = TRUE)
         })
# Critere (d) de D1-Fb : SEUIL_PUISSANCE_PENTE n'existe plus dans le moteur ;
# sur les jeux de ce fichier, une ligne de la pente diagnostic l'est par R1
# seulement (inoperant = TRUE).
verifier("R4 retiree (critere (d)) : SEUIL_PUISSANCE_PENTE absente du moteur ; aucune ligne de la pente diagnostic sans inoperant = TRUE (J1, J2, CV 3 %, CV 30 %, r < 0, T = 10)",
         {
           xs <- 100 + 7 * (1:10) + ((1:10) %% 3) * 5; ys <- xs * (1 + ((1:10) %% 4) / 10)
           xc <- mean(xs) * (1 + 0.03 * as.numeric(scale(xs))); yc <- xc * ys / xs
           f4 <- usp_ajuster(xc, yc)
           x1 <- c(rep(100, 9), 200); y1 <- c(50, 55, 60, 52, 58, 62, 54, 57, 61, 120)
           f1 <- usp_ajuster(x1, y1)
           jeux <- list(tt, t_i, t03, t30, t_neg,
                        usp_tests(f4, boot_fictif(f4), methode = "premium",
                                  permutation_pente = usp_permutation_pente(xc, yc, B = 9)),
                        usp_tests(f1, boot_fictif(f1), methode = "premium",
                                  permutation_pente = usp_permutation_pente(x1, y1, B = 9)))
           ok <- vapply(jeux, function(t) {
             l <- ligne(t, pente)
             !identical(l$type, "diagnostic") || isTRUE(l$inoperant)
           }, logical(1))
           !exists("SEUIL_PUISSANCE_PENTE", envir = environment(usp_tests), inherits = FALSE) &&
             !exists("SEUIL_PUISSANCE_PENTE") && all(ok)
         })
verifier("AD, CvM (R6) : estim = statistique sur (z - zbar)/s_z, p_asymptotique = Stephens sur estim",
         {
           zs <- (fit$z - mean(fit$z)) / stats::sd(fit$z)
           a <- ligne(tt, "Anderson-Darling"); w <- ligne(tt, "Cramer-von Mises")
           identical(a$estim, stat_ad(zs)) && identical(w$estim, stat_cvm(zs)) &&
             identical(a$p_asymptotique, ad_p_stephens(stat_ad(zs), 8)) &&
             identical(w$p_asymptotique, cvm_p_stephens(stat_cvm(zs), 8)) &&
             round(a$estim, 3) == 0.286 && round(a$p_asymptotique, 3) == 0.527 &&
             round(w$estim, 4) == 0.0491 && round(w$p_asymptotique, 3) == 0.480
         })
# A pi_t constant, (z - zbar)/s_z = sqrt((T-1)/T) z a la tolerance d'arret de
# l'optimiseur pres (var(z) = T/(T-1) a ~6e-7 relatif, ADR 0001 amende).
verifier("AD, CvM (R6) : a pi_t constant, (z - zbar)/s_z = sqrt((T-1)/T) z a 1e-6 pres",
         {
           zs <- (fit$z - mean(fit$z)) / stats::sd(fit$z)
           isTRUE(proche(zs, sqrt(7 / 8) * fit$z, rel = 1e-6, abs = 1e-9))
         })
verifier("AD, CvM (R6) : p_asymptotique NA pour T = 5..7, motif 'hors de la plage' dans la loi (#514)",
         all(vapply(5:7, function(T) {
           f <- usp_ajuster(x[1:T], y[1:T]); t <- usp_tests(f, boot_fictif(f), methode = "premium")
           a <- ligne(t, "Anderson-Darling"); w <- ligne(t, "Cramer-von Mises")
           is.na(a$p_asymptotique) && is.na(w$p_asymptotique) && is.finite(a$estim) &&
             grepl("hors de la plage", a$loi, fixed = TRUE) &&
             grepl("hors de la plage", w$loi, fixed = TRUE)
         }, logical(1))))
verifier("Cox-Stuart, suites, Smirnov, Mann-Kendall, Spearman : p_min renseignee ; Cox-Stuart inoperant a T = 8",
         {
           cs <- ligne(tt, "Tendance par signes du ratio S/P")
           ru <- ligne(tt, "Test des suites (aleatoire des signes)")
           ks <- ligne(tt, "Egalite des lois petits vs gros volumes (2 ech.)")
           identical(cs$p_min, 0.125) && identical(cs$type, "diagnostic") &&
             proche(ru$p_min, 4 / 70, rel = 1e-12) && identical(ru$type, "test") &&
             grepl("ECHEC inatteignable", ru$detail, fixed = TRUE) &&
             proche(ks$p_min, 2 / 70, rel = 1e-12) &&
             all(vapply(c("Independance ratio S/P vs volume", "Correlation ratio S/P vs temps",
                          "Tendance monotone du ratio S/P"),
                        function(n) isTRUE(proche(ligne(tt, n)$p_min, 2 / factorial(8), rel = 1e-12)),
                        logical(1)))
         })

## --- 4 bis. #128 : B effectif insuffisant, test sans p-value, plancher -------
# Bootstrap construit par .mc_p_values() sur B_eff simulations finies
# 1..B_eff (et 99 - B_eff non finies), observee au milieu : motif produit par
# engine_p_mc(), lu par add().
boot_beff <- function(b_eff, obs = 0.5 * (b_eff + 1), queue = "haut") {
  cat_q <- list(S = .mc_entree(function(e) e$v, queue))
  sim <- matrix(c(seq_len(b_eff), rep(NA_real_, max(0, 99 - b_eff))), ncol = 1,
                dimnames = list(NULL, "S"))
  mc <- .mc_p_values(sim, c(S = obs), cat_q, e = list(v = obs))
  list(p_mc = mc$p_mc, err_mc = mc$err_mc, motif_mc = mc$motif_mc,
       B_effectif = mc$B_effectif, granularite_stat = mc$granularite)
}
reg_beff <- function(b_eff, alpha = 0.10, ...) {
  b <- boot_beff(b_eff, ...)
  engine_registre_tests(b, list(S = .mc_entree(function(e) 1, "haut")), alpha, "Monte-Carlo")
}
verifier("add() : B_eff = 1 et 49, p non simulee -> diagnostic 'Monte-Carlo indisponible : replications finies insuffisantes', aucun repli (#181)",
         all(vapply(c(1, 49), function(b) {
           r <- reg_beff(b); r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             is.na(l$nature_p) && is.na(l$p_mc) && identical(l$p_asymptotique, 0.3) &&
             identical(l$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_REPLIC_INSUFFISANTES,
                                        ", p non simulee (loi du champ loi) non retenue."))
         }, logical(1))))
verifier("add() : B_eff = 1 et 49, aucune p -> test INFO, sens et p_retenue inchanges, motif puis phrase 'aucune p-value disponible'",
         all(vapply(c(1, 49), function(b) {
           r <- reg_beff(b); r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", detail = "d")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             is.na(l$nature_p) && identical(l$sens, "ne pas rejeter") &&
             identical(l$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_REPLIC_INSUFFISANTES,
                                        ", aucune p-value disponible sur ces donnees : aucun verdict",
                                        ". d"))
         }, logical(1))))
verifier("add() : B_eff = 50 -> p Monte-Carlo retenue, aucun motif ni phrase de #128",
         {
           r <- reg_beff(50); r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S", detail = "d")
           l <- r$lignes()[[1]]
           identical(l$nature_p, "Monte-Carlo") && proche(l$p_retenue, 26 / 51) && identical(l$detail, "d")
         })
verifier("add() : B_eff = 0, aucune p -> motif 'aucune replication finie' dans le detail (residu C1)",
         {
           r <- reg_beff(0); r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "INFO") &&
             identical(l$detail, paste0("Monte-Carlo indisponible : ", MOTIF_MC_AUCUNE_REPLIC,
                                        ", aucune p-value disponible sur ces donnees : aucun verdict",
                                        "."))
         })
verifier("add() : aucune p, motif deja dans le detail -> motif non repete ; alpha/2 <= p_min < alpha -> sans 'ECHEC inatteignable'",
         {
           r <- reg_motif("statistique observee non definie : ex aequo")
           r$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_min = 0.0625, effectifs = "m = 5",
                 detail = "p_mc absente (statistique observee non definie : ex aequo)")
           l <- r$lignes()[[1]]
           identical(l$type, "test") && identical(l$verdict, "INFO") &&
             identical(l$detail, paste("aucune p-value disponible sur ces donnees : aucun verdict.",
                                       "p_mc absente (statistique observee non definie : ex aequo)")) &&
             !grepl("inatteignable", l$detail, fixed = TRUE)
         })
verifier("add() : aucune p et p_min >= alpha -> TEST INOPERANT inchange, sans phrase de #128",
         {
           r <- reg_fictif(); r$add("F", "t", "ref", fonction = "usp_tests", p_min = 0.125, detail = "d")
           l <- r$lignes()[[1]]
           identical(l$type, "diagnostic") && startsWith(l$detail, "TEST INOPERANT") &&
             !grepl("aucune p-value disponible", l$detail, fixed = TRUE)
         })
verifier(".mc_p_values : B_eff < 50 et condition degenere(e) vraie -> motif de la condition (pas de repli)",
         {
           cat_d <- list(S = .mc_entree(function(e) e$v, "haut", degenere = function(e) TRUE))
           mc <- .mc_p_values(matrix(1:9, ncol = 1, dimnames = list(NULL, "S")), c(S = 5), cat_d,
                              e = list(v = 5))
           identical(mc$motif_mc[["S"]], MOTIF_MC_CONDITION) && is.na(mc$p_mc[["S"]])
         })
# B_eff = 0 (#128, question 1 de coder, avis d'actuary) : la condition
# degenere l'emporte aussi sur MOTIF_MC_AUCUNE_REPLIC ; la ligne est un
# diagnostic sans p retenue, meme avec p asymptotique (aucun repli). Une
# statistique observee non finie garde MOTIF_MC_OBS_NON_FINIE.
verifier(".mc_p_values + add() : B_eff = 0 et condition degenere(e) vraie -> diagnostic INFO sans p, aucun repli ; observee non finie inchangee",
         {
           cat_d <- list(S = .mc_entree(function(e) e$v, "haut", degenere = function(e) TRUE))
           sim0 <- matrix(NA_real_, 99, 1, dimnames = list(NULL, "S"))
           mc <- .mc_p_values(sim0, c(S = 5), cat_d, e = list(v = 5))
           mc_nf <- .mc_p_values(sim0, c(S = NA_real_), cat_d, e = list(v = NA_real_))
           r <- engine_registre_tests(list(p_mc = mc$p_mc, err_mc = mc$err_mc, motif_mc = mc$motif_mc,
                                           B_effectif = mc$B_effectif, granularite_stat = mc$granularite),
                                      cat_d, 0.10, "Monte-Carlo")
           r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S")
           l <- r$lignes()[[1]]
           identical(mc$motif_mc[["S"]], MOTIF_MC_CONDITION) && identical(mc$B_effectif[["S"]], 0) &&
             identical(mc_nf$motif_mc[["S"]], MOTIF_MC_OBS_NON_FINIE) &&
             identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             is.na(l$nature_p) && identical(l$p_asymptotique, 0.3) && startsWith(l$detail, MOTIF_MC_CONDITION)
         })
# Plancher Monte-Carlo (#128, point d) : g = granularite_stat. Bilateral a
# alpha = 0,05 : B_eff = 79 -> g = 2/80 = 0,025 >= alpha/2 (mention) ;
# B_eff = 80 -> g = 2/81 < alpha/2 (aucune mention).
verifier("add() : plancher bilateral, alpha = 0,05 : B_eff = 79 -> mention 'ECHEC inatteignable' ; 80 -> aucune",
         {
           r79 <- reg_beff(79, alpha = 0.05, queue = "deux"); r79$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", detail = "d")
           r80 <- reg_beff(80, alpha = 0.05, queue = "deux"); r80$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", detail = "d")
           l79 <- r79$lignes()[[1]]; l80 <- r80$lignes()[[1]]
           identical(l79$nature_p, "Monte-Carlo") && identical(l79$verdict, "OK") &&
             identical(l79$detail, "d ; plancher Monte-Carlo >= alpha/2 = 0.025 : ECHEC inatteignable") &&
             identical(l80$detail, "d")
         })
verifier("add() : plancher, sens 'rejeter' : g = 1/100 >= alpha = 0,01 -> 'OK inatteignable' ; g = 1/101 -> aucune",
         {
           r1 <- reg_beff(99, alpha = 0.01); r1$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", sens = "rejeter")
           r2 <- reg_beff(100, alpha = 0.01); r2$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", sens = "rejeter")
           identical(r1$lignes()[[1]]$detail,
                     "plancher Monte-Carlo >= alpha = 0.01 : OK inatteignable") &&
             identical(r2$lignes()[[1]]$detail, "")
         })
verifier("add() : plancher, sens 'ne pas rejeter', g = 2/100 >= alpha = 0,02 -> 'seul OK atteignable' ; p exacte retenue -> aucune",
         {
           r1 <- reg_beff(99, alpha = 0.02, queue = "deux"); r1$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S")
           r2 <- reg_beff(99, alpha = 0.02, queue = "deux"); r2$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_ex = 0.5)
           identical(r1$lignes()[[1]]$detail,
                     "plancher Monte-Carlo >= alpha = 0.02 : seul OK atteignable") &&
             identical(r2$lignes()[[1]]$detail, "")
         })
# Regle R1 sans p exacte, alpha/2 <= p_min < alpha, p Monte-Carlo retenue
# (#128, constat M1 d'audit) : si le plancher g >= alpha/2, la suite "ECHEC
# possible" est omise et la mention du plancher suit ; si g < alpha/2, texte
# inchange. Cas construit : bilateral, alpha = 0,06 (alpha/2 = 0,03),
# p_min = 4/70 = 0,0571 ; B_eff = 59 -> g = 2/60 = 0,0333 >= 0,03 ;
# B_eff = 99 -> g = 2/100 = 0,02 < 0,03.
verifier("add() : R1 sans p exacte, g >= alpha/2 -> 'ECHEC possible' omis, plancher mentionne ; g < alpha/2 -> 'ECHEC possible' inchange",
         {
           r1 <- reg_beff(59, alpha = 0.06, queue = "deux")
           r1$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_min = 4 / 70, effectifs = "n1 = 4, n2 = 4")
           r2 <- reg_beff(99, alpha = 0.06, queue = "deux")
           r2$add("F", "t", "ref", fonction = "usp_tests", mc_nom = "S", p_min = 4 / 70, effectifs = "n1 = 4, n2 = 4")
           identical(r1$lignes()[[1]]$detail,
                     paste("p_min de la loi de reference echangeable = 0.0571 >= alpha/2 = 0.03",
                           "(n1 = 4, n2 = 4) ; plancher Monte-Carlo >= alpha/2 = 0.03 : ECHEC inatteignable")) &&
             identical(r2$lignes()[[1]]$detail,
                       paste("p_min de la loi de reference echangeable = 0.0571 >= alpha/2 = 0.03",
                             "(n1 = 4, n2 = 4), mais la p-value Monte-Carlo retenue, simulee sous le modele",
                             "ajuste, peut lui etre inferieure (erreur Monte-Carlo, non-echangeabilite) :",
                             "ECHEC possible"))
         })
# Cas mesure par l'audit (M1) : jeu f8 de test_regimes_p_exactes.R (pi_t
# variable), usp_bootstrap(B = 59), alpha = 0,06, lignes des suites.
x8 <- c(50, 200, 80, 150, 60, 180, 100, 120)
y8 <- c(27.25, 105.90, 57.04, 117.04, 64.50, 152.70, 95.28, 113.69)
f8 <- usp_ajuster(x8, y8)
b8_59 <- usp_bootstrap(f8, B = 59, seed = 20260831)
t8_59 <- usp_tests(f8, b8_59, alpha = 0.06, methode = "premium")
# Depuis #125 (D1-8 ; ADR 0003 annote le 12/10/2026, point 5), la p
# Monte-Carlo etant retenue, R1 lit le plancher Monte-Carlo p_min_mc et non
# plus p_min : la mention du plancher de #128 (point d) est omise dans cette
# branche. Mesure (B = 59, V3b, B_eff = 59) : Runs p_min_mc = 2/60 = 0,0333
# (aucune replication aux extremites, egal a g) >= alpha/2 = 0,03 -> ECHEC
# inatteignable ; Runsr p_min_mc = 4/60 = 0,0667 >= alpha = 0,06 -> test
# inoperant (changement de type hors des references, approuve par D1-8).
verifier("f8, B = 59, alpha = 0,06 : suites sur residus 'ECHEC inatteignable' Monte-Carlo, suites sur ratios bruts inoperant (#125)",
         {
           lz <- ligne(t8_59, "Test des suites (aleatoire des signes)")
           lr <- ligne(t8_59, "Test des suites sur ratios bruts")
           # f8 : delta estime interieur (0,683), p Monte-Carlo conditionnelle
           # au regime depuis #240 (variante V3b, B_effectif <= B = 59).
           identical(b8_59$p_mc_regime$variante, "V3b") &&
             identical(b8_59$B_effectif[["Runs"]], 59) && identical(b8_59$B_effectif[["Runsr"]], 59) &&
             identical(lz$nature_p, NATURE_MC_REGIME_INTERIEUR) && identical(lz$type, "test") &&
             identical(lz$p_min_mc, 2 / 60) &&
             endsWith(lz$detail, paste("ECHEC inatteignable : plus petite p-value Monte-Carlo atteignable sur",
                                       "ces replications >= alpha/2 = 0.03 (n1 = 4, n2 = 4) ;",
                                       # p = 0,133, err_mc = 0,065 : a 1,13 err_mc de alpha = 0,06 (#244)
                                       PHRASE_VERDICT_SENSIBLE_MC)) &&
             !grepl("ECHEC possible", lz$detail, fixed = TRUE) &&
             !grepl("plancher Monte-Carlo", lz$detail, fixed = TRUE) &&
             identical(lr$type, "diagnostic") && isTRUE(lr$inoperant) && identical(lr$verdict, "INFO") &&
             identical(lr$p_min_mc, 4 / 60) &&
             startsWith(lr$detail, paste("TEST INOPERANT au seuil alpha = 0.06 : plus petite p-value Monte-Carlo",
                                         "atteignable sur ces replications >= alpha (n1 = 4, n2 = 4), aucun",
                                         "verdict."))
         })
# Runsr, regime 1 (pi_t constant, p exacte) : la phrase "p-value EXACTE est
# calculee" (#214 ; "est retenue" avant) n'est ecrite que hors motif de
# degenerescence de Runsr (#128). Depuis #303 (regle R15), la ligne est un
# diagnostic dans les deux cas, la p exacte restant calculee ; le motif de
# degenerescence est pose en tete par usp_tests().
# Textes de #514 (specification finale d'actuary, Runsr, branche 1).
verifier("Runsr regime 1 : sans motif -> 'statistique et p exacte identiques' ; motif de degenerescence -> diagnostic, 'p exacte ecartee'",
         {
           nm <- "Test des suites sur ratios bruts"
           a <- ligne(usp_tests(fit, boot_fictif(fit), methode = "premium"), nm)
           b <- ligne(usp_tests(fit, boot_fictif(fit, motif = c(Runsr = MOTIF_MC_DISPERSION_NULLE)),
                                methode = "premium"), nm)
           is.finite(a$p_exacte) && identical(a$type, "diagnostic") && is.na(a$nature_p) &&
             grepl(paste("statistique et p exacte identiques a celles de la ligne homologue sur",
                         "residus standardises (doublon exact)."), a$detail, fixed = TRUE) &&
             !grepl("p exacte est retenue|EXACTE est retenue", a$detail) &&
             identical(b$type, "diagnostic") && is.na(b$p_retenue) &&
             startsWith(b$detail, MOTIF_MC_DISPERSION_NULLE) &&
             grepl(paste("statistique identique a celle de la ligne homologue sur residus",
                         "standardises, p exacte ecartee par le motif de degenerescence en tete."),
                   b$detail, fixed = TRUE) &&
             !grepl("p exacte identiques", b$detail, fixed = TRUE)
         })
# Runsr, regime 1 : la phrase "La p-value Monte-Carlo de la colonne p_mc
# estime la meme quantite" (#128, point c) est retiree par #514 (U29) : le
# detail ne nomme la p Monte-Carlo ni quand elle existe ni quand elle manque
# (jeu de controle avec usp_bootstrap(B = 40), sous le seuil de 50
# replications, p_mc NA). Depuis #303 (regle R15) : p exacte calculee mais
# non retenue (diagnostic), proposition de renvoi a nature_p retiree.
verifier("Runsr regime 1 : p_mc finie ou NA (B = 40) -> detail sans phrase sur p_mc, p exacte calculee, diagnostic R15",
         {
           nm <- "Test des suites sur ratios bruts"
           b40 <- usp_bootstrap(fit, B = 40, seed = 20260831)
           a <- ligne(usp_tests(fit, boot_fictif(fit), methode = "premium"), nm)
           k <- ligne(usp_tests(fit, b40, methode = "premium"), nm)
           is.finite(a$p_mc) && !grepl("estime la meme quantite", a$detail, fixed = TRUE) &&
             is.na(b40$p_mc[["Runsr"]]) && is.na(k$p_mc) &&
             identical(k$type, "diagnostic") && is.finite(k$p_exacte) && is.na(k$p_retenue) &&
             grepl("(doublon exact). Diagnostic (regle R15)", k$detail, fixed = TRUE) &&
             !grepl(RENVOI_NATURE_P_514, k$detail, fixed = TRUE) &&
             !grepl("p_mc", k$detail, fixed = TRUE) &&
             !grepl("estime la meme quantite", k$detail, fixed = TRUE)
         })
# Phrases du detail qui nomment la p Monte-Carlo (#128, point c) :
# conditionnelles a la presence de p_mc. Depuis #214, p_mc presente, elles la
# disent calculee et renvoient a nature_p (la regle R1 peut l'ecarter).
verifier("usp_tests() : RESET et OLS-CUSUM, p_mc presente -> texte seul, sans renvoi a nature_p (#514) ; absente -> prefixe 'indisponible', diagnostic sans p retenue (#181)",
         {
           ok <- usp_tests(fit, boot_fictif(fit), methode = "premium")
           ko <- usp_tests(fit, boot_fictif(fit, motif = c(RESET = MOTIF_MC_AUCUNE_REPLIC,
                                                           CUSUM = MOTIF_MC_AUCUNE_REPLIC)),
                           methode = "premium")
           r1 <- ligne(ok, "RESET (forme fonctionnelle)"); r2 <- ligne(ko, "RESET (forme fonctionnelle)")
           c1 <- ligne(ok, "Stabilite cumulee (OLS-CUSUM)"); c2 <- ligne(ko, "Stabilite cumulee (OLS-CUSUM)")
           # Textes de #514 (specification finale d'actuary, U7 et CUSUM) : la
           # phrase sur la p Monte-Carlo et le renvoi a nature_p sont retires ;
           # p_mc absente, seul le prefixe d'add() (regle R3) le dit.
           TXT_RESET <- paste("Un ECHEC ou une ALERTE signale une forme non lineaire de E[Y_t] en x_t, un",
                              "OK ne demontre pas la linearite. A lire avec \"Nullite de la constante",
                              "(proportionnalite stricte)\" et \"Independance ratio S/P vs volume\",",
                              "autres alternatives a la proportionnalite.")
           TXT_CUSUM <- paste("Un ECHEC ou une ALERTE signale un niveau non constant des residus",
                              "standardises (derive ou rupture). A lire avec \"Rupture de niveau",
                              "(sup-F)\" et la ligne homologue \"Stabilite cumulee (OLS-CUSUM) sur",
                              "ratios bruts\".")
           pre_ko <- paste0("Monte-Carlo indisponible : ", MOTIF_MC_AUCUNE_REPLIC,
                            ", p non simulee (loi du champ loi) non retenue. ")
           identical(r1$detail, TXT_RESET) &&
             identical(r2$detail, paste0(pre_ko, TXT_RESET)) &&
             identical(r2$type, "diagnostic") && is.na(r2$nature_p) && is.na(r2$p_retenue) &&
             identical(c1$detail, TXT_CUSUM) &&
             identical(c2$detail, paste0(pre_ko, TXT_CUSUM)) &&
             !any(grepl(RENVOI_NATURE_P_514, c(r1$detail, c1$detail), fixed = TRUE)) &&
             identical(c2$type, "diagnostic") && is.na(c2$nature_p) && identical(c2$verdict, "INFO")
         })
# Cas du commentaire 5888798043 de #128 : T = 12, pi_t variable, une paire
# de Cox-Stuart a difference nulle (r_7 = r_1 : m = 5 sur n_p = 6), alpha =
# 0,10, p_min = 0,0625 dans [alpha/2, alpha[ : test sans p-value (ni p
# exacte, R7 ; ni p Monte-Carlo, ex aequo). Restitution 2' ; a T = 10 (m = 4
# sur n_p = 5, p_min = 0,125), TEST INOPERANT inchange.
x12 <- c(100, 120, 90, 150, 200, 80, 130, 170, 110, 95, 210, 140)
y12 <- c(55.5473, 89.7727, 45.4909, 183.251, 182.202, 39.2104, 72.2114,
         166.748, 90.18, 57.2182, 276.78, 116.692)
y12[7] <- x12[7] * y12[1] / x12[1]
res12 <- run_engine(xt = x12, yt = y12, methode = "premium", segment = 1, annexe = "II",
                    nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                    date_reference = DATE_REFERENCE_TESTS)
x10 <- x12[1:10]; y10 <- y12[1:10]; y10[6] <- x10[6] * y10[1] / x10[1]
res10 <- run_engine(xt = x10, yt = y10, methode = "premium", segment = 1, annexe = "II",
                    nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                    date_reference = DATE_REFERENCE_TESTS)
verifier("Cox-Stuart T = 12, m = 5 sur n_p = 6, alpha = 0,10 : test INFO sans p-value, phrase de #128, sans 'ECHEC inatteignable'",
         {
           cx <- test_cox_stuart(y12 / x12, plancher = 0); l <- ligne(res12$tests, "Tendance par signes du ratio S/P")
           cx$m == 5L && cx$n_p == 6L && proche(l$p_min, 0.0625) &&
             identical(l$type, "test") && identical(l$verdict, "INFO") && is.na(l$p_retenue) &&
             identical(l$sens, "ne pas rejeter") &&
             startsWith(l$detail, paste("Monte-Carlo indisponible : statistique observee non definie : ex aequo,",
                                        "aucune p-value disponible sur ces donnees : aucun verdict.",
                                        MENTION_PI_VARIABLE_TEST_SANS_MC)) &&
             !grepl("inatteignable", l$detail, fixed = TRUE)
         })
verifier("Cox-Stuart T = 10, m = 4 sur n_p = 5, alpha = 0,10 : TEST INOPERANT inchange",
         {
           cx <- test_cox_stuart(y10 / x10, plancher = 0); l <- ligne(res10$tests, "Tendance par signes du ratio S/P")
           cx$m == 4L && cx$n_p == 5L && identical(l$type, "diagnostic") &&
             startsWith(l$detail, "TEST INOPERANT") &&
             !grepl("aucune p-value disponible", l$detail, fixed = TRUE)
         })

## --- 4 ter. #165 et #298 : condition necessaire de conclusion du TOST -----
# #165 (formulation d'actuary arretee par le mainteneur, commentaire
# 5927254443) : p >= p_plancher = 1 - F_t(Delta/se) (p du TOST en a = 0) ;
# rho = t(1-alpha, T-2) x se / Delta a %.2f. #298 (regle R14, specification
# Fb, section 3 ; decisions Q-D1-Fb-2 a 4) : p_plancher >= alpha (borne
# incluse) -> diagnostic "EQUIVALENCE NON DEMONTRABLE AVEC CES DONNEES",
# verdict INFO, p retenue, nature et sens NA, p du TOST dans p_asymptotique,
# inoperant FALSE ; p_plancher < alpha -> test, texte de #165 inchange.
# Valeurs construites loin des points de bascule de %.2f (mesure sur ces
# donnees depuis #215, se(a) du modele auxiliaire pondere 53,7545 :
# rho = 9.1046 ; 0.5160 ; 1.5479 ; 0.7714 ; 0.6070), donc independantes de
# la plateforme.
NOM_TOST165 <- "Equivalence de la constante a zero (TOST)"
PREFIXE_R14 <- "EQUIVALENCE NON DEMONTRABLE AVEC CES DONNEES"
# Texte de la branche test (#165 ; depuis #514, specification finale
# d'actuary, U2 : phrase 1, lecture ; phrase 2, ligne liee). rho, p_bas et
# p_haut ne sont plus imprimes (fiche du .tex ; recalculables par
# test_tost_intercept()) : l'argument rho est garde pour la lisibilite des
# appels, sans effet sur le texte. pi garde pour la meme raison. marge : marge
# relative attendue, ecrite en dur par l'appel et non recalculee avec le format
# du moteur (#716).
avant165 <- function(x, y, marge = "10 %", delta_abs = NULL, pi = fit$pi, rho = NULL) {
  txt_delta <- if (is.null(delta_abs)) paste(marge, "de la moyenne de y")
               else "marge fixee a priori"
  sprintf(paste("Un OK (rejet de H0) prouve la proportionnalite pratique, |a| < Delta",
                "(Delta = %s), une ALERTE ou un ECHEC n'etablit ni l'equivalence ni",
                "un ecart a la proportionnalite. A lire avec \"Nullite de la",
                "constante (proportionnalite stricte)\"."), txt_delta)
}
# Phrase de la regle R14 (specification Fb, section 3.4, reecrite par #514,
# U2), recalculee independamment de usp_tests() ; p_plancher passe en chaine
# (%.3f). rho et alerte ne sont plus imprimes (la mention "ALERTE
# inatteignable" est retiree par #514) : arguments gardes, sans effet.
r14 <- function(x, y, rho, pp, alerte, theta = 0.10, delta_abs = NULL, pi = fit$pi, alpha = 0.10) {
  paste0(PREFIXE_R14, " au seuil alpha = ", format(alpha), ", aucun verdict : avec ces volumes",
         " et cette dispersion, aucune constante estimee ne donnerait p < alpha (p_plancher = ",
         pp, "), absence de preuve et non ecart a la proportionnalite. La proportionnalite",
         " releve de \"Nullite de la constante (proportionnalite stricte)\".")
}
# Champs d'une ligne restituee par la regle R14 (section 3.3 de la
# specification) ; p : p de test_tost_intercept() attendue en p_asymptotique.
champs_r14 <- function(l, p)
  identical(l$type, "diagnostic") && identical(l$verdict, "INFO") &&
    identical(l$p_retenue, NA_real_) && identical(l$nature_p, NA_character_) &&
    identical(l$sens, NA_character_) && identical(l$p_asymptotique, p) &&
    is.na(l$p_exacte) && is.na(l$p_mc) && is.na(l$p_min) && identical(l$inoperant, FALSE) &&
    startsWith(l$detail, PREFIXE_R14) && !grepl("TEST INOPERANT", l$detail, fixed = TRUE) &&
    !grepl("condition necessaire remplie", l$detail, fixed = TRUE)
tost165 <- function(f, ...) ligne(usp_tests(f, boot_fictif(f), methode = "premium", ...), NOM_TOST165)
verifier("TOST (#298, critere (a)), donnees des quatre cas lognormaux (alpha = 0,10, theta = 0,10), premium et reserve1 : diagnostic R14, INFO, p retenue / nature / sens NA, p_asymptotique = test_tost_intercept()$p, inoperant FALSE ; detail '... alpha = 0.1, ... (p_plancher = 0.440) ...', sans 'TEST INOPERANT' ni 'ALERTE inatteignable' (#514)",
         {
           t0 <- test_tost_intercept(x, y, fit$pi)
           att <- r14(x, y, "9.10", "0.440", TRUE)
           ok <- vapply(c("premium", "reserve1"), function(m) {
             l <- ligne(usp_tests(fit, boot_fictif(fit), methode = m), NOM_TOST165)
             champs_r14(l, t0$p) && identical(l$detail, att) &&
               startsWith(l$detail, "EQUIVALENCE NON DEMONTRABLE AVEC CES DONNEES au seuil alpha = 0.1, aucun verdict : ") &&
               grepl("(p_plancher = 0.440)", l$detail, fixed = TRUE) &&
               !grepl("ALERTE inatteignable", l$detail, fixed = TRUE) &&
               identical(l$stat, t0$stat) && identical(l$estim, t0$delta)
           }, logical(1))
           if (all(ok)) TRUE else paste("en defaut :", paste(names(ok)[!ok], collapse = ", "))
         })
verifier("TOST (#165), marge fixee a priori delta_equiv = 150 (rho = 0.52 < 1) : texte d'avant + 'remplie', verdict OK",
         {
           l <- tost165(fit, delta_equiv = 150)
           identical(l$detail, avant165(x, y, delta_abs = 150, rho = "0.52")) &&
             identical(l$verdict, "OK") && identical(l$type, "test")
         })
verifier("TOST (#165), marge estimee theta_equiv = 1,5 (rho = 0.61 < 1) : 'remplie', verdict OK",
         {
           l <- tost165(fit, theta_equiv = 1.5)
           identical(l$detail, avant165(x, y, marge = "150 %", rho = "0.61")) &&
             identical(l$verdict, "OK") && identical(l$type, "test")
         })
verifier("TOST (#298), marge fixee a priori delta_equiv = 50 (alpha <= p_plancher < 0,30, rho = 1.55) : diagnostic R14 sans 'ALERTE inatteignable' (ALERTE avant #298)",
         {
           l <- tost165(fit, delta_equiv = 50)
           t0 <- test_tost_intercept(x, y, fit$pi, delta_abs = 50)
           pp <- stats::pt(50 / t0$se, 6, lower.tail = FALSE)
           pp >= 0.10 && pp < SEUIL_ECHEC_SENS_REJETER && champs_r14(l, t0$p) &&
             identical(l$detail, r14(x, y, "1.55", sprintf("%.3f", pp), FALSE, delta_abs = 50)) &&
             !grepl("ALERTE inatteignable", l$detail, fixed = TRUE)
         })
# Borne incluse de la regle R14 (constat C1 de l'audit de #298) : alpha pose
# exactement a p_plancher (memes poids que usp_tests(), fit$pi) ; la ligne
# doit etre un diagnostic (p_plancher >= alpha). Avec une inegalite stricte,
# elle resterait un test.
verifier("TOST (#298, borne incluse) : delta_equiv = 50, alpha = p_plancher exactement -> diagnostic R14",
         {
           t0 <- test_tost_intercept(x, y, fit$pi, delta_abs = 50)
           al <- stats::pt(t0$delta / t0$se, t0$ddl, lower.tail = FALSE)
           l <- ligne(usp_tests(fit, boot_fictif(fit), alpha = al, methode = "premium",
                                delta_equiv = 50), NOM_TOST165)
           al > 0.10 && al < SEUIL_ECHEC_SENS_REJETER && champs_r14(l, t0$p)
         })
verifier("TOST (#165), alpha de la regle des verdicts : delta_equiv = 50 a alpha = 0,25 -> 'remplie' avec t(0,75 ; 6) (rho = 0.77), verdict OK",
         {
           l <- ligne(usp_tests(fit, boot_fictif(fit), alpha = 0.25, methode = "premium",
                                delta_equiv = 50), NOM_TOST165)
           identical(l$detail, avant165(x, y, delta_abs = 50, rho = "0.77")) &&
             identical(l$verdict, "OK") && identical(l$type, "test")
         })
# Cas construits a la frontiere (reprise de l'audit de #165 ; critere (c) de
# #298) : Delta = se(a) x t(q ; 6) x k, k = 1,005 ou 1/1,005, q = 0,90
# (bascule alpha = 0,10) ou 0,70 (bascule SEUIL_ECHEC_SENS_REJETER = 0,30),
# alpha = 0,10. Mesure sur ces donnees (p_plancher a 6 ddl ; a 7 ddl entre
# parentheses) :
#   q = 0,90, k = 1,005 : 0,099029 (0,095581), p = 0,1084 -> test, remplie, ALERTE
#   q = 0,90, k = 1/1,005 : 0,100975 (0,097540) -> diagnostic R14, sans ALERTE inatteignable
#   q = 0,70, k = 1,005 : 0,299111 (0,297716) -> diagnostic R14, sans ALERTE inatteignable
#   q = 0,70, k = 1/1,005 : 0,300886 (0,299506) -> diagnostic R14, ALERTE inatteignable
# (p mesurees depuis #215, se(a) et a du modele auxiliaire pondere ;
# p_plancher, fonction de q et k seuls.) Ecarts aux seuils de l'ordre de
# 1e-3 : sans rapport avec la derive de plateforme ; les cas k = 1/1,005
# distinguent T - 2 de T - 1 ddl. rho n'est pas compare : l'arrondi %.2f y
# montre 1.00 (limite admise, commentaire 5927254443 de #165).
verifier("TOST (#165, #298 critere (c)), cas a la frontiere (marge 0,5 % autour de t(0,90 ; 6) et t(0,70 ; 6), delta_equiv, alpha = 0,10) : type decide par p_plancher a T - 2 ddl contre alpha ; plus de mention 'ALERTE inatteignable' (#514)",
         {
           se0 <- test_tost_intercept(x, y, fit$pi)$se
           cas <- list(list(q = 0.90, k = 1.005,     br = "remplie"),
                       list(q = 0.90, k = 1 / 1.005, br = "r14"),
                       list(q = 0.70, k = 1.005,     br = "r14"),
                       list(q = 0.70, k = 1 / 1.005, br = "r14_alerte"))
           ok <- vapply(cas, function(cc) {
             d <- se0 * stats::qt(cc$q, 6) * cc$k
             l <- tost165(fit, delta_equiv = d)
             p0 <- test_tost_intercept(x, y, fit$pi, delta_abs = d)$p
             if (cc$br == "remplie")
               identical(l$type, "test") && identical(l$verdict, "ALERTE") &&
                 identical(l$detail, avant165(x, y, delta_abs = d))
             # Depuis #514, plus de mention "ALERTE inatteignable" : les deux
             # branches R14 ont le meme texte (p_plancher seul differe).
             else champs_r14(l, p0) && !grepl("ALERTE inatteignable", l$detail, fixed = TRUE)
           }, logical(1))
           if (all(ok)) TRUE else paste("cas en defaut :", paste(which(!ok), collapse = ", "))
         })
verifier("TOST (#298, critere (d)) : J2 (delta interieur, p_plancher = 0,079) test a alpha = 0,10, diagnostic R14 a alpha = 0,05",
         {
           xi <- c(50, 80, 120, 200, 300, 150, 90, 60)
           yi <- c(29.92, 56.9, 101.25, 123.06, 207.23, 105.91, 68.59, 40.05)
           fi <- usp_ajuster(xi, yi); t0 <- test_tost_intercept(xi, yi, fi$pi)
           pp <- stats::pt(t0$delta / t0$se, 6, lower.tail = FALSE)
           l10 <- ligne(usp_tests(fi, boot_fictif(fi), alpha = 0.10, methode = "premium"), NOM_TOST165)
           l05 <- ligne(usp_tests(fi, boot_fictif(fi), alpha = 0.05, methode = "premium"), NOM_TOST165)
           pp > 0.05 && pp < 0.10 && identical(l10$type, "test") &&
             identical(l10$p_retenue, t0$p) &&
             champs_r14(l05, t0$p) &&
             startsWith(l05$detail, paste0(PREFIXE_R14, " au seuil alpha = 0.05, aucun verdict : ")) &&
             !grepl("ALERTE inatteignable", l05$detail, fixed = TRUE)
         })
# Critere (b) de #298 : sur J2 a alpha = 0,10, la ligne est celle d'avant
# #298 (type test, p retenue, nature, sens, texte de #165 "remplie",
# inoperant FALSE), reconstruite champ par champ.
verifier("TOST (#298, critere (b)) : J2 a alpha = 0,10, ligne inchangee (test, ALERTE, p retenue = p_asymptotique, nature 'marge estimee', sens 'rejeter', detail #165 'remplie')",
         {
           xi <- c(50, 80, 120, 200, 300, 150, 90, 60)
           yi <- c(29.92, 56.9, 101.25, 123.06, 207.23, 105.91, 68.59, 40.05)
           fi <- usp_ajuster(xi, yi); t0 <- test_tost_intercept(xi, yi, fi$pi)
           rho <- stats::qt(0.90, 6) * t0$se / t0$delta
           l <- ligne(usp_tests(fi, boot_fictif(fi), methode = "premium"), NOM_TOST165)
           identical(l$type, "test") && identical(l$verdict, "ALERTE") &&
             identical(l$p_retenue, t0$p) && identical(l$p_asymptotique, t0$p) &&
             identical(l$nature_p, paste("sous le modele auxiliaire pondere : loi de Student",
                                         "(poids estimes), marge estimee sur les donnees")) &&
             identical(l$sens, "rejeter") && identical(l$inoperant, FALSE) &&
             identical(l$detail, avant165(xi, yi, pi = fi$pi, rho = sprintf("%.2f", rho)))
         })
# #716 : marge relative ecrite telle que saisie. Attendus ecrits en dur, texte
# entier compris ; J2 a alpha = 0,25, pour que les cinq marges donnent un test
# (a alpha = 0,10, 7 % releve de la regle R14, dont le texte ne cite pas la
# marge). ecarts716() rend les marges mal ecrites par la fonction de tests f.
MARGES716 <- c("10 %" = 0.10, "7 %" = 0.07, "12.5 %" = 0.125, "9.5 %" = 0.095, "29 %" = 0.29)
ecarts716 <- function(f) {
  fi <- usp_ajuster(c(50, 80, 120, 200, 300, 150, 90, 60),
                    c(29.92, 56.9, 101.25, 123.06, 207.23, 105.91, 68.59, 40.05))
  juste <- vapply(names(MARGES716), function(m) {
    l <- ligne(f(fi, boot_fictif(fi), alpha = 0.25, methode = "premium",
                 theta_equiv = MARGES716[[m]]), NOM_TOST165)
    if (!identical(l$type, "test")) stop("ligne TOST non testee a la marge ", m)
    identical(l$detail,
              paste0("Un OK (rejet de H0) prouve la proportionnalite pratique, |a| < Delta (Delta = ", m,
                     " de la moyenne de y), une ALERTE ou un ECHEC n'etablit ni l'equivalence ni un ecart",
                     " a la proportionnalite. A lire avec \"Nullite de la constante (proportionnalite stricte)\"."))
  }, logical(1))
  names(MARGES716)[!juste]
}
verifier("TOST (#716) : marges de 10, 7, 12,5, 9,5 et 29 % ecrites telles que saisies",
         identical(ecarts716(usp_tests), character(0)))
# Cas negatif : le format d'avant #716 (%.0f), remis dans une copie de
# usp_tests(), est signale aux deux marges non entieres.
verifier("TOST (#716), cas negatif : le format %.0f d'avant est signale a 12,5 et 9,5 %",
         {
           src <- deparse(usp_tests)
           anc <- sub("%g %% de la moyenne de y", "%.0f %% de la moyenne de y", src, fixed = TRUE)
           f <- eval(parse(text = anc)); environment(f) <- environment(usp_tests)
           sum(anc != src) == 1L && identical(ecarts716(f), c("12.5 %", "9.5 %"))
         })
verifier("TOST (#165, #298 critere (f)), branches non calculees inchangees : marge invalide et volumes constants non applicables, sans phrase de condition ni de la regle R14",
         {
           a <- tost165(fit, delta_equiv = -1)
           b <- tost165(usp_ajuster(rep(100, 8), y))
           c0 <- tost165(usp_ajuster(x, rep(70, 8)))
           all(vapply(list(a, b, c0), function(l)
             identical(l$type, "non applicable") && identical(l$verdict, "INFO") &&
               !grepl("condition necessaire", l$detail, fixed = TRUE) &&
               !grepl(PREFIXE_R14, l$detail, fixed = TRUE), logical(1)))
         })
# Propriete (graine explicite, engine_sous_graine()) : 30 series simulees,
# marge fixee a priori Delta = se(a) x k, k log-uniforme sur [0,2 ; 4], alpha
# tire dans {0,05 ; 0,10 ; 0,20}. Critere (e) de #298 : diagnostic si et
# seulement si p_plancher >= alpha ; jamais un test dont le detail dit "OK
# inatteignable" ; chaque branche est rencontree.
verifier("TOST (#165, #298 critere (e)), propriete sur 30 series simulees (graine 165) : diagnostic R14 si et seulement si p_plancher >= alpha, jamais 'ALERTE inatteignable' (#514), jamais un test avec 'OK inatteignable' ; les trois branches (test, R14 sous et au-dessus de SEUIL_ECHEC_SENS_REJETER) rencontrees",
         {
           sim <- engine_sous_graine(165L, lapply(1:30, function(i) {
             xs <- 100 * exp(cumsum(stats::rnorm(8, 0.03, 0.08)))
             ys <- 0.7 * xs * exp(stats::rnorm(8, 0, 0.15)) + stats::rnorm(1, 0, 10)
             list(x = xs, y = ys, k = exp(stats::runif(1, log(0.2), log(4))),
                  alpha = sample(c(0.05, 0.10, 0.20), 1))
           }))
           pb <- character(0); vu <- c(remplie = 0L, r14 = 0L, r14_alerte = 0L)
           for (i in seq_along(sim)) {
             s <- sim[[i]]
             f <- usp_ajuster(s$x, s$y)
             t0 <- test_tost_intercept(s$x, s$y, f$pi)
             d <- t0$se * s$k
             l <- ligne(usp_tests(f, boot_fictif(f), alpha = s$alpha, methode = "premium",
                                  delta_equiv = d), NOM_TOST165)
             pp <- stats::pt(d / t0$se, 6, lower.tail = FALSE)
             p0 <- test_tost_intercept(s$x, s$y, f$pi, delta_abs = d)$p
             diag <- identical(l$type, "diagnostic")
             rem <- grepl("Un OK (rejet de H0) prouve", l$detail, fixed = TRUE)
             alerte <- grepl("ALERTE inatteignable", l$detail, fixed = TRUE)
             if (rem) vu["remplie"] <- vu["remplie"] + 1L
             else if (diag && pp >= SEUIL_ECHEC_SENS_REJETER) vu["r14_alerte"] <- vu["r14_alerte"] + 1L
             else if (diag) vu["r14"] <- vu["r14"] + 1L
             if (diag != (pp >= s$alpha) || diag == rem ||
                 (identical(l$type, "test") && grepl("OK inatteignable", l$detail, fixed = TRUE)) ||
                 (diag && !champs_r14(l, p0)) ||
                 alerte ||
                 (rem && !endsWith(l$detail, avant165(s$x, s$y, delta_abs = d, pi = f$pi))))
               pb <- c(pb, sprintf("serie %d (type %s, verdict %s)", i, l$type, l$verdict))
           }
           if (length(pb)) paste(pb, collapse = " ; ")
           else if (any(vu == 0L)) paste("branche non rencontree :", paste(names(vu)[vu == 0L], collapse = ", "))
           else TRUE
         })


## --- 5. Invariant I2 sur run_engine() ----------------------------------------
# Aucune ligne dont la p Monte-Carlo manque ne retombe sur une nature
# "asymptotique" sans motif : a T = 8, la seule ligne a p asymptotique sans
# statistique Monte-Carlo (Anscombe-Glynn, T >= 20) est non applicable.
inv_i2 <- function(res) {
  tb <- engine_table_tests(res)
  n_nu <- sum(tb$nature_p == "asymptotique", na.rm = TRUE)
  if (n_nu == 0L && all(is.na(res$bootstrap$motif_mc) | nzchar(res$bootstrap$motif_mc))) TRUE
  else paste("lignes 'asymptotique' sans motif :", n_nu)
}
res_ln <- run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                     nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                     date_reference = DATE_REFERENCE_TESTS)
res_vc <- run_engine(xt = rep(100, 8), yt = y, methode = "premium", segment = 1, annexe = "II",
                     nature_donnees = "brutes", B = B_MIN_USAGE, seed = 20260831,
                     date_reference = DATE_REFERENCE_TESTS)
verifier("Invariant I2 : donnees de test, aucune nature 'asymptotique' sans motif ; motif_mc tout NA",
         isTRUE(inv_i2(res_ln)) && all(is.na(res_ln$bootstrap$motif_mc)) &&
           identical(names(res_ln$bootstrap$motif_mc), names(USP_CATALOGUE_MC)))
verifier("Invariant I2 : volumes constants, aucune nature 'asymptotique' sans motif", inv_i2(res_vc))
verifier("engine_table_tests : colonne p_min presente, une valeur par ligne",
         { tb <- engine_table_tests(res_ln); "p_min" %in% names(tb) && nrow(tb) == length(res_ln$tests) })
# L'invariant I5 (memes lignes a volumes constants) est teste dans
# test_volumes_constants.R (#59).
# B = B_MIN_USAGE = 99 : IC bootstrap 90 % calcule (plus de 20 tirages), donc
# ligne de largeur d'IC presente (48 lignes avant #45) ; sous 21 tirages, que
# run_engine() n'admet plus, elle manquait (47 lignes). Depuis #45 : plus la
# ligne de l'IC restreint (meme regle) et les deux lignes LR sur delta.
verifier("run_engine : 49 lignes hors lecture conjointe sur les donnees de test a B = B_MIN_USAGE (lignes de largeur d'IC et de LR sur delta comprises ; LB1r retiree, #303 ; trois lignes retirees, #302 ; ligne Student ajoutee, #423 ; ligne de Bartels ajoutee, #48 ; lignes de famille de #297 en fin)",
         sum(vapply(res_ln$tests, function(l) !identical(l$fonction, "engine_p_famille"), NA)) == 49L &&
           all(vapply(res_ln$tests[-(1:49)], function(l) identical(l$fonction, "engine_p_famille"), NA)) &&
           !is.null(res_ln$ic_bootstrap) &&
           any(vapply(res_ln$tests, function(l) identical(l$test, "Largeur relative de l'IC bootstrap 90%"),
                      logical(1))))

## --- 6. Champ inoperant (#129, point 3) ----------------------------------------
# add() pose sur chaque ligne un logique inoperant, TRUE si et seulement si la
# bascule de la regle R1 a eu lieu (detail prefixe "TEST INOPERANT"), FALSE
# sinon, jamais NA ; apres p_min et fonction, suivi des champs p_min_mc
# depuis #125 (D1-10) et mc_nom depuis #330. Invariant verifie sur les lignes de run_engine() de
# ce fichier et sur celles des sept references versionnees (tests/reference/,
# qui portent p_min_mc apres la regeneration de #125).
inv_inop <- function(tt) {
  ok_type <- vapply(tt, function(l) is.logical(l$inoperant) && length(l$inoperant) == 1L &&
                      !is.na(l$inoperant), logical(1))
  if (!all(ok_type)) return(paste("inoperant non logique, NA ou de longueur != 1 :",
                                  sum(!ok_type), "ligne(s)"))
  inop <- vapply(tt, function(l) l$inoperant, logical(1))
  pref <- vapply(tt, function(l) startsWith(l$detail, "TEST INOPERANT"), logical(1))
  noms_ok <- vapply(tt, function(l) identical(tail(names(l), 5L),
                                              c("p_min", "fonction", "inoperant", "p_min_mc", "mc_nom")),
                    logical(1))
  diag_ok <- all(vapply(tt[inop], function(l) identical(l$type, "diagnostic") &&
                          identical(l$verdict, "INFO"), logical(1)))
  if (!identical(inop, pref)) paste("inoperant != prefixe TEST INOPERANT :", sum(inop != pref), "ligne(s)")
  else if (!all(noms_ok)) paste("ordre des derniers champs faux :", sum(!noms_ok), "ligne(s)")
  else if (!diag_ok) "ligne inoperante hors diagnostic INFO"
  else TRUE
}
verifier("add() : bascule R1 -> inoperant TRUE ; p_min < alpha, p_min NA -> FALSE ; derniers champs p_min, fonction, inoperant, p_min_mc",
         {
           r <- reg_fictif()
           r$add("F", "t1", "ref", fonction = "usp_tests", p_ex = 0.9, p_min = 0.125)
           r$add("F", "t2", "ref", fonction = "usp_tests", p_ex = 0.06, p_min = 4 / 70)
           r$add("F", "t3", "ref", fonction = "usp_tests", p_ex = 0.01)
           r$add("F", "t4", "ref", fonction = "usp_tests", type = "diagnostic", estim = 1, p_min = 0.5)
           L <- r$lignes()
           identical(vapply(L, function(l) l$inoperant, logical(1)), c(TRUE, FALSE, FALSE, FALSE)) &&
             isTRUE(inv_inop(L))
         })
verifier("add() : ligne R3 (statistique observee non finie, degenerescence) -> inoperant FALSE",
         {
           r <- reg_motif(MOTIF_MC_OBS_NON_FINIE)
           r$add("F", "t", "ref", fonction = "usp_tests", p_as = 0.3, mc_nom = "S", p_min = 0.5)
           r2 <- reg_motif(MOTIF_MC_DISPERSION_NULLE)
           r2$add("F", "t", "ref", fonction = "usp_tests", p_ex = 0.3, mc_nom = "S", p_min = 0.5)
           l <- r$lignes()[[1]]; l2 <- r2$lignes()[[1]]
           identical(l$type, "non applicable") && identical(l$inoperant, FALSE) &&
             identical(l2$type, "diagnostic") && identical(l2$inoperant, FALSE) &&
             isTRUE(inv_inop(list(l, l2)))
         })
verifier("add() : ligne sans aucune p-value (#128, point 2') -> inoperant FALSE ; avec p_min >= alpha -> TRUE",
         {
           r <- reg_fictif()
           r$add("F", "t", "ref", fonction = "usp_tests", p_min = 4 / 70)
           r$add("F", "u", "ref", fonction = "usp_tests", p_min = 0.125)
           L <- r$lignes()
           startsWith(L[[1]]$detail, "aucune p-value disponible") && identical(L[[1]]$inoperant, FALSE) &&
             identical(L[[2]]$inoperant, TRUE) && isTRUE(inv_inop(L))
         })
verifier("run_engine() : inoperant <=> prefixe TEST INOPERANT sur toutes les lignes (T = 8, volumes constants, T = 10, T = 12)",
         {
           v <- lapply(list(T8 = res_ln, vc = res_vc, T10 = res10, T12 = res12), function(r) inv_inop(r$tests))
           ok <- vapply(v, isTRUE, logical(1))
           cs10 <- ligne(res10$tests, "Tendance par signes du ratio S/P")
           cs12 <- ligne(res12$tests, "Tendance par signes du ratio S/P")
           if (!all(ok)) paste(names(v)[!ok], unlist(v[!ok]), collapse = " ; ")
           else isTRUE(cs10$inoperant) && identical(cs12$inoperant, FALSE) &&
             any(vapply(res_ln$tests, function(l) l$inoperant, logical(1)))
         })
verifier("References versionnees (les 7 cas de tests/reference/, liste complete, #567) : inoperant <=> prefixe TEST INOPERANT, jamais NA, derniers champs p_min, fonction, inoperant, p_min_mc",
         {
           cas <- c("premium", "reserve1", "reserve2", "premium_ii6", "premium_net", "premium_interieur",
                    "reserve2_trapeze")
           presents <- sub("\\.rds$", "", list.files(file.path(RACINE, "tests", "reference"), "\\.rds$"))
           if (!setequal(cas, presents)) return(paste("cas non couverts :", paste(setdiff(presents, cas), collapse = ", ")))
           v <- lapply(cas, function(k) {
             f <- file.path(RACINE, "tests", "reference", paste0(k, ".rds"))
             if (!file.exists(f)) "reference absente" else inv_inop(readRDS(f)$tests)
           })
           ok <- vapply(v, isTRUE, logical(1))
           if (all(ok)) TRUE else paste(cas[!ok], unlist(v[!ok]), collapse = " ; ")
         })
verifier("engine_table_tests : colonne logique inoperant, derniere colonne, alignee sur le champ des lignes",
         {
           tb <- engine_table_tests(res_ln)
           identical(tail(names(tb), 2L), c("fonction", "inoperant")) && is.logical(tb$inoperant) &&
             !anyNA(tb$inoperant) &&
             identical(tb$inoperant, vapply(res_ln$tests, function(l) l$inoperant, logical(1)))
         })

## --- #214 : aucun detail ne declare une p-value retenue ------------------------
# Decision Q-F-5 (neutralisation, sur le modele du regime 2 de #187) : quand la
# regle R1 bascule une ligne en test inoperant, add() ne retient aucune
# p-value ; un detail qui affirmerait "p ... est retenue" contredirait le
# prefixe "TEST INOPERANT ... aucun verdict". Les phrases RESET, OLS-CUSUM et
# Runsr (regimes 1 et 3) disent donc la p calculee et renvoient a nature_p.
# Motif d'affirmation (MOTIFS_RETENUE_214), trois formes : verbe au singulier
# ("est retenue", "est retenu", hors "n'est retenue") ; verbe au pluriel
# precede, dans la meme proposition, d'un nom de p ("les p-values ... sont
# retenues", hors "ne sont", pour ne pas viser "residus de Mack sont
# retenus" de mw) ; adjectif directement apres un nom de p ("p_mc retenue",
# "p exacte retenue", "p-value EXACTE retenue", "Monte-Carlo retenue",
# "asymptotique retenue"). "non retenue" n'est pas vise (le mot qui precede
# "retenue" n'est pas un nom de p). Phrases admises, retirees avant la
# recherche (EXCLUS_RETENUE_214) : "Aucune p-value retenue" (grandeur
# rivee) ; "p-value retenue, s'il en est une" (renvoi a nature_p) ; la
# phrase de add() (regle R1, branche "ne pas rejeter" hors bascule, ou la p
# Monte-Carlo est effectivement retenue) "la p-value Monte-Carlo retenue,
# simulee sous le modele ajuste, peut", dont la presence dans R/engine.R est
# verifiee ci-dessous pour que l'exclusion ne survive pas a son texte. Les
# six configurations de CAS, recalculees a B = 99 pour la duree (le texte
# de ces phrases ne depend pas de B), plus les deux jeux de #214 a alpha =
# 0,05 : regime 1 de Runsr (donnees_ln.csv, p_min = 0,0571 >= alpha) et
# regime 3 (donnees_ln_interieur.csv, branche Monte-Carlo de R1), tous deux
# inoperants avant #303 ; depuis, le regime 1 est un diagnostic de la regle
# R15 (pi_t constant), seul le regime 3 reste inoperant.
NOM_P_214 <- "(p-values?|p_mc|p exacte|p-value EXACTE|Monte-Carlo|exacte|EXACTE|asymptotique)"
MOTIFS_RETENUE_214 <- c(
  "(?<!n')\\best retenue?s?\\b",
  "\\bp(-values?|_mc)?\\b[^.;:]{0,80}(?<!ne )\\bsont retenue?s\\b",
  paste0("\\b", NOM_P_214, " retenue?s?\\b"))
# "ni p-value retenue" : phrase fixe de la regle R15 (#303), negative.
# "p exacte retenue ou non" : texte T-1 des lignes de famille (#297,
# DETAIL_P_FAMILLE, reecrit par #514), qui parle des lignes membres et non de
# la ligne de famille (diagnostic sans p retenue) ; sa presence dans le texte
# du moteur est verifiee ci-dessous. "la p Monte-Carlo retenue n'a pas
# exactement" : seuil de la constante (#314, texte de #514), ecrit seulement
# quand la p Monte-Carlo de la constante est calculee, ligne sans p_min (R1
# sans objet) : c'est alors la p retenue.
EXCLUS_RETENUE_214 <- c("Aucune p-value retenue", "aucune p-value retenue", "ni p-value retenue",
                        "p-value retenue, s'il en est une",
                        "la p-value Monte-Carlo retenue, simulee sous le modele ajuste, peut",
                        "p exacte retenue ou non",
                        "la p Monte-Carlo retenue n'a pas exactement")
affirme_retenue <- function(d) {
  if (is.na(d)) return(FALSE)
  for (e in EXCLUS_RETENUE_214) d <- gsub(e, "", d, fixed = TRUE)
  any(vapply(MOTIFS_RETENUE_214, grepl, logical(1), x = d, perl = TRUE))
}
verifier("#214 : la phrase admise de add() (R1, p Monte-Carlo retenue hors bascule) figure dans R/engine.R",
         any(grepl(EXCLUS_RETENUE_214[5], readLines(file.path(RACINE, "R", "engine.R"), warn = FALSE),
                   fixed = TRUE)))
# Depuis #514 (specification finale d'actuary), les textes T-1 et T-2 ne
# parlent plus de la p retenue des lignes membres : ils ne doivent affirmer
# aucune p-value retenue, sans exclusion propre.
verifier("#214 / #297 : DETAIL_P_FAMILLE et DETAIL_P_GLOBALE n'affirment aucune p-value retenue (#514)",
         !affirme_retenue(gsub("\\s+", " ", DETAIL_P_FAMILLE)) &&
           !affirme_retenue(gsub("\\s+", " ", DETAIL_P_GLOBALE)))
ln214 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
li214 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
tri214 <- local({
  df <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
})
lnp214 <- function(d, ...) run_engine(xt = d$xt, yt = d$yt, segment = 1, annexe = "II", B = 99, ...,
                                      date_reference = DATE_REFERENCE_TESTS)
cas214 <- list(
  premium = lnp214(ln214, methode = "premium", nature_donnees = "brutes"),
  reserve1 = lnp214(ln214, methode = "reserve1"),
  reserve2 = run_engine(methode = "reserve2", triangle = tri214, segment = 1, annexe = "II", B = 99,
                        date_reference = DATE_REFERENCE_TESTS),
  premium_ii6 = run_engine(xt = ln214$xt, yt = ln214$yt, methode = "premium", segment = 6, annexe = "II",
                           nature_donnees = "brutes", B = 99, date_reference = DATE_REFERENCE_TESTS),
  premium_net = lnp214(ln214, methode = "premium", nature_donnees = "nettes"),
  premium_interieur = lnp214(li214, methode = "premium", nature_donnees = "brutes"),
  j214_regime1 = lnp214(ln214, methode = "premium", nature_donnees = "brutes", alpha = 0.05),
  j214_regime3 = lnp214(li214, methode = "premium", nature_donnees = "brutes", alpha = 0.05))
NM_RUNSR <- "Test des suites sur ratios bruts"
# Depuis #303 (regle R15), Runsr a pi_t constant (regime 1) est un
# diagnostic pose par usp_tests() : R1 ne s'y applique plus (inoperant
# FALSE), et la proposition de renvoi a nature_p est retiree ; le regime 3
# (pi_t variable) reste un test inoperant par R1.
verifier("#214 jeux : alpha = 0,05, Runsr regime 1 en diagnostic R15 (p exacte calculee), regime 3 inoperant (Monte-Carlo) avec mention M17a, sans renvoi a nature_p (#514)",
         {
           a <- ligne(cas214$j214_regime1$tests, NM_RUNSR); b <- ligne(cas214$j214_regime3$tests, NM_RUNSR)
           isFALSE(a$inoperant) && identical(a$type, "diagnostic") && is.na(a$p_retenue) &&
             identical(a$verdict, "INFO") && grepl("regle R15", a$detail, fixed = TRUE) &&
             !grepl(RENVOI_NATURE_P_514, a$detail, fixed = TRUE) &&
             is.finite(a$p_exacte) && grepl("p exacte identiques a celles", a$detail, fixed = TRUE) &&
             isTRUE(b$inoperant) && is.na(b$p_retenue) && identical(b$verdict, "INFO") &&
             startsWith(b$detail, "TEST INOPERANT au seuil alpha = 0.05") &&
             grepl(MENTION_PI_VARIABLE_TEST, b$detail, fixed = TRUE) &&
             !grepl(RENVOI_NATURE_P_514, b$detail, fixed = TRUE) &&
             !is.finite(b$p_exacte) && is.finite(b$p_mc)
         })
verifier("#214 : aucune ligne inoperante (six cas, deux jeux de #214) ne declare une p-value retenue",
         {
           k <- unlist(lapply(names(cas214), function(nm)
             vapply(Filter(function(l) isTRUE(l$inoperant), cas214[[nm]]$tests), function(l)
               if (affirme_retenue(l$detail)) paste(nm, l$test, sep = " / ") else NA_character_, "")))
           n_inop <- sum(vapply(cas214, function(r)
             sum(vapply(r$tests, function(l) isTRUE(l$inoperant), logical(1))), numeric(1)))
           if (any(!is.na(k))) paste(k[!is.na(k)], collapse = " ; ") else n_inop > 0
         })
verifier("#214 : aucun detail, inoperant ou non (six cas, deux jeux de #214), ne declare une p-value retenue",
         {
           k <- unlist(lapply(names(cas214), function(nm)
             vapply(cas214[[nm]]$tests, function(l)
               if (affirme_retenue(l$detail)) paste(nm, l$test, sep = " / ") else NA_character_, "")))
           if (any(!is.na(k))) paste(k[!is.na(k)], collapse = " ; ") else TRUE
         })
verifier("#214 : motif d'affirmation, temoins positifs (anciennes phrases) et negatifs (phrases admises)",
         all(vapply(c("La p Monte-Carlo, simulee sous le modele ajuste, est retenue.",
                      "La formule asymptotique n'a aucune validite a T = 8 : p_mc retenue",
                      "la p-value EXACTE est retenue (convention bilaterale",
                      "Seule la p-value Monte-Carlo, simulee sous le modele ajuste avec ses pi_t, est retenue ;",
                      "la p exacte retenue", "la p-value EXACTE retenue (convention",
                      "la p asymptotique est retenu", "les p-values Monte-Carlo sont retenues",
                      "la p-value asymptotique retenue", "p_mc est retenue ; la p-value retenue, s'il en est une"),
                    affirme_retenue, logical(1))) &&
           !any(vapply(c("aucune p-value n'est retenue", "Aucune p-value retenue : la grandeur",
                       "Restituee en diagnostic (regle R15) : aucun verdict ni p-value retenue ;",
                         "pour information, non retenue", "est rapportee pour memoire et non retenue",
                         paste0(RENVOI_NATURE_P_514, "."),
                         paste("la p-value Monte-Carlo retenue, simulee sous le modele ajuste, peut",
                               "lui etre inferieure (erreur Monte-Carlo, non-echangeabilite) : ECHEC possible"),
                         "la p non simulee (loi du champ loi) non retenue",
                         "le modele restreint delta = 1, retenu par l'outil",
                         "3 residu(s) de Mack sont retenus pour les lignes fondees sur ces residus",
                         "Intervalle bootstrap de percentile du parametre retenu",
                         "conditionnelle a la structure de variance retenue",
                         "les p-values ne sont retenues que si"),
                       affirme_retenue, logical(1))))

# #514 (A3, S10 et S11) : texte propre en deux phrases au plus et 400
# caracteres au plus (regle R1 dans ses deux branches, ECHEC possible, TOST,
# pente, T = 10 et T = 12).
for (nm514 in names(cas214)) verifier_detail(cas214[[nm514]], paste("cas #214", nm514))
for (nm514 in c("tt", "t03", "t30", "t_neg", "t_i", "res12", "res10", "res10p"))
  if (exists(nm514, inherits = FALSE)) verifier_detail(get(nm514), paste("objet", nm514))

fin_fichier()
