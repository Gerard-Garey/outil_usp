# Reprise du lot B (#764, #771) : **conforme**

Aucun constat nouveau. Les deux patchs peuvent aller au visa, une fois les constantes `AVANT` recalées et le tableau refait.

## Intégrité
- Clone neuf à `588a9a28`. Les trois patchs attendus du lot B ont les bons md5 : `1-764.patch` `62aab411…`, `2-771.patch` `c33d07b8…`, diff `d8ace073…`.
- Lot A, sans valeur attendue dans ton message : `bcfd32b2…`, `72c26078…`, `de6457db…`. Le moteur vaut ensuite `7de1b82b34770ee2c8bc5d91e3c87927`.
- `R/engine.R` : `cbd59529e7d67799b9bcbafb09c8a317` après #764, `3a07c6041b1b2d42bb4a5df9c7d5c098` après #771. Conformes.

## Constat 1 (cause fausse) : résolu
- Le tableau et le commentaire du moteur distinguent maintenant les deux causes. Sans `bit64`, la marge est presque nulle. Avec lui, elle est bien lue, mais la constante estimée perd ses décimales. C'est ce que j'avais mesuré.
- Le tableau refait donne 0,5255 sans `bit64` et 0,4574 avec, sur `donnees_ln.csv`.

## Constat 2 (`theta_equiv`) : résolu
- La garde est posée dans `engine_valider_donnees()` et dans `test_tost_intercept()`. Elle agit avec et sans `bit64` simulé.
- `theta_equiv` en `integer64` valant 1, 0 ou 5 est refusé au motif du domaine. Il reste ignoré quand `delta_equiv` est fournie, comme avant.
- La phrase fausse « comme il le faisait déjà pour les autres » a disparu.
- Le paragraphe 3 du tableau montre les deux cas : p 0,5255 et 0,6395 avant, refusés après.
- Les deux mutants de `coder` sur ces gardes font chacun échouer un test (sorties lues, non relancées).

## Report de #764 sur le lot A : sans effet
- Les lignes ajoutées et retirées par le patch sont **identiques** à celles de l'ancien.
- Mes 31 feuilles adverses donnent les mêmes issues et les mêmes débuts de motif (150 caractères) qu'à l'audit précédent, avec l'état final comparé au lot A seul.
- Les lignes de résultat du tableau #764 de `coder` (`essai-764.md`) sont identiques à celles de mon relevé précédent. Je n'ai pas relancé ce script.

## Nouveau contrôle de cause : valable
- `p_cause()` recalcule la p d'avant à partir de la constante et de l'erreur type d'un calcul ordinaire. Il n'emploie pas le résultat `integer64` contrôlé : il n'est donc pas circulaire.
- Les 6 cas sont tenus à 1e-12. Le cas négatif utile (marge lue avec `bit64`, déclarée presque nulle) est bien détecté.
- **Limite** : il prouve la cause sous la simulation de `bit64`, pas avec le vrai paquet. Les p 0,1323 et 0,1363 déjà relevées dans `audit-3-version-calculs.md` concordent.

## Exécuté (un processus R à la fois)
- `tableau_parametres_entier64.R --coeurs 1` : `CONTROLES OK`, 7 blocs tenus, 14 cas négatifs détectés, 12 motifs couverts, 16 cas ordinaires identiques au bit.
- `test_series_ts` et `test_garde_ecrasement` : 436 assertions sur 436. Le nouveau script est inscrit dans la liste des scripts gardés.

## Reste à faire par la session
- Recaler `AVANT` et `MD5_AVANT` dans les **deux** scripts : ils pointent encore sur `588a9a28`, d'avant le lot A. Refaire ensuite les tableaux à viser.
- Lancer la batterie unitaire complète, la reproductibilité et la concordance, non lancées ici sur consigne. `test_controles_entree` et `test_controles_entree_partie_2` n'ont pas été relancés sur l'état reporté.
- Restent ouvertes ma question à `actuary` sur la formule matricielle débordante, et la relecture du motif dicté de #764.

Aucune écriture dans `/home/user/outil_usp`. Relevé : `/tmp/claude-0/s/692414190370/scratchpad/audB/mes/t771v2.md`.
