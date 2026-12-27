*Rédigé par l'agent `audit` (IA), seconde revue de version 4.0.0, étape 7, consultation 5 (`engine.R`, § 10 : Merz-Wüthrich), le 26/12/2026.*

# Audit de version, lot 5 : méthode Merz-Wüthrich

Tête auditée `bc2c0a61` (`R/`, `app.R`, `tests/` identiques à la tête de lecture `822d92d8`, `git diff --quiet`) ; `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1`. R 4.3.3, `LC_ALL=C.UTF-8`, moteur chargé par `R/charger_moteur.R`. Scripts et sorties : `/tmp/claude-0/s/343136038069/scratchpad/etape7/5/`. Préfixe : N5-.

## 1. Couverture et verdict

### 1.1 Lu en entier

- `R/engine.R` : l. 13615-18135 (fin du § 9, tout le § 10, tête du § 11) ; l. 18484-18735 (`.run_engine_mw()`) ; l. 18737-19204 (`mw_influence()`, `mw_test_cellule_aberrante()`, `mw_contributions()`, `.mw_residus_par_groupe()`, `.mw_origine_intervalles()`, `mw_plots_data()`).
- Appelés, dans d'autres lots, lus pour la correction du § 10 : l. 380-520 (ex aequo, crédibilité), 4615-4720 et 4960-5290 (catalogue, `engine_p_mc()`, `.mc_p_values()`), 5400-5945 (`add()`, code sans les commentaires), 3144-3150 et 3320-3372 (`stat_dw()`, `test_runs()`), 4585-4612 (`test_rosner()`), 6077-6180 (`engine_p_famille()`, code sans les commentaires).
- Tests, dix fichiers en entier (8 409 lignes) : `test_merz_wuthrich.R`, `test_merz_wuthrich_suite.R`, `test_merz_wuthrich_trapeze.R`, `test_tables_mw.R`, `test_forme_close_m1.R`, `test_m5_diagnostic.R`, `test_b_effectif_mw.R`, `test_retirage_mw.R`, `generer_valeurs_externes.R`, `generer_valeurs_forme_close_m1.R` (sous `tests/unitaires/`).
- `tests/unitaires/js3_references_extrait.rds` : ouvert ; 156 valeurs gardées par cas Merz-Wüthrich, toutes égales aux références du commit `fa83766e`, dont les md5 (`9048af46…`, `ffcd249a…`) sont ceux que porte l'extrait.
- `docs/latex/doc_tests_usp.tex` : l. 6900-7330 (bootstrap de Mack), 16455-16990 (spécification, trapèze), 17168-18470 (M1 et tête de M2, passages longs tronqués à l'affichage), 18498-18600 (exposant de variance), 18926-19058 (calendaire), 19262-19340 (corrélation), 19530-19690 (cellule aberrante), 19963-20175 (M6), 16324-16452 (influence), 20380-20460 (p de famille, en partie).
- Règlement délégué (UE) 2016/467, annexe I, point 2), JO L 85 p. 18, lu en rendu graphique : la formule de la MSEP est celle de `mw_msep()`.

### 1.2 Non lu

- `.tex` : fiches M3 par diagonale, homogénéité entre années, Durbin-Watson, suites (l. 19061-19260, 19341-19520), M4 Rosner et M5 (l. 19691-19960), variance unitaire (l. 18677-18810), fin de la fiche exposant de variance, niveau sur trapèze au-delà de l. 16990, sections de calibration (l. 21339 et suivantes).
- Scripts de mesure Merz-Wüthrich de `tests/` (lot 7) ; `engine_lire_triangle()` (lot 4) ; tracés `plot_mw_*()` sauf `plot_mw_regressions()` et `plot_mw_origine()` (lot 6).
- Rmpfr et ChainLadder absents de la machine : les deux générateurs de valeurs externes n'ont pas été exécutés. Leurs valeurs en dur sont recoupées par les oracles de § 1.4.

