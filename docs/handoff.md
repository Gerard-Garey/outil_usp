# Handoff — claude/revue-version-4.0.0-3 (1er janvier 2027, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `b1e0408a` ; `R/engine.R` md5 `24daec703d0d5fb699e14cceff8c266b`. Batteries passées dans la session sur `48e7114e`, dont le code est celui de la tête : reproductibilité, 7 cas, 0 échec ; unitaires, 6 363 assertions, 0 échec, 1 échec attendu (#735). CI de la tête : verte (53061285599). PR #748, en brouillon.

## 1. Suite prévue

Troisième revue de la version 4.0.0 : étapes 5, 6 et 7 faites. **Prochaine étape : 8, seconde séance** (`docs/agents/revue-de-version.md`). Tout l'état est dans `docs/revue-de-version.md` : fiches CV-17 à CV-24, « Mineurs de l'étape 7 », rubrique 5 (tête auditée `48e7114e`).

**Première action** : ouvrir la séance avec le mainteneur. Une question par constat, quatre au plus par tour, dans l'ordre CV-17 à CV-24, puis les mineurs en une question ; noter et commiter après chaque tour.

Ensuite :

1. Neuf défauts cumulés, sous le seuil (« au-delà de dix »). L'alerte des corrections retenues, refusée en première séance, est à reposer si la seconde en ajoute.
2. Étape 9, point 1 : une issue par correction retenue, puis les corrections (rubrique 2).
3. Étape 9, points 2 à 7 : `docwriter` en un passage, `architect` (feuille de route, ADR, `CONTEXT.md`), revue finale de ce qui suit `48e7114e`, gel, versement, PDF, handoff.

## 2. En cours, et pourquoi

- **CV-17 (formules jamais calculées)**, si le refus est retenu : seul constat qui change un résultat. Circuit 1, code sur `claude/regeneration-<issue>`, tableau et visa propres ; règle, motif et cas dans `actuary-8-avis-seconde-seance.md`, § 1. Aucune ligne du tableau visé de #749 ne change.
- **Ordre des corrections** : CV-17, CV-22 et CV-23 touchent `R/`, donc chacun demande un relevé de #702. Une seule pièce par jour est admise dans `docs/tableaux/` : deux entrées le même jour obligent à `--remplacer` ou à attendre. La date imprimée est en UTC.
- **CV-19 et CV-20 avant tout appel de `docwriter`** : les fiches d'agents contredisent la règle écrite à l'étape 6. Fiche modifiée : jumelles régénérées, puis sonde.
- **CV-21 avant la fusion** : corriger `ci.yml` après la fusion qui clôt la version ferait refuser l'étiquette.
- **Issues déjà traitées, à compléter à l'étape 9** : #749 (ADR 0020, `CONTEXT.md`, `.tex`) ; #752, #758, #760 (annotations des ADR 0024, 0018, 0010) ; #753, #754 (passage sur la règle R1 à faire juger par `actuary`), #756, #751, #763 (`.tex`) ; #757 (ancrage au gel).
- **Pour `docwriter`** : ne pas écrire « R13 » au document, ce nom y désigne déjà une autre règle ; texte des limites de #749 dicté par `actuary` (`actuary-5`, § A.8), à faire relire par une autre consultation ; phrase d'`actuary-6` sur les années supprimées (§ 4) ; surface d'impact dans `coder-4`.
- **Pour `CONTEXT.md`** : phrases proposées dans `coder-4`, à corriger selon la réserve R2 d'`actuary-6`.
- **Écart assumé** : l'étape 7 a été lancée avant l'entrée de #749, sur une copie ; identité du code vérifiée ensuite (rubrique 5 du fichier de revue).
- **Tâche longue en session cloud** : une commande d'arrière-plan est arrêtée au bout de 2 h ; l'attente de minuit l'a été une fois, sans perte.

## 3. En attente du mainteneur

1. **Seconde séance** : CV-17 à CV-24, puis les onze mineurs qui touchent σ_USP, un verdict, la conformité ou la procédure du visa, et le sort des autres. Signaler alors `audit-5`, m-1 (six scripts de tableau sans contrôle de leur garde d'écrasement), dont l'équivalent CV-46 avait été classé majeur.
2. **Branches distantes à supprimer** : `claude/regeneration-749` et `claude/regeneration-732`. La seconde n'a plus de raison d'être gardée (CV-15 tranché) ; la suppression est refusée aux sessions cloud selon la skill, non réessayée ici.
3. **#677**, relance de la calibration au gel : accord exprès, nombre de segments, branche de sauvegarde ou poste. Environ 3,5 h sur quatre processus, estimation de l'issue.
4. **Gel (#678)** : batterie sous Windows au poste ; contrôles de #674 le même jour. CV-24 propose un essai plus tôt.
5. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`. Réglages de sécurité marqués « à vérifier » au README.

D'ici à la correction de CV-17, pour tout calcul du dossier : ouvrir puis enregistrer dans un tableur tout classeur produit par un script, et vérifier le nombre d'années lues.

## 4. Renvois

- PR #748 : trace du visa de #749, consultations, bilan du journal, lignes de fermeture (#749 à #763).
- Rapports et scripts : `docs/revues/20261231-revue-version-4.0.0-3/` ; audit de version : `audit-3` à `audit-6`, `app-review-2`, `actuary-8`.
- Commits de l'étape 6 : `8226cbaf`, `a1892055`, `0f1aebd8` (règles) ; `849545b2`, `a93b2eb1` (#755) ; `6a8314e3` (#762) ; `1a0344ba` (#749).
- Décisions de séance, à porter au § 4 de la feuille de route à l'étape 9 : `docs/revue-de-version.md`, rubriques 1 et 3, dont les réponses à l'étape 6 et la ligne du visa de #749.
- Gel : #678 (complétée le 31/12), #677, #674. Mesure après l'étiquette : #676.
- Veille réglementaire : faite le 31/12/2026 (PR #747) ; à refaire le jour du PDF de fin de branche, et le 30/01/2027.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2) avant toute consultation ; `docwriter` n'a pas encore été sondé.
- CV-17 : `coder-approfondi` en `high`, `audit`, relecture du motif dicté par une autre consultation, skill `verifier-reproductibilite`.
- CV-22 et CV-23 : `coder`, `app-review` ; CV-23 touche `R/engine.R`, donc `audit`.
- Étape 9 : `docwriter` en `high`, `actuary-approfondi` et `regulatory` sur le diff du `.tex`, `architect` ; revue finale : `audit` en `high`, `app-review` sur Opus, `/code-review` ; skill `compiler-doc` pour le PDF.
