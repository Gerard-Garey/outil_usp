###############################################################################
#  tests/taux_franchissement_reperes.R  --  TAUX DE FRANCHISSEMENT DES REPERES
#  DES DIAGNOSTICS SOUS LE MODELE AJUSTE (issue #72)
#
#  OUTIL DE MESURE HORS CI : ce script n'est ni une batterie de tests ni un
#  generateur de references. Il n'est lance ni par la CI, ni par
#  test_unitaires.R (nom sans prefixe test_), ni par test_reproductibilite.R.
#  Sortie en markdown sur la console (UTF-8) ; fichier ecrit SEULEMENT sur
#  option explicite (--ecrire, --sortie ; #171).
#  R base + stats (tools::md5sum() pour les empreintes du code, #171 ; tools
#  est livre avec R).
#
#  Objet : la decision M7 (#24) s'appuyait sur 60 replications (+/- 6 points)
#  pour dire que quatre reperes des diagnostics (Cook 4/T, IC 50 %, jackknife
#  10 %, R2 0,5) sont franchis par le modele vrai dans 50 a 80 % des cas a
#  T = 8. Ce script mesure, sur R replications (defaut 2 000) simulees sous le
#  modele AJUSTE au jeu (usp_simuler(), le generateur du bootstrap
#  parametrique), la frequence de franchissement de chaque repere, avec son
#  intervalle de Clopper-Pearson a 95 % (incertitude Monte-Carlo sur le taux,
#  fonction de R ; elle ne dit rien de l'erreur d'approximation en T).
#  Tableaux : T1, reperes des diagnostics (taux simules) ; T1 bis, regle
#  de restitution R4 (convention, #44 : pente (test de Pitman, #169) restituee en
#  diagnostic ; retiree du moteur, #218, #230, et reproduite par le script) et position de delta chapeau (au bord, dont bord 0, dont
#  bord 1), taux simules, qui ne sont pas des reperes de diagnostic ; repere
#  des leviers 2k/T hors des taux simules : les hat values de lm(y ~ x - 1)
#  ne dependent que de X, fixe dans les replications, et le franchissement
#  est donc deterministe (le script verifie que la valeur de chaque replication
#  est identique a celle du jeu observe, sinon controle d'integrite en
#  echec) ; T2, classement des lignes de usp_tests().
#
#  Volet Merz-Wuthrich (issue #89, decision du mainteneur ; option
#  --seulement mw, qui ne lance QUE ce volet ; sans elle, seul le volet
#  lognormal ci-dessous est lance, inchange) : taux de franchissement du
#  repere de lecture |DFBETAS| > REPERE_DFBETAS_MW / sqrt(n_j) = 2/sqrt(n_j)
#  de mw_influence() (champ fort_dfbetas) et, pour comparaison, du repere
#  absolu |DFBETAS| > 2, sous le modele ajuste au triangle du cas reserve2
#  (.tri de tests/outils_tests.R). Plan de simulation :
#    - modele de Mack ajuste par mw_ajuster() (f chapeau, sigma2 chapeau,
#      sigma2_{J-1} extrapole par le moteur) ;
#    - C(i,j+1) = f_j C(i,j) + sigma_j sqrt(C(i,j)) eps(i,j), eps ~ N(0,1)
#      iid, sur les cellules observees du triangle (j + 1 <= I - i) ; premiere
#      colonne observee fixee ; R replications (defaut 2 000) ;
#    - 28 eps tires par essai (ordre : ligne i croissante, puis colonne) ;
#      un essai ou une cellule simulee est <= 0 (ou non finie) est rejete,
#      compte et redessine (nouvel essai, meme flux) ;
#    - tous les triangles sont tires d'un seul flux, sous engine_sous_graine()
#      avec la graine --graine (defaut 20260927), avant tout calcul ;
#    - par replication : mw_ajuster() puis mw_influence() (fonctions du
#      moteur, aucune reimplementation) ; lecture de fort_dfbetas, dfbetas et
#      repere_dfbetas ; controle par replication : fort_dfbetas ==
#      (!is.na(dfbetas) & |dfbetas| > repere_dfbetas) et repere_dfbetas ==
#      REPERE_DFBETAS_MW / sqrt(n_j).
#  Sorties M1 (taux par cellule regroupes par n_j = 7..3, n_j = 2 : DFBETAS
#  NA par construction, et global n_j >= 3, pour les deux reperes, avec IC de
#  Clopper-Pearson 95 % : incertitude Monte-Carlo seulement, et qui suppose
#  des cellules independantes, ce que ne sont pas les cellules d'une meme
#  colonne ni d'un meme triangle : IC indicatif), M2 (nombre de cellules
#  colorees par triangle : moyenne, IC asymptotique de la moyenne sur les R
#  triangles iid, quantiles, distribution), proportion de DFBETAS NA hors
#  n_j = 2. Controle d'integrite : sur le triangle observe, mw_influence()
#  colore exactement les cellules (0,2), (0,3) et (1,4) (spec. E2 reduite,
#  #89) ; sigma2 chapeau fini et >= 0 ; controle par replication ci-dessus.
#  --tranche et --combiner : volet lognormal seulement (refus avec
#  --seulement mw) ; --ecrire / --sortie : fichier <AAAAMMJJ>-issue<N>-MW.md.
#
#  Chaque replication est traitee comme run_engine() traite un jeu observe
#  (methode prime, segment 1 de l'annexe II, donnees brutes, alpha = 0,10) :
#    usp_ajuster() (54 demarrages), usp_parametre(), usp_jackknife() et
#    l'ecart relatif max sur sigma_USP, l'IC bootstrap 90 % de sigma_USP et
#    sa largeur relative, puis usp_tests() avec robustesse : les reperes sont
#    lus sur les lignes de la table produite par le moteur ACTUEL (lignes
#    Cook, leviers, R2, jackknife, IC ; pente (test de Pitman) ; la regle R4
#    de #44, retiree du moteur (#218, #230), est reproduite par le script ;
#    lignes non applicables, #59 ; tests inoperants restitues INFO, regle R1
#    de #44).
#  Le calcul de l'ecart relatif max du jackknife et de robustesse (annee la
#  plus influente, annees d'influence egale, annees non evaluables) n'est pas
#  recopie : le bloc d'affectations de run_engine() est lu dans son corps et
#  evalue (BLOC_JACK, robustesse_moteur(), #346) ; le controle d'integrite
#  compare le detail de la ligne jackknife au jeu observe.
#  Deux ecarts a run_engine(), controles sur le jeu observe (controle
#  d'integrite ci-dessous) :
#    - l'IC bootstrap de chaque replication est reconstruit par la boucle de
#      usp_bootstrap() reduite a ce dont l'IC depend (usp_simuler() et
#      usp_ajuster_rapide() sous engine_sous_graine(), sans les statistiques
#      du catalogue, ~30 fois plus couteuses) : sigma_boot n'en differe que
#      si les statistiques d'une replication interne echouent alors que le
#      reajustement aboutit ;
#    - usp_tests() recoit les statistiques observees du catalogue et des
#      p-values Monte-Carlo fictives (0,5) : type, estimation, statistique
#      et inoperance (p_min, lois discretes) n'en dependent pas ; les
#      verdicts des lignes "test" en dependent et ne sont pas exploites.
#  Lignes hors perimetre, de trois sortes, absentes de T2 et declarees en T0
#  et dans CONTEXTE (aucun repere n'y porte) :
#    - LIGNES_HORS_PERIMETRE (issue #45) : la largeur de l'IC bootstrap a
#      delta fixe et les deux rapports de vraisemblance aux bornes delta = 0
#      et delta = 1 ne sont pas reconstruites par traiter() (elles demandent
#      le bootstrap restreint et le bootstrap des LR) ; nommees
#      explicitement, et le controle d'integrite exige qu'elles figurent
#      chacune une fois dans res$tests ;
#    - lignes de lecture conjointe posees par engine_p_famille() (#297 ; les
#      lignes "p de famille (minP, lecture conjointe)", une par famille, et la
#      ligne "p globale (minP, lecture conjointe de la batterie)") : hors
#      perimetre (#297), exclues PAR LA FONCTION qui les pose
#      (fonction == "engine_p_famille", FONCTION_LECTURE_CONJOINTE) et non
#      par leur nom, qui se repete d'une famille a l'autre (le controle
#      "exactement une fois" de LIGNES_HORS_PERIMETRE les refuserait). Raisons
#      (avis d'actuary, #402) : aucun repere n'y porte ; leur type est
#      constant par construction (diagnostic, ADR 0001), donc sans
#      information dans T2 ; leur p-value depend de la loi jointe du bootstrap,
#      que traiter() ne reconstruit pas par conception (boot sans stats_boot,
#      d'ou aucune de ces lignes dans la reconstruction) ; leur niveau est
#      mesure par la campagne de #297. Le controle d'integrite verifie sur
#      res$tests que chacune est un diagnostic de verdict INFO sans p retenue,
#      qu'elles forment un suffixe de la table, et qu'une ligne globale existe
#      des que deux statistiques Monte-Carlo membres existent ; traiter()
#      affirme que la reconstruction n'en produit aucune ;
#    - LIGNES_HORS_POPULATION (#423) : la ligne "Test de Student sur la pente
#      (modele auxiliaire MCO)", reconstruite par traiter() (usp_tests() la
#      pose), mais ajoutee apres les mesures versionnees sur 48 lignes et
#      hors de leur population (decision Q-46-17 (a) du 02/11/2026, aucune
#      mesure longue relancee). Raison (specification d'actuary, #423) : la
#      ligne est un diagnostic par construction (de type diagnostic, ou non
#      applicable sous le predicat de la ligne Pitman) ; son verdict est
#      INFO, sans p retenue : elle ne porte jamais ECHEC ni ALERTE et n'entre
#      dans aucun agregat de verdicts ; aucun repere n'y porte ; sa p est
#      egale a celle de la ligne Fisher, deja dans la population. Exclue de
#      T2 (compter()) et DES DEUX COTES du controle d'integrite (res$tests et
#      reconstruction) ; le controle verifie qu'elle figure exactement une
#      fois de chaque cote, avec un verdict INFO sans p retenue dans
#      res$tests.
#  Le controle d'integrite compare res$tests prive de ces lignes a la table
#  reconstruite privee des LIGNES_HORS_POPULATION.
#
#  Alea : tout tirage passe par engine_sous_graine() avec une graine
#  explicite. Les R jeux simules sont tires d'un seul flux (graine --graine),
#  avant tout calcul ; l'IC de la replication b utilise la graine
#  --graine-ic + b (graines distinctes : pas de bruit Monte-Carlo commun aux
#  replications). Le resultat ne depend donc pas du decoupage en tranches.
#
#  Usage (depuis la racine du depot) :
#      Rscript tests/taux_franchissement_reperes.R [--R 2000]
#          [--graine 20260927] [--graine-ic 20260831] [--B-ic 999]
#          [--jeu J1|J2] [--tranche i/K]
#          [--ecrire [--remplacer] | --sortie DOSSIER] [--issue N]
#      Rscript tests/taux_franchissement_reperes.R --seulement mw [--R 2000]
#          [--graine 20260927]
#          [--ecrire [--remplacer] | --sortie DOSSIER] [--issue N]
#      Rscript tests/taux_franchissement_reperes.R --combiner f1 f2 ...
#          [--ecrire [--remplacer] | --sortie DOSSIER] [--issue N]
#      Rscript tests/taux_franchissement_reperes.R --essai [--seulement mw]
#          [--R 2] [--graine 20260927] [--graine-ic 20260831] [--B-ic 999]
#          [--jeu J1|J2]
#  --essai (M39, mode d'essai des scripts de mesure hors CI ; meme regle que
#  l'--essai de tests/mesure_calendaire_t8.R) : execution d'essai sur la
#  console, R par defaut 2 (au lieu de 2 000), marquee en T0 et sous T0, NON
#  versionnable (--ecrire, --sortie, --tranche et --combiner refuses : aucune
#  sortie d'essai ne s'ecrit ni ne se combine). Il annonce, en T0 ("Duree
#  estimee d'une execution complete") et dans une ligne de la console, la
#  duree estimee d'une execution COMPLETE (R = 2 000 replications, un seul
#  processus, ce poste) : duree fixe mesuree (controle d'integrite, tirages
#  des jeux, chargement ; le volet lognormal compte ses tirages, peu couteux,
#  dans la part fixe, le volet mw dans la part par replication) + duree
#  mesuree par replication x 2 000. Estimation
#  extrapolee de R replications : plus R est petit, plus elle est bruitee
#  (--R N pour l'affiner) ; elle ne tient pas compte d'un decoupage en
#  tranches, qui divise l'horloge par le nombre de processus concurrents.
#  Il rend le code 0 si les controles d'integrite tiennent, 1 sinon, comme
#  une execution complete (un script perime echoue donc a l'essai).
#  --tranche i/K : ne traite que la i-eme de K tranches de replications
#  consecutives et imprime, en plus des tableaux partiels, des lignes machine :
#  PARAMETRES, TRANCHE, CONTEXTE (contenu de T0 hors durees et hors bornes de
#  la tranche : jeu, modele ajuste, configuration, sigma_USP observe,
#  graines, B, generateur, commit, plateforme de calcul -- R, systeme,
#  machine, BLAS, LAPACK, #171 --, empreintes md5 de R/engine.R, de
#  tests/outils_tests.R charge et du script execute -- #171, elargie --,
#  leviers), INTEGRITE (OK ou ECHEC),
#  NCOMPTES (nombre de lignes COMPTE annoncees), les comptes bruts (COMPTE)
#  et, en derniere ligne, FIN (nombre de lignes COMPTE ecrites). Rediriger la
#  sortie de chaque tranche vers un fichier HORS du depot, puis --combiner
#  additionne les comptes des K fichiers et imprime T0 et les tableaux
#  complets, identiques a ceux d'une execution d'un seul tenant. --combiner
#  refuse (code de sortie 1, sans tableau) : une tranche sans ligne
#  INTEGRITE ou en ECHEC ; une sortie incomplete (FIN absente ou pas en
#  derniere ligne, nombre de lignes COMPTE different de NCOMPTES ou de FIN :
#  troncature) ; des PARAMETRES ou un CONTEXTE differents entre tranches
#  (plateforme de calcul et empreintes du code comprises : des tranches
#  calculees sous des BLAS ou LAPACK differents, ou avec un moteur, un
#  tests/outils_tests.R ou un script differents au meme commit, ne se
#  combinent pas, #171) ; des tranches qui ne
#  couvrent pas 1..R exactement une fois.
#  Commit : sortie de "git rev-parse HEAD" (suivie de "(arbre de travail
#  modifie)" si "git status --porcelain --untracked-files=no" n'est pas
#  vide), "inconnu" si git n'est pas disponible.
#  --ecrire (--combiner, ou execution d'un seul tenant sans --tranche ; #171,
#  decision du mainteneur du 30/09/2026) : ecrit la sortie de la console dans
#  docs/tableaux/<AAAAMMJJ>-issue<N>-<jeu>.md, date du jour, N donne par
#  --issue N, obligatoire avec --ecrire et --sortie (issue de rattachement :
#  #122 pour les tableaux regeneres du 30/09/2026, produits par redirection) ;
#  un fichier cible existant n'est jamais ecrase (refus), sauf un fichier
#  suivi par git avec --remplacer (garde d'ecrasement, #173,
#  garde_ecrasement() de tests/outils_tests.R : sans --remplacer, refus qui
#  nomme le fichier suivi ; refus aussi d'un fichier existant dont git ne
#  peut dire s'il est suivi ; --remplacer avec --ecrire seulement, refus
#  d'usage sinon ; le T0 du fichier ecrit cite alors le fichier remplace et
#  son md5 d'avant) ; REFUSE (code 1,
#  rien d'ecrit) si le commit des tranches, ou celui de la combinaison ou de
#  l'execution, n'est pas un SHA nu ("(arbre de travail modifie)", "(script
#  non suivi)" ou "inconnu"), ou si tests/outils_tests.R ou le script
#  executes sont hors du depot (empreintes) ; ce refus, pour le commit et
#  les empreintes courants, et l'absence de docs/tableaux/ sont evalues des
#  l'analyse des options, avant tout calcul, puis de nouveau au moment
#  d'ecrire (#205). --sortie DOSSIER : meme nom
#  dans DOSSIER, qui doit etre HORS du depot (refus sous la racine : --ecrire
#  est le seul chemin qui ecrit dans le depot). T0 : ligne "Versionnable
#  (--ecrire)" et, pour --combiner, empreintes du combinateur. Aucun fichier
#  n'est ecrit si le controle d'integrite echoue. La sortie d'une execution
#  d'un seul tenant porte, comme celle de --combiner, la ligne "Parametres :"
#  lue par tests/calibration_mc_t8.R (controles (e3) et (e4)).
#  Fonctions reprises par copie declaree de tests/calibration_mc_t8.R :
#  plateforme_calcul(), empreintes_code() (copie adaptee), sous_depot() et
#  ecrire_fichier() (copie adaptee : nom du fichier, motifs en argument) ;
#  commit_depot() et motifs_non_versionnable() : definition unique dans
#  tests/outils_tests.R (#205).
#  Duree mesuree (poste du mainteneur, R 4.3.1, 27/09/2026) : 0,6 a 0,7 s par
#  replication a --B-ic 999 ; 2 000 replications en 8 tranches : 1 312 s
#  (mesure historique, avant les lignes de lecture conjointe de #297).
#  Duree estimee par --essai le 31/10/2026 (session de R29, 4 coeurs, R 4.3.3 :
#  "Rscript tests/taux_franchissement_reperes.R --essai --R 8") : 2,5 s par
#  replication, 23 s fixes, soit 5 067 s (1,41 h) pour 2 000 replications en
#  un seul processus ; la meme commande a R = 2 : 2,9 s par replication,
#  5 892 s (1,64 h).
#  Code de sortie : 0 si les controles d'integrite tiennent, 1 sinon ; en
#  mode --combiner, 0 si la combinaison est acceptee, 1 si elle est refusee.
#  La lecture des taux (rubrique 6 des fiches, statut de constat de
#  simulation) revient a actuary et a docwriter.
###############################################################################

