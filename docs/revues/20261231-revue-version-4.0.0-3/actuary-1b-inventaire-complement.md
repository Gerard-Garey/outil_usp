*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 2, le 31/12/2026.*

# Complément de l'inventaire : tableaux, lignes retirées du document, texte de C3, scripts

Relance ciblée de `actuary-1-inventaire.md`, qui n'est pas modifié. Même diff : `git diff 4c5423d2..f6c08ce5`. **5 décisions de plus, A-102 à A-106.** Recensement sans jugement.

**Réponse aux deux recherches demandées**

- **Changement montré par un tableau, ni expliqué ni visé** : aucun σ_USP, aucune p-value, aucun verdict. Un changement d'affichage est montré et visé avec le tableau, sans être nommé dans l'énoncé du visa (signalement 1). Deux cas ne montrent qu'un décompte de lignes changées (signalement 2).
- **Énoncé de fond retiré du `.tex` sans décision consignée** : aucun trouvé. Deux retraits ou remplacements ne sont pas au suivi, mais sont acceptés par `actuary-8` de C2-2 (signalement 5).

## 1. Ce qui a été lu

**Lu en entier**
- **Tableaux, toutes les lignes de cas** : `tableau-712` à `-715` (C2-2) ; `tableau-717`, `-718`, `-718-colonne-en-plus`, `-719`, `-720` et `-721` (C2-3) ; `docs/tableaux/20261231-issue732-series-ts.md` ; `docs/tableaux/20261231-issue702-perequation-entiere.md` ; `docs/tableaux/20261225-issue669-refus-xiv1.md`.
- **`docs/tableaux/20261225-issue670-perequation-entiere.md`** : lu par sa comparaison ligne à ligne avec celui de #702. Les parties 1 et 2 et le tableau de cas de la partie 3 sont identiques.
- **Lignes retirées du `.tex`** : les 319 lignes, par un diff mot à mot de chaque bloc (texte retiré et texte qui le remplace), rapproché du suivi.
- **`actuary-1-textes.txt`** (C3) : identique au § 7 de l'avis amont, caractère pour caractère hors blancs de bord (81 blocs sur 81, *vérifié* par script).

**Lu en partie, comme demandé**
- **Scripts versés** : premières lignes, chemins, graines, B, seuils et tolérances de tous les fichiers de C2-2 (31) et de C2-3, et des 16 de C2-6. Le corps des scripts n’est pas lu.
- En-têtes de `tests/tableau_p_values_et_lois.R`, `tests/tableau_lecture_fichiers.R` et `tests/outils_classes_simulees.R`, pour attribuer A-102 et A-103.

**Non lu** : le corps des scripts ; le PDF (exclu) ; `tableau-670-vise-commit-2d41b4a.md` (dossier de B6, lot de `regulatory`).

