###############################################################################
#  tests/unitaires/test_bartels.R  --  TEST DE BARTELS (RANGS DE VON NEUMANN,
#                                      #48)
#
#  Specification d'actuary du 28/11/2026 (docs/revues/
#  20261128-s10-bartels-enveloppes/actuary-specification-etape-2.md, par. 1
#  et par. 4 "Etape 4", criteres 1 a 9), adoptee par le mainteneur a PM-1
#  (synthese.md du meme dossier) :
#    - stat_bartels(), loi exacte .bartels_loi() (programmation dynamique,
#      cache .cache_bartels), bartels_p_exacte(), bartels_p_min(),
#      .bartels_extremes() ;
#    - entree Bartels en fin d'USP_CATALOGUE_MC, ligne "Test de Bartels
#      (rangs de von Neumann)" de la famille E., diagnostic par decision
#      depuis #659 (decision CV-17 du mainteneur, 23/12/2026 ; specification
#      docs/revues/20261224-b4-bartels-lecture-conjointe/
#      actuary-1-specification.md, partie A) : sans verdict ni p retenue,
#      hors de la p de famille E. et de la p globale ;
#    - invariance du bootstrap existant (risque 1) et absence d'alea.
#  Chaque controle d'integrite a une garde contre la comparaison vide (noms
#  lus presents, longueurs non nulles) et un cas negatif execute (rubrique
#  "controles qui ne peuvent pas echouer", Q-79-5).
#  Duree : six run_engine() (B = 999) et deux usp_bootstrap() (B = 999)
#  substitues, plus quelques appels a B = 99.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_bartels.R")

MOTEUR_48 <- environment(run_engine)
NOM_48 <- "Test de Bartels (rangs de von Neumann)"
FAM_E_48 <- "E."

# Loi de N par enumeration brute des T! ordres (engine_permutations(),
# independante de la programmation dynamique de .bartels_loi()) : table
# nommee N -> effectif.
loi_brute_48 <- function(P) {
  N <- rowSums((P[, -1L, drop = FALSE] - P[, -ncol(P), drop = FALSE])^2)
  tab <- table(N)
  list(N = as.numeric(names(tab)), n = as.numeric(tab))
}
# Comparaison de deux lois (garde contre la comparaison vide : supports non
# vides, champs presents, memes longueurs).
meme_loi_48 <- function(a, b) {
  !is.null(a$N) && !is.null(a$n) && !is.null(b$N) && !is.null(b$n) &&
    length(a$N) > 0L && length(a$N) == length(a$n) && length(b$N) == length(b$n) &&
    identical(as.numeric(a$N), as.numeric(b$N)) && identical(as.numeric(a$n), as.numeric(b$n))
}

## --- Critere 1 : loi exacte ------------------------------------------------------
L8 <- .bartels_loi(8)
verifier("C1 T = 8 : 147 valeurs de N, total 40320, N = 7 et N = 161 comptes 2 fois, E[RVN] = 2, Var = 0,401361",
         {
           ev <- sum(L8$N * L8$n) / L8$total / L8$D
           vv <- sum((L8$N / L8$D)^2 * L8$n) / L8$total - ev^2
           length(L8$N) == 147L && identical(sum(L8$n), 40320) && identical(L8$total, 40320) &&
             identical(L8$D, 42) && min(L8$N) == 7 && L8$n[1] == 2 && max(L8$N) == 161 &&
             L8$n[length(L8$n)] == 2 && isTRUE(proche(ev, 2, rel = 1e-12)) &&
             abs(vv - 0.401361) < 5e-7
         })
verifier("C1 Var(RVN) = 4 (T - 2)(5 T^2 - 2 T - 9) / (5 T (T + 1)(T - 1)^2) et E[RVN] = 2, T = 4 a 9",
         all(vapply(4:9, function(T) {
           L <- .bartels_loi(T)
           ev <- sum(L$N * L$n) / L$total / L$D
           vv <- sum((L$N / L$D)^2 * L$n) / L$total - ev^2
           vb <- 4 * (T - 2) * (5 * T^2 - 2 * T - 9) / (5 * T * (T + 1) * (T - 1)^2)
           isTRUE(proche(ev, 2, rel = 1e-12)) && isTRUE(proche(vv, vb, rel = 1e-10))
         }, logical(1))))
verifier("C1 loi de la programmation dynamique = enumeration brute par engine_permutations(T), T = 5 a 8",
         all(vapply(5:8, function(T)
           meme_loi_48(.bartels_loi(T), loi_brute_48(engine_permutations(T))), logical(1))))
verifier("C1 cas negatifs executes : un ordre retire, un effectif altere, un support vide -> comparaison en echec",
         {
           P <- engine_permutations(7L)
           L7 <- .bartels_loi(7)
           L7b <- L7; L7b$n[3] <- L7b$n[3] + 1
           vide <- list(N = numeric(0), n = numeric(0))
           !meme_loi_48(L7, loi_brute_48(P[-17L, ])) && !meme_loi_48(L7b, loi_brute_48(P)) &&
             !meme_loi_48(vide, vide) && !meme_loi_48(L7, list(N = L7$N))
         })
verifier("C1 cache deterministe : appel repete identical(), cle \"T8\" dans .cache_bartels ; T hors domaine refuse",
         identical(.bartels_loi(8), L8) && identical(MOTEUR_48$.cache_bartels[["T8"]], L8) &&
           leve_erreur(.bartels_loi(T_MAX_ENUM_PERMUTATION + 1L)) && leve_erreur(.bartels_loi(1)) &&
           leve_erreur(.bartels_loi(7.5)))

