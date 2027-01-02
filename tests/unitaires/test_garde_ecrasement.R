###############################################################################
#  tests/unitaires/test_garde_ecrasement.R  --  GARDE D'ECRASEMENT DES
#  TABLEAUX VERSIONNES (issue #173)
#
#  Teste garde_ecrasement(), ligne_remplacement() et inserer_t0() de
#  tests/outils_tests.R sur un depot git temporaire (git init dans
#  tempdir() : un fichier suivi, un non suivi, un absent), puis, sans calcul
#  long, les vingt-sept scripts de mesure hors CI qui ont --ecrire :
#  (a) fichier suivi sans --remplacer : refus, rien d'ecrit (aucun des
#      fichiers de l'execution), message qui nomme le fichier ;
#  (b) fichier non suivi ou absent : aucun refus ;
#  (c) --remplacer : fichier suivi rendu avec son md5 d'avant, cite par la
#      ligne de T0 ;
#  (d) --remplacer sans --ecrire : refus d'usage des vingt-sept scripts (avant
#      tout chargement du moteur) ;
#  git indisponible (commande introuvable) ou racine hors d'un depot, et
#  fichier existant : refus, meme avec --remplacer ; test statique : chacun
#  des vingt-sept scripts appelle la garde avant toute ecriture ; de meme chacun
#  des six scripts tests/tableau_*.R, qui ecrivent par --sortie (#772) ;
#  puissance_t8.R
#  --ecrire (hors --combiner) dans un depot git temporaire ou le tableau du
#  jour est suivi : refus des l'analyse des options, avant tout calcul
#  (constat m2 d'audit de #173).
#  Issue #205 : commit_depot() et motifs_non_versionnable() (definition
#  unique dans tests/outils_tests.R) sur un depot git temporaire ; test
#  statique : aucun script de mesure ne les redefinit, et chacun des vingt-six
#  scripts qui ont --ecrire (mesure_calendaire_t8.R excepte) evalue ses
#  gardes (arbre propre, ecrasement, dossier cible) avant le premier appel
#  couteux (calcul, ou lecture des tranches de --combiner) ; execution sur un depot git temporaire : refus
#  avant tout calcul des vingt-cinq scripts de CAS_A (vingt-huit cas : deux pour
#  mesure_b_dossier_t8.R, avec et sans --grubbs-interieur, deux pour
#  puissance_t8.R et pour puissance_mw_t8.R, avec et sans --familles ; tous sauf
#  mesure_precision_residus_mw.R, qui exige Rmpfr avant ses gardes, #258, et
#  mesure_calendaire_t8.R, hors de CAS_A pour sa forme, #355 (#365 : il ne
#  s'arrete plus avant ses gardes) ;
#  enumeration_spearman_ex_aequo.R compris, #259 ; mesure_b_dossier_t8.R
#  compris, #325 ; mesure_lb1_dw_t8.R compris, Q-D1-Fh-9 ;
#  puissance_mw_t8.R compris, #309 ; couverture_ic_sigma_t8.R compris,
#  #305 ; mesure_dw_rho_negatif_t8.R compris, #164 ;
#  mesure_correlation_cvm_ad_t8.R compris, #420)
#  si docs/tableaux/ manque ou si l'arbre
#  de travail est modifie, et de constats_puissance_t8.R si un tableau du
#  jour est suivi ; constats_puissance_t8.R --ecrire hors du depot, arbre
#  modifie : aucun refus (seul l'ecrit versionnable est garde).
#  mesure_calendaire_t8.R (#276, enregistre par #355) : quatorzieme script,
#  controle statiquement et par le refus d'usage (d) comme les autres ;
#  hors de CAS_A et de GARDES_ANTICIPEES (voir ces listes).
#  couverture_ic_sigma_t8.R (#305) : quinzieme script, dans les trois listes.
#  mesure_dw_rho_negatif_t8.R (#164) : seizieme script, dans les trois listes ;
#  comme mesure_lb1_dw_t8.R, sans option --remplacer (option inconnue) ;
#  COUTEUSES porte dw_puissance_ar1(), premier appel couteux de ce script
#  (la grille precede le tirage de engine_sous_graine()).
#  mesure_correlation_cvm_ad_t8.R (#420) : dix-septieme script, dans les
#  trois listes.
#  calibration_regime_p_exactes_t8.R (#661) : dix-huitieme script, dans les
#  trois listes ; sans option --remplacer (option inconnue).
#  calibration_regime_ordre_volumes_t8.R (#661) : dix-neuvieme script, dans
#  les trois listes ; sans option --remplacer (option inconnue) ; charge par
#  parse() les definitions de calibration_regime_p_exactes_t8.R.
#  niveau_bandes_regime_t8.R (#667) : vingtieme script, dans les trois
#  listes ; sans option --remplacer (option inconnue) ; charge
#  tests/outils_mesure_dw.R et tests/outils_mesure_enveloppes.R avant ses
#  gardes, que le depot git temporaire porte donc.
#  #711 (CV-46) : les sept scripts couverture_ic_sigma_mw_t8.R,
#  couverture_ic_sigma_mw_imbrique_t8.R, double_bootstrap_mw.R,
#  mesure_independance_tj_t8.R, msep_trapeze_mw.R, niveau_mw_trapeze_t8.R et
#  simulation_jm1_trapeze_t8.R, dans les trois listes (vingt et unieme au
#  vingt-septieme) ; double_bootstrap_mw.R et mesure_independance_tj_t8.R
#  sans option --remplacer. Completude de SCRIPTS_ECRIRE : ecarts_ecrire()
#  balaie tests/*.R (chaine "--ecrire" dans le code, commentaires exclus) et
#  compare a la liste dans les deux sens, hors EXEMPTES_ECRIRE ; cas
#  negatifs sur des scripts fictifs de tempdir(). GARDES_ANTICIPEES et CAS_A
#  sont compares de meme a SCRIPTS_ECRIRE (ecarts_liste(), exemptions
#  nommees). Ordre des gardes : quatre scripts preparent leur generateur
#  avant elles (AFFECTATIONS_ECARTEES, affectations nommees).
#  mesure_b_dossier_t8.R --grubbs-interieur --ecrire (#367) : second cas de
#  CAS_A pour ce script (l'option remplace le plan par defaut et ecrit un
#  autre tableau ; memes gardes, evaluees avant le bloc de l'option).
#  puissance_t8.R --familles --ecrire et puissance_mw_t8.R --familles
#  --ecrire (#379) : second cas de CAS_A pour chacun (gardes du mode, dans sa
#  section, avant la boucle des replications).
#  #421 (Q-78-4 (a)) : mesure_lb1_dw_t8.R et mesure_dw_rho_negatif_t8.R
#  chargent tests/outils_mesure_dw.R avant leurs gardes ; le depot git
#  temporaire des gardes anticipees le porte donc avec tests/outils_tests.R.
#  Les tests qui demandent git sont sautes, avec message, si git manque.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_garde_ecrasement.R")

# outils_tests.R est source dans un environnement dedie (comme
# test_comparateur.R) : le moteur qu'il charge n'atteint pas
# l'environnement global.
.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
outils_env <- new.env(parent = globalenv())
sys.source(file.path(.dossier, "..", "outils_tests.R"), envir = outils_env)
garde <- outils_env$garde_ecrasement
ligne_r <- outils_env$ligne_remplacement
inserer <- outils_env$inserer_t0
RACINE_DEPOT <- outils_env$RACINE

# Refus de la garde (quitter = FALSE) : message du refus, NULL si aucun refus.
refus <- function(...) tryCatch({ garde(..., quitter = FALSE); NULL },
                                garde_ecrasement_refus = function(e) conditionMessage(e))

## --- Mise en forme (sans git) ------------------------------------------------
t0 <- c("## Titre", "", "Paramètres : x", "", "### T0 -- contexte", "",
        "| Grandeur | Valeur |", "| --- | --- |", "| Commit | abc |", "| Empreintes | def |", "",
        "### T1 -- autre", "", "| a | b |", "| --- | --- |", "| 1 | 2 |", "")
rp <- data.frame(cible = "/d/x.md", chemin = "docs/tableaux/x.md", md5_avant = "0123abcd", stringsAsFactors = FALSE)
verifier("ligne_remplacement() : ligne de T0 qui cite le chemin et le md5 d'avant",
         identical(ligne_r(rp, "/d/x.md"),
                   "| Fichier remplac\u00e9 (--remplacer) | docs/tableaux/x.md, md5 d'avant 0123abcd |"))
# Ligne de T0 ecrite sous toute locale (LC_ALL=C compris) : le e accentue de
# "remplace" est une sequence \u00e9 (chaine marquee UTF-8), jamais un octet
# brut de outils_tests.R, qui reste entierement ASCII (revue finale de R8).
verifier("ligne_remplacement() : e accentue en \\u00e9, chaine marquee UTF-8",
         { l <- ligne_r(rp, "/d/x.md")
           identical(Encoding(l), "UTF-8") &&
             identical(charToRaw(enc2utf8(substr(l, 3, 18))), charToRaw("Fichier remplac\u00e9")) })
verifier("outils_tests.R : aucun octet non ASCII",
         { o <- readBin(file.path(.dossier, "..", "outils_tests.R"), "raw",
                        file.size(file.path(.dossier, "..", "outils_tests.R")))
           !any(as.integer(o) > 127L) })
verifier("ligne_remplacement() : aucune ligne pour une cible non remplacee, pour NULL et pour zero ligne",
         identical(ligne_r(rp, "/d/y.md"), character(0)) && identical(ligne_r(NULL, "/d/x.md"), character(0)) &&
           identical(ligne_r(rp[0, ], "/d/x.md"), character(0)))
verifier("inserer_t0() : ligne ajoutee a la fin du tableau de T0, avant la ligne vide, le reste inchange",
         { o <- inserer(t0, "| Fichier remplac\u00e9 (--remplacer) | z |")
           identical(o[11], "| Fichier remplac\u00e9 (--remplacer) | z |") && identical(o[-11], t0) })
verifier("inserer_t0() : aucun ajout, sortie identique",
         identical(inserer(t0, character(0)), t0))
verifier("inserer_t0() : erreur si la sortie n'a pas de titre ### T0",
         leve_erreur(inserer(t0[-5], "| a | b |")))

