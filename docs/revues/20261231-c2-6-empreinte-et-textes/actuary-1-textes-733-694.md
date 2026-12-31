# Textes définitifs du moteur, #733 et #694 (code lu : `47a7134a:R/engine.R`, md5 `9749b198…`)

Aucun fichier du dépôt n'est écrit. J'ai posé les textes sur une copie hors dépôt et recalculé les sept cas de référence : **60 champs texte changent, 0 champ non textuel**. Les numéros de ligne sont ceux de `47a7134a` ; #731 les a décalés depuis.

**Ces textes sont dictés par `actuary`.** Je ne les valide donc pas : une autre consultation doit les relire en place (règle 9).

## 1. Ligne « Cellule aberrante » (`detail`, l. 18513-18518)

**Actuel**
```r
detail = sprintf(paste(
  "Un ECHEC ou une ALERTE signale une cellule aberrante du triangle (plus petit",
  "residu studentise externe) parmi les N_t = %d cellules des colonnes n_j >= %d, %d",
  "cellule(s) des colonnes n_j = 3 non couverte(s). A lire avec \"Cellules",
  "aberrantes multiples (ESD generalise)\"."),
  ca$N_t, MW_NJ_MIN_CELLULE, n_nj3))
```
**Nouveau**
```r
detail = paste0(
  sprintf(paste("Un ECHEC ou une ALERTE signale une cellule aberrante du triangle parmi les",
                "N_t = %d cellules des colonnes n_j >= %d"), ca$N_t, MW_NJ_MIN_CELLULE),
  if (n_nj3 > 0L)
    sprintf(" (les %d cellules de la colonne n_j = 3 ne sont pas couvertes)", n_nj3) else "",
  if (is.finite(ca$stat)) sprintf(paste0(
    ", la plus petite p-value de Student des residus studentises externes etant celle de ",
    "la cellule (i = %d, j = %d), facteur C(i,j+1)/C(i,j)"),
    as.integer(ca$i), as.integer(ca$j)) else "",
  ". A lire avec \"Cellules aberrantes multiples (ESD generalise)\"."))
```
**Rendu sur `reserve2` et `reserve2_trapeze`** (texte identique, deux phrases, 372 caractères) :

> Un ECHEC ou une ALERTE signale une cellule aberrante du triangle parmi les N_t = 22 cellules des colonnes n_j >= 4 (les 3 cellules de la colonne n_j = 3 ne sont pas couvertes), la plus petite p-value de Student des residus studentises externes etant celle de la cellule (i = 0, j = 2), facteur C(i,j+1)/C(i,j). A lire avec "Cellules aberrantes multiples (ESD generalise)".

**Conditions d'affichage**

| Morceau | Condition |
|---|---|
| Parenthèse sur n_j = 3 | `n_nj3 > 0` |
| Proposition sur la cellule | `is.finite(ca$stat)` |

**Motif.** Le texte décrit la statistique à l'endroit et désigne la cellule à contrôler.

**Trois écarts au § 6.1 d'`actuary-6`**
- **Aucune cellule non couverte.** Le § 6.1 imprimait « 0 cellule(s) des colonnes n_j = 3 non couverte(s) ».
  - C'est inutile sur un 8 × 5, qui n'a pas de colonne n_j = 3.
  - C'est **faux** quand cette colonne existe mais est dégénérée : `n_nj3` vaut 0 alors que ses trois cellules ne sont pas testées. La parenthèse est donc omise à 0.
- **Singulier et « les 3 ».** n_j = I − j : au plus une colonne a trois facteurs, donc `n_nj3` vaut 0 ou 3.
- **« facteur C(i,j+1)/C(i,j) » ajouté.** Le résidu porte sur le passage de j à j + 1. La valeur fautive peut être C(0,2) ou C(0,3) ; nommer la seule cellule (0, 2) ferait oublier l'autre.

