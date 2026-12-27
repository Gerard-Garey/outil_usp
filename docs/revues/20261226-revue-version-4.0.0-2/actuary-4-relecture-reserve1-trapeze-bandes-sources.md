*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « réserve n° 1, trapèze dégénéré, enveloppes, sources non lues (B5) », le 26/12/2026.*

# Relecture de fond : réserve n° 1, trapèze à colonne dégénérée, enveloppes, sources non lues

Branche `claude/revue-version-4.0.0-2`, tête `de314bd5` ; `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1`. Préfixe des constats : AR-. Statuts des conclusions : *vérifié* (source citée, ou mesure exécutée dont la sortie est en annexe), *hypothèse*, *non vérifié*.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Brief commun de l'étape 4 ; `docs/revue-de-version.md`, rubrique 1 et, en rubrique 2, les lignes D-1 à D-72, D-104 à D-109 et D-192 à D-196.
- Diff du `.tex` de B5 (`git diff 21d482d..1740d01 -- docs/latex/doc_tests_usp.tex`, 1 821 lignes, passages retirés compris) et de B2 (`git diff 9fb02c8..de29984`, 330 lignes).
- `docs/latex/doc_tests_usp.tex` à la tête : « Notations générales », l. 4100 à 4760 ; « Bootstrap paramétrique et p-values de Monte-Carlo », l. 6681 à 7348, sous-section du bootstrap de Merz-Wüthrich comprise ; tête des fiches détaillées des diagnostics graphiques, l. 15790 à 16004 (enveloppes conditionnelles, règle de lecture, niveau mesuré, tracé, fiche du QQ-plot jusqu'à sa lecture) ; fiche de Grubbs, l. 14634 à 14713 ; tête de la bibliographie, l. 21955 à 21977.
- ADR 0005, annotation du 25/12/2026 ; ADR 0014, annotation du 25/12/2026.
- Relevé de #667, `docs/tableaux/20261225-issue667-niveau-bandes-regime.md` (142 lignes) ; `tests/outils_mesure_enveloppes.R` (82 lignes).
- Inventaire A : § 2.5 à 2.10, § 3 et § 4, et son complément (`actuary-1b`).
- État final de la première revue : lignes et fiches de CV-1, CV-5, CV-7, CV-15, CV-16, CV-21 et CV-22.

**En partie**

- « Notations générales » : la fin de « Convention de restitution », l. 4760 à 4885, n'a pas été lue (B5 ne la touche pas).
- « Diagnostics graphiques complémentaires » : la « couverture exhaustive », l. 15638 à 15789, et la suite des fiches, l. 16004 à 16453, n'ont été lues que par leurs passages modifiés (diff de B5).
- Bibliographie : toutes les notices modifiées par B5 (diff) et trois notices à la tête (Best et Roberts, Westfall et Young, Cook et Weisberg) ; les notices non modifiées n'ont pas été relues. `docs/references/inventaire-non-relu.md` : plan et bilan chiffré seulement.
- ADR 0005 : annotation du 24/12/2026, points 3 et 4 et rectification ; annotation du 25/11/2026, point 2 de « Ce qui est établi ». ADR 0014 : phrase « Ce qui n'est pas établi » du 28/11/2026.
- Dossier `docs/revues/20261225-b5-document-et-mesures/` : `README.md` en entier ; `actuary-1`, § 1.1, 1.2, 2.3 et 4 ; `actuary-2`, § 2.1 à 2.3 ; `actuary-4`, § 1.3 et 1.4 ; `actuary-5`, § 4.1 ; `regulatory-1`, § 4.4 ; les six fichiers `editions` par leur liste (identifiant, issue, étiquette, début du texte). Non lus : `actuary-3`, `actuary-6`, les rapports d'`audit` et de `docwriter`, `regulatory-2`.
- `tests/unitaires/test_merz_wuthrich_trapeze.R`, l. 71 à 100 et 700 à 808 ; `R/engine.R` : `usp_ajuster()` (tête), `usp_ajuster_rapide()`, `usp_regime()`, `stat_dw()`, `dw_p_exacte()`, `mk_p_exacte()`.
- Dossier de B2, `actuary-validation-tex.md` (passages sur CV-5) ; protocole de #612, lignes du critère K2 ; feuille de route, lignes de #676 ; `CONTEXT.md`, l. 8, 11 et 16 ; tableaux de #325, #367, #379, #421 et #470, par les lignes citées.

**Non lu**

- Le règlement lui-même : la lecture de C(1)(a) et (b) est reprise du `.tex` et de `regulatory`, qui partage D-38, D-40 et D-48. Mes verdicts sur ces décisions portent sur leur contenu statistique.
- `tests/niveau_bandes_regime_t8.R` (669 lignes), dont l'en-tête fixe le protocole de #667 ; la fiche de Grubbs sur ratios bruts ; la fiche de Rosner ; le relevé brut de #667.

**Mesures exécutées** (R 4.3, `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`, un processus à la fois ; scripts hors dépôt et sorties en annexe) : M1, 22 s ; M2, 54 s ; M3, moins de 10 s.

### 1.2 Verdict par décision

34 décisions confirmées, 3 renvoyées à un constat.

| D-n | Verdict | Justification |
|---|---|---|
| D-38 | confirmée | La factorisation séquentielle suffit au montant de C(6), lu comme produit des lois de Y_t sachant x_t ; elle donne des ε_t i.i.d. N(0,1) pour tout δ, et des r_t i.i.d. à δ = 1 (argument élémentaire, refait). Lecture de C(1) non relue par moi. |
| D-39 | confirmée | Sans x̄ tenu pour constant, la loi de Y_t dépendrait d'un volume futur ; l'hypothèse est nécessaire, déclarée (`.tex` l. 4225-4227), et sans effet à δ = 1. Son effet à δ < 1 n'est pas mesuré : à porter au plan δ < 1 de #676. |
| D-40 | confirmée | Le document ne prête plus l'indépendance à l'annexe ; les deux hypothèses sont dites de l'outil (`.tex` l. 4172-4176). |
| D-41 | confirmée | Comptes *vérifiés* (M1) : 54 lignes dans `reserve1.rds`, 32 entrées au catalogue, soit 9 + 23. La mesure M2 ne voit aucun effet de la sélection par le régime sur trois lignes du groupe (b). Deux défauts mineurs de rédaction (m-1, m-2). |
| D-42 | confirmée | À δ < 1, π_t dépend de x_t et la simulation à volumes fixés n'est fondée pour aucune ligne ; l'intervalle de σ_USP est simulé de même. Le document écrit « non fondé », et non « faux » : juste. |
| D-43 | confirmée | Exécution de CV-1 (aucun changement du moteur avant la mesure), déjà tranchée. Fait nouveau porté par AR-1, sans rouvrir CV-1. |
| D-44 | → AR-1 | |
| D-45 | → AR-1 | |
| D-46 | confirmée | B(1) ne fait entrer aucun terme de y_t dans x_{t+1} ; le lien économique est dit possible et non examiné, sans plus. |
| D-47 | confirmée | À π_t variable, r_t garde l'espérance β sachant le passé, mais sa variance dépend de x_t, donc du passé : non corrélés, non indépendants. Les deux bases ne testent plus la même hypothèse. |
| D-48 | confirmée | Libellé enregistré dans les références ; à l'écran, le sous-titre de H4 dit depuis #685 « en section C, factorisation séquentielle […] lecture de l'outil, non du texte » (`R/display_helpers.R`, l. 158-161). |
| D-49 | → AR-2 | La propriété écrite est exacte (M1, M3) ; c'est son périmètre qui est à reconfirmer. |
| D-50 | confirmée | *Vérifié* (M3) : terme additif de 1e-14 environ à la tolérance, de 2e-19 en dégénérescence exacte ; écart relatif de 5e-11 à 3e-2 selon la dispersion des autres colonnes ; la p d'Alpha ne diffère que lorsque des réplications sont à cette distance de l'observée. |
| D-51 | confirmée | L'égalité tient pour le 8 × 5 par les fonctions internes ; seul son niveau manque, le 8 × 4 n'étant mesuré sous aucun plan. |
| D-52 | confirmée | Pour le fond : tirages alignés par consommation du tirage de la colonne retirée, un cas négatif par règle porteuse, deux tolérances que M3 justifie. Code : `audit`. |
| D-53 | confirmée | Calcul refait : 4 020 + 974 = 4 994 dépassements sur 49 995, soit 0,0999, et un intervalle à 99 % de ± 0,0035. Valeurs retrouvées aux tableaux (`20261022-issue325-b-dossier.md`, l. 363 ; `20261127-issue367-grubbs-interieur.md`, l. 36). |
| D-54 | confirmée | La règle suit la loi de référence des p-values de la page ; le relevé montre que choisir la bande d'après la courbe déplace le taux (11,12 à 13,61 %, ou 4,37 à 6,38 %). |
| D-55 | confirmée | Exact par construction : k* est le plus grand rang dont le taux par retrait d'une ligne ne dépasse pas 0,10 (`.tex` l. 15911-15914). |
| D-56 | confirmée | Limite déclarée au document et à l'ADR 0014. C'est la principale inconnue des deux bandes ; la mesurer reste possible (une heure environ), sans être nécessaire à la règle. |
| D-57 | confirmée | Marge fixée avant la mesure, conventionnelle et dite telle ; l'absence de correction de multiplicité est écrite. |
| D-58 | confirmée | Plan suffisant pour une erreur de 0,4 point par cellule ; portée limitée à trois jeux, écrite. |
| D-59 | confirmée | Amendement antérieur aux tirages officiels ; le plafond atteint sur le troisième jeu (939 tirages retenus, 7 785 courbes) est au relevé et au document. |
| D-60 | confirmée | Ne pas relancer ni invoquer le pilote est la bonne discipline d'un critère fixé d'avance. Voir § 1.3, signalements 1 et 6. |
| D-61 | confirmée | Pour le fond : la règle n'est lisible qu'au document. La question d'affichage est déjà portée à `app-review` par CV-16 (§ 4). |
| D-62 | confirmée | Application de la règle de CV-20. Code : `audit`. |
| D-63 | confirmée | Aucune notice lue ne contredit la liste fermée : Westfall et Young et Best et Roberts, dont des pages ou un listing ont été vus, sont dits non relus sur le texte intégral. Contrôle par recherche de mots, non notice par notice. |
| D-64 | confirmée | Exécute la solution 4 de CV-22 et l'étend, au-delà des vitesses, à cinq affirmations d'usage ; chaque fois le texte dit « non relu ». Les énoncés rapportés sont conformes à ce que je connais de ces résultats (*hypothèse* : connaissance du relecteur, non revérifiée sur pièce). |
| D-65 | confirmée | Champ de la phrase de tête borné sans ambiguïté. |
| D-66 | confirmée | Les arguments propres sont justes : loi F de RESET par l'espace fixe {x, x², x³} ; variance (T − k) / (T (T + 2)) de ρ̂_k pour un bruit blanc gaussien de moyenne connue, d'où E[Q_LB] = h (recalculé) ; choix de B par la loi binomiale ; sup F majorant chaque F(k). |
| D-67 | confirmée | Bilan relevé à l'inventaire : 17 + 75 + 25 = 117 (l. 154). Détail non relu. |
| D-68 | confirmée | Un seul motif, suffisant ; la puissance partielle n'en était pas un. |
| D-69 | confirmée | L'indépendance sous le modèle ajusté ne dit rien de la réaction à un même écart ; les profils cités le montrent. |
| D-70 | confirmée | *Vérifié* (M1) : puissance du test exact de McNemar, 300 paires, 0,10 contre 0,18, décisions indépendantes : 0,7785. |
| D-108 | confirmée | La réserve « constat numérique, non résultat général » est fondée : 253 triangles simulés sur 400 donnent l'ordre inverse (dossier de B2, `actuary-validation-tex.md`, l. 28). |
| D-193 | confirmée | Plan croisé courbes × graines : var(taux par graine) / G + var(fréquence par courbe) / N vaut la variance du taux plus le terme résiduel compté une fois de trop ; Student à G − 1 degrés de liberté : prudent. |
| D-195 | confirmée | Siège unique défendable ; quatre fiches gagneraient un renvoi (m-4). |
| D-196 | confirmée | À B effectif commun, la p de famille est au moins égale à la plus petite p de ses membres : la relation est générale, et les puissances brutes sont la bonne lecture. Chiffres retrouvés au tableau de #379. |

### 1.3 Signalements de l'inventaire A instruits

- **1 (information sans accusé de réception, A-61).** La cellule non tranchée ne relève pas du rang (a) du régime du visa : ni σ_USP, ni verdict, ni choix entre options. L'information suffit ; la séance peut en prendre acte sans question propre.
- **4 (mesures sans script versionné).** Deux touchent ce lot. La puissance de McNemar est un calcul exact, que M1 refait en douze lignes. Le terme additif d'Alpha « au plus de l'ordre de 1e-12 dans les réplications » n'est gardé par aucun test, le test unitaire contrôlant un écart relatif : défaut mineur m-5.
- **6 (pilote et mesure officielle, même cellule).** 9,79 % [9,07 ; 10,52] au pilote, 8,62 % [7,77 ; 9,47] à l'exécution officielle, 9,5 % à la mesure de la première revue. Les trois sont compatibles au seuil de 5 % (test d'homogénéité approché sur les erreurs publiées, p voisine de 0,09 ; *hypothèse* : mesures indépendantes, erreur de 0,5 point prêtée à la troisième). Le document a raison de ne citer que l'exécution officielle. Aucun constat.
- **7 (carré 8 × 8 et 8 × 7).** Confirmé par la mesure M1 : constat AR-2.

