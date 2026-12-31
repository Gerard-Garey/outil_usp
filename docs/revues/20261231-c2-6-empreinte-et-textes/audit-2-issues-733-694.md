**Audit léger de #733 (index) et #694 (arbre contre index), tête 4db46137**

- **#733 : conforme.**
- **#694 : conforme.**
- Aucun constat bloquant ni majeur, aucun mineur à corriger.

Je n'ai rien écrit dans le dépôt. À la fin de mes essais, `git status` est inchangé et `R/engine.R` a le md5 `e2b23f07…`. J'ai travaillé sur trois copies (HEAD, index, arbre) dans `/tmp/claude-0/s/524208687384/scratchpad/audit-textes/`.

## Vérifications exécutées

| Point | Mesure | Résultat |
|---|---|---|
| Références, feuille à feuille avec types et attributs (mon script `cmp.R`, sans l'outil de patch) | index contre HEAD | `reserve2` et `reserve2_trapeze` : 1 champ chacun (`tests[[16]]$detail`) ; les cinq cas lognormaux : 0 |
| idem | arbre contre HEAD | `premium`, `premium_ii6`, `premium_net`, `reserve1` : 12 chacun ; `premium_interieur` : 10 (sans les deux `loi`) ; `reserve2` et `reserve2_trapeze` : 1 |
| Nature des 60 champs changés | idem | tous de type `character` ; aucun nombre, attribut ni élément de structure changé ; indices conformes au tableau d'`actuary` |
| `test_reproductibilite.R` sur l'arbre | 3 min | 7 cas conformes, 0 écart, 0 feuille non strictement identique |
| `concordance_doc_moteur.R --strict` sur l'arbre | code 0 | 0 écart |
| Fidélité aux § 1 à 5 | lecture du diff | textes, conditions et formats identiques au texte dicté ; `loi_ind` inchangée ; `loi_ind_r` posée sur `DWr` et `Grubbsr` seulement ; commentaires devenus faux repris |
| Cellule nommée | `rstudent(lm(y ~ 0 + x, weights = 1/x))`, 19 triangles simulés (8×8, 8×6, 8×5, 6×6, 10×10, 16×16, et 8×8 avec la colonne j = 2 dégénérée) | cellule et N_t exacts 19 fois sur 19 ; parenthèse présente si et seulement si une colonne n_j = 3 existe |
| Branches omises | tests neufs : 8×5, colonne n_j = 3 dégénérée, `tri_nb300` | conformes |
| Longueur | `test_detail_deux_phrases.R` 70/70 ; 16×16 mesuré | texte propre de 372 caractères sur les références, un de plus en 16×16 (373). Les 550 caractères bruts de mes essais comprennent le motif d'indisponibilité Monte-Carlo posé par `add()` à B = 19 |
| Format du seuil | 9 valeurs, dont 9,97 → « 10 », 9,94 → « 9.9 », 0,35 → « 0.35 » | conforme, sans discontinuité à 10 |
| D'Agostino à T ≥ 8 | vecteurs constants (0 ; 1,3 ; 0,1), n de 8 à 40 | jamais finie, donc le nouveau motif est atteint ; finie avec un seul point extrême (Z = 3,57) |
| Tests neufs de #733 sur l'ancien moteur (HEAD) | 2 fichiers | 4 échecs, exactement les assertions neuves ou modifiées |
| Tests neufs de #694 sur l'ancien moteur (index) | 3 fichiers | 4 échecs, exactement les assertions neuves ou modifiées ; l'ancien moteur imprimait bien « >= 0 % » pour un seuil de 0,414 % |
| Tests sur l'arbre courant | 10 fichiers (détail ci-dessous) | 1 088 assertions, 0 échec |
| Index seul (état du commit #733) | `test_statistiques`, `test_calibration` | 208 assertions, 0 échec |

- **Les 10 fichiers lancés sur l'arbre** : `test_calibration`, `test_constante_ponderee`, `test_regimes_p_exactes`, `test_statistiques`, `test_detail_deux_phrases`, `test_affichage_regime_t8`, `test_textes_inconditionnels`, `test_merz_wuthrich_suite`, `test_jonction_detail`, `test_rapport_html`.
- **Consommateurs des anciens textes** : plus aucune occurrence active dans `R/`, `app.R`, `tests/`, le `README` ou le `.tex`.
  - `GROUPES` lit les deux premiers caractères de la famille. `groupe_de()` et `citation_de()` rendent « H4 » et « annexe XVII, C(2)(e)(iv) » malgré la nouvelle parenthèse.
  - `cle_ligne_test()` contient la famille, mais je n'ai trouvé dans `app.R` aucune trace de persistance (`readRDS`, `bookmark`, `localStorage`). Aucune sélection enregistrée n'est donc perdue.
  - Les exports CSV et xlsx suivent le champ ; je l'ai constaté par lecture, sans exporter de fichier.
  - Les tableaux datés de `docs/tableaux/` gardent l'ancien libellé, ce qui est normal pour des pièces d'époque.

**Non lancé** : la batterie complète (consigne), dont `test_application*.R`, qui restent à la charge de la CI et de la revue finale. `test_merz_wuthrich_suite.R` a tourné sur l'arbre, pas sur l'index seul ; #694 ne modifie aucun code Merz-Wüthrich.

## Mineurs
Aucun.

## Hors périmètre, déjà signalé
`R/engine.R:8482`, ligne « Test des suites sur ratios bruts » : à π̂ constant sans p exacte, elle garde le motif « ratios heteroscedastiques ». C'est le constat (a) du § 6 d'`actuary`. Je l'ai seulement lu dans le code, sans l'exécuter. Critère E5, portée faible, aucune référence touchée ; au mainteneur de décider.

## Champs `detail` et `loi` porteurs d'une affirmation de fond (relecture déjà en cours)
Questions, non constats.

**Pour `actuary`**
1. `loi` de `DWr` et `Grubbsr` : « pi_t constant : r_t i.i.d., mais lognormaux et non normaux » s'affiche aussi dans la bande de tolérance, où π̂ n'est constant qu'approximativement. « i.i.d. » y convient-il sans réserve ?
2. `detail` de « Cellule aberrante ».
3. `detail` de D'Agostino à T ≥ 8.
4. Seuil de la constante : deux chiffres significatifs sous 10 %.
5. `detail` de l'amplitude des volumes : « peut signaler ».

**Pour `regulatory`** : le libellé « independance (lecture de l'outil) » rattaché au point iv.

## Documentation pour C3 (rappel, non vérifié)
Selon `actuary` :
- `.tex`, l. 11533 et 23072 : « arrondi à l'unité » ;
- fiche `mw:m4gr` ;
- critère de #733 : le graphique d'influence peut désigner une autre cellule.

**Conclusion : #733 conforme ; #694 conforme.**
