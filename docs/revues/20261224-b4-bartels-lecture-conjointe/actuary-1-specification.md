*Rédigé par l'agent actuary (IA), le 24/12/2026. Branche B4 (`claude/bartels-lecture-conjointe`), circuit 1, spécification amont de #659 à #663 et de la tranche B4 de #672.*

# Spécification amont de B4 : Bartels en diagnostic par décision, textes de lecture conjointe, calibration par régime, liste fermée, document

Moteur lu : `R/engine.R` md5 `98b57316…`, identique à `f682f4b`. Aucun fichier du dépôt n'a été modifié. Essais faits hors dépôt sur des copies par `git archive`, sous `/tmp/claude-0/s/114697251838/scratchpad/` (R 4.3.3).

Chaque conclusion est marquée **[V]** vérifié (commande ou passage), **[H]** hypothèse, **[NV]** non vérifié.

## Synthèse

1. **#659 fait revenir exactement à l'avant-#48.** J'ai implémenté le changement hors dépôt et exécuté les sept cas. Les p de famille E. et globale retrouvent les références d'avant #48 au bit près, avec leur erreur Monte-Carlo : 0,316 et 0,131 (quatre cas à δ̂ = 1), 0,423 et 0,650 (`premium_interieur`). σ_USP est identique. **[V]**
2. **L'entrée `Bartels` de `USP_CATALOGUE_MC` reste.** Elle ne consomme aucun aléa ; la garder ou la retirer ne change aucune autre p_mc. **[V]**
3. **À T = 6 et 7 avec δ̂ = 1, la ligne de famille E. disparaît**, faute de second membre. Aucun cas de référence n'est touché ; à dire au visa. **[V]**
4. **Constat nouveau, #661.** L'essai (4 000 jeux par plan) montre un effet de sélection conservateur sur Mann-Kendall, **ligne à verdict**, avec les volumes de J2 : taux de rejet d'environ 0,02 sachant π̂ constant, pour une taille exacte de 0,061. Un tableau versionné du dépôt le montre déjà. Le critère de lecture doit être fixé avant l'exécution (partie D). **[V]** pour l'essai, à reproduire par le script versionné.
5. **#662 demande plus que la liste fermée.** `grille_regime_t8.R` a deux autres contrôles en échec, antérieurs à #48. Question Q-1. **[V]**

---

## A. #659 — Bartels, diagnostic par décision

### A.1 Modèle suivi et champs de la ligne

Modèle : la ligne **« Correlation ratio S/P vs temps »** (`SpearTps`, `R/engine.R` l. 7229-7254). C'est un diagnostic par décision du groupe R7, à p exacte et p Monte-Carlo, avec p_min et motif d'ex æquo joint par l'appelant.

| Champ | Quatre cas à δ̂ = 1 | `premium_interieur` |
|---|---|---|
| `type` | `test` → `diagnostic` | idem |
| `verdict` | `OK` → `INFO` | idem |
| `sens` | `ne pas rejeter` → `NA` | idem |
| `p_retenue` | 0,4703373 → `NA` | 0,526 → `NA` |
| `nature_p` | `exacte` → `NA` | `Monte-Carlo (… regime interieur…)` → `NA` |
| `p_exacte` | **conservée**, 18964/40320 | `NA` (règle R7), inchangée |
| `p_mc`, `err_mc` | **conservées**, 0,49 et 0,0272 | conservées, 0,526 et 0,0279 |
| `p_asymptotique` | `NA`, inchangée | inchangée |
| `p_min` | **conservée**, 9,92e-5 | conservée |
| `p_min_mc` | `NA`, inchangée | 0,002 → `NA` (R1 ne lit pas un diagnostic) |
| `inoperant` | `FALSE`, inchangé | inchangé |
| `loi` | nouveau libellé (m-23) | inchangé |
| `detail` | nouveau | nouveau |
| `stat`, `stat_nom`, `H0`, `H1`, `base`, `variante`, `reference`, `fonction`, `mc_nom` | inchangés | inchangés |

`bootstrap$p_min_mc["Bartels"]` garde sa valeur, comme pour Smirnov et Spearman ratio / temps.

### A.2 Code

Il a été exécuté tel quel. À écrire dans `usp_tests()`, l. 7821-7847.

```r
  ea_bartels <- engine_ex_aequo(z)
  p_bartels <- p_ex_si_pi_constant(bartels_p_exacte(z))
  raison_bartels <- "la ligne \"Autocorrelation d'ordre 1 (Durbin-Watson)\" fait foi"
  eff_bartels <- if (ea_bartels)
    sprintf(paste("T = %d, ex aequo dans z : loi conditionnelle non tabulee,",
                  "p_min et p exacte non attribuees"), T)
    else sprintf("T = %d, sans ex aequo", T)
  add(fam, "Test de Bartels (rangs de von Neumann)", "Bartels (1982), JASA 77",
      fonction = "stat_bartels",
      type = type_diag("Bartels"),
      base = "z",
      H0 = ..., H1 = ..., stat_nom = "RVN", stat = boot$stats_obs$Bartels,   # inchanges
      loi = loi_r7("loi de permutation EXACTE de RVN sur les T! ordres (T <= 9, sans ex aequo)",
                   "loi de permutation de RVN (T <= 9, sans ex aequo)"),
      p_ex = p_bartels, mc_nom = "Bartels",
      p_min = if (ea_bartels) NA_real_ else bartels_p_min(T),
      effectifs = eff_bartels,
      detail = joindre(joindre(mention_r7(p_bartels, diag = TRUE),
                               joindre(if (T > T_MAX_ENUM_PERMUTATION)
                                         MENTION_BARTELS_HORS_ENUMERATION else "",
                                       detail_diag("Bartels", paste(
        "Compare les rangs des residus standardises d'annees successives (RVN petit :",
        "tendance ou autocorrelation positive ; RVN grand : alternance), pour information."),
        raison_bartels))),
        if (ea_bartels) paste0(eff_bartels, ".") else ""))
```

