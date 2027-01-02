###############################################################################
#  tests/unitaires/test_application.R  --  APPLICATION SHINY (correctif R5)
#
#  app.R : triangle par defaut (issue #108), grille des series non alignee
#  sur T (issue #134), journal de session (issue #136).
#  Proprietes verifiees :
#   - triangle_defaut(T) sans valeur manquante dans la partie observee pour
#     T = 1..40 (borne max du champ T) et accepte par mw_valider_triangle() ;
#     triangle inchange pour T <= 11 (valeurs de controle ci-dessous) ;
#   - avec shiny installe (la CI l'installe, comme plotly, #391) : la grille
#     des methodes lognormales garde ses n annees quand T change ; au clic,
#     run_engine() recoit les n annees, retient les T plus recentes et
#     restitue la ligne "profondeur" (metadata$n_fournies = n) dans le
#     bandeau de l'onglet Calibration et dans le journal de session, qui
#     reprend le libelle du moteur tel quel (primes et reserve no 1) ;
#   - apercu de validation (issue #183) : segment_recevable() sans
#     avertissement R, titre des refus, garde de la profondeur apres import
#     (profondeur_coherente(), profondeur_attendue_import(), n = 4 et 41
#     hors des bornes du champ T) et, avec shiny, sequence reactive de
#     l'apercu apres import (n different de T, n = T, n hors [5 ; 40]) ;
#   - vue Detail de l'onglet Tests (issue #178) : table_detail_groupe()
#     appelee avec replier = TRUE, regle CSS du repli presente et, avec
#     shiny, commentaire long replie et colonne Fonction dans le rendu de la
#     vue Detail, absents de la vue Synthese ;
#   - vue Detail (issue #584) : colonnes Verdict, Statistique, p retenue et
#     Nature (voir aussi test_rapport_html.R), regles d'impression partagees
#     (CSS_IMPRESSION_DETAIL) ; impression des graphiques plotly (#566, #576) :
#     regles et script lus dans CSS_IMPRESSION_GRAPHES et JS_IMPRESSION_GRAPHES
#     (display_helpers.R, #727) ; journal d'execution : version et md5 de
#     R/engine.R et du chargeur lus dans IDENTITE_CODE par texte_identite_code()
#     (lecture du code ; avec shiny, rendu du journal et colonnes de la vue) ;
#   - regle des verdicts (issue #498) : avec shiny, les quatre phrases
#     d'engine_regle_verdicts() au alpha du resultat ouvrent le tableau des
#     tests (Synthese et Detail), absentes du tableau des controles ; colonne
#     Sens ; bloc Etat : alpha du resultat et signal d'un alpha du panneau
#     different, sans recalcul ;
#   - resultat perime et noms des exports (issue #725) : avec shiny, chaque
#     argument transmis a run_engine() modifie est signale en tete des onglets
#     et au bloc Etat, leve au retour ; ni signal juste apres un calcul, ni
#     apres un refus, ni pendant la liaison de la grille, de la liste des
#     segments ou du champ T ; CSV nommes par methode, segment et horodatage,
#     contenu inchange ; app.R n'appelle run_engine() que par do.call() sur la
#     liste d'entrees_panneau() (lecture du code) ;
#   - dimension du triangle et reinitialisation (issue #155, decision
#     Q-R7-2 (A)) : profondeur_reinitialisation(), jeu_reinitialise(),
#     message_reinitialisation() hors Shiny ; aucun observateur du champ T
#     n'ecrit le triangle, "Reinitialiser" incremente version_grille,
#     l'import d'un triangle ne touche plus le champ T (lecture du code) ;
#     avec shiny : un triangle lu au demarrage (10 x 10, T = 8) garde sa
#     dimension, de meme apres l'import d'une serie et au changement de T ;
#     seule "Reinitialiser" la change ; grille redessinee par une seconde
#     reinitialisation sur des donnees deja par defaut (series et triangle)
#     et par un second import du meme fichier ;
#   - portee de PROFONDEUR_MAX, regle "T = donnees chargees" (issue #212,
#     decision du mainteneur du 14/10/2026) : refus_dimension_triangle() (a
#     deux dimensions depuis #567, motif "Triangle n_acc x n_dev") et
#     profondeur_apres_reinitialisation() hors Shiny ; avec shiny, import
#     d'un triangle 41 x 41 refuse avec motif (triangle courant garde),
#     charger_mw() refusant au demarrage un fichier de 41 annees,
#     triangle 40 x 40 accepte, reinitialisation des series ramenant le
#     champ T a 8 (T saisi 12 et 200), saisie T = 200 en reserve no 2
#     toujours plafonnee a 40 (non-regression de #194) ;
#   - objet non fonction rbind de l'environnement global (issue #199) : avec
#     shiny, table des controles (output$tab_controles) identique a celle
#     rendue sans lui ; rapport_html() : voir test_rapport_html.R ;
#   - notifications de refus (issue #226) : avec shiny, "Calcul refuse"
#     (scenario de l'issue, motif de plus de 700 caracteres) et "Calcul non
#     lance" (reserve no 2) notifient un texte fixe, le motif complet du
#     moteur etant dans le bandeau ;
#   - virgule decimale des nombres affiches (issue #236) : avec shiny, bloc
#     Etat, bloc du parametre retenu, journal, table de calibration, note
#     d'influence et notification du retrait d'une ligne ;
#   - granularite effective par ligne (issue #285) : la vue Detail passe
#     l'objet bootstrap a table_detail_groupe() ; avec shiny, colonne
#     "granularite MC" dans la vue Detail, absente de la vue Synthese ;
#   - limite de 40 annees des series (issue #286, option (a)) :
#     refus_dimension_series() et charger_ln() au demarrage (fichiers de 41
#     et 60 annees refuses, 40 charge) hors Shiny ; avec shiny, import de 60
#     annees refuse (series courantes et champ T gardes), import de 41 annees
#     refuse sans garde de l'apercu (#183 adapte), 40 annees acceptees ;
#   - plafond de six motifs leve (issue #287, option (a)) : aucun head() dans
#     le bandeau, l'apercu et le clic (lecture du code) ; avec shiny, sept
#     motifs dans le bandeau et l'apercu, notification "Calcul non lance"
#     des methodes lognormales au texte fixe ;
#   - option usp.graphiques_base (issue #295) : sortie_graphique() et
#     rendu_graphique() lisent .plotly_dispo() (lecture du code) ;
#     sortie_graphique() en base R sous l'option, plotly simule installe ;
#     avec shiny, rendu_graphique() en base R sous l'option ;
#   - personnalisation de l'onglet Tests et nouveau calcul (issue #380,
#     personnalisation gardee ligne par ligne) : cle_ligne_test(),
#     id_entree_test(), selection_reportee() et filtrer_selection() (#724,
#     refus d'une table vide ou d'une autre table) hors Shiny ; avec shiny,
#     scenarios S0 (aucune case touchee), S1 (Pitman decochee en premium puis
#     reserve no 2, retour en premium) et S2 (relance de meme methode), les
#     trois boutons de selection (Tout retirer, Tout conserver, Retablir la
#     selection par defaut) et la personnalisation gardee a travers un calcul
#     refuse ; une case par ligne sans choix de base et panneau non redessine
#     par une case (#724) ;
#   - bandeau des avertissements de validation d'apres calcul (issue #412,
#     Q-46-4 (a)) : avec shiny, vide avant calcul ; sur tri_deg (reserve no 2),
#     entierement replie (<details class='com'> sans open), resume "4
#     avertissements de validation du calcul", textes du moteur tels quels ;
#     resume au singulier pour un seul avertissement ;
#   - lecture CSV en texte (issue #483, partie application, et #490 sur ce
#     chemin) : lire_tableau() rend des cellules non converties, lignes
#     vides et en-tetes vides gardes, "NA" en chaine ; ligne vide intercalee,
#     "0x10" et cellule "NA" d'un triangle refuses par le moteur avec le meme
#     motif qu'en xlsx ; fichiers d'exemple de tests/donnees lus a
#     l'identique ; demarrage refuse sur une ligne vide intercalee ; avec
#     shiny, memes refus a l'import (CSV et xlsx), series courantes gardees,
#     import valide inchange.
#   - lecture sans nom de ligne, avertissements du moteur restitues (issue
#     #518) : CSV dont une ligne compte plus ou moins de champs que l'en-tete
#     refuse au motif d'engine_lire_csv() (#717), colonne en surnombre nommee
#     ignoree par nom, aucune lecture de tableau par R dans app.R ni dans
#     l'exemple du README, qui appellent engine_lire_csv() ;
#     avertissement des cellules sous la diagonale (#491) restitue au
#     demarrage (statut) et a l'import d'un triangle (statut, rendu,
#     notification warning), seul : champ avertissements_lecture du moteur,
#     jamais les avertissements calcules sans segment (credibilite, repere
#     I + 1 < 10), absents du statut ;
#   - exports des donnees relus au bit (issue #488) : export CSV par
#     engine_ecrire_csv() relu par lire_tableau() (grille, triangle a 17
#     chiffres) ; avec shiny, output$dl_donnees et output$dl_donnees_xlsx
#     (series et triangle) relus identical() a la saisie ;
#   - restitution unique des refus d'import et echec d'un export (issue
#     #556) : texte_refus_import(), NOTIFICATION_REFUS_IMPORT et
#     texte_echec_export() hors Shiny ; avec shiny, statut et notification
#     des refus illisible, de recevabilite (series, triangle), de dimension et
#     du lecteur, donnees courantes gardees ; echec d'un export (erreur
#     usp_refus_ecriture, erreur R ordinaire, erreur silencieuse de shiny) :
#     notification, journal, erreur relevee ;
#   - date de reference du calcul et declarations (issue #504, ADR 0019,
#     point 7) : ni 2027, ni 2020, ni np_standard dans app.R, ni Sys.Date(),
#     ni as.Date(), ni dateInput() ; la liste transmise a run_engine()
#     porte date_saisie() et declaration_saisie() (lecture du code) ;
#     avec shiny, champ de texte vide au demarrage, choix sans preselection,
#     transmission par les deux appels (primes, reserve no 1 et no 2,
#     declaration non affichee non transmise), bloc Etat lu dans
#     res$metadata, date non recevable et champ vide : refus du moteur
#     relaye sans erreur R ; motifs d'avant clic (commit (d2) de S3) : ceux
#     d'engine_valider_declarations() tels quels, dans l'apercu (champ vide
#     au demarrage, date mal formee ; aucun pour une date valide) et en tete
#     des deux refus "non lance" (series, triangle), sans erreur R pour une
#     methode, un segment ou une annexe hors du domaine du moteur. Tous les
#     scenarios qui cliquent "Relancer les calculs" pour un calcul abouti
#     saisissent la date (DATE_REFERENCE_TESTS).
#   - information de lecture des series (issue #569, decision Q-66-6 (a)) :
#     engine_lire_donnees_csv()$avertissements_lecture restitue tel quel sous
#     le statut au demarrage (charger_ln(), CSV et classeur : lignes
#     permutees, donnees valides ou hors controles de validite ; aucun pour
#     un fichier range ni pour un refus) et, avec shiny, a l'import (CSV et
#     xlsx, rendu sous le titre Avertissements, memes cas).
#   - statut d'import et de demarrage (issue #726) : la seule lecture du
#     fichier, sans verdict de validite ; avec shiny, aucun bandeau rouge
#     apres un import suivi de la declaration et du calcul, notification de
#     renvoi aux controles, apercu portant les motifs du moteur, statut
#     attache a la famille de donnees (series : primes et reserve no 1 ;
#     triangle : reserve no 2), refus de lecture compris ; fichier de
#     demarrage hors des controles.
#   - trapeze I > J (issue #567, etape 6 de S6, C4) : avec shiny, import du
#     8 x 6 du cas reserve2_trapeze (statut, notification d'import ordinaire,
#     avertissement de geometrie (t1) hors avertissements_lecture) ;
#     identifiants c_i_j de la grille pour les seules cellules observees ;
#     lire_triangle() identical() a l'import ; apercu avec (t1) une fois ;
#     recopie au changement de methode a la dimension 8 x 6 ; clic et calcul
#     abouti (sigma_USP du cas reserve2_trapeze) ; import d'un 41 x 8 refuse
#     par refus_dimension_triangle(), triangle courant garde ; apercu
#     validation_live au-dessus de la grille, sous les statuts (ordre des
#     sorties de l'interface) ; legende plotly du graphique des facteurs a
#     y = -0,55 pour les trois entrees du trapeze, -0,45 pour le carre.
#   - refus d'import apres un import accepte (issue #773) : avec shiny, motif
#     du refus puis avertissements de lecture des donnees conservees (series,
#     triangle), un seul motif apres deux refus, rien apres un import accepte
#     sans avertissement ou une reinitialisation, pas de repetition de
#     l'information de demarrage ; aide sur la virgule sous le champ sigma
#     standard.
#  La partie Shiny tourne dans un processus R distinct : app.R attache shiny
#  et recharge le moteur dans l'environnement global, ce qui ne doit pas
#  toucher les fichiers de tests suivants.
#
#  Coupe en deux fichiers (issue #561, etape 4 de S8), sans perte : le processus
#  Shiny de ce fichier ne rejoue plus que six des vingt-deux blocs
#  testServer (#212 garde, #236 base, #226, #380, #488 et #504, avec
#  l'en-tete et les assertions de depart) ; les seize autres (#155, #212,
#  #199, #240, #498, #236, #412, #483, #499, #497, #518, #556, #569, #567,
#  #636 et #637) sont dans
#  test_application_partie_2.R, qui lance son propre processus. Les assertions
#  hors processus restent ici. L'en-tete du processus et les aides (fichier,
#  grille, apercu, garde, base) sont recopiees dans le second fichier : a tenir
#  identiques.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_application.R")

.racine <- if (exists("RACINE", inherits = TRUE)) RACINE else
           if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."
.app <- file.path(.racine, "app.R")

## --- Triangle par defaut (issue #108) ----------------------------------------
# Seule la definition de triangle_defaut() est evaluee : charger app.R
# lancerait l'application.
.env <- new.env()
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      identical(.x[[2]], as.name("triangle_defaut"))) eval(.x, .env)
verifier("app.R definit triangle_defaut()", is.function(.env$triangle_defaut))

.na_observees <- vapply(1:40, function(T) {
  tri <- .env$triangle_defaut(T)
  sum(is.na(tri[outer(seq_len(T), seq_len(T), "+") <= T + 1]))
}, numeric(1))
verifier("triangle_defaut(T), T = 1..40 : aucune valeur manquante dans la partie observee (#108)",
         all(.na_observees == 0))
verifier("triangle_defaut(T), T = 12, 15, 40 : accepte par mw_valider_triangle() (#108)",
         all(vapply(c(12, 15, 40), function(T) mw_valider_triangle(.env$triangle_defaut(T))$ok,
                    logical(1))))
verifier("triangle_defaut(T), T = 12 : partie future vide (T(T-1)/2 = 66 cellules)",
         sum(is.na(.env$triangle_defaut(12))) == 66L)
# Valeurs de controle relevees sur triangle_defaut() de app.R avant #108
# (main 9bce774) : le prolongement du dernier facteur ne change pas le
# triangle pour T <= 11.
verifier("triangle_defaut(8), premiere ligne inchangee (valeurs avant #108)",
         isTRUE(all.equal(.env$triangle_defaut(8)[1, ],
                          c(300, 962.71, 1564.43, 2025.44, 2296.1, 2512.37, 2690.19, 2766.61),
                          tolerance = 1e-12)))
verifier("triangle_defaut(11), cellules (1, 11) et (2, 10) inchangees (valeurs avant #108)",
         isTRUE(all.equal(c(.env$triangle_defaut(11)[1, 11], .env$triangle_defaut(11)[2, 10]),
                          c(2701.01, 2756.95), tolerance = 1e-12)))

## --- Apercu de validation (issue #183) ----------------------------------------
# Fonctions de premier niveau d'app.R, evaluees seules comme triangle_defaut().
.noms_183 <- c("segment_recevable", "TITRE_APERCU_REFUS", "profondeur_coherente",
               "PROFONDEUR_MIN", "PROFONDEUR_MAX", "profondeur_attendue_import")
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% .noms_183) eval(.x, .env)
verifier("app.R definit segment_recevable(), TITRE_APERCU_REFUS, profondeur_coherente(), profondeur_attendue_import() et les bornes du champ T",
         is.function(.env$segment_recevable) && is.character(.env$TITRE_APERCU_REFUS) &&
           is.function(.env$profondeur_coherente) && is.function(.env$profondeur_attendue_import) &&
           identical(c(.env$PROFONDEUR_MIN, .env$PROFONDEUR_MAX), c(5L, 40L)))

# Constat 1 : aucun avertissement R, quelle que soit la valeur de
# input$segment (et de input$annexe).
.sans_avert <- function(expr) {
  w <- FALSE
  v <- withCallingHandlers(expr, warning = function(c) { w <<- TRUE; invokeRestart("muffleWarning") })
  list(valeur = v, avertissement = w)
}
.entrees <- list("abc", "1a", " 1", "", "99999999999", "1e3", "-1", "1.5", NA, NA_character_,
                 NA_integer_, NULL, character(0), c("1", "2"), list("1"), TRUE, 1.5, Inf, "Inf",
                 # Cles mal formees, hors catalogue ou d'une autre annexe (#723).
                 "1", 1, "II", "II-", "-3", "II3", "II-03", "II-3 ", "ii-3", "II-13", "XIV-3",
                 "NA-NA", c("II-1", "II-2"), list("II-1"))
.r <- lapply(.entrees, function(s) .sans_avert(.env$segment_recevable(s, "II")))
verifier("segment_recevable() : aucun avertissement R sur 33 valeurs inattendues de input$segment (#183, #723)",
         length(.r) == 33L && !any(vapply(.r, `[[`, logical(1), "avertissement")))
verifier("segment_recevable() : valeurs inattendues -> NULL (aucun segment transmis)",
         all(vapply(.r, function(x) is.null(x$valeur), logical(1))))
.r_annexe <- lapply(list(NA, NULL, "XX", c("II", "XIV"), list("II")),
                    function(a) .sans_avert(.env$segment_recevable("II-1", a)))
verifier("segment_recevable() : annexe inattendue -> NULL, sans avertissement",
         all(vapply(.r_annexe, function(x) is.null(x$valeur) && !x$avertissement, logical(1))))
# Valeurs atteignables par l'interface : choix de selectInput("segment"),
# SEGMENTS$cle de l'annexe courante (#723).
.ok_catalogue <- all(vapply(seq_len(nrow(SEGMENTS)), function(i)
  identical(.env$segment_recevable(paste0(SEGMENTS$annexe[i], "-", SEGMENTS$segment[i]), SEGMENTS$annexe[i]),
            list(segment = as.integer(SEGMENTS$segment[i]), annexe = SEGMENTS$annexe[i])) &&
    is.null(.env$segment_recevable(SEGMENTS$cle[i], setdiff(c("II", "XIV"), SEGMENTS$annexe[i]))),
  logical(1)))
verifier("segment_recevable() : chaque cle du catalogue rend son numero entier et son annexe dans son annexe, NULL dans l'autre (#723)",
         nrow(SEGMENTS) == 16L && !anyDuplicated(SEGMENTS$cle) && .ok_catalogue)
verifier("segment_recevable() : segment absent de l'annexe courante -> NULL (\"XIV-12\" en annexe XIV)",
         !12 %in% SEGMENTS$segment[SEGMENTS$annexe == "XIV"] &&
           is.null(.env$segment_recevable("XIV-12", "XIV")))

# Constat 2 : T refuse par le moteur, titre qui ne parle pas des donnees ;
# le texte de l'erreur reste celui du moteur.
.v_T <- engine_valider_serie_retenue(c(98.1, 101.3, 104.2, 102.25, 109.34, 114.64),
                                     c(71.05, 66.4, 68.97, 76.76, 83.49, 95.38), T = 8,
                                     methode = "premium", nature_donnees = "brutes")$validation
