---
status: accepted
date: 2026-11-25
---

# L'étiquette annotée d'un jalon est posée par le workflow `etiquettes.yml`, à la fusion d'une PR courte qui verse son message ; c'est le seul workflow du dépôt qui écrit, et il n'écrit que des étiquettes

> *Rédigé par l'agent architect (IA), fiche `architect-approfondi` (ADR d'organisation : jugement, `docs/agents/routage.md`, § 3 ; modèle annoncé par l'environnement de la consultation : `claude-opus-5-5`), le 25/11/2026, soixante-quinzième point d'étape, partie 2, sur la branche de travail `claude/creneau-a3` (tête `2ddca5a`, `main` `c105f62`). Rédigé sur la décision Q-75-2 (a) du mainteneur du 25/11/2026 (`docs/feuille-de-route.md`, § 4, E-25/11 (Q-75)). **Statut : accepté le 25/11/2026** (rubrique « Acceptation » ; d'abord proposé, question Q-75-7). Aucun fichier de code, de test, de workflow ni de documentation LaTeX n'est modifié par cette proposition.*

## Contexte

**Ce qu'est une étiquette de jalon.** Un jalon de la phase S (Q-63-11 (a)) désigne un état de `main` employable pour un calcul du dossier : `Version` relevée, batterie sous Windows acceptée au critère de l'ADR 0006 (annotation du 14/11/2026), étiquette annotée. L'étiquette est ce qu'un relecteur trouve en clonant le dépôt : un nom (`v<Version>`, Q-67-2 (a)), un commit (la fusion du jalon) et un message qui cite le SHA de la batterie, les md5 de `R/engine.R` et de `R/charger_moteur.R`, le PDF, `\dateconsultation`, la dernière régénération de chaque cas et les limites connues.

**Règle écrite jusqu'ici.** Elle tient dans deux décisions de point d'étape, non dans un ADR :
- **Q-54-4 (a)**, 08/11/2026 : étiquette annotée posée « par le mainteneur, ou par la session sur son ordre exprès » sur l'état remis ;
- **Q-67-2 (a)**, 18/11/2026 : nom `v<Version>`, étiquette annotée (`git tag -a`), sur le commit de fusion du jalon, message de l'étape d'étiquette ; JS2 et JS3 suivent le même schéma.

`v2.1.0` (→ `abc6ff1`) et `v3.0.0` (→ `c013568`) ont été posées ainsi, par une session locale sur ordre du mainteneur (*vérifié*, `git cat-file -p` : tagger `Claude <noreply@anthropic.com>`, fuseau +0100).

**Ce qui s'est passé à l'étape 12 de JS2** (25/11/2026 ; `docs/feuille-de-route.md`, § 4, E-25/11 (JS2, 11-12), et § 6, bilan de JS2, écart (4)) :
1. la session cloud n'a pas pu pousser `v3.1.0` : refus du classificateur de l'environnement, puis du proxy git (HTTP 403) après l'autorisation du mainteneur ; le proxy n'admet que la branche assignée de la session ;
2. sur instruction du mainteneur : issue #621, puis correctif rapide PR #622 (commit `repo:` `94f5220`), qui ajoute `.github/workflows/etiquettes.yml` et `.github/etiquettes/v3.1.0.txt` ;
3. fusion par le mainteneur (`c105f62`, 22:04:27 UTC) ; exécution « Étiquettes annotées » 45710044766 `success` ; `v3.1.0` (objet `5f1605d`) → `3dae8bb`, message identique au fichier (*vérifié*, `git cat-file -p v3.1.0`) ; essai accepté par le mainteneur.

**Ce que fait le workflow** (*vérifié*, lecture de `.github/workflows/etiquettes.yml` à `c105f62`) :
- déclencheur : `push` sur `main` qui touche `.github/etiquettes/*.txt`, donc une fusion, que seul le mainteneur fait (ADR 0007, point 6) ;
- `permissions: contents: write` ; `concurrency` sans annulation ; `ubuntu-22.04`, cinq minutes au plus ; `actions/checkout` épinglée par SHA (`11d5960…`, v4.4.0), historique complet ;
- pour chaque fichier : nom `vX.Y.Z` exigé ; ligne 1 « `cible <SHA de 40 caractères>` », ligne 2 vide, sinon échec ; étiquette déjà présente sur `origin` : laissée telle quelle, jamais déplacée ni réécrite ; cible qui n'est pas un ancêtre de `main` : échec ; sinon `git tag -a <nom> <cible> -F <message>` (message : lignes 3 et suivantes), puis `git push origin refs/tags/<nom>` ; aucune branche n'est poussée ;
- identité de l'auteur de l'étiquette : `git config user.name "Claude"`, `user.email "noreply@anthropic.com"`, posée par le job.

**Pourquoi un ADR** (Q-75-2 (a)). C'est le **premier workflow du dépôt en `contents: write`** : `ci.yml`, `mots-cles-fermeture.yml`, `pdf-invariant.yml` et `references.yml` sont en `contents: read` (*vérifié*, `grep -n 'contents:' .github/workflows/*.yml`). La procédure d'un acte qui désigne l'état du dossier ne doit pas se lire dans un journal de 8 700 lignes. Enfin, le principe 2 de l'ADR 0010 (« aucune écriture dans l'historique ni dans l'état partagé du projet par un workflow ») pourrait être lu, à tort, comme interdisant ce workflow.

## Décision

### 1. Procédure ordinaire

1. **Préalables inchangés** (Q-67-8 (a)) : jalon fusionné ; batterie sous Windows acceptée ; aucune issue urgente ouverte (ADR 0018, § 5.1). Si l'un manque, aucune PR d'étiquette n'est ouverte.
2. **PR d'étiquette** : après la fusion du jalon (son commit de fusion, cible de l'étiquette, est inconnu avant), la session ouvre sur ordre du mainteneur une branche courte partie de `main`, `claude/etiquette-v<Version>`. Un seul commit `repo:` y ajoute `.github/etiquettes/v<Version>.txt` :
   - ligne 1 : `cible <SHA complet du commit de fusion du jalon>` ;
   - ligne 2 : vide ;
   - lignes suivantes : le message prévu par l'étape d'étiquette de la fiche du jalon (contenu de Q-67-2 (a), complété par les fiches JS1 et JS2).

   La PR remplit les trois conditions du **correctif rapide** (ADR 0007, point 3) : références identiques, un seul domaine (`repo:`), aucun `.tex`. Elle n'en demande pas d'issue propre : le commit et le corps de la PR renvoient à la PR du jalon, sans ligne `Closes` ni mot-clé de fermeture (Q-45-12).