**`detail` à δ̂ = 1** (280 caractères, deux phrases, sans mention de régime) : « Compare les rangs des residus standardises d'annees successives (RVN petit : tendance ou autocorrelation positive ; RVN grand : alternance), pour information. Diagnostic par decision, sans verdict ni p-value retenue : la ligne "Autocorrelation d'ordre 1 (Durbin-Watson)" fait foi. »

**`detail` à π_t variable** : le même texte, précédé de `MENTION_PI_VARIABLE_DIAG` (M17b, « … (p exacte non attribuee). »). **[V]**

**Règle R7 à π_t variable** : inchangée.
- La p exacte n'est ni calculée ni attribuée.
- `loi` se termine par « exacte a pi_t constant seulement (regle R7) ».
- M17a devient M17b, puisque la ligne ne retient plus de p.
- Dans la bande de tolérance, M18 reste posée (diagnostics compris). À π_t exactement constant, M20a et M20b ne le sont plus (règle existante).

**m-23.** Le libellé dit la loi et son domaine, plus le procédé. Dans la mention M21b (l. 5243), « n'est plus enumeree » devient « n'est plus calculee ». Le nom de la constante ne change pas ; aucun cas de référence n'imprime cette mention.

### A.3 Sortie de la famille E. et de la p globale

Aucun code n'est nécessaire. `engine_p_famille()` (l. 5948) n'admet que les lignes de `type` `"test"`. Le passage par `type_diag()` suffit à retirer Bartels de E. et de LC. **[V]**

### A.4 Entrée du catalogue : la garder

- **Tirages** : l'entrée n'en consomme aucun et ne lève aucune erreur sur un z fini. J'ai comparé le moteur d'avant #48 (`1c07f68^`) et le moteur modifié sur les cinq cas : les 31 colonnes antérieures de `stats_boot`, `z_boot`, leurs `p_mc` et `parametre_final` sont `identical()`. **[V]**
- **Garder** : la p_mc affichée reste celle de la ligne. Le point 6 de l'ADR 0003 (toute statistique est exploitée par une ligne) reste tenu. Précédents : `CvM`, `KS`, `BP79`, `White`, `GQ`, `BF`, `Smirnov`, `SpearTps`.
- **Retirer** ne changerait aucune autre p_mc, mais ôterait la p Monte-Carlo de la ligne à π_t variable et une colonne à plusieurs objets de `bootstrap` dans les cinq références. C'est proche de l'option (d), écartée.
- Le catalogue reste à 32 entrées, avec 14 statistiques à `extremes`.
- **Reproductibilité** : aucune source d'aléa ajoutée ni retirée.

### A.5 Valeurs attendues

| Cas | E. avant → après | LC avant → après | k de E. | k de LC | σ_USP |
|---|---|---|---|---|---|
| `premium`, `reserve1`, `premium_ii6`, `premium_net` | 0,350 → **0,316** | 0,136 → **0,131** | 4 → 3 | 18 → 17 | inchangé |
| `premium_interieur` | 0,460 → **0,423** | 0,653 → **0,650** | 6 → 5 | 23 → 22 | inchangé |

- `err_mc` de E. : 0,0150907 → 0,0147092 ; `premium_interieur` : 0,0157686 → 0,0156306.
- `err_mc` de LC : 0,0108454 → 0,0106749 ; `premium_interieur` : 0,0150605 → 0,0150907.
- B., D. et F. ne changent pas : 0,950 / 0,438 / 0,961, et 0,955 / 0,579 / 0,290.

**Doivent-elles être retrouvées à l'identique ? Oui, au bit près.**
- La p est un quotient d'entiers, #{i : m(i) ≤ m(0)} / 1000. Elle est calculée sur les colonnes d'avant #48, pour les mêmes membres et le même B effectif (999).
- Contrôle : `identical()` vrai contre les cinq `.rds` de `4d7e0b2^`, pour p et `err_mc`. **[V]**
- Un écart, même de 1/1000, serait une régression.

**Au tableau de visa.** Cinq verdicts passent de OK à INFO. Les totaux passent de 19 lignes de type test à 18 (17 OK à 16) dans les quatre cas, et de 25 à 24 (24 OK à 23) pour `premium_interieur`. `reserve2` et `reserve2_trapeze` ne changent pas avec #659.

**Hors références** (mesuré à B = 199) **[V]**
- T = 6 et T = 7, δ̂ = 1 : la famille E. n'a plus qu'un membre, Durbin-Watson, les suites étant inopérantes. Sa ligne disparaît (52 lignes → 51). C'était l'état d'avant #48.
- Volumes constants à T = 8 : E. passe à 3 membres et LC à 13 (14 auparavant).
- La p de famille ne bouge pas toujours dans le même sens. À T = 5, elle passe de 0,345 à 0,380 sur un jeu et de 0,480 à 0,440 sur l'autre.

### A.6 Régénération : motifs `--attendu`

Entrée `cas` :

`premium, reserve1, premium_ii6, premium_net, premium_interieur`

Jeu des quatre premiers cas :

```
^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$ ; ^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$
```

Jeu de `premium_interieur` (sans `loi`, avec `p_min_mc`) :

```
^tests\[\[31\]\]\$(type|p_retenue|nature_p|verdict|detail|sens|p_min_mc)$ ; ^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$
```

Entrée `attendu` : le premier jeu quatre fois, puis le second, séparés par ` ;; `.

- Chaque cas change **15 feuilles**, toutes désignées.
- L'essai à blanc est fait sur `premium` et `premium_interieur` (58 046 et 66 135 autres feuilles identiques au bit près). **[V]**
- Pour les trois autres cas, la liste des chemins vient de `comparer_objets()` et coïncide. **[V]** au seuil 1e-6.
- Le tableau de la CI fait foi.

### A.7 Commentaires et constantes à accorder