verifier("apercu, T = 8 sur 6 annees : refus du moteur sur la profondeur",
         !.v_T$ok && identical(.v_T$erreurs[1],
                               "Profondeur T = 8 superieure au nombre d'annees fournies (6)."))
verifier("apercu : titre des erreurs sans le mot \"donnees\" (#183)",
         !grepl("donn", .env$TITRE_APERCU_REFUS, ignore.case = TRUE))
.src_app <- readLines(.app, warn = FALSE)
verifier("app.R : l'apercu affiche TITRE_APERCU_REFUS, plus \"Donnees non exploitables\"",
         any(grepl("tags$b(TITRE_APERCU_REFUS)", .src_app, fixed = TRUE)) &&
           !any(grepl("Donnees non exploitables", .src_app, fixed = TRUE)))

# Constat 3 : apres un import de n annees, l'apercu n'est pas evalue avec un
# T incoherent avec la grille.
verifier("profondeur_coherente() : sans import en attente, toujours TRUE",
         isTRUE(.env$profondeur_coherente(8, NULL)) && isTRUE(.env$profondeur_coherente(NA, NULL)) &&
           isTRUE(.env$profondeur_coherente(NULL, NULL)))
verifier("profondeur_coherente() : import de 6 annees, ancien T = 8 -> FALSE ; T = 6 -> TRUE",
         identical(.env$profondeur_coherente(8, 6L), FALSE) &&
           identical(.env$profondeur_coherente(6, 6L), TRUE))
verifier("profondeur_coherente() : champ T vide ou NULL pendant l'import -> FALSE",
         identical(.env$profondeur_coherente(NA_real_, 10L), FALSE) &&
           identical(.env$profondeur_coherente(NULL, 10L), FALSE))
# Reprise (revue app-review) : la garde n'est posee que pour un n que le
# champ T peut prendre, sans quoi l'apercu pourrait rester fige.
verifier("app.R : le champ T lit ses bornes dans PROFONDEUR_MIN et PROFONDEUR_MAX",
         any(grepl("min = PROFONDEUR_MIN, max = PROFONDEUR_MAX", .src_app, fixed = TRUE)))
verifier("profondeur_attendue_import() : n = 5, 10, 40 (bornes comprises) -> n",
         identical(.env$profondeur_attendue_import(5L), 5L) &&
           identical(.env$profondeur_attendue_import(10L), 10L) &&
           identical(.env$profondeur_attendue_import(40), 40L))
verifier("profondeur_attendue_import() : n = 4 et n = 41 (hors bornes du champ T) -> NULL, garde non posee",
         is.null(.env$profondeur_attendue_import(4L)) && is.null(.env$profondeur_attendue_import(41L)))
verifier("profondeur_attendue_import() : n non entier, NA, NULL -> NULL",
         is.null(.env$profondeur_attendue_import(6.5)) &&
           is.null(.env$profondeur_attendue_import(NA_integer_)) &&
           is.null(.env$profondeur_attendue_import(NULL)))
verifier("profondeur_coherente() : n = 4 ou 41 sans garde -> l'apercu s'evalue (TRUE)",
         isTRUE(.env$profondeur_coherente(8, .env$profondeur_attendue_import(4L))) &&
           isTRUE(.env$profondeur_coherente(8, .env$profondeur_attendue_import(41L))))

## --- Vue Detail de l'onglet Tests (issue #178) -------------------------------
# Lecture de l'arbre syntaxique d'app.R, sans le charger : tout appel a
# table_detail_groupe() demande le repli du commentaire (le rapport fige, qui
# l'appelle sans repli, est dans R/display_helpers.R).
.appels <- function(e, nom) {
  if (is.call(e)) {
    ici <- if (identical(e[[1]], as.name(nom))) list(e) else list()
    c(ici, unlist(lapply(as.list(e)[-1], .appels, nom), recursive = FALSE))
  } else if (is.expression(e) || is.list(e)) unlist(lapply(e, .appels, nom), recursive = FALSE)
  else list()
}
.tdg <- .appels(parse(.app, keep.source = FALSE), "table_detail_groupe")
verifier("app.R : vue Detail, un appel a table_detail_groupe() avec replier = TRUE (#178)",
         length(.tdg) == 1L && isTRUE(.tdg[[1]]$replier))
# Bloc Etat et journal d'execution (issue #240, Q-A4-12 (B)) : la ligne
# "P-values Monte-Carlo" est mise en forme par texte_p_mc_regime()
# (display_helpers.R), appelee deux fois dans app.R : une fois dans le rendu
# de output$etat, une fois dans celui de output$tab_meta.
.rendu <- function(nom) Filter(function(e) identical(e[[2]], call("$", as.name("output"), as.name(nom))),
                               .appels(parse(.app, keep.source = FALSE), "<-"))
.etat <- .rendu("etat"); .meta <- .rendu("tab_meta")
verifier("app.R : texte_p_mc_regime() appelee deux fois, une dans output$etat, une dans output$tab_meta (#240)",
         length(.appels(parse(.app, keep.source = FALSE), "texte_p_mc_regime")) == 2L &&
           length(.etat) == 1L && length(.appels(.etat[[1]], "texte_p_mc_regime")) == 1L &&
           length(.meta) == 1L && length(.appels(.meta[[1]], "texte_p_mc_regime")) == 1L)
# Identite du code au journal d'execution (#584, ADR 0009 point 4) : le rendu
# de output$tab_meta restitue IDENTITE_CODE (releve une fois, au chargement du
# moteur) par texte_identite_code() ; il ne relit ni fichier ni md5.
.txt_meta <- paste(deparse(.meta[[1]]), collapse = "\n")
.id_meta <- .appels(.meta[[1]], "texte_identite_code")
verifier("app.R : journal d'execution, version et md5 de R/engine.R et du chargeur par texte_identite_code(IDENTITE_CODE), sans nouveau releve ni md5 (#584)",
         length(.meta) == 1L && length(.id_meta) == 1L && identical(.id_meta[[1]][[2]], as.name("IDENTITE_CODE")) &&
           length(.appels(.meta[[1]], "identite_code")) == 0L && !grepl("md5", .txt_meta, fixed = TRUE) &&
           length(.appels(parse(.app, keep.source = FALSE), "identite_code")) == 1L)
.src_app <- readLines(.app, encoding = "UTF-8")
verifier("app.R : regles d'impression de la vue Detail lues dans CSS_IMPRESSION_DETAIL (display_helpers.R), partagees avec le rapport fige, non recopiees (#584)",
         any(grepl('", CSS_IMPRESSION_GRAPHES, CSS_IMPRESSION_DETAIL)))),', .src_app, fixed = TRUE)) &&
           !any(grepl("th:nth-child", .src_app, fixed = TRUE)) &&
           !any(grepl("table-layout", .src_app, fixed = TRUE)))
verifier("app.R : regles CSS du commentaire replie (details.com) (#178)",
         any(grepl("details.com > summary", .src_app, fixed = TRUE)) &&
           any(grepl("details.com:not([open]) > summary::after", .src_app, fixed = TRUE)))
verifier("app.R : bandeau des avertissements, titre en gras et sans repere [...] de troncature (#412)",
         any(grepl(".avert details.com > summary { font-weight:700; }", .src_app, fixed = TRUE)) &&
           any(grepl(".avert details.com:not([open]) > summary::after { content:none; }", .src_app, fixed = TRUE)))

# Regles et script d'impression des graphiques : ecrits une seule fois dans
# display_helpers.R (CSS_IMPRESSION_GRAPHES, JS_IMPRESSION_GRAPHES, #727) ;
# app.R les emploie et ne les recopie pas.
.env727 <- new.env()
sys.source(file.path(.racine, "R", "display_helpers.R"), envir = .env727)
.src_impr <- unlist(lapply(mget(c("CSS_IMPRESSION_GRAPHES", "JS_IMPRESSION_GRAPHES"), envir = .env727,
                                ifnotfound = list("")),
                           function(x) strsplit(x, "\n", fixed = TRUE)[[1]]), use.names = FALSE)
verifier("app.R : impression des graphiques plotly lue dans CSS_IMPRESSION_GRAPHES et JS_IMPRESSION_GRAPHES, partagees avec le rapport fige, non recopiees (#727)",
         any(grepl('", CSS_IMPRESSION_GRAPHES, CSS_IMPRESSION_DETAIL)))),', .src_app, fixed = TRUE)) &&
           any(grepl("tags$head(tags$script(HTML(JS_IMPRESSION_GRAPHES)))", .src_app, fixed = TRUE)) &&
           !any(grepl("addEventListener('beforeprint'", .src_app, fixed = TRUE)) &&
           !any(grepl(".js-plotly-plot[data-impr", .src_app, fixed = TRUE)) &&
           !any(grepl(".impr-gl", .src_app, fixed = TRUE)))
verifier("app.R : pres de la case \"Graphiques interactifs\", avertissement d'impression (#727)",
         any(grepl('helpText(paste("Pour un PDF : laisser les graphiques interactifs', .src_app, fixed = TRUE)) &&
           any(grepl("decocher la case (la version figee s'imprime sans script).", .src_app, fixed = TRUE)))
verifier("Impression des graphiques plotly (script beforeprint / afterprint, data-impression, regles @media print) et titre de carte jamais isole (#566)",
         any(grepl("addEventListener('beforeprint'", .src_impr, fixed = TRUE)) &&
           any(grepl("addEventListener('afterprint'", .src_impr, fixed = TRUE)) &&
           any(grepl("setAttribute('data-impression'", .src_impr, fixed = TRUE)) &&
           any(grepl(".js-plotly-plot[data-impression] .svg-container", .src_impr, fixed = TRUE)) &&
           any(grepl(".js-plotly-plot[data-impression] svg.main-svg", .src_impr, fixed = TRUE)) &&
           any(grepl(".bloc > h4 { break-after:avoid; }", .src_app, fixed = TRUE)) &&
           any(grepl(".bloc > h4 + .row { break-inside:avoid; }", .src_app, fixed = TRUE)) &&
           any(grepl("/px$/.test(c.style.width)", .src_impr, fixed = TRUE)))
verifier("Impression du graphique WebGL (surface 3D) par une image prise a l'avance (Plotly.toImage) ou une mention, jamais un cadre vide (#576)",
         any(grepl("Plotly.toImage(g,", .src_impr, fixed = TRUE)) &&
           any(grepl("function remplacerGL(g)", .src_impr, fixed = TRUE)) &&
           any(grepl("setAttribute('data-impr-gl', '1')", .src_impr, fixed = TRUE)) &&
           any(grepl("removeAttribute('data-impr-gl')", .src_impr, fixed = TRUE)) &&
           any(grepl("b.className += ' impr-gl-mention'", .src_impr, fixed = TRUE)) &&
           any(grepl(".impr-gl { display:none; }", .src_impr, fixed = TRUE)) &&
           any(grepl(".js-plotly-plot[data-impr-gl] > :not(.impr-gl) { display:none !important; }",
                     .src_impr, fixed = TRUE)))
# Geste termine hors du canevas : gl3d ne reporte pas la camera dans le layout
# et n'emet pas de plotly_relayout ; la camera vivante est reportee par un
# relayout garde, avec repli sur planifier(g) (#576).
verifier("Fin de geste d'un graphique WebGL, camera vivante reportee dans le layout par un relayout garde, repli planifier(g) (#576)",
         any(grepl("function cameraVivante(g)", .src_impr, fixed = TRUE)) &&
           any(grepl("typeof s.getCamera === 'function'", .src_impr, fixed = TRUE)) &&
           any(grepl("function memeCamera(a, b)", .src_impr, fixed = TRUE)) &&
           any(grepl("<= 1e-9", .src_impr, fixed = TRUE)) &&
           any(grepl("window.Plotly.relayout(g, { 'scene.camera': c })", .src_impr, fixed = TRUE)) &&
           any(grepl("function finGesteGL(g)", .src_impr, fixed = TRUE)) &&
           any(grepl("g.__impr.geste = false; finGesteGL(g);", .src_impr, fixed = TRUE)))

## --- Dimension du triangle et reinitialisation (issue #155) --------------------
# Fonctions de premier niveau d'app.R, evaluees seules comme triangle_defaut().
.noms_155 <- c("DONNEES_DEFAUT", "profondeur_reinitialisation", "jeu_reinitialise",
               "message_reinitialisation", "refus_dimension_triangle", "refus_dimension",
               "profondeur_apres_reinitialisation")
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% .noms_155) eval(.x, .env)
verifier("app.R definit profondeur_reinitialisation(), jeu_reinitialise(), message_reinitialisation() (#155)",
         is.function(.env$profondeur_reinitialisation) && is.function(.env$jeu_reinitialise) &&
           is.function(.env$message_reinitialisation) && is.data.frame(.env$DONNEES_DEFAUT))
# Assertion modifiee par #194, qui revient sur #108 (decision du mainteneur
# Q-R10-1 (A), 06/10/2026) : #108 ne posait aucune borne superieure et
# retenait T = 41 tel quel ; la reinitialisation plafonne desormais T a
# PROFONDEUR_MAX (40), borne du champ T, pour ne pas figer l'application
# sur le rendu d'une grille de 100 x 100 ou plus (12,6 s a T = 100, 91,5 s
# a T = 200, mesures de l'issue). T = 41 sort donc de cette assertion et
# passe dans celle du plafonnement, juste apres.
.pr <- lapply(list(5, 10, 12, 40), .env$profondeur_reinitialisation)
verifier("profondeur_reinitialisation() : T = 5, 10, 12, 40 retenus tels quels, sans motif ni plafonnement (#108, #194)",
         identical(vapply(.pr, function(r) as.numeric(r$T), numeric(1)), c(5, 10, 12, 40)) &&
           all(lengths(lapply(.pr, `[[`, "erreurs")) == 0L) &&
           all(lengths(lapply(.pr, `[[`, "plafonnement")) == 0L))
.pr <- lapply(list(41, 200, 1e6), .env$profondeur_reinitialisation)
verifier("profondeur_reinitialisation() : T = 41, 200, 1e6 plafonnes a PROFONDEUR_MAX = 40, sans motif d'erreur (#194, Q-R10-1 (A))",
         all(vapply(.pr, function(r) identical(r$T, 40L) && length(r$erreurs) == 0L &&
                      length(r$plafonnement) == 1L, logical(1))))
verifier("profondeur_reinitialisation() : le message de plafonnement nomme la valeur saisie et la valeur retenue (#194)",
         identical(.env$profondeur_reinitialisation(200)$plafonnement,
                   "Profondeur T = 200 au-dela du maximum de 40 : T = 40 retenu.") &&
           identical(.env$profondeur_reinitialisation(41)$plafonnement,
                     "Profondeur T = 41 au-dela du maximum de 40 : T = 40 retenu."))
verifier("profondeur_reinitialisation() : saisies irrecevables (#100) sans plafonnement",
         all(vapply(list(NULL, NA_real_, 12.5, 0, -3, Inf), function(t)
           length(.env$profondeur_reinitialisation(t)$plafonnement) == 0L, logical(1))))
verifier("message_reinitialisation() : triangle plafonne nomme 40 x 40 (#194)",
         identical(.env$message_reinitialisation(TRUE, .env$profondeur_reinitialisation(200)$T),
                   "Donnees reinitialisees : triangle par defaut 40 x 40."))
.pr <- lapply(list(NULL, NA_real_, 12.5, 0, -3, Inf), .env$profondeur_reinitialisation)
verifier("profondeur_reinitialisation() : champ vide, NA, 12.5, 0, -3, Inf -> T = 8 du jeu par defaut, avec motif (#100)",
         all(vapply(.pr, function(r) identical(r$T, 8L) && length(r$erreurs) == 1L &&
                      nzchar(r$erreurs), logical(1))))
verifier("profondeur_reinitialisation() : motif du champ vide, motif du moteur pour T = 0",
         identical(.env$profondeur_reinitialisation(NULL)$erreurs, "Profondeur T : champ vide.") &&
           identical(.env$profondeur_reinitialisation(0)$erreurs,
                     engine_valider_profondeur(0, n = Inf, T_min = 1)))
verifier("jeu_reinitialise() : triangle par defaut de T annees (reserve no 2), series par defaut sinon, quelle que soit T",
         identical(.env$jeu_reinitialise(TRUE, 10), .env$triangle_defaut(10)) &&
           identical(.env$jeu_reinitialise(TRUE, 5), .env$triangle_defaut(5)) &&
           identical(.env$jeu_reinitialise(FALSE, 5), .env$DONNEES_DEFAUT) &&
           identical(.env$jeu_reinitialise(FALSE, 12), .env$DONNEES_DEFAUT))
# Assertion modifiee par #212 (regle "T = donnees chargees") : le message
# des series nommait seulement la reinitialisation ; il nomme desormais les
# 8 annees chargees et T = 8, valeur reportee dans le champ T.
verifier("message_reinitialisation() : dimension du triangle (reserve no 2) (#155), annees des series et T (#212)",
         identical(.env$message_reinitialisation(TRUE, 10),
                   "Donnees reinitialisees : triangle par defaut 10 x 10.") &&
           identical(.env$message_reinitialisation(FALSE, 8),
                     "Donnees reinitialisees : series par defaut de 8 annees, T = 8."))

## --- Portee de PROFONDEUR_MAX : regle "T = donnees chargees" (issue #212) ----
verifier("refus_dimension_triangle() : triangle de 5, 8, 40 annees dans la borne, sans motif (#212)",
         all(vapply(list(5L, 8L, 40L), function(n)
           identical(.env$refus_dimension_triangle(n), character(0)), logical(1))))
verifier("refus_dimension_triangle() : 41 et 100 annees refusees, motif qui nomme la dimension et la limite de l'application (#212)",
         identical(.env$refus_dimension_triangle(41L),
                   "Triangle 41 x 41 : au-dela de la limite de l'application (40 annees d'accident, rendu de la grille).") &&
           identical(.env$refus_dimension_triangle(100L),
                     "Triangle 100 x 100 : au-dela de la limite de l'application (40 annees d'accident, rendu de la grille)."))
# Deux dimensions (#567, etape 6 de S6, consigne d'architect par. 1.3,
# point 2) : motif "Triangle n_acc x n_dev", refus sur la plus grande ;
# appel a un argument identique a l'appel (n, n).
verifier("refus_dimension_triangle(n_acc, n_dev) : 8 x 6 et 40 x 39 sans motif, 41 x 8 et 8 x 41 refuses avec les deux dimensions, un argument = (n, n) (#567)",
         identical(.env$refus_dimension_triangle(8L, 6L), character(0)) &&
           identical(.env$refus_dimension_triangle(40L, 39L), character(0)) &&
           identical(.env$refus_dimension_triangle(41L, 8L),
                     "Triangle 41 x 8 : au-dela de la limite de l'application (40 annees d'accident, rendu de la grille).") &&
           identical(.env$refus_dimension_triangle(8L, 41L),
                     "Triangle 8 x 41 : au-dela de la limite de l'application (40 annees d'accident, rendu de la grille).") &&
           identical(.env$refus_dimension_triangle(41L), .env$refus_dimension_triangle(41L, 41L)) &&
           identical(.env$refus_dimension_triangle(10L, 8L, T_max = 9L),
                     "Triangle 10 x 8 : au-dela de la limite de l'application (9 annees d'accident, rendu de la grille)."))
# Demarrage sur un fichier de triangle de 41 annees (issue #212, M2 de la
# revue) : charger_mw() est evaluee avec ses dependances d'app.R, FICHIER_MW
# pointant vers un fichier ecrit dans un repertoire temporaire (le depot
# n'est pas touche). Les fonctions du moteur sont lues dans l'environnement
# global.
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% c("statut_fichier", "REFUS_DEMARRAGE", "triangle_vide",
                                   "MESSAGE_ILLISIBLE", "lire_tableau", "journaliser",
                                   "charger_mw")) eval(.x, .env)
