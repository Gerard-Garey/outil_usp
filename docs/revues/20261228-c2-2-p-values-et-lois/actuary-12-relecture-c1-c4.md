> *Rédigé par actuary (IA).* Relecture en place des quatre textes C1 à C4, dictés par `actuary-11-relecture-r1-r4.md` et posés par `docwriter`, branche `claude/p-values-et-lois` (PR #740). Tête `9bf0f1bd`, `docs/latex/doc_tests_usp.tex` non commité, md5 `6881e3f76ce66985bdd6498509f1f8a7` ; `R/engine.R` md5 `72cb92b59a10ca68718f6bebde8f2174`. Consultation neuve, qui n'est l'auteur d'aucun de ces textes. 29/12/2026.

# Relecture des textes dictés C1 à C4

## Verdict : validé

- Aucune affirmation fausse, donc aucun point bloquant. Rien ne demande une question au mainteneur ni une nouvelle reprise.
- Les quatre textes posés sont ceux qui ont été dictés ; les anciens ne figurent plus dans le document.
- Aucun résultat, σ_USP ou verdict n'est en cause.
- Deux points seulement perfectibles, à laisser en l'état (§ 2).

## 1. Les quatre textes dans leur contexte

| Texte | Verdict | Motif |
|---|---|---|
| C1, `sec:ex-aequo`, paragraphe sur les tests de rang | validé | L'ambiguïté est levée : 0,20 est rattaché à « une paire d'ex æquo à la médiane », 0,057 à « sans ex æquo ». |
| C2, `sec:ex-aequo`, « Valeur de la tolérance » | validé | « Restant calculée » est juste pour Spearman, Mann-Kendall et Smirnov, dont les entrées du catalogue restent définies avec des ex æquo. « Retenue » aurait été faux pour Smirnov, diagnostic par décision. |
| C3, `fiche:suites-wald-wolfowitz`, rubrique 5 | validé | « Peut être calculée » couvre le cas des ex æquo à la médiane, où la p-value de Monte-Carlo manque. La phrase se lit seule. |
| C4, `sec:lecture-conjointe` | validé | Les cinq valeurs de T éprouvées sont citées, avec celles où rien ne change. Smirnov est bien un diagnostic par décision, donc hors de toute famille. |

**C1 et la règle commune de `sec:h4`.** Les deux passages concordent : même cas (T = 8, deux années égales à la médiane, n₁ = n₂ = 3 contre 4 et 4), même hypothèse (arrangements équiprobables), même taux (4/20 = 0,20), même conséquence (statistique de Monte-Carlo non définie). La règle commune dit qu'une telle p-value « ne serait celle d'aucun test », alors que C1 parle d'approximation pour Mann-Kendall et Spearman. Ce n'est pas une contradiction : C1 donne la raison de cette différence de traitement, l'ampleur de l'écart à T = 8.

**C1 et la fiche de Cox-Stuart.** La condition « quand une différence est nulle » est celle de la fiche (m < n_p) et du code (`USP_CATALOGUE_MC`, clé `CoxStuart`). Des ex æquo entre années de paires différentes ne la remplissent pas.

**C1 et les autres passages.** Le paragraphe s'accorde avec la note (iii) du tableau `tab:pmin` (p minimale de 0,2 à T = 8 avec deux années égales à la médiane) et avec `fiche:suites-ratios-bruts`. La limite de portée est dite : à T = 13, le taux de Mann-Kendall monte à 0,127.

## 2. Points perfectibles, sans suite demandée

1. **C1, dernière proposition.** « Non plus que pour Cox-Stuart » énonce un fait exact, sans en donner le motif ni renvoyer à la fiche. Un lecteur pressé pourrait croire que le motif est le taux de 0,20 ; la fiche de Cox-Stuart donne le vrai motif (loi binomiale à m et non à n_p).
2. **C4.** « La p-value » désigne la p-value de Monte-Carlo, ce que seul le contexte (comptage des égalités parmi les réplications) indique.

## 3. Mesures refaites

| Affirmation | Mesure du 29/12/2026 | Script |
|---|---|---|
| Mann-Kendall, T = 8, seuil 0,10 | 0,0729 (triplet), 0,0798 (une paire), 0,1030 (deux paires) ; 0,0610 sans ex æquo | `doc10-e.R`, `doc10-d.R` |
| Spearman, T = 8, seuil 0,10 | de 0,1009 à 0,1081 ; 0,0962 sans ex æquo | `doc10-e.R`, `doc11-s0.R` |
| Mann-Kendall, T = 13, deux paires | 0,1274 contre 0,1000 sans ex æquo | `doc10-d.R` |
| Suites, T = 8, seuil 0,10 | 0,20 avec une paire à la médiane ; 0,0571 sans ex æquo | `doc11-suites.R` |
| Smirnov, sur un jeu simulé par valeur de T | p-values changées à T = 9, 11 et 15 seulement ; aucune autre statistique, et rien à T = 8, 10 et 14 | `doc10-f2.R` |
| Références `premium` et `premium_interieur` | aucun rang changé sur les 32 statistiques de chacune | `doc11-s0.R` |

**Contrôle du document**, sur une copie hors dépôt identique à l'octet : `pdflatex`, deux passes, sans erreur ni renvoi indéfini ; `tests/controle_doc_nd.R --bloquant` rend le code 0 (0 occurrence interdite, 0 fiche en violation, 0 débordement en violation).

## Retour

- **Statut** : `complet`.
- **Résultat** : validé, sans réserve.
- **Vérifié** : § 3 ; lecture de `sec:ex-aequo`, de la règle commune de `sec:h4`, des fiches de Cox-Stuart et des suites (deux lignes), du passage de `sec:lecture-conjointe` et des entrées `CoxStuart`, `Smirnov`, `MK` et `SpearVol` du catalogue.
- **Non vérifié** : batteries et concordance (volet `audit`).
- **Hypothèses** : ordres équiprobables, donc π̂ constant ; volumes distincts pour Spearman ; un seul jeu simulé par valeur de T pour C4.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : commit du `.tex`, puis PDF de fin de branche.