## --- Critere 2 : p exacte --------------------------------------------------------
P8 <- engine_permutations(8L)
N8 <- rowSums((P8[, -1L] - P8[, -8L])^2)
p_brute_48 <- function(n) min(1, 2 * min(sum(N8 <= n), sum(N8 >= n)) / nrow(P8))
verifier("C2 1:8 et 8:1 : RVN = 7/42, p = 4/40320 ; (4,6,2,8,1,7,3,5) : N = 161, p = 4/40320",
         identical(stat_bartels(1:8), 7 / 42) && identical(stat_bartels(8:1), 7 / 42) &&
           isTRUE(proche(bartels_p_exacte(1:8), 4 / 40320, rel = 1e-12)) &&
           isTRUE(proche(bartels_p_exacte(8:1), 4 / 40320, rel = 1e-12)) &&
           identical(stat_bartels(c(4, 6, 2, 8, 1, 7, 3, 5)), 161 / 42) &&
           isTRUE(proche(bartels_p_exacte(c(4, 6, 2, 8, 1, 7, 3, 5)), 9.920635e-5, rel = 1e-6)))
verifier("C2 (1,8,2,7,3,6,4,5) : N = 140, p = 0,03055556 ; (2,1,4,3,6,5,8,7) : N = 31, p = 0,04126984",
         identical(stat_bartels(c(1, 8, 2, 7, 3, 6, 4, 5)), 140 / 42) &&
           isTRUE(proche(bartels_p_exacte(c(1, 8, 2, 7, 3, 6, 4, 5)), 0.03055556, rel = 1e-6)) &&
           identical(stat_bartels(c(2, 1, 4, 3, 6, 5, 8, 7)), 31 / 42) &&
           isTRUE(proche(bartels_p_exacte(c(2, 1, 4, 3, 6, 5, 8, 7)), 0.04126984, rel = 1e-6)))
verifier("C2 un ordre par valeur de N (147) : p = comptage brut des 8! ordres, p = 1 en N = 84 seulement, invariance par transformation croissante",
         {
           rep_n <- P8[!duplicated(N8), , drop = FALSE]
           n_rep <- N8[!duplicated(N8)]
           p_moteur <- apply(rep_n, 1, function(v) bartels_p_exacte(exp(v / 3)))
           p_ref <- vapply(n_rep, p_brute_48, numeric(1))
           length(n_rep) == 147L && all(is.finite(p_moteur)) &&
             isTRUE(all(abs(p_moteur - p_ref) <= 1e-12)) &&
             identical(n_rep[p_moteur == 1], 84) &&
             all(abs(apply(rep_n, 1, function(v) stat_bartels(exp(v / 3))) - n_rep / 42) < 1e-12)
         })
verifier("C2 cas negatif : une p fausse (doublement retire) est detectee par le comptage brut",
         {
           v <- c(1, 8, 2, 7, 3, 6, 4, 5)
           p_faux <- bartels_p_exacte(v) / 2
           abs(p_faux - p_brute_48(140)) > 1e-6
         })
verifier("C2 ex aequo (exact et a TOL_EX_AEQUO) : p exacte NA, extremes NA, RVN fini (rangs moyens) ; T = 10 : p exacte NA",
         {
           v <- c(0.3, -1.2, 0.8, 0.3, 1.5, -0.4, 2.1, -0.9)
           w <- v; w[4] <- v[1] * (1 + 1e-14)
           v10 <- c(0.3, -1.2, 0.8, 0.31, 1.5, -0.4, 2.1, -0.9, 0.05, 1.1)
           engine_ex_aequo(w) && w[4] != w[1] &&
             is.na(bartels_p_exacte(v)) && is.na(bartels_p_exacte(w)) &&
             identical(.bartels_extremes(v), c(NA_real_, NA_real_)) &&
             is.finite(stat_bartels(v)) && identical(stat_bartels(v), stat_bartels(w)) &&
             is.na(bartels_p_exacte(v10)) && is.finite(stat_bartels(v10)) &&
             identical(.bartels_extremes(v10), c(NA_real_, NA_real_)) &&
             is.finite(bartels_p_exacte(v10[1:9]))
         })
verifier("C2 stat_bartels() : NA si denominateur nul (constante, une valeur, vide), sans erreur ; erreur sur NA comme test_runs()",
         identical(stat_bartels(rep(2, 8)), NA_real_) && identical(stat_bartels(3), NA_real_) &&
           identical(stat_bartels(numeric(0)), NA_real_) &&
           leve_erreur(stat_bartels(c(1, NA, 3, 4, 5))) && leve_erreur(test_runs(c(1, NA, 3, 4, 5))) &&
           leve_erreur(stat_bartels(c(1, Inf, 3, 4, 5))))

## --- Critere 3 : p_min -----------------------------------------------------------
verifier("C3 bartels_p_min(T) = 4/T!, T = 5 a 10 (1/30 ... 1,102e-6), = plus petite p de la loi exacte pour T = 4 a 9",
         all(vapply(5:10, function(T) identical(bartels_p_min(T), 4 / factorial(T)), logical(1))) &&
           isTRUE(proche(bartels_p_min(5), 1 / 30, rel = 1e-12)) &&
           isTRUE(proche(bartels_p_min(10), 1.102e-6, rel = 1e-3)) &&
           all(vapply(4:9, function(T) {
             L <- .bartels_loi(T)
             F <- cumsum(L$n); G <- rev(cumsum(rev(L$n)))
             isTRUE(proche(min(pmin(1, 2 * pmin(F, G) / L$total)), bartels_p_min(T), rel = 1e-12))
           }, logical(1))) &&
           identical(bartels_p_min(2), 1) && is.na(bartels_p_min(1)) && is.na(bartels_p_min(NA)))

