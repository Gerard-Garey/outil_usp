# Audit léger #732 : **non conforme**, 2 majeurs, 0 bloquant

Le cœur du correctif tient : séries `ts`, matrices à une colonne, triangle et les quatre refus décidés. Mais deux changements de résultat **n'apparaissent pas dans le tableau** destiné au visa : `integer64`, et `zoo`/`xts`. Moteur audité : md5 `78cddfa6…`, contre `5bdf406c` (`e2b23f07…`).

## Majeurs

### M1. Série `integer64` : σ_USP juste avant, refus au motif faux maintenant
- **Emplacement** : `R/engine.R`, `.engine_valeurs_simples()`, branche série (`attributes(v) <- NULL`). Le même retrait sert au triangle.
- **Scénario** : `data.table::fread()` rend couramment ce type pour des entiers au-delà de 2^31, donc des montants en euros. `is.numeric()` vaut `TRUE`, mais les bits stockés ne sont pas des doubles. Retirer la classe les fait lire comme des valeurs proches de 1e-314.
- **Mesure** : `bit64` chargé, primes, segment II-1, B = 99, montants de 1,02e10 à 1,32e10.

| Entrée | Avant | Après | Mêmes valeurs en doubles |
|---|---|---|---|
| `integer64`, sans T | 0,1114524114 | refus | 0,1114524114 |
| `integer64`, T = 5 | 0,1196520418 | refus | 0,1196520418 |

- **Motif rendu** : « Valeur de x_t hors du domaine numerique [1e-50 ; 1e+50] : x_t = 5.14816402966579e-314 ». Ce nombre n'a jamais été saisi, et le remède proposé (changer d'unité) est faux.
- **Une seule série suffit** : `xt` en `integer64` avec `yt` en double donnait 0,11137205 ; c'est maintenant un refus.
- **Le résultat d'avant était lui-même dégradé** : σ_USP juste, mais de nombreuses lignes perdues sans verdict. Exemple sur les valeurs arrondies : Breusch-Pagan de Koenker « non applicable », contre ECHEC (p = 0,03) avec des entiers.
- **Triangle `integer64`** : erreur R avant ; maintenant un refus avec le même type de motif faux.
- **Correction suggérée** : convertir par `as.double(v)` avant le retrait si `inherits(v, "integer64")`, en remettant `dim` et `dimnames`. Essayée sur une copie (`corr.R`) pour les séries : l'objet est `identical()` à celui des doubles, et T = 5 redonne 0,1196520418. Non essayée sur un triangle.
- **À ajouter** : un test et une ligne de tableau. `bit64` n'étant pas une dépendance, le test peut poser une méthode `as.double` factice ou être conditionnel.
- **Qui tranche** : personne pour la conversion. La refuser avec un motif clair changerait un résultat, donc visa du mainteneur. ADR 0018 : E1.

### M2. Séries `zoo` / `xts` : le défaut du choix 1 réapparaît, sans signal
- **Emplacement** : `R/engine.R`, `.engine_defauts_forme()`, qui ne lit que la classe `ts`, puis `.engine_valeurs_simples()`, qui efface l'index.
- **Mesure** : mêmes paramètres, session neuve.

| Entrée | Avant | Après |
|---|---|---|
| `zoo` 2010-2017 et 2011-2018, avec ou sans T | erreur R (« indexes overlap ») | **0,1114524, sans signal** |
| `xts` décalées d'un an, avec ou sans T | refus (défaut de calcul) | **0,1114524, sans signal** |
| `zoo` trimestrielles | erreur R | **0,1114524** |
| `zoo`, `plus_recent_en_dernier = FALSE`, T = 5 | erreur R | **0,08881703** (5 années les plus anciennes) |
| Mêmes valeurs, 7 années communes | 0,1011658 | 0,1011658 |

- **Ce que cela signifie** : aucun de ces cas ne rendait de σ_USP avant, même avec T. Le correctif crée donc, pour `zoo` et `xts`, les situations que le mainteneur vient de refuser pour `ts` (périodes, fréquence, ordre).
- **Ce qui est signalé** : le commentaire du moteur et le compte rendu disent « non contrôlés ». Ni l'un ni l'autre ne dit qu'un refus devient un σ_USP, et le tableau n'a aucun cas.
- **Options à soumettre au mainteneur** :
  - **(a), que je recommande** : refuser toute série portant un attribut `index` (classe `zoo` ou `xts`), avec un motif demandant un vecteur ou une `ts` annuelle. Ces séries restent refusées, comme avant, mais proprement.
  - (b) contrôler leur index : plus lourd, sans dépendance à `zoo`.
  - (c) accepter en l'état, avec ces lignes dans le tableau.
