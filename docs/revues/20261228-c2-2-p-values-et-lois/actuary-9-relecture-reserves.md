# Relecture des textes dictés R1 à R8 (`0fa96793`)

**Verdict : huit passages acceptés, une réserve mineure (ligne 14533). Aucune affirmation fausse sur la méthode, le comportement du moteur ou un chiffre.** La réserve porte sur un renvoi de preuve. Elle ne bloque pas le PDF ; le mainteneur décide s'il la corrige ou l'accepte.

Le moteur lu a bien le md5 `72cb92b5…`. J'ai lu les passages et le code avant les motifs. Une exception : une recherche dans les rapports m'a montré quelques lignes de `actuary-8` avant la fin de ma lecture.

## Passage par passage

| Ligne | Verdict | Constat |
|---|---|---|
| 12134, Mann-Kendall, rubrique 7 | **Accepté** | La loi de S est distinguée du niveau sachant π̂ constant. Cohérent avec la phrase précédente et `sec:base-residus` (plans à T = 8 seulement). |
| 8391, `sec:nature`, point (ii) | **Accepté** | Conforme à `add()`. Suites sur ratios bruts avec deux années à égalité à la médiane (T = 8, π̂ variable) : inopérant à α = 0,10 (`p_min` = 0,2), test `INFO` sans p-value à α = 0,25. |
| 13581, tête de `sec:h4` | **Accepté** | Vrai pour les deux méthodes. Le catalogue Merz-Wüthrich laisse son Z à une réplication à ex æquo, comme le dit `mw:m3runs`, rubrique 5. |
| 13587, tête de `sec:h4` | **Accepté** | Exécuté à T = 8 et T = 10 : la ligne sur z garde sa p-value Monte-Carlo, celle sur u n'en a plus. « En général » est la bonne portée. |
| 19412, `mw:m3cor`, rubrique 7 | **Accepté** | Statut de simulation, conditions et limites sont dits. Le maximum de 0,002 est retrouvé. |
| 21726, `sec:calib-mc-mw` | **Accepté** | 43 % des p-values de `CorrDev` changent, au plus 0,9 % pour toute autre statistique. Aucune p-value ne baisse. |
| 20377, `sec:lecture-conjointe` | **Accepté** | Graines 1 à 10 : 15 à 28 % des p de famille de M3 changent, d'au plus 0,038, taux de rejet inchangés. Lognormale : aucun changement sur les 32 statistiques des deux références. |
| 12102, Mann-Kendall, rubrique 5 | **Accepté** | Exécuté à T = 50, π̂ variable puis constant : mention de régime d'abord s'il y en a une, puis « aucune p exacte n'est donc attribuee ». À T = 49, π̂ constant : p-value exacte retenue. |
| 14533, suites sur ratios bruts | **Réserve mineure** | Voir ci-dessous. |

## La réserve (ligne 14533)

- **Ce qui est juste** : le comportement décrit, « un test sans p-value retenue, ou inopérant ».
- **Ce qui est inexact** : la parenthèse attribue la vérification à `tests/unitaires/test_regimes_p_exactes.R` pour les deux cas. Pour cette ligne, ce fichier ne vérifie que le test sans p-value (ligne 202). Le cas inopérant est vérifié dans `tests/unitaires/test_ex_aequo.R`, ligne 476.
- **Ce qui doit être vrai** : le renvoi au premier fichier ne porte que sur le test sans p-value, ou les deux fichiers sont cités.
- **Critère ADR 0018** : à la lettre, c'est une affirmation inexacte sur la preuve, mais sans effet sur un résultat. Je la classe mineure.

## Perfectible, sans réserve

- **19412** : la moyenne de 0,0005 dépend des 24 graines, que le document ne donne pas. Avec 24 autres graines (1 à 10, 301 à 314), j'obtiens 0,0003. La conclusion ne change pas : la baisse reste loin sous l'erreur type de 0,0067.
- **20377** : la constance des taux ne vaut que pour les graines 1 à 10, et le texte le dit. Sur 14 autres graines, le taux à 0,10 bouge d'au plus 0,001 et la hausse maximale atteint 0,044.
- **21726** : « seule `CorrDev` y est sensible » est aussitôt nuancé par « moins d'un cas sur cent ». « Seule nettement sensible » serait plus exact.
- **12134** : « l'écart du niveau à cette loi » est elliptique ; il s'agit de l'écart à la taille que donne cette loi.

## Retour

- **Statut** : `complet`.
- **Vérifié par exécution** : `m.R`, `k.R` et `k2.R`, dans `/tmp/claude-0/s/784234532199/scratchpad/act9/`. La mesure Merz-Wüthrich a duré deux minutes, au-delà de la minute demandée.
- **Vérifié par lecture** : `add()` (règle R1), `engine_p_mc()`, `.engine_minp_rangs()`, `.runs_stat_mc()`, le catalogue Merz-Wüthrich et les deux fichiers de tests.
- **Non vérifié** :
  - la moyenne de 0,0005 sur les graines d'origine (101 à 112, 201 à 212), que `docwriter` dit avoir retrouvée (0,00046) ;
  - la compilation et la concordance `--strict`, non relancées ;
  - l'entrée de `docs/suivi-documentation/III-M.md`, hors de la liste des passages.
- **Informations manquantes** : aucune.
- **Décision non résolue** : la réserve de la ligne 14533, au mainteneur.
- **Critères déclenchés** : aucun nouveau. Le niveau à T > 8 sachant π̂ constant reste non mesuré, et le document le dit.
- **Constats hors périmètre** : aucun.
- **Texte dicté par moi** : aucun.
- **Prochaine action** : soumettre la réserve au mainteneur, puis produire le PDF.