## --- Critere 5 : alea ------------------------------------------------------------
# TRUE si f() modifie .Random.seed de l'environnement global.
consomme_alea_48 <- function(f) {
  set.seed(4801L)
  s0 <- get(".Random.seed", envir = globalenv())
  f()
  !identical(get(".Random.seed", envir = globalenv()), s0)
}
d_p <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
fit_p <- usp_ajuster(d_p$xt, d_p$yt)
e_p <- .usp_contexte_mc(fit_p$x, fit_p$y, fit_p$z, fit_p$pi)
verifier("C5 entree Bartels (calc, extremes, loi recalculee hors cache) : .Random.seed inchange ; cas negatif : runif(1) detecte",
         {
           ent <- USP_CATALOGUE_MC$Bartels
           rm(list = ls(MOTEUR_48$.cache_bartels), envir = MOTEUR_48$.cache_bartels)
           ent_alea <- .mc_entree(function(e) { stats::runif(1); stat_bartels(e$z) }, "deux")
           !is.null(ent) && is.function(ent$calc) && is.function(ent$extremes) &&
             !consomme_alea_48(function() ent$calc(e_p)) &&
             !consomme_alea_48(function() ent$extremes(e_p)) &&
             !consomme_alea_48(function() bartels_p_exacte(e_p$z)) &&
             exists("T8", envir = MOTEUR_48$.cache_bartels, inherits = FALSE) &&
             consomme_alea_48(function() ent_alea$calc(e_p)) &&
             consomme_alea_48(function() stats::runif(1))
         })

## --- Entree de catalogue ---------------------------------------------------------
verifier("Catalogue : 32 entrees, Bartels en derniere position, queue \"deux\", calc = stat_bartels(e$z), extremes = c(7, 161)/42 sur premium",
         identical(length(USP_CATALOGUE_MC), 32L) &&
           identical(utils::tail(names(USP_CATALOGUE_MC), 2L), c("Grubbsr", "Bartels")) &&
           identical(USP_CATALOGUE_MC$Bartels$queue, "deux") &&
           is.null(USP_CATALOGUE_MC$Bartels$degenere) && is.null(USP_CATALOGUE_MC$Bartels$non_definie) &&
           identical(USP_CATALOGUE_MC$Bartels$calc(e_p), stat_bartels(fit_p$z)) &&
           identical(USP_CATALOGUE_MC$Bartels$extremes(e_p), c(7, 161) / 42) &&
           identical(.bartels_extremes(1:8)[1], stat_bartels(1:8)) &&
           identical(.bartels_extremes(1:8)[2], stat_bartels(c(4, 6, 2, 8, 1, 7, 3, 5))))

## --- Cas de reference lognormaux (B = 999, graine par defaut) ----------------------
CAS_LN_48 <- list(
  premium = list(d = "donnees_ln.csv", methode = "premium", segment = 1, nature = "brutes"),
  premium_net = list(d = "donnees_ln.csv", methode = "premium", segment = 1, nature = "nettes"),
  premium_ii6 = list(d = "donnees_ln.csv", methode = "premium", segment = 6, nature = "brutes"),
  reserve1 = list(d = "donnees_ln.csv", methode = "reserve1", segment = 1, nature = NULL),
  premium_interieur = list(d = "donnees_ln_interieur.csv", methode = "premium", segment = 1, nature = "brutes"))
RES_48 <- lapply(CAS_LN_48, function(k) {
  d <- utils::read.csv(file.path(RACINE, "tests", "donnees", k$d))
  args <- list(xt = d$xt, yt = d$yt, methode = k$methode, segment = k$segment, annexe = "II",
               date_reference = DATE_REFERENCE_TESTS)
  if (!is.null(k$nature)) args$nature_donnees <- k$nature
  do.call(run_engine, args)
})
ligne_48 <- function(res, nom = NOM_48) {
  l <- Filter(function(t) identical(t$test, nom), res$tests)
  if (length(l) != 1L) stop("ligne introuvable ou multiple : ", nom)
  l[[1]]
}

## --- Critere 6 : valeurs -----------------------------------------------------------
# Champs communs d'un diagnostic par decision (#659) : ni verdict, ni p
# retenue, ni sens, ni plancher Monte-Carlo lu ; p_min conservee ; phrase de
# decision en fin de detail (aucun ex aequo sur ces cas).
FIN_DECISION_659 <- paste(
  "Diagnostic par decision, sans verdict ni p-value retenue : la ligne",
  "\"Autocorrelation d'ordre 1 (Durbin-Watson)\" fait foi.")
diagnostic_659 <- function(l)
  identical(l$type, "diagnostic") && identical(l$verdict, "INFO") && identical(l$sens, NA_character_) &&
    identical(l$p_retenue, NA_real_) && identical(l$nature_p, NA_character_) &&
    identical(l$p_min_mc, NA_real_) && isFALSE(l$inoperant) && endsWith(l$detail, FIN_DECISION_659)
verifier("C6 premium, premium_net, premium_ii6, reserve1 (#659) : diagnostic par decision, INFO, sans p retenue ; RVN = 1,5, p exacte = 18964/40320, p Monte-Carlo = 0,49, p_min = 4/8! conservees ; detail sans mention de regime",
         all(vapply(c("premium", "premium_net", "premium_ii6", "reserve1"), function(cas) {
           l <- ligne_48(RES_48[[cas]])
           isTRUE(RES_48[[cas]]$ok) && identical(l$stat, 1.5) && diagnostic_659(l) &&
             isTRUE(proche(l$p_exacte, 18964 / 40320, rel = 1e-12)) &&
             isTRUE(proche(l$p_exacte, 0.4703373, rel = 1e-7)) &&
             is.finite(l$p_mc) && abs(l$p_mc - 0.49) <= 2 / 1000 + 1e-12 && is.finite(l$err_mc) &&
             identical(l$p_min, 4 / factorial(8)) && identical(l$fonction, "stat_bartels") &&
             identical(l$mc_nom, "Bartels") && identical(l$base, "z") && identical(l$stat_nom, "RVN") &&
             startsWith(l$famille, FAM_E_48) && is.na(l$p_asymptotique) &&
             startsWith(l$detail, "Compare les rangs des residus standardises") &&
             !length(mentions_presentes(l$detail))
         }, logical(1))))
