# Audit léger de #665 : diff non commité de tests/unitaires/test_merz_wuthrich_trapeze.R

**Conclusion : conforme avec réserves** (trois mineurs, aucun bloquant ni majeur). Fichier audité : md5 `9354f3a1f6c211da1205228a5d85b5d0`, inchangé entre le début et la fin de l'audit.

Scripts : `/tmp/claude-0/s/703221029068/scratchpad/audit-665/essai.R` (sortie `essai.txt`) et `/tmp/claude-0/s/703221029068/scratchpad/audit-665/e2.R`.

## Constats (tous mineurs)

**m1. La cinquième assertion (lignes de `mw_tests()`) n'a ni cas négatif dans le fichier, ni garde sur les noms de champs.** Ligne 794, avec `champ()`.
- Scénario : si un champ est renommé dans le moteur, `[[` rend `NULL` partout et la comparaison réussit à vide. Seul `p_retenue` est gardé, par `is.finite()`.
- Mesure : avec le champ inexistant `p_mcc`, `identical()` vaut TRUE. Aujourd'hui l'assertion n'est pas vide : les 7 champs existent sur les 25 lignes des deux côtés, et 17 `p_mc` sont finies.
- Cas négatif que j'ai exécuté (8 x 6 non dégénéré) : `p_mc`, `p_retenue` et `verdict` diffèrent. La comparaison peut donc échouer.
- Gravité : mineur, parce que l'assertion est opérante et que la propriété a ses quatre cas négatifs. Mais le texte prévu pour le `.tex` (spécification, § 1.4) dit les verdicts identiques et cite ce fichier ; la règle Q-79-5 lue strictement demanderait le cas négatif dans le test. Je recommande de le faire avant le commit.
- Correction : exiger `all(nm %in% names(l))` sur chaque ligne, et ajouter dans le négatif « non dégénérée » que les `p_mc` et verdicts de `mw_tests()` diffèrent.

**m2. Le libellé « aucune egalite » est inexact.** Ligne 805.
- Mesure (8 x 6 non dégénéré) : à l'observé, MinP4, HomogF, Courbure et ExpVar sont identiques ; les p de Calendrier et de DW aussi. Ce sont les cinq comparaisons de blocs qui échouent toutes. Dans les réplications, les douze colonnes diffèrent.
- Correction : « les cinq comparaisons echouent ».

**m3. Le commentaire sur les deux derniers cas négatifs est incomplet pour l'ensemble figé.** Il dit que ces cas « demandent la degenerescence a la tolerance ».
- Mesure sur le triangle exactement dégénéré, ensemble figé vidé : la comparaison échoue quand même, mais par la seule valeur Origine, devenue NA. Les onze autres statistiques restent égales, à l'observé et dans les réplications.
- Le choix du triangle à la tolérance est donc le bon ; seule la raison donnée est partielle.
- Correction facultative : ajouter « (l'ensemble fige n'y echouerait que par Origine, non definie) ».

## Les deux points signalés par le codeur

**1. Six statistiques sur douze à l'observé, cas « ensemble figé » : pas d'autre correction du test.**
- Confirmé : BP, DW, Runs, PenteIntra et KruskalAcc diffèrent en valeur finie ; Origine est NA contre 15,6651. Calendrier, CorrDev, MinP4, HomogF, Courbure et ExpVar sont identiques.
- Le libellé du test (« bloc des 12 statistiques different ») et l'exigence sur BP (2,43101 contre 3,23749) suffisent : l'échec ne tient pas au NA.
- Dans les réplications, les douze colonnes diffèrent en valeurs finies : 99 sur 99 pour dix d'entre elles, 94 pour Calendrier, 45 pour Origine (54 NA).
- Textes : seul le libellé du prototype (§ 1.3, « 12 statistiques differentes ») est trop fort. Les textes prévus pour le `.tex` et l'ADR 0005 ne reprennent pas cette affirmation : rien à y corriger.

**2. 3,75e-13 contre 2,6e-13 : aucune contradiction, aucune correction.** Ce sont deux triangles différents.
- La spécification mesure des facteurs égaux au f chapeau observé. Je retrouve ses valeurs : 1,252e-13 (8 x 6) et 2,602e-13 (8 x 5).
- Le test emploie des facteurs 1,1 : 3,750e-13. Son commentaire (« 3,8e-13 au plus sur les triangles ci-dessous ») est exact à B = 99.

