*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « lecture des fichiers et formes admises des données », le 31/12/2026.*

# Relecture de fond : lecture des fichiers et formes admises des données (C2-3, #732)

Consultation neuve : une partie des décisions relues a été prise par la même fiche ; elles sont jugées ici sur pièces et sur mesures, sans égard pour leur auteur. Dépôt à `f6c08ce5` pour `R/`, `app.R`, `tests/` et le `.tex` ; `R/engine.R` au md5 `628769146d46e15757a2a46365c1a0d4`.

**En bref.** 27 décisions : 25 confirmées, 2 renvoyées à un constat. Deux constats de version :

- **AL-1** (défaut, majeur) : dans un classeur, les lignes et les colonnes masquées de la feuille lue, lignes filtrées comprises, sont lues et calculées sans aucun message. La correction de #720 ne protège que de la feuille masquée.
- **AL-2** (décision à reconfirmer) : entre 4.0.0 et 4.1.0, deux σ_USP sont corrigés pour une entrée que les deux versions admettent, et non un seul comme l'écrit l'ADR 0024.

Sept défauts mineurs. L'équilibre d'ensemble entre refus à tort et lecture fausse est jugé bon (§ 1.3).

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- Le brief commun ; `docs/revue-de-version.md`, rubriques 1 et 2.
- `docs/latex/doc_tests_usp.tex`, section `sec:controles`, lignes 4996 à 6935, dans son état de `f6c08ce5`. Cet état porte tout ce que C2-3 et #732 y ont posé.
- Le diff du `.tex` de C2-3 hors de cette section (`git diff a3d7f5c2..bb7f5b8a`) : index des fonctions, architecture, tableau de synthèse.
- ADR 0020, annotation du 29/12/2026 ; ADR 0023, annotations du 27/12 et du 31/12/2026 sur le rang du numéro ; ADR 0024, « Condition de la version 4.1.0 » et annotation du 31/12/2026.
- `R/engine.R` : `engine_lire_csv()` et `.premier_octet_nul()` (l. 8774-8870) ; `.entetes_developpement()`, `.motif_colonne_annees()`, `.motif_colonne_en_plus()` (l. 9276-9378) ; `.engine_entier64_illisible()`, `.engine_valeurs_simples()`, `.engine_defauts_forme()` (l. 13197-13336) ; `.mw_avert_sous_diagonale()` (l. 14511-14529).
- `docs/tableaux/20261231-issue732-series-ts.md`, sections 1 à 3 ; feuille de route, § 4, les seize lignes E-29/12 à E-31/12 qui portent les visas et décisions du lot.
- Inventaires `actuary-1` (signalements) et `actuary-1b` (en entier).
- Avis versés : `actuary-1-avis-717`, `actuary-2-avis-718`, `actuary-3-questions-audit-718`, `actuary-6-avis-720` (C2-3) ; `actuary-3-avis-732`, `actuary-5-relecture-732`, `audit-6-relecture-finale-732` (C2-6).

**En partie**
- Tableaux de #717 à #721 : « Ce qui change » et plan de chacun ; § 4 de #717 ; § 1 bis de #718. Les lignes de cas n'ont pas toutes été relues.
- `actuary-9-avis-colonne-en-plus` (§ 1 à 4) ; `actuary-7-avis-721` (§ 1 et 2) ; `audit-1-issue-717` (mineurs m-1 et m-2) ; `audit-3-issue-719` (titres des constats et vérifications exécutées).
- État final de la revue précédente : rubrique 3 (CV-19 à CV-54) et tri de #674.
- `engine_lire_triangle()` et les validateurs : commentaires d'en-tête et ordre des règles, tels que le `.tex` les décrit ; le corps n'a pas été relu ligne à ligne (il revient à `audit`, étape 7).
- `tests/tableau_series_ts.R` (données du cas `i64_dec`, moteur « avant ») ; `tests/outils_classes_simulees.R` (en-tête) ; `tests/unitaires/test_entetes_triangle.R`, l. 208-226 ; `app.R`, l. 1246-1256.

