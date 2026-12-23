*Rédigé par l'agent `actuary-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « mesures de S9 », le 23/12/2026.*

# Relecture de fond — mesures de S9 (décisions D-16 à D-46)

Lot : 31 décisions de la branche S9 (mesures hors CI à T = 8 : Durbin-Watson, #421 ; Cramér-von Mises et Anderson-Darling, #420 ; Grubbs sur `premium_interieur`, #367 ; p de famille et p globale, #379 ; corrélation entre années de développement, #494), et lecture intégrale de deux plages de `docs/latex/doc_tests_usp.tex`. Aucun fichier du dépôt n'a été écrit ; aucune issue, aucun commentaire.

Marqueurs : **[V]** vérifié (source citée à la ligne, ou commande exécutée et sortie relevée), **[H]** hypothèse, **[NV]** non vérifié.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- Brief commun ; `docs/agents/revue-de-version.md` (étape 4, « Ce que rend un relecteur », « Présenter un constat de version ») ; `docs/revue-de-version.md`, rubrique 1 et lignes D-16 à D-46.
- `docs/latex/doc_tests_usp.tex` : l. 10781 à 14149 (Partie III, hypothèses H1 à H4, toutes les fiches) et l. 19764 à 20147 (lecture conjointe, fiches p de famille et p globale), jusqu'à leur dernière ligne. Passages ciblés : l. 1344-1403, 8200-8219, 8350-8484, 8990-8996, 9756-10221 (`tab:tracabilite-puissance`, texte et tableau), 10746-10749, 14328-14338, 18900-18921, 21440-21465, 22930-22943.
- `docs/revues/20261127-s9-mesures/` : `synthese.md`, `actuary-protocoles-etape-1.md`, `actuary-lecture-etape-7.md`, `actuary-visa-etape-9.md`, `actuary-questions-420-367.md`, `actuary-questions-421.md`, `actuary-questions-etape-5.md`, `actuary-questions-494.md`, `actuary-revue-f06c484.md`, `code-review-revue-finale.md`, `verification-ctl379/LISEZMOI.md`.
- Tableaux `docs/tableaux/20261127-issue379-familles-ln.md`, `20261127-issue379-issue494-puissance-mw.md`, `20261127-issue367-grubbs-interieur.md`.
- `tests/unitaires/test_dw_limite_rho.R` ; `R/engine.R` l. 2990-3166 (Durbin-Watson), 5820-5860 (textes T-1 à T-3b), 17660-17700 (ligne CorrDev).
- Export : corps de `issue-367.md`, `issue-379.md`, `issue-420.md`, `issue-494.md` ; `issue-421.md` (corps et premier commentaire).

**En partie**
- `docs/tableaux/20261127-issue421-dw-rho-negatif.md` : sections 1 ter, 3, 4, fin des contrôles et T0 lues ; les 130 lignes de la section 2 dépouillées par extraction ; sections 1 et 1 bis recoupées par recalcul à T = 4, 5 et 8, non lues ligne à ligne.
- `docs/tableaux/20261127-issue420-correlation-cvm-ad.md` : T3, T5 et contrôles.
- Scripts : `tests/mesure_dw_rho_negatif_t8.R` (l. 341-392, critères K421), `tests/mesure_correlation_cvm_ad_t8.R` (l. 403-414, lecture), `tests/mesure_b_dossier_t8.R` (l. 448-462, classement), `tests/puissance_t8.R` (contrôle de chaîne, par recherche).
- `audit-revue-finale.md`, `audit-leger-correction-ctl379.md` : verdict, constats, tableau des vérifications.
- `docs/suivi-documentation/` I, II, III-H, III-M : entrées de S9 seulement (II, l. 133, en entier).
- `pr-629.md` : corps (objet, résultats modifiés, erratum, escalades), par titres et recherche.
- `docs/feuille-de-route.md`, § 4 : lignes E-27/11 (étape 1 de S9) et E-28/11 (sortie de S9), début de chaque ligne.

**Non lu** : `tests/outils_mesure_dw.R`, `tests/puissance_mw_t8.R` (hors recherche), les deux bruts `.tsv`, `CONTEXT.md`, `docs/exigences.md` (inchangé dans la version), les ADR.

### 1.2 Vérifications numériques exécutées

R 4.3.3, `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()` ; scripts et sorties hors dépôt, sous `/tmp/claude-0/s/684373063455/scratchpad/as/` (`verif_dw.R`, `verif2.R`, `verif3.R`). Toutes **[V]**.

| Objet | Méthode | Résultat obtenu | Valeur du dossier |
|---|---|---|---|
| p_v à T = 4 (p de DW au vecteur alterné) | valeurs propres analytiques 2 − 2cos(kπ/T), espérance conditionnelle (aucun appel à l'intégrale d'Imhof du moteur), 4·10⁶ tirages | 0,22015 ± 0,00018 | 0,2200433 |
| p_v à T = 5 | idem, deux graines de 2·10⁷ tirages | 0,050606 ± 0,000035 et 0,050552 ± 0,000035 ; marge à 0,05 positive, à 16 erreurs-types | 0,0506042 ; marge 6,04·10⁻⁴ |
| p_v à T = 8 | simulation brute, 4·10⁶ séries | 0,005673 ± 0,000053 | 0,0056935 |
| L₊ à T = 8, α = 0,10 | DW d'une marche aléatoire, quantiles nuls simulés, 4·10⁶ séries | 0,58981 ± 0,00025 | 0,5899175 |
| Puissance à T = 4, α = 0,10 | `dw_puissance_ar1()` | 0,1062 (ρ = −0,95) ; 0,0737 ; 0,0539 ; 0,0176 ; 0,0056 ; 0,0018 ; 0,00056 (garde) | « six points sous α de −0,98 à la garde », 0,0006 |
| Puissance à T = 5, α = 0,05 | idem | 0,4023 (−0,999) ; 0,1057 (garde) | 0,402 ; 0,106 |
| Coefficient déficit / (1 − \|ρ\|)^½ à T = 8 | idem, 10⁻⁴, 10⁻⁵, 10⁻⁶ | 1,21857 ; 1,21877 ; 1,21880 (0,10) et 1,81451 ; 1,81519 ; 1,81525 (0,05) | 1,219 ; 1,815 |
| Puissances de la fiche DW (T = 8) | idem | 0,2778 ; 0,1000 ; 0,1593 ; 0,2624 ; 0,3980 ; 0,5326 ; à −0,9 : 0,6590 / 0,5496 ; garde à 0,05 : 0,9982 | identiques |
| K421-2 sous la règle d'origine (3 erreurs-types) | extraction des 130 comparaisons | plus grand écart : 2,55 erreurs-types | 0 signalée sous la règle amendée |
| Niveau contre #297 (D-33) | `fisher.test`, commande de l'avis de l'étape 7 | plus petite p : 0,154 (lognormal), 0,414 (Merz-Wüthrich) | identiques |
| Signal D. sous A (D-32) | `pbinom(14, 40, 0.5)` | 0,0403 | identique |
| Grubbs (D-21) | `qbeta` | 4 019 / 39 996 : [0,09665 ; 0,10442] à 99 % ; cinq graines, 4 993 / 49 995 : [0,09644 ; 0,10337] ; 2,40·10⁶ tirages | identiques |
| Bornes des classes | `qbeta`, 95 % | 168/300 : [0,5018 ; 0,6170] ; 175/300 : [0,5253 ; 0,6397] ; 156/300 : [0,4618 ; 0,5778] ; 237/500 : [0,4295 ; 0,5188] | identiques |
| Sensibilité de la classe « distinguée » à R = 300 | simulation, niveau 0,11, paires indépendantes (borne prudente) | puissance vraie 0,15 : distinguée 26 fois sur 100 ; 0,18 : 64 ; 0,20 : 84 | non chiffrée au dossier |
| Lecture intégrale, valeurs exactes | énumération des 8! ordres, formules | Bartels : 147 valeurs de N de 7 à 161, p_min 4/8!, tailles 0,0961 et 0,0470 ; corr(S_MK, ρ_s) = 0,981981 ; Anscombe-Glynn : dénominateur 0,0051 à T = 34, −0,0028 à T = 35 ; Student décentré 0,530 et 0,536 ; p nominale de la variance unitaire 0,6651878 | identiques |

### 1.3 Réponses aux trois points que la session demande de ne pas laisser sans réponse

**(a) La démonstration de D-16 tient-elle, ligne à ligne, telle que le `.tex` l'écrit (l. 1368-1377) ? Oui. [V]**

1. « La série AR(1) centrée tend, à un facteur aléatoire non nul près, vers le vecteur alterné centré. » Avec z_ρ = Σ(ρ)^½ e, e ~ N(0, I_T), écriture du moteur (`R/engine.R:3070-3071`) : ρ^|i−j| → (−1)^|i−j| = v_i v_j, donc Σ(ρ) → v v′ ; la racine carrée est continue sur les matrices symétriques positives et (v v′)^½ = v v′/√T (son carré vaut v (v′v) v′/T = v v′) ; d'où z_ρ → c·v, c = v′e/√T ~ N(0, 1), non nul presque sûrement. Le vecteur v n'est pas constant, donc sa version centrée n'est pas nulle.
2. « DW tend presque sûrement vers DW(v_T). » DW est invariante d'échelle et continue en tout point de partie centrée non nulle : exact.
3. « 4(T − 1)/T si T est pair et 4T/(T + 1) s'il est impair. » T pair : moyenne nulle, numérateur 4(T − 1), dénominateur T. T impair : somme −1, dénominateur T − 1/T, d'où 4(T − 1)T/(T² − 1) = 4T/(T + 1). Le moteur rend 3 ; 10/3 ; 10/3 ; 3,5 ; 3,5 à T = 4 à 8.
4. « La puissance tend vers L₋ = 1{p_v < α} dès que p_v ≠ α. » La p-value bilatérale est une fonction continue de DW (loi nulle continue), DW(v_T) est strictement intérieur au support dès T = 4 (3 contre 2 + 2cos(π/4) ≈ 3,41 à T = 4 ; 10/3 contre 3,62 à T = 5), l'indicatrice de rejet converge donc presque sûrement et la convergence dominée conclut. La réserve « dès que p_v ≠ α » est nécessaire et elle est écrite.
5. « L₋ = 0 pour (4 ; 0,10), (4 ; 0,05) et (5 ; 0,05) ; 1 pour (5 ; 0,10) et tout T ≥ 6 mesuré. » Confirmé par un calcul qui n'emploie pas l'intégrale d'Imhof du moteur (§ 1.2) ; le cas serré (5 ; 0,05) a une marge positive à 16 erreurs-types de ma simulation.

Deux précisions qui ne changent pas le résultat : « presque sûrement » suppose que les séries de tous les ρ soient construites sur les mêmes aléas (c'est l'écriture du moteur ; la limite de la puissance n'en dépend pas) ; « sans référence » est honnête, l'argument étant élémentaire. Le `.tex` borne bien l'énoncé aux T mesurés et dit que la valeur de L₋ tient au signe d'une marge évaluée par quadrature.

**(b) Les classes de puissance (D-23) et la conclusion sur les p de famille (D-25, D-38, D-39) sont-elles ce que les mesures permettent de dire ? Oui, dans le sens prudent où le document les emploie. [V]**

- Au seuil 0,10, sur les 50 cellules (ligne, alternative) des deux tableaux, je compte 31 « faible », 13 « non distinguée », 3 « intermédiaire », 3 « substantielle » : « le plus souvent faible » est exact. Les six cellules à taux d'au moins 0,5 citées l. 19924-19929 sont bien les seules (M1 et ligne globale sous l'ordonnée à l'origine, M1 sous la dérive calendaire, F. sous rupture sur J1 et J2, B. sous rupture sur J1).
- La demi-largeur des intervalles (0,057 à R = 300, 0,045 à R = 500) est donnée, et l'erreur Monte-Carlo de chaque p (B = 999) fait partie de la procédure mesurée : c'est la bonne lecture, la puissance à B infini n'étant pas revendiquée.
- La non-spécificité des familles (D-25) ne repose pas sur un classement fragile d'estimations : sous l'AR(1) sur J1, B. rejette 101 fois contre 37 au point nul (McNemar 68 / 4, p = 4,6·10⁻¹⁶, tableau lognormal l. 40) ; sous la dérive calendaire, M1 rejette 168 fois sur 300 contre 45 sur 500 (Fisher 5,4·10⁻⁴⁸, tableau Merz-Wüthrich l. 46). Une famille autre que la famille visée réagit donc, sans ambiguïté.
- « Une p élevée n'atteste pas l'adéquation » (D-38) est la seule conclusion que des puissances de 0,13 à 0,58 autorisent ; elle vaut a fortiori pour les familles non mesurées.
- Trois limites de lecture, sans effet sur ces conclusions (défauts mineurs 5 et 6) : « non distinguée » ne veut pas dire « au niveau » (à R = 300, une puissance vraie de 0,15 n'est distinguée qu'une fois sur quatre) ; les tests de classe ne sont pas corrigés de la multiplicité ; la classe « substantielle » de M1 sous la dérive calendaire tient à une borne basse de 0,5018.

**(c) Les amendements de critères faits après des essais (D-18, D-30) entachent-ils la lecture ? Non. [V]**

- K421-2 : sous la règle d'origine (3 erreurs-types en loi normale), aucune des 130 comparaisons n'aurait été signalée non plus (plus grand écart 2,55). L'amendement, traduction exacte du critère en loi binomiale, n'a déplacé aucune lecture.
- K421-3 : le plancher de 10⁻⁶ n'a fait que reclasser les deux couples de T = 50 de « régime non atteint » en « sans objet » (5 et 2 avant, 3 et 4 après, `synthese.md`, trace M42) ; c'est un constat descriptif, sans verdict. Le seuil de 10⁻³ n'a pas été retouché alors que 1,09·10⁻³ était connu.
- Sur le fond, les quantités de #421 sont déterministes (quadrature) : un critère écrit après des essais ne peut pas en changer la valeur, et mes recalculs indépendants retrouvent les limites, la marge serrée et les puissances.

### 1.4 Instruction des signalements des inventaires

- **D-21 (verdict)** : le verdict `OK` des références à B = 999 n'est pas changé et ne devait pas l'être ; la p à B infini (0,1005, intervalle à 99 % [0,0967 ; 0,1044]) ne tranche pas, et aucun B praticable ne trancherait (2,4·10⁶ tirages). Ce qui manque est ailleurs : voir AS-2.
- **D-22 (familles non mesurées)** : rien de faux, la limite est écrite à quatre endroits (l. 8479, 19828-19830, 19937-19940, 8994). C., G. et M4 n'ont pas de ligne (un membre au plus) : il n'y a rien à mesurer. Restent D. (six membres, H3) et M2. *Mesure à faire*, si le mainteneur veut compléter le tableau, non lancée ici : mode `--familles` de `tests/puissance_t8.R` sur J1 et J2, en y portant les alternatives de non-normalité de la mesure de la p conditionnelle au régime (contamination d'une année, λ = 3 et 4 ; asymétrie, ν = 4 et 2 ; l. 12666), R = 300, B = 999, nombres aléatoires communs avec le point nul, mêmes classes ; coût attendu de l'ordre de deux heures à quatre processus **[H]**. Elle ne changerait pas la consigne de lecture.
- **D-18, D-30, D-24, D-31, D-35** : amendements décidés avant l'exécution complète et fondés a priori ; § 1.3 (c) pour #421. D-24 remplace à chaque fois un test invalide pour la dépendance en jeu (Fisher sur des échantillons appariés, McNemar sur un appariement arbitraire) par le test valide.
- **D-20 (valeur à la graine du dossier donnée par le seul suivi)** : exact, voir AS-2.
- **D-33 (critère calculé dans l'avis)** : la commande est versée avec sa sortie ; je l'ai réexécutée (0,154 et 0,414) et j'ai recoupé ses 28 couples de comptes avec les tableaux F1 de S9. Recevable.
- **D-19 (seuils 0,90, 0,75 et 0,70)** : le seuil 0,70 est la troisième branche du critère écrit d'avance (« contredite si ρ_S < 0,70 », protocole § 2.4 ; `tests/mesure_correlation_cvm_ad_t8.R:403`), non un seuil caché. Les mesures (0,976 et 0,978 ; 0,881 et 0,900) sont loin des trois : la lecture ne dépend pas de ces conventions.

### 1.5 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-16 | confirmée | Démonstration vérifiée ligne à ligne (§ 1.3 a) ; valeurs retrouvées par un calcul indépendant de l'intégrale d'Imhof (§ 1.2). |
| D-17 | confirmée | Mesure déterministe refaite par script versionné ; K421-5 seul bloquant est le bon partage (les autres critères sont des lectures) ; lignes de T = 8 identiques au 31/10. |
| D-18 | confirmée | Les deux amendements n'ont déplacé aucune lecture : plus grand écart 2,55 erreurs-types sous la règle d'origine ; plancher sans effet hors T = 50 (§ 1.3 c). |
| D-19 | confirmée | Quasi-redondance sous H0 établie loin de tout seuil (ρ_S 0,976 à 0,978 ; 88 à 90 % de rejets communs) ; portée bornée à H0 et à deux jeux, ce que dit la fiche (l. 12721-12733). |
| D-20 | → AS-2 | L'exclusion de la graine du dossier de la lecture est fondée ; l'absence de son résultat dans le `.tex` est à reconfirmer. |
| D-21 | confirmée | Indécidable à B infini, `ECHEC` exclu, verdict des références inchangé : seule lecture que l'intervalle permet ; lié à AS-2. |
| D-22 | confirmée | Plan réduit tenu dans l'enveloppe, limites écrites ; mesure complémentaire possible pour D. (§ 1.4), sans effet sur la consigne de lecture. |
| D-23 | confirmée | Classes mécaniques à convention déclarée ; décomptes vérifiés sur les deux tableaux ; limites de lecture en défauts mineurs 5 et 6. |
| D-24 | confirmée | Chaque changement remplace un test invalide par le test valide, avant toute campagne. |
| D-25 | confirmée | Non-spécificité établie par des écarts massifs (4,6·10⁻¹⁶ ; 5,4·10⁻⁴⁸) ; le texte affiché par le moteur ne la porte pas : lié à AS-1. |
| D-26 | → AS-1 | Laisser « puissance non mesuree » dans les textes du moteur se défendait tant que le moteur était gelé ; le contexte a changé. |
| D-27 | confirmée | Taux, intervalles et classes conformes au tableau F3 ; P3 non mesuré et niveau sous H0 donnés avec la puissance (l. 18918). |
| D-28 | confirmée | « Quatre paires au plus » est exact (n_k = 6, 5, 4, 3 ; `actuary-revue-f06c484.md`) ; l'aspect d'organisation revient à `architect`. |
| D-29 | confirmée | Valeurs d'un calcul abandonné, hors du domaine gardé : les dire historiques et non reproduites est la qualification juste ; la limite, elle, est versionnée et recoupée (§ 1.2). |
| D-30 | confirmée | Quantités déterministes ; critères non déplacés au vu des valeurs ; substance confirmée par recalcul indépendant. |
| D-31 | confirmée | Cas résiduel fermé a priori, refus d'une relance à B plus grand après lecture : conforme à la règle de méthode. |
| D-32 | confirmée | 0,0403 sur 60 comparaisons unilatérales, non reproduit sur J2 ni à 0,05, hors de l'objet du critère (D. n'est pas visée par l'AR(1)). |
| D-33 | confirmée | Commande versée dans l'avis, réexécutée ici : 0,154 et 0,414, aucun signal même sans correction. |
| D-34 | confirmée sur le fond ; énoncé à corriger | CorrDev est une ligne de type **test**, non un diagnostic (`R/engine.R:17673-17684` ; l. 18918) ; garder son verdict avec une puissance de 0,24 à 0,47 est conforme à la règle de l'outil ; défaut mineur 1. |
| D-35 | confirmée | Les chiffres de #379 viennent de `run_engine()` complet ; le décompte du contrôle a été refait par le script corrigé ; journaux non versionnés : défaut mineur 7. |
| D-36 | confirmée | Limite retrouvée par simulation indépendante : 0,58981 ± 0,00025 contre 0,5899175. |
| D-37 | confirmée | 19 couples sur 26, 3 non atteints, 4 sans objet : conforme au tableau ; « non démontrée » est exact (un argument au premier ordre la rend plausible **[H]**). |
| D-38 | confirmée | Seule conclusion permise par des puissances de 0,13 à 0,58 ; cohérente aux six endroits cités. |
| D-39 | confirmée | Le motif qui suffit est la coexistence de deux niveaux de décision ; le motif de puissance est secondaire (défaut mineur 8). |
| D-40 | confirmée | Mêmes graines, mêmes triangles, p identiques (500 / 500) : identité mécanique, non mesure nouvelle du niveau (l. 21460-21464). |
| D-41 | confirmée | Tolérances adaptées ; la marge la plus serrée (6,04·10⁻⁴) dépasse de six fois la garde de 10⁻⁴ et de loin l'erreur de quadrature. |
| D-42 | confirmée | N = 400 000 donne une erreur-type d'au plus 7,9·10⁻⁴ ; flux de T = 8 conservé, graines des autres T hors plages. |
| D-43 | confirmée | Erreurs-types jackknife cohérentes avec l'ordre binomial (0,007 à 0,009 pour environ 1 000 rejets) ; l'arrêt sur un groupe sans rejet évite une lecture dégénérée. |
| D-44 | confirmée | Classement de l'intervalle sur les seuils mêmes de `add()` (α/2 et α), issues écrites avant l'exécution. |
| D-45 | confirmée | La mesure passe par la procédure complète du dossier ; la chaîne réduite n'est qu'un contrôle auxiliaire. |
| D-46 | confirmée | Nombres aléatoires communs, donc comparaisons appariées (McNemar) ; aucune graine hors des plages déclarées. |

Bilan : 29 décisions confirmées, 2 renvoyées à un constat (D-20, D-26).

## 2. Constats de version

### AS-1 — Le texte affiché par l'outil sous les lignes de lecture conjointe dit encore « puissance non mesurée » et ne prévient pas que la famille signalée n'est pas forcément celle en défaut

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-26 (et D-25).
- **Constat et preuve.**
  - Le moteur imprime, dans le commentaire de chaque ligne « p de famille » : « une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause sous le modele ajuste (p plug-in non exacte), une p elevee n'atteste pas l'adequation (puissance non mesuree) » (`R/engine.R:5824-5828`), et de même pour la p globale (`R/engine.R:5840-5845`). **[V]**
  - Depuis S9, la documentation dit autre chose : « puissance mesurée sous plans, le plus souvent faible ; familles non spécifiques : une p de famille faible ne désigne pas l'hypothèse en défaut » (l. 22938-22940 ; de même l. 8476-8480, 8994, 19930-19933). **[V]**
  - L'écart a été vu au visa de l'étape 9 et levé du seul côté du document par une clause : « "Puissance non mesurée" s'entend des données traitées » (l. 19828-19830 ; `actuary-visa-etape-9.md`, C4 et constat hors périmètre 1). Le motif retenu alors était que S9 ne touchait pas le moteur (Q-78-3). **[V]**
  - Ce motif ne tient plus : le moteur a été modifié depuis dans la même version (+604 / −107 lignes, rubrique 1 de la revue), sans que ces deux textes soient repris. **[V]**
  - La mesure de S9 montre que la mise en garde manquante n'est pas de pure forme : sous une autocorrélation (écart à H4), c'est la famille de H1 qui réagit le plus sur J1 (0,337 contre 0,227 pour la famille visée, tableau lognormal l. 40 et 44) ; sous une dérive calendaire, M1 plus que M3 (0,560 contre 0,267). **[V]**
- **Ce que cela change.** Ni σ_USP, ni verdict, ni p-value. Mais l'utilisateur de l'application et le lecteur du rapport figé lisent le commentaire du moteur, non le document : ils y trouvent un état de la preuve périmé, et un libellé de famille (« B. (H1) », par exemple) qui invite à imputer une p faible à l'hypothèse nommée, ce que la mesure contredit. Dans un dossier remis à l'ACPR, le texte affiché et la documentation ne disent pas la même chose sans la clause de la l. 19828.
- **Solutions.**
  1. *Maintenir* : la clause du document suffit. Coût nul ; l'écart de lettre demeure dans l'application et le rapport.
  2. *Réécrire les deux textes du moteur* pour dire la puissance « faible sous les plans mesurés » et, pour la ligne de famille, qu'une p faible ne désigne pas l'hypothèse en défaut. Effet : texte affiché aligné sur la mesure. Coût : un commit `moteur:` sur deux constantes de texte, sous la contrainte de longueur de #514 ; patch non numérique du champ `detail` des références (`tests/patcher_reference.R`) ; reprise des citations mot pour mot du `.tex` (l. 19816-19830) et retrait de la clause ; aucun effet numérique.
  3. *Retouche minimale* : remplacer la seule parenthèse « (puissance non mesuree) » par « (puissance faible sous les plans mesures) », sans la mise en garde de non-spécificité. Même circuit, texte plus court ; la moitié du problème reste.
- **Avis du relecteur.** Solution 2. Ce que la mesure de S9 a appris de plus utile à qui lit une p de famille est précisément ce que le texte affiché ne dit pas. La spécification du texte revient à `actuary`, la longueur et l'affichage à `app-review`.

### AS-2 — Pour le jeu de référence dont le verdict de Grubbs est au bord du seuil, le document ne dit pas que la relance sous la graine des références donne `ALERTE` et non `OK`

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-20 (liée à D-21).
- **Constat et preuve.**
  - Sur `premium_interieur`, le document affiche Grubbs à p = 0,105, `OK`, à B = 999 (l. 8199-8200, 14331-14335). **[V]**
  - Le tableau de #367 donne, sous la graine des références (20260831), 0,0975 à B = 9 999, `ALERTE`, et rappelle 0,0926 à B = 4 999, `ALERTE` (`docs/tableaux/20261127-issue367-grubbs-interieur.md`, l. 36 et 58-60). **[V]**
  - Le `.tex` ne cite que les quatre autres graines : « une mesure à B = 9 999 sous quatre graines distinctes de celle des références donne deux `OK` et deux `ALERTE` » (l. 8205-8216). Le résultat sous la graine des références n'y est pas ; le suivi le note comme « non repris (contexte, effet de sélection, Q7) » (`docs/suivi-documentation/II.md:133`). **[V]**
  - Or le document recommande lui-même cette relance : « Remède : près du seuil, relancer avec B = 9 999 » (l. 13401), et l'issue #367 demandait exactement ce rejeu. **[V]**
  - Sur le fond, écarter la graine du dossier de la *lecture* est justifié : ses premiers tirages sont ceux qui ont fait naître la question, et ils étaient bas (0,0926 à B = 4 999, puis 0,0975 à B = 9 999, contre 0,1005 sur les quatre graines neuves ; le flux conditionnel au régime n'étant pas strictement emboîté d'un B à l'autre, je ne décompose pas davantage). Une confirmation se lit sur des tirages neufs. La conclusion n'en dépend pas : avec les cinq graines, l'intervalle à 99 % est [0,0964 ; 0,1034] et contient encore α. **[V]**
- **Ce que cela change.** Aucun résultat, aucun verdict des références ; le jeu est un jeu de contrôle, non une donnée d'entreprise. Mais un relecteur qui applique au cas de référence le remède prescrit par le document obtient `ALERTE` là où le document montre `OK`, sans y trouver un mot. La phrase « ne dit ni que le verdict `OK` est faux, ni qu'il est confirmé » (l. 8216) est exacte ; elle serait mieux fondée avec le chiffre sous les yeux.
- **Solutions.**
  1. *Maintenir* : la valeur reste au tableau et au suivi. Coût nul.
  2. *Ajouter une phrase* en `sec:nature`, après « deux `OK` et deux `ALERTE` » : la p sous la graine des références à B = 9 999 (0,0975, `ALERTE`) et à B = 4 999 (0,0926), le motif de son exclusion de la lecture, et l'intervalle des cinq graines. Coût : un commit `docs:` et le PDF de fin de branche ; la tête de section est hors plafond de pagination.
  3. *Rouvrir le B du dossier* pour les lignes proches d'un seuil (Q-Ff-5). Effet réel sur des verdicts et sur les sept références ; hors de proportion avec ce constat, la mesure montrant qu'aucun B praticable ne fixerait ce verdict.
- **Avis du relecteur.** Solution 2. La décision de lecture (D-20) et le verdict (D-21) sont bons ; seule la restitution est incomplète.

## 3. Défauts mineurs

1. `docs/revue-de-version.md:134` (D-34) et `docs/revues/20261223-revue-version-4.0.0/actuary-1-inventaire-branches.md:112` (A-66) : « garde son statut de diagnostic ». La ligne CorrDev est de type test (`R/engine.R:17673-17684` ; `.tex` l. 18918, « Ligne de type test sur le triangle 8 × 8 »). La décision Q-D2-Fk-4 citée porte sur les lignes de lecture conjointe. La décision réelle de S9 est la reformulation « ce qui limite sa puissance » (l. 18908).
2. `docs/latex/doc_tests_usp.tex:13168` : la formule de DW a pour dénominateur Σ z_t², alors que `stat_dw()` centre la série (`R/engine.R:3002-3005`), ce que disent les rubriques 4 et 6 de la même fiche (l. 13177, 13222). À π̂_t variable, z̄ n'est pas nul et les deux écritures diffèrent.
3. `docs/latex/doc_tests_usp.tex:1369-1371`, `R/engine.R:3133`, `tests/unitaires/test_dw_limite_rho.R:10` : « presque sûrement » suppose des séries construites sur les mêmes aléas pour tous les ρ ; « en probabilité » suffirait (précision déjà dite facultative au visa de l'étape 9).
4. `docs/latex/doc_tests_usp.tex:1348-1350` : la liste des T par seuil (T = 5, 8, 12, 20, 30 à α = 0,05) est suivie de « les deux seuils étant mesurés pour chacun de ces T » ; rédaction héritée, ambiguë.
5. `docs/latex/doc_tests_usp.tex:19933-19937` : le « prix en puissance lu en excès sur le niveau » compare deux excès de bases différentes (0,090 pour la ligne, 0,328 pour l'événement « au moins un membre ») ; ce dernier plafonne à 1 (0,960 sous l'ordonnée à l'origine), de sorte que « dépasse » (+0,667 contre +0,632) est un effet de plafond. La seule relation générale est que la ligne ne rejette jamais sans cet événement.
6. `docs/latex/doc_tests_usp.tex:19905-19909` et tableaux : les tests de classe sont faits à 0,05 sans correction pour une centaine de décisions ; trois classes « faible » tiennent à une p entre 0,02 et 0,05 (`20261127-issue379-issue494-puissance-mw.md`, l. 54, 80, 118). « Substantielles » (l. 19925) vaut pour M1 sous la dérive calendaire par une borne basse de 0,5018 (168 / 300 ; 166 donneraient « intermédiaire »). « Non distinguée du niveau » gagnerait à être accompagnée de l'écart détectable (de l'ordre de 0,08 à R = 300).
7. `docs/revues/20261127-s9-mesures/synthese.md:134-135` et `verification-ctl379/LISEZMOI.md` : citent `verif.log`, `compare_brut.log` et `perturbation.log`, absents du dépôt (`git ls-files` : la notice et trois scripts) ; `verif_ctl379.R` renvoie à un dossier de travail disparu. Le « 240 sur 240 » n'est porté que par la notice et par l'audit léger.
8. `docs/latex/doc_tests_usp.tex:20057` : « la puissance n'en est mesurée qu'en partie », donné comme motif de l'absence de verdict, est en tension avec la règle rappelée l. 11870-11872 (un test calibré ne perd pas son verdict pour sa faible puissance) ; le motif des deux niveaux de décision suffit.

## 4. Questions pour un autre relecteur

- **`regulatory`** : l. 10785-10837 (fondement de la batterie : règlement d'exécution (UE) 2015/498, notice de l'ACPR §§ 170-171, orientations de l'AEAPP), lu sans vérification des sources ; l. 18877, « lecture de D(2)(h)(ii) retenue par l'outil, non sa lettre », lien que les avis de S9 déclarent non vérifié (`actuary-protocoles-etape-1.md`, § 4.6).
- **`architect`** : D-28, commit `docs:` hors du passage unique de `docwriter` ; D-35, erratum porté par la synthèse et la PR et non par le tableau, journaux de vérification non versionnés (défaut mineur 7).
- **`app-review`** : AS-1, textes T-1 et T-2 affichés par l'application et le rapport figé (contrainte de longueur de #514).
- **`audit`** : `tests/puissance_t8.R:1527` (`controle_chaine()` après correction) et gardes des modes `--familles`, non relus ici.

## 5. Retour

- **Statut** : `complet`. Chaque décision D-16 à D-46 porte un verdict ; les deux plages du `.tex` sont lues jusqu'à leur dernière ligne ; les scripts de mesure n'ont été lus que par passages (§ 1.1).
- **Résultat** : 29 décisions confirmées, 2 renvoyées ; 2 constats de version, tous deux « décision à reconfirmer », importance normale ; 8 défauts mineurs ; aucun défaut bloquant ni majeur. La démonstration de la limite de Durbin-Watson tient ; les classes de puissance et la consigne « une p élevée n'atteste pas l'adéquation » sont ce que les mesures permettent de dire à T = 8 ; les amendements de critères n'ont déplacé aucune lecture.
- **Preuves**
  - *Vérifiées* : § 1.2 (commandes exécutées, sorties relevées) ; citations aux lignes dans les constats ; décomptes des classes sur les deux tableaux F1 et F3.
  - *Hypothèses* : durée de la mesure complémentaire de D. ; argument au premier ordre de la loi en (1 − |ρ|)^½.
  - *Non vérifié* : contenu des bruts `.tsv` ; réexécution des campagnes ; sources réglementaires de la tête de la Partie III ; compilation du `.tex`.
- **Informations manquantes** : journaux de la vérification du contrôle de chaîne (défaut mineur 7) ; journal des agents de S9 (fiche et modèle réellement servis non vérifiables).
- **Décisions non résolues** : AS-1 et AS-2, au mainteneur.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : aucun changement de résultat ; aucun désaccord avec `audit` ni avec un ADR. Un écart avec le tri de S9 : le constat sur « puissance non mesuree » y avait été classé mineur et écarté (ADR 0018) ; je le rends comme décision à reconfirmer parce que son motif (moteur gelé) a disparu. Validité à T = 8 laissée ouverte et déclarée telle : puissance des p de famille de D. et de M2 ; loi en (1 − |ρ|)^½ ; puissance à B infini.
- **Constats hors périmètre** : défaut mineur 2 (formule de DW non centrée), critère E5 au sens strict (la formule affichée n'est pas celle du code), sans effet sur un résultat et corrigé par le texte de la même fiche : je le tiens pour mineur. Aucun autre.
- **Prochaine action recommandée** : porter AS-1 et AS-2 en séance, chacun par sa question ; corriger l'énoncé de D-34 dans la rubrique 2 ; traiter les défauts mineurs 2 à 6 et 8 dans le passage de `docwriter` si une correction du `.tex` est retenue.
