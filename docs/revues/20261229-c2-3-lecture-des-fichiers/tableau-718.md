# Tableau avant / après — triangle, refus d'un fichier sans ligne d'en-tête (issue #718)

## Ce qui change

La ligne 1 d'un triangle est toujours lue comme l'en-tête. Sans en-tête, un triangle à plus d'années d'accident que de développement (trapèze) perdait donc sa première année d'accident, sans qu'aucun message en dise la cause (paragraphe 1 ; avec la colonne d'années, seul l'avertissement des cellules sous la diagonale était émis) ; un triangle carré était déjà refusé (paragraphe 3). Le trapèze est maintenant refusé aussi : si tous les titres des années de développement sont des nombres, leur pas doit être constant et strictement positif.

Autre erreur corrigée : seule une colonne titrée « i » est reconnue comme la colonne des années d'accident. Sous un autre titre, ou sans titre, un trapèze était lu avec ces années pour montants, et rendait un σ_USP faux avec le seul avertissement des cellules sous la diagonale (paragraphe 1 bis). Une colonne au titre vide ou sans chiffre, qui porte sur toutes les lignes, cinq au moins, des entiers se suivant de 1 en 1, est maintenant refusée.

**Un point à regarder** : des triangles complets et bien rangés sont refusés aussi (paragraphe 2). Les uns ont des titres mal saisis ; les autres ont des titres justes, mais dont le pas n'est pas constant (jours cumulés, dates de fin d'année lues en numéros de série ; un âge arrondi, 0,33, 0,67, 1, le serait de même), ou des montants qui se suivent de 1 en 1 sous un titre sans chiffre. Le motif dit quoi corriger.

Des titres en millésimes (1900 à 2100) sont admis, avec un avertissement (paragraphe 4). Les autres triangles sont lus comme avant et donnent le même résultat au bit (paragraphe 5).

**L'effet de #717 ne se mêle pas à celui-ci** : le moteur d'avant est celui de `main`, sans #717, mais le tableau lu est identique avant et après pour chaque fichier (contrôlé). Seule son interprétation change.

## 1. Lus avec une valeur fausse avant, refusés après

| Fichier | Triangle lu avant | σ_USP avant | σ_USP, en-têtes corrects | Après | En-têtes cités par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze sans en-tête ni colonne i | 7 × 6 | 0,05167421864 | 0,04757970671 | refusé | 300, 962.71, 1564.43, 2025.44, 2296.1 et 1 autre(s) |
| trapèze sans en-tête, colonne d'années gardée | 7 × 7 | 0,1206589266 | 0,04757970671 | refusé | 1, 300, 962.71, 1564.43, 2025.44 et 2 autre(s) |
| classeur, trapèze sans en-tête ni colonne i | 7 × 6 | 0,05167421864 | 0,04757970671 | refusé | 300, 962.71, 1564.43, 2025.44, 2296.1 et 1 autre(s) |

## 1 bis. Colonne d'années sous un autre titre que « i » : lus avec une valeur fausse avant, refusés après

| Fichier | Triangle lu avant | σ_USP avant | σ_USP, en-têtes corrects | Après | Colonne citée par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze, colonne « annee », 1 à 8 | 8 × 7 | 0,1764184191 | 0,04757970671 | refusé | Colonne 1, valeurs 1 à 8 |
| trapèze, colonne d'années sans titre, 1 à 8 | 8 × 7 | 0,1764184191 | 0,04757970671 | refusé | Colonne 1, valeurs 1 à 8 |
| trapèze, colonne « annee », 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,04757970671 | refusé | Colonne 1, valeurs 2017 à 2024 |
| trapèze, colonne d'années sans titre, 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,04757970671 | refusé | Colonne 1, valeurs 2017 à 2024 |
| trapèze, colonne i puis « annee », 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,04757970671 | refusé | Colonne 2, valeurs 2017 à 2024 |
| trapèze, « annee » en dernière colonne, 2017 à 2024 | 8 × 7 | 0,05679360814 | 0,04757970671 | refusé | Colonne 7, valeurs 2017 à 2024 |
| classeur, trapèze, colonne « annee », 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,04757970671 | refusé | Colonne 1, valeurs 2017 à 2024 |
| classeur, trapèze, colonne d'années sans titre, 2017 à 2024 | 8 × 7 | 0,05890347502 | 0,04757970671 | refusé | Colonne 1, valeurs 2017 à 2024 |

