# #749 : code, tests et tableau livrés. Une batterie complète reste à faire au md5 final, et le visa précède tout commit.

**Patch** : `/tmp/claude-0/s/133555905580/scratchpad/cod749/749.patch` (md5 `7efa903bae1637bbd6484bf936504bb2`). `git apply --check` passe sur une copie neuve à `201ace1f`. La branche a avancé pendant mon travail : le seul conflit était le décompte d'assertions du processus Shiny de `test_application_partie_2.R`. Je l'ai porté à 270 (267 après #755, plus 3).

**md5 de `R/engine.R`** : `24daec703d0d5fb699e14cceff8c266b`. L'arbre complet à jour est dans `/tmp/claude-0/s/133555905580/scratchpad/cod749/depot2`. Rien n'a été commité ni écrit dans le dépôt d'origine.

## Fichiers modifiés
- **`R/engine.R`**
  - Nouvelles fonctions : `.xlsx_controler_masquage()` (R13, dernière règle de `.xlsx_admettre()`), `.xlsx_masquage()`, `.xlsx_attribut_unique()`, `.motif_colonnes_masquees()`.
  - Nouvelles constantes : `TEXTE_REFUS_LIGNES_MASQUEES`, `TEXTE_REFUS_FORME_MASQUAGE`, `MOTIF_COLONNES_MASQUEES`, `XML_MOTIF_PAIRE`.
  - `.xlsx_valeurs()` : code sorti d'`engine_lire_xlsx()`. L'assemblage et R13 jugent ainsi la même valeur lue.
  - `engine_lire_xlsx()` pose l'attribut `colonnes_masquees` ; `engine_lire_donnees_csv()` et `engine_lire_triangle()` refusent.
  - En-têtes et commentaires devenus inexacts repris (« R0 à R13 », attributs de `<row>`…).
- **`tests/unitaires/test_controles_entree.R`** : 18 assertions, qui couvrent la table du § A.4 et ses combinaisons.
- **`tests/unitaires/test_application_partie_2.R`** : 3 assertions à côté de #720 (ligne masquée, colonne `yt` masquée, colonne de notes masquée importée).
- **`tests/tableau_lecture_fichiers.R`** : section 749. `essayer()` accepte une `methode` (primes par défaut, autres sections inchangées).
- **`docs/tableaux/20261231-issue749-lignes-colonnes-masquees.md`** : nouveau.

`app.R`, `R/display_helpers.R`, les `.rds`, l'écrivain interne et les motifs existants sont inchangés.

## Tableau avant / après
Moteur d'avant pris sur `main` à `f6c08ce5`, md5 `62876914…`. Résultat : `CONTROLES OK`, 15 cas négatifs détectés, 13 motifs de jugement couverts. Les valeurs sont celles du § A.6.

**À mettre en tête du visa : lus justement avant, refusés après**

| Classeur | σ_USP avant |
|---|---|
| Séries : en-tête masqué ; `yt` masquée ; `t` masquée ; `yt` à `width="0"` ; `hidden="TRUE"` en ligne 2 | 0,1114524114 |
| Triangle : colonne `i` masquée ; dernière ligne masquée | 0,04977646129 |

**Lus avant sur d'autres données que celles vues, refusés après**

| Classeur | σ_USP avant | σ_USP des données visibles |
|---|---|---|
| Primes, 2 années anciennes masquées (aussi : plan replié, `ht="0"`, forme de LibreOffice) | 0,1198444416 | 0,1114524114 |
| Réserve n° 1, même classeur | 0,1172444416 | 0,1073524114 |
| Primes, 8 lignes d'un autre segment filtrées | 0,1985377623 | 0,1114524114 |
| Triangle 8 × 8, j6 et j7 masquées | 0,04977646129 | 0,04757970671 |
| Trapèze 8 × 6, deux premières lignes masquées | 0,04757970671 | 0,05883545468 |

- **Motif seul changé** : une note seule en ligne masquée, déjà refusée avant.
- **Inchangés, `identical()`** : 38 classeurs du corpus (36 à σ_USP rendu) et 10 exports ou masquages sans effet. La colonne de notes masquée l'est aussi, à l'attribut près.

**À dire au visa**
- `zeroHeight` est retiré de la règle retenue en séance.
- Une dimension nulle est refusée alors que LibreOffice l'affiche.

## Vérifications

| Contrôle | Résultat |
|---|---|
| `test_reproductibilite.R`, md5 final | 7 cas, 0 échec |
| `test_unitaires.R --parallele`, une fois, **au moteur précédent** (`918a20b1…`), base `8d6f2ac7` | 6350 assertions, 7 échecs |
| `concordance_doc_moteur.R --strict`, md5 final | 0 écart |

**Les 7 échecs de la batterie**
- **1 attendu** : `test_fraicheur_preuves.R`. Il restera rouge jusqu'au relevé #702 que produira la session.
- **6 par ma faute**, dans `test_outdec.R` : il exige que `.engine_point_decimal()` soit la première instruction des deux fonctions d'interprétation, et j'avais placé la lecture de l'attribut avant. J'ai interverti ces deux instructions ; c'est le seul changement du moteur depuis la batterie.

**Relancés au md5 final, tous verts** : `test_outdec` (116), `test_controles_entree` (571), `test_lecture_csv` (51), `test_entetes_triangle` (114), `test_integrite_classeur` (52), `test_application_partie_2` (271, à `201ace1f`). Le tableau a été refait.

**Non fait** : la batterie complète au md5 final et sur la tête actuelle. Elle est à relancer avant le push.

**Autres mesures**, faites avant l'interversion :
- Mutations du moteur : 16 altérations de R13 et des refus, toutes détectées par les tests #749.
- Classeurs forgés d'`actuary-5` : résultats conformes au § A.4.
- LibreOffice 24.2 : 7 classeurs réenregistrés pour de vrai. Filtre, plan et colonne masquée sont refusés ; `zeroHeight` est lu.
- Coût : pour 50 000 cellules, environ 9 à 10 s avant et 11 à 13 s après, mais la machine était partagée et une mesure est aberrante (17 s contre 11 s). Pour 200 000 balises `<col>` forgées, 11 s avant et 22 s après.

## Écarts à la spécification
1. **`<row>` retenues** : seulement les enfants directs de `<sheetData>`. Sinon, une `<row>` placée dans un `<extLst>` fausse le rattachement de la cellule (mutation détectée).
2. **`<col>` dont `hidden` ou `width` est de forme non lue et dont les bornes sont illisibles** : refus. La spécification ne tranche pas ce cas ; l'outil ne peut pas dire ce que la balise couvre.
3. **`min` ou `max` répété ou préfixé** sur une `<col>` masquée : refus de forme, comme un `min` ou `max` absent.
4. **Lecture de l'attribut en deuxième instruction** et non à la première ligne, à cause de `test_outdec.R`. Elle reste avant toute sélection de colonnes.
5. **Place du tableau** : `docs/tableaux/`, comme demandé. Celui de #720 est en fait dans `docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-720.md`. J'ai pris le format de nom des fichiers de `docs/tableaux/`.

## Questions pour `actuary`
- **Attribut périmé** : après `df$note <- NULL`, il garde ses anciennes positions. Mesuré : `yt` ou `xt` peut alors être dite masquée à tort, et une colonne masquée pourrait échapper (déduit, non essayé). C'est écrit dans l'en-tête d'`engine_lire_xlsx()`. Est-ce suffisant ?
- **`<col hidden=1>` sans guillemets** : ce n'est pas du XML, et la balise est ignorée (lecture du code, non essayé). Aucune règle ne le refuse. À laisser ?

## Textes proposés, non écrits
**README, « Usage sans Shiny »**, après le paragraphe sur les refus motivés :
> `engine_lire_xlsx()` refuse un classeur dont une ligne qui porte une valeur est masquée, filtrée, repliée ou de hauteur nulle (#749). Les colonnes masquées qui portent une valeur sont citées dans l'attribut `colonnes_masquees` du tableau ; `engine_lire_donnees_csv()` et `engine_lire_triangle()` refusent celles qu'ils lisent. Leur donner le tableau tel quel : choisir des colonnes avant (`df[, c("t", "xt", "yt")]`, `subset()`, `as.matrix()`) perd l'attribut, et en retirer une par `df$note <- NULL` le rend faux. Un CSV ne dit pas quelles lignes étaient masquées.

**CONTEXT.md, « Refus motivé de lecture »**, après « feuille à lire masquée (#720) » :
> , ligne masquée ou de hauteur nulle qui porte une valeur, et masquage écrit sous une forme non lue (#749)

et, en fin d'entrée :
> Le refus d'une colonne lue mais masquée n'est pas levé : c'est un motif « erreurs » d'`engine_lire_donnees_csv()` et d'`engine_lire_triangle()` (#749).

**CONTEXT.md, « Lecteur interne de classeur »** : « règles R0 à R13 », et :
> Il refuse les lignes masquées qui portent une valeur, et transmet les positions des colonnes masquées (attribut `colonnes_masquees`), que l'interprétation refuse si elle les lit (#749).

**ADR 0020** : annotation à faire, points listés au § 3 de l'avis d'`architect`.

## Surface d'impact documentaire (LaTeX, lignes à `8d6f2ac7`)
- **Index des fonctions** (l. 1028-1139 et 23290-23325) : nouvelles fonctions et constantes, attribut `colonnes_masquees`.
- **`sec:controles`** :
  - l. 5878-5882 : lecture de la feuille ;
  - l. 5895-5912 : formes refusées qu'un écrivain produit ; lignes et colonnes masquées à ajouter ;
  - règle nouvelle à écrire après « Désignation de la feuille lue » (vers l. 6030-6045) ;
  - l. 6305-6315 : limites, avec le texte du § A.8.
- **Nom de la règle** : ne pas écrire « R13 » dans le document. Il y désigne déjà la règle des volumes constants, comme R12 désigne un garde-fou des régressions.
- **Fiches, tableaux 1 et 2, décomptes, p-values** : aucun.

## Commit proposé (après visa, avec le relevé #702)
```
moteur: classeur dont des lignes ou colonnes lues sont masquées refusé (Refs #749)

Des années masquées, filtrées ou repliées entraient dans le calcul sans
message. Règle R13, dernière de l'admission : ligne à valeur masquée ou de
hauteur nulle, ou masquage de forme non lue, refusés. Colonnes : attribut
colonnes_masquees ; refus à l'interprétation de celles qui sont lues.
zeroHeight, ligne sans valeur et colonne non lue : sans effet.

Résultats : σ_USP rendu qui devient un refus, y compris pour des données
justes mais en partie masquées. 38 classeurs du corpus, exports et sept
références identiques.
Tableau : docs/tableaux/20261231-issue749-lignes-colonnes-masquees.md

Surface d'impact documentaire : index (fonctions et constantes nouvelles) ;
sec:controles (règle nouvelle, formes refusées, limites, CSV filtré) ;
ADR 0020 à annoter ; CONTEXT.md ; README. Fiches, tableaux 1 et 2,
décomptes : aucun.
```
