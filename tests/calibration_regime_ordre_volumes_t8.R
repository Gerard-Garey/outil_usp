###############################################################################
#  tests/calibration_regime_ordre_volumes_t8.R  --  EFFET DE L'ORDRE DES
#  VOLUMES SUR LES p EXACTES A VERDICT, SACHANT pi CHAPEAU CONSTANT, A T = 8
#  (issue #661)
#
#  OUTIL DE MESURE HORS CI : ni batterie de tests, ni generateur de
#  references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom sans
#  prefixe test_), ni par test_reproductibilite.R. Aucune modification du
#  moteur. R base + stats (parallel et tools, livres avec R).
#  Protocole : docs/revues/20261224-b4-bartels-lecture-conjointe/
#  actuary-5-ordre-volumes-et-visa.md, partie A. Mesure descriptive et
#  exploratoire : aucune decision, aucune suite, aucun code de sortie n'en
#  depend. Sortie markdown sur la console (UTF-8) ; fichiers de
#  docs/tableaux/ ecrits sur --ecrire seulement.
#
#  ENTREES. Plans P1 a P4, innovations (graine 41000000 + rang du plan),
#  simulation et classement D.2 : ceux de
#  tests/calibration_regime_p_exactes_t8.R, dont les definitions sont
#  chargees par parse() (le script n'est ni execute ni modifie). Le regime de
#  chaque jeu (colonne pi_constant) et delta chapeau sont lus dans le fichier
#  --brut de l'execution officielle de ce script, obligatoire ; les jeux ne
#  sont pas reajustes (sauf controle 3).
#
#  LIGNES COUVERTES (ligne a verdict dont la p depend de l'ordre des annees) :
#  Mann-Kendall (seuils 0,10 et 0,05), suites (0,10 ; a 0,05 aucun rejet n'est
#  possible), Durbin-Watson (0,10 et 0,05). Spearman / volume et Smirnov : les
#  couples (x_t, r_t) sont permutes ensemble, la p ne depend pas de l'ordre.
#  Spearman / temps, Bartels et Cox-Stuart : diagnostics, aucun verdict n'en
#  depend.
#
#  CALCUL. Un ordre est une ligne d'engine_permutations(8) : la position
#  chronologique de chaque annee d'origine (ligne 1 : ordre reel). Sur les
#  jeux a pi chapeau constant, produits matriciels sur les 28 paires
#  d'annees : S de Mann-Kendall (r_t) ; nombre de suites (signes autour de la
#  mediane) ; DW sur ln r_t centre (z_t en est une fonction affine a pi_t
#  constant). Regions de rejet (p < seuil, inegalite stricte) deduites des
#  fonctions du moteur : .mk_loi_exacte(8), .runs_dens(4, 4), et les deux
#  valeurs de DW ou dw_p_exacte() vaut le seuil. DW n'est pas une statistique
#  de rang : l'egalite "moyenne sur les ordres = taille" n'est pas etablie
#  pour lui ; sa moyenne est affichee comme constat.
#
#  ORDRE DEFAVORABLE, par plan et par ligne : les jeux a pi chapeau constant
#  sont pris dans l'ordre de leur numero ; rangs pairs pour le CHOIX, rangs
#  impairs pour la LECTURE. Ordre retenu : taux maximal a 0,10 sur la moitie
#  de choix (ex aequo : le premier dans l'ordre d'engine_permutations(8) ; un
#  ordre et son inverse donnent le meme taux). Ses taux a 0,10 et a 0,05 sont
#  lus sur la seule moitie de lecture.
#
#  QUANTITES, par plan, ligne et seuil :
#    1. tous jeux a pi chapeau constant : quantiles 5, 25, 50, 75 et 95 %
#       (type 7 de stats::quantile()) des taux mesures sur les 40 320 ordres,
#       et leur moyenne ; minimum et maximum non rendus (biaises par la
#       selection) ;
#    2. ordre reel du jeu : taux, IC de Clopper-Pearson a 95 %, rang = 1 +
#       nombre d'ordres de taux strictement inferieur ;
#    3. volumes croissants (meme taux que decroissants), ordre fixe a priori :
#       taux et intervalle ;
#    4. ordre defavorable : volumes par annee, n, k, taux, intervalle ;
#    5. classe D.2 de 3 et 4, a titre indicatif.
#
#  CONTROLES BLOQUANTS (code de sortie 1 ; aucun fichier ecrit) :
#    (0) md5 du script officiel et du fichier --brut egaux a ceux que cite
#        docs/tableaux/20261225-issue661-regime-p-exactes.md (avant tout
#        calcul ; md5 lus dans ce releve) ;
#    (1) ordre reel : n et k egaux, a l'unite, a ceux de
#        20261225-issue661-regime-p-exactes-comptes.tsv (ensemble cst), pour
#        les 20 cellules ;
#    (2) Mann-Kendall et suites : somme de k sur les 40 320 ordres exactement
#        egale a n x 2460 (MK 0,10), n x 1256 (MK 0,05) et n x 2304
#        (suites) ; DW exclu ;
#    (3) 200 premiers jeux de chaque plan, reajustes dans l'ordre reel, dans
#        un ordre tire au hasard (un par plan, graine 43000000 + rang du plan,
#        sample.int(8)) et dans l'ordre defavorable de Mann-Kendall : meme
#        classement pi_constant qu'au fichier brut, ecart sur delta chapeau
#        d'au plus 1e-6 ;
#    (4) sur ceux de ces jeux a pi chapeau constant, dans les trois ordres :
#        decisions du calcul matriciel identiques a celles de mk_p_exacte(),
#        runs_p_exacte() et dw_p_exacte() sur les donnees reajustees ;
#    (5) aucun controle ne porte sur zero jeu.
#
#  --essai : mise au point, sur les R premiers jeux de chaque plan (--R,
#  2 000 par defaut), sortie marquee, jamais ecrite. Le controle (1) y est
#  SANS OBJET (les comptes officiels portent sur 20 000 jeux) ; (0), (2),
#  (3), (4) et (5) s'appliquent ((3) et (4) sur min(200, R) jeux).
#
#  Fichiers (--ecrire) : docs/tableaux/<AAAAMMJJ>-issue661-regime-ordre-volumes.md
#  et ...-ordre-volumes-comptes.tsv (par plan, ligne et seuil, nombre
#  d'ordres pour chaque valeur de k, tous jeux a pi chapeau constant).
#  Gardes de --ecrire, celles du script officiel : pas d'--essai, arbre de
#  travail propre (commit_depot(), motifs_non_versionnable(), #205), cibles
#  absentes (garde_ecrasement(), #173), commit et md5 en T0. Pas d'option
#  --remplacer : un fichier existant n'est jamais ecrase.
#
#  Usage (depuis la racine du depot) :
#      Rscript tests/calibration_regime_ordre_volumes_t8.R --brut FICHIER
#          [--processus 4] [--essai [--R 2000]] [--ecrire]
#  --processus : processus paralleles (fork ; 4 au plus, plafonne au nombre de
#  coeurs ; 1 sous Windows). Le resultat n'en depend pas.
#  CODES DE SORTIE : 0 ; 1 (usage, garde d'ecriture ou controle bloquant).
###############################################################################

