*Rédigé par l'agent `actuary-approfondi` (IA), le 25/12/2026, branche `claude/document-et-mesures` (B5), tête `21d482d`. Refs #664, #666, #668, #672.*

# Spécification de la part documentaire de B5 (#664, #666, #668, seize mineurs de #672)

Destinataire : `docwriter`. Lecture seule dans le dépôt : aucun fichier modifié, aucune issue créée. #665 et #667 ne sont pas traitées ; les passages communs sont au § 6.

## 0. Résumé

- **Les défauts sont tous encore présents dans le `.tex`**, sauf deux parts : les commentaires de `R/engine.R` et du test visés par m-2 et m-11 sont corrigés par `7036ff9` (B2). Aucune part de `coder` ne reste sur ces deux lignes, contrairement à ce qu'écrit la feuille de route (l. 9424).
- **117 remplacements** mot pour mot, au § 8 : 19 pour #664, 1 pour #666, 70 pour #668, 27 pour les mineurs. Chaque texte ancien est unique dans le `.tex` de `21d482d`.
- **Contrôlé sur une copie hors dépôt où les 117 sont appliqués** (*vérifié*) : compilation sans erreur ni renvoi indéfini, 493 pages (490 avant) ; aucun débordement nouveau ; `controle_doc_nd.R`, 0 violation ; `concordance_doc_moteur.R --strict`, 0 écart ; budgets des fiches tenus.
- **#664** : 18 lignes de la section C ont un niveau non établi (dont 5 tests à verdict dans `reserve1.rds`), 28 ne lisent pas les volumes à π̂_t constant, 8 n'ont pas de niveau. À δ < 1, aucune ligne n'est épargnée, ce que ni l'issue ni AE-2 ne disent aussi nettement.
- **#668** : l'inventaire est à compléter (six textes cités et absents) et quatre statuts y contredisent la revue du 15/10 : 116 notices au lieu de 110.
- **ADR 0014** : oui, une annotation courte au point 4 (texte au § 2.6).
- **Aucune question au mainteneur.** Deux faits à signaler, § 7.

Marques : **[V]** vérifié (source ou commande citée), **[H]** hypothèse ou raisonnement, **[NV]** non vérifié.

## 1. Méthode

- Passages retrouvés par leur texte ; lignes données à `21d482d`.
- Chaque remplacement est testé pour son unicité, puis appliqué à une copie ; les fiches sont remesurées en caractères contre leur plafond (`CONVENTIONS.md`, § 1).
- Moteur chargé par `charger_moteur()`, R 4.3.3, `LC_ALL=C.UTF-8`.
- Aucun accès aux éditeurs depuis cette session (`ideas.repec.org`, `projecteuclid.org`, `api.openalex.org` hors du réseau autorisé) : **aucune source nouvelle n'a été lue**. « Ce qui a été vu » s'appuie sur les seules pièces du dépôt.

## 2. #664 — volumes prédéterminés en réserve n° 1 (CV-1)

### 2.1 Défaut

[V] Le `.tex` (l. 4044) pose, pour les deux méthodes lognormales, les Y_t « indépendants conditionnellement aux x_t ». En section C, la provision d'ouverture x_{t+1} et y_t partagent la provision de clôture des sinistres déjà à payer au début de t (C(1)(a), C(1)(b), C(2)(b) ; lecture de `regulatory-4`, § 8.1). La définition des données contredit donc l'hypothèse.

### 2.2 Ce que l'outil suppose à la place

[H, raisonnement] La factorisation séquentielle : sachant x_t et les exercices antérieurs, la loi de Y_t ne dépend du passé que par x_t. Elle suffit au montant à minimiser de C(6). **Point nouveau** : à δ < 1, la variance de C(5) contient x̄, moyenne de tous les volumes, y compris de ceux qui suivent t. La loi de Y_t dépend alors d'un volume futur, sauf à tenir x̄ pour une constante. Le texte V3 le dit ; σ_USP n'en est pas touché.

### 2.3 Lignes dont le niveau n'est pas établi, et lignes que le mécanisme ne touche pas

Relevé sur les 54 lignes de `tests/reference/reserve1.rds` (δ̂ = 1). Critère appliqué : la statistique lit-elle les volumes quand π̂_t est constant ?

**Vérification [V]** : `.stats_bootstrapables()` appelée sur les mêmes ratios, π constant et 200 séries de volumes différentes. Neuf statistiques du catalogue varient (Intercept, RESET, SpearVol, BP, BP79, White, GQ, BF, Smirnov) ; les vingt-trois autres sont inchangées (écart relatif au plus 3,2·10⁻¹⁵).

**(a) Niveau non établi, quel que soit δ̂ : 18 lignes**

| N° | Ligne (`test`) | Fonction | Type sur `reserve1` | Pourquoi |
|---|---|---|---|---|
| 1 | Nullité de la constante | `test_intercept()` | test, OK | régression pondérée de y sur x |
| 2 | TOST | `test_tost_intercept()` | diagnostic (R14) ; test sinon | même régression |
| 3 | Pitman sur la pente | `usp_permutation_pente()` | test, ALERTE, nature « exacte par permutation » | permute y contre x tenus pour fixés |
| 4 | Student sur la pente | `test_lm_complet()` | diagnostic | régression MCO de y sur x |
| 5 | Fisher global | `test_lm_complet()` | diagnostic | même régression |
| 6 | R² | `test_lm_complet()` | diagnostic, sans p | même régression ; pas de niveau à proprement parler |
| 7 | RESET | `test_reset()` | test, OK | espace {x, x², x³} |
| 8 | Spearman ratio / volume | `usp_tests()`, clé SpearVol | test, OK, nature « exacte » | croise r et x |
| 12 | Breusch-Pagan studentisé | `test_breusch_pagan()` | test, ECHEC | z² sur x |
| 13 | Breusch-Pagan 1979 | `test_breusch_pagan_original()` | diagnostic | z² sur x |
| 14 | White | `test_white()` | diagnostic | z² sur x et x² |
| 15 | Goldfeld-Quandt | `test_goldfeld_quandt()` | diagnostic | tri par x |
| 16 | Brown-Forsythe | `test_brown_forsythe()` | diagnostic | partition par x |
| 17 | Smirnov | `usp_tests()`, clé Smirnov | diagnostic, p exacte restituée | partition par x |
| 48, 49 | Rapport de vraisemblance, δ = 0 et δ = 1 | `usp_lr_delta()` | diagnostics | lit la relation entre dispersion et volume ; bootstrap restreint à volumes fixés |
| 50 | p de famille H1 | `engine_p_famille()` | diagnostic | membres 1, 7, 8 |
| 54 | p globale | `engine_p_famille()` | diagnostic | membres 1, 7, 8, 12 |

Les quatorze premières sont exactement celles que `usp_volumes_constants()` rend non applicables à volumes constants (`sec:volumes-constants`) : le document y renvoie plutôt que d'en refaire la liste. **Six peuvent porter un verdict** : 1, 2, 3, 7, 8, 12 ; cinq en portent un sur `reserve1`.

**(b) Mécanisme sans effet à δ = 1 : 28 lignes** — 9, 10, 11 (Spearman / temps, Mann-Kendall, Cox-Stuart) ; 19 à 26 (normalité) et 27 (Anscombe-Glynn, non applicable à T = 8) ; 28 à 31 (Durbin-Watson, Ljung-Box, suites, Bartels) ; 34 à 37 (sup-F, OLS-CUSUM, Grubbs, ESD) ; 39 à 43 (ratios bruts) ; 51, 52, 53 (p de famille H3, H4, stabilité).

*Raison* (résultat exact, argument élémentaire) : à δ = 1, la loi de r_t sachant le passé ne dépend ni de t ni des volumes, donc les r_t sont i.i.d. quelle que soit la dépendance des volumes au passé. À π̂_t constant, ces statistiques ne lisent que les r_t, ou les z_t, alors fonction affine des ln r_t.

*Deux réserves.* Le classement par le régime de δ̂ lit les volumes : le taux sachant δ̂ = 1 peut ne pas être le même qu'à volumes fixés. **À δ < 1, l'argument tombe** : π_t dépend de x_t, et le bootstrap à volumes fixés n'est fondé en section C pour aucune ligne. L'utilisateur ne connaît que δ̂ et ne peut écarter ce cas.

