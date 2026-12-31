# Tableau avant / après — série `ts` ou matrice à une colonne lue comme un vecteur (issue #732 ; mineurs 1 m-1 et 9 m-7 de #736)

## Ce qui change

Une série `ts`, une matrice à une colonne ou un tableau à une dimension, fournis sans T, étaient refusés par un défaut de calcul ; une série `ts` déjà calculée en vecteurs dans la même session rendait un résultat où deux lignes de H1 manquaient. Le moteur lit d'abord la forme et la période des séries, puis retire la classe et les attributs : une série `ts` annuelle, une matrice à une colonne ou un vecteur nommé rend l'objet des valeurs simples, en session neuve ou non. Des entiers `integer64` sont convertis par valeur, ou refusés si `bit64` n'est pas chargé.

**Dans 14 cas, un σ_USP rendu devient un refus** : matrice à plusieurs colonnes avec T ou en ordre inverse, séries `ts` de périodes différentes avec T, série `ts` non annuelle avec T ou après calcul des mêmes valeurs, série `ts` avec `plus_recent_en_dernier = FALSE`, avec ou sans T, série `zoo` ou `xts` dont le paquet n'est pas chargé (objet relu d'un fichier, par exemple). La forme, les dates ou l'ordre déclarés y contredisent la lecture par rang, ou ne permettent pas de la contrôler.

Certains de ces σ_USP étaient justes. Parmi eux, 2 couples justes mais datés autrement : une série `ts` sans date face à une série datée, et en réserve n° 1 un montant d'ouverture daté de l'exercice précédent. σ_USP et les verdicts y étaient ceux des valeurs simples ; il suffit de dater les deux séries des mêmes exercices. Pour les séries décalées d'un an, la valeur d'avant égale celle du jeu de base parce que seules les dates déclarées changent ici ; elle apparie par rang des exercices différents, sans signal. Pour les deux séries `ts` en ordre inverse sans T, σ_USP était juste, car il ne dépend pas de l'ordre des exercices ; des p-values Monte-Carlo différaient, soit par la statistique (tests de tendance), soit par les seuls tirages, sans changement de verdict sur ce jeu. Pour les séries `zoo` et `xts` de mêmes dates, σ_USP était celui des valeurs simples, sans que leurs dates aient été lues.

**Dans 7 cas, un refus ou une erreur devient un σ_USP.** **Dans 1 cas, un σ_USP rendu change de valeur** : `xt` en `integer64` et `yt` décimale (0,1106439252 → 0,1112067739, soit 0,51 %). L'ancien moteur perdait les décimales de y_t ; le nouveau rend le σ_USP des mêmes valeurs en doubles. L'effet, visible sur de petits montants, est négligeable en euros. Aucun autre σ_USP du tableau ne change. **Dans 3 cas, des verdicts changent à σ_USP égal** : « Nullite de la constante » passe de non applicable (INFO) à OK pour une série `ts` calculée après les mêmes valeurs (section 2) ; des lignes sans verdict (INFO) en retrouvent un, ALERTE et ECHEC compris, pour deux séries `integer64` (section 3). Le cas à σ_USP corrigé en retrouve aussi (14).

## 1. Cas

σ_USP à 10 chiffres. « Session après calcul » : les mêmes valeurs, en vecteurs, ont été calculées avant dans la même session. B = 99.

