# Tableau avant / après — lecture d'un CSV, refus d'un fichier dont les lignes ne se lisent pas une à une (issue #717)

## Ce qui change

Un fichier CSV dont les lignes ne se lisent pas une à une est refusé, par un motif propre : octet nul, nombre impair de guillemets, cellule étendue sur plusieurs lignes, ligne plus longue ou plus courte que la première. Avant, une partie de ces fichiers était lue avec des années perdues, ajoutées ou fausses, sans message (paragraphe 1).

**Deux points à regarder** : des fichiers lus justement jusqu'ici sont refusés aussi (paragraphe 2) ; un fichier lu faux est maintenant lu juste (paragraphe 4).

Les fichiers sains sont lus comme avant et donnent le même résultat au bit : σ_USP, p-values et verdicts (paragraphe 5).

## 1. Lus avec une valeur fausse avant, refusés après

| Fichier | Voie | T avant | σ_USP avant | σ_USP sans la faute | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- | --- |
| note `5" tuyau`, ligne 6 | application, README | 5 | 0,08881703045 | 0,1114524114 | refusé | Fichier CSV illisible : nombre impair de guillemets doubles (ligne(s) 6 du fichier) |
| notes `5"` et `6"`, lignes 3 et 6, sans colonne t | application, README | 5 | 0,112754271 | 0,1114524114 | refusé | Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 3 du fichier |
| notes `5"` et `6"`, lignes 7 et 9 | application, README | 6 | 0,1002862956 | 0,1114524114 | refusé | Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 7 du fichier |
| octet nul dans `118.41`, ligne 6 | application, README | 8 | 0,1115475658 | 0,1114524114 | refusé | Fichier CSV illisible : octet nul (octet 79 du fichier) |
| xt absent de la ligne 8, colonne en plus : ligne plus courte | application, README | 8 | 0,1115013078 | 0,1114524114 | refusé | Fichier CSV illisible : la ligne 1 du fichier compte 3 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 8 : 2) |
| vecteurs, virgule décimale dès la ligne 7 | `usp_charger()` | 11 | 0,2288612481 | 0,1110552323 | refusé | Lecture de x18.csv : Fichier CSV illisible : la ligne 1 du fichier compte 1 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 7 : 2, 8 : 2, 9 : 2) |

## 2. Lus justement avant, refusés après

La règle ne distingue pas ces fichiers de ceux du paragraphe 1 : une ligne plus courte peut avoir perdu une valeur du milieu, et deux guillemets isolés ont la forme d'une note de deux lignes.

| Fichier | Voie | T avant | σ_USP avant | σ_USP sans la faute | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- | --- |
| note de deux lignes, ligne 5 | application, README | 8 | 0,1114524114 | 0,1114524114 | refusé | Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 5 du fichier |
| titre de colonne sur deux lignes | application, README | 8 | 0,1114524114 | 0,1114524114 | refusé | Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 1 du fichier |
| note omise avec sa virgule, ligne 8 | application, README | 8 | 0,1114524114 | 0,1114524114 | refusé | Fichier CSV illisible : la ligne 1 du fichier compte 4 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 8 : 3) |
| triangle sans les virgules de fin de ligne | application, README | 8 × 8 | 0,04977646129 | 0,04977646129 | refusé | Fichier CSV illisible : la ligne 1 du fichier compte 9 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 3 : 8, 4 : 7, 5 : 6, 6 : 5, 7 : 4 et 2 autre(s)) |
| vecteurs, virgule en trop à la dernière ligne | `usp_charger()` | 8 | 0,1114524114 | 0,1114524114 | refusé | Lecture de x23.csv : Fichier CSV illisible : la ligne 1 du fichier compte 1 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 9 : 2) |

## 3. Déjà refusés : le motif seul change

Motif avant, le même pour tous : illisible comme tableau (fichier vide, binaire ou mal structure) : verifier l'encodage, le separateur (virgule attendue) et qu'aucune ligne n'a plus de valeurs que la ligne d'en-tete.