**(c) Sans loi de référence ni niveau : 8 lignes** — 18 (position de δ̂), 32, 33 (centrage, variance unitaire), 38 (Cook), 44 (leviers), 45 (jackknife), 46, 47 (largeurs d'IC). L'intervalle bootstrap lui-même est simulé à volumes fixés : sa couverture appelle la même réserve (dit en V4).

### 2.4 Passages qui posent des volumes fixés ou l'indépendance conditionnelle pour les deux méthodes

| Lieu (`21d482d`) | Traitement |
|---|---|
| l. 4044 et 4064, `sec:notations` | V1, V2 ; déclaration complète en V3, ancre nouvelle `sec:volumes-predetermines` |
| l. 6540, `fiche:procedure-mc`, rubrique 1 ; l. 6689, rubrique 5 | V6, V7 |
| l. 6664, 8425, 20705 : extension de V3h à la réserve n° 1 | V8, V9, V10 |
| l. 7191, `sec:modele-auxiliaire-spec`, hypothèse (i) | V5 |
| `sec:t8` | V4 : alinéa nouveau, seule liste des lignes |
| l. 8650, tableau 1, Spearman / volume ; l. 9100, tableau 2, Pitman | V18, V17 |
| l. 10343, `sec:base-residus`, « ces lois sont exactes » ; l. 10563, ligne H4 | V11, V12 |
| l. 10998 (`fiche:student-constante`), 11216 (`fiche:student-pente`), 14677 (`fiche:leviers`) | V14, V13, V16 |
| l. 13185, tête de `sec:h4` | V15 |
| l. 23188, rappel final | V19 |

**Laissés tels quels, et pourquoi** : l. 9823, 9863, 9895, 15167, 22912 (protocoles de mesure : les volumes y sont réellement fixés) ; l. 11613 (RESET, « les volumes étant fixés » décrit la simulation) ; l. 9483 (tableau 2, estimateur : constat sur la littérature) ; l. 13254 (`fiche:durbin-watson` : ligne non touchée) ; fiches Spearman, Smirnov, TOST, Breusch-Pagan : couvertes par V4, et `fiche:spearman` n'a que 5 caractères de marge ; l. 15973 (Merz-Wüthrich : conditionnement aux cumuls, autre modèle).

**Critère « aucun chiffre hors moteur »** : tenu. Les taux d'AE-2 (0,12 et 0,21) ne sont repris nulle part ; le document dit que ni le sens ni l'ampleur ne sont mesurés sur les lignes de l'outil. La mesure à venir (#676) n'est pas annoncée.

### 2.5 `CONTEXT.md`

1. L. 8, « Modèle réglementaire » : remplacer « les Y_t indépendants conditionnellement aux x_t (lecture de B(2)(g) et C(2)(e), subdivisions i. à iv., et de B/C(5)-(6)) ; forme équivalente » par :

   > (lecture de B(2)(g) et C(2)(e), subdivisions i. à iv., et de B/C(5)-(6)). L'indépendance n'est pas une lecture de ces textes, qui n'en disent rien : c'est une **hypothèse de l'outil**, différente selon la méthode — prime : Y_t indépendants conditionnellement à la série des x_t ; réserve n° 1 : factorisation séquentielle (voir « Volumes prédéterminés ») (CV-1, #664). Forme équivalente

2. Même ligne : remplacer « les ratios sont, sachant les x_t, indépendants, de même espérance β, mais identiquement distribués seulement si » par :

   > les ratios sont de même espérance β et, en prime, indépendants sachant les x_t ; en réserve n° 1, la loi de chacun sachant le passé ne dépend que de x_t ; ils ne sont identiquement distribués que si

3. L. 12, « modèle auxiliaire », après « (i) x_t fixés » : ajouter « (contredite en réserve n° 1 par la définition des données, voir « Volumes prédéterminés ») ».

4. Entrée nouvelle, après « Modèle réglementaire » :

   > **Volumes prédéterminés (réserve n° 1)** :
   > Les x_t de la section C de l'annexe XVII, connus au début de l'exercice mais dépendants des montants antérieurs : la provision d'ouverture x_{t+1} et le montant y_t partagent la provision de clôture des sinistres déjà à payer au début de t (C(1)(a), C(1)(b), C(2)(b)). L'indépendance des Y_t conditionnellement à la série des x_t y est contredite par la définition des données ; l'outil suppose la **factorisation séquentielle** : sachant x_t et les exercices antérieurs, la loi de Y_t ne dépend du passé que par x_t, x̄ étant tenu pour une constante. σ_USP n'en dépend pas. Le niveau des lignes qui croisent pertes et volumes (les quatorze lignes non applicables à volumes constants, le rapport de vraisemblance sur δ, la p de famille de H1 et la p globale) n'est **pas établi** en réserve n° 1, et leurs natures « exacte » n'y sont pas fondées ; à δ = 1, les lignes qui ne lisent que les ratios ou les z_t ne sont pas touchées (`sec:notations`, `sec:t8` ; CV-1, #664 ; mesure : #676).
   > _Avoid_ : « volumes fixes » pour la réserve n° 1 ; « indépendance lue en C(2)(e) » ; un taux simulé hors moteur présenté comme le niveau d'une ligne.

5. L. 266, « σ des résidus » (m-3) : remplacer « elle seule entre dans f̂, Ĉ, Q̂, la MSEP, σ_USP » par « elle seule entre dans Q̂_{J−1}, la MSEP, σ_USP (f̂ et Ĉ ne lisent aucun σ̂²) ».

### 2.6 ADR 0014 : oui, une annotation

Le point 4 qualifie déjà d'« hypothèse » l'extension à `reserve1`, mais pour une autre raison : la mesure ne porte que sur des modèles de primes. La cause de fond manque. Texte pour `architect`, à grouper avec l'annotation due par #667 :

> ## Annotation du 25 décembre 2026 — réserve n° 1 : volumes prédéterminés (CV-1, #664)
>
> L'extension de V3h à `reserve1` (point 4) reste une **hypothèse**, pour une raison de plus. En section C, la définition des données fait dépendre x_{t+1} de y_t (C(1)(a) et (b)) : les volumes sont prédéterminés, non fixés, alors que `usp_simuler()` tire les réplications à volumes fixés. Pour les lignes qui croisent pertes et volumes, la p-value Monte-Carlo, marginale ou conditionnelle au régime, n'a pas de niveau établi en réserve n° 1. À δ = 1, les statistiques qui ne lisent que les ratios ou les résidus gardent leur loi ; le classement par le régime, lui, lit les volumes. À δ < 1, aucune ligne n'est épargnée. La règle V3h n'est pas rouverte ; aucun code ne change avant la mesure (#676).

## 3. #666 — Grubbs sous la graine des références (CV-15)

[V] Tableau `docs/tableaux/20261127-issue367-grubbs-interieur.md`, relu et recalculé par `binom.test()` :

| Grandeur | Tableau | Recalcul |
|---|---|---|
| graine 20260831, B = 9 999 | K = 974 sur 9 999, p = 0,0975, ALERTE | (1 + 974) / 10 000 = 0,0975 |
| même graine, B = 4 999 (`20261022-issue325-b-dossier.md`, l. 344 et 363) | 0,0926 ± 0,0041, ALERTE | 463 / 5 000 = 0,0926 |
| même graine, B = 999 (références) | 0,1050 ± 0,0097, OK | non refait |
| cinq graines | 4 993 / 49 995 = 0,09987 ; [0,09644 ; 0,10337] | [0,096444 ; 0,103372] |
| quatre graines (déjà au document) | 4 019 / 39 996 = 0,10049 ; [0,09665 ; 0,10442] | [0,096648 ; 0,104418] |

- **Emplacement** : `sec:nature`, l. 8235, après « `ECHEC` est exclu ». **Texte** : G1.
- **Motif d'exclusion** : ce sont les tirages de cette graine, à B = 999 et 4 999, qui ont fait choisir ce cas (effet de sélection).
- **Surface** : `fiche:grubbs` n'est pas à changer (elle dit déjà le verdict fragile). Suivi `II.md`, l. 133 : la mention « Non repris » devient périmée (§ 5.2).

## 4. #668 — sources non lues (CV-21, CV-22, m-33, m-35, m-36)

### 4.1 Règle appliquée

1. *Mention* : les trois notices de CV-21 reçoivent « texte non relu par le projet » (S1, S2, S4) ; Koenker aussi, dans la même notice (S3).
2. *Phrase de tête de `sec:biblio`* (P1). L'ancienne disait des articles fondateurs qu'« ils établissent la statistique et sa loi » : elle prêtait un contenu à toutes les notices `\refl`, dont une trentaine non lues et sans mention (Gosset, Fisher, White, Goldfeld et Quandt, Kolmogorov, Cook 1977…). La nouvelle donne la **liste fermée de ce qui a été lu** et déclare le reste non relu. Elle évite une trentaine de mentions, que `fiche:spearman` et d'autres n'ont pas la place de porter.
3. *Vitesses* : « résultat classique, non relu ».
4. *Portée* : « d'après son titre » quand seule la notice est connue ; « d'après son résumé, seul lu » quand le dépôt l'atteste ; « une source secondaire lui attribue » quand elle est identifiée.

### 4.2 Portées corrigées et ce qui a été vu

| Source | Contenu affirmé | Ce qui a été vu (pièce du dépôt) | Texte |
|---|---|---|---|
| Berry 1941 ; Esseen 1942 | vitesse et forme de la borne | rien ; notice du `.tex` | P2 |
| Callaert et Janssen 1978 | le théorème s'applique, vitesse | rien ; notice | P3, C7 |
| Mann 1945 | « établit la statistique » | notice Crossref | P3, S1 |
| Chernoff 1954 | mélange à la frontière | page de l'éditeur (bloc-4, § 7) | P4, C24 |
| Self et Liang 1987 | généralise Chernoff, mélange | copie de cours tierce, non retenue comme source (bloc-1, § 7) | P4, C24 |
| Kendall et Gibbons 1990 ; Kendall 1975 | « référence courante », résultat implémenté | rien | P5, S1, C28 |
| Gibbons et Pratt 1975 | définitions concurrentes, « discutées par » | rien (bloc-3 : non vérifié) | P6, C27 |
| Wald et Wolfowitz 1940 | « établit le test » | notice ; renvoi de Swed et Eisenhart, lu | P8 |
| Spearman 1904 | « établit le coefficient » | notice | P7 |
| Pitman 1937 ; DiCiccio et Romano 2017 | « ne dit rien de… » (négatif invérifiable) | notice ; résumé | P9, P10 |
| Efron 1979 | « ne démontre pas », « n'établit pas la consistance » | rien | P11, P13 |
| Jöckel 1986 ; Marriott 1979 (**m-35**) | quantifient la perte, fondent le choix de B | rien ; titres | P12 |
| Bickel et Freedman 1981 ; Singh 1981 (**m-33**) | démontrent la validité, « fondent l'emploi ici » | notices sur les pages de l'éditeur | P13, P33, C8, C9, C10 |
| Hall 1992 | explique pourquoi le bootstrap améliore | rien ; titre | P14, P33, C8, C9 |
| Crainiceanu et Ruppert 2004 | lois exactes, représentation spectrale | résumé vérifié (bloc-4, § 4.9) | P15, C23 |
| Atkinson 1981 | construction de l'enveloppe | documentation de `halfnorm`, paquet `binomTools` (bloc-4, § 7) | P16, C25 |
| Aldor-Noiman et al. 2013 | bandes simultanées, « soutient la distinction » | rien ; titre | P17 |
| Cox 1958 ; Buehler 1959 | principe, et ce qu'elles « ne traitent pas » | Cox par Reid (2022) ; Buehler, copie de cours tierce (bloc-1, § 7) | P18, C30, C31 |
| Bowman et Shenton 1975 | « documente la lenteur de convergence » | rien ; titre | P19, C1 à C6 |
| Jarque et Bera 1980, 1987 | version complète contre forme abrégée | rien (bloc-3 : non vérifié) | P19 |
| Shapiro, Wilk et Chen 1968 | « documente leur faiblesse en très petit échantillon » | existence seule (bloc-3, § 7) | P20, C20 |
| Ramsey 1969 ; Maddala 2001 | résidus BLUS ; forme usuelle | notice ; rien | P21 |
| Milliken et Graybill 1970 | loi F exacte de RESET | résultat par Stewart (1998, EWP 9811) ; notice *JASA* non confirmée (bloc-2, § 7) | P22, P23, C12 à C15 |
| Bollen et Jackman | « ne disent rien du taux » | sources secondaires | P24 |
| Bland et Altman 1994 | principe du sens fixé d'avance | rien ; titre | P25 |
| Hoenig et Heisey 2001 | critique de la puissance a posteriori | **résumé lu** (bloc-2) : le `.tex` disait « données bibliographiques seules », moins que ce qui a été fait | P26, P27 |
| Carroll et Ruppert 1988 | contenu de la monographie | existence, notices | P28 |
| Wüthrich et Merz 2008, ouvrage | « cadre théorique complet » | rien ; titre | P29 |
| England et Verrall 2002 (**m-36**) | « seul possible ici », « fonde la nature » | notices RePEc et Cambridge | P30, C11 |
| Barnett et Zehnwirth 2000 | discussion des exposants 0, 1, 2 | rien ; titre | P31, C22 |
| Littérature en général | « études portant sur des tailles supérieures » | aucune pièce | P32 |
| Royston 1992 | transformation, domaine « documenté par son auteur » | résumé (bloc-3) ; aide de `shapiro.test()` relue ce jour : domaine 4 à 11, qui cite Royston (**1995**) | P34, C19, C21 |
| Levene 1960 ; Brown et Forsythe 1974 | robustesse de la médiane | rien | C16 |
| Andrews 1993 | table de la loi de sup-F | rien | C17 |
| Ljung et Box 1978 | « présentent leur statistique comme… » | rien | C18 |
| Dallal et Wilkinson 1986 | domaine p < 0,10 | documentation IMSL (bloc-3) | C29 |
| Nocedal et Wright 2006 | renvoi au chapitre 16 | aucune trace de lecture | C26 |

**RESET : le document n'a plus besoin de Milliken et Graybill.** Le modèle contraint a un seul régresseur, sans constante : ŷ_t² et ŷ_t³ engendrent avec x_t l'espace fixe {x, x², x³} dès que β̂ ≠ 0, et F est la statistique usuelle de deux restrictions à régresseurs fixés [V, algèbre ; la rubrique 1 de la fiche le disait déjà]. C15 le démontre en une phrase.

**Portées relues et laissées** : Best et Roberts, Thompson, Dwass et Hope, Westfall et Young, Clopper et Pearson, Bradley, Holm, McNemar, Davies et al., Belsley et al., Lehmann et Romano, Taylor et Ashe, Koenker (mention présente, contenu rapporté à une source identifiée ou redémontré par le calcul). Les phrases « ne dit rien du niveau des tests du moteur » (Holm, McNemar, Bradley) sont vraies par construction.

### 4.3 Concordance de l'inventaire (`docs/references/inventaire-non-relu.md`)

[V, recherche des titres et des auteurs du `.tex` dans l'inventaire] **Six textes cités et absents** :

| Texte | Lieu du `.tex` | Statut | Classe |
|---|---|---|---|
| J. Chang, P. Hall, *Biometrika*, 102(1), 2015 | l. 21891, `sec:boot-mw` | [P+] prépublication arXiv:1408.6327v1 lue (`docs/revues/20261120-s6-trapeze/`) | B |
| R. A. Fisher, *The goodness of fit of regression formulae…*, *JRSS*, 85(4), 1922 | l. 11358 | [NV] | C |
| J. Nocedal, S. J. Wright, *Numerical Optimization*, 2ᵉ éd., 2006 | l. 13685 | [NV] | C |
| B. E. Hansen, *JBES*, 15(1), 1997 | l. 14279 | [P] page de l'auteur (bloc-4) | C |
| J. P. Royston, *A toolkit…*, *The Statistician*, 42(1), 1993 | l. 12659 | [P] existence (bloc-3) ; cité pour être écarté | C |
| Royston, 1983 (Box-Cox, d'après le manuel Stata) | l. 12637 | [NV], notice absente du `.tex` (comme Stevens, 1939) | C |

**Quatre statuts contredits par la revue du 15/10** (`bloc-4.md`, § 7), à passer de [NV] à [P] : Chernoff 1954, Crainiceanu et Ruppert 2004 (résumé), Atkinson 1981 (source secondaire), Ploberger et Krämer 1992 (notice, sources secondaires).

Bilan recompté :

| Statut | A | B | C | Total |
|---|---|---|---|---|
| [P+] | 2 | 3 | 0 | 5 |
| [P] | 13 | 33 | 7 | 53 |
| [NV] | 2 | 38 | 18 | 58 |
| **Total** | 17 | 74 | 25 | **116** |

À écrire en outre dans l'inventaire : une ligne de mise à jour datée (avant : 110, dont [P+] 4, [P] 47, [NV] 59) ; pour Mann, Cox et Stuart, Breusch et Pagan, « mention portée au `\refl` » ; pour Hoenig et Heisey, « résumé lu » désormais concordant. La classe A ne change pas (17 notices, lecture : #675).

## 5. Mineurs de #672

### 5.1 État et vérification

| N° | Lieu à `21d482d` | Défaut vérifié | Texte |
|---|---|---|---|
| m-1 | `mw:m1a`, l. 17285 | [V] `diff` des deux tableaux : seuls l'en-tête et la durée diffèrent ; celui du 26/11 est sur arbre propre | m-1 |
| m-2 | `mw:m1d`, l. 17776 et 17840 | [V] `sortie_mesure_am.txt` : 918, 582 et 254 réplications sur 999 ; perturbation relative de A au plus 2,46·10⁻¹⁰. **Commentaire du moteur : fait** (`7036ff9`, l. 14325-14333) | m-2a, m-2b |
| m-3 | `sec:boot-mw`, l. 6762 | [V] f̂_j et Ĉ ne lisent aucun σ̂² ; aussi `CONTEXT.md` l. 266 | m-3, § 2.5 |
| m-4 | l. 16272 et 16635 | [V] `mw_residus()` écarte la colonne dégénérée | m-4a, m-4b |
| m-5 | `mw:m1`, l. 17122 | [V] phrase sans verbe | m-5 |
| m-10 | `fiche:durbin-watson`, l. 13261 | [V] `stat_dw()` centre (`R/engine.R:3008`). Même écriture dans `mw:m3dw` : alignée | m-10, m-10b |
| m-11 | index, l. 1370 | [V] z_t / z_1 tend vers ±1 en probabilité, quel que soit le couplage ; seule la convergence en probabilité est établie. **Moteur (l. 3139) et test (l. 10) : faits** (`7036ff9`) | m-11 |
| m-12 | index, l. 1348 | [V] `TS_COMPLET` du script : treize T, chacun aux deux seuils, soit les 26 couples cités plus bas | m-12 |
| m-13 | `sec:lecture-conjointe`, l. 20020 | [V] 0,757 contre 0,960 ; 0,520 contre 0,780 ; niveaux 0,090 et 0,328 (tableaux F1) | m-13 |
| m-14 | même section, l. 20003 | [V] 100 décisions (60 + 40) ; p de 0,0201, 0,0259 et 0,0444 ; 168 / 300, borne basse 0,5018 ; McNemar exact à 300 paires : puissance 0,78 pour un écart de 0,08 si décisions indépendantes, 0,86 à une corrélation de 0,2 | m-14 |
| m-16 | `fiche:p-famille`, l. 20144 | [V] contredit « Ce que la règle ne fait pas » (l. 8020) | m-16 |
| m-29 | `fiche:qqnorm`, l. 15557 et 15562 ; aussi `fiche:shapiro-francia`, l. 12649 | [V] égalité à T = 8 et 10, écart à T = 11, 12 et 20 ; défaut de `ppoints()` | m-29a à m-29d |
| m-30 | l. 4500 ; aussi l. 16622 | [V, algèbre] Σ_i √C(i,j) r(i,j) = 0 par définition de f̂_j | m-30a, m-30b |
| m-34 | l. 20820 | [V] `usp_ajuster()` : une passe, `factr = 1e2` (`R/engine.R:2279`) | m-34 |
| m-37 | `mw:m3dw`, l. 19054 ; aussi tête de `sec:mwm3`, l. 18544 | [V] l'indépendance est mesurée sous H0 seule, et les profils du même alinéa montrent des écarts auxquels les deux lignes réagissent (0,879 et 0,432 ; 0,216 et 0,204) | m-37a, m-37b |
| m-57 | figure `fig:archi` et `fig:annexe-chapeau` | [V] `run_engine()` appelle `engine_valider_declarations()` avant l'aiguillage ; ses motifs passent en tête (l. 18369, 19192). Elle ne valide pas `nature_donnees`, elle en tient compte | m-57a à m-57d |

La figure de m-57 a été compilée et regardée : une première version débordait de la page. **Garder les largeurs de nœud données** (136 mm et 116 mm).

### 5.2 Entrées de suivi (`docs/suivi-documentation/`)

- **`I.md`** — `sec:notations` : #664, ancien texte de l. 4044 et décision CV-1 ; m-30a. `sec:archi` : m-57. `sec:inventaire` : m-11, m-12.
- **`II.md`** — `sec:nature` : #666, décision CV-15 ; la note du 27/11 « Non repris (contexte, effet de sélection, Q7) » est à dire remplacée. `sec:t8` : alinéa nouveau, mesure renvoyée à #676. `sec:boot-mw` : m-3, m-36. `tab:nature`, `tab:conv` : reformulations de Jarque-Bera, RESET, Mann-Kendall.
- **`III-H.md`** — `fiche:durbin-watson` (m-10), `fiche:qqnorm` et `fiche:shapiro-francia` (m-29), `fiche:reset`, `fiche:shapiro-wilk`, mentions S1 à S4.
- **`III-M.md`** — `mw:m1` (m-5), `mw:m1a` (m-1), `mw:m1d` (m-2, avec les chiffres 254 à 918 sur 999 et 2,46·10⁻¹⁰, et leur fichier, que le `.tex` ne porte pas), `mw:m3dw` et `sec:mwm3` (m-37), `sec:lecture-conjointe` (m-13, m-14 avec le calcul de McNemar), `fiche:p-famille` (m-16).
- **`IV.md`** — `sec:biblio` : portées retirées, décisions CV-21 et CV-22 ; `sec:calibration-mc` : m-33, m-34 ; `sec:synthese` : V19.

### 5.3 Commentaires du moteur ou des tests

Aucun à faire pour m-2 et m-11. Un seul reste discordant : `R/engine.R:16681-16682`, « aucun bootstrap PARAMETRIQUE n'est possible » (même glissement que m-36). Commentaire sans effet, critère ADR 0018 : aucun. À corriger seulement si un commit `moteur:` a lieu dans B5.

## 6. Passages communs avec #665 et #667

| Passage | Ici | Autre consultation | Consigne |
|---|---|---|---|
| `sec:boot-mw`, alinéa « Colonne J−1 d'un trapèze » | m-3, début de l'alinéa | #665 et m-6, phrases « Statut » (l. 6794-6800) | phrases disjointes, compatibles |
| `mw:m1d`, rubriques 6 et 7 | m-2a, m-2b : 12 478 → 12 632 caractères | #665 peut y ajouter une phrase | **marge : 168 caractères** sur 12 800 ; si #665 en demande plus, abandonner m-2b (gain 116) |
| `fiche:qqnorm` | m-29, C25 : 10 494 → 10 495 | #667, règle de lecture des bandes | **marge : 5 caractères** ; #667 doit compenser, ou placer sa règle en tête de `sec:graphiques` |
| ADR 0014 | annotation du § 2.6 | #667, « n'est mesuré par rien » | une seule annotation, deux points |
| ADR 0005 | rien | #665 | — |

## 7. Faits nouveaux, sans question

1. **À δ < 1, la réserve de CV-1 s'étend à toutes les lignes de la section C** (§ 2.3). La fiche CV-1 ne nommait que les lignes fondées sur le volume. La décision n'est pas rouverte : elle déclare et mesure. La mesure de #676 devrait couvrir un plan à δ < 1 et au moins une ligne du groupe (b), comme témoin.
2. **L'inventaire des non-relus passe de 110 à 116** : écarts antérieurs à cette branche. Le nombre 110 est cité dans la fiche CV-22 de la revue, texte daté qui ne se réécrit pas.

## 8. Textes de remplacement

Format : identifiant, `\label` (fiche englobante, sinon dernier ancrage qui précède), lignes à `21d482d`. « Ancien » donne le début et la fin du passage remplacé, qui est la plage de lignes **entière** sauf mention « partiel » ; le texte ancien exact et complet est dans `actuary-2-editions.json` (champs `id`, `issue`, `label`, `lignes`, `ancien`, `nouveau`), qui permet l'application mécanique.

### 8.1 #664

**V1** — `sec:notations`, l. 4044 à 4045

Ancien : `les $Y_t$ étant indépendants conditionnellement aux $x_t$ (hypothèse que l'annexe~XVII n'é …` jusqu'à `… pose la forme additive en~$t$ du montant à minimiser de B(6) et C(6)).`

```latex
les $Y_t$ étant, en méthode de primes, indépendants conditionnellement à la série des $x_t$. En
méthode de réserve n\textsuperscript{o}~1, la définition des données contredit cette indépendance,
et l'outil suppose la factorisation séquentielle énoncée à la fin de cette sous-section (volumes
prédéterminés). L'annexe~XVII n'énonce ni l'une ni l'autre~: ce sont des hypothèses de l'outil, que
suppose la forme additive en~$t$ du montant à minimiser de B(6) et C(6).
```

**V2** — `sec:notations`, l. 4066 à 4067

Ancien : `paramètres ne dépendent de $t$ que par $x_t$. Sachant les $x_t$, les ratios sont indépenda …` jusqu'à `… ais ne sont identiquement distribués que si $\pi_t$ est constant, soit`

```latex
paramètres ne dépendent de $t$ que par $x_t$. Les ratios ont donc même espérance~$\beta$~; en
section~B, ils sont indépendants sachant les $x_t$~; en section~C, la loi de chacun sachant le passé
ne dépend que de~$x_t$. Ils ne sont identiquement distribués que si $\pi_t$ est constant, soit
```

**V3** — `sec:notations`, l. 4071 à 4072

Ancien : `modèle, et H3 ne se teste pas sur les $\ln r_t$ mis en commun (sections~\ref{sec:base-resi …` jusqu'à `… et~\ref{sec:h3}).`

```latex
modèle, et H3 ne se teste pas sur les $\ln r_t$ mis en commun (sections~\ref{sec:base-residus}
et~\ref{sec:h3}).

\phantomsection
\label{sec:volumes-predetermines}
\emph{Réserve n\textsuperscript{o}~1~: volumes prédéterminés.} C(1)(a) définit $y_t$ comme la somme
de la meilleure estimation, établie à la fin de l'exercice, de la provision pour les sinistres qui
étaient à payer à son début, et des paiements de l'exercice pour ces sinistres~; C(1)(b) définit
$x_t$ comme la meilleure estimation de la provision pour sinistres à payer au début de l'exercice~;
les exercices sont consécutifs (C(2)(b)). La provision d'ouverture $x_{t+1}$ couvre donc, avec les
sinistres survenus pendant l'exercice~$t$, ceux dont la provision de clôture est un terme
de~$y_t$~: les deux grandeurs partagent ce terme, à une réestimation près entre clôture et
ouverture, et connaître $x_{t+1}$ renseigne sur~$y_t$. La part commune est d'autant plus grande que
le segment se liquide lentement. Les volumes de la section~C sont ainsi \emph{prédéterminés},
connus au début de l'exercice mais dépendants des montants antérieurs, et non fixés.
\emph{Hypothèse de l'outil}~: sachant $x_t$ et les exercices antérieurs, $Y_t$ suit la loi
ci-dessus, qui ne dépend du passé que par~$x_t$ (factorisation séquentielle)~; $\bar x$, moyenne de
tous les volumes, y compris de ceux qui suivent l'exercice~$t$, y est tenu pour une constante, ce
qui ne compte que si $\delta < 1$. Le montant à minimiser de C(6) correspond alors au produit des
lois de $Y_t$ sachant~$x_t$, les facteurs propres aux volumes étant laissés de côté. Rien ne change
dans le calcul de C(4) à~C(6), ni donc dans $\sigma_{\mathrm{USP}}$~; ce que cela change pour les
tests est dit en section~\ref{sec:t8}. En méthode de primes, aucun terme de $y_t$ n'entre dans la
définition de $x_{t+1}$ (B(1))~; un lien économique y reste possible (révision des tarifs, primes de
réassurance) et n'est pas examiné.
```

**V4** — `sec:t8`, l. 8426 à 8427

Ancien : `\item \textbf{Niveau conditionnel à l'admission du triangle des p-values de Monte-Carlo de …` jusqu'à `… rich.} Leur loi de référence inclut les réplications à réserve simulée`

```latex
  \item \textbf{Réserve n\textsuperscript{o}~1~: lignes dont le niveau n'est pas établi.} Les lois de
  référence de la branche lognormale, exactes, de permutation, de Student ou simulées par
  \code{usp\_simuler()}, tiennent la série des volumes pour fixée, et les mesures de niveau et de
  puissance du document sont faites à volumes fixés. En section~C, les volumes sont
  prédéterminés~: $x_{t+1}$ dépend de $y_t$ par la définition des données
  (section~\ref{sec:notations}, p.~\pageref{sec:volumes-predetermines}).
  \emph{(a)~Lignes qui croisent pertes et volumes}~: ces lois n'y sont pas fondées, et le niveau
  n'est pas établi, quel que soit $\hat\delta$. Ce sont celles de la
  section~\ref{sec:volumes-constants}, qui régressent sur le volume ou partitionnent par lui~:
  nullité de la constante (\code{test\_intercept()}), TOST (\code{test\_tost\_intercept()}), test de
  Pitman sur la pente (\code{usp\_permutation\_pente()}), test de Student sur la pente, Fisher et
  $R^2$ (\code{test\_lm\_complet()}~; le $R^2$ n'a pas de p-value), RESET (\code{test\_reset()}),
  Spearman ratio contre volume et Smirnov (\code{usp\_tests()}), Breusch--Pagan studentisé
  (\code{test\_breusch\_pagan()}) et original (\code{test\_breusch\_pagan\_original()}), White
  (\code{test\_white()}), Goldfeld--Quandt (\code{test\_goldfeld\_quandt()}) et Brown--Forsythe
  (\code{test\_brown\_forsythe()}). S'y ajoutent le rapport de
  vraisemblance aux deux bornes de~$\delta$ (\code{usp\_lr\_delta()}), qui lit la relation entre
  dispersion et volume, et, par leurs membres, la p de famille de~H1 et la p globale
  (\code{engine\_p\_famille()}). Six peuvent porter un verdict~: constante, TOST, Pitman, RESET,
  Spearman ratio contre volume et Breusch--Pagan studentisé. Leur niveau peut s'écarter du
  nominal~; ni le sens ni l'ampleur de l'écart ne sont mesurés sur les lignes de l'outil, et aucune
  source lue ne traite ce point pour l'annexe~XVII. Les natures \code{exacte} de Spearman ratio
  contre volume et \code{exacte par permutation} de la pente, comme la p-value exacte de Smirnov,
  supposent les volumes fixés~: elles ne sont pas fondées en section~C.
  \emph{(b)~Lignes que ce mécanisme ne touche pas à $\delta = 1$.} Sous la factorisation
  séquentielle, la loi de $r_t$ sachant le passé ne dépend alors ni de~$t$ ni des volumes~: les
  $r_t$ sont i.i.d., quelle que soit la dépendance des volumes au passé (résultat exact, argument
  élémentaire). À $\hat\pi_t$ constant, les vingt-trois autres statistiques
  d'\code{USP\_CATALOGUE\_MC} ne lisent que les $r_t$, ou les $z_t$, alors fonction affine des
  $\ln r_t$~: Spearman ratio contre temps, Mann--Kendall, Cox--Stuart, tests de normalité
  de~H3, Durbin--Watson, Ljung--Box, suites, Bartels, sup-F, OLS-CUSUM, Grubbs, et les variantes sur
  ratios bruts. Leur loi y est celle qu'elles ont à volumes fixés~; seul le classement par le régime
  de $\hat\delta$, qui lit les volumes, peut ne pas y être le même.
  \emph{(c)~À $\delta < 1$}, $\pi_t$ dépend de $x_t$, et le bootstrap paramétrique à volumes fixés
  n'est fondé en section~C pour aucune ligne~: l'utilisateur, qui ne connaît que $\hat\delta$, ne peut
  écarter ce cas. L'intervalle bootstrap de $\sigma_{\mathrm{USP}}$, simulé de même, appelle la même
  réserve.
  \item \textbf{Niveau conditionnel à l'admission du triangle des p-values de Monte-Carlo de la
  méthode Merz--Wüthrich.} Leur loi de référence inclut les réplications à réserve simulée
```

**V5** — `sec:modele-auxiliaire-spec`, l. 7196 à 7197

Ancien : `écarte $x_t$ pour colinéarité, les lignes concernées sont non applicables …` jusqu'à `… on~\ref{sec:modele-auxiliaire-regles}). Avec $\hat b = S_{xy}/S_{xx}$,`

```latex
écarte $x_t$ pour colinéarité, les lignes concernées sont non applicables
(sous-section~\ref{sec:modele-auxiliaire-regles}). En réserve n\textsuperscript{o}~1, la
condition~(i) n'est pas seulement non testée~: la définition des données la contredit
(section~\ref{sec:notations}, p.~\pageref{sec:volumes-predetermines}). Avec $\hat b = S_{xy}/S_{xx}$,
```

**V6** — `fiche:procedure-mc`, l. 6534 à 6535

Ancien : `constitue une approximation suffisante du vrai modèle sous $H_0$ (bootstrap \emph{paramétr …` jusqu'à `… par opposition au rééchantillonnage non paramétrique).`

```latex
constitue une approximation suffisante du vrai modèle sous $H_0$ (bootstrap \emph{paramétrique},
par opposition au rééchantillonnage non paramétrique). Dans la branche lognormale, les volumes sont
en outre tenus pour fixés, ce que la définition des données contredit en réserve
n\textsuperscript{o}~1 (section~\ref{sec:t8}).
```

**V7** — `fiche:procedure-mc`, l. 6689 à 6690

Ancien : `transposition au présent modèle, à volumes fixés et à $\hat\delta$ souvent au bord, n'est  …` jusqu'à `… démontrée. La validité du`

```latex
transposition au présent modèle, à volumes tenus pour fixés et à $\hat\delta$ souvent au bord, n'est
pas démontrée. La validité du
```

**V8** — `fiche:procedure-mc`, l. 6662 à 6664

Ancien : `intérieur est un \emph{constat de simulation} sur deux jeux à $T = 8$, J2 et J3 (les 75 …` jusqu'à `… \textsuperscript{o}~1, que la mesure ne couvre pas, est une hypothèse.`

```latex
intérieur est un \emph{constat de simulation} sur deux jeux à $T = 8$, J2 et J3 (les 75
réplications intérieures de J1 sont descriptives~; section~\ref{sec:calibration-mc}), non un résultat, et son extension à la méthode de réserve
n\textsuperscript{o}~1, que la mesure ne couvre pas et dont les volumes ne sont pas fixés
(section~\ref{sec:t8}), est une hypothèse.
```

**V9** — `sec:t8`, l. 8425

Ancien : `la méthode de réserve n\textsuperscript{o}~1, que la mesure ne couvre pas, reste une hypot …` jusqu'à `… extsuperscript{o}~1, que la mesure ne couvre pas, reste une hypothèse.`

```latex
  la méthode de réserve n\textsuperscript{o}~1, que la mesure ne couvre pas, reste une hypothèse
  (volumes prédéterminés, alinéa suivant).
```

**V10** — `sec:calibration-mc`, l. 20705 à 20706

Ancien : `méthode de réserve n\textsuperscript{o}~1~; pour cette dernière, que la mesure ne couvre p …` jusqu'à `… s de primes, J3 un plan synthétique), c'est une hypothèse~; la méthode`

```latex
méthode de réserve n\textsuperscript{o}~1~; pour cette dernière, que la mesure ne couvre pas (J1 et
J2 sont des modèles de primes, J3 un plan synthétique, tous à volumes fixés, alors qu'ils sont
prédéterminés en section~C~; section~\ref{sec:t8}), c'est une hypothèse~; la méthode
```

**V11** — `sec:base-residus`, l. 10316 à 10317

Ancien : `ailleurs). \textbf{À $\hat\pi_t$ constant}, ces lois sont exactes au sens de l'outil (sect …` jusqu'à `… ionnel à $M\varepsilon$ et les $r_t$ sont i.i.d. \textbf{À $\hat\pi_t$`

```latex
ailleurs). \textbf{À $\hat\pi_t$ constant}, ces lois sont exactes au sens de l'outil (section~\ref{sec:nature})~:
$z$ est proportionnel à $M\varepsilon$ et les $r_t$ sont i.i.d. Pour Smirnov et Spearman ratio contre
volume, qui croisent la série avec les volumes, elles supposent en outre ceux-ci fixés, ce qui
n'est pas fondé en réserve n\textsuperscript{o}~1 (section~\ref{sec:t8}). \textbf{À $\hat\pi_t$
```

**V12** — `sec:base-residus`, l. 10563 à 10565

Ancien : `L'indépendance est une propriété que le modèle attribue aux $Y_t$ …` jusqu'à `… deux bases testent donc la même hypothèse. \\`

```latex
L'indépendance est une propriété que le modèle attribue aux $Y_t$
\emph{conditionnellement} aux $x_t$~: elle se transmet aux trois séries (en réserve
n\textsuperscript{o}~1, à $\pi_t$ constant seulement, section~\ref{sec:t8}). Les
deux bases testent donc la même hypothèse. \\
```

**V13** — `fiche:student-pente`, l. 11216 à 11217

Ancien : `est restituée seulement. Les $x_t$ sont fixés~; ni normalité, ni homoscédasticité, ni form …` jusqu'à `…  hypothèse est l'hypothèse nulle, l'échangeabilité. La ligne teste une`

```latex
est restituée seulement. Les $x_t$ sont tenus pour fixés (réserve n\textsuperscript{o}~1~:
section~\ref{sec:t8})~; ni normalité, ni homoscédasticité, ni forme de
loi~: la seule hypothèse est l'hypothèse nulle, l'échangeabilité. La ligne teste une
```

**V14** — `fiche:student-constante`, l. 10998 à 10999

Ancien : `\emph{connus}, $x_t$ exogènes~; poids \emph{estimés} et pertes lognormales, aucune n'est v …` jusqu'à `… exactement. Nécessite $T \ge 3$`

```latex
\emph{connus}, $x_t$ exogènes (contredit en réserve n\textsuperscript{o}~1, section~\ref{sec:t8})~;
poids \emph{estimés} et pertes lognormales, aucune n'est vérifiée
exactement. Nécessite $T \ge 3$
```

**V15** — `sec:h4`, l. 13185 à 13186

Ancien : `Son adéquation suppose notamment l'indépendance des $Y_t$ conditionnellement aux $x_t$, sa …` jusqu'à `… : le critère est une somme de contributions par année, c'est-à-dire la`

```latex
Son adéquation suppose notamment l'indépendance des $Y_t$ conditionnellement aux $x_t$ (en
section~C, la factorisation séquentielle de la section~\ref{sec:notations},
p.~\pageref{sec:volumes-predetermines}), sans
autocorrélation résiduelle~: le critère est une somme de contributions par année, c'est-à-dire la
```

**V16** — `fiche:leviers`, l. 14676 à 14677

Ancien : `section~\ref{sec:nature})~: $h_t$ ne dépend que des volumes, que le modèle réglementaire t …` jusqu'à `… t sur lesquels aucune de ses hypothèses ne porte~; il n'existe donc ni`

```latex
section~\ref{sec:nature})~: $h_t$ ne dépend que des volumes, que l'outil traite comme des
covariables fixes et sur lesquels aucune hypothèse de l'annexe~XVII ne porte~; il n'existe donc ni
```

**V17** — `tab:conv`, l. 9100 à 9101

Ancien : `$H_0$ d'échangeabilité des $Y_t$, $x_t$ fixés~; aucune hypothèse de forme de loi & …` jusqu'à `… ous $H_0$ seule, non sous le modèle réglementaire~; rejet possible par`

```latex
$H_0$ d'échangeabilité des $Y_t$, $x_t$ fixés (non fondé en réserve n\textsuperscript{o}~1,
§\ref{sec:t8})~; aucune hypothèse de forme de loi &
Valide à $T = 8$ sous $H_0$ seule, non sous le modèle réglementaire~; rejet possible par
```

**V18** — `tab:nature`, l. 8650 à 8652

Ancien : `Inutile : l'exacte est calculable & Loi exacte sous $\pi_t$ constant~; niveau sachant $\ha …` jusqu'à `… tio / temps & LN & $S$ & Oui ($T\le 9$, sans ex \ae quo) & Oui & Oui &`

```latex
Inutile : l'exacte est calculable & Loi exacte sous $\pi_t$ constant et volumes fixés~; niveau sachant $\hat\pi_t$ constant mesuré en section~\ref{sec:base-residus}, non établi en réserve n\textsuperscript{o}~1 (section~\ref{sec:t8}) \\

Spearman ratio / temps & LN & $S$ & Oui ($T\le 9$, sans ex \ae quo) & Oui & Oui &
```

**V19** — `sec:volumes-constants`, l. 23219 à 23220

Ancien : `Monte-Carlo de la batterie dans sa loi sous le modèle ajusté, sans démontrer l'adéquation. …` jusqu'à `… \end{encadre}`

```latex
Monte-Carlo de la batterie dans sa loi sous le modèle ajusté, sans démontrer l'adéquation. En
réserve n\textsuperscript{o}~1, le niveau des lignes qui croisent pertes et volumes n'est pas établi
(section~\ref{sec:t8}).
\end{encadre}
```

### 8.2 #666

**G1** — `sec:nature`, l. 8233 à 8234

Ancien : `$\alpha$~: le verdict à $B$ infini est indécidable entre \code{ALERTE} et \code{OK}, et \c …` jusqu'à `… it $0{,}1005$, la situer par rapport à $\alpha$ à 99~\% demanderait de`

```latex
$\alpha$~: le verdict à $B$ infini est indécidable entre \code{ALERTE} et \code{OK}, et \code{ECHEC}
est exclu. Sous la graine des références elle-même, la relance donne $0{,}0926$ à $B = 4\,999$
(\code{docs/tableaux/}\allowbreak\code{20261022-}\allowbreak\code{issue325-b-dossier.md}) et
$0{,}0975$ à $B = 9\,999$, \code{ALERTE} dans les deux cas, là où les références, à $B = 999$,
donnent \code{OK}. Cette graine est exclue de la lecture parce que ce sont ses propres tirages, à
$B = 999$ et $4\,999$, qui ont désigné ce cas pour la mesure (effet de sélection)~; l'y joindre ne
change pas la conclusion~: sur les cinq graines, la p-value à $B$ infini est estimée à $0{,}0999$ sur
$49\,995$ tirages retenus, d'intervalle de Clopper--Pearson à 99~\% $[0{,}0964~;~0{,}1034]$, qui
contient encore $\alpha$. Si elle valait $0{,}1005$, la situer par rapport à $\alpha$ à 99~\% demanderait de
```

### 8.3 #668

**S1** — `fiche:mann-kendall`, l. 11750 à 11752

Ancien : `\refl{H.\,B. Mann, \emph{Nonparametric tests against trend}, \emph{Econometrica}, 13(3), 1 …` jusqu'à `… Londres, 1975.}`

```latex
\refl{H.\,B. Mann, \emph{Nonparametric tests against trend}, \emph{Econometrica}, 13(3), 1945,
p.~245--259 (notice vérifiée, texte non relu par le projet) ; M.\,G. Kendall, \emph{Rank
Correlation Methods}, 4\textsuperscript{e} éd., Griffin, Londres, 1975 (ouvrage non relu). La loi
exacte de $S$ est recalculée par l'outil (rubrique~5).}
```

**S2** — `fiche:cox-stuart`, l. 11824

Ancien : `\emph{Biometrika}, 42(1/2), 1955, p.~80--95.} …` jusqu'à `… \emph{Biometrika}, 42(1/2), 1955, p.~80--95.}`

```latex
\emph{Biometrika}, 42(1/2), 1955, p.~80--95 (texte non relu par le projet).}
```

**S2b** — `fiche:cox-stuart`, l. 11883 à 11884 (partiel)

Ancien : `Avantage~: loi exacte, sans normalité ni approximation asymptotique. \textbf{Limite rédhib …` jusqu'à `… petit $T$}~: seul le signe de`

```latex
Loi exacte, sans approximation asymptotique. \textbf{Limite rédhibitoire à
petit $T$}~: seul le signe de
```

**S3** — `fiche:breusch-pagan-koenker`, l. 11978 à 11979

Ancien : `$T R^2$ due à R.~Koenker, \emph{A note on studentizing a test for heteroscedasticity}, …` jusqu'à `… \emph{Journal of Econometrics}, 17(1), 1981, p.~107--112.}`

```latex
$T R^2$ due à R.~Koenker, \emph{A note on studentizing a test for heteroscedasticity},
\emph{Journal of Econometrics}, 17(1), 1981, p.~107--112. Textes non relus par le projet.}
```

**S4** — `fiche:breusch-pagan-1979`, l. 12085 à 12086

Ancien : `\refl{T.\,S. Breusch, A.\,R. Pagan, \emph{A simple test for heteroscedasticity and random …` jusqu'à `… fficient variation}, \emph{Econometrica}, 47(5), 1979, p.~1287--1294.}`

```latex
\refl{T.\,S. Breusch, A.\,R. Pagan, \emph{A simple test for heteroscedasticity and random
coefficient variation}, \emph{Econometrica}, 47(5), 1979, p.~1287--1294 (notice et résumé vérifiés,
texte non relu par le projet).}
```

**P1** — `sec:biblio`, l. 21622 à 21627

Ancien : `Les fiches de la partie~III citent les articles \emph{fondateurs} de chaque …` jusqu'à `… soutient dans le présent document.`

```latex
Les fiches de la partie~III citent les articles \emph{fondateurs} de chaque
test, pour le nom et l'origine de la statistique. Les affirmations relatives à la
\emph{qualité de l'approximation à $T = 8$} et à la \emph{validité du bootstrap}
relèvent en revanche d'une littérature distincte, rassemblée ici. Chaque entrée
précise la portée exacte de la référence, c'est-à-dire l'affirmation qu'elle
soutient dans le présent document.

\emph{Ce qui a été lu.} Ont été lus, en entier ou pour les pages citées~: Andrews (2000, version de
travail), Atkinson (1983), Chang et Hall (2015, prépublication), Cook et Weisberg (1982), Davison et
Hinkley (1997), Dwass (1957), Efron et Tibshirani (1993), Frisch et Waugh (1933), Ge, Dudoit et Speed
(2003), Grubbs (1950, 1969), Hoaglin et Welsch (1978, document de travail), Imhof (1961), Mack (1993,
1994, 1997, 1999), Merz et Wüthrich (2008, article), Rosner (1983), Swed et Eisenhart (1943),
Venter (1998), et, dans sa 12\textsuperscript{e} édition, le §~21.1 de l'ouvrage de Fisher cité à la
fiche~\ref{mw:m1a}. Les autres références, celles des fiches comprises, n'ont pas été relues sur le texte
intégral~: la définition et la loi employées sont celles qu'écrivent les fiches, et une propriété dite
\emph{classique} est rapportée sans avoir été contrôlée sur le texte cité.
```

**P2** — `sec:biblio`, l. 21637 à 21643

Ancien : `\emph{Portée.} Le théorème de Berry--Esseen est la référence qui permet …` jusqu'à `… chiffrée à $T = 8$. Textes non relus par le projet.`

```latex
  \emph{Portée.} Cités pour l'origine du théorème de Berry--Esseen. \emph{Résultat classique, non
  relu}~: vitesse $\mathcal{O}(T^{-1/2})$ de l'approximation normale d'une somme de variables
  indépendantes, sous une borne de la forme $C\rho/(\sigma^3\sqrt{T})$, où $C$ est une constante
  absolue et $\rho/\sigma^3$ le rapport du moment absolu d'ordre~3 au cube de l'écart-type. Ce rapport
  est au moins égal à~1 (inégalité de Jensen)~: le seul facteur
  $8^{-1/2} \approx 0{,}35$ n'est pas la valeur de la borne, et le document n'en tire aucune borne
  chiffrée à $T = 8$. Textes non relus par le projet.
```

**P3** — `sec:biblio`, l. 21653 à 21656

Ancien : `$1/9$). C'est par cette représentation, sous $H_0$ seulement, que le théorème s'applique~: …` jusqu'à `… pas sa vitesse de convergence.`

```latex
  $1/9$). Cette représentation, sous $H_0$ seulement, est de l'outil. L'article est cité pour la
  vitesse, d'après son titre~: \emph{résultat classique, non relu}, $\mathcal{O}(T^{-1/2})$ à une
  constante absolue et à un rapport de moments près~; ses conditions n'ont pas été contrôlées sur
  le texte, et aucune borne n'est chiffrée à $T = 8$. Texte non relu par le projet. Mann (1945, texte non relu) est
  cité pour la statistique seule.
```

**P4** — `sec:biblio`, l. 21664 à 21671

Ancien : `\emph{Portée.} Loi limite du rapport de vraisemblance quand le vrai paramètre …` jusqu'à `… 8$, où la mesure contredit le mélange. Textes non relus par le projet.`

```latex
  \emph{Portée.} Références auxquelles est attribuée la loi limite du rapport de vraisemblance
  quand le vrai paramètre est sur la frontière du domaine. \emph{Résultat classique}~: mélange
  $\tfrac12\chi^2(0) + \tfrac12\chi^2(1)$ pour un paramètre à la frontière, les autres étant
  intérieurs, sous des observations i.i.d.~; consulté, pour Self et Liang, sur une copie de cours
  que le projet ne retient pas comme source, et, pour Chernoff, sur la notice de l'éditeur. Il sert
  à la p-value du mélange, restituée pour mémoire à la fiche~\ref{fiche:rv-delta}~; ses hypothèses
  (i.i.d., $T \to \infty$) ne sont pas celles du modèle à $T = 8$, où la mesure contredit le
  mélange, et aucune vitesse de convergence n'en est tirée. Textes non relus par le projet sur la
  version publiée.
```

**P5** — `sec:biblio`, l. 21679 à 21684

Ancien : `\emph{Portée.} Les fiches citent aussi Kendall (1975, …` jusqu'à `… uvrages non relus par le projet~: le renvoi aux chapitres~4 et~5 de la`

```latex
  \emph{Portée.} Les fiches citent aussi Kendall (1975,
  4\textsuperscript{e} éd.). Les deux éditions sont citées pour l'origine de la statistique $S$ et de
  sa loi exacte, attribution usuelle. Ouvrages non relus par le projet~: le renvoi aux chapitres~4 et~5 de la
```

**P6** — `sec:biblio`, l. 21699 à 21703

Ancien : `\emph{Portée.} Référence sur les définitions concurrentes de la p-value …` jusqu'à `… r que le doublement est une convention~; le choix du moteur est motivé`

```latex
  \emph{Portée.} Référence usuelle, d'après son titre, sur l'interprétation des p-values, citée pour
  situer la convention du doublement retenue par \code{runs\_p\_exacte()}
  (fiche~\ref{fiche:suites-wald-wolfowitz})~: d'autres définitions de la p-value bilatérale existent,
  dont celle que la fiche écarte. Le choix du moteur est motivé
```

**P7** — `sec:biblio`, l. 21710 à 21711 (partiel)

Ancien : `\emph{Portée.} La référence Spearman (1904) établit le …` jusqu'à `… coefficient. L'algorithme AS~89`

```latex
  \emph{Portée.} Spearman (1904, texte non relu) est cité pour le
  coefficient. L'algorithme AS~89
```

**P8** — `sec:biblio`, l. 21691 à 21692 (partiel)

Ancien : `\emph{Portée.} Wald \& Wolfowitz (1940), déjà cité, établit le …` jusqu'à `… test~; Swed \& Eisenhart donne`

```latex
  \emph{Portée.} Wald \& Wolfowitz (1940, texte non relu), déjà cité, l'est pour le
  test~; Swed \& Eisenhart donne
```

**P9** — `sec:biblio`, l. 21728 à 21730

Ancien : `ni aucune propriété de puissance n'en est tiré au-delà. Elle ne dit rien de la puissance à …` jusqu'à `… simulation et non tiré de la littérature.`

```latex
  ni aucune propriété de puissance n'en est tiré au-delà. La puissance à
  $T = 8$ et le comportement du test sous les hypothèses nulles faibles de la fiche sont mesurés par
  simulation et non tirés de la littérature.
```

**P10** — `sec:biblio`, l. 21743 à 21745

Ancien : `vitesse n'en est tiré. Cadre asymptotique de couples i.i.d.~: la référence ne dit rien du …` jusqu'à `…  dépendance temporelle), mesuré par simulation (constat~C6). Le moteur`

```latex
  vitesse n'en est tiré. Elle n'est pas invoquée pour le
  comportement du test à $T = 8$, ni sous les hypothèses nulles faibles de la fiche (dispersion
  liée au volume, dépendance temporelle), mesuré par simulation (constat~C6). Le moteur
```

**P11** — `sec:biblio`, l. 21780 à 21782

Ancien : `pas relevées, et le texte de Hope n'a pas été relu par le projet. Efron (1979), référence …` jusqu'à `… cette propriété.`

```latex
  pas relevées, et le texte de Hope n'a pas été relu par le projet. Efron (1979, texte non relu),
  cité par les fiches pour l'origine du bootstrap, ne l'est pas pour cette propriété.
```

**P12** — `sec:biblio`, l. 21789 à 21791

Ancien : `\emph{Portée.} Ces travaux quantifient la perte de puissance …` jusqu'à `… a ligne (B) du tableau~\ref{tab:conv}. Textes non relus par le projet.`

```latex
  \emph{Portée.} Cités, d'après leurs titres, comme travaux sur l'effet d'un nombre fini de
  simulations sur un test de Monte-Carlo. Aucun résultat n'en est tiré~: la ligne~(B) du
  tableau~\ref{tab:conv} repose sur la loi binomiale du nombre de dépassements
  (section~\ref{sec:deuxerreurs}), et le choix de $B$ sur la granularité $1/(B+1)$ et sur l'erreur de
  Monte-Carlo qui en résulte (même section, fiche~\ref{fiche:procedure-mc}), non sur ces textes.
  Textes non relus par le projet.
```

**P13** — `sec:biblio`, l. 21822 à 21827

Ancien : `\emph{Portée.} Efron (1979), référence fondatrice du bootstrap citée par …` jusqu'à `… on relus par le projet (notices vérifiées sur les pages de l'éditeur).`

```latex
  \emph{Portée.} Références usuelles de la validité asymptotique du bootstrap. \emph{Résultat
  classique, non relu}~: il est rapporté pour le bootstrap non paramétrique d'échantillons i.i.d.,
  dans des cadres réguliers, et quand $T \to \infty$. Sa transposition au bootstrap paramétrique du
  présent modèle n'est pas démontrée (fiche~\ref{fiche:procedure-mc})~: ces articles ne fondent donc
  pas l'emploi du bootstrap ici, et n'en disent rien à $T = 8$, où le niveau n'est connu que par la
  mesure (section~\ref{sec:calibration-mc}). Textes non relus par le projet (notices vérifiées sur
  les pages de l'éditeur).
```

**P14** — `sec:biblio`, l. 21832 à 21835

Ancien : `\emph{Portée.} Hall (1992) est l'ouvrage de référence sur les …` jusqu'à `… n \& Hinkley (1997) traite spécifiquement du bootstrap paramétrique et`

```latex
  \emph{Portée.} Hall (1992) est cité, d'après son titre, comme ouvrage usuel sur les raffinements
  d'ordre supérieur du bootstrap~; ouvrage non relu
  par le projet, dont aucun résultat ni aucune page n'est tiré. Davison \& Hinkley (1997) traite spécifiquement du bootstrap paramétrique et
```

**P15** — `sec:biblio`, l. 21912 à 21915

Ancien : `\emph{Portée.} Lois à distance finie et asymptotique du rapport de …` jusqu'à `… écartent du mélange $\tfrac12\chi^2(0) + \tfrac12\chi^2(1)$. Le modèle`

```latex
  \emph{Portée.} D'après son résumé, seul lu~: loi à distance finie du rapport de
  vraisemblance pour un composant de variance testé à sa borne dans un modèle
  linéaire mixte, mélange $\tfrac12\chi^2(0) + \tfrac12\chi^2(1)$ jugé mauvais en simulation, et cadre
  de Self et Liang limité à des sous-vecteurs i.i.d. Le modèle
```

**P16** — `sec:biblio`, l. 21927 à 21931

Ancien : `\emph{Portée.} Atkinson (1981) construit l'enveloppe d'un graphique de …` jusqu'à `… construction de l'enveloppe du QQ-plot, lue dans les`

```latex
  \emph{Portée.} Une source secondaire (documentation de la fonction \emph{halfnorm} du paquet R
  \emph{binomTools}) attribue à Atkinson (1981) l'enveloppe d'un graphique de
  probabilité des résidus construite par simulation sous le modèle ajusté, chaque
  échantillon simulé étant réajusté~: l'enveloppe reproduit ainsi la loi des
  résidus estimés et non celle d'un échantillon indépendant. C'est la
  construction de l'enveloppe du QQ-plot, lue dans les
```

**P17** — `sec:biblio`, l. 21937 à 21943

Ancien : `Aldor-Noiman et al. (2013) construit des bandes …` jusqu'à `… l'enveloppe globale à $B$ fini~: les proportions de sortie de bande et`

```latex
  Aldor-Noiman et al. (2013) est cité, d'après son titre, comme article sur un graphique de test de
  la normalité~; la distinction, faite dans la même fiche, entre bande ponctuelle et bande
  simultanée n'en dépend pas, et la construction du moteur n'en est pas tirée. Aucune source lue
  ne chiffre le comportement de ces bandes pour des résidus
  d'un modèle à trois paramètres estimés sur $T = 8$ observations, ni le niveau
  réel de l'enveloppe globale à $B$ fini~: les proportions de sortie de bande et
```

**P18** — `sec:biblio`, l. 21996 à 22000

Ancien : `\emph{Portée.} Références de principe sur l'inférence conditionnelle~: une …` jusqu'à `…  $T = 8$~; elles ne fondent pas la p-value conditionnelle au régime de`

```latex
  \emph{Portée.} Références auxquelles est usuellement rapporté le principe de l'inférence
  conditionnelle (pour Cox, d'après une source secondaire~; pour Buehler, d'après une copie de cours
  que le projet ne retient pas comme source)~: une
  procédure calibrée sur sa loi marginale peut être mal calibrée
  conditionnellement à un événement observable, d'où l'idée de conditionner.
  Elles ne sont invoquées ni pour le bootstrap paramétrique, ni pour un paramètre au bord, ni
  à $T = 8$~; elles ne fondent pas la p-value conditionnelle au régime de
```

**P19** — `sec:biblio`, l. 22024 à 22029

Ancien : `\emph{Portée.} Bowman \& Shenton documente la lenteur de …` jusqu'à `… me abrégée~: les deux sont conservées. Textes non relus par le projet.`

```latex
  \emph{Portée.} Bowman \& Shenton (1975) est cité, d'après son titre, pour les statistiques fondées
  sur $\sqrt{b_1}$ et $b_2$. La lenteur de leur convergence vers la loi limite est une affirmation
  \emph{classique, non relue}~: la mise en garde du tableau~\ref{tab:nature} sur Jarque--Bera repose
  sur la borne de $b_2$, de l'ordre de~$T$, et sur l'absence de toute mesure de l'approximation à
  $T = 8$, non sur cet article. Jarque et Bera (1987), comme leur note de 1980 dans \emph{Economics
  Letters}, sont cités pour le nom et l'origine du test. Textes non relus par le projet.
```

**P20** — `sec:biblio`, l. 22034 à 22037

Ancien : `\emph{Portée.} Étude de puissance de référence pour les tests de …` jusqu'à `… asiment aucune information à $T$ faible. Texte non relu par le projet.`

```latex
  \emph{Portée.} Étude comparée de tests de normalité, d'après son titre~: aucun résultat n'en est
  tiré. L'affirmation des fiches selon laquelle une p-value élevée n'apporte quasiment aucune
  information à $T = 8$ repose sur les puissances mesurées par l'outil (section~\ref{sec:h3},
  rubriques~7 des fiches, et tableau~\ref{tab:tracabilite-puissance}), non sur cet article. Texte
  non relu par le projet.
```

**P21** — `sec:biblio`, l. 22041 à 22044

Ancien : `\emph{Portée.} Ramsey (1969), référence de la fiche, …` jusqu'à `… issances des valeurs ajustées. On ne tire pas de cette entrée que, ces`

```latex
  \emph{Portée.} Ramsey (1969, texte non relu), référence de la fiche, est cité pour le nom et
  l'origine du test, et Maddala pour sa présentation usuelle, qui n'a pas été contrôlée sur
  l'ouvrage. Dans la forme usuellement
  implémentée --- et retenue ici --- les régresseurs auxiliaires sont des
  puissances des valeurs ajustées. On ne tire pas de cette entrée que, ces
```

**P22** — `sec:biblio`, l. 22048 à 22049

Ancien : `aléatoires que par l'estimateur des moindres carrés du modèle contraint …` jusqu'à `… t la loi $F$ exacte (Milliken et Graybill, 1970, entrée suivante), et,`

```latex
  aléatoires que par l'estimateur des moindres carrés du modèle contraint
  laissent la loi $F$ exacte (résultat attribué à Milliken et Graybill, 1970, entrée suivante), et,
```

**P23** — `sec:biblio`, l. 22059 à 22067

Ancien : `\emph{Portée.} Établit que, dans un modèle linéaire à erreurs normales …` jusqu'à `… lu par le projet~; le résultat est confirmé par une source secondaire.`

```latex
  \emph{Portée.} Une source secondaire (Stewart, document de travail EWP~9811, University of
  Victoria, 1998) lui attribue ce résultat~: dans un modèle linéaire à erreurs normales
  i.i.d., le test $F$ de nullité des coefficients de régresseurs ajoutés reste
  de loi exacte lorsque ces régresseurs ne sont aléatoires que comme fonctions
  de l'estimateur des moindres carrés du modèle initial, ce qui couvre les
  puissances des valeurs ajustées du test RESET. La rubrique~4 de
  la fiche~\ref{fiche:reset} n'en dépend pas~: dans le modèle à un régresseur sans constante de
  l'outil, les régresseurs ajoutés engendrent un espace fixe, et la loi $\mathcal{F}(2, T-3)$ sous
  des erreurs additives normales homoscédastiques relève de la théorie normale du modèle linéaire.
  Ni l'une ni l'autre ne vaut sous l'erreur lognormale du modèle réglementaire. Texte non relu par le
  projet~; notice (volume, numéro, pages) non confirmée sur une source.
```

**P24** — `sec:biblio`, l. 22113 à 22114

Ancien : `non seuil de test, dans l'une et l'autre forme. Ces textes ne disent rien du taux de …` jusqu'à `…  à $T = 8$, mesuré par simulation à la section~\ref{sec:taux-reperes}.`

```latex
  non seuil de test, dans l'une et l'autre forme. Le taux de
  franchissement du repère à $T = 8$ est mesuré par simulation à la section~\ref{sec:taux-reperes}.
```

**P25** — `sec:biblio`, l. 22118 à 22120

Ancien : `\emph{Portée.} Note sur le choix entre test unilatéral et test bilatéral, citée à la …` jusqu'à `… l'observation, et non au vu des données. Le texte`

```latex
  \emph{Portée.} Note sur le choix entre test unilatéral et test bilatéral, d'après son titre, citée à
  la fiche~\ref{fiche:student-pente} à l'appui du principe usuel que le sens d'un test unilatéral se
  fixe avant l'observation, et non au vu des données. Le texte
```

**P26** — `sec:biblio`, l. 22126 à 22127

Ancien : `\emph{Portée.} Article critique de la puissance calculée à partir des estimations d'une ét …` jusqu'à `… n résultat non significatif, cité à la fiche~\ref{fiche:student-pente}`

```latex
  \emph{Portée.} D'après son titre et son résumé, seul lu, article critique de la puissance calculée à
  partir des estimations d'une étude achevée pour interpréter un résultat non significatif, cité à la
  fiche~\ref{fiche:student-pente}
```

**P27** — `sec:biblio`, l. 22132

Ancien : `intégral n'a pas été relu par le projet (données bibliographiques seules vérifiées)~; aucu …` jusqu'à `… elu par le projet (données bibliographiques seules vérifiées)~; aucune`

```latex
  intégral n'a pas été relu par le projet~; aucune
```

**P28** — `sec:biblio`, l. 22138 à 22139

Ancien : `\emph{Portée.} Monographie sur la régression à variance non constante, la pondération et …` jusqu'à `… on de variance, citée à la fiche~\ref{fiche:student-constante} pour le`

```latex
  \emph{Portée.} Monographie, d'après son titre et ses notices, sur la transformation et la
  pondération en régression, citée à la fiche~\ref{fiche:student-constante} pour le
```

**P29** — `sec:tracabilite-code`, l. 22680 à 22683

Ancien : `\emph{Portée.} Ouvrage de référence rassemblant le cadre théorique complet …` jusqu'à `… la formule précise. Ouvrage non relu par le projet.`

```latex
  \emph{Portée.} Ouvrage usuel, d'après son titre, sur le provisionnement stochastique, cité pour le
  cadre général, l'article de 2008 l'étant pour la formule précise~; aucun résultat n'en est tiré.
  Ouvrage non relu par le projet.
```

**P30** — `sec:tracabilite-code`, l. 22687 à 22690

Ancien : `\emph{Portée.} Référence du bootstrap par rééchantillonnage des résidus, seul …` jusqu'à `… exposée en section~\ref{sec:boot-mw}. Le redressement du vivier par le`

```latex
  \emph{Portée.} Référence usuelle du bootstrap par rééchantillonnage des résidus en
  provisionnement. L'outil retient ce rééchantillonnage parce qu'il n'ajoute aucune hypothèse de loi
  au modèle de Mack, qui n'en spécifie aucune~; un bootstrap paramétrique serait possible au prix
  d'une telle hypothèse. La nature \emph{semi-paramétrique} des p-values de Monte-Carlo de cette
  méthode, et la réserve exposée en section~\ref{sec:boot-mw}, tiennent à ce choix et non à
  l'article. Le redressement du vivier par le
```

**P31** — `sec:tracabilite-code`, l. 22717 à 22719

Ancien : `\emph{Portée.} Discussion des exposants alternatifs de la structure de …` jusqu'à `… [C(i,j+1)\mid C(i,j)]$). Citée dans la fiche~\ref{mw:m2bp} pour situer`

```latex
  \emph{Portée.} Référence à laquelle le document rapporte, sans l'avoir contrôlé sur le texte, le
  débat sur l'exposant de la structure de
  variance (exposant $k = 0$, $1$ ou $2$ de $C(i,j)$ dans
  $\operatorname{Var}[C(i,j+1)\mid C(i,j)]$). Citée dans la fiche~\ref{mw:m2bp} pour situer
```

**P32** — `sec:tracabilite-code`, l. 22737 à 22739

Ancien : `(Breusch--Pagan, White) ni pour les statistiques portmanteau. Les résultats …` jusqu'à `… rtant sur des tailles supérieures. L'affirmation « la loi $\chi^2$ est`

```latex
  (Breusch--Pagan, White) ni pour les statistiques portmanteau. Aucune source lue
  n'en donne à cette taille, et les articles fondateurs, non relus, sont cités pour la
  statistique. L'affirmation « la loi $\chi^2$ est
```

**P33** — `sec:tracabilite-code`, l. 22743 à 22745

Ancien : `modèle} n'est pas établie. Les résultats de Bickel \& Freedman (1981), Singh …` jusqu'à `… asymptotiquement normal et le paramètre intérieur au domaine. Ici,`

```latex
  modèle} n'est pas établie. Les résultats classiques attribués à Bickel \& Freedman (1981), Singh
  (1981) et Hall (1992), textes non relus, sont rapportés pour des cadres réguliers, où l'estimateur est
  asymptotiquement normal et le paramètre intérieur au domaine. Ici,
```

**P34** — `sec:tracabilite-code`, l. 22773 à 22775

Ancien : `pour Shapiro--Wilk (Royston, 1992), $4 \le T \le 11$, est documenté par son auteur, mais n …` jusqu'à `… iro--Francia, la normalisation est une autre transformation, attribuée`

```latex
  pour Shapiro--Wilk, $4 \le T \le 11$, est donné par la documentation de
  \code{stats::shapiro.test()}, qui cite Royston (1995)~; Royston (1992), article non relu dont seul
  le résumé a été vérifié, est cité pour l'origine de la transformation. Nous
  n'avons pas identifié d'étude publiée en évaluant la précision spécifiquement à
  $T = 8$~; le constat~C4 la mesure (fiche~\ref{fiche:shapiro-wilk}). Pour Shapiro--Francia, la normalisation est une autre transformation, attribuée
```

**C1** — `tab:nature`, l. 8734 à 8735

Ancien : `\textbf{Déconseillée} : convergence $\chi^2_2$ lente selon Bowman et Shenton (1975, texte  …` jusqu'à `…  $b_2$ borné par $\sim T$ & Bootstrap ; test peu informatif à $T=8$ \\`

```latex
\textbf{Déconseillée} : convergence $\chi^2_2$ réputée lente (affirmation classique, non relue,
section~\ref{sec:biblio}), non chiffrée à $T = 8$ ; $b_2$ borné par $\sim T$ & Bootstrap ; test peu informatif à $T=8$ \\
```

**C2** — `tab:conv`, l. 9136

Ancien : `Convergence en loi & Lente selon Bowman et Shenton (1975, texte non relu), non chiffrée à  …` jusqu'à `… 975, texte non relu), non chiffrée à $T = 8$ & Moments d'ordre 8 finis`

```latex
Convergence en loi & Réputée lente (affirmation classique, non relue), non chiffrée à $T = 8$ & Moments d'ordre 8 finis
```

**C3** — `sec:tests-fragiles`, l. 10808 à 10809

Ancien : `Jarque--Bera & $b_2$ borné par $\sim T$~; convergence $\chi^2_2$ lente selon Bowman et She …` jusqu'à `… (1975, texte non relu), non chiffrée à $T = 8$ &`

```latex
Jarque--Bera & $b_2$ borné par $\sim T$~; convergence $\chi^2_2$ réputée lente (affirmation
classique, non relue), non chiffrée à $T = 8$ &
```

**C4** — `fiche:jarque-bera`, l. 13012 à 13013

Ancien : `\textbf{À manier avec une grande prudence en régime USP.} La convergence vers $\chi^2(2)$  …` jusqu'à `… 75, section~\ref{sec:biblio}, texte non relu)~; aucune source vérifiée`

```latex
\textbf{À manier avec une grande prudence en régime USP.} La convergence vers $\chi^2(2)$ est
réputée lente (affirmation classique, non relue~; K.\,O. Bowman et L.\,R. Shenton, 1975, section~\ref{sec:biblio}, pour l'origine)~; aucune source vérifiée
```

**C5** — `fiche:jarque-bera`, l. 12998 à 12999

Ancien : `hiérarchie exacte $\succ$ Monte-Carlo $\succ$ p non simulée place la p-value de Monte-Carl …` jusqu'à `… nvergence vers $\chi^2(2)$ est trop lente pour être présumée à $T = 8$`

```latex
hiérarchie exacte $\succ$ Monte-Carlo $\succ$ p non simulée place la p-value de Monte-Carlo avant
elle, d'autant que la qualité de l'approximation $\chi^2(2)$ n'est pas établie à $T = 8$
```

**C6** — `sec:taux-reperes`, l. 23111

Ancien : `Jarque--Bera & aucun seuil sourcé & $b_2$ borné par $\approx T$~; convergence $\chi^2$ len …` jusqu'à `… , 1975), non chiffrée à $T = 8$~; p-value asymptotique non retenue. \\`

```latex
Jarque--Bera & aucun seuil sourcé & $b_2$ borné par $\approx T$~; convergence $\chi^2$ réputée lente (affirmation classique, non relue), non chiffrée à $T = 8$~; p-value asymptotique non retenue. \\
```

**C7** — `tab:conv`, l. 9141 à 9142

Ancien : `normalisation & Convergence en loi & Berry--Esseen pour $U$-statistiques : …` jusqu'à `… une constante absolue non explicitée et à un rapport de moments près &`

```latex
normalisation & Convergence en loi & Berry--Esseen pour $U$-statistiques (résultat classique, non
relu, section~\ref{sec:biblio}) :
$\mathcal{O}(T^{-1/2})$, à une constante absolue non explicitée et à un rapport de moments près &
```

**C8** — `tab:conv`, l. 9256 à 9257

Ancien : `Convergence bootstrap en $T$ & Consistance établie asymptotiquement ; …` jusqu'à `… tale (Hall, 1992, ouvrage non relu)~; aucun ordre chiffré à $T$ fini &`

```latex
Convergence bootstrap en $T$ & Consistance asymptotique dans des cadres réguliers, et
raffinement d'ordre supérieur pour une statistique asymptotiquement pivotale (résultats classiques, non relus, section~\ref{sec:biblio})~; transposition au présent modèle non démontrée~; aucun ordre chiffré à $T$ fini &
```

**C9** — `fiche:procedure-mc`, l. 6686 à 6688

Ancien : `sous $\widehat{M}$ et la loi sous le vrai modèle, dont la disparition, quand $T \to \infty …` jusqu'à `… étrique d'échantillons i.i.d.~; Hall, 1992, ouvrage non relu), dont la`

