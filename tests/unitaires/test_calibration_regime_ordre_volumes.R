###############################################################################
#  tests/unitaires/test_calibration_regime_ordre_volumes.R  --  FONCTIONS
#  PURES DE tests/calibration_regime_ordre_volumes_t8.R (issue #661)
#
#  Sans calcul de mesure : definitions extraites du script (et, pour la
#  simulation et les p des lignes, du script officiel) par parse(), jamais
#  executes en mode calcul. Calcul matriciel sur les paires d'annees confronte
#  a mk_p_exacte(), runs_p_exacte() et dw_p_exacte() sur vingt jeux ; regions
#  de rejet et tailles ; choix et lecture de l'ordre defavorable ; controles
#  (0) a (4), avec un cas negatif chacun ; refus d'usage du script lance sans
#  calcul.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_calibration_regime_ordre_volumes.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
SCRIPT_OV <- file.path(.dossier, "..", "calibration_regime_ordre_volumes_t8.R")
EOV <- local({
  env <- new.env(parent = globalenv())
  lire <- function(chemin, noms) {
    for (e in as.list(parse(chemin, keep.source = FALSE, encoding = "UTF-8")))
      if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) && as.character(e[[2L]]) %in% noms) eval(e, env)
    manquants <- noms[!vapply(noms, exists, logical(1), envir = env, inherits = FALSE)]
    if (length(manquants)) stop("definitions absentes de ", chemin, " : ", paste(manquants, collapse = ", "))
  }
  lire(file.path(.dossier, "..", "calibration_regime_p_exactes_t8.R"), c("rp_spearman", "rp_p_ligne", "rp_plans", "rp_simuler"))
  lire(SCRIPT_OV, c("OV_CELLULES", "OV_PAIRES", "OV_ORDRES_REJETES", "TOL_DELTA_CONTROLE", "BLOC_ORDRES", "ov_serie_dw",
                    "ov_bornes_dw", "ov_regions", "ov_vecteurs", "ov_ordres", "ov_decisions", "ov_compter", "ov_partage",
                    "ov_choisir", "ov_quantiles", "ov_rang", "ov_croissants", "ov_volumes", "ov_controle_somme",
                    "ov_md5_releve", "ov_ecarts_md5", "ov_ecarts_comptes", "ov_controle_moteur"))
  env
})
ORD_OV <- engine_permutations(8L)
MAT_OV <- EOV$ov_ordres(ORD_OV)
REG_OV <- EOV$ov_regions()

## --- Regions de rejet et tailles --------------------------------------------
verifier("ov_regions() : Mann-Kendall |S| >= 16 et >= 18, suites R dans {2, 8}",
         REG_OV[[1]]$s_min == 16 && REG_OV[[2]]$s_min == 18 && setequal(REG_OV[[3]]$R, c(2, 8)))
verifier("ov_regions() : tailles de reference 2460, 1256 et 2304 sur 40 320, DW au seuil",
         proche(vapply(REG_OV, `[[`, numeric(1), "taille"), c(EOV$OV_ORDRES_REJETES / 40320, 0.10, 0.05), rel = 1e-12))
# Contre points_critiques_dw() (tests/outils_mesure_dw.R), qui resout sur
# .imhof_p_sup0() sans passer par dw_p_exacte().
EDW <- new.env(parent = globalenv())
sys.source(file.path(.dossier, "..", "outils_mesure_dw.R"), envir = EDW)
verifier("ov_regions() : bornes DW = points critiques de la loi exacte aux deux seuils",
         proche(c(REG_OV[[4]]$bas, REG_OV[[4]]$haut, REG_OV[[5]]$bas, REG_OV[[5]]$haut),
                c(EDW$points_critiques_dw(0.10, 8L), EDW$points_critiques_dw(0.05, 8L)), rel = 0, abs = 1e-8))
verifier("ov_bornes_dw() : dw_p_exacte() vaut le seuil aux deux bornes",
         proche(c(dw_p_exacte(EOV$ov_serie_dw(REG_OV[[4]]$bas)), dw_p_exacte(EOV$ov_serie_dw(REG_OV[[4]]$haut))),
                c(0.10, 0.10), rel = 0, abs = 1e-9))

## --- Calcul matriciel contre les fonctions du moteur, vingt jeux -------------
E_OV <- engine_sous_graine(661001, matrix(stats::rnorm(160), 20L, 8L, byrow = TRUE))
R_OV <- exp(0.5 * E_OV)
for (i in 11:20) R_OV[i, ] <- exp((i - 15.5) / 6 * (1:8) + 0.15 * E_OV[i, ])   # tendances dans les deux sens
IDS_OV <- c(1L, seq(2000L, 40000L, by = 2000L))     # ordre reel et vingt autres
VEC_OV <- EOV$ov_vecteurs(R_OV)
DEC_OV <- EOV$ov_decisions(VEC_OV, MAT_OV, IDS_OV, REG_OV)
MOT_OV <- lapply(REG_OV, function(g) t(sapply(1:20, function(i) sapply(IDS_OV, function(o) {
  r <- R_OV[i, order(ORD_OV[o, ])]
  p <- EOV$rp_p_ligne(g$cle, if (g$cle == "MK") r else log(r), seq_along(r))
  p < g$seuil
}))))
verifier("ov_decisions() : memes decisions que mk_p_exacte(), runs_p_exacte() et dw_p_exacte() (20 jeux, 21 ordres, 5 cellules)",
         all(mapply(function(a, b) identical(unname(a), unname(b)), DEC_OV, MOT_OV)))