# --- Options (refus d'usage avant tout chargement du moteur) -----------------
SCRIPT <- "tests/calibration_regime_ordre_volumes_t8.R"
SCRIPT_OFFICIEL <- "calibration_regime_p_exactes_t8.R"
RELEVE_OFFICIEL <- "20261225-issue661-regime-p-exactes.md"
COMPTES_OFFICIELS <- "20261225-issue661-regime-p-exactes-comptes.tsv"
R_PROTOCOLE <- 20000L
R_ESSAI <- 2000L
ARGS <- commandArgs(trailingOnly = TRUE)
OPTIONS <- local({
  o <- list(); i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (!a %in% c("--essai", "--ecrire", "--R", "--processus", "--brut")) stop("option inconnue : ", a, call. = FALSE)
    if (!is.null(o[[a]])) stop("option repetee : ", a, call. = FALSE)
    if (a %in% c("--essai", "--ecrire")) o[[a]] <- TRUE
    else {
      if (i == length(ARGS) || startsWith(ARGS[i + 1L], "--")) stop(a, " : valeur manquante", call. = FALSE)
      i <- i + 1L; o[[a]] <- ARGS[i]
    }
    i <- i + 1L
  }
  o
})
entier_positif <- function(x, nom) {
  v <- suppressWarnings(as.integer(x))
  if (is.na(v) || v < 1L || !identical(as.character(v), x)) stop(nom, " : entier >= 1 attendu, recu ", x, call. = FALSE)
  v
}
OPT_ESSAI  <- isTRUE(OPTIONS[["--essai"]])
OPT_ECRIRE <- isTRUE(OPTIONS[["--ecrire"]])
OPT_BRUT   <- if (is.null(OPTIONS[["--brut"]])) NA_character_ else OPTIONS[["--brut"]]
MESSAGE_BRUT <- paste0("fichier des valeurs par jeu de l'execution officielle ; pour le regenerer (hors du depot, ",
                       "environ 16 minutes, sur la plateforme citee au T0 du releve) : Rscript tests/", SCRIPT_OFFICIEL,
                       " --brut FICHIER")
if (OPT_ECRIRE && OPT_ESSAI) stop("--ecrire refuse : sortie d'essai (--essai), non versionnable", call. = FALSE)
if (!is.null(OPTIONS[["--R"]]) && !OPT_ESSAI) stop("--R : reserve a --essai (protocole : ", R_PROTOCOLE, " jeux)", call. = FALSE)
R_JEUX <- if (!is.null(OPTIONS[["--R"]])) entier_positif(OPTIONS[["--R"]], "--R") else
  if (OPT_ESSAI) R_ESSAI else R_PROTOCOLE
if (R_JEUX > R_PROTOCOLE) stop("--R : au plus ", R_PROTOCOLE, " jeux (ceux de l'execution officielle)", call. = FALSE)
NB_PROC <- if (!is.null(OPTIONS[["--processus"]])) entier_positif(OPTIONS[["--processus"]], "--processus") else 4L
NB_PROC <- if (.Platform$OS.type != "unix") 1L else min(NB_PROC, 4L, max(1L, parallel::detectCores(), na.rm = TRUE))
if (is.na(OPT_BRUT)) stop("--brut FICHIER obligatoire : ", MESSAGE_BRUT, call. = FALSE)

# --- Chargement du moteur, des outils et des definitions officielles ---------
FICHIER_SCRIPT <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f) == 1L) f else NA_character_
})
DOSSIER_SCRIPT <- if (!is.na(FICHIER_SCRIPT)) dirname(FICHIER_SCRIPT) else "tests"
source(file.path(DOSSIER_SCRIPT, "outils_tests.R"))
source(file.path(DOSSIER_SCRIPT, "outils_mesure_dw.R"))
# Affectations de premier niveau du script officiel, lues par parse().
ov_charger_officiel <- function(chemin, env) {
  noms <- c("T_JEU", "GRAINE_PLAN", "CLASSES", "RP_NOMS", "rp_spearman", "rp_p_ligne", "rp_classer", "rp_plans",
            "rp_simuler", "num", "txt_ic", "ligne_md", "entete_md", "txt_seuil", "ecrire_console")
  for (e in as.list(parse(chemin, keep.source = FALSE, encoding = "UTF-8")))
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]]) && as.character(e[[2L]]) %in% noms) eval(e, env)
  manquants <- noms[!vapply(noms, exists, logical(1), envir = env, inherits = FALSE)]
  if (length(manquants)) stop("definitions absentes du script officiel : ", paste(manquants, collapse = ", "))
  invisible(env)
}
ov_charger_officiel(file.path(DOSSIER_SCRIPT, SCRIPT_OFFICIEL), environment())

