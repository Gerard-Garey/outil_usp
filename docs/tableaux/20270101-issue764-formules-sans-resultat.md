# Tableau avant / après — classeur à formules sans résultat enregistré (issue #764)

## Ce qui change

Un classeur écrit par un script, et jamais ouvert dans un tableur, peut contenir des formules sans leur résultat. L'outil ne calcule pas les formules : il lisait ces cellules comme vides, et une année entière pouvait disparaître sans message (paragraphe 2). Il refuse maintenant le classeur dès qu'une formule de la feuille lue n'a pas de résultat enregistré. Le motif cite les cellules et dit quoi faire.

**À regarder d'abord, le coût : le paragraphe 1.** Des classeurs jamais calculés, dont les données étaient des valeurs et les seules formules des notes, des lignes de réserve ou des projections, donnaient le bon σ_USP et sont refusés aussi. Il suffit d'ouvrir le classeur dans un tableur et de l'enregistrer (essai à la main avec LibreOffice 24.2, hors de ce relevé), ou de remplacer ces formules par leurs valeurs.

Une formule dont le résultat est enregistré est lue comme avant, même si ce résultat est un texte vide (paragraphe 4). Limite : XlsxWriter enregistre 0 comme résultat d'une formule qu'il n'a pas calculée ; cette règle ne le voit pas (un montant nul est refusé par une autre ; essai à la main).

## 1. Lus justement avant, refusés après (coût)

| Classeur jamais calculé | T ou triangle avant | σ_USP avant | Après | Cellules citées par le refus |
| --- | --- | --- | --- | --- |
| séries, colonne de notes en formules | 8 | 0,1114524114 | refusé | D2, D3, D4, D5, D6 et 3 autre(s) |
| réserve n° 1, même classeur | 8 | 0,1073524114 | refusé | D2, D3, D4, D5, D6 et 3 autre(s) |
| séries, ligne de réserve (ligne 10) en formules | 8 | 0,1114524114 | refusé | A10, B10, C10 |
| séries, une formule à l'écart du tableau (F12) | 8 | 0,1114524114 | refusé | F12 |
| triangle, projections sous la diagonale en formules | 8 × 8 | 0,04977646129 | refusé | I3, H4, I4, G5, H5 et 23 autre(s) |

## 2. Lus avec une ou deux années en moins avant, refusés après

