# Audit léger : lot A (#770, #769, #772) et règles du projet (#765 à #768, #772)

**Conclusion : conforme.** Aucun constat bloquant ni majeur. Trois mineurs facultatifs (M-1 à M-3).

## Code contrôlé
Clone à `588a9a28`, dans `/tmp/claude-0/s/692414190370/scratchpad/audA/depot`. J'ai contrôlé les md5 avant tout test.
- **Patchs** : `bcfd32b23adf72e33ff8c8019a64cde2`, `72c260786608ed5a1cb76b2b4c8d4cf3`, `de6457dbf14e7092aacb61aee6307d8b`. Ils s'appliquent sans conflit, dans l'ordre.
- **Fichiers finaux**, tous conformes aux valeurs attendues :

| Fichier | md5 |
|---|---|
| `R/engine.R` | `7de1b82b34770ee2c8bc5d91e3c87927` |
| `R/display_helpers.R` | `500954baf50f95cdefd04561fcca1091` |
| `app.R` | `1ac975a33364d9043f58f3a8b2d4d50d` |
| `test_controles_entree.R` | `20211d476f279cfe6d27b203c35dee05` |
| `test_application.R` | `b283210b6631a29b28bec2977c24a9d5` |
| `test_application_partie_2.R` | `0a062e54eeccd2d19dd157bf6a0ff3ce` |
| `test_rapport_html.R` | `b9fea5703b1257c2868cb6bfeada0447` |
| `test_garde_ecrasement.R` | `5c96f1dc9ad9e050cd891fbd7ad0dd2b` |

## #770 : information de lecture
- **Aucun effet sur σ_USP.** J'ai comparé les 522 objets du moteur avant et après (`deparse`). Un seul diffère : `engine_lire_donnees_csv`.
- **Sortie inchangée hors `avertissements_lecture`** sur 23 tableaux d'entrée. Ils couvrent notamment :
  - des colonnes facteur, date, liste, logique ou `NaN` ;
  - des en-têtes `NA`, `V1`, `X1`, `V3`, ` xt`, `XT`, « année », `50%s <b>` ;
  - une colonne masquée, une ligne vide en fin, un refus.
- **Règle d'`actuary-8` § 2 respectée.** Rien n'est émis pour `xt,yt` seuls, `T,xt,yt,note`, une colonne vide ou de blancs, ni un refus.
- **Texte mot pour mot** : `identical()` avec la ligne lue dans l'avis rend `TRUE`.
- **Assertion de #518** revue comme l'avis le demande : comparaison hors `avertissements_lecture`, plus un contrôle positif et un contrôle négatif.

## #769 : badge imprimé
J'ai refait la mesure sur les trois badges seuls (Chromium, `printBackground: false`).
- **Avant** : gris seulement, dont (171,171,171).
- **Après** : les trois fonds sortent, (30,132,73), (185,119,14) et (146,43,33).
- `badge_verdict()` est le seul endroit du code à texte blanc.
- Je n'ai pas refait la mesure du codeur sur le rapport entier.

## #772 : code
- **Virgule** : « 110,5 » tapé dans un `input type=number` donne `1105` en en-US et `110.5` en fr-FR. La phrase d'aide est exacte.
- **B(2)(e)** : calque fidèle, lu dans les deux consolidations (14.11.2024 et 30.01.2027, texte identique). La phrase ne prétend à aucun contrôle de l'outil.
- **Garde** : les six scripts `tableau_*.R` sont couverts, et chaque vrai script est aussi testé privé de sa garde.

## Mutants : tous détectés

| Mutant | Résultat |
|---|---|
| #770, condition « porte une valeur » retirée | 2 échecs |
| #770, position citée après retrait des colonnes vides | 1 échec |
| #770, information émise malgré un refus | 2 échecs |
| #769, sans `-webkit-print-color-adjust` | 2 échecs |
| #769, sans `print-color-adjust` | 2 échecs |
| Garde retirée de `tableau_levee_mw04.R`, et script non inscrit ajouté | 3 échecs |
| `app.R` : phrase de la virgule (aide du triangle) et fin de B(2)(e) retirées ; moteur : information éteinte | 3 échecs, un par altération |

