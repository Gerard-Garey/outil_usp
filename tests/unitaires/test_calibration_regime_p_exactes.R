###############################################################################
#  tests/unitaires/test_calibration_regime_p_exactes.R  --  FONCTIONS PURES DE
#  tests/calibration_regime_p_exactes_t8.R (issue #661)
#
#  Sans calcul de mesure : definitions extraites du script par parse() (jamais
#  execute en mode calcul) : classement D.2 et ses suites, convention de
#  seuil, plans de D.1 et simulation, tailles exactes (lignes des suites, de Bartels, de Mann-Kendall et
#  de Cox-Stuart enumerees sur les 8! ordres ; Spearman et Smirnov, plus
#  couteux, le sont par le controle (0) du script), controles bloquants
#  (reference faussee, zero jeu, identite), comptes par ensemble, et p des
#  huit lignes egales aux p_exacte de run_engine() sur J1. Les refus d'usage
#  sont controles par le script lance sans calcul.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_calibration_regime_p_exactes.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
SCRIPT661 <- file.path(.dossier, "..", "calibration_regime_p_exactes_t8.R")
# Affectations de premier niveau du script, dans l'ordre du fichier.
E661 <- local({
  noms <- c("T_JEU", "NIVEAU_CONTROLE", "RP_LIGNES", "RP_LIGNES_Z", "RP_LIGNES_R", "RP_TAILLES_D1", "CLASSES",
            "rp_spearman", "rp_p_ligne", "rp_rejets", "rp_tailles_exactes", "rp_ecarts_tailles", "rp_dans_ic", "rp_nul",
            "rp_ecarts_identite", "rp_classer", "rp_suites", "rp_comptes", "rp_controles_comptes",
            "rp_plans", "rp_simuler")
  env <- new.env(parent = globalenv())
  for (e in as.list(parse(SCRIPT661, keep.source = FALSE, encoding = "UTF-8")))
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) && as.character(e[[2L]]) %in% noms) eval(e, env)
  manquants <- setdiff(noms, ls(env))
  if (length(manquants)) stop("definitions absentes du script : ", paste(manquants, collapse = ", "))
  env
})

## --- Convention de seuil ----------------------------------------------------
p_seuil <- c(0.05, 0.0499, 0.10, 0.125, NA)
verifier("rp_rejets() : inegalite stricte a 0,10 et a 0,05, p non finie hors du denominateur",
         identical(E661$rp_rejets(p_seuil, 0.10), c(n = 4L, k = 2L)) &&
           identical(E661$rp_rejets(p_seuil, 0.05), c(n = 4L, k = 1L)))
verifier("rp_rejets() : repere de Cox-Stuart p <= 0,125 (inegalite large)",
         identical(E661$rp_rejets(p_seuil, 0.125, large = TRUE), c(n = 4L, k = 4L)))

## --- Classement D.2 ----------------------------------------------------------
cl <- function(k, n, ref) { x <- E661$rp_classer(k, n, ref); paste(match(x$classe, E661$CLASSES), x$cote) }
verifier("rp_classer() : compatible (reference dans l'IC a 95 %)", identical(cl(100, 1000, 0.1), "1 NA"))
verifier("rp_classer() : ecart mineur (hors de l'IC, estimation dans [ref/2 ; 3 ref/2])", identical(cl(130, 1000, 0.1), "2 NA"))
verifier("rp_classer() : ecart non tranche (estimation hors bande, IC la recoupant)", identical(cl(8, 200, 0.1), "3 conservatrice"))
verifier("rp_classer() : ecart non tranche du cote liberal (taux au-dessus de la taille)",
         identical(cl(620, 10000, 0.04), "3 lib\u00e9rale") && identical(cl(32, 200, 0.1), "3 lib\u00e9rale"))
verifier("rp_classer() : distorsion materielle conservatrice et liberale (IC disjoint de la bande)",
         identical(cl(10, 1000, 0.1), "4 conservatrice") && identical(cl(200, 1000, 0.1), "4 lib\u00e9rale"))
verifier("rp_classer() : bande non appliquee si ref < 2/n, meme IC disjoint : ecart a examiner",
         identical(cl(10, 50, 0.03115), "5 NA") && identical(cl(1, 200, 0), "5 NA"))
verifier("rp_classer() : reference nulle et k = 0, compatible ; n = 0, non evaluable",
         identical(cl(0, 200, 0), "1 NA") && identical(cl(0, 0, 0.1), "6 NA"))
# Suites completees avant l'execution officielle (avis d'actuary du 25/12/2026).
suites_de <- function(classe, cote, type)
  E661$rp_suites(data.frame(classe = E661$CLASSES[classe], cote = cote, type = type, stringsAsFactors = FALSE))
