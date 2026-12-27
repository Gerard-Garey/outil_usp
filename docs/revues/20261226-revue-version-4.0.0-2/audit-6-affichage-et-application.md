*Rédigé par l'agent `audit` (IA, Opus, effort `xhigh`), seconde revue de version 4.0.0, étape 7, consultation 6 « interface, sous l'angle du code » (lot 6), le 26/12/2026.*

# Audit de version, lot 6 : `R/display_helpers.R` et `app.R`

**En bref.** Lot lu ligne à ligne. Le moteur graphique, les tableaux et le rapport figé tiennent : aucun calcul statistique dans l'affichage, texte saisi toujours échappé, aucune erreur sur 16 calculs et 48 saisies anormales. Les défauts sont dans la **réactivité** : le serveur peut calculer sur une saisie que l'écran ne montre plus.

| N° | Nature, gravité | Importance | Titre | Critère (ADR 0018) |
|---|---|---|---|---|
| N6-1 | défaut, majeur | haute | « Retirer » puis « Ajouter une année » : la valeur retirée peut entrer dans σ_USP alors que la grille montre une case vide | E1 |
| N6-2 | défaut, majeur | haute | Changement de périmètre (annexe II → XIV) puis « Relancer » : σ_USP rendu pour un autre segment que celui affiché | E1, E4 |
| N6-3 | défaut, majeur | normale | Onglet Personnalisation : deux cases décochées de suite font clignoter le panneau sans fin, et la sélection retenue n'est pas celle de l'utilisateur | aucun (gravité seule) |
| N6-4 | défaut, majeur | normale | Régressions par colonne : au-delà de neuf colonnes, des colonnes testées ne sont pas dessinées, et le document dit le contraire | E5 |
| N6-5 | décision à reconfirmer | normale | Après un import ou un changement de paramètre, l'ancien σ_USP reste affiché et exportable sans signal | aucun |

N6-1 et N6-2 sont de la même famille que #637 (course entre la saisie et le clic), corrigée pour l'import et la réinitialisation seulement. Aucun ne touche le moteur, une référence ou un résultat déjà versé.

## 1. Couverture

### 1.1 Lu en entier

