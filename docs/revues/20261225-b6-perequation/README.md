# B6, péréquation (25/12/2026, PR #684)

> *Synthèse rédigée par la session principale (IA).*

| Pièce | Objet | Conclusion |
|---|---|---|
| `audit-669-leger.md` | #669, script et tableau du refus en XIV-1 | conforme avec réserves, trois mineurs ; m2 et m3 repris dans le script, m1 (annotation de l'ADR 0022) après le visa |
| `audit-669-relecture.md` | #669, relecture de m2 et m3 | levés ; M1 (trois contrôles sans cas négatif), corrigé en `06dc05a` |
| `regulatory-1-lecture-670.md` | #670, lecture de l'art. 149 en amont | CV-10 compatible avec le texte, qui ne l'énonce pas ; dix-sept critères de conformité ; points D-1 à D-5 |
| `actuary-1-avis-et-specification-670.md` | #670, avis sur D-1 à D-4 et spécification | condition de la 4.1.0 tenable (deux prototypes) ; cinq questions au mainteneur (Q1 à Q5), tranchées le 25/12/2026, option (a) partout |
| `actuary-2-texte-685.md` | #685, sous-titre du groupe H4 | texte validé ; même défaut, plus faible, pour H1 et H2, à soumettre au mainteneur |
| `actuary-3-avertissement-adr-0024.md` | relecture de l'ADR 0024 | texte de l'avertissement corrigé et validé ; précision de Q4 (flux du système traités comme dans la mesure de volume), à porter à la connaissance du mainteneur |
| `audit-670-leger.md` | code de #670 avant visa (`3b3d445`) | conforme avec réserves : moteur et application sans défaut ; un majeur (contrôles du script du tableau sans cas négatif), quatre mineurs |
| `actuary-4-validation-670.md` | tableau avant / après de #670 | nombres validés ; « En bref » et un libellé de trace à compléter |
| `regulatory-2-conformite-670-code.md` | conformité du code de #670 | valeurs et formules conformes ; R-1 à R-5, rédaction |
| `app-review-670-legere.md` | interface de #670, au navigateur | conforme, deux textes à corriger ; S-6 au mainteneur |
| `audit-670-relecture.md` | corrections de #670 (`e5a917c`) | C1 à C4 levés ; C1 bis (trois comparaisons du script), corrigé en `2809539` |
| `audit-670-relecture-finale.md` | dernière passe (`2809539`) et report (`4a5ffa7`, `b54e505`) | **conforme**, aucun constat ouvert |
| `app-review-670-relecture.md` | interface à `2809539`, au navigateur | **conforme** |
| `coder-1-670.md`, `coder-2-670-reprise.md`, `coder-3-670-derniere-passe.md` | comptes rendus de `coder-approfondi` sur #670 | **surface d'impact documentaire** : § 7 du premier, § 6 du deuxième et du troisième |
| `coder-4-685-671.md` | #685 et #671, compte rendu de `coder` | batteries vertes ; objets réels de v2.1.0 à v4.0.0 mesurés |
| `audit-685-671-leger.md` | #685 et #671, audit léger | **conforme**, un mineur (lecture exacte de `n_fournies`), dit au message de commit |
| `app-review-685-legere.md` | #685, au navigateur | **conforme** |
| `docwriter-1-fin-de-branche.md` | passage unique sur le `.tex` | #670, #671, #672 ; contrôles verts |
| `regulatory-3-revue-finale-code.md` | revue finale, code et documents hors `.tex` | **conforme**, R-1 à R-5 soldés ; F-1 et F-2, tenue de dossier, corrigés |
| `regulatory-4-conformite-tex.md` | conformité du `.tex` | conforme avec réserves, T-1 à T-4, repris par le rappel borné de `docwriter` |
| `actuary-5-validation-tex.md` | validation du diff du `.tex` | validé avec réserves, A-1 à A-4, repris par le même rappel |
| `app-review-revue-finale.md` | revue finale de l'interface (Opus), au navigateur | **conforme** |
| `audit-revue-finale.md` | revue finale complète, `origin/main...232aed3` | conforme avec réserves, quatre mineurs de documentation (m1 à m4), corrigés |
| `regulatory-5-relecture-correctif.md` | relecture du correctif du `.tex` (`4d0ef7c`) | **conforme**, T-1 à T-4 levés |
| `audit-revue-finale-relecture.md` | relecture de `232aed3..4d0ef7c` | **conforme**, aucun constat ouvert |
| `tableau-670-vise-commit-2d41b4a.md` | #697, pièce visée de #670 : tableau sur lequel le mainteneur a accordé son visa le 25/12/2026, versé tel quel, octet pour octet (`git show 2d41b4a:docs/tableaux/20261225-issue670-perequation-entiere.md`), son en-tête « VISA DEMANDÉ » compris | commit `2d41b4a2e3c8b00ec2e7b8c6cd784db232009ddd` ; SHA-256 `6d9523f05594286f462431a8cb134aeb3424ac7b1d995864223030c808892b7c` |
| `mesures/` | scripts de mesure de cet avis | archivés, à adapter pour rejouer |
