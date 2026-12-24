# B3, étiquettes et batterie (24/12/2026, PR #681)

> *Synthèse rédigée par la session principale (IA).*

| Pièce | Objet | Conclusion |
|---|---|---|
| `actuary-1-critere-windows.md` | #656, règles R1 à R15 du critère de l'ADR 0006 | codable, critère inchangé ; trois lectures L1 à L3, confirmées par le mainteneur le 24/12/2026 |
| `actuary-2-relecture-du-script.md` | #656, relecture de fond du script | visa avec une réserve (recalcul de l'écart), levée dans la reprise |
| `audit-656-reprise.md` | #656, audit de la reprise | conforme |
| `audit-revue-finale.md` | revue finale complète (`audit`, `high`) sur `4f06768` | conforme avec réserves : six mineurs, m1 à m6 |
| `audit-corrections.md` | revue du diff des corrections de m1 à m4 | conforme |

`actuary-1` dit que son prototype acceptait les relevés de JS2 et de 3.1.1 ; `actuary-2`, § 2.1, le corrige : ils étaient jugés avec des références d'un autre état.

Audits légers non versés, résumés ici :
- **#655** : conforme avec réserves ; test renforcé (déclencheur ou droit ajouté, push élargi) ; voie de repli de l'ADR 0021 accordée.
- **#657** : conforme avec réserves ; un majeur corrigé (la voie de repli pouvait pousser une étiquette au message vide).
- **#658** : conforme avec réserves ; trois mineurs corrigés.
- **#656**, premier passage : non conforme (sortie tronquée et écart imprimé faux acceptés) ; corrigé, voir la pièce ci-dessus.

Les corrections de #655, #657 et #658 postérieures à leur audit léger ont été relues dans la revue finale.

`/code-review` (`high`) sur `4f06768` : un constat, le même que m3 (le script annonce « ACCEPTE » sans rien dire d'une batterie unitaire en échec consignée au relevé).

**Suites.** m1 à m4 corrigés par `coder`. m3 : avertissement et rappel imprimés, verdict inchangé, l'ADR 0006 (annotation du 24/12/2026, point 4) laissant la batterie unitaire hors du script. m5 : feuille de route. m6 : le présent fichier.
