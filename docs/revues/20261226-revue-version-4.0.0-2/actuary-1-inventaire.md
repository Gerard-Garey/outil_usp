*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 2, le 26/12/2026.*

# Inventaire des décisions structurantes : B4, B5, documentation de fond, `CONTEXT.md`

Dépôt lu à `ff0e3d5` (code et `.tex` identiques à `568f802`) ; diff `c24c922..568f802`. Recensement sans jugement. Les décisions prises en séance de la revue précédente (CV-1 à CV-38, plan) ne sont pas reprises ; la mention « exécute CV-n » dit seulement de laquelle une ligne découle. « D-n » renvoie à l'inventaire de la revue précédente, quand la décision le modifie ou le remplace.

## 1. Ce qui a été lu

**En entier**
- Brief commun ; `docs/revue-de-version.md` ; `docs/agents/revue-de-version.md`.
- PR #682 et #683, corps et commentaires (deux handoffs de #682 compris) ; issues #659 à #668.
- Diff des ADR 0001, 0003, 0011 et 0014 ; diff de `CONTEXT.md` (en vue par mots).
- Dossier `docs/revues/20261224-b4-bartels-lecture-conjointe/` : README, `actuary-1` à `actuary-7`, `audit-660` et `audit-661` (tous), `audit-662-relecture`, `audit-659-leger`, `audit-revue-finale`, `coder-661-ordre-volumes`, `docwriter-659-minimal`, `app-review-660-legere`.
- Dossier `docs/revues/20261225-b5-document-et-mesures/` : README, `actuary-1`, `actuary-3`, `actuary-4` (lecture), `actuary-5` (visa), `actuary-6` (avis), `audit-665`, `audit-667` (deux), `audit-relecture-corrections`, `docwriter-fin-de-branche`.
- `docs/tableaux/20261225-issue667-niveau-bandes-regime.md`, sauf une partie de T5 et T6.
- Messages des 21 commits de fond de B4 et B5 ; liste de tous les commits des deux branches.
- `docs/handoff.md` (lu pour chercher un accusé de réception du mainteneur).

**Réserve sur cette liste** : les rapports d'`audit`, de `coder`, de `docwriter` et d'`app-review`, ainsi qu'`actuary-6` et `actuary-7` de B4, ont été affichés avec les lignes de plus de 700 à 900 caractères coupées.

**En partie**
- `docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md` : rubrique 3, séance et décisions sur le plan, tableau des constats jusqu'à CV-25 (fins de ligne coupées) ; lignes D-n et m-n repérées par Grep. Fiches CV-n non lues.
- `docs/feuille-de-route.md` : lignes ajoutées qui citent B4, B5, #659 à #668 ou E-24/12 et E-25/12, et paragraphes « B4 au 25/12/2026 » et « B5 au 25/12/2026 ».
- Diff de `docs/latex/doc_tests_usp.tex` : lignes ajoutées de B1 à B3, B4, B5 et B6, lignes longues coupées ; les lignes retirées n'ont pas été relues.
- Diff de `docs/suivi-documentation/` : toutes les entrées parcourues, les longues coupées.
- `actuary-2-specification-document.md` (B5) : § 0 à § 7 et la fin du § 8 ; les 70 textes de #668 ont été lus dans le `.tex`, non dans ce fichier.
- `regulatory-1`, `regulatory-2` et `audit-revue-finale` de B5, `audit-662-leger` et `docwriter-fin-de-branche` de B4 : presque en entier, lignes longues coupées.
- `docs/references/inventaire-non-relu.md` : environ la moitié du diff.
- Tableaux #661 (deux), #669 et #670 : contexte, synthèse et lecture ; #659 : `premium` seul.

**Non lu**
- `actuary-2`, `-4`, `-5`, `-6`, `-7-editions.json` (B5) : ancien et nouveau textes, dont le résultat est dans le `.tex`.
- Fichiers `.tsv` (comptes et valeurs brutes) ; tableaux #659 des quatre autres cas (nombre de lignes seul vérifié).
- `essais/proto.py` et `essais/reg4000.txt` (B4) ; `essais/regime.R` lu au début.
- PDF. Rapports de B1, B2, B3 et B6 : lot de `regulatory`.
- Code des scripts et du moteur : lot de `coder-approfondi` (seuls quelques emplacements ont été repérés par Grep).

## 2. Décisions

Abréviations : FdR = `docs/feuille-de-route.md`, § 4 ; doss. B4 et doss. B5 = les deux dossiers de revue ci-dessus ; tex = `docs/latex/doc_tests_usp.tex` à `568f802`.