**Indexation : elle concorde, à partir de 0.** `ca$i` et `ca$j` sont des entiers de base 0. Même base et même forme « (i = …, j = …) » dans :
- les motifs de lecture du triangle (l. 9679, 14297) ;
- le motif de la cellule non bornée, écrit « (2,0) » ;
- la note d'influence ;
- le document (« années i = 1 et i = 3 de la colonne j = 0 »).

**Cas exécutés**

| Cas | Résultat |
|---|---|
| `reserve2`, 8 × 6 | cellule (0, 2), 372 caractères |
| 8 × 5 ; colonne n_j = 3 dégénérée | parenthèse omise, 311 caractères |
| 6 × 6 ; 5 × 5 | (3, 1) ; (0, 0) ; 371 caractères |
| Influence non bornée | proposition omise, motif d'`add()` en tête, 238 caractères |
| 5 × 5, colonne j = 0 dégénérée | « N_t = 0 », non applicable, proposition omise |

- (0, 2) est la cellule de plus petite p, non celle du plus grand |t| : (0, 3) a t = −2,724 mais p = 0,1125, contre 0,1033. Le texte est juste.
- `rstudent()` sur la régression pondérée redonne −2,3178.

**Commentaire de code à reprendre** : « la cellule du minimum n'est plus restituee » (#514, W14) devient faux.

## 2. Famille H4 (l. 6758)

- **Actuel** : `paste("E. H4 - independance et validite du MV", cite_hyp("iv"))`
- **Nouveau** : `paste("E. H4 - independance (lecture de l'outil) et validite du MV", cite_hyp("iv"))`
- **Condition** : toujours, en primes et en réserve n° 1.
- **Motif** : le point iv ne parle que de l'estimation du maximum de vraisemblance ; l'indépendance est une lecture de l'outil.
- **Vérifié** : `citation_de()` rend toujours « annexe XVII, C(2)(e)(iv) » malgré la nouvelle parenthèse. Le préfixe « E. » est inchangé, donc `GROUPES` n'est pas à modifier.

## 3. Amplitude des volumes (l. 2061)

- **Actuel** : `"max(x)/min(x) = %.2f ; une amplitude elevee signale une rupture de perimetre"`
- **Nouveau** : `"max(x)/min(x) = %.2f ; une amplitude elevee peut signaler une rupture de perimetre"`, même argument `amp`.
- **Condition** : inchangée.
- **Motif** : une forte croissance donne le même rapport, et la phrase s'affiche aussi sur un `OK`. Le § 9.2 est repris tel quel ; il s'accorde avec l'avertissement « rupture de perimetre possible » (l. 13262).

## 4. Champ `loi` de Durbin-Watson et de Grubbs sur ratios bruts

`loi_ind` (l. 8329) **reste inchangée** ; ajouter à la suite :
```r
loi_ind_r <- if (isTRUE(pi_constant))
  "loi classique INDICATIVE (pi_t constant : r_t i.i.d., mais lognormaux et non normaux) -> Monte-Carlo"
  else loi_ind
```
Puis `loi = loi_ind_r` sur les deux seules lignes `DWr` (l. 8442) et `Grubbsr` (l. 8520).

| Régime | Texte |
|---|---|
| π̂ constant (bande de tolérance et volumes constants compris) | « loi classique INDICATIVE (pi_t constant : r_t i.i.d., mais lognormaux et non normaux) -> Monte-Carlo » |
| π̂ variable | « loi classique INDICATIVE (ratios heteroscedastiques) -> Monte-Carlo », inchangé au caractère près |

**Motif.** À π̂ constant, les ratios sont i.i.d. sous le modèle. La loi classique reste indicative pour une autre raison : elle suppose des observations normales, et r_t est lognormal. Retirer la parenthèse sans donner ce motif laisserait croire la loi valable.

**Références où π̂ est constant** (mesure par `usp_regime()`)