## --- Depot git temporaire ----------------------------------------------------
GIT_OK <- nzchar(Sys.which("git")) &&
  identical(suppressWarnings(system2("git", "--version", stdout = FALSE, stderr = FALSE)), 0L)
if (GIT_OK) {
  # racine qui contient un espace (constat M1 d'audit : arguments de
  # system2() non proteges)
  depot <- file.path(tempfile("garde_"), "depot avec espace")
  dir.create(file.path(depot, "docs", "tableaux"), recursive = TRUE)
  git <- function(...) suppressWarnings(system2("git", c("-C", shQuote(depot), ...), stdout = FALSE, stderr = FALSE))
  ecrire <- function(f, x) writeLines(x, file.path(depot, f))
  ecrire("docs/tableaux/suivi.md", "tableau publie")
  ecrire("docs/tableaux/suivi2.md", "second tableau publie")
  ecrire("docs/tableaux/supprime.md", "tableau publie puis supprime de l'arbre")
  ecrire("docs/tableaux/a b.md", "tableau publie, espace dans le nom")
  ecrire("docs/tableaux/x1.md", "tableau publie, cible d'un motif glob")
  init_ok <- identical(git("init", "-q"), 0L) &&
    identical(git("add", "docs/tableaux/suivi.md", "docs/tableaux/suivi2.md", "docs/tableaux/supprime.md",
                  shQuote("docs/tableaux/a b.md"), "docs/tableaux/x1.md"), 0L) &&
    identical(git("-c", "user.name=test", "-c", "user.email=test@example.invalid", "-c", "commit.gpgsign=false",
                  "commit", "-q", "-m", "init"), 0L)
  file.remove(file.path(depot, "docs/tableaux/supprime.md"))
  ecrire("docs/tableaux/non_suivi.md", "tableau local non versionne")
  f_suivi <- file.path(depot, "docs/tableaux/suivi.md")
  f_suivi2 <- file.path(depot, "docs/tableaux/suivi2.md")
  f_non <- file.path(depot, "docs/tableaux/non_suivi.md")
  f_abs <- file.path(depot, "docs/tableaux/absent.md")
  f_supp <- file.path(depot, "docs/tableaux/supprime.md")
  md5_suivi <- unname(tools::md5sum(f_suivi))
  verifier("Depot git temporaire (racine avec espace) : init, cinq fichiers suivis commites", init_ok)

  ## espaces et motifs glob (constat M1 d'audit)
  f_esp <- file.path(depot, "docs/tableaux/a b.md")
  verifier("(a) fichier suivi au nom avec espace, racine avec espace : refus sans --remplacer, qui le nomme",
           { m <- refus(f_esp, FALSE, depot); !is.null(m) && grepl("docs/tableaux/a b.md", m, fixed = TRUE) })
  verifier("(c) fichier suivi au nom avec espace, racine avec espace : remplace avec --remplacer, md5 d'avant",
           { r <- garde(f_esp, TRUE, depot, quitter = FALSE)
             nrow(r) == 1L && identical(r$chemin, "docs/tableaux/a b.md") &&
               identical(r$md5_avant, unname(tools::md5sum(f_esp))) })
  verifier("(b) chemin absent au nom de motif glob (x[0-9].md, x?.md) : non suivi, meme si un fichier suivi y repond",
           nrow(garde(file.path(depot, c("docs/tableaux/x[0-9].md", "docs/tableaux/x?.md")), FALSE, depot,
                      quitter = FALSE)) == 0L)

  ## (a) fichier suivi sans --remplacer
  verifier("(a) fichier suivi sans --remplacer : refus qui nomme le fichier",
           { m <- refus(f_suivi, FALSE, depot)
             !is.null(m) && grepl("docs/tableaux/suivi.md", m, fixed = TRUE) && grepl("--remplacer", m, fixed = TRUE) })
  verifier("(a) refus si UN des chemins de l'execution est suivi (absent et non suivi parmi eux), tous nommes",
           { m <- refus(c(f_abs, f_non, f_suivi, f_suivi2), FALSE, depot)
             !is.null(m) && grepl("suivi.md, docs/tableaux/suivi2.md", m, fixed = TRUE) &&
               !grepl("non_suivi.md", m, fixed = TRUE) })
  verifier("(a) fichier suivi supprime de l'arbre de travail : refus (il reste versionne)",
           !is.null(refus(f_supp, FALSE, depot)))
  verifier("(a) refus : fichier suivi inchange (la garde n'ecrit rien)",
           identical(unname(tools::md5sum(f_suivi)), md5_suivi))

  ## (b) fichier non suivi ou absent
  verifier("(b) fichier non suivi existant et fichier absent : aucun refus, aucun fichier remplace",
           { r <- garde(c(f_non, f_abs), FALSE, depot, quitter = FALSE)
             is.data.frame(r) && nrow(r) == 0L })
  verifier("(b) chemin relatif a une racine relative : meme statut",
           { ancien <- setwd(dirname(depot))
             tryCatch({
               m <- refus("depot avec espace/docs/tableaux/suivi.md", FALSE, "depot avec espace")
               r <- garde("depot avec espace/docs/tableaux/non_suivi.md", FALSE, "depot avec espace", quitter = FALSE)
               !is.null(m) && grepl("docs/tableaux/suivi.md", m, fixed = TRUE) && nrow(r) == 0L
             }, finally = setwd(ancien)) })
  verifier("(b) fichier existant hors de la racine : non suivi par ce depot, aucun refus",
           { ailleurs <- tempfile("hors_depot_", fileext = ".md"); writeLines("x", ailleurs)
             r <- garde(ailleurs, FALSE, depot, quitter = FALSE)
             nrow(r) == 0L })

  ## (c) --remplacer
  verifier("(c) --remplacer : fichier suivi rendu (chemin relatif, md5 d'avant), non suivi et absent non cites",
           { r <- garde(c(f_suivi, f_non, f_abs), TRUE, depot, quitter = FALSE)
             nrow(r) == 1L && identical(r$cible, f_suivi) && identical(r$chemin, "docs/tableaux/suivi.md") &&
               identical(r$md5_avant, md5_suivi) })
  verifier("(c) --remplacer : la ligne de T0 cite le fichier remplace et son md5 d'avant",
           { r <- garde(f_suivi, TRUE, depot, quitter = FALSE)
             identical(ligne_r(r, f_suivi),
                       sprintf("| Fichier remplac\u00e9 (--remplacer) | docs/tableaux/suivi.md, md5 d'avant %s |", md5_suivi)) })
  verifier("(c) --remplacer : fichier suivi supprime de l'arbre cite comme absent",
           { r <- garde(f_supp, TRUE, depot, quitter = FALSE)
             nrow(r) == 1L && is.na(r$md5_avant) && grepl("absent de l'arbre", ligne_r(r, f_supp), fixed = TRUE) })

  ## git indisponible, racine hors d'un depot
  verifier("git indisponible et fichier existant : refus, meme avec --remplacer",
           { m1 <- refus(f_non, FALSE, depot, git = "git-introuvable-173")
             m2 <- refus(f_suivi, TRUE, depot, git = "git-introuvable-173")
             !is.null(m1) && !is.null(m2) && grepl("ne peut etre verifie", m2, fixed = TRUE) })
  verifier("git indisponible et fichier absent : aucun refus",
           nrow(garde(f_abs, FALSE, depot, quitter = FALSE, git = "git-introuvable-173")) == 0L)
  verifier("racine hors d'un depot git et fichier existant : refus (suivi indetermine)",
           { r2 <- tempfile("sans_git_"); dir.create(r2); f2 <- file.path(r2, "t.md"); writeLines("x", f2)
             !is.null(refus(f2, FALSE, r2)) && !is.null(refus(f2, TRUE, r2)) })

  ## quitter = TRUE (chemin des scripts) : code 1, message, rien d'ecrit
  verifier("quitter = TRUE : code de sortie 1 et message qui nomme le fichier suivi (processus separe)",
           { s <- tempfile("garde_", fileext = ".R")
             writeLines(c(sprintf("setwd(%s)", deparse(normalizePath(RACINE_DEPOT))),
                          "source('tests/outils_tests.R')",
                          sprintf("garde_ecrasement(c(%s, %s), FALSE, %s)", deparse(f_abs), deparse(f_suivi), deparse(depot)),
                          "writeLines('x', file.path(tempdir(), 'ne-doit-pas-arriver'))",
                          "cat('APRES LA GARDE\\n')"), s)
             o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(s), stdout = TRUE, stderr = TRUE))
             identical(attr(o, "status"), 1L) && any(grepl("docs/tableaux/suivi.md", o, fixed = TRUE)) &&
               !any(grepl("APRES LA GARDE", o, fixed = TRUE)) && !file.exists(f_abs) &&
               identical(unname(tools::md5sum(f_suivi)), md5_suivi) })
} else {
  cat("  [saute] garde_ecrasement() sur depot git temporaire : git introuvable\n")
}

