###############################################################################
#  tests/calibration_regime_p_exactes_t8.R  --  NIVEAU DES p EXACTES DU MOTEUR
#  PAR REGIME DE delta CHAPEAU, A T = 8 (issue #661)
#
#  OUTIL DE MESURE HORS CI : ni batterie de tests, ni generateur de
#  references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom sans
#  prefixe test_), ni par test_reproductibilite.R. Aucune modification du
#  moteur. R base + stats (parallel et tools, livres avec R).
#  Specification : docs/revues/20261224-b4-bartels-lecture-conjointe/
#  actuary-1-specification.md, parties D.1 (protocole) et D.2 (critere de
#  lecture). Sortie markdown sur la console (UTF-8) ; fichiers de
#  docs/tableaux/ ecrits sur --ecrire seulement.
#
#  PROTOCOLE (D.1)
#  Huit lignes a p exacte, chaque p calculee par la fonction de la ligne :
#    sur f$z   : Durbin-Watson dw_p_exacte() ; suites runs_p_exacte() ;
#                Bartels bartels_p_exacte() ; Smirnov stats::ks.test(),
#                partition x > median(x) ;
#    sur r=y/x : Spearman contre le volume et contre le temps
#                stats::cor.test(exact = TRUE) ; Mann-Kendall
#                mk_p_exacte(plancher = 0) ; Cox-Stuart
#                test_cox_stuart(plancher = 0)$p.
#  Aplatissement des ex aequo comme dans usp_tests() (z pour Smirnov, r et x
#  pour Spearman), sans effet hors ex aequo. Shapiro-Wilk a loi nulle
#  simulee n'est plus une ligne d'usp_tests() (#302) : il n'est pas mesure.
#  Quatre plans, tous conformes au modele reglementaire, T = 8. Sous P1 et P3
#  (pi vrai constant), les r_t sont i.i.d. et l'ecart mesure a pi chapeau
#  constant vient de la seule selection par le regime ; sous P2 et P4 (pi vrai
#  variable), il reunit cette selection et l'inegale dispersion des r_t et
#  des z_t :
#    P1 : volumes J1 (tests/donnees/donnees_ln.csv), beta et gamma ajustes a
#         J1, delta vrai 1 ;
#    P2 : volumes J2 (tests/donnees/donnees_ln_interieur.csv), beta, gamma et
#         delta ajustes a J2 (0,664) ;
#    P3 : J2, beta et gamma de J2, delta vrai 1 ;
#    P4 : J2, beta et gamma de J2, delta vrai 0.
#  R jeux par plan (20 000 par defaut), pi_t = usp_pi(delta, gamma, x),
#  y = exp(log(beta x) - 1/(2 pi) + eps / sqrt(pi)). Innovations eps :
#  engine_sous_graine(41000000 + rang du plan,
#  matrix(rnorm(R * 8), R, 8, byrow = TRUE)) ; les jeux 1..R' d'une execution
#  a R' < R sont les R' premiers de l'execution a R. Reajustement par
#  usp_ajuster() ; regime par usp_regime()$pi_constant. Aucune p Monte-Carlo,
#  donc pas de B : l'incertitude vient de R seul. Le resultat ne depend pas du
#  nombre de processus (tous les tirages precedent le calcul).
#
#  CONVENTION DE SEUIL : un rejet est p < seuil, INEGALITE STRICTE, comme le
#  verdict de add() (engine.R : p < alpha, ALERTE ou ECHEC ; p < alpha/2,
#  ECHEC ; alpha = 0,10) et les frequences de la section de calibration
#  Monte-Carlo de la documentation (sec:calibration-mc). Seuils 0,10 et 0,05.
#  Une seule exception, le repere ajoute pour Cox-Stuart par D.1 :
#  p <= 0,125 (inegalite large, a 1e-9 pres en relatif), de taille 0,125.
#
#  Tailles exactes de reference : enumeration des 8! = 40 320 ordres
#  (engine_permutations(8)) par les memes fonctions, comparee au tableau de
#  D.1 (controle bloquant). Durbin-Watson n'est pas une statistique de rang :
#  sa taille est le seuil, par continuite de sa loi sous erreurs normales ;
#  elle n'est pas enumeree.
#
#  CRITERE DE LECTURE (D.2), fixe avant toute execution officielle, applique
#  par le code a la MESURE PRINCIPALE (sachant pi chapeau constant), cellule
#  par cellule (plan, ligne, seuil), reference = taille exacte, intervalle de
#  Clopper-Pearson a 95 %, bande [ref/2 ; 3 ref/2] (convention, pas
#  theoreme) :
#    compatible            : la reference est dans l'intervalle ;
#    ecart mineur          : reference hors de l'intervalle, estimation dans
#                            la bande ;
#    distorsion materielle : intervalle disjoint de la bande (conservatrice
#                            sous la bande, liberale au-dessus) ;
#    ecart non tranche     : les autres cas ;
#    bande non appliquee si ref < 2/n : la lecture est alors "compatible" ou
#                            "ecart a examiner".
#  Suites, completees avant l'execution officielle (tableau de D.2 ; avis
#  d'actuary du 25/12/2026 pour les cas que D.2 ne fixe pas). Cote d'un ecart
#  non tranche ou d'une distorsion : conservateur si le taux est sous la
#  taille exacte, liberal s'il est au-dessus. Les suites se cumulent ; l'arret
#  prime.
#    compatible ou ecart mineur partout  -> tableau et phrases du document,
#                                           cote de chaque ecart dit ;
#    distorsion materielle ou ecart non
#    tranche, cote CONSERVATEUR          -> documente avec son intervalle,
#                                           aucune modification du moteur : aux
#                                           seuils et sous les plans mesures, la
#                                           ligne rejette moins souvent que sa
#                                           taille exacte, au prix de la
#                                           puissance (constat de simulation,
#                                           non une borne) ;
#    distorsion materielle LIBERALE sur
#    une ligne a verdict                 -> ARRET, retour a actuary, puis
#                                           question au mainteneur (option (c)
#                                           de CV-18) ;
#    ecart non tranche, cote LIBERAL, sur
#    une ligne a verdict                 -> ARRET, retour a actuary, qui dit si
#                                           la question va au mainteneur ;
#    distorsion materielle ou ecart non
#    tranche, cote LIBERAL, sur un
#    diagnostic                          -> documente avec son intervalle, sans
#                                           arret (aucun verdict n'en depend) ;
#                                           phrase du document soumise a actuary
#                                           avant redaction ;
#    ecart a examiner, ou n = 0          -> ARRET, retour a actuary (anomalie :
#                                           cas exclu par les controles (3) et
#                                           (5) au protocole R = 20 000).
#  Un arret ne se leve ni par un changement de graine, ni par un changement de
#  R, de seuil ou de bande.
#  Une p non finie sort de n, un reajustement en echec sort de la mesure ; T2
#  les compte. S'il y en a un seul, le tableau est porte a actuary avant toute
#  citation.
#  Connaissance prealable : un apercu a R = 4 000 a ete lu avant que ce critere
#  soit complete. Il a les memes graines : ses jeux sont les 4 000 premiers de
#  chaque plan de l'execution officielle (20 %). Le critere n'est donc pas
#  aveugle a ces jeux.
#  Ligne a verdict : type "test" rendu par le moteur courant ; diagnostic :
#  tout autre type. Le type est lu sur les run_engine() du controle 4, et doit
#  y etre le meme partout.
#  Exclusions attendues par hasard : au plus 5 % des cellules evaluables
#  (mesure principale, n > 0 et taille exacte > 0, repere de Cox-Stuart
#  compris : a taille nulle, aucune exclusion n'est possible). Les intervalles
#  d'un meme plan sont correles ; Smirnov a la meme taille, donc le meme
#  compte, aux deux seuils.
#
#  CONTROLES BLOQUANTS (code de sortie 1 ; aucun fichier de docs/tableaux/
#  n'est ecrit) :
#    (0) tailles enumerees egales au tableau de D.1 (avant toute simulation) ;
#    (1) p ideale (calculee sur les innovations) des quatre lignes sur z, tous
#        jeux, quatre plans : taille exacte dans l'intervalle a 99,9 % ;
#    (2) lignes sur r, tous jeux, P1 et P3 (pi vrai constant) : meme controle,
#        repere de Cox-Stuart compris ;
#    (3) k = 0 pour les suites a 0,05 et pour Cox-Stuart a 0,10 et 0,05, sur
#        tous les comptes (mesure principale, hors regime, tous jeux, p
#        ideale) ;
#    (4) sur les CINQ premiers jeux a pi chapeau constant de chaque plan, les
#        huit p sont finies et identical() aux p_exacte de run_engine(B = 99) ;
#    (5) aucun controle ne porte sur zero jeu.
#  Aux petits effectifs (--essai, petit --R) : un controle (1), (2) ou (3) a
#  n = 0 echoue ; le controle (4) echoue s'il y a moins de cinq jeux a pi
#  chapeau constant sur un plan ; les intervalles de (1) et (2) sont alors
#  larges, et le controle porte peu.
#  Les controles (1) et (2) sont des tests a 99,9 % repetes sur 50 cellules (38
#  distinctes a taille non nulle) : la probabilite d'au moins un faux echec
#  est d'au plus 3,6 %. Regle fixee avant l'execution, sans changement de
#  graine de l'execution officielle :
#    - tout echec : code 1, aucun tableau, retour a actuary ;
#    - echec ISOLE (cellules en echec d'une seule ligne et d'un seul plan, un
#      ou deux seuils, controles (0), (3), (4) et (5) passes) : une
#      confirmation et une seule, sur ces cellules, 80 000 jeux neufs, graine
#      42000000 + rang du plan, memes fonctions. Taille exacte dans
#      l'intervalle a 99 % de chaque cellule : echec attribue au hasard ; un
#      commit du script nomme la cellule admise, l'execution officielle est
#      rejouee aux memes graines, T6 montre l'echec et sa confirmation. Sinon :
#      defaut, aucun tableau avant sa correction ;
#    - echec non isole : traite comme un defaut, sans confirmation ;
#    - controles (0), (3), (4), (5) : deterministes, tout echec est un defaut.
#  La confirmation ne remplace jamais une valeur de l'execution officielle.
#
#  CODES DE SORTIE : 0 ; 1 (usage, garde d'ecriture ou controle bloquant) ;
#  2 (controles passes, ARRET des suites ci-dessus ; les sorties sont ecrites,
#  elles sont la piece a porter a actuary). Sous --essai, la lecture est
#  indicative et ne rend jamais 2.
#
#  Fichiers (--ecrire) : docs/tableaux/<AAAAMMJJ>-issue661-regime-p-exactes.md
#  et <AAAAMMJJ>-issue661-regime-p-exactes-comptes.tsv (n et k par cellule).
#  --ecrire exige R = 20 000, pas d'--essai, --brut, un arbre de travail
#  propre (commit_depot(), motifs_non_versionnable(), #205) et des cibles
#  absentes (garde_ecrasement(), #173). Pas d'option --remplacer : un fichier
#  existant n'est jamais ecrase.
#  --brut FICHIER : valeurs par jeu (hors du depot, jamais ecrase) ; son md5
#  est cite en T0.
#
#  Usage (depuis la racine du depot) :
#      Rscript tests/calibration_regime_p_exactes_t8.R [--R 20000]
#          [--processus 4] [--essai] [--brut FICHIER] [--ecrire]
#  --essai : mise au point, R = 400 par defaut, sortie marquee, non
#  versionnable. --processus : processus paralleles (fork ; 4 par defaut,
#  plafonne au nombre de coeurs ; 1 sous Windows).
###############################################################################

