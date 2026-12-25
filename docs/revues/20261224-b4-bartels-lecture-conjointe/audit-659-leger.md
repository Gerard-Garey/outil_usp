# Audit léger de #659 (diff non commité contre `98a645f`) : CONFORME AVEC RÉSERVES MINEURES

Aucun constat bloquant ni majeur. Deux mineurs portent sur la couverture des tests et un sur des commentaires antérieurs au diff. Je n'ai rien écrit dans le dépôt : `git status` montre les 9 mêmes fichiers modifiés, HEAD est inchangé, le md5 d'`engine.R` reste `50fd893e…`. Mes essais sont sous `/tmp/claude-0/s/114697251838/scratchpad/audit659/`.

## Constats

**Bloquants, majeurs** : aucun.

### m1 (mineur, tests) : la mention de bande M18 sur la ligne de Bartels n'est protégée par aucun des tests que j'ai lancés
- **Emplacement** : `tests/unitaires/test_detail_deux_phrases.R:506` (`length(lignes_avec(t_b, "M18")) >= 5L`, sans nommer les lignes) et `tests/unitaires/test_regimes_p_exactes.R:178` (sept lignes, sans Bartels).
- **Scénario** : δ̂ = 1 − 5e-7 et volumes de J2. Si `mention_r7(p_bartels, diag = TRUE)` devient `mention_r7(diag = TRUE)`, la ligne affiche une p exacte sans dire qu'elle ne vaut qu'à la tolérance près.
- **Mesure** :
  - Le code actuel est juste : son `detail` commence par « pi_t n'est constant qu'a la tolerance… ».
  - Avec la mutation, il commence par « Compare les rangs… », et les neuf fichiers de tests lancés restent verts : `test_detail_deux_phrases`, `test_regimes_p_exactes`, `test_inoperance`, `test_ex_aequo`, `test_merz_wuthrich`, `test_bartels`, `test_p_famille`, `test_volumes_constants`, `test_sans_repli_p_non_simulee` (584 assertions).
- **Correction** : exiger que `nom_bart514` figure dans `lignes_avec(t_b, "M18")`. La spécification A.2 énonce cette règle. Le trou existait déjà avant le diff.

### m2 (mineur, tests) : la branche « statistique non définie » de `type_diag("Bartels")` n'est pas testée
- **Emplacement** : `R/engine.R`, appel d'`add()` de la ligne de Bartels, `type = type_diag("Bartels")`.
- **Mesure** : en remplaçant cet appel par `type = "diagnostic"`, les mêmes 584 assertions restent vertes. Le résultat change pourtant sur un z tout ex aequo : « non applicable », `loi` = `NA`, devient « diagnostic » avec une loi affichée.
- **Portée** : le cas n'est pas atteint par `run_engine()` dans mes essais, car r constant est refusé à la validation. Il ne se produit que par appel direct d'`usp_tests()`.
- **Correction** : une assertion sur un bootstrap factice au motif `MOTIF_MC_OBS_NON_FINIE`.

### m3 (mineur, antérieur au diff, critère ADR 0018 : « aucun ») : deux commentaires faux sur le motif d'ex æquo
- **Emplacement** : `R/engine.R:6749-6751` et `:7437-7439`. Ils disent que le motif est joint « par `detail_diag()` ».
- **Preuve** : le commentaire de `detail_diag()` dit lui-même « Le motif ex aequo […] n'y est plus joint (#514) », et c'est l'appelant qui le joint (l. 7256 et suivantes). Le nouveau commentaire de Bartels est, lui, exact.
- **Correction facultative** : écrire « joint par l'appelant ».

**Sans suite nécessaire** : revenir à l'ancien texte de M21b (« enumeree ») n'est pas détecté non plus, car les tests lisent la constante elle-même. C'est un choix de forme déjà en place.

## Vérifications exécutées (R 4.3.3, `LC_ALL=C.UTF-8`)

**Copie du coder** : son `engine.R` a le même md5 que l'arbre. Seuls diffèrent le journal, les références et cinq tableaux. J'ai recalculé moi-même les sept cas : ses sept références sont `identical()` aux miennes.

**Résultats contre les références versionnées, au bit près**

| Cas | Feuilles changées | σ_USP (`parametre_final`) et `bootstrap` entier | Tests / OK |
|---|---|---|---|
| `premium`, `reserve1`, `premium_ii6`, `premium_net` | 15 | `identical()` | 19 / 17 → 18 / 16 |
| `premium_interieur` | 15 | `identical()` | 25 / 24 → 24 / 23 |
| `reserve2`, `reserve2_trapeze` | 0 | `identical()` | inchangé |

