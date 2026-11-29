> *Rédigé par l'agent actuary (IA).* S10, étape 5 : validation des p-values sans verdict de #48, et trois questions de protocole avant la mesure de Q-S10-5 (a). Fiche `actuary-approfondi`, 28/11/2026. Rien n'a été écrit dans le dépôt ni sur GitHub. Avis versé intégralement par la session.

# Synthèse

- **Mission 1 : validé.** Les p de famille E. et la p globale LC sont égales à ma prévision du § 1.10, à 0 près. Je les ai recalculées par une écriture indépendante. Rien d'autre ne change : σ_USP, verdicts existants, autres lignes, anciennes colonnes de `stats_boot`, `reserve2` et `reserve2_trapeze`. Une réserve de forme : le tableau de la CI fait foi après la régénération.
- **Mission 2 (a)** : laisser `tests/p_conditionnelle_regime_t8.R` hors de la mesure de S10, sans reproduire le TSV de #221. En revanche, il faut remplacer l'erreur d'indice actuelle par un arrêt explicite et daté.
- **Mission 2 (b)** : oui, ajouter Bartels à `LOI_STAT` de `tests/calibration_mc_t8.R`, dans ce script seulement. Le coût est faible et l'écart à α nominal est systématique (−0,005 à 0,10). Les copies de `LOI_STAT` / `LIB_LOI` dans les autres scripts ne doivent pas être étendues.
- **Mission 2 (c)** : le bon outil est le mode `--familles` de `tests/puissance_t8.R` (le mode de #379), pas la chaîne réduite du volet B. Il tourne déjà sur le moteur modifié (essai exécuté, INTÉGRITÉ OK). Il ne relève que des p Monte-Carlo : il faut lui ajouter des colonnes (§ 2.3). Coût : environ 7,8 h de CPU, soit 1,9 à 2,3 h d'horloge sur 4 processus, au seuil de M42.

---

# 0. Cadre et sources

- **Arbre.** HEAD `b4f3348`, `R/engine.R` non modifié. Au début de la consultation, la copie de travail était sur `claude/regeneration-48`, même tête. Elle est ensuite passée sur `claude/bartels-et-enveloppes`, et une autre session y modifie, sans commit, `tests/calibration_mc_t8.R`, `tests/p_conditionnelle_regime_t8.R` et `tests/unitaires/outils_p_mc_regime.R` (correction des mineurs résiduels de l'audit, d'après le contenu). Mes calculs du moteur n'en dépendent pas : `R/` est inchangé.
- **Lu.**
  - `tableau-avant-apres-etape-4.md`, `synthese.md`, `actuary-specification-etape-2.md` (§ 1.10, 1.11 et 1.12) ;
  - dans `R/engine.R` : `engine_p_famille()` (l. 5793), `.engine_minp_rangs()`, `stat_bartels()`, `.bartels_loi()`, `bartels_p_exacte()`, `bartels_p_min()` (l. 3299-3385) ;
  - en-têtes et code concernés de `tests/p_conditionnelle_regime_t8.R`, `tests/calibration_mc_t8.R` et `tests/puissance_t8.R` (mode `--familles`) ;
  - T0 de `docs/tableaux/20261127-issue379-familles-ln.md` ;
  - ADR 0018, tableau des critères.
- **Commandes exécutées** (R 4.3.3, `LC_ALL=C.UTF-8`, scripts dans le scratchpad, hors dépôt) :
  - `m1.R` et `m1b.R` : sept cas de `CAS`, comparés par clé aux références de HEAD, plus un recalcul indépendant de la p de E. ;
  - `lc.R` : recalcul indépendant de la p de LC, avec et sans Bartels ;
  - `liss.R` : tailles atteignable et lissée de Bartels à B = 999 ;
  - `Rscript tests/puissance_t8.R --familles --essai --n 1 --coeurs 4` : code 0, journal dans `essai.log`.
- Fichiers dans le scratchpad de la session (non versés) : `m1.R`, `m1b.R`, `lc.R`, `liss.R`, `essai.log`.

# 1. Mission 1 : p-values sans verdict

## 1.1 Valeurs (vérifié)

| Cas | E. : k | p_mc E. | err_mc E. | LC : k | p_mc LC | err_mc LC |
|---|---|---|---|---|---|---|
| premium, reserve1, premium_ii6, premium_net | 3 → 4 | 0,316 → **0,350** | 0,014709 → 0,015091 | 17 → 18 | 0,131 → **0,136** | 0,010675 → 0,010845 |
| premium_interieur (V3b) | 5 → 6 | 0,423 → **0,460** | 0,015631 → 0,015769 | 22 → 23 | 0,650 → **0,653** | 0,015091 → 0,015060 |

- **Conformité au § 1.10 : exacte.** L'écart à la prévision est nul : 350/1000, 136/1000, 460/1000 et 653/1000. Le critère « ± 1/(B_eff + 1) = ± 0,001 » est donc tenu avec une marge entière. B_eff de famille = 999 partout, sans aucun NA dans la colonne Bartels.
- **Recalcul indépendant** (`m1b.R` pour E., `lc.R` pour LC) : comptages par `sum(v >= x)` et `sum(v <= x)`, sans `rank()` ni `.engine_minp_rangs()`, directement depuis `stats_boot` et `stats_obs`. Il redonne 350 et 316, 460 et 423 (E.), 136 et 131, 653 et 650 (LC). Les colonnes sans Bartels redonnent donc exactement les références.
- **err_mc** = √(p(1−p)/B_eff), vérifié pour chaque valeur. La baisse de l'erreur de LC sur premium_interieur (0,01509 → 0,01506) est attendue : p s'éloigne de 0,5.
- **`stat` (m_obs) inchangé** : 0,188 pour E. et 0,018 pour LC (cas δ̂ = 1) ; 0,22 et 0,105 (premium_interieur). Le champ n'apparaît pas dans les écarts, et le recalcul donne le même m_obs avec et sans Bartels.

## 1.2 Cohérence avec l'erreur Monte-Carlo (vérifié, avec une démonstration élémentaire)

- **La hausse 0,316 → 0,350 n'est pas une fluctuation Monte-Carlo, et elle ne se lit pas contre err_mc (± 0,015).** Les deux p sont calculées sur les **mêmes** 999 réplications. L'écart est déterministe et vient de la seule composition de la famille.
- **Démonstration.** Soit m(i) = min_j a_j(i), le numérateur commun de `.engine_minp_rangs()`. Ajouter un membre donne m'(i) = min(m(i), a_B(i)) ≤ m(i) pour tout item i.
  - La p Monte-Carlo observée de Bartels (0,49, ou 0,526 sous V3b) dépasse le m_obs de la famille (0,188, ou 0,22). Donc m'(0) = m(0).
  - Par conséquent, #{i : m'(i) ≤ m'(0)} ≥ #{i : m(i) ≤ m(0)}.
  - La p ne peut que croître. Elle croît de 34/1000 (E., δ̂ = 1), 37/1000 (E., V3b), 5/1000 et 3/1000 (LC) : ce sont les réplications où seule la statistique de Bartels passe sous le minimum observé.
- **Lecture.** C'est le prix connu du minP : un membre qui ne signale rien sur ces données augmente la p de famille. Il n'y a là aucune anomalie.
- **Ligne Bartels elle-même.**
  - Cas δ̂ = 1 : p Monte-Carlo 0,49 contre p exacte retenue 0,4703373. L'écart, 0,0197, vaut 0,72 err_mc (0,0272) : la p exacte et la p Monte-Carlo estiment bien la même quantité (convention du doublement des deux côtés).
  - premium_interieur : 0,526 (V3b). Cette valeur n'est pas comparable à la p exacte non attribuée (0,6121), car la loi de référence est différente (conditionnelle au régime, non échangeable).

## 1.3 Rien d'autre ne change (vérifié)

- σ_USP : `parametre_final` `identical()` sur les cinq cas lognormaux.
- **Toutes les lignes existantes** hors des deux lignes de lecture conjointe E. et LC sont `identical()` par clé (famille, test). Cela couvre les verdicts, les p et les `detail`, et les p de famille B., D. et F.
- Décompte des verdicts après l'ajout :
  - premium : OK 17, ALERTE 1, ECHEC 1, INFO 35 (la ligne Bartels ajoute un OK) ;
  - premium_interieur : OK 24, ALERTE 1, INFO 29.
- **`stats_boot` : anciennes colonnes `identical()` au bit près aux références produites par la CI** (sur cette machine), de même que `stats_obs` (anciens éléments), `p_mc`, `err_mc`, `B_effectif`, `granularite_stat`, `motif_mc` et `p_min_mc` sur leurs anciens noms, et les autres éléments du bootstrap. Les composantes hors `tests`, `bootstrap` et `metadata` sont toutes `identical()`.
- `reserve2` et `reserve2_trapeze` : toutes les composantes hors `metadata` sont `identical()` aux références.
- **Textes des `detail`.**
  - E. : « Tests de la famille (cles mc_nom) : [DW, LB2, Runs, Bartels] », et [DW, LB2, Runs, Bartels, DWr, Runsr] sur premium_interieur. L'ordre suit celui des lignes, Bartels étant au rang 31 après les suites.
  - LC : « compte tenu des 18 tests », et 23 sur premium_interieur.
  - Ces textes sont conformes à `DETAIL_P_FAMILLE` et `DETAIL_P_GLOBALE`, et aucun nombre issu du bootstrap n'y est imprimé (règle #76).

## 1.4 Verdict

- **Validé.**
- Réserve de forme, non bloquante : la validation porte sur le calcul local contre les références de HEAD. Le tableau avant / après de la régénération par la CI fait foi. Je n'attends aucune surprise : à 1e-6, les p de famille sont des rapports d'entiers, et les anciennes colonnes sont déjà identiques au bit près aux références de la CI. Il reste un risque de principe (*hypothèse*, non mesurée) : une inversion de rang dans la colonne Bartels si deux z d'une réplication sont distants de moins de la dérive entre plateformes (≈ 3,5e-7).

# 2. Mission 2 : protocole

## 2.1 (a) `tests/p_conditionnelle_regime_t8.R` sur J1 et J2

- **Constat (vérifié).**
  - Les valeurs brutes de #221 (`docs/tableaux/20261008-issue166-brut-J1.tsv` et `-J2.tsv`) ont 34 colonnes `p_mc:` et aucune pour Bartels.
  - Le script lit `M[, paste0("p_mc:", STATS)]` avec `STATS` = 32 clés : l. 3080 (chemin principal) et l. 2818 (`--prevol`). L'exécution s'arrête donc sur une erreur d'indice, et non sur un contrôle nommé.
  - Le contrôle (t2) (l. 3088), qui exige `p_retenue:<ligne>` pour les 45 lignes de T2, échouerait aussi : la ligne Bartels est au périmètre de T2.
- **Les options.**
  1. **Reproduire le TSV.** Il faudrait relancer `calibration_mc_t8.R` (R = 2 000, J1 et J2, `run_engine()` complet). D'après la durée mesurée par réplication (9 à 17 s), j'estime le coût à environ 13 h de CPU, soit 3,5 h d'horloge sur 4 processus (*hypothèse*, extrapolation). Cela passe par M42 (b), pour une colonne qui ne sert à aucune question de S10. **Non recommandé.**
  2. **Adapter le script pour tolérer l'absence de Bartels, dans S10.** Une liste fermée `STATS_POST_221 <- "Bartels"` serait contrôlée à l'égalité exacte (toute autre colonne absente resterait un ÉCHEC). (i1) et (t2) seraient restreints aux statistiques et lignes antérieures à #221, Bartels étant déclarée « non couverte ».
     - C'est valide : par invariance (§ 1.11 de la spécification, mesurée ici en § 1.3), les p de V1 des 31 anciennes statistiques sont inchangées.
     - Mais ce chantier n'a pas d'utilité dans S10, et il toucherait aussi la référence lissée (voir (b)).
  3. **Recommandé : hors de la mesure de S10, daté, avec un arrêt explicite.**
     - Dans le commit `tests:` qui corrige déjà ses en-têtes (mineur (i) de l'audit), remplacer l'erreur d'indice par un `stop()` daté. Proposition : « valeurs brutes de #221 antérieures à #48 : colonne p_mc:Bartels absente ; J1 et J2 non exécutables depuis #48 (S10, 28/11/2026) », aux deux points de lecture.
     - J3 et la partie P ne lisent pas ces colonnes sur le chemin principal (*hypothèse* tirée de la lecture, non exécutée).
- **Ce qui manquera.** La calibration conditionnelle V3b de Bartels sur J2, au sens de #229, n'est mesurée par rien. Q-S10-5 (a) l'approche par le point N de J2 (§ 2.3). Je ne propose pas d'issue : selon l'ADR 0018, c'est un outil de mesure sans effet sur σ_USP, un verdict ou une p-value du moteur.

## 2.2 (b) Bartels dans `LOI_STAT` de `tests/calibration_mc_t8.R`

- **Écart mesuré** (vérifié, `liss.R` : loi de `.bartels_loi(8)` du moteur, formules de `lois_discretes()` reprises de l'en-tête du script).

| α | taille atteignable | taille lissée à B = 999 | référence nominale du script (`niveau_mc_continu`) | écart lissée − nominale | demi-largeur de l'IC de Clopper-Pearson à R = 2 000 |
|---|---|---|---|---|---|
| 0,10 | 0,09613 | **0,09320** | 0,098 | −0,0048 | ≈ 0,013 |
| 0,05 | 0,04702 | **0,04474** | 0,048 | −0,0033 | ≈ 0,009 |

- **Lecture.** L'écart est inférieur à l'IC mais systématique : environ 37 % de la demi-largeur à 0,10. Contre la référence nominale, Bartels paraîtrait légèrement conservateur à tort.
- La doctrine du script, fixée par les réponses d'`actuary` du 30/09/2026, est sans ambiguïté : une loi de référence discrète se compare à sa taille lissée. Bartels, avec 147 atomes et une p exacte énumérée, en relève.
- **Recommandation : oui, dans S10**, dans le commit `tests:` qui touche déjà ce fichier.
  - Ajouter une loi `bartels` à `lois_discretes()` :
    - atomes : les N de `.bartels_loi(8)`, ou le RVN par `USP_CATALOGUE_MC$Bartels$calc` sur les 8! permutations que le script forme déjà pour Spearman et Mann-Kendall ;
    - p exacte par `bartels_p_exacte()`, fonction de la ligne ;
    - contrôle d'égalité des effectifs avec `.bartels_loi(8)`, comme pour `.mk_loi_exacte()`.
  - Étendre le contrôle (f) à la ligne Bartels.
  - Valeurs attendues : atteignable 0,09613 et 0,04702, lissée 0,09320 et 0,04474 (à 5e-6).
- **Piège à éviter (vérifié par lecture).**
  - `LOI_STAT` et `LIB_LOI` sont copiées dans `tests/p_conditionnelle_regime_t8.R` (l. 819-823) et dans `tests/grille_regime_t8.R` (l. 393-395). Leur `lissees()` lit la ligne « Tailles des lois discrètes » du T0 des tableaux de #221 et rend `NULL` dès qu'**une** entrée de `LIB_LOI` y manque.
  - Étendre ces copies ferait donc retomber **toutes** les références discrètes de ces scripts sur le seuil.
  - Il faut les laisser telles quelles, en déclarant en en-tête l'asymétrie : Bartels y est au seuil. `tests/unitaires/test_affichage_regime_t8.R` (l. 50-51) lit ces noms dans le script : à vérifier par `coder`.
- Cette question est indépendante de Q-S10-5 (a), qui ne lance pas `calibration_mc_t8.R`.

## 2.3 (c) `tests/puissance_t8.R` et protocole minimal de Q-S10-5 (a)

### Ce que fait le script aujourd'hui (vérifié)

- **Volet B (chaîne réduite)** : `LIG_B = c(SIX, STAB)` (l. 740), douze lignes **sans Bartels**. Il ne convient pas.
- **Mode `--familles`** (#379) : c'est le script et le protocole de #379, confirmés par l'en-tête (l. 365-449) et par le T0 du tableau de #379.
  - Il passe chaque réplication par `run_engine()` complet.
  - `CLES_LN = names(USP_CATALOGUE_MC)` : la colonne `pmc:Bartels` et l'appartenance de Bartels à E. et à LC sont donc prises **automatiquement**.
  - Essai exécuté sur HEAD (`--essai --n 1 --coeurs 4`) : code 0, INTÉGRITÉ OK. Le contrôle K-F3 (recalcul indépendant des p de famille) et le contrôle de la chaîne (8 réplications identiques) passent.
- **Ce qui manque** : le mode ne relève que `p_mc` (`pmc_cles()`). Or la ligne Bartels retient la p **exacte** à π̂ constant. Les taux de rejet de Bartels, des suites et de DW sur la **p retenue** n'y sont pas, pas plus que la nature de la p, le champ `inoperant` et la référence idéalisée.

### Modifications minimales (pour `coder`, un commit `tests:`)

1. **Relevé par réplication** pour `LIG_S10 = c("Bartels", "Runs", "DW")`, ligne principale par `mc_nom`. Par économie, on peut prendre tous les membres de E. (DW, LB2, Runs, Bartels, DWr, Runsr).
   - Colonnes `pr:` (p retenue), `nat:` (exacte / Monte-Carlo V1 / Monte-Carlo V3b, lue dans `nature_p`), `ver:` (verdict) et `inop:` (champ `inoperant`).
2. **p de famille sans Bartels, dans la même réplication.** Pour E. et LC, recalculer la p depuis `stats_boot` en retirant la colonne Bartels, avec l'écriture de `fk_recalcul()` : colonnes `pf0:E.` et `pf0:LC`.
   - Aucun tirage nouveau. Par l'invariance du § 1.3, c'est exactement la procédure sans Bartels.
   - On obtient ainsi un McNemar apparié « famille avec Bartels contre famille sans Bartels ». Ne pas apparier avec le brut de #379, calculé sous un autre md5 du moteur.
3. **Référence idéalisée, dans la même réplication, sans graine nouvelle** : `bartels_p_exacte()`, `runs_p_exacte()` et `dw_p_exacte()` appliquées à la ligne d'innovations ε'_b du point (celle que reçoit `simuler_alt()`). Colonnes `pid:Bartels`, `pid:Runs` et `pid:DW`. C'est la p à π connu, sans réajustement, à B infini. Coût : quelques millisecondes. *Hypothèse à vérifier par `coder`* : la forme d'entrée de `dw_p_exacte()` (le volet A l'applique à l*).
4. **Contrôles.**
   - (C1, **bloquant**, dérivé : *vérifié par raisonnement*, à confirmer à l'essai) : sur J1, FIT0 a δ̂ = 1, donc π_t est constant dans le modèle générateur. Quand δ̂* = 1 (nature exacte), on a rangs(z) = rangs(ln r*) = rangs(ε'_b). D'où :
     - `pr:Bartels` identique à `pid:Bartels`, et `pr:Runs` identique à `pid:Runs` ;
     - `pr:DW` égal à `pid:DW` à 1e-10 près (invariance affine).
   - (C2, **bloquant**) : point N, référence idéalisée de Bartels. L'IC de Clopper-Pearson bilatéral à 99,9 % contient 0,09613 et 0,04702 : c'est exact par construction.
   - (C3, **rapporté, non bloquant**) : point N, ligne Bartels du moteur restreinte à la nature exacte, sur J1 et sur J2, face à 0,09613 et 0,04702. C'est la mesure de l'effet de sélection par le régime δ̂* = 1 à volumes variables (réserve du § 1.5 de la spécification).
   - Contrôles existants du mode inchangés (K-F3, chaîne, copie fk, critère 6).
5. **Synthèse (tableau nouveau)**, par jeu, point, ligne ∈ {Bartels, suites, DW} et α ∈ {0,10 ; 0,05} :
   - n, rejets (p retenue < α), taux, IC de Clopper-Pearson à 95 % ;
   - inopérants comptés à part, comme non-rejets ;
   - ventilation par nature et par régime δ̂* ;
   - McNemar exact apparié bilatéral **Bartels contre suites** et **Bartels contre DW** (même b, même point), plus chaque ligne contre N ;
   - moteur contre référence idéalisée (McNemar apparié : prix du réajustement et de B fini) ;
   - E. et LC : tableaux F existants du mode, plus « avec contre sans Bartels » (McNemar apparié sur `pf:` et `pf0:`).
   - À α = 0,05, la ligne des suites est inopérante à π̂ constant (p_min = 4/70 > 0,05) : le McNemar Bartels contre suites y est dégénéré par construction, à déclarer.

### Paramètres (ceux de #379, aucune graine nouvelle)

- Jeux J1 et J2.
- Points N, A(ρ = 0,5), T(D = 2), R(t₀ = 4, Δ = 2) : `--points N,A+0.5,T2,R4_2`.
- R = 300 (b = 1..300) ; B = 999 ; moteur à α = 0,10 (règle R1 évaluée à 0,10), lecture à 0,10 et 0,05.
- Graines : matrice e 20260931 (`--graine` 20260930 + 1) ; bootstrap 20260831 + 1000 b ; flux V3b + 539 169.
- Sorties : tableau daté et brut TSV dans `docs/tableaux/`. Le nom est un choix de `coder` et d'`architect` : le mode écrit `<date>-issue379-familles-ln`, un nom portant `issue48` serait plus lisible. Le tableau du 27/11 reste, daté, pour E. et LC sans Bartels.
- **Précision.** À R = 300, la demi-largeur de l'IC à 95 % est ≤ 0,057. Le McNemar ne distingue Bartels de DW que si les paires discordantes sont nombreuses. Une absence de significativité ne vaudra **pas** équivalence.

### Coût d'horloge et pré-vol (M42)

- **Mesuré** (essai de ce jour, n = 1, 4 processus, machine non contrôlée) : 9,0 à 9,7 s par réplication sur J1 ; 9,3 à 16,7 s sur J2 selon le régime δ̂*. Contrôle de la chaîne : 2,4 à 7,6 s.
- **Extrapolé par le script** : 7,75 h de CPU, **1,94 h d'horloge**. C'est cohérent avec #379 (27 089 s de réplications + 993 s de contrôles = 7,8 h de CPU).
- Les ajouts (points 1 à 3) coûtent moins d'une seconde par réplication (*hypothèse*).
- **Estimation : 1,9 à 2,3 h d'horloge** (*hypothèse*). La queue des groupes n'est pas comptée, et n = 1 est bruité sur J2.
- **Pré-vol recommandé, après la modification du code** : `LC_ALL=C.UTF-8 Rscript tests/puissance_t8.R --familles --essai --n 3 --coeurs 4`, environ 2 min, pour réextrapoler. Lancer ensuite avec `--arret-apres 110`, et prévoir un second segment repris depuis le dossier de travail. Au-delà de 2 h, l'accord exprès du mainteneur est requis (M42 (b), décision à PM-1).

# 3. Retour

- **Statut : `complet`** pour la mission 1 (citations du code, mesures exécutées) et pour les choix de protocole (a), (b) et (c). Les durées (c) et le contrôle C1 restent des *hypothèses* à confirmer au pré-vol.
- **Résultat.**
  - Mission 1 : **validé**, avec une réserve de forme (le tableau de la CI fait foi).
  - (a) Hors de S10 pour la mesure, avec un arrêt explicite et daté ; ni reproduction du TSV ni adaptation.
  - (b) Bartels ajoutée à `LOI_STAT` de `calibration_mc_t8.R` seulement (lissée 0,09320 et 0,04474), copies inchangées.
  - (c) Mode `--familles` complété par cinq ajouts ; protocole et coût ci-dessus.
- **Preuves.**
  - *Vérifiées* :
    - valeurs et identités du § 1 (`m1.R`, `m1b.R`, `lc.R`) ;
    - recalcul indépendant de E. et LC ;
    - démonstration de la monotonie ;
    - colonnes des TSV de #221 (aucune `p_mc:Bartels`) ;
    - lectures des l. 2818, 3080 et 3088 de `p_conditionnelle_regime_t8.R` ;
    - tailles atteignables et lissées de Bartels (`liss.R`) ;
    - `CLES_LN` et `LIG_B` de `puissance_t8.R` ;
    - essai `--familles` (code 0, INTÉGRITÉ OK, durées).
  - *Hypothèses* :
    - aucune inversion de rang entre plateformes ;
    - J3 et P non affectés par l'absence de colonne ;
    - coût de reproduction du TSV de #221 (≈ 3,5 h d'horloge) ;
    - coût de la mesure (1,9 à 2,3 h) ;
    - forme d'entrée de `dw_p_exacte()` pour la référence idéalisée ;
    - contrôle C1 (dérivé par raisonnement, non exécuté).
  - *Non vérifiés* : comportement de `test_affichage_regime_t8.R` si `LOI_STAT` change ; Bartels (1982) sur pièce (inchangé depuis l'étape 2, sans effet ici).
- **Informations manquantes** : tableau avant / après de la régénération par la CI, non encore produit à HEAD.
- **Décisions non résolues.**
  - Mainteneur : accord exprès si le pré-vol dépasse 2 h (M42 (b)) ; nom du tableau de sortie (`architect`).
  - Session : rattacher (a) et (b) au commit `tests:` des mineurs résiduels, déjà en cours dans l'arbre.
- **Critères déclenchés** (routage, § 4) :
  - changement de résultat : p de E. et LC, validées ici ; les verdicts ajoutés ont le visa PM-2 ;
  - validité à T = 8 qu'aucun résultat exact ne tranche : l'effet de sélection par le régime sur l'exactitude de Bartels, que seule la mesure C3 tranche.
  - Aucun désaccord avec `audit`, un autre expert ou un ADR.
- **Constats hors périmètre (ADR 0018, sans filtre).**
  1. Copie de travail modifiée par une autre session pendant la consultation (trois fichiers de `tests/`, sans commit) ; branche passée de `claude/regeneration-48` à `claude/bartels-et-enveloppes`. Critère : aucun. Information de traçabilité : mes calculs n'en dépendent pas.
  2. `docs/tableaux/20261127-issue379-familles-ln.md`, T0, ligne « Durée » : « 741 s d'horloge, 4 processus » porte sur le seul dernier segment, alors que la somme (27 089 s) porte sur toute la mesure. Lu seul, ce chiffre sous-estime le coût. Critère : aucun (mineur).
  3. `tests/p_conditionnelle_regime_t8.R` l. 2818 et 3080 : erreur d'indice au lieu d'un contrôle nommé depuis #48. Critère : aucun, car l'outil est hors CI et sans effet sur σ_USP, un verdict ou une p-value (traité en § 2.1).
  4. Copies de `LOI_STAT` et `LIB_LOI` (`grille_regime_t8.R` l. 393-395, `p_conditionnelle_regime_t8.R` l. 819-823) : l'extension d'une copie annulerait toutes les références discrètes par `lissees()`. Critère : aucun ; risque à signaler à `coder` (§ 2.2).
- **Prochaine action recommandée.**
  1. Régénération par la CI, puis contrôle que son tableau égale le § 1.1.
  2. Commit `tests:` (`coder`) pour (a) et (b), en même temps que les mineurs résiduels.
  3. Commit `tests:` (`coder-approfondi`, contrat de mesure) pour les ajouts du § 2.3, puis `audit` léger.
  4. Pré-vol `--essai --n 3`, puis mesure de Q-S10-5 (a), segmentée si elle dépasse 2 h, sur accord du mainteneur.
