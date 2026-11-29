# Revue finale complète de S11 (règle 10)

Branche `claude/references-et-cloture` (PR #633, remise en brouillon le 29/11/2026 pour cette revue), tête `f70c183`, contre `origin/main` `75209d2` : `git diff origin/main...HEAD`, 31 fichiers. Vérificateurs désignés par les déclencheurs : `audit` en effort `high` (`tests/`, `.github/`) ; `app-review` en `model: "opus"` (`app.R` touché) ; `/code-review` (niveau `high`) par la session. Revues en lecture seule. Scripts des agents versés dans `mesures/revue-finale/` (`step.sh` : bloc `run:` d'`etiquettes.yml` extrait pour la simulation de bout en bout d'`audit` contre un dépôt « origin » nu ; `neg636.R` : variantes de l'arbre syntaxique ; `scen.R`, `scen2.R` : scénarios `testServer` d'`app-review`). Rapports versés intégralement par la session (Q-54-10).

## 1. `audit` (`high`) : conforme avec réserves

Revue finale complète de `claude/references-et-cloture`, à la tête `f70c183` contre `origin/main` `75209d2` (31 fichiers). Je n'ai rien écrit dans le dépôt : `git status` est vide après la revue.

**Verdict : conforme avec réserves.** Aucun constat bloquant ni majeur, trois mineurs à trier par la session.

### Constats

Aucun constat bloquant, aucun constat majeur.

**Mineur 1** : `.github/scripts/garde_etiquette.sh`, l. 73 et 80, fonction `garde_workflows`.
- **Défaut** : `git ls-tree` et `git diff` lisent `.github/workflows/` par rapport au répertoire courant, pas par rapport à la racine du dépôt.
- **Scénario** : la garde est appelée depuis `.github/`. Elle sort en code 2 avec le message « comparaison vide », qui est trompeur.
- **Mesure** : dans un dépôt de scratchpad, `cd w/.github && bash scripts/garde_etiquette.sh workflows <A> HEAD` donne « comparaison vide… », rc=2.
- **Gravité limitée** : l'échec reste sûr (jamais un faux code 0), et le workflow appelle la garde depuis la racine.
- **Correction suggérée** : pathspec `:/.github/workflows/`, ou `cd "$(git rev-parse --show-toplevel)"`.
- Critère ADR 0018 : aucun.

**Mineur 2** : `tests/unitaires/test_application_partie_2.R`, fonction `option636` du bloc `.bloc_636`.
- **Défaut** : le contrôle sur l'arbre syntaxique reconnaît l'appel `outputOptions` quelle que soit sa place.
- **Mesure** : sur `app.R` modifié en mémoire, l'appel remonté en tête de fichier donne `TRUE` ; l'appel enveloppé dans `if (FALSE)` donne aussi `TRUE`. Le renommage de la sortie donne bien `FALSE`.
- **Portée** : `testServer` neutralise `outputOptions()`, ce que l'en-tête du bloc déclare. Le rendu réel a été mesuré au navigateur par `app-review`.
- **Correction suggérée** : exiger que l'appel soit dans le corps de `server` et après l'affectation de `output$grille_donnees`.
- Critère : aucun.

**Mineur 3** : `garde_etiquette.sh`, l. 73, sous `set -o pipefail`.
- **Défaut** : si `git ls-tree` échouait, le script sortirait avec le code de git (128), pas avec le code 2 documenté en en-tête (l. 23-24).
- **Portée** : ce cas n'est pas atteignable, car `rev-parse --verify` contrôle les deux commits juste avant. Le workflow traite de toute façon tout code non nul par `|| exit 1`.
- Critère : aucun.

**Observation, non comptée** : la garde compare la cible à `HEAD`, c'est-à-dire au SHA qui a déclenché l'exécution, et non à la tête de `main` au moment du push. L'écart n'existe que si une PR touchant `.github/workflows/` fusionne pendant l'exécution, ce que la règle d'ordre de l'ADR 0021 (point 5) exclut.

### Points vérifiés sans constat

- **Script et workflow, simulés de bout en bout.** Bloc `run:` d'`etiquettes.yml` extrait et exécuté contre un dépôt « origin » nu de scratchpad.
  - Une étiquette déjà posée est laissée telle quelle, avant la garde.
  - Une cible aux workflows différents donne `M .github/workflows/ci.yml`, l'annotation `::error::`, rc=1, et aucune étiquette, ni locale ni distante.
  - Une cible aux workflows identiques est posée, rc=0.
- **Entrées refusées en code 2** : `--`, `HEAD:.github`, un SHA d'arbre, une cible absente du dépôt, une sortie hors dépôt git.
- **Robustesse** : le quoting est correct ; un CRLF en ligne 2 est refusé (comportement identique à l'ancien `sed`) ; `permissions: contents: write` est inchangé ; le déclencheur reste limité aux fichiers `.github/etiquettes/*.txt`.
- **Le test exerce bien le script appelé.** Le chemin, la sous-commande et la référence `HEAD` sont ceux du workflow. Les cas négatifs sont exécutés : codes 3 et 2, et trois altérations du yml (ordre inversé, appel supprimé, `|| true`). Les champs lus existent (`r$code`, `r$o`), aucune comparaison n'est vide.
- **`app.R`** : le seul changement net est `outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)`, placé après `renderUI`, plus des commentaires. Aucun calcul : `champs_triangle()` lisait déjà NA pour un champ absent. Les décomptes annoncés concordent : 10 assertions #636, 110 → 120, 21 blocs `testServer`.
- **`tests/durees_unitaires.tsv`** : deux colonnes séparées par une tabulation, tri décroissant respecté, 66 lignes pour 66 fichiers `test_*.R`, sans écart.
- **Documentation ↔ code** : ADR 0021 points 1, 4 et 7, en-tête du workflow, fiche JS3 et synthèse concordent avec le script. Les faits git cités sont vérifiés : 3 commits #561 dans `b084e13..9f9efc2`, écart `ci.yml` et `etiquettes.yml` entre `3dae8bb` et `9470a6a`, SHA cités existants.
- **Commits** : aucun mot-clé de fermeture dans les messages ; auteur unique `Claude <noreply@anthropic.com>`.
- **Hors périmètre** : `R/engine.R`, `tests/reference/` et `docs/latex/` ne sont pas touchés, donc pas de grandeur dépendante de la plateforme à examiner.

### Batteries (`LC_ALL=C.UTF-8`)

| Batterie | Résultat |
|---|---|
| `Rscript tests/unitaires/test_garde_etiquettes.R` | 39/39 ok |
| `Rscript tests/test_reproductibilite.R` | OK, 7 cas, tous CONFORME, écart maximal 0, `identical()` vérifié ; rc=0 |
| `Rscript tests/concordance_doc_moteur.R --strict` | 0 écart ; formulations de décompte : 34 vérifiées, 16 exemptées, 0 non classée ; rc=0 |
| `Rscript tests/test_unitaires.R --parallele=3` | 4571/4571 ok, rc=0, mais shiny indisponible pendant cette passe (voir ci-dessous) |
| `--fichiers=test_application,test_application_partie_2` | 188/188 et 121/121 ok (dont « 120 assertions rendues ») |

Pendant la passe complète, shiny était indisponible (installé en parallèle) : `test_application_partie_2.R` a rendu 0 assertion (« note : shiny absent ») et `test_application.R` 109 au lieu de 188. Les deux fichiers ont été relancés une fois shiny chargeable : c'est la ligne `--fichiers` du tableau.

### Questions pour `actuary`

Aucune : aucun `detail` ni aucune `reference` du registre des tests n'est touché.

## 2. `app-review` (`opus`) : conforme avec réserves

**Verdict : conforme avec réserves.** Ni bloquant ni majeur dans le périmètre. Seule réserve, hors périmètre : la course de l'import (#637), avec une variante non encore décrite (H1).

### Ce qui a été vérifié
- **Contenu du diff.** Sur `app.R`, `git diff origin/main...HEAD` se réduit à l'appel `outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)` (`app.R:1441`) et à des commentaires (1431-1440, 1487-1492). La lecture NA d'un champ absent existait déjà sur `main` : `champs_triangle(base = NULL)` (1461-1474) et `lire_saisie()` (1444-1450).
- **Intégration de `main` (`f70c183`).** Seuls `tests/durees_unitaires.tsv` et `tests/calculer_durees_unitaires.R` sont touchés. Rien côté interface ni moteur.
- **§ 5.1, déclenchement du calcul : conforme.** `run_engine()` n'est appelé que dans `observeEvent(input$go)` (`app.R:1733`, `1781`). Le rendu forcé ne déclenche aucun calcul.
- **Aucun calcul hors du moteur : conforme.** Le diff n'ajoute aucune quantité. Les cellules observées viennent de `mw_cellules_observees()`, les refus de `mw_valider_triangle()` et du moteur.
- **§ 5.2, aucune donnée modifiée en silence : conforme dans le diff.** Une cellule vidée au clavier arrive en NA côté serveur, pas en NULL : le binding JS envoie `null`, que le gestionnaire `shiny.number` convertit en `NA`. Le test qui simule une cellule vidée par `NA_real_` est donc fidèle. La recopie garde ce NA (`!is.null`), et le clic est refusé avec un motif.
- **Chemins couverts :**
  - saisie ;
  - onglet Données jamais ouvert : triangle refusé avec 36 motifs, séries refusées avec « Valeurs manquantes », refus visible sans valeur substituée ;
  - onglet ouvert puis masqué ;
  - import ou réinitialisation terminés onglet masqué : la grille est rendue de nouveau (`version_grille()` change) ;
  - changement de méthode premium ↔ reserve2 : bascule séries ↔ triangle, recopie conforme.

  Les chemins navigateur renvoient aux mesures sous Edge de la reprise (scénarios A à I), car `testServer` n'applique pas les options de sortie.
- **Performance.** `donnees()` et `triangle()` ne sont écrits que sur des événements discrets : import, réinitialisation, ajout ou retrait d'une ligne, changement de méthode. Aucun rendu ne se répète à la frappe. Le coût sur un triangle 40 × 40 (environ 2,9 s) est déjà consigné, pour information.

### Tests exécutés (`LC_ALL=C.UTF-8`)
- `Rscript tests/test_unitaires.R --fichiers=test_application,test_application_partie_2` : **309/309** (partie 2 : 121/121 ; `test_application.R` : 188/188). 0 échec, 0 échec attendu, 0 succès inattendu. shiny, absent de la session, a été installé par apt (`r-cran-shiny` 1.8.0) ; dépôt inchangé.
- Scénarios `testServer` ciblés :
  - `mesures/revue-finale/scen.R`, séries : grille non liée → 8 NA en x et 8 en y, refus ; grille liée → calcul accepté ; `x_3` vidé → refus ; passage à reserve2 avec la grille non liée → `donnees()` conservé, refus avec 36 motifs ; grille du triangle rendue.
  - `mesures/revue-finale/scen2.R` : scénario de H1.
- **Ce que garantissent les tests.** L'option n'est gardée que par l'arbre syntaxique, avec deux variantes refusées : c'est une limite de `testServer`. Les blocs `testServer` verrouillent l'invariant « champ absent lu NA, refus visible » ; ils échouent sur la première version de `coder` et passent sur `main`. Le bloc #636 ne teste pas le chemin des séries, que `scen.R` confirme correct (mineur 2 de la reprise, déjà laissé par le mainteneur).

### Constats
**Bloquant** : aucun. **Majeur** : aucun. **Mineur dans le diff** : rien de nouveau (mineurs 1, 3 et 4 de la reprise déjà laissés par le mainteneur).

**H1, hors périmètre, antérieur au diff : variante de #637 dans la recopie au changement de méthode.**
- **Où :** `app.R:1497-1512`, avec `champs_triangle(base = triangle())` (1461-1470) ; même mécanisme pour `donnees()` (1504-1510).
- **Scénario mesuré avec `testServer` (`scen2.R`) :**
  1. reserve2, grille 8 × 8 liée ;
  2. import d'un triangle 8 × 8 modifié (`t_av × 1,3`) : `triangle()` vaut le triangle importé ;
  3. passage à premium avant que le navigateur ait lié la nouvelle grille.
- **Résultat :** `triangle()` revient à l'ancien triangle (« = ancien » vrai, « = importé » faux). L'import est perdu sans message ; un retour à reserve2 suivi d'un clic calcule σ_USP sur les anciennes données.
- **Effet du correctif :** avant #636 (lecture du code, non mesuré au navigateur), un import terminé onglet masqué puis un changement de méthode perdaient l'import quel que soit le délai. Après #636, le défaut ne subsiste que dans la fenêtre d'environ 0,3 s de #637.
- **Parade :** celle proposée dans #637 (champ de version vérifié au clic) ne couvre pas la recopie. Elle doit aussi la neutraliser : version périmée, pas de recopie.
- **Critère ADR 0018 :** E1 (σ_USP sur d'autres données que celles importées, sans signal), probabilité faible ; § 5.2. Proposition : compléter #637 par un commentaire.

## 3. `/code-review` (session, niveau `high`)

Deux constats, mineurs :
- **a.** `etiquettes.yml` l. 63 : un échec de la garde (cas désormais attendu, renvoyé à la voie de repli) arrête la boucle par `exit 1`. Les fichiers d'étiquette suivants de la même fusion ne sont alors pas posés, et aucun push ultérieur ne les retente.
- **b.** `etiquettes.yml` l. 63 : la garde compare la cible au `HEAD` de l'événement, pas à la tête de `main` au moment du push ; même point que l'observation d'`audit`. Échec bruyant le cas échéant (refus de `git push`).

## 4. Décisions du mainteneur (29/11/2026)

- **H1** : commentaire ajouté à #637 (https://github.com/Gerard-Garey/outil_usp/issues/637#issuecomment-7260229960), hors S11 ; aucune issue nouvelle.
- **Mineurs** : `audit` 1 à 3, `/code-review` a et b (b rejoint l'observation d'`audit`) **écartés** (ADR 0018) ; voir la synthèse.