# --- Definitions (testees par tests/unitaires/test_calibration_regime_ordre_volumes.R) ---
# Cellules couvertes (cle de ligne du script officiel, seuil).
OV_CELLULES <- data.frame(cle = c("MK", "MK", "Runs", "DW", "DW"), seuil = c(0.10, 0.05, 0.10, 0.10, 0.05),
                          stringsAsFactors = FALSE)
OV_PAIRES <- utils::combn(8L, 2L)         # 2 x 28 : annees (a, b), a < b
# Controle (2) : nombre de permutations des rangs rejetees, parmi 40 320, dans
# l'ordre des trois premieres cellules (protocole).
OV_ORDRES_REJETES <- c(2460, 1256, 2304)
N_CONTROLE <- 200L                        # controles (3) et (4)
GRAINE_ORDRE <- 43000000                  # ordre au hasard : GRAINE_ORDRE + rang
TOL_DELTA_CONTROLE <- 1e-6
BLOC_ORDRES <- 500L                       # ordres par bloc (memoire bornee)

# Serie de 8 valeurs dont la statistique DW vaut d, pour d entre les valeurs
# propres extremes non nulles : melange des deux vecteurs propres.
ov_serie_dw <- function(d) {
  m <- .dw_matrices(8L)
  e <- eigen(m$M %*% m$A %*% m$M, symmetric = TRUE)
  haut <- e$values[1L]; bas <- e$values[7L]
  sqrt((haut - d) / (haut - bas)) * e$vectors[, 7L] + sqrt((d - bas) / (haut - bas)) * e$vectors[, 1L]
}
# Les deux valeurs de DW ou dw_p_exacte() vaut le seuil (T = 8).
ov_bornes_dw <- function(seuil) {
  lam <- .dw_valeurs_propres(8L)
  f <- function(d) dw_p_exacte(ov_serie_dw(d)) - seuil
  c(bas = stats::uniroot(f, c(min(lam) + 1e-6, 2), tol = 1e-12)$root,
    haut = stats::uniroot(f, c(2, max(lam) - 1e-6), tol = 1e-12)$root)
}
# Region de rejet et taille de reference de chaque cellule, depuis les
# fonctions du moteur. MK : |S| >= s_min ; suites : R dans l'ensemble R ; DW :
# d < bas ou d > haut, taille = seuil.
ov_regions <- function(cellules = OV_CELLULES) {
  lapply(seq_len(nrow(cellules)), function(i) {
    cle <- cellules$cle[i]; seuil <- cellules$seuil[i]
    if (cle == "MK") {
      d <- .mk_loi_exacte(8L)
      s <- sort(unique(abs(d$S)))
      p <- vapply(s, function(v) .p_borne(sum(d$prob[abs(d$S) >= v - 1e-9])), numeric(1))
      rej <- s[p < seuil]
      if (!length(rej) || !identical(rej, s[s >= min(rej)])) stop("Mann-Kendall : region de rejet inattendue")
      list(cle = cle, seuil = seuil, s_min = min(rej), taille = sum(d$prob[abs(d$S) >= min(rej)]))
    } else if (cle == "Runs") {
      d <- .runs_dens(4, 4)
      p <- vapply(d$R, function(r) .p_borne(2 * min(sum(d$prob[d$R <= r]), sum(d$prob[d$R >= r]))), numeric(1))
      rej <- d$R[d$prob > 0 & p < seuil]
      list(cle = cle, seuil = seuil, R = rej, taille = sum(d$prob[d$R %in% rej]))
    } else {
      b <- ov_bornes_dw(seuil)
      list(cle = cle, seuil = seuil, bas = b[["bas"]], haut = b[["haut"]], taille = seuil)
    }
  })
}
# Grandeurs par paire d'annees ; r : matrice des ratios (jeux x 8 annees).
ov_vecteurs <- function(r) {
  a <- OV_PAIRES[1L, ]; b <- OV_PAIRES[2L, ]
  if (any(apply(r, 1L, function(v) anyDuplicated(engine_aplatir_ex_aequo(v, plancher = 0)) > 0L)))
    stop("ov_vecteurs : ex aequo dans un jeu, le calcul matriciel ne s'applique pas")
  g <- t(apply(r, 1L, function(v) v > stats::median(v)))
  l <- log(r)
  list(S = sign(r[, b, drop = FALSE] - r[, a, drop = FALSE]),
       D = 1 * (g[, a, drop = FALSE] != g[, b, drop = FALSE]),
       D2 = (l[, b, drop = FALSE] - l[, a, drop = FALSE])^2,
       den = rowSums((l - rowMeans(l))^2))
}
# Grandeurs par paire d'annees des ordres (une position chronologique par
# annee et par ligne) : signe de l'ecart de position, et indicatrice des
# annees adjacentes dans le temps.
ov_ordres <- function(ordres) {
  d <- ordres[, OV_PAIRES[2L, ], drop = FALSE] - ordres[, OV_PAIRES[1L, ], drop = FALSE]
  list(V = sign(d), W = 1 * (abs(d) == 1L))
}
# Decisions de rejet (p < seuil) : une matrice logique jeux x ordres(ids) par
# cellule.
ov_decisions <- function(vec, ord, ids, regions) {
  V <- ord$V[ids, , drop = FALSE]; W <- ord$W[ids, , drop = FALSE]
  s <- abs(tcrossprod(vec$S, V))
  suites <- 1 + tcrossprod(vec$D, W)
  dw <- tcrossprod(vec$D2, W) / vec$den     # den : une valeur par jeu (ligne)
  lapply(regions, function(g) switch(g$cle,
    MK = s >= g$s_min,
    Runs = { m <- suites %in% g$R; dim(m) <- dim(suites); m },
    DW = dw < g$bas | dw > g$haut))
}
# Nombre de jeux qui rejettent, par ordre (ligne) et par cellule (colonne).
ov_compter <- function(vec, ord, regions, nb_proc = 1L, bloc = BLOC_ORDRES) {
  m <- nrow(ord$V)
  blocs <- split(seq_len(m), ceiling(seq_len(m) / bloc))
  res <- parallel::mclapply(blocs, function(ids)
    matrix(vapply(ov_decisions(vec, ord, ids, regions), colSums, numeric(length(ids))), nrow = length(ids)),
    mc.cores = nb_proc)
  if (!all(vapply(res, is.matrix, logical(1))))
    stop("comptage des ordres : un processus a echoue : ", paste(unlist(Filter(is.character, res)), collapse = " ; "))
  do.call(rbind, res)
}
# Partage des jeux (numeros croissants) : rangs pairs pour le choix, impairs
# pour la lecture.
ov_partage <- function(ids) list(choix = ids[seq_along(ids) %% 2L == 0L], lecture = ids[seq_along(ids) %% 2L == 1L])
# Ordre defavorable de chaque ligne : taux maximal a 0,10 sur la moitie de
# choix, premier ex aequo (which.max). Rend un indice d'ordre par ligne.
ov_choisir <- function(k_choix, cellules = OV_CELLULES) {
  i <- which(cellules$seuil == 0.10)
  stats::setNames(vapply(i, function(j) which.max(k_choix[, j]), integer(1)), cellules$cle[i])
}
ov_quantiles <- function(k, n) c(stats::quantile(k / n, c(0.05, 0.25, 0.5, 0.75, 0.95), names = FALSE),
                                 sum(k) / (n * length(k)))
