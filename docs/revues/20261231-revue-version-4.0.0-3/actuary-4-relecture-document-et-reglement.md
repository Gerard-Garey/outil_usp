# Relecture de fond : trapèze, calibration, notations, péréquation et lectures réglementaires (C3, C1)

*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « trapèze, calibration, notations, péréquation et lectures réglementaires (C3, C1) », le 31/12/2026.*

Consultation neuve : plusieurs décisions du lot ont été prises par la même fiche d'agent. Elles sont examinées ici sur leurs mérites, par relecture des sources et par mesures refaites. Rien n'a été écrit dans le dépôt ni sur GitHub.

**En bref.** 22 décisions : 21 confirmées, 1 renvoyée à un constat (AD-1, décision à reconfirmer, importance normale). Aucun défaut bloquant ni majeur. La requalification de l'alignement du trapèze (D-93 à D-95), dont la preuve n'était pas versionnée, est confirmée par deux mesures refaites ici : l'une sur le fichier brut versé de la mesure d'origine (M1), l'autre au moteur courant (M2). 6 défauts mineurs.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- `docs/revues/20261231-revue-version-4.0.0-3/brief-commun-etape-4.md`.
- Diff du `.tex` de C3, `git diff 847ddff7..f6c08ce5 -- docs/latex/doc_tests_usp.tex` (1 102 lignes).
- `docs/latex/doc_tests_usp.tex` à `f6c08ce5` : `sec:segments` (l. 2634-3295), `sec:notations` (l. 4185-4993), `sec:boot-mw` (l. 7161-7622), `sec:t8` (l. 8866-9056), `sec:base-residus` (l. 10803-11301), `sec:trapeze-niveau` avec la sous-section qui le porte (l. 17257-17414), `sec:calibration-mc` (l. 21038-21621).
- Diff `847ddff7..f6c08ce5` des ADR 0001, 0005 et 0024, de `CONTEXT.md` et de `docs/exigences.md` ; dans l'ADR 0005, l'annotation du 25/11/2026 en entier (« Ce qui est établi », « Décision », « Conséquences »).
- `docs/latex/CONVENTIONS.md`, E11 (l. 200-204).
- `docs/revues/20261231-c3-textes-et-document/audit-1-issue-691.md`.
- Corps des issues #676 et #677 (`gh api`, lecture seule, états du 31/12/2026 16:19 UTC et du 27/12/2026).
- `docs/revues/20261226-revue-version-4.0.0-2/etat-final-revue-de-version.md`, rubriques 3 à 5 (CV-1 à CV-55, mineurs, audit).

