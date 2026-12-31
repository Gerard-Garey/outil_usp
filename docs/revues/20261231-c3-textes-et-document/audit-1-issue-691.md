# Audit léger, #691 : `tests/unitaires/test_merz_wuthrich_trapeze.R`

**Verdict : conforme.** Aucun constat bloquant ni majeur. Un mineur facultatif, une question pour `actuary`.

- Objet : diff non commité, md5 du fichier `e29a64c128778048f01e1e82a85e4646`.
- `R/engine.R` inchangé (`628769146d46e15757a2a46365c1a0d4`).

## Vérifications exécutées

Scripts : `/tmp/claude-0/s/234318470667/scratchpad/audit691/m.R` et `/tmp/claude-0/s/234318470667/scratchpad/audit691/r.R`. Ils reprennent `tz_reduction()` et `lignes()` du fichier de test. Les mutations sont faites en mémoire.

| Contrôle | Résultat |
|---|---|
| Fichier complet (`LC_ALL=C.UTF-8`) | 171 assertions, 171 ok, 104,8 s |
| Même fonction pour le cas positif et le témoin | oui : `tz_reduction()`, puis `lignes()` |
| Comparaison non vide | oui : `garde` impose 13 statistiques, 99 réplications, des valeurs finies et Alpha > 0. `length(rc$ok) == 7` et `length(x) == 8` excluent un `all()` vide. `lignes()` vérifie 25 lignes et la présence des sept champs. |
| `garde` et `seam` des deux côtés | oui : par `tous(rc)` pour le cas positif ; pour le témoin, la liste exacte des échecs ne les contient pas |
| Alpha au bit | oui : `identical()` porte sur tout `stats_obs` et tout `stats_boot`, en plus de la tolérance 1e-11 |
| Témoin 8 × 7 contre 8 × 6 | échecs : `observe_12`, `repliques_12`, `Alpha_repliques`, `p_mc` ; lignes : `p_mc`, `p_retenue`, `verdict`. Ce sont ceux que le test exige. |
| MSEP et `sigma_boot` hors de la propriété | MSEP 39798,03 contre 19915,39 ; `sigma_boot` : 99 valeurs de chaque côté, 0 commune |
| σ_USP hors de la propriété (`run_engine()`, B = 99) | 0,04977646 contre 0,04670612 : le commentaire dit vrai |

**Mutations du moteur en mémoire.** Chacune fait échouer la première assertion #691 :

| Mutation | Ce qui échoue |
|---|---|
| Colonne J−1 du trapèze simulée avec la règle de minimum (`.mw_simulation_sigma_direct` rend `FALSE`) | `repliques_12`, `p_mc` ; lignes `p_mc`, `p_retenue` |
| σ² de la colonne J−1 du trapèze × 1,0001 à la simulation | `repliques_12` |
| Vivier du trapèze décalé de 1e-6 | `repliques_12`, `Alpha_repliques` |
| Résidus de la colonne J−1 du trapèze exclus | `observe_12`, `repliques_12`, `Alpha_repliques`, `p_mc` ; lignes `p_mc`, `p_retenue`, `verdict` |
| Alpha du trapèze × (1 + 1e-13) | les `identical()` seuls ; la tolérance 1e-11 ne le voit pas. Les deux `identical()` ajoutés sont donc utiles. |

La première mutation confirme la phrase « L'égalité demande la colonne J-1 du trapèze simulée avec l'estimateur direct ».

## Condition nouvelle sur les triangles retirés : confirmée

**Lecture du code.**
- `.mw_simuler_triangle_etat()` rend `complet = FALSE` au premier cumul invalide, sans tirer les colonnes suivantes.
- Une cellule antérieure invalide est commune aux deux triangles : ils sont retirés ensemble et les flux restent alignés.
- Si seule la dernière cellule du carré est invalide, le carré retire son triangle, alors que le trapèze accepte le sien et en fait une réplication. Les réplications sont alors décalées.

**Mesure.**
- Le contre-exemple de `retirage3.R` se reproduit : 99 réplications sur 99 diffèrent, et 11 p_mc sur 13.
- Rejeu de la boucle : 42 des 99 réplications du trapèze correspondent à une dernière cellule invalide dans le carré. Les 57 autres sont `identical()` aux 57 premières réplications du carré. Le décalage explique donc tout l'écart.
- Contre-épreuve : un 8 × 8 où les retirages sont présents des deux côtés, sans rejet sur la seule dernière cellule, garde l'égalité complète.

**Le commentaire l'énonce exactement.** « Sur sa seule dernière cellule, que le trapèze ne tire pas » est juste. Le test exige plus que nécessaire (aucun retirage du tout), et le commentaire le dit (« l'assertion exige ici aucun retirage »).

## Constat

- **Mineur** (critère ADR 0018 : aucun). Emplacement : bloc #691 du test, phrase « rendent la même batterie de tests à tirages alignés », et résumé d'en-tête.
  - Sur les 25 lignes, deux lignes M6 diffèrent par `estim` et `detail`, champs que l'assertion ne compare pas : « Extrapolation de sigma pour la dernière année de développement » et « Part de la réserve portée par la dernière année d'accident ».
  - Mesure : comparaison de tous les champs de `mw_tests()` dans `m.R`.
  - Rien de faux : le libellé de l'assertion nomme ses sept champs, et ces deux lignes sont descriptives.
  - Correction facultative : ajouter « (hors `estim` et `detail` de deux lignes M6) ».

## Question pour `actuary`

Elle est à porter avant le texte de `docwriter` et l'annotation de l'ADR 0005.

- AR-2 (`/home/user/outil_usp/docs/revues/20261226-revue-version-4.0.0-2/actuary-4-relecture-reserve1-trapeze-bandes-sources.md`, l. 133 et suivantes) écrit que la propriété « vaut pour tout trapèze qui a une colonne de moins que le carré » et que, sans alignement, « l'égalité est en loi ». Il en déduit que K2b est acquis « par construction ».
- Ces énoncés omettent la condition ci-dessus. Le carré conditionne aussi sur la positivité de sa dernière cellule, qui dépend de C(0, J−1). Quand ce retrait a une probabilité non nulle, les deux lois de référence ne sont donc plus les mêmes, même sans alignement. C'est une lecture du code ; je n'ai mesuré l'écart qu'à tirages alignés.
- Faut-il écrire la propriété sous réserve « qu'aucun triangle simulé du carré ne soit retiré sur sa seule dernière cellule » dans le `.tex` et l'ADR 0005 ? Cette réserve peut-elle être tenue pour négligeable sur les triangles qui ont servi à K2b ? Je ne l'ai pas mesuré.

## Hors contrôle

- `tests/test_reproductibilite.R` et `tests/concordance_doc_moteur.R` n'ont pas été relancés : ni le moteur, ni les références, ni le `.tex` ne sont touchés.
- Aucun `detail` ni `reference` du registre des tests n'est modifié.
- Je n'ai rien écrit dans le dépôt : `git status` ne montre que le fichier de test de `coder`.
