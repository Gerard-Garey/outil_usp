**Relecture en place, #694 : libellé H4 et ligne d'amplitude. Aucune reprise demandée.**

Texte lu : consolidation du 14.11.2024 (sans effet juridique propre ; ni les PDF du JOUE ni les images n'ont été rouverts, ces passages étant du texte courant). Code lu : arbre de travail non commité, `R/engine.R:6763-6765` et `:2066`.

| # | Point | Verdict |
|---|---|---|
| 1 | Ce que le libellé attribue au point iv | **conforme** |
| 2 | Exactitude des deux citations | **conforme** |
| 3 | Risque de lire la citation comme couvrant l'indépendance | **conforme** : levé par la parenthèse |
| 4 | Concordance avec H1 à H3 | **conforme** |
| 5 | Concordance avec l'écran et le rapport | **conforme** |
| 6 | Ligne « Amplitude du volume » | **conforme** : aucune exigence prêtée au règlement |

**1. Attribution.** Annexe XVII, B(2)(g)(iv) et C(2)(e)(iv), texte identique : « l'estimation de la vraisemblance maximum est adéquate ». « validite du MV » en est une paraphrase, sans guillemets, donc non présentée comme une citation. Ni i à iv de B(2)(g), ni i à iv de C(2)(e) n'énoncent l'indépendance : « (lecture de l'outil) » est exact.

**2. Citations.** Les hypothèses sont bien au point (g) du paragraphe 2 en section B, et au point (e) du paragraphe 2 en section C. Le point iv est le quatrième dans les deux cas. La consolidation du 30.1.2027 porte le même texte au même endroit : le libellé vaut pour les deux dates de référence.

**3. Ambiguïté.** La réserve suit immédiatement « independance », et la citation suit « validite du MV ». La lecture naturelle rattache donc chaque parenthèse au terme qui la précède. L'ancien libellé permettait l'autre lecture ; celui-ci règle G-4, y compris dans l'export CSV, où le champ sort seul.
- Limite, sans reprise : les lignes portant `fam_h4` lues dans `usp_tests()` comprennent des tests d'autocorrélation et de suites, qui relèvent de la part « lecture de l'outil ». Le document l'explique déjà (`doc_tests_usp.tex:13696-13712`).

**4. H1 à H3.** Même forme « lettre. Hn - intitulé (annexe XVII …(i à iii)) », relevée dans `premium.rds` et `reserve1.rds` de l'arbre de travail. H4 seule porte une réserve dans le champ. C'est justifié : l'indépendance est un objet absent du texte, alors que la linéarité, la variance et la lognormalité y sont nommées (i, ii, iii).

**5. Écran et rapport.** Exécuté : `groupe_de()` sur les deux nouveaux libellés rend toujours « annexe XVII, B(2)(g)(iv) » et « annexe XVII, C(2)(e)(iv) ».
- Titre inchangé, « H4 — Indépendance et validité du maximum de vraisemblance », avec le sous-titre « … (lecture de l'outil, non du texte) ». Le fond est le même que dans le nouveau libellé.
- `app.R` et le rapport passent par `groupe_de()`. Je n'y ai trouvé aucune mention concurrente de H4. L'application n'a pas été lancée.

**6. Amplitude.** « une amplitude elevee peut signaler une rupture de perimetre » ne cite aucun article et n'emploie aucun terme d'obligation. Je n'ai lu ni seuil d'amplitude ni critère de rupture de périmètre dans l'article 219(1), B(2)(c) à (g) ou C(2) ; la phrase ne prétend pas le contraire. « peut signaler » est plus juste que « signale », et s'accorde avec l'avertissement « rupture de perimetre possible » (`R/engine.R:13329`).

**Constats hors périmètre** (critère ADR 0018 : aucun)
- L'ancien libellé subsiste dans des tableaux datés de `docs/tableaux/`. Ce sont des pièces historiques : ne pas les modifier.
- Les titres du `.tex` (l. 3888 et 13671) gardent « indépendance et validité du maximum de vraisemblance ». Le document précise (l. 13696) que ce titre est une lecture, non une citation : pas de correction nécessaire.

**Retour** : statut `complet` ; aucun écart, aucune interprétation à trancher, aucune issue proposée. Batteries de tests non lancées. Je n'ai rien écrit dans le dépôt.