### 2.1 #659, test de Bartels (exécute CV-17)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-1 | L'ordre de régénération des cinq références lognormales, puis le visa du tableau (cinq verdicts OK → INFO, p de famille E. et p globale), sont donnés. | mainteneur | 24/12/2026 ; `c1b0470` ; exécution 51664364412 | FdR, E-24/12 (B4, séance) ; PR #682 ; `docs/tableaux/20261224-issue659-*.md` | fond (`actuary`) | verdict d'une ligne ; E. 0,350 → 0,316 et 0,460 → 0,423 ; p globale 0,136 → 0,131 et 0,653 → 0,650 ; σ_USP inchangé ; défait D-61, D-62 et D-65 |
| A-2 | La ligne garde p exacte, p Monte-Carlo, erreur et `p_min`, et perd verdict, sens, p retenue et nature, sur le modèle de « Spearman ratio / temps ». | `actuary-approfondi` | 24/12 ; `c1b0470` | ADR 0001, annotation du 25/12 ; doss. B4, `actuary-1`, A.1 | fond (`actuary`) ; code | forme de restitution d'un diagnostic par décision |
| A-3 | L'entrée `Bartels` reste dans `USP_CATALOGUE_MC` (32 entrées, 14 statistiques à `extremes`) ; la retirer est écarté. | `actuary-approfondi` | 24/12 ; `c1b0470`, `75288a6` | ADR 0003, annotation du 25/12, points 1 et 2 ; `actuary-1`, A.4 | architecture ; fond (`actuary`) | contrat du catalogue ; p Monte-Carlo de la ligne à π̂_t variable |
| A-4 | Le classement par l'atteignabilité (ADR 0001) n'est pas rouvert : la ligne devient diagnostic parce qu'un seul test est désigné par base contre une même alternative, non à cause de sa puissance. | `actuary-approfondi`, écrit par `architect` | 25/12 ; `75288a6` | ADR 0001, annotation du 25/12 ; tex, `sec:nature` et `fiche:bartels` l. 13840 | fond (`actuary`) | critère qui sépare test et diagnostic, pour toute ligne future |
| A-5 | La règle R1 ne lit plus le plancher Monte-Carlo de Bartels : `p_min_mc` vaut `NA` sur la ligne et reste dans `bootstrap$p_min_mc`. | `actuary-approfondi` | 24/12 ; `c1b0470` | ADR 0003, point 4 ; `CONTEXT.md` (entrée de R1) | fond (`actuary`) ; code | portée de R1 |
| A-6 | À T = 5, 6 et 7 avec δ̂ = 1, la ligne de p de la famille E. disparaît (un seul membre), et cet effet hors références est accepté. | `actuary-approfondi` ; dit au mainteneur dans la PR | 24/12 ; `c1b0470`, `8abad60` | PR #682 ; message de `c1b0470` ; tex, `fiche:p-famille` | fond (`actuary`) | nombre de lignes rendues aux petits T |
| A-7 | `tests/puissance_t8.R` revient à son contenu d'avant les compléments de #48, au lieu d'être figé par un arrêt nommé ; les mesures de #48 ne se rejouent plus qu'à `89177c7`. | `actuary-approfondi` | 25/12 ; `59e1f3e` | `actuary-1`, B.2 ; message de `59e1f3e` ; en-tête du script | fond (`actuary`) ; code | rejouabilité de la puissance de #379 et de #48 |
| A-8 | Le tableau de #379 redevient la source citée pour la puissance de E. et de la p globale ; les taux « avec Bartels » de #48 quittent le document. | `actuary-approfondi` | 24-25/12 ; `ab0a6d2`, `ced4587` | `actuary-1`, B.1 ; `docs/suivi-documentation/III-M.md` | fond (`actuary`) | chiffres de puissance du dossier |
| A-9 | Le document dit que l'égalité des p-values de la composition courante avec celles de l'état mesuré par #297 n'a pas été contrôlée. | `docwriter`, accepté par `actuary` | 25/12 ; `ced4587` | tex, `sec:lecture-conjointe` ; `docwriter-fin-de-branche` (B4) | fond (`actuary`) | portée du niveau publié des p de famille et globale (touche D-56) |
| A-10 | Les mesures de puissance de Bartels restent au document, en rubrique 6, à l'état du moteur où la ligne était un test. | `actuary-approfondi` | 25/12 ; `ab0a6d2` | `actuary-1`, E.1 ; tex, `fiche:bartels` | fond (`actuary`) | mesures conservées bien que la version courante du script ne les produise plus |
| A-11 | Le visa de #659 vaut avec le numéro 4.1.0 gardé, malgré un verdict changé, sous la condition déjà prévue (B6, gel). | mainteneur | 24/12 | FdR, E-24/12 (B4, séance) (3) ; doss. B4, README | organisation | règle de numérotation de la version |

### 2.2 #660, textes de lecture conjointe (exécute CV-14)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-12 | La formule de CV-14 est complétée : « puissance le plus souvent faible **ou non mesurée** », parce que D. et M2 ne sont mesurées contre aucun des écarts qu'elles visent. | `actuary-approfondi` ; signalé au mainteneur | 25/12 ; `c5f3d1d` | FdR, ligne CV-14 et § 3 « B4 au 25/12/2026 » ; PR #682 ; `actuary-3` | fond (`actuary`) | texte imprimé dans les sept références et tout résultat |
| A-13 | « études préalables sur 8 années » remplace « simulations sur 8 années », et « sans désigner d'hypothèse en défaut » remplace « l'hypothèse », sur deux remarques d'`app-review`. | `actuary-approfondi` | 25/12 ; `c5f3d1d` | `actuary-3`, seconde partie ; `R/engine.R:5975` et `:5990` | fond (`actuary`) ; interface | lecture d'une p faible (touche D-25) |
| A-14 | « Le plus souvent faible » résume 44 cellules sur 50 faibles ou non distinguées du niveau, au seuil 0,10, constat repris tel quel pour `reserve2` et le trapèze, ce dernier sans mesure propre. | `actuary-approfondi` | 24-25/12 | `actuary-1`, C.1 et C.2 ; `actuary-3` ; tex, `sec:lecture-conjointe` | fond (`actuary`) | portée d'une phrase imprimée à tout T et pour toute géométrie |
| A-15 | Le document écrit « faible, ou non distinguée du niveau, dans la plupart des cellules mesurées », le texte du moteur restant plus court. | `docwriter`, accepté par `actuary` | 25/12 ; `ced4587` | `actuary-5`, B ; `docwriter-fin-de-branche` (B4), § 7 | fond (`actuary`) | écart de formulation assumé entre moteur et document |
| A-16 | Les sept références reçoivent un patch non numérique du seul champ `detail`, sans régénération. | plan ; `coder`, `actuary-approfondi` | 25/12 ; `c5f3d1d` | `actuary-1`, C.3 ; PR #682 | code ; organisation | provenance des références |

