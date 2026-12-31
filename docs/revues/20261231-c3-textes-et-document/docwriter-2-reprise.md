# C3 : reprise unique de `docwriter`

**Statut : complet.** Toutes les réserves demandées sont posées, en deux commits locaux sans push. Le PDF versionné n'a pas été touché (md5 `d2fa0dd0…`). `\versiondoc` reste à 5.10, `\dateconsultation` et `\datedoc` sont inchangées.

| SHA | Contenu |
|---|---|
| `f78bcf7a` | R1 à R4 et F1 d'`actuary` (Refs #689, #691, #677, #734) |
| `5d21c32c` | R-1, R-2, R-3 (a et b), F-1, F-4, F-5 de `regulatory` (Refs #692, #693, #705) |

Le suivi est à jour sous `sec:t8`, `sec:boot-mw`, `sec:trapeze-niveau`, `mw:m4gr`, `sec:calibration-mc`, `sec:segments`, `sec:notations` et `sec:biblio`.

## Deux écarts aux textes dictés, à relire

1. **R1** : « En outre, **son niveau** n'est mesuré… » devient « En outre, **le niveau de cette p-value conditionnelle** n'est mesuré… ». La phrase précédente a pour sujet le taux de Breusch-Pagan, donc « son » pouvait s'y rapporter.
2. **R-3 (a)** : une virgule est ajoutée avant le texte dicté (« …profil de risque), article 3… »). Sans elle, le retrait du « et » collait les deux éléments.

Les autres textes sont posés mot pour mot.

## Vérifications des phrases qui encadrent

- **R-1** : « éclairent cette lecture » suit les trois raisons, donc désigne bien la lecture de l'outil. « La lecture retenue n'est pas énoncée » lève l'ambiguïté signalée, et « La lecture contraire… » s'enchaîne. Les parenthèses sont fermées.
- **R1** : le nom du fichier et la parenthèse finale sont intacts. Le motif concorde avec `sec:calibration-mc`, point (c) : V3b conservatrice aux bords (0,071 à 0,083), 52 baisses de puissance.
- **F1 tient** : dans `tests/simulation_jm1_trapeze_t8.R`, la correction de Holm ne porte que sur K1 et K2′, tous deux sur le 8 × 7.

## Contrôles

Chaque état a été contrôlé sur une copie avant son commit, avec un `.tex` identique octet pour octet, sous `LC_ALL=C.UTF-8`.

| | `f78bcf7a` | `5d21c32c` |
|---|---|---|
| `pdflatex` | 3 passes, code 0 | 3 passes, code 0 |
| Lignes `!` / `undefined` / `Rerun` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` / `Underfull` | 1 / 1 623 | 1 / 1 622 |
| Pages | 509 | 509 |
| `concordance --strict` | 0 écart | 0 écart (relancée aussi sur le dépôt) |
| `controle_doc_nd.R --bloquant` | code 0 | code 0, aucune fiche en violation |

- L'unique `Overfull` était déjà là avant la reprise.
- `mw:m4gr` : 13 962 caractères sur 15 500.
- La table des matières est inchangée.
- **Rendu** : seules les pages 80 et 186 (R-1 et R1) ont été relues à l'image, sans défaut.

## Suite

Selon la règle 9, une autre consultation que leurs auteurs relit ces textes, sur le diff `e3bdf5d3..5d21c32c`. R-1 est de `regulatory` et R1 à R4 d'`actuary`. Aucun constat hors périmètre.
