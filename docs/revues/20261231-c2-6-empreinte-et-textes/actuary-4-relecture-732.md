# Relecture des motifs de #732 et du tableau à viser

**Verdict : reprise nécessaire avant le visa, sur deux points.**
1. Le remède du motif « periodes differentes » est faux. Suivi à la lettre, il redonne le σ_USP faux que le refus devait empêcher.
2. L'introduction du tableau contient deux affirmations inexactes, et sa section 2 n'explique pas les p conjointes.

Les motifs « frequence » et « Ordre declare contraire… » sont validés. `%.10g` est à retenir pour les bornes.

J'ai essayé le moteur de `wt-732` (md5 `78cddfa6d858a74716d25b54cc4a2a83`) contre celui de `7728b8b8`. Aucun fichier du dépôt n'est modifié.

## 1. Motif « periodes differentes » : diagnostic vrai, remède à remplacer

**Mesure**, sur `donnees_ln_interieur.csv`, x_t daté de 2010 à 2017 et y_t de 2011 à 2018 :

| Action de l'utilisateur | Résultat |
|---|---|
| Aucune | refus |
| « fournir deux vecteurs ranges dans le meme ordre d'exercices » | **σ_USP = 0,0871, sans signal** |
| « Donner la meme periode aux deux series », comprise comme un changement de dates | **σ_USP = 0,0871, sans signal** |
| Garder les 7 exercices communs | σ_USP = 0,3061 |

- **Vecteurs** : les deux séries sont déjà dans le même ordre, du plus ancien au plus récent. Retirer la classe `ts` satisfait donc le motif sans corriger le décalage.
- **Même période** : ce remède est juste quand seules les dates diffèrent. C'est le cas en réserve n° 1, si l'ouverture est datée de fin 2009. Il est faux quand les exercices diffèrent vraiment. Le motif doit séparer les deux cas.

**Texte de remplacement** :
```r
motifs <- c(motifs, sprintf(paste("Series ts de periodes differentes (%s) : x_t et y_t de meme rang",
                                  "doivent porter sur le meme exercice. Si les exercices different, ne",
                                  "garder que les exercices communs aux deux series. Si seules les dates",
                                  "different (en reserve no 1, montant d'ouverture x_t date de la fin de",
                                  "l'exercice precedent), dater les deux series des memes exercices."), bornes))
```
- Il vaut en primes comme en réserve n° 1, et pour une `ts` sans date (« 1 a 8 »).
- S'il reste moins de cinq exercices communs, le motif de longueur existant prend le relais.
- À aligner : `P_XY` dans `tests/unitaires/test_series_ts.R` (l. 133). Dans `tests/tableau_series_ts.R`, `PERIODES` (l. 136) ne cite que le début, inchangé.

## 2. Motif « frequence » : validé
- Vrai pour toute fréquence différente de 1 (essayé avec 12, 4, 0,667, 0,5 et 1,00002).
- « Fournir une valeur par exercice » ne dit pas comment l'obtenir. C'est préférable : une somme convient aux primes, pas à x_t en réserve n° 1, qui est un montant d'ouverture.
- `%g` suffit pour la fréquence : au-delà de la tolérance, elle ne s'imprime jamais « 1 ».
- La citation « B/C(2)(b) » relève de `regulatory`.

## 3. Motif « Ordre declare contraire… » : validé
- Une série `ts` est toujours chronologique : l'affirmation est vraie par construction.
- Les deux remèdes sont conditionnels et justes, y compris si une seule série est une `ts`.
- Le refus est utile dans ce cas aussi : `ts` pour x_t, vecteur inversé pour y_t et T = 8 donnaient 0,1506 au lieu de 0,1115.
- Rien n'y dépend de la méthode : le motif convient à la réserve n° 1.

## 4. Bornes : passer à `%.10g`
Avec `%g`, le motif peut annoncer deux périodes différentes et imprimer deux fois la même :

| Débuts des séries | `%g` | `%.10g` |
|---|---|---|
| 20100101 et 20100102 | 2.01001e+07 deux fois | 20100101 ; 20100102 |
| 2010 et 2010,00002 | 2010 deux fois | 2010 ; 2010.00002 |
| 2010,3333 et 2010,3334 | 2010.33 deux fois | 2010.3333 ; 2010.3334 |

- Les années entières s'impriment comme avant.
- Avec une année à quatre chiffres, tout écart supérieur à `TOL_PERIODE_TS` devient visible.

**Code** :
```r
sprintf("%s : %.10g a %.10g", nm, dates[[nm]][1L], dates[[nm]][2L])
```
**Commentaire** :
```r
# noms d'un vecteur ne sont pas controles. Un objet non numerique releve du
# motif "numeriques". Bornes citees en %.10g : a six chiffres (%g), deux
# periodes differentes pouvaient s'ecrire de la meme facon.
```

## 5. Introduction du tableau : à corriger

**Ce qui est vrai.** « σ_USP était celui des valeurs dans le bon ordre » : les deux calculs donnent 0,11145241142230934, au bit près. Cela vaut parce que les deux séries sont inversées ensemble.