verifier("Comparaison non vide : chaque cellule a des rejets et des non-rejets",
         all(vapply(MOT_OV, function(m) any(m) && !all(m), logical(1))))
# Sur des donnees reajustees a pi chapeau constant (J1), le moteur lit z_t.
.ln_ov <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
f_ov <- usp_ajuster(.ln_ov$xt, .ln_ov$yt)
verifier("J1 (pi chapeau constant) : DW et suites sur ln r_t = dw_p_exacte() et runs_p_exacte() sur z_t",
         isTRUE(usp_regime(f_ov$delta, f_ov$x)$pi_constant) &&
           isTRUE(proche(c(dw_p_exacte(f_ov$z), runs_p_exacte(f_ov$z)),
                         c(dw_p_exacte(log(f_ov$y / f_ov$x)), runs_p_exacte(log(f_ov$y / f_ov$x))), rel = 1e-5)))
verifier("ov_vecteurs() : refus d'un jeu avec ex aequo",
         leve_erreur(EOV$ov_vecteurs(rbind(c(1, 1, 2, 3, 4, 5, 6, 7)))))

## --- Comptage sur les 40 320 ordres et controle (2) --------------------------
K_OV <- EOV$ov_compter(VEC_OV, MAT_OV, REG_OV)
verifier("ov_compter() : 40 320 ordres x 5 cellules, lignes des ordres tires egales a ov_decisions()",
         identical(dim(K_OV), c(40320L, 5L)) &&
           identical(unname(K_OV[IDS_OV, ]), unname(vapply(DEC_OV, colSums, numeric(length(IDS_OV))))))
verifier("ov_compter() : resultat independant de la taille des blocs",
         identical(EOV$ov_compter(VEC_OV, MAT_OV, REG_OV, bloc = 7777L), K_OV))
verifier("Un ordre et son inverse donnent les memes comptes",
         { inverse <- match(apply(9L - ORD_OV, 1L, paste, collapse = " "), apply(ORD_OV, 1L, paste, collapse = " "))
           identical(K_OV[inverse, ], K_OV) })
verifier("ov_controle_somme() : sommes exactes n x 2460, n x 1256, n x 2304",
         all(EOV$ov_controle_somme(K_OV, 20L)))
verifier("ov_controle_somme() : cas negatif, un ordre remplace par un autre, controle en echec",
         { o <- ORD_OV; o[2L:2000L, ] <- o[rep(1L, 1999L), ]
           !all(EOV$ov_controle_somme(EOV$ov_compter(VEC_OV, EOV$ov_ordres(o), REG_OV), 20L)) })

## --- Choix, lecture et quantites ---------------------------------------------
verifier("ov_partage() : rangs pairs pour le choix, impairs pour la lecture",
         identical(EOV$ov_partage(c(3L, 5L, 8L, 9L, 12L)), list(choix = c(5L, 9L), lecture = c(3L, 8L, 12L))))
verifier("ov_choisir() : maximum a 0,10, premier ex aequo, une valeur par ligne",
         identical(EOV$ov_choisir(cbind(c(1, 3, 3), c(9, 0, 0), c(2, 2, 2), c(0, 0, 4), c(0, 9, 0))),
                   c(MK = 2L, Runs = 1L, DW = 3L)))
verifier("ov_quantiles() et ov_rang()",
         isTRUE(proche(EOV$ov_quantiles(c(0, 5, 10), 10), c(0.05, 0.25, 0.5, 0.75, 0.95, 0.5))) &&
           identical(EOV$ov_rang(c(1, 4, 4, 7), 4), 2L))
verifier("ov_croissants() et ov_volumes() : volumes croissants dans le temps",
         { x <- c(50, 80, 120, 200, 300, 150, 90, 60)
           o <- EOV$ov_croissants(ORD_OV, x)
           length(o) == 1L && identical(EOV$ov_volumes(ORD_OV[o, ], x), sort(x)) &&
             identical(EOV$ov_volumes(ORD_OV[1L, ], x), x) })

## --- Controles (0) et (1) -----------------------------------------------------
releve_ov <- c("| Empreintes md5 du code ex\u00e9cut\u00e9 | tests/calibration_regime_p_exactes_t8.R 1b2a706de88efd7a8179f90cfc079f6d ; x |",
               "| Valeurs par jeu (--brut, hors d\u00e9p\u00f4t) | brut661.tsv, md5 6422de173277d5f43aff7f45419da47d |")
cites_ov <- EOV$ov_md5_releve(releve_ov)
verifier("ov_md5_releve() : md5 du script officiel et du fichier --brut lus dans le releve",
         identical(cites_ov, c(script = "1b2a706de88efd7a8179f90cfc079f6d", brut = "6422de173277d5f43aff7f45419da47d")))