**En partie**
- `docs/revue-de-version.md` : rubrique 1 ; rubrique 2, les 22 lignes du lot.
- `docs/revues/20261231-revue-version-4.0.0-3/actuary-1-inventaire.md` : lignes A-77 à A-101, § 3 (signalements) et § 4.
- `tests/unitaires/test_merz_wuthrich_trapeze.R` : l. 60-100, 725-800 et 820-900 (outils `tz_avec()`, `tz_reduction()`, bloc #691).
- `R/engine.R` : l. 17540-17700 (`.mw_simuler_triangle_etat()`, `.mw_tirer_triangle_valide()`).
- `docs/revues/20261123-a2-creneau/actuary-1-protocole-612.md` : critères K0 à K4 et règles R0 à R-V0 (l. 157-190).
- Dossier C3 : `regulatory-1-relecture-du-diff.md` (§ 1 et R-1), `actuary-1-avis-amont.md` (§ 2.2), `actuary-2-validation-du-diff.md` (R1), `actuary-4-relecture-du-rappel.md` (verdict et § 1).
- `app.R`, l. 1240-1275 (aide de saisie).
- Règlement délégué (UE) 2015/35, consolidation du 14.11.2024 (fichier à la racine), texte seul, sans formule : articles 19, 149 (§ 3 à 5), 218 (§ 1), 219 (§ 1) ; annexe XVII, B(1), B(2)(a) à (c), C(1), C(2), D(1), D(2).
- `docs/tableaux/20261018-issue229-p-conditionnelle-regime.md`, tableau T1 bis (lignes V1 et V3b des régimes de bord).
- Fichiers de valeurs brutes relus par calcul : `20261123-issue612-simulation-jm1-trapeze-brut.tsv`, `20261026-` et `20261226-issue297-calibration-famille-ln-brut.tsv`.
- Références `tests/reference/premium.rds`, `premium_interieur.rds`, `reserve1.rds` (table des tests, par `engine_table_tests()`).

**Non lu**
- Règlement d'exécution (UE) 2015/498 et code des assurances, art. R. 352-5 : absents de la racine ; EUR-Lex a rendu une page vide à la présente session (un essai, 31/12/2026). Les deux citations ajoutées à `sec:segments` ne sont donc **pas relues par moi** (voir D-108).
- Consolidation du 30.1.2027 et PDF du JOUE : non ouverts ; l'identité des articles 19, 149 et 218 à 220 entre les deux consolidations est reprise de `regulatory-1-relecture-du-diff.md`, § 1.
- Dossier C3 : `actuary-3-relecture-de-la-reprise.md`, `architect-1-plan.md`, `architect-2-adr-et-contexte.md`, `audit-2-revue-finale.md`, `docwriter-1` à `-3`, `README.md`.
- Fichier de puissance de #229 (`20261010-issue229-p-conditionnelle-puissance.md`) et tableau T5 de la calibration : chiffres repris, non recomptés.
- Commentaires de #676 (protocole du 26/12/2026) ; Mack (1994), annexe G.

### 1.2 Mesures refaites (commandes et sorties)

Toutes sous `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`, md5 de `R/engine.R` : `628769146d46e15757a2a46365c1a0d4`. Scripts hors dépôt, dans `/tmp/claude-0/s/250433500012/scratchpad/lot-ad/` (`k2b.py`, `alignement_q1.R`, `refs.R`) ; le script R de la mesure M2 est reproduit en annexe.

**M1. Fichier brut de la mesure du trapèze** (`python3 k2b.py docs/tableaux/20261123-issue612-simulation-jm1-trapeze-brut.tsv`, sans moteur). Paires (loi, triangle) du carré 8 × 8 et du 8 × 7 sous V2 : 4 000.
- `cumuls_retires` vaut 0 pour les 4 000 carrés, et pour les 8 000 lignes du 8 × 7 (V0 et V2).
- Les 13 statistiques observées sont identiques, au caractère près, dans les 4 000 paires (écart absolu maximal 0 pour chaque clé).
- Pente relative, décisions discordantes (8 × 7 seul / carré seul), McNemar exact bilatéral : à 0,05, loi N 13 / 12 (p = 1,00), loi E 19 / 9 (p = 0,087) ; par quartile de r, N et E réunis (bornes 0,0287 ; 0,224 ; 1,408) : 14 / 1 (p = 0,0010), 4 / 9, 5 / 4, 9 / 7. À 0,10, mêmes quartiles : 6 / 7, 14 / 6, 7 / 8, 7 / 6.
- Toutes clés réunies : 205 / 211 à 0,05 et 334 / 338 à 0,10.
- Écart standardisé des deux p de Monte-Carlo, (p₈ₓ₇ − p₈ₓ₈) / √(2 p (1 − p) / 999), sur les 4 000 paires : écart-type de 0,97 à 1,02 pour neuf statistiques (1 est la valeur attendue de deux estimations indépendantes d'une même p unilatérale), moyennes de −0,015 à +0,032 ; écart-type d'environ 2,2 pour les quatre autres, dont la pente relative, comme l'attend une p bilatérale, de variance plus grande. Pente relative : moyenne −0,074 (t = −2,10, sans correction sur treize clés), −0,127 dans le premier quartile (t = −1,86).

**M2. Identité à tirages alignés, moteur courant, triangles à faible r** (`Rscript alignement_q1.R`, 80,6 s). 153 triangles 8 × 8 tirés sous le modèle de Mack ajusté au triangle de contrôle (erreurs gaussiennes, graine 31122026), 35 retenus à r ≤ 0,0287 (r de 6,4·10⁻⁵ à 0,0228), comparés par `tz_reduction()` du test unitaire (B = 99) :

```
garde et substitution tenues : 35 / 35
triangle retire (carre, trapeze) : 0 / 35
13 statistiques observees identical() : 35 / 35
13 statistiques x 99 replications identical() : 35 / 35
13 p_mc identical() : 35 / 35
```

**M3. Tableau T1 bis de #229, régimes de bord** (extraction par script des lignes V1 et V3b). J2, bord 1 (n = 722), seuil 0,10 : Mann-Kendall 0,0305 → 0,0803 ; Breusch-Pagan studentisé 0,1205 → 0,0554 ; Goldfeld-Quandt 0,0720 → 0,1011 ; moyenne des huit statistiques (Breusch-Pagan deux formes, Goldfeld-Quandt, Brown-Forsythe, Grubbs deux bases, D'Agostino, Jarque-Bera) 0,0987 → 0,0731. J1, bord 1 (n = 995) : Breusch-Pagan studentisé 0,1276 → 0,1095.

**M4. Seconde exécution de la calibration** (deux fichiers bruts de `issue297`). 4 000 lignes de part et d'autre ; 192 colonnes communes, aucune différente ; quatre colonnes propres à la seconde, toutes de Bartels. p de Monte-Carlo de Bartels sous 0,10 et 0,05 : J1 205 et 91 sur 2 000 (0,1025 ; 0,0455) ; J2 207 et 103 (0,1035 ; 0,0515) ; J2 au bord 1, 86 et 45 sur 722 (0,1191 ; 0,0623). Corrélation des p de J1 et de J2 : 0,831 ; rejets communs à 0,10 : 150.

**M5. Excès de la pente relative sur le témoin, V2** (même fichier brut que M1 ; excès = (V2 seul − témoin seul) / 2 000). 8 × 6 : N à 0,10, +0,0080 (28 / 12 ; taux 0,1075) ; E à 0,10, +0,0065 (25 / 12 ; taux 0,1125) ; E à 0,05, +0,0055 (17 / 6) ; N à 0,05, −0,0015 (11 / 14). 8 × 7 : à 0,05, +0,0080 (N) et +0,0175 (E), taux 0,0605 sous les deux lois ; à 0,10, +0,0140 et +0,0170. 8 × 5 : de −0,0045 à +0,0010.

**M6. Références** (`Rscript refs.R`). `premium` : 54 lignes ; p retenue de Monte-Carlo 13, exacte 5 (dont une par permutation), aucune autre ; 35 diagnostics et 1 ligne non applicable sans p retenue. Famille D. : six lignes de type test (Shapiro-Wilk, Shapiro-Francia, Anderson-Darling, Lilliefors, Jarque-Bera, D'Agostino). Famille E. : Durbin-Watson, Ljung-Box au retard 2 et suites, de type test. Lignes sur ratios bruts : cinq diagnostics sans p retenue. `premium_interieur` : aucune p asymptotique retenue ; une p « sous le modèle auxiliaire pondéré » (TOST), hors des lignes doublées.

### 1.3 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-93 | confirmée | La propriété découle du code (`R/engine.R:17597-17633` : colonnes tirées dans l'ordre, dernière cellule du carré tirée la dernière, retour au premier cumul invalide) ; elle tient dans M1 (4 000 paires) et M2 (35 triangles). Sans K2, la règle R-V2′ du protocole (`actuary-1-protocole-612.md:179`) recommandait encore V2 ; K1, K2′, K3 et K4 restent des mesures. La décision du 25/11 n'a pas à être rouverte. |
| D-94 | confirmée | La condition est exactement celle qu'impose le retour anticipé de `.mw_simuler_triangle_etat()` ; `cumuls_retires` = 0 sur les 4 000 carrés (M1) ; les exclusions (MSEP, σ_USP, `sigma_boot`, intervalle, `estim` et `detail` de M6) sont justes (`audit-1-issue-691.md`). |
| D-95 | confirmée (mineur m-1) | 14 / 1 recompté (p = 0,0010, soit 0,008 après correction sur huit comparaisons). L'identité de loi étant établie sans aléa (M1 : statistiques observées identiques, aucun retirage ; M2 : réplications identiques), l'écart ne peut venir que des tirages ; le même quartile donne 6 / 7 à 0,10 et l'ensemble des clés 205 / 211. La preuve citée par l'ADR n'est pas versionnée, mais elle se remplace par M1, refaisable sur un fichier versé. |
| D-96 | confirmée | Valeurs recomptées (M5), identiques à celles de `sec:trapeze-niveau` ; l'absence de correction de multiplicité est écrite (l. 17359). |
| D-97 | confirmée | Le motif écrit en `sec:t8` (l. 8890-8901) est exact contre T1 bis (M3), et il donne aussi le cas contraire de J1. La règle elle-même est CV-1 (maintenue le 26/12) : aucun fait nouveau. Perte de puissance (52 baisses) : reprise, non recomptée. |
| D-98 | confirmée | Critère lu dans le corps de #676. Il exécute CV-1 (« mesure de la solution 3 programmée avec #676 ») et ne rouvre pas Q-2 : la question est reposée après la mesure, avec niveau et puissance, critère fixé avant l'exécution. Voir m-2. |
| D-99 | confirmée | Identité des 192 colonnes communes sur 4 000 jeux recomptée (M4). Le document dit ce que cette identité prouve et ce qu'elle ne prouve pas (l. 21217-21219, 20689-20692). Voir « Informations manquantes ». |
| D-100 | confirmée | Taux, corrélation et rejets communs recomptés (M4). Ne pas réunir J1 et J2 est juste (innovations partagées). Attribution au tri par régime : appuyée par la p exacte du plan II (l. 10987-10988, lu) et par le tableau T5 (non relu). |
| D-101 | confirmée | Décision CV-47. Arithmétique cohérente : poids 5, 4, 3, 2 puis 1 ; (14 × 0,359 − 1) / 15 = 0,268, la paire à deux facteurs valant −1. Formule (G5) non relue ici. |
| D-102 | confirmée | Conforme aux références (M6) et à `sec:base-residus` (l. 10863-10931) : exacte à π̂ constant seulement, Monte-Carlo sinon, aucune p asymptotique retenue sur les lignes des deux bases. |
| D-103 | confirmée | Décision CV-33, correction remise (#735). La phrase de l'index (l. 1836-1838) dit la cause et la portée. « Ni affiché ni lu par un autre calcul » : non vérifié par moi (décision partagée avec `audit`). |
| D-104 | confirmée | `ks.test()` sans argument `exact` passe à la loi limite quand n₁ n₂ ≥ 10 000, soit T ≥ 200 pour deux groupes égaux ; la ligne est un diagnostic par décision ; sans effet à T = 8. |
| D-105 | confirmée | Argument vérifié : à δ = 1, sous la factorisation séquentielle, la loi de r_t sachant le passé est fixe, donc les r_t sont i.i.d. ; le classement par le régime et la loi de référence de Monte-Carlo lisent les volumes. Dire le niveau « non mesuré » est plus prudent, et exact. |
| D-106 | confirmée | C(1)(a) et C(1)(b) lus dans la consolidation : y_t et x_{t+1} partagent la provision de clôture des sinistres à payer à l'ouverture ; ce terme est nul si tous sont éteints dans l'exercice. « En général » est le mot juste. |
| D-107 | confirmée | M6 : six tests de normalité de type test dans la famille D., suites et Ljung-Box à côté de Durbin-Watson dans la famille E. Le titre n'est donc pas une règle générale ; les trois alternatives nommées sont celles des décisions prises. |
| D-108 | confirmée, sources non relues par moi | Art. 149 (§ 3 et 5) et 218 (§ 1, c)) lus : le raisonnement est décrit exactement, donné pour un raisonnement, avec son objection, et « sans l'énoncer ni la trancher ». Les citations du règlement 2015/498, art. 6, a), et de l'art. R. 352-5 (V) n'ont pas pu être relues ici. |
| D-109 | confirmée | B(2)(a), C(2)(a), D(2)(a), art. 19, § 2, b), et art. 219, § 1, a), lus : la première exigence applique ces textes sous une forme stricte propre à l'outil, ce qui est écrit. L'exercice mêlé de la réserve n° 1 découle de C(1) ; la réduction du triangle est cohérente avec D(2)(b) à (e). |
| D-110 | → AD-1 | |
| D-115 | confirmée | Aucun résultat n'en dépend. Conséquence à tenir au gel : toutes les sources le même jour, dont le règlement 2015/2013, dont les deux valeurs entrent dans σ_USP en XIV-1. EUR-Lex n'a pas été lisible depuis la présente session : le recours au mainteneur ou à une session enfant, prévu par la règle, sera nécessaire. |
| D-116 | confirmée | Critère cohérent. Pour le règlement 2015/2013, le document dit « l'outil ne connaît ni acte qui modifie » (l. 2951), sans constater d'état daté : l'ancrage au premier déplacement de la date est suffisant. |
| D-173 | confirmée | `app.R:1257-1266` lu contre B(1)(a) et C(1)(a) : « non réestimée depuis » est marquée comme lecture de l'outil ; l'exclusion des sinistres survenus pendant l'exercice est la lettre de C(1)(a) (« sinistres qui étaient à payer en début d'exercice »). |
| D-174 | confirmée | La qualification ne porte que sur B(1)(a), à raison. Ne pas rappeler dans une aide de saisie les autres exigences (dépenses, catastrophes, réassurance) est un choix de place, sans effet sur un calcul. |

