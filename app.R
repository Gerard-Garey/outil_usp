###############################################################################
#  app.R  --  APPLICATION SHINY (couche interface uniquement)
#
#  Paramètres propres à l'entreprise (USP) - Solvabilité II, annexe XVII.
#
#  ARCHITECTURE IMPERATIVE
#  Ce fichier ne contient AUCUN calcul statistique, actuariel, de test, de
#  bootstrap ou de calibration. Il se limite a :
#     1. collecter les entrees (xt, yt, parametres) ;
#     2. appeler run_engine() de R/engine.R sur clic ;
#     3. conserver l'objet retourne ;
#     4. afficher les elements de cet objet.
#  Toute la logique quantitative est dans R/engine.R, qui reste utilisable
#  hors Shiny (source("R/charger_moteur.R"), charger_moteur(), puis
#  run_engine(...)).
#
#  Lancement :  shiny::runApp(".")
###############################################################################

library(shiny)
if (requireNamespace("plotly", quietly = TRUE)) library(plotly)

# Moteur charge dans son environnement dedie (ADR 0016, #200) : ses fonctions
# sont copiees dans l'environnement global, mais leurs appels internes ne
# voient ni cet environnement ni les paquets attaches (shiny, plotly).
source("R/charger_moteur.R", local = FALSE)
charger_moteur("R/engine.R", dans = globalenv())
source("R/display_helpers.R", local = FALSE)

# Identite du code (version DESCRIPTION, md5 de R/engine.R et de
# R/charger_moteur.R), relevee au moment ou le moteur est charge ; reportee
# dans le rapport fige et dans le journal d'execution (#584).
IDENTITE_CODE <- identite_code(".")

# Sortie graphique polymorphe : plotly si le paquet est disponible, graphique
# de base sinon. Choix de rendu uniquement, sans effet sur les donnees.
# Meme critere que les fonctions plot_*() (.plotly_dispo() de
# display_helpers.R, issue #295) : l'option usp.graphiques_base force la
# branche base R, faute de quoi renderPlotly() recevrait un trace base R.
sortie_graphique <- function(id, hauteur = "330px") {
  if (.plotly_dispo())
    plotly::plotlyOutput(id, height = hauteur)
  else plotOutput(id, height = hauteur)
}

# Onglet M5 de la methode Merz-Wuthrich (#582) : le QQ-plot (420 px de haut,
# comme g_qq : a 330 px en pleine largeur, sa zone de trace ferait environ
# 925 x 170 px, soit 5,4 pour 1, mesure d'app-review) et la distribution
# bootstrap de sigma_USP (420 px, comme g_boot, decision du mainteneur),
# chacun en pleine largeur de la zone principale, l'un sous l'autre. En
# demi-largeur (column(6) dans column(width = 9)), la figure de
# plot_boot_sigma() mesure 0,375 W - 30 px (324 a 330 px a 960 px de fenetre) :
# sa legende verticale a droite laisse alors 64 px de zone de trace et la
# recouvre de 10 px (mesures d'app-review sous Chromium, plotly.js 2.11.1 et
# 2.25.2). Aucun autre graphique ne partage la ligne : pas de demi-ligne vide.
onglet_m5_mw <- function()
  tabPanel("M5 - normalite (diagnostic)", br(),
           fluidRow(column(12, sortie_graphique("mw_qq", "420px"))),
           fluidRow(column(12, sortie_graphique("mw_boot", "420px"))))

# Les fonctions render*() de Shiny CAPTURENT leur argument sans l'evaluer.
# Il faut donc leur transmettre l'expression deja citee ET l'environnement
# d'evaluation, via les arguments `env` et `quoted` -- c'est l'idiome prevu
# par Shiny pour envelopper un render dans une fonction. Une version anterieure
# passait eval(expr, parent.frame()) directement : l'expression litterale
# etait alors stockee puis reevaluee dans la frame du render, ou les objets
# reactifs de la fonction server ne sont plus visibles.
rendu_graphique <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) { expr <- substitute(expr); quoted <- TRUE }
  # force(env) est indispensable : `env` est une promesse valant
  # parent.frame(), qui serait sinon evaluee paresseusement DANS la frame de
  # renderPlotly() et designerait alors le mauvais environnement. On la fige
  # ici, tant que la frame appelante est encore celle de la fonction server.
  force(env)
  # Critere de .plotly_dispo(), comme sortie_graphique() (issue #295).
  if (.plotly_dispo())
    plotly::renderPlotly(expr, env = env, quoted = quoted)
  else avec_virgule_decimale(shiny::renderPlot(expr, env = env, quoted = quoted))
}

# Virgule decimale des traces base R de l'application (#236), comme
# .graphique_png() pour le rapport fige : OutDec = "," le temps de l'appel de
# la fonction de rendu, restaure en sortie par on.exit. La fonction de rendu
# de renderPlot() (shiny 1.8.0) trace (drawPlot()) puis redimensionne le
# trace enregistre (resizeSavedPlot()) dans le meme appel : les graduations
# sont ecrites avec la virgule dans les deux cas. Les attributs de la
# fonction de rendu (classe, outputFunc...) sont recopies.
avec_virgule_decimale <- function(rendu) {
  f <- function(...) {
    ancien <- options(OutDec = ",")
    on.exit(options(ancien), add = TRUE)
    rendu(...)
  }
  attributes(f) <- attributes(rendu)
  f
}


# Fichiers d'echange, produits par les boutons d'export de l'onglet Donnees.
# Un fichier par methode : les deux formats sont incompatibles (deux vecteurs
# d'un cote, un triangle de l'autre), ce qui evite qu'un passage d'une methode
# a l'autre ecrase ou reinterprete a tort les donnees de la premiere.
FICHIER_LN <- "usp_donnees_LN.csv"     # methodes lognormales (prime, reserve 1)
FICHIER_MW <- "usp_donnees_MW.csv"     # methode Merz-Wuthrich (reserve 2)

# Libelles du bandeau de refus. Quatre natures, distinguees par l'endroit ou
# le calcul s'est arrete (issue #94, suites de #87 et #88) :
#  - avant tout appel au moteur (controles de validite) : TITRE_NON_LANCE ;
#  - run_engine() retourne ok = FALSE sans validation$erreur_r : refus des
#    donnees ou des parametres (profondeur T, reserve ou MSEP de Merz-
#    Wuthrich...) : TITRE_REFUSE ;
#  - run_engine() retourne ok = FALSE avec validation$erreur_r : defaut de
#    calcul intercepte par le moteur apres une validation reussie :
#    TITRE_DEFAUT ;
#  - run_engine() leve une erreur R (branche try-error) : erreur d'usage,
#    argument rejete par le moteur : TITRE_ERREUR.
# Un cinquieme libelle, TITRE_GRILLE_PERIMEE (issue #637), ne vient pas du
# moteur : le clic est refuse avant toute lecture des donnees, la grille du
# navigateur n'etant pas encore liee a la derniere version (voir
# grille_a_jour() dans le serveur). Un sixieme, TITRE_SEGMENT_PERIME (issue
# #723), est de meme nature : le segment recu n'est pas de l'annexe du panneau
# (segment_recevable()).
# Hors ces deux titres (motifs MOTIF_GRILLE_PERIMEE et MOTIF_SEGMENT_PERIME,
# ecrits par l'interface), le motif detaille vient toujours du moteur ; ces libelles ne
# font que le presenter. Une pile d'appels n'est jamais affichee : elle va au journal.
TITRE_NON_LANCE <- paste("Calcul non lance : les donnees saisies n'ont pas passe",
                         "les controles de validite du moteur.")
TITRE_REFUSE    <- paste("Calcul refuse par le moteur : les donnees ou les parametres",
                         "transmis ne sont pas recevables.")
TITRE_DEFAUT    <- paste("Defaut de calcul : le moteur a accepte les donnees, mais le",
                         "calcul s'est interrompu sur une erreur interne, interceptee",
                         "par le moteur ; aucun resultat n'est produit.")
TITRE_ERREUR    <- paste("Erreur d'usage : le moteur a rejete un parametre transmis ;",
                         "aucun resultat n'est produit.")
TITRE_GRILLE_PERIMEE <- paste("Calcul non lance : la grille de saisie est en cours de",
                              "mise a jour ; aucun resultat n'est produit.")
# Motif montre a l'utilisateur, sans terme technique (revue d'app-review de
# #637, mineur 2) ; la precision technique (champ cache de version absent ou
# different de version_grille()) va au journal de la session R
# (JOURNAL_GRILLE_PERIMEE, ecrit au refus).
MOTIF_GRILLE_PERIMEE <- "La grille de saisie est en cours de mise a jour ; relancer les calculs."
JOURNAL_GRILLE_PERIMEE <- paste("Clic refuse : la grille affichee n'a pas encore ete relue apres",
                                "le dernier import, la derniere reinitialisation, le dernier",
                                "ajout ou retrait de ligne ou le dernier changement de methode",
                                "(champ cache de version absent ou different de la version",
                                "courante)")

# Memes textes pour la liste des segments (issue #723). La liste redessinee
# revient au premier segment de l'annexe : le motif demande de le verifier.
TITRE_SEGMENT_PERIME <- paste("Calcul non lance : la liste des segments est en cours de",
                              "mise a jour ; aucun resultat n'est produit.")
MOTIF_SEGMENT_PERIME <- paste("La liste des segments est en cours de mise a jour ; verifier le",
                              "segment affiche, puis relancer les calculs.")
JOURNAL_SEGMENT_PERIME <- paste("Clic refuse : le segment recu n'est pas une cle du catalogue",
                                "SEGMENTS dans l'annexe du panneau")

# Champ cache de version de la grille (issue #637) : rendu dans la grille de
# saisie avec la valeur de version_grille(), il est lie par le navigateur dans
# le meme lot que les champs c_i_j ou x_i / y_i de la meme grille. Tant que sa
# valeur recue differe de version_grille(), les champs recus sont ceux d'une
# grille precedente.
CHAMP_VERSION_GRILLE <- "version_grille_liee"
champ_version_grille <- function(version)
  tags$div(style = "display:none",
           numericInput(CHAMP_VERSION_GRILLE, NULL, value = version))
NOTIFICATION_GRILLE_PERIMEE <-
  "Grille en cours de mise a jour : action non effectuee, la recommencer."

# Lignes ajoutees au motif du moteur, sans rien decider : elles disent ou
# trouver le diagnostic, ou quel champ de l'interface corriger.
AIDE_DEFAUT <- paste("Le diagnostic technique (message R, appel, pile) est consigne",
                     "dans le journal de la session R ; le transmettre avec les",
                     "donnees et les parametres utilises.")
AIDE_USAGE  <- "Verifier les parametres du panneau de droite."
AIDE_T_VIDE <- paste("Le champ \"Profondeur T retenue\" du panneau de droite est vide :",
                     "y saisir le nombre d'annees a retenir.")

# Journal de la session R (console, sortie d'erreur) : seul endroit ou un
# message R brut ou une pile d'appels est ecrit.
journaliser <- function(contexte, lignes)
  message(sprintf("[outil USP] %s\n  %s", contexte, paste(lignes, collapse = "\n  ")))

# Explication commune : elle dit pourquoi l'ecran est vide. Le resultat du
# calcul precedent est retire de l'affichage ET des exports, pour qu'aucun
# livrable ne puisse porter un sigma_USP ou des verdicts obtenus sur d'autres
# donnees que celles actuellement saisies.
# EXPLICATION_RETRAIT seule pour le refus de grille perimee (issue #637,
# revue d'app-review, mineur 2) et de segment perime (issue #723) : ni les
# donnees ni les parametres n'y sont en cause, la consigne de correction
# serait hors sujet ; le motif dit deja de relancer les calculs.
EXPLICATION_RETRAIT <- paste(
  "Aucun resultat n'est affiche. Le resultat du calcul precedent a ete retire",
  "de l'ecran et des exports, pour qu'aucun livrable ne porte un sigma_USP ou",
  "des verdicts obtenus sur d'autres donnees que celles actuellement saisies.")
EXPLICATION_REFUS <- paste(
  EXPLICATION_RETRAIT,
  "Corrigez les donnees ou les parametres, puis relancez les calculs.")

# Texte du bloc Etat sans resultat affiche (issue #723) : ref est le dernier
# refus (dernier_refus()), NULL si aucun calcul n'a ete demande. Memes
# formules que les notifications.
texte_etat_sans_resultat <- function(ref) {
  if (is.null(ref)) return("Aucun calcul lance.")
  paste(if (identical(ref$titre, TITRE_DEFAUT)) "Defaut de calcul" else "Calcul refuse",
        ": aucun resultat n'est produit (voir le bandeau).")
}

DONNEES_DEFAUT <- data.frame(
  t  = 1:8,
  xt = c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22),
  yt = c( 68.97,  76.76,  83.49,  95.38,  88.96,  70.22,  78.89, 117.37)
)

# Triangle par defaut : 8 annees d'accident, cumules croissants, servant de
# point de depart lorsqu'aucun fichier n'est disponible.
# seq_len(T)[-1] et non 2:T : pour T = 1, 2:1 vaut c(2, 1) et la colonne 2
# n'existe pas (issue #100) ; triangle identique pour T >= 2.
# Au-dela des dix facteurs de f (T >= 12), le dernier facteur est prolonge
# (issue #108) : f[j - 1] valait NA et le NA gagnait la partie observee du
# triangle, refusee au clic par mw_valider_triangle(). Triangle identique
# pour T <= 11. Donnees de demonstration synthetiques.
# Triangle carre T x T, comme triangle_vide() (#567, decision Q-F2 (a)) : la
# reinitialisation ne produit qu'un carre ; un triangle a plus d'annees
# d'accident que de developpement (I > J) n'entre que par import ou par le
# fichier de demarrage.
triangle_defaut <- function(T = 8) {
  f <- c(3.20, 1.65, 1.32, 1.14, 1.08, 1.05, 1.02, 1.01, 1.005, 1.003)
  base <- seq(300, 380, length.out = T)
  tri <- matrix(NA_real_, T, T)
  tri[, 1] <- base
  for (j in seq_len(T)[-1]) tri[, j] <- round(tri[, j - 1] * f[min(j - 1, length(f))] *
                                                (1 + 0.02 * sin(seq_len(T) + j)), 2)
  for (i in 1:T) if (T - i + 1 < T) tri[i, (T - i + 2):T] <- NA_real_
  tri
}

# Chargement des fichiers d'echange au demarrage. La lecture disque est faite
# ici ; l'interpretation et les controles reviennent au moteur
# (engine_lire_donnees_csv(), engine_valider_donnees(), engine_lire_triangle()).
# Aucun remplacement silencieux (issue #33, #4 piste 3) : un fichier present
# mais refuse laisse une grille VIDE et un statut affiche dans l'onglet
# Donnees ; le jeu par defaut n'est charge que si aucun fichier n'existe, ou
# sur clic de "Reinitialiser les donnees". Chaque fonction renvoie
# list(valeur, statut) ; statut vaut NULL si aucun fichier n'existe.
# avertissements : avertissements non bloquants du moteur propres au fichier
# lu, champ avertissements_lecture du lecteur (triangle :
# engine_lire_triangle(), #518, soit les cellules renseignees sous la
# diagonale de #491, que la grille des cellules observees
# (mw_cellules_observees(), i + j <= I, carre ou I > J) ne montre pas ; series :
# engine_lire_donnees_csv(), #569, soit l'information de lignes rangees par
# t croissante, que la grille t = 1..n ne montre pas), restitues sous le
# statut par statut_ui() ; vides pour un refus (aucune donnee chargee).
# Le statut ne dit que la lecture du fichier (issue #726) : des series lues
# mais hors des controles de validite sont chargees avec un statut de succes,
# leurs motifs etant ceux de l'apercu validation_live, qui suit la saisie et
# les declarations, et du clic. Jamais le champ avertissements du
# triangle, calcule sans segment ni annexe : la credibilite et le repere
# I + 1 < 10 sont restitues par l'apercu validation_live, au segment choisi.
statut_fichier <- function(ok, src, texte, avertissements = character(0))
  list(ok = ok, msg = sprintf("Fichier %s %s", src, texte),
       avertissements = as.character(avertissements))

# Rendu d'un statut de fichier (demarrage ou import) : message, puis les
# avertissements du moteur tels quels, en liste. Un succes sans avertissement
# garde le vert ; un succes avec avertissement prend l'orange de la classe
# "avert" (#518). Aucun calcul : le texte vient du moteur.
statut_ui <- function(st) {
  av <- st$avertissements
  div(class = if (st$ok) "avert" else "err",
      style = if (st$ok && !length(av)) "border-left-color:#1E8449;background:#EAFAF1" else NULL,
      st$msg,
      if (length(av)) tags$div(tags$b("Avertissements :"), tags$ul(lapply(av, tags$li))))
}

REFUS_DEMARRAGE <- paste("Aucune donnee n'a ete chargee a sa place : corriger le",
                         "fichier puis l'importer, ou cliquer sur \"Reinitialiser les",
                         "donnees\" pour charger le jeu par defaut.")

# Restitution unique d'un import refuse (#556), pour les quatre branches :
# fichier illisible (MESSAGE_ILLISIBLE) ; refus motive du lecteur (erreur de
# classe usp_refus_lecture) ; recevabilite du moteur (erreurs de
# engine_lire_triangle() ou d'engine_lire_donnees_csv()) ; dimension
# (refus_dimension_triangle(), refus_dimension_series()). L'etat vient
# d'abord (fichier refuse, donnees courantes conservees : series et triangle
# ne sont jamais touches par un refus), le motif ensuite. Ni la forme du
# demarrage (statut_fichier(), REFUS_DEMARRAGE : aucune donnee courante n'est
# conservee, une grille vide est chargee), ni les imports acceptes (dont
# "Triangle importe, avec des avertissements") ne passent par ici. Aucun
# calcul : mise en forme de textes.
texte_refus_import <- function(nom, ext, motifs)
  sprintf("Import du fichier %s (%s) refuse ; donnees courantes conservees. Motif : %s",
          nom, toupper(ext), paste(motifs, collapse = " "))
NOTIFICATION_REFUS_IMPORT <-
  "Import refuse ; donnees courantes conservees : voir le statut d'import."
# Notification d'un import de series lues que les controles de validite du
# moteur refusent au moment de l'import (issue #726) : elle renvoie a l'apercu
# sans dire les donnees non valides (une declaration manquante suffit), et le
# statut, lui, ne porte aucun verdict.
NOTIFICATION_IMPORT_A_CONTROLER <-
  "Donnees importees : voir les controles de validite au-dessus de la grille."

# Texte de la notification d'echec d'un export (#556). Une erreur de classe
# usp_refus_ecriture (levee par engine_ecrire_xlsx() : ni paquet zip ni
# commande zip, echec de la creation de l'archive ; levee aussi par
# tableau_export() de l'interface : grille en cours de mise a jour, #637)
# porte un texte destine a l'utilisateur, montre tel quel ; toute autre erreur recoit un texte fixe, sa cause R
# (dans la langue du systeme pour write.csv(), erreur de programmation pour
# rapport_html()) ne va qu'au journal, comme a la lecture (#94).
texte_echec_export <- function(e) {
  if (inherits(e, "usp_refus_ecriture")) return(sprintf("Export impossible : %s", conditionMessage(e)))
  paste("Export impossible : erreur lors de l'ecriture du fichier (detail consigne",
        "au journal de l'application).")
}