# --- Options (refus d'usage avant tout chargement du moteur) -----------------
SCRIPT <- "tests/calibration_regime_p_exactes_t8.R"
R_PROTOCOLE <- 20000L
R_ESSAI <- 400L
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
R_JEUX <- if (!is.null(OPTIONS[["--R"]])) entier_positif(OPTIONS[["--R"]], "--R") else
  if (OPT_ESSAI) R_ESSAI else R_PROTOCOLE
NB_PROC <- if (!is.null(OPTIONS[["--processus"]])) entier_positif(OPTIONS[["--processus"]], "--processus") else 4L
NB_PROC <- if (.Platform$OS.type != "unix") 1L else min(NB_PROC, max(1L, parallel::detectCores(), na.rm = TRUE))
if (OPT_ECRIRE && OPT_ESSAI) stop("--ecrire refuse : sortie d'essai (--essai), non versionnable", call. = FALSE)
if (OPT_ECRIRE && R_JEUX != R_PROTOCOLE) stop("--ecrire refuse : R = ", R_PROTOCOLE, " exige (protocole D.1)", call. = FALSE)
if (OPT_ECRIRE && is.na(OPT_BRUT)) stop("--ecrire : --brut FICHIER obligatoire (valeurs par jeu, md5 cite en T0)", call. = FALSE)

