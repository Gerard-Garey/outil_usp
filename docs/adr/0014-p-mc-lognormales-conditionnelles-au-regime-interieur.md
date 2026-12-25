---
status: accepted
date: 2026-10-10
---

# Les p-values Monte-Carlo de la méthode lognormale visent la calibration conditionnelle au régime de δ̂ quand δ̂ est intérieur, et restent la p marginale du moteur quand δ̂ est au bord (variante hybride V3h)

## Contexte

**Constat de départ.** La p-value Monte-Carlo des 34 statistiques d'`USP_CATALOGUE_MC` (V1 dans la suite) est calculée par `.mc_p_values()` / `engine_p_mc()` sur les 999 tirages de `usp_bootstrap()`, sans tenir compte du régime de δ̂ (bord 0, intérieur, bord 1 au sens de `TOL_DELTA_BORD`, `usp_regime()`). La calibration des p-values Monte-Carlo à T = 8 (#166, rejouée par #221 : `docs/tableaux/20261008-issue166-calibration-J{1,2}.md`, T1 bis) a localisé un conservatisme au régime δ̂* intérieur ; #175 l'a mesuré (`docs/tableaux/20261009-issue175-conservatisme-interieur.md`) : à α = 0,10, au régime intérieur de J2 (464 réplications sur 2 000), les huit statistiques de F_8 (BP, BP79, GQ, BF, Grubbs, Grubbsr, DAgo, JB) rejettent de 0 à 0,028 (JB). #175 a conclu à « proposer une évolution » sous sept réserves (R1 à R7) : variante δ fixé abandonnée, variante conditionnelle au régime prometteuse mais mesurée en partie de façon tautologique, p absente dans 69 réplications intérieures sur 75 de J1, verdict du jeu observé J2 changé (GQ). La question « faut-il changer la p_mc du moteur ? » a été confiée à la mesure #229.

**Ce qu'apporte la théorie, et ce qu'elle n'apporte pas** (consultation « théorie » d'`actuary-approfondi`, modèle Fable, 09/10/2026, #229 commentaire `6082311976` ; scripts non versionnés) :
- à l'intérieur, la condition de Kuhn-Tucker rive en partie la régression de z² sur un contraste en x (même famille de cas que MeanZ et VarZ, ADR 0001, atténuée) : V1, calibrée sur la loi **marginale**, admet des sous-ensembles reconnaissables au sens de Buehler (1959) ; le conservatisme n'est pas une erreur de plug-in du bootstrap mais l'écart entre la loi conditionnelle au régime et la loi marginale ;
- le régime **n'est pas ancillaire** (P(bord 0 | δ₀) de 0,63 à 0,31) ; seule P(intérieur) l'est presque. Cox (1958) et Buehler (1959) fondent le principe d'un test conditionnel, sans le justifier ici ; le prépivotage (Beran, 1988) et le double bootstrap calibrent le niveau marginal ; les tests conditionnels exacts (Fithian, Sun et Taylor ; Lee et al., 2016) supposent des familles exponentielles ou gaussiennes, hors de ce modèle ;
- **rien n'est établi à T = 8.**

**Mesure #229** (branche `claude/mesure-p-conditionnelle`, PR #238). Pièces :
- spécification et annotations datées (critère C1 à C5, profils D1 à D5, lectures L0 à L20, décisions A1 et A2) : `docs/specifications/229-p-conditionnelle-regime.md` ;
- grille semi-analytique : `docs/tableaux/20261009-issue229-grille.md` (pièce de A2) et `docs/tableaux/20261010-issue229-grille.md` (relancée avec le scénario A4), valeurs brutes `-grille-brut.tsv` ;
- partie régime (T0 à T3 sur J1, J2, J3, R = 2 000) : `docs/tableaux/20261010-issue229-p-conditionnelle-regime.md` et `-brut.tsv` (`1c14760`) ;
- partie puissance (six scénarios sur le modèle ajusté de J2, R = 1 000) : `docs/tableaux/20261010-issue229-p-conditionnelle-puissance.md` (`042aee2`) et `-brut.tsv` ;
- journaux : `docs/tableaux/20261010-issue229-journal-mesure.md`, `20261010-issue229-journal-combinaison-puissance.md` ; valeurs brutes et journaux versionnés en `3fda31a` (Q-A3-6) ;
- exécution : 48 tranches au commit mesuré `fee9968`, toutes « INTEGRITE OK », aucune réplication en erreur ; lecture d'`actuary` : #229, commentaire « Point d'arrêt A3 » (`6096322624`).