| Fichier | Lignes |
|---|---|
| `R/display_helpers.R` | 1-4028 |
| `app.R` | 1-2573 (feuille de style et script de l'en-tête compris) |
| `tests/unitaires/test_application.R` | 1-1873 |
| `tests/unitaires/test_application_partie_2.R` | 1-1557 |
| `tests/unitaires/test_affichage_regime_t8.R` | 1-493 |
| `tests/unitaires/test_rapport_html.R` | 1-3976 |
| Brief commun, complément de la session, `docs/agents/revue-de-version.md`, `.claude/rules/moteur.md` | en entier |
| `docs/exigences.md` | § 4 et § 5 |

`test_affichage_regime_t8.R` ne porte pas sur l'interface : il contrôle les tableaux du script de mesure `tests/p_conditionnelle_regime_t8.R` (lot 7). Lu, aucun constat.

### 1.2 Lu en partie

- `docs/revue-de-version.md` : rubriques 3 à 5, et les lignes d'interface de la rubrique 2.
- État final de la première revue : table des constats et rubrique 5 en entier ; rubrique 4 (défauts mineurs) par recherche sur l'interface.
- `architect-3-plan-de-correction.md` : § 3 (tri des 44 mineurs).
- `docs/latex/doc_tests_usp.tex` : 5015-5060 et 16290-16320 ; recherches ciblées ailleurs.
- `R/engine.R` : les seules fonctions appelées par le lot (`engine_table_tests()`, `usp_renvois()`, `.engine_verifier_usage()`, `engine_motif_b_alpha()`, `engine_parametre_standard()` au début).

### 1.3 Non lu, non fait

- Les fiches de `docs/suivi-documentation/` et les ADR, sauf recherche ciblée.
- Rendu visuel, impression, WebGL et disposition : `app-review`. Le script d'impression d'`app.R` (601-739) est lu, non exécuté.
- Aucune mesure sur le poste Windows, ni avec les données réelles.

### 1.4 Décisions

Aucune décision n'est attribuée à ce lot.

### 1.5 Mesures exécutées

Sous `LC_ALL=C.UTF-8`, R 4.3.3, shiny 1.8.0, plotly 4.10.4 (plotly.js 2.11.1), Chrome piloté par Playwright. Scripts et sorties : `/tmp/claude-0/s/343136038069/scratchpad/etape7/6/`. La machine était chargée (charge de 12 à 16 pour quatre cœurs) : les durées citées sont des ordres de grandeur.

| Mesure | Script | Résultat |
|---|---|---|
| 17 jeux : défaut, réserve n° 1, δ̂ intérieur, T = 5, volumes constants, ex aequo, y proportionnel à x (arrondi, puis exact), données en euros, montants ronds, T = 40 ; triangles 8 × 8, 5 × 5, 15 × 15, trapèze, volatil, en euros | `construire.R` | 16 aboutis, 1 refus attendu (proportionnalité exacte) |
| Rapport figé des 16 calculs, en PNG et en plotly (32 rapports) | `tracer.R` | aucune erreur, aucun « Graphique indisponible », ni `NA`, ni `NaN`, ni `NULL` à l'écran |
| Valeurs tracées comparées à `plots_data` et à des recalculs indépendants (y/x, 4/T, moyenne, f_j) | `valeurs.R` | toutes identiques |
| Les 28 graphiques en base R dans l'application (plotly écarté par l'option) | `base_app.R` | 28 PNG, `OutDec` restauré |
| 48 saisies absentes, hors domaine ou inattendues (panneau et grille), puis clic, plus une référence | `fuzz_app.R` | aucune session fermée ; chaque refus a son motif |
| Entrées dégénérées injectées dans 24 graphiques | `adverse.R` | trois échecs, sur des entrées que le moteur ne produit pas (tirages, surface ou candidat à `NA`) |
| Fonctions de `stats` appelées par les deux fichiers | `statique.R` | aucune ; seul `hist()` compte des classes |
| Nom de fichier `<img src=x onerror=…>.csv` importé | `app3.R` | échappé partout |
| `encoder_base64()` contre `jsonlite`, 18 longueurs | `b64.R` | identique |
| `test_affichage_regime_t8.R`, `test_application.R` | copie du dépôt | 73 et 188 assertions, aucun échec |
| Mutations de `display_helpers.R` et d'`app.R` | `mutant/` | voir m-2 et m-3 |

`test_application_partie_2.R` a été interrompu faute de temps machine, et `test_rapport_html.R` n'a été exécuté que sur la copie mutée (331 assertions sur 333, les deux échecs étant des mutations) : la batterie de la consultation 9 les joue.

## 2. Constats de version

### N6-1 — Une année retirée peut entrer dans σ_USP alors que la grille montre une case vide

- **Nature** : défaut, **majeur**. **Importance** : haute (résultat final). Critère E1.
- **Objet** : `app.R:1468-1474` (« Ajouter une annee »), `1475-1487` (« Retirer la derniere ligne »), `1572-1577` (`grille_a_jour()`), `1580-1587` (`lire_saisie()`).
- **De quoi il s'agit** : Shiny garde côté serveur la dernière valeur d'un champ supprimé de l'écran. Retirer l'année 8 puis ajouter une année recrée un champ `x_8` vide ; tant que le navigateur ne l'a pas renvoyé, le serveur lit l'ancienne valeur. Le champ caché de version, posé par #637 pour ce cas, n'est incrémenté que par l'import et la réinitialisation, pas par ces deux boutons.
- **Preuve** (`nav2.js`, `nav3.js`, application réelle ; année 8 retirée : x = 131,22, y = 117,37) :
  - *pendant un calcul*, clics « Retirer », « Ajouter », « Relancer » espacés de 700 ms : grille affichée `104.2, …, 132.4, (vide)` ; appel du moteur avec `…,132.40,131.22`, `ok=TRUE`, σ_USP = 0,111452 affiché, aucun bandeau ;
  - *au repos*, « Ajouter » puis « Relancer » à 0, 50 ou 150 ms : même résultat faux ; à 300 et 600 ms, refus correct (« Valeurs manquantes ») ;
  - *double clic sur « Ajouter une annee »* après un retrait : la grille affiche de nouveau `131.22`, la valeur supprimée, sans message (`saisie_courante()` la recopie).
