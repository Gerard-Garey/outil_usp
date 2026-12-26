*Rédigé par l'agent `audit` (IA, Opus, effort `xhigh`), seconde revue de version 4.0.0, étape 7, consultation 4 « lecture et écriture des fichiers, empreintes » (lot 4), le 26/12/2026. Tête auditée : `bc2c0a61` (`R/`, `app.R`, `tests/`, `DESCRIPTION` inchangés à `b7c428dd`).*

# Audit de version, lot 4 : `R/engine.R`, § 7 à 7quater

**En bref.** Le contrat fermé du classeur tient : aucune valeur mal lue sur les formes XML forgées, aller-retour au bit sur 1,2 million de nombres, tests qui détectent les 17 défauts injectés. Les défauts sont en amont et en aval de ce contrat : des fichiers mal formés ou altérés sont lus avec `ok = TRUE` et un σ_USP faux, sans message à l'écran.

| N° | Nature, gravité | Importance | Titre | Critère (ADR 0018) |
|---|---|---|---|---|
| N4-1 | défaut, majeur | haute | CSV : un guillemet isolé dans une note fait disparaître des années sans message | E1 |
| N4-2 | défaut, majeur | haute | Triangle sans ligne d'en-tête : la première année d'accident est prise pour l'en-tête et perdue | E1 |
| N4-3 | défaut, majeur | normale | Classeur altéré (somme de contrôle CRC fausse) : lu avec une valeur changée, sans message | E1 |
| N4-4 | défaut, majeur | normale | Première feuille masquée : ses données sont lues à la place de la feuille visible, sans le dire | E1 |
| N4-5 | défaut, majeur | normale | LibreOffice : toute note de deux lignes, même dans une autre feuille, fait refuser le classeur, avec un conseil inopérant | E5 |

Verdict : **conforme avec réserves**. Aucun constat ne touche une référence ni un résultat déjà versé.

## 1. Couverture

### 1.1 Lu en entier

| Fichier | Lignes |
|---|---|
| `R/engine.R` | 8655-12597 (§ 7, 7ter, 7quater) ; 1391-1430 en aperçu, 1420-1849 (assistants de cellules appelés par le lot) ; 640-677 |
| `tests/unitaires/test_empreinte_moteur.R` | 1-166 |
| `tests/unitaires/test_controles_entree.R` | 1-3047 (code, commentaires de tête exceptés) |
| `tests/donnees/*.csv` | les cinq |
| `docs/latex/doc_tests_usp.tex` | 4880-5130, 5225-5260, 5633-6110 (contrat du classeur et lecture des fichiers) |
| Brief, complément, `docs/agents/revue-de-version.md`, `.claude/rules/moteur.md` | en entier |

### 1.2 Lu en partie, ou par exécution

