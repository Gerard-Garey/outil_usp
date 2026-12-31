> *Rédigé par l'agent `actuary-approfondi` (IA), le 31/12/2026. `R/engine.R` lu à `c58583b4`, md5 `628769146d46e15757a2a46365c1a0d4`, inchangé à `a1892055`. Aucun fichier du dépôt modifié.*

# #749 (spécification) et #755 (relecture)

**Verdicts**
- **A, #749 : spécification complète, alignée sur la place fixée par `architect`** (lignes : R13 à l'admission ; colonnes : attribut, puis refus à l'interprétation). Trois points à préciser dans son avis (§ A.7).
- **`zeroHeight` est retiré de la règle.** La ligne `zeroHeight` d'`actuary-3b` (§ 2, points 2 et 3) était une erreur : les lignes écrites au fichier restent visibles.
- **`ht="0"` et `width="0"` : refus.** XlsxWriter écrit bien `width="0"` sans `hidden`.
- **B, #755 : le texte de `regulatory` est à corriger.** Son renvoi au règlement est juste. Posé dans l'aide, il se lirait aussi pour les primes, où des données brutes sont admises. Texte corrigé au § B.

---

# A. Spécification de #749

## A.1 Mesures

J'ai appliqué un prototype (R13 et attribut) à une copie du moteur, puis je l'ai essayé sur :
- 70 classeurs forgés ;
- 8 classeurs écrits par XlsxWriter 3.3.5 ;
- 11 classeurs réenregistrés par LibreOffice 24.2.7.2.

Résultats de non-régression :
- **38 classeurs du corpus et 3 exports de l'outil** : tableau lu et interprétation `identical()` avant et après, 41 sur 41.
- `test_controles_entree.R` sur le prototype : 553 assertions, 553 ok ; les volets `openxlsx` et `zip` sont sautés, faute de ces paquets.

Contrôle des points de l'avis d'`architect` :

| Point | Ma mesure |
|---|---|
| 1. `zeroHeight` | Confirmé. LibreOffice affiche les lignes écrites, et réenregistre `zeroHeight="true"` avec `hidden="false"` par ligne. XlsxWriter (`hide_unused_rows`) écrit la même forme pour cacher les lignes *inutilisées*. Refuser serait un refus à tort. |
| 2. `hidden="false"` partout | Confirmé. |
| 3. Filtre | Confirmé : filtre posé dans LibreOffice, `hidden="true"`. |
| 4. Dimension nulle seule | Affichée par LibreOffice : confirmé. « Aucun écrivain connu » est **inexact pour `width`** : `set_column(2, 2, 0)` de XlsxWriter écrit `<col … width="0" customWidth="1"/>`. Pour une ligne, `set_row(1, 0)` écrit `hidden="1"`. |
| 5. `collapsed` seul | Confirmé : lignes et colonnes masquées par LibreOffice. Aucun écrivain essayé ne le produit : LibreOffice écrit `hidden` ; XlsxWriter aussi, si on le demande. |
| 6. Colonnes vides à droite | Confirmé : sans effet. |
| 7. CSV d'une feuille filtrée | Confirmé : 10 années pour 8 visibles, σ_USP = 0,1198444416, aucun avertissement. |
| 8. `<xdr:col>` et `cols` préfixé | Confirmé : lecture identique pour le premier, refus de forme pour le second. |

**Pourquoi refuser une dimension nulle seule.** L'auteur a voulu une hauteur ou une largeur nulle, et les tableurs peuvent diverger sur l'affichage (Excel masquerait : *hypothèse*). L'outil ne peut donc pas dire si la valeur est vue. Un refus à tort se corrige en réenregistrant. Une lecture à tort change σ_USP sans message.

## A.2 Frontière : quelles valeurs comptent

**Une cellule compte si son texte lu, chaînes partagées et entités résolues, n'est pas vide après `.nettoyer_cellules()`.** C'est la définition de la cellule vide de `.retirer_lignes_colonnes_vides()`, à réemployer telle quelle.

| Cellule | Compte ? |
|---|---|
| nombre (0 compris), booléen, texte (en-tête compris) | oui |
| formule : valeur en cache non vide | oui |
| formule à résultat `""` (`t="str"`, `<v></v>`), ou sans `<v>` | non |
| cellule stylée sans valeur, `<v/>`, chaîne vide ou faite de blancs | non |

