> *Rédigé par app-review (IA).*

# Revue finale complète, volet interface : branche `claude/p-values-et-lois` (PR #740)

- **Tête relue** : `3346e271ba9d580e52ae723eb0e085a9718134ce`. **Base** : `11efca11940e8a8e62138b45f88f1d74212d8963` (point de divergence avec `origin/main`).
- **Diff** : `git diff origin/main...HEAD -- app.R R/display_helpers.R`, en entier (15 lignes), et le diff de `R/engine.R` pour les champs affichés.
- **Fichiers mesurés** (md5) : `app.R` `d39c79ca…`, `R/display_helpers.R` `a663157b…`, `R/engine.R` `72cb92b5…`.
- **Date** : 28/12/2026.

## Verdict

**Conforme.** Aucun constat bloquant ni majeur. Deux mineurs, sans effet sur un résultat, tous deux sans critère de l'ADR 0018. Aucune issue proposée. Du côté de l'interface, rien ne s'oppose à la sortie du brouillon.

## Ce qui a été mesuré au navigateur

Application réelle lancée depuis une copie de la tête (`git archive`), Chromium piloté par Playwright 1.63.0, captures en `deviceScaleFactor: 2`. R 4.3.3, shiny 1.8.0, plotly présent. Paramètres : risque de prime, segment II-1, données brutes, date de référence 2026-12-31, B = 999, graine 20260831, alpha = 0,10.

Chaque jeu a été importé par le bouton « Importer », puis calculé par « Relancer les calculs ». Tous les onglets ont été ouverts, avec les vues Synthèse et Détail, les deux bases (résidus et ratios bruts) et l'export du rapport interactif. L'attendu vient d'un appel séparé de `run_engine()` sur les mêmes fichiers.

| Jeu | T | σ_USP affiché | σ_USP du moteur | Lignes de test égales au moteur (application) | (rapport HTML) |
|---|---|---|---|---|---|
| contrôle | 8 | 0,1115 | 0,111452 | 54 / 54 | 54 / 54 |
| volumes constants | 8 | 0,1347 | 0,134668 | 53 / 53 | 53 / 53 |
| volumes à 9e-7 près | 8 | 0,4545 | 0,454510 | 53 / 53 | 53 / 53 |
| ex æquo, ratios seuls | 8 | 0,1102 | 0,110168 | 54 / 54 | 54 / 54 |
| ex æquo, ratios et résidus | 8 | 0,1093 | 0,109341 | 54 / 54 | 54 / 54 |
| ex æquo, volumes variables | 12 | 0,1290 | 0,129007 | 54 / 54 (a) | 54 / 54 |
| ex æquo, volumes constants | 12 | 0,1308 | 0,130772 | 54 / 54 (a) | 54 / 54 |
| Mann-Kendall, volumes constants | 13 | 0,1246 | 0,124641 | 54 / 54 | 54 / 54 |
| Mann-Kendall, volumes constants | 20 | 0,1237 | 0,123666 | 54 / 54 | 54 / 54 |
| Mann-Kendall, volumes variables | 13 | 0,1116 | 0,111551 | 54 / 54 | 54 / 54 |
| Mann-Kendall, constants, ex æquo | 13 | 0,1277 | 0,127682 | 54 / 54 | 54 / 54 |
| triangle, deux résidus égaux à la médiane | 8 | 0,0496 | 0,049617 | 25 / 25 | 25 / 25 |

- **Champs comparés dans l'application** : verdict, type, statistique, p retenue et sa nature, p exacte, p non simulée, p Monte-Carlo et son erreur, loi sous H0, commentaire.
- **Champs comparés dans le rapport** : verdict, p retenue et commentaire partout ; p Monte-Carlo, p exacte et loi en plus dans la section 5.
- **Témoin négatif du comparateur de l'application** : trois cellules altérées, trois écarts signalés.
- (a) Le comparateur signale une ligne par jeu (Mann-Kendall, commentaire). Vérification faite, ce n'est pas un écart : le texte est complet, et le point-virgule qui précède la dernière phrase est remplacé par un retour à la ligne dans le commentaire replié (règle antérieure à la branche).

### 1. Aide sous la marge d'équivalence

- Cases décochée et cochée, même texte, visible : « Loi de Student approchee dans les deux cas (poids estimes), y compris pour une marge fixee a priori. Une marge en fraction de la perte moyenne depend en outre des donnees. »
- Seul le champ utile est montré : theta case décochée, Delta case cochée.
- Le texte concorde avec la loi que rend le moteur : « t(6) sous le modele auxiliaire pondere (poids estimes : loi approchee) ; marge estimee sur les donnees », ou « ; marge fixee a priori ».
- Le texte ne déborde pas à 960, 1280, 1366 et 1920 px.
- Marge theta = 0,125 : la ligne du TOST écrit « Delta = 12.5 % de la moyenne de y ». La valeur saisie n'est plus arrondie.