| Fichier | Motif après (début) |
| --- | --- |
| virgule décimale, ligne 7 | Fichier CSV illisible : la ligne 1 du fichier compte 3 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 7 : 4) |
| séparateur « ; », virgule décimale | Fichier CSV illisible : la ligne 1 du fichier compte 1 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 2 : 3, 3 : 3, 4 : 3, 5 : 3, 6 : 3 et 3 autre(s)) |
| ligne 1 vide | Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus |
| texte Unicode (UTF-16) | Fichier CSV illisible : octet nul (octet 4 du fichier) |

## 4. Lu faux avant, juste après

| Fichier | Voie | T avant | σ_USP avant | σ_USP sans la faute | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- | --- |
| vecteurs en ligne sous leurs années, six lignes de blancs au-dessus | `usp_charger()` | 16 | 0,08661952921 | 0,1114524114 | 0,1114524114 (T = 8) | — |

Avant, `read.csv()` comptait les colonnes sur les cinq premières lignes, de blancs : les années et les valeurs étaient lues bout à bout.

## 5. Fichiers sains

| Fichier | Voie | T avant | σ_USP avant | T après | σ_USP après | Tableau lu identique | Résultat identique |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tests/donnees/donnees_ln.csv` | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| `tests/donnees/donnees_ln_interieur.csv` | application, README | 8 | 0,08713086786 | 8 | 0,08713086786 | oui | oui |
| `tests/donnees/triangle_mw.csv` | application, README | 8 × 8 | 0,04977646129 | 8 × 8 | 0,04977646129 | oui | oui |
| `tests/donnees/triangle_mw_trapeze.csv` | application, README | 8 × 6 | 0,04757970671 | 8 × 6 | 0,04757970671 | oui | oui |
| `tests/donnees/triangle_mw_volatil.csv` | application, README | 8 × 8 | 2,290520834 | 8 × 8 | 2,290520834 | oui | oui |
| `series_10.csv` (revue du 29/11/2026) | application, README | 10 | 0,1028154411 | 10 | 0,1028154411 | oui | oui |
| `tri_x13.csv` (revue du 29/11/2026) | application, README | 8 × 8 | 0,04965420115 | 8 × 8 | 0,04965420115 | oui | oui |
| `tri_x16.csv` (revue du 29/11/2026) | application, README | 8 × 8 | 0,04957913013 | 8 × 8 | 0,04957913013 | oui | oui |
| `trapeze_degenere.csv` (revue du 26/12/2026) | application, README | 8 × 6 | 0,04822962404 | 8 × 6 | 0,04822962404 | oui | oui |
| export des séries, 17 chiffres | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| export du triangle | application, README | 8 × 8 | 0,04977646129 | 8 × 8 | 0,04977646129 | oui | oui |
| export du trapèze | application, README | 8 × 6 | 0,04757970671 | 8 × 6 | 0,04757970671 | oui | oui |
| export d'une note à guillemets et virgules | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| export de la table des tests | application, README | — | lu (table, sans calcul) | — | lu (table, sans calcul) | oui | oui |
| export de la calibration | application, README | — | lu (table, sans calcul) | — | lu (table, sans calcul) | oui | oui |
| fins de ligne CRLF | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| fins de ligne CR | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| sans fin de ligne finale | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| marque UTF-8 en tête (BOM) | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| en-tête « année » en Windows-1252 | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| lignes vides et ligne de blancs en fin de fichier | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| colonne de fin vide, sans en-tête | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| colonne nommée en plus | application, README | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| ligne vide au milieu (refusée par `engine_lire_donnees_csv()`, avant comme après) | application, README | — | refusé | — | refusé | oui | oui |
| vecteurs en colonne, avec en-tête | `usp_charger()` | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| vecteurs en ligne | `usp_charger()` | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| vecteurs, séparateur « ; », virgule décimale | `usp_charger()` | 8 | 0,1114524114 | 8 | 0,1114524114 | oui | oui |
| vecteurs, mêmes valeurs, point décimal | `usp_charger()` | 8 | 0,1110552323 | 8 | 0,1110552323 | oui | oui |

## 6. Textes complets des motifs

**note `5" tuyau`, ligne 6**

