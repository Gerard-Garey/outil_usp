# Validation du diff du `.tex`, `c6f28156..23a04b31` (#718, seconde extension ; R-1 ; retouches m-2 à m-4)

> *Rédigé par l'agent actuary (IA), 30/12/2026.* Consultation neuve : je ne suis l'auteur ni de R-1, ni de la règle, ni du motif. Tête `23a04b31`, `R/engine.R` md5 `77ad0b9f…`, R 4.3.3, `LC_ALL=C.UTF-8`. Exécutions dans un clone ; dépôt intact (`git status` vide).

## Verdict : validé avec une seule réserve, C-1

| Objet | Verdict |
|---|---|
| `d3691eb6`, règle de la colonne en plus | **Validé.** Règle, contrepartie et limites exactes au regard du code |
| `23a04b31`, texte dicté R-1, lu en place | **Validé tel quel** |
| `23a04b31`, retouches m-2, m-3, m-4 et m-2 d'`audit-7` | **Validé** |
| `docs/suivi-documentation/I.md` et `IV.md` | **Validé** |
| « Contrat de forme du classeur », l. 5837-5838 | **Affirmation fausse, à corriger (C-1)** |

## C-1 : « refuse toute autre forme » est faux

**Pourquoi.** La phrase est absolue. Or une balise `<sheet>` sans relation n'est ni admise ni refusée : elle est passée (`if (!length(l)) next`, `R/engine.R` l. 11235). La feuille suivante est alors lue et σ_USP est faux. Le document se contredit donc entre la l. 5838 et la l. 5975. Un lecteur qui s'arrête au paragraphe général conclut à une garantie que le code ne donne pas.

**Portée exacte.** Le même saut se produit quand la relation existe mais que son `Type` ne finit pas par `/worksheet`. Mesuré avec `/Worksheet`, `/feuille` et un `Type` vide : à chaque fois « Ancien » est lue et σ_USP = 0,4756915273. L'incise couvre les deux cas.

**Texte avant** (l. 5838) :

```latex
et refuse toute autre forme, sans valeur devinée. Ce contrat vise les formes que l'outil ne lit
```

**Texte après** :

```latex
et refuse toute autre forme, sans valeur devinée, hors des limites écrites dans les règles
ci-dessous~: ainsi, une balise \code{<sheet>} qu'aucune relation ne désigne comme feuille de calcul
est passée sans refus (règle «~Désignation de la feuille lue~»). Ce contrat vise les formes que l'outil ne lit
```

Essayé dans le clone : compilation sans erreur ni renvoi indéfini, `concordance_doc_moteur.R --strict` à 0 écart. **Ce texte est dicté par moi : une autre consultation doit le relire en place (règle 9).**

## Règle de la colonne en plus

- **Règle** : les quatre conditions, l'indifférence à la position et la place après la règle des années sont celles de `.motif_colonne_en_plus()` et d'`engine_lire_triangle()`. Le seuil de cinq lignes a été lu dans le code, non essayé.
- **Contrepartie** : exacte. Avec « N, N+1… », une seule valeur projetée dans la deuxième colonne suffit au refus. « ultime » n'est refusée que si elle est complétée. La colonne une fois renommée, σ_USP est le même, avec l'avertissement annoncé.
- **Limites** : ce sont les trois causes du tableau visé (titre avec chiffre, colonne incomplète, aucun titre avec chiffre). La limite « années qui ne se suivent pas ou décroissantes » est bien restreinte au cas où aucun autre en-tête n'a de chiffre.
- **Renvois** (index, `sec:controles`, tableau des contrôles, traçabilité) : justes. L'exception à « signalées sans refus » est bien limitée à la lecture d'un fichier.

## R-1 et retouches, en place

- **R-1** : chaque phrase est vraie. Le passage suit logiquement le cas non refusé qui le précède, et la suite (« La feuille retenue doit ensuite être visible ») s'enchaîne. « Aucun classeur mesuré, hors ceux qui ont été forgés » : 77 classeurs `.xlsx` de `tests/` et `docs/` examinés, aucun n'a cette forme.
- **Ordre des contrôles** (m-2 d'`audit-7`) : exact. Un classeur dont la feuille est masquée et dont `Target` est préfixé rend le motif de `Target`.
- **« à la lecture »** (m-2) : exact, le calcul ajoute « cumul decroissant ».
- **« décroissantes »** (m-3) : exact.
- **« et non au démarrage »** (m-4) : exact ; seul l'import lit `feuille_lue` (`app.R` l. 1736).

## Chiffres remesurés

Triangles : segment II-1, B = 99, graine 20260831, date de référence 31/12/2026. Classeurs : mêmes réglages, méthode primes.

| Cas | Mesuré | Document |
|---|---|---|
| Trapèze de contrôle | 0,04757970671 | 0,0476 |
| Trapèze et « Total », règle neutralisée en mémoire | 0,041706641 | 0,0417 |
| Six premières années du triangle volatil | 0,254672357 | 0,2547 |
| Les mêmes et « Total », règle neutralisée en mémoire | 0,06346500792 | 0,0635 |
| « Total 2024 » ; « Total » avec case vide (lignes 3, 4 ou 8) ; en-têtes a à f et « Total » | 0,041706641 dans tous les cas | 0,0417 |
| « Ultime » sur les deux premières lignes, sans avertissement de lecture | 0,04735517485 | 0,0474 |
| `annee1` consécutives ; non consécutives ; décroissantes | 0,05890347502 ; 0,05888075869 ; 0,05926622797 | 0,0589 pour la première |
| Triangle carré transposé | 0,07428244853 | 0,0743 |
| Classeur juste ; première balise `<sheet>` sans relation | 0,1114524114 ; 0,4756915273 | 0,1115 ; 0,4757 |

## Lignes mineures, sans correction demandée

- R-1 ne cite que la relation absente ; le `Type` inattendu produit le même effet. C-1 le couvre en termes généraux.
- R-1 ne dit pas que, dans un classeur à une seule feuille, l'issue est une erreur ordinaire. Le suivi le dit.

## Retour

- **Statut** : `complet`.
- **Résultat** : validé, sous réserve de C-1.
- **Vérifié** : mesures ci-dessus ; lecture du code cité ; md5 de `d028dd34` égal à celui de la tête ; concordance stricte. Scripts `m.R`, `mk.py` (de `docwriter`, chemins adaptés), `n.R`, `n.py` et `o.R` (les miens) dans `/tmp/claude-0/s/743482382977/scratchpad/actu-doc/s/`.
- **Hypothèse** : la forme sans relation ou à `Type` inattendu ne vient que d'un fichier forgé ou abîmé à la main. Les 77 classeurs examinés n'ont qu'une feuille chacun, donc ils ne renseignent pas sur les classeurs à plusieurs feuilles.
- **Non vérifié** : classeurs écrits par Excel ; rendu visuel du PDF ; batteries de tests et références (non relancées) ; affirmations du `.tex` hors du diff ; mes essais de colonne en plus en classeur (faits en CSV seulement, le tableau visé couvre le classeur).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune pour le mainteneur. Aucun résultat ne change.
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : `Type` de relation inattendu, feuille passée sans refus. Critère E1 (σ_USP faux possible), gravité mineure, même nature que H-1 et même code (`.xlsx_fichier_feuille()`). À écarter comme H-1, par la règle E-29/12, et à consigner sur la même ligne de la PR.
- **Prochaine action recommandée** : `docwriter` pose C-1 seule ; une autre consultation la relit en place ; puis compilation du PDF de fin de branche.