ov_rang <- function(k, k_reel) 1L + sum(k < k_reel)
# Indice de l'ordre des volumes croissants dans le temps (position = rang).
ov_croissants <- function(ordres, x) which(colSums(t(ordres) != rank(x)) == 0L)
ov_volumes <- function(pos, x) x[order(pos)]     # volumes par annee chronologique
# Controle (2) : colonnes 1 a 3 de k (tous les ordres) contre n x constantes.
ov_controle_somme <- function(k, n) colSums(k[, 1:3, drop = FALSE]) == n * OV_ORDRES_REJETES
# md5 cites par le releve officiel : script officiel et fichier --brut.
ov_md5_releve <- function(lignes) {
  lire <- function(ancre, motif) {
    l <- grep(ancre, lignes, fixed = TRUE, value = TRUE)
    m <- if (length(l) == 1L) regmatches(l, regexec(motif, l))[[1L]] else character(0)
    if (length(m) == 2L) m[2L] else NA_character_
  }
  c(script = lire("| Empreintes md5 du code", "calibration_regime_p_exactes_t8\\.R ([0-9a-f]{32})"),
    brut = lire("| Valeurs par jeu (--brut", "md5 ([0-9a-f]{32})"))
}
# Controle (0) : libelles des ecarts (vecteur vide si aucun).
ov_ecarts_md5 <- function(cites, lus) {
  ko <- is.na(cites) | is.na(lus[names(cites)]) | cites != lus[names(cites)]
  sprintf("%s : md5 lu %s, cite %s", names(cites)[ko], lus[names(cites)][ko], cites[ko])
}
# Controle (1) : comptes de l'ordre reel (n, k par cellule) contre le fichier
# des comptes officiels (ensemble cst).
ov_ecarts_comptes <- function(plan, n, k, officiels, cellules = OV_CELLULES) {
  unlist(lapply(seq_len(nrow(cellules)), function(i) {
    o <- officiels[officiels$plan == plan & officiels$ligne == cellules$cle[i] & officiels$ensemble == "cst" &
                     abs(officiels$seuil - cellules$seuil[i]) < 1e-9, , drop = FALSE]
    if (nrow(o) == 1L && o$n == n && o$k == k[i]) return(NULL)
    sprintf("plan %s, %s au seuil %s : n = %d, k = %d ; officiel : %s", plan, cellules$cle[i], cellules$seuil[i],
            as.integer(n), as.integer(k[i]),
            if (nrow(o) == 1L) sprintf("n = %d, k = %d", as.integer(o$n), as.integer(o$k)) else "cellule absente")
  }))
}
# Controles (3) et (4) d'un plan : jeux ids reajustes dans les ordres
# (matrice, une position par annee et par ligne ; noms de lignes cites dans
# les ecarts). brut : lignes du fichier brut du plan, jeu b en ligne b. r :
# ratios des jeux ids dans l'ordre d'origine.
ov_controle_moteur <- function(plan, E, ids, ordres, brut, regions, nb_proc = 1L) {
  cst <- ids[brut$echec[ids] == 0 & brut$pi_constant[ids] %in% 1]
  y <- function(b) rp_simuler(plan, E[b, ])
  attendu <- if (length(cst)) {
    r <- do.call(rbind, lapply(cst, function(b) y(b) / plan$x))
    ov_decisions(ov_vecteurs(r), ov_ordres(ordres), seq_len(nrow(ordres)), regions)
  }
  res <- parallel::mclapply(ids, function(b) {
    yb <- y(b); e3 <- character(0); e4 <- character(0); n4 <- 0L
    for (o in seq_len(nrow(ordres))) {
      s <- order(ordres[o, ])
      f <- usp_ajuster(plan$x[s], yb[s])
      pc <- as.numeric(isTRUE(usp_regime(f$delta, f$x)$pi_constant))
      ecart <- abs(f$delta - brut$delta[b])
      if (!isTRUE(pc == brut$pi_constant[b] && ecart <= TOL_DELTA_CONTROLE))
        e3 <- c(e3, sprintf("jeu %d, ordre %s : pi_constant %d (brut %s), ecart sur delta %.3g", b,
                            rownames(ordres)[o], as.integer(pc), brut$pi_constant[b], ecart))
      i <- match(b, cst)
      if (is.na(i)) next
      for (j in seq_along(regions)) {
        g <- regions[[j]]
        p <- rp_p_ligne(g$cle, if (g$cle == "MK") f$y / f$x else f$z, f$x)
        n4 <- n4 + 1L
        if (!is.finite(p) || !identical(p < g$seuil, unname(attendu[[j]][i, o])))
          e4 <- c(e4, sprintf("jeu %d, ordre %s, %s au seuil %s : p moteur %.6g, rejet matriciel %s", b,
                              rownames(ordres)[o], g$cle, g$seuil, p, attendu[[j]][i, o]))
      }
    }
    list(e3 = e3, e4 = e4, n4 = n4)
  }, mc.cores = nb_proc)
  if (!all(vapply(res, is.list, logical(1))))
    stop("controles (3) et (4) : un processus a echoue : ", paste(unique(unlist(Filter(is.character, res))), collapse = " ; "))
  list(n3 = length(ids), n4 = length(cst), decisions = sum(vapply(res, `[[`, integer(1), "n4")),
       e3 = unlist(lapply(res, `[[`, "e3")), e4 = unlist(lapply(res, `[[`, "e4")))
}

