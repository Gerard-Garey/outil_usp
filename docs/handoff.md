# Handoff — claude/textes-et-document (31 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `226da38a` ; `R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`. CI verte sur `226da38a` (53003213775), batteries unitaires et reproductibilité comprises. Concordance `--strict` à 0 écart et contrôle du document en code 0, lancés en session sur le `.tex` de `7f70b817`. PR #747.

## 1. Suite prévue

C3 est terminée : c'était la dernière branche du plan de correction de la seconde revue de la version 4.0.0. Reste la fusion de #747 par le mainteneur (commit de fusion).

**Première action après la fusion** : cinq minutes plus tard, vérifier que #689, #691, #692, #693, #734, #705 et #736 sont fermées (`CLAUDE.md`, « Git et GitHub »).

Ensuite, la **troisième revue de la version 4.0.0** (revue `-3`), **sur commande du mainteneur** : `docs/agents/revue-de-version.md`, à suivre dès l'ouverture.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour la revue `-3` :

- **Périmètre** : diff depuis la fusion de #688 (`4c5423d`), décompte des défauts à zéro, audit limité au diff (feuille de route, § 3, « Revue `-3` »).
- **#677** : la relance complète de la calibration se fait au gel, après les corrections de la revue (2 h 41 mesurées sur quatre processus) ; puis visa d'`actuary` et mise à jour de la phrase du document qui dit l'égalité non établie avec le moteur courant (`sec:calibration-mc`).
- **#691** : l'égalité entre un carré et le trapèze à une colonne de moins a une condition (aucun triangle simulé du carré retiré sur sa seule dernière cellule). Le contre-exemple est un script hors dépôt, non versionné ; le test n'exécute que le cas où la condition est tenue.
- **Relevé obligatoire** : tout commit qui change `R/engine.R` ou `R/display_helpers.R` verse un nouveau relevé de `tests/tableau_perequation_entiere.R` (environ dix minutes).
- **Fiches du document presque pleines** (plafond 10 500 caractères) : Durbin-Watson, QQ-plot, `p-famille`, Spearman ; condenser avant d'y ajouter (`docwriter-1-passage.md`, § 6).
- **Date du document** : `\datedoc` vaut le 31 décembre 2026, `\dateconsultation` n'a pas bougé ; les deux se reprennent au gel.
- **Veille réglementaire** : faite le 31/12/2026, aucun fait nouveau (commentaire de la PR #747) ; prochaine le 30/01/2027 dans tous les cas, ou au prochain PDF de fin de branche. Légifrance rend HTTP 403 depuis la session : les incréments de la base LEGI le remplacent.

## 3. En attente du mainteneur

1. **Fusionner #747.**
2. **Commander l'ouverture de la revue `-3`**, et y répondre à trois questions : Fable pour la relecture de fond ; fiches d'agents et skills `audit-main-gpt` et `periode-gpt` dans l'audit ou non ; question ouverte de l'ADR 0023 (annotation du 26/12/2026) sur un audit reporté sans limite.
3. **Supprimer la branche distante `claude/regeneration-732`** : refusé à la session précédente ; son code est entré par `e74c134e`.
4. **Au gel (#678)** : l'exception de #732 à la compatibilité avec 4.0.0 laisse-t-elle le numéro à 4.1.0 (`architect` recommande oui, ADR 0024, annotation du 31/12, points 4 et 5) ; quand la preuve de #702 cesse-t-elle d'être exigée.
5. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
6. **Réglages de sécurité** marqués « à vérifier » au README.
7. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle ; un rapport figé interactif imprimé depuis Firefox ou Edge.

Aucune issue proposée.

## 4. Renvois

- PR #747 : commits par issue, textes dictés et leurs relecteurs, mineurs écartés, bilan du journal.
- Pièces : `docs/revues/20261231-c3-textes-et-document/README.md`, dont `architect-1-plan.md` (§ 6, conditions de la revue `-3`) et `audit-2-revue-finale.md`.
- Commits : test de #691, `dc9ad4ab` ; document, `0a5bb5ae` à `b03a7e90`, `f78bcf7a`, `5d21c32c`, `7f70b817` ; PDF, `226da38a`.
- Décisions : feuille de route, § 4, E-31/12 (ouverture de C3) et E-31/12 (R1) ; ADR 0001, 0005 et 0024, annotations du 31/12/2026.
- Issues complétées le 31/12/2026 : #676 (mesure au bord de δ), #678 (ligne « 4.0.0 » du § 8 à la clôture).
- Feuille de route : cent-douzième point (§ 1).

## 5. Skills, agents et workflows suggérés

- Session neuve ou nouvelle branche : sonde des fiches (`docs/agents/routage.md`, § 2).
- Ouverture de la revue `-3` : `architect` (consignation de la fusion), puis inventaire des décisions par `coder-approfondi`, `actuary-approfondi` et `regulatory`, en `high`.
- Relecture de fond : `actuary-approfondi`, `regulatory` et `architect-approfondi`, en `xhigh`.