# Etiquette "t = k" d'une ligne de la grille des series (#583 (b)). Conception :
# l'etiquette est un div form-control sans cadre, de meme hauteur et de meme
# centrage vertical du texte que le numericInput voisin, quel que soit le
# theme ; seule la premiere ligne porte, au-dessus de son champ, l'etiquette
# x_t / y_t : une etiquette invisible de meme classe y decale "t = 1" d'autant,
# et elle seule. L'ancien decalage uniforme de 26 px decalait aussi les lignes
# suivantes, qui n'ont pas d'etiquette de champ. Alignement mesure au rendu
# reel (Chromium, 960, 1 280 et 1 600 px : meme bord haut et meme hauteur que
# le champ x_k, app-review du 23/11/2026).
etiquette_t_grille <- function(t, premiere) {
  div(class = "form-group",
      if (premiere)
        tags$label(class = "control-label", style = "visibility:hidden", HTML("&nbsp;")),
      div(class = "form-control",
          style = paste("border:0;box-shadow:none;background:transparent;padding-left:0;",
                        "font-weight:600"),
          paste0("t = ", t)))
}
grille_vide_ln <- function(T) data.frame(t = seq_len(T), xt = NA_real_, yt = NA_real_)
triangle_vide <- function(T) matrix(NA_real_, T, T)

# Lecture disque d'un fichier d'echange (demarrage) ou d'import (issue #94),
# par le moteur seul : engine_lire_xlsx() ou engine_lire_csv() (#717), qui rend
# les cellules d'un CSV en texte. Nombres, cellules vides, lignes et colonnes
# vides sont juges par le moteur (engine_lire_donnees_csv(),
# engine_lire_triangle()), avec les memes motifs dans les deux formats (#483,
# #490). Une colonne en surnombre NOMMEE reste ignoree par nom, convention du
# moteur. Refus motive du moteur (erreur de classe "usp_refus_lecture" :
# classeur hors du contrat de lecture, #522, #487, #557, #572 ; CSV dont les
# lignes ne se lisent pas une a une, #717) : son texte est rendu tel quel, et
# journalise de meme. Toute autre erreur est remplacee par un message fixe selon
# le format, MESSAGE_ILLISIBLE, motif R au journal (#94). Retourne
# list(df, erreur, refus_moteur) : erreur vaut NULL si la lecture a abouti,
# sinon le message fixe ou le texte du moteur ; refus_moteur dit lequel (TRUE
# pour le texte du moteur). Depuis #556 l'application ne le lit plus (texte
# unique, texte_refus_import()) ; il reste verifie par les tests.
MESSAGE_ILLISIBLE <- c(
  xlsx = paste("illisible comme classeur Excel : verifier qu'il s'agit d'un fichier",
               ".xlsx valide et non corrompu, dont la premiere feuille porte les donnees."),
  csv  = paste("illisible comme tableau (fichier vide ou mal structure) : verifier",
               "l'encodage et le separateur (virgule attendue)."))
lire_tableau <- function(chemin, xlsx, nom = basename(chemin)) {
  df <- tryCatch(if (xlsx) engine_lire_xlsx(chemin) else engine_lire_csv(chemin),
                 error = function(e) e)
  if (!inherits(df, "error")) return(list(df = df, erreur = NULL, refus_moteur = FALSE))
  journaliser(sprintf("Lecture du fichier %s impossible", nom), conditionMessage(df))
  if (inherits(df, "usp_refus_lecture"))
    return(list(df = NULL, erreur = conditionMessage(df), refus_moteur = TRUE))
  list(df = NULL, erreur = MESSAGE_ILLISIBLE[[if (xlsx) "xlsx" else "csv"]], refus_moteur = FALSE)
}

# Le nombre d'annees T est deduit du fichier lui-meme : il n'est pas impose
# par une valeur par defaut. Le classeur Excel est cherche en premier, puis le CSV.
charger_ln <- function() {
  x <- sub("\\.csv$", ".xlsx", FICHIER_LN)
  src <- if (file.exists(x)) x else FICHIER_LN
  if (!file.exists(src)) return(list(valeur = DONNEES_DEFAUT, statut = NULL))
  refus <- function(motifs) list(valeur = grille_vide_ln(nrow(DONNEES_DEFAUT)),
    statut = statut_fichier(FALSE, src, paste("present mais refuse au demarrage :",
                                              paste(motifs, collapse = " "), REFUS_DEMARRAGE)))
  lu <- lire_tableau(src, grepl("xlsx$", src))
  if (!is.null(lu$erreur)) return(refus(lu$erreur))
  r <- engine_lire_donnees_csv(lu$df)
  if (!r$ok) return(refus(r$erreurs))
  # Series de plus de PROFONDEUR_MAX annees : meme refus qu'a l'import
  # (refus_dimension_series(), issue #286), grille vide de 8 annees.
  rd <- refus_dimension_series(r$n)
  if (length(rd)) return(refus(rd))
  d <- data.frame(t = seq_along(r$xt), xt = r$xt, yt = r$yt)
  # Donnees lisibles, qu'elles passent ou non les controles de validite :
  # chargees, pour etre corrigees au besoin dans la grille. Le statut ne porte
  # aucun verdict (issue #726) : affiche jusqu'a un import ou une
  # reinitialisation, il contredirait la saisie corrigee. Information de
  # lecture du moteur (lignes rangees par t, #569) : passee telle quelle.
  list(valeur = d, statut = statut_fichier(TRUE, src,
    sprintf("charge au demarrage (%d annees).", r$n), r$avertissements_lecture))
}

# Triangle : une colonne par annee de developpement, une ligne par annee
# d'accident, cellules non observees vides ; conversion et controle de
# recevabilite par engine_lire_triangle() (moteur).
charger_mw <- function() {
  x <- sub("\\.csv$", ".xlsx", FICHIER_MW)
  src <- if (file.exists(x)) x else FICHIER_MW
  if (!file.exists(src)) return(list(valeur = triangle_defaut(8), statut = NULL))
  refus <- function(motifs) list(valeur = triangle_vide(8),
    statut = statut_fichier(FALSE, src, paste("present mais refuse au demarrage :",
                                              paste(motifs, collapse = " "),
                                              REFUS_DEMARRAGE)))
  lu <- lire_tableau(src, grepl("xlsx$", src))
  if (!is.null(lu$erreur)) return(refus(lu$erreur))
  r <- engine_lire_triangle(lu$df)
  if (!r$ok) return(refus(r$erreurs))
  # Triangle de plus de PROFONDEUR_MAX annees : meme refus qu'a l'import
  # (refus_dimension_triangle(), issue #212, deux dimensions depuis #567),
  # grille vide 8 x 8.
  rd <- refus_dimension_triangle(nrow(r$triangle), ncol(r$triangle))
  if (length(rd)) return(refus(rd))
  list(valeur = r$triangle,
       statut = statut_fichier(TRUE, src, sprintf("charge au demarrage (triangle %d x %d).",
                                                  nrow(r$triangle), ncol(r$triangle)),
                               r$avertissements_lecture))
}

# Bornes du champ T (numericInput "profondeur"), partagees avec la garde de
# l'apercu apres import (profondeur_attendue_import(), issue #183) : une
# seule source, pour que la garde ne puisse pas attendre une valeur que le
# champ refuse. Definies avant l'appel de charger_mw(), qui les lit au
# demarrage (refus_dimension_triangle(), issue #212).
PROFONDEUR_MIN <- 5L
PROFONDEUR_MAX <- 40L

# Choix du champ Methode (selectInput "methode"), partages avec la garde des
# motifs d'avant clic (methode_recevable(), issue #504) : une seule source,
# celle du panneau.
CHOIX_METHODE <- c("Risque de prime (section B)" = "premium",
                   "Risque de reserve 1 (section C)" = "reserve1",
                   "Risque de reserve 2 - Merz-Wuthrich (section D)" = "reserve2")

# Refus d'un triangle de plus de T_max annees d'accident, importe ou lu au
# demarrage (issue #212, regle "T = donnees chargees" du mainteneur du
# 14/10/2026) : meme borne que la reinitialisation (PROFONDEUR_MAX, borne du
# champ T ; profondeur_reinitialisation(), issue #194), limite de
# l'application et non borne methodologique. Un triangle fourni ne peut pas
# etre plafonne comme le T saisi sans ecarter des donnees : il est refuse,
# avec un motif qui nomme sa dimension et la limite. Sans ce refus, l'import
# d'un triangle 100 x 100 figeait l'application 12 s sur le rendu de la
# grille (mesure par testServer, issue #212). Deux dimensions (#567, etape
# 6 de S6) : n_acc annees d'accident (lignes), n_dev annees de
# developpement (colonnes), n_dev = n_acc par defaut (carre) ; le motif les
# nomme toutes deux, et le refus porte sur la plus grande. Retourne le motif,
# character(0) si le triangle est dans la limite ; la suite (triangle
# courant garde a l'import, grille vide au demarrage) est ajoutee par
# l'appelant.
refus_dimension_triangle <- function(n_acc, n_dev = n_acc, T_max = PROFONDEUR_MAX)
  refus_dimension(max(n_acc, n_dev), T_max,
                  sprintf("Triangle %d x %d", as.integer(n_acc), as.integer(n_dev)),
                  "annees d'accident, rendu de la grille")

# Refus de series de plus de T_max annees, importees ou lues au demarrage
# (issue #286, option (a), decision du mainteneur du 15/10/2026) : la regle
# de refus_dimension_triangle() (#212) etendue aux methodes lognormales, pour
# qu'une seule regle couvre toutes les voies d'entree de T. Sans ce refus,
# l'import de 60 annees poussait 60 dans le champ T, borne a PROFONDEUR_MAX
# (mesure par testServer, issue #286). Limite de l'application, non borne
# methodologique (le moteur accepte toute serie fournie). Retourne le motif,
# character(0) si les n annees sont dans la limite ; la suite (series
# courantes gardees a l'import, grille vide au demarrage) est ajoutee par
# l'appelant.
refus_dimension_series <- function(n, T_max = PROFONDEUR_MAX)
  refus_dimension(n, T_max, sprintf("Series de %d annees", as.integer(n)),
                  "annees, borne du champ Profondeur T")

# Aide commune des deux refus de dimension (#212, #286) : motif "<objet> :
# au-dela de la limite de l'application (<T_max> <limite>).", character(0)
# si n <= T_max. objet nomme la dimension refusee (triangle ou series),
# limite la nature de la borne.
refus_dimension <- function(n, T_max, objet, limite) {
  if (n <= T_max) return(character(0))
  sprintf("%s : au-dela de la limite de l'application (%d %s).", objet, as.integer(T_max), limite)
}

CHARGE_LN <- charger_ln()
CHARGE_MW <- charger_mw()
DONNEES_INIT  <- CHARGE_LN$valeur
TRIANGLE_INIT <- CHARGE_MW$valeur
T_INIT        <- nrow(DONNEES_INIT)

