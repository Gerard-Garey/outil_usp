# S10 — Test de Bartels et enveloppes conditionnelles : synthèse des décisions et des avis

Branche `claude/bartels-et-enveloppes` (PR brouillon #632), ouverte le 28/11/2026 sur `main` `2d146e6`, avancée sans commit de fusion sur `5de8379` (PR #631). Plan : fiche « Branche S10 », § 3 de `docs/feuille-de-route.md` ; décisions du 79e point (Q-79-1 à Q-79-9) : § 5.

## Étape 0 — Ouverture (28/11)

- 79e point d'étape par `architect-approfondi` (hors branche), consigné par `architect` : `5cb5f35`, `4d6dcda`.
- Préalable de Q-79-5 : correctif rapide `claude:` (fiche `audit`, rubrique « contrôles qui ne peuvent pas échouer » ; critère du plan d'`architect`), PR #631 fusionnée en `5de8379`.

## Étape 1 — Commentaires du moteur (28/11)

- `coder-approfondi` (`high`) : commentaires seuls de `dw_puissance_ar1()` (mesure versionnée de #421, limite exacte ρ → −1, valeurs de #170 historiques) et renvoi de `usp_permutation_pente()` vers `test_controles_entree_partie_2.R` (#561). Commit `3eeea8e`.
- Contrôles : parse sans source identique à HEAD ; reproductibilité 7 cas, écart 0 ; concordance `--strict` 0 écart ; 4 425 assertions unitaires vertes.
- `audit` léger : **conforme**. Un mineur facultatif (renvoi à l'argument de convergence presque sûre) ; deux questions à `actuary` (statut « exact » de la limite ; lecture en (5 ; 0,05)) : **conformes**, avec deux reformulations facultatives non appliquées (« argument élémentaire de convergence dominée, sans référence » ; non-monotonie en (5 ; 0,05)).
- Surface documentaire pour `docwriter` (étape 8) : `doc_tests_usp.tex` l. 5112 et 5170 renvoient encore à `test_controles_entree.R` (vérifications passées dans la partie 2, #561).

## Étape 2 — Spécification (28/11)

- `actuary-approfondi` (modèle de la fiche) : `actuary-specification-etape-2.md`. #48 spécifié (complément, z seule, bilatéral, p exacte à π̂ constant et T ≤ 9 sans ex æquo, p Monte-Carlo sinon, p_min = 4/T!) ; #386 à retenir ; questions Q-S10-1 à Q-S10-6 pour PM-1. Statut `partiel` : Bartels (1982) non lu sur pièce (hôte bloqué), puissance dans le moteur non mesurée.
- `actuary-approfondi` en **Fable** (Q-79-3, accord exprès du mainteneur ; 1re consultation Fable de S10) : `actuary-fable-q79-3.md`. Recommandation (a) : pas de Bartels sur les résidus de Mack (loi exacte non transposable, redondance avec Durbin-Watson mesurée par oracle). Statut `partiel` (même source non lue).
- Scripts et sorties des mesures (hors dépôt pendant les consultations, versés pour traçabilité ; aucun chiffre n'entre au `.tex` sans passer par `tests/`, règle de #164) : `mesures/etape-2/`, `mesures/q79-3/` (graines 79300001 à 79854000 ; `mesure_q79_3.rds` de l'essai réduit non versé).
- Compteur Fable de S10 : 1 consultation faite sur 3 (2 accordées).

## Point d'arrêt PM-1

À trancher par le mainteneur : Q-S10-1 à Q-S10-6 et le périmètre Merz-Wüthrich (Q-79-3).

**Décisions du mainteneur à PM-1 (28/11, questionnaire de la session)** — toutes selon la recommandation :
- Q-S10-1 (a) et Q-79-3 (a) : Bartels en **complément** de la ligne des suites, **lognormale seule** ; Merz-Wüthrich inchangé ; ADR 0001 inchangé (PM-4 non ouvert).
- Q-S10-2 (a), Q-S10-3 (a), Q-S10-4 (a), et choix de spécification des § 1.4 et 1.6 : spécification adoptée telle quelle (z seule ; bilatéral, doublement ; loi exacte énumérée pour T ≤ `T_MAX_ENUM_PERMUTATION` = 9 ; aucune p non simulée ; ex æquo selon #112, p Monte-Carlo seule).
- Q-S10-5 (a) : reprise du protocole de #379 (volet B) sur le moteur modifié, avec référence idéalisée, insérée entre les étapes 5 et 8 ; pré-vol, et accord exprès au-delà de 2 h d'horloge (M42 (b)).
- Q-S10-6 (a) : #386 **retenue** aux conditions du § 2 de l'avis ; consultation Fable de forme (Q-79-4) à l'étape 3a, puis annotation de l'ADR 0014 (3b).

## Étape 3a — Forme de #386 (28/11)

- `architect-approfondi` en **Fable** (Q-79-4 (b), accord exprès ; 2e consultation Fable de S10, compteur 2 sur 3) : `architect-fable-forme-386.md`. Forme : `bootstrap$z_boot_regime` (dernier élément, aligné ligne à ligne sur `stats_boot` sous V3b, `NULL` sous V1) ; `plots_data$enveloppes_regime` par `engine_enveloppes_regime()`, qui réemploie les deux fonctions d'enveloppe sans constante nouvelle ; prototype mesuré (17 champs existants `identical()`). Textes de l'étape 3b prêts (§ 4). Étape 6 en deux livraisons (6a `moteur:`, 6b `app:`). Questions Q-S10-7 et Q-S10-8 au mainteneur. Scripts du prototype : `mesures/etape-3a/` (la copie du moteur prototypée n'est pas versée).
- **Note de la session sur l'avis d'`actuary` (§ 2)** : en x = 300, « borne basse 0,291 contre 0,131 » sont les bornes des bandes **simultanées** ; les bornes ponctuelles valent 0,591 (conditionnelle) contre 0,307 (relevé de la consultation 3a). La conclusion qualitative tient.
- **Écart à l'ordre du plan** : l'étape 4 (#48) a été lancée pendant la consultation 3a, la forme de #386 n'imposant rien à #48 (confirmé par 3a, § 1.5). Signalement transmis au coder de l'étape 4 : `oracle()` de `tests/unitaires/outils_p_mc_regime.R` lit les colonnes du TSV de #229 par les noms du catalogue (risque 11).

## Étape 4 — #48, test de Bartels (28/11)

- `coder-approfondi` (`high`), implémentation puis **une reprise** (avis d'`actuary` sur trois questions : p_min à π̂ variable conforme ; mention M21b `MENTION_BARTELS_HORS_ENUMERATION` à T > 9 ajoutée ; exemption A5 resserrée à la seule locution « rangs des residus standardises » ; constats C1 à C3 de l'audit léger).
- `audit` léger : **conforme avec réserves** (implémentation), puis **conforme avec réserves** (reprise). Deux mineurs résiduels, à corriger avant la revue finale (plafond du § 5.2 : reprise unique consommée) : (i) commentaires d'en-tête périmés de `tests/calibration_mc_t8.R` (l. 43, 48, 124, 126, 162, 192) et `tests/p_conditionnelle_regime_t8.R` (l. 80-86, 214, 943, 3085) ; (ii) conjoint d'`egal_oracle()` (`tests/unitaires/outils_p_mc_regime.R` l. 84-89) encore tautologique, et garde de chargement des l. 53-57 sans cas négatif.
- Commits : `8013faf` (`claude:`), `1c07f68` (`moteur:`), `a5f94f9` (`docs:` M32), `6c780f8` (`tests:` M32). Concordance `--strict` : 0 écart.
- Résultats (tableau `tableau-avant-apres-etape-4.md`) : σ_USP et verdicts existants identiques ; `reserve2` et `reserve2_trapeze` identiques ; ligne nouvelle OK sur les cinq cas lognormaux ; p de famille E. 0,316 → 0,350 et 0,423 → 0,460 ; p globale LC 0,131 → 0,136 et 0,650 → 0,653. Références à régénérer par la CI (étape 5, sur ordre du mainteneur) ; PM-2 : visa des verdicts ajoutés.
- Questions ouvertes pour `actuary` (protocole, hors étape 4) : `tests/p_conditionnelle_regime_t8.R` ne tourne plus sur J1 et J2 (TSV de #221 sans colonne Bartels) ; Bartels absente de `LOI_STAT` des scripts de calibration (comparaison à α nominal au lieu d'une taille lissée) ; à trancher avant toute relance, en particulier avant la mesure de Q-S10-5 (a).

## Étape 5 — Régénération de #48 (28/11)

- **PM-2** : visa du mainteneur sur les verdicts ajoutés et ordre de régénérer (questionnaire de la session, 28/11).
- `actuary-approfondi` : p de famille E. et p globale LC **validées** (`actuary-etape-5-validation-protocole.md`, § 1) ; trois questions de protocole tranchées (§ 2 : `p_conditionnelle_regime_t8.R` hors mesure avec arrêt daté ; Bartels dans `LOI_STAT` de `calibration_mc_t8.R` seulement ; mode `--familles` de `puissance_t8.R` complété).
- CI (`references.yml`, mode `regeneration`, branche éphémère `claude/regeneration-48`) : trois exécutions. 46161629903 annulée (`test_application.R` et `test_concordance_doc_moteur.R` figeaient 53 lignes et 38 fiches : défauts de l'étape 4, shiny absent de la session, corrigés en `4826b49`) ; 46164316422 refusée (`test_p_famille.R` figeait les numérateurs de E. et LC, corrigé en `927aadd`) ; **46170486823 retenue**. Commit `4d7e0b2` (cinq `.rds`, tableaux `docs/tableaux/20261128-issue48-*.md`, trois correctifs de tests ; écart à M30 : code déjà sur la branche, comme pour #612).
- Écart de forme : le commit `4826b49` a été fait avec `git -c user.name=…` (auteur correct, `Claude <noreply@anthropic.com>`), ce que `CLAUDE.md` exclut ; non réécrit (Q-43-13).
- *Note du 23/12/2026 (m-65 de la revue 4.0.0, #672) : `4826b49` et `927aadd` ne vivaient que sur la branche éphémère `claude/regeneration-48`, supprimée depuis ; ils ne sont plus accessibles. Leur contenu est repris dans `4d7e0b2`, qui est dans `main`.*
- Retouche des mineurs de l'étape 4 et protocole (`coder-approfondi` high → audit léger « conforme avec réserves », M1 à M6 → une relance) : commit `bdac903`. `grille_regime_t8.R` et `--prevol` sur J3 aussi non exécutables depuis #48 : **déclarés seulement** (décision du mainteneur, 28/11).

## Mesure de Q-S10-5 (a)

- Accord du mainteneur jusqu'à **3 h** d'horloge (28/11). Préparation du mode `--familles` (`coder-approfondi` high → audit léger, m1 à m3 → relance, avec les amendements (a) à (e) d'`actuary` → audit léger de la relance, deux mineurs écartés) : commit `89177c7`. Avis d'`actuary` sur le protocole : `actuary-protocole-mesure-q-s10-5.md` (valide pour lancer).
- Pré-vol sur machine libre : 1,75 h. Campagne lancée à 18 h 27 UTC dans un worktree figé sur `89177c7` (`--arret-apres 110`, dossier de travail dans le scratchpad de la session) ; durée réelle allongée par la charge des agents (~2,3 min par tranche ; J1 fini à 19 h 37). Sortie attendue : `docs/tableaux/<date>-issue48-familles-ln.md` et `-brut.tsv`, puis lecture par `actuary`.
- **Lecture par `actuary-approfondi`** (`actuary-lecture-mesure-q-s10-5.md`, 28/11) : campagne valide (C1, C2, pf0ok recomptés ; `pf0` de E. et LC identique à #379 réplication par réplication). Bartels distingué du niveau dans les six cellules, puissance faible (0,19 à 0,33 à α = 0,10) ; moins puissant que DW dans deux cellules (J1, AR(1) et rupture), que les suites sous rupture ; avantage sur les suites sous AR(1) et tendance confondu avec l'écart de taille. E. : aucun gain établi ; LC : écart de puissance majoré par 0,043 par cellule. **Verdict de pertinence : pertinent en complément.** Douze formulations admissibles et onze à éviter pour l'étape 8 ; phrase de #379 (l. 19656-19663) à mettre à jour (E5 sinon).

## Étape 6a — #386, moteur (28/11)

- `coder-approfondi` (high), préparé en worktree → audit léger « conforme avec réserves » (trois mineurs, réserve R1 sur des tests fusionnés non exécutés) → une relance (273/273 sur les fichiers en cause). Commit `684759b`. Moteur de `2fbedf1` contre celui-ci, sept cas : tout `identical()` hors `bootstrap$z_boot_regime` et `plots_data$enveloppes_regime`. Références à régénérer à l'étape 7 (motifs `^bootstrap\$z_boot_regime` et `^plots_data\$enveloppes_regime`, cinq cas lognormaux).

## Étape 6b — #386, affichage (28/11)

- `coder-approfondi` (high) → `app-review` (opus) : un majeur (sous-titre plotly de 7 lignes à 330 px, annotations empilées au pas relatif) → une relance → `app-review` : R1 majeur (≈ 60 px de données à B = 999) et R2 (« conditionnel » disparu) → **reprise accordée par le mainteneur** (légende des contours sur une ligne, libellé de conditionnement en sous-titre) → `app-review` : conforme avec réserves, R1 levé. Commit `c9cfcc7`.
- **Q-S10-7 (a) amendée par le mainteneur (28/11)** pour la seule position des annotations plotly de `plot_spread()`, désormais à pas fixe de 16 px, sous V1 compris.
- Coût accepté : ≈ 66 px de données à B = 999 (≈ 77 px à B = 199) en plotly à 330 px, contre ≈ 120 px sur `main` (estimations, à mesurer sous Chromium avant la sortie du brouillon). Branche plotly non exécutée en session (plotly absent) : la CI doit la confirmer.

## Constats mineurs écartés (ADR 0018), étapes 5 à 6b

- Audit de la relance de `puissance_t8.R` : b en double masquant une différence dans `controle_pid_communs()` (sans effet : `lire_tranche_fam()` impose des b uniques) ; lignes trop longues l. 476 et 2271.
- `app-review` 6b : M1 (réserve à mesurer en plotly), M4 (« tirages » contre « réplications »), M5 (aplats non qualifiés d'inconditionnels), M7 (coupure du libellé en base R) ; N1 (largeur de la légende d'une ligne en plotly, à mesurer), N2 (sous-titre à 5 lignes si k ≥ 10 ou B_eff ≥ 1 000), N3 (interligne vide en base R), R4 (deux règles d'empilement entre QQ-plot et dispersion-niveau).
- Lecture de la mesure (`actuary`, § 4) : libellé « (loi de référence des p Monte-Carlo) » affiché entre 20 et 49 tirages retenus alors que les p Monte-Carlo manquent (`MOTIF_MC_REGIME_RARE`) ; la table porte le motif, aide graphique sans p ni verdict (critère « aucun »).

## Étape 7 — Régénération de #386 (28/11)

- Visas : **tous accordés par le mainteneur pour la session du 28/11 au soir**, à vérifier et réaccorder a posteriori à la session suivante (consigne du mainteneur).
- Essai à blanc local conforme (feuilles ajoutées seulement, écart 0). CI `references.yml`, mode `regeneration`, branche éphémère `claude/regeneration-386` sans commit propre (tête `f357e01`) : exécution **46187630571** retenue, seule exécution. Feuilles ajoutées seulement (5 par cas ; 8 094 sur `premium_interieur`), aucune modifiée : pas de PM-3. Commit `a99d9ba` (cinq `.rds`, tableaux `docs/tableaux/20261128-issue386-*.md`). Branche éphémère supprimée en local ; suppression distante refusée par le proxy, à faire par le mainteneur.

## Étape 8 — `docwriter` (28/11)

- `docwriter` (`high`) : `5d806f7` (#48) et `90c9626` (#386, `\versiondoc` 5.0). Concordance `--strict` 0 écart ; compilation sans erreur ni Overfull (483 → 485 pages).

## Étape 9 — Visa d'`actuary-approfondi` (28/11)

- `actuary-visa-tex-etape-9.md` : **validé avec corrections mineures**. Constats 1 à 4 à corriger, 5 et 6 recommandés, 7 à 11 facultatifs. Borne 0,043 (phrase 10) acceptable dans le `.tex` telle quelle.

## Étape 10 — Revue finale (28/11)

- `audit` (`high`) : **conforme avec réserves**, trois mineurs ; 4 533/4 533 unitaires, reproductibilité 7/7, concordance 0 écart.
- `app-review` (`opus`) : **non conforme sur un point**, majeur : en plotly à 330 px, quand B ≥ 500 et que moins de 500 tirages sont retenus au régime intérieur (plafond 25 (B + 1) atteint), le sous-titre de `plot_spread()` passe à 6 lignes et la légende des contours recouvre ≈ 15 px de données (estimation, plotly absent). **Accepté au titre du visa de session**, comme R1, à reconfirmer par le mainteneur ; commentaires de `test_enveloppe_spread.R` corrigés (cas atteignable). Mesure sous Chromium **non faite** (plotly et shiny non installables en session) : reportée au poste du mainteneur, avant la fusion, en couvrant aussi ce cas et le chevauchement des annotations du QQ-plot à 420 px.
- `/code-review` (`high`) : un défaut important (champ `loi` de Bartels « EXACTE … enumeration des T! ordres » à T > 9 ou avec ex aequo, alors que `p_exacte` est NA), aussi relevé par `audit` (mineur 1) : **corrigé**, références patchées (non numérique). Quatre nits écartés (ci-dessous).
- Test figé de `test_enveloppe_qq.R` (critère 7, taux à 1e-12, fragile sous Windows ; `audit` mineur 2) : tolérance d'un comptage.
- Corrections : `coder-approfondi` → audit léger **conforme** (deux mineurs de commentaire, reportés par la session) ; commits `0881e33` (`moteur:`, champ `loi`, références patchées par `tests/patcher_reference.R`, une feuille par cas lognormal) et `2b40d33` (`tests:`). `.tex` : corrections 1 à 6, 9 et 11 du visa (`docwriter`, `eb27340`), visées « validé » par `actuary` (`actuary-visa-tex-correction-etape-9.md`). Écart d'ordre : ce commit `docs:` précède les deux commits de code de la revue finale, qui n'ont aucune surface documentaire.
- `fiche:spread-location` : 3 pages, verdict « à vérifier » du contrôle de plafond (source 9 416 caractères, sous 10 500), antérieur aux corrections : à trancher (condenser ou exception).

## Constats mineurs écartés (ADR 0018), étapes 7 à 10

- `audit` mineur 3 : `CONTEXT.md`, entrée « Test inopérant », ne cite pas `bartels_p_min()` (9,92e-5) ; glossaire, critère « aucun ».
- `/code-review` : annotations des aplats du QQ-plot plotly à pas relatif 0,07 (même famille que M1, N1, R4) ; pas de marge haute réservée à la légende des contours en base R dans `plot_qqnorm()` ; pas de voie « non applicable » pour Bartels quand tous les z sont ex aequo (D = 0) ; `grille_regime_t8.R` et `p_conditionnelle_regime_t8.R` (J1, J2) non exécutables depuis #48, déjà déclarés par décision du mainteneur.
- `actuary` (étape 9) : constats facultatifs 7 à 11 non appliqués s'ils ne le sont pas par `docwriter` ; hors périmètre (b) `CONTEXT.md` « V3h » contre `"V3b"`, critère « aucun ».
- `app-review` constat 2 : précisions chiffrées de M1, N1, R4, sans aggravation.

## Bartels (1982)

- Session « Accès complet » lancée sur ordre du mainteneur : article **non obtenu, définitif** (défis anti-robot Taylor & Francis et JSTOR ; Unpaywall : aucune copie libre ; le mainteneur n'a pas d'accès). Seules les métadonnées Crossref sont vérifiées : Robert Bartels, « The Rank Version of von Neumann's Ratio Test for Randomness », JASA, vol. 77, n° 377, p. 40-46, mars 1982, DOI 10.1080/01621459.1982.10477764. `docwriter` cite l'article comme non relu sur pièce.

## Étape 11 — Décisions du mainteneur et fin de branche (29/11)

- CI de la tête `1b9cf27` : verte sur tous les contrôles (tests unitaires en trois lots, reproductibilité et concordance, compilation LaTeX, témoin openxlsx, fiches d'agents, mots-clés de fermeture, CodeQL).
- **Visas de la session du 28/11 au soir reconfirmés par le mainteneur**, en bloc : étape 7, patch de références de `0881e33`, tris ADR 0018 des étapes 5 à 10, acceptation du majeur 1 d'`app-review` (revue finale) et de R1 (6b), écart comme mineur du libellé « (loi de référence des p Monte-Carlo) » entre 20 et 49 tirages retenus, phrase 10 (borne 0,043) laissée dans le `.tex`.
- **Mesure sous Chromium** : condition « avant la sortie du brouillon » (étape 6b) levée par le mainteneur ; la mesure reste à faire à son poste **avant la fusion** (g_spread à 330 px, B = 999 et 199, cas du majeur 1, annotations du QQ-plot à 420 px).
- **`fiche:spread-location`** : laissée en l'état sur décision du mainteneur. Le verdict « à vérifier » (3 pages, 346-348) vient de la mise en page : la source, 9 416 caractères, tient dans le budget de 2 pages (10 500). Ce verdict n'est pas bloquant et 20 autres fiches l'ont aussi. Ni exception ni condensation.
- PDF de fin de branche (M37), puis sortie du brouillon.
