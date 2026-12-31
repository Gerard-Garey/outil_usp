*Rédigé par l'agent `coder-approfondi` (IA), troisième revue de version 4.0.0, étape 2, le 31/12/2026.*

# Inventaire, complément : tests et scripts de tableau lus en partie au premier passage

Complète `coder-1-inventaire.md`, qui n'est pas modifié. Intervalle : `4c5423d2..f6c08ce5`. Numérotation à la suite (C-87…).

## 1. Ce qui a été lu

**En entier, lignes non coupées**

- `tests/tableau_lecture_fichiers.R`, `tests/tableau_p_values_et_lois.R`, `tests/tableau_series_ts.R` (fichiers nouveaux) et fin du diff de `tests/tableau_levee_mw04.R`.
- Diff de tous les fichiers de `tests/unitaires/` classés « en partie » au premier rapport : `test_application.R`, `test_application_partie_2.R`, `test_rapport_html.R`, `test_controles_entree.R`, `test_controles_entree_partie_2.R`, et les 39 autres (44 en tout, dont cinq fichiers nouveaux).

**En partie** : rien. **Non lu** : le code antérieur à l'intervalle dans ces fichiers (hors diff), sauf la liste des lignes `[saute]`, relevée par recherche dans tout `tests/unitaires/`. Aucune batterie ni script lancé : ce qui suit vient de la lecture.

## 2. Décisions

