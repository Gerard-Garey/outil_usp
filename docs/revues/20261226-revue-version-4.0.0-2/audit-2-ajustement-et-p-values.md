*Rédigé par l'agent `audit` (IA), seconde revue de version 4.0.0, étape 7, consultation 2 (`R/engine.R`, § 2 à 4 : ajustement, statistiques, p-values, bootstrap), le 26/12/2026.*

# Audit du code : ajustement, statistiques, p-values, bootstrap

Tête auditée : `bc2c0a61` ; `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1` ; R 4.3.3, conteneur Linux. Dépôt en lecture seule (`git status` vide en fin de travail). Scripts de mesure : `/tmp/claude-0/s/343136038069/scratchpad/etape7/2/`.

**Résultat.** Deux défauts majeurs, tous deux dans la p-value Monte-Carlo de statistiques discrètes, tous deux capables de produire un verdict trop sévère. Aucun ne touche σ_USP ni les sept références. Le reste du lot est conforme : ajustement, formules, lois exactes, bootstrap, régime conditionnel. Conclusion pour le lot : **non conforme** tant que N2-1 et N2-2 ne sont pas tranchés.

## 1. Couverture

### 1.1 Lu en entier

- `R/engine.R`, l. 2060-6660 (§ 2, 3, 4 et début du § 5), et l. 285-316, 355-520 (constantes, ex aequo, crédibilité).
- Tests du lot : `test_modele_lognormal`, `test_volumes_constants`, `test_constante_ponderee`, `test_statistiques`, `test_regressions_qr`, `test_ordonnee_wls`, `test_lois_exactes`, `test_ex_aequo`, `test_mk_spearman`, `test_dw_limite_rho`, `test_regimes_p_exactes`, `test_p_mc_regime`, `test_p_mc_regime_partie_2`, `outils_p_mc_regime`, `test_plancher_mc`, `test_origine_non_identifiable`, `test_outdec`, `test_chemins_chauds_445`.
- `R/charger_moteur.R`.

### 1.2 Lu en partie