t_debut <- Sys.time()

# --- Options ------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
lire_option <- function(nom, defaut) {
  i <- match(nom, ARGS)
  if (is.na(i)) return(defaut)
  if (i == length(ARGS)) stop("option ", nom, " sans valeur")
  ARGS[i + 1L]
}
# R d'une execution complete (defaut de --R) ; --essai (M39) : R reduit, 2 par
# defaut, et duree estimee d'une execution complete a R_COMPLET.
R_COMPLET     <- 2000L
OPT_ESSAI     <- "--essai" %in% ARGS
OPT_R         <- as.integer(lire_option("--R", if (OPT_ESSAI) "2" else as.character(R_COMPLET)))
OPT_GRAINE    <- as.numeric(lire_option("--graine", "20260927"))
OPT_GRAINE_IC <- as.numeric(lire_option("--graine-ic", "20260831"))
OPT_B_IC      <- as.integer(lire_option("--B-ic", "999"))
OPT_JEU       <- lire_option("--jeu", "J1")
OPT_TRANCHE   <- lire_option("--tranche", NA_character_)
i_comb <- match("--combiner", ARGS)
FICHIERS_COMB <- if (is.na(i_comb)) character(0) else {
  reste <- ARGS[-seq_len(i_comb)]
  # les options --ecrire, --remplacer, --sortie DOSSIER et --issue N peuvent suivre la liste
  j <- match(c("--ecrire", "--remplacer", "--sortie", "--issue"), reste)
  fin <- if (all(is.na(j))) length(reste) else min(j, na.rm = TRUE) - 1L
  reste[seq_len(fin)]
}
if (!is.na(i_comb) && !length(FICHIERS_COMB)) stop("--combiner : aucun fichier")
OPT_ECRIRE <- "--ecrire" %in% ARGS
OPT_REMPLACER <- "--remplacer" %in% ARGS
OPT_SORTIE <- lire_option("--sortie", NA_character_)
# --issue N : issue de rattachement du tableau ecrit (nom du fichier),
# obligatoire avec --ecrire et --sortie, sans valeur par defaut (constat T1
# d'audit : pas d'ecrasement silencieux des tableaux de #122).
OPT_ISSUE <- lire_option("--issue", NA_character_)
if ((OPT_ECRIRE || !is.na(OPT_SORTIE)) && (is.na(OPT_ISSUE) || !grepl("^[1-9][0-9]*$", OPT_ISSUE)))
  stop("--ecrire et --sortie exigent --issue N (N entier positif, issue de rattachement du tableau)")
if (OPT_ECRIRE && !is.na(OPT_SORTIE)) stop("--ecrire et --sortie sont exclusifs")
if (OPT_REMPLACER && !OPT_ECRIRE) stop("--remplacer : reserve a --ecrire (remplacement d'un tableau suivi par git, #173)")
if ((OPT_ECRIRE || !is.na(OPT_SORTIE)) && !is.na(OPT_TRANCHE))
  stop("--tranche : sortie partielle, --ecrire et --sortie reserves a --combiner ou a une execution d'un seul tenant")
# --essai : sortie d'essai, ni ecrite, ni tranchee, ni combinee.
if (OPT_ESSAI && (OPT_ECRIRE || !is.na(OPT_SORTIE) || !is.na(OPT_TRANCHE) || !is.na(i_comb)))
  stop("--essai : execution d'essai non versionnable, sans --ecrire, --sortie, --tranche ni --combiner")
if (!is.na(OPT_SORTIE) && !dir.exists(OPT_SORTIE)) stop("--sortie : dossier introuvable : ", OPT_SORTIE)
if (!OPT_JEU %in% c("J1", "J2")) stop("--jeu : J1 ou J2")
# --seulement mw : volet Merz-Wuthrich seul (#89) ; "ln" : volet lognormal
# seul (comportement par defaut, inchange).
OPT_SEULEMENT <- lire_option("--seulement", "ln")
if (!OPT_SEULEMENT %in% c("ln", "mw")) stop("--seulement : ln ou mw")
VOLET_MW <- identical(OPT_SEULEMENT, "mw")
if (VOLET_MW) {
  if (!is.na(OPT_TRANCHE) || !is.na(i_comb)) stop("--seulement mw : --tranche et --combiner reserves au volet lognormal")
  hors_mw <- intersect(c("--jeu", "--graine-ic", "--B-ic"), ARGS)
  if (length(hors_mw)) stop("--seulement mw : option(s) du volet lognormal sans objet : ", paste(hors_mw, collapse = ", "))
}
# Nom du volet dans le fichier ecrit (--ecrire, --sortie).
NOM_FICHIER <- if (VOLET_MW) "MW" else OPT_JEU
if (!is.finite(OPT_R) || OPT_R < 1L) stop("--R : entier >= 1")

# Configuration de run_engine() reproduite (cas de reference "premium").
METHODE <- "premium"; SEGMENT <- 1; ANNEXE <- "II"; NATURE <- "brutes"
ALPHA <- 0.10; THETA_EQUIV <- 0.10
# Regle R4 retiree par D1-Fb (#218, #230) ; reproduit la regle des mesures
# anterieures.
SEUIL_PUISSANCE_PENTE_R4 <- 0.5