## --- Les vingt-sept scripts --------------------------------------------------
# grille_regime_t8.R (#229, etape 4) : --ecrire ecrit le tableau seul ; ses
# valeurs brutes vont hors du depot (--brut, obligatoire avec --ecrire).
# p_conditionnelle_regime_t8.R (#229, etapes 5 et 6) : --combiner --ecrire
# ecrit le tableau et ses valeurs brutes dans docs/tableaux/, et leur copie
# hors du depot (--brut, obligatoire avec --ecrire).
# calibration_mc_mw_t8.R (#206, etape 4) : --combiner --ecrire ecrit cinq
# fichiers dans docs/tableaux/ (tableaux, valeurs brutes, journaux), et la
# copie des valeurs brutes hors du depot (--brut et --journal obligatoires).
# mesure_precision_residus_mw.R (#233, enregistre par #258) : --ecrire ecrit
# le tableau et ses valeurs brutes dans docs/tableaux/.
# enumeration_spearman_ex_aequo.R (#259) : --ecrire ecrit le tableau seul
# dans docs/tableaux/.
# mesure_b_dossier_t8.R (#325) : --ecrire ecrit le tableau seul dans
# docs/tableaux/.
# mesure_lb1_dw_t8.R (Q-D1-Fh-9, #302, #303, #299) : --ecrire ecrit le tableau
# seul dans docs/tableaux/.
# puissance_mw_t8.R (#309) : --combiner --ecrire ecrit le tableau et ses
# valeurs brutes dans docs/tableaux/, et la copie des valeurs brutes hors du
# depot (--brut et --journal obligatoires).
# mesure_calendaire_t8.R (#276, enregistre par #355) : --ecrire ecrit le
# tableau et ses valeurs brutes dans docs/tableaux/ ; --travail DOSSIER
# (hors du depot) obligatoire.
# couverture_ic_sigma_t8.R (#305) : --ecrire ecrit le tableau, ses valeurs
# brutes et le JOURNAL de la mesure dans docs/tableaux/ ; --R obligatoire.
# mesure_dw_rho_negatif_t8.R (#164) : --ecrire --issue N ecrit le tableau seul
# dans docs/tableaux/.
# mesure_correlation_cvm_ad_t8.R (#420) : --ecrire ecrit le tableau seul dans
# docs/tableaux/.
# calibration_regime_p_exactes_t8.R (#661) : --ecrire ecrit le tableau et ses
# comptes (-comptes.tsv) dans docs/tableaux/ ; --brut FICHIER (hors du depot)
# obligatoire.
# calibration_regime_ordre_volumes_t8.R (#661) : --ecrire ecrit le tableau et
# ses comptes (-comptes.tsv) dans docs/tableaux/ ; --brut FICHIER (entree,
# hors du depot) obligatoire.
# niveau_bandes_regime_t8.R (#667) : --ecrire ecrit le tableau et ses comptes
# par graine (-brut.tsv) dans docs/tableaux/.
SCRIPTS_ECRIRE <- c("puissance_t8.R", "constats_puissance_t8.R", "calibration_mc_t8.R",
                    "taux_franchissement_reperes.R", "conservatisme_interieur_t8.R", "grille_regime_t8.R",
                    "p_conditionnelle_regime_t8.R", "calibration_mc_mw_t8.R", "mesure_precision_residus_mw.R",
                    "enumeration_spearman_ex_aequo.R", "mesure_b_dossier_t8.R", "mesure_lb1_dw_t8.R",
                    "puissance_mw_t8.R", "mesure_calendaire_t8.R", "couverture_ic_sigma_t8.R",
                    "mesure_dw_rho_negatif_t8.R", "mesure_correlation_cvm_ad_t8.R",
                    "calibration_regime_p_exactes_t8.R", "calibration_regime_ordre_volumes_t8.R",
                    "niveau_bandes_regime_t8.R",
                    # couverture_ic_sigma_mw_t8.R (#387), son pendant imbrique (#610),
                    # double_bootstrap_mw.R (#246), mesure_independance_tj_t8.R (#448,
                    # #470), msep_trapeze_mw.R et niveau_mw_trapeze_t8.R (#567),
                    # simulation_jm1_trapeze_t8.R (#612) : inscrits par #711
                    "couverture_ic_sigma_mw_t8.R", "couverture_ic_sigma_mw_imbrique_t8.R",
                    "double_bootstrap_mw.R", "mesure_independance_tj_t8.R", "msep_trapeze_mw.R",
                    "niveau_mw_trapeze_t8.R", "simulation_jm1_trapeze_t8.R")
.tests <- file.path(.dossier, "..")

## --- Completude de SCRIPTS_ECRIRE (#711) --------------------------------------
# Deux fichiers de tests/ lisent --ecrire sans etre des scripts de mesure (ils
# ecrivent les references, non un tableau de docs/tableaux/) : ni la garde
# d'ecrasement ni les listes de ce fichier ne les concernent.
EXEMPTES_ECRIRE <- c("patcher_reference.R", "regenerer_et_rendre_compte.R")

# Vrai si un noeud de l'arbre d'analyse (appels et constantes) verifie test().
# parse() ecarte les commentaires.
un_noeud <- function(x, test) {
  if (test(x)) return(TRUE)
  if (is.call(x) || is.expression(x) || is.pairlist(x)) {
    l <- as.list(x)
    for (i in seq_along(l))
      if (!identical(l[[i]], quote(expr = )) && un_noeud(l[[i]], test)) return(TRUE)
  }
  FALSE
}
# La chaine s, telle quelle, figure dans le code de f : une chaine qui la
# contient seulement (message "--ecrire refuse ...") ne compte pas.
lit_chaine <- function(f, s)
  un_noeud(parse(f, keep.source = FALSE, encoding = "UTF-8"), function(x) is.character(x) && identical(x, s))
# Balayage des *.R d'un dossier (sans sous-dossiers) compare a la liste des
# inscrits, dans les deux sens. vide : aucun script ne lit --ecrire (balayage
# fait au mauvais endroit, ou critere de lecture perime). Limite : une option
# lue sans la chaine "--ecrire" (nom reconstruit, expression reguliere) n'est
# pas vue.
ecarts_ecrire <- function(dossier, inscrits, exemptes) {
  f <- list.files(dossier, pattern = "\\.[Rr]$")
  lus <- f[vapply(file.path(dossier, f), lit_chaine, logical(1), s = "--ecrire")]
  list(vide = !length(lus),
       non_inscrits = setdiff(lus, c(inscrits, exemptes)),
       disparus = setdiff(inscrits, lus),
       exemptes_perimes = setdiff(exemptes, lus))
}
.ec <- ecarts_ecrire(.tests, SCRIPTS_ECRIRE, EXEMPTES_ECRIRE)
verifier("Completude : le balayage de tests/*.R trouve des scripts qui lisent --ecrire (non vide)", !.ec$vide)
verifier(sprintf("Completude : tout script de tests/ qui lit --ecrire est dans SCRIPTS_ECRIRE ou exempte (non inscrits : %s)",
                 paste(.ec$non_inscrits, collapse = ", ")), !length(.ec$non_inscrits))
verifier(sprintf("Completude : tout script de SCRIPTS_ECRIRE existe dans tests/ et lit --ecrire (absents : %s)",
                 paste(.ec$disparus, collapse = ", ")), !length(.ec$disparus))
verifier(sprintf("Completude : tout fichier exempte existe dans tests/ et lit --ecrire (perimes : %s)",
                 paste(.ec$exemptes_perimes, collapse = ", ")), !length(.ec$exemptes_perimes))
verifier("Completude : aucun doublon dans SCRIPTS_ECRIRE, aucun script a la fois inscrit et exempte",
         !anyDuplicated(SCRIPTS_ECRIRE) && !length(intersect(SCRIPTS_ECRIRE, EXEMPTES_ECRIRE)))
# Cas negatifs sur des scripts fictifs : inscrit, non inscrit, exempte, mention
# en commentaire et en message seulement, inscrit disparu, inscrit qui ne lit
# plus l'option, dossier sans aucun script.
local({
  d <- tempfile("completude_"); dir.create(d)
  s <- function(nom, lignes) writeLines(lignes, file.path(d, nom))
  s("inscrit.R", 'OPT <- "--ecrire" %in% commandArgs(trailingOnly = TRUE)')
  s("fictif.R", c("f <- function(args) {", '  if ("--ecrire" %in% args[, 1]) 1', "}"))
  s("exempte.R", 'x <- switch(a, "--ecrire" = , "-e" = 1); y <- "--ecrire"')
  s("commentaire.R", c('# "--ecrire" en commentaire seulement', 'message("--ecrire refuse")'))
  s("sans_option.R", "x <- 1")
  o <- ecarts_ecrire(d, c("inscrit.R", "disparu.R", "sans_option.R"), "exempte.R")
  verifier("ecarts_ecrire() : script fictif non inscrit detecte, et lui seul (commentaire et message ignores)",
           !o$vide && identical(o$non_inscrits, "fictif.R"))
  verifier("ecarts_ecrire() : script inscrit disparu, ou qui ne lit plus --ecrire, detecte",
           setequal(o$disparus, c("disparu.R", "sans_option.R")) && !length(o$exemptes_perimes))
  verifier("ecarts_ecrire() : exemption dont le fichier manque detectee",
           identical(ecarts_ecrire(d, "inscrit.R", "absent.R")$exemptes_perimes, "absent.R"))
  vide <- tempfile("completude_vide_"); dir.create(vide)
  verifier("ecarts_ecrire() : balayage vide signale (vide, et tous les inscrits absents)",
           { o0 <- ecarts_ecrire(vide, "inscrit.R", character(0))
             o0$vide && identical(o0$disparus, "inscrit.R") })
})

# GARDES_ANTICIPEES et CAS_A contre SCRIPTS_ECRIRE, dans les deux sens (#711) :
# un script inscrit dans SCRIPTS_ECRIRE ne manque a aucune des deux listes sans
# exemption nommee. exemptes_perimes : exemption d'un script non inscrit, ou
# qui figure dans la liste.
ecarts_liste <- function(inscrits, liste, exemptes)
  list(manquants = setdiff(inscrits, c(liste, exemptes)), en_trop = setdiff(liste, inscrits),
       exemptes_perimes = union(setdiff(exemptes, inscrits), intersect(exemptes, liste)),
       doublons = liste[duplicated(liste)])
verifier("ecarts_liste() : aucun ecart sur une liste complete a une exemption pres",
         !length(unlist(ecarts_liste(c("a.R", "b.R"), "a.R", "b.R"))))
verifier("ecarts_liste() : script manquant, script en trop, exemptions perimees et doublon detectes",
         identical(ecarts_liste(c("a.R", "b.R", "c.R"), c("a.R", "a.R", "z.R"), c("a.R", "y.R")),
                   list(manquants = c("b.R", "c.R"), en_trop = "z.R", exemptes_perimes = c("y.R", "a.R"), doublons = "a.R")))
verifier_liste <- function(nom, liste, exemptes) {
  e <- ecarts_liste(SCRIPTS_ECRIRE, liste, exemptes)
  verifier(sprintf("Completude : tout script de SCRIPTS_ECRIRE est dans %s ou exempte (manquants : %s)",
                   nom, paste(e$manquants, collapse = ", ")), !length(e$manquants))
  verifier(sprintf("Completude : %s sans script hors de SCRIPTS_ECRIRE, sans doublon ni exemption perimee (%s)",
                   nom, paste(unlist(e[-1]), collapse = ", ")), !length(unlist(e[-1])))
}

