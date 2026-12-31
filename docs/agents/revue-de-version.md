# Revue de version

La revue de version est la relecture complète d'une version achevée, menée sur une branche de travail qui lui est réservée, avant tout cadrage de la version suivante. Elle réexamine les décisions structurantes prises pendant la version, quel qu'en soit l'auteur, relit le fond puis le code, et soumet chaque constat de version au mainteneur : la version suivante part d'une base propre. La règle est dans `CLAUDE.md`, « Sous-agents » ; la décision, dans l'ADR 0023. Ce document donne les étapes, ce que rend chaque agent et les trames. Repris du dépôt modèle, il est accordé aux règles de ce dépôt depuis le 23/12/2026 (#645) et se suit sans table de correspondance.

« Expert » y désigne `actuary` et `regulatory` : `actuary` est appelé par sa fiche `actuary-approfondi` ; `regulatory`, qui n'a pas de fiche `-approfondi`, par sa fiche avec l'effort de l'étape, toujours sur Opus.

Pour la version relue, elle tient lieu des revues périodiques d'`actuary` et d'`app-review`, et de celle de `regulatory` avant la remise (`CLAUDE.md`, « Revues périodiques »), parce que `regulatory` y rend la matrice moteur ↔ règlement (étape 4). Restent dues la relecture intégrale de `docwriter` et la revue de `regulatory` après toute correction de formule.

## Quand

| Situation | Conduite |
|---|---|
| La section « Versions » de `docs/feuille-de-route.md` est vide ou porte « sans objet » | Le projet ne procède pas par versions : ce document ne s'applique pas |
| La dernière branche d'une version est fusionnée | Le point d'étape d'`architect` note la version « achevée, revue à faire » et inscrit sa revue comme branche suivante ; la session la propose au mainteneur. La version suivante ne se cadre qu'après la clôture de celle-ci |
| Le mainteneur commande la revue de version | Étapes 1 à 9, dans l'ordre |
| Plus de dix défauts relevés, ou plus de dix corrections retenues | « Seuil », puis, si le mainteneur le décide, « Plan de correction » |
| Les branches d'un plan de correction sont fusionnées | Nouvelle revue de version, **ciblée**, depuis l'étape 1 (« Revue ciblée après un plan de correction ») |

Le point d'étape s'écrit dans la feuille de route là où il s'écrit toujours : au début de la branche qui s'ouvre, ou par un correctif rapide `docs:`.

## Réglages

