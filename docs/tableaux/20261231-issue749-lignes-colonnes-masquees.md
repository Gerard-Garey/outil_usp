# Tableau avant / après — classeur dont des lignes ou des colonnes lues sont masquées (issue #749)

## Ce qui change

L'outil lisait toutes les lignes et toutes les colonnes utiles d'un classeur, même masquées, filtrées ou repliées, sans le dire. Il refuse maintenant le classeur si une ligne qui porte une valeur, ou une colonne qu'il lit, est masquée ou de dimension nulle. Le motif cite les lignes ou les colonnes et dit quoi faire.

**À regarder d'abord : le paragraphe 1.** Des classeurs dont les données étaient justes, mais en partie masquées, donnaient le bon σ_USP et sont refusés aussi. Il suffit d'afficher la ligne ou la colonne et d'enregistrer. LibreOffice 24.2 affiche une ligne ou une colonne de dimension nulle sans `hidden` (essai à la main, hors de ce relevé) ; elle est refusée quand même, Excel n'ayant pas été essayé.

**Un écart avec la règle retenue en séance** : elle citait `zeroHeight` ; il reste sans effet. Cet attribut ne masque que les lignes absentes du fichier : LibreOffice 24.2 affiche les lignes écrites (essai à la main, hors de ce relevé), et XlsxWriter l'emploie pour cacher les lignes inutilisées (paragraphe 4).

Une colonne masquée que l'outil ne lit pas (notes) et une ligne masquée sans valeur restent sans effet (paragraphe 4).

## 1. Lus justement avant, refusés après

| Classeur | T ou triangle avant | σ_USP avant | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- |
| séries, ligne d'en-tête masquée | 8 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 1). |
| séries, colonne yt masquée | 8 | 0,1114524114 | refusé | Colonne(s) C de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. |
| séries, colonne t masquée | 8 | 0,1114524114 | refusé | Colonne(s) A de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. |
| séries, colonne yt de largeur nulle (`width="0"`, forme de XlsxWriter) | 8 | 0,1114524114 | refusé | Colonne(s) C de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. |
| triangle, colonne i masquée | 8 × 8 | 0,04977646129 | refusé | Colonne(s) A de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. |
| triangle, dernière ligne masquée | 8 × 8 | 0,04977646129 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 9). |
| séries, `hidden="TRUE"` sur la ligne 2 (forme non prévue) | 8 | 0,1114524114 | refusé | Classeur illisible : dans la feuille lue, le masquage ou la dimension d'une ligne ou d'une colonne est ecrit sous une forme que l'outil ne lit pas (ligne 2 : hidden) |

## 2. Lus avant sur d'autres données que celles vues, refusés après

| Classeur | T ou triangle avant | σ_USP avant | σ_USP des données visibles | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- |
| primes, 2 années anciennes masquées | 10 | 0,1198444416 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |
| réserve n° 1, même classeur | 10 | 0,1172444416 | 0,1073524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |
| primes, mêmes années, plan replié | 10 | 0,1198444416 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |
| primes, mêmes années, `ht="0"` | 10 | 0,1198444416 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |
| primes, mêmes années, forme de LibreOffice | 10 | 0,1198444416 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |
| primes, 8 lignes d'un autre segment filtrées | 16 | 0,1985377623 | 0,1114524114 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3, 4, 5, 6 et 3 autre(s)). |
| triangle, j6 et j7 masquées | 8 × 8 | 0,04977646129 | 0,04757970671 | refusé | Colonne(s) H, I de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. |
| trapèze, deux premières lignes masquées | 8 × 6 | 0,04757970671 | 0,05883545468 | refusé | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). |

Les données visibles du triangle sans j6 ni j7 sont celles de `tests/donnees/triangle_mw_trapeze.csv`.

## 3. Déjà refusé : le motif seul change

| Classeur | Motif avant | Motif après (début) |
| --- | --- | --- |
| séries, note seule en ligne 10 masquée | Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 9 ; colonne yt : ligne(s) de donnees 9). Colonne t incomplete ou non numerique (ligne(s) de donnees 9) : chaque ligne doit porter son annee. | Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 10). |

## 4. Inchangés : exports de l'outil, masquages sans effet