L661 <- "lib\u00e9rale"; C_661 <- "conservatrice"
s661 <- suites_de(c(1, 4, 4, 4, 3, 3, 3), c(NA, C_661, L661, L661, C_661, L661, L661),
                  c("test", "test", "test", "diagnostic", "test", "test", "diagnostic"))
verifier("rp_suites() : ARRET sur distorsion et ecart non tranche liberaux d'une ligne a verdict ; les autres cas distingues",
         identical(s661$arret, c(3L, 6L)) && identical(s661$conservatrices, c(2L, 5L)) &&
           identical(s661$liberales_diagnostic, c(4L, 7L)) && isFALSE(s661$partout_conforme))
verifier("rp_suites() : ecart non tranche liberal : arret sur un test, pas sur un diagnostic",
         identical(suites_de(3, L661, "test")$arret, 1L) && !length(suites_de(3, L661, "diagnostic")$arret) &&
           identical(suites_de(3, L661, "diagnostic")$liberales_diagnostic, 1L))
verifier("rp_suites() : ecart a examiner ou cellule non evaluable : arret, test comme diagnostic",
         identical(suites_de(c(5, 5, 6, 6), NA_character_, c("test", "diagnostic", "test", "diagnostic"))$arret, 1:4))
verifier("rp_suites() : conservateur et liberal sur un diagnostic coexistent : aucun arret, les deux listes rendues",
         { s <- suites_de(c(4, 3), c(C_661, L661), c("test", "diagnostic"))
           !length(s$arret) && identical(s$conservatrices, 1L) && identical(s$liberales_diagnostic, 2L) &&
             isFALSE(s$partout_conforme) })
verifier("rp_suites() : compatible ou ecart mineur partout : aucun arret",
         { s <- suites_de(1:2, NA_character_, "test")
           !length(s$arret) && !length(s$conservatrices) && !length(s$liberales_diagnostic) && isTRUE(s$partout_conforme) })

## --- Plans de D.1 et simulation ----------------------------------------------
E661$.ln <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
E661$.ln_int <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
PL661 <- E661$rp_plans()
champ661 <- function(nom) vapply(PL661, `[[`, numeric(1), nom)
J1_661 <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
J2_661 <- c(50, 80, 120, 200, 300, 150, 90, 60)
verifier("rp_plans() : volumes de J1 pour P1, de J2 pour P2 a P4",
         identical(vapply(PL661, `[[`, "", "nom"), c("P1", "P2", "P3", "P4")) &&
           isTRUE(all.equal(lapply(PL661, `[[`, "x"), list(J1_661, J2_661, J2_661, J2_661), tolerance = 1e-12)))
verifier("rp_plans() : delta vrai 1, 0,664, 1 et 0 (D.1)",
         champ661("delta")[1] == 1 && abs(champ661("delta")[2] - 0.664) < 5e-4 &&
           identical(champ661("delta")[3:4], c(1, 0)))
verifier("rp_plans() : gamma -1,934 (J1) et -2,320 (J2), beta 0,7287 (J1) et 0,7017 (J2)",
         all(abs(champ661("gamma") - c(-1.934, -2.320, -2.320, -2.320)) < 5e-4) &&
           all(abs(champ661("beta") - c(0.7287, 0.7017, 0.7017, 0.7017)) < 5e-5))
eps661 <- c(-1.5, -0.7, -0.2, 0, 0.3, 0.8, 1.4, 2.1)
verifier("rp_simuler() : y = beta x exp(-1/(2 pi) + eps / sqrt(pi)), pi_t recalcule a part, sur les quatre plans",
         all(vapply(PL661, function(pl) {
           pit <- 1 / log(1 + exp(2 * pl$gamma) * (pl$delta + (1 - pl$delta) * mean(pl$x) / pl$x))
           isTRUE(all.equal(E661$rp_simuler(pl, eps661), pl$beta * pl$x * exp(-1 / (2 * pit) + eps661 / sqrt(pit)),
                            tolerance = 1e-12))
         }, logical(1))))

## --- Tailles exactes de reference (controle 0) ------------------------------
ORD661 <- engine_permutations(8L)
T661 <- E661$rp_tailles_exactes(ORD661, x = c(50, 80, 120, 200, 300, 150, 90, 60), cles = c("Runs", "Bartels", "MK", "CoxStuart"))
ref661 <- function(cle) T661$enumeree[T661$cle == cle]
verifier("Tailles enumerees sur 40 320 ordres : suites 4/70 et 0 ; Bartels 3876 et 1896 / 40320 ; Cox-Stuart 0, 0, 0,125",
         isTRUE(all.equal(ref661("Runs"), c(4 / 70, 0), tolerance = 1e-12)) &&
           isTRUE(all.equal(ref661("Bartels"), c(3876, 1896) / 40320, tolerance = 1e-12)) &&
           identical(ref661("CoxStuart"), c(0, 0, 0.125)))