| Étape | Agent | Modèle | Effort |
|---|---|---|---|
| 2. Inventaire | `coder-approfondi` | Opus | `high`, passé à l'appel |
| 2. Inventaire | `actuary-approfondi` | Opus | `high` (fiche) |
| 2. Inventaire | `regulatory` | Opus | `high`, passé à l'appel |
| 4. Relecture de fond | `actuary-approfondi`, `architect-approfondi` | Opus ; Fable si le mainteneur l'accepte (étape 3) | `xhigh`, passé à l'appel |
| 4. Relecture de fond | `regulatory` | Opus, jamais Fable | `xhigh`, passé à l'appel |
| 6 et 9. Corrections | `/code-review` sur le diff des corrections | — | — |
| 7. Audit de version | `audit` | Opus, jamais Fable | `xhigh`, passé à l'appel |
| 7. Interface | `app-review` | Opus (`model: "opus"`, passé à l'appel) | `high` (fiche) |

Les autres consultations de la branche (spécification et validation d'une correction, feuille de route, ADR, plan de correction) suivent `docs/agents/routage.md`. La règle vaut accord du mainteneur pour `coder-approfondi` en effort `high` à l'étape 2 ; cet emploi, les appels de `regulatory` en `high` et `xhigh` et la réponse sur Fable se notent d'une ligne dans la PR (`docs/agents/routage.md`, § 7 et § 10). Le brief d'un agent lui désigne ce document, l'étape, et `docs/revue-de-version.md`.

## Étapes

### 1. Ouvrir

Sur commande explicite du mainteneur. La branche `claude/revue-version-<N>` part de `main` (suffixe `-2`, `-3`… pour une nouvelle revue de la même version) et sa PR est ouverte en brouillon au premier commit : c'est la branche de travail (`CLAUDE.md`, « Git et GitHub »), à ceci près que son périmètre n'est pas fixé d'avance : ce sont les corrections que le mainteneur retient en séance. Chaque décision de séance vaut ajout exprès au périmètre, y compris au-delà de cinq numéros (ADR 0007, annotation du 23/12/2026).

Délimiter la version à partir de la section « Versions » de la feuille de route : SHA de départ (le même pour une nouvelle revue), tête de `main`, puis `git log --oneline <départ>..origin/main`, les PR fusionnées, les ADR ajoutés ou annotés (`git diff --stat <départ>..origin/main -- docs/adr`), les décisions de l'intervalle (feuille de route, § 4, lignes datées) et les issues fermées. Pour la première version, l'intervalle est tout l'historique de `main`, et un ADR hérité du modèle n'y entre que s'il a été modifié. Dans un clone superficiel, compléter d'abord l'historique (`git fetch --unshallow`). Si `main` est fusionnée dans la branche en cours de revue (correctif rapide), remesurer la tête et compléter la rubrique 1 : ce qu'elle apporte entre dans la revue.

Exporter dans un répertoire temporaire, hors du dépôt, les corps des PR fusionnées, **leurs commentaires (les handoffs y sont jusqu'à C1, PR #737)** et les issues fermées de la version : tous les agents n'ont pas accès à GitHub, et leur brief en donne le chemin. Depuis C2 (ADR 0025), les handoffs successifs se lisent dans l'historique du fichier (`git log -p <départ>..origin/main -- docs/handoff.md`) ; celui du 26/12/2026, versé puis retiré, s'y trouve aussi (`df9f434`). Pour une nouvelle revue de la même version, les relecteurs lisent d'abord l'état final du fichier de la revue précédente, versé dans `docs/revues/<aaaammjj>-revue-version-<N>/etat-final-revue-de-version.md` (étape 9), pour ne relever ni un défaut déjà infirmé ni une décision déjà tranchée. S'il manque, le dire au mainteneur.

Créer `docs/revue-de-version.md` selon sa trame, rubrique 1 remplie, le commiter (`docs:`) et ouvrir la PR ; `architect` écrit alors le point d'étape s'il ne l'est pas encore, et note la version « en revue (PR #n) » dans la feuille de route.

**Fait quand** la PR brouillon est ouverte, que la rubrique 1 du fichier donne le SHA de départ, la tête et les PR de la version, et que la feuille de route porte l'état « en revue ».

### 2. Inventorier les décisions structurantes

Les inventaires sont menés séparément, lancés dans le même message ; aucun agent n'écrit dans le dépôt.

- **`actuary-approfondi` et `regulatory`** recensent les décisions prises hors du code : ADR, feuille de route (§ 4), corps des PR fusionnées (visas, tableaux avant / après, lignes d'escalade) et leurs commentaires, dont les handoffs antérieurs à l'ADR 0025 (export de l'étape 1), handoffs en fichier (`git log -p <départ>..origin/main -- docs/handoff.md`), issues fermées, documentation de fond, `docs/exigences.md`, et les règles du projet, où s'écrivent les décisions d'architecture et d'organisation (`git diff <départ>..origin/main -- CLAUDE.md CONTEXT.md .claude docs/agents .github` ; pour la première version, le diff depuis le premier commit du projet : une règle héritée du modèle n'entre que si elle a été modifiée). Chacun lit les sources de son domaine ; la session répartit entre eux les sources communes, chacune confiée à un seul, qui y recense toutes les décisions quel qu'en soit le domaine.
- **`coder-approfondi`** recense les décisions inscrites dans le code et les tests : paramètres et valeurs par défaut, seuils et tolérances, choix d'algorithme ou de bibliothèque, formats de données et d'état, découpage en modules, cas écartés ou approchés, défauts connus codés en échec attendu, messages de commit qui justifient un choix. Mission de lecture seule.

Une décision est **structurante** quand elle engage une méthode, un résultat, un contrat entre modules, l'architecture ou l'organisation du travail, et qu'y revenir plus tard coûterait. L'inventaire recense, il ne juge pas : toute décision structurante y entre, évidente ou discutable, prise par un agent ou par le mainteneur.

Chaque agent rend la liste de ce qu'il a lu, et une ligne par décision : énoncé en une phrase ; auteur (mainteneur, agent nommé, inconnu) ; date, SHA ou PR ; endroit où elle est consignée (ADR, § 4 de la feuille de route, PR, issue, `fichier:ligne`) ou « nulle part » ; domaine (fond et expert concerné, architecture, organisation, code, interface) ; ce qu'elle engage.

La session principale réunit les listes dans la rubrique 2 du fichier : elle dédoublonne (une décision vue de plusieurs côtés fait une ligne citant toutes ses sources), numérote D-1, D-2…, garde tout, et attribue chaque décision à un relecteur : fond → l'expert concerné ; architecture et organisation → `architect` ; code → `audit`, et aussi l'expert quand la décision pèse sur un résultat (tolérance, seuil, valeur par défaut) ; interface → `app-review`.

**Fait quand** chaque source ci-dessus figure dans la liste de lecture d'un des agents et que chaque décision a son relecteur.

### 3. Arrêt : inventaire et modèle

Présenter l'inventaire au mainteneur (une phrase par décision, groupées par relecteur) et lui poser deux questions, avec l'outil de questions :

1. **Manque-t-il une décision ?** Celles qu'il ajoute entrent dans le fichier.
2. **Fable pour la relecture de fond ?** La session le propose à chaque revue de version, en disant qu'il est le plus approprié à cette relecture, qu'Opus reste le défaut, et que l'effort est `xhigh` dans les deux cas. La réponse vaut pour toute la relecture de fond de cette revue — consultations de l'étape 4, leurs relances, consultations complémentaires demandées en séance —, hors du plafond de trois consultations Fable par branche (`docs/agents/routage.md`, § 5.2).

**Fait quand** les deux réponses sont notées dans le fichier (rubrique 1) et dans la PR.

### 4. Relire le fond

Une consultation par relecteur, toutes lancées dans le même message, en effort `xhigh`, sur le modèle retenu à l'étape 3 :

- **chaque expert** lit en entier la théorie de la version dans son domaine (documentation de fond, `docs/exigences.md`, sources qui font foi, ADR de fond) et examine chaque décision qui lui est attribuée ;
- **`regulatory`** rend en plus la **matrice de conformité moteur ↔ règlement** (périmètre de contrôle de sa fiche, moteur compris) : c'est elle qui fonde la dispense de la revue d'avant remise ;
- **`architect-approfondi`** examine les décisions d'architecture et d'organisation, les ADR correspondants et les invariants de `CLAUDE.md`, « Architecture ». Il rend un rapport et n'écrit aucun fichier à cette étape.

Chaque relecteur rend ce que décrit « Ce que rend un relecteur ». Si le volume dépasse ce qu'une consultation lit en entier, la session découpe par thème (une consultation par thème, mêmes réglages) ; elle n'échantillonne pas. Un rapport incomplet appelle une relance ciblée (`docs/agents/routage.md`, § 5.1). La session reporte les constats dans la rubrique 3 du fichier, numérotés CV-1, CV-2…, les verdicts dans la rubrique 2, les défauts mineurs dans la rubrique 4. Un même défaut relevé par plusieurs relecteurs, ou deux avis contraires sur une même décision, font **un seul** constat de version, qui expose tous les avis et garde la nature et l'importance les plus fortes (défaut plutôt que décision à reconfirmer, haute plutôt que normale) : le mainteneur tranche en séance, sans consultation supplémentaire d'office.

**Fait quand** chaque décision attribuée à un expert ou à `architect` porte un verdict, et que chaque rapport liste ce qui a été lu.

### 5. Première séance

Présenter au mainteneur les constats de version de l'étape 4, selon « Présenter un constat de version ». Si l'audit complet a été reporté par la revue précédente, l'étape 7 précède cette séance, qui porte aussi sur ses constats (« Revue ciblée après un plan de correction »). Noter chaque décision dans le fichier dès qu'elle est prise, puis compter les défauts et les corrections retenues (« Seuil »).

**Fait quand** chaque constat de l'étape 4 porte la décision du mainteneur, datée.

### 6. Corriger le fond

Chaque correction retenue devient une issue (la décision prise en séance vaut accord pour la créer), ajoutée au périmètre de la PR par sa ligne `Closes #N`, puis suit le circuit qui lui correspond (`CLAUDE.md`, « Circuits types ») : audit léger sur son diff, tableau avant / après et visa si un résultat change. La décision prise en séance choisit la correction ; elle ne vise pas le tableau avant / après, qui n'existe qu'une fois la correction faite.

`/code-review` relit le diff de l'ensemble de ces corrections avant l'étape 7.

Cette étape porte sur tout ce qui n'est ni la documentation de fond ni un ADR : code, tests, règles du projet (`CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`), `docs/exigences.md`. La documentation de fond et les ADR attendent l'étape 9 (passage unique de `docwriter`, règle 9 ; `architect`) : d'ici là, la décision notée dans le fichier fait foi, et c'est elle que lit l'audit de version.

**Fait quand** chaque correction retenue à la première séance, hors documentation de fond et ADR, est commitée, relue par `/code-review`, batteries vertes, et que chaque correction remise à l'étape 9 a son issue.

### 7. Auditer la version

`audit` relit **tout le code et les tests de la version**, pas un diff, contre la **théorie arrêtée** : la documentation de fond, `docs/exigences.md` et les ADR de fond, modifiés par les décisions de la première séance notées dans le fichier, qui l'emportent là où la documentation n'est pas encore à jour (`docwriter` passe en fin de branche, règle 9). Il examine les décisions de l'inventaire qui lui sont attribuées, cherche les bugs, lance les batteries complètes et des scénarios adverses, et contrôle la reproductibilité. Il relit aussi le diff des corrections de l'étape 6 qui touchent les règles du projet ou `docs/exigences.md`. Si le volume dépasse ce qu'une consultation lit en entier, la session découpe par module, et ajoute une consultation sur les interfaces entre modules. `app-review`, sur Opus, relit l'interface en entier, dans le même message, avec les décisions d'interface de l'inventaire.

Avant l'appel, la session note dans la rubrique 5 du fichier la **tête auditée** (`git rev-parse --short HEAD`). Une question d'`audit` pour un expert lui est portée avant la seconde séance. Les constats entrent dans le fichier comme à l'étape 4.

**Fait quand** chaque décision attribuée à `audit` ou à `app-review` porte un verdict, que chaque rapport liste les fichiers lus et les vérifications exécutées, et que la tête auditée est notée.

### 8. Seconde séance

Comme l'étape 5, pour les constats de l'étape 7. Le décompte du seuil cumule les deux séances.

**Fait quand** chaque constat de l'étape 7 porte la décision du mainteneur, datée.

### 9. Corriger et clore

1. Corrections retenues à la seconde séance : comme à l'étape 6.
2. `docwriter`, en un passage, puis validation de son diff par `actuary-approfondi`, et par `regulatory` si une formule réglementaire est touchée (règle 9, y compris pour un texte fourni par `actuary` et pour la reprise de ses réserves).
3. `architect` reporte les décisions des deux séances dans la feuille de route (§ 4, une ligne datée par constat, `E-jj/mm (CV-n)`, sans numéro M), consigne par un ADR ou une ligne datée toute décision structurante confirmée que l'inventaire donnait consignée « nulle part », annote ou remplace les ADR des décisions renversées, et note la version « revue faite (PR #n), close à la fusion ». Ce qui est remis à plus tard devient une issue, créée avec l'accord du mainteneur.
4. Revue finale complète (règle 10) de **ce qui suit la tête auditée** : `git diff <tête auditée>..HEAD`, par `audit` en effort `high` et `/code-review`, et par `app-review` si l'interface a été corrigée depuis. Si les commits qui suivent la tête auditée ne touchent que `docs/revue-de-version.md`, `docs/feuille-de-route.md` et `docs/handoff.md`, l'audit de version en tient lieu.
5. Si la revue clôt la version : « Étiquette » (ci-dessous).
6. Verser l'état final du fichier dans `docs/revues/<aaaammjj>-revue-version-<N>/etat-final-revue-de-version.md`, avec les rapports des agents, **puis** le retirer (`git rm docs/revue-de-version.md`), commit `docs:`. La CI refuse une PR sortie du brouillon qui contient encore `docs/revue-de-version.md`.
7. Si le `.tex` a changé : commit du PDF seul (ADR 0008, skill `compiler-doc`). Puis « Sortir du brouillon » de `docs/agents/handoff.md`, dont le handoff de fin de branche, dernier commit : la sortie relance la CI, et la session ne rend la main qu'une fois ce second passage vert.

**Étiquette.** Elle suit la revue **qui clôt la version**, jamais avant (exception : `v4.0.0` ; ADR 0021, annotation du 24/12/2026). Dans cette revue, après la revue finale complète et ses corrections : numéro confirmé selon la règle de l'ADR 0023 (annotations du 24/12, du 27/12 et du 31/12/2026), code gelé, batterie sous Windows à ce SHA (deux conditions, un seul verdict du script : ADR 0006, annotations du 24/12/2026 et du 27/12/2026), puis, avant la sortie du brouillon, `git diff --quiet <SHA de la batterie> HEAD -- R app.R tests DESCRIPTION` rend 0 (sinon la batterie est à refaire). Au même gel, consultation de toutes les sources d'E11 (`docs/latex/CONVENTIONS.md`, § 5), relevé dans `docs/suivi-documentation/IV.md`, puis `\dateconsultation` déplacée par `docwriter` (exception de la règle 9 ; diff relu par `regulatory`), avant le PDF ; elle tient lieu de la veille due avant l'étiquette si elle couvre aussi les autres sources de `CLAUDE.md`. Le commit de fusion est la cible de l'étiquette ; la PR d'étiquette suit (ADR 0021). Une revue qui débouche sur un plan de correction ne clôt pas la version : ni gel, ni visite au poste, ni étiquette à sa fusion.

**Issue du gel.** Toute décision renvoyée au gel (numéro, message de l'étiquette, fin d'un contrôle) est reportée le jour même dans l'issue du gel de la version, comme critère daté : c'est elle que lit la session qui gèle (#750).

La fusion de la PR clôt la version, sauf si un plan de correction est décidé. Au point d'étape suivant, `architect` ajoute le SHA de fusion à la section « Versions » : c'est le SHA de départ de la version suivante.

## Ce que rend un relecteur

Vaut pour `actuary`, `regulatory`, `architect`, `audit` et `app-review`, aux étapes 4 et 7.

1. **Couverture** : ce qui a été lu (documents, sources, fichiers), et un verdict par décision attribuée : « confirmée », avec une ligne de justification, ou le renvoi à un constat de version.
2. **Constats de version**, chacun avec :
   - sa **nature** : **défaut** (quelque chose est faux : écart à la source, erreur de méthode, bug, contradiction entre code et documentation), de gravité bloquant ou majeur ; ou **décision à reconfirmer** (rien n'est faux, mais la décision est structurante et son choix n'allait pas de soi : une autre option sérieuse existait, ou le contexte a changé depuis) ;
   - son **importance**, que le relecteur classe : **haute** quand le mainteneur doit le traiter seul, à tête reposée (résultat final, verdict, validité de la version, retour en arrière coûteux), sinon **normale** ;
   - son objet (décision D-n, ou emplacement) ; ce qui est constaté, avec sa **preuve** (citation précise de la source, ou commande et sortie ; `fichier:ligne` pour le code) ; ce que cela change pour qui exploite la version ; deux à quatre solutions, dont « maintenir » pour une décision à reconfirmer ; l'avis du relecteur.
3. **Défauts mineurs** : ce qui ne change ni un résultat, ni une décision, ni l'usage de la version (coquille, nom trompeur, commentaire périmé), en liste, avec l'emplacement.

Chaque décision s'examine sur ses mérites : son auteur ne la protège pas, et une décision du mainteneur se conteste comme celle d'un agent. Une décision évidente et correcte se confirme en une ligne ; un constat de version est ce qui peut changer une décision, un résultat ou l'usage de la version. Un constat sans preuve n'est pas recevable.

## Présenter un constat de version

La session principale présente, le mainteneur décide. Chaque constat de version a **sa propre question** ; deux constats liés par une même cause restent deux questions, chacune signalant le lien.

- **Ordre et rythme** : les constats d'importance haute d'abord, **un par appel** de l'outil de questions ; puis ceux d'importance normale, par tours de quatre questions au plus ; enfin les défauts mineurs, en une seule question (les corriger sur la branche, en faire une issue pour le lot, ou les laisser).
- **Une question qui se suffit** : le mainteneur peut ne voir que la question. Elle dit en mots simples de quoi il s'agit et pourquoi c'est important ; chaque option est une solution, avec ce qu'elle change et ce qu'elle coûte ; l'option recommandée vient en premier.
- **Avant la séance**, la session vérifie que chaque constat porte sa preuve, et relance le relecteur sinon.

Trame d'un constat, dans cet ordre :

```
CV-n — <titre en une ligne, sans jargon>
De quoi il s'agit : deux ou trois phrases ; un exemple concret ou chiffré quand il existe.
Pourquoi c'est important : ce que cela change pour qui exploite la version.
Solutions : deux à quatre, chacune avec son effet et son coût ; « maintenir » pour une décision à reconfirmer.
Recommandation : celle de la session, motivée ; l'avis du relecteur s'il diffère.
```

Un terme technique s'explique à son premier emploi ; une décision se redit en mots plutôt que par son seul numéro.

## Suites d'un constat de version

| Décision du mainteneur | Suite |
|---|---|
| Corriger | Issue, puis circuit (étape 6 ou 9). Si le visa du tableau avant / après est refusé, le constat lui est présenté de nouveau |
| Défaut reconnu, correction remise à plus tard | Issue ; si le défaut est dans le code, test en échec attendu qui y renvoie (`CLAUDE.md`, « Commandes ») |
| Décision maintenue | Ligne datée au § 4 de la feuille de route (étape 9) |
| Décision renversée | Correction comme ci-dessus ; ADR annoté ou remplacé (étape 9) |
| Défaut infirmé : le relecteur s'est trompé | Noté dans le fichier ; ne compte pas pour le seuil |
| À instruire | Consultation complémentaire, puis nouvelle question sur le même constat |
| Défauts mineurs à corriger | Une seule issue pour le lot, par exception à l'ADR 0018 (décision du mainteneur en séance). Répartie entre plusieurs branches, elle y est citée en « Refs », ses cases cochées avec leur SHA avant la sortie du brouillon ; sa tranche ne compte pas comme un numéro au plan d'une branche ; la dernière branche porte la ligne de fermeture |
| Défauts mineurs laissés | Pas d'issue : une ligne chacun sous « Constats mineurs écartés (ADR 0018) » de la PR |

## Seuil

Le décompte porte sur les constats de version de nature **défaut** (bloquants et majeurs), cumulés sur les deux séances, qu'ils soient corrigés ou non ; les défauts infirmés, les décisions à reconfirmer et les défauts mineurs n'y entrent pas. Il **repart à zéro** à chaque revue de version, y compris celle qui suit un plan de correction. **Au-delà de dix** (valeur confirmée pour ce dépôt par le mainteneur le 23/12/2026, comme celle de l'alerte), la session propose au mainteneur un plan de correction, une fois la séance en cours terminée. Le mainteneur décide : s'il le refuse, la revue reprend à l'étape suivante, et la session ne le repropose que si la seconde séance ajoute des défauts.

**Alerte** : une décision renversée ne compte pas dans ce seuil, mais elle charge la branche comme un défaut à corriger. Quand les **corrections retenues** — défauts à corriger et décisions renversées, cumulés sur les deux séances — dépassent dix sans qu'un plan soit déjà proposé à la fin de cette séance, la session le signale au mainteneur à la fin de la séance et lui demande s'il veut un plan de correction. Rien n'est automatique ; s'il refuse, elle n'y revient que si la seconde séance ajoute des corrections.

## Plan de correction

1. `architect-approfondi` établit le plan à partir des constats et des décisions du mainteneur : une issue par correction retenue (comme à l'étape 6, la décision prise en séance vaut accord pour la créer), des branches de correction de trois à cinq issues, leur ordre, l'agent et le circuit de chaque tâche, et, en dernier, une nouvelle revue de version, ciblée.
2. Le mainteneur approuve le plan ; `architect` l'inscrit alors dans la feuille de route, la version passant à « en correction ». La première branche de correction qui touche `R/` relève `Version` dans `DESCRIPTION` (commit `repo:`) ; plusieurs états de `main` portent ensuite ce numéro, et seule l'étiquette désigne celui de la version. Si le numéro change en cours de correction, le message de l'étiquette dit qu'aucun état n'a été étiqueté sous l'ancien (ADR 0023, annotation du 24/12/2026).
3. La branche de revue se termine là : les corrections déjà commitées y restent, les autres partent dans le plan, et leurs lignes `Closes` sont retirées de la PR. Si le plan est décidé dès la première séance, les étapes 6 à 8 n'ont pas lieu, `audit` relisant dans la nouvelle revue (exception du mainteneur pour la seule seconde revue de la 4.0.0 : ADR 0023, annotation du 26/12/2026). L'audit complet n'est ainsi reporté qu'une fois : la nouvelle revue le mène avant sa première séance (« Revue ciblée après un plan de correction »). Puis étape 9, points 2 à 7 sauf le point 5 (« Étiquette »), l'état de la version restant « en correction » : au point 2, `docwriter` ne documente que les corrections déjà commitées, les corrections de documentation ou d'ADR encore à faire partent dans le plan avec les autres, et au point 3 `architect` reporte les décisions sans toucher aux ADR dont la correction part dans le plan ; sans tête auditée, la revue finale complète suit la règle 10 ordinaire, sur tout le diff de la branche. La version reste ouverte.
4. Les branches de correction fusionnées, la nouvelle revue de version s'ouvre à l'étape 1, sur commande du mainteneur.

### Revue ciblée après un plan de correction

Les étapes 1 à 9 s'appliquent, avec un périmètre réduit (ADR 0023, annotation du 23/12/2026) :

- **Base du diff** : le SHA de départ de la version ne change pas, mais le diff relu part du **commit de fusion de la revue précédente** : `git diff <fusion de la revue précédente>..origin/main`.
- **Inventaire** (étape 2) : les décisions prises pendant la correction, visas et ADR compris.
- **Relecture de fond** (étape 4) : ces décisions, les parties de la théorie modifiées et le diff des branches de correction ; la matrice de `regulatory` porte sur ce qui a changé, celle de la revue précédente valant pour le reste.
- **Audit** (étape 7) : le diff des branches de correction. **Exception, un seul report** (ADR 0023, annotation du 31/12/2026 ; confirmée par le mainteneur le même jour) : si l'étape 7 n'a pas été achevée dans la revue précédente, `audit` et `app-review` relisent tout le code, les tests et l'interface, **avant la première séance** :
  - ordre : étapes 4 et 7, lancées ensemble, puis 5, 6 et 9 ; la théorie arrêtée est celle des textes à la tête auditée ;
  - une seule séance (étape 5) porte sur les constats des étapes 4 et 7 ; l'étape 8 est sans objet ;
  - seuil et alerte se comptent une fois, à la fin de cette séance, constats de l'audit compris ;
  - `/code-review` relit les corrections de l'étape 6 avant l'étape 9, et la revue finale complète part de la tête auditée (étape 9, point 4) ;
  - si un plan est décidé à cette séance, les étapes 6 et 8 n'ont pas lieu ; l'étape 7 étant faite, la revue suivante n'audite que le diff.
- **Décompte** du seuil et de l'alerte : à zéro.

## Trame de `docs/revue-de-version.md`

Fichier temporaire, tenu par la session principale, qui porte la revue d'une session à l'autre : il est commité et poussé (`docs:`) à la fin de chaque étape et après chaque tour de questions d'une séance, une session cloud perdant ce qui n'est pas poussé. Ce qui dure va dans la feuille de route, les ADR, les issues et `docs/revues/` (étape 9).

```markdown
# Revue de version <N> — <branche> (ouverte le <date>)

> *Tenu par la session principale (IA).* Fichier temporaire, dont l'état final est versé dans `docs/revues/` avant son retrait (`docs/agents/revue-de-version.md`, étape 9).
>
> **Étape en cours** : <numéro et nom>. Une session qui reprend refait l'export de l'étape 1, qui est hors du dépôt.

## 1. Périmètre

Version <N> : de `<SHA de départ>` à `<tête de main>` ; PR fusionnées : #… Modèle de la relecture de fond : <Opus | Fable> (réponse du mainteneur du <date>).

## 2. Décisions structurantes

| N° | Décision | Auteur | Quand | Consignée | Domaine | Relecteur | Verdict |
|---|---|---|---|---|---|---|---|
| D-1 | | | | | | | confirmée / CV-n |

## 3. Constats de version

| N° | Séance | Relevé par | Nature et gravité | Importance | Objet | Décision du mainteneur (date) | Suite |
|---|---|---|---|---|---|---|---|
| CV-1 | | | | | | | issue, commit, ADR, ligne du § 4 |

Une fiche par constat, où la séance trouve tout ce qu'elle présente :

### CV-1 — <titre en une ligne>

- **Constat et preuve** :
- **Ce que cela change** :
- **Solutions** :
- **Avis du ou des relecteurs** :

## 4. Défauts mineurs

| Relevé par | Emplacement | Défaut | Suite décidée |
|---|---|---|---|

## 5. Audit de version

Tête auditée : `<SHA>` ; batteries : <résultat> ; défauts comptés pour le seuil : <n> ; corrections retenues, pour l'alerte : <n>.
```