- **Ce que cela change** : σ_USP est rendu là où l'outil devrait refuser, sur une année que l'utilisateur a supprimée. Au repos, la fenêtre est courte ; pendant un calcul de plusieurs secondes, elle dure tout le calcul, à un rythme de clics ordinaire. Le rapport figé porte les données réellement employées, l'écran non.
- **Solutions** :
  1. incrémenter `version_grille()` dans les deux observateurs, comme l'import. Deux lignes. Vérifié sur une copie (`copie2/app.R`, `nav4.log`) : clic refusé avec le motif existant, aucun σ_USP ; le second clic du double clic est refusé avec une notification, la ligne reste vide ;
  2. inclure la version dans le nom des champs (`x_<version>_<i>`, comme les cases de #380) : supprime toute la famille de défauts, mais touche la grille, la lecture et les tests ;
  3. maintenir.
- **Avis** : (1), avec deux tests `testServer` (retrait, ajout, clic sans liaison ; double ajout).

### N6-2 — Après un changement de périmètre, σ_USP peut être rendu pour un autre segment que celui affiché

- **Nature** : défaut, **majeur**. **Importance** : haute (résultat final). Critères E1 et E4.
- **Objet** : `app.R:1430-1436` (`output$choix_segment`), `1665-1666`, et les deux appels du moteur, `1893` et `1942` (`segment = as.integer(input$segment), annexe = input$annexe`).
- **De quoi il s'agit** : changer d'annexe redessine la liste des segments, qui revient au premier. D'ici là, le serveur a la nouvelle annexe et l'ancien numéro. Les numéros 1 à 4 existant dans les deux annexes, le couple est recevable et le moteur calcule.
- **Preuve** (`nav5.js`, segment II-3 puis annexe XIV) :
  - *pendant un calcul*, « Relancer » 800 ms après le changement : panneau « XIV / 1 - Frais medicaux… » ; journal `annexe=XIV segment=3 … ok=TRUE sigma=0.114963 standard=0.096` ; aucun bandeau ;
  - *au repos*, à 0 et 100 ms : même σ_USP de XIV-3 ; à 250 ms : `segment=1`, refus du moteur (déclaration de péréquation exigée).
- **Ce que cela change** : l'écran désigne XIV-1, σ_USP est celui de XIV-3, et le refus exigé en XIV-1 (ADR 0022) n'a pas lieu. Le bloc État ne nomme ni la méthode ni le segment ; seuls le journal et le rapport figé disent « 3 ».
- **Solutions** :
  1. donner aux choix la clé du catalogue (`XIV-3` au lieu de `3`) et refuser le clic quand l'annexe de la clé n'est pas celle du panneau, avec un motif fixe comme `MOTIF_GRILLE_PERIMEE` ;
  2. un champ caché de version pour cette liste, sur le modèle de la grille ;
  3. afficher méthode, annexe et segment dans le bloc État : l'erreur devient visible, elle n'est pas empêchée ;
  4. maintenir.
- **Avis** : (1) et (3) ; à décider avec N6-1, dont la cause est voisine, et avec I-6 d'`app-review` pour (3).

### N6-3 — Personnalisation : deux cases décochées de suite, et le panneau clignote sans fin

- **Nature** : défaut, **majeur**. **Importance** : normale. Critère : aucun, gardé pour sa gravité.
- **Objet** : `app.R:2105-2118` (observateur) et `2120-2161` (`output$panneau_personnalisation`, qui relit `sel_courante()` l. 2134).
- **De quoi il s'agit** : chaque case cochée fait redessiner tout le panneau, avec les mêmes identifiants. Un second clic pendant ce dessin est effacé par lui ; le navigateur renvoie l'ancien état, le serveur redessine, et les deux états alternent.
- **Preuve** (`nav.js`, `nav3.js`, `nav5.js`) :
  - un clic, ou deux clics à 1,5 s : correct ;
  - deux clics à 0, 60, 150, 300 ou 600 ms : 11 à 14 dessins en 12 s, le dernier à plus de 11 s ;
  - deux clics à 500 ms : **48 dessins en 45 s**, états alternés `01 00 01 00…`, sans arrêt ;
  - sous-onglet quitté pendant l'alternance : selon l'instant, la seconde case revient cochée (`01` au lieu de `00`).
- **Ce que cela change** : décocher deux tests en une demi-seconde est un geste ordinaire. Le serveur redessine en boucle, et la sélection, qui décide des tests de l'onglet Résultats et de la section 5 du rapport figé, dépend de l'instant où l'on quitte la page. Aucun calcul n'est touché ; un test exclu à tort reste en annexe avec son verdict.
- **Solutions** :
  1. dans le rendu du panneau, lire la sélection sans en dépendre : `s <- isolate(sel_courante())`. Le panneau se redessine alors au calcul et aux trois boutons, qui incrémentent `version_tests()`. Une ligne, vérifiée sur la copie : zéro dessin parasite, état final `00` à 500 ms comme à 1,5 s (`nav4.log`) ;
  2. différer la lecture des cases (`debounce`) : réduit la fenêtre, ne la supprime pas ;
  3. maintenir.
- **Avis** : (1). À faire avec I-2 d'`app-review`, qui touche le même panneau.

### N6-4 — Régressions par colonne : au-delà de neuf, des colonnes testées ne sont pas dessinées, et le document dit le contraire

*Même constat qu'I-5 d'`app-review`, établi séparément avant lecture de son rapport : à réunir.*

- **Nature** : défaut, **majeur**. **Importance** : normale. Critère E5.
- **Objet** : `R/display_helpers.R:2688-2691` (`max_panneaux = 9`) ; `docs/latex/doc_tests_usp.tex:16318-16320`.
- **Preuve** (`trou.R`, triangle 15 × 15) : `plots_data$regressions` porte 13 colonnes ; neuf panneaux tracés (j = 0 à 8). Les colonnes j = 9, 10 et 11 ont 5, 4 et 3 observations et figurent parmi les 12 colonnes testées de `plots_data$origine`. Le document affirme que les colonnes suivantes « comptent de toute façon moins de trois observations et ne sont pas testées » : faux dès 13 années d'accident.
- **Ce que cela change** : rien à T = 8. Au-delà de 12 années, le lecteur croit voir toutes les colonnes testées ; ni l'écran ni le rapport ne disent le contraire.
- **Solutions** : (1) corriger la phrase et afficher « 9 premières colonnes sur N » ; (2) tracer toutes les colonnes testées ; (3) corriger le document seul.
- **Avis** : (1).

### N6-5 — L'ancien σ_USP reste affiché et exportable après un import ou un changement de paramètre

*Même constat qu'I-6 d'`app-review`, établi séparément : à réunir. La part propre à cet audit est celle des exports CSV.*

- **Nature** : décision à reconfirmer. **Importance** : normale. Critère : aucun.
- **Objet** : `app.R:178-184` (`EXPLICATION_RETRAIT`), `2029-2060` (bloc État), `2526-2535` (exports CSV) ; `R/display_helpers.R:476-481` (seul α est comparé).
- **Preuve** (`app3.R`) : σ_USP = 0,070379 calculé ; import d'autres séries sans relance : σ_USP « 0,0704 » toujours affiché, aucun bandeau, export accepté (`usp_calibration_T8.csv`). Relance : 0,188276. Méthode, segment, annexe, B, graine et T changés : État inchangé, sans signal. Les deux CSV (`usp_calibration_T8.csv`, `usp_tests_T8_B99.csv`) ne portent ni méthode, ni segment, ni date, ni empreinte.
- **Ce que cela change** : après un refus, l'application retire le résultat « pour qu'aucun livrable ne porte un sigma_USP […] obtenu sur d'autres données que celles actuellement saisies » ; après un import, elle ne le fait pas. Le rapport figé reste sûr, car il porte ses données et ses empreintes ; un CSV isolé ne se rattache à rien.
- **Solutions** : (1) étendre le signal d'α à toute entrée qui diffère de celle du calcul ; (2) nommer les CSV comme le rapport figé (méthode, segment, horodatage) ; (3) retirer le résultat à l'import, comme au refus ; (4) maintenir.
- **Avis** : (1) et (2).

## 3. Défauts mineurs

Critère ADR 0018 : aucun, sauf mention.

- **m-1** `R/display_helpers.R:2492-2494` et `2540-2541` (`plot_influence_cook()`, `plot_influence_sigma()`, plotly) : la ligne de repère hérite des marqueurs des barres. Un rond apparaît à chaque extrémité de la ligne « 4/T » et de l'axe zéro, comme deux observations, et plotly écrit « Adding markers to the mode » au journal à chaque rendu. `plot_mw_dfbeta()` s'en protège par `inherit = FALSE` (`2622-2630`) : même remède. Preuve : `msg.R`, `cap_defaut_11.png`, `cap_defaut_12.png`.
- **m-2** `tests/unitaires/test_rapport_html.R` : les valeurs tracées de la plupart des graphiques plotly ne sont vérifiées par aucun test. Sur 16 mutations, 13 survivent : repère de Cook doublé, contributions interverties, f0 et f2 de la famille α intervertis, axes du QQ-plot à deux échantillons, droite d'ajustement × 1,1, signe des résidus (volume et levier), réserve × 2, pente f_j × 1,05, écart de σ_USP opposé, point optimum de la surface, couleur des années influentes, trois panneaux de régression au lieu de neuf. Trois sont détectées (sélection, variation relative du rapport, repères du bootstrap). Les valeurs actuelles sont justes (`valeurs.R`) : c'est une protection qui manque, et ce script peut en servir.
- **m-3** `tests/unitaires/test_application.R:1179-1183` (#236) : le contrôle de la virgule décimale en base R est court-circuité dès que plotly est installé (`plotly236 || …`), ce qui est le cas de la CI. Avec `OutDec = "."` posé dans `avec_virgule_decimale()`, les 188 assertions passent. Remède : poser l'option `usp.graphiques_base`.
- **m-4** `test_application.R:10` et `1870`, `test_application_partie_2.R:1554`, `test_rapport_html.R:45-47` et ses messages « attendu en CI, issue #53 » : périmés, la CI installant shiny et plotly depuis R27.
- **m-5** `test_application_partie_2.R:1114-1115` (#636) : « les 35 autres à leur valeur » ; 28 seulement sont comparées, les 7 autres de la ligne i = 0 ne sont contrôlées que non manquantes.
- **m-6** `test_application_partie_2.R:145` : « refus en moins de 1 s » dépend de la charge de la machine ; `:1000` et `test_rapport_html.R:3673` lisent `$parametre`, complété en `parametre_final` par R.
- **m-7** `R/display_helpers.R:3770-3782` : le rapport figé écrit `1e+05`, `1e+06` à côté de `150000` dans le tableau des données (montants ronds), et T « 8,0000 » dans les statistiques descriptives. Valeurs exactes ; comportement fixé par un test (`:2852`).
- **m-8** `app.R:1483-1484` : la notification du retrait d'une ligne arrondit à sept chiffres (1234567,89 s'écrit 1234568), alors qu'elle est la seule trace de la valeur retirée.
- **m-9** `app.R:2031` : après un calcul refusé, le bloc État dit « Aucun calcul lance. » (E5, texte restitué).
- **m-10** `R/display_helpers.R:1862` et `1906` : 30 classes en base R, 40 en plotly. L'histogramme du bootstrap n'a pas la même forme dans le rapport en PNG et dans le rapport interactif du même calcul.
- **m-11** `R/display_helpers.R:2461, 2494-2495, 3197, 3250, 3333` : « 2k/T », « 4/T » et « 2/n_j » écrits en dur, alors que le repère des DFBETAS est lu dans la constante du moteur. Exacts aujourd'hui.
- **m-12** `app.R:430` : « Definies avant charger_mw() » ; les bornes sont définies après la fonction et avant son appel.

## 4. Questions et corroborations

**Pour la session, à réunir avec `app-review`** (rapport lu en fin de travail)
- N6-4 = I-5, N6-5 = I-6.
- **I-2 confirmé par le code** : `selection_defaut()` (`display_helpers.R:262-268`) donne la base « z » aux lignes de base « r », et `filtrer_selection()` (`287-289`) exige l'égalité. Choisir « ratios » écarte donc la ligne z, et « Tout conserver » laisse de côté les lignes r. Le test `test_rapport_html.R:145-155` décrit cette manœuvre comme normale : il sera à changer.
- **I-4 confirmé** (`app3.R`) : import de séries valides sans nature déclarée, statut rouge « ne passent pas les controles », encore présent après déclaration et calcul abouti, et sous la réserve n° 2.
- **« GLOBAL is not defined »** (origine non recherchée par `app-review`) : `typedarray.min.js` 0.1, livré par le paquet plotly 4.10.4, appelle la variable `GLOBAL`, qui n'existe pas dans un navigateur. Sans effet, hors du dépôt.

**Pour le lot 1 ou 2 (moteur)** : B n'a pas de borne haute. B = 1e10 est rendu comme un « Defaut de calcul » (« invalid 'nrow' value »), non comme une erreur d'usage ; le maximum de 9 999 du champ n'est pas contraignant à la saisie. Mineur.

**Pour `actuary`** : si N6-4 est retenu, la phrase corrigée du document.

**Réponses aux questions de la première revue** : `hist()` dans l'affichage ne sert qu'à compter des classes, sans quantité restituée (voir m-10) ; la vue Détail a vingt colonnes, tenues égales aux largeurs d'impression par un test ; le libellé « les 35 autres » est inexact (m-5).

**Ce qui empêche un nouveau cas de la famille N6-1 / N6-2** : toute sortie qui redessine des champs relus au clic devrait porter une version. Il y en a trois : la grille (couverte sauf les deux boutons), la liste des segments (non couverte), le panneau de personnalisation (couvert entre deux calculs seulement).

## 5. Retour

- **Conclusion : conforme avec réserves.** L'affichage ne calcule rien, échappe ce qui est saisi, et restitue fidèlement l'objet du moteur. N6-1 et N6-2 sont à corriger avant le gel de la version : ils laissent afficher un σ_USP sur une saisie que l'écran ne montre pas.
- **Lot de correction proposé** : N6-1, N6-2, N6-3, avec I-2 et I-4, dans une même branche touchant `app.R` ; m-1, m-3 et m-9 au passage. Aucune référence n'est touchée.
- **Issues proposées** (à créer sur accord) : une par constat, sauf N6-4 et N6-5, réunis à I-5 et I-6.
- **Non couvert** : lignes 1.2 et 1.3 ; mesure sur une machine non chargée (la durée exacte des fenêtres de N6-1 à N6-3 est à relever au poste) ; plotly.js d'une autre version ; `test_application_partie_2.R` non exécuté par ce lot.
- Tête lue : `bc2c0a61` au lancement ; `R/`, `app.R` et `tests/` identiques à `568f802`. Dépôt non modifié : seuls des commits `docs:` de la session y sont arrivés pendant l'audit.
