# S10, étape 4 (#48, test de Bartels) — tableau avant / après

Arbre de travail sur `claude/bartels-et-enveloppes`, tête `a200058` (non commité ; les commits `38c53c9` et `a200058`, postérieurs à `d9f8bb0`, ne touchent que des documents : `git diff --name-only d9f8bb0 a200058` ne liste ni `R/`, ni `tests/`, ni `app.R`, seulement `CONTEXT.md`, `docs/adr/0014-…`, `docs/feuille-de-route.md` et `docs/revues/20261128-s10-bartels-enveloppes/…`, dont trois scripts de mesure versés). Session Linux, R 4.3.3, `LC_ALL=C.UTF-8`. Rédigé par `coder-approfondi` ; procédure de `.claude/skills/verifier-reproductibilite/SKILL.md`, arrêtée à l'étape 3 (aucune régénération).

## Sources et commandes

1. `Rscript tests/test_reproductibilite.R` : volet `identical()` (deux appels à graine égale) vert ; écart aux références sur les cinq cas lognormaux, `reserve2` et `reserve2_trapeze` conformes. σ_USP affichés : premium 0.1114524114, reserve1 0.1073524114, reserve2 0.0497764613, premium_ii6 0.1483524114, premium_net 0.1032524114, premium_interieur 0.0871308679, reserve2_trapeze 0.0475797067.
2. `Rscript tests/comparer_references.R` (comparaison par position, 1e-6) : `reserve2` et `reserve2_trapeze` CONFORMES (0 feuille non strictement identique) ; cinq cas lognormaux NON CONFORMES, 1309 feuilles (1319 pour `premium_interieur`). Ces feuilles viennent du décalage d'un rang des lignes après la ligne nouvelle (rang 31) : `tests[[k]]` de la référence y est comparé à `tests[[k+1]]` de l'arbre. S'y ajoutent les vecteurs nommés du bootstrap, plus longs d'un élément. La comparaison par clé ci-dessous en fait le tableau lisible.
3. Comparaison par clé, références versionnées de HEAD (produites par la CI) contre l'arbre, avec `comparer_objets()` (1e-6 par valeur). Lignes appariées par (famille, test), statistiques du bootstrap par nom. Script hors dépôt : `table_avant_apres.R` (scratchpad).
4. Contrôle au bit près sur la même machine : les sept cas calculés par le moteur de HEAD (copie `git archive HEAD`) et par l'arbre, comparés par `identical()` (`comparer_avant_apres.R`, scratchpad). Résultat : mêmes écarts que ci-dessous, et rien d'autre. `reserve2` et `reserve2_trapeze` sont des objets entièrement `identical()`. Sur les cinq cas lognormaux, toutes les composantes hors `tests` et `bootstrap` sont `identical()` (`plots_data`, `parametre_final`, `ic_bootstrap`, `jackknife`, `lr_delta`, `metadata`…). Les anciens éléments et les anciennes colonnes de chaque vecteur du bootstrap sont `identical()`, et `z_boot`, `p_mc_regime`, `sigma_boot` sont inchangés.

5. Reprise de l'étape 4 (mention M21b, exemption A5, décomptes des scripts de mesure, contrôle d'egal_oracle()) : les sept cas calculés sur l'état précédent (reconstruit : `git archive a200058` + diff de l'état précédent) et sur l'arbre repris sont `identical()` au bit près, cas par cas (`reprise_prev.rds` et `reprise_apres.rds`, scratchpad) ; `tests/test_reproductibilite.R` rend un journal identique, hors durées, à celui de l'état précédent (`etape4/repro.log` contre `repro_reprise.log`). Le tableau ci-dessous est inchangé : la mention ne se pose qu'à T > 9, tous les cas de référence sont à T = 8.

## Synthèse

| Cas | σ_USP | Verdicts existants | Lignes existantes changées (hors rangs) | Ligne nouvelle | Bootstrap |
|---|---|---|---|---|---|
| premium | identique (0.1114524) | inchangés | p de famille E., p globale LC | Bartels : RVN 1,5, p exacte 0,4703373 retenue, OK | + `Bartels` (colonne et éléments), anciens identiques |
| reserve1 | identique (0.1073524) | inchangés | idem | idem | idem |
| premium_ii6 | identique (0.1483524) | inchangés | idem | idem | idem |
| premium_net | identique (0.1032524) | inchangés | idem | idem | idem |
| premium_interieur | identique (0.08713087) | inchangés | idem | Bartels : RVN 2,357, p MC 0,526 (conditionnelle V3b) retenue, OK | idem |
| reserve2 | identique (0.04977646) | inchangés | aucune | aucune | identique |
| reserve2_trapeze | identique (0.04757971) | inchangés | aucune | aucune | identique |