```latex
sous $\widehat{M}$ et la loi sous le vrai modèle, dont la disparition, quand $T \to \infty$,
n'est établie que dans des cadres réguliers (résultats classiques, non relus~: Bickel \& Freedman,
1981~; Singh, 1981, pour le bootstrap non paramétrique d'échantillons i.i.d.~; Hall, 1992), dont la
```

**C10** — `sec:calibration-mc`, l. 20809 à 20811

Ancien : `discrétisation en $B$ comprise~; la littérature ne le quantifie pas à $T = 8$~: la validit …` jusqu'à `… }), et l'exactitude à $B$ fini des tests de Monte-Carlo (Dwass, 1957~;`

```latex
discrétisation en $B$ comprise~; la littérature consultée ne le quantifie pas à $T = 8$~: la validité
asymptotique du bootstrap est un résultat classique, non relu, pour le bootstrap non paramétrique
d'échantillons i.i.d. (Bickel et Freedman, 1981~; Singh, 1981), dont la transposition au bootstrap
paramétrique du présent modèle n'est pas démontrée (fiche~\ref{fiche:procedure-mc}), et
l'exactitude à $B$ fini des tests de Monte-Carlo (Dwass, 1957~;
```

**C11** — `sec:boot-mw`, l. 6731 à 6734

Ancien : `Le modèle de Mack ne spécifiant aucune loi, aucun bootstrap \emph{paramétrique} …` jusqu'à `… ppose que leur échangeabilité~: les p-values correspondantes sont donc`

```latex
Le modèle de Mack ne spécifiant aucune loi, un bootstrap \emph{paramétrique}
demanderait d'en ajouter une. Le moteur emploie un rééchantillonnage des résidus standardisés
(England \& Verrall, 2002, \emph{British Actuarial Journal} 8(3), 443--518, texte non relu), qui
ne suppose que leur échangeabilité~: les p-values correspondantes sont donc
```

**C12** — `sec:modele-auxiliaire-autres`, l. 7544

Ancien : `sous ce modèle à erreurs i.i.d. normales (Milliken et Graybill, 1970), non sous le modèle …` jusqu'à `… reurs i.i.d. normales (Milliken et Graybill, 1970), non sous le modèle`

```latex
  sous ce modèle à erreurs i.i.d. normales (fiche~\ref{fiche:reset}, rubrique~4), non sous le modèle
```

**C13** — `tab:nature`, l. 8644 à 8645

Ancien : `\textbf{Déconseillée} : la loi $F$, exacte sous des erreurs additives normales homoscédast …` jusqu'à `… 0), ne l'est pas sous l'erreur lognormale de l'annexe~XVII & Bootstrap`

