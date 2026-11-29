# Avis d'actuary-approfondi (Fable) — Q-79-3 : test de Bartels sur les résidus de Mack (`reserve2`, M3)

> *Rédigé par l'agent actuary (IA), fiche `actuary-approfondi`, modèle annoncé par l'environnement : Fable 5.2 (`claude-fable-5-2`). Consultation du 28/11/2026 accordée expressément par le mainteneur (Q-79-3), branche `claude/bartels-et-enveloppes`, moteur lu au commit `4d6dcda` (md5 de `R/engine.R` : `c7b767f5d9116c35a0a9237ffdd2d79a`). Aucun fichier du dépôt modifié, aucune issue créée ni commentée. Avis versé intégralement par la session.*

## Conclusion

**Recommandation (a) : non, lognormale seule.** Je rejoins l'architecte, sur des motifs plus forts que le sien, mesurés ici :

1. **La loi exacte par énumération ne se transpose pas.** Elle est hors de portée (27 résidus) et fausse sous le modèle : la loi de permutation totale rejette deux fois trop souvent sous H0.
2. **Dans l'ordre du moteur, Bartels double Durbin-Watson.** Leurs taux de rejet sont égaux dans 13 cellules sur 14 et leurs p-values corrélées à 0,89 sous H0. Le motif qui a fait du test des suites un diagnostic par décision (Q-D1-Fm-1 (B), 23/10/2026) s'applique donc à plus forte raison.
3. **L'avantage des rangs sous queues lourdes n'apparaît pas.** Sous erreurs t(3), Bartels ne dépasse Durbin-Watson dans aucune cellule.
4. **Le coût n'est pas nul.** Une clé de plus dans `MW_CATALOGUE_MC` touche un contrat partagé, deux références et la calibration des p de famille.

Deux réserves pèsent sur cet avis :
- la mesure est un **oracle**, non la procédure du moteur (pas de bootstrap imbriqué) ;
- **Bartels (1982) n'a pas été lu sur pièce** (hôtes inaccessibles), d'où le statut `partiel`.

## 1. Le test des suites actuel sur résidus de Mack

- **Statistique et ordre** [*vérifié*, `R/engine.R` l. 14640-14670, 17284-17342] : signes des résidus de `mw_residus()` par rapport à leur médiane, parcourus colonne par colonne, années d'accident croissantes dans la colonne. Deux voisins sont (i, j) et (i + 1, j), sauf aux cinq passages de colonne. Ce n'est ni l'ordre d'accident ni l'ordre calendaire.
- **Hypothèse visée** [*vérifié*, `.tex` l. 10497, fiche `mw:m3runs` ; texte de D(2)(h) lu dans la version consolidée du dépôt] : une conséquence de D(2)(h)(i), « les montants de sinistres cumulés des différentes années d'accident sont stochastiquement indépendants les uns des autres », sous la formalisation de l'outil. Elle ne porte pas sur (ii) : deux voisins ne sont jamais de la même année.
- **Loi de référence** [*vérifié*] :
  - aucune loi exacte n'est retenue ;
  - la p Monte-Carlo (clé `Runs`, bilatérale, plancher 2/(B + 1)) vient du bootstrap de résidus de `mw_bootstrap()` ;
  - la p normale est restituée, non retenue.
  - **Correction du brief** : ce bootstrap n'est pas paramétrique. Il rééchantillonne le vivier des résidus redressés et recentrés (l. 16229-16235, 16408-16417) ; il est semi-paramétrique.
