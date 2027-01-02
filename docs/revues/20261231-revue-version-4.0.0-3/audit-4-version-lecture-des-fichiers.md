# Audit de version, étape 7, lot MB- : lecture et écriture des fichiers

**Verdict : conforme avec réserves.** Tête auditée `927a4400`, `R/engine.R` md5 `24daec70…`.
- Un défaut majeur : une dernière année écrite en formules non calculées est perdue sans message (σ_USP 0,1018 au lieu de 0,1115).
- Une décision à reconfirmer : dans une série, une colonne d'années titrée autrement que `t` est ignorée sans rien dire.
- Sept mineurs, dont trois touchent σ_USP.
- Les 20 décisions sont confirmées, dont deux avec réserve (D-48, D-185).

## 1. Couverture

**Lu en entier** (sauf mention) :
- `R/engine.R` : 1405-2000, 8752-9770, 10320-13275. Écrivain (9774-10320) : diff seul, commentaires uniquement.
- `R/charger_moteur.R` (inchangé depuis `4c5423d2`) et le README, « Usage sans Shiny ».
- `app.R` : 330-412 et 1590-1725.
- `test_lecture_csv.R`, `test_integrite_classeur.R`, `test_entetes_triangle.R`, bloc #749 de `test_controles_entree.R`, bloc README de `test_application.R`.
- `tableau_lecture_fichiers.R` : en-tête, sections 718, 719 et 749 en partie.
- `.tex` : 5085-5235 et 5805-6420.
- `docs/revue-de-version.md` : § 1, 3, 4 et 5, et mes lignes du § 2. État final précédent : constats de lecture.
- `audit-2` et `actuary-6` sur #749.

**Non couvert** : Windows, classeurs d'Excel, volets `openxlsx` et `zip` (paquets absents).

**Exécuté** :

| Vérification | Résultat |
|---|---|
| `test_lecture_csv` / `integrite_classeur` / `entetes_triangle` / `controles_entree` / `application` | 51 / 52 / 114 / 572 / 199 assertions, 0 échec |
| Trois classeurs réels, un bit changé par octet (un octet sur deux pour le troisième) : 13 896 essais | aucune valeur fausse lue |
| Les mêmes, coupés tous les 7 octets : 2 359 essais | aucun lu |
| 43 CSV fautifs ou inhabituels, 24 vecteurs, 9 classeurs XlsxWriter, 17 openpyxl | aucun nombre mal lu ; années en trop ou en moins : § 2, § 3 et limites déjà écrites |
| Cinq fautes cumulées dans un CSV, retirées une à une | ordre des refus conforme |
| Exemples du README, `run_engine()` et exports compris | valeurs justes, au bit |
| Manipulations de l'attribut `colonnes_masquees` citées au README | effets conformes au texte |
| 21 graines du coin 7 × 7, moteurs d'avant et d'après #712 | 3 franchissements : 12, 18 et 20 |

**Verdicts** :

