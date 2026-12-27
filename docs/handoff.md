# Handoff — claude/preuves-et-etiquette (27 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `61130dea`, égale à `origin/claude/preuves-et-etiquette` ; CI `success` sur cette tête, batteries complètes comprises (« PDF à jour » sauté : PR en brouillon). PR #738, en brouillon.

## 1. Suite prévue

Continuer C2 dans l'ordre du plan : **#697**, puis #701, #706, #690, #695, les annotations des ADR 0006, 0021 et 0024, la revue finale, et le handoff de fin de branche.

**Première action : #697.** `coder` verse le tableau de `2d41b4a` tel quel dans `docs/revues/20261225-b6-perequation/` (SHA du commit et SHA-256), puis modifie les scripts de #669 et #670 et relance leurs deux tableaux, une seule fois, sur le moteur actuel. Avant de l'appeler : `git fetch --unshallow origin` et `git fetch origin claude/regeneration-670` (le commit `2d41b4a` n'est que sur cette branche), puis la sonde des fiches.

Critères : issues, et les deux plans cités en rubrique 4.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Fait sur la branche : consignation de l'ouverture, cinq commits d'alignement sur le dépôt modèle, commentaires du moteur (étape 1 de C2).

Ce qui n'est écrit nulle part ailleurs, ou qui se perdrait :

- **Moteur** (mesuré) : `R/engine.R` au md5 `1cf8d7af89edaeca9d6810890488e8f4` ; empreinte sans commentaires `bf572412fb07c7f6bfca3f2102b44b83`, inchangée. Elle doit le rester jusqu'à la fin de C2.
- **Tableau de #670** (relevé par `coder`) : `docs/tableaux/20261225-issue670-perequation-entiere.md`, l. 196, cite encore l'ancien md5 (`028bd6e0…`) et dit ne valoir que pour ce fichier. La relance de #697 le corrige. Les tableaux de calibration citent aussi l'ancien md5 : ce sont des relevés datés, à ne pas modifier.
- **Arrêt** : une ligne de σ_USP qui change dans un tableau visé relancé s'arrête au mainteneur.
- **Ne pas modifier** `tests/outils_tests.R` ni `tests/calibration_mc_t8.R` (md5 cités par la calibration #677).
- **#701** : le relevé de JS3 ne contient pas la batterie unitaire complète ; exemption fermée par SHA, ou relevé de test complété. `audit` vérifie que l'exemption ne peut pas servir au gel.
- **#706** : `openxlsx` et `zip` ne sont pas installés dans le conteneur cloud ; les assertions qui les exigent y sont sautées (relevé par `coder`), alors que la CI les joue dans son job témoin.
- **Fiches `architect` et `architect-approfondi`** modifiées par `3cfe2fa6`, après leur sonde : les sonder avant toute consultation.
- **À relire à la revue finale** : dans « CONVENTION (B) » de `R/engine.R`, une retouche de la session (« La reserve de ces annees ») faite après la relecture de `regulatory`.
- **Écart au modèle, voulu** : limiter la CI aux actions de GitHub la casserait (`r-lib/actions/setup-r`, `xu-cheng/latex-action`).
- **Cases de C2 dans #705 et #736** : pas encore cochées. Faits : AP m-1 (part du moteur), G m-1, G m-7 ; 2 m-2, 2 m-4, 3b m-15, 4 m-3, 4 m-6. Restent : T m-1 (avec #697), G m-6, T m-8 (ADR 0024) ; 8 m-1, 8 m-5, 4b m-15 (avec #701 et #706). À cocher avec leur SHA avant la sortie du brouillon.
- **Suivi de la PR** : la session du 27/12 y est abonnée ; la suivante doit s'y abonner elle-même.

## 3. En attente du mainteneur

1. **ADR 0025, points 8 à 11**, fixés à la rédaction et non soumis un par un : ordre de fin de branche ; batteries non relancées pour le handoff si rien de ce qu'elles lisent n'a changé ; branches sans handoff ; périodes GPT non visées. À confirmer avant la fusion.
2. **Exception (d) de la règle 9** (au gel, `docwriter` déplace la date des sources) : écrite en C1, portée par la fusion de #737, jamais confirmée expressément.
3. **Place du chantier d'archivage** de la feuille de route et de `CONTEXT.md`, décidé « après C3 ». `architect` recommande : après la revue `-3` et l'étiquette 4.1.0, dans une branche à part.
4. **#673** : « Fiches d'agents » à rendre obligatoire sur `main`. Les nouveaux contrôles (champs des fiches, fichiers sensibles) sont dans ce job et ne bloquent rien d'ici là. Une fois le réglage fait, mettre à jour `.github/ruleset-main.json`.
5. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.
6. **Branches** : `claude/sauvegarde-677` peut être supprimée ; `claude/regeneration-670` est à garder jusqu'à la fusion de C2.

Aucune issue proposée. Deux mineurs écartés sont dans la PR.

## 4. Renvois

- PR #738 : périmètre, commits cochés, escalades, mineurs écartés ; bilan du journal en commentaire 8127318838.
- Plan de C2 : `docs/revues/20261226-revue-version-4.0.0-2/architect-3-plan-de-correction.md` (§ 2, C2 ; § 3), modifié par `architect-4-plan-etendu.md` (§ 2.3, § 3, § 4) ; #702 en est sortie.
- Feuille de route : 95e point ; § 3, « C2, périmètre étendu » ; § 4, E-27/12 (alignement), (handoff), (archivage).
- Décision sur le handoff : `docs/adr/0025-handoff-en-fichier.md` ; étapes : `docs/agents/handoff.md`.
- Dépôt modèle comparé : `Gerard-Garey/Modele_vibe_code`, `227cf596`.
- Handoff précédent : commentaire 8126553324 de la PR #737, entièrement repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- `coder` pour #697, #701, #706 et #690, `audit` léger après chacune ; `architect-approfondi` pour les trois ADR ; la session pour #695.
- Skill `verifier-reproductibilite` à la relance des tableaux de #697.
- Workflow `circuit-technique` possible, issue par issue, sur commande expresse du mainteneur seulement.
- Fin de branche : `audit` en effort `high` et `/code-review`, puis « Sortir du brouillon » de `docs/agents/handoff.md`.
