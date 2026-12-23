# Revue de version 4.0.0 : pièces des relecteurs (ouverture le 23/12/2026)

Pièces de la revue de version 4.0.0 (ADR 0023, `docs/agents/revue-de-version.md`), PR #644, branche `claude/revue-version-4.0.0`. Version relue : de `3dae8bb` (fusion de JS2) à `3772147` (tête de `main` à l'ouverture).

Les rapports des agents sont versés tels qu'ils ont été rendus, sans retouche. Le fichier de travail de la revue, `docs/revue-de-version.md`, est temporaire : il est retiré avant la sortie du brouillon. Ce dossier reste.

## Étape 2 : inventaire des décisions structurantes (23/12/2026)

Cinq consultations de lecture seule, lancées dans le même message (Opus, effort `high`). Les consultations d'expert sont découpées par thème, le volume à lire hors code dépassant 1,3 Mo. L'inventaire recense, il ne juge pas.

| Fichier | Agent | Sources lues | Lignes |
|---|---|---|---|
| `actuary-1-inventaire-branches.md` | `actuary-approfondi` | branches A3, S8, S9 et S10 : PR, issues, feuille de route, ADR 0005 et 0014, dossiers de `docs/revues/` | A-1 à A-107 |
| `actuary-2-inventaire-documentation.md` | `actuary-approfondi` | diff de la documentation de fond, du suivi documentaire, des conventions et du README | T-1 à T-65 |
| `regulatory-1-inventaire-fond.md` | `regulatory` | fond réglementaire, S11, A5, JS3, correctif #641 : PR, issues, feuille de route, ADR 0022, dossiers de `docs/revues/` | R-1 à R-86 |
| `regulatory-2-inventaire-organisation.md` | `regulatory` | règles du projet (`CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`), ADR 0021 et 0023, jalon 3.1.1, étiquettes | O-1 à O-83 |
| `coder-1-inventaire-code.md` | `coder-approfondi` | diff de `R/`, `app.R`, `DESCRIPTION` et `tests/`, messages des commits `moteur:`, `app:` et `tests:` | C-1 à C-96 |

Chaque rapport ouvre sur la liste de ce qui a été lu, en entier, en partie ou pas du tout.

**Réunion des listes.** Les 437 lignes font 286 décisions, numérotées D-1 à D-286 dans la rubrique 2 de `docs/revue-de-version.md` : 250 lignes vues de plusieurs côtés sont réunies en 99 décisions, les 187 autres restent seules. Chaque décision cite entre parenthèses les lignes d'inventaire dont elle vient, ce qui permet de retrouver ici ce qu'elle engage. Aucune ligne n'est écartée.

**Ce que les inventaires ne disent pas.** Aucun agent n'a jugé une décision. Les relecteurs de l'étape 4 (fond) et de l'étape 7 (code, interface) rendent un verdict par décision.

## Étapes suivantes

Les rapports de la relecture de fond (étape 4) et de l'audit de version (étape 7) sont versés ici à mesure, avec leur synthèse.