.dir212 <- tempfile("demarrage212_"); dir.create(.dir212)
.tri41 <- .env$triangle_defaut(41)
utils::write.csv(data.frame(i = 0:40, setNames(as.data.frame(.tri41), paste0("j", 0:40))),
                 file.path(.dir212, "usp_donnees_MW.csv"), row.names = FALSE, na = "")
.env$FICHIER_MW <- file.path(.dir212, "usp_donnees_MW.csv")
.cm <- .env$charger_mw()
verifier("charger_mw(), fichier de 41 annees au demarrage : refuse avec le motif de refus_dimension_triangle(), grille vide 8 x 8 (#212)",
         identical(.cm$statut$ok, FALSE) &&
           grepl(.env$refus_dimension_triangle(41L), .cm$statut$msg, fixed = TRUE) &&
           grepl("present mais refuse au demarrage", .cm$statut$msg, fixed = TRUE) &&
           identical(.cm$valeur, .env$triangle_vide(8)))
utils::write.csv(data.frame(i = 0:39, setNames(as.data.frame(.env$triangle_defaut(40)), paste0("j", 0:39))),
                 file.path(.dir212, "usp_donnees_MW.csv"), row.names = FALSE, na = "")
.cm <- .env$charger_mw()
verifier("charger_mw(), fichier de 40 annees au demarrage : charge (#212)",
         isTRUE(.cm$statut$ok) && identical(dim(.cm$valeur), c(40L, 40L)))
unlink(.dir212, recursive = TRUE); rm("FICHIER_MW", envir = .env)

## --- Limite de 40 annees des series (issue #286, option (a)) ---------------
# Meme regle que le triangle (#212) : refus motive au-dela de PROFONDEUR_MAX,
# a l'import (bloc Shiny ci-dessous) comme au demarrage (charger_ln()).
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% c("refus_dimension_series", "refus_dimension", "grille_vide_ln", "charger_ln"))
    eval(.x, .env)
verifier("refus_dimension() : aide commune des deux refus, motif compose de l'objet et de la limite, character(0) dans la borne (revue finale de R16)",
         identical(.env$refus_dimension(40L, 40L, "X", "y"), character(0)) &&
           identical(.env$refus_dimension(41, 40L, "X", "annees y"),
                     "X : au-dela de la limite de l'application (40 annees y)."))
verifier("profondeur_apres_reinitialisation() : series, T retenu = 8 pour T saisi 4, 41, 100 et NA (appelant de profondeur_attendue_import(), garde n > T_max defensive)",
         all(vapply(list(4, 41, 100, NA), function(t)
           identical(as.numeric(.env$profondeur_apres_reinitialisation(FALSE, t)$T), 8), logical(1))))
verifier("refus_dimension_series() : series de 5, 8, 40 annees dans la borne, sans motif (#286)",
         all(vapply(list(5L, 8L, 40L), function(n)
           identical(.env$refus_dimension_series(n), character(0)), logical(1))))
verifier("refus_dimension_series() : 41 et 60 annees refusees, motif qui nomme la dimension et la limite (#286)",
         identical(.env$refus_dimension_series(41L),
                   "Series de 41 annees : au-dela de la limite de l'application (40 annees, borne du champ Profondeur T).") &&
           identical(.env$refus_dimension_series(60L),
                     "Series de 60 annees : au-dela de la limite de l'application (40 annees, borne du champ Profondeur T)."))
# Demarrage sur un fichier de series de n annees, comme pour le triangle :
# FICHIER_LN pointe vers un fichier ecrit dans un repertoire temporaire.
.dir286 <- tempfile("demarrage286_"); dir.create(.dir286)
.ecrire_ln <- function(n) utils::write.csv(
  data.frame(t = seq_len(n), xt = round(100 * 1.03^seq_len(n), 2),
             yt = round(70 * 1.03^seq_len(n) + 5 * (-1)^seq_len(n), 2)),
  file.path(.dir286, "usp_donnees_LN.csv"), row.names = FALSE)
.env$FICHIER_LN <- file.path(.dir286, "usp_donnees_LN.csv")
.cl <- lapply(c(41L, 60L), function(n) { .ecrire_ln(n); .env$charger_ln() })
verifier("charger_ln(), fichiers de 41 et 60 annees au demarrage : refuses avec le motif de refus_dimension_series(), grille vide de 8 annees (#286)",
         all(vapply(seq_along(.cl), function(k) {
           cl <- .cl[[k]]; n <- c(41L, 60L)[k]
           identical(cl$statut$ok, FALSE) &&
             grepl(.env$refus_dimension_series(n), cl$statut$msg, fixed = TRUE) &&
             grepl("present mais refuse au demarrage", cl$statut$msg, fixed = TRUE) &&
             identical(cl$valeur, .env$grille_vide_ln(8L))
         }, logical(1))))
.ecrire_ln(40L); .cl <- .env$charger_ln()
verifier("charger_ln(), fichier de 40 annees au demarrage : charge (#286)",
         isTRUE(.cl$statut$ok) && nrow(.cl$valeur) == 40L)
unlink(.dir286, recursive = TRUE); rm("FICHIER_LN", envir = .env)

## --- Lecture CSV en texte, interpretation par le moteur (issue #483, #490) ---
# lire_tableau() lit le CSV en texte par engine_lire_csv() (#717) ; nombres, lignes et colonnes vides sont juges par engine_lire_donnees_csv()
# et engine_lire_triangle() seuls, avec le meme motif qu'en xlsx. Avant
# #483 (mesure du 08/11/2026, branche K1, e3b18e7) : ligne vide intercalee
# retiree par read.csv (ok TRUE, 8 annees sur 9), "0x10" lu 16 par
# type.convert() (ok TRUE), cellule "NA" d'un triangle lue comme vide.
.csv483 <- function(lignes) { f <- tempfile(fileext = ".csv"); writeLines(lignes, f); f }
.lire483 <- function(lignes) {
  f <- .csv483(lignes); on.exit(unlink(f))
  .env$lire_tableau(f, FALSE)$df
}
# Meme tableau en xlsx (ecrivain du moteur), lu par lire_tableau() :
# NULL si aucun ecrivain xlsx n'est disponible (ni paquet zip ni commande
# zip ; openxlsx n'ecrit plus depuis #488).
.xlsx483 <- function(d) {
  if (!requireNamespace("zip", quietly = TRUE) && !nzchar(Sys.which("zip"))) return(NULL)
  f <- tempfile(fileext = ".xlsx"); on.exit(unlink(f))
  engine_ecrire_xlsx(d, f)
  .env$lire_tableau(f, TRUE)$df
}
.ser483 <- c("xt,yt", paste(100:102, 60:62, sep = ","), "", paste(103:107, 63:67, sep = ","))
.d483 <- .lire483(c("xt,yt,", "100,60,", "NA,0x10,", ",,"))
verifier("lire_tableau() : CSV lu en texte, cellules non converties, ligne vide gardee, en-tete vide \"\", cellule \"NA\" gardee en chaine (#483)",
         identical(names(.d483), c("xt", "yt", "")) &&
           all(vapply(.d483, is.character, logical(1))) && nrow(.d483) == 3L &&
           identical(.d483$xt, c("100", "NA", "")) && identical(.d483$yt, c("60", "0x10", "")))
.r483 <- engine_lire_donnees_csv(.lire483(.ser483))
.x483 <- .xlsx483(data.frame(xt = c(100:102, NA, 103:107), yt = c(60:62, NA, 63:67)))
if (is.null(.x483)) cat("  [saute] lire_tableau() sur un xlsx (#483, #490) : ni paquet zip ni commande zip\n")
verifier("Import CSV de series sans t a ligne vide intercalee : refuse par le moteur (ligne de donnees 4), meme motif que le xlsx (#483)",
         !.r483$ok && identical(.r483$erreurs, engine_lire_donnees_csv(
           data.frame(xt = c(100:102, NA, 103:107), yt = c(60:62, NA, 63:67)))$erreurs) &&
           grepl("Ligne(s) vide(s) intercalee(s) (ligne(s) de donnees 4)", .r483$erreurs, fixed = TRUE) &&
           (is.null(.x483) || identical(engine_lire_donnees_csv(.x483)$erreurs, .r483$erreurs)))
.r490 <- engine_lire_donnees_csv(.lire483(c("xt,yt", "100,60", "0x10,61", paste(102:104, 62:64, sep = ","))))
.x490 <- .xlsx483(data.frame(xt = c("100", "0x10", "102", "103", "104"), yt = 60:64,
                             stringsAsFactors = FALSE))
verifier("Import CSV : \"0x10\" refuse comme valeur non numerique avec sa position, meme motif que le xlsx (#490)",
         !.r490$ok && identical(.r490$erreurs,
                                "Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2).") &&
           (is.null(.x490) || identical(engine_lire_donnees_csv(.x490)$erreurs, .r490$erreurs)))
.tri483 <- c("i,j0,j1,j2,j3,j4", "0,300,960,1560,2020,2290", "1,310,980,1590,NA,",
             "2,320,1000,1600,,", "3,330,1010,,,", "4,340,,,,")
.rt483 <- engine_lire_triangle(.lire483(.tri483))
verifier("Import CSV : cellule \"NA\" d'un triangle refusee avec sa position, comme en xlsx (na.strings = character(0)) (#483)",
         !.rt483$ok && length(.rt483$erreurs) == 1L &&
           identical(.rt483$erreurs, paste("Cellule(s) non numerique(s) en (i = 1, j = 3) (i : annee d'accident, j : annee de developpement).",
                                           "Une cellule \"NA\" est lue comme du texte : renseigner la valeur,",
                                           "ou laisser vide une cellule non observee.")))
# CSV dont la ligne 1 ne porte que des separateurs (#522, extension aux CSV
# du 12/11/2026) : lu par lire_tableau() sans erreur (en-tetes ""), refuse
# par le moteur au texte du classeur, series et triangle ; une ligne 1
# physiquement vide est refusee par engine_lire_csv(), au meme texte (#717).
.l1_522 <- .lire483(c(",,", "t,xt,yt", paste(1:5, 10:14, 2:6, sep = ",")))
.l1t_522 <- .lire483(c(",,,,,", .tri483))
.f1v_522 <- .csv483(c("", "t,xt,yt", "1,2,3")); .l1v_522 <- suppressMessages(.env$lire_tableau(.f1v_522, FALSE)); unlink(.f1v_522)
verifier("Import CSV : ligne 1 \",,,\" au-dessus de l'en-tete refusee par le moteur au texte du classeur (series et triangle) ; ligne 1 vide : meme texte, avant lecture (#522, #717)",
         identical(names(.l1_522), c("", "", "")) &&
           identical(engine_lire_donnees_csv(.l1_522)$erreurs, MOTIF_LIGNE1_VIDE) &&
           identical(engine_lire_triangle(.l1t_522)$erreurs, MOTIF_LIGNE1_VIDE) &&
           is.null(.l1v_522$df) && identical(.l1v_522$erreur, MOTIF_LIGNE1_VIDE) && isTRUE(.l1v_522$refus_moteur))
# Lecture des fichiers d'exemple avant #483 : read.csv par defaut, comme
# lire_tableau() (row.names = NULL a toute lecture depuis #518).
.ex483 <- file.path(.racine, "tests", "donnees", c("donnees_ln.csv", "donnees_ln_interieur.csv", "triangle_mw.csv"))
verifier("Fichiers d'exemple (tests/donnees) : series et triangle lus par lire_tableau() identiques a la lecture d'avant #483",
         identical(engine_lire_donnees_csv(.env$lire_tableau(.ex483[1], FALSE)$df),
                   engine_lire_donnees_csv(utils::read.csv(.ex483[1], stringsAsFactors = FALSE))) &&
           identical(engine_lire_donnees_csv(.env$lire_tableau(.ex483[2], FALSE)$df),
                     engine_lire_donnees_csv(utils::read.csv(.ex483[2], stringsAsFactors = FALSE))) &&
           identical(engine_lire_triangle(.env$lire_tableau(.ex483[3], FALSE)$df),
                     engine_lire_triangle(utils::read.csv(.ex483[3], stringsAsFactors = FALSE,
                                                          row.names = NULL))) &&
           isTRUE(engine_lire_triangle(.env$lire_tableau(.ex483[3], FALSE)$df)$ok))
verifier("Import CSV : colonne de fin sans en-tete (virgule finale) retiree, series et triangle identiques (#483)",
         identical(engine_lire_donnees_csv(.lire483(paste0(.ser483[-5], ","))),
                   engine_lire_donnees_csv(.lire483(.ser483[-5]))) &&
           identical(engine_lire_triangle(.lire483(paste0(sub("NA", "2050", .tri483), ","))),
                     engine_lire_triangle(.lire483(sub("NA", "2050", .tri483)))) &&
           isTRUE(engine_lire_triangle(.lire483(sub("NA", "2050", .tri483)))$ok))
# Demarrage : charger_ln() et charger_mw() lisent par lire_tableau() ; un
# fichier a ligne vide intercalee est refuse avec le motif du moteur.
.dir483 <- tempfile("demarrage483_"); dir.create(.dir483)
.env$FICHIER_LN <- file.path(.dir483, "usp_donnees_LN.csv"); writeLines(.ser483, .env$FICHIER_LN)
.env$FICHIER_MW <- file.path(.dir483, "usp_donnees_MW.csv")
writeLines(append(sub("NA", "2050", .tri483), "", after = 3), .env$FICHIER_MW)
.cl483 <- .env$charger_ln(); .cm483 <- .env$charger_mw()
verifier("Demarrage : fichiers CSV de series et de triangle a ligne vide intercalee refuses avec le motif du moteur, grilles vides (#483)",
         identical(.cl483$statut$ok, FALSE) && grepl(.r483$erreurs, .cl483$statut$msg, fixed = TRUE) &&
           identical(.cl483$valeur, .env$grille_vide_ln(8L)) &&
           identical(.cm483$statut$ok, FALSE) &&
           grepl("Ligne(s) vide(s) intercalee(s) dans le triangle (ligne(s) de donnees 3)", .cm483$statut$msg,
                 fixed = TRUE) && identical(.cm483$valeur, .env$triangle_vide(8)))
unlink(.dir483, recursive = TRUE); rm("FICHIER_LN", "FICHIER_MW", envir = .env)

## --- Lecture sans nom de ligne, avertissements restitues (issue #518) ---------
# Mesure avant correction (09/11/2026, branche K5, 3286ab6) : "xt,yt" avec
# lignes "annee,xt,yt" lu sans row.names = NULL, colonne d'annees prise pour
# des noms de lignes et ignoree sans message ; en-tete "j0,j1,j2" de trois
# champs sur des lignes de quatre dont la premiere colonne se repete :
# erreur "duplicate 'row.names' are not allowed".
.lire518 <- function(lignes) {
  f <- .csv483(lignes); on.exit(unlink(f))
  .env$lire_tableau(f, FALSE)
}
.ser518 <- c("xt,yt", paste(2015:2022, 100:107, 60:67, sep = ","))
.dup518 <- c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,")
.l518 <- suppressMessages(.lire518(.ser518))
.jr518 <- tryCatch(.lire518(.ser518), message = function(m) conditionMessage(m))
.nomme518 <- .lire518(c("xt,yt,annee", paste(100:107, 60:67, 2015:2022, sep = ",")))
.ref518 <- .lire518(c("xt,yt", paste(100:107, 60:67, sep = ",")))
# Motif d'engine_lire_csv() (#717), rendu tel quel et journalise ; une ligne
# plus courte que l'en-tete, lue jusqu'a #717, est refusee de meme.
.refus717 <- function(lignes) {
  f <- .csv483(lignes); on.exit(unlink(f))
  tryCatch({ engine_lire_csv(f); "lu" }, usp_refus_lecture = conditionMessage)
}
.lignes717 <- list(plus_longue = .ser518, triangle = .dup518, plus_courte = c("t,xt,yt", "1,100,60", "2,101"),
                   deux_guillemets = c("xt,yt,note", paste(100:107, 60:67, c("a", "5\"", "a", "a", "6\"", "a", "a", "a"), sep = ",")),
                   guillemet = c("t,xt,yt,note", paste(1:8, 100:107, 60:67, c(rep("a", 6L), "5\"", "a"), sep = ",")))
.lus717 <- lapply(.lignes717, function(l) suppressMessages(.lire518(l)))
verifier("lire_tableau() : CSV dont les lignes comptent plus ou moins de champs que l'en-tete, ou a guillemets isoles : aucun tableau, motif d'engine_lire_csv() rendu tel quel, refus_moteur TRUE, journalise (#518, #717)",
         length(.lus717) == 5L && all(vapply(names(.lignes717), function(n)
           is.null(.lus717[[n]]$df) && isTRUE(.lus717[[n]]$refus_moteur) &&
             startsWith(.lus717[[n]]$erreur, "Fichier CSV illisible : ") &&
             identical(.lus717[[n]]$erreur, .refus717(.lignes717[[n]])), NA)) &&
           grepl("la ligne 1 du fichier compte 2 valeur(s)", .l518$erreur, fixed = TRUE) &&
           grepl(.l518$erreur, .jr518, fixed = TRUE))
# Comparaison hors avertissements_lecture : sans colonne t, la colonne en
# surnombre est signalee (#770).
.sans_avert518 <- function(r) r[setdiff(names(r), "avertissements_lecture")]
verifier("lire_tableau() : colonne en surnombre NOMMEE (en-tete aussi long que les lignes) lue puis ignoree par nom par le moteur, series identiques a celles du fichier sans elle, colonne signalee (#518, #770)",
         is.null(.nomme518$erreur) && identical(names(.nomme518$df), c("xt", "yt", "annee")) &&
           isTRUE(engine_lire_donnees_csv(.nomme518$df)$ok) &&
           identical(.sans_avert518(engine_lire_donnees_csv(.nomme518$df)),
                     .sans_avert518(engine_lire_donnees_csv(.ref518$df))) &&
           any(grepl("Colonne(s) non lue(s) : 3 (annee).", engine_lire_donnees_csv(.nomme518$df)$avertissements_lecture, fixed = TRUE)) &&
           !length(engine_lire_donnees_csv(.ref518$df)$avertissements_lecture))
# Appels d'une fonction dont le nom, prefixe de paquet compris, suit un motif.
.appels <- function(e, motif) {
  if (is.call(e)) {
    f <- paste(deparse(e[[1]]), collapse = "")
    ici <- if (grepl(paste0("(^|::)(", motif, ")$"), f)) list(e) else list()
    c(ici, unlist(lapply(as.list(e), .appels, motif), recursive = FALSE))
  } else if (is.expression(e) || is.list(e)) unlist(lapply(e, .appels, motif), recursive = FALSE)
  else list()
}
.LECTURES_R <- "read\\.csv2?|read\\.table|read\\.delim2?|count\\.fields|scan|readLines|readBin|file"
# Exemples du README : lignes de code indentees de la section "Usage sans Shiny".
.readme <- readLines(file.path(.racine, "README.md"), warn = FALSE, encoding = "UTF-8")
.section <- local({ i <- grep("^## ", .readme); d <- grep("^## Usage sans Shiny", .readme)
                    .readme[seq(d, min(i[i > d]) - 1L)] })
.code717 <- grep("engine_lire_(csv|triangle|donnees_csv)\\(|read\\.csv|count\\.fields", grep("^    ", .section, value = TRUE), value = TRUE)
.controle717 <- function(e) length(.appels(e, .LECTURES_R)) == 0L && length(.appels(e, "engine_lire_csv")) > 0L
verifier("app.R : aucune lecture de tableau par R, un seul appel d'engine_lire_csv(), dans lire_tableau() (#518, #717)",
         .controle717(parse(.app, keep.source = FALSE)) &&
           length(.appels(parse(.app, keep.source = FALSE), "engine_lire_csv")) == 1L &&
           length(.appels(body(.env$lire_tableau), "engine_lire_csv")) == 1L)
