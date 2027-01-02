*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « lecture des fichiers et formes admises des données », complément du 31/12/2026.*

# Complément : lectures achevées, règle d'AL-1 précisée

Ce complément suit `actuary-3-relecture-lecture-des-donnees.md`, qui n'est pas modifié. Même dépôt, `f6c08ce5`, `R/engine.R` au md5 `628769146d46e15757a2a46365c1a0d4`.

**En bref.**
- Les lectures dites partielles sont achevées, aux réserves du § 1.1.
- **Aucun verdict ne change** : 25 décisions confirmées, 2 renvoyées.
- **AL-1 et AL-2 sont maintenus**, et la gravité d'AL-1 aussi (majeur). Aucun constat nouveau.
- Nulle part le moteur ne rencontre l'attribut `hidden` d'une ligne ou d'une colonne (§ 2, AL-1, point 1).
- Défauts mineurs : m-8 ajouté (une limite de plus non écrite), m-5 retiré (déjà dit par les pièces).

## 1. Couverture

### 1.1 Ce qui a été lu dans cette relance

**En entier**
- `R/engine.R`
  - `engine_lire_triangle()`, en-tête et corps (l. 9575 et suivantes) ;
  - `engine_valider_donnees()` (l. 13378 et suivantes), `engine_valider_profondeur()`, `engine_valider_serie_retenue()` (l. 13596 et suivantes) ;
  - lecteur de classeur, pour D-57, D-60, D-62 à D-64 et AL-1 : `.xlsx_cellules()` (l. 10722-10798) ; `.xlsx_fichier_feuille()` (l. 11191-11300) ; en-tête de la règle de structure (l. 11326-11403) ; attributs de cellule et `.xlsx_controler_cellules()` (l. 11572-11857) ; références numériques (l. 12100-12256) ; archive, `.crc32()`, `.xlsx_repertoire()`, `.xlsx_controler_integrite()`, `.xlsx_admettre()` (l. 12385-12668) ; `engine_lire_xlsx()` (l. 12980-13062).
- Tableaux de #717, #718, #718 (colonne en plus), #719, #720 et #721, ligne à ligne. Pour les 38 classeurs du corpus de #720 et de #721, contrôle par filtre que les 38 lignes finissent par « oui ».
- Dossier de C2-3 : `audit-1`, `-2`, `-4`, `-5`, `-6`, `-7`, `-8` ; `actuary-4`, `-5`, `-7` (fin), `-8`, `-9` (fin), `-10`, `-11`, `-12`.
- Dossier de C2-6, pour #732 : `actuary-4`, `-6` ; `audit-3`, `-5`.