# Scripts sans option --remplacer (jamais de remplacement d'un tableau suivi) :
# --remplacer y est une option inconnue. SANS_DOC_REMPLACER : parmi eux, ceux
# dont l'en-tete n'en dit rien.
SANS_REMPLACER <- c("mesure_lb1_dw_t8.R", "mesure_dw_rho_negatif_t8.R", "calibration_regime_p_exactes_t8.R",
                    "calibration_regime_ordre_volumes_t8.R", "niveau_bandes_regime_t8.R",
                    "double_bootstrap_mw.R", "mesure_independance_tj_t8.R")
SANS_DOC_REMPLACER <- c("double_bootstrap_mw.R", "mesure_independance_tj_t8.R")
for (sc in SCRIPTS_ECRIRE) {
  L <- readLines(file.path(.tests, sc), encoding = "UTF-8")
  code <- sub("#.*$", "", L)
  i_garde <- grep("garde_ecrasement(", code, fixed = TRUE)
  # ouverture en ecriture : open = "wb", ou file(chemin, "wb")
  # (mesure_independance_tj_t8.R). msep_trapeze_mw.R ouvre dans ecrire_fichier(),
  # definie avant sa garde : ce sont les appels de cette fonction qui comptent
  i_ecrit <- if (sc == "msep_trapeze_mw.R") grep("ecrire_fichier(", code, fixed = TRUE) else
    grep("open = \"wb\"|\\bfile\\([^()]*, \"wb\"\\)", code)
  verifier(sprintf("%s : appelle garde_ecrasement(), avant toute ouverture de fichier en ecriture", sc),
           length(i_garde) >= 1L && length(i_ecrit) >= 1L && min(i_garde) < min(i_ecrit))
  # Boucle d'ecriture de plusieurs fichiers (constat m1 d'audit) : la garde
  # precede la boucle "for (" qui ouvre les fichiers en ecriture, et n'est
  # pas appelee dans cette boucle (tous les chemins controles avant d'en
  # ecrire un seul).
  if (sc %in% c("puissance_t8.R", "constats_puissance_t8.R"))
    verifier(sprintf("%s : garde appelee avant la boucle d'ecriture, jamais dans la boucle", sc),
             { i_for <- grep("^\\s*for \\(", code)
               all(vapply(i_ecrit, function(w) {
                 f <- max(c(0L, i_for[i_for < w]))
                 f > 0L && any(i_garde < f & i_garde > f - 15L) && !any(i_garde > f & i_garde < w)
               }, logical(1))) })
  if (sc %in% SANS_DOC_REMPLACER)
    verifier(sprintf("%s : aucune option --remplacer dans le code (en-tete sans mention de --remplacer)", sc),
             !lit_chaine(file.path(.tests, sc), "--remplacer"))
  else
    verifier(sprintf("%s : --remplacer documente dans l'usage de l'en-tete", sc),
             any(grepl("^#.*--remplacer", L)))
  # (d) refus d'usage, avant tout chargement du moteur (aucun calcul) ; les
  # scripts de SANS_REMPLACER refusent --remplacer comme option inconnue, de
  # meme avant tout chargement
  verifier(sprintf("(d) %s --remplacer sans --ecrire : refus d'usage (code 1, message)", sc),
           { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                           c(shQuote(file.path(.tests, sc)), "--remplacer"), stdout = TRUE, stderr = TRUE))
             identical(attr(o, "status"), 1L) &&
               any(grepl(if (sc %in% SANS_REMPLACER) "option inconnue : --remplacer" else "--remplacer : reserve a --ecrire",
                         o, fixed = TRUE)) })
}
# AFFECTATIONS_ECARTEES : quatre scripts preparent leur generateur avant la
# section des gardes de --ecrire. Le controle d'ordre ci-dessous n'y ecarte que
# ces affectations de premier niveau, nommees (GEN, AJ8 : ajustements du
# generateur ; U_V : triangles de controle tires ; SEED_DEFAUT, ENV_MOTEUR :
# formals(run_engine), environment(run_engine), qui n'appellent rien), et leur
# bloc if (MODE == "prevol"), ou --prevol --ecrire est refuse a l'analyse des
# options. COUTEUSES reste entiere.
AFFECTATIONS_ECARTEES <- list(
  couverture_ic_sigma_mw_t8.R = c("SEED_DEFAUT", "GEN"),
  couverture_ic_sigma_mw_imbrique_t8.R = c("SEED_DEFAUT", "GEN"),
  niveau_mw_trapeze_t8.R = c("SEED_DEFAUT", "AJ8"),
  simulation_jm1_trapeze_t8.R = c("ENV_MOTEUR", "AJ8", "U_V"))
for (sc in names(AFFECTATIONS_ECARTEES))
  verifier(sprintf("(d) %s --prevol --ecrire : refus d'usage (code 1, message), le bloc --prevol n'ecrit donc jamais", sc),
           { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                           c(shQuote(file.path(.tests, sc)), "--prevol", "--ecrire"), stdout = TRUE, stderr = TRUE))
             identical(attr(o, "status"), 1L) && any(grepl("REFUS : --prevol", o, fixed = TRUE)) &&
               !any(grepl("^## ", o)) })
# grille_regime_t8.R : --ecrire sans --brut, refus d'usage avant tout
# chargement du moteur (le T0 citerait des valeurs brutes non conservees ;
# constat M1 de l'audit de #229)
verifier("(d) grille_regime_t8.R --ecrire sans --brut : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "grille_regime_t8.R")), "--ecrire"), stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --brut FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })
# p_conditionnelle_regime_t8.R : meme refus d'usage, avant tout chargement
# du moteur
verifier("(d) p_conditionnelle_regime_t8.R --combiner --ecrire sans --brut : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "p_conditionnelle_regime_t8.R")), "--combiner", "tranche-absente.txt",
                                           "--partie", "regime", "--ecrire"), stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --brut FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })
# p_conditionnelle_regime_t8.R --combiner --ecrire sans --journal : refus
# d'usage (debit P4 et empreinte du JOURNAL cites en T0, controle (i3))
verifier("(d) p_conditionnelle_regime_t8.R --combiner --ecrire --brut sans --journal : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "p_conditionnelle_regime_t8.R")), "--combiner", "tranche-absente.txt",
                                           "--partie", "regime", "--ecrire", "--brut", shQuote(file.path(tempdir(), "p229-brut-absent.tsv"))),
                                         stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --journal FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })

# calibration_mc_mw_t8.R --combiner --ecrire sans --brut, puis sans --journal :
# refus d'usage avant tout chargement du moteur (#206)
verifier("(d) calibration_mc_mw_t8.R --combiner --ecrire sans --brut : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "calibration_mc_mw_t8.R")), "--combiner", "tranche-absente.txt",
                                           "--niveau", "L0", "--ecrire"), stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --brut FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })
verifier("(d) calibration_mc_mw_t8.R --combiner --ecrire --brut sans --journal : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "calibration_mc_mw_t8.R")), "--combiner", "tranche-absente.txt",
                                           "--niveau", "L0", "--ecrire", "--brut", shQuote(file.path(tempdir(), "mw206-brut-absent.tsv"))),
                                         stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --journal FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })

# puissance_mw_t8.R (#309) : --combiner --ecrire sans --brut, puis sans
# --journal : refus d'usage avant tout chargement du moteur
verifier("(d) puissance_mw_t8.R --combiner --ecrire sans --brut : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "puissance_mw_t8.R")), "--combiner", "tranche-absente.txt", "--ecrire"),
                                         stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --brut FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })
verifier("(d) puissance_mw_t8.R --combiner --ecrire --brut sans --journal : refus d'usage (code 1, message)",
         { o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c(shQuote(file.path(.tests, "puissance_mw_t8.R")), "--combiner", "tranche-absente.txt", "--ecrire",
                                           "--brut", shQuote(file.path(tempdir(), "mw309-brut-absent.tsv"))), stdout = TRUE, stderr = TRUE))
           identical(attr(o, "status"), 1L) && any(grepl("--ecrire : --journal FICHIER obligatoire", o, fixed = TRUE)) &&
             !any(grepl("^## ", o)) })