verifier("README, \"Usage sans Shiny\" : l'exemple lit par engine_lire_csv(), sans recette propre ; execute sur les fichiers du depot, memes objets que l'application (#717)",
         length(.code717) == 2L && .controle717(parse(text = .code717)) && {
           d <- tempfile("readme717_"); dir.create(d); od <- getwd(); e <- new.env(parent = globalenv())
           don <- normalizePath(file.path(.racine, "tests", "donnees"))
           file.copy(file.path(don, c("donnees_ln.csv", "triangle_mw.csv")), file.path(d, c("usp_donnees_LN.csv", "usp_donnees_MW.csv")))
           setwd(d); tryCatch(eval(parse(text = .code717), e), finally = setwd(od)); unlink(d, recursive = TRUE)
           isTRUE(e$lu$ok) && isTRUE(e$lu_tri$ok) &&
             identical(e$lu, engine_lire_donnees_csv(.env$lire_tableau(file.path(don, "donnees_ln.csv"), FALSE)$df)) &&
             identical(e$lu_tri, engine_lire_triangle(.env$lire_tableau(file.path(don, "triangle_mw.csv"), FALSE)$df))
         })
verifier("Controle des lectures (#717), cas negatif : l'ancienne recette de l'application et du README, et un appel par utils::, sont vus",
         !.controle717(quote({ nc <- utils::count.fields(f); utils::read.csv(f) })) &&
           !.controle717(quote({ engine_lire_csv(f); read.csv(f) })) && !.controle717(quote(engine_lire_xlsx(f))) &&
           .controle717(quote(engine_lire_csv(f))))
# Demarrage : triangle 8 x 8 a cellules renseignees sous la diagonale (#491).
# Le statut ne porte que engine_lire_triangle()$avertissements_lecture : les
# avertissements calcules sans segment (credibilite au bareme court par
# convention, repere I + 1 < 10) n'y figurent pas (N1 et N2 d'app-review :
# avant correction, "c = 81 %" au statut pour le segment II-1, quand l'apercu
# et le calcul donnent 59 %).
.dir518 <- tempfile("demarrage518_"); dir.create(.dir518)
.env$FICHIER_MW <- file.path(.dir518, "usp_donnees_MW.csv")
.t518 <- .env$triangle_defaut(8); .t518[row(.t518) + col(.t518) - 2L > 7L] <- 1000
utils::write.csv(data.frame(i = 0:7, setNames(as.data.frame(.t518), paste0("j", 0:7))),
                 .env$FICHIER_MW, row.names = FALSE, na = "")
.cm518 <- .env$charger_mw()
.lu518 <- engine_lire_triangle(.env$lire_tableau(.env$FICHIER_MW, FALSE)$df)
verifier("Demarrage : triangle 8 x 8 a cellules sous la diagonale charge, statut au seul avertissement de #491 (avertissements_lecture du moteur), tel quel, sans credibilite ni pourcentage (#518)",
         isTRUE(.cm518$statut$ok) && length(.cm518$statut$avertissements) == 1L &&
           identical(.cm518$statut$avertissements, .lu518$avertissements_lecture) &&
           grepl("sous la diagonale", .cm518$statut$avertissements, fixed = TRUE) &&
           length(.lu518$avertissements) > 1L &&
           !any(grepl("%|credibilite|bruites", c(.cm518$statut$msg, .cm518$statut$avertissements))))
invisible(file.copy(file.path(.racine, "tests", "donnees", "triangle_mw.csv"), .env$FICHIER_MW, overwrite = TRUE))
.cm518b <- .env$charger_mw()
.lu518b <- engine_lire_triangle(.env$lire_tableau(.env$FICHIER_MW, FALSE)$df)
verifier("Demarrage : tests/donnees/triangle_mw.csv (8 x 8, sans cellule sous la diagonale) charge, statut sans avertissement ni pourcentage de credibilite, quand le moteur en rend deux sans segment (#518)",
         isTRUE(.cm518b$statut$ok) && identical(.cm518b$statut$avertissements, character(0)) &&
           length(.lu518b$avertissements) == 2L &&
           !any(grepl("%|credibilite", .cm518b$statut$msg)))
unlink(.dir518, recursive = TRUE); rm("FICHIER_MW", envir = .env)
## --- Information de lecture des series restituee au demarrage (issue #569) --
# charger_ln() passe engine_lire_donnees_csv()$avertissements_lecture a
# statut_fichier(), tel quel (decision Q-66-6 (a)) : fichier dont l'ordre des
# lignes differe de celui de t, motif du moteur sous le statut, que les
# donnees chargees passent ou non les controles de validite ; fichier deja
# range, aucun ; refus (aucune donnee chargee), aucun. Le classeur
# usp_donnees_LN.xlsx, prioritaire, passe par le meme lecteur.
.dir569 <- tempfile("demarrage569_"); dir.create(.dir569)
.env$FICHIER_LN <- file.path(.dir569, "usp_donnees_LN.csv")
.p569 <- c(2, 1, 3:8)
.d569 <- data.frame(t = 1:8, xt = round(100 * 1.03^(1:8), 2),
                    yt = round(70 * 1.03^(1:8) + 5 * (-1)^(1:8), 2))
.ecrire569 <- function(d) utils::write.csv(d, .env$FICHIER_LN, row.names = FALSE)
.lu569 <- function() engine_lire_donnees_csv(.env$lire_tableau(.env$FICHIER_LN, FALSE)$df)
.ecrire569(.d569); .cl569_0 <- .env$charger_ln()
.ecrire569(.d569[.p569, ]); .cl569 <- .env$charger_ln(); .r569 <- .lu569()
verifier("Demarrage : series CSV aux lignes 1 et 2 permutees, chargees rangees par t (grille identique a celle du fichier range), statut en succes (ok) au seul motif d'engine_lire_donnees_csv()$avertissements_lecture, tel quel (#569)",
         isTRUE(.cl569$statut$ok) && length(.cl569$statut$avertissements) == 1L &&
           identical(.cl569$statut$avertissements, .r569$avertissements_lecture) &&
           grepl("(ligne(s) de donnees 1, 2 deplacee(s))", .cl569$statut$avertissements, fixed = TRUE) &&
           identical(.cl569$valeur, .cl569_0$valeur) && grepl("charge au demarrage (8 annees).", .cl569$statut$msg, fixed = TRUE))
verifier("Demarrage : series CSV deja rangees par t, statut sans avertissement (character(0)) (#569)",
         isTRUE(.cl569_0$statut$ok) && identical(.cl569_0$statut$avertissements, character(0)))
.dneg569 <- .d569; .dneg569$yt[3] <- -5
.ecrire569(.dneg569[.p569, ]); .clneg569 <- .env$charger_ln(); .rneg569 <- .lu569()
verifier("Demarrage : series CSV permutees chargees mais hors des controles de validite (yt negatif), statut de lecture sans verdict de validite (le moteur les refuse toujours), motif de lecture du moteur, tel quel (#569, #726)",
         isTRUE(.rneg569$ok) && identical(.clneg569$statut$ok, TRUE) &&
           identical(.clneg569$statut$msg,
                     sprintf("Fichier %s charge au demarrage (8 annees).", .env$FICHIER_LN)) &&
           identical(.clneg569$valeur$yt[3], -5) &&
           !engine_valider_donnees(.clneg569$valeur$xt, .clneg569$valeur$yt)$ok &&
           length(.clneg569$statut$avertissements) == 1L &&
           identical(.clneg569$statut$avertissements, .rneg569$avertissements_lecture))
.ecrire569(data.frame(t = c(2, 1, 3:41), xt = 100 + c(2, 1, 3:41), yt = 60 + c(2, 1, 3:41)))
.cl41_569 <- .env$charger_ln()
.nn569 <- .d569[.p569, ]; .nn569$xt <- as.character(.nn569$xt); .nn569$xt[3] <- "abc"
.ecrire569(.nn569); .clnn569 <- .env$charger_ln()
verifier("Demarrage : refus de series permutees (41 annees ; xt non numerique), statut sans avertissement (character(0)), grille vide (#569)",
         identical(.cl41_569$statut$ok, FALSE) && identical(.cl41_569$statut$avertissements, character(0)) &&
           identical(.cl41_569$valeur, .env$grille_vide_ln(8L)) &&
           identical(.clnn569$statut$ok, FALSE) && identical(.clnn569$statut$avertissements, character(0)) &&
           identical(.clnn569$valeur, .env$grille_vide_ln(8L)))
if (requireNamespace("zip", quietly = TRUE) || nzchar(Sys.which("zip"))) {
  .ecrire569(.d569)
  engine_ecrire_xlsx(.d569[.p569, ], file.path(.dir569, "usp_donnees_LN.xlsx"))
  .clx569 <- .env$charger_ln()
  verifier("Demarrage : classeur usp_donnees_LN.xlsx (prioritaire sur un CSV range) aux lignes 1 et 2 permutees, statut au meme motif que le CSV permute, grille identique (#569)",
           isTRUE(.clx569$statut$ok) && grepl("usp_donnees_LN.xlsx", .clx569$statut$msg, fixed = TRUE) &&
             identical(.clx569$statut$avertissements, .r569$avertissements_lecture) &&
             identical(.clx569$valeur, .cl569_0$valeur))
} else cat("  [saute] information de lecture au demarrage (#569), classeur : ni paquet zip ni commande zip\n")
unlink(.dir569, recursive = TRUE); rm("FICHIER_LN", envir = .env)
## --- Refus motive du lecteur xlsx restitue (issue #522) ---------------------
# Un refus de classe "usp_refus_lecture" (engine_lire_xlsx() : ligne 1 sans
# aucune valeur...) est rendu tel quel par lire_tableau(), journalise ; toute
# autre erreur garde MESSAGE_ILLISIBLE. Classeur ecrit par l'ecrivain du
# moteur, lignes descendues d'une ligne dans le XML, recompresse par le
# paquet zip s'il est installe, sinon par la commande zip (l'un ou l'autre
# requis, comme pour l'ecrivain depuis #488).
.zip522 <- requireNamespace("zip", quietly = TRUE)
if (.zip522 || nzchar(Sys.which("zip"))) {
  .ligne1_522 <- "Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus ; supprimer la ou les lignes vides au-dessus de l'en-tete."
  .xlsx522 <- function(f) {
    engine_ecrire_xlsx(data.frame(xt = 100:107, yt = 60:67), f)
    x <- tempfile("x522_"); on.exit(unlink(x, recursive = TRUE), add = TRUE)
    utils::unzip(f, exdir = x)
    fs <- file.path(x, "xl", "worksheets", "sheet1.xml")
    s <- paste(readLines(fs, warn = FALSE), collapse = "")
    m <- gregexpr('<(row|c) r="[A-Z]*[0-9]+"', s)
    regmatches(s, m) <- lapply(regmatches(s, m), function(tk) vapply(tk, function(t)
      sub('[0-9]+"$', paste0(as.integer(sub('.*[^0-9]([0-9]+)"$', "\\1", t)) + 1L, '"'), t), "", USE.NAMES = FALSE))
    writeLines(s, fs, useBytes = TRUE)
    unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE)
    if (.zip522) zip::zipr(f, list.files(".", all.files = TRUE, no.. = TRUE), include_directories = FALSE)
    else utils::zip(f, list.files(".", all.files = TRUE, no.. = TRUE), flags = "-r9Xq")
    f
  }
  .f522 <- .xlsx522(tempfile(fileext = ".xlsx"))
  .jr522 <- character(0)
  .l522 <- withCallingHandlers(.env$lire_tableau(.f522, TRUE),
                               message = function(m) { .jr522 <<- c(.jr522, conditionMessage(m)); invokeRestart("muffleMessage") })
  .faux522 <- tempfile(fileext = ".xlsx"); writeLines("pas un classeur", .faux522)
  .g522 <- suppressMessages(.env$lire_tableau(.faux522, TRUE))
  verifier("lire_tableau() : refus motive du moteur (ligne 1 sans aucune valeur, classe usp_refus_lecture) rendu tel quel, refus_moteur TRUE, journalise ; autre erreur : MESSAGE_ILLISIBLE$xlsx, refus_moteur FALSE (#522)",
           is.null(.l522$df) && identical(.l522$erreur, .ligne1_522) && isTRUE(.l522$refus_moteur) &&
             any(grepl(.ligne1_522, .jr522, fixed = TRUE)) &&
             is.null(.g522$df) && identical(.g522$erreur, .env$MESSAGE_ILLISIBLE[["xlsx"]]) &&
             identical(.g522$refus_moteur, FALSE))
  # Demarrage : usp_donnees_LN.xlsx (prioritaire sur le CSV) a ligne 1 vide
  .dir522 <- tempfile("demarrage522_"); dir.create(.dir522)
  .env$FICHIER_LN <- file.path(.dir522, "usp_donnees_LN.csv")
  invisible(file.copy(.f522, file.path(.dir522, "usp_donnees_LN.xlsx")))
  .cl522 <- suppressMessages(.env$charger_ln())
  verifier("Demarrage : classeur de series a ligne 1 vide refuse, statut \"present mais refuse au demarrage : <texte du moteur> <REFUS_DEMARRAGE>\" (#522)",
           identical(.cl522$statut$ok, FALSE) &&
             grepl(paste("present mais refuse au demarrage :", .ligne1_522, .env$REFUS_DEMARRAGE),
                   .cl522$statut$msg, fixed = TRUE) &&
             identical(.cl522$valeur, .env$grille_vide_ln(8L)))
  unlink(c(.f522, .faux522)); unlink(.dir522, recursive = TRUE); rm("FICHIER_LN", envir = .env)
} else cat("  [saute] refus motive du lecteur xlsx (#522) : ni paquet zip ni commande zip\n")
## --- Restitution unique des refus d'import, echec d'export (issue #556) -----
# Textes et mises en forme evalues hors Shiny (definitions de app.R seules) ;
# le comportement des observateurs et des exports est dans le processus Shiny
# (bloc de #556).
.env556 <- new.env()
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% c("texte_refus_import", "NOTIFICATION_REFUS_IMPORT",
                                   "texte_echec_export", "MESSAGE_ILLISIBLE")) eval(.x, .env556)
verifier("texte_refus_import() : \"Import du fichier <nom> (<EXT>) refuse ; donnees courantes conservees. Motif : <motifs>\", motifs joints par une espace, extension en majuscules (#556)",
         identical(.env556$texte_refus_import("a.xlsx", "xlsx", c("m1.", "m2.")),
                   "Import du fichier a.xlsx (XLSX) refuse ; donnees courantes conservees. Motif : m1. m2.") &&
           identical(.env556$texte_refus_import("b.csv", "csv", .env556$MESSAGE_ILLISIBLE[["csv"]]),
                     paste("Import du fichier b.csv (CSV) refuse ; donnees courantes conservees. Motif :",
                           .env556$MESSAGE_ILLISIBLE[["csv"]])) &&
           startsWith(.env556$MESSAGE_ILLISIBLE[["xlsx"]], "illisible comme "))
verifier("NOTIFICATION_REFUS_IMPORT : texte unique, voir le statut d'import (#556)",
         identical(.env556$NOTIFICATION_REFUS_IMPORT,
                   "Import refuse ; donnees courantes conservees : voir le statut d'import."))
.refus_ecr556 <- structure(class = c("usp_refus_ecriture", "error", "condition"),
                           list(message = "Ecriture du fichier .xlsx impossible : cause de test.", call = NULL))
.brute556 <- simpleError("impossible d'ouvrir le fichier '/tmp/x/usp_tests.csv' : Permission denied")
verifier("texte_echec_export() : usp_refus_ecriture -> \"Export impossible : <texte du moteur>\" ; toute autre erreur -> texte fixe sans la cause R (#556)",
         identical(.env556$texte_echec_export(.refus_ecr556),
                   "Export impossible : Ecriture du fichier .xlsx impossible : cause de test.") &&
           identical(.env556$texte_echec_export(.brute556),
                     "Export impossible : erreur lors de l'ecriture du fichier (detail consigne au journal de l'application).") &&
           !grepl("Permission|usp_tests", .env556$texte_echec_export(.brute556)))
# Lecture du code : aucun ancien texte de refus, un seul showNotification de
# refus d'import (refuser_import()), cinq exports passes par proteger_export().
verifier("app.R : anciens textes de refus d'import retires, une seule notification de refus, les cinq downloadHandler passent par proteger_export() (#556)",
         {
           src <- paste(readLines(.app, warn = FALSE), collapse = "\n")
           n <- function(motif) lengths(regmatches(src, gregexpr(motif, src, fixed = TRUE)))
           n('"Import refuse.') == 0L && n("fichier illisible.") == 0L &&
             n("Import refuse, ") == 0L && n("showNotification(NOTIFICATION_REFUS_IMPORT") == 1L &&
             n("downloadHandler(") == 5L && n("content = proteger_export(") == 5L
         })
.pa <- lapply(list(NULL, NA_real_, 0, 5, 12, 40, 200), function(t)
  .env$profondeur_apres_reinitialisation(FALSE, t))
verifier("profondeur_apres_reinitialisation() (series) : T = 8 des series par defaut, quel que soit le T saisi, sans motif ni plafonnement (#212)",
         all(vapply(.pa, function(r) identical(r$T, 8L) && length(r$erreurs) == 0L &&
                      length(r$plafonnement) == 0L, logical(1))))
verifier("profondeur_apres_reinitialisation() (reserve no 2) : identique a profondeur_reinitialisation() (#194, #212)",
         all(vapply(list(NULL, NA_real_, 0, 5, 12, 40, 200), function(t)
           identical(.env$profondeur_apres_reinitialisation(TRUE, t),
                     .env$profondeur_reinitialisation(t)), logical(1))))
# Lecture du code : aucun observateur du champ T n'ecrit le triangle (appel
# triangle(x), avec argument) ; l'observateur de "Reinitialiser" incremente
# le compteur version_grille ; celui de l'import n'appelle plus
# updateNumericInput() qu'une fois (branche des series).
.obs <- .appels(parse(.app, keep.source = FALSE), "observeEvent")
.sur <- function(o, champ) identical(o[[2]], call("$", as.name("input"), as.name(champ)))
.ecrit <- function(o, nom) any(vapply(.appels(o, nom), function(e) length(e) > 1L, logical(1)))
.obs_T <- Filter(function(o) .sur(o, "profondeur"), .obs)
verifier("app.R : aucun observateur de input$profondeur n'ecrit le triangle (#155 a, b)",
         length(.obs_T) >= 1L && !any(vapply(.obs_T, .ecrit, logical(1), "triangle")))
.obs_R <- Filter(function(o) .sur(o, "reinit"), .obs)
verifier("app.R : \"Reinitialiser\" incremente version_grille (#155 c)",
         length(.obs_R) == 1L && .ecrit(.obs_R[[1]], "version_grille"))
.obs_I <- Filter(function(o) .sur(o, "fichier_import"), .obs)
verifier("app.R : l'import d'un triangle ne modifie plus le champ T (#155)",
         length(.obs_I) == 1L && length(.appels(.obs_I[[1]], "updateNumericInput")) == 1L)
# Revue finale de #212 : un seul appel de updateNumericInput() dans
# l'observateur de "Reinitialiser" (trois auparavant, pour la meme valeur T),
# et la garde de l'apercu y est posee comme a l'import.
verifier("app.R : \"Reinitialiser\" n'appelle updateNumericInput() qu'une fois et pose la garde profondeur_import() (#212, #183)",
         length(.appels(.obs_R[[1]], "updateNumericInput")) == 1L &&
           .ecrit(.obs_R[[1]], "profondeur_import"))

## --- Plafond de six motifs leve, notification au texte fixe (issue #287) ----
# Lecture du code : aucun appel a head() dans conserver() (bandeau du refus
# du moteur), dans le rendu de l'apercu (output$validation_live) ni dans
# l'observateur du clic ; aucune notification du clic ne recopie les motifs.
.fn_conserver <- Filter(function(e) identical(e[[2]], as.name("conserver")),
                        .appels(parse(.app, keep.source = FALSE), "<-"))