| Entrée | Méthode | Session | Avant | Après | Nullité de la constante | Types ou verdicts changés | Objet des valeurs simples | Nature | Contrôle |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| séries `ts` | premium | neuve | refus (défaut de calcul) | 0,1114524114 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| matrices 8 × 1 | premium | neuve | refus (défaut de calcul) | 0,1114524114 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| matrices 1 × 8 | premium | neuve | refus (défaut de calcul) | 0,1114524114 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| tableaux à une dimension | premium | neuve | refus (défaut de calcul) | 0,1114524114 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| matrices 8 × 1, entiers | premium | neuve | refus (défaut de calcul) | 0,1106439252 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| matrices 8 × 1 | reserve1 | neuve | refus (défaut de calcul) | 0,1073524114 | — → OK, p = 0,9 | — | oui | refus ou erreur avant, σ_USP après | tenu |
| triangle, `data.frame` de colonnes `integer64`, `bit64` chargé (simulé) | reserve2 | neuve | refus | 0,04977646129 | sans objet | — | oui | refus ou erreur avant, σ_USP après | tenu |
| séries `ts` | premium | après calcul | 0,1114524114 | 0,1114524114 | non applicable → OK, p = 0,9 | 2 | oui | lignes de H1 retrouvées | tenu |
| séries `ts` décalées d'un an (2010 et 2011), T = 8 | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| `ts` sans date (1 à 8) face à une `ts` datée de 2010, T = 8 | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| `xt` (montant d'ouverture) daté de 2009, `yt` de 2010, T = 8 | reserve1 | neuve | 0,1073524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| séries `ts` de fréquence 12, T = 8 | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| séries `ts` de fréquence 12 | premium | après calcul | 0,1114524114 | refus | non applicable → — | — | — | σ_USP devenu refus | tenu |
| matrices 8 × 2, T = 8 (seule la dernière colonne était lue) | premium | neuve | 0,09864288188 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| matrices 8 × 2, ordre inverse (16 valeurs étaient lues comme 16 années) | premium | neuve | 0,1245995819 | refus | OK, p = 0,38 → — | — | — | σ_USP devenu refus | tenu |
| séries `ts`, ordre inverse | premium | neuve | 0,1114524114 | refus | OK, p = 0,78 → — | — | — | σ_USP devenu refus | tenu |
| séries `ts`, ordre inverse, T = 5 (les 5 années les plus anciennes étaient retenues) | premium | neuve | 0,08881703045 | refus | OK, p = 0,36 → — | — | — | σ_USP devenu refus | tenu |
| séries `zoo`, paquet non chargé | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| séries `zoo` décalées d'un an, paquet non chargé, T = 8 | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| `xt` seule en `zoo`, paquet non chargé | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| séries `xts`, paquet non chargé, T = 8 | premium | neuve | 0,1114524114 | refus | OK, p = 0,9 → — | — | — | σ_USP devenu refus | tenu |
| `yt` seule en `xts`, paquet non chargé | premium | neuve | 0,1114524114 | refus | non applicable → — | — | — | σ_USP devenu refus | tenu |
| `integer64`, `bit64` chargé (simulé) | premium | neuve | 0,1114524114 | 0,1114524114 | non applicable → OK, p = 0,9 | 26 | oui | verdicts retrouvés, même σ_USP | tenu |
| `integer64`, `bit64` chargé (simulé), T = 5 | premium | neuve | 0,1196520418 | 0,1196520418 | non applicable → OK, p = 0,88 | 23 | oui | verdicts retrouvés, même σ_USP | tenu |
| `xt` en `integer64`, `yt` décimale, `bit64` chargé (simulé) | premium | neuve | 0,1106439252 | 0,1112067739 | non applicable → OK, p = 0,9 | 26 | oui | σ_USP corrigé | tenu |
| vecteurs nommés (2010 à 2017) | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | oui | attributs seuls | tenu |
| `yt` seule en `ts` | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | oui | attributs seuls | tenu |
| triangle `mts` | reserve2 | neuve | 0,04977646129 | 0,04977646129 | sans objet | 0 | oui | attributs seuls | tenu |
| vecteurs (valeurs simples) | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| vecteurs d'entiers | premium | neuve | 0,1106439252 | 0,1106439252 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| vecteurs (valeurs simples) | reserve1 | neuve | 0,1073524114 | 0,1073524114 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| vecteurs, `xt` entière et `yt` décimale | premium | neuve | 0,1112067739 | 0,1112067739 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| vecteurs, montants au-delà de 2^31 | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| vecteurs, montants au-delà de 2^31, T = 5 | premium | neuve | 0,1196520418 | 0,1196520418 | OK, p = 0,88 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| séries `ts` à bornes `NA`, T = 8 | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| séries `ts`, T = 8 demandé | premium | neuve | 0,1114524114 | 0,1114524114 | OK, p = 0,9 (inchangé) | 0 | — | inchangé (objet identique au bit) | tenu |
| triangle, matrice | reserve2 | neuve | 0,04977646129 | 0,04977646129 | sans objet | 0 | — | inchangé (objet identique au bit) | tenu |
| triangle, matrice nommée | reserve2 | neuve | 0,04977646129 | 0,04977646129 | sans objet | 0 | — | inchangé (objet identique au bit) | tenu |
| triangle, `data.frame` | reserve2 | neuve | 0,04977646129 | 0,04977646129 | sans objet | 0 | — | inchangé (objet identique au bit) | tenu |
| triangle, `data.frame`, montants au-delà de 2^31 | reserve2 | neuve | 0,04977646129 | 0,04977646129 | sans objet | 0 | — | inchangé (objet identique au bit) | tenu |
| matrices 8 × 2 | premium | neuve | refus (défaut de calcul) | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| séries `ts` décalées d'un an (2010 et 2011) | premium | neuve | refus (défaut de calcul) | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| séries `zoo`, paquet chargé (simulé), T = 8 | premium | neuve | erreur R | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| séries `xts`, paquet chargé (simulé), T = 8 | premium | neuve | refus (défaut de calcul) | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| séries `xts`, paquet non chargé | premium | neuve | refus (défaut de calcul) | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| `integer64`, `bit64` non chargé | premium | neuve | refus | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| `integer64`, `bit64` non chargé, T = 5 | premium | neuve | refus | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| `xt` complexe | premium | neuve | erreur R | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| `xt`, liste imbriquée | premium | neuve | erreur R | refus | — (inchangé) | — | — | refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | tenu |
| `xt`, liste | premium | neuve | refus | refus | — (inchangé) | — | — | refus inchangé | tenu |
| `xt` et `yt`, `data.frame` | premium | neuve | refus | refus | — (inchangé) | — | — | refus inchangé | tenu |
| `xt`, facteur | premium | neuve | refus | refus | — (inchangé) | — | — | refus inchangé | tenu |
| `xt`, Date | premium | neuve | refus | refus | — (inchangé) | — | — | refus inchangé | tenu |
| triangle complexe | reserve2 | neuve | refus | refus | sans objet | — | — | refus inchangé | tenu |
| triangle, liste imbriquée | reserve2 | neuve | refus | refus | sans objet | — | — | refus inchangé | tenu |

