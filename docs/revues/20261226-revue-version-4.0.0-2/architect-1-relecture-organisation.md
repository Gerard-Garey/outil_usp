*Rédigé par l'agent `architect-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « organisation du travail, versions, visas, branches (B1 à B6) », le 26/12/2026.*

# Relecture de fond : organisation du travail, versions, visas, branches (B1 à B6)

Branche `claude/revue-version-4.0.0-2`, tête `de314bd`, PR brouillon #688. Diff relu : `c24c922..568f802`. Lecture seule : rien n'est écrit dans le dépôt ni sur GitHub. Préfixe des constats : **O-**. Les « D-n » sont ceux de `docs/revue-de-version.md` (seconde revue) ; « CV-n », sans autre précision, renvoie à la première revue (`docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`).

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Brief commun de l'étape 4 ; `docs/revue-de-version.md`, rubrique 1 et les 52 lignes du lot en rubrique 2 ; rubriques 3 à 5 (vides).
- `CLAUDE.md` (texte en vigueur et son diff) ; `docs/agents/revue-de-version.md` ; `docs/agents/routage.md`.
- Inventaire R (`regulatory-1-inventaire.md`), décisions et signalements ; lignes A-n et C-n citées par les décisions du lot.
- Annotations de décembre des ADR 0007 (trois), 0010, 0011, 0013, 0015, 0018 (deux) et 0023 (deux), par leur diff.
- ADR 0024 : « Condition de la version 4.1.0 », « État au 25/12/2026 », réserves 1 à 4, renvois.
- Diff des fiches d'agents (`architect`, `actuary`, `app-review`, `audit`, `coder`, `docwriter`, `regulatory`), de `.claude/settings.json`, de la skill `verifier-reproductibilite` (section « Résultat changé sans régénération », l. 40-44, et points 2 à 6 qui précèdent), de `.claude/outils/fiches_jumelles.sh`, de `.claude/rules/moteur.md`, de `.github/pull_request_template.md`, de `.github/workflows/ci.yml` et `references.yml`, de `docs/agents/issue-tracker.md`.
- Feuille de route : fiche « Plan de correction de la version 4.0.0 » (règles communes, tableau des branches, issues hors branche, remise, repère du 30.1.2027, revue `-2`, gel, cases d'avancement, « B4 au 25/12/2026 ») ; § 4, lignes E-23/12 (B1) à E-25/12 (B4, séance), E-25/12 (B6, visa de #669), (B6, visa de #670), (B6, #685, extension), E-26/12 (deux lignes) ; § 8 en entier.
- `CONTEXT.md`, entrée « Version ».
- `docs/handoff.md` ; PR #684 (corps, handoff du 25/12, veille du 26/12) et PR #687 dans l'export.
- Dossier de B5 : `README.md` ; têtes de `actuary-2-specification-document.md`, `docwriter-fin-de-branche.md`, `actuary-5-visa.md` ; structure des six fichiers `*-editions*.json`.
- `tests/juger_batterie_windows.R`, en-tête (l. 52-68), rappel (l. 99-103) et programme principal (l. 760-800) ; `tests/tableau_perequation_entiere.R`, en-tête (l. 1-60) et l. 655-672.

**En partie**

| Source | Lu | Non lu |
|---|---|---|
| État final de la première revue | rubrique 3 : décompte, lignes de décision de CV-3, CV-4, CV-11, CV-12, CV-19, CV-23 à CV-38 | fiches des constats, rubriques 2, 4 et 5 |
| Feuille de route, § 4 | lignes ci-dessus | E-25/12 (B5), (B6), (B6, séance), (B6, #685), (B6, S-6) : intitulés seulement |
| Feuille de route, fiche du plan | voir ci-dessus | paragraphes « B5 au 25/12/2026 », « B6 au 25/12/2026 » et « B6 au 26/12/2026 » : premières lignes seulement |
| Diff de `CONTEXT.md` | liste des entrées changées, « Version » en entier | texte des autres entrées (lots `actuary` et `regulatory`) |
| PR #679 à #683 de l'export | lignes d'escalade, de Fable, de `docwriter`, de visa ; plan des commentaires | le reste des corps et des handoffs |
| ADR 0006, annotation du 24/12 | point 4 | points 1 à 3 et 5 (lot AP-) |
| ADR 0021, annotation du 24/12 | lignes sur les jalons | le reste (lot T-) |
| `docs/latex/CONVENTIONS.md` | E10, E11 | le reste |
| `docs/suivi-documentation/` | `III-H.md` et `IV.md`, entrées de B2, B4 et B5 par recherche | le reste |

**Non lu**

- Diff de `.github/workflows/etiquettes.yml` et `.github/scripts/poser_etiquettes.sh` (lot T-).
- Feuille de route, § 5, § 6 et § 7 ; issues #645 à #685 de l'export (aucune ouverte).
- Le `.tex`, hors les sept emplois de `\dateconsultation` et le préambule (l. 48-53).
- `AGENTS.md`, `.codex/`, `docs/feuille-de-route-gpt.md` : interdits.

**Mesures et commandes exécutées** (R sous `LC_ALL=C.UTF-8`, un processus, moins de deux minutes ; fichiers temporaires dans `/tmp/claude-0/s/677853716254/scratchpad/architect-1/`)

| N° | Commande | Sortie |
|---|---|---|
| V1 | `parse(keep.source = FALSE)` de `R/engine.R` à `9fb02c8` (avant B2) et à `de29984` (après B2), puis `identical()` | 484 expressions des deux côtés ; `identical` : `TRUE` |
| V2 | `readRDS()` des sept références à `c5f3d1d~1` et à `c5f3d1d`, parcours récursif des feuilles différentes | 4 ou 5 feuilles par fichier, toutes nommées `detail`, de type caractère ; 0 feuille numérique |
| V3 | `md5sum` de `R/engine.R` à sept commits | `347040206e6223601922434a0de99f38` à `2d41b4a`, `e5a917c`, `2809539`, `4a5ffa7`, `b54e505` ; `028bd6e01248871ea0463f594504b4e1` à `64304f0` et `568f802` |
| V4 | `git diff --stat e5a917c 2809539` | `app.R` (18 lignes), tableau de #670 (29), `tests/tableau_perequation_entiere.R` (142), `tests/unitaires/test_application_partie_2.R` (33) |
| V5 | `git diff --stat 2809539 b54e505 -- R app.R tests docs/tableaux DESCRIPTION` | vide |
| V6 | `git diff 2d41b4a 2809539 -- docs/tableaux/20261225-issue670-perequation-entiere.md` | changent : la phrase du visa, une phrase du « point d'attention », le décompte des cas négatifs (60 → 63) et leurs lignes, le md5 du script, le HEAD à l'exécution, la durée ; aucune ligne de σ_USP |
| V7 | `git diff 4a5ffa7 568f802` sur le même fichier | changent : date, commande, md5 du moteur et de `display_helpers.R`, HEAD, durée ; aucune ligne de résultat |
| V8 | `git merge-base --is-ancestor 2d41b4a 568f802` | faux : `2d41b4a` n'est pas dans `main` ; il n'est joignable que par `origin/claude/regeneration-670` |
| V9 | `git log --format='%an <%ae>' c24c922..568f802`, compté | 144 commits `Claude <noreply@anthropic.com>` ; 10 commits `Gerard-Garey`, tous des commits de fusion ; 1 `dependabot[bot]` |
| V10 | `gh api repos/Gerard-Garey/outil_usp/issues/<n>/comments`, auteur de chaque commentaire, pour #679 à #684 et #688 (lecture seule) | tous les commentaires sont sous le compte `Gerard-Garey` (1, 2, 2, 5, 1, 2 et 1), handoffs, veilles et bilans du journal écrits par la session compris |
| V11 | `git log` des commits du `.tex` et du PDF par branche | B4 : neuf commits du `.tex`, dont deux après le passage complet ; B5 : quatorze, en quatre vagues (14:00, 14:07, 14:52, 15:13) ; B6 : quatre, dont un après la revue finale ; un commit de PDF par branche |

### 1.2 Verdict par décision du lot (52)

| D-n | Verdict | Justification |
|---|---|---|
| D-11 | confirmée | Un verdict changé et une ligne de test qui change de statut sont les cas (a) et (c) de l'ADR 0023 (annotation du 24/12, point 4), « à soumettre au mainteneur, sans choix par défaut » : il a été saisi et a tranché (§ 4, E-24/12 (B4, séance), 3). À redire au gel (#678) ; le précédent n'est pas reporté dans l'ADR (mineur m-5). |
| D-16 | confirmée | *Vérifié* (V2) : dans les sept `.rds`, seules des feuilles `detail` de type caractère changent ; aucune valeur numérique. C'est l'emploi prévu du patch non numérique (`CLAUDE.md`, « Reproductibilité »). |
| D-25 | confirmée | Extension de périmètre décidée par le mainteneur, rang (a), datée au § 4 ; le nombre d'issues de B4 ne change pas. |
| D-32 | confirmée | Même régime : extension expresse, datée, sur recommandation d'`actuary`. |
| D-71 | confirmée | Les retraits sont listés au suivi (`docs/suivi-documentation/III-H.md`, l. 240, 267 et 695), comme le veut la règle de conservation du fond. Le fond des retraits relève d'`actuary`. |
| D-72 | confirmée, avec renvoi partiel | `\versiondoc` : usage constant (5.4 à 5.7), sans règle écrite (mineur m-4). `\dateconsultation` → O-6. |
| D-73 | confirmée | État transitoire interne à la branche : `6536e79` le 24/12, soldé par `ab0a6d2` le 25/12 ; aucun PDF ni aucun état de `main` ne l'a porté (V11 : PDF unique de B4 en `98d854f`). Conforme à M32. |
| D-74 | → O-5 | |
| D-75 | confirmée | Exécution de CV-29 ; la provenance des références n'est pas en cause. |
| D-76 | confirmée | Trois autres lieux écartés avec leur motif (ADR 0011, annotation du 23/12, point 3), choix confirmé par le mainteneur. Ce que la première application a montré : O-2 et O-3. |
| D-77 | confirmée | Lecture cohérente de M30. Elle se heurte à un cas que la skill ne prévoit pas (test d'interface que le moteur casse) : O-2. |
| D-78 | confirmée | Garde-fou utile, sans coût. Aucune autorisation d'avance n'apparaît dans les PR #679 à #684 (recherche dans l'export) : la règle n'a pas encore servi. |
| D-79 | → O-2 | |
| D-80 | confirmée | Conséquence nécessaire de l'absence de CI sur la branche éphémère. Appliquée pour #670 (batterie à `e5a917c`), l'arbre reporté n'ayant été couvert que par la CI de `b54e505` (ADR 0024, réserve 1, levée). |
| D-81 | confirmée, sauf les écarts 1 à 3 | Les écarts 4 à 7 sont soldés et appliqués. Les écarts 1 à 3 (handoff) sont contredits depuis le 26/12 : O-7. |
| D-82 | confirmée | Appliquée à la présente revue (départ `3dae8bb`, diff depuis `c24c922`) ; l'exception d'audit complet évite qu'aucun vérificateur n'ait lu tout le code. |
| D-83 | confirmée | Suite de CV-3 et CV-38. La dispense d'avant remise repose désormais sur deux matrices bout à bout : `regulatory` doit dire ce qu'il reprend de la première (son brief le demande). |
| D-84 | confirmée | Appliquée : lignes `E-23/12 (CV-n)` du § 4. |
| D-85 | confirmée | *Vérifié* : l'état final de la première revue est dans `docs/revues/20261223-revue-version-4.0.0/` et a servi ici. |
| D-86 | confirmée | Décision du mainteneur, ADR 0007 annoté ; sans elle, la procédure contredisait le périmètre fermé. |
| D-87 | confirmée | Borne un cas passé sans créer de forme nouvelle. |
| D-88 | confirmée | Évite deux relectures complètes du même code ; s'appliquera à cette revue après l'étape 7. |
| D-89 | confirmée | Garde la concordance bloquante. Non éprouvée : aucun test nouveau depuis. |
| D-90 | confirmée | Reprendre tous les tris depuis le 15/11 coûterait une relecture entière ; les trois notices connues ont leur issue (#668). Risque résiduel accepté en le disant. |
| D-91 | confirmée | Appliquée à chaque branche ; elle a vu un corps périmé de `docwriter` en B2 (PR #680, tableau des sondes), ce que le modèle servi ne montrait pas. |
| D-92 | confirmée | Sépare la proposition de sa consignation ; appliquée à l'ouverture de cette revue. |
| D-93 | confirmée | Écriture bornée à la consignation d'un point déjà décidé. |
| D-94 | confirmée (organisation) | Verdict d'`app-review` à l'étape 7. Appliquée en B6 (case cochée, mesures citées). |
| D-95 | confirmée | Aucun emploi relevé depuis. |
| D-96 | confirmée | Appliquée : *vérifié*, aucune ligne de fermeture de #673 à #678 dans les PR #679 à #687 de l'export. |
| D-97 | confirmée | Décision du mainteneur ; #642 (version d'une action de CI) est sans lien avec B2 ; intégration par commit de fusion, sans réécriture. |
| D-98 | confirmée | Décision du mainteneur, datée, hors des cinq issues et dite. Le contrôle de CI ne voit que la présence du champ (question à `audit`, § 4). |
| D-111 | confirmée | *Vérifié* (V1) : B2 ne change le moteur que par des commentaires. Le numéro vient de deux décisions du mainteneur (E-23/12 (plan, 1) et (plan, 2)), qui couvrent le cas (d) de l'ADR 0023. |
| D-112 | confirmée | Écart au plan sans effet (V1) ; il n'est dit nulle part (mineur m-6). |
| D-113 | confirmée | Évite de modifier deux fois les mêmes références ; décidé par le mainteneur. |
| D-114 | → O-6 | |
| D-129 | → O-9 | |
| D-130 | confirmée | Une seule définition, à laquelle renvoient le § 8, `CLAUDE.md` et la procédure. À la clôture, la ligne « 4.0.0 » du § 8 devra dire les deux numéros (mineur m-7). |
| D-131 | confirmée | Règle descriptive, tirée de quatre précédents ; elle classe les ruptures d'appel, non les résultats changés, qu'elle renvoie au mainteneur. |
| D-132 | confirmée | Sans cette réserve, tout durcissement d'un contrôle serait majeur. |
| D-133 | confirmée | Ne pas fixer de défaut est prudent. Deux cas sont à trancher avant #676 (§ 5, décisions non résolues). |
| D-156 | confirmée | Depuis B4, l'objet complet diffère de `v4.0.0` par décision visée : la double référence est la seule lecture qui garde un sens à « identique ». À rejouer au gel sur le moteur gelé. |
| D-157 | confirmée | Les deux valeurs nouvelles ne viennent que d'appels refusés sous 4.0.0 : un programme écrit pour 4.0.0 ne les rencontre pas. La réserve sur `isTRUE()` est écrite et reste à dire au gel. |
| D-161 | → O-2 | |
| D-162 | → O-2 | |
| D-165 | confirmée | Décisions du mainteneur, rang (a), datées ; quatre numéros au plafond, le lot des mineurs n'y comptant pas (ADR 0007, annotation du 23/12, point 3). |
| D-170 | → O-2 | |
| D-171 | → O-8 | |
| D-173 | confirmée | Conforme à la lettre de la règle de veille (« source non consultable signalée »). La source manquante pèse sur `\dateconsultation` et sur la veille d'avant étiquette : O-6. |
| D-174 | → O-3 | |
| D-176 | → O-7 | |
| D-194 | confirmée | Procédé du script suivi (trois exécutions à la même tête). Déjà périmée pour `test_perequation.R` après B6 : mineur écarté dans la PR #684. |

**42 décisions confirmées, 10 renvoyées à un constat** (D-74, D-79, D-114, D-129, D-161, D-162, D-170, D-171, D-174, D-176).

### 1.3 Signalements de l'inventaire R, instruits

| Signalement | Instruction |
|---|---|
| Visas de #669 et #670 connus par les seules transcriptions | fondé, et plus large que dit : O-1 |
| « Nulle part » : R-37 | mineur m-6 |
| « Nulle part » : R-35, R-39 | O-6 |
| « Nulle part » : R-88 | O-2 |
| « Nulle part » : R-89 (cas négatifs des scripts de tableau, sans règle) | hors de mon lot ; à consigner à l'étape 9 si la décision est confirmée par son relecteur |
| « Nulle part » : R-100 (#686 absente du § 4) | hors de mon lot |
| Feuille de route arrêtée avant la fusion de B6 | **soldé** : `c848013` (case B6 cochée, § 8 « en revue (PR #688), seconde revue ») |
| R-101, `docs/handoff.md` | O-7 |
| R-99, branche éphémère gardée | O-3 |
| R-88, test d'interface intermédiaire dans le commit `moteur:` | O-2 |
| CI « verte à chaque commit » : `82c19d8` et `64304f0` sans exécution propre | pas d'écart à la règle : elle vise les issues à résultat changé, et `audit` a rejoué `82c19d8` seul (`audit-revue-finale.md` de B6, l. 44-46). Rien à faire |
| R-39, `\dateconsultation` | O-6 |
| R-24, valeur de `autoCompactWindow` non contrôlée | *vérifié* dans le diff de `fiches_jumelles.sh` (test de présence seul) ; question à `audit` |

## 2. Constats de version

### O-1 — L'accord du mainteneur sur les résultats changés n'a de trace que celle qu'écrit la session, et un commentaire de PR ne peut pas en tenir lieu

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : `CLAUDE.md`, « Régime du visa du mainteneur », rang (a) ; visas de #659 (B4), #669 et #670 (B6) ; signalement « Consignation » de l'inventaire R.
- **Constat et preuve.**
  - Les trois visas du plan de correction sont consignés par la session : § 4 de la feuille de route, « question posée par la session, transcrite par elle » (E-25/12 (B6, visa de #669) et (B6, visa de #670)) et « transcrites par la session principale » (E-24/12 (B4, séance)). *Vérifié.*
  - Le corps de la PR #684 le dit lui-même : « **À reconfirmer par le mainteneur avant la fusion** : le visa de #670 du 25/12/2026 n'a de trace que dans les transcriptions de la session (remarque d'`audit`). » La PR a été fusionnée sans que cette reconfirmation soit trouvée (`docs/handoff.md`, « Au mainteneur »). *Vérifié.*
  - Le handoff propose « une phrase sur cette PR », qui « laisserait une trace indépendante ». Elle ne le serait pas : tous les commentaires des PR #679 à #684 et #688 sont publiés sous le compte `Gerard-Garey`, y compris ceux que la session a écrits (V10). Sur GitHub, rien ne distingue le mainteneur de la session. *Vérifié.*
  - Dans l'historique git, les seuls actes propres au mainteneur sont les dix commits de fusion ; les 144 autres commits sont de `Claude <noreply@anthropic.com>` (V9). *Vérifié.*
  - La règle écrite après CV-30 dit quand un visa est exigé et qu'il est « exprès et préalable » ; elle ne dit pas où en est la preuve. *Vérifié* (`CLAUDE.md`, trois rangs).
- **Ce que cela change.** Aucun résultat. Pour le dossier ACPR, l'approbation des σ_USP et des verdicts changés (#659 : cinq verdicts ; #669 et #670 : refus et σ_USP en XIV-1) repose sur la parole de la session et sur la fusion de la PR par le mainteneur. Rien n'indique qu'un visa ait manqué ; la preuve qu'il a été donné est faible.
- **Solutions.**
  1. **Écrire que la fusion vaut preuve.** `CLAUDE.md` dit : la trace d'un visa de rang (a) est la ligne du § 4 et la rubrique « Résultats modifiés » de la PR (tableau, SHA, date), que le mainteneur lit avant de fusionner ; la mention « à reconfirmer » disparaît. Effet : la règle décrit ce qui se fait. Coût : une ligne. Limite : la session écrit le corps de la PR et coche elle-même la case.
  2. **Un registre des visas tenu de la main du mainteneur.** Un fichier court (par exemple `docs/visas.md`), une ligne par visa (issue, tableau, SHA, date), que le mainteneur commite lui-même, sous son identité git, avant la fusion. Effet : une trace que la session ne peut pas produire, puisque ses commits sont de `Claude`. Coût : un commit du mainteneur par branche qui change un résultat.
  3. **Rattrapage unique au gel.** Le message de l'étiquette `v4.1.0` liste les résultats changés depuis `v4.0.0` et leurs visas (issue, tableau, SHA, date) ; il est relu et fusionné par le mainteneur dans la PR d'étiquette. Effet : une pièce durable et immuable pour la version. Coût : quelques lignes au fichier de l'étiquette, déjà prévu pour la liste des tests changés (m-38 de la première revue). Même limite qu'en 1.
  4. **Maintenir** : rien n'est écrit ; la question reviendra à chaque revue.
- **Avis du relecteur.** Solutions 1 et 3 ensemble : elles coûtent peu et disent la vérité sur ce qui prouve le visa. La solution 2 est la seule qui donne une trace indépendante ; elle se justifie si le mainteneur veut pouvoir opposer cette preuve à un tiers. Dans tous les cas, retirer du vocabulaire « reconfirmer par un commentaire de PR », qui ne prouve rien ici.

### O-2 — La règle écrite pour faire entrer le code « tel qu'il a été visé » n'a pas été suivie à la lettre dès son premier emploi (#670)

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-79, D-161, D-162, D-170 ; D-77 ; signalement R-88. Skill `verifier-reproductibilite`, « Résultat changé sans régénération » (`.claude/skills/verifier-reproductibilite/SKILL.md`, l. 40-44), écrite le 23/12 (B1) ; premier emploi le 25/12 (B6).
- **Constat et preuve.** Le résultat visé n'est pas en cause : le moteur a le même md5 du tableau visé au code entré (V3), et aucune ligne de σ_USP ne diffère (V6). Quatre écarts entre la règle et ce qui a été fait :
  1. **Un commit après le visa.** Le visa porte sur le tableau de `2d41b4a`, la tête étant `e5a917c` (21:36 UTC). Le code entré est celui de `2809539`, commité à 22:30:17, trois secondes avant le report (`4a5ffa7`, 22:30:20) : il change `app.R`, un test, le script du tableau et le tableau (V4, V5). La skill dit : « `git diff --quiet <tête visée> HEAD -- R app.R tests` rend 0 ; sinon, nouveau tableau et nouveau visa. » Le contrôle n'a rendu 0 qu'en prenant pour « tête visée » un commit postérieur au visa. Un nouveau tableau a été fait, aucun nouveau visa demandé ; l'équivalence est argumentée dans l'ADR 0024 (« Tableau reporté et tableau visé »). *Vérifié.*
  2. **Un engagement pris avec la question de visa, non tenu.** § 4, E-25/12 (B6, visa de #670), point 4 : « une dernière relecture d'`audit` était en cours, la session s'engageant à revenir vers lui avant tout report si elle touchait ces résultats ». ADR 0024, réserve 2 : « Le report précède la fin de la dernière relecture bornée, en cours au moment de cette consignation et *non vue*. » Le report a donc précédé le résultat qu'il devait attendre. La relecture est revenue conforme : sans conséquence, cette fois. *Vérifié* sur les deux textes.
  3. **Un test intermédiaire.** Le commit `moteur:` porte une version de `test_application_partie_2.R` qui n'existe ni dans l'arbre visé ni dans l'arbre final, pour garder la CI verte (`coder-1-670.md`, l. 111). La skill demande à la fois de sortir les tests d'interface du commit `moteur:` et une CI verte à chaque commit : les deux ne se tiennent pas quand un test d'interface existant dépend d'un message du moteur. *Vérifié* par lecture du rapport ; contenu du test non relu.
  4. **Le tableau relancé sur un autre moteur.** Après #671 (`64304f0`), le moteur change de md5 ; le tableau est relancé et le visa « tenu pour valable », aucune ligne de résultat ne changeant (V7). Aucune règle ne dit qu'un visa survit à un changement du moteur, ni à quelle condition.
- **Ce que cela change.** Rien pour #670. Pour la suite : la règle sert à garantir que le code entré est celui qui a produit le tableau visé. Telle qu'écrite, elle exige l'identité de tout `R/`, `app.R` et `tests/`, ce que la pratique n'a pas tenu, et elle ne dit rien du cas le plus fréquent (une retouche hors moteur après le visa, un commit ultérieur du moteur). Une règle contournée au premier emploi ne protège plus ; #676 peut changer un verdict et la remploiera.
- **Solutions.**
  1. **Réécrire le critère sur ce qui fait le résultat.** Le visa lie le md5 de `R/engine.R` et les lignes de résultat du tableau. Après le visa, sont admis sans nouveau visa : `app.R`, `R/display_helpers.R`, les tests et le script du tableau, à condition que le md5 du moteur soit inchangé et qu'un `diff` des lignes de résultat soit vide, les deux consignés dans la PR. Tout changement du moteur avant la fusion : tableau relancé, lignes comparées, et nouveau visa si une ligne change. La question de visa n'est posée qu'après le retour de la dernière relecture. Le cas du test d'interface que le moteur casse est écrit (version intermédiaire admise, dite dans le message de commit). Coût : un commit `claude:` et une annotation de l'ADR 0011.
  2. **Garder la lettre.** Tout commit entre le visa et le report redemande le visa. Effet : règle simple, toujours vraie. Coût : une question de plus au mainteneur à chaque retouche ; pour #670, un second visa pour le résumé du bandeau.
  3. **Maintenir** : la skill reste telle quelle et l'écart de #670 est noté comme précédent. Effet : règle et pratique divergent.
- **Avis du relecteur.** Solution 1. L'argument de l'ADR 0024 (même md5 du moteur, mêmes lignes) est le bon critère ; il doit être la règle plutôt qu'une justification écrite après coup. Y ajouter l'ordre « relectures closes, puis question de visa », que l'écart 2 montre nécessaire.

### O-3 — Le tableau visé par le mainteneur pour #670 n'existe que sur une branche temporaire, que la règle demande de supprimer

- **Nature** : décision à reconfirmer (sort laissé au mainteneur).
- **Importance** : normale.
- **Objet** : D-174 ; D-162. ADR 0024, réserve 3 ; ADR 0007, troisième annotation du 23/12 (« supprimée aussitôt ») ; skill, point 4 (« Supprimer alors la branche éphémère »).
- **Constat et preuve.** Le commit `2d41b4a`, seul à porter le tableau lu au visa, n'est pas dans `main` (V8) ; il n'est joignable que par `origin/claude/regeneration-670`. Le tableau versé dans `main` est une version régénérée après le visa : 16 lignes ajoutées et 13 retirées (`git diff --numstat 2d41b4a 2809539`), dont aucune de résultat (V6). La branche est gardée « jusqu'à la fusion, puis au mainteneur de décider » (PR #684) ; la fusion a eu lieu le 26/12 et rien n'est décidé. Précédent du même défaut : `claude/regeneration-48` (m-65 de la première revue). *Vérifié.*
- **Ce que cela change.** Aucun résultat. Si la branche est supprimée, la pièce que le mainteneur a réellement visée disparaît, et la preuve se réduit à l'équivalence écrite dans l'ADR 0024. Si elle est gardée, une branche hors règle reste sur le dépôt sans terme.
- **Solutions.**
  1. **Verser la pièce, puis supprimer.** Copier le tableau tel que visé (`git show 2d41b4a:docs/tableaux/20261225-issue670-perequation-entiere.md`) dans `docs/revues/20261225-b6-perequation/`, avec son SHA-256 et le SHA du commit, sur la branche de cette revue ; le mainteneur supprime ensuite la branche. Pour la suite, la règle : le tableau visé entre tel quel dans le commit `moteur:`, la mention du visa s'écrivant dans la PR et au § 4, non en régénérant le tableau. Coût : un commit `docs:`, une ligne de skill.
  2. **Garder la branche**, par exception annotée à l'ADR 0007. Effet : la pièce reste à sa place d'origine. Coût : une branche permanente, et un précédent à chaque visa.
  3. **Supprimer sans copie**, l'équivalence de l'ADR 0024 faisant foi. Coût : nul ; la pièce visée est perdue.
- **Avis du relecteur.** Solution 1, avec la règle pour la suite : elle supprime la cause (un tableau régénéré après le visa) et pas seulement l'effet. Lié à O-2.

### O-4 — En B5, le relecteur de fond a écrit mot pour mot le texte du document, puis l'a validé par simple comparaison avec son propre texte

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : `docs/revues/20261225-b5-document-et-mesures/` ; `CLAUDE.md`, « Sous-agents » (règle de séparation, tableau des rôles) et règle 9. Décision absente de l'inventaire (les fichiers `editions.json` n'y ont pas été lus : `actuary-1b-inventaire-complement.md`, l. 18) : fait nouveau.
- **Constat et preuve.**
  - `CLAUDE.md` pose : « ceux qui écrivent ne vérifient pas, ceux qui vérifient n'écrivent pas » ; `actuary` écrit « rien (avis, issues) » ; `docwriter` écrit `docs/latex/` ; `actuary` « valide le diff du `.tex` une fois ».
  - En B5, `actuary-approfondi` a fourni le texte lui-même : « **117 remplacements** mot pour mot […] : 19 pour #664, 1 pour #666, 70 pour #668, 27 pour les mineurs » (`actuary-2-specification-document.md`, § 0). `docwriter` les a posés mécaniquement : « Les 117 remplacements, K1 à K8c et les sept textes d'`actuary-4` sont appliqués par script » (`docwriter-fin-de-branche.md`, § 1 ; six écarts, § 3). *Vérifié.*
  - Le visa de fin de branche n'a pas relu ces 117 textes : « les 117 textes sont appliqués à la lettre, vérifié par comparaison mécanique. Tout ce qui s'y ajoute a été lu » (`actuary-5-visa.md`, § 2). *Vérifié.*
  - Le même mode se répète ensuite : `actuary-5-editions.json` (28 remplacements, « une fois appliqués tels quels, le visa est plein, sans nouvelle consultation »), `actuary-6` (14), `actuary-7` (8), `actuary-4` (7 et 8). Six fichiers, 182 remplacements comptés : 148 pour le `.tex` (24 le nomment ; 124 n'ont pas de champ de fichier, et la spécification comme le rapport de `docwriter` les donnent pour le `.tex`), 34 ailleurs — suivi (15), `CONTEXT.md` (6), inventaire des non-relus (6), ADR 0005 (4) et 0014 (2), un fichier de test (1). Le texte dicté déborde donc sur ce qu'écrivent `architect` et `coder`. *Vérifié* (décompte des listes JSON).
  - Les regards indépendants ont existé pour une part seulement : `regulatory` sur les textes de #664 (`regulatory-1-controle-664.md`, puis `regulatory-2-conformite-finale.md`) ; `audit`, en revue finale, a lu le diff du `.tex` contre les critères des issues et y a relevé deux défauts de texte (`audit-revue-finale.md`, m1 sur #668 et m2 sur #665), sans juger le fond statistique, qui n'est pas son domaine. Pour les 70 textes de #668, celui de #666 et les 27 mineurs, aucun avis d'un expert du fond autre que leur auteur n'est versé. *Hypothèse* pour ce dernier point : établie par l'index du dossier et par la tête des rapports, non par leur lecture entière.
  - Le visa lui-même montre le risque : l'erreur R9 vient de ce que deux auteurs ont modifié la même phrase et qu'« aucun des deux n'avait relu la suite » (`actuary-5-visa.md`, § 1).
- **Ce que cela change.** Aucun σ_USP ni verdict. Une partie de la théorie de la version (réserve sur la réserve n° 1, portée des sources non lues, Grubbs) porte un « visa d'`actuary` » qui est, pour l'essentiel, la vérification qu'un texte a été bien recopié. La présente revue y remédie si la consultation `actuary` chargée de B5 relit ces textes dans leur contexte : c'est à vérifier dans sa couverture (§ 4).
- **Solutions.**
  1. **Admettre le mode et l'encadrer.** Règle 9 (ADR 0010) : quand `actuary` fournit le texte, la validation du diff revient à un autre regard — `regulatory` pour les passages réglementaires, sinon une consultation neuve qui relit le texte posé dans son contexte, jamais une comparaison mécanique — et la PR dit quels textes ont été dictés. Effet : garde la précision du texte d'`actuary`, rétablit la séparation. Coût : une consultation de plus par branche concernée.
  2. **Revenir à la lettre.** `actuary` spécifie ce qui doit être dit et ce qui ne doit pas l'être ; `docwriter` rédige ; `actuary` valide. Effet : séparation stricte. Coût : davantage de reprises, textes moins exacts au premier jet.
  3. **Maintenir sans règle.** Effet : la règle de séparation reste écrite et non tenue pour le document.
- **Avis du relecteur.** Solution 1. Le mode est efficace et ses textes sont précis ; ce qui manque est le second regard, que la règle de séparation promet au lecteur du dossier. Pour B5, tenir la relecture de cette revue pour ce second regard, à condition que sa couverture le dise.

### O-5 — `docwriter` est rappelé plus souvent que la règle ne le permet, deux jours après qu'elle a été réécrite

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-74 ; ADR 0010, annotation du 23/12/2026 (suite de CV-32) ; `CLAUDE.md`, règle 9. Lié à O-4.
- **Constat et preuve.** L'annotation admet deux exceptions au passage unique : la fiche d'attente d'un test nouveau, et « (b) après la revue finale, un rappel de `docwriter` est de droit ». Dans les branches qui ont suivi (V11, et lignes d'escalade des PR) :
  - B4 : passage complet (09:28), puis une « dernière retouche » qui pose les textes d'`actuary` V-1 à V-4 et la mesure de l'ordre des volumes (`0b40317`, 10:35 ; PR #682), puis un rappel après la revue finale (`8abad60`, 11:06) ;
  - B5 : passage complet (14:00), rappel « visa d'`actuary` » (14:07), rappel de revue finale (14:52), « dernières retouches » (15:13) ; deux passages (#665, #668) sont corrigés trois fois en 75 minutes ; PR #683 : « passage de fin de branche, puis rappels bornés (visa d'`actuary`, revue finale, dernières retouches) » ;
  - B6 : passage complet, réserves d'`actuary` « reprises mot pour mot », puis un rappel après la revue finale.
  La reprise qui suit l'avis d'`actuary` et les « dernières retouches » ne sont prévues par aucun texte. *Vérifié* (heures des commits ; l'ordre réel des relectures entre deux commits n'est connu que par les PR).
- **Ce que cela change.** Aucun résultat. La règle « un passage » est dérogée à chaque branche pour un motif légitime : quand `actuary` valide avec réserves, seul `docwriter` peut corriger le `.tex`. C'est le constat de CV-32, reproduit.
- **Solutions.**
  1. **Écrire l'exception qui manque.** ADR 0010 : (c) après la validation d'`actuary` avec réserves, une reprise de `docwriter` bornée à ces réserves, revue sur son diff ; au-delà d'une reprise par vérification, arrêt et compte rendu. Coût : une annotation.
  2. **Changer la formule.** « Un passage complet, puis des reprises bornées après chaque vérification », au lieu de « passe une fois ». Effet : la règle dit ce qui se fait ; le plafond se perd si on ne l'écrit pas.
  3. **Maintenir** : chaque rappel hors (a) et (b) reste un écart à signaler dans la PR.
- **Avis du relecteur.** Solution 1, plafond compris : les trois vagues de B5 sur les mêmes passages sont le signe qu'il en faut un.

### O-6 — La date de consultation des sources affichée par le document ne peut plus avancer : sa règle la lie à des jalons qui n'existent plus

- **Nature** : décision à reconfirmer (le contexte a changé).
- **Importance** : normale.
- **Objet** : D-114, D-72, D-173 ; signalements R-39 et R-35. `docs/latex/CONVENTIONS.md`, l. 198 (E11) ; `.claude/agents/docwriter.md`, l. 67 ; `docs/latex/doc_tests_usp.tex`, l. 53.
- **Constat et preuve.**
  - `\dateconsultation` vaut « 25~novembre 2026 » (`.tex`, l. 53) et date sept passages : état des orientations EIOPA-BoS-25/249, avis de conformité de l'ACPR, question 2580, règlement d'exécution 2015/498, versions du code des assurances « en vigueur au » (l. 11181, 22589, 22639, 22645, 22659, 22670, 22681). *Vérifié.*
  - E11 : « Elle ne se déplace qu'aux jalons (JS2, JS3) et à S11 ». Or « plus aucun jalon n'est prévu » (ADR 0021, annotation du 24/12/2026, m-74). Sous la règle actuelle, la date ne bougera plus. *Vérifié.*
  - La veille a pourtant eu lieu les 24 et 26/12 ; la PR #684 note : « `\dateconsultation` n'est pas déplacée : B6 n'est pas un jalon. » Le document en version 5.7, daté du 26 décembre, constate donc un état des sources au 25 novembre. Ce n'est pas faux ; c'est en retard d'un mois, et le retard croîtra jusqu'à la remise, après le 30.1.2027.
  - E11 exige, pour déplacer la date, une consultation de **chacune** des sources. Le 26/12, l'avis de l'ACPR n'était pas consultable (HTTP 403), et le code des assurances est suivi par les incréments de la base LEGI, « qui tiennent lieu de Légifrance » (commentaire 8088791714 de la PR #684) : cette substitution n'est écrite que dans des commentaires de PR.
  - Depuis B6, l'outil emploie les deux écarts-types du règlement d'exécution 2015/2013 dans un σ_USP (ADR 0024). E11 note que l'entrée de cet acte n'est « pas ancrée tant que la date reste au 25/11/2026 (acte non consulté ce jour-là) ». *Vérifié* sur le texte d'E11 ; l'entrée de la bibliographie n'a pas été relue.
  - Le point est connu (PR #681, mineur écarté ; handoff : « à régler avec #678 ») mais n'a reçu aucune décision.
- **Ce que cela change.** Ni résultat ni verdict. La date des sources lue par l'ACPR dans le document de la version étiquetée, et la règle que suivra `docwriter` au gel.
- **Solutions.**
  1. **Déplacer la date au gel de chaque version et avant la remise**, après une séance où chaque source d'E11 est consultée ; les sources inaccessibles en session cloud le sont par le mainteneur ou par une session enfant ; E11 et la fiche `docwriter` remplacent « jalons » par « gel d'une version, remise » ; E11 dit si un incrément LEGI vaut consultation. Coût : une séance complète de veille au gel, un commit `docs:` et un commit `claude:`.
  2. **La déplacer à chaque veille complète de fin de branche.** Effet : date toujours fraîche. Coût : une source inaccessible bloque la date sans que ce soit visible ; davantage de retouches du préambule.
  3. **Maintenir** : la date reste au 25 novembre 2026 jusqu'à nouvel ordre, et la note de remise le dit.
- **Avis du relecteur.** Solution 1, à décider maintenant puisque #678 est dans cette revue si elle clôt la version. Y joindre une ligne de `CONVENTIONS.md` pour `\versiondoc`, relevée à chaque branche par simple usage (D-72).

### O-7 — Le handoff est redevenu un fichier du dépôt, alors que trois textes disent qu'il n'en existe pas

- **Nature** : décision à reconfirmer (décision du mainteneur du 26/12, contraire à une règle écrite le 23/12).
- **Importance** : normale.
- **Objet** : D-176 ; D-81 (écarts 1 à 3). `docs/handoff.md` ; `CLAUDE.md`, « Git et GitHub » ; `docs/agents/revue-de-version.md`, étapes 1, 2 et 9 ; ADR 0023, l. 12 et l. 192-194.
- **Constat et preuve.**
  - `CLAUDE.md` : handoff « en commentaire de la PR de la branche de travail […] ; sans PR ouverte, demander où le déposer, sans rien écrire ». Le mainteneur a répondu : un fichier, par la PR #687. La règle a donc été suivie.
  - Mais le résultat contredit trois textes : l'ADR 0023 (« `docs/handoff.md` […] n'existent pas ici », l. 12 ; écarts 1 à 3, l. 192-194) ; la procédure, étape 1 (« leurs commentaires (les handoffs y sont) ») et étape 9 (« Handoff : en commentaire de la PR ») ; la phrase retirée de `CLAUDE.md` en B1 (« ni `docs/handoff.md` ni `docs/agents/handoff.md` ici »). La rubrique 1 de la présente revue cite déjà « Handoff : `docs/handoff.md` ». *Vérifié.*
  - Le fichier est dans `main` et déjà périmé : « `main` est à `78989c4` », « Aucune branche de travail n'est ouverte » (l. 7-8), alors que `main` est à `568f802` et que cette revue est ouverte. Rien ne dit quand il se retire ni qui le tient à jour. *Vérifié.*
- **Ce que cela change.** Aucun résultat. Une session qui reprend lit un fichier de `main` qui décrit un état passé, sans date de péremption ; l'inventaire d'une revue future ne sait pas s'il doit chercher les handoffs dans les PR, dans le fichier, ou dans les deux.
- **Solutions.**
  1. **Cas unique, fichier retiré.** Le fichier est supprimé sur cette branche (son contenu est consommé), la règle reste « commentaire de PR ; sans PR, demander », et l'ADR 0023 reçoit une annotation : un handoff en fichier, sur instruction expresse, se retire au premier commit de la branche suivante ; l'export de l'étape 1 le lit dans l'historique. Coût : un `git rm` et quelques lignes.
  2. **Fichier permanent.** `docs/handoff.md` devient la forme unique, réécrit à chaque handoff ; `CLAUDE.md`, la procédure (étapes 1, 2, 9) et l'ADR 0023 sont accordés. Effet : un seul endroit à lire. Coût : chaque handoff devient un commit, donc une PR quand aucune branche n'est ouverte ; un fichier de `main` toujours un peu en retard.
  3. **Maintenir** : le fichier reste, périmé, et les textes restent contradictoires.
- **Avis du relecteur.** Solution 1. Le commentaire de PR convient à ce qu'est un handoff, un état daté ; le fichier n'a servi que parce qu'aucune PR n'était ouverte.

### O-8 — Une consultation Fable reprise trois fois compte pour une seule au plafond

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-171 ; `docs/agents/routage.md`, § 5.2 ; PR #684.
- **Constat et preuve.**
  - § 5.2 : « Par question : au plus une relance ciblée » ; « Par branche de travail : au-delà de 3 consultations Fable (ADR compris), accord du mainteneur ». Le glossaire définit une consultation comme « un appel de l'outil `Agent` ».
  - PR #684, lignes d'escalade : ADR 0024 sur Fable, « deux relances bornées » ; « Fable : 1 sur 3 ». Bilan du journal, même PR : `architect-approfondi`, `claude-fable-5-2`, 1 consultation, **3 reprises**, 78 appels au modèle, contexte maximal 409 690 tokens, 18 896 s. *Vérifié* ; les deux nombres de reprises ne concordent pas.
  - L'une des reprises a servi à consigner l'état après le visa (ADR 0024, « État au 25/12/2026 », « sur relance bornée de la session »), tâche que la matrice du § 3 confie à la routine ou au jugement sur Opus. *Vérifié* sur l'en-tête de la rubrique.
- **Ce que cela change.** Aucun résultat. Le plafond de trois est un garde-fou voulu par le mainteneur (ADR 0013) ; compté par appel, il ne borne ni le nombre de questions portées à Fable ni la nature des tâches qui lui sont confiées par reprise.
- **Solutions.**
  1. **Compter par question.** § 5.2 : une reprise d'une consultation Fable sur une question nouvelle compte pour une consultation ; une consignation ne se fait jamais par reprise d'une consultation Fable. Coût : deux lignes.
  2. **Maintenir le décompte par appel, et l'écrire.** Effet : conforme au glossaire ; le plafond reste contournable par reprises, en le sachant.
  3. **Mesurer par le journal** (appels, durée) plutôt que par le nombre de consultations. Coût : un seuil à choisir sans base.
- **Avis du relecteur.** Solution 1. Constat de faible portée : il ne met en cause ni l'ADR 0024 ni son contenu.

### O-9 — Le script qui juge la batterie sous Windows affiche « relevé ACCEPTÉ » même quand la seconde condition d'acceptation a échoué

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-129 ; ADR 0006, annotation du 24/12/2026, point 4 ; `tests/juger_batterie_windows.R`, l. 62-66, 99-103, 770-771, 792.
- **Constat et preuve.**
  - ADR 0006, point 4 : la batterie unitaire complète « doit être verte » ; « Le script du point 1 ne la juge pas » ; « La batterie sous Windows n'est acceptée que si les deux conditions sont remplies. »
  - Le script : « n'est pas jugée ici : un rappel est imprimé juste après le verdict. Toute autre commande de `codes_de_sortie.txt` en code non nul est signalée par un avertissement, sans effet sur le verdict ni sur le code de sortie » (l. 62-66). Il lit donc le fichier où l'échec de la batterie unitaire serait consigné, et imprime tout de même « VERDICT : releve ACCEPTE », code 0 (l. 770, 792). *Vérifié* par lecture ; non exécuté.
  - Ni le script ni la batterie unitaire sous Windows n'ont encore tourné en conditions réelles (inventaire R, « Jamais exécuté »). Leur premier emploi sera le gel de la version (#678), en une visite au poste.
- **Ce que cela change.** Aucun résultat. Au gel, la personne au poste lit un verdict « ACCEPTE » et un code 0 qui ne couvrent qu'une condition sur deux ; la seconde repose sur une ligne de rappel. C'est le genre de contrôle à la main que CV-24 voulait remplacer par du code.
- **Solutions.**
  1. **Un seul verdict pour les deux conditions.** Le script exige dans `codes_de_sortie.txt` la ligne de `tests/test_unitaires.R` avec le code 0 ; absente ou non nulle : refus. Garde contre la comparaison vide et cas négatif exécuté (Q-79-5). Coût : un commit `tests:`, circuit 3, avant le gel ; l'ADR 0006 est annoté.
  2. **Garder la séparation, changer les mots.** Le verdict devient « reproductibilité : ACCEPTEE » et le rappel « batterie sous Windows : non jugée ici, seconde condition à vérifier » ; le code de sortie reste 0. Coût : quelques chaînes et leur test.
  3. **Maintenir.**
- **Avis du relecteur.** Solution 1 si le format de `codes_de_sortie.txt` le permet sans refonte (question à `audit`, § 4), sinon solution 2. À faire avant le gel dans les deux cas.

## 3. Défauts mineurs

| N° | Emplacement | Défaut |
|---|---|---|
| m-1 | `docs/handoff.md:7-8` | « `main` est à `78989c4` », « Aucune branche de travail n'est ouverte » : périmé depuis `568f802` et l'ouverture de #688 (sort réglé par O-7). |
| m-2 | `docs/adr/0023-revue-de-version.md:12`, `:192-194` ; `docs/agents/revue-de-version.md:44`, `:124` | disent `docs/handoff.md` absent et les handoffs en commentaires de PR ; le fichier existe depuis `df9f434` (O-7). |
| m-3 | `.claude/agents/docwriter.md:67` ; `docs/latex/CONVENTIONS.md:198` | « jalons (JS2, JS3, S11) » : terme sans objet depuis l'ADR 0021 annoté (O-6). |
| m-4 | `docs/latex/CONVENTIONS.md` | aucune règle pour `\versiondoc` (D-72) : l'usage « une version par branche qui change le `.tex` » n'est écrit que dans `docs/suivi-documentation/IV.md`. |
| m-5 | `docs/adr/0023-revue-de-version.md`, annotation du 24/12/2026, point 4 | le précédent de B4 (verdict changé, ligne de test devenue diagnostic, numéro mineur gardé : E-24/12 (B4, séance), 3) n'est pas au tableau ; les cas (a) et (c) y restent donnés « non tranchés ». |
| m-6 | PR #680 ; fiche du plan, ligne B2 (« un seul commit `moteur:` de commentaires ») | trois commits (`7036ff9`, `dce0ed4`, `275c5a8`) ; l'écart n'est dit nulle part (D-112). Sans effet (V1). |
| m-7 | `docs/feuille-de-route.md`, § 8, ligne « 4.0.0 » | à la clôture, la ligne devra dire que la version relue sous « 4.0.0 » est close et étiquetée 4.1.0 ; aujourd'hui seule une note datée sous le tableau le dit. |
| m-8 | PR #684, lignes d'escalade | « deux relances bornées » pour la consultation Fable, quand le bilan du journal de la même PR en compte trois (O-8). |
| m-9 | `tests/tableau_perequation_entiere.R:665` ; `tests/tableau_refus_xiv1.R:472` | la phrase « Le mainteneur a accordé le 25/12/2026 […] son visa » est écrite en dur : toute relance l'imprime, quel que soit le moteur de l'arbre de travail (question à `audit`, § 4). |
| m-10 | `.claude/skills/verifier-reproductibilite/SKILL.md:44` | demande à la fois de retirer les tests d'interface du commit `moteur:` et une CI verte à ce commit ; incompatible quand un test d'interface dépend d'un message du moteur (O-2, écart 3). |
| m-11 | `docs/agents/routage.md:112` | le plafond de trois consultations ne dit pas comment se compte une reprise (O-8). |
| m-12 | `CLAUDE.md`, « Veille réglementaire » | ne dit pas que les incréments LEGI de la DILA tiennent lieu de Légifrance quand celui-ci est inaccessible ; l'usage n'est écrit que dans deux commentaires de PR (R-35 ; O-6). |

## 4. Questions pour un autre relecteur

- **`actuary` (relecture de B5, préfixe AR-)** — O-4. Les 182 remplacements dictés par `actuary-approfondi` en B5, dont 148 au `.tex` (`docs/revues/20261225-b5-document-et-mesures/actuary-{2,4,5,6,7}-editions*.json`), dont les 117 que le visa n'a contrôlés que par comparaison mécanique, ont-ils été relus dans leur contexte par ta consultation ? Le dire dans ta couverture : c'est le seul second regard de fond sur les 70 textes de #668, celui de #666 et les 27 mineurs.
- **`audit` (étape 7)** — trois points de code :
  1. `tests/tableau_perequation_entiere.R` : les contrôles du script lient-ils assez les valeurs pour que la phrase de visa écrite en dur (l. 665) ne puisse pas accompagner des σ_USP différents de ceux visés ? Le coefficient c et l'écart-type de l'acte sont-ils lus dans le moteur de l'arbre de travail ou fixés par le script ? Même question pour `tests/tableau_refus_xiv1.R:472`.
  2. `tests/juger_batterie_windows.R` : comportement réel quand `codes_de_sortie.txt` porte un code non nul pour `tests/test_unitaires.R`, et faisabilité de la solution 1 d'O-9.
  3. `.claude/outils/fiches_jumelles.sh` : le contrôle de `autoCompactWindow` porte sur la présence, non sur la valeur que fixe `routage.md`, § 2 (R-24).
- **`regulatory`** — O-6. Un incrément de la base LEGI sans occurrence des articles R. 352-5 et R. 356-19 vaut-il « consultation » de ces articles au sens d'E11 ? L'entrée du règlement d'exécution (UE) 2015/2013 dans `sec:biblio` doit-elle être ancrée à `\dateconsultation` maintenant que ses deux écarts-types entrent dans un σ_USP ?
- **`architect` (lot T-)** — R-89 : la règle « tout contrôle d'un script de tableau est un motif nommé, avec un cas négatif » n'est écrite dans aucune règle du projet ; si la décision est confirmée, elle est à consigner à l'étape 9.
- **`app-review` (étape 7)** — D-94 : la mesure au navigateur comme point d'arrêt, côté interface.

## 5. Retour

- **Statut** : `complet` sur les 52 décisions et les deux familles de signalements du lot, sous les lectures partielles du § 1.1. Ce qui manque pour une lecture intégrale : le texte de cinq lignes du § 4 de la feuille de route (B5 et B6, hors visas), trois paragraphes d'état de la fiche du plan, les corps entiers des PR #679 à #683, le texte des entrées de `CONTEXT.md` autres que « Version ».
- **Résultat** : 42 décisions confirmées, 10 renvoyées ; 9 constats de version, tous des décisions à reconfirmer, d'importance normale ; 12 défauts mineurs. **Aucun constat ne met en cause un σ_USP, un verdict ou une p-value** : les vérifications V1 à V8 confirment que le moteur entré est celui des tableaux visés.
- **Preuves** : § 1.1 (V1 à V11) et, par constat, les citations avec `fichier:ligne`. *Vérifié* : tout ce qui est marqué ainsi, par lecture du fichier à la tête `de314bd` ou par commande. *Hypothèse* : O-4, absence d'avis d'un expert du fond autre que l'auteur sur les textes de #668, #666 et des mineurs (index du dossier et tête des rapports). *Non vérifié* : le comportement à l'exécution de `juger_batterie_windows.R` (O-9) ; le contenu du test intermédiaire (O-2, écart 3) ; les batteries (aucune relancée).
- **Informations manquantes** : le texte exact des questions de visa posées au mainteneur (absent du dépôt) ; l'heure exacte du visa de #670, connue seulement par l'encadrement des commits (entre 21:36 et 22:30 UTC le 25/12).
- **Décisions non résolues** (au mainteneur) :
  1. sort de `claude/regeneration-670` (O-3) ;
  2. règle de déplacement de `\dateconsultation`, avant le gel (O-6) ;
  3. au gel (#678), confirmation du numéro 4.1.0 en connaissance de trois faits : verdict de Bartels et p-values de famille et globale changés depuis `v4.0.0` (D-11) ; type du champ `activite_perequation` élargi, avec la réserve sur `isTRUE()` (D-157) ; condition de compatibilité à rejouer sur le moteur gelé (D-156) ;
  4. avant #676, les deux cas de moment du relèvement et les cas de rang que l'ADR 0023 laisse ouverts (D-133).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR touchés si les solutions recommandées sont retenues — 0006 (O-9), 0007 (O-3), 0010 (O-4, O-5), 0011 (O-2), 0013 (O-8), 0023 (O-7) ; aucun invariant de `CLAUDE.md`, « Architecture » ; aucun contrat partagé ; aucun changement de résultat ; aucun désaccord avec un autre relecteur connu à ce stade.
- **Prochaine action recommandée** : report des constats par la session (rubrique 3), en présentant O-2 et O-3 à la suite (même cause), puis O-4 et O-5 ; vérifier dans le rapport d'`actuary` sur B5 la réponse à la question du § 4 avant la première séance.