**Non lu**
- Le code du lecteur de classeur (`.xlsx_*`), hors recherche du mot `hidden`.
- Les autres pièces des deux dossiers (`audit-2`, `audit-4` à `audit-8`, `actuary-4`, `-5`, `-8`, `-10` à `-12`, `app-review-1` de C2-3 ; `actuary-4`, `-6`, `audit-3`, `-5`, `regulatory-2`, `-3` de C2-6), les scripts versés, le PDF.
- Les textes réglementaires : aucune formule n'est en jeu dans ce lot. La citation « B/C(2)(b) et B/C(3)(c) et (d) » du motif de fréquence n'a pas été relue contre le texte.
- Les corps des issues, sauf #720.

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-35 | confirmée | La règle littérale ferme le seul cas silencieux (ligne courte d'un fichier renseigné sous la diagonale) ; les cinq refus à tort ont un remède dans le motif ; visa donné en connaissance (E-29/12). |
| D-36 | confirmée | Sans effet à T = 8. Le refus au-delà de 15 années ne survient que si Excel omet les séparateurs finaux, fait toujours non vérifié ; l'essai est à joindre à la visite au poste (§ 4). |
| D-42 | confirmée sur le fond | Les deux limites ne se décident pas sur la forme. Mais « écrites » est faux pour la seconde : le vecteur en ligne à virgules décimales n'est pas au `.tex` (mineur m-1). |
| D-44 | confirmée | Refus motivé contre des σ_USP faux de 0,052 à 0,176 pour 0,048 ; triangles justes refusés nommés au visa. |
| D-45 | confirmée | Une tolérance sur le pas affaiblirait la règle contre une ligne de montants ; corriger les titres rend le même σ_USP. |
| D-46 | confirmée | Remesuré : 0,0742824485 au lieu de 0,0497764613, sans message. Aucun signal de contenu n'existe sur ce triangle (zéro recul le long des lignes comme des colonnes, dans les deux sens de lecture) ; l'aide (`app.R:1253`) et le document le disent. |
| D-47 | confirmée | Des quatre règles comparées (`actuary-3`, § 2.2), c'est la seule qui arrête les six cas mesurés sans liste de titres ; limites écrites et figées par des tests. |
| D-48 | confirmée | « V1 » ou « X1 » à sa position est la forme d'un en-tête vide de classeur ; l'effet est une détection de plus, le refus à tort demande des montants entiers consécutifs. |
| D-51 | confirmée | Contrepartie plus large qu'annoncée, mais dite au visa ; renommer la colonne rend le même σ_USP. |
| D-52 | confirmée | Titre seul refuse trop, contenu seul contredit #491 ; la règle à quatre conditions arrête tous les cas mesurés. Exception à #491 bornée et écrite. |
| D-53 | confirmée | Les tests nomment ces cas « Limite figee » et disent qu'une règle étendue change document et tableau (`test_entetes_triangle.R:216-217`). |
| D-56 | confirmée (pour `actuary`) | Ce sont des heuristiques de mise en page ; seul le refus du trapèze transposé se rattache à D(2)(e), ce que le texte dit à part. |
| D-57 | confirmée (pour `actuary`) | Seuls des refus s'ajoutent, aucun σ_USP rendu ne change ; l'audit a relu à l'identique des archives à descripteur de données et en ZIP64 (`audit-3-issue-719`). Reste l'essai d'un classeur d'Excel (§ 4). |
| D-60 | → AL-1 | Le refus de la feuille masquée est juste ; sa portée laisse les lignes et les colonnes masquées de la feuille lue. |
| D-62 | confirmée | Lu comme le même caractère en clair, déjà admis ; aucun σ_USP déjà rendu ne change. |
| D-63 | confirmée | Précaution sans valeur fausse connue, coût borné aux textes à retour chariot, remède dans le motif ; reconfirmée en connaissance des mesures. |
| D-64 | confirmée (pour `actuary`) | Forme forgée seulement, limite écrite, feuille lue nommée. À reprendre si le lecteur est rouvert pour AL-1. |
| D-78 | confirmée | Mesuré : des entiers de R proches de 1e9 rendent le σ_USP des mêmes valeurs en doubles (0,1114524114), sans avertissement de R. |
| D-80 | confirmée | Des dates déclarées qui contredisent l'appariement par rang ne peuvent pas donner un σ_USP ; le motif donne le remède du couple seulement daté autrement. |
| D-81 | confirmée | La même entrée ne peut pas être refusée sans T et calculée avec T. |
| D-82 | confirmée | Une `ts` est chronologique ; avec T, les années les plus anciennes étaient retenues. |
| D-83 | confirmée | L'outil ne sait ni la fréquence ni les dates d'un index `zoo` ; pour une `ts`, il les contrôle. L'asymétrie avec la `ts` seule est fondée. |
| D-84 | confirmée | Remesuré avec le vrai `bit64` 4.8.6 : le moteur courant rend le σ_USP des doubles dans les cinq cas essayés. |
| D-85 | confirmée | Une seule série datée ne contredit rien ; limite écrite au document. |
| D-86 | confirmée | Décomptes cohérents avec mes mesures ; deux mineurs de présentation (m-2, m-3). |
| D-88 | → AL-2 | Fait confirmé contre v4.0.0 elle-même ; « seule exception connue » est incomplet. |
| D-159 | confirmée (pour `actuary`) | Accord de la simulation remesuré pour le seul cas qui change σ_USP : mêmes valeurs avec le vrai paquet, sur trois moteurs (AL-2). |

### 1.3 Points que le brief demandait d'instruire

**σ_USP faux encore possibles sans refus.** Onze cas, dont deux ne sont pas au document.

| Cas | Voie | Signal | Mesure (faux / juste) | Au document |
|---|---|---|---|---|
| Triangle carré transposé | application | aucun | 0,0743 / 0,0498, remesuré | oui |
| Colonne d'années au titre portant un chiffre | application | avertissement de la diagonale, sans la cause | 0,0589 / 0,0476 (tableau de #718) | oui |
| Colonne en plus : titre avec chiffre, case vide, ou aucun autre titre à chiffre | application | le même | 0,0417 / 0,0476 | oui |
| Colonne en plus remplie sur les premières lignes | application | aucun | 0,0474 / 0,0476 | oui |
| Trapèze sans en-tête, première ligne en progression arithmétique | application | aucun | 0,0517 / 0,0476 | oui |
| CSV, deux fautes qui se compensent sur une ligne | application | aucun | 0,2374 / 0,1115 | oui |
| Balise `<sheet>` sans relation | classeur forgé | nom de la feuille lue | 0,4757 / 0,1115 | oui |
| Brouillon visible en première feuille | application | nom de la feuille lue | — | oui |
| Une seule série `ts` face à un vecteur | appel direct | aucun | — | oui |
| Vecteur en ligne à virgules décimales | `usp_charger()` | deux avertissements non bloquants | 0,4835 / 0,0888, remesuré | **non** (m-1) |
| **Lignes ou colonnes masquées d'un classeur** | application | aucun | séries : 0,1198 et 0,1985 / 0,1115 ; triangle : 0,0498 / 0,0476 ; mesuré | **non** (AL-1) |

Les neuf premiers sont inhérents à une lecture par position, ou demandent un fichier forgé. Aucune règle de forme ne les ferme sans refuser des fichiers justes, et les avis versés ont comparé les règles possibles, mesures à l'appui. Je les tiens pour des limites acceptables, à condition qu'elles restent écrites.

**Équilibre entre refus à tort et lecture fausse.** Le parti pris est constant : une règle de forme, un refus motivé qui donne le remède, plutôt qu'un avertissement. Il est fondé. Un refus à tort coûte quelques minutes ; un σ_USP faux et muet, dans un dossier soumis à l'ACPR, ne se rattrape pas. Les refus à tort sont mesurés, bornés, et chacun a été nommé au visa. Deux réserves :
- le parti pris n'a pas été tenu jusqu'au bout pour les lignes et les colonnes masquées (AL-1) ;
- aucun fichier écrit par Excel n'a été essayé, alors que C2-3 ajoute trois règles sensibles à l'outil qui écrit le fichier (archive, attribut `state`, longueur des lignes d'un CSV). L'essai est déjà décidé, au poste, avec #678 (tri de #674 du 26/12/2026) : je ne le rouvre pas, je demande qu'il nomme ces formes (§ 4).

**Signalements 1 et 2 d'`actuary-1b`.** Aucun ne touche le visa de #732. Le graphique du triangle `mts` ne change ni σ_USP ni verdict (m-3). Pour les lignes non détaillées, la ligne du visa dit que des `ALERTE` et `ECHEC` apparaissent, « ceux des mêmes montants en nombres ordinaires » ; je l'ai vérifié à T = 5 : Pitman est en `ECHEC` (p = 0,3667) sur les doubles (m-2).

## 2. Constats de version

### AL-1 — Les lignes et les colonnes masquées d'un classeur sont lues et calculées sans message

- **Nature** : défaut, **majeur**. Même famille que CV-28 (première feuille masquée), que la séance du 26/12/2026 a classé défaut majeur. À défaut, c'est au moins une limite non déclarée.
- **Importance** : normale.
- **Objet** : D-60 (portée du visa de #720). Code : `engine_lire_xlsx()` et le contrat d'admission, `R/engine.R:12980` ; `.xlsx_fichier_feuille()`, `R/engine.R:11217`. Document : `docs/latex/doc_tests_usp.tex`, l. 5875-5882 et 6033-6043.

**Constat et preuve.**

1. *Vérifié.* Le moteur ne lit l'état masqué que pour la feuille. `grep -n -i "hidden" R/engine.R` ne rend que les lignes 11267 et 11274, toutes deux sur l'attribut `state` de `<sheet>`. Le document, les ADR, `CONTEXT.md` et `docs/revues/` ne disent rien des lignes ou colonnes masquées (recherche de « ligne(s) masquée(s) », « colonne(s) masquée(s) », `hidden="1"`, « filtre »).
2. *Vérifié, mesure.* Quatre classeurs écrits par openpyxl 3.1.5 à partir de `tests/donnees/donnees_ln.csv` et de `tests/donnees/triangle_mw.csv` ; lignes masquées par `ws.row_dimensions[k].hidden = True`, colonnes par `ws.column_dimensions[c].hidden = True`, ce qui écrit `<row r="2" hidden="1">` et `<col hidden="1" … min="8" max="8"/>` (XML relu). Lecture par la voie de l'application : `engine_lire_donnees_csv(engine_lire_xlsx(f))` ou `engine_lire_triangle(engine_lire_xlsx(f))`, puis `run_engine()` (primes : `segment = 1, annexe = "II", nature_donnees = "brutes"` ; réserve n° 2 : `segment = 1, annexe = "II"` ; `date_reference = "2026-12-31", B = 99`).

| Classeur | Vu dans le tableur | Lu par l'outil | σ_USP | Crédibilité | Erreurs, avertissements de lecture |
|---|---|---|---|---|---|
| Témoin : le jeu de contrôle | 8 années | 8 années | 0,1114524114 | 59 % | 0, 0 |
| Deux années plus anciennes en lignes masquées, puis le jeu de contrôle | 8 années | 10 années | **0,1198444416** | 74 % | 0, 0 |
| Filtre sur une colonne « segment », sans colonne `t` : 8 lignes d'un autre segment masquées, puis le jeu de contrôle | 8 années | 16 années | **0,1985377623** | 100 % | 0, 0 |
| Triangle de contrôle 8 × 8, colonnes `j6` et `j7` masquées | trapèze 8 × 6, celui de `triangle_mw_trapeze.csv` | triangle 8 × 8 | **0,0497764613** (partie visible : 0,0475797067) | 59 % | 0, 0 |

   Commandes : `LC_ALL=C.UTF-8 Rscript m1.R` (séries, 9 s) et `Rscript m6.R` (triangle). Sortie, pour le troisième classeur : `n lu = 16 ; erreurs = 0 ; avert. lecture = 0` puis `ok = TRUE ; n = 16 ; T = 16 ; sigma_usp = 0.1985377623`, sans aucun avertissement du moteur : à T = 16, même ceux de crédibilité partielle et de petite taille disparaissent.
3. *Hypothèse.* Excel écrit ce même attribut `hidden="1"` sur les lignes qu'un filtre automatique ou un groupe replié cache. C'est ma connaissance du format ; je ne l'ai pas vérifié sur un classeur d'Excel. Un résumé de moteur de recherche va dans ce sens (bogue 99913 de LibreOffice : le format ne distinguerait pas une ligne filtrée d'une ligne masquée à la main, seul l'attribut `hidden` existant), mais la page n'a pas pu être lue d'ici : je ne la cite pas comme source lue. L'attribut est un booléen de schéma XML : une règle devrait reconnaître `1` et `true`.
4. *Non vérifié.* Un triangle à lignes masquées ; une série dont une colonne lue est masquée.

**Ce que cela change.** Un utilisateur qui masque d'anciennes années, ou qui filtre un tableau de plusieurs segments, voit huit années dans son tableur ; l'outil en calcule dix ou seize. σ_USP change, et le facteur de crédibilité avec lui, jusqu'à la crédibilité pleine. Pour un triangle dont les dernières années de développement sont masquées, l'outil calcule le triangle entier et non le trapèze visible. C'est le risque que #720 a voulu fermer : des données calculées qui ne sont pas celles que l'utilisateur voit. Protections d'aujourd'hui, toutes à la charge de l'utilisateur : pour une série, le statut d'import donne le nombre d'années importées (`app.R:1705`) et le champ T est posé à ce nombre ; la grille montre les lignes lues. Avec une colonne `t`, deux segments empilés sont refusés pour années en double (lecture du document, l. 5837 ; non mesuré) ; des années anciennes masquées ne le sont pas.

**Solutions.**
1. **Refuser** un classeur dont la feuille lue porte une ligne masquée ayant une valeur, ou une colonne masquée que l'outil lit (colonne du triangle ; `t`, `xt` ou `yt` d'une série) ; le motif les nomme et dit de les afficher ou de les supprimer. Effet : le cas est fermé, comme pour la feuille masquée. Coût : une règle de plus au contrat, ses tests, un tableau avant / après et un visa (des σ_USP rendus deviennent des refus), l'ADR 0020 annoté, une phrase au document. Refus à tort : un classeur dont les lignes ou colonnes masquées sont voulues ; il suffit de les afficher.
2. **Avertir sans refuser** : lire, et rendre un avertissement de lecture qui nomme les lignes et colonnes masquées. Effet : un signal à l'import, aucun σ_USP rendu ne change. Coût voisin de la solution 1, visa de σ_USP en moins. Plus faible, et incohérent avec la feuille masquée, refusée.
3. **Maintenir et écrire la limite** : une phrase au document, à côté du brouillon visible, et une dans l'aide de l'import. Aucun code du moteur. Le risque demeure.
4. **Solution 3 maintenant, solution 1 dans la version suivante**, par une issue.

**Avis du relecteur.** Solution 1. Elle applique la règle que le mainteneur a déjà retenue pour la feuille masquée, et le cas me paraît plus fréquent qu'une première feuille masquée : filtrer ou masquer des lignes est un geste courant. Une colonne masquée que l'outil ne lit pas (colonne d'aide à côté d'une série) doit rester sans effet : la refuser ferait trop de refus à tort. Si le mainteneur ne veut pas rouvrir le moteur avant l'étiquette, la solution 4 est le minimum : la limite ne peut pas rester non écrite.

### AL-2 — Numéro 4.1.0 : deux σ_USP corrigés pour une entrée que 4.0.0 admettait, et non un seul

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-88 (ADR 0024, annotation du 31/12/2026, points 4 et 5), en lien avec D-87 (numéro gardé, à confirmer au gel).

**Constat et preuve.**

1. *Vérifié, mesure.* Le σ_USP corrigé de #732 est exact, et il l'est contre v4.0.0 elle-même. Le tableau visé le mesurait contre `5bdf406c`, avec une classe simulée. Rejoué avec le vrai paquet `bit64` 4.8.6, `xt` en `integer64` (volumes arrondis) et `yt` = pertes + 0,37, mêmes paramètres qu'en AL-1 :

| Moteur | md5 de `R/engine.R` | `xt` en `integer64`, `yt` décimale | Mêmes valeurs en doubles | Doubles, `yt` tronquée |
|---|---|---|---|---|
| v4.0.0 | `393cfe9d…` | **0,1106439252** | 0,1112067739 | 0,1106439252 |
| `5bdf406c` | `e2b23f07…` | 0,1106439252 | 0,1112067739 | 0,1106439252 |
| `f6c08ce5` | `62876914…` | **0,1112067739** | 0,1112067739 | 0,1106439252 |

   Commande : `LC_ALL=C.UTF-8 Rscript m4.R`, 25 s. 4.0.0 rendait bien le σ_USP des pertes tronquées. Le cas miroir (`yt` en `integer64`, `xt` décimale) ne change pas de σ_USP (0,1109075093 sous v4.0.0 comme sous le moteur courant, `m3.R`).
2. *Vérifié, mesure.* Un second σ_USP est corrigé dans l'intervalle, par une fonction du moteur, pour un fichier que les deux versions lisent sans refus. Fichier de vecteurs en ligne sous leurs années, six lignes de blancs au-dessus, lu par `usp_charger()` puis calculé :

| Moteur | Valeurs lues | σ_USP |
|---|---|---|
| v4.0.0 (`393cfe9d…`) | 16 (les années, puis les montants) | **0,0866195292** |
| `f6c08ce5` | 8 | **0,1114524114** |

   Commande : `LC_ALL=C.UTF-8 Rscript m5.R`. C'est le § 4 du tableau de #717, visé le 29/12/2026 (« un fichier de vecteurs lu faux devient juste, hors application »).
3. *Vérifié, lecture.* L'ADR 0024 écrit : « hors d'eux, une seule exception est connue, le σ_USP corrigé du point 4 » (annotation du 31/12/2026, point 5, l. 426). Sa condition s'énonce « tout appel valable sous 4.0.0 le reste, avec le même résultat » (l. 207), sans borner « appel » à `run_engine()`. Le précédent « lecture des fichiers » de l'ADR 0023 (annotation du 27/12/2026) ne tranche que le fichier **refusé** à la lecture, non le fichier lu autrement. Le cas (a) de cet ADR, « valeurs changées, sans refus nouveau », y est dit ouvert.

**Ce que cela change.** Rien dans les résultats. Au gel (#678), le mainteneur confirme 4.1.0 sur une liste d'exceptions à montrer ; cette liste compte deux σ_USP corrigés, tous deux en appel direct, aucun par l'application. Un utilisateur de 4.0.0 passé par `usp_charger()` sur un tel fichier avait un σ_USP calculé sur seize « années ».

**Solutions.**
1. **Maintenir 4.1.0 et compléter la liste** : l'ADR 0024 est annoté (deux exceptions, la seconde par `usp_charger()`), et le message de l'étiquette les nomme. Coût : une annotation. Effet : le gel se prononce sur la liste entière.
2. **Maintenir 4.1.0 et borner la condition à `run_engine()`** : une annotation de l'ADR 0023 dit qu'un fichier lu autrement par un lecteur du moteur relève du précédent « lecture des fichiers ». Coût : une annotation ; la question sur le cas (a) reste à poser pour `integer64`.
3. **Rouvrir le rang** (5.0.0). Non recommandé : ce sont deux corrections de défauts, sur un domaine étroit, que l'ADR 0023 range sous « correctif » quand elles sont seules.

**Avis du relecteur.** Solution 1, avec la précision de la solution 2. Sur le fond actuariel, les deux corrections sont justes : 4.0.0 rendait un résultat faux, 4.1.0 rend celui des valeurs fournies. Elles ne justifient pas un rang majeur. Mais la question du 31/12 sur le numéro ne nommait aucune des deux, et l'ADR n'en compte qu'une : la confirmation au gel doit porter sur les deux.

## 3. Défauts mineurs

- **m-1.** `docs/latex/doc_tests_usp.tex:5826` (et `:6387`, paragraphe d'`usp_lire_vecteur()`) : la limite du vecteur en ligne à virgules décimales n'est pas écrite, alors que D-42 la dit écrite et qu'`audit-1-issue-717.md` (m-1) la demandait. Remesuré : `104,2,102,25,…` est lu en dix valeurs, `ok = TRUE`, σ_USP = 0,4835391791 au lieu de 0,0888170304, avec deux avertissements non bloquants (ratio, amplitude des volumes).
- **m-2.** `docs/tableaux/20261231-issue732-series-ts.md`, section 3 : le détail des lignes changées n'est donné que pour un des trois cas (23 lignes à T = 5 et 26 lignes du cas corrigé en décompte seul).
- **m-3.** Même fichier, ligne « Graphique des réserves du triangle `mts` : indisponible → tracé » : absente de l'introduction et de la ligne E-31/12 (visa de #732).
- **m-4.** `R/engine.R:14521-14527` : l'avertissement des cellules sous la diagonale dit ces cellules « ni lues par le calcul » et n'évoque que des valeurs projetées. Dans les limites restantes (colonne étrangère au titre portant un chiffre), le haut de la colonne est lu ; le signal égare, ce qu'`actuary-9` relevait (§ 1).
- **m-5.** `docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-718.md:36` : « avec des années non consécutives : ces colonnes ne sont pas reconnues » n'est plus vrai quand un autre titre porte un chiffre (seconde extension). Fichier visé, figé ; le `.tex` (l. 5165-5166) est juste.
- **m-6.** `docs/feuille-de-route.md:6168` : la ligne E-31/12 (#732, ordre) cite 0,0968, mesuré sur `donnees_ln_interieur.csv` ; le tableau visé donne 0,0888 pour le même défaut sur `donnees_ln.csv`. Les deux jeux ne sont pas nommés.
- **m-7.** `docs/latex/doc_tests_usp.tex:5211-5222` : une série `ts` dont une borne n'est pas finie est lue par rang, sans contrôle de période (`R/engine.R:13284-13286`) ; la limite n'est pas écrite.

## 4. Questions pour un autre relecteur

- **`architect`** — *visite au poste (#674, #678).* Le tri du 26/12/2026 y renvoie les « classeurs Excel ». Depuis, C2-3 a posé trois règles sensibles à l'outil qui écrit le fichier. La visite devrait nommer : un classeur de séries et un de triangle enregistrés par Excel (archive, `state`) ; un triangle d'au moins seize années enregistré en CSV par Excel (séparateurs finaux, D-36) ; un CSV à « ; » ; un classeur filtré (AL-1, point 3).
- **`architect`** — *AL-2.* Le sens du mot « appel » dans la condition de l'ADR 0024, et la place de la précision (ADR 0023 ou 0024).
- **`audit`** (étape 7) — *AL-1.* Le contrat fermé contrôle les attributs de `<c>`, non ceux de `<row>` ni de `<col>`. D'autres attributs cachent-ils des données à l'utilisateur (groupe replié, `zeroHeight` de `<sheetFormatPr>`) ? Où poser la règle ?
- **`audit`** — `engine_lire_csv()` : un guillemet au milieu d'un champ non cité, que `count.fields()` et `read.csv()` pourraient lire différemment. Non instruit ici.
- **`app-review`** — l'aide de l'import ne dit rien des lignes et colonnes masquées. Le statut d'import d'une série donne le nombre d'années importées (`app.R:1705`) ; celui d'un triangle donne-t-il ses dimensions ?
- **`regulatory`** — la citation du motif de fréquence (`R/engine.R:13316-13318`) n'a pas été relue par moi.

## 5. Retour

- **Statut** : `partiel`. La théorie du lot est lue en entier et chaque décision a son verdict ; les deux dossiers de pièces, les tableaux de #717 à #721 et le code des validateurs ne sont lus qu'en partie (§ 1.1).
- **Résultat** : 25 décisions confirmées, 2 renvoyées (D-60 → AL-1, D-88 → AL-2) ; 2 constats ; 7 défauts mineurs.
- **Preuves**
  - *Vérifiées, par mesure* (un processus R à la fois, moins de 30 s chacune ; scripts hors dépôt dans `/tmp/claude-0/s/250433500012/scratchpad/al/`, à verser avec ce rapport : `mk.py`, `mk2.py`, `m1.R` à `m6.R`) :
    - `m1.R` et `m6.R` : lignes et colonnes masquées (AL-1) ;
    - `m1.R` aussi : Pitman à T = 5 sur doubles (`ECHEC`, p = 0,3667 ; σ_USP = 0,1196520418, celui du tableau) ;
    - `m2.R` : vecteur en ligne à virgules décimales (m-1) ; triangle carré transposé et décompte des reculs (D-46) ;
    - `m3.R` : `integer64` réel sous v4.0.0 et sous le moteur courant, cinq formes ; entiers de R proches de 1e9 (D-78) ;
    - `m4.R` et `m5.R` : les deux σ_USP corrigés, contre v4.0.0 (AL-2).
  - *Vérifiées, par lecture* : citations du `.tex`, du moteur, des ADR 0023 et 0024 et de la feuille de route données avec leur ligne.
  - *Reprises des pièces, non remesurées* : les σ_USP des limites déclarées autres que le carré transposé ; les décomptes des tableaux de #717 à #721.
  - *Hypothèses* : Excel marque `hidden="1"` les lignes filtrées (connaissance du format et résumé de recherche, aucune page lue) ; Excel omet les séparateurs finaux d'un CSV par blocs de seize lignes (de mémoire, la fiche de Microsoft n'ayant pas pu être consultée).
  - *Non vérifiés* : triangle à lignes masquées ; série à colonne lue masquée ; tout fichier écrit par Excel.
- **Charge** : six processus R successifs, jamais deux à la fois, 5 à 28 s chacun, environ 85 s au total. Si le « deux au plus » du brief visait le nombre de mesures et non leur durée, je l'ai dépassé.
- **Paquet installé pour la mesure** : `bit` et `bit64` 4.8.6, depuis le CRAN, dans `/tmp/claude-0/s/250433500012/scratchpad/al/lib/`, hors du dépôt et hors de la bibliothèque de R.
- **Informations manquantes** : un classeur et un CSV enregistrés par Excel. Deux sources n'ont pas pu être lues, leurs hôtes étant hors des domaines réseau autorisés de la session : `learn.microsoft.com` (fiche de Microsoft sur les séparateurs omis par blocs de seize lignes) et `bugs.documentfoundation.org` (bogue 99913). Les autoriser dans les réglages réseau de la session permettrait de les lire. Résultats de recherche vus sans lecture des pages, donc non cités comme sources : <https://www.libreoffice.org/bugzilla/show_bug.cgi?id=99913> et <https://gitlab.com/okapiframework/okapi/-/issues/502>.
- **Décisions non résolues** (mainteneur) : AL-1, choix entre refus, avertissement et limite écrite ; AL-2, liste montrée au gel pour confirmer 4.1.0.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4)
  - changement de résultat, si la solution 1 d'AL-1 est retenue : des σ_USP rendus deviendraient des refus ;
  - écart à un ADR accepté : la phrase « une seule exception est connue » de l'ADR 0024 (AL-2) ;
  - question qu'aucun test ni aucune source disponible ne tranche : le comportement d'Excel.
  - Aucun désaccord avec `audit` ni avec un autre expert.
- **Constats hors périmètre** : aucun au-delà d'AL-1, qui relève du critère E1 de l'ADR 0018 (effet sur σ_USP ; preuve : mesure du § 2).
- **Prochaine action recommandée** : porter AL-1 et AL-2 en séance, chacun par sa question ; joindre à #678 la liste d'essais du § 4.
