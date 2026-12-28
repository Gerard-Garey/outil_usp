---
status: accepted
date: 2026-12-27
---

# Le handoff est le fichier unique `docs/handoff.md`, dernier commit de la branche de travail, exigé à jour avant la sortie du brouillon

> *Rédigé par l'agent architect (IA), fiche `architect-approfondi`, sur `claude/preuves-et-etiquette` (PR #738).* Portage de l'ADR 0004 du dépôt modèle `Gerard-Garey/Modele_vibe_code` (5/12/2026, avec ses annotations du 5/12 et du 22/12/2026), lu au commit `227cf596`.

## Contexte

Jusqu'à C1 (PR #737), le handoff était un commentaire de la PR de la branche de travail. Un seul a été versé en fichier, `docs/handoff.md`, le 26/12/2026, faute de PR ouverte (PR #687, `df9f434`). La seconde revue de la 4.0.0 a relevé que ce fichier était déjà périmé dans `main` et contredisait trois textes ; le mainteneur en a fait un cas unique (CV-17), et le fichier a été retiré (`dcf21ca`, #703).

Le 27/12/2026, le mainteneur demande d'aligner ce dépôt sur le dépôt modèle, où le handoff est un fichier. La question lui a été posée en disant qu'elle renversait CV-17, avec :

- pour : un chemin fixe, versionné, lisible sans GitHub ;
- contre : un commit et un passage de CI de plus par handoff ; un fichier de `main` vite daté.

Aucune mesure n'appuie la décision.

## Décision

Arrêtée par le mainteneur le 27 décembre 2026, en session : « passer au fichier ». Elle remplace CV-17. Les étapes, la trame et les règles de rédaction sont dans `docs/agents/handoff.md`.

**Repris de l'ADR 0004 du modèle.** Le mainteneur a tranché le principe ; les points 1 à 7 viennent du modèle et n'ont pas été rediscutés ici un par un.

1. **Fichier** : `docs/handoff.md`, unique, réécrit en entier à chaque handoff, jamais supprimé. Il arrive dans `main` à la fusion ; les précédents se lisent dans l'historique git.
2. **Commit** : `docs:`, ne contenant que ce fichier, le dernier de la session, poussé ; la session en donne le SHA.
3. **Quand** : sur demande du mainteneur en cours de branche, une fois terminées les tâches autorisées ; d'office en fin de branche de travail.
4. **Verrou** : la PR ne sort du brouillon que si le commit du handoff est le dernier de la branche. Tout commit postérieur oblige à le réécrire, y compris après la sortie du brouillon.
5. **Contrôle** : `.claude/outils/controle_handoff.sh`, lancé par la session, qui en cite la sortie dans la PR. Pas de job de CI.
6. **Lecture** : sur demande, à la tête de la branche de travail, ou de sa PR sortie du brouillon et pas encore fusionnée ; sinon dans `main`. La session signale les commits faits depuis.
7. **Sans branche de travail ouverte**, la session demande où déposer le handoff et n'écrit rien. `/handoff` (plugin `mattpocock-skills`) vaut « rédige le handoff ».

**Écarts propres à ce dépôt**, fixés à la rédaction et confirmés par le mainteneur le 28 décembre 2026 :

8. **Ordre de fin de branche** : revue finale et ses corrections ; rapports versés dans `docs/revues/` ; commit du PDF seul si le `.tex` a changé (ADR 0008) ; en revue de version, `docs/revue-de-version.md` versé puis retiré ; **handoff en dernier**.
9. **Batteries** : elles ne sont pas relancées pour le handoff si `R/`, `app.R`, `tests/` et `DESCRIPTION` n'ont pas changé depuis l'état mesuré, dont le handoff cite le SHA. La liste des chemins à comparer est tenue dans `docs/agents/handoff.md`, qui fait foi.
10. **Branches sans handoff** : correctif rapide, PR d'étiquette (ADR 0021), `claude/regeneration-<issue>`, `claude/sauvegarde-<issue>`. Le corps de la PR en tient lieu, s'il y en a une.
11. **Période GPT non visée** : `main-GPT`, les branches `gpt/…` et les branches de Claude propres à la période gardent leurs règles (ADR 0012).

## Options écartées

- **Garder le commentaire de PR** (CV-17) : ni commit ni CI en plus, et un état daté par nature. Écarté par le mainteneur pour l'alignement sur le modèle. Le commentaire demande un accès à GitHub et la recherche du dernier en date.
- **Fichier retiré après lecture** (forme de CV-17) : il ne serait plus à un chemin fixe, et `main` n'aurait pas de handoff entre deux branches.
- **Les deux formes à la fois** : deux états à tenir d'accord.
- Les autres options (un fichier par branche, handoff joint au dernier commit de tâche, job de CI, lecture à chaque démarrage) sont écartées dans l'ADR 0004 du modèle, dont les raisons sont reprises sans nouvel examen.

## Conséquences

- **Fichiers** : `CLAUDE.md` (« Git et GitHub »), `docs/agents/handoff.md` et `.claude/outils/controle_handoff.sh` (nouveaux, le script étant celui du modèle), `docs/agents/revue-de-version.md` (étapes 1, 2 et 9), modèle de PR (case « Handoff à jour »), `CONTEXT.md` (« Handoff »). `docs/handoff.md` est créé en cours de C2 (`130adebf`), première application.
- **Effet sur les résultats** : aucun.
- **Coût** : la CI filtre sur tous les fichiers de la PR (`ci.yml`, job « Fichiers modifiés »). Sur une branche qui touche `R/` ou `tests/`, le commit du handoff relance donc les batteries en CI, puis la sortie du brouillon les relance encore. Un push annule aussi la CI en cours sur le commit précédent.
- **Fichier de `main` daté** : risque accepté. Un handoff de fin de branche est écrit avant la fusion et ne la décrit pas ; la lecture commence par la liste des commits qui l'ont suivi.
- **Rapport aux autres ADR** :
  - ADR 0023 : annoté le même jour (écarts 1 à 3 de CV-33, point 2 de l'annotation du 26/12/2026) ;
  - ADR 0008 : inchangé ; « juste avant la sortie du brouillon » se lit « avant le handoff de fin de branche » ;
  - ADR 0010 : inchangé ; le handoff est écrit par la session et n'est pas de la documentation de fond (règle 9).
- **Ce que l'ADR ne règle pas** :
  - un fait survenu après la fusion, sans branche ouverte (le cas de la PR #687) : la question revient au mainteneur (point 7) ;
  - le verrou repose sur la session : ni la CI ni la protection de `main` ne l'imposent ;
  - le script contrôle la forme du commit, non l'exactitude du handoff.

Issues : aucune dédiée ; Refs #703.
