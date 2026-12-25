###############################################################################
#  tests/niveau_bandes_regime_t8.R  --  NIVEAU HORS ECHANTILLON DES BANDES
#  SIMULTANEES CONDITIONNELLE ET INCONDITIONNELLE, A delta CHAPEAU INTERIEUR,
#  T = 8 (issue #667 ; decision CV-16)
#
#  OUTIL DE MESURE HORS CI : ni batterie de tests, ni generateur de
#  references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom sans
#  prefixe test_), ni par test_reproductibilite.R. Aucune modification du
#  moteur. R base + stats (parallel et tools, livres avec R).
#  Protocole : docs/revues/20261225-b5-document-et-mesures/
#  actuary-1-specification-mesures.md, par. 2, et actuary-3-amendement-667.md
#  (choix des jeux, fixe avant tout tirage officiel). Sortie sur la console
#  (UTF-8) ; fichiers de docs/tableaux/ ecrits sur --ecrire seulement.
#
#  JEUX (delta chapeau interieur, variante V3b), rang entre parentheses :
#    J2 (1) : tests/donnees/donnees_ln_interieur.csv (cas premium_interieur) ;
#    S2 (2) : volumes de J2, montants simules par usp_simuler(), beta et gamma
#             ajustes a J2, delta = 0,5 ;
#    S1 (3) : volumes de J1 (tests/donnees/donnees_ln.csv), de meme avec beta
#             et gamma ajustes a J1.
#  Choix de S2 et S1, fixe d'avance, meme regle pour les deux : premiere
#  graine, dans l'ordre, qui remplit deux conditions :
#    (a) delta chapeau (usp_ajuster(), usp_regime()) interieur ;
#    (b) part interieure estimee d'au moins 3 % : sur 4 000 tirages du modele
#        ajuste au jeu (usp_simuler(), usp_ajuster_rapide()), au moins 120
#        delta** interieurs ; un reajustement en echec compte comme non
#        interieur.
#  (b) est evaluee avant tout bootstrap, a une graine propre, sur les seuls
#  delta** : ni bande, ni courbe, ni taux de sortie ne sont calcules. Raison :
#  la bande simultanee conditionnelle n'existe qu'a 500 tirages retenus, sur
#  25 000 au plus a B = 999, soit une part d'au moins 2 % environ ; en deca,
#  le moteur ne la forme pas et il n'y a pas de niveau a mesurer. 3 % laisse
#  une marge pour les 20 bootstraps du jeu. Un jeu refuse n'est pas remplace a
#  la main : la graine suivante est essayee, et le releve donne, par jeu
#  simule, le nombre de jeux refuses par (a) et par (b).
#  Portee : la mesure decrit des jeux dont la part interieure est d'au moins
#  3 % environ ; elle ne dit rien des jeux plus rares, meme quand leur bande
#  existe (entre 2 et 3 % environ).
#  Si un jeu manque malgre tout le controle (4), ou si aucune graine ne
#  convient : aucun fichier, aucune relance, retour a actuary.
#
#  TIRAGES. Bandes : G = 20 bootstraps usp_bootstrap(fit, B = 999) par jeu,
#  graine 667000000 + 1000 x rang + g. Courbes independantes : un bootstrap de
#  B = 8 000 par jeu, graine 667900000 + rang ; z_boot_regime donne les
#  courbes du regime interieur, z_boot toutes les courbes, avec leur regime.
#  Choix des jeux simules : graines 667500000 + 1000 x rang + essai, 1 000
#  essais au plus ; part interieure (condition b) : graines 667800000 + 1000 x
#  rang + essai. Flux complementaire du moteur : graine + 539 169.
#
#  BANDES : simultanees conditionnelle (engine_enveloppes_regime()) et
#  inconditionnelle (engine_enveloppe_qq(), engine_enveloppe_spread()), pour
#  le QQ-plot et la dispersion-niveau, sans reecriture. Sortie d'une courbe
#  independante : au moins une valeur STRICTEMENT hors de la bande.
#
#  QUANTITES, par jeu et graphique (six cellules) :
#    Q1 conditionnelle, courbes du regime interieur           (principale)
#    Q2 inconditionnelle, courbes du regime interieur         (comparaison)
#    Q3 Q2 - Q1, apparie (memes graines, memes courbes)       (comparaison)
#    Q4 regime interieur : hors de la conditionnelle seule, de
#       l'inconditionnelle seule, des deux, de l'une ou l'autre
#    Q5 inconditionnelle, toutes les courbes ; au bord        (descriptif)
#    Q6 ponctuelle conditionnelle, regime interieur           (descriptif)
#    Q7 conditionnelle, toutes les courbes   (cas negatif de la mesure)
#  Estimateur : moyenne sur les G graines du taux de sortie ; erreur
#  Monte-Carlo composee et intervalle a 95 % (Student a G - 1 degres de
#  liberte), par cellule, SANS correction de multiplicite : env_estimer() de
#  tests/outils_mesure_enveloppes.R. Cette erreur est fonction de G, N et B,
#  NON de T.
#
#  CRITERE DE LECTURE, FIXE AVANT L'EXECUTION OFFICIELLE.
#    K1, niveau (Q1, six cellules). "Au niveau" si l'intervalle est contenu
#      dans [0,08 ; 0,12] ; "hors niveau" s'il en est disjoint ; "non
#      tranche" sinon. La marge est un choix de lecture : ce que "environ un
#      cas sur dix" peut couvrir (d'un cas sur 12,5 a un sur 8,3).
#        six cellules au niveau : textes du par. 2.4 de la specification tels
#        quels ;
#        une cellule non tranchee : le texte donne ses chiffres et retire
#        "environ un cas sur dix" pour elle ;
#        une cellule hors niveau : ARRET, retour a actuary avant tout texte.
#    K2, comparaison (Q3). La bande inconditionnelle "sort moins souvent" si
#      l'intervalle de Q3 est tout entier negatif, "plus souvent" s'il est
#      tout entier positif ; sinon "ecart non etabli". Le texte nomme les
#      cellules.
#    K3. Q4, Q5 et Q6 sont rapportees sans critere.
#  Aucune relance a d'autres graines, aucun choix de cellules apres lecture.
#  La regle de lecture des bandes (par. 2.4) ne depend pas de K2 : elle est
#  decidee et repose sur la loi de reference, non sur la mesure.
#  Connaissance prealable : la relecture de la revue de version (graines 1001
#  a 1008, 424242) et un pilote (graines 123000000 et suivantes) etaient
#  connus quand ce critere a ete ecrit ; la condition (b) du choix des jeux
#  l'a ete apres les essais (graines 555000000 et suivantes) et un releve des
#  parts interieures (124000000 et suivantes), sans qu'aucune graine
#  officielle ait ete tiree ; l'execution officielle, a des graines
#  qui n'ont servi ni a l'une ni a l'autre, en est une confirmation
#  independante.
#
#  CONTROLES BLOQUANTS (code de sortie 1 ; aucun fichier ecrit) :
#    (1) md5 de R/engine.R, de ce script et des trois fichiers d'outils egaux
#        au debut et a la fin ;
#    (2) reference premium_interieur : enveloppes recalculees (B = 999,
#        graine 20260831) conformes par comparer_objets() ;
#    (3) pour chaque bande, le compte (4.17) refait sur les courbes
#        recalculees par le script redonne exactement taux_global_simultane :
#        les courbes comparees sont celles du moteur ;
#    (4) variante V3b, k* defini et au moins 500 tirages retenus a chaque
#        bootstrap ; au moins 4 000 courbes independantes du regime interieur ;
#        20 graines par jeu ; regime connu pour chaque courbe independante
#        finie, au moins deux au bord ;
#    (5) graines toutes distinctes, flux compris ; aucune ligne z* commune
#        entre construction et echantillon independant ;
#    (6) cas negatif de la mesure : Q7 "hors niveau" dans les six cellules.
#
#  --essai : mise au point, G = 2, bootstrap independant de B = 1 000 (au
#  moins 500 courbes du regime interieur au controle 4), graines de base
#  555000000 au lieu de 667000000 (l'essai ne tire aucune des graines
#  officielles, jeux simules compris), sortie marquee, jamais ecrite. Le
#  controle (6) y est affiche et SANS OBJET (intervalle a 1 degre de liberte).
#
#  Fichiers (--ecrire) : docs/tableaux/<AAAAMMJJ>-issue667-niveau-bandes-regime.md
#  et ...-niveau-bandes-regime-brut.tsv (une ligne par jeu, graphique et
#  graine : rang, taux en echantillon et comptes de sorties). Gardes de
#  --ecrire : pas d'--essai, arbre de travail propre (commit_depot(),
#  motifs_non_versionnable(), #205), tests/outils_mesure_enveloppes.R suivi
#  par git (le commit cite en T0 le contient), cibles absentes
#  (garde_ecrasement(), #173), commit et md5 en T0. Pas d'option --remplacer : un fichier existant
#  n'est jamais ecrase.
#
#  Usage (depuis la racine du depot ; LC_ALL=C.UTF-8 sous Linux, #113) :
#      Rscript tests/niveau_bandes_regime_t8.R [--processus 4] [--essai]
#          [--ecrire]
#  --processus : processus paralleles (fork ; 4 au plus, plafonne au nombre de
#  coeurs ; 1 sous Windows). Le resultat n'en depend pas. Execution
#  officielle : environ huit a dix minutes a 4 processus.
#  CODES DE SORTIE : 0 ; 1 (usage, garde d'ecriture ou controle bloquant) ;
#  2 (controles passes, une cellule K1 "hors niveau" : les sorties sont
#  ecrites, elles sont la piece a porter a actuary). Sous --essai, jamais 2.
###############################################################################