verifier("Tailles enumerees de Mann-Kendall : loi du nombre d'inversions (recalcul independant du moteur)",
         { inv <- rowSums(sapply(1:7, function(i) rowSums(ORD661[, (i + 1):8, drop = FALSE] < ORD661[, i])))
           S <- 28 - 2 * inv
           p <- vapply(S, function(s) mean(abs(S) >= abs(s)), numeric(1))
           isTRUE(all.equal(ref661("MK"), c(mean(p < 0.10), mean(p < 0.05)), tolerance = 1e-12)) })
verifier("rp_ecarts_tailles() : aucun ecart au tableau de D.1 ; DW hors comparaison (non enumeree)",
         nrow(E661$rp_ecarts_tailles(T661)) == 0L && all(is.na(ref661("DW"))))
verifier("rp_ecarts_tailles() : reference faussee (suites 5/70, Bartels 0,097) : lignes rendues",
         { t <- T661
           t$taille[t$cle == "Runs" & t$seuil == 0.10] <- 5 / 70
           t$taille[t$cle == "Bartels" & t$seuil == 0.10] <- 0.097
           identical(E661$rp_ecarts_tailles(t)$cle, c("Runs", "Bartels")) })

## --- Controles bloquants ------------------------------------------------------
verifier("rp_dans_ic() : reference dans l'IC a 99,9 % ; reference faussee refusee ; zero jeu refuse",
         isTRUE(E661$rp_dans_ic(100, 1000, 0.1)) && isFALSE(E661$rp_dans_ic(100, 1000, 0.2)) &&
           isTRUE(E661$rp_dans_ic(0, 50, 0)) && isFALSE(E661$rp_dans_ic(0, 0, 0.1)))
verifier("rp_nul() : k = 0 sur au moins un jeu ; k > 0 et zero jeu refuses",
         isTRUE(E661$rp_nul(0, 10)) && isFALSE(E661$rp_nul(1, 10)) && isFALSE(E661$rp_nul(0, 0)))

# Comptes : matrice factice de 4 jeux (jeu 3 hors regime, jeu 4 en echec).
m661 <- matrix(NA_real_, 4L, 15L, dimnames = list(NULL, c("echec", "pi_constant", "delta", names(E661$RP_LIGNES),
                                                          paste0("i_", E661$RP_LIGNES_Z))))
m661[, "echec"] <- c(0, 0, 0, 1)
m661[1:3, "pi_constant"] <- c(1, 1, 0)
m661[1:3, names(E661$RP_LIGNES)] <- c(0.01, 0.5, 0.01)
m661[, paste0("i_", E661$RP_LIGNES_Z)] <- c(0.01, 0.5, 0.5, 0.01)
C661 <- E661$rp_comptes("P1", m661, T661)
c661 <- function(cle, ens) { d <- C661[C661$cle == cle & C661$seuil == 0.10 & C661$ensemble == ens, ]; c(d$n, d$k) }
verifier("rp_comptes() : mesure principale, hors regime, tous jeux et p ideale (echec compte dans ideale_tous seul)",
         identical(c661("Runs", "cst"), c(2L, 1L)) && identical(c661("Runs", "var"), c(1L, 1L)) &&
           identical(c661("Runs", "tous"), c(3L, 2L)) && identical(c661("Runs", "ideale_tous"), c(4L, 2L)) &&
           identical(c661("Runs", "ideale_cst"), c(2L, 1L)) && identical(c661("Runs", "ideale_var"), c(1L, 0L)) &&
           !any(C661$cle == "MK" & startsWith(C661$ensemble, "ideale")))

# Controles (1) a (3) sur des comptes construits : quatre plans, k egal a la
# taille exacte.
comptes_ok <- local({
  t <- T661
  t$enumeree[t$cle == "DW"] <- NA
  d <- expand.grid(i = seq_len(nrow(t)), plan = c("P1", "P2", "P3", "P4"), ensemble = c("tous", "ideale_tous", "cst"),
                   stringsAsFactors = FALSE)
  taille <- ifelse(t$cle == "DW", t$taille, t$enumeree)[d$i]
  data.frame(plan = d$plan, cle = t$cle[d$i], seuil = t$seuil[d$i], large = t$large[d$i], ensemble = d$ensemble,
             n = 1000, k = round(1000 * taille), taille = taille, stringsAsFactors = FALSE)
})
comptes_ok <- comptes_ok[!(comptes_ok$ensemble == "ideale_tous" & !comptes_ok$cle %in% E661$RP_LIGNES_Z), ]
ctl <- E661$rp_controles_comptes(comptes_ok)
verifier("rp_controles_comptes() : controles (1), (2) et (3) presents et reussis ; (2) limite a P1 et P3 et aux lignes sur r",
         setequal(ctl$controle, c("(1)", "(2)", "(3)")) && all(ctl$ok) &&
           setequal(ctl$plan[ctl$controle == "(2)"], c("P1", "P3")) &&
           all(ctl$cle[ctl$controle == "(2)"] %in% E661$RP_LIGNES_R) && all(ctl$ensemble[ctl$controle == "(1)"] == "ideale_tous"))
