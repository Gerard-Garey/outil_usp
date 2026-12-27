# Handoff — claude/preuves-et-etiquette (27 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `4a68b187`, égale à `origin/claude/preuves-et-etiquette` ; CI verte sur cette tête, batteries complètes comprises (« PDF à jour » sauté : PR en brouillon). PR #738, en brouillon.

## 1. Suite prévue

Les cinq issues de C2 (#690, #695, #697, #701, #706) et les trois annotations d'ADR sont faites. Reste à **terminer la branche** : consignation, revue finale, handoff de fin de branche, sortie du brouillon.

**Première action** : sonde des fiches si la session est neuve, puis consignation courte par `architect` (routine) dans `docs/feuille-de-route.md`, avant la revue finale pour qu'elle la couvre. À compléter :
- § 3 et § 7 : état de C2 (issues écrites, SHA dans la PR #738) ;
- § 4 : lignes E-26/12 (CV-3), (CV-9), (CV-11), (CV-15), (CV-51), (CV-52), encore marquées comme à faire ;
- fiche de B6, vers les l. 5485 et 5505 : réserve 3 de l'ADR 0024 levée, sort de `claude/regeneration-670` tranché.

Ensuite :
1. **revue finale complète** de `git diff main...HEAD` : `audit` en effort `high`, plus `/code-review` ; aucun autre vérificateur requis (ni `app.R`, ni `.tex`, ni formule), sauf la relecture de la rubrique 2 ;
2. rapports versés dans `docs/revues/<aaaammjj>-c2-preuves-et-etiquette/`, avec une synthèse, sur le modèle de `docs/revues/20261227-c1-regles-de-travail/` ;
3. « Sortir du brouillon » de `docs/agents/handoff.md`. Pas de `.tex` modifié, donc pas de PDF ;
4. **veille réglementaire** : due le jour d'un PDF de fin de branche ; sans PDF, sans objet ici.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Points à porter à la revue finale, écrits nulle part ailleurs :

- **Reprise de #690 non relue** : après l'audit léger de `poser_etiquette_repli.sh`, `coder` a remplacé `origin/main` par `refs/remotes/origin/main` et ajouté quatre refus au test. Ce diff n'a pas eu de second regard ; il est fondu dans `b97e8daf`.
- **« CONVENTION (B) » de `R/engine.R`** : retouche de la session (« La reserve de ces annees »), faite après la relecture de `regulatory`, toujours à relire.
- **Règles écrites par la session, sans relecture** : `97b7c135` et `e475ac48` (`CLAUDE.md`, skill `verifier-reproductibilite`, modèle de PR). Vérifier qu'elles ne contredisent pas la relance « en confirmation » des visas groupés (point 7 de la skill).
- **Moteur** : `R/engine.R` au md5 `1cf8d7af89edaeca9d6810890488e8f4` (mesuré) ; il doit rester inchangé jusqu'à la fin de C2, les tableaux de #669 et #670 citant ce md5 et ceux de leurs scripts : toute retouche de `tests/tableau_perequation_entiere.R` ou `tests/tableau_refus_xiv1.R` obligerait à les relancer.
- **Ne pas modifier** `tests/outils_tests.R` ni `tests/calibration_mc_t8.R` (md5 cités par la calibration #677).
- **Rien n'a tourné sous Windows** : ni le juge de la batterie, ni le script de repli. Au gel, juger le relevé dans un clone complet, sans `--references`, et sans AVERTISSEMENT (ADR 0006, annotation du 27/12, point 4). À porter à #678, qui ne le dit pas encore.
- **Le juge reconnaît des textes exacts de lignes « [saute] »** : changer un de ces messages dans un test fait refuser le relevé. Utile à C2-1, qui doit reprendre plusieurs de ces libellés (6 m-4).
- **`shiny` et `plotly`** sont désormais installés par le hook de session ; `openxlsx`, `boot` et `zip` ne le sont pas, et leurs tests sautent en session cloud.
- **Suivi de la PR** : la session du 27/12 y est abonnée ; une session neuve doit s'y abonner elle-même.

## 3. En attente du mainteneur

1. **ADR 0025, points 8 à 11**, fixés à la rédaction et non soumis un par un : ordre de fin de branche ; batteries non relancées pour le handoff si rien de ce qu'elles lisent n'a changé ; branches sans handoff ; périodes GPT non visées. À confirmer avant la fusion.
2. **ADR 0006, annotation du 27/12, point 5** : l'acceptation passée des relevés de JS3 et de 3.1.1 « n'est pas rejugée ». Déduit par `architect`, jamais soumis. À confirmer avant la fusion.
3. **#690** : le critère disait « le bloc est retiré » ; il est marqué remplacé, avec un avertissement à sa place, comme le plan l'admet.
4. **Exception (d) de la règle 9** (au gel, `docwriter` déplace la date des sources) : écrite en C1, portée par la fusion de #737, jamais confirmée expressément.
5. **Place du chantier d'archivage** de la feuille de route et de `CONTEXT.md`, décidé « après C3 ». `architect` recommande : après la revue `-3` et l'étiquette 4.1.0, dans une branche à part.
6. **#673** : « Fiches d'agents » à rendre obligatoire sur `main`. Une fois le réglage fait, mettre à jour `.github/ruleset-main.json`.
7. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.
8. **Branches** : `claude/sauvegarde-677` peut être supprimée ; `claude/regeneration-670` peut l'être après la fusion de C2 (pièce visée versée).

Aucune issue proposée. Les mineurs écartés sont dans la PR.

## 4. Renvois

- PR #738 : périmètre, SHA par issue, escalades, mineurs écartés, résultats des audits légers ; bilans du journal en commentaires 8127318838 et 8130933722.
- Cases de C2 cochées avec leur SHA dans #705 et #736 ; critères des cinq issues cochés, sauf la suppression de `claude/regeneration-670` (#697).
- ADR annotés : 0006 (`4a68b187`), 0021 et 0024 (`0bc06daf`).
- Plan de C2 : `docs/revues/20261226-revue-version-4.0.0-2/architect-3-plan-de-correction.md` (§ 2, C2), modifié par `architect-4-plan-etendu.md` (§ 2.3, § 3, § 4), qui décrit aussi la branche suivante, **C2-1** `claude/filet-de-tests`.
- Handoff précédent : `130adebf`, entièrement repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- `architect` (routine) pour la consignation ; `audit` en effort `high` et `/code-review` pour la revue finale ; `regulatory` pour la seule phrase de « CONVENTION (B) », si `audit` ne suffit pas à trancher.
- `coder` pour les corrections de la revue finale, chacune relue sur son diff.
- « Sortir du brouillon » de `docs/agents/handoff.md`, avec `.claude/outils/controle_handoff.sh`.