## 2. Décisions recensées

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-102 | En C2-3, les six tableaux comparent tous au même moteur d'avant, celui de `main` (`a3d7f5c2`), et chacun contrôle que l'effet des issues déjà entrées ne s'y mêle pas ; en C2-2, chaque tableau partait du moteur de l'issue précédente. | auteur non dit par les pièces (session de réalisation) | 29-30/12/2026 ; `d5b0e578` à `d028dd34` | en-tête de `tests/tableau_lecture_fichiers.R` ; introduction de chaque tableau | code (tests) ; organisation | ce que montre un tableau visé ; rejeu possible depuis `main` |
| A-103 | Les classes `zoo`, `xts` et `integer64` sont simulées dans les tests et dans le tableau visé de #732, sans dépendance nouvelle ; l'accord avec les vrais paquets a été vérifié une fois, à la main. | `coder-approfondi` ; accord contrôlé par `audit` et `actuary` | 31/12 ; `e74c134e` | `tests/outils_classes_simulees.R`, en-tête ; tableau de #732, « Classes simulées » ; `audit-6`, point 2 | code (tests) ; fond (`actuary`) | preuve d'un changement visé ; une évolution de ces paquets ne serait pas vue ; une seule série `zoo` ou `xts`, paquet chargé, n'est pas reproduite |
| A-104 | Le relevé de #702 (31/12) réimprime la phrase du visa du 25/12, donné sur un autre moteur, parce que les 14 σ_USP visés sont retrouvés à 1e-6 près. | mainteneur (CV-11, principe) ; `coder-approfondi` | 31/12 ; `85093939` | tableau de #702, première ligne et contrôle « Valeurs visées » | organisation | portée dans le temps d'un visa |
| A-105 | Les scripts des mesures d'agents sont versés « tels qu'exécutés », non relançables sans adaptation (chemins de session), en C2-2 et C2-3 ; en C2-6, seuls ceux d'`app-review` le sont ; en C3, aucun. | session | 28 au 31/12 | README des dossiers de C2-2 et C2-3 ; aucune règle trouvée | organisation | rejeu des mesures citées par les avis, l'ADR 0005 et le document |
| A-106 | L'épreuve lognormale de l'effet de la tolérance (Smirnov changé à T = 9, 11 et 15, inchangé à T = 8, 10 et 14) repose sur un jeu simulé par T et une tolérance de 1e-11, non celle du moteur (1e-12). | `actuary-approfondi` | 28-29/12 ; `3e544991` | tex, `sec:lecture-conjointe` (un jeu par T est dit, la tolérance ne l'est pas) ; `doc10-f2.R`, `doc11-s0.R` ; `actuary-11`, § 4, pour les références | fond (`actuary`) | portée d'un constat de simulation du document |

## 3. Lignes du premier rapport à corriger ou à préciser

| Ligne | Correction |
|---|---|
| A-1 | La p globale 0,100 → 0,095 n'est pas mesurée sur le coin 7 × 7 : elle l'est sur le coin 6 × 6, graine 8, B = 199. |
| A-70 | Ajouter aux effets montrés par le tableau : trois objets changés par leurs seuls attributs, et le graphique des réserves d'un triangle `mts`, « indisponible → tracé ». |
| A-97 | À lire avec A-105 : la mention « sans script versionné » couvre aussi des scripts versés mais non relançables (C2-2) et des mesures sans aucun script versé (C3). |
| § 1 et statut | Les sources classées « en partie » ou « non lu » sont désormais lues, sauf celles que cite le § 1 ci-dessus. |

## 4. Signalements pour les relecteurs (sans jugement)

**Tableaux**

1. **#732, graphique du triangle `mts`** : le changement est dans le tableau visé et dans le message de `e74c134e`. Il n'est ni dans l'introduction du tableau, ni dans la ligne E-31/12 (visa de #732) de la feuille de route, ni dans la PR #746 (*vérifié*, `git grep`). Il ne touche aucun σ_USP ni verdict.
2. **#732, lignes de test non détaillées** : le détail n'est donné que pour deux séries `integer64` sans T. Pour T = 5 (23 lignes) et pour le cas à σ_USP corrigé (26 lignes), le tableau ne donne que le décompte. Selon `actuary-5`, Pitman passe à `ECHEC` à T = 5, contre `ALERTE` dans le détail publié ; l'introduction annonce « ALERTE et ECHEC compris », sans ce cas.
3. **Colonne en plus (#718)** : le visa cite un σ_USP jusqu'à quatre fois trop bas. Le tableau montre aussi des erreurs dans l'autre sens : 0,0665 (« Primes » après `i`) et 0,0838 (« Provisions ») au lieu de 0,0476.
4. **#719** : 316 altérations d'un bit sans effet sur les valeurs, lues justement avant, sont refusées aussi. Le tableau l'explique ; la ligne du visa parle de classeurs « à l'archive incohérente », sans ce nombre.

**Document**

5. **Textes retirés ou remplacés sans entrée au suivi**, acceptés par `actuary-8` de C2-2 :
   - `fiche:rv-delta` : l'argument `p_mc_ext`, les champs à `NA` d'une borne non calculable, et « `run_engine()` reste `ok = TRUE` ». Ce dernier point est écrit à `sec:controles` et `p_mc_ext` reste décrit ailleurs ; `actuary-8` dit les champs à `NA` à l'index.
   - Mesure de puissance de `mw:m3cor` : la chaîne de calcul n'est plus dite « inchangée », mais « la même dans les deux mesures », le comptage des égalités ayant changé depuis (#712).
6. **C3** : huit des 81 blocs dictés ne figurent plus tels quels à `f6c08ce5` (1a, 2b, 2d, 4d, 5v, 6u, 7a, 7b). Les huit étaient posés à `b03a7e90` ; leurs retouches sont consignées au suivi.

**Scripts**

7. **Fichiers appelés mais non versés** : `t/com.R`, que lisent six scripts de la revue finale de C2-3 (`revue-a` à `revue-e`, `revue-reg`) ; `res.rds` (#612) ; les générateurs des suites de CRC et de plusieurs classeurs d'essai. `fuzz.R` et `revue-fuzz.R` sont identiques (*vérifié*, `cmp`).
8. **Graines et effectifs relevés** : simulations du § 1 de l'avis sur #713, 40 000 tirages, graine 3 ; altérations de classeur, 3 000, graine 9 ; textes CSV au hasard, graine 1 ; Merz-Wüthrich, B = 999, graines 101 à 112 et 201 à 212 (tolérance), 1 à 10 (p de famille). Ils concordent avec les rapports, où ceux-ci les donnent.
9. **`doc10-c.R`** : son commentaire annonce un comptage à 1e-9 relatif, son code emploie 1e-10.

## 5. Retour

- **Statut** : `complet` pour la portée de la relance.
- **Résultat** : 5 décisions, 4 lignes corrigées ou précisées, 9 signalements ; aucun changement de résultat inexpliqué ou non visé trouvé dans les tableaux.
- **Preuves** :
  - *vérifié* : lecture des tableaux ; comparaison des 81 blocs avec l'avis amont et avec le `.tex` à `b03a7e90` et `f6c08ce5` ; recherches citées ;
  - *repris des pièces* : toutes les valeurs, aucune n'ayant été remesurée ;
  - *hypothèse* : un texte retiré est tenu pour consigné quand le suivi le cite ou en dit le motif, ou qu'un avis versé l'accepte.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : aucune nouvelle.
- **Critères déclenchés** (`routage.md`, § 4) : aucun.
- **Constats hors périmètre** : aucun.
- **Resterait non lu** : le corps des scripts versés, le PDF, et `tableau-670-vise-commit-2d41b4a.md`.
- **Prochaine action recommandée** : joindre A-102 à A-106 à la réunion des listes.
