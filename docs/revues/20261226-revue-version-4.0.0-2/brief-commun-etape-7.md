# Seconde revue de version 4.0.0 — étape 7, audit complet du code : brief commun

*Rédigé par la session principale (IA), le 26/12/2026, pour la session qui lancera l'audit. Audit non lancé à cette date.*

## À compléter par la session avant l'appel

- Noter la **tête auditée** dans `docs/revue-de-version.md`, rubrique 5 (`git rev-parse --short HEAD`), et vérifier que `R/`, `app.R`, `tests/` et `DESCRIPTION` sont identiques à `568f802` (`git diff --quiet 568f802 HEAD -- R app.R tests DESCRIPTION`).
- Sonder les fiches `audit` et `app-review` (`docs/agents/routage.md`, § 2).
- Refaire l'export des PR et des issues (rubrique 1 du fichier de revue) et donner son chemin ; donner à chaque agent un dossier de travail et le chemin de son rapport, hors du dépôt.
- Installer `r-cran-shiny`, `r-cran-plotly`, `r-cran-zip` et `r-cran-openxlsx` dans un conteneur neuf.
- Attendre la fin de tout calcul long : seule la consultation 9 lance les batteries complètes.
- Réglages : `audit` en `effort: "xhigh"`, sur Opus, jamais Fable ; `app-review` avec `model: "opus"`. Appels dans le même message.

## 1. Mission

- Procédure : `docs/agents/revue-de-version.md`, étape 7 et « Ce que rend un relecteur ». Exception du mainteneur du 26/12/2026 : l'audit porte sur **tout le code**, bien qu'un plan de correction soit décidé (ADR 0023, annotation du 26/12/2026). Il n'a encore jamais eu lieu.
- Lire **en entier** le code et les tests de son lot, sans échantillonner, contre la **théorie arrêtée** : `docs/latex/doc_tests_usp.tex`, `docs/exigences.md`, ADR de fond, modifiés par les décisions CV-1 à CV-18 (`docs/revue-de-version.md`, rubrique 3), qui l'emportent.
- Chercher les bugs : cas limites (T = 5, δ̂ aux deux bords et intérieur, volumes constants, ex aequo, `NA`, dégénérescences), p-values hors de [0, 1], contrôles qui ne peuvent pas échouer, code mort, dépendance à la plateforme.
- Donner un verdict à chaque décision attribuée. Un constat sans emplacement ni mesure exécutée n'est pas recevable.
- **Ne pas relever de nouveau** ce qui est déjà décidé : CV-1 à CV-38 de la première revue (`docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`), CV-1 à CV-18 de celle-ci, les 44 défauts mineurs triés (`architect-3-plan-de-correction.md`, § 3), les issues #673 à #678, #686, #689 à #705. Un fait nouveau sur l'un d'eux se dit.
- Questions à reprendre, chacune dans son lot : rubrique 5 du fichier de la première revue ; § 4 des rapports de l'étape 4 de cette revue.

## 2. Interdits et mesures

- Lecture seule du dépôt : aucun fichier écrit, commit, push, issue ou commentaire ; aucune régénération ni patch de `tests/reference/`. Fichiers temporaires hors du dépôt.
- Ne lire ni `AGENTS.md`, ni `.codex/`, ni `docs/feuille-de-route-gpt.md`, ni les livrables GPT.
- R sous `LC_ALL=C.UTF-8`, moteur chargé par `R/charger_moteur.R`. Un processus R à la fois par consultation, cinq minutes au plus par mesure, sauf la consultation 9.
- Rapport selon le plan des rapports de l'étape 4 : couverture et verdicts, constats, défauts mineurs, questions, retour. Préfixe des constats : N1- à N9-, I- pour l'interface.

## 3. Lots

Le plan prévoyait huit consultations d'`audit`. La septième (tous les scripts, environ 52 000 lignes, et une quarantaine de décisions) est coupée en deux, comme la procédure le permet : il y en a donc **neuf**, et une d'`app-review`.

