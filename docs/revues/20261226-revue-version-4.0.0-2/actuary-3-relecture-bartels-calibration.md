*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « Bartels, lecture conjointe, calibration par régime (B4) », le 26/12/2026.*

# Relecture de fond, lot AB : test de Bartels, lecture conjointe, calibration par régime (B4)

Dépôt lu sur `claude/revue-version-4.0.0-2` (têtes `de314bd` puis `0a01593` ; `R/`, `tests/` et `.tex` identiques à `main` `568f802` ; md5 de `R/engine.R` : `028bd6e01248871ea0463f594504b4e1`, vérifié). Aucun fichier du dépôt n'a été modifié, aucune issue ni commentaire créé. Chaque conclusion porte **[V]** (vérifié : passage cité ou commande exécutée), **[H]** (hypothèse) ou **[NV]** (non vérifié).

**En bref.** Trente décisions sur trente-quatre sont confirmées. Quatre (D-23, D-24, D-26, D-27) sont renvoyées à un seul constat, AB-1, *décision à reconfirmer*, d'importance haute : la décision Q-2 (« documenter l'écart de Mann-Kendall, moteur inchangé ») a été prise avant la mesure de l'ordre des volumes, et sans qu'une p-value de Monte-Carlo conditionnelle au régime, déjà mesurée dans le dépôt et qui corrige l'écart sur le jeu J2, ait été présentée. Rien n'est faux dans le moteur ni dans le document ; quatre défauts mineurs.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- Brief commun de l'étape 4 ; `docs/revue-de-version.md` (rubriques 1 et 2, D-1 à D-196) ; inventaire A (`actuary-1-inventaire.md`) et son complément (`actuary-1b-inventaire-complement.md`), signalements 1 à 5 et 12.
- `docs/latex/doc_tests_usp.tex` à `568f802` :
  - section « Nature des p-values et validité à T = 8 », l. 7773-11197 (quatre statuts, encadré de la hiérarchie, règles R1 à R15, `sec:deuxerreurs`, `sec:t8`, tableaux 1 et 2, `tab:pmin`, `tab:tracabilite-puissance`, `sec:base-residus`, variantes, tests fragiles, tête de la partie III) ;
  - section « Lecture conjointe des tests », l. 20180-20573 (tête, `fiche:p-famille`, `fiche:p-globale`) ;
  - fiches Mann-Kendall (l. 12015-12086), Durbin-Watson (l. 13526-13615), Ljung-Box (l. 13617-13684), suites (l. 13686-13788), Bartels (l. 13790-13886) ;
  - synthèse, l. 23202-23591 ;
  - `sec:calibration-mc`, l. 20645-20756, 20966-20984, 21030-21042 et 21090-21110.
- Diff du `.tex` de B4 (`git diff -U0 f682f4b..21d482d`, 84 blocs) : lignes retirées et lignes ajoutées.
- ADR 0001, annotations du 15/10 et du 25/12/2026 ; ADR 0003, annotation du 25/12/2026.
- Dossier `docs/revues/20261224-b4-bartels-lecture-conjointe/` : `README.md`, `actuary-1` à `actuary-7`, `audit-659-leger`, `audit-660-leger` et `-relecture`, `audit-661-leger` et `-relecture`, `audit-661-ordre-volumes`, `audit-662-leger` et `-relecture`, `audit-revue-finale`, `app-review-660-legere`, `coder-661-ordre-volumes`.
- Relevés : `docs/tableaux/20261225-issue661-regime-ordre-volumes.md` (T0 à T7) ; `20261225-issue661-regime-p-exactes.md` (T0, T5, T7) ; `20261224-issue659-premium.md`.
- Revue précédente (`docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`) : fiches CV-13, CV-14, CV-17, CV-18 et CV-19, tableau des constats CV-1 à CV-38, lignes D-47 à D-65.
- Corps et handoffs de la PR #682 (export hors dépôt) pour Q-2 et les « faits portés à la connaissance du mainteneur » ; feuille de route, § 3 « B4 au 25/12/2026 » et § 4, lignes E-24/12 et E-25/12 (B4, séance).

