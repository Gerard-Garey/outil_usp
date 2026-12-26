> *Rapport de `regulatory` (IA), 26/12/2026, versé tel quel.*

*Rédigé par l'agent regulatory (IA). Contrôle de conformité du `.tex` (relance de la règle 10, circuit 2), 26/12/2026, `3485132..232aed3`. Lecture seule. Il complète mon rapport sur le code et les documents hors `.tex`.*

# Conclusion

**Conforme avec réserves.** Les formules, valeurs, références et σ_USP du `.tex` sont justes. Les critères 14 à 17, m-45 et m-46 sont remplis.

**Quatre passages sont à reprendre avant le PDF** :
- **T-1** est une affirmation devenue fausse sur le code, à corriger en priorité.
- **T-2 et T-3** disent un peu plus que le texte.
- **T-4** est un renvoi imprécis.

Aucun ne touche un nombre, un verdict ou le moteur.

# 1. Verdicts

| Objet | Verdict | Preuve |
|---|---|---|
| Critère 14 | **conforme** | « Lecture retenue par l'outil » en tête d'alinéa ; seconde phrase du 149(5) citée avec l'art. 110 de la directive ; lecture contraire « écartée par l'outil ; le texte ne la dément pas » |
| Critère 15 (m-40) | **conforme**, renvoi à préciser (T-4) | écarts de 0,00437 et 0,00133, renvoi au tableau et au test ; les six σ_USP arrondis sont ceux que j'ai exécutés sur `3485132` |
| Critère 16 (m-41 à m-43) | **conforme** | libellé identique à la constante du moteur ; objet = activité de l'entreprise dans le segment ; « frais médicaux » toujours suivi de la réassurance proportionnelle |
| Critère 17 | **conforme** | remplace, pour le segment, l'écart-type de l'acte, « sous réserve de l'accord de l'autorité de contrôle (article 104, paragraphe 7) » |
| m-45 | **soldé** | le renvoi à σ′ est levé ; la nouvelle incise est à adoucir (T-2) |
| m-46 | **soldé** | « interface de programmation seule » ; exact, l'application passe par `selectInput("segment")` |
| Formulations proscrites, tout le `.tex` | **aucune** | motifs cherchés sur le texte entier. « dont les données sont fournies » n'apparaît que pour être écarté ; « hors du domaine » ne vise plus la péréquation |
| 149(2), bornes | **conforme** | « au plus l'annexe, au moins le tiers » ; non appliquées à σ_USP |
| Barème, facteur NP, couverture qualifiante | **conforme** | G(2), 148(3), 148(4) |
| Exigences de données | **conforme** | « celles de l'outil, non du règlement » ; plancher de cinq années exact |
| Tableaux des contrôles, encadré « Portée », dérogations, `$metadata`, index | **conforme** | concordent avec le code relu |
| `I.md` | **conforme** pour les parties lues | anciens textes gardés comme historique, motif proscrit signalé comme tel |

# 2. Réponses à docwriter

**1. Les trois raisons : accord, sans changement.**
- La deuxième est exacte. L'art. 149, § 3 et 4, fait employer l'écart-type de l'acte « en lieu et place » de celui du segment, « aux fins du calcul » de l'art. 148, § 1. L'art. 218, § 1, c), i), ii) et iv), range les écarts-types visés à l'art. 148 parmi les paramètres remplaçables.
- L'enchaînement reste une déduction, et le document le dit juste après.

**2. Résumé de l'art. 149, § 2, b) et c) : à préciser (T-3).** Il dit un peu trop sur deux points :
- Les montants cités définissent une **estimation**, l'un des termes d'où sort l'écart-type, avec l'annexe XIV et son tiers. L'écart-type ne « repose » donc pas toujours sur eux.
- La mention des effets du système porte sur les sinistres et les provisions, **pas sur la prime acquise** du point b). Le lecteur doit le savoir, car la troisième exigence porte sur les volumes.

**3. « Il ne dit rien des paramètres propres à l'entreprise » : accord.** J'ai rechargé l'acte (SHA-256 `f77b7b5d…3488`, identique au relevé antérieur) et relu ses cinq considérants et ses deux articles : aucune mention.

# 3. Textes de remplacement

**T-1. Texte « 2026/269 », risque de réserve (l. 2776-2777 et 2787). Critère E4.** Le document dit que, sans couverture qualifiante, σ(res,s) est la valeur de l'annexe « sous toutes les lectures ». Pour une activité entièrement soumise, le moteur emploie 5 % (acte), non 5,7 %. C'est le pendant, au `.tex`, de R-1.
- *l. 2776-2777*, remplacer « `$\sigma_{(\text{res},s)}$ est donc la valeur de l'annexe sous toutes les lectures.` » par :

> `$\sigma_{(\text{res},s)}$ est donc la valeur de l'annexe sous toutes les lectures de ce paragraphe~4 (activité entièrement soumise à un système de péréquation~: écart-type de l'acte d'exécution, paragraphe «~Activités soumises à un système de péréquation~», ci-dessous).`

- *l. 2787*, remplacer « `déclarée absente, $\sigma_{(\text{res},s)}$ est celui de l'annexe.` » par :

> `déclarée absente, $\sigma_{(\text{res},s)}$ est celui de l'annexe, ou, pour une activité déclarée entièrement soumise à un système de péréquation, celui de l'acte d'exécution.`

**T-2. Alinéa « Texte » de l'art. 149 (m-45). Critère : aucun, mineur.** « et non cette moyenne » est rangé sous *Texte*, or le § 5 ne parle pas de la moyenne. L'exclure revient à trancher. La deuxième raison pourrait d'ailleurs s'étendre à σ′, qui prend aussi la place de l'écart-type du segment. La formule vient de mon propre constat m-45, trop affirmatif.
- *Remplacer* « `les écarts-types des activités soumises, et non cette moyenne, peuvent être remplacés par des paramètres propres à l'entreprise` » par :

> `les écarts-types des activités soumises (le paragraphe~5 ne mentionne pas cette moyenne) peuvent être remplacés par des paramètres propres à l'entreprise`

- `I.md` cite l'ancienne formule pour m-45 : à aligner.

**T-3. Motif des exigences de données. Critère : aucun, mineur.**
- *Remplacer* « `demande que l'écart-type de l'acte repose sur des montants de sinistres et de provisions qui comprennent les effets du système, alors que l'annexe~XVII n'en dit rien pour les données.` » par :

> `définit l'estimation qui sert à déterminer l'écart-type de l'acte, dans les bornes de ce paragraphe, à partir de montants de sinistres et de provisions qui comprennent les effets du système (il ne le précise pas pour la prime acquise)~; l'annexe~XVII ne dit rien de ces effets pour les données.`

**T-4. Renvoi au test. Critère : aucun, mineur.** « le test unitaire cité ci-dessous » est ambigu : trois fichiers y sont cités.
- *Remplacer* « `par le test unitaire cité ci-dessous` » par « `par \code{test\_perequation.R}` ».

Tous ces points relèvent du périmètre de #670 et de #672 : aucune issue proposée. Une relecture du seul diff de ces passages suffira.

# 4. Limites

- **Non fait** : compilation, rendu du PDF et concordance stricte.
- **Hors de ma question** : les passages de #671 (objet antérieur ou altéré), lus sans contrôle de fond.
- **Statut** : `complet` sur le périmètre demandé.

Fichiers : `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`, `/home/user/outil_usp/docs/suivi-documentation/I.md`.
