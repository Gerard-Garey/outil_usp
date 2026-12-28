# C2, preuves et étiquette : pièces (28/12/2026, PR #738)

| Pièce | Contenu |
|---|---|
| `audit-1-revue-finale.md` | revue finale complète de `09e2e6ba` : conforme avec réserves, huit mineurs, tous corrigés |
| `audit-2-relecture-corrections.md` | relecture de `09e2e6ba..475fe52b` : constats soldés ; un mineur nouveau (n-1, une date), corrigé ; report de m-5 à #678 à faire |

`/code-review` (`medium`, `09e2e6ba`) : deux constats sur le contrôle des fichiers sensibles de la CI, corrigés (`f930496a`). L'un est le m-1 d'`audit` ; l'autre y ajoute `.Renviron` et `.httr-oauth`.

La phrase de « CONVENTION (B) » de `R/engine.R`, retouchée par la session après la relecture de `regulatory`, est jugée exacte par `audit`, mesures à l'appui (premier rapport, § 2 (b)).

## Décisions du mainteneur (28/12/2026, questions de la session)

- **ADR 0025, points 8 à 11** (ordre de fin de branche, batteries non relancées, branches sans handoff, périodes GPT) : confirmés.
- **ADR 0006, annotation du 27/12/2026, point 5** (relevés de JS3 et de 3.1.1 non rejugés) : confirmé.