### 1.3 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-52 | **confirmée** | `test_merz_wuthrich_trapeze.R` exécuté sur une copie : 166 assertions sur 166. Les cinq cas négatifs font échouer chacun la comparaison attendue. Les tirages sont bien alignés (un seul `sample()` distingue les deux flux), la substitution passe par `environment(run_engine)` et se restaure par `on.exit()`, une garde exclut la comparaison vide (13 clés, 99 réplications, valeurs finies). Les tolérances 1e-11 et 1e-8 sont 26 et 200 fois au-dessus des écarts mesurés (3,8e-13 ; 5e-11). |

### 1.4 Vérifications exécutées

| Vérification | Résultat |
|---|---|
| **Oracles indépendants** (`o1.R`) : 200 triangles et trapèzes tirés, 5 à 12 années ; `lm()`, `rstudent()`, `cor.test()`, `kruskal.test()`, MSEP en forme matricielle, aucun appel au moteur | σ estimé et 12 statistiques du catalogue sur 13 (toutes sauf Runs) égaux au moteur, écart relatif au plus 6,9e-11 ; mêmes `NA` |
| Taylor et Ashe : √MSEP et réserve | 1 778 967,66336 et 18 680 855,61 |
| Entrées aberrantes (`b1.R`, 30 appels) : 0, négatif, NA, NaN, ±Inf, texte, logique, vide, 1 × 1, 4 × 4, 8 × 4, 5 × 6, liste, tableau 3D | refusées par un motif métier, sans erreur R ; seule erreur R : `triangle = NULL` (erreur d'usage voulue). Acceptés comme prévu : data.frame par `run_engine()`, NaN ou Inf sous la diagonale (avertissement), matrice d'entiers (résultat identique au double) |
| Triangles limites (`c1.R`, `c2.R`, 28 cas, `run_engine()`, B = 99) : 5 × 5, 6 × 5, 8 × 5, 12 × 5, 16 × 5, 12 × 12, colonnes constantes, colonnes dégénérées (0, J-3, J-2, J-1, toutes sauf une), 2 et 3 résidus, lignes × 1e±12, entiers de 1 à 10, réserve négative | aucune erreur R, aucun avertissement R, aucune p hors de [0, 1], aucun NaN ni Inf, `p_mc >= p_min_mc` partout |
| Fichiers de test du lot, sur une copie du dépôt | les huit fichiers verts, code 0, aucun échec attendu : `merz_wuthrich` 112, `merz_wuthrich_suite` 160, `merz_wuthrich_trapeze` 166, `tables_mw` 17, `forme_close_m1` 29, `m5_diagnostic` 8, `b_effectif_mw` 30, `retirage_mw` 22 assertions |

## 2. Constats de version

### N5-1 — La p-value Monte-Carlo de la corrélation entre années de développement dépend du dernier bit de l'arrondi

- **Nature** : défaut, **majeur**. **Importance** : normale. Critères ADR 0018 : E3, E6 ; E2 à un seuil α saisi.
- **Emplacement** : `mw_stat_correlation_dev()`, `R/engine.R:15473` (`sum(w * Ts) / sum(w)`) ; comptage exact `s >= obs`, `s <= obs` d'`engine_p_mc()`, `R/engine.R:5190-5195`. Rangs de `.engine_minp_rangs()` (p de famille M3, p globale) : même cause.
- **Constat.** La statistique est discrète : une partie des triangles simulés a exactement la valeur observée (1 à 4 sur 999 à 8 × 8, une vingtaine ou une trentaine à 6 × 6). Elle est calculée en virgule flottante, et deux combinaisons de corrélations de même valeur théorique diffèrent souvent au dernier bit. Le comptage « au moins aussi grand que l'observé » est exact au bit : il perd ces égalités, ou les garde, selon l'arrondi. Les extrémités du support, elles, sont comptées à 1e-12 près (`R/engine.R:5201-5202`).
- **Preuve** (vérifié). p recalculée en entiers (`d1.R`), B = 999, graine par défaut :

| Triangle | p du moteur | p en arithmétique exacte | réplications égales à l'observé | vues égales |
|---|---|---|---|---|
| reserve2 8 × 8 | 0,170 | 0,170 | 1 | 0 |
| reserve2_trapeze 8 × 6 | 0,178 | 0,178 | 1 | 1 |
| Taylor-Ashe, sous-triangle 8 × 8 | **0,436** | **0,444** | 4 | 0 |
| Taylor-Ashe, 7 × 7 | **0,462** | **0,472** | 18 | 4 |
| reserve2, 7 × 7 | **0,046** | **0,048** | 2 | 1 |

  - Même statistique, sommée dans un autre ordre (`d3.R`, écart au plus 2,2e-16) : p de 0,702 à **0,686** sur reserve2 6 × 6, de 0,046 à 0,048 sur 7 × 7.
  - Triangles tirés sous H0 (`d2.R`, égalité jugée à 1e-9, qui redonne le calcul en entiers) : p sous-estimée sur 22 triangles 8 × 8 sur 55 (au plus 0,012, 0,0015 en moyenne) et 12 triangles 6 × 6 sur 65 (au plus 0,062). Aucun verdict changé à α = 0,10 sur ces 120 triangles.
  - Verdict changé à un α saisi : `run_engine()` sur reserve2 7 × 7 à α = 0,094 rend `ECHEC` (p = 0,046) ; la p exacte, 0,048, donne `ALERTE`.
  - Même phénomène, plus faible : Kruskal-Wallis à 5 × 5 (0,018 au plus) ; négligeable pour l'homogénéité de f_j et l'exposant de variance (0,003 au plus).
- **Ce que cela change.** La p est trop petite, donc légèrement anti-conservatrice, et n'est pas celle qu'écrit le document (`.tex` l. 6730). Une autre plateforme peut la changer d'un ou plusieurs pas de 0,002. σ_USP n'est pas touché. **Les sept références ne changent pas** : p_mc des 13 et 32 statistiques, et p de famille des deux cas Merz-Wüthrich, identiques avec un comptage à 1e-12 (`d4.R`, `d5.R`).
- **Solutions.**
  1. Rendre la statistique canonique dans `mw_stat_correlation_dev()` : sans ex aequo, calcul en entiers par les Σd² ; avec ex aequo, valeur arrondie à 12 chiffres. Ne touche ni `engine_p_mc()` ni la branche lognormale. Ne traite pas Kruskal-Wallis à 5 × 5.
  2. Compter à la tolérance `TOL_DISPERSION_MC` dans `engine_p_mc()` et `.engine_minp_rangs()`, pour les seules statistiques à champ `extremes`. Traite tout, mais touche le code commun : l'empreinte change, et la règle de #677 demande au moins le rejeu.
  3. Déclarer la limite au document, sans changer le code.
- **Avis** : solution 1, avec un cas de test (reserve2 7 × 7 : 0,048) et le tableau avant / après. Le même contrôle reste à faire pour les autres statistiques discrètes par le lot 2. Visa d'`actuary` (p-value), du mainteneur si un verdict change.

### N5-2 — La ligne « Cellule aberrante » décrit sa statistique à l'envers

- **Nature** : défaut, **majeur** (texte restitué faux, sans effet sur le calcul). **Importance** : normale. Critère : E5.
- **Emplacement** : `R/engine.R:17969-17970`, champ `detail`.
- **Constat et preuve** (vérifié). Tout rapport écrit : « signale une cellule aberrante du triangle (**plus petit residu studentise externe**) ». La statistique est la plus petite **p-value** des résidus studentisés, donc un résidu grand. Sur reserve2 (`v1.R`) : cellule retenue (0,2), |t| = 2,318, p = 0,1033 ; le plus petit |t| vaut 0,086, en (3,3). Le champ `stat_nom` (« M = min p_ij ») et la fiche `mw:m4gr` sont justes.
- **Ce que cela change** : un lecteur du dossier lit le contraire de ce que fait le test. Texte présent dans toutes les sorties Merz-Wüthrich, figé par `test_merz_wuthrich_suite.R:1822-1826` et par les références `reserve2` et `reserve2_trapeze`.
- **Solutions** : (1) « (plus petite p-value des residus studentises externes) », patch non numérique des deux références et du test ; (2) attendre le prochain commit qui touche les références, comme #694, avec une phrase au document.
- **Avis** : solution 1, dans le même commit que N5-3 et, si l'occasion convient, #694. Texte à valider par `actuary` (deux phrases, 400 caractères).

### N5-3 — Le document dit que le moteur nomme la cellule aberrante ; il ne la nomme plus, et l'interface en nomme une autre

- **Nature** : défaut, **majeur** (contradiction entre code et documentation). **Importance** : normale. Critère : E5.
- **Emplacement** : `docs/latex/doc_tests_usp.tex:19635` (fiche `mw:m4gr`, rubrique `\Usage`) : « Le moteur nomme la cellule du minimum, ce qui rend le résultat directement actionnable ». Code : `R/engine.R:17932-17973`.
- **Preuve** (vérifié, `m1.R`). Depuis #514, la ligne ne porte que « t(i,j) de la cellule du minimum = -2,318 », sans i ni j ; aucun champ de `res` ne les donne. Seul un appel direct à `mw_test_cellule_aberrante()` les rend. Sur reserve2, la note et le graphique d'influence nomment la cellule **(1,4)** (plus grand |DFBETAS|, colonne que le test ne couvre pas) ; celle du test est **(0,2)**.
- **Ce que cela change** : après un `ECHEC`, l'utilisateur ne sait pas quelle cellule vérifier, et peut contrôler la mauvaise.
- **Solutions** : (1) corriger la phrase du document (appel direct de la fonction, et mise en garde sur la cellule du graphique d'influence) ; (2) restituer la cellule dans la ligne (« cellule (i = 0, j = 2) »), avec patch des références ; (3) les deux.
- **Avis** : solution 3 si N5-2 est corrigé (même commit, même patch), sinon solution 1 en C3. #514 a retiré la cellule par décision (Q-3) : la solution 2 la renverse, au mainteneur de trancher.

## 3. Défauts mineurs

- **m-1** `R/engine.R:19094` : colonne à C(i,j) constant (entrée acceptée, avec ou sans avertissement selon les facteurs) : `length(coef(m)) == 2` est toujours vrai, `lm()` rend `b = NA`, et `a` reçoit la moyenne de C(i,j+1). Le rapport figé en PNG perd **tout** le graphique « Régressions par année de développement » : « Graphique indisponible : 'a' and 'b' must be finite » (`e1.R`, triangle T4 des tests : `C(0..5,1) = 1050`). Correction : tester `!anyNA(coef(m))`, plus un cas de test. Bug réel, cas rare ; aucun critère de l'ADR 0018. À remonter si la session juge que la perte d'un graphique compte.
- **m-2** `tests/unitaires/test_merz_wuthrich.R:894-898` : l'assertion dite « sans T-1 » cherche `"#312"` dans le `detail`, chaîne qui n'y figure jamais. Contrôle qui ne peut pas échouer : un mutant qui joint la phrase T-1 passe (`m1.R`). Remplacer par `!grepl(t1, l$detail, fixed = TRUE)`.
- **m-3** `test_merz_wuthrich_suite.R:1878`, `test_merz_wuthrich_trapeze.R:1039` et `:1178`, `test_application_partie_2.R:1000`, `test_rapport_html.R:3673` : `r$parametre` n'existe pas ; il est lu par correspondance partielle de `$` avec `parametre_final`. À la première ligne, un champ renommé donnerait `all.equal(NULL, NULL)`, donc un succès.
- **m-4** `.tex` l. 19279 (`mw:m3cor`, « Cadre ») : « Pour chaque paire de colonnes adjacentes » ; le code écarte la paire à deux facteurs (`R/engine.R:15456`), ce que seule la rubrique `\Usage` laisse entendre. Critère : E5, faible. Lié à la question Q-1.
- **m-5** Fonctions du moteur sans appel dans `R/` ni `app.R`, gardées pour les tests : `.mw_summary_lm()`, `.mw_spearman_p()`, `.mw_triangle_incomplet()`, `mw_simuler_triangle()`. La première est déclarée telle ; les autres non.
- **m-6** `R/engine.R:13787` : le retour d'une entrée non matricielle n'a pas le champ `avertissements`, présent dans l'autre retour.
- **m-7** Textes périmés : `test_retirage_mw.R:194`, « les lignes ne portent pas mc_nom » (faux depuis #330) ; `test_merz_wuthrich_suite.R:1467` et `:1496`, titres citant des textes retirés par #514.
- **m-8** `R/engine.R:14886` : le motif du triangle totalement dégénéré imprime la MSEP calculée (3,8e-23 mesuré), bruit d'arrondi propre à la plateforme. Hors références ; choix déjà pris (#192).
- **m-9** `test_merz_wuthrich_suite.R:660-662` : assertion sur une durée (« moins d'une seconde »), fragile sur une machine chargée.

## 4. Questions

### 4.1 Reprises, avec réponse

- **`actuary-4`, § 4, cas M3** (dispersion des colonnes 0 à J-2 réduite d'un facteur 1e-9 : p d'Alpha `NA` sur le trapèze complet, 0,0100 sur le réduit). *Vérifié* (`e2.R`) : motif « loi simulee de dispersion nulle ». `engine_p_mc()` compare l'étendue simulée à 1e-12 en absolu quand |obs| < 1 ; l'étendue d'Alpha vaut 8,4e-13 sur le complet et 1,04e-12 sur le réduit, de part et d'autre du seuil. Il faut des facteurs dispersés de l'ordre de 1e-11 : aucun effet sur des données réelles. Le document annonce déjà que les deux p peuvent différer dans ce cas. Pas de constat.
- **Première revue, rubrique 5, `actuary-3`** : forme du test de la propriété de CV-7, voir D-52 ; confirmée. Le statut de `tests/simulation_jm1_trapeze_t8.R` relève du lot 7.
- **`actuary-4`, « si AR-2 est retenu »** (#691) : *vérifié* (`r1.R`). `tz_reduction()`, relue telle quelle dans le test, accepte un carré contre sa troncature : les sept contrôles sont vrais sur reserve2 8 × 8 et sur Taylor-Ashe 8 × 8. Le cas de test de #691 tient en deux appels.

### 4.2 Pour `actuary`

- **Q-1.** `mw_stat_correlation_dev()` écarte la paire de colonnes à deux facteurs. De mémoire, sans relecture du texte, Mack (1994, annexe G) la garde avec le poids 1 (somme de k = 2 à I - 2). Sur reserve2 (`q1.R`) : ρ̂ = 0,359 dans l'outil, 0,269 avec elle. Écart voulu ? S'il l'est, l'écrire comme les trois écarts déclarés du test calendaire.
- **Q-2.** Texte de remplacement de N5-2, et place de la cellule (N5-3) dans la limite de 400 caractères.
- **Q-3.** À T = 5, trois tests de M1 et M2 sont « non applicables » faute de deux colonnes (Fisher à K = 1). Le document le dit ; la ligne dit seulement « statistique observee non finie ». Faut-il un motif propre ? Sans effet sur un résultat.

## 5. Retour

- **Statut** : `complet` pour le code et les tests du lot ; `partiel` pour le `.tex` (§ 1.2).
- **Conclusion** : **conforme avec réserves**. La formule de la MSEP, σ_USP, les ajustements et les statistiques sont justes, vérifiés par des calculs indépendants. Trois constats majeurs, d'importance normale : un sur une p-value, deux sur le texte d'une même ligne. Aucun bloquant.
- **Non vérifié** : effet de N5-1 sur les niveaux et puissances publiés de la corrélation (mesurés avec le comptage actuel ; l'écart mesuré ici, 0,0015 en moyenne, va dans le sens d'un niveau un peu plus bas après correction) ; p de famille des cinq cas lognormaux avec un comptage tolérant ; comportement réel sous Windows.
- **Prochaine action** : porter Q-1 et Q-2 à `actuary` avant la séance ; demander au lot 2 si les autres statistiques discrètes ont le défaut de N5-1.