### 2.3 #661, calibration par régime des p exactes (exécute CV-18)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-17 | Protocole : quatre plans conformes au modèle (volumes de J1 à δ = 1 ; volumes de J2 à δ = 0,664, 1 et 0), T = 8, 20 000 jeux par plan, graines 41000000 + rang, aucun B. | `actuary-approfondi` | 24/12 ; `bc0e4dd` | `actuary-1`, D.1 ; en-tête de `tests/calibration_regime_p_exactes_t8.R` ; tex l. 10653 | fond (`actuary`) | domaine où le niveau sachant π̂ constant est connu |
| A-18 | Classes de lecture : compatible, écart mineur (estimation entre la moitié et 1,5 fois la taille), non tranché, distorsion matérielle ; la référence est la taille exacte, non le seuil nominal. | `actuary-approfondi`, reprises de `sec:calibration-mc` | 24/12 ; `bc0e4dd` | `actuary-1`, D.2 ; en-tête du script | fond (`actuary`) | seuil de ce qui compte comme écart ; Durbin-Watson à 0,1349 y est « mineur » |
| A-19 | Suites fixées avant l'exécution : un écart libéral, matériel ou non tranché, sur une ligne à verdict arrête (code 2) ; un écart conservateur, ou libéral sur un diagnostic, se documente ; aucun changement de graine, de R, de seuil ou de bande ne lève un arrêt. | `actuary-approfondi`, sur question d'`audit` | 25/12 ; `bc0e4dd` | `actuary-2` (E1) ; en-tête du script | fond (`actuary`) | conditions où le mainteneur aurait été interrogé |
| A-20 | Les contrôles de simulation restent à 99,9 % ; un échec isolé ouvre droit à une seule confirmation, à 80 000 jeux neufs. | `actuary-approfondi` | 25/12 ; `bc0e4dd` | `actuary-2` (E2) ; en-tête du script | fond (`actuary`) ; code | règle de rejet d'une exécution officielle (non employée) |
| A-21 | L'exécution officielle garde les graines de l'aperçu de 4 000 jeux, lu avant que le critère soit complet ; cela est déclaré, et non évité par d'autres graines. | `actuary-approfondi` | 25/12 ; `bc0e4dd`, `822cbe2` | `actuary-2` ; en-tête ; tex, `sec:base-residus`, « Statut » ; FdR § 3 | fond (`actuary`) | valeur de confirmation de la mesure |
| A-22 | « La p reste valide comme borne » est retiré : deux seuils et quatre plans ne prouvent pas une borne ; il est interdit de le récrire. | `actuary-approfondi` | 25/12 | `actuary-2`, § 1 ; FdR § 3 ; handoff 8063225267 | fond (`actuary`) | ce que le dossier peut dire d'une p exacte sachant π̂ constant |
| A-23 | **Q-2** : l'écart de niveau de Mann-Kendall sachant π̂ constant (0,017 à 0,020 pour une taille de 0,061 avec les volumes de J2) est documenté, moteur inchangé ; l'option (c) de CV-18, qui changerait la p retenue, n'est pas retenue. | mainteneur, sur reco. d'`actuary` | 25/12 | FdR, E-25/12 (B4, séance) (1) ; PR #682 | fond (`actuary`) | p retenue et verdict de Mann-Kendall à δ̂ = 1 |
| A-24 | Le motif donné pour Q-2 est corrigé avant la question : non pas « le niveau n'est pas dépassé », mais « l'écart se compense en moyenne sur les ordres et reste voisin du seuil nominal ». | `actuary-approfondi` | 25/12 | `actuary-4`, § 5 | fond (`actuary`) | fondement de A-23 |
| A-25 | La mesure de l'effet de l'ordre chronologique des volumes est versionnée dans B4, par extension du périmètre de #661. | mainteneur | 25/12 ; `8f4b6db`, `003a804` | FdR, E-25/12 (B4, séance) (2) | organisation ; fond (`actuary`) | un second script de mesure à maintenir |
| A-26 | Cette mesure est exploratoire et sans suite : elle couvre Mann-Kendall, suites et Durbin-Watson seuls, sur les 40 320 ordres, l'ordre défavorable étant choisi sur la moitié paire des jeux et lu sur la moitié impaire. | `actuary-approfondi` | 25/12 ; `8f4b6db` | `actuary-5`, A ; en-tête de `tests/calibration_regime_ordre_volumes_t8.R` | fond (`actuary`) | lignes couvertes ; Spearman / temps, Bartels, Cox-Stuart hors mesure |
| A-27 | Deux cas seulement imposaient d'informer le mainteneur ; aucun n'étant rencontré, trois faits lui sont signalés par la PR sans question : effet aussi sur J1, Mann-Kendall à 0,060 au seuil 0,05, Durbin-Watson à 0,135 au seuil 0,10 (plan IV). | `actuary-approfondi` | 25/12 | `actuary-5`, « Après l'exécution » ; `actuary-6` (e) ; PR #682 | fond (`actuary`) ; organisation | information du mainteneur après sa décision Q-2 |
| A-28 | Le document affirme comme résultat exact que le taux de rejet sachant π̂ constant d'une statistique de rangs dans le temps, moyenné sur les T! ordres, égale sa taille, propriété non établie pour Durbin-Watson. | `actuary-approfondi` (argument), `docwriter` (rédaction) | 25/12 ; `924a816`, `0b40317` | tex, `sec:base-residus`, « Origine » ; `actuary-4` | fond (`actuary`) | énoncé démontré par l'outil, sans référence |
| A-29 | L'ancien tableau de calibration par régime (scénarios A et B, 10 000 jeux, sans script) est retiré du document et recopié au suivi ; Shapiro-Wilk à loi nulle simulée n'y est pas remesurée. | `actuary-approfondi`, `docwriter` | 25/12 ; `924a816` | `docs/suivi-documentation/II.md` ; `actuary-1`, D.1 | fond (`actuary`) | chiffres remplacés, dont le régime π̂ variable |
| A-30 | Les tableaux du document ne disent plus « Distribution exacte à privilégier » mais « Loi exacte sous π_t constant ; niveau sachant π̂_t constant mesuré » (m-24). | `actuary-approfondi` | 25/12 ; `924a816` | tex, `tab:nature` ; `actuary-4`, § 4 | fond (`actuary`) | portée du mot « exacte » pour quatre tests à verdict |
| A-31 | Le document ne dit plus que l'effet de sélection motive la règle R7, dont le motif écrit reste la non-échangeabilité. | `docwriter`, accepté par `actuary` | 25/12 ; `924a816` | `actuary-5`, B ; suivi `II.md` | fond (`actuary`) | justification de R7 |