# --- Gardes de --ecrire et de --brut, avant tout calcul ----------------------
EMPREINTE_MOTEUR <- unname(tools::md5sum(file.path(RACINE, "R", "engine.R")))
empreintes <- function() empreintes_code(SCRIPT)
DATE_SORTIE <- format(Sys.Date(), "%Y%m%d")
CIBLES <- file.path(RACINE, "docs", "tableaux",
                    paste0(DATE_SORTIE, "-issue661-regime-ordre-volumes", c(".md", "-comptes.tsv")))
gardes_ecrire <- function() {
  nv <- motifs_non_versionnable(commit_depot(SCRIPT), empreintes(), "de l'ex\u00e9cution")
  if (length(nv)) {
    message("--ecrire refuse (tableau versionne dans docs/tableaux/) : ", paste(nv, collapse = " ; "))
    quit(status = 1L)
  }
  if (!dir.exists(file.path(RACINE, "docs", "tableaux")))
    stop("dossier de sortie introuvable : ", file.path(RACINE, "docs", "tableaux"), call. = FALSE)
  garde_ecrasement(CIBLES, FALSE, RACINE)
  if (any(file.exists(CIBLES))) {
    message("--ecrire refuse : fichier existant, jamais ecrase : ", paste(CIBLES[file.exists(CIBLES)], collapse = ", "))
    quit(status = 1L)
  }
}
if (OPT_ECRIRE) gardes_ecrire()
if (!file.exists(OPT_BRUT) || dir.exists(OPT_BRUT)) stop("--brut : fichier introuvable : ", OPT_BRUT, " ; ", MESSAGE_BRUT, call. = FALSE)
COMMIT <- commit_depot(SCRIPT)
EMPREINTES <- empreintes()
MD5_OFFICIEL <- unname(tools::md5sum(file.path(DOSSIER_SCRIPT, SCRIPT_OFFICIEL)))
MD5_BRUT <- unname(tools::md5sum(OPT_BRUT))

# --- Controle (0) : md5 cites par le releve officiel -------------------------
ecrire_console(sprintf("Ordre des volumes (#661) : %d jeux par plan, %d processus%s.", R_JEUX, NB_PROC,
                       if (OPT_ESSAI) " (essai, non versionnable)" else ""))
t_debut <- Sys.time()
secondes <- function(t0) as.numeric(difftime(Sys.time(), t0, units = "secs"))
refuser <- function(lignes) { message(paste(lignes, collapse = "\n")); quit(status = 1L) }
f_releve <- file.path(RACINE, "docs", "tableaux", RELEVE_OFFICIEL)
f_comptes <- file.path(RACINE, "docs", "tableaux", COMPTES_OFFICIELS)
if (!file.exists(f_releve) || !file.exists(f_comptes)) refuser("releve ou comptes officiels introuvables dans docs/tableaux/")
ecarts0 <- ov_ecarts_md5(ov_md5_releve(readLines(f_releve, warn = FALSE, encoding = "UTF-8")),
                         c(script = MD5_OFFICIEL, brut = MD5_BRUT))
if (length(ecarts0)) refuser(paste("CONTROLE BLOQUANT (0) :", ecarts0))
ecrire_console("Contr\u00f4le (0) : md5 du script officiel et du fichier --brut conformes au relev\u00e9.")

# --- Entrees -----------------------------------------------------------------
BRUT <- utils::read.delim(OPT_BRUT, colClasses = "character")
if (!all(c("plan", "jeu", "echec", "pi_constant", "delta") %in% names(BRUT))) refuser("--brut : colonnes absentes")
for (col in c("jeu", "echec", "pi_constant", "delta")) BRUT[[col]] <- suppressWarnings(as.numeric(BRUT[[col]]))
OFFICIELS <- utils::read.delim(f_comptes, stringsAsFactors = FALSE)
PLANS <- rp_plans()
ORDRES <- engine_permutations(T_JEU)
if (nrow(ORDRES) != factorial(T_JEU) || !identical(ORDRES[1L, ], seq_len(T_JEU)))
  stop("engine_permutations(8) : dimension ou premiere ligne inattendue")
ORD <- ov_ordres(ORDRES)
REGIONS <- ov_regions()

