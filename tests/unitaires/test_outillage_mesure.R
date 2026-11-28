###############################################################################
#  tests/unitaires/test_outillage_mesure.R  --  REPRISE, COMBINAISON ET
#  OUTILLAGE D'EXECUTION DES MESURES HORS CI (issue #248)
#
#  Sans calcul de mesure : definitions extraites du script par parse()
#  (jamais execute en mode calcul), sorties de tranche factices ecrites dans
#  tempdir() et combinees par le script lui-meme (--combiner --reduit, sans
#  calcul long), scripts de tests/outillage/ lances sur des dossiers
#  temporaires avec un faux script de mesure. Constats de #248 :
#  (m1) reprise en mode tranche : echantillon regulier de lignes reprises
#       recalculees (lignes_recalcul_reprise()), une ligne interieure y
#       entre ; mode oracle inchange ;
#  (m2) --combiner refuse une p de #119 hors de [0, 1] ou illisible, lue sur
#       le champ brut (invariants_sortie()) ;
#  (j)  --combiner --journal exige une ligne unique "- Sortie <nom> : md5
#       <md5>" de md5 egal a celui du fichier ; controler_md5.sh, meme regle ;
#  (s)  synchroniser_sauvegarde.sh signale un md5 du JOURNAL perime (sortie
#       regeneree ou partielle) ou des lignes multiples, et ne copie pas la
#       sortie ;
#  (l)  lancer_tranches.sh : verrou par sortie, une relance en parallele ne
#       renomme pas une sortie en ecriture ; verrou perime repris ;
#  (o)  --combiner --sortie : ecriture par lot, une erreur en cours
#       d'ecriture (file.copy() rendu defaillant par un profil R) ne laisse
#       aucun fichier.
#  Constats de #309 (tests/puissance_mw_t8.R, sans calcul de mesure) :
#  (p)  --lister : une ligne "nom<TAB>arguments" par sortie, nom et arguments
#       concordants (volet, loi ou plan, cellule, plage --b exacte, sans
#       correspondance de prefixe), chaque (plan, cellule, b) ou (loi, b)
#       couvert une fois et une seule, aux effectifs R du plan complet ;
#  (q)  favorise_xy() (K-300, second complement du 19/10/2026) sur comptes
#       construits : a CEL4 ET a CEL6 au moins un seuil en faveur de X, aucun
#       des quatre couples en faveur de Y ;
#  (r)  eval_k0x() (K0-x) : test exact de Fisher bilateral, seuil 0,025 par
#       cellule, sur comptes construits (175 / 500 : p = 0,0559, tenu).
#  Constats de #378 (tests/calibration_mc_mw_t8.R, sans calcul de mesure) :
#  (t)  K3, explication d'un signal (annotation du 11/10/2026, point 1,
#       amendee) sur oracle et mesures construits : test unique recentre sur
#       la region de rejet realisee de l'oracle (m_r vectorise, controle contre
#       engine_p_mc valeur par valeur ; K beta-binomiale BB(n, m_r + t,
#       N + 1 - m_r - t), Holm strictement sur 13 cles), classes (i), (ii),
#       non explique ; atomes a cheval descriptifs (valeur exacte, masse,
#       queues, decision, credit lisse), detection alignee sur engine_p_mc ;
#       seules les deux cellules du constat (HomogF 0,05 et Runs 0,05,
#       construites ici sous la seule loi N) sont des signaux, les autres
#       restent sans signal ; n du repere de T4 compte par pool
#       (n_cles_verdict()).
#  Constat de la revue finale de S9 (#379, tests/puissance_t8.R, mode
#  --familles, sans calcul de mesure) :
#  (u)  controle_chaine() compare la colonne p_monte_carlo des lignes de
#       engine_table_tests() (p_mc_lignes()) : une p perturbee n'est plus
#       "identique" (l'ancienne ecriture $p_mc lisait NULL des deux cotes et
#       concluait toujours a l'egalite) ; colonne absente des deux cotes :
#       ECHEC, jamais "identique" ; z_boot differents par leurs seuls
#       attributs : ECHEC, jamais "exclusion (boucle)".
#  Complements de #48 (Q-S10-5 (a), tests/puissance_t8.R, mode --familles,
#  sans calcul de mesure) :
#  (v)  code_nature(), releve_s10(), p_famille_sans() (contre un recalcul
#       brut, avec et sans Bartels), taille_bartels() (contre
#       bartels_p_exacte() sur les 120 ordres de T = 5, et tailles de l'avis
#       a T = 8), p_ideal_s10(), tailles_bartels_ok() (garde de longueur) ;
#       controles C1 (dont le compte rapporte des natures exactes a delta* <
#       1 - 1e-6), C2 (par jeu), echantillon commun de C2 (identite entre
#       jeux b par b), C3 (IC a 95 %, effectif), releve et pf0ok
#       (comparaisons a p finie) sur
#       des tableaux bruts construits : cas positif, cas negatif, comparaison
#       vide et colonne absente (Q-79-5).
#  Les tests qui demandent bash (>= 4.3, wait -n) sont sautes, avec
#  message, s'il manque.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_outillage_mesure.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
.tests <- normalizePath(file.path(.dossier, ".."))
RACINE_DEPOT <- normalizePath(file.path(.tests, ".."))
SCRIPT_MW <- file.path(.tests, "calibration_mc_mw_t8.R")
OUTILLAGE <- file.path(.tests, "outillage")
RSCRIPT <- file.path(R.home("bin"), "Rscript")
TMP <- tempfile("outillage248_"); dir.create(TMP)

PID_FOND <- file.path(TMP, "pid_fond.txt")
# Nettoyage garanti (finally), meme si le fichier s'interrompt : si le
# lanceur de fond n'a pas ecrit son BILAN, arret de ce lanceur et du Rscript
# qu'il lance (pid lus dans PID_FOND et dans les verrous encore tenus du
# dossier TMP/lanceur ; un lanceur termine n'est jamais vise, ni un pid
# dont la ligne de commande ne cite pas TMP : il a pu etre recycle),
# attente de leur fin (10 s au plus), puis retrait de TMP.
nettoyer_tmp <- function() {
  b <- Sys.which("bash")
  console <- file.path(TMP, "lanceur1.txt")
  fini <- file.exists(console) && any(grepl("^BILAN", readLines(console, warn = FALSE)))
  if (nzchar(b) && file.exists(PID_FOND) && !fini) {
    pids <- unique(unlist(lapply(c(PID_FOND, Sys.glob(file.path(TMP, "lanceur", "*.verrou", "pid"))), function(f)
      suppressWarnings(readLines(f, warn = FALSE)))))
    pids <- paste(pids[grepl("^[0-9]+$", pids)], collapse = " ")
    if (nzchar(pids)) {
      # seuls les processus vivants dont la ligne de commande cite TMP sont
      # vises (pid recycle par un processus etranger : jamais tue)
      cmd <- sprintf(paste0("v=; for p in %s; do grep -qaF %s /proc/$p/cmdline 2>/dev/null && v=\"$v $p\"; done; ",
                            "[ -z \"$v\" ] && exit 0; kill $v 2>/dev/null; ",
                            "for i in $(seq 100); do a=0; for p in $v; do kill -0 $p 2>/dev/null && a=1; done; [ $a -eq 0 ] && exit 0; sleep 0.1; done"),
                     pids, shQuote(basename(TMP)))
      suppressWarnings(system2(b, c("-c", shQuote(cmd)), stdout = FALSE, stderr = FALSE))
    }
  }
  unlink(TMP, recursive = TRUE)
}