### 2.4 #662 et #663

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-32 | **Q-1 (a)** : les deux contrôles de `tests/grille_regime_t8.R` déjà en échec avant #48 sont corrigés dans #662, par extension de périmètre. | mainteneur, sur reco. d'`actuary` | 24/12 ; `257606a` | FdR, E-24/12 (B4, séance) (1) | organisation ; code | possibilité d'écrire une sortie avec ce script |
| A-33 | La liste fermée des statistiques non couvertes est une constante unique, `STATS_APRES_221 <- "Bartels"`, dans un fichier partagé, avec arrêt si la liste est périmée dans un sens ou dans l'autre. | `actuary-approfondi` (forme), `coder` | 25/12 ; `257606a` | `tests/outils_mesure_regime.R:20` ; `actuary-1`, D.3 ; tex l. 21101 | code ; fond (`actuary`) | conduite à tenir pour toute statistique ajoutée (remplace D-57) |
| A-34 | Le contrôle de la liste s'exécute avant tout calcul, sur tous les chemins, contre le relevé brut J1 de #221. | `audit` (constat majeur M1), `coder` | 25/12 ; `257606a` | `audit-662-leger` et `-relecture` ; message de `257606a` | code | une statistique inconnue arrête toujours le script |
| A-35 | Les contrôles réparés admettent deux exceptions nommées : statistiques retirées `LB1`, `BP2`, `LB1r`, et graine 20800000 écartée de `R/engine.R` et de `tests/unitaires/` seulement. | `actuary-approfondi`, `coder` | 25/12 ; `257606a` | `tests/grille_regime_t8.R:698` ; message du commit | code | portée du contrôle d'unicité des graines |
| A-36 | `tests/conservatisme_interieur_t8.R`, troisième script arrêté par Bartels, reçoit une phrase d'en-tête et n'est pas réparé ; il ne se rejoue qu'au commit `139031d`. | mainteneur ; rectifié par `coder` | 25/12 ; `97251be` | FdR, E-25/12 (B4, séance) (3) et § 3 ; tex, `sec:calibration-mc` | code ; fond (`actuary`) | rejouabilité de la mesure de conservatisme au régime intérieur |
| A-37 | Le document dit que ces scripts s'exécutent sans que cela prouve la reproduction des mesures publiées. | `docwriter` | 25/12 ; `4130598` | tex l. 21096 et suivantes | fond (`actuary`) | ce qui reste dû à #677 |
| A-38 | Le rappel final de la synthèse illustre la faiblesse de la puissance par quatre chiffres : 26 %, 13 et 34 %, 45 %, 13 à 40 %, dont la nature (calcul ou simulation) est dite. | `actuary-approfondi` (choix), `docwriter` (nature) | 24-25/12 ; `6cecc87` | tex l. 23577 ; `actuary-1`, E.2 | fond (`actuary`) | message de synthèse du dossier (exécute CV-13) ; l'un des chiffres porte sur la p de Royston, non retenue |