À l'état final, `test_application_partie_2.R` donne 272 sur 272.

Je n'ai pas relancé les batteries complètes. J'ai lu les journaux du codeur :
- **Reproductibilité** : 7 cas, 0 échec ; dans les cas dont j'ai lu le détail, aucune feuille ne diffère.
- **Tests unitaires** : 6 389 sur 6 391. L'échec attendu est connu ; l'autre est `test_fraicheur_preuves.R`.

## Règles du projet (`c68094c8..588a9a28`)
- **#765** : conforme à la feuille de route (ligne E-29/12 : temporaire, levée au lancement d'une version à nouvelles caractéristiques).
- **#766** : les trois fiches renvoient à la règle 9, et plus aucune ne dit « une reprise plafonnée ». Le cas manquant est tranché sans contredire #760.
- **#767** : `CLAUDE.md`, `coder` et `audit` concordent, et l'exception des workflows est gardée.
- **Jumelles** : `fiches_jumelles.sh --verifier` rend 0.
- **#768** : motif exécuté. `README.md` rend vrai ; `docs/README.md`, `xREADME.md`, `README.mdx` et `CLAUDE.md` rendent faux. Le filtre LaTeX n'a pas à changer.
- **#772, fiche `regulatory`** : ajout exact à `588a9a28`. La branche est depuis passée à `ee021091`, qui modifie encore cette fiche : **je n'ai pas relu ce commit**.

## Constats mineurs (facultatifs)
- **M-1, `SKILL.md` ligne 46** (`verifier-reproductibilite`).
  - *Constat* : « Un script de tableau ne lit **jamais** son moteur « avant » dans un commit de branche éphémère » est suivi de la règle des visas groupés, qui le permet pour un temps. Lues à la lettre, les deux phrases se contredisent.
  - *Mesure* : lecture du diff.
  - *Correction* : ajouter « sauf, le temps du groupe, pour des visas groupés : ».
  - *Tri ADR 0018* : aucun critère.
- **M-2, `R/engine.R`, bloc #770** (vers la ligne 9582).
  - *Constat* : avec une seule ligne de données, le message dit « Les 1 lignes ont ete prises pour 1 annees ».
  - *Mesure* : tableau `annee=1, xt=5, yt=3`. Une série aussi courte n'est de toute façon pas calculable.
  - *Correction* : aucune, le texte est dicté.
  - *Tri ADR 0018* : aucun critère.
- **M-3, `test_garde_ecrasement.R`, `ecarts_garde_sortie()`**.
  - *Constat* : une garde sous `if (FALSE)`, ou une écriture sans ouverture `"wb"` placée avant la garde, n'est pas vue.
  - *Mesure* : lecture du code, non exécutée. L'en-tête du bloc écrit déjà cette limite, et les six scripts actuels ne sont pas concernés.
  - *Correction* : aucune nécessaire.
  - *Tri ADR 0018* : aucun critère.

## À faire par la session
- **Relevé de #702** : `test_fraicheur_preuves.R` échoue tant qu'il n'est pas versé. Les commits de #770 et de #769 touchent `engine.R` et `display_helpers.R` : chacun doit verser le sien pour que la CI reste verte à chaque commit.
- **États intermédiaires** (après le patch 1, après le patch 2) : je ne les ai pas testés, seulement l'état final.
- **Document** : `docwriter` doit y décrire l'information de #770 (critère de l'issue). Le lot n'y touche pas.

## Questions renvoyées
- **Texte dicté de #770** : sa relecture par une autre consultation qu'`actuary-8` reste à faire. Mon contrôle mot pour mot n'en tient pas lieu.
- **`regulatory` et `actuary`** : relecture de la phrase B(2)(e), prévue par l'issue #772.
- Aucun `detail` ni `reference` du registre des tests n'est modifié.

Scripts et journaux de mes essais : `/tmp/claude-0/s/692414190370/scratchpad/audA/` (`m1.R`, `mut.sh`, `mutants.sh`, `mutants.log`, `p.js`, `rap.R`). Je n'ai rien écrit dans le dépôt.