**Encore en partie**
- `mw_valider_triangle()` : l. 14545 à 14790 ; les dernières lignes (fin de l'avertissement de profondeur, assemblage du retour) n'ont pas été affichées.
- `audit-3-issue-719` : constats, contrat, motif et conclusion lus ; la rubrique « Vérifications exécutées » par extraits.
- Quelques cellules de tableau très longues des pièces ont été coupées à l'affichage (600 à 900 caractères), dont celle de m-1 d'`audit-2`.
- Tableau de la colonne en plus : la rubrique « Provenance » est coupée après la ligne du moteur d'avant.

**Non lu**
- Le reste du lecteur de classeur : corps de `.xlsx_controler_structure()`, des contrôles de relations et de désignation, de la table des chaînes partagées et des règles R5 à R12.
- `app-review-1` (C2-3), `regulatory-2` et `-3` (C2-6), non demandés ; scripts versés, PDF, textes réglementaires, hors portée.

### 1.2 Verdicts

Aucun ne change. Précisions tirées des lectures :

| D-n | Verdict | Ce que la lecture ajoute |
|---|---|---|
| D-42 | confirmée sur le fond | Une troisième limite du CSV, connue d'`audit-7` (m-4), n'est pas écrite non plus : m-8. |
| D-48 | confirmée | `audit-4` (m-2) : le motif dit « en-tête vide ou sans chiffre » à qui a écrit « V1 » ; portée étroite, remède juste. |
| D-53 | confirmée | `audit-8` (constat 1) : il manque un test pour une colonne incomplète à titre sans chiffre ; le code est juste. |
| D-57 | confirmée (pour `actuary`) | Six mineurs d'`audit-3`, dont un classeur forgé refusé au motif inexact ; aucun σ_USP en jeu. |
| D-60 | → AL-1 | Le code ne lit `state` que sur `<sheet>` (`R/engine.R:11264-11278`). |
| D-64 | confirmée (pour `actuary`) | La limite vaut aussi pour un `Type` de relation inattendu ; le document le couvre par son incise (`actuary-11`, C-1 ; `actuary-12`). |
| D-88 | → AL-2 | Deux pièces confirment mes mesures (ci-dessous). |
| D-159 | confirmée (pour `actuary`) | `audit-6` a comparé simulation et vrai paquet sur cinq cas ; ma mesure indépendante concorde sur le cas à σ_USP corrigé. |

## 2. Constats de version

### AL-1 — Les lignes et les colonnes masquées d'un classeur sont lues et calculées sans message (précisions)

Nature, importance, objet, effet et solutions : inchangés. Trois précisions.

**1. Le moteur ne rencontre nulle part le masquage d'une ligne ou d'une colonne.** *Vérifié, lecture du code.*
- `.xlsx_cellules()` ne lit que les balises `<c>`, leur `<v>` et leur `<is>` ; la position vient du seul attribut `r` de la cellule.
- Le commentaire du contrôle des attributs le dit : « Les attributs de `<row>` ne sont pas lus ici (la règle R3 les lit en tant que texte d'un segment de cellule) » (`R/engine.R:11578-11579`). Cette lecture ne cherche que la suite ` t=`, pour une autre règle.
- `<cols>` et `<col>` n'apparaissent dans aucun code du lecteur : `grep -n -E "<col[^a-z]|<cols" R/engine.R` ne rend que des commentaires (l. 10531, 11831, 12806-12807), dont aucun ne porte sur le masquage.
- `<sheetFormatPr>`, `<sheetPr>` et `<autoFilter>` ne sont pas lus : `grep -c -E "sheetFormatPr|autoFilter|sheetPr" R/engine.R` rend 0.
- `engine_lire_xlsx()` assemble le tableau à partir des seules références des cellules à valeur (l. 12996-13026).
- L'écrivain interne n'écrit ni l'un ni l'autre (`<row r="…">` seul, l. 10102-10110) : les exports de l'outil ne seraient pas touchés par une règle.

**2. Formes de masquage : ce qui est mesuré.** Classeurs écrits par openpyxl 3.1.5, dix années dont deux masquées, lus par `engine_lire_donnees_csv(engine_lire_xlsx(f))`. Commande : `LC_ALL=C.UTF-8 Rscript m7.R`.

| Forme | Ce qu'écrit openpyxl (XML relu) | Lecture |
|---|---|---|
| Lignes masquées à la main | `<row r="2" hidden="1">` | 10 années, aucun message (premier rapport) |
| Plan groupé replié | `<row r="2" hidden="1" outlineLevel="1">` | 10 années, aucun message |
| Lignes masquées par défaut | `<sheetFormatPr … zeroHeight="1"/>` | 10 années, aucun message |
| Colonne masquée | `<col hidden="1" … min="4" max="4"/>` | lue, aucun message |
| Hauteur ou largeur nulle | openpyxl **omet** `ht="0"` et `width="0"` | forme non mesurée |
| Lignes masquées par un filtre | — | *hypothèse* : même attribut `hidden` (premier rapport) |

**3. Règle de refus proposée.** Une règle de plus au contrôle d'admission, sur la feuille lue seulement.

| Cas | Condition de refus |
|---|---|
| Ligne masquée à la main, par un filtre ou par un plan replié | une balise `<row>` qui porte au moins une cellule à valeur a `hidden` vrai (`1` ou `true`) |
| Ligne de hauteur nulle | la même balise a `ht="0"` |
| Lignes masquées par défaut | `<sheetFormatPr>` a `zeroHeight` vrai |
| Colonne masquée ou de largeur nulle | un `<col>` à `hidden` vrai ou à `width="0"` couvre une colonne **que l'outil lit** et qui porte une valeur : toute colonne gardée d'un triangle ; `t`, `xt` ou `yt` d'une série |
| Attribut `hidden` répété, préfixé ou de valeur non prévue | refus de forme, comme pour `state` (#720) |
| Ligne ou colonne masquée sans aucune valeur | sans effet |

Le motif nomme les lignes (cinq au plus) ou les colonnes, dit que ces données seraient calculées sans être visibles, et donne le remède : afficher (retirer le filtre, déplier le plan) puis vérifier, ou supprimer, ou copier les seules lignes voulues dans une feuille neuve.

*Risque de refus à tort.*
- **Lignes : faible.** Toute ligne masquée qui porte une valeur est aujourd'hui lue comme une année. Le refus ne frappe donc que des classeurs où ce que l'outil calcule n'est pas ce que l'utilisateur voit. Reste le classeur dont les lignes masquées sont voulues dans le calcul (masquées pour l'impression, par exemple) : refusé, corrigé en les affichant. Une ligne d'en-tête masquée serait refusée de même.
- **Colonnes : faible si la règle se borne aux colonnes lues.** Une variante plus simple refuserait toute colonne masquée portant une valeur ; elle refuserait à tort un classeur de séries dont une colonne de notes ou de calculs est masquée, que l'outil ignore. Je l'écarte.
- **Corpus et exports** : l'écrivain interne n'écrit aucune de ces formes ; les 38 classeurs du corpus restent à passer au tableau avant / après.

*Ce que la règle ne couvrirait pas.*
- **Un CSV** : il n'a pas de lignes masquées. Si un tableur y exporte aussi les lignes masquées d'une feuille filtrée (*hypothèse*, non vérifiée), le même geste donne les mêmes années en trop, sans règle possible. La phrase de limite au document et dans l'aide reste donc due dans tous les cas.
- Une hauteur ou une largeur très petite mais non nulle ; une police de la couleur du fond ; un format de nombre qui n'affiche rien ; des données hors de la zone affichée ou imprimée.
- Le brouillon visible en première feuille, limite déjà écrite.
- Un écrivain qui marquerait le masquage autrement que par ces attributs (aucun connu de moi).
- Les formes de dimension nulle telles qu'un tableur les écrit : posées ici d'après le schéma, à éprouver sur un fichier réel.

*Place de la règle.* La restriction aux colonnes lues suppose que le lecteur transmette les colonnes masquées aux fonctions d'interprétation, comme il transmet le nom de la feuille (`feuille_lue`, D-61). C'est un choix d'architecture : question pour `architect` et `audit`.

**Gravité : maintenue, majeur, importance normale.**
- Même mécanisme et même effet que CV-28, que la séance du 26/12/2026 a classé majeur.
- Effet mesuré sur σ_USP et sur le facteur de crédibilité, jusqu'à la crédibilité pleine, sans aucun message du moteur.
- Geste courant : filtrer ou masquer des lignes est plus banal que masquer la première feuille.
- Réserve, pour que le mainteneur pèse : les lecteurs usuels lisent aussi les lignes masquées, et l'outil lit fidèlement ce que le fichier contient ; le statut d'import donne le nombre d'années importées. S'il juge cette relecture suffisante, le constat se ramène à une limite à écrire (solution 3) ; tant qu'elle n'est pas écrite, le défaut de documentation demeure.

### AL-2 — Numéro 4.1.0 : deux σ_USP corrigés, et non un seul (inchangé)

Deux confirmations, et un décompte.
- `actuary-6-relecture-finale-732` (§ 2) et `audit-3-issue-732` (M1) donnent 0,11137205 pour l'ancien moteur avec le vrai `bit64`, `xt` en `integer64` et les pertes du jeu : c'est ma mesure sous v4.0.0 (0,1113720507, `m3.R`). `audit-5-relecture-732` donne le cas du tableau, 0,1106439252 → 0,1112067739, que j'ai retrouvé contre v4.0.0.
- Tableaux de #717 à #721 relus ligne à ligne, avec celui de #732 : **exactement deux** σ_USP changent de valeur pour une entrée admise avant et après. Tous les autres changements sont des refus nouveaux, ou des refus devenus lectures.

## 3. Défauts mineurs

- **m-8 (ajouté).** `docs/latex/doc_tests_usp.tex:5826` : un CSV coupé dans sa dernière valeur est lu sans message, et la limite n'est pas écrite. `audit-7-revue-finale.md` (m-4) l'avait relevée. Remesuré (`m8.R`) : dernière ligne `8,131.22,117.` au lieu de `117.37`, `ok = TRUE`, σ_USP = 0,1111274840 au lieu de 0,1114524114. Même famille que m-1 : la liste des limites du CSV au document en compte une sur trois.
- **m-5 (retiré).** L'inexactitude de `tableau-718.md:36` est déjà dite par le tableau de la colonne en plus (§ 1, seconde note) et par `audit-8` (constat 2).
- m-1 à m-4, m-6 et m-7 : inchangés.

## 4. Questions pour un autre relecteur

- **`architect`, `audit`** — AL-1 : où porter la règle, et comment transmettre les colonnes masquées aux fonctions d'interprétation (attribut du tableau lu, à la façon de `feuille_lue`) ?
- Les questions du premier rapport restent posées.

## 5. Retour

- **Statut** : `complet` pour la relance, aux réserves du § 1.1 (fin de `mw_valider_triangle()`, une rubrique d'`audit-3-issue-719`, cellules coupées).
- **Résultat** : aucun verdict changé ; AL-1 précisé, gravité maintenue ; AL-2 inchangé ; un mineur ajouté, un retiré, soit sept.
- **Preuves**
  - *Vérifiées, par lecture* : les lignes du moteur citées en AL-1, point 1.
  - *Vérifiées, par mesure* : `m7.R` (formes de masquage) et `m8.R` (CSV coupé), quelques secondes chacune, un processus à la fois ; classeurs construits par `mk3.py`. Scripts dans `/tmp/claude-0/s/250433500012/scratchpad/al/`. Rien n'a été installé.
  - *Hypothèses* : un tableur écrit `hidden` pour les lignes filtrées ; il exporte en CSV les lignes masquées.
  - *Non vérifié* : hauteur et largeur nulles ; tout fichier écrit par Excel ou LibreOffice.
- **Informations manquantes** : celles du premier rapport.
- **Décisions non résolues** (mainteneur) : AL-1 et AL-2, inchangées.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ceux du premier rapport ; aucun nouveau.
- **Constats hors périmètre** : aucun nouveau.
- **Prochaine action recommandée** : porter AL-1 en séance avec la règle du point 3 et ses limites.