# --- Chargement du moteur et des outils --------------------------------------
FICHIER_SCRIPT <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f) == 1L) f else NA_character_
})
DOSSIER_SCRIPT <- if (!is.na(FICHIER_SCRIPT)) dirname(FICHIER_SCRIPT) else "tests"
# outils_tests.R : moteur (charger_moteur(), R/charger_moteur.R), jeux J1
# (.ln) et J2 (.ln_int), date de reference, gardes de --ecrire.
# outils_mesure_dw.R : empreintes_code() et plateforme_calcul() (CV-20).
source(file.path(DOSSIER_SCRIPT, "outils_tests.R"))
source(file.path(DOSSIER_SCRIPT, "outils_mesure_dw.R"))

# --- Definitions (testees par tests/unitaires/test_calibration_regime_p_exactes.R) ---
T_JEU <- 8L
GRAINE_PLAN <- 41000000            # graine du plan de rang k : GRAINE_PLAN + k
N_IDENTITE <- 5L                   # controle (4)
B_IDENTITE <- 99L
NIVEAU_CONTROLE <- 0.999           # controles (1) et (2)
# Cle -> libelle de la ligne dans engine_table_tests().
RP_LIGNES <- c(DW = "Autocorrelation d'ordre 1 (Durbin-Watson)",
               Runs = "Test des suites (aleatoire des signes)",
               Bartels = "Test de Bartels (rangs de von Neumann)",
               Smirnov = "Egalite des lois petits vs gros volumes (2 ech.)",
               SpearVol = "Independance ratio S/P vs volume",
               SpearTps = "Correlation ratio S/P vs temps",
               MK = "Tendance monotone du ratio S/P",
               CoxStuart = "Tendance par signes du ratio S/P")
RP_LIGNES_Z <- c("DW", "Runs", "Bartels", "Smirnov")
RP_LIGNES_R <- setdiff(names(RP_LIGNES), RP_LIGNES_Z)
RP_NOMS <- c(DW = "Durbin-Watson", Runs = "Suites", Bartels = "Bartels", Smirnov = "Smirnov",
             SpearVol = "Spearman / volume", SpearTps = "Spearman / temps", MK = "Mann-Kendall",
             CoxStuart = "Cox-Stuart")
# Tableau des tailles exactes de D.1 : fractions a 1e-12, valeurs a cinq
# decimales a 5e-6 pres.
RP_TAILLES_D1 <- local({
  l <- function(cle, seuil, taille, tol = 5e-6, large = FALSE)
    data.frame(cle = cle, seuil = seuil, large = large, taille = taille, tol = tol, stringsAsFactors = FALSE)
  rbind(l("DW", 0.10, 0.10, 1e-12), l("DW", 0.05, 0.05, 1e-12),
        l("Runs", 0.10, 4 / 70, 1e-12), l("Runs", 0.05, 0, 1e-12),
        l("Bartels", 0.10, 0.09613), l("Bartels", 0.05, 0.04702),
        l("Smirnov", 0.10, 2 / 70, 1e-12), l("Smirnov", 0.05, 2 / 70, 1e-12),
        l("SpearVol", 0.10, 0.09618), l("SpearVol", 0.05, 0.04583),
        l("SpearTps", 0.10, 0.09618), l("SpearTps", 0.05, 0.04583),
        l("MK", 0.10, 0.06101), l("MK", 0.05, 0.03115),
        l("CoxStuart", 0.10, 0, 1e-12), l("CoxStuart", 0.05, 0, 1e-12),
        l("CoxStuart", 0.125, 0.125, 1e-12, TRUE))
})
CLASSES <- c("compatible", "\u00e9cart mineur", "\u00e9cart non tranch\u00e9", "distorsion mat\u00e9rielle",
             "\u00e9cart \u00e0 examiner", "non \u00e9valuable (n = 0)")

# p bilaterale exacte de la ligne cle ; v : z_t pour les lignes sur z, r_t
# pour les lignes sur r ; x : volumes (Smirnov et Spearman / volume).
rp_spearman <- function(a, b) {
  if (anyDuplicated(a) || anyDuplicated(b)) return(NA_real_)
  suppressWarnings(stats::cor.test(a, b, method = "spearman", exact = TRUE))$p.value
}
rp_p_ligne <- function(cle, v, x) switch(cle,
  DW = dw_p_exacte(v),
  Runs = runs_p_exacte(v),
  Bartels = bartels_p_exacte(v),
  Smirnov = {
    va <- engine_aplatir_ex_aequo(v); g <- x > stats::median(x)
    if (anyDuplicated(va)) NA_real_ else suppressWarnings(stats::ks.test(va[g], va[!g]))$p.value
  },
  SpearVol = rp_spearman(.usp_aplatir_ratios(v), .usp_aplatir_volumes(x)),
  SpearTps = rp_spearman(.usp_aplatir_ratios(v), seq_along(v)),
  MK = mk_p_exacte(v, plancher = 0),
  CoxStuart = test_cox_stuart(v, plancher = 0)$p,
  stop("rp_p_ligne : ligne inconnue ", cle))

# Nombre de rejets au seuil : p < seuil, ou p <= seuil (large, repere de
# Cox-Stuart, a 1e-9 pres en relatif) ; les p non finies ne comptent pas.
rp_rejets <- function(p, seuil, large = FALSE) {
  p <- p[is.finite(p)]
  c(n = length(p), k = if (large) sum(p <= seuil * (1 + 1e-9)) else sum(p < seuil))
}

