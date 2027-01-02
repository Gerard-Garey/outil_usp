# Relecture intégrale de l'interface : revue de version 4.0.0 (troisième), étape 7

*Rédigé par l'agent app-review (IA), le 31/12/2026. Tête relue : `927a4400`, moteur au md5 `24daec70…`. Aucune issue créée, dépôt de la session non modifié.*

**Verdict : conforme avec une réserve.** Les valeurs affichées sont celles du moteur. Aucun constat bloquant, et aucun ne change σ_USP, une p-value ou un verdict calculé. Un seul constat de version, **IA-1**, à la limite du mineur : à l'impression, les verdicts sortent en gris pâle, OK, ALERTE et ECHEC de la même teinte.

## 1. Couverture

### Lu
- **En entier** : `app.R` (2 507 l.), `R/display_helpers.R` (4 374 l.), `docs/exigences.md`.
- **Moteur** : seulement le diff de l'étape 6 (#749).
- **Fichiers de revue** :
  - rubriques 3 et 4 du fichier en cours ; dans la rubrique 2, les décisions qui me sont attribuées ;
  - lignes de constats de l'état final précédent ;
  - rapports d'`app-review` de la revue précédente et de #755 ; début de ceux de C2-4 et C2-5.
- **Tronqué** : `CONTEXT.md`, dont je n'ai vu que le début.

### Mesuré
Chromium et Playwright, `deviceScaleFactor` 1, plotly.js 2.11.1 (version du poste) substitué au 2.28.0 du paquet.