verifier("C6 premium_interieur (V3b, #659) : diagnostic par decision, p exacte NA, p Monte-Carlo = 0,526 (+- 2/1000) et p_min conservees, mention M17b en tete ; plancher garde dans bootstrap$p_min_mc",
         {
           r <- RES_48$premium_interieur; l <- ligne_48(r)
           identical(r$bootstrap$p_mc_regime$variante, "V3b") && is.na(l$p_exacte) && diagnostic_659(l) &&
             is.finite(l$p_mc) && abs(l$p_mc - 0.526) <= 2 / 1000 + 1e-12 && is.finite(l$err_mc) &&
             identical(l$p_min, 4 / factorial(8)) && is.na(l$p_asymptotique) &&
             isTRUE(proche(l$stat, 99 / 42, rel = 1e-12)) &&
             startsWith(l$detail, MENTION_PI_VARIABLE_DIAG) && identical(mentions_presentes(l$detail), "M17b") &&
             isTRUE(proche(r$bootstrap$p_min_mc[["Bartels"]], 2 / 1000, rel = 1e-12))
         })
verifier("C6 atomes de la colonne Bartels de stats_boot : RVN x 42 entier a 1e-9 pres (T = 8), aucune valeur non finie, 999 lignes",
         all(vapply(c("premium", "premium_interieur"), function(cas) {
           sb <- RES_48[[cas]]$bootstrap$stats_boot
           !is.null(colnames(sb)) && "Bartels" %in% colnames(sb) && nrow(sb) == 999L &&
             all(is.finite(sb[, "Bartels"])) && all(abs(sb[, "Bartels"] * 42 - round(sb[, "Bartels"] * 42)) < 1e-9)
         }, logical(1))))
verifier("C6 premium : ligne placee juste apres \"Test des suites (aleatoire des signes)\"",
         {
           noms <- vapply(RES_48$premium$tests, `[[`, "", "test")
           i <- match(NOM_48, noms)
           !is.na(i) && identical(noms[i - 1L], "Test des suites (aleatoire des signes)")
         })

## --- Critere 3 (suite) : operance aux cinq cas ----------------------------------------
verifier("C3 diagnostic par decision, jamais inoperant, a alpha = 0,10 et 0,05 sur les cinq cas lognormaux (usp_tests() rappele a 0,05)",
         all(vapply(names(CAS_LN_48), function(cas) {
           r <- RES_48[[cas]]
           d <- utils::read.csv(file.path(RACINE, "tests", "donnees", CAS_LN_48[[cas]]$d))
           f <- usp_ajuster(d$xt, d$yt)
           l05 <- Filter(function(t) identical(t$test, NOM_48),
                         usp_tests(f, r$bootstrap, alpha = 0.05, methode = CAS_LN_48[[cas]]$methode))
           length(l05) == 1L && diagnostic_659(ligne_48(r)) && diagnostic_659(l05[[1]])
         }, logical(1))))

## --- Critere 4 : invariance du bootstrap existant (risque 1) -----------------------
CAT_SANS_48 <- USP_CATALOGUE_MC[setdiff(names(USP_CATALOGUE_MC), "Bartels")]
# usp_bootstrap() avec un catalogue substitue dans environment(run_engine)
# (ADR 0016), restaure en sortie.
boot_substitue_48 <- function(fit, catalogue, B = 999) {
  ancien <- get("USP_CATALOGUE_MC", envir = MOTEUR_48)
  on.exit(assign("USP_CATALOGUE_MC", ancien, envir = MOTEUR_48))
  assign("USP_CATALOGUE_MC", catalogue, envir = MOTEUR_48)
  usp_bootstrap(fit, B = B, seed = 20260831, progres = FALSE)
}
CHAMPS_INV_48 <- c("stats_boot", "z_boot", "p_mc_regime", "p_mc", "B_effectif", "sigma_boot")
# Invariance de b_sans (catalogue sans Bartels) dans b_avec ; garde : champs
# presents et non vides dans les deux objets, colonne Bartels presente dans
# b_avec seul, anciennes colonnes = noms du catalogue sans l'entree.
invariance_48 <- function(b_sans, b_avec) {
  if (!all(CHAMPS_INV_48 %in% names(b_sans)) || !all(CHAMPS_INV_48 %in% names(b_avec))) return(FALSE)
  if (any(vapply(CHAMPS_INV_48, function(n) length(b_sans[[n]]) == 0L || length(b_avec[[n]]) == 0L,
                 logical(1)))) return(FALSE)
  anc <- colnames(b_sans$stats_boot)
  identical(anc, names(CAT_SANS_48)) && !("Bartels" %in% anc) &&
    identical(colnames(b_avec$stats_boot), c(anc, "Bartels")) &&
    identical(b_sans$stats_boot, b_avec$stats_boot[, anc, drop = FALSE]) &&
    identical(b_sans$z_boot, b_avec$z_boot) && identical(b_sans$p_mc_regime, b_avec$p_mc_regime) &&
    identical(b_sans$p_mc, b_avec$p_mc[anc]) && identical(b_sans$B_effectif, b_avec$B_effectif[anc]) &&
    identical(b_sans$sigma_boot, b_avec$sigma_boot) && !anyNA(b_avec$stats_boot[, "Bartels"])
}
# Les quatre cas a delta = 1 ont le meme bootstrap (memes donnees, B et
# graine ; seuls le melange et la section changent) : premium les couvre.
verifier("C4 premium (V1) et premium_interieur (V3b) : stats_boot[, anciennes], z_boot, p_mc_regime, p_mc, B_effectif, sigma_boot identical() sans et avec l'entree ; colonne Bartels sans NA",
         {
           memes4 <- all(vapply(c("premium_net", "premium_ii6", "reserve1"), function(cas)
             identical(RES_48[[cas]]$bootstrap, RES_48$premium$bootstrap), logical(1)))
           d_int <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
           f_int <- usp_ajuster(d_int$xt, d_int$yt)
           memes4 && identical(RES_48$premium$bootstrap$p_mc_regime$variante, "V1") &&
             invariance_48(boot_substitue_48(fit_p, CAT_SANS_48), RES_48$premium$bootstrap) &&
             invariance_48(boot_substitue_48(f_int, CAT_SANS_48), RES_48$premium_interieur$bootstrap)
         })
