# Avis d'`actuary` sur H-2 : colonne en plus dans un trapèze (réserve n° 2)

> *Rédigé par l'agent actuary (IA), 29/12/2026.* Moteur lu et exécuté : clone `revue-actu2`, `R/engine.R` md5 `9856af1a…`, laissé intact. Règle proposée essayée dans une copie à part. Tous les σ_USP : segment II-1, B = 99, graine 20260831, date de référence 31/12/2026. Sauf mention contraire, les chiffres sont mesurés par moi.

| Question | Réponse |
|---|---|
| 1. Gravité | **Majeur, confirmé** |
| 2. Règle | Refuser une colonne **au titre vide ou sans chiffre** (d'autres titres en portant un) et **remplie sur toutes les lignes**, s'il y a au moins deux colonnes ainsi remplies |
| 3. Règles de #718 | Compatibles : nouvelle règle placée après elles, aucun de leurs résultats ne change |
| 5. Voie | **Corriger dans cette branche**, avec tableau et visa |

## 1. Gravité et vraisemblance

| Fichier | σ_USP juste | σ_USP rendu |
|---|---|---|
| Trapèze du dépôt 8 × 6 + « Total » | 0,0476 | **0,0417** |
| Trapèze 8 × 7 + « Total » | 0,0467 | **0,0418** |
| Trapèze 8 × 6 tiré du triangle volatil + « Total » | 0,2547 | **0,0635** |
| Trapèze du dépôt, « Primes » juste après `i` | 0,0476 | **0,0665** |
| Trapèze du dépôt, « Provisions » au milieu | 0,0476 | **0,0838** |

- **L'effet dépasse ce que dit l'audit** : sur des données volatiles, « Total » divise σ_USP par quatre, dans le sens favorable à l'entreprise.
- **L'avertissement est trompeur** : il dit que les cellules citées « ne sont ni lues par le calcul », alors que les deux premières valeurs de la colonne le sont.
- **Vraisemblance** (jugement, non mesuré) : réelle. Une colonne de total, de primes ou de charge ultime à côté d'un triangle est une présentation courante. Il faut aussi un trapèze, c'est-à-dire plus d'années d'accident que de développement. Un triangle carré est déjà refusé, par un motif qui n'en dit pas la cause.
- **Ligne « Total » en bas** : déjà refusée dans les trois cas essayés (avec `i`, sans `i`, carré). Rien à faire.

## 2. Règle recommandée

**Refuser si une colonne, hors colonne `i`, remplit les quatre conditions :**
1. son titre est vide ou ne contient aucun chiffre (même définition que pour la colonne d'années) ;
2. au moins un autre titre de colonne contient un chiffre ;
3. elle a une valeur sur **toutes** les lignes, cinq au moins ;
4. une autre colonne au moins est aussi remplie sur toutes les lignes.

La position ne compte pas. **Raison** : dans un triangle, seule la première année de développement est remplie sur toutes les lignes. Une seconde colonne pleine est donc soit étrangère au triangle, soit faite de valeurs projetées.

### Comparaison des règles

| Règle | Cas faux arrêtés | Fichiers justes refusés à tort |
|---|---|---|
| Titre seul (« sans chiffre quand les autres en portent ») | tous ceux du § 1 | **trop** : « N, N+1, N+2… », « j0 … j4, ultime », « 0 … 4, ultime », un titre vide au milieu |
| Contenu seul (deux colonnes pleines, pas toutes) | ceux du § 1, « Total 2024 », « Colonne8 », « annee1 » | diagonale suivante projetée ; dernière colonne `j5` complétée. Contredit la décision de #491 (un avertissement, pas un refus) |
| **Titre et contenu (recommandée)** | **tous ceux du § 1** | seulement des triangles **déjà complétés sous la diagonale** (ci-dessous) |

### Fichiers justes

- **Toujours lus, même σ_USP** : triangles du dépôt ; titres `j0`…, 0 à 5, « N, N+1… » ; « j0 … j4, ultime » avec la dernière colonne non complétée ; titres tous sans chiffre ; un titre vide ; fichier sans colonne `i` ; triangles complétés titrés `j0`… ou tous sans chiffre.
- **Exports de l'outil** (CSV et classeur, trois triangles) : relus.
- **Fichiers du dépôt** : 86 CSV et classeurs de `tests/` et `docs/`, 16 lus comme triangles, **0 différence**.
- **Refusés à tort** : un triangle complété de ses projections **et** dont une colonne a un titre sans chiffre (« N, N+1… », « j0 … ultime »), y compris carré. Il suffit de renommer cette colonne ; σ_USP reste 0,0476. **À dire au visa.**

### Cas faux qui restent lus, à écrire au document

- Titre avec chiffre : « Total 2024 » ou « Colonne8 » entre `j0`… et la fin (0,0417). Si les autres titres sont des nombres, « 2024 » est refusé par la règle de pas de #718.
- Colonne incomplète : « Total » avec une case vide (0,0417, avertissement) ; « Ultime » rempli sur les deux premières lignes seulement (0,0474, **sans aucun avertissement**).
- Titres tous sans chiffre, avec « Total » (0,0417).

## 3. Interaction avec #718

- **Place** : dans `engine_lire_triangle()`, juste après le refus de `.motif_colonne_annees()` et avant `mw_valider_triangle()`.
- **Ordre obtenu** : titres numériques, cellules non numériques, colonne d'années, **colonne en plus**, validation du triangle. « annee » consécutive et « Total » ensemble : le motif des années sort d'abord, puis celui-ci.
- **Limite de #718 réduite** : une colonne « annee » aux années **non consécutives** (0,0589 rendu) est désormais refusée quand les autres titres portent un chiffre. « annee1 » reste lue.
- **Triangle carré avec colonne en plus** : toujours refusé, mais le motif dit enfin la cause.
- **Tests** : dix batteries passées avec la règle (`test_entetes_triangle`, `test_controles_entree` et sa partie 2, `test_merz_wuthrich_trapeze`, `test_merz_wuthrich_suite`, `test_application` et sa partie 2, `test_lecture_csv`, `test_integrite_classeur`, `test_outdec`) : 1 617 assertions, 0 échec. Aucun test existant à adapter.

## 4. Motif dicté (exécuté tel quel)

> `Colonne(s) %s du fichier : une valeur sur toutes les lignes, sous un en-tete vide ou sans chiffre, alors que d'autres en-tetes portent un chiffre. Dans un triangle, seule la premiere annee de developpement est renseignee sur toutes les lignes. Si une de ces colonnes porte autre chose qu'une annee de developpement (total, primes, charge ultime, annees...), la retirer. Si elle porte bien les cumuls d'une annee de developpement, lui donner un en-tete avec son numero, par exemple j0 pour la premiere.`

- `%s` : positions dans le fichier reçu, par `.liste_positions()`. Toutes sont citées : avec « N, N+1…, Total », la colonne N l'est aussi, d'où « Si une de ces colonnes ».
- **Remèdes vérifiés** : « Total » retiré, « annee » non consécutive retirée, « N » renommé `j0`, « ultime » renommé `j5` donnent tous 0,0476.
- **Remède détourné** : renommer « Total » en `j6`, contre le texte, rend encore 0,0417.

Code essayé (la condition `all(sans_chiffre)` laisse lire les matrices sans titres) :

```r
.motif_colonne_en_plus <- function(num, sans_chiffre, positions) {
  pleine <- vapply(num, function(x) length(x) >= 5L && !anyNA(x), logical(1))
  k <- which(sans_chiffre & pleine)
  if (!length(k) || all(sans_chiffre) || sum(pleine) < 2L) return(character(0))
  sprintf(<motif>, .liste_positions(positions[k]))
}
```

**Critères d'acceptation**
- Refus au motif exact, en CSV et en classeur : « Total », « Primes » (en fin, après `i`, avant `i`), « Ultime », titre vide, deux colonnes en plus, « annee » non consécutive, carré + « Total ».
- Restent lus à l'identique : les fichiers justes du § 2, dont « N, N+1… » et la diagonale suivante projetée.
- Tests qui figent les limites du § 2 et l'ordre du § 3.
- **Tableau avant / après** : cas du § 1, « annee » non consécutive (0,0589, refus) et triangle complété « N, N+1… » (0,0476, refus). Les σ_USP justes ne bougent pas.
- **Document** : décrire la règle comme précaution de l'outil, sans ancrage réglementaire ; écrire les limites ; dans `sec:controles`, corriger la limite « des années qui ne se suivent pas », qui ne vaut plus que si aucun autre titre ne porte de chiffre. L'index des fonctions est à compléter.

## 5. Les trois voies

| Voie | Pour | Contre |
|---|---|---|
| **Corriger ici** | même nature que le défaut de la colonne d'années, traité dans #718 ; une fonction courte ; aucun test cassé ; conforme à la règle temporaire du mainteneur | extension de périmètre, tableau, visa, audit du diff, reprise bornée du document et du PDF |
| Issue séparée | la branche se clôt plus vite | un σ_USP faux, connu et favorable à l'entreprise, reste rendu entre-temps |
| Limite écrite seulement | aucun code | un avertissement trompeur subsiste ; insuffisant pour un défaut majeur que l'on sait détecter |

**Recommandation au mainteneur** :

> Je recommande de corriger dans cette branche : aujourd'hui, une colonne « Total » laissée à côté d'un triangle qui a plus d'années d'accident que de développement donne un σ_USP faux, jusqu'à quatre fois trop bas dans nos essais, sans que le message en dise la cause. En contrepartie, un triangle déjà complété de ses projections et dont une colonne s'appelle « N » ou « ultime » sera refusé, et il suffira de renommer cette colonne pour retrouver le même σ_USP.

## Retour

- **Statut** : `complet`.
- **Résultat** : majeur confirmé ; règle et motif fournis ; correction dans la branche recommandée.
- **Vérifié** : dans `/tmp/claude-0/s/743482382977/scratchpad/h2-essais`, `m.R` et `m.log` (45 variantes et témoins, CSV et classeur, fichiers du dépôt, exports), `n.R` (autres tailles, triangle volatil, remèdes ; CSV seulement), `h2.diff` (règle essayée), journaux `test_*.log`.
- **Hypothèse** : fréquence chez les utilisateurs réels, par jugement.
- **Non vérifié** : classeurs écrits par Excel ; batteries non citées ; concordance entre le document et le moteur avec la nouvelle fonction ; comparaison avec le moteur de `main` (faite par `audit`, non rejouée).
- **Texte dicté** : le motif du § 4 et le code proposé sont de moi. Je ne les valide pas ; **une autre consultation doit relire le motif posé, dans son contexte** (règle 9).
- **Décisions non résolues** (mainteneur) : extension du périmètre ; puis visa, car des σ_USP rendus deviennent des refus.
- **Critères déclenchés** : changement de résultat. Aucun désaccord avec `audit` sur la gravité. Sa règle d'exemple, fondée sur le titre seul, est écartée par la mesure (« N, N+1… » refusé à tort).
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : poser la question au mainteneur. S'il accepte, `coder-approfondi` implémente sur la branche d'attente du visa, puis tableau, `audit` du diff, relecture du motif, visa, et reprise bornée de `docwriter`.
