# Relecture des corrections de #732 : **pas encore prêt pour le visa**

**Le code est conforme : M1 et M2 sont corrigés, aucune reprise du moteur n'est nécessaire.** Il reste un majeur dans le tableau : il omet une catégorie de résultat, un σ_USP rendu qui prend une autre valeur.

Moteur relu : commit `6cb4a9af`, md5 `9163fff5…`, comparé à `5bdf406c`.

## Majeur : `xt` en `integer64` et `yt` en double, un σ_USP remplacé par un autre
- **Emplacement** : `docs/tableaux/20261231-issue732-series-ts.md`, introduction et section 1, écrits par `tests/tableau_series_ts.R`. Les cas `i64` et `i64_T5` ne couvrent que deux séries `integer64`.
- **Scénario** : `xt` a été lue en `integer64`, `yt` porte des décimales. L'ancien σ_USP était faux : à l'échelle 1 et à l'échelle 100, il égale celui obtenu avec `yt` sans décimales. Le nouveau est exact.
- **Mesure** : vrai paquet `bit64`, primes, segment II-1, B = 99, `yt` = valeurs du jeu × échelle + 0,37.

| Échelle des montants | Avant | Après | Mêmes valeurs en doubles |
|---|---|---|---|
| × 1 | **0,1106439252** | **0,1112067739** | 0,1112067739 |
| × 10 | 0,1115451503 | 0,1115376579 | 0,1115376579 |
| × 100 | 0,1114524112 | 0,1114526477 | 0,1114526477 |
| × 1e8 | 0,1114524114 | 0,1114524112 | 0,1114524112 |

- **Ampleur** : 0,5 % de σ_USP sur de petits montants, négligeable en euros. Le sens inverse (`yt` en `integer64`, `xt` décimale) ne change pas.
- **Pourquoi c'est majeur** : tout changement de σ_USP va au visa. Or le tableau n'annonce que des refus, des σ_USP nouveaux et des verdicts changés « à σ_USP égal ». La phrase « Aucun autre σ_USP du tableau ne change » est exacte à la lettre, mais laisse croire que la liste est complète.
- **Correction** :
  - ajouter ce cas avec sa propre attente (« σ_USP corrigé »), son contrôle contre les doubles et son cas négatif ;
  - ajouter une phrase à l'introduction ;
  - limiter aux « deux séries `integer64` » la phrase de la section 3 : « L'ancien moteur rendait le σ_USP des mêmes valeurs en doubles » ;
  - ajouter au test unitaire un cas où `yt` a des décimales ;
  - corriger le bilan des résultats dans le message de commit, puis régénérer le tableau.
- **Qui tranche** : le mainteneur, par son visa. ADR 0018 : E1, défaut ancien corrigé par ce commit.

## Vérifié avec les vrais paquets

**M1, `integer64`**
- `bit64` chargé, objet `identical()` à celui des doubles :
  - séries : deux séries ou une seule, matrice 8 × 1, T = 5, ordre inverse ;
  - triangle : matrice, `data.frame`, une seule colonne `integer64`.
- Tibble : σ_USP égal à celui du triangle en doubles.
- Au-delà de 2^53 : 2^53 + 1 est lu 2^53. Sur des séries de cet ordre, σ_USP reste 0,1114524114 avant et après.
- `NA_integer64_` : refus « Valeurs manquantes » pour une série, « Cellule observee manquante » pour un triangle.
- `bit64` non chargé (objets relus d'un `.rds`) : refus au bon motif, sans erreur R, pour les séries et tous les triangles, `data.frame` avec une colonne de texte compris.

**M2, `zoo` et `xts`** : décalées ou non, avec T, en ordre inverse, `zooreg` compris, toutes sont refusées avec un motif. Les triangles `zoo` et `xts` gardent leur σ_USP.

**`tsp` non fini** : quatre formes essayées (`NA`, `NaN`, infini, fréquence `NA`). L'objet est identique à celui des vecteurs, sans erreur R.

**Autres entrées** : ma cinquantaine de cas a été rejouée. Seuls `integer64`, `zoo`, `xts` et le texte du motif de fréquence changent depuis ma première passe. Le majeur ci-dessus est le seul type de changement de σ_USP que j'aie trouvé absent du tableau.

**`tests/outils_classes_simulees.R`**
- Les objets `integer64`, `zoo` et `xts` simulés sont `identical()` aux vrais.
- Avec le vrai `bit64` chargé, `avec_methodes()` refuse par une erreur, et la vraie méthode reste en place.
- Le retrait des méthodes est posé par `on.exit()`, et le test a un cas négatif qui le vérifie.

**Tableau**
- Les effectifs des natures sont justes : 53 cas, dont 14 refus nouveaux, 7 σ_USP nouveaux et 1 + 2 cas à verdicts changés.
- Les constantes 14 et 12 sont **remesurées et exactes**. Le tableau dit bien qu'elles ont été relevées à la main. Les p conjointes étaient bien absentes avant.
- La phrase sur l'ordre inverse est exacte : mêmes verdicts, σ_USP égal, 10 p-values retenues différentes sur l'essai en vecteurs.
- Je n'ai pas relancé le script du tableau.

**Dépôt** : arbre de travail inchangé. Batterie complète et `test_series_ts.R` non relancés, puisque votre batterie tourne.

## Mineurs, sans correction exigée
- Le triangle `integer64` en matrice (erreur R avant, σ_USP après) n'est pas au tableau ; seul le `data.frame` y est.
- `test_series_ts.R` et le script du tableau s'arrêteraient dans une session où `bit64`, `zoo` ou `xts` est déjà chargé : arrêt explicite, sans résultat faux.
- Dans `R/engine.R`, le commentaire « Forme des series » d'`engine_valider_donnees()` a une ligne trop longue.

## Suite
1. Faire la correction du tableau, du test et du message.
2. Me renvoyer ce seul diff, ou vérifier que la nouvelle ligne redonne 0,1106439252 → 0,1112067739 (échelle × 1, `yt` + 0,37).
3. Faire relire par `actuary` les deux motifs écrits par le réalisateur (`zoo`/`xts` et `integer64`) et l'introduction du tableau, si ce n'est pas déjà fait.

Avec cela et une batterie complète verte, je n'ai plus d'objection au visa.

Scripts : `/tmp/claude-0/s/524208687384/scratchpad/audit-732/d.R`, `/tmp/claude-0/s/524208687384/scratchpad/audit-732/e.R` et `/tmp/claude-0/s/524208687384/scratchpad/audit-732/apres2.txt`.