.obs_go <- Filter(function(o) .sur(o, "go"), .obs)
.apercu <- .rendu("validation_live")
# head() ou utils::head() : recherche dans le texte deparse (le nom
# qualifie utils::head est en tete d'appel, hors des arguments que parcourt
# .appels()).
.heads <- function(e) grepl("\\bhead\\(", paste(deparse(e), collapse = " "))
verifier("app.R : aucun head() dans conserver(), l'apercu et le clic (plafond de six motifs leve, #287)",
         length(.fn_conserver) == 1L && length(.obs_go) == 1L && length(.apercu) == 1L &&
           !.heads(.fn_conserver[[1]]) && !.heads(.obs_go[[1]]) && !.heads(.apercu[[1]]) &&
           .heads(quote(utils::head(v$erreurs, 6))))
# Suite de #287 (revue finale de R16) : plafonds leves aussi au demarrage du
# triangle (charger_mw(), six motifs) et a l'import d'un triangle (trois
# motifs) ; aucun head() ni utils::head() dans app.R hors tags$head.
.src_heads <- grep("(^|[^$[:alnum:]_.])head\\(", readLines(.app, encoding = "UTF-8"), value = TRUE)
.fn_charger_mw <- Filter(function(e) identical(e[[2]], as.name("charger_mw")),
                         .appels(parse(.app, keep.source = FALSE), "<-"))
verifier("app.R : aucun head() dans charger_mw() ni ailleurs dans app.R (plafonds du demarrage et de l'import du triangle leves, #287)",
         length(.fn_charger_mw) == 1L && !.heads(.fn_charger_mw[[1]]) && length(.src_heads) == 0L)
.notifs_go <- .appels(.obs_go[[1]], "showNotification")
verifier("app.R : notifications du clic \"Calcul non lance\" au texte fixe, aucune ne recopie les motifs (#287, #226)",
         sum(vapply(.notifs_go, function(n) identical(n[[2]],
           "Calcul non lance : aucun resultat n'est produit (voir le bandeau)."), logical(1))) == 2L &&
           !any(vapply(.notifs_go, function(n) is.call(n[[2]]), logical(1))))

## --- Granularite effective par ligne (issue #285) ----------------------------
verifier("app.R : la vue Detail passe l'objet bootstrap du resultat a table_detail_groupe() (#285)",
         length(.tdg) == 1L && identical(.tdg[[1]]$boot,
                                         call("$", call("R"), as.name("bootstrap"))))

## --- Option usp.graphiques_base (issue #295) ---------------------------------
# Lecture du code : sortie_graphique() et rendu_graphique() choisissent le
# moteur graphique par .plotly_dispo() (display_helpers.R), comme les plot_*(),
# et plus par requireNamespace("plotly").
.fn_graph <- Filter(function(e) as.character(e[[2]]) %in% c("sortie_graphique", "rendu_graphique"),
                    Filter(function(x) is.call(x) && identical(x[[1]], as.name("<-")),
                           as.list(parse(.app, keep.source = FALSE))))
verifier("app.R : sortie_graphique() et rendu_graphique() lisent .plotly_dispo(), sans requireNamespace() (#295)",
         length(.fn_graph) == 2L &&
           all(vapply(.fn_graph, function(e) length(.appels(e, ".plotly_dispo")) == 1L &&
                        !length(.appels(e, "requireNamespace")), logical(1))))
# Comportement, sans shiny ni plotly : display_helpers.R est charge dans un
# environnement ou requireNamespace() repond TRUE (plotly simule installe)
# et plotOutput() est remplace par un releve ; sous l'option, la sortie est
# celle de base R. Avant #295, la branche plotly etait prise
# (plotly::plotlyOutput()).
.env295 <- new.env()
sys.source(file.path(.racine, "R", "display_helpers.R"), envir = .env295)
for (.x in .fn_graph) if (identical(as.character(.x[[2]]), "sortie_graphique")) eval(.x, .env295)
.env295$requireNamespace <- function(package, ...) TRUE
.env295$plotOutput <- function(id, height) c(base = id)
.op295 <- options(usp.graphiques_base = TRUE)
.so295 <- tryCatch(.env295$sortie_graphique("p"), error = function(e) e)
options(.op295)
verifier("sortie_graphique() : option usp.graphiques_base posee, plotly simule installe -> plotOutput (#295)",
         identical(.so295, c(base = "p")))

## --- Onglet M5 de Merz-Wuthrich en pleine largeur (issue #582) -----------------
# La legende verticale de plot_boot_sigma() prend 198 px a la zone de trace : en
# demi-largeur (column(6) dans column(width = 9), figure de 0,375 W - 30 px),
# mw_boot laissait 64 px de zone de trace a 960 px de fenetre. Comportement sans
# shiny : onglet_m5_mw() est evalue dans un environnement ou les fonctions de
# mise en page sont remplacees par des releves (largeur de colonne, sortie), et
# on lit la largeur de la colonne qui porte chaque graphique.
.env582 <- new.env()
for (.x in as.list(parse(.app, keep.source = FALSE)))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% c("onglet_m5_mw", "sortie_graphique")) eval(.x, .env582)
.env582$.plotly_dispo <- function() FALSE
.env582$plotOutput <- function(id, height) list(sortie = id, hauteur = height)
.env582$tabPanel <- function(titre, ...) list(titre = titre, contenu = list(...))
.env582$br <- function() NULL
.env582$fluidRow <- function(...) list(ligne = list(...))
.env582$column <- function(width, ...) list(largeur = width, contenu = list(...))
.m5_582 <- tryCatch(.env582$onglet_m5_mw(), error = function(e) e)
.largeur_582 <- function(id) {
  l <- unlist(lapply(.m5_582$contenu, function(x) if (!is.null(x$ligne)) x$ligne), recursive = FALSE)
  v <- vapply(l, function(cl) if (any(unlist(cl$contenu) == id)) cl$largeur else NA_real_, 0)
  v[!is.na(v)]
}
.hauteur_582 <- function(id) {
  l <- unlist(lapply(.m5_582$contenu, function(x) if (!is.null(x$ligne)) x$ligne), recursive = FALSE)
  h <- unlist(lapply(l, function(cl) lapply(cl$contenu, function(o) if (identical(o$sortie, id)) o$hauteur)))
  unlist(h)
}
verifier("onglet_m5_mw() : mw_qq et mw_boot, chacun seul dans une colonne de largeur 12 (pleine largeur, pas de demi-ligne vide) (#582)",
         !inherits(.m5_582, "error") && identical(.m5_582$titre, "M5 - normalite (diagnostic)") &&
           identical(.largeur_582("mw_boot"), 12) && identical(.largeur_582("mw_qq"), 12))
verifier("onglet_m5_mw() : mw_qq a 420 px de haut (comme g_qq, pas aplati), mw_boot a 420 px (comme g_boot) (#582)",
         identical(.hauteur_582("mw_qq"), "420px") && identical(.hauteur_582("mw_boot"), "420px"))
# Le serveur passe par onglet_m5_mw() : un onglet M5 remis en ligne dans
# output$onglets_graphiques contournerait la fonction testee ci-dessus. Lecture
# de l'arbre de app.R (appels de onglet_m5_mw(), tabPanel() au titre M5).
.affect_582 <- function(e, lhs) {
  if (!is.call(e)) return(list())
  ici <- if (identical(e[[1]], as.name("<-")) && identical(e[[2]], lhs)) list(e) else list()
  c(ici, unlist(lapply(as.list(e)[-1], .affect_582, lhs), recursive = FALSE))
}
.og_582 <- unlist(lapply(as.list(parse(.app, keep.source = FALSE)), .affect_582,
                         quote(output$onglets_graphiques)), recursive = FALSE)
.tp_m5 <- Filter(function(cl) is.character(cl[[2]]) && grepl("^M5", cl[[2]]),
                 .appels(.og_582, "tabPanel"))
verifier("app.R : output$onglets_graphiques appelle onglet_m5_mw() une fois (reserve2) et ne porte aucun tabPanel() M5 en ligne (#582)",
         length(.og_582) == 1L && length(.appels(.og_582, "onglet_m5_mw")) == 1L && !length(.tp_m5))

## --- Surface de l'objectif en pleine largeur (issue #728) ----------------------
# En column(7), la graduation 150 se lisait "50" et le titre de l'axe vertical
# manquait jusqu'a 1 366 px de fenetre. Meme lecture de l'arbre que #582 :
# l'onglet est evalue avec les releves a la place de la mise en page ; la
# surface n'est dans aucune colonne, coupe et profil sont dessous, chacun en
# demi-largeur, comme dans le rapport fige.
.tp728 <- Filter(function(cl) identical(cl[[2]], "Surface objectif"), .appels(.og_582, "tabPanel"))
.env728 <- new.env(parent = .env582)
.env728$div <- function(...) NULL
.env728$uiOutput <- function(id) NULL
.on728 <- if (length(.tp728) == 1L) tryCatch(eval(.tp728[[1]], .env728), error = function(e) e)
verifier("app.R, onglet Surface objectif : g_surface (520 px) en pleine largeur, puis g_coupe et g_profil (250 px) dessous en demi-largeur (#728)",
         {
           k <- Filter(Negate(is.null), .on728$contenu)
           length(k) == 2L && identical(k[[1]]$sortie, "g_surface") && identical(k[[1]]$hauteur, "520px") &&
             identical(vapply(k[[2]]$ligne, function(cl) cl$largeur, 0), c(6, 6)) &&
             identical(vapply(k[[2]]$ligne, function(cl) cl$contenu[[1]]$sortie, ""), c("g_coupe", "g_profil")) &&
             identical(vapply(k[[2]]$ligne, function(cl) cl$contenu[[1]]$hauteur, ""), c("250px", "250px"))
         })

## --- Titre de calibration et etiquettes "t = k" de la grille (issue #583) -------
# (a) Titre selon la methode de l'objet affiche (res$metadata$methode), pas
# selon input$methode : titre_chaine_calibration() est une fonction de
# display_helpers.R, evaluee sans shiny ; app.R la branche sur resultat().
.env583 <- new.env()
sys.source(file.path(.racine, "R", "display_helpers.R"), envir = .env583)
.t583 <- function(m) .env583$titre_chaine_calibration(list(metadata = list(methode = m)))
verifier("titre_chaine_calibration() : premium -> sections B et G, reserve1 -> C et G, reserve2 -> D et G (#583)",
         identical(.t583("premium"), "Chaine de calibration (annexe XVII, sections B et G)") &&
           identical(.t583("reserve1"), "Chaine de calibration (annexe XVII, sections C et G)") &&
           identical(.t583("reserve2"), "Chaine de calibration (annexe XVII, sections D et G)"))
verifier("titre_chaine_calibration() : sans resultat, methode absente ou inconnue -> titre neutre, sans \"B/C\" (#583)",
         all(vapply(list(NULL, list(), list(metadata = list()), list(metadata = list(methode = "x")),
                         list(metadata = list(methode = NA_character_))),
                    function(r) identical(.env583$titre_chaine_calibration(r),
                                          "Chaine de calibration (annexe XVII)"), logical(1))))
# Lecture de l'arbre de app.R : le titre est la sortie titre_calibration,
# calculee par titre_chaine_calibration(resultat()) (donc l'objet affiche) ;
# ni le titre fixe d'avant, ni input$methode dans ce rendu.
.ast583 <- as.list(parse(.app, keep.source = FALSE))
.aff583 <- unlist(lapply(.ast583, .affect_582, quote(output$titre_calibration)), recursive = FALSE)
verifier("app.R : output$titre_calibration = renderText(titre_chaine_calibration(resultat())), sans input$methode ; plus de titre fixe \"sections B/C et G\" (#583)",
         length(.aff583) == 1L &&
           identical(.aff583[[1]][[3]],
                     quote(renderText(titre_chaine_calibration(resultat())))) &&
           !any(grepl("sections B/C", readLines(.app, warn = FALSE, encoding = "UTF-8"), fixed = TRUE)))
# (b) Etiquette "t = k" : evaluee avec des releves a la place de div() et
# tags$label() ; seule la ligne 1 porte l'etiquette invisible qui double
# celle de x_t / y_t ; le padding-top uniforme de 26 px a disparu.
.env583b <- new.env()
for (.x in as.list(parse(.app, keep.source = FALSE)))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      identical(as.character(.x[[2]]), "etiquette_t_grille")) eval(.x, .env583b)
# (div() de shiny ignore les enfants NULL : le releve aussi.)
.env583b$div <- function(..., class = NULL, style = NULL)
  list(div = Filter(Negate(is.null), list(...)), class = class, style = style)
.env583b$tags <- list(label = function(..., class = NULL, style = NULL)
  list(label = list(...), class = class, style = style))
.env583b$HTML <- function(x) x
.e1 <- tryCatch(.env583b$etiquette_t_grille(1, premiere = TRUE), error = function(e) e)
.e3 <- tryCatch(.env583b$etiquette_t_grille(3, premiere = FALSE), error = function(e) e)
verifier("etiquette_t_grille() : ligne 1 = etiquette invisible + libelle \"t = 1\" ; lignes suivantes = libelle \"t = k\" seul (#583)",
         !inherits(.e1, "error") && !inherits(.e3, "error") &&
           length(.e1$div) == 2L && identical(.e1$div[[1]]$class, "control-label") &&
           grepl("visibility:hidden", .e1$div[[1]]$style, fixed = TRUE) &&
           identical(.e1$div[[2]]$div[[1]], "t = 1") &&
           length(.e3$div) == 1L && identical(.e3$div[[1]]$div[[1]], "t = 3") &&
           identical(.e3$div[[1]]$class, "form-control"))
verifier("app.R : la grille des series appelle etiquette_t_grille(d$t[i], premiere = (i == 1)) ; aucun padding-top:26px (#583)",
         {
           src <- readLines(.app, warn = FALSE, encoding = "UTF-8")
           !any(grepl("padding-top:26px", src, fixed = TRUE)) &&
             any(grepl("etiquette_t_grille(d$t[i], premiere = (i == 1))", src, fixed = TRUE))
         })

## --- Cle de ligne et report de la selection (issue #380) ------------------------
.dh380 <- new.env()
sys.source(file.path(.racine, "R", "display_helpers.R"), envir = .dh380)
# Table minimale au format de engine_table_tests() (famille, test, base,
# variante) : trois lignes, dont un test decline en deux bases.
.tb380 <- data.frame(famille = c("M1. a", "M1. a", "M2. b"),
                     test = c("T1", "T2", "T1"), base = c("commun", "z", "r"),
                     variante = c("principale", "principale", "secondaire"),
                     stringsAsFactors = FALSE)
verifier("cle_ligne_test() : famille, test et base concatenes, une cle par ligne (#380)",
         identical(.dh380$cle_ligne_test(.tb380),
                   c("M1. a | T1 | commun", "M1. a | T2 | z", "M2. b | T1 | r")))
.id380 <- .dh380$id_entree_test("g_test", .dh380$cle_ligne_test(.tb380), 3L)
verifier("id_entree_test() : prefixe et numero du calcul, reste [0-9a-z_], injectif, accents compris (#380)",
         all(grepl("^g_test_3_[0-9a-f]+$", .id380)) && !anyDuplicated(.id380) &&
           !identical(.dh380$id_entree_test("g_test", "a", 3L), .dh380$id_entree_test("g_test", "a", 4L)) &&
           grepl("^b_test_1_[0-9a-f]+$", .dh380$id_entree_test("b_test", "\u00e9t\u00e9 | x", 1L)))
# Largeur fixe : avec "%x", "\u03b45" et ";\u0435" donnaient tous deux 3b435 (mesure
# du 28/10/2026) ; avec "%06x", six chiffres par caractere.
.col380 <- .dh380$id_entree_test("g_test", c("\u03b45", ";\u0435"), 1L)
verifier("id_entree_test() : codes de largeurs differentes accoles sans collision ('\u03b45' et ';\u0435'), six chiffres hexadecimaux par caractere (#380)",
         !anyDuplicated(.col380) &&
           identical(.col380, c("g_test_1_0003b4000035", "g_test_1_00003b000435")))
.s380 <- .dh380$selection_defaut(.tb380); .s380$garde[2] <- FALSE; .s380$garde[3] <- TRUE
.tb380b <- rbind(.tb380[c(2, 3), ], data.frame(famille = "M9. n", test = "T9", base = "commun",
                                                variante = "principale", stringsAsFactors = FALSE))
.r380 <- .dh380$selection_reportee(.s380, .tb380b)
verifier("selection_reportee() : ligne qui subsiste gardee, ligne nouvelle au defaut, ligne disparue ignoree (#380)",
         identical(.r380$cle, .dh380$cle_ligne_test(.tb380b)) && identical(.r380$garde, c(FALSE, TRUE, TRUE)) &&
           identical(names(.r380), c("cle", "garde")) && is.null(.dh380$selection_reportee(NULL, .tb380b)))
verifier("selection_defaut() : cle = cle_ligne_test(), alignement lu par rapport_html() (#380)",
         identical(.dh380$selection_defaut(.tb380)$cle, .dh380$cle_ligne_test(.tb380)))
# Regle du "test retenu" (#724) : la case seule, quelle que soit la base de la
# ligne ; refus d'une table vide ou d'une selection non alignee cle a cle.
.f724 <- function(tb, s) tryCatch(.dh380$filtrer_selection(tb, s), error = conditionMessage)
.tout724 <- .dh380$selection_defaut(.tb380); .tout724$garde <- TRUE
.refus724 <- "filtrer_selection() : la selection ne correspond pas aux tests de ce resultat."
verifier("filtrer_selection() : rend la case de chaque ligne, lignes sur ratios comprises (#724)",
         identical(.f724(.tb380, .tout724), c(TRUE, TRUE, TRUE)) &&
           identical(.f724(.tb380, .dh380$selection_defaut(.tb380)), c(TRUE, TRUE, FALSE)))
verifier("filtrer_selection() : refuse les cles d'une autre table (autre ligne, ordre change, moins de lignes) et une table vide (#724)",
         identical(.f724(.tb380, .dh380$selection_defaut(.tb380b)), .refus724) &&
           identical(.f724(.tb380, .tout724[c(2, 1, 3), ]), .refus724) &&
           identical(.f724(.tb380, .tout724[1:2, ]), .refus724) &&
           identical(.f724(.tb380[0, ], .tout724[0, ]), .refus724))

## --- Export CSV des donnees relu par lire_tableau() (issue #488) --------------
# L'export CSV des donnees (output$dl_donnees) passe par engine_ecrire_csv() ;
# relu par lire_tableau() d'app.R (journaliser() neutralise), puis par
# engine_lire_donnees_csv() / engine_lire_triangle() comme a l'import.
.env488 <- new.env(); .env488$journaliser <- function(...) invisible(NULL)
for (.x in parse(.app, keep.source = FALSE))
  if (is.call(.x) && identical(.x[[1]], as.name("<-")) &&
      as.character(.x[[2]]) %in% c("lire_tableau", "MESSAGE_ILLISIBLE")) eval(.x, .env488)
.csv488 <- function(d) { f <- tempfile(fileext = ".csv"); engine_ecrire_csv(d, f); .env488$lire_tableau(f, FALSE) }
.g488 <- c(0.1, 1/3, 2001, 1e-300, 1.7976931348623157e308, 0.1 + 0.2, 5e-324, NA)
.l488 <- .csv488(data.frame(t = 1:8, xt = .g488, yt = rev(.g488)))
.r488 <- engine_lire_donnees_csv(.l488$df)
verifier("Export CSV des donnees (#488) : grille relue par lire_tableau() puis engine_lire_donnees_csv(), identical()",
         is.null(.l488$erreur) && identical(.r488$xt, .g488) && identical(.r488$yt, rev(.g488)))
