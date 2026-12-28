# Revue finale complète de C2 (`claude/preuves-et-etiquette`, PR #738) — audit

**SHA relu** : `09e2e6ba6547c6126eac577918c047e0f75c8201`, tête de la branche et de `origin`. **Base** : `origin/main` (`efc2aa06`), soit 18 commits et 45 fichiers.
**Relecteur** : `audit` (IA), revue finale complète (règle 10), 28/12/2026, en lecture seule. Les essais ont été faits dans une copie hors du dépôt ; l'arbre du dépôt est resté propre.

## Conclusion

**Conforme avec réserves.** Il n'y a aucun constat bloquant ni majeur, et aucun résultat du moteur ne change. Huit mineurs sont relevés. Je conseille de corriger m-1, m-2 et m-3 avant la sortie du brouillon : ils portent sur des textes ou contrôles nouveaux de cette branche.

Limite principale : **rien n'a été exécuté sous Windows ni sous Git Bash**, ni par la branche, ni par cette revue.

## 1. Batteries

Lancées à `09e2e6ba` sous `LC_ALL=C.UTF-8`, avec R 4.3.3 sous Linux.

| Contrôle | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele` | code 0 ; 5424 assertions, 5424 ok ; 14 lignes `[saute]` (`openxlsx`, `boot`, `zip` et outils LaTeX absents de la session) |
| `tests/test_reproductibilite.R` | code 0 ; 7 cas conformes, « 0 non strictement identique », écart maximal 0 |
| `tests/comparer_references.R --deux-parts` | code 0 ; parts numérique et non numérique vides |
| `tests/concordance_doc_moteur.R --strict` | code 0 ; 0 écart |
| CI de `09e2e6ba` | verte, y compris les trois lots unitaires et le témoin `openxlsx` et `zip` ; « PDF à jour » sauté (brouillon) |

Un premier lancement séquentiel de la batterie unitaire a été coupé par la limite de 30 minutes de mon outil. Il en était au 56e fichier sur 73, sans échec (4418 assertions sur 4418). Le lancement parallèle ci-dessus l'a remplacé, et il est complet.

**Moteur.** Les arbres syntaxiques de `R/engine.R` sur `origin/main` et sur la tête sont `identical()` (490 expressions) : seuls des commentaires changent. Le md5 est `1cf8d7af89edaeca9d6810890488e8f4`, celui que citent les tableaux. Le diff ne touche aucun autre fichier de `R/`, ni `app.R`, `docs/latex/`, `tests/reference/`, `AGENTS.md` ou `.codex/`. Je n'ai donc pas rejoué les régimes du moteur (δ̂ intérieur, δ̂ au bord, volumes constants) : aucun code ne change.

## 2. Points à couvrir expressément

### (a) `poser_etiquette_repli.sh`, reprise de #690 : conforme

- **Scénarios adverses.** J'en ai joué 19, chacun avec un dépôt distant local neuf ; aucun accès à GitHub.
  - *Pose correcte* : sous-répertoire, worktree lié, `push.followTags` avec une étiquette étrangère, `remote.origin.push`, branche homonyme `v1.2.3`.
  - *Refus, rien de poussé* : relance après la pose, `pre-push` en échec, signature impossible, cible désignant un objet étiquette, nom contenant un saut de ligne, entrée standard, `sh`, en-tête en CRLF, dossier passé comme fichier, branche locale « origin/main », clone superficiel, identité absente.
  - *Interruption pendant le push* : l'étiquette locale est retirée.
  - *Une seule pose anormale* : m-6 (`git replace`).
- **Le test protège les gardes.** Sur 39 mutants, 38 font échouer `test_garde_etiquettes.R` ; le témoin non altéré donne 171 sur 171.
  - Revenir à `origin/main` donne 81 échecs. Le faire dans une seule des trois lectures de `main` en donne 79 à 81.
  - Chaque arrêt retiré seul est détecté, sauf celui du `cd` (l. 74). L'en-tête du test annonce cette exception.

### (b) « CONVENTION (B) » de `R/engine.R` : exacte, aucune question à `regulatory`

Mesures sur `reserve2_trapeze` (I = 7, J = 5) :
- la réserve des années i = 0, 1 et 2 (i ≤ I-J) est nulle ;
- la MSEP écrite terme à terme avec la convention, sommée sur i = 1..7, donne une contribution nulle pour i = 1 et 2 ;
- son total est 17334,26, soit celui de `mw_msep()`, écart relatif 0 ;
- S_J est défini pour i = I-J (5164,58), conformément au « que si I - i <= J » ;
- modifier une cellule de la ligne 0 change f_0, f_1 et les σ² correspondants : ils sont bien « estimés sur toutes les lignes ».

La phrase dit la même chose que l'encadré du `.tex` (l. 16846 à 16860).

**Autres chiffres des commentaires, remesurés et exacts** :
- moyenne(z) = 1,5e-16 ;
- somme(z²) - T = -5,1e-08, soit -6,4e-09 en relatif (le commentaire l'écrit sans signe) ;
- 490, 463 et 46 répliques ; écarts-types 2,4e-16 et 1,7e-02 ;
- date écrite 18262 en CSV ;
- p bilatérale absente du `detail` de Pitman.

### (c) `97b7c135` et `e475ac48` : pas de contradiction de principe

- La règle « tel quel » est compatible avec le point 7 des visas groupés : la relance en confirmation s'écrit dans un autre fichier.
- La « trace » (#695) ne contredit pas le rang (a) : la fusion prouve le visa, elle ne le remplace pas. `CLAUDE.md`, la skill et le modèle de PR disent la même chose.
- La liste des visas dans le message de l'étiquette est bien portée à #678 (commentaire du 27/12).
- Deux rédactions restent à préciser : m-2 et m-3.

### (d) Scripts, CI, hook, ruleset

- **`juger_batterie_windows.R` : conforme.**
  - 16 gardes retirées une à une : 15 font échouer le test (témoin : 210 sur 210). La seizième (l. 747, `is.null(releve$unitaires)`) est sans effet : `lire_releve()` rend toujours cet élément, et le refus viendrait de toute façon de la suite.
  - Essai complet avec les **sorties réelles de la tête sous Linux** : refusé pour les seuls sauts `boot` et `zip`, accepté une fois ces lignes retirées. Un SHA inconnu dans un clone superficiel est refusé, avec le remède affiché.
- **Scripts des tableaux : conformes.**
  - Les 14 et 16 valeurs de `VISE` sont `identical()` à celles extraites des pièces visées (`2d41b4a`, `e6381bc`).
  - Les deux scripts relancés rendent 0. Les tableaux obtenus ne diffèrent des fichiers versés que par la date, la commande, HEAD et la durée.
  - La pièce de #670 a le SHA-256 annoncé, égal à celui de `git show 2d41b4a:…`.
- **`controle_handoff.sh` : conforme**, sur 12 cas (fusion, mode seul, contenu vide, commit vide, suppression, clone superficiel, révision inconnue, option…). La branche « lien symbolique » n'a pas été atteinte.
- **`preparer_r.sh` : conforme** sur deux cas : tout présent, et R hors d'apt. L'installation par apt n'a pas été rejouée.
- **`ruleset-main.json` : identique** à l'état lu par l'API, avec la commande du README. Les cinq contrôles requis portent le nom de jobs existants. Les lignes « relevé » du README sont exactes.
- **`ci.yml`** : voir m-1.

### (e) Affirmations nouvelles de documentation

Vérifiées et exactes, sauf m-4 :
- README, format du relevé et motifs de refus ;
- ADR 0006 et 0021 (« 171 assertions » compris), ADR 0023 (commandes git) et ADR 0024 ;
- feuille de route : 49 issues ouvertes, 4,4 Mo et 325 Ko à `efc2aa06`, heure de fusion de #737.

Non vérifiable ici : « le script étant celui du modèle » (ADR 0025), l'accès au dépôt modèle étant refusé à la session (HTTP 403).

**Une crainte levée.** Deux messages de locale de `test_controles_entree.R` sont devenus des lignes `[saute]` non admises par le juge. Sur le poste, le 27/11, ils n'apparaissaient pas : la sortie d'erreur ne contenait que des messages de `plotly` (README de `20261126-jalon-3.1.1`). Aucun refus à tort n'est donc attendu de ce côté au gel.

## 3. Constats

Tous sont **mineurs** et dans le périmètre de la branche. La colonne « Critère » suit l'ADR 0018.

| N° | Emplacement | Critère |
|---|---|---|
| m-1 | `.github/workflows/ci.yml:730`, « Aucun fichier sensible versionné » | E5, au sens strict (README, l. 373) |
| m-2 | `.claude/skills/verifier-reproductibilite/SKILL.md:43`, « Tableau visé » | aucun |
| m-3 | même ligne, dernière phrase, avec le point 7 des visas groupés | aucun |
| m-4 | `docs/adr/0025-handoff-en-fichier.md:51` | aucun |
| m-5 | `tests/unitaires/test_garde_etiquettes.R:211` et `SAUTS_ADMIS` | aucun |
| m-6 | `.github/scripts/poser_etiquette_repli.sh:81` | aucun |
| m-7 | `.claude/hooks/preparer_r.sh:12` | aucun |
| m-8 | `tests/unitaires/test_rapport_html.R:3757` | aucun |

**m-1. Un fichier sensible au nom accentué échappe au contrôle.**
- *Scénario* : `clé.pem` ajouté de force. `git ls-files` le rend entre guillemets, `"cl\303\251.pem"`, et le motif ancré en fin de ligne ne le reconnaît pas.
- *Mesure* : le code de l'étape, exécuté sur un dépôt d'essai, répond « Aucun fichier sensible ». Les noms sans accent sont bien refusés.
- *Correction* : `git -c core.quotePath=false ls-files`. Essayée : `clé.pem` est alors reconnu.

**m-2. La commande qui contrôle le « tel quel » a deux défauts.**
- *Faute de nom non vue* : `git diff --quiet 2d41b4a HEAD -- docs/tableaux/20261225-issue670-perequation-entier.md` (« e » manquant) rend 0, comme si tout concordait. Avec le bon nom, elle rend 1.
- *Inapplicable avec régénération*, alors que la rubrique dit « avec ou sans régénération ». Le tableau visé vient alors de l'artefact de la CI et n'est pas dans la tête visée. Sur un fichier absent de la tête visée puis ajouté, la commande rend toujours 1 (mesuré sur `e6381bce`).
- *Pourquoi pas majeur* : un tableau oublié ou modifié est bien détecté ; seule une faute de frappe passe.
- *Correction* : comparer `git rev-parse --verify <tête visée>:<fichier>` et `git rev-parse --verify HEAD:<fichier>`, qui échouent sur un nom inconnu ; avec régénération, comparer au fichier de l'artefact.

**m-3. Visas groupés : la règle ne dit pas quelles valeurs le script fixe.**
- *Scénario* : une ligne du tableau de l'issue A change à cause de l'issue B. Montrée en séance, elle est admise par le point 7. Mais le script d'A, fixé sur son propre tableau, écrit « ce tableau ne porte aucun visa » et rend le code 1.
- *Preuve* : `tests/tableau_perequation_entiere.R`, l. 688 et 722 à 724 ; le cas négatif « σ_USP calculé décalé » est détecté.
- *Portée* : ce cas peut se présenter dès C2-2 (trois visas groupés).
- *Correction* : ajouter « dans un groupe, les valeurs fixées sont celles montrées en séance au moteur final ». À écrire par la session ; `architect` si elle y voit un choix de fond.

**m-4. Fait inexact dans l'ADR 0025.**
- Le texte dit que `docs/handoff.md` « est créé par le dernier commit de C2 ». Il l'a été en cours de branche.
- *Mesure* : `git log --oneline v4.0.0..HEAD -- docs/handoff.md` donne `130adebf`, puis `371420fa`.
- *Correction* : « créé en cours de C2 (`130adebf`) ».

**m-5. Le repli d'étiquette risque de n'être jamais essayé là où il doit servir.**
- *Scénario* : au gel, la batterie est lancée sous PowerShell. Si Git Bash n'est pas dans le `PATH`, tout le bloc est sauté, et ce saut est admis. C'est probable : le 27/11, un saut voisin disait « bash >= 4.3 introuvable » (sortie versée, l. 171).
- Le message de saut ne nomme pas `poser_etiquette_repli.sh`, pourtant sauté lui aussi.
- *Correction* : nommer le script dans le message, en gardant le début du libellé que le juge reconnaît. Porter à #678 : lancer `test_garde_etiquettes.R` depuis Git Bash.

**m-6. `git replace` local trompe le contrôle de version du repli.**
- *Mesure* : avec un objet de remplacement sur la cible, `v9.9.9` a été posée sur un commit dont `DESCRIPTION` porte 1.2.3.
- Cas très artificiel ; `controle_handoff.sh` s'en protège déjà.
- *Correction* : `export GIT_NO_REPLACE_OBJECTS=1`.

**m-7. Commentaire du hook.** « Tout présent : un seul appel de Rscript » : il y en a deux (`--version`, puis l'état des paquets), comptés avec un faux `Rscript`.

**m-8. Message de saut incompréhensible.** « branche plotly ouverte sur requireNamespace() (second bloc sans else) » ne dit pas ce qui n'a pas été testé.

## 4. Questions renvoyées

- **`actuary`** : aucune. Aucun `detail` ni aucune `reference` du registre des tests n'est modifié.
- **`regulatory`** : aucune.
- **Mainteneur** : rien de nouveau. Les confirmations déjà listées au handoff, rubrique 3, restent dues avant la fusion : ADR 0025, points 8 à 11 ; ADR 0006, annotation du 27/12, point 5.

## 5. Critères des issues

- **#690, #695, #701, #706** : tenus.
- **#697** : tenu, sauf la suppression de `claude/regeneration-670`, prévue après la fusion.
- `docs/handoff.md` n'est plus le dernier commit : `controle_handoff.sh` rend 1 sur `09e2e6ba`. C'est attendu, le handoff de fin de branche restant à écrire.

Toute correction de m-1 à m-8 est à revoir sur son diff avant la sortie du brouillon. Aucune n'oblige à toucher `R/engine.R` ni les deux scripts des tableaux, dont les md5 sont cités.