## 2. Constats de version

### AD-1 — Péréquation, réserve n° 2 : une limite connue est écrite dans l'ADR, pas dans le document

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-110 ; ADR 0024, « Limites connues » (ajout du 31/12/2026, #705) ; `docs/latex/doc_tests_usp.tex`, `sec:segments`, l. 2955-2984.
- **Constat et preuve.**
  - L'ADR 0024 porte depuis le 31/12 : « Réserve n° 2 : la forme sous laquelle les effets du système entrent dans le triangle n'est pas examinée. Les répartir par année de développement peut contredire D(2)(h) : c'est une hypothèse d'`actuary` (25/12/2026, D-3), ni vérifiée ni levée. » *Vérifié* (`git diff 847ddff7..f6c08ce5 -- docs/adr/0024-*.md`).
  - Le document demande, pour les trois méthodes, que « les montants [soient] pris après effets du système de péréquation » (l. 2964-2965). Pour la réserve n° 2, il ne décrit que la réduction du triangle (l. 2970-2974). *Vérifié* : lecture entière de `sec:segments` ; aucune occurrence de « D(2)(h) » entre les lignes 2850 et 3020 ; aucune occurrence de « péréquation » dans la spécification de la méthode (l. 16800-17420).
  - D(2)(h) demande des années d'accident indépendantes, des incréments indépendants, et une espérance et une variance du cumulé proportionnelles au cumulé précédent. *Vérifié* (consolidation du 14.11.2024, annexe XVII, D(2)(h), i. à iv.).
  - Que des flux de péréquation réglés par exercice et répartis dans un triangle de paiements cumulés créent un effet commun aux années d'accident reste une *hypothèse*. Rien n'a été lu sur le calendrier de règlement du système désigné.
- **Ce que cela change.** σ_USP est rendu en réserve n° 2 pour une activité déclarée entièrement soumise (0,0271779 sur le triangle de contrôle, l. 2998-2999). L'entreprise applique une exigence de l'outil dont la mise en œuvre dans un triangle n'a pas été examinée, et le document qui accompagne le dossier ne le dit pas. Aucun chiffre ne change. Le cas n'intéresse qu'une entreprise soumise au système néerlandais.
- **Solutions.**
  1. *Maintenir* : limite dans l'ADR seul. Coût nul. Le lecteur du dossier ne la voit pas.
  2. *Écrire la limite au document* : une phrase en `sec:segments`, à la suite de la réduction du triangle (ce qui n'est pas examiné ; ce que l'entreprise documente, art. 219, § 1, e), ii)). Un passage de `docwriter`, relu par `regulatory`. Aucun résultat changé.
  3. *Instruire la question* : lecture par `regulatory` du fonctionnement du système désigné, puis avis d'`actuary` sur D(2)(h). Coût : sources extérieures à trouver et à verser ; issue incertaine.
  4. *Refuser la réserve n° 2 pour une activité entièrement soumise tant que la question n'est pas instruite*. Un σ_USP rendu devient un refus : changement de résultat, visa, et retour sur la décision CV-10 pour cette méthode.
