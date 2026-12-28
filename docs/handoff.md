# Handoff — claude/preuves-et-etiquette (28 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `bdfba329`, égale à `origin/claude/preuves-et-etiquette` ; batteries complètes vertes à `475fe52b` (CI, trois lots unitaires, reproductibilité, concordance stricte), rien de ce qu'elles lisent n'ayant changé depuis (`git diff --quiet`, liste de `docs/agents/handoff.md`) ; CI verte sur `bdfba329` (« PDF à jour » sauté : PR en brouillon). PR #738.

## 1. Suite prévue

C2 est terminée : revue finale faite et corrigée. Il reste au mainteneur à fusionner la PR #738 (commit de fusion).

**Après la fusion** :
1. cinq minutes plus tard, vérifier que #690, #695, #697, #701 et #706 sont fermées, sinon suivre `CLAUDE.md`, « Git et GitHub » ;
2. ouvrir, sur commande du mainteneur, la branche suivante, **C2-1** `claude/filet-de-tests` (#707, #708, #709, #710, #711 ; `Refs` #735, #736), depuis le `main` fusionné, PR en brouillon ;
3. premier commit de C2-1 : consignation par `architect` (routine) de la fusion de C2 et de l'ouverture de C2-1 dans `docs/feuille-de-route.md`, où C2 est encore donnée comme en attente de sa revue finale.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Points utiles à la suite, écrits nulle part ailleurs :

- **`R/engine.R`** est au md5 `1cf8d7af89edaeca9d6810890488e8f4`, cité par les tableaux de #669 et #670. Ces tableaux sont une pièce datée : un changement ultérieur du moteur ne les périme pas, mais une relance s'écrit dans un autre fichier (#697).
- **Ne pas modifier** `tests/outils_tests.R` ni `tests/calibration_mc_t8.R` sans penser à la calibration #677, qui cite leurs md5.
- **Le juge de la batterie Windows reconnaît des textes exacts de lignes « [saute] »** (`SAUTS_ADMIS`) : changer un de ces messages dans un test fait refuser le relevé. Utile à C2-1, qui doit reprendre plusieurs de ces libellés (6 m-4).
- **Limites du contrôle des fichiers sensibles de la CI**, laissées telles quelles : extension en majuscules, `.Renviron.site`, nom contenant un guillemet.
- **En session cloud**, `openxlsx`, `boot` et `zip` ne sont pas installés : leurs tests sautent, la CI les couvre.

## 3. En attente du mainteneur

1. **Fusion de la PR #738.**
2. **#678, trois ajouts à porter à son texte**, avec l'accord du mainteneur : (a) au gel, juger le relevé Windows dans un clone complet, sans `--references`, et sans AVERTISSEMENT (ADR 0006, annotation du 27/12, point 4) ; (b) la batterie unitaire fait désormais partie du relevé jugé par le script (même annotation, points 1 et 2) ; (c) lancer `Rscript tests/unitaires/test_garde_etiquettes.R` depuis Git Bash sur le poste, le repli d'étiquette n'ayant jamais tourné sous Windows.
3. **Exception (d) de la règle 9** (au gel, `docwriter` déplace la date des sources) : écrite en C1, portée par la fusion de #737, jamais confirmée expressément.
4. **Place du chantier d'archivage** de la feuille de route et de `CONTEXT.md`, décidé « après C3 ». `architect` recommande : après la revue `-3` et l'étiquette 4.1.0, dans une branche à part.
5. **#673** : « Fiches d'agents » à rendre obligatoire sur `main`. Une fois le réglage fait, mettre à jour `.github/ruleset-main.json`.
6. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.
7. **Branches** : `claude/sauvegarde-677` peut être supprimée ; `claude/regeneration-670` peut l'être après la fusion de C2 (pièce visée versée).

Aucune issue proposée. Les mineurs écartés sont dans la PR.

## 4. Renvois

- PR #738 : périmètre, SHA par issue, escalades, mineurs écartés, bilans du journal.
- Revue finale : `docs/revues/20261228-c2-preuves-et-etiquette/` (rapports, synthèse, décisions du 28/12) ; corrections de `f5a7a4c4` à `475fe52b`, puis `bdfba329`.
- ADR annotés ou créés : 0006, 0021, 0024, 0025.
- Plan de C2-1 : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, qui modifie `architect-3-plan-de-correction.md`.
- Handoff précédent : `371420fa`, entièrement repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2) avant toute consultation, et abonnement à la PR en cours.
- C2-1 : `architect` (routine) pour l'ouverture ; `coder`, puis `audit` léger par issue ; workflow `circuit-technique` sur commande du mainteneur seulement.
- Toute correction de la PR #738 après ce handoff : revue sur son diff, puis handoff réécrit (« Sortir du brouillon » de `docs/agents/handoff.md`).
