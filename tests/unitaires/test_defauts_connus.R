###############################################################################
#  tests/unitaires/test_defauts_connus.R  --  DEFAUTS OUVERTS (ISSUE #4)
#
#  Un defaut ouvert est documente par un test "echec attendu" : le test
#  decrit le comportement CORRECT et echoue tant que le defaut subsiste. Quand
#  une issue est resolue, le test passe, est signale "succes inattendu" et fait
#  echouer la batterie : il faut alors le transformer en test ordinaire. Ce
#  fichier en porte un : le profil en gamma (#735, CV-33), a la fin. Les
#  autres tests sont ordinaires ; chaque section nomme son issue.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_defauts_connus.R")

x <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
fit <- usp_ajuster(x, y)                       # delta = 1 (au bord)
s_obs <- .stats_bootstrapables(fit$x, fit$y, fit$z, fit$pi)
# Objet bootstrap fictif (aucune simulation) : toutes les p Monte-Carlo a 0,5.
boot_fictif <- function(sans = character(0)) {
  p <- stats::setNames(rep(0.5, length(s_obs)), names(s_obs))
  p <- p[setdiff(names(p), sans)]
  list(stats_obs = as.list(s_obs), p_mc = p, err_mc = p * 0 + 0.01)
}
mc_noms <- function(f) {
  txt <- paste(deparse(f), collapse = " ")
  unique(gsub("mc_nom = |\"", "", regmatches(txt, gregexpr("mc_nom = \"[^\"]+\"", txt))[[1]]))
}
noms_ln <- mc_noms(usp_tests); noms_mw <- mc_noms(mw_tests)
tri_mw <- local({
  d <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(d[, setdiff(names(d), "i")]); storage.mode(m) <- "double"; unname(m)
})
s_mw <- .mw_stats(mw_ajuster(tri_mw))

## --- Issue #4, piste 1 : noms Monte-Carlo -------------------------------------
verifier("Lognormal : chaque mc_nom de usp_tests() est une statistique simulee",
         if (all(noms_ln %in% names(s_obs))) TRUE
         else paste("inconnus :", paste(setdiff(noms_ln, names(s_obs)), collapse = ", ")))
verifier("Merz-Wuthrich : chaque mc_nom de mw_tests() est une statistique simulee",
         if (all(noms_mw %in% names(s_mw))) TRUE
         else paste("inconnus :", paste(setdiff(noms_mw, names(s_mw)), collapse = ", ")))
verifier("usp_tests() sur un bootstrap complet : hierarchie exacte > Monte-Carlo > asymptotique",
         {
           tt <- usp_tests(fit, boot_fictif(), methode = "premium")
           ok <- TRUE
           # Lignes de type "test" seulement : toute autre ligne n'a aucune p
           # retenue (ADR 0001, M7), y compris un test inoperant (p_min >=
           # alpha) restitue en diagnostic (avant D1-Fb, #218, #230, aussi
           # une pente non identifiable, regle R4 retiree depuis).
           for (l in Filter(function(l) l$type == "test", tt)) {
             attendu <- if (is.finite(l$p_exacte)) l$p_exacte
                        else if (is.finite(l$p_mc)) l$p_mc else l$p_asymptotique
             ok <- ok && (identical(is.na(attendu), is.na(l$p_retenue)) &&
                          (is.na(attendu) || attendu == l$p_retenue)) &&
                   (is.na(l$p_retenue) || (l$p_retenue >= 0 && l$p_retenue <= 1))
           }
           # Toute ligne non-test : ni p retenue ni nature (M7, constat 5
           # d'audit de #44).
           for (l in Filter(function(l) l$type != "test", tt))
             ok <- ok && is.na(l$p_retenue) && is.na(l$nature_p)
           ok
         })
# Issue #41 (ADR 0003, point 3) : ancien echec attendu de l'issue #4, devenu
# test ordinaire. add() de engine_registre_tests() refuse une statistique
# Monte-Carlo absente du bootstrap ou inconnue du catalogue, au lieu du repli
# silencieux sur la p-value asymptotique.
verifier("add() refuse un mc_nom absent du bootstrap (erreur explicite)",
         leve_erreur(usp_tests(fit, boot_fictif(sans = "RESET"), methode = "premium")))
verifier("add() refuse un mc_nom inconnu du catalogue (erreur explicite)",
         {
           reg <- engine_registre_tests(boot_fictif(), USP_CATALOGUE_MC, 0.10, "Monte-Carlo")
           leve_erreur(reg$add("F", "t", "r", fonction = "usp_tests", mc_nom = "Inconnue"))
         })
verifier("mw_tests() refuse un mc_nom absent du bootstrap (erreur explicite)",
         {
           p <- stats::setNames(rep(0.5, length(s_mw)), names(s_mw))
           # B et B_effectif (= B) complets, lus par .mw_phrase_b_effectif()
           # (#204), et booleens du retirage, lus par .mw_phrases_retirage()
           # (#257) : le refus teste reste celui d'add() pour Calendrier.
           be <- p * 0 + 999
           p <- p[setdiff(names(p), "Calendrier")]
           e <- tryCatch(mw_tests(mw_ajuster(tri_mw),
                                  list(stats_obs = as.list(s_mw), p_mc = p, err_mc = p * 0 + 0.01,
                                       B = 999, B_effectif = be, cumuls_retires = FALSE,
                                       plafond_cumuls = FALSE)),
                         error = function(e) e)
           inherits(e, "error") &&
             grepl("absente du bootstrap : Calendrier", conditionMessage(e), fixed = TRUE)
         })
verifier("Catalogues Monte-Carlo : les statistiques simulees sont exactement celles du catalogue, dans son ordre",
         identical(names(s_obs), names(USP_CATALOGUE_MC)) &&
           identical(names(s_mw), names(MW_CATALOGUE_MC)))
verifier(".mc_evaluer : une entree de longueur 0 (NULL) ou 2 leve une erreur qui nomme la statistique",
         {
           msg <- function(val) {
             cat_f <- list(A = .mc_entree(function(e) 1, "haut"),
                           Fautive = .mc_entree(function(e) val, "haut"))
             tryCatch({ .mc_evaluer(cat_f, list()); "" }, error = function(err) conditionMessage(err))
           }
           m0 <- msg(NULL); m2 <- msg(c(1, 2))
           grepl("Fautive", m0, fixed = TRUE) && grepl("Fautive", m2, fixed = TRUE) &&
             identical(.mc_evaluer(list(A = .mc_entree(function(e) NA_real_, "bas")), list()),
                       c(A = NA_real_))
         })
verifier("Catalogues Monte-Carlo : sens de rejet dans {haut, bas, deux} pour chaque entree",
         all(vapply(c(USP_CATALOGUE_MC, MW_CATALOGUE_MC),
                    function(e) e$queue %in% c("haut", "bas", "deux"), logical(1))))
verifier("Toute statistique simulee est exploitee par un test (pas d'orpheline)",
         {
           orph <- setdiff(names(s_obs), noms_ln)
           if (length(orph)) paste("orphelines :", paste(orph, collapse = ", ")) else TRUE
         })

## --- Issues #3 et #5 : centrage et variance unitaire restitues en diagnostics -
# La moyenne et la variance des z sont rivees par l'estimation, mais les
# egalites somme(z) = 0 et somme(z^2) = T ne valent que si pi_t est CONSTANT
# (delta = 1 ou volumes constants), non des que delta est au bord : le jeu
# tronque a T = 5 ci-dessous donne delta = 0 avec des pi_t variables.
# ADR 0001 : les deux verifications restent affichees, comme diagnostics.
# Issue #31 : les drapeaux delta_au_bord et pi_constant partagent la tolerance
# unique TOL_DELTA_BORD ; la constance de pi_t n'est plus exigee au bit pres
# (un arret de l'optimiseur a delta = 1 - 1e-7 la romprait d'environ 1e-8)
# mais bornee par tau * etendue(xbar / x_t).
tau <- TOL_DELTA_BORD
fit0 <- usp_ajuster(x[1:5], y[1:5])            # delta = 0, pi_t non constant
verifier("pi_t constant (delta = 1) : moyenne des z nulle et somme des z^2 egale a T",
         isTRUE(fit$delta_au_bord) && 1 - fit$delta <= tau &&
           isTRUE(usp_regime(fit$delta, fit$x)$pi_constant) &&
           diff(range(fit$pi)) / mean(fit$pi) <= tau * diff(range(fit$xbar / fit$x)) &&
           abs(mean(fit$z)) < 1e-12 &&
           isTRUE(proche(sum(fit$z^2), fit$T, rel = 1e-5)))
verifier("delta = 0 avec volumes variables : pi_t NON constant, aucune des deux egalites",
         isTRUE(fit0$delta_au_bord) && fit0$delta <= tau &&
           !isTRUE(usp_regime(fit0$delta, fit0$x)$pi_constant) &&
           diff(range(fit0$pi)) / mean(fit0$pi) > 0.01 &&
           abs(mean(fit0$z)) > 1e-3 && abs(sum(fit0$z^2) - fit0$T) > 1e-3 &&
           abs(sum(sqrt(fit0$pi) * fit0$z)) < 1e-8)
verifier("Centrage et variance unitaire : diagnostics INFO, sans p-value retenue",
         {
           ok <- TRUE
           for (f in list(fit, fit0)) {
             ll <- Filter(function(l) l$test %in% c("Centrage des residus standardises",
                                                    "Variance unitaire des residus standardises"),
                          usp_tests(f, boot_fictif(), methode = "premium"))
             ok <- ok && length(ll) == 2 &&
               all(vapply(ll, function(l)
                 identical(l$type, "diagnostic") && identical(l$verdict, "INFO") &&
                   is.na(l$p_retenue) && is.na(l$nature_p) && is.na(l$p_mc) &&
                   is.na(l$p_exacte) && is.na(l$p_asymptotique) &&
                   is.finite(l$estim) && nzchar(l$detail), logical(1)))
           }
           ok
         })
verifier("Libelle du diagnostic : constance de pi_t, non position de delta au bord",
         {
           txt <- function(f) Filter(function(l) l$test == "Centrage des residus standardises",
                                     usp_tests(f, boot_fictif(), methode = "premium"))[[1]]$detail
           d1 <- txt(fit); d0 <- txt(fit0)
           # Libelles de #514 (specification finale d'actuary, famille E).
           if (!grepl("a pi_t constant, moyenne(z) = 0", d1, fixed = TRUE))
             "delta = 1 : le libelle ne dit pas que pi_t est constant"
           else if (!grepl("pi_t n'etant pas constant", d0, fixed = TRUE))
             paste("delta = 0 : libelle errone ->", d0)
           else TRUE
         })
# Issue #39 : libelles alignes sur CONTEXT.md ("Grandeur rivee par
# l'estimation", "Diagnostic"). Une assertion par point de l'issue.
ligne_test <- function(f, nom)
  Filter(function(l) l$test == nom, usp_tests(f, boot_fictif(), methode = "premium"))[[1]]
verifier("Issue #39 (1) : le detail de la variance nomme la condition en gamma, optimum interieur",
         {
           dd <- vapply(list(fit, fit0), function(f)
             ligne_test(f, "Variance unitaire des residus standardises")$detail, character(1))
           # #514 : a pi_t constant, la convergence en gamma et la borne de son
           # domaine sont nommees ; a pi_t variable (delta = 0), l'absence de
           # valeur de reference (la condition en gamma est dans la fiche).
           ok <- c(grepl("convergence imparfaite en gamma, ou gamma bloque sur une borne", dd[1],
                         fixed = TRUE),
                   grepl("l'ecart de var(z) a T/(T-1) n'a pas de valeur de reference", dd[2],
                         fixed = TRUE)) &
                 !grepl("les conditions du premier ordre donnent", dd, fixed = TRUE)
           if (all(ok)) TRUE else paste("libelle :", paste(dd[!ok], collapse = " | "))
         })
# Audit de #39, m3 : le preambule emploie le terme de CONTEXT.md.
verifier("Issue #39 (m3) : centrage et variance, preambule 'Grandeur rivee par l'estimation'",
         {
           dd <- unlist(lapply(list(fit, fit0), function(f)
             vapply(c("Centrage des residus standardises",
                      "Variance unitaire des residus standardises"),
                    function(n) ligne_test(f, n)$detail, character(1))))
           ok <- startsWith(dd, "Grandeur rivee par l'estimation, aucune p-value retenue :") &
                 !grepl("Grandeur contrainte", dd, fixed = TRUE)
           if (all(ok)) TRUE else paste("libelle :", paste(dd[!ok], collapse = " | "))
         })
verifier("Issue #39 (2) : pi_t non constant, la variance renvoie a la condition en gamma, non a la contrainte ponderee",
         {
           # fit0 : delta = 0 au bord ; fit_int : delta = 1 - 2 tau, interieur
           d_int <- 1 - 2 * tau
           fit_int <- c(usp_noyau(d_int, fit$gamma, x, y),
             list(delta = d_int, gamma = fit$gamma, T = length(x), x = x, y = y,
                  xbar = mean(x), convergence = 0L, part_starts_convergents = 1,
                  delta_au_bord = usp_regime(d_int, x)$delta_au_bord))
           ff <- list(fit0, fit_int)
           dv <- vapply(ff, function(f)
             ligne_test(f, "Variance unitaire des residus standardises")$detail, character(1))
           dc <- vapply(ff, function(f)
             ligne_test(f, "Centrage des residus standardises")$detail, character(1))
           # Libelles de #514 (specification finale d'actuary, famille E).
           if (any(grepl("contrainte", dv, fixed = TRUE)))
             "variance : la contrainte ponderee encore servie"
           else if (!all(grepl("pi_t n'etant pas constant", dv, fixed = TRUE)))
             paste("variance :", paste(dv, collapse = " | "))
           else if (!all(grepl("versions ponderee et non ponderee de la contrainte de centrage",
                               dc, fixed = TRUE)))
             "centrage : la contrainte ponderee n'est plus nommee"
           # Audit m5 : var(z) ne "mesure" aucun ecart de reference.
           else if (!all(grepl("l'ecart de var(z) a T/(T-1) n'a pas de valeur de reference",
                               dv, fixed = TRUE)) ||
                    any(grepl("mesure l'ecart", dv, fixed = TRUE)))
             paste("variance (m5) :", paste(dv, collapse = " | "))
           # Audit m2 : T/(T-1) ne concerne que la variance.
           else if (any(grepl("T/(T-1)", dc, fixed = TRUE)))
             paste("centrage (m2) :", paste(dc, collapse = " | "))
           else TRUE
         })