verifier("C4 cas negatifs executes (B = 99) : une entree qui leve une erreur sur la 3e replication, ou qui tire runif(1), fait echouer l'invariance ; temoin positif a B = 99",
         {
           b_sans <- boot_substitue_48(fit_p, CAT_SANS_48, B = 99)
           b_avec <- boot_substitue_48(fit_p, USP_CATALOGUE_MC, B = 99)
           cpt <- new.env(); cpt$n <- 0L
           cat_err <- c(CAT_SANS_48, list(Bartels = .mc_entree(function(e) {
             cpt$n <- cpt$n + 1L                      # 1 : observe ; 2, 3, 4 : replications
             if (cpt$n == 4L) stop("replication designee")
             stat_bartels(e$z)
           }, "deux")))
           cat_alea <- c(CAT_SANS_48, list(Bartels = .mc_entree(function(e) {
             stats::runif(1); stat_bartels(e$z) }, "deux")))
           b_err <- boot_substitue_48(fit_p, cat_err, B = 99)
           b_alea <- boot_substitue_48(fit_p, cat_alea, B = 99)
           invariance_48(b_sans, b_avec) && cpt$n > 4L &&
             !invariance_48(b_sans, b_err) && !invariance_48(b_sans, b_alea) &&
             !invariance_48(b_sans, b_sans) && !invariance_48(list(), b_avec)
         })

## --- Critere 7 : familles ------------------------------------------------------------
# Membres lus par engine_p_famille() sur les lignes hors lecture conjointe.
membres_48 <- function(res) {
  tt <- Filter(function(t) !identical(t$fonction, "engine_p_famille"), res$tests)
  f <- engine_p_famille(tt, res$bootstrap, USP_CATALOGUE_MC)
  stats::setNames(lapply(f, `[[`, "membres"), vapply(f, function(x) substr(x$args$fam, 1L, 2L), ""))
}
p_fam_48 <- function(res, pref) {
  l <- Filter(function(t) identical(t$fonction, "engine_p_famille") && startsWith(t$famille, pref), res$tests)
  if (length(l) != 1L) stop("ligne de famille introuvable : ", pref)
  l[[1]]$p_mc
}
verifier("C7 famille E. (#659) : Bartels hors des membres (premium : DW, LB2, Runs ; premium_interieur : + DWr, Runsr) et de la p globale (17 et 22 membres) ; B., D., F. sans Bartels",
         {
           mp <- membres_48(RES_48$premium); mi <- membres_48(RES_48$premium_interieur)
           all(c("B.", "D.", "E.", "F.", "LC") %in% names(mp)) &&
             all(c("B.", "D.", "E.", "F.", "LC") %in% names(mi)) &&
             identical(mp[["E."]], c("DW", "LB2", "Runs")) &&
             identical(mi[["E."]], c("DW", "LB2", "Runs", "DWr", "Runsr")) &&
             !"Bartels" %in% unlist(c(mp, mi)) &&
             identical(length(mp[["LC"]]), 17L) && identical(length(mi[["LC"]]), 22L)
         })
# Quotients d'entiers sur 1000 (B effectif de 999), memes membres et memes
# replications qu'avant #48 : valeurs des references d'avant #48, exigees
# par identical() (un ecart de 1/1000 est une regression ; specification de
# #659, A.5).
verifier("C7 p de famille E. et p globale LC revenues aux valeurs d'avant #48, identical() : 0,316 / 0,131 (quatre cas a delta = 1), 0,423 / 0,650 (premium_interieur)",
         all(vapply(c("premium", "premium_net", "premium_ii6", "reserve1"), function(cas)
           identical(p_fam_48(RES_48[[cas]], "E."), 316 / 1000) &&
             identical(p_fam_48(RES_48[[cas]], "LC"), 131 / 1000), logical(1))) &&
           identical(p_fam_48(RES_48$premium_interieur, "E."), 423 / 1000) &&
           identical(p_fam_48(RES_48$premium_interieur, "LC"), 650 / 1000))
# Cas negatif execute : le type "test" (et le sens que porte tout test)
# remis a la ligne de Bartels la fait rentrer dans E. et LC, et les p de #48
# reviennent : c'est bien le type pose par usp_tests() qui l'en retire.
verifier("C7 cas negatif execute : type \"test\" remis a la ligne de Bartels de premium : quatre membres dans E. et p = 0,350, dix-huit dans LC et p = 0,136",
         {
           r <- RES_48$premium
           i <- match(NOM_48, vapply(r$tests, `[[`, "", "test"))
           r$tests[[i]]$type <- "test"; r$tests[[i]]$sens <- "ne pas rejeter"
           tt <- Filter(function(t) !identical(t$fonction, "engine_p_famille"), r$tests)
           f <- engine_p_famille(tt, r$bootstrap, USP_CATALOGUE_MC)
           names(f) <- vapply(f, function(x) substr(x$args$fam, 1L, 2L), "")
           !is.na(i) && identical(f[["E."]]$membres, c("DW", "LB2", "Runs", "Bartels")) &&
             identical(f[["E."]]$args$p_mc_ext, 350 / 1000) &&
             identical(length(f[["LC"]]$membres), 18L) && "Bartels" %in% f[["LC"]]$membres &&
             identical(f[["LC"]]$args$p_mc_ext, 136 / 1000)
         })
