*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « p-values, lois, Monte-Carlo et lecture des graphiques », complément de lecture, le 31/12/2026.*

# Relecture de fond, p-values et lois : complément des lectures partielles

Relance ciblée demandée par la session : compléter les lectures que `actuary-2-relecture-p-values-et-lois.md` déclarait partielles, et rien d'autre. Ce rapport ne remplace pas le premier ; il dit ce qui y change. Préfixe AP-, à la suite. Aucune écriture dans le dépôt, aucune mesure R nouvelle.

## 1. Couverture du complément

**Lu en entier, à `f6c08ce5`**

- (a) `docs/latex/doc_tests_usp.tex`, l. 8529-10802 : fin de la première sous-section de « Nature des p-values et validité à T = 8 » (règles R2, R3, R5, plancher de Monte-Carlo, verdict sensible à l'aléa), « Deux sources d'erreur distinctes », `sec:t8`, tableau 1, tableau 2, tableau des p minimales et ses notes, tableau de traçabilité de la rubrique 7. Avec la première lecture (l. 8051-8529), la section est lue en entier.
- (b) Fiche des suites sur ratios bruts (l. 14758-14855) ; fiche du rapport de vraisemblance sur δ, fin de la rubrique 5 et rubrique 6 (l. 15556-15578), le début ayant été lu.
- (c) `docs/revues/20261228-c2-2-p-values-et-lois/tableau-712.md`, `tableau-714.md` et `tableau-715.md`, ligne à ligne, contrôles et provenance compris.
- (d) `docs/revues/20261230-c2-4-saisie-et-etat/actuary-1-aide-724.md` et `actuary-2-relecture-aide-724.md` ; `docs/revues/20261230-c2-5-graphiques-et-rapport/actuary-1-textes-686-730.md` (partie B et Retour), `actuary-2-relecture-730.md`, `actuary-3-texte-1-dispersion-niveau.md`, `actuary-4-relecture-texte-1.md`.
- (e) `CONTEXT.md`, entrées : « Volumes prédéterminés (réserve n° 1) », « Enveloppe conditionnelle au régime de δ̂ », « Test inopérant », « Test sans p-value retenue », « Test retenu », « P-value exacte », « Test de permutation (pente) », « Ex æquo », « P-value Monte-Carlo », « P-value Monte-Carlo conditionnelle au régime de δ̂ », « Erreur de Monte-Carlo », « Granularité », « Plancher Monte-Carlo », « Calibration des p-values Monte-Carlo », « P-value de famille », « P-value asymptotique », « P non simulée », « Approximation à n fini », « P-value retenue », « Statistique Monte-Carlo », « Grandeur rivée », « Statistique dégénérée », « P-value Monte-Carlo conditionnelle à la définition de la statistique ».

**Non lu** : la partie A de `actuary-1-textes-686-730.md` (#686, hors de D-167, D-178 et D-179) ; les autres entrées de `CONTEXT.md` ; le reste de ce que le premier rapport disait non lu (PDF, `tests/tableau_p_values_et_lois.R`, corps des scripts `scripts-actuary/`, avis `actuary-1` à `-5` et `-9` à `-12` de C2-2 hors passages cités).

**Vérifications par commande** (lecture du dépôt, sans R) : décompte des mentions « sans script versionné » par recherche sur plusieurs lignes, et rubrique où tombe chacune, aux deux commits `4c5423d2` et `f6c08ce5` (script Python sur `git show`, sortie reprise à AP-3).

## 2. Ce qui change dans le premier rapport

### 2.1 Verdicts

| D-n | Premier verdict | Après complément |
|---|---|---|
| D-7 | confirmée, liée à AP-2 | **confirmée sur le fond, → AP-3 pour sa mise au document** : le chiffre qui la fonde a été placé dans une rubrique 7, contre la règle de traçabilité que le document énonce lui-même. |
| D-113 | → AP-2 | **→ AP-2 et AP-3**. |
| D-1, D-13, D-18, D-20, D-21 | confirmées | **confirmées**, les trois tableaux relus ligne à ligne : chaque hausse de p de `tableau-712.md` égale le nombre d'égalités retrouvées (2 × 4/1000, 2 × 1/1000, 62/1000) ; 17 graines sur 21 changent, toutes en hausse, 3 franchissent 0,05 ; les textes de `tableau-715.md` sont ceux du code. |
| D-167 | confirmée, avec m-4 | **confirmée ; m-4 retiré** (§ 4). |
| D-178, D-179 | confirmées | **confirmées**, avis lus : le texte 1 de la dispersion-niveau a été corrigé sur constat d'`audit` puis relu par une consultation qui n'en était pas l'auteur ; la règle (4.17) borne bien le taux à 0,10 sur les tirages, et le taux hors échantillon atteint 10,07 % sur un jeu, d'où « est construite pour ». |
| Les 30 autres | — | **inchangés**. |

Décompte inchangé : 38 confirmées, 2 renvoyées.

### 2.2 AP-1 (Mann-Kendall au-delà de 8 années) : maintenu, trois précisions

Nature et importance inchangées (décision à reconfirmer, normale). Trois faits lus dans le complément :

1. **Le tableau visé de #714 ne montre que des volumes constants.** Les cinq lignes changées de `tableau-714.md`, § 1, sont titrées « volumes constants » ; le seul cas à volumes variables du tableau (« T = 13, volumes variables », § 3) est un témoin inchangé. La ligne du visa (feuille de route, § 4, E-28/12 (visa de #714)) dit « quand les conditions d'exactitude sont réunies ». À volumes constants, π̂ est constant sans estimation et la p exacte est sans réserve ; le régime que vise AP-1 (δ̂ = 1 à volumes variables) n'a donc été montré au mainteneur dans aucune ligne. La réserve figurait dans l'avis d'`actuary` (`actuary-6-visa-713-714.md`, § 4), non dans ses « textes pour la séance ». *Vérifié*, lecture.
2. **Le document déclare déjà des dépassements du même ordre à T = 8.** `sec:t8`, l. 8917-8927 : au bord δ̂ = 1, Breusch-Pagan studentisé rejette dans 0,128 des réplications au seuil 0,10, et « l'utilisateur […] lit, pour ces lignes, une fréquence de fausse alerte de l'ordre de 0,12 à 0,13 ». Pour Mann-Kendall, le même alinéa écrit « environ 0,10 […] pour une taille de 0,0610 » (l. 8884-8886). L'indication de 0,150 à T = 13 est donc de la famille des limites que le document assume ; ce qui manque est de la dire, et de la mesurer proprement.
3. **Deux lignes de tableau à préciser** (m-7) : après #714, la ligne de Mann-Kendall du tableau 1 donne « T ≤ 49 » et, dans la même ligne, « niveau sachant π̂ constant mesuré en section […] », mesure faite à T = 8 seulement.

Avis inchangé : solution 1.

### 2.3 AP-2 (chiffres sans script relançable) : maintenu, chiffres rectifiés, complété par AP-3

- **Rectification.** Le premier rapport donnait 3 puis 6 mentions « sans script versionné », par une recherche ligne à ligne. Sur plusieurs lignes, le décompte est de **7 à `4c5423d2` et 10 à `f6c08ce5`** ; la hausse reste de 3 (l. 13030, 19702 et 20669 à `f6c08ce5`).
- **Fait nouveau** : le document ne se borne pas à n'avoir aucune règle, il en énonce une pour les rubriques 7, que C2-2 enfreint. C'est AP-3.

## 3. Constat nouveau

### AP-3 — Le document affirme que chaque chiffre d'une rubrique 7 a une source exécutable ; c'est faux depuis C2-2 pour une fiche

- **Nature** : défaut, **majeur** (affirmation fausse du document sur sa propre traçabilité, introduite dans l'intervalle ; portée étroite : une fiche).
- **Importance** : normale.
- **Objet** : `docs/latex/doc_tests_usp.tex`, l. 10342-10344 contre l. 19698-19703 ; décisions D-7 et D-113.

**Constat et preuve.**

1. *Vérifié*, lecture. Le tableau de traçabilité s'ouvre ainsi (l. 10342-10344) : « Chaque valeur chiffrée d'une rubrique 7 (p-value minimale, plancher, puissance approchée, taux ou puissance mesurés) a sa source exécutable : une fonction du moteur, ou un script hors CI de `tests/` dont la sortie est versionnée dans `docs/tableaux/`. »
2. *Vérifié*, lecture. La rubrique 7 de la fiche `mw:m3cor` (corrélation entre années de développement), paragraphe « Pertinence à T = 8 », porte depuis C2-2 : « ($B = 999$, 24 graines, constat de simulation sans script versionné), la baisse à 0,10 est de 0,0005 en moyenne et d'au plus 0,002 selon la graine » (l. 19702).
3. *Vérifié par commande.* Pour chaque mention « sans script versionné », la rubrique la plus proche en amont, aux deux commits :

```
4c5423d2
  l.11518  rubrique=Hzero  fiche:student-pente
  l.13403  rubrique=Stat  fiche:anscombe-glynn-aplatissement
  l.13774  rubrique=Usage  fiche:suites-wald-wolfowitz
  l.14032  rubrique=Usage  fiche:foc
  l.14497  rubrique=Usage  fiche:suites-ratios-bruts
  l.15608  rubrique=Pval  fiche:multi-demarrages
  l.17950  rubrique=Usage  mw:m1c
f6c08ce5
  l.11823  rubrique=Hzero  fiche:student-pente
  l.13030  rubrique=Usage  fiche:position-delta
  l.13717  rubrique=Stat  fiche:anscombe-glynn-aplatissement
  l.14115  rubrique=Usage  fiche:suites-wald-wolfowitz
  l.14377  rubrique=Usage  fiche:foc
  l.14842  rubrique=Usage  fiche:suites-ratios-bruts
  l.15952  rubrique=Pval  fiche:multi-demarrages
  l.18311  rubrique=Usage  mw:m1c
  l.19702  rubrique=Pertinence  mw:m3cor
  l.20669  rubrique=None  (section) \section{Lecture conjointe des tests (p-values de famille)}
```

   Avant l'intervalle, aucune de ces mentions n'était dans une rubrique 7 (`\Pertinence`) : la phrase du point 1 était tenue. Une l'est depuis C2-2.
4. *Vérifié*, lecture. La ligne « M3, corrélation entre colonnes » du tableau de traçabilité (l. 10796) ne cite, pour cette fiche, que `tests/calibration_mc_mw_t8.R`, `tests/puissance_mw_t8.R` et leurs deux sorties : rien pour la mesure de l'effet de la tolérance.
5. Les scripts de cette mesure sont versés (`docs/revues/20261228-c2-2-p-values-et-lois/scripts-actuary/` : `ana.R`, `scan2.R`, `m3b.R`), « tels qu'exécutés », avec des chemins de session ; ils ne sont ni sous `tests/`, ni relançables, et leur sortie n'est pas dans `docs/tableaux/`. *Non vérifié* : les deux chiffres eux-mêmes.

**Ce que cela change.** Aucun résultat. Pour le dossier : la phrase de traçabilité, que le lecteur de l'ACPR peut éprouver fiche par fiche, a un contre-exemple, et ce contre-exemple porte le chiffre qui justifie de ne pas remesurer les niveaux Merz-Wüthrich (D-7).

**Solutions.**

1. **Sortir les deux chiffres de la rubrique 7.** Ils sont déjà annoncés à `sec:calib-mc-mw`, hors fiche ; la rubrique 7 garde une phrase sans chiffre et le renvoi. La phrase de traçabilité redevient vraie sans script nouveau. Coût : un rappel borné de `docwriter`.
2. **Donner à la mesure sa source exécutable** : un script sous `tests/`, une sortie sous `docs/tableaux/`, une ligne au tableau de traçabilité. La phrase redevient vraie et D-7 est fondée sur un chiffre qui se remesure. Coût : une demi-journée de `coder`, puis `docwriter`.
3. **Affaiblir la phrase** (« sauf mention contraire »). Coût minimal ; la règle de traçabilité des rubriques 7 cesse d'être une règle.
4. **Attendre le gel**, si la relance de #677 remesure les niveaux Merz-Wüthrich avec le comptage courant : le passage disparaît alors avec la réserve de D-7 (question 2 du premier rapport). D'ici là le défaut reste.

**Avis du relecteur.** Solution 1 dès que `docwriter` repasse, solution 2 si D-7 doit durer au-delà du gel. Écarter la solution 3.

## 4. Défauts mineurs : ce qui change

- **m-4 retiré.** « À T = 8, les lois asymptotiques sont peu fiables » (`app.R:679`) reprend le repère que le moteur imprime lui-même (`R/engine.R:13530`, « T = %d : lois asymptotiques peu fiables. ») et que le document décrit (`doc_tests_usp.tex:5593`). La formule est antérieure à l'intervalle et cohérente d'un bout à l'autre ; l'avis de C2-4 l'avait vérifiée contre ce repère.
- **m-7 (nouveau)** — `docs/latex/doc_tests_usp.tex:9203-9206` (tableau 1, ligne de Mann-Kendall) : « T ≤ 49 » et « niveau sachant π̂ constant mesuré en section […] » dans la même ligne, sans dire que la mesure est à T = 8 ; même voisinage au tableau 2, l. 9697. Lié à AP-1.
- **m-6 (premier rapport)** : absorbé par AP-3 pour la l. 19702 ; il reste pour la l. 20669.
- m-1, m-2, m-3 et m-5 : inchangés.

Total après complément : 6 défauts mineurs (m-1, m-2, m-3, m-5, m-6, m-7).

## 5. Questions pour un autre relecteur : ce qui change

- **Question 5 (à `app-review`) retirée.** `CONTEXT.md`, entrée « Test retenu », l. 118 : une ligne non retenue est « un test exclu, restitué en annexe du rapport figé avec son verdict et le motif de son exclusion » ; l'avis `actuary-1-aide-724.md` l'a vérifié (« l'annexe du rapport liste les tests exclus », « l'export CSV garde tout »).
- Questions 1 à 4 : inchangées. La question 2 (portée de la relance de #677 sur les niveaux Merz-Wüthrich) commande désormais aussi la solution 4 d'AP-3.

## 6. Retour

- **Statut** : `complet` pour le complément demandé ; avec lui, les lectures du lot sont complètes, hors ce que le § 1 dit non lu.
- **Résultat** : aucun verdict renversé ; AP-1 et AP-2 maintenus et précisés ; **un constat nouveau, AP-3 (défaut, majeur, importance normale)** ; un mineur retiré (m-4), un ajouté (m-7) ; une question retirée.
- **Preuves**
  - *Vérifiées* : lectures citées par `fichier:ligne` ; décompte et localisation des mentions par commande, sortie au § 3.
  - *Hypothèses* : aucune nouvelle.
  - *Non vérifié* : les deux chiffres de la l. 19702 ; la portée de la relance de #677.
- **Informations manquantes** : aucune.
- **Décisions non résolues** (mainteneur) : AP-1, AP-2, AP-3.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : inchangés (validité au-delà de T = 8 sans simulation versionnée, AP-1). Aucun désaccord avec `audit` ni avec un ADR ; aucun changement de résultat.
- **Constats hors périmètre** : aucun. Critère de l'ADR 0018 pour AP-3 : E5 par extension (le document dit de lui-même ce qui n'est plus vrai), à apprécier par la session ; pour m-7 : aucun.
- **Prochaine action recommandée** : soumettre AP-3 avec AP-2 (même sujet, une question chacun) ; faire connaître à `architect` le point 3 d'AP-3, qui touche son verdict sur D-113.
