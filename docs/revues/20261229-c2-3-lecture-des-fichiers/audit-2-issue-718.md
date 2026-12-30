# Audit léger de #718 : en-têtes du triangle (`2e3e8c38..76173223`)

> *Rédigé par l'agent audit (IA), 29/12/2026.* Clone `audit718`, HEAD `76173223`, `R/engine.R` md5 `b74d3a58…`, inchangé à la fin (`git status` vide). Mutations dans un autre clone.

**Verdict : conforme avec réserves.** Le diff ne contient aucun défaut bloquant ni majeur. Un défaut **majeur, antérieur et hors diff** (H-1) est à trancher par le mainteneur. Le point m-1 est à lui dire avant le visa.

## 1. Constats sur le diff (tous mineurs)

| N° | Emplacement | Constat et mesure | Correction suggérée |
|---|---|---|---|
| m-1 | `R/engine.R`, `.entetes_developpement()` ; `tableau-718.md`, « Un point à regarder » et § 2 | **D'autres titres justes sont refusés, et le tableau ne les montre pas.** Il parle de titres « seulement mal saisis », ce qui est inexact pour ces cas :<br>• **dates de fin d'année d'un classeur**, lues en numéros de série : 43100, 43465, 43830, 44196… (cellules nombre forgées ; le lecteur ne lit pas les styles) ;<br>• jours cumulés : 365, 730, 1095, 1461… ;<br>• âges arrondis : 0.33, 0.67, 1, 1.33…<br>Pour les dates : `avant : ok TRUE 8 6`, `après : ok FALSE … (43100, 43465, 43830, 44196, 44561 et 1 autre(s))`. Le refus est motivé et le remède du motif marche. Mais des millésimes sont admis avec avertissement, alors que les mêmes années en dates sont refusées, avec des nombres que l'utilisateur n'a pas saisis. | Le dire au visa. Aucun code n'est nécessaire. Fond : question Q-1. |
| m-2 | `tableau-718.md`, § 4 ; commentaire du moteur | « Rien ne le distingue d'un triangle droit » ne vaut que pour un triangle **carré**. Un trapèze transposé est refusé : `D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur…`. Le commentaire du moteur est juste ; `actuary` l'avait signalé. | Le dire au visa. |
| m-3 | `tests/unitaires/test_entetes_triangle.R` | Cinq mutants sur 18 survivent :<br>• tolérance 1e-7 au lieu de 1e-9 ;<br>• tolérance absolue au lieu de relative ;<br>• en-têtes non échappés ;<br>• en-têtes non nettoyés avant la conversion (effet non recherché) ;<br>• avertissement des millésimes laissé dans `avertissements` après un refus en aval.<br>Le code, lui, est juste sur les points que j'ai exécutés (§ 3). | Aucune, sauf reprise pour une autre raison. |

## 2. Constat hors diff

**H-1, majeur, antérieur à #718. Critère de tri proposé : E1, comme N4-2.**
Emplacement : `engine_lire_triangle()`, désignation de la colonne `i`.

**Une colonne d'années titrée autrement que `i` ou `I` est lue comme l'année de développement 0.** L'effet est celui de la deuxième ligne du § 1 du tableau. #718 ne le couvre pas, car un seul titre en texte ou vide suspend la règle.

Mesure : trapèze du dépôt, titre `i` remplacé par `annee`, rien d'autre changé, B = 99 :

```
avant.R    TRUE 8 7 0.1764184191 | Cellule(s) renseignee(s) sous la diagonale (i + j > I) en (i = 2, j = 6), …
R/engine.R TRUE 8 7 0.1764184191 | (même avertissement)
```

- **Effet** : σ_USP attendu 0,04757970671. L'avertissement parle de « valeurs projetées », pas de la cause.
- **Même lecture en 8 × 7** (σ non calculé) dans trois autres cas : coin du tableau vide, `annee` au-dessus de millésimes, classeur.
- **Avec des millésimes**, l'avertissement de transposition ne s'affiche pas non plus.
- **Correction possible** : refuser quand le premier titre seul est vide ou en texte, que les suivants sont des nombres à pas constant, et que la colonne porte des entiers consécutifs. Règle et motif à fixer par `actuary`.
- **Décision** : mainteneur, car un σ_USP rendu deviendrait un refus.

## 3. Vérifications exécutées

**Lecture des triangles (CSV et classeur, une trentaine de cas)**