### 2.5 #664, volumes prédéterminés en réserve n° 1 (exécute CV-1)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-39 | L'hypothèse de l'outil en section C devient la **factorisation séquentielle** (sachant x_t et le passé, la loi de Y_t ne dépend que de x_t), et non plus l'indépendance conditionnelle à la série des volumes. | `actuary-approfondi` ; contrôle de `regulatory` | 25/12 ; `4614634`, `b1416d5` | tex l. 4207 ; `CONTEXT.md:8` et `:11` ; ADR 0014, annotation du 25/12, point 1 | fond (`actuary`, `regulatory`) | modèle statistique de la réserve n° 1 |
| A-40 | À δ < 1, x̄ (qui contient des volumes postérieurs) est tenu pour une constante. | `actuary-approfondi` | 25/12 ; `4614634` | tex, `sec:volumes-predetermines` ; `actuary-2`, § 2.2 | fond (`actuary`) | seconde hypothèse, nécessaire à la vraisemblance de C(6) |
| A-41 | L'indépendance n'est plus présentée comme une lecture de l'annexe XVII, dans aucune des deux méthodes : c'est une hypothèse de l'outil. | `actuary-approfondi`, `regulatory` | 25/12 ; `4614634`, `7a88b8c` | `CONTEXT.md:8` ; tex, `sec:notations`, `sec:h3`, `sec:h4` | fond (`regulatory`, `actuary`) | ce que le dossier prête au règlement |
| A-42 | Le niveau est déclaré **non établi** pour 18 des 54 lignes de la section C (dont six pouvant porter un verdict), 28 lignes n'étant pas touchées à δ = 1, 8 étant sans niveau. | `actuary-approfondi` | 25/12 ; `4614634` | tex l. 8638 ; `actuary-2`, § 2.3 ; PR #683 | fond (`actuary`) | lecture de tout résultat de réserve n° 1 |
| A-43 | La réserve est étendue à **toutes** les lignes et à l'intervalle bootstrap de σ_USP quand δ < 1, ce que CV-1 ne disait pas. | `actuary-approfondi` | 25/12 ; `4614634` | tex, `sec:t8`, (c) ; ADR 0014, point 1 ; `actuary-2`, § 7 | fond (`actuary`) | portée des p Monte-Carlo et de l'intervalle en section C |
| A-44 | Les natures « exacte » et « exacte par permutation » restent inscrites par le moteur en réserve n° 1, le document les disant non fondées. | `actuary-approfondi`, dans le cadre de CV-1 (moteur inchangé avant la mesure) | 25/12 ; `4614634`, `fe523c5` | tex, `sec:t8`, (a) ; `CONTEXT.md:11` | fond (`actuary`) ; code | écart déclaré entre le champ `nature_p` et le document |
| A-45 | Aucun taux simulé hors moteur (0,12 et 0,21 de la revue précédente) n'est cité ; ni le sens ni l'ampleur de l'écart ne sont dits. | `actuary-approfondi` (critère de #664) | 25/12 | `actuary-2`, § 2.4 ; `CONTEXT.md:11`, *Avoid* | fond (`actuary`) | information laissée hors du document |
| A-46 | #676 devrait comprendre un plan à δ < 1 et une ligne témoin non touchée à δ = 1. | `actuary-approfondi`, consigné par `architect` | 25/12 | FdR, § 3 (ligne #676 et « B5 au 25/12/2026 ») ; PR #683 | fond (`actuary`) | protocole de la mesure à venir |
| A-47 | En primes, un lien économique entre y_t et x_{t+1} est dit possible et non examiné. | `actuary-approfondi` | 25/12 ; `4614634` | tex, `sec:volumes-predetermines`, fin | fond (`actuary`) | limite déclarée des sections B |
| A-48 | À π_t variable en réserve n° 1, les résidus et les ratios bruts ne sont plus dits tester la même hypothèse d'indépendance. | `regulatory` (F2), amendé par `actuary-approfondi` | 25/12 ; `7a88b8c` | tex, `sec:base-residus`, ligne H4 ; `actuary-6`, § 2 | fond (`actuary`) | équivalence des deux bases de résidus |
| A-49 | Le libellé de famille « E. H4 - independance… (annexe XVII C(2)(e)(iv)) » du moteur n'est pas changé, parce qu'il est enregistré dans les références. | `regulatory` | 25/12 | doss. B5, `regulatory-1`, § 4.4 | fond (`regulatory`) ; code | intitulé qui accole l'hypothèse de l'outil à la citation |

### 2.6 #665, trapèze à dernière colonne dégénérée (exécute CV-7)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-50 | La propriété est présentée comme une propriété exacte du calcul, démontrée par lecture du code, qui fait dépendre le niveau du trapèze dégénéré de celui de la géométrie plus courte. | `actuary-approfondi` | 25/12 ; `bcfb43e` | ADR 0005, annotation du 25/12 ; tex l. 6973 ; `CONTEXT.md` (colonne dégénérée) | fond (`actuary`) | niveau annoncé des 8 × 6 et 8 × 7 dégénérés (remplace D-2) |
| A-51 | Pour la famille α, la borne relative de 10⁻⁹ est retirée au profit d'un terme absolu de l'ordre de 10⁻¹² et d'une condition sur les p-values (réplications proches de l'observée, ou entre elles pour les p de famille et globale). | `actuary-approfondi`, sur constats d'`audit` et de `/code-review` | 25/12 ; `9e9f526`, `73d9a5a` | ADR 0005 ; tex, `sec:boot-mw` et `mw:m1d` ; `actuary-6`, § 1 | fond (`actuary`) | exactitude de l'énoncé (touche D-13) |
| A-52 | Le 8 × 5 est excepté pour son niveau, non pour l'égalité, le 8 × 4 étant refusé en entrée et jamais mesuré. | `actuary-approfondi` | 25/12 ; `bcfb43e` | ADR 0005 ; tex, `sec:boot-mw`, (iii) | fond (`actuary`) | géométrie dont le niveau reste inconnu |
| A-53 | Le test unitaire compare des bootstraps à tirages alignés, par substitution d'une fonction du moteur, à B = 99, avec cinq cas négatifs et deux tolérances sur Alpha (1e-11 et 1e-8). | `actuary-approfondi`, `coder` | 25/12 ; `221e31d` | `tests/unitaires/test_merz_wuthrich_trapeze.R` ; `actuary-1` (B5), § 1.3 | code | garde de trois règles du moteur (ensemble figé, vivier, estimateur direct) |

