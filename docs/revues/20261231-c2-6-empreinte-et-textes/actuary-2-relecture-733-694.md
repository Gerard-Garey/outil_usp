# Relecture indépendante des textes posés pour #733 et #694

**Verdict d'ensemble : validé. Aucun texte n'est faux ni trompeur, aucune reprise demandée.** Quatre remarques d'une ligne sont données pour mémoire.

Moteur relu : `/home/user/outil_usp/R/engine.R`, md5 `e2b23f076535dc173c535e2a3da7fdec`, identique avant et après mes essais. Aucun fichier du dépôt n'a été modifié.

## Verdict par texte

### 1. Cellule aberrante (#733) : validé
- **La cellule nommée est la bonne.** J'ai recalculé les p-values à part, par `lm(y ~ 0 + x, weights = 1/x)`, `rstudent()` et une loi de Student à n_j − 2 degrés de liberté. La cellule, M et N_t concordent sur les trois triangles du dépôt et sur 2 000 triangles simulés (8 lignes, 4 à 8 colonnes) : 2 000 accords sur 2 000.
- **« Plus petite p-value » est la bonne formule.** Dans 23 % des triangles simulés, cette cellule n'est pas celle du plus grand |t|. C'est aussi le cas de `reserve2`. L'ancien libellé « plus petit residu studentise externe » était faux.
- **La phrase reste juste quand le verdict est `OK`.** « Un ECHEC ou une ALERTE signale… » est conditionnel, et la proposition « la plus petite p-value… etant celle de… » décrit un fait vrai pour tout verdict. Exemple : sur le triangle volatil, la plus petite p-value est 0,0059 en (0, 0), avec p Monte-Carlo 0,155 et verdict `OK`.
- **Les natures de p-value ne sont pas confondues.** Le texte dit « p-value de Student » pour la cellule. Le champ `loi` donne le modèle auxiliaire gaussien, la borne de Bonferroni et le Monte-Carlo.
- **Les indices concordent avec l'interface**, qui annonce « i = 0..I » (`app.R`, l. 1247 et 2476). Les CSV d'exemple numérotent leurs lignes à partir de 1, mais la convention de base 0 vaut déjà pour tous les messages du moteur.
- *Pour mémoire* : si une colonne n_j ≥ 4 est dégénérée, « les N_t cellules des colonnes n_j >= 4 » ne dit pas que cette colonne est écartée. C'était déjà le cas avant ; N_t reste exact.

### 2. Famille H4 (#694) : validé, sous réserve de la relecture de la citation par `regulatory`
- **« Lecture de l'outil » est la bonne qualification, au bon endroit.** Le document (section `sec:h4`) cite le point iv : « l'estimation de la vraisemblance maximum est adéquate ». Il écrit que le texte « ne nomme ni l'indépendance ni aucune autre condition », et que l'indépendance est une lecture de l'outil.
- La parenthèse porte sur la seule indépendance. « Validité du MV » reste rattaché à la citation, dont c'est l'objet.
- L'ancien libellé prêtait l'indépendance à l'annexe XVII ; ce défaut est levé.
- Aucun autre fichier de `R/`, `app.R` ou `tests/` ne contient l'ancienne chaîne.

### 3. Amplitude des volumes (#694) : validé
- « Peut signaler » est vrai pour tout rapport et tout verdict.
- La phrase s'accorde avec l'avertissement du moteur (l. 13329) et avec le document (« rupture de périmètre possible »).

### 4. Champ `loi` de DWr et de Grubbsr (#694) : validé, sans nuance à ajouter
- **À π̂ exactement constant, l'affirmation est un résultat exact sous le modèle ajusté.** Elle vaut aussi en réserve n° 1, malgré les volumes prédéterminés : le document l'établit déjà (l. 8876-8879).
- **Dans la bande de tolérance, l'écart est négligeable.** À δ̂ = 1 − 10⁻⁶, l'écart-type de ln r_t varie en relatif de :
  - 1,3·10⁻⁷ sur les volumes du jeu de contrôle ;
  - 1,6·10⁻⁵ sur des volumes d'amplitude 128.
- La mention de bande existante sert aux lignes à p-value *exacte*. Ici, la loi est dite « INDICATIVE » et la ligne est un diagnostic (règle R15), sans p-value retenue : aucune exactitude n'est revendiquée.
- **Le motif « lognormaux et non normaux » est fondé.** Niveau réel, à T = 8, d'un test au seuil de 10 % calibré sur la loi normale (10⁵ tirages) :

| σ de ln r | Grubbs | Durbin-Watson bilatéral |
|---|---|---|
| 0,05 | 0,104 | 0,099 |
| 0,1 | 0,109 | 0,098 |
| 0,3 | 0,165 | 0,097 |
| 0,6 | 0,293 | 0,087 |
| 1 | 0,447 | 0,077 |

- L'écart est donc fort et libéral pour Grubbs, faible et conservateur pour Durbin-Watson. « Indicative » convient aux deux.
- À π̂ variable, l'ancien motif reste vrai mais incomplet, puisque les ratios n'y sont pas normaux non plus. La fiche du document le dit. Rien à reprendre.

