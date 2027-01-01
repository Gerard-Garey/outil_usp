# Validation de fond, lot B : #764 et #771

**Entrées contrôlées**
- Clone à `588a9a28`. Les md5 des deux patchs sont conformes.
- `R/engine.R` vaut `c7ca0fb1…` après #764 et `dd9f6f07aa416d609ae1f80b63891223` après #771.
- J'ai refait les deux tableaux sur 1 processus : `CONTROLES OK`. Seules les lignes « Commande » et « Processus, durée » diffèrent des essais.
- Rien n'a été écrit dans le dépôt.

| Point | Verdict |
|---|---|
| #764, règle, code et tableau | **validé** |
| #764, motif dicté (`TEXTE_REFUS_FORMULES`) | **validé mot pour mot** ; une limite à écrire dans le document |
| #771, règle et code | **validé** |
| #771, tableau et commentaires | **réserve R1, à lever avant le visa** : une explication est fausse |
| #771, motif rédigé par le codeur | **réserve R2** : la condition « bit64 chargé » doit être explicite |
| `theta_equiv` | **étendre**, avec l'accord exprès du mainteneur |

---

## 1. Verdict par issue

### #764 : validé

Aucune méthode statistique ne change. Seule l'admission du fichier change.

| Groupe du tableau | Explication |
|---|---|
| 1. Coût (5 lignes) | Les données étaient des valeurs, les formules étaient ailleurs. σ_USP était juste. Le refus est le prix de la règle « partout ». |
| 2. Lus faux (8 lignes) | La dernière ligne ou colonne était lue vide, puis retirée. Séries : T = 7 ou 6 au lieu de 8. Trapèze : 7 × 6. Triangle : 8 × 7. σ_USP est trop bas en séries et pour le triangle, trop haut pour le trapèze (0,0561 au lieu de 0,0476). |
| 3. Déjà refusés (3 lignes) | Seul le motif change, et il devient plus utile. |
| 4. Inchangés (9 lignes) | Un résultat est enregistré, même vide, ou il n'y a pas de formule. |
| 5. Corpus (38 classeurs) | Identiques au bit, dont 2 déjà refusés au même motif. |

**Essai indépendant** : 25 classeurs écrits par openpyxl 3.1.5 et XlsxWriter 3.3.5, puis réenregistrés par LibreOffice.
- Les 12 classeurs d'openpyxl sont tous refusés avec les cellules citées. Après réenregistrement, les 12 rendent le bon σ_USP : 0,1114524114, 0,0497764613 ou 0,0475797067.
- Le remède annoncé par le tableau pour les lignes de coût est donc vérifié pour les notes, la ligne de réserve et les projections. Je n'ai pas essayé la formule isolée en F12.

### #771 : code validé, tableau à corriger

| Groupe du tableau | Explication |
|---|---|
| T = 6 ou 5, `bit64` chargé | T est ignoré et 8 années sont retenues. σ_USP est faux, et la p et le verdict du TOST portent sur 8 années. Sur le jeu intérieur, l'ALERTE remplace l'INFO des 6 années. |
| T = 8 | Le résultat était juste par coïncidence. C'est un coût. |
| `delta_equiv`, `bit64` non chargé | La marge est lue 4,4e-323, donc nulle en pratique : p = 0,5255 et 0,6395. |
| `delta_equiv`, `bit64` chargé | **Autre mécanisme, voir R1.** |
| Déjà refusés | Seul le motif change. |
| Nombres ordinaires (16 lignes) | Objets identiques. |

**R1 (à lever avant le visa). L'affirmation « marge lue comme presque nulle » est fausse quand `bit64` est chargé.** La marge de 9 est alors bien utilisée. C'est la constante estimée a qui perd ses décimales dans `a + Delta` et `a - Delta`.

| Jeu | a | p avec a tronquée et Δ = 9 | p du tableau | p si Δ = 0 |
|---|---|---|---|---|
| `donnees_ln.csv` | 3,587 → 3 | 0,4574 | 0,4574 | 0,5255 |
| `donnees_ln_interieur.csv` | −2,130 → −2 | 0,1323 | 0,1323 | 0,6395 |

Passages à rendre vrais :
- le texte « Ce qui change » (`tests/tableau_parametres_entier64.R`, l. 278) ;
- le libellé du contrôle (l. 225) et le commentaire (l. 146) ;
- le commentaire de `R/engine.R`, l. 13398-13399 (« bit64 charge ou non »).