| Lignes | À faire |
|---|---|
| 3422-3427 | Ajouter la décision CV-17 du 23/12/2026 : ligne en diagnostic par décision. |
| 4806-4822 | Entrée conservée, ligne en diagnostic par décision ; ses `extremes` ne sont plus lues par R1. |
| 5204-5206 | M17b : ajouter Bartels à « Spearman ratio / temps, Smirnov ». |
| 5242-5245 | M21b, texte de A.2. |
| 6633-6645 | « Huit lignes » reste juste. |
| 6654-6656, 6698-6701, 6711-6714 | Ajouter Bartels aux listes de diagnostics par décision. |
| 7806-7820 | Réécrire (texte ci-dessous). |

Texte proposé pour les l. 7806 et suivantes : « Test de Bartels (#48) : diagnostic par decision dans tous les regimes (decision CV-17 du mainteneur, 23/12/2026) : un seul test d'autocorrelation d'ordre 1 est designe par base, Durbin-Watson, dont le type et le verdict font foi (mesure de #48 : aucun gain de puissance etabli sur Durbin-Watson). p exacte, p Monte-Carlo et p_min conservees ; inoperant FALSE ; hors de la famille E. et de la p globale (engine_p_famille(), type "test" seul). », suivi des phrases déjà en place sur la loi et les ex æquo. Remplacer « enumeres » par « calculee par programmation dynamique ».

### A.8 Tests

J'ai lancé la batterie unitaire complète sur la copie modifiée, avec les sept références recalculées (#659 et #660 ensemble). Cinq fichiers échouent du fait du changement. **[V]** Les autres échecs venaient de ma locale ; quatre des six fichiers relancés sous UTF-8 passent, `test_controles_entree.R` et `test_garde_etiquettes.R` n'ont pas été relancés. **[NV]** Les deux batteries sont donc à relancer entières sous `LC_ALL=C.UTF-8`.

- **`test_bartels.R`**
  - C6 (deux assertions) : type `diagnostic`, INFO, `p_retenue`, `nature_p` et `sens` `NA`, `p_exacte` = 18964/40320, `p_mc` finie, `p_min` = 4/8!, `inoperant` `FALSE`.
  - C3 (cinq cas à α = 0,10 et 0,05) : diagnostic, jamais inopérant.
  - C7 : membres de E. = `DW, LB2, Runs` et `DW, LB2, Runs, DWr, Runsr` ; Bartels absent de LC ; p = 0,316 / 0,131 et 0,423 / 0,650, **par `identical()`**.
  - Ex æquo : motif en fin de `detail`, point final, `p_retenue` `NA`.
  - M21b : le texte propre commence par « Compare les rangs ».
  - `LOI_CST_48` : nouveau libellé.
- **`test_p_famille.R`** : `ORACLES297` (E. 316, LC 131 ; `premium_interieur` E. 423, LC 650).
- **`test_detail_deux_phrases.R`**
  - Bartels passe de `nom_r7` à `nom_diag_r7`.
  - A2 : 47 → **43** lignes ; les quatre cas à δ̂ = 1 sortent, `premium_interieur` reste.
  - À T = 10, π_t variable : mentions `M17b` et `M21b`.
- **`test_volumes_constants.R`** : k = 14 → 13. **`test_sans_repli_p_non_simulee.R`** : `sans_p` de J2, 8 → 7.
- **`concordance_doc_moteur.R`** et son test : retirer `fiche:bartels` de `REGISTRE_RUBRIQUE7`, 39 → **38**.
- **À ajouter**
  1. Cas négatif : avec `type` remis à `"test"`, la famille E. de `premium` compte de nouveau quatre membres et p = 0,350.
  2. T = 7, δ̂ = 1 : aucune ligne de famille E., la ligne globale est présente.
  3. σ_USP `identical()` avec et sans l'entrée du catalogue.

`concordance_doc_moteur.R --strict` relève 7 écarts après le changement. **[V]** Le commit `docs:` minimal (M32) porte sur :
- `sec:base-residus` (l. 10328) : « cinq » → « quatre » ;
- `sec:calibration-mc` (l. 20250) : 6 → 5, 35 → 36, 34 → 35 ;
- `sec:synthese` (l. 22966-22969) : 6 → 5, 5 → 4, « cinq p-values exactes » → « quatre » ;
- `fiche:bartels` : retrait de `\Pertinence` ;
- `tab:tracabilite-puissance` : retrait de la rangée Bartels.

### A.9 Affichage

**Rien à changer** dans `R/display_helpers.R` ni `app.R`. L'affichage lit `type`, `verdict` et `mc_nom`, et aucun des deux fichiers ne nomme cette ligne. `test_rapport_html.R` passe avec les références recalculées. **[V]** `app-review` ne voit que la longueur des textes de #660.

---

## B. Mesures publiées avec Bartels dans E.

### B.1 Ce qui reste valable

| Mesure | Statut après #659 | À dire au document |
|---|---|---|
| Niveau des p de famille et globale (#297, R = 2 000) | Composition redevenue la courante (E. : 3 ou 5 ; LC : 17, 22 ou 23) | Retirer les réserves des l. 19896-19906 |
| Puissance des familles (#379, 300 réplications) | **Décrit le moteur courant** | Redevient la source citée pour E. et LC |
| #48, tableau F1, lignes E. et LC (avec Bartels) | **Ne décrit plus le moteur livré** | Ne plus citer comme niveau ou puissance courants |
| #48, F6, colonnes « sans Bartels » | Décrit la composition courante | Une phrase : c'est la même mesure que #379 |
| #48, F3 à F5, ligne de Bartels | Valable pour les p **restituées** (exacte ou Monte-Carlo), à l'état du moteur où la ligne était un test ; plus un taux de verdict | Rubrique 6 de la fiche, sur le modèle de `fiche:smirnov` |
| #116, #166, #221, #229 | Sans Bartels, inchangées | Rien |
| Multiplicité de #297 (T-F3) | Décrit la composition courante quant à Bartels | L. 20612-20614 : Bartels est un diagnostic |

Appui pour #379 :
- L'empreinte sans commentaires du moteur d'avant #48 est celle du moteur de #379 (`15a74c3d…`). **[V]**
- Sur les 2 400 réplications de la mesure de #48, la p de E. et la p globale recalculées sans Bartels égalent celles de #379 au bit près, 2 400 sur 2 400 chacune. Les 31 p Monte-Carlo communes aussi. **[V]**

Réserve pour #297 : son moteur a une autre empreinte (`48adec17…`). L'identité de ses p avec celles du moteur courant n'est pas revérifiée ici. **[NV]**

### B.2 Scripts hors CI

| Script | Décision | Motif |
|---|---|---|
| `tests/puissance_t8.R` | **Adapter : retirer les compléments de #48**, en revenant au fichier de `18c8107` (md5 `f952813e…`) | En l'état, le contrôle bloquant C1 ne compare aucune réplication et le script sort en code 1. **[V]** |
| `tests/calibration_mc_t8.R` | **Garder le code, adapter les commentaires** | `--essai --R 2` rend le code 0. T1 mesure la p_mc de Bartels ; T2 dit « sans objet (aucune p retenue) ». Aucun contrôle sans objet. **[V]** |
| `tests/grille_regime_t8.R`, `tests/p_conditionnelle_regime_t8.R` | Liste fermée (#662) | Partie D |

- **Pourquoi retirer plutôt que figer `puissance_t8.R`.** Un arrêt nommé sur `--familles` rendrait non rejouable la mesure que le document cite, défaut que CV-19 corrige.
- `18c8107` est l'état du script juste avant les compléments. `--familles --essai --n 2 --jeu J1` y rend le code 0 sur le moteur modifié. **[V]** `test_copies_fk.R` reste vert (27 sur 27). **[V]**
- La mesure de #48 garde sa trace : commit et md5 du script sont dans l'en-tête de `20261128-issue48-familles-ln.md`.
- À faire : un commit `tests:` neuf (pas de réécriture) ; une phrase d'en-tête qui renvoie à cette mesure et à `89177c7` ; le retrait de la section (v) de `test_outillage_mesure.R` (l. 801-966, et l. 57-60 de l'en-tête).

---

## C. #660 — Textes de lecture conjointe

### C.1 Textes

Exécutés sur les sept cas : aucun nombre ne change. **[V]**

```r
DETAIL_P_FAMILLE <- paste(
  "Diagnostic sans verdict : une p de famille faible met en cause le modele ajuste",
  "(p plug-in non exacte) sans designer l'hypothese en defaut, et une p elevee",
  "n'atteste pas l'adequation (puissance le plus souvent faible dans les simulations",
  "sur 8 annees). Tests (cles mc_nom) : [%s], voir aussi \"p globale (minP, lecture",
  "conjointe de la batterie)\".")

DETAIL_P_GLOBALE <- paste(
  "Diagnostic sans verdict : une p globale faible met en cause le modele ajuste, compte",
  "tenu des %d tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo",
  "et non les p retenues), sans designer l'hypothese en defaut. Une p elevee n'atteste",
  "pas l'adequation (puissance le plus souvent faible dans les simulations sur 8",
  "annees), voir les \"p de famille (minP, lecture conjointe)\".")
```

- **Longueurs** : p de famille, 387 caractères au plus (M1 de `reserve2`) ; p globale, 391. Plafond de #514 : 400, deux phrases. **[V]**
- **« Tests » et non « Tests de la famille »** : avec la formule longue, M1 atteignait 401 caractères.
- **« le plus souvent »** est nécessaire : « puissance faible » seul serait faux.
- **« dans les simulations sur 8 annees »** dit où la mesure est faite. La phrase reste vraie à tout T et pour `reserve2`, mesuré sur un triangle 8 × 8. Le trapèze n'a pas de mesure propre. Cela respecte la réserve de #506 (pas de qualificatif de T laissant croire à une propriété du jeu traité).

### C.2 Appui

Sources : `docs/tableaux/20261127-issue379-familles-ln.md` (F1) et `20261127-issue379-issue494-puissance-mw.md` (F1). Décompte refait au seuil 0,10 sur les 50 cellules sous alternative. **[V]**

| Méthode | faible | non distinguée du niveau | intermédiaire | substantielle | total |
|---|---|---|---|---|---|
| Lognormale | 20 | 7 | 3 | 0 | 30 |
| Merz-Wüthrich | 11 | 6 | 0 | 3 | 20 |

- 44 cellules sur 50 sont faibles ou non distinguées du niveau.
- Les six autres : F. sous rupture (0,520 et 0,500), B. sous rupture sur J1 (0,503), M1 sous ordonnée à l'origine (0,757) et sous dérive calendaire (0,560), LC sous ordonnée à l'origine (0,583).
- **Non-spécificité** : sous AR(1) sur J1, B. 0,337 contre E. 0,227 ; sous dérive calendaire, M1 0,560 contre M3 0,267.
- Ce sont des constats de simulation sous plan. Leur intervalle dépend du nombre de réplications ; il ne dit rien de l'erreur d'approximation en T.

### C.3 Tests et patch

Dans `test_p_famille.R` (l. 171-191) :
- `identical(DETAIL_P_GLOBALE, …)` avec le nouveau texte à la lettre ;
- `startsWith(DETAIL_P_FAMILLE, "Diagnostic sans verdict : une p de famille faible met en cause")` ;
- `grepl("sans designer l'hypothese en defaut", …)` sur les deux textes ;
- `grepl("Tests (cles mc_nom) : [%s], voir aussi", …)` ;
- cas négatif : « puissance non mesuree » absent des deux textes.

Patch non numérique (`tests/patcher_reference.R`), après la régénération de #659 :
- cinq cas lognormaux : `^tests\[\[(50|51|52|53|54)\]\]\$detail$` (essai à blanc sur `premium` : 5 feuilles, 58 056 autres identiques) **[V]** ;
- `reserve2` et `reserve2_trapeze` : `^tests\[\[(22|23|24|25)\]\]\$detail$` (4 feuilles chacun).

Les commentaires l. 5819-5829 et 5836-5845 citent « puissance non mesuree » : à accorder.

---

## D. #661 et #662

### D.1 #661 : protocole

**Fichier** : `tests/calibration_regime_p_exactes_t8.R`, hors CI, sans modification du moteur.

**Lignes (huit)**
- Sur `f$z` : Durbin-Watson, suites, Bartels, Smirnov (partition `x > median(x)`).
- Sur r = y/x : Spearman contre volume et contre temps, Mann-Kendall, Cox-Stuart.
- Chaque p vient de la fonction de la ligne : `dw_p_exacte()`, `runs_p_exacte()`, `bartels_p_exacte()`, `ks.test()`, `cor.test(exact = TRUE)`, `mk_p_exacte(plancher = 0)`, `test_cox_stuart(plancher = 0)$p`.
- Shapiro-Wilk à loi nulle simulée, présent dans l'ancien tableau, n'est plus une ligne du moteur : il sort, et le document le dit.

**Plans (quatre, tous conformes à H0)**

| Plan | Volumes | β et γ | δ vrai |
|---|---|---|---|
| P1 | J1 (102 à 132) | ajustés à J1 (γ̂ = −1,934) | 1 |
| P2 | J2 (50 à 300) | ajustés à J2 (β̂ = 0,7017, γ̂ = −2,320) | 0,664 |
| P3 | J2 | ceux de J2 | 1 |
| P4 | J2 | ceux de J2 | 0 |

**Tirages** : R = 20 000 jeux par plan ; réajustement par `usp_ajuster()` ; régime par `usp_regime()$pi_constant`. Il n'y a pas de B, aucune p Monte-Carlo n'étant calculée. L'incertitude vient donc de R seul.

**Graines** : `engine_sous_graine(41000000 + rang, matrix(rnorm(R * 8), R, 8, byrow = TRUE))`, rangs 1 à 4. Aucune collision littérale trouvée dans `tests/`. **[V]**

**Tailles exactes de référence** (enumérées, T = 8, sans ex æquo) **[V]**

| Ligne | α = 0,10 | α = 0,05 |
|---|---|---|
| Durbin-Watson | 0,10 | 0,05 |
| Suites | 4/70 = 0,0571 | 0 |
| Bartels | 0,09613 | 0,04702 |
| Smirnov | 2/70 = 0,0286 | 0,0286 |
| Spearman (deux lignes) | 0,09618 | 0,04583 |
| Mann-Kendall | 0,06101 | 0,03115 |
| Cox-Stuart | 0 | 0 |

Pour Cox-Stuart, ajouter le repère p ≤ 0,125, de taille 0,125.

**Sorties, par plan, ligne et seuil**
- n, k, taux, intervalle de Clopper-Pearson à 95 %, taille exacte, classe : sachant π̂ constant (**mesure principale**).
- Mêmes comptes hors régime et sur tous les jeux, pour mémoire ; hors régime, le moteur n'attribue pas ces p.
- Pour les quatre lignes sur z : p idéale, calculée sur les innovations.
- Effectifs par régime et réajustements en échec.

**Contrôles bloquants (code 1)**
1. p idéale des lignes sur z, tous jeux : taille exacte dans l'intervalle à 99,9 %, quatre plans.
2. Lignes sur r, tous jeux, P1 et P3 (π vrai constant, donc loi exacte sans condition) : même contrôle.
3. k = 0 pour les suites à 0,05, et pour Cox-Stuart à 0,10 et 0,05.
4. Sur les cinq premiers jeux à π̂ constant de chaque plan, les huit p sont `identical()` aux `p_exacte` de `run_engine(B = 99)`.
5. Aucun contrôle ne porte sur zéro jeu.

**Fichiers** : `docs/tableaux/<AAAAMMJJ>-issue661-regime-p-exactes.md` et `-comptes.tsv` (n et k par cellule). En-tête : commit, md5 du moteur et du script, plateforme, graines, durée. Les valeurs par jeu restent hors du dépôt (`--brut`, md5 cité). Écriture sur `--ecrire` seulement, arbre propre, sans écrasement.

**Durée** : essai chronométré à R = 800 sur machine libre, 0,045 à 0,063 s par jeu et par processus. **[V]** Extrapolation à 4 × 20 000 jeux sur 4 processus : **environ 20 minutes**, jusqu'à 25 sous charge.

### D.2 #661 : critère de lecture, à fixer avant l'exécution

Classes de `sec:calibration-mc`, référence = taille exacte :
- *compatible* : référence dans l'intervalle ;
- *écart mineur* : référence hors de l'intervalle, estimation dans [réf/2 ; 3 réf/2] ;
- *écart non tranché* ; *distorsion matérielle* : intervalle disjoint de la bande ;
- bande non appliquée si réf < 2/n.

| Résultat | Suite |
|---|---|
| Compatible ou écart mineur partout | Tableau et phrases du document |
| Distorsion matérielle **conservatrice** | Documentée ; aucune modification du moteur : la p reste valide comme borne, au prix de la puissance |
| Distorsion matérielle **libérale** sur une ligne à verdict | **Arrêt**, retour à `actuary`, puis question au mainteneur (option (c) de CV-18) |

Dire aussi le nombre d'exclusions attendues par hasard, 5 % des cellules évaluables. Les intervalles d'un même plan sont corrélés.

**Aperçu, à ne pas citer au document** (R = 4 000, script hors dépôt, α = 0,10, sachant π̂ constant) **[V]** :

| Ligne (taille exacte) | P1 (n = 1 998) | P2 (1 502) | P3 (2 002) | P4 (863) |
|---|---|---|---|---|
| Durbin-Watson (0,100) | 0,093 | 0,104 | 0,097 | 0,103 |
| Suites (0,057) | 0,058 | 0,057 | 0,061 | 0,049 |
| Bartels (0,096) | 0,094 | 0,109 | 0,108 | 0,115 |
| Smirnov (0,029) | 0,027 | 0,025 | 0,026 | 0,036 |
| Spearman / volume (0,096) | 0,096 | 0,080 | 0,094 | 0,122 |
| Spearman / temps (0,096) | 0,098 | **0,048** | **0,052** | **0,051** |
| **Mann-Kendall (0,061)** | 0,057 | **0,021** [0,014 ; 0,029] | **0,019** [0,014 ; 0,027] | **0,016** [0,009 ; 0,027] |

- **Mann-Kendall** : l'intervalle est disjoint de la bande [0,031 ; 0,092] sur P2, P3 et P4. Distorsion matérielle **conservatrice** sur les volumes de J2, aucune sur J1.
- **Confirmation indépendante, déjà versionnée** : `20261008-issue166-calibration-J2.md`, T1 bis, Mann-Kendall au bord 1 : 0,0305 pour une référence de 0,0711 ; 0,0055 pour 0,0336 au seuil 0,05. **[V]** Cette mesure porte sur la p Monte-Carlo, avec d'autres graines.
- **Mécanisme probable [H]** : les petits volumes de J2 sont en début et en fin de période. δ̂ = 1 sélectionne les séries où leurs écarts sont faibles, donc peu de tendance.
- **Conséquence** : dans ce régime et avec ce type de volumes, un OK de Mann-Kendall dit encore moins que sa puissance nominale. Aucun verdict de rejet n'est affaibli.
- Aucune distorsion libérale matérielle dans l'aperçu.

**Tableau remplacé** : « Calibration mesurée par régime » de `sec:base-residus` (l. 10366-10400).

### D.3 #662 : liste fermée

**Fichier commun** `tests/outils_mesure_regime.R` (règle CV-20 ; son md5 est cité par les relevés des deux scripts) :

```r
STATS_APRES_221 <- "Bartels"   # liste fermee ; non couverte par ces mesures
controler_liste_fermee <- function(catalogue, brut, apres, quoi = "") {
  if (!length(catalogue) || !length(brut) || !length(setdiff(catalogue, apres)))
    stop(quoi, "liste fermee : comparaison vide")
  if (length(x <- setdiff(apres, catalogue)))
    stop(quoi, "liste fermee STATS_APRES_221 perimee, absente du catalogue : ", paste(x, collapse = ", "))
  if (length(x <- intersect(apres, brut)))
    stop(quoi, "liste fermee STATS_APRES_221 perimee, presente dans les valeurs brutes de #221 : ", paste(x, collapse = ", "))
  if (length(x <- setdiff(catalogue, c(brut, apres))))
    stop(quoi, "statistique(s) du catalogue sans colonne p_mc: dans les valeurs brutes de #221 et hors de la liste fermee STATS_APRES_221 (",
         paste(apres, collapse = ", "), ") : ", paste(x, collapse = ", "))
  invisible(TRUE)
}
```

Les deux scripts écrivent en T0 : « Statistiques du catalogue non couvertes par cette mesure (liste fermée) : Bartels ».

**`grille_regime_t8.R`** : l. 419, `STATS <- setdiff(names(USP_CATALOGUE_MC), STATS_APRES_221)` ; appel du contrôle avant `BRUT221` (l. 642).

**`p_conditionnelle_regime_t8.R`, huit points** (prototype exécuté)
1. L. 946 : `STATS` comme ci-dessus.
2. L. 925-927, `hors_t2()` : exclure `STAT_LIGNE[STATS_APRES_221]`.
3. L. 1940-1948 : `arret_brut221()` appelle le contrôle commun.
4. et 5. L. 2875 et 2889 : les listes bootstrap factices doivent porter Bartels (p `NA`, motif `MOTIF_MC_AUCUNE_REPLIC`), sinon `add()` refuse.
6. L. 2970 : 32 → 31 et 21 → 20.
7. L. 3056 : 45 → 44.
8. L. 3356 : comparer les noms à `names(USP_CATALOGUE_MC)`, non à `STATS`.

**Résultats du prototype [V]**
- Pré-vol J1, J2, J3 : aucune erreur, aucune discordance non expliquée.
- `--jeu J1 --essai --R 2` : tous les contrôles sont OK, sauf celui du point 8, dont la correction reste à exécuter.
- Cas négatif : avec une entrée `Nouvelle` ajoutée au catalogue, les deux scripts s'arrêtent.

**Tests** : dans `test_outillage_mesure.R`, un cas positif et quatre refus (statistique inconnue, liste périmée des deux côtés, comparaison vide). Dans `test_affichage_regime_t8.R`, l. 175 : `names(STAT_LIGNE)` = `c(STATS, STATS_APRES_221)`.

**Deux contrôles de la grille échouent déjà avant #48 [V]** (vérifié sur `1c07f68^`)
- (s) : le tableau T1 bis de #221 a 34 statistiques, le script en attend 31 depuis #302 et #303.
- (graines) : le littéral 20800000 figure dans des tests unitaires depuis #240.
- Avec la seule liste fermée, le script dépasse son arrêt mais finit en « Bilan : ÉCHEC » et refuse `--ecrire`.
- Corrections : pour (s), liste fermée des retirées (`LB1`, `BP2`, `LB1r`), essayée et OK ; pour (graines), exclure la graine du flux par défaut citée par les tests. Voir Q-1.

---

## E. Document, ADR, `CONTEXT.md`

### E.1 Surface d'impact par `\label`

| `\label` (lignes) | Modification |
|---|---|
| `sec:convention-restitution` (4568-4600) | m-28, m-27 |
| `sec:nature` (7746, 7847-7861, 7989-8060) | m-19 ; Bartels passe aux diagnostics dont R1 ne lit pas le plancher ; Bartels ajouté aux diagnostics par décision |
| `sec:t8` (8357-8372, 8495) | m-18 ; phrase de sélection |
| `tab:nature` (8752-8757, 8737) | Bartels : diagnostic par décision, aucune p retenue ; m-24 |
| `tab:conv` (9148) | « énumération » → « programmation dynamique » |
| `tab:pmin` (9609-9615) | Plancher de Bartels lu dans `bootstrap$p_min_mc` |
| `tab:tracabilite-puissance` (10162, 10210) | Retrait de la rangée ; m-21, m-22 |
| `sec:base-residus` (10299-10436) | Trois diagnostics au lieu de deux ; « quatre » ; m-20 ; tableau de #661 |
| `sec:index-fonctions` (3723) | « p exacte par programmation dynamique » |
| `sec:h4` (13121) | Bartels : diagnostic |
| `fiche:durbin-watson` (13240-13244) | Renvoi à l'ancien tableau (« 9,0 % ») à refaire après #661 |
| `fiche:bartels` (13434-13530) | Six rubriques ; m-23, m-24 |
| `fiche:durbin-watson-ratios-bruts` (13993) | m-17 |
| `sec:lecture-conjointe` (19822-19965) | Textes T-1 et T-2 ; réserves Bartels retirées ; sources de #379 |
| `fiche:p-famille` (19985, 20060) | E. : « trois ou cinq » ; lecture accordée à T-1 |
| `fiche:p-globale` (20108-20150) | 17, 22 et 13 membres ; 0,131 et 0,650 ; « environ 13 % », « dix-sept membres » |
| `sec:calibration-mc` (20250, 20286, 20349, 20612, 20687, 20698-20703) | Décomptes ; Bartels diagnostic ; scripts de nouveau exécutables, Bartels non couverte |
| `sec:synthese` (22775, 22937, 22966, 23117) | #663 ; décomptes |

Valeurs de #379 à citer pour E. sous AR(1), J1 / J2, seuil 0,10 : 0,227 [0,181 ; 0,278] / 0,180 [0,138 ; 0,228]. Ligne globale : de 0,130 (tendance, J2, non distinguée du niveau) à 0,397 (rupture, J1). **[V]**

**`fiche:bartels`** : garder les mesures de #48 en rubrique 6, comme le fait `fiche:smirnov`. Les introduire par « Mesures des p-values exacte et de Monte-Carlo restituées, à l'état du moteur du fichier, où la ligne était de type test ». Raison de l'absence de verdict : « un seul test d'autocorrélation d'ordre 1 est désigné par base, Durbin–Watson ; Bartels, rapport de von Neumann sur les rangs des mêmes résidus dans le même ordre, vise la même dépendance, et aucun gain de puissance n'est établi (Durbin–Watson rejette plus souvent dans deux cellules sur six, sans distinction dans les quatre autres) ; la p-value n'est pas écartée pour sa qualité ».

### E.2 Les deux phrases de #663

**Ligne `OK`**, après « au-dessus du seuil d'alerte. » :

> Un tel \code{OK} est un non-rejet~: il n'établit pas l'hypothèse testée, la puissance étant le plus souvent faible à $T = 8$ (rappel final de cette section).

Elle doit précéder « Pour le TOST et le test de Pitman… », car un OK y est un rejet.

**Rappel final**, après la phrase sur les taux d'ECHEC sous le modèle :

> À l'inverse, l'absence de rejet n'établit pas les hypothèses~: au seuil $0{,}10$ et à $T = 8$, Durbin--Watson ne rejette que dans $26~\%$ des cas une autocorrélation d'ordre~1 de $0{,}5$ (fiche~\ref{fiche:durbin-watson}), aucun test invariant de~H2 ne dépasse $13~\%$ (J1) ou $34~\%$ (J2) contre l'écart de variance le plus grand de la famille réglementaire (fiche~\ref{fiche:breusch-pagan-koenker}), Shapiro--Wilk ne rejette une loi exponentielle que dans $45~\%$ des cas (fiche~\ref{fiche:shapiro-wilk}), et la p globale ne passe sous $0{,}10$ que dans $13$ à $40~\%$ des jeux simulés sous une autocorrélation, une tendance ou une rupture (section~\ref{sec:lecture-conjointe}).

| Chiffre | Source interne **[V]** | Nature |
|---|---|---|
| 0,2624 | `20260930-issue116-exact-J1.md`, A5 | Quantité exacte, quadrature d'Imhof, π̂_t constant |
| 0,1267 et 0,3433 | `20261020-mesure-lb1-dw-t8.md`, section 5 | Borne exacte sous un modèle limite, adéquation à T = 8 non vérifiée |
| 0,4546 [0,4477 ; 0,4616] | `20261018-issue118-normalite.md` | Simulation i.i.d., p de Royston, non retenue par le moteur |
| 0,130 à 0,397 | `20261127-issue379-familles-ln.md`, F1 | Simulation sous plan, 300 réplications |

### E.3 Mineurs

- **m-17** : la phrase redevient vraie. Ajouter : « La ligne de Bartels, sur les rangs de $z_t$, est un diagnostic par décision, sans verdict (fiche~\ref{fiche:bartels}). »
- **m-18** : ajouter « loi de permutation du rapport de von Neumann sur les rangs (Bartels, $T \le 9$, sans ex \ae quo) ».
- **m-19** : ajouter `\code{bartels\_p\_min()}` à la liste.
- **m-20** : « sept » → « huit » ; ajouter « Bartels~: loi de permutation EXACTE de RVN sur les T! ordres (T <= 9, sans ex aequo) » et, à π̂_t variable, « loi de permutation de RVN (T <= 9, sans ex aequo), \dots ».
- **m-21** : sans objet dans le tableau, la rangée sortant. Dans la fiche : « niveau 0,123 / 0,117, compatible avec la taille exacte 0,0961 (300 réplications par jeu, mêmes séries d'innovations sur J1 et J2) », avec les intervalles du fichier.
- **m-22** : « Non étudié par ce protocole » → « Non étudié par les volets~A et~B » ; retirer « le test de Bartels » et renvoyer à sa fiche.
- **m-23** : « calculée par programmation dynamique, sans tirage~; elle rend les effectifs de l'énumération des $T!$ ordres (contrôlé par les tests unitaires) ».
- **m-24** : « Distribution exacte à privilégier » → « Loi exacte sous $\pi_t$ constant~; niveau conditionnel à $\hat\pi_t$ constant mesuré en section~\ref{sec:base-residus} » (l. 8737 et ligne de Bartels). Dans la fiche : « niveau exact sous $\pi_t$ constant, sans hypothèse sur la loi des $\varepsilon_t$, mais non conditionnellement à $\hat\pi_t$ constant ».
- **m-27** : « 32 fois sur 54 ». **[V]** après #659.
- **m-28** : **ne pas passer à six.** Après #659, le compte revient à cinq (quatre de type test, et Cox-Stuart). **[V]** Le texte actuel redevient juste.

Texte de `sec:t8` et de la fin de `sec:base-residus` : « non quantifiés au-delà » disparaît. Rédaction à arrêter sur la sortie de #661, en citant l'effet sur Mann-Kendall s'il est confirmé.

### E.4 ADR et `CONTEXT.md` (écrits par `architect`)

- **ADR 0003** (m-54), une annotation :
  - l'entrée `Bartels`, ajoutée en fin de catalogue par #48 (`1c07f68`), porte le catalogue lognormal de 31 à 32 et les statistiques à `extremes` de 13 à 14 ;
  - les « 34 entrées » des annotations antérieures sont datées ;
  - depuis #659 l'entrée est conservée, le point 6 étant tenu par une ligne en diagnostic ;
  - les tirages et les autres p_mc sont inchangés, mesuré.
- **ADR 0001**, une annotation nécessaire : la revue de S11 avait maintenu le test au titre de cet ADR (classement sur l'atteignabilité). Dire que CV-17 (b) ne classe pas sur une puissance estimée. Elle applique la désignation d'un seul test par base, titre « par décision » déjà en vigueur (#299, #302).
- **ADR 0014** et **ADR 0002** : rien.
- **`CONTEXT.md`** : l. 91, 39 → 38 fiches ; l. 59, R1 ne lit plus Bartels ; l. 148 et 176, 14 et 32 inchangés ; « Diagnostic », ajouter Bartels aux exemples par décision s'ils y sont listés.
- **`.claude/rules/moteur.md`** : rien, le compte de 14 reste juste.

---

## Questions au mainteneur

- **Q-1 (extension de périmètre).** Corriger dans #662 les deux contrôles de `grille_regime_t8.R` en échec depuis avant #48 ?
  - (a) Oui, dans le même commit `tests:`. **Recommandé** : sans cela, le script « s'exécute » mais finit en échec et ne peut rien écrire, ce qui vide la décision CV-19.
  - (b) Non : le document le déclare et une issue est proposée.
- **Q-2 (pour information).** Si la sortie officielle de #661 confirme l'effet conservateur sur Mann-Kendall :
  - (a) le documenter. **Recommandé** : le niveau n'est pas dépassé.
  - (b) réexaminer la p retenue de la ligne : cela changerait des résultats, et la p Monte-Carlo de #221 montre le même effet, donc ne le corrige pas.
- **Actes requis** : ordre de régénération, puis visa des cinq verdicts OK → INFO avant tout commit de code sur la branche de travail.

## Ordre proposé

1. #659 sur `claude/regeneration-659` : code, tests, régénération des cinq cas, visa, puis un commit unique et le `docs:` minimal.
2. #660 et son patch sur sept références.
3. `puissance_t8.R` et #662.
4. #661 : script, critère écrit en en-tête **avant** l'exécution, puis sortie datée.
5. `docwriter`, avec #663 et les mineurs.
6. ADR et `CONTEXT.md`.

---

## Retour

- **Statut** : `complet` pour la spécification.
- **Résultat** : Bartels est **pertinent comme diagnostic** : loi exacte, opérant à 0,05, sans gain de puissance établi sur Durbin-Watson à T = 8. Textes, protocole et liste fermée sont spécifiés ci-dessus.
- **Preuves**
  - *Vérifié* : tout ce qui est marqué [V], notamment les sept cas exécutés, l'identité aux références d'avant #48, les 2 400 réplications de #379 retrouvées, les essais à blanc de régénération et de patch, les prototypes de #662 avec leurs cas négatifs, la durée de #661.
  - *Hypothèses* : mécanisme de l'effet sur Mann-Kendall.
  - *Non vérifié* : identité des p entre le moteur de #297 et le moteur courant ; point 8 de `p_conditionnelle_regime_t8.R` corrigé mais non rejoué ; correction du contrôle (graines) ; deux fichiers de tests non relancés sous UTF-8 ; régénération par la CI ; Bartels (1982), toujours non lu sur pièce.
- **Informations manquantes** : aucune source réglementaire en jeu.
- **Décisions non résolues** : Q-1, ordre de régénération et visa (mainteneur) ; Q-2 après la sortie de #661.
- **Critères déclenchés** (`routage.md`, § 4) : changement de résultat (cinq verdicts, deux p de lecture conjointe). Pour la validité à T = 8 des p exactes sachant π̂ constant, aucun résultat exact n'existe ; la simulation de #661 la mesurera sous quatre plans seulement.
- **Constats hors périmètre** (ADR 0018)
  1. `grille_regime_t8.R`, contrôles (s) et (graines) en échec avant #48 : E6 si l'on y range les scripts de mesure, sinon « aucun ». Preuve en D.3.
  2. `fiche:durbin-watson` (l. 13240-13244) cite l'ancien tableau sans script : absorbé par #661.
  3. Effet conservateur sur Mann-Kendall et Spearman / temps à δ̂ = 1, présent depuis #221 dans T1 bis de J2 : effet sur la lecture d'une p-value, absorbé par #661.
- **Prochaine action recommandée** : poser Q-1, puis confier #659 à `coder-approfondi` en `high`, sur branche éphémère, avec A.2, A.6 et A.8.

Essais utiles, tous sous `/tmp/claude-0/s/114697251838/scratchpad/` : `diff659.txt` (diff du moteur pour #659), `patch.py` et `patch2.py` (avec #660), `proto.py` (#662), `regime.R` et `reg4000.log` (#661), `cmp2.R` (confrontation à l'avant-#48), `f6.R` (#379 contre #48).