- **Avis du relecteur.** Solution 2. La limite est connue et déjà rédigée ; sa place est le document, puisque c'est lui que lit l'autorité. La solution 3 peut suivre sans presser, par une issue. La solution 4 est disproportionnée : les tests M1 à M3 s'appliquent au triangle fourni, et l'hypothèse n'est pas établie.

## 3. Défauts mineurs

- **m-1.** `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md`, annotation du 31/12/2026, « Ce qui se lit autrement » : la relecture du premier quartile s'appuie sur « 66 triangles […] sans script versionné ». Deux faits refaisables sur le fichier brut versé suffisent et pourraient être cités à sa place : statistiques observées identiques dans les 4 000 paires, et `cumuls_retires` nul (M1). L'ADR ne donne pas non plus la p de l'écart (0,0010), qui fait comprendre pourquoi il avait été jugé significatif.
- **m-2.** Issue #676, premier critère d'acceptation : « à volumes non prédéterminés ». L'objet de la mesure est le niveau quand les volumes sont prédéterminés (`CONTEXT.md`, « Volumes prédéterminés ») ; le mot « non » paraît de trop. *Non vérifié* contre le protocole posé en commentaire le 26/12.
- **m-3.** `docs/latex/doc_tests_usp.tex:8899-8901` : « où l'écart de la p-value exacte […] est libéral ». L'écart est libéral par rapport à la taille exacte (0,0610), non par rapport au seuil nominal : le taux y est « au voisinage du seuil nominal 0,10 » (l. 11044-11045). Une incise lèverait l'équivoque.
- **m-4.** `docs/latex/doc_tests_usp.tex:21389-21391` et `21450-21452` : « V3b y devient conservatrice » et « V3b et V3a, conservatrices aux bords, sont écartées » ne disent pas que le constat vient de J2 et de J3. Sur J1, au bord 1, la p conditionnelle rapproche du seuil la famille d'hétéroscédasticité (M3 ; `sec:t8` le dit pour Breusch-Pagan, l. 8899). À aligner quand la p retenue au bord sera reposée (#676).
- **m-5.** `tests/unitaires/test_merz_wuthrich_trapeze.R`, commentaire du bloc #691 : il ne dit pas que `estim` et `detail` de deux lignes M6 sortent de la propriété, ce que le document dit (l. 7276-7277). Mineur déjà relevé par `audit-1-issue-691.md`, resté facultatif.
- **m-6.** `docs/latex/doc_tests_usp.tex:2896-2906` : les deux citations ajoutées reposent, pour l'art. R. 352-5 (V), sur un texte que `regulatory` n'a pas pu rouvrir le 31/12 (HTTP 403, `regulatory-1-relecture-du-diff.md`, § 1) et que je n'ai pas pu lire non plus. La citation reprend celle de `sec:biblio`, datée par `\dateconsultation`. À relire au gel avec les autres sources d'E11, sans attendre la remise.