- La structure est identique partout. Les 15 feuilles sont celles de A.6, et les champs de la ligne sont ceux du tableau A.1 (`p_exacte`, `p_mc`, `err_mc` et `p_min` conservés).
- **Avant #48** (`4d7e0b2^`, cinq cas) :
  - p et `err_mc` de E. et de LC sont `identical()`, et même les lignes entières de B., D., E., F. et LC.
  - E. et LC valent 0,316 / 0,131 (quatre cas) et 0,423 / 0,650 (`premium_interieur`).
  - Les 31 colonnes antérieures de `stats_boot` et `parametre_final` sont `identical()`.

**Cas limites** : tous conformes à la partie A.

| Cas | Observé |
|---|---|
| T = 5 à 7, π_t variable | E. à 2 membres (DW, DWr) |
| T = 6 et 7, δ̂ = 1 | pas de ligne E., ligne globale présente à 14 membres |
| T = 9 et 12 | M21b à T = 12 seulement, après M17b |
| T = 10, volumes constants | M21b seule |
| T = 8, volumes constants | E. à 3 membres, LC à 13 |
| Bande de tolérance | M18 présente |
| Ex æquo, à δ̂ = 1 et à volumes constants | `p_exacte` et `p_min` `NA`, motif une seule fois en fin de `detail` |
| p Monte-Carlo manquante | motif en tête, type diagnostic |
| Statistique non définie | non applicable |

**Mutations du moteur** : 15 mutants, 12 détectés.
- **Détectés** :
  - type `"test"` (11 échecs), famille admettant le diagnostic, `mc_nom` retiré ;
  - `p_exacte` à `NA`, p exacte attribuée hors règle R7, `p_min` à `NA`, `p_min` attribuée malgré ex æquo ;
  - M17a au lieu de M17b, motif ex æquo retiré, raison changée, M21b retirée, libellé `loi` sans condition.
- **Survivants** : m1, m2 et le texte de M21b.

**Batteries** (copie avec références recalculées)
- `test_unitaires.R --parallele` : 4 777 assertions, 0 échec.
- `test_reproductibilite.R` : 7 cas conformes, écart maximal 0, « FIN : 0 echec(s) », code 0.
- `concordance_doc_moteur.R --strict` : code 1, 7 écarts, le nombre annoncé en A.8. Six portent sur les décomptes (l. 10327, 20250 et 22966) et un sur la rubrique 7. Le commit `docs:` minimal (M32) reste donc nécessaire avant le push sur la branche de travail.
- `calibration_mc_t8.R --essai --R 2` : code 0, INTEGRITE OK. Bartels sort « sans objet (aucune p retenue) » en T2, comme le dit le nouveau commentaire.

**Entrée `attendu`** : valide, ni trop large ni trop étroite.
- Une seule ligne, sans saut de ligne. Le découpage bash du workflow, rejoué, donne 5 jeux pour 5 cas, 2 motifs chacun.
- L'essai à blanc de `regenerer_et_rendre_compte.R` avec ces arguments, contre les références actuelles, ne refuse aucun cas : 15 feuilles désignées et 15 changées par cas.
- **L'ordre compte** : l'entrée `cas` doit être `premium,reserve1,premium_ii6,premium_net,premium_interieur`, car le jeu de `premium_interieur` diffère (`p_min_mc` au lieu de `loi`).

**Commentaires et mentions** : ceux d'`engine.R` touchés par le diff sont exacts et couvrent toutes les lignes d'A.7. Je n'ai trouvé aucune mention devenue fausse dans `app.R`, `R/display_helpers.R` ni les tests unitaires. `puissance_t8.R`, `grille_regime_t8.R` et `p_conditionnelle_regime_t8.R` relèvent des commits suivants (#662).

**Contrôles sans échec possible** : les gardes ajoutées lisent des champs existants. Les cas négatifs s'exécutent : remettre Bartels en type `"test"` rend bien 0,350 et 0,136.

## `detail` et `reference` modifiés
- Ligne de Bartels, `detail` et `loi`, et mention M21b : textes repris mot pour mot de la spécification A.2.
- `reference` : inchangée.
- **Questions pour `actuary`** : aucune nouvelle.

## Verdict
**Conforme avec réserves mineures.** m1 et m2 se corrigent par deux assertions, sans toucher au moteur ni aux références. Rien ne s'oppose à demander au mainteneur l'ordre de régénération.