# --- Options (refus d'usage avant tout chargement du moteur) -----------------
SCRIPT <- "tests/niveau_bandes_regime_t8.R"
ARGS <- commandArgs(trailingOnly = TRUE)
OPTIONS <- local({
  o <- list(); i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (!a %in% c("--essai", "--ecrire", "--processus")) stop("option inconnue : ", a, call. = FALSE)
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
if (OPT_ECRIRE && OPT_ESSAI) stop("--ecrire refuse : sortie d'essai (--essai), non versionnable", call. = FALSE)
NB_PROC <- if (!is.null(OPTIONS[["--processus"]])) entier_positif(OPTIONS[["--processus"]], "--processus") else 4L
NB_PROC <- if (.Platform$OS.type != "unix") 1L else min(NB_PROC, 4L, max(1L, parallel::detectCores(), na.rm = TRUE))

# --- Chargement du moteur et des outils --------------------------------------
FICHIER_SCRIPT <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f) == 1L) f else NA_character_
})
DOSSIER_SCRIPT <- if (!is.na(FICHIER_SCRIPT)) dirname(FICHIER_SCRIPT) else "tests"
source(file.path(DOSSIER_SCRIPT, "outils_tests.R"))
source(file.path(DOSSIER_SCRIPT, "outils_mesure_dw.R"))
source(file.path(DOSSIER_SCRIPT, "outils_mesure_enveloppes.R"))

# --- Plan ----------------------------------------------------------------------
NB_B <- 999L
NB_G <- 20L
NB_B_IND <- 8000L
NB_GRAINE_BASE <- 667000000
NB_GRAINE_BASE_ESSAI <- 555000000
NB_GRAINE_REFERENCE <- 20260831
NB_ESSAIS_MAX <- 1000L
NB_PART_TIRAGES <- 4000L                # condition (b) du choix des jeux
NB_PART_MIN <- 120L                     # soit 3 % de NB_PART_TIRAGES
NB_DELTA_SIMULE <- 0.5
NB_JEUX <- c("J2", "S2", "S1")          # rangs 1, 2, 3
NB_COURBES <- list(qq = env_courbes_qq, spread = env_courbes_spread)
NB_GRAPHIQUES <- c(qq = "QQ-plot", spread = "Dispersion-niveau")

# --- Definitions (testees par tests/unitaires/test_niveau_bandes_regime.R) ---
# Graines du plan : bandes (jeux x g), courbes independantes (une par jeu),
# choix des jeux simules S2 et S1 (rangs 2 et 3, x essai), part interieure de
# ces jeux (de meme).
nb_graines <- function(base, G, essais = NB_ESSAIS_MAX)
  list(bandes = outer(1:3, seq_len(G), function(r, g) base + 1000 * r + g),
       independant = base + 900000 + 1:3,
       choix = outer(2:3, seq_len(essais), function(r, e) base + 500000 + 1000 * r + e),
       part = outer(2:3, seq_len(essais), function(r, e) base + 800000 + 1000 * r + e))
