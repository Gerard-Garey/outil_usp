# Tableau avant / après — triangle, refus d'une colonne en plus : total, primes, charge ultime… (issue #718)

## Ce qui change

Une colonne « Total », « Primes » ou « Ultime » laissée à côté d'un triangle était lue comme une année de développement de plus. Quand le triangle a plus d'années d'accident que de développement (trapèze), l'outil rendait un σ_USP faux.

**σ_USP faux jusqu'à quatre fois trop bas** dans ces essais : 0,06347 au lieu de 0,2547, avec « Total » à côté d'un triangle volatil (paragraphe 1). Le seul avertissement de lecture était celui des cellules sous la diagonale, qui n'en dit pas la cause.

**Ces fichiers sont maintenant refusés.** Une colonne est refusée si les quatre conditions sont réunies :

1. son titre est vide ou ne contient aucun chiffre ;
2. un autre titre au moins contient un chiffre ;
3. elle est remplie sur toutes les lignes, cinq au moins ;
4. une autre colonne au moins est remplie aussi sur toutes les lignes.

Raison : dans un triangle, seule la première année de développement est remplie sur toutes les lignes.

**La contrepartie, à regarder** : des triangles justes sont refusés aussi, quand des valeurs projetées y remplissent une seconde colonne et qu'une colonne pleine a un titre sans chiffre, comme « N » ou « ultime » (paragraphe 2). Il suffit de renommer cette colonne, comme le motif le dit, pour retrouver le même σ_USP au bit.

Certaines colonnes en plus ne sont pas reconnues et donnent encore un σ_USP faux (paragraphe 4). Hors ces deux cas, colonne en plus et contrepartie du paragraphe 2, les triangles essayés sont lus comme avant, avec le même résultat au bit (paragraphe 5).

**L'effet des autres corrections de la branche ne se mêle pas à celui-ci** : le moteur d'avant est celui de `main`, mais le tableau lu est identique avant et après pour chaque fichier (contrôlé). La nouvelle règle passe après celles des titres et de la colonne d'années (tableau de #718) : un fichier refusé par son motif ne l'était donc par aucune autre. Un seul fichier relève d'une autre règle, celui du paragraphe 1 bis.

## 1. Lus avec une valeur fausse avant, refusés après

| Fichier | Triangle lu avant | σ_USP avant | σ_USP sans la colonne en plus | Après | Colonnes citées par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze 8 × 6 du dépôt, « Total » en fin | 8 × 7 | 0,041706641 | 0,04757970671 | refusé | colonne 8 |
| classeur, même trapèze, « Total » en fin | 8 × 7 | 0,041706641 | 0,04757970671 | refusé | colonne 8 |
| trapèze 8 × 7, « Total » en fin | 8 × 8 | 0,04178902458 | 0,04670611595 | refusé | colonne 9 |
| trapèze 8 × 6 volatil, « Total » en fin | 8 × 7 | 0,06346500792 | 0,254672357 | refusé | colonne 8 |
| trapèze, « Primes » en fin | 8 × 7 | 0,04279143545 | 0,04757970671 | refusé | colonne 8 |
| trapèze, « Primes » juste après i | 8 × 7 | 0,06648772286 | 0,04757970671 | refusé | colonne 2 |
| trapèze, « Primes » avant i | 8 × 7 | 0,06648772286 | 0,04757970671 | refusé | colonne 1 |
| trapèze, « Provisions » au milieu | 8 × 7 | 0,08380608784 | 0,04757970671 | refusé | colonne 5 |
| trapèze, « Ultime » en fin (dernier cumul × 1,02) | 8 × 7 | 0,04735517485 | 0,04757970671 | refusé | colonne 8 |
| trapèze, colonne sans titre en fin (dernier cumul répété) | 8 × 7 | 0,04769571094 | 0,04757970671 | refusé | colonne 8 |
| classeur, trapèze, colonne sans titre en fin (dernier cumul répété) | 8 × 7 | 0,04769571094 | 0,04757970671 | refusé | colonne 8 |
| trapèze, « Total » puis « Primes » | 8 × 8 | 0,04842348655 | 0,04757970671 | refusé | colonnes 8 et 9 |
| trapèze, titres 0 à 5, « Total » en fin | 8 × 7 | 0,041706641 | 0,04757970671 | refusé | colonne 8 |
| trapèze sans colonne i, « Total » en fin | 8 × 7 | 0,041706641 | 0,04757970671 | refusé | colonne 7 |
| trapèze, titres N, N+1… N+5, « Total » en fin | 8 × 7 | 0,041706641 | 0,04757970671 | refusé | colonnes 2 et 8 |
| trapèze, colonne « annee » au lieu de i, années non consécutives (2015, puis 2017 à 2023) | 8 × 7 | 0,05888075869 | 0,04757970671 | refusé | colonne 1 |