| Référence | δ̂ | π̂ constant |
|---|---|---|
| `premium`, `premium_ii6`, `premium_net`, `reserve1` | 1 | oui, exactement |
| `premium_interieur` | 0,66399 | non : son champ `loi` ne change pas |

## 5. D'Agostino et seuil de la constante

**5a. D'Agostino (3 m-1, l. 7916)**

- **Actuel** : `detail = sprintf("T = %d < 8 : transformation normalisante non definie", T)`
- **Nouveau** :
```r
detail = if (T < 8) sprintf("T = %d < 8 : transformation normalisante non definie", T)
         else paste("coefficient d'asymetrie non defini (moment centre d'ordre 2 des residus",
                    "nul : residus constants) : test non applicable")
```
- **Condition** : branche `else` existante (statistique non finie), partagée selon T.
- **Motif** : à T ≥ 8, la cause est un rapport 0/0 et non T. La formule suit celle d'Anscombe-Glynn, juste au-dessous.
- **Vérifié** : le texte à T < 8 est exact. À T = 7, W² = 1, donc 1/√ln W est infini ; à T = 4 à 6, il n'est pas défini.
- **Références** : aucun effet. Cas atteint par appel direct seulement.

**5b. Seuil imprimé « 0 % » (3 m-2, l. 7049)**

- **Actuel** : `" (constante detectee seulement si |a| >= %.0f %% de la moyenne de y, seuil de"`, argument `c_pct`
- **Nouveau** : même chaîne avec `%s` au lieu de `%.0f`, argument `sprintf(if (c_pct >= 10) "%.0f" else "%.2g", c_pct)`
- **Condition** : inchangée.
- **Motif** : un seuil de 0 % dit que toute constante serait détectée.
- **Format retenu** : à l'unité à partir de 10, deux chiffres significatifs au-dessous. La longueur reste bornée.

| Valeur | Ancien | Nouveau |
|---|---|---|
| 123,2 ; 12,4 | 123 ; 12 | inchangé |
| 3,44 | 3 | 3.4 |
| 0,35 | 0 | 0.35 |
| 3,4·10⁻⁵ | 0 | 3.4e-05 |

- **Références** : aucun effet (123 % sur quatre cas, 12 % sur `premium_interieur`). Les assertions à α = 0,05 (155 et 15 %) tiennent aussi. Un jeu à volumes de 10 à 1 280 affiche maintenant 0.02 %.
- **Commentaire de code** « arrondi a l'unite » (l. 7033-7036) à reprendre.

## 6. Même défaut dans les champs voisins (signalé, hors périmètre)

| # | Emplacement | Constat | Critère ADR 0018 |
|---|---|---|---|
| a | `loi` de « Test des suites sur ratios bruts », l. 8464 | À π̂ constant et signes différents entre u et z, elle dit encore « ratios heteroscedastiques ». **Exécuté** par `run_engine()` (volumes tous égaux à 100, deux ratios centraux à 0,75 ± 10⁻¹³). C'est exactement le défaut de m-14, sur une troisième ligne | E5, portée faible |
| b | `loi` de Grubbs sur z, l. 8271 | « exacte […] pour G >= sqrt((T-1)/2) (p <= 0.240 a T = 8), majorant au-dela » : « au-delà » se lit G plus grand, alors que la borne n'est un majorant que pour G **plus petit** | E5, ambigu plutôt que faux |
| c | Leviers, l. 8540 ; même forme pour Cook, l. 6723 | « 0 annee(s) au-dessus : volumes extremes qui pesent fortement sur l'ajustement » : la glose contredit le compte nul. Présent dans `premium` | aucun (rédaction) |
| d | Amplitude, l. 2061 | `%.2f` : un rapport de 9,996 affiche « 10.00 » avec `OK`, le seuil étant 10. Le ratio y/x a déjà un format qui l'évite (`fmt_ratio`) | aucun (affichage) |

