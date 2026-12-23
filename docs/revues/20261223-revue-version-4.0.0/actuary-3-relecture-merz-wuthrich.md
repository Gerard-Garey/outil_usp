# Revue de version 4.0.0, étape 4 — relecture de fond « Merz-Wüthrich »

*Rédigé par l'agent `actuary-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « Merz-Wüthrich », le 23/12/2026.* Rien n'a été écrit dans le dépôt ; aucune issue ni aucun commentaire n'a été créé. Préfixe des constats : **AM**.

**En bref.** Les quinze décisions du lot portent un verdict : quatorze sont confirmées, une (D-2) est renvoyée au constat AM-1. Je ne relève aucun défaut bloquant ni majeur. La solution (b) de D-1 est défendable, et la relecture lui apporte un argument de plus, mesuré au bit près : sous (b), un trapèze dont la colonne J−1 est exactement dégénérée donne, réplication par réplication, les statistiques simulées du même trapèze privé de sa dernière colonne. Cette propriété n'est écrite nulle part ; elle permet de dire mieux que « niveau non mesuré » dans le cas dégénéré (AM-1). Le document dit ce que fait le code sur tout ce que j'ai confronté, à quatre imprécisions mineures près.

**État relu.** Branche `claude/revue-version-4.0.0`, tête `4943054` au moment des mesures (le brief donne `749cb1e` ; `git diff --stat 749cb1e HEAD` ne montre que `docs/revue-de-version.md`). `R/engine.R` : md5 `393cfe9d2ff8b4c1f355baf681a83740`. R 4.3.3, `LC_ALL=C.UTF-8`. `git status --porcelain` vide après chaque mesure.

**Légende.** [V] vérifié (source relue à la ligne citée, ou commande exécutée et sortie lue) ; [H] hypothèse ; [NV] non vérifié. Nature d'une conclusion : **exacte**, **approximation numérique**, **constat de simulation**.

---

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- `docs/latex/doc_tests_usp.tex`, l. 6709 à 7129 (`sec:boot-mw`) et l. 16051 à 19763 (cadre et spécification de la méthode, hypothèses M1 à M6), par tranches consécutives, jusqu'à la dernière ligne de chaque plage.
- `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md` (376 lignes, annotation du 26/11/2026 comprise).
- `docs/revues/20261125-a3-creneau/` : `actuary-1-specification-620.md`, `actuary-2-lecture-mesure-620.md`, `actuary-3-visa-tex-620.md`, `regulatory-1-conformite-620.md`.
- `docs/revues/20261126-s8-outillage/actuary-tableau-470.md`.
- `docs/tableaux/20261126-issue620-colonne-jm1-degeneree.md` et `docs/tableaux/20261126-issue470-independance-tj.md`.
- Export : `issue-620.md`, `issue-470.md`, `pr-623.md` (corps, deux handoffs).
- Brief commun de l'étape 4, `docs/agents/revue-de-version.md`, `docs/revue-de-version.md` (rubrique 1, signalements, lignes D-1 à D-15).

