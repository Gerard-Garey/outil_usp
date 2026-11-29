# Revue périodique de clôture de la phase S (S11, étape 2) : matrice de conformité de `regulatory`

> Rapport de `regulatory`, effort `high`, 29/11/2026. Lecture seule : je n'ai écrit aucun fichier du dépôt, ni créé d'issue ni posté de commentaire. Les scripts de contrôle sont restés dans le répertoire de travail temporaire de la session (`/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/verif.R` et `verifD.R`).

## 0. Résultat

**Aucun écart bloquant ni majeur, donc pas de motif d'arrêt.** Pour toute date de référence admise (à partir du 1.1.2020), le moteur calcule exactement ce que prescrivent :
- les art. 218 à 220 ;
- les annexes II et XIV (sous M6) ;
- l'annexe XVII, sections B, C, D et G ;
- les art. 117 et 148, dans leur version d'origine jusqu'au 29.1.2027, puis dans celle du règlement délégué (UE) 2026/269 à partir du 30.1.2027.

Pour chaque formule, le `.tex` est fidèle au rendu graphique du texte.

**Les corrections de S3 et de S6 sont conformes.** Je les ai recalculées par une transcription littérale indépendante (§ 2).

**S10 n'a aucun effet réglementaire (confirmé).** Le test de Bartels et les enveloppes conditionnelles ne touchent aucune fonction du paramètre, aucune table réglementaire et aucun contrôle de recevabilité (§ 3). Entre `b8e79d4` et la tête `5c96890`, `R/` et le `.tex` sont inchangés.

**Tous les écarts mineurs de ma dernière revue complète sont soldés** (matrices de KR, 14/11/2026, lots 1 à 3 ; § 4).

**Constats nouveaux, tous mineurs :**
- **C-1** : l'art. 149 (systèmes de péréquation, segments 1 à 3 de l'annexe XIV) n'est mentionné nulle part. Critère E4 possible ; deux lectures, décrites sans trancher au § 5.
- **C-2 à C-6** : sans critère, ou information seulement.

Une issue est proposée pour C-1 (§ 7).

## 1. Base de la revue

**Arbre.**
- Branche `claude/references-et-cloture`, tête `5c96890`, arbre propre.
- `R/engine.R` : 19 747 lignes.
- `docs/latex/doc_tests_usp.tex` : version 5.0 du 28/11/2026.

**Textes lus.**
- **Version consolidée du 14.11.2024** (xhtml à la racine ; référence de lecture, sans effet juridique propre) :
  - art. 117, 148, 149, 218 et 220 ;
  - annexes II et XIV (▼M6), lues l. 36887-37135 et 81342-81454 ;
  - annexe XVII entière.
  - Les 85 images de l'annexe XVII ont été extraites du xhtml. Celles de B(4)-(6), C(4)-(6), D(4) et D(5) ont été lues en rendu graphique.