| Objet | Résultat |
|---|---|
| Trapèze sans en-tête : avec ou sans colonne `i`, `i` = 2017… | refusé |
| Notation scientifique ; 1e15 à 6e15 ; négatifs croissants ; signe `+` ; blancs de bord ; guillemets ; AAAAMM | admis |
| Virgule décimale, hexadécimal, date ISO, « NA », nom `NA` | texte : règle sans effet, triangle lu |
| Écart de 5e-10 sur un titre | refusé : l'écart entre pas atteint 1e-9 en valeur, un peu plus en relatif |
| Une à quatre colonnes à titres admis | refus D(2)(c) ; cinq colonnes : lu |
| Colonne `i` à droite ; au milieu, avec doublons et colonnes vides de fin | en-têtes cités tels que reçus, sans « 300.1 » |
| Sans en-tête, encore admis | montants en progression arithmétique, et une cellule de la ligne 1 non numérique : **limites déjà connues**, à écrire au `.tex` |
| `read.csv()` avec `check.names = TRUE` (appel direct) | règle sans effet (« X300 ») ; l'application n'est pas concernée |
| Règle contre un juge indépendant en entiers | 20 000 suites au hasard, 10 316 admises, **0 désaccord** |

**Points de contrôle du code**
- **`.retirer_lignes_colonnes_vides()`** : deux appelants, `engine_lire_donnees_csv()` et `engine_lire_triangle()`. Le champ `gardees` est ajouté sans changer `df` ni `erreurs`. Il manque quand aucune cellule n'est remplie, mais le refus « Fichier vide » tombe avant sa lecture.
- **Textes** : motif identique au caractère près à l'avis du 29/12 (`identical()` : `TRUE`) ; avertissement des millésimes retrouvé mot pour mot dans `actuary-6`, § 4.2.
- **Ordre des refus** : conforme au commentaire. Les refus d'encodage, de ligne 1 vide, de colonne `i` et de lignes ou colonnes vides passent avant ; ceux des cellules et de la géométrie après.
- **Interface** : l'avertissement passe par `avertissements_lecture`, au statut d'import et au démarrage (démarrage vérifié par lecture seule). La phrase d'aide est présente et testée. `app.R` ne contient aucun calcul nouveau.
- **Contrôles qui ne pourraient pas échouer** : aucun trouvé. Le script du tableau a 11 cas négatifs détectés et 3 témoins ; ses 10 motifs de jugement sont couverts.
- **Tests existants** : aucun affaibli ; le décompte de la partie 2 passe de 159 à 161, pour deux assertions ajoutées.
- **Registre des tests statistiques** : aucun `detail` ni `reference` touché.

**Batteries (`LC_ALL=C.UTF-8`)**

| Commande | Sortie |
|---|---|
| `tests/test_reproductibilite.R` | code 0, 7 cas, `0 non strictement identique(s)`, écart maximal 0 sur chacun |
| `test_entetes_triangle.R` | 31 sur 31 |
| `test_controles_entree.R` et partie 2 | 518 et 117, 0 échec |
| `test_application_partie_2.R` | 162 sur 162 |
| `test_copies_fk.R` | 27 sur 27 |
| `concordance_doc_moteur.R --strict` | 0 écart |
| Mutations du moteur | 13 tuées sur 18 (m-3) |

**Tableau 718**
- Rejoué vers un autre fichier, avec un seul processus au lieu de quatre : `CONTROLES OK`, code 0. `diff` ne montre que la commande, le HEAD, le md5 du script (modifié pour un processus) et la durée.
- Le md5 du moteur et celui du script cités par le tableau sont ceux du commit.
- σ_USP remesurés sans les lecteurs du moteur (`utils::read.csv`, matrice passée à `run_engine()`), tous égaux au tableau :

| Triangle | σ_USP |
|---|---|
| trapèze | 0,04757970671 |
| trapèze privé de sa première année | 0,05167421864 |
| le même, colonne d'années gardée | 0,1206589266 |
| triangle carré | 0,04977646129 |
| triangle carré transposé | 0,07428244853 |

**Non vérifié** : le reste des tests unitaires ; l'état des tests au seul commit `e2fa8d80` ; un classeur produit par Excel avec de vraies cellules date.

## 4. Questions pour `actuary`

- **Q-1 (m-1)** : confirmer le refus des dates de fin d'année d'un classeur, des jours cumulés et des âges arrondis. Son avis du 26/12 disait « Je ne vois pas d'usage légitime écarté » sans examiner ces cas.
- **Q-2 (H-1)** : faut-il une règle pour une colonne d'années au titre non reconnu, et avec quel motif ?

## 5. Pour la session

- **À dire au mainteneur avec le visa** : m-1, m-2 et la décision sur H-1. Le tableau peut rester tel quel si ces points sont dits.
- **Documentation** : le commit moteur annonce déjà l'index et `sec:controles`. `docwriter` devra aussi y écrire les deux limites « sans en-tête, encore admis » et le fait qu'un trapèze transposé est refusé.