fausser <- function(quoi, col, valeur) { d <- comptes_ok; d[[col]][quoi] <- valeur; r <- E661$rp_controles_comptes(d)
                                         unique(r$controle[!r$ok]) }
verifier("rp_controles_comptes() : p ideale decalee : (1) en echec",
         identical(fausser(comptes_ok$cle == "Bartels" & comptes_ok$ensemble == "ideale_tous", "k", 400), "(1)"))
verifier("rp_controles_comptes() : reference faussee sur une ligne sur r, plan P3 : (2) en echec",
         identical(fausser(comptes_ok$cle == "MK" & comptes_ok$plan == "P3" & comptes_ok$ensemble == "tous", "taille", 0.3), "(2)"))
verifier("rp_controles_comptes() : un rejet de Cox-Stuart a 0,05 hors mesure principale : (3) en echec",
         identical(fausser(which(comptes_ok$cle == "CoxStuart" & comptes_ok$seuil == 0.05 & comptes_ok$ensemble == "cst")[1],
                           "k", 1), "(3)"))
verifier("rp_controles_comptes() : zero jeu : controle en echec",
         identical(fausser(which(comptes_ok$cle == "DW" & comptes_ok$ensemble == "ideale_tous")[1], "n", 0), "(1)") )

## --- Les huit p du script et le moteur (controle 4), sur J1 -----------------
.ln661 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
res661 <- run_engine(xt = .ln661$xt, yt = .ln661$yt, methode = "premium", segment = 1, annexe = "II",
                     nature_donnees = "brutes", B = 99, date_reference = DATE_REFERENCE_TESTS)
tt661 <- engine_table_tests(res661)
f661 <- usp_ajuster(.ln661$xt, .ln661$yt)
p661 <- vapply(names(E661$RP_LIGNES), function(cle)
  E661$rp_p_ligne(cle, if (cle %in% E661$RP_LIGNES_Z) f661$z else f661$y / f661$x, f661$x), numeric(1))
verifier("J1 (pi chapeau constant) : les huit p sont finies et identical() aux p_exacte de run_engine()",
         all(is.finite(p661)) && !length(E661$rp_ecarts_identite(p661, tt661)))
verifier("rp_ecarts_identite() : p faussee, ligne absente et ligne en double rendues",
         { p <- p661; p[["MK"]] <- p[["MK"]] * (1 + 1e-12)
           identical(unname(E661$rp_ecarts_identite(p, tt661)), "MK") &&
             identical(unname(E661$rp_ecarts_identite(p661, tt661[tt661$test != E661$RP_LIGNES[["DW"]], ])), "DW") &&
             identical(unname(E661$rp_ecarts_identite(p661, rbind(tt661, tt661[tt661$test == E661$RP_LIGNES[["Runs"]], ]))), "Runs") })

verifier("rp_ecarts_identite() : p non finie refusee, meme egale (NA) a la p_exacte du moteur",
         { p <- p661; p[] <- NA_real_
           tt <- tt661; tt$p_exacte[] <- NA_real_
           identical(unname(E661$rp_ecarts_identite(p, tt)), names(E661$RP_LIGNES)) })

## --- Refus d'usage, avant tout chargement du moteur --------------------------
lancer661 <- function(args) suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(SCRIPT661), args),
                                                     stdout = TRUE, stderr = TRUE))
for (cas in list(list(c("--ecrire", "--essai"), "sortie d'essai"),
                 list(c("--ecrire", "--R", "400"), "R = 20000 exige"),
                 list(c("--ecrire"), "--brut FICHIER obligatoire"),
                 list(c("--R", "0"), "--R : entier >= 1 attendu"),
                 list(c("--remplacer"), "option inconnue : --remplacer")))
  verifier(sprintf("%s : refus (code 1) avant tout calcul", paste(cas[[1L]], collapse = " ")),
           { o <- lancer661(cas[[1L]])
             identical(attr(o, "status"), 1L) && any(grepl(cas[[2L]], o, fixed = TRUE)) && !any(grepl("^## |^Calibration", o)) })

fin_fichier()
