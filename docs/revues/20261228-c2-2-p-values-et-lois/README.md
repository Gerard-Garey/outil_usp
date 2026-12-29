# C2-2, p-values et lois : pièces (28 et 29/12/2026, PR #740)

| Pièce | Contenu |
|---|---|
| `tableau-715.md` | tableau avant / après de #715, validé par `actuary` (`ca790219`) |
| `tableau-712.md`, `tableau-713.md`, `tableau-714.md` | tableaux visés par le mainteneur le 28/12/2026, entrés tels quels (`74543865`, `68a0e9ef`, `ab9661df`) |
| `actuary-1-visa-715.md`, `actuary-2-visa-final-715.md` | #715 : visa, puis visa final au moteur `ab20fe85`, qui remplace le premier ; passages dictés A à E pour le document (A : version du visa final) |
| `actuary-3-second-regard-715.md` | #715 : relecture, par une autre consultation, des textes dictés posés dans le code |
| `actuary-4-visa-712.md`, `actuary-5-visa-final-712.md` | #712 : visa sur les p-values, puis visa final (tableau `35dbec75`, moteur `02e2ce09`) ; passages dictés A à E, version du visa final |
| `actuary-6-visa-713-714.md` | #713 et #714 : visas sur les p-values (moteurs `15794301` et `72cb92b5`), réserve R1 de #713, textes pour la séance (§ 5), passages dictés D1 à D19 |
| `audit-1-issue-715.md`, `audit-2-reprise-715.md` | #715 : audit léger, puis relecture de la reprise, conforme |
| `audit-3-issue-712.md`, `audit-4-reprise-712.md` | #712 : audit léger (un majeur, `fk_recalcul()`), puis relecture de la reprise, conforme |
| `audit-5-issues-713-714.md`, `audit-6-reprise-713.md` | #713 (un majeur, tableau incomplet) et #714 ; relecture de la reprise de #713, une phrase corrigée ensuite (m-3) |
| `actuary-7-avis-612.md` | hors C2-2, à la demande du mainteneur : avis rétrospectif sur les p-values changées par #612, validé ; quatre p et non trois |
| `actuary-8-validation-document.md` | validation du diff du document et second regard sur les textes dictés : validé sous huit réserves, posées dans `8fd54697` |
| `actuary-9-relecture-reserves.md` | relecture en place des huit réserves : acceptées, une réserve mineure ouverte (fiche des suites sur ratios bruts, renvoi de preuve) |
| `audit-7-revue-finale.md` | revue finale complète (règle 10) : conforme avec réserves ; un majeur (SHA d'avant de `tests/tableau_p_values_et_lois.R`), deux mineurs |
| `actuary-10-revue-finale.md` | revue finale, volet fond : validé avec réserves ; quatre réserves sur le document (R1 à R4), textes dictés |
| `app-review-1-revue-finale.md` | revue finale, volet interface, avec la mesure au navigateur : conforme |
| `audit-8-relecture-corrections.md` | relecture de la correction du script de tableau (`9bf0f1bd`) : conforme, une réserve sur un commentaire, reprise avant le commit |
| `actuary-11-relecture-r1-r4.md` | relecture en place de R1 à R4 : quatre retouches dictées (C1 à C4), posées par une seconde reprise autorisée par le mainteneur le 29/12/2026 |
| `actuary-12-relecture-c1-c4.md` | relecture en place de C1 à C4 : validé sans réserve |
| `scripts-actuary/` | scripts des mesures citées par les avis sur #712 (`ana.R`, `scan2.R`, `m3b.R`), sur #713 et #714 (préfixe `713-`), sur #612 (préfixe `612-`) et sur le document (préfixes `doc-` et `doc9-`), et ceux de la revue finale (préfixes `doc10-` et `doc11-`), tels qu'exécutés |

Les rapports sont versés tels que rendus. Leurs chemins `/tmp/…` sont ceux du conteneur de la session, disparu depuis ; les scripts versés en lisent aussi et ne se relancent pas sans adaptation.

**Visas du mainteneur** sur #712, #713 et #714 : exprès, un par issue, donnés le 28/12/2026 (feuille de route, § 4). Les visas d'`actuary` ne portent que sur les p-values.
