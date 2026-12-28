# C2-2, p-values et lois : pièces (28/12/2026, PR #740)

| Pièce | Contenu |
|---|---|
| `tableau-715.md` | tableau avant / après de #715, validé par `actuary` (`ca790219`). Ceux de #712, #713 et #714 entrent avec leur commit, après le visa du mainteneur ; d'ici là, ils sont sur `claude/regeneration-712` |
| `actuary-1-visa-715.md`, `actuary-2-visa-final-715.md` | #715 : visa, puis visa final au moteur `ab20fe85`, qui remplace le premier ; passages dictés A à E pour le document (A : version du visa final) |
| `actuary-3-second-regard-715.md` | #715 : relecture, par une autre consultation, des textes dictés posés dans le code |
| `actuary-4-visa-712.md`, `actuary-5-visa-final-712.md` | #712 : visa sur les p-values, puis visa final (tableau `35dbec75`, moteur `02e2ce09`) ; passages dictés A à E, version du visa final |
| `actuary-6-visa-713-714.md` | #713 et #714 : visas sur les p-values (moteurs `15794301` et `72cb92b5`), réserve R1 de #713, textes pour la séance (§ 5), passages dictés D1 à D19 |
| `audit-1-issue-715.md`, `audit-2-reprise-715.md` | #715 : audit léger, puis relecture de la reprise, conforme |
| `audit-3-issue-712.md`, `audit-4-reprise-712.md` | #712 : audit léger (un majeur, `fk_recalcul()`), puis relecture de la reprise, conforme |
| `audit-5-issues-713-714.md`, `audit-6-reprise-713.md` | #713 (un majeur, tableau incomplet) et #714 ; relecture de la reprise de #713, une phrase corrigée ensuite (m-3) |
| `scripts-actuary/` | scripts des mesures citées par les avis sur #712 (`ana.R`, `scan2.R`, `m3b.R`) et sur #713 et #714 (préfixe `713-`), tels qu'exécutés |

Les rapports sont versés tels que rendus. Leurs chemins `/tmp/…` sont ceux du conteneur de la session, disparu depuis ; les scripts versés en lisent aussi et ne se relancent pas sans adaptation.

**Restent à donner** : les visas exprès du mainteneur sur #712, #713 et #714, un par issue. Les visas d'`actuary` ne portent que sur les p-values.
