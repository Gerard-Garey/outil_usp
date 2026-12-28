# C2-1, filet de tests : pièces (28/12/2026, PR #739)

| Pièce | Contenu |
|---|---|
| `audit-1-revue-finale.md` | revue finale complète de `bd6136f2` : conforme avec réserves, un majeur (C-1, dans les tests seulement) et quatre mineurs, tous corrigés (`6bde0c11`) |
| `audit-2-relecture-corrections.md` | relecture de `bd6136f2..6bde0c11` : C-1 à C-5 soldés ; un mineur nouveau (N-1, un commentaire), corrigé |

`/code-review` (`medium`, `bd6136f2`) : aucun constat important.

**Rectification du second rapport, § 4, dernier point** (`audit`, relecture de `02d17bcf`) : « n'est vu que par le code 1 de `--strict` » est inexact pour une constante ou un champ pris seul. Le test de #160 pose les deux fautes dans la même copie, et l'une masque l'autre ; retirer du décompte l'un des deux termes ne fait échouer aucun test. L'en-tête de `test_concordance_doc_moteur.R` le dit désormais.