Graphique des réserves du triangle `mts` : indisponible → tracé.

## 2. Séries `ts` après un calcul des mêmes valeurs : lignes changées

| Ligne | Type | Verdict | p retenue | p Monte-Carlo | Estimation |
| --- | --- | --- | --- | --- | --- |
| Nullite de la constante (proportionnalite stricte) | non applicable → test | INFO → OK | — → 0,9 | — → 0,9 | — → 3,587 |
| Equivalence de la constante a zero (TOST) | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — (inchangé) | — → 8,501 |
| p de famille (minP, lecture conjointe) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | 0,89 → 0,92 | 3 → 4 |
| p globale (minP, lecture conjointe de la batterie) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | 0,14 (inchangé) | 16 → 17 |

Avant, x était déclaré à tort écarté pour colinéarité : la constante et le TOST étaient non applicables. Après, la constante est de nouveau testée ; le TOST est un diagnostic, l'équivalence n'étant pas démontrable avec ces données. La constante redevient membre des deux p conjointes : la p de famille de H1 porte sur 4 tests au lieu de 3 (0,89 → 0,92), la p globale sur 17 au lieu de 16 (0,14, inchangée). Pour ces deux lignes, la colonne « Estimation » donne le nombre de tests.

## 3. Deux séries `integer64`, `bit64` chargé (simulé), sans T : lignes changées