**Ce qui est faux ou manque**
- **« Seuls les tests sensibles à l'ordre étaient touchés » est faux.** Les p Monte-Carlo de 25 lignes changent, dont celles de tests insensibles à l'ordre : leur statistique est la même, mais les tirages tombent sur d'autres exercices. Le tableau le montre lui-même : la constante y a p = 0,78, contre 0,9 dans l'ordre chronologique. Aucun verdict ne change sur ce jeu.
- **« En perdant une ligne de H1 » est inexact** : deux lignes étaient perdues, la constante et le TOST.
- **Le changement de verdict du cas « après calcul » (INFO → OK) n'est pas annoncé.** Le mainteneur vise aussi les verdicts : il doit y figurer.
- **La valeur 0,1114524114 du cas « décalées d'un an » peut tromper** : elle égale la valeur juste parce que le jeu ne change que les dates.

**Texte de remplacement** (les deux paragraphes ; nombres de cas par `sprintf()`, comme aujourd'hui) :

> Une série `ts`, une matrice à une colonne ou un tableau à une dimension, fournis sans T, étaient refusés par un défaut de calcul ; une série `ts` déjà calculée en vecteurs dans la même session rendait un résultat où deux lignes de H1 manquaient. Le moteur lit d'abord la forme et la période des séries, puis retire la classe et les attributs : une série `ts` annuelle, une matrice à une colonne ou un vecteur nommé rend l'objet des valeurs simples, en session neuve ou non.
>
> **Dans 6 cas, un σ_USP rendu devient un refus** : matrice à plusieurs colonnes avec T ou en ordre inverse, séries `ts` de périodes différentes avec T, série `ts` non annuelle avec T, série `ts` avec `plus_recent_en_dernier = FALSE`, avec ou sans T. L'entrée y contredit l'usage qui en était fait. Pour les périodes différentes, la valeur d'avant égale celle du jeu de base parce que seules les dates déclarées changent ici ; elle apparie par rang des exercices différents, sans signal. Pour les deux séries `ts` en ordre inverse sans T, σ_USP était juste, car il ne dépend pas de l'ordre des exercices ; des p-values Monte-Carlo différaient, soit par la statistique (tests de tendance), soit par les seuls tirages, sans changement de verdict sur ce jeu.
>
> **Dans 6 cas, un refus devient un σ_USP.** Aucun autre σ_USP du tableau ne change. **Dans 1 cas, un verdict change à σ_USP égal** : « Nullite de la constante » passe de non applicable (INFO) à OK pour une série `ts` calculée après les mêmes valeurs (section 2).

Libellé de nature (`LIBELLES`, l. 396) : « lignes de H1 retrouvées » au lieu de « ligne de H1 retrouvée ».

## 6. p de famille et p globale du cas « après calcul » : justes, mais non expliquées
J'ai retrouvé les valeurs de la section 2. La p de famille passe des membres [RESET, SpearVol, MK] à [Intercept, RESET, SpearVol, MK].

**Texte à ajouter sous le tableau de la section 2** :

> Avant, x était déclaré à tort écarté pour colinéarité : la constante et le TOST étaient non applicables. Après, la constante est de nouveau testée ; le TOST est un diagnostic, l'équivalence n'étant pas démontrable avec ces données. La constante redevient membre des deux p conjointes : la p de famille de H1 porte sur 4 tests au lieu de 3 (0,89 → 0,92), la p globale sur 17 au lieu de 16 (0,14, inchangée). Pour ces deux lignes, la colonne « Estimation » donne le nombre de tests.

## Retour

- **Statut** : `complet`.
- **Résultat**

| Point | Verdict |
|---|---|
| Motif « periodes differentes » | **à corriger** (texte au § 1) |
| Motif « frequence » | validé |
| Motif « Ordre declare contraire… » | validé |
| Format des bornes | **`%.10g`** |
| Introduction du tableau | **à corriger** (texte au § 5) |
| Section 2, p conjointes | valeurs justes, explication à ajouter (§ 6) |

- **Textes dictés par cette consultation** : motif « periodes differentes », commentaire des bornes, introduction, libellé de nature, note de la section 2. Je ne les valide pas : une autre consultation doit les relire en place.
- **Preuves**
  - *Vérifié* : toutes les mesures ci-dessus, exécutées sur les deux moteurs (B = 99, segment II-1).
  - *Hypothèse* : aucun autre résultat du tableau ne dépend de ces textes.
  - *Non vérifié* : mes textes n'ont pas été posés dans le code ; tests de #732 et batterie non relancés ; annexe XVII non relue.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune nouvelle. La correction applique la décision E-31/12 (« refus motivé qui indique le remède »).
- **Critères déclenchés** (`routage.md`, § 4) : changement de résultat, déjà porté au visa de #732 ; désaccord avec la consultation d'`actuary` qui a dicté le remède, tranché ici par la mesure.
- **Constats hors périmètre**
  - Le tableau d'essai porte sur le moteur `246dc6f0…`, alors que `wt-732` est à `78cddfa6…`. Il est donc à refaire, ce que le compte rendu prévoit. Critère : aucun.
  - Avant #732, une `ts` de fréquence 12 **sans T** rendait aussi un σ_USP en session « après calcul » (0,1114524114). Elle est désormais refusée, mais ce cas manque au tableau. Critère E1, couvert par la correction ; aucune action nécessaire.
- **Prochaine action** : `coder-approfondi` pose les textes et aligne `P_XY` ; une consultation neuve d'`actuary-approfondi` relit ; `regulatory` relit la citation du motif « frequence » ; le tableau est refait sur le moteur final, puis présenté au visa.

Script, hors dépôt : `/tmp/claude-0/s/524208687384/scratchpad/actuary-relecture/c.R`.