# Propriete invoquee par le commentaire de contrainte() (issue #39) : la
# condition du premier ordre en gamma s'ecrit
# somme(k_t (z_t^2 - z_t / sqrt(pi_t) - 1)) = 0, k_t = pi_t (1 - exp(-1/pi_t)),
# et ne fixe pas somme(z_t^2) quand pi_t varie. Tolerance 1e-4 : l'ecart
# mesure a l'arret de usp_ajuster() est -3,3e-06 sur fit0.
verifier("Issue #39 : condition en gamma verifiee a delta = 0 (pi_t variable), somme(z_t^2) != T",
         {
           k <- fit0$pi * (1 - exp(-1 / fit0$pi))
           cg <- sum(k * (fit0$z^2 - fit0$z / sqrt(fit0$pi) - 1))
           abs(cg) < 1e-4 && abs(sum(fit0$z^2) - fit0$T) > 1e-3
         })
verifier("Issue #39 (3) : H0 de Breusch-Pagan (Koenker) et de normalite en residus standardises",
         {
           tt <- usp_tests(fit, boot_fictif(), methode = "premium")
           h0 <- vapply(tt, function(l) if (is.na(l$H0)) "" else l$H0, character(1))
           nm <- vapply(tt, function(l) l$test, character(1))
           bp <- h0[nm == "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)"]
           sw <- h0[nm == "Shapiro-Wilk sur residus standardises"]
           if (any(grepl("normalises", h0, fixed = TRUE)))
             paste("H0 en 'normalises' :", paste(nm[grepl("normalises", h0, fixed = TRUE)], collapse = ", "))
           else identical(bp, "c1 = 0 : la variance des residus standardises ne depend pas du volume") &&
             identical(sw, paste("lognormalite (H3) : erreurs epsilon_t du modele reglementaire",
                               "i.i.d. N(0,1), testee sur les residus standardises z"))
         })
# Le verdict force (ALERTE a R2 < 0,5) a ete retire par #24 (ADR 0001,
# amendement du 23/09/2026) : un diagnostic sort INFO, sens NA.
verifier("Issue #39 (4) : R2 de type diagnostic (type et detail), INFO et sens NA (#24)",
         {
           l1 <- ligne_test(fit, "Coefficient de determination R2")
           l0 <- ligne_test(fit0, "Coefficient de determination R2")
           types <- vapply(usp_tests(fit, boot_fictif(), methode = "premium"), function(l) l$type, character(1))
           identical(l1$type, "diagnostic") && identical(l0$type, "diagnostic") &&
             !"indicateur" %in% types &&
             grepl("sans valeur de test", l1$detail, fixed = TRUE) &&
             grepl("sans valeur de test", l0$detail, fixed = TRUE) &&
             !grepl("Indicateur", l1$detail, fixed = TRUE) &&
             identical(l1$verdict, "INFO") && is.na(l1$sens) &&
             identical(l0$verdict, "INFO") && is.na(l0$sens)
         })
# Issue #31, cas de l'issue : delta a 1 - tau/2 avec des volumes variables.
# L'ancien drapeau (etendue des pi_t <= 1e-9 en relatif) classait ce cas
# "au bord mais pi_t n'est PAS constant" et affirmait une valeur "ni nulle ni
# egale a T/(T-1)" ; a delta = 1 - 2 tau, delta n'est plus au bord.
fit_regime <- function(d) {
  c(usp_noyau(d, fit$gamma, x, y),
    list(delta = d, gamma = fit$gamma, T = length(x), x = x, y = y, xbar = mean(x),
         convergence = 0L, part_starts_convergents = 1,
         delta_au_bord = usp_regime(d, x)$delta_au_bord))
}
details_regime <- function(f) {
  tt <- usp_tests(f, boot_fictif(), methode = "premium")
  stats::setNames(vapply(tt, function(l) l$detail, character(1)),
                  vapply(tt, function(l) l$test, character(1)))
}
verifier("Libelles a delta = 1 - tau/2 (issue #31) : pi_t constant, controle sur ratios sans objet",
         {
           f <- fit_regime(1 - tau / 2)
           dd <- details_regime(f)
           diag <- dd[c("Centrage des residus standardises",
                        "Variance unitaire des residus standardises")]
           if (!isTRUE(f$delta_au_bord)) "delta_au_bord FALSE a 1 - tau/2"
           else if (!all(grepl("TOL_DELTA_BORD pres", diag, fixed = TRUE)))
             paste("libelle diagnostic :", paste(diag, collapse = " | "))
           else if (any(grepl("ni nulle ni egale a T/(T-1)", dd, fixed = TRUE)))
             "libelle 'ni nulle ni egale a T/(T-1)' encore servi"
           else if (!any(grepl("CONTROLE SANS OBJET", dd, fixed = TRUE)))
             "note_r absente"
           else TRUE
         })
verifier("Libelles a delta = 1 - 2 tau (issue #31) : delta interieur, pi_t non constant",
         {
           f <- fit_regime(1 - 2 * tau)
           dd <- details_regime(f)
           diag <- dd[c("Centrage des residus standardises",
                        "Variance unitaire des residus standardises")]
           if (isTRUE(f$delta_au_bord)) "delta_au_bord TRUE a 1 - 2 tau"
           else if (!all(grepl("pi_t n'etant pas constant", diag, fixed = TRUE)))
             paste("libelle diagnostic :", paste(diag, collapse = " | "))
           else if (any(grepl("CONTROLE SANS OBJET", dd, fixed = TRUE)))
             "note_r servie alors que pi_t varie"
           else TRUE
         })
# Revue de la PR #57 (issue #31) : dans la bande de tolerance de
# usp_regime() (pi_t constant a TOL_DELTA_BORD pres mais non exactement),
# moyenne(z) = 0 n'est plus une identite a la precision machine (mesure :
# 1,8e-9 a delta = 1 - 5e-7 contre -2,0e-16 a delta = 1), ni somme(z^2) = T
# un effet de la seule tolerance d'arret. Le libelle ne doit plus affirmer
# l'IDENTITE ni le "bruit d'arrondi" ; a delta = 1 exactement, il reste
# celui des references de non-regression, au caractere pres.
verifier("Revue PR #57 (issue #31) : delta = 1 - tau/2, centrage et variance nomment la tolerance, plus d'IDENTITE",
         {
           f <- fit_regime(1 - tau / 2)
           dd <- details_regime(f)
           dc <- dd[["Centrage des residus standardises"]]
           dv <- dd[["Variance unitaire des residus standardises"]]
           if (!(abs(mean(f$z)) > 1e-12)) paste("moyenne(z) =", mean(f$z), ": cas non discriminant")
           else if (isTRUE(usp_regime(f$delta, f$x)$pi_constant_exact))
             "pi_constant_exact TRUE a 1 - tau/2"
           # Libelles de #514 (specification d'actuary, U23 et U24).
           else if (grepl("identite", dc, fixed = TRUE) || grepl("bruit d'arrondi", dc, fixed = TRUE))
             paste("centrage :", dc)
           else if (!grepl("a pi_t constant a TOL_DELTA_BORD pres seulement", dc, fixed = TRUE) ||
                    !grepl("sans information sur la convergence", dc, fixed = TRUE))
             paste("centrage, tolerance non nommee :", dc)
           # Constat C1 d'actuary (fin de branche K1) : ordre (1 - delta), ou
           # de l'etendue relative des volumes.
           else if (!grepl("a pi_t constant a TOL_DELTA_BORD pres seulement", dv, fixed = TRUE) ||
                    !grepl("a un ecart d'ordre (1 - delta), ou de l'etendue relative des volumes, pres",
                           dv, fixed = TRUE))
             paste("variance :", dv)
           else TRUE
         })
verifier("Revue PR #57 (issue #31) : volumes d'etendue relative tau/2 (delta = 0,37), tolerance nommee",
         {
           alt <- c(0.3, -1, 0.8, -0.2, 1, -0.6, 0.1, -0.4)
           xv <- 100 * (1 + alt * tau / 4)
           rg <- usp_regime(0.37, xv)
           f <- c(usp_noyau(0.37, fit$gamma, xv, y),
                  list(delta = 0.37, gamma = fit$gamma, T = length(xv), x = xv, y = y,
                       xbar = mean(xv), convergence = 0L,
                       part_starts_convergents = 1, delta_au_bord = rg$delta_au_bord))
           dc <- details_regime(f)[["Centrage des residus standardises"]]
           if (!isTRUE(rg$pi_constant) || isTRUE(rg$pi_constant_exact))
             "regime : pi_constant TRUE et pi_constant_exact FALSE attendus"
           # #514 : l'ecart a la constance n'est plus chiffre dans le detail
           # du centrage (regime nomme, valeur de l'etendue dans la position de
           # delta).
           else !grepl("identite", dc, fixed = TRUE) &&
             grepl("a pi_t constant a TOL_DELTA_BORD pres seulement", dc, fixed = TRUE)
         })
verifier("Revue PR #57 (issue #31) : delta = 1 exactement, centrage et variance identiques aux references",
         {
           ref <- readRDS(file.path(RACINE, "tests", "reference", "premium.rds"))
           rt <- stats::setNames(vapply(ref$tests, function(l) l$detail, character(1)),
                                 vapply(ref$tests, function(l) l$test, character(1)))
           nn <- c("Centrage des residus standardises", "Variance unitaire des residus standardises")
           dd <- details_regime(fit)
           isTRUE(usp_regime(fit$delta, fit$x)$pi_constant_exact) && fit$delta == 1 &&
             identical(unname(dd[nn]), unname(rt[nn])) &&
             grepl("moyenne(z) = 0 par construction", dd[[nn[1]]], fixed = TRUE)
         })
verifier("MeanZ, VarZ, LB2r et BP2r ne sont plus simulees",
         {
           restantes <- intersect(c("MeanZ", "VarZ", "LB2r", "BP2r"), names(s_obs))
           if (length(restantes))
             paste("encore simulees :", paste(restantes, collapse = ", ")) else TRUE
         })

## --- Issue #24 : toute ligne non-test sort INFO, sens NA (ADR 0001, M7) ------
# Amendement du 23/09/2026 de l'ADR 0001 : seule une ligne de type "test"
# porte un verdict (type "procedure de decision" retire, #357) ; toute autre
# ligne sort INFO, sens NA, et son seuil conventionnel n'est plus qu'un repere nomme
# dans le detail. Invariant symetrique de celui de test_merz_wuthrich.R,
# verifie sur une batterie sans jackknife ni IC (usp_tests + bootstrap
# fictif) et sur un run_engine() complet (B = 99), qui les contient.
res_ln_ii1 <- run_engine(xt = x, yt = y, methode = "premium", segment = 1,
                         annexe = "II", B = 99, nature_donnees = "brutes",
                         date_reference = DATE_REFERENCE_TESTS)
res_ln_ii6 <- run_engine(xt = x, yt = y, methode = "premium", segment = 6,
                         annexe = "II", B = 99, nature_donnees = "brutes",
                         date_reference = DATE_REFERENCE_TESTS)
tab_ln <- engine_table_tests(res_ln_ii1)
lignes_df <- function(L) data.frame(
  test = vapply(L, function(l) l$test, character(1)),
  type = vapply(L, function(l) l$type, character(1)),
  verdict = vapply(L, function(l) l$verdict, character(1)),
  sens_du_test = vapply(L, function(l) l$sens, character(1)),
  p_retenue = vapply(L, function(l) l$p_retenue, numeric(1)),
  nature_p = vapply(L, function(l) l$nature_p, character(1)),
  estimation = vapply(L, function(l) l$estim, numeric(1)),
  commentaire = vapply(L, function(l) l$detail, character(1)),
  stringsAsFactors = FALSE)
tab_fictif <- lignes_df(usp_tests(fit, boot_fictif(), methode = "premium"))
invariant_non_test <- function(tb) {
  k <- tb$type != "test"
  faux <- k & !(tb$verdict == "INFO" & is.na(tb$sens_du_test) &
                  is.na(tb$p_retenue) & is.na(tb$nature_p))
  if (!any(k)) "aucune ligne non-test : invariant non exerce"
  else if (!any(faux)) TRUE
  else paste("ligne non-test hors INFO / sens NA / p_retenue NA / nature_p NA :",
             paste(sprintf("%s -> %s / %s / %s / %s", tb$test[faux], tb$verdict[faux],
                           tb$sens_du_test[faux], tb$p_retenue[faux], tb$nature_p[faux]),
                   collapse = " ; "))
}
verifier("usp_tests : toute ligne type != 'test' sort INFO, sens, p_retenue et nature_p NA (bootstrap fictif)",
         invariant_non_test(tab_fictif))
verifier("usp_tests : toute ligne type != 'test' sort INFO, sens, p_retenue et nature_p NA (run_engine, B = 99)",
         {
           r <- invariant_non_test(tab_ln)
           if (!isTRUE(r)) r
           else all(c("Sensibilite au retrait d'une annee (jackknife)",
                      "Largeur relative de l'IC bootstrap 90%") %in% tab_ln$test)
         })
# Issue #304 (Q-D1-Fh-6, option (a)) : la procedure ESD lognormale est un
# diagnostic par decision, pour tout T (verdict INFO, sens, p_retenue et
# nature_p NA ; k chapeau de test_rosner() en estim ; depuis #514 (Q-3),
# rangs retires du detail, phrase fixe en deux phrases, positions sans effet
# sur le texte). Trois jeux : bootstrap fictif (k chapeau = 0),
# run_engine() complet (B = 99), et jeu contamine (y_3 et y_6 x 2,5 ; delta
# chapeau = 0, k chapeau = 2, rangs 3 et 6, mesure du 20/10/2026). La ligne
# Merz-Wuthrich est de meme un diagnostic par decision depuis #300
# (test_merz_wuthrich.R).
NOM_ESD <- "Valeurs aberrantes multiples (ESD generalise)"
detail_esd_attendu <- function(alpha, positions)
  sprintf(paste("Repere de valeurs aberrantes multiples (ESD de Rosner, alpha = %g, nombre en",
                "estimation), a niveau superieur a alpha a T = 8 en simulation sous i.i.d. normal",
                "(valeurs critiques adequates a partir de n = 25 selon l'auteur). Diagnostic par",
                "decision, sans verdict ni p-value retenue : la ligne \"Valeur aberrante isolee",
                "(Grubbs)\" fait foi."), alpha)
y_esd <- y; y_esd[c(3, 6)] <- y_esd[c(3, 6)] * 2.5
fit_esd <- usp_ajuster(x, y_esd)
s_esd <- .stats_bootstrapables(fit_esd$x, fit_esd$y, fit_esd$z, fit_esd$pi)
boot_esd <- list(stats_obs = as.list(s_esd),
                 p_mc = stats::setNames(rep(0.5, length(s_esd)), names(s_esd)),
                 err_mc = stats::setNames(rep(0.01, length(s_esd)), names(s_esd)))