# --- Chargement du moteur et des outils --------------------------------------
DOSSIER_SCRIPT <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f) == 1L) dirname(f) else if (file.exists("tests/outils_tests.R")) "tests" else "."
})
source(file.path(DOSSIER_SCRIPT, "outils_tests.R"))
# --B-ic est passe a run_engine() : il doit etre au moins B_MIN_USAGE du moteur
# (erreur d'usage en dessous ; constat C1 de la revue finale d'E1), seuil qui
# couvre celui de l'IC bootstrap (plus de 20 replications).
if (!is.finite(OPT_B_IC) || OPT_B_IC < B_MIN_USAGE)
  stop(sprintf("--B-ic : entier >= B_MIN_USAGE = %d (minimum admis par run_engine())", B_MIN_USAGE))

# commit_depot() (sans mention du suivi du script) et
# motifs_non_versionnable() : tests/outils_tests.R (#205).

# Plateforme de calcul (#171) : R, systeme, machine, BLAS, LAPACK (copie de
# tests/calibration_mc_t8.R). Champ du contexte : des tranches calculees sur
# des plateformes differentes ne se combinent pas (certains comptes dependent
# de l'optimiseur : regime de delta chapeau, reperes proches d'un seuil).
plateforme_calcul <- function() {
  txt <- function(v) if (is.null(v) || !length(v) || is.na(v[1]) || !nzchar(v[1])) "non renseign\u00e9" else unname(v[1])
  si <- Sys.info()
  sprintf("%s ; %s ; %s, %s ; BLAS : %s ; LAPACK : %s (version %s)",
          R.version.string, txt(utils::sessionInfo()$running), txt(si[["sysname"]]), txt(si[["machine"]]),
          txt(extSoftVersion()["BLAS"]), txt(La_library()), txt(La_version()))
}

# Empreintes md5 du code execute (#171, elargie par le mainteneur le
# 30/09/2026 ; copie adaptee de empreintes_code() de
# tests/calibration_mc_t8.R : script lu dans --file=, aucun fichier lu en
# plus) : moteur du depot, tests/outils_tests.R effectivement charge (celui
# du dossier du script), script execute ; "depot" ou "hors depot" selon que
# le fichier charge est celui du depot. Champ du contexte : un code different
# au meme commit (copie modifiee de outils_tests.R ou du moteur) change le
# contexte, et --combiner refuse. Lues au debut du calcul.
empreintes_code <- function(script_depot) {
  fichier <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  fichier <- if (length(fichier) == 1L) fichier else NA_character_
  meme <- function(a, b) !is.na(a) && file.exists(a) && file.exists(b) &&
    identical(normalizePath(a), normalizePath(b))
  md5 <- function(f) if (is.na(f) || !file.exists(f)) "absent" else unname(tools::md5sum(f))
  lieu <- function(f, ref) if (meme(f, file.path(RACINE, ref))) "d\u00e9p\u00f4t" else "hors d\u00e9p\u00f4t"
  outils <- file.path(DOSSIER_SCRIPT, "outils_tests.R")
  paste(c(sprintf("R/engine.R %s", md5(file.path(RACINE, "R", "engine.R"))),
          sprintf("tests/outils_tests.R charg\u00e9 (%s) %s", lieu(outils, "tests/outils_tests.R"), md5(outils)),
          sprintf("script ex\u00e9cut\u00e9 (%s) %s", lieu(fichier, script_depot), md5(fichier))), collapse = " ; ")
}
EMPREINTES <- empreintes_code("tests/taux_franchissement_reperes.R")

# Gardes anticipees de --ecrire (#205), avant tout calcul : commit et
# empreintes courants (de l'execution, ou de la combinaison ; ceux des
# tranches, lus dans leurs fichiers, restent controles a l'ecriture) et
# dossier docs/tableaux/ ; memes refus qu'au moment d'ecrire, ou ils sont
# repris (l'etat du depot peut changer pendant le calcul).
if (OPT_ECRIRE) {
  nv0 <- motifs_non_versionnable(commit_depot(), EMPREINTES,
                                 if (length(FICHIERS_COMB)) "de la combinaison" else "de l'ex\u00e9cution")
  if (length(nv0)) {
    message("--ecrire refuse (tableau versionne dans docs/tableaux/) : ", paste(nv0, collapse = " ; "),
            " -- aucun fichier ecrit ; relancer sur un arbre propre, ou --sortie DOSSIER hors du depot")
    quit(status = 1L)
  }
  if (!dir.exists(file.path(RACINE, "docs", "tableaux")))
    stop("dossier de sortie introuvable : ", file.path(RACINE, "docs", "tableaux"))
}
# Chemin (existant) sous la racine du depot (copie de tests/calibration_mc_t8.R) :
# --sortie doit viser hors du depot ; --ecrire est le seul chemin qui ecrit
# dans le depot.
sous_depot <- function(chemin) {
  # separateur "/" sur toutes les plateformes (normalizePath() rend des "\\"
  # sous Windows, ou .Platform$file.sep vaut pourtant "/") ; casse ignoree
  # sous Windows, dont le systeme de fichiers ne la distingue pas
  d <- normalizePath(chemin, winslash = "/", mustWork = TRUE)
  r <- normalizePath(RACINE, winslash = "/", mustWork = TRUE)
  if (.Platform$OS.type == "windows") { d <- tolower(d); r <- tolower(r) }
  identical(d, r) || startsWith(d, paste0(r, "/"))
}
if (!is.na(OPT_SORTIE) && sous_depot(OPT_SORTIE))
  stop("--sortie : dossier sous le depot refuse (--ecrire est le seul chemin qui ecrit dans le depot) : ", OPT_SORTIE)
# Ecriture du tableau (--ecrire ou --sortie) ; nv : motifs de non-versionnement
# (--ecrire refuse, code 1, rien d'ecrit, s'il y en a).
DATE_SORTIE <- format(Sys.Date(), "%Y%m%d")
# Fichier cible ; refus (code 1) s'il existe deja : jamais d'ecrasement
# (constat T1 d'audit). Verifie des le debut, avant tout calcul, et de
# nouveau au moment d'ecrire. Avec --ecrire, garde d'ecrasement d'abord
# (#173) : refus d'un fichier suivi par git sans --remplacer ; avec
# --remplacer, seul un fichier suivi est remplace (un fichier existant non
# suivi reste refuse) ; attribut "remplaces" : fichier remplace et md5
# d'avant, cites par le T0.
cible_fichier <- function(jeu) {
  dossier <- if (OPT_ECRIRE) file.path(RACINE, "docs", "tableaux") else OPT_SORTIE
  f <- file.path(dossier, sprintf("%s-issue%s-%s.md", DATE_SORTIE, OPT_ISSUE, jeu))
  remplaces <- if (OPT_ECRIRE) garde_ecrasement(f, OPT_REMPLACER, RACINE) else NULL
  if (file.exists(f) && !length(ligne_remplacement(remplaces, f))) {
    message("--ecrire / --sortie refuse : fichier existant, jamais ecrase : ", f)
    quit(status = 1L)
  }
  structure(f, remplaces = remplaces)
}
ecrire_fichier <- function(jeu, lignes, nv) {
  if (!OPT_ECRIRE && is.na(OPT_SORTIE)) return(invisible(NULL))
  if (OPT_ECRIRE && length(nv)) {
    message("--ecrire refuse (tableau versionne dans docs/tableaux/) : ", paste(nv, collapse = " ; "),
            " -- aucun fichier ecrit ; relancer sur un arbre propre, ou --sortie DOSSIER hors du depot")
    quit(status = 1L)
  }
  f <- cible_fichier(jeu)
  if (OPT_ECRIRE) lignes <- inserer_t0(lignes, ligne_remplacement(attr(f, "remplaces"), f))
  f <- as.vector(f)
  con <- file(f, open = "wb")
  writeLines(enc2utf8(lignes), con, useBytes = TRUE)
  close(con)
  message("\u00e9crit : ", f)
}
if ((OPT_ECRIRE || !is.na(OPT_SORTIE)) && !length(FICHIERS_COMB)) invisible(cible_fichier(NOM_FICHIER))
txt_versionnable <- function(nv) if (length(nv)) paste("non :", paste(nv, collapse = " ; ")) else "oui"

# Console en UTF-8 quelle que soit la locale (meme definition que
# tests/comparer_ajusteurs_bootstrap.R).
ecrire_console <- function(x) writeLines(enc2utf8(x), useBytes = TRUE)

# --essai (M39) : duree estimee d'une execution complete (R_COMPLET
# replications, un seul processus, ce poste) = duree fixe (tout ce qui ne
# croit pas avec R : controle d'integrite, chargement, ...) + duree par
# replication x R_COMPLET. t_fixe et t_rep_unit en secondes. Extrapolation
# de R replications d'essai : estimation bruitee, sans intervalle.
txt_duree_complete <- function(t_fixe, t_rep_unit, n_rep) {
  t_c <- t_fixe + t_rep_unit * R_COMPLET
  sprintf("%.0f s (%.2f h) pour R = %d, un seul processus : %.0f s fixes + %.2f s par r\u00e9plication \u00d7 %d (extrapol\u00e9 de %d r\u00e9plication(s) d'essai)",
          t_c, t_c / 3600, R_COMPLET, t_fixe, t_rep_unit, R_COMPLET, n_rep)
}
LIB_DUREE_COMPLETE <- "Dur\u00e9e estim\u00e9e d'une ex\u00e9cution compl\u00e8te (--essai)"

# --- Mise en forme -------------------------------------------------------------
ligne_md <- function(...) paste0("| ", paste(..., sep = " | "), " |")
entete_md <- function(cols) c(ligne_md(paste(cols, collapse = " | ")),
                              ligne_md(paste(rep("---", length(cols)), collapse = " | ")))
pct <- function(k, n) if (n > 0) sprintf("%.1f %%", 100 * k / n) else "NA"
ic_cp <- function(k, n) if (n > 0) {
  ci <- stats::binom.test(k, n)$conf.int
  sprintf("[%.1f %% ; %.1f %%]", 100 * ci[1], 100 * ci[2])
} else "NA"

# --- Reperes ---------------------------------------------------------------------
# cle : identifiant des comptes ; groupe : "diag" (repere d'un diagnostic,
# tableau T1) ou "regle" (regle de restitution R4 ou position de delta
# chapeau, tableau T1 bis : pas des reperes de diagnostic) ; seuil et source :
# affiches. Le seuil 4/T est celui que usp_tests() imprime ; 10 % est
# REPERE_INFLUENCE_SIGMA du moteur ; 20 %, 50 % et 80 % sont les reperes
# conventionnels des fiches (commentaire de usp_tests(), famille G) ; 1/2 est
# SEUIL_PUISSANCE_PENTE_R4 (regle de restitution R4, #44, convention ; copie
# locale, R4 retiree du moteur par D1-Fb, #218, #230). Le repere
# 2k/T des leviers est traite a part (deterministe a X fixes, voir l'en-tete).
LIGNE_COOK  <- "Points influents (distance de Cook)"
LIGNE_LEV   <- "Leviers (hat values)"
LIGNE_R2    <- "Coefficient de determination R2"
LIGNE_PENTE <- "Test de Pitman sur la pente (lien positif pertes / volume)"
LIGNE_FISH  <- "Test de Fisher (significativite globale)"
LIGNE_JACK  <- "Sensibilite au retrait d'une annee (jackknife)"
LIGNE_IC    <- "Largeur relative de l'IC bootstrap 90%"
# Lignes de usp_tests() ajoutees par l'issue #45, non reconstruites par
# traiter() et hors perimetre (aucun repere n'y porte ; voir l'en-tete) :
# libelles "test" exacts du moteur.
LIGNES_HORS_PERIMETRE <- c(
  "Largeur relative de l'IC bootstrap 90% (delta fixe a delta estime)",
  "Rapport de vraisemblance : delta = 0 (variance lineaire en volume)",
  "Rapport de vraisemblance : delta = 1 (variance quadratique en volume)")
