# C2-3, lecture des fichiers : pièces (29/12/2026, PR #743)

| Pièce | Contenu |
|---|---|
| `tableau-717.md`, `tableau-718.md`, `tableau-719.md` | tableaux visés par le mainteneur le 29/12/2026, entrés tels quels (commits visés : `3b7134e4` et `2e3e8c38` ; `6a727fff` ; `a5e97ce2`) |
| `audit-1-issue-717.md` | #717 : audit léger, conforme avec réserves, six mineurs |
| `actuary-1-avis-717.md` | #717 : lignes plus courtes que l'en-tête, guillemets par paires, lecture du tableau ; règle à garder |
| `actuary-2-avis-718.md` | #718 : motif des en-têtes, dicté ; trois refus de triangles justes confirmés |
| `audit-2-issue-718.md` | #718 : audit léger ; un majeur antérieur, hors diff (H-1, colonne d'années mal titrée) |
| `actuary-3-questions-audit-718.md` | réponses à l'audit : refus confirmés (Q-1), règle et motif de la colonne d'années (Q-2) ; motif remplacé ensuite |
| `audit-4-complement-718.md` | complément de #718 (`520a65f2`) : audit léger, conforme avec réserves, deux mineurs |
| `actuary-4-relecture-motifs-718.md` | second regard sur les textes dictés : motif de la colonne d'années à corriger (triangle transposé), texte dicté |
| `actuary-5-relecture-motif-annees.md` | relecture du motif corrigé (`6a727fff`) par une autre consultation : accepté sans réserve |
| `audit-3-issue-719.md` | #719 : audit léger, conforme avec réserves, six mineurs |
| `tableau-720.md`, `tableau-721.md` | tableaux visés par le mainteneur le 29/12/2026, entrés tels quels (commits visés : `a5e713b5`, `a9a5e74c`) |
| `audit-5-issue-720.md` | #720 et mineur 4 m-5 : audit léger, conforme, six mineurs |
| `actuary-6-avis-720.md` | #720 : motif validé ; phrase d'aide de l'import (#718) à corriger, texte dicté |
| `audit-6-issue-721.md` | #721 : audit léger, conforme, trois mineurs |
| `actuary-7-avis-721.md` | #721 : tableau à viser ; `&#13;` écrit par LibreOffice et openpyxl, refus à reconfirmer ; phrase d'aide relue en place et validée |
| `audit-7-revue-finale.md` | revue finale complète, conforme avec réserves : batteries vertes ; un majeur antérieur, hors diff (H-2, colonne en plus dans un trapèze) |
| `app-review-1-revue-finale.md` | revue finale de l'interface, avec mesure au navigateur : conforme, cinq mineurs |
| `actuary-8-validation-document.md` | validation du diff du document : une réserve (R-1, feuille sans relation) |
| `actuary-9-avis-colonne-en-plus.md` | H-2 : majeur confirmé, règle et motif proposés |
| `tableau-718-colonne-en-plus.md` | #718, seconde extension (H-2) : tableau visé par le mainteneur le 30/12/2026, entré tel quel (commit visé : `8bbc8e2a`) |
| `actuary-10-relecture-colonne-en-plus.md` | motif et règle relus en place par une autre consultation : acceptés ; une phrase du tableau corrigée ensuite, avant le visa |
| `audit-8-colonne-en-plus.md` | #718, seconde extension : audit léger, conforme, deux mineurs |
| `actuary-11-validation-colonne-en-plus-et-r1.md` | document : colonne en plus validée, R-1 relue en place et validée ; une réserve (C-1, « Contrat de forme du classeur ») |
| `actuary-12-relecture-c1.md` | texte de C-1 relu en place par une autre consultation : accepté |
| `scripts-actuary/`, `scripts-audit/`, `scripts-app-review/`, `scripts-docwriter/` | scripts des mesures citées, tels qu'exécutés (préfixes `718-` à `721-` : issue concernée ; `revue-` : revue finale ; `h2-` : colonne en plus) |

Les rapports sont versés tels que rendus. Leurs chemins `/tmp/…` sont ceux du conteneur de la session ; les scripts en lisent aussi et ne se relancent pas sans adaptation.

L'audit de #719 porte sur le moteur `7dc356c4`, avant le complément de #718 ; le même diff, réappliqué sans conflit, donne `c78f9223` : tableau régénéré sans ligne de résultat changée, batterie complète verte (5 929 assertions sur 5 930, un échec attendu, #735).