| N° | Code | Tests à lire avec (`tests/unitaires/`, préfixe `test_` omis) | Décisions |
|---|---|---|---|
| 1 | `engine.R`, § 0, 1, 8, 11 ; `charger_moteur.R` : données réglementaires, validation, déclarations, trace, orchestrateur | `chargement_moteur`, `date_reference`, `texte_2026_269`, `perequation`, `trace_metadata`, `sans_sigma_mw`, `anti_bruit`, `defauts_connus` | D-147 à D-149, D-167 à D-169, D-180, D-186, D-187 |
| 2 | `engine.R`, § 2 à 4 : ajustement, statistiques, p-values, bootstrap | `modele_lognormal`, `volumes_constants`, `constante_ponderee`, `statistiques`, `regressions_qr`, `ordonnee_wls`, `lois_exactes`, `ex_aequo`, `mk_spearman`, `dw_limite_rho`, `regimes_p_exactes`, `p_mc_regime` (deux), `plancher_mc`, `origine_non_identifiable`, `outdec`, `chemins_chauds_445` | — |
| 3 | `engine.R`, § 5, 6, 9 : robustesse, batterie de tests, graphiques | `registre_add`, `regle_verdicts`, `inoperance`, `non_applicable`, `nature_p_non_simulee`, `sans_repli_p_non_simulee`, `verdict_sensible_mc`, `bartels`, `p_famille`, `detail_deux_phrases`, `jonction_detail`, `mc_nom`, `textes_inconditionnels`, `lr_delta`, `enveloppe_qq`, `enveloppe_spread`, `incertitude_bootstrap`, `controles_numeriques` | D-2, D-6, D-177, D-178 |
| 4 | `engine.R`, § 7 à 7quater : lecture et écriture des fichiers, empreintes | `controles_entree` (deux), `empreinte_moteur` | — |
| 5 | `engine.R`, § 10 : Merz-Wüthrich | `merz_wuthrich` (deux), `merz_wuthrich_trapeze`, `tables_mw`, `forme_close_m1`, `m5_diagnostic`, `b_effectif_mw`, `retirage_mw`, `generer_valeurs_*` | D-52 |
| 6 | `display_helpers.R`, `app.R` : aucun calcul dans l'affichage | `application` (deux), `affichage_regime_t8`, `rapport_html` | — |
| 7 | Scripts de mesure de `tests/` (calibration, puissance, niveau, couverture, mesures, `outils_mesure_*`) et `tests/outillage/` | `calibration`, `calibration_regime_*`, `niveau_bandes_regime`, `outillage_mesure`, `copies_fk`, `garde_ecrasement` | D-7, D-18 à D-21, D-33, D-34, D-57, D-59, D-62, D-134, D-190 à D-193 |
| 8 | Contrôles et preuves : `juger_batterie_windows.R`, `concordance_doc_moteur.R`, `controle_doc_nd.R`, `comparer_references.R`, `patcher_reference.R`, `generer_references.R`, `regenerer_et_rendre_compte.R`, `calculer_durees_unitaires.R`, `tableau_*.R`, `outils_tests.R`, les deux lanceurs ; `.github/`, `.claude/outils/`, `.claude/hooks/` | `juger_batterie_windows`, `garde_etiquettes`, `concordance_doc_moteur`, `controle_doc_nd`, `comparateur`, `comparer_references`, `patcher_reference`, `regenerer_et_rendre_compte` | D-99, D-115 à D-120, D-122 à D-128, D-158, D-163, D-164, D-183 à D-185, D-188, D-189 |
| 9 | Interfaces entre modules ; batteries complètes ; scénarios adverses de bout en bout ; reproductibilité au bit | `outils_unitaires.R`, et les tests qu'aucun lot ne nomme | — |
| I | `app-review` : toute l'interface, avec mesure au navigateur | `docs/exigences.md`, § 4.4 et § 5 | D-12 à D-14, D-61, D-94, D-154, D-155, D-159, D-166, D-175, D-179, D-181, D-182 |

**`app-review`, contrôles de #674 à mesurer au navigateur** (tri du mainteneur du 26/12/2026) : graphique de surface (R46, version 3) sous plotly 4.10.4, à l'écran et à l'impression ; barre de progression ; légende du cas « degenere ». Captures jointes au rapport. Les contrôles 1 et 5 se font au poste.

Ce qu'aucune consultation n'aura lu doit être dit : la session compare la couverture des dix rapports à la liste des fichiers de `R/`, `app.R`, `tests/`, `.github/`, `.claude/`.