# Lignes de lecture conjointe (#297) : posees par engine_p_famille() ("p de
# famille (minP, lecture conjointe)", une par famille, et "p globale (minP,
# lecture conjointe de la batterie)"), hors perimetre (#297). Reperees par
# la fonction qui les pose, non par leur nom (repete d'une famille a l'autre :
# le controle "exactement une fois" de LIGNES_HORS_PERIMETRE les refuserait ;
# avis d'actuary sur #402) ; l'etiquette est le champ fonction de add().
FONCTION_LECTURE_CONJOINTE <- "engine_p_famille"
fonction_ligne <- function(l) {
  f <- l$fonction
  if (is.null(f) || length(f) != 1L || is.na(f)) NA_character_ else as.character(f)
}
est_lecture_conjointe <- function(tt) vapply(tt, fonction_ligne, "") %in% FONCTION_LECTURE_CONJOINTE
TXT_LECTURE_CONJOINTE <- "lignes de lecture conjointe pos\u00e9es par engine_p_famille() (\u00ab p de famille \u00bb, \u00ab p globale \u00bb ; #297)"
# Lignes de usp_tests() RECONSTRUITES par traiter() mais hors de la
# population des mesures versionnees sur 48 lignes (#423, Q-46-17 (a) ; voir
# l'en-tete) : exclues de T2 et des deux cotes du controle d'integrite, a la
# difference de LIGNES_HORS_PERIMETRE (non reconstruites). Libelles "test"
# exacts du moteur ; raison ecrite de l'exclusion dans TXT_HORS_POPULATION.
LIGNES_HORS_POPULATION <- "Test de Student sur la pente (modele auxiliaire MCO)"
TXT_HORS_POPULATION <- paste(
  "Ligne ajout\u00e9e par #423 (02/11/2026), apr\u00e8s les mesures versionn\u00e9es sur 48 lignes, et hors de leur",
  "population (Q-46-17 (a), aucune mesure longue relanc\u00e9e). La ligne est un diagnostic par construction : de type",
  "diagnostic, ou non applicable sous le pr\u00e9dicat de la ligne Pitman. Son verdict est INFO, sans p retenue : elle ne",
  "porte jamais ECHEC ni ALERTE et n'entre dans aucun agr\u00e9gat de verdicts. Aucun rep\u00e8re n'y porte. Sa p est",
  "\u00e9gale \u00e0 celle de la ligne Fisher, d\u00e9j\u00e0 dans la population.")
REPERES <- list(
  list(cle = "cook", groupe = "diag", libelle = "Distance de Cook : au moins une observation au-dessus",
       seuil = "4/T", source = "usp_tests() (d\u00e9tail de la ligne)"),
  list(cle = "r2", groupe = "diag", libelle = "R\u00b2 de lm(y ~ x) en dessous", seuil = "0,5",
       source = "usp_tests() (d\u00e9tail de la ligne)"),
  list(cle = "pente", groupe = "regle",
       libelle = "R\u00e8gle de restitution R4 (convention, #44 ; puissance unilat\u00e9rale, #169) : r\u00e8gle R4 retir\u00e9e du moteur par D1-Fb, reproduite par le script pour la comparabilit\u00e9 des mesures ant\u00e9rieures (test de Pitman sur la pente compt\u00e9 en diagnostic)",
       seuil = "puissance approch\u00e9e < 1/2", source = "SEUIL_PUISSANCE_PENTE_R4 (copie locale du script ; r\u00e8gle R4, #44, retir\u00e9e du moteur par D1-Fb, #218, #230)"),
  list(cle = "jack10", groupe = "diag", libelle = "Jackknife : \u00e9cart relatif max sur \u03c3_USP au-dessus", seuil = "10 %",
       source = "REPERE_INFLUENCE_SIGMA ; fiche du jackknife"),
  list(cle = "jack20", groupe = "diag", libelle = "Jackknife : \u00e9cart relatif max sur \u03c3_USP au-dessus", seuil = "20 %",
       source = "fiche du jackknife"),
  list(cle = "ic50", groupe = "diag", libelle = "IC bootstrap 90 % : largeur relative au-dessus", seuil = "50 %",
       source = "fiche de l'IC bootstrap"),
  list(cle = "ic80", groupe = "diag", libelle = "IC bootstrap 90 % : largeur relative au-dessus", seuil = "80 %",
       source = "fiche de l'IC bootstrap"),
  list(cle = "bord", groupe = "regle", libelle = "Position de \u03b4\u0302 : solution au bord (0 ou 1)",
       seuil = "TOL_DELTA_BORD", source = "usp_regime()"),
  list(cle = "bord0", groupe = "regle", libelle = "dont \u03b4\u0302 au bord 0",
       seuil = "\u03b4\u0302 \u2264 TOL_DELTA_BORD", source = "usp_regime()"),
  list(cle = "bord1", groupe = "regle", libelle = "dont \u03b4\u0302 au bord 1 (\u03c0\u0302 constant)",
       seuil = "\u03b4\u0302 \u2265 1 \u2212 TOL_DELTA_BORD", source = "usp_regime()")
)

# Libelles de T0 pour les lignes machine CONTEXTE (cle ASCII -> libelle).
LIBELLES_CONTEXTE <- c(
  jeu = "Jeu", modele = "Mod\u00e8le ajust\u00e9 (usp_ajuster())", configuration = "Configuration",
  sigma_usp = "\u03c3_USP observ\u00e9 (run_engine())", graines = "Graines", B_ic = "B de l'IC bootstrap",
  generateur = "G\u00e9n\u00e9rateur", commit = "Commit",
  plateforme = "Plateforme de calcul (R, syst\u00e8me, machine, BLAS, LAPACK)",
  empreintes = "Empreintes md5 du code ex\u00e9cut\u00e9",
  leviers = "Leviers (rep\u00e8re 2k/T, jeu observ\u00e9)",
  hors_perimetre = "Lignes de usp_tests() hors p\u00e9rim\u00e8tre (#45, #297, #423)")

# --- Mode --combiner ---------------------------------------------------------------
# Refus de la combinaison : message et code de sortie 1, aucun tableau.
refuser <- function(...) {
  message("--combiner : REFUS -- ", ...)
  quit(status = 1L)
}

# Lecture d'une sortie de tranche ; refus si elle est incomplete ou en echec.
lire_comptes <- function(f) {
  if (!file.exists(f)) refuser(f, " introuvable")
  l <- readLines(f, warn = FALSE, encoding = "UTF-8")
  champs <- function(etq) strsplit(sub(paste0("^", etq, "\t"), "", grep(paste0("^", etq, "\t"), l, value = TRUE)), "\t")
  unique1 <- function(etq) {
    x <- champs(etq)
    if (length(x) != 1L) refuser(f, " : ", length(x), " ligne(s) ", etq, " (une attendue) -- sortie de tranche incomplete ?")
    x[[1]]
  }
  par <- unique1("PARAMETRES")
  tr <- unique1("TRANCHE")
  integ <- champs("INTEGRITE")
  if (length(integ) != 1L) refuser(f, " : ligne INTEGRITE absente ou multiple")
  if (!identical(integ[[1]], "OK")) refuser(f, " : controle d'integrite de la tranche en ECHEC (INTEGRITE\t", integ[[1]][1], ")")
  n_ann <- suppressWarnings(as.integer(unique1("NCOMPTES")))
  fin <- unique1("FIN")
  non_vides <- l[nzchar(trimws(l))]
  if (!length(non_vides) || !startsWith(non_vides[length(non_vides)], "FIN\t"))
    refuser(f, " : la ligne FIN n'est pas la derniere ligne -- sortie tronquee ou modifiee")
  cp <- champs("COMPTE")
  if (is.na(n_ann) || length(cp) != n_ann || !identical(as.integer(fin), n_ann))
    refuser(f, sprintf(" : %d ligne(s) COMPTE lue(s), NCOMPTES = %s, FIN = %s -- sortie tronquee ou modifiee",
                       length(cp), n_ann, fin))
  if (any(lengths(cp) != 2L) || anyNA(suppressWarnings(as.numeric(vapply(cp, `[`, "", 2L)))))
    refuser(f, " : ligne COMPTE illisible")
  ctx <- champs("CONTEXTE")
  if (!length(ctx) || any(lengths(ctx) != 2L)) refuser(f, " : lignes CONTEXTE absentes ou illisibles")
  ctx <- stats::setNames(vapply(ctx, `[`, "", 2L), vapply(ctx, `[`, "", 1L))
  if (!setequal(names(ctx), names(LIBELLES_CONTEXTE)) || anyDuplicated(names(ctx)))
    refuser(f, " : lignes CONTEXTE incompletes (attendues : ", paste(names(LIBELLES_CONTEXTE), collapse = ", "), ")")
  list(parametres = par, debut = as.integer(tr[1]), fin = as.integer(tr[2]), contexte = ctx[names(LIBELLES_CONTEXTE)],
       comptes = stats::setNames(as.numeric(vapply(cp, `[`, "", 2L)), vapply(cp, `[`, "", 1L)))
}

# Lignes de T0 tirees du contexte (vecteur nomme par les cles de
# LIBELLES_CONTEXTE).
lignes_contexte <- function(ctx) vapply(names(LIBELLES_CONTEXTE), function(k)
  ligne_md(LIBELLES_CONTEXTE[[k]], ctx[[k]]), "")

