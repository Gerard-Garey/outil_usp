*Rédigé par l'agent actuary (IA).* S11, étape 2 : revue périodique de clôture de la phase S (Q-80-8 (a)). La liste des tests a changé avec #48 (Bartels, PR #632). Branche `claude/references-et-cloture`, tête `5c96890`, md5 de `R/engine.R` `16432601f4a6fb292e46e77f1de9e691` (identique à `b8e79d4`). Le travail s'est fait en lecture seule : aucun fichier du dépôt écrit, aucune issue, aucun commentaire. Les scripts de mesure sont dans le scratchpad, hors dépôt.

# Synthèse

- **Q1, liste des tests.** Elle est cohérente et la hiérarchie exacte > Monte-Carlo > p non simulée est respectée sur les trois références relues.
  - **Aucun constat bloquant ni majeur.** Bartels est le membre de E. le plus redondant avec Durbin-Watson sur les plans mesurés. Il reste fondé au titre de l'ADR 0001, qui classe test et diagnostic sur l'atteignabilité.
  - Deux limites déjà déclarées au `.tex` subsistent : calibration de E. et de LC avec Bartels mesurée seulement à R = 300 ; calibration de la ligne Bartels non mesurée.
- **Q2 (a), Bartels contre les suites à taille égale.** C'est maintenant **établi en référence idéalisée** (nouvelle mesure, tests randomisés à taille égale). Le résultat dépend de l'alternative :
  - AR(1) ρ = 0,5 : Bartels est plus puissant, de +0,04 à +0,07 selon la taille ;
  - tendance : pas d'avantage robuste (de −0,002 à +0,05 selon la taille) ;
  - rupture : les suites sont nettement plus puissantes (de +0,13 à +0,23).
  
  Aucune modification n'est justifiée.
- **Q2 (b), effet de sélection par le régime.** Sur la p **exacte** de Bartels, nouvelle mesure, R = 20 000 par modèle, sous deux modèles ajustés : **aucune distorsion libérale détectée**, au plus +0,011 environ.
  - Les suites montrent un effet de sélection **conservateur** détecté : taille conditionnelle 0,0504 contre 0,0571, p = 0,003.
  - La calibration conditionnelle de la p Monte-Carlo V3b de Bartels, et celle des enveloppes de #386, ne sont pas mesurées. Le `.tex` le dit. Aucune campagne dédiée n'est justifiée.
- **Q2 (c), Durbin-Watson en ordre calendaire.** L'avantage oracle ne se limite pas à CAL7 : il tient pour un choc sur chacune des diagonales 3 à 7. Mais il **dépend d'une convention arbitraire d'ordre dans la diagonale**. Une statistique sans convention, Kruskal-Wallis par diagonale calendaire, fait au moins aussi bien dans 3 cellules sur 5. Rien n'est établi sur la procédure du moteur. Ce n'est pas une évolution pour S11. C'est une piste, sans critère ADR 0018.
- **Q3, Bartels (1982) : oui, classe A.** La statistique RVN qu'il définit fonde une p exacte **retenue**, et un verdict, sur 4 des 5 cas lognormaux. Le risque de non-lecture est faible. En revanche, le statut « [NV] » écrit dans Q-80-6 (a) contredit la convention de l'inventaire : celle-ci donne **[P]**, notice Crossref.

---

# 0. Lectures et exécutions

**Lu**
- Fiche « Branche S11 » de `docs/feuille-de-route.md` (l. 5098-5170) et E-29/11.
- `docs/revues/20261128-s10-bartels-enveloppes/` : `synthese.md`, `actuary-lecture-mesure-q-s10-5.md`, `actuary-specification-etape-2.md`, `actuary-fable-q79-3.md`, `actuary-visa-tex-etape-9.md`, `actuary-visa-tex-correction-etape-9.md` et le script `mesures/q79-3/mesure_q79_3.R`.
- `R/engine.R` :
  - `engine_registre_tests()` et `add()` (l. 5234-5512, règle R1 comprise) ;
  - `engine_p_famille()` et `.engine_minp_rangs()` (l. 5744-5875) ;
  - `stat_bartels()`, `.bartels_loi()`, `bartels_p_exacte()`, `bartels_p_min()` (l. 3299-3395) ;
  - `usp_bootstrap()` (l. 5885-5960), `usp_regime()`, `usp_simuler()`.
