# Revue finale complète de B1 (`claude/regles-de-travail`, PR #679) : `git diff origin/main...da9f1b4`

*Rédigé par l'agent audit (IA), le 23/12/2026. Lecture seule : aucune écriture dans le dépôt ; essais dans des clones jetables.*

## Verdict : conforme avec réserves

Aucun constat bloquant. Aucune décision du mainteneur n'est contredite. Les règles se lisent ensemble sans contradiction de fond, sauf deux écarts entre fiches et règles (C1, C2), déjà corrigés après `da9f1b4`.

Trois conditions sont à lever avant la sortie du brouillon :
1. la trace de la sonde des fiches dans la PR (R1) ;
2. la confirmation par le mainteneur du lieu d'attente du code (R2) ;
3. les 17 cases de #672 (R3).

S'y ajoute la correction de m-39 : la ligne écrite cite un fichier inexistant (M1).

**La branche a avancé pendant la revue.** Quatre commits locaux suivent `da9f1b4` : `b71d4a9` (feuille de route), `a7e0b12`, `6659b0a`, `f9273e7`. À ma lecture, la tête de la PR était encore `da9f1b4`. Mon verdict porte sur `da9f1b4`. J'ai lu le diff des trois commits `claude:` et essayé la garde de `a7e0b12`, sans y voir de contradiction. Ce n'est pas leur revue sur diff, que la règle 10 exige.

## 1. Critères d'acceptation

**#645**

| Critère | Verdict | Preuve |
|---|---|---|
| Aucune marque « À ADAPTER » | satisfait | `git grep` sur `docs/agents`, `CLAUDE.md`, `CONTEXT.md`, `.claude`, `README.md`, `.github` : vide. Reste une mention historique dans le corps de l'ADR 0023 |
| Aucun renvoi à un fichier absent | satisfait | Chemins ajoutés contrôlés par script. Seul absent dans la procédure : `docs/revue-de-version.md`, créé à l'étape 1 |
| Sept écarts de CV-33 soldés | satisfait | Tableau de l'ADR 0023, confronté un à un à `revue-de-version.md` (étapes 1, 2, 9 ; « Suites ») et à l'ADR 0007 |
| Base du diff et remise à zéro | satisfait | `revue-de-version.md:178` et `:193` ; ADR 0023, points 18 et 26 |
| ADR 0023 et 0007 annotés (m-87, m-90) | satisfait | `f0e9e24`, `d15641b` |
| L'étiquette suit la revue qui clôt | satisfait | `revue-de-version.md:126`, conforme à l'amendement A1 : gel après la revue finale, batterie, garde `git diff --quiet`, rien si un second plan suit |
| Tranche des mineurs hors décompte | satisfait | ADR 0007, annotation du 23/12, point 3 |

**#646**

| Critère | Verdict | Preuve |
|---|---|---|
| Trois rangs et la phrase dans `CLAUDE.md` | satisfait | « Approbation des changements de résultats » et « Régime du visa » |
| Une ligne dans la fiche `architect` et dans la skill | satisfait | `architect.md`, « Supervision » ; `SKILL.md:40` |
| Lieu d'attente sans régénération | satisfait, **décision à confirmer** (R2) | `CLAUDE.md:169` ; ADR 0011, annotation du 23/12, point 3 |
| `fiches_jumelles.sh --verifier` à 0 | satisfait | Code 0 sur `da9f1b4` et sur `f9273e7` ; cas négatif : code 1 |
| Portée de « un seul commit » | satisfait | `CLAUDE.md:170` |

**#647**

| Critère | Verdict | Preuve |
|---|---|---|
| Sonde au § 2 et exécutée une fois, trace dans la PR | **règle écrite ; trace absente** (R1) | `routage.md:31` ; PR : 0 commentaire |
| Trois cases au gabarit | satisfait | `pull_request_template.md:26-28` |
| Date butoir et sessions enfants | satisfait | `CLAUDE.md:44` et `:53`, conformes à D-86 et D-178 |
| Modèle servi « vérifié… sinon non vérifiable » | satisfait | `routage.md`, § 7 |
| Point d'étape hors branche, mesure au navigateur | satisfait | `routage.md`, § 3 ; fiches `architect` et `app-review` |
| #647 en dernier, sonde dernier acte sur toutes les fiches modifiées | **partiel** (R1) | Ordre des commits tenu ; sonde non tracée, et cinq fiches modifiées depuis |