# --- Tableaux a partir des comptes -------------------------------------------------
# cpt : vecteur nomme de comptes ("k|cle", "n|cle", "type|ligne|type",
# "inop|ligne", "nl|ligne", "k|lev_diff" et "n|lev_diff" : replications dont
# la valeur max h_t differe de celle du jeu observe) ; lev : texte du
# contexte "leviers".
tableau_reperes <- function(cpt, groupe) {
  g <- function(n) if (n %in% names(cpt)) cpt[[n]] else 0
  # T1 bis : la regle R4 n'est pas un repere (CONTEXT.md, "Indice
  # d'identifiabilite de la pente") ; premiere colonne nommee en consequence.
  L <- entete_md(c(if (identical(groupe, "diag")) "Rep\u00e8re" else "R\u00e8gle ou position",
                   "Seuil", "Source du seuil", "Franchi", "n", "Taux", "IC 95 % (Clopper-Pearson)"))
  for (r in REPERES) if (identical(r$groupe, groupe)) {
    k <- g(paste0("k|", r$cle)); n <- g(paste0("n|", r$cle))
    L <- c(L, ligne_md(r$libelle, r$seuil, r$source, k, n, pct(k, n), ic_cp(k, n)))
  }
  L
}
tableaux <- function(cpt, R, lev) {
  g <- function(n) if (n %in% names(cpt)) cpt[[n]] else 0
  note_n <- sprintf(paste("n : r\u00e9plications o\u00f9 la grandeur existe et porte une valeur finie",
                          "(sur %d). IC : incertitude Monte-Carlo sur le taux (fonction de R), pas",
                          "l'erreur d'approximation en T."), R)
  L <- c("### T1 -- taux de franchissement des rep\u00e8res des diagnostics (constat de simulation sous le mod\u00e8le ajust\u00e9)", "",
         tableau_reperes(cpt, "diag"), "", note_n, "",
         sprintf(paste("Leviers (rep\u00e8re 2k/T, k = 1) : d\u00e9terministe \u00e0 X fix\u00e9s (%s), hors des taux simul\u00e9s ;",
                       "valeur des r\u00e9plications identique \u00e0 celle du jeu observ\u00e9 : %.0f sur %.0f."),
                 lev, g("n|lev_diff") - g("k|lev_diff"), g("n|lev_diff")), "",
         "### T1 bis -- r\u00e8gle de restitution R4 (r\u00e8gle R4 retir\u00e9e du moteur par D1-Fb, reproduite par le script pour la comparabilit\u00e9 des mesures ant\u00e9rieures) et position de \u03b4\u0302 (constat de simulation sous le mod\u00e8le ajust\u00e9 ; pas des rep\u00e8res de diagnostic)", "",
         tableau_reperes(cpt, "regle"), "", note_n, "")
  lignes <- unique(sub("^nl\\|", "", grep("^nl\\|", names(cpt), value = TRUE)))
  types <- c("test", "diagnostic", "non applicable")
  L <- c(L, "### T2 -- classement des lignes de usp_tests() sur les r\u00e9plications (lignes non restitu\u00e9es \"test\" au moins une fois)", "",
         entete_md(c("Ligne", "n", "test", "diagnostic", "dont inop\u00e9rant (INFO)", "non applicable")))
  for (li in lignes) {
    n <- g(paste0("nl|", li)); kt <- vapply(types, function(ty) g(paste0("type|", li, "|", ty)), numeric(1))
    ki <- g(paste0("inop|", li))
    if (kt[["test"]] == n && ki == 0) next
    L <- c(L, ligne_md(li, n, pct(kt[["test"]], n), pct(kt[["diagnostic"]], n), pct(ki, n),
                       pct(kt[["non applicable"]], n)))
  }
  c(L, "", "Inop\u00e9rant : ligne de type test dont p_min \u2265 \u03b1, restitu\u00e9e diagnostic INFO (r\u00e8gle R1, #44) ; compt\u00e9e aussi dans la colonne diagnostic.", "",
    paste0("Hors p\u00e9rim\u00e8tre, non reconstruites dans les r\u00e9plications et absentes de T2 (aucun rep\u00e8re n'y porte ; #45) : ",
           paste0("\"", LIGNES_HORS_PERIMETRE, "\"", collapse = ", "), "."),
    paste0("Hors p\u00e9rim\u00e8tre (#423), reconstruite(s) mais absente(s) de T2 et du contr\u00f4le d'int\u00e9grit\u00e9 : ",
           paste0("\"", LIGNES_HORS_POPULATION, "\"", collapse = ", "), ". ", TXT_HORS_POPULATION),
    paste0("Hors p\u00e9rim\u00e8tre (#297), absentes de T2 : ", TXT_LECTURE_CONJOINTE, ". Aucun rep\u00e8re n'y porte ; ",
           "leur type est constant par construction (diagnostic, ADR 0001), donc sans information ici ; leur p-value d\u00e9pend ",
           "de la loi jointe du bootstrap, que ce script ne reconstruit pas ; leur niveau est mesur\u00e9 par la campagne de #297 ",
           "(docs/tableaux/20261026-issue297-calibration-famille-ln.md)."), "")
}

# --- Volet Merz-Wuthrich (issue #89 ; --seulement mw) -----------------------------
# Plan de simulation : voir l'en-tete. Le volet s'execute ici et termine le
# script (quit) ; le volet lognormal qui suit n'est pas lance.
# Triangle simule sous le modele de Mack ajuste aj, a partir d'un vecteur eps
# de longueur sum_{i=0}^{I-1} (I - i) ; NULL si une cellule simulee est <= 0
# ou non finie (essai rejete).
mw_simuler_triangle <- function(aj, eps) {
  I <- aj$I; tri <- aj$tri; s <- sqrt(aj$sigma2); k <- 0L
  for (i in 0:(I - 1L)) for (j in 0:(I - i - 1L)) {
    k <- k + 1L
    v <- aj$f[j + 1] * tri[i + 1, j + 1] + s[j + 1] * sqrt(tri[i + 1, j + 1]) * eps[k]
    if (!is.finite(v) || v <= 0) return(NULL)
    tri[i + 1, j + 2] <- v
  }
  tri
}
ligne_md_v <- function(v) ligne_md(paste(v, collapse = " | "))
volet_mw <- function() {
  integ <- character(0)
  t0 <- Sys.time()
  TRI <- .tri
  AJ0 <- mw_ajuster(TRI)
  I <- AJ0$I
  if (!all(is.finite(AJ0$f)) || !all(is.finite(AJ0$sigma2)) || any(AJ0$sigma2 < 0))
    integ <- c(integ, "triangle observe : f chapeau ou sigma2 chapeau non fini ou negatif")
  INF0 <- mw_influence(AJ0)
  colorees0 <- sprintf("(%d,%d)", INF0$i[INF0$fort_dfbetas], INF0$j[INF0$fort_dfbetas])
  ATTENDUES <- c("(0,2)", "(0,3)", "(1,4)")
  if (!identical(sort(colorees0), sort(ATTENDUES)))
    integ <- c(integ, sprintf("triangle observe : cellules colorees %s, attendues %s",
                              paste(colorees0, collapse = " "), paste(ATTENDUES, collapse = " ")))
  CELL <- paste(INF0$i, INF0$j)
  N_J <- vapply(INF0$j, function(j) I - j, numeric(1))
  n_eps <- as.integer(I * (I + 1) / 2)
  # Tirages : un seul flux, avant tout calcul.
  sim <- engine_sous_graine(OPT_GRAINE, {
    tris <- vector("list", OPT_R); rejets <- 0L
    for (b in seq_len(OPT_R)) repeat {
      tb <- mw_simuler_triangle(AJ0, stats::rnorm(n_eps))
      if (!is.null(tb)) { tris[[b]] <- tb; break }
      rejets <- rejets + 1L
    }
    list(tris = tris, rejets = rejets)
  })
  t_tirage <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  t0 <- Sys.time()
  DFB <- matrix(NA_real_, OPT_R, length(CELL)); FORT <- matrix(FALSE, OPT_R, length(CELL))
  NB <- matrix(FALSE, OPT_R, length(CELL))
  n_contrat <- 0L; n_cellules <- 0L
  for (b in seq_len(OPT_R)) {
    inf <- mw_influence(mw_ajuster(sim$tris[[b]]))
    if (!identical(paste(inf$i, inf$j), CELL)) { n_cellules <- n_cellules + 1L; next }
    if (!identical(inf$fort_dfbetas, !is.na(inf$dfbetas) & abs(inf$dfbetas) > inf$repere_dfbetas) ||
        !isTRUE(all.equal(inf$repere_dfbetas, REPERE_DFBETAS_MW / sqrt(N_J), tolerance = 0)) ||
        !is.logical(inf$dfbetas_non_borne) || anyNA(inf$dfbetas_non_borne) ||
        any(inf$dfbetas_non_borne & !is.na(inf$dfbetas)))
      n_contrat <- n_contrat + 1L
    DFB[b, ] <- inf$dfbetas; FORT[b, ] <- inf$fort_dfbetas; NB[b, ] <- inf$dfbetas_non_borne
  }
  t_rep <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  if (n_cellules) integ <- c(integ, sprintf("%d replication(s) : cellules de mw_influence() differentes de celles du triangle observe", n_cellules))
  if (n_contrat) integ <- c(integ, sprintf("%d replication(s) : fort_dfbetas, repere_dfbetas ou dfbetas_non_borne hors contrat (|DFBETAS| > %g/sqrt(n_j), NA = FALSE ; non borne logique, sans NA, DFBETAS NA)",
                                           n_contrat, REPERE_DFBETAS_MW))
  ABS2 <- !is.na(DFB) & abs(DFB) > 2
  # M1 : taux par n_j et global (n_j >= 3).
  ligne_taux <- function(lib, cols) {
    n_cel <- OPT_R * length(cols); d <- DFB[, cols, drop = FALSE]
    n_def <- sum(!is.na(d)); k1 <- sum(FORT[, cols]); k2 <- sum(ABS2[, cols])
    ligne_md(lib, length(cols), n_cel, sprintf("%d (%s)", n_cel - n_def, pct(n_cel - n_def, n_cel)),
             k1, pct(k1, n_def), ic_cp(k1, n_def), k2, pct(k2, n_def), ic_cp(k2, n_def))
  }
  L1 <- entete_md(c("n_j", "Cellules par triangle", "Cellules (R × cellules)", "DFBETAS NA",
                    "Franchi 2/√n_j", "Taux 2/√n_j", "IC 95 % (Clopper-Pearson)",
                    "Franchi |DFBETAS| > 2", "Taux absolu 2", "IC 95 % (Clopper-Pearson)"))
  for (n in sort(unique(N_J[N_J >= 3]), decreasing = TRUE)) L1 <- c(L1, ligne_taux(as.character(n), which(N_J == n)))
  L1 <- c(L1, ligne_taux("global (n_j ≥ 3)", which(N_J >= 3)))
  c2 <- which(N_J == 2)
  na2 <- sum(is.na(DFB[, c2])); fort2 <- sum(FORT[, c2])
  c3 <- which(N_J >= 3)
  na3 <- sum(is.na(DFB[, c3])); nb3 <- sum(NB[, c3]); nb3_tri <- sum(rowSums(NB) > 0)
  # M2 : cellules colorees par triangle.
  nb <- rowSums(FORT); nb2 <- rowSums(ABS2)
  resume <- function(v) {
    q <- stats::quantile(v, c(0, .05, .25, .5, .75, .95, 1), names = FALSE, type = 7)
    m <- mean(v); e <- stats::sd(v) / sqrt(length(v))
    c(sprintf("%.3f", m), sprintf("[%.3f ; %.3f]", m - 1.96 * e, m + 1.96 * e), sprintf("%.3f", stats::sd(v)),
      paste(sprintf("%g", q), collapse = " / "))
  }
  L2 <- c(entete_md(c("Repère", "Moyenne", "IC 95 % de la moyenne (asymptotique, R triangles iid)", "Écart-type",
                      "min / 5 % / 25 % / médiane / 75 % / 95 % / max")),
          ligne_md_v(c("2/√n_j (fort_dfbetas)", resume(nb))),
          ligne_md_v(c("absolu 2", resume(nb2))))
  dist <- table(factor(nb, levels = 0:max(nb)))
  L3 <- c(entete_md(c("Cellules colorées (2/√n_j)", names(dist))),
          ligne_md_v(c("Triangles", as.vector(dist))),
          ligne_md_v(c("Part", vapply(as.vector(dist), function(k) pct(k, OPT_R), ""))))
  PAR <- sprintf("volet=mw;triangle=reserve2;R=%d;graine=%.0f;repere=%g/sqrt(n_j)", OPT_R, OPT_GRAINE, REPERE_DFBETAS_MW)
  NV <- c(motifs_non_versionnable(commit_depot(), EMPREINTES, "de l'exécution"), if (OPT_ESSAI) "essai (--essai)")
  t_tot <- as.numeric(difftime(Sys.time(), t_debut, units = "secs"))
  # --essai : tirages et replications croissent avec R ; le reste est fixe.
  TXT_DUREE_COMPLETE <- txt_duree_complete(t_tot - t_tirage - t_rep, (t_tirage + t_rep) / OPT_R, OPT_R)
  sortie <- c(
    "## Taux de franchissement du repère DFBETAS de mw_influence() sous le modèle de Mack ajusté (issue #89)", "",
    sprintf("Paramètres : %s", PAR), "",
    "### T0 -- contexte", "",
    entete_md(c("Grandeur", "Valeur")),
    ligne_md("Triangle", sprintf("reserve2 : tests/donnees/triangle_mw.csv (.tri de tests/outils_tests.R), I = J = %d", I)),
    ligne_md("Modèle ajusté (mw_ajuster())", sprintf("f̂_j = %s ; σ̂²_j = %s",
                                                              paste(sprintf("%.6g", AJ0$f), collapse = ", "),
                                                              paste(sprintf("%.6g", AJ0$sigma2), collapse = ", "))),
    ligne_md("Simulation", paste("C(i,j+1) = f̂_j C(i,j) + σ̂_j √C(i,j) ε, ε ~ N(0,1) iid ;",
                                 "première colonne observée fixée ; essai rejeté et redessiné si une cellule simulée est ≤ 0")),
    ligne_md("Repère de lecture", sprintf("|DFBETAS| > REPERE_DFBETAS_MW / √n_j, REPERE_DFBETAS_MW = %g", REPERE_DFBETAS_MW)),
    ligne_md("Cellules colorées sur le triangle observé", paste(colorees0, collapse = " ")),
    ligne_md("Graine (jeux simulés)", sprintf("%.0f, sous engine_sous_graine()", OPT_GRAINE)),
    ligne_md("Générateur", paste(ENGINE_RNG_KIND, collapse = ", ")),
    ligne_md("Réplications", sprintf("%d", OPT_R)),
    ligne_md("Essais rejetés et redessinés (cellule ≤ 0)", sprintf("%d", sim$rejets)),
    ligne_md("Commit", commit_depot()),
    ligne_md("Plateforme de calcul (R, système, machine, BLAS, LAPACK)", plateforme_calcul()),
    ligne_md("Empreintes md5 du code exécuté", EMPREINTES),
    ligne_md("Durée (s)", sprintf("tirages %.1f ; réplications %.1f ; total %.1f", t_tirage, t_rep, t_tot)),
    if (OPT_ESSAI) ligne_md(LIB_DUREE_COMPLETE, TXT_DUREE_COMPLETE),
    ligne_md("Versionnable (--ecrire)", txt_versionnable(NV)),
    ligne_md("Contrôle d'intégrité", if (length(integ)) "ÉCHEC" else "OK"), "",
    if (OPT_ESSAI) c(paste0("**Essai (--essai) : non versionnable.** ", LIB_DUREE_COMPLETE, " : ", TXT_DUREE_COMPLETE, "."), ""),
    "### M1 -- taux de franchissement par cellule, par n_j (constat de simulation sous le modèle ajusté)", "",
    L1, "",
    sprintf(paste("n_j = 2 : %d cellule(s) par triangle, DFBETAS NA par construction (s²_(i) sans degré de liberté) :",
                  "NA %d sur %d, colorées %d. DFBETAS NA hors n_j = 2 : voir la colonne « DFBETAS NA » (ligne globale)."),
            length(c2), na2, OPT_R * length(c2), fort2),
    sprintf(paste("n_j ≥ 3 : DFBETAS NA %d sur %d ; dont DFBETAS non borné (dfbetas_non_borne) %d,",
                  "dans %d triangle(s)."), na3, OPT_R * length(c3), nb3, nb3_tri),
    paste("Taux : sur les cellules où DFBETAS est défini. IC : incertitude Monte-Carlo sur le taux (fonction de R),",
          "pas l'erreur d'approximation en T ; Clopper-Pearson suppose des cellules indépendantes, ce que ne sont",
          "pas les cellules d'une même colonne ni d'un même triangle : IC indicatif."), "",
    "### M2 -- nombre de cellules colorées par triangle (sur les cellules n_j ≥ 3)", "",
    L2, "", L3, "",
    if (length(integ)) c("Contrôle d'intégrité : ÉCHEC", paste("-", integ), ""))
  ecrire_console(sortie)
  if (!length(integ)) ecrire_fichier(NOM_FICHIER, sortie, NV)
  quit(status = if (length(integ)) 1L else 0L)
}
if (VOLET_MW) volet_mw()

