# Tableau avant / après — classeur altéré, somme de contrôle et taille des parties lues (issue #719)

## Ce qui change

Un classeur `.xlsx` est une archive ZIP, qui porte la taille et une somme de contrôle (CRC-32) de chacune de ses parties. Le moteur ne les vérifiait pas : un fichier abîmé pouvait être lu avec une valeur changée, sans message (paragraphe 1). Elles sont maintenant vérifiées pour chaque partie lue, et un écart fait refuser le classeur. Une archive qui porte deux fois la même partie est refusée aussi.

**Un point à regarder** : un classeur dont les valeurs sont intactes, mais dont l'archive est fausse ou ambiguë, est refusé aussi (paragraphe 2). Aucun des 38 classeurs du dépôt ni aucun export de l'outil n'est dans ce cas (paragraphes 4 et 5).

Les effets de #717 (lecture d'un CSV) et de #718 (titres d'un triangle) ne se mêlent pas à celui-ci : tous les fichiers essayés sont des classeurs, et chaque refus nouveau est rendu à la lecture, par un motif propre à #719 (contrôlé).

## 1. Lus avec une valeur fausse avant, refusés après

| Fichier | T avant | σ_USP avant | σ_USP sans la faute | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- |
| feuille, un octet : 104,2 devenu 904,2 | 8 | 0,4756915273 | 0,1114524114 | refusé | Classeur illisible : la partie xl/worksheets/sheet1.xml n'a pas la somme de controle (CRC-32) inscrite dans l'archive |
| feuille compressée, un seul bit changé | 8 | 0,1610479378 | 0,1114524114 | refusé | Classeur illisible : la partie xl/worksheets/sheet1.xml n'a pas la somme de controle (CRC-32) inscrite dans l'archive |
| table des textes, deux octets : titres xt et yt échangés | 8 | 0,1764544949 | 0,1114524114 | refusé | Classeur illisible : la partie xl/sharedStrings.xml n'a pas la somme de controle (CRC-32) inscrite dans l'archive |
| feuille présente deux fois, la seconde fausse | 8 | 0,4756915273 | 0,1114524114 | refusé | Classeur illisible : l'archive contient deux fois la partie xl/worksheets/sheet1.xml (meme nom, a la casse pres) |

Essai complet : chacun des 2952 bits du flux compressé de la feuille de l'export des séries, changé seul.

| Lecture | Avant | Après |
| --- | --- | --- |
| tableau juste | 326 | 10 |
| **tableau faux, accepté par l'outil sans message** | 93 | 0 |
| tableau faux, refusé ensuite | 22 | 0 |
| classeur refusé à la lecture | 2511 | 2942 |

316 altérations sans effet sur les valeurs, lues justement avant, sont donc refusées aussi : le contenu extrait n'est plus celui que l'archive décrit.

## 2. Lus justement avant, refusés après

| Fichier | T avant | σ_USP avant | σ_USP sans la faute | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- |
| somme inscrite fausse, contenu sain | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur illisible : la partie xl/worksheets/sheet1.xml n'a pas la somme de controle (CRC-32) inscrite dans l'archive |
| taille inscrite trop grande d'un octet, contenu sain | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur illisible : la partie xl/worksheets/sheet1.xml compte 1057 octet(s), et non 1058 comme l'archive l'indique |
| deux parties `sheet1.xml` et `Sheet1.xml`, la seconde fausse | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur illisible : l'archive contient deux fois la partie xl/worksheets/sheet1.xml (meme nom, a la casse pres) |
| partie non lue présente deux fois | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur illisible : l'archive contient deux fois la partie docprops/ap1.xml (meme nom, a la casse pres) |

Deux noms qui ne diffèrent que par la casse : sous Linux, deux fichiers distincts, et la bonne feuille était lue ; sous Windows, qui les confond, la seconde l'emporterait (raisonnement, non mesuré).

## 3. Déjà refusés : le motif seul change

| Fichier | Motif avant | Motif après (début) |
| --- | --- | --- |
| fichier coupé à la moitié | Classeur illisible : aucune feuille trouvee. | Classeur illisible : la fin de l'archive manque |
| répertoire de l'archive, un octet | Classeur illisible : aucune feuille trouvee. | Classeur illisible : le repertoire de l'archive ne se lit pas en entier |

## 4. Exports de l'outil et formes d'archive légitimes

| Fichier | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| export Excel des séries | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel des séries, 17 chiffres | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| archive sans compression | 8 | 0,1114524114 | 0,1114524114 | oui |
| archive écrite au fil de l'eau (somme et taille après chaque partie) | 8 | 0,1114524114 | 0,1114524114 | oui |
| archive au format ZIP64 | 8 | 0,1114524114 | 0,1114524114 | oui |
| archive avec commentaire | 8 | 0,1114524114 | 0,1114524114 | oui |
| octet changé dans les styles, partie non lue | 8 | 0,1114524114 | 0,1114524114 | oui |