# Controle (5), graines : toutes distinctes, flux complementaires des
# bootstraps compris (libelles des ecarts, vecteur vide si aucun).
nb_ecarts_graines <- function(gr) {
  b <- c(gr$bandes, gr$independant)
  if (!length(b) || !length(gr$choix) || !length(gr$part)) return("aucune graine a comparer")
  tout <- c(b, gr$choix, gr$part, vapply(b, usp_graine_flux_regime, numeric(1)))
  sprintf("graine %.0f employee deux fois", unique(tout[duplicated(tout)]))
}
# Controle (5), echantillons : nombre de lignes z* finies de A presentes au
# bit pres dans B.
nb_lignes_communes <- function(A, B) {
  cle <- function(Z) {
    Z <- env_lignes_finies(Z)
    if (!nrow(Z)) stop("nb_lignes_communes : aucune ligne finie a comparer")
    apply(Z, 1L, function(v) paste(sprintf("%a", v), collapse = " "))
  }
  sum(cle(A) %in% cle(B))
}
# Condition (b) du choix des jeux : nombre de delta** interieurs sur n
# tirages du modele ajuste h (reajustement du bootstrap du moteur ; echec
# compte comme non interieur). Ne calcule ni courbe ni bande.
nb_compter_interieurs <- function(h, graine, n = NB_PART_TIRAGES)
  engine_sous_graine(graine, sum(vapply(seq_len(n), function(i) {
    g <- try(usp_ajuster_rapide(h$x, usp_simuler(h), h$delta, h$gamma), silent = TRUE)
    !inherits(g, "try-error") && is.finite(g$delta) && !usp_regime(g$delta, h$x)$delta_au_bord
  }, logical(1))))
# Jeu simule : ajustement de (x, y), delta impose, puis premiere graine dont
# les montants simules remplissent (a) delta chapeau interieur et (b)
# compter(ajustement, graine de part) >= mini. refus : nombre de graines
# ecartees par (a) et par (b) ; interieurs : compte du jeu retenu.
nb_simuler_jeu <- function(x, y, graines, graines_part, delta = NB_DELTA_SIMULE,
                           mini = NB_PART_MIN, compter = nb_compter_interieurs) {
  stopifnot(length(graines) == length(graines_part))
  refus <- c(a = 0L, b = 0L)
  f <- usp_ajuster(x, y)
  f$delta <- delta
  f$pi <- usp_noyau(delta, f$gamma, f$x, f$y, f$xbar)$pi
  for (e in seq_along(graines)) {
    ys <- engine_sous_graine(graines[e], usp_simuler(f))
    h <- usp_ajuster(f$x, ys)
    if (usp_regime(h$delta, h$x)$delta_au_bord) { refus[["a"]] <- refus[["a"]] + 1L; next }
    n_int <- compter(h, graines_part[e])
    if (n_int < mini) { refus[["b"]] <- refus[["b"]] + 1L; next }
    return(list(x = f$x, y = ys, essai = e, graine = graines[e], fit = h, refus = refus, interieurs = n_int))
  }
  stop("nb_simuler_jeu : aucun jeu en ", length(graines), " essais (refus (a) : ", refus[["a"]], ", (b) : ", refus[["b"]], ")")
}
# Bandes simultanees (et ponctuelles) d'un bootstrap, par graphique : cond
# (regime interieur) et incond, rendues par les fonctions du moteur.
nb_bande <- function(e) list(bandes = as.data.frame(e$bandes), k = e$k, taux = e$taux_global_simultane, B_eff = e$B_eff)
nb_bandes <- function(b, x) {
  er <- engine_enveloppes_regime(b, x, sort(stats::qnorm(stats::ppoints(length(x)))))
  q <- engine_enveloppe_qq(b$z_boot, length(x))
  vide <- list(bandes = NULL, k = NA_integer_, taux = NA_real_, B_eff = 0L)
  list(qq = list(cond = if (is.null(er$qq)) vide else nb_bande(er$qq),
                 incond = nb_bande(c(list(bandes = q$bandes), q$info))),
       spread = list(cond = if (is.null(er$spread)) vide else nb_bande(er$spread),
                     incond = nb_bande(engine_enveloppe_spread(b$z_boot, x))))
}
# Controle (2) : comparaison cmp (comparer_objets()) des enveloppes
# recalculees a la reference.
nb_ecarts_reference <- function(cmp) {
  if (isTRUE(cmp$conforme) && isTRUE(cmp$n_feuilles > 0L)) return(character(0))
  sprintf("enveloppes recalculees non conformes a la reference : %d feuilles, %d ecart(s) ; %s", cmp$n_feuilles,
          cmp$n_ecarts, paste(utils::head(cmp$ecarts$chemin, 5L), collapse = ", "))
}
# Controle (3) : le compte (4.17) refait sur les courbes L redonne le taux de
# la bande e du moteur.
nb_compte_conforme <- function(L, e)
  !is.na(e$k) && nrow(L) == e$B_eff &&
    identical(env_compte_417(L, e$bandes$sim_bas, e$bandes$sim_haut) / e$B_eff, e$taux)