# ---------------------------------------------------------------------------
# UI : zone principale a gauche, panneau de parametres a DROITE
# ---------------------------------------------------------------------------
ui <- fluidPage(
  title = "USP Solvabilite II - annexe XVII",
  tags$head(tags$style(HTML(paste0("
    body { background:#FDFEFE; }
    h4 { margin-top: 4px; }
    .bloc { background:#fff; border:1px solid #E5E8E8; border-radius:6px;
            padding:12px 14px; margin-bottom:12px; }
    .cle { font-size:26px; font-weight:700; color:#B03A2E; }
    .avert { background:#FEF9E7; border-left:4px solid #B9770E;
             padding:9px 12px; margin-bottom:10px; font-size:13px; }
    .err { background:#FDEDEC; border-left:4px solid #922B21;
           padding:9px 12px; margin-bottom:10px; font-size:13px; }
    table.data { font-size:12.5px; }
    /* Vue Detail (#525) : cadre defilant dans les deux sens, hauteur bornee
       a 75 % de la fenetre, en-tete colle en haut du cadre (le trait sous
       l'en-tete est une ombre interne : une bordure de cellule ne suit pas un
       en-tete colle). */
    .defil-detail { overflow:auto; max-height:75vh; }
    .defil-detail table.data { margin-bottom:0; }
    .defil-detail table.data > thead > tr > th { position:sticky; top:0; z-index:2;
      background:#fff; border-bottom:0; box-shadow:inset 0 -2px 0 #ddd; }
    /* Graphique WebGL a l'impression (#576) : le bloc de remplacement (image ou
       mention) que pose le script de l'en-tete n'existe que le temps de
       l'impression ; il reste masque a l'ecran. */
    .impr-gl { display:none; }
    /* Impression de la vue Detail : regles CSS_IMPRESSION_DETAIL
       (display_helpers.R), ajoutees en fin de feuille, partagees avec le rapport
       fige (#584). */
    @media print {
      /* Titre de carte jamais isole en bas de page. */
      .entete-carte { break-after:avoid; break-inside:avoid; }
      /* Titre de carte des blocs (onglets Calibration, Descriptif...) : jamais
         isole en bas de page (#566). */
      .bloc > h4 { break-after:avoid; }
      .bloc > h4 + .row { break-inside:avoid; }
      /* Panneau Parametres (et bloc Etat) et notifications : hors impression,
         sinon ils se superposent au tableau ; zone principale en pleine largeur. */
      .hors-impression, #shiny-notification-panel { display:none !important; }
      .zone-principale { width:100%; float:none; }
      /* Largeur utile (#584) : sans ces marges et remplissages de la grille
         (15 px par niveau) ni ceux du cadre de la vue Detail, l'impression A4
         portrait du tableau (Chromium, rendu statique de ces regles) passe de
         492 a 536 pt de largeur de texte, pour 20 colonnes. */
      .container-fluid, .zone-principale { padding-left:0; padding-right:0; }
      .row { margin-left:0; margin-right:0; }
      .defil-detail { margin-left:-15px; margin-right:-15px; }
      /* Graphiques plotly (#566) : plotly fixe en pixels la largeur de ses
         calques SVG au dernier affichage a l'ecran ; sur papier, un graphique
         plus large que la zone utile etait coupe a droite. Le script de
         l'en-tete (beforeprint) pose sur chaque graphique data-impression, un
         viewBox sur ses calques SVG et deux variables (largeur et rapport
         naturels) ; ici, le conteneur se limite a la largeur utile (jamais
         agrandi : max-width = largeur naturelle) et le dessin suit, a
         proportions conservees. Hors impression, ni attribut ni viewBox :
         ecran inchange. */
      .js-plotly-plot { break-inside:avoid; }
      .js-plotly-plot[data-impression] { height:auto !important; }
      .js-plotly-plot[data-impression] .svg-container { width:100% !important;
        max-width:var(--impr-largeur); height:auto !important;
        aspect-ratio:var(--impr-ratio); }
      .js-plotly-plot[data-impression] svg.main-svg { width:100% !important;
        height:100% !important; }
      /* Graphique WebGL (surface 3D, #576) : le canevas WebGL est imprime vide
         (mesure : image integree au PDF de 2,5 Ko, transparente, dans
         Chromium sans option graphique). Le graphique est remplace par une
         image de lui-meme, prise a l'ecran apres son rendu, ou, faute d'image
         fiable, par une mention neutre (sans renvoi a l'ecran, que WebGL soit
         disponible ou non) ; jamais un cadre vide. */
      .js-plotly-plot[data-impr-gl] { height:auto !important; }
      .js-plotly-plot[data-impr-gl] > :not(.impr-gl) { display:none !important; }
      .js-plotly-plot[data-impr-gl] > .impr-gl { display:block; }
      .impr-gl img { display:block; width:100%; max-width:var(--impr-largeur);
        height:auto; }
      .impr-gl-mention { border:1px dashed #888; padding:12px 16px; margin:8px 0;
        color:#333; font-size:10pt; }
    }
    /* Vue Detail (#178) : commentaire du moteur long replie, deplie au clic. */
    details.com > summary { cursor:pointer; }
    details.com:not([open]) > summary::after { content:' [\\2026]'; color:#00468C; }
    /* Bandeau des avertissements d'apres calcul (#412) : le resume est un titre
       complet, pas un debut tronque : ni repere [...] (suggere une troncature),
       titre en gras. */
    .avert details.com > summary { font-weight:700; }
    .avert details.com:not([open]) > summary::after { content:none; }
    /* Grille de saisie du triangle : cellules larges, en-tetes figes. */
    table.triangle { border-collapse:separate; border-spacing:3px 2px; }
    table.triangle th { font-weight:600; color:#00468C; font-size:12px;
                        text-align:center; padding:2px 4px; white-space:nowrap; }
    table.triangle tbody th { text-align:right; padding-right:8px; }
    table.triangle td { padding:0; vertical-align:middle; }
    table.triangle td.vide { color:#CCC; text-align:center; font-size:13px; }
    table.triangle .form-group { margin-bottom:0; }
    table.triangle input.form-control { padding:3px 6px; height:30px;
                                        font-size:12.5px; text-align:right; }
  ", CSS_IMPRESSION_DETAIL)))),
  # Impression des graphiques plotly (#566) : prepare le dessin avant la mise
  # en page d'impression (beforeprint, et le changement de media print pour les
  # navigateurs sans beforeprint), le remet tel quel apres (afterprint). Aucun
  # calcul : lecture de la taille deja affichee par plotly.
  # Graphique WebGL (surface 3D, #576) : beforeprint est synchrone, alors que
  # Plotly.toImage est asynchrone. L'image est donc prise a l'avance, apres
  # chaque rendu du graphique (evenements plotly, fin d'un geste de la souris,
  # delai de 800 ms) ; a beforeprint, elle remplace le graphique si elle est
  # prete et a jour, sinon une mention neutre, exacte aussi sans WebGL (ni
  # renvoi a l'ecran, ni "surface 3D" : le graphique peut etre autre chose).
  # Un geste interrompu (pointercancel, lostpointercapture) leve le drapeau
  # comme pointerup. Aucun calcul : image du graphique tel que plotly l'affiche.
  tags$head(tags$script(HTML(r"---(
    (function() {
      function estGL(g) { return !!g.querySelector('.gl-container canvas'); }
      function planifier(g) {
        var e = g.__impr || (g.__impr = { seq: 0, pret: false, t: null, img: null });
        e.seq++; e.pret = false; clearTimeout(e.t);
        if (e.geste) return;
        e.t = setTimeout(function() { capturer(g); }, 800);
      }
      function capturer(g) {
        var e = g.__impr, n = e.seq, w = g.offsetWidth, h = g.offsetHeight;
        if (!(w > 0 && h > 0) || !window.Plotly || !window.Plotly.toImage) return;
        try {
          window.Plotly.toImage(g, { format: 'png', width: w, height: h, scale: 2 })
            .then(function(u) {
              var im = new Image();
              im.src = u;
              return im.decode().then(function() {
                if (n !== e.seq) return;
                im.alt = 'Image du graphique prise \u00e0 l\u2019\u00e9cran';
                e.img = im; e.w = w; e.h = h; e.pret = true;
              });
            })
            .catch(function() { if (n === e.seq) e.pret = false; });
        } catch (err) { e.pret = false; }
      }
      function armer() {
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          // Le clone cache que Plotly.toImage cree n'a pas d'id : exclu.
          if (!g.id || g.__imprArme || typeof g.on !== 'function' || !estGL(g)) return;
          g.__imprArme = true;
          ['plotly_afterplot', 'plotly_relayout', 'plotly_restyle'].forEach(function(ev) {
            g.on(ev, function() { planifier(g); }); });
          g.addEventListener('pointerdown', function() {
            if (g.__impr) { g.__impr.geste = true; g.__impr.pret = false;
                            clearTimeout(g.__impr.t); } });
          planifier(g);
        });
      }
      // Camera vivante du graphique WebGL, ou null. Lit une propriete INTERNE de
      // plotly.js (_fullLayout.scene._scene.getCamera, plotly.js 2.11.1 de plotly
      // 4.10.4), non documentee : si elle disparait, la lecture rend null, le
      // repli est planifier(g) seul, et l'image peut alors montrer l'ancien
      // angle apres une rotation terminee hors du canevas.
      function cameraVivante(g) {
        try {
          var f = g._fullLayout, s = f && f.scene && f.scene._scene;
          if (!(s && typeof s.getCamera === 'function')) return null;
          var c = s.getCamera();
          if (!(c && c.eye && c.center && c.up)) return null;
          var v = function(o) { return { x: o.x, y: o.y, z: o.z }; };
          return { eye: v(c.eye), center: v(c.center), up: v(c.up) };
        } catch (err) { return null; }
      }
      function memeCamera(a, b) {
        if (!(a && b && a.eye && a.center && a.up && b.eye && b.center && b.up)) return false;
        return ['eye', 'center', 'up'].every(function(k) {
          return ['x', 'y', 'z'].every(function(d) {
            return Math.abs(a[k][d] - b[k][d]) <= 1e-9; }); });
      }
      // Souris relachee hors du canevas : gl3d ne reporte pas la camera dans
      // layout.scene.camera et n'emet aucun plotly_relayout ; Plotly.toImage
      // redessine depuis layout. Si la camera vivante differe de celle du layout,
      // un relayout la reporte (il replanifie la capture par plotly_relayout,
      // sans nouveau geste) ; sinon, ou en cas d'echec, planifier(g) seul.
      function finGesteGL(g) {
        var c = cameraVivante(g), l = g.layout && g.layout.scene && g.layout.scene.camera;
        if (!l && g._fullLayout && g._fullLayout.scene) l = g._fullLayout.scene.camera;
        if (!c || memeCamera(c, l) || !window.Plotly || !window.Plotly.relayout) {
          planifier(g); return;
        }
        try {
          Promise.resolve(window.Plotly.relayout(g, { 'scene.camera': c }))
            .catch(function() { planifier(g); });
        } catch (err) { planifier(g); }
      }
      function finGeste() {
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          if (g.__impr && g.__impr.geste) { g.__impr.geste = false; finGesteGL(g); }
        });
      }
      ['pointerup', 'pointercancel', 'lostpointercapture'].forEach(function(ev) {
        document.addEventListener(ev, finGeste, true); });
      new MutationObserver(armer).observe(document.documentElement,
        { childList: true, subtree: true });
      function remplacerGL(g) {
        if (!estGL(g) || g.querySelector('.impr-gl')) return;
        var e = g.__impr, b = document.createElement('div');
        b.className = 'impr-gl';
        if (e && e.pret && e.img) {
          g.style.setProperty('--impr-largeur', e.w + 'px');
          b.appendChild(e.img);
        } else {
          b.className += ' impr-gl-mention';
          b.textContent = 'Graphique interactif non reproduit \u00e0 l\u2019impression.';
        }
        g.appendChild(b);
        g.setAttribute('data-impr-gl', '1');
      }
      function preparer() {
        document.querySelectorAll('.js-plotly-plot').forEach(remplacerGL);
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          var c = g.querySelector('.svg-container');
          if (!c) return;
          // Seulement si la taille posee par plotly est en px (sinon, rien).
          if (!/px$/.test(c.style.width) || !/px$/.test(c.style.height)) return;
          var w = parseFloat(c.style.width), h = parseFloat(c.style.height);
          if (!(w > 0 && h > 0)) return;
          g.querySelectorAll('svg.main-svg').forEach(function(s) {
            s.setAttribute('viewBox', '0 0 ' + w + ' ' + h); });
          g.style.setProperty('--impr-largeur', w + 'px');
          g.style.setProperty('--impr-ratio', w + ' / ' + h);
          g.setAttribute('data-impression', '1');
        });
      }
      function restaurer() {
        document.querySelectorAll('.js-plotly-plot[data-impr-gl]').forEach(function(g) {
          g.removeAttribute('data-impr-gl');
          g.style.removeProperty('--impr-largeur');
          g.querySelectorAll(':scope > .impr-gl').forEach(function(b) { b.remove(); });
        });
        document.querySelectorAll('.js-plotly-plot[data-impression]').forEach(function(g) {
          g.removeAttribute('data-impression');
          g.style.removeProperty('--impr-largeur');
          g.style.removeProperty('--impr-ratio');
          g.querySelectorAll('svg.main-svg').forEach(function(s) {
            s.removeAttribute('viewBox'); });
        });
      }
      window.addEventListener('beforeprint', preparer);
      window.addEventListener('afterprint', restaurer);
      if (window.matchMedia) {
        var mp = window.matchMedia('print');
        var ecoute = function(e) { if (e.matches) preparer(); else restaurer(); };
        if (mp.addEventListener) mp.addEventListener('change', ecoute);
        else if (mp.addListener) mp.addListener(ecoute);
      }
    })();
  )---"))),

  fluidRow(
    tagAppendAttributes(class = "zone-principale", column(
      width = 9,
      h3("Parametres propres a l'entreprise — risque de prime et de reserve"),
      uiOutput("bandeau_refus"),
      uiOutput("bandeau_avertissements"),
      # Resultat perime (issue #725), en tete de tous les onglets, qui portent
      # tous un element du calcul affiche.
      uiOutput("bandeau_perime"),
      tabsetPanel(
        id = "onglets", type = "tabs",

        # ----------------------------- DONNEES ----------------------------
        tabPanel(
          "Donnees",
          br(),
          div(class = "bloc",
              h4(textOutput("titre_donnees", inline = TRUE)),
              uiOutput("aide_donnees"),
              fluidRow(
                column(4, br(), actionButton("reinit", "Reinitialiser les donnees")),
                column(2, br(), downloadButton("dl_donnees", "Export CSV")),
                column(2, br(), downloadButton("dl_donnees_xlsx", "Export Excel")),
                column(4, fileInput("fichier_import", "Importer",
                                    accept = c(".csv", ".xlsx"), buttonLabel = "Parcourir",
                                    placeholder = "CSV ou Excel"))
              ),
              uiOutput("statut_demarrage"),
              uiOutput("import_statut"),
              # Apercu des controles de validite du moteur, sous les statuts
              # et au-dessus de la grille (#567, constat d'app-review sur
              # rendu reel) : place sous la grille, dans le bloc "Controles de
              # validite", il etait hors de vue apres un import (avertissement
              # de geometrie (t1) d'un trapeze I > J, haut de l'apercu a
              # y = 882 en 1280 x 900, sous le bas de la fenetre en
              # 1366 x 768). Contenu inchange, source unique
              # (mw_valider_triangle(), engine_valider_serie_retenue()) ; le
              # statut d'import garde les seuls avertissements_lecture (#518).
              uiOutput("validation_live"),
              conditionalPanel("input.methode == 'reserve2'",
                helpText(paste("Le triangle garde la dimension lue, importee ou saisie :",
                               "la profondeur T du panneau de droite ne le modifie pas.",
                               "Pour changer sa dimension, regler T puis cliquer sur",
                               "\"Reinitialiser les donnees\", qui remplace le triangle",
                               "par le triangle par defaut de T annees d'accident."))),
              conditionalPanel("input.methode != 'reserve2'",
                helpText(paste("La grille porte toutes les annees fournies (t = 1 la plus",
                               "ancienne). La profondeur T du panneau de droite ne la",
                               "modifie pas : au clic, le moteur retient les T annees les",
                               "plus recentes, et une troncature est signalee dans les",
                               "resultats.")),
                fluidRow(
                  column(4, actionButton("ajouter_annee", "Ajouter une annee")),
                  column(4, actionButton("retirer_annee", "Retirer la derniere ligne"))),
                br()),
              uiOutput("grille_donnees")),
          div(class = "bloc",
              h4("Controles de validite"),
              helpText(paste("Ces controles ont une signification statistique et",
                             "actuarielle : ils sont implementes dans engine.R",
                             "et non dans l'interface. Leur apercu avant le",
                             "calcul (refus et avertissements du moteur)",
                             "s'affiche au-dessus de la grille. Apres le calcul, la table",
                             "comprend aussi les controles numeriques de",
                             "l'estimation (famille H : condition du premier",
                             "ordre, convergence multi-demarrages) ; un ECHEC y",
                             "est signale sans bloquer le calcul.")),
              helpText("La table est celle du calcul affiche, non de la saisie en",
                       "cours : apres une modification, relancer les calculs."),
              tableOutput("tab_controles"))
        ),

        # ------------------------------ TESTS -----------------------------
        tabPanel(
          "Tests statistiques",
          br(),
          tabsetPanel(
            tabPanel(
              "Resultats", br(),
              div(class = "bloc",
                  helpText(HTML(paste(
                    "Nature de la p-value retenue :",
                    "<b style='color:#1E8449'>exacte</b> &gt;",
                    "<b style='color:#00468C'>Monte-Carlo</b> &gt;",
                    "p non simul&eacute;e (<b style='color:#B9770E'>asymptotique</b> ou",
                    "<b style='color:#6E2C00'>approx. n fini</b>).",
                    "Quand la p Monte-Carlo manque, la p non simul&eacute;e n'est jamais retenue",
                    "&agrave; sa place : sauf p exacte, la ligne ne porte aucune",
                    "p-value retenue.",
                    "La nature <b style='color:#6E2C00'>approx. n fini</b> (Anscombe-Glynn, T &gt;= 20)",
                    "est une p non simul&eacute;e qui approche la loi de la statistique &agrave; n fini",
                    "sous &eacute;chantillon i.i.d. normal ; elle occupe le rang de l'asymptotique",
                    "sans &ecirc;tre une loi limite, et ne vaut que si cette hypoth&egrave;se tient.",
                    "Les p-values <b style='color:#7D3C98'>sous le mod&egrave;le auxiliaire pond&eacute;r&eacute;</b>",
                    "(TOST) sont hors hi&eacute;rarchie : sauf &eacute;quivalence non d&eacute;montrable",
                    "(r&egrave;gle R14 : ligne en diagnostic, p non retenue), elles ne sont retenues",
                    "que faute de p exacte ou Monte-Carlo sous le mod&egrave;le r&eacute;glementaire,",
                    "et ne sont pas exactes au sens de l'outil.",
                    "La p du test de Pitman est exacte par permutation lorsque l'&eacute;num&eacute;ration",
                    sprintf("est compl&egrave;te (T &lt;= %d), Monte-Carlo sinon.", T_MAX_ENUM_PERMUTATION),
                    "La s&eacute;lection des tests affich&eacute;s se r&egrave;gle",
                    "dans le sous-onglet <i>Personnalisation</i>."))),
                  radioButtons("vue_tests", "Niveau de detail", inline = TRUE,
                               choices = c("Synthese" = "synth", "Detail" = "detail"),
                               selected = "synth"),
                  helpText(class = "hors-impression",
                           HTML(paste("Pour imprimer le tableau d&eacute;taill&eacute;, pr&eacute;f&eacute;rer",
                                      "l'orientation paysage.")))),
              uiOutput("tests_par_hypothese")
            ),
            tabPanel(
              "Personnalisation", br(),
              div(class = "bloc",
                  h4("Selection des tests"),
                  helpText(HTML(paste(
                    "Chaque ligne de test peut &ecirc;tre conserv&eacute;e ou retir&eacute;e de la",
                    "restitution, sans effet sur le calcul.",
                    "M&eacute;thode lognormale : Durbin-Watson, suites, sup-F, OLS-CUSUM et",
                    "Grubbs sont aussi calcul&eacute;s sur les <i>ratios bruts</i>, en lignes",
                    "&agrave; part.",
                    "Quand &pi;<sub>t</sub> estim&eacute; est constant (&delta; estim&eacute; au",
                    "bord 1, ou volumes constants), ces lignes sur ratios bruts sont des",
                    "diagnostics, sans verdict ni p-value retenue : la ligne homologue sur",
                    "les r&eacute;sidus standardis&eacute;s z<sub>t</sub> fait foi, qu'elle",
                    "porte ou non un verdict (r&egrave;gle R15).",
                    "Quand &pi;<sub>t</sub> estim&eacute; varie, le verdict &eacute;ventuel des",
                    "lignes sur ratios bruts repose sur la p-value de Monte-Carlo.",
                    "&Agrave; T = 8, les lois asymptotiques sont peu fiables.",
                    "<br><b>Par d&eacute;faut</b> : variantes secondaires et lignes sur ratios",
                    "bruts retir&eacute;es."))),
                  fluidRow(
                    column(4, actionButton("sel_defaut", "Retablir la selection par defaut")),
                    column(4, actionButton("sel_tout", "Tout conserver")),
                    column(4, actionButton("sel_rien", "Tout retirer"))),
                  br(),
                  uiOutput("panneau_personnalisation"))
            )
          )
        ),

        # ---------------------------- GRAPHIQUES --------------------------
        tabPanel("Graphiques", br(), uiOutput("onglets_graphiques")),

        # --------------------------- CALIBRATION --------------------------
        tabPanel(
          "Calibration",
          br(),
          div(class = "bloc",
              h4("Parametre retenu"),
              uiOutput("bloc_final")),
          div(class = "bloc",
              h4(paste("Parametre standard remplace (art. 218, paragraphe 1) et bareme de",
                       "credibilite (annexe XVII, section G)")),
              uiOutput("derogations"),
              tableOutput("tab_param_std")),
          div(class = "bloc",
              h4(textOutput("titre_calibration", inline = TRUE)),
              tableOutput("tab_calibration")),
          div(class = "bloc",
              h4("Valeurs candidates"),
              fluidRow(column(6, tableOutput("tab_candidats")),
                       column(6, sortie_graphique("g_calib", "280px")))),
          div(class = "bloc",
              h4("Robustesse du calibrage"),
              tableOutput("tab_robustesse"))
        ),

        # -------------------------- DESCRIPTIF ----------------------------
        tabPanel(
          "Descriptif et journal",
          br(),
          div(class = "bloc", h4("Statistiques descriptives"),
              tableOutput("tab_desc")),
          div(class = "bloc", h4("Journal d'execution (tracabilite)"),
              verbatimTextOutput("tab_meta")),
          div(class = "bloc", h4("Export"),
              uiOutput("bloc_export"))
        )
      )
    )),

    # ------------------------ PANNEAU DE PARAMETRES (DROITE) --------------
    tagAppendAttributes(class = "hors-impression", column(
      width = 3,
      div(class = "bloc",
          h4("Parametres de calcul"),
          selectInput("methode", "Methode (annexe XVII)", CHOIX_METHODE),
          helpText(textOutput("aide_methode", inline = TRUE)),
          radioButtons("annexe", "Perimetre", inline = TRUE,
                       choices = c("Non-vie (annexe II)" = "II",
                                   "Sante non-SLT (annexe XIV)" = "XIV"),
                       selected = "II"),
          uiOutput("choix_segment"),
          # Date de reference du calcul et declarations (issue #504, ADR
          # 0019, point 7). Champ de TEXTE vide au depart, transmis tel quel
          # (forme AAAA-MM-JJ) : pas de dateInput, qui presente la date du
          # jour du poste client, ni de valeur par defaut (decision D-S3-5).
          # Le moteur seul en deduit le texte applicable et dit si une
          # declaration est exigee (engine_valider_declarations()) ; aucune
          # date ni aucun segment n'est compare ici. Les deux declarations,
          # sans preselection (selected = character(0) : NULL tant qu'aucun
          # choix n'est fait), s'affichent selon la methode seule, comme la
          # nature des donnees. Une troisieme declaration, activite_perequation,
          # s'affiche quand le moteur l'exige (output.perequation_requise,
          # ADR 0022, point 6).
          textInput("date_reference",
                    "Date de reference du calcul (AAAA-MM-JJ, declaration obligatoire)",
                    value = "", placeholder = "AAAA-MM-JJ"),
          helpText("Date de reference du SCR dans lequel sigma_USP est employe ;",
                   "elle fixe le texte applicable au parametre standard, deduit par",
                   "le moteur. Aucune valeur par defaut."),
          conditionalPanel("input.methode == 'premium'",
                           radioButtons("reassurance_np",
                                        "Reassurance non proportionnelle en place (declaration)",
                                        choices = c("Oui" = "oui", "Non" = "non"),
                                        selected = character(0), inline = TRUE),
                           helpText("Reassurance non proportionnelle couvrant ce segment, en",
                                    "place pour les douze mois suivant la date de reference",
                                    "et prise en compte comme technique d'attenuation du",
                                    "risque. Le moteur dit si elle est exigee pour ce calcul ;",
                                    "ailleurs, elle est consignee sans effet.")),
          conditionalPanel("input.methode != 'premium'",
                           radioButtons("cdd_qualifiante",
                                        paste("Couverture pour developpements defavorables",
                                              "qualifiante (declaration)"),
                                        choices = c("Oui" = "oui", "Non" = "non"),
                                        selected = character(0), inline = TRUE),
                           helpText("Art. 117, paragraphe 4, ou art. 148, paragraphe 4, dans",
                                    "leur version modifiee par le reglement delegue (UE)",
                                    "2026/269. Le moteur dit si elle est exigee pour ce calcul ;",
                                    "ailleurs, elle est consignee sans effet.")),
          # Activite soumise a un systeme de perequation (issues #634 et #670,
          # ADR 0022, point 6, et 0024, point 9) : trois choix sans
          # preselection (NULL tant qu'aucun choix n'est fait), "entierement"
          # et "en_partie" transmis tels quels, "non" transmis FALSE, jamais
          # TRUE. Seuls les intitules courts sont ecrits ici : l'objet
          # declare, la definition des trois etats et les exigences de donnees
          # sont des constantes du moteur. Question montree seulement quand le
          # moteur dit la declaration exigee pour la methode, le segment et
          # l'annexe saisis (output.perequation_requise, lu dans
          # engine_valider_declarations() par le serveur) ; aucun segment n'est
          # compare ici. Masque : NULL transmis (declaration_saisie()).
          conditionalPanel("output.perequation_requise",
                           radioButtons("activite_perequation",
                                        paste("Activite soumise a un systeme de perequation",
                                              "(declaration, art. 149)"),
                                        choices = c("Entierement soumise" = "entierement",
                                                    "Soumise en partie seulement" = "en_partie",
                                                    "Non soumise" = "non"),
                                        selected = character(0)),
                           # Trois paragraphes : objet declare, definitions
                           # (une par ligne, dans l'ordre des choix), exigences.
                           helpText(paste0(toupper(substr(LIBELLE_ACTIVITE_PEREQUATION, 1L, 1L)),
                                           substring(LIBELLE_ACTIVITE_PEREQUATION, 2L), "."),
                                    "Question posee quand le moteur l'exige pour ce calcul,",
                                    "sans valeur par defaut."),
                           helpText(sprintf("Entierement soumise : %s.",
                                            DEFINITIONS_ETATS_PEREQUATION[["entierement"]]),
                                    tags$br(),
                                    sprintf("Soumise en partie seulement : %s.",
                                            DEFINITIONS_ETATS_PEREQUATION[["en_partie"]]),
                                    tags$br(),
                                    sprintf("Non soumise : %s.",
                                            DEFINITIONS_ETATS_PEREQUATION[["non_soumise"]])),
                           helpText("Cas d'une activite entierement soumise.",
                                    EXIGENCES_DONNEES_PEREQUATION)),
          # Nature des donnees (issue #55, decision M13) : declaration
          # obligatoire pour la methode du risque de primes, SANS
          # preselection (selected = character(0) : aucune case cochee,
          # input$nature_donnees vaut NULL). Le refus en l'absence de
          # declaration est celui du moteur (engine_valider_donnees()).
          conditionalPanel("input.methode == 'premium'",
                           radioButtons("nature_donnees",
                                        "Nature des donnees (declaration obligatoire)",
                                        choices = c("Brutes de reassurance (annexe XVII, B(2)(c))" = "brutes",
                                                    "Nettes de reassurance (annexe XVII, B(2)(d))" = "nettes"),
                                        selected = character(0)),
                           helpText("Brutes : sigma standard = sigma brut de l'annexe.",
                                    "Nettes : sigma standard = facteur NP x sigma brut ;",
                                    "selon le texte applicable a la date de reference, le",
                                    "facteur NP standard s'applique sans condition ou",
                                    "seulement si une reassurance non proportionnelle est",
                                    "declaree (100 % sinon) ; donnees ajustees de la",
                                    "reassurance et des vehicules de titrisation,",
                                    "conformement aux contrats en place pour les douze",
                                    "mois a venir (B(2)(d)).",
                                    "Activite declaree entierement soumise a un systeme de",
                                    "perequation : l'ecart type de l'acte d'execution",
                                    "remplace le sigma brut de l'annexe.")),
          checkboxInput("sigma_manuel", "Saisir sigma standard manuellement", FALSE),
          conditionalPanel("input.sigma_manuel",
                           numericInput("sigma_std", "sigma standard",
                                        value = 0.10, min = 0.01, max = 1, step = 0.005),
                           helpText("Saisie libre : derogation au parametre reglementaire,",
                                    "signalee dans les resultats et le rapport fige.")),
          numericInput("profondeur", "Profondeur T retenue", value = T_INIT,
                       min = PROFONDEUR_MIN, max = PROFONDEUR_MAX, step = 1),
          conditionalPanel("input.methode == 'reserve2'",
            helpText("Le triangle de l'onglet Donnees garde sa dimension ; T ne fixe",
                     "que celle du triangle par defaut charge par \"Reinitialiser les",
                     "donnees\".")),
          conditionalPanel("input.methode != 'reserve2'",
            helpText("Le moteur retient les T annees les plus recentes de la grille",
                     "de l'onglet Donnees ; les annees plus anciennes sont ecartees",
                     "et la troncature est signalee.")),
          numericInput("B", "Replications bootstrap B", value = 999, min = B_MIN_USAGE,
                       max = 9999, step = 100),
          helpText("L'erreur de Monte-Carlo decroit en 1/sqrt(B) ; elle est",
                   "independante de la qualite de l'approximation liee a T.",
                   "B + 1 > 4/alpha requis pour que l'ECHEC bilateral reste atteignable."),
          # Bornes du champ : celles du domaine du moteur, 0 < alpha <
          # SEUIL_ECHEC_SENS_REJETER (.engine_verifier_usage(), #542), lues a la
          # constante du moteur charge. Les bornes du champ sont inclusives : 0 et
          # SEUIL_ECHEC_SENS_REJETER y restent saisissables, et c'est le moteur,
          # seul controle metier, qui les refuse (bandeau d'erreur d'usage).
          numericInput("alpha", "Seuil alpha des verdicts", value = 0.10,
                       min = 0, max = SEUIL_ECHEC_SENS_REJETER, step = 0.01),
          helpText(sprintf(paste("Seuil strictement compris entre 0 et %1$s : le moteur",
                                 "refuse 0, %1$s et toute valeur au-dela."),
                           .num_fr(SEUIL_ECHEC_SENS_REJETER, "%.2f"))),
          uiOutput("avert_b_alpha"),
          hr(),
          h5("Test d'equivalence de la constante"),
          checkboxInput("delta_apriori", "Marge Delta fixee a priori", FALSE),
          conditionalPanel("!input.delta_apriori",
                           numericInput("theta_equiv", "Marge theta, fraction de la perte moyenne (0,10 = 10 %)",
                                        value = 0.10, min = 0.01, max = 0.95, step = 0.01)),
          conditionalPanel("input.delta_apriori",
                           numericInput("delta_equiv", "Marge Delta (unite monetaire)",
                                        value = 8, min = 0, step = 0.5)),
          helpText("Loi de Student approchee dans les deux cas (poids estimes), y compris",
                   "pour une marge fixee a priori. Une marge en fraction de la perte",
                   "moyenne depend en outre des donnees."),
          numericInput("seed", "Graine (reproductibilite)", value = 20260831, step = 1),
          hr(),
          actionButton("go", "Relancer les calculs", class = "btn-primary",
                       width = "100%", icon = icon("play")),
          br(), br(),
          helpText("Les modifications des donnees ou des parametres ne declenchent",
                   "aucun calcul : seul ce bouton appelle run_engine().")),
      div(class = "bloc",
          h4("Etat"),
          uiOutput("etat"))
    ))
  )
)

# ---------------------------------------------------------------------------
# APERCU DE VALIDATION : fonctions de premier niveau (issue #183), evaluees
# hors Shiny par tests/unitaires/test_application.R. Aucun calcul : elles
# choisissent ce qui est transmis au moteur et quand l'apercu s'affiche.
# ---------------------------------------------------------------------------

# Segment et annexe transmis au moteur : couple lu dans la cle du catalogue
# (SEGMENTS$cle, "XIV-3") que rend le champ Segment, si l'annexe de la cle est
# celle du panneau ; NULL sinon (champ non encore recu, cle d'une autre annexe
# le temps que la liste suive un changement de perimetre, valeur inattendue).
# Seule lecture de la cle (issue #723) : le numero seul existait dans les deux
# annexes, et le segment 3 de l'annexe II etait calcule comme celui de
# l'annexe XIV. La cle est comparee comme chaine au catalogue, sans
# conversion, donc sans avertissement R (issue #183, constat 1).
segment_recevable <- function(cle, a) {
  if (!is.atomic(cle) || length(cle) != 1L || is.na(cle) ||
      !is.atomic(a) || length(a) != 1L || is.na(a)) return(NULL)
  i <- match(as.character(cle), SEGMENTS$cle)
  if (is.na(i) || SEGMENTS$annexe[i] != as.character(a)) return(NULL)
  list(segment = as.integer(SEGMENTS$segment[i]), annexe = SEGMENTS$annexe[i])
}

# Methode transmise a engine_valider_declarations() avant le clic (issue
# #504) : la valeur saisie si c'est l'un des choix du panneau
# (CHOIX_METHODE), NULL sinon (champ pas encore lu, valeur inattendue,
# inatteignable depuis l'interface). Le moteur leve une erreur d'usage
# (stop()) pour une methode hors de son domaine : l'apercu n'en montre
# aucune ; au clic, run_engine() leve la meme erreur, restituee par
# conserver(). Garde de la meme nature que segment_recevable().
methode_recevable <- function(m) {
  if (is.character(m) && length(m) == 1L && !is.na(m) && m %in% CHOIX_METHODE) m else NULL
}

# Titre du bloc des erreurs de l'apercu (issue #183, constat 2) : le moteur
# y renvoie aussi bien les refus de la profondeur T que ceux des donnees ;
# le titre ne nomme donc pas les donnees. Le texte des erreurs, lui, est
# celui du moteur, inchange.
TITRE_APERCU_REFUS <- "Saisie non exploitable :"

# Profondeur coherente avec la grille (issue #183, constat 3) : apres un
# import de n annees, le champ T n'est mis a jour par updateNumericInput()
# qu'a la fin de l'observateur ; pendant un cycle, l'apercu verrait la
# nouvelle grille avec l'ancien T. T_attendu vaut n tant que le champ n'a
# pas ete relu apres l'import, NULL sinon. Retourne FALSE si l'apercu ne
# doit pas etre evalue (champ T pas encore aligne sur l'import).
profondeur_coherente <- function(T_saisi, T_attendu) {
  if (is.null(T_attendu)) return(TRUE)
  is.numeric(T_saisi) && length(T_saisi) == 1L && !is.na(T_saisi) &&
    T_saisi == T_attendu
}

# Profondeur attendue apres un import de n annees (issue #183, reprise) :
# n si le champ T peut prendre cette valeur (entier dans [PROFONDEUR_MIN ;
# PROFONDEUR_MAX], bornes du numericInput), NULL sinon. Hors des bornes,
# rien ne garantit que le navigateur transmette n apres
# updateNumericInput() : une garde posee a n pourrait ne jamais etre levee
# et figer l'apercu. Elle n'est donc pas posee ; l'apercu s'evalue alors
# avec la valeur courante du champ, comme avant #183. Depuis #286, une serie
# importee de plus de T_max annees est refusee avant cet appel
# (refus_dimension_series()), et la reinitialisation des series appelle
# avec T = 8 : la branche n > T_max n'est plus atteinte par les appelants
# de l'application et reste une garde defensive (seule n < T_min l'est,
# a l'import).
profondeur_attendue_import <- function(n, T_min = PROFONDEUR_MIN, T_max = PROFONDEUR_MAX) {
  if (!is.numeric(n) || length(n) != 1L || !is.finite(n) || n != round(n) ||
      n < T_min || n > T_max) return(NULL)
  as.integer(n)
}

# ---------------------------------------------------------------------------
# REINITIALISATION ET DIMENSION DU TRIANGLE : fonctions de premier niveau
# (issue #155), evaluees hors Shiny par tests/unitaires/test_application.R.
# Decision du mainteneur Q-R7-2, option (A) : le triangle n'est jamais
# redimensionne implicitement (ni au demarrage, ni a l'import d'une serie,
# ni au changement de T) ; seule "Reinitialiser les donnees" change sa
# dimension, en chargeant le triangle par defaut de T annees d'accident.
# ---------------------------------------------------------------------------

# Profondeur du jeu par defaut charge par "Reinitialiser les donnees" : T
# saisi s'il est recevable pour un simple chargement (motif du moteur,
# engine_valider_profondeur(), borne T_min = 1 ; au-dela de 8 annees, le
# triangle par defaut est prolonge, issue #108) ; sinon (champ vide, NA,
# non entier, < 1 ; issue #100), la profondeur du jeu par defaut des
# series, T_defaut. Un T recevable superieur a T_max (PROFONDEUR_MAX, borne
# du champ T) est plafonne a T_max (issue #194, decision du mainteneur
# Q-R10-1 (A), qui revient sur l'absence de borne superieure de #108) :
# borne d'interface, non metier (le moteur accepte tout triangle fourni de
# T >= 1), qui evite de figer l'application sur le rendu de la grille.
# Retourne list(T, erreurs, plafonnement) : erreurs est vide si le T saisi
# est recevable, porte le motif sinon ; plafonnement est vide sauf si T a
# ete plafonne, et porte alors le message qui nomme T saisi et T retenu.
profondeur_reinitialisation <- function(T, T_defaut = nrow(DONNEES_DEFAUT),
                                        T_max = PROFONDEUR_MAX) {
  err <- if (is.null(T) || (length(T) == 1L && is.na(T))) "Profondeur T : champ vide."
         else engine_valider_profondeur(T, n = Inf, T_min = 1)
  if (length(err)) return(list(T = T_defaut, erreurs = err, plafonnement = character(0)))
  if (T <= T_max) return(list(T = T, erreurs = err, plafonnement = character(0)))
  list(T = as.integer(T_max), erreurs = err,
       plafonnement = sprintf("Profondeur T = %s au-dela du maximum de %d : T = %d retenu.",
                              format(T, scientific = FALSE), as.integer(T_max), as.integer(T_max)))
}

# Jeu charge par "Reinitialiser les donnees" : triangle par defaut de T
# annees d'accident (reserve no 2), jeu par defaut des series sinon (ses 8
# annees, quelle que soit T : la grille des series n'est pas alignee sur T,
# issue #134).
jeu_reinitialise <- function(mw, T) if (isTRUE(mw)) triangle_defaut(T) else DONNEES_DEFAUT

# Message de "Reinitialiser les donnees" : la dimension du triangle charge
# est nommee, seul changement de dimension du triangle (Q-R7-2 (A)).
message_reinitialisation <- function(mw, T) {
  if (isTRUE(mw)) sprintf("Donnees reinitialisees : triangle par defaut %d x %d.",
                          as.integer(T), as.integer(T))
  else sprintf("Donnees reinitialisees : series par defaut de %d annees, T = %d.",
               as.integer(T), as.integer(T))
}

# Profondeur affichee apres "Reinitialiser les donnees" (issue #212, regle
# "T = donnees chargees" du mainteneur du 14/10/2026). Reserve no 2 :
# profondeur_reinitialisation() du T saisi (triangle par defaut de T
# annees, T plafonne a PROFONDEUR_MAX, issue #194). Methodes lognormales :
# le jeu charge est toujours celui des series par defaut (jeu_reinitialise())
# ; T vaut son nombre d'annees, quel que soit le T saisi, qui n'est ni
# plafonne ni controle. Auparavant, le champ T gardait le T saisi (12, 40)
# ou passait a 40 (T = 200 saisi) avec des series de 8 annees chargees.
# Retourne la liste de profondeur_reinitialisation().
profondeur_apres_reinitialisation <- function(mw, T, T_series = nrow(DONNEES_DEFAUT)) {
  if (isTRUE(mw)) return(profondeur_reinitialisation(T))
  list(T = as.integer(T_series), erreurs = character(0), plafonnement = character(0))
}

# ---------------------------------------------------------------------------
# SERVEUR : collecte des entrees, appel du moteur, affichage
# ---------------------------------------------------------------------------
server <- function(input, output, session) {

  donnees   <- reactiveVal(DONNEES_INIT)     # methodes lognormales
  triangle  <- reactiveVal(TRIANGLE_INIT)    # methode Merz-Wuthrich
  resultat  <- reactiveVal(NULL)
  # Entrees transmises a run_engine() pour le resultat affiche (issue #725),
  # gardees a cote de lui, jamais dans l'objet ; et texte du signal de
  # resultat perime, seule source du bloc Etat et de la tete des onglets.
  entrees_calcul <- reactiveVal(NULL)
  signal_perime  <- reactiveVal(NULL)
  # Version de la grille de saisie (issue #155, constat c) : incrementee par
  # "Reinitialiser les donnees", par un import abouti, par l'ajout ou le
  # retrait d'une ligne et par un changement de methode (issue #722, voir ces
  # observateurs). Une reactiveVal ne
  # se reinvalide pas si la nouvelle valeur est identical() a l'ancienne :
  # sans ce compteur, reinitialiser des donnees qui valent deja le jeu par
  # defaut ne relancait pas le rendu de la grille (mesure par testServer),
  # et les champs du navigateur pouvaient garder la saisie.
  version_grille <- reactiveVal(0L)
  selection <- reactiveVal(NULL)             # personnalisation des tests
  # Table des tests du dernier calcul abouti : sert aux boutons "Tout conserver"
  # et "Tout retirer" pendant un refus, ou TB() est indisponible (#380).
  table_tests_gardee <- reactiveVal(NULL)
  version_tests <- reactiveVal(0L)           # numero du calcul, dans les identifiants du panneau (#380)
  # Motif du dernier calcul non abouti, remis a NULL des qu'un calcul aboutit.
  dernier_refus <- reactiveVal(NULL)
  est_mw <- reactive(identical(input$methode, "reserve2"))
  # Famille de donnees de la methode du panneau : "LN" (series, communes a
  # "premium" et "reserve1") ou "MW" (triangle). Les statuts de demarrage et
  # d'import sont ranges et affiches par famille (issue #726).
  famille_donnees <- function() if (est_mw()) "MW" else "LN"
  # Statut du chargement des fichiers d'echange au demarrage (charger_ln(),
  # charger_mw()), par famille ; efface par une reinitialisation ou un import
  # reussi de la famille concernee.
  statut_demarrage <- reactiveVal(list(LN = CHARGE_LN$statut, MW = CHARGE_MW$statut))
  effacer_statut_demarrage <- function() {
    st <- statut_demarrage(); st[famille_donnees()] <- list(NULL)
    statut_demarrage(st)
  }
  output$statut_demarrage <- renderUI({
    st <- statut_demarrage()[[famille_donnees()]]
    if (is.null(st)) return(NULL)
    statut_ui(st)
  })
  # Marge du test d'equivalence telle que transmise au moteur (au clic comme
  # dans la validation en direct) ; le controle de son domaine est fait par
  # engine_valider_donnees().
  marge_theta <- function() if (isTRUE(input$delta_apriori)) 0.10 else input$theta_equiv
  marge_delta <- function() if (isTRUE(input$delta_apriori)) input$delta_equiv else NULL
  # Nature des donnees transmise au moteur : la declaration de l'utilisateur
  # pour la methode du risque de primes (NULL tant qu'aucun choix n'est
  # fait : le moteur refuse alors le calcul), rien pour les methodes de
  # reserve (issue #55).
  nature_saisie <- function() if (identical(input$methode, "premium")) input$nature_donnees else NULL
  # Date de reference du calcul transmise au moteur (issue #504, ADR 0019,
  # point 7) : la chaine saisie, telle quelle ; champ vide (ou absent) :
  # NULL, c'est-a-dire "non declaree", jamais la date du jour. Aucun
  # controle de forme ici : une saisie non recevable (blancs, autre format)
  # est transmise et refusee par le moteur, avec son motif.
  date_saisie <- function() {
    v <- input$date_reference
    if (is.null(v) || identical(v, "")) NULL else v
  }
  # Declaration transmise au moteur (issue #504) : "reassurance_np" pour la
  # methode du risque de primes, "cdd_qualifiante" pour les methodes de
  # reserve, comme l'affichage du panneau (methode seule) ; NULL tant
  # qu'aucun choix n'est fait ("non declaree") et pour la declaration non
  # affichee. "oui" / "non" deviennent TRUE / FALSE ; toute autre valeur est
  # transmise telle quelle, et le moteur la refuse sans conversion.
  # "activite_perequation" (issue #634, ADR 0022, point 6) : affichee, et
  # transmise, quand le moteur la dit exigee (perequation_requise()) ; ses
  # choix "entierement" et "en_partie" sont transmis tels quels, "non" devient
  # FALSE, et aucun ne vaut "oui" (issue #670, ADR 0024, point 9).
  declaration_saisie <- function(nom) {
    affichee <- if (identical(nom, "reassurance_np")) identical(input$methode, "premium")
                else if (identical(nom, "activite_perequation")) perequation_requise()
                else !identical(input$methode, "premium")
    v <- input[[nom]]
    if (!affichee || is.null(v)) NULL
    else if (identical(v, "oui")) TRUE
    else if (identical(v, "non")) FALSE
    else v
  }
  # Motifs d'avant clic de la date de reference et des declarations (issue
  # #504, ADR 0019, point 7) : ceux d'engine_valider_declarations(), appelee
  # telle quelle avec les entrees transmises au clic ; aucune regle ici.
  # Gardes de l'apercu : methode_recevable(), segment_apercu() et
  # annexe_apercu() (le moteur leve stop() pour une methode, une annexe ou un
  # segment hors de son domaine) ; methode non recevable : aucun motif.
  # Places en tete de l'apercu et des deux refus "non lance", comme en tete
  # de validation$erreurs au clic.
  motifs_declarations <- function() {
    m <- methode_recevable(input$methode)
    if (is.null(m)) return(character(0))
    engine_valider_declarations(m, segment = segment_apercu(), annexe = annexe_apercu(),
                                nature_donnees = nature_saisie(),
                                date_reference = date_saisie(),
                                reassurance_np = declaration_saisie("reassurance_np"),
                                cdd_qualifiante = declaration_saisie("cdd_qualifiante"),
                                activite_perequation =
                                  declaration_saisie("activite_perequation"))$erreurs
  }
  # Declaration de perequation exigee pour la methode, le segment et l'annexe
  # saisis (issue #634, ADR 0022, point 6) : lue dans
  # engine_valider_declarations()$perequation_requise, appelee avec les seuls
  # arguments dont la regle depend ; aucune regle ici. Gardes de l'apercu
  # (methode_recevable(), segment_apercu(), annexe_apercu()) : methode non
  # recevable ou segment hors de l'annexe : FALSE (question masquee).
  # output$perequation_requise pilote l'affichage du choix (conditionalPanel
  # du panneau), evalue meme masque (suspendWhenHidden = FALSE) ; valeur
  # logique (true / false cote navigateur). Fonction a arguments (...) : la
  # session reelle l'appelle avec name et shinysession, la session simulee
  # de testServer() avec (session, name), comme une fonction render*().
  perequation_requise <- reactive({
    m <- methode_recevable(input$methode)
    if (is.null(m)) return(FALSE)
    isTRUE(engine_valider_declarations(m, segment = segment_apercu(),
                                       annexe = annexe_apercu())$perequation_requise)
  })
  output$perequation_requise <- function(...) perequation_requise()
  outputOptions(output, "perequation_requise", suspendWhenHidden = FALSE)

  # Retour anticipe de observeEvent(input$go) : on retire le resultat du
  # calcul precedent (il ne correspond plus aux donnees affichees, et il ne
  # doit plus pouvoir etre exporte) et on enregistre le motif, qui provient du
  # moteur (sauf MOTIF_GRILLE_PERIMEE et MOTIF_SEGMENT_PERIME, ecrits par
  # l'interface). Aucune regle
  # metier ici : l'interface ne fait que restituer.
  # explication : texte place sous les motifs dans le bandeau (EXPLICATION_REFUS
  # par defaut ; EXPLICATION_RETRAIT pour la grille ou le segment perimes, issues
  # #637 et #723).
  refuser <- function(titre, motifs, explication = EXPLICATION_REFUS) {
    # La selection est gardee (#380, decision du 27/10/2026) : TB() exige un
    # resultat, et selection_reportee() la filtre au calcul suivant.
    resultat(NULL); entrees_calcul(NULL); signal_perime(NULL)
    dernier_refus(list(titre = titre, motifs = as.character(motifs),
                       explication = explication))
  }

  # Issue d'un appel a run_engine() (issue #94, suites de #87 et #88).
  # Conserve le resultat et renvoie TRUE si le calcul a abouti ; sinon
  # restitue la situation et renvoie FALSE. La nature de l'echec est lue dans
  # ce que le moteur retourne, sans regle metier : erreur R (try-error),
  # ok = FALSE avec validation$erreur_r (defaut de calcul intercepte), ok =
  # FALSE sans (refus). Le message R et la pile ne vont qu'au journal.
  conserver <- function(res, entrees = NULL) {
    if (inherits(res, "try-error")) {
      cond <- attr(res, "condition")
      journaliser("Erreur d'usage : run_engine() a leve une erreur R",
                  c(paste("message :", conditionMessage(cond)),
                    paste("appel :", paste(deparse(conditionCall(cond), nlines = 1L), collapse = ""))))
      # Message de l'erreur d'usage : texte du moteur, qui nomme l'argument
      # rejete (.engine_verifier_usage(), issue #88).
      refuser(TITRE_ERREUR, c(conditionMessage(cond), AIDE_USAGE))
      # Le message du moteur n'est restitue qu'une fois, au bandeau (#543) ; la
      # notification est un texte fixe qui renvoie au bandeau, comme pour les
      # autres refus (#226).
      showNotification("Erreur d'usage : aucun resultat n'est produit (voir le bandeau).",
                       type = "error", duration = 15)
      return(FALSE)
    }
    if (isTRUE(res$ok)) {
      # Personnalisation gardee ligne par ligne (#380, decision du 27/10/2026) :
      # une ligne qui existe encore dans ce calcul garde sa case,
      # une ligne nouvelle prend son defaut ; le numero du calcul change les
      # identifiants du panneau (aucune valeur perimee du navigateur n'est lue).
      tb_res <- engine_table_tests(res)
      selection(selection_reportee(selection(), tb_res))
      table_tests_gardee(tb_res)
      version_tests(version_tests() + 1L)
      entrees_calcul(entrees); signal_perime(NULL)
      resultat(res); dernier_refus(NULL)
      return(TRUE)
    }
    # Tous les motifs du moteur, sans plafond (issue #287, option (a)).
    motifs <- res$validation$erreurs
    er <- res$validation$erreur_r
    if (!is.null(er)) {
      journaliser("Defaut de calcul intercepte par le moteur (validation$erreur_r)",
                  c(paste("message :", er$message), paste("appel :", er$appel),
                    paste("origine :", er$origine),
                    paste("pile :", paste(er$pile, collapse = " > "))))
      refuser(TITRE_DEFAUT, c(motifs, AIDE_DEFAUT))
      showNotification("Defaut de calcul : aucun resultat n'est produit (voir le bandeau).",
                       type = "error", duration = 15)
      return(FALSE)
    }
    # Champ T vide : input$profondeur vaut NA et le moteur refuse (issue
    # #87) ; l'interface dit seulement quel champ est en cause.
    if (!est_mw() && (is.null(input$profondeur) || is.na(input$profondeur)))
      motifs <- c(motifs, AIDE_T_VIDE)
    refuser(TITRE_REFUSE, motifs)
    # Texte fixe d'interface (issue #226), comme le defaut de calcul : un
    # motif du moteur peut depasser 700 caracteres (maximum de
    # vraisemblance non atteint, #188 : 772 sur le scenario de l'issue),
    # illisible dans une notification. Le motif complet est dans le
    # bandeau ; ni troncature ni extraction.
    showNotification("Calcul refuse : aucun resultat n'est produit (voir le bandeau).",
                     type = "error", duration = 15)
    FALSE
  }

  output$aide_methode <- renderText({
    if (est_mw())
      paste("Entree : triangle de paiements cumules (n annees d'accident x m annees de",
            "developpement, n \u2265 m), de la dimension lue, importee ou saisie.")
    else paste("Entree : deux vecteurs x_t et y_t sur n annees ; le moteur retient",
               "les T annees les plus recentes.")
  })
  output$titre_donnees <- renderText({
    if (est_mw()) "Triangle de paiements cumules C(i,j)" else "Series x_t et y_t"
  })
  output$aide_donnees <- renderUI({
    if (est_mw())
      helpText(HTML(paste("Lignes : annees d'accident i = 0..I. Colonnes : annees de",
        "developpement j = 0..J. Seule la partie superieure gauche (i + j &le; I) est",
        "observee ; les cellules restantes sont laiss&eacute;es vides. Un triangle a",
        "plus d'annees d'accident que de developpement (I &gt; J) s'obtient par import",
        "ou par le fichier de demarrage ; la reinitialisation charge un triangle carre.",
        "Fichier importe : une ligne par annee d'accident, une colonne par annee de",
        "developpement. Un triangle carre transpose n'est pas detecte : il serait",
        "calcule, avec un resultat faux.",
        "Le fichier d'echange est <code>", FICHIER_MW, "</code>.")))
    else
      helpText(HTML(paste("Methode risque de prime : x_t = primes acquises de l'annee",
        "d'accident t ; y_t = pertes agregees : pour les seuls sinistres survenus dans",
        "cette annee, paiements de l'annee + meilleure estimation de la provision a la",
        "fin de cette meme annee, non reestimee depuis (annexe XVII, B(1)(a), lecture",
        "retenue par l'outil). Methode risque de reserve 1 : x_t = meilleure",
        "estimation, au debut de l'exercice t, de la provision pour sinistres a payer ;",
        "y_t = pour ces memes sinistres seulement (aucun sinistre survenu pendant",
        "l'exercice), paiements de l'exercice + meilleure estimation de la provision a",
        "la fin de l'exercice (annexe XVII, C(1)(a)).",
        "Le fichier d'echange est <code>", FICHIER_LN, "</code>.")))
  })

  # Liste des segments de l'annexe choisie. Les libelles et les numeros
  # proviennent du catalogue SEGMENTS de engine.R : aucune valeur reglementaire
  # n'est saisie en dur dans l'interface. Valeur des choix : la cle du
  # catalogue (annexe et numero, "XIV-3"), lue par segment_recevable() (#723).
  output$choix_segment <- renderUI({
    tab <- SEGMENTS[SEGMENTS$annexe == input$annexe, ]
    selectInput("segment",
                sprintf("Segment (annexe %s)", input$annexe),
                setNames(tab$cle, paste0(tab$segment, " - ", tab$libelle)))
  })

  # --- Grille de saisie (interface pure) -----------------------------------
  # Methodes lognormales (issue #134, piste 3 d'architect, decision du
  # mainteneur du 28/09/2026) : la grille des series n'est plus alignee sur
  # T. Elle porte les n annees fournies (import, jeu par defaut, lignes
  # ajoutees ou retirees par les boutons ci-dessous) ; T n'est qu'un
  # parametre du calcul : run_engine() retient les T annees les plus
  # recentes et restitue la troncature (ligne "profondeur" de
  # engine_derogations(), issue #104). Auparavant, reduire T gardait les
  # lignes 1..T, soit les annees les plus ANCIENNES, sans avertissement, et
  # n_fournies valait toujours T.
  # Triangle (reserve no 2, jamais tronque par le moteur ; issue #155,
  # decision Q-R7-2 (A)) : il garde la dimension lue, importee ou saisie.
  # T ne le redimensionne plus : auparavant, un observateur de
  # input$profondeur (ignoreInit = FALSE) le ramenait a T x T au demarrage
  # (T de la serie lognormale), a l'import d'une serie et a chaque
  # changement de T, en gardant le coin [1:k, 1:k] (annees d'accident les
  # plus anciennes) sans avertissement. Seule "Reinitialiser les donnees"
  # change sa dimension (jeu_reinitialise()).

  # Lignes de la grille des series (issue #134) : ajout d'une annee vide en
  # fin de grille (la plus recente), retrait de la derniere ligne. Les
  # valeurs saisies sont relues avant le redimensionnement, sans quoi le
  # nouveau rendu de la grille les remplacerait par celles de donnees().
  # Le retrait d'une ligne renseignee est notifie avec ses valeurs, ecrites
  # sans perte (.num_fr_exact()) : la notification en est la seule trace.
  # version_grille() est incrementee avec donnees() (issue #722) : Shiny garde
  # la derniere valeur recue d'un champ retire de l'ecran, et la ligne ajoutee
  # apres un retrait etait lue avec la valeur retiree tant que le navigateur
  # n'avait pas renvoye le champ vide.
  saisie_courante <- function() {
    sa <- lire_saisie()
    data.frame(t = seq_along(sa$xt), xt = sa$xt, yt = sa$yt)
  }
  # Grille non encore liee (issue #637) : action refusee, donnees() gardee,
  # sans quoi les champs d'une grille precedente y seraient recopies.
  observeEvent(input$ajouter_annee, {
    if (!grille_a_jour()) {
      showNotification(NOTIFICATION_GRILLE_PERIMEE, type = "warning", duration = 8); return()
    }
    d <- saisie_courante()
    donnees(rbind(d, data.frame(t = nrow(d) + 1L, xt = NA_real_, yt = NA_real_)))
    version_grille(version_grille() + 1L)
  })
  observeEvent(input$retirer_annee, {
    if (!grille_a_jour()) {
      showNotification(NOTIFICATION_GRILLE_PERIMEE, type = "warning", duration = 8); return()
    }
    d <- saisie_courante(); n <- nrow(d)
    if (n <= 1L) return()
    if (!is.na(d$xt[n]) || !is.na(d$yt[n]))
      # Virgule decimale (#236) : les deux valeurs sont separees par " ; ".
      showNotification(sprintf("Ligne t = %d retiree (x_t = %s ; y_t = %s).", n,
                               .num_fr_exact(d$xt[n]), .num_fr_exact(d$yt[n])),
                       type = "warning", duration = 8)
    donnees(d[-n, , drop = FALSE])
    version_grille(version_grille() + 1L)
  })

  output$grille_donnees <- renderUI({
    # Dependance au compteur (issue #155, constat c), reportee dans le rendu
    # (attribut data-version) : chaque reinitialisation, import, ajout ou
    # retrait de ligne produit un rendu distinct du precedent, dont les champs
    # portent les valeurs de donnees() ou de triangle().
    version <- version_grille()
    if (est_mw()) {
      # Grille de la dimension du triangle courant (#567, etape 6 de S6) :
      # nrow(tri) lignes i = 0..I, ncol(tri) colonnes j = 0..J (J <= I, un
      # trapeze I > J entrant par import ou fichier de demarrage) ; cellule
      # saisissable si et seulement si mw_cellules_observees() (moteur) la
      # dit observee, aucune regle de forme portee ici.
      tri <- triangle(); obs <- mw_cellules_observees(tri)
      # Tableau HTML plutot que la grille Bootstrap : column(1, ...) alloue un
      # douzieme de la largeur, insuffisant pour afficher des cumules a sept
      # chiffres, et inutilisable au-dela de onze annees de developpement. Le
      # tableau fixe la largeur des cellules et defile horizontalement si
      # necessaire, quelle que soit la dimension du triangle.
      # Largeur adaptee au nombre de chiffres reellement presents. On evite
      # formatC(format = "d"), qui coerce en entier et deborde au-dela de
      # 2,1 milliards ; format(scientific = FALSE) n'a pas cette limite.
      vals <- tri[!is.na(tri)]
      nchif <- if (length(vals))
        max(nchar(format(round(vals), scientific = FALSE, trim = TRUE))) else 6
      largeur <- paste0(max(95, min(150, 55 + 7 * nchif)), "px")
      tags$div(
        style = "overflow-x:auto; padding-bottom:6px", `data-version` = version,
        champ_version_grille(version),
        tags$table(
          class = "triangle",
          tags$thead(tags$tr(
            tags$th("i \\ j"),
            lapply(0:(ncol(tri) - 1), function(j) tags$th(j)))),
          tags$tbody(lapply(seq_len(nrow(tri)), function(i)
            tags$tr(
              tags$th(i - 1),
              lapply(0:(ncol(tri) - 1), function(j) {
                id <- paste0("c_", i - 1, "_", j)
                if (obs[i, j + 1])
                  tags$td(numericInput(id, NULL, value = tri[i, j + 1],
                                       step = 1, width = largeur))
                else tags$td(class = "vide", "\u2014")
              })))))) 
    } else {
      d <- donnees()
      tags$div(`data-version` = version, champ_version_grille(version),
               lapply(seq_len(nrow(d)), function(i) {
        fluidRow(
          column(2, etiquette_t_grille(d$t[i], premiere = (i == 1))),
          column(5, numericInput(paste0("x_", i), if (i == 1) "x_t" else NULL,
                                 value = d$xt[i], step = 0.01)),
          column(5, numericInput(paste0("y_", i), if (i == 1) "y_t" else NULL,
                                 value = d$yt[i], step = 0.01)))
      }))
    }
  })
  # La grille est rendue meme quand l'onglet Donnees est masque (issue #636) :
  # Shiny suspend par defaut la sortie d'un onglet masque, de sorte que les
  # champs c_i_j du triangle n'existaient pas quand "Relancer les calculs"
  # etait cliquee depuis un autre onglet (reserve no 2 choisie sans avoir
  # affiche les donnees : 36 motifs "Cellule observee manquante", mesure au
  # navigateur), et qu'un import ou une reinitialisation termine onglet masque
  # laissait dans le navigateur les champs de l'ancienne grille, relus au clic
  # a la place du triangle() courant. Rendue en permanence, la grille suit
  # triangle() et donnees() ; la lecture d'un champ absent reste NA (refus
  # visible du moteur), jamais une valeur stockee substituee en silence.
  outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)

  # Version de la grille liee par le navigateur (issue #637). Un import,
  # une reinitialisation, un ajout ou un retrait de ligne (issue #722) ecrit
  # triangle() ou donnees() et incremente version_grille() tout de suite, comme
  # un changement de methode, qui redessine la grille ; les
  # champs de la nouvelle grille ne sont recus qu'apres son rendu et sa liaison
  # par le navigateur (232 a 304 ms mesures, issue #637). Dans cette fenetre,
  # les champs c_i_j et x_i / y_i recus sont ceux de la grille precedente. Le
  # champ cache CHAMP_VERSION_GRILLE, rendu dans la grille avec la valeur de
  # version_grille() et lie dans le meme lot que ses champs, dit si les champs
  # recus sont ceux de la grille courante. Fonction unique, consultee par
  # tous les lecteurs de la grille : clic de "Relancer les calculs", recopie
  # au changement de methode, apercu, "Ajouter une annee" et "Retirer la
  # derniere ligne", export des donnees. Champ absent, NULL, de longueur
  # differente de 1, non numerique ou NA : grille non a jour (jamais un
  # succes par comparaison vide) ; de meme si version_grille() n'est pas un
  # nombre unique.
  grille_a_jour <- function() {
    recue <- input[[CHAMP_VERSION_GRILLE]]; courante <- version_grille()
    length(courante) == 1L && is.numeric(courante) && !is.na(courante) &&
      length(recue) == 1L && is.numeric(recue) && !is.na(recue) &&
      recue == courante
  }

  # Lecture des champs de saisie : aucune transformation quantitative ici.
  lire_saisie <- function() {
    d <- donnees(); n <- nrow(d)
    xt <- vapply(seq_len(n), function(i) {
      v <- input[[paste0("x_", i)]]; if (is.null(v)) NA_real_ else as.numeric(v) }, numeric(1))
    yt <- vapply(seq_len(n), function(i) {
      v <- input[[paste0("y_", i)]]; if (is.null(v)) NA_real_ else as.numeric(v) }, numeric(1))
    list(xt = xt, yt = yt)
  }

  # Champs c_i_j de la grille du triangle (#567, etape 6 de S6), aide unique
  # de la lecture et de la recopie au changement de methode : cellules
  # observees du triangle courant, selon mw_cellules_observees() (moteur),
  # dans une matrice de dim(triangle()). Les deux emplois ne different que
  # par le sort d'un champ absent (jamais rendu) : NA (base = NULL, lecture)
  # ou valeur stockee (base = triangle(), recopie). Hors des cellules
  # observees, la matrice garde la valeur de base (NA pour la lecture).
  # Aucune transformation quantitative.
  champs_triangle <- function(base = NULL) {
    tri <- triangle(); obs <- mw_cellules_observees(tri)
    m <- if (is.null(base)) matrix(NA_real_, nrow(tri), ncol(tri)) else base
    for (i in seq_len(nrow(tri))) for (j in seq_len(ncol(tri))) if (obs[i, j]) {
      v <- input[[paste0("c_", i - 1L, "_", j - 1L)]]
      if (!is.null(v)) m[i, j] <- as.numeric(v)
    }
    m
  }

  # Lecture du triangle saisi. Aucune transformation quantitative : seules les
  # cellules observees (mw_cellules_observees(), i + j <= I, j <= J) sont
  # relues, les autres restent NA ; matrice de dim(triangle()).
  lire_triangle <- function() champs_triangle()

  # Conservation de la saisie au changement de methode (issue #497). La grille
  # se redessine a chaque changement de methode (le rendu depend de est_mw(),
  # une reactive : "premium" a "reserve1" la redessine aussi) en repartant de
  # donnees() ou de triangle(), qui ne contiennent pas les valeurs tapees : sans recopie,
  # revenir a la methode precedente restituait les donnees d'origine, sans
  # message, et un calcul relance portait sur elles (mesure par testServer
  # avant correction : x_1 = 999, "reserve2" puis "premium" : x_1 = 104,2 ;
  # c_0_0 = 12345, "reserve1" puis "reserve2" : c_0_0 = 300 ; meme perte de
  # "premium" a "reserve1", ou est_mw() ne change pas). Au changement,
  # les champs de la grille quittee sont recopies dans donnees() ou
  # triangle(), comme le font deja "Ajouter une annee" et "Retirer la derniere
  # ligne" (saisie_courante()). Recopie sans calcul. Un champ absent (entree
  # non encore liee par le navigateur) garde la valeur stockee a la recopie,
  # au lieu d'etre vide (pour le triangle, champs_triangle(base = triangle()),
  # sur les cellules observees de tout triangle I >= J, #567) ; la lecture au
  # clic, elle, lit un champ absent NA, la grille etant rendue meme masquee
  # (outputOptions de grille_donnees, #636). Import et
  # reinitialisation ecrivent donnees() ou triangle() puis redessinent la
  # grille : ils remplacent toujours la saisie, la recopie ne s'executant
  # qu'au changement de methode. version_grille() est incrementee a chaque
  # changement, recopie faite ou non (issue #722) : sinon, une grille non liee
  # (ligne ajoutee, reinitialisation), quittee puis reprise, passait pour a
  # jour des que la grille de l'autre methode, de meme version, etait liee, et
  # ses champs perimes entraient dans le calcul.
  methode_grille <- reactiveVal(NULL)   # methode dont la grille est affichee
  observeEvent(input$methode, {
    prec <- methode_grille()
    methode_grille(input$methode)
    if (is.null(prec)) return()
    # Grille non encore liee apres un import, une reinitialisation (issue
    # #637, variante H1), un ajout ou un retrait de ligne (#722) : les
    # champs recus sont ceux de la grille precedente ; les recopier
    # remettrait triangle() ou donnees() a l'ancien jeu, sans message. Pas
    # de recopie : la valeur stockee (l'import, le jeu reinitialise ou les
    # lignes relues par le bouton, que la grille affiche) est gardee.
    a_jour <- grille_a_jour()
    version_grille(version_grille() + 1L)
    if (!a_jour) return()
    if (identical(prec, "reserve2")) {
      triangle(champs_triangle(base = triangle()))
    } else {
      d <- donnees()
      for (i in seq_len(nrow(d))) {
        vx <- input[[paste0("x_", i)]]; vy <- input[[paste0("y_", i)]]
        if (!is.null(vx)) d$xt[i] <- as.numeric(vx)
        if (!is.null(vy)) d$yt[i] <- as.numeric(vy)
      }
      donnees(d)
    }
  }, priority = 100)

  # Validation en direct : l'appel est fait au moteur, pas reimplemente ici.
  # Segment et annexe transmis comme au clic (issue #131) : l'avertissement
  # de credibilite partielle lit le bareme du segment. Segment non encore
  # choisi (NULL ou vide au demarrage) ou d'une autre annexe (le
  # temps que la liste des segments suive un changement d'annexe) : aucun
  # segment n'est transmis, le moteur lit alors le bareme court par
  # convention et le dit, au lieu d'un refus transitoire (le clic, lui,
  # est refuse, #723). L'annexe n'est
  # transmise qu'avec un segment (sans segment, elle ne determine rien).
  # segment_saisi() : couple (segment, annexe) du panneau, NULL s'il n'est pas
  # recevable ; seul lecteur d'input$segment pour l'apercu, les declarations
  # et le clic.
  segment_saisi <- function() segment_recevable(input$segment, input$annexe)
  segment_apercu <- function() segment_saisi()$segment
  annexe_apercu <- function() if (is.null(s <- segment_saisi())) "II" else s$annexe
  # Profondeur attendue apres un import de series (issue #183, constat 3) :
  # posee par l'import a n si n est dans les bornes du champ T
  # (profondeur_attendue_import()), levee au premier evenement du champ T,
  # quelle qu'en soit la valeur. Tant que le champ n'est pas aligne,
  # l'apercu garde son rendu precedent (req(cancelOutput = TRUE)) au lieu de
  # s'evaluer avec l'ancien T. Si T vaut deja n, profondeur_coherente() est
  # vraie d'emblee, qu'un evenement du champ T suive l'import ou non.
  profondeur_import <- reactiveVal(NULL)
  observeEvent(input$profondeur, profondeur_import(NULL), ignoreInit = TRUE,
               ignoreNULL = FALSE)
  output$validation_live <- renderUI({
    # Grille non encore liee (issue #637) : l'apercu garde son rendu precedent
    # au lieu d'evaluer les champs d'une grille precedente ; il se reevalue a
    # la reception du champ de version.
    req(grille_a_jour(), cancelOutput = TRUE)
    if (!est_mw())
      req(profondeur_coherente(input$profondeur, profondeur_import()), cancelOutput = TRUE)
    v <- if (est_mw()) mw_valider_triangle(lire_triangle(), segment = segment_apercu(),
                                           annexe = annexe_apercu())
         else { sa <- lire_saisie()
                # Methode et nature declaree transmises comme au clic
                # (issue #55) : la nature manquante s'affiche des la saisie.
                # Serie retenue a la profondeur T, comme au calcul (issue
                # #131, lecture (A) de #104) : troncature et validation par
                # le moteur (engine_valider_serie_retenue()).
                engine_valider_serie_retenue(sa$xt, sa$yt, T = input$profondeur,
                                             theta_equiv = marge_theta(),
                                             delta_equiv = marge_delta(),
                                             methode = input$methode,
                                             nature_donnees = nature_saisie(),
                                             segment = segment_apercu(),
                                             annexe = annexe_apercu())$validation }
    # Motifs de la date de reference et des declarations en tete (issue
    # #504), comme au clic : le champ de date vide au demarrage y est signale.
    erreurs <- c(motifs_declarations(), v$erreurs)
    tagList(
      if (length(erreurs))
        div(class = "err", tags$b(TITRE_APERCU_REFUS),
            tags$ul(lapply(erreurs, tags$li))),
      if (length(v$avertissements))
        div(class = "avert", tags$b("Avertissements :"),
            tags$ul(lapply(v$avertissements, tags$li))),
      if (isTRUE(v$ok) && !length(erreurs) && !length(v$avertissements))
        div(style = "color:#1E8449", "Donnees valides.")
    )
  })

  # Reinitialisation (jeu_reinitialise(), profondeur_apres_reinitialisation()).
  # Methodes lognormales (issues #134, #212) : les 8 annees du jeu par
  # defaut sont chargees quel que soit le T saisi, et le champ T est ramene
  # a 8 (regle "T = donnees chargees"), valeur nommee par le message.
  # Reserve no 2 (issues #155, #100, #194, inchangees) : triangle par defaut
  # de T annees, seule action qui change sa dimension ; T vide ou non
  # recevable remplace par 8 avec le motif du moteur, T > PROFONDEUR_MAX
  # plafonne a 40 avec un message qui nomme T saisi et T retenu ; le champ T
  # recoit la valeur retenue. Le compteur version_grille force le redessin
  # de la grille, meme si les donnees valent deja le jeu par defaut (#155).
  # Le champ T n'est mis a jour qu'une fois : series, si T saisi differe de
  # 8 ; reserve no 2, si T saisi est irrecevable ou plafonne (les deux
  # listes de profondeur_reinitialisation() s'excluent). Series : garde de
  # l'apercu posee a T comme a l'import (profondeur_attendue_import(), issue
  # #183) ; sans elle, l'apercu s'evaluait avec l'ancien T (12) sur les 8
  # annees chargees, le temps de l'aller-retour du navigateur (refus
  # "Profondeur T = 12 superieure au nombre d'annees fournies (8)").
  observeEvent(input$reinit, {
    pr <- profondeur_apres_reinitialisation(est_mw(), input$profondeur)
    T <- pr$T
    if (length(pr$erreurs) || length(pr$plafonnement) ||
        (!est_mw() && !isTRUE(input$profondeur == T))) {
      if (!est_mw()) profondeur_import(profondeur_attendue_import(T))
      updateNumericInput(session, "profondeur", value = T)
    }
    if (length(pr$erreurs))
      showNotification(paste(c(pr$erreurs, sprintf("Profondeur par defaut retablie : T = %d.", T)),
                             collapse = " "), type = "warning", duration = 10)
    if (length(pr$plafonnement))
      showNotification(pr$plafonnement, type = "warning", duration = 10)
    if (est_mw()) triangle(jeu_reinitialise(TRUE, T)) else donnees(jeu_reinitialise(FALSE, T))
    version_grille(version_grille() + 1L)
    poser_statut_import(NULL); effacer_statut_demarrage()
    showNotification(message_reinitialisation(est_mw(), T), type = "message")
  })

  # Import. La lecture disque est faite ici (couche interface) ; la validation
  # structurelle revient au moteur.
  # Statut d'import (issue #726) : il dit la seule lecture du fichier, et il
  # est attache a la famille de donnees de l'import. "premium" et "reserve1"
  # montrent les memes series : il est affiche sous les deux ; il est masque
  # sous la reserve no 2 (et inversement pour un triangle), et reparait au
  # retour. statut_import() : celui de la famille du panneau.
  statuts_import <- reactiveVal(list(LN = NULL, MW = NULL))
  statut_import <- reactive(statuts_import()[[famille_donnees()]])
  poser_statut_import <- function(st) {
    s <- statuts_import(); s[famille_donnees()] <- list(st); statuts_import(s)
  }
  observeEvent(input$fichier_import, {
    fi <- input$fichier_import
    # Le format est deduit de l'extension du fichier depose. La lecture est du
    # ressort de l'interface ; l'interpretation structurelle revient au moteur.
    ext <- tolower(tools::file_ext(fi$name))
    # Fichier illisible : message fixe, message R au journal (issue #94) ;
    # refus motive du moteur : son texte, comme motif (#522, #556).
    lu <- lire_tableau(fi$datapath, ext %in% c("xlsx", "xlsm"), nom = fi$name)
    # Classeur de plusieurs feuilles : le moteur rend le nom de la feuille lue,
    # deja entre guillemets ; joint au nom du fichier dans le statut, sauf si la
    # lecture elle-meme est refusee : aucun tableau, donc aucun nom (#720).
    nom <- paste(c(fi$name, attr(lu$df, "feuille_lue")), collapse = ", feuille ")
    # Refus d'import, quatre branches, une seule restitution (#556) : statut
    # (texte_refus_import()) et notification unique ; donnees courantes
    # jamais touchees.
    refuser_import <- function(motifs) {
      poser_statut_import(list(ok = FALSE, msg = texte_refus_import(nom, ext, motifs)))
      showNotification(NOTIFICATION_REFUS_IMPORT, type = "error", duration = 8)
    }
    if (!is.null(lu$erreur)) {
      refuser_import(lu$erreur); return()
    }
    df <- lu$df
    if (est_mw()) {
      # Conversion fichier -> triangle et recevabilite : moteur.
      v <- engine_lire_triangle(df)
      if (!v$ok) {
        refuser_import(v$erreurs); return()
      }
      # Le triangle importe garde sa dimension ; le champ T n'est plus aligne
      # sur elle (issue #155, Q-R7-2 (A)) : T ne pilote pas le triangle, et
      # le meme champ porte la profondeur retenue pour les series (methodes
      # lognormales), qu'un import de triangle n'a pas a modifier.
      m <- v$triangle
      # Triangle de plus de PROFONDEUR_MAX annees : refus motive, meme borne
      # que la reinitialisation (refus_dimension_triangle(), issue #212,
      # deux dimensions depuis #567).
      rd <- refus_dimension_triangle(nrow(m), ncol(m))
      if (length(rd)) {
        refuser_import(rd); return()
      }
      triangle(m); version_grille(version_grille() + 1L)
      effacer_statut_demarrage()
      # Avertissements du moteur propres au fichier (cellules renseignees
      # sous la diagonale, #491 ; champ avertissements_lecture) : restitues
      # sous le statut, tels quels, et seuls a declencher la notification
      # (#518). Credibilite et repere I + 1 < 10 : apercu validation_live, au
      # segment choisi.
      poser_statut_import(list(ok = TRUE,
                               msg = sprintf("Triangle %d x %d importe depuis %s (%s).",
                                             nrow(m), ncol(m), nom, toupper(ext)),
                               avertissements = v$avertissements_lecture))
      if (length(v$avertissements_lecture)) {
        showNotification("Triangle importe, avec des avertissements : voir le statut d'import.",
                         type = "warning", duration = 8); return()
      }
    } else {
      r <- engine_lire_donnees_csv(df)
      if (!r$ok) {
        refuser_import(r$erreurs); return()
      }
      # Series de plus de PROFONDEUR_MAX annees : refus motive, meme regle que
      # le triangle (refus_dimension_series(), issue #286) ; series courantes
      # et champ T non touches.
      rd <- refus_dimension_series(r$n)
      if (length(rd)) {
        refuser_import(rd); return()
      }
      donnees(data.frame(t = seq_along(r$xt), xt = r$xt, yt = r$yt))
      version_grille(version_grille() + 1L)
      # Le triangle n'est pas touche (issue #155) : T ne le dimensionne plus.
      # Valeur initiale de T apres import : toutes les annees importees. La
      # grille n'en depend plus (issue #134) : reduire ensuite T fait ecarter
      # par le moteur les annees les plus anciennes, troncature restituee.
      profondeur_import(profondeur_attendue_import(r$n))
      updateNumericInput(session, "profondeur", value = r$n)
      effacer_statut_demarrage()
      # Meme politique qu'au demarrage (charger_ln()) : des series lisibles sont
      # chargees meme hors des controles de validite, pour etre corrigees dans
      # la grille. Statut de lecture seul, sans verdict (issue #726), avec
      # l'information de lecture du moteur (lignes rangees par t, champ
      # avertissements_lecture, #569), telle quelle.
      poser_statut_import(list(ok = TRUE, msg = sprintf("%d annees importees depuis %s (%s).",
                                                        r$n, nom, toupper(ext)),
                               avertissements = r$avertissements_lecture))
      # Les controles de validite ne servent ici qu'a choisir la notification
      # (marge courante, methode et nature declaree, comme dans l'apercu) : le
      # calcul reste bloque par les memes controles au clic.
      v <- engine_valider_donnees(r$xt, r$yt, theta_equiv = marge_theta(),
                                  delta_equiv = marge_delta(), methode = input$methode,
                                  nature_donnees = nature_saisie())
      if (!v$ok) {
        showNotification(NOTIFICATION_IMPORT_A_CONTROLER, type = "warning", duration = 8)
        return()
      }
    }
    showNotification("Donnees importees.", type = "message")
  })

  output$import_statut <- renderUI({
    st <- statut_import(); if (is.null(st)) return(NULL)
    statut_ui(st)
  })

  # --- Entrees du calcul et resultat perime (issue #725) --------------------
  # Seule liste des entrees : les noms sont les arguments de run_engine(), et
  # c'est cette liste, telle quelle, que le clic lui transmet (do.call()) puis
  # garde. Aucun argument ne s'ajoute a l'appel hors d'ici ; une entree que la
  # methode n'emploie pas n'y figure pas. Lit la grille (grille_a_jour() et
  # segment recevable a la charge de l'appelant).
  entrees_panneau <- function() {
    sg <- segment_saisi()
    mw <- est_mw()
    c(list(methode = input$methode, annexe = sg$annexe, segment = sg$segment),
      if (mw) list(triangle = lire_triangle()) else lire_saisie(),
      list(date_reference = date_saisie(),
           reassurance_np = declaration_saisie("reassurance_np"),
           cdd_qualifiante = declaration_saisie("cdd_qualifiante"),
           activite_perequation = declaration_saisie("activite_perequation"),
           sigma_standard = if (isTRUE(input$sigma_manuel)) input$sigma_std else NULL,
           B = input$B, alpha = input$alpha, seed = input$seed),
      if (!mw) list(T = input$profondeur, nature_donnees = nature_saisie(),
                    theta_equiv = marge_theta(), delta_equiv = marge_delta()))
  }
  # Comparaison du panneau au calcul affiche, sans rien recalculer. Tant que la
  # grille n'est pas liee, que la liste des segments ne suit pas l'annexe ou
  # que le champ T n'est pas aligne apres un import, le signal precedent est
  # garde (pas de signal d'un instant).
  observe({
    if (is.null(resultat())) return(signal_perime(NULL))
    if (!grille_a_jour() || is.null(segment_saisi())) return()
    if (!est_mw() && !profondeur_coherente(input$profondeur, profondeur_import())) return()
    signal_perime(texte_resultat_perime(
      entrees_differentes(entrees_calcul(), entrees_panneau())))
  })
  output$bandeau_perime <- renderUI({
    txt <- signal_perime()
    if (is.null(txt)) return(NULL)
    div(class = "avert", tags$b(txt))
  })

  # --- Declenchement explicite des calculs ---------------------------------
  observeEvent(input$go, {
    # Grille non encore liee (issue #637) : refus motive avant toute lecture,
    # aucun appel de run_engine() ; mesure avant correction (navigateur, clic
    # juste apres un import 8 x 8) : sigma_USP calcule sur l'ancien triangle.
    if (!grille_a_jour()) {
      refuser(TITRE_GRILLE_PERIMEE, MOTIF_GRILLE_PERIMEE, EXPLICATION_RETRAIT)
      recu <- isolate(input[[CHAMP_VERSION_GRILLE]])
      journaliser(JOURNAL_GRILLE_PERIMEE,
                  sprintf("champ %s recu : %s ; version courante : %s", CHAMP_VERSION_GRILLE,
                          if (is.null(recu)) "absent" else paste(format(recu), collapse = ", "),
                          format(version_grille())))
      showNotification("Calcul non lance : grille en cours de mise a jour, relancer les calculs.",
                       type = "error", duration = 10); return()
    }
    # Segment d'une autre annexe que celle du panneau, absent ou hors
    # catalogue (issue #723) : refus motive, aucun appel de run_engine() ;
    # mesure avant correction (navigateur, II-3 puis annexe XIV) : sigma_USP
    # de XIV-3 rendu sous un panneau montrant XIV-1.
    sg <- segment_saisi()
    if (is.null(sg)) {
      refuser(TITRE_SEGMENT_PERIME, MOTIF_SEGMENT_PERIME, EXPLICATION_RETRAIT)
      recu <- function(v) if (is.null(v)) "absent" else paste(deparse(v), collapse = " ")
      journaliser(JOURNAL_SEGMENT_PERIME,
                  sprintf("segment recu : %s ; annexe du panneau : %s",
                          recu(input$segment), recu(input$annexe)))
      showNotification("Calcul non lance : liste des segments en cours de mise a jour, relancer les calculs.",
                       type = "error", duration = 10); return()
    }
    # Entrees lues une fois (issue #725) : controlees, transmises au moteur et
    # gardees avec le resultat.
    e <- entrees_panneau()
    if (est_mw()) {
      # Segment et annexe transmis comme a l'apercu (issue #131).
      v <- mw_valider_triangle(e$triangle, segment = e$segment, annexe = e$annexe)
      if (!v$ok) {
        # Motifs de la date et des declarations en tete (issue #504).
        refuser(TITRE_NON_LANCE, c(motifs_declarations(), v$erreurs))
        # Texte fixe (issue #226) : les deux premiers motifs, seuls repris
        # jusqu'ici, sont aussi dans le bandeau, qui les porte tous (issue
        # #287, plafond de six motifs leve).
        showNotification("Calcul non lance : aucun resultat n'est produit (voir le bandeau).",
                         type = "error", duration = 10); return()
      }
      abouti <- withProgress(message = "Merz-Wuthrich : chain-ladder, MSEP et bootstrap", value = 0.4, {
        # Date de reference et declarations (issues #504 et #634) transmises
        # telles que collectees (entrees_panneau()) : leur refus par le moteur
        # (ok = FALSE, motifs en tete de validation$erreurs) est restitue par
        # conserver(), sans regle ici.
        res <- try(do.call("run_engine", e), silent = TRUE)
        # Le moteur peut refuser le calcul APRES l'ajustement (reserve
        # chain-ladder totale <= 0, MSEP non finie) : le motif vient de lui,
        # l'interface ne fait que le restituer (conserver()).
        conserver(res, e)
      })
    } else {
      # Controle prealable sur la serie RETENUE a la profondeur T, par la
      # meme fonction du moteur que run_engine() et l'apercu (issue #131) :
      # une annee ancienne ecartee par la profondeur n'est plus controlee
      # (lecture (A) de #104). Profondeur T refusee (champ vide, T > n...) :
      # le moteur le signale par validation$T = NA ; le calcul est alors
      # transmis a run_engine(), qui refuse avec le meme motif, et
      # conserver() garde le titre TITRE_REFUSE et l'aide AIDE_T_VIDE,
      # comme avant (issue #94).
      v <- engine_valider_serie_retenue(e$xt, e$yt, T = e$T,
                                        theta_equiv = e$theta_equiv,
                                        delta_equiv = e$delta_equiv,
                                        methode = e$methode,
                                        nature_donnees = e$nature_donnees,
                                        segment = e$segment,
                                        annexe = e$annexe)$validation
      if (!v$ok && !is.na(v$T)) {
        # Motifs de la date et des declarations en tete (issue #504).
        refuser(TITRE_NON_LANCE, c(motifs_declarations(), v$erreurs))
        # Texte fixe (issue #287, option (a)), comme les trois autres
        # notifications de refus (#226) : la notification recopiait tous les
        # motifs (jusqu'a 7 motifs et 1 229 caracteres, mesure de l'issue
        # #287) ; le bandeau les porte desormais tous, sans plafond.
        showNotification("Calcul non lance : aucun resultat n'est produit (voir le bandeau).",
                         type = "error", duration = 10); return()
      }
      # Libelle fixe (issue #255, decision Q-72-2 (a)) : au regime interieur
      # de delta estime, le flux complementaire de la p-value conditionnelle
      # (#240) peut ajouter des tirages ; aucun calcul ici, la barre ne suit
      # pas l'avancement.
      abouti <- withProgress(message = "Calculs en cours (bootstrap parametrique).",
                             detail = paste0("Si \u03b4 estim\u00e9 est int\u00e9rieur, des tirages ",
                                             "compl\u00e9mentaires peuvent prolonger le calcul."),
                             value = 0.4, {
        res <- try(do.call("run_engine", e), silent = TRUE)
        conserver(res, e)
      })
    }
    # withProgress() evalue son bloc par eval() : un return() dans ce bloc ne
    # sortait que du bloc, et "Calculs termines." s'affichait aussi apres un
    # refus. L'issue est donc rendue par le bloc lui-meme.
    if (abouti) showNotification("Calculs termines.", type = "message")
  })

  R <- reactive({ req(resultat()); resultat() })
  TB <- reactive({ engine_table_tests(R()) })

  # --- Bandeaux et etat -----------------------------------------------------
  # Bandeau de refus : il reste affiche tant qu'aucun calcul n'a abouti depuis
  # le dernier retour anticipe, la ou la notification disparait au bout de
  # quelques secondes. Il explique pourquoi les onglets de resultat sont vides.
  output$bandeau_refus <- renderUI({
    ref <- dernier_refus()
    if (is.null(ref)) return(NULL)
    div(class = "err",
        tags$b(ref$titre),
        if (length(ref$motifs))
          tags$ul(style = "margin:4px 0", lapply(ref$motifs, tags$li)),
        tags$div(ref$explication))
  })

  # Avertissements de validation du calcul affiche (#403) : ceux que le moteur
  # pose dans res$validation$avertissements, y compris apres l'ajustement
  # Merz-Wuthrich (mw_valider_ajustement()) ; la section 3 du rapport fige les
  # restitue de la meme source. Lecture seule, aucun texte ni regle ici.
  # Bandeau entierement replie (#412, decision Q-46-4 (a)) : motif
  # <details class='com'>/<summary> de la vue Detail (#178), un avertissement
  # pouvant depasser 2 000 caracteres (tri_deg) ; le resume donne le nombre
  # d'avertissements du dernier calcul (longueur du vecteur, accord au
  # singulier), sans dedoublonnage avec l'apercu. Le repere de profondeur pose
  # par le moteur (texte et seuil) y figure parmi les avertissements, et il est
  # aussi affiche non replie en tete de l'onglet Tests et de la section 5 du
  # rapport fige, lu dans le champ res$validation$repere_profondeur
  # (html_repere_profondeur(), #499) ;
  # l'ancien bandeau_T, a seuil propre a l'affichage, est retire (#499).
  # Le resume nomme la declaration de perequation (#670, decision du
  # mainteneur du 25/12/2026) quand l'activite est declaree entierement soumise
  # et que l'avertissement du moteur est dans la liste : celui-ci est redemande
  # a engine_valider_declarations() et compare tel quel, sans lecture de son
  # texte ni regle de segment ici.
  output$bandeau_avertissements <- renderUI({
    r <- resultat()
    if (is.null(r) || !isTRUE(r$ok)) return(NULL)
    av <- r$validation$avertissements
    if (!length(av)) return(NULL)
    n <- length(av)
    m <- r$metadata
    perequation <- identical(m[["activite_perequation"]], "entierement") &&
      any(av %in% engine_valider_declarations(
        m$methode, segment = m[["segment"]], annexe = m$annexe,
        activite_perequation = m[["activite_perequation"]])$avertissements)
    div(class = "avert",
        tags$details(class = "com",
                     tags$summary(paste0(
                       sprintf("%d %s de validation du calcul", n,
                               if (n == 1L) "avertissement" else "avertissements"),
                       if (perequation)
                         paste0(if (n == 1L) " : " else ", dont ",
                                "la d\u00e9claration de p\u00e9r\u00e9quation"))),
                     tags$ul(style = "margin:4px 0", lapply(av, tags$li))))
  })

  # B minimal fonction d'alpha (#127) : avertissement avant le clic, texte
  # rendu par le moteur (engine_motif_b_alpha()), aucune regle ici. Le bouton
  # reste actif ; au clic, run_engine() leve la meme erreur d'usage.
  output$avert_b_alpha <- renderUI({
    msg <- engine_motif_b_alpha(input$B, input$alpha)
    if (is.null(msg)) return(NULL)
    div(class = "avert", msg)
  })

  output$etat <- renderUI({
    r <- resultat()
    if (is.null(r))
      return(div(style = "color:#7F8C8D", texte_etat_sans_resultat(dernier_refus())))
    m <- r$metadata
    # Ligne de #240 (Q-A4-12 (B)) : p-values Monte-Carlo conditionnelles au
    # regime interieur de delta estime ou marginales, texte de
    # texte_p_mc_regime() (display_helpers.R, lecture de
    # r$bootstrap$p_mc_regime) ; NULL, donc aucune ligne, pour reserve2 et un
    # objet sans p_mc_regime. Texte echappe par tags.
    lig_mc <- texte_p_mc_regime(r)
    tagList(
      # Meme texte qu'en tete des onglets (issue #725).
      if (!is.null(perime <- signal_perime()))
        div(class = "avert", style = "font-size:12px", perime),
      # Methode, annexe et segment du resultat affiche (issue #723), lus dans
      # res$metadata, jamais dans le panneau ; libelle de CHOIX_METHODE.
      div(HTML(sprintf("<b>Methode</b> = %s", .ou_tiret(m$methode, function(x)
        .txt(names(CHOIX_METHODE)[match(x, CHOIX_METHODE)]))))),
      div(HTML(sprintf("<b>Annexe</b> = %s", .ou_tiret(m$annexe)))),
      div(HTML(sprintf("<b>Segment</b> = %s", .ou_tiret(m[["segment"]], function(x)
        paste(.txt(x), "-", .ou_tiret(m$libelle_segment)))))),
      # Date de reference du calcul et texte applicable du resultat affiche
      # (issue #504, ADR 0019, point 7), lus dans res$metadata, jamais dans
      # le panneau ; champ absent ou NA : tiret (.ou_tiret(), qui echappe).
      div(HTML(sprintf("<b>Date de reference</b> = %s", .ou_tiret(m$date_reference)))),
      div(HTML(sprintf("<b>Texte applicable</b> = %s", .ou_tiret(m$texte_applicable)))),
      div(HTML(sprintf("<b>T</b> = %d &nbsp; <b>B</b> = %d", m$T, m$B))),
      # Seuil des verdicts du resultat affiche (#498), lu dans res$metadata,
      # jamais dans le panneau.
      div(HTML(sprintf("<b>&alpha;</b> = %s", .ou_tiret(m$alpha, .num_fr_defaut)))),
      if (!is.null(lig_mc))
        div(style = "font-size:12px", tags$b("P-values Monte-Carlo"), paste(":", lig_mc)),
      div(HTML(sprintf("<b>seed</b> = %s", format(m$seed, scientific = FALSE)))),
      div(HTML(sprintf("<b>sigma_USP</b> = <span class='cle' style='font-size:18px'>%s</span>",
                       .num_fr(r$parametre_final$sigma_usp, "%.4f")))),
      div(style = "color:#7F8C8D;font-size:12px",
          sprintf("calcule en %s s", .num_fr(m$duree_sec, "%.1f")))
    )
  })

  # --- Donnees --------------------------------------------------------------
  output$tab_controles <- renderTable({
    do.call(base::rbind, lapply(R()$controles, function(t)
      data.frame(Controle = t$test, Verdict = t$verdict, Detail = t$detail,
                 stringsAsFactors = FALSE)))
  }, striped = TRUE, width = "100%")

  # --- Tests ----------------------------------------------------------------
  # Rendu des tests groupes par hypothese. Aucun calcul : on filtre et on
  # met en forme la table produite par engine_table_tests().
  # La selection par defaut (selection_defaut) et la regle de "test retenu"
  # (filtrer_selection) sont dans R/display_helpers.R, partagees avec le
  # rapport fige.
  sel_courante <- reactive({
    tb <- TB(); s <- selection()
    if (is.null(s)) selection_defaut(tb) else s
  })

  # Les trois boutons changent le numero du calcul des identifiants du panneau
  # (#380) : sans cela, l'observateur ci-dessous relirait, dans le meme flush,
  # les cases du rendu precedent et defairait la selection posee ici.
  # Les trois boutons s'appliquent aussi apres un calcul refuse (resultat()
  # NULL, donc TB() indisponible) : "Retablir" remet la selection a NULL, et
  # "Tout conserver" / "Tout retirer" partent de la selection gardee, ou, faute
  # de personnalisation, du defaut de la table du dernier calcul abouti ;
  # selection_reportee() la filtre au calcul suivant. Sans calcul abouti ni
  # selection, il n'y a rien a appliquer et le panneau le dit.
  poser_garde <- function(garde) {
    s <- selection()
    if (is.null(s)) {
      tb <- if (!is.null(resultat())) TB() else table_tests_gardee()
      if (is.null(tb)) return(invisible())
      s <- selection_defaut(tb)
    }
    s$garde <- garde; selection(s); version_tests(version_tests() + 1L)
  }
  observeEvent(input$sel_defaut, { selection(NULL); version_tests(version_tests() + 1L) })
  observeEvent(input$sel_tout, poser_garde(TRUE))
  observeEvent(input$sel_rien, poser_garde(FALSE))

  # L'observateur lit les cases a cocher du panneau et met a jour l'objet de
  # selection. Aucun recalcul n'est declenche : le moteur a deja
  # produit toutes les lignes.
  observe({
    tb <- TB(); s <- sel_courante(); modif <- FALSE; v <- version_tests()
    cles <- cle_ligne_test(tb)
    idg <- id_entree_test("g_test", cles, v)
    for (k in seq_len(nrow(tb))) {
      vg <- input[[idg[k]]]
      if (!is.null(vg) && !identical(vg, s$garde[k])) { s$garde[k] <- vg; modif <- TRUE }
    }
    if (modif) selection(s)
  })

  output$panneau_personnalisation <- renderUI({
    # Calcul refuse ou non lance : pas de table a personnaliser (#380).
    if (is.null(resultat())) {
      if (is.null(selection()) && is.null(table_tests_gardee()))
        return(div(class = "avert", paste(
          "Aucun resultat de calcul : la liste des tests n'est affichee qu'apres un calcul",
          "abouti. Aucun calcul n'a encore abouti : les boutons ci-dessus sont sans effet.")))
      return(div(class = "avert", paste(
        "Aucun resultat de calcul : la liste des tests n'est affichee qu'apres un calcul",
        "abouti. La personnalisation deja faite est gardee, les trois boutons ci-dessus",
        "s'appliquent a elle, et elle est reportee ligne par ligne au calcul suivant.",
        "Si la methode a change depuis le dernier calcul abouti, les tests qu'il ne",
        "comportait pas reprennent leur selection par defaut.")))
    }
    # La selection est lue par isolate() : une case cochee ou decochee ne
    # redessine pas le panneau (sinon un second clic pendant le rendu est
    # efface et le panneau oscille, #724). Il est redessine au calcul et aux
    # trois boutons, par TB() et version_tests().
    tb <- TB(); s <- isolate(sel_courante()); v <- version_tests()
    cles <- cle_ligne_test(tb)
    blocs <- lapply(cles_groupes(), function(k) {
      idx <- which(vapply(tb$famille, function(f) groupe_de(f)$cle, character(1)) == k)
      if (!length(idx)) return(NULL)
      g <- groupe_de(tb$famille[idx[1]])
      lignes <- lapply(idx, function(r) {
        etiq <- tb$test[r]
        sec <- if (tb$variante[r] == "secondaire")
          span(style = "color:#B9770E;font-size:11px", " [variante secondaire]") else NULL
        # Base de la ligne, rappelee en texte : ce n'est pas un choix.
        bas <- div(style = "color:#AAA;font-size:11px;padding-top:6px",
                   c(commun = "base unique", z = "z_t", r = "ratios")[[tb$base[r]]])
        fluidRow(
          column(1, checkboxInput(id_entree_test("g_test", cles[r], v), NULL, value = s$garde[r])),
          column(8, div(style = "padding-top:6px", etiq, sec)),
          column(3, bas))
      })
      div(class = "bloc",
          div(style = "border-left:4px solid #00468C;padding-left:10px;margin-bottom:6px",
              h4(style = "color:#00468C;margin:0", g$titre)),
          do.call(tagList, lignes))
    })
    do.call(tagList, Filter(Negate(is.null), blocs))
  })

  output$tests_par_hypothese <- renderUI({
    tb <- TB(); s <- sel_courante()
    # Filtrage d'AFFICHAGE seulement : le moteur a calcule toutes les lignes et
    # l'export CSV les conserve toutes.
    tb <- tb[filtrer_selection(tb, s), , drop = FALSE]
    if (!nrow(tb)) return(div(class = "avert", "Aucun test selectionne."))
    tb$cle <- vapply(tb$famille, function(f) groupe_de(f)$cle, character(1))
    # cles_groupes() couvre les deux methodes ; seules les familles presentes
    # dans le resultat courant sont affichees, dans l'ordre du catalogue.
    blocs <- lapply(cles_groupes(), function(k) {
      sub <- tb[tb$cle == k, , drop = FALSE]
      if (!nrow(sub)) return(NULL)
      g <- groupe_de(sub$famille[1])
      nb <- table(factor(sub$verdict, levels = c("OK", "ALERTE", "ECHEC", "INFO")))
      # Vue Detail : granularite effective par ligne lue dans l'objet
      # bootstrap du resultat (issue #285, option (i)).
      d <- if (identical(input$vue_tests, "detail"))
             table_detail_groupe(sub, replier = TRUE, boot = R()$bootstrap)
           else table_synthese_groupe(sub)
      div(class = "bloc",
          div(class = "entete-carte",
              style = "border-left:4px solid #00468C;padding-left:10px;margin-bottom:8px",
              h4(style = "color:#00468C;margin:0", g$titre),
              div(style = "color:#555;font-size:12.5px", g$sous),
              div(style = "color:#7F8C8D;font-size:11.5px;font-style:italic", g$ref),
              div(style = "margin-top:5px", HTML(paste(
                badge_verdict("OK"), nb[["OK"]], "&nbsp;&nbsp;",
                badge_verdict("ALERTE"), nb[["ALERTE"]], "&nbsp;&nbsp;",
                badge_verdict("ECHEC"), nb[["ECHEC"]], "&nbsp;&nbsp;",
                "<span style='color:#5D6D7E;font-size:11px'>INFO</span>", nb[["INFO"]])))),
          # Tableau de la vue Detail (20 colonnes, colonne Motif a largeur
          # minimale, #517) plus large que son cadre : defilement horizontal
          # dans le cadre, sinon la partie qui depasse passe sous le panneau
          # des parametres. Vue Detail (#525) : cadre de hauteur bornee
          # (classe defil-detail, regle CSS plus haut), defilant dans les deux
          # sens, en-tete collant : la barre horizontale reste a l'ecran au
          # lieu de se trouver au bas d'un tableau haut de 1500 a 2200 px, et
          # les noms de colonnes restent visibles. Synthese : conteneur
          # inchange (aucune regle de largeur, le tableau tient).
          if (identical(input$vue_tests, "detail"))
            div(class = "defil-detail", HTML(html_table(d, largeurs = LARGEURS_DETAIL)))
          else div(style = "overflow-x:auto", HTML(html_table(d))))
    })
    # Regle des verdicts en tete des tests (#498), au alpha du resultat
    # affiche (html_regle_verdicts(), display_helpers.R) ; NULL si absent.
    regle <- html_regle_verdicts(R())
    # Repere de profondeur du moteur sous la regle, non replie (#499) :
    # champ res$validation$repere_profondeur, lu tel quel ; NULL si vide.
    repere <- html_repere_profondeur(R())
    do.call(tagList, c(if (!is.null(regle)) list(HTML(regle)),
                       if (!is.null(repere)) list(HTML(repere)),
                       Filter(Negate(is.null), blocs)))
  })

  # Les onglets graphiques different selon la methode : la geometrie des
  # donnees n'est pas la meme (deux vecteurs contre un triangle).
  output$onglets_graphiques <- renderUI({
    req(resultat())
    if (identical(R()$metadata$methode, "reserve2")) {
      tabsetPanel(
        tabPanel("Ajustement", br(),
                 fluidRow(column(6, sortie_graphique("mw_fact")),
                          column(6, sortie_graphique("mw_res")))),
        tabPanel("M1 - regressions", br(),
                 div(class = "bloc", uiOutput("note_m1")),
                 sortie_graphique("mw_reg", "560px"),
                 fluidRow(column(6, sortie_graphique("mw_orig", "330px")),
                          column(6, sortie_graphique("mw_alpha", "330px")))),
        tabPanel("M2 - variance", br(),
                 fluidRow(column(6, sortie_graphique("mw_rC")),
                          column(6, sortie_graphique("mw_rdev")))),
        tabPanel("M3 - independance", br(),
                 fluidRow(column(6, sortie_graphique("mw_racc")),
                          column(6, sortie_graphique("mw_rcal")))),
        onglet_m5_mw(),
        tabPanel("Influence et leviers", br(),
                 div(class = "bloc", uiOutput("note_influence_mw")),
                 fluidRow(column(6, sortie_graphique("mw_lev", "380px")),
                          column(6, sortie_graphique("mw_contrib", "380px"))),
                 fluidRow(column(12, sortie_graphique("mw_dfb", "330px")))))
    } else {
      tabsetPanel(
        tabPanel("Donnees", br(),
                 fluidRow(column(6, sortie_graphique("g_ajust")),
                          column(6, sortie_graphique("g_ratio")))),
        tabPanel("H2 - variance", br(),
                 uiOutput("note_bandes_spread"),
                 fluidRow(column(6, sortie_graphique("g_qq2")),
                          column(6, sortie_graphique("g_spread"))),
                 fluidRow(column(12, sortie_graphique("g_resid")))),
        tabPanel("H3 - normalite", br(),
                 uiOutput("note_bandes_qq"),
                 fluidRow(column(12, sortie_graphique("g_qq", "420px")))),
        tabPanel("Surface objectif", br(),
                 div(class = "bloc", uiOutput("note_surface")),
                 # Surface en pleine largeur, coupe et profil dessous, comme
                 # dans le rapport fige (#728) : en colonne de 7/12, la
                 # graduation 150 et le titre de l'axe vertical etaient coupes.
                 sortie_graphique("g_surface", "520px"),
                 fluidRow(column(6, sortie_graphique("g_coupe", "250px")),
                          column(6, sortie_graphique("g_profil", "250px")))),
        tabPanel("Influence et leviers", br(),
                 div(class = "bloc", uiOutput("note_influence")),
                 fluidRow(column(6, sortie_graphique("g_inf_lev", "380px")),
                          column(6, sortie_graphique("g_inf_cook", "380px"))),
                 fluidRow(column(12, sortie_graphique("g_inf_sigma", "330px")))),
        tabPanel("Incertitude d'estimation", br(),
                 sortie_graphique("g_boot", "420px")))
    }
  })

  output$mw_fact <- rendu_graphique(plot_mw_facteurs(R()$plots_data))
  output$mw_res  <- rendu_graphique(plot_mw_reserve(R()$plots_data))
  output$mw_rC   <- rendu_graphique(plot_mw_residus_C(R()$plots_data))
  output$mw_rdev <- rendu_graphique(plot_mw_residus_dev(R()$plots_data))
  output$mw_racc <- rendu_graphique(plot_mw_residus_acc(R()$plots_data))
  output$mw_rcal <- rendu_graphique(plot_mw_residus_cal(R()$plots_data))
  output$mw_qq   <- rendu_graphique(plot_mw_qq(R()$plots_data))
  output$mw_reg   <- rendu_graphique(plot_mw_regressions(R()$plots_data))
  output$mw_orig  <- rendu_graphique(plot_mw_origine(R()$plots_data))
  output$mw_alpha <- rendu_graphique(plot_mw_alpha(R()$plots_data))

  # Note contextuelle du volet M1 : les valeurs proviennent du moteur.
  # Texte partage avec le rapport fige (note_m1, R/display_helpers.R).
  output$note_m1 <- renderUI({
    n <- note_m1(R()$plots_data)
    if (is.null(n)) return(NULL)
    helpText(HTML(n))
  })
  output$mw_boot <- rendu_graphique(plot_boot_sigma(R()$plots_data))
  output$g_inf_lev   <- rendu_graphique(plot_influence_levier(R()$plots_data))
  output$g_inf_cook  <- rendu_graphique(plot_influence_cook(R()$plots_data))
  output$g_inf_sigma <- rendu_graphique(plot_influence_sigma(R()$plots_data))
  output$mw_lev      <- rendu_graphique(plot_mw_levier(R()$plots_data))
  output$mw_dfb      <- rendu_graphique(plot_mw_dfbeta(R()$plots_data))
  output$mw_contrib  <- rendu_graphique(plot_mw_contributions(R()$plots_data))

  # Notes contextuelles : les reperes de lecture et les booleens qui les
  # franchissent viennent du moteur ; les notes lisent, mettent en forme et,
  # au plus, decomptent ces booleens (mise en forme, CONTEXT.md) ; textes
  # partages avec le rapport fige (R/display_helpers.R).
  output$note_influence_mw <- renderUI({
    n <- note_influence_mw(R()$plots_data)
    if (is.null(n)) return(NULL)
    helpText(HTML(n))
  })

  output$note_influence <- renderUI({
    n <- note_influence(R()$plots_data)
    if (is.null(n)) return(NULL)
    helpText(HTML(n))
  })

  # Lecture des bandes a 90 % des onglets H2 et H3 (#730) : texte partage avec
  # le rapport fige (note_bandes, R/display_helpers.R) ; rien, pas meme le
  # cadre, quand il n'y en a pas.
  bloc_bandes <- function(quoi) renderUI({
    n <- note_bandes(R()$plots_data, quoi)
    if (!is.null(n)) div(class = "bloc", helpText(HTML(n)))
  })
  output$note_bandes_spread <- bloc_bandes("spread")
  output$note_bandes_qq     <- bloc_bandes("qq")

  # --- Graphiques : uniquement du trace de res$plots_data -------------------
  output$g_ajust   <- rendu_graphique(plot_ajustement(R()$plots_data))
  output$g_ratio   <- rendu_graphique(plot_ratio(R()$plots_data))
  output$g_qq      <- rendu_graphique(plot_qqnorm(R()$plots_data))
  output$g_qq2     <- rendu_graphique(plot_qq2ech(R()$plots_data))
  output$g_spread  <- rendu_graphique(plot_spread(R()$plots_data))
  output$g_resid   <- rendu_graphique(plot_residus(R()$plots_data))
  output$g_profil  <- rendu_graphique(plot_profil_delta(R()$plots_data))
  output$g_surface <- rendu_graphique(plot_surface_objectif(R()$plots_data))
  output$g_coupe   <- rendu_graphique(plot_coupe_delta(R()$plots_data))
  output$g_boot    <- rendu_graphique(plot_boot_sigma(R()$plots_data))
  output$g_calib   <- rendu_graphique(plot_calibration(R()$candidats))

  # Note contextuelle sur la surface : les quantites affichees viennent du moteur.
  output$note_surface <- renderUI({
    if (identical(R()$metadata$methode, "reserve2")) return(NULL)
    n <- note_surface(R()$plots_data)
    if (is.null(n)) return(NULL)
    # Aide du profil en delta (#405) : bloc distinct, style neutre, sans la
    # couleur de la note de la surface ; absente si le profil n'est pas trace.
    tagList(
      if (n$alerte) div(class = "avert", HTML(n$html))
      else div(style = "color:#1E8449", HTML(n$html)),
      if (!is.null(n$aide))
        div(style = "margin-top:6px;color:#7F8C8D;font-size:12.5px", HTML(n$aide)))
  })

  # --- Calibration ----------------------------------------------------------
  output$bloc_final <- renderUI({
    r <- R(); p <- r$parametre_final; tic <- textes_ic_bootstrap(r)
    tagList(
      # Virgule decimale (#236) ; bornes d'intervalle separees par " ; ".
      div(HTML(sprintf("<span class='cle'>sigma_USP = %s</span>", .num_fr(p$sigma_usp, "%.4f")))),
      div(HTML(sprintf("soit %s %% par rapport au parametre standard de %s",
                       .num_fr(100 * p$variation_relative, "%+.1f"),
                       .num_fr(p$sigma_standard, "%.4f")))),
      # Intervalles bootstrap et note de couverture (issue #305, Q-D2-Fn-3 (A)),
      # textes partages avec le rapport fige (textes_ic_bootstrap()).
      if (!is.null(tic))
        lapply(seq_along(tic$lignes), function(k)
          div(style = if (k == 1L) "margin-top:6px", HTML(tic$lignes[k]))),
      if (!is.null(tic))
        div(style = "margin-top:4px;color:#7F8C8D;font-size:12.5px", tic$note),
      # Texte propre a chaque methode (texte_formule, R/display_helpers.R),
      # partage avec le rapport fige : le facteur sqrt((T+1)/(T-1)) ne
      # concerne que les methodes lognormales (#4, piste 4).
      div(style = "margin-top:6px;color:#7F8C8D;font-size:12.5px", texte_formule(r))
    )
  })

  # Parametre standard remplace (issue #55) : valeurs de
  # engine_parametre_standard(), mises en forme par display_helpers.R.
  output$tab_param_std <- renderTable(table_parametre_standard(R()),
                                      striped = TRUE, width = "100%")
  # Bandeaux des derogations (issue #93) : une ligne par derogation de
  # engine_derogations(), lue par libelle_derogation() : partie en gras
  # reprise du libelle du moteur, suivie d'une phrase explicative du sigma
  # standard, qui ne nomme pas l'annexe : pour une activite entierement
  # soumise a un systeme de perequation, le parametre reglementaire est celui
  # de l'acte d'execution (issue #670).
  output$derogations <- renderUI({
    lib_sigma <- libelle_derogation(R(), "sigma_standard")
    lib_bareme <- libelle_derogation(R(), "bareme")
    # Troncature des annees fournies a la profondeur T (issue #104) : ligne
    # "profondeur" de engine_derogations(), rendue si n_fournies > T.
    lib_prof <- libelle_derogation(R(), "profondeur")
    tagList(
      if (!is.null(lib_sigma))
        div(class = "avert", tags$b(lib_sigma),
            " : le sigma standard du melange est une saisie libre, et non le parametre",
            "reglementaire (meme s'il en egale la valeur)."),
      if (!is.null(lib_bareme)) div(class = "avert", tags$b(lib_bareme)),
      if (!is.null(lib_prof)) div(class = "avert", tags$b(lib_prof)))
  })

  # Titre suivant l'objet affiche (#583 (a)) : methode lue dans
  # res$metadata$methode par titre_chaine_calibration() (display_helpers.R),
  # jamais dans input$methode ; aucun resultat : titre neutre.
  output$titre_calibration <- renderText(titre_chaine_calibration(resultat()))

  output$tab_calibration <- renderTable({
    d <- R()$calibration; d$valeur <- fmt_nb(d$valeur, 5)
    names(d) <- c("Etape", "Valeur"); d
  }, striped = TRUE, width = "100%")

  output$tab_candidats <- renderTable({
    d <- R()$candidats
    data.frame(Variante = d$variante, Valeur = fmt_nb(d$valeur, 5),
               Retenu = ifelse(d$retenu, "OUI", ""), stringsAsFactors = FALSE)
  }, striped = TRUE, width = "100%")

  # Tableau partage avec la section 4 du rapport fige (display_helpers.R) :
  # tous les diagnostics ROB / M6, independamment de la selection.
  output$tab_robustesse <- renderTable(table_robustesse(TB()),
                                       striped = TRUE, width = "100%")

  # --- Descriptif et journal ------------------------------------------------
  output$tab_desc <- renderTable({
    d <- R()$statistiques_descriptives
    data.frame(Grandeur = d$grandeur, Valeur = fmt_nb(d$valeur, 4), stringsAsFactors = FALSE)
  }, striped = TRUE, width = "100%")

  output$tab_meta <- renderPrint({
    m <- R()$metadata
    cat("Methode              :", m$methode, "\n")
    cat("Perimetre            : annexe", m$annexe, "\n")
    cat("Segment              :", m$segment, "-", m$libelle_segment, "\n")
    # Nombres en virgule decimale (#236) : .num_fr_defaut() reproduit
    # l'ecriture de cat().
    cat("sigma standard       :", .num_fr_defaut(m$sigma_standard),
        if (!is.null(libelle_derogation(R(), "sigma_standard")))
          "(saisi : derogation au parametre reglementaire)", "\n")
    cat("Nature des donnees   :", table_parametre_standard(R())$Valeur[1], "\n")
    lib_bareme <- libelle_derogation(R(), "bareme")
    cat("Bareme credibilite   :", m$bareme,
        if (!is.null(lib_bareme)) paste0("(", lib_bareme, ")"), "\n")
    # Annees fournies (issue #104) : libelle de la ligne "profondeur" de
    # engine_derogations(), repris tel quel comme pour le bareme (issue #136 :
    # le journal ne refait plus le choix "exercices" / "annees" du moteur).
    lib_prof <- libelle_derogation(R(), "profondeur")
    cat("Profondeur T         :", m$T,
        if (!is.null(lib_prof)) paste0("(", lib_prof, ")"), "\n")
    cat("Replications B       :", m$B, "\n")
    cat("Granularite p_mc     :", .num_fr_defaut(R()$bootstrap$granularite),
        "( = 1/(B+1), B nominal : p-value unilaterale ; bilaterale 2/(B_eff+1),",
        "par statistique : res$bootstrap$granularite_stat )\n")
    # Ligne de #240 (Q-A4-12 (B)) : texte de texte_p_mc_regime(), comme le
    # bloc Etat et l'en-tete du rapport fige ; aucune ligne pour reserve2 et
    # pour un objet sans p_mc_regime.
    lig_mc <- texte_p_mc_regime(R())
    if (!is.null(lig_mc)) cat("P-values Monte-Carlo :", lig_mc, "\n")
    cat("Seuil alpha          :", .num_fr_defaut(m$alpha), "\n")
    cat("Graine (seed)        :", format(m$seed, scientific = FALSE), "\n")
    # Generateur et graines fixes consignes par le moteur (issue #37) ; un
    # champ absent de metadata ne produit pas de ligne (graine de la loi nulle
    # SW : reserve no 2 seulement, #351 ; graine du flux : primes et reserve
    # no 1 seulement, #240).
    # Libelles ASCII, comme les autres lignes de ce bloc.
    gen <- valeurs_generateur(m)
    if (!is.na(gen["generateur"]))
      cat("Generateur aleatoire :", gen[["generateur"]], "\n")
    if (!is.na(gen["seed_loi_nulle_sw"]))
      cat("Graine loi nulle SW  :", gen[["seed_loi_nulle_sw"]],
          "(loi nulle de Shapiro-Wilk)\n")
    # Graine du flux complementaire de la p-value conditionnelle au regime
    # (issue #240, metadata$seed_flux_regime) ; absente pour reserve2.
    if (!is.na(gen["seed_flux_regime"]))
      cat("Graine flux regime   :", gen[["seed_flux_regime"]],
          "(flux complementaire des p-values Monte-Carlo)\n")
    cat("Horodatage           :", format(m$horodatage, "%Y-%m-%d %H:%M:%S"), "\n")
    cat("Duree (s)            :", .num_fr_defaut(round(m$duree_sec, 2)), "\n")
    cat("Version R            :", m$version_R, "\n")
    # Identite du code (#584) : version et md5 de R/engine.R et du chargeur,
    # releves au chargement du moteur (IDENTITE_CODE), comme l'en-tete du
    # rapport fige ; texte de texte_identite_code(), aucun calcul ici.
    cat(texte_identite_code(IDENTITE_CODE), sep = "\n")
  })

  # Les boutons d'export des resultats ne sont proposes que si un calcul a
  # abouti : apres un refus, il n'y a plus de resultat a exporter, et le
  # resultat precedent ne doit pas pouvoir etre depose a cote de donnees qui
  # ne l'ont pas produit.
  output$bloc_export <- renderUI({
    if (is.null(resultat()))
      return(div(style = "color:#7F8C8D",
                 "Aucun resultat a exporter : lancez d'abord un calcul."))
    # Le bloc est recree a chaque resultat : la case reprend le dernier choix
    # de l'utilisateur (isolate : ce choix ne doit pas redeclencher le rendu),
    # cochee par defaut a la premiere apparition.
    choix_interactif <- isolate(input$rapport_interactif)
    if (is.null(choix_interactif)) choix_interactif <- TRUE
    tagList(downloadButton("dl_tests", "Table complete des tests (CSV)"), " ",
            downloadButton("dl_calib", "Calibration (CSV)"),
            hr(),
            h5("Rapport fige (HTML autonome)"),
            helpText(paste("Un fichier unique, sans ressource externe, qui fige le resultat",
                           "affiche : donnees du calcul, controles, parametre, tests retenus",
                           "par la personnalisation, tests exclus en annexe, graphiques et",
                           "empreintes. Aucun calcul n'est relance.")),
            checkboxInput("rapport_interactif",
                          paste("Graphiques interactifs (fichier d'environ 4 Mo ;",
                                "sinon graphiques figes en PNG, environ 0,1 Mo)"),
                          value = choix_interactif),
            downloadButton("dl_rapport", "Rapport fige (HTML)"))
  })

  # Echec d'un export (#556) : le content des cinq downloadHandler passe par
  # cette enveloppe, qui journalise la cause R, notifie a l'ecran
  # (texte_echec_export() : texte de l'erreur pour un usp_refus_ecriture, levee
  # par le moteur ou par tableau_export(), texte fixe sinon), puis RELEVE une erreur, pour que le navigateur ne recoive pas
  # un fichier vide presente comme valide (il enregistre alors la page
  # d'erreur de shiny, limite connue). L'erreur relevee ne porte que le texte
  # destine a l'utilisateur (texte_echec_export()), jamais la cause R brute :
  # la page d'erreur HTTP 500 de shiny la reproduit. Une erreur silencieuse
  # de shiny (req(), lien d'un resultat retire) n'est pas un echec
  # d'ecriture : elle est relevee telle quelle, sans notification.
  proteger_export <- function(nom, ecrire) function(f)
    tryCatch(ecrire(f), error = function(e) {
      if (inherits(e, "shiny.silent.error")) stop(e)
      journaliser(sprintf("Export %s impossible", nom), conditionMessage(e))
      texte <- texte_echec_export(e)
      showNotification(texte, type = "error", duration = 10, session = session)
      stop(texte, call. = FALSE)
    })

  # Rapport fige : l'objet resultat() et la selection courante sont transmis
  # tels quels ; rapport_html() ne fait que les mettre en forme.
  output$dl_rapport <- downloadHandler(
    filename = function() nom_fichier_export(R(), "rapport", "html", avec_segment = FALSE),
    content = proteger_export("dl_rapport", function(f)
      rapport_html(resultat(), sel_courante(), f,
                   interactif = isTRUE(input$rapport_interactif),
                   identite = IDENTITE_CODE)))

  output$dl_tests <- downloadHandler(
    filename = function() nom_fichier_export(R(), "tests", "csv"),
    content = proteger_export("dl_tests", function(f)
      utils::write.csv(TB(), f, row.names = FALSE, fileEncoding = "UTF-8")))

  output$dl_calib <- downloadHandler(
    filename = function() nom_fichier_export(R(), "calibration", "csv"),
    content = proteger_export("dl_calib", function(f)
      utils::write.csv(R()$calibration, f, row.names = FALSE,
                       fileEncoding = "UTF-8")))

  # Construction du tableau exporte, commune aux deux formats : le contenu ne
  # depend pas de l'extension choisie. Les nombres sont ecrits par le moteur
  # (engine_ecrire_xlsx(), engine_ecrire_csv()), de sorte qu'ils se relisent
  # a l'identique (#488).
  # Grille non encore liee (issue #637) : export refuse (erreur de classe
  # usp_refus_ecriture, texte montre tel quel par texte_echec_export()),
  # jamais les champs d'une grille precedente.
  tableau_export <- function() {
    if (!grille_a_jour())
      stop(structure(class = c("usp_refus_ecriture", "error", "condition"),
                     list(message = paste("grille de saisie en cours de mise a jour,",
                                          "recommencer l'export."), call = NULL)))
    if (est_mw()) {
      m <- lire_triangle()
      df <- data.frame(i = 0:(nrow(m) - 1), m)
      names(df) <- c("i", paste0("j", 0:(ncol(m) - 1)))
      df
    } else {
      sa <- lire_saisie()
      data.frame(t = seq_along(sa$xt), xt = sa$xt, yt = sa$yt)
    }
  }

  output$dl_donnees_xlsx <- downloadHandler(
    filename = function()
      sub("\\.csv$", ".xlsx", if (est_mw()) FICHIER_MW else FICHIER_LN),
    content = proteger_export("dl_donnees_xlsx", function(f)
      engine_ecrire_xlsx(tableau_export(), f,
                         feuille = if (est_mw()) "Triangle" else "Donnees")))

  output$dl_donnees <- downloadHandler(
    filename = function() if (est_mw()) FICHIER_MW else FICHIER_LN,
    content = proteger_export("dl_donnees", function(f)
      engine_ecrire_csv(tableau_export(), f)))
}

shinyApp(ui, server)