| Classeur jamais calculé | T ou triangle avant | σ_USP avant | σ_USP des mêmes données en valeurs | Après | Cellules citées par le refus |
| --- | --- | --- | --- | --- | --- |
| primes, dernière année en formules (sans `<v>`) | 7 | 0,1018180583 | 0,1114524114 | refusé | A9, B9, C9 |
| réserve n° 1, dernière année en formules | 7 | 0,09691805829 | 0,1073524114 | refusé | A9, B9, C9 |
| primes, même année, `<v/>` (forme d'openpyxl sans `lxml`) | 7 | 0,1018180583 | 0,1114524114 | refusé | A9, B9, C9 |
| primes, même année, `t="str"` sans `<v>` | 7 | 0,1018180583 | 0,1114524114 | refusé | A9, B9, C9 |
| primes, même année, formules partagées | 7 | 0,1018180583 | 0,1114524114 | refusé | A9, B9, C9 |
| primes, deux dernières années en formules | 6 | 0,1002862956 | 0,1114524114 | refusé | A8, B8, C8, A9, B9 et 1 autre(s) |
| trapèze, dernière ligne en formules | 7 × 6 | 0,05614234521 | 0,04757970671 | refusé | A9, B9 |
| triangle, dernière colonne en formules (en-tête et montant) | 8 × 7 | 0,04670611595 | 0,04977646129 | refusé | I1, I2 |

## 3. Déjà refusés : le motif seul change

| Classeur jamais calculé | Motif avant | Cellules citées après |
| --- | --- | --- |
| primes, dernière année en formules, `<v></v>` (forme d'openpyxl avec `lxml`) | Classeur illisible : cellule nombre dont la valeur n'est pas ecrite comme un nombre decimal (A9 : valeur vide, B9 : valeur vide, C9 : valeur vide) dans la feuille lue ; l'outil ne lit pas cette forme de facon sure (une valeur pourrait etre mal lue). Enregistrer de nouveau le classeur depuis un tableur. | A9, B9, C9 |
| primes, dernier montant y_t seul en formule | Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne yt : ligne(s) de donnees 8). | C9 |
| triangle, montant seul de la dernière colonne en formule | Colonne(s) vide(s) portant un en-tete dans le triangle (colonne(s) 9, d'en-tete(s) j7) : annee de developpement sans valeur ; la renseigner ou retirer la colonne. | I2 |

## 4. Inchangés : exports de l'outil, formules à résultat enregistré

| Classeur | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| export Excel des séries | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| export Excel des séries, réserve n° 1 | 8 | 0,1073524114 | 0,1073524114 | oui |
| séries, dernière année en formules, valeurs enregistrées | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, colonne de notes en formules, valeurs enregistrées | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, ligne de réserve, formules de résultat vide (`t="str"`, `<v></v>`, forme de LibreOffice) | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, ligne de réserve, formules de résultat vide (`t="str"`, `<v/>`) | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, ligne mise en forme sans valeur ni formule | 8 | 0,1114524114 | 0,1114524114 | oui |

## 5. Classeurs du dépôt (`tests/donnees/classeurs/`)

| Classeur | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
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

## 6. Texte complet du motif

Classeur refuse : cellule(s) a formule sans valeur calculee dans la feuille lue (A9, B9, C9). L'outil ne calcule pas les formules : il lirait ces cellules comme vides, et une annee pourrait manquer sans message. Ouvrir le classeur dans un tableur, verifier les valeurs calculees, l'enregistrer, puis le fournir de nouveau. Si le refus persiste, remplacer ces formules par leurs valeurs.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| lus justement avant : refusés après (coût) | 5 / 5 attendus | tenu |
| lus faux avant : refusés après | 8 / 8 attendus | tenu |
| déjà refusés : refusés après | 3 / 3 attendus | tenu |
| exports de l'outil et formules à résultat : identiques au bit, σ_USP rendu | 9 / 9 attendus | tenu |
| classeurs du corpus : tableau, résultat et motif identiques au bit | 38 / 38 attendus | tenu |
| dont classeurs à σ_USP rendu | 36 / 36 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 3 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 12 | oui |
| Motifs de jugement couverts par un cas négatif | 12 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| année en formules, lue après comme avant | lu apres | oui |
| fichier refusé après, jugé comme sain | lecture refusee apres | oui |
| refus d'avant jugé comme sain | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| tableau d'avant sans ligne, jugé refusé | tableau d'avant presque vide | oui |
| dernière année perdue, jugée saine | tableaux lus differents ; resultats ou motifs differents | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| refus sans la classe `usp_refus_lecture` | refus sans la classe usp_refus_lecture | oui |
| refus d'autres cellules | motif de refus inattendu ; texte du motif non exact | oui |
| motif suivi d'un autre texte | texte du motif non exact | oui |
| données en valeurs sans σ_USP | fichier sans la faute sans sigma_USP | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2027-01-01 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 764 --sortie docs/tableaux/20270101-issue764-formules-sans-resultat.md` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `0c9fe846f6773d1b89bcc7d6eac48c28d7f171c4` (`git show`), md5 `7de1b82b34770ee2c8bc5d91e3c87927` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `cbd59529e7d67799b9bcbafb09c8a317` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `bb5c3c27a9502569d520f1342d49cbfc` |
| HEAD à l'exécution | `0c9fe846f6773d1b89bcc7d6eac48c28d7f171c4 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, données brutes, sauf mention de la réserve n° 1 ; triangles : réserve n° 2 ; segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 127 s |

CONTROLES OK