if (length(FICHIERS_COMB)) {
  parts <- lapply(FICHIERS_COMB, lire_comptes)
  par <- unique(vapply(parts, `[[`, "", "parametres"))
  if (length(par) != 1L) refuser("parametres differents entre les fichiers")
  ctx <- unique(lapply(parts, `[[`, "contexte"))
  if (length(ctx) != 1L) {
    k_diff <- names(LIBELLES_CONTEXTE)[vapply(names(LIBELLES_CONTEXTE), function(k)
      length(unique(vapply(parts, function(p) p$contexte[[k]], ""))) > 1L, logical(1))]
    refuser("contexte (T0) different entre les tranches : ", paste(k_diff, collapse = ", "))
  }
  ctx <- ctx[[1]]
  R_tot <- as.integer(sub("^.*;R=([0-9]+);.*$", "\\1", par))
  idx <- unlist(lapply(parts, function(p) seq.int(p$debut, p$fin)))
  if (anyDuplicated(idx) || !setequal(idx, seq_len(R_tot)))
    refuser("les tranches ne couvrent pas 1..", R_tot, " exactement une fois")
  cles <- unique(unlist(lapply(parts, function(p) names(p$comptes))))
  cpt <- stats::setNames(vapply(cles, function(k) sum(vapply(parts, function(p)
    if (k %in% names(p$comptes)) p$comptes[[k]] else 0, numeric(1))), numeric(1)), cles)
  commit_comb <- commit_depot()
  nv <- c(motifs_non_versionnable(ctx[["commit"]], ctx[["empreintes"]]),
          motifs_non_versionnable(commit_comb, EMPREINTES, "de la combinaison"))
  if (OPT_ECRIRE && length(nv))
    refuser("--ecrire refuse (tableau versionne dans docs/tableaux/) : ", paste(nv, collapse = " ; "),
            " -- relancer sur un arbre propre, ou utiliser --sortie DOSSIER hors du depot")
  # fichier cible (et garde d'ecrasement, #173) apres le refus precedent
  if (OPT_ECRIRE || !is.na(OPT_SORTIE)) invisible(cible_fichier(sub("^jeu=(J[12]);.*$", "\\1", par)))
  sortie <- c(c(sprintf("## Taux de franchissement des rep\u00e8res -- combinaison de %d tranche(s)", length(parts)), "",
                   sprintf("Param\u00e8tres : %s", par), "",
                   "### T0 -- contexte (identique dans toutes les tranches, v\u00e9rifi\u00e9)", "",
                   entete_md(c("Grandeur", "Valeur")),
                   lignes_contexte(ctx),
                   ligne_md("R\u00e9plications", sprintf("%d (%d tranche(s) : %s)", R_tot, length(parts),
                                                          paste(vapply(parts, function(p) sprintf("%d-%d", p$debut, p$fin), ""),
                                                                collapse = ", "))),
                   ligne_md("Commit de la combinaison", commit_comb),
                   ligne_md("Empreintes md5 du combinateur", EMPREINTES),
                   ligne_md("Versionnable (--ecrire)", txt_versionnable(nv)),
                   ligne_md("Contr\u00f4le d'int\u00e9grit\u00e9", sprintf("OK dans les %d tranche(s) (agr\u00e9g\u00e9 : OK)", length(parts))), ""),
              tableaux(cpt, R_tot, ctx[["leviers"]]))
  ecrire_console(sortie)
  ecrire_fichier(sub("^jeu=(J[12]);.*$", "\\1", par), sortie, nv)
  quit(status = 0L)
}

# --- Jeu et modele ajuste ----------------------------------------------------------
lire_j2 <- function() {
  f <- file.path(RACINE, "tests", "unitaires", "test_controles_numeriques.R")
  l <- readLines(f)
  env <- new.env()
  for (v in c("xi", "yi")) {
    li <- grep(sprintf("^%s <- c\\(", v), l, value = TRUE)
    if (length(li) != 1L) stop("J2 : ligne '", v, " <- c(' introuvable ou multiple dans ", f)
    eval(parse(text = li), envir = env)
  }
  list(x = env$xi, y = env$yi)
}
JEU <- if (OPT_JEU == "J1")
  list(x = .ln$xt, y = .ln$yt, libelle = "J1 : tests/donnees/donnees_ln.csv (jeu des cas de r\u00e9f\u00e9rence)") else
  c(lire_j2(), libelle = "J2 : xi, yi de tests/unitaires/test_controles_numeriques.R (\u03b4 estim\u00e9 int\u00e9rieur)")
X <- JEU$x; T_ <- length(X)
FIT0 <- usp_ajuster(X, JEU$y)
SIGMA_STD <- usp_parametre_standard(METHODE, SEGMENT, ANNEXE, NATURE, NULL,
                                    date_reference = DATE_REFERENCE_TESTS)$sigma_standard
BAREME <- usp_bareme_segment(SEGMENT, ANNEXE)

# Tranche
if (is.na(OPT_TRANCHE)) { DEBUT <- 1L; FIN <- OPT_R } else {
  m <- regmatches(OPT_TRANCHE, regexec("^([0-9]+)/([0-9]+)$", OPT_TRANCHE))[[1]]
  if (length(m) != 3L) stop("--tranche : forme i/K attendue")
  i <- as.integer(m[2]); K <- as.integer(m[3])
  if (K < 1L || i < 1L || i > K || K > OPT_R) stop("--tranche : 1 <= i <= K <= R")
  DEBUT <- as.integer(floor((i - 1) * OPT_R / K)) + 1L; FIN <- as.integer(floor(i * OPT_R / K))
}

# Les R jeux simules, d'un seul flux, avant tout calcul (independants du
# decoupage en tranches).
YSIM <- engine_sous_graine(OPT_GRAINE, t(vapply(seq_len(OPT_R), function(b) usp_simuler(FIT0), numeric(T_))))

# --- Traitement d'une replication ------------------------------------------------------
# Largeur relative de l'IC bootstrap 90 % de sigma_USP : boucle de
# usp_bootstrap() (usp_simuler() puis usp_ajuster_rapide() depuis l'optimum,
# replication ecartee si le reajustement echoue), sans les statistiques du
# catalogue ; IC et largeur comme run_engine(). Rend aussi sigma_boot (controle
# d'integrite).
ic_bootstrap <- function(fit, param, graine, B) {
  sig <- engine_sous_graine(graine, {
    s <- rep(NA_real_, B)
    for (k in seq_len(B)) {
      yk <- usp_simuler(fit)
      f <- try(usp_ajuster_rapide(fit$x, yk, fit$delta, fit$gamma), silent = TRUE)
      if (inherits(f, "try-error")) next
      s[k] <- f$sigma
    }
    s
  })
  sig <- sig[is.finite(sig)]
  usp_b <- param$credibilite * sig * param$correction_taille + (1 - param$credibilite) * param$sigma_standard
  ic <- if (length(usp_b) > 20) stats::quantile(usp_b, c(.025, .05, .5, .95, .975)) else NULL
  list(sigma_boot = sig, largeur = if (!is.null(ic)) unname((ic[4] - ic[2]) / param$sigma_usp) else NULL)
}