- `docs/latex/doc_tests_usp.tex` :
  - tableau 1 (`tab:nature`, l. 8384 et suivantes ; lignes Bartels, DW, suites, DWr, Runsr) ;
  - tableau 2 (l. 8907 et suivantes ; ligne Bartels l. 9023) ;
  - définition de l'exactitude (l. 7468-7480) ;
  - fiche Bartels (l. 13309 et suivantes) ;
  - lecture conjointe (l. 19686-19700) ;
  - calibration (l. 20145-20225, 20545-20575).
- `.claude/rules/moteur.md`, ADR 0018 (critères), `CONTEXT.md` (l. 59, 176).
- `docs/references/inventaire-non-relu.md` (définitions des classes, section A, ligne Bartels l. 127).
- Issue #388, par `mcp__github__issue_read`.

**Exécuté** (R 4.3.3, `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`). Scripts dans `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/` :
- `tab.R` : tables de tests de `premium`, `premium_interieur` et `reserve2`, lues dans `tests/reference/*.rds`.
- `q2a.R` : Bartels contre suites à taille égale (graine 48002, R = 20 000).
- `q2b.R` et `q2b2.R` : effet de sélection par le régime (graine 48003, sous `engine_sous_graine()`, R = 20 000 par modèle).
- `q2c.R` : oracle calendaire élargi (graines 48100001 et suivantes, et 48200001 et suivantes ; N0 = 20 000, R = 4 000 par cellule, 4 cœurs).

