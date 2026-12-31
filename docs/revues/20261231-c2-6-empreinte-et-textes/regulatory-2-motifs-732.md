**Relecture des motifs de refus, #732.** Aucun motif n'est faux et aucun refus n'écarte des données que le règlement admet. Je demande une correction (point 2, piège en réserve n° 1) et j'en conseille une autre (point 1, citation incomplète). Les deux ne touchent que le texte des messages.

Texte lu : consolidation du 14.11.2024 ; celle du 30.1.2027 est identique sur les passages cités. Ni l'une ni l'autre n'a d'effet juridique propre, et les PDF du JOUE n'ont pas été rouverts. Motifs relus dans `git diff --cached` de `wt-732` et exécutés sur dix cas.

| # | Point | Verdict |
|---|---|---|
| 1 | Données annuelles, B/C(2)(b) | **Conforme sur le fond ; citation incomplète** : correction conseillée |
| 2 | Même rang, même exercice | **Conforme en B et en C** ; le remède proposé est ambigu en réserve n° 1 : correction demandée |
| 3 | Données admises qui seraient refusées | **Conforme** : aucune |

## 1. « Donnees annuelles exigees »

- **B(2)(b)** : « les données sont disponibles pour cinq années d'accident consécutives au moins ».
- **C(2)(b)** : « les données sont disponibles pour cinq exercices consécutifs au moins ».

Le point (2)(b) existe donc dans les deux sections, mais il fixe une **profondeur minimale**. « annees consecutives » en est un résumé, pas une citation : B dit « années d'accident », C dit « exercices ».

L'exigence d'une valeur par an se lit ailleurs, plus directement :
- **B(1), dernier alinéa** : pertes et primes « disponibles séparément pour chaque année d'accident » ;
- **B(3)(c) et (d), C(3)(c) et (d)** : un y_t et un x_t par année d'accident ou par exercice t.

Le texte n'écrit pas « données annuelles ». C'est une conséquence sûre en B. En C, elle suppose qu'un exercice dure douze mois, ce que le texte lu ne précise pas.

**Texte conseillé** :

> Serie ts de frequence %g (%s) : une valeur par annee d'accident (primes) ou par exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle.

## 2. « x_t et y_t de meme rang doivent porter sur le meme exercice »

- **Primes, vrai.** B(3)(c) et (d) : y_t et x_t portent sur la même « année d'accident donnée t ».
- **Réserve n° 1, vrai aussi.** C(3)(c) et (d) : les deux portent sur le même « exercice donné t ». C(1)(b) prend la provision « au début de l'exercice », et C(1)(a) la provision de fin d'exercice plus les paiements « durant l'exercice ». x_t est donc l'ouverture de l'exercice t, et y_t son dénouement un an plus tard.
- **Rien n'est prêté au texte.** Le message ne cite aucun article, et la règle énoncée est celle de B/C(3). « exercice » vaut pour « année d'accident » en primes : simplification sans effet.

**Le piège.** En réserve n° 1, la provision d'ouverture de 2010 est souvent datée de la clôture 2009. Exécuté : x_t daté de 2009 à 2016 et y_t de 2010 à 2017 est refusé, alors que l'appariement par rang est le bon.
- Dans ce cas, « Donner la meme periode aux deux series » est le bon remède : redater x_t.
- Si les séries sont réellement décalées, le même conseil pousse à redater des données fausses. On retombe alors sur le défaut que #732 corrige.

Le message doit donc distinguer les deux cas.

**Texte demandé** (le premier `%s` reçoit les bornes) :

> Series ts de periodes differentes (%s) : x_t et y_t de meme rang doivent porter sur le meme exercice (annexe XVII, B/C(3)(c) et (d)). Ne garder que les exercices communs aux deux series. En reserve no 1, x_t est la meilleure estimation au debut de l'exercice (C(1)(b)) : la dater de cet exercice, non de la cloture precedente.

L'option « fournir deux vecteurs » est retirée : elle contourne le contrôle sans régler le décalage. Si `coder` la garde, ajouter « une fois les exercices verifies ».

## 3. Des données admises sont-elles écartées ?

Non. Le règlement ne dit rien du format informatique, et chaque refus porte sur la **forme** ou la **datation** de l'objet. Les mêmes montants passent une fois remis en forme.

| Refus | Données admissibles touchées ? | Issue pour l'utilisateur |
|---|---|---|
| Matrice à plusieurs colonnes | Non : une seule valeur x_t et y_t par t | Donner une colonne |
| Fréquence autre que 1 (12 ou 0,5, exécutés) | Non : pas une valeur par exercice | Série annuelle |
| Périodes différentes | Seulement une datation à la clôture précédente, ou une série non datée (`ts(x)`, périodes 1 à 8) face à une série datée | Redater ; d'où la correction du point 2 |
| Ordre inverse avec une `ts` | Non : déclaration contradictoire. B/C(3)(a) numérote à partir de la première année | Retirer la déclaration |

- **Exercice décalé** (début au 1er juillet, `start = 2010.5` pour les deux séries) : accepté, à juste titre.
- **Une seule série `ts`, annuelle** : appariée par rang sans message. Ce n'est pas un écart au règlement ; l'alignement reste à la charge de l'appelant.

## Retour

- **Statut** : `complet`.
- **Effet** : aucun sur σ_USP ni sur un verdict. Les assertions de `test_series_ts.R` ou les tableaux qui citent ces deux messages mot pour mot seraient à reprendre ; je ne les ai pas vérifiés.
- **Textes dictés** : les deux textes ci-dessus sont de moi. Une autre consultation doit les relire en place (règle 9).
- **Décisions pour le mainteneur** : aucune. **Issue proposée** : aucune, le code n'étant pas encore commité.
- **Constats hors périmètre** (ADR 0018) : aucun.
- **Non vérifié** : batteries de tests non lancées. Je n'ai rien écrit, ni dans le dépôt ni dans `wt-732`.