- « N », première année de développement, est cité avec « Total » : son titre n'a pas de chiffre non plus. Seule la colonne en plus est à retirer.
- La colonne « annee » aux années non consécutives est refusée par cette nouvelle règle. Le tableau de #718 la donnait pour non reconnue ; ce n'est plus vrai quand un autre titre contient un chiffre.

## 1 bis. Refusé par une autre règle

| Fichier | Triangle lu avant | σ_USP avant | σ_USP sans la colonne en plus | Après | Colonnes citées par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze, colonne « annee » au lieu de i, 1 à 8, et « Total » en fin | 8 × 8 | 0,1224218093 | 0,04757970671 | refusé | colonne 1 |

Les années s'y suivent de 1 en 1 : le motif de la colonne d'années (tableau de #718) sort d'abord. Une fois cette colonne titrée « i », « Total » est refusé à son tour, comme à la première ligne du paragraphe 1.

## 2. Contrepartie : lus justement avant, refusés après

| Fichier | Triangle lu avant | σ_USP avant | σ_USP après, colonne renommée | Après | Colonnes citées par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze complété, titres N, N+1… N+5 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | colonne 2 |
| classeur, trapèze complété, titres N, N+1… N+5 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | colonne 2 |
| trapèze, seule la diagonale suivante projetée, titres N, N+1… N+5 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | colonne 2 |
| trapèze complété, titres j0… j4, ultime | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | colonne 7 |
| trapèze, seule la dernière colonne complétée, titres j0… j4, ultime | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | colonne 7 |
| triangle carré complété, titres N, N+1… N+7 | 8 × 8 | 0,04977646129 | 0,04977646129 | refusé | colonne 2 |
| triangle carré complété, titres j0… j6, ultime | 8 × 8 | 0,04977646129 | 0,04977646129 | refusé | colonne 9 |

Colonne renommée : « N » en « j0 » ; « ultime » en « j5 » (trapèze) ou « j7 » (triangle carré).

## 3. Déjà refusés : le motif seul change

| Fichier | Motif avant | Après, colonnes citées par le nouveau motif |
| --- | --- | --- |
| triangle carré, « Total » en fin | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | colonne 10 |
| classeur, triangle carré, « Total » en fin | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | colonne 10 |
| triangle carré, « Primes » juste après i | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | colonne 2 |

Le motif d'avant ne disait pas que la colonne en plus était la cause.

## 4. Limites : encore lus avec une valeur fausse

| Fichier | Triangle lu | σ_USP avant | σ_USP après | σ_USP sans la colonne en plus | Avertissement à la lecture |
| --- | --- | --- | --- | --- | --- |
| trapèze, « Total 2024 » en fin | 8 × 7 | 0,041706641 | 0,041706641 | 0,04757970671 | cellules sous la diagonale |
| trapèze, « Colonne8 » en fin (total) | 8 × 7 | 0,041706641 | 0,041706641 | 0,04757970671 | cellules sous la diagonale |
| trapèze, « annee1 » au lieu de i, 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,05890347502 | 0,04757970671 | cellules sous la diagonale |
| trapèze, « Total » avec une case vide | 8 × 7 | 0,041706641 | 0,041706641 | 0,04757970671 | cellules sous la diagonale |
| trapèze, « Ultime » rempli sur les deux premières lignes | 8 × 7 | 0,04735517485 | 0,04735517485 | 0,04757970671 | **aucun** |
| trapèze, titres a à f, sans chiffre, et « Total » | 8 × 7 | 0,041706641 | 0,041706641 | 0,04757970671 | cellules sous la diagonale |
| trapèze, titres a à f, sans chiffre, et « annee » non consécutive | 8 × 7 | 0,05888075869 | 0,05888075869 | 0,04757970671 | cellules sous la diagonale |

Trois causes : un titre avec chiffre, une colonne incomplète, ou aucun titre avec chiffre dans tout le fichier.

## 5. Triangles sains

| Fichier | Triangle | σ_USP avant | σ_USP après | Tableau, résultat et avertissements identiques |
| --- | --- | --- | --- | --- |
| `tests/donnees/triangle_mw.csv` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `tests/donnees/triangle_mw_trapeze.csv` | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| `tests/donnees/triangle_mw_volatil.csv` | 8 × 8 | 2,290520834 | 2,290520834 | oui |
| `tri_x13.csv` (revue du 29/11/2026) | 8 × 8 | 0,04965420115 | 0,04965420115 | oui |
| `tri_x16.csv` (revue du 29/11/2026) | 8 × 8 | 0,04957913013 | 0,04957913013 | oui |
| `trapeze_degenere.csv` (revue du 26/12/2026) | 8 × 6 | 0,04822962404 | 0,04822962404 | oui |
| export CSV du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export CSV du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze 8 × 7, sans colonne en plus | 8 × 7 | 0,04670611595 | 0,04670611595 | oui |
| trapèze 8 × 6 volatil, sans colonne en plus | 8 × 6 | 0,254672357 | 0,254672357 | oui |
| trapèze sans colonne i | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 0 à 5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres N, N+1… N+5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| classeur, trapèze, titres N, N+1… N+5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| triangle carré, titres N, N+1… N+7 | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| trapèze, titres j0… j4, ultime | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 0 à 4, ultime | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres a à f, sans chiffre | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, un titre vide au milieu | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze sans colonne i, premier titre vide | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze complété, titres j0 à j5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze complété, titres a à f, sans chiffre | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, seule la diagonale suivante projetée, titres j0 à j5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, seule la dernière colonne complétée, titres j0 à j5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| triangle carré complété, titres j0 à j7 | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| trapèze complété, « N » renommé « j0 » | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, seule la diagonale suivante projetée, « N » renommé « j0 » | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| triangle carré complété, « N » renommé « j0 » | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |

Classeurs de triangle du corpus (`tests/donnees/classeurs/`) : 7 lus, dont 5 acceptés et 2 refusés, avant comme après ; tableau et interprétation identiques, sans calcul.

## 6. Texte complet du motif

Colonne(s) 8 du fichier : une valeur sur toutes les lignes, sous un en-tete vide ou sans chiffre, alors que d'autres en-tetes portent un chiffre. Dans un triangle, seule la premiere annee de developpement est renseignee sur toutes les lignes. Si une de ces colonnes porte autre chose qu'une annee de developpement (total, primes, charge ultime, annees...), la retirer. Si elle porte bien les cumuls d'une annee de developpement, lui donner un en-tete avec son numero, par exemple j0 pour la premiere.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| lus faux avant : refusés par la nouvelle règle, colonnes citées exactes | 16 / 16 attendus | tenu |
| lu faux avant : refusé par la règle de la colonne d'années | 1 / 1 attendus | tenu |
| lus justement avant : refusés, même σ_USP au bit une fois la colonne renommée | 7 / 7 attendus | tenu |
| déjà refusés : motif nouveau | 3 / 3 attendus | tenu |
| limites : encore lus faux, résultat et avertissements identiques au bit | 7 / 7 attendus | tenu |
| triangles sains : tableau, résultat et avertissements identiques au bit | 30 / 30 attendus | tenu |
| dont triangles sains à σ_USP rendu | 30 / 30 attendus | tenu |
| classeurs de triangle du corpus : tableau et interprétation identiques au bit | 7 / 7 attendus | tenu |
| dont classeurs acceptés | 5 / 5 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 6 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 14 | oui |
| Motifs de jugement couverts par un cas négatif | 13 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier non lu après | lecture refusee apres | oui |
| fichier non lu avant | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| une cellule lue autrement | tableaux lus differents | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| avertissement perdu après | avertissements de lecture differents | oui |
| fichier à refuser, lu après comme avant | motif ou colonnes cites inattendus | oui |
| refus citant une autre colonne | motif ou colonnes cites inattendus | oui |
| refus au motif de l'autre règle | motif ou colonnes cites inattendus | oui |
| lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| avertissement d'avant absent | avertissement de la diagonale absent avant | oui |
| refus venu de la lecture du fichier (autre issue) | tableau non lu ou lu autrement : effet d'une autre issue mele | oui |
| référence sans σ_USP | fichier de reference sans sigma_USP | oui |
| fichier juste déclaré limite | sigma_USP absent ou juste : n'est pas une limite ; avertissement autre que declare | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-30 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 718-colonne-en-plus --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-718-colonne-en-plus.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `77ad0b9fa0117ac2f98664376a578135` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `1827789c00143c14039db007f785b534` |
| HEAD à l'exécution | `50ff728e92a797dc7c42845729548a3ed5c63613 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 97 s |

CONTROLES OK
