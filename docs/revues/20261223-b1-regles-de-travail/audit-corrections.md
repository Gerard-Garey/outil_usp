**Sonde de fiche** (recopiée de mes consignes système avant tout outil) :

« **Audit de version** — en revue de version (`docs/agents/revue-de-version.md`, étape 7) : **tout le code et les tests de la version**, pas un diff (dans une revue ciblée qui suit un plan de correction : le diff des branches de correction, sauf si le brief te dit que l'audit complet n'a pas encore eu lieu), contre la théorie arrêtée que te désigne le brief, et le diff des corrections de l'étape 6 qui touchent les règles du projet ou `docs/exigences.md` ; les décisions de l'inventaire qui te sont attribuées, celles du mainteneur comme les autres ; batteries complètes, scénarios adverses, reproductibilité. »

Elle concorde avec `.claude/agents/audit.md:25`, version de `f9273e7`.

# Audit léger de B1, `da9f1b4..fc767e9`

**Tête relue : `fc767e928a213fcbcd3159e2e7edec1f6fdb1fae`**, sept commits, celui des trois réponses du mainteneur compris.

## Verdict : conforme avec réserves

Aucun constat bloquant ni majeur. C1 à C3 et M1 à M6 sont soldés. La procédure de la skill s'exécute dans l'ordre écrit, avec un geste non écrit (N1). Il reste quatre mineurs, tous de rédaction.

## Constats de la revue finale

| Constat | État | Preuve |
|---|---|---|
| C1 | soldé | `docwriter.md:19` : fiche d'attente et rappel, conformes à l'annotation de l'ADR 0010 |
| C2 | soldé | `audit.md:25`, `app-review.md:23`, `actuary.md:44` et sa jumelle ; accord avec `revue-de-version.md:196` ; `fiches_jumelles.sh --verifier` : 0 |
| C3 | soldé, voir N2 | Contrôle sur l'index avant tout commit (`SKILL.md:43`), essayé |
| M1 | soldé | Le chemin cité existe |
| M2 | soldé | `compare_brut.R:1-2` a son `SP` et lit le `.rds` écrit par `verif_ctl379.R:40` |
| M3 | soldé | `routage.md:55` et `:193`, `CLAUDE.md:163` |
| M4 | soldé | `README.md:309` |
| M5 | soldé | `CLAUDE.md:48` |
| M6 | soldé | ADR 0023, l. 10 |

- **M7 et R2** : le mainteneur a répondu ; c'est transcrit dans l'ADR 0011 (l. 244) et dans la feuille de route (§ 4, E-23/12 (B1)).
- **R1** : la sonde est tracée dans le corps de la PR ; il manque la ligne `audit`, que la citation ci-dessus permet de remplir.
- **R3** : les 17 cases B1 de #672 sont cochées.

## Essai de la procédure (clone jetable, dépôt distant local)

Changement d'essai : un `detail` de `R/engine.R`, deux tests unitaires, `app.R` et un script suivi.

| Étape | Résultat |
|---|---|
| 1. Branche éphémère, deux commits poussés | fait |
| 2. Patch de cinq `.rds` dans l'arbre, puis `test_reproductibilite.R` | code 0, 7 cas |
| 2. `git restore tests/reference` | arbre propre |
| 3. `cherry-pick -n W..visée`, puis les deux contrôles | 0 et 0 |
| 3. Cas négatifs : `app.R` modifié non indexé, puis indexé | refusé par le 2e contrôle, puis par le 1er |
| 4. Patch refait, commit `moteur:` poussé | fait, **après `git restore --staged app.R`** (N1) |
| 4. Commit `app:` poussé, branche éphémère supprimée | fait |
| État final | `git diff --quiet <visée> HEAD …` : 0 ; `comparer_references.R` : 7 cas conformes |

**Non essayé** : la CI entre les deux commits et la batterie unitaire sur le changement d'essai.

## Constats nouveaux

