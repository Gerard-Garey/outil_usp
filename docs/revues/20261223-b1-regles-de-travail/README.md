# B1, règles de travail : pièces de la branche `claude/regles-de-travail` (PR #679)

*Rédigé par la session principale (IA), 23/12/2026.* Aucun fichier de `R/`, d'`app.R`, de `tests/` ni de `docs/latex/` touché ; aucun résultat changé.

- `architect-annotations-adr.md` : retour d'`architect-approfondi` (annotations d'ADR et `CONTEXT.md`), versé tel quel.
- `audit-revue-finale.md` : revue finale complète d'`audit` (`high`) sur `da9f1b4`, versée telle quelle : **conforme avec réserves**, aucun bloquant.
- `audit-corrections.md` : audit léger des corrections postérieures (`da9f1b4..fc767e9`), versé tel quel : **conforme avec réserves**, quatre mineurs (N1 à N4), tous corrigés par le commit `claude:` de la skill et le commit qui verse ce rapport.
- `/code-review` (`medium`, même SHA) : quatre constats, tous corrigés :
  1. fiche `docwriter` sans les deux exceptions de la règle 9 : `6659b0a` ;
  2. skill, contrôle du code visé fait après le push : `a7e0b12` (contrôle sur l'index, avant tout commit) ;
  3. skill, batteries impossibles à rendre vertes avec un patch non numérique : `a7e0b12` ;
  4. fiches `audit`, `actuary` et `app-review` sans la revue ciblée : `f9273e7`.

**Suites des constats de l'audit** : C1 à C3 corrigés par les commits ci-dessus ; M1 à M6 par le commit qui verse ce dossier et le commit `claude:` qui l'accompagne ; M7 (le rang (b) du visa demande en plus de consigner chaque condition et sa vérification, ajout de la session à la décision CV-30) signalé dans la PR, **ajout gardé par le mainteneur le 23/12/2026** ; R1 (sonde) et R3 (cases de #672) tracés dans la PR ; R2 (lieu d'attente du code sans régénération) **confirmé par le mainteneur le 23/12/2026**.

**Constats mineurs écartés (ADR 0018)** : aucun.
