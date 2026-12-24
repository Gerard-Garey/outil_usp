---
status: accepted
date: 2026-09-30
---

# Opus par défaut pour architect et actuary, effort réglé à part, Fable réservé à une liste fermée de cas

## Contexte

`architect` et `actuary` tournaient sur Fable pour toutes leurs missions, sans effort ni plafond de tours fixés (effort hérité de la session). La lecture imposée au démarrage d'`architect` (`CLAUDE.md`, `docs/exigences.md`, `CONTEXT.md`, tous les ADR) représentait environ 415 Ko au 30/09/2026 (`wc -c` : 28 127 + 13 274 + 102 141 + 272 020 octets), sans compter `docs/feuille-de-route.md` (642 492 octets), qu'il tient en pratique ; elle était relue à chaque consultation, y compris pour un simple rattachement d'issues. Le mainteneur travaille sur abonnement : la contrainte est la limite d'usage. Aucune mesure de consommation par agent n'existait.

Le dépôt modèle `Gerard-Garey/Modele_vibe_code` (gabarit commun aux projets du mainteneur) a adopté le 30/09/2026 une politique de routage (ADR 0001 de ce dépôt-là, PR Gerard-Garey/Modele_vibe_code#1), arrêtée par le mainteneur après entretien ; le présent ADR la reprend et l'adapte. Contraintes techniques (Claude Code 2.1.286) : le paramètre `model` d'un appel `Agent` l'emporte sur la fiche ; l'effort ne peut pas être passé à l'appel de l'outil `Agent`, seulement fixé dans la fiche (l'API des workflows l'accepte : `.claude/workflows/circuit-technique.js`, `effort: 'low'`) ; une fiche n'est pas rechargée en cours de session (`docs/agents/issue-tracker.md`, constat 3).

## Décision

Arrêtée par le mainteneur le 30 septembre 2026 (décision M35, PR #176) :

1. Opus par défaut ; deux fiches par rôle au même corps : de base (effort `medium`, 40 tours) et `-approfondi` (effort `high`, 80 tours), générée par `.claude/outils/fiches_jumelles.sh`, contrôlée par la CI (job « Fiches d'agents »). `regulatory` reste sur Opus, sans fiche `-approfondi`.
2. Fable (fiche `-approfondi` avec `model: "fable"`) sans demander dans trois cas : échec documenté d'Opus `high` sur un blocage de raisonnement ; désaccord entre agents ; rédaction d'un ADR d'architecture. Tout autre usage est proposé au mainteneur ; un changement de résultat final n'appelle Fable que sur sa décision.
3. Escalade selon la nature du blocage ; plafonds (une relance, une hausse d'effort, une consultation Fable par question ; trois consultations Fable par branche) ; arrêt sans remplacement silencieux si un modèle est indisponible.
4. Lecture ciblée par type de mission ; retour structuré ; journal local (hook `SubagentStop`), qui donne le modèle servi, que la session compare à celui qu'elle a demandé (l'entrée du hook ne porte pas le modèle demandé), et une ligne par escalade, relance ciblée ou arrêt dans la PR.
5. Critères propres au projet : `docs/agents/routage.md` § 4.2, § 4.3 et § 9 ; le visa d'un changement de σ_USP ou d'un verdict et la lecture d'un texte réglementaire à deux lectures (circuit 2 : `regulatory`, `actuary`, mainteneur) restent régis par `CLAUDE.md`, quel que soit le modèle.
6. Ce que l'ADR ne modifie pas : les règles de modèle côté GPT (ADR 0012, annotation du 29/09/2026, point 5 : aucun nom de modèle fixé, le plus fort pour `architect` et `actuary`, au choix du mainteneur), ni `AGENTS.md` / `.codex/`, que Claude ne modifie que sur instruction du mainteneur ; la liste des modèles citée par la décision M28 (amendement du 24/09 de l'ADR 0010) est remplacée, pour `architect` et `actuary`, par le présent ADR (annotation du 30/09/2026 de l'ADR 0010).

## Options écartées

Reprises de l'ADR 0001 de `Gerard-Garey/Modele_vibe_code` (PR Gerard-Garey/Modele_vibe_code#1, tête `58bee0e`, fusionnée en `fac6999`), avec leurs motifs :

- **Fable pour tout** (état antérieur) : qualité sûre, mais consommation maximale sur des missions routinières.
- **Une seule fiche par rôle, effort hérité de la session** : l'effort ne peut alors varier qu'avec la session entière, pas par mission.
- **Fiches jumelles tenues à la main** : dérive certaine entre les deux corps ; remplacée par une génération contrôlée par la CI.
- **Fable en `medium` par défaut** : Fable n'étant appelé qu'après filtrage des cas faciles, un passage en `medium` risquerait de gâcher l'unique consultation Fable autorisée par question ; `medium` reste possible sur indication du mainteneur.
- **Routage par le nombre d'issues ou par la confiance déclarée de l'agent** : signaux complémentaires seulement ; une issue unique à fort impact serait sous-évaluée.
- **Consultation par un workflow fixant l'effort à l'appel** : un workflow ne se lance que sur commande explicite du mainteneur (ADR 0010, principe 1) et sert à des circuits, pas à des consultations isolées.
- **Escalade décidée par le sous-agent** : impossible techniquement (ni modèle ni effort modifiables en cours de consultation, pas d'outil `Agent`) et contraire à la séparation constats / décision.

Propres à ce dépôt :

- **Dédoubler aussi `regulatory`** : déjà sur Opus, contrôle paragraphe par paragraphe sans palier de jugement distinct.
- **Étendre la politique au côté GPT** (ADR 0012, annotation du 29/09, point 5) : hors du périmètre de Claude sans instruction du mainteneur.

## Conséquences

- Fichiers : fiches `architect.md`, `actuary.md` et leurs `-approfondi` ; `.claude/outils/` ; `.claude/hooks/journal_agents.sh` et `journal_agents.py`, `.claude/settings.json` ; skill `audit-main-gpt` (plan d'audit et revues de fond en jugement) ; `.github/workflows/ci.yml` ; `docs/agents/routage.md` ; `CLAUDE.md`, `README.md`, `CONTEXT.md`, modèle de PR, `.gitignore`, `docs/feuille-de-route.md` (M35, annotation de M28, § 7 « Escalades, relances et arrêts hors branche ») ; annotation de l'ADR 0010.
- Branche : `claude/routage-modele-effort` (PR #176), exception ponctuelle au point 1 de l'ADR 0007, sur instruction du mainteneur du 30/09/2026, sans créer de catégorie de branche.
- Effet sur les résultats : aucun.
- Non réglé : l'effort de la fiche prime sur celui de la session (documentation Claude Code des sous-agents, champ `effort` : « Overrides the session effort level ») mais n'est pas observable dans le journal ; `maxTurns` ne borne pas les tokens ; seuils à calibrer sur les premières consultations (`docs/agents/routage.md`, § 8), qui dit aussi comment revenir en arrière.

Issues : aucune (branche ad hoc sur instruction du mainteneur, M35) ; PR #176.

*Annotation du 18 octobre 2026 (ADR 0015) : la prémisse du Contexte « l'effort ne peut pas être passé à l'appel de l'outil `Agent` » est caduque depuis Claude Code 2.1.292 (paramètre `effort` de l'appel d'un sous-agent non-fork, qui l'emporte sur le champ `effort` de la fiche ; documentation des sous-agents, reprise de l'ADR 0002 du dépôt modèle `Gerard-Garey/Modele_vibe_code`, commit de fusion `930b22186f2da8eac7b44f373c5de2a5771bcede`). La décision 1 (deux fiches par rôle au même corps pour `architect` et `actuary`) n'est pas réexaminée ici. `coder` est ajouté à `ROLES` dans `.claude/outils/fiches_jumelles.sh` : sa fiche `coder-approfondi` (Opus, effort `medium`, sans plafond de tours propre) suit les règles de l'ADR 0015 (d'office en circuits 1 et 2 de `CLAUDE.md`, ailleurs sur accord du mainteneur, sans plafond chiffré), pas celles du présent ADR (matrice, escalade, plafonds). `regulatory` reste régi par la décision 1 (Opus, effort de la session).*

*Annotation du 18 octobre 2026 (ADR 0015, décision D-P2), qui complète la précédente : sur décision du mainteneur du 18/10/2026, `regulatory` reçoit `effort: medium` dans sa fiche (`.claude/agents/regulatory.md`, commit `124d2eb`) ; l'effort `high` lui est passé à l'appel (paramètre `effort`), au cas par cas. La dernière phrase de l'annotation précédente (« Opus, effort de la session ») est remplacée par la présente. La décision 1 reste inchangée pour `regulatory` : Opus, sans fiche `-approfondi` (option écartée « Dédoubler aussi `regulatory` » maintenue), hors de la matrice et des escalades Fable de `docs/agents/routage.md` (§ 9 et § 10). Les règles d'emploi de `coder-approfondi` rappelées par l'annotation précédente sont complétées le même jour par les décisions D-P3 et D-P6 de l'ADR 0015 (d'office aussi pour une tâche qui change un résultat ou touche un contrat partagé ; effort `high` d'office en circuits 1 et 2).*

*Annotation du 9 novembre 2026 (ADR 0017, #515) : `CLAUDE.md`, « Sous-agents », ne recopie plus les listes du routage ; `docs/agents/routage.md` fait foi (§ 9 amendé).*

*Annotation du 26 novembre 2026 (#523, Q-63-8 (a), décision du mainteneur du 15/11/2026 ; branche S8, PR #626) : la décision 1 (deux fiches par rôle au même corps, la fiche `-approfondi` générée par `.claude/outils/fiches_jumelles.sh` et contrôlée par le job « Fiches d'agents ») est **réexaminée et maintenue**, malgré la caducité de la prémisse sur l'effort (annotation du 18/10/2026). La piste « une fiche par rôle, modèle et effort passés à l'appel » (#523) est écartée pour quatre motifs : (1) `maxTurns` ne se règle pas à l'appel : le schéma de l'outil `Agent` de la session du 26/11/2026 n'accepte que `description`, `effort`, `isolation`, `model`, `prompt`, `run_in_background` et `subagent_type` (constat de la session principale) ; une fiche unique devrait porter le plafond le plus haut pour toutes les missions, routinières comprises ; (2) la description distincte de chaque fiche sert l'aiguillage : celle de la fiche de base la déclare « Fiche de routine » et renvoie les missions de jugement à la fiche `-approfondi`, dont la description renvoie à `docs/agents/routage.md`, § 3 et § 4.1 ; (3) le journal identifie le modèle servi par nom d'agent : le hook `SubagentStop` relève le type d'agent (`.claude/hooks/journal_agents.py`, l. 19-22) et `bash .claude/outils/bilan_journal.sh` agrège par agent et par modèle servi, alors que l'entrée du hook ne porte ni le modèle ni l'effort demandés à l'appel ; avec une fiche unique, le profil demandé ne serait plus lisible dans le journal ; (4) le job « Fiches d'agents » est stable : succès sur les 30 dernières exécutions de `ci.yml` sur `main` (du 11/11 au 26/11/2026, exécution `45818263273` sur `b084e13` comprise), de 6 à 14 s chacune, et `fiches_jumelles.sh --verifier` conforme sur la base de S8. L'option écartée correspondante (Q-63-8 (b)) aurait repris sept fichiers et deux ADR en cours de phase, sans effet sur un résultat. Les plafonds de tours en vigueur sont ceux de `docs/agents/routage.md`, § 2 (60 pour les fiches de base d'`architect` et d'`actuary` depuis Q-A4-16 et Q-F-9, 80 pour les `-approfondi`), qui remplacent les 40 tours cités par la décision 1. Rien d'autre n'est modifié. Effet sur les résultats : aucun. #523 est fermée à la main `not planned` après la fusion de S8, sans ligne `Closes`.*

**Annotation du 23 décembre 2026** (ADR 0023, revue de version ; décision du 22 décembre 2026 dans le dépôt modèle, entrée ici le 23 par `db9cf75`) : les décisions 2 et 3 sont complétées, avec une dérogation à la décision 2. En revue de version, la session propose Fable au mainteneur à chaque fois ; sa réponse, donnée une fois pour toute la relecture de fond, vaut accord pour Fable en effort `xhigh` (`docs/agents/routage.md`, § 2), et ces consultations ne comptent pas dans le plafond de trois par branche (décision 3). La relecture de fond y emploie les fiches `-approfondi` en effort `xhigh`, passé à l'appel, sur Opus à défaut de Fable. Dérogation, décidée par le mainteneur (ADR 0023, point 23) : un désaccord entre relecteurs lui est porté tel quel en séance ; Fable ne l'instruit que s'il le demande. Hors revue de version, rien ne change.