3. **Relecture** : le mainteneur relit le message dans la PR. C'est la seule relecture : une fois posée, l'étiquette n'est plus réécrite.
4. **Pose** : à la fusion par le mainteneur, le workflow pose l'étiquette. La session vérifie ensuite :
   - l'exécution « Étiquettes annotées » (`success`) ;
   - `git ls-remote --tags origin` ;
   - `git cat-file -p v<Version>` : objet de type `tag`, cible attendue, message identique au fichier.

   Elle consigne au § 6 de la feuille de route le numéro de PR, le commit de fusion, l'exécution et l'objet.
5. **Le fichier reste versionné et n'est plus modifié.** Il trace le message exact. Une erreur relevée après la pose ne se corrige ni dans le fichier ni par un déplacement de l'étiquette. Elle se consigne au § 6, et dans le message de l'étiquette suivante si elle touche le dossier.

### 2. Voie de repli

`git tag -a` puis `git push` de l'étiquette, par le mainteneur, ou par une session **locale** sur son ordre exprès (cas de `v2.1.0` et `v3.0.0`). Le message est alors le contenu d'un fichier `.github/etiquettes/v<Version>.txt` déjà relu en PR, ou versé par une PR d'étiquette juste après la pose. Dans ce second cas, le workflow constate l'étiquette présente et la laisse telle quelle. Une session cloud ne pousse jamais d'étiquette (#621).

### 3. Garde-fous du workflow, à conserver

Toute modification de `etiquettes.yml` passe par une PR fusionnée par le mainteneur, et garde au moins :
- le déclencheur limité à `main` et à `.github/etiquettes/*.txt` ;
- le nom `vX.Y.Z` ;
- le format strict de l'en-tête ;
- la cible ancêtre de `main` ;
- l'interdiction de déplacer ou de réécrire une étiquette existante ;
- le seul `push` de `refs/tags/<nom>` ;
- l'action `checkout` épinglée par SHA.

Le job n'appelle aucun script de `tests/` ni de `R/`, ne lit pas `tests/reference/` et ne publie aucun artefact.

### 4. Auteur déclaré et acteur réel

L'étiquette porte le tagger `Claude <noreply@anthropic.com>` : c'est la configuration du job, non une identification. L'acteur réel est le jeton `GITHUB_TOKEN` de l'exécution. La responsabilité de l'acte est celle du mainteneur, qui fusionne la PR d'étiquette. La trace de l'acte comprend trois pièces : le commit de fusion de la PR d'étiquette, l'exécution du workflow (numéro au § 6), et l'objet étiquette.

### 5. `contents: write` et principe 2 de l'ADR 0010

Le principe 2 de l'ADR 0010 vise les **workflows d'agents** de `.claude/workflows/` : des séquences d'agents lancées par le mainteneur dans une session, qui laissent un arbre de travail et des rapports. Il ne vise pas GitHub Actions. Le présent ADR le précise et borne l'exception côté GitHub Actions :
- `etiquettes.yml` est le **seul** workflow du dépôt en `contents: write` ;
- il n'écrit que des étiquettes ; il ne pousse aucune branche, ne commite pas, ne touche ni `tests/reference/` ni aucune issue ;
- les autres workflows du dépôt restent en `contents: read`. Accorder un droit d'écriture à un autre workflow demande un ADR, ou une annotation du présent ADR.