La faute demeure, avec un σ_USP faux, sous un en-tête avec chiffre (« annee1 ») ou avec des années non consécutives : ces colonnes ne sont pas reconnues.

## 2. Lus justement avant, refusés après

| Fichier | Triangle lu avant | σ_USP avant | σ_USP, en-têtes corrects | Après | En-têtes ou colonne cités par le motif |
| --- | --- | --- | --- | --- | --- |
| trapèze complet, titres décroissants 5 à 0 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | 5, 4, 3, 2, 1 et 1 autre(s) |
| trapèze complet, titre répété (0, 1, 1, 2, 3, 4) | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | 0, 1, 1, 2, 3 et 1 autre(s) |
| trapèze complet, titres tous égaux à 500 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | 500, 500, 500, 500, 500 et 1 autre(s) |
| trapèze complet, titres en jours cumulés 365, 730, 1095, 1461, 1826, 2191 | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | 365, 730, 1095, 1461, 1826 et 1 autre(s) |
| triangle carré complet, titres en jours cumulés 365, 730, 1095, 1461… 2922 | 8 × 8 | 0,04977646129 | 0,04977646129 | refusé | 365, 730, 1095, 1461, 1826 et 3 autre(s) |
| classeur, trapèze complet, titres en dates de fin d'année (numéros de série 43100, 43465…) | 8 × 6 | 0,04757970671 | 0,04757970671 | refusé | 43100, 43465, 43830, 44196, 44561 et 1 autre(s) |
| trapèze, montants 10 à 17 sous « dev » | 8 × 6 | 0,06161557308 | 0,06161557308 | refusé | Colonne 2, valeurs 10 à 17 |

## 3. Déjà refusés

| Fichier | Motif avant | Motif après |
| --- | --- | --- |
| trapèze, colonne de l'année 2 omise, titres 0, 1, 3, 4, 5 | Cellule observee manquante : annee d'accident i = 3, annee de developpement j = 4. Cellule observee manquante : annee d'accident i = 4, annee de developpement j = 3. Cellule observee manquante : annee d'accident i = 5, annee de developpement j = 2. | motif des en-têtes (0, 1, 3, 4, 5) |
| triangle carré, colonne « annee », 1 à 8 | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | motif de la colonne d'années (Colonne 1, valeurs 1 à 8) |
| triangle carré, colonne « annee », 2017 à 2024 | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | motif de la colonne d'années (Colonne 1, valeurs 2017 à 2024) |
| trapèze **transposé**, titres 2017 à 2024 | D(2)(e) : le nombre d'annees d'accident ne peut etre inferieur au nombre d'annees de developpement. | inchangé |
| triangle carré sans en-tête ni colonne i | Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 8, d'en-tete(s) 2766.61) : annee de developpement sans valeur ; la renseigner ou retirer la colonne. | inchangé |
| triangle carré sans en-tête, colonne d'années gardée | Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 9, d'en-tete(s) 2766.61) : annee de developpement sans valeur ; la renseigner ou retirer la colonne. | inchangé |

## 4. Titres en millésimes : avertissement ajouté, résultat inchangé

| Fichier | Triangle | σ_USP avant | σ_USP après | σ_USP du triangle droit |
| --- | --- | --- | --- | --- |
| triangle, titres 2017 à 2024 | 8 × 8 | 0,04977646129 | 0,04977646129 | 0,04977646129 |
| triangle **transposé**, titres 2017 à 2024 | 8 × 8 | 0,07428244853 | 0,07428244853 | 0,04977646129 |
| classeur, triangle, titres 2017 à 2024 (cellules nombre) | 8 × 8 | 0,04977646129 | 0,04977646129 | 0,04977646129 |

Avertissement ajouté : Colonnes titrees par des millesimes : elles sont lues comme annees de developpement ; verifier que le triangle n'est pas transpose.