# --- Comptage sur les 40 320 ordres ------------------------------------------
RESULTATS <- list(); ecarts1 <- character(0); ecarts2 <- character(0); ecarts3 <- character(0); ecarts4 <- character(0)
effectifs_controles <- integer(0)
for (rang in seq_along(PLANS)) {
  pl <- PLANS[[rang]]; t0 <- Sys.time()
  b <- BRUT[BRUT$plan == pl$nom, , drop = FALSE]
  if (nrow(b) != R_PROTOCOLE || !identical(b$jeu, as.numeric(seq_len(R_PROTOCOLE))))
    refuser(paste("--brut : jeux du plan", pl$nom, "absents ou dans le desordre"))
  b <- b[seq_len(R_JEUX), ]
  E <- engine_sous_graine(GRAINE_PLAN + rang, matrix(stats::rnorm(R_JEUX * T_JEU), R_JEUX, T_JEU, byrow = TRUE))
  cst <- which(b$echec == 0 & b$pi_constant %in% 1)
  moities <- ov_partage(cst)
  if (!length(moities$choix) || !length(moities$lecture))
    refuser(paste("CONTROLE BLOQUANT (5) : plan", pl$nom, ": moitie de choix ou de lecture sans jeu"))
  ratios <- function(ids) do.call(rbind, lapply(ids, function(i) rp_simuler(pl, E[i, ]) / pl$x))
  k_choix <- ov_compter(ov_vecteurs(ratios(moities$choix)), ORD, REGIONS, NB_PROC)
  k_lecture <- ov_compter(ov_vecteurs(ratios(moities$lecture)), ORD, REGIONS, NB_PROC)
  k <- k_choix + k_lecture
  defav <- ov_choisir(k_choix)
  crois <- ov_croissants(ORDRES, pl$x)
  if (length(crois) != 1L) stop("plan ", pl$nom, " : ordre des volumes croissants non unique")
  RESULTATS[[pl$nom]] <- list(n = length(cst), n_choix = length(moities$choix), n_lecture = length(moities$lecture),
                              k = k, k_lecture = k_lecture, defav = defav, crois = crois)
  # Controles (1) et (2).
  if (!OPT_ESSAI) ecarts1 <- c(ecarts1, ov_ecarts_comptes(pl$nom, length(cst), k[1L, ], OFFICIELS))
  somme <- ov_controle_somme(k, length(cst))
  if (!all(somme))
    ecarts2 <- c(ecarts2, sprintf("plan %s, %s au seuil %s : somme de k = %.0f, attendu %d x %d", pl$nom,
                                  OV_CELLULES$cle[1:3][!somme], OV_CELLULES$seuil[1:3][!somme],
                                  colSums(k[, 1:3])[!somme], length(cst), OV_ORDRES_REJETES[!somme]))
  # Controles (3) et (4) : ordre reel, ordre au hasard, ordre defavorable de MK.
  hasard <- engine_sous_graine(GRAINE_ORDRE + rang, sample.int(T_JEU))
  trois <- rbind(reel = ORDRES[1L, ], hasard = hasard, defavorable = ORDRES[defav[["MK"]], ])
  ctl <- ov_controle_moteur(pl, E, seq_len(min(N_CONTROLE, R_JEUX)), trois, b, REGIONS, NB_PROC)
  if (length(ctl$e3)) ecarts3 <- c(ecarts3, paste("plan", pl$nom, ":", ctl$e3))
  if (length(ctl$e4)) ecarts4 <- c(ecarts4, paste("plan", pl$nom, ":", ctl$e4))
  RESULTATS[[pl$nom]]$controle <- c(ctl[c("n3", "n4", "decisions")], list(hasard = hasard))
  effectifs_controles <- c(effectifs_controles, ctl$n3, ctl$n4)
  ecrire_console(sprintf("Plan %s : %d jeux \u00e0 \u03c0 estim\u00e9 constant, %.1f s.", pl$nom, length(cst), secondes(t0)))
}

# --- Controle (5) et bilan des controles -------------------------------------
echecs <- c(if (length(ecarts1)) paste("CONTROLE BLOQUANT (1) :", ecarts1),
            if (length(ecarts2)) paste("CONTROLE BLOQUANT (2) :", ecarts2),
            if (length(ecarts3)) paste("CONTROLE BLOQUANT (3) :", utils::head(ecarts3, 20L)),
            if (length(ecarts4)) paste("CONTROLE BLOQUANT (4) :", utils::head(ecarts4, 20L)),
            if (any(effectifs_controles < 1L) || any(vapply(RESULTATS, function(x) x$n < 1L, logical(1))))
              "CONTROLE BLOQUANT (5) : un controle porte sur zero jeu")
if (length(echecs))
  refuser(c(echecs, sprintf("Ecarts par controle : (1) %d, (2) %d, (3) %d, (4) %d ; aucun tableau produit.",
                            length(ecarts1), length(ecarts2), length(ecarts3), length(ecarts4))))

# --- Sortie markdown ---------------------------------------------------------
taux_ic <- function(k, n) txt_ic(as.numeric(stats::binom.test(k, n)$conf.int))
classe_d2 <- function(k, n, ref) {
  l <- rp_classer(k, n, ref)
  if (is.na(l$cote)) l$classe else
    sprintf("%s, c\u00f4t\u00e9 %s", l$classe, if (l$cote == "conservatrice") "conservateur" else "lib\u00e9ral")
}
txt_vol <- function(v) paste(gsub(".", ",", as.character(signif(v, 6)), fixed = TRUE), collapse = " ; ")
NOMS_CELLULES <- unname(RP_NOMS[OV_CELLULES$cle])
SEUILS <- vapply(OV_CELLULES$seuil, txt_seuil, "", large = FALSE)
TAILLES_REF <- vapply(REGIONS, `[[`, numeric(1), "taille")
region_txt <- vapply(REGIONS, function(g) switch(g$cle,
  MK = sprintf("|S| \u2265 %d", as.integer(g$s_min)),
  Runs = sprintf("R dans {%s}", paste(g$R, collapse = " ; ")),
  DW = sprintf("DW < %s ou DW > %s", num(g$bas, 6), num(g$haut, 6))), "")
region_txt <- gsub("|", "\\|", region_txt, fixed = TRUE)   # barre verticale dans une cellule markdown

# Une ligne par (plan, cellule) : f(nom du plan, resultat, indice de cellule).
par_plan <- function(f) unlist(lapply(names(RESULTATS), function(nom)
  vapply(seq_len(nrow(OV_CELLULES)), function(j) f(nom, RESULTATS[[nom]], j), "")))