```latex
\textbf{Déconseillée} : la loi $F$, exacte sous des erreurs additives normales homoscédastiques
(fiche~\ref{fiche:reset}), ne l'est pas sous l'erreur lognormale de l'annexe~XVII & Bootstrap
```

**C14** — `tab:conv`, l. 9113

Ancien : `Erreurs additives indépendantes, normales, homoscédastiques dans $y_t = \beta x_t + \varep …` jusqu'à `… raybill, 1970), contredites par l'erreur lognormale de l'annexe~XVII &`

```latex
Erreurs additives indépendantes, normales, homoscédastiques dans $y_t = \beta x_t + \varepsilon_t$ (fiche~\ref{fiche:reset}), contredites par l'erreur lognormale de l'annexe~XVII &
```

**C15** — `fiche:reset`, l. 11599 à 11601

Ancien : `homoscédastiques dans $y_t = \beta x_t + \varepsilon_t$ (section~\ref{sec:modele-auxiliair …` jusqu'à `… loi $F$ exacte (Milliken et Graybill, 1970, section~\ref{sec:biblio}).`

```latex
homoscédastiques dans $y_t = \beta x_t + \varepsilon_t$ (section~\ref{sec:modele-auxiliaire-autres})~:
dès que $\hat\beta \neq 0$, donc presque sûrement, les régresseurs du modèle augmenté engendrent
l'espace fixe $\{x, x^2, x^3\}$ (rubrique~1), et $F$ est la statistique de Fisher usuelle de deux
restrictions dans un modèle linéaire gaussien à régresseurs fixés. Un résultat plus général,
pour des régresseurs qui ne sont aléatoires que par l'estimateur du modèle contraint, est attribué à
Milliken et Graybill (1970, texte non relu, section~\ref{sec:biblio}).
```