### 2. Volumes constants

| Élément | Base | Tête |
|---|---|---|
| Titre de la surface | « Fonction objectif -2 log L — delta est AU BORD », rouge | « Fonction objectif -2 log L », bleu |
| Note | « delta est estimé **au bord** (0,0000)… » | « Volumes constants : delta n'est **pas identifié**, la valeur affichée (0,0000) étant celle où l'optimiseur s'est arrêté. Amplitude de l'objectif le long de delta à gamma optimal : **0,0000**. » |

- **Champs du moteur, volumes constants** : `au_bord` = NA, `delta_opt` = 0, `amplitude_delta` = 0. Le point tracé est à delta = 0.
- **Champs du moteur, volumes à 9e-7 près** : `au_bord` = NA, `delta_opt` = 1, `amplitude_delta` = 3,12e-6. La note affiche 1,0000 et 0,0000 (quatre décimales).
- **Témoin au bord** (contrôle, δ̂ = 1) : mention « AU BORD » et note d'origine conservées. **Témoins intérieurs** : note verte conservée.
- **Lignes du rapport de vraisemblance**, aux deux bornes et sur les deux jeux : LR = 0,0000, p non simulée 1,0000, p Monte-Carlo « – », aucune p retenue, INFO, diagnostic. Commentaire : « loi simulee de dispersion nulle : aucune p-value Monte-Carlo […] LR = 0 : borne aussi vraisemblable que delta estime, ici VOLUMES CONSTANTS […] ».
- À 960, 1280, 1366 et 1920 px, ni la note ni le titre ne sortent de leur cadre, et la page ne défile pas en largeur.

### 3. Ex æquo à la médiane, test des suites

| Jeu | Ligne | Z | p Monte-Carlo | p exacte | p retenue | Affichage |
|---|---|---|---|---|---|---|
| T = 8, ratios seuls | ratios bruts | 1,8257 | – | – | – | INFO, test inopérant (p min 0,2) |
| T = 8, ratios seuls | résidus (sans ex æquo) | 0,7638 | 0,8420 | – | 0,8420 | OK, Monte-Carlo |
| T = 8, ratios et résidus | ratios bruts | 1,8257 | – | – | – | INFO, test inopérant (p min 0,2) |
| T = 8, ratios et résidus | résidus | 1,8257 | – | – | – | INFO, diagnostic (p non simulée 0,0679, non retenue) |
| T = 12, volumes variables | ratios bruts | 2,6833 | – | – | – | INFO, test (p min 0,0159) |
| T = 12, volumes constants | résidus | 2,6833 | – | 0,0159 | 0,0159 | ECHEC, exacte |
| T = 12, volumes constants | ratios bruts | 2,6833 | – | 0,0159 | – | INFO, diagnostic |
| triangle | résidus de Mack | −0,1965 | – | – | – | INFO, diagnostic |

- Toutes les lignes sans p Monte-Carlo portent le motif « Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane » dans la vue Détail.
- P globale affichée : 0,5110 (T = 12, volumes variables) et 0,3200 (T = 12, volumes constants), égales au tableau visé.

### 4. Mann-Kendall au-delà de 12 années

| Jeu | Verdict | p retenue | Nature | p Monte-Carlo | Loi affichée |
|---|---|---|---|---|---|
| T = 13, volumes constants | ECHEC | 0,0422 | exacte | 0,0520 | loi exacte de S (distribution mahonienne) |
| T = 20, volumes constants | ALERTE | 0,0855 | exacte | 0,1160 | loi exacte de S (distribution mahonienne) |
| T = 13, volumes variables | ECHEC | 0,0440 | Monte-Carlo | 0,0440 | loi de S (distribution mahonienne), exacte a pi_t constant seulement (regle R7) |
| T = 13, constants, ex æquo | OK | 0,2440 | Monte-Carlo | 0,2440 | loi de S (distribution mahonienne), exacte sans ex aequo seulement |

Le champ T de l'application est borné à 40 : la mention « T > 49 » n'y est pas atteignable. Elle n'a donc pas été mesurée au navigateur.

### 5. Erreurs

- **Sorties Shiny en erreur** : aucune, sur les douze jeux et tous les onglets. Aucun bandeau de refus.
- **Graphiques** : 13 par jeu lognormal et 14 pour le triangle dans l'onglet Graphiques, tous rendus, aucun titre hors de son cadre.
- **Console** : une seule erreur, « GLOBAL is not defined », une fois par session, au premier graphique plotly. Elle apparaît à l'identique sur la base et figure déjà dans les rapports du 25 et du 26/12/2026 : ce n'est pas un effet de la branche. Les autres messages sont des avertissements de performance du navigateur sans carte graphique.

