**Verdict : ACCEPTÉ tel quel.** Aucune réserve bloquante ni majeure : le texte d'`actuary` peut être codé mot pour mot (`/home/user/outil_usp/app.R`, l. 1438-1441).

Le passage visé, B(1) et C(1), est identique dans les consolidations du 14.11.2024 et du 30.1.2027 (texte extrait et comparé ; aucune formule-image n'est en cause). Je n'ai retrouvé dans le JO L 12 du 17.1.2015 (p. 272-274, extraction de texte) que des lignes de B(1)(a) et le début de C(1)(a), concordants. Je n'ai pas relu le JO en image.

## Matrice

| Élément de l'aide | Texte (annexe XVII) | `doc_tests_usp.tex` | Verdict |
|---|---|---|---|
| Primes, x_t = primes acquises de l'année d'accident t | B(1)(b) et dernier alinéa de B(1) (données séparées par année d'accident) | l. 4200 | conforme |
| Primes, y_t : « pour les seuls sinistres survenus dans cette annee, paiements de l'annee + meilleure estimation […] a la fin de cette meme annee, non reestimee depuis » | B(1)(a) : « après la première année de développement suivant l'année d'accident de ces sinistres (pertes agrégées) » | l. 4307-4338 et 6764-6768 | **interprétation**, déjà retenue par l'outil et signalée comme telle dans l'aide ; identique au document |
| Réserve n° 1, x_t | C(1)(b) : provision pour sinistres à payer « au début de l'exercice » | l. 4201 et 4263 | conforme |
| Réserve n° 1, y_t : « pour ces memes sinistres seulement (aucun sinistre survenu pendant l'exercice) » | C(1)(a) : « les sinistres qui étaient à payer en début d'exercice », dit pour la provision de clôture et pour les paiements | l. 4202-4204, 4259-4264 et 6771-6774 | conforme |

- **La correction d'`actuary` sur ma proposition G-1 est fondée.** Mon « paiements de l'annee » n'était pas restreint aux sinistres de l'année, alors que B(1)(a) écrit « de ces sinistres ».
- **Données brutes et nettes de réassurance.** Le texte des primes reste vrai dans les deux cas. Il dit quels sinistres et quelle date de mesure, sans rien affirmer sur la réassurance. B(2)(c) (brut) et B(2)(d) (net) ajustent ou non les mêmes montants, sans changer ce périmètre.
- **Portée de « lecture retenue par l'outil ».** La mention est dans la parenthèse des primes et ne porte que sur B(1)(a). C'est juste : C(1)(a) ne demande pas d'interprétation.

## Troisième critère de #686 : autres textes

| Texte | Constat |
|---|---|
| `README.md` (l. 19-20, 88, 128, 169-170) | « vecteurs `xt`, `yt` » et noms de colonnes, sans définition : rien à corriger |
| `docs/exigences.md` (l. 124-125) | « xt, yt » sans définition : rien à corriger |
| Rapport figé (`R/display_helpers.R`, l. 484 et 3846-3849) | étiquettes « x_t », « y_t », « y_t / x_t », sans définition : rien à corriger |
| Fichier d'échange LN | en-têtes t, xt, yt : rien à corriger |
| Messages du moteur (`R/engine.R`, l. 1337-1347, 2708 et 2727) | renvoient à (1)(a) et à B(2)(c) ou (d), sans contredire l'aide : rien à corriger |
| En-tête de `run_engine()` (`R/engine.R`, l. 19713-19719) | déjà conforme à C(1)(a) et (b) ; « montant de liquidation », relevé en G-1, n'y est plus |

L'aide de `app.R` était donc le seul texte fautif parmi ceux-ci. Une fois le texte codé, le critère est rempli.

## Mineurs, sans changement demandé (ADR 0018 : aucun critère)

- L'aide ne rappelle pas les autres exigences sur les données : dépenses de gestion (B(2)(f), C(2)(d)), sinistres catastrophiques (B(2)(e)), réserve n° 1 ajustée de la réassurance (C(2)(c)). Le document les porte (l. 6758-6775). L'aide ne prétend pas être exhaustive ; ce silence n'est pas une inexactitude.

Aucune issue à proposer.