tryCatch({
  # Definitions de premier niveau du script (affectations "nom <- ..."), dans
  # l'ordre du fichier, sans executer le reste.
  # amont : objets que les definitions extraites supposent deja la (ex. NL_MAX
  # lit la reference reserve2 par chemin_reference() de outils_tests.R, R21).
  extraire_defs <- function(f, noms, amont = list()) {
    env <- list2env(amont, parent = globalenv())
    for (e in as.list(parse(f, keep.source = FALSE)))
      if (is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]]) && as.character(e[[2]]) %in% noms) eval(e, env)
    manquants <- setdiff(noms, ls(env))
    if (length(manquants)) stop("definitions absentes du script : ", paste(manquants, collapse = ", "))
    env
  }
  code_de <- function(o) if (is.null(attr(o, "status"))) 0L else as.integer(attr(o, "status"))

  ## --- (m1) echantillon de recalcul a la reprise ------------------------------
  E1 <- extraire_defs(SCRIPT_MW, c("N_ECH_REPRISE_ORACLE", "N_ECH_REPRISE_TRANCHE", "N_ECH_REPRISE", "lignes_recalcul_reprise"))
  lrr <- E1$lignes_recalcul_reprise
  # Regle d'avant #248, mode oracle (reference de non-regression).
  oracle_avant <- function(b_ok) {
    bo <- sort(b_ok)
    unique(c(b_ok[length(b_ok)], bo[unique(round(seq(1, length(bo), length.out = min(50L, length(bo)))))]))
  }
  verifier("(m1) tranche, 3 lignes reprises : toutes recalculees, la ligne interieure b = 2 comprise",
           setequal(lrr(1:3, "tranche"), 1:3))
  verifier("(m1) tranche de 250 lignes : 10 lignes regulierement espacees, premiere et derniere comprises, interieures presentes",
           { x <- lrr(1:250, "tranche"); length(x) == 10L && all(c(1L, 250L) %in% x) && sum(x > 1L & x < 250L) == 8L })
  verifier("(m1) tranche, lignes reprises dans le desordre : la derniere lue est recalculee, echantillon sur les lignes triees",
           { x <- lrr(c(5L, 1L, 9L, 3L), "tranche"); x[1] == 3L && setequal(x, c(1L, 3L, 5L, 9L)) })
  verifier("(m1) oracle : regle d'avant #248 inchangee (1, 7, 50, 51, 20 000 lignes reprises, ordre quelconque)",
           all(vapply(list(1L, 1:7, 1:50, 1:51, 1:20000, c(40L, 2L, 17L, 33L)),
                      function(b) identical(lrr(b, "oracle"), oracle_avant(b)), logical(1))))
  verifier("(m1) sous-mesure N : derniere ligne reprise seule (aucun echantillon)",
           identical(lrr(c(1:40), "sm"), 40L))
  verifier("(m1) aucune ligne reprise : aucun recalcul force",
           identical(lrr(integer(0), "tranche"), integer(0)))
  verifier("(m1) le script calcule B_RECALC_FORCE par lignes_recalcul_reprise(bs[ok], MODE)",
           any(grepl("B_RECALC_FORCE <- lignes_recalcul_reprise(bs[ok], MODE)", readLines(SCRIPT_MW), fixed = TRUE)))

  ## --- (g) controle (graines) : bornes PLAGE_* ecartees, vraie collision conservee (R21, #350) ---
  # Definitions extraites par parse() ; arbre factice dans tempdir() (R/engine.R,
  # tests/*.R, tests/unitaires/*.R) lu par controle_graines(racine = ...).
  EG <- extraire_defs(SCRIPT_MW, c("SCRIPT", "GRAINE_TRI", "GRAINE_BOOT", "GRAINE_ORA", "PAS_LOI", "PAS_LOI_ORA", "IDX_LOI",
                                   "B_MAX_SPEC", "N0_SPEC", "GRAINE_R2", "graine_tri", "graine_boot", "graine_ora", "PLAGES",
                                   "DECALAGE_MAX", "REEMPLOIS_DECLARES", "litteraux_graines", "controle_graines"),
                      amont = list(SEED_LOI_NULLE_SW = SEED_LOI_NULLE_SW))
  for (nm in c("graine_tri", "graine_boot", "graine_ora", "litteraux_graines", "controle_graines")) environment(EG[[nm]]) <- EG
  arbre_graines <- function(engine = "x <- 1", tests = character(0), unit = character(0)) {
    r <- tempfile("graines_"); dir.create(file.path(r, "R"), recursive = TRUE); dir.create(file.path(r, "tests", "unitaires"), recursive = TRUE)
    writeLines(engine, file.path(r, "R", "engine.R"))
    if (length(tests)) writeLines(tests, file.path(r, "tests", "a_t8.R"))
    if (length(unit)) writeLines(unit, file.path(r, "tests", "unitaires", "test_b.R"))
    r
  }
  # Bornes de la plage de #206 : les deux bornes tombent dans [L ; L + 20 000] d'une plage du script ; la ligne PLAGE_206
  # est ecartee, une graine posee ailleurs au meme litteral ne l'est pas. Les litteraux sont CALCULES (sprintf) et non ecrits :
  # ce fichier est lui-meme lu par controle_graines() (tests/unitaires/*.R) et ne doit contenir aucun litteral de graine.
  bo1 <- unname(EG$PLAGES["triangles", 1]); bo2 <- unname(EG$PLAGES["oracle", 2])          # bornes declarees de #206
  g_tri <- EG$GRAINE_TRI + 10000; g_boot <- EG$GRAINE_BOOT; g_ora <- EG$GRAINE_ORA + 50000
  ligne_plage <- sprintf("PLAGE_206 <- c(%.0f, %.0f)", bo1, bo2)
  verifier("(g) litteraux_graines : PLAGE_<nom> <- c(L1, L2) ecartee (espaces, suffixe L, commentaire final)",
           length(EG$litteraux_graines(c(ligne_plage, sprintf("  PLAGE_X<-c( %.0fL ,%.0f )", g_tri, g_boot), sprintf("PLAGE_a1 <- c(%.0f, %.0f) # bornes", g_ora, g_tri)))) == 0L)
  verifier("(g) litteraux_graines : forme non stricte, litteral de plage conserve : '; set.seed', '==', '= L' seul, PLAGE_GRAINE <- L, '=' a la place de '<-', c() a trois termes, graine dans le commentaire",
           identical(EG$litteraux_graines(c(sprintf("PLAGE_X <- c(1, 2); set.seed(%.0f)", g_tri), sprintf("PLAGE_X == %.0f", g_tri), sprintf("  PLAGE_X = %.0f,", g_tri),
                                            sprintf("PLAGE_GRAINE <- %.0f", g_tri), sprintf("PLAGE_X = c(%.0f, %.0f)", g_tri, g_boot),
                                            sprintf("PLAGE_X <- c(%.0f, %.0f, %.0f)", g_tri, g_boot, g_ora), sprintf("PLAGE_X <- c(%.0f, %.0f) # %.0f", bo1, bo2, g_ora))),
                     c(g_tri, g_tri, g_tri, g_tri, g_tri, g_boot, g_tri, g_boot, g_ora, g_ora)))
  verifier("(g) litteraux_graines : un litteral de graine hors affectation PLAGE_ est conserve (suffixe L compris), meme apres une ligne PLAGE_",
           identical(EG$litteraux_graines(c(ligne_plage, sprintf("set.seed(%.0f)", g_tri), sprintf("g <- %.0fL", g_boot), sprintf("x <- PLAGE_206[1] + %.0f", bo1))),
                     c(g_tri, g_boot, bo1)))
  verifier("(g) controle_graines : arbre factice avec seule la ligne PLAGE_206 (bornes de #206) : aucune collision, (graines) OK",
           { r <- arbre_graines(tests = c(ligne_plage, sprintf("GRAINE_TRI <- %.0f", g_ora + 100000)))
             cg <- EG$controle_graines(racine = r); isTRUE(cg$ok) && grepl("touche une plage : aucun ;", cg$txt, fixed = TRUE) })
  verifier("(g) controle_graines : collision factice (graine posee dans une plage, tests/*.R) : (graines) en ECHEC, litteral cite",
           { r <- arbre_graines(tests = c(ligne_plage, sprintf("set.seed(%.0f)", g_tri)))
             cg <- EG$controle_graines(racine = r); isFALSE(cg$ok) && grepl(sprintf("touche une plage : %.0f ;", g_tri), cg$txt, fixed = TRUE) })
  verifier("(g) controle_graines : collision factice dans R/engine.R et dans tests/unitaires/*.R : (graines) en ECHEC",
           { r1 <- arbre_graines(engine = sprintf("seed <- %.0fL", g_boot)); r2 <- arbre_graines(unit = sprintf("s <- %.0f", g_ora))
             isFALSE(EG$controle_graines(racine = r1)$ok) && isFALSE(EG$controle_graines(racine = r2)$ok) })
  verifier("(g) controle_graines : un litteral d'une plage reecrit sur une ligne PLAGE_ n'est PAS une collision, le meme hors PLAGE_ l'est",
           { r1 <- arbre_graines(tests = sprintf("PLAGE_206 <- c(%.0f, %.0f)", g_tri, g_boot)); r2 <- arbre_graines(tests = sprintf("S206 <- c(%.0f, %.0f)", g_tri, g_boot))
             isTRUE(EG$controle_graines(racine = r1)$ok) && isFALSE(EG$controle_graines(racine = r2)$ok) })
  verifier("(g) controle_graines : les trois graines de base de #206 sont ecartees dans puissance_mw_t8.R seul (reemploi declare) ; dans un autre fichier, collision",
           { dir_t <- function(nom) { r <- arbre_graines(); writeLines(sprintf("GRAINE_TRI <- %.0f; GRAINE_BOOT <- %.0f; GRAINE_ORA <- %.0f", EG$GRAINE_TRI, EG$GRAINE_BOOT, EG$GRAINE_ORA),
                                                             file.path(r, "tests", nom)); r }
             isTRUE(EG$controle_graines(racine = dir_t("puissance_mw_t8.R"))$ok) && isFALSE(EG$controle_graines(racine = dir_t("autre_t8.R"))$ok) })
  verifier("(g) controle_graines : dans puissance_mw_t8.R, une autre graine de plage reste une collision",
           { r <- arbre_graines(); writeLines(sprintf("GRAINE_TRI <- %.0f; S <- %.0f", EG$GRAINE_TRI, g_tri), file.path(r, "tests", "puissance_mw_t8.R"))
             isFALSE(EG$controle_graines(racine = r)$ok) })
  verifier("(g) controle_graines sur le depot reel : OK (bornes PLAGE_206 de mesure_calendaire_t8.R ecartees) ; le script ne tolere plus aucun signalement",
           { cg <- EG$controle_graines(racine = RACINE_DEPOT); isTRUE(cg$ok) && !any(grepl("SIGNALEMENT_GRAINES", readLines(SCRIPT_MW), fixed = TRUE)) })

  ## --- Sorties de tranche factices (combinees par le script) --------------------
  E2 <- extraire_defs(SCRIPT_MW, c("NL_MAX", "CLES", "NS", "QUEUE", "COLS_TRANCHE", "CLES_CONTEXTE", "ecart_journal_sortie"),
                      amont = list(chemin_reference = function(nom) file.path(RACINE_DEPOT, "tests", "reference", paste0(nom, ".rds"))))
  EMP <- strrep("ab", 16)
  # Sortie de tranche terminee, INTEGRITE OK, n triangles admis aux p sur la
  # grille ; p119 : valeurs (caractere) de p_agr par ligne ; p_ceff idem.
  factice <- function(f, n = 3L, p_agr = rep("0.5", n), p_ceff = rep("0.5", n)) {
    ctx <- stats::setNames(rep("factice", length(E2$CLES_CONTEXTE)), E2$CLES_CONTEXTE)
    ctx[c("mode", "loi", "essai")] <- c("tranche", "N", "oui")
    ctx[["lignes"]] <- paste(sprintf("ligne %d", seq_len(E2$NL_MAX)), collapse = " ; ")
    ctx[["cle_ligne"]] <- paste(sprintf("%s=%d", E2$CLES, seq_along(E2$CLES)), collapse = " ; ")
    ctx[["empreinte_sc"]] <- sprintf("%s (md5 du fichier entier %s)", EMP, EMP)
    rep_l <- vapply(seq_len(n), function(b) {
      v <- stats::setNames(rep("NA", length(E2$COLS_TRANCHE)), E2$COLS_TRANCHE)
      v[c("b", "statut", "motif", "jd", "brut", "dur_R", "duree", "t_agr", "t_ceff")] <- c(b, "admis", "-", "-", "non", "1.000", "1.000", "0.5", "0.5")
      v[["p_agr"]] <- p_agr[b]; v[["p_ceff"]] <- p_ceff[b]
      v[c("verd_R", "verd_B", "nat_R", "nat_B")] <- c(strrep("O", E2$NL_MAX), "-", strrep("m", E2$NL_MAX), "-")
      for (s in E2$CLES) v[paste0(c("obs:", "pR:", "eR:", "BR:", "mR:", "mB:"), s)] <- c("1", "0.5", "0.01", "999", "-", "-")
      paste(c("REP", v), collapse = "\t")
    }, "")
    l <- c("PARAMETRES\tmode=tranche;loi=N;B=999;factice", sprintf("TRANCHE\t1\t%d\tredresse", n),
           sprintf("CONTEXTE\t%s\t%s", names(ctx), ctx), paste0("CLES\t", paste(sprintf("%s=%s", E2$CLES, E2$QUEUE), collapse = "\t")),
           paste0("COLS\t", paste(E2$COLS_TRANCHE, collapse = "\t")), rep_l, "",
           "DUREE\t1.000\t2.000", "INTEGRITE\tOK", sprintf("NLIG\t%d", n), sprintf("FIN\t%d", n))
    con <- file(f, open = "wb"); writeLines(l, con); close(con)
    unname(tools::md5sum(f))
  }
  dossier_factice <- function(nom, ...) {
    d <- file.path(TMP, nom); dir.create(d)
    m <- factice(file.path(d, "tranche-N-0001-0003.txt"), ...)
    list(d = d, nom = "tranche-N-0001-0003.txt", md5 = m)
  }
  journal <- function(f, lignes) {
    writeLines(c("# JOURNAL factice", "- Debit : factice", sprintf("- Empreinte sans commentaires : %s", EMP), lignes), f)
    f
  }
  combiner <- function(args, profil = NULL) {
    ancien <- setwd(RACINE_DEPOT); on.exit(setwd(ancien))
    if (!is.null(profil)) {
      avant <- Sys.getenv("R_PROFILE_USER", unset = NA)
      Sys.setenv(R_PROFILE_USER = profil)
      on.exit(if (is.na(avant)) Sys.unsetenv("R_PROFILE_USER") else Sys.setenv(R_PROFILE_USER = avant), add = TRUE)
    }
    suppressWarnings(system2(RSCRIPT, c(shQuote(SCRIPT_MW), "--combiner", args), stdout = TRUE, stderr = TRUE))
  }

  F0 <- dossier_factice("ok")
  o <- combiner(c(shQuote(F0$d), "--reduit"))
  verifier("Sortie factice conforme : combinee sans refus (--combiner --reduit, code 0)",
           code_de(o) == 0L && !any(grepl("REFUS", o, fixed = TRUE)))

  ## --- (m2) p de #119 hors de [0, 1] --------------------------------------------
  for (cas in list(list(nom = "p_agr = 1.5", p_agr = c("0.5", "1.5", "0.5"), col = "p_agr"),
                   list(nom = "p_ceff = -0.25", p_ceff = c("0.5", "0.5", "-0.25"), col = "p_ceff"),
                   list(nom = "p_agr = Inf", p_agr = c("Inf", "0.5", "0.5"), col = "p_agr"),
                   # valeurs corrompues non numeriques : as.numeric() en
                   # ferait NA, lues avant toute conversion (revue finale)
                   list(nom = "p_agr = 0,7", p_agr = c("0.5", "0,7", "0.5"), col = "p_agr"),
                   list(nom = "p_ceff = 1.5x", p_ceff = c("0.5", "1.5x", "0.5"), col = "p_ceff"),
                   list(nom = "p_agr = abc", p_agr = c("0.5", "0.5", "abc"), col = "p_agr"),
                   list(nom = "p_agr = NaN", p_agr = c("0.5", "NaN", "0.5"), col = "p_agr"))) {
    Fm <- do.call(dossier_factice, c(list(nom = paste0("m2_", make.names(cas$nom))), cas[intersect(names(cas), c("p_agr", "p_ceff"))]))
    o <- combiner(c(shQuote(Fm$d), "--reduit"))
    verifier(sprintf("(m2) ligne interieure a %s : --combiner refuse (code 1), invariant qui nomme la colonne", cas$nom),
             code_de(o) == 1L && any(grepl(sprintf("p hors de [0, 1] ou illisible (%s)", cas$col), o, fixed = TRUE)))
  }
  verifier("(m2) p_agr = 0 et 1 (bornes), NA (marqueur d'absence) ; p_ceff 1e-05 et 7.0041235189596963e-10 (forme %.17g) : admises",
           { Fb <- dossier_factice("m2_bornes", p_agr = c("0", "1", "NA"), p_ceff = c("1e-05", "7.0041235189596963e-10", "0.5"))
             code_de(combiner(c(shQuote(Fb$d), "--reduit"))) == 0L })

  ## --- (j) ligne du JOURNAL d'une sortie ------------------------------------------
  ej <- E2$ecart_journal_sortie
  L_OK <- sprintf("- Sortie %s : md5 %s, terminee, INTEGRITE OK, synchronisee 2026-10-11T00:00:00Z", F0$nom, F0$md5)
  FAUX <- strrep("0", 32)
  verifier("(j) ecart_journal_sortie() : ligne unique au md5 du fichier, conforme (avec ou sans suite)",
           is.null(ej(c("x", L_OK), F0$nom, F0$md5)) && is.null(ej(sprintf("- Sortie %s : md5 %s", F0$nom, F0$md5), F0$nom, F0$md5)))
  verifier("(j) ecart_journal_sortie() : md5 du fichier cite ailleurs, ligne de la sortie a un autre md5 : refus",
           grepl("different de celui du fichier",
                 ej(c(sprintf("- Sortie %s : md5 %s", F0$nom, FAUX), sprintf("note : %s %s", F0$nom, F0$md5)), F0$nom, F0$md5)))
  verifier("(j) ecart_journal_sortie() : deux lignes de la sortie (meme md5), refus ; aucune ligne, refus",
           grepl("^2 ligne", ej(c(L_OK, L_OK), F0$nom, F0$md5)) &&
             grepl("^0 ligne", ej(sprintf("  %s", L_OK), F0$nom, F0$md5)) &&
             grepl("^0 ligne", ej(sprintf("- Sortie %s : md5 %s0", F0$nom, F0$md5), F0$nom, F0$md5)))
  verifier("(j) ecart_journal_sortie() : une sortie au nom prefixe d'une autre n'est pas confondue",
           grepl("^0 ligne", ej(sprintf("- Sortie %s.bak : md5 %s", F0$nom, F0$md5), F0$nom, F0$md5)))
  # Chaque JOURNAL de mesure #206 versionne (tous, sans dependre de leur
  # ordre ni de leur nombre de sorties) : au moins une ligne "- Sortie", et
  # chacune conforme (une seule ligne par sortie).
  verifier("(j) JOURNAL(aux) de mesure #206 versionne(s) (docs/tableaux) : au moins une ligne \"- Sortie\", toutes conformes",
           { fj <- list.files(file.path(RACINE_DEPOT, "docs", "tableaux"), pattern = "issue206-journal-mesure\\.md$", full.names = TRUE)
             length(fj) >= 1L && all(vapply(fj, function(f) {
               jl <- readLines(f, warn = FALSE, encoding = "UTF-8")
               m <- Filter(length, regmatches(jl, regexec("^- Sortie (\\S+) : md5 ([0-9a-f]{32})", jl)))
               length(m) >= 1L && all(vapply(m, function(x) is.null(ej(jl, x[2], x[3])), logical(1)))
             }, logical(1))) })
  J_OK <- journal(file.path(TMP, "J_ok.md"), L_OK)
  J_AILLEURS <- journal(file.path(TMP, "J_ailleurs.md"), c(sprintf("- Sortie %s : md5 %s", F0$nom, FAUX), sprintf("note : %s %s", F0$nom, F0$md5)))
  J_DOUBLE <- journal(file.path(TMP, "J_double.md"), c(L_OK, L_OK))
  verifier("(j) --combiner --journal, ligne conforme : accepte (code 0)",
           code_de(combiner(c(shQuote(F0$d), "--reduit", "--journal", shQuote(J_OK)))) == 0L)
  verifier("(j) --combiner --journal, md5 cite hors de la ligne de la sortie, ligne a un autre md5 : refus (code 1)",
           { o <- combiner(c(shQuote(F0$d), "--reduit", "--journal", shQuote(J_AILLEURS)))
             code_de(o) == 1L && any(grepl("different de celui du fichier", o, fixed = TRUE)) })
  verifier("(j) --combiner --journal, ligne de la sortie en double : refus (code 1)",
           { o <- combiner(c(shQuote(F0$d), "--reduit", "--journal", shQuote(J_DOUBLE)))
             code_de(o) == 1L && any(grepl("2 ligne(s) \"- Sortie", o, fixed = TRUE)) })

  ## --- (o) --combiner --sortie : ecriture par lot --------------------------------
  fichiers_lot <- function(d) list.files(d, all.files = TRUE, no.. = TRUE)
  OUT1 <- file.path(TMP, "sortie_ok"); dir.create(OUT1); BRUT1 <- file.path(TMP, "brut_ok.tsv")
  o <- combiner(c(shQuote(F0$d), "--reduit", "--journal", shQuote(J_OK), "--sortie", shQuote(OUT1), "--brut", shQuote(BRUT1)))
  verifier("(o) --sortie et --brut sans erreur : cinq fichiers ecrits, copie brute ecrite, aucun temporaire restant",
           { f <- fichiers_lot(OUT1)
             code_de(o) == 0L && length(f) == 5L && all(grepl("^[0-9]{8}-issue(206|119)-", f)) && file.exists(BRUT1) &&
               !any(grepl("^\\.lot248-", fichiers_lot(TMP))) })
  verifier("(o) copie brute et fichier brut de --sortie identiques (md5), journal de la combinaison qui les cite",
           { fb <- file.path(OUT1, grep("calibration-mw-brut\\.tsv$", fichiers_lot(OUT1), value = TRUE))
             jc <- readLines(file.path(OUT1, grep("journal-combinaison\\.md$", fichiers_lot(OUT1), value = TRUE)), warn = FALSE)
             identical(unname(tools::md5sum(fb)), unname(tools::md5sum(BRUT1))) &&
               any(grepl(unname(tools::md5sum(fb)), jc, fixed = TRUE)) })
  # Profil R qui rend file.copy() defaillant pour la copie du JOURNAL (5e
  # fichier du lot, apres la copie --brut, la copie brute de --sortie et deux
  # tableaux).
  PROFIL <- file.path(TMP, "profil_echec.R")
  writeLines(c("local({", "  fc <- base::file.copy",
               "  assign(\"file.copy\", function(from, to, ...) if (any(grepl(\"journal-mesure\", to, fixed = TRUE))) FALSE else fc(from, to, ...),",
               "         envir = globalenv())", "})"), PROFIL)
  OUT2 <- file.path(TMP, "sortie_echec"); dir.create(OUT2); D_BRUT2 <- file.path(TMP, "brut_echec"); dir.create(D_BRUT2)
  BRUT2 <- file.path(D_BRUT2, "brut.tsv")
  o <- combiner(c(shQuote(F0$d), "--reduit", "--journal", shQuote(J_OK), "--sortie", shQuote(OUT2), "--brut", shQuote(BRUT2)), profil = PROFIL)
  verifier("(o) erreur en cours d'ecriture (copie du JOURNAL refusee) : refus (code 1) qui annonce l'annulation",
           code_de(o) == 1L && any(grepl("ecriture par lot annulee", o, fixed = TRUE)) && any(grepl("journal-mesure", o, fixed = TRUE)))
  verifier("(o) erreur en cours d'ecriture : aucun fichier dans --sortie ni a cote de --brut (ni cible, ni temporaire)",
           length(fichiers_lot(OUT2)) == 0L && length(fichiers_lot(D_BRUT2)) == 0L)

  ## --- Scripts shell de tests/outillage/ ------------------------------------------
  # Sous Windows, Sys.which("bash") peut trouver le bash de WSL (System32),
  # qui ne voit ni les chemins Windows ni Rscript : seul un bash Git Bash ou
  # MSYS (uname -s commencant par MINGW ou MSYS) est retenu, sinon saut.
  BASH <- Sys.which("bash")
  BASH_OK <- nzchar(BASH) && {
    v <- suppressWarnings(system2(BASH, c("-c", shQuote("echo ${BASH_VERSINFO[0]} ${BASH_VERSINFO[1]}")), stdout = TRUE, stderr = FALSE))
    v <- suppressWarnings(as.integer(strsplit(v[1], " ")[[1]]))
    length(v) == 2L && !anyNA(v) && (v[1] > 4L || (v[1] == 4L && v[2] >= 3L))
  } && {
    .Platform$OS.type != "windows" || {
      u <- suppressWarnings(system2(BASH, c("-c", shQuote("uname -s")), stdout = TRUE, stderr = FALSE))
      length(u) >= 1L && grepl("^(MINGW|MSYS)", u[1])
    }
  }
  sh <- function(script, args) {
    o <- suppressWarnings(system2(BASH, c(shQuote(file.path(OUTILLAGE, script)), args), stdout = TRUE, stderr = TRUE))
    list(o = o, code = code_de(o))
  }
  ecrire_sortie <- function(f, corps) { con <- file(f, open = "wb"); writeLines(c(corps, "INTEGRITE\tOK", "FIN\t1"), con); close(con) }
  if (BASH_OK) {
    ## (s) synchroniseur, essai a blanc (-n : aucune commande git)
    DS <- file.path(TMP, "sync"); WS <- file.path(TMP, "sync_wt"); dir.create(DS); dir.create(WS)
    writeLines("# JOURNAL", file.path(DS, "JOURNAL.md"))
    fs <- file.path(DS, "tranche-N-0001-0001.txt"); ecrire_sortie(fs, "REP\t1")
    m_av <- unname(tools::md5sum(fs))
    args_s <- c("-d", shQuote(DS), "-w", shQuote(WS), "-b", "claude/sauvegarde-test", "-c", "s", "-n")
    r1 <- sh("synchroniser_sauvegarde.sh", args_s)
    verifier("(s) premier passage : ligne du JOURNAL ajoutee, copie conforme (code 0)",
             r1$code == 0L && any(grepl(sprintf("^- Sortie tranche-N-0001-0001.txt : md5 %s, terminee", m_av), readLines(file.path(DS, "JOURNAL.md")))) &&
               identical(unname(tools::md5sum(file.path(WS, "s", "tranche-N-0001-0001.txt"))), m_av))
    ecrire_sortie(fs, "REP\t1 regeneree")
    r2 <- sh("synchroniser_sauvegarde.sh", args_s)
    verifier("(s) sortie regeneree apres synchronisation : PERIME signale (md5 du JOURNAL et du fichier), code 1",
             r2$code == 1L && any(grepl(sprintf("PERIME tranche-N-0001-0001.txt : JOURNAL %s, fichier %s", m_av, unname(tools::md5sum(fs))), r2$o, fixed = TRUE)))
    verifier("(s) sortie regeneree : copie de la sauvegarde inchangee (celle que cite le JOURNAL), JOURNAL inchange",
             identical(unname(tools::md5sum(file.path(WS, "s", "tranche-N-0001-0001.txt"))), m_av) &&
               sum(grepl("^- Sortie tranche-N-0001-0001.txt", readLines(file.path(DS, "JOURNAL.md")))) == 1L)
    # Sortie citee au JOURNAL, retiree puis relancee : partielle (sans FIN).
    con <- file(fs, open = "wb"); writeLines(c("PARAMETRES\tfaux", "COLS\tb"), con); close(con)
    r3s <- sh("synchroniser_sauvegarde.sh", args_s)
    verifier("(s) sortie citee au JOURNAL, relancee et encore partielle : PERIME signale, code 1",
             r3s$code == 1L && any(grepl(sprintf("PERIME tranche-N-0001-0001.txt : JOURNAL %s, fichier %s (sortie partielle", m_av, unname(tools::md5sum(fs))), r3s$o, fixed = TRUE)))
    verifier("(s) sortie partielle : la copie terminee de la sauvegarde n'est pas ecrasee, JOURNAL inchange",
             identical(unname(tools::md5sum(file.path(WS, "s", "tranche-N-0001-0001.txt"))), m_av) &&
               sum(grepl("^- Sortie tranche-N-0001-0001.txt", readLines(file.path(DS, "JOURNAL.md")))) == 1L)
    # Deux lignes identiques pour une sortie : meme regle que controler_md5.sh
    # et --combiner --journal (une ligne et une seule).
    DS2 <- file.path(TMP, "sync2"); WS2 <- file.path(TMP, "sync2_wt"); dir.create(DS2); dir.create(WS2)
    fs2 <- file.path(DS2, "a.txt"); ecrire_sortie(fs2, "REP\t1"); m2s <- unname(tools::md5sum(fs2))
    writeLines(c("# JOURNAL", rep(sprintf("- Sortie a.txt : md5 %s", m2s), 2)), file.path(DS2, "JOURNAL.md"))
    r4s <- sh("synchroniser_sauvegarde.sh", c("-d", shQuote(DS2), "-w", shQuote(WS2), "-b", "claude/sauvegarde-test", "-c", "s", "-n"))
    verifier("(s) deux lignes identiques \"- Sortie a.txt : md5 <md5>\" au JOURNAL : LIGNES MULTIPLES signale, sortie non copiee, code 1",
             r4s$code == 1L && any(grepl("LIGNES MULTIPLES a.txt : 2 lignes", r4s$o, fixed = TRUE)) &&
               !file.exists(file.path(WS2, "s", "a.txt")))

    ## (j) controler_md5.sh, meme regle que --combiner --journal
    DC <- file.path(TMP, "cmd5"); dir.create(DC)
    fc <- file.path(DC, "a.txt"); ecrire_sortie(fc, "REP\t1"); mc <- unname(tools::md5sum(fc))
    jc <- function(nom, l) { f <- file.path(TMP, nom); con <- file(f, open = "wb"); writeLines(l, con, sep = ""); close(con); f }
    cas_c <- list(list(nom = "ligne conforme", l = sprintf("- Sortie a.txt : md5 %s, terminee\n", mc), code = 0L, motif = "aucun ecart"),
                  list(nom = "ligne conforme, fin de ligne CRLF", l = sprintf("- Sortie a.txt : md5 %s\r\n", mc), code = 0L, motif = "aucun ecart"),
                  list(nom = "deux lignes de meme md5", l = rep(sprintf("- Sortie a.txt : md5 %s\n", mc), 2), code = 1L, motif = "LIGNES MULTIPLES a.txt"),
                  list(nom = "md5 cite hors debut de ligne", l = sprintf("note : - Sortie a.txt : md5 %s\n", mc), code = 1L, motif = "ABSENTE DU JOURNAL a.txt"),
                  list(nom = "md5 different", l = sprintf("- Sortie a.txt : md5 %s\n", FAUX), code = 1L, motif = "DIFFERENTE a.txt"))
    for (k in seq_along(cas_c)) {
      x <- cas_c[[k]]
      r <- sh("controler_md5.sh", c("-d", shQuote(DC), "-j", shQuote(jc(sprintf("Jc%d.md", k), x$l))))
      verifier(sprintf("(j) controler_md5.sh, %s : code %d", x$nom, x$code), r$code == x$code && any(grepl(x$motif, r$o, fixed = TRUE)))
    }

    ## (l) lanceur : relance en parallele, verrou perime
    FAUX_R <- file.path(TMP, "faux_mesure.R")
    writeLines(c("a <- commandArgs(trailingOnly = TRUE)", "f <- a[match(\"--sortie-tranche\", a) + 1L]",
                 "con <- file(f, open = \"wb\")", "writeLines(c(\"PARAMETRES\\tfaux\", \"COLS\\tb\"), con); flush(con)",
                 "Sys.sleep(if (file.exists(file.path(dirname(f), \"RAPIDE\"))) 0 else 4)",
                 "writeLines(c(\"REP\\t1\", \"INTEGRITE\\tOK\", \"NLIG\\t1\", \"FIN\\t1\"), con); close(con)"), FAUX_R)
    PLAN <- file.path(TMP, "plan.txt"); writeLines("tranche-N-0001-0001.txt\t--loi N --b 1:1 --pools redresse", PLAN)
    DL <- file.path(TMP, "lanceur"); dir.create(DL)
    sortie_l <- file.path(DL, "tranche-N-0001-0001.txt")
    args_l <- c("-p", shQuote(PLAN), "-d", shQuote(DL), "-s", shQuote(FAUX_R))
    CONSOLE1 <- file.path(TMP, "lanceur1.txt")
    # Lanceur de fond : son pid (celui du bash, que exec conserve) est ecrit
    # dans PID_FOND, pour l'arreter au nettoyage si le test s'interrompt.
    system2(BASH, c("-c", shQuote("echo $$ > \"$1\"; shift; exec bash \"$@\""), "_", shQuote(PID_FOND),
                    shQuote(file.path(OUTILLAGE, "lancer_tranches.sh")), args_l), stdout = CONSOLE1, stderr = CONSOLE1, wait = FALSE)
    t_lim <- Sys.time() + 20
    while (!file.exists(sortie_l) && Sys.time() < t_lim) Sys.sleep(0.1)
    r2 <- sh("lancer_tranches.sh", args_l)
    partiels_pendant <- grep("partiel", list.files(DL), value = TRUE)
    t_lim <- Sys.time() + 30
    while (!(file.exists(CONSOLE1) && any(grepl("^BILAN", readLines(CONSOLE1, warn = FALSE)))) && Sys.time() < t_lim) Sys.sleep(0.2)
    c1 <- readLines(CONSOLE1, warn = FALSE)
    verifier("(l) relance en parallele : la sortie en ecriture est sautee sans renommage (aucun .partielN), code 1 (non terminee)",
             r2$code == 1L && any(grepl("en cours dans un autre lanceur", r2$o, fixed = TRUE)) && !length(partiels_pendant))
    verifier("(l) premier lanceur : sortie terminee a son nom, INTEGRITE OK, verrou rendu, aucun .partielN",
             any(grepl("BILAN : toutes les sorties du plan sont terminees, INTEGRITE OK", c1, fixed = TRUE)) &&
               identical(utils::tail(readLines(sortie_l), 1L), "FIN\t1") && !dir.exists(paste0(sortie_l, ".verrou")) &&
               !length(grep("partiel", list.files(DL), value = TRUE)) && !dir.exists(file.path(DL, ".lanceur.mutex")))
    # Verrou perime : pid d'un processus termine, sortie partielle en place.
    DP <- file.path(TMP, "lanceur_perime"); dir.create(file.path(DP, "tranche-N-0001-0001.txt.verrou"), recursive = TRUE)
    writeLines("", file.path(DP, "RAPIDE"))
    pid_mort <- suppressWarnings(system2(BASH, c("-c", shQuote("echo $$")), stdout = TRUE))
    writeLines(pid_mort, file.path(DP, "tranche-N-0001-0001.txt.verrou", "pid"))
    writeLines(c("PARAMETRES\tfaux", "COLS\tb"), file.path(DP, "tranche-N-0001-0001.txt"))
    r3 <- sh("lancer_tranches.sh", c("-p", shQuote(PLAN), "-d", shQuote(DP), "-s", shQuote(FAUX_R)))
    verifier("(l) verrou perime (pid inactif) : signale, retire et repris ; partielle renommee puis reprise ; code 0",
             r3$code == 0L && any(grepl("verrou perime", r3$o, fixed = TRUE)) &&
               file.exists(file.path(DP, "tranche-N-0001-0001.txt.partiel1")) &&
               !dir.exists(file.path(DP, "tranche-N-0001-0001.txt.verrou")))
  } else {
    cat("  [saute] scripts de tests/outillage/ : bash >= 4.3 introuvable\n")
  }

  ## --- (p) puissance_mw_t8.R : plan des tranches (--lister), format du lanceur ----
  # Sans calcul : --lister n'ecrit rien et rend une ligne "nom<TAB>arguments"
  # par sortie (format de tests/outillage/lancer_tranches.sh). Plan complet de
  # #309 : volet A N 2 000, E 2 000, A 1 000 ; volet B P1 (13 cellules), P2
  # (6), P3 (3) aux R de la specification ; cinq oracles ; tranches de 250
  # triangles au plus. Pour chaque ligne, les arguments sont reconstruits a
  # partir du NOM (volet, loi ou plan, cellule, plage b1:b2) et compares par
  # identical() (une correspondance de prefixe, 1:250 contre 1:2500, echoue).
  SCRIPT_309 <- file.path(.tests, "puissance_mw_t8.R")
  pl309 <- suppressWarnings(system2(RSCRIPT, c(shQuote(SCRIPT_309), "--lister"), stdout = TRUE, stderr = TRUE))
  nm309 <- sub("\t.*$", "", pl309); ar309 <- sub("^[^\t]*\t", "", pl309)
  verifier("(p) --lister : une ligne \"nom<TAB>arguments\" par sortie, noms uniques et de la forme attendue (va-, vb-, ora-), code 0",
           is.null(attr(pl309, "status")) && all(grepl("\t", pl309)) && !anyDuplicated(nm309) &&
             all(grepl("^(va-[NEA]-[0-9]{4}-[0-9]{4}|vb-P[123]-[A-Za-z0-9]+-[0-9]{4}-[0-9]{4}|ora-(A-[NEA]|B-P[23]))\\.txt$", nm309)))
  args_attendus <- function(nm) {
    m <- regmatches(nm, regexec("^va-([NEA])-([0-9]{4})-([0-9]{4})\\.txt$", nm))[[1]]
    if (length(m)) return(sprintf("--volet A --loi %s --b %d:%d", m[2], as.integer(m[3]), as.integer(m[4])))
    m <- regmatches(nm, regexec("^vb-(P[123])-([A-Za-z0-9]+)-([0-9]{4})-([0-9]{4})\\.txt$", nm))[[1]]
    if (length(m)) return(sprintf("--volet B --plan %s --cellule %s --b %d:%d", m[2], m[3], as.integer(m[4]), as.integer(m[5])))
    m <- regmatches(nm, regexec("^ora-A-([NEA])\\.txt$", nm))[[1]]
    if (length(m)) return(sprintf("--oracle --volet A --loi %s", m[2]))
    m <- regmatches(nm, regexec("^ora-B-(P[23])\\.txt$", nm))[[1]]
    if (length(m)) return(sprintf("--oracle --volet B --plan %s", m[2]))
    NA_character_
  }
  verifier("(p) --lister : arguments identiques (identical(), plage --b exacte) a ceux reconstruits du nom, pour chacune des lignes",
           identical(unname(ar309), unname(vapply(nm309, args_attendus, ""))))
  # Couverture : jeu (loi du volet A, ou plan.cellule du volet B) -> effectif R attendu de la specification.
  R_attendu <- c(`A-N` = 2000L, `A-E` = 2000L, `A-A` = 1000L,
                 `P1-H0` = 1000L, `P1-CST20` = 1000L, `P1-EXP2` = 1000L, `P1-CEL4` = 1000L, `P1-CEL6` = 1000L,
                 `P1-CST10` = 500L, `P1-EXP0` = 500L, `P1-DFI` = 500L, `P1-CAL7` = 500L, `P1-CAL4` = 500L, `P1-DCAL` = 500L,
                 `P1-LIG` = 500L, `P1-CELx4` = 500L,
                 `P2-H0` = 1000L, `P2-CST20` = 1000L, `P2-EXP2` = 1000L, `P2-CST10` = 500L, `P2-EXP0` = 500L, `P2-DFI` = 500L,
                 `P3-H0` = 1000L, `P3-CST20` = 1000L, `P3-DFI` = 500L)
  tr309 <- grepl("^v[ab]-", nm309)
  jeu309 <- vapply(nm309[tr309], function(nm) {
    m <- regmatches(nm, regexec("^v[ab]-(.*)-[0-9]{4}-[0-9]{4}\\.txt$", nm))[[1]][2]
    if (startsWith(nm, "va-")) paste0("A-", m) else m }, "")
  bb309 <- do.call(rbind, lapply(regmatches(nm309[tr309], regexec("-([0-9]{4})-([0-9]{4})\\.txt$", nm309[tr309])), function(m) as.integer(m[2:3])))
  couv309 <- tapply(seq_along(jeu309), jeu309, function(i) sort(unlist(lapply(i, function(k) seq.int(bb309[k, 1], bb309[k, 2])))))
  verifier("(p) --lister : tranches de 250 triangles au plus ; chaque (plan, cellule, b) et (loi, b) couvert une fois et une seule, 1..R aux effectifs de la specification (25 jeux, 5 000 + 16 000 triangles) ; cinq oracles",
           all(bb309[, 2] - bb309[, 1] + 1L <= 250L) && setequal(names(couv309), names(R_attendu)) &&
             all(vapply(names(R_attendu), function(k) identical(as.integer(couv309[[k]]), seq_len(R_attendu[[k]])), logical(1))) &&
             sum(R_attendu[startsWith(names(R_attendu), "A-")]) == 5000L && sum(R_attendu[!startsWith(names(R_attendu), "A-")]) == 16000L &&
             sum(grepl("^ora-", nm309)) == 5L)

  ## --- (q) et (r) puissance_mw_t8.R : lectures de K-300 et de K0-x sur des comptes construits ---
  # Definitions extraites du script par parse() (jamais execute) : favorise_xy()
  # (second complement du 19/10/2026 : a CEL4 ET a CEL6 au moins un seuil donne
  # un McNemar exact < 0,05 en faveur de X, et aucun des quatre couples ne le
  # donne en faveur de Y) et eval_k0x() (Fisher bilateral, seuil 0,025 par cellule).
  E309 <- extraire_defs(SCRIPT_309, c("SEUILS", "IA", "CLASSES", "D_IC", "PUBLIE_K0X", "N_PUBLIE_K0X", "SEUIL_K0X", "num", "fmt_p", "ic_cp",
                                      "txt_ic", "txt_lec", "lecture", "cellule", "mcnemar", "mc_paire", "adm_de", "dec", "couples_paire",
                                      "favorise_xy", "eval_k0x"))
  # n triangles ; p_x, p_y : p_mc de X et de Y ; deux groupes discordants : k_x triangles ou seul X rejette a a (p = 0,03),
  # k_y ou seul Y rejette, le reste a 0,5.
  jeu_q <- function(n, k_x, k_y, p_rej = 0.03) {
    px <- py <- rep(0.5, n); px[seq_len(k_x)] <- p_rej; py[k_x + seq_len(k_y)] <- p_rej
    data.frame(statut = "admis", `p:MinP4` = px, `p:MinP` = py, check.names = FALSE, stringsAsFactors = FALSE)
  }
  ds309 <- function(c4_10, c4_05, c6_10, c6_05) {   # chaque argument : c(k_x, k_y)
    mk <- function(a, b) { x <- jeu_q(120, a[1], a[2], 0.03); y <- jeu_q(120, b[1], b[2], 0.08)
      # seuil 0,10 : p = 0,08 rejette a 0,10 et pas a 0,05 ; seuil 0,05 : p = 0,03 rejette aux deux
      rbind(y[, c("statut", "p:MinP4", "p:MinP")], x[, c("statut", "p:MinP4", "p:MinP")]) }
    list(tr = list(`B-P1.CEL4` = mk(c4_05, c4_10), `B-P1.CEL6` = mk(c6_05, c6_10)))
  }
  fav309 <- E309$favorise_xy
  environment(fav309) <- E309
  # MinP4 favorise a CEL4 aux deux seuils et a CEL6 au seuil 0,10 : favorise
  verifier("(q) favorise_xy : X favorise a CEL4 et a CEL6 (au moins un seuil chacune), Y jamais : TRUE",
           isTRUE(fav309(ds309(c(30, 2), c(30, 2), c(30, 2), c(0, 0)), "MinP4", "MinP")$ok))
  # Scenario de l'audit : X favorise a CEL4 au seuil 0,10 seulement, rien a CEL6 : FALSE
  verifier("(q) favorise_xy : X favorise a CEL4 / 0,10 seulement (rien a CEL6) : FALSE (MinP retenu)",
           isFALSE(fav309(ds309(c(30, 2), c(0, 0), c(0, 0), c(0, 0)), "MinP4", "MinP")$ok))
  # Un couple en faveur de Y suffit a empecher : FALSE
  # X reste favorise a CEL4 (0,10 et 0,05) et a CEL6 (0,10 : 62 contre 32) ; seul le couple CEL6 / 0,05 (2 contre 30) est en faveur de Y.
  verifier("(q) favorise_xy : sans le couple en faveur de Y, X est favorise (TRUE) ; avec le seul couple CEL6 / 0,05 en faveur de Y : FALSE",
           isTRUE(fav309(ds309(c(30, 2), c(30, 2), c(60, 2), c(0, 0)), "MinP4", "MinP")$ok) &&
             isFALSE(fav309(ds309(c(30, 2), c(30, 2), c(60, 2), c(2, 30)), "MinP4", "MinP")$ok))
  # k0x : 175 / 500 contre 401 / 1000 : Fisher p = 0,0559 >= 0,025, tenu ; 120 / 500 : p << 0,025, non tenu
  k0x309 <- E309$eval_k0x
  environment(k0x309) <- E309
  d_k0x <- function(k7, k4) { m <- function(k) data.frame(statut = "admis", `p:Calendrier` = c(rep(0.05, k), rep(0.5, 500 - k)), check.names = FALSE, stringsAsFactors = FALSE)
    list(tr = list(`B-P1.CAL7` = m(k7), `B-P1.CAL4` = m(k4))) }
  r1 <- k0x309(d_k0x(175L, 160L)); r2 <- k0x309(d_k0x(120L, 160L))
  verifier("(r) eval_k0x : CAL7 175 / 500 et CAL4 160 / 500 : Fisher p = 0,0559 et 1, K0-x tenu",
           isTRUE(r1$ok) && abs(r1$r[[1]]$p - 0.0559) < 5e-5 && abs(r1$r[[2]]$p - 1) < 1e-12)
  verifier("(r) eval_k0x : CAL7 120 / 500 : p < 0,025, K0-x non tenu",
           isFALSE(r2$ok) && r2$r[[1]]$p < 0.025)

  ## --- (s) puissance_mw_t8.R : catalogue lu et statistiques au moteur actuel (R22, #369) ---
  # Definitions extraites par parse() (jamais executees en mode calcul) et
  # confrontees au MW_CATALOGUE_MC REEL du moteur charge : sens attendus (controle
  # (b) du script, faux depuis #300 par la cle Grubbs), statistiques sans doublon
  # (MinP4 est cle du moteur ET candidat), temoin Grubbs hors catalogue, ligne
  # PenteIntra de T7 redondante avec PenteRel depuis #307.
  E369 <- extraire_defs(SCRIPT_309, c("SENS_SPEC", "CLES", "NS", "QUEUE", "CAND", "QUEUE_CAND", "CAND_INJ", "TEMOIN", "QUEUE_TEMOIN",
                                      "STATS_B", "STATS_A", "QUEUE_ALL", "TEM_A", "NS_B", "STATS_FJ", "ENT_GRUBBS"))
  verifier("(s) puissance_mw_t8.R : SENS_SPEC = les treize cles et les sens du MW_CATALOGUE_MC du moteur charge (MinP4 bas, pas de Grubbs)",
           E369$NS == 13L && setequal(names(E369$SENS_SPEC), names(MW_CATALOGUE_MC)) &&
             identical(unname(E369$SENS_SPEC), unname(vapply(names(E369$SENS_SPEC), function(k) MW_CATALOGUE_MC[[k]]$queue, ""))) &&
             "MinP4" %in% names(E369$SENS_SPEC) && !("Grubbs" %in% names(E369$SENS_SPEC)))
  verifier("(s) puissance_mw_t8.R : STATS_B (19) sans doublon, QUEUE_ALL de memes noms dans le meme ordre, MinP4 et Grubbs une fois ; STATS_A sans doublon et incluse dans STATS_B",
           E369$NS_B == 19L && !anyDuplicated(E369$STATS_B) && identical(names(E369$QUEUE_ALL), E369$STATS_B) &&
             sum(E369$STATS_B == "MinP4") == 1L && sum(E369$STATS_B == "Grubbs") == 1L &&
             !anyDuplicated(E369$STATS_A) && all(E369$STATS_A %in% E369$STATS_B) && length(E369$STATS_A) == 8L)
  verifier("(s) puissance_mw_t8.R : temoin Grubbs absent du catalogue, de queue haute, seul temoin de K0-t ; candidat MinP4 de meme sens que la cle du moteur ; candidats injectes = candidats hors cles",
           !("Grubbs" %in% names(MW_CATALOGUE_MC)) && identical(E369$TEMOIN, "Grubbs") && identical(E369$TEM_A, "Grubbs") &&
             identical(E369$ENT_GRUBBS$queue, "haut") && identical(E369$QUEUE_TEMOIN[["Grubbs"]], "haut") &&
             identical(E369$QUEUE_CAND[["MinP4"]], MW_CATALOGUE_MC$MinP4$queue) &&
             setequal(E369$CAND_INJ, setdiff(E369$CAND, names(MW_CATALOGUE_MC))) && !("MinP4" %in% E369$CAND_INJ))
  verifier("(s) puissance_mw_t8.R : T7 (STATS_FJ) sans la ligne PenteIntra, redondante avec PenteRel depuis #307",
           "PenteRel" %in% E369$STATS_FJ && !("PenteIntra" %in% E369$STATS_FJ) && !anyDuplicated(E369$STATS_FJ) &&
             all(E369$STATS_FJ %in% E369$STATS_B))

  ## --- (t) calibration_mc_mw_t8.R : K3, signal explique par (i) ou (ii) (#378) ---
  # Definitions extraites par parse() (jamais executees en mode calcul), sur un
  # oracle et des mesures construits qui reprennent les nombres du constat :
  # N0 = 20 000, n = 2 000 ; E Runs, atome -1,2010 de masse 0,01755, queue
  # basse 0,0077 avant l'atome et 0,02525 avec (seuil 0,025 par queue).
  E378 <- extraire_defs(SCRIPT_MW, c("NS", "CLES", "QUEUE", "LOIS", "IA", "SEUILS", "NIVEAU_HOLM", "D_IC", "CLASSES_K3", "num", "fmt_p",
                                     "lib_ia", "lib_cle", "ic_cp", "txt_ic", "ligne_md", "entete_md", "pop", "p_oracle", "atome_cheval",
                                     "txt_atome", "classer_k3", "temoins", "etat_k3", "txt_cel_k3", "tableau_t3", "mat_p", "SEUIL_K4", "etat_k3_k4", "n_cles_verdict", "tableau_t4", "p_betabinom", "m_rejet_oracle", "p_oracle_region"))
  N0_378 <- 20000L; n_378 <- 2000L
  S_runs <- c(seq(-4, -3, length.out = 154), rep(-1.2010, 351), seq(-1, 3, length.out = N0_378 - 505L))
  at <- E378$atome_cheval(S_runs, "deux", 0.05)
  verifier("(t) atome_cheval : Runs bilateral a 0,05 : un atome, basse, valeur -1,2010, masse 0,01755, queues 0,0077 et 0,02525, non rejete par l'oracle",
           nrow(at) == 1L && at$cote == "basse" && proche(at$valeur, -1.2010, rel = 1e-12) && proche(at$masse, 0.01755, rel = 1e-12) &&
             proche(at$avant, 0.0077, rel = 1e-12) && proche(at$avec, 0.02525, rel = 1e-12) && grepl("^non rejet", at$decision))
  verifier("(t) atome_cheval : meme oracle a 0,10 (seuil 0,05 par queue, au-dessus de 0,02525) : aucun atome a cheval",
           nrow(E378$atome_cheval(S_runs, "deux", 0.10)) == 0L)
  verifier("(t) atome_cheval : statistique continue (valeurs toutes distinctes) : aucun atome, meme si une valeur franchit le seuil",
           nrow(E378$atome_cheval(seq(0, 1, length.out = N0_378), "haut", 0.05)) == 0L &&
             nrow(E378$atome_cheval(seq(0, 1, length.out = N0_378), "deux", 0.05)) == 0L)
  # Atome en queue haute : 900 valeurs distinctes au-dessus de l'atome (queue 0,045 avant l'atome),
  # atome de 351 valeurs (queue 0,06255 avec l'atome) : encadre le seuil 0,05.
  S_haut <- c(seq(0, 1, length.out = N0_378 - 1251L), rep(5, 351), seq(6, 7, length.out = 900L))
  ah <- E378$atome_cheval(S_haut, "haut", 0.05)
  verifier("(t) atome_cheval : queue haute, atome (masse 0,01755) entre les queues 0,045 et 0,06255 : un atome haute, non rejete par l'oracle",
           nrow(ah) == 1L && ah$cote == "haute" && proche(ah$avant, 0.045, rel = 1e-12) && proche(ah$avec, 0.06255, rel = 1e-12) &&
             grepl("^non rejet", ah$decision))
  verifier("(t) atome_cheval : atome tout entier d'un meme cote du seuil (queue avec l'atome 0,02525 < 0,05 en unilateral bas) : aucun",
           nrow(E378$atome_cheval(S_runs, "bas", 0.10)) == 0L)
  verifier("(t) atome_cheval : valeurs non finies ecartees (queues sur les statistiques finies) ; oracle sans valeur finie : table vide",
           nrow(E378$atome_cheval(c(S_runs, rep(NA_real_, 500)), "deux", 0.05)) == 1L && nrow(E378$atome_cheval(rep(NA_real_, 10), "deux", 0.05)) == 0L)

  # Valeur exacte de l'atome : une valeur non representable en 15 chiffres (table() la
  # reecrivait en texte) en queue basse. Avec table(), la valeur lue est decalee,
  # l'atome sort de sa propre queue dans engine_p_mc() et la decision affichee est fausse.
  u378 <- (2:7 - 4.5) / sqrt(1.75)
  S_exact <- c(rep(-1, 300), rep(u378[4], 400), seq(5, 6, length.out = 9300))
  ae <- E378$atome_cheval(S_exact, "bas", 0.05)
  verifier("(t) atome_cheval : valeur exacte (non representable en 15 chiffres), queue basse : valeur identique a l'atome, decision = celle d'engine_p_mc (p = 0,0701 : non rejete)",
           nrow(ae) == 1L && identical(ae$valeur, u378[4]) && proche(ae$masse, 0.04, rel = 1e-12) && proche(ae$avant, 0.03, rel = 1e-12) &&
             proche(ae$avec, 0.07, rel = 1e-12) && proche(engine_p_mc(S_exact, u378[4], "bas")$p_mc, 0.0701, rel = 1e-3) && grepl("^non rejet", ae$decision))
  # Deux doubles distincts de meme ecriture a 15 chiffres ne sont pas fusionnes : deux valeurs isolees
  # (effectif 1 chacune, donc aucune n'est un atome) ; fusionnees (effectif 2), elles seraient un atome
  # a cheval (499 valeurs avant, seuil (N + 1) a = 500,05).
  x1 <- 1 / 3; x2 <- x1 + 5.55e-17
  verifier("(t) atome_cheval : deux doubles distincts de meme ecriture a 15 chiffres restent deux valeurs isolees (pas de fusion en un atome a cheval)",
           x1 != x2 && as.character(x1) == as.character(x2) &&
             nrow(E378$atome_cheval(c(rep(-1, 499), x1, x2, seq(5, 6, length.out = 9499)), "bas", 0.05)) == 0L)
  # Detection alignee sur engine_p_mc() : p de la valeur juste avant l'atome (1 + avant) / (N + 1) < a_t
  # <= (1 + avec) / (N + 1) = p de l'atome. N = 20 000, a = 0,05 (unilateral) : (N + 1) a = 1 000,05.
  # avant = 998, atome de 2 : avec = 1 000, p = 1 001 / 20 001 >= 0,05 (non rejete), 999 / 20 001 < 0,05 : a cheval
  # (l'ancien critere avant < a N < avec disait non, 1 000 < 1 000 est faux). avant = 999, atome de 2 : a cheval.
  # avant = 1 000 : la valeur juste avant (p = 1 001 / 20 001 = 0,05005) n'est pas rejetee : pas a cheval.
  ch <- function(avant, cnt = 2L) E378$atome_cheval(c(seq(-2, -1, length.out = avant), rep(0.5, cnt), seq(5, 6, length.out = 20000L - avant - cnt)), "bas", 0.05)
  verifier("(t) atome_cheval : alignement sur engine_p_mc, N = 20 000 : avant = 998 (avec = 1 000) et 999 (avec = 1 001) a cheval ; avant = 1 000 et 997 (avec = 999) non",
           nrow(ch(998L)) == 1L && nrow(ch(999L)) == 1L && nrow(ch(1000L)) == 0L && nrow(ch(997L)) == 0L &&
             # p de l'atome et de la valeur juste avant, lues a engine_p_mc : de part et d'autre de 0,05
             { S <- c(seq(-2, -1, length.out = 998), rep(0.5, 2), seq(5, 6, length.out = 19000L))
               engine_p_mc(S, 0.5, "bas")$p_mc >= 0.05 && engine_p_mc(S, -1, "bas")$p_mc < 0.05 })

  # Credit lisse des atomes de l'oracle Runs a deux atomes (S_runs2, calquee sur l'oracle E reel :
  # atome bas 351 valeurs, atome haut 672 valeurs, 432 valeurs isolees au-dessus) : masse x pbinom(c_t, N, avec).
  S_runs2 <- c(seq(-4, -3, length.out = 154), rep(-1.2010, 351), seq(-1, 2, length.out = N0_378 - 505L - 672L - 432L),
               rep(2.4019, 672), seq(3, 4, length.out = 432L))
  a2 <- E378$atome_cheval(S_runs2, "deux", 0.05)
  verifier("(t) atome_cheval : credit lisse = masse x pbinom(c2, N, queue avec l'atome) : atome bas ~ 0,0071, atome haut ~ 0",
           nrow(a2) == 2L && identical(a2$cote, c("basse", "haute")) &&
             proche(a2$credit[1], 0.01755 * stats::pbinom(499, N0_378, 0.02525), rel = 1e-9) && abs(a2$credit[1] - 0.0071) < 5e-4 && a2$credit[2] < 1e-9)
  # Denominateur du credit : n_tot = triangles oracle admis (comme taille_lissee()), non N finies.
  verifier("(t) atome_cheval : credit lisse divise par n_tot (triangles oracle admis, 20 200) et non par N (20 000 finies) : 351/20200 x pbinom(499, 20000, 0,02525)",
           { ac <- E378$atome_cheval(c(S_runs2, rep(NA_real_, 200)), "deux", 0.05, n_tot = 20200)
             proche(ac$credit[1], 351 / 20200 * stats::pbinom(499, 20000, 0.02525), rel = 1e-9) })
  # m_r : region de rejet realisee de l'oracle, vectorise (findInterval).
  S_cont <- seq(0, 1, length.out = N0_378)
  c1 <- function(a, N = N0_378) ceiling(round(a * (N + 1), 9)) - 2; c2 <- function(a, N = N0_378) ceiling(round(a * (N + 1) / 2, 9)) - 2
  verifier("(t) m_rejet_oracle : oracle continu : unilateral m_r = c1 (999 a 0,05, 1 999 a 0,10), bilateral m_r = 2 c2 (998 a 0,05, 1 998 a 0,10)",
           all(vapply(c(0.05, 0.10), function(a) E378$m_rejet_oracle(S_cont, "haut", a) == c1(a) && E378$m_rejet_oracle(S_cont, "bas", a) == c1(a) &&
                        E378$m_rejet_oracle(S_cont, "deux", a) == 2 * c2(a), TRUE)) &&
             c1(0.05) == 999 && 2 * c2(0.05) == 998 && c1(0.10) == 1999 && 2 * c2(0.10) == 1998)
  S_ex <- rep(c(-2, -1, 0, 1, 2), times = c(6, 30, 200, 40, 24))
  verifier("(t) m_rejet_oracle : identique a engine_p_mc appele valeur par valeur sur un petit oracle a ex aequo (3 sens, 3 seuils)",
           all(vapply(c("bas", "haut", "deux"), function(q) all(vapply(c(0.05, 0.10, 0.20), function(a)
             E378$m_rejet_oracle(S_ex, q, a) == sum(vapply(S_ex, function(v) isTRUE(engine_p_mc(S_ex, v, q)$p_mc < a), TRUE)), TRUE)), TRUE)))
  verifier("(t) m_rejet_oracle : oracle Runs construit : S_runs (queue haute continue) m_r = 154 + 499 = 653 ; S_runs2 (queue haute a atome, 432 valeurs isolees au-dessus) m_r = 154 + 432 = 586 ; valeurs non finies ecartees",
           E378$m_rejet_oracle(S_runs, "deux", 0.05) == 154 + 499 && E378$m_rejet_oracle(S_runs2, "deux", 0.05) == 154 + 432 &&
             E378$m_rejet_oracle(c(S_runs2, NA_real_, Inf), "deux", 0.05) == 586 && is.na(E378$m_rejet_oracle(rep(1, 100), "haut", 0.05)))
  verifier("(t) p_betabinom : BB(2000, 1000, 19001), k = 71 : p bilaterale 0,003441249 a 1e-8 pres ; p_oracle_region (m_r = 999, N = 20 000, t = 1) donne la meme valeur ; garde b <= 0 : p absente",
           abs(E378$p_betabinom(71L, 2000L, 1000, 19001) - 0.003441249) < 1e-8 && abs(E378$p_oracle_region(71L, 2000L, 999, N0_378, 1) - 0.003441249) < 1e-8 &&
             is.na(E378$p_oracle_region(5L, 2000L, 20000, N0_378, 2)) && is.na(E378$p_oracle_region(5L, 2000L, NA_real_, N0_378, 1)) &&
             all(vapply(c(0L, 2000L), function(k) { p <- E378$p_oracle_region(k, 2000L, 999, N0_378, 1); is.finite(p) && p >= 0 && p <= 1 }, TRUE)))

  # Mesures construites : toutes les cles au taux attendu (aucun signal), sauf HomogF (k variable,
  # taille 0,04996, S continue) et Runs (k = 44, taille 0,03639, S_runs2, m_r = 586) ; rejet =
  # observation hors de l'echantillon oracle d'un cote. degenere : cle dont l'oracle est constant.
  fabrique <- function(k05, taille05, loi = "N", degenere = character(0)) {
    OR <- list(); D <- data.frame(statut = rep("admis", n_378), brut = "non", stringsAsFactors = FALSE)
    for (s in E378$CLES) {
      S0 <- if (s %in% degenere) rep(1, N0_378) else if (s == "Runs") S_runs2 else seq(0, 1, length.out = N0_378)
      k <- if (s %in% names(k05)) k05[[s]] else 100L
      tl <- if (s %in% names(taille05)) taille05[[s]] else 0.05
      OR[[s]] <- list(n_adm = N0_378, S0 = S0, taille_or = c(k / n_378, tl))
      q <- E378$QUEUE[[s]]
      ext <- if (q == "haut") max(S0) + 1 else min(S0) - 1
      neutre <- if (q == "haut") min(S0) else if (q == "bas") max(S0) else stats::median(S0)
      D[[paste0("obs:", s)]] <- c(rep(ext, k), rep(neutre, n_378 - k))
      D[[paste0("pR:", s)]] <- 0.5
    }
    list(DS = list(tr = stats::setNames(list(D), loi)), OR = stats::setNames(list(OR), loi))
  }
  # HomogF k = 72 : (i) ; k = 71 (cellule du constat, N HomogF 0,05) : non expliquee.
  m <- fabrique(c(HomogF = 72L, Runs = 44L), c(HomogF = 0.04996, Runs = 0.03639))
  TM <- E378$temoins(m$DS, m$OR)
  sel <- function(s, ia, T = TM) T[T$s == s & T$ia == ia, ]
  verifier("(t) temoins : HomogF k = 72 : binomial significatif apres Holm, p Holm beta-binomiale >= 0,05, sans atome, classe (i)",
           { x <- sel("HomogF", "a05"); x$p_holm < 0.05 && x$p_holm_part >= 0.05 && x$m_r == 999 && x$n_atomes == 0L && x$classe == "(i)" })
  m71 <- fabrique(c(HomogF = 71L, Runs = 44L), c(HomogF = 0.04996, Runs = 0.03639))
  TM71 <- E378$temoins(m71$DS, m71$OR)
  verifier("(t) temoins : N HomogF 0,05 (k = 71) : m_r = 999, p beta-binomiale 0,003441249, p Holm = 13 p = 0,04473624 < 0,05 : non expliquee",
           { x <- sel("HomogF", "a05", TM71); x$p_holm < 0.05 && x$m_r == 999 && abs(x$p_part - 0.003441249) < 1e-8 &&
               abs(x$p_holm_part - 13 * 0.003441249) < 1e-7 && x$n_atomes == 0L && x$classe == "non expliqu\u00e9" })
  verifier("(t) temoins : N Runs 0,05 : m_r = 586, deux atomes a cheval, signal explique (p Holm beta-binomiale >= 0,05), classe (ii)",
           { x <- sel("Runs", "a05"); x$p_holm < 0.05 && x$m_r == 586 && x$n_atomes == 2L && x$p_holm_part >= 0.05 && x$classe == "(ii)" &&
               grepl("-1,2010", x$atome, fixed = TRUE) })
  verifier("(t) temoins : aucune autre cellule ne change : les 24 autres (cle, seuil) sont sans signal (tiret) ; 2 signaux au total, expliques",
           sum(TM$classe == "\u2014") == 24L && sum(TM$classe %in% c("(i)", "(ii)")) == 2L && !any(TM$classe == "non expliqu\u00e9") &&
             nrow(E378$etat_k3(TM)$signaux) == 2L && nrow(E378$etat_k3(TM)$non_expliques) == 0L && nrow(E378$etat_k3(TM)$expliques) == 2L)
  # Signaux non expliques : tau_or loin de la region de rejet realisee.
  m2 <- fabrique(c(HomogF = 30L, Runs = 10L), c(HomogF = 0.04996, Runs = 0.03639))
  TM2 <- E378$temoins(m2$DS, m2$OR)
  verifier("(t) temoins : HomogF k = 30 et Runs k = 10 (loin de la region de rejet realisee) : non expliques",
           { e <- E378$etat_k3(TM2); nrow(e$non_expliques) >= 2L && all(c("HomogF", "Runs") %in% e$non_expliques$s[e$non_expliques$ia == "a05"]) &&
               sel("HomogF", "a05", TM2)$classe == "non expliqu\u00e9" && sel("Runs", "a05", TM2)$classe == "non expliqu\u00e9" })
  # Ecart positif significatif : non explique (le test est bilateral sur la region realisee).
  m3 <- fabrique(c(Runs = 110L), c(Runs = 0.03639))
  TM3 <- E378$temoins(m3$DS, m3$OR)
  verifier("(t) temoins : Runs k = 110 (tau_or 0,055 > taille 0,03639, ecart positif significatif) : non explique, meme avec atomes a cheval",
           { x <- sel("Runs", "a05", TM3); x$p_holm < 0.05 && x$ecart > 0 && x$n_atomes == 2L && x$p_holm_part < 0.05 && x$classe == "non expliqu\u00e9" })
  # Holm strictement sur 13 : une p absente (oracle constant, m_r absent) ne fait pas descendre le multiplicateur.
  md <- fabrique(c(HomogF = 71L, Runs = 44L), c(HomogF = 0.04996, Runs = 0.03639), degenere = "ExpVar")
  TMd <- E378$temoins(md$DS, md$OR)
  verifier("(t) temoins : une cle a oracle constant (p beta-binomiale absente) : Holm reste sur 13, p Holm de HomogF = 13 p (et non 12 p)",
           { x <- sel("HomogF", "a05", TMd); is.na(sel("ExpVar", "a05", TMd)$p_part) && abs(x$p_holm_part - 13 * x$p_part) < 1e-12 })
  # n_adm transmis a atome_cheval() par temoins() : oracle Runs de 20 200 triangles admis dont 200 statistiques non finies.
  mn <- fabrique(c(HomogF = 72L, Runs = 44L), c(HomogF = 0.04996, Runs = 0.03639))
  mn$OR$N$Runs$S0 <- c(S_runs2, rep(NA_real_, 200)); mn$OR$N$Runs$n_adm <- N0_378 + 200L
  TMn <- E378$temoins(mn$DS, mn$OR)
  cr_adm <- E378$num(351 / 20200 * stats::pbinom(499, N0_378, 0.02525), 5)
  cr_fin <- E378$num(351 / N0_378 * stats::pbinom(499, N0_378, 0.02525), 5)
  verifier("(t) temoins : n_adm de l'oracle transmis au credit lisse (Runs, 200 non finies, n_adm 20 200) : 351/20200 x pbinom(499, 20000, 0,02525), et non 351/N",
           { at <- sel("Runs", "a05", TMn)$atome
             cr_adm != cr_fin && grepl(sprintf("atome basse -1,2010 (masse 0,01755 ; queue 0,00770 avant l'atome, 0,02525 avec ; non rejet\u00e9 par l'oracle ; cr\u00e9dit liss\u00e9 %s)", cr_adm), at, fixed = TRUE) })
  verifier("(t) classer_k3 : sans signal (tiret) ; signal expliqu\u00e9 (p Holm >= 0,05) : (i) sans atome, (ii) avec atome a cheval ; p Holm < 0,05 ou absente : non explique",
           identical(E378$classer_k3(c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE), c(0.01, 0.06, 0.04, 0.06, NA, 0.06), c(0L, 0L, 0L, 2L, 0L, 1L)),
                     c("\u2014", "(i)", "non expliqu\u00e9", "(ii)", "non expliqu\u00e9", "(ii)")))
  verifier("(t) tableau_t3 : cle a oracle constant (m_r non fini) : tiret dans la colonne m_r, jamais 'NA'",
           !any(grepl("| NA |", E378$tableau_t3(TMd), fixed = TRUE)))
  t3 <- E378$tableau_t3(TM)
  verifier("(t) tableau_t3 : colonnes m_r et K3, ligne N Runs 0,05 en (ii), N HomogF 0,05 en (i), liste descriptive des atomes avec valeur -1,2010, masse et credit lisse",
           any(grepl("^\\| N \\| 0,05 \\| Runs \\(deux\\) .*\\| 586 \\| .*\\| \\(ii\\) \\|$", t3)) && any(grepl("^\\| N \\| 0,05 \\| HomogF \\(haut\\) .*\\| 999 \\| .*\\| \\(i\\) \\|$", t3)) &&
             any(grepl("atome basse -1,2010 (masse 0,01755", t3, fixed = TRUE)) && any(grepl("cr\u00e9dit liss\u00e9 0,0071", t3, fixed = TRUE)) &&
             any(grepl("Atomes \u00e0 cheval sur le seuil", t3, fixed = TRUE)))
  verifier("(t) etat_k3_k4 (Phi0) : signaux tous expliques : pas de defaut, K3 'signal explique par (i) ou (ii)' ; signaux non expliques : defaut",
           { a <- E378$etat_k3_k4(m$DS, TM); b <- E378$etat_k3_k4(m2$DS, TM2)
             !a$defaut && grepl("signal expliqu\u00e9 par (i) ou (ii)", a$txt, fixed = TRUE) &&
               b$defaut && grepl("non expliqu\u00e9(s)", b$txt, fixed = TRUE) })
  # n du repere de T4 : par pool. 3 cles ; pool redresse : verdicts aux positions 1 et 2 ; pool brut
  # (triangle brut == "oui" seul) : verdict a la position 3 seulement (compte sur les deux pools : 3).
  DS4 <- list(cle_ligne = c(Calendrier = 1L, CorrDev = 2L, BP = 3L), lignes = c("l1", "l2", "l3"),
              tr = list(N = data.frame(statut = c("admis", "admis"), brut = c("oui", "non"), verd_R = c("OOI", "OII"), verd_B = c("IIA", "-"),
                                       stringsAsFactors = FALSE)))
  for (s in E378$CLES) for (ch in c("pR", "eR", "pB", "eB")) DS4$tr$N[[paste0(ch, ":", s)]] <- 0.5
  verifier("(t) n_cles_verdict : n compte par pool (redresse 2, brut 1), et non sur les deux pools confondus (3)",
           E378$n_cles_verdict(DS4, "redresse") == 2L && E378$n_cles_verdict(DS4, "brut") == 1L)
  t4 <- E378$tableau_t4(DS4)
  verifier("(t) tableau_t4 : le repere 1 - (1 - alpha)^n cite n par pool (redresse n = 2 : 0,1900 ; brut n = 1 : 0,1000)",
           any(grepl("pool redress\u00e9 : n = 2, 0,1900 ; pool brut : n = 1, 0,1000", t4, fixed = TRUE)))
  verifier("(t) calibration_mc_mw_t8.R : Pi0 et Phi0 ne lisent plus que les signaux non expliques (etat_k3)",
           { l <- readLines(SCRIPT_MW); any(grepl("pi0 <- (!is.null(e3) && nrow(e3$non_expliques) > 0) || k4_def", l, fixed = TRUE)) &&
               any(grepl("def3 <- !is.null(e3) && nrow(e3$non_expliques) > 0", l, fixed = TRUE)) })

  ## --- (u) puissance_t8.R --familles : controle_chaine() lit p_monte_carlo (#379) ---
  # Definitions extraites par parse() (jamais executees) ; chaine(),
  # lignes_tests() et engine_table_tests() remplaces par des substituts sur
  # des lignes construites (data.frame d'une ligne par cle, comme
  # lignes_tests()) : aucun calcul de moteur.
  ligne_u <- function(p, col = "p_monte_carlo") { d <- data.frame(test = "t", p_exacte = NA_real_); d[[col]] <- p; d }
  lignes_u <- function(p, col = "p_monte_carlo") stats::setNames(lapply(p, ligne_u, col = col), names(p))
  P_U <- c(Runs = 0.25, supF = 0.5, Grubbs = NA_real_)
  Z_U <- matrix(c(0.1, 0.2, 0.3, 0.4), 2)
  ch_u <- function(lignes, z = Z_U, var = "V1") function(x, y, g, B) list(lignes = lignes, boucle = list(z_boot = z), p_mc_regime = list(variante = var))
  res_u <- function(lignes, z = Z_U, var = "V1") list(tab = lignes, bootstrap = list(z_boot = z, p_mc_regime = list(variante = var)))
  EU <- extraire_defs(file.path(.tests, "puissance_t8.R"), c("p_mc_lignes", "controle_chaine"),
                      amont = list(LIG_B = names(P_U), OPT_B = 99, lignes_tests = identity, engine_table_tests = function(res) res$tab))
  cc_u <- function(l_ch, l_re, z_ch = Z_U, z_re = Z_U) {
    EU$chaine <- ch_u(l_ch, z_ch)
    EU$controle_chaine(list(x = 1), NULL, NULL, res_u(l_re, z_re))
  }
  p_pert <- P_U; p_pert[["supF"]] <- 0.5 + 1e-12
  verifier("(u) p_mc_lignes : colonne p_monte_carlo des lignes de LIG_B, NA compris, dans l'ordre des cles",
           identical(EU$p_mc_lignes(lignes_u(P_U), names(P_U)), P_U))
  verifier("(u) p_mc_lignes : colonne absente (nom p_mc), ligne absente ou valeur de longueur 0 : stop(), jamais un vecteur",
           inherits(tryCatch(EU$p_mc_lignes(lignes_u(P_U, col = "p_mc"), names(P_U)), error = function(e) e), "error") &&
             inherits(tryCatch(EU$p_mc_lignes(lignes_u(P_U)[1:2], names(P_U)), error = function(e) e), "error") &&
             inherits(tryCatch(EU$p_mc_lignes(list(Runs = data.frame(p_monte_carlo = numeric(0))), "Runs"), error = function(e) e), "error"))
  verifier("(u) controle_chaine : p_mc identiques des deux cotes (NA compris) : identique",
           identical(cc_u(lignes_u(P_U), lignes_u(P_U)), "identique"))
  verifier("(u) controle_chaine : une p perturbee (supF + 1e-12), z_boot identiques, V1 : ECHEC qui cite supF, jamais identique",
           { r <- cc_u(lignes_u(p_pert), lignes_u(P_U)); startsWith(r, "ECHEC : p_mc differentes") && grepl("supF", r, fixed = TRUE) })
  verifier("(u) ancienne ecriture ($p_mc) sur les memes lignes perturbees : NULL des deux cotes, 'identique' a tort (temoin du defaut)",
           { a <- lignes_u(p_pert); b <- lignes_u(P_U)
             all(vapply(names(P_U), function(k) identical(a[[k]]$p_mc, b[[k]]$p_mc), logical(1))) && is.null(a$supF$p_mc) })
  verifier("(u) controle_chaine : colonne p_monte_carlo absente des deux cotes : ECHEC, jamais identique",
           startsWith(cc_u(lignes_u(P_U, col = "p_mc"), lignes_u(P_U, col = "p_mc")), "ECHEC"))
  # (rownames seuls ou attribut ajoute : zm[i, ] et za[i, ] restent identiques, aucune ligne
  # differente ; des noms de colonnes feraient differer toutes les lignes et ne passeraient
  # pas par la garde "sans ligne differente" de controle_chaine())
  MSG_U_ATTR <- "ECHEC : z_boot differents sans ligne differente"
  verifier("(u) controle_chaine : p perturbee et z_boot differents par leurs seuls rownames : ECHEC de la garde 'sans ligne differente', jamais exclusion (boucle)",
           { z2 <- Z_U; rownames(z2) <- c("r1", "r2")
             !identical(Z_U, z2) && identical(which(vapply(1:2, function(i) !identical(Z_U[i, ], z2[i, ]), logical(1))), integer(0)) &&
               startsWith(cc_u(lignes_u(p_pert), lignes_u(P_U), z_re = z2), MSG_U_ATTR) })
  verifier("(u) controle_chaine : p perturbee et z_boot differents par un attribut ajoute : ECHEC de la garde 'sans ligne differente', jamais exclusion (boucle)",
           { z2 <- Z_U; attr(z2, "etiquette") <- "x"
             !identical(Z_U, z2) && startsWith(cc_u(lignes_u(p_pert), lignes_u(P_U), z_re = z2), MSG_U_ATTR) })
  verifier("(u) controle_chaine : p perturbee, ligne 2 de z_boot finie cote chaine et entierement NA cote moteur : exclusion (boucle)",
           { z2 <- Z_U; z2[2, ] <- NA_real_; identical(cc_u(lignes_u(p_pert), lignes_u(P_U), z_re = z2), "exclusion (boucle)") })
  # ($p_mc_regime, liste du moteur et de la chaine, reste lu : motif borne au nom p_mc)
  verifier("(u) puissance_t8.R : plus aucun acces $p_mc a une ligne de engine_table_tests() dans controle_chaine()",
           { b <- paste(deparse(EU$controle_chaine), collapse = "\n"); !grepl("\\$p_mc([^_[:alnum:]]|$)", b) && grepl("p_mc_lignes(", b, fixed = TRUE) })

  ## --- (v) puissance_t8.R --familles : complements de #48 (Q-S10-5 (a)) --------
  # Definitions extraites par parse() (jamais executees) ; tableaux bruts et
  # lignes de usp_tests() construits ; aucune replication de mesure. Chaque
  # controle : cas positif, cas negatif, comparaison vide et colonne absente.
  EV <- extraire_defs(file.path(.tests, "puissance_t8.R"),
                      c("SEUILS_FAM", "CLES_S10", "LIG_S10", "FAM_S10", "RETIRE_S10", "PID_S10", "TAILLE_BARTELS_AVIS",
                        "num", "ic_cp", "txt_ic", "f17", "champ_tsv", "num_tsv", "fk_champ", "fk_num", "fk_membres",
                        "code_nature", "releve_s10", "p_famille_sans", "p_ideal_s10", "taille_bartels", "rejets_ligne",
                        "rejets_pid", "rejets_sans", "tailles_bartels_ok", "controle_c1", "ic_contient", "controle_c2", "controle_pid_communs", "controle_c3",
                        "controle_releve_s10", "controle_pf0ok"))
  verifier("(v) code_nature : exacte, V1, V3b (NATURE_MC_REGIME_INTERIEUR), NA ; tout autre libelle : inconnue",
           identical(vapply(list("exacte", "Monte-Carlo (bootstrap parametrique)", NATURE_MC_REGIME_INTERIEUR, NA_character_,
                                 "Monte-Carlo (bootstrap de residus)", NULL), EV$code_nature, ""),
                     c("exacte", "V1", "V3b", "NA", "inconnue", "NA")))
  # Lignes de usp_tests() construites (champs lus par releve_s10()).
  lig_v <- function(mc, var = "principale", p = 0.25, nat = "exacte", ver = "OK", inop = FALSE)
    list(mc_nom = mc, variante = var, p_retenue = p, nature_p = nat, verdict = ver, inoperant = inop)
  rv <- EV$releve_s10(list(lig_v("DW", p = 0.1 + 1e-17), lig_v("Bartels", p = NA_real_, nat = NA_character_, ver = "INFO", inop = TRUE),
                           lig_v("Runs", var = "secondaire"), lig_v("LB2"), lig_v("LB2", nat = "Monte-Carlo (bootstrap parametrique)")),
                      c("DW", "Bartels", "Runs", "LB2"))
  verifier("(v) releve_s10 : p retenue en %.17g, nature, verdict, inoperant ; ligne non principale : absente ; deux lignes principales : multiple",
           identical(unname(rv[c("pr:DW", "nat:DW", "ver:DW", "inop:DW")]), c(sprintf("%.17g", 0.1 + 1e-17), "exacte", "OK", "0")) &&
             identical(unname(rv[c("pr:Bartels", "nat:Bartels", "ver:Bartels", "inop:Bartels")]), c("NA", "NA", "INFO", "1")) &&
             identical(unname(rv[c("ver:Runs", "pr:Runs")]), c("absente", "NA")) && identical(unname(rv[["ver:LB2"]]), "multiple"))

  # p_famille_sans() contre un recalcul brut (boucles, sans findInterval()) :
  # famille E. de trois membres (DW, Runs, Bartels, queues lues au catalogue),
  # 60 replications, plus un membre de la famille F. (hors de E., dans LC).
  set.seed(4801)
  mb_v <- c("DW", "Runs", "Bartels", "Smirnov")
  S_v <- matrix(round(stats::rnorm(60 * 4), 1), 60, 4, dimnames = list(NULL, mb_v))
  S_v[3, "Bartels"] <- NA_real_; S_v[7, "DW"] <- NA_real_
  obs_v <- stats::setNames(as.list(c(0.3, -0.4, 1.1, 0.2)), mb_v)
  boot_v <- list(stats_boot = S_v, stats_obs = obs_v)
  ligf_v <- function(mc, fam) list(type = "test", variante = "principale", sens = "ne pas rejeter", mc_nom = mc, p_mc = 0.5,
                                   fonction = "f", famille = fam)
  lignes_v <- list(ligf_v("DW", "E. x"), ligf_v("Runs", "E. x"), ligf_v("Bartels", "E. x"), ligf_v("Smirnov", "F. x"))
  fam_v <- c("E.", "F.", PREFIXE_LECTURE_CONJOINTE)
  brut_v <- function(m) {
    X <- S_v[stats::complete.cases(S_v[, m, drop = FALSE]), m, drop = FALSE]
    A <- rbind(unlist(obs_v[m]), X); N <- nrow(A)
    a <- sapply(seq_along(m), function(j) vapply(A[, j], function(x) {
      hi <- sum(A[, j] >= x); lo <- sum(A[, j] <= x)
      switch(USP_CATALOGUE_MC[[m[j]]]$queue, haut = hi, bas = lo, deux = min(2 * min(hi, lo), N))
    }, 1))
    mm <- apply(a, 1, min); sum(mm <= mm[1]) / N
  }
  verifier("(v) p_famille_sans : sans retrait, avec Bartels retire (E. et LC), egale au recalcul brut ; un seul membre restant ou B effectif < 50 : NA",
           { pE <- EV$p_famille_sans(lignes_v, boot_v, USP_CATALOGUE_MC, fam_v, "E.", character(0))
             pE0 <- EV$p_famille_sans(lignes_v, boot_v, USP_CATALOGUE_MC, fam_v, "E.", "Bartels")
             pL0 <- EV$p_famille_sans(lignes_v, boot_v, USP_CATALOGUE_MC, fam_v, PREFIXE_LECTURE_CONJOINTE, "Bartels")
             b_court <- list(stats_boot = S_v[1:40, ], stats_obs = obs_v)
             isTRUE(all.equal(pE, brut_v(c("DW", "Runs", "Bartels")), tolerance = 0)) &&
               isTRUE(all.equal(pE0, brut_v(c("DW", "Runs")), tolerance = 0)) &&
               isTRUE(all.equal(pL0, brut_v(c("DW", "Runs", "Smirnov")), tolerance = 0)) && !identical(pE, pE0) &&
               is.na(EV$p_famille_sans(lignes_v, boot_v, USP_CATALOGUE_MC, fam_v, "E.", c("Bartels", "Runs"))) &&
               is.na(EV$p_famille_sans(lignes_v, b_court, USP_CATALOGUE_MC, fam_v, "E.", "Bartels")) })
  verifier("(v) taille_bartels : a T = 5, egale a la frequence de bartels_p_exacte() < alpha sur les 120 ordres ; a T = 8, tailles de l'avis a 5e-6",
           { perm5 <- function(v) if (length(v) <= 1L) list(v) else do.call(c, lapply(seq_along(v), function(i) lapply(perm5(v[-i]), function(p) c(v[i], p))))
             pe <- vapply(perm5(1:5), bartels_p_exacte, 1)
             a5 <- c(0.10, 0.05, 0.2)
             isTRUE(all.equal(EV$taille_bartels(a5, .bartels_loi(5)), vapply(a5, function(a) mean(pe < a), 1), tolerance = 0)) &&
               all(abs(EV$taille_bartels(EV$SEUILS_FAM, .bartels_loi(8)) - EV$TAILLE_BARTELS_AVIS) < 5e-6) })
  verifier("(v) p_ideal_s10 : bartels_p_exacte(), runs_p_exacte(), dw_p_exacte() de la ligne ; DW invariante par transformation affine (a 1e-12)",
           { e <- c(0.3, -1.2, 0.8, 1.9, -0.4, 0.1, -2.2, 0.7); p <- EV$p_ideal_s10(e)
             identical(names(p), c("Bartels", "Runs", "DW")) && identical(p[["Bartels"]], bartels_p_exacte(e)) &&
               identical(p[["Runs"]], runs_p_exacte(e)) && abs(EV$p_ideal_s10(3 + 0.2 * e)[["DW"]] - p[["DW"]]) < 1e-12 })

  # Tableau brut construit pour les controles (colonnes du releve en texte).
  D_v <- function(n, jeu = "J1", point = "N", delta = "1", nat = "exacte", pr = "0.5", pid = pr, statut = "ok") {
    d <- data.frame(jeu = rep(jeu, length.out = n), point = rep(point, length.out = n), b = as.character(seq_len(n)),
                    statut = rep(statut, length.out = n), delta = rep(delta, length.out = n), stringsAsFactors = FALSE)
    for (k in EV$CLES_S10) {
      d[[paste0("pr:", k)]] <- rep(pr, length.out = n); d[[paste0("nat:", k)]] <- rep(nat, length.out = n)
      d[[paste0("ver:", k)]] <- "OK"; d[[paste0("inop:", k)]] <- "0"
    }
    for (k in EV$PID_S10) d[[paste0("pid:", k)]] <- rep(pid, length.out = n)
    d$pf0ok <- "OK"; d$pf0n <- "2"
    d
  }
  # C1
  d1 <- D_v(4, pr = c("0.1", "0.2", "0.3", "0.4"))
  d1[["pid:DW"]] <- sprintf("%.17g", c(0.1, 0.2, 0.3, 0.4) + 5e-11)
  verifier("(v) C1 positif : J1, delta* = 1, nature exacte, Bartels et Runs identiques, DW a 5e-11 : OK",
           isTRUE(EV$controle_c1(d1)$ok))
  verifier("(v) C1 negatif : Bartels differente de quelques ulps (0.4 contre 0.4 (1 + eps)) : ECHEC",
           { d <- d1; d[["pid:Bartels"]][4] <- sprintf("%.17g", 0.4 * (1 + .Machine$double.eps)); !EV$controle_c1(d)$ok })
  verifier("(v) C1 negatif : Runs differente : ECHEC ; DW a 2e-10 : ECHEC",
           { d <- d1; d[["pid:Runs"]][1] <- "0.7"; e <- d1; e[["pid:DW"]][2] <- sprintf("%.17g", 0.2 + 2e-10)
             !EV$controle_c1(d)$ok && !EV$controle_c1(e)$ok })
  verifier("(v) C1 negatif : p retenue NA en nature exacte face a une p idealisee finie : ECHEC",
           { d <- d1; d[["pr:Bartels"]][2] <- "NA"; !EV$controle_c1(d)$ok })
  verifier("(v) C1 comparaison vide : aucune replication a delta* = 1 exactement (bande seule), ou toutes en V1, ou jeu J2 seul, ou une ligne sans aucune nature exacte : ECHEC",
           { b <- D_v(3, delta = sprintf("%.17g", 1 - 1e-7), pid = "0.9"); v <- D_v(3, nat = "V1"); j2 <- D_v(3, jeu = "J2")
             u <- d1; u[["nat:DW"]] <- "V3b"
             !EV$controle_c1(b)$ok && !EV$controle_c1(v)$ok && !EV$controle_c1(j2)$ok && !EV$controle_c1(u)$ok &&
               grepl("AUCUNE R\u00c9PLICATION COMPAR\u00c9E", EV$controle_c1(u)$txt, fixed = TRUE) })
  verifier("(v) C1 : J1 en nature exacte a delta* < 1 - 1e-6 comptee et rapportee, sans effet sur le verdict (attendu 0)",
           { d <- rbind(d1, D_v(1, delta = "0.5", pr = "0.1", pid = "0.7")); r <- EV$controle_c1(d); r0 <- EV$controle_c1(d1)
             isTRUE(r$ok) && grepl("(attendu 0, rapport\u00e9) : Bartels 1, Runs 1, DW 1", r$txt, fixed = TRUE) &&
               grepl("(attendu 0, rapport\u00e9) : Bartels 0, Runs 0, DW 0", r0$txt, fixed = TRUE) })
  verifier("(v) C1 : replications de la bande 1 - 1e-6 <= delta* < 1 ecartees du controle et rapportees (ecart 0,5)",
           { d <- rbind(d1, D_v(1, delta = sprintf("%.17g", 1 - 1e-7), pr = "0.1", pid = "0.6")); r <- EV$controle_c1(d)
             isTRUE(r$ok) && grepl("Bartels 1 (\u00e9cart max 0.5)", r$txt, fixed = TRUE) })
  verifier("(v) C1 : colonne absente (pid:DW) : ECHEC, jamais une comparaison vide qui passe",
           { d <- d1; d[["pid:DW"]] <- NULL; !EV$controle_c1(d)$ok })
  # C2 et C3 (tailles de l'avis ; 1000 replications : IC a 99,9 % de largeur ~0,05)
  p_c2 <- function(k10, k05, n = 1000) sprintf("%.17g", c(rep(0.01, k05), rep(0.07, k10 - k05), rep(0.5, n - k10)))
  verifier("(v) C2 positif : 96 et 47 rejets sur 1000 par jeu (J1, J2) : OK ; texte : controle par jeu, deux fois le meme echantillon, faux ECHEC declare",
           { r <- EV$controle_c2(rbind(D_v(1000, pid = p_c2(96, 47)), D_v(1000, jeu = "J2", pid = p_c2(96, 47))), EV$TAILLE_BARTELS_AVIS)
             isTRUE(r$ok) && grepl("contr\u00f4l\u00e9 par jeu, deux fois le m\u00eame \u00e9chantillon", r$txt, fixed = TRUE) &&
               grepl("\u2264 0,1 % par seuil, < 0,2 % au total", r$txt, fixed = TRUE) && lengths(regmatches(r$txt, gregexpr("96/1000", r$txt))) == 2L })
  verifier("(v) C2 negatif : 200 rejets a 0,10 sur 1000 (J2) : ECHEC ; 0 rejet sur 1000 a 0,05 : ECHEC",
           !EV$controle_c2(rbind(D_v(1000, pid = p_c2(96, 47)), D_v(1000, jeu = "J2", pid = p_c2(200, 47))), EV$TAILLE_BARTELS_AVIS)$ok &&
             !EV$controle_c2(D_v(1000, pid = p_c2(96, 0)), EV$TAILLE_BARTELS_AVIS)$ok)
  verifier("(v) echantillon commun : pid:Bartels du point N identique entre J1 et J2 b par b (points autres ignores) : OK",
           { d <- rbind(D_v(5, pid = p_c2(1, 0, 5)), D_v(5, jeu = "J2", pid = p_c2(1, 0, 5)), D_v(5, jeu = "J2", point = "T2", pid = "0.9"))
             isTRUE(EV$controle_pid_communs(d)$ok) })
  verifier("(v) echantillon commun negatif : un b different entre J1 et J2 : ECHEC qui cite le b ; comparaison vide (J1 seul, ou aucun b commun) : ECHEC ; colonne absente : ECHEC",
           { d2 <- D_v(5, jeu = "J2", pid = p_c2(1, 0, 5)); d2[["pid:Bartels"]][4] <- "0.123"
             r <- EV$controle_pid_communs(rbind(D_v(5, pid = p_c2(1, 0, 5)), d2))
             e2 <- D_v(5, jeu = "J2", pid = p_c2(1, 0, 5)); e2$b <- as.character(6:10)
             dc <- D_v(5); dc[["pid:Bartels"]] <- NULL
             !r$ok && grepl("b = 4", r$txt, fixed = TRUE) && !EV$controle_pid_communs(D_v(5))$ok &&
               !EV$controle_pid_communs(rbind(D_v(5), e2))$ok && grepl("AUCUN b COMMUN", EV$controle_pid_communs(D_v(5))$txt, fixed = TRUE) &&
               !EV$controle_pid_communs(dc)$ok })
  verifier("(v) C2 comparaison vide : aucun point N, ou p idealisees toutes NA, ou tableau vide : ECHEC ; colonne absente : ECHEC",
           { d <- D_v(10, pid = p_c2(1, 0, 10)); d0 <- d; d0$point <- "A+0.5"; dn <- d; dn[["pid:Bartels"]] <- "NA"
             dc <- d; dc[["pid:Bartels"]] <- NULL
             !EV$controle_c2(d0, EV$TAILLE_BARTELS_AVIS)$ok && !EV$controle_c2(dn, EV$TAILLE_BARTELS_AVIS)$ok &&
               !EV$controle_c2(d[0, ], EV$TAILLE_BARTELS_AVIS)$ok && !EV$controle_c2(dc, EV$TAILLE_BARTELS_AVIS)$ok })
  verifier("(v) C3 positif : p retenue de Bartels en nature exacte (96 et 47 sur 1000), lignes V3b ignorees : OK ; effectif, IC a 95 % et phrase de reserve dans le texte",
           { d <- rbind(D_v(1000, pr = p_c2(96, 47)), D_v(50, nat = "V3b", pr = "0.01")); r <- EV$controle_c3(d, EV$TAILLE_BARTELS_AVIS)
             isTRUE(r$ok) && grepl("effectif en nature exacte : 1000", r$txt, fixed = TRUE) &&
               grepl(sprintf("(IC 95 %% %s)", EV$txt_ic(EV$ic_cp(96, 1000))), r$txt, fixed = TRUE) &&
               grepl("n'\u00e9tablit pas l'absence d'effet de s\u00e9lection", r$txt, fixed = TRUE) })
  verifier("(v) C3 negatif : 300 rejets sur 1000 en nature exacte : ECHEC ; comparaison vide (aucune nature exacte, ou replications ecartees) : ECHEC",
           !EV$controle_c3(D_v(1000, pr = p_c2(300, 47)), EV$TAILLE_BARTELS_AVIS)$ok &&
             !EV$controle_c3(D_v(1000, nat = "V1", pr = p_c2(96, 47)), EV$TAILLE_BARTELS_AVIS)$ok &&
             !EV$controle_c3(D_v(1000, statut = "ecart", pr = p_c2(96, 47)), EV$TAILLE_BARTELS_AVIS)$ok)
  # Releve et pf0ok
  verifier("(v) releve positif : lignes presentes, natures connues (exacte, V1, V3b, NA) : OK",
           { d <- D_v(4, nat = c("exacte", "V1", "V3b", "NA")); isTRUE(EV$controle_releve_s10(d)$ok) })
  verifier("(v) releve negatif : Bartels absente, LB2 multiple, nature inconnue : ECHEC chacun ; aucune replication non ecartee : ECHEC",
           { a <- D_v(3); a[["ver:Bartels"]][2] <- "absente"; m <- D_v(3); m[["ver:LB2"]][1] <- "multiple"
             i <- D_v(3); i[["nat:DWr"]][3] <- "inconnue"
             !EV$controle_releve_s10(a)$ok && !EV$controle_releve_s10(m)$ok && !EV$controle_releve_s10(i)$ok &&
               !EV$controle_releve_s10(D_v(3, statut = "ecart"))$ok })
  verifier("(v) releve : replication ecartee (ver '-') hors du controle ; colonne absente : ECHEC",
           { d <- rbind(D_v(2), D_v(1, statut = "ecart")); d[["ver:Bartels"]][3] <- "-"; e <- D_v(2); e[["nat:Runsr"]] <- NULL
             isTRUE(EV$controle_releve_s10(d)$ok) && !EV$controle_releve_s10(e)$ok })
  verifier("(v) pf0ok : OK partout : OK ; un ECHEC : ECHEC ; aucune replication non ecartee ou colonne absente (pf0ok, pf0n) : ECHEC",
           { d <- D_v(3); e <- d; e$pf0ok[2] <- "ECHEC"; c0 <- d; c0$pf0ok <- NULL; c1 <- d; c1$pf0n <- NULL
             isTRUE(EV$controle_pf0ok(d)$ok) && !EV$controle_pf0ok(e)$ok && !EV$controle_pf0ok(D_v(3, statut = "ecart"))$ok &&
               !EV$controle_pf0ok(c0)$ok && !EV$controle_pf0ok(c1)$ok })
  verifier("(v) pf0ok : toutes les egalites en NA = NA (pf0n = 0 partout) : ECHEC (aucune comparaison a p finie) ; une seule finie : OK, comptee dans le texte",
           { z <- D_v(3); z$pf0n <- "0"; u <- z; u$pf0n[2] <- "1"; ru <- EV$controle_pf0ok(u)
             !EV$controle_pf0ok(z)$ok && grepl("AUCUNE COMPARAISON", EV$controle_pf0ok(z)$txt, fixed = TRUE) &&
               isTRUE(ru$ok) && grepl("dont 1 comparaison(s) \u00e0 p finie sur 6", ru$txt, fixed = TRUE) })
  verifier("(v) tailles_bartels_ok : tailles de l'avis a 5e-6 : vrai ; vecteur vide, longueur differente, NA ou ecart 1e-5 : faux",
           EV$tailles_bartels_ok(EV$taille_bartels(EV$SEUILS_FAM, .bartels_loi(8)), EV$TAILLE_BARTELS_AVIS) &&
             !EV$tailles_bartels_ok(numeric(0), EV$TAILLE_BARTELS_AVIS) && !EV$tailles_bartels_ok(numeric(0), numeric(0)) &&
             !EV$tailles_bartels_ok(EV$TAILLE_BARTELS_AVIS[1], EV$TAILLE_BARTELS_AVIS) &&
             !EV$tailles_bartels_ok(c(NA_real_, 0.04702), EV$TAILLE_BARTELS_AVIS) &&
             !EV$tailles_bartels_ok(EV$TAILLE_BARTELS_AVIS + c(1e-5, 0), EV$TAILLE_BARTELS_AVIS))
  verifier("(v) rejets_ligne : p < alpha strict, ligne inoperante ou sans p comptee en non-rejet, ligne absente hors de pres ; colonne absente : stop()",
           { d <- D_v(4, pr = c("0.05", "0.0499", "NA", "0.01")); d[["inop:DW"]][3] <- "1"; d[["ver:DW"]][4] <- "absente"
             r <- EV$rejets_ligne(d, "DW", 0.05); e <- d; e[["inop:DW"]] <- NULL
             identical(r$pres, c(TRUE, TRUE, TRUE, FALSE)) && identical(r$rej, c(FALSE, TRUE, FALSE, FALSE)) &&
               identical(r$inop, c(FALSE, FALSE, TRUE, FALSE)) &&
               inherits(tryCatch(EV$rejets_ligne(e, "DW", 0.05), error = function(x) x), "error") &&
               inherits(tryCatch(EV$rejets_pid(e[, setdiff(names(e), "pid:DW")], "DW", 0.05), error = function(x) x), "error") &&
               inherits(tryCatch(EV$rejets_sans(d, "E.", 0.05), error = function(x) x), "error") })

}, finally = nettoyer_tmp())

fin_fichier()