verifier("ESD lognormal (#304) : diagnostic par decision, INFO, sens / p_retenue / nature_p NA, estim = k chapeau, phrase fixe (k chapeau = 0 et 2)",
         {
           jeux <- list(
             fictif = list(L = usp_tests(fit, boot_fictif(), methode = "premium"), z = fit$z),
             run_engine = list(L = res_ln_ii1$tests,
                               z = usp_ajuster(res_ln_ii1$donnees$xt, res_ln_ii1$donnees$yt)$z),
             contamine = list(L = usp_tests(fit_esd, boot_esd, methode = "premium"), z = fit_esd$z))
           pb <- character(0)
           for (nj in names(jeux)) {
             L <- jeux[[nj]]$L
             e <- Filter(function(l) identical(l$test, NOM_ESD), L)
             if (length(e) != 1L) { pb <- c(pb, paste(nj, ": ligne ESD absente ou dupliquee")); next }
             e <- e[[1]]; ro <- test_rosner(jeux[[nj]]$z, alpha = 0.10)
             if (!(identical(e$type, "diagnostic") && identical(e$verdict, "INFO") &&
                   is.na(e$sens) && is.na(e$p_retenue) && is.na(e$nature_p) &&
                   identical(e$inoperant, FALSE) && identical(e$fonction, "test_rosner") &&
                   identical(e$estim_nom, "nb de valeurs aberrantes") &&
                   identical(as.numeric(e$estim), as.numeric(ro$nb_outliers)) &&
                   identical(e$detail, detail_esd_attendu(0.10, ro$positions))))
               pb <- c(pb, sprintf("%s : type %s, verdict %s, estim %s, detail '%s'", nj, e$type,
                                   e$verdict, format(e$estim), e$detail))
           }
           k_c <- test_rosner(fit_esd$z, alpha = 0.10)
           if (!(identical(k_c$nb_outliers, 2L) || identical(k_c$nb_outliers, 2)) ||
               !identical(sort(k_c$positions), c(3L, 6L)))
             pb <- c(pb, "jeu contamine : k chapeau different de 2 ou rangs differents de 3, 6 (jeu a revoir)")
           if (length(pb)) paste(pb, collapse = " ; ") else TRUE
         })
verifier("ESD lognormal (#304) : diagnostic par decision a toute valeur d'alpha (0.05), phrase avec alpha = 0.05",
         {
           L <- usp_tests(fit_esd, boot_esd, alpha = 0.05, methode = "premium")
           e <- Filter(function(l) identical(l$test, NOM_ESD), L)[[1]]
           ro <- test_rosner(fit_esd$z, alpha = 0.05)
           identical(e$type, "diagnostic") && identical(e$verdict, "INFO") &&
             identical(e$detail, detail_esd_attendu(0.05, ro$positions))
         })
verifier("usp_tests : types en usage dans {test, diagnostic, non applicable} (#357)",
         {
           ty <- unique(c(tab_fictif$type, tab_ln$type))
           hors <- setdiff(ty, c("test", "diagnostic", "non applicable"))
           if (length(hors)) paste("type hors vocabulaire :", paste(hors, collapse = ", ")) else TRUE
         })
verifier("Diagnostics lognormaux : repere nomme dans le detail, jamais 'seuil' (#24)",
         {
           reperes <- c("Coefficient de determination R2" = "R2 < 0.5",
                        "Points influents (distance de Cook)" = "4/T",
                        "Leviers (hat values)" = "2k/T",
                        # Condition du premier ordre et multi-demarrages : sortis
                        # de la table vers res$controles (#22, M11). Jackknife
                        # et IC : libelles concis (#76), reperes 10 % / 20 % et
                        # 50 % / 80 % dans les fiches du .tex seulement ; ils
                        # restent soumis a l'interdiction de 'seuil' ci-dessous.
                        NULL)
           dd <- stats::setNames(tab_ln$commentaire, tab_ln$test)
           pb <- character(0)
           for (nm in names(reperes)) {
             d <- dd[nm]
             if (is.na(d)) { pb <- c(pb, paste(nm, ": ligne absente")); next }
             if (!grepl("repere", d, ignore.case = TRUE)) pb <- c(pb, paste(nm, ": pas de 'repere'"))
             if (!grepl(reperes[[nm]], d, fixed = TRUE))
               pb <- c(pb, sprintf("%s : '%s' absent", nm, reperes[[nm]]))
           }
           d_delta <- dd["Position de delta dans [0,1]"]
           for (nm in c(names(reperes), "Position de delta dans [0,1]",
                        "Sensibilite au retrait d'une annee (jackknife)",
                        "Largeur relative de l'IC bootstrap 90%"))
             if (grepl("seuil", dd[nm], fixed = TRUE)) pb <- c(pb, paste(nm, ": contient 'seuil'"))
           if (!any(vapply(c("AU BORD", "interieur", "VOLUMES CONSTANTS"), grepl, logical(1),
                           x = d_delta, fixed = TRUE)))
             pb <- c(pb, "Position de delta : ni 'AU BORD' ni 'interieur' ni 'VOLUMES CONSTANTS'")
           if (length(pb)) paste(pb, collapse = " ; ") else TRUE
         })
# Invariance a la table de l'annexe : entre les segments 1 et 6 de l'annexe II
# (meme bareme long, sigma_std differents), les ecarts rapportes a la part
# estimee sigma(delta, gamma) ne dependent pas de la table ; ceux rapportes a
# sigma_USP (estim) en dependent par (1-c) sigma_std. Relation exacte,
# recalculee ici depuis res$jackknife, res$bootstrap$sigma_boot et
# res$parametre_final :
#   |d sigma_hat| / sigma_hat = ecart_jackknife * sigma_USP / (c sqrt((T+1)/(T-1)) sigma_hat)
# (et de meme pour la largeur de l'IC, le quantile commutant avec
# l'application affine croissante sigma -> c corr sigma + (1-c) sigma_std).
# Issue #76 : les ecarts sur la part estimee ne sont plus imprimes dans le
# detail (libelles concis) ; la relation est verifiee sur estim seul, et le
# detail ne porte plus aucun pourcentage.
NOM_JK <- "Sensibilite au retrait d'une annee (jackknife)"
NOM_IC <- "Largeur relative de l'IC bootstrap 90%"
# Detail de la ligne de l'IC requalifie par #305 (Q-D2-Fn-4 (A)) : le seul
# pourcentage qu'il porte est le niveau nominal "90 %", libelle fixe.
# Texte de #514 (specification finale d'actuary, G2) : le niveau "a 90 %"
# et les libelles cites ("... 90%") sont les seuls pourcentages.
DETAIL_IC <- paste("Incertitude d'estimation du parametre retenu (percentile a 90 %,",
                   "res$ic_bootstrap, basic log en regard, res$ic_bootstrap_basic_log),",
                   "a couverture inferieure au niveau nominal a T = 8 en simulation. A",
                   "lire avec \"Largeur relative de l'IC bootstrap 90% (delta fixe a",
                   "delta estime)\" et \"Sensibilite au retrait d'une annee",
                   "(jackknife)\".")
# Ligne jackknife (#514, G1) : phrase 1, annee(s) la(es) plus influente(s)
# puis annee(s) non evaluable(s) ; phrase 2, lignes liees.
LIE_JK <- paste(" A lire avec \"Points influents (distance de Cook)\" et \"Largeur relative",
                "de l'IC bootstrap 90%\".")
jk1 <- function(a, sens, ne = "")
  paste0(sprintf("Annee la plus influente sur sigma_USP : %d (sigma_USP %s)", a, sens), ne, ".", LIE_JK)
sans_pct_cites <- function(d) gsub("a 90 %|bootstrap 90%", "", d)
estim_ligne <- function(tb, nom) tb$estimation[tb$test == nom]
verifier("Jackknife et IC : ecart sur sigma_USP (estim) different entre II-1 et II-6, detail sans pourcentage (hors niveau nominal 90 %, #305) ni part estimee (#76)",
         {
           t1 <- tab_ln; t6 <- engine_table_tests(res_ln_ii6)
           d <- c(t1$commentaire[t1$test %in% c(NOM_JK, NOM_IC)], t6$commentaire[t6$test %in% c(NOM_JK, NOM_IC)])
           length(d) == 4L && estim_ligne(t1, NOM_JK) != estim_ligne(t6, NOM_JK) &&
             estim_ligne(t1, NOM_IC) != estim_ligne(t6, NOM_IC) &&
             !any(grepl("%|part estimee", sans_pct_cites(d))) &&
             identical(t1$commentaire[t1$test == NOM_IC], DETAIL_IC) &&
             identical(t6$commentaire[t6$test == NOM_IC], DETAIL_IC)
         })
verifier("Jackknife et IC : part estimee = ecart sur sigma_USP (estim) * sigma_USP / (c corr sigma_hat), a 1e-10 (II-1, II-6)",
         {
           ok <- TRUE
           for (r in list(res_ln_ii1, res_ln_ii6)) {
             tb <- engine_table_tests(r); pf <- r$parametre_final
             T <- length(r$donnees$xt); corr <- sqrt((T + 1) / (T - 1))
             sh <- pf$sigma_estime_brut; cr <- pf$credibilite
             J <- r$jackknife; i <- which.max(abs(J$sigma_usp - pf$sigma_usp))
             jk_est <- (J$sigma[i] - sh) / sh
             e_jk <- tb$estimation[tb$test == NOM_JK]
             ic_est <- unname(diff(stats::quantile(r$bootstrap$sigma_boot, c(.05, .95)))) / sh
             e_ic <- tb$estimation[tb$test == NOM_IC]
             ok <- ok && T == 8L &&
               isTRUE(proche(abs(jk_est), e_jk * pf$sigma_usp / (cr * corr * sh), rel = 1e-10)) &&
               isTRUE(proche(ic_est, e_ic * pf$sigma_usp / (cr * corr * sh), rel = 1e-10))
           }
           ok
         })

# Gardes de add() (revue d'audit du commit #24 ; #357 ; #484) : un verdict
# fourni (argument retire par #484 : refuse par R comme argument inutilise,
# message localise, d'ou la recherche du seul texte de l'argument), ou un
# type hors {test, diagnostic, non applicable} ("procedure de decision"
# compris, retire par #357), sont des erreurs de programmation. Le corps de usp_tests() est modifie ici par texte (deparse)
# pour reinjecter un tel appel, puis reevalue dans l'environnement du moteur.
usp_tests_modifie <- function(avant, apres) {
  txt <- paste(deparse(usp_tests), collapse = "\n")
  if (!grepl(avant, txt, fixed = TRUE)) stop("motif absent du corps de usp_tests : ", avant)
  f <- eval(parse(text = sub(avant, apres, txt, fixed = TRUE)))
  environment(f) <- environment(usp_tests)
  f
}
message_erreur <- function(expr) tryCatch({ expr; "" }, error = function(e) conditionMessage(e))
verifier("add() (usp_tests) refuse un verdict force sur un diagnostic (Leviers, verdict = 'OK' ; argument retire, #484)",
         {
           f <- usp_tests_modifie('type = "diagnostic", estim_nom = "max h_t"',
                                  'type = "diagnostic", verdict = "OK", estim_nom = "max h_t"')
           m <- message_erreur(f(fit, boot_fictif(), methode = "premium"))
           grepl('verdict = "OK"', m, fixed = TRUE)
         })
# Depuis #304 et #300, aucune ligne du moteur n'est de type "procedure de
# decision" ; #357 retire ce type : add() le refuse (deux appels, avec et
# sans detail), comme tout type inconnu ou mal forme (appel direct au
# registre lognormal).
# Un verdict force sur la ligne ESD diagnostic est refuse (argument retire,
# #484 : argument inutilise).
verifier("add() (registre lognormal) refuse le type 'procedure de decision' (deux appels) et tout type inconnu ; usp_tests refuse un verdict force sur l'ESD diagnostic (#357, #304)",
         {
           reg <- engine_registre_tests(boot_fictif(), USP_CATALOGUE_MC, 0.10, "Monte-Carlo")
           appel <- function(...) message_erreur(reg$add("F. Stabilite, ruptures et points aberrants", NOM_ESD,
                                                         "Rosner (1983), Technometrics 25",
                                                         fonction = "test_rosner", ...))
           m_sans <- appel(type = "procedure de decision")
           m_avec <- appel(type = "procedure de decision", detail = "x")
           m_autres <- c(appel(type = "Test"), appel(type = NA_character_),
                         appel(type = c("test", "diagnostic")), appel(type = 1))
           f <- usp_tests_modifie('type = "diagnostic", H0 = "aucune valeur aberrante"',
                                  'type = "diagnostic", verdict = "OK", H0 = "aucune valeur aberrante"')
           m2 <- message_erreur(f(fit, boot_fictif(), methode = "premium"))
           all(grepl("add() : type de ligne inconnu : procedure de decision", c(m_sans, m_avec), fixed = TRUE)) &&
             all(grepl(NOM_ESD, c(m_sans, m_avec, m_autres), fixed = TRUE)) &&
             all(grepl("add() : type de ligne inconnu", m_autres, fixed = TRUE)) &&
             !length(reg$lignes()) &&
             grepl('verdict = "OK"', m2, fixed = TRUE)
         })

# Provenance des lignes (#111, regles A1, A2, A4) : add() exige fonction,
# chaine non vide nommant une fonction de l'environnement du moteur
# (exists(mode = "function", inherits = FALSE) : "cor.test", fonction de
# stats, et "ANNEXE_II", constante du moteur, sont refusees ; ".shapiro_sur",
# fonction interne du moteur, est admise).
verifier("add() (#111) refuse fonction absente, non chaine, vide ou inconnue du moteur ; admet .shapiro_sur",
         {
           reg <- engine_registre_tests(boot_fictif(), USP_CATALOGUE_MC, 0.10, "Monte-Carlo")
           m_abs <- message_erreur(reg$add("F", "t", "r", type = "diagnostic"))
           m_num <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = 1))
           m_vide <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = ""))
           m_na <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = NA_character_))
           m_cor <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = "cor.test"))
           m_cst <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = "ANNEXE_II"))
           m_ok <- message_erreur(reg$add("F", "t", "r", type = "diagnostic", fonction = ".shapiro_sur"))
           l <- reg$lignes()
           grepl("argument fonction absent", m_abs, fixed = TRUE) &&
             grepl("chaine non vide", m_num, fixed = TRUE) &&
             grepl("chaine non vide", m_vide, fixed = TRUE) &&
             grepl("chaine non vide", m_na, fixed = TRUE) &&
             grepl("fonction inconnue du moteur : cor.test", m_cor, fixed = TRUE) &&
             grepl("fonction inconnue du moteur : ANNEXE_II", m_cst, fixed = TRUE) &&
             identical(m_ok, "") && length(l) == 1L &&
             # p_min_mc apres inoperant depuis #125 (D1-10), mc_nom apres
             # p_min_mc depuis #330.
             identical(utils::tail(names(l[[1]]), 5), c("p_min", "fonction", "inoperant", "p_min_mc", "mc_nom")) &&
             identical(l[[1]]$mc_nom, NA_character_) &&
             identical(l[[1]]$fonction, ".shapiro_sur")
         })