## Détail par cas (par clé, références contre arbre)

### premium

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.1114524, arbre 0.1114524, conforme : TRUE
- Lignes de tests : 53 -> 54 ; nouvelles : E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) || Test de Bartels (rangs de von Neumann) ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 2

| Ligne | Champ | Avant (reference) | Apres (arbre) |
|---|---|---|---|
| p de famille (minP, lecture conjointe) | estim |        3 |        4 |
| p de famille (minP, lecture conjointe) | p_mc |    0.316 |     0.35 |
| p de famille (minP, lecture conjointe) | err_mc | 0.01470919 | 0.01509065 |
| p de famille (minP, lecture conjointe) | detail | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs], voir aussi "p globale (minP, lecture conjointe de la batterie)". | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels], voir aussi "p globale (minP, lecture conjointe de la batterie)". |
| p globale (minP, lecture conjointe de la batterie) | estim |       17 |       18 |
| p globale (minP, lecture conjointe de la batterie) | p_mc |    0.131 |    0.136 |
| p globale (minP, lecture conjointe de la batterie) | err_mc | 0.01067487 | 0.01084535 |
| p globale (minP, lecture conjointe de la batterie) | detail | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 17 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 18 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". |

- Ligne nouvelle (rang 31, apres "Test des suites (aleatoire des signes)") : stat RVN =      1.5 ; p_exacte 0.4703373 ; p_mc     0.49 (err 0.02721471) ; p_retenue 0.4703373 ; nature exacte ; verdict OK ; p_min 9.920635e-05 ; p_min_mc       NA ; inoperant FALSE
- `bootstrap` : 17 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_obs$Bartels, p_mc$Bartels, err_mc$Bartels, B_effectif$Bartels, granularite_stat$Bartels, motif_mc$Bartels, p_min_mc$Bartels, stats_boot[, Bartels]

### reserve1

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.1073524, arbre 0.1073524, conforme : TRUE
- Lignes de tests : 53 -> 54 ; nouvelles : E. H4 - independance et validite du MV (annexe XVII C(2)(e)(iv)) || Test de Bartels (rangs de von Neumann) ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 2

| Ligne | Champ | Avant (reference) | Apres (arbre) |
|---|---|---|---|
| p de famille (minP, lecture conjointe) | estim |        3 |        4 |
| p de famille (minP, lecture conjointe) | p_mc |    0.316 |     0.35 |
| p de famille (minP, lecture conjointe) | err_mc | 0.01470919 | 0.01509065 |
| p de famille (minP, lecture conjointe) | detail | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs], voir aussi "p globale (minP, lecture conjointe de la batterie)". | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels], voir aussi "p globale (minP, lecture conjointe de la batterie)". |
| p globale (minP, lecture conjointe de la batterie) | estim |       17 |       18 |
| p globale (minP, lecture conjointe de la batterie) | p_mc |    0.131 |    0.136 |
| p globale (minP, lecture conjointe de la batterie) | err_mc | 0.01067487 | 0.01084535 |
| p globale (minP, lecture conjointe de la batterie) | detail | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 17 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 18 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". |

- Ligne nouvelle (rang 31, apres "Test des suites (aleatoire des signes)") : stat RVN =      1.5 ; p_exacte 0.4703373 ; p_mc     0.49 (err 0.02721471) ; p_retenue 0.4703373 ; nature exacte ; verdict OK ; p_min 9.920635e-05 ; p_min_mc       NA ; inoperant FALSE
- `bootstrap` : 17 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_obs$Bartels, p_mc$Bartels, err_mc$Bartels, B_effectif$Bartels, granularite_stat$Bartels, motif_mc$Bartels, p_min_mc$Bartels, stats_boot[, Bartels]

### reserve2

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.04977646, arbre 0.04977646, conforme : TRUE
- Lignes de tests : 25 -> 25 ; nouvelles : aucune ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 0
- `bootstrap` : 14 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_boot[, ]

### premium_ii6

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.1483524, arbre 0.1483524, conforme : TRUE
- Lignes de tests : 53 -> 54 ; nouvelles : E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) || Test de Bartels (rangs de von Neumann) ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 2