## Points demandés

| Point | Résultat mesuré |
|---|---|
| Assertions | 165 sur 165 pour le fichier, dont les 9 de #665 |
| Négatif « non dégénérée » | échec des 5 comparaisons, sans NA ; garde et seam vrais |
| Négatif « simulation » | seules les réplications d'Alpha diffèrent (écart max. 0,213) ; aucun NA ; 13 p_mc identiques, comme l'annonce la spécification |
| Négatif « ensemble figé » | voir plus haut ; le NA d'Origine est réel, mais n'est pas la seule cause |
| Négatif « vivier » | aucun NA ; observé inchangé ; les 12 colonnes répliquées diffèrent (87 à 99 lignes sur 99). Le vivier du trapèze réduit n'est pas touché par la substitution : la différence vient bien de la colonne J-1 |
| Erreur avalée | exclue : `.evaluer()` compte en échec toute erreur, tout NA et toute valeur autre que TRUE |
| Alignement | sans le `sample()` ajouté : observé identique, réplications et p_mc différentes. Il ne fait que consommer un tirage ; les mutations du moteur appliquées aux deux bootstraps restent détectées |
| Restauration | toutes les liaisons du moteur sont identiques avant et après : le bloc entier, erreur dans la fonction substituée, erreur dans l'expression, nom absent, substitutions imbriquées |
| Contrôle `seam` | peut échouer : sans `on.exit()`, il vaut FALSE |
| Reste du fichier | n'en dépend pas : moteur et `.Random.seed` de l'appelant intacts, aucun usage de `tz_avec` ni de `tz_reduction` hors du bloc |
| Durée | bloc : 18,4 s ; fichier : 63,8 s. `durees_unitaires.tsv` n'est pas à retoucher à la main |

**Tolérances d'Alpha : fondées.**

| Triangle | Observé | Réplications, B = 99 | B = 999 | Tolérance |
|---|---|---|---|---|
| 8 x 6 exact | 2,2e-16 | 2,2e-16 | 2,2e-16 | 1e-11 |
| 8 x 5, facteurs 1,1 | 2,2e-16 | 3,75e-13 | 1,4e-12 | 1e-11 |
| 8 x 6 à la tolérance | 7,9e-12 | 5,0e-11 | 8,7e-11 | 1e-8 |
| 8 x 6 avec retirage | 0 | 2,2e-16 | 2,2e-16 | 1e-11 |

- Marge à B = 99 : environ 27 pour 1e-11, environ 200 pour 1e-8.
- Un défaut réel est très au-dessus : colonne J-1 tirée avec la règle de minimum, écart max. 0,213 et min. 1,2e-4 ; poids d'Alpha remplacés par une moyenne simple, 0,091.
- Limite, sans défaut : le test garde une égalité entre deux trapèzes, pas la formule d'Alpha. Une pondération n_j - 1 au seul numérateur n'est pas détectée (écart 2,2e-16), parce que le facteur est conservé.

**Commentaires** : exacts, hors m2 et m3. Le facteur 22/25 (n_j = 7, 6, 5, 4, 3) et le facteur 18/22 (7, 6, 5, 4) sont justes ; estimateur direct nul pour le triangle exact et 7,9e-21 à la tolérance ; retirage effectif sur le quatrième triangle.

## Autres points de contrôle

- Architecture : aucun fichier de `R/` ni de `tests/reference/` dans le diff de l'arbre ; fichier de test en ASCII ; `git diff --check` propre.
- Reproductibilité : même graine explicite, tirages dans `engine_sous_graine()`, aucune source d'aléa nouvelle.
- `detail` ou `reference` du registre des tests : aucun touché.
- Non exécutés, le moteur n'étant pas modifié : `tests/test_reproductibilite.R`, `tests/concordance_doc_moteur.R` et les autres fichiers unitaires. Mesures faites sur cette seule machine Linux.
- Questions pour `actuary` : aucune. Constats hors périmètre : aucun.