### 2.7 #666 et #667, Grubbs et enveloppes (exécutent CV-15 et CV-16)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-54 | La graine des références reste exclue de la lecture de Grubbs pour effet de sélection, et le document ajoute que l'y joindre ne change pas la conclusion (cinq graines : 0,0999, intervalle à 99 % [0,0964 ; 0,1034]). | `actuary-approfondi` | 25/12 ; `b356d81` | tex l. 8436 ; `actuary-2`, § 3 | fond (`actuary`) | lecture d'un verdict fragile (touche D-20, D-21) |
| A-55 | Règle de lecture en quatre points : la bande se choisit par le régime de δ̂, jamais par la position de la courbe ; une sortie de la seule bande inconditionnelle n'est pas un écart ; si la bande conditionnelle manque, l'autre ne la remplace pas. | `actuary-approfondi`, dans le cadre de CV-16 | 25/12 ; `dfb01f2`, `b1416d5` | tex l. 15811 ; ADR 0014, annotation du 25/12, point 2 ; `CONTEXT.md` | fond (`actuary`) | lecture des deux graphiques à δ̂ intérieur |
| A-56 | Le point (i) dit « 10 % au plus » par construction du rang, au lieu de « environ un cas sur dix ». | `actuary-approfondi` | 25/12 ; `dfb01f2` | `actuary-4`, § 1.3 ; tex l. 15811 | fond (`actuary`) | ce que signifie une sortie de bande |
| A-57 | Le niveau est mesuré dans le monde du bootstrap seulement ; la mesure sous un vrai modèle, estimée à près d'une heure, n'est pas demandée. | `actuary-approfondi` | 25/12 | `actuary-1` (B5), § 2.3 ; ADR 0014, point 4 | fond (`actuary`) | portée du niveau annoncé des bandes |
| A-58 | Marge « au niveau » fixée à [8 ; 12] % pour l'intervalle à 95 %, avec trois classes et sans correction de multiplicité. | `actuary-approfondi` | 25/12 ; `b2bd26d` | `tests/outils_mesure_enveloppes.R:72` ; en-tête du script ; tex l. 15824 | fond (`actuary`) ; code | ce qui autorise à écrire « environ un cas sur dix » |
| A-59 | Plan : trois jeux (J2 et deux jeux simulés à δ = 0,5 sur les volumes de J2 et de J1), 20 bootstraps de B = 999, 8 000 courbes indépendantes visées, exécution unique. | `actuary-approfondi` | 25/12 ; `b2bd26d`, `ea55c8d` | `actuary-1` (B5), § 2.2 ; en-tête du script | fond (`actuary`) | domaine de la mesure |
| A-60 | Protocole amendé avant tout tirage officiel : un jeu simulé doit avoir au moins 3 % de tirages intérieurs (120 sur 4 000), et 1 000 essais sont admis au lieu de 200. | `actuary-approfondi`, sur question d'`audit` | 25/12 ; `a46de0b`, `b2bd26d` | `actuary-3` (B5) ; en-tête du script ; tex l. 15824 | fond (`actuary`) | population visée ; rien n'est dit des jeux entre 2 et 3 % |
| A-61 | La cellule non tranchée (J2, dispersion-niveau, 8,62 % [7,77 ; 9,47]) est donnée en chiffres, sans relance ni appel au pilote ou à la relecture, et signalée au mainteneur sans question. | `actuary-approfondi` | 25/12 ; `dfb01f2` | ADR 0014, point 3 ; PR #683 ; FdR § 3 ; `actuary-4`, § 1 | fond (`actuary`) | lecture d'un graphique du cas de référence à δ̂ intérieur |
| A-62 | L'affichage n'est pas touché : les deux bandes gardent à l'écran le même libellé, sans dire laquelle se lit. | `actuary-approfondi` (constat, dans le cadre de CV-16) | 25/12 | `actuary-1` (B5), § 2.4 et § 4 ; ADR 0014, « Ce qui ne change pas » | interface ; fond (`actuary`) | la règle A-55 n'est visible que dans le document |
| A-63 | Les fonctions pures de mesure des bandes sont partagées par deux scripts (`tests/outils_mesure_enveloppes.R`), l'ancien perdant ses copies. | `actuary-approfondi`, `coder` | 25/12 ; `b2bd26d` | message de `b2bd26d` ; `actuary-1` (B5), § 2.2 | code | première application de la règle de CV-20 |

### 2.8 #668, sources non lues (exécute CV-21 et CV-22)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-64 | La bibliographie s'ouvre par une **liste fermée des textes lus**, tout le reste étant déclaré non relu, au lieu d'une mention sur chacune des notices. | `actuary-approfondi` | 25/12 ; `151aad4` | tex l. 21966 ; `actuary-2`, § 4.1 | fond (`actuary`) | statut de toute référence du document |
| A-65 | Une propriété dite « classique, non relue » reste citée, à condition d'être déclarée non contrôlée sur le texte. | `actuary-approfondi` | 25/12 ; `151aad4`, `778db2e` | tex l. 21974 et l. 23192 | fond (`actuary`) | règle de preuve du document |
| A-66 | Les textes réglementaires et les sources secondaires sont hors du champ de cette phrase de tête. | `docwriter`, forme arrêtée par `actuary` | 25/12 ; `151aad4`, `c51bf9d` | tex, tête de `sec:biblio` ; `actuary-5`, § 3 | fond (`actuary`) | portée de A-64 |
| A-67 | Le document cesse de s'appuyer sur des sources non lues là où un argument propre suffit : loi F de RESET, choix de B, pondération de Ljung-Box, bootstrap de Mack. | `actuary-approfondi` | 25/12 ; `151aad4`, `c51bf9d` | `actuary-2`, § 4.2 ; `actuary-5`, § 4.3 ; suivi `III-H`, `IV` | fond (`actuary`) | fondement de quatre choix de méthode |
| A-68 | L'inventaire des textes non relus passe de 110 à 117, six textes absents et Royston (1995) y étant ajoutés et quatre statuts relevés ; la classe A reste à 17. | `actuary-approfondi`, `docwriter` | 25/12 ; `151aad4`, `c51bf9d` | `docs/references/inventaire-non-relu.md` ; `actuary-2`, § 4.3 | fond (`actuary`) | étendue de #675 |