**Ne pas prendre `!is.na(cc$v) | cc$is`.** Mesuré : une ligne 10 masquée ne portant qu'une formule à résultat `""`, ou un texte blanc, serait alors refusée. L'outil la lit juste aujourd'hui (8 années, 0,1114524114). C'est le modèle ordinaire dont les lignes de réserve sont masquées. La fonction doit donc recevoir `partagees` en plus de `xml` et `cc`.

**Aucun refus à tort côté lignes** : une ligne qui porte une valeur, dans n'importe quelle colonne, est déjà soit lue comme une année ou comme l'en-tête, soit refusée.

## A.3 Règle

**Lignes (R13, après R12, erreur `usp_refus_lecture`)**
- La ligne visée est la `<row>` qui contient la cellule. Elle est citée par la référence de la **cellule**, jamais par `<row r>`.
- Refus si la `<row>` a `hidden` à `1` ou `true`, ou si `ht` vaut zéro en nombre (`0`, `0.0`).
- L'en-tête suit la règle commune : masqué, l'utilisateur ne peut pas voir quelle colonne est `xt` et laquelle est `yt`.

**Colonnes (attribut `colonnes_masquees`)**
- Positions des colonnes couvertes par un `<col>` à `hidden` vrai ou à `width` nul, et portant au moins une cellule qui compte, en-tête compris. Attribut absent sinon.
- Chevauchement de plages : réunion, comme LibreOffice (mesuré).
- Refus (`ok = FALSE`) pour les séries si `t`, `xt` ou `yt` en fait partie.
- Refus pour le triangle si une colonne gardée en fait partie, **`i` comprise** : elle est lue et contrôlée, et peut à elle seule faire refuser le fichier.
- Autre colonne d'une série : sans effet, sans message.

**Forme (à l'admission, avant le refus des lignes)**, sur les `<row>` qui portent une valeur et les `<col>` qui en couvrent une :
- `hidden`, `ht` ou `width` répété ou préfixé ;
- `hidden` autre que `0`, `1`, `true`, `false`, casse et blancs compris ;
- `ht` ou `width` non décimal ou négatif ;
- `<col>` masquée dont `min` ou `max` est absent, non entier, hors de 1 à 16384, ou `min` > `max` ;
- `cols` ou `col` préfixé avant `<sheetData>`.

**Pièges**
- `x14ac:dyDescent`, `spans`, `collapsed`, `outlineLevel` et tout autre attribut restent sans effet.
- `hidden='1'` et `hidden="&#49;"` valent `1`.
- Ne jamais développer `min:max` : comparer aux colonnes à valeur.

## A.4 Table des cas

« Anciennes » : jeu de contrôle précédé de t = −1 (95 ; 85) et t = 0 (99 ; 60), en lignes 2 et 3. La lecture est la même en primes et en réserve n° 1. « Identique » : tableau, interprétation et résultat `identical()` à l'avant.

**Lignes** (les trois méthodes)

| Forme | Attendu |
|---|---|
| `<row r="2" hidden="1">`, `hidden="true"`, `hidden='1'`, `hidden="&#49;"` | refus, ligne 2 |
| `hidden="1" outlineLevel="1"`, puis `collapsed="1"` sur la ligne visible (plan replié) | refus, lignes du plan |
| ligne filtrée (`hidden` et `<autoFilter>`) | refus |
| ligne 1 (en-tête) `hidden="1"` | refus, ligne 1 |
| première ou dernière ligne d'un triangle masquée | refus |
| `ht="0"`, avec ou sans `customHeight` ; `ht="0.0"` | refus |
| `hidden="0"` ou `hidden="false"` sur toutes les lignes ; `outlineLevel="1"` seul | identique |
| `<sheetFormatPr zeroHeight="1">`, lignes sans `hidden`, ou avec `hidden="0"`, ou avec `ht="15"` | **identique** |
| `zeroHeight="1"` et `hidden="1"` sur une ligne à valeur | refus par `hidden` |
| ligne masquée à cellules stylées, à texte blanc, à formule `""` ou à formule sans `<v>` | identique |
| ligne masquée portant une note seule | refusé avant ; motif nouveau |
| `hidden="0" hidden="1"`, `x:hidden="1"`, `"TRUE"`, `"2"`, `""`, `" 1 "` ; `ht="abc"`, `ht="-1"` | refus de forme |
| `Hidden="1"` (autre nom d'attribut) ; `ht="0.75"` ; `x14ac:dyDescent` | identique |
| `collapsed="1"` seul | identique (limite) |

**Colonnes**

| Forme | Primes, réserve n° 1 | Triangle |
|---|---|---|
| `<col min="3" max="3" hidden="1">`, avec ou sans `width`, ou `hidden="true"`, sur une colonne lue | refus (`t`, `xt` ou `yt`) | refus (`i` ou une année de développement) |
| `min="2" max="16384" hidden="1"` | refus, B et C seulement | refus, colonnes à valeur seulement |
| `min` juste après la dernière colonne, `max="16384" hidden="1"` | identique | identique |
| `width="0"` ou `"0.0"`, sans `hidden` | refus | refus |
| colonne `note` masquée, avec valeurs | **lue** ; σ_USP identique, seul l'attribut s'ajoute | refus |
| colonne à en-tête seul, masquée | sans effet si elle n'est ni `t`, ni `xt`, ni `yt` | déjà refusé (« Colonne(s) vide(s) portant un en-tete »), motif inchangé |
| deux `<col>` qui se chevauchent, une seule masquée | refus | refus |
| `hidden="0"` ou `"false"` ; `defaultColWidth="0"` | identique | identique |
| forme répétée, préfixée ou `"TRUE"` ; `min` absent ; `min` > `max` ; `<x:cols>` | refus de forme | refus de forme |
| `<xdr:col>` ou `<xdr:row>` après `</sheetData>` | identique | identique |

**Combinaisons à tester**
- Lignes et colonnes masquées ensemble : motif des lignes seul.
- Classeur déjà refusé à l'admission et masqué : motif d'avant.
- Plus de cinq lignes masquées : cinq positions, puis « et n autre(s) ».

## A.5 Textes des motifs

**Lignes**
> Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) %s). L'outil lit toutes les lignes : ces valeurs seraient lues sans etre visibles dans le tableur. Afficher toutes les lignes (retirer le filtre, deplier le plan, puis afficher les lignes masquees), verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur. Si le tableur ne propose pas ces commandes, copier les donnees voulues dans un nouveau classeur et verifier qu'il ne porte rien d'autre.