### 6. Rapport HTML

- Seize rapports interactifs exportés depuis l'application : les douze jeux, et quatre réglages de marge. Les quatorze des jeux et des marges sur le jeu de contrôle ont été ouverts et comparés au moteur. Les deux autres, sur un jeu à équivalence démontrée, ont seulement été générés.
- Aucune ressource externe chargée. Aucune erreur de console autre que « GLOBAL is not defined ».
- Volumes constants : même note et même titre que l'application, aucune mention « AU BORD ».
- Marges : « marge = 0,125 de la perte moyenne (theta_equiv) » et « marge Delta fixée a priori = 8 ».
- Version figée en PNG : quatre rapports générés par `rapport_html(interactif = FALSE)` (volumes constants, 9e-7, ex æquo, Mann-Kendall à 13 ans), aucun graphique indisponible. La surface en base R, vérifiée sur le jeu à 9e-7, est sans mention de bord.

## Points de contrôle

| Point | Résultat | Emplacement ou preuve |
|---|---|---|
| Disposition | conforme | paramètres à droite ; après import et changement de marge, l'état reste « Aucun calcul lance. » jusqu'au clic |
| Onglet Données | conforme, non touché | imports relus, T aligné sur le nombre d'années, σ_USP égal à l'appel direct |
| Onglet Tests | conforme ; mineur m1 | toutes les lignes du moteur présentes et égales |
| Onglets graphiques | conforme | `plot_surface_objectif()`, `note_surface()` ; lecture de `plots_data$surface` |
| Onglet Calibration | conforme, non touché | paramètre retenu en évidence ; formule affichée : c = 59 %, barème long, facteur sqrt((T+1)/(T-1)) |
| Aucun calcul hors du moteur | conforme | le diff n'ajoute qu'une lecture de `au_bord` (`is.na()`) et une mise en forme de `delta_opt` et `amplitude_delta` ; aucun appel statistique dans `app.R` et `R/display_helpers.R` (un `mean()` place un libellé, l. 1571, antérieur) |
| Messages | conforme | motifs du moteur affichés en clair ; aucune erreur R brute rencontrée ; les refus n'ont pas été rejoués, la branche n'y touche pas |
| Rapport figé (§ 5.6) | conforme | point 6 ci-dessus |

## Constats

**m1 (mineur) : en vue Synthèse, un test sans p-value retenue affiche « INFO » sans en dire la raison.**
- Emplacement : `R/display_helpers.R`, `.sous_badge_type()`, qui n'écrit rien sous le badge quand le type est « test ».
- Scénario : volumes 50, 80, 120, 200, 300, 150, 90, 60, 240, 110, 70, 180 ; ratios 0,55, 0,80, 0,60, 0,83, 0,62, 0,70, 0,86, 0,64, 0,90, 0,70, 0,66, 0,95 ; base « ratios » choisie dans Personnalisation, vue Synthèse.
- Affichage : « INFO | Test des suites sur ratios bruts | Z = 2,6833 | – | – | – | ne pas rejeter ». Les autres INFO portent « diagnostic », « test inopérant » ou « non applicable ».
- Portée : le motif est donné en vue Détail et dans le rapport. L'état existait déjà pour Cox-Stuart ; #713 l'étend aux suites. La base « ratios » n'est pas celle affichée par défaut.
- Critère de l'ADR 0018 : aucun. À écarter ou à traiter plus tard par un sous-libellé « sans p-value ».

**m2 (mineur, hors périmètre) : l'aide de l'onglet Personnalisation dit que, sur les ratios bruts, « seule la p-value de Monte-Carlo y est valide ».**
- Emplacement : `app.R`, aide de « Selection des tests ».
- Mesure : à volumes constants (T = 12), la ligne des suites sur ratios bruts affiche une p exacte de 0,0159 et la loi « EXACTE », sans p Monte-Carlo.
- Portée : texte antérieur à la branche, vrai à π̂ variable. La ligne est un diagnostic sans p retenue, donc aucun verdict n'est en cause.
- Critère de l'ADR 0018 : aucun.

Les mineurs déjà écartés dans la PR (survol « optimum », aide du profil, « -> Monte-Carlo » du champ `loi`, sept chiffres de la marge) ont été revus et ne sont pas repris.

## Limites

- Une seule méthode lognormale (prime) mesurée au navigateur ; la réserve n° 1 emprunte les mêmes fonctions d'affichage. Merz-Wüthrich mesuré sur un seul triangle.
- Les quatre largeurs ont été mesurées sur la note, le titre et l'aide seulement ; le reste à 1280 px.
- Scripts, jeux, captures et rapports : `/tmp/claude-0/s/124456526546/scratchpad/app-final/`. Les trois applications lancées ont été arrêtées ; le dépôt n'a pas été modifié.