.t488 <- .env$triangle_defaut(8) * pi / 3
.d488 <- data.frame(i = 0:7, .t488); names(.d488) <- c("i", paste0("j", 0:7))
.rt488 <- engine_lire_triangle(.csv488(.d488)$df)
verifier("Export CSV des donnees (#488) : triangle a decimales sur 17 chiffres relu par lire_tableau() puis engine_lire_triangle(), identical()",
         isTRUE(.rt488$ok) && identical(.rt488$triangle, unname(.t488)))
# Lecture du code : corps du downloadHandler de dl_donnees (de son ouverture a
# la prochaine affectation d'une sortie ou a la fin du serveur).
verifier("app.R : le downloadHandler de dl_donnees appelle engine_ecrire_csv() et non write.csv (#488)",
         {
           src <- readLines(.app, warn = FALSE)
           i <- grep("output$dl_donnees <- downloadHandler(", src, fixed = TRUE)
           corps <- if (length(i) == 1L) {
             fin <- grep("^\\s*output\\$|^}", src)
             fin <- fin[fin > i]
             paste(src[i:(if (length(fin)) fin[1] - 1L else length(src))], collapse = "\n")
           } else ""
           grepl("engine_ecrire_csv(", corps, fixed = TRUE) && !grepl("write.csv", corps, fixed = TRUE)
         })

## --- Date de reference du calcul et declarations : lecture du code (#504) ----
# ADR 0019, point 7 : l'application collecte et transmet, la regle date ->
# texte et l'exigence des declarations restent au moteur. Lecture du texte
# et de l'arbre syntaxique d'app.R, sans shiny.
.src504 <- readLines(.app, warn = FALSE, encoding = "UTF-8")
.noms504 <- all.names(parse(.app, keep.source = FALSE))
verifier("app.R : aucune date d'application ni colonne de la table ecrite en dur (ni 2027, ni 2020, ni np_standard) (#504)",
         !any(grepl("2027|2020|np_standard", .src504)))
verifier("app.R : ni Sys.Date(), ni as.Date(), ni dateInput() (date jamais lue a l'horloge ni convertie ; D-S3-5) (#504)",
         !any(c("Sys.Date", "as.Date", "dateInput") %in% .noms504))
.appels504 <- local({
  trouves <- list()
  visiter <- function(e) {
    if (is.call(e)) {
      if (identical(e[[1L]], as.name("run_engine"))) trouves[[length(trouves) + 1L]] <<- e
      arg <- as.list(e)[-1L]
      for (i in seq_along(arg)) if (!identical(arg[[i]], quote(expr = ))) visiter(arg[[i]])
    }
  }
  for (e in as.list(parse(.app, keep.source = FALSE))) visiter(e)
  trouves
})
# Depuis #725, run_engine() n'est appele que par do.call() sur la liste
# d'entrees_panneau(), seule a la construire : aucun argument ne peut lui etre
# transmis sans etre compare. La date et les declarations sont dans la partie
# commune aux deux methodes.
.ast725 <- as.list(parse(.app, keep.source = FALSE))
# do.call() dont le premier argument est la chaine "run_engine" (les autres
# do.call() d'app.R assemblent des tags ou des tables d'affichage).
.doc725 <- Filter(function(e) identical(e[[2]], "run_engine"),
                  unlist(lapply(.ast725, .appels, "do.call")))
.fn725 <- Filter(function(e) identical(e[[2]], as.name("entrees_panneau")),
                 unlist(lapply(.ast725, .appels, "<-")))
verifier("app.R : aucun appel direct de run_engine() ; deux do.call(\"run_engine\", e) sans autre argument, e venant d'entrees_panneau() ; date_reference = date_saisie(), reassurance_np et cdd_qualifiante = declaration_saisie() dans la liste (#504, #725)",
         length(.appels504) == 0L && length(.doc725) == 2L &&
           all(vapply(.doc725, identical, logical(1), quote(do.call("run_engine", e)))) &&
           sum(all.names(parse(.app, keep.source = FALSE)) == "run_engine") == 0L &&
           sum(vapply(unlist(lapply(.ast725, .appels, "<-")), identical, logical(1),
                      quote(e <- entrees_panneau()))) == 1L &&
           length(.fn725) == 1L &&
           local({
             l <- Filter(function(a) !is.null(a$date_reference), .appels(.fn725[[1]], "list"))
             length(l) == 1L && identical(l[[1]]$date_reference, quote(date_saisie())) &&
               identical(l[[1]]$reassurance_np, quote(declaration_saisie("reassurance_np"))) &&
               identical(l[[1]]$cdd_qualifiante, quote(declaration_saisie("cdd_qualifiante")))
           }))

## --- Grille des series et journal (issues #134, #136) -------------------------
if (requireNamespace("shiny", quietly = TRUE)) {
  # Garde de l'apercu a la reinitialisation des series (revue finale de #212,
  # sur le modele de l'import, #183). La session simulee ne renvoie pas la
  # valeur poussee dans le champ T : elle reproduit l'aller-retour du
  # navigateur, pendant lequel le champ vaut encore l'ancien T. Mesure avant
  # correction (14/10/2026) : 12 annees importees, T = 12, puis Reinitialiser
  # : garde NULL, apercu "Profondeur T = 12 superieure au nombre d'annees
  # fournies (8)."
  .bloc_212_garde <- r"---(
## Garde de l'apercu a la reinitialisation des series (issue #212)
d0 <- ea$DONNEES_DEFAUT
testServer(app, {
  do.call(session$setInputs, base)
  session$setInputs(fichier_import = fichier(12)); grille(session, 12)
  session$setInputs(profondeur = 12)
  av <- apercu(output)
  session$setInputs(reinit = 1)
  do.call(session$setInputs, c(setNames(as.list(d0$xt), paste0("x_", 1:8)),
                               setNames(as.list(d0$yt), paste0("y_", 1:8))))
  ap <- apercu(output)
  a("series, T = 12, Reinitialiser : garde posee a 8, apercu non reevalue avec T = 12 sur 8 annees (#212)",
    is.character(av) && !grepl("class=\"err\"", av, fixed = TRUE) &&
      identical(profondeur_import(), 8L) && garde(av, ap) &&
      !grepl("superieure", paste(ap, collapse = ""), fixed = TRUE))
  session$setInputs(profondeur = 8)
  ap <- apercu(output)
  a("series, puis T = 8 : garde levee, apercu reevalue sur 8 annees sans refus (#212)",
    is.null(profondeur_import()) && is.character(ap) && grepl("T = 8 :", ap, fixed = TRUE) &&
      !grepl("class=\"err\"", ap, fixed = TRUE))
})
testServer(app, {
  do.call(session$setInputs, base)
  session$setInputs(reinit = 1)
  a("series, T saisi = 8, Reinitialiser : garde non posee (champ deja aligne) (#212)",
    is.null(profondeur_import()))
  session$setInputs(methode = "reserve2", profondeur = 200)
  session$setInputs(reinit = 2)
  a("reserve no 2, T = 200, Reinitialiser : garde des series non posee (#212)",
    is.null(profondeur_import()) && identical(dim(triangle()), c(40L, 40L)))
})
)---"
  # Virgule decimale des traces base R de l'application (revue finale de
  # #236) : rendu_graphique() sans plotly (ou avec l'option
  # usp.graphiques_base, voir le compte rendu) passe par renderPlot(), qui
  # trace avec OutDec = "," et le restaure. Mesure avant correction
  # (14/10/2026, plotly absent) : OutDec "." pendant le trace, format(0.5)
  # "0.5". Le test pose l'option : la branche base R est controlee, plotly
  # installe ou non (#736).
  .bloc_236_base <- r"---(
## Virgule decimale des traces base R de l'application (issue #236)
vu236 <- NULL
# Trace base R force par l'option usp.graphiques_base (#736) : sans elle,
# rendu_graphique() rend un graphique plotly des que plotly est installe, et la
# virgule n'est pas controlee.
op236 <- options(usp.graphiques_base = TRUE)
app236 <- shinyApp(fluidPage(), function(input, output, session) {
  output$p <- ea$rendu_graphique({
    plot(c(0.5, 1.5))
    vu236 <<- list(OutDec = getOption("OutDec"),
                   graduations = format(graphics::axTicks(2)))
    invisible()
  })
})
od236 <- getOption("OutDec")
testServer(app236, { x236 <<- tryCatch(output$p, error = function(e) e) })
options(op236)
a("rendu_graphique() (base R) : OutDec = \",\" pendant le trace, graduations en virgule, OutDec restaure (#236)",
  identical(getOption("OutDec"), od236) && identical(vu236$OutDec, ",") && is.character(x236$src) &&
    all(grepl("^[0-9]+(,[0-9]+)?$", vu236$graduations)) &&
    any(grepl(",", vu236$graduations, fixed = TRUE)))
# Option usp.graphiques_base (issue #295) : rendu_graphique() rend alors la
# fonction de avec_virgule_decimale() (branche renderPlot) et
# sortie_graphique() un plotOutput, que plotly soit installe ou non.
op295 <- options(usp.graphiques_base = TRUE)
rg295 <- ea$rendu_graphique(plot(1)); so295 <- ea$sortie_graphique("p295")
options(op295)
a("option usp.graphiques_base : rendu_graphique() et sortie_graphique() en base R (#295)",
  identical(body(rg295), body(ea$avec_virgule_decimale(function(...) NULL))) &&
    grepl("shiny-plot-output", as.character(so295), fixed = TRUE))
)---"
  # Notifications de refus (issue #226) : texte fixe d'interface, motif
  # complet dans le bandeau. showNotification() est remplace, dans
  # l'environnement d'app.R, par un releve du texte notifie : la session
  # simulee de shiny n'envoie aucune notification (sendNotification() y est
  # sans effet, shiny 1.8.0). Scenario de l'issue (refus "maximum de
  # vraisemblance non atteint", motif unique de plus de 700 caracteres) et
  # triangle a cellule observee manquante (Calcul non lance, reserve no 2).
  .bloc_226 <- r"---(
## Notifications de refus : texte fixe, motif complet dans le bandeau (issue #226)
notifs226 <- character(0)
assign("showNotification", function(ui, ...) {
  notifs226 <<- c(notifs226, paste(as.character(ui), collapse = "")); invisible("id")
}, envir = ea)
xs226 <- c(98.10, 101.30, 104.20, 102.25, 109.34, 114.64, 118.41, 121.28)
r226 <- run_engine(xs226, 0.7 * xs226, methode = "premium", sigma_standard = 0.1,
                   nature_donnees = "brutes", T = 8, B = 99, alpha = 0.10, seed = 20260831,
                   segment = 1L, annexe = "II", theta_equiv = 0.10,
                   date_reference = DATE_REFERENCE_TESTS)
motif226 <- r226$validation$erreurs
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1, sigma_manuel = TRUE, sigma_std = 0.1)))
  do.call(session$setInputs, c(setNames(as.list(xs226), paste0("x_", 1:8)),
                               setNames(as.list(0.7 * xs226), paste0("y_", 1:8))))
  notifs226 <<- character(0)
  session$setInputs(go = 1)
  bd <- as.character(output$bandeau_refus$html)
  a("scenario de #226 : refus du moteur, un motif de plus de 700 caracteres, sans erreur_r",
    identical(r226$ok, FALSE) && is.null(r226$validation$erreur_r) &&
      length(motif226) == 1L && nchar(motif226) > 700L)
  a("Calcul refuse : notification au texte fixe, seule notification du clic (#226)",
    identical(notifs226, "Calcul refuse : aucun resultat n'est produit (voir le bandeau)."))
  a("Calcul refuse : motif complet du moteur dans le bandeau (#226)",
    is.null(resultat()) && grepl(ea$TITRE_REFUSE, bd, fixed = TRUE) &&
      grepl(htmltools::htmlEscape(motif226), bd, fixed = TRUE))
  session$setInputs(methode = "reserve2", reinit = 2)
  tr <- triangle(); k <- which(!is.na(tr), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  session$setInputs(c_1_1 = NA)
  mv <- mw_valider_triangle(lire_triangle(), segment = 1L, annexe = "II")$erreurs
  notifs226 <<- character(0)
  session$setInputs(go = 2)
  bd <- as.character(output$bandeau_refus$html)
  a("Calcul non lance (reserve no 2) : notification au texte fixe (#226)",
    identical(notifs226, "Calcul non lance : aucun resultat n'est produit (voir le bandeau)."))
  a("Calcul non lance (reserve no 2) : motif du moteur dans le bandeau (#226)",
    identical(mv, "Cellule observee manquante : annee d'accident i = 1, annee de developpement j = 1.") &&
      grepl(ea$TITRE_NON_LANCE, bd, fixed = TRUE) && grepl(htmltools::htmlEscape(mv), bd, fixed = TRUE))
})
# Plafond de six motifs leve, notification lognormale au texte fixe (issue
# #287, option (a)) : valeurs hors domaine (1e60, -1), une valeur manquante,
# nature non declaree et marge theta vide donnent sept motifs (mesure du
# 17/10/2026, engine_valider_serie_retenue() : 7 motifs, 1 204 caracteres).
x287 <- c(1e60, -1, 104.20, 102.25, NA, 114.64, 118.41, 121.28)
y287 <- c(68.67, 70.91, -1, 1e60, 76.54, 80.25, 82.89, 84.90)
m287 <- engine_valider_serie_retenue(x287, y287, T = 8, theta_equiv = NA, delta_equiv = NULL,
                                     methode = "premium", nature_donnees = NULL,
                                     segment = 1L, annexe = "II")$validation$erreurs
testServer(app, {
  do.call(session$setInputs, modifyList(base[names(base) != "nature_donnees"],
                                        list(reinit = 1, theta_equiv = NA)))
  do.call(session$setInputs, c(setNames(as.list(x287), paste0("x_", 1:8)),
                               setNames(as.list(y287), paste0("y_", 1:8))))
  ap <- as.character(output$validation_live$html)
  notifs226 <<- character(0)
  session$setInputs(go = 1)
  bd <- as.character(output$bandeau_refus$html)
  tous <- function(h) all(vapply(m287, function(m) grepl(htmltools::htmlEscape(m), h, fixed = TRUE),
                                 logical(1)))
  a("scenario de #287 : sept motifs du moteur avant le calcul",
    length(m287) == 7L && is.null(input$nature_donnees))
  a("Calcul non lance (methodes lognormales) : notification au texte fixe (#287)",
    identical(notifs226, "Calcul non lance : aucun resultat n'est produit (voir le bandeau)."))
  a("Calcul non lance (methodes lognormales) : les sept motifs dans le bandeau et dans l'apercu (#287)",
    is.null(resultat()) && grepl(ea$TITRE_NON_LANCE, bd, fixed = TRUE) && tous(bd) && tous(ap))
})
rm("showNotification", envir = ea)
)---"
  # Personnalisation de l'onglet Tests et nouveau calcul (issue #380, decision
  # du mainteneur du 27/10/2026 : personnalisation gardee ligne par ligne,
  # cle (famille, test, base)). Le navigateur est simule : le panneau rendu
  # (output$panneau_personnalisation) est relu et ses cases sont
  # renvoyees au serveur ; les entrees du rendu precedent restent dans
  # input, comme dans le navigateur. Mesure avant correction (27/10/2026,
  # testServer, shiny 1.8.0) : S0 et S1 echouent (entrees g_test_k lues par
  # indice sur la nouvelle table).
  .bloc_380 <- r"---(