**C16** — `fiche:brown-forsythe`, l. 12301 à 12302

Ancien : `La médiane (plutôt que la moyenne, comme chez Levene) confère une bonne robustesse aux …` jusqu'à `… es ou à queues lourdes, précieuse en assurance non-vie. Limite~: comme`

```latex
La médiane, plutôt que la moyenne, est réputée donner une bonne robustesse aux
distributions asymétriques ou à queues lourdes (affirmation classique, textes non relus), précieuse en assurance non-vie. Limite~: comme
```

**C17** — `fiche:sup-f`, l. 14275 à 14276

Ancien : `la loi de $\sup F$ est celle d'un supremum de processus, tabulée par Andrews (1993) et dép …` jusqu'à `… Ses quantiles sont sensiblement supérieurs à ceux de la loi de Fisher.`

```latex
la loi limite de $\sup F$ est celle d'un supremum de processus, dépendant de $\tau$, dont la table
est attribuée à Andrews (1993, texte non relu). À $T$ fini, les quantiles de $\sup F$ sont
supérieurs à ceux de la loi de Fisher, $\sup F$ majorant chaque $F(k)$.
```

**C18** — `fiche:ljung-box`, l. 13372 à 13374

Ancien : `Ljung--Box est retenu plutôt que Box--Pierce~: G.\,M. Ljung et G.\,E.\,P. Box (1978, notic …` jusqu'à `… pproximation $\chi^2$ en échantillon fini~; à $T = 8$, aucune des deux`