### 2.9 Mineurs de #672 qui engagent une lecture, et règles de rédaction

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-69 | Les lignes de lecture conjointe restent des diagnostics au seul motif de l'ambiguïté du dossier ; la puissance mesurée en partie n'est plus un motif (m-16). | `actuary-approfondi` | 25/12 ; `0398b54` | tex l. 20478 ; suivi `III-M` | fond (`actuary`) | motif d'un classement (remplace celui de D-39) |
| A-70 | Le document ne dit plus que deux ECHEC simultanés de Durbin-Watson et du test calendaire (réserve n° 2) signalent deux écarts distincts : leur indépendance n'est mesurée que sous le modèle ajusté (m-37). | `actuary-approfondi` | 25/12 ; `0398b54` | tex l. 18869 et l. 19379 | fond (`actuary`) | lecture de deux verdicts de réserve n° 2 |
| A-71 | Les 100 tests de classe de puissance restent sans correction de multiplicité, ce qui est déclaré avec la puissance du test de McNemar (m-14). | `actuary-approfondi` | 25/12 ; `0398b54` | tex l. 20329 ; suivi `III-M` | fond (`actuary`) | solidité des classes « faible » citées |
| A-72 | Des redites et valeurs sont retirées de fiches pour tenir le plafond de caractères, avec la liste au suivi. | `docwriter`, accepté par `actuary` | 25/12 ; `924a816`, `151aad4` | suivi `III-H` ; `actuary-5` (B4), B | documentation | contenu de fiches à 3 à 21 caractères du plafond (Spearman, suites, QQ-plot) |
| A-73 | `\versiondoc` est relevée à chaque branche qui change le `.tex` (5.4 à 5.7), par usage, et `\dateconsultation` n'est pas déplacée. | session, `docwriter`, sans objection d'`actuary` | 24-26/12 ; `0b40317`, `4614634` | suivi `IV` ; `docwriter-fin-de-branche` (B4), § 7 ; aucune règle dans `CONVENTIONS.md` | organisation | identification des éditions du document |
| A-74 | La correction minimale M32 de #659 retire la rubrique 7 de `fiche:bartels` et laisse une quinzaine de passages faux jusqu'au passage de fin de branche, listés dans un rapport. | session, `docwriter` | 24/12 ; `6536e79` | `docwriter-659-minimal.md` ; handoff 8047715722 | organisation | état transitoire du document, soldé par `ab0a6d2` |
| A-75 | Le passage unique de `docwriter` est suivi, dans B4 comme dans B5, de rappels bornés après le visa et la revue finale. | session | 25/12 ; `0b40317`, `8abad60`, `fe523c5` à `778db2e` | PR #682 et #683, « Escalades » | organisation | application de la règle 9 |

### 2.10 Décisions vues dans les sources communes (`CONTEXT.md`, `.tex`, suivi, ADR 0011), hors B4 et B5