t3 <- par_plan(function(nom, x, j) {
  q <- ov_quantiles(x$k[, j], x$n)
  ligne_md(nom, NOMS_CELLULES[j], SEUILS[j], x$n, num(q[1]), num(q[2]), num(q[3]), num(q[4]), num(q[5]), num(q[6]),
           num(TAILLES_REF[j], 5))
})
t4 <- par_plan(function(nom, x, j) {
  kr <- x$k[1L, j]
  ligne_md(nom, NOMS_CELLULES[j], SEUILS[j], x$n, kr, num(kr / x$n), taux_ic(kr, x$n), ov_rang(x$k[, j], kr))
})
t5 <- par_plan(function(nom, x, j) {
  kc <- x$k[x$crois, j]
  ligne_md(nom, NOMS_CELLULES[j], SEUILS[j], x$n, kc, num(kc / x$n), taux_ic(kc, x$n), classe_d2(kc, x$n, TAILLES_REF[j]))
})
t6 <- par_plan(function(nom, x, j) {
  o <- x$defav[[OV_CELLULES$cle[j]]]; kd <- x$k_lecture[o, j]; n <- x$n_lecture
  ligne_md(nom, NOMS_CELLULES[j], SEUILS[j], txt_vol(ov_volumes(ORDRES[o, ], PLANS[[match(nom, names(RESULTATS))]]$x)),
           n, kd, num(kd / n), taux_ic(kd, n), num(TAILLES_REF[j], 5), classe_d2(kd, n, TAILLES_REF[j]))
})

comptes_tsv <- c(paste(c("plan", "ligne", "seuil", "n", "k", "nb_ordres"), collapse = "\t"),
  unlist(lapply(names(RESULTATS), function(nom) {
    x <- RESULTATS[[nom]]
    unlist(lapply(seq_len(nrow(OV_CELLULES)), function(j) {
      t <- table(x$k[, j])
      paste(nom, OV_CELLULES$cle[j], sprintf("%.3f", OV_CELLULES$seuil[j]), x$n, names(t), as.integer(t), sep = "\t")
    }))
  })))