Un triangle carré transposé n'est pas reconnu : rien ne le distingue d'un triangle droit. Un trapèze transposé est refusé, avant comme après (paragraphe 3).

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
| trapèze, titres 0 à 5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 1 à 6 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 12, 24… 72 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 0,5 ; 1,5… 5,5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, titres 0 à 4 puis « 5+ » | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze sans colonne i, titres 0 à 5 | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| classeur, trapèze, titres 0,5 ; 1,5… 5,5 (cellules nombre) | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| trapèze, montants 10 à 17 sous « j0 » | 8 × 6 | 0,06161557308 | 0,06161557308 | oui |

Classeurs de triangle du corpus (`tests/donnees/classeurs/`) : 7 lus, dont 5 acceptés et 2 refusés, avant comme après ; tableau et interprétation identiques, sans calcul.

## 6. Texte complet des motifs

**En-têtes**

En-tetes des annees de developpement (300, 962.71, 1564.43, 2025.44, 2296.1 et 1 autre(s)) : ces nombres ne forment pas une suite strictement croissante a pas constant. La ligne 1 est toujours lue comme l'en-tete. Si elle porte des montants, ajouter une ligne d'en-tete au-dessus, par exemple i, j0, j1, j2, ... (sans i si le fichier n'a pas de colonne d'annees d'accident). Sinon, verifier que les colonnes sont dans l'ordre et qu'aucune ne manque ni n'est en double, puis corriger les en-tetes, par exemple 0, 1, 2, ... ou 12, 24, 36, ...

**Colonne d'années**

Colonne 1 du fichier : des entiers qui se suivent, de 1 a 8, sur toutes les lignes, sous un en-tete vide ou sans chiffre. Cette colonne semble porter des annees, non des montants. Si ce sont les annees d'accident, lui donner l'en-tete i, ou la retirer si le fichier a deja une colonne i. Si ce sont les annees de developpement, le triangle est transpose : le fournir avec une ligne par annee d'accident. Si ce sont des montants, lui donner un en-tete d'annee de developpement, par exemple j0 pour la premiere.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| triangles sains : tableau, résultat et avertissements identiques au bit | 18 / 18 attendus | tenu |
| dont triangles sains à σ_USP rendu | 18 / 18 attendus | tenu |
| classeurs de triangle du corpus : tableau et interprétation identiques au bit | 7 / 7 attendus | tenu |
| dont classeurs acceptés | 5 / 5 attendus | tenu |
| titres en millésimes : résultat identique, avertissement ajouté | 3 / 3 attendus | tenu |
| lus faux avant, sans en-tête : refusés, tableau lu identique | 3 / 3 attendus | tenu |
| lus faux avant, colonne d'années : refusés, tableau lu identique | 8 / 8 attendus | tenu |
| lus justement avant : refusés, tableau lu identique | 7 / 7 attendus | tenu |
| déjà refusés : motif nouveau, tableau lu identique | 3 / 3 attendus | tenu |
| déjà refusés : tableau et motif inchangés | 3 / 3 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 4 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 12 | oui |
| Motifs de jugement couverts par un cas négatif | 10 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier non lu après | lecture refusee apres ; avertissements de lecture autres qu'attendus | oui |
| fichier non lu avant | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| une cellule lue autrement | tableaux lus differents | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| millésimes jugés sans avertissement attendu | avertissements de lecture autres qu'attendus | oui |
| avertissement attendu sur des titres j0, j1… | avertissements de lecture autres qu'attendus | oui |
| refus : essai d'avant des deux côtés | motif de refus inattendu | oui |
| refus au motif de l'autre règle | motif de refus inattendu | oui |
| refus : lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| refus venu de la lecture du fichier (#717) | tableau non lu ou lu autrement : effet de #717 mele | oui |
| référence sans σ_USP | fichier sans la faute sans sigma_USP | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-29 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 718 --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-718.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `cbf6a3c55fb76b3e0df651e8a5d78194` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `19947012dbd1fde93cee1439c31c3a92` |
| HEAD à l'exécution | `520a65f2f7af61ae67089e551dffff595fcdbcf2 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 2 ; 120 s |

CONTROLES OK