**#648**

| Critère | Verdict | Preuve |
|---|---|---|
| Annotation datée | satisfait | ADR 0018 |
| Ligne de `CONTEXT.md` | satisfait | « Problème marquant » |
| Un exemple par règle | satisfait | #620 (0,023 contre 0,010 ; ]0,010 ; 0,046]) exact au corps de l'issue. Les trois notices sont bien [P] dans `inventaire-non-relu.md` (l. 58, 61, 68) et leurs labels existent |

**#649**

| Critère | Verdict | Preuve |
|---|---|---|
| ADR 0010, cas (a) et (b) | satisfait | Annotation du 23/12 ; `a5f94f9` et `f06c484` vérifiés |
| Ligne de la règle 9 | satisfait | `CLAUDE.md:151` |

*Faisabilité du cas (a), essayée* : fiche `fiche:bartels` vidée de ses rubriques dans un clone, puis `concordance_doc_moteur.R --strict` : code 0, « BILAN : 0 ecart(s) ». Une fiche d'attente aux rubriques vides passe donc la CI de concordance.

## 2. Les 17 lignes « B1 » de #672

| Ligne | Verdict | Fait vérifié | Commit |
|---|---|---|---|
| m-15 | corrigée, réserve M2 | Trois journaux absents de `git ls-files` | `f0e9e24` |
| m-39 | **mal corrigée** (M1) | Valeurs exactes (3,4e-6, § 1.2), chemin faux | `f0e9e24` |
| m-56 | corrigée | `wc -l` : 23 722 | `bc093d0` |
| m-63 | corrigée | Trois emplacements annotés, leçon (i) comprise | `f0e9e24` |
| m-65 | corrigée | `4826b49` et `927aadd` inaccessibles ; reprise dans `4d7e0b2` attestée par son message ; `4d7e0b2` dans `main` | `f0e9e24` |
| m-68 | corrigée | `ef0c248` porte bien la mesure sous Chromium | `f0e9e24` |
| m-72 | corrigée | Trois emplacements ; étiquettes datées 18/11 20:11:33Z | `f0e9e24` |
| m-80, m-81, m-82 | corrigées | Relues dans `routage.md` et l'ADR 0015 | `f0e9e24` |
| m-83 | corrigée | Fiches à 60 ou 80, aucune à 40 | `f0e9e24` |
| m-84 | corrigée | `gh issue list` et `gh pr view` : HTTP 403 (GraphQL) ; `gh api` fonctionne | `f0e9e24` |
| m-85 | corrigée | 4 306 183 et 312 718 octets | `bc093d0` |
| m-86 | corrigée | Fins de mission de `regulatory` et `architect` | `bc093d0` |
| m-87 | corrigée | `db9cf75` est du 23/12 | `f0e9e24` |
| m-90 | corrigée | `141f423` (parent `5c52a2d`) et `51d3fbc` vérifiés par l'API ; branche absente de `git ls-remote` | `f0e9e24` |
| m-91 | corrigée | `CONTEXT.md`, « Consultation » | `f0e9e24` |

## 3. Conditions à lever avant la sortie du brouillon

**R1 — majeur tant que non levé. Sonde des fiches non tracée, et à refaire sur cinq fiches.**
- **Emplacement** : PR #679 ; `docs/agents/routage.md:31`.
- **Preuve** : `gh api …/issues/679/comments --jq length` rend 0, et le corps de la PR annonce la sonde sans résultat. Le journal local montre quatre appels d'un seul tour, terminés vers 20:13 UTC (`app-review`, `regulatory`, `architect`, `architect-approfondi`). Ce sont probablement les sondes (hypothèse). `6659b0a` et `f9273e7` ont ensuite modifié `docwriter`, `audit`, `actuary`, `actuary-approfondi` et `app-review`.
- **Effet** : `Closes #647` fermerait une issue dont un critère n'est pas rempli.
- **Correction** : refaire la sonde sur ces cinq fiches. Noter dans la PR une ligne par fiche, celle de `regulatory`, `architect` et `architect-approfondi` comprise. Coller le bilan du journal, comme la branche l'impose désormais.