| N° | Verdict |
|---|---|
| D-38 | Confirmée : ordre mesuré, égal à celui du document. |
| D-39 | Confirmée : ligne blanche gardée en fin, refusée au milieu ; un texte sans séparateur est refusé dès la lecture. |
| D-40 | Confirmée : même tableau sous `latin1`, `UTF-16` et `UTF-8`, option rendue après lecture et après refus ; gzip, bzip2 et xz lus. |
| D-42 | Confirmée : les limites existent. Celle du vecteur en ligne reste à écrire (#763). |
| D-47 | Confirmée : règle testée des deux côtés. |
| D-48 | Confirmée avec réserve : voir m-1. |
| D-50 | Confirmée : positions justes, colonnes vides retirées comprises. |
| D-54 | Confirmée : ordre du code et des tests ; le masquage passe avant les règles de contenu, comme voulu. |
| D-57 | Confirmée : 13 896 altérations, aucune valeur fausse. |
| D-58 | Confirmée : R de base, ZIP64 testé ; CRC de 5 Mo en 0,27 s. |
| D-59 | Confirmée : seule une coupure à 1 octet, donc sans signature, rend l'erreur ordinaire. |
| D-61 | Confirmée : l'attribut survit jusqu'au statut d'import. |
| D-62 | Confirmée : le texte admis est décodé une fois, par la même voie que les autres. |
| D-64 | Confirmée : σ_USP 0,4757 au lieu de 0,1115 remesuré, limite écrite. Le nom de la feuille lue la signale. |
| D-185 | Confirmée avec réserve : l'exemple de lecture est exécuté. Les autres exemples du README ne le sont pas par la batterie ; je les ai exécutés, ils sont justes. |
| D-186 | Confirmée : la recette du test est bien l'appel `read.csv()` de l'application avant #717, sans sa garde de longueur. 16 CSV couverts. |
| D-196 | Confirmée : archives forgées sans outil externe, CRC comparé à zlib, cas négatifs présents. |
| D-197 | Confirmée : formes admises, tableau identique. |
| D-199 | Confirmée : effectifs refaits (38 classeurs, 36 lus ; 7 triangles, 5 acceptés ; 21 graines, 3 franchissements). |
| D-200 | Confirmée : `a3d7f5c2` est un ancêtre de la tête, ses deux md5 sont ceux du script ; le contrôle de non-mélange a son cas négatif. |

## 2. Constats de version

### MB-1 — Formules jamais calculées : les dernières années disparaissent sans message

- **Nature** : défaut, **majeur**. **Importance** : normale. Critère E1.
- **Objet** : règle R8, `R/engine.R:11777` et `11802` (cellule sans valeur admise) ; retrait des lignes de fin, `R/engine.R:9221`.
- **Constat** : une cellule à formule sans résultat enregistré est lue comme vide. Si toute la dernière ligne est en formules, elle est retirée comme une ligne blanche. LibreOffice, lui, calcule à l'ouverture et montre les huit années.
- **Qui écrit cette forme** : openpyxl 3.1.5 sans `lxml`, qui n'est pas dans ses dépendances obligatoires. Il écrit `<f>A8+1</f><v />`. Avec `lxml`, il écrit `<v></v>`, et le même classeur est refusé (« valeur vide »).
- **Preuve** (`gen1b.py`, `t1b.R`, `t4.R`, `t14_app.R`) :

```
temoin, 8 annees saisies          : n=8  sigma=0.1114524114
derniere annee en formules        : n=7  sigma=0.1018180583   aucun avertissement de lecture
deux dernieres annees en formules : n=6  sigma=0.1002862956   aucun avertissement de lecture
meme classeur, openpyxl avec lxml : refuse, « A9 : valeur vide, B9 : valeur vide, C9 : valeur vide »
vu par LibreOffice (export CSV)   : 8 annees ; reenregistre par lui : n=8  sigma=0.1114524114
trapeze 8 x 6, derniere ligne     : 7 x 6  sigma=0.0561 au lieu de 0.0476, seul avertissement : cellules sous la diagonale
```

- **Effet** : σ_USP calculé sur moins d'années que l'utilisateur n'en voit. Seuls indices : « 7 annees importees » et la grille. Même nature que #717, #718 et #749.
- **Déjà décidé en partie** : l'admission de `<f>` sans `<v>` date du 15/11/2026 et un test la fige (`test_controles_entree.R:3393`). Je n'ai trouvé nulle part la perte d'années mesurée ni écrite.
- **Solutions** :
  1. Refuser une cellule à formule sans valeur, comme `<v></v>` l'est déjà. Essayé en copie, une ligne de code : les trois classeurs fautifs essayés sont refusés et 49 classeurs sur 49 restent lus à l'identique, dont les 38 du corpus. Cinq assertions de `test_controles_entree.R` au moins sont à revoir. Visa nécessaire, un σ_USP rendu devenant un refus. Le conseil du motif, réenregistrer depuis un tableur, fonctionne.
  2. Refuser seulement quand la formule vide est dans une ligne de fin retirée.
  3. Écrire la limite au document.
- **Avis** : solution 1. **Question pour `actuary`** : faut-il refuser aussi dans une colonne que l'outil ne lit pas ? Le refus de `<v></v>` le fait déjà.

### MB-2 — Séries : une colonne d'années titrée « annee » est ignorée sans message

- **Nature** : décision à reconfirmer. À la limite du défaut majeur : la même colonne dans un triangle a été classée majeure (#718). **Importance** : normale. Critère E1. Code antérieur au diff.
- **Objet** : `engine_lire_donnees_csv()`, `R/engine.R:8951` et `9530`. Convention du plan K5 (Q-56-7), figée par `test_application.R:693`.
- **Constat** : seuls `t` et `T` désignent l'année. Sous « annee », la colonne n'est pas lue : ligne de total, année manquante, année répétée et ordre inverse passent, alors que `t` les fait refuser ou ranger. Aucun message ne dit qu'une colonne a été ignorée.
- **Preuve** (`t5.R`), fichier `annee,xt,yt` ; valeur juste 0,1114524114 :

| Fichier | Années lues | σ_USP | Message |
|---|---|---|---|
| ligne « Total » en fin | 9 | 0,0905670084 | aucun |
| une année manquante | 7 | 0,1091824953 | aucun ; refusé sous `t` |
| une année répétée | 9 | 0,1125888422 | aucun |
| ordre décroissant, T = 6 | 8 | 0,1003 au lieu de 0,1178 | aucun |

- **Ce qui a changé depuis la décision** : #718 a fait de ce titre un refus dans le triangle.
- **Solutions** :
  1. Ajouter une information de lecture quand `t` manque et que d'autres colonnes remplies sont ignorées : les nommer et dire que seul `t` est contrôlé. σ_USP inchangé.
  2. Refuser une série sans `t` dont une colonne ignorée ressemble à des années.
  3. Reconnaître « annee », « année », « exercice ».
  4. Maintenir, et écrire les effets au document.
- **Avis** : solution 1. **Question pour `actuary`** : le texte, et le choix entre information et refus.

## 3. Mineurs

**Touchent σ_USP** (plancher de CV-12) :
- **m-1** `R/engine.R:9729` ; `.tex` 5146-5150 et 5164-5168. En-têtes `V1` à `V6` (ceux que R donne à une matrice sans noms) suivis de « Total », dans un trapèze : lu, 0,0417 au lieu de 0,0476, avec le seul avertissement de la diagonale. Avec `j0` à `j5`, refusé. Le document dit qu'il suffit qu'un autre en-tête porte un chiffre ; ici cinq ou six en portent, mais à leur propre position ils sont tenus pour vides (`t11_v1.R`).
- **m-2** Limites de #749. Une ligne couverte par une fusion « contenu gardé » de LibreOffice est lue : 9 années, 0,1380 au lieu de 0,1115 (`genm.py`, `t17.R`). À ajouter au § A.8 d'`actuary-5`, qui cite déjà la couleur et le format.
- **m-3** Série sans colonne d'années et ligne de total : 0,0906 au lieu de 0,1115, limite non écrite (`t1.R`). Le vecteur en ligne suivi de son total lit de même 9 valeurs (`t13_vect.R`).

**Sans effet sur un résultat** :
- **m-4** `.tex` 6360, `R/engine.R:12973`, README l. 145. Un en-tête ` xt` est dit refusé en CSV (« mesuré »). C'est vrai entre guillemets seulement : `t, xt,yt` est lu, R retirant les blancs de l'en-tête (`t9_readme.R`).
- **m-5** `CONTEXT.md`, l. 210 et 214 : encore « R0 à R12 », rien sur les lignes et colonnes masquées. Le texte était dû à l'étape 6 (`coder-4`, amendé par `actuary-6`, R2).
- **m-6** `.tex`, contrat du classeur : la règle R13 manque. Attendu, étape 9.
- **m-7** `R/engine.R:9509` : l'attribut périmé en appel direct, remesuré, déjà porté au mainteneur.

## 4. Scripts à verser

24 fichiers dans `/tmp/claude-0/s/250433500012/scratchpad/aud7b/_verser/`. Preuves principales :
- MB-1 : `gen1b.py`, `t1b.R`, `t4.R`, `t14_app.R`, `t15_proto.R`.
- MB-2 : `t5.R`.
- Mineurs : `t11_v1.R`, `genm.py`, `t17.R`, `t1.R`, `t9_readme.R`, `t13_vect.R`.
- Altérations et graines : `t7_octets.R`, `t18_graines.R`.

**À savoir avant de verser** :
- Les chemins y sont absolus et les classeurs d'essai restent dans `_mes/`.
- `gen1b.py` se lance avec `OPENPYXL_LXML=False`.
- Trois classeurs viennent de scripts en ligne non versés : `masq.xlsx`, `format_vide.xlsx` et ceux de `t12.R`.
- `t18_graines.R` lit le moteur de `a7acd525`, extrait par `git show`.

Rien n'a été écrit dans le dépôt ni dans `aud7`.