### 1.4 Second regard sur les 148 remplacements du `.tex` écrits par `actuary` en B5

Les fichiers `actuary-2`, `-4`, `-5`, `-6` et `-7-editions.json` portent 148 remplacements du `.tex` : 33 pour #664, 8 pour #665, 1 pour #666, 4 pour #667, 75 pour #668, 27 pour les mineurs de #672 (décompte refait sur les fichiers). **Les 148 sont dans le diff de B5, lu en entier, texte retiré et texte ajouté** : aucun n'a échappé à la lecture. Le contexte, lui, est inégal : le diff ne donne que trois lignes autour de chaque passage, et je n'ai relu la section ou la fiche entière que pour une partie d'entre eux.

| Issue | Nombre | Relus dans leur section entière | Relus dans le diff seulement | Contrôle de fond | Non contrôlé |
|---|---|---|---|---|---|
| #664 | 33 | « Notations générales », fiche de la procédure Monte-Carlo, bootstrap de Merz-Wüthrich ; l'alinéa nouveau de `sec:t8`, tout entier dans le diff | fiches de la constante, de la pente, de Spearman, de Smirnov, de Durbin-Watson et des lignes sur ratios bruts, leviers ; tableaux 1 et 2 ; `sec:base-residus`, `sec:h3`, `sec:h4`, calibration, synthèse | raisonnement refait (D-38 à D-47) ; comptes par M1 ; groupe (b) appuyé par M2 | l'effet à δ < 1 ; les p-values de Monte-Carlo du groupe (b) |
| #665 | 8 | bootstrap de Merz-Wüthrich | fiche de la famille α, niveau sur trapèze | M1 et M3 | présence du prédicat dans chaque réplication |
| #666 | 1 | fiche de Grubbs ; le passage de `sec:nature` par son diff | — | calcul refait, valeurs retrouvées aux deux tableaux | — |
| #667 | 4 | tête des fiches graphiques | fiche dispersion-niveau | chaque taux du texte comparé au relevé (tableaux T3 à T5) : conforme | — |
| #668 | 75 | tête de la bibliographie, fiche de la procédure Monte-Carlo, bootstrap de Merz-Wüthrich | les notices (P1 à P34), les fiches et les tableaux (C1 à C31, S1 à S4, R10 à R12) | conformité de chaque passage à la règle (plus aucun contenu prêté à un texte non lu sans le dire) ; arguments propres refaits (RESET, Ljung-Box, sup-F, choix de B, Mack) | les sources secondaires nommées (document de travail de Stewart, documentation de *binomTools* et d'IMSL, copies de cours) ; les données bibliographiques des notices ; un reliquat hors des 75 : m-3 |
| #672 | 27 | « Notations » (résidus de Mack), bootstrap de Merz-Wüthrich, fiche du QQ-plot | les 22 autres | sur pièces : fichier de #470 présent ; 13 valeurs de T et 26 couples au tableau de #421 ; `usp_ajuster()` à 9 × 6 = 54 démarrages et `factr = 1e2` ; `stat_dw()` centre la série ; limites de DW en ρ → −1 recalculées ; 0,757 et 0,960, 0,328 et 0,090, 0,0259, 0,0444 et la borne 0,502 au tableau de #379 ; McNemar par M1 ; contrainte Σ √C r = 0 par le calcul | le compte des 100 décisions ; la p de 0,020 (E. sous A, J2) et le couple 0,520 et 0,780, non retrouvés ligne à ligne ; la figure d'architecture (m-57a à d), hors de mon domaine, sauf l'appel de `engine_valider_declarations()` en tête de `run_engine()` (l. 19317) |

