# Validation du `.tex`, fin de branche : VALIDÉ AVEC RÉSERVES

**Diff relu** : `ad6dc0b8..9b8472e9`, `.tex` et suivi, contre le moteur de md5 `3a07c604…` (contrôlé).

Six réserves : une majeure (R1), cinq mineures. R1 corrige une affirmation fausse, que le document contredit lui-même. Rien ne touche un résultat rendu par l'outil.

| Objet | Verdict |
|---|---|
| Texte dicté `actuary-5`, § A.8 (l. 6394) | **validé**, une réserve mineure de complétude (R4) |
| #753, Mann-Kendall à T = 13 | **0,136 [0,128 ; 0,145] validé** ; phrase de conclusion à ajuster (R2) |
| #754, les deux affirmations corrigées | Pitman : **validé** ; suites sur ratios bruts : **validé, sauf trois mots** (R5) |
| #754, affirmations retirées | **une portait un fait juste à garder**, le taux de faux `ECHEC` (R1) ; les autres retraits sont validés |
| #749 (règle), #770, #771, #763, #772, #751, version | **validés** |
| #764 | **validé**, réserves R3 et R6 |
| #756 | **fond validé** ; lecture du texte réglementaire par `regulatory` |

---

## Réserves (toutes, en une fois)

### R1. MAJEURE — l. 14530-14531, `fiche:foc`, rubrique 6 (#754)

- **En place** : « **le taux de faux `ECHEC` du contrôle sur des données du modèle n'est pas mesuré** ».
- **C'est faux, et le document dit le contraire** en `sec:calibration-mc`, l. 21275-21277 : « les deux contrôles numériques de la famille H sont `OK` dans toutes » les 2 000 réplications de chaque jeu.
- **Preuves**
  - `docs/tableaux/20261226-issue297-calibration-famille-ln.md`, l. 560 (J1) et 880 (J2) : condition du premier ordre, 2000 `OK`, 0 `ECHEC`. Script versionné : `tests/calibration_mc_t8.R`.
  - La mesure vaut pour ce contrôle dans le moteur actuel. Entre `028bd6e0…` et `3a07c604…`, `usp_ajuster`, `usp_objectif`, `usp_gradient_optim`, `usp_condition_premier_ordre`, `usp_hessienne`, `usp_hessienne_libre`, `usp_pas_newton_borne`, `usp_kkt_satisfaite`, `usp_controles_numeriques` et `usp_simuler` sont identiques (arbres syntaxiques comparés).
  - Intervalle de Clopper-Pearson à 95 % pour 0 sur 2 000 : [0 ; 0,0018].
- **Origine** : `actuary-11` demandait d'écrire « non mesuré ». `docwriter` a suivi la consigne.
- **Remplacement proposé** :
  > Ce repère est une convention (rubrique~5). Sous les modèles ajustés à J1 et à J2, le contrôle ne sort \code{ECHEC} dans aucune des $2\,000$ réplications de chaque jeu ($[0~;~0{,}0018]$, section~\ref{sec:calibration-mc}~; constat de simulation, Linux, R~4.3.3)~; le taux n'est mesuré ni sous un autre modèle, ni sur une autre plateforme.
- La suite (« La règle "au moins un démarrage" repose sur un mécanisme… ») est juste et reste.
- Au suivi (`III-H.md`, `fiche:foc`) : citer ce tableau comme source qui remplace le « 0 sur 200 » du prototype.
- À recontrôler sur la sortie de #677 si elle arrive avant le gel.

### R2. Mineure — l. 11221-11223, `sec:base-residus` (#753)

- **En place** : « Sur une série de plus de huit années, à π̂_t constant et petits volumes en milieu de période, une `ALERTE` de Mann-Kendall peut donc survenir, sous le modèle, plus souvent que le seuil ne l'annonce. »
- **Deux imprécisions**
  - Le taux 0,136 est celui de p < 0,10, donc `ALERTE` **ou** `ECHEC`. Dans la mesure, 0,061 des jeux sont sous 0,05, donc en `ECHEC`.
  - La conclusion couvre tout T > 8, alors que seul T = 13 est mesuré, ce que dit la phrase précédente. À T = 10, la taille exacte n'est que de 0,0726.
- **Remplacement proposé** :
  > Dans ce cas, une \code{ALERTE} ou un \code{ECHEC} de Mann--Kendall survient, sous le modèle, plus souvent que le seuil de $0{,}10$ ne l'annonce~; sur une autre série de plus de huit années, à $\hat\pi_t$ constant et petits volumes en milieu de période, cela n'est pas exclu.