sortie <- function(md5_tsv) c(
  "## Ordre des volumes et p exactes \u00e0 verdict sachant \u03c0 estim\u00e9 constant, T = 8 (issue #661)",
  "",
  paste("Mesure exploratoire, sans d\u00e9cision attach\u00e9e. Un essai non versionn\u00e9, aux m\u00eames graines et avec le m\u00eame",
        "partage des jeux, avait \u00e9t\u00e9 lu avant l'\u00e9criture de ce protocole pour Mann-Kendall, plans P2 \u00e0 P4 : pour ces",
        "cellules, la sortie rend les chiffres tra\u00e7ables, elle ne les confirme pas de fa\u00e7on ind\u00e9pendante. Les suites,",
        "Durbin-Watson et le plan P1 n'avaient pas \u00e9t\u00e9 lus. Les quantiles portent sur des taux mesur\u00e9s, donc \u00e9largis",
        "par le bruit de simulation. L'intervalle de l'ordre d\u00e9favorable tient compte du nombre de jeux, non de la",
        "multiplicit\u00e9 des cellules. Le crit\u00e8re D.2 est affich\u00e9 pour situer les \u00e9carts ; le mainteneur a d\u00e9cid\u00e9 le",
        "25/12/2026 de documenter sans changer le moteur."),
  if (OPT_ESSAI) c("", "**ESSAI (--essai) : sortie de mise au point, non versionnable ; aucune lecture n'en est \u00e0 citer.**"),
  "",
  paste("Protocole : en-t\u00eate de", SCRIPT, "(sp\u00e9cification d'actuary, partie A). Constat de simulation, non une borne.",
        "Rejet : p < seuil. Lignes couvertes : Mann-Kendall, suites (\u00e0 0,05, aucun rejet possible), Durbin-Watson.",
        "Non couvertes : Spearman / volume et Smirnov (la p ne d\u00e9pend pas de l'ordre des ann\u00e9es) ; Spearman / temps,",
        "Bartels et Cox-Stuart (diagnostics, aucun verdict n'en d\u00e9pend). Pour Durbin-Watson, l'\u00e9galit\u00e9 \u00ab moyenne sur",
        "les ordres = taille \u00bb n'est pas \u00e9tablie (il lit les valeurs, non les rangs) : sa moyenne est un constat."),
  "", "### T0 -- contexte", "", entete_md(c("Grandeur", "Valeur")),
  ligne_md("Commit", COMMIT),
  ligne_md("md5 de R/engine.R", EMPREINTE_MOTEUR),
  ligne_md("Empreintes md5 du code ex\u00e9cut\u00e9", EMPREINTES),
  ligne_md("Script officiel charg\u00e9", sprintf("tests/%s, md5 %s", SCRIPT_OFFICIEL, MD5_OFFICIEL)),
  ligne_md("Plateforme", plateforme_calcul()),
  ligne_md("G\u00e9n\u00e9rateur et graines", sprintf("%s ; innovations engine_sous_graine(%.0f + rang du plan) ; ordre au hasard engine_sous_graine(%.0f + rang du plan, sample.int(8))",
                                                    paste(ENGINE_RNG_KIND, collapse = " / "), GRAINE_PLAN, GRAINE_ORDRE)),
  ligne_md("Jeux par plan", sprintf("%d%s", R_JEUX, if (R_JEUX != R_PROTOCOLE) " premiers (hors protocole)" else "")),
  ligne_md("Essai", if (OPT_ESSAI) "oui" else "non"),
  ligne_md("Dur\u00e9e", sprintf("%.0f s au total (%d processus)", secondes(t_debut), NB_PROC)),
  ligne_md("Valeurs par jeu lues (--brut, hors d\u00e9p\u00f4t)", sprintf("%s, md5 %s", basename(OPT_BRUT), MD5_BRUT)),
  ligne_md("Comptes (-comptes.tsv)", if (is.na(md5_tsv)) "non \u00e9crits" else sprintf("%s, md5 %s", basename(CIBLES[2]), md5_tsv)),
  "", "### T1 -- lignes couvertes et r\u00e9gions de rejet d\u00e9duites du moteur", "",
  entete_md(c("Ligne", "Seuil", "R\u00e9gion de rejet", "Taille de r\u00e9f\u00e9rence")),
  ligne_md(NOMS_CELLULES, SEUILS, region_txt, num(TAILLES_REF, 5)),
  "", "### T2 -- effectifs \u00e0 \u03c0 estim\u00e9 constant", "",
  entete_md(c("Plan", "Volumes", "Jeux \u00e0 \u03c0 estim\u00e9 constant", "Moiti\u00e9 de choix (rangs pairs)", "Moiti\u00e9 de lecture (rangs impairs)",
              "Volumes par ann\u00e9e (ordre r\u00e9el)")),
  ligne_md(names(RESULTATS), vapply(PLANS, `[[`, "", "jeu"), vapply(RESULTATS, `[[`, 0L, "n"),
           vapply(RESULTATS, `[[`, 0L, "n_choix"), vapply(RESULTATS, `[[`, 0L, "n_lecture"),
           vapply(PLANS, function(p) txt_vol(p$x), "")),
  "", "### T3 -- taux mesur\u00e9s sur les 40 320 ordres (tous jeux \u00e0 \u03c0 estim\u00e9 constant)", "",
  "Quantiles des 40 320 taux et leur moyenne. Minimum et maximum non rendus (biais\u00e9s par la s\u00e9lection).", "",
  entete_md(c("Plan", "Ligne", "Seuil", "n", "Q 5 %", "Q 25 %", "M\u00e9diane", "Q 75 %", "Q 95 %", "Moyenne", "Taille de r\u00e9f\u00e9rence")),
  t3,
  "", "### T4 -- ordre r\u00e9el", "",
  "Rang = 1 + nombre d'ordres (sur 40 320) de taux strictement inf\u00e9rieur.", "",
  entete_md(c("Plan", "Ligne", "Seuil", "n", "k", "Taux", "IC 95 %", "Rang")),
  t4,
  "", "### T5 -- volumes croissants (m\u00eame taux que d\u00e9croissants), ordre fix\u00e9 a priori", "",
  entete_md(c("Plan", "Ligne", "Seuil", "n", "k", "Taux", "IC 95 %", "Classe D.2 (indicative)")),
  t5,
  "", "### T6 -- ordre d\u00e9favorable (choisi \u00e0 0,10 sur la moiti\u00e9 de choix, lu sur l'autre)", "",
  "Un ordre et son inverse donnent le m\u00eame taux ; est cit\u00e9 le premier des ex aequo dans l'ordre d'engine_permutations(8).", "",
  entete_md(c("Plan", "Ligne", "Seuil", "Volumes par ann\u00e9e", "n (lecture)", "k", "Taux", "IC 95 %", "Taille de r\u00e9f\u00e9rence",
              "Classe D.2 (indicative)")),
  t6,
  "", "### T7 -- contr\u00f4les bloquants", "", entete_md(c("Contr\u00f4le", "Port\u00e9e", "R\u00e9sultat")),
  ligne_md("(0) md5 du script officiel et du fichier --brut = relev\u00e9", paste0("docs/tableaux/", RELEVE_OFFICIEL), "OK"),
  ligne_md("(1) ordre r\u00e9el : n et k = comptes officiels (cst)", sprintf("%d cellules", length(PLANS) * nrow(OV_CELLULES)),
           if (OPT_ESSAI) "sans objet (essai)" else "OK"),
  ligne_md("(2) somme de k sur les 40 320 ordres = n x 2460, n x 1256, n x 2304", sprintf("%d sommes", 3L * length(PLANS)), "OK"),
  ligne_md("(3) r\u00e9ajustements dans trois ordres : m\u00eame r\u00e9gime, \u00e9cart sur \u03b4 estim\u00e9 \u2264 1e-6",
           paste(sprintf("%s : %d jeux, ordre au hasard (%s)", names(RESULTATS),
                         vapply(RESULTATS, function(x) x$controle$n3, 0L),
                         vapply(RESULTATS, function(x) paste(x$controle$hasard, collapse = " "), "")), collapse = " ; "), "OK"),
  ligne_md("(4) d\u00e9cisions matricielles = moteur, trois ordres",
           paste(sprintf("%s : %d jeux, %d d\u00e9cisions", names(RESULTATS), vapply(RESULTATS, function(x) x$controle$n4, 0L),
                         vapply(RESULTATS, function(x) x$controle$decisions, 0L)), collapse = " ; "), "OK"),
  ligne_md("(5) aucun contr\u00f4le sur z\u00e9ro jeu",
           sprintf("plus petit effectif contr\u00f4l\u00e9 : %d jeux", as.integer(min(effectifs_controles))), "OK"))

ecrire_fichier <- function(f, lignes) {
  con <- file(f, open = "wb")
  writeLines(enc2utf8(lignes), con, useBytes = TRUE)
  close(con)
}
# La sortie est construite une fois et imprimee AVANT les gardes finales ; le
# md5 des comptes est lu sur une copie temporaire ecrite par la meme fonction.
MD5_TSV <- if (!OPT_ECRIRE) NA_character_ else {
  f_tmp <- tempfile("comptes661_"); ecrire_fichier(f_tmp, comptes_tsv); unname(tools::md5sum(f_tmp))
}
SORTIE <- sortie(MD5_TSV)
ecrire_console(SORTIE)
if (OPT_ECRIRE) {
  gardes_ecrire()   # l'etat du depot a pu changer pendant le calcul
  if (!identical(commit_depot(SCRIPT), COMMIT) || !identical(empreintes(), EMPREINTES) ||
      !identical(unname(tools::md5sum(file.path(RACINE, "R", "engine.R"))), EMPREINTE_MOTEUR))
    stop("--ecrire refuse : commit ou code modifie pendant le calcul", call. = FALSE)
  ecrire_fichier(CIBLES[2], comptes_tsv)
  ecrire_fichier(CIBLES[1], SORTIE)
  ecrire_console(c("", paste("Ecrit :", CIBLES)))
}