- **Statut** [*vérifié*, l. 17289-17342 ; `docs/specifications/fm-merz-wuthrich-restitution.md` § 1.1] : diagnostic par décision, variante secondaire, verdict INFO, hors de la p de famille M3, parce que la ligne Durbin-Watson, « mêmes résidus dans le même ordre, fait foi ».
- **Opérance sur le triangle 8 × 8** :
  - 27 résidus (7 + 6 + 5 + 4 + 3 + 2) [*vérifié*, sortie de la mesure] ; 25 sur le trapèze 8 × 6 [*lecture du code, non exécuté*] ;
  - n₁ = n₂ = 13 et p_min = 3,85e-7 sous la loi échangeable, qui n'est pas celle des résidus [*repris de la fiche `mw:m3runs`, non recalculé*] ;
  - la discrétude compte plus que p_min : 17 à 19 valeurs distinctes, et la p Monte-Carlo rejette vers 5 % au seuil 0,10 [*vérifié*, T1 bis de #309 : 0,047 ; 0,047 ; 0,042 ; oracle d'ici : 0,045 et 0,043].
- **Verdict** : fragile comme test ; le statut actuel de diagnostic est fondé et n'est pas à rouvrir.

## 2. Échangeabilité des résidus de Mack

**Algèbre** [*vérifiée*, cohérente avec les commentaires l. 16356-16365 et 16398-16401]. Dans la colonne j à n_j facteurs, notons u le vecteur unitaire proportionnel à √C(·, j) et P = I − uu′. Alors r(·, j) = √(n_j − 1) · Pε / ‖Pε‖. Le vecteur porte deux contraintes exactes : Σ √C r = 0 et Σ r² = n_j − 1. Trois conséquences :

- **Entre colonnes, pas d'échangeabilité, quels que soient les volumes et la loi des erreurs.**
  - Var(r_ij) = 1 − h_ij, soit environ 6/7, 5/6, 4/5, 3/4, 2/3 et 1/2 selon la colonne.
  - Les supports sont bornés par √(n_j − 1) et diffèrent d'une colonne à l'autre.
  - La colonne de deux résidus se réduit à un signe : valeurs ± (√(C₂/S), −√(C₁/S)), toujours de signes opposés.
  - Les 27 résidus n'ont que 15 degrés de liberté continus.
- **Dans une colonne**, sous erreurs i.i.d., l'échangeabilité n'est exacte que si les C(i, j) de la colonne sont égaux. La corrélation entre voisins vaut alors −1/(n_j − 1), soit de −1/6 à −1. Le modèle de Mack, qui ne fixe que deux moments, ne garantit même pas des erreurs i.i.d.
- **Sous permutation totale**, l'espérance du rapport de von Neumann sur les rangs vaut exactement 2 [*algèbre*]. Sous le modèle elle vaut 2,36 [*mesuré*], parce que les voisins du parcours sont négativement liés.

**Mesure** (oracle, 4 000 triangles H0 par plan, 999 permutations tirées, bilatéral ; nominal 0,10 puis 0,05) :

| Loi de permutation de la statistique de Bartels | P1, N | P2, N | P1, t(3) | P2, t(3) |
|---|---|---|---|---|
| totale (27 résidus échangeables) | 0,205 / 0,114 | 0,2105 / 0,117 | 0,203 / 0,113 | 0,205 / 0,1125 |
| intra-colonne | 0,093 / 0,045 | 0,091 / 0,0465 | 0,0915 / 0,045 | 0,0935 / 0,043 |

En unilatéral à 0,05, la loi totale ne rejette presque jamais du côté de l'autocorrélation positive (0,0005 à 0,0013) et rejette dans 20 % des cas du côté de l'alternance (0,202 à 0,209). Elle est donc aveugle du côté utile et libérale de l'autre.

**Conséquences.**
- **Énumération exacte : non.** Elle est infaisable (27! ordres ; 7!·6!·5!·4!·3!·2! ≈ 1,25e11 en intra-colonne, contre 8! côté lognormal). La loi totale est invalide.
- **Loi intra-colonne.** Elle est proche du niveau sous ces plans, mais elle demanderait des tirages nouveaux. Elle n'est exacte que sous erreurs i.i.d. et volumes égaux par colonne, donc pas « exacte » au sens de l'ADR 0002.
- **Seule voie cohérente** avec les ADR 0002 et 0003 : la p Monte-Carlo du bootstrap de résidus existant, par une entrée de catalogue.

## 3. Alternative visée, ordre naturel, redondance

Aucun ordre du triangle ne donne à Bartels une hypothèse que les lignes existantes ne portent pas déjà.

| Ordre | Voisins | Hypothèse | Lignes existantes | Apport mesuré de Bartels (α = 0,10) |
|---|---|---|---|---|
| moteur (colonne, puis i) | (i, j), (i + 1, j) | D(2)(h)(i), dérive de f_j | DW, HomogF, KruskalAcc | nul : égal à DW (§ 4) |
| accident (i, puis j) | (i, j), (i, j + 1) | (ii), lecture de l'outil | CorrDev | nul : sous AR(1) ρ = 0,5 (P1), 0,451 contre CorrDev 0,483 et KruskalAcc 0,536 |
| calendaire (diagonale) | même diagonale | effets calendaires | Calendrier (Mack, annexe H) | voir ci-dessous |

**Ordre calendaire.** Contre un choc de 10 % sur le dernier exercice (CAL7, P1) :
- Bartels : 0,460 ;
- Durbin-Watson dans le même ordre : 0,694 ;
- test de Mack : 0,395 (0,380 publié dans #309).

Le gain tient à l'ordre, non aux rangs : Bartels y fait moins bien que Durbin-Watson. CAL7 est le cas le plus favorable (la diagonale choquée forme la queue du vecteur). C'est une piste distincte de la question posée (constats hors périmètre).

## 4. Gain de puissance et coût

**Protocole.**
- DGP de #309 : modèle de Mack ajusté à `reserve2`, plans P1 et P2, géométrie 8 × 8.
- Référence de rejet : loi nulle simulée sous le DGP vrai, 20 000 triangles par plan (oracle).
- 4 000 triangles par cellule, nombres aléatoires communs ; demi-largeur à 95 % d'au plus 0,016.
- Statistiques du moteur lues au catalogue (`.mw_contexte_mc()`, `.mc_evaluer()`), chargé par `charger_moteur()` depuis le commit `4d6dcda`.
- ACC est un scénario nouveau : AR(1) entre années d'accident voisines d'une même colonne, l'alternative que l'ordre du moteur vise directement.
- Écarts à #309 : pas d'`admettre()` (aucun triangle refusé) ; DCAL et CAL7 réécrits, non contrôlés contre `appliquer_increments()`.

**Taux de rejet, erreurs gaussiennes (0,10 / 0,05).**

| Cellule | DW | Bartels (ordre moteur) | Suites | Meilleure ligne existante |
|---|---|---|---|---|
| P1.H0 | 0,089 / 0,046 | 0,092 / 0,046 | 0,045 / 0,027 | — |
| P1.ACC ρ = 0,3 | 0,177 / 0,101 | 0,177 / 0,097 | 0,082 / 0,032 | HomogF 0,224 / 0,130 |
| P1.ACC ρ = 0,5 | 0,284 / 0,188 | 0,287 / 0,176 | 0,133 / 0,056 | HomogF 0,338 / 0,223 |
| P1.ACC ρ = −0,5 | 0,372 / 0,252 | 0,360 / 0,236 | 0,163 / 0,162 | DW (HomogF 0,016) |
| P1.AR05 | 0,118 / 0,062 | 0,118 / 0,062 | 0,050 / 0,030 | KruskalAcc 0,536 ; CorrDev 0,483 |
| P1.DFI | 0,096 / 0,050 | 0,099 / 0,045 | 0,046 / 0,024 | HomogF 0,227 |
| P1.DCAL | 0,196 / 0,103 | 0,200 / 0,102 | 0,104 / 0,026 | HomogF 0,542 |
| P1.CAL7 | 0,081 / 0,035 | 0,098 / 0,047 | 0,027 / 0,019 | Calendrier 0,395 |
| P1.CST20 | 0,129 / 0,070 | 0,130 / 0,064 | 0,063 / 0,020 | HomogF 0,603 |
| P2.H0 | 0,090 / 0,047 | 0,090 / 0,051 | 0,043 / 0,025 | — |
| P2.ACC ρ = 0,5 | 0,287 / 0,193 | 0,282 / 0,186 | 0,130 / 0,055 | HomogF 0,34 |
| P2.AR05 | 0,120 / 0,068 | 0,121 / 0,066 | 0,049 / 0,031 | KruskalAcc 0,545 |
| P2.DFI | 0,096 / 0,051 | 0,096 / 0,049 | 0,045 / 0,023 | HomogF 0,216 |
| P2.CST20 | 0,461 / 0,212 | 0,348 / 0,126 | 0,151 / 0,002 | HomogF 1,000 |

**Lecture.**
- **Contre les suites** : Bartels fait environ deux fois mieux, comme Durbin-Watson, ce que #309 avait déjà établi pour celui-ci.
- **Contre Durbin-Watson** : aucun gain. Il est en dessous sous P2.CST20.
- **Redondance** : corrélation de Spearman des p-values de 0,891 (P1) et 0,888 (P2) sous H0, de 0,83 à 0,955 selon la cellule. La corrélation entre suites et Durbin-Watson, qui avait motivé le déclassement des suites, était de 0,40. Les rejets discordants valent 0,02 à 0,035 de chaque côté.
- **Erreurs t(3)/√3** : ACC ρ = 0,5 : 0,301 contre 0,314 pour DW ; DCAL : 0,267 contre 0,281 ; même corrélation des p-values (0,87). Les résidus sont déjà normés par colonne, ce qui expliquerait que les rangs n'apportent rien (*hypothèse*).
- **Recoupement avec le moteur** (bootstrap B = 999, #309 et #494) : DCAL DW 0,204 (ici 0,196), Calendrier 0,216 (0,214), KruskalAcc 0,350 (0,347) ; P2.CST20 DW 0,432 (0,461) ; P1.AR05 CorrDev 0,474 (0,483). L'oracle suit la procédure du moteur sur les clés communes. Le transfert à une clé Bartels reste une *hypothèse*.

**Coût d'une extension.**
- Une quatorzième clé dans `MW_CATALOGUE_MC`, contrat partagé (routage § 4.2).
- Régénération de `reserve2` et `reserve2_trapeze` (colonne de `stats_boot`, indices décalés).
- Scripts de mesure écrits pour treize clés (`tests/calibration_mc_mw_t8.R` : Holm « strictement 13 », contrôle (b)).
- En type test principal : entrée d'office dans la p de famille M3 et la p globale (`engine_p_famille()`, l. 5660), dont la calibration (#297) et la puissance (#379) ne décriraient plus le moteur ; visa du mainteneur pour le verdict.
- Fiche, tableaux 1 et 2, et une campagne de niveau en bootstrap imbriqué (de l'ordre de 30 h pour #309).
- En diagnostic secondaire : un second « pour information » à côté des suites, sans valeur.

**Si le mainteneur retenait malgré tout (b)**, la seule forme défendable serait :
- base : résidus de `mw_residus()` dans l'ordre du moteur ;
- statistique : rapport de von Neumann sur les rangs moyens, après aplatissement des ex æquo au plancher 1 ;
- p-value : Monte-Carlo bilatérale par clé de catalogue, ni p exacte ni p_min ;
- type : diagnostic par décision, variante secondaire (principe de Fh et Fm).

Je ne la recommande pas.

## 5. Bibliographie

- **Bartels (1982)**, « The Rank Version of von Neumann's Ratio Test for Randomness », JASA 77(377), 40-46, DOI 10.1080/01621459.1982.10477764. Existence et référence confirmées par des sources secondaires (documentations des paquets R `randtests`, `lawstat`, `trend`, vues par le moteur de recherche). **Texte non lu.** Je n'affirme rien de son contenu (puissance comparée, tables). Le présent avis n'en dépend pas ; la spécification lognormale en dépend.
- **Wald et Wolfowitz (1940), Mack (1994, annexes G et H), Durbin et Watson** : références déjà au `.tex`, non relues ici.
- Je n'ai trouvé aucune publication qui applique ce test à des résidus de chain-ladder ; la recherche n'a pas été exhaustive.
- **La littérature ne tranche rien à T = 8 pour des résidus de Mack.** Tout ce qui précède est algèbre ou constat de simulation sous un plan.

## Retour

- **Statut** : `partiel`. Le verdict repose sur des mesures exécutées et de l'algèbre. Manque la preuve prévue au plan (étape 2 de S10) : Bartels (1982) vérifié sur pièce.
- **Résultat** : recommandation (a), lognormale seule. Verdicts par objet :
  - test des suites MW : fragile comme test, statut de diagnostic confirmé ;
  - Bartels sur résidus de Mack dans l'ordre du moteur : à ne pas ajouter, redondant avec Durbin-Watson ;
  - loi exacte par permutation : invalide (totale) ou non exacte sous le modèle et non énumérable (intra-colonne).
- **Preuves.**
  - *Vérifié* : lecture du code et du `.tex` (lignes citées) ; D(2)(h) lu dans le texte consolidé ; algèbre du § 2 ; mesures du § 2 au § 4.
  - *Hypothèses* : transfert de l'oracle à la procédure bootstrap du moteur pour la statistique de Bartels ; explication de l'absence de gain sous t(3) ; 25 résidus sur le trapèze.
  - *Non vérifié* : contenu de Bartels (1982) ; trapèze, plan P3, autres géométries et lois ; fidélité de DCAL et CAL7 à `appliquer_increments()` ; p_min des suites, reprise de la fiche.
- **Déroulement de la mesure.**
  - La première exécution, lancée en arrière-plan, **a été arrêtée à sa limite de durée** après dix cellules sur quatorze. Les quatre cellules P2 restantes ont été rejouées aux mêmes graines ; l'oracle P2 est reproduit à l'identique (moyennes 2,3556 et 2,3527).
  - `mesure_q79_3.rds` vient de l'essai réduit et est à ignorer.
  - Scripts `mesure_q79_3.R`, `mesure_q79_3_p2.R`, `mesure_q79_3_t3.R` et sorties `mesure_q79_3_partie1.out`, `mesure_q79_3_p2.out`, `mesure_q79_3_t3.out` versés dans `mesures/q79-3/` de ce répertoire.
  - Graines 79300001 à 79854000, sous `engine_sous_graine()` ; R 4.3.3.
- **Informations manquantes** : texte de Bartels (1982). Les hôtes `www.tandfonline.com` et `search.r-project.org` ne se résolvent pas dans cette session ; il faut les autoriser dans les réglages réseau, ou fournir le PDF.
- **Décisions non résolues** (mainteneur, PM-1) : périmètre Merz-Wüthrich de #48, (a) recommandé ; suite à donner aux pistes hors périmètre.
- **Critères déclenchés** (routage § 4) : source non lue sur pièce (§ 4.4), problème d'accès et non de lecture ; sous (b) seulement : contrat partagé et verdict ajouté (§ 4.2) ; aucun désaccord avec l'architecte ; validité à T = 8 tranchée par simulation sous le plan mesuré, avec la réserve de l'oracle.
- **Constats hors périmètre** (ADR 0018) :
  1. **Durbin-Watson en ordre calendaire** dépasse le test de Mack contre CAL7 (0,694 contre 0,395) et DCAL (0,348 contre 0,214), au niveau tenu (0,100 / 0,048). Critère : aucun (piste, pas un défaut). Oracle, cas favorable, construction sans référence publiée, ordre intra-diagonale conventionnel.
  2. **Durbin-Watson est peu puissant contre l'alternative qu'il vise** : ACC, 0,18 à ρ = 0,3 et 0,28 à ρ = 0,5. Alternative jamais mesurée au dépôt ; la fiche `mw:m3dw` n'affirme rien de faux. Critère : aucun.
  3. **KruskalAcc contre l'AR(1) dans l'année** : 0,536 (P1) et 0,545 (P2), au-dessus de CorrDev (0,483 et 0,49). Non relevé par #494, qui ne mesurait pas cette clé. Critère : aucun.
  4. **Fiche `mw:m3runs`**, « cause proposée, non mesurée » : le sens est désormais mesuré pour la statistique de rangs (plus d'alternance que sous échangeabilité), pas pour les suites. Critère : aucun.
  5. **Commentaire l. 16233-16235 du moteur** : le bootstrap « ne suppose que leur échangeabilité ». Les résidus ne sont pas échangeables ; ce que suppose le tirage est l'échangeabilité des erreurs standardisées. Critère : aucun (commentaire, mineur).
- **Prochaine action recommandée** : porter (a) à PM-1 ; si le mainteneur l'approuve, consigner en commentaire de #48 que l'extension Merz-Wüthrich est écartée, avec renvoi à cet avis ; obtenir le texte de Bartels (1982) avant le passage de `docwriter`, pour la fiche lognormale ; demander au mainteneur si le constat 1 mérite une issue de mesure préalable, hors S10.

Sources (secondaires) : DOI 10.1080/01621459.1982.10477764 ; documentation des paquets R randtests (`bartels.rank.test`), lawstat (`bartels.test`), trend (`bartels.test`) ; MathWorld, « Bartels Rank Test ».