# Hors des references : a T = 7 et delta estime a 1, les suites sont
# inoperantes, DWr et Runsr des diagnostics (regle R15), et la ligne
# Ljung-Box (retard 2) n'est posee qu'a T >= 8 : Durbin-Watson reste seul
# membre de E., dont la ligne n'est donc pas posee (Q-D1-Fk-2 (a)).
verifier("C7 T = 7, delta estime a 1 (B = 99, #659) : seul Durbin-Watson est membre de E., aucune ligne de famille E. ; ligne globale presente, DW compris",
         {
           r <- run_engine(xt = d_p$xt[1:7], yt = d_p$yt[1:7], methode = "premium", segment = 1, annexe = "II",
                           nature_donnees = "brutes", B = 99, date_reference = DATE_REFERENCE_TESTS)
           fam <- Filter(function(t) identical(t$fonction, "engine_p_famille"), r$tests)
           pf <- substr(vapply(fam, `[[`, "", "famille"), 1L, 2L)
           memb_e <- Filter(function(t) startsWith(t$famille, FAM_E_48) && identical(t$type, "test") &&
                              identical(t$sens, "ne pas rejeter") && !is.na(t$mc_nom) && is.finite(t$p_mc),
                            r$tests)
           isTRUE(r$ok) && identical(r$ajustement$delta, 1) && diagnostic_659(ligne_48(r)) &&
             identical(vapply(memb_e, `[[`, "", "mc_nom"), "DW") &&
             identical(pf, c("B.", "D.", "F.", "LC")) && is.finite(fam[[4]]$p_mc) &&
             "DW" %in% membres_48(r)[["LC"]]
         })