### 5a. D'Agostino à T ≥ 8 (#733) : validé
- **« Residus constants » est la seule cause atteignable.** J'ai essayé des résidus normaux, de Cauchy, à un seul point aberrant, et à deux valeurs, pour T de 8 à 60, puis 100, 1 000, 10⁴ et 10⁵. Aucune statistique non finie n'est apparue avec des résidus non constants.
- **Autre cause, numérique et hors d'atteinte.** Des résidus d'échelle extrême (1e-150 ou moins, 1e+103 ou plus) donnent `NaN` sans être constants. `run_engine()` ne peut pas y arriver : le domaine numérique des données est borné et les résidus sont standardisés.
- L'hypothèse laissée ouverte par l'auteur des textes est donc confirmée, avec cette seule restriction.
- Le motif à T < 8 est inchangé et reste exact.

### 5b. Seuil de la constante (#694) : validé
- **La charnière de 10 % est propre.** L'impression est croissante sur 10⁵ valeurs, sans saut.

| Valeur | 9,5 | 9,949 | 9,95 | 9,96 | 9,9999 | 10 | 10,4999 |
|---|---|---|---|---|---|---|---|
| Imprimé | 9.5 | 9.9 | 9.9 | 10 | 10 | 10 | 10 |

- **L'erreur d'arrondi est du même ordre des deux côtés** : 4,8 % au plus sous 10, 4,7 % au plus au-dessus. « 0 % » n'apparaît plus.
- **« Approche » est nécessaire et présent.** La p-value retenue étant de Monte-Carlo, le seuil effectif diffère de celui de Student. Mesure par bootstrap paramétrique avec réajustement (3 000 réplications, α = 0,10, T = 8) :

| Jeu | Seuil imprimé (Student) | Seuil Monte-Carlo |
|---|---|---|
| J1 | 123 % | 122,5 % |
| J2 | 12 % | 11,6 % |
| volumes 10 à 1 280 (mes ratios) | 0,41 % | 0,34 % |
| volumes 20 à 260, δ̂ = 1 | 4,8 % | 3,6 % |
| volumes 20 à 260, δ̂ = 1 | 2,3 % | 1,7 % |
| volumes 20 à 260, δ̂ = 0,61 | 7,2 % | 6,4 % |

- *Pour mémoire* : le second chiffre significatif n'est pas une précision statistique, l'écart au seuil réel allant jusqu'à un quart. Il surestime le seuil dans les six cas, donc ne survend pas la détection. L'ancien format avait le même écart.

## Retour

- **Statut** : `complet`.
- **Résultat** : cinq textes validés, aucune reprise. Je n'ai fourni aucun texte.
- **Preuves**
  - *Vérifié* : les mesures ci-dessus. Les cinq fichiers unitaires touchés passent :
    - `test_statistiques.R`, 88 sur 88 ;
    - `test_constante_ponderee.R`, 37 sur 37 ;
    - `test_regimes_p_exactes.R`, 94 sur 94 ;
    - `test_calibration.R`, 120 sur 120 ;
    - `test_merz_wuthrich_suite.R`, 162 sur 162.
  - *Vérifié* : les commentaires de code voisins (seuil, `n_nj3`, `loi_ind_r`, D'Agostino, H4) disent ce que fait le code.
  - *Hypothèse* : pour D'Agostino, l'impossibilité d'atteindre les échelles extrêmes par `run_engine()` est un raisonnement, non une mesure.
  - *Non vérifié* : contenu des `.rds` patchés, batterie complète, `concordance_doc_moteur.R --strict`, rendu dans l'application. La citation du point iv est lue dans le `.tex`, non au JOUE (part de `regulatory`).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune de mon fait. Les constats (a) à (d) du § 6 de `actuary-1-textes-733-694.md` restent au tri. Au regard de la sélectivité, aucun n'est majeur à mon sens.
- **Critères déclenchés** (`routage.md`, § 4) : aucun. Pas de changement de résultat, pas de désaccord avec l'auteur des textes.
- **Constats hors périmètre** (mineurs, critère ADR 0018 : aucun)
  - Colonne n_j ≥ 4 dégénérée non signalée dans le `detail` de la ligne « Cellule aberrante ».
  - Écart entre le seuil de Student et le seuil Monte-Carlo de la constante, jusqu'à un quart à δ̂ = 1. Le document le qualifie déjà d'approché.
  - **Déjà prévu en C3** : `docs/latex/doc_tests_usp.tex`, l. 11533 et 23072 (« arrondi à l'unité »), et l. 19901 (« Le moteur nomme la cellule du minimum », redevenu vrai).
- **Prochaine action recommandée** : obtenir la relecture du libellé H4 par `regulatory`, puis commiter #733 et #694 séparément. La PR doit indiquer que les textes sont dictés par une consultation d'`actuary` et relus par celle-ci.

Scripts, hors dépôt :
- `/tmp/claude-0/s/524208687384/scratchpad/actuary-relecture/a.R`
- `/tmp/claude-0/s/524208687384/scratchpad/actuary-relecture/b.R`