| Ligne | Champ | Avant (reference) | Apres (arbre) |
|---|---|---|---|
| p de famille (minP, lecture conjointe) | estim |        3 |        4 |
| p de famille (minP, lecture conjointe) | p_mc |    0.316 |     0.35 |
| p de famille (minP, lecture conjointe) | err_mc | 0.01470919 | 0.01509065 |
| p de famille (minP, lecture conjointe) | detail | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs], voir aussi "p globale (minP, lecture conjointe de la batterie)". | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels], voir aussi "p globale (minP, lecture conjointe de la batterie)". |
| p globale (minP, lecture conjointe de la batterie) | estim |       17 |       18 |
| p globale (minP, lecture conjointe de la batterie) | p_mc |    0.131 |    0.136 |
| p globale (minP, lecture conjointe de la batterie) | err_mc | 0.01067487 | 0.01084535 |
| p globale (minP, lecture conjointe de la batterie) | detail | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 17 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 18 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". |

- Ligne nouvelle (rang 31, apres "Test des suites (aleatoire des signes)") : stat RVN =      1.5 ; p_exacte 0.4703373 ; p_mc     0.49 (err 0.02721471) ; p_retenue 0.4703373 ; nature exacte ; verdict OK ; p_min 9.920635e-05 ; p_min_mc       NA ; inoperant FALSE
- `bootstrap` : 17 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_obs$Bartels, p_mc$Bartels, err_mc$Bartels, B_effectif$Bartels, granularite_stat$Bartels, motif_mc$Bartels, p_min_mc$Bartels, stats_boot[, Bartels]

### premium_net

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.1032524, arbre 0.1032524, conforme : TRUE
- Lignes de tests : 53 -> 54 ; nouvelles : E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) || Test de Bartels (rangs de von Neumann) ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 2

| Ligne | Champ | Avant (reference) | Apres (arbre) |
|---|---|---|---|
| p de famille (minP, lecture conjointe) | estim |        3 |        4 |
| p de famille (minP, lecture conjointe) | p_mc |    0.316 |     0.35 |
| p de famille (minP, lecture conjointe) | err_mc | 0.01470919 | 0.01509065 |
| p de famille (minP, lecture conjointe) | detail | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs], voir aussi "p globale (minP, lecture conjointe de la batterie)". | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels], voir aussi "p globale (minP, lecture conjointe de la batterie)". |
| p globale (minP, lecture conjointe de la batterie) | estim |       17 |       18 |
| p globale (minP, lecture conjointe de la batterie) | p_mc |    0.131 |    0.136 |
| p globale (minP, lecture conjointe de la batterie) | err_mc | 0.01067487 | 0.01084535 |
| p globale (minP, lecture conjointe de la batterie) | detail | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 17 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 18 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". |

- Ligne nouvelle (rang 31, apres "Test des suites (aleatoire des signes)") : stat RVN =      1.5 ; p_exacte 0.4703373 ; p_mc     0.49 (err 0.02721471) ; p_retenue 0.4703373 ; nature exacte ; verdict OK ; p_min 9.920635e-05 ; p_min_mc       NA ; inoperant FALSE
- `bootstrap` : 17 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_obs$Bartels, p_mc$Bartels, err_mc$Bartels, B_effectif$Bartels, granularite_stat$Bartels, motif_mc$Bartels, p_min_mc$Bartels, stats_boot[, Bartels]

### premium_interieur

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.08713087, arbre 0.08713087, conforme : TRUE
- Lignes de tests : 53 -> 54 ; nouvelles : E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) || Test de Bartels (rangs de von Neumann) ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 2

| Ligne | Champ | Avant (reference) | Apres (arbre) |
|---|---|---|---|
| p de famille (minP, lecture conjointe) | estim |        5 |        6 |
| p de famille (minP, lecture conjointe) | p_mc |    0.423 |     0.46 |
| p de famille (minP, lecture conjointe) | err_mc | 0.01563059 | 0.0157686 |
| p de famille (minP, lecture conjointe) | detail | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, DWr, Runsr], voir aussi "p globale (minP, lecture conjointe de la batterie)". | Diagnostic sans verdict : une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree). Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels, DWr, Runsr], voir aussi "p globale (minP, lecture conjointe de la batterie)". |
| p globale (minP, lecture conjointe de la batterie) | estim |       22 |       23 |
| p globale (minP, lecture conjointe de la batterie) | p_mc |     0.65 |    0.653 |
| p globale (minP, lecture conjointe de la batterie) | err_mc | 0.01509065 | 0.01506047 |
| p globale (minP, lecture conjointe de la batterie) | detail | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 22 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". | Diagnostic sans verdict : une p globale faible signale qu'au moins une hypothese de la batterie est mise en cause sous le modele ajuste, compte tenu des 23 tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo et non les p retenues). Une p elevee n'atteste pas l'adequation du modele (puissance non mesuree), voir les lignes "p de famille (minP, lecture conjointe)". |