# Tailles exactes des sept lignes de rang, sur la matrice des ordres (une
# permutation des rangs par ligne) ; x : volumes sans ex aequo. Rend
# RP_TAILLES_D1, restreint a DW et aux lignes cles, avec la colonne enumeree
# (NA pour DW, non enumeree) ; cles : les sept lignes dans le script (le test
# unitaire n'en enumere qu'une partie).
rp_tailles_exactes <- function(ordres, x, nb_proc = 1L, cles = setdiff(names(RP_LIGNES), "DW")) {
  paquets <- split(seq_len(nrow(ordres)), rep_len(seq_len(nb_proc), nrow(ordres)))
  res <- parallel::mclapply(paquets, function(ids)
    vapply(ids, function(i) vapply(cles, rp_p_ligne, numeric(1), v = ordres[i, ], x = x), numeric(length(cles))),
    mc.cores = nb_proc)
  if (!all(vapply(res, is.matrix, logical(1)))) stop("enumeration des tailles : un processus a echoue : ",
                                                     paste(unlist(Filter(is.character, res)), collapse = " ; "))
  p <- do.call(cbind, res)
  rownames(p) <- cles
  if (!all(is.finite(p)) || ncol(p) != nrow(ordres)) stop("enumeration des tailles : p non finie ou ordre manquant")
  t <- RP_TAILLES_D1[RP_TAILLES_D1$cle %in% c("DW", cles), ]
  t$enumeree <- vapply(seq_len(nrow(t)), function(i) if (t$cle[i] == "DW") NA_real_ else {
    r <- rp_rejets(p[t$cle[i], ], t$seuil[i], t$large[i]); unname(r[["k"]] / r[["n"]]) }, numeric(1))
  t
}
# Controle (0) : lignes du tableau de D.1 en ecart (data.frame vide si aucune).
rp_ecarts_tailles <- function(t) {
  ko <- t$cle != "DW" & (!is.finite(t$enumeree) | abs(t$enumeree - t$taille) > t$tol)
  t[ko, , drop = FALSE]
}

# Controles (1) et (2) : la taille exacte est dans l'intervalle de
# Clopper-Pearson a 99,9 % ; FALSE a n = 0 (controle 5).
rp_dans_ic <- function(k, n, ref, niveau = NIVEAU_CONTROLE) {
  if (n < 1) return(FALSE)
  ci <- stats::binom.test(k, n, conf.level = niveau)$conf.int
  ref >= ci[1] && ref <= ci[2]
}
# Controle (3) : aucun rejet, sur au moins un jeu.
rp_nul <- function(k, n) n >= 1 && k == 0

# Controle (4) : les huit p du script sont finies et identical() aux p_exacte
# de la table du moteur ; rend les cles en ecart (ligne absente ou multiple et
# p non finie comprises : NA des deux cotes n'est pas une identite).
rp_ecarts_identite <- function(p, table_tests) {
  Filter(function(cle) {
    i <- which(table_tests$test == RP_LIGNES[[cle]])
    length(i) != 1L || !is.finite(p[[cle]]) || !identical(as.numeric(p[[cle]]), as.numeric(table_tests$p_exacte[i]))
  }, names(RP_LIGNES))
}

# Classement D.2 d'une cellule : k rejets sur n jeux, ref = taille exacte.
rp_classer <- function(k, n, ref) {
  if (n < 1) return(list(taux = NA_real_, ci = c(NA_real_, NA_real_), classe = CLASSES[6], cote = NA_character_))
  ci <- as.numeric(stats::binom.test(k, n)$conf.int); t <- k / n
  cote <- NA_character_
  classe <- if (ref >= ci[1] && ref <= ci[2]) CLASSES[1]
  else if (ref < 2 / n) CLASSES[5]
  else if (ci[2] < ref / 2) { cote <- "conservatrice"; CLASSES[4] }
  else if (ci[1] > 3 * ref / 2) { cote <- "lib\u00e9rale"; CLASSES[4] }
  else if (t >= ref / 2 && t <= 3 * ref / 2) CLASSES[2]
  else { cote <- if (t < ref) "conservatrice" else "lib\u00e9rale"; CLASSES[3] }
  list(taux = t, ci = ci, classe = classe, cote = cote)
}
# Suites completees (en-tete) ; d : colonnes classe, cote, type (type rendu par
# le moteur). Rend les indices de chaque cas.
rp_suites <- function(d) {
  hors <- d$classe %in% CLASSES[3:4]
  liberale <- hors & !is.na(d$cote) & d$cote == "lib\u00e9rale"
  list(arret = which((liberale & d$type == "test") | d$classe %in% CLASSES[5:6]),
       conservatrices = which(hors & !liberale),
       liberales_diagnostic = which(liberale & d$type != "test"),
       partout_conforme = all(d$classe %in% CLASSES[1:2]))
}

# Plans de D.1 : volumes, beta, gamma, delta vrai, pi_t.
rp_plans <- function() {
  f1 <- usp_ajuster(.ln$xt, .ln$yt); f2 <- usp_ajuster(.ln_int$xt, .ln_int$yt)
  p <- function(nom, jeu, f, delta) list(nom = nom, jeu = jeu, x = f$x, beta = f$beta, gamma = f$gamma,
                                         delta = delta, pi = usp_pi(delta, f$gamma, f$x))
  list(p("P1", "J1", f1, 1), p("P2", "J2", f2, f2$delta), p("P3", "J2", f2, 1), p("P4", "J2", f2, 0))
}
# Jeu simule du plan sous les innovations eps.
rp_simuler <- function(plan, eps) exp(log(plan$beta * plan$x) - 1 / (2 * plan$pi) + eps / sqrt(plan$pi))
# Colonnes d'un jeu : echec du reajustement, regime, delta chapeau, huit p,
# quatre p ideales (sur les innovations).
RP_COLONNES <- c("echec", "pi_constant", "delta", names(RP_LIGNES), paste0("i_", RP_LIGNES_Z))
rp_jeu <- function(plan, eps) {
  res <- stats::setNames(rep(NA_real_, length(RP_COLONNES)), RP_COLONNES)
  ideales <- vapply(RP_LIGNES_Z, rp_p_ligne, numeric(1), v = eps, x = plan$x)
  res[paste0("i_", RP_LIGNES_Z)] <- ideales
  f <- tryCatch(usp_ajuster(plan$x, rp_simuler(plan, eps)), error = function(e) NULL)
  res["echec"] <- as.numeric(is.null(f))
  if (is.null(f)) return(res)
  res["pi_constant"] <- as.numeric(isTRUE(usp_regime(f$delta, f$x)$pi_constant))
  res["delta"] <- f$delta
  r <- f$y / f$x
  res[RP_LIGNES_Z] <- vapply(RP_LIGNES_Z, rp_p_ligne, numeric(1), v = f$z, x = f$x)
  res[RP_LIGNES_R] <- vapply(RP_LIGNES_R, rp_p_ligne, numeric(1), v = r, x = f$x)
  res
}
# Comptes d'un plan : une ligne par (ligne, seuil, ensemble). Ensembles : cst
# (pi chapeau constant, mesure principale), var (hors regime), tous (jeux
# reajustes) ; pour les lignes sur z, ideale_cst, ideale_var et ideale_tous
# (ideale_tous compte tous les jeux, reajustement en echec compris).
rp_comptes <- function(plan, m, tailles) {
  ok <- m[, "echec"] == 0
  cst <- ok & m[, "pi_constant"] %in% 1
  ens <- list(cst = cst, var = ok & !cst, tous = ok)
  ens_i <- list(ideale_cst = cst, ideale_var = ok & !cst, ideale_tous = rep(TRUE, nrow(m)))
  do.call(rbind, lapply(seq_len(nrow(tailles)), function(i) {
    cle <- tailles$cle[i]
    jeux <- c(ens, if (cle %in% RP_LIGNES_Z) ens_i)
    do.call(rbind, lapply(names(jeux), function(e) {
      col <- if (startsWith(e, "ideale")) paste0("i_", cle) else cle
      r <- rp_rejets(m[jeux[[e]], col], tailles$seuil[i], tailles$large[i])
      data.frame(plan = plan, cle = cle, seuil = tailles$seuil[i], large = tailles$large[i], ensemble = e,
                 n = r[["n"]], k = r[["k"]],
                 taille = if (cle == "DW") tailles$taille[i] else tailles$enumeree[i], stringsAsFactors = FALSE)
    }))
  }))
}
# Controles (1), (2) et (3) sur les comptes de tous les plans : une ligne par
# cellule controlee.
rp_controles_comptes <- function(comptes) {
  un <- function(id, d, ok) if (nrow(d)) data.frame(controle = id, d[, c("plan", "cle", "seuil", "ensemble", "n", "k", "taille")],
                                                    ok = ok, stringsAsFactors = FALSE) else NULL
  ic <- function(d) vapply(seq_len(nrow(d)), function(i) rp_dans_ic(d$k[i], d$n[i], d$taille[i]), logical(1))
  c1 <- comptes[comptes$ensemble == "ideale_tous", , drop = FALSE]
  c2 <- comptes[comptes$ensemble == "tous" & comptes$cle %in% RP_LIGNES_R & comptes$plan %in% c("P1", "P3"), , drop = FALSE]
  c3 <- comptes[(comptes$cle == "Runs" & comptes$seuil == 0.05) |
                  (comptes$cle == "CoxStuart" & comptes$seuil %in% c(0.10, 0.05)), , drop = FALSE]
  rbind(un("(1)", c1, ic(c1)), un("(2)", c2, ic(c2)),
        un("(3)", c3, vapply(seq_len(nrow(c3)), function(i) rp_nul(c3$k[i], c3$n[i]), logical(1))))
}