# Controle (3), bilan : c3, booleens nommes par bande ; attendues bandes.
nb_ecarts_417 <- function(c3, attendues) {
  if (!length(c3) || length(c3) != attendues) return(sprintf("%d bandes controlees au lieu de %d", length(c3), as.integer(attendues)))
  sprintf("%s : compte (4.17) different du taux du moteur", names(c3)[!c3 %in% TRUE])
}
# Controle (1) : md5 nommes au debut et a la fin.
nb_ecarts_md5 <- function(debut, fin) {
  if (!length(debut) || !identical(names(debut), names(fin))) return("empreintes absentes ou non appariees")
  ko <- is.na(debut) | is.na(fin) | debut != fin
  sprintf("%s : md5 %s au debut, %s a la fin", names(debut)[ko], debut[ko], fin[ko])
}
# Controle (4). cellules : une ligne par bootstrap de bandes (jeu, g,
# variante, retenus, k_qq_cond, k_qq_incond, k_spread_cond, k_spread_incond) ;
# independants : une ligne par jeu (jeu, variante, n_int, n_tous, n_regime,
# n_bord), n_regime = nombre de courbes independantes dont le regime est
# connu.
nb_ecarts_effectifs <- function(cellules, independants, jeux, G, min_retenus, min_ind) {
  if (!nrow(cellules) || !nrow(independants) || !length(jeux)) return("aucun bootstrap a controler")
  e <- character(0)
  for (j in jeux) {
    n <- length(unique(cellules$g[cellules$jeu == j]))
    if (n != G) e <- c(e, sprintf("jeu %s : %d graines au lieu de %d", j, n, as.integer(G)))
    if (sum(independants$jeu == j) != 1L) e <- c(e, sprintf("jeu %s : echantillon independant absent ou double", j))
  }
  k <- cellules[, c("k_qq_cond", "k_qq_incond", "k_spread_cond", "k_spread_incond")]
  ko <- which(!(cellules$variante %in% "V3b") | rowSums(is.na(k)) > 0 | !(cellules$retenus >= min_retenus))
  if (length(ko))
    e <- c(e, sprintf("jeu %s, g = %d : variante %s, %d tirages retenus (minimum %d), k* %s", cellules$jeu[ko],
                      as.integer(cellules$g[ko]), cellules$variante[ko], as.integer(cellules$retenus[ko]),
                      as.integer(min_retenus), apply(k[ko, , drop = FALSE], 1L, paste, collapse = "/")))
  ki <- which(!(independants$variante %in% "V3b") | !(independants$n_int >= min_ind) |
                independants$n_regime != independants$n_tous | !(independants$n_bord >= 2))
  if (length(ki))
    e <- c(e, sprintf("jeu %s, echantillon independant : variante %s, %d courbes interieures (minimum %d), %d courbes finies, %d regimes, %d au bord",
                      independants$jeu[ki], independants$variante[ki], as.integer(independants$n_int[ki]),
                      as.integer(min_ind), as.integer(independants$n_tous[ki]),
                      as.integer(independants$n_regime[ki]), as.integer(independants$n_bord[ki])))
  e
}
# Indicatrices de sortie (courbes x graines) des quantites Q1 a Q7 d'un jeu
# et d'un graphique. Lc : courbes independantes du regime interieur ; Lu :
# toutes ; interieur : regime de chaque ligne de Lu ; bandes : une
# list(cond =, incond =) par graine.
nb_indicatrices <- function(Lc, Lu, interieur, bandes) {
  stopifnot(length(interieur) == nrow(Lu), length(bandes) > 0L)
  H <- function(L, v, bas = "sim_bas", haut = "sim_haut")
    vapply(bandes, function(s) env_sorties(L, s[[v]]$bandes[[bas]], s[[v]]$bandes[[haut]]), logical(nrow(L)))
  Hc <- H(Lc, "cond"); Hu <- H(Lc, "incond"); Hm <- H(Lu, "incond")
  list(cond_int = Hc, incond_int = Hu, diff = Hu - Hc,
       cond_seule = Hc & !Hu, incond_seule = Hu & !Hc, des_deux = Hc & Hu, une_ou_autre = Hc | Hu,
       incond_tous = Hm, incond_bord = Hm[!interieur, , drop = FALSE],
       ponct_cond_int = H(Lc, "cond", "bas", "haut"), cond_tous = H(Lu, "cond"))
}
# Phrase de T2 sur les cibles non atteintes (plafond de 25 (B + 1) tirages du
# moteur), par jeu ; toujours rendue, y compris quand toutes sont atteintes.
nb_mention_plafond <- function(cellules, independants, B, B_ind) {
  stopifnot(nrow(cellules) > 0L, nrow(independants) > 0L)
  l <- character(0)
  for (j in independants$jeu) {
    n <- sum(cellules$retenus[cellules$jeu == j] < B); i <- independants$n_int[independants$jeu == j]
    if (n) l <- c(l, sprintf("jeu %s, %d bootstrap(s) de bandes sur %d (minimum %d tirages retenus au lieu de %d)", j, n,
                             sum(cellules$jeu == j), as.integer(min(cellules$retenus[cellules$jeu == j])), as.integer(B)))
    if (i < B_ind) l <- c(l, sprintf("jeu %s, \u00e9chantillon ind\u00e9pendant (%d courbes int\u00e9rieures au lieu de %d)", j,
                                     as.integer(i), as.integer(B_ind)))
  }
  if (!length(l)) return("Le plafond de tirages du moteur n'est atteint par aucun bootstrap ; toutes les cibles sont remplies.")
  paste0("Plafond de tirages du moteur atteint avant la cible : ", paste(l, collapse = " ; "),
         ". Les taux et leurs erreurs sont calcul\u00e9s sur les effectifs obtenus.")
}
# Controle (6) : classes de Q7, nommees par cellule.
nb_ecarts_negatif <- function(classes, attendues = 6L) {
  if (length(classes) != attendues) return(sprintf("%d cellules au lieu de %d", length(classes), attendues))
  ko <- is.na(classes) | classes != "hors niveau"
  sprintf("cellule %s : Q7 %s, attendu hors niveau", names(classes)[ko], classes[ko])
}

# --- Gardes de --ecrire, avant tout calcul -----------------------------------
EMPREINTE_MOTEUR <- unname(tools::md5sum(file.path(RACINE, "R", "engine.R")))
empreintes <- function() {
  aides <- file.path(DOSSIER_SCRIPT, basename(OUTILS_MESURE_ENVELOPPES))
  norm <- function(x) normalizePath(x, winslash = "/", mustWork = FALSE)
  sprintf("%s ; %s %s%s", empreintes_code(SCRIPT), OUTILS_MESURE_ENVELOPPES, unname(tools::md5sum(aides)),
          if (identical(norm(aides), norm(file.path(RACINE, OUTILS_MESURE_ENVELOPPES)))) "" else " (hors d\u00e9p\u00f4t)")
}
md5_code <- function() {
  f <- c("R/engine.R" = file.path(RACINE, "R", "engine.R"),
         script = if (is.na(FICHIER_SCRIPT)) file.path(RACINE, SCRIPT) else FICHIER_SCRIPT,
         outils_tests = file.path(DOSSIER_SCRIPT, "outils_tests.R"),
         outils_mesure_dw = file.path(DOSSIER_SCRIPT, "outils_mesure_dw.R"),
         outils_mesure_enveloppes = file.path(DOSSIER_SCRIPT, "outils_mesure_enveloppes.R"))
  stats::setNames(unname(tools::md5sum(f)), names(f))
}
DATE_SORTIE <- format(Sys.Date(), "%Y%m%d")
CIBLES <- file.path(RACINE, "docs", "tableaux",
                    paste0(DATE_SORTIE, "-issue667-niveau-bandes-regime", c(".md", "-brut.tsv")))
