# Tableau avant / après — classeur, saut de ligne et tabulation écrits par référence numérique (issue #721)

## Ce qui change

Dans le texte d'une cellule, un saut de ligne ou une tabulation peut être écrit en clair, ou par un code : `&#10;`, `&#9;`. LibreOffice écrit le code (mesuré à l'audit, N4-5). L'outil refusait ce code partout : une seule note de deux lignes, même dans une autre feuille, faisait refuser tout le classeur, et le réenregistrer n'y changeait rien. Le code est maintenant lu comme le caractère en clair, déjà admis.

**Des classeurs refusés deviennent lus (paragraphe 1). Aucun classeur déjà lu ne change de résultat (paragraphes 4 à 6).** Un titre ou une valeur coupés par un saut de ligne restent refusés, comme en clair (paragraphe 2). Toutes les autres écritures par code qui étaient refusées le restent (paragraphe 3).

Les effets de #717 à #720 ne se mêlent pas à celui-ci : chaque fichier des paragraphes 1 à 3 était refusé par la règle modifiée ici (contrôlé). Seul le nom de la feuille lue, ajouté par #720 aux classeurs de plusieurs feuilles, est retiré avant la comparaison du paragraphe 4.

## 1. Refusés avant, lus après

| Texte écrit par code | Code cité par le refus d'avant | σ_USP avant | T ou triangle | σ_USP après | σ_USP, même texte en clair | Tableau et résultat identiques au texte en clair |
| --- | --- | --- | --- | --- | --- | --- |
| note de deux lignes, forme écrite par LibreOffice | `chaine no 4 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| note à tabulation | `chaine no 4 : &#9;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| note de deux lignes, dans une autre feuille | `chaine no 11 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| triangle, note de deux lignes dans une autre feuille | `chaine no 9 : &#10;` | refusé | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| note en texte enrichi | `chaine no 4 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| note en chaîne en ligne | `D2 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| note, résultat d'une formule | `D2 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| titre de la colonne note sur deux lignes | `chaine no 3 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| titre xt suivi d'un saut de ligne | `chaine no 1 : &#10;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |
| valeur 104,2 en texte, suivie d'une tabulation | `chaine no 4 : &#9;` | refusé | 8 | 0,1114524114 | 0,1114524114 | oui |

## 2. Refusés avant, toujours refusés, comme en clair

| Texte écrit par code | Motif après, le même qu'en clair |
| --- | --- |
| titre xt coupé par un saut de ligne | Colonne(s) manquante(s) : xt. Colonnes attendues : t, xt, yt (format d'export de l'application). Colonnes presentes : t, x t, yt, note. |
| valeur 104,2 coupée par un saut de ligne | Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 1). |

## 3. Autres codes : toujours refusés

| Note écrite par code | Code cité avant | Code cité après |
| --- | --- | --- |
| retour chariot, `&#13;` | `chaine no 4 : &#13;` | `chaine no 4 : &#13;` |
| `&#13;` et `&#10;` côte à côte | `chaine no 4 : &#13;, chaine no 4 : &#10;` | `chaine no 4 : &#13;` |
| séparateur de ligne Unicode, `&#8232;` | `chaine no 4 : &#8232;` | `chaine no 4 : &#8232;` |
| marque d'ordre des octets, `&#xFEFF;` | `chaine no 4 : &#xFEFF;` | `chaine no 4 : &#xFEFF;` |
| chiffre, `&#48;` | `chaine no 4 : &#48;` | `chaine no 4 : &#48;` |

La fin du motif change : LibreOffice écrit lui-même `&#13;` pour un retour chariot, et réenregistrer ne le retire pas (essai à la main, LibreOffice 24.2, hors de ce relevé). Texte complet au paragraphe 7.

## 4. Mêmes textes en clair : inchangés

| Fichier | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| note de deux lignes, forme écrite par LibreOffice, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| note à tabulation, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| note de deux lignes, dans une autre feuille, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| triangle, note de deux lignes dans une autre feuille, en clair | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| note en texte enrichi, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| note en chaîne en ligne, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| note, résultat d'une formule, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| titre de la colonne note sur deux lignes, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| titre xt suivi d'un saut de ligne, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| valeur 104,2 en texte, suivie d'une tabulation, en clair | 8 | 0,1114524114 | 0,1114524114 | oui |
| titre xt coupé par un saut de ligne, en clair | — | refusé | refusé | oui |
| valeur 104,2 coupée par un saut de ligne, en clair | — | refusé | refusé | oui |