Texte prêt pour (a), si le mainteneur l'ajoute : « loi combinatoire de R, sans p exacte (pi_t constant, mais un signe au moins differe entre u et z) -> Monte-Carlo ». Aucune référence n'est touchée. C'est pourquoi `loi_ind` ne doit pas être rendue conditionnelle elle-même : cette ligne recevrait un motif de normalité qui n'est pas le sien.

## Effet mesuré sur les références

| Référence | Champs changés |
|---|---|
| `premium`, `premium_ii6`, `premium_net`, `reserve1` | 12 chacune : `controles[[7]]$detail` ; `famille` de `tests` 28 à 33, 39, 40, 52 ; `loi` de `tests` 39 et 43 |
| `premium_interieur` | 10 : les mêmes sans les deux `loi` |
| `reserve2`, `reserve2_trapeze` | 1 chacune : `tests[[16]]$detail` |

La liste de substitutions de #702 tient donc en quatre textes : famille (deux citations, B(2)(g) et C(2)(e)), amplitude, `loi`, cellule aberrante. Limiter la substitution de `loi` aux lignes 39 et 43 des quatre cas à π̂ constant : l'ancien texte reste légitime dans `premium_interieur`.

**Tests à modifier** (dix fichiers unitaires lancés sur la copie)
- `test_calibration.R:971` : deux assertions en échec.
- `test_merz_wuthrich_suite.R:1822-1826` : une assertion en échec, avec son commentaire « cellule du minimum retiree ».
- Les huit autres passent, dont `test_detail_deux_phrases.R` (70 sur 70).
- **À ajouter** : `reserve2` nomme (0, 2) ; 8 × 5 et colonne n_j = 3 dégénérée sans parenthèse ; influence non bornée sans cellule ; `loi` aux deux régimes ; D'Agostino à T = 8 et résidus constants ; seuil inférieur à 1 %.

**Surface documentaire pour C3**
- `.tex` l. 11533 et 23072 : « arrondi à l'unité ».
- Fiche `mw:m4gr`, l. 19901 : la phrase « Le moteur nomme la cellule du minimum » redevient vraie. Remplacement : celui d'`actuary-6`, § 6.1, en ajoutant que le facteur met en cause C(i,j) ou C(i,j+1).

## Retour

- **Statut** : `complet`.
- **Résultat** : cinq textes dictés, et quatre constats voisins.
- **Preuves**
  - *Vérifié* : sept cas recalculés sur la copie, dix fichiers unitaires, neuf configurations de triangle, cinq régimes de π̂, format numérique sur treize valeurs.
  - *Hypothèse* : à T ≥ 8, « residus constants » est la seule cause d'une statistique de D'Agostino non finie quand les résidus sont finis (raisonnement sur la formule).
  - *Non vérifié* : batterie complète, `concordance_doc_moteur.R --strict` et rendu dans l'application non lancés ; textes non essayés sur le moteur modifié par #731, dont le diff en cours ne touche aucune de ces chaînes.
- **Informations manquantes** : aucune.
- **Décisions non résolues** (mainteneur) : constats (a) à (d). J'ajouterais (a), même défaut que m-14 et sans effet sur les références.
- **Critères déclenchés** : aucun changement de résultat. Le § 6.1 d'`actuary-6` est modifié sur trois points, motivés ci-dessus.
- **Constats hors périmètre** : tableau du § 6.
- **Prochaine action** : `coder-approfondi` pose les textes après #731 et patche les références sans nombre. Une consultation neuve d'`actuary-approfondi` relit ensuite les textes en place ; `regulatory` relit le libellé H4, passage réglementaire.

Scripts, hors dépôt : `/tmp/claude-0/s/524208687384/scratchpad/patch.py`, `/tmp/claude-0/s/524208687384/scratchpad/cmp.R`, `/tmp/claude-0/s/524208687384/scratchpad/geo.R`, `/tmp/claude-0/s/524208687384/scratchpad/ln.R`, `/tmp/claude-0/s/524208687384/scratchpad/ex.R`.