verifier("ov_ecarts_md5() : aucun ecart ; cas negatif : md5 different ou ligne absente du releve",
         !length(EOV$ov_ecarts_md5(cites_ov, cites_ov)) &&
           length(EOV$ov_ecarts_md5(cites_ov, c(script = cites_ov[["script"]], brut = strrep("0", 32)))) == 1L &&
           length(EOV$ov_ecarts_md5(EOV$ov_md5_releve(releve_ov[1L]), cites_ov)) == 1L)
off_ov <- data.frame(plan = "P1", ligne = EOV$OV_CELLULES$cle, seuil = EOV$OV_CELLULES$seuil, ensemble = "cst",
                     n = 100L, k = 1:5, stringsAsFactors = FALSE)
verifier("ov_ecarts_comptes() : comptes egaux ; cas negatif : un k decale d'une unite, cellule absente",
         is.null(EOV$ov_ecarts_comptes("P1", 100, 1:5, off_ov)) &&
           length(EOV$ov_ecarts_comptes("P1", 100, c(1:4, 6), off_ov)) == 1L &&
           length(EOV$ov_ecarts_comptes("P1", 101, 1:5, off_ov)) == 5L &&
           length(EOV$ov_ecarts_comptes("P2", 100, 1:5, off_ov)) == 5L)

## --- Controles (3) et (4) ----------------------------------------------------
.ln <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
.ln_int <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
EOV$.ln <- .ln; EOV$.ln_int <- .ln_int
PL_OV <- EOV$rp_plans()[[1L]]
EC_OV <- engine_sous_graine(41000001, matrix(stats::rnorm(96), 12L, 8L, byrow = TRUE))
brut_ov <- do.call(rbind, lapply(1:12, function(b) {
  f <- usp_ajuster(PL_OV$x, EOV$rp_simuler(PL_OV, EC_OV[b, ]))
  data.frame(echec = 0, pi_constant = as.numeric(usp_regime(f$delta, f$x)$pi_constant), delta = f$delta)
}))
trois_ov <- rbind(reel = ORD_OV[1L, ], hasard = ORD_OV[12345L, ], defavorable = ORD_OV[777L, ])
ctl_ov <- EOV$ov_controle_moteur(PL_OV, EC_OV, 1:12, trois_ov, brut_ov, REG_OV)
verifier("ov_controle_moteur() : regime, delta chapeau et decisions conformes dans les trois ordres",
         !length(ctl_ov$e3) && !length(ctl_ov$e4) && ctl_ov$n3 == 12L && ctl_ov$n4 > 0L &&
           ctl_ov$decisions == ctl_ov$n4 * 15L)
verifier("ov_controle_moteur() : cas negatif (3), delta chapeau du fichier brut decale de 1e-4",
         { b <- brut_ov; b$delta[1L] <- b$delta[1L] - 1e-4
           x <- EOV$ov_controle_moteur(PL_OV, EC_OV, 1:2, trois_ov, b, REG_OV)
           length(x$e3) == 3L && !length(x$e4) })
verifier("ov_controle_moteur() : cas negatif (4), region matricielle de Mann-Kendall faussee",
         { r <- REG_OV; r[[1L]]$s_min <- 0
           x <- EOV$ov_controle_moteur(PL_OV, EC_OV, 1:12, trois_ov, brut_ov, r)
           !length(x$e3) && length(x$e4) > 0L })

## --- Refus d'usage, sans calcul ----------------------------------------------
lancer_ov <- function(args) suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(SCRIPT_OV), args),
                                                     stdout = TRUE, stderr = TRUE))
absent_ov <- shQuote(file.path(tempdir(), "brut661-absent.tsv"))
for (cas in list(list(c("--ecrire", "--essai", "--brut", absent_ov), "sortie d'essai"),
                 list(c("--R", "400", "--brut", absent_ov), "--R : reserve a --essai"),
                 list(c("--essai", "--R", "30000", "--brut", absent_ov), "--R : au plus 20000 jeux"),
                 list(c("--essai", "--R", "0", "--brut", absent_ov), "--R : entier >= 1 attendu"),
                 list(c("--essai"), "--brut FICHIER obligatoire"),
                 list(c("--brut", absent_ov), "fichier introuvable"),
                 list(c("--remplacer"), "option inconnue : --remplacer")))
  verifier(sprintf("%s : refus (code 1) avant tout calcul", paste(cas[[1L]][cas[[1L]] != absent_ov], collapse = " ")),
           { o <- lancer_ov(cas[[1L]])
             identical(attr(o, "status"), 1L) && any(grepl(cas[[2L]], o, fixed = TRUE)) &&
               !any(grepl("^## |^Ordre des volumes", o)) })
verifier("--brut absent : le message dit comment le regenerer (script officiel avec --brut)",
         any(grepl("Rscript tests/calibration_regime_p_exactes_t8.R --brut FICHIER", lancer_ov(c("--brut", absent_ov)),
                   fixed = TRUE)))

fin_fichier()