# --- Gardes de --ecrire et de --brut, avant tout calcul ----------------------
ecrire_console <- function(x) writeLines(enc2utf8(x), useBytes = TRUE)
EMPREINTE_MOTEUR <- unname(tools::md5sum(file.path(RACINE, "R", "engine.R")))
empreintes <- function() empreintes_code(SCRIPT)
DATE_SORTIE <- format(Sys.Date(), "%Y%m%d")
CIBLES <- file.path(RACINE, "docs", "tableaux",
                    paste0(DATE_SORTIE, "-issue661-regime-p-exactes", c(".md", "-comptes.tsv")))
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
if (!is.na(OPT_BRUT)) {
  if (!dir.exists(dirname(OPT_BRUT))) stop("--brut : dossier introuvable : ", dirname(OPT_BRUT), call. = FALSE)
  d_brut <- normalizePath(dirname(OPT_BRUT), winslash = "/")
  racine_abs <- normalizePath(RACINE, winslash = "/")
  if (identical(d_brut, racine_abs) || startsWith(d_brut, paste0(racine_abs, "/")))
    stop("--brut : chemin sous le depot refuse : ", OPT_BRUT, call. = FALSE)
  if (file.exists(OPT_BRUT)) stop("--brut : fichier existant, jamais ecrase : ", OPT_BRUT, call. = FALSE)
}
COMMIT <- commit_depot(SCRIPT)
EMPREINTES <- empreintes()

# --- Controle (0) : tailles exactes ------------------------------------------
ecrire_console(sprintf("Calibration par r\u00e9gime (#661) : R = %d par plan, %d processus%s.", R_JEUX, NB_PROC,
                       if (OPT_ESSAI) " (essai, non versionnable)" else ""))
t_debut <- Sys.time()
secondes <- function(t0) as.numeric(difftime(Sys.time(), t0, units = "secs"))
PLANS <- rp_plans()
for (pl in PLANS) if (anyDuplicated(pl$x) || sum(pl$x > stats::median(pl$x)) != T_JEU / 2)
  stop("plan ", pl$nom, " : volumes avec ex aequo, les tailles enumerees ne s'appliquent pas")
ORDRES <- engine_permutations(T_JEU)
if (nrow(ORDRES) != factorial(T_JEU) || ncol(ORDRES) != T_JEU) stop("engine_permutations(8) : dimension inattendue")
TAILLES <- rp_tailles_exactes(ORDRES, PLANS[[2]]$x, NB_PROC)
duree_tailles <- secondes(t_debut)
ecarts0 <- rp_ecarts_tailles(TAILLES)
if (nrow(ecarts0)) {
  message("CONTROLE BLOQUANT (0) : taille enumeree differente du tableau de D.1 : ",
          paste(sprintf("%s au seuil %s : %.10g (D.1 : %.10g)", ecarts0$cle, ecarts0$seuil, ecarts0$enumeree, ecarts0$taille),
                collapse = " ; "))
  quit(status = 1L)
}
ecrire_console(sprintf("Contr\u00f4le (0) : tailles \u00e9num\u00e9r\u00e9es conformes au tableau de D.1 (%.1f s).", duree_tailles))

# --- Simulation --------------------------------------------------------------
t_sim <- Sys.time()
MESURES <- list(); DUREES <- numeric(0); INNOVATIONS <- list()
for (rang in seq_along(PLANS)) {
  pl <- PLANS[[rang]]
  E <- engine_sous_graine(GRAINE_PLAN + rang, matrix(stats::rnorm(R_JEUX * T_JEU), R_JEUX, T_JEU, byrow = TRUE))
  t0 <- Sys.time()
  res <- parallel::mclapply(seq_len(R_JEUX), function(b) rp_jeu(pl, E[b, ]), mc.cores = NB_PROC)
  bon <- vapply(res, function(v) is.numeric(v) && length(v) == length(RP_COLONNES), logical(1))
  if (!all(bon)) stop("plan ", pl$nom, " : ", sum(!bon), " jeu(x) sans resultat (processus en echec) : ",
                      paste(unique(unlist(Filter(is.character, res))), collapse = " ; "))
  MESURES[[pl$nom]] <- do.call(rbind, res)
  INNOVATIONS[[pl$nom]] <- E
  DUREES[pl$nom] <- secondes(t0)
  ecrire_console(sprintf("Plan %s : %d jeux en %.1f s (%.4f s par jeu et par processus).", pl$nom, R_JEUX,
                         DUREES[[pl$nom]], DUREES[[pl$nom]] * NB_PROC / R_JEUX))
}
duree_sim <- secondes(t_sim)