# Elements du jackknife de run_engine() (ecart relatif max sur sigma_USP,
# annee la plus influente, annees d'influence egale a la precision numerique
# pres, annees non evaluables : #224, #327, #329), lus dans le corps de
# run_engine() au lieu d'etre recopies (#346) : aucune fonction nommee du
# moteur ne les expose, et une copie derive (elle ignorait jack_non_evaluables
# et jack_annees depuis #224 et #327). Le bloc est le groupe d'affectations
# consecutives de d_jack a robustesse dans le meme bloc { } que l'affectation
# de robustesse ; seules celles qui portent sur le jackknife sont evaluees
# (liste blanche ; les affectations de fit$largeur_ic, fit$largeur_ic_restreint
# et le reordonnancement de fit, qui s'y intercalent, sont les exclusions
# attendues). Un nom de la liste blanche introuvable ou en double, un moteur
# sans ce bloc, ou toute instruction entre d_jack et robustesse qui n'est ni
# dans la liste blanche, ni une exclusion attendue, ni le if (jack_calcule),
# est une erreur : le script est a mettre a jour. Limite : l'exclusion du
# reordonnancement porte sur la cle fit seule, de sorte qu'une autre
# affectation fit <- ... serait ecartee sans erreur ; elle ne serait vue que
# par le controle d'integrite du jeu observe (estim et detail de la ligne
# jackknife).
CLES_BLOC_JACK <- c("d_jack", "jack_calcule", "fit$ecart_jackknife", "i_jack", "jack_annees", "robustesse")
CLES_EXCLUES_BLOC_JACK <- c("fit$largeur_ic", "fit$largeur_ic_restreint", "fit")
BLOC_JACK <- local({
  cle <- function(st) if (is.call(st) && as.character(st[[1L]])[1L] %in% c("<-", "=")) paste(deparse(st[[2L]]), collapse = "") else NA_character_
  cherche <- function(x) {
    if (!is.call(x)) return(NULL)
    if (identical(x[[1L]], as.name("{"))) {
      st <- as.list(x)[-1L]
      if ("robustesse" %in% vapply(st, cle, "")) return(st)
    }
    for (el in as.list(x)) { r <- cherche(el); if (!is.null(r)) return(r) }
    NULL
  }
  st <- cherche(body(run_engine))
  if (is.null(st)) stop("run_engine() : bloc de l'affectation de robustesse introuvable (script a mettre a jour)")
  k <- vapply(st, cle, "")
  i0 <- match("d_jack", k); i1 <- match("robustesse", k)
  if (is.na(i0) || i1 < i0) stop("run_engine() : affectations de d_jack et de robustesse introuvables ou dans l'ordre inverse (script a mettre a jour)")
  garde <- seq.int(i0, i1)
  # structure de controle du calcul des annees d'influence egale : if (jack_calcule) { ... jack_annees ... }
  est_if_jack <- function(x) is.call(x) && identical(x[[1L]], as.name("if")) && identical(x[[2L]], as.name("jack_calcule"))
  inconnues <- garde[!(k[garde] %in% c(CLES_BLOC_JACK, CLES_EXCLUES_BLOC_JACK)) & !vapply(st[garde], est_if_jack, TRUE)]
  if (length(inconnues))
    stop("run_engine() : instruction(s) inattendue(s) entre d_jack et robustesse (ni liste blanche, ni exclusion attendue) : ",
         paste(vapply(st[inconnues], function(x) substr(paste(deparse(x), collapse = " "), 1L, 70L), ""), collapse = " | "),
         " (script a mettre a jour)")
  garde <- garde[k[garde] %in% CLES_BLOC_JACK | vapply(st[garde], est_if_jack, TRUE)]
  if (!all(CLES_BLOC_JACK %in% k[garde]) || anyDuplicated(k[garde][!is.na(k[garde])]))
    stop("run_engine() : affectations du jackknife attendues (", paste(CLES_BLOC_JACK, collapse = ", "), ") absentes ou en double (script a mettre a jour)")
  st[garde]
})
# Evalue ce bloc sur l'ajustement fit, le jackknife jack et les parametres
# param d'une replication ; rend fit (avec ecart_jackknife, NULL si aucune
# annee evaluable) et robustesse, tels que run_engine() les passe a usp_tests().
robustesse_moteur <- function(fit, jack, param) {
  env <- new.env(parent = environment(run_engine))
  env$fit <- fit; env$jack <- jack; env$param <- param
  for (st in BLOC_JACK) eval(st, env)
  list(fit = env$fit, robustesse = env$robustesse)
}

# Table des tests d'un jeu (x, y) traitee comme par run_engine().
# Les lignes de lecture conjointe de #297 (engine_p_famille()) n'y sont pas
# reconstruites : boot n'a pas de stats_boot, et engine_p_famille() ne pose
# alors aucune ligne ; traiter() l'affirme (stop() sinon : un boot factice
# muni de stats_boot en poserait, hors perimetre, et fausserait T2).
# Limite : p_mc factice (0,5, sans bootstrap) et pas de p_min_mc ; le type et
# le prefixe "TEST INOPERANT" des lignes Monte-Carlo suivent donc la branche
# de la regle R1 qui lit p_min, non la branche Monte-Carlo (#125, #262).
traiter <- function(x, y, graine_ic) {
  fb <- usp_ajuster(x, y)
  param <- usp_parametre(fb, SIGMA_STD, BAREME)
  jack <- usp_jackknife(fb, SIGMA_STD, BAREME)
  rb <- robustesse_moteur(fb, jack, param)
  fb <- rb$fit
  rob <- rb$robustesse
  icb <- ic_bootstrap(fb, param, graine_ic, OPT_B_IC)
  fb$largeur_ic <- icb$largeur
  e_obs <- .usp_contexte_mc(fb$x, fb$y, fb$z, fb$pi)
  so <- .mc_evaluer(USP_CATALOGUE_MC, e_obs)
  # p_mc factice (lignes Monte-Carlo non lues). Motif d'indisponibilite
  # rendu par .mc_p_values() du moteur lui-meme, sur une matrice de
  # simulations vide et le contexte observe (#262, revue finale de R13) :
  # statistique observee non finie (MOTIF_MC_OBS_NON_FINIE, ou motif de la
  # condition non_definie du catalogue) et condition degenere du catalogue
  # (MOTIF_MC_CONDITION), comme dans usp_bootstrap() ; le motif
  # MOTIF_MC_AUCUNE_REPLIC, propre a la matrice vide, est ramene a NA (p_mc
  # factice). Une ligne a motif a p_mc et err_mc NA : add() exige alors ce
  # motif (stop() de #181).
  mc0 <- .mc_p_values(matrix(NA_real_, 0L, length(so), dimnames = list(NULL, names(so))),
                      so, USP_CATALOGUE_MC, e_obs)
  motif <- mc0$motif_mc
  motif[motif %in% MOTIF_MC_AUCUNE_REPLIC] <- NA_character_
  boot <- list(stats_obs = as.list(so), p_mc = ifelse(is.na(motif), 0.5, NA_real_),
               err_mc = ifelse(is.na(motif), 0.01, NA_real_), motif_mc = motif)
  tt <- usp_tests(fb, boot, ALPHA, theta_equiv = THETA_EQUIV, delta_equiv = NULL,
                  robustesse = rob, methode = METHODE)
  if (any(est_lecture_conjointe(tt)))
    stop("traiter() : la reconstruction a pose des lignes de lecture conjointe (fonction == \"",
         FONCTION_LECTURE_CONJOINTE, "\", #297), hors perimetre : boot ne doit pas porter de stats_boot (script a mettre a jour)")
  list(fit = fb, tests = tt, sigma_boot = icb$sigma_boot, regime = usp_regime(fb$delta, fb$x))
}

# Comptes d'une replication, ajoutes a cpt.
compter <- function(cpt, r) {
  ajoute <- function(cle, v) { cpt[cle] <<- (if (cle %in% names(cpt)) cpt[[cle]] else 0) + v }
  noms <- vapply(r$tests, `[[`, "", "test")
  ligne <- function(nm) { i <- match(nm, noms); if (is.na(i)) NULL else r$tests[[i]] }
  lu <- function(nm) { l <- ligne(nm); if (is.null(l) || !is.finite(l$estim)) NA_real_ else l$estim }
  repere <- function(cle, franchi) if (!is.na(franchi)) { ajoute(paste0("n|", cle), 1); ajoute(paste0("k|", cle), franchi) }
  for (nm in c(LIGNE_COOK, LIGNE_LEV, LIGNE_R2, LIGNE_PENTE, LIGNE_FISH))
    if (is.null(ligne(nm))) stop("ligne \"", nm, "\" absente de usp_tests() : script a mettre a jour")
  repere("cook", lu(LIGNE_COOK) > 4 / T_)
  # Leviers : pas un taux simule (deterministe a X fixes) ; on compte les
  # replications dont max h_t differe de celui du jeu observe (LEV_OBS).
  repere("lev_diff", !identical(lu(LIGNE_LEV), LEV_OBS))
  r2 <- ligne(LIGNE_R2)
  repere("r2", if (identical(r2$type, "diagnostic") && is.finite(r2$estim)) r2$estim < 0.5 else NA)
  # R4 retiree du moteur (D1-Fb) : regle reproduite ici, comme usp_tests()
  # l'appliquait avant (diagnostic si la puissance approchee unilaterale est
  # finie et inferieure au seuil ; diagnostic par R1 compte aussi).
  tp <- ligne(LIGNE_PENTE)$type
  pu_r4 <- usp_identifiabilite_pente(r$fit$x, r$fit$beta, r$fit$sigma, ALPHA,
                                     unilateral = .pitman_unilateral())$puissance
  repere("pente", if (tp %in% c("test", "diagnostic"))
    tp == "diagnostic" || (is.finite(pu_r4) && pu_r4 < SEUIL_PUISSANCE_PENTE_R4) else NA)
  j <- lu(LIGNE_JACK); repere("jack10", j > REPERE_INFLUENCE_SIGMA); repere("jack20", j > 0.20)
  w <- lu(LIGNE_IC); repere("ic50", w > 0.50); repere("ic80", w > 0.80)
  repere("bord", r$regime$delta_au_bord)
  repere("bord0", r$fit$delta <= TOL_DELTA_BORD)
  repere("bord1", r$fit$delta >= 1 - TOL_DELTA_BORD)
  # Lignes hors population (#423) : reconstruites, non comptees dans T2.
  for (l in r$tests) {
    if (l$test %in% LIGNES_HORS_POPULATION) next
    ajoute(paste0("nl|", l$test), 1)
    ajoute(paste0("type|", l$test, "|", l$type), 1)
    if (!is.null(l$detail) && startsWith(l$detail, "TEST INOPERANT")) ajoute(paste0("inop|", l$test), 1)
  }
  cpt
}

# --- Controle d'integrite sur le jeu observe -------------------------------------------
# run_engine() a B = --B-ic, graine --graine-ic, et traiter() a la meme graine
# doivent donner : le meme sigma_boot (identical) ; les memes lignes, types,
# statistiques et estimations (identical), res$tests etant prive des lignes
# LIGNES_HORS_PERIMETRE (#45), qui doivent y figurer chacune exactement une
# fois (sinon constante perimee : ECHEC), et des lignes de lecture conjointe
# (fonction == "engine_p_famille", #297, #402), controlees sur res$tests :
# diagnostic de verdict INFO sans p retenue, suffixe de la table (ordre
# garanti par usp_tests()), et au moins une ligne globale des que deux
# statistiques Monte-Carlo membres existent.
integrite <- character(0)
t0 <- Sys.time()
res <- run_engine(xt = X, yt = JEU$y, methode = METHODE, segment = SEGMENT, annexe = ANNEXE,
                  nature_donnees = NATURE, B = OPT_B_IC, alpha = ALPHA, theta_equiv = THETA_EQUIV,
                  seed = OPT_GRAINE_IC, date_reference = DATE_REFERENCE_TESTS)
obs <- traiter(X, JEU$y, OPT_GRAINE_IC)
if (!isTRUE(res$ok)) integrite <- c(integrite, "run_engine() sur le jeu observe : ok = FALSE")
if (!identical(obs$sigma_boot, res$bootstrap$sigma_boot))
  integrite <- c(integrite, "sigma_boot reconstruit different de res$bootstrap$sigma_boot")
champs <- c("test", "type", "stat", "estim")
noms_res <- vapply(res$tests, `[[`, "", "test")
n_hp <- vapply(LIGNES_HORS_PERIMETRE, function(nm) sum(noms_res == nm), numeric(1))
if (any(n_hp != 1))
  integrite <- c(integrite, paste("res$tests : ligne(s) hors perimetre (#45) absente(s) ou multiple(s) :",
                                  paste0("\"", LIGNES_HORS_PERIMETRE[n_hp != 1], "\"", collapse = ", ")))
