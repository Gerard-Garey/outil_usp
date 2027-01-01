---
status: accepted
date: 2026-12-22
---

# Revue de version : toute version achevée est relue en entier, fond puis code, et ses décisions structurantes réexaminées, avant le cadrage de la version suivante

> **Repris de l'ADR 0005 du dépôt modèle (PR #13)**, `Gerard-Garey/Modele_vibe_code`, le 23/12/2026, sur instruction du mainteneur. Le texte est celui du modèle ; seuls les numéros d'ADR et de décision sont adaptés (0001 → 0013, dont la décision 4 → 3 ; 0002 → 0015 ; 0005 → 0023). La date de l'en-tête, 22/12/2026, est celle de la décision dans le dépôt modèle ; l'ADR est entré ici le 23/12/2026 (`db9cf75`). « Session de rédaction », « entretien » et « branche `claude/revue-de-version` » sont ceux du dépôt modèle.
>
> **Correspondances dans ce dépôt**, ici et dans `docs/agents/revue-de-version.md` *[23/12/2026, #645 : la procédure est accordée à ce dépôt et se lit désormais sans cette table, qui ne sert plus qu'au présent ADR]* :
> - « expert » : `actuary` (`actuary-approfondi`) et `regulatory`, qui n'a pas de fiche `-approfondi` : sa fiche est appelée avec l'effort de l'étape, sur Opus (ADR 0013, décision 1 ; ADR 0015) ;
> - `docs/handoff.md`, `docs/agents/handoff.md` et l'ADR 0004 du modèle n'existent pas ici : handoff en commentaire de PR, sortie du brouillon selon `CLAUDE.md`, « Git et GitHub ». À l'étape 1, l'export comprend donc les commentaires des PR de la version ; à l'étape 9, si le `.tex` a changé, le commit de PDF de fin de branche (ADR 0008) précède la sortie du brouillon ;
> - la feuille de route tient ses branches au § 3, ses décisions au § 4 et ses versions au § 8.

## Contexte

Un projet de long terme n'enchaîne pas une centaine de branches sans atteindre un jalon exploitable : il procède par versions, la première étant déjà exploitable sur un périmètre restreint. Tous les projets ne le font pas. Jusqu'ici, une version achevée était suivie directement du cadrage de la suivante.

Les relectures existantes portent sur une branche (audit léger, revue finale complète : règle 10 de `CLAUDE.md`) ou précèdent une livraison (« Revues périodiques »). Aucune ne remet en cause les choix faits pendant la version, par les agents ou par le mainteneur : « parfois le mainteneur a pu faire un choix sans y réfléchir pleinement, il faut donc le rechallenger ». Le mainteneur veut intercaler une relecture complète, « pour partir d'une version propre ». Elle « ne doit pas être énorme » : beaucoup de constats signalent un travail mal fait, qui appelle un plan de correction, puis une nouvelle revue.

Aucune mesure n'appuie la décision : elle vient de la pratique du mainteneur dans les projets dérivés du modèle. Seul le mécanisme a été regardé, dans la session de rédaction :

- `claude --version` → `2.1.356 (Claude Code)` ;
- le schéma de l'outil `Agent` y déclare le paramètre `effort` avec les valeurs `low`, `medium`, `high`, `xhigh`, `max` ;
- sonde, appel de la fiche `audit` avec `effort: "xhigh"` : appel accepté, l'agent a rendu la main normalement ; le journal local (`.claude/journal-agents.jsonl`, hook `SubagentStop`) relève le modèle servi `claude-opus-5-6` ; l'effort appliqué n'y est pas observable.

## Décision

Arrêtée par le mainteneur le 22 décembre 2026, en entretien (vingt questions, skill `grilling`, puis confirmation d'un résumé), puis par deux questions complémentaires posées le même jour, après la rédaction d'une première version de cet ADR (portée du point 7 ; point 23), et par quatre questions de dernière minute, le même jour, après la sortie du brouillon de la PR #13 du dépôt modèle (points 24 à 26 ; correction de la définition de l'audit de version, dans la fiche `audit` et `CONTEXT.md`).

**Cadre**

1. **Nom** : « revue de version », menée sur une branche « de revue de version ».
2. **Déclaration** : la feuille de route gagne une section « Versions ». Vide ou « sans objet », la règle ne s'applique pas.
3. **Lancement** : `architect` inscrit la revue au point d'étape qui suit la dernière branche de la version ; la session ne l'ouvre que sur commande explicite du mainteneur. Aucun cadrage de la version suivante d'ici là.
4. **Constat de version** : terme nouveau du glossaire, pour chaque point que la revue soumet au mainteneur par sa propre question (point 15), de nature « défaut » (bloquant ou majeur) ou « décision à reconfirmer ». Le « constat » des audits de branche garde sa définition.

**Relecteurs et réglages**

5. **Inventaire** des décisions structurantes, par `expert-approfondi` en effort `high` (sa fiche) et par `coder-approfondi`, sur Opus, en effort `high`. La règle vaut accord permanent du mainteneur pour ce second réglage.
6. **Relecture de fond**, en effort `xhigh` : les experts pour le fond, `architect-approfondi` pour les décisions d'architecture et d'organisation, aux mêmes règles. La documentation de fond y est lue comme la théorie de la version.
7. **Fable** : proposé par la session à chaque revue de version, après l'inventaire ; le mainteneur décide. La question annonce l'effort `xhigh`. Une seule réponse vaut pour toute la relecture de fond de la revue (consultations des experts et d'`architect`, leurs relances, compléments que le mainteneur demande en séance), hors du plafond de trois consultations Fable par branche. Les autres consultations de la branche (spécification et validation d'une correction, ADR, feuille de route, plan de correction) suivent `docs/agents/routage.md`, plafond compris.
8. **Audit de version** : `audit` relit le code et les tests, et leur concordance avec la documentation, en effort `xhigh`, sur Opus, jamais sur Fable.
9. **Interface** : `app-review` la relit en entier si le projet en a une, avec le réglage de sa fiche (Sonnet, effort `high`).
10. **`docwriter`** ne relit pas : il applique les corrections.

**Séquence**

11. **Deux séances** : le mainteneur tranche d'abord les constats des experts et d'`architect` ; `audit` relit ensuite le code contre la théorie arrêtée ; une seconde séance porte sur ses constats.
12. **Corriger, puis auditer** : les corrections de fond décidées en première séance sont réalisées avant l'audit de version, qui voit l'état final.
13. **Corrections sur la branche de revue** quand elles sont peu nombreuses ; sa fusion clôt la version.
14. **Revue finale complète** (règle 10) : sur cette branche, elle porte sur ce qui suit l'audit de version ; sans correction après lui, il en tient lieu.

**Séances**

15. **Une question par constat de version**, jamais de regroupement : un constat à la fois pour les plus importants, des tours de quatre au plus pour les autres.
16. **Importance** (haute ou normale) classée par le relecteur.
17. **Défauts mineurs** : hors des constats de version, dans une liste à part, avec une seule question en fin de séance (les corriger sur la branche, en faire des issues, les laisser).

**Seuil**

18. **Plus de dix défauts** (bloquants et majeurs), cumulés sur les deux séances, appellent un plan de correction, puis une nouvelle revue de version. Les décisions à reconfirmer et les défauts mineurs ne comptent pas. Valeur de départ, que chaque projet adapte.
19. **Seuil atteint dès la première séance** : `audit` ne relit pas ; il relira dans la nouvelle revue.

**Traces et forme**

20. **Fichier temporaire** `docs/revue-de-version.md`, commité sur la branche (inventaire, constats, décisions), retiré par un commit avant le handoff de fin de branche. Ce qui dure va dans la feuille de route (M-n), les ADR et les issues.
21. **Clôture** notée dans la seule feuille de route : version close, PR, SHA de fusion.
22. **Forme** : le présent ADR, une règle courte dans `CLAUDE.md`, le détail dans `docs/agents/revue-de-version.md`. Pas de workflow.

**Désaccord entre relecteurs**

23. **Avis contraires de deux relecteurs** sur une même décision : portés en séance, dans un seul constat de version qui expose les deux avis. Le mainteneur tranche, ou répond « à instruire » ; aucune consultation Fable ne part sans lui. Dérogation à l'ADR 0013, limitée à la revue de version.

**Précisions de dernière minute**

24. **Documentation de fond corrigée en fin de branche** : une correction de documentation de fond décidée en première séance attend le passage unique de `docwriter` (règle 9, inchangée). Entre-temps, l'audit de version lit la décision notée dans le fichier. Cela précise le point 12 : `audit` voit l'état final du code, et la décision tient lieu du texte non encore corrigé. Ce texte, écrit après l'audit, est relu par la revue finale complète (point 14).
25. **Plan de correction refusé** : il n'est reproposé que si la seconde séance ajoute des défauts.
26. **Alerte sur les corrections retenues** : quand les défauts à corriger et les décisions renversées, ensemble, dépassent dix, la session le signale au mainteneur à la fin de la séance et lui demande s'il veut un plan de correction. Rien n'est automatique, et les décisions renversées ne comptent toujours pas dans le seuil du point 18. Valeur de départ, que chaque projet adapte.

**Mise en œuvre choisie par la session, non soumise au mainteneur** (modifiable sans rouvrir les points 1 à 26) :

- a. les inventaires sont menés séparément, puis réunis sans tri par la session, qui attribue chaque décision à un relecteur ;
- b. chaque correction retenue devient une issue ; la décision prise en séance vaut accord pour la créer ;
- c. la branche se nomme `claude/revue-version-<N>`, suffixée `-2`, `-3`… pour une nouvelle revue de la même version, dont le SHA de départ ne change pas ;
- d. une étape de CI n'admet `docs/revue-de-version.md` que sur une PR en brouillon (`CLAUDE.md`, principe 7 des workflows : tout contrôle mécanique est un script) ;
- e. au seuil, la session propose le plan de correction et le mainteneur décide ;
- f. la nouvelle revue qui suit un plan de correction est complète ;
- g. décompte du seuil (point 18) : un défaut relevé par plusieurs relecteurs compte une fois ; un défaut infirmé en séance ne compte pas ; un défaut reconnu compte, corrigé ou non ;
- h. une décision structurante confirmée, mais que l'inventaire donnait consignée « nulle part », est consignée à la clôture (ADR ou M-n) ;
- i. pour la version relue, la revue de version tient lieu de la revue de fond d'`expert` et de la relecture intégrale d'`app-review` avant livraison (`CLAUDE.md`, « Revues périodiques ») ; celle de `docwriter` reste due, puisqu'il ne relit pas ici (point 10) ;
- j. le point d'étape s'écrit dans la feuille de route au début de la branche qui s'ouvre, ou par un correctif rapide `docs:` ;
- k. à l'étape 6, toutes les autres corrections (code, tests, `docs/exigences.md`, règles du projet : `CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`) précèdent l'audit de version ; celles des ADR attendent l'étape 9, comme la documentation de fond (point 24), et `audit` lit de même la décision notée ;
- l. un constat réuni (défaut relevé par plusieurs relecteurs, ou avis contraires) garde la nature et l'importance les plus fortes données par les relecteurs ;
- m. une nouvelle revue de la même version reçoit le fichier de la revue précédente, relu dans l'historique git, pour ne pas relever de nouveau un défaut infirmé ni une décision déjà tranchée ;
- n. l'inventaire lit aussi les règles du projet (`CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`), où s'écrivent les décisions d'architecture et d'organisation. Pour la première version d'un projet créé depuis le modèle, il en prend le diff depuis le premier commit du projet : une règle héritée du modèle, comme un ADR hérité, n'y entre que si elle a été modifiée, pour que la revue reste mesurée ;
- o. alerte (point 26) : refusée à la première séance, elle ne revient après la seconde que si celle-ci ajoute des corrections retenues ; un plan décidé dès la première séance, après le seuil ou après l'alerte, suspend les étapes 6 à 8 (extension du point 19 à l'alerte, que le mainteneur n'a pas tranchée ; ligne ajoutée par la session).

## Options écartées

Les raisons sont celles affichées ou données pendant l'entretien ; « sans raison consignée » quand aucune n'a été notée. « Recommandée » signale une option que la session recommandait et que le mainteneur a écartée.

- **Nom** (point 1) : « branche finale », terme d'origine du mainteneur, trop proche de « revue finale complète » ; « relecture de version », sans raison consignée.
- **Glossaire** (point 4) : élargir « constat », ou deux termes sans terme commun : sans raison consignée.
- **Déclaration** (point 2) : passage À ADAPTER de `CLAUDE.md`, ou règle applicable à tout projet : sans raison consignée. Tous les projets ne procèdent pas par versions (contexte).
- **Ouverture d'office** de la revue (point 3) : elle coûte cher.
- **Experts seuls, ou architecture hors de la revue** (point 6) : aucun agent compétent ne contesterait les décisions d'architecture et d'organisation.
- **Périmètre** (points 9 et 10) : experts et `audit` seulement, ou `app-review` et `docwriter` tous deux relecteurs : sans raison consignée. La documentation de fond est déjà lue par les experts et par `audit`.
- **Une question sur Fable expert par expert** (point 7) : sans raison consignée.
- **Accord sur Fable étendu à toute la branche de revue** (point 7) : plus simple à retenir, mais nettement plus coûteux en Fable.
- **Fable instruit d'abord tout désaccord entre relecteurs**, comme le prévoit l'ADR 0013 (point 23) : une consultation Fable partirait sans le mainteneur, même s'il a choisi Opus pour la relecture ; elle compterait dans le plafond de trois par branche.
- **`coder-approfondi` en `medium`** à l'inventaire, sa fiche (point 5) : recommandée, écartée sans raison consignée.
- **`app-review` en `xhigh`, ou sur Opus en `xhigh`** (point 9) : sans raison consignée.
- **Une seule séance à la fin**, `audit` signalant les points de théorie contestés (point 11) : recommandée, écartée sans raison consignée.
- **Audit d'abord, toutes les corrections ensuite** (point 12) : `audit` ne verrait pas l'état final.
- **Toute correction sur des branches suivantes** (point 13) : sans raison consignée.
- **Relire tout le diff une seconde fois** en revue finale (point 14) : sans raison consignée ; l'audit de version vient de lire tout le code.
- **Rythme** (point 15) : un constat à la fois pour tous (recommandée), ou tours de quatre pour tous : remplacés par la réponse rédigée par le mainteneur, sans raison consignée.
- **Importance** (point 16) : critère fixe — défaut bloquant, résultat final, verdict, ADR, invariant — (recommandée), ou jugement de la session : écartés sans raison consignée.
- **Défauts mineurs** (point 17) : un constat chacun, ou correction d'office sans question : sans raison consignée.
- **Seuil** (point 18) : seuil sur les corrections retenues, au-delà d'une branche de travail (recommandée), jugement du mainteneur seul, ou cinq défauts : écartés sans raison consignée. Dix constats de toutes natures : une décision à reconfirmer est un produit normal de la revue.
- **`docwriter` avant l'audit de version**, avec un second passage en fin de branche si besoin (point 24) : ce serait une exception nouvelle à la règle 9.
- **Plan refusé** (point 25) : ne plus le reproposer, ou le reproposer toujours : sans raison consignée.
- **Décisions renversées** (point 26) : aucune règle, à revoir après la première revue réelle (recommandée), ou les faire compter dans le seuil : écartées sans raison consignée.
- **Audit malgré le seuil**, pour nourrir le plan (point 19) : le code va beaucoup changer.
- **Fichier jamais commité** (point 20) : une session cloud perd tout fichier non commité. **Fichier conservé dans `main`** comme procès-verbal : sans raison consignée.
- **Clôture** (point 21) : feuille de route et tag `vN` posé par le mainteneur (recommandée), ou tag posé par la session : écartés sans raison consignée.
- **Un workflow en plus** (point 22) : les séances et la question sur Fable sont des échanges avec le mainteneur.

## Rapport aux ADR acceptés

- **ADR 0013, décision 2** (« Fable en `high` ; `xhigh` ou `max` sur accord ») : complété. La réponse du mainteneur au point 7 est cet accord, donné une fois pour toute la relecture de fond ; c'est pourquoi la question annonce l'effort `xhigh`. S'y ajoute un usage que l'ADR 0013 ne prévoyait pas : la fiche `-approfondi` sur Opus en `xhigh`.
- **ADR 0013, décision 2**, cas du désaccord entre agents (« Fable instruit, le mainteneur tranche ») : **dérogation**, décidée par le mainteneur (point 23) et limitée à la revue de version. Il tranche toujours, mais Fable n'instruit plus d'office : la séance lui porte aussitôt les deux avis, et il peut demander une instruction. La règle vaut aux deux séances, quelle qu'ait été sa réponse sur Fable.
- **ADR 0013, décision 3** (au-delà de trois consultations Fable par branche, accord du mainteneur) : complété. L'accord est donné une fois pour la relecture de fond, et ces consultations n'entament pas le plafond de la branche.
- **ADR 0015, décision 3** (`audit` en `high` pour la revue finale complète) : complété. L'audit de version est une profondeur nouvelle, en `xhigh` ; la revue finale complète garde l'effort `high`, seule son étendue change sur une branche de revue de version (point 14).
- **ADR 0015, décision 2** (`coder-approfondi` hors circuits 1 et 2, et en `high`, avec l'accord du mainteneur « au cas par cas ») : **dérogation**, limitée à l'inventaire. Le point 5 y substitue un accord permanent ; la ligne de trace dans la PR reste due.
- **ADR 0004 du dépôt modèle** (sans équivalent ici), point 7 (sortie du brouillon une fois la CI verte, puis main rendue) : complété. La session attend en plus le passage de CI que relance la sortie du brouillon. Le reste est inchangé. Le retrait du fichier temporaire précède le commit du handoff, qui reste le dernier de la branche.

## Conséquences

- Fichiers :
  - `docs/agents/revue-de-version.md` (nouveau) : étapes, réglages, seuil, trames ;
  - `CLAUDE.md` : paragraphe « Revue de version », « Revues périodiques », règle 10, paragraphe sur le routage (exception au désaccord entre agents), paragraphe sur le modèle et l'effort des agents de réalisation et de vérification, puce de la feuille de route ;
  - `docs/agents/handoff.md`, « Sortir du brouillon », étape 5 : l'événement `ready_for_review` ajouté à la CI la relance à la sortie du brouillon ; la session attend ce second passage vert avant de rendre la main. Vaut pour toute branche de travail, pas seulement pour une revue de version ;
  - `docs/agents/routage.md` : § 1, § 2, § 3, § 4.1, § 5.2, § 5.3, § 9, § 10 ;
  - fiches `expert`, `architect`, `audit`, `coder`, `app-review`, et fiches `-approfondi` régénérées ;
  - `README.md`, `.github/pull_request_template.md`, `.github/workflows/ci.yml` ;
  - `docs/feuille-de-route.md` : section « Versions » ;
  - `CONTEXT.md` : termes de la revue de version ;
  - ADR 0013 et 0015 : annotation datée (ADR 0004 du dépôt modèle : sans équivalent ici).
- Effet sur les résultats : aucun par l'ADR lui-même. Une revue de version peut en changer : tableau avant / après et visa restent dus, la décision prise en séance choisissant la correction sans viser le tableau.
- Une branche de revue de version fait exception au périmètre fermé d'avance (`CLAUDE.md`, « Git et GitHub ») : son périmètre se constitue en séance.
- Ce que l'ADR ne règle pas :
  - **procédure jamais exécutée** sur un projet : le seuil, le découpage des séances et les réglages sont des valeurs de départ, à revoir après la première revue réelle ;
  - **coût d'une relecture `xhigh` de toute une version** : rien ne le borne en tokens. Les 80 tours des fiches `-approfondi` bornent les tours seulement, et `audit` n'a pas de `maxTurns` ; les seuls freins sont la commande explicite du mainteneur (point 3) et l'arrêt au seuil (point 19) ;
  - **effort effectif non observable** au journal (`docs/agents/routage.md`, § 7) : seul le modèle servi l'est. Fable en `xhigh` n'a pas été essayé ;
  - **décisions renversées en grand nombre** : l'alerte du point 26 les signale, sans rien imposer. Si le mainteneur ne veut pas de plan, la branche de revue peut rester lourde. La valeur de dix n'a pas été éprouvée ;
  - **indépendance limitée des relecteurs** : `architect` et `expert` réexaminent des décisions que les mêmes fiches ont pu prendre ou rédiger, sur les mêmes modèles. Le contexte est neuf, les angles morts sont peut-être communs (hypothèse, non mesurée) ;
  - **projets déjà créés depuis le modèle** : la règle ne les atteint pas ; leur alignement se fait à la main, hors de ce dépôt.

Issues : aucune (branche `claude/revue-de-version` du dépôt modèle, ouverte sur instruction du mainteneur).

---

## Annotation du 23 décembre 2026 — la procédure accordée à ce dépôt : revue ciblée après un plan, réglages, sept écarts (CV-3, CV-33, CV-36, CV-38, #645)

Décisions du mainteneur du 23/12/2026 : première séance de la revue de version 4.0.0, puis approbation du plan de correction (`docs/feuille-de-route.md`, § 4, E-23/12 (CV-3), (CV-33), (CV-36), (CV-38), (mineurs), (réponse à l'alerte), (plan, 3), (plan, 7) et (plan, approbation)). `docs/agents/revue-de-version.md` est corrigé en conséquence et se suit sans table de correspondance ; celle de l'en-tête ne sert plus qu'à lire le corps du présent ADR, qui n'est pas réécrit.

### Points du corps qui se lisent autrement

| Point | Lecture dans ce dépôt |
|---|---|
| 9 | à l'étape 7, `app-review` est appelé **sur Opus** (`model: "opus"`), effort de sa fiche, comme pour une revue finale qui touche l'interface (CV-36) |
| 12, k | `/code-review` relit le diff des corrections de l'étape 6 **avant** l'audit de version (CV-36) |
| 13, 21 | la fusion clôt la version, sauf si la revue débouche sur un plan de correction ; l'étiquette suit la revue **qui clôt la version** (plus bas) |
| 17 | sort des défauts mineurs : écart 5, plus bas |
| 18, 26 | les deux valeurs de **dix** sont confirmées pour ce dépôt (CV-3) ; les deux décomptes **repartent à zéro** à chaque revue, y compris celle qui suit un plan (décision 7 sur le plan) |
| 19, o | l'audit que le plan suspend a lieu dans la nouvelle revue, sur **tout** le code (ligne f) |
| 20, m | l'état final du fichier de revue est **versé** dans `docs/revues/<aaaammjj>-revue-version-<N>/` avant son retrait ; la revue suivante l'y lit, et non plus dans l'historique git (CV-33) |
| f | la revue qui suit un plan est **ciblée**, et non plus complète (CV-3 ; ci-dessous) |
| h | « M-n » se lit « ligne datée au § 4 de la feuille de route » |
| i | la dispense s'étend à la revue de `regulatory` avant la remise, parce que `regulatory` rend à l'étape 4 la **matrice de conformité moteur ↔ règlement** (CV-38) ; sa revue après toute correction de formule reste due |

**Revue ciblée.** Elle porte sur les décisions prises pendant la correction, les parties de la théorie modifiées et le diff des branches de correction. **Base du diff** : le commit de fusion de la revue précédente ; le SHA de départ de la version ne change pas (point c). **Exception** : si l'étape 7 n'a pas eu lieu dans la revue précédente, `audit` relit tout le code et les tests, et `app-review` toute l'interface ; sinon, personne n'aurait lu le code en entier. C'est le cas de la 4.0.0.

**Étiquette.** Dans la revue qui clôt la version, après la revue finale complète et ses corrections : code gelé, batterie sous Windows à ce SHA, puis fusion, dont le commit est la cible de l'étiquette. Une revue qui débouche sur un plan ne donne ni gel, ni visite au poste, ni étiquette.

### Les sept écarts de CV-33 et leur sort

| Écart entre la procédure du modèle et ce dépôt | Sort |
|---|---|
| 1. L'inventaire lit `docs/handoff.md`, absent : commande vide, sans erreur | les handoffs se lisent dans les commentaires de PR, joints à l'export de l'étape 1 |
| 2. L'étape 9 renvoie à `docs/agents/handoff.md`, absent | renvoi à `CLAUDE.md`, « Git et GitHub » |
| 3. Le handoff de fin de branche y est un commit | commentaire de PR, à la demande du mainteneur |
| 4. Décisions des séances consignées en « M-n » | une ligne datée par constat au § 4 de la feuille de route, `E-jj/mm (CV-n)`, sans numéro M |
| 5. Deux sorts pour un défaut mineur | le mainteneur décide en séance : les lignes à corriger font **une seule issue pour le lot**, par exception à l'ADR 0018, § 4 ; les lignes laissées vont sous « Constats mineurs écartés (ADR 0018) » de la PR |
| 6. Exception au périmètre fermé absente de l'ADR 0007 | ADR 0007 annoté le même jour |
| 7. Fichier de revue retiré sans copie | état final versé avant le retrait (points 20 et m) |

### Rapport aux ADR propres à ce dépôt

Le corps n'examinait que les ADR communs avec le dépôt modèle.

- **ADR 0007** : exception au périmètre fermé d'avance et au décompte des numéros, annotée.
- **ADR 0008** : inchangé. Si le `.tex` a changé, le commit de PDF de fin de branche précède la sortie du brouillon.
- **ADR 0010** : règle 9 inchangée, `docwriter` passe une fois, à l'étape 9. Règle 10 **dérogée** sur une branche de revue de version : la revue finale complète ne porte que sur ce qui suit la tête auditée (point 14) ; sans audit de version, la règle ordinaire s'applique, sur tout le diff.
- **ADR 0018** : inchangé pour les problèmes hors périmètre des autres branches ; exception du lot des mineurs (écart 5).
- **ADR 0021** : procédure de pose inchangée ; seule la revue dont la fusion est la cible est précisée.

**Ce que l'annotation ne change pas.** Les deux séances, une question par constat, les relecteurs, Fable proposé à chaque revue, `audit` jamais sur Fable, le mainteneur seul juge du plan. Aucun effet sur les résultats.

## Annotation du 24 décembre 2026 — ce qu'est une version, son étiquette et son numéro (CV-4, m-76, #657)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur `claude/etiquettes-et-batterie` (PR brouillon #681), en application des décisions du mainteneur du 23/12/2026 (`docs/feuille-de-route.md`, § 4, E-23/12 (CV-4), (plan, 1), (plan, 2) et (plan, 3)). Le texte qui précède n'est pas réécrit.*

**1. Une seule définition.** Celle de `CONTEXT.md`, « Version » ; le § 8 de la feuille de route, `CLAUDE.md` et la procédure y renvoient. La fusion de la revue clôt la version, et l'étiquette désigne ce même commit : la version close et la version étiquetée sont un seul état. Le point 21 tient : la clôture se note dans la feuille de route ; l'étiquette la désigne, elle ne la prononce pas.

**2. Étiquette après la revue seulement.** Règle et procédure : ADR 0021, annotation du 24/12/2026. `v4.0.0`, posée avant sa revue, est l'exception documentée.

**3. Quand un numéro nouveau est dû.** Une correction qui change `R/`, `app.R` ou un résultat donne un numéro nouveau, une batterie sous Windows et une étiquette nouvelle ; une correction qui ne touche que la documentation ou les règles n'en donne pas (CV-4).

**4. Rang du numéro.** Règle tirée des décisions prises de 3.0.0 à 4.1.0, chaque fois par comparaison avec le numéro précédent ; le premier rang atteint, du haut vers le bas, l'emporte.

| Rang | Critère | Précédents |
|---|---|---|
| **majeur** | un appel ou un objet valable sous le numéro précédent est refusé | 3.0.0, date de référence obligatoire (Q-67-1) ; 4.0.0, `activite_perequation` obligatoire en XIV-1 (Q-82-3) |
| **mineur** | tout appel et tout objet valables le restent, et la version ajoute une capacité, une entrée ou un champ ; le refus d'une entrée mal formée ou forgée n'est pas une rupture | 3.1.0, trapèze I > J (Q-74-7) ; 4.1.0, sous condition (E-23/12 (plan, 1)) |
| **correctif** | correction d'un défaut, sans changement d'interface : ni signature de fonction, ni champ de `usp_engine` ; des valeurs peuvent changer sur un domaine étroit | 3.1.1 (Q-76-2) |

**Cas que ces décisions ne tranchent pas**, à soumettre au mainteneur avant le relèvement, sans choix par défaut :
- (a) des valeurs changent au-delà d'un domaine étroit (σ_USP ou verdict d'un cas de référence), sans refus nouveau ni capacité ajoutée ;
- (b) une entrée bien formée, acceptée à tort et dont le résultat était faux, est désormais refusée ;
- (c) un champ de `usp_engine` ou une ligne de test est retiré, renommé ou change de sens, sans qu'aucun appel soit refusé ;
- (d) `R/` change sans effet (commentaires), ou l'interface seule change : un numéro est dû (point 3), son rang n'est pas fixé.

**5. Moment du relèvement.** La **première branche de correction qui touche `R/`** relève `Version` dans `DESCRIPTION`, par un commit `repo:` ; sinon `main` afficherait l'ancien numéro avec un moteur différent (E-23/12 (plan, 2)). Il en résulte que :
- le numéro est ensuite porté par **plusieurs états de `main`** ; seule l'étiquette désigne celui de la version, et un chiffre calculé entre-temps se rattache à un SHA, non au numéro ;
- le numéro est **confirmé au gel**, dans la revue qui clôt la version ;
- s'il change en cours de correction, le message de l'étiquette dit qu'**aucun état n'a été étiqueté sous l'ancien**.

Application : `Version` 4.1.0 relevée en B2 (`01246fa`), sous la condition d'E-23/12 (plan, 1), vérifiée à l'arrêt 2 de B6 (#670) et confirmée au gel (#678) ; si elle n'est pas tenue, la question revient au mainteneur (5.0.0).

**Moment non décidé**, à soumettre au mainteneur dans deux cas :
- version **sans plan de correction** : première branche qui suit une clôture, par exemple #676 ;
- correction qui change `app.R` ou un résultat **sans toucher `R/`** : le numéro est dû (point 3), mais la branche qui le relève n'est pas fixée.

**Effet sur les résultats** : aucun.

## Annotation du 26 décembre 2026 — audit complet maintenu malgré un plan (seconde revue de la 4.0.0) ; handoff versé en fichier, cas unique (CV-17, #703)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur `claude/revue-version-4.0.0-2` (PR brouillon #688), en application de deux décisions du mainteneur du 26/12/2026 (`docs/revue-de-version.md`, rubrique 3, « Fin de la première séance » et CV-17 ; état final à verser dans `docs/revues/20261226-revue-version-4.0.0-2/`). Le texte qui précède n'est pas réécrit.*

**1. Audit complet mené malgré le plan : exception du mainteneur.** Un plan de correction a été décidé à la première séance ; les points 19 et o suspendraient donc les étapes 6 à 8. Par exception, les étapes 7 et 8 (audit de tout le code, des tests et de l'interface, puis seconde séance) sont menées sur la branche de la seconde revue, avant les branches de correction.

- **Motif** (`docs/revues/20261226-revue-version-4.0.0-2/architect-3-plan-de-correction.md`, § 4) : l'audit complet n'a jamais eu lieu, la première revue l'ayant déjà remis à celle-ci. La raison donnée au point 19, « le code va beaucoup changer », ne vaut pas ici : le plan ne change dans `R/` que des commentaires, et dans `app.R` que l'aide de saisie.
- **Portée** : cette revue seulement. Les points 19 et o restent la règle.
- **Suites** : un défaut trouvé entre dans le plan en cours, dans une branche placée entre C2 et C3. L'étape 7 ayant lieu ici, la revue `claude/revue-version-4.0.0-3` n'audite que le diff des branches de correction ; si elle n'était pas achevée ici, l'exception de la revue ciblée (annotation du 23/12/2026) s'appliquerait encore, et l'audit y porterait sur tout le code.
- *27/12/2026 :* l'audit ayant relevé des défauts, la « branche placée entre C2 et C3 » est devenue six, C2-1 à C2-6, par le plan étendu que le mainteneur a approuvé ce jour (`docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md` ; feuille de route, § 4, E-27/12 (plan étendu)). Les étapes 7 et 8 ont été achevées sur la branche de la seconde revue : l'audit de la revue `-3` se limite donc au diff des branches de correction. S'y ajouteront, si le mainteneur l'accepte à l'ouverture de la revue `-3`, les fiches d'agents et les skills `audit-main-gpt` et `periode-gpt`, lues en partie seulement (état final de la seconde revue, rubrique 5, « Couverture »). Le motif ci-dessus valait pour le plan du 26/12 : le plan étendu change des calculs dans `R/` et `app.R` (C2-2 à C2-6), et ce sont ces changements que la revue `-3` audite.

**Question ouverte, non décidée.** Le même mécanisme peut supprimer l'audit d'une revue future : tout plan décidé à la première séance le reporte, sans limite au nombre de reports. Faut-il changer la règle, par exemple en plaçant l'audit complet avant la première séance quand la revue précédente ne l'a pas mené ? Au mainteneur de trancher. *[31/12/2026 : tranchée, « Un seul report » ; dernière annotation du présent ADR]*

**2. Handoff versé en fichier : cas unique.** Le 26/12/2026, faute de PR ouverte, `docs/handoff.md` a été versé sur instruction du mainteneur (PR #687, `df9f434`). Le mainteneur a décidé d'en faire un cas unique (CV-17) ; le fichier est retiré sur la présente branche (`dcf21ca`, #703).

- **Règle** : `CLAUDE.md`, « Git et GitHub » (« Handoff demandé par le mainteneur »).
- **Les écarts 1 à 3 de CV-33 restent vrais** : le handoff est un commentaire de PR, et ni `docs/handoff.md` ni `docs/agents/handoff.md` n'existent dans l'état courant du dépôt.
- **Revue future** : l'export de l'étape 1 lit ce handoff dans l'historique, par `git show df9f434:docs/handoff.md`, en plus des commentaires de PR.

**Effet sur les résultats** : aucun par l'annotation elle-même.

## Annotation du 27 décembre 2026 — rang du numéro : deux précédents de rang mineur (E-27/12 (numéro), #696 ; m-5, Refs #705)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur `claude/regles-de-travail-2`. Elle complète le point 4 de l'annotation du 24/12/2026. Le texte qui précède n'est pas réécrit.*

**1. Deux précédents s'ajoutent à la ligne « mineur » du tableau**, tous deux pour 4.1.0 :

| Précédent | Décision du mainteneur | Ce qu'il établit |
|---|---|---|
| **B4** (#659) : cinq verdicts passent d'OK à INFO, la ligne de Bartels devient un diagnostic, σ_USP inchangé | E-24/12 (B4, séance), 3 : 4.1.0 gardé | un verdict changé, ou une ligne de test devenue diagnostic, ne donne pas à lui seul le rang majeur |
| **Lecture des fichiers** (corrections prévues en C2-3) : quelques fichiers bien formés, lus sous 4.0.0, seront refusés par prudence, même quand leur lecture était juste | E-27/12 (numéro) : 4.1.0 gardé | un tel refus reste de rang mineur **si `run_engine()` et ses objets restent compatibles** : tout appel et tout objet `usp_engine` valables sous 4.0.0 le restent |

**2. Ce que cela laisse des quatre cas « non tranchés ».** Les deux décisions portent sur une version déjà de rang mineur par ses ajouts ; la question était de savoir si le rang montait.

| Cas | État au 27/12/2026 |
|---|---|
| (a) valeurs changées, sans refus nouveau ni capacité ajoutée | **ouvert**. B4 ne le tranche pas : 4.1.0 ajoute par ailleurs une capacité. Un σ_USP changé sur un cas de référence n'a pas de précédent |
| (b) entrée bien formée désormais refusée | **tranché pour un fichier refusé à la lecture** : rang mineur, sous la condition ci-dessus. **Ouvert** pour une entrée que `run_engine()` lui-même acceptait |
| (c) champ ou ligne de test retiré, renommé ou qui change de sens | **tranché pour un test devenu diagnostic** : pas de rang majeur. **Ouvert** pour un champ de `usp_engine`, une ligne retirée ou renommée, et pour le choix entre mineur et correctif |
| (d) `R/` change sans effet, ou interface seule | **ouvert** |

Un cas resté ouvert va au mainteneur avant le relèvement, sans choix par défaut.

**3. Au gel** (#678), le numéro 4.1.0 se confirme en vérifiant la condition, et le message de l'étiquette liste les refus nouveaux de fichiers. Si la condition n'est pas tenue, la question revient au mainteneur (5.0.0 ; E-23/12 (plan, 1)).

**Effet sur les résultats** : aucun.

## Annotation du 27 décembre 2026 — handoff en fichier : le cas unique devient la règle (ADR 0025)

> *Rédigée par l'agent architect (IA), fiche `architect-approfondi`, sur `claude/preuves-et-etiquette` (PR #738), en application de la décision du mainteneur du 27/12/2026 (« passer au fichier »). Le texte qui précède n'est pas réécrit.*

**1. Ce que l'ADR 0025 remplace ici.** Le handoff est désormais le fichier `docs/handoff.md`, dernier commit de la branche de travail.

- Le **point 2 de l'annotation du 26/12/2026** (cas unique, CV-17) ne vaut plus.
- Le **sort des écarts 1 à 3 de CV-33** (annotation du 23/12/2026) ne vaut plus : `docs/handoff.md` et `docs/agents/handoff.md` existent, et le handoff de fin de branche est un commit, comme dans le dépôt modèle. La correspondance de l'en-tête sur le handoff tombe de même. Les écarts 4 à 7 restent soldés comme ils l'étaient.

**2. Où lire les handoffs d'une version** (étapes 1 et 2) :

| Handoff | Où |
|---|---|
| jusqu'à C1 comprise (PR #737) | commentaires des PR, dans l'export de l'étape 1 |
| celui du 26/12/2026 (PR #687), versé puis retiré | `git show df9f434:docs/handoff.md` |
| à partir de C2 (PR #738) | historique du fichier : `git log -p <départ>..origin/main -- docs/handoff.md` |

La prochaine revue de la 4.0.0 (`claude/revue-version-4.0.0-3`) lit donc les deux sources.

**3. Étape 9.** Le fichier de revue est versé puis retiré, et le PDF commité s'il est dû, **avant** le handoff, qui reste le dernier commit (points 20 et « ADR 0004 du dépôt modèle » du corps).

**Effet sur les résultats** : aucun.

## Annotation du 31 décembre 2026 — rang du numéro : couple de séries incohérent refusé par `run_engine()` (E-31/12 (numéro), #732)

> *Rédigée par l'agent architect (IA) sur `claude/empreinte-et-textes` (PR brouillon #746), en application de la décision du mainteneur du 31/12/2026. Elle complète l'annotation du 27/12/2026 sur le rang du numéro, point 2. Le texte qui précède n'est pas réécrit.*

**1. Le cas.** Deux séries R de classe `ts`, chacune bien formée, portent sur des périodes différentes (primes 2010-2017, sinistres 2011-2018). Sous 4.0.0, `run_engine()` les appariait par position quand T était fourni et rendait un σ_USP sans message. #732 doit les refuser. C'est un cas (b), resté ouvert pour une entrée que `run_engine()` lui-même acceptait.

**2. Décision du mainteneur** : « Garder 4.1.0 ». Le refus nouveau d'un **couple de séries bien formées une à une, mais incohérentes entre elles**, n'est pas une rupture. L'option retenue le dit ainsi : « Le couple d'années différentes est traité comme une entrée mal formée ». Ce refus laisse donc intacte la condition de rang mineur (« tout appel valable le reste »).

**3. Portée : ce cas seul.**

| Cas | État au 31/12/2026 |
|---|---|
| (b) deux séries `ts` de périodes différentes | **tranché** : pas une rupture |
| (b) matrice à plusieurs colonnes, à la place d'une série | relève de la règle existante sur l'entrée mal formée (avis d'`actuary`) |
| (b) série `ts` de fréquence autre qu'annuelle ; série `ts` déclarée « plus récente en premier » | refus **décidés** (E-31/12 (#732, périodes) et (#732, ordre)) ; la question sur le numéro ne nommait pas ces deux cas : rang **à confirmer** par le mainteneur au visa du tableau de #732 *[tranché le même jour : point 4]* |
| (b) toute autre entrée bien formée que `run_engine()` acceptait | **ouvert** |
| (a), (c) et (d) | inchangés (annotation du 27/12/2026) |

Un cas ouvert va au mainteneur, sans choix par défaut. Le numéro 4.1.0 reste à confirmer au gel (#678).

**Effet sur les résultats** : aucun par cette annotation ; ceux de #732 relèvent de son tableau et de son visa.

**4. Complément du même jour : les autres refus de #732** (E-31/12 (numéro, suite)).

- **Décision du mainteneur** : « Garder 4.1.0 » vaut aussi pour trois refus : série `ts` de fréquence autre qu'annuelle ; série `ts` déclarée « plus récente en premier » ; série `zoo` ou `xts`, dont l'outil ne lit pas les dates (refus décidé le même jour, E-31/12 (#732, `zoo` et `xts`)). Raison donnée : « Même raisonnement : ces entrées sont traitées comme mal formées, ce n'est pas une rupture. »
- **Ce que cela admet** : certains de ces appels rendaient un σ_USP juste avant #732. Ils sont refusés parce que leur ordre ou leurs dates contredisent la lecture par rang, ou ne permettent pas de la contrôler.
- **Portée** : avec le point 3, le rang de tous les refus nouveaux de #732 est réglé. Toute **autre** entrée bien formée que `run_engine()` acceptait reste un cas **ouvert**, de même que (a), (c) et (d) dans leur état du 27/12/2026.

## Annotation du 31 décembre 2026 — audit complet : un seul report (E-31/12 (un seul report))

> *Rédigée par l'agent architect (IA) sur `claude/revue-version-4.0.0-3` (PR brouillon #748), en application de la décision du mainteneur du 31/12/2026. Elle tranche la question ouverte de l'annotation du 26/12/2026, point 1. Le texte qui précède n'est pas réécrit.*

**1. Décision du mainteneur** : « Un seul report ». Si la revue précédente n'a pas mené l'audit complet, la suivante le mène avant sa première séance.

**2. Cas visé.** La revue ciblée qui suit un plan de correction, quand l'étape 7 (audit de version) n'a pas été achevée dans la revue précédente. C'est le cas de l'exception de la revue ciblée (annotation du 23/12/2026) : cette exception fixait l'étendue de l'audit, tout le code, les tests et l'interface ; la décision en fixe aussi le moment.

**3. Ce que la règle change dans cette revue.** Seul le moment de l'audit est décidé ; les autres lignes en découlent.

| Objet | Règle ordinaire | Dans ce cas |
|---|---|---|
| Ordre des étapes | 4, 5, 6, 7, 8, 9 | 4 et 7, puis 5, 6 et 9 |
| Théorie contre laquelle `audit` relit (étape 7) | documentation, exigences et ADR, modifiés par les décisions de la première séance | les mêmes textes, dans leur état à la tête auditée : aucune séance de cette revue n'a encore eu lieu |
| Séances | la première pour l'étape 4, la seconde pour l'étape 7 | une seule (étape 5), pour les constats des étapes 4 et 7 ; l'étape 8 est sans objet |
| Seuil et alerte | cumulés sur les deux séances | comptés une fois, à la fin de la séance unique, constats de l'audit compris ; ils partent toujours de zéro |
| Corrections | celles de l'étape 6 précèdent l'audit | elles le suivent toutes ; la revue finale complète les relit, puisqu'elle part de la tête auditée (étape 9, point 4) |

**4. Plan de correction décidé à cette séance.** Les étapes 6 et 8 n'ont pas lieu, mais l'étape 7 est faite : la revue suivante n'audite que le diff des branches de correction. L'audit complet est donc reporté une fois au plus.

**5. Points du corps auxquels la règle déroge, dans ce seul cas** : 11 (deux séances), 12 et k (corriger, puis auditer), 18 (décompte sur deux séances), 19 et o (le plan suspend l'audit). **Ils restent la règle partout ailleurs** : dans une première revue, un plan décidé à la première séance reporte toujours l'audit ; c'est le seul report admis.

**6. Coût accepté** : l'audit complet peut porter sur du code que les corrections de la même revue, ou un nouveau plan, changeront ensuite. C'est le motif du point 19 ; il cède devant le risque d'une version dont personne n'a relu le code en entier.

**7. Non tranché** : l'ordre des étapes 4 et 7 entre elles (l'une après l'autre, ou lancées ensemble). La décision impose seulement que les deux précèdent la séance. *[31/12/2026, étape 3 : tranché, lancées ensemble ; annotation du 01/01/2027, point 5]*

**Portée** : les revues à venir. Sans effet sur la revue `claude/revue-version-4.0.0-3`, l'audit complet ayant eu lieu sur #688. `docs/agents/revue-de-version.md` est à amender sur la même branche.

**Effet sur les résultats** : aucun.

## Annotation du 1er janvier 2027 — numéro 4.1.0 confirmé sur la liste entière de ce qui change ; ordre des étapes 4 et 7 (CV-4 ; E-31/12 (un seul report, conséquences))

> *Rédigée par l'agent architect (IA) sur `claude/revue-version-4.0.0-3` (PR brouillon #748), en application de décisions du mainteneur du 31/12/2026 (`docs/feuille-de-route.md`, § 4). Elle complète les annotations du 27/12 et du 31/12/2026 sur le rang du numéro. Le texte qui précède n'est pas réécrit.*

**1. Décision du mainteneur** (première séance de la troisième revue, CV-4) : « Garder 4.1.0 ». La question du 31/12 sur #732 ne nommait pas tout ce qui change ; celle-ci a été posée liste montrée, refus des lignes et colonnes masquées (#749) compris.

**2. La liste montrée**, entre 4.0.0 et l'état courant :
- deux σ_USP corrigés pour une entrée admise par 4.0.0, en appel direct : `integer64` (0,1106439252 → 0,1112067739) ; fichier de vecteurs lu par `usp_charger()` (0,0866195292 → 0,1114524114) ;
- neuf clés de ligne sur 54 renommées (libellé de la famille H4, #694) ;
- les verdicts et p-values de C2-2 (#712, #713, #714) ;
- l'empreinte du résultat, non comparable à celle d'un rapport antérieur à `4db46137` ;
- les refus nouveaux, de fichiers et d'appels.

**3. Deux précédents de rang inchangé**, pour 4.1.0, qui précisent le tableau des cas :

| Cas | État après cette décision |
|---|---|
| (a) valeurs changées | **tranché pour un σ_USP corrigé hors des cas de référence**, sur une entrée étroite dont la lecture était fautive. **Ouvert** pour un σ_USP changé sur un cas de référence |
| (c) ligne renommée | **tranché pour des clés de ligne renommées par un libellé de famille**. **Ouvert** pour un champ de `usp_engine` retiré ou renommé et pour une ligne retirée |
| (b) fichier refusé à la lecture (#749, puis #764) | règle de l'annotation du 27/12/2026, inchangée : rang mineur si `run_engine()` et ses objets restent compatibles |
| (d) | inchangé |

Comme en décembre, ces précédents disent que le rang mineur n'a pas monté, pour une version qui ajoute par ailleurs une capacité ; ils ne disent rien du choix entre mineur et correctif.

**4. Cas apparu depuis, non tranché ici** : `T`, `delta_equiv` et `theta_equiv` en `integer64`, refusés par `run_engine()` (#771, visa du 01/01/2027). Le moteur de 4.0.0 calculait les deux marges, et T avec `bit64` chargé ; σ_USP était juste pour une marge (0,1114524114, mesuré sur `v4.0.0`, `donnees_ln.csv`, classe simulée) et faux pour T = 6, ignoré. C'est un cas (b) pour une entrée que `run_engine()` acceptait, que l'annotation du 31/12/2026 laisse **ouvert**, et la question de CV-4 lui est antérieure. Les pièces de la branche ne portent pas de question sur le numéro pour ce refus. À poser au mainteneur, au plus tard au gel (#678). *[01/01/2027 : tranché, « Garder 4.1.0 » ; annotation du même jour sur les paramètres en `integer64`]*

**5. Ordre des étapes 4 et 7** (point 7 de l'annotation précédente, « Non tranché »). Les deux étapes sont **lancées ensemble**, puis une seule séance porte sur leurs constats, et la revue finale relit les corrections : conséquences de « Un seul report », confirmées par le mainteneur le 31/12/2026 (« Confirmer »). `docs/agents/revue-de-version.md` a été amendé en ce sens (`4783d2b1`).

Le numéro reste à **confirmer au gel** (#678), et la liste du point 2, complétée de #764 et de #771, va au message de l'étiquette.

**Effet sur les résultats** : aucun.

## Annotation du 1er janvier 2027 — rang du numéro : paramètres en `integer64` refusés par `run_engine()` (E-01/01 (numéro, #771))

> *Rédigée par l'agent architect (IA) sur `claude/revue-version-4.0.0-3` (PR brouillon #748), en application de la décision du mainteneur du 01/01/2027. Elle règle le point 4 de l'annotation précédente, « non tranché ». Le texte qui précède n'est pas réécrit.*

**1. Décision du mainteneur** : « Garder 4.1.0 », malgré le refus de `T`, `delta_equiv` et `theta_equiv` en `integer64` (#771), que 4.0.0 calculait, parfois à tort. Motif donné par la question : même traitement que les refus précédents, cas très rare, appel direct seulement.

**2. Précédent ajouté** au tableau des cas :

| Cas | État après cette décision |
|---|---|
| (b) `T`, `delta_equiv` ou `theta_equiv` en `integer64` | **tranché** : pas une rupture, même quand l'appel rendait un σ_USP juste sous 4.0.0 |
| (b) toute autre entrée bien formée que `run_engine()` acceptait | **ouvert**, inchangé |
| (a), (c) et (d) | inchangés (annotation précédente, point 3) |

Le numéro 4.1.0 reste à confirmer au gel (#678), et #771 figure dans la liste du message de l'étiquette.

**Effet sur les résultats** : aucun par cette annotation ; ceux de #771 relèvent de son tableau et de son visa.