```latex
Ljung--Box est retenu plutôt que Box--Pierce~: sa pondération est réputée améliorer
l'approximation $\chi^2$ en échantillon fini (affirmation classique, non relue~; G.\,M. Ljung et
G.\,E.\,P. Box, 1978, notice ci-dessus, pour l'origine)~; à $T = 8$, aucune des deux
```

**C19** — `fiche:shapiro-wilk`, l. 12584

Ancien : `Aucune forme analytique fermée. Royston (1992) fournit une transformation normalisante~: p …` jusqu'à `…  fermée. Royston (1992) fournit une transformation normalisante~: pour`

```latex
Aucune forme analytique fermée. Transformation normalisante attribuée à Royston (1992, résumé seul
vérifié), telle que l'emploie \code{stats::shapiro.test()}, dont la documentation cite Royston
(1995)~: pour
```

**C20** — `fiche:shapiro-wilk`, l. 12596 à 12597

Ancien : `Test de référence pour les petits échantillons et généralement le plus puissant contre un  …` jusqu'à `… s. Ses limites en régime USP restent néanmoins sévères~: à $T = 8$, sa`

```latex
Test usuel pour les petits échantillons, réputé puissant contre un large éventail d'alternatives
(affirmation classique, non relue). Ses limites en régime USP restent sévères~: à $T = 8$, sa
```