Aucun chiffre de ces scripts ne peut entrer au `.tex` sans passer par `tests/` (règle de #164). Je recommande de les verser dans `docs/revues/20261129-s11-cloture/mesures/` pour la traçabilité, comme en S10.

---

# 1. Revue de la liste des tests

## 1.1 État du registre (vérifié sur les références)

| Cas | Lignes | Lignes de type test | Familles (nombre de membres) |
|---|---|---|---|
| `premium` (δ̂ = 1) | 54 | 19 | B. 4, D. 6, E. 4 (DW, LB2, Runs, Bartels), F. 3 ; C. a un seul membre (BP), donc aucune ligne (Q-D1-Fk-2) ; LC 18 |
| `premium_interieur` (V3b) | 54 | 25 | B. 4, D. 6, E. 6 (+ DWr, Runsr), F. 6 ; LC 23 |
| `reserve2` | 25 | 12 | M1 5, M2 2, M3 4 ; LC 12 |

- `USP_CATALOGUE_MC` compte 32 entrées et `MW_CATALOGUE_MC` 13.
- Les statistiques discrètes à `extremes` sont 8 en lognormale et 6 en Merz-Wüthrich, soit 14. Cela concorde avec `.claude/rules/moteur.md`, `CONTEXT.md` et le `.tex` (l. 1517, 7687).

## 1.2 Hiérarchie (ADR 0001, ADR 0003) : conforme

- **Sur `premium`, six p exactes sont retenues** : Pitman (par permutation), SpearVol, MK, DW, Runs et Bartels. Pour Bartels, la p exacte vaut 0,4703 et la p Monte-Carlo 0,490 (restituée, non retenue).
- **Sur `premium_interieur`**, aucune p exacte n'est attribuée (R7). Bartels est en Monte-Carlo conditionnelle, à 0,526.
- **Le TOST** retient une p non simulée sur une ligne sans p Monte-Carlo prévue, ce qui est conforme.
- **Bartels n'a pas de `p_as`.** Si sa p Monte-Carlo manque sans motif dégénéré, la ligne devient un test sans p-value (#181), jamais un repli. L'asymétrie avec les suites, qui restituent leur p normale, est assumée et documentée (tableau 1).
- **Les familles et LC lisent les p Monte-Carlo, non les p retenues.** C'est documenté (l. 19691-19695 et `DETAIL_P_GLOBALE`) et cohérent : la loi d'un minimum de p exactes recalculées ne serait pas exacte.

## 1.3 Redondances et familles

- **Bartels et DW (E.)**
  - Recouvrement fort sur le plan lognormal : 52 rejets sur 67 en commun sous A, 85 sur 99 sous R, sur J1.
  - DW est plus puissant dans 2 cellules sur 6. Aucun gain sur E. n'est établi. L'écart sur LC est borné à 0,043 par cellule.
  - Apports propres de Bartels, qui ne relèvent pas de la puissance : niveau exact sous toute loi i.i.d. continue (DW ne l'est que sous la normalité) ; opérance à α = 0,05.
  - Verdict : **pertinent, en complément**. Celui de S10 est maintenu.
- **Composition des familles selon α.** Les tests inopérants sortent des familles (`engine_p_famille()`, sur le type). À α = 0,05 et π̂ constant, les suites (p_min 0,0571) deviennent inopérantes et sortent de E. Bartels y garde alors un test de rangs sur l'ordre. C'est cohérent et documenté de façon générique (l. 19688). Aucune action.
- **Plusieurs familles réagissent à une tendance** : MK (B.), DW et Bartels (E.), sup-F et CUSUM (F.). Le `.tex` déclare déjà les familles « non spécifiques » (l. 8372) ; la minP de LC prend en compte la dépendance entre membres.
- **À π̂ variable, DWr et Runsr rejoignent E.**, qui passe à 6 membres. La multiplicité est absorbée par la minP en une étape : on paie en puissance, pas en niveau.

## 1.4 Validité à T = 8 des p de famille et de LC

- Ce sont des p plug-in, **non exactes**. Leur erreur Monte-Carlo dépend de B ; leur erreur d'approximation (modèle ajusté contre vrai modèle) n'est bornée par aucun résultat à T = 8.
- **Niveau avec Bartels, au seul point N de la campagne de #48 (R = 300)** : E. 0,103 et 0,093, LC 0,113 et 0,080 à α = 0,10. C'est compatible, mais grossier (demi-largeur jusqu'à 0,057).
- La calibration à R = 2 000 de #297 décrit la composition sans Bartels. Le `.tex` le dit (l. 19764, 20217-20220).

## 1.5 Constats de la Q1

- **C1-1, mineur, critère « aucun ».** La calibration de la ligne Bartels dans `tests/calibration_mc_t8.R` n'est pas exécutée : `LOI_STAT` est préparé (taille lissée 0,0932 et 0,0447), mais la campagne n'a pas été relancée. Le `.tex` le déclare (l. 20217-20220). Je recommande de l'inclure à la prochaine relance de cette campagne, faite pour une autre raison, sans campagne dédiée : à π̂ constant, la taille conditionnelle est mesurée au § 2.2.
- **C1-2, mineur, critère « aucun ».** La ligne Bartels de l'inventaire (`docs/references/inventaire-non-relu.md` l. 127) est périmée : classe C, « test non mesuré », « nom seul », l. 8080. Le `.tex` porte désormais une notice `\refl` (l. 13311) et le test est mesuré. L'inventaire n'est pas dans le champ d'E5. Le point est déjà prévu à l'étape 3 (Q-80-6 (a)) ; voir le § 3.

---

# 2. Questions ouvertes de S10

## 2.1 (a) Avantage de Bartels sur les suites à taille égale

**Ce qui était établi.** Les tailles atteintes diffèrent à α = 0,10 : 3876/40320 = 0,0961 pour Bartels contre 4/70 = 0,0571 pour les suites. La campagne de #48 ne séparait pas l'écart de puissance de l'écart de taille.

**Mesure nouvelle (constat de simulation, référence idéalisée).**
- Cadre : π connu, rangs des innovations ε i.i.d. N(0, 1), T = 8, R = 20 000 séries communes.
- Lois nulles exactes des deux p calculées sur les 8! ordres.
- Alternatives de `tests/puissance_t8.R` : A ρ = 0,5 ; T, D = 2 ; R, t₀ = 4, Δ = 2.
- Comparaison à taille exactement égale par **tests randomisés** de Neyman-Pearson, puissance E[φ] calculée sans tirage supplémentaire. Ce n'est qu'un instrument de comparaison, non implémentable dans le moteur : il ajouterait de l'aléa.

| Taux de rejet | N | A ρ = 0,5 | T D = 2 | R |
|---|---|---|---|---|
| Bartels, nominal 0,10 (taille 0,0961) | 0,1006 | 0,2280 | 0,2306 | 0,3617 |
| Suites, nominal 0,10 (taille 0,0571) | 0,0568 | 0,1159 | 0,1638 | 0,4914 |
| **Taille 0,0571** : Bartels randomisé / suites | 0,0606 / 0,0568 | **0,160 / 0,116** | 0,162 / 0,164 | 0,259 / **0,491** |
| **Taille 0,05** : Bartels / suites, randomisés | 0,053 / 0,050 | **0,146 / 0,101** | 0,148 / 0,143 | 0,235 / **0,430** |
| **Taille 0,10** : Bartels / suites, randomisés | 0,105 / 0,100 | **0,239 / 0,169** | 0,242 / 0,190 | 0,376 / **0,509** |

- **Précision.** Demi-largeur à 95 % de chaque taux au plus 0,007. Les écarts sont appariés, avec des séries communes.
- **Au point N**, l'excès de Bartels (0,1006 contre 0,0961, environ 2 écarts-types) vient de l'échantillon des séries : il est commun aux deux colonnes randomisées.

**Ce qui est établi, sous ce plan seulement :**
- AR(1) ρ = 0,5 : avantage de Bartels à taille égale, +0,044 à +0,070 ;
- tendance D = 2 : **pas d'avantage robuste**, −0,002 à +0,052 selon la taille, nul aux tailles où les suites n'ont pas à être randomisées ;
- rupture : désavantage net de Bartels, −0,13 à −0,23.

La mesure confirme et précise les formulations 5 et 6 de S10.

**Transfert.** À π̂ constant avec π vrai constant, rangs(z) = rangs(ε) pour les deux statistiques. Ces taux sont donc ceux de la part « p exacte » d'un jeu de type J1, si les alternatives sont additives en ε (*hypothèse* déjà notée en S10). Ils ne valent ni pour la part Monte-Carlo, ni pour J2, ni au-delà de ces alternatives.

**Ce qui n'est pas établi.** La puissance comparée dans la procédure du moteur, à taille égale : impossible avec la loi discrète des suites sans randomisation.

**Mesure ou modification justifiée ?**
- Aucune modification du moteur.
- La rubrique `\Pertinence` actuelle (« la mesure ne sépare pas… ») est **vraie** : pas d'E5.
- Si le mainteneur veut remplacer cette phrase par le constat ci-dessus, la mesure doit d'abord passer dans `tests/`. C'est l'affaire de quelques minutes de calcul, par exemple un volet « idéalisé à taille égale » de `tests/puissance_t8.R`. Le gain est documentaire seulement. Je ne le recommande pas pour S11, dont le périmètre est fermé.

## 2.2 (b) Effet de sélection par le régime de δ̂

**Ce qui était établi.**
- À volumes constants, l'événement {π̂ constant} est invariant par permutation : l'exactitude conditionnelle est stricte.
- À volumes variables, rien ne la garantit. S10 n'avait détecté aucun effet, avec une sensibilité de l'ordre de 0,07 seulement.

**Mesure nouvelle (constat de simulation).**
- Protocole : un tirage y* par réplication sous le modèle ajusté, réajustement par `usp_ajuster_rapide()` comme dans `usp_bootstrap()`, sans bootstrap.
- Sur la sous-population {π̂* constant}, je mesure la taille de la p exacte qu'attribue la règle R7.
- R = 20 000 par modèle ; IC de Clopper-Pearson ; test binomial contre la taille exacte.

| Modèle (données) | Part π̂* constant | Bartels à 0,10 / 0,05 (exact : 0,0961 / 0,0470) | DW à 0,10 / 0,05 | Suites à 0,10 (exact : 0,0571) |
|---|---|---|---|---|
| `donnees_ln.csv`, δ = 1 (π vrai constant) | 10 064 / 20 000 | 0,0918 [0,0862 ; 0,0976], p = 0,15 / 0,0441 [0,0402 ; 0,0483], p = 0,17 | 0,0944 [0,0888 ; 0,1003], p = 0,063 / 0,0468 | **0,0504 [0,0462 ; 0,0548], p = 0,003** |
| `donnees_ln_interieur.csv`, δ = 0,664 (π vrai **variable**, p exacte attribuée à tort quand δ̂* = 1) | 7 688 / 20 000 | 0,1003 [0,0937 ; 0,1072], p = 0,22 / 0,0454 [0,0409 ; 0,0503] | 0,0942 [0,0877 ; 0,1009] / 0,0437 | 0,0523 [0,0474 ; 0,0575] |

- **Contrôle d'identité.** Sur {π̂* constant} du premier modèle, la p de Bartels calculée sur les innovations vraies est égale à celle de z*, réplication par réplication (mêmes taux). C'est l'identité des rangs de S10.
- **Différence de taux entre {π̂* constant} et son complément, sur les innovations vraies.**
  - Premier modèle : 0,0918 contre 0,0990, écart −0,0072, IC à 95 % [−0,0155 ; +0,0010], Fisher p = 0,083.
  - Second modèle : la sélection des innovations est forte (0,1106 contre 0,0859, p = 1e-8). Pourtant, la p attribuée sur z* garde une taille compatible avec 0,0961, parce que rangs(z*) ≠ rangs(ε) quand π est variable.

**Ce qui est établi, sous ces deux modèles à T = 8 seulement :**
- aucune distorsion libérale de la p exacte de Bartels ni de DW n'est détectée sur l'événement d'attribution ; la borne haute est d'environ +0,011 pour Bartels ;
- pour les suites, un effet de sélection **conservateur** est détecté sur le premier modèle (0,0504 contre 0,0571) ; son mécanisme n'est pas établi ;
- le `.tex` dit déjà que la référence des calibrations « ignore la sélection par le régime » (l. 20175) : aucune affirmation fausse.

**Ce qui n'est pas établi.**
- La calibration **conditionnelle** de la p Monte-Carlo V3b de Bartels : `tests/p_conditionnelle_regime_t8.R` s'arrête sur J1 et J2 depuis #48, comme déclaré. Le transfert depuis les statistiques mesurées par #229 et #240 est une *hypothèse*.
- La calibration conditionnelle des enveloppes de #386 : le `.tex` l'écrit, « aucun résultat ne le fonde à T = 8 ».
- D'autres géométries de volumes que ces deux jeux.

**Mesure ou modification justifiée ?**
- Pas de campagne dédiée. Les enveloppes sont une aide graphique, sans p ni verdict (ADR 0001).
- La p V3b de Bartels relève de la prochaine relance des campagnes de régime, si elle a lieu.
- Le constat sur les suites est mineur (conservateur), critère « aucun ».

## 2.3 (c) Durbin-Watson en ordre calendaire contre CAL7 (Merz-Wüthrich)

**Ce qui était établi par l'oracle Fable**, cas favorable CAL7, ordre intra-diagonale par année d'accident croissante : DW calendaire 0,694 contre 0,395 pour le test de Mack.

**Mesure nouvelle (oracle élargi, constat de simulation).**
- Mêmes générateurs H0 et choc que `mesure_q79_3.R` ; plan P1, triangle 8 × 8 de `tests/donnees/triangle_mw.csv`.
- Loi nulle oracle simulée sous le DGP vrai (20 000 triangles) ; 4 000 triangles par cellule ; demi-largeur au plus 0,016.
- Chocs de +10 % sur une seule diagonale k = 3 à 7.
- Statistiques comparées :
  - DW calendaire dans l'ordre du Fable (i croissant dans la diagonale) ;
  - DW calendaire dans l'ordre inverse ;
  - Kruskal-Wallis des résidus de Mack par diagonale calendaire (KWcal, sans convention d'ordre, référence oracle et non χ²).

| α = 0,10 | H0 | CAL3 | CAL4 | CAL5 | CAL6 | CAL7 |
|---|---|---|---|---|---|---|
| Calendrier (Mack, moteur) | 0,099 | 0,240 | 0,339 | 0,484 | 0,580 | 0,404 |
| DW (ordre du moteur) | 0,096 | 0,121 | 0,122 | 0,140 | 0,287 | 0,079 |
| DWcal (i croissant) | 0,100 | 0,342 | 0,521 | 0,605 | 0,706 | 0,706 |
| DWcal (i décroissant) | 0,105 | **0,198** | 0,430 | 0,567 | 0,613 | 0,561 |
| KWcal | 0,098 | **0,560** | **0,677** | **0,780** | 0,692 | 0,627 |

À α = 0,05, le niveau sous H0 est de 0,043 à 0,052 ; le classement est le même.

**Ce qui est établi, oracle, P1, chocs positifs d'une diagonale :**
- CAL7 du Fable est reproduit (0,706 contre 0,404) ;
- l'avantage de DWcal sur le test de Mack ne se limite pas au cas favorable ;
- mais il **dépend d'une convention arbitraire d'ordre dans la diagonale** : dans l'ordre inverse, DWcal passe sous le test de Mack en CAL3. Une statistique dont la puissance dépend d'une convention sans fondement n'est pas défendable dans le dossier ;
- KWcal, sans convention, fait au moins aussi bien que DWcal dans 3 cellules sur 5 et reste au-dessus du test de Mack partout.

**Ce qui n'est pas établi.**
- Niveau et puissance dans la procédure du moteur. Les résidus de Mack ne sont pas échangeables : il faudrait une clé de catalogue et la p Monte-Carlo du bootstrap de résidus, mesurées en bootstrap imbriqué, de l'ordre de 30 h pour #309.
- Plans P2 et P3, trapèze, dérive calendaire, chocs négatifs.
- Coût de multiplicité dans M3 et LC.
- Littérature : je n'ai cherché aucune source qui fonde KW par diagonale sur des résidus de chain-ladder, et je n'en cite aucune.

**Mesure ou modification justifiée ?**
- Pas dans S11 : la phase se clôt ; il y aurait un contrat partagé (`MW_CATALOGUE_MC`), un verdict ajouté et une régénération de `reserve2`.
- Sur `reserve2`, Calendrier est déjà en ECHEC (p = 0,002) : un test plus puissant n'y changerait rien.
- Si le mainteneur veut garder la piste, il faudrait après la phase une mesure oracle élargie aux plans P2 et P3 et aux autres alternatives, puis, seulement si elle confirme, une spécification d'une ligne « KW par diagonale calendaire » en p Monte-Carlo.
- C'est une piste et non un défaut : critère ADR 0018 « aucun », donc aucune issue dans A4 (conforme à « sans issue nouvelle », Q-80-8 (a)).

---

# 3. Bartels (1982) et la classe A de l'inventaire (#388)

**Définition** (`docs/references/inventaire-non-relu.md` l. 40). Est en classe A une source qui « fonde une loi, une formule, un seuil ou une constante qu'emploie le moteur pour une p-value **retenue**, un repère ou un chiffre restitué ».

**Avis : classe A, oui.**
- Bartels (1982) fonde la **définition de la statistique RVN** de la ligne `Bartels`, de type test. Sa p exacte est retenue, avec un verdict, sur `premium`, `premium_net`, `premium_ii6` et `reserve1` (vérifié sur `premium` : p retenue 0,4703, nature exacte, OK).
- Les précédents de l'inventaire vont dans le même sens. Pitman (1937), Swed et Eisenhart (1943), Mann (1945) et Cox et Stuart (1955) sont en A, alors que le moteur recalcule lui-même la loi. Kruskal et Wallis (1952) est en A, alors que sa p retenue est de Monte-Carlo et que la loi exacte est démontrée au `.tex`. Le corps de #388 le dit : « la source fonde la méthode, pas les chiffres ».

**Risque de non-lecture : faible.** La classe se juge sur le rôle de la source, non sur le risque.
- Le moteur n'emprunte au papier que la définition. Cette définition est concordante dans plusieurs sources secondaires : documentation des paquets R randtests, lawstat, trend et DescTools, et MathWorld, consultés en S10.
- Argument élémentaire : sans ex æquo, le dénominateur vaut T(T² − 1)/12, constant. Toute normalisation monotone de N donne donc **la même p exacte**. Avec ex æquo, la p est de Monte-Carlo sur la même fonction. Un écart de normalisation dans l'article ne pourrait changer aucune p retenue.
- La loi exacte (`.bartels_loi()`), p_min = 4/T! et le doublement sont autoportés : démontrés au `.tex`, et confrontés à l'énumération brute dans `tests/unitaires/test_bartels.R`, 27 sur 27 au visa de S10.

**Statut : [P], et non [NV].**
- La convention de l'inventaire (l. 29-31) classe [P] une « notice […] vérifiée sur pièce ». Mann, Pitman et Cox-Stuart y sont « [P] (notice Crossref, 07/11) ».
- Pour Bartels, les métadonnées Crossref ont été vérifiées en S10 par la session « Accès complet » (`synthese.md`, § « Bartels (1982) »). La ligne actuelle porte déjà [P].
- Inscrire « [NV] », comme le dit Q-80-6 (a), serait un recul et une incohérence de convention.
- **Recommandation** : « [P] (notice Crossref, 28/11/2026) ; texte entier non lu ; tentative du 28/11 : défis anti-robot Taylor & Francis et JSTOR, Unpaywall sans copie libre ». Effet : « **A** : définition de RVN, ligne `Bartels` (p exacte retenue à π̂_t constant, T ≤ 9, sans ex æquo) ; loi, p_min et doublement autoportés (`.bartels_loi()`, `bartels_p_min()`, `test_bartels.R`) ».
- Je n'ai pas pu revérifier moi-même la notice : `api.crossref.org` ne se résout pas dans cette session. Il faut autoriser cet hôte dans les réglages réseau pour un nouveau contrôle.

---

# Retour

- **Statut : `complet`** pour les trois questions. Les preuves prévues sont là : sources lues et citées, mesures exécutées. Les réserves de portée sont indiquées pour chaque mesure.
- **Résultat**
  - Liste des tests cohérente, hiérarchie conforme, aucun bloquant ni majeur.
  - (a) Avantage de Bartels à taille égale établi en référence idéalisée sous AR(1), non robuste sous tendance, inversé sous rupture.
  - (b) Aucune distorsion libérale détectée sur la p exacte attribuée ; effet conservateur détecté pour les suites ; calibrations V3b de Bartels et des enveloppes non mesurées, déjà déclarées.
  - (c) Piste DW calendaire fragile, car dépendante d'une convention d'ordre ; KW par diagonale meilleure candidate ; rien à faire en S11.
  - Bartels (1982) : classe A, statut [P].
- **Preuves**
  - *Vérifiées* :
    - tables de tests et membres de familles des trois références (`tab.R` et sortie R) ;
    - nombre d'entrées des catalogues (32 et 13) et des `extremes` (8 et 6) ;
    - lecture d'`add()` (R1, hiérarchie) et d'`engine_p_famille()` ;
    - mesures `q2a.R`, `q2b2.R` (deux modèles) et `q2c.R`, avec les chiffres ci-dessus ;
    - définitions de l'inventaire et corps de #388 ;
    - lignes des tableaux 1 et 2 et passages du `.tex` cités.
  - *Hypothèses* : alternatives additives en ε, pour le transfert de (a) au moteur ; transfert à Bartels de la calibration V3b mesurée sur d'autres statistiques ; transfert de l'oracle de (c) à la procédure bootstrap.
  - *Non vérifiés* : texte de Bartels (1982) et notice Crossref, que je n'ai pas revérifiés moi-même (hôte bloqué ; je m'appuie sur S10) ; batteries non relancées, sans objet en lecture seule ; `reserve2_trapeze` et les autres références non relues ligne à ligne.
- **Informations manquantes** : PDF de Bartels (1982), et accès à `api.crossref.org`, `www.tandfonline.com` ou JSTOR.
- **Décisions non résolues**
  - Statut de Bartels dans l'inventaire, [P] recommandé contre [NV] dans Q-80-6 (a) : la session, puis le mainteneur.
  - Versement des scripts de mesure dans `docs/revues/20261129-s11-cloture/mesures/` : la session.
  - Suite à donner aux pistes de (a), phrase de `\Pertinence` passée par `tests/`, et de (c), mesure oracle élargie après la phase : le mainteneur.
- **Critères déclenchés** (routage, § 4)
  - Validité à T = 8 qu'aucune simulation faite ne tranche : calibration conditionnelle V3b de Bartels et des enveloppes ; procédure du moteur pour (c).
  - Désaccord de forme avec la décision Q-80-6 (a) sur le statut ([NV] contre [P]). C'est un problème de convention documentaire, non de fond.
  - Aucun changement de résultat, aucun désaccord avec `audit` ni avec un ADR.
- **Constats hors périmètre** (ADR 0018, sans filtre)
  1. Calibration de la ligne Bartels dans `tests/calibration_mc_t8.R` non exécutée (`LOI_STAT` prêt ; `.tex` l. 20217-20220). Mineur, critère **aucun** : déclaré au `.tex`.
  2. Ligne Bartels périmée dans `docs/references/inventaire-non-relu.md` l. 127 (classe C, « test non mesuré », « nom seul »). Mineur, critère **aucun** (hors du champ d'E5) ; déjà prévu à l'étape 3.
  3. Statut « [NV] » de Q-80-6 (a) incohérent avec la convention de l'inventaire (l. 29-31, précédents Mann, Pitman et Cox-Stuart). Mineur, critère **aucun**.
  4. Effet de sélection conservateur des suites à π̂ constant (0,0504 contre 0,0571, p = 0,003, sous le modèle `donnees_ln.csv`). Mineur, critère **aucun** : conservateur, aucune affirmation contraire au `.tex`, qui dit que la référence ignore la sélection (l. 20175).
  5. Piste KW par diagonale calendaire, ou DW calendaire, en Merz-Wüthrich. Critère **aucun** : amélioration possible, non un défaut.
  6. Tableau 2, l. 9023 : la condition « $z$ échangeable ($\hat\pi_t$ constant) » peut se lire comme « π̂ constant entraîne l'échangeabilité ». Elle est exacte sous π vrai constant. L'effet de sélection, mesuré ici sans distorsion libérale, n'y figure pas. Mineur, critère **aucun** : aucune affirmation fausse ; même nature que la remarque de S10 sur `CONTEXT.md`.
  
  **Aucun constat ne mérite d'issue** (aucun G, ni E1 à E6) : le créneau A4 ne naît pas de cette revue.
- **Prochaine action recommandée** : verser ce rapport et, si la session le décide, les quatre scripts dans `docs/revues/20261129-s11-cloture/` ; porter au mainteneur le statut [P] de Bartels avant l'étape 3 (`docwriter`), avec l'effet A rédigé au § 3 ; lister les six constats sous « Constats mineurs écartés (ADR 0018) » de la synthèse.

Scripts de mesure (hors dépôt) : `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/q2a.R`, `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/q2b.R`, `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/q2b2.R`, `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/q2c.R`, `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/tab.R`.