# Les cinq cas de tests/outils_tests.R (CAS), a B = 99 pour la duree : la
# liste des lignes et leur fonction ne dependent pas de B (chaine litterale a
# chaque appel d'add()). Chaque ligne porte une fonction non vide, definie
# dans l'environnement du moteur, suivie des champs inoperant (#129, point
# 3), p_min_mc (#125, D1-10) et mc_nom (#330) ; engine_table_tests() l'expose
# en avant-derniere colonne (p_min_mc y suit p_min, mc_nom suit p_min_mc).
verifier("Cinq cas (#111) : chaque ligne porte une fonction du moteur, suivie d'inoperant, de p_min_mc et de mc_nom ; colonne fonction de engine_table_tests()",
         {
           ln <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
           env_moteur <- environment(engine_registre_tests)
           cas <- list(
             premium = run_engine(xt = ln$xt, yt = ln$yt, methode = "premium", segment = 1, annexe = "II",
                                  nature_donnees = "brutes", B = 99, date_reference = DATE_REFERENCE_TESTS),
             reserve1 = run_engine(xt = ln$xt, yt = ln$yt, methode = "reserve1", segment = 1, annexe = "II",
                                   B = 99, date_reference = DATE_REFERENCE_TESTS),
             reserve2 = run_engine(methode = "reserve2", triangle = tri_mw, segment = 1, annexe = "II", B = 99,
                                   date_reference = DATE_REFERENCE_TESTS),
             premium_ii6 = run_engine(xt = ln$xt, yt = ln$yt, methode = "premium", segment = 6, annexe = "II",
                                      nature_donnees = "brutes", B = 99,
                                      date_reference = DATE_REFERENCE_TESTS),
             premium_net = run_engine(xt = ln$xt, yt = ln$yt, methode = "premium", segment = 1, annexe = "II",
                                      nature_donnees = "nettes", B = 99,
                                      date_reference = DATE_REFERENCE_TESTS))
           all(vapply(cas, function(r) {
             f <- vapply(r$tests, function(t) if (is.character(t$fonction)) t$fonction else NA_character_, "")
             tb <- engine_table_tests(r)
             isTRUE(r$ok) && length(f) > 0L && !anyNA(f) && all(nzchar(f)) &&
               all(vapply(f, exists, NA, envir = env_moteur, inherits = FALSE)) &&
               all(vapply(r$tests, function(t) identical(utils::tail(names(t), 4),
                                                          c("fonction", "inoperant", "p_min_mc", "mc_nom")),
                          NA)) &&
               identical(utils::tail(names(tb), 2), c("fonction", "inoperant")) &&
               identical(tb$fonction, unname(f))
           }, NA))
         })
# Branche robustesse = NULL : usp_tests() appele directement avec un fit
# portant ecart_jackknife et largeur_ic, sans les elements du detail.
verifier("Jackknife et IC sans robustesse : 'Annee la plus influente sur sigma_USP non determinee.' et renvoi a res$ic_bootstrap (#76)",
         {
           f <- fit; f$ecart_jackknife <- 0.123; f$largeur_ic <- 0.456
           tb <- lignes_df(usp_tests(f, boot_fictif(), methode = "premium"))
           dj <- tb$commentaire[tb$test == NOM_JK]; di <- tb$commentaire[tb$test == NOM_IC]
           length(dj) == 1L && length(di) == 1L &&
             identical(dj, paste0("Annee la plus influente sur sigma_USP non determinee.", LIE_JK)) &&
             identical(di, DETAIL_IC) &&
             identical(tb$estimation[match(c(NOM_JK, NOM_IC), tb$test)], c(0.123, 0.456)) &&
             all(tb$verdict[tb$test %in% c(NOM_JK, NOM_IC)] == "INFO")
         })
verifier("Jackknife : annee et sens du detail = argmax |d| et signe de d[i], estim = |d[i]| / sigma_USP, depuis res$jackknife",
         {
           ok <- TRUE
           for (r in list(res_ln_ii1, res_ln_ii6)) {
             tb <- engine_table_tests(r); pf <- r$parametre_final
             d <- r$jackknife$sigma_usp - pf$sigma_usp; i <- which.max(abs(d))
             dj <- tb$commentaire[tb$test == NOM_JK]
             sens_jk <- if (d[i] < 0) "en baisse" else "en hausse"
             ok <- ok && identical(dj, jk1(i, sens_jk)) &&
               isTRUE(proche(estim_ligne(tb, NOM_JK), abs(d[i]) / pf$sigma_usp, rel = 1e-12))
           }
           ok
         })
# Libelle concis du jackknife (#76), trois sens : robustesse fournie
# directement a usp_tests() (annee 3, ecart signe negatif, positif, nul).
verifier("Jackknife : 'Annee la plus influente sur sigma_USP : 3 (sigma_USP en baisse / en hausse / inchange).' selon le signe (#76)",
         {
           f <- fit; f$ecart_jackknife <- 0.1; f$largeur_ic <- 0.4
           dj <- vapply(c(-0.1, 0.1, 0), function(s) {
             tb <- lignes_df(usp_tests(f, boot_fictif(), methode = "premium", robustesse = list(jack_annee = 3L, jack_usp = s)))
             tb$commentaire[tb$test == NOM_JK]
           }, character(1))
           identical(dj, jk1(3L, c("en baisse", "en hausse", "inchange")))
         })
# Issue #24 (decision du mainteneur du 24/09/2026) : les nombres issus de
# l'optimiseur ou du bootstrap deja restitues ailleurs dans le resultat ne
# sont pas imprimes dans le detail (derive de plateforme jusqu'a 3,5e-7 en
# relatif). Controle direct : aucune des valeurs formatees comme l'ancien
# libelle n'apparait dans le detail de sa ligne.
verifier("Libelles JB, jackknife et IC : ni bornes de l'IC, ni largeur, ni ecart sur sigma_USP, ni asymetrie / aplatissement (#24)",
         {
           pb <- character(0)
           for (r in list(res_ln_ii1, res_ln_ii6)) {
             tb <- engine_table_tests(r); pf <- r$parametre_final
             d <- r$jackknife$sigma_usp - pf$sigma_usp; i <- which.max(abs(d))
             jb <- test_jarque_bera(r$ajustement$z)
             dj <- tb$commentaire[tb$test == NOM_JK]; di <- tb$commentaire[tb$test == NOM_IC]
             dd <- tb$commentaire[tb$test == "Jarque-Bera"]
             interdits <- list(
               list(di, sprintf("%.4f", r$ic_bootstrap[c(2, 4)])),
               list(di, sprintf("%.1f%%", 100 * r$ajustement$largeur_ic)),
               list(di, "IC 90 % de sigma_USP : ["),
               list(dj, sprintf("%+.1f%%", 100 * d[i] / pf$sigma_usp)),
               list(dd, sprintf(c("%+.3f", "%.3f"), c(jb$skew, jb$kurt))))
             for (it in interdits) for (motif in it[[2]])
               if (grepl(motif, it[[1]], fixed = TRUE)) pb <- c(pb, motif)
             if (length(dj) != 1L || length(di) != 1L || length(dd) != 1L) pb <- c(pb, "ligne absente")
           }
           if (length(pb)) paste("imprime :", paste(unique(pb), collapse = " ; ")) else TRUE
         })
# Jackknife entierement non calcule (tous les reajustements en echec) : la
# table est produite et porte une ligne jackknife en diagnostic sans estimation
# (#329 ; auparavant : estim -Inf, detail "-Inf%", puis ligne absente).
# usp_jackknife est redefini le temps de l'appel.
verifier("run_engine : jackknife entierement NA -> table produite, une ligne jackknife diagnostic sans estimation ni -Inf (#329)",
         {
           usp_jackknife_orig <- usp_jackknife
           e <- environment(run_engine)
           assign("usp_jackknife", function(fit, sigma_standard, bareme) {
             o <- usp_jackknife_orig(fit, sigma_standard, bareme)
             o[, c("sigma", "sigma_usp", "delta", "gamma")] <- NA_real_
             o
           }, envir = e)
           r <- tryCatch(run_engine(xt = x, yt = y, methode = "premium", segment = 1,
                                    annexe = "II", B = 99, nature_donnees = "brutes",
                                    date_reference = DATE_REFERENCE_TESTS),
                         finally = assign("usp_jackknife", usp_jackknife_orig, envir = e))
           tb <- engine_table_tests(r)
           lj <- tb[tb$test == NOM_JK, , drop = FALSE]
           txt <- paste0("Aucune annee evaluable (reajustements sans maximum de ",
                         "vraisemblance etabli ou en echec) : influence des annees ",
                         "non mesuree.", LIE_JK)
           isTRUE(r$ok) && all(is.na(r$jackknife$sigma_usp)) && nrow(tb) > 0 &&
             nrow(lj) == 1L && NOM_IC %in% tb$test &&
             identical(lj$type, "diagnostic") && identical(lj$verdict, "INFO") &&
             identical(lj$inoperant, FALSE) && is.na(lj$estimation) &&
             is.na(lj$p_retenue) && is.na(lj$sens_du_test) &&
             identical(lj$famille, "G. Robustesse de l'estimation") &&
             identical(lj$fonction, "run_engine") &&
             identical(lj$nom_estimation, "ecart relatif max") &&
             identical(lj$commentaire, txt) && !grepl("[0-9]", sans_pct_cites(lj$commentaire)) &&
             !any(grepl("Inf", tb$commentaire, fixed = TRUE)) &&
             !any(is.infinite(tb$estimation)) &&
             !"ecart_jackknife" %in% names(r$ajustement)
         })
# Chemin reel de #329 (Q-D1-Fh-2, commentaire 6261951079 de #327, specification
# de Fh par. 3.4) : le test precedent substitue usp_jackknife(). Ici rien n'est
# substitue : jeu construit (non realiste, ratios egaux a 6e-6 pres) dont
# l'echantillon complet est accepte (gamma = -11,9925, interieur a 0,0075 de la
# borne -12, KKT satisfaite) alors que les huit reajustements tombent sur la
# borne sans KKT et sont tous refuses par usp_valider_ajustement(). Marges de
# 0,0075 en gamma des deux cotes ; stabilite entre plateformes non mesuree.
verifier("run_engine, chemin reel de #329 : huit reajustements refuses, echantillon complet accepte -> ligne jackknife diagnostic sans estimation, detail fixe",
         {
           y_329 <- 0.7 * x * exp(exp(-11.9925) * rep(c(1, -1), 4))
           r <- run_engine(xt = x, yt = y_329, methode = "premium", segment = 1,
                           annexe = "II", B = 99, nature_donnees = "brutes",
                           date_reference = DATE_REFERENCE_TESTS)
           tb <- engine_table_tests(r)
           lj <- tb[tb$test == NOM_JK, , drop = FALSE]
           txt <- paste0("Aucune annee evaluable (reajustements sans maximum de ",
                         "vraisemblance etabli ou en echec) : influence des annees ",
                         "non mesuree.", LIE_JK)
           isTRUE(r$ok) && nrow(lj) == 1L &&
             identical(lj$type, "diagnostic") && identical(lj$verdict, "INFO") &&
             is.na(lj$estimation) && identical(lj$commentaire, txt) &&
             nrow(r$jackknife) == 8L && all(is.na(r$jackknife$sigma_usp)) &&
             !"ecart_jackknife" %in% names(r$ajustement)
         })

## --- Issue #224 : reajustements du jackknife refuses ------------------------
# Un reajustement refuse par usp_valider_ajustement() (meme regle que
# l'echantillon complet, #188 et #227) est laisse a NA, comme un reajustement
# en echec ; l'annee est ecartee du maximum et declaree non evaluable dans le
# detail (phrase de Q-D1-Fc-3, docs/specifications/fc-validation-ajustement.md
# section 3.2). Criteres (a) a (e) de la section 3.3. Sur le jeu de l'issue,
# les sept ecarts evaluables sont egaux a la precision de l'optimiseur (3e-10) :
# depuis #327, le detail cite toutes les annees d'influence egale a la precision
# numerique pres, au lieu d'en designer une au gre du bruit.
# Depuis #514 (G1), fragment de la phrase 1, joint par paste0 avant le point.
txt_ne_1 <- function(a) sprintf(paste0(
  ", annee(s) %d non evaluable(s) (reajustement sans maximum de vraisemblance ",
  "etabli ou en echec)"), a)
txt_ne_n <- function(a) sprintf(paste0(
  ", annee(s) %s non evaluable(s) (reajustement sans maximum de vraisemblance ",
  "etabli ou en echec)"), a)
# Au-dela de JACK_ANNEES_CITEES_MAX = 3 annees, leur seul nombre (#514,
# decision Q-5 du mainteneur du 09/11/2026).
txt_ne_compte <- function(k) sprintf(paste0(
  ", %d annees non evaluables (reajustement sans maximum de vraisemblance ",
  "etabli ou en echec)"), k)
detail_jk <- function(r) { tb <- engine_table_tests(r); tb$commentaire[tb$test == NOM_JK] }
jkn <- function(k, sens, ne = "")
  paste0(sprintf("%d annees les plus influentes sur sigma_USP, a egalite numerique (%s)", k, sens),
         ne, ".", LIE_JK)