## Personnalisation de l'onglet Tests et nouveau calcul (issue #380)
panneau <- function(output) {
  h <- as.character(output$panneau_personnalisation$html)
  ch <- strsplit(h, '<div class="row">', fixed = TRUE)[[1]][-1]
  boite <- sub('(?s).*?(<input id="g_test_[^>]*>).*', "\\1", ch, perl = TRUE)
  data.frame(id = sub('^<input id="([^"]*)".*', "\\1", boite),
             garde = grepl('checked="checked"', boite, fixed = TRUE),
             texte = sub('(?s).*?padding-top:6px">([^<]*).*', "\\1", ch, perl = TRUE),
             stringsAsFactors = FALSE)
}
envoyer <- function(session, output) {
  p <- panneau(output)
  do.call(session$setInputs, setNames(as.list(p$garde), p$id))
  p
}
tri380 <- function(session, tr) {
  k <- which(!is.na(tr), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
}
# Bascule en reserve no 2, comme la session cloud et le navigateur : grille du
# triangle relue avant le calcul.
vers_reserve2 <- function(session, triangle, go) {
  session$setInputs(methode = "reserve2", reinit = go)
  tri380(session, triangle())
  session$setInputs(go = go)
}
d380 <- ea$DONNEES_DEFAUT
saisie380 <- c(setNames(as.list(d380$xt), paste0("x_", seq_len(nrow(d380)))),
               setNames(as.list(d380$yt), paste0("y_", seq_len(nrow(d380)))))
# S0 : aucune action de l'utilisateur, panneau affiche une fois.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  n1 <- nrow(TB()); tb1 <- TB()
  vers_reserve2(session, triangle, 2)
  p2 <- envoyer(session, output)
  def <- selection_defaut(TB())
  a("S0 : premium (54 lignes depuis #48) puis reserve no 2 (25 lignes), aucune case touchee : selection par defaut de reserve no 2 (#380)",
    n1 == 54L && nrow(TB()) == 25L && identical(sel_courante(), def) &&
      sum(p2$garde) == sum(def$garde) && nrow(p2) == 25L)
  a("S0 : cle de ligne (famille, test, base) unique sur premium et sur reserve no 2 (#380)",
    !anyDuplicated(paste(TB()$famille, TB()$test, TB()$base)) &&
      !anyDuplicated(paste(tb1$famille, tb1$test, tb1$base)))
})
# S1 : case Pitman decochee en premium, puis reserve no 2.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  i <- grep("Pitman", p1$texte)
  tb1 <- TB()
  l1 <- which(grepl("Pitman", tb1$test))
  do.call(session$setInputs, setNames(list(FALSE), p1$id[i]))
  a("S1 : la case Pitman decochee en premium est prise en compte (#380)",
    length(i) == 1L && length(l1) == 1L && !sel_courante()$garde[l1] &&
      sum(!sel_courante()$garde) == sum(!selection_defaut(tb1)$garde) + 1L)
  vers_reserve2(session, triangle, 2)
  p2 <- envoyer(session, output)
  def <- selection_defaut(TB())
  m1 <- which(grepl("p de famille", TB()$test) & grepl("^M1", TB()$famille))
  a("S1 : reserve no 2 apres Pitman decochee en premium : aucune ligne decochee a tort, selection par defaut (#380)",
    identical(sel_courante(), def) && sum(p2$garde) == sum(def$garde))
  a("S1 : p de famille de M1 (lecture conjointe) reste cochee (#380)",
    length(m1) == 1L && sel_courante()$garde[m1])
  # La ligne Pitman n'existait pas au calcul intermediaire : retour en premium
  # a son defaut, sans reprendre la valeur perimee du rendu d'origine.
  session$setInputs(methode = "premium", reinit = 3)
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 3)
  p3 <- envoyer(session, output)
  a("S1 : retour en premium, la ligne Pitman absente du calcul intermediaire reprend son defaut (#380)",
    identical(sel_courante(), selection_defaut(TB())) && sum(p3$garde) == sum(selection_defaut(TB())$garde))
})
# S2 : relance de la meme methode, personnalisation gardee ligne par ligne.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  i <- grep("Pitman", p1$texte); l <- which(grepl("Pitman", TB()$test))
  do.call(session$setInputs, setNames(list(FALSE), p1$id[i]))
  session$setInputs(go = 2)
  p2 <- envoyer(session, output)
  def <- selection_defaut(TB()); s <- sel_courante()
  a("S2 : relance de meme methode, la ligne decochee reste decochee (#380)",
    length(l) == 1L && !s$garde[l] && !p2$garde[grep("Pitman", p2$texte)])
  a("S2 : relance de meme methode, les autres lignes restent a leur defaut (#380)",
    identical(s$garde[-l], def$garde[-l]) && identical(names(s), c("cle", "garde")) &&
      sum(p2$garde) == sum(def$garde) - 1L)
})
# Panneau stable et une case par ligne (#724).
lignes_rendues <- function(output)
  length(gregexpr("<tr><td>", as.character(output$tests_par_hypothese$html), fixed = TRUE)[[1]])
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  h0 <- as.character(output$panneau_personnalisation$html)
  tb1 <- TB()
  a("panneau : une case par ligne, aucune entree de base (ni b_test_ ni bouton radio), base rappelee en texte (#724)",
    nrow(p1) == 54L && !grepl("b_test_", h0, fixed = TRUE) && !grepl('type="radio"', h0, fixed = TRUE) &&
      identical(vapply(c("base unique", "z_t", "ratios"), function(m)
        length(regmatches(h0, gregexpr(paste0('padding-top:6px">', m, "</div>"), h0, fixed = TRUE))[[1]]),
        integer(1), USE.NAMES = FALSE), c(sum(tb1$base == "commun"), sum(tb1$base == "z"), sum(tb1$base == "r"))) &&
      sum(tb1$base == "r") > 0L)
  i <- which(p1$garde)[1:2]
  do.call(session$setInputs, setNames(list(FALSE), p1$id[i[1]]))
  h1 <- as.character(output$panneau_personnalisation$html)
  a("panneau : une case decochee change la selection sans changer le HTML du panneau (#724)",
    !sel_courante()$garde[i[1]] && identical(h1, h0))
  do.call(session$setInputs, setNames(list(FALSE), p1$id[i[2]]))
  h2 <- as.character(output$panneau_personnalisation$html)
  def <- selection_defaut(tb1)
  a("panneau : deux cases decochees dans deux flushs successifs sont toutes deux decochees, les autres au defaut, panneau inchange (#724)",
    !any(sel_courante()$garde[i]) && identical(sel_courante()$garde[-i], def$garde[-i]) &&
      identical(h2, h0) && lignes_rendues(output) == sum(def$garde) - 2L)
  session$setInputs(sel_tout = 1)
  a("Tout conserver : 54 cases cochees, 54 lignes retenues et 54 rendues dans l'onglet Tests (#724)",
    nrow(panneau(output)) == 54L && all(panneau(output)$garde) &&
      sum(filtrer_selection(TB(), sel_courante())) == 54L && lignes_rendues(output) == 54L)
})
# C1 : les trois boutons de l'onglet Personnalisation. Clic, puis relecture du
# panneau rendu (le navigateur renvoie ses cases). Avant correction, les cases
# du rendu precedent etaient relues dans le meme flush et defaisaient le clic.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  def <- selection_defaut(TB())
  envoyer(session, output)
  session$setInputs(sel_rien = 1)
  pr <- envoyer(session, output)
  a("bouton Tout retirer : aucune ligne conservee, panneau et selection (#380)",
    !any(sel_courante()$garde) && !any(pr$garde) && nrow(pr) == 54L)
  session$setInputs(sel_tout = 1)
  pt <- envoyer(session, output)
  a("bouton Tout conserver : toutes les lignes conservees, panneau et selection (#380)",
    all(sel_courante()$garde) && all(pt$garde) && nrow(pt) == 54L)
  do.call(session$setInputs, setNames(list(FALSE), pt$id[grep("Pitman", pt$texte)]))
  session$setInputs(sel_defaut = 1)
  pd <- envoyer(session, output)
  a("bouton Retablir la selection par defaut : selection par defaut, panneau et selection (#380)",
    identical(sel_courante(), def) && sum(pd$garde) == sum(def$garde) && is.null(selection()))
})
# C2 : un calcul refuse entre deux calculs valides ne remet pas la
# personnalisation a zero (marge theta vide : refus du moteur avant le calcul).
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  l <- which(grepl("Pitman", TB()$test))
  do.call(session$setInputs, setNames(list(FALSE), p1$id[grep("Pitman", p1$texte)]))
  session$setInputs(theta_equiv = NA, go = 2)
  refuse <- is.null(resultat())
  session$setInputs(theta_equiv = 0.10, go = 3)
  p3 <- envoyer(session, output)
  def <- selection_defaut(TB()); s <- sel_courante()
  a("calcul refuse entre deux calculs valides : la ligne decochee reste decochee, les autres au defaut (#380)",
    refuse && isTRUE(resultat()$ok) && length(l) == 1L && !s$garde[l] &&
      identical(s$garde[-l], def$garde[-l]) && sum(p3$garde) == sum(def$garde) - 1L)
})
# C3 : "Tout conserver" et "Tout retirer" apres un calcul refuse (resultat()
# NULL, TB() indisponible) : avant correction, req(resultat()) perdait le clic,
# alors que "Retablir" s'appliquait.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  l <- which(grepl("Pitman", TB()$test))
  do.call(session$setInputs, setNames(list(FALSE), p1$id[grep("Pitman", p1$texte)]))
  session$setInputs(theta_equiv = NA, go = 2)
  refuse <- is.null(resultat())
  txt <- as.character(output$panneau_personnalisation$html)
  session$setInputs(sel_tout = 1)
  garde_tout <- all(selection()$garde)
  session$setInputs(theta_equiv = 0.10, go = 3)
  p3 <- envoyer(session, output)
  a("Tout conserver apres un calcul refuse : la ligne Pitman decochee est cochee au calcul suivant, panneau et selection (#380)",
    refuse && garde_tout && isTRUE(resultat()$ok) && all(sel_courante()$garde) && all(p3$garde) &&
      nrow(p3) == 54L)
  a("panneau de personnalisation apres un calcul refuse : texte explicatif, aucune case (#380)",
    grepl("Aucun resultat de calcul", txt, fixed = TRUE) && !grepl("g_test_", txt, fixed = TRUE))
  session$setInputs(theta_equiv = NA, go = 4)
  refuse2 <- is.null(resultat())
  session$setInputs(sel_rien = 1)
  garde_rien <- !any(selection()$garde)
  session$setInputs(theta_equiv = 0.10, go = 5)
  p5 <- envoyer(session, output)
  a("Tout retirer apres un calcul refuse : aucune ligne conservee au calcul suivant (#380)",
    refuse2 && garde_rien && isTRUE(resultat()$ok) && !any(sel_courante()$garde) && !any(p5$garde))
})
# C3 bis : sans personnalisation avant le refus (selection NULL), le clic part du
# defaut de la table du dernier calcul abouti ; sans calcul abouti, rien ne change.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie380)
  session$setInputs(sel_rien = 1)
  vide <- is.null(selection())
  session$setInputs(go = 1)
  p1 <- envoyer(session, output)
  def <- selection_defaut(TB())
  session$setInputs(theta_equiv = NA, go = 2)
  session$setInputs(sel_rien = 2)
  garde_rien <- !is.null(selection()) && !any(selection()$garde)
  session$setInputs(theta_equiv = 0.10, go = 3)
  p3 <- envoyer(session, output)
  a("Tout retirer sans calcul abouti : sans effet ; apres un refus sans personnalisation : part du defaut du dernier calcul (#380)",
    vide && garde_rien && isTRUE(resultat()$ok) && !any(sel_courante()$garde) && !any(p3$garde) &&
      sum(p1$garde) == sum(def$garde))
})
)---"
  # Exports des donnees (issue #488) : output$dl_donnees (CSV) et
  # output$dl_donnees_xlsx telecharges en testServer (chemin du fichier
  # ecrit), relus comme a l'import ; valeurs identical() a la saisie.
  .bloc_488 <- r"---(
## Exports des donnees relus au bit (issue #488)
g488 <- c(0.1, 1/3, 2001, 1e-300, 1.7976931348623157e308, 0.1 + 0.2, 5e-324, 7)
relire488 <- function(f, xlsx) ea$lire_tableau(f, xlsx)$df
# Export xlsx saute, et signale dans le libelle, sans paquet ni commande zip
# (meme nombre d'assertions dans les deux cas).
xlsx488 <- requireNamespace("zip", quietly = TRUE) || nzchar(Sys.which("zip"))
saut488 <- if (xlsx488) "" else " ; xlsx saute (ni paquet ni commande zip)"
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, c(setNames(as.list(g488), paste0("x_", 1:8)),
                               setNames(as.list(rev(g488)), paste0("y_", 1:8))))
  sa <- lire_saisie()
  rc <- engine_lire_donnees_csv(relire488(output$dl_donnees, FALSE))
  ok_x <- !xlsx488 || {
    rx <- engine_lire_donnees_csv(relire488(output$dl_donnees_xlsx, TRUE))
    identical(rx$xt, sa$xt) && identical(rx$yt, sa$yt)
  }
  a(paste0("export des series (CSV et xlsx) : saisie a 17 chiffres (1/3, 0.1+0.2, 1e-300, 1.7976931348623157e308, 5e-324) relue identical() (#488)", saut488),
    identical(sa$xt, g488) && identical(sa$yt, rev(g488)) &&
      identical(rc$xt, sa$xt) && identical(rc$yt, sa$yt) && ok_x)
  session$setInputs(methode = "reserve2")
  session$setInputs(reinit = 2)
  t488 <- ea$triangle_defaut(8) * pi / 3
  cel <- list()
  for (i in 0:7) for (j in 0:(7 - i)) cel[[paste0("c_", i, "_", j)]] <- t488[i + 1, j + 1]
  do.call(session$setInputs, cel)
  m <- lire_triangle()
  tc <- engine_lire_triangle(relire488(output$dl_donnees, FALSE))
  ok_x <- !xlsx488 || {
    tx <- engine_lire_triangle(relire488(output$dl_donnees_xlsx, TRUE))
    isTRUE(tx$ok) && identical(tx$triangle, m)
  }
  a(paste0("export du triangle (CSV et xlsx) : cellules a 17 chiffres relues identical() par engine_lire_triangle() (#488)", saut488),
    identical(m, unname(t488)) && isTRUE(tc$ok) && identical(tc$triangle, m) && ok_x)
})
)---"
  # Date de reference du calcul et declarations (issue #504, ADR 0019,
  # point 7) : champ de texte vide au demarrage, choix sans preselection ;
  # collecte (date_saisie(), declaration_saisie()) et transmission par les
  # deux appels de run_engine() ; refus du moteur relaye sans erreur R ;
  # bloc Etat lu dans res$metadata. Les scenarios qui attendent un calcul
  # abouti saisissent la date (base, DATE_REFERENCE_TESTS), comme tous ceux
  # de ce script : le commit (b3) de la fiche S3 rend la date obligatoire.
  .bloc_504 <- r"---(
## Date de reference du calcul et declarations (issue #504, ADR 0019)
ui504 <- paste(as.character(ea$ui), collapse = "")
radios504 <- function(nom) regmatches(ui504, gregexpr(sprintf('<input type="radio" name="%s"[^>]*>', nom),
                                                      ui504))[[1]]
a("panneau : champ de texte date_reference vide au demarrage, sans composant de date (#504, D-S3-5)",
  grepl('<input id="date_reference" type="text"[^>]* value=""', ui504) &&
    !grepl("shiny-date-input", ui504, fixed = TRUE))
a("panneau : declarations reassurance_np et cdd_qualifiante, deux choix chacune, sans preselection (#504)",
  length(radios504("reassurance_np")) == 2L && length(radios504("cdd_qualifiante")) == 2L &&
    !any(grepl("checked", c(radios504("reassurance_np"), radios504("cdd_qualifiante")), fixed = TRUE)))
d504 <- ea$DONNEES_DEFAUT
saisie504 <- c(setNames(as.list(d504$xt), paste0("x_", seq_len(nrow(d504)))),
               setNames(as.list(d504$yt), paste0("y_", seq_len(nrow(d504)))))
tri504 <- ea$triangle_defaut(8)
k504 <- which(row(tri504) + col(tri504) <= 9L, arr.ind = TRUE)
saisie_tri504 <- setNames(as.list(tri504[k504]), sprintf("c_%d_%d", k504[, 1] - 1L, k504[, 2] - 1L))
etat504 <- function(output) as.character(output$etat$html)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie504)
  a("demarrage : aucune declaration choisie, transmises comme non declarees (NULL) (#504)",
    is.null(declaration_saisie("reassurance_np")) && is.null(declaration_saisie("cdd_qualifiante")))
  # Primes : reassurance NP declaree "oui" ; la CDD, non affichee pour cette
  # methode, n'est pas transmise meme si un choix y est reste.
  session$setInputs(reassurance_np = "oui", cdd_qualifiante = "non", go = 1)
  r <- resultat()
  a("primes : date saisie et reassurance NP \"oui\" transmises (metadata), CDD non affichee non transmise (NA) (#504)",
    isTRUE(r$ok) && identical(r$metadata$date_reference, DATE_REFERENCE_TESTS) &&
      identical(r$metadata$reassurance_np, TRUE) && identical(r$metadata$cdd_qualifiante, NA))
  et <- etat504(output)
  a("bloc Etat : date de reference et texte applicable du resultat, lus dans res$metadata (#504)",
    grepl(paste0("<b>Date de reference</b> = ", r$metadata$date_reference), et, fixed = TRUE) &&
      grepl(paste0("<b>Texte applicable</b> = ", r$metadata$texte_applicable), et, fixed = TRUE) &&
      identical(r$metadata$texte_applicable, "2019/981"))
  session$setInputs(reassurance_np = "non", go = 2)
  a("primes : reassurance NP \"non\" transmise FALSE (#504)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$reassurance_np, FALSE))
  # Reserve no 1 (second appel de run_engine()) : CDD transmise, reassurance
  # NP non affichee non transmise.
  session$setInputs(methode = "reserve1", cdd_qualifiante = "oui"); session$setInputs(go = 3)
  r1 <- resultat()
  a("reserve no 1 : CDD \"oui\" transmise TRUE, reassurance NP non transmise (NA), date transmise (#504)",
    isTRUE(r1$ok) && identical(r1$metadata$cdd_qualifiante, TRUE) &&
      identical(r1$metadata$reassurance_np, NA) &&
      identical(r1$metadata$date_reference, DATE_REFERENCE_TESTS))
  # Reserve no 2 (premier appel de run_engine()).
  session$setInputs(methode = "reserve2", reinit = 2)
  do.call(session$setInputs, saisie_tri504)
  session$setInputs(cdd_qualifiante = "non", go = 4)
  r2 <- resultat()
  a("reserve no 2 : date et CDD \"non\" transmises (metadata), reassurance NP non transmise (NA) (#504)",
    isTRUE(r2$ok) && identical(r2$metadata$date_reference, DATE_REFERENCE_TESTS) &&
      identical(r2$metadata$cdd_qualifiante, FALSE) && identical(r2$metadata$reassurance_np, NA))
  # Date non recevable (jour inexistant) : refus du moteur relaye, sans
  # erreur R, par le premier appel.
  session$setInputs(date_reference = "2026-02-30", go = 5)
  ref <- dernier_refus()
  a("reserve no 2, date non recevable \"2026-02-30\" transmise telle quelle : refus du moteur relaye (titre des refus, motif en tete nommant date_reference), aucun resultat, sans erreur R (#504)",
    identical(date_saisie(), "2026-02-30") && is.null(resultat()) &&
      identical(ref$titre, ea$TITRE_REFUSE) &&
      grepl("(date_reference = \"2026-02-30\")", ref$motifs[1], fixed = TRUE))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie504)
  # Saisie entouree de blancs : transmise sans conversion, refusee par le
  # moteur (second appel de run_engine()).
  session$setInputs(date_reference = " 2026-12-31", go = 1)
  ref <- dernier_refus()
  a("primes, date \" 2026-12-31\" (blanc en tete) transmise sans conversion : refus du moteur relaye, motif en tete nommant date_reference, sans erreur R (#504)",
    identical(date_saisie(), " 2026-12-31") && is.null(resultat()) &&
      identical(ref$titre, ea$TITRE_REFUSE) &&
      grepl("(date_reference = \" 2026-12-31\")", ref$motifs[1], fixed = TRUE))
  # Champ vide : "non declaree" (NULL), jamais "" ni la date du jour. Le
  # moteur refuse l'absence (date obligatoire, commit (b3) de la fiche S3) ;
  # l'application relaie ses motifs tels quels (lus au moteur, jamais
  # recomposes ici).
  session$setInputs(date_reference = "", go = 2)
  dv <- engine_valider_declarations("premium", 1L, "II", "brutes", NULL)
  ref <- dernier_refus()
  a("primes, champ de date vide : transmis comme non declare (NULL), sans erreur R ; refus du moteur (date obligatoire) relaye tel quel, motif en tete nommant date_reference, aucun resultat (#504)",
    is.null(date_saisie()) && !isTRUE(dv$ok) && is.null(resultat()) &&
      identical(ref$titre, ea$TITRE_REFUSE) && identical(ref$motifs, dv$erreurs) &&
      grepl("date_reference", ref$motifs[1], fixed = TRUE))
})
# Motifs d'avant clic (commit (d2) de S3, ADR 0019, point 7) : ceux
# d'engine_valider_declarations(), appelee telle quelle (motifs_declarations()),
# en tete de l'apercu et des deux refus "non lance". Le champ de date n'est
# pas saisi : au demarrage, le navigateur n'a encore rien envoye (NULL).
apercu504 <- function(output) tryCatch(as.character(output$validation_live$html),
                                       error = function(e) e)