**En partie**
- `R/engine.R` : l. 5026-5062 (`engine_p_mc()`), 13940-14069 (`mw_ajuster()` fin, `.mw_sigma2_residus()`, prédicat de dégénérescence), 14270-14394 (règle de simulation, cas, gabarits et légendes), 16300-16349 (`mw_famille_alpha()`), 16640-16950 (simulation d'un triangle, retirage, vivier, `mw_bootstrap()`). Le reste du moteur n'est pas relu.
- `docs/suivi-documentation/III-M.md` : entrées `mw:m1a` (l. 222) et `mw:m1d` (l. 265-288).
- `CONTEXT.md` : entrée « σ des résidus (Merz-Wüthrich) » (l. 265) et son _Avoid_.
- `docs/feuille-de-route.md`, § 4 : lignes E-26/11 (PA-1 d'A3), E-26/11 (PA-2 d'A3), E-26/11 (visa des verdicts d'A3) (l. 5658-5660) ; extrait Q-77-4 de E-26/11 (Q-77).
- `pr-626.md` : lignes relatives à #470.
- `docs/latex/doc_tests_usp.tex`, hors plage : index des fonctions, l. 1843-1856 et 1920-1925 (cités par D-1).
- `tests/unitaires/test_merz_wuthrich_trapeze.R`, l. 632-662 (non-régression de la piste (b)).
- `docs/exigences.md` : titres et passages du § 2 (rigueur statistique) ; `.claude/rules/moteur.md` (dans le contexte).

**Non lu**
- `docs/revues/20261125-a3-creneau/README.md` et `mesure-620/` (script et sortie brute : connus par la lecture d'`actuary-approfondi` et par le tableau avant / après, non rouverts).
- Les cinq rapports d'inventaire de l'étape 2 (les décisions ont été examinées sur leurs sources).
- Le reste du `.tex`, du moteur, de `CONTEXT.md`, de la feuille de route et de `III-M.md`.

**Non revérifié dans cette consultation**
- Les formules de D(4) et D(5) en rendu graphique : je m'appuie sur l'ADR 0005 et sur la matrice de `regulatory` (D-1 est aussi dans son lot).
- Les références bibliographiques de la plage (Mack 1993, 1994, 1997, 1999 ; Venter 1998 ; Cook et Weisberg 1982 ; Davison et Hinkley 1997 ; Chang et Hall 2015 ; Frisch et Waugh 1933 ; Rosner 1983 ; Merz et Wüthrich 2008) : pages et citations **non rouvertes à la source** [NV]. Elles sont antérieures à la version ; aucune n'a été ajoutée dans la plage par les décisions du lot.
- Les taux de rejet cités d'après des fichiers de `docs/tableaux/` autres que les deux du lot (#206, #276, #297, #309, #307, #387, #610, #612) : non confrontés à leurs fichiers [NV].

### 1.2 Mesures exécutées

Scripts hors dépôt, sous `/tmp/claude-0/s/684373063455/scratchpad/am/` ; moteur chargé par `charger_moteur("R/engine.R", dans = NULL)` ; substitutions posées dans l'environnement du moteur (ADR 0016) et retirées par `tryCatch(finally = )`, identité de la liaison contrôlée après chaque variante. Sorties complètes en annexe.

| Mesure | Objet | Résultat | Durée |
|---|---|---|---|
| A | Sous (b), trapèze à colonne J−1 exactement dégénérée (T1, 8 × 6 ; T2, 8 × 5) contre le même trapèze privé de sa dernière colonne, flux de tirage aligné (un `sample()` consommé sans emploi) ; `mw_bootstrap()`, B = 999, graine 20260831 | 12 colonnes de `stats_boot` `identical()` sur 12 ; Alpha multipliée par Σ′n/Σn (22/25 ; 18/22), écart relatif ≤ 1,3·10⁻¹² ; 13 `p_mc` identiques | ≈ 25 s |
| B | Colonne J−1 dégénérée à la tolérance (estimateur direct de l'ordre de 10⁻²¹), premier et second volet du prédicat ; p d'Alpha avec et sans la colonne, journal de `mw_famille_alpha()` | colonne dégénérée dans 254 à 918 réplications sur 999 seulement ; amplitude simulée ≤ 1,6·10⁻¹³ ; 0 réplication discordante ; rangs identiques | ≈ 40 s |
| C | Valeurs numériques du `.tex` recalculées (puissances de Student décentrées, multiplicateurs m_n, quantile de Cauchy, moments de Z, trois p_min) | toutes retrouvées à la précision imprimée | < 1 s |
| D | `run_engine()` sur T1 et T2 au moteur de tête, graines 20260831 et 20261125 : chiffres de `mw:m1d` (rubrique 7), textes du cas « degenere », σ_USP, intervalle bootstrap | identiques au tableau du 26/11/2026 et au `.tex` | ≈ 60 s |
| E | `mw_bootstrap()` du moteur de tête contre le moteur de départ de la version (`3dae8bb`, md5 `723277dd…`, égal à celui de la fusion d'A2 `1abac22`), cinq géométries non dégénérées (8 × 8, 8 × 7, deux 8 × 6, 8 × 5), B = 499 | `stats_boot`, `p_mc` et `sigma_boot` `identical()` dans les cinq cas | ≈ 40 s |

### 1.3 Réponses aux points que la session demande de ne pas laisser sans réponse

**(1) La solution (b) de D-1 est-elle défendable devant l'ACPR comme convention de l'outil ?** Oui.
- **σ_USP n'en dépend pas** : propriété **exacte** (`mw_parametre()` ne reçoit pas le bootstrap), remesurée au moteur de tête sur T1 et T2 (0,04757970671 et 0,04948541798, mesure D) [V]. Le livrable réglementaire n'est pas touché ; la règle de minimum reste dans la MSEP, σ_USP, l'`estim` de M6 et le σ* de chaque réplication (`R/engine.R:16900-16902`, `mw_msep(ab)` sur le triangle réajusté) [V].
- **La loi de simulation redevient cohérente avec la donnée** : une colonne observée sans dispersion est tirée sans dispersion. Sous l'état antérieur, la colonne observée était de probabilité pratiquement nulle sous la loi de référence (0 réplication dégénérée sur 999 sur T1 et T2 : tableau de preuve de l'issue #620 ; remesure consignée à `III-M.md`, entrée `mw:m1d`).
- **Argument nouveau, mesuré (mesure A)** : sous (b), les treize statistiques simulées d'un trapèze à colonne J−1 exactement dégénérée sont, réplication par réplication, celles du trapèze privé de sa dernière colonne (douze identiques au bit, Alpha à un facteur constant près). C'est le sens qu'un lecteur attend d'une colonne « qui ne porte aucune information » : la batterie est celle des colonnes qui en portent. Voir AM-1.
- **Pas de saut au bord de la tolérance** : juste au-dessus comme juste en dessous du seuil 10⁻¹², la colonne est tirée avec son estimateur direct. Sous l'état antérieur, la loi de simulation changeait d'un côté à l'autre (spécification, § 1.2).
- **La qualification « convention de l'outil, non réglementaire » est écrite partout où la simulation est décrite** : `.tex` l. 6742, 16546 et 19596-19598 ; mention M6 et légende `usage_sigma` restituées (mesure D) ; `CONTEXT.md:265` [V].

Ce qu'il faut dire avec, dans le dossier : (i) le choix entre (b) et (a) est un jugement de doctrine que la mesure ne tranchait pas (les deux pistes donnent les mêmes p) ; (ii) dans le cas dégénéré, la batterie ne dit rien de la colonne J−1, alors que σ_USP garde pour elle la variance de la règle, par prescription ; (iii) l'effet sur σ_boot et sur l'intervalle bootstrap est un constat de simulation à deux graines (jusqu'à 0,39 % et 0,24 % en relatif), sans borne, et la couverture de l'intervalle n'est pas mesurée dans ce cas.

**(2) Le document dit-il exactement ce que fait le code ?** Oui, sur tout ce que j'ai confronté [V] :

| Ce que dit le document | Ce que fait le code |
|---|---|
| `sec:boot-mw`, l. 6737-6742 : sur un trapèze, la colonne J−1 est tirée avec l'estimateur direct, pour toute la simulation | `R/engine.R:16867-16868` (`aj_sim$sigma2[aj$J] <- aj$sigma2_Jm1_direct`), `:16890` (seul `.mw_tirer_triangle_valide()` lit `aj_sim`) |
| l. 6748 : carré, simulation avec la valeur de la règle | `R/engine.R:14303-14304` (prédicat faux sans `sigma2_Jm1_direct`) |
| l. 6748-6751 : colonne dégénérée, tirée avec son estimateur direct | même prédicat, vrai pour tout trapèze |
| Index, l. 1845-1853 et 1920-1925 : prédicat, trois cas, gabarits | `R/engine.R:14303-14304`, `:14316-14319`, `:14334-14361` |
| `mw:m6sig`, l. 19591-19598 : gabarit selon le cas, « aucun résidu retenu ; l'estimateur sert aussi à la simuler » | gabarit restitué, relu sur T1 et T2 (mesure D) |
| `mw:m1d`, l. 17750-17754 : p 0,007 et 0,010 ; M1 0,015 et 0,019 ; p globale 0,027 et 0,023 | mesure D, moteur de tête : mêmes valeurs |

Restent quatre imprécisions, toutes mineures (§ 3, m-2 à m-5), dont trois déjà relevées et écartées dans la PR #623.

**(3) Les affirmations du `.tex` sur l'effet d'une colonne dégénérée (D-13) sont-elles prouvées ou observées ?** Les deux, selon la phrase ; il faut les séparer.

- *« A observée et simulées sont multipliées par Σ′n_j/Σ_j n_j » et « la p-value, la p de famille de M1 et la p globale n'en sont pas modifiées, à des égalités près »* : **exact sous une prémisse**, puis **approximation numérique bornée**.
  - Si l'amplitude de la colonne est nulle à l'observé et dans chaque réplication, A = (Σ′n/Σn)·A^sans partout : les rangs sont les mêmes, donc la p d'Alpha (comptage `s >= obs`, `R/engine.R:5045`) et les deux p de lecture conjointe (minP sur les rangs). Exact.
  - La prémisse est **exacte à l'arrondi près** quand l'estimateur direct vaut 0 : `nv <- Cij * aj$f[j + 1] + e * sg * sqrt(Cij)` avec `sg = 0` (`R/engine.R:16670`), d'où un facteur simulé égal à f̂ à un ulp près. Mesuré : amplitude simulée ≤ 3,9·10⁻¹⁶, colonne dégénérée dans 999 réplications sur 999 (mesure B, T2 exact).
  - Quand la colonne est dégénérée sans être constante (écart relatif ε ≤ 10⁻¹² par le premier volet, jusqu'à (n − 1)·10⁻¹² par le second), l'estimateur direct vérifie σ̂² ≤ S f̂² ε²/(n − 1), et l'amplitude simulée est au plus 2·|e|_max·ε·√(S/((n − 1)·min C*)), soit quelques 10⁻¹² à 10⁻¹¹ à T = 8 (raisonnement d'échelle, [V] par l'algèbre, borne non serrée). La perturbation relative de A est alors de l'ordre de 10⁻⁹ au plus. Mesuré (mesure B) : amplitude simulée ≤ 1,6·10⁻¹³, perturbation relative de A ≤ 2,5·10⁻¹⁰, alors que la réplication la plus proche de l'observé en est à 3·10⁻³ en relatif ; 0 discordance, rangs identiques avec et sans la colonne. **Constat de simulation** sur quatre triangles construits, qui confirme la borne sans la remplacer.
  - « de l'ordre de la tolérance » est donc un peu court : la perturbation porte sur A à 10⁻⁹ ou 10⁻¹⁰ en relatif, non à 10⁻¹². Sans effet pratique ; voir m-2.
- *« dégénérée dans chaque réplication mesurée »* : **constat de simulation**, vrai des colonnes exactement dégénérées de la rubrique 7 seulement. Sur une colonne dégénérée à la tolérance, le prédicat n'est vrai que dans 918, 582 et 254 réplications sur 999 (mesure B). Le `.tex` restreint bien la phrase par « mesurée » ; l'affirmation de portée générale est celle de `sec:boot-mw` (« la garde d'amplitude négligeable »), qui est la bonne.
- *L'ancienne « propriété exacte » d'écart conservateur* (p ≥ p sans la colonne) décrivait le moteur antérieur ; elle est sortie du texte à juste titre et conservée au suivi (`III-M.md`, entrée `mw:m1d`).

### 1.4 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-1 | confirmée | σ_USP inchangé (exact, remesuré) ; loi de simulation cohérente avec la colonne observée ; batterie réduite exactement à celle du trapèze tronqué (mesure A) ; pas de saut au bord de la tolérance ; convention dite non réglementaire aux cinq endroits relus ; document conforme au code (§ 1.3). L'élément nouveau est porté par AM-1. |
| D-2 | → AM-1 | « Niveau non mesuré, validité non tranchée » est exact mais dit moins que ce qui se démontre : le cas se ramène au trapèze privé de sa dernière colonne. |
| D-3 | confirmée | Le verdict est une fonction de α, entrée admissible sur ]0 ; 0,30[ ; rien ne privilégie 0,10 dans le moteur (`add()`, règle ECHEC si p < α/2, ALERTE si p < α). Corollaire à porter à `architect` (§ 4). |
| D-4 | confirmée | Effet mesuré et écrit (`.tex` l. 17752-17754) ; remesuré au moteur de tête : M1 0,015 et 0,019, p globale 0,027 et 0,023 (mesure D). |
| D-5 | confirmée | Protocole apparié par substitution, contrôles d'intégrité, deux graines, critères écrits avant. Limite : tous les triangles sont exactement dégénérés (estimateur direct nul, ou 10⁻²⁸) ; le cas « dégénéré à la tolérance » n'a été couvert qu'après coup (scénario adverse de l'audit, PR #623 ; mesure B ici), sans changer la conclusion. |
| D-6 | confirmée | Règle écrite avant la mesure ; l'ordre (b) puis (a) est un jugement de doctrine, que la mesure A et l'absence de saut au bord de la tolérance soutiennent. Exclure la grandeur de Δp des critères est cohérent avec D-3. |
| D-7 | confirmée | Sans objet depuis PA-2 ((a) non retenue) ; `NA` et ligne « non applicable » plutôt qu'une valeur fabriquée (0/0) : conforme à l'ADR 0001. |
| D-8 | confirmée | (a) et (b) donnent les mêmes p (lecture, H3 ; rangs identiques, mesure B) ; (a) coûtait un contrat partagé et changeait la restitution sur tout triangle à colonne dégénérée, carrés compris. Reste assumé : A restituée diluée par Σ′n/Σn (22/25 et 18/22 mesurés), dit au `.tex` l. 17688-17689. |
| D-9 | confirmée | Textes restitués relus au moteur de tête (mesure D) : identiques au § 4.3 de la lecture, « par convention de l'outil, non réglementaire » présent ; l'annotation précède bien le code (`36e2041` avant `32d9895`). |
| D-10 | confirmée | Le sens du changement est exact : p_avant ≥ p sans la colonne, et p_après lui est égale (mesures A et B). Les verdicts plus sévères sont donc les bons ; les intervalles d'α sont des constats à une graine (autre graine : ]0,005 ; 0,008] ∪ ]0,010 ; 0,016] et ]0,006 ; 0,046]). |
| D-11 | confirmée | Chiffres reproduits au moteur de tête : p d'Alpha 0,007 et 0,010 (0,005 et 0,006 à la graine secondaire), M1, p globale, intervalle bootstrap égal au tableau à sept chiffres (mesure D). |
| D-12 | confirmée | Requalification juste : écarts appariés, sens de l'effet sur p exact, grandeur fonction de la graine. Aucun « 0,25 % » ne subsiste comme borne dans le `.tex` (recherche du motif : aucune occurrence dans la plage). |
| D-13 | confirmée | Propriété exacte sous prémisse, prémisse exacte à l'arrondi quand l'estimateur direct est nul, borne d'échelle sinon ; vérifiée par les mesures A et B (§ 1.3, point 3). Une précision de rédaction : m-2. |
| D-14 | confirmée | Refaire la mesure sur arbre propre et garder l'ancien tableau est la bonne conduite. Exécution incomplète : le `.tex` cite encore le tableau du 06/11 (§ 3, m-1). |
| D-15 | confirmée | `diff` des deux tableaux refait : seules cinq lignes d'en-tête (date, plan, commit, md5 du script, md5 du moteur) et la durée diffèrent ; synthèse et détail identiques au caractère près. |

Quatorze décisions confirmées, une renvoyée (D-2 → AM-1).

---

## 2. Constats de version

### AM-1 — Colonne J−1 dégénérée d'un trapèze : le document dit « niveau non mesuré », alors que le cas se ramène exactement au trapèze privé de sa dernière colonne

- **Nature** : décision à reconfirmer. Rien n'est faux. La décision D-2 (déclarer le niveau non mesuré, ne pas faire la mesure jugée possible) était prudente ; une propriété que personne n'avait formulée permet de dire davantage, sans mesure longue.
- **Importance** : normale. Aucun résultat ne change ; c'est ce que le dossier affirme de la validité à T = 8 dans ce cas qui change, dans le sens d'une affirmation plus forte et plus précise.
- **Objet** : D-2 ; par ricochet D-1 et D-13. Emplacements : `docs/latex/doc_tests_usp.tex`, `sec:boot-mw`, « Statut », l. 6777-6781 ; fiche `mw:m1d`, rubrique 6, l. 17678-17690 ; ADR 0005, annotation du 26/11/2026, « Statut épistémique » (l. 350) ; lecture d'A3, § 6, m4.

**Constat et preuve.**

1. *Ce qui est écrit.* `sec:boot-mw`, l. 6778-6781 : « son niveau n'est connu que par le constat de simulation sous un plan de §\ref{sec:trapeze-niveau} […] ; il n'est pas mesuré quand la colonne J−1 est dégénérée ». ADR 0005, l. 350 : « le niveau du test dans le cas dégénéré n'est pas mesuré ». La lecture d'A3 (§ 6, m4) jugeait une mesure possible sous un modèle de Mack à σ_{J−1} = 0, et ne la demandait pas.

2. *Ce qui se démontre* [V, lecture du code ; **exact**, à l'ordre des tirages près]. Soit un trapèze I × J dont la colonne J−1 est exactement dégénérée, et le trapèze I × (J−1) obtenu en lui retirant sa dernière colonne.
   - Les douze statistiques autres qu'Alpha écartent la colonne par l'ensemble figé, à l'observé et dans chaque réplication ; le vivier ne contient aucun de ses résidus (`R/engine.R:16855`).
   - Les colonnes 0 à J−2 sont tirées de la même façon dans les deux triangles : dans le trapèze complet, la colonne J−2 est tirée avec son σ̂²_{J−2} (première ligne de D(5)(d)(ii)) ; dans le trapèze tronqué, où elle devient la dernière, avec son estimateur direct, qui est la même formule sur les mêmes facteurs (`R/engine.R:13942-13943`).
   - La colonne J−1 du trapèze complet, tirée avec un écart type nul, n'alimente rien d'autre.
   - Seul diffère le nombre d'appels à `sample()` par triangle (un de plus dans le trapèze complet), donc le flux pseudo-aléatoire, non la loi.

   Les treize statistiques simulées ont donc la même loi dans les deux triangles, Alpha à un facteur Σ′n/Σn près, qui ne change aucun rang. Les treize p de Monte-Carlo, les p de famille et la p globale sont, en loi, celles du trapèze tronqué.

3. *Mesure, au bit près* (mesure A ; flux aligné en faisant consommer au trapèze tronqué le tirage manquant ; `mw_bootstrap()`, B = 999, graine 20260831, moteur de tête) :

   ```
   -- T1 (8 x 6) : I = 7, J = 5 ; colonne J-1 degeneree : TRUE ; cas : degenere ; regle = 0.141928 ; direct = 0 ; tronque : J = 4
      stats_obs, 12 autres cles : identical = TRUE ; ecart relatif max = 0
      Alpha observee : 0.001080167413 (complet) ; 0.001227462969 (tronque) ; rapport = 0.880000000000 ; Sigma'n/Sigma n = 22/25 = 0.880000000000
      stats_boot, 12 autres cles : colonnes identical() : 12 sur 12 ; ecart relatif max sur les 999 replications : 0
      stats_boot, Alpha(complet) contre (Sigma'n/Sigma n) x Alpha(tronque) : ecart relatif max = 4.78e-13
      p_mc identiques sur les 13 cles : TRUE
   -- T2 (8 x 5) : I = 7, J = 4 ; [...] tronque : J = 3
      stats_boot, 12 autres cles : colonnes identical() : 12 sur 12 ; [...] Alpha [...] ecart relatif max = 1.34e-12
      p_mc identiques sur les 13 cles : TRUE
      sigma_boot (complet ; tronque) : mediane 0.019373 ; 0.017930
   ```

   `sigma_boot` diffère, comme attendu : la MSEP du trapèze complet garde la variance de la règle pour la colonne J−1.

4. *Conséquence sur le niveau.* Sous un modèle de Mack où σ_{J−1} = 0 (seul modèle qui produit la colonne dégénérée), le niveau de chaque ligne sur un trapèze I × J est celui de la même ligne sur le trapèze I × (J−1) du même modèle. Ce niveau est **déjà un constat de simulation sous un plan** pour les géométries 8 × 5 et 8 × 6 (mesure de #612, `sec:trapeze-niveau`), donc pour un 8 × 6 ou un 8 × 7 à dernière colonne dégénérée. Il reste non mesuré pour un 8 × 5 dégénéré, qui se ramène à un 8 × 4 : géométrie que l'outil refuserait en entrée (D(2)(c), J + 1 ≥ 5) et sur laquelle aucune mesure n'existe.

5. *Limites de la preuve.* Mesure sur deux triangles construits ; l'égalité au bit vaut pour une colonne exactement dégénérée et sans triangle retiré. Pour une colonne dégénérée à la tolérance, les douze autres statistiques restent identiques par construction (ensemble figé) et Alpha ne s'écarte que de 2,5·10⁻¹⁰ en relatif au plus (mesure B). Le niveau des géométries 8 × 5 et 8 × 6 reste lui-même un constat sous un plan, non transposable ; aucun théorème ne couvre ces tests bootstrap à T = 8. La mesure E montre par ailleurs que le bootstrap du moteur de tête est identique au bit à celui du moteur de départ de la version sur cinq géométries non dégénérées : le constat de #612 décrit bien le moteur relu, sur ces cas.

**Ce que cela change.**
- *Dossier ACPR* : « niveau non mesuré dans le cas dégénéré » se remplace par une affirmation exacte et vérifiable : la batterie d'un trapèze à dernière colonne dégénérée est celle du trapèze sans cette colonne. Le lecteur sait alors deux choses que le texte actuel ne dit pas : la batterie ne teste rien sur la colonne J−1, et son niveau est celui d'une géométrie plus courte d'une colonne.
- *Utilisateur* : sur un 8 × 5 à dernière colonne dégénérée, les tests ont l'information d'un triangle à quatre années de développement. Ni l'avertissement des colonnes dégénérées ni le `.tex` ne le formulent ainsi.
- *σ_USP, verdicts, p-values* : aucun changement.
- *Non-régression* : la propriété tient à trois règles du moteur à la fois (ensemble figé, estimateur direct en simulation, vivier). Aucun test ne la garde ; une évolution de l'une des trois pourrait la rompre sans alerte.

**Solutions.**
1. **Maintenir** le texte actuel. Effet : rien ne change ; le dossier reste en deçà de ce qui est établi. Coût : nul.
2. **Écrire la propriété et la garder par un test** (recommandée). Effet : une phrase au « Statut » de `sec:boot-mw` et une à la rubrique 6 de `mw:m1d` (plafond de 12 800 caractères à surveiller : la fiche est à 12 479) ; un test unitaire qui refait la mesure A à B = 99 sur un trapèze construit. Coût : un commit `tests:` et un passage de `docwriter` à l'étape 9 ; aucun résultat changé, aucune référence touchée ; une ligne d'annotation de l'ADR 0005.
3. **Mesurer le niveau sous un plan à σ_{J−1} = 0**. Effet : un taux de plus, redondant avec #612 pour 8 × 6 et 8 × 7 d'après le point 4, nouveau seulement pour 8 × 5. Coût : plusieurs heures de calcul hors CI (2 000 triangles, B = 999, deux lois), une branche de mesure.
4. **Aller plus loin dans la restitution** : dire dans l'avertissement des colonnes dégénérées que, pour la colonne J−1 d'un trapèze, la batterie est celle du triangle sans cette colonne. Effet : texte restitué changé, donc références à relire ; `app-review`. Coût : supérieur à la solution 2, pour un cas rare.

**Avis du relecteur.** Solution 2. La propriété est exacte, vérifiée au bit, et elle répond mieux à un relecteur externe que « non mesuré ». Elle renforce la piste (b) retenue à D-1 : c'est précisément (b) qui la rend vraie (sous l'état antérieur, la colonne tirée avec la règle entrait dans Alpha et dans σ_boot). La solution 3 n'apporte presque rien de plus ; la solution 4 peut attendre un besoin réel.

---

## 3. Défauts mineurs

Aucun ne change un résultat, une décision ni l'usage de la version.

- **m-1** — `docs/latex/doc_tests_usp.tex:17194` (`mw:m1a`, rubrique 4) : le constat d'indépendance des t_j renvoie à `docs/tableaux/20261106-issue448-independance-tj.md`, dont l'en-tête dit « script non suivi […] arbre de travail non propre ». `docs/suivi-documentation/III-M.md:222` donne pour référence le tableau du 26/11 (`20261126-issue470-independance-tj.md`, arbre propre, commit `08fceb7`), « qu'il remplace comme référence ». Les résultats sont identiques (D-15) ; seul le chemin cité est à changer au prochain passage de `docwriter`. Signalement D-14 de l'inventaire : **confirmé**.
- **m-2** — `docs/latex/doc_tests_usp.tex:17685` et `:17747-17750` (`mw:m1d`), et commentaire `R/engine.R:14290-14295` : « dégénérée dans chaque réplication » n'est mesuré que sur des colonnes exactement dégénérées ; à la tolérance, le prédicat n'est vrai que dans 254 à 918 réplications sur 999 (mesure B), sans effet sur la p. « à des égalités près de l'ordre de la tolérance » (`:17687-17688`) : la perturbation de A est de l'ordre de 10⁻¹⁰ à 10⁻⁹ en relatif, non de 10⁻¹². Déjà écarté dans la PR #623 (scénario adverse de l'audit) ; toujours présent.
- **m-3** — `docs/latex/doc_tests_usp.tex:6743-6745` (`sec:boot-mw`) et `CONTEXT.md:265` : « la règle de minimum reste appliquée partout où elle entre […] : f̂_j, Ĉ, Q̂_{J−1} » ; f̂_j et Ĉ ne lisent pas σ̂²_{J−1}. Formulation elliptique, relevée par `regulatory` le 26/11 ; toujours présente.
- **m-4** — `docs/latex/doc_tests_usp.tex:16182-16185` et `:16544-16546` : phrases générales (« la colonne J−1 fournit des résidus », « il sert aux lignes fondées sur les résidus ») qui ne réservent pas la colonne J−1 dégénérée, sans résidu retenu. Relevé au visa du 26/11 (m-4) ; toujours présent.
- **m-5** — `docs/latex/doc_tests_usp.tex:17031-17032` (`mw:m1`, rubrique 6) : phrase sans verbe principal (« Sur un trapèze, son niveau, libéral sur le 8×7 du plan mesuré d'un excès de l'ordre de celui du carré : une ALERTE ou un ECHEC peut y surestimer la preuve »).
- **m-6** — `docs/latex/doc_tests_usp.tex:6780` : « il n'est pas mesuré » ; le pronom peut se lire comme renvoyant au « constat ». Relevé au visa du 26/11 (m-1) ; sans objet si AM-1 est retenu, la phrase étant alors réécrite.
- **m-7** — `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md:314` (annotation du 25/11, antérieure à la version, relevée parce que l'ADR est lu en entier) : intervalle de Clopper-Pearson de la non-couverture du 8 × 6 sous la loi E donné « [0,096 ; 0,124] » ; `binom.test(218, 2000)` donne [0,095673 ; 0,123485], soit 0,123, valeur du `.tex` (l. 16621). Écart d'une unité sur la troisième décimale.
- **m-8** — Export `pr-623.md`, handoff du 26/11 : « σ_boot et l'intervalle bougent d'au plus 0,39 % ». Même tournure que celle que D-12 corrige (« au plus » sur deux graines). Commentaire de PR, hors livrable.

Vérifié et sans objet : le motif de l'exception de taille de `mw:m1d` (`docs/latex/CONVENTIONS.md:64`), signalé périmé le 26/11, décrit aujourd'hui la colonne « simulée avec son estimateur direct ».

---

## 4. Questions pour un autre relecteur

- **`architect` (D-3)** — Corollaire de la lecture « toute entrée admissible » : α étant libre sur ]0 ; 0,30[, tout changement de la p retenue d'une ligne de type test, de p₁ à p₂ avec min(p₁, p₂) < 0,30, change un verdict pour α ∈ ]min ; max]. Le critère E2 de l'ADR 0018 est alors déclenché chaque fois que E3 l'est sur une ligne de test, et la règle « les autres p-values sont validées par `actuary` » (`CLAUDE.md`, « Approbation des changements de résultats ») ne couvre plus que les diagnostics et les p non retenues. A3 l'a appliqué ainsi (visa du mainteneur sur les verdicts à α saisi, d'`actuary` sur le reste), mais ni `CLAUDE.md` ni l'ADR 0018 ne l'écrivent. Emplacements : ADR 0018, critère E2 ; feuille de route, § 4, E-25/11 (JS2, 2c) ; `docs/suivi-documentation/III-M.md:274`.
- **`audit`** — (i) Si AM-1 est retenu, forme du test unitaire qui garde la propriété (mesure A à B = 99, substitution selon l'ADR 0016). (ii) Généraliser la mesure E : identité au seuil 0 du bootstrap de la méthode Merz-Wüthrich entre `3dae8bb` et la tête, hors cas dégénéré ; je ne l'ai mesurée que sur cinq géométries à B = 499. (iii) `tests/simulation_jm1_trapeze_t8.R`, preuve du niveau sur trapèze, ne s'exécute plus sur le moteur décrit (le `.tex` le dit, l. 16569-16573) : statut à apprécier avec les autres scripts de preuve qui ne tournent plus (signalement D-57 de l'inventaire).
- **`regulatory` (D-1)** — Rien de nouveau côté règlement : la convention ne touche ni D(4) ni D(5) (σ_USP identique avant et après, remesuré). Si AM-1 est retenu, la phrase ajoutée ne cite aucun paragraphe du règlement.

---

## 5. Retour

- **Statut** : `complet`. Chaque décision D-1 à D-15 porte un verdict ; les deux plages du `.tex` sont lues jusqu'à leur dernière ligne ; les preuves prévues sont là (sources citées à la ligne, cinq mesures exécutées).
- **Résultat** : 14 décisions confirmées, 1 renvoyée (D-2 → AM-1). Un constat de version (AM-1, décision à reconfirmer, importance normale). Huit défauts mineurs. Aucun défaut bloquant ni majeur.
- **Preuves**
  - *Vérifiées* : lecture intégrale des plages et des sources du § 1.1 ; code relu aux lignes citées ; mesures A à E (commandes et sorties en annexe) ; `diff` des deux tableaux de #448 / #470 ; recherche du motif « 0,25 % » dans le `.tex` ; `binom.test(218, 2000)`.
  - *Hypothèses* : la réduction d'AM-1 est établie par lecture du code et mesurée sur deux triangles construits ; sa généralité (toute géométrie, toute graine) repose sur l'argument du point 2, non sur une mesure exhaustive. La borne d'amplitude du § 1.3 (3) est un raisonnement d'échelle, non serré.
  - *Non vérifiées* : références bibliographiques de la plage, non rouvertes à la source ; formules du règlement, non relues en rendu graphique par moi ; taux cités d'après des tableaux hors du lot ; sortie brute de `mesure_620.R`.
- **Informations manquantes** : aucune pour les verdicts. Le niveau d'un 8 × 5 à dernière colonne dégénérée (ramené à un 8 × 4) n'est mesuré nulle part.
- **Décisions non résolues** : AM-1 (mainteneur, première séance).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : validité à T = 8 qu'aucun résultat exact ni aucune simulation ne tranchait (D-2), désormais ramenée à un constat existant pour deux géométries sur trois ; aucun désaccord avec `audit`, un autre expert ou un ADR ; aucun changement de résultat proposé ; aucune double lecture d'une source.
- **Constats hors périmètre** : m-7 (ADR 0005, annotation antérieure à la version), critère ADR 0018 : aucun ; question (iii) à `audit`, critère : reproductibilité (E6), à apprécier par lui.
- **Prochaine action recommandée** : présenter AM-1 à la première séance ; si la solution 2 est retenue, un commit `tests:` (étape 6) puis les deux phrases du `.tex` et m-1 à m-6 au passage unique de `docwriter` (étape 9).

---

## Annexe — scripts et sorties des mesures

Scripts hors dépôt, lancés depuis la racine par `LC_ALL=C.UTF-8 Rscript <script>`.

### A.1 Mesures A, B et C : script

```r
# Mesures courtes de la relecture AM (revue de version 4.0.0, etape 4). Hors depot.
# Lancer depuis la racine du depot : LC_ALL=C.UTF-8 Rscript <ce fichier>
source("R/charger_moteur.R")
m <- charger_moteur("R/engine.R", dans = NULL)
cat("md5 R/engine.R :", tools::md5sum("R/engine.R"), "\n")
cat("git HEAD :", system("git rev-parse --short HEAD", intern = TRUE), "\n")
B <- 999L; GRAINE <- 20260831L
lire <- function(f) { df <- utils::read.csv(file.path("tests", "donnees", f))
  x <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(x) <- "double"; unname(x) }
degenerer_derniere <- function(tri, delta = NULL) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J
  n <- I - J + 1
  if (is.null(delta)) delta <- rep(0, n)
  for (i in 0:(I - J)) tri[i + 1, J + 1] <- tri[i + 1, J] * aj$f[J] * (1 + delta[i + 1])
  tri
}
tri_trap <- lire("triangle_mw_trapeze.csv"); tri_mw <- lire("triangle_mw.csv")
T1 <- degenerer_derniere(tri_trap)          # 8 x 6, colonne J-1 = 4, 3 facteurs
T2 <- degenerer_derniere(tri_mw[, 1:5])     # 8 x 5, colonne J-1 = 3, 4 facteurs

## ---- Mesure A : reduction au trapeze prive de sa derniere colonne ----------
cat("\n==== MESURE A : trapeze a colonne J-1 exactement degeneree contre le meme trapeze prive de sa derniere colonne ====\n")
orig_sim <- get(".mw_simuler_triangle_etat", envir = m, inherits = FALSE)
mesure_A <- function(nom, tri) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J; n_der <- I - J + 1
  trt <- tri[, seq_len(J), drop = FALSE]     # derniere colonne retiree
  ajt <- m$mw_ajuster(trt)
  cat(sprintf("\n-- %s : I = %d, J = %d ; colonne J-1 degeneree : %s ; cas : %s ; regle = %.6g ; direct = %.6g ; tronque : J = %d\n",
              nom, I, J, m$.mw_colonne_degeneree(aj, J - 1L), m$.mw_cas_sigma_direct(aj),
              aj$sigma2[J], aj$sigma2_Jm1_direct, ajt$J))
  b1 <- m$mw_bootstrap(aj, B = B, seed = GRAINE)
  # Alignement du flux : le trapeze tronque tire, par triangle, un sample() de moins
  # (celui de la colonne retiree, de longueur n_der) ; on le consomme sans l'employer.
  enrobe <- function(aj, res_pool) {
    r <- orig_sim(aj, res_pool)
    if (isTRUE(r$complet)) invisible(sample(res_pool, n_der, replace = TRUE))
    r
  }
  assign(".mw_simuler_triangle_etat", enrobe, envir = m)
  b2 <- tryCatch(m$mw_bootstrap(ajt, B = B, seed = GRAINE),
                 finally = assign(".mw_simuler_triangle_etat", orig_sim, envir = m))
  stopifnot(identical(get(".mw_simuler_triangle_etat", envir = m, inherits = FALSE), orig_sim))
  cat("   triangles retires :", b1$cumuls_retires, b2$cumuls_retires, "; B effectif identiques :",
      identical(b1$B_effectif, b2$B_effectif), "\n")
  cles <- colnames(b1$stats_boot); autres <- setdiff(cles, "Alpha")
  sn <- sum(vapply(0:(J - 1), function(j) if (I - j >= 3) I - j else 0, numeric(1)))
  snp <- sn - if (n_der >= 3) n_der else 0
  rap <- snp / sn
  o1 <- unlist(b1$stats_obs)[cles]; o2 <- unlist(b2$stats_obs)[cles]
  cat(sprintf("   stats_obs, 12 autres cles : identical = %s ; ecart relatif max = %.3g\n",
              identical(o1[autres], o2[autres]), max(abs(o1[autres] - o2[autres]) / pmax(abs(o2[autres]), 1e-300), na.rm = TRUE)))
  cat(sprintf("   Alpha observee : %.10g (complet) ; %.10g (tronque) ; rapport = %.12f ; Sigma'n/Sigma n = %d/%d = %.12f\n",
              o1["Alpha"], o2["Alpha"], o1["Alpha"] / o2["Alpha"], snp, sn, rap))
  s1 <- b1$stats_boot; s2 <- b2$stats_boot
  ecarts <- vapply(autres, function(k) { d <- abs(s1[, k] - s2[, k]) / pmax(abs(s2[, k]), 1e-300)
    max(d, na.rm = TRUE) }, numeric(1))
  ident <- vapply(autres, function(k) identical(s1[, k], s2[, k]), logical(1))
  cat(sprintf("   stats_boot, 12 autres cles : colonnes identical() : %d sur 12 ; ecart relatif max sur les 999 replications : %.3g (cle %s)\n",
              sum(ident), max(ecarts), names(which.max(ecarts))))
  da <- abs(s1[, "Alpha"] - rap * s2[, "Alpha"]) / (rap * s2[, "Alpha"])
  cat(sprintf("   stats_boot, Alpha(complet) contre (Sigma'n/Sigma n) x Alpha(tronque) : ecart relatif max = %.3g\n", max(da)))
  p1 <- unlist(b1$p_mc)[cles]; p2 <- unlist(b2$p_mc)[cles]
  cat("   p_mc identiques sur les 13 cles :", isTRUE(all.equal(unname(p1), unname(p2), tolerance = 0)), "\n")
  print(round(rbind(complet = p1, tronque = p2), 3))
  sb1 <- b1$sigma_boot; sb2 <- b2$sigma_boot
  cat(sprintf("   sigma_boot (complet ; tronque) : mediane %.6f ; %.6f (attendu different : la MSEP du complet garde la regle sur la colonne J-1)\n",
              median(sb1), median(sb2)))
  invisible(NULL)
}
mesure_A("T1 (8 x 6)", T1)
mesure_A("T2 (8 x 5)", T2)

## ---- Mesure B : colonne J-1 degeneree sans etre exactement constante ---------
cat("\n==== MESURE B : colonne J-1 degeneree a la tolerance (estimateur direct non nul) : p d'Alpha avec et sans la colonne ====\n")
orig_alpha <- get("mw_famille_alpha", envir = m, inherits = FALSE)
mesure_B <- function(nom, tri) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J
  e <- m$.mw_ecart_facteurs(aj, J - 1L)
  cat(sprintf("\n-- %s : ecart relatif max a f = %.3g ; premier volet : %s ; predicat : %s ; cas : %s ; regle = %.6g ; direct = %.6g\n",
              nom, e$ecart, e$ecart <= 1e-12, m$.mw_colonne_degeneree(aj, J - 1L),
              m$.mw_cas_sigma_direct(aj), aj$sigma2[J], aj$sigma2_Jm1_direct))
  journal <- list()
  enrobe <- function(aj) {
    r <- orig_alpha(aj); d <- r$detail; jd <- aj$J - 1L
    hors <- d$j != jd
    journal[[length(journal) + 1L]] <<- c(A = r$stat,
      A_sans = sum(d$n[hors] * d$amplitude[hors]) / sum(d$n[hors]),
      amp_d = d$amplitude[d$j == jd], deg = as.numeric(m$.mw_colonne_degeneree(aj, jd)))
    r
  }
  assign("mw_famille_alpha", enrobe, envir = m)
  b <- tryCatch(m$mw_bootstrap(aj, B = B, seed = GRAINE),
                finally = assign("mw_famille_alpha", orig_alpha, envir = m))
  stopifnot(identical(get("mw_famille_alpha", envir = m, inherits = FALSE), orig_alpha))
  jo <- do.call(rbind, journal)
  cat("   appels journalises :", nrow(jo), "(attendu B + 1 =", B + 1L, ")\n")
  obs <- jo[1, ]; rp <- jo[-1, , drop = FALSE]
  stopifnot(isTRUE(all.equal(unname(obs["A"]), unname(unlist(b$stats_obs)["Alpha"]), tolerance = 0)),
            isTRUE(all.equal(unname(rp[, "A"]), unname(b$stats_boot[, "Alpha"]), tolerance = 0)))
  p_avec <- m$engine_p_mc(rp[, "A"], obs["A"], "haut"); p_sans <- m$engine_p_mc(rp[, "A_sans"], obs["A_sans"], "haut")
  pa <- if (is.list(p_avec)) p_avec$p else p_avec; ps <- if (is.list(p_sans)) p_sans$p else p_sans
  cat(sprintf("   colonne J-1 degeneree (predicat) dans %d replications sur %d\n", sum(rp[, "deg"] == 1), nrow(rp)))
  cat(sprintf("   amplitude de la colonne J-1 : observee %.3g ; replications : max %.3g, mediane %.3g\n",
              obs["amp_d"], max(rp[, "amp_d"]), median(rp[, "amp_d"])))
  cat(sprintf("   A observee = %.10g ; A sans la colonne = %.10g\n", obs["A"], obs["A_sans"]))
  cat(sprintf("   p MC d'Alpha (moteur) = %.4f ; p MC de A sans la colonne = %.4f ; p_mc du bootstrap = %.4f\n",
              pa, ps, unlist(b$p_mc)["Alpha"]))
  disc <- sum((rp[, "A"] >= obs["A"]) != (rp[, "A_sans"] >= obs["A_sans"]))
  cat("   replications discordantes (indicateur A* >= A_obs) :", disc, "\n")
  cat("   rangs de (obs, replications) identiques avec et sans la colonne :",
      identical(rank(jo[, "A"]), rank(jo[, "A_sans"])), "\n")
  dmin <- min(abs(rp[, "A_sans"] - obs["A_sans"]) / obs["A_sans"])
  cat(sprintf("   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = %.3g ; perturbation relative max de A par la colonne = %.3g\n",
              dmin, max(abs(jo[, "A"] / jo[, "A_sans"] - median(jo[, "A"] / jo[, "A_sans"])))))
  invisible(NULL)
}
mesure_B("T2 exact (delta = 0)", T2)
mesure_B("T2, premier volet (delta = +-0,5e-12)", degenerer_derniere(tri_mw[, 1:5], c(-5, 5, -5, 5) * 1e-13))
mesure_B("T2, second volet (delta = 0 ; 0,9 ; 1,8 ; 2,7 e-12)", degenerer_derniere(tri_mw[, 1:5], c(0, 0.9, 1.8, 2.7) * 1e-12))
mesure_B("T1, premier volet (delta = -0,9 ; 0 ; +0,9 e-12)", degenerer_derniere(tri_trap, c(-0.9, 0, 0.9) * 1e-12))

## ---- Mesure C : valeurs numeriques du .tex recalculees ------------------------
cat("\n==== MESURE C : valeurs du .tex recalculees ====\n")
puiss <- function(df, ncp, a) { q <- qt(1 - a / 2, df); 1 - pt(q, df, ncp) + pt(-q, df, ncp) }
cat(sprintf("mw:m1c, puissance Student bilateral, ncp = 3 : ddl 1 a 5 %% = %.3f ; ddl 1 a 10 %% = %.3f ; ddl 2 a 10 %% = %.3f (tex : 0,186 ; 0,361 ; 0,617)\n",
            puiss(1, 3, 0.05), puiss(1, 3, 0.10), puiss(2, 3, 0.10)))
mn <- vapply(c(7, 6, 5, 4, 3), function(n) uniroot(function(d) puiss(n - 2, d, 0.10) - 0.80, c(0.5, 50))$root, numeric(1))
cat("mw:m1id, multiplicateurs m_n (n = 7..3) :", sprintf("%.3f", mn), " (tex : 2,905 ; 3,040 ; 3,299 ; 3,979 ; 8,192)\n")
cat(sprintf("mw:m4gr, qt(1 - 0.002, 1) = %.2f (tex : 159) ; mw:m6sig, rapport des quantiles 95 %% / 5 %% du khi-deux(2) = %.1f (tex : 58)\n",
            qt(1 - 0.002, 1), qchisq(0.95, 2) / qchisq(0.05, 2)))
nk <- c(2, 3, 4, 4, 6, 5); ez <- nk / 2 - choose(nk - 1, floor((nk - 1) / 2)) * nk / 2^nk
vz <- nk * (nk - 1) / 4 - choose(nk - 1, floor((nk - 1) / 2)) * nk * (nk - 1) / 2^nk + ez - ez^2
cat(sprintf("mw:m3cal, E[Z] = %.4f ; Var[Z] = %.4f ; Z* = %.3f ; intervalle de Mack [%.2f ; %.2f] ; p_min = %.3g (tex : 7,375 ; 2,3047 ; -3,54 ; [4,34 ; 10,41] ; 3,81e-6)\n",
            sum(ez), sum(vz), (2 - sum(ez)) / sqrt(sum(vz)), sum(ez) - 2 * sqrt(sum(vz)), sum(ez) + 2 * sqrt(sum(vz)), prod(2^(1 - nk))))
ni <- c(6, 6, 5, 4, 3, 2, 1)
cat(sprintf("mw:m3acc, p_min = %.3g (tex : 8,29e-15) ; mw:m3cor, p_min = %.3g (tex : 1,61e-7) ; mw:m1b, p_min = %.3g (tex : 1,53e-9)\n",
            exp(lfactorial(7) + sum(lfactorial(ni)) - lfactorial(27)), 2 / prod(factorial(c(6, 5, 4, 3))), 16 / prod(factorial(c(7, 6, 5, 4)))))
cat("\nFIN\n")
```

### A.2 Mesures A, B et C : sortie complète

```
md5 R/engine.R : 393cfe9d2ff8b4c1f355baf681a83740 
git HEAD : 4943054 

==== MESURE A : trapeze a colonne J-1 exactement degeneree contre le meme trapeze prive de sa derniere colonne ====

-- T1 (8 x 6) : I = 7, J = 5 ; colonne J-1 degeneree : TRUE ; cas : degenere ; regle = 0.141928 ; direct = 0 ; tronque : J = 4
   triangles retires : FALSE FALSE ; B effectif identiques : TRUE 
   stats_obs, 12 autres cles : identical = TRUE ; ecart relatif max = 0
   Alpha observee : 0.001080167413 (complet) ; 0.001227462969 (tronque) ; rapport = 0.880000000000 ; Sigma'n/Sigma n = 22/25 = 0.880000000000
   stats_boot, 12 autres cles : colonnes identical() : 12 sur 12 ; ecart relatif max sur les 999 replications : 0 (cle Calendrier)
   stats_boot, Alpha(complet) contre (Sigma'n/Sigma n) x Alpha(tronque) : ecart relatif max = 4.78e-13
   p_mc identiques sur les 13 cles : TRUE 
        Calendrier CorrDev    BP MinP4    DW Runs PenteIntra Origine HomogF
complet      0.003   0.086 0.102 0.919 0.016 0.11      0.004   0.038  0.064
tronque      0.003   0.086 0.102 0.919 0.016 0.11      0.004   0.038  0.064
        Courbure Alpha ExpVar KruskalAcc
complet    0.027 0.007   0.43      0.111
tronque    0.027 0.007   0.43      0.111
   sigma_boot (complet ; tronque) : mediane 0.017841 ; 0.019142 (attendu different : la MSEP du complet garde la regle sur la colonne J-1)

-- T2 (8 x 5) : I = 7, J = 4 ; colonne J-1 degeneree : TRUE ; cas : degenere ; regle = 0.684464 ; direct = 0 ; tronque : J = 3
   triangles retires : FALSE FALSE ; B effectif identiques : TRUE 
   stats_obs, 12 autres cles : identical = TRUE ; ecart relatif max = 0
   Alpha observee : 0.001141328885 (complet) ; 0.001394957526 (tronque) ; rapport = 0.818181818182 ; Sigma'n/Sigma n = 18/22 = 0.818181818182
   stats_boot, 12 autres cles : colonnes identical() : 12 sur 12 ; ecart relatif max sur les 999 replications : 0 (cle Calendrier)
   stats_boot, Alpha(complet) contre (Sigma'n/Sigma n) x Alpha(tronque) : ecart relatif max = 1.34e-12
   p_mc identiques sur les 13 cles : TRUE 
        Calendrier CorrDev   BP MinP4   DW  Runs PenteIntra Origine HomogF
complet      0.002   0.118 0.28 0.839 0.01 0.042      0.004   0.032  0.043
tronque      0.002   0.118 0.28 0.839 0.01 0.042      0.004   0.032  0.043
        Courbure Alpha ExpVar KruskalAcc
complet    0.029  0.01  0.504      0.118
tronque    0.029  0.01  0.504      0.118
   sigma_boot (complet ; tronque) : mediane 0.019373 ; 0.017930 (attendu different : la MSEP du complet garde la regle sur la colonne J-1)

==== MESURE B : colonne J-1 degeneree a la tolerance (estimateur direct non nul) : p d'Alpha avec et sans la colonne ====

-- T2 exact (delta = 0) : ecart relatif max a f = 0 ; premier volet : TRUE ; predicat : TRUE ; cas : degenere ; regle = 0.684464 ; direct = 0
   appels journalises : 1000 (attendu B + 1 = 1000 )
   colonne J-1 degeneree (predicat) dans 999 replications sur 999
   amplitude de la colonne J-1 : observee 0 ; replications : max 3.86e-16, mediane 0
   A observee = 0.001141328885 ; A sans la colonne = 0.001394957526
   replications discordantes (indicateur A* >= A_obs) : 0 
   rangs de (obs, replications) identiques avec et sans la colonne : TRUE 
   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = 0.00322 ; perturbation relative max de A par la colonne = 1.1e-12

-- T2, premier volet (delta = +-0,5e-12) : ecart relatif max a f = 5.13e-13 ; premier volet : TRUE ; predicat : TRUE ; cas : degenere ; regle = 0.684464 ; direct = 9.6208e-22
   appels journalises : 1000 (attendu B + 1 = 1000 )
   colonne J-1 degeneree (predicat) dans 918 replications sur 999
   amplitude de la colonne J-1 : observee 2.7e-14 ; replications : max 8.15e-14, mediane 1.74e-14
   A observee = 0.001141328885 ; A sans la colonne = 0.001394957526
   replications discordantes (indicateur A* >= A_obs) : 0 
   rangs de (obs, replications) identiques avec et sans la colonne : TRUE 
   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = 0.00322 ; perturbation relative max de A par la colonne = 1.22e-10

-- T2, second volet (delta = 0 ; 0,9 ; 1,8 ; 2,7 e-12) : ecart relatif max a f = 1.41e-12 ; premier volet : FALSE ; predicat : TRUE ; cas : degenere ; regle = 0.684464 ; direct = 3.92274e-21
   appels journalises : 1000 (attendu B + 1 = 1000 )
   colonne J-1 degeneree (predicat) dans 254 replications sur 999
   amplitude de la colonne J-1 : observee 1.29e-13 ; replications : max 1.64e-13, mediane 3.49e-14
   A observee = 0.001141328885 ; A sans la colonne = 0.001394957526
   replications discordantes (indicateur A* >= A_obs) : 0 
   rangs de (obs, replications) identiques avec et sans la colonne : TRUE 
   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = 0.00322 ; perturbation relative max de A par la colonne = 2.46e-10

-- T1, premier volet (delta = -0,9 ; 0 ; +0,9 e-12) : ecart relatif max a f = 9.35e-13 ; premier volet : TRUE ; predicat : TRUE ; cas : degenere ; regle = 0.141928 ; direct = 2.36227e-21
   appels journalises : 1000 (attendu B + 1 = 1000 )
   colonne J-1 degeneree (predicat) dans 582 replications sur 999
   amplitude de la colonne J-1 : observee 7.16e-14 ; replications : max 1.26e-13, mediane 2.19e-14
   A observee = 0.001080167413 ; A sans la colonne = 0.001227462969
   replications discordantes (indicateur A* >= A_obs) : 0 
   rangs de (obs, replications) identiques avec et sans la colonne : TRUE 
   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = 0.00675 ; perturbation relative max de A par la colonne = 7.12e-11

==== MESURE C : valeurs du .tex recalculees ====
mw:m1c, puissance Student bilateral, ncp = 3 : ddl 1 a 5 % = 0.186 ; ddl 1 a 10 % = 0.361 ; ddl 2 a 10 % = 0.617 (tex : 0,186 ; 0,361 ; 0,617)
mw:m1id, multiplicateurs m_n (n = 7..3) : 2.905 3.040 3.299 3.979 8.192  (tex : 2,905 ; 3,040 ; 3,299 ; 3,979 ; 8,192)
mw:m4gr, qt(1 - 0.002, 1) = 159.15 (tex : 159) ; mw:m6sig, rapport des quantiles 95 % / 5 % du khi-deux(2) = 58.4 (tex : 58)
mw:m3cal, E[Z] = 7.3750 ; Var[Z] = 2.3047 ; Z* = -3.541 ; intervalle de Mack [4.34 ; 10.41] ; p_min = 3.81e-06 (tex : 7,375 ; 2,3047 ; -3,54 ; [4,34 ; 10,41] ; 3,81e-6)
mw:m3acc, p_min = 8.29e-15 (tex : 8,29e-15) ; mw:m3cor, p_min = 1.61e-07 (tex : 1,61e-7) ; mw:m1b, p_min = 1.53e-09 (tex : 1,53e-9)

FIN
```

### A.3 Mesure D : `run_engine()` sur T1 et T2 au moteur de tête (extraits)

Appel : `run_engine(methode = "reserve2", triangle, segment = 1, annexe = "II", date_reference = "2026-12-31", B = 999, seed)`, T1 et T2 construits comme en A.1.

```
T1, graine 20260831 : ok = TRUE ; sigma_USP = 0.04757970671 ; p retenue d'Alpha 0.007, ECHEC
T1, graine 20261125 : ok = TRUE ; sigma_USP = 0.04757970671 ; p retenue d'Alpha 0.005, ECHEC
T2, graine 20260831 : ok = TRUE ; sigma_USP = 0.04948541798 ; p retenue d'Alpha 0.01,  ECHEC
T2, graine 20261125 : ok = TRUE ; sigma_USP = 0.04948541798 ; p retenue d'Alpha 0.006, ECHEC
T1, graine 20260831 : ic_bootstrap : 0.0444099 ; 0.0447694 ; 0.0474264 ; 0.0500637 ; 0.0505205
T2, graine 20260831 : ic_bootstrap : 0.0440793 ; 0.0447361 ; 0.0483299 ; 0.0514172 ; 0.0519318
usage_sigma (T1, T2) : sigma = sigma_(J-1) regle de minimum : MSEP, sigma_USP, replications | sigma_residus = sigma_(J-1) direct : colonne degeneree, sans residu ; simulation (convention)
mention M6 (T1) : Trapeze (I > J) : la regle de minimum s'applique a sigma2_(J-1) par prescription de l'annexe XVII, D(5)(d)(ii), seconde ligne, bien que la colonne J-1 porte 3 facteurs, dont l'estimateur direct vaut 0 a 2 degre(s) de liberte ; cette colonne etant degeneree (voir l'avertissement sur les donnees), aucun de ses residus n'est retenu (tests, influence, vivier du bootstrap). Par convention de l'outil, non reglementaire, l'estimateur direct sert a simuler la colonne J-1 des triangles tires par le bootstrap ; il n'entre ni dans la MSEP ni dans sigma(res,s,USP) : valeur donnee pour information.
T1 | M1.  | Stabilite du facteur selon la ponderation (famille alpha)  | p_mc = 0.007 | verdict = ECHEC
T1 | M1.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.015 | verdict = INFO
T1 | M2.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.183 | verdict = INFO
T1 | M3.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.009 | verdict = INFO
T1 | LC.  | p globale (minP, lecture conjointe de la batterie)         | p_mc = 0.027 | verdict = INFO
T2 | M1.  | Stabilite du facteur selon la ponderation (famille alpha)  | p_mc = 0.01 | verdict = ECHEC
T2 | M1.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.019 | verdict = INFO
T2 | M2.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.439 | verdict = INFO
T2 | M3.  | p de famille (minP, lecture conjointe)                     | p_mc = 0.007 | verdict = INFO
T2 | LC.  | p globale (minP, lecture conjointe de la batterie)         | p_mc = 0.023 | verdict = INFO
Clopper-Pearson 95 % de 218/2000 : [0.095673 ; 0.123485]
```

### A.4 Mesure E : script et sortie

Moteurs comparés : tête (`R/engine.R`, md5 `393cfe9d…`), départ de la version (`git show 3dae8bb:R/engine.R`, md5 `723277ddfa5736d7411838d15d8dad00`) et fusion d'A2 (`git show 1abac22:R/engine.R`, même md5).

```r
# Mesure E (relecture AM) : les statistiques simulees MW du moteur de tete sont-elles celles du moteur
# de depart de la version (3dae8bb) et de la fusion d'A2 (1abac22, V2) ? Hors depot, lecture seule.
S <- "/tmp/claude-0/s/684373063455/scratchpad/am"
source("R/charger_moteur.R")
mt <- charger_moteur("R/engine.R", dans = NULL)
md <- charger_moteur(file.path(S, "engine_depart.R"), dans = NULL)
ma <- charger_moteur(file.path(S, "engine_a2.R"), dans = NULL)
lire <- function(f) { df <- utils::read.csv(file.path("tests", "donnees", f))
  x <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(x) <- "double"; unname(x) }
tm <- lire("triangle_mw.csv")
TR <- list("8x8 (reserve2)" = tm, "8x7" = tm[, 1:7], "8x6 (reserve2_trapeze)" = lire("triangle_mw_trapeze.csv"),
           "8x6 tronque" = tm[, 1:6], "8x5" = tm[, 1:5])
B <- 499L
for (nm in names(TR)) {
  bt <- mt$mw_bootstrap(mt$mw_ajuster(TR[[nm]]), B = B, seed = 20260831)
  for (v in list(list("depart 3dae8bb", md), list("A2 1abac22", ma))) {
    bo <- v[[2]]$mw_bootstrap(v[[2]]$mw_ajuster(TR[[nm]]), B = B, seed = 20260831)
    com <- intersect(colnames(bt$stats_boot), colnames(bo$stats_boot))
    cat(sprintf("%-24s | tete contre %-15s | cles : %d / %d | stats_boot identical : %s | p_mc identical : %s | sigma_boot identical : %s\n",
                nm, v[[1]], length(com), ncol(bt$stats_boot),
                identical(bt$stats_boot[, com], bo$stats_boot[, com]),
                identical(unlist(bt$p_mc)[com], unlist(bo$p_mc)[com]), identical(bt$sigma_boot, bo$sigma_boot)))
  }
}
```

```
8x8 (reserve2)           | tete contre depart 3dae8bb  | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x8 (reserve2)           | tete contre A2 1abac22      | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x7                      | tete contre depart 3dae8bb  | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x7                      | tete contre A2 1abac22      | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x6 (reserve2_trapeze)   | tete contre depart 3dae8bb  | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x6 (reserve2_trapeze)   | tete contre A2 1abac22      | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x6 tronque              | tete contre depart 3dae8bb  | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x6 tronque              | tete contre A2 1abac22      | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x5                      | tete contre depart 3dae8bb  | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
8x5                      | tete contre A2 1abac22      | cles : 13 / 13 | stats_boot identical : TRUE | p_mc identical : TRUE | sigma_boot identical : TRUE
```