# sigma_USP et entree du catalogue (#659, A.4) : run_engine() complet, l'entree
# Bartels otee du catalogue lu par usp_bootstrap() et par la lecture
# conjointe. add() refusant une ligne sans son entree, usp_tests() est
# execute sur le bootstrap complet, catalogue complet retabli le temps de
# l'appel ; tout le reste (parametre final, IC, bootstrap) vient du
# catalogue reduit. Garde : l'objet bootstrap obtenu n'a pas la colonne.
verifier("C4 premium (#659) : parametre final (sigma_USP) et sigma_boot identical() avec et sans l'entree Bartels du catalogue ; cas negatif : un sigma_USP altere est detecte",
         {
           cat0 <- get("USP_CATALOGUE_MC", envir = MOTEUR_48)
           tests0 <- get("usp_tests", envir = MOTEUR_48)
           vu <- new.env()
           r <- local({
             on.exit({ assign("USP_CATALOGUE_MC", cat0, envir = MOTEUR_48)
                       assign("usp_tests", tests0, envir = MOTEUR_48) })
             assign("USP_CATALOGUE_MC", CAT_SANS_48, envir = MOTEUR_48)
             assign("usp_tests", function(fit, boot, ...) {
               vu$colonnes <- colnames(boot$stats_boot)
               assign("USP_CATALOGUE_MC", cat0, envir = MOTEUR_48)
               on.exit(assign("USP_CATALOGUE_MC", CAT_SANS_48, envir = MOTEUR_48))
               tests0(fit, RES_48$premium$bootstrap, ...)
             }, envir = MOTEUR_48)
             run_engine(xt = d_p$xt, yt = d_p$yt, methode = "premium", segment = 1, annexe = "II",
                        nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
           })
           p0 <- RES_48$premium$parametre_final
           p_alt <- p0; p_alt$sigma_usp <- p0$sigma_usp + 1e-12
           isTRUE(r$ok) && identical(vu$colonnes, names(CAT_SANS_48)) &&
             !"Bartels" %in% colnames(r$bootstrap$stats_boot) &&
             is.finite(r$parametre_final$sigma_usp) && identical(r$parametre_final, p0) &&
             identical(r$bootstrap$sigma_boot, RES_48$premium$bootstrap$sigma_boot) &&
             !identical(r$parametre_final, p_alt) &&
             identical(get("USP_CATALOGUE_MC", envir = MOTEUR_48), cat0) &&
             identical(get("usp_tests", envir = MOTEUR_48), tests0)
         })

## --- Critere 8 : lignes existantes contre les references versionnees ----------------
# Comparaison par cle (famille, test) par comparer_objets() (tests/outils_tests.R,
# seul comparateur, 1e-6 par valeur : les references sont produites par la
# CI ; l'egalite au bit pres sur une meme machine est controlee hors batterie).
# Lignes de lecture conjointe E. et LC exclues ; ligne Bartels absente de la
# reference avant regeneration, comparee apres.
# outils_tests.R dans un environnement dedie (comme test_anti_bruit.R) : le
# moteur qu'il charge n'atteint pas l'environnement global.
.dossier_48 <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
outils_env_48 <- new.env(parent = globalenv())
sys.source(file.path(.dossier_48, "..", "outils_tests.R"), envir = outils_env_48)
comparer_48 <- outils_env_48$comparer_objets
# Verdict de comparer_objets() (champ conforme, logique de longueur 1 ; un
# champ absent ou mal forme est une erreur, jamais un FALSE ou un TRUE muet).
conforme_48 <- function(a, b) {
  r <- comparer_48(a, b)
  if (!is.list(r) || !is.logical(r$conforme) || length(r$conforme) != 1L || is.na(r$conforme))
    stop("comparer_objets() : champ conforme absent ou mal forme")
  r$conforme
}
cle_48 <- function(t) paste(t$famille, t$test, sep = " || ")
conjointe_e_lc_48 <- function(t) identical(t$fonction, "engine_p_famille") &&
  (startsWith(t$famille, "E.") || startsWith(t$famille, "LC"))
lignes_ok_48 <- function(res, ref) {
  kr <- vapply(ref$tests, cle_48, ""); kn <- vapply(res$tests, cle_48, "")
  if (!length(kr) || !length(kn) || anyDuplicated(kr) || anyDuplicated(kn)) return(FALSE)
  nouvelles <- setdiff(kn, kr)
  if (!all(kr %in% kn) || !all(grepl(NOM_48, nouvelles, fixed = TRUE)) || length(nouvelles) > 1L) return(FALSE)
  communes <- Filter(function(k) !conjointe_e_lc_48(ref$tests[[match(k, kr)]]), kr)
  length(communes) > 0L &&
    all(vapply(communes, function(k)
      isTRUE(conforme_48(ref$tests[[match(k, kr)]], res$tests[[match(k, kn)]])), logical(1)))
}
verifier("C8 cinq cas lognormaux : lignes existantes = reference (comparer_objets(), par cle) hors lecture conjointe E. et LC ; seule ligne nouvelle : Bartels ; sigma_USP = reference",
         all(vapply(names(CAS_LN_48), function(cas) {
           f <- file.path(RACINE, "tests", "reference", paste0(cas, ".rds"))
           ref <- readRDS(f)
           file.exists(f) && lignes_ok_48(RES_48[[cas]], ref) &&
             conforme_48(ref$parametre_final, RES_48[[cas]]$parametre_final)
         }, logical(1))))
verifier("C8 cas negatif execute : une ligne existante alteree (p_mc de la ligne DW) fait echouer la comparaison par cle",
         {
           ref <- readRDS(file.path(RACINE, "tests", "reference", "premium.rds"))
           r <- RES_48$premium
           i <- match("Autocorrelation d'ordre 1 (Durbin-Watson)", vapply(r$tests, `[[`, "", "test"))
           r$tests[[i]]$p_mc <- r$tests[[i]]$p_mc + 0.01
           r2 <- RES_48$premium; r2$tests[[i]]$detail <- paste(r2$tests[[i]]$detail, "x")
           !is.na(i) && lignes_ok_48(RES_48$premium, ref) && !lignes_ok_48(r, ref) && !lignes_ok_48(r2, ref) &&
             conforme_48(ref$parametre_final, RES_48$premium$parametre_final) &&
             !conforme_48(ref$parametre_final, lapply(RES_48$premium$parametre_final,
                                                     function(v) if (is.numeric(v)) v * 1.01 else v))
         })

## --- Ex aequo dans z : chemin de la ligne -------------------------------------------
# Deux ratios exactement egaux (0,75), delta estime a 1 : z_1 = z_5 apres
# aplatissement. Ni p exacte ni p_min ; motif porte par effectifs, joint par
# usp_tests() en fin de detail (diagnostic : add() ne le restitue pas, #659).
verifier("Ex aequo dans z (B = 99) : p exacte et p_min NA, p Monte-Carlo calculee et non retenue, motif \"ex aequo dans z\" une seule fois, en fin de detail, avec point final",
         {
           x <- c(1000, 700, 820, 950, 2000, 1200, 1500, 1800)
           y <- x * c(0.75, 0.70, 0.85, 0.65, 0.75, 0.90, 0.62, 0.95)
           f <- usp_ajuster(x, y)
           l <- Filter(function(t) identical(t$test, NOM_48),
                       usp_tests(f, usp_bootstrap(f, B = B_MIN_USAGE), methode = "premium"))
           engine_ex_aequo(f$z) && length(l) == 1L && is.na(l[[1]]$p_exacte) && is.na(l[[1]]$p_min) &&
             is.finite(l[[1]]$p_mc) && identical(l[[1]]$type, "diagnostic") && is.na(l[[1]]$p_retenue) &&
             endsWith(l[[1]]$detail, paste0(FIN_DECISION_659,
               " T = 8, ex aequo dans z : loi conditionnelle non tabulee, p_min et p exacte non attribuees.")) &&
             lengths(regmatches(l[[1]]$detail, gregexpr("ex aequo dans z", l[[1]]$detail, fixed = TRUE))) == 1L
         })

## --- Statistique non definie : ligne non applicable (#659) ------------------------
# type_diag() laisse le type "test" quand la statistique observee n'est pas
# finie (priorite des motifs non applicables) et add() rend la ligne non
# applicable. Bootstrap factice : p Monte-Carlo a 0,5, RVN observe NA au motif
# MOTIF_MC_OBS_NON_FINIE. Deux objets sans p exacte : z tous ex aequo (seul
# cas ou stat_bartels() rend NA sur un z fini), et pi_t variable (regle R7).
# Temoin : le meme bootstrap sans motif rend le diagnostic par decision.
verifier("Statistique non definie (#659, bootstrap factice, MOTIF_MC_OBS_NON_FINIE) : ligne non applicable, loi, sens, p et p_min_mc NA, sans la phrase du diagnostic par decision ; temoin : diagnostic quand elle est definie",
         {
           factice <- function(f, motif) {
             s <- .stats_bootstrapables(f$x, f$y, f$z, f$pi)
             if (motif) s[["Bartels"]] <- NA_real_
             nm <- names(s)
             b <- list(stats_obs = as.list(s), p_mc = stats::setNames(rep(0.5, length(s)), nm),
                       err_mc = stats::setNames(rep(0.01, length(s)), nm),
                       motif_mc = stats::setNames(rep(NA_character_, length(s)), nm))
             if (motif) {
               b$p_mc[["Bartels"]] <- NA_real_; b$err_mc[["Bartels"]] <- NA_real_
               b$motif_mc[["Bartels"]] <- MOTIF_MC_OBS_NON_FINIE
             }
             l <- Filter(function(t) identical(t$test, NOM_48), usp_tests(f, b, methode = "premium"))
             if (length(l) != 1L) stop("ligne de Bartels introuvable ou multiple")
             l[[1]]
           }
           d_i <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
           f_i <- usp_ajuster(d_i$xt, d_i$yt)
           f_c <- fit_p; f_c$z <- rep(0.5, 8)
           non_applicable <- function(l)
             identical(l$type, "non applicable") && identical(l$verdict, "INFO") &&
               identical(l$loi, NA_character_) && identical(l$sens, NA_character_) &&
               is.na(l$stat) && is.na(l$p_exacte) && is.na(l$p_mc) && is.na(l$p_retenue) &&
               is.na(l$nature_p) && is.na(l$p_min_mc) && isFALSE(l$inoperant) &&
               startsWith(l$detail, paste0(MOTIF_MC_OBS_NON_FINIE, " : test non applicable.")) &&
               !grepl("Diagnostic par decision", l$detail, fixed = TRUE)
           is.na(stat_bartels(f_c$z)) && non_applicable(suppressWarnings(factice(f_c, TRUE))) &&
             !isTRUE(usp_regime(f_i$delta, f_i$x)$pi_constant) && non_applicable(factice(f_i, TRUE)) &&
             diagnostic_659(factice(f_i, FALSE)) && diagnostic_659(factice(fit_p, FALSE))
         })

## --- T > T_MAX_ENUM_PERMUTATION : mention M21b ------------------------------------
# Avis d'actuary sur Q2 (etape 4 de S10) : a T > T_MAX_ENUM_PERMUTATION, la p
# exacte n'est pas attribuee et la mention MENTION_BARTELS_HORS_ENUMERATION
# est posee en tete du texte propre (apres la mention de la regle R7), sans
# condition de regime ni d'ex aequo ; absente a T = 8.
verifier("M21b a T = 10 (B = 99) : mention en tete du texte propre, p exacte et p_min_mc NA ; absente des cinq cas lognormaux a T = 8",
         {
           x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22, 140.1, 138.6)
           y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37, 99.3, 104.8)
           f <- usp_ajuster(x, y)
           l <- Filter(function(t) identical(t$test, NOM_48),
                       usp_tests(f, usp_bootstrap(f, B = B_MIN_USAGE), methode = "premium"))
           d8 <- vapply(RES_48, function(r) Filter(function(t) identical(t$test, NOM_48),
                                                   r$tests)[[1]]$detail, "")
           T_MAX_ENUM_PERMUTATION == 9L && length(l) == 1L && is.na(l[[1]]$p_exacte) &&
             is.na(l[[1]]$p_min_mc) && "M21b" %in% mentions_presentes(l[[1]]$detail) &&
             startsWith(texte_propre(l[[1]]$detail), "Compare les rangs") &&
             grepl(paste0(rx_fixe(MENTION_BARTELS_HORS_ENUMERATION), " Compare les rangs"),
                   l[[1]]$detail, perl = TRUE) &&
             length(d8) == 5L && !any(grepl(MENTIONS$M21b, d8, perl = TRUE))
         })