## --- puissance_t8.R : garde anticipee, avant tout calcul (constat m2) ----------
# Depot git temporaire (racine avec espace) qui porte le moteur, les outils,
# les donnees et le script ; les tableaux du jour (et du lendemain : passage
# de minuit pendant le test) y sont suivis. Le script est lance depuis cette
# racine (RACINE de outils_tests.R). Preuve qu'aucun calcul n'a commence :
# aucun titre "## Puissance" (imprime a la fin de chaque volet) dans la
# sortie, et duree mesuree.
if (GIT_OK) {
  dp <- file.path(tempfile("garde_m2_"), "depot avec espace")
  for (d in c("R", "tests/donnees", "docs/tableaux")) dir.create(file.path(dp, d), recursive = TRUE)
  # donnees_ln_interieur.csv : lu par tests/outils_tests.R depuis #240 ;
  # triangle_mw_trapeze.csv : depuis #567 (cas reserve2_trapeze).
  copies <- c("R/engine.R", "R/charger_moteur.R", "tests/outils_tests.R", "tests/puissance_t8.R",
              "tests/donnees/donnees_ln.csv", "tests/donnees/triangle_mw.csv",
              "tests/donnees/donnees_ln_interieur.csv", "tests/donnees/triangle_mw_trapeze.csv")
  file.copy(file.path(RACINE_DEPOT, copies), file.path(dp, copies))
  dates <- format(Sys.Date() + 0:1, "%Y%m%d")
  suivis <- c(sprintf("docs/tableaux/%s-issue116-exact-J1.md", dates),
              sprintf("docs/tableaux/%s-issue116-chaine-J2.md", dates))
  for (f in suivis) writeLines("tableau publie", file.path(dp, f))
  gp <- function(...) suppressWarnings(system2("git", c("-C", shQuote(dp), ...), stdout = FALSE, stderr = FALSE))
  init_p <- identical(gp("init", "-q"), 0L) && identical(gp("add", "-A"), 0L) &&
    identical(gp("-c", "user.name=test", "-c", "user.email=test@example.invalid", "-c", "commit.gpgsign=false",
                 "commit", "-q", "-m", "init"), 0L)
  verifier("puissance_t8.R, garde anticipee : depot git temporaire (racine avec espace), tableaux du jour suivis",
           init_p)
  md5_p <- tools::md5sum(file.path(dp, suivis))
  lancer_p <- function(args) {
    ancien <- setwd(dp)
    on.exit(setwd(ancien))
    t0 <- Sys.time()
    o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote("tests/puissance_t8.R"), args),
                                  stdout = TRUE, stderr = TRUE))
    list(o = o, duree = as.numeric(difftime(Sys.time(), t0, units = "secs")))
  }
  inchange <- function() identical(tools::md5sum(file.path(dp, suivis)), md5_p) &&
    setequal(list.files(file.path(dp, "docs/tableaux")), basename(suivis))
  for (cas in list(list(args = c("--ecrire", "--volet", "A", "--R", "20"), cible = "exact-J1", autre = "chaine-J"),
                   list(args = c("--ecrire", "--volet", "B", "--R-chaine", "1"), cible = "chaine-J2",
                        autre = "exact-J1"),
                   # --jeu J2 : chaine-J2 seul controle (chaine-J1 non suivi)
                   list(args = c("--ecrire", "--volet", "B", "--jeu", "J2", "--R-chaine", "1"), cible = "chaine-J2",
                        autre = "exact-J1"))) {
    r <- lancer_p(cas$args)
    cat(sprintf("  puissance_t8.R %s : code %s en %.1f s\n", paste(cas$args, collapse = " "),
                format(if (is.null(attr(r$o, "status"))) 0L else attr(r$o, "status")), r$duree))
    verifier(sprintf("puissance_t8.R %s, %s suivi : refus (code 1) qui le nomme, avant tout calcul (aucun titre de volet)",
                     paste(cas$args, collapse = " "), cas$cible),
             identical(attr(r$o, "status"), 1L) &&
               any(grepl(paste0("--ecrire refuse : fichier(s) suivi(s)"), r$o, fixed = TRUE)) &&
               any(grepl(paste0("-issue116-", cas$cible, ".md"), r$o, fixed = TRUE)) &&
               !any(grepl(paste0("-issue116-", cas$autre), r$o, fixed = TRUE)) &&
               !any(grepl("## Puissance", r$o, fixed = TRUE)))
    verifier(sprintf("puissance_t8.R %s : rien d'ecrit (tableaux suivis inchanges, aucun fichier cree)",
                     paste(cas$args, collapse = " ")), inchange())
  }
  # --jeu J1 : chaine-J2 (suivi) n'est pas une cible, aucun refus anticipe ;
  # l'execution va a son terme (B = B_MIN_USAGE = 99, R-chaine 1 : ~ 8 s)
  # et ecrit chaine-J1, non suivi. Un controle qui ignorerait --jeu
  # (chaine-J1 et chaine-J2 figes) refuserait ici avant tout calcul.
  r <- lancer_p(c("--ecrire", "--volet", "B", "--jeu", "J1", "--R-chaine", "1", "--B", "99"))
  cat(sprintf("  puissance_t8.R --ecrire --volet B --jeu J1 --R-chaine 1 --B 99 : code %s en %.1f s\n",
              format(if (is.null(attr(r$o, "status"))) 0L else attr(r$o, "status")), r$duree))
  nouveaux <- setdiff(list.files(file.path(dp, "docs/tableaux")), basename(suivis))
  verifier("puissance_t8.R --ecrire --volet B --jeu J1, chaine-J2 suivi : aucun refus (chaine-J2 hors cible), chaine-J1 ecrit",
           is.null(attr(r$o, "status")) && !any(grepl("--ecrire refuse", r$o, fixed = TRUE)) &&
             any(grepl("## Puissance", r$o, fixed = TRUE)) && length(nouveaux) == 1L &&
             grepl("-issue116-chaine-J1.md$", nouveaux) &&
             identical(tools::md5sum(file.path(dp, suivis)), md5_p))
} else {
  cat("  [saute] puissance_t8.R, garde anticipee : git introuvable\n")
}

## --- commit_depot() et motifs_non_versionnable() (issue #205) ----------------
# Definition unique dans tests/outils_tests.R ; depot git temporaire dont la
# racine contient un espace (les copies d'avant #205 rendaient "inconnu").
cdep <- outils_env$commit_depot
mnv <- outils_env$motifs_non_versionnable
SHA_FICTIF <- strrep("a", 40)
verifier("motifs_non_versionnable() : SHA nu et code du depot, aucun motif",
         identical(mnv(SHA_FICTIF, "tests/outils_tests.R charg\u00e9 (d\u00e9p\u00f4t) x"), character(0)))
verifier("motifs_non_versionnable() : commit non propre, un motif qui cite quoi et le commit",
         { m <- mnv(paste(SHA_FICTIF, "(arbre de travail modifi\u00e9)"), "(d\u00e9p\u00f4t)", "de l'ex\u00e9cution")
           length(m) == 1L && grepl("commit de l'ex\u00e9cution", m, fixed = TRUE) &&
             grepl("(arbre de travail modifi\u00e9)", m, fixed = TRUE) })
verifier("motifs_non_versionnable() : code hors du depot, un motif ; les deux ensemble, deux motifs",
         length(mnv(SHA_FICTIF, "script ex\u00e9cut\u00e9 (hors d\u00e9p\u00f4t) x")) == 1L &&
           length(mnv("inconnu", "script ex\u00e9cut\u00e9 (hors d\u00e9p\u00f4t) x", "de la combinaison")) == 2L)
verifier("commit_depot() : git indisponible, inconnu",
         identical(cdep("tests/s.R", racine = tempdir(), git = "git-introuvable-205"), "inconnu"))
if (GIT_OK) {
  dc <- file.path(tempfile("commit_"), "depot avec espace")
  dir.create(file.path(dc, "tests"), recursive = TRUE)
  writeLines("suivi", file.path(dc, "suivi.txt"))
  writeLines("x <- 1", file.path(dc, "tests", "s.R"))
  gc <- function(...) suppressWarnings(system2("git", c("-C", shQuote(dc), ...), stdout = TRUE, stderr = FALSE))
  invisible(gc("init", "-q")); invisible(gc("add", "suivi.txt", "tests/s.R"))
  invisible(gc("-c", "user.name=test", "-c", "user.email=test@example.invalid", "-c", "commit.gpgsign=false",
               "commit", "-q", "-m", "init"))
  sha <- gc("rev-parse", "HEAD")
  verifier("commit_depot() : depot temporaire (racine avec espace) initialise", grepl("^[0-9a-f]{40}$", sha))
  verifier("commit_depot() : arbre propre, script suivi ou non demande : SHA nu",
           identical(cdep("tests/s.R", racine = dc), sha) && identical(cdep(racine = dc), sha))
  writeLines("y <- 2", file.path(dc, "tests", "non_suivi.R"))
  verifier("commit_depot() : fichier non suivi ajoute, arbre toujours propre ; script non suivi mentionne",
           identical(cdep(racine = dc), sha) &&
             identical(cdep("tests/non_suivi.R", racine = dc), paste(sha, "(script non suivi)")))
  writeLines("modifie", file.path(dc, "suivi.txt"))
  verifier("commit_depot() : fichier suivi modifie, arbre de travail modifie (puis script non suivi)",
           identical(cdep(racine = dc), paste(sha, "(arbre de travail modifi\u00e9)")) &&
             identical(cdep("tests/non_suivi.R", racine = dc),
                       paste(sha, "(arbre de travail modifi\u00e9)", "(script non suivi)")))
  verifier("commit_depot() : racine hors d'un depot git, inconnu",
           { r3 <- tempfile("sans_git_"); dir.create(r3); identical(cdep("tests/s.R", racine = r3), "inconnu") })
} else {
  cat("  [saute] commit_depot() sur depot git temporaire : git introuvable\n")
}

