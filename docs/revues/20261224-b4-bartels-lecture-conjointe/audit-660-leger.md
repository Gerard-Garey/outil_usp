*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

**Conclusion : conforme.** Aucun constat bloquant ni majeur ; un mineur facultatif. Audit léger de #660 sur le diff non commité, contre HEAD 257606a. Mes essais ont tourné sur une copie dans `/tmp/claude-0/s/504854293778/scratchpad/a660/` ; en fin d'audit, les 9 fichiers de l'arbre lui étaient identiques (`cmp`). Je n'ai rien écrit dans le dépôt.

## Vérifications exécutées

| Contrôle | Résultat |
|---|---|
| Textes à la lettre | Le bloc R du par. C.1 de la spécification, évalué, est `identical()` à `DETAIL_P_FAMILLE` et à `DETAIL_P_GLOBALE` du moteur. |
| Portée dans `R/engine.R` | 484 expressions avant et après, commentaires exclus. Deux seules diffèrent : ces deux constantes. |
| Portée dans les `.rds` | Différences sur `tests[[50..54]]` pour les cinq cas lognormaux et `tests[[22..25]]` pour `reserve2` et `reserve2_trapeze`, soit exactement les lignes de lecture conjointe. Une fois l'ancien `detail` remis sur ces lignes, l'objet entier est `identical()` au bit (`num.eq = FALSE`, `single.NA = FALSE`). Aucun nombre changé. |
| `.rds` = moteur courant | `tests/test_reproductibilite.R` : 7 cas CONFORME, 0 feuille non strictement identique, écart maximal 0, code 0. |
| Longueurs et phrases, sept cas | p de famille : 353 à 387 caractères (maximum : M1 de `reserve2`). p globale : 391. Deux phrases partout. |
| Longueurs hors références | Lognormale à T = 5, 6, 12, 20, 30 et triangles 5 × 5 et 12 × 12 (B = 99) : au plus 387 pour les familles, 391 pour la globale. Le plafond de 400 tient. |
| `test_detail_deux_phrases.R` | 69 assertions sur 69. |
| `test_p_famille.R` | 28 sur 28 avec le nouveau moteur. |
| Cas négatif, ancien `engine.R` | 2 échecs : « textes a la lettre » et « references : lignes de famille ». |
| Cas négatif, T-1 seul altéré (début de phrase) | Les 2 mêmes échecs. |
| Ancien texte résiduel | Aucune occurrence dans `app.R`, `R/` et `tests/`, hors le motif du cas négatif (`test_p_famille.R:191`), ni dans aucune chaîne des sept `.rds`. |

- **Occurrences restantes de l'ancien texte** : toutes dans `docs/`, soit `docs/latex/doc_tests_usp.tex` (traité plus tard), `docs/suivi-documentation/` (II, III-M, IV), `docs/specifications/` (`fk-lecture-conjointe.md`, `fn-incertitude-bootstrap.md`), `docs/feuille-de-route.md` et des revues datées. Je les ai repérées par motif, sans les lire une à une. `docs/suivi-documentation/` et `fk-lecture-conjointe.md` sont à regarder lors du passage documentaire.
- **Sérialisation** : pour `premium_interieur`, `reserve2` et `reserve2_trapeze`, le flux binaire diffère encore après remise de l'ancien `detail`, sur un seul conteneur (`tests[[7]]` ou `tests[[10]]`). Sur `premium_interieur` et `reserve2`, valeurs et attributs y sont identiques et la sérialisation ASCII aussi. C'est donc une représentation interne de R, sans effet.

## Constat

**Mineur (facultatif)** : `tests/unitaires/test_p_famille.R:183-192`, assertion « textes a la lettre ».
- **Défaut** : T-2 est comparé en entier, T-1 seulement par fragments. La clause « puissance le plus souvent faible dans les simulations sur 8 annees » de T-1 n'y est pas contrôlée.
- **Mesure** : en la remplaçant dans T-1 par « puissance toujours elevee », cette assertion reste verte. L'altération est tout de même détectée par l'assertion « references » du même fichier (27 ok, 1 échec).
- **Correction possible** : `identical(DETAIL_P_FAMILLE, paste0(...))`, comme pour T-2.
- **Portée** : la spécification C.3 ne demandait que les fragments, le code lui est donc conforme.
- **Tri ADR 0018** : aucun critère.

## Affirmations de fond du diff

Les deux `detail` modifiés sont T-1 et T-2. Aucun champ `reference` ne change. La question sur « puissance le plus souvent faible » est déjà posée à `actuary`, je ne la rouvre pas. Je n'ai pas d'autre question.

## Non exécuté

`tests/concordance_doc_moteur.R` et la batterie unitaire complète : seuls les deux fichiers unitaires ci-dessus ont tourné. La concordance est à lancer avec le passage sur le `.tex`.