Auteur : comme au premier rapport, la fiche est celle que nomme la PR de la branche.

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-87 | L'exemple du README (« Usage sans Shiny ») est exécuté par la batterie : il doit tenir en deux lignes de lecture, sans recette propre, et rendre les objets de l'application. | `coder-approfondi`, sur CV-20 | 29/12, `a2116ea1` | `test_application.R:706-727` | architecture ; code (tests) | modifier cette section du README peut faire échouer la batterie |
| C-88 | Lire un CSV « comme avant #717 » se juge contre l'ancienne recette de l'application, recopiée dans le test, sur tous les CSV de `tests/donnees/` **et de `docs/revues/`**. | `coder-approfondi` | 29/12, `d5b0e578` | `test_lecture_csv.R:24`, `45-49` | code (tests) ; organisation | tout CSV versé dans un dossier de revue doit passer `engine_lire_csv()` |
| C-89 | Des p Monte-Carlo sont figées par `identical()` dans la batterie unitaire : 0,05 (corrélation, coin 7 × 7, graine 12), 0,58 (Smirnov, T = 11) et 0,155 (p globale, coin 6 × 6, graine 3). | `coder-approfondi` | 28/12, `74543865` | `test_plancher_mc.R:641`, `653` ; `test_p_famille.R:505` | code (tests) ; fond (`actuary`) | batterie exigée aussi sous Windows (C-72) |
| C-90 | Le comptage de contrôle des égalités se fait à 1e-9, choisi « loin au-dessus de l'arrondi et loin sous l'écart entre deux valeurs distinctes », et non à la tolérance du moteur. | `coder-approfondi` | 28/12, `74543865` | `tests/tableau_p_values_et_lois.R:515` ; `test_plancher_mc.R:626-629` | code (tests) ; fond (`actuary`) | preuve de #712 |
| C-91 | À T = 8, l'absence d'égalité perdue ou créée est établie par l'énumération des 40 320 ordres d'**un** jeu, pour sept statistiques discrètes, avec nombre de valeurs et plus petit écart en dur ; Smirnov à 4 contre 4 seulement, `Runsr` non repris. | `coder-approfondi` | 28/12, `74543865` | `test_plancher_mc.R:656-690` | fond (`actuary`) ; code (tests) | portée de « rien ne change à T = 8 » |
| C-92 | La loi exacte de Mann-Kendall se juge d'abord contre des valeurs en arithmétique entière exacte, écrites en dur pour sept T (à 1e-12 près), et `cor.test()` n'est qu'un second témoin, à 1e-8 près dans la batterie et 1e-12 dans le tableau. | `coder-approfondi` | 28/12, `ab9661df` | `test_lois_exactes.R:85-112` ; `tableau_p_values_et_lois.R:1123` | fond (`actuary`) ; code (tests) | étalon du domaine 13 à 49 |
| C-93 | Dans les scripts de mesure, deux valeurs à moins de 1e-12 forment désormais **un atome** ; le test disait l'inverse (« restent deux valeurs isolées »). | `coder-approfondi` | 28/12, `74543865` | `test_outillage_mesure.R:668-677` | fond (`actuary`) ; code (tests) | lecture des atomes dans une mesure future |
| C-94 | Les attendus du trapèze 8 × 6 (p de famille 26, 486, 2 et 8 sur 1 000 ; trois lignes à verdict sensible) sont lus dans sa référence, et non dans une spécification ; un recalcul indépendant contrôle les premiers. | `coder` | 28/12, `29e0b571` | `test_p_famille.R:449-461` ; `test_verdict_sensible_mc.R:251-254` | code (tests) ; fond (`actuary`) | ces attendus détectent un changement, non une erreur d'origine |
| C-95 | Plusieurs tests exigent que la liste des cas couverts soit celle de `tests/reference/`, complète. | `coder` | 28/12, `29e0b571` | `test_inoperance.R:1676-1681` ; `test_p_famille.R:464` ; `test_verdict_sensible_mc.R:327` | code (tests) | ajouter une référence demande de compléter ces listes |
| C-96 | Le nombre d'assertions des processus Shiny est figé (83 et 265) ; quand une dépendance manque, le scénario rend VRAI sous un libellé « saute » pour garder ce nombre, la ligne `[saute]` étant écrite à part. | `coder`, `coder-approfondi` | 30/12, `d5f31b06` et antérieurs | `test_application.R:2020` ; `test_application_partie_2.R:613`, `2202` | code (tests) | un scénario ajouté change le nombre ; le total compte des assertions non exercées |
| C-97 | Les corrections visuelles (légendes, titres d'axes, surface, impression) sont figées par des valeurs de mise en page et des textes de code, le rendu au navigateur n'étant pas rejoué. | `coder` | 30/12, `17c9ebff` à `9c74940c` | `test_rapport_html.R:4246-4254` ; `test_application.R:368-411`, `1038-1056` | interface ; code (tests) | un défaut d'affichage sans changement de ces valeurs n'est pas vu |
| C-98 | Un cas négatif est jugé sur le **message** de la garde visée, pour que son retrait se voie même si une autre garde refuse ; les scripts sont lancés dans un dépôt temporaire, avec un `outils_tests.R` factice. | `coder`, sur CV-54 | 28/12, `c670d36e` | `test_patcher_reference.R:149-153` ; `test_regenerer_et_rendre_compte.R:486-489` | code (tests) ; organisation | changer un message de refus fait échouer un test |
| C-99 | L'intégrité d'un classeur est éprouvée sur des archives construites octet par octet, et le CRC-32 contre zlib (74 longueurs) et six valeurs connues ; un nom de partie altéré au répertoire peut rendre l'**erreur ordinaire** et non le refus motivé. | `coder-approfondi` | 29/12, `036e05a8` | `test_integrite_classeur.R:26-37`, `181-191` | code (tests) | portée du message de classeur altéré |
| C-100 | Restent admis : octets avant ou après l'archive, commentaire, entrée de dossier répétée, partie non lue à somme fausse. | `coder-approfondi` | 29/12, `036e05a8` | `test_integrite_classeur.R:91-99` | code | limites de C-30 et C-31, figées |
| C-101 | La transmission des arguments compare les lignes de test **sans** `detail` ni `estimation`, et sans les lignes du jackknife et de la largeur des intervalles. | `coder`, sur CV-50 | 28/12, `0ef5c0e9` | `test_transmission_arguments.R:34-40` | code (tests) | portée de C-82 (en réserve n° 2, les lignes entières sont comparées pour α) |
| C-102 | Un tableau compare les objets entiers par `identical()` (n'admettant qu'une liste fermée de chemins), exige au moins 1 000 feuilles, et décale σ_USP de deux écarts machine comme cas négatif. | `coder-approfondi` | 28-31/12 | `tableau_lecture_fichiers.R:161` ; `tableau_p_values_et_lois.R:114` ; `tableau_series_ts.R:139` | code (tests) | sens de « inchangé au bit » dans les visas |
| C-103 | Les effectifs attendus sont en dur : 38 classeurs du corpus dont 36 à σ_USP rendu, 7 classeurs de triangle dont 5 acceptés, 21 graines dont 3 franchissements (12, 18 et 20). | `coder-approfondi` | 28-29/12 | `tableau_lecture_fichiers.R:633-634`, `1077-1078` ; `tableau_p_values_et_lois.R:500`, `612` | code (tests) | ajouter un classeur au corpus fait échouer trois sections |
| C-104 | Sept colonnes en plus non reconnues sont inscrites au tableau comme **encore lues faux** ; le contrôle échoue si l'une devenait juste ou refusée. | `actuary`, `coder-approfondi` | 30/12, `d028dd34` | `tableau_lecture_fichiers.R:767`, `855-857`, `882` | fond (`actuary`) ; code (tests) | une règle élargie demande un nouveau tableau |

## 3. Précisions et corrections au premier rapport

- **C-80, à corriger** : « σ_USP y est mesuré à B = 99 » ne vaut que pour `tableau_lecture_fichiers.R` et `tableau_series_ts.R`. Dans `tableau_p_values_et_lois.R`, les p changées sont mesurées à **B = 999** (sections 712, 713 et 714), une à B = 199 ; B = 99 n'y sert qu'à la section 715 et aux textes et témoins de 714.
- **C-26, à compléter** : une autre limite est figée comme admise, celle d'une ligne 1 faite de montants et d'une cellule de texte, lue comme l'en-tête sans refus (`test_entetes_triangle.R:37-40`, cas « texte et montants »). Le commentaire du moteur la déclare aussi (`R/engine.R:9290-9291`).
- **C-73, à compléter** : ne sont pas admis non plus sous Windows l'absence de la **commande** `zip` (distincte du paquet), d'une locale UTF-8 et de `LC_CTYPE = C`. Des blocs entiers en dépendent (`test_entetes_triangle.R:298`, `test_controles_entree.R:3731`, `5048`, `5116`).
- **C-81, à compléter** : les nombres 14 et 12 de verdicts retrouvés viennent d'un relevé manuel avec le vrai `bit64`, écrit en dur (`tableau_series_ts.R:246`) ; la version citée est 4.8.6 dans `outils_classes_simulees.R` et « 4.x » dans le tableau.
- **C-48, confirmé** par un test sur un triangle `xts` (`test_series_ts.R:266`).
- **C-58, à compléter** : un champ α vide est maintenant signalé comme une entrée différente ; il ne l'était pas (`test_application_partie_2.R:378-381`).

## 4. Signalements, sans jugement

Suite des 13 du premier rapport.

14. **Deux assertions passent sans plotly et sans ligne `[saute]` propre** : `test_rapport_html.R:4249-4264` (légende des facteurs, lignes de repère), par `!requireNamespace("plotly") || …`. D'autres lignes `[saute]` du même fichier signalent l'absence de plotly.
15. **Rejeu à la tête** : `tableau_lecture_fichiers.R` et `tableau_p_values_et_lois.R` comparent des objets entiers entre un moteur figé d'avant C2-6 et l'arbre. Des textes de l'objet ayant changé en C2-6 (famille H4, `loi`, amplitude, cellule aberrante), leurs contrôles « identiques au bit » devraient échouer à `f6c08ce5`. Raisonnement, non exécuté. L'en-tête du premier prescrit le rejeu au commit de l'issue ; celui du second ne le dit que pour la section 713.
16. **Phrase périmée produite par un script** : la section 718 écrit encore que des années non consécutives ne sont pas reconnues (`tableau_lecture_fichiers.R:685`), ce que la seconde extension a rendu faux si un autre titre porte un chiffre. L'en-tête du script le dit et garde la phrase, le tableau visé la portant.
17. **Chiffres repris sans recalcul** dans le tableau de #713, avec leur source : p de 0,016 et p globale de 0,083 (`actuary`), second jeu à δ̂ = 0,603 (`audit`) (`tableau_p_values_et_lois.R:1015-1016`, `1027`).
18. **Affirmations déclarées non mesurées** : deux noms différant par la casse sous Windows (`tableau_lecture_fichiers.R:1142`) ; réenregistrement par LibreOffice, essai à la main hors du relevé (`:1463`).
19. **Durées** de lecture et de CRC-32 imprimées au tableau de #719, sans seuil ni contrôle.
20. **Une formulation proscrite n'est pas cherchée** par la batterie (« ces écarts-types peuvent être remplacés », juste après σ′), et le test le déclare (`test_perequation.R:853-856`).
21. **Plusieurs catégories d'écart de la concordance** sont déclarées sans cas négatif sur leur ajout au décompte (`test_concordance_doc_moteur.R:43-48`).
22. **`premium_interieur`** : son admission par `usp_valider_ajustement()` n'est pas vérifiée par le test qui vérifie les quatre autres cas lognormaux, ce que le commentaire déclare (`test_controles_entree_partie_2.R:1669-1673`).

## 5. Retour

- **Statut** : complet ; plus rien de mon lot n'est lu en partie.
- **Décisions ajoutées** : 18 (C-87 à C-104), soit 104 au total.
- **Première version** : une ligne à corriger (C-80), quatre à compléter (C-26, C-58, C-73, C-81).
- **Écriture dans le dépôt** : aucune.