**N1 — mineur. Le commit `moteur:` emporte `app.R` si l'on suit le texte à la lettre.**
- **Emplacement** : `.claude/skills/verifier-reproductibilite/SKILL.md:44`.
- **Preuve** : après l'étape 3, `git commit --dry-run --short` liste `M  app.R` avec `R/engine.R` et les `.rds`.
- **Correction** : ajouter « si l'interface change, `git restore --staged app.R` (et `R/display_helpers.R`, tests de l'interface) avant le commit `moteur:`, puis les réindexer pour le commit `app:` ».

**N2 — mineur. Rien ne contrôle le code après l'étape 3.**
- **Emplacement** : `SKILL.md:43-44`.
- **Scénario** : la CI du commit `moteur:` échoue, ou `app.R` est retouché pendant l'attente. Le code entré n'est alors plus celui du tableau visé, et aucun contrôle ne le dit. L'ancien contrôle final a été remplacé au lieu d'être complété.
- **Preuve** : ce contrôle rend 1 après `moteur:` seul, puis 0 après `app:` ; il reste donc utilisable.
- **Correction** : ajouter à la fin du point 4, avant la suppression de la branche éphémère : « `git diff --quiet <tête visée> HEAD -- R app.R tests ':(exclude)tests/reference'` rend 0 ; sinon, nouveau tableau et nouveau visa ».

**N3 — mineur. « Tant qu'elle vit, aucun commit sur `R/`… » contredit le point 4.**
- **Emplacement** : `SKILL.md:41`.
- **Preuve** : au point 4, les commits `moteur:` et `app:` entrent alors que la branche éphémère existe encore.
- **Correction** : écrire « Jusqu'au visa et à l'étape 3, aucun autre commit sur… ».

**N4 — mineur. Des mentions d'état sont dépassées.**
- **Feuille de route** : « revue finale (en cours) » aux lignes 187 et 5371, et « revue finale en cours » au § 5, puce B1. Or `775adf4` verse le rapport de cette revue. La ligne 187 a pourtant été retouchée par `fc767e9`.
- **Corps de la PR #679** : la rubrique « À trancher par le mainteneur avant la fusion » garde sa case non cochée, alors que la réponse est donnée ; la note sur le rang (b) ne dit pas que l'ajout est gardé.
- **Correction** : « revue finale faite sur `da9f1b4`, conforme avec réserves ; audit léger des corrections sur `fc767e9` », et mise à jour de la PR.

## Point 85 : faits contrôlés

**Exacts** (`git`, `gh api`) :
- **#644** : ouverture 06:52:57, sortie du brouillon 19:21:35, fusion 20:06:22 par le mainteneur, suppression de la branche 20:06:31 (UTC) ; 35 commits, 64 fichiers, +7 071 / −4, `docs/` seul ; tête et fusion sans différence ; CI 51426593284 `success` à 20:14:09.
- **Résultats** : `R/`, `app.R`, `tests/` et `docs/latex/` identiques entre `3772147` et `c24c922`.
- **B1** : neuf commits de `1716875` à `da9f1b4`, cinq lignes `Closes`, 34 issues ouvertes (#645 à #678).
- **Repères** : 5.1.2027 tenu ; 15.1.2027 est bien celui de la fusion de B1.
- **PR #642** : ouverte, en retard sur `main`, 2.14.0 vers 2.14.1 dans `ci.yml` et `references.yml`.

**Non vérifiables par moi** :
- la sonde des quatre premières fiches, que le texte dit « selon la session » ;
- la précision « avant l'ouverture de B2 » pour #642 : la réponse que j'ai vue dit « La fusionner après B1 ». À confronter au texte complet de l'option.

## Autres contrôles

- **CI** : verte sur `775adf4`, trois lots unitaires, reproductibilité et concordance compris. Celle de `fc767e9` n'a pas été lue.
- **Commits** : aucun mot-clé de fermeture de `c24c922` à `775adf4`, ni dans `fc767e9` ; auteur `Claude` partout ; `git diff --check` vide.
- **Dépôt** : `git status` vide, rien écrit.
- **Questions pour `actuary`** : aucune. **Constats hors périmètre (ADR 0018)** : aucun.

N1 à N3 tiennent en un commit `claude:` sur la skill, à revoir sur son diff.
