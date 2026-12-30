# Tableau avant / après — classeur dont la feuille à lire est masquée (issue #720)

## Ce qui change

L'outil lit la première feuille de calcul du classeur. Si elle était masquée, il en calculait les données sans le dire, alors que l'utilisateur en voyait une autre (paragraphe 1). Ce classeur est maintenant refusé ; le motif nomme la feuille masquée et dit quoi faire. Une feuille masquée qui n'est pas la première reste sans effet (paragraphe 4).

**Un point à regarder** : un classeur dont les bonnes données sont elles-mêmes dans la première feuille, masquée, est refusé aussi (paragraphe 2).

La règle ne change pas pour une première feuille visible : un brouillon placé en tête est toujours lu (dernière ligne du paragraphe 4). Dès que le classeur a plusieurs feuilles, le message d'import nomme maintenant celle qui est lue ; seuls les refus de la lecture elle-même, motif de #720 excepté, ne la nomment pas.

Les effets de #717, #718 et #719 ne se mêlent pas à celui-ci : tous les fichiers essayés sont des classeurs, et chaque refus nouveau est rendu à la lecture, par un motif propre à #720 (contrôlé).

## 1. Lus avec une valeur fausse avant, refusés après

Dans le brouillon des séries, la première valeur de xt est 904,2 au lieu de 104,2 ; dans celui du triangle, la première valeur de j1 est 1962,71.

| Feuilles du classeur, dans l'ordre | T ou triangle avant | σ_USP avant | σ_USP des données voulues | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- |
| brouillon `hidden`, puis données | 8 | 0,4756915273 | 0,1114524114 | refusé | Classeur refuse : la premiere feuille de calcul, "Ancien", est masquee (state="hidden") |
| brouillon `veryHidden`, puis données | 8 | 0,4756915273 | 0,1114524114 | refusé | Classeur refuse : la premiere feuille de calcul, "Ancien", est masquee (state="veryHidden") |
| brouillon de triangle `hidden`, puis triangle | 8 × 8 | 0,1524380775 | 0,04977646129 | refusé | Classeur refuse : la premiere feuille de calcul, "Ancien", est masquee (state="hidden") |

## 2. Lus justement avant, refusés après

| Feuilles du classeur, dans l'ordre | T ou triangle avant | σ_USP avant | σ_USP des données voulues | Après | Motif rendu après (début) |
| --- | --- | --- | --- | --- | --- |
| données `hidden`, puis feuille de notes | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur refuse : la premiere feuille de calcul, "Donnees", est masquee (state="hidden") |
| données, `state` de valeur inconnue (`Hidden`) | 8 | 0,1114524114 | 0,1114524114 | refusé | Classeur illisible : la partie xl/workbook.xml du classeur designe la feuille lue de facon ambigue (balise <sheet> 1 de la feuille lue : attribut state repete, prefixe, illisible ou de valeur non prevue) ; l'outil ne lit pas cette forme de facon sure (une autre feuille pourrait etre lue) |

## 3. Déjà refusé : le motif seul change

| Feuilles du classeur, dans l'ordre | Motif avant | Motif après (début) |
| --- | --- | --- |
| feuille de notes `hidden`, puis données | Colonne(s) manquante(s) : xt, yt. Colonnes attendues : t, xt, yt (format d'export de l'application). Colonnes presentes : note. | Classeur refuse : la premiere feuille de calcul, "Notes", est masquee (state="hidden") |

## 4. Plusieurs feuilles, la première visible : même résultat, feuille nommée

| Feuilles du classeur, dans l'ordre | T ou triangle | σ_USP avant | σ_USP après | Feuille nommée à l'import | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- | --- |
| données, puis brouillon visible | 8 | 0,1114524114 | 0,1114524114 | "Donnees" | oui |
| les deux `visible` écrits | 8 | 0,1114524114 | 0,1114524114 | "Donnees" | oui |
| données, puis brouillon `hidden` | 8 | 0,1114524114 | 0,1114524114 | "Donnees" | oui |
| données, puis brouillon `veryHidden` | 8 | 0,1114524114 | 0,1114524114 | "Donnees" | oui |
| graphique `hidden`, puis données | 8 | 0,1114524114 | 0,1114524114 | "Donnees" | oui |
| triangle, puis brouillon `hidden` | 8 × 8 | 0,04977646129 | 0,04977646129 | "Triangle" | oui |
| brouillon visible, puis données | 8 | 0,4756915273 | 0,4756915273 | "Ancien" | oui |

## 5. Exports de l'outil et classeur d'une feuille

| Fichier | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| export Excel des séries | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |
| une feuille, `visible` écrit | 8 | 0,1114524114 | 0,1114524114 | oui |

## 6. Classeurs du dépôt (`tests/donnees/classeurs/`)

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

## 7. Texte complet du motif

Classeur refuse : la premiere feuille de calcul, "Ancien", est masquee (state="hidden"). L'outil lit toujours la premiere feuille de calcul : ses donnees serviraient au calcul a la place de celles des feuilles visibles. Si les donnees voulues sont dans une autre feuille, placer celle-ci en premier ou supprimer la feuille masquee ; si elles sont dans la feuille masquee, l'afficher et verifier ses valeurs. Si le tableur ne propose pas ces commandes, copier les donnees voulues dans un nouveau classeur.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| classeurs du corpus : tableau, résultat et motif identiques au bit | 38 / 38 attendus | tenu |
| dont classeurs à σ_USP rendu | 36 / 36 attendus | tenu |
| classeurs d'une feuille visible : identiques au bit, σ_USP rendu | 4 / 4 attendus | tenu |
| première feuille visible, plusieurs feuilles : identiques au bit, feuille nommée, σ_USP rendu | 7 / 7 attendus | tenu |
| lus faux avant : refusés après | 3 / 3 attendus | tenu |
| lus justement avant : refusés après | 2 / 2 attendus | tenu |
| déjà refusé : refusé après | 1 / 1 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 3 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 12 | oui |
| Motifs de jugement couverts par un cas négatif | 11 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| fichier refusé après, jugé comme sain | lecture refusee apres | oui |
| refus d'avant jugé comme sain | lecture refusee avant | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| nom de la feuille lue jugé comme un écart de tableau | tableaux lus differents | oui |
| brouillon lu à la place des données | tableaux lus differents ; resultats ou motifs differents ; feuille lue autre que declaree | oui |
| feuille lue non nommée | feuille lue autre que declaree | oui |
| σ_USP décalé de deux écarts machine | resultats ou motifs differents | oui |
| fichier à refuser, lu après comme avant | lu apres | oui |
| lecture fausse déclarée juste | etat d'avant autre que declare | oui |
| refus rendu par une erreur ordinaire | refus sans la classe usp_refus_lecture | oui |
| refus d'un autre état (`veryHidden`) | motif de refus inattendu | oui |
| référence sans σ_USP | fichier sans la faute sans sigma_USP | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-29 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 720 --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-720.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `7c53152199843fb806d7e795c5d732e9` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `0152913fea3080577ca3132fa45404cd` |
| HEAD à l'exécution | `a5e97ce2656782a0443d1ae7874bb86f255ec5d6 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, segment II-1, données brutes ; triangles : réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 50 s |

CONTROLES OK