# Valeurs par jeu, hors du depot, ecrites avant les controles.
MD5_BRUT <- NA_character_
if (!is.na(OPT_BRUT)) {
  brut <- unlist(lapply(names(MESURES), function(nom) {
    m <- MESURES[[nom]]
    paste(nom, seq_len(nrow(m)), apply(m, 1L, function(v) paste(ifelse(is.na(v), "NA", sprintf("%.17g", v)), collapse = "\t")),
          sep = "\t")
  }))
  con <- file(OPT_BRUT, open = "wb")
  writeLines(c(paste(c("plan", "jeu", RP_COLONNES), collapse = "\t"), brut), con, useBytes = TRUE)
  close(con)
  MD5_BRUT <- unname(tools::md5sum(OPT_BRUT))
}

# --- Controle (4) : identite avec le moteur, et type des lignes --------------
t_id <- Sys.time()
identite <- list(); types <- list()
for (pl in PLANS) {
  m <- MESURES[[pl$nom]]
  ids <- utils::head(which(m[, "echec"] == 0 & m[, "pi_constant"] %in% 1), N_IDENTITE)
  res <- parallel::mclapply(ids, function(b) {
    y <- rp_simuler(pl, INNOVATIONS[[pl$nom]][b, ])
    r <- run_engine(xt = pl$x, yt = y, methode = "premium", segment = 1, annexe = "II",
                    nature_donnees = "brutes", B = B_IDENTITE, date_reference = DATE_REFERENCE_TESTS)
    if (!isTRUE(r$ok)) stop("run_engine() : ok = FALSE")
    tt <- engine_table_tests(r)
    list(ecarts = rp_ecarts_identite(m[b, names(RP_LIGNES)], tt),
         types = stats::setNames(tt$type[match(RP_LIGNES, tt$test)], names(RP_LIGNES)))
  }, mc.cores = NB_PROC)
  bon <- vapply(res, is.list, logical(1))
  if (!all(bon)) stop("controle (4), plan ", pl$nom, " : ", paste(unique(unlist(res[!bon])), collapse = " ; "))
  ecarts <- unlist(lapply(seq_along(res), function(i)
    if (length(res[[i]]$ecarts)) sprintf("jeu %d : %s", ids[i], paste(res[[i]]$ecarts, collapse = ", "))))
  identite[[pl$nom]] <- list(n = length(ids), ids = ids, ecarts = ecarts,
                             ok = length(ids) == N_IDENTITE && !length(ecarts))
  types <- c(types, lapply(res, `[[`, "types"))
}
duree_id <- secondes(t_id)

# --- Comptes et controles (1), (2), (3), (5) ---------------------------------
COMPTES <- do.call(rbind, lapply(names(MESURES), function(nom) rp_comptes(nom, MESURES[[nom]], TAILLES)))
CONTROLES <- rp_controles_comptes(COMPTES)
echecs <- character(0)
ko <- CONTROLES[!CONTROLES$ok, , drop = FALSE]
if (nrow(ko))
  echecs <- sprintf("CONTROLE BLOQUANT %s : plan %s, %s, seuil %s, ensemble %s : k = %d, n = %d, taille exacte %.6f",
                    ko$controle, ko$plan, ko$cle, ko$seuil, ko$ensemble, ko$k, ko$n, ko$taille)
for (nom in names(identite)) if (!identite[[nom]]$ok)
  echecs <- c(echecs, sprintf("CONTROLE BLOQUANT (4) : plan %s : %d jeu(x) a pi chapeau constant sur %d exiges ; ecarts avec le moteur : %s",
                              nom, identite[[nom]]$n, N_IDENTITE,
                              if (length(identite[[nom]]$ecarts)) paste(identite[[nom]]$ecarts, collapse = " ; ") else "aucun"))
# (5) : aucun controle sur zero jeu (chaque controle present, chaque n > 0).
if (!all(c("(1)", "(2)", "(3)") %in% CONTROLES$controle) || any(CONTROLES$n < 1) ||
    any(vapply(identite, function(i) i$n < 1L, logical(1))))
  echecs <- c(echecs, "CONTROLE BLOQUANT (5) : un controle porte sur zero jeu")
if (length(echecs)) {
  message(paste(echecs, collapse = "\n"))
  message(sprintf("%d controle(s) bloquant(s) en echec : aucun tableau produit.", length(echecs)))
  quit(status = 1L)
}
TYPE_LIGNE <- vapply(names(RP_LIGNES), function(cle) {
  t <- unique(vapply(types, function(x) x[[cle]], character(1)))
  if (length(t) != 1L) stop("type de la ligne ", cle, " variable d'un jeu a l'autre : ", paste(t, collapse = ", "))
  t
}, character(1))

# --- Sortie markdown ---------------------------------------------------------
num <- function(x, d = 4) ifelse(is.na(x), "\u2014", sub(".", ",", sprintf(paste0("%.", d, "f"), x), fixed = TRUE))
txt_ic <- function(ci) if (anyNA(ci)) "\u2014" else sprintf("[%s ; %s]", num(ci[1]), num(ci[2]))
ligne_md <- function(...) paste0("| ", paste(..., sep = " | "), " |")
entete_md <- function(cols) c(ligne_md(paste(cols, collapse = " | ")), ligne_md(paste(rep("---", length(cols)), collapse = " | ")))
txt_seuil <- function(s, large) paste0(if (large) "p \u2264 " else "p < ", ifelse(s == 0.125, "0,125", num(s, 2)))
txt_taux <- function(k, n) if (n > 0) sprintf("%d / %d = %s %s", k, n, num(k / n),
                                              txt_ic(as.numeric(stats::binom.test(k, n)$conf.int))) else "\u2014 (n = 0)"
cellule_de <- function(pl, cle, s, e) COMPTES[COMPTES$plan == pl & COMPTES$cle == cle & COMPTES$seuil == s & COMPTES$ensemble == e, ]