`references.yml` produit les références comme artefact. Un commit de la session les fait entrer (ADR 0011) : la règle est inchangée.

### 6. Décisions antérieures annotées

- **Q-54-4 (a)** (08/11/2026) : « posée par le mainteneur, ou par la session sur son ordre exprès » se lit désormais ainsi : posée par le workflow à la fusion, par le mainteneur, d'une PR d'étiquette (§ 1) ; à défaut, voie de repli (§ 2).
- **Q-67-2 (a)** (18/11/2026) : inchangée sur le nom (`v<Version>`), la nature (annotée) et la cible (commit de fusion du jalon). Le `git tag -a` en local devient la voie de repli.

### 7. Effet sur les jalons suivants

- **JS3** (et tout jalon court, Q-75-5 (a)) : l'étape d'étiquette de la fiche suit le § 1. La fiche nomme la voie de repli (§ 2), ce qu'aurait dû faire l'étape 12 de JS2 (§ 6 de la feuille de route, bilan de JS2, leçon (ii)).
- La faisabilité de l'acte se vérifie à l'ouverture du jalon : workflow présent sur `main` et dernière exécution `success`.
- Le gel d'un jalon ne couvre pas `.github/etiquettes/` : la PR d'étiquette vient après la fusion et ne touche ni `R/`, ni `app.R`, ni `DESCRIPTION`, ni `tests/`.

## Options écartées