| Ligne | Type | Verdict | p retenue | p Monte-Carlo | Estimation |
| --- | --- | --- | --- | --- | --- |
| Nullite de la constante (proportionnalite stricte) | non applicable → test | INFO → OK | — → 0,9 | — → 0,9 | — → 3,587e+08 |
| Equivalence de la constante a zero (TOST) | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — (inchangé) | — → 8,5e+08 |
| Test de Pitman sur la pente (lien positif pertes / volume) | non applicable → test | INFO → ALERTE | — → 0,1107 | — (inchangé) | — → 0,6879 |
| Test de Student sur la pente (modele auxiliaire MCO) | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — (inchangé) | — (inchangé) |
| Test de Fisher (significativite globale) | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — (inchangé) | — (inchangé) |
| Coefficient de determination R2 | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — (inchangé) | — → 0,2441 |
| RESET (forme fonctionnelle) | diagnostic → test | INFO → OK | — → 1 | — → 1 | — (inchangé) |
| Independance ratio S/P vs volume | test (inchangé) | OK (inchangé) | 0,882 (inchangé) | — → 1 | -0,07143 (inchangé) |
| Correlation ratio S/P vs temps | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,84 | 0,09524 (inchangé) |
| Tendance monotone du ratio S/P | test (inchangé) | OK (inchangé) | 0,7195 (inchangé) | — → 0,74 | 4 (inchangé) |
| Tendance par signes du ratio S/P | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 1 | — (inchangé) |
| Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker) | non applicable → test | INFO → ECHEC | — → 0,02 | — → 0,02 | — (inchangé) |
| Heteroscedasticite vs volume - Breusch-Pagan original (non robuste) | non applicable → diagnostic | INFO (inchangé) | — (inchangé) | — → 0,11 | — (inchangé) |
| Heteroscedasticite (forme quadratique) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,12 | — (inchangé) |
| Egalite des variances petits vs gros volumes | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,2 | — (inchangé) |
| Homogeneite des dispersions (mediane) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,16 | — (inchangé) |
| Egalite des lois petits vs gros volumes (2 ech.) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,83 | — (inchangé) |
| Shapiro-Wilk sur residus standardises | diagnostic → test | INFO → OK | — → 0,64 | — → 0,64 | — (inchangé) |
| Shapiro-Francia | diagnostic → test | INFO → OK | — → 0,71 | — → 0,71 | — (inchangé) |
| Anderson-Darling | diagnostic → test | INFO → OK | — → 0,6 | — → 0,6 | 0,2859 (inchangé) |
| Cramer-von Mises | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,48 | 0,0491 (inchangé) |
| Kolmogorov-Smirnov contre N(0,1) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,27 | — (inchangé) |
| Lilliefors (KS a parametres estimes) | diagnostic → test | INFO → OK | — → 0,3 | — → 0,3 | — (inchangé) |
| Jarque-Bera | diagnostic → test | INFO → OK | — → 0,69 | — → 0,69 | — (inchangé) |
| Asymetrie (D'Agostino, T >= 8) | diagnostic → test | INFO → OK | — → 0,84 | — → 0,84 | -0,2088 (inchangé) |
| Autocorrelation d'ordre 1 (Durbin-Watson) | test (inchangé) | OK (inchangé) | 0,5649 (inchangé) | — → 0,54 | — (inchangé) |
| Ljung-Box (retard 2) | diagnostic → test | INFO → OK | — → 0,18 | — → 0,18 | — (inchangé) |
| Test des suites (aleatoire des signes) | test (inchangé) | OK (inchangé) | 0,7429 (inchangé) | — → 0,7 | 4 (inchangé) |
| Test de Bartels (rangs de von Neumann) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,52 | — (inchangé) |
| Rupture de niveau (sup-F) | test (inchangé) | INFO → OK | — → 0,87 | — → 0,87 | — (inchangé) |
| Stabilite cumulee (OLS-CUSUM) | diagnostic → test | INFO → OK | — → 0,81 | — → 0,81 | — (inchangé) |
| Valeur aberrante isolee (Grubbs) | diagnostic → test | INFO → OK | — → 0,87 | — → 0,87 | 6 (inchangé) |
| Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,56 | — (inchangé) |
| Test des suites sur ratios bruts | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,7 | — (inchangé) |
| Rupture de niveau (sup-F) sur ratios bruts | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,94 | — (inchangé) |
| Stabilite cumulee (OLS-CUSUM) sur ratios bruts | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,76 | — (inchangé) |
| Valeur aberrante isolee (Grubbs) sur ratios bruts | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,84 | 8 (inchangé) |
| Largeur relative de l'IC bootstrap 90% | absente → diagnostic | absente → INFO | — (inchangé) | — (inchangé) | — → 0,5139 |
| Largeur relative de l'IC bootstrap 90% (delta fixe a delta estime) | absente → diagnostic | absente → INFO | — (inchangé) | — (inchangé) | — → 0,5094 |
| Rapport de vraisemblance : delta = 0 (variance lineaire en volume) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 0,04 | 0,1088 (inchangé) |
| Rapport de vraisemblance : delta = 1 (variance quadratique en volume) | diagnostic (inchangé) | INFO (inchangé) | — (inchangé) | — → 1 | 0,1053 (inchangé) |
| p de famille (minP, lecture conjointe) | absente → diagnostic | absente → INFO | — (inchangé) | — → 0,92 | — → 4 |
| p de famille (minP, lecture conjointe) | absente → diagnostic | absente → INFO | — (inchangé) | — → 0,49 | — → 6 |
| p de famille (minP, lecture conjointe) | absente → diagnostic | absente → INFO | — (inchangé) | — → 0,3 | — → 3 |
| p de famille (minP, lecture conjointe) | absente → diagnostic | absente → INFO | — (inchangé) | — → 0,97 | — → 3 |
| p globale (minP, lecture conjointe de la batterie) | absente → diagnostic | absente → INFO | — (inchangé) | — → 0,14 | — → 17 |

Pour deux séries `integer64`, l'ancien moteur rendait le σ_USP des mêmes valeurs en doubles, mais des tests n'avaient pas de verdict et des lignes étaient absentes, dont les p conjointes. 14 verdicts sont retrouvés sans T, 12 avec T = 5 ; les nombres relevés à la main avec le vrai paquet `bit64`, le 31/12/2026, sont les mêmes. Après, l'objet est celui des mêmes valeurs en doubles.

## 4. Motifs

| Entrée | Avant | Après |
| --- | --- | --- |
| séries `ts` | Defaut de calcul intercepte dans la fonction .usp_puissance_enveloppe_h2_calcul() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1114524114 |
| matrices 8 × 1 | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1114524114 |
| matrices 1 × 8 | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1114524114 |
| tableaux à une dimension | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1114524114 |
| matrices 8 × 1, entiers | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1106439252 |
| matrices 8 × 1 | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | σ_USP = 0,1073524114 |
| triangle, `data.frame` de colonnes `integer64`, `bit64` chargé (simulé) | Cumul hors du domaine numerique [1e-50 ; 1e+50] en annee d'accident i = 0, annee de developpement j = 0 : 1.48219693752374e-313 (< 1e-50, borne inferieure) ; 36 cellules observees hors du domaine. sigma_USP et les tests sont invariants par un changement d'unite commun a toutes les cellules du triangle : exprimer les cumuls dans une unite qui les ramene dans le domaine. | σ_USP = 0,04977646129 |
| séries `ts` décalées d'un an (2010 et 2011), T = 8 | σ_USP = 0,1114524114 | Series ts de periodes differentes (x_t : 2010 a 2017, y_t : 2011 a 2018) : x_t et y_t de meme rang doivent porter sur le meme exercice. Si les exercices different, ne garder que les exercices communs aux deux series. Si seules les dates different (en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent), dater les deux series des memes exercices. |
| `ts` sans date (1 à 8) face à une `ts` datée de 2010, T = 8 | σ_USP = 0,1114524114 | Series ts de periodes differentes (x_t : 1 a 8, y_t : 2010 a 2017) : x_t et y_t de meme rang doivent porter sur le meme exercice. Si les exercices different, ne garder que les exercices communs aux deux series. Si seules les dates different (en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent), dater les deux series des memes exercices. |
| `xt` (montant d'ouverture) daté de 2009, `yt` de 2010, T = 8 | σ_USP = 0,1073524114 | Series ts de periodes differentes (x_t : 2009 a 2016, y_t : 2010 a 2017) : x_t et y_t de meme rang doivent porter sur le meme exercice. Si les exercices different, ne garder que les exercices communs aux deux series. Si seules les dates different (en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent), dater les deux series des memes exercices. |
| séries `ts` de fréquence 12, T = 8 | σ_USP = 0,1114524114 | Serie ts de frequence 12 (x_t) : une valeur par annee d'accident (primes) ou par exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle. / Serie ts de frequence 12 (y_t) : une valeur par annee d'accident (primes) ou par exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle. |
| séries `ts` de fréquence 12 | σ_USP = 0,1114524114 | Serie ts de frequence 12 (x_t) : une valeur par annee d'accident (primes) ou par exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle. / Serie ts de frequence 12 (y_t) : une valeur par annee d'accident (primes) ou par exercice (reserve no 1) est exigee (annexe XVII, B/C(2)(b) et B/C(3)(c) et (d)). Fournir une serie annuelle. |
| matrices 8 × 2, T = 8 (seule la dernière colonne était lue) | σ_USP = 0,09864288188 | x_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. / y_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. |
| matrices 8 × 2, ordre inverse (16 valeurs étaient lues comme 16 années) | σ_USP = 0,1245995819 | x_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. / y_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. |
| séries `ts`, ordre inverse | σ_USP = 0,1114524114 | Ordre declare contraire aux dates d'une serie ts (x_t : 2010 a 2017, y_t : 2010 a 2017) : une serie ts va de l'exercice le plus ancien au plus recent, et plus_recent_en_dernier = FALSE declare l'inverse. Retirer plus_recent_en_dernier = FALSE si les deux series vont du plus ancien au plus recent, ou fournir deux vecteurs qui commencent par l'exercice le plus recent. |
| séries `ts`, ordre inverse, T = 5 (les 5 années les plus anciennes étaient retenues) | σ_USP = 0,08881703045 | Ordre declare contraire aux dates d'une serie ts (x_t : 2010 a 2017, y_t : 2010 a 2017) : une serie ts va de l'exercice le plus ancien au plus recent, et plus_recent_en_dernier = FALSE declare l'inverse. Retirer plus_recent_en_dernier = FALSE si les deux series vont du plus ancien au plus recent, ou fournir deux vecteurs qui commencent par l'exercice le plus recent. |
| séries `zoo`, paquet non chargé | σ_USP = 0,1114524114 | Serie de classe zoo (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe zoo (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| séries `zoo` décalées d'un an, paquet non chargé, T = 8 | σ_USP = 0,1114524114 | Serie de classe zoo (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe zoo (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| `xt` seule en `zoo`, paquet non chargé | σ_USP = 0,1114524114 | Serie de classe zoo (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| séries `xts`, paquet non chargé, T = 8 | σ_USP = 0,1114524114 | Serie de classe xts (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe xts (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| `yt` seule en `xts`, paquet non chargé | σ_USP = 0,1114524114 | Serie de classe xts (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| matrices 8 × 2 | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | x_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. / y_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. |
| séries `ts` décalées d'un an (2010 et 2011) | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | Series ts de periodes differentes (x_t : 2010 a 2017, y_t : 2011 a 2018) : x_t et y_t de meme rang doivent porter sur le meme exercice. Si les exercices different, ne garder que les exercices communs aux deux series. Si seules les dates different (en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent), dater les deux series des memes exercices. |
| séries `zoo`, paquet chargé (simulé), T = 8 | erreur R : indexes overlap | Serie de classe zoo (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe zoo (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| séries `xts`, paquet chargé (simulé), T = 8 | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | Serie de classe xts (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe xts (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| séries `xts`, paquet non chargé | Defaut de calcul intercepte dans la fonction .usp_mco_qr() du moteur : aucun resultat n'est produit ; diagnostic technique dans le champ validation$erreur_r du resultat. | Serie de classe xts (x_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). / Serie de classe xts (y_t) : l'outil ne lit pas ses dates. Verifier d'abord que chaque serie porte une seule valeur par exercice et que x_t et y_t de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE, ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre les dates). |
| `integer64`, `bit64` non chargé | Valeur de x_t hors du domaine numerique [1e-50 ; 1e+50] : x_t = 5.14816402966579e-314 (< 1e-50, borne inferieure) ; 8 valeurs hors du domaine. sigma_USP et les tests sont invariants par un changement d'unite commun a x_t et y_t (et a la marge Delta du test d'equivalence si elle est fournie) : exprimer les montants dans une unite qui les ramene dans le domaine. / Valeur de y_t hors du domaine numerique [1e-50 ; 1e+50] : y_t = 3.40757075936708e-314 (< 1e-50, borne inferieure) ; 8 valeurs hors du domaine. sigma_USP et les tests sont invariants par un changement d'unite commun a x_t et y_t (et a la marge Delta du test d'equivalence si elle est fournie) : exprimer les montants dans une unite qui les ramene dans le domaine. | Serie x_t de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas etre lues, bit64 n'etant pas charge. Charger bit64 (loadNamespace("bit64")), ou convertir d'abord ces valeurs en nombres ordinaires par as.double(), bit64 charge. / Serie y_t de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas etre lues, bit64 n'etant pas charge. Charger bit64 (loadNamespace("bit64")), ou convertir d'abord ces valeurs en nombres ordinaires par as.double(), bit64 charge. |
| `integer64`, `bit64` non chargé, T = 5 | Valeur de x_t hors du domaine numerique [1e-50 ; 1e+50] : x_t = 5.66396856392405e-314 (< 1e-50, borne inferieure) ; 5 valeurs hors du domaine. sigma_USP et les tests sont invariants par un changement d'unite commun a x_t et y_t (et a la marge Delta du test d'equivalence si elle est fournie) : exprimer les montants dans une unite qui les ramene dans le domaine. / Valeur de y_t hors du domaine numerique [1e-50 ; 1e+50] : y_t = 4.71239813003381e-314 (< 1e-50, borne inferieure) ; 5 valeurs hors du domaine. sigma_USP et les tests sont invariants par un changement d'unite commun a x_t et y_t (et a la marge Delta du test d'equivalence si elle est fournie) : exprimer les montants dans une unite qui les ramene dans le domaine. | Serie x_t de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas etre lues, bit64 n'etant pas charge. Charger bit64 (loadNamespace("bit64")), ou convertir d'abord ces valeurs en nombres ordinaires par as.double(), bit64 charge. / Serie y_t de classe integer64 (entiers du paquet bit64) : ses valeurs ne peuvent pas etre lues, bit64 n'etant pas charge. Charger bit64 (loadNamespace("bit64")), ou convertir d'abord ces valeurs en nombres ordinaires par as.double(), bit64 charge. |
| `xt` complexe | erreur R : invalid comparison with complex values | xt et yt doivent etre numeriques. |
| `xt`, liste imbriquée | erreur R : 'list' object cannot be coerced to type 'double' | xt et yt doivent etre numeriques. |
| `xt`, liste | xt et yt doivent etre numeriques. | xt et yt doivent etre numeriques. |
| `xt` et `yt`, `data.frame` | xt et yt doivent etre numeriques. / Annexe XVII, B/C(2)(b) : au moins 5 annees consecutives sont exigees, la serie en compte 1. | xt et yt doivent etre numeriques. / Annexe XVII, B/C(2)(b) : au moins 5 annees consecutives sont exigees, la serie en compte 1. |
| `xt`, facteur | xt et yt doivent etre numeriques. | xt et yt doivent etre numeriques. |
| `xt`, Date | xt et yt doivent etre numeriques. | xt et yt doivent etre numeriques. |
| triangle complexe | Le triangle doit etre une matrice numerique. | Le triangle doit etre une matrice numerique. |
| triangle, liste imbriquée | Le triangle doit etre une matrice numerique. | Le triangle doit etre une matrice numerique. |

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| refus ou erreur avant, σ_USP après | 7 / 7 attendus | tenu |
| lignes de H1 retrouvées | 1 / 1 attendus | tenu |
| verdicts retrouvés, même σ_USP | 2 / 2 attendus | tenu |
| σ_USP corrigé | 1 / 1 attendus | tenu |
| σ_USP devenu refus | 14 / 14 attendus | tenu |
| attributs seuls | 3 / 3 attendus | tenu |
| inchangé (objet identique au bit) | 12 / 12 attendus | tenu |
| refus motivé au lieu d'une erreur, d'un défaut ou d'un motif faux | 9 / 9 attendus | tenu |
| refus inchangé | 6 / 6 attendus | tenu |
| Refus dont le σ_USP et les verdicts d'avant étaient ceux des valeurs simples (introduction) | 3 | tenu |
| Graphique des réserves du triangle `mts` | 1 | tenu |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 29 | oui |
| Motifs de jugement couverts par un cas négatif | 24 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| σ_USP d'après décalé de deux écarts machine | objet different de celui des valeurs simples | oui |
| refus d'avant remplacé par un résultat | avant n'est ni un refus ni une erreur R | oui |
| refus d'avant pris pour un calcul (motifs inchangés attendus) | avant n'est pas un refus | oui |
| integer64 : aucune ligne perdue avant | verdicts retrouves : nombre different du releve | oui |
| integer64 : relevé attendu d'un autre cas | verdicts retrouves : nombre different du releve | oui |
| σ_USP corrigé : résultat d'après pris pour celui d'avant | sigma_USP d'avant deja exact ; sigma_USP d'avant autre que celui des valeurs sans decimales | oui |
| σ_USP corrigé : résultat d'avant pris pour celui d'après | objet different de celui des valeurs simples | oui |
| integer64 : bits lus comme des valeurs (refus d'avant, bit64 non chargé) | avant sans sigma_USP | oui |
| couple juste : ordre inverse avec T = 5 | sigma_USP d'avant different ; un verdict d'avant different | oui |
| couple juste : refus avant | avant sans sigma_USP | oui |
| refus aussi après | apres sans sigma_USP | oui |
| deux résultats NULL | apres sans sigma_USP ; valeurs simples sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |
| ligne : résultat d'avant pris pour celui d'après | ligne de la constante non retrouvee apres | oui |
| ligne : ligne déjà présente avant | ligne de la constante non perdue avant | oui |
| ligne : σ_USP d'avant décalé | sigma_USP d'avant different | oui |
| ligne : refus avant | avant sans sigma_USP | oui |
| objet : ligne perdue avant | types, verdicts ou p retenues differents ; une valeur a change | oui |
| objet : une réplication décalée avant | une valeur a change | oui |
| objet : aucun changement | objet d'avant deja identique | oui |
| inchangé : une réplication décalée de deux écarts machine | objets differents | oui |
| retrait : σ_USP rendu aussi après | apres n'est pas un refus | oui |
| retrait : refus avant | avant sans sigma_USP | oui |
| retrait : refus pour un autre motif (défaut de calcul) | motif attendu absent ; defaut de calcul intercepte | oui |
| motif : résultat d'avant pris pour celui d'après (matrices 8 × 2) | motif attendu absent ; defaut de calcul intercepte | oui |
| motif : erreur R aussi après (complexe) | apres n'est pas un refus | oui |
| motif : calcul rendu avant | avant n'est ni un refus ni une erreur R | oui |
| refus : un motif ajouté après | motifs du refus changes | oui |
| graphique : disponible avant, indisponible après | graphique d'avant deja disponible ; graphique d'apres indisponible | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-31 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_series_ts.R --sortie docs/tableaux/20261231-issue732-series-ts.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `5bdf406c` (`git show`), md5 `e2b23f076535dc173c535e2a3da7fdec` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `628769146d46e15757a2a46365c1a0d4` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `R/display_helpers.R` md5 `e4c1f950053647109cfdba2ef7b12a48` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/outils_classes_simulees.R` md5 `197382ac827372811416265f91db531f` ; `tests/tableau_series_ts.R` md5 `950a56642b2e60edd56b6bbdfbc889e4` |
| HEAD à l'exécution | `6cb4a9afd9796f9015ef778c16c0e47327e58eb1 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Classes simulées | `zoo`, `xts`, `integer64` : objets identiques à ceux des paquets (bits et attributs) ; « chargé (simulé) » : méthodes S3 réduites, même issue de l'ancien moteur qu'avec les vrais paquets (vérifié à la main le 31/12/2026, `tests/outils_classes_simulees.R`) |
| Paramètres | segment II-1, primes sur données brutes ; B = 99 (σ_USP n'en dépend pas) ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 ; jeux `donnees_ln.csv` et `triangle_mw.csv` |
| Processus, durée | 3 ; 128 s |

CONTROLES OK