**C21** — `tab:conv`, l. 9212

Ancien : `Domaine de validité annoncé par l'auteur (Shapiro--Francia~: d'après des sources secondair …` jusqu'à `… cé par l'auteur (Shapiro--Francia~: d'après des sources secondaires) &`

```latex
Domaine lu dans des sources secondaires (Shapiro--Wilk~: documentation de \code{shapiro.test()}) &
```

**C22** — `mw:m2bp`, l. 18120 à 18121

Ancien : `carré ($k = 2$) --- alternatives discutées par Barnett \& Zehnwirth (2000) mais …` jusqu'à `…  prévues par l'annexe~XVII}, qui impose $k = 1$. Le rejet ne peut donc`

```latex
carré ($k = 2$) --- alternatives (Barnett \& Zehnwirth, 2000, non relu)
\emph{non prévues par l'annexe~XVII}, qui impose $k = 1$. Le rejet ne peut donc
```

**C23** — `fiche:rv-delta`, l. 14900 à 14903

Ancien : `\emph{Constats de simulation sur deux jeux}, qui rejoignent Crainiceanu …` jusqu'à `… faut employer.`

```latex
\emph{Constats de simulation sur deux jeux}, qui rejoignent le résumé, seul lu, de Crainiceanu
et Ruppert (2004, section~\ref{sec:biblio}), composant de variance testé à sa borne dans un modèle
linéaire mixte~: la loi à distance finie s'écarte du mélange.
```

**C24** — `fiche:rv-delta`, l. 14854 à 14855

Ancien : `est violée, et Chernoff (1954), généralisé par Self et Liang (1987) (frontière, nuisances  …` jusqu'à `… observations i.i.d.), donne pour loi limite le mélange`

```latex
est violée, et la loi limite attribuée à Chernoff (1954) et à Self et Liang (1987) (frontière,
nuisances intérieures, observations i.i.d.~; résultat classique) est le mélange
```

**C25** — `fiche:qqnorm`, l. 15576 à 15577

Ancien : `\emph{Construction de l'enveloppe.} \code{engine\_enveloppe\_qq()} suit la construction d' …` jusqu'à `… ap paramétrique sous le modèle ajusté, chaque échantillon simulé étant`

```latex
\emph{Construction de l'enveloppe.} \code{engine\_enveloppe\_qq()} suit la construction attribuée à
Atkinson (1981)~: un bootstrap paramétrique sous le modèle ajusté, chaque échantillon simulé étant
```

**C26** — `fiche:foc`, l. 13686

Ancien : `\emph{Numerical Optimization}, 2\textsuperscript{e} éd., Springer, New York, 2006, chap.~1 …` jusqu'à `… tion}, 2\textsuperscript{e} éd., Springer, New York, 2006, chap.~16)~;`

```latex
  \emph{Numerical Optimization}, 2\textsuperscript{e} éd., Springer, New York, 2006, non relu)~;
```

**C27** — `fiche:suites-wald-wolfowitz`, l. 13439 à 13440

Ancien : `C'est l'une des définitions discutées par J.\,D. Gibbons et J.\,W. Pratt …` jusqu'à `… io}). La sommation des probabilités des issues au plus aussi probables`

```latex
C'est l'une des définitions usuelles (J.\,D. Gibbons et J.\,W. Pratt,
1975, texte non relu, section~\ref{sec:biblio}). La sommation des probabilités des issues au plus aussi probables
```

**C28** — `fiche:mann-kendall`, l. 11785 à 11786

Ancien : `obtenue par la distribution mahonienne du nombre d'inversions (M.\,G. Kendall, J.\,D. Gibb …` jusqu'à `… ethods}, 5\textsuperscript{e} éd., Edward Arnold, 1990, ch.~4--5), les`

```latex
obtenue par la distribution mahonienne du nombre d'inversions (M.\,G. Kendall, J.\,D. Gibbons,
\emph{Rank Correlation Methods}, 5\textsuperscript{e} éd., Edward Arnold, 1990, ch.~4--5, non relu), les
```

**C29** — `fiche:lilliefors`, l. 12940

Ancien : `Approximation analytique de Dallal \& Wilkinson (1986), valable pour $p < 0{,}10$~: …` jusqu'à `…  analytique de Dallal \& Wilkinson (1986), valable pour $p < 0{,}10$~:`

```latex
Approximation analytique de Dallal \& Wilkinson (1986, texte non relu), valable pour $p < 0{,}10$
d'après une source secondaire (documentation de la bibliothèque IMSL)~:
```

**C30** — `fiche:procedure-mc`, l. 6660 à 6661

Ancien : `conditionnement à $T = 8$ (Cox, 1958, et Buehler, 1959, ne fondent que le principe général …` jusqu'à `… iblio})~; que cette p-value soit calibrée conditionnellement au régime`

```latex
conditionnement à $T = 8$ (Cox, 1958, et Buehler, 1959, textes non relus, ne sont cités que pour le
principe général de l'inférence conditionnelle, section~\ref{sec:biblio})~; que cette p-value soit calibrée conditionnellement au régime
```

**C31** — `sec:calibration-mc`, l. 20571 à 20572

Ancien : `Le principe d'un test conditionnel à un événement observable remonte à D.\,R.~Cox (1958) e …` jusqu'à `… f{sec:biblio}), mais il ne s'applique pas ici sans réserve~: le régime`

```latex
Le principe d'un test conditionnel à un événement observable est usuellement rapporté à
D.\,R.~Cox (1958) et R.\,J.~Buehler (1959) (section~\ref{sec:biblio}), mais il ne s'applique pas ici sans réserve~: le régime
```

### 8.4 Mineurs de #672

**m-1** — `mw:m1a`, l. 17285

Ancien : `\code{docs/tableaux/}\allowbreak\code{20261106-}\allowbreak\code{issue448-}\allowbreak\cod …` jusqu'à `… 106-}\allowbreak\code{issue448-}\allowbreak\code{independance-tj.md}),`

```latex
\code{docs/tableaux/}\allowbreak\code{20261126-}\allowbreak\code{issue470-}\allowbreak\code{independance-tj.md}),
```

**m-2a** — `mw:m1d`, l. 17776 à 17779

Ancien : `réplications (dégénérée dans chaque réplication mesurée, rubrique~7)~: $A$ observée et sim …` jusqu'à `… lérance, et seule la valeur restituée de $A$, diminuée, ne se lit plus`

```latex
réplications, sans que le prédicat y soit toujours vrai (rubrique~7)~: $A$ observée et simulées
sont multipliées par $\sum' n_j/\sum_j n_j$ ($\sum'$ sur les colonnes non dégénérées), à un écart
relatif de l'ordre de $10^{-9}$ au plus~; la p-value
de Monte-Carlo, comme la p de famille de M1 et la p globale, n'en est pas modifiée, à des égalités
près de cet ordre, et seule la valeur restituée de $A$, diminuée, ne se lit plus
```

**m-2b** — `mw:m1d`, l. 17840 à 17841

Ancien : `construits, $8\times6$ et $8\times5$, estimateur direct nul)~: dégénérées dans chaque répl …` jusqu'à `…  la colonne. Tirée avec la règle de minimum ($0{,}14$ et $0{,}68$), la`

```latex
construits, $8\times6$ et $8\times5$, estimateur direct nul)~: dégénérées dans chaque réplication,
p-value inchangée sans la colonne~; dégénérée à la seule tolérance, la colonne $J-1$ ne l'est que
dans une partie des réplications, p-value inchangée. Tirée avec la règle de minimum ($0{,}14$ et $0{,}68$), la
```

**m-3** — `sec:boot-mw`, l. 6762 à 6765

Ancien : `règlement ne traite pas de la simulation des tests, et la règle de minimum reste appliquée …` jusqu'à `… $ de chaque réplication, $\sqrt{\mathrm{MSEP}^{*}}/\hat R^{*}$ calculé`

```latex
règlement ne traite pas de la simulation des tests, et le calcul de D(4) et D(5) est inchangé~:
$\hat f_j$ et $\hat C$ ne lisent pas $\hat\sigma^2_{J-1}$, et la règle de minimum reste appliquée
partout où cette variance entre, $\hat Q_{J-1}$, la MSEP,
$\sigma_{\mathrm{USP}}$, l'estimation de la ligne M6 (fiche~\ref{mw:m6sig})
et le $\sigma^{*}$ de chaque réplication, $\sqrt{\mathrm{MSEP}^{*}}/\hat R^{*}$ calculé
```

**m-4a** — `sec:mw`, l. 16272 à 16273

Ancien : `la fiche~\ref{mw:m6sig}. Sur un trapèze, la colonne $J-1$ fournit des résidus, réduits par …` jusqu'à `… autre estimateur (§\ref{sec:trapeze-niveau})~; elle est simulée`

```latex
la fiche~\ref{mw:m6sig}. Sur un trapèze, la colonne $J-1$, si elle n'est pas dégénérée, fournit des
résidus, réduits par un autre estimateur (§\ref{sec:trapeze-niveau})~; dégénérée ou non, elle est simulée
```

**m-4b** — `sec:trapeze-niveau`, l. 16635 à 16640

Ancien : `n_{J-1} - 1$). Il sert aux lignes fondées sur les résidus, au vivier du bootstrap, à …` jusqu'à `… (fiche~\ref{mw:m6sig}). Les deux valeurs peuvent différer`

```latex
n_{J-1} - 1$), quand elle n'est pas dégénérée. Il sert alors aux lignes fondées sur les résidus, au
vivier du bootstrap, à \code{mw\_influence()} et à l'identifiabilité intra-colonne~; une colonne
$J-1$ dégénérée n'a aucun résidu retenu (section~\ref{sec:mw}). Dans les deux cas, il sert à la
simulation de cette colonne par le bootstrap, par convention de l'outil
(section~\ref{sec:boot-mw}). Il n'entre ni dans $\hat f_j$ ni dans $\hat C$, qui ne lisent aucune
variance, ni dans $\hat Q_{J-1}$, la MSEP et $\sigma_{\mathrm{USP}}$, qui gardent la valeur de la règle
(fiche~\ref{mw:m6sig}). Les deux valeurs peuvent différer
```

**m-5** — `mw:m1`, l. 17122 à 17123

Ancien : `variance M2. Sur un trapèze, son niveau, libéral sur le $8\times7$ du plan mesuré d'un exc …` jusqu'à `… and elle est de type test, de la p de famille de M1 et de la p globale`