**R2 — décision du mainteneur. Le lieu d'attente du code sans régénération est un choix de la session.**
- **Emplacement** : `CLAUDE.md:169` ; `SKILL.md:40` ; ADR 0011, annotation du 23/12, point 3, « Statut ».
- **Preuve** : l'ADR écrit « À confirmer par le mainteneur avant la fusion », et le message de `76d9608` le redit. Mais `CLAUDE.md` et la skill l'énoncent comme acquis, et le corps de la PR n'en dit rien.
- **Effet** : c'est un choix entre options, donc de rang (a) selon la règle que la branche écrit. Une fusion sans question serait un visa implicite.
- **Correction** : poser la question, puis remplacer « À confirmer » par la décision datée.

**R3 — condition. Les 17 cases B1 de #672 ne sont pas cochées.** Le critère de l'issue les demande avec leur SHA avant la sortie du brouillon ; les SHA sont au § 2. Pour m-39, citer le commit qui corrigera M1.

## 4. Constats

### Corrigés après `da9f1b4`, à confirmer sur leur diff

**C1 — majeur. La fiche `docwriter` ignorait les deux exceptions de la règle 9.** `.claude/agents/docwriter.md:19` bornait le commit M32 aux « noms et décomptes signalés ». Une fiche d'attente ou un rappel aurait contredit la fiche. Corrigé par `6659b0a`.

**C2 — mineur. Les fiches `audit` (l. 25), `app-review` (l. 23) et `actuary` (l. 44) ne connaissaient pas la revue ciblée** : « tout le code… pas un diff ». Corrigé par `f9273e7`.

**C3 — mineur. Le contrôle de la skill venait trop tard** (`SKILL.md:40`). `git diff --quiet <tête visée> HEAD` n'était lu qu'après le dernier commit poussé, alors que l'écart est alors dans l'historique, qu'on ne réécrit pas. Corrigé par `a7e0b12`, qui contrôle l'index avant tout commit.

### Ouverts (absents aussi des trois commits `claude:` suivants)

**M1 — mineur. Chemin inexistant.** `docs/revues/20261129-s11-cloture/synthese.md:46` cite `docs/revues/20261223-revue-version-4.0.0actuary-7-relecture-sources-validation.md` : il manque la barre oblique (`ls` : « No such file »). Toujours présent à `f9273e7`. **Correction** : `…-4.0.0/actuary-7-…`.

**M2 — mineur. Consigne de reproduction incomplète.** `verification-ctl379/LISEZMOI.md`, note du 23/12 : « adapter `SP`, puis relancer `verif_ctl379.R` ». La comparaison au brut (240 / 240) vient de `compare_brut.R`, qui a son propre `SP` et lit le `.rds` écrit par le premier. **Correction** : « adapter `SP` dans les deux scripts, relancer `verif_ctl379.R` puis `compare_brut.R` ».

**M3 — mineur. Restes de « tout le code » sans la revue ciblée.** `routage.md:55` (« nouvelle revue de version en dernier »), `routage.md:193` et `CLAUDE.md:163`. **Correction** : ajouter « ciblée » à la première ligne, et « (revue ciblée : voir la procédure) » aux deux autres.

**M4 — mineur. `README.md:309`** résume les réglages de la revue de version sans `app-review` sur Opus ni `/code-review` (CV-36). Rien de faux, mais incomplet. **Correction** : une demi-phrase.

**M5 — mineur. `CLAUDE.md:48`** recopie les critères de l'ADR 0018 sans l'extension d'E5 aux textes non lus. Une session qui ne lit que `CLAUDE.md` écarterait encore le cas de CV-21. **Correction** : ajouter « ou un contenu prêté à un texte non lu ».

