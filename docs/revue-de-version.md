# Revue de version 4.0.0, troisième — claude/revue-version-4.0.0-3 (ouverte le 31/12/2026)

> *Tenu par la session principale (IA).* Fichier temporaire, dont l'état final est versé dans `docs/revues/` avant son retrait (`docs/agents/revue-de-version.md`, étape 9).
>
> **Étape en cours** : 2, inventaire des décisions structurantes. Une session qui reprend refait l'export de l'étape 1, qui est hors du dépôt.

## 1. Périmètre

Version 4.0.0, `Version` 4.1.0 dans `DESCRIPTION` : de `3dae8bb` (inchangé) à `f6c08ce5` (tête de `main` à l'ouverture, fusion de la PR #747). Revue **ciblée après un plan de correction**. Modèle de la relecture de fond : à demander au mainteneur à l'étape 3.

- **Commande du mainteneur** : 31/12/2026, « Lis le handoff puis continue les travaux », puis réponse « Oui, ouvrir » à la question posée par la session. Handoff : `docs/handoff.md`.
- **Diff relu** : `git diff 4c5423d2..f6c08ce5` (`4c5423d2` : fusion de la revue précédente, PR #688) ; 211 commits, 444 fichiers, dont 305 sous `docs/revues/`.
- **PR fusionnées depuis la revue précédente (10)** : #737 (C1), #738 (C2), #739 (C2-1), #740 (C2-2), #742 (correctif rapide, #741), #743 (C2-3), #744 (C2-4), #745 (C2-5), #746 (C2-6), #747 (C3).
- **ADR** : ajoutés 0025 et le gabarit 0000 ; annotés 0001, 0003, 0005, 0006, 0007, 0009, 0010, 0011, 0013, 0020, 0021, 0023, 0024.
- **Décisions du mainteneur** : feuille de route, § 4, lignes E-27/12 (plan étendu) à E-31/12 (R1). Les constats CV-1 à CV-55 et le plan ont été tranchés à la revue précédente : c'est leur exécution qui se relit.
- **Issues fermées (48)** : #686, #689 à #702, #704 à #734, #736, #741. #703 l'a été par la PR #688, avant l'intervalle.
- **Volume** : `R/engine.R` et `R/display_helpers.R` +1 451 / −270 ; `app.R` +347 / −422 ; `tests/` 85 fichiers, +10 955 / −875, dont sept références ; `docs/latex/doc_tests_usp.tex` +766 / −318 ; `docs/exigences.md` +1.
- **Moteur** : `R/engine.R` au md5 `628769146d46e15757a2a46365c1a0d4` (21 012 lignes).
- **Revue précédente de la même version** : `docs/revues/20261226-revue-version-4.0.0-2/etat-final-revue-de-version.md`, à lire d'abord par les relecteurs, pour ne relever ni un défaut déjà infirmé ni une décision déjà tranchée.
- **Décompte** du seuil et de l'alerte : à zéro.
- **Issues ouvertes à l'ouverture** : #673 à #678, #735.
- **Clone** : superficiel au démarrage, complété par `git fetch --unshallow`.

**Réponses du mainteneur à l'ouverture** (31/12/2026, outil de questions) :
1. *Ouvrir la revue ?* « Oui, ouvrir ».
2. *Ajouter à l'audit les fiches d'agents et les skills `audit-main-gpt` et `periode-gpt` ?* « Oui, les ajouter » : à l'étape 7, `audit` relit le diff des branches de correction, et en entier `.claude/agents/`, `.claude/skills/audit-main-gpt/` et `.claude/skills/periode-gpt/`.
3. *Question ouverte de l'ADR 0023 (annotation du 26/12/2026, point 1)* : « Un seul report ». Si la revue précédente n'a pas mené l'audit complet, la suivante le mène avant sa première séance. À écrire dans l'ADR 0023 et dans `docs/agents/revue-de-version.md`, sur la présente branche. Sans effet sur la présente revue, l'audit complet ayant eu lieu sur #688. ADR 0023 annoté. Reste à confirmer à l'étape 3, avant d'amender la procédure : les conséquences tirées par `architect` (une seule séance, pour les étapes 4 et 7 ; corrections relues par la revue finale) et l'ordre des étapes 4 et 7 entre elles.

**Export hors du dépôt**, à refaire par une session qui reprend : pour chaque PR ci-dessus et #688, `gh api repos/Gerard-Garey/outil_usp/pulls/<n>`, `issues/<n>/comments`, `pulls/<n>/comments`, `pulls/<n>/reviews` ; pour chaque issue fermée, `issues/<n>` et `issues/<n>/comments`.

## 2. Décisions structurantes

**Répartition des sources de l'inventaire** (Opus, effort `high`) :

| Consultation | Sources confiées |
|---|---|
| `actuary-approfondi` | C2-2, C2-3, C2-6, C3 et le correctif #742 : PR #740, #742, #743, #746, #747 ; issues #689, #691, #692, #694, #702, #712 à #721, #731 à #734, #741 ; feuille de route (§ 3 et § 4) pour ces branches ; ADR 0001, 0003, 0005, 0020, 0024 ; diff de `docs/latex/`, `docs/suivi-documentation/`, `docs/tableaux/`, `docs/exigences.md`, `CONTEXT.md` ; dossiers `docs/revues/` de ces branches |
| `regulatory` | C1, C2, C2-1, C2-4, C2-5 : PR #737, #738, #739, #744, #745 ; issues #686, #690, #693, #695 à #701, #704 à #711, #722 à #730, #736 ; feuille de route (§ 3, § 4, § 7, § 8) pour ces branches ; ADR 0000, 0006, 0007, 0009, 0010, 0011, 0013, 0021, 0023, 0025 ; diff de `CLAUDE.md`, `.claude`, `docs/agents`, `.github`, `README.md`, et de `docs/handoff.md` (`git log -p`) ; dossiers `docs/revues/` de ces branches |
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

À faire (étape 7).
