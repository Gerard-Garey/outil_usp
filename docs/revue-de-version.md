# Revue de version 4.0.0, seconde — claude/revue-version-4.0.0-2 (ouverte le 26/12/2026)

> *Tenu par la session principale (IA).* Fichier temporaire, dont l'état final est versé dans `docs/revues/` avant son retrait (`docs/agents/revue-de-version.md`, étape 9).
>
> **Étape en cours** : 2, inventaire des décisions structurantes. Une session qui reprend refait l'export de l'étape 1, qui est hors du dépôt.

## 1. Périmètre

Version 4.0.0, `Version` 4.1.0 dans `DESCRIPTION` : de `3dae8bb` (inchangé) à `568f802` (tête de `main` à l'ouverture, fusion de la PR #687). Revue **ciblée après un plan de correction**. Modèle de la relecture de fond : *à décider à l'étape 3*.

- **Commande du mainteneur** : 26/12/2026, « Lis le handoff puis continue les travaux », puis réponse « Oui, l'ouvrir » à la question posée par la session. Handoff : `docs/handoff.md`.
- **Diff relu** : `git diff c24c922..568f802` (`c24c922` : fusion de la revue précédente, PR #644) ; 155 commits, 228 fichiers.
- **PR fusionnées depuis la revue précédente (8)** : #679 (B1), #642 (dependabot), #680 (B2), #681 (B3), #682 (B4), #683 (B5), #684 (B6), #687 (handoff).
- **ADR** : ajouté 0024 ; annotés 0001, 0003, 0005, 0006, 0007, 0010, 0011, 0013, 0014, 0015, 0018, 0019, 0021, 0022, 0023.
- **Décisions du mainteneur** : feuille de route, § 4, lignes E-23/12 (B1) et E-24/12 (B2) à E-25/12 (B6, #685, extension). Les lignes E-23/12 (CV-1) à (CV-38) et (plan, …) ont été prises en séance de la revue précédente : c'est leur exécution qui se relit.
- **Issues fermées (29)** : #645 à #672, #685.
- **Volume** : `R/engine.R` +467 / −216 (20 177 lignes en tête) ; `R/display_helpers.R` +10 / −5 ; `app.R` +56 / −17 ; `tests/` 49 fichiers, +8 206 / −1 065 ; `docs/latex/doc_tests_usp.tex` +1 222 / −715 (24 229 lignes en tête) ; `docs/exigences.md` inchangé.
- **Moteur** : `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1`.
- **Revue précédente de la même version** : `docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`, à lire d'abord par les relecteurs, pour ne relever ni un défaut déjà infirmé ni une décision déjà tranchée.
- **Exception à l'étape 7** : l'audit n'ayant pas eu lieu dans la revue précédente, `audit` et `app-review` relisent tout le code, les tests et l'interface. Les questions de la rubrique 5 du fichier précédent sont à reprendre dans leurs briefs.
- **Décompte** du seuil et de l'alerte : à zéro.
- **Issues ouvertes à l'ouverture** : #673 à #678, #686.
- **Clone** : superficiel au démarrage, complété par `git fetch --unshallow`.

**#677, calibration complète** : accord exprès du mainteneur le 26/12/2026 (question posée par la session, réponse « Cloud, 2 segments ») : exécution dans la session cloud, deux segments de 2 h au plus, branche `claude/sauvegarde-677`, après la spécification d'`actuary-approfondi` et un essai de durée. Si l'essai annonce plus de deux segments, retour au mainteneur avant tout lancement.

**Export hors du dépôt**, à refaire par une session qui reprend : pour chaque PR ci-dessus et #644, `gh api repos/Gerard-Garey/outil_usp/pulls/<n>`, `issues/<n>/comments`, `pulls/<n>/comments`, `pulls/<n>/reviews` ; pour chaque issue fermée, `issues/<n>` et `issues/<n>/comments`. Aucune PR ne porte de commentaire de ligne ni de revue GitHub.

## 2. Décisions structurantes

**Répartition des sources de l'inventaire** (Opus, effort `high`) :

| Consultation | Sources confiées |
|---|---|
| `actuary-approfondi` | B4 et B5 : PR #682, #683 ; issues #659 à #668 ; feuille de route (§ 3 et § 4) pour ces branches ; ADR 0001, 0003, 0011, 0014 ; diff de `docs/latex/`, `docs/suivi-documentation/`, `docs/tableaux/`, `CONTEXT.md` ; dossiers `docs/revues/` de B4 et B5 |
| `regulatory` | B1, B2, B3, B6 : PR #679, #642, #680, #681, #684, #687 ; issues #645 à #658, #669 à #672, #685 ; feuille de route (§ 3, § 4, § 7, § 8) pour ces branches ; ADR 0005, 0006, 0007, 0010, 0013, 0015, 0018, 0019, 0021 à 0024 ; diff de `CLAUDE.md`, `.claude`, `docs/agents`, `.github`, `README.md` ; dossiers `docs/revues/` de ces branches |
| `coder-approfondi` | diff de `R/`, `app.R`, `DESCRIPTION`, `tests/` (références comprises) ; commits `moteur:`, `app:`, `tests:` ; échecs attendus |

| N° | Décision | Auteur | Quand | Consignée | Domaine | Relecteur | Verdict |
|---|---|---|---|---|---|---|---|

## 3. Constats de version

| N° | Séance | Relevé par | Nature et gravité | Importance | Objet | Décision du mainteneur (date) | Suite |
|---|---|---|---|---|---|---|---|

## 4. Défauts mineurs

| Relevé par | Emplacement | Défaut | Suite décidée |
|---|---|---|---|

## 5. Audit de version

Tête auditée : *à noter avant l'appel de l'étape 7* ; batteries : — ; défauts comptés pour le seuil : 0 ; corrections retenues, pour l'alerte : 0.
