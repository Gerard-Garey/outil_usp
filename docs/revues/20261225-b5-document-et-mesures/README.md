# B5, document et mesures courtes (25/12/2026, PR #683)

> *Synthèse rédigée par la session principale (IA).*

| Pièce | Objet | Conclusion |
|---|---|---|
| `actuary-1-specification-mesures.md` | #665 et #667, spécification amont | propriété exacte du trapèze dégénéré ; protocole, critère et règle de lecture des bandes |
| `actuary-2-specification-document.md`, `actuary-2-editions.json` | #664, #666, #668, mineurs de #672 | 117 remplacements mot pour mot |
| `regulatory-1-controle-664.md` | #664, contrôle des textes avant application | conforme après les corrections K1 à K8c, C1 et A1 |
| `audit-665-leger.md` | test du trapèze dégénéré | conforme avec réserves, trois mineurs corrigés (`221e31d`) |
| `audit-667-leger.md`, `audit-667-relecture.md` | script de niveau des bandes | conforme ; deux mineurs corrigés |
| `actuary-3-amendement-667.md` | règle de choix des jeux simulés | fixée avant tout tirage aux graines officielles |
| `actuary-4-lecture-667-textes.md`, `actuary-4-editions.json`, `actuary-4-editions-md.json` | lecture de la mesure officielle, textes définitifs de #665 et #667 | règle de lecture maintenue ; une cellule sur six non tranchée |
| `docwriter-fin-de-branche.md` | passage de fin de branche | complet, six écarts acceptés au visa |
| `actuary-5-visa.md`, `actuary-5-editions.json` | visa du diff du document | plein après les 28 retouches, appliquées (`docwriter`, rappel borné) |
| `audit-revue-finale.md` | revue finale complète (règle 10), tête `ac924cd` | conforme avec réserves, cinq mineurs : m1 et m2 corrigés, m3 à m5 écartés (PR) ; `/code-review` sur le même diff : un constat, le même que m2 |
| `regulatory-2-conformite-finale.md` | conformité finale de #664 | conforme après F1 à F5 (`7a88b8c`), F2 et F4 amendés par `actuary` |
| `actuary-6-avis-revue-finale.md`, `actuary-6-editions.json` | borne d'Alpha (#665), avis sur F1 à F5 | borne relative retirée, terme additif et condition (`9e9f526`) |
| `audit-relecture-corrections.md` | relecture des corrections sur leur diff | m1 et m2 levés ; n1 (condition des p de famille et globale), corrigé en `73d9a5a` |
| `actuary-7-editions.json` | dernières retouches visées | appliquées (`73d9a5a`, `778db2e`) ; visa plein |

**À la connaissance du mainteneur.** Sur le jeu J2, graphique dispersion-niveau, la bande conditionnelle laisse sortir une courbe dans 8,62 % des cas (IC à 95 % [7,77 ; 9,47]) : classe « non tranché » du critère fixé d'avance. Le document donne le chiffre.

**En attente du mainteneur.** Sous-titre du groupe H4 à l'écran (`R/display_helpers.R`, l. 157 ; critère E4), issue proposée pour B6, non créée.