- Ligne nouvelle (rang 31, apres "Test des suites (aleatoire des signes)") : stat RVN = 2.357143 ; p_exacte       NA ; p_mc    0.526 (err 0.02785857) ; p_retenue    0.526 ; nature Monte-Carlo (bootstrap parametrique, conditionnel au regime interieur de delta estime) ; verdict OK ; p_min 9.920635e-05 ; p_min_mc    0.002 ; inoperant FALSE
- `bootstrap` : 17 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_obs$Bartels, p_mc$Bartels, err_mc$Bartels, B_effectif$Bartels, granularite_stat$Bartels, motif_mc$Bartels, p_min_mc$Bartels, stats_boot[, Bartels]

### reserve2_trapeze

- Composantes hors `tests`, `bootstrap`, `metadata` en ecart au seuil : aucune
- `metadata` (hors champs d'execution) conforme : TRUE
- sigma_USP : reference 0.04757971, arbre 0.04757971, conforme : TRUE
- Lignes de tests : 25 -> 25 ; nouvelles : aucune ; disparues : aucune
- Lignes existantes en ecart au seuil (par cle) : 0
- `bootstrap` : 14 elements ; anciens noms ou colonnes conformes : TRUE ; en ecart : aucun ; noms ou colonnes nouveaux : stats_boot[, ]

## Explication de chaque écart

- **Ligne nouvelle « Test de Bartels (rangs de von Neumann) »** (famille E., rang 31, juste après « Test des suites (aleatoire des signes) ») : c'est l'objet de #48. Toutes les lignes suivantes descendent d'un rang, ce qui produit les feuilles de la comparaison par position.
- **p de famille E.** : la ligne Bartels est un test de variante principale, de sens « ne pas rejeter », avec une p Monte-Carlo finie : elle entre dans la famille (`engine_p_famille()`). `estim` (nombre de membres) 3 → 4 (5 → 6 sur `premium_interieur`) ; p_mc 0,316 → 0,350 et 0,423 → 0,460 ; err_mc recalculé ; liste des clés du `detail` complétée par `Bartels`. Ce sont les valeurs prévues par `actuary` (§ 1.10).
- **p globale LC** : même cause. `estim` 17 → 18 (22 → 23) ; p_mc 0,131 → 0,136 et 0,650 → 0,653 ; « compte tenu des N tests » dans le `detail`. Valeurs prévues au § 1.10.
- **Bootstrap** : colonne `stats_boot[, "Bartels"]` et élément `Bartels` ajoutés en fin de `stats_obs`, `p_mc`, `err_mc`, `B_effectif`, `granularite_stat`, `motif_mc` et `p_min_mc` (entrée en fin d'`USP_CATALOGUE_MC`). Anciennes colonnes, `z_boot`, `p_mc_regime` et `sigma_boot` sont identiques : aucune réplication écartée en plus, aucun aléa consommé (risque 1 du § 1.11).
- **Aucun autre écart** : σ_USP, verdicts, p-values et `detail` des lignes existantes hors E. et LC sont inchangés ; `reserve2` et `reserve2_trapeze` sont entièrement identiques.

## Motifs attendus proposés pour la régénération CI (à confirmer sur le tableau de la CI, qui fait foi)

Cas `premium, reserve1, premium_ii6, premium_net, premium_interieur` ; feuilles attendues : `tests` (rang ≥ 31 : ligne nouvelle et décalage) et `bootstrap$` (`stats_obs`, `p_mc`, `err_mc`, `B_effectif`, `granularite_stat`, `motif_mc`, `p_min_mc`, `stats_boot`). Les motifs exacts suivent la syntaxe de `tests/regenerer_et_rendre_compte.R`, à fixer par la session principale après un essai à blanc.