| Mesure | Résultat |
|---|---|
| Trois méthodes et trapèze, à 1 366 et 960 px | Écran contre CSV exporté : verdict, quatre p et sens, 0 écart sur 54, 54, 25 et 25 lignes. Calibration : 0 écart (relevé à 1 366 px) |
| Graphiques, mêmes cas et largeurs | Aucun titre ni légende hors cadre, aucun défilement horizontal, aucune sortie en erreur |
| Lignes masquées (#749) : prime, filtre, triangle, trapèze | Refusées, numéros de lignes cités. Données courantes et résultat gardés |
| Colonnes masquées (#749) : t, yt, i, colonne de triangle | Refusées, lettre citée. Une colonne de notes masquée est acceptée |
| Fichier de démarrage masqué (#749) | Refusé, grille vide |
| Réimport du même fichier après correction | Fonctionne (protocole du navigateur, sans événement ajouté) |
| Aide de saisie (#755) | Les phrases de dépenses de gestion et de net de réassurance sont affichées pour les trois méthodes |
| 14 saisies hors domaine, σ standard et Δ vides | Refus lisibles, aucune erreur R brute |
| Annexe et segment, péréquation (trois choix), dates 2019 et 2027 | Conformes |
| Rapport figé téléchargé sur un résultat périmé, interactif et PNG | Porte les données du calcul et non la saisie (x_3 = 109,34, non 200), 46 lignes retenues et 8 en annexe, aucune requête externe |
| Impression A4, quatre rapports, interactif et PNG | Surface présente dans les deux rapports de séries interactifs. Aucun graphique coupé sur les pages regardées (premium interactif et PNG, reserve2 interactif). Écart **IA-1** |

### Points de contrôle

| Point | Verdict |
|---|---|
| Disposition, calcul sur clic seul | conforme |
| Onglet Données | conforme (★ m-1 et ★ m-2 en rubrique 3) |
| Onglet Tests | conforme à l'écran ; IA-1 à l'impression |
| Graphiques | conforme |
| Calibration | conforme : paramètre retenu en rouge et « OUI », formule propre à chaque méthode |
| Aucun calcul hors du moteur | conforme : la recherche de `mean`, `var`, `quantile`, `stats::`… ne trouve aucun appel ; restent des cadrages, des classes d'histogramme et des droites tirées des coefficients du moteur |
| Messages | conforme |
| Rapport figé (§ 5.6) | conforme à l'écran ; IA-1 à l'impression |

### Décisions

| Décision | Verdict |
|---|---|
| D-22 | confirmée : l'aide dit « approchee dans les deux cas », comme la loi rendue par le moteur pour θ = 0,125 et Δ = 7,35 |
| D-61 | confirmée : feuille nommée à l'import, muette au démarrage (mesuré sur deux classeurs à deux feuilles). Voir m-3 |
| D-162 | confirmée : quatre enchaînements d'un trait, moteur jamais appelé sur une grille non liée |
| D-163 | confirmée : le couple segment-annexe reçu par le moteur est celui de l'écran |
| D-164 | confirmée : II-3 puis XIV et clic d'un trait, refus motivé et résultat retiré. La question de péréquation suit |
| D-165 | confirmée : cas reproduit. Calcul sur II-3, liste finale sur II-1, signal « (segment) » affiché |
| D-166 | confirmée : 54 cases, 47 cochées. Deux décochées, 45 lignes affichées |
| D-167 | confirmée : texte lu dans `app.R`, « peu fiables » et règle R15 présentes |
| D-168 | confirmée : le signal nomme bien chacune des entrées modifiées |
| D-169 | confirmée : signal en tête et dans l'État. L'export d'un résultat périmé reste juste, puisqu'il porte ses propres données |
| D-170 | confirmée : huit actions suivies au changement près, aucun signal d'un instant |
| D-171 | confirmée : par exemple `usp_tests_reserve1_II-1_20261231_215321.csv` |
| D-172 | confirmée : statut masqué sous l'autre famille de données |
| D-175 | confirmée : colonne constante, `a` et `b` NA ensemble, panneau gardé sans pointillé |
| D-176 | confirmée : à 15 × 15, phrase exacte à l'écran (« j = 9, 10, 11, 12 ne sont pas tracées… testée en j = 9, 10, 11 ») |
| D-177 | confirmée : règles et script partagés, écran identique au pixel après impression |
| D-179 | confirmée par lecture du texte (aucun cas à B ≥ 500 joué au navigateur) |
| D-182 | confirmée : 2.11.1 obtenu par npm et employé pour toutes mes mesures dans l'application |
| D-195 | confirmée : acceptable tant que la mesure au navigateur reste un point d'arrêt, car les tests lisent des textes de code et ne verraient pas IA-1 |

## 2. Constat de version

### IA-1 : à l'impression, les verdicts sortent en gris pâle, sans distinction de couleur

- **Nature** : défaut, **majeur à la limite** (mineur défendable). Importance normale. Il touche la restitution d'un verdict, donc le plancher de CV-12 s'applique dans tous les cas.
- **Emplacement** : `badge_verdict()`, `R/display_helpers.R:298-302` : texte blanc sur fond coloré, sans `print-color-adjust`. Touche les sections 3, 5 et 6 du rapport figé, interactif comme PNG.
- **Preuve** :
  - Commande : `node impr.js rap/premium_i2111.html …`, page 5 du PDF.
  - Au réglage d'impression par défaut, le navigateur n'imprime pas les fonds. « OK » et « ALERTE » sortent en gris RVB 171, contraste **2,30** sur 1, contre 15,6 pour le mot « diagnostic » voisin.
  - Contre-épreuve : la même page avec `print-color-adjust:exact` dans le badge retrouve ses couleurs, pour le même nombre de pages (23).
  - Capture avant et après : `/tmp/claude-0/s/250433500012/scratchpad/aud7e/_mes/pdf/m_badge.png`.
- **Déjà vu** : noté comme limite de mesure le 14/11 (« badges sans couleur de fond », `docs/revues/20261114-passage-de-remise/app-review-integral.md:104`), jamais tranché à ma connaissance.
- **Effet** : le rapport figé est la pièce du dossier. Imprimé ou enregistré en PDF, l'élément le moins lisible de chaque ligne est son verdict, et un ECHEC ne ressort pas. Aucune information n'est perdue.
- **Solutions** :
  1. ajouter `print-color-adjust:exact` (et sa forme `-webkit-`) au badge, une ligne, avec une assertion de test ; `R/display_helpers.R` étant touché, le relevé de #702 est à reverser ;
  2. à l'impression seulement, texte de la couleur du verdict, sans fond, ce qui économise l'encre ;
  3. conseiller à l'écran de cocher « Graphiques d'arrière-plan » ;
  4. maintenir.
- **Avis** : (1).
- **Non mesuré** : Firefox, impression par une vraie boîte de dialogue, badges de l'application elle-même.

**Issue proposée** (à créer si le mainteneur retient la correction)
- Titre : « Impression : les verdicts OK, ALERTE et ECHEC sortent en gris pâle indistinct »
- Libellés : `bug`, `needs-triage`
- Corps : `> *Rédigé par l'agent app-review (IA).*`, puis les rubriques Emplacement, Preuve, Effet et Solutions ci-dessus.

## 3. Mineurs

★ = touche σ_USP, un verdict ou la conformité.

- **★ m-1, virgule tapée dans un navigateur en anglais** : « 110,5 » saisi en x_3 devient 1105, sans message sur la virgule. En navigateur français, 110,5 est bien compris.
  - Cause : Chromium, non l'outil. La valeur retenue est visible, et sur ce cas l'aperçu avertit (ratio et amplitude hors plage).
  - Une phrase dans l'aide suffirait. Critère : aucun, ou E pour l'effet possible sur σ_USP.
- **★ m-2, valeurs arrondies à 15 chiffres par la grille** : le champ de saisie de shiny écrit 15 chiffres significatifs, et c'est lui que lit le calcul.
  - Pour un fichier dont les montants ont 17 chiffres : écart relatif de 1e-15 sur les données, 2,3e-10 sur σ_USP, verdicts identiques.
  - Mais l'empreinte des données de l'application diffère de celle d'un appel direct sur le même fichier (`14648666…` contre `8f043987…`, script `quinze.R`).
  - Sans effet affichable. À écrire au document si l'on compare des empreintes. Critère : reproductibilité.
- **m-3** `app.R:1631` : classeur de plusieurs feuilles refusé pour des lignes masquées, le motif dit « la feuille lue » sans la nommer.
- **m-4** : après « Reinitialiser les donnees », un import refusé ou un changement de méthode, le champ d'import garde le nom du dernier fichier et « Upload complete » (en anglais). Le statut de l'outil, lui, est juste.
- **m-5** `app.R:203-206` : au tout premier refus, le bandeau dit que « le resultat du calcul precedent a ete retire », alors qu'il n'y en a pas eu.
- **m-6** : sous la réserve n° 2, l'aide de l'onglet Tests décrit le TOST et le test de Pitman, absents de cette méthode.
- **m-7** : dans les PDF, libellés « Détail », « Synthèse » et titres de graphiques isolés en bas de page, le reste de la page étant blanc.
- **m-8** : la case annonce un PNG d'« environ 0,1 Mo », mesuré à 0,43 à 0,51 Mo (déjà relevé en C2-5).

Non repris car déjà écartés : « declarer TRUE ou FALSE » dans les motifs, hauteur des panneaux du trapèze, position du bouton de calcul, commentaire d'`app.R:1611`.

## 4. Non couvert

- Firefox, Edge et classeur écrit par Excel.
- Largeurs de 1 280 et 1 920 px pour les graphiques.
- Bandes à B ≥ 500 au navigateur.
- Branche sans plotly de l'application (vue seulement par le rapport en PNG).
- `test_rapport_html.R` et `test_application.R` : lancés, interrompus à ma limite de 55 s, donc **sans résultat**. La batterie de la session en tient lieu.

## 5. Scripts à verser

Dossier : `/tmp/claude-0/s/250433500012/scratchpad/aud7e/_mes/scripts/`

- **Nouveaux** : `classeurs.py`, `import.js`, `reimport.js`, `parcours.js`, `etat.js`, `divers.js`, `transition.js`, `rapport_app.js`, `quinze.R`, `m1_colonnes.R`.
- **Repris de C2-5** : `commun.js`, `impr.js`, `jouer.sh`, `rap.R`, `v2111.py` sans changement ; `lancer.R` avec une ligne de plus, qui journalise les erreurs levées.
- **Variables d'environnement attendues** : `CLS`, `CAP`, `DON`, `SORTIES`, `PLOTLYJS`, `NODE_PATH`.

Captures dans `/tmp/claude-0/s/250433500012/scratchpad/aud7e/_mes/cap/`, PDF dans `/tmp/claude-0/s/250433500012/scratchpad/aud7e/_mes/pdf/`. Mes serveurs sont arrêtés.