# Position du motif m (rendu en <li>) dans l'apercu, -1 s'il en est absent.
pos504 <- function(ap, m) regexpr(as.character(tags$li(m)), ap, fixed = TRUE)[1]
# Elements <li> du bloc des refus de l'apercu (div class="err"), dans l'ordre.
err504 <- function(ap) {
  bloc <- regmatches(ap, regexpr('(?s)<div class="err">.*?</div>', ap, perl = TRUE))
  if (!length(bloc)) character(0) else regmatches(bloc, gregexpr("(?s)<li>.*?</li>", bloc, perl = TRUE))[[1]]
}
base504 <- base[names(base) != "date_reference"]
testServer(app, {
  do.call(session$setInputs, c(base504, list(reinit = 1)))
  do.call(session$setInputs, saisie504)
  dv <- engine_valider_declarations("premium", 1L, "II", "brutes", NULL)$erreurs
  ap <- apercu504(output)
  a("avant clic, champ de date vide au demarrage : motif d'engine_valider_declarations() tel quel, nommant date_reference, seul refus de l'apercu (donnees par defaut valides) (#504, (d2))",
    length(dv) == 1L && grepl("date_reference", dv, fixed = TRUE) &&
      identical(motifs_declarations(), dv) && is.character(ap) &&
      grepl(paste0("<b>", ea$TITRE_APERCU_REFUS, "</b>"), ap, fixed = TRUE) &&
      identical(err504(ap), as.character(tags$li(dv))) &&
      !grepl("Donnees valides.", ap, fixed = TRUE))
  session$setInputs(date_reference = "")
  a("avant clic, champ de date \"\" : memes motifs que sans saisie (non declaree) (#504, (d2))",
    identical(motifs_declarations(), dv) && pos504(apercu504(output), dv) > 0L)
  session$setInputs(date_reference = "2026-13-01")
  dm <- engine_valider_declarations("premium", 1L, "II", "brutes", "2026-13-01")$erreurs
  a("avant clic, date mal formee \"2026-13-01\" : motif du moteur nommant date_reference, dans l'apercu (#504, (d2))",
    identical(motifs_declarations(), dm) && length(dm) == 1L &&
      grepl("(date_reference = \"2026-13-01\")", dm, fixed = TRUE) &&
      pos504(apercu504(output), dm) > 0L)
  session$setInputs(date_reference = DATE_REFERENCE_TESTS)
  ap <- apercu504(output)
  a("avant clic, date valide : aucun motif de date ni de declaration, aucun refus dans l'apercu (#504, (d2))",
    identical(motifs_declarations(), character(0)) && is.character(ap) &&
      !grepl("class=\"err\"", ap, fixed = TRUE) && !grepl("date_reference", ap, fixed = TRUE))
  # Gardes : le moteur leve stop() pour une methode, une annexe ou un segment
  # hors de son domaine ; l'apercu n'affiche aucune erreur R.
  session$setInputs(date_reference = "", methode = "inconnue")
  ap <- apercu504(output)
  a("avant clic, methode hors des choix du panneau : aucun motif, apercu rendu sans erreur R (#504, (d2))",
    identical(motifs_declarations(), character(0)) && is.character(ap))
  session$setInputs(methode = "premium", segment = "II-99")
  ap <- apercu504(output)
  a("avant clic, segment hors de l'annexe : motif de date du moteur, apercu rendu sans erreur R (#504, (d2))",
    identical(motifs_declarations(), dv) && is.character(ap) && pos504(ap, dv) > 0L)
  session$setInputs(annexe = "XX", segment = "XX-1")
  ap <- apercu504(output)
  a("avant clic, annexe inconnue : motif de date du moteur, apercu rendu sans erreur R (#504, (d2))",
    identical(motifs_declarations(), dv) && is.character(ap) && pos504(ap, dv) > 0L)
  # Refus "non lance" (series) : motifs de la date en tete, puis ceux des
  # donnees, dans l'ordre du moteur.
  session$setInputs(annexe = "II", segment = "II-1", x_1 = -5, go = 1)
  ref <- dernier_refus()
  vd <- engine_valider_serie_retenue(replace(d504$xt, 1L, -5), d504$yt, T = 8,
                                     methode = "premium", nature_donnees = "brutes",
                                     segment = 1L, annexe = "II")$validation
  a("clic, series non valides et date vide : refus \"non lance\", motif de date en tete puis motifs des donnees (#504, (d2))",
    identical(ref$titre, ea$TITRE_NON_LANCE) && is.null(resultat()) && !isTRUE(vd$ok) &&
      identical(ref$motifs, c(dv, vd$erreurs)))
  # Reserve no 2 : apercu et refus "non lance" (triangle), memes motifs.
  session$setInputs(methode = "reserve2", reinit = 2)
  do.call(session$setInputs, saisie_tri504)
  dv2 <- engine_valider_declarations("reserve2", 1L, "II", NULL, NULL)$erreurs
  a("avant clic, reserve no 2, champ de date vide : motif du moteur dans l'apercu du triangle (#504, (d2))",
    identical(motifs_declarations(), dv2) && pos504(apercu504(output), dv2) > 0L)
  session$setInputs(c_1_1 = NA, go = 2)
  ref <- dernier_refus()
  vt <- mw_valider_triangle(lire_triangle(), segment = 1L, annexe = "II")
  a("clic, triangle non valide et date vide : refus \"non lance\", motif de date en tete puis motifs du triangle (#504, (d2))",
    identical(ref$titre, ea$TITRE_NON_LANCE) && is.null(resultat()) && !isTRUE(vt$ok) &&
      identical(ref$motifs, c(dv2, vt$erreurs)))
})
)---"
  .script <- tempfile(fileext = ".R")
  writeLines(c(
    'suppressMessages(library(shiny))',
    sprintf('DATE_REFERENCE_TESTS <- %s', deparse(DATE_REFERENCE_TESTS)),
    'ea <- new.env(); app <- source("app.R", local = ea)$value',
    '# Navigateur simule (issue #637) : apres chaque setInputs() qui ne fixe pas',
    '# lui-meme le champ cache de version, la grille courante est tenue pour',
    '# liee (champ de version mis a version_grille(), puis un cycle), comme le',
    '# supposaient les blocs anterieurs a #637, ou la grille etait relue',
    '# aussitot. Les blocs de #637 posent liaison_auto <- FALSE pour exercer la',
    '# fenetre ou la grille n\'est pas encore liee.',
    'liaison_auto <- TRUE',
    'shiny:::MockShinySession$set("public", "setInputs_brut",',
    '                             shiny:::MockShinySession$public_methods$setInputs, overwrite = TRUE)',
    'shiny:::MockShinySession$set("public", "setInputs", overwrite = TRUE, function(...) {',
    '  noms <- names(rlang::dots_list(..., .homonyms = "error"))',
    '  self$setInputs_brut(...)',
    '  champ <- get("ea", envir = globalenv())$CHAMP_VERSION_GRILLE',
    '  if (isTRUE(get("liaison_auto", envir = globalenv())) && is.character(champ) && !(champ %in% noms) &&',
    '      is.function(self$env$version_grille)) {',
    '    v <- shiny::isolate(self$env$version_grille())',
    '    if (!identical(shiny::isolate(self$input[[champ]]), v)) do.call(self$setInputs_brut, setNames(list(v), champ))',
    '  }',
    '  invisible()',
    '})',
    'a <- function(nom, ok) cat(sprintf("ASSERT\\t%s\\t%s\\n", nom, isTRUE(ok)))',
    'xt <- c(98.10, 101.30, 104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)',
    'yt <- c(71.05,  66.40,  68.97,  76.76,  83.49,  95.38,  88.96,  70.22,  78.89, 117.37)',
    'testServer(app, {',
    '  session$setInputs(annexe = "II", segment = "II-1", sigma_manuel = FALSE, B = 99,',
    '                    alpha = 0.10, seed = 20260831, delta_apriori = FALSE,',
    '                    theta_equiv = 0.10, methode = "premium", nature_donnees = "brutes",',
    '                    profondeur = 8, date_reference = DATE_REFERENCE_TESTS, reinit = 1)',
    '  a("reinitialisation : 8 annees du jeu par defaut", identical(donnees(), ea$DONNEES_DEFAUT))',
    '  session$setInputs(profondeur = 6)',
    '  a("T = 6 : la grille garde ses 8 annees (#134)", identical(donnees(), ea$DONNEES_DEFAUT))',
    '  session$setInputs(profondeur = 8, ajouter_annee = 1)',
    '  session$setInputs(ajouter_annee = 2)',
    '  a("deux ajouts : 10 lignes, les 2 dernieres vides", nrow(donnees()) == 10L &&',
    '    all(is.na(donnees()$xt[9:10])) && identical(donnees()$t, 1:10))',
    '  do.call(session$setInputs, c(setNames(as.list(xt), paste0("x_", 1:10)),',
    '                               setNames(as.list(yt), paste0("y_", 1:10))))',
    '  session$setInputs(go = 1)',
    '  r <- resultat()',
    '  a("n = 10, T = 8 : metadata$n_fournies = 10, metadata$T = 8 (#134)",',
    '    isTRUE(r$ok) && identical(as.integer(r$metadata$n_fournies), 10L) &&',
    '      identical(as.integer(r$metadata$T), 8L))',
    '  a("n = 10, T = 8 : le moteur retient les 8 annees les plus recentes",',
    '    identical(r$donnees$xt, xt[3:10]) && identical(r$donnees$yt, yt[3:10]))',
    '  session$setInputs(vue_tests = "detail")',
    '  dt <- as.character(output$tests_par_hypothese$html)',
    '  # Regle de repli de #517 : le rendu replie si et seulement si',
    '  # .commentaire_replie() replie un texte de la vue, et chaque cellule',
    '  # (Motif / commentaire, H0, H1) est rendue telle que la regle la produit :',
    '  # un repli absent ou mal place change la cellule et fait echouer le test.',
    '  # Lignes affichees : selection courante de l\'onglet (filtrer_selection).',
    '  tb_aff <- TB(); tb_aff <- tb_aff[filtrer_selection(tb_aff, sel_courante()), , drop = FALSE]',
    '  cel_att <- unlist(table_detail_groupe(tb_aff, replier = TRUE)[c("Motif / commentaire", "H0", "H1")])',
    '  attendu_repli <- any(startsWith(cel_att, "<details class=\'com\'>"))',
    '  a("vue Detail : repli present si et seulement si la regle de repli replie un texte de la vue (#178, #517)",',
    '    identical(grepl("<details class=\'com\'><summary>", dt, fixed = TRUE), attendu_repli))',
    '  a("vue Detail : chaque cellule de commentaire, H0 et H1 des lignes affichees rendue comme la regle de repli la produit (#517)",',
    '    length(cel_att) > 0L && all(vapply(unname(cel_att), grepl, NA, x = dt, fixed = TRUE)))',
    '  a("vue Detail : tableau dans le cadre defilant defil-detail (hauteur bornee, defilement dans les deux sens, en-tete colle, #525), largeur minimale de la colonne Motif / commentaire, colonne Fonction (#517, #178)",',
    '    grepl("<div class=\\"defil-detail\\"><table class=\'table table-condensed data\'>", dt, fixed = TRUE) &&',
    '    grepl(paste0("<th style=\'min-width:", LARGEURS_DETAIL[["Motif / commentaire"]], "px\'>Motif / commentaire</th>"), dt, fixed = TRUE) &&',
    '      grepl("<th>Fonction</th>", dt, fixed = TRUE) && grepl("<code>test_intercept</code>", dt, fixed = TRUE))',
    '  a("vue Detail : Verdict, Statistique, p retenue et Nature apres Test et Type, le badge du verdict et la p retenue de chaque ligne affichee (#584)",',
    '    grepl("<th>Test</th><th>Verdict</th><th>Type</th><th>Statistique</th><th>p retenue</th><th>Nature</th><th>H0</th>", dt, fixed = TRUE) &&',
    '      all(vapply(unique(tb_aff$verdict), function(v) grepl(badge_verdict(v), dt, fixed = TRUE), NA)) &&',
    '      all(vapply(unique(fmt_p(tb_aff$p_retenue[is.finite(tb_aff$p_retenue)])), function(p) grepl(paste0("<td>", p, "</td>"), dt, fixed = TRUE), NA)) &&',
    '      any(is.finite(tb_aff$p_retenue)))',
    '  a("interface : regles d impression de la vue Detail (CSS_IMPRESSION_DETAIL) dans la feuille de style de l application (#584)",',
    '    grepl(CSS_IMPRESSION_DETAIL, paste(as.character(htmltools::renderTags(ea$ui)$head), collapse = ""), fixed = TRUE))',
    '  a("interface : regles et script d impression des graphiques dans l en-tete de l application, une fois chacun (#727)",',
    '    all(vapply(list(CSS_IMPRESSION_GRAPHES, JS_IMPRESSION_GRAPHES), function(x) lengths(regmatches(h727 <- paste(as.character(htmltools::renderTags(ea$ui)$head), collapse = ""), gregexpr(x, h727, fixed = TRUE))) == 1L, NA)))',
    '  a("vue Detail : colonne granularite MC lue dans le bootstrap, au moins une valeur (#285)",',
    '    grepl("<th>granularit\u00e9 MC</th>", dt, fixed = TRUE) &&',
    '      any(is.finite(granularite_lignes(engine_table_tests(r), r$bootstrap))))',
    '  session$setInputs(vue_tests = "synth")',
    '  sy <- as.character(output$tests_par_hypothese$html)',
    '  a("vue Synthese : ni repli ni colonne Fonction ni granularite MC (#178, #285)",',
    '    !grepl("<details", sy, fixed = TRUE) && !grepl("<th>Fonction</th>", sy, fixed = TRUE) &&',
    '      !grepl("min-width", sy, fixed = TRUE) && !grepl("defil-detail", sy, fixed = TRUE) &&',
    '      grepl("<div style=\\"overflow-x:auto\\"><table class=\'table table-condensed data\'>", sy, fixed = TRUE) &&',
    '      !grepl("granularit\u00e9 MC", sy, fixed = TRUE))',
    '  lib <- libelle_derogation(r, "profondeur")',
    '  a("ligne profondeur restituee, 2 annees ecartees", length(lib) == 1L &&',
    '    grepl("sur n = 10 annees fournies : les 2 annees les plus anciennes", lib, fixed = TRUE))',
    '  a("bandeau Calibration : libelle du moteur", grepl(lib, as.character(output$derogations$html), fixed = TRUE))',
    '  a("journal (primes) : libelle du moteur repris tel quel (#136)",',
    '    grepl(paste0("Profondeur T         : 8 (", lib, ")"), output$tab_meta, fixed = TRUE))',
    '  a("journal : version, md5 de R/engine.R et du chargeur lus dans IDENTITE_CODE, ligne par ligne (#584)",',
    '    all(vapply(texte_identite_code(ea$IDENTITE_CODE), grepl, NA, x = output$tab_meta, fixed = TRUE)) &&',
    '      grepl(paste0("md5 R/engine.R       : ", ea$IDENTITE_CODE$md5_engine, "\\n"), output$tab_meta, fixed = TRUE) &&',
    '      grepl(paste0("md5 charger_moteur.R : ", ea$IDENTITE_CODE$md5_chargeur, "\\n"), output$tab_meta, fixed = TRUE) &&',
    '      grepl(paste0("Version de l\'outil   : ", ea$IDENTITE_CODE$version, " (DESCRIPTION)"), output$tab_meta, fixed = TRUE))',
    '  session$setInputs(methode = "reserve1"); session$setInputs(go = 2)',
    '  lib1 <- libelle_derogation(resultat(), "profondeur")',
    '  a("journal (reserve no 1) : libelle du moteur, exercices fournis (#136)",',
    '    grepl("exercices fournis", lib1, fixed = TRUE) &&',
    '      grepl(paste0("Profondeur T         : 8 (", lib1, ")"), output$tab_meta, fixed = TRUE))',
    '  session$setInputs(profondeur = 10, go = 3)',
    '  a("T = n = 10 : aucune ligne profondeur, journal sans mention",',
    '    is.null(libelle_derogation(resultat(), "profondeur")) &&',
    '      grepl("Profondeur T         : 10 \\n", output$tab_meta, fixed = TRUE))',
    '  session$setInputs(retirer_annee = 1)',
    '  a("retrait : 9 lignes, saisies conservees", identical(donnees()$xt, xt[1:9]))',
    '})',
    '## Apercu de validation apres un import de series (issue #183, constat 3)',
    '# Fichier CSV de n annees, au format de l\'import (colonnes t, xt, yt).',
    'fichier <- function(n) {',
    '  f <- tempfile(fileext = ".csv")',
    '  utils::write.csv(data.frame(t = seq_len(n), xt = round(100 * 1.03^seq_len(n), 2),',
    '                              yt = round(70 * 1.03^seq_len(n) + 5 * (-1)^seq_len(n), 2)),',
    '                   f, row.names = FALSE)',
    '  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,',
    '             stringsAsFactors = FALSE)',
    '}',
    '# Le navigateur rend la grille de n lignes apres l\'import : ses champs',
    '# x_i, y_i sont relus, sans evenement du champ T.',
    'grille <- function(session, n) { d <- read.csv(fichier(n)$datapath)',
    '  do.call(session$setInputs, c(setNames(as.list(d$xt), paste0("x_", seq_len(n))),',
    '                               setNames(as.list(d$yt), paste0("y_", seq_len(n))))) }',
    '# Rendu de l\'apercu ; condition si le rendu est annule (req(cancelOutput)).',
    'apercu <- function(output) tryCatch(as.character(output$validation_live$html),',
    '                                    error = function(e) e)',
    'garde <- function(avant, apres) inherits(apres, "shiny.output.cancel") || identical(apres, avant)',
    'base <- list(annexe = "II", segment = "II-1", sigma_manuel = FALSE, B = 99, alpha = 0.10,',
    '             seed = 20260831, delta_apriori = FALSE, theta_equiv = 0.10,',
    '             methode = "premium", nature_donnees = "brutes", profondeur = 8,',
    '             date_reference = DATE_REFERENCE_TESTS)',
    'testServer(app, {',
    '  do.call(session$setInputs, base)',
    '  av <- apercu(output)',
    '  session$setInputs(fichier_import = fichier(6)); grille(session, 6)',
    '  ap <- apercu(output)',
    '  a("import n = 6, T = 8 : garde posee a 6 (#183)", identical(profondeur_import(), 6L))',
    '  a("import n = 6, T = 8 : apercu non reevalue, rendu precedent garde (#183)",',
    '    garde(av, ap) && !grepl("superieure", paste(ap, collapse = ""), fixed = TRUE))',
    '  session$setInputs(profondeur = 6)',
    '  ap <- apercu(output)',
    '  a("import n = 6, puis T = 6 : garde levee, apercu reevalue sur 6 annees (#183)",',
    '    is.null(profondeur_import()) && is.character(ap) && grepl("T = 6 :", ap, fixed = TRUE) &&',
    '      !grepl("class=\\"err\\"", ap, fixed = TRUE))',
    '})',
    'testServer(app, {',
    '  do.call(session$setInputs, base)',
    '  av <- apercu(output)',
    '  session$setInputs(fichier_import = fichier(8)); grille(session, 8)',
    '  ap <- apercu(output)',
    '  a("import n = T = 8 : apercu reevalue sans evenement du champ T (#183)",',
    '    identical(profondeur_import(), 8L) && is.character(ap) && !identical(ap, av) &&',
    '      grepl("T = 8 :", ap, fixed = TRUE) && !grepl("class=\\"err\\"", ap, fixed = TRUE))',
    '})',
    'testServer(app, {',
    '  do.call(session$setInputs, base)',
    '  session$setInputs(fichier_import = fichier(4)); grille(session, 4)',
    '  ap <- apercu(output)',
    '  a("import n = 4 (hors [5 ; 40]) : garde non posee, apercu evalue avec T = 8 (#183)",',
    '    is.null(profondeur_import()) && is.character(ap) &&',
    '      grepl("Profondeur T = 8 superieure au nombre d\'annees fournies (4).", ap, fixed = TRUE))',
    '  session$setInputs(fichier_import = fichier(41))',
    '  ap <- apercu(output)',
    '  # Assertion modifiee par #286 (option (a)) : 41 annees sont refusees ; la',
    '  # serie de 4 annees reste chargee et l\'apercu s\'evalue avec T = 8.',
    '  a("import n = 41 (au-dela de 40) : refuse, 4 annees gardees, garde non posee, apercu evalue avec T = 8 (#183, #286)",',
    '    nrow(donnees()) == 4L && identical(statut_import()$ok, FALSE) &&',
    '      is.null(profondeur_import()) && is.character(ap) &&',
    '      grepl("Profondeur T = 8 superieure au nombre d\'annees fournies (4).", ap, fixed = TRUE))',
    '})', .bloc_212_garde, .bloc_236_base, .bloc_226, .bloc_380, .bloc_488, .bloc_504), .script)
  # Processus fils lance depuis la racine du depot : app.R y source
  # R/engine.R par chemin relatif. --vanilla ignore .Renviron et .Rprofile :
  # les bibliotheques de ce processus (.libPaths()) lui sont transmises par
  # R_LIBS, sans quoi un shiny installe dans une bibliotheque declaree par
  # .Renviron n'y est pas trouve (poste du mainteneur, R 4.3.3, PR #208).
  .ici <- setwd(.racine)
  .r_libs <- Sys.getenv("R_LIBS", unset = NA)
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  .sortie <- tryCatch(suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                               c("--vanilla", shQuote(.script)),
                                               stdout = TRUE, stderr = TRUE)),
                      finally = {
                        if (is.na(.r_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = .r_libs)
                        setwd(.ici)
                      })
  .lignes <- grep("^ASSERT\t", .sortie, value = TRUE)
  verifier("processus Shiny (partie 1 sur 2) : 83 assertions rendues", length(.lignes) == 83L)
  if (length(.lignes) != 83L) cat(utils::tail(.sortie, 10), sep = "\n")
  for (.l in strsplit(.lignes, "\t", fixed = TRUE))
    verifier(paste("Application :", .l[2]), identical(.l[3], "TRUE"))
  # Scenarios du processus fils que leur libelle seul dit sautes : sa sortie
  # est capturee, le saut est ecrit ici (#706).
  if (!requireNamespace("zip", quietly = TRUE) && !nzchar(Sys.which("zip")))
    cat("  [saute] exports xlsx de l'application (#488) : ni paquet zip ni commande zip\n")
} else {
  cat("  [saute] shiny absent : grille, journal, apercu, vue Detail, dimension du triangle et table des controles (#199) non exerces\n")
}

fin_fichier()