Fichier CSV illisible : nombre impair de guillemets doubles (ligne(s) 6 du fichier) ; un guillemet isole, par exemple le signe des pouces dans une note, ferait lire les lignes suivantes comme une seule cellule. Retirer ce guillemet, ou enregistrer le tableau en classeur .xlsx.

**notes `5"` et `6"`, lignes 3 et 6, sans colonne t**

Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes, a partir de la ligne 3 du fichier ; des annees pourraient etre perdues. S'il s'agit d'un guillemet isole, par exemple le signe des pouces dans une note, le retirer ; une note de deux lignes n'est pas admise dans un CSV : la mettre sur une seule ligne, ou enregistrer le tableau en classeur .xlsx.

**octet nul dans `118.41`, ligne 6**

Fichier CSV illisible : octet nul (octet 79 du fichier) ; le fichier n'est pas du texte simple (classeur renomme en .csv, export "texte Unicode") ou il est altere, et une valeur pourrait etre tronquee. Enregistrer de nouveau le tableau depuis un tableur, en CSV ou en classeur .xlsx.

**xt absent de la ligne 8, colonne en plus : ligne plus courte**

Fichier CSV illisible : la ligne 1 du fichier compte 3 valeur(s), mais d'autres lignes en comptent un nombre different (ligne(s) 8 : 2) ; une valeur pourrait etre coupee en deux ou lue dans la mauvaise colonne. Separateur attendu : "," ; verifier que les nombres ne le portent pas (separateur decimal ou de milliers), et qu'aucun separateur ne manque ou n'est en trop, ou enregistrer le tableau en classeur .xlsx.

**ligne 1 vide**

Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus ; supprimer la ou les lignes vides au-dessus de l'en-tete.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| fichiers sains : tableau lu et résultat identiques au bit | 28 / 28 attendus | tenu |
| dont fichiers sains à σ_USP rendu | 25 / 25 attendus | tenu |
| fichiers fautifs, lus faux avant : refusés | 6 / 6 attendus | tenu |
| fichiers fautifs, lus justement avant : refusés | 5 / 5 attendus | tenu |
| fichiers fautifs, déjà refusés : refusés | 4 / 4 attendus | tenu |
| fichier lu faux avant, juste après | 1 / 1 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 3 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 13 | oui |
| Motifs de jugement couverts par un cas négatif | 12 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier fautif jugé comme sain | lecture refusee apres | oui |
| refus d'avant jugé comme sain | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| résultats réduits à leur σ_USP | tableau ou resultat presque vide | oui |
| une cellule lue autrement | tableaux lus differents | oui |
| une p-value décalée de deux écarts machine | resultats ou motifs differents | oui |
| fichier fautif lu après comme avant | lu apres | oui |
| lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| refus rendu par une erreur ordinaire | refus sans la classe usp_refus_lecture | oui |
| refus au motif d'une autre faute | motif de refus inattendu | oui |
| référence sans σ_USP | fichier sans la faute sans sigma_USP | oui |
| correction : essai d'avant des deux côtés | sigma_USP d'apres faux | oui |
| correction : essai d'après des deux côtés | sigma_USP d'avant absent ou deja juste | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-29 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 717 --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-717.md` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `25d9e5802edd8c14ddb1ebf8120b0706` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `869d79226e8d592598250e8ed5c51797` |
| HEAD à l'exécution | `a3d7f5c2018d88f8b867fe9a156c9213467c9008 (arbre de travail modifié) (script non suivi)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, segment II-1, données brutes ; triangles : réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 50 s |

CONTROLES OK