```latex
variance M2. Sur un trapèze, son niveau est libéral sur le $8\times7$ du plan mesuré, d'un excès de
l'ordre de celui du carré~: une \code{ALERTE} ou un \code{ECHEC} peut y surestimer la preuve (§\ref{sec:trapeze-niveau}). Membre, quand elle est de type test, de la p de famille de M1 et de la p globale
```

**m-10** — `fiche:durbin-watson`, l. 13261

Ancien : `\mathrm{DW} \;=\; \frac{\sum_{t=2}^{T}(z_t - z_{t-1})^2}{\sum_{t=1}^{T} z_t^2} …` jusqu'à `… DW} \;=\; \frac{\sum_{t=2}^{T}(z_t - z_{t-1})^2}{\sum_{t=1}^{T} z_t^2}`

```latex
  \mathrm{DW} \;=\; \frac{\sum_{t=2}^{T}(z_t - z_{t-1})^2}{\sum_{t=1}^{T} (z_t - \bar z)^2}
```

**m-10b** — `mw:m3dw`, l. 19029 à 19030

Ancien : `$\mathrm{DW} = \sum_{t=2}^{n}(z_t - z_{t-1})^2 / \sum_{t=1}^{n} z_t^2$, calculée …` jusqu'à `… sur les résidus centrés.`

```latex
$\mathrm{DW} = \sum_{t=2}^{n}(z_t - z_{t-1})^2 / \sum_{t=1}^{n} (z_t - \bar z)^2$, $z_t$ étant les
résidus dans cet ordre.
```

**m-11** — `sec:inventaire`, l. 1368 à 1371

Ancien : `\code{dw\_puissance\_ar1()} (suite) & idem & \emph{Limite quand $\rho \to -1$} (résultat e …` jusqu'à `… (v_T)$, $v_T = ((-1)^t)_{t = 1, \dots, T}$, qui vaut $4(T-1)/T$ si $T$`

```latex
\code{dw\_puissance\_ar1()} (suite) & idem & \emph{Limite quand $\rho \to -1$} (résultat exact,
argument élémentaire de convergence en probabilité, sans référence)~: la série AR(1) centrée tend,
à un facteur aléatoire non nul près, vers le vecteur alterné centré~; $\mathrm{DW}$ tend en
probabilité vers $\mathrm{DW}(v_T)$, $v_T = ((-1)^t)_{t = 1, \dots, T}$, qui vaut $4(T-1)/T$ si $T$
```

**m-12** — `sec:inventaire`, l. 1348 à 1350

Ancien : `numerique) »~; précision mesurée au voisinage de $\rho = -1$ pour $T = 4$ à $10$, $12$, $1 …` jusqu'à `… s pour chacun de ces $T$ (\code{tests/mesure\_dw\_rho\_negatif\_t8.R},`

```latex
numerique) »~; précision mesurée au voisinage de $\rho = -1$ pour treize valeurs de $T$ ($4$ à $10$,
$12$, $15$, $20$, $30$, $50$ et $100$), chacune aux deux seuils $\alpha = 0{,}10$ et
$0{,}05$, soit 26 couples (\code{tests/mesure\_dw\_rho\_negatif\_t8.R},
```

**m-13** — `sec:lecture-conjointe`, l. 20020 à 20024

Ancien : `faible ne désigne pas l'hypothèse en défaut. Le contrôle de l'erreur a un prix en puissanc …` jusqu'à `… Non mesurées}~: la puissance de D. et de M2 contre les écarts qu'elles`

```latex
faible ne désigne pas l'hypothèse en défaut. Le contrôle de l'erreur a un prix en puissance~: à
$B$ effectif commun, la ligne ne passe jamais sous $\alpha$ sans l'événement «~au moins un membre a
une p-value de Monte-Carlo sous $\alpha$~» (relation générale), et elle est moins souvent sous
$\alpha$ que lui (M1 sous l'ordonnée à l'origine, $0{,}757$ contre $0{,}960$~; F. sous R sur J1,
$0{,}520$ contre $0{,}780$). Les deux excès sur le niveau ne se comparent pas~: l'événement part de
plus haut (M1 sous P1, $0{,}328$ contre $0{,}090$) et plafonne à~1. \emph{Non mesurées}~: la puissance de D. et de M2 contre les écarts qu'elles
```

**m-14** — `sec:lecture-conjointe`, l. 20003

Ancien : `\emph{intermédiaire}~; le seuil $0{,}5$ est une convention déclarée. \emph{Résultat} (seui …` jusqu'à `… ; le seuil $0{,}5$ est une convention déclarée. \emph{Résultat} (seuil`

```latex
\emph{intermédiaire}~; le seuil $0{,}5$ est une convention déclarée. Ces tests de classe portent sur
100~décisions (60 en lognormal, 40 en Merz--Wüthrich, aux deux seuils), chacune à $0{,}05$, sans
correction de multiplicité~: trois classes \emph{faible} tiennent à une p-value entre $0{,}02$ et
$0{,}05$ (E. sous A sur J2 au seuil $0{,}05$, $0{,}020$~; M1 sous $\rho = 0{,}3$ et P1,
$0{,}026$, et M2 sous $\rho = 0{,}5$ et P2, $0{,}044$, au seuil $0{,}10$), et la classe de M1 sous la
dérive calendaire à une borne basse de $0{,}502$. \emph{Non distinguée} ne veut pas dire égale au
niveau~: pour un niveau de $0{,}10$ et 300 paires, le test de McNemar ne décèle un écart de $0{,}08$
qu'environ huit fois sur dix si les deux décisions sont indépendantes, plus souvent si elles sont
liées (calcul binomial exact). \emph{Résultat} (seuil
```

**m-16** — `fiche:p-famille`, l. 20144 à 20145

Ancien : `ligne en \code{ECHEC}, et le dossier deviendrait ambigu sur ce qui fait foi. La mesure du  …` jusqu'à `… te pour en faire un test~: la puissance n'en est mesurée qu'en partie.`

```latex
ligne en \code{ECHEC}, et le dossier deviendrait ambigu sur ce qui fait foi. Ce motif suffit~; la
puissance, mesurée en partie, n'en est pas un (section~\ref{sec:nature}).
```

**m-29a** — `fiche:qqnorm`, l. 15557 à 15559

Ancien : `Nuage des couples $\big(\Phi^{-1}\!\big((i-\tfrac38)/(T+\tfrac14)\big),\, z_{(i)}\big)$, …` jusqu'à `… à l'hypothèse H3.`

```latex
Nuage des couples $\big(\Phi^{-1}\!\big((i-\tfrac38)/(T+\tfrac14)\big),\, z_{(i)}\big)$,
$i=1,\dots,T$ (à $T > 10$, \code{stats::qqnorm()} prend $(i-\tfrac12)/T$), avec droite de référence
passant par les premier et troisième quartiles. Rattaché à l'hypothèse H3.
```

**m-29b** — `fiche:qqnorm`, l. 15561 à 15562

Ancien : `Sans objet. Le test numérique correspondant est Shapiro--Francia, dont la statistique $W'$ …` jusqu'à `… exactement le carré du coefficient de corrélation de ce nuage.`

```latex
Sans objet. Le test numérique correspondant est Shapiro--Francia, dont la statistique $W'$ est,
à $T \le 10$, exactement le carré du coefficient de corrélation de ce nuage.
```

**m-29c** — `fiche:qqnorm`, l. 15572 à 15574

Ancien : `courbure convexe ou concave traduit une asymétrie. Limite~: sur 8 à 12 points, l'œil sures …` jusqu'à `… lecture.`

```latex
courbure convexe ou concave traduit une asymétrie. Sur 8 à 12 points, l'œil surestime les écarts,
d'où l'enveloppe.
```

**m-29d** — `fiche:shapiro-francia`, l. 12650 à 12651

Ancien : `\big[\big(\sum_i \tilde m_i^2\big)\big(\sum_t (z_t-\bar z)^2\big)\big]$, carré exact du co …` jusqu'à `… de corrélation du QQ-plot normal.`

```latex
\big[\big(\sum_i \tilde m_i^2\big)\big(\sum_t (z_t-\bar z)^2\big)\big]$, à $T \le 10$ carré exact du
coefficient de corrélation du QQ-plot normal (fiche~\ref{fiche:qqnorm}).
```

**m-30a** — `sec:notations-mw`, l. 4500 à 4501

Ancien : `centré, d'échelle approximativement unitaire, non corrélé~; \textbf{aucune loi …` jusqu'à `… n'est spécifiée} \\`

```latex
aux paramètres vrais, erreurs centrées, de variance~1 et non corrélées~; les résidus estimés d'une
colonne sont liés, $\sum_i \sqrt{C(i,j)}\,r(i,j) = 0$~; \textbf{aucune loi
n'est spécifiée} \\
```

**m-30b** — `sec:mw`, l. 16622 à 16626

Ancien : `centré, d'échelle approximativement unitaire et non corrélé sous M1 à M3 (écart …` jusqu'à `… valant exactement $n_j - 1$ (fiche~\ref{mw:m2var}).`

```latex
où l'écart $F(i,j) - \hat f_j$ est calculé sous une forme stable équivalente
(section~\ref{sec:boot-mw}). Aux paramètres vrais $f_j$ et $\sigma_j$, ces quantités sont centrées,
de variance~1 et non corrélées sous M1 à M3. Les résidus \emph{estimés}, eux, sont contraints par
construction dans chaque colonne~: $\sum_i \sqrt{C(i,j)}\,r(i,j) = 0$, qui les lie, et une somme des
carrés égale à $n_j - 1$ (fiche~\ref{mw:m2var}).
```

**m-34** — `sec:calibration-mc`, l. 20820 à 20821 (partiel)

Ancien : `\code{usp\_ajuster()} de l'estimation observée (54 démarrages, \code{factr = 1e5}, puis …` jusqu'à `… \code{1e2}). L'objectif profilé`

```latex
\code{usp\_ajuster()} de l'estimation observée (54 démarrages, en une passe à
\code{factr = 1e2}). L'objectif profilé
```

**m-37a** — `sec:mwm3`, l. 18544 à 18545

Ancien : `et $0{,}007$ pour le produit des marges~: deux \code{ECHEC} simultanés sont deux signaux d …` jusqu'à `…  effet ni un constat renforcé par redondance. Profils (seuil $0{,}10$,`

```latex
et $0{,}007$ pour le produit des marges~: sous ce modèle, un rejet de l'une n'en annonce pas un de
l'autre. Cette indépendance ne dit rien de leur réaction à un même écart~: elle n'établit pas que
deux \code{ECHEC} simultanés signalent deux écarts distincts, et les profils suivants comptent des
écarts qui les font réagir toutes deux. Profils (seuil $0{,}10$,
```

**m-37b** — `mw:m3dw`, l. 19053 à 19058

Ancien : `peu un choc sur une seule diagonale. Ses p-values et celles du test calendaire sont pratiq …` jusqu'à `… sur aucune source.`

```latex
peu un choc sur une seule diagonale. Ses p-values et celles du test calendaire sont pratiquement
indépendantes sous le modèle ajusté, ce qui n'établit pas que deux \code{ECHEC} simultanés signalent
deux écarts distincts, un même écart pouvant faire rejeter l'une et l'autre~; sur le triangle de
contrôle, le signal résiste au centrage des résidus par diagonale et s'atténue au centrage par année de
survenance. Mack (1997), p.~D6.15--D6.23, ne traite pas de ce point~: cette lecture, proposée et non
démontrée, ne s'appuie sur aucune source.
```

**m-57a** — `sec:archi`, l. 639 à 642

Ancien : `\node[ent] (in) {Entrées utilisateur\\[1pt] …` jusqu'à `… \scriptsize \code{T}, \code{B}, \code{alpha}, \code{seed}};`

```latex
\node[ent, text width=136mm] (in) {Entrées utilisateur\\[1pt]
  \scriptsize \code{xt}, \code{yt} \emph{ou} \code{triangle}, \code{methode}, \code{segment}, \code{annexe},\\
  \scriptsize \code{date\_reference}, \code{nature\_donnees}, \code{reassurance\_np}, \code{cdd\_qualifiante},\\
  \scriptsize \code{activite\_perequation}, \code{T}, \code{B}, \code{alpha}, \code{seed}};
```

**m-57b** — `sec:archi`, l. 644 à 645

Ancien : `\node[fonc, below=5mm of in] (orch) {\code{run\_engine()}\\[1pt] …` jusqu'à `… \scriptsize orchestrateur unique};`

```latex
\node[fonc, text width=116mm, below=5mm of in] (orch) {\code{run\_engine()}\\[1pt]
  \scriptsize orchestrateur unique~; appelle d'abord \code{engine\_valider\_declarations()}};
```

**m-57c** — `sec:archi`, l. 613 à 615 (partiel)

Ancien : `l'application. Le point d'aiguillage est le paramètre \code{methode}~: il oriente …` jusqu'à `… diffèrent. L'annexe`

```latex
l'application. Avant tout aiguillage, \code{engine\_valider\_declarations()} contrôle, pour les
trois méthodes, la date de référence du calcul et les trois déclarations, compte tenu de la nature des
données~; ses motifs de refus passent en tête de ceux de la branche suivie
(section~\ref{sec:segments}). Le point d'aiguillage est le paramètre \code{methode}~: il oriente
vers l'une des deux chaînes, dont les géométries de données et les jeux de tests
diffèrent. L'annexe
```

**m-57d** — `sec:annexe-flux`, l. 23406 à 23407

Ancien : `méthode (fiches~\ref{fiche:p-famille} et~\ref{fiche:p-globale})~: fonction commune aux deu …` jusqu'à `… méthodes, non représentée.}`

```latex
méthode (fiches~\ref{fiche:p-famille} et~\ref{fiche:p-globale})~: fonction commune aux deux
méthodes, non représentée. Ne l'est pas non plus \code{engine\_valider\_declarations()}, que
\code{run\_engine()} appelle pour les deux méthodes avant le choix de la branche
(figure~\ref{fig:archi}).}
```
