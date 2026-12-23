# Revue de version 4.0.0 — claude/revue-version-4.0.0 (ouverte le 23/12/2026)

> *Tenu par la session principale (IA).* Fichier temporaire, retiré avant le handoff de fin de branche (`docs/agents/revue-de-version.md`, étape 9).
>
> **Étape en cours** : 2, inventaire des décisions structurantes. Une session qui reprend refait l'export de l'étape 1, qui est hors du dépôt (recette en fin de rubrique 1).

## 1. Périmètre

Version 4.0.0 : de `3dae8bb` (fusion de la PR #619, jalon JS2, 25/11/2026 à 21:15:14 UTC) à `3772147` (tête de `main` à l'ouverture, fusion de la PR #643, 23/12/2026) ; 230 commits, 15 fusions sur le premier parent. Modèle de la relecture de fond : *à décider à l'étape 3*.

- **Commande du mainteneur** : 23/12/2026, « Lis le handoff puis lance la revue. » Dernier handoff : commentaire `7293394888` de la PR #639 (JS3, 30/11 au soir), soldé par la fusion de #639, la PR d'étiquette #640 et le correctif rapide #643 (reliquat consigné au § 6 de la feuille de route).
- **Section « Versions » (§ 8 de la feuille de route)** : remplie le 23/12 par la session du correctif #643 et marquée « à confirmer par le mainteneur ». La commande est lue comme portant sur la version 4.0.0 telle que ce § 8 la délimite ; la confirmation est demandée à l'étape 3.
- **PR fusionnées (15)** : #622 (étiquette `v3.1.0` posée par workflow, ADR 0021), #623 (créneau A3), #624 (jalon court 3.1.1), #626 (S8), #627 (versement de #625), #628 (étiquette `v3.1.1`, abandonnée ensuite), #629 (S9), #631 (correctif de la fiche `audit`), #632 (S10), #635 (durées unitaires), #633 (S11), #638 (créneau A5), #639 (jalon JS3), #640 (étiquette `v4.0.0`), #643 (correctif rapide : règle de la revue de version, #641).
- **Après l'étiquette** : `v4.0.0` désigne `e25dc06` (fusion de #639). Les PR #640 et #643, fusionnées ensuite, sont dans l'intervalle `3dae8bb..origin/main` et entrent dans la revue ; ni l'une ni l'autre ne touche `R/`, `app.R` ou `tests/`.
- **ADR de l'intervalle** (`git diff --stat 3dae8bb..origin/main -- docs/adr`) : ajoutés 0021 (étiquettes de jalon posées par workflow), 0022 (déclaration de péréquation), 0023 (revue de version) ; annotés 0005 (MSEP de la réserve n° 2), 0013 (routage), 0014 (enveloppes conditionnelles au régime intérieur), 0015 (modèle et effort des agents d'exécution).
- **Décisions du mainteneur de l'intervalle** : feuille de route, § 4, lignes E-25/11 (Q-75) à E-30/11 (Q-82) (l. 5623 à 5648 à l'ouverture) ; décisions du 30/11 au soir (`docs/revues/20261130-js3-jalon/README.md`) ; décision du 01/12 sur l'étiquette (§ 6, ligne #640) ; instructions du 23/12 (corps de la PR #643). Aucune décision M-n nouvelle dans l'intervalle (dernière : M42, 27/10).
- **Issues fermées (24)** : #48, #367, #377, #379, #386, #388, #420, #421, #463, #470, #471, #494, #501, #523 (`not planned`), #544, #561, #620, #621, #625, #630, #634, #636, #637, #641. Les issues #617 et #618, fermées par la fusion de départ elle-même (#619), relèvent de la version 3.1.0 ; leur export est joint pour mémoire.
- **Volume de l'intervalle** : 256 fichiers, +73 116 / −4 592 lignes ; `R/engine.R` +604 / −107 (19 926 lignes en tête), `R/display_helpers.R` +215 / −28, `app.R` +183 / −26 ; `tests/` 62 fichiers, +11 613 / −4 033 ; `docs/latex/doc_tests_usp.tex` +759 / −257 (23 722 lignes en tête) ; règles du projet (`CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`) 21 fichiers, +686 / −68 ; `docs/exigences.md` inchangé.
- **Versions antérieures** (2.1.0, 3.0.0, 3.1.0) : antérieures à la règle, sans revue de version (§ 8). L'inventaire porte sur l'intervalle ci-dessus ; la relecture de fond et l'audit de version lisent la théorie et le code de la version en entier (étapes 4 et 7).
- **Revue précédente de la même version** : aucune (`git log --full-history --diff-filter=D -1 --format=%H -- docs/revue-de-version.md` ne rend rien). Signalé au mainteneur.
- **Clone** : superficiel au démarrage de la session, complété par `git fetch --unshallow`.