## 4. Questions pour un autre relecteur

- **`regulatory`** (D-108, D-110) : relire en source le règlement d'exécution 2015/498, art. 6, a), et l'art. R. 352-5 (V), cités à `doc_tests_usp.tex:2896-2901`, que je n'ai pas pu ouvrir. Pour AD-1 : le règlement d'exécution 2015/2013 ou l'art. 149, § 2, disent-ils sous quelle forme les effets du système entrent dans des paiements cumulés par année d'accident et de développement ?
- **`architect`** (mesures sans script versionné, A-97, hors de mon lot) : la preuve de D-95 est un cas où un fichier brut versé rend le script non versionné inutile (M1). Les trois scripts de la présente consultation sont dans `/tmp/claude-0/s/250433500012/scratchpad/lot-ad/`, hors dépôt ; à la session de dire s'ils se versent avec ce rapport.
- **`audit`** (étape 7, non instruit) : `R/engine.R:15317-15319` (et `tests/unitaires/test_merz_wuthrich_trapeze.R:893`), constante `MW_USAGE_SIGMA` du carré, élément `sigma_residus` : « sigma_(J-1) estime directement : residus de Mack et tests ». Texte antérieur à l'intervalle relu. Un carré n'a qu'un facteur dans sa dernière colonne, donc ni estimateur direct ni résidu. La légende est-elle affichée telle quelle pour un carré ?

