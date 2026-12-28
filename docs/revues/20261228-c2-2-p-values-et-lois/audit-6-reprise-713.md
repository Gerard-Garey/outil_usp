# Relecture bornée de la reprise de #713

**Conforme avec une réserve : une phrase de l'encadré est inexacte (m-3), à corriger avant le visa**, puisque le tableau visé entre tel quel. Moteur inchangé (`15794301…`), `tableau-713.md` indexé au md5 `b9874ade…`.

## Constat m-3 (mineur) : « à partir de T = 9, l'ECHEC perdu pouvait être fondé »

- **Emplacement** : `tableau-713.md`, « À savoir avant le visa », 3e puce, et sa source dans `section_713()` de `tests/tableau_p_values_et_lois.R`.
- **Défaut** : un ECHEC demande p < 0,05. Or, à T = 9 et 10, la plus petite p possible vaut 0,057. Selon le raisonnement même de l'encadré, seule une ALERTE pouvait y être fondée ; un ECHEC ne peut l'être qu'à partir de T = 11.
- **Mesure** : `runs_p_min()`, deux années à la médiane (`pm.R`).

| T | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---|---|---|---|---|---|
| plus petite p | 0,200 | 0,057 | 0,057 | 0,016 | 0,016 | 0,004 |

- **Texte proposé** : « **À partir de T = 9, le verdict perdu pouvait être fondé** : une ALERTE à T = 9 et 10 (plus petite p possible 0,057), un ECHEC à partir de T = 11 (0,016). »
- **Suite** : relancer le tableau après correction. Aucune ligne de résultat ne doit changer.

## Points vérifiés

| Point | Résultat |
|---|---|
| **M-1** | soldé : ECHEC → INFO à T = 12 (δ̂ = 0,845) et ALERTE → INFO sur z et sur ratios bruts à T = 8 sont dans le tableau, avec leurs p de famille et globale |
| **m-1** | soldé : phrase fausse retirée, jeu réel passé par `run_engine()` |
| **Mesures attribuées à `actuary`** | conformes à son avis, § 1 et 2 : 0,016 à égalité reproduite, 0,083 avec la p exacte |
| **Mesure attribuée à `audit`** | conforme : δ̂ = 0,603, p de 0,002 |
| **Autres phrases de l'encadré** | vraies |
| **Quatre nouveaux cas négatifs** | réels : résultats du moteur altérés, motifs rendus égaux aux attendus ; le nouveau contrôle de δ̂ a le sien |
| **`test_ex_aequo.R`** | moteur actuel : 59 assertions, 0 échec ; ancien moteur : 17 échecs, dont l'assertion R1 (T = 12) et celle des deux années identiques |
| **Anciennes lignes de résultat** | aucune changée ni retirée par rapport à l'essai audité, seulement des ajouts |
| **Tableau rejoué** | `CONTROLES OK`, identique hors commande et durée |

**m-2 (#714)** : laissé par la session, sans objection. C'est un commentaire sans effet sur les résultats.