# Jeu de l'issue : x de J1, y = 0,7 x, y_5 = 0,8 x_5 ; sans l'annee 5, gamma
# sur la borne basse sans KKT (refus de #188).
y_224 <- 0.7 * x; y_224[5] <- 0.8 * x[5]
res_224 <- run_engine(xt = x, yt = y_224, methode = "premium", segment = 1,
                      annexe = "II", B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("#224 (a) : jeu de l'issue, annee 5 entierement NA, 'Annee 5 non evaluable', estim = 0,02063, annee 5 non designee",
         {
           tb <- engine_table_tests(res_224); dj <- detail_jk(res_224)
           J <- res_224$jackknife
           isTRUE(res_224$ok) && length(dj) == 1L &&
             all(is.na(unlist(J[5, c("sigma", "sigma_usp", "delta", "gamma")]))) &&
             all(is.finite(J$sigma_usp[-5])) &&
             # Sept annees a egalite : leur seul nombre (#514, Q-5).
             identical(dj, jkn(7L, "sigma_USP en hausse", txt_ne_1(5L))) &&
             !grepl("Annee la plus influente", dj, fixed = TRUE) &&
             !grepl("ex aequo", dj, fixed = TRUE) &&
             isTRUE(abs(estim_ligne(tb, NOM_JK) - 0.02063) < 1e-4)
         })
verifier("#224 (e) : sigma_USP inchange sur le jeu de l'issue (0,06205954)",
         isTRUE(abs(res_224$parametre_final$sigma_usp - 0.06205954) < 1e-8))
## --- Issue #327 : annees d'influence egale a la precision numerique pres ------
# run_engine() cite toutes les annees evaluables dont l'ecart relatif D_t est a
# moins de tau = 2 REP_SIGMA_KKT (2 + D(1) + D(2)) du maximum (specification de
# Fh, par. 3.2-3.3). usp_jackknife() est redefini le temps de l'appel pour fixer
# les D_t (la table du jackknife est la seule entree de ce calcul) ; sigma_USP
# complet est celui de res_ln_ii1, qui ne depend pas du jackknife.
jk_imposer <- function(ecarts) {          # ecarts relatifs signes, un par annee (NA permis)
  s0 <- res_ln_ii1$parametre_final$sigma_usp
  e <- environment(run_engine); orig <- get("usp_jackknife", envir = e)
  assign("usp_jackknife", function(fit, sigma_standard, bareme) {
    o <- orig(fit, sigma_standard, bareme)
    o$sigma_usp <- s0 * (1 + ecarts)
    o
  }, envir = e)
  tryCatch(run_engine(xt = x, yt = y, methode = "premium", segment = 1,
                      annexe = "II", B = 99, nature_donnees = "brutes",
                      date_reference = DATE_REFERENCE_TESTS),
           finally = assign("usp_jackknife", orig, envir = e))
}
tau_327 <- function(d1, d2) 2 * REP_SIGMA_KKT * (2 + d1 + d2)
PL_327 <- "Annees les plus influentes sur sigma_USP, a egalite numerique : "
jkpl <- function(liste, sens, ne = "") paste0(PL_327, liste, " (", sens, ")", ne, ".", LIE_JK)
verifier("#327 (d) : deux annees a ecarts distincts de 1e-3 -> une seule designee, phrase de l'annee la plus influente inchangee",
         {
           e <- rep(0.01, 8); e[1] <- -0.050; e[2] <- 0.049     # D = 0,050 et 0,049
           dj <- detail_jk(jk_imposer(e))
           identical(dj, jk1(1L, "en baisse"))
         })
verifier("#327 : seuil tau = 2 REP_SIGMA_KKT (2 + D(1) + D(2)) -> deux annees a tau/2 du maximum citees, a 2 tau designee seule",
         {
           e1 <- rep(0.01, 8); e1[1] <- -0.050
           ecart <- function(g) { e <- e1; e[2] <- -(0.050 - g); e }
           tau <- tau_327(0.050, 0.050)
           d_pl <- detail_jk(jk_imposer(ecart(tau / 2)))
           d_un <- detail_jk(jk_imposer(ecart(2 * tau)))
           identical(d_pl, jkpl("1 et 2", "sigma_USP en baisse")) &&
             identical(d_un, jk1(1L, "en baisse"))
         })
verifier("#327 : signes mixtes -> '(sigma_USP en hausse ou en baisse selon l'annee)' ; signe commun positif -> 'en hausse'",
         {
           e <- rep(0.01, 8); e[1] <- -0.050; e[3] <- 0.050
           dm <- detail_jk(jk_imposer(e))
           e[1] <- 0.050
           dh <- detail_jk(jk_imposer(e))
           identical(dm, jkpl("1 et 3", "sigma_USP en hausse ou en baisse selon l'annee")) &&
             identical(dh, jkpl("1 et 3", "sigma_USP en hausse"))
         })
verifier("#327 : signe commun nul -> '(sigma_USP inchange)' ; ecarts signes {0, -a}, a <= tau -> phrase neutre sur le sens de la variation",
         {
           ne6 <- txt_ne_compte(6L)                  # six annees : leur nombre (#514, Q-5)
           e0 <- c(0, 0, rep(NA_real_, 6))
           a <- tau_327(0, 0) / 2                    # a <= tau(D(1) = a, D(2) = 0)
           e1 <- c(0, -a, rep(NA_real_, 6))
           identical(detail_jk(jk_imposer(e0)), jkpl("1 et 2", "sigma_USP inchange", ne6)) &&
             identical(detail_jk(jk_imposer(e1)),
                       jkpl("1 et 2", "sens de la variation de sigma_USP selon l'annee", ne6))
         })
verifier("#327 : une seule annee evaluable -> designation directe, sans tolerance ; huit annees egales -> leur nombre (#514, Q-5)",
         {
           e <- rep(NA_real_, 8); e[4] <- 0.02
           d1 <- detail_jk(jk_imposer(e))
           d8 <- detail_jk(jk_imposer(rep(-0.03, 8)))
           identical(d1, jk1(4L, "en hausse", txt_ne_compte(7L))) &&
             identical(d8, jkn(8L, "sigma_USP en baisse"))
         })
verifier("#327 : usp_tests() direct, jack_annees absent -> phrase de l'annee la plus influente (compatibilite) ; seuls des entiers dans la phrase plurielle",
         {
           f <- fit; f$ecart_jackknife <- 0.1; f$largeur_ic <- 0.4
           dj <- function(rb) {
             tb <- lignes_df(usp_tests(f, boot_fictif(), methode = "premium", robustesse = rb))
             tb$commentaire[tb$test == NOM_JK]
           }
           d_pl <- dj(list(jack_annee = 3L, jack_usp = -0.1, jack_annees = c(3L, 5L),
                           jack_usp_annees = c(-0.1, -0.1)))
           identical(dj(list(jack_annee = 3L, jack_usp = -0.1)), jk1(3L, "en baisse")) &&
             identical(d_pl, jkpl("3 et 5", "sigma_USP en baisse")) &&
             !grepl("[.,][0-9]", d_pl)
         })
## --- Issue #396 : designations publiees par le moteur ------------------------
# plots_data$influence$plus_influente (derniere colonne) : annees de
# usp_jack_annees(), la designation robustesse$jack_annees du detail de la
# ligne jackknife (#327), relevee ici en enveloppant usp_tests() le temps de
# l'appel ; en Merz-Wuthrich, cellule de plus grand |DFBETAS|. Doublons
# res$methode et plots_data$methode retires, methode lue dans metadata.
appels_396 <- list(
  premium  = function() run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                                   B = B_MIN_USAGE, nature_donnees = "brutes",
                                   date_reference = DATE_REFERENCE_TESTS),
  reserve1 = function() run_engine(xt = x, yt = y, methode = "reserve1", segment = 1, annexe = "II",
                                   B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS),
  reserve2 = function() run_engine(methode = "reserve2", triangle = tri_mw, segment = 1, annexe = "II",
                                   B = B_MIN_USAGE, date_reference = DATE_REFERENCE_TESTS))
jack_annees_relevees <- function(appel) {
  e <- environment(run_engine); orig <- get("usp_tests", envir = e); ja <- "non releve"
  assign("usp_tests", function(...) { ja <<- list(...)$robustesse$jack_annees; orig(...) }, envir = e)
  r <- tryCatch(appel(), finally = assign("usp_tests", orig, envir = e))
  list(res = r, jack_annees = ja)
}
# Depuis #404, la colonne non_evaluable (annees non evaluables du jackknife)
# suit plus_influente en fin de table.
verifier("#396 : jeu de #224, plus_influente = robustesse$jack_annees releve (identical), annees 1, 2, 3, 4, 6, 7 et 8, colonne logique suivie de non_evaluable (#404)",
         {
           rel <- jack_annees_relevees(function() run_engine(xt = x, yt = y_224, methode = "premium",
                                                              segment = 1, annexe = "II", B = 99,
                                                              nature_donnees = "brutes",
                                                             date_reference = DATE_REFERENCE_TESTS))
           d <- rel$res$plots_data$influence
           is.logical(d$plus_influente) && !anyNA(d$plus_influente) &&
             identical(utils::tail(names(d), 2L), c("plus_influente", "non_evaluable")) &&
             identical(which(d$plus_influente), as.integer(rel$jack_annees)) &&
             identical(which(d$plus_influente), c(1L, 2L, 3L, 4L, 6L, 7L, 8L)) &&
             identical(d$plus_influente, d$t %in% usp_jack_annees(rel$res$jackknife$sigma_usp,
                                                                 rel$res$parametre_final$sigma_usp)) &&
             is.logical(d$non_evaluable) && identical(which(d$non_evaluable), 5L) &&
             identical(d$non_evaluable, !is.finite(rel$res$jackknife$sigma_usp))
         })
verifier("#396 : plus_influente suit la tolerance tau de #327 (deux annees a tau/2 -> 1 et 2 ; a 2 tau -> 1 seule ; NA ecartes ; aucun reajustement -> FALSE partout)",
         {
           e1 <- rep(0.01, 8); e1[1] <- -0.050
           ecart <- function(g) { e <- e1; e[2] <- -(0.050 - g); e }
           tau <- tau_327(0.050, 0.050)
           pl <- function(ec) which(jk_imposer(ec)$plots_data$influence$plus_influente)
           e_na <- rep(NA_real_, 8); e_na[4] <- 0.02
           identical(pl(ecart(tau / 2)), c(1L, 2L)) && identical(pl(ecart(2 * tau)), 1L) &&
             identical(pl(e_na), 4L) &&
             identical(usp_jack_annees(rep(NA_real_, 8), 1), NULL) &&
             identical(engine_influence(fit, list(sigma_usp = rep(NA_real_, 8)), 1)$plus_influente,
                       rep(FALSE, 8))
         })
# #405 (avis d'actuary, option b) : sigma_USP nul, non fini ou trop petit, force par
# substitution de usp_parametre() dans l'environnement du moteur (ADR 0016) ;
# les reajustements du jackknife aboutissent (aucune annee non evaluable),
# mais aucun ecart relatif n'est fini : usp_jack_annees() NULL, ligne
# jackknife posee en diagnostic sans estimation, detail propre.
jk_sigma_usp_force <- function(v) {
  e <- environment(run_engine); orig <- get("usp_parametre", envir = e)
  assign("usp_parametre", function(...) { p <- orig(...); p$sigma_usp <- v; p }, envir = e)
  tryCatch(run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II",
                      B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS),
           finally = assign("usp_parametre", orig, envir = e))
}
verifier("#405 : sigma_USP force a 0 puis a NA -> ligne jackknife presente, diagnostic sans estimation, detail 'sigma_USP nul, non fini ou trop petit' ; usp_jack_annees(c(1, 2, NA), 0) NULL",
         {
           ok <- TRUE
           for (v in c(0, NA_real_)) {
             r <- jk_sigma_usp_force(v)
             tb <- engine_table_tests(r); i <- which(tb$test == NOM_JK)
             ok <- ok && isTRUE(r$ok) && length(i) == 1L && is.null(r$ajustement$ecart_jackknife) &&
               all(is.finite(r$jackknife$sigma_usp)) &&
               identical(tb$type[i], "diagnostic") && is.na(tb$estimation[i]) &&
               identical(tb$verdict[i], "INFO") &&
               identical(tb$commentaire[i],
                         paste0("sigma_USP nul, non fini ou trop petit : influence des annees non mesuree.", LIE_JK))
           }
           ok && identical(usp_jack_annees(c(1, 2, NA), 0), NULL)
         })
# #430 : sigma_USP strictement positif mais sous-normal (1e-310) : l'ecart
# relatif |d| / sigma_USP n'est pas fini, la chaine du detail le dit (« trop
# petit »). Deux volets : usp_tests() appele directement (fit sans
# ecart_jackknife, robustesse sans annee non evaluable) ne controle que la
# chaine de la branche, sans faire intervenir sigma_USP = 1e-310 ; le chemin a
# sigma_USP = 1e-310 est celui de run_engine() par la substitution de
# usp_parametre() ci-dessus (usp_jack_annees() NULL, puis la meme chaine).
# Branche inatteignable par run_engine() sans substitution.
verifier("#430 : usp_jack_annees(., 1e-310) NULL ; usp_tests() direct : chaine de la branche ; run_engine() substitue a sigma_USP = 1e-310 (sous-normal, > 0) : meme detail 'sigma_USP nul, non fini ou trop petit : influence des annees non mesuree.'",
         {
           txt <- paste0("sigma_USP nul, non fini ou trop petit : influence des annees non mesuree.", LIE_JK)
           sj <- c(0.9, 1.1, 1, 1, 1, 1, 1, 1)
           f <- fit; f$ecart_jackknife <- NULL
           tb_d <- lignes_df(usp_tests(f, boot_fictif(), methode = "premium",
                                       robustesse = list(jack_non_evaluables = integer(0))))
           r <- jk_sigma_usp_force(1e-310)
           tb <- engine_table_tests(r); i <- which(tb$test == NOM_JK)
           identical(usp_jack_annees(sj, 1e-310), NULL) &&
             identical(tb_d$commentaire[tb_d$test == NOM_JK], txt) &&
             isTRUE(r$ok) && length(i) == 1L && identical(tb$commentaire[i], txt) &&
             identical(tb$type[i], "diagnostic") && is.na(tb$estimation[i]) &&
             identical(tb$verdict[i], "INFO")
         })
verifier("#396 : premium et reserve1 (deux run_engine) : plus_influente = jack_annees releve ; engine_influence() appele directement sans jackknife : pas de colonne",
         {
           ok <- TRUE
           for (m in c("premium", "reserve1")) {
             rel <- jack_annees_relevees(appels_396[[m]])
             ok <- ok && identical(which(rel$res$plots_data$influence$plus_influente),
                                   as.integer(rel$jack_annees)) && length(rel$jack_annees) >= 1L
           }
           ok && is.null(engine_influence(usp_ajuster(x, y))$plus_influente)
         })
verifier("#396 : Merz-Wuthrich, plus_influente = cellule de plus grand |DFBETAS| (une seule, derniere colonne) ; mw_influence() sans la colonne",
         {
           r <- appels_396[["reserve2"]]()
           d <- r$plots_data$influence
           di <- mw_influence(mw_ajuster(tri_mw))
           is.logical(d$plus_influente) && sum(d$plus_influente) == 1L &&
             identical(utils::tail(names(d), 1L), "plus_influente") &&
             identical(which(d$plus_influente), which.max(abs(d$dfbetas))) &&
             identical(paste(d$i[d$plus_influente], d$j[d$plus_influente]), "1 4") &&
             !"plus_influente" %in% names(di) &&
             identical(d[setdiff(names(d), "plus_influente")], di)
         })
verifier("#396 : doublons de methode retires (res$methode, plots_data$methode), methode dans metadata ; empreinte des donnees du triangle lue par metadata$methode",
         {
           r2 <- appels_396[["reserve2"]](); r1 <- appels_396[["premium"]]()
           em <- engine_empreinte(r2)
           !"methode" %in% names(r2) && !"methode" %in% names(r2$plots_data) &&
             !"methode" %in% names(r1) && !"methode" %in% names(r1$plots_data) &&
             identical(r2$metadata$methode, "reserve2") && identical(r1$metadata$methode, "premium") &&
             startsWith(em$texte_donnees, sprintf("triangle;%d;%d\n", nrow(tri_mw), ncol(tri_mw))) &&
             startsWith(engine_empreinte(r1)$texte_donnees, "t;xt;yt\n")
         })