## 5. Retour

- **Statut** : `complet` pour 21 décisions sur 22 ; `partiel` pour D-108, dont deux sources n'ont pas pu être relues.
- **Résultat** : 21 décisions confirmées, 1 renvoyée (AD-1, décision à reconfirmer, importance normale) ; 6 défauts mineurs ; aucun défaut bloquant ni majeur.
- **Preuves**
  - *Vérifié par mesure exécutée* : M1 à M6 (§ 1.2).
  - *Vérifié par lecture de la source* : articles 19, 149, 218 et 219 et annexe XVII, B(1), B(2), C(1), C(2), D(1), D(2), consolidation du 14.11.2024 ; `R/engine.R:17597-17633` ; ADR 0001, 0005 et 0024 ; corps de #676 et #677 ; `app.R:1257-1266`.
  - *Repris, non remesuré* : perte de puissance de la p conditionnelle aux bords (52 baisses) ; tableau T5 de la calibration ; les 66 et 74 triangles de `actuary-1-avis-amont.md` ; identité des deux consolidations sur les articles cités.
  - *Hypothèses* : la formule (G5) de Mack (1994), citée de mémoire ; le mécanisme de AD-1.
- **Informations manquantes**
  - Règlement d'exécution 2015/498 et art. R. 352-5 : non consultables depuis la présente session.
  - Niveau des p-values de Monte-Carlo **au moteur courant** : le document dit que rien n'est établi depuis les corrections de C2-2 (l. 21219, 20691-20692). La relance unique de #677, décidée le 26/12 pour le gel, est donc un préalable à l'étiquette, et son résultat n'est pas connu de la présente relecture. Si une classe de niveau publiée en `sec:calibration-mc` change, le document changera après cette relecture de fond ; le circuit prévu par #677 (`docwriter`, visa d'`actuary`) s'appliquera.
