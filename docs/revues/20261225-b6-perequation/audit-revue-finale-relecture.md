> *Relecture d'`audit` (IA), 26/12/2026, versée telle quelle.*

# Relecture bornée de `232aed3..4d0ef7c` : conforme

Aucun constat ouvert.

| Point | Verdict | Preuve |
|---|---|---|
| **m1**, README | **levé** | `a97ab77` : « se compare par `identical()`, jamais par `isTRUE()` » |
| **m2**, index des revues | **levé** | dossier comparé à l'index : toutes les pièces y figurent. Conclusions des trois rapports de la revue finale relues, conformes à ce que dit l'index |
| **m3**, « sources uniques » | **levé** | l. 798 : « communs aux motifs d'absence et de forme, à l'avertissement et à l'aide » |
| **m4**, σ saisi | **levé** | par A-3 : la valeur réglementaire, l'avertissement et les lignes du tableau changent ; c'est ce que j'avais mesuré |
| **A-1 à A-3** | **mot pour mot** | comparaison automatique des trois blocs, aux coupures de ligne près |
| **A-4** | **repris** | « écarts à $T = 8$ contrôlés à $10^{-12}$ près » |
| **T-1 à T-4** (`regulatory`) | **repris** | comparés à la lecture avec `regulatory-4-conformite-tex.md` |
| **Retouche l. 2911** | **juste et utile** | « Mesuré sans σ saisi » : A-3 place juste avant une phrase sur le σ saisi, et les mesures citées sont bien faites sans saisie |
| **Retouche l. 3192** | **juste** | « l'écart-type du risque de réserve » reste vrai pour une activité entièrement soumise |
| **Feuille de route** | **exacte** | les 13 SHA existent, sont sur la branche et portent la bonne issue ; md5 `028bd6e0…` ; CI 51921049993, 5242 sur 5242 ; douze issues ouvertes, #686 comprise |
| **ADR 0024**, renvoi daté | **exact** | `c51ced9`, `17a700c`, `a97ab77` et `64304f0` conformes ; F-1 de `regulatory` est soldé |
| **`CLAUDE.md`** | **juste** | « ~24 200 lignes » ; 24 229 comptées |
| **`I.md`** | **aligné** | m-45 rectifié ; les cinq affirmations retirées sont citées avec leur motif |
| **Rien d'autre** | **vérifié** | aucun fichier de `R/`, `app.R` ou `tests/` ; aucun mot-clé de fermeture dans les quatre messages |

**Contrôles ajoutés sur `4d0ef7c`** : concordance `--strict` à 0 écart ; `.tex` compilé, sans renvoi non résolu ni débordement horizontal.

**Limites**
- La CI de `4d0ef7c` était en attente à ma lecture. Son vert reste à constater avant la sortie du brouillon.
- `/code-review` et le refus des suppressions distantes par le proxy sont donnés « selon la session » ; je ne les ai pas vérifiés.

**Reste de clôture** : le corps de la PR ne mentionne encore ni la session du 26/12, ni `/code-review`, ni #686. La feuille de route l'annonce déjà.