## 5. Exports de l'outil

| Fichier | T ou triangle | σ_USP avant | σ_USP après | Tableau, résultat et motif identiques |
| --- | --- | --- | --- | --- |
| export Excel des séries | 8 | 0,1114524114 | 0,1114524114 | oui |
| export Excel du triangle | 8 × 8 | 0,04977646129 | 0,04977646129 | oui |
| export Excel du trapèze | 8 × 6 | 0,04757970671 | 0,04757970671 | oui |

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

**Avant**

Classeur illisible : la partie xl/sharedStrings.xml du classeur porte un caractere ordinaire ou un blanc ecrit sous forme de reference numerique (chaine no 4 : &#13;) ; l'outil ne lit pas cette forme de facon sure (une valeur ou un en-tete pourrait etre mal lu). Enregistrer de nouveau le classeur depuis un tableur.

**Après**

Classeur illisible : la partie xl/sharedStrings.xml du classeur porte un caractere ordinaire ou un blanc ecrit sous forme de reference numerique (chaine no 4 : &#13;) ; l'outil ne lit pas cette forme de facon sure (une valeur ou un en-tete pourrait etre mal lu). Enregistrer de nouveau le classeur depuis un tableur ; si le refus persiste (retour chariot, &#13;), effacer et ressaisir le texte de la cellule.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| classeurs du corpus : tableau, résultat et motif identiques au bit | 38 / 38 attendus | tenu |
| dont classeurs à σ_USP rendu | 36 / 36 attendus | tenu |
| exports de l'outil : identiques au bit, σ_USP rendu | 3 / 3 attendus | tenu |
| caractère en clair : identique au bit avant et après | 12 / 12 attendus | tenu |
| référence : refusé avant, même lecture et même résultat qu'en clair après | 12 / 12 attendus | tenu |
| dont σ_USP rendu après | 10 / 10 attendus | tenu |
| autres références : refusées avant et après, au même constat | 5 / 5 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 4 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 14 | oui |
| Motifs de jugement couverts par un cas négatif | 10 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| référence jugée comme un fichier sain | lecture refusee avant | oui |
| refus gardé, jugé comme admis | lecture refusee apres | oui |
| fichier sain refusé après | lecture refusee apres | oui |
| fichiers sains sans ligne | tableau ou resultat presque vide | oui |
| une cellule d'un fichier sain lue autrement | tableaux lus differents | oui |
| σ_USP d'un fichier sain décalé de deux écarts machine | resultats ou motifs differents | oui |
| fichier en clair jugé comme refusé avant | non refuse avant par la regle des references | oui |
| tableaux sans ligne | tableau ou resultat presque vide | oui |
| saut de ligne lu comme une espace | tableau autre qu'en clair | oui |
| σ_USP décalé de deux écarts machine | resultat ou motif autre qu'en clair | oui |
| titre coupé déclaré à σ_USP rendu | sigma_USP rendu ou refus, autre que declare | oui |
| référence admise jugée comme refus gardé | non refuse apres pour la reference declaree | oui |
| refus pour une autre référence | non refuse apres pour la reference declaree | oui |
| refus d'avant remplacé par une lecture | non refuse avant par la regle des references | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-29 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_lecture_fichiers.R --issue 721 --sortie docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-721.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a3d7f5c2018d88f8b867fe9a156c9213467c9008` (`git show`), md5 `72cb92b59a10ca68718f6bebde8f2174` |
| Lecture d'avant | `lire_tableau()` d'`app.R` au même commit, md5 `d39c79ca9dec8d34c7c622912589f25c` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `9856af1a5ff78912da4859c8cf736a16` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_lecture_fichiers.R` md5 `430d357cbef17bc40b9a0193c758dab3` |
| HEAD à l'exécution | `5efafe6702a83505907fabf93dee7e364d95e856 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | séries : primes, segment II-1, données brutes ; triangles : réserve n° 2, segment II-1 ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 52 s |

CONTROLES OK