Le md5 du moteur changera. Le tableau de #771 est donc à refaire ; celui de #764 ne l'est pas si `1-764.patch` reste intact.

---

## 2. Les motifs

### Motif dicté de #764 : validé mot pour mot, relu en place
- Il est cohérent avec les motifs voisins (« Classeur refuse : … »). Les cellules citées sont les bonnes, cinq au plus.
- « Il lirait ces cellules comme vides » est exact au conditionnel, même pour la forme `<v></v>` déjà refusée avant.
- « Si le refus persiste » : je n'ai trouvé aucun cas de persistance avec LibreOffice. La phrase est sans danger et utile.

### Motifs de #771 : bons sur le fond, une réserve
**R2. La condition « bit64 charge » est trop elliptique, alors que tout en dépend.**
- Sans `bit64`, `as.double(delta_equiv)` rend 4,4e-323, un nombre ordinaire que l'outil **accepte**. Résultat mesuré sur le jeu intérieur : p = 0,6395 et INFO, au lieu de 0,1363 et ALERTE.
- Un utilisateur qui suit le motif sans charger le paquet retombe donc sur l'erreur, sans message.
- Ce qui doit être vrai : le motif dit de charger `bit64` **avant** la conversion, comme le fait déjà le motif voisin `.engine_motif_entier64()`.
- Pour T, le risque n'existe pas : la valeur convertie sans `bit64` est refusée.

---

## 3. Réponses aux quatre questions

**a. `theta_equiv` : étendre, dans #771.**
- θ doit être strictement entre 0 et 1. Aucun entier n'est donc recevable, et **le refus ne coûte aucun appel légitime**.
- `bit64` chargé, l'outil refuse déjà. Non chargé, il accepte 1 et 5 : p = 0,5255 sur `donnees_ln.csv` ; p = 0,6395 et INFO sur le jeu intérieur.
- Une p et un verdict sont touchés : le plancher de `CLAUDE.md` interdit à la session de l'écarter seule. C'est une extension de périmètre, donc un accord exprès, à demander dans la question de visa.
- **Forme conseillée** : ajouter `inherits(theta_equiv, "integer64") ||` à la condition existante, en gardant le motif actuel (« un nombre fini, 0 < theta < 1 »). Le motif de #771 conviendrait mal : `as.double()` mènerait à un second refus.
- Même garde sur `theta` dans `test_tost_intercept()`. Prototype essayé : θ en `integer64` est refusé dans les deux états, et les valeurs ordinaires essayées sont inchangées.
- Ajouter au tableau au moins une ligne par jeu, `bit64` non chargé, et une assertion.

**b. Motif de `test_tost_intercept()` : correct.** Il ne se lit qu'en appel direct d'`usp_tests()`, `run_engine()` refusant avant. Si (a) est retenu, il doit dire la même chose de `theta_equiv`.

**c. `<v>` ne contenant que des blancs, sans type : correct, à laisser.**
- Le classeur est refusé avant comme après, donc aucun σ_USP n'est rendu. Selon la règle, ce `<v>` n'est pas vide.
- LibreOffice relit ce blanc comme 0 et l'enregistre. Le classeur est alors refusé comme montant non strictement positif.
- Avec `t="str"`, un blanc est un résultat texte enregistré. La ligne est lue vide (7 années), comme pour une formule de résultat `""`. C'est la règle voulue.

**d. XlsxWriter : le remède reste juste pour ce motif.** Un classeur XlsxWriter ordinaire ne déclenche jamais ce motif, puisque 0 est une valeur.

| Zéro non calculé, avant ou après LibreOffice | Effet mesuré |
|---|---|
| dans un montant lu | refusé par une autre règle |
| dans les notes ou les projections | lu juste |
| dans la seule colonne `t` de la dernière année | rangée en tête, avec une information à l'import ; à T = 6, σ_USP vaut 0,1060 au lieu de 0,1178 |

**Une exception, rare et forgée** : un classeur qui mêle une cellule d'aide à 0 et un montant sans valeur qui en dépend. Le motif s'affiche. LibreOffice calcule alors 100 au lieu de 117,37, et l'outil rend **0,0993 au lieu de 0,1115, sans message**.
- « Vérifier les valeurs calculées » couvre ce cas, d'où mon avis de garder le texte.
- Avec le recalcul forcé à l'ouverture dans LibreOffice, les trois classeurs essayés redeviennent justes.
- **Le document doit donc dire** : XlsxWriter enregistre 0 ; LibreOffice, par défaut, garde cette valeur ; il faut forcer le recalcul complet avant d'enregistrer.
- Le classeur demande le recalcul à l'ouverture (`fullCalcOnLoad="1"`, vu dans le fichier). Je n'ai pas pu vérifier ce que fait Excel.