- **Décisions non résolues** : AD-1, au mainteneur.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : aucun changement de résultat ; aucun désaccord avec `audit` ni avec un ADR. Validité à T = 8 qu'aucun résultat exact ni aucune simulation ne tranche : la règle de la p retenue au bord (D-97, D-98), déjà renvoyée à #676, et l'extension de V3h à la réserve n° 1, que le document donne pour une hypothèse. Source non disponible pour D-108 : problème de documentation disponible, non de lecture.
- **Constats hors périmètre** : aucun au-delà des questions du § 4 (critère de tri de l'ADR 0018 : aucun).
- **Prochaine action recommandée** : porter AD-1 en séance ; faire relire les deux sources de D-108 par `regulatory` ; garder la relance de #677 dans les préalables du gel.

## Annexe — script de la mesure M2

Script exécuté, tel quel (`alignement_q1.R`). Il charge `tz_outils.R`, copie sans changement des lignes 731 à 771 de `tests/unitaires/test_merz_wuthrich_trapeze.R` (`tz_avec()` et `tz_reduction()`, jusqu'à la ligne qui précède `local({`). Commande : `LC_ALL=C.UTF-8 Rscript alignement_q1.R /home/user/outil_usp tz_outils.R`.

```r
# Mesure du relecteur (hors depot) : identite carre 8 x 8 / trapeze 8 x 7 a tirages
# alignes, sur des triangles simules a faible r = s2_regle / s2_dir (premier quartile
# du plan de #612 : r <= 0,0287), moteur courant. Outils tz_avec / tz_reduction repris
# tels quels de tests/unitaires/test_merz_wuthrich_trapeze.R (lignes 731-775).
args <- commandArgs(TRUE); racine <- args[1]; outils <- args[2]
setwd(racine)
source("R/charger_moteur.R"); charger_moteur()
cat("md5 R/engine.R :", unname(tools::md5sum("R/engine.R")), "\n")
source(outils)
df <- utils::read.csv("tests/donnees/triangle_mw.csv")
m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; m <- unname(m)
a0 <- mw_ajuster(m); I <- a0$I; J <- a0$J
simuler <- function() {
  tri <- matrix(NA_real_, I + 1, J + 1); tri[, 1] <- m[, 1]
  for (j in 0:(J - 1)) { idx <- 0:(I - j - 1); C <- tri[idx + 1, j + 1]
    tri[idx + 1, j + 2] <- C * a0$f[j + 1] + rnorm(length(idx)) * sqrt(a0$sigma2[j + 1]) * sqrt(C) }
  tri
}
set.seed(31122026)
t0 <- proc.time()[["elapsed"]]; n_tires <- 0L; res <- list()
while (proc.time()[["elapsed"]] - t0 < 80 && length(res) < 40L) {
  tri <- simuler(); n_tires <- n_tires + 1L
  if (any(!is.finite(tri[row(tri) + col(tri) - 2L <= I]) | tri[row(tri) + col(tri) - 2L <= I] <= 0)) next
  at <- tryCatch(mw_ajuster(tri[, 1:J, drop = FALSE]), error = function(e) NULL)
  if (is.null(at)) next
  r <- at$sigma2[at$J] / at$sigma2_Jm1_direct
  if (!is.finite(r) || r > 0.0287) next
  x <- tryCatch(tz_reduction(tri), error = function(e) conditionMessage(e))
  if (is.character(x)) { res[[length(res) + 1L]] <- list(r = r, err = x); next }
  res[[length(res) + 1L]] <- list(r = r, ok = x$ok, ret = c(x$b$cumuls_retires, x$bt$cumuls_retires),
    obs = identical(x$b$stats_obs, x$bt$stats_obs), boot = identical(x$b$stats_boot, x$bt$stats_boot),
    pmc = identical(x$b$p_mc, x$bt$p_mc))
}
cat("triangles tires :", n_tires, " ; retenus (r <= 0,0287) :", length(res), " ; duree :",
    round(proc.time()[["elapsed"]] - t0, 1), "s\n")
err <- vapply(res, function(z) !is.null(z$err), logical(1))
cat("erreurs :", sum(err), "\n"); if (any(err)) print(unique(vapply(res[err], function(z) z$err, "")))
ok <- res[!err]
cat("r : min", signif(min(vapply(ok, function(z) z$r, 0)), 3), " max", signif(max(vapply(ok, function(z) z$r, 0)), 3), "\n")
cat("garde et substitution tenues :", sum(vapply(ok, function(z) all(z$ok[c("garde", "seam")]), logical(1))), "/", length(ok), "\n")
cat("triangle retire (carre, trapeze) :", sum(vapply(ok, function(z) any(z$ret), logical(1))), "/", length(ok), "\n")
cat("13 statistiques observees identical() :", sum(vapply(ok, function(z) z$obs, logical(1))), "/", length(ok), "\n")
cat("13 statistiques x 99 replications identical() :", sum(vapply(ok, function(z) z$boot, logical(1))), "/", length(ok), "\n")
cat("13 p_mc identical() :", sum(vapply(ok, function(z) z$pmc, logical(1))), "/", length(ok), "\n")
```

Le nombre de triangles retenus dépend de la durée accordée (80 s ici : 153 tirés, 35 retenus) ; la graine et l'ordre des tirages sont fixes, de sorte que les premiers triangles retenus sont les mêmes d'une exécution à l'autre.