gardes_ecrire <- function() {
  nv <- motifs_non_versionnable(commit_depot(SCRIPT), empreintes(), "de l'ex\u00e9cution")
  # commit_depot() ne controle le suivi par git que du fichier passe.
  if (grepl("script non suivi", commit_depot(OUTILS_MESURE_ENVELOPPES), fixed = TRUE))
    nv <- c(nv, paste(OUTILS_MESURE_ENVELOPPES, "non suivi par git"))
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
COMMIT <- commit_depot(SCRIPT)
EMPREINTES <- empreintes()
MD5_DEBUT <- md5_code()

G_PLAN <- if (OPT_ESSAI) 2L else NB_G
B_IND <- if (OPT_ESSAI) 1000L else NB_B_IND
MIN_IND <- B_IND %/% 2L
BASE <- if (OPT_ESSAI) NB_GRAINE_BASE_ESSAI else NB_GRAINE_BASE
GRAINES <- nb_graines(BASE, G_PLAN)

ecrire_console <- function(x) writeLines(enc2utf8(x), useBytes = TRUE)
refuser <- function(lignes) { message(paste(lignes, collapse = "\n")); quit(status = 1L) }
bloquer <- function(numero, ecarts)
  if (length(ecarts)) refuser(c(paste0("CONTROLE BLOQUANT (", numero, ") : ", utils::head(ecarts, 20L)),
                                sprintf("%d ecart(s) au controle (%d) ; aucun tableau produit.", length(ecarts), numero)))
t_debut <- Sys.time()
secondes <- function(t0) as.numeric(difftime(Sys.time(), t0, units = "secs"))
ecrire_console(sprintf("Niveau des bandes (#667) : %d graines par jeu, %d processus%s.", G_PLAN, NB_PROC,
                       if (OPT_ESSAI) " (essai, non versionnable)" else ""))
bloquer(5L, nb_ecarts_graines(GRAINES))

# --- Controle (2) : reference premium_interieur ------------------------------
j2 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln_interieur.csv"))
j1 <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
f_j2 <- usp_ajuster(j2$xt, j2$yt)
C2 <- local({
  attendu <- readRDS(chemin_reference("premium_interieur"))$plots_data$enveloppes_regime
  b <- usp_bootstrap(f_j2, B = NB_B, seed = NB_GRAINE_REFERENCE)
  comparer_objets(attendu, engine_enveloppes_regime(b, j2$xt, attendu$qq$bandes$theorique))
})
bloquer(2L, nb_ecarts_reference(C2))
ecrire_console(sprintf("Contr\u00f4le (2) : %d feuilles, %d \u00e9cart (%.0f s).", C2$n_feuilles, C2$n_ecarts, secondes(t_debut)))

# --- Jeux ---------------------------------------------------------------------
JEUX <- list(J2 = list(x = j2$xt, y = j2$yt, essai = NA_integer_, graine = NA_real_, fit = f_j2),
             S2 = nb_simuler_jeu(j2$xt, j2$yt, GRAINES$choix[1L, ], GRAINES$part[1L, ]),
             S1 = nb_simuler_jeu(j1$xt, j1$yt, GRAINES$choix[2L, ], GRAINES$part[2L, ]))
stopifnot(identical(names(JEUX), NB_JEUX),
          !usp_regime(JEUX$J2$fit$delta, JEUX$J2$x)$delta_au_bord)

# --- Bootstraps ----------------------------------------------------------------
# g = 0 : echantillon independant du jeu. Les plus longs d'abord ; le resultat
# de chaque tache ne depend que de sa graine.
TACHES <- expand.grid(g = 0:G_PLAN, rang = 1:3)
TACHES <- TACHES[order(TACHES$g > 0L, -TACHES$rang, TACHES$g), ]
faire <- function(i) {
  g <- TACHES$g[i]; rang <- TACHES$rang[i]; J <- JEUX[[rang]]
  b <- if (g == 0L) usp_bootstrap(J$fit, B = B_IND, seed = GRAINES$independant[rang])
       else usp_bootstrap(J$fit, B = NB_B, seed = GRAINES$bandes[rang, g])
  r <- list(z_boot = b$z_boot, z_boot_regime = b$z_boot_regime, variante = b$p_mc_regime$variante,
            retenus = if (is.matrix(b$z_boot_regime)) nrow(b$z_boot_regime) else 0L,
            tirages = b$p_mc_regime$tirages)
  if (g == 0L) r$interieur <- vapply(b$delta_boot, function(d) !usp_regime(d, J$x)$delta_au_bord, logical(1))
  else {
    r$bandes <- nb_bandes(b, J$x)
    r$c3 <- unlist(lapply(stats::setNames(nm = names(NB_COURBES)), function(gr)
      vapply(c(cond = "cond", incond = "incond"), function(v) {
        Z <- if (v == "cond") b$z_boot_regime else b$z_boot
        is.matrix(Z) && nb_compte_conforme(NB_COURBES[[gr]](Z, J$x), r$bandes[[gr]][[v]])
      }, logical(1))))
  }
  r
}
RES <- parallel::mclapply(seq_len(nrow(TACHES)), faire, mc.cores = NB_PROC, mc.preschedule = FALSE)
if (!all(vapply(RES, is.list, logical(1))))
  stop("bootstraps : un processus a echoue : ", paste(unique(unlist(Filter(is.character, RES))), collapse = " ; "))
ecrire_console(sprintf("Bootstraps : %d en %.0f s.", length(RES), secondes(t_debut)))
resultat <- function(rang, g) RES[[which(TACHES$rang == rang & TACHES$g == g)]]

# --- Controles (4), (5) et (3) -------------------------------------------------
CELLULES <- do.call(rbind, lapply(1:3, function(rang) do.call(rbind, lapply(seq_len(G_PLAN), function(g) {
  r <- resultat(rang, g); b <- r$bandes
  data.frame(jeu = NB_JEUX[rang], g = g, graine = GRAINES$bandes[rang, g], variante = r$variante,
             retenus = r$retenus, tirages = r$tirages,
             k_qq_cond = b$qq$cond$k, k_qq_incond = b$qq$incond$k,
             k_spread_cond = b$spread$cond$k, k_spread_incond = b$spread$incond$k)
}))))
INDEPENDANTS <- do.call(rbind, lapply(1:3, function(rang) {
  r <- resultat(rang, 0L); n_tous <- nrow(env_lignes_finies(r$z_boot))
  data.frame(jeu = NB_JEUX[rang], variante = r$variante, tirages = r$tirages, n_int = r$retenus, n_tous = n_tous,
             n_regime = length(r$interieur), n_bord = sum(!r$interieur))
}))
bloquer(4L, nb_ecarts_effectifs(CELLULES, INDEPENDANTS, NB_JEUX, G_PLAN, ENVELOPPE_QQ_B_MIN_SIM, MIN_IND))
COMMUNES <- vapply(1:3, function(rang) {
  empiler <- function(gs) do.call(rbind, lapply(gs, function(g) rbind(resultat(rang, g)$z_boot, resultat(rang, g)$z_boot_regime)))
  nb_lignes_communes(empiler(seq_len(G_PLAN)), empiler(0L))
}, numeric(1))
bloquer(5L, sprintf("jeu %s : %d ligne(s) z* commune(s)", NB_JEUX[COMMUNES > 0], as.integer(COMMUNES[COMMUNES > 0])))
C3 <- unlist(lapply(1:3, function(rang) lapply(seq_len(G_PLAN), function(g)
  stats::setNames(resultat(rang, g)$c3, sprintf("jeu %s, g = %d, %s", NB_JEUX[rang], g, names(resultat(rang, g)$c3))))))
bloquer(3L, nb_ecarts_417(C3, 3L * G_PLAN * 4L))

# --- Indicatrices, estimations, brut -------------------------------------------
ESTIMATIONS <- list(); BRUT <- list()
for (rang in 1:3) {
  jeu <- NB_JEUX[rang]; J <- JEUX[[rang]]; I <- resultat(rang, 0L)
  for (gr in names(NB_COURBES)) {
    bandes <- lapply(seq_len(G_PLAN), function(g) resultat(rang, g)$bandes[[gr]])
    Lc <- NB_COURBES[[gr]](I$z_boot_regime, J$x); Lu <- NB_COURBES[[gr]](I$z_boot, J$x)
    H <- nb_indicatrices(Lc, Lu, I$interieur, bandes)
    ESTIMATIONS[[paste(jeu, gr)]] <- list(jeu = jeu, gr = gr, Q = t(vapply(H, env_estimer, numeric(6))),
                                         k_cond = vapply(bandes, function(s) as.numeric(s$cond$k), numeric(1)),
                                         k_incond = vapply(bandes, function(s) as.numeric(s$incond$k), numeric(1)))
    comptes <- function(n) colSums(H[[n]])
    BRUT[[paste(jeu, gr)]] <- data.frame(
      jeu = jeu, graphique = gr, g = seq_len(G_PLAN), graine = sprintf("%.0f", GRAINES$bandes[rang, ]),
      k_cond = ESTIMATIONS[[paste(jeu, gr)]]$k_cond, k_incond = ESTIMATIONS[[paste(jeu, gr)]]$k_incond,
      B_eff_cond = vapply(bandes, function(s) as.numeric(s$cond$B_eff), numeric(1)),
      B_eff_incond = vapply(bandes, function(s) as.numeric(s$incond$B_eff), numeric(1)),
      tirages = CELLULES$tirages[CELLULES$jeu == jeu],
      taux_417_cond = sprintf("%.17g", vapply(bandes, function(s) s$cond$taux, numeric(1))),
      taux_417_incond = sprintf("%.17g", vapply(bandes, function(s) s$incond$taux, numeric(1))),
      n_int = nrow(Lc), cond_int = comptes("cond_int"), incond_int = comptes("incond_int"),
      cond_seule = comptes("cond_seule"), incond_seule = comptes("incond_seule"), des_deux = comptes("des_deux"),
      une_ou_autre = comptes("une_ou_autre"), ponct_cond_int = comptes("ponct_cond_int"),
      n_tous = nrow(Lu), incond_tous = comptes("incond_tous"), cond_tous = comptes("cond_tous"),
      n_bord = sum(!I$interieur), incond_bord = comptes("incond_bord"))
  }
}
BRUT <- do.call(rbind, BRUT)

# --- Controles (6) et (1), classes K1 et K2 ------------------------------------
classer <- function(quantite, f) vapply(ESTIMATIONS, function(e) f(e$Q[quantite, ]), "")
K1 <- classer("cond_int", env_classer_niveau)
K2 <- classer("diff", env_classer_ecart)
C6 <- nb_ecarts_negatif(classer("cond_tous", env_classer_niveau))
if (!OPT_ESSAI) bloquer(6L, C6)
bloquer(1L, nb_ecarts_md5(MD5_DEBUT, md5_code()))

# --- Sortie markdown -------------------------------------------------------------
num <- function(x, d = 4) ifelse(is.na(x), "\u2014", sub(".", ",", sprintf(paste0("%.", d, "f"), x), fixed = TRUE))
pc <- function(x) num(100 * x, 2)
ic <- function(e) sprintf("[%s ; %s]", pc(e[["bas"]]), pc(e[["haut"]]))
ligne_md <- function(...) paste0("| ", paste(..., sep = " | "), " |")
entete_md <- function(cols) c(ligne_md(paste(cols, collapse = " | ")), ligne_md(paste(rep("---", length(cols)), collapse = " | ")))
plage <- function(v) if (min(v) == max(v)) sprintf("%.0f", min(v)) else sprintf("%.0f \u00e0 %.0f", min(v), max(v))
suite <- function(v, d) paste(sub(".", ",", as.character(signif(v, d)), fixed = TRUE), collapse = " ; ")
TXT_CLASSE <- c("au niveau" = "au niveau", "hors niveau" = "hors niveau", "non tranche" = "non tranch\u00e9",
                "sort moins souvent" = "sort moins souvent", "sort plus souvent" = "sort plus souvent",
                "ecart non etabli" = "\u00e9cart non \u00e9tabli")
par_cellule <- function(f) unname(unlist(lapply(names(ESTIMATIONS), function(n) f(n, ESTIMATIONS[[n]]))))
nom <- function(e) NB_GRAPHIQUES[[e$gr]]
ligne_q <- function(e, q, libelle) {
  v <- e$Q[q, ]
  ligne_md(e$jeu, nom(e), libelle, pc(v[["taux"]]), pc(v[["err"]]), ic(v), pc(v[["min"]]), pc(v[["max"]]))
}
COLS_Q <- c("Jeu", "Graphique", "Quantit\u00e9", "Taux", "Erreur MC", "IC 95 %", "Min. des graines", "Max. des graines")

t3 <- par_cellule(function(n, e) {
  v <- e$Q["cond_int", ]
  ligne_md(e$jeu, nom(e), plage(e$k_cond), pc(v[["taux"]]), pc(v[["err"]]), ic(v), pc(v[["min"]]), pc(v[["max"]]),
           TXT_CLASSE[[K1[[n]]]])
})
t4 <- par_cellule(function(n, e) {
  u <- e$Q["incond_int", ]; d <- e$Q["diff", ]
  ligne_md(e$jeu, nom(e), plage(e$k_incond), pc(u[["taux"]]), pc(u[["err"]]), ic(u), pc(d[["taux"]]), pc(d[["err"]]),
           ic(d), TXT_CLASSE[[K2[[n]]]])
})
t5 <- par_cellule(function(n, e) c(ligne_q(e, "cond_seule", "conditionnelle seule"),
                                   ligne_q(e, "incond_seule", "inconditionnelle seule"),
                                   ligne_q(e, "des_deux", "les deux"),
                                   ligne_q(e, "une_ou_autre", "l'une ou l'autre")))
t6 <- par_cellule(function(n, e) c(ligne_q(e, "incond_tous", "inconditionnelle, toutes les courbes"),
                                   ligne_q(e, "incond_bord", "inconditionnelle, courbes au bord"),
                                   ligne_q(e, "ponct_cond_int", "ponctuelle conditionnelle, r\u00e9gime int\u00e9rieur")))
t7 <- par_cellule(function(n, e) {
  v <- e$Q["cond_tous", ]
  ligne_md(e$jeu, nom(e), pc(v[["taux"]]), pc(v[["err"]]), ic(v), pc(v[["min"]]), pc(v[["max"]]),
           TXT_CLASSE[[env_classer_niveau(v)]])
})

brut_tsv <- c(paste(names(BRUT), collapse = "\t"), do.call(paste, c(BRUT, sep = "\t")))

sortie <- function(md5_tsv) c(
  "## Niveau des bandes simultan\u00e9es \u00e0 \u03b4 estim\u00e9 int\u00e9rieur, T = 8 (issue #667)",
  "",
  paste("Constat de simulation dans le monde du bootstrap : la courbe et la bande partagent les param\u00e8tres du mod\u00e8le",
        "ajust\u00e9. Le niveau sous le vrai mod\u00e8le \u00e0 T = 8, la puissance de la lecture et un principe qui fonderait",
        "le conditionnement ne sont pas \u00e9tablis. Trois jeux, deux profils de volumes, une taille T : aucune",
        "port\u00e9e g\u00e9n\u00e9rale. Taux en %. Intervalles \u00e0 95 % (Student \u00e0 G - 1 degr\u00e9s de libert\u00e9), par cellule, sans",
        "correction de multiplicit\u00e9 ; l'erreur de Monte-Carlo d\u00e9pend du nombre de graines, de courbes et de",
        "r\u00e9plications, non de T."),
  if (OPT_ESSAI) c("", "**ESSAI (--essai) : sortie de mise au point, non versionnable ; aucune lecture n'en est \u00e0 citer.**"),
  "",
  paste("Protocole et crit\u00e8re de lecture, fix\u00e9s avant l'ex\u00e9cution : en-t\u00eate de", SCRIPT, "(sp\u00e9cification",
        "d'actuary, \u00a7 2). Sortie d'une courbe : au moins une valeur strictement hors de la bande."),
  "", "### T0 -- contexte", "", entete_md(c("Grandeur", "Valeur")),
  ligne_md("Commit", COMMIT),
  ligne_md("md5 de R/engine.R", EMPREINTE_MOTEUR),
  ligne_md("Empreintes md5 du code ex\u00e9cut\u00e9", EMPREINTES),
  ligne_md("Plateforme", plateforme_calcul()),
  ligne_md("G\u00e9n\u00e9rateur", paste(ENGINE_RNG_KIND, collapse = " / ")),
  ligne_md("Graines", sprintf(paste("bandes %.0f + 1000 x rang + g ; courbes ind\u00e9pendantes %.0f + rang ; choix des jeux",
                                    "simul\u00e9s %.0f + 1000 x rang + essai ; part int\u00e9rieure %.0f + 1000 x rang + essai ;",
                                    "flux compl\u00e9mentaire : graine + %d"),
                              BASE, BASE + 900000, BASE + 500000, BASE + 800000, as.integer(DECALAGE_GRAINE_FLUX_REGIME))),
  ligne_md("Plan", sprintf("G = %d bootstraps de B = %d par jeu ; bootstrap ind\u00e9pendant de B = %d par jeu",
                           G_PLAN, NB_B, B_IND)),
  ligne_md("Essai", if (OPT_ESSAI) "oui" else "non"),
  ligne_md("Dur\u00e9e", sprintf("%.0f s au total (%d processus)", secondes(t_debut), NB_PROC)),
  ligne_md("Comptes (-brut.tsv)", if (is.na(md5_tsv)) "non \u00e9crits" else sprintf("%s, md5 %s", basename(CIBLES[2]), md5_tsv)),
  "", "### T1 -- jeux", "",
  entete_md(c("Jeu", "Rang", "Volumes x", "Montants y", "\u03b4 estim\u00e9", "\u03c3 estim\u00e9", "Essai retenu", "Graine retenue",
              "Graines refus\u00e9es (a) ; (b)", "Part int\u00e9rieure au choix")),
  vapply(1:3, function(rang) {
    J <- JEUX[[rang]]
    ligne_md(NB_JEUX[rang], rang, suite(J$x, 6), suite(J$y, 6), num(J$fit$delta), num(J$fit$sigma),
             if (is.na(J$essai)) "\u2014 (fichier)" else J$essai,
             if (is.na(J$essai)) "\u2014" else sprintf("%.0f", J$graine),
             if (is.na(J$essai)) "\u2014" else sprintf("%d ; %d", J$refus[["a"]], J$refus[["b"]]),
             if (is.na(J$essai)) "\u2014" else sprintf("%s %% (%d sur %d)", pc(J$interieurs / NB_PART_TIRAGES),
                                                      as.integer(J$interieurs), NB_PART_TIRAGES))
  }, ""),
  "", paste("Choix des jeux simul\u00e9s : premi\u00e8re graine \u00e0 (a) \u03b4 estim\u00e9 int\u00e9rieur et (b) part int\u00e9rieure",
            "estim\u00e9e d'au moins 3 %, \u00e9valu\u00e9e avant tout bootstrap et sans calculer de bande. La mesure ne dit rien",
            "des jeux dont la part int\u00e9rieure est plus faible."),
  "", "### T2 -- effectifs", "",
  paste("Bootstraps de bandes : plages sur les graines. Courbes ind\u00e9pendantes : nombre du r\u00e9gime int\u00e9rieur, nombre",
        "de toutes les courbes \u00e0 r\u00e9sidus finis, dont au bord."), "",
  entete_md(c("Jeu", "Tirages retenus par bootstrap", "Tirages par bootstrap", "Courbes int\u00e9rieures", "Toutes les courbes",
              "Au bord", "Part int\u00e9rieure", "Tirages du bootstrap ind\u00e9pendant")),
  vapply(1:3, function(rang) {
    c_j <- CELLULES[CELLULES$jeu == NB_JEUX[rang], ]; i_j <- INDEPENDANTS[INDEPENDANTS$jeu == NB_JEUX[rang], ]
    ligne_md(NB_JEUX[rang], plage(c_j$retenus), plage(c_j$tirages), i_j$n_int, i_j$n_tous, i_j$n_bord,
             pc(mean(resultat(rang, 0L)$interieur)), sprintf("%.0f", i_j$tirages))
  }, ""),
  "", nb_mention_plafond(CELLULES, INDEPENDANTS, NB_B, B_IND),
  "", "### T3 -- bande conditionnelle, courbes du r\u00e9gime int\u00e9rieur (Q1, crit\u00e8re K1)", "",
  "Marge fix\u00e9e avant la mesure : [8 ; 12] %.", "",
  entete_md(c("Jeu", "Graphique", "k*", "Taux", "Erreur MC", "IC 95 %", "Min. des graines", "Max. des graines", "K1")),
  t3,
  "", "### T4 -- bande inconditionnelle, m\u00eames courbes (Q2), et \u00e9cart appari\u00e9 (Q3, crit\u00e8re K2)", "",
  entete_md(c("Jeu", "Graphique", "k* incond.", "Taux", "Erreur MC", "IC 95 %", "\u00c9cart incond. - cond.",
              "Erreur MC de l'\u00e9cart", "IC 95 % de l'\u00e9cart", "K2")),
  t4,
  "", "### T5 -- d\u00e9saccord des deux bandes, courbes du r\u00e9gime int\u00e9rieur (Q4, sans crit\u00e8re)", "",
  entete_md(COLS_Q),
  t5,
  "", "### T6 -- descriptif (Q5 et Q6, sans crit\u00e8re)", "",
  entete_md(COLS_Q),
  t6,
  "", "### T7 -- cas n\u00e9gatif de la mesure : bande conditionnelle, toutes les courbes (Q7)", "",
  "La mesure doit voir cet \u00e9cart : \u00ab hors niveau \u00bb attendu dans les six cellules (contr\u00f4le 6).", "",
  entete_md(c("Jeu", "Graphique", "Taux", "Erreur MC", "IC 95 %", "Min. des graines", "Max. des graines", "Classe")),
  t7,
  "", "### T8 -- contr\u00f4les bloquants", "", entete_md(c("Contr\u00f4le", "Port\u00e9e", "R\u00e9sultat")),
  ligne_md("(1) md5 du moteur et du code identiques au d\u00e9but et \u00e0 la fin", sprintf("%d fichiers", length(MD5_DEBUT)), "OK"),
  ligne_md("(2) enveloppes de premium_interieur recalcul\u00e9es = r\u00e9f\u00e9rence",
           sprintf("%d feuilles, %d \u00e9cart", C2$n_feuilles, C2$n_ecarts), "OK"),
  ligne_md("(3) compte (4.17) des courbes recalcul\u00e9es = taux du moteur", sprintf("%d bandes", length(C3)), "OK"),
  ligne_md(sprintf("(4) V3b, k* d\u00e9fini, au moins %d tirages retenus ; au moins %d courbes int\u00e9rieures ; %d graines",
                   as.integer(ENVELOPPE_QQ_B_MIN_SIM), MIN_IND, G_PLAN),
           sprintf("%d bootstraps et %d \u00e9chantillons ind\u00e9pendants ; minimum %.0f tirages retenus", nrow(CELLULES),
                   nrow(INDEPENDANTS), min(CELLULES$retenus)), "OK"),
  ligne_md("(5) graines distinctes ; aucune ligne z* commune", sprintf("%d jeux", length(COMMUNES)), "OK"),
  ligne_md("(6) Q7 hors niveau dans les six cellules", "six cellules",
           if (!OPT_ESSAI) "OK" else sprintf("sans objet (essai) ; %d cellule(s) hors attendu", length(C6))))

ecrire_fichier <- function(f, lignes) {
  con <- file(f, open = "wb")
  writeLines(enc2utf8(lignes), con, useBytes = TRUE)
  close(con)
}
# La sortie est construite une fois et imprimee AVANT les gardes finales ; le
# md5 des comptes est lu sur une copie temporaire ecrite par la meme fonction.
MD5_TSV <- if (!OPT_ECRIRE) NA_character_ else {
  f_tmp <- tempfile("brut667_"); ecrire_fichier(f_tmp, brut_tsv); unname(tools::md5sum(f_tmp))
}
SORTIE <- sortie(MD5_TSV)
ecrire_console(SORTIE)
if (OPT_ECRIRE) {
  gardes_ecrire()   # l'etat du depot a pu changer pendant le calcul
  if (!identical(commit_depot(SCRIPT), COMMIT) || !identical(empreintes(), EMPREINTES) ||
      !identical(unname(tools::md5sum(file.path(RACINE, "R", "engine.R"))), EMPREINTE_MOTEUR))
    stop("--ecrire refuse : commit ou code modifie pendant le calcul", call. = FALSE)
  ecrire_fichier(CIBLES[2], brut_tsv)
  ecrire_fichier(CIBLES[1], SORTIE)
  ecrire_console(c("", paste("Ecrit :", CIBLES)))
}
if (!OPT_ESSAI && any(K1 == "hors niveau")) {
  message("ARRET (K1) : cellule(s) hors niveau : ", paste(names(K1)[K1 == "hors niveau"], collapse = ", "),
          " ; retour a actuary avant tout texte.")
  quit(status = 2L)
}