## --- Champ loi : qualifie par les conditions du calcul exact ----------------------
# Revue finale de S10 (regle 10) : a pi_t constant, le champ loi de la ligne
# ne qualifie la loi d'exacte que sous les conditions de son calcul
# (T <= T_MAX_ENUM_PERMUTATION, sans ex aequo dans z), comme les lignes
# Spearman ; hors de ces conditions, p_exacte vaut NA et le libelle ne doit
# pas dire une loi exacte sans condition. Cas a pi_t constant : delta estime
# a 1 (ex aequo, jeu ci-dessus) et volumes constants a T = 10. Cas negatif :
# l'ancien libelle, sans condition, pose sur ces lignes, fait echouer le
# controle de coherence.
LOI_CST_48 <- "loi de permutation EXACTE de RVN sur les T! ordres (T <= 9, sans ex aequo)"
LOI_ANCIENNE_48 <- "loi de permutation EXACTE de RVN (enumeration des T! ordres)"
# Coherent : un libelle qui dit la loi exacte sans la condition "(T <= 9, sans
# ex aequo" n'est admis que si la p exacte est attribuee.
loi_coherente_48 <- function(l)
  !grepl("EXACTE", l$loi, fixed = TRUE) ||
    grepl("(T <= 9, sans ex aequo", l$loi, fixed = TRUE) || is.finite(l$p_exacte)
verifier("Champ loi a pi_t constant : libelle qualifie (T <= 9, sans ex aequo) a T = 8 (p exacte attribuee), a T = 10 et avec ex aequo (p exacte NA) ; cas negatif : l'ancien libelle sans condition est incoherent a T = 10 et avec ex aequo, coherent a T = 8",
         {
           ligne_tests <- function(x, y) {
             f <- usp_ajuster(x, y)
             list(f = f, l = Filter(function(t) identical(t$test, NOM_48),
                                    usp_tests(f, usp_bootstrap(f, B = B_MIN_USAGE),
                                              methode = "premium"))[[1]])
           }
           xa <- c(1000, 700, 820, 950, 2000, 1200, 1500, 1800)
           ea <- ligne_tests(xa, xa * c(0.75, 0.70, 0.85, 0.65, 0.75, 0.90, 0.62, 0.95))
           x10 <- rep(100, 10)
           t10 <- ligne_tests(x10, x10 * c(0.68, 0.77, 0.81, 0.93, 0.85, 0.66, 0.74, 1.05, 0.71, 0.79))
           l8 <- ligne_48(RES_48$premium)
           anc <- function(l) { l$loi <- LOI_ANCIENNE_48; l }
           T_MAX_ENUM_PERMUTATION == 9L &&
             isTRUE(usp_regime(ea$f$delta, ea$f$x)$pi_constant) && engine_ex_aequo(ea$f$z) &&
             isTRUE(usp_regime(t10$f$delta, t10$f$x)$pi_constant) && !engine_ex_aequo(t10$f$z) &&
             length(t10$f$z) == 10L &&
             identical(ea$l$loi, LOI_CST_48) && is.na(ea$l$p_exacte) &&
             identical(t10$l$loi, LOI_CST_48) && is.na(t10$l$p_exacte) &&
             identical(l8$loi, LOI_CST_48) && is.finite(l8$p_exacte) &&
             loi_coherente_48(ea$l) && loi_coherente_48(t10$l) && loi_coherente_48(l8) &&
             !loi_coherente_48(anc(ea$l)) && !loi_coherente_48(anc(t10$l)) &&
             loi_coherente_48(anc(l8))
         })
verifier("Champ loi a pi_t variable (premium_interieur) : libelle de la regle R7 avec la condition (T <= 9, sans ex aequo), sans le mot EXACTE",
         {
           l <- ligne_48(RES_48$premium_interieur)
           identical(l$loi, paste0("loi de permutation de RVN (T <= 9, sans ex aequo), ",
                                   "exacte a pi_t constant seulement (regle R7)")) &&
             !grepl("EXACTE", l$loi, fixed = TRUE) && is.na(l$p_exacte)
         })

fin_fichier()