- `R/engine.R` : l. 7440-7830 (lignes H2 et H3 d'`usp_tests()`), 15430-15530 (corrélation entre années de développement), 17240-17330 (catalogue Merz-Wüthrich), pour suivre les appelants.
- `docs/latex/doc_tests_usp.tex` : l. 4236-4592 (spécification, ex aequo), 6715-6830, 7985-8012, 8515-8560, 9855-9885 ; rubriques Statistique, Loi et P-value des fiches de 11237 à 15236 ; fiche des suites en entier.
- `tests/outils_tests.R` (cas de référence, contre-implémentations `contre_*`), `tests/unitaires/outils_unitaires.R` (l. 1-170).

### 1.3 Non lu

- Rubriques Cadre, Hypothèses, Usage et Pertinence des fiches (sauf suites) ; section `sec:calibration-mc`.
- `usp_profil()` et `usp_jackknife()` : lus, non éprouvés (lot 3).
- `tests/unitaires/generer_valeurs_externes.R` : en-tête et début seulement ; non exécuté.

### 1.4 Décisions

Aucune décision D-n n'est attribuée à ce lot.

### 1.5 Vérifications exécutées

| Contrôle | Résultat |
|---|---|
| Les 17 fichiers de test du lot, sur une copie | 777 assertions, 0 échec |
| Mêmes fichiers, comparaisons vides signalées (`identical(NULL, NULL)`, `all(logical(0))`, `proche` sur vide ou tout `NA`) | aucune comparaison vide qui certifie à tort |
| `usp_ajuster()` contre un profilage dense, 150 jeux, T = 5 à 15 | aucun optimum manqué ; 3 jeux à γ̂ = 3, refusés comme prévu |
| `usp_ajuster_rapide()` contre `usp_ajuster()`, mêmes jeux | écart d'objectif au plus 2e-12 |
| `usp_ajuster_contraint()` contre une grille de γ, 3 000 ajustements | aucun écart au-dessus de 1e-6 |
| Chaîne ajustement, bootstrap (B = 60), tests : 216 jeux tirés, T = 5 à 13, volumes constants, quasi constants, à deux valeurs, ex aequo, δ̂ aux deux bords et intérieur | aucune erreur, aucun avertissement, aucun `NaN`, aucune p hors de [0 ; 1], aucune p exacte à π̂ variable (Pitman à part, qui n'en dépend pas) |
| `run_engine()` sur 8 jeux limites | 7 calculs, 1 refus attendu (pertes quasi proportionnelles) |
| Durbin-Watson exact, 70 000 séries, T = 4 à 20 | niveau conforme ; 1 `NA` sur 7 000 à T = 4 |
| Loi de Bartels contre énumération brute, T = 2 à 9 | identique |
| Puissance enveloppe de H2 contre simulation directe (400 000 tirages) | écart au plus 0,002 |
| Anscombe-Glynn réécrit ; valeurs critiques de Rosner contre le document (T = 8) | identiques |

## 2. Constats de version

### N2-1 — Des simulations égales à la valeur observée ne sont pas comptées, à cause du dernier bit de l'arrondi

- **Nature** : défaut, **majeur**. **Importance** : haute (verdict changé au seuil par défaut).
- **Même cause que N5-1** (consultation 5), trouvée séparément : un seul constat pour la séance. Éléments nouveaux ici : verdict changé à α = 0,10, extension aux autres statistiques, correction essayée.
- **Emplacement** : `engine_p_mc()`, `R/engine.R:5190-5195` (`s >= obs`, `s <= obs`) ; `.engine_minp_rangs()`, l. 6039-6044 (p de famille et p globale).
- **Constat.** La p-value compte les simulations « au moins aussi extrêmes » que l'observé, égalité comprise. Pour une statistique discrète, deux valeurs théoriquement égales peuvent différer de 1e-16 selon le chemin de calcul. La comparaison exacte en perd alors une partie. La p est trop petite, donc trop sévère.
- **Preuve : verdict.** `run_engine()` sur le coin 7 × 7 du triangle de contrôle, B = 999, α = 0,10, graine 12 (`e11_run.R`). Ligne « Correlation entre annees de developpement adjacentes », statistique 6,4/9 :

| | p | Verdict |
|---|---|---|
| Moteur | 0,042 | `ECHEC` |
| Égalités comptées | 0,050 | `ALERTE` |

  Cinq simulations valent l'observé ; le moteur en voit une. Sur 50 graines (`e10_seed.R`), la p est trop basse 43 fois, et le verdict change pour 3 (12, 18 et 20). À la graine par défaut : 0,046 au lieu de 0,048, même verdict.
- **Preuve : étendue** (`e3b.R`, `e3c.R`, `e14_smirnov.R`).

| Statistique | Type de ligne | Écart maximal de p |
|---|---|---|
| Corrélation entre années de développement, 6 × 6 | test | 0,066 |
| La même, 7 × 7 | test | 0,060 |
| La même, 8 × 8 et 8 × 6 | test | 0,014 et 0,018 |
| Kruskal-Wallis, 5 × 5 | test | 0,017 |
| Homogénéité de f_j, exposant de variance | test | 0,001 |
| Smirnov, T = 9, 11 | diagnostic | 0,085, 0,070 |

  Smirnov à T = 11, exemple : p Monte-Carlo 0,529 affichée à côté d'une p exacte de 0,591 ; 0,588 avec les égalités. T = 15 porte aussi des valeurs doubles ; T = 8, 10, 12 à 14 et 16, non.
  Sans défaut, de T = 8 à 12 : suites (z et ratios), Mann-Kendall, les deux Spearman, Cox-Stuart, Bartels.
- **Un test fige le défaut** : `tests/unitaires/test_plancher_mc.R:89-93` exige p = 0,001 quand 20 simulations valent l'observé à 1e-15 près ; la p juste est 0,021. Le test des chemins chauds ne couvre Smirnov qu'à T = 6, 8, 10 et 12.
- **Ce que cela change.** Un verdict de la réserve n° 2 peut être plus sévère que ne le dit la formule du document (l. 6730). Le résultat peut aussi varier d'une plateforme à l'autre. σ_USP n'est pas touché.
- **Solutions.**
  1. Compter les égalités à la tolérance déjà présente (`TOL_DISPERSION_MC`, 1e-12) dans `engine_p_mc()`, et aplatir chaque colonne dans `.engine_minp_rangs()`. Essayé sur une copie : deux lignes de code. Graine 12 : p = 0,050. Les p-values et les p de famille des **sept références sont inchangées**. `test_p_famille` et `test_statistiques` passent ; seule l'assertion citée ci-dessus tombe, à réécrire.
  2. Rendre la statistique entière dans `mw_stat_correlation_dev()` (avis de N5-1). Ne traite ni Kruskal-Wallis ni Smirnov.
  3. Garder le code et écrire la limite au document.
- **Avis** : solution 1. Elle traite toutes les statistiques d'un coup, et le code commun l'emploie déjà pour les extrémités du support. Cas de test : graine 12 et Smirnov à T = 11. Visa d'`actuary`, et du mainteneur puisqu'un verdict peut changer.

### N2-2 — Test des suites sur ratios bruts : deux années au même ratio médian doublent le taux de fausse alerte

- **Nature** : défaut, **majeur**. **Importance** : normale (cas rare).
- **Emplacement** : entrée `Runsr` d'`USP_CATALOGUE_MC`, `R/engine.R:4944-4947` ; `test_runs()`, l. 3327-3343. Régime δ̂ intérieur ou nul, où la ligne porte un verdict.
- **Constat.** Quand deux années ont le même ratio S/P, au milieu du classement, le test les écarte : il reste 3 années de chaque côté de la médiane, au lieu de 4. Les simulations, sans égalité, en gardent toujours 4. Le moteur compare donc un écart réduit calculé sur 6 années à une loi simulée sur 8. Les deux n'ont pas les mêmes valeurs possibles.
- **Contradiction interne.** Pour Cox-Stuart, le moteur refuse la p Monte-Carlo dans cette même situation (l. 4923-4929), et le document dit pourquoi : « une p-value de Monte-Carlo ne serait celle d'aucun test » (fiche `fiche:cox-stuart`). La fiche des suites ne dit rien de ce cas.
- **Preuve : verdict** (`e22_runsr.R`). Volumes 50, 80, 120, 200, 300, 150, 90, 60 ; ratios 0,52, 0,80, **0,70**, 0,66, 0,83, 0,62, **0,70**, 0,93 ; paramètres par défaut. δ̂ = 0,167 ; p retenue **0,066**, `ALERTE`. À ces effectifs (3 et 3), la p exacte sous arrangements équiprobables est **0,20**, et c'est la plus petite possible : sous cette loi, aucun rejet n'est possible à α = 0,10.
- **Preuve : niveau** (`e23_niveau.R`, 40 000 tirages sous le modèle ajusté au jeu à δ̂ intérieur, égalité imposée aux rangs 4 et 5).

| Seuil | Rejets avec l'égalité | Rejets sans égalité |
|---|---|---|
| 0,10 | **0,199** | 0,056 |
| 0,29 | **0,601** | non mesuré |

  Mann-Kendall et Spearman ratio / volume, même protocole à 0,10 : 0,101 et 0,108. Le défaut est propre aux suites.
- **Ce que cela change.** Une alerte sans fondement sur la ligne, reprise par la p de famille de H4 et la p globale. σ_USP n'est pas touché. À π̂ constant, rien : la p exacte tient compte des effectifs et la ligne est un diagnostic.
- **Solutions.**
  1. Traiter ce cas comme Cox-Stuart : statistique Monte-Carlo non définie, avec son motif, quand l'égalité change les effectifs. La ligne perd son verdict. Aucune référence n'a d'ex aequo.
  2. Reproduire l'égalité dans chaque simulation. La ligne garde un verdict, pour un code plus lourd.
  3. Garder le code et écrire la réserve au document et dans le commentaire de la ligne.
- **Avis** : solution 1, par cohérence avec Cox-Stuart. Spécification d'`actuary` avant tout code. Même correction pour `Runs` sur z, où une égalité à π̂ variable est improbable.

## 3. Défauts mineurs

- **m-1** Aucun test ne contrôle les valeurs d'Anscombe-Glynn (T ≥ 20) ni les valeurs critiques de Rosner. Une copie où les deux formules sont faussées passe six fichiers de test (485 assertions). Les références ne le verraient pas : elles sont à T = 8, et le nombre de valeurs aberrantes y reste 0. Les formules sont justes (§ 1.5). À T ≥ 20 et π̂ constant, la p d'Anscombe-Glynn est retenue sans p Monte-Carlo : une erreur y toucherait un verdict.
- **m-2** `R/engine.R:4648-4657`, commentaire périmé : somme(z²) − T = −5,4e-06 et décompte 493 / 460 / 46. Mesuré : −5,1e-08 et 490 / 463 / 46, valeurs que portent déjà le document et le commentaire des l. 8050-8051.
- **m-3** `R/engine.R:2414` : l'argument `verbose` d'`usp_ajuster()` n'est lu nulle part.
- **m-4** `R/engine.R:3045` : le commentaire de `stat_ks()` dit « version Lilliefors (1967) ». La fonction compare z à N(0,1) à paramètres connus ; la version de Lilliefors est `stat_lilliefors()`.
- **m-5** `dw_p_exacte()` rend une p « exacte » égale à 0 sur des séries très corrélées, dès T = 15 (`e12_dw.R`) : la quadrature n'est pas assez fine sous 1e-10 environ. Aucun verdict n'en dépend.

**Examiné, sans défaut** : des réplications dont γ* atteint la borne 3 sont gardées dans le bootstrap. Vu seulement sur des jeux à σ̂ supérieur à 1 ; le document le dit (l. 14243-14252).

## 4. Questions

### 4.1 Reprises, avec réponse

- **Énumération brute de Bartels à étendre** (première revue, `actuary-5`) : faite de T = 2 à 9, identique à la loi du moteur. À porter dans `test_bartels.R` si on le souhaite.
- **Autres statistiques discrètes du lot 2** (demande de N5-1) : réponse au tableau de N2-1. Seul Smirnov est touché dans la branche lognormale, pour les tailles testées.

### 4.2 Pour `actuary`

- N2-2 : la statistique doit-elle être déclarée non définie, ou l'égalité reproduite dans les simulations ? Et si la ligne reste un test, quelle p minimale lire ?
- N2-1 : visa du changement de p-values.

### 4.3 Non traité

- `actuary-4`, cas M3 (p d'Alpha à `NA`) : répondu par la consultation 5.
- `actuary-3` (mesure d'ordre des volumes hors du conteneur d'origine) : relève du lot 7.

## 5. Retour

- N2-1 et N5-1 sont un seul défaut ; je propose de garder l'importance la plus forte, le verdict changeant au seuil par défaut.
- Les deux corrections touchent `R/engine.R` sans changer une référence. Elles peuvent aller dans la même branche, un commit chacune.
- Limites : mesures sur une seule plateforme. Pour N2-1, les statistiques lognormales autres que Smirnov n'ont pas été balayées au-delà de T = 12. Le niveau de N2-2 est mesuré sur un seul jeu de volumes.