- **JOUE L 12 du 17.1.2015** : p. 273 (B(2)(g), B(3)-(5)) et p. 282 (section G), rendues en image et identiques au consolidé ; art. 149 à partir de la p. 94.
- **Règlement délégué (UE) 2026/269** (JO série L du 18.2.2026, PDF à la racine) :
  - p. 25-26 et 29-30 rendues en image : art. 1er, points 29) a) à c) et 39) a) à c) ;
  - p. 93, liste des annexes modifiées ;
  - p. 94, art. 2.
  - Contrôles faits sur l'acte :
    - recherche des points de modification : les art. 19, 116, 147, 149 et 218 à 220 ne sont pas touchés (le point 76 vise les art. 216-217, puis le point 77 l'art. 231) ;
    - p. 93 : les annexes II, XIV et XVII de 2015/35 ne figurent pas parmi les annexes modifiées (points 131 à 148) ;
    - aucune disposition transitoire sur ces articles.

**Contrôles chiffrés** (`charger_moteur()`, `LC_ALL=C.UTF-8`) : voir § 2.

## 2. Vérifications numériques indépendantes

**Sections B et C.** Transcription littérale de B(5), de π_t, de x̄ et de B(6), faite d'après les images. Minimisation par ma propre méthode : grille en δ au pas 1e-3, `optimize` en γ, puis affinage. Comparaison avec `run_engine()` (segment II-1, B = 99).

| Jeu | Méthode, nature, date, déclaration | σ_USP moteur | σ_USP transcription | Écart relatif |
|---|---|---|---|---|
| `donnees_ln.csv` (δ̂ = 1) | primes, brutes, 31.12.2026 | 0,1114524114 | 0,1114524110 | 3,6e-9 |
| idem | primes, nettes, 31.12.2026 (NP 80 %) | 0,1032524114 | 0,1032524110 | 3,9e-9 |
| idem | primes, nettes, 30.1.2027, `reassurance_np = FALSE` (100 %) | 0,1114524114 | 0,1114524110 | 3,6e-9 |
| idem | primes, nettes, 30.1.2027, `reassurance_np = TRUE` (80 %) | 0,1032524114 | 0,1032524110 | 3,9e-9 |
| idem | réserve n° 1, 30.1.2027, `cdd_qualifiante = FALSE` | 0,1073524114 | 0,1073524110 | 3,8e-9 |
| `donnees_ln_interieur.csv` (δ̂ = 0,664) | les mêmes cinq cas | 0,0871308679 / 0,0789308679 / 0,0871308679 / 0,0789308679 / 0,0830308679 | 0,0871308702 / 0,0789308702 / 0,0871308702 / 0,0789308702 / 0,0830308702 | −2,7e-8 à −3,0e-8 |

Les écarts viennent de la précision de mon optimiseur ; δ̂ coïncide à 1e-4.

**Section D.** Transcription littérale de f̂_j, de σ̂²_j (règle de minimum comprise), de Ĉ, de S_j, de S′_j, de Q̂_j, de la MSEP consolidée et de D(4), faite d'après les images. Pour I > J, j'applique la convention (B) : Q_j := 0 pour j ≥ J, C(i,I−i) := C(i,J). Comparaison avec `run_engine()` (II-1, 30.1.2027, `cdd_qualifiante = FALSE`).

| Triangle | MSEP moteur / transcription | R̂ | σ_USP moteur / transcription |
|---|---|---|---|
| `triangle_mw.csv` (8 × 8) | 39 798,0296160152 / identique | 9 140,843438 | 0,049776461289 / identique (écart 6,9e-18) |
| `triangle_mw_trapeze.csv` (8 × 6, I = 7, J = 5) | 17 334,2597283566 / identique | 7 273,531690 | 0,047579706709 / identique (écart 0) |

Dans les deux cas, c = 0,59 (G(1), durée I + 1 = 8, G(3)(c)).

**Règle date de référence → texte applicable → facteur.** Cas exercés sur `engine_valider_declarations()` :

| Cas | Résultat |
|---|---|
| 31.12.2019 | refus (borne M6) |
| 1.1.2020 et 29.1.2027 | « 2019/981 », facteur 0,8 sans condition sur II-1 nettes |
| 30.1.2027, II-1 nettes | `reassurance_np` absente → refus ; TRUE → 0,8 ; FALSE → 1 |
| 30.1.2027, II-2 ou XIV-1 nettes | facteur 1, déclaration non exigée |
| 30.1.2027, brutes ou sans segment | facteur sans objet |
| 30.1.2027, réserve n° 1 ou n° 2 | `cdd_qualifiante` absente → refus ; TRUE → refus ; FALSE → σ(res,s) de l'annexe |

Toute la règle est conforme au texte et aux décisions D-S3-1 à D-S3-10.

## 3. Ce qui a changé depuis la dernière revue complète

| Branche | Objet | Verdict |
|---|---|---|
| S2 (#585, #586, #587) | transcription imprimée de B(4)-(6) et C(4)-(6) (`sec:spec-lognormale`) ; lecture (ii) de B(1)(a) ; art. 219(1)(b), (c) et (2) | **conforme**. Formules identiques à l'image (consolidé et JOUE p. 273-274). Pagination exacte : B(4) p. 273, B(5) p. 273-274, B(6) p. 274, section G p. 282 |
| S3 (#504) | 2026/269 : facteur NP conditionnel, CDD qualifiante, date de référence obligatoire, `TEXTES_APPLICABLES` | **conforme**. Code et `.tex` concordent avec 2026/269, p. 25-26, 29-30 et 94 (relu à l'image) ; chiffrage § 2 |
| S6 (#567, #610) | levée de MW-04, convention (B) pour un trapèze, estimateur direct de σ²_{J−1} pour les résidus et la simulation | **conforme**. MSEP et σ_USP du trapèze égaux au bit à la transcription. L'estimateur direct n'entre ni dans f̂, ni dans Ĉ, ni dans Q̂, ni dans la MSEP, ni dans σ_USP (`mw_ajuster()` l. 13790-13843 ; `.tex` l. 16431-16441) |
| S10 (#48, #386) | test de Bartels (famille E.), enveloppes conditionnelles au régime de δ̂ | **sans effet réglementaire, confirmé**. Fonctions touchées : `usp_bootstrap()`, `usp_tests()`, `engine_plots_data()`, les catalogues Monte-Carlo, `engine_enveloppe_spread()`, etc. Aucune ne calcule le paramètre, une table réglementaire ou un contrôle de recevabilité. Bartels est rattaché à H4 (a) comme lecture de l'outil, non comme exigence du texte (`.tex` l. 12971-13002) : conforme |

## 4. Écarts antérieurs : statut

| Constat (revue, date) | Statut à `5c96890` |
|---|---|
| E-L1-1, domaine après le 30.1.2027 (lot 1, 14/11) | **soldé** par S3 (`TEXTES_APPLICABLES`, `engine_valider_declarations()`) |
| E-L1-2, art. 219(2), (1)(b), (1)(c) absents du `.tex` (lot 1) | **soldé** (`.tex` l. 6289-6303 ; coquille « 2009/13/CE », l. 2968-2970) |
| E-L1-3, motif « (art. 19) » (lot 1) | **soldé** (`R/engine.R` l. 12355) |
| E1, transcription de B(4)-(6) et C(4)-(6) ; E2, y_t et « année de survenance » (lot 2) | **soldés** (`.tex` l. 3895-3904 et 3963-4110) |
| E3 / E-3, phrases de #573 et puce de `sec:mw` (lots 2 et 3) | **soldés** (`.tex` l. 16251-16258 ; la phrase « rappel que la méthode n° 2 reste ouverte » est absente) |
| E-1 / E-2, colonne vide (lot 3) | **soldés** (`.tex` l. 4679-4685) |
| E-4, « VERSION CONSOLIDEE en vigueur » (lot 3) | **soldé** (`grep` vide sur `R/` et `tests/unitaires/`) |
| Point de vigilance V1, γ̂ du démarrage retenu sur une borne, KKT satisfaite par un autre démarrage à l'optimum (lot 2) | **toujours ouvert, sans écart démontré**. `usp_valider_ajustement()` l. 2386-2390 est inchangé ; je ne trouve aucune trace d'un suivi par `actuary` dans `docs/`. Rappelé au § 6 |

## 5. Matrice de conformité

Lignes de `R/engine.R` et du `.tex` à `5c96890`.

### 5.1 Art. 218 à 220

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| 218(1)(a)(i), (ii), (iv) ; (c)(i), (ii), (iv) | `usp_parametre_standard()` 1026-1112 ; `.nature_erreurs()` 700-736 | `sec:segments` 2856-2916 | **conforme**. NP standard (M13) : interprétation tranchée |
| 218(1)(a)(iii), (c)(iii), (b), (d) ; 218(2) à (4) | non couverts | encadré « Portée » 2828-2853 | **conforme** (hors périmètre déclaré) |
| 218(1)(c)(iv) → art. 148(2)(a) | σ(res,s) de l'annexe XIV | anomalie documentée, 2966-2967 | **conforme** |
| 219(1)(a), renvoi à l'art. 19(1)(b) | motif l. 12355 ; ligne « profondeur » 19595-19621 | 2793-2796, 2816-2818, 16362-16364 | **conforme** |
| 219(1)(b), (c), (d), (e) ; 219(2)(a)-(e) | contrôles de forme ; `usp_valider_ajustement()` ; `mw_valider_ajustement()` | 6260-6303 | **conforme** (à la charge de l'entreprise, écrit) |
| 220(1)(a), (b) | méthodes et motifs, 2393-2399 | 2885, 2910 | **conforme** |
| 220(1)(c), (d) | non couverts | Portée | sans objet |
| 220(2) | aucun choix fait par l'outil | 16259-16272 (citation exacte du consolidé, relue) | **conforme** |

### 5.2 Annexes II et XIV, art. 117 et 148, règlements 2019/981 et 2026/269

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| Annexe II, 24 écarts-types (▼M6) | `ANNEXE_II` 88-127 | tableau 2575-2598 | **conforme**, 24 sur 24 (xhtml l. 36887-37135) |
| Annexe XIV, 8 écarts-types (▼M6) | `ANNEXE_XIV` 136-155 | tableau 2600-2615 | **conforme**, 8 sur 8 (xhtml l. 81342-81454) |
| 117(3) d'origine (80 % pour 1, 4, 5 ; 100 % ailleurs) ; 148(3) (100 % par défaut) | `np_standard` 125 et 153 | 2617-2626 | **conforme** (consolidé relu) |
| 2019/981, art. 2 : application au 1.1.2020 | `TEXTES_APPLICABLES` 196-200 ; refus 858-864 | 2555-2573, 2646-2653 | **conforme** (relu à l'image en S3). Le rectificatif L 168 du 25.6.2019, p. 16, est partiellement vérifié : voir C-6 |
| 2026/269, art. 1er, point 29) b) : nouvel art. 117(3), facteur conditionnel | 908-946 | 2666-2701 | **conforme** (p. 25, relu à l'image). Lectures R2-b, R2-d et lecture inclusive : interprétations tranchées, déclarées comme telles |
| Point 29) a) et c) : 117(2)(b), 117(4)-(5), Adjust(NP,s), CDD qualifiante | 947-979 ; libellé 1081-1084 | 2704-2729 | **conforme** (p. 25-26). Condition b) du troisième alinéa et facteur non plafonné à 1 restitués exactement. R-3 laissée ouverte avec refus (D-S3-4) |
| Point 39) a) à c) : art. 148 ; seconde phrase du 148(3) maintenue | XIV : facteur 1 | 2671-2675, 2704-2706 | **conforme** (p. 29-30). Anomalie « quatrième alinéa » du 148(4) bien relevée (2970-2975) |
| Art. 2 de 2026/269 : application au 30.1.2027 | `"2027-01-30"` ; comparaison `debuts <= d` | 2648-2653 | **conforme** (p. 94). Aucune disposition transitoire, confirmé. Date de référence du SCR (R1-a) : interprétation tranchée |
| Art. 149(3) et (4) : écart-type défini par un acte d'exécution pour les activités soumises à un système de péréquation, « en lieu et place » de celui de l'annexe XIV | rien | rien | **C-1, interprétation à trancher** (ci-dessous) |

