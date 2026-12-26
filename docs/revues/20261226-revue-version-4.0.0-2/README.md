# Seconde revue de version 4.0.0 : pièces des agents (ouverture le 26/12/2026)

PR #688, branche `claude/revue-version-4.0.0-2`. Version relue : de `3dae8bb` à `568f802` ; diff relu depuis la fusion de la revue précédente, `c24c922`. Les rapports sont versés tels qu'ils ont été rendus.

## Étape 2 : inventaire des décisions structurantes (26/12/2026)

Trois consultations de lecture seule (Opus, effort `high`). Répartition des sources : `docs/revue-de-version.md`, rubrique 2.

| Fichier | Agent | Lignes | Statut |
|---|---|---|---|
| `brief-commun-etape-2.md` | session | — | — |
| `actuary-1-inventaire.md` | `actuary-approfondi` | A-1 à A-84 | partiel, relancé une fois (lectures à longues lignes coupées) |
| `actuary-1b-inventaire-complement.md` | `actuary-approfondi`, relance ciblée | A-85 à A-91, six lignes précisées | complet |
| `regulatory-1-inventaire.md` | `regulatory` | R-1 à R-101 | complet |
| `coder-1-inventaire.md` | `coder-approfondi` | C-1 à C-80 | complet |
| `inventaire-par-relecteur.md` | session | D-1 à D-196 | — |

**Réunion des listes** : les 272 lignes font 196 décisions, D-1 à D-196 ; 143 lignes vues de plusieurs côtés sont réunies en 67 décisions, les 129 autres restent seules. Aucune ligne n'est écartée. L'énoncé d'une décision réunie est celui de la première ligne citée entre parenthèses.

## #677 : calibration complète

| Fichier | Contenu |
|---|---|
| `actuary-677-specification.md` | spécification d'`actuary-approfondi` (Opus, `high`) |
| `mesures/comparer_brut_677.R` | comparateur au bit près, à réemployer pour le rejeu au gel (md5 `f19fb4a1235aba15013c319afe49bf36`) |