Variantes mesurées sur les mêmes réplications : **V1** (moteur) ; **V3a** (les tirages de V1 dont δ̂** est dans le régime de δ̂*, B effectif variable) ; **V3b** (V3a complétée, sur un flux distinct, jusqu'à 999 tirages retenus dans le régime ou 25 000 tirages au total) ; **V3h** (V3b si δ̂* est intérieur, V1 sinon).

**Résultats** (constats de simulation à T = 8, sous les modèles ajustés à J1 et J2 et sous le plan synthétique J3 ; pas des résultats établis) :
- **Profils mécaniques** (tableau de la partie puissance, « Profils ») : V3b **D3**, V3a **D3**, **V3h D1** (C1, C2, C3 et C4 remplies : la variante domine V1 quelle que soit la cible).
- **Intérieur** : V1 n'y rejette presque jamais sur F_8 (J2 : BP 0 sur 464). V3b, et donc V3h, corrige : C2a remplie avec 7 statistiques sur 5 requises sur J2 (BP, BP79, GQ, BF, Grubbs, DAgo, JB ; n = 464) et 4 sur 4 sur J3 (BP, BP79, GQ, BF ; n = 1 125, m₃ = 4).
- **Bords** : V1 y est proche du nominal (moyenne de F_8 entre 0,099 et 0,101 sur J2 et J3) ; V3b y devient conservatrice (0,071 à 0,083) et perd de la puissance : C4a de V3b en défaut, 52 pertes significatives (V3a : 53).
- **V3h** : aucune perte de puissance significative (C4a remplie) ; gains intérieurs significatifs dans 5 scénarios sur 6 (par exemple, scénario C4, contamination λ = 4 : puissance de Grubbs à l'intérieur de 0,194 sous V1 à 0,537 sous V3h). Pour la famille H (hétéroscédasticité), le gain intérieur est une restauration de la taille ; pour les familles C (contamination) et A (asymétrie), c'est un gain de puissance.
- **Marge de C1** : C1 de V3h est remplie **à une réponse près** : sur J3, BP à α = 0,05 donne 120 rejets sur 2 000 (0,0600, IC de Clopper-Pearson [0,0500 ; 0,0713], borne basse 0,049993 < α ; McNemar contre V1 69 / 0). Un rejet de plus aurait porté la borne basse au-dessus de α (0,050452 à 121 rejets, `qbeta(0.025, 121, 1880)`, recalculé par `architect`) et fait échouer C1b. Les marges sont d'une réponse pour V3a et de trois pour V3b.
- **Multiplicité (T2, sous H0)** : la part des réplications avec au moins une ligne en ECHEC passe, avec V3h, de 0,4835 à 0,5050 sur J2 et de 0,4425 à 0,5005 sur J3.
- **Témoins (C5)** : trois témoins de F_T, supposés indépendants du régime, sont significatifs sur J3 à α = 0,10 (AD 27 / 7, Intercept 58 / 18, Smirnov 13 / 0, après Holm) ; tous « expliqués » au sens de L15 (signe et ampleur prédits par la grille à e* près). La lecture d'A3 n'est pas suspendue, mais la partition F_T / F_R, fondée sur une indépendance au régime observée par simulation, **ne tient pas sur J3** pour ces trois statistiques.
- **V3a** : sur l'intérieur de J1 (hors critère, q faible), sa p est absente dans 69 réplications sur 75 (B effectif sous `B_MIN_DEGENERESCENCE`) : V3a est inutilisable quand la probabilité du régime intérieur est faible.
- **Coût de V3b à l'intérieur** (T3) : J2, 4 613 tirages en moyenne (maximum 5 459) pour 999 retenus ; J3, 2 103 (maximum 2 965) ; J1, hors critère, B_max = 25 000 atteint dans 35 réplications intérieures sur 75, sans p absente.
- **Jeux observés** : J2 (δ̂ = 0,663991, intérieur), p de GQ de 0,268 (V1) à 0,018 (V3b, 4 490 tirages, 999 retenus) : **le verdict change** ; J1 (δ̂ = 1, bord) : inchangé sous V3h, qui y reprend V1.

**Statut de V3h.** La p de V3h est une **p-value Monte-Carlo** : loi nulle simulée à paramètres estimés, erreur fonction de B (ADR 0002 : elle n'est pas exacte). L'arrêt adaptatif de V3b n'introduit pas de biais par rapport à un test de Monte-Carlo à B effectif fixé : conditionnellement au B effectif, les statistiques retenues sont i.i.d. sous la loi conditionnelle au régime (argument élémentaire de la spécification, § 5, sans référence). Que V3h soit « calibrée conditionnellement » à T = 8 est un **constat de simulation** sur trois jeux, non un résultat théorique.

## Décision

Arrêtée par le mainteneur le 10/10/2026 au point d'arrêt A3, en suivant les recommandations d'`actuary` (#229, commentaires `6096322624` et `6096356318`) :

1. **Cible** (Q-A3-1 (a), Q-A3-7) : la p-value Monte-Carlo d'une statistique d'`USP_CATALOGUE_MC` vise la **calibration conditionnelle au régime de δ̂** quand δ̂ observé est **intérieur**, et la **calibration marginale** du moteur actuel (V1) quand δ̂ est **au bord** (bord 0 ou bord 1). C'est la variante hybride **V3h**.
2. **Composition** (Q-A3-3 (a)), telle que mesurée : à l'intérieur, V3b — tirages du bootstrap dont δ̂** est intérieur, complétés par des tirages supplémentaires sur un flux distinct jusqu'à **B_cible = 999** retenus ou **B_max = 25 000** tirages au total (999 de V1 compris) ; au bord, V1 inchangée. Tout écart à cette composition (autre B_cible, autre B_max, V3a à l'intérieur) rouvre la décision.
3. **V3b et V3a écartées comme variantes autonomes** (Q-A3-2 (a)) : V3b (profil D3) est conservatrice aux bords et y perd de la puissance (52 pertes significatives) ; V3a (D3) a les mêmes pertes et devient inutilisable quand la probabilité du régime intérieur est faible (p absente dans 69 réplications intérieures sur 75 de J1). Aucune n'est conservée en option du moteur.
4. **Périmètre** (Q-A3-4 (a)) : toute la branche lognormale, `premium` (et ses variantes) et `reserve1`. L'extension à `reserve1` est une **hypothèse** : la mesure porte sur des modèles de primes (J1, J2) et un plan synthétique (J3). La méthode Merz-Wüthrich n'est pas concernée.
5. **Changements de verdict** (Q-A3-5 (b)) : approuvés **au cas par cas** par le tableau avant / après de l'implémentation (skill `verifier-reproductibilite`), dont GQ sur J2 observé (0,268 → 0,018). Aucune approbation de principe.
6. **Hausse de multiplicité consignée** : avec V3h, la part des réplications à au moins un ECHEC sous H0 monte (J2 : 0,4835 → 0,5050 ; J3 : 0,4425 → 0,5005). Elle est le prix d'un niveau rétabli à l'intérieur, non une distorsion créée (C1 et C2b remplies), et la documentation la restitue.
7. **Mise en œuvre hors de la branche de mesure** (point d'arrêt A4) : par une **issue nouvelle**, circuit 1, créée sur accord du mainteneur. La branche `claude/mesure-p-conditionnelle` ne modifie pas la p_mc du moteur.

## Options écartées

- **V1 conservée et documentée** (Q-A3-1 (c)) : V1 ne rejette presque jamais à l'intérieur (J2 : BP 0 sur 464) et V3h la domine sur les quatre conditions mesurées (D1).
- **V3h subordonnée à une mesure de confirmation de C1** (Q-A3-1 (b)) : non retenue ; la marge d'une réponse est consignée (Contexte) et documentée, et le tableau avant / après de l'implémentation reste soumis au visa.
- **V3b seule, V3a seule, ou l'une d'elles en option du moteur** (Q-A3-2 (b), Q-A3-3 (b)) : voir Décision, point 3.
- **Variante δ fixé** (#175) : aucune statistique corrigée, GQ et JB aggravés.
- **Prépivotage (Beran, 1988) et double bootstrap** : ils calibrent le niveau marginal et ne corrigeraient pas l'écart conditionnel (consultation « théorie », citations de seconde main).
- **Arrêt séquentiel de Besag-Clifford** : procédure différente de V3b, gain borné (consultation « accélération », #229 commentaire `6082311976`).
- **Ajusteur à un seul démarrage pour les tirages** : il fait basculer le régime de δ̂** dans 0,74 % des tirages sur J2 et 2,57 % sur J1, inadmissible pour une variante qui sélectionne sur ce régime (même consultation).

## Conséquences

- **Implémentation (A4)** : issue nouvelle, circuit 1 (`actuary` spécifie → `coder` → `audit` → `docwriter` → `actuary` valide), domaines `moteur:`, `tests:` et `docs:`. Fonctions touchées attendues : `usp_bootstrap()` (tirages supplémentaires quand δ̂ est intérieur, sur un flux distinct) et `.mc_p_values()` (p calculée sur les tirages retenus) ; `engine_p_mc()` et le catalogue (ADR 0003) gardent leur rôle. **Contrat partagé** : les champs de l'objet `bootstrap` lus par `usp_tests()`, `add()` et l'application (B effectif par statistique, granularité, `err_mc`, `p_min`, `res$metadata`) ; forme à fixer avec `architect` à la spécification.
- **Aléa** : les tirages supplémentaires sont une nouvelle source d'aléa ; ils passent par `engine_sous_graine()` avec une graine explicite consignée dans `res$metadata` (ADR 0004). Les 999 tirages de V1 restent inchangés, de sorte que `sigma_boot`, `delta_boot`, `z_boot` (enveloppe du QQ-plot) et l'intervalle bootstrap de σ ne changent pas (*hypothèse* à vérifier par `audit`).
- **Résultats** : changement des p_mc du moteur pour les seuls jeux à δ̂ intérieur ; p_retenue et verdicts susceptibles de changer (visa du mainteneur au cas par cas, point 5) ; références régénérées par la CI (ADR 0011). **σ_USP présumé inchangé** : `usp_parametre()` ne lit pas le bootstrap (`R/engine.R`, signature `usp_parametre(fit, sigma_standard, bareme)`) ; à vérifier par `audit` sur les cinq cas.
- **Hiérarchie des p-values** (ADR 0001, ADR 0002) : inchangée ; la p reste « Monte-Carlo ». Si l'implémentation change le libellé de `nature_p` ou ajoute un motif d'absence (B_max atteint avec B effectif sous `B_MIN_DEGENERESCENCE`), l'ADR 0003 est annoté et #181 (politique de repli quand la p Monte-Carlo manque) en tient compte.
- **Coût** : `run_engine()` s'allonge quand δ̂ est intérieur (de l'ordre de 2 000 à 5 500 tirages au total sur J2 et J3 pour 999 retenus ; jusqu'à 25 000 quand le régime intérieur est rare) ; à mesurer à l'implémentation.
- **Points à reprendre avec A4** : la partition F_T / F_R ne tient pas sur J3 (AD, Intercept, Smirnov) ; la documentation ne présente pas F_T comme « indépendante du régime » sans cette réserve. La marge de C1 et la hausse de multiplicité sont restituées dans `sec:calibration-mc`.
- **Documentation de cette branche** : `docwriter` (étape 9 de la fiche « Branche #229 ») documente la mesure, la décision A3 et cet ADR dans `sec:calibration-mc`, sans décrire V3h comme implémentée.
- **Branche de sauvegarde** `claude/sauvegarde-229` : supprimée après le commit des valeurs brutes (`3fda31a`) et sa CI verte (ADR 0007, annotation du 9 octobre 2026, trait 6).

Issues : #229 (mesure et décision) ; #175, #221 (constats de départ) ; #237, #231 (préalables de la mesure) ; issue A4 à créer ; #181 (repli, à articuler). PR #238.

---

## Annotation du 11 octobre 2026 — mise en œuvre par #240 (branche A4) : point 2 étendu à tout B, forme du contrat de l'objet `bootstrap`, graine du flux complémentaire

**Origine.** Décisions du mainteneur du 11/10/2026 sur les questions Q-A4-6 (A), Q-A4-7 (A) et Q-A4-8 (A), toutes selon les recommandations d'`architect` (fiche « Branche A4 » du vingt-neuvième point, `61f6d7f` ; commentaire `6107731201` de la PR #249) ; spécification de #240 rédigée par `actuary-approfondi` (`docs/specifications/240-p-mc-conditionnelle-regime.md`, `50b0bd5`), approuvée telle quelle au point d'arrêt C1 le même jour, Q-240-1 à Q-240-6 tranchées selon ses recommandations (`8108184`). La cible (point 1), le refus de V3a et de V3b autonomes (point 3), le périmètre (point 4) et l'approbation des verdicts au cas par cas (point 5) sont inchangés.

**1. Point 2 annoté : composition pour tout B (Q-A4-8 (A)).** La décision du 10/10 fixait B_cible = 999 et B_max = 25 000, la valeur mesurée par #229, et disait que tout autre B_cible ou B_max rouvrait la décision. Elle est rouverte et tranchée ainsi : **B_cible = B** et **B_max = 25 (B + 1)** (constante nommée `FACTEUR_B_MAX_REGIME` = 25), B étant le nombre de tirages bootstrap de l'exécution. À la valeur par défaut B = 999, on retrouve 999 et 25 000 : la composition mesurée est inchangée. B_max compte **tous** les tirages, les B de V1 compris, échecs compris. Motifs : sous des valeurs fixes, un utilisateur qui choisit B = 99 ou B = 9 999 recevrait à l'intérieur une p d'une résolution autre que celle qu'il a demandée ; le rapport 25 entre B_max et B + 1 est celui qui a été mesuré. **Limite consignée** (Q-240-4) : quand B_max est atteint avec 50 ≤ B_eff < B, la garantie de #127 (B minimal fonction de α), qui porte sur le B nominal, ne s'étend pas à B_eff ; la mention de plancher existante (#128, point d) s'applique, et toute règle nouvelle relève de #181 (E2b). Le contrôle de cohérence de la règle à B ≠ 999 est le test U7 de la spécification (contre-implémentation paramétrée par B), non une mesure : à B ≠ 999, V3h reste un **constat de simulation** fait à B = 999.

**2. Forme du contrat partagé (Q-A4-6 (A)).**
- **Champs existants, valeurs de V3h, forme inchangée.** `bootstrap$p_mc`, `err_mc`, `B_effectif`, `granularite_stat` et `motif_mc` portent la p de V3h : V3b quand δ̂ observé est intérieur, V1 sinon. Leurs noms, types et ordre ne changent pas ; aucun lecteur ne change (`add()`, `usp_tests()`).
- **Un seul lieu de la règle.** La sélection des tirages est faite dans `usp_bootstrap()` seule, qui passe à `.mc_p_values()` la matrice des tirages retenus. `.mc_p_values()`, `engine_p_mc()`, `USP_CATALOGUE_MC` et `p_min` sont inchangés (test de suppression : `.mc_p_values()` et `engine_p_mc()` sont partagées avec Merz-Wüthrich, et la règle de sélection n'a qu'un endroit). C'est un écart volontaire au texte de #240, qui citait `.mc_p_values()` parmi les fonctions touchées.
- **Champs de V1 inchangés** : `stats_obs`, `sigma_boot`, `delta_boot`, `gamma_boot`, `z_boot`, `sigma_boot_restreint`, `n_echec_restreint`, `B` et `granularite` (nominale, 1/(B + 1)). Le flux complémentaire ne calcule que les statistiques du catalogue, et seulement pour les tirages dont δ̂** est intérieur (levier P1).
- **Quand V1 s'applique** (Q-240-1) : δ̂ observé au bord ; **volumes constants** (π_t ne dépend pas de δ, le régime de δ̂ est un artefact de l'optimiseur) ; **`refit = FALSE`** (appel direct seulement : δ̂** n'existe pas). Le motif est nommé dans `motif_v1`.
- **Champ nouveau `bootstrap$p_mc_regime`**, placé après `z_boot`, en fin de liste, **onze éléments** dans cet ordre (spécification, § 3.2) : `regime_obs` (`"bord0"`, `"interieur"` ou `"bord1"`), `variante` (`"V3b"` ou `"V1"`), `motif_v1`, `graine_flux`, `B_cible`, `B_max`, `tirages`, `retenus_v1`, `retenus`, `rejets_flux` (vecteur nommé à trois éléments : `reajustement`, `hors_regime`, `statistiques`) et `arret` (`"cible"`, `"B_max"` ou `NA`). Sous V1, `B_cible`, `B_max`, `retenus_v1`, `retenus`, `rejets_flux` et `arret` valent `NA`, `tirages` vaut B et `graine_flux` est renseignée (point 3 ci-dessous). La fiche A4 en proposait huit ; `actuary` en a ajouté trois, `motif_v1`, `retenus_v1` et `rejets_flux`, nécessaires aux invariants I1 (`tirages − B = sum(rejets_flux) + retenus − retenus_v1`) et I6 (`retenus_v1` = nombre de `delta_boot` intérieurs) et à la lecture des cas V1 hors du bord. Les invariants I1 à I7 de la spécification sont vérifiés par les tests unitaires.
- **`res$metadata$seed_flux_regime`** (double) = `bootstrap$p_mc_regime$graine_flux`, pour `premium` et `reserve1`, placé après `permutation_pente` et avant les champs d'exécution (`horodatage`, `duree_sec`, `version_R`) ; absent pour `reserve2`.
- **Option écartée** (B) : des champs parallèles (`p_mc_cond`…) et un choix dans `add()` multipliaient les endroits à toucher (`add()`, `usp_tests()`, affichage) et restituaient deux p dont l'une est écartée par le présent ADR. **Option écartée** (C) : tout le suivi du flux dans `metadata` obligeait `run_engine()` à recopier ce que rend `usp_bootstrap()`, appelé seul par six scripts hors CI.

**3. Graine du flux complémentaire (Q-A4-7 (A), Q-240-5, Q-240-6).** Le flux est une **sixième source de tirage**, posée par `engine_sous_graine()` (ADR 0004), après la sortie du bloc des B tirages de V1, sans imbrication, et seulement sous V3b quand les tirages de V1 retenus n'atteignent pas B_cible.
- **Graine** : `usp_graine_flux_regime(seed)` = `seed` + 539 169 (constante `DECALAGE_GRAINE_FLUX_REGIME`), avec repli arithmétique explicite quand la somme dépasse `.Machine$integer.max` (M) : g = seed + D − (2M + 1). La fonction refuse une graine non scalaire, non finie, non entière ou de valeur absolue supérieure à M. g reste dans [−M, M], diffère toujours de `seed`, et l'application est bijective. À la graine par défaut, **20 800 000**, celle du flux du jeu observé dans #229 ; pour `seed` = 20260831 + b, 20800000 + b, celle de la réplication b de #229 : l'identité avec la mesure vient par construction.
- **Interdit** : poser le flux sous `seed` ; il rejouerait les premiers y* de V1, compterait deux fois les mêmes tirages et rendrait les statistiques retenues dépendantes. **Options écartées** : (B) une constante fixe, qui ne varie pas avec `seed` et fausserait toute étude de sensibilité à la graine ; (C) la suite du flux de `seed`, qui rendrait le complément dépendant de la consommation d'aléa de V1 et interdirait l'identité avec #229.
- **Consignée toujours**, au bord compris où le flux n'est pas posé (Q-240-5) ; `tirages` = B y indique qu'il n'a pas servi.
- **Non-recouvrement** des suites de Mersenne-Twister issues de deux graines distinctes sur 25 (B + 1) tirages : **supposé**, comme pour toutes les graines du moteur. **Collisions déclarées, documentées seulement** (Q-240-6) : `seed` = 19 721 732 donne g = `SEED_LOI_NULLE_SW` ; dans une étude de sensibilité, deux graines espacées de 539 169 rendent le flux de l'une égal aux tirages de V1 de l'autre.

**Conséquences.**
- Le paragraphe « Aléa » des Conséquences est précisé par le point 3 ; le paragraphe « Hiérarchie des p-values » l'est par l'annotation du 11 octobre 2026 de l'ADR 0003 (motif `MOTIF_MC_REGIME_RARE`, `nature_p` suffixée).
- Références : sur les quatre cas lognormaux (δ̂ = 1, V1), **feuilles préexistantes identiques**, feuilles ajoutées `bootstrap$p_mc_regime` et `metadata$seed_flux_regime` (régénération structurelle par la CI) ; `reserve2` identique ; sixième cas `premium_interieur` (J2, Q-A4-11) créé par la CI, GQ OK → ECHEC attendu sous visa (point 5).
- `CONTEXT.md` : entrée « P-value Monte-Carlo conditionnelle au régime de δ̂ » ajoutée le 11/10/2026 ; « Graine locale », « P-value Monte-Carlo », « Erreur de Monte-Carlo » et « Granularité » complétées. L'ADR 0004 n'est pas annoté par cette étape : la sixième source y est à porter comme la cinquième l'a été (annotation du 7 octobre 2026), à la mise en œuvre.

Issues : #240 ; PR #249.

---

## Annotation du 28 novembre 2026 — #386 (branche S10) : les z* des tirages retenus au régime intérieur sont conservés (`bootstrap$z_boot_regime`) et fondent des enveloppes conditionnelles au régime (`plots_data$enveloppes_regime`) ; levier P1 précisé

**Origine.** Décision du mainteneur du 28/11/2026 au point d'arrêt PM-1 de S10 (Q-S10-6 (a)) : #386 est retenue aux conditions du § 2 de la spécification d'`actuary-approfondi` (`docs/revues/20261128-s10-bartels-enveloppes/actuary-specification-etape-2.md`). La forme est arrêtée par la consultation d'`architect-approfondi` en Fable (Q-79-4 (b) ; `architect-fable-forme-386.md`, même dossier) ; l'affichage, par deux décisions du mainteneur du 28/11/2026 (questionnaire de la session), toutes deux selon la recommandation de cette consultation : **Q-S10-7 (a)**, sous V1 rien de plus n'est tracé ni écrit, le graphique des quatre cas de référence à δ̂ = 1 est inchangé et le motif reste dans l'objet seul (`enveloppes_regime$motif`) ; **Q-S10-8 (a)**, superposition sur le même graphique, bandes conditionnelles en contours sur les aplats inconditionnels inchangés, dans `plot_qqnorm()` et `plot_spread()` seuls, `app.R` et `.graphiques_rapport()` n'étant pas touchés. La cible (point 1), la composition (point 2, annoté le 11/10), le refus de V3a et de V3b autonomes (point 3) et le périmètre (point 4) sont inchangés. Aucune p-value, aucun verdict, aucun σ_USP ne change.

**1. Levier P1 précisé, non rouvert.** L'annotation du 11 octobre 2026 (point 2) dit que le flux complémentaire « ne calcule que les statistiques du catalogue ». Cela reste vrai. Les résidus réajustés z* d'un tirage du flux sont un produit du réajustement `usp_ajuster_rapide()`, nécessaire pour connaître δ̂** et pour évaluer les statistiques ; ils étaient calculés, puis abandonnés. Ils sont désormais **conservés**, pour les seuls tirages retenus. Aucun tirage, aucun réajustement et aucune statistique n'est ajouté ; le bootstrap restreint et σ* restent hors du flux. Le nombre de tirages, les rejets et la matrice `stats_boot` sont identiques. Le commentaire du moteur (« ni z* ») se lit « ne garde pas » et est récrit.

**2. Champ nouveau `bootstrap$z_boot_regime`**, dernier élément de la liste, après `stats_boot`.
- Sous V3b : matrice n × T, n = `p_mc_regime$retenus`, **alignée ligne à ligne sur `stats_boot`** : d'abord les lignes de `z_boot` des tirages de V1 retenus à δ̂** intérieur (b croissant), puis les z* des tirages acceptés du flux, dans l'ordre d'acceptation ; colonnes dans l'ordre des années. Zéro tirage retenu : matrice 0 × T.
- Sous V1 : `NULL`, nom présent ; le motif est `p_mc_regime$motif_v1`, sans champ nouveau.
- `z_boot` et les autres champs de V1 sont inchangés ; `p_mc_regime` garde ses onze éléments. Les δ̂** du flux ne sont toujours pas gardés : leur marge au bord reste non mesurable (ADR 0006, annotation du 14 novembre 2026).

**3. `plots_data$enveloppes_regime`**, dernier élément, produit par `engine_enveloppes_regime()` : `variante`, `motif`, et, sous V3b seulement, `qq` et `spread`, calculés sur `z_boot_regime` par `engine_enveloppe_qq()` et `engine_enveloppe_spread()` **inchangées** (niveaux, seuils `ENVELOPPE_QQ_B_MIN` = 20 et `ENVELOPPE_QQ_B_MIN_SIM` = 500, règle (4.17), motifs ; aucune constante nouvelle). Hors de V3b, `qq` et `spread` valent `NULL` et `motif` reprend `motif_v1`. `qqnorm`, `qq_enveloppe` et `spread_enveloppe` (enveloppes inconditionnelles, lues dans `z_boot`) sont inchangés.

**4. L'enveloppe suit la variante hybride.** À δ̂ intérieur, l'enveloppe conditionnelle est construite sur l'échantillon même qui fonde les p Monte-Carlo de la page. Au bord, à volumes constants et sous `refit = FALSE`, il n'y a pas d'enveloppe conditionnelle : l'enveloppe inconditionnelle y est déjà celle de la loi de référence des p (V1). Une bande sur les seules lignes de V1 intérieures (V3a) n'est pas produite (point 3).

**5. Deux enveloppes restituées, une seule p.** L'option (B) écartée le 11 octobre (champs parallèles de p-values) restituait deux p dont l'une était écartée. Les enveloppes ne sont ni un test ni un diagnostic à repère (ADR 0001) ; l'enveloppe inconditionnelle est gardée par décision du mainteneur (Q-D1-Fn-3, confirmée par Q-S10-6 (a)) et la conditionnelle est tracée en regard. La règle des p-values n'est pas rouverte.

**6. Régime rare.** Moins de 20 tirages retenus : aucune bande conditionnelle. De 20 à 499 : bande ponctuelle seule. De 20 à 49, une bande ponctuelle existe alors que la p Monte-Carlo manque (`MOTIF_MC_REGIME_RARE`) : la bande décrit la loi de référence, elle n'atteste pas l'existence d'une p.

**Ce qui n'est pas établi.** La loi conditionnelle est retenue par cohérence avec V3h (avis d'`actuary`, § 2) : le régime n'est pas ancillaire et aucun théorème ne fonde ce conditionnement à T = 8. Le niveau de la bande simultanée conditionnelle n'est mesuré par rien : la mesure hors échantillon de #385 porte sur l'enveloppe inconditionnelle d'un seul jeu. *[Remplacé le 25/12/2026 : niveau mesuré, annotation du même jour, #667.]* Sur `premium_interieur`, la bande simultanée conditionnelle du QQ-plot est plus étroite de 7,7 % en moyenne et la lecture ne change pas : constat sur un jeu, non un résultat.

**Conséquences.**
- Références : les cinq cas lognormaux gagnent des feuilles (régénération structurelle par la CI, ADR 0011), les feuilles existantes sont identiques ; `reserve2` et `reserve2_trapeze` sont identiques.
- L'empreinte du résultat change pour tout résultat lognormal (objet changé).
- `CONTEXT.md` : entrée « Enveloppe du QQ-plot » mise à jour (#385, #306) et entrée « Enveloppe conditionnelle au régime de δ̂ » ajoutée.
- ADR 0003 et ADR 0004 non annotés : ni catalogue ni source d'aléa ne changent.

Issues : #386 ; #385 et #306 (construction des enveloppes) ; #240. PR #632.

## Annotation du 25 décembre 2026 — réserve n° 1 : volumes prédéterminés (CV-1, #664) ; à δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit, son niveau est mesuré (CV-16, #667) (branche B5)

**Origine.** Fiches CV-1 et CV-16 de la revue de version 4.0.0 ; décisions du mainteneur du 23/12/2026. Pour CV-16, solution 1 : les deux bandes sont gardées, la règle de lecture est écrite, la mesure est versée.

**1. Réserve n° 1, volumes prédéterminés (#664).** L'extension de V3h à `reserve1` (point 4) reste une **hypothèse**, pour une raison de plus. En section C, x_{t+1} et y_t partagent un terme par la définition des données (C(1)(a) et (b), exercices consécutifs) : les volumes sont prédéterminés, non fixés, alors que `usp_simuler()` tire les réplications à volumes fixés. Pour les lignes qui croisent pertes et volumes, la p-value Monte-Carlo, marginale ou conditionnelle au régime, n'a pas de niveau établi en réserve n° 1. À δ = 1, les statistiques qui ne lisent que les ratios ou les résidus gardent leur loi ; le classement par le régime, lui, lit les volumes. À δ < 1, aucune ligne n'est épargnée. La règle V3h n'est pas rouverte ; aucun code ne change avant la mesure (#676).

**2. Règle de lecture des enveloppes (#667).** À δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit : sa loi de référence est celle des p-values de la page (28 novembre 2026, point 4). Une sortie de cette bande est un écart, que la courbe reste ou non dans la bande inconditionnelle ; une sortie de la seule bande inconditionnelle n'en est pas un ; rester dans la bande n'est pas une preuve d'adéquation ; quand la bande simultanée conditionnelle manque, la bande inconditionnelle ne la remplace pas. La bande se choisit par le régime de δ̂, jamais par la position de la courbe. Sous V1, l'enveloppe inconditionnelle se lit. Ni p-value ni verdict (ADR 0001).

**3. Niveau mesuré (#667).** `tests/niveau_bandes_regime_t8.R`, sortie `docs/tableaux/20261225-issue667-niveau-bandes-regime.md` : trois jeux à δ̂ intérieur, vingt bootstraps de B = 999 par jeu, critère fixé avant l'exécution, exécution unique. Taux de sortie d'une courbe du régime intérieur :

| Bande | Graphique | `premium_interieur` | Jeu simulé, mêmes volumes | Jeu simulé, volumes resserrés |
|---|---|---|---|---|
| conditionnelle | QQ-plot | 9,12 % | 9,33 % | 9,71 % |
| conditionnelle | dispersion-niveau | **8,62 % [7,77 ; 9,47], non tranché** | 9,62 % | 10,07 % |
| inconditionnelle | QQ-plot | 7,90 % | 8,74 % (écart non établi) | 10,28 % (écart non établi) |
| inconditionnelle | dispersion-niveau | 4,80 % | 5,45 % | 4,98 % |

Au critère fixé (intervalle à 95 % contenu dans [8 ; 12] %), la bande conditionnelle est au niveau dans cinq cellules sur six. Dans la sixième, la mesure ne tranche pas : « environ un cas sur dix » ne s'y écrit pas. La bande inconditionnelle de la dispersion-niveau est conservatrice au régime intérieur sur les trois jeux ; pour le QQ-plot, elle ne l'est que sur `premium_interieur`. La règle du point 2 ne dépend pas de ces taux.

**4. Ce qui reste non établi.** La mesure est faite dans le monde du bootstrap, où la courbe et la bande partagent les paramètres ajustés. Ne sont pas établis le niveau sous le vrai modèle à T = 8, la puissance de la lecture, un principe qui fonderait le conditionnement, ni le niveau des jeux dont moins de 3 % environ des tirages sont intérieurs.

**Ce qui ne change pas.** Le moteur, l'affichage (Q-S10-7 (a), Q-S10-8 (a)), les p-values, les verdicts, σ_USP et les références.

Issues : #664 ; #667 ; #676 (mesure en réserve n° 1). Pièces : `docs/revues/20261225-b5-document-et-mesures/` ; `docs/revues/20261223-revue-version-4.0.0/actuary-6-relecture-enveloppes.md`, § 2.
