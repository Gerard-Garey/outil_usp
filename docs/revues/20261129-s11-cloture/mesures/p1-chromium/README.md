# P1 de S11 — mesure sous Chromium de `g_spread` et de `g_qq`

Préalable P1 de la branche S11 (fiche « Branche S11 », § 3 de `docs/feuille-de-route.md` ; Q-80-1 (c)). Mesure faite le 29/11/2026 au poste du mainteneur (Windows 11) par la session ; **relevés validés par le mainteneur le 29/11/2026**.

## Procédé

- Script : `mesure_p1.R` (ce dossier), lancé depuis la racine du dépôt à `1e7752c` (`R/`, `app.R` identiques à `main` `b8e79d4`).
- R 4.3.3, plotly 4.12.0 (plotly.js 2.25.2), htmlwidgets 1.6.2 ; Microsoft Edge 158.0.4370.45 (Chromium), `--headless=new --dump-dom --virtual-time-budget=8000`.
- Figures produites par les fonctions de l'application (`plot_spread()`, `plot_qqnorm()` de `R/display_helpers.R`), à partir de `run_engine()` sur `tests/donnees/donnees_ln_interieur.csv` (cas `premium_interieur`, graine par défaut, `date_reference` 2026-12-31), B = 999 et B = 199 ; régime intérieur sous V3b, 999 et 199 tirages retenus.
- Cas du majeur 1 d'`app-review` (S10) : B = 999 avec 499 et 19 tirages retenus. Ils ne sont pas atteignables dans l'application à partir de ces données ; l'objet est forgé comme dans `tests/unitaires/test_enveloppe_spread.R` (`engine_enveloppes_regime()` sur les n premières lignes finies de `z_boot`).
- Tailles : `g_spread` 330 px de haut, 330 et 570 px de large (demi-largeur de la zone principale à 960 et 1 600 px de fenêtre) ; `g_qq` 420 px de haut, 690 et 1 170 px de large.
- Relevés pris dans le DOM rendu (`_fullLayout._size`, `getBoundingClientRect()` du titre et des annotations), écrits dans `mesures_p1.tsv` (JSON par cas). La position des points de données n'est pas mesurée.

## Résultats (px, mesurés)

La « légende » des contours est faite d'annotations empilées à pas fixe : plotly n'y dessine aucune légende (`legende` nulle dans le relevé).

| Cas | Lignes du titre | Zone de données (haut ; hauteur) | Bas des annotations | Hauteur sous les annotations |
|---|---|---|---|---|
| `g_spread`, B = 999 | 5 | 134 ; 156 | 183,5 | 106,5 |
| `g_spread`, B = 199 | 5 | 134 ; 156 | 167,5 | 122,5 |
| `g_spread`, B = 999, 499 retenus | 7 | 174 ; 116 | 222,5 | 67,5 |
| `g_spread`, B = 999, 19 retenus | 7 | 174 ; 116 | 206,5 | 83,5 |
| `g_qq`, B = 999 | 5 | 134 ; 246 | 185,5 | — |
| `g_qq`, B = 199 | 6 | 154 ; 226 | 187,5 | — |

Les chiffres sont identiques aux deux largeurs pour la hauteur ; seules les positions horizontales changent.

## Constats

1. Le titre ne recouvre la zone de données dans aucun cas.
2. Aucun chevauchement entre annotations, QQ-plot à 420 px compris.
3. Les annotations sont posées dans la zone de données ; un recouvrement de points n'est pas mesuré ici (pages à regarder).
4. À 330 px de large, la troisième annotation de `g_spread` à B = 999 (276 px) se termine à 339,5 px, au-delà de la figure ; le titre à B = 199 (336,8 px) déborde d'environ 3 px de chaque côté.
5. Les estimations de S10 (environ 66 et 77 px de « zone de données ») ne correspondent à aucune grandeur relevée ici ; si elles désignaient la hauteur sous les annotations, la mesure donne 106,5 et 122,5 px.

*Correction du constat 5 (29/11/2026, avis d'`app-review`, `../../app-review-avis-p1.md`) : les estimations de S10 désignent la hauteur occupée par les données, soit la zone de tracé divisée par (1 + réserve de légende) de `.spread_ylim()` ; mesurée : 89,1 px à B = 999, 104,0 px à B = 199, 66,3 px dans le cas à 499 retenus. L'hypothèse « hauteur sous les annotations » était fausse.*

La conclusion (défaut confirmé ou non, et donc P1′) relève du mainteneur et d'`app-review`.