---

## 4. Phrases pour la question de visa

**#764**
> Un classeur écrit par un script peut contenir des formules jamais calculées. L'outil les lisait comme vides, et une année entière pouvait disparaître sans message : σ_USP 0,1018 au lieu de 0,1115. Il refuse maintenant ce classeur, cite les cellules et dit quoi faire. Coût : un classeur jamais calculé dont seules les notes, les lignes de réserve ou les projections sont en formules est refusé aussi, alors que son résultat était juste.

**#771** (après correction de R1)
> En appel direct depuis R, un nombre d'années au format `integer64` était ignoré sans message : 8 années lues au lieu de 6, σ_USP 0,1115 au lieu de 0,1178. La marge du test d'équivalence dans ce format faussait sa p-value, et parfois son verdict. Les deux sont maintenant refusés ; l'application n'est pas concernée. Coût : un T égal au nombre d'années, ou une marge dans ce format, laissait σ_USP juste et est refusé aussi.

**À ajouter pour `theta_equiv`**
> Étendre ce refus à la marge en proportion `theta_equiv` ? Aucune valeur de ce format n'y est valable, mais l'outil en accepte sans `bit64` et rend une p-value fausse. **(Étendre : recommandé** / écarter)

---

# Retour

- **Statut** : `partiel`. Le fond est tranché. Il manque la levée de R1 et R2, et la décision sur `theta_equiv`.
- **Résultat** : #764 validé, motif compris. #771 validé avec les réserves R1 et R2.
- **Preuves vérifiées**
  - Les deux tableaux refaits ; `test_series_ts.R` : 94 assertions sur 94.
  - Mesures de T, `delta_equiv`, `theta_equiv` et de onze autres arguments en `integer64`, avant et après : les onze autres sont déjà refusés.
  - Scripts dans `/tmp/claude-0/s/692414190370/scratchpad/actB/` : `s771.R`, `forge.py`, `s764.R`, `s2.R`, `s3.R`, `s4.R`.
- **Hypothèses** : `integer64` est simulé par `tests/outils_classes_simulees.R`, qui déclare son accord avec le vrai paquet. Je ne l'ai pas revérifié.
- **Non vérifiés** : Excel ; la documentation de XlsxWriter (`xlsxwriter.readthedocs.io` inaccessible d'ici) ; les batteries autres que `test_series_ts.R`.
- **Informations manquantes** : aucune autre.
- **Décisions non résolues (mainteneur)** : visas de #764 et #771 ; extension à `theta_equiv`.
- **Critères déclenchés** : changement de résultat (σ_USP rendu → refus ; p et verdict du TOST). Aucun test statistique n'est modifié, donc aucune question nouvelle de validité à T = 8.
- **Surface documentaire** (`docwriter`)
  - La règle, et la différence entre résultat vide et absence de résultat.
  - La phrase « Hors de ces cas, aucune forme refusée n'a été trouvée dans les classeurs mesurés, écrits par openpyxl, pandas, XlsxWriter… » (`doc_tests_usp.tex`, vers l. 5908) devient fausse.
  - La limite de XlsxWriter, avec le recalcul forcé.
  - Les domaines de T, `delta_equiv` et, le cas échéant, `theta_equiv`.
  - ADR 0020 (amendement Q5) et `CONTEXT.md`, comme le demande l'issue.
- **Constats hors périmètre**
  - Une marge ordinaire infime (4,4e-323) est acceptée sans message et donne une p du TOST calculée pour Δ presque nul. Critère E3, mineur ; c'est ce qui rend R2 utile.
  - Année de la dernière ligne enregistrée à 0 par XlsxWriter : rangée en tête, σ_USP faux si T est réduit. Critère E1, mineur ; l'information à l'import existe déjà. À couvrir par la limite du document.
- **Prochaine action recommandée** : poser la question `theta_equiv`, puis faire reprendre `2-771.patch` par `coder-approfondi` (R1, R2 et l'extension si elle est retenue). Refaire ensuite le tableau de #771, le faire relire sur son diff, puis demander les deux visas.
