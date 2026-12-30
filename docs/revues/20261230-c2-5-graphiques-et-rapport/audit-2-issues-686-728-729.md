**Audit léger de `c19eab72..83642ff5` : conforme.** Aucun constat bloquant ni majeur, aucune question pour `actuary`. J'ai mesuré sur deux copies hors dépôt dans `/tmp/claude-0/s/806248881350/scratchpad/audit-2` : `new` = `83642ff5` ; `old` = `app.R` et `R/display_helpers.R` de `c19eab72` avec les tests nouveaux.

**#729, phrase des colonnes non tracées**

Moteur exécuté à B = 99 (`m.R`, `m3.R`). J'ai comparé la phrase aux panneaux réellement tracés en plotly et à `pd$origine$j`. Elle est vraie dans tous les cas :

| Triangle | Colonnes non tracées annoncées | Ordonnée dite testée en |
|---|---|---|
| T = 5, 8, 11 ; trapèze 15 × 8 | aucune mention | — |
| T = 12 | 9 | rien n'est dit (n = 2, non testée) |
| T = 13 | 9, 10 | 9 |
| T = 15 | 9 à 12 | 9, 10, 11 |
| T = 20 | 9 à 17 | 9 à 16 |
| Trapèze 15 × 11 | 9 (singulier) | 9 |
| Trapèze 15 × 12 | 9, 10 | 9, 10 |
| Trapèze 16 × 13 | 9, 10, 11 | 9, 10, 11 |
| T = 15, C(i,j) constant en j = 10 | 9 à 12 | 9, 11 |
| T = 15, colonne constante tracée (j = 2) | 9 à 12 | 9, 10, 11 |
| T = 15, facteurs constants en j = 10 | 9 à 12 | 9, 11 |
| T = 13, facteurs constants en j = 9 | 9, 10 | rien n'est dit |

- **Origine absente** : la phrase est rendue seule (test unitaire, sur objet construit). Un triangle entièrement dégénéré est refusé par le moteur, donc ce cas n'a pas été atteint par `run_engine()`.
- **Rapports figés, PNG et plotly** : la phrase apparaît une fois pour T = 15 et le trapèze 15 × 12, jamais pour T = 8. Aucun bandeau « Graphique indisponible ».
- **Écran** : `output$note_m1` rend le même `note_m1()` par `helpText(HTML())` (lu dans le code, non vu au navigateur).
- **Accord et HTML** : singulier, pluriel et « parmi elles » sont corrects ; les entités et `<br><b>…</b>` sont bien formées.

**Architecture** : l'affichage ne fait que lire `pd$regressions` et `pd$origine$j` (troncature et appartenance). Aucune règle d'éligibilité n'est recopiée. La limite de 9 est écrite une seule fois. `R/engine.R` n'est pas touché, et il n'y a ni aléa nouveau, ni `detail` ou `reference` modifié.

**#686** : comparaison exécutée (`t.R`) entre le texte final d'`actuary-1` et la chaîne extraite de l'arbre syntaxique d'`app.R` : identiques mot pour mot. La phrase du fichier d'échange suit.

**#728, 6 m-1, I m-3** : le code correspond à ce que disent les commits. Lisibilité et impression non vérifiées, laissées à `app-review`.

**Cas négatifs : tests nouveaux sur l'ancien code**

| Fichier | Résultat | Échecs |
|---|---|---|
| `test_rapport_html.R` | 343 / 352 | 9 : exactement les 9 assertions nouvelles (#729, I m-3, 6 m-1) |
| `test_application.R` | 195 / 196 | 1 : celle de #728 |
| `test_application_partie_2.R` | 263 / 264 | 1 : celle de #686 |

Aucune assertion nouvelle ne passe à vide. Réserve sans suite : trois des neuf échecs du rapport (T = 8, deux facteurs, limite) appellent un nom absent de l'ancien code. Ils échouent donc par absence de la fonction.

**Mineur** (aucun critère de l'ADR 0018, à écarter) : avec une seule colonne non tracée et testée (trapèze 15 × 11), la phrase répète « j = 9 ». C'est du style ; l'énoncé est exact.

**Hors diff** : la phrase correspondante du `.tex` reste à corriger en C3 avec #734, comme le prévoit l'issue.

Non relancés, selon la consigne : batterie complète, reproductibilité, concordance. Rien n'est écrit dans le dépôt : `git status` ne montre que `docs/revues/20261230-c2-5-graphiques-et-rapport/`, non suivi et déjà présent.