principal <- COMPTES[COMPTES$ensemble == "cst", , drop = FALSE]
lect <- lapply(seq_len(nrow(principal)), function(i) rp_classer(principal$k[i], principal$n[i], principal$taille[i]))
principal$classe <- vapply(lect, `[[`, "", "classe")
principal$cote <- vapply(lect, `[[`, "", "cote")
principal$type <- unname(TYPE_LIGNE[principal$cle])
suites <- rp_suites(principal)
evaluables <- principal$n > 0 & principal$taille > 0
exclusions <- sum(evaluables & vapply(seq_along(lect), function(i)
  isTRUE(principal$taille[i] < lect[[i]]$ci[1] || principal$taille[i] > lect[[i]]$ci[2]), logical(1)))
designer_cellules <- function(i) if (!length(i)) "aucune" else
  paste(sprintf("%s %s (%s)", principal$plan[i], RP_NOMS[principal$cle[i]],
                vapply(i, function(j) txt_seuil(principal$seuil[j], principal$large[j]), "")), collapse = " ; ")

effectifs <- do.call(rbind, lapply(PLANS, function(pl) {
  m <- MESURES[[pl$nom]]; ok <- m[, "echec"] == 0
  cst <- ok & m[, "pi_constant"] %in% 1
  data.frame(plan = pl$nom, jeu = pl$jeu, beta = pl$beta, gamma = pl$gamma, delta = pl$delta, R = nrow(m), cst = sum(cst),
             var = sum(ok & !cst), bas = sum(ok & !is.na(m[, "delta"]) & m[, "delta"] <= TOL_DELTA_BORD),
             echec = sum(!ok), nonfinies = sum(!is.finite(m[ok, names(RP_LIGNES), drop = FALSE])))
}))

comptes_tsv <- c(paste(c("plan", "ligne", "type", "seuil", "inegalite", "ensemble", "n", "k", "taille_exacte"), collapse = "\t"),
                 paste(COMPTES$plan, COMPTES$cle, unname(TYPE_LIGNE[COMPTES$cle]), sprintf("%.3f", COMPTES$seuil),
                       ifelse(COMPTES$large, "large", "stricte"), COMPTES$ensemble, sprintf("%d", as.integer(COMPTES$n)),
                       sprintf("%d", as.integer(COMPTES$k)), sprintf("%.17g", COMPTES$taille), sep = "\t"))