verifier("#224 (b) : signature et colonnes d'usp_jackknife() inchangees (C-Fc-3)",
         identical(names(formals(usp_jackknife)), c("fit", "sigma_standard", "bareme")) &&
           identical(names(res_224$jackknife),
                     c("annee_retiree", "sigma", "sigma_usp", "delta", "gamma")) &&
           identical(names(res_ln_ii1$jackknife), names(res_224$jackknife)))
# (c) Echec simule : usp_ajuster() redefini le temps de l'appel, en erreur sur
# l'echantillon prive des annees designees ; meme phrase que le refus, une ou
# plusieurs annees, jointes par ", " puis " et ".
jk_echecs <- function(annees) {
  e <- environment(run_engine); orig <- get("usp_ajuster", envir = e)
  cibles <- lapply(annees, function(a) x[-a])
  assign("usp_ajuster", function(x, y, ...) {
    if (any(vapply(cibles, identical, NA, x))) stop("echec simule")
    orig(x, y, ...)
  }, envir = e)
  tryCatch(run_engine(xt = x, yt = y, methode = "premium",
                      segment = 1, annexe = "II", B = 99, nature_donnees = "brutes",
                      date_reference = DATE_REFERENCE_TESTS),
           finally = assign("usp_ajuster", orig, envir = e))
}
verifier("#224 (c) : reajustement force en erreur, meme phrase (une, deux et trois annees)",
         {
           r1 <- jk_echecs(3L); r2 <- jk_echecs(c(2L, 5L)); r3 <- jk_echecs(c(1L, 4L, 7L))
           d1 <- detail_jk(r1); d2 <- detail_jk(r2); d3 <- detail_jk(r3)
           all(is.na(r1$jackknife$sigma_usp) == (1:8 == 3L)) &&
             all(is.na(r3$jackknife$sigma_usp) == (1:8 %in% c(1L, 4L, 7L))) &&
             endsWith(d1, paste0(txt_ne_1(3L), ".", LIE_JK)) &&
             endsWith(d2, paste0(txt_ne_n("2 et 5"), ".", LIE_JK)) &&
             endsWith(d3, paste0(txt_ne_n("1, 4 et 7"), ".", LIE_JK)) &&
             startsWith(d1, "Annee la plus influente sur sigma_USP : ") &&
             isTRUE(proche(r1$parametre_final$sigma_usp, res_ln_ii1$parametre_final$sigma_usp, rel = 1e-12))
         })
verifier("#224 (c) : usp_tests() direct, fragment apres 'Annee la plus influente sur sigma_USP', aucun sans annee non evaluable",
         {
           f <- fit; f$ecart_jackknife <- 0.1; f$largeur_ic <- 0.4
           dj <- function(ne) {
             rb <- list(jack_annee = 3L, jack_usp = -0.1, jack_non_evaluables = ne)
             tb <- lignes_df(usp_tests(f, boot_fictif(), methode = "premium", robustesse = rb))
             tb$commentaire[tb$test == NOM_JK]
           }
           identical(dj(integer(0)), jk1(3L, "en baisse")) &&
             identical(dj(6L), jk1(3L, "en baisse", txt_ne_1(6L))) &&
             identical(dj(c(2L, 6L)), jk1(3L, "en baisse", txt_ne_n("2 et 6")))
         })
verifier("#224 (d) : aucune phrase 'non evaluable' si toutes les annees sont evaluables (J1, J2)",
         {
           ln_int <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
           r2 <- run_engine(xt = ln_int$xt, yt = ln_int$yt, methode = "premium", segment = 1,
                            annexe = "II", B = 99, nature_donnees = "brutes",
                            date_reference = DATE_REFERENCE_TESTS)
           ok <- TRUE
           for (r in list(res_ln_ii1, res_ln_ii6, r2)) {
             dj <- detail_jk(r)
             ok <- ok && length(dj) == 1L && all(is.finite(r$jackknife$sigma_usp)) &&
               !grepl("non evaluable", dj, fixed = TRUE)
           }
           ok
         })

## --- Issue #58 : volumes constants ------------------------------------------
# A x_t constant, a_t = 1 pour tout t : pi_t ne depend plus de delta, la
# vraisemblance est plate en delta, qui n'est pas identifie. La regression
# y ~ x du TOST n'est pas definie. Avant #58 : detail TOST character(0)
# (p_bas / p_haut NULL dans sprintf), engine_table_tests() plantait
# ("arguments imply differing number of rows: 1, 0"), et la ligne delta
# disait "SOLUTION AU BORD" (vrai pour une mauvaise raison).
x_cst <- rep(110, 8)
NOM_TOST <- "Equivalence de la constante a zero (TOST)"
NOM_DELTA <- "Position de delta dans [0,1]"
LIB_DELTA_CST <- "VOLUMES CONSTANTS : la vraisemblance ne depend pas de delta, qui n'est pas identifie"
for (m in c("premium", "reserve1")) {
  r_cst <- run_engine(xt = x_cst, yt = y, methode = m, segment = 1, annexe = "II", B = 99,
                      nature_donnees = if (m == "premium") "brutes", date_reference = DATE_REFERENCE_TESTS)
  tb_cst <- tryCatch(engine_table_tests(r_cst), error = function(e) e)
  verifier(sprintf("Volumes constants (%s) : run_engine ok et engine_table_tests() produit la table (#58)", m),
           if (!isTRUE(r_cst$ok)) "run_engine : ok FALSE"
           else if (inherits(tb_cst, "error")) paste("table :", conditionMessage(tb_cst))
           else nrow(tb_cst) == length(r_cst$tests))
  verifier(sprintf("Volumes constants (%s) : TOST non applicable, INFO, p_retenue NA, detail nommant les volumes constants (#58)", m),
           {
             if (inherits(tb_cst, "error")) "table non produite"
             else {
               l <- tb_cst[tb_cst$test == NOM_TOST, ]
               nrow(l) == 1 && l$type == "non applicable" && l$verdict == "INFO" &&
                 is.na(l$p_retenue) && is.na(l$nature_p) && is.na(l$sens_du_test) &&
                 # Motif unique de la regle R13 (#59), qui remplace le libelle de #58.
                 startsWith(l$commentaire, "volumes x_t constants a la tolerance relative TOL_DELTA_BORD")
             }
           })
  verifier(sprintf("Volumes constants (%s) : ligne delta INFO, libelle de non-identification (#58)", m),
           {
             if (inherits(tb_cst, "error")) "table non produite"
             else {
               l <- tb_cst[tb_cst$test == NOM_DELTA, ]
               if (nrow(l) != 1) "ligne delta absente"
               else if (l$verdict != "INFO") paste("verdict", l$verdict)
               else if (!startsWith(l$commentaire, LIB_DELTA_CST)) paste("detail :", l$commentaire)
               else TRUE
             }
           })
}
# Invariant : chaque champ texte d'une ligne de usp_tests() est de longueur 1
# (et chaque champ numerique aussi), sur les configurations limites :
# volumes constants, delta = 0 (fit0), delta = 1 (fit), marge TOST invalide.
verifier("usp_tests : chaque champ de chaque ligne est de longueur 1 (volumes constants, delta = 0, delta = 1, marge invalide)",
         {
           fit_cst <- usp_ajuster(x_cst, y)
           cas <- list("volumes constants" = usp_tests(fit_cst, boot_fictif(), methode = "premium"),
                       "delta = 0" = usp_tests(fit0, boot_fictif(), methode = "premium"),
                       "delta = 1" = usp_tests(fit, boot_fictif(), methode = "premium"),
                       "delta_equiv = -1" = usp_tests(fit, boot_fictif(), methode = "premium", delta_equiv = -1),
                       "theta_equiv = 0" = usp_tests(fit, boot_fictif(), methode = "premium", theta_equiv = 0))
           pb <- character(0)
           for (nm in names(cas)) for (l in cas[[nm]]) {
             lg <- vapply(l, length, integer(1))
             if (any(lg != 1))
               pb <- c(pb, sprintf("%s / %s : %s", nm, l$test,
                                   paste(names(lg)[lg != 1], collapse = ", ")))
             if (!nzchar(l$detail) && l$type == "non applicable")
               pb <- c(pb, sprintf("%s / %s : detail vide", nm, l$test))
           }
           if (length(pb)) paste(pb, collapse = " ; ") else TRUE
         })
verifier("TOST a marge invalide : non applicable, detail nommant la marge (#58)",
         {
           dd <- vapply(list(usp_tests(fit, boot_fictif(), methode = "premium", delta_equiv = -1),
                             usp_tests(fit, boot_fictif(), methode = "premium", delta_equiv = NA),
                             usp_tests(fit, boot_fictif(), methode = "premium", delta_equiv = Inf),
                             usp_tests(fit, boot_fictif(), methode = "premium", theta_equiv = 0),
                             usp_tests(fit, boot_fictif(), methode = "premium", theta_equiv = Inf)),
                        function(L) {
                          l <- Filter(function(l) l$test == NOM_TOST, L)[[1]]
                          if (l$type != "non applicable" || l$verdict != "INFO") "type/verdict"
                          else l$detail
                        }, character(1))
           if (all(grepl("marge", dd, fixed = TRUE) & grepl("non applicable", dd, fixed = TRUE))) TRUE
           else paste(dd, collapse = " | ")
         })
verifier("TOST : branches non applicable et calculee ont les memes noms de champs, ddl = T - 2 (#58)",
         {
           n_ok <- names(test_tost_intercept(x, y, fit$pi))
           n_cst <- names(test_tost_intercept(x_cst, y, fit$pi))
           n_mg <- names(test_tost_intercept(x, y, fit$pi, theta = 0))
           identical(n_cst, n_ok) && identical(n_mg, n_ok) &&
             test_tost_intercept(x_cst, y, fit$pi)$ddl == length(x_cst) - 2
         })
verifier("TOST : volumes constants priment sur la marge invalide (theta_equiv = 0 a x constant) (#58)",
         {
           l <- Filter(function(l) l$test == NOM_TOST,
                       usp_tests(usp_ajuster(x_cst, y), boot_fictif(), methode = "premium", theta_equiv = 0))[[1]]
           l$type == "non applicable" && grepl("volumes x_t constants", l$detail, fixed = TRUE) &&
             !grepl("marge", l$detail, fixed = TRUE)
         })
verifier("TOST : theta_equiv <= 0 avec delta_equiv fixe -> test calcule, theta ignore (#58)",
         {
           a <- test_tost_intercept(x, y, fit$pi, theta = 0, delta_abs = 5)
           b <- test_tost_intercept(x, y, fit$pi, theta = 0.10, delta_abs = 5)
           is.finite(a$p) && is.na(a$non_applicable) && identical(a, b)
         })
verifier("Volumes constants a la tolerance pres (etendue relative 5e-7) : libelle 'presque pas', tolerance nommee (#58)",
         {
           x_b <- 110 * (1 + c(0, 5e-7, rep(0, 6)))
           f_b <- usp_ajuster(x_b, y)
           d <- ligne_test(f_b, NOM_DELTA)$detail
           isTRUE(usp_regime(f_b$delta, x_b)$volumes_dans_bande) &&
             startsWith(d, "VOLUMES CONSTANTS a la tolerance TOL_DELTA_BORD") &&
             grepl("ne depend presque pas de delta, qui n'est pas identifie", d, fixed = TRUE)
         })
verifier("Volumes constants : vraisemblance plate en delta (objectif identique sur [0, 1] a gamma fixe)",
         {
           fit_cst <- usp_ajuster(x_cst, y)
           v <- vapply(seq(0, 1, by = 0.125), function(d)
             usp_objectif(c(d, fit_cst$gamma), x = x_cst, y = y, xbar = mean(x_cst)), numeric(1))
           isTRUE(usp_regime(fit_cst$delta, x_cst)$volumes_constants) && diff(range(v)) == 0
         })

## --- Issue #4, piste 2 (#42, ADR 0004) : etat du generateur aleatoire --------
# Anciens echecs attendus de l'issue #4, devenus tests ordinaires avec la
# fonction unique engine_sous_graine() (#42), et proprietes nouvelles : toute
# simulation restaure l'etat du generateur de l'appelant, run_engine() compris,
# et le resultat ne depend pas de cet etat. Chaque test repose un etat connu
# (set.seed) pour les suivants.
retirer_graine <- function()
  if (exists(".Random.seed", envir = globalenv())) rm(".Random.seed", envir = globalenv())
etat_graine <- function()
  if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
verifier("sw_loi_nulle() ne cree pas de .Random.seed s'il n'en existait pas",
         {
           retirer_graine()
           sw_loi_nulle(10, B_null = 200, seed = 11)
           r <- !exists(".Random.seed", envir = globalenv())
           set.seed(401)
           r
         })
verifier("usp_bootstrap() restaure l'etat du generateur de l'appelant",
         {
           set.seed(402); avant <- .Random.seed
           usp_bootstrap(fit, B = 3, seed = 1)
           identical(avant, .Random.seed)
         })
verifier("mw_bootstrap() restaure l'etat du generateur de l'appelant, et n'en cree pas",
         {
           aj_mw <- mw_ajuster(tri_mw)
           set.seed(403); avant <- .Random.seed
           mw_bootstrap(aj_mw, B = 3, seed = 1)
           r1 <- identical(avant, .Random.seed)
           retirer_graine()
           mw_bootstrap(aj_mw, B = 3, seed = 1)
           r2 <- !exists(".Random.seed", envir = globalenv())
           set.seed(404)
           r1 && r2
         })
verifier("engine_sous_graine() : memes tirages que set.seed(seed) suivi de l'expression",
         {
           set.seed(405)
           a <- engine_sous_graine(7, stats::runif(5))
           set.seed(7); b <- stats::runif(5)
           identical(a, b)
         })
verifier("engine_sous_graine() : etat restaure (ou retire) meme si l'expression leve une erreur",
         {
           set.seed(406); avant <- .Random.seed
           msg <- function(expr) tryCatch({ expr; "" }, error = function(e) conditionMessage(e))
           e1 <- identical(msg(engine_sous_graine(7, { stats::runif(1); stop("essai") })), "essai")
           r1 <- identical(avant, .Random.seed)
           retirer_graine()
           e2 <- identical(msg(engine_sous_graine(7, { stats::runif(1); stop("essai") })), "essai")
           r2 <- !exists(".Random.seed", envir = globalenv())
           set.seed(407)
           e1 && r1 && e2 && r2
         })