- **Portée** : l'option (a) doit viser les séries seulement. Le triangle `zoo` ou `xts` était calculé avant et reste identique.
- **ADR 0018** : E1.

## Mineurs (une ligne chacun, sans correction exigée)
- **Tableau, couples justes devenus refus** : `ts(X)` sans date face à `ts(Y, start = 2010)`, T = 8 (0,11145241 → refus), et ouverture 2009 / 2010 en `reserve1`, T = 8 (0,10735241 → refus). C'est conforme à E-31/12, mais le lecteur du visa ne le voit pas : une ligne serait utile, puisque le tableau est à refaire.
- **Tableau, phrase d'introduction** : « L'entrée y contredit l'usage qui en était fait » est trop fort pour ces couples justes.
- **`tsp` à bornes `NA`** : objet forgé à la main. Avec T = 8, 0,1114524 avant ; maintenant une erreur R, « missing value where TRUE/FALSE needed ». Une garde `is.finite()` suffirait.
- **Triangle donné comme fonction** : l'erreur R d'`as.matrix()` demeure, comme avant.
- **Liste contenant une valeur négative** : le motif « strictement positives » n'est plus cité ; elle reste refusée par « numeriques ».
- **`%g`** : deux périodes distinctes peuvent s'afficher identiques, comme le dit le compte rendu (non remesuré).
- **Test neuf sur l'ancien moteur** : il est rouge par absence de `.engine_valeurs_simples`, dès la première assertion. La preuve de comportement vient de ses deux moteurs neutralisés, qui passent.

## Vérifié sans défaut
- **Inchangés au bit** : vecteurs, entiers, triangle en matrice, nommé, `data.frame`, tibble, `xts`, `zoo`.
- **Vecteurs nommés, `I()`, tableaux à une ou trois dimensions, `table`** : objet identique à celui des vecteurs. Pour un triangle de classe `table`, seul l'objet change (σ_USP égal).
- **`ts` admises** :
  - une seule `ts` annuelle, à T = 8 ;
  - début à 2010 + 1/3 ;
  - bornes données par `end` ou par `deltat`.
- **Refus motivés, sans erreur R** : fonction, environnement, symbole, formule, `NULL`, longueur 0, matrice 0 × 3, `ts` complexe. Une `ts` avec `NA` ou valeur négative garde son motif.
- **Ordre des motifs** : aucun doublon ; le motif d'ordre vient en tête, puis la forme, puis la longueur.
- **Application** : `app.R` passe des vecteurs `as.numeric()` ou des colonnes de lecture, donc aucun effet attendu (lecture du code ; application non lancée).
- **Cache de session** : le test couvre `ts` et `mts` après calcul des mêmes valeurs, objets identiques.
- **`tests/unitaires/test_series_ts.R`** : 61 assertions, 61 réussies, 60 s.
- **`tests/tableau_series_ts.R --coeurs 2`** : « CONTROLES OK », code 0, 121 s, 21 cas négatifs détectés. Hors provenance et durée, la sortie est identique au tableau d'essai, qui porte encore les anciens md5.
- **Dépôt** : arbre de travail inchangé.
- **Non lancé**, selon la consigne : batterie complète, `test_reproductibilite.R`, concordance.

## Questions pour `actuary`
Aucune nouvelle. Le diff ne touche aucun `detail` ni `reference` du registre des tests. Si l'option (a) de M2 est retenue, son motif sera à faire relire.

## Suite proposée
Corriger M1, porter M2 au mainteneur, ajouter les cas `integer64`, `zoo`/`xts` et « couples datés différemment » au tableau, puis le régénérer avant le visa.

Scripts et sorties, dans `/tmp/claude-0/s/524208687384/scratchpad/audit-732/` : `essai.R`, `b.R`, `c.R`, `avant.txt`, `apres.txt`, `out/t.md`. Les paquets `zoo`, `xts` et `bit64` y sont installés dans `lib/`, hors du dépôt.