lc_res <- est_lecture_conjointe(res$tests)
for (i in which(lc_res)) {
  l <- res$tests[[i]]
  if (!identical(l$type, "diagnostic") || !identical(l$verdict, "INFO") || !is.na(l$p_retenue))
    integrite <- c(integrite, sprintf("res$tests : ligne de lecture conjointe \"%s\" (%s) hors contrat : type %s, verdict %s, p_retenue %s (diagnostic INFO sans p retenue attendu)",
                                      l$test, l$famille, format(l$type), format(l$verdict), format(l$p_retenue)))
}
if (any(lc_res) && !identical(which(lc_res), seq.int(length(lc_res) - sum(lc_res) + 1L, length(lc_res))))
  integrite <- c(integrite, "res$tests : les lignes de lecture conjointe (engine_p_famille(), #297) ne forment pas un suffixe de la table")
# membres de la lecture conjointe : memes criteres qu'engine_p_famille() (type
# test, variante principale, sens "ne pas rejeter", statistique Monte-Carlo
# nommee, p Monte-Carlo finie) ; deux statistiques distinctes au moins =>
# une ligne globale.
n_membres_lc <- length(unique(unlist(lapply(res$tests, function(l)
  if (identical(l$type, "test") && identical(l$variante, "principale") && identical(l$sens, "ne pas rejeter") &&
      length(l$mc_nom) == 1L && !is.na(l$mc_nom) && length(l$p_mc) == 1L && is.finite(l$p_mc)) l$mc_nom))))
n_globales_lc <- sum(vapply(res$tests[lc_res], function(l) identical(l$famille, FAMILLE_LECTURE_CONJOINTE), logical(1)))
if (n_membres_lc >= 2L && n_globales_lc < 1L)
  integrite <- c(integrite, sprintf("res$tests : %d statistiques Monte-Carlo membres mais aucune ligne globale de lecture conjointe (engine_p_famille(), #297)",
                                    n_membres_lc))
# Lignes hors population (#423) : exactement une fois de chaque cote ; dans
# res$tests, verdict INFO sans p retenue (diagnostic par construction).
noms_obs <- vapply(obs$tests, `[[`, "", "test")
for (nm in LIGNES_HORS_POPULATION) {
  if (sum(noms_res == nm) != 1L || sum(noms_obs == nm) != 1L)
    integrite <- c(integrite, sprintf("ligne hors population (#423) \"%s\" absente ou multiple dans res$tests ou dans la reconstruction", nm))
  else {
    l <- res$tests[[match(nm, noms_res)]]
    if (!(l$type %in% c("diagnostic", "non applicable")) || !identical(l$verdict, "INFO") || !is.na(l$p_retenue))
      integrite <- c(integrite, sprintf("res$tests : ligne hors population (#423) \"%s\" hors contrat : type %s, verdict %s, p_retenue %s (diagnostic ou non applicable, INFO, sans p retenue attendu)",
                                        nm, format(l$type), format(l$verdict), format(l$p_retenue)))
  }
}
tests_res <- res$tests[!noms_res %in% c(LIGNES_HORS_PERIMETRE, LIGNES_HORS_POPULATION) & !lc_res]
tests_obs <- obs$tests[!noms_obs %in% LIGNES_HORS_POPULATION]
if (length(tests_obs) != length(tests_res) ||
    !identical(lapply(tests_obs, `[`, champs), lapply(tests_res, `[`, champs)))
  integrite <- c(integrite, "usp_tests() reconstruit : lignes, types, statistiques ou estimations differents de res$tests (hors LIGNES_HORS_PERIMETRE, LIGNES_HORS_POPULATION des deux cotes et lignes de lecture conjointe)")
# Ligne jackknife : detail (annees les plus influentes, annees non evaluables)
# identique a celui de run_engine() (#346) ; NULL des deux cotes si la ligne
# est absente.
detail_jack <- function(tt) { i <- match(LIGNE_JACK, vapply(tt, `[[`, "", "test")); if (is.na(i)) NULL else tt[[i]]$detail }
if (!identical(detail_jack(obs$tests), detail_jack(res$tests)))
  integrite <- c(integrite, "ligne jackknife : detail reconstruit different de celui de run_engine() (#346)")
t_controle <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
# Repere des leviers sur le jeu observe (ligne de run_engine()).
LEV_OBS <- local({
  i <- match(LIGNE_LEV, vapply(res$tests, `[[`, "", "test"))
  if (is.na(i)) NA_real_ else res$tests[[i]]$estim
})
if (!is.finite(LEV_OBS)) integrite <- c(integrite, "ligne des leviers absente ou non finie sur le jeu observe")

# --- Replications ----------------------------------------------------------------------
t0 <- Sys.time()
cpt <- numeric(0)
for (b in seq.int(DEBUT, FIN))
  cpt <- compter(cpt, traiter(X, YSIM[b, ], OPT_GRAINE_IC + b))
t_rep <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
if (("k|lev_diff" %in% names(cpt)) && cpt[["k|lev_diff"]] > 0)
  integrite <- c(integrite, sprintf("leviers : max h_t different de celui du jeu observe dans %.0f replication(s) (repere suppose deterministe a X fixes)",
                                    cpt[["k|lev_diff"]]))

# --- Sortie ------------------------------------------------------------------------------
PAR <- sprintf("jeu=%s;R=%d;graine=%.0f;graine_ic=%.0f;B_ic=%d;methode=%s;segment=%d;annexe=%s;nature=%s;alpha=%g",
               OPT_JEU, OPT_R, OPT_GRAINE, OPT_GRAINE_IC, OPT_B_IC, METHODE, SEGMENT, ANNEXE, NATURE, ALPHA)
# Contexte de T0 hors durees et hors bornes de la tranche : identique entre
# tranches, verifie par --combiner (lignes CONTEXTE).
CTX <- c(
  jeu = JEU$libelle,
  modele = sprintf("\u03b4\u0302 = %.6g ; \u03b3\u0302 = %.6g ; \u03b2\u0302 = %.6g ; \u03c3\u0302 = %.6g ; \u03c0\u0302 constant : %s",
                   FIT0$delta, FIT0$gamma, FIT0$beta, FIT0$sigma, usp_regime(FIT0$delta, X)$pi_constant),
  configuration = sprintf("m\u00e9thode %s, segment %d de l'annexe %s, donn\u00e9es %s, \u03b1 = %g, \u03c3 standard = %g, bar\u00e8me %s",
                          METHODE, SEGMENT, ANNEXE, NATURE, ALPHA, SIGMA_STD, BAREME),
  sigma_usp = sprintf("%.6g", res$parametre_final$sigma_usp),
  graines = sprintf("jeux simul\u00e9s %.0f ; IC de la r\u00e9plication b : %.0f + b", OPT_GRAINE, OPT_GRAINE_IC),
  B_ic = as.character(OPT_B_IC),
  generateur = paste(ENGINE_RNG_KIND, collapse = ", "),
  commit = commit_depot(),
  plateforme = plateforme_calcul(),
  empreintes = EMPREINTES,
  leviers = sprintf("max h_t = %.4f ; seuil 2k/T = %.4f : %s", LEV_OBS, 2 / T_,
                    if (!is.finite(LEV_OBS)) "NA" else if (LEV_OBS > 2 / T_) "franchi" else "non franchi"),
  hors_perimetre = paste0(paste0("\"", LIGNES_HORS_PERIMETRE, "\"", collapse = " ; "),
                          " : exclues du contr\u00f4le d'int\u00e9grit\u00e9 et de T2, aucun rep\u00e8re n'y porte ; ",
                          TXT_LECTURE_CONJOINTE, " : hors p\u00e9rim\u00e8tre (#297), exclues par fonction == \"",
                          FONCTION_LECTURE_CONJOINTE, "\", contr\u00f4l\u00e9es sur res$tests (diagnostic INFO sans p retenue, suffixe, ligne globale) et absentes de la reconstruction ; ",
                          paste0("\"", LIGNES_HORS_POPULATION, "\"", collapse = " ; "),
                          " : hors p\u00e9rim\u00e8tre (#423), reconstruite(s), exclue(s) de T2 et des deux c\u00f4t\u00e9s du contr\u00f4le d'int\u00e9grit\u00e9 (une fois de chaque c\u00f4t\u00e9, INFO sans p retenue dans res$tests). ",
                          TXT_HORS_POPULATION))
stopifnot(identical(names(CTX), names(LIBELLES_CONTEXTE)))
NV <- c(motifs_non_versionnable(CTX[["commit"]], EMPREINTES, "de l'ex\u00e9cution"), if (OPT_ESSAI) "essai (--essai)")
N_REP <- FIN - DEBUT + 1L
TXT_DUREE_COMPLETE <- txt_duree_complete(as.numeric(difftime(Sys.time(), t_debut, units = "secs")) - t_rep, t_rep / N_REP, N_REP)
L0 <- c("## Taux de franchissement des rep\u00e8res des diagnostics sous le mod\u00e8le ajust\u00e9 (issue #72)", "",
        sprintf("Param\u00e8tres : %s", PAR), "",
        "### T0 -- contexte", "",
        entete_md(c("Grandeur", "Valeur")),
        lignes_contexte(CTX),
        ligne_md("R\u00e9plications", sprintf("%d (trait\u00e9es : %d \u00e0 %d)", OPT_R, DEBUT, FIN)),
        ligne_md("Dur\u00e9e (s)", sprintf("contr\u00f4le %.1f ; r\u00e9plications %.1f ; total %.1f", t_controle, t_rep,
                                          as.numeric(difftime(Sys.time(), t_debut, units = "secs")))),
        if (OPT_ESSAI) ligne_md(LIB_DUREE_COMPLETE, TXT_DUREE_COMPLETE),
        ligne_md("Versionnable (--ecrire)", if (!is.na(OPT_TRANCHE)) "non : tranche (tableaux partiels)" else txt_versionnable(NV)),
        ligne_md("Contr\u00f4le d'int\u00e9grit\u00e9", if (length(integrite)) "\u00c9CHEC" else "OK"), "")
SORTIE <- c(L0,
            if (OPT_ESSAI) c(paste0("**Essai (--essai) : non versionnable.** ", LIB_DUREE_COMPLETE, " : ", TXT_DUREE_COMPLETE, "."), ""),
            if (!is.na(OPT_TRANCHE)) c("Tableaux PARTIELS (une tranche) : combiner les sorties des K tranches par --combiner.", ""),
            tableaux(cpt, FIN - DEBUT + 1L, CTX[["leviers"]]),
            if (length(integrite)) c("Contr\u00f4le d'int\u00e9grit\u00e9 : \u00c9CHEC", paste("-", integrite), ""))
ecrire_console(SORTIE)
if (!length(integrite) && is.na(OPT_TRANCHE)) ecrire_fichier(OPT_JEU, SORTIE, NV)
if (!is.na(OPT_TRANCHE))
  ecrire_console(c(paste0("PARAMETRES\t", PAR), sprintf("TRANCHE\t%d\t%d", DEBUT, FIN),
                   sprintf("CONTEXTE\t%s\t%s", names(CTX), CTX),
                   paste0("INTEGRITE\t", if (length(integrite)) "ECHEC" else "OK"),
                   sprintf("NCOMPTES\t%d", length(cpt)),
                   sprintf("COMPTE\t%s\t%.0f", names(cpt), cpt),
                   sprintf("FIN\t%d", length(cpt))))
quit(status = if (length(integrite)) 1L else 0L)