Probablement recensées aussi par `regulatory` ou `coder-approfondi` : à dédoublonner. Exécutions vues sans décision nouvelle, donc non recensées : CV-6 (borne I − j − 1), CV-8 (couverture à décrire au dossier), CV-31 (urgence jugée au seuil 0,10).

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-76 | Un résultat changé sans régénération attend son visa sur la branche éphémère `claude/regeneration-<issue>`, sans `references.yml`, puis entre en un commit `moteur:` suivi au besoin d'un commit `app:`. | session, avis d'`architect` ; confirmé par le mainteneur | 23/12 ; `76d9608`, `fc767e9` | ADR 0011, annotation du 23/12, point 3 ; FdR, E-23/12 (B1) | organisation | circuit de tout changement de σ_USP hors références |
| A-77 | Les commits de S10 contraires à M30 (#48, #386) sont laissés tels quels et ne font pas précédent. | `architect`, en exécution de CV-29 | 23/12 ; `76d9608` | ADR 0011, annotation du 23/12, point 2 | organisation | portée de M30 pour le passé |
| A-78 | Une version est l'état désigné par son étiquette ; trois versions antérieures sans revue et `v4.0.0` sont des exceptions nommées. | exécution de CV-4 (#655, #657) ; auteur de la forme à confirmer au lot de `regulatory` | 24/12 ; `df3b588` | `CONTEXT.md:341` ; ADR 0023 et 0021 | organisation | sens du numéro de version |
| A-79 | La déclaration de péréquation porte sur l'activité de l'entreprise dans le segment, à la date de référence, et non sur celle dont les données sont fournies, avec trois états sans seuil pour « entièrement ». | mainteneur (Q1 à Q3), sur reco. d'`actuary` | 25/12 ; `a1607a1`, `4a5ffa7` | ADR 0024 ; FdR, E-25/12 (B6, séance) ; `CONTEXT.md:241` ; tex l. 2849 | fond (`regulatory`, `actuary`) | contrat de `activite_perequation` ; σ_USP rendu ou refusé |
| A-80 | Trois exigences de données sont posées par l'outil pour une activité entièrement soumise (années d'un même régime, montants après effets, flux traités comme dans la mesure de volume), la troisième étant une précision d'`actuary` postérieure à la réponse du mainteneur. | mainteneur (Q3, Q4) ; précisée par `actuary` | 25/12 ; `429ff0f` | ADR 0024 ; FdR, E-25/12 (B6, séance) et (B6, visa de #670) ; tex l. 2883 | fond (`actuary`, `regulatory`) | cohérence des deux termes du mélange ; effet chiffré à 0,0081 dans l'exemple du document |
| A-81 | Le refus d'une activité soumise en partie est motivé comme un choix de périmètre de l'outil, non comme une règle du texte. | mainteneur (Q2), rédaction `actuary` et `regulatory` | 25/12 | ADR 0024 ; `CONTEXT.md:241` ; tex l. 2826 et suivantes | fond (`regulatory`) | motif de refus affiché |
| A-82 | Le sens d'une réassurance proportionnelle acceptée « soumise » n'est pas tranché ; l'outil reprend les mots de l'acte. | mainteneur (Q5) | 25/12 | ADR 0024 ; FdR ; `CONTEXT.md:241` | fond (`regulatory`) | population admise au calcul |
| A-83 | Un objet antérieur est refusé par la trace réglementaire et toléré par l'aide graphique et les champs seulement affichés, « antérieur » s'entendant au regard d'un champ et non d'un numéro de version. | exécution de CV-28 ; rédaction à attribuer au lot de `coder` ou de `regulatory` | 26/12 ; `64304f0` | `CONTEXT.md:383` ; ADR 0022, point 5 ; tex (`.engine_champ_trace()`) | architecture ; code | relecture des `.rds` des versions passées |
| A-84 | Le passage d'un σ_USP rendu à un refus en XIV-1 (en service depuis le 30/11) reçoit son visa a posteriori, et les σ_USP de l'activité entièrement soumise reçoivent le leur. | mainteneur | 25/12 ; `e6381bc`, `2d41b4a`, `4a5ffa7` | FdR, E-25/12 (B6, visa de #669) et (B6, visa de #670) ; `docs/tableaux/20261225-issue669-*` et `-issue670-*` | fond (`regulatory`) ; organisation | σ_USP rendu ou refusé en XIV-1 |

## 3. Signalements, sans jugement

1. **Information du mainteneur sans accusé de réception trouvé** (PR #682, #683, feuille de route, `docs/handoff.md`) : A-12 (formule de CV-14 complétée), A-27 (trois faits postérieurs à Q-2), A-61 (cellule non tranchée).
2. **Q-2 a été tranchée avant la mesure de l'ordre des volumes.** Elle l'a été sur Mann-Kendall et sur un essai non versionné ; la mesure versée ajoute le plan I et Durbin-Watson. Au critère A-18, Mann-Kendall y est en distorsion matérielle libérale sous I et III, cas que A-19 fait suivre d'un arrêt dans l'ordre réel, mais que A-26 dit sans suite.
3. **p idéales du plan IV non citées au document.** Tableau T5 de `20261225-issue661-regime-p-exactes.md` : sur les innovations, sachant π̂ constant, Durbin-Watson à 0,10 donne 0,1232 [0,1133 ; 0,1336] et Bartels 0,1246 [0,1147 ; 0,1351] ; après réajustement, 0,0940 et 0,1000. Ces valeurs n'ont pas été retrouvées dans le `.tex` (Grep).
4. **Mesures citées sans script versionné** : terme de la famille α selon la dispersion (suivi `II.md`, A-51) ; puissance de McNemar (A-71) ; essai préalable sur l'ordre des volumes ; 128 ordres ex æquo pour les suites (rapports de B4 seulement).
5. **Fichier brut de #661** (`brut661.tsv`, md5 `6422de17…`) hors dépôt : la mesure d'ordre l'exige, et il faut le régénérer (environ 16 minutes) pour la rejouer.
6. **Pilote et mesure officielle de #667, même jeu, même graphique** : 9,79 % [9,07 ; 10,52] au pilote, 8,62 % [7,77 ; 9,47] à l'exécution officielle ; le document ne cite que la seconde. Le jeu S1 a δ̂ = 0,0644 (40ᵉ essai) et une part intérieure de 3,7 %.
7. **Même réduction du carré 8 × 8 au 8 × 7** : `actuary-1` (B5), § 4, la relève (25 lignes identiques à tirages alignés, un triangle) et note que le document présente la proximité des deux niveaux comme un constat de mesure. Aucune suite trouvée hors de ce rapport.
8. **Marge des textes imprimés** : 397 et 398 caractères pour un plafond de 400 (A-13) ; un membre de plus dans M1 ou F. le dépasserait (`audit-660-relecture`).
9. **Consignation** : A-7, A-14, A-18 à A-20, A-26, A-45, A-57 et A-64 à A-67 ne figurent ni dans un ADR ni au § 4 de la feuille de route, mais dans les rapports versés, les en-têtes de scripts ou le document. Aucune décision de ce lot n'est consignée « nulle part ».
10. **Textes périmés signalés par les agents et écartés** : `docs/specifications/fk-lecture-conjointe.md` (anciens textes des p de famille et globale), `docs/latex/CONVENTIONS.md:64` (taille de `mw:m1d`), `tests/durees_unitaires.tsv` (trois fichiers absents), commentaire de `R/engine.R` sur le bootstrap paramétrique.
11. **Répartition** : les avis d'`actuary` sur B6 (`20261225-b6-perequation/actuary-1` à `-5`) sont dans le lot de `regulatory` ; A-79 à A-82 n'en reprennent que ce que portent `CONTEXT.md`, le `.tex` et la feuille de route.

## 4. Retour

- **Statut** : `partiel`. Toutes les sources du lot ont été ouvertes et le recensement est mené à son terme, mais certaines n'ont été lues qu'en partie (partie 1) : diff du `.tex` (lignes ajoutées, longues lignes coupées), suivi, inventaire des non-relus, et les `editions.json` et `.tsv` non lus.
- **Résultat** : 84 décisions, A-1 à A-84, dont 75 pour B4, B5 et la documentation de fond, et 9 vues dans les sources communes.
- **Preuves**
  - *Vérifié* : chaque ligne de 2.1 à 2.9 vient d'une pièce lue, citée ; numéros de ligne du `.tex`, de `CONTEXT.md`, du moteur et des scripts relevés par Grep à `ff0e3d5`.
  - *Hypothèse* : l'auteur nommé est celui du rapport où la décision apparaît d'abord ; une décision d'`actuary` appliquée sans question a pu être discutée en session sans trace.
  - *Non vérifié* : aucune mesure ni batterie relancée ; auteurs de la forme de A-78 et de A-83 à confirmer par le lot qui a leurs issues ; renvois « D-n » établis sur le libellé de l'inventaire précédent, non sur ses fiches.
- **Informations manquantes** : aucune source introuvable.
- **Décisions non résolues** : aucune à ce stade ; les signalements 1 à 3 peuvent alimenter la séance.
- **Critères déclenchés** (`routage.md`, § 4) : aucun ; mission de recensement.
- **Constats hors périmètre** : aucun nouveau (critère de l'ADR 0018 : sans objet).
- **Prochaine action recommandée** : dédoublonner 2.10 avec les deux autres inventaires, puis porter à `actuary` les décisions de fond de 2.1 à 2.9.