| Classeur | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| export Excel des séries | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| export Excel des séries, réserve n° 1 | 8 | 0,1073524114 | 0,1073524114 | oui |
| trapèze sans ses deux premières lignes | 6 × 6 | 0,05883545468 | 0,05883545468 | oui |
| séries, `hidden="false"` sur toutes les lignes et colonnes (forme de LibreOffice) | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, `zeroHeight` et colonnes D à XFD masquées (forme de XlsxWriter) | 8 | 0,1114524114 | 0,1114524114 | oui |
| triangle, colonnes J à XFD masquées | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| séries, ligne 10 masquée, formule de résultat vide | 8 | 0,1114524114 | 0,1114524114 | oui |
| séries, colonne de notes visible | 8 | 0,1114524114 | 0,1114524114 | oui |

Colonne masquée que l'outil ne lit pas : le tableau lu porte en plus sa position (attribut `colonnes_masquees`).

| Classeur | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| séries, colonne de notes masquée | 8 | 0,1114524114 | 0,1114524114 | oui |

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

## 6. Textes complets des motifs

- Classeur refuse : dans la feuille lue, des lignes qui portent des valeurs sont masquees ou de hauteur nulle (ligne(s) 2, 3). L'outil lit toutes les lignes : ces valeurs seraient lues sans etre visibles dans le tableur. Afficher toutes les lignes (retirer le filtre, deplier le plan, puis afficher les lignes masquees), verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur. Si le tableur ne propose pas ces commandes, copier les donnees voulues dans un nouveau classeur et verifier qu'il ne porte rien d'autre.
- Colonne(s) H, I de la feuille lue : masquee(s) ou de largeur nulle, alors que l'outil les lit. Leurs valeurs seraient lues sans etre visibles dans le tableur. Afficher ces colonnes, verifier leurs valeurs, supprimer celles qui ne doivent pas etre lues, puis enregistrer le classeur.
- Classeur illisible : dans la feuille lue, le masquage ou la dimension d'une ligne ou d'une colonne est ecrit sous une forme que l'outil ne lit pas (ligne 2 : hidden) ; l'outil ne peut pas dire si les valeurs sont visibles. Enregistrer de nouveau le classeur depuis un tableur, puis verifier que toutes les lignes et colonnes utiles sont affichees.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| lus avant sur d'autres données que celles vues : refusés après | 8 / 8 attendus | tenu |
| lus justement avant : refusés après | 7 / 7 attendus | tenu |
| déjà refusé : refusé après | 1 / 1 attendus | tenu |
| exports de l'outil et masquages sans effet : identiques au bit, σ_USP rendu | 10 / 10 attendus | tenu |
| colonne masquée non lue : identique au bit à l'attribut près, σ_USP rendu | 1 / 1 attendus | tenu |
| classeurs du corpus : tableau, résultat et motif identiques au bit | 38 / 38 attendus | tenu |
| dont classeurs à σ_USP rendu | 36 / 36 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 4 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 15 | oui |
| Motifs de jugement couverts par un cas négatif | 13 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier masqué, lu après comme avant | calcule apres | oui |
| colonne masquée, lue après comme avant | calcule apres | oui |
| fichier refusé après, jugé comme sain | lecture refusee apres | oui |
| refus d'avant jugé comme sain | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| tableau d'avant sans ligne, jugé refusé | tableau d'avant presque vide | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| attribut jugé comme un écart de tableau | tableaux lus differents | oui |
| attribut absent alors qu'une colonne est masquée | colonnes masquees autres que declarees | oui |
| colonne de notes masquée, jugée refusée | calcule apres | oui |
| refus d'une ligne sans la classe `usp_refus_lecture` | refus sans la classe usp_refus_lecture | oui |
| refus d'une colonne levé à la lecture | refus a la lecture d'une colonne | oui |
| refus d'autres lignes | motif de refus inattendu | oui |
| lecture décalée déclarée juste | etat d'avant autre que declare | oui |
| données voulues sans σ_USP | fichier des donnees voulues sans sigma_USP | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-31 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 749 --sortie docs/tableaux/20261231-issue749-lignes-colonnes-masquees.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `f6c08ce542d21647f52d3ac93bf319ffcbc4baf5` (`git show`), md5 `628769146d46e15757a2a46365c1a0d4` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `24daec703d0d5fb699e14cceff8c266b` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `f5e89b88b04dd93d67ba7fec1ad1fa68` |
| HEAD à l'exécution | `8d6f2ac73da600a23ddc8e80de48718830534910 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, données brutes, sauf mention de la réserve n° 1 ; triangles : réserve n° 2 ; segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 44 s |

CONTROLES OK
