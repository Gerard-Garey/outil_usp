# C2-6, empreinte et textes : pièces (31/12/2026, PR #746)

> *Rédigé par la session principale (IA).* Revue finale complète faite le 31/12/2026 à la tête `a8d1c7d3`, conforme : `audit` en `high`, `app-review` sur Opus, `/code-review` (aucun constat important, pas de pièce).

| Pièce | Contenu |
|---|---|
| `audit-1-issue-731.md` | empreinte canonique (`4db46137`) : conforme |
| `actuary-1-textes-733-694.md` | textes de #733 et de #694 : dictés ; quatre constats voisins au § 6 |
| `actuary-2-relecture-733-694.md` | ces textes relus en place par une autre consultation : validés |
| `regulatory-1-libelle-h4.md` | libellé de H4 confronté à l'annexe XVII, B(2)(g)(iv) et C(2)(e)(iv) : conforme |
| `audit-2-issues-733-694.md` | #733 (`6d4b5679`) et #694 (`5bdf406c`), références comparées champ par champ : conformes |
| `actuary-3-avis-732.md` | avis sur les séries `ts` de périodes différentes et les matrices à plusieurs colonnes ; motifs de refus dictés |
| `audit-3-issue-732.md` | #732, premier passage : deux majeurs (`integer64`, `zoo` et `xts`), corrigés |
| `actuary-4-relecture-732.md` | motifs et introduction du tableau relus : remède d'un motif remplacé |
| `regulatory-2-motifs-732.md` | citations des motifs : texte du motif de fréquence dicté |
| `audit-5-relecture-732.md` | corrections relues : un majeur au tableau (σ_USP corrigé, `integer64` et décimales), levé |
| `actuary-5-relecture-732.md` | relecture neuve : motif `zoo` / `xts` dicté |
| `regulatory-3-relecture-732.md` | motifs relus par une consultation neuve : conformes |
| `audit-6-relecture-finale-732.md`, `actuary-6-relecture-finale-732.md` | dernier état de #732 (`7dc0aed7`) : prêt pour le visa |
| `audit-4-issue-702.md` | preuve de compatibilité et test de fraîcheur (`85093939`) : conforme |
| `audit-7-revue-finale.md` | revue finale, tout le diff : conforme, trois mineurs écartés |
| `app-review-1-revue-finale.md` | revue finale de l'interface, au navigateur : conforme |
| `scripts-app-review/` | scripts de cette mesure ; les chemins du rapport vers `/tmp` désignent leur emplacement d'origine |

Visa de #732 : tableau `docs/tableaux/20261231-issue732-series-ts.md`, commit visé `7dc0aed7`, le 31/12/2026 ; code entré par `e74c134e`.
