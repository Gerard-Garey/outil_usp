# S11 — Revues périodiques de clôture de la phase S : synthèse

Branche `claude/references-et-cloture` (PR brouillon #633), étape 2 du plan (fiche « Branche S11 », § 3 de `docs/feuille-de-route.md` ; décision Q-80-8 (a) du mainteneur, 29/11/2026). Revues en lecture seule, sur la tête `5c96890` ; rapports versés intégralement par la session (Q-54-10).

## Rapports versés

- `regulatory-matrice-cloture-s11.md` : matrice de conformité de `regulatory`, effort `high` (décision de la session, tracée dans la PR, routage § 10), 29/11/2026.
- `actuary-revue-cloture-s11.md` : rapport de fond d'`actuary-approfondi` (modèle de la fiche, sans Fable), 29/11/2026, sur la liste des tests changée par #48.
- `mesures/regulatory/` (`verif.R`, `verifD.R`) et `mesures/actuary/` (`q2a.R`, `q2b.R`, `q2b2.R`, `q2c.R`, `tab.R`) : scripts exécutés hors dépôt pendant les revues, versés pour traçabilité. Aucun chiffre de ces scripts n'entre au `.tex` sans passer par `tests/` (règle de #164). Les scripts gardent leur `setwd()` d'origine, comme ceux de S10.
- `app-review` intégral : **non fait** ; il attend la mesure sous Chromium au poste du mainteneur (P1, point d'arrêt non levable).
- `mesures/p1-chromium/` (`mesure_p1.R`, `mesures_p1.tsv`, `README.md`) : mesure sous Chromium (P1), faite le 29/11/2026 au poste du mainteneur (Edge 158 headless, plotly.js 2.25.2) ; relevés validés par le mainteneur le 29/11. Titre sans recouvrement de la zone de données, annotations sans chevauchement ; à 330 px, une annotation de `g_spread` (B = 999) et le titre à B = 199 débordent de la figure. Suite (revue d'`app-review` ou P1′) : décision du mainteneur.
- `app-review-avis-p1.md` : avis d'`app-review` (`opus`, sur décision du mainteneur du 29/11 : avis avant de trancher) sur la mesure P1, avec ses scripts et captures dans `mesures/app-review/`. **Défaut non confirmé** : le majeur 1 de S10 est infirmé (cas à 499 retenus : aucun recouvrement, marge de 1,2 px) ; les estimations de S10 (66 et 77 px) désignaient la hauteur occupée par les données, mesurée à 89,1 et 104,0 px dans les cas réels. Quatre mineurs, critère « aucun ».
- **Décision du mainteneur (29/11)** : pas de P1′ ; mineurs de l'avis écartés (ADR 0018, ci-dessous) ; revue intégrale d'`app-review` en `opus` lancée (étape 2).
- `app-review-integral-s11.md` : revue intégrale d'`app-review` (`opus`, accord du mainteneur du 29/11), sur la tête `366ff1d`. **Conforme avec réserves** : valeurs affichées concordantes avec le moteur (verdicts et p retenues 54/54, 54/54, 25/25 ; σ_USP), constats du 14/11 soldés, batterie ciblée de l'application 629/629. Un **majeur hors périmètre**, antérieur à S11 (critères G et E1) : calcul Merz-Wüthrich refusé à tort quand la grille du triangle n'a jamais été affichée (`app.R` l. 1451-1464, sortie d'onglet masqué non rendue) ; cinq mineurs, une observation.
- **Décisions du mainteneur (29/11)** : M1 → **issue #636** créée et **rattachée à S11** (au-delà du plafond de cinq issues), correction sur la branche ; m1 à m5 et l'observation écartés (ADR 0018, ci-dessous).
- `app-review-diff-636.md` : deux revues d'`app-review` (`opus`) sur le diff de #636 (étape 2b). Première version de `coder` **non conforme** (majeur E1 : σ_USP mêlé et silencieux après un import terminé onglet masqué) → relance ciblée unique ; reprise (`suspendWhenHidden = FALSE`, lecture NA d'un champ absent) **conforme avec réserves**, mesurée au navigateur sur onze scénarios. Commits `efda31c` (`app:`), `0918c40` (`tests:`).
- **Décisions du mainteneur (29/11)** : reprise commitée telle quelle, mineurs de forme du diff laissés (plafond atteint) ; course préexistante de l'import (clic dans les 0,3 s, σ_USP sur l'ancien triangle, E1, probabilité faible) → **issue #637**, hors S11, créneau d'absorption avec #634.
- `revue-finale-s11.md` : revue finale complète de `git diff main...HEAD` (règle 10) à la tête `f70c183`, PR remise en brouillon le 29/11 : `audit` (`high`), `app-review` (`opus`, `app.R` touché), `/code-review` (session, `high`) ; scripts dans `mesures/revue-finale/`. **Conforme avec réserves** des trois côtés, aucun bloquant ni majeur ; batteries : garde 39/39, reproductibilité 7/7 à écart 0, concordance stricte 0 écart, unitaires 4571/4571 (lot de l'application rejoué : 309/309). Hors périmètre : **H1** (`app-review`), variante de la course de #637 dans la recopie au changement de méthode (E1, probabilité faible).
- **Décisions du mainteneur (29/11)** : H1 versé en commentaire de #637 (pas d'issue nouvelle) ; cinq mineurs écartés (ADR 0018, ci-dessous).

## Verdicts

- **`regulatory`** : aucun écart bloquant ni majeur.
  - σ_USP égal à une transcription indépendante du texte : à 3e-8 près pour les méthodes lognormales (deux jeux, sous les deux textes applicables) ; au bit pour la méthode n° 2 (carré et trapèze).
  - Corrections de S3 (#504) et de S6 (#567, #610) conformes ; S10 (#48, #386) sans effet réglementaire.
  - Écarts mineurs de la revue complète de KR (14/11/2026, lots 1 à 3) : tous soldés, sauf la vigilance V1 (toujours ouverte, sans écart démontré).
- **`actuary-approfondi`** : aucun constat bloquant ni majeur ; aucun constat ne mérite d'issue.
  - Liste des tests cohérente ; hiérarchie exacte > Monte-Carlo > p non simulée respectée (ADR 0001, ADR 0003).
  - (a) Bartels contre les suites à taille égale (référence idéalisée, tests randomisés, constat de simulation) : avantage sous AR(1) ρ = 0,5 ; pas d'avantage robuste sous tendance ; désavantage net sous rupture. Aucune modification.
  - (b) Effet de sélection par le régime : aucune distorsion libérale détectée sur la p exacte de Bartels (deux modèles, R = 20 000) ; effet conservateur détecté pour les suites. Calibrations conditionnelles V3b de Bartels et des enveloppes non mesurées, déjà déclarées au `.tex`.
  - (c) Durbin-Watson en ordre calendaire (Merz-Wüthrich, oracle) : avantage dépendant d'une convention d'ordre arbitraire ; Kruskal-Wallis par diagonale meilleur candidat ; piste après la phase, critère « aucun ».
  - Bartels (1982) : classe A de l'inventaire de #388, statut [P].

## Décisions du mainteneur (29/11/2026, questionnaire de la session)

- **C-1 de `regulatory`** (art. 149, systèmes de péréquation, segments 1 à 3 de l'annexe XIV ; critère E4 possible selon la lecture) : **issue créée**, #634 (`bug`, `needs-triage`), corps rédigé par `regulatory` ; avis d'`actuary` sur les deux lectures, puis décision du mainteneur ; traitée dans le créneau d'absorption entre S11 et JS3 (Q-80-8 (a)), S11 étant au plafond. Le nom « A4 » de ce créneau est déjà pris (PR #249) : à fixer au plan du créneau.
- **Statut de Bartels (1982) dans l'inventaire** : **[P], classe A** (« [P] (notice Crossref, 28/11/2026) ; texte entier non lu ; tentative du 28/11 échouée »). Q-80-6 (a) est amendée sur ce seul point ([NV] → [P]), conformément à la convention de l'inventaire (`docs/references/inventaire-non-relu.md`, l. 29-31). Porté à l'étape 3 (`docwriter`).

## Constats mineurs écartés (ADR 0018)

- `regulatory` C-2 — `.tex` `sec:segments` : barèmes G(1) et G(2) non transcrits (valeurs citées exactes) — 29/11 — aucun critère.
- `regulatory` C-3 — `R/engine.R` l. 5-6 : en-tête annonçant les sections B et C seulement — 29/11 — aucun critère.
- `regulatory` C-4 — `R/engine.R` l. 46 : « version en vigueur » devant la consolidation du 14.11.2024 (qualifiée ensuite) — 29/11 — aucun critère.
- `regulatory` C-5 — `R/engine.R` l. 13682-13683 : « point (2)(d) » au lieu de « D(2)(d) » — 29/11 — aucun critère.
- `regulatory` C-6 — `.tex` l. 2560-2561 : caractère de « seul » rectificatif français de 2019/981 non vérifié — 29/11 — information.
- `regulatory` V1 — `usp_valider_ajustement()` : vigilance sur γ̂ en borne et KKT d'un autre démarrage, atteignabilité non mesurée — 29/11 — aucun critère en l'état. *[23/12/2026, m-39 de la revue 4.0.0 : atteignabilité **mesurée** depuis, `docs/revues/20261223-revue-version-4.0.0/actuary-7-relecture-sources-validation.md`, § 1.2 (V1 atteignable à 1e-6 près de la borne haute de γ, écart relatif de σ̂ de 3,4e-6 au plus) ; V1 reste close sans issue]*
- `regulatory` O-1 — `.tex` l. 6039-6040 : appuis possibles de la positivité des cumuls — 29/11 — aucun critère.
- `actuary` 1 — `tests/calibration_mc_t8.R` : calibration de la ligne Bartels non exécutée (déclarée au `.tex`) — 29/11 — aucun critère ; à inclure à la prochaine relance de la campagne.
- `actuary` 2 — `docs/references/inventaire-non-relu.md` l. 127 : ligne Bartels périmée — 29/11 — aucun critère ; déjà prévu à l'étape 3.
- `actuary` 3 — statut [NV] de Q-80-6 (a) incohérent avec la convention — 29/11 — aucun critère ; tranché ci-dessus ([P]).
- `actuary` 4 — effet de sélection conservateur des suites à π̂ constant (0,0504 contre 0,0571) — 29/11 — aucun critère.
- `actuary` 5 — piste Kruskal-Wallis ou Durbin-Watson par diagonale calendaire (Merz-Wüthrich) — 29/11 — aucun critère (amélioration possible).
- `actuary` 6 — tableau 2, l. 9023 : « z échangeable (π̂_t constant) » lisible comme une implication — 29/11 — aucun critère.
- `app-review` (avis P1) a — `R/display_helpers.R` l. 1163-1166 et 1223-1226 : légende des contours de `g_spread` (276 px) qui dépasse de 9,5 px à 330 px de large, « % » final coupé (texte sur une ligne : décision R1 du 28/11) — 29/11 — aucun critère.
- `app-review` (avis P1) b — `R/display_helpers.R` l. 1427 : `.coupe_mots()` à 66 caractères sous un titre de 14 px ; ligne de 336,8 px qui dépasse d'environ 3 px de chaque côté à B < 500, à 330 px de large (antérieur à S10, #500) — 29/11 — aucun critère.
- `app-review` (avis P1) c — `R/display_helpers.R` l. 1372 : réserve de 0,3 sans contour ; une annotation masque environ 5,5 px d'un point dans le seul cas forgé à moins de 20 tirages retenus avec B ≥ 500, non atteint sur les données de test ; corrigé à 420 px de haut (P1′ non retenu) — 29/11 — aucun critère.
- `app-review` (avis P1) d — `R/display_helpers.R` l. 1367-1370 et 1432 : pas de marge basse quand une bande est tracée ; point le plus bas coupé à moitié à B = 199 (antérieur à S10) — 29/11 — aucun critère.
- `app-review` (avis P1) e — `R/display_helpers.R` l. 1298 : pas relatif de 0,07 du QQ-plot, cadres d'annotations chevauchants de 1 px avec un titre de 7 lignes (cas forgés), déjà écarté en S10 — 29/11 — aucun critère.
- `app-review` (intégrale) m1 — `app.R` l. 816-826 : aide de l'onglet Personnalisation affirmant valides sur z les p exactes et asymptotiques sans la réserve de R15 (le `.tex`, l. 10510-10525, la porte) — 29/11 — aucun critère (tri du mainteneur : E5 non retenu).
- `app-review` (intégrale) m2 — `app.R` l. 2245-2247 : journal d'exécution citant « res$bootstrap$granularite_stat » au lieu de la colonne « granularité MC » — 29/11 — aucun critère.
- `app-review` (intégrale) m3 — `R/display_helpers.R` l. 1858, 1902, 1908 : classes de l'histogramme bootstrap différentes entre l'écran (40) et le rapport PNG (30) — 29/11 — aucun critère.
- `app-review` (intégrale) m4 — `R/display_helpers.R` l. 164-166 : sous-titre du groupe ROB sans les deux lignes du rapport de vraisemblance sur δ — 29/11 — aucun critère.
- `app-review` (intégrale) m5 — `R/display_helpers.R` l. 3507, 3516 : message R brut possible dans le bandeau « Graphique indisponible » du rapport figé (chemin non atteint) — 29/11 — aucun critère.
- `app-review` (intégrale) observation — bloc État : méthode du panneau différente de celle du résultat non signalée (α l'est) — 29/11 — aucun critère.
- `audit` (revue finale) m1 — `.github/scripts/garde_etiquette.sh` l. 73 et 80 : chemin `.github/workflows/` relatif au répertoire courant ; appel hors de la racine → code 2 « comparaison vide » trompeur (échec sûr) — 29/11 — aucun critère.
- `audit` (revue finale) m2 — `tests/unitaires/test_application_partie_2.R`, `option636` : appel `outputOptions` reconnu quelle que soit sa place (tête de fichier, `if (FALSE)`) — 29/11 — aucun critère.
- `audit` (revue finale) m3 — `garde_etiquette.sh` l. 73 : code de git (128) au lieu du code 2 documenté si `git ls-tree` échouait (inatteignable après `rev-parse --verify`) — 29/11 — aucun critère.
- `/code-review` (revue finale) a — `.github/workflows/etiquettes.yml` l. 63 : un échec de la garde arrête la boucle, les étiquettes suivantes de la même fusion ne sont pas posées (voie de repli) — 29/11 — aucun critère.
- `/code-review` et `audit` (revue finale) b — `etiquettes.yml` l. 63 : garde comparée au `HEAD` de l'événement, non à la tête de `main` au push ; exclu par la règle d'ordre de l'ADR 0021 (point 5), échec bruyant sinon — 29/11 — aucun critère.