## --- Gardes anticipees des scripts de mesure (issue #205) ---------------------
SCRIPTS_MESURE <- c(SCRIPTS_ECRIRE, "balayage_echelles.R")
# Definition unique : aucun script ne redefinit commit_depot(),
# motifs_non_versionnable() ni garde_ecrasement() (lecture par parse(),
# commentaires exclus ; #711 : une garde redefinie vide garderait ses appels).
noms_definis <- function(f) {
  ex <- parse(f, keep.source = FALSE, encoding = "UTF-8")
  unlist(lapply(ex, function(e) if (is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") && is.name(e[[2]]))
    as.character(e[[2]])))
}
# A toute profondeur : <-, =, <<- (-> et ->> compris) et assign("nom", ...).
affecte <- function(f, noms) un_noeud(parse(f, keep.source = FALSE, encoding = "UTF-8"), function(x)
  is.call(x) && length(x) >= 3L && is.name(x[[1]]) && as.character(x[[1]]) %in% c("<-", "=", "<<-", "assign") &&
    (is.character(x[[2]]) || (is.name(x[[2]]) && !identical(x[[1]], as.name("assign")))) &&
    as.character(x[[2]]) %in% noms)
GARDES_UNIQUES <- c("commit_depot", "motifs_non_versionnable", "garde_ecrasement")
for (sc in SCRIPTS_MESURE)
  verifier(sprintf("%s : ne redefinit ni commit_depot(), ni motifs_non_versionnable(), ni garde_ecrasement() (tests/outils_tests.R, #205, #711)", sc),
           !affecte(file.path(.tests, sc), GARDES_UNIQUES))
verifier("tests/outils_tests.R : commit_depot(), motifs_non_versionnable() et garde_ecrasement() definies une seule fois",
         { d <- noms_definis(file.path(.tests, "outils_tests.R"))
           all(vapply(GARDES_UNIQUES, function(n) sum(d == n) == 1L, logical(1))) })

## --- Scripts de tableau a --sortie (#772) -------------------------------------
# Les scripts tests/tableau_*.R ecrivent les tableaux vises par --sortie, sans
# --ecrire : hors de SCRIPTS_ECRIRE. Completude : tout fichier tableau_*.R de
# tests/ est dans SCRIPTS_SORTIE, et inversement. Controle statique de chacun :
# il lit --sortie, appelle garde_ecrasement() sur ce fichier (SORTIE ou
# OPT_SORTIE) avant la premiere ouverture en ecriture "wb", et ne redefinit
# pas la garde. Limites : une garde sous if (FALSE) passe ; une ecriture faite
# avant la garde sans ouverture "wb" (writeLines() sur le chemin) n'est pas vue.
SCRIPTS_SORTIE <- c("tableau_lecture_fichiers.R", "tableau_levee_mw04.R", "tableau_p_values_et_lois.R",
                    "tableau_parametres_entier64.R", "tableau_perequation_entiere.R", "tableau_refus_xiv1.R", "tableau_series_ts.R")
ecarts_tableaux <- function(dossier, inscrits) {
  f <- list.files(dossier, pattern = "^tableau_.*[.][Rr]$")
  list(vide = !length(f), non_inscrits = setdiff(f, inscrits), disparus = setdiff(inscrits, f))
}
# Motifs d'ecart d'un script de tableau ; character(0) : aucun. Les chaines
# sont videes avant de chercher l'appel : un message qui cite la garde ne
# compte pas.
ecarts_garde_sortie <- function(f) {
  code <- sub("#.*$", "", readLines(f, encoding = "UTF-8"))
  i_garde <- grep("garde_ecrasement[(](OPT_)?SORTIE\\b", gsub("\"[^\"]*\"", "\"\"", code))
  i_ecrit <- grep("open = \"wb\"|\\bfile\\([^()]*, \"wb\"\\)", code)
  c(if (!lit_chaine(f, "--sortie")) "--sortie non lu",
    if (!length(i_garde)) "aucun appel a garde_ecrasement() sur le fichier de --sortie",
    if (!length(i_ecrit)) "aucune ouverture en ecriture reperee",
    if (length(i_garde) && length(i_ecrit) && min(i_garde) >= min(i_ecrit)) "ouverture en ecriture avant la garde",
    if (affecte(f, GARDES_UNIQUES)) "garde redefinie")
}
.et <- ecarts_tableaux(.tests, SCRIPTS_SORTIE)
verifier(sprintf("Completude : tests/tableau_*.R non vide, tout script de tableau dans SCRIPTS_SORTIE (non inscrits : %s)",
                 paste(.et$non_inscrits, collapse = ", ")), !.et$vide && !length(.et$non_inscrits))
verifier(sprintf("Completude : tout script de SCRIPTS_SORTIE existe dans tests/, sans doublon (absents : %s)",
                 paste(.et$disparus, collapse = ", ")), !length(.et$disparus) && !anyDuplicated(SCRIPTS_SORTIE))
for (sc in SCRIPTS_SORTIE) {
  e <- ecarts_garde_sortie(file.path(.tests, sc))
  verifier(sprintf("%s : garde_ecrasement() sur le fichier de --sortie, avant toute ouverture en ecriture (%s)",
                   sc, paste(e, collapse = ", ")), !length(e))
  # Cas negatif sur le script reel : le meme, prive de son appel a la garde.
  verifier(sprintf("%s : prive de son appel a garde_ecrasement(), l'ecart est detecte", sc),
           { L <- readLines(file.path(.tests, sc), encoding = "UTF-8")
             M <- sub("OT$garde_ecrasement(", "identity(", L, fixed = TRUE)
             g <- tempfile("sans_garde_", fileext = ".R"); writeLines(M, g, useBytes = TRUE)
             sum(M != L) >= 1L &&
               identical(ecarts_garde_sortie(g), "aucun appel a garde_ecrasement() sur le fichier de --sortie") })
}
# Cas negatifs sur des scripts fictifs.
local({
  d <- tempfile("tableaux_"); dir.create(d)
  lire_s <- 'SORTIE <- if ("--sortie" %in% a) a[2] else NA'
  garde <- "invisible(OT$garde_ecrasement(SORTIE, FALSE, RACINE))"
  ecrit <- 'con <- file(SORTIE, open = "wb")'
  juger <- function(nom, ...) { writeLines(c(...), file.path(d, nom)); ecarts_garde_sortie(file.path(d, nom)) }
  SANS <- "aucun appel a garde_ecrasement() sur le fichier de --sortie"
  verifier("ecarts_garde_sortie() : script fictif conforme, aucun ecart",
           !length(juger("tableau_conforme.R", lire_s, garde, ecrit)))
  verifier("ecarts_garde_sortie() : garde absente, en commentaire, dans un message ou sur un autre fichier : detectee",
           identical(juger("tableau_sans.R", lire_s, ecrit), SANS) &&
             identical(juger("tableau_commentaire.R", lire_s, paste("#", garde), ecrit), SANS) &&
             identical(juger("tableau_message.R", lire_s, 'message("garde_ecrasement(SORTIE) omise")', ecrit), SANS) &&
             identical(juger("tableau_autre.R", lire_s, "OT$garde_ecrasement(AUTRE, FALSE, RACINE)", ecrit), SANS))
  verifier("ecarts_garde_sortie() : ouverture avant la garde, aucune ouverture reperee, --sortie non lu, garde redefinie : detectes",
           identical(juger("tableau_apres.R", lire_s, ecrit, garde), "ouverture en ecriture avant la garde") &&
             identical(juger("tableau_muet.R", lire_s, garde, "writeLines(x, SORTIE)"), "aucune ouverture en ecriture reperee") &&
             identical(juger("tableau_option.R", garde, ecrit), "--sortie non lu") &&
             identical(juger("tableau_redefinie.R", lire_s, "garde_ecrasement <- function(...) NULL", garde, ecrit),
                       "garde redefinie"))
  o <- ecarts_tableaux(d, c("tableau_conforme.R", "tableau_disparu.R"))
  verifier("ecarts_tableaux() : script de tableau non inscrit et script inscrit disparu detectes",
           !o$vide && "tableau_sans.R" %in% o$non_inscrits && !("tableau_conforme.R" %in% o$non_inscrits) &&
             identical(o$disparus, "tableau_disparu.R"))
})

# Ordre d'execution (lecture par getParseData()) : pour chaque appel de
# fonction (ou fonction passee en argument) hors des corps de function()
# (seuls executes a cet endroit), ligne
# de l'expression de premier niveau qui le porte. Une fonction du script est
# "garde" (ou "couteuse") si son corps appelle, directement ou par une autre
# fonction du script, une garde (ou une fonction couteuse). Premier appel
# couteux : premiere expression de premier niveau qui appelle une fonction
# couteuse (moteur : ajustement, bootstrap, simulation ; script : lois
# discretes) ou qui lit les tranches de --combiner (lire_comptes() ;
# lire_sortie() de conservatisme_interieur_t8.R) : les
# gardes anticipees precedent aussi le bloc --combiner, sans quoi une garde
# appelee la seule (bloc --combiner place avant le calcul) passerait pour
# anticipee en execution directe (mesure sur les scripts d'avant #205 :
# puissance_t8.R et taux_franchissement_reperes.R).
# mclapply : les appels faits dans une fonction anonyme passee en argument
# (parallel::mclapply(ids, function(k) mesure_precision(k))) sont classes
# "dans une fonction" et ne comptent pas ; l'appel de mclapply() au premier
# niveau marque donc le premier calcul de mesure_precision_residus_mw.R
# (#258 ; mesure : premier appel couteux inchange pour les huit autres
# scripts). enumerer_taille : enumeration de enumeration_spearman_ex_aequo.R
# (#259), appelee au premier niveau par lapply(TAILLES, enumerer_taille).
# dw_puissance_ar1 : premier appel couteux de mesure_dw_rho_negatif_t8.R
# (#164), la grille d'Imhof, qui precede son tirage (engine_sous_graine) ; les
# gardes y sont ainsi controlees avant tout calcul, non seulement avant le
# tirage. Mesure : premier appel couteux inchange pour mesure_lb1_dw_t8.R et
# puissance_t8.R, les deux autres scripts qui l'appellent.
# charger_cl (#711) : lecture de l'archive ChainLadder, premier calcul de
# premier niveau de msep_trapeze_mw.R (mw_ajuster() n'y est appelee que dans
# des fonctions anonymes).
# AFFECTATIONS_ECARTEES (voir plus haut, #711) : expressions de premier niveau
# ecartees pour quatre scripts.
# Limites du controle d'ordre et du controle textuel, pour tous les scripts :
# une garde placee sous if (FALSE) (ou appelee avec des cibles vides) passe
# pour evaluee ; une ecriture faite par une fonction intermediaire avant la
# garde n'est pas vue (seuls msep_trapeze_mw.R et ecrire_fichier() sont
# nommes).
COUTEUSES <- c("run_engine", "executer_cas", "usp_ajuster", "usp_bootstrap", "usp_simuler", "engine_sous_graine",
               "mw_ajuster", "mw_bootstrap", "sw_loi_nulle", "lois_discretes", "lire_comptes",
               "lire_sortie", "mclapply", "enumerer_taille", "dw_puissance_ar1", "charger_cl")
ordre_appels <- function(f) {
  # options(keep.parse.data = TRUE) : sys.source() (lanceur
  # tests/test_unitaires.R) la pose a FALSE ; parse() ne garde alors pas les
  # donnees d'analyse et getParseData() rend NULL (mesure)
  op <- options(keep.parse.data = TRUE)
  ex <- parse(f, keep.source = TRUE, encoding = "UTF-8")
  options(op)
  pd <- utils::getParseData(ex)
  if (is.null(pd)) stop("ordre_appels : donnees d'analyse introuvables pour ", f)
  rang_parent <- match(pd$parent, pd$id)              # NA au premier niveau
  dans_fonction <- pd$id %in% pd$parent[pd$token == "FUNCTION"]
  # expression de premier niveau de chaque ligne de pd, NA si un ancetre (ou
  # elle-meme) est une definition function()
  cour <- seq_len(nrow(pd)); dansf <- dans_fonction
  repeat {
    p <- rang_parent[cour]
    a <- !is.na(p)
    if (!any(a)) break
    cour[a] <- p[a]
    dansf[a] <- dansf[a] | dans_fonction[p[a]]
  }
  haut_tout <- ifelse(dansf, NA_integer_, pd$id[cour])
  # appels, et fonctions passees en argument (lapply(FICHIERS_COMB, lire_comptes))
  # (cible d'une affectation exclue : nom <- function... n'est pas un appel)
  # environnement hache : la recherche par nom dans une liste de cette taille
  # est lineaire
  enfants <- list2env(split(seq_len(nrow(pd)), pd$parent), hash = TRUE)
  cible <- logical(nrow(pd))
  for (k in which(pd$token == "SYMBOL")) {
    e1 <- pd$parent[k]
    r1 <- rang_parent[k]
    if (is.na(r1)) next
    fr <- enfants[[as.character(pd$parent[r1])]]
    if (any(pd$token[fr] %in% c("LEFT_ASSIGN", "EQ_ASSIGN")))
      cible[k] <- pd$id[fr[order(pd$line1[fr], pd$col1[fr])][1]] == e1
  }
  k_ap <- pd$token %in% c("SYMBOL_FUNCTION_CALL", "SYMBOL") & !cible
  ap <- pd[k_ap, c("id", "text")]
  haut <- haut_tout[k_ap]
  ligne <- stats::setNames(pd$line1, pd$id)
  # corps des fonctions de premier niveau "nom <- function" : noms appeles
  defs <- list()
  for (e in ex)
    if (is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") && is.name(e[[2]]) && is.call(e[[3]]) &&
        identical(e[[3]][[1]], as.name("function")))
      defs[[as.character(e[[2]])]] <- unique(c(defs[[as.character(e[[2]])]], all.names(e[[3]])))
  fermeture <- function(base) {
    s <- base
    repeat {
      n <- names(defs)[vapply(defs, function(d) any(d %in% s), logical(1))]
      if (all(n %in% s)) return(s)
      s <- union(s, n)
    }
  }
  # premiere ligne des expressions de premier niveau ecartees : affectations
  # nommees et bloc if (MODE == "prevol") des scripts d'AFFECTATIONS_ECARTEES
  noms <- AFFECTATIONS_ECARTEES[[basename(f), exact = TRUE]]
  ecartee <- vapply(ex, function(e) !is.null(noms) && is.call(e) &&
                      ((identical(e[[1]], as.name("<-")) && is.name(e[[2]]) && as.character(e[[2]]) %in% noms) ||
                         (identical(e[[1]], as.name("if")) && identical(e[[2]], quote(MODE == "prevol")))), logical(1))
  lignes_ecartees <- vapply(attr(ex, "srcref")[ecartee], function(r) r[1L], 1L)
  premiere <- function(base) {
    k <- !is.na(haut) & ap$text %in% fermeture(base)
    l <- ligne[as.character(haut[k])]
    l <- l[!l %in% lignes_ecartees]
    if (length(l)) min(l) else NA_integer_
  }
  list(premiere = premiere, haut = haut, ap = ap, ligne = ligne, ex = ex, pd = pd)
}
# mesure_calendaire_t8.R (#355) n'y figure pas, non plus que dans CAS_A, a
# cause de sa forme (lignes lues a l'enregistrement de #355) : motifs_non_versionnable()
# (l. 554) et garde_ecrasement() (l. 561) y suivent mw_ajuster(.tri) (l. 309,
# DGP sous H0), classe couteuse ici ; il ne controle pas l'existence de
# docs/tableaux/ avant son calcul. (A l'enregistrement de #355 il s'arretait
# en outre sur le moteur actuel, entree Calendrier du catalogue en queue "bas"
# depuis #276 ; reetabli par #365 : il atteint ses gardes de --ecrire. Numeros
# de ligne ci-dessus : ceux de l'enregistrement de #355.)
GARDES_ANTICIPEES <- list(
  puissance_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  constats_puissance_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  calibration_mc_t8.R = "motifs_non_versionnable",
  taux_franchissement_reperes.R = c("motifs_non_versionnable", "garde_ecrasement"),
  conservatisme_interieur_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  grille_regime_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  p_conditionnelle_regime_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  calibration_mc_mw_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_precision_residus_mw.R = c("motifs_non_versionnable", "garde_ecrasement"),
  enumeration_spearman_ex_aequo.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_b_dossier_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_lb1_dw_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  puissance_mw_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  couverture_ic_sigma_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_dw_rho_negatif_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_correlation_cvm_ad_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  calibration_regime_p_exactes_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  calibration_regime_ordre_volumes_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  niveau_bandes_regime_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  couverture_ic_sigma_mw_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  couverture_ic_sigma_mw_imbrique_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  double_bootstrap_mw.R = c("motifs_non_versionnable", "garde_ecrasement"),
  mesure_independance_tj_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  msep_trapeze_mw.R = c("motifs_non_versionnable", "garde_ecrasement"),
  niveau_mw_trapeze_t8.R = c("motifs_non_versionnable", "garde_ecrasement"),
  simulation_jm1_trapeze_t8.R = c("motifs_non_versionnable", "garde_ecrasement"))
for (sc in names(GARDES_ANTICIPEES)) {
  o <- ordre_appels(file.path(.tests, sc))
  l_cout <- o$premiere(COUTEUSES)
  for (g in GARDES_ANTICIPEES[[sc]]) {
    l_g <- o$premiere(g)
    verifier(sprintf("%s : %s() evaluee avant le premier appel couteux (l. %s < l. %s, #205)", sc, g,
                     format(l_g), format(l_cout)),
             !is.na(l_g) && !is.na(l_cout) && l_g < l_cout)
  }
  # dossier cible de --ecrire (docs/tableaux/) controle avant le premier appel
  # couteux : expression de premier niveau qui appelle dir.exists() sur
  # docs/tableaux ou dossier_sortie() (constats_puissance_t8.R : --ecrire
  # DOSSIER, controle des l'analyse des options), ou qui appelle une fonction
  # du script dont le corps contient un appel dir.exists() dont l'argument
  # contient "tableaux" (gardes_ecrire() de mesure_precision_residus_mw.R,
  # #258). Limite : un seul niveau de fonction (une fonction de premier
  # niveau appelee au premier niveau ; un controle delegue a une seconde
  # fonction n'est pas suivi).
  verifier(sprintf("%s : existence du dossier cible de --ecrire controlee avant le premier appel couteux (#205)", sc),
           { k <- !is.na(o$haut) & o$ap$text == "dir.exists"
             ids <- unique(o$haut[k])
             src <- readLines(file.path(.tests, sc), encoding = "UTF-8")
             txt <- vapply(ids, function(i) { r <- o$pd[o$pd$id == i, ]
                                              paste(src[r$line1:r$line2], collapse = " ") }, "")
             l_d <- o$ligne[as.character(ids[grepl("\"tableaux\"|dossier_sortie\\(\\)|OPT_ECRIRE", txt)])]
             # appels dir.exists(...) d'une expression, a toute profondeur
             appels_dir <- function(x) if (!is.call(x)) list() else
               c(if (identical(x[[1]], as.name("dir.exists"))) list(x), unlist(lapply(as.list(x)[-1], appels_dir),
                                                                             recursive = FALSE))
             f_dossier <- unlist(lapply(o$ex, function(e)
               if (is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") && is.name(e[[2]]) && is.call(e[[3]]) &&
                   identical(e[[3]][[1]], as.name("function")) &&
                   any(vapply(appels_dir(e[[3]]), function(a)
                     any(grepl("\"tableaux\"", deparse(as.list(a)[-1]), fixed = TRUE)), logical(1))))
                 as.character(e[[2]])))
             k_f <- !is.na(o$haut) & o$ap$text %in% f_dossier
             l_d <- c(l_d, o$ligne[as.character(unique(o$haut[k_f]))])
             length(l_d) && min(l_d) < l_cout })
}

# mesure_calendaire_t8.R : ses gardes suivent mw_ajuster(.tri), premier calcul.
verifier_liste("GARDES_ANTICIPEES", names(GARDES_ANTICIPEES), "mesure_calendaire_t8.R")
# Chaque affectation ecartee existe, une seule fois (pas d'exemption perimee).
for (sc in names(AFFECTATIONS_ECARTEES))
  verifier(sprintf("%s : affectations ecartees du controle d'ordre presentes une fois chacune (%s)", sc,
                   paste(AFFECTATIONS_ECARTEES[[sc]], collapse = ", ")),
           { d <- noms_definis(file.path(.tests, sc))
             all(vapply(AFFECTATIONS_ECARTEES[[sc]], function(n) sum(d == n) == 1L, logical(1))) })
# couverture_ic_sigma_mw_imbrique_t8.R (#711) : sa garde precede aussi le bloc
# des controles d'integrite, qui s'ouvre par INTEGRITE <- character(0), avant
# le premier appel que le controle d'ordre compte couteux.
local({
  o <- ordre_appels(file.path(.tests, "couverture_ic_sigma_mw_imbrique_t8.R"))
  i <- which(vapply(o$ex, function(e) identical(e, quote(INTEGRITE <- character(0))), logical(1)))
  l_i <- if (length(i) == 1L) attr(o$ex, "srcref")[[i]][1L] else NA_integer_
  l_g <- o$premiere("garde_ecrasement")
  verifier(sprintf("couverture_ic_sigma_mw_imbrique_t8.R : garde_ecrasement() evaluee avant INTEGRITE <- character(0) (l. %s < l. %s)",
                   format(l_g), format(l_i)), !is.na(l_g) && !is.na(l_i) && l_g < l_i)
})

## --- Gardes anticipees : execution sur un depot git temporaire (#205) ---------
# Depot temporaire (racine avec espace) qui porte le moteur, les outils, les
# donnees et les vingt-sept scripts, sans docs/tableaux/ ; les tableaux du jour
# (et du lendemain) de la partie tost de constats_puissance_t8.R sont suivis
# dans docs/autres/. Preuve qu'aucun calcul n'a commence : aucun titre de
# sortie ("## ") dans la sortie, et duree mesuree.
if (GIT_OK) {
  da <- file.path(tempfile("gardes_205_"), "depot avec espace")
  for (d in c("R", "tests/donnees", "docs/autres")) dir.create(file.path(da, d), recursive = TRUE)
  # tests/outils_mesure_dw.R : aides des deux scripts Durbin-Watson, qu'ils
  # chargent avant leurs gardes (#421, Q-78-4 (a)) ; tests/outils_mesure_
  # regime.R : de meme pour les deux scripts par regime de #229 (#662).
  copies_a <- c("R/engine.R", "R/charger_moteur.R", "tests/outils_tests.R", "tests/outils_mesure_dw.R",
                "tests/outils_mesure_regime.R", "tests/outils_mesure_enveloppes.R",
                file.path("tests", SCRIPTS_ECRIRE),
                "tests/donnees/donnees_ln.csv", "tests/donnees/triangle_mw.csv",
                "tests/donnees/donnees_ln_interieur.csv", "tests/donnees/triangle_mw_trapeze.csv")
  file.copy(file.path(RACINE_DEPOT, copies_a), file.path(da, copies_a))
  writeLines("suivi", file.path(da, "suivi.txt"))
  suivis_a <- sprintf("docs/autres/%s-issue215-tost.md", format(Sys.Date() + 0:1, "%Y%m%d"))
  for (f in suivis_a) writeLines("tableau publie", file.path(da, f))
  ga <- function(...) suppressWarnings(system2("git", c("-C", shQuote(da), ...), stdout = FALSE, stderr = FALSE))
  init_a <- identical(ga("init", "-q"), 0L) && identical(ga("add", "-A"), 0L) &&
    identical(ga("-c", "user.name=test", "-c", "user.email=test@example.invalid", "-c", "commit.gpgsign=false",
                 "commit", "-q", "-m", "init"), 0L)
  verifier("Gardes anticipees : depot git temporaire (racine avec espace), vingt-sept scripts commites", init_a)
  lancer_a <- function(sc, args) {
    ancien <- setwd(da)
    on.exit(setwd(ancien))
    t0 <- Sys.time()
    # delai : un script dont la garde ne refuse plus lancerait sa mesure ;
    # au-dela de 120 s (marge pour une CI lente), code 124 : l'assertion echoue
    o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(file.path("tests", sc)), args),
                                  stdout = TRUE, stderr = TRUE, timeout = 120))
    d <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    cat(sprintf("  %s %s : code %s en %.1f s\n", sc, paste(args, collapse = " "),
                format(if (is.null(attr(o, "status"))) 0L else attr(o, "status")), d))
    o
  }
  refus_avant_calcul <- function(o, motif)
    identical(attr(o, "status"), 1L) && any(grepl(motif, o, fixed = TRUE)) && !any(grepl("^## ", o))
  # mesure_precision_residus_mw.R n'a pas de cas d'execution : il s'arrete
  # sans Rmpfr (paquet hors CI) avant ses gardes de --ecrire (mesure, #258) ;
  # ses gardes ne sont controlees ici que statiquement.
  # Un nom par script (cle unique d'une liste nommee) ; la valeur est le
  # vecteur d'arguments du cas, ou une liste de tels vecteurs quand le script
  # a plusieurs cas (mesure_b_dossier_t8.R : plan par defaut et option
  # --grubbs-interieur de #367, qui ecrit un autre tableau ; puissance_t8.R
  # et puissance_mw_t8.R : mode --familles de #379, gardes propres a ses
  # fichiers, dans sa section). CAS_A_LISTE en deroule les cas, un element
  # list(sc, args) par execution.
  # --archive-cl de msep_trapeze_mw.R et de niveau_mw_trapeze_t8.R : seule son
  # existence est lue avant les gardes ; fichier vide, hors du depot
  archive_a <- tempfile("archive_factice_", fileext = ".tar.gz")
  invisible(file.create(archive_a))
  CAS_A <- list(puissance_t8.R = list(c("--ecrire", "--volet", "A", "--R", "20"), c("--familles", "--ecrire")),
                calibration_mc_t8.R = c("--combiner", "tranche-absente.txt", "--ecrire"),
                taux_franchissement_reperes.R = c("--ecrire", "--issue", "999", "--R", "1"),
                conservatisme_interieur_t8.R = c("--combiner", "tranche-absente.txt", "--ecrire"),
                constats_puissance_t8.R = c("--partie", "tost", "--ecrire", "docs/tableaux", "--R", "1"),
                grille_regime_t8.R = c("--ecrire", "--brut", shQuote(file.path(tempdir(), "grille-brut-absent.tsv"))),
                p_conditionnelle_regime_t8.R = c("--combiner", "tranche-absente.txt", "--partie", "regime", "--ecrire", "--brut",
                                                 shQuote(file.path(tempdir(), "p229-brut-absent.tsv")), "--journal", "journal-absent.md"),
                calibration_mc_mw_t8.R = c("--combiner", "tranche-absente.txt", "--niveau", "L0", "--ecrire", "--brut",
                                           shQuote(file.path(tempdir(), "mw206-brut-absent.tsv")), "--journal", "journal-absent.md"),
                enumeration_spearman_ex_aequo.R = "--ecrire",
                mesure_b_dossier_t8.R = list("--ecrire", c("--grubbs-interieur", "--ecrire")),
                mesure_lb1_dw_t8.R = "--ecrire",
                puissance_mw_t8.R = list(c("--combiner", "tranche-absente.txt", "--ecrire", "--brut",
                                           shQuote(file.path(tempdir(), "mw309-brut-absent.tsv")), "--journal", "journal-absent.md"),
                                         c("--familles", "--ecrire")),
                couverture_ic_sigma_t8.R = c("--R", "2", "--ecrire"),
                mesure_dw_rho_negatif_t8.R = c("--ecrire", "--issue", "164"),
                mesure_correlation_cvm_ad_t8.R = "--ecrire",
                calibration_regime_p_exactes_t8.R = c("--ecrire", "--brut",
                                                      shQuote(file.path(tempdir(), "regime661-brut-absent.tsv"))),
                calibration_regime_ordre_volumes_t8.R = c("--ecrire", "--brut",
                                                          shQuote(file.path(tempdir(), "ordre661-brut-absent.tsv"))),
                niveau_bandes_regime_t8.R = "--ecrire",
                couverture_ic_sigma_mw_t8.R = c("--niveau", "L0", "--ecrire"),
                couverture_ic_sigma_mw_imbrique_t8.R = c("--niveau", "M1", "--ecrire"),
                double_bootstrap_mw.R = "--ecrire",
                mesure_independance_tj_t8.R = "--ecrire",
                msep_trapeze_mw.R = c("--archive-cl", shQuote(archive_a), "--ecrire"),
                niveau_mw_trapeze_t8.R = c("--niveau", "L0", "--archive-cl", shQuote(archive_a), "--ecrire"),
                simulation_jm1_trapeze_t8.R = c("--niveau", "L-A", "--ecrire"))
  CAS_A_LISTE <- unlist(lapply(names(CAS_A), function(sc)
    lapply(if (is.list(CAS_A[[sc]])) CAS_A[[sc]] else list(CAS_A[[sc]]), function(a) list(sc = sc, args = a))),
    recursive = FALSE)
  # Exemptions de CAS_A (mesures executees, #711) :
  #  mesure_calendaire_t8.R : --ecrire sans docs/tableaux/ ne refuse pas, le calcul demarre ;
  #  mesure_precision_residus_mw.R : s'arrete sur Rmpfr (hors CI) avant ses gardes de --ecrire.
  verifier_liste("CAS_A", names(CAS_A), c("mesure_calendaire_t8.R", "mesure_precision_residus_mw.R"))
  # (1) arbre propre, docs/tableaux/ absent : refus avant tout calcul
  # (constats_puissance_t8.R : --ecrire DOSSIER, refus d'usage du dossier
  # inexistant)
  for (ca in CAS_A_LISTE)
    verifier(sprintf("%s %s, docs/tableaux/ absent : refus (code 1) avant tout calcul (#205)", ca$sc,
                     paste(ca$args, collapse = " ")),
             refus_avant_calcul(lancer_a(ca$sc, ca$args),
                                if (ca$sc == "constats_puissance_t8.R") "--ecrire : dossier inexistant"
                                else "dossier de sortie introuvable"))
  # (2) garde d'ecrasement anticipee de constats_puissance_t8.R
  md5_a <- tools::md5sum(file.path(da, suivis_a))
  o <- lancer_a("constats_puissance_t8.R", c("--partie", "tost", "--ecrire", "docs/autres", "--R", "1"))
  verifier("constats_puissance_t8.R --partie tost --ecrire, tableau du jour suivi : refus (code 1) avant tout calcul (#205)",
           refus_avant_calcul(o, "--ecrire refuse : fichier(s) suivi(s)") &&
             any(grepl("-issue215-tost.md", o, fixed = TRUE)) && !any(grepl("Dur\u00e9e totale", o, fixed = TRUE)) &&
             identical(tools::md5sum(file.path(da, suivis_a)), md5_a))
  # (3) arbre de travail modifie, docs/tableaux/ present : refus avant tout
  # calcul, qui cite le commit non propre ; rien d'ecrit
  dir.create(file.path(da, "docs", "tableaux"))
  writeLines("modifie", file.path(da, "suivi.txt"))
  # message du refus pour arbre modifie : propre a deux scripts
  motif_arbre <- function(sc) switch(sc, double_bootstrap_mw.R = "sortie refusee : commit de l",
                                     mesure_independance_tj_t8.R = "--ecrire refuse avant tout calcul (tableau versionne",
                                     "--ecrire refuse (tableau versionne")
  for (ca in CAS_A_LISTE)
    verifier(sprintf("%s %s, arbre de travail modifie : refus (code 1) avant tout calcul, rien d'ecrit (#205)", ca$sc,
                     paste(ca$args, collapse = " ")),
             { o <- lancer_a(ca$sc, ca$args)
               refus_avant_calcul(o, motif_arbre(ca$sc)) &&
                 any(grepl("arbre de travail modifi", o, fixed = TRUE)) &&
                 !length(list.files(file.path(da, "docs", "tableaux"))) })
  # (4) constats_puissance_t8.R --ecrire vers un dossier HORS du depot, arbre
  # de travail modifie : ecrit non versionnable, la garde de l'arbre propre
  # ne s'applique pas (calcul mene a terme, fichier ecrit ; partie normalite,
  # sans donnees, environ 8 s a R = 1)
  hors_a <- tempfile("hors_depot_")
  dir.create(hors_a)
  o <- lancer_a("constats_puissance_t8.R", c("--partie", "normalite", "--ecrire", shQuote(hors_a), "--R", "1"))
  verifier("constats_puissance_t8.R --partie normalite --ecrire DOSSIER hors du depot, arbre modifie : aucun refus, fichier ecrit (#205)",
           is.null(attr(o, "status")) && !any(grepl("--ecrire refuse", o, fixed = TRUE)) &&
             length(list.files(hors_a, pattern = "-issue118-normalite\\.md$")) == 1L)
} else {
  cat("  [saute] gardes anticipees sur depot git temporaire : git introuvable\n")
}

fin_fichier()