- **Note seule** (§ 4 de la feuille de route, ou annotation de l'ADR 0007) : aucune décision existante ne porte la procédure d'étiquette hors des fiches de jalon. Un droit d'écriture accordé à la CI doit se trouver dans `docs/adr/` (Q-75-2, option (b)).
- **Retirer le workflow** (`v3.1.0` restant en place) : JS3 dépendrait de nouveau du poste ou du `git tag` du mainteneur, la session cloud ne pouvant pas pousser d'étiquette (#621). Gardé comme retour arrière possible (« Conséquences »).
- **Garder le workflow sans trace** : contraire à la traçabilité exigée pour le dossier.
- **Déclenchement manuel (`workflow_dispatch`)** avec nom et cible en paramètres : le message ne serait ni relu en PR ni versionné. Le déclencheur par fusion lie l'acte au geste du mainteneur.
- **Étiquette posée sur la tête de la PR d'étiquette** : elle désignerait un état qui contient le fichier de message, non le jalon. La cible reste le commit de fusion du jalon (Q-67-2 (a)).
- **Jeton personnel** au lieu du `GITHUB_TOKEN` : un secret de plus à garder et un acteur nommé à la place du mainteneur ; sans gain.

## Conséquences

- **Feuille de route** : les fiches de jalon (JS3, jalon court éventuel après A3) écrivent leur étape d'étiquette selon le § 1, avec la voie de repli du § 2.
- **`CLAUDE.md`** : aucune modification par le présent ADR. *Proposition*, sur instruction du mainteneur seulement (Q-75-8) : une ligne sous « Git et GitHub », commit `claude:`, par exemple : « **Étiquette de jalon** : fichier `.github/etiquettes/v<Version>.txt` par une PR courte (`repo:`) après la fusion du jalon, posée par le workflow `etiquettes.yml` à la fusion (ADR 0021) ; une session cloud ne pousse jamais d'étiquette. »
- **Sécurité** : le droit `contents: write` du jeton couvre aussi les branches. La borne tient au code du workflow et à sa relecture en PR, non à la permission elle-même. La protection de `main` côté GitHub n'est pas lue ici (*non vérifié*).
- **Retour arrière** : sur décision du mainteneur, retrait de `etiquettes.yml` par une PR courte. Les étiquettes posées et les fichiers de message restent. Le présent ADR passe alors `superseded`, ou reçoit une annotation datée, et Q-54-4 (a) reprend sa lecture d'origine.

## Renvois

- Issue #621 ; PR #622 (`94f5220`, fusion `c105f62`) ; exécution 45710044766 ; étiquette `v3.1.0` (objet `5f1605d`).
- `docs/feuille-de-route.md` : § 4, E-08/11 (54e point) (Q-54-4), E-18/11 (Q-67) (Q-67-2, Q-67-8), E-25/11 (JS2, 11-12), E-25/11 (Q-75) ; § 5, soixante-quinzième point (Q-75-2, Q-75-7, Q-75-8) ; § 6, lignes #619 et #622, bilan de JS2.
- ADR 0006 (critère de la batterie), ADR 0007 (points 3 et 6), ADR 0010 (principe 2), ADR 0011 (références par la CI), ADR 0018 (§ 5.1, issue urgente).

## Acceptation

**Accepté** par le mainteneur le 25/11/2026, tel que proposé, sans amendement (**Q-75-7 (a)**, `docs/feuille-de-route.md`, § 4, E-25/11 (Q-75, suite) ; consigné par l'agent architect (IA), routine, étape 1 du créneau A3, sur `claude/creneau-a3`). Le statut `accepted` est porté par un commit `docs:` d'A3, hors du circuit de #620. L'étape d'étiquette du jalon court éventuel après A3 et celle de JS3 suivent les § 1 et 2.

**Q-75-8 (a)** : la ligne de `CLAUDE.md` proposée sous « Conséquences » est décidée, sous « Git et GitHub » ; posée par la session principale par le commit `claude:` `9fd81f5` d'A3.

## Annotation du 27/11/2026 — une seule étiquette, à la fin de la phase ; `v3.1.1` abandonnée

> *Rédigée par l'agent architect (IA), sur décision du mainteneur du 27/11/2026 (`docs/feuille-de-route.md`, § 4, E-27/11 (étiquettes)) ; texte proposé par l'agent et accepté tel quel par le mainteneur le 27/11 ; écrite sur la branche de travail `claude/mesures-t8` (PR brouillon #629), tête `56670bf`.*

1. Plus d'étiquette intermédiaire. La seule étiquette à venir est celle de JS3, posée une fois toutes les issues traitées, selon les § 1 et 2. Au § 7, la mention « tout jalon court (Q-75-5 (a)) » ne s'applique plus.
2. `v3.1.1` : la PR #628 est fusionnée (`9f9efc2`), mais l'exécution 45975575165 échoue. Le push de l'étiquette est refusé (workflow `ci.yml`, permission `workflows` absente ; cause à établir par #630). L'étiquette est abandonnée et n'a jamais été posée.
3. Dérogation au § 1, point 5 : le fichier d'une étiquette jamais posée puis abandonnée est retiré (`7180bd5`), faute de quoi le workflow la retenterait. Son message reste lisible à `ac205aa`. Une étiquette posée garde son fichier, inchangé.
4. La procédure de l'étiquette finale, et toute vérification préalable sur `.github/workflows/`, sera écrite par une annotation faite avec #630 (S11, cinquième numéro, Q-S9-4 (a)).

## Annotation du 29/11/2026 — procédure de l'étiquette finale : garde des workflows dans `etiquettes.yml`, repli ordinaire, règle d'ordre (#630)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi` (ADR d'organisation : jugement, `docs/agents/routage.md`, § 3 ; modèle annoncé par l'environnement de la consultation : `claude-opus-5-5`), le 29/11/2026, étape 1 (a) de S11, sur la branche de travail `claude/references-et-cloture` (PR brouillon #633, tête `9470a6a`, `main` `b8e79d4`). Rédigée sur la décision Q-80-7 (a) du mainteneur du 29/11/2026 (`docs/feuille-de-route.md`, § 4, E-29/11 (ouverture de S11)). **Statut : acceptée le 29/11/2026** par le mainteneur, telle que proposée, sans amendement (réponse par questionnaire à la session principale ; critère de l'étape 1 de S11 ; d'abord proposée). Aucun fichier de code, de test ni de workflow n'est modifié par cette annotation.*

**Origine.** L'annotation du 27/11/2026 (point 4) renvoie à #630 la procédure de l'étiquette finale. Les faits sont ceux de #630. `v3.1.1` (PR #628, fusion `9f9efc2`, cible `b084e13`) n'a pas été posée : l'exécution 45975575165 a créé l'étiquette dans le job, puis GitHub a refusé le push (« refusing to allow a GitHub App to create or update workflow `.github/workflows/ci.yml` without `workflows` permission »). Entre la cible et la fusion, `ci.yml` avait changé : trois commits `repo:` de #561, fusionnés par S8 (*vérifié*, `git log --oneline b084e13..9f9efc2 -- .github/workflows/`). Le mainteneur retient la piste (a) de #630, repli ordinaire avec détection (Q-80-7 (a)). Le jeton dédié n'est pas retenu : l'option « Jeton personnel » reste écartée (« Options écartées »). La contrainte d'ordre seule n'est pas retenue non plus, car rien ne la contrôle ; elle est gardée en complément de la garde (point 5).

1. **Garde des workflows.** Avant `git tag -a`, `etiquettes.yml` compare `.github/workflows/` de la cible et du commit de `main` qui a déclenché l'exécution. Toute différence (fichier ajouté, retiré ou modifié) fait échouer l'exécution, sans étiquette créée ni poussée. Le message nomme les fichiers en écart et renvoie au § 2 du présent ADR.
   - La garde échoue aussi, jamais en silence, si la comparaison ne peut pas être faite : ligne `cible` absente ou mal formée, SHA introuvable dans le dépôt, aucun fichier sous `.github/workflows/` d'un côté ou de l'autre, erreur de `git`.
   - Elle ne s'applique qu'à une étiquette absente d'`origin` : le contrôle d'existence la précède. Une étiquette déjà posée reste ainsi « laissée telle quelle » sans faire échouer l'exécution. C'est le cas de `v3.1.0`, dont le fichier reste versionné et dont la cible `3dae8bb` diffère aujourd'hui de `main` sur `ci.yml` et `etiquettes.yml` (*vérifié*, `git diff --stat 3dae8bb 9470a6a -- .github/workflows/`).
   - La garde est plus stricte que l'hypothèse du point 7 : elle aurait aussi refusé `v3.1.0`, dont la cible ne différait de `main` que par l'absence d'`etiquettes.yml`. Ce prix est accepté : la garde ne repose sur aucune lecture des règles internes de GitHub.
   - Elle s'ajoute aux garde-fous du § 3, avec sa place après le contrôle d'existence ; elle n'en remplace aucun.

2. **Vérification préalable.** Avant d'ouvrir la PR d'étiquette (§ 1, point 2), puis de nouveau juste avant d'en demander la fusion, la session exécute :

   ```
   git fetch origin main
   git diff --stat <cible> origin/main -- .github/workflows/
   ```

   La sortie attendue est vide ; la session la colle, avec l'heure, dans le corps de la PR d'étiquette. Si la sortie n'est pas vide, la PR d'étiquette est ouverte pour la seule relecture du message et n'est fusionnée qu'après la pose par la voie de repli (point 4) ; le workflow trouve alors l'étiquette présente et la laisse telle quelle (§ 2, second cas).

3. **Procédure de l'étiquette finale** (JS3), dans l'ordre :
   1. préalables du § 1, point 1 ; la présente annotation acceptée et la garde fusionnée sur `main` (S11) ;
   2. fusion de JS3 par le mainteneur ; son commit de fusion est la cible (Q-67-2 (a)) ;
   3. vérification préalable (point 2) : sortie vide ;
   4. PR d'étiquette selon le § 1, point 2, sans autre changement ; relecture du message par le mainteneur ; vérification préalable refaite ;
   5. fusion de la PR d'étiquette par le mainteneur, aussitôt ; exécution « Étiquettes annotées » : la garde passe, l'étiquette est posée ;
   6. vérifications du § 1, point 4 ; consignation au § 6 de la feuille de route (PR, commit de fusion, exécution, objet).

4. **Échec de la garde : voie de repli du § 2.** L'exécution est rouge et rien n'est posé ; le fichier de message, relu et fusionné, est sur `main`.
   - Le mainteneur, ou une session locale sur son ordre exprès, pose l'étiquette sur la cible avec ce message (lignes 3 et suivantes du fichier), puis la pousse (§ 2). Une session cloud ne pousse jamais d'étiquette (#621).
   - Le fichier reste versionné et inchangé. À toute exécution suivante, l'étiquette est trouvée présente, avant la garde, et laissée telle quelle.
   - Si le mainteneur renonce à l'étiquette, le fichier est retiré, comme celui de `v3.1.1` (annotation du 27/11/2026, point 3) ; sinon chaque exécution suivante échouerait à la même garde.
   - La cible ne change pas : une PR d'étiquette qui viserait un autre commit que la fusion du jalon n'est pas une voie de repli.
   - Le push local passe par les identifiants git du mainteneur, non par `GITHUB_TOKEN`. Si l'hypothèse du point 7 vaut aussi pour eux, il leur faut le droit `workflow` (*non vérifié* ; `v2.1.0` et `v3.0.0` ont été poussées en local sans incident consigné).

5. **Règle d'ordre**, reportée dans la fiche JS3 de la feuille de route. La cible d'une étiquette est postérieure à toute modification de `.github/workflows/` sur `main`, et aucune PR qui touche `.github/workflows/` ne fusionne entre la cible et la PR d'étiquette. Pour JS3 : S11, qui modifie `etiquettes.yml`, fusionne avant JS3 ; la PR d'étiquette fusionne juste après JS3. La règle évite l'échec ; la garde le rend visible et sans dommage s'il survient malgré elle.

6. **Faisabilité à l'ouverture du jalon (§ 7), complétée.** À « workflow présent sur `main`, dernière exécution `success` » s'ajoutent : la garde présente dans `etiquettes.yml`, et aucune PR touchant `.github/workflows/` prévue entre la fusion du jalon et celle de la PR d'étiquette. La fusion de S11 ne déclenche pas `etiquettes.yml`, que seuls les fichiers `.github/etiquettes/*.txt` déclenchent. La garde ne s'exécutera donc sur `main` qu'à la PR d'étiquette de JS3 ; elle est éprouvée avant par le test de `tests/` (« Conséquences »).

7. **Cause de l'échec de `v3.1.1` : hypothèse non infirmée, rendue sans effet par la garde.**
   - Hypothèse de #630 : GitHub traite la création d'une référence dont les fichiers de workflow diffèrent de ceux de `main` comme une création ou une mise à jour de workflow, ce qui exige la permission `workflows`, que `GITHUB_TOKEN` ne peut pas recevoir.
   - Elle est compatible avec les deux exécutions observées (`v3.1.0` posée, `v3.1.1` refusée), sans être prouvée. Aucun essai n'a été fait : il faudrait pousser une étiquette d'essai, acte d'écriture sur le dépôt sans gain pour le dossier.
   - La garde n'autorise le push que si les workflows de la cible et de `main` sont identiques : la condition supposée de l'échec ne peut plus se produire.
   - Ce statut remplace le critère « cause confirmée, ou infirmée avec la vraie cause » de #630 (Q-80-7 (a)).
   - Si la garde passe et que le push est néanmoins refusé, l'hypothèse est infirmée : voie de repli (point 4), incident consigné au § 6 de la feuille de route, issue nouvelle (ADR 0018).

8. **Fichier de message : § 1, point 5, tel qu'annoté.** Le fichier d'une étiquette posée, par le workflow ou par la voie de repli, reste versionné et n'est plus modifié. Celui d'une étiquette jamais posée puis abandonnée est retiré (annotation du 27/11/2026, point 3). L'en-tête d'`etiquettes.yml` (« Le fichier reste versionné : il trace le message exact de l'étiquette ») est accordé à cette règle et décrit la garde ; c'est le commit `repo:` de la garde qui le modifie.

**Conséquences.**
- `etiquettes.yml` : garde posée par un commit `repo:` de S11 (étape 1 (b), `coder`, circuit 3). Sa logique est dans un script de `.github/scripts/` appelé par le job, comme `controle_mots_cles_fermeture.sh` pour `mots-cles-fermeture.yml`, afin d'être testable hors du workflow. Le § 3 (« aucun script de `tests/` ni de `R/` ») est respecté.
- `tests/` : un test unitaire exécute la garde sur des dépôts git temporaires (workflows identiques, différents, comparaison vide, entrée invalide) dans la batterie unitaire de la CI.
- Feuille de route : la fiche JS3 porte la procédure (point 3) et la règle d'ordre (point 5).
- Aucune permission ni aucun jeton ne changent : `etiquettes.yml` reste le seul workflow en `contents: write` (§ 5).
- Aucun résultat ni aucune référence ne sont touchés.

**Renvois.** #630 ; PR #628 (fusion `9f9efc2`) ; exécution 45975575165 ; #621 ; #561 (S8) ; `docs/feuille-de-route.md` : § 3, fiche « Branche S11 », étape 1 ; § 4, E-27/11 (étiquettes) et E-29/11 (ouverture de S11) ; § 5, quatre-vingtième point (Q-80-7) ; § 6, incident de `v3.1.1`.

## Annotation du 24/12/2026 — étiquette de version, posée après la revue ; toute la pose dans un script testé ; écart de `v4.0.0` (CV-4, CV-25, CV-26 ; #655, #657)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur la branche de travail `claude/etiquettes-et-batterie` (PR brouillon #681), en application des décisions du mainteneur du 23/12/2026 (`docs/feuille-de-route.md`, § 4, E-23/12 (CV-4), (CV-25), (CV-26), (plan, 3) et (plan, approbation)). Le texte qui précède n'est pas réécrit.*

**1. Quand : après la revue de la version, jamais avant.** L'étiquette `v<Version>` désigne le commit de fusion de la revue **qui clôt la version** (`CONTEXT.md`, « Version » ; ADR 0023). `v4.0.0`, posée le 01/12/2026 avant l'adoption de la revue de version, est la seule exception parmi les versions relues. En conséquence, dans ce qui précède :

| Passage | Lecture depuis le 23/12/2026 |
|---|---|
| « jalon », « fusion du jalon », « fiche du jalon » (titre, § 1, § 6, § 7) | la revue qui clôt la version, sa fusion, l'issue ou la fiche qui porte l'étiquette ; plus aucun jalon n'est prévu (m-74) |
| § 7, JS3 et jalons courts | sans objet |
| annotation du 27/11, point 1 (« la seule étiquette à venir est celle de JS3 ») | levée : l'étiquette suivante est celle de la version corrigée (#678) |
| annotation du 29/11, points 3, 5 et 6 (JS3, S11) | même procédure et même règle d'ordre, la cible étant la fusion de la revue qui clôt la version |

**2. Pose : `.github/scripts/poser_etiquettes.sh`** (#655). Le job ne fait plus que le `checkout` et l'appel de ce script, qui appelle `garde_etiquette.sh`. Pour chaque fichier, dans l'ordre :
1. nom `vX.Y.Z` ;
2. en-tête (ligne `cible`, ligne vide) ;
3. étiquette déjà sur `origin` : laissée telle quelle, sans autre contrôle ;
4. message non vide ;
5. cible ancêtre de `main` ;
6. workflows de la cible et de `main` identiques (annotation du 29/11, point 1) ;
7. `Version` de `DESCRIPTION` à la cible égale au nom sans « v » ;
8. étiquette créée avec `--cleanup=verbatim`, puis relue dans l'objet : cible, nom, et message comparé au fichier octet à octet ;
9. push de `refs/tags/<nom>` seul.

Le premier échec arrête tout : l'étiquette en cause n'est pas poussée, et sa copie locale est retirée.

**3. Garde-fous ajoutés à ceux du § 3**, à conserver comme eux :
- message non vide ;
- `Version` à la cible égale au nom ;
- message et cible relus dans l'objet **avant** le push ;
- aucun fichier d'étiquette : échec, non succès ;
- erreur de lecture d'`origin` (`git ls-remote`) : échec, jamais lue comme « étiquette absente ».

La règle du § 3 (modification par une PR fusionnée par le mainteneur) s'étend à `poser_etiquettes.sh` et à `garde_etiquette.sh`, qui portent désormais ces garde-fous. `tests/unitaires/test_garde_etiquettes.R` pose réellement une étiquette sur un dépôt temporaire et exécute les cas de refus.

**4. Auteur (§ 4).** L'identité `Claude <noreply@anthropic.com>` est posée par le script, dans l'environnement de `git tag`, et non plus par la configuration du job. Le reste du § 4 est inchangé.

**5. Préalables de la PR d'étiquette**, en plus du § 1, point 1, et de la comparaison des workflows (annotation du 29/11, point 2) :
- la revue fusionnée est celle qui clôt la version ; une revue qui débouche sur un plan de correction ne donne pas d'étiquette ;
- `git show <cible>:DESCRIPTION | grep '^Version:'` rend le numéro du nom de fichier ; la session colle la sortie dans la PR.

Un numéro faux à la cible ne se corrige pas dans la PR d'étiquette : la question revient au mainteneur.

**6. Voie de repli (§ 2) : commandes.** `git tag -a` seul retire du message toute ligne qui commence par « # » : `--cleanup=verbatim` est obligatoire. Le script ne sert pas ici, puisqu'il refuse les mêmes cas. Sous Git Bash, dans le dépôt, le bloc se colle en entier après avoir rempli sa deuxième ligne (SHA complet) :

> **[27/12/2026 : BLOC REMPLACÉ, NE PLUS LE COLLER.** Il peut pousser l'étiquette malgré un contrôle en échec (CV-3, #690). Employer `bash .github/scripts/poser_etiquette_repli.sh v<Version> <SHA complet>` ; voir l'annotation du 27/12/2026, en fin d'ADR. Le texte ci-dessous n'est gardé que pour la trace.**]**

```
(
  nom=v<Version> cible=<cible>
  set -euo pipefail
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  trap 'echo "ARRET, rien de pousse : $BASH_COMMAND" >&2' ERR
  git fetch origin main
  git merge-base --is-ancestor "$cible" origin/main
  git show "$cible:DESCRIPTION" > "$tmp/description"
  grep -Fqx "Version: ${nom#v}" "$tmp/description"
  git show "origin/main:.github/etiquettes/$nom.txt" > "$tmp/fichier"
  test "$(head -n 1 "$tmp/fichier")" = "cible $cible"
  test -z "$(sed -n 2p "$tmp/fichier")"
  tail -n +3 "$tmp/fichier" > "$tmp/message"
  grep -q '[^[:space:]]' "$tmp/message"
  git tag -a "$nom" "$cible" --cleanup=verbatim -F "$tmp/message"
  trap 'echo "ARRET, rien de pousse : $BASH_COMMAND" >&2; git tag -d "$nom"' ERR
  test "$(git cat-file -t "refs/tags/$nom")" = tag
  test "$(git rev-parse "refs/tags/$nom^{commit}")" = "$cible"
  git cat-file tag "refs/tags/$nom" > "$tmp/objet"
  sed '1,/^$/d' "$tmp/objet" > "$tmp/relu"
  test -s "$tmp/relu"
  cmp "$tmp/message" "$tmp/relu"
  git push origin "refs/tags/$nom"
  echo "$nom posee sur $cible"
)
```

Le push n'a lieu que si toutes les lignes qui le précèdent ont réussi, et l'étiquette n'est posée que si la dernière ligne s'affiche. *[27/12/2026 : **faux** ; voir l'annotation du 27/12/2026, point 1.]* À tout arrêt, la commande en cause est nommée et l'étiquette locale créée par le bloc est retirée ; une étiquette locale antérieure n'est pas touchée. Si le fichier de message n'est pas encore sur `main` (§ 2, second cas), la ligne `git show "origin/main:…"` est remplacée par une copie du fichier qui sera versé, à l'identique. La comparaison de l'objet au fichier vaut aussi pour la vérification du § 1, point 4, après une pose par le workflow.

**7. Écart de `v4.0.0` (PF-4 ; CV-26).** L'étiquette posée (objet `ed82a12`, cible `e25dc06`, PR #640) **reste telle quelle** (§ 1, point 5). Son message diffère du fichier par une seule ligne, retirée par le nettoyage par défaut de `git tag` parce qu'elle commence par « # » :

```
#463 : dernière veille le 30/11 (commentaire 7273080167), aucune date
```

L'étiquette garde la suite, « parue ; fermée par la fusion de la PR #639. », sans son début (*vérifié* le 24/12/2026, `git cat-file tag v4.0.0` comparé au fichier). Aucune information de résultat n'est perdue. **Fait foi `.github/etiquettes/v4.0.0.txt` sur `main`**, absent de l'état étiqueté parce que versé après lui. `v3.1.0`, dont le message n'a pas de ligne en « # », est identique à son fichier (*vérifié*).

Le message de la prochaine étiquette (#678) porte :
- l'erratum : la ligne ci-dessus ;
- le motif du numéro majeur 4.0.0, absent du message : un appel valable sous 3.1.1 est refusé (segment de l'annexe XIV-1 sans `activite_perequation`), de même qu'un objet antérieur relu par `.engine_trace_sigma()` (Q-82-3 ; ADR 0022).

**Effet sur les résultats** : aucun.

**Renvois.** #655, #657, #678 ; `docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`, fiches CV-4, CV-25, CV-26 et mineur m-74 ; `docs/feuille-de-route.md`, § 4, E-01/12 (fin de JS3), § 6, ligne #640, § 8.

## Annotation du 27/12/2026 — voie de repli : un script testé remplace le bloc à coller (CV-3 ; #690)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur la branche de travail `claude/preuves-et-etiquette` (PR brouillon #738), en application de la décision du mainteneur du 26/12/2026 (`docs/feuille-de-route.md`, § 4, E-26/12 (CV-3)). Le texte qui précède n'est pas réécrit ; deux renvois datés sont posés au point 6 de l'annotation du 24/12/2026.*

**1. Ce qui était faux.** Le point 6 affirmait : « Le push n'a lieu que si toutes les lignes qui le précèdent ont réussi, et l'étiquette n'est posée que si la dernière ligne s'affiche. » Le bloc ne s'arrêtait que par `set -e`, que bash ignore dans certains contextes, par exemple à gauche de `&&`. Mesuré le 26/12/2026 sur un dépôt temporaire : deux contrôles en échec, deux messages « ARRET, rien de pousse », puis l'étiquette poussée et « posee sur … », code 0 (`docs/revues/20261226-revue-version-4.0.0-2/architect-2-relecture-architecture.md`, T-1). Aucune étiquette du dépôt n'a été posée par ce bloc : la dernière, `v4.0.0`, lui est antérieure.

**2. Ce qui le remplace : `.github/scripts/poser_etiquette_repli.sh`** (commit `b97e8daf`).

```
bash .github/scripts/poser_etiquette_repli.sh v<Version> <SHA complet> [<fichier>]
```

- `<fichier>` ne sert que dans le second cas du § 2 : fichier de message pas encore sur `main`, donné par une copie à l'identique de celui qui sera versé.
- L'étiquette n'est tenue pour posée que si le code de sortie est 0 et la dernière ligne est `v<Version> posée sur <SHA>`. Au code 5, un push interrompu a pu aboutir : vérifier par `git ls-remote --tags origin`.
- Partout où le présent ADR décrit la voie de repli (§ 2 ; annotation du 29/11/2026, point 4), les commandes `git tag -a` et `git push` se lisent désormais comme l'appel de ce script. Qui peut poser ne change pas : le mainteneur, ou une session locale sur son ordre exprès, jamais une session cloud.

**3. Ce qu'il contrôle.** Les contrôles du bloc sont repris, chacun avec son arrêt explicite. S'y ajoutent notamment :
- le refus d'être chargé par `source` ;
- le refus d'une copie locale quand le fichier est déjà sur `main` d'origine, qui fait foi ;
- la lecture de `main` par son nom complet, `refs/remotes/origin/main`, qu'une étiquette ou une branche locale nommée « origin/main » ne peut pas masquer ;
- `--no-follow-tags` au push, pour qu'aucune autre étiquette ne parte.

Il ne compare pas les workflows de la cible et de `main` : leur écart est un motif de repli.

**4. Preuve et limite.** `tests/unitaires/test_garde_etiquettes.R` pose sur une origine temporaire et exécute les refus, y compris à gauche de `&&`, puis les rejoue sur une copie du script privée de `set -e` (174 assertions sur 174 pour le fichier, *vérifié* sous Linux le 27/12/2026). **Sous Git Bash, où il doit servir : *non vérifié*.**

**5. Règle du § 3 étendue.** La modification par une PR fusionnée par le mainteneur vaut aussi pour `poser_etiquette_repli.sh`, pour le motif déjà retenu le 24/12/2026 (point 3) : il porte les mêmes garde-fous (nom, en-tête, cible ancêtre de `main`, `Version`, message, relecture avant le push, seul push de `refs/tags/<nom>`, aucune étiquette déplacée ni réécrite), hors la comparaison des workflows.

**Effet sur les résultats** : aucun.

**Renvois.** #690, #678 ; `docs/feuille-de-route.md`, § 4, E-26/12 (CV-3).