sortie <- function(md5_tsv) c(
  "## Niveau des p exactes par r\u00e9gime de \u03b4 estim\u00e9, T = 8 (issue #661)",
  "",
  paste("Constat de simulation sous quatre plans conformes au mod\u00e8le r\u00e9glementaire, non une borne. Protocole et crit\u00e8re de",
        "lecture : en-t\u00eate de", SCRIPT, "(sp\u00e9cification d'actuary, parties D.1 et D.2). Rejet : p < seuil",
        "(rep\u00e8re de Cox-Stuart : p \u2264 0,125). L'incertitude affich\u00e9e vient du nombre de jeux seul."),
  if (OPT_ESSAI) c("", "**ESSAI (--essai) : sortie de mise au point, non versionnable ; aucune lecture n'en est \u00e0 citer.**"),
  "", "### T0 -- contexte", "", entete_md(c("Grandeur", "Valeur")),
  ligne_md("Commit", COMMIT),
  ligne_md("md5 de R/engine.R", EMPREINTE_MOTEUR),
  ligne_md("Empreintes md5 du code ex\u00e9cut\u00e9", EMPREINTES),
  ligne_md("Plateforme", plateforme_calcul()),
  ligne_md("G\u00e9n\u00e9rateur et graines", sprintf("%s ; engine_sous_graine(%.0f + rang du plan), rangs 1 \u00e0 4 ; matrix(rnorm(R * 8), R, 8, byrow = TRUE)",
                                                    paste(ENGINE_RNG_KIND, collapse = " / "), GRAINE_PLAN)),
  ligne_md("Jeux par plan (R)", sprintf("%d%s", R_JEUX, if (R_JEUX != R_PROTOCOLE) " (hors protocole)" else "")),
  ligne_md("Essai", if (OPT_ESSAI) "oui" else "non"),
  ligne_md("Dur\u00e9e", sprintf("%.0f s au total : tailles %.0f s, simulation %.0f s (%d processus, %.4f s par jeu et par processus), contr\u00f4le (4) %.0f s",
                               secondes(t_debut), duree_tailles, duree_sim, NB_PROC, sum(DUREES) * NB_PROC / (length(PLANS) * R_JEUX), duree_id)),
  ligne_md("Valeurs par jeu (--brut, hors d\u00e9p\u00f4t)", if (is.na(MD5_BRUT)) "non \u00e9crites" else sprintf("%s, md5 %s", basename(OPT_BRUT), MD5_BRUT)),
  ligne_md("Comptes (-comptes.tsv)", if (is.na(md5_tsv)) "non \u00e9crits" else sprintf("%s, md5 %s", basename(CIBLES[2]), md5_tsv)),
  "", "### T1 -- tailles exactes de r\u00e9f\u00e9rence", "",
  "\u00c9num\u00e9ration des 40 320 ordres par les fonctions des lignes ; Durbin-Watson : le seuil (loi continue), non \u00e9num\u00e9r\u00e9e.", "",
  entete_md(c("Ligne", "Type (moteur)", "Seuil", "Taille \u00e9num\u00e9r\u00e9e", "Tableau de D.1")),
  ligne_md(RP_NOMS[TAILLES$cle], TYPE_LIGNE[TAILLES$cle], mapply(txt_seuil, TAILLES$seuil, TAILLES$large),
           num(TAILLES$enumeree, 5), num(TAILLES$taille, 5)),
  "", "### T2 -- plans et effectifs par r\u00e9gime", "",
  entete_md(c("Plan", "Volumes", "\u03b2", "\u03b3", "\u03b4 vrai", "Jeux", "\u03c0 estim\u00e9 constant", "Hors r\u00e9gime",
              "dont \u03b4 estim\u00e9 au bord 0", "R\u00e9ajustements en \u00e9chec", "p non finies")),
  ligne_md(effectifs$plan, effectifs$jeu, num(effectifs$beta), num(effectifs$gamma), num(effectifs$delta, 3), effectifs$R,
           effectifs$cst, effectifs$var, effectifs$bas, effectifs$echec, effectifs$nonfinies),
  "", "### T3 -- mesure principale : sachant \u03c0 estim\u00e9 constant", "",
  entete_md(c("Plan", "Ligne", "Type", "Seuil", "n", "k", "Taux", "IC 95 %", "Taille exacte", "Classe (D.2)")),
  ligne_md(principal$plan, RP_NOMS[principal$cle], principal$type, mapply(txt_seuil, principal$seuil, principal$large),
           principal$n, principal$k, num(vapply(lect, `[[`, 0, "taux")), vapply(lect, function(l) txt_ic(l$ci), ""),
           num(principal$taille, 5),
           ifelse(is.na(principal$cote), principal$classe,
                  ifelse(principal$classe == CLASSES[4], sprintf("**%s %s**", principal$classe, principal$cote),
                         sprintf("%s, c\u00f4t\u00e9 %s", principal$classe,
                                 ifelse(principal$cote == "conservatrice", "conservateur", "lib\u00e9ral"))))),
  "", "### T4 -- pour m\u00e9moire : hors r\u00e9gime et tous jeux (IC 95 %)", "",
  "Hors r\u00e9gime, le moteur n'attribue pas ces p. Aucune classe.", "",
  entete_md(c("Plan", "Ligne", "Seuil", "Hors r\u00e9gime : k / n, taux, IC", "Tous jeux : k / n, taux, IC")),
  unlist(lapply(seq_len(nrow(principal)), function(i) {
    v <- cellule_de(principal$plan[i], principal$cle[i], principal$seuil[i], "var")
    t <- cellule_de(principal$plan[i], principal$cle[i], principal$seuil[i], "tous")
    ligne_md(principal$plan[i], RP_NOMS[principal$cle[i]], txt_seuil(principal$seuil[i], principal$large[i]),
             txt_taux(v$k, v$n), txt_taux(t$k, t$n))
  })),
  "", "### T5 -- p id\u00e9ale des lignes sur z (calcul\u00e9e sur les innovations, IC 95 %)", "",
  entete_md(c("Plan", "Ligne", "Seuil", "Tous jeux", "Jeux \u00e0 \u03c0 estim\u00e9 constant", "Hors r\u00e9gime")),
  unlist(lapply(which(principal$cle %in% RP_LIGNES_Z), function(i) {
    cl <- function(e) { d <- cellule_de(principal$plan[i], principal$cle[i], principal$seuil[i], e); txt_taux(d$k, d$n) }
    ligne_md(principal$plan[i], RP_NOMS[principal$cle[i]], txt_seuil(principal$seuil[i], principal$large[i]),
             cl("ideale_tous"), cl("ideale_cst"), cl("ideale_var"))
  })),
  "", "### T6 -- contr\u00f4les bloquants", "", entete_md(c("Contr\u00f4le", "Port\u00e9e", "R\u00e9sultat")),
  ligne_md("(0) tailles \u00e9num\u00e9r\u00e9es = tableau de D.1", sprintf("%d tailles", sum(TAILLES$cle != "DW")), "OK"),
  ligne_md("(1) p id\u00e9ale sur z, tous jeux, IC 99,9 %", sprintf("%d cellules", sum(CONTROLES$controle == "(1)")), "OK"),
  ligne_md("(2) lignes sur r, tous jeux, P1 et P3, IC 99,9 %", sprintf("%d cellules", sum(CONTROLES$controle == "(2)")), "OK"),
  ligne_md("(3) k = 0 : suites \u00e0 0,05 ; Cox-Stuart \u00e0 0,10 et 0,05", sprintf("%d cellules", sum(CONTROLES$controle == "(3)")), "OK"),
  ligne_md("(4) huit p identiques au moteur (run_engine, B = 99)",
           paste(sprintf("%s : jeux %s", names(identite), vapply(identite, function(i) paste(i$ids, collapse = ", "), "")),
                 collapse = " ; "), "OK"),
  ligne_md("(5) aucun contr\u00f4le sur z\u00e9ro jeu", sprintf("plus petit n contr\u00f4l\u00e9 : %d", as.integer(min(CONTROLES$n))), "OK"),
  "", "### T7 -- lecture (crit\u00e8re de D.2)", "",
  entete_md(c("Classe", "Cellules de la mesure principale")),
  ligne_md(CLASSES, vapply(CLASSES, function(cl) sum(principal$classe == cl), integer(1))),
  "",
  sprintf("R\u00e9f\u00e9rence hors de l'intervalle \u00e0 95 %% : %d cellule(s) sur %d \u00e9valuables ; au plus %s attendue(s) par hasard (5 %%), les intervalles d'un m\u00eame plan \u00e9tant corr\u00e9l\u00e9s.",
          exclusions, sum(evaluables), num(0.05 * sum(evaluables), 1)),
  "",
  paste("- \u00c9carts lib\u00e9raux (distorsion mat\u00e9rielle ou non tranch\u00e9) sur une ligne \u00e0 verdict, \u00e9carts \u00e0 examiner, cellules non \u00e9valuables (ARR\u00caT) :",
        designer_cellules(suites$arret)),
  paste("- Distorsions mat\u00e9rielles et \u00e9carts non tranch\u00e9s du c\u00f4t\u00e9 conservateur (\u00e0 documenter, moteur inchang\u00e9) :",
        designer_cellules(suites$conservatrices)),
  paste("- Distorsions mat\u00e9rielles et \u00e9carts non tranch\u00e9s du c\u00f4t\u00e9 lib\u00e9ral sur un diagnostic (\u00e0 documenter, phrase soumise \u00e0 actuary) :",
        designer_cellules(suites$liberales_diagnostic)),
  "",
  paste0("**Suite : ", if (length(suites$arret))
    "ARR\u00caT \u2014 retour \u00e0 actuary ; pour une distorsion mat\u00e9rielle lib\u00e9rale sur une ligne \u00e0 verdict, puis question au mainteneur (option (c) de CV-18)." else
    if (suites$partout_conforme) "compatible ou \u00e9cart mineur partout : tableau et phrases du document." else
    "aucun arr\u00eat ; \u00e9carts list\u00e9s ci-dessus \u00e0 documenter, moteur inchang\u00e9.",
    if (OPT_ESSAI) " (essai : indicatif)" else "", "**"))

ecrire_fichier <- function(f, lignes) {
  con <- file(f, open = "wb")
  writeLines(enc2utf8(lignes), con, useBytes = TRUE)
  close(con)
}
# La sortie est construite une fois et imprimee AVANT les gardes finales : un
# refus tardif (depot modifie pendant le calcul) ne perd pas le tableau. Le md5
# des comptes est lu sur une copie temporaire ecrite par la meme fonction.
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
if (length(suites$arret) && !OPT_ESSAI) quit(status = 2L)
