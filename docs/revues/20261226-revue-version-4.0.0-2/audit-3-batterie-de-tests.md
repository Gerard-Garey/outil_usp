# Audit de version, consultation 3 : `engine.R`, § 5, 6 et 9 (robustesse, batterie de tests, graphiques)

*Rédigé par `audit` (IA) le 26/12/2026. Tête auditée `bc2c0a61` ; `R/`, `app.R`, `tests/` et `DESCRIPTION` inchangés à la tête de branche en fin de lecture (`git diff --quiet bc2c0a61 HEAD`). Aucune écriture dans le dépôt.*

## 1. Couverture

### 1.1 Lu en entier

- `R/engine.R` :
  - § 5, l. 6556-6613 ; § 6, l. 6615-8653 ; § 9, l. 12875-13660 (le lot) ;
  - appelés et appelants : l. 5164-6555 (p Monte-Carlo, registre `add()`, p de famille, `usp_bootstrap()`, ajustement contraint, rapport de vraisemblance), 2180-2560 (condition du premier ordre), 19380-19640 (appel par `run_engine()`), 19980-20177 (renvois, table des tests).
- Les dix-huit fichiers de test du lot, en entier (9 090 lignes), et `outils_unitaires.R`.
- `docs/latex/doc_tests_usp.tex` : 7777-8470 (doctrine des p-values), 8764 à la famille M3 du tableau 1, 11198-11468 (constante, TOST), 12015-12180 (Mann-Kendall, Cox-Stuart), 12681-12756 (position de δ), 14413-14470, 14716-14760, 14843-14970 (suites sur ratios bruts, Rosner en partie, Cook, leviers), 15095-15475 (rapport de vraisemblance, jackknife, IC en partie), 15638-16155 (graphiques), 20180-20490 (p de famille).

### 1.2 Non lu

- Les autres fiches H1 à H4 et stabilité du `.tex` : Pitman, Student, Fisher, R², RESET, Spearman, les six de H2, les dix de H3, Durbin-Watson, Ljung-Box, suites sur z, Bartels, centrage, variance unitaire, sup-F, CUSUM, Grubbs. Leur accord avec le code n'est vérifié que par le tableau 1 et par les tests.
- Le corps des statistiques (§ 3 du moteur, lot 2), hors celles que ces mesures appellent.
- `tests/test_reproductibilite.R` et la batterie complète : consultation 9.

### 1.3 Verdicts

| Décision | Verdict | Fondement |
|---|---|---|
| D-2 | confirmée | Ligne de Bartels sur le jeu de contrôle : p exacte 0,4703, p Monte-Carlo, erreur et `p_min` gardées ; sur le jeu à δ̂ intérieur, de même, sans p exacte (π̂ variable). Verdict INFO, p retenue, nature et sens `NA`. Même forme que « Correlation ratio S/P vs temps ». `test_bartels.R` : 33 sur 33 |
| D-6 | confirmée, au seuil par défaut | À δ̂ = 1 et α = 0,10, la famille E. manque à T = 5, 6 et 7. À α = 0,25, seuil admis, elle revient à T = 6 et 7, les suites redevenant un test : précision manquante, mineur m-3 |
| D-177 | confirmée | Statistique `NA` : ligne « non applicable », loi, sens et p `NA`, sans la phrase du diagnostic ; motif d'ex æquo une seule fois, en fin de commentaire |
| D-178 | confirmée | 316, 131, 423 et 650 sur 1 000 redonnés par `identical()` ; le cas négatif, type « test » remis à Bartels, rend 350 et 136 |

## 2. Constats de version

Cinq défauts, gravité majeure, importance normale. Aucun ne touche σ_USP, une p-value ou un verdict.

### N3-1 — Le commentaire du rapport de vraisemblance écrit « LR = 0 » quand le LR n'est pas nul