### R3. Mineure, touche σ_USP — l. 6254-6257, formules, limite (ii) (#764)

- **En place** : « une dernière année à 0 est rangée en tête, avec l'information de rangement…, ce qui fausse une série tronquée ».
- **Vrai seulement si les années sont numérotées à partir de 1.** Mesuré :
  - t = 1 à 7 puis 0 : lue, avec l'information de rangement ;
  - t = 2015 à 2021 puis 0 : **refusée** (« annees non consecutives »).
- **Remplacement proposé** :
  > dans la colonne~$t$, une dernière année à~0 est refusée comme non consécutive si les années sont des millésimes~; numérotées à partir de~1, elle est rangée en tête, avec l'information de rangement […], ce qui fausse […]

### R4. Mineure, touche σ_USP — l. 6394, texte dicté § A.8 (#749)

- **En place** : « Un fichier CSV ne dit pas quelles lignes étaient masquées ».
- **Incomplet** : les colonnes masquées sont exportées de même. Mesuré : colonne C masquée dans LibreOffice 24.2, `yt` présente dans le CSV. Un triangle à colonnes masquées est donc concerné, alors que la règle voisine les refuse en classeur.
- **Remplacement proposé** :
  > Un fichier CSV ne dit pas quelles lignes ni quelles colonnes étaient masquées~: exporté d'une feuille filtrée, il peut porter toutes les lignes, que l'outil lit alors sans message (mesuré, […])~; une colonne masquée y figure de même (mesuré, LibreOffice~24.2).

### R5. Mineure — l. 15002-15003, `fiche:suites-ratios-bruts`, rubrique 6 (#754)

- **En place** : « Ce plancher peut donc s'écarter de 0,0571, sans sens général ».
- **Affirme une absence de sens non démontrée.** Les deux valeurs citées sont 0,062, qui n'établit pas d'écart, et 0,026, en dessous. Aucun cas n'établit l'autre sens.
- **Remplacement proposé** :
  > Ce plancher peut donc s'écarter de $0{,}0571$~; aucun sens général n'est établi. La plus rare des deux extrémités de $R$ le fixe~;

### R6. Mineure — l. 6449-6455, « Lecteur unique et ses limites » (hors diff, rendu incomplet par #764 et #772)

- **En place** : classeurs de LibreOffice, « valeurs lues identiques à la source, ou refus motivé d'un retour chariot ou d'une première feuille masquée […]. L'absence de valeur lue fausse […] reste une hypothèse ».
- **Le document donne maintenant deux exemples mesurés du contraire**, sur des classeurs enregistrés par LibreOffice : la ligne recouverte par une fusion (0,1380) et le montant recalculé sur un 0 (0,0993).
- **Remplacement proposé**, après « première feuille masquée » :
  > ~; deux autres classeurs enregistrés par LibreOffice, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un~0, ont au contraire été lus sans message avec un résultat faux (paragraphes «~Valeurs invisibles~» et «~Formule sans résultat enregistré~»). Hors de ces deux cas, l'absence de valeur lue fausse […] reste une hypothèse