# Propriete de l'ADR 0004, point 3 : run_engine() laisse l'etat du generateur
# de l'appelant intact (existant ou absent), pour les trois methodes, et deux
# appels a parametres egaux restent identiques quel que soit cet etat.
# B = B_MIN_USAGE (minimum admis par run_engine()) pour la duree ; horodatage
# et duree retires comme dans nettoyer().
appels_run <- list(
  premium  = function() run_engine(xt = x, yt = y, methode = "premium",
                                   segment = 1, annexe = "II", B = B_MIN_USAGE, seed = 5,
                                   nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS),
  reserve1 = function() run_engine(xt = x, yt = y, methode = "reserve1",
                                   segment = 1, annexe = "II", B = B_MIN_USAGE, seed = 5,
                                   date_reference = DATE_REFERENCE_TESTS),
  reserve2 = function() run_engine(methode = "reserve2", triangle = tri_mw,
                                   segment = 1, annexe = "II", B = B_MIN_USAGE, seed = 5,
                                   date_reference = DATE_REFERENCE_TESTS))
sans_horodatage <- function(res) {
  res$metadata[c("horodatage", "duree_sec")] <- NULL
  res
}
for (m in names(appels_run)) local({
  appel <- appels_run[[m]]
  verifier(sprintf("run_engine(%s) laisse .Random.seed de l'appelant intact, et n'en cree pas", m),
           {
             set.seed(408); avant <- .Random.seed
             r_a <- appel()
             r1 <- isTRUE(r_a$ok) && identical(avant, .Random.seed)
             retirer_graine()
             appel()
             r2 <- !exists(".Random.seed", envir = globalenv())
             set.seed(409)
             r1 && r2
           })
  verifier(sprintf("run_engine(%s) : resultat identique quel que soit l'etat du generateur avant l'appel", m),
           {
             retirer_graine(); r_0 <- sans_horodatage(appel())
             set.seed(410);    r_1 <- sans_horodatage(appel())
             set.seed(411); invisible(stats::runif(100)); r_2 <- sans_horodatage(appel())
             identical(r_0, r_1) && identical(r_0, r_2)
           })
})
## --- Issue #37 : generateur fixe et consigne, cache de sw_loi_nulle() -------
# engine_sous_graine() pose la graine sous ENGINE_RNG_KIND quel que soit le
# RNGkind() de l'appelant, et restaure le reglage de l'appelant (kind et
# .Random.seed). Chaque test repose ensuite le generateur par defaut de R
# (sous_generateur()), pour ne pas contaminer les fichiers suivants.
sous_generateur <- function(kind, normal.kind = "Inversion", sample.kind = "Rejection", expr) {
  on.exit(suppressWarnings(RNGkind("Mersenne-Twister", "Inversion", "Rejection")), add = TRUE)
  suppressWarnings(RNGkind(kind = kind, normal.kind = normal.kind, sample.kind = sample.kind))
  expr
}
generateurs_appelant <- list(
  lecuyer  = list(kind = "L'Ecuyer-CMRG", normal.kind = "Inversion", sample.kind = "Rejection"),
  rounding = list(kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rounding"),
  knuth_bm = list(kind = "Knuth-TAOCP-2002", normal.kind = "Box-Muller", sample.kind = "Rejection"))
verifier("ENGINE_RNG_KIND : generateur par defaut de R (Mersenne-Twister, Inversion, Rejection)",
         identical(unname(ENGINE_RNG_KIND), c("Mersenne-Twister", "Inversion", "Rejection")) &&
           identical(names(ENGINE_RNG_KIND), c("kind", "normal.kind", "sample.kind")))
for (g in names(generateurs_appelant)) local({
  a <- generateurs_appelant[[g]]
  verifier(sprintf("engine_sous_graine() sous l'appelant %s : RNGkind() interne = ENGINE_RNG_KIND, tirages de set.seed(seed) par defaut", g),
           {
             set.seed(7); ref <- c(stats::runif(3), stats::rnorm(3), sample.int(1000, 3))
             interne <- sous_generateur(a$kind, a$normal.kind, a$sample.kind,
               engine_sous_graine(7, list(k = RNGkind(),
                                          v = c(stats::runif(3), stats::rnorm(3), sample.int(1000, 3)))))
             identical(interne$k, unname(ENGINE_RNG_KIND)) && identical(interne$v, ref)
           })
  # Sous Box-Muller, la reserve du second tirage normal (hors .Random.seed)
  # n'est pas restauree (limite documentee dans engine_sous_graine()) : le
  # test ne porte que sur RNGkind() et .Random.seed.
  verifier(sprintf("engine_sous_graine() restaure le generateur de l'appelant %s (RNGkind() et .Random.seed%s)", g,
                   if (a$normal.kind == "Box-Muller") " ; reserve normale de Box-Muller non restauree, hors test" else ""),
           sous_generateur(a$kind, a$normal.kind, a$sample.kind, {
             set.seed(415); k_avant <- RNGkind(); s_avant <- .Random.seed
             engine_sous_graine(7, stats::runif(5))
             identical(RNGkind(), k_avant) && identical(.Random.seed, s_avant)
           }))
})
verifier("engine_sous_graine() sans .Random.seed chez l'appelant en L'Ecuyer-CMRG : kind restaure, aucun .Random.seed cree",
         sous_generateur("L'Ecuyer-CMRG", expr = {
           retirer_graine()
           engine_sous_graine(7, stats::runif(5))
           r <- !exists(".Random.seed", envir = globalenv()) && identical(RNGkind()[1], "L'Ecuyer-CMRG")
           # le generateur de l'appelant est bien celui qui sert ensuite
           stats::runif(1)
           r && get(".Random.seed", envir = globalenv())[1] %% 100L == 7L
         }))
verifier("engine_sous_graine() : generateur de l'appelant restaure meme si l'expression leve une erreur",
         sous_generateur("L'Ecuyer-CMRG", expr = {
           set.seed(416); s_avant <- .Random.seed
           try(engine_sous_graine(7, { stats::runif(1); stop("essai") }), silent = TRUE)
           identical(RNGkind()[1], "L'Ecuyer-CMRG") && identical(.Random.seed, s_avant)
         }))
verifier("sw_cle_cache() : la cle du cache depend du generateur",
         {
           k1 <- sw_cle_cache(8, 20000, 20260901)
           k2 <- sw_cle_cache(8, 20000, 20260901, kind = c("L'Ecuyer-CMRG", "Inversion", "Rejection"))
           k3 <- sw_cle_cache(8, 20000, 20260901, kind = c("Mersenne-Twister", "Inversion", "Rounding"))
           identical(k1, sw_cle_cache(8, 20000, 20260901, kind = ENGINE_RNG_KIND)) &&
             length(unique(c(k1, k2, k3))) == 3L
         })
verifier("sw_loi_nulle() : loi identique qu'elle soit calculee sous L'Ecuyer-CMRG ou sous le generateur par defaut",
         {
           vider <- function() rm(list = grep("^n10_B500_s13", ls(.cache_sw), value = TRUE), envir = .cache_sw)
           vider(); w_l <- sous_generateur("L'Ecuyer-CMRG", expr = sw_loi_nulle(10, B_null = 500, seed = 13))
           vider(); w_m <- sw_loi_nulle(10, B_null = 500, seed = 13)
           vider()
           identical(w_l, w_m)
         })
# Critere d'acceptation de l'issue #37 : run_engine() rend des objets
# identical() (hors horodatage et duree) quel que soit RNGkind() avant l'appel,
# et laisse le generateur de l'appelant intact. Le cache de la loi nulle de
# Shapiro-Wilk est vide avant chaque appel sous un autre generateur, pour que
# la loi soit recalculee sous ce generateur (constat du 22/09 sur #37).
# Mise en memoire (#561) : un seul appel par methode sous le generateur par
# defaut, sans horodatage ni duree ; ce reservoir sert de reference ici et de
# lecture seule aux assertions plus bas. Les appels de la premiere boucle sur
# appels_run (etat du generateur de l'appelant) et r_g ci-dessous (generateur
# substitue, cache de Shapiro-Wilk vide) restent neufs.
r_def_run <- lapply(appels_run, function(appel) sans_horodatage(appel()))
for (m in names(appels_run)) local({
  appel <- appels_run[[m]]
  r_def <- r_def_run[[m]]
  for (g in names(generateurs_appelant)) {
    a <- generateurs_appelant[[g]]
    verifier(sprintf("run_engine(%s) sous l'appelant %s : resultat identique au generateur par defaut, generateur de l'appelant intact", m, g),
             sous_generateur(a$kind, a$normal.kind, a$sample.kind, {
               rm(list = ls(.cache_sw), envir = .cache_sw)
               set.seed(417); k_avant <- RNGkind(); s_avant <- .Random.seed
               r_g <- sans_horodatage(appel())
               identical(r_g, r_def) && identical(RNGkind(), k_avant) && identical(.Random.seed, s_avant)
             }))
  }
})
# ADR 0004, point 2 (decision du mainteneur du 25/09/2026) : generateur et
# graine fixe des simulations autres que le bootstrap consignes dans
# $metadata ; la valeur consignee est celle qui a servi (la loi nulle se
# recalcule a partir de metadata). Depuis l'issue #47, l'enveloppe du
# QQ-plot n'a plus de graine propre : seed_enveloppe_qq est absent pour les
# trois methodes, et l'enveloppe se recalcule a partir de bootstrap$z_boot
# (tests/unitaires/test_enveloppe_qq.R, test (ii)). Depuis l'issue #351, la
# graine de la loi nulle de Shapiro-Wilk n'est consignee qu'en reserve2, seule
# methode qui l'emploie (mw_tests()) : absente des methodes lognormales.
for (m in names(appels_run)) local({
  r <- r_def_run[[m]]
  verifier(sprintf("run_engine(%s) : generateur et graine consignes dans $metadata, sans seed_enveloppe_qq (#47), seed_loi_nulle_sw en reserve2 seulement (#351)", m),
           {
             md <- r$metadata
             identical(md$generateur, as.list(ENGINE_RNG_KIND)) &&
               identical(md$seed, 5) &&
               (if (m == "reserve2")
                  identical(md$seed_loi_nulle_sw, SEED_LOI_NULLE_SW) &&
                    identical(md$seed_loi_nulle_sw, 20260901)
                else !"seed_loi_nulle_sw" %in% names(md)) &&
               !"seed_enveloppe_qq" %in% names(md)
           })
  if (m != "reserve2")
    verifier(sprintf("run_engine(%s) : enveloppe du QQ-plot recalculee a partir de bootstrap$z_boot (#47)", m),
             {
               zb <- r$bootstrap$z_boot
               S <- t(apply(zb[apply(is.finite(zb), 1, all), , drop = FALSE], 1, sort))
               env <- t(apply(S, 2, stats::quantile, probs = c(0.05, 0.95), type = 7))
               q <- r$plots_data$qqnorm
               o <- order(order(q$theorique))
               identical(q$env_bas, unname(env[o, 1])) && identical(q$env_haut, unname(env[o, 2]))
             })
})
verifier("sw_loi_nulle() par defaut = loi tiree sous metadata$seed_loi_nulle_sw",
         {
           rm(list = grep("^n9_B300_", ls(.cache_sw), value = TRUE), envir = .cache_sw)
           a <- sw_loi_nulle(9, B_null = 300)
           b <- sw_loi_nulle(9, B_null = 300, seed = r_def_run$reserve2$metadata$seed_loi_nulle_sw)
           w <- engine_sous_graine(20260901, replicate(300, unname(stats::shapiro.test(stats::rnorm(9))$statistic)))
           identical(a, b) && identical(a, sort(w[is.finite(w)]))
         })
# Constat C1 d'app-review sur #33 (decision du mainteneur du 25/09/2026) :
# booleens de coloration des graphiques d'influence calcules par le moteur.
# L'affichage comparait 100 * ecart a 100 * REPERE (pourcentages) ; le moteur
# compare les fractions : les deux doivent coincider sur les cas de test.
verifier("engine_influence() : fort_ecart_sigma = |ecart_sigma| > REPERE_INFLUENCE_SIGMA (et = ancienne comparaison en %)",
         {
           ok <- TRUE
           for (m in c("premium", "reserve1")) {
             d <- r_def_run[[m]]$plots_data$influence
             ok <- ok && is.logical(d$fort_ecart_sigma) &&
               identical(d$fort_ecart_sigma, abs(d$ecart_sigma) > REPERE_INFLUENCE_SIGMA) &&
               identical(d$fort_ecart_sigma, abs(100 * d$ecart_sigma) > 100 * REPERE_INFLUENCE_SIGMA)
           }
           # cas construit de part et d'autre du repere
           f <- usp_ajuster(x, y)
           dj <- engine_influence(f, list(sigma_usp = c(1.2, 0.95, 1.05, 0.85, 1, 1.11, 0.89, 1)), 1)
           ok && identical(dj$fort_ecart_sigma, c(TRUE, FALSE, FALSE, TRUE, FALSE, TRUE, TRUE, FALSE))
         })
# Issue #209 (Q-44-5) : reperes de lecture du levier et de la distance de
# Cook nommes repere_levier et repere_cook (seuil_levier et seuil_cook avant
# #209), numerateurs en constantes ; valeurs inchangees (2k/T, 4/T, k = 1).
# Le test fige les constantes a 2 et 4 : il garde la coherence entre les
# libelles figes "4/T", "2k/T" et "2/n_j" de R/display_helpers.R (et des
# detail de usp_tests()) et les constantes REPERE_LEVIER et REPERE_COOK_LN.
verifier("engine_influence() : repere_levier = REPERE_LEVIER k / T = 2/T, repere_cook = REPERE_COOK_LN / T = 4/T, fort_levier et influent lus sur ces colonnes, aucune colonne seuil_* (#209)",
         {
           ok <- identical(c(REPERE_LEVIER, REPERE_COOK_LN), c(2, 4))
           for (m in c("premium", "reserve1")) {
             d <- r_def_run[[m]]$plots_data$influence; T <- nrow(d)
             ok <- ok && !any(startsWith(names(d), "seuil")) &&
               identical(d$repere_levier, rep(2 / T, T)) &&
               identical(d$repere_cook, rep(4 / T, T)) &&
               identical(d$fort_levier, d$levier > d$repere_levier) &&
               identical(d$influent, d$cook > d$repere_cook)
           }
           ok
         })
# Issue #209 : le repere imprime dans le detail des lignes Leviers et Cook de
# usp_tests() et la colonne de plots_data$influence viennent de la meme
# constante ; comparaison a la precision imprimee (%.3f).
verifier("usp_tests() : repere imprime dans le detail des lignes 'Leviers (hat values)' (2k/T) et 'Points influents (distance de Cook)' (4/T) = plots_data$influence$repere_levier[1] et repere_cook[1] a la precision imprimee (#209)",
         {
           ok <- TRUE
           for (m in c("premium", "reserve1")) {
             r <- r_def_run[[m]]; d <- r$plots_data$influence
             det <- stats::setNames(vapply(r$tests, function(l) l$detail, character(1)),
                                    vapply(r$tests, function(l) l$test, character(1)))
             lu <- function(test, rep) as.numeric(sub(sprintf(".*%s = ([0-9.]+).*", rep), "\\1",
                                                     det[[test]]))
             ok <- ok &&
               identical(lu("Leviers (hat values)", "2k/T"),
                         as.numeric(sprintf("%.3f", d$repere_levier[1]))) &&
               identical(lu("Points influents (distance de Cook)", "4/T"),
                         as.numeric(sprintf("%.3f", d$repere_cook[1])))
           }
           ok
         })
verifier("engine_influence() sans jackknife : ni ecart_sigma ni fort_ecart_sigma",
         {
           d <- engine_influence(usp_ajuster(x, y))
           is.null(d$ecart_sigma) && is.null(d$fort_ecart_sigma)
         })
# Issue #89 : DFBETAS de chaque cellule dans la regression ponderee de sa
# colonne, repere de lecture REPERE_DFBETAS_MW / sqrt(n_j). Tests ordinaires.
verifier("mw_influence() : dfbetas = stats::dfbetas() (1e-10) pour n_j >= 3, NA pour n_j = 2",
         {
           aj <- mw_ajuster(tri_mw); d <- mw_influence(aj); ok <- TRUE
           for (j in unique(d$j)) {
             k <- d$j == j; idx <- d$i[k] + 1
             C <- tri_mw[idx, j + 1]; C1 <- tri_mw[idx, j + 2]
             ok <- ok && if (sum(k) >= 3)
               isTRUE(all(abs(unname(stats::dfbetas(lm(C1 ~ 0 + C, weights = 1 / C))[, 1]) -
                                d$dfbetas[k]) < 1e-10))
             else all(is.na(d$dfbetas[k]))
           }
           ok && any(d$j == max(d$j) & is.na(d$dfbetas))
         })
verifier("plots_data$influence (reserve2) : colonnes de mw_influence() puis plus_influente (#396), repere_levier = REPERE_LEVIER / n_j = 2/n_j et fort_levier lu sur cette colonne (#209), repere_dfbetas = REPERE_DFBETAS_MW / sqrt(n_j), fort_dfbetas sans NA ; mw_influence() = cette table sans plus_influente",
         {
           d <- r_def_run$reserve2$plots_data$influence
           d2 <- mw_influence(mw_ajuster(tri_mw))
           nj <- as.vector(table(d$j)[as.character(d$j)])
           identical(names(d), c("i", "j", "C", "F", "levier", "repere_levier", "f_chapeau",
                                 "f_sans_cellule", "dfbeta_relatif", "residu", "fort_levier",
                                 "dfbetas", "repere_dfbetas", "fort_dfbetas",
                                 "dfbetas_non_borne", "plus_influente")) &&
             !("fort_dfbeta" %in% names(d)) &&
             identical(REPERE_LEVIER, 2) && identical(d$repere_levier, 2 / nj) &&
             identical(d$fort_levier, d$levier > d$repere_levier) &&
             identical(d$repere_dfbetas, REPERE_DFBETAS_MW / sqrt(nj)) &&
             is.logical(d$fort_dfbetas) && !anyNA(d$fort_dfbetas) &&
             identical(d$fort_dfbetas, !is.na(d$dfbetas) & abs(d$dfbetas) > d$repere_dfbetas) &&
             is.logical(d$dfbetas_non_borne) && !any(d$dfbetas_non_borne) &&
             identical(d2, d[setdiff(names(d), "plus_influente")])
         })
verifier("mw_influence() : sur reserve2, trois cellules colorees (0,2), (0,3), (1,4)",
         {
           d <- mw_influence(mw_ajuster(tri_mw)); f <- d[d$fort_dfbetas, ]
           identical(paste(f$i, f$j), c("0 2", "0 3", "1 4")) &&
             isTRUE(all(abs(f$dfbetas - c(-1.10, -1.50, 1.53)) < 0.01))
         })
verifier("mw_influence() : fort_dfbetas discrimine de part et d'autre du repere (triangle perturbe)",
         {
           t2 <- tri_mw; t2[1, 2] <- t2[1, 2] * 1.5
           d <- mw_influence(mw_ajuster(t2))
           any(d$fort_dfbetas) && !all(d$fort_dfbetas) &&
             isTRUE(d$fort_dfbetas[d$i == 0 & d$j == 0]) &&
             identical(d$fort_dfbetas, !is.na(d$dfbetas) & abs(d$dfbetas) > d$repere_dfbetas)
         })
verifier("mw_influence() : garde s2_(i) nul (n_j = 3, deux cellules restantes proportionnelles) -> NA, non borne",
         {
           t3 <- tri_mw; j <- nrow(t3) - 4          # colonne j (base 0) avec n_j = 3
           t3[1:2, j + 2] <- t3[1:2, j + 1] * 1.05; t3[3, j + 2] <- t3[3, j + 1] * 1.10
           d <- mw_influence(mw_ajuster(t3)); k <- d$j == j
           sum(k) == 3 && is.na(d$dfbetas[k][3]) && !anyNA(d$dfbetas[k][1:2]) &&
             !any(is.nan(d$dfbetas) | is.infinite(d$dfbetas)) && !d$fort_dfbetas[k][3] &&
             identical(d$dfbetas_non_borne[k], c(FALSE, FALSE, TRUE)) &&
             sum(d$dfbetas_non_borne) == 1L
         })
# Constat C2 de l'audit (#89) : s2_(i) calcule par retrait, sans soustraction ;
# deux cellules restantes presque proportionnelles (ecart relatif eps) gardent
# un DFBETAS fini et colore. Reference : DFBETAS par reajustement direct
# (lm() sur les deux cellules restantes, summary()$sigma), a 1e-8 relatif ;
# stats::dfbetas() (forme close, soustractive) a 1e-6 relatif pour eps = 1e-6
# seulement : a eps = 1e-7 c'est lui qui perd la precision (ecart 3,0e-6 a la
# valeur exacte en rationnels, quand le moteur l'egale a 1e-9 ; mesure #89).
verifier("mw_influence() : cellules restantes presque proportionnelles (eps = 1e-6, 1e-7) -> DFBETAS fini, colore",
         {
           ok <- TRUE
           for (eps in c(1e-6, 1e-7)) {
             t3 <- tri_mw; j <- nrow(t3) - 4
             t3[1, j + 2] <- t3[1, j + 1] * 1.05 * (1 + eps)
             t3[2, j + 2] <- t3[2, j + 1] * 1.05 * (1 - eps)
             t3[3, j + 2] <- t3[3, j + 1] * 1.10
             d <- mw_influence(mw_ajuster(t3)); k <- d$j == j
             C <- t3[1:3, j + 1]; C1 <- t3[1:3, j + 2]
             ajus <- lm(C1 ~ 0 + C, weights = 1 / C)
             sans <- lm(C1[-3] ~ 0 + C[-3], weights = 1 / C[-3])
             direct <- unname((coef(ajus) - coef(sans)) / (summary(sans)$sigma / sqrt(sum(C))))
             ref <- unname(stats::dfbetas(ajus)[, 1])
             ok <- ok && !anyNA(d$dfbetas[k]) && abs(d$dfbetas[k][3] / direct - 1) < 1e-8 &&
               (eps < 1e-6 || isTRUE(all(abs(d$dfbetas[k] / ref - 1) < 1e-6))) &&
               isTRUE(d$fort_dfbetas[k][3]) && !any(d$dfbetas_non_borne[k])
           }
           ok
         })
verifier("mw_influence() : facteurs 1,088976 / 1,088977 / 1,091601 (n_j = 3, replication 483) -> fini et colore",
         {
           t4 <- tri_mw; j <- nrow(t4) - 4
           t4[1:3, j + 2] <- t4[1:3, j + 1] * c(1.088976, 1.088977, 1.091601)
           d <- mw_influence(mw_ajuster(t4)); k <- d$j == j
           C <- t4[1:3, j + 1]; C1 <- t4[1:3, j + 2]
           ref <- unname(stats::dfbetas(lm(C1 ~ 0 + C, weights = 1 / C))[, 1])
           !anyNA(d$dfbetas[k]) && isTRUE(all(abs(d$dfbetas[k] / ref - 1) < 1e-6)) &&
             isTRUE(d$fort_dfbetas[k][3]) && !any(d$dfbetas_non_borne[k])
         })
# Constat C1 de l'audit (#89) : une colonne degeneree au sens du predicat
# unique de #60 (.mw_j_exclues(aj, NULL)) n'a ni DFBETAS ni residu, comme
# dans mw_residus() ; sur les cellules communes, residu = mw_residus().
verifier("mw_influence() : colonne de facteurs identiques -> dfbetas et residu NA, non coloree",
         {
           ok <- TRUE; I <- nrow(tri_mw) - 1
           for (j in 0:3) {
             t2 <- tri_mw; n <- I - j; t2[1:n, j + 2] <- t2[1:n, j + 1] * 1.137
             aj <- mw_ajuster(t2); d <- mw_influence(aj); k <- d$j == j
             ok <- ok && j %in% .mw_j_exclues(aj, NULL) && all(is.na(d$dfbetas[k])) &&
               all(is.na(d$residu[k])) && !any(d$fort_dfbetas[k]) && !any(d$dfbetas_non_borne[k])
           }
           ok
         })
verifier("mw_influence() : residu identique a mw_residus() sur les cellules communes, NA ailleurs",
         {
           ok <- TRUE; I <- nrow(tri_mw) - 1
           t2 <- tri_mw; t2[1:(I - 1), 3] <- t2[1:(I - 1), 2] * 1.137
           for (t in list(tri_mw, t2)) {
             aj <- mw_ajuster(t); d <- mw_influence(aj); r <- mw_residus(aj)
             cle_d <- paste(d$i, d$j); cle_r <- paste(r$i, r$j)
             ok <- ok && all(cle_r %in% cle_d) &&
               identical(d$residu[match(cle_r, cle_d)], r$residu) &&
               all(is.na(d$residu[!cle_d %in% cle_r]))
           }
           ok
         })
# ADR 0004, point 4 : aucun alea hors calcul. Les dossiers temporaires de
# engine_ecrire_xlsx() / engine_lire_xlsx() viennent de tempfile() et sont
# supprimes en sortie. L'ecrivain interne (seul depuis #488) compresse par le
# paquet zip, sinon par la commande zip : test saute, et signale, sans l'un ni
# l'autre.
if (requireNamespace("zip", quietly = TRUE) || nzchar(Sys.which("zip"))) {
  verifier("engine_ecrire_xlsx() / engine_lire_xlsx() : aller-retour sans tirage ni dossier temporaire residuel",
           {
             residus <- function() list.files(tempdir(), pattern = "^(xlsx|unx)_")
             avant_d <- residus()
             set.seed(412); avant <- .Random.seed
             f <- tempfile(fileext = ".xlsx")
             df <- data.frame(t = 2001:2003, x = c(1.5, 2, 3), lib = c("a", "b", "c"),
                              stringsAsFactors = FALSE)
             engine_ecrire_xlsx(df, f)
             lu <- engine_lire_xlsx(f)
             unlink(f)
             identical(avant, .Random.seed) && identical(residus(), avant_d) &&
               identical(as.numeric(lu$x), df$x) && identical(as.character(lu$lib), df$lib)
           })
} else cat("  [saute] engine_ecrire_xlsx() / engine_lire_xlsx() : ni paquet ni commande zip\n")

## --- Gardes du mini-cadre (outils_unitaires.R, #736) ----------------------------
# echec_attendu() sur une copie dont .enregistrer() retient le statut sans
# l'ajouter au bilan : les compteurs ne sont pas touches.
statut_xfail <- local({
  f <- echec_attendu
  e <- new.env(parent = environment(f))
  e$.enregistrer <- function(nom, statut, message = "") e$statut <- statut
  environment(f) <- e
  function(v) { f("temoin", "garde", v); e$statut }
})
verifier("#736 echec_attendu() : une erreur R, NA ou NULL est un echec, FALSE un echec attendu",
         identical(c(statut_xfail(stop("x")), statut_xfail(NA), statut_xfail(NULL), statut_xfail(FALSE)),
                   c("ECHEC", "ECHEC", "ECHEC", "ATTENDU")))
verifier("#736 proche() : longueur nulle d'un cote ou des deux, erreur R",
         leve_erreur(proche(NULL, NULL)) && leve_erreur(proche(NULL, 1)) && leve_erreur(proche(1, numeric(0))))

## --- Profil de vraisemblance en gamma (#735, CV-33) -----------------------------
# usp_profil()$gamma_obj doit etre, en chaque gamma de sa grille, le minimum en
# delta sur [0 ; 1] de l'objectif profile. Le moteur ne cherche delta que par
# une optimize(), qui peut s'arreter au mauvais minimum local quand le minimum
# est a une borne. Reference : grille fine en delta, bornes 0 et 1 comprises.
# Jeu a T = 8 (volumes du jeu a delta interieur, pertes tirees une fois et
# recopiees ici), sur lequel l'ecart est net. Rien n'affiche ce profil.
x735 <- c(50, 80, 120, 200, 300, 150, 90, 60)
y735 <- c(30.94, 55.57, 90.26, 136.53, 209.25, 102.13, 62.35, 45.15)
f735 <- usp_ajuster(x735, y735)
prof735 <- usp_profil(f735)
delta735 <- seq(0, 1, length.out = 2001)
ref735 <- vapply(prof735$gamma_grid, function(g)
  min(vapply(delta735, function(d) usp_objectif(c(d, g), f735$x, f735$y, f735$xbar), 0)), 0)
TOL_735 <- 1e-6   # sur -2 log-vraisemblance

# Garde : la comparaison porte sur des valeurs presentes et finies, hors de la
# penalite 1e12 d'usp_objectif(), et la grille est bien le minimum : le profil,
# valeur de l'objectif en un delta de [0 ; 1], ne passe jamais dessous.
verifier("#735 garde : grille de reference complete (41 gamma, delta = 0 et 1 compris), finie, et jamais battue par le profil",
         {
           length(prof735$gamma_grid) == 41L && length(prof735$gamma_obj) == 41L &&
             all(c(0, 1) %in% delta735) && length(ref735) == 41L &&
             all(is.finite(ref735)) && all(is.finite(prof735$gamma_obj)) &&
             all(ref735 < 1e11) && diff(range(ref735)) > 1 &&
             all(prof735$gamma_obj >= ref735 - TOL_735)
         })
echec_attendu("Profil en gamma : minimum en delta sur [0 ; 1] en chaque point, a 1e-6 pres",
              "#735 : bornes delta = 0 et delta = 1 absentes des candidats d'usp_profil()",
              {
                e <- prof735$gamma_obj - ref735
                if (all(e <= TOL_735)) TRUE else
                  sprintf(paste("profil au-dessus du minimum, ecart max %.3g (gamma = %.4f) ;",
                                "%d point(s) sur %d au-dessus de 1e-3, %d au-dessus de 1e-6"),
                          max(e), prof735$gamma_grid[which.max(e)], sum(e > 1e-3), length(e), sum(e > TOL_735))
              })

fin_fichier()