- **Emplacement** : `R/engine.R:8590` (texte choisi sur l'absence de p Monte-Carlo, non sur la valeur du LR) ; `R/engine.R:6513` (`usp_lr_delta()` ne connaît pas les volumes constants).
- **Constat** : dès que la p Monte-Carlo manque, le commentaire dit « LR = 0 : borne atteinte par l'estimation ».
- **Preuve 1**, par `run_engine()` : huit volumes d'étendue relative 2,8e-7 à 3,4e-7, une année à perte très faible, B = 99. La ligne porte `stat` = 1,04e-6 à 1,25e-6, et son commentaire dit à la fois « Aucune simulation sous le modele ajuste ne reproduit la valeur observee : incompatibilite du modele avec les donnees », « LR = 0 » et « LR nul par construction ». La première phrase est une fausse alerte.
- **Preuve 2**, en appel direct : jeu de contrôle, `usp_lr_delta(f, B = 40)` : `stat` = 0,5512, même texte.
- **Test** : `tests/unitaires/test_textes_inconditionnels.R:100` exige ce texte aux deux bornes, dont celle où LR = 0,55. Il fige le défaut.
- **Effet** : dans un dossier, une ligne contredit sa propre statistique. Par `run_engine()`, il faut des volumes presque identiques : rare.
- **Solutions** : (1) écrire « LR = 0 » seulement si le LR est nul, une phrase neutre sinon, et rendre LR = 0 dans la bande des volumes constants ; corriger le test. (2) Le texte et le test seuls. (3) Maintenir, avec une réserve au document.
- **Avis** : solution 1. Aucune référence ne change, d'après la lecture du code.

### N3-2 — Le profil de vraisemblance en γ n'est pas toujours un minimum

- **Emplacement** : `R/engine.R:6602-6607`, `usp_profil()`.
- **Constat** : pour chaque γ, δ est cherché par une seule `optimize()` sur [0 ; 1]. L'objectif a souvent un minimum local à chaque borne, et la recherche s'arrête parfois au mauvais.
- **Preuve** : comparaison au minimum sur une grille de δ.

| Jeux | Écart supérieur au seuil | Pire écart (−2 ln L) |
|---|---|---|
| 150 jeux tirés, T = 5 à 12, volumes peu à très dispersés | 42 au-dessus de 0,001 | 0,76 |
| 80 jeux simulés, volumes du jeu de contrôle, T = 8 | 0 au-dessus de 0,01 | 0,001 |
| 80 jeux simulés, volumes du jeu à δ̂ intérieur, T = 8 | 12 au-dessus de 0,01 | 0,084 |
| volumes de 1 à 10⁷, T = 8 | — | 6,3 ; le profil en γ̂ vaut −21,18 pour un minimum de −26,27 |

  Le profil en δ, lui, est juste (0 écart sur 150). Ajouter les deux bornes aux candidats ramène l'écart à 2e-9 sur les 160 jeux à T = 8.
- **Tests** : aucun ne le voit. Recherche réduite à [0 ; 0,5] par mutation : `test_lr_delta.R` reste à 44 sur 44.
- **Effet** : `res$profil$gamma_obj` et `plots_data$profil_gamma` sont faux. Rien ne les affiche (aucune lecture dans `display_helpers.R` ni `app.R`) ; le `.tex` les décrit comme un profil (l. 1778). Gravité à la limite du mineur pour cette raison.
- **Solutions** : (1) ajouter δ = 0 et δ = 1 aux candidats, avec un test contre une grille. (2) Retirer le profil en γ, que rien ne lit. (3) Maintenir et le dire.
- **Avis** : solution 1 ou 2, au premier commit qui régénère les références (comme #694) : les deux les changent (écart actuel de 6e-4 sur le jeu de contrôle et de 1,6e-4 sur l'autre, pour une tolérance de 1e-6 en relatif).

### N3-3 — Mann-Kendall au-delà de douze années : loi dite exacte, p exacte absente, raison non dite

- **Emplacement** : `R/engine.R:7406` (champ `loi`) et l. 7415-7419 ; borne T ≤ 12 dans `.mk_loi_exacte()`, l. 3382.
- **Preuve** : volumes constants, T = 13 et 15 : `p_exacte` `NA`, p Monte-Carlo retenue, `loi` = « loi exacte de S (distribution mahonienne) », commentaire sans raison. Même champ `loi` à T = 8 avec ex æquo, où la raison est donnée.
- **Contradiction** : le `.tex` écrit que « le commentaire nomme la raison » (l. 12061) ; le tableau 1 donne la p exacte retenue « si π̂_t constant et sans ex æquo », sans T ≤ 12 (l. 8907). Spearman et Bartels ont, eux, une mention pour T > 9, et Bartels un champ `loi` qualifié depuis sa revue finale.
- **Effet** : au-delà de douze années, la table du dossier annonce une loi exacte pour un verdict de simulation. T = 8 n'est pas touché sans ex æquo.
- **Solutions** : (1) mention « T > 12 » en tête, et champ `loi` qualifié quand la p exacte manque ; tableau 1 complété. (2) Champ `loi` toujours qualifié « (T <= 12, sans ex aequo) » : quatre références à modifier, sans nombre changé. (3) Document seul.
- **Avis** : solution 1, sans effet sur les références.

### N3-4 — Marge du test d'équivalence arrondie au pourcent dans le commentaire

- **Emplacement** : `R/engine.R:7084`, format `%.0f`.
- **Preuve** : jeu à δ̂ intérieur, `run_engine(theta_equiv = 0.125)` : verdict OK, commentaire « Delta = 12 % de la moyenne de y » pour une marge de 12,5 %. À 10,5 % : « 10 % » ; à 9,5 % : « 10 % ».
- **Test** : `test_inoperance.R:1346` recopie la même formule et ne peut pas voir l'erreur.
- **Effet** : la ligne qui prouve la proportionnalité cite une marge fausse. La valeur juste reste dans l'estimation et dans les métadonnées. L'application admet la saisie, au pas de 1 % mais au clavier libre.
- **Solutions** : (1) écrire la marge telle que saisie. (2) Refuser une marge qui n'est pas un pourcentage entier. (3) Maintenir.
- **Avis** : solution 1 ; « 10 % » reste écrit de même, les références ne changent pas.

### N3-5 — L'application annonce « test exact » pour une marge fixée a priori (hors lot : 6 et I)

- **Emplacement** : `app.R:1061`, « Marge fixee a priori : test exact ».
- **Preuve** : `run_engine(delta_equiv = 9)` sur le jeu à δ̂ intérieur : `loi` = « t(6) sous le modele auxiliaire pondere (poids estimes : loi approchee) ; marge fixee a priori », `p_exacte` `NA`. Le `.tex` (fiche du TOST, rubrique Loi) : « approchée, même à marge fixée a priori ».
- **Effet** : l'aide promet une exactitude que le moteur et le document refusent, au moment où l'utilisateur choisit sa marge.
- **Solutions** : (1) réécrire l'aide : loi approchée dans les deux cas, la marge relative ajoutant une dépendance aux données. (2) Retirer la phrase.
- **Avis** : solution 1. Critère de l'ADR 0018 : affirmation fausse sur ce que fait le code ; à trier.

## 3. Défauts mineurs

- **m-1** `R/engine.R:7822` : à T ≥ 8 et résidus tous égaux, la ligne D'Agostino dit « T = 8 < 8 ». Appel direct seulement.
- **m-2** `R/engine.R:6965` : seuil de la constante arrondi à l'unité ; volumes de 10 à 1 280 et σ̂ = 0,35 % donnent « |a| >= 0 % de la moyenne de y ».
- **m-3** `.tex`, l. 20386-20387 : l'absence de la famille E. à T = 6 et 7 ne vaut que pour α ≤ 0,20.
- **m-4** `R/engine.R:12946` : à volumes constants, `surface$au_bord` vaut `TRUE`, et le graphique titre « delta est AU BORD », que la ligne « Position de delta » écarte dans ce cas.
- **m-5** `.tex`, l. 12716 : « la vraisemblance est monotone en δ » au bord ; contredit dans 2 cas sur 141 et 6 sur 124 (jeux simulés à δ̂ au bord).
- **m-6** `R/engine.R:13068` : l'argument `T` de `engine_contours_cook()` ne sert pas. `plots_data$gamma_estime` et `delta_boot` ne sont lus par aucun affichage.
- **m-7** Listes de références incomplètes : `test_inoperance.R:1646` sans `premium_interieur` ; `ORACLES297` et `ATTENDU244` sans `reserve2_trapeze`.
- **m-8** Commentaires périmés : `test_inoperance.R:1584` (« cinq références »), `test_p_famille.R:18` (« <test> [<mc_nom>] »), `test_sans_repli_p_non_simulee.R:13` (séparateur « ; »).
- **m-9** `R/engine.R:6771` : « 1 - delta = … » imprime une valeur d'optimiseur dans un commentaire. Cas jamais observé.
- **m-10** Volumes de 1 à 10⁷ : `run_engine()` laisse passer des dizaines d'avertissements « NaNs produced » ; origine non cherchée (lot 2).

## 4. Questions

- **`actuary`** : dans la bande des volumes constants, le LR doit-il être rendu nul (N3-1, solution 1), ou gardé avec un texte neutre ?
- **`actuary`** : quel texte pour la mention « T > 12 » de Mann-Kendall (N3-3) ?
- **Question reprise de la première revue** (`actuary-5`, Bartels) : énumération brute étendue ici à T = 2, 3, 4 et 9, loi et `p_min` identiques ; les tests s'arrêtent à T = 5 à 8. Motif de la ligne quand la statistique manque : « statistique observee non finie : test non applicable ».

## 5. Retour

- **Statut** : `partiel`. Code et tests du lot lus en entier ; une partie des fiches du `.tex` ne l'est pas (§ 1.2).
- **Conclusion** : conforme avec réserves.
- **Tests du lot** : 18 fichiers, 778 assertions, 0 échec, 0 succès inattendu. Rejoués avec un détecteur de comparaisons vides (`NULL` contre `NULL`, `all()` d'un vecteur vide, champ absent) : toutes celles relevées sont voulues ou gardées par une autre assertion.
- **Scénarios** : 31 jeux construits, dont deux séries proportionnelles refusées comme prévu (T = 5 à 30 ; δ̂ à 0, à 1, intérieur ; volumes constants, dans la bande, presque constants ; pertes constantes ; ex æquo ; échelles 1e-6 à 1e8), puis 129 jeux tirés au hasard. Aucune erreur R hors les refus d'usage prévus, aucune p hors de [0, 1], hiérarchie, natures et verdicts conformes à un recalcul.
- **Graphiques** : leviers, résidus, Cook, droite et second QQ-plot, iso-distances, coupe, IC « basic » et jackknife recalculés à part sur les 29 jeux calculés, sans écart. Seul le profil en γ est faux.
- **Non établi** : fréquence de N3-1 sur données réelles ; effet des solutions sur les références, déduit de la lecture du code et non mesuré.
- **Suite proposée** : N3-1, N3-3, N3-4 et N3-5 dans une branche de correction ; N3-2 au premier commit qui touche les références.

## Annexe : mesures

Scripts hors dépôt, `/tmp/claude-0/s/343136038069/scratchpad/etape7/3/` : `inv.R` et `inv2.R` (31 scénarios), `exp1.R` (N3-1 preuve 2, N3-3, N3-4), `exp2.R`, `exp3.R`, `exp12.R` (N3-2, N3-5), `exp5.R` (N3-1 preuve 1, démarrages du jackknife : 436 retraits, aucun optimum manqué), `exp6.R` (énumérations, D-6), `exp7.R`, `exp8.R`, `exp11.R` (recalculs), `exp13.R` (m-5), `fuzz.R` et `fuzz2.R` (129 jeux), `mut.R` (mutation), `instr.R` (détecteur) et `log_*.txt`. `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`, graines dans les scripts.