Bilan : sur le fond, aucun des 148 remplacements ne m'a paru faux. Deux portent un constat qui touche leur objet sans les contredire : m-5 de #672 (« d'un excès de l'ordre de celui du carré », `.tex` l. 17443), repris par AR-2 ; le titre du groupe (b) de #664, défaut mineur m-1. Environ 120 passages n'ont été relus qu'avec trois lignes de contexte : la cohérence de chacun avec le reste de sa fiche n'est donc pas contrôlée, et c'est la limite de ce second regard.

## 2. Constats de version

### AR-1 — Réserve n° 1 : le document ne dit ni dans quel sens ni de combien le niveau des lignes fondées sur le volume peut s'écarter ; une mesure courte donne, pour une ligne dite « exacte », un taux de fausse alerte presque doublé

- **Nature** : décision à reconfirmer.
- **Importance** : normale. Le fond a été traité par CV-1 en importance haute ; ce constat n'y ajoute qu'un fait.
- **Objet** : D-44 (aucun taux cité, ni sens ni ampleur) et D-45 (contenu de la mesure #676) ; cadre : D-41, D-43.
- **Constat et preuve.**
  - Le document écrit, pour les dix-huit lignes qui croisent pertes et volumes : « Leur niveau peut s'écarter du nominal ; ni le sens ni l'ampleur de l'écart ne sont mesurés sur les lignes de l'outil » (`.tex` l. 8657-8659). Ni le moteur ni l'interface ne portent de réserve : sur `tests/reference/reserve1.rds`, la ligne « Indépendance ratio S/P vs volume » est un test, verdict OK, nature « exacte », et le test de Pitman un test, verdict ALERTE, nature « exacte par permutation » (M1, *vérifié*).
  - **Mesure M2** (*vérifié*, sortie en annexe). T = 8, δ = 1, coefficient de variation 0,10, seuil 0,10, 4 334 séries par cas. Volumes prédéterminés : x_1 = 100, x_{t+1} = λ y_t + (1 − λ) × 100 × (aléa lognormal de 10 %). Témoin « découplé » : les mêmes volumes, des ratios tirés à part, donc des volumes de même loi mais indépendants des pertes testées. Régime lu par `usp_ajuster_rapide()` et `usp_regime()` ; p-values exactes par `mk_p_exacte()`, `dw_p_exacte()` et `stats::cor.test(exact = TRUE)`, calcul que retient la ligne de Spearman.

    | Taux de rejet sachant δ̂ = 1 | λ = 0,85, prédéterminé | λ = 0,85, découplé | λ = 0,60, prédéterminé | λ = 0,60, découplé |
    |---|---|---|---|---|
    | Spearman ratio / volume | **0,187 [0,172 ; 0,204]** | 0,088 [0,077 ; 0,101] | 0,112 [0,099 ; 0,126] | 0,085 [0,073 ; 0,097] |
    | Mann-Kendall | 0,067 | 0,064 | 0,064 | 0,059 |
    | Durbin-Watson | 0,101 | 0,102 | 0,095 | 0,104 |
    | Spearman ratio / temps | 0,110 | 0,101 | 0,090 | 0,094 |

    Écart de Spearman ratio / volume : + 0,099 [+ 0,079 ; + 0,119] à λ = 0,85, + 0,027 [+ 0,009 ; + 0,045] à λ = 0,60. Pour les trois autres lignes, aucun écart n'est distingué de zéro (intervalles de ± 0,02 environ).
  - **Ce que la mesure établit** : sous cette dynamique, la ligne de Spearman ratio / volume rejette plus souvent que son seuil, presque deux fois plus quand le lien est fort ; les trois lignes qui ne lisent que les ratios gardent leur taux, ce qui appuie le groupe (b) de D-41. **Ce qu'elle n'établit pas** : le niveau des lignes du moteur. La dynamique est choisie par le relecteur, pour une seule dispersion ; aucune p-value de Monte-Carlo n'est mesurée ; l'ajusteur est celui des réplications, non `usp_ajuster()` ; le cas δ < 1 n'est pas couvert. Elle rejoint l'illustration hors moteur de la première revue (0,12 et 0,21). Aucune source lue ne traite ce point à T = 8.
  - Le calendrier de #676 est déjà décidé : première branche après l'étiquette, avant la remise (feuille de route, E-23/12 (plan, 6), l. 5911).
- **Ce que cela change.** Aucun σ_USP. Pour qui lit un résultat de réserve n° 1 d'ici #676 : un rejet sur une ligne fondée sur le volume peut venir du seul lien entre la provision d'ouverture et le montant de l'exercice précédent, d'autant plus que le segment se liquide lentement ; le document ne lui dit pas que, sous une dynamique simple, l'écart va dans le sens d'un excès de rejets. Pour #676 : la mesure courte montre qu'un protocole simple sépare l'effet, et de quelles comparaisons il a besoin.
- **Solutions.**
  1. *Maintenir.* Le document reste muet sur le sens jusqu'à #676. Coût nul ; le lecteur n'est pas orienté entre l'étiquette et la remise.
  2. *Arrêter dès maintenant le protocole de #676* à partir de cette mesure, dans l'issue : taux conditionnels au régime de δ̂ ; témoin découplé ; deux forces de lien au moins ; lignes témoins dont une à p-value de Monte-Carlo ; plan à δ < 1 avec x̄ aléatoire (D-39) ; chaîne complète du moteur. Coût : un commentaire d'issue, sur accord du mainteneur ; aucun fichier du dépôt ne change.
  3. *Solution 2, et une phrase au document* donnant le sens observé comme constat indicatif, avec renvoi au rapport versé. Elle écarte le critère de #664 (aucun taux d'un script non versionné) et demanderait de verser le script sous `tests/`, hors CI.
  4. *Avancer #676 avant l'étiquette.* Contredit la décision du 23/12/2026 et peut ouvrir un nouveau cycle de version.
- **Avis du relecteur** : solution 2. Le silence du document se défend tant que la mesure n'est pas versionnée ; ce qui manque est un protocole arrêté, et il peut l'être sans rien changer à la version.

### AR-2 — Un carré et le trapèze qui a une colonne de moins rendent exactement la même batterie de tests ; le document présente cette égalité comme un résultat de mesure

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-49 (périmètre de la propriété exacte écrite pour CV-7) ; signalement 7 de l'inventaire A, relevé par `actuary` en B5 comme constat hors périmètre et resté sans suite.
- **Constat et preuve.**
  - **Mesure M1** (*vérifié*). Sur le triangle de contrôle 8 × 8 et sur le triangle de Taylor et Ashe 10 × 10, comparés chacun à sa troncature d'une colonne (8 × 7, 10 × 9), à B = 99 et à tirages alignés : les 13 statistiques observées, les 99 réplications des 13 statistiques et les 13 p-values de Monte-Carlo sont `identical()` ; les 25 lignes de `mw_tests()` ont mêmes type, statistique, p exacte, p de Monte-Carlo, p retenue, nature, `p_min` et verdict. Seules diffèrent les deux lignes M6 et `sigma_boot`. Témoin négatif : 8 × 7 contre 8 × 6, tout diffère. Sans alignement, l'égalité est en loi.
  - **Raison** (lecture du code, celle du rapport `actuary-1` de B5, § 1.1) : la dernière colonne d'un carré n'a qu'un facteur, donc aucun résidu, et elle est tirée la dernière sans alimenter aucune cellule ; la colonne J − 2 du carré est la colonne J − 1 du trapèze, réduite et tirée avec la même variance, l'estimateur direct étant la première ligne de D(5)(d)(ii). La propriété vaut pour tout trapèze qui a une colonne de moins que le carré, depuis la convention du 25/11/2026 (colonne J − 1 simulée avec l'estimateur direct). Elle ne vaut ni pour la MSEP, ni pour σ_USP, ni pour l'intervalle bootstrap.
  - **Ce qu'écrit le document.** « Le choix repose sur une mesure sous un plan […] : sur les mêmes triangles, il ramène le niveau de la pente relative sur 8 × 7 à celui du carré dont le trapèze est la troncature » (`.tex` l. 6950-6952) ; « un excès […] du même ordre que celui du carré sur les mêmes triangles » (l. 16999-17001) ; « d'un excès de l'ordre de celui du carré » (l. 17443) ; le constat « ne se transpose ni à d'autres paramètres ni à d'autres géométries, sauf un trapèze à colonne J − 1 dégénérée » (l. 16984-16986). L'ADR 0005 (25/11/2026, « Ce qui est établi », point 2) écrit : « V2 ramène le trapèze au carré. Sur 8 × 7, V2 est aligné sur le carré 8 × 8 des mêmes triangles dans les quatre cellules (K2b) ». Le protocole de #612 envisageait le cas : « Si V2 rend le 8 × 7 équivalent au carré, l'excès résiduel sous E est celui du carré » (`docs/revues/20261123-a2-creneau/actuary-1-protocole-612.md`, l. 190).
  - Rien de cela n'est faux. Mais le critère K2b ne pouvait pas échouer : les deux taux comparés estiment la même quantité, et leur différence (+ 0,008 contre + 0,0075 ; + 0,0175 contre + 0,0125) n'est que l'aléa de tirages non alignés.
- **Ce que cela change.** Aucun σ_USP, verdict ni p-value. Pour le dossier : des quatre appuis donnés au choix de la convention de simulation, le premier est une conséquence de ce choix et non un résultat ; le 8 × 7 n'est pas une géométrie mesurée à part. En contrepartie, le niveau de tous les tests d'un tel trapèze est exactement celui du carré, ce qui lui donne toutes les mesures faites sur le carré. Aucun test ne garde cette propriété.
- **Solutions.**
  1. *Maintenir.* Coût nul ; un relecteur externe qui refait la comparaison verra l'identité.
  2. *Écrire la propriété et la garder*, comme pour CV-7 : trois phrases du `.tex` (l. 6950, 16984 et 16999), une ligne d'annotation de l'ADR 0005 disant que K2b était acquis par construction, un cas de plus au test unitaire (la fonction de comparaison existante suffit, M1 l'emploie telle quelle). Un commit `tests:`, un passage borné de `docwriter`, un visa ; aucun résultat changé.
  3. *Annoter l'ADR 0005 seulement.* Le dossier de décision est juste, le document reste en retrait.
- **Avis du relecteur** : solution 2, dans une prochaine branche de documentation ; rien ne presse, et la décision du 25/11/2026 sur la convention n'est pas en cause, ses trois autres appuis étant des mesures.

## 3. Défauts mineurs

- **m-1** — `docs/latex/doc_tests_usp.tex:8662`. Le titre « Lignes que ce mécanisme ne touche pas à δ = 1 » dit plus que son texte. Ce qui est exact, c'est que la *statistique* garde sa loi. Le *niveau* de la ligne dépend aussi du classement par le régime de δ̂ et, pour une p-value de Monte-Carlo, d'une loi de référence qui mêle des réplications de tous les régimes, donc lit les volumes. Le texte le dit en une incise ; le titre gagnerait à dire « lignes dont la statistique garde sa loi ». M2 ne montre aucun effet sur trois lignes à p exacte ; rien n'est mesuré pour une ligne à p-value de Monte-Carlo.
- **m-2** — `docs/latex/doc_tests_usp.tex:8649` et `:8656`. Le R² est compté parmi les dix-huit lignes « dont le niveau n'est pas établi » alors qu'il n'a pas de p-value, donc pas de niveau ; le texte le note sans corriger le compte (dix-sept lignes à niveau, plus le R²).
- **m-3** — `docs/latex/doc_tests_usp.tex:6846`. Le niveau exact « dès que α(B+1) est entier » est suivi de « (Dwass, 1957 ; Hope, 1968) », alors que la notice de ces deux textes dit que la forme de p̂ et cette condition n'ont pas été relevées dans les pages lues de Dwass et que Hope n'a pas été relu. Le résultat est élémentaire (rang uniforme) ; c'est l'attribution qui reste, hors des 75 passages repris par #668.
- **m-4** — fiches sans renvoi à la réserve sur la réserve n° 1, alors que leur ligne peut porter un verdict ou que D-42 les vise : RESET (`docs/latex/doc_tests_usp.tex:11824`), Breusch-Pagan studentisé (`:12242`, en ECHEC sur le cas de référence `reserve1`), TOST (`:11354`), intervalle bootstrap de σ_USP (`:15375`). Un renvoi d'une ligne suffirait ; le siège unique de D-195 n'est pas en cause.
- **m-5** — `docs/latex/doc_tests_usp.tex:6979` et `:18099`. « Au plus de l'ordre de 10⁻¹² en valeur absolue (borne à l'observé, constat dans les réplications de trapèzes construits) » : aucun test ni script versionné ne mesure ce terme absolu, le test unitaire contrôlant un écart relatif (1e-11 et 1e-8). M3 donne 1e-14 environ sur un 8 × 6 construit : l'énoncé tient, sa preuve n'est pas dans le dépôt.

## 4. Questions pour un autre relecteur

- **`regulatory`** — D-38 et D-39 reposent sur la lecture de C(1)(a) et (b) et de C(2)(b), que je n'ai pas relue sur le texte. Tenir x̄ pour une constante dans la loi de Y_t (`docs/latex/doc_tests_usp.tex:4225`) est-il compatible avec C(5)(d)(ii), qui définit x̄ sur la série ? Pour moi oui, le calcul n'étant pas changé, mais la question est de texte.
- **`audit`** (étape 7) —
  - M3, cas construit extrême (dispersion des colonnes 0 à J − 2 réduite d'un facteur 1e-9) : la p de Monte-Carlo d'Alpha vaut `NA` sur le trapèze complet et 0,0100 sur le trapèze réduit. Le document annonce qu'elles peuvent différer dans ce cas ; le motif du `NA` est à lire (`mw_bootstrap()`, `engine_p_mc()`).
  - Code de D-52, D-62 et D-193 (`tests/unitaires/test_merz_wuthrich_trapeze.R:739`, `tests/outils_mesure_enveloppes.R:57`).
  - Si AR-2 est retenu : la fonction `tz_reduction()` du test accepte telle quelle un carré contre sa troncature (M1).
- **`app-review`** (étape 7) — D-61 : les deux bandes « 90 % » de même libellé à δ̂ intérieur, déjà portées par CV-16. Et, dans le cadre de CV-1 : en réserve n° 1, l'écran et le rapport figé affichent « exacte » et un verdict sur des lignes que le document dit non fondées, sans aucune mention ; seul le sous-titre de H4 nomme la factorisation séquentielle.
- **`architect`** — le constat hors périmètre de B5 sur le carré et le 8 × 7 (`actuary-1`, § 4, « critère de tri : aucun ») n'a pas été retrouvé sous « Constats mineurs écartés » (PR #683 non relue par moi). La pratique des 148 remplacements écrits puis validés par le même agent est la sienne à juger ; le § 1.4 dit ce que ce second regard couvre.

## 5. Retour

- **Statut** : `partiel`. Chaque décision du lot a son verdict ; manquent des lectures (§ 1.1 : fin de « Notations », deux tiers des diagnostics graphiques hors diff, notices non modifiées, trois rapports d'`actuary` et les rapports d'`audit` de B5, script de #667) et le contexte entier d'environ 120 des 148 remplacements (§ 1.4).
- **Résultat** : 37 décisions, 34 confirmées, 3 renvoyées (D-44 et D-45 à AR-1, D-49 à AR-2) ; 2 constats de version, tous deux « décision à reconfirmer », importance normale ; 5 défauts mineurs ; aucun défaut bloquant ni majeur.
- **Preuves**
  - *Vérifié* : mesures M1, M2 et M3 (scripts et sorties en annexe) ; comptes de D-41 ; calculs de D-53, D-66, D-70 et D-193 ; chiffres de #667 contre le relevé ; pièces citées avec leur ligne.
  - *Hypothèses* : conformité des « résultats classiques » de #668 à la littérature (connaissance du relecteur) ; indépendance des trois mesures du signalement 6 ; portée générale de l'identité d'AR-2, démontrée par lecture du code et constatée sur deux triangles.
  - *Non vérifié* : lecture du règlement ; niveau des lignes du moteur en réserve n° 1 (M2 est une mesure indicative, hors chaîne complète) ; p-values de Monte-Carlo du groupe (b) ; cas δ < 1 ; niveau des bandes sous le vrai modèle ; sources secondaires de #668 ; trois chiffres de #672 (§ 1.4).
- **Informations manquantes** : le corps de l'issue #676, absent de l'export (son contenu est lu à la feuille de route, l. 5363 et 5426).
- **Décisions non résolues** : AR-1 et AR-2, au mainteneur.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : validité à T = 8 qu'aucun résultat exact ni aucune simulation ne tranche (niveau des lignes de réserve n° 1 ; niveau des bandes sous le vrai modèle ; trapèze 8 × 5 dégénéré). Aucun changement de résultat. Aucun désaccord avec `audit` ni avec un ADR : AR-2 précise le statut d'un appui de l'ADR 0005 (25/11/2026) sans contester sa décision.
- **Constats hors périmètre** : le `NA` de M3 sur un triangle construit extrême (critère de l'ADR 0018 : aucun à ce stade ; à instruire par `audit`).
- **Prochaine action recommandée** : porter AR-1 et AR-2 à la séance ; si la solution 2 d'AR-1 est retenue, verser le protocole dans #676 avec le script M2 comme pilote.

## Annexe — mesures

Trois scripts écrits hors du dépôt, sous `/tmp/claude-0/s/677853716254/scratchpad/ar/`, reproduits ci-dessous avec leur sortie. Aucun n'écrit dans le dépôt. M2 fixe son nombre de séries par une mesure de durée (4 318 à la première exécution, 4 334 à celle dont la sortie est gardée, mêmes graines) : ses taux se rejouent à la troisième décimale près, non au bit près ; un script versé fixerait ce nombre.

### M1 — carré contre troncature, McNemar, catalogue, lignes de `reserve1`

```r
# Mesures courtes du relecteur AR (hors depot) : carre vs troncature, McNemar, catalogue, lignes de reserve1.
setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
t0 <- Sys.time()
cat("md5 moteur :", unname(tools::md5sum("R/engine.R")), "\n")
e <- environment(run_engine)
lire <- function(f) { df <- utils::read.csv(f); m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m) }
carre <- lire("tests/donnees/triangle_mw.csv")
ta <- matrix(c(357848, 352118, 290507, 310608, 443160, 396132, 440832, 359480, 376686, 344014,
  1124788, 1236139, 1292306, 1418858, 1136350, 1333217, 1288463, 1421128, 1363294, NA,
  1735330, 2170033, 2218525, 2195047, 2128333, 2180715, 2419861, 2864498, NA, NA,
  2218270, 3353322, 3235179, 3757447, 2897821, 2985752, 3483130, NA, NA, NA,
  2745596, 3799067, 3985995, 4029929, 3402672, 3691712, NA, NA, NA, NA,
  3319994, 4120063, 4132918, 4381982, 3873311, NA, NA, NA, NA, NA,
  3466336, 4647867, 4628910, 4588268, NA, NA, NA, NA, NA, NA,
  3606286, 4914039, 4909315, NA, NA, NA, NA, NA, NA, NA,
  3833515, 5339085, NA, NA, NA, NA, NA, NA, NA, NA,
  3901463, NA, NA, NA, NA, NA, NA, NA, NA, NA), 10, 10)
avec <- function(nom, f, expr) {
  o <- get(nom, envir = e, inherits = FALSE)
  environment(f) <- list2env(list(orig = o), parent = environment(f))
  on.exit(assign(nom, o, envir = e)); assign(nom, f, envir = e); expr
}
# Carre I = J contre sa troncature (derniere colonne retiree) ; tirages alignes :
# la troncature consomme apres chaque triangle complet le sample() de la colonne retiree.
comparer <- function(tri, B = 99L, seed = 20260831) {
  a <- mw_ajuster(tri); n_der <- a$I - a$J + 1L
  at <- mw_ajuster(tri[, seq_len(a$J), drop = FALSE])
  b <- mw_bootstrap(a, B = B, seed = seed)
  bt <- avec(".mw_simuler_triangle_etat", function(aj, res_pool) {
    r <- orig(aj, res_pool); if (isTRUE(r$complet)) sample(res_pool, n_der, replace = TRUE); r
  }, mw_bootstrap(at, B = B, seed = seed))
  bt_non <- mw_bootstrap(at, B = B, seed = seed)   # sans alignement
  cles <- names(MW_CATALOGUE_MC)
  x <- mw_tests(a, b); y <- mw_tests(at, bt)
  champ <- function(ts, nm) lapply(ts, `[[`, nm)
  ch <- c("famille", "test", "type", "p_mc", "p_retenue", "nature_p", "verdict", "stat", "p_exacte", "p_min")
  cat(sprintf("  I = %d, J = %d (carre : %s) ; troncature J = %d ; n_der = %d ; B = %d\n", a$I, a$J, a$I == a$J, at$J, n_der, B))
  cat("  stats_obs identical :", identical(unlist(b$stats_obs), unlist(bt$stats_obs)),
      "| stats_boot identical :", identical(b$stats_boot, bt$stats_boot),
      "| p_mc identical :", identical(b$p_mc, bt$p_mc), "\n")
  cat("  sans alignement, stats_boot identical :", identical(b$stats_boot, bt_non$stats_boot), "\n")
  cat("  lignes mw_tests :", length(x), length(y), "; champs identiques :",
      paste(ch, vapply(ch, function(nm) identical(champ(x, nm), champ(y, nm)), logical(1)), sep = "=", collapse = " "), "\n")
  dif <- which(!vapply(seq_along(x), function(i) identical(x[[i]]$estim, y[[i]]$estim), logical(1)))
  cat("  lignes dont estim differe :", paste(vapply(x[dif], `[[`, "", "test"), collapse = " | "), "\n")
  cat("  sigma_boot identical :", identical(b$sigma_boot, bt$sigma_boot), "\n")
}
cat("== (a) carre de controle 8 x 8 contre 8 x 7 ==\n"); comparer(carre)
cat("== (a') Taylor-Ashe 10 x 10 contre 10 x 9 ==\n"); comparer(ta)
cat("== (a'') temoin negatif : 8 x 7 contre 8 x 6 (colonne non degeneree) ==\n"); comparer(carre[, 1:7])

cat("== (b) puissance du test exact de McNemar, 300 paires, 0,10 contre 0,18, decisions independantes ==\n")
pm <- function(n, p0, p1, alpha = 0.05) {
  p10 <- p1 * (1 - p0); p01 <- p0 * (1 - p1); pd <- p10 + p01
  tot <- 0
  for (m in 0:n) { pmn <- dbinom(m, n, pd); if (pmn < 1e-14 || m == 0) next
    k <- 0:m; pv <- vapply(k, function(kk) binom.test(kk, m, 0.5)$p.value, 0)
    tot <- tot + pmn * sum(dbinom(k, m, p10 / pd)[pv < alpha]) }
  tot
}
cat(sprintf("  puissance (p < 0,05) : %.4f ; ecart 0,08 a partir de 0,05 (0,05 contre 0,13) : %.4f\n", pm(300, 0.10, 0.18), pm(300, 0.05, 0.13)))

cat("== (c) catalogue lognormal ==\n")
cat("  entrees :", length(USP_CATALOGUE_MC), "\n  ", paste(names(USP_CATALOGUE_MC), collapse = " "), "\n")
cat("== (d) reference reserve1 ==\n")
r <- readRDS("tests/reference/reserve1.rds")
cat("  classe :", class(r), "; noms :", paste(head(names(r), 30), collapse = " "), "\n")
tt <- if (!is.null(r$tests)) r$tests else r$res$tests
cat("  lignes :", length(tt), "; delta :", format(r$fit$delta), "\n")
ty <- vapply(tt, function(l) as.character(l$type), ""); ve <- vapply(tt, function(l) as.character(l$verdict), ""); na <- vapply(tt, function(l) as.character(l$nature_p), "")
print(table(ty)); print(table(ve))
ix <- grep("exacte", na); for (i in ix) cat(sprintf("   [%d] %s | %s | %s | %s\n", i, tt[[i]]$test, ty[i], ve[i], na[i]))
cat("duree :", format(Sys.time() - t0), "\n")
```

Sortie :

```
md5 moteur : 028bd6e01248871ea0463f594504b4e1 
== (a) carre de controle 8 x 8 contre 8 x 7 ==
  I = 7, J = 7 (carre : TRUE) ; troncature J = 6 ; n_der = 1 ; B = 99
  stats_obs identical : TRUE | stats_boot identical : TRUE | p_mc identical : TRUE 
  sans alignement, stats_boot identical : FALSE 
  lignes mw_tests : 25 25 ; champs identiques : famille=TRUE test=TRUE type=TRUE p_mc=TRUE p_retenue=TRUE nature_p=TRUE verdict=TRUE stat=TRUE p_exacte=TRUE p_min=TRUE 
  lignes dont estim differe : Extrapolation de sigma pour la derniere annee de developpement | Part de la reserve portee par la derniere annee d'accident 
  sigma_boot identical : FALSE 
== (a') Taylor-Ashe 10 x 10 contre 10 x 9 ==
  I = 9, J = 9 (carre : TRUE) ; troncature J = 8 ; n_der = 1 ; B = 99
  stats_obs identical : TRUE | stats_boot identical : TRUE | p_mc identical : TRUE 
  sans alignement, stats_boot identical : FALSE 
  lignes mw_tests : 25 25 ; champs identiques : famille=TRUE test=TRUE type=TRUE p_mc=TRUE p_retenue=TRUE nature_p=TRUE verdict=TRUE stat=TRUE p_exacte=TRUE p_min=TRUE 
  lignes dont estim differe : Extrapolation de sigma pour la derniere annee de developpement | Part de la reserve portee par la derniere annee d'accident 
  sigma_boot identical : FALSE 
== (a'') temoin negatif : 8 x 7 contre 8 x 6 (colonne non degeneree) ==
  I = 7, J = 6 (carre : FALSE) ; troncature J = 5 ; n_der = 2 ; B = 99
  stats_obs identical : FALSE | stats_boot identical : FALSE | p_mc identical : FALSE 
  sans alignement, stats_boot identical : FALSE 
  lignes mw_tests : 25 25 ; champs identiques : famille=TRUE test=TRUE type=TRUE p_mc=FALSE p_retenue=FALSE nature_p=TRUE verdict=FALSE stat=FALSE p_exacte=TRUE p_min=FALSE 
  lignes dont estim differe : Absence de tendance des facteurs avec le cumul, a colonne donnee | Variance unitaire des residus de Mack | Test des suites sur les residus de Mack | Extrapolation de sigma pour la derniere annee de developpement | Part de la reserve portee par la derniere annee d'accident 
  sigma_boot identical : FALSE 
== (b) puissance du test exact de McNemar, 300 paires, 0,10 contre 0,18, decisions independantes ==
  puissance (p < 0,05) : 0.7785 ; ecart 0,08 a partir de 0,05 (0,05 contre 0,13) : 0.9204
== (c) catalogue lognormal ==
  entrees : 32 
   AD CvM KS SW SF JB DW supF CUSUM Grubbs Lillie Intercept RESET BP BP79 White GQ BF Smirnov LB2 Runs MK SpearVol SpearTps DAgo CoxStuart DWr Runsr supFr CUSUMr Grubbsr Bartels 
== (d) reference reserve1 ==
  classe : usp_engine ; noms : ok donnees validation controles statistiques_descriptives ajustement tests bootstrap ic_bootstrap ic_bootstrap_restreint jackknife profil lr_delta calibration candidats parametre_final plots_data metadata ic_bootstrap_basic_log 
  lignes : 54 ; delta : NULL 
ty
    diagnostic non applicable           test 
            35              1             18 
ve
ALERTE  ECHEC   INFO     OK 
     1      1     36     16 
   [3] Test de Pitman sur la pente (lien positif pertes / volume) | test | ALERTE | exacte par permutation (H0 : y independant de x, hors modele reglementaire)
   [8] Independance ratio S/P vs volume | test | OK | exacte
   [10] Tendance monotone du ratio S/P | test | OK | exacte
   [28] Autocorrelation d'ordre 1 (Durbin-Watson) | test | OK | exacte
   [30] Test des suites (aleatoire des signes) | test | OK | exacte
duree : 22.81923 secs 
```

### M2 — taux de rejet sachant δ̂ = 1, volumes prédéterminés contre volumes découplés

```r
# Mesure indicative du relecteur AR (hors depot, hors moteur complet) : a delta = 1, sous la
# factorisation sequentielle, le taux de rejet SACHANT delta estime = 1 est-il le meme quand les
# volumes sont predetermines (x_{t+1} depend de y_t) et quand ils en sont independants ?
# Dynamique choisie par le relecteur : x_1 = 100 ; x_{t+1} = lambda y_t + (1 - lambda) 100 exp(tau eta_t - tau^2/2).
# Monde "predetermine" : y_t = x_t r_t. Monde "decouple" : memes volumes (construits avec r), pertes y_t = x_t r'_t,
# r' copie independante de r : volumes de meme loi, independants des ratios testes (volumes fixes en moyenne).
setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
cat("md5 moteur :", unname(tools::md5sum("R/engine.R")), "\n")
Tn <- 8L; sig <- 0.10; psi <- log1p(sig^2); tau <- 0.10; alpha <- 0.10
un <- function(x, r) {
  y <- x * r
  f <- try(usp_ajuster_rapide(x, y, 0.5, log(sig)), silent = TRUE)
  if (inherits(f, "try-error")) return(rep(NA_real_, 6))
  reg <- usp_regime(f$delta, x)
  bord1 <- isTRUE(reg$pi_constant); bord0 <- isTRUE(reg$delta_au_bord) && !bord1
  lr <- log(r)
  c(bord1, bord0,
    mk_p_exacte(r, plancher = 0), dw_p_exacte(lr),
    suppressWarnings(stats::cor.test(r, seq_len(Tn), method = "spearman", exact = TRUE)$p.value),
    suppressWarnings(stats::cor.test(r, x, method = "spearman", exact = TRUE)$p.value))
}
simuler <- function(N, lambda, seed) {
  set.seed(seed)
  P <- matrix(NA_real_, N, 6); D <- matrix(NA_real_, N, 6)
  for (n in seq_len(N)) {
    r <- exp(rnorm(Tn, -psi / 2, sqrt(psi))); rp <- exp(rnorm(Tn, -psi / 2, sqrt(psi)))
    eta <- rnorm(Tn - 1L)
    x <- numeric(Tn); x[1] <- 100
    for (t in 1:(Tn - 1L)) x[t + 1L] <- lambda * x[t] * r[t] + (1 - lambda) * 100 * exp(tau * eta[t] - tau^2 / 2)
    P[n, ] <- un(x, r); D[n, ] <- un(x, rp)
  }
  list(P = P, D = D)
}
resumer <- function(M, nom) {
  M <- M[stats::complete.cases(M[, 1:2]), , drop = FALSE]
  b1 <- M[, 1] == 1; nb <- sum(b1)
  tx <- function(v, s) { k <- sum(v[s] < alpha, na.rm = TRUE); n <- sum(s & !is.na(v)); ci <- stats::binom.test(k, n)$conf.int
    sprintf("%.4f [%.4f ; %.4f]", k / n, ci[1], ci[2]) }
  cat(sprintf("  %-12s N = %d ; part delta_est = 1 : %.3f ; bord 0 : %.3f\n", nom, nrow(M), mean(b1), mean(M[, 2] == 1)))
  for (j in 3:6) cat(sprintf("     %-22s sachant delta_est = 1 (n = %d) : %s | tous regimes : %s\n",
      c("Mann-Kendall", "Durbin-Watson", "Spearman ratio/temps", "Spearman ratio/volume")[j - 2], nb, tx(M[, j], b1), tx(M[, j], rep(TRUE, nrow(M)))))
  invisible(M)
}
t0 <- Sys.time(); invisible(simuler(60L, 0.85, 1L)); dt <- as.numeric(Sys.time() - t0, units = "secs") / 60
N <- max(1000L, min(6000L, as.integer(floor(80 / (2 * dt)))))
cat(sprintf("duree par serie (deux ajustements) : %.4f s ; N par lambda = %d\n", dt, N))
for (lam in c(0.85, 0.60)) {
  s <- simuler(N, lam, 4640000L + as.integer(100 * lam))
  cat(sprintf("== lambda = %.2f, sigma = %.2f, tau = %.2f, T = 8, seuil 0,10, p < alpha ==\n", lam, sig, tau))
  Pm <- resumer(s$P, "predetermine"); Dm <- resumer(s$D, "decouple")
  # ecart apparie impossible (regimes differents) : test de deux proportions sur le taux conditionnel
  for (j in 3:6) {
    a <- Pm[Pm[, 1] == 1, j]; b <- Dm[Dm[, 1] == 1, j]
    pt <- stats::prop.test(c(sum(a < alpha, na.rm = TRUE), sum(b < alpha, na.rm = TRUE)), c(sum(!is.na(a)), sum(!is.na(b))))
    cat(sprintf("     ecart conditionnel %-22s : %+.4f, IC 95 %% [%+.4f ; %+.4f], p = %.4f\n",
        c("Mann-Kendall", "Durbin-Watson", "Spearman ratio/temps", "Spearman ratio/volume")[j - 2], diff(rev(pt$estimate)), pt$conf.int[1], pt$conf.int[2], pt$p.value))
  }
}
cat("duree totale :", format(Sys.time() - t0), "\n")
```

Sortie :

```
md5 moteur : 028bd6e01248871ea0463f594504b4e1 
duree par serie (deux ajustements) : 0.0092 s ; N par lambda = 4334
== lambda = 0.85, sigma = 0.10, tau = 0.10, T = 8, seuil 0,10, p < alpha ==
  predetermine N = 4334 ; part delta_est = 1 : 0.535 ; bord 0 : 0.437
     Mann-Kendall           sachant delta_est = 1 (n = 2319) : 0.0673 [0.0574 ; 0.0782] | tous regimes : 0.0667 [0.0594 ; 0.0745]
     Durbin-Watson          sachant delta_est = 1 (n = 2319) : 0.1009 [0.0889 ; 0.1139] | tous regimes : 0.1045 [0.0956 ; 0.1140]
     Spearman ratio/temps   sachant delta_est = 1 (n = 2319) : 0.1095 [0.0971 ; 0.1230] | tous regimes : 0.1041 [0.0951 ; 0.1135]
     Spearman ratio/volume  sachant delta_est = 1 (n = 2319) : 0.1871 [0.1715 ; 0.2036] | tous regimes : 0.1707 [0.1596 ; 0.1823]
  decouple     N = 4334 ; part delta_est = 1 : 0.509 ; bord 0 : 0.454
     Mann-Kendall           sachant delta_est = 1 (n = 2205) : 0.0644 [0.0545 ; 0.0755] | tous regimes : 0.0605 [0.0535 ; 0.0680]
     Durbin-Watson          sachant delta_est = 1 (n = 2205) : 0.1020 [0.0897 ; 0.1154] | tous regimes : 0.0994 [0.0907 ; 0.1087]
     Spearman ratio/temps   sachant delta_est = 1 (n = 2205) : 0.1007 [0.0884 ; 0.1140] | tous regimes : 0.0937 [0.0852 ; 0.1027]
     Spearman ratio/volume  sachant delta_est = 1 (n = 2205) : 0.0880 [0.0765 ; 0.1006] | tous regimes : 0.0964 [0.0878 ; 0.1056]
     ecart conditionnel Mann-Kendall           : +0.0029, IC 95 % [-0.0120 ; +0.0178], p = 0.7420
     ecart conditionnel Durbin-Watson          : -0.0011, IC 95 % [-0.0192 ; +0.0169], p = 0.9385
     ecart conditionnel Spearman ratio/temps   : +0.0088, IC 95 % [-0.0095 ; +0.0272], p = 0.3569
     ecart conditionnel Spearman ratio/volume  : +0.0992, IC 95 % [+0.0789 ; +0.1194], p = 0.0000
== lambda = 0.60, sigma = 0.10, tau = 0.10, T = 8, seuil 0,10, p < alpha ==
  predetermine N = 4334 ; part delta_est = 1 : 0.513 ; bord 0 : 0.463
     Mann-Kendall           sachant delta_est = 1 (n = 2225) : 0.0643 [0.0544 ; 0.0753] | tous regimes : 0.0653 [0.0581 ; 0.0731]
     Durbin-Watson          sachant delta_est = 1 (n = 2225) : 0.0953 [0.0834 ; 0.1082] | tous regimes : 0.1013 [0.0925 ; 0.1107]
     Spearman ratio/temps   sachant delta_est = 1 (n = 2225) : 0.0903 [0.0787 ; 0.1030] | tous regimes : 0.0946 [0.0860 ; 0.1037]
     Spearman ratio/volume  sachant delta_est = 1 (n = 2225) : 0.1119 [0.0991 ; 0.1257] | tous regimes : 0.1075 [0.0985 ; 0.1171]
  decouple     N = 4334 ; part delta_est = 1 : 0.501 ; bord 0 : 0.473
     Mann-Kendall           sachant delta_est = 1 (n = 2172) : 0.0589 [0.0494 ; 0.0697] | tous regimes : 0.0593 [0.0525 ; 0.0667]
     Durbin-Watson          sachant delta_est = 1 (n = 2172) : 0.1041 [0.0915 ; 0.1177] | tous regimes : 0.1052 [0.0962 ; 0.1147]
     Spearman ratio/temps   sachant delta_est = 1 (n = 2172) : 0.0935 [0.0815 ; 0.1065] | tous regimes : 0.0967 [0.0880 ; 0.1059]
     Spearman ratio/volume  sachant delta_est = 1 (n = 2172) : 0.0847 [0.0733 ; 0.0972] | tous regimes : 0.0930 [0.0845 ; 0.1020]
     ecart conditionnel Mann-Kendall           : +0.0053, IC 95 % [-0.0093 ; +0.0200], p = 0.5009
     ecart conditionnel Durbin-Watson          : -0.0088, IC 95 % [-0.0269 ; +0.0094], p = 0.3573
     ecart conditionnel Spearman ratio/temps   : -0.0031, IC 95 % [-0.0207 ; +0.0144], p = 0.7592
     ecart conditionnel Spearman ratio/volume  : +0.0272, IC 95 % [+0.0092 ; +0.0452], p = 0.0029
duree totale : 54.20469 secs 
```

### M3 — terme additif de la famille α sur un trapèze à colonne J − 1 dégénérée

```r
# Mesure courte du relecteur AR : terme additif de la famille alpha sur un trapeze a colonne J-1
# degeneree a la tolerance (D-50), a l'observe et dans les replications, selon la dispersion des autres colonnes.
setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
e <- environment(run_engine)
lire <- function(f) { df <- utils::read.csv(f); m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m) }
carre <- lire("tests/donnees/triangle_mw.csv")
avec <- function(nom, f, expr) { o <- get(nom, envir = e, inherits = FALSE)
  environment(f) <- list2env(list(orig = o), parent = environment(f)); on.exit(assign(nom, o, envir = e)); assign(nom, f, envir = e); expr }
derniere <- function(tri, facteurs) { J <- ncol(tri) - 1L; i <- seq_along(facteurs); tri[i, J + 1L] <- facteurs * tri[i, J]; tri }
mesurer <- function(tri, nom, B = 199L, seed = 20260831) {
  a <- mw_ajuster(tri); n_der <- a$I - a$J + 1L
  at <- mw_ajuster(tri[, seq_len(a$J), drop = FALSE])
  b <- mw_bootstrap(a, B = B, seed = seed)
  bt <- avec(".mw_simuler_triangle_etat", function(aj, res_pool) { r <- orig(aj, res_pool)
    if (isTRUE(r$complet)) sample(res_pool, n_der, replace = TRUE); r }, mw_bootstrap(at, B = B, seed = seed))
  nj <- a$I - 0:(a$J - 1L); nj <- nj[nj >= 3L]; fact <- (sum(nj) - if (n_der >= 3L) n_der else 0) / sum(nj)
  A <- b$stats_boot[, "Alpha"]; At <- bt$stats_boot[, "Alpha"]
  terme <- A / fact - At; t_obs <- b$stats_obs[["Alpha"]] / fact - bt$stats_obs[["Alpha"]]
  ecart_min_obs <- min(abs(At - bt$stats_obs[["Alpha"]])); ecart_min_rep <- min(diff(sort(At)))
  cat(sprintf("%-34s degeneree=%s fact=%.4f | Alpha reduit obs=%.3e | terme obs=%.2e | terme repl. min=%.2e max=%.2e | rel. max=%.1e | ecart min repl.-obs=%.1e, entre repl.=%.1e | p_mc %s (%.4f / %.4f)\n",
      nom, .mw_colonne_degeneree(a, a$J - 1L), fact, bt$stats_obs[["Alpha"]], t_obs, min(terme), max(terme), max(abs(terme) / At),
      ecart_min_obs, ecart_min_rep, identical(b$p_mc[["Alpha"]], bt$p_mc[["Alpha"]]), b$p_mc[["Alpha"]], bt$p_mc[["Alpha"]]))
}
t86 <- carre[, 1:6]
mesurer(derniere(t86, c(2, 2, 2)), "8x6 exact")
mesurer(derniere(t86, 2 * (1 + c(-0.9, 0, 0.9) * 1e-12)), "8x6 a la tolerance")
# autres colonnes peu dispersees : on resserre les facteurs individuels des colonnes 0 a J-2 autour de f_j (facteur k)
resserrer <- function(tri, k) { J <- ncol(tri) - 1L; I <- nrow(tri) - 1L; out <- tri
  for (j in 1:(J - 1L)) { n <- I - (j - 1L); Fi <- tri[1:n, j + 1L] / tri[1:n, j]; fbar <- sum(tri[1:n, j + 1L]) / sum(tri[1:n, j])
    out[1:n, j + 1L] <- out[1:n, j] * (fbar + k * (Fi - fbar)) }
  out }
for (k in c(1e-3, 1e-6, 1e-9)) {
  tr <- try(mesurer(derniere(resserrer(t86, k), 2 * (1 + c(-0.9, 0, 0.9) * 1e-12)), sprintf("8x6 tolerance, dispersion x %g", k)), silent = TRUE)
  if (inherits(tr, "try-error")) cat("dispersion x", k, ": erreur :", conditionMessage(attr(tr, "condition")), "\n")
}
```

Sortie :

```
8x6 exact                          degeneree=TRUE fact=0.8800 | Alpha reduit obs=1.227e-03 | terme obs=-2.17e-19 | terme repl. min=-2.17e-19 max=2.17e-19 | rel. max=2.2e-16 | ecart min repl.-obs=1.5e-05, entre repl.=1.5e-08 | p_mc TRUE (0.0100 / 0.0100)
8x6 a la tolerance                 degeneree=TRUE fact=0.8800 | Alpha reduit obs=1.227e-03 | terme obs=9.72e-15 | terme repl. min=0.00e+00 max=1.70e-14 | rel. max=5.0e-11 | ecart min repl.-obs=1.5e-05, entre repl.=1.5e-08 | p_mc TRUE (0.0100 / 0.0100)
8x6 tolerance, dispersion x 0.001  degeneree=TRUE fact=0.8800 | Alpha reduit obs=1.095e-06 | terme obs=6.00e-15 | terme repl. min=-5.29e-23 max=9.14e-15 | rel. max=3.1e-08 | ecart min repl.-obs=2.0e-08, entre repl.=2.5e-11 | p_mc TRUE (0.0100 / 0.0100)
8x6 tolerance, dispersion x 1e-06  degeneree=TRUE fact=0.8800 | Alpha reduit obs=1.095e-09 | terme obs=5.96e-15 | terme repl. min=3.03e-17 max=9.17e-15 | rel. max=3.1e-05 | ecart min repl.-obs=2.0e-11, entre repl.=1.5e-14 | p_mc TRUE (0.0100 / 0.0100)
8x6 tolerance, dispersion x 1e-09  degeneree=TRUE fact=0.8800 | Alpha reduit obs=1.095e-12 | terme obs=6.00e-15 | terme repl. min=3.03e-17 max=9.14e-15 | rel. max=3.1e-02 | ecart min repl.-obs=2.0e-14, entre repl.=6.7e-18 | p_mc FALSE (NA / 0.0100)
```