La dernière ligne montre la portée du contrôle : une altération d'une partie que l'outil ne lit pas n'est pas cherchée.

## 5. Classeurs du dépôt (`tests/donnees/classeurs/`)

| Fichier | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| `blancs-sans-lxml/ligne_finale_note_blanche.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_bordee_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_chaine_vide.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_tab.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_trois_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs-sans-lxml/note_un_blanc.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs/ligne_finale_note_blanche.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs/note_chaine_vide.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs/note_tab.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs/note_trois_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `blancs/note_un_blanc.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `entete/openpyxl_entete_lu_blanc.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/openpyxl_series_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/openpyxl_series_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/openpyxl_triangle_temoin.xlsx` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `poste-windows/pandas-openpyxl_series_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/pandas-openpyxl_series_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/pandas-openpyxl_triangle_temoin.xlsx` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `poste-windows/pandas-xlsxwriter_series_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/pandas-xlsxwriter_series_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/pandas-xlsxwriter_triangle_temoin.xlsx` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `poste-windows/xlsxwriter-constant_memory_series_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/xlsxwriter-constant_memory_series_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/xlsxwriter-constant_memory_triangle_temoin.xlsx` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `poste-windows/xlsxwriter-defaut_series_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/xlsxwriter-defaut_series_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `poste-windows/xlsxwriter-defaut_triangle_temoin.xlsx` | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| `synthetiques/openpyxl_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/openpyxl_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/pandas_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/pandas_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/xlsxwriter_constant_memory_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/xlsxwriter_constant_memory_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/xlsxwriter_defaut_blancs.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `synthetiques/xlsxwriter_defaut_temoin.xlsx` | 8 | 0,1114524114 | 0,1114524114 | oui |
| `triangle/openpyxl_triangle_note_blancs.xlsx` | — | refusé | refusé | oui |
| `triangle/openpyxl_triangle_note_temoin.xlsx` | — | refusé | refusé | oui |

Les 2 classeurs refusés le sont avant comme après, au même motif.

## 6. Textes complets des motifs

**feuille, un octet : 104,2 devenu 904,2**

Classeur illisible : la partie xl/worksheets/sheet1.xml n'a pas la somme de controle (CRC-32) inscrite dans l'archive ; le fichier est incomplet ou altere (copie ou telechargement interrompu, par exemple), et une valeur pourrait etre fausse ou manquante. Reprendre une copie intacte du fichier ; ne pas enregistrer de nouveau celui-ci sans verifier chaque valeur.

**feuille présente deux fois, la seconde fausse**

Classeur illisible : l'archive contient deux fois la partie xl/worksheets/sheet1.xml (meme nom, a la casse pres) ; rien ne dit laquelle porte les bonnes valeurs. Enregistrer de nouveau le classeur depuis un tableur, puis verifier les valeurs.

## 7. Durée

| Mesure (médiane) | Avant | Après |
| --- | --- | --- |
| lecture du plus gros classeur du dépôt, `poste-windows/pandas-xlsxwriter_triangle_temoin.xlsx` (5732 octets), 21 fois | 25 ms | 34 ms |
| somme de contrôle de 1 Mo décompressé, 5 fois | — | 103 ms |

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| classeurs du corpus : tableau, résultat et motif identiques au bit | 38 / 38 attendus | tenu |
| dont classeurs à σ_USP rendu | 36 / 36 attendus | tenu |
| exports de l'outil et formes d'archive légitimes : identiques au bit, σ_USP rendu | 9 / 9 attendus | tenu |
| lus faux avant : refusés après | 4 / 4 attendus | tenu |
| lus justement avant : refusés après | 4 / 4 attendus | tenu |
| déjà refusés : refusés après | 2 / 2 attendus | tenu |
| bits du flux compressé de la feuille changés un à un | 2952 / 2952 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 3 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 14 | oui |
| Motifs de jugement couverts par un cas négatif | 14 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier refusé après, jugé comme sain | lecture refusee apres | oui |
| refus d'avant jugé comme sain | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| une cellule lue autrement | tableaux lus differents | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| fichier à refuser, lu après comme avant | lu apres | oui |
| lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| refus rendu par une erreur ordinaire | refus sans la classe usp_refus_lecture | oui |
| refus au motif d'une autre faute | motif de refus inattendu | oui |
| référence sans σ_USP | fichier sans la faute sans sigma_USP | oui |
| bits : états d'avant des deux côtés | contenu altere lu apres | oui |
| bits : un refus sans motif propre | refus sans motif apres | oui |
| bits : états d'après des deux côtés | aucune lecture fausse avant | oui |
| bits : un état manquant | etats de lecture absents | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-29 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 719 --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-719.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `c78f9223b0dd6fbc1193280cae981c3e` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `e995635796682518aa11554c778db3af` |
| HEAD à l'exécution | `6a727ffff4b23d3244738c698cca8f50be5dc1be (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, segment II-1, données brutes ; triangles : réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 102 s |

CONTROLES OK