**Export hors du dépôt** (corps et commentaires des 15 PR, dont les handoffs ; corps et commentaires des 26 issues), à refaire par une session qui reprend : pour chaque PR, `gh api repos/Gerard-Garey/outil_usp/pulls/<n>`, `issues/<n>/comments`, `pulls/<n>/comments`, `pulls/<n>/reviews` ; pour les issues, `gh api "repos/Gerard-Garey/outil_usp/issues?state=closed&since=2026-11-25T00:00:00Z&per_page=100&page=<p>"`, sans les PR, `closed_at` ≥ 2026-11-25T21:15:14Z, puis `issues/<n>` et `issues/<n>/comments`. Un fichier Markdown par PR et par issue ; le brief de chaque agent en donne le chemin.

## 2. Décisions structurantes

**Répartition des sources de l'inventaire** (étape 2, lancée le 23/12/2026 ; les consultations d'expert sont découpées par thème, le volume à lire hors code dépassant 1,3 Mo ; mêmes réglages : Opus, effort `high`) :

| Consultation | Sources confiées |
|---|---|
| `actuary-approfondi` 1 — branches A3, S8, S9, S10 | PR #623, #626, #629, #631, #632 et leurs commits `docs:`, `claude:`, `repo:` ; issues #620, #470, #471, #523, #544, #561, #367, #379, #420, #421, #494, #48, #386 ; feuille de route : fiches A3, S8, S9, S10 (§ 3), lignes E-25/11 (Q-75) à E-26/11 (A3, 11), E-26/11 (Q-77) à E-27/11 (étape 1 de S9), E-28/11 (§ 4) ; ADR 0005 et 0014 (annotations) ; synthèses de `docs/revues/` pour ces branches |
| `actuary-approfondi` 2 — documentation de fond | diff de `docs/latex/doc_tests_usp.tex`, de `docs/suivi-documentation`, de `docs/latex/CONVENTIONS.md` et du `README.md` ; `docs/exigences.md` (inchangé) ; commits `docs:` correspondants |
| `regulatory` 1 — fond réglementaire, S11, A5, JS3 | PR #633, #635, #638, #639 ; issues #377, #388, #501, #634, #636, #637, #463, #641 ; feuille de route : fiches S11, A5, JS3 (§ 3), lignes E-29/11 et E-30/11 (§ 4), lignes #639 et #640 (§ 6) ; ADR 0022 ; `docs/revues/` de S11, d'A5, de JS3 et du correctif #641 |
| `regulatory` 2 — règles du projet et organisation | diff de `CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github` ; ADR 0021 et 0023, annotations des ADR 0013 et 0015 ; PR #622, #624, #627, #628, #640, #643 ; issues #621, #625, #630, #523 ; feuille de route : fiche du jalon court 3.1.1, lignes E-26/11 (Q-76) à E-26/11 (fusion du jalon 3.1.1), E-27/11 (étiquettes), § 7 et § 8 |
| `coder-approfondi` — code et tests | diff de `R/`, `app.R`, `DESCRIPTION`, `tests/` (références comprises) ; commits `moteur:`, `app:`, `tests:` ; échecs attendus |

*Tableau des décisions : à remplir à la fin de l'étape 2.*

| N° | Décision | Auteur | Quand | Consignée | Domaine | Relecteur | Verdict |
|---|---|---|---|---|---|---|---|

## 3. Constats de version

*À remplir aux étapes 4 et 7.*

| N° | Séance | Relevé par | Nature et gravité | Importance | Objet | Décision du mainteneur (date) | Suite |
|---|---|---|---|---|---|---|---|

## 4. Défauts mineurs

| Relevé par | Emplacement | Défaut | Suite décidée |
|---|---|---|---|

## 5. Audit de version

Tête auditée : *à noter avant l'appel de l'étape 7* ; batteries : — ; défauts comptés pour le seuil : 0 ; corrections retenues, pour l'alerte : 0.