- `test_controles_entree.R`, 3048-6068, et `test_controles_entree_partie_2.R` (1882 lignes) : **libellé de chaque assertion et début de son corps, non chaque ligne**. Compensé par l'exécution complète (535 et 117 assertions, 0 échec) et, pour la partie 1, par une épreuve de mutation. La partie 2 porte presque entièrement sur les § 0, 1 et 8 (lot 1).
- `app.R` : 255-440, 1735-1830, 2530-2580 (appelants de la lecture et de l'écriture ; lot 6).
- `tests/donnees/classeurs/` : les 38 classeurs lus par le moteur, `LISEZMOI.md` lu aux deux tiers.
- ADR 0020 : contexte et décision, points 1 à 3.
- `README.md` : « Usage sans Shiny ».

### 1.3 Non couvert

- **Windows** : aucune mesure. Collision de noms à la casse près, chemins `X:`, blancs d'en-tête sous une page de codes : raisonnement seulement.
- **Excel et Google Sheets** : aucun classeur écrit par eux n'était disponible. LibreOffice 24.2.7.2 l'était, et a été mesuré.
- Plateforme sans `long double` : l'aller-retour au bit n'y est pas mesuré.
- `usp_lire_vecteur()` et `usp_charger()` (lot 1) : lues, non éprouvées ici.

### 1.4 Décisions et question reprise

Aucune décision D-n n'est attribuée à ce lot. Question d'`actuary-6` de la première revue (« contrat du classeur, `.tex` l. 5495-6090 ») : **le document décrit le code**, règle par règle, dans le même ordre ; une seule hypothèse qu'il pose est infirmée, celle de N4-5.

### 1.5 Vérifications exécutées

| Vérification | Résultat |
|---|---|
| Batteries du lot (parties 1 et 2, empreinte du moteur), sur une copie | 535, 117 et 20 assertions, 0 échec |
| Mutation : 17 défauts injectés ensemble dans une copie du moteur (doublons, limites, étendue, 16 chiffres, colonne i, tri par t, balisage, booléens, chiffres romains, dates, indices, chemins…) | 60 assertions en échec ; chacun des 17 est détecté |
| Aller-retour de `.xlsx_nombre()` : 6 × 200 000 doubles tirés, de 2^-1074 à 2^1023, sous-normaux compris | 0 écart, plus grand double et `-0` compris |
| Lecture sous `LC_ALL=C` contre `C.UTF-8`, 70 classeurs | 70 identiques |
| Classeurs LibreOffice (5 CSV du dépôt convertis, 15 forgés en Flat ODS), openpyxl 3.1.5, XlsxWriter 3.3.5 (tableaux, mise en forme conditionnelle, commentaires, dates, liens) | valeurs justes ou refus motivé, hors N4-4 et N4-5 |
| Empreintes : second calcul, second processus, relecture d'un `.rds`, après impression | identiques |
| Conversion de 71 écritures de nombres (`1d5`, `1L`, `1 000`, `1,5`, `0x10`, chiffres arabes ou pleine chasse, `5 €`…) | seules sont lues les écritures décimales, `Inf` et `NaN` (refusés à la validation) |

Scripts et classeurs : `/tmp/claude-0/s/343136038069/scratchpad/etape7/4/`.

**Incident.** Deux fichiers d'essai (`u.rds`, `c.rds`) ont été écrits par erreur à la racine du dépôt le temps de deux commandes, puis retirés. Ils n'ont pas été suivis par git ; `git status` est redevenu vide.

## 2. Constats de version

### N4-1 — CSV : un guillemet isolé fait disparaître des années sans message

- **Nature** : défaut, **majeur**. **Importance** : **haute**.
- **Objet** : `app.R:343-360` (`lire_tableau()`), même recette dans `README.md` (« Usage sans Shiny », `lire_csv()`), aval `engine_lire_donnees_csv()` (`R/engine.R:9094`).
- **Constat** : un guillemet double isolé, comme le signe des pouces dans une note (`5" tuyau`), ouvre pour `read.csv()` un texte qui avale les lignes suivantes. `count.fields()` rend `NA` sur ces lignes, et la garde de #518 (`which(nc > n_ent)`) ignore les `NA`. R émet au mieux l'avertissement « EOF within quoted string », que l'application laisse à la console (`app.R:309`). Un octet nul dans un nombre le tronque de même (`118<00>.41` lu 118).
- **Preuve** (`s9_csv.R`, `s11_effets.R`, `s19.R`), sur `donnees_ln.csv` augmenté d'une colonne `note` :

```
temoin                                    : ok = TRUE, T = 8, sigma_USP = 0.1114524114
note de la ligne 5 : 5" tuyau             : ok = TRUE, T = 5, sigma_USP = 0.0888170304   (annees 6 a 8 perdues)
sans colonne t, 5" en ligne 3, 6" en l. 6 : ok = TRUE, n = 5, xt = 104.2 102.25 109.34 132.4 131.22
                                            (annees 4 a 6 perdues au milieu, aucun avertissement de R)
```

  Avec une colonne `t`, la perte au milieu est refusée (années non consécutives) ; la perte en fin de fichier ne l'est pas.
- **Effet** : σ_USP calculé sur moins d'années que le fichier n'en porte. Seul signe : le nombre d'années affiché à l'import.
- **Solutions** :
  1. Refuser tout CSV dont un champ s'étend sur plusieurs lignes physiques (`anyNA(nc)`), dont le nombre de guillemets est impair, ou qui porte un octet nul, avec un motif propre. Couvre les trois cas. Une note de deux lignes, légitime, serait refusée ; l'export de l'outil n'en écrit pas.
  2. Refuser seulement le nombre impair de guillemets et l'octet nul : garde les notes de deux lignes, laisse passer le cas à deux guillemets.
  3. Garder la lecture et afficher un avertissement (« n lignes physiques lues comme m lignes de données »).
- **Avis** : solution 1, dans une fonction de lecture du moteur, partagée par l'application et le README : la recette y est aujourd'hui écrite deux fois.

### N4-2 — Triangle sans ligne d'en-tête : la première année d'accident est perdue

- **Nature** : défaut, **majeur**. **Importance** : **haute**.
- **Objet** : `engine_lire_triangle()` (`R/engine.R:9261-9388`), CSV et classeur.
- **Constat** : la ligne 1 est toujours prise pour l'en-tête, même faite de montants. Un carré sans en-tête est refusé (colonnes de trop). Depuis #567, un triangle I > J ne l'est plus : il perd sa plus ancienne année d'accident. Avec une ligne de plus que de colonnes, il devient un carré parfait, **sans aucun avertissement propre**. Si une colonne d'années est présente, elle est lue comme l'année de développement 0. Les séries ne sont pas exposées (colonnes prises par leur nom). Le `README.md` et le `.tex` exigent un en-tête en ligne 1, mais rien ne signale son absence.
- **Preuve** (`s11_effets.R`, `s12.R`) :

```
triangle_mw_trapeze.csv, avec en-tete                 : 8 x 6, sigma_USP = 0.0475797067
sans en-tete ni colonne i                             : ok = TRUE, 7 x 6, sigma_USP = 0.0516742186
sans en-tete, colonne d'annees gardee                 : ok = TRUE, 7 x 7, C(i,0) = 2, 3, ... 8, sigma_USP = 0.1206589266
triangle 10 x 9 synthetique, avec / sans en-tete      : 0.1396358507 / 9 x 9, 0.1273688353, avertissements_lecture vide
```

- **Effet** : σ_USP faux, `ok = TRUE`.
- **Solutions** :
  1. Refuser quand tous les en-têtes de développement sont des nombres qui ne forment pas une suite d'entiers à pas constant. Essayé (`s19.R`) : `0..7`, `1..8`, `2017..2024`, `12, 24, … 96` et `j0..j7` admis ; la ligne 2 des trois triangles du dépôt, refusée avec ou sans colonne `i`.
  2. Même règle, en avertissement de lecture affiché, sans refus.
  3. Écrire la limite au `.tex` et à l'aide de l'import.
- **Avis** : solution 1, règle à valider par `actuary` (Q-1).

### N4-3 — Un classeur altéré est lu avec une valeur changée

- **Nature** : défaut, **majeur**. **Importance** : normale (cause rare).
- **Objet** : `.xlsx_admettre()` (`R/engine.R:12051-12073`), `utils::unzip()`.
- **Constat** : l'archive porte la somme de contrôle (CRC-32) de chaque partie. `utils::unzip()` ne la vérifie pas, et le moteur non plus. Le contrat fermé contrôle la forme, pas l'intégrité. `openpyxl` et `unzip -t` refusent ces fichiers.
- **Preuve** (`forge.py`, `s3_crc.R`, `s11_effets.R`) : un octet altéré, `104.2` lu `904.2`, σ_USP 0,4192627523 au lieu de 0,0742782863, `ok = TRUE`, aucun avertissement ; `openpyxl` : « Bad CRC-32 for file 'xl/worksheets/sheet1.xml' ». Sur 1 307 classeurs altérés **d'un seul bit** dans le flux compressé de la feuille (longueur décompressée inchangée), 382 sont lus `ok = TRUE`, dont **63 avec une valeur de `xt` ou `yt` changée** (exemple : σ_USP 0,6196401663).
- **Effet** : une copie ou un téléchargement abîmé peut donner un σ_USP faux ; seule la relecture de la grille le révèle.
- **Solutions** :
  1. Contrôler CRC et taille des quatre parties lues, en R de base, et refuser. Prototype (`s16_crc.R`, une vingtaine de lignes) : 382 altérés sur 382 refusés, 70 sains sur 70 admis ; environ 3 s par Mo décompressé sur cette machine chargée. Ne pas passer par `memDecompress()` : un essai par cette voie a été interrompu faute de mémoire.
  2. Écrire la limite au `.tex` (règle « Archive »).
- **Avis** : solution 1. Y joindre le refus d'une partie présente deux fois dans l'archive (m-1).

### N4-4 — Première feuille masquée : ses données sont lues sans le dire

- **Nature** : défaut, **majeur**. **Importance** : normale.
- **Objet** : `.xlsx_fichier_feuille()` (`R/engine.R:10869-10935`) ; message d'import, `app.R:1735-1830`.
- **Constat** : le moteur lit la première feuille de calcul dans l'ordre du classeur, sans regarder l'attribut `state="hidden"`. L'utilisateur voit une autre feuille en premier. Le message d'import ne nomme pas la feuille lue. Le `.tex` énonce la règle d'ordre, mais ne dit rien des feuilles masquées.
- **Preuve** (`s10_lo.py`, `s13.R`) : feuille « Ancien » masquée (`xt` = 999), puis « Donnees » visible (`xt[1]` = 104,2). Classeurs écrits par LibreOffice et par openpyxl : `ok = TRUE`, `xt = 999 999 999…`, aucun avertissement.
- **Effet** : une ancienne version des données, masquée plutôt que supprimée, est calculée à la place de la bonne.
- **Solutions** :
  1. Refuser quand la feuille à lire est masquée, en la nommant ; et nommer la feuille lue dans le message d'import dès que le classeur en a plusieurs.
  2. Lire la première feuille visible : change la règle documentée.
  3. Écrire la limite au `.tex`.
- **Avis** : solution 1.

### N4-5 — LibreOffice : une note de deux lignes fait refuser tout le classeur

- **Nature** : défaut, **majeur** (affirmation infirmée, refus à tort). **Importance** : normale. Aucune valeur fausse.
- **Objet** : `XML_CODES_REFERENCE_BLANCS` et `.xlsx_controler_references()` (`R/engine.R:11761-11872`), décisions D-S1-23 et D-S1-25 ; `.tex`, « Contrat de forme du classeur ».
- **Constat** : LibreOffice écrit un saut de ligne dans une cellule `&#10;`, et une tabulation `&#9;`. Le moteur refuse ces références partout dans la table des chaînes, qui est commune à **toutes** les feuilles. Le motif conseille d'« enregistrer de nouveau le classeur depuis un tableur » : c'est déjà le cas, et recommencer donne le même refus. Le `.tex` suppose qu'aucun tableur n'écrit les formes refusées (« hypothèse non vérifiée ») : elle est fausse pour LibreOffice.
- **Preuve** (`s4_lo.R`, `s19.R`), LibreOffice 24.2.7.2 : `<t xml:space="preserve">deux&#10;lignes</t>` ; données saines en feuille 1, note de deux lignes en feuille 2 : « Classeur illisible : la partie xl/sharedStrings.xml du classeur porte un caractere ordinaire ou un blanc ecrit sous forme de reference numerique (chaine no 3 : &#10;) ». Le même texte écrit en clair par openpyxl et XlsxWriter est lu. Les cinq fichiers du dépôt convertis par LibreOffice sont lus à l'identique du CSV.
- **Effet** : un classeur correct est inutilisable tant que la note existe, et le motif n'aide pas à la trouver.
- **Solutions** :
  1. Admettre `&#9;` et `&#10;` et les décoder. Leur motif de refus était la lecture d'`openxlsx`, retirée depuis (ADR 0020) ; décodés, ils suivent le même chemin que le caractère écrit en clair, déjà admis.
  2. Ne contrôler que les chaînes citées par la feuille lue : débloque les notes des autres feuilles seulement.
  3. Garder le refus, corriger le conseil du motif et le `.tex`.
- **Avis** : solution 1, après avis d'`actuary` (Q-2) et visa, comme l'ADR 0020 le demande pour tout assouplissement.

## 3. Défauts mineurs

| N° | Emplacement | Défaut |
|---|---|---|
| m-1 | `R/engine.R:12051-12073` | Une partie présente deux fois dans l'archive (`zipfile` de Python en mode ajout) : la dernière est lue sans message (999 au lieu de 104,2). Deux noms qui ne diffèrent que par la casse : 104,2 sous Linux ; sous Windows, l'autre partie l'emporterait (raisonnement). À traiter avec N4-3 |
| m-2 | `R/engine.R:9815` | `engine_ecrire_xlsx()` supprime le fichier existant avant d'écrire : si l'archive échoue, l'ancien est perdu et le motif ne le dit pas (exécuté). Sans effet dans l'application, qui écrit dans un fichier temporaire |
| m-3 | `R/engine.R:9899` | `engine_ecrire_csv()` écrit une colonne de dates en jours (`18262`), alors que l'en-tête la dit égale à `write.csv()` (`2020-01-01`) et qu'`engine_ecrire_xlsx()` écrit la date |
| m-4 | `R/engine.R:9775`, `9915` | Colonne-matrice d'un data.frame : seconde colonne perdue en xlsx, lignes doublées en CSV, sans refus. Aucun export de l'application n'en porte |
| m-5 | `R/engine.R:10506`, `11926` | Deux motifs affichés disent que la lecture pourrait « figer » ou « arreter l'application ». C'était vrai d'`openxlsx`, retiré depuis #604 |
| m-6 | `R/engine.R:8703-8706`, `9081-9083`, `11825-11827` ; `tests/donnees/classeurs/LISEZMOI.md` | Textes périmés : lecture « avec openxlsx ou par le lecteur interne » ; « corpus de l'etape 10 » ; « Aucun test ne les lit encore », alors que la batterie lit les 38 classeurs |
| m-7 | `R/engine.R:9428` | L'écrivain n'échappe pas les suites `_xHHHH_` : le texte `_x0041_` est relu « A » par LibreOffice. Exports de l'application non concernés |
| m-8 | `R/engine.R:9211-9219` | Le motif des années non consécutives cite toutes les années : 339 123 caractères pour 50 001 lignes, quand les autres motifs s'arrêtent à cinq positions |
| m-9 | `R/engine.R:12536-12544` | Deux résultats `identical()` peuvent avoir deux empreintes « resultat » (copie passée par un `.rds` de version 2) : la limite n'est pas dite |

**Faits nouveaux, sans demande** : LibreOffice réécrit les nombres à 15 chiffres (écart relatif 2,9e-15 ; empreinte « donnees » changée), alors que chaque motif conseille de réenregistrer. Deux écrivains du corpus produisent la chaîne en ligne enrichie que R3 refuse : openpyxl (`CellRichText`) et XlsxWriter (`write_rich_string` en `constant_memory`).

## 4. Questions pour un autre relecteur

- **Q-1, pour `actuary`** (N4-2) : la règle « en-têtes de développement tous numériques : suite d'entiers à pas constant, sinon refus » écarte-t-elle un usage légitime ?
- **Q-2, pour `actuary`** (N4-5) : depuis l'ADR 0020, reste-t-il un motif de refuser `&#9;` et `&#10;`, auteur de D-S1-18 et D-S1-23 ?
- **Q-3, pour `actuary`** : un triangle **transposé** (années de développement en lignes) a la même forme qu'un triangle droit et est accepté sans message : `triangle_mw.csv` transposé donne 0,07428244853 au lieu de 0,04977646129. Faut-il un avertissement, ou une phrase au document ?
- **Q-4, pour le mainteneur** : E-18/11 écarte un corpus LibreOffice. L'outil est installé dans ce conteneur cloud et a donné N4-5 en une conversion. La décision tient-elle ?

## 5. Retour

- **Constats** : cinq défauts majeurs, aucun bloquant, aucune décision à reconfirmer. N4-1 à N4-4 ont la même racine : un fichier douteux est lu sans que l'écran le dise.
- **Ordre conseillé** : N4-1 et N4-2 ensemble, puis N4-3 avec m-1, puis N4-4 ; N4-5 après l'avis d'`actuary`.
- **Références** : aucune de ces corrections ne touche `tests/reference/`. Des fichiers aujourd'hui lus seraient refusés, ce qui est un changement de résultat : tableau avant / après et visa.
- **Verdict** : conforme avec réserves.
