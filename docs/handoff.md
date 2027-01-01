# Handoff — claude/revue-version-4.0.0-3 (1er janvier 2027, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `4e7f43aa` ; `R/engine.R` md5 `3a07c6041b1b2d42bb4a5df9c7d5c098`. Batteries passées dans la session sur `b803f381`, au code identique à celui de la tête, hors deux constantes de `tests/tableau_parametres_entier64.R` : reproductibilité, 7 cas, 0 échec ; unitaires, 6 406 assertions, 0 échec, 1 échec attendu (#735) ; concordance stricte, 0 écart. CI de la tête : verte (53147884228). PR #748, en brouillon.

## 1. Suite prévue

Troisième revue de la version 4.0.0, **étape 9** (`docs/agents/revue-de-version.md`) : point 1 fait (seconde séance close, code et règles des issues #764 à #772 entrés, deux visas accordés). **Prochaine étape : point 2, la documentation.**

**Première action** : sonde des fiches, puis `docwriter` en `high`, avec la consigne `docs/revues/20261231-revue-version-4.0.0-3/brief-docwriter-etape-9.md`. Lui donner un dossier de clone ; la session reprend ses commits.

Ensuite :

1. Validation du diff du `.tex` par `actuary-approfondi`, et par `regulatory` (péréquation, art. 219 (1) (e)). Textes dictés relus par une autre consultation que leur auteur : limites de #749 (`actuary-5`, § A.8), phrase de #756 (`regulatory-2`, G-2).
2. README, `CONTEXT.md`, ADR et feuille de route : rubrique 2.
3. Revue finale de `48e7114e..HEAD` : `audit` en `high`, `app-review` sur Opus, `/code-review`.
4. Gel (#678), versement et retrait de `docs/revue-de-version.md`, PDF, handoff de fin de branche, sortie du brouillon.

## 2. En cours, et pourquoi

- **Passage R1 (#754)** : avis rendu, `actuary-11-avis-754-751.md` ; corrections du `.tex` non faites. La règle R1 tient sur l'argument de structure de `sec:nature`. Deux affirmations du document sont fausses en général : volume aberrant du test de Pitman (`fiche:student-pente`, rubrique 2) et plancher des suites sur ratios bruts (`fiche:suites-ratios-bruts`, rubrique 6). Elles se corrigent dans ce même passage.
- **README, à écrire par la session** : refus des formules sans résultat enregistré (#764) ; refus de `T`, `delta_equiv` et `theta_equiv` en `integer64` (#771) ; information « Aucune colonne t » (#770). Le point README de #772 (`colonnes_masquees`) y est déjà (#749).
- **`CONTEXT.md`, par `architect`** : lignes et colonnes masquées (phrases de `coder-4`, corrigées selon la réserve R2 d'`actuary-6`) ; formules sans résultat (#764).
- **ADR, par `architect`** : 0020 (#749, #764 ; la seconde revient, pour les seules formules, sur l'amendement Q5 du 15/11/2026) ; 0024 (#752, CV-4) ; 0023 (CV-4) ; 0018 (#758, #765) ; 0010 (#760, #766).
- **Feuille de route, par `architect`** : § 4, une ligne par constat CV-1 à CV-24, les réponses des deux séances, les visas de #749, #764 et #771 (trace : PR, « Résultats modifiés »), l'extension à `theta_equiv` et la limite des formules matricielles ; section « Versions ».
- **Textes dictés encore à relire** : puce « Textes liés » et « Conditions » de la fiche `regulatory` (`ee021091`), dictées par `regulatory-4` ; à joindre à la revue finale.
- **#769** : le fond des verdicts ne s'imprime que dans le rapport figé ; l'application, elle, s'imprime en noir sur blanc (Bootstrap). Ne pas écrire le contraire au document.
- **Relevé de #702** : `20270101-issue749-perequation-entiere.md` a été refait à chaque commit de code du 1er janvier (une seule pièce par jour). Tout nouveau commit sur `R/engine.R` ou `R/display_helpers.R` en demande un.
- **CI et corps de PR** : modifier le corps pendant la CI annule le contrôle des mots-clés en cours, rejoué aussitôt ; un contrôle « cancelled » n'est alors pas un échec.
- **Fiches d'agents** : le rechargement a pris entre 8 et 15 minutes après la modification.

## 3. En attente du mainteneur

1. **Essai sous Windows (CV-24)**, possible dès maintenant, avant la revue finale : sur la branche `claude/revue-version-4.0.0-3` à jour, `Rscript tests/test_unitaires.R`, sans relevé formel. La batterie du gel reste due.
2. **Branches distantes à supprimer** : `claude/regeneration-732`, `claude/regeneration-749`, `claude/regeneration-764` (suppression de la dernière essayée et refusée à la session).
3. **#677**, calibration au gel : accord exprès, nombre de segments, branche de sauvegarde ou poste. Environ 3,5 h sur quatre processus, estimation de l'issue.
4. **Gel (#678)** : numéro, batterie sous Windows, contrôles de #674 le même jour. Critères complétés le 01/01/2027.
5. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`. Réglages de sécurité marqués « à vérifier » au README.

Aucune question ouverte sur les constats de la revue, aucun visa en attente.

## 4. Renvois

- PR #748 : visas, escalades, bilan du journal, mineurs laissés, lignes de fermeture (#749 à #772).
- `docs/revue-de-version.md` : décisions des deux séances (rubriques 3 et 4).
- Commits de l'étape 9 : règles et CI, `588a9a28`, `ee021091`, `e7b97d58` et précédents ; `a63f0529` (#770), `7c8b3159` (#769), `0c9fe846` (#772), `f17988ad` (#764), `2a4fceb9` (#771), `4e7f43aa`.
- Rapports : `docs/revues/20261231-revue-version-4.0.0-3/`, `coder-6` à `coder-7b`, `audit-7` à `audit-8`, `actuary-9` à `actuary-11`, `app-review-3`, `regulatory-4` ; scripts sous `mesures/`.
- Tableaux visés : `docs/tableaux/20270101-issue764-formules-sans-resultat.md`, `20270101-issue771-parametres-entier64.md`.
- Veille réglementaire : faite le 31/12/2026 (PR #747) ; à refaire le jour du PDF de fin de branche, et le 30/01/2027.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches avant toute consultation (`docs/agents/routage.md`, § 2).
- `docwriter` en `high` ; `actuary-approfondi` et `regulatory` sur son diff ; `architect` pour `CONTEXT.md`, les ADR et la feuille de route ; skill `compiler-doc`, mode contrôle puis fin de branche.
- Revue finale : `audit` en `high`, `app-review` sur Opus, `/code-review`.
- Skill `verifier-reproductibilite` si la revue finale fait toucher au code.