### 5.3 Annexe XVII, sections A, B et C

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| A(1)(a)-(d), A(2) | `SEGMENTS` 160-170 | 3895-3904 ; 2765 | **conforme** |
| B(1)(a)-(b), dernier alinéa | séries `xt`, `yt` | 3983-4011 ; 6264-6266 | **conforme** ; lecture (ii) tranchée (D-S2-1) |
| B(2)(a), (e), (f) | non vérifiables | 6260-6271 | **conforme** (déclaratif, écrit) |
| B(2)(b) | `engine_valider_donnees()` (motif à la l. 12340 + 53) ; `engine_valider_profondeur()` 12506 | 6284-6287 | **conforme** |
| B(2)(c), B(2)(d) (▼M1) | `NATURES_DONNEES` 680 ; 1043-1071 | 2862-2878 | **conforme** au consolidé ; inversion de 2015 documentée |
| B(2)(g)(i)-(iii) ; (iv) | tests H1-H3 ; `usp_valider_ajustement()` 2377-2443 | `sec:h1` à `sec:h4` | **conforme** ; (iv) lecture (a), tranchée (#188, #227) |
| B(3)(a)-(d) | T = `length(xt)` après troncature, 19008 | 2783-2826 | lecture (A), tranchée (#104) |
| B(4) | `usp_parametre()` 2527-2541 ; T = `fit$T` | 4013-4023 | **conforme** (§ 2) ; formule identique à l'image |
| B(5), B(5)(d), B(5)(d)(ii) | `usp_pi()` 1795-1797 ; `usp_noyau()` 1800-1818 ; `xbar = mean(x)` 2140 | 4025-4043, 4079-4087 | **conforme** (images identiques ; § 2) |
| B(6) et son dernier alinéa | `usp_noyau()` 1808 et 1816 ; `usp_objectif()` 1824-1829 ; `usp_ajuster()` 2138-2233, bornes δ ∈ [0, 1] l. 2153 | 4045-4060, 4088-4101 | **conforme** (identité exacte γ̂ − ln σ̂ = −ln β̂). Bornes de γ : décision de l'outil, tranchée |
| C(1) à C(6) | mêmes fonctions | 4062-4073 ; 6272-6274 | **conforme**. Anomalie σ(prem,s) de C(4)(e) : tranchée, documentée |

### 5.4 Annexe XVII, section D

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| D(1) | `mw_valider_triangle()` 13480 et suivantes | 6275-6277 | **conforme** |
| D(2)(a), (d), (f), (g) | non vérifiables ; `.nature_erreurs()` | 6275-6284, 6000-6001 | **conforme** |
| D(2)(b), (c), (e) | 13491-13498 | 6006-6008 | **conforme**. Le motif D(2)(c) omet « consécutives », remarque déjà faite |
| D(2)(e) avec I > J | avertissement 13676-13684 (MW-04 retiré) | 6009-6021 ; encadré 16327-16383 | convention (B), tranchée (D2 de S6). Indéfinitions exactement décrites : C(i,I−i) pour i < I−J, Q̂_{I−i} pour 1 ≤ i ≤ I−J, S_{I−i} pour 1 ≤ i ≤ I−J−1 |
| D(2)(h)(i)-(iv) | M1 à M3 | 16387-16416 | **conforme** ; formalisations déclarées comme lectures de l'outil |
| D(3) | matrice (I+1) × (J+1) | 15985-15990 | **conforme** |
| D(4) ; D(4)(a), (c), (d) | `mw_parametre()` 14725-14739 (durée I + 1) ; `mw_ajuster()` 13736-13841 | 16017-16022, 16206-16211 | **conforme**, au bit (§ 2) |
| D(4) : refus de R̂ ≤ 0 ; triangle dégénéré | `mw_valider_ajustement()` 14498 et suivantes | 16223-16325 | interprétations tranchées (M4, #192, option (i) de S6) |
| D(5) (forme consolidée) | `mw_msep()` 14287-14335 ; ii = I−J+1..I | 16161-16203 | **conforme**, au bit. Écart avec la forme de 2015 : ADR 0005, documenté (15994-16015) |
| D(5)(d)(ii), règle de minimum ; cas σ̂²_{J−3} = 0 | 13779-13788 | 16024-16159 | **conforme** (lecture littérale, #7) |

### 5.5 Sections E et F, section G

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| Sections E, F1, F2 | non implémentées | Portée | sans objet |
| G(1) barème long ; G(2) barème court | `CRED_LONG` 204-206 ; `CRED_COURT` 209-210 | valeurs citées ponctuellement (2748-2749, 5120-5123, 2823) | **code conforme** (consolidé ▼B et JOUE p. 282, relus à l'image). `.tex` : pas de transcription des barèmes, voir C-2 |
| Affectation (II-1, II-5, II-6 au long ; reste de l'annexe II et toute l'annexe XIV au court) | `usp_bareme_segment()` 451-458 | 2743-2752 | **conforme** |
| « 15 et plus », « 10 et plus » ; refus sous 5 ans ; durée entière | `usp_credibilite()` 402-417 | 799 | **conforme** |
| G(3)(a)-(b) | durée = T retenu | 2783-2826 | lecture (A), tranchée |
| G(3)(c) | I + 1 (14726) | 15975-15977, 16349 | **conforme**, y compris pour un trapèze |
| Barème ou σ saisis | dérogations (#55, #93) | 2754-2780, 2914-2945 | **conforme** (dérogation déclarée). Valeurs de 2773-2780 recalculées : exactes |

### 5.6 Paramètre final

Pour les trois méthodes, `run_engine()` rend `parametre_final$sigma_usp` égal à la formule de l'annexe : l. 19057, 19174-19197 (méthodes lognormales) et 18297-18322 (méthode n° 2). `candidats` ne sert qu'à la restitution. **Conforme.**

## 6. Constats

| N° | Emplacement | Texte de référence | Constat | Gravité | Critère ADR 0018 |
|---|---|---|---|---|---|
| **C-1** | `.tex` `sec:segments` l. 2617-2633 et encadré « Portée » l. 2828-2853 ; `R/engine.R` `ANNEXE_XIV` l. 136-155, `engine_derogations()` l. 19548 et suivantes | art. 149, paragraphes 3 et 4 (consolidé, xhtml l. 14207 et suivantes ; JOUE L 12 à partir de la p. 94) | Pour les activités des segments 1 à 3 de l'annexe XIV soumises à un système de péréquation, quand l'acte d'exécution de l'art. 109 bis, paragraphe 4, de la directive définit un écart-type, l'entreprise l'utilise « en lieu et place » de celui de l'annexe XIV. Si l'activité ne l'est qu'en partie, une moyenne pondérée par les volumes s'applique. L'outil prend toujours l'annexe XIV comme valeur réglementaire. Une saisie de la valeur de l'art. 149 est restituée comme dérogation « non conforme ». Le `.tex` n'en dit rien. **Deux lectures** : (a) l'art. 218(1)(c)(i), (ii) et (iv) ne vise que l'art. 148 : le paramètre remplaçable reste celui de l'art. 148, et l'outil n'est pas en défaut, mais sa portée devrait le dire ; (b) l'art. 149(3)-(4) substitue la valeur « aux fins du calcul » de l'art. 148(1) : pour ces activités, le paramètre standard du mélange de B(4) et C(4) est la valeur de l'art. 149, et la restitution « non conforme » prête au règlement ce qu'il ne dit pas. Je ne tranche pas (`actuary`, puis le mainteneur). Aucun effet sur les six cas de référence. Le règlement 2026/269 ne modifie pas l'art. 149 | mineur | **E4 possible** (sous (b) : valeur réglementaire et conformité restituées à tort) ; sinon aucun |
| C-2 | `.tex` `sec:segments` (l. 2743-2780) | annexe XVII, G(1) et G(2) (JOUE p. 282) | Les tables `CRED_LONG` et `CRED_COURT` sont conformes, mais le `.tex` ne transcrit pas les deux barèmes, alors qu'il transcrit les annexes II et XIV. Les valeurs qu'il cite sont exactes. Défaut de traçabilité, non de justesse : même nature que l'E1 du lot 2, traité en S2 | mineur | aucun (silence, pas d'affirmation fausse) |
| C-3 | `R/engine.R` l. 5-6 (en-tête) | — | L'en-tête annonce les méthodes des sections B et C seulement, alors que la section D est implémentée (section 10 du fichier). Commentaire incomplet, sans règle de calcul | mineur | aucun |
| C-4 | `R/engine.R` l. 46 | ADR 0005 | « Version en vigueur » devant la version consolidée du 14.11.2024 ; la suite de la phrase qualifie correctement cette version (« référence de lecture, sans effet juridique propre »). Ambiguïté de forme seulement ; les valeurs des annexes II et XIV restent les mêmes après le 30.1.2027 | mineur | aucun |
| C-5 | `R/engine.R` l. 13682-13683 (avertissement de trapèze) | convention de citation, `.tex` l. 3874-3892 | « annexe XVII, section D, point (2)(d) » au lieu de « paragraphe 2, point d) » ou « D(2)(d) ». Même remarque de forme que pour l'ancien MW-04 | mineur | aucun |
| C-6 | `.tex` l. 2560-2561 | 2019/981 | Le rectificatif « JO L 168 du 25.6.2019, p. 16 » est partiellement vérifié. Son existence, sa référence, sa version française et son objet (une probabilité de défaut de 0,01 %, donc un autre article que les points 66) et 74)) sont confirmés par la recherche. Le caractère de « seul » rectificatif visant la version française n'est pas vérifié | information | aucun |
| V1 | `usp_valider_ajustement()` l. 2386-2390 ; `usp_ajuster()` l. 2162, 2192-2193 | B(6) | Rappel de la vigilance du lot 2 : si le démarrage retenu a γ̂ sur une borne et qu'un autre démarrage à l'optimum satisfait KKT, le calcul est accepté avec σ̂ du démarrage retenu. Atteignabilité non mesurée ; pas d'écart démontré. Question pour `actuary` | — | aucun en l'état (E1 si le cas est atteignable et si σ̂ diffère sensiblement) |
| O-1 | `.tex` l. 6039-6040 | D(5)(d)(ii), D(2)(h)(iv) | La justification de la positivité des cumuls pourrait citer ces deux appuis (observation déjà faite au lot 3) | — | aucun |

**Interprétations déjà tranchées, non rouvertes :**
- facteur NP standard sur données nettes (M13) ;
- lecture (A) de la durée de crédibilité (#104) ;
- σ(res,s) en C(4)(e) ;
- dérogations de σ et de barème (#55, #93) ; barème court par convention sans segment ;
- lecture (a) de B(2)(g)(iv) et C(2)(e)(iv), bornes de γ (#188, #227) ;
- lecture (ii) de B(1)(a) (D-S2-1) ;
- refus de R̂ ≤ 0 (M4) ; triangle dégénéré (#192, option (i) de S6) ; cas σ̂²_{J−3} = 0 (#7, #21) ;
- convention (B) pour un trapèze (D2 de S6) ; estimateur direct de σ²_{J−1}, convention sans effet sur σ_USP ;
- R1-a, R2-b, R2-d ; lecture inclusive de « pour ce segment précis » ;
- R-3 ouverte, avec refus en présence d'une CDD qualifiante (D-S3-4).

## 7. Issue proposée (C-1), à créer sur accord du mainteneur ; non créée

Recherche de doublons :
- les 5 issues ouvertes (#377, #388, #463, #501, #630) ont été relues ;
- recherche REST « péréquation » et « article 149 » sur toutes les issues : aucun doublon (#347, seul résultat, porte sur Rosner).

**Titre** : docs/moteur: art. 149 (systèmes de péréquation, annexe XIV, segments 1 à 3) — écart-type standard « en lieu et place » de l'annexe XIV, absent de la portée de l'outil

**Libellés** : `bug`, `needs-triage`

**Corps** :

> *Rédigé par l'agent regulatory (IA).*
>
> ## Constat (revue périodique de clôture de la phase S, S11, étape 2, tête `5c96890`)
> - Règlement délégué (UE) 2015/35, art. 149, paragraphes 3 et 4 (version consolidée du 14.11.2024, référence de lecture ; JOUE L 12 du 17.1.2015, à partir de la p. 94) : quand l'acte d'exécution adopté en vertu de l'art. 109 bis, paragraphe 4, de la directive 2009/138/CE définit un écart-type pour le risque de primes (paragraphe 3) ou de réserve (paragraphe 4) en santé non-SLT des activités soumises à un système de péréquation, « les entreprises d'assurance utilisent cet écart type en lieu et place de l'écart type […] du segment figurant à l'annexe XIV ». Si l'activité du segment n'y est soumise qu'en partie, la valeur applicable est une moyenne pondérée par les volumes.
> - L'outil retient toujours l'écart-type de l'annexe XIV comme valeur réglementaire (`R/engine.R`, `ANNEXE_XIV` l. 136-155, `usp_parametre_standard()`). Une saisie de la valeur de l'art. 149 est restituée par `engine_derogations()` comme dérogation non conforme. Le `.tex` (`sec:segments`, l. 2617-2633 ; encadré « Portée », l. 2828-2853) ne mentionne pas l'art. 149.
> - Le règlement délégué (UE) 2026/269 ne modifie pas l'art. 149.
>
> ## Deux lectures (à trancher : avis d'`actuary`, puis le mainteneur)
> - **(a)** L'art. 218(1)(c)(i), (ii) et (iv) ne vise que l'art. 148 : le paramètre remplaçable par un paramètre propre reste celui de l'art. 148 et de l'annexe XIV. L'outil est conforme, mais sa portée doit dire que les activités soumises à un système de péréquation sont hors de son champ, ou que leur paramètre standard n'est pas restitué.
> - **(b)** L'art. 149(3)-(4) substitue la valeur « aux fins du calcul » de l'art. 148(1) : pour ces activités, le paramètre standard du mélange de B(4) et C(4) (et de D(4)) est celui de l'art. 149. Dans ce cas, la valeur réglementaire et la colonne « conforme » restituées pour une saisie de cette valeur sont fausses.
>
> ## Effet
> Aucun σ_USP, aucune p-value et aucun verdict ne changent sur les six cas de référence (aucun cas n'est soumis à un système de péréquation). Sous (b), la conformité restituée d'un σ saisi change pour les activités concernées (critère E4 de l'ADR 0018).
>
> ## Attendu (selon la lecture retenue)
> - Sous (a) : une phrase dans l'encadré « Portée » de `sec:segments`, circuit 4 (`docwriter`, puis `regulatory`).
> - Sous (b) : circuit 2 (lecture de `regulatory`, avis d'`actuary`, décision du mainteneur, `coder-approfondi`, `audit`, contrôle de `regulatory`, `docwriter`).
>
> Refs #55, #93 (σ saisi comme dérogation).

## 8. Synthèse

- **Bloquant ou majeur** : aucun.
- **Conformité chiffrée** :
  - méthodes lognormales : σ_USP égal à une transcription indépendante à 3e-8 près, sous les deux textes applicables ;
  - méthode n° 2 : σ_USP égal à une transcription indépendante au bit, sur un carré et sur un trapèze.
- **S3, S6 et S10 contrôlées** : conformes ; S10 sans effet réglementaire.
- **Constats** : C-1 (mineur, E4 possible, issue proposée) ; C-2 à C-6, V1 et O-1 (mineurs ou information, aucun critère en l'état), à trier par la session.
- **Couverture** : chaque paragraphe a un verdict, à savoir :
  - art. 218 à 220 ;
  - les 32 écarts-types des annexes II et XIV ; art. 117 et 148, versions d'origine et de 2026/269 ; art. 2 de 2019/981 et de 2026/269 ;
  - annexe XVII, sections A, B(1)-(6), C(1)-(6), D(1)-(5), E et F (sans objet), G(1)-(3).

Sources externes :
- [Rectificatif au règlement délégué (UE) 2019/981, JO L 168 du 25.6.2019, p. 16 (copie sur legislation.gov.uk)](https://legislation.gov.uk/eur/2019/981/pdfs/eurcs_20190981_en_001.pdf?view=plain)
- [Notice du même rectificatif (Office des publications)](https://op.europa.eu/cs/publication-detail/-/publication/bcb63a01-aa17-11ea-bb7a-01aa75ed71a1/language-fr)
- [Mention du rectificatif (Latvijas Banka)](https://uzraudziba.bank.lv/en/law/insurance/eu-regulations-en-2/corrigendum-to-commission-delegated-regulation-eu-2019-981-of-8-march-2019-amending-delegated-regulation-eu-2015-35-supplementing-directive-2009-138-ec-of-the-european-parliament-and-of-the-counci/)

Fichiers concernés :
- `/home/user/outil_usp/R/engine.R`
- `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`
- `/home/user/outil_usp/TEXTE consolidé_ 32015R0035 — FR — 14.11.2024.xhtml`
- `/home/user/outil_usp/Règlement délégué.pdf`
- `/home/user/outil_usp/Règlement délégué 2026-269.pdf`
- Scripts de contrôle (hors dépôt) : `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/verif.R` et `/tmp/claude-0/-home-user-outil-usp/5b29e820-80d1-52aa-840f-147729c88a3f/scratchpad/verifD.R`