**En partie**
- `docs/tableaux/20261225-issue661-regime-p-exactes.md` : T1 à T4 et T6 non relus ligne à ligne (les 52 cellules du tableau du document ont été recalculées depuis le TSV par `actuary` et par `audit`, rapports lus).
- `docs/tableaux/20261018-issue229-p-conditionnelle-regime.md` : aide à la lecture, critère, et lignes de T1 et T1 bis des statistiques MK, SpearTps, SpearVol, DW, Runs, BP, Grubbs, SW, Smirnov et Cox-Stuart ; `20261010-issue229-p-conditionnelle-puissance.md` : lignes MK seulement.
- `docs/tableaux/20261127-issue379-familles-ln.md` (lignes E. et LC) et `20261128-issue48-familles-ln.md` (T0).
- ADR 0014 : lignes du contexte, de la décision (points 1 à 6) et des annotations qui nomment V1, V3a, V3b ou V3h, lues pour instruire D-23 ; `docwriter-fin-de-branche.md` (sections 1 à 5) et `docwriter-659-minimal.md` (70 premières lignes) ; `R/engine.R`, `tests/calibration_mc_t8.R`, `tests/outils_mesure_regime.R`, `tests/unitaires/test_bartels.R`, `tests/calibration_regime_p_exactes_t8.R` et `tests/calibration_regime_ordre_volumes_t8.R` : emplacements cités par les décisions seulement (le code est audité à l'étape 7).
- `docs/feuille-de-route.md` et `CONTEXT.md` : par Grep et tranches.

**Non lu**
- Tableaux #659 des quatre autres cas (valeurs vérifiées dans les `.rds`, mesure M1) ; fichiers `.tsv` de comptes ; `essais/` du dossier B4 ; PDF ; reste de l'état final de la revue précédente (inventaire D-n hors des lignes citées, défauts mineurs).
- Bartels (1982) : non lu sur pièce par le projet (déclaré en tête de `fiche:bartels`) ni par moi ; aucun résultat ne lui est prêté.

### 1.2 Mesures exécutées

R 4.3.3, `LC_ALL=C.UTF-8`, `source("R/charger_moteur.R"); charger_moteur()`, un seul processus, moins de deux minutes chacune. Scripts : `/tmp/claude-0/s/677853716254/scratchpad/ab/verif1.R`, `verif2.R`, `verif3.R`, `verif4.R` (hors dépôt).

| Mesure | Objet | Sortie |
|---|---|---|
| **M1** (`verif1.R`) | Références `premium`, `reserve1`, `premium_interieur` ; `run_engine()` à B = 99 sur les T premières années de J1 | Bartels : type `diagnostic`, `INFO`, `p_exacte` 0,4703373, `p_mc` 0,49, `p_retenue` `NA`, `p_min` 9,92e-05, `p_min_mc` `NA` (`premium_interieur` : `p_exacte` `NA`, `p_mc` 0,526). Famille E. : 0,316, k = 3 ; ligne globale : 0,131, k = 17 (`premium_interieur` : 0,423, k = 5 ; 0,650, k = 22). Mann-Kendall : nature `exacte`, p retenue 0,7195, `p_mc` 0,758, variante `V1`, régime `bord1`. T = 7 et T = 6 : 51 lignes, aucune ligne de famille E. (Durbin-Watson seul test de E.) ; T = 8 : 54 lignes |
| **M2** (`verif2.R`, graine propre 77120611) | Réplication indépendante du plan III de #661 (volumes de J2, δ = 1, β et γ ajustés à J2), 1 200 jeux, 596 à π̂ constant ; p exacte de Mann-Kendall par `mk_p_exacte(plancher = 0)` | Sachant π̂ constant, seuil 0,10 : ordre réel 7/596 = 0,0117 [0,0047 ; 0,0240] ; ordre défavorable du relevé (200 ; 90 ; 80 ; 60 ; 50 ; 120 ; 150 ; 300) 54/596 = 0,0906 [0,0688 ; 0,1166]. Seuil 0,05 : 0,0034 et 0,0403 [0,0260 ; 0,0593]. Tous jeux, ordre réel : 68/1 200 = 0,0567 [0,0443 ; 0,0713] (taille 0,0610). Dans le même script, puissance du McNemar exact pour 0,10 contre 0,18, 300 paires, décisions indépendantes : 0,779 |
| **M3** (`verif3.R`, graines propres) | Loi de S de Mann-Kendall sachant π̂ constant, volumes de J2, δ = 1, pour γ = −2,82 et γ = −1,82 (γ de J2 ∓ 0,5), 950 jeux chacun | γ = −2,82 (481 jeux à π̂ constant) : ordre défavorable, P(\|S\| ≥ 16) = 0,1081 [0,0818 ; 0,1393], P(\|S\| ≥ 18) = 0,0541 ; ordre réel, P(\|S\| ≥ 16) = 0,0229, P(\|S\| ≥ 12) = 0,0998. γ = −1,82 (496 jeux) : 0,0907 [0,0669 ; 0,1195], 0,0544 ; 0,0081, 0,0867 |
| **M4** (`verif4.R`, aucun tirage) | Recalcul des taux de T1 bis de #229 depuis les valeurs brutes versionnées (`docs/tableaux/20261018-issue229-p-conditionnelle-regime-brut.tsv`), régime bord 1 | J2 (722 réplications), seuil 0,10 : Mann-Kendall, p marginale V1 22/722 = 0,0305, p conditionnelle V3b 58/722 = 0,0803, discordances 36 / 0 ; Spearman / temps 44 puis 73 (29 / 0) ; Durbin-Watson 88 puis 83 (6 / 11) ; Breusch-Pagan 87 puis 40 (0 / 47). Seuil 0,05, Mann-Kendall : 4 puis 31 (27 / 0). J1 (bord 1) : Mann-Kendall 0,077 puis 0,082 ; Breusch-Pagan 0,1285 puis 0,1104 (0 / 18) |

M2 retrouve, sous d'autres graines, les deux chiffres qui portent le constat AB-1 (relevé officiel : 0,0173 [0,0149 ; 0,0201] dans l'ordre réel, 0,1011 [0,0929 ; 0,1098] dans l'ordre défavorable). M3 est un indice indirect, discuté en AB-1 ; ce n'est pas une mesure de procédure. M4 retrouve au compte près, depuis le brut versionné, les taux du relevé de #229 cités en AB-1.

### 1.3 Un verdict par décision du lot (34)

| D-n | Verdict | Justification |
|---|---|---|
| D-1 | confirmée | Tableau de `premium` relu ; valeurs retrouvées dans les `.rds` (M1) : cinq verdicts OK → INFO, E. 0,316 et 0,423, ligne globale 0,131 et 0,650, σ_USP inchangé **[V]**. La décision de fond (CV-17 (b)) est de la séance précédente, non rouverte. Signalement 12 : l'opérance de Bartels au seuil 0,05 figurait dans la fiche CV-17 soumise au mainteneur (« une p fine, opérante à α = 0,05 » ; option (a) « si le mainteneur tient à un test de rangs opérant à 0,05 ») : l'effet a été vu, pas de fait nouveau **[V]** |
| D-2 | confirmée | Forme identique à « Spearman ratio / temps » ; champs lus dans les références (M1) **[V]** |
| D-4 | confirmée | Le motif est la désignation d'un seul test d'autocorrélation d'ordre 1 par base, sans seuil de puissance : cohérent avec l'annotation du 15/10/2026 et avec le texte du document (l. 8195-8221, 13840-13845). Formulation de l'ADR trop générale : défaut mineur m-1 |
| D-5 | confirmée | `p_min_mc` `NA` sur la ligne, plancher gardé dans `bootstrap$p_min_mc` (M1 ; `.tex` l. 8053-8055) **[V]** |
| D-6 | confirmée | Mesuré à T = 7 et T = 6 (M1) : c'est l'état d'avant #48, dit au document (l. 20386-20387) et à la PR **[V]** |
| D-7 | confirmée | Figer le script par un arrêt aurait rendu non rejouable la mesure de #379, que le document cite ; la mesure de #48 garde son commit et son md5 en T0 de son relevé (`89177c7`, lu) **[V]** |
| D-8 | confirmée | Taux relus dans `20261127-issue379-familles-ln.md` : E. sous AR(1) 0,227 [0,181 ; 0,278] et 0,180 [0,138 ; 0,228] ; ligne globale 0,130 à 0,397 **[V]** |
| D-9 | confirmée | Réserve exacte et utile ; elle sera levée par #677, dont la spécification compare les p de famille et globale au brut de #297 (identité déjà vue sur 10 réplications selon cette spécification) **[NV]** par moi |
| D-10 | confirmée | Mesures présentées comme celles des p restituées, à l'état du moteur où la ligne était un test, avec la mention que le script courant ne les produit plus (l. 13856-13863) **[V]** |
| D-12 | confirmée | « ou non mesurée » corrige une formule qui aurait été trompeuse pour D. et M2 (6 cellules sur 6 et 4 sur 5 non distinguées du niveau, aucun plan visant leur écart) ; plus prudente que la formule de CV-14. Accusé de réception du mainteneur non trouvé : question à `architect` (§ 4) |
| D-13 | confirmée | Les deux retouches lèvent deux ambiguïtés réelles (« simulations » confondu avec les réplications de la ligne ; « l'hypothèse » au singulier) ; textes lus dans `R/engine.R:5975-5995` **[V]** |
| D-14 | confirmée | Décompte de 44 cellules sur 50 cohérent avec les classes par ligne d'`actuary-3` ; le trapèze est couvert par « ou non mesurée » ; le document le dit (l. 20246-20252) **[V]** par lecture des rapports et des lignes E. et LC, **[NV]** cellule par cellule pour les autres familles |
| D-15 | confirmée | Le document est plus précis que le texte du moteur, sans le contredire |
| D-17 | confirmée | Protocole reproductible et honnête sur sa portée (« muets sur d'autres volumes ou un autre T ») ; M2 retrouve le plan III sous d'autres graines **[V]**. Limite : deux vecteurs de volumes, chacun dans un seul ordre ; c'est la mesure d'ordre qui a montré que cet ordre décide du sens de l'écart (voir AB-1) |
| D-18 | confirmée comme lecture de calibration ; voir AB-1 pour son emploi comme déclencheur | Comparer à la taille exacte est juste pour dire si une p « exacte » l'est encore sachant le régime. Pour une ligne à verdict, la question du contrôle est aussi le seuil nominal : la bande classe « mineur » Durbin-Watson à 0,135 pour 0,10 et « matériel » Mann-Kendall à 0,10 pour 0,10 (AB-1, point 2) |
| D-19 | confirmée | Suites fixées avant l'exécution officielle, plus strictes que les précédents du dépôt du côté libéral d'un test ; aucune cellule de l'exécution officielle ne les déclenche (T7 du relevé) **[V]** |
| D-20 | confirmée | Risque d'au moins un faux échec borné à 3,6 % ; règle de confirmation unique écrite d'avance, non employée |
| D-21 | confirmée | Changer de graines avant l'exécution officielle n'aurait rien coûté et aurait rendu la confirmation indépendante de l'aperçu ; le choix inverse est déclaré au document (l. 10766-10767). Sans effet sur les écarts matériels (rapport de 1 à 3), retrouvés par M2 sous d'autres graines **[V]** |
| D-22 | confirmée | Deux seuils et quatre plans ne prouvent pas P(p ≤ u) ≤ u ; la mesure d'ordre a montré depuis que la borne est fausse en général (ordres libéraux) **[V]** |
| D-23 | → AB-1 | |
| D-24 | → AB-1 | Le motif corrigé reste incomplet sur deux points |
| D-26 | → AB-1 | Plan de mesure sain (choix sur une moitié, lecture sur l'autre, sommes exactes contrôlées) ; c'est le « sans suite » fixé d'avance qui est en cause |
| D-27 | → AB-1 | |
| D-28 | confirmée | Argument refait : δ̂ et le régime sont des fonctions symétriques des couples (x_t, y_t) ; pour une réalisation sans ex æquo, la part des T! ordres où une statistique des rangs de r_t rejette est sa taille ; l'espérance sachant un événement invariant l'est donc aussi. Vaut pour Mann-Kendall, Spearman / temps, Cox-Stuart et, à π̂ constant où z_t est une fonction croissante de r_t, les suites et Bartels ; non pour Durbin-Watson, ce que dit le texte. Contrôle (2) du script : égalités d'entiers **[V]** |
| D-29 | confirmée | Un tableau sans script est remplacé par un tableau produit par un script versionné ; l'ancien est gardé au suivi |
| D-30 | confirmée | Lu aux quatre rangées de `tab:nature` (l. 8900, 8910, 8998, 9007) **[V]** |
| D-31 | confirmée | Le motif de R7 est la non-échangeabilité à π̂ variable ; le taux hors régime en est un effet |
| D-33 | confirmée | `tests/outils_mesure_regime.R:20` lu ; arrêt dans les deux sens ; code à `audit` |
| D-35 | confirmée | La variante mesurée par ce script (p restreinte au régime) n'est pas dans le moteur ; un rejeu au commit cité suffit à un constat daté |
| D-36 | confirmée | Phrase exacte (l. 21103-21105) ; la reproduction relève de #677 |
| D-37 | confirmée | Quatre chiffres retrouvés à leurs sources citées dans le document (0,2624 ; 0,127 et 0,343 ; 45,5 % ; 0,130 à 0,397) et nature dite (calcul sans tirage, modèle limite, p de Royston non retenue, simulation) **[V]** |
| D-178 | confirmée | Quotients d'entiers sur 1 000 : `identical()` n'est pas plus strict que la comparaison des références, qui refuse déjà un écart de 1/1 000 sur une p **[V]** (`test_bartels.R:345-353`, M1) |
| D-190 | confirmée | Décision d'`actuary` (spécification B.2 : « garder le code, adapter les commentaires »), non de `coder` : m-3. Utile à #677, qui mesurera le niveau de la p de Monte-Carlo de Bartels |
| D-191 | confirmée | Empreintes citées en T0 du relevé ; contrôle (0) bloquant. Reproductibilité du fichier brut hors de sa plateforme d'origine : question à `audit` (§ 4) |

Signalements instruits : 1 (accusés de réception : AB-1 pour D-27, § 4 pour D-12) ; 2 (AB-1) ; 3 (p idéales du plan IV : grandeurs de contrôle, que le moteur ne calcule pas ; les omettre n'est pas un défaut) ; 4 (pour ce lot : le nombre de 128 ordres ex æquo n'est pas au document ; la puissance du McNemar citée l. 20333-20336 se recalcule, 0,779, M2) ; 5 (§ 4) ; 12 (D-1).

## 2. Constats de version

### AB-1 — Quand δ est estimé à 1, le taux de fausse alerte du test de tendance (Mann-Kendall) dépend de l'ordre des volumes ; la décision de ne rien changer au moteur a été prise avant la mesure, et sans qu'une correction déjà mesurée dans le dépôt soit présentée

- **Nature** : décision à reconfirmer. Rien n'est faux : le moteur calcule ce que dit le document, et le document donne les chiffres.
- **Importance** : **haute**. La décision porte sur la p-value retenue et le verdict de lignes de type test dans le régime le plus fréquent de l'outil (les quatre références lognormales à δ̂ = 1), et l'une des options touche la hiérarchie « exacte > Monte-Carlo ».
- **Objet** : D-23 (décision Q-2 du mainteneur, 25/12/2026), D-24 (motif donné), D-26 (mesure d'ordre déclarée « sans suite »), D-27 (trois faits signalés sans question) ; `.tex` l. 8598-8608, 10725-10767, 12083, 13599-13603 ; `R/engine.R:5363-5366`.

**Constat et preuve**

1. *Ce qui a été dit au mainteneur avant sa décision.* « L'écart de Mann-Kendall est conservateur sur les volumes de J2 mais serait libéral pour d'autres ordres chronologiques. Il se compense exactement en moyenne sur ces ordres, reste voisin du seuil nominal dans le cas défavorable que j'ai essayé (0,10 à 0,10), et la p Monte-Carlo actuelle montre la même baisse sur J2, donc ne le corrige pas » (`actuary-4-lecture-661.md`, § 5). Décision : feuille de route, § 4, E-25/12 (B4, séance) (1). L'essai portait sur Mann-Kendall seul, plans II à IV, hors dépôt **[V]**.

2. *Ce que la mesure versionnée a montré ensuite* (`docs/tableaux/20261225-issue661-regime-ordre-volumes.md`, T6 ; ordre choisi sur une moitié des jeux, lu sur l'autre) **[V]** :
   - Mann-Kendall, volumes resserrés de J1 (plan I) : 0,1061 [0,0977 ; 0,1149] au seuil 0,10 et **0,0599 [0,0535 ; 0,0669] au seuil 0,05** : le seuil nominal 0,05 est dépassé ;
   - Durbin-Watson, seul test d'autocorrélation désigné : **0,1349 [0,1204 ; 0,1504] au seuil 0,10** et 0,0682 [0,0576 ; 0,0799] au seuil 0,05 sous le plan IV ; 0,1087 [0,1002 ; 0,1176] et 0,1121 [0,1022 ; 0,1226] sous I et II ;
   - au critère fixé pour l'exécution officielle (D-19 : écart libéral matériel sur une ligne à verdict → arrêt et question au mainteneur), T6 classe Mann-Kendall en « distorsion matérielle, côté libéral » sous I et III aux deux seuils et sous IV à 0,05. Ce critère n'a pas joué : la mesure d'ordre avait été déclarée « sans suite » avant son exécution (D-26), avec deux « cas d'information » seulement : Durbin-Watson ou les suites en distorsion matérielle ou en écart non tranché du côté libéral, classes définies par la bande [taille/2 ; 3 taille/2] ; Mann-Kendall loin de l'ampleur annoncée (environ 0,10 pour 0,061). Durbin-Watson à 0,135 pour un seuil de 0,10 reste un « écart mineur » dans cette bande, alors que Mann-Kendall à 0,10 pour un seuil de 0,10 y est « matériel » : pour une ligne à verdict, la bande ne répond pas à la question « le taux de fausse alerte dépasse-t-il α ? » ;
   - les trois faits (J1 touché, Mann-Kendall à 0,060 au seuil 0,05, Durbin-Watson à 0,135) ont été portés « à la connaissance du mainteneur » dans le corps de la PR #682, après un constat d'`audit` (revue finale, m3), sans question. Je n'ai trouvé aucun accusé de réception (PR #682, feuille de route § 3 et § 4, `docs/handoff.md` selon l'inventaire) **[V]** pour l'absence dans les pièces lues.

3. *Un fait qui n'a été présenté ni à CV-18 ni à Q-2 : la p de Monte-Carlo conditionnelle au régime corrige l'écart sur J2.* Le relevé versionné de #229 (`docs/tableaux/20261018-issue229-p-conditionnelle-regime.md`, T1 bis, l. 1360-1438), sous le modèle ajusté à J2, au bord δ̂* = 1 (722 réplications), donne **[V]** (comptes recalculés depuis le brut versionné, mesure M4) :

   | Ligne, seuil 0,10 | V1 (p marginale, celle du moteur au bord) | V3b (p conditionnelle au régime) | McNemar V3b contre V1 | Référence (taille lissée) |
   |---|---|---|---|---|
   | Mann-Kendall | 0,0305 [0,0192 ; 0,0458] | **0,0803 [0,0616 ; 0,1026]** | 36 / 0, p = 5,5e-10 | 0,0711 |
   | Spearman ratio / temps | 0,0609 [0,0446 ; 0,0810] | 0,1011 [0,0801 ; 0,1254] | 29 / 0, p = 6,3e-08 | 0,0904 |
   | Durbin-Watson | 0,1219 | 0,1150 | 6 / 11 | 0,10 |
   | Breusch-Pagan studentisé | 0,1205 | **0,0554** [0,0399 ; 0,0747] | 0 / 47 | 0,10 |
   | Grubbs | 0,0970 | 0,0748 | 0 / 16 | 0,10 |

   Au seuil 0,05, Mann-Kendall passe de 0,0055 à 0,0429 (référence 0,0336). La phrase « la p Monte-Carlo ne le corrige pas » est donc vraie de la p marginale que le moteur calcule au bord (variante V3h), et fausse d'une p conditionnelle au régime, que le moteur sait déjà calculer à δ̂ intérieur. Aucun rapport de B4 ne cite V3a ni V3b (recherche dans le dossier : aucune occurrence) ; le document cite, pour Mann-Kendall, le niveau de V3h (0,0635, l. 12083) et écrit que la p de Monte-Carlo « marginale à δ̂ au bord (variante V3h) […] ne corrige pas cet effet » (l. 8607-8608), sans le taux de V3b au bord 1.

4. *Pourquoi ce n'est pas une solution toute faite.* Le même tableau montre que la p conditionnelle au bord dégrade d'autres lignes : Breusch-Pagan studentisé, seul test de H2, tombe à 0,055 sur J2 (il s'améliore sur J1, de 0,128 à 0,110, l. 984-986). C'est le motif pour lequel l'ADR 0014 a écarté V3b aux bords (« V3b y devient conservatrice (0,071 à 0,083) et y perd de la puissance : 52 baisses significatives », `.tex` l. 20975-20978 et 21036-21038). Une variante par ligne (p conditionnelle au bord 1 pour les seules statistiques de rangs dans le temps) n'a jamais été évaluée, et l'ADR 0014, point 2, dit que « tout écart à cette composition rouvre la décision ». Le relevé de #229 écrit lui-même : « Aucune référence ne fonde V3 à T = 8 ». Dans un ordre défavorable (côté libéral), V3b n'est mesurée par rien **[NV]**. Indice indirect (M3) : sachant π̂ constant, la queue de S ne bouge pas, à la précision de 950 jeux, quand γ varie de ±0,5 (ordre défavorable : P(\|S\| ≥ 16) = 0,108 et 0,091 ; P(\|S\| ≥ 18) = 0,054 et 0,054), ce qui rend plausible qu'une p conditionnelle estimée au γ ajusté soit calibrée dans les deux sens **[H]**.

5. *Ce que cela pèse à T = 8.* À δ̂ = 1, Mann-Kendall est la seule ligne à verdict contre une tendance du ratio (Spearman / temps est un diagnostic, Cox-Stuart est inopérant). Sur des volumes disposés comme ceux de J2, son taux de rejet sous le modèle tombe à 0,017-0,020 pour une taille de 0,061 (relevé officiel ; 0,0117 [0,0047 ; 0,0240] dans ma réplication M2), et sa puissance contre une tendance de 2 écarts-types à 3 rejets sur 95 dans ce régime, soit 0,032 [0,007 ; 0,090], contre 0,292 tous régimes réunis (`.tex` l. 10760-10762) : dans cette configuration, un OK de Mann-Kendall ne prouve presque rien. Dans un ordre défavorable, son taux de fausse alerte est au seuil nominal à 0,10 et au-dessus à 0,05. La règle R1 ne s'applique pas (elle ne bascule que sur une impossibilité certaine).

**Ce que cela change.** Aucun σ_USP, aucun résultat de la version. Pour qui exploite la version : à δ̂ = 1 et volumes non constants, le verdict de Mann-Kendall (et, dans une moindre mesure, celui de Durbin-Watson) n'a pas le niveau qu'annonce la nature `exacte`, dans un sens que fixe l'ordre des volumes, connu de l'utilisateur ; le dossier le dit, mais ne dit pas qu'une correction mesurée existe et n'est pas retenue. Pour la décision : le mainteneur a tranché sur une information incomplète (points 2 et 3). S'il retenait une p conditionnelle au bord, la p retenue de Mann-Kendall changerait dans les quatre références à δ̂ = 1 (aujourd'hui 0,7195, exacte ; `p_mc` 0,758), avec régénération, visa, annotation des ADR 0001, 0003 et 0014 et question du numéro de version.

**Solutions**

1. **Maintenir, par une reconfirmation expresse, et compléter le document.** Le mainteneur reconfirme Q-2 au vu des points 2 et 3. Un rappel borné de `docwriter` ajoute : en `sec:t8` et en `fiche:mann-kendall`, les taux de T1 bis (V1 0,0305, V3b 0,0803) et le motif pour lequel la p conditionnelle n'est pas retenue au bord (effet contraire sur Breusch-Pagan, non mesurée dans un ordre libéral) ; en `fiche:durbin-watson`, le renvoi à son dépassement dans un ordre défavorable (m-2). Un commit `docs:`, aucun résultat changé.
2. **Solution 1, plus le texte du moteur.** La mention `MENTION_DELTA_BORNE_1` (« la loi exacte s'applique, sous le modele restreint delta = 1 retenu par l'outil ») reçoit une réserve courte sur le niveau sachant ce classement. Texte à spécifier par `actuary`, longueur vue par `app-review`, patch non numérique du champ `detail` des lignes à p exacte des quatre références, comme pour #660 ; aucun nombre changé.
3. **Mesurer avant de trancher au fond.** Un script hors CI mesure, au bord 1, la p exacte, la p marginale et la p conditionnelle au régime pour Mann-Kendall, Durbin-Watson, les suites, Spearman / volume et Breusch-Pagan, dans l'ordre réel et dans l'ordre défavorable des plans I à IV, niveau et puissance contre une tendance de 2 écarts-types (2 000 jeux par plan, B = 999 ; coût de l'ordre de celui de #229, plusieurs heures sur quatre processus, non mesuré). Critère fixé d'avance par rapport au seuil nominal et à la taille. `tests/p_conditionnelle_regime_t8.R`, redevenu exécutable (#662), calcule déjà V1, V3a et V3b par régime dans l'ordre réel de J1, J2 et J3 ; son extension à des volumes permutés et aux p exactes est à instruire par `coder` **[NV]**. À rattacher à #676 ou à une issue propre, sur accord du mainteneur ; la question de la p retenue revient ensuite. Aucun résultat changé d'ici là.
4. **Changer dès maintenant la p retenue** (p conditionnelle au régime au bord 1 pour les lignes de rangs dans le temps). Non recommandé : aucune mesure dans un ordre libéral, effet contraire connu sur H2 si la règle n'est pas bornée à ces lignes, résultats et verdicts changés sans la preuve que l'outil exige ailleurs.

**Avis du relecteur.** Solution 1 dans cette revue ; solution 3 programmée avec #676, parce que c'est la seule qui dira si l'écart se corrige proprement à T = 8. La solution 2 se justifie si le mainteneur veut que l'application, et non le seul document, porte la réserve (c'est le raisonnement qu'il a suivi pour CV-14). Je ne recommande pas la solution 4. Sur le fond, la décision Q-2 me paraît rester la bonne pour la version 4.0.0 : le taux de fausse alerte de Mann-Kendall au seuil par défaut ne dépasse pas le seuil nominal dans les ordres essayés, et l'outil accepte déjà, en le documentant, 0,128 au seuil 0,10 pour Breusch-Pagan au bord 1 (l. 8623-8633). Ce qui manque est la reconfirmation en connaissance de cause, et la phrase du dossier.

## 3. Défauts mineurs

- **m-1** — `docs/adr/0001-restitution-tests-degeneres-inoperants.md:150` : « un autre titre, déjà en vigueur : un seul test est désigné par base contre une même alternative » est écrit comme une règle générale. La batterie garde six tests de normalité sur z_t dans la famille D. (dont Shapiro-Wilk et Shapiro-Francia, de statistiques voisines) et les suites à côté de Durbin-Watson. Le document, lui, borne le motif à l'autocorrélation d'ordre 1 et à H2 (`.tex` l. 8199-8207, 13841). À borner de même dans l'ADR ; aucun résultat en jeu.
- **m-2** — `docs/latex/doc_tests_usp.tex:13599-13603` (`fiche:durbin-watson`) : la fiche de la ligne qui « fait foi » pour H4 ne donne que le taux dans l'ordre réel des volumes ; le dépassement du seuil nominal dans un ordre défavorable (0,1349 [0,1204 ; 0,1504]) n'est qu'en `sec:base-residus` (l. 10748-10752), alors que la fiche de Mann-Kendall cite le sien (l. 12083). La fiche était à 85 caractères de son plafond de 10 500 au 25/12/2026 (`actuary-7-visa-final.md`), compte non refait depuis B5 : une condensation sera nécessaire.
- **m-3** — `docs/revue-de-version.md:238` (D-190) : auteur « inconnu (`coder` probable) » ; la décision est dans `actuary-1-specification.md`, partie B.2 (« Garder le code, adapter les commentaires »).
- **m-4** — `docs/latex/doc_tests_usp.tex:8752-8754` (`sec:t8`) : « celle de D., M2, C., G. et M4 n'est pas mesurée » met sur le même plan deux familles dont la puissance n'est pas mesurée contre leur écart (D., M2) et trois qui n'ont pas de ligne de famille (C., G., M4), ce que la tête de `sec:lecture-conjointe` distingue (l. 20250-20252).

## 4. Questions pour un autre relecteur

- **`audit` (étape 7)** — `tests/calibration_regime_ordre_volumes_t8.R:364-382`, contrôle (0) : la mesure d'ordre ne se rejoue que si le fichier `--brut` régénéré (hors dépôt, 16 minutes) a le md5 cité au relevé (`6422de17…`). Ce fichier porte δ̂ par jeu ; le dépôt documente par ailleurs une dérive d'optimiseur entre plateformes. La régénération donne-t-elle le même md5 hors du conteneur d'origine (CI, poste) ? Sinon la mesure n'est rejouable que là où elle a été produite. **[NV]**
- **`architect`** — (a) Régime des informations « portées à la connaissance du mainteneur, sans question » : D-12 (formule de CV-14 complétée) et D-27 (trois faits postérieurs à Q-2) n'ont pas d'accusé de réception trouvé ; relèvent-elles du rang (c) du visa (reconfirmation avant la fusion) ? (b) Si la solution 3 d'AB-1 est retenue : rattachement à #676 ou issue propre, et lecture du point 2 de l'ADR 0014 (« tout écart à cette composition rouvre la décision »).
- **`app-review`** — si la solution 2 d'AB-1 est retenue : longueur et affichage de la mention de régime complétée (plafond de 400 caractères, hors compte des deux phrases).
- **`actuary`, lot AR (B5)** — la puissance du test de McNemar citée l. 20333-20336 (D-70, sans script versionné) se recalcule : 0,779 pour 0,10 contre 0,18 sur 300 paires indépendantes (M2), conforme à « environ huit fois sur dix ». La bande de Bradley (1978), employée par les classes de #661, est au registre des textes non relus (`docs/references/inventaire-non-relu.md:64`, seuils de seconde main) : à couvrir par la phrase de tête de la bibliographie (D-63).

## 5. Retour

- **Statut** : `complet`. Chaque décision du lot a un verdict justifié ; le constat AB-1 repose sur des passages cités et sur quatre mesures exécutées.
- **Résultat** : 30 décisions confirmées, 4 renvoyées à AB-1 (décision à reconfirmer, importance haute) ; 4 défauts mineurs. Avis sur les méthodes relues :
  - *Bartels en diagnostic par décision* : pertinent. Loi de permutation exacte à π̂ constant (T ≤ 9, sans ex æquo), aucune loi asymptotique employée ; pas de gain de puissance établi sur Durbin-Watson à T = 8 (300 réplications par cellule) ; sa sortie de E. et de la ligne globale ramène celles-ci à la composition dont le niveau a été mesuré (#297).
  - *Lignes de lecture conjointe* : textes fidèles aux mesures ; p plug-in, niveau établi par simulation sous quatre plans seulement, puissance le plus souvent faible ou non mesurée : un OK n'y vaut pas preuve, et les textes le disent.
  - *P exactes sachant π̂ constant* : exactes sous π_t constant, non conditionnellement au régime estimé ; à T = 8, l'écart est matériel pour Mann-Kendall et dépend de l'ordre des volumes (constat de simulation sous quatre plans, retrouvé sous d'autres graines) ; à compléter, AB-1.
- **Preuves**
  - *Vérifié* : passages du `.tex`, des ADR, des relevés et des rapports cités avec leurs lignes ; M1 (références et T = 6, 7) ; M2 (réplication indépendante du plan III ; puissance du McNemar) ; M3 (stabilité en γ de la loi de S sachant le régime) ; M4 (taux de #229 au bord 1 recalculés depuis le brut) ; argument de D-28 refait.
  - *Hypothèses* : une p conditionnelle au régime, au bord 1, serait calibrée aussi dans un ordre défavorable (indice M3, non une mesure) ; elle rendrait à Mann-Kendall sa puissance contre une tendance sur J2.
  - *Non vérifié* : identité des p de famille du moteur courant avec l'état de #297 (attendue de #677) ; reproductibilité du md5 du fichier brut de #661 hors de sa plateforme ; cellules de puissance des familles autres que E. et la ligne globale ; rendu à l'écran.
- **Informations manquantes** : aucune source introuvable. Mesure impossible dans le budget (deux minutes) : taux de la p conditionnelle au régime dans un ordre défavorable (bootstrap imbriqué) ; protocole en AB-1, solution 3.
- **Décisions non résolues** (mainteneur) : reconfirmation de Q-2 (AB-1) et choix entre ses solutions ; accusé de réception de D-12.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : validité à T = 8 qu'aucun résultat exact ne tranche (niveau d'une p exacte sachant π̂ constant, pour un ordre donné des volumes) ; changement de résultat possible si la solution 4, ou la suite de la solution 3, est retenue ; écart avec l'avis d'`actuary` du 25/12/2026 sur un point de fait (« la p Monte-Carlo ne le corrige pas » : vrai de V3h, non d'une p conditionnelle au bord). Aucun désaccord avec `audit`.
- **Constats hors périmètre** (ADR 0018) : m-1, critère « aucun » (formulation d'un ADR ; la coexistence de plusieurs tests de normalité dans D. est antérieure à B1-B6 et hors de cette revue ciblée). Aucun autre.
- **Prochaine action recommandée** : soumettre AB-1 au mainteneur par sa propre question (solutions 1 à 4) ; s'il retient la solution 1 ou 2, `actuary` spécifie les phrases, puis rappel borné de `docwriter` ; s'il retient la solution 3, `actuary` écrit le protocole et son critère avant toute exécution.