**M6 — mineur. ADR 0023, l. 10** : « Correspondances dans ce dépôt, ici et dans `docs/agents/revue-de-version.md` ». L'annotation du même ADR dit que la procédure se suit désormais sans table. **Correction** : une note datée à cette ligne.

**M7 — mineur, fidélité. Rang (b) du visa** (`CLAUDE.md:174`) : « la session consigne dans la PR chaque condition et sa vérification » n'est pas dans la décision CV-30, et ni le commit ni la PR ne le signalent. L'ajout est raisonnable. **Correction** : le dire dans la PR, avec la question de R2.

## 5. Cohérence et fidélité

- **Numérotation** : l'étape 9 passe de six à sept points. Le renvoi du plan de correction est ajusté (« points 2 à 7 sauf le point 5 »), et les renvois de `ci.yml` et des fiches (étapes 2, 4, 7, 9) restent justes.
- **`ci.yml`** : les deux affirmations de la skill sont exactes. La CI ne tourne pas sur une branche sans PR (`push` limité à `main`), et un nouveau push annule l'exécution en cours de la PR (`cancel-in-progress`).
- **Décisions** : CV-3, 12 (règle), 21 (critère E5), 29 à 34, 36 à 38, A1, A5, A6 et A11 sont retranscrites sans affaiblissement. Seuls ajouts non issus des décisions : R2, signalé dans l'ADR 0011, et M7, non signalé.
- **M30** : l'annotation est compatible avec les points 1 à 6 (branche éphémère sans `.rds`, sans PR, jamais fusionnée).

## 6. Commandes de la skill, dans un clone jetable

| Cas | Code |
|---|---|
| Forme de `da9f1b4` : seul `README.md` changé | 0 |
| `.rds` de référence changé (exclu) | 0 ; 1 sans l'exclusion |
| `R/engine.R`, `app.R` ou `tests/outils_tests.R` changé | 1 pour chacun |
| SHA inconnu | 128, donc refus |
| Deux commits : après `moteur:` seul, puis après `app:` | 1, puis 0 |
| Garde de l'étiquette, `DESCRIPTION` changé | 1 |
| Forme de `a7e0b12` (index) : égal, puis différent | 0, puis 1 |

## 7. Commits

- **Mots-clés de fermeture** : aucun dans `git log origin/main..da9f1b4 --format=%B`. Le contrôle `mots-cles-fermeture` est vert, et le corps de la PR porte cinq lignes `Closes`, une par issue.
- **Auteur et pieds** : `Claude <noreply@anthropic.com>` sur les neuf commits, auteur et validateur ; `Co-Authored-By` et `Claude-Session` présents partout.
- **Préfixes** : admis. Quelques commits réunissent `docs/` et `CLAUDE.md` ou une fiche (`0d51a57`, `76d9608`, `d15641b`), ce que le découpage par issue explique.

## 8. Lu, exécuté, non fait

- **Lu** : le diff entier. En entier aussi : `docs/agents/revue-de-version.md`, le corps de l'ADR 0023, les issues 645 à 649 et 672, les fiches CV visées de l'état final et `architect-6`. Par passages : `routage.md`, les ADR 0007, 0010, 0011 et 0018, la skill, `ci.yml`, `README.md` et `architect-5`. Non lu en entier : la feuille de route (lignes modifiées et recherches ciblées) et l'ADR 0021 (non modifié, seulement confronté par ses citations).
- **Batteries** : non relancées, car `git diff --quiet origin/main da9f1b4 -- R app.R tests DESCRIPTION docs/latex .github/workflows` rend 0. La CI de `da9f1b4` est verte pour la reproductibilité et la concordance, le LaTeX, les fiches et le lot 3 ; les **lots unitaires 1 et 2 étaient encore en cours** à ma dernière lecture, à vérifier.
- **Questions pour `actuary`** : aucune.
- **Constats hors périmètre (ADR 0018)** : aucun.