**Colonnes** (lettres de la feuille)
> Colonne(s) %s de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. Leurs valeurs seraient lues sans etre visibles dans le tableur. Afficher ces colonnes, verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur.

**Forme** (positions : `ligne 2 : hidden`, `balise <col> 3 : min`, `balise <cols> prefixee`)
> Classeur illisible : dans la feuille lue, le masquage ou la dimension d'une ligne ou d'une colonne est ecrit sous une forme que l'outil ne lit pas (%s) ; l'outil ne peut pas dire si les valeurs sont visibles. Enregistrer de nouveau le classeur depuis un tableur, puis verifier que toutes les lignes et colonnes utiles sont affichees.

Le motif ne doit pas conseiller un export CSV : il garderait les lignes masquées.

## A.6 Tableau avant / après

Section `749` de `tests/tableau_lecture_fichiers.R`, mêmes réglages que la section 720 (B = 99). Moteur d'avant pris sur `main`, md5 `62876914…`.

**1. Lus avant sur d'autres données que celles vues, refusés après**

| Cas | σ_USP avant | σ_USP des données visibles |
|---|---|---|
| Primes, 2 années anciennes masquées | 0,1198444416 | 0,1114524114 |
| Réserve n° 1, même classeur | 0,1172444416 | 0,1073524114 |
| Primes, autre segment filtré (16 lignes) | 0,1985377623 (*relevé d'AL-1, non refait*) | 0,1114524114 |
| Triangle 8 × 8, `j6` et `j7` masquées | 0,0497764613 | 0,0475797067 |
| Trapèze 8 × 6, deux premières lignes masquées | 0,0475797067 | 0,0588354547 |

Pour la dernière ligne, les deux valeurs sont mesurées sur les tableaux ; le classeur masqué reste à construire. Ajouter le plan replié, `ht="0"` et un classeur réenregistré par LibreOffice (attributs reproduits, sans dépendance à LibreOffice).

**2. Lus justement avant, refusés après : à mettre en tête de la demande de visa.** σ_USP rendu qui devient un refus, données exactes.
- En-tête masqué ; `yt` ou `t` masquée ; `width="0"` : 0,1114524114.
- Colonne `i` ou dernière ligne du triangle masquée : 0,0497764613.
- Un cas de forme non prévue (`hidden="TRUE"` sur le témoin).

**3. Déjà refusés, motif seul changé** : ligne de note masquée.

**4. Inchangés (`identical()`)**
- 38 classeurs du corpus, dont 36 à σ_USP rendu ; 3 exports de l'outil.
- `hidden="false"` partout.
- `zeroHeight` avec colonnes de droite masquées (forme de XlsxWriter).
- Ligne masquée à formule `""`.
- Colonnes vides masquées jusqu'à 16384.
- Colonne `note` masquée, à l'attribut près.

**Cas négatifs à exécuter** : fichier masqué lu après comme avant ; refus sans la classe `usp_refus_lecture` (lignes) ; colonne `note` jugée refusée ; attribut absent alors qu'une colonne est masquée ; σ_USP décalé ; tableau vide.

**À dire au visa** : la règle retenue en séance citait `zeroHeight` ; il est retiré, mesure à l'appui.

## A.7 Écarts avec l'avis d'`architect`

1. **« Cellule à valeur »** : son prototype retient `!is.na(v) | is`. À remplacer par la définition du § A.2, sinon refus à tort mesurés.
2. **« Aucun écrivain connu » de `width="0"`** : inexact (XlsxWriter).
3. **`min` ou `max` illisible** : refus seulement si la `<col>` est masquée ; sinon la balise est sans effet.

Je suis d'accord sur le reste. Mon prototype refusait les colonnes du triangle avant le retrait des vides. Sa place, après `.retirer_lignes_colonnes_vides()`, est meilleure : elle garde davantage de motifs d'avant. Elle n'a pas été essayée sur ma table.

**Ce que changerait un refus des colonnes à l'admission** : un seul cas de la table, la colonne `note` masquée d'une série, qui deviendrait un refus à tort.

## A.8 Limites à écrire au document

Texte proposé pour `docwriter`. **Je l'ai dicté : une autre consultation doit le relire dans son contexte.**

> Limites. Un fichier CSV ne dit pas quelles lignes étaient masquées~: exporté d'une feuille filtrée, il peut porter toutes les lignes, que l'outil lit alors sans message (mesuré, LibreOffice~24.2~: dix années lues pour huit visibles, $\sigma_{\mathrm{USP}} = 0{,}1198$ au lieu de $0{,}1115$~; comportement d'Excel non vérifié). Ne sont pas reconnus non plus dans un classeur~: une hauteur ou une largeur très petite mais non nulle~; un plan replié signalé par le seul attribut \code{collapsed}, que LibreOffice masque et qu'aucun écrivain essayé ne produit (mesuré)~; une largeur de colonne nulle par défaut (\code{defaultColWidth})~; une valeur rendue invisible par sa couleur ou son format de nombre. La règle n'a été essayée sur aucun classeur écrit par Excel~: qu'il marque par \code{hidden} les lignes filtrées et repliées est une hypothèse. Seule la relecture des données affichées contre leur source couvre ces cas.

Le document doit dire aussi :
- `zeroHeight` est sans effet, et pourquoi ;
- une dimension nulle seule est refusée alors que LibreOffice affiche la ligne ou la colonne ;
- une colonne masquée non lue est sans effet ;
- l'attribut se perd si l'on choisit des colonnes avant l'interprétation (README aussi).

---

# B. Relecture du texte de #755

**Verdict : à corriger, puis à poser.** Le règlement est bien cité (consolidation du 14.11.2024, C(2)(c) et (d), D(2)(f) et (g), relus en texte). Quatre défauts :

1. **Portée ambiguë (à corriger impérativement).** L'aide des séries est un seul paragraphe pour les primes et la réserve n° 1. « Montants nets de reassurance… » s'y lirait pour les deux, alors que les primes admettent des données brutes (B(2)(c), `app.R:826-829`).
2. **« Nets […] de titrisation »** ne veut rien dire seul : ce sont les montants recouvrables au titre des *véhicules* de titrisation.
3. **« selon les contrats »** : le moteur et le panneau des primes disent déjà « conformement aux contrats en place pour les douze mois a venir ». Garder ces mots.
4. **Rien ne dit que l'outil ne contrôle pas ce point.** À ajouter, en quelques mots.

**Texte corrigé, réserve n° 1**, après « (annexe XVII, C(1)(a)). » et avant « Le fichier d'echange est » :
> Pour le risque de reserve 1, x_t et y_t sont nets des montants recouvrables de la reassurance et des vehicules de titrisation, conformement aux contrats en place pour les douze mois a venir, et comprennent les depenses de gestion des engagements (annexe XVII, C(2)(c) et (d)) ; l'outil ne le verifie pas.

**Texte corrigé, réserve n° 2**, après « les cellules restantes sont laiss&eacute;es vides. » :
> Les montants C(i,j) sont nets des montants recouvrables de la reassurance et des vehicules de titrisation, conformement aux contrats en place pour les douze mois a venir, et comprennent les depenses de gestion des engagements (annexe XVII, D(2)(f) et (g)) ; l'outil ne le verifie pas.

- L'assertion #686 de `test_application_partie_2.R` (l. 685-689) compare le texte d'un seul tenant jusqu'à « Le fichier d'echange est » : à compléter dans le même commit. L'assertion du triangle (l. 675-678) n'est pas touchée.
- Ce texte est dicté : **`regulatory` doit le relire en place**, puis `app-review` juge la longueur.

**Réponse à la question de `regulatory`** : non, des données brutes ne donnent pas toujours un σ_USP plus élevé. Mesuré en réserve n° 1 (II-1, T = 8) :

| Données | σ_USP |
|---|---|
| brutes | 0,1073524114 |
| nettes d'une quote-part de 30 % | 0,1073524113 |
| nettes d'une tranche fixe de 30 épuisée chaque année | **0,1309456068** |

Saisir des données brutes à tort peut donc **sous-estimer** le paramètre. « Ici l'erreur est prudente » ne se généralise pas. C'est un motif de plus pour compléter l'aide.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : spécification de #749 prête pour `coder-approfondi` ; texte de #755 corrigé.
- **Preuves**
  - *Vérifiées, mesure* : scripts dans `/tmp/claude-0/s/133555905580/scratchpad/act1/scripts/`, **à verser au dossier de la revue** :
    - `gen.py`, `xw.py` : classeurs forgés et classeurs de XlsxWriter ;
    - `vis.py`, `vis2.py` : visibilité dans LibreOffice par UNO, exports CSV ;
    - `patch.py`, `lire.R` : prototype et lecture ;
    - `corpus.R` : 38 classeurs et 3 exports ;
    - `csv.R`, `divers.R` : CSV relus, réserve n° 1 nette ou brute, trapèze.
  - *Vérifiées, lecture* : lecteur de classeur, `engine_lire_donnees_csv()`, `engine_lire_triangle()`, aide d'`app.R`, annexe XVII C(2) et D(2).
  - *Hypothèses* : tout comportement d'Excel (`hidden` pour un filtre ou un plan, affichage de `ht="0"` et `width="0"`, export CSV).
  - *Non vérifié* : texte d'ECMA-376 (`zeroHeight` : lignes masquées par défaut), connu par un résumé de recherche seulement ; la définition de « visible » repose donc sur LibreOffice. Les textes de motif définitifs et la place finale du contrôle des colonnes n'ont pas été exécutés.
- **Informations manquantes** : aucune qui bloque. Aucun essai sur classeur Excel n'est proposé (CV-6).
- **Décisions non résolues** (mainteneur, au visa) :
  - retrait de `zeroHeight` ;
  - refus de classeurs aux données justes mais masquées (§ A.6, groupe 2) ;
  - refus d'une largeur ou d'une hauteur nulle que LibreOffice affiche.
- **Critères déclenchés** (`routage.md`, § 4) :
  - changement de résultat (σ_USP rendu qui devient un refus) ;
  - désaccord partiel avec `architect` sur la cellule à valeur, tranché par une mesure ;
  - correction d'`actuary-3b` (`zeroHeight`).
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** :
  1. `coder-approfondi` (`high`) sur `claude/regeneration-749`, avec cette spécification et l'avis d'`architect`, puis `audit`, tableau et visa.
  2. Pour #755 : relecture du texte par `regulatory`, puis `coder`, `audit` léger et `app-review`.
  3. Au passage de `docwriter` : relecture du § A.8 par une consultation neuve.