**À joindre à la reprise, sans réserve** : au suivi `II.md` (#753), « à verser par la session » est périmé. Le script est versé sous `mesures/docwriter-1/mk13_12000.R`.

---

## Détail des vérifications

**1. Fond contre le moteur**
- #749 : code relu (dimension nulle, formes refusées, colonnes jugées à l'interprétation) ; conforme.
- #764 : conforme à `.xlsx_controler_contenus()`. « Toute formule sans résultat est refusée » n'est écrit nulle part trop largement : la limite (i) borne le refus aux cellules qui portent la formule, et les autres mentions (l. 1047, 1199, 5970) y sont compatibles.
- #770 : conditions d'émission et texte conformes au code.
- #771 : valeurs conformes au tableau versé (0,1178 ; 0,640 `INFO` contre 0,136 `ALERTE`).
- #751 : la rubrique 7 garde l'argument ; conditions, statut et réserve sont en `sec:calib-mc-mw` ; le renvoi circulaire a disparu.
- #756 : D(1), D(2)(h) et art. 219 § 1 e) ii) relus dans la consolidation du 14.11.2024 ; l'incompatibilité possible est réelle. Point pour `regulatory` : « aucun texte ne dit comment » est une négation générale, à borner éventuellement aux textes lus.

**2. Texte dicté § A.8, lu dans son contexte**
- L'adaptation « La règle des lignes et colonnes masquées » est nécessaire, car la fusion ajoutée juste avant n'en relève pas.
- L'ajout de `docwriter` (fusion) est bien placé et reste couvert par « Seule la relecture… ».
- La suite, sur la perte de l'attribut, est exacte : `df[, c("t","xt","yt")]` le perd, vérifié.
- J'ai refait l'essai du filtre : feuille filtrée dans LibreOffice, lignes 2 et 3 invisibles ; le CSV porte 10 années, σ_USP 0,1198444416 sans message ; le même classeur en `.xlsx` est refusé.

**3. #753**
- Le nouveau chiffre est préférable : effectif prévu d'avance, sans arrêt au temps. Le 0,150 en est un sous-échantillon.
- **Réplication indépendante** (graine 990027, 2 500 jeux, 1 288 à π̂ constant) : 0,1273 [0,1096 ; 0,1468]. L'intervalle contient 0,136 et exclut 0,10. Les deux réunies : 0,135 [0,127 ; 0,143].
- Intervalle recalculé, tailles exactes de T = 8 à 15 recalculées ; tout concorde.
- Statut (« constat de simulation, indicatif, sans script versionné ») conforme à `CONVENTIONS.md`.

**4. #754, retraits**
- Validés : grille de 36 modèles, P(R* = 2) jusqu'à 0,26, κ̂ = 0,37, « une fois sur cent », durées de `mw:m1c`, Anscombe-Glynn.
- Multi-démarrages : remesuré à l'identique (étendue 3,6e-15, un seul code 52, au 24e démarrage ; l'autre jeu, 54 codes 0). « La fréquence d'un tel `ECHEC` n'est pas mesurée » y est juste : elle porte sur la règle non retenue.
- ε_σ des deux jeux simulés remesuré : −2,4e-12 et −1,8e-10.

**5. Cohérence d'ensemble** : tableaux 1 et 2, `sec:nature`, synthèse et inventaire cohérents. Hors R1 et R6, je n'ai trouvé aucune phrase rendue fausse ailleurs.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : validé avec réserves, R1 à R6. Aucune ne change un résultat du moteur.
- **Preuves**
  - *Vérifiées par exécution* (clone, un cœur) : Mann-Kendall à T = 13 sur une autre graine ; tailles exactes ; `multi.R` et `foc.R` relancés ; comparaison des fonctions entre deux moteurs ; exports CSV de LibreOffice, filtre et colonne masquée ; t à 0 avec millésimes ou numéros. Scripts sous `/tmp/claude-0/s/692004940939/scratchpad/actval/`, à verser : `mk13b.R`, `mk13b.txt`, `cmpf.R`, `v1.R`, `mkx.R`, `f.py`, `g.py`, `l.R`.
  - *Vérifiées par lecture* : diff entier, code concerné, tableaux de #771 et #297, consolidation du 14.11.2024.
  - *Reprises sans les relancer* : mesures de Pitman, des planchers, de la tolérance (24 graines), du profil en δ, du 0,0993, du 0,1380 et de la grille à 15 chiffres. Sorties ou scripts versés ; j'ai lu les sorties des quatre premières.
  - *Hypothèse* : `integer64` simulé par les outils de test.
  - *Non vérifié* : Excel ; le vrai paquet `bit64` ; consolidation du 30.1.2027 ; compilation et contrôles de la documentation.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : aucune pour le mainteneur. R3 et R4 touchent σ_USP : la session ne peut pas les écarter seule (plancher de la sélectivité).
- **Critères déclenchés** : désaccord avec `actuary-11` sur « taux non mesuré », tranché par un tableau versionné. Aucun changement de résultat.
- **Textes dictés** : les remplacements de R1 à R6 sont de ma main. S'ils sont repris tels quels, **une autre consultation que moi les relit dans leur contexte**.
- **Constats hors périmètre**
  - `fiche:multi-demarrages` : « un même jeu simulé est retenu au code 52 sur une plateforme » date d'avant le gradient analytique ; non vérifiable ici (aucun critère établi, E5 possible ; mineur).
  - `CONVENTIONS.md`, l. 59, « et sa réserve chiffrée » : redevient exact si R1 est posée (aucun).
- **Prochaine action** : une seule reprise de `docwriter`, bornée à R1-R6 et au suivi ; relecture de son diff par une consultation neuve ; `regulatory` relit #756 ; puis PDF.
