*Rédigé par l'agent `regulatory` (IA), revue de version 4.0.0, étape 4, consultation « annexe XVII, paramètres standard et sources », le 23/12/2026.*

# Relecture de fond : annexe XVII, paramètres standard et sources

**Réponse à la question « ce que calcule l'outil est-il exactement ce que prescrit le texte ? »** Oui, pour les trois méthodes et pour toute date de référence admise. Je l'ai recalculé par une transcription indépendante du texte (§ 1.4). Aucun σ_USP n'est à changer.

En revanche, la documentation se trompe sur trois points qui touchent la méthode de réserve n° 2, dont un important :

- **l'acte qui a corrigé la formule de la MSEP est identifié** : c'est le règlement délégué (UE) 2016/467, publié au Journal officiel. Le document, l'ADR 0005 et le moteur disent qu'il ne l'est pas, et que la formule appliquée n'a donc pas de publication qui fasse foi (RX-1) ;
- l'écart chiffré entre cette formule et celle de 2015 est donné dans le mauvais sens (RX-2) ;
- la formule de σ̂²_j est présentée comme une transcription littérale, alors qu'elle corrige sans le dire une borne imprimée fautive (RX-3).

S'y ajoutent deux décisions à reconfirmer : la veille réglementaire depuis la fermeture de #463 (RX-4), et la lecture large de « pour ce segment précis », qui s'applique à partir du 30.1.2027 (RX-5).

---

## 1. Couverture

### 1.1 Ce qui a été lu

| Source | Lecture |
|---|---|
| Version consolidée du 14.11.2024 (xhtml) : annexe XVII, sections A, B, C, D et G | en entier ; formules lues en rendu graphique (51 images de B, C et D extraites du fichier, agrandies pour D) |
| Même version : art. 218 à 220 ; annexes II et XIV | en entier |
| Même version : art. 19, 116, 117, 147, 148, 149 | paragraphes cités par le `.tex` |
| JOUE L 12 du 17.1.2015 (PDF) | p. 230, 269, 272 à 278 et 282 en image ; art. 218 à 220 (p. 142-144) comparés mot à mot au consolidé |
| Règlement délégué (UE) 2026/269 (PDF) | art. 1er, points 29) et 39), liste des annexes modifiées (points 131 à 148) et art. 2, par extraction de texte ; formule de `Adjust(NP,s)` non relue à l'image |
| Règlement délégué (UE) 2016/467 (JO L 85 du 1.4.2016, Office des publications) | annexe I, **p. 18, en image** ; art. 3 |
| Rectificatifs de 2015/35, R(01) à R(13) (Office des publications) | recherche des mentions de l'annexe XVII, dans une ou deux des langues publiées, dont le français chaque fois qu'il existe : aucune ne porte sur la formule de D(5) ; R(14), roumain et slovène, non lu |
| JOUE L 12, version anglaise | p. 277 en image, p. 278 (formule de σ̂²_j) en image |
| `docs/latex/doc_tests_usp.tex` | l. 2539-3070, 3955-4706 et 16051-16755 en entier ; hors de ces plages, passages qui citent le règlement, trouvés par `Grep` (objet du document, contrôles de données, H1 à H4, M1 à M6, vérifications, bibliographie) |
| `R/engine.R` | données réglementaires (l. 41-560), `usp_pi()`, `usp_noyau()`, `usp_objectif()`, `usp_parametre()`, `usp_parametre_standard()`, `mw_ajuster()`, `mw_msep()`, `mw_parametre()`, `.mw_simulation_sigma_direct()` |
| `.claude/rules/moteur.md` ; matrice du 29/11 ; contrôle de #620 ; rapports du correctif #641 ; relevé 3b de JS3 ; `v4.0.0.txt` ; issues #620 et #641 ; PR #640 et #643 | en entier |
| ADR 0005, ADR 0019 | en grande partie (ADR 0005 : corps, amendement, annotations des 8, 13, 21 et 22/11 ; annotation du 26/11 lue par ses effets dans le code et le rapport du 26/11) |
| README et visa de JS3, issue #463, synthèse de S11 | en partie |
| PR #623, #633 et #639 ; issues non nommées ci-dessus | **non lues** : ce qu'elles décident a été lu dans les rapports versés |

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-1 | confirmée (côté règlement) | Le règlement ne dit rien de la simulation des tests. Le code ne donne l'estimateur direct qu'au tirage (`R/engine.R:16867-16868`) ; la MSEP observée et celle de chaque réplication gardent la règle de minimum (`:16900`, `:18376`). Le `.tex` dit « convention de l'outil, non réglementaire » (l. 6742). |
| D-85 | confirmée | Les limites énoncées sont exactes. L'étiquette ne reprend pas l'affirmation fausse de RX-1, mais elle vise un PDF qui la contient : la prochaine étiquette devra le dire. |
| D-87 | confirmée | La seconde ligne de D(5)(d)(ii) est indexée sur j = J−1, sans condition sur I. La règle s'applique donc aussi au trapèze. |
| D-88 | **en partie → RX-1, RX-3, RX-5** | Aucun écart de calcul, je le confirme. Mais « pour chaque formule, le `.tex` est fidèle au rendu graphique » est inexact (RX-3), et la matrice reprend l'acte « non identifié » (RX-1). Interprétations : § 1.3. |
| D-89 | confirmée | L'art. 149(3)-(5) prescrit bien un autre écart-type « en lieu et place » de l'annexe XIV. Le point était mineur et sans effet sur les cas de référence ; le séparer de S11 était justifié, et il a été traité (A5). |
| D-107 | confirmée | Application exacte d'E11. Vérifié le 23/12 : page de l'AEAPP inchangée (« Last updated on: 8 September 2026 »), 13 actes modificatifs et 12 consolidations, comme au 30/11. |
| D-108 | confirmée | Ne pas dater une source non consultée ce jour-là est la seule écriture exacte. |
| D-109 | **→ RX-4** | Fermer l'issue était possible ; mais plus rien ne porte la veille dont dépend l'absence de borne supérieure de date. |
| D-110 | confirmée, avec réserve | La liste est bonne. Elle aurait pu trouver RX-1 : elle contrôle l'existence des actes modificatifs, non leur contenu sur l'annexe XVII. |
| D-111 | confirmée | La base LEGI de la DILA est la source des données de Légifrance ; le PDF de l'ACPR est identique à l'octet près. Le substitut est déclaré et n'a pas déplacé la date. |
| D-112 | confirmée | C(2)(e)(i) écrit « le montant […] est en relation linéaire proportionnelle », sans « attendu ». Le `.tex` (l. 4012-4018) distingue le texte de la lecture. Prise à la lettre, la relation du montant lui-même viderait de sens (ii) et (iii). |
| D-113 | confirmée, renforcée | Le rectificatif R(11) (C4) montre que la version **anglaise** de 2015 portait déjà « the variance of the amount ». L'absence du mot en français était un défaut de cette version, corrigé en 2022. `sec:h2` cite les deux rédactions. |
| D-114 | confirmée | La présente relecture couvre tout le périmètre de la revue avant remise. La règle garde à part la revue due « après toute correction de formule » : elle s'appliquera à RX-3 si le passage est réécrit. |

### 1.3 Interprétations que la matrice du 29/11 n'avait pas rouvertes

| Interprétation | Avis |
|---|---|
| Facteur NP **standard** sur données nettes (art. 117(3), 148(3)) | confirmée : le paramètre à remplacer est celui de l'art. 117(2)(a), dont la valeur standard est le produit par le facteur de l'art. 117(3) |
| Durée de crédibilité = profondeur T retenue (G(3)(a)-(b)) | confirmée : B(3)(b) et G(3)(a) emploient les mêmes mots ; la troncature est restituée et à justifier |
| Bornes de γ (−12 ; 3) et refus sans optimum certifié | confirmée : bornes numériques déclarées comme telles, le texte ne bornant que δ |
| Refus du triangle totalement dégénéré, refus de R̂ ≤ 0 | confirmées : décisions de l'outil, déclarées, toutes deux du côté prudent |
| Cas σ̂²_{J−3} = 0 : lecture littérale, minimum nul | confirmée ; le document dit que cette lettre est moins prudente qu'un repli |
| Convention (B) du trapèze | confirmée, et **mieux fondée** qu'écrit : la limite (i) du document (formule « sans effet juridique propre ») tombe avec RX-1 |
| 2026/269 : la date de référence du calcul fixe le texte | confirmée |
| 2026/269 : refus si une couverture pour développements défavorables qualifiante est déclarée | confirmée : la question reste ouverte et le refus ne fabrique aucune valeur |
| 2026/269 : « pour ce segment précis » lu de façon inclusive | **à reconfirmer → RX-5** |

### 1.4 Contrôles chiffrés (*vérifiés*)

Transcription écrite d'après les images, comparée à `run_engine()` (`LC_ALL=C.UTF-8`, R 4.3.3, B = 99) :

- **B et C** : dix cas (deux jeux, segments II-1, II-2, XIV-1 et XIV-4, données brutes et nettes) ; écart relatif sur σ_USP d'au plus 3,7e-8, dû à la précision de mon optimiseur ;
- **D** : carré 8 × 8, σ_USP = 0,0497764613 ; trapèze 8 × 6, σ_USP = 0,0475797067 ; écart relatif 2,2e-16 ;
- **annexes et barèmes** : 24 écarts-types sur 24 (annexe II), 8 sur 8 (annexe XIV), 11 sur 11 (G(1)), 6 sur 6 (G(2)) ; affectation des barèmes exacte pour les 16 segments ; facteurs NP exacts ;
- **date de référence** : refus au 31.12.2019 ; texte « 2019/981 » du 1.1.2020 au 29.1.2027 ; texte « 2026/269 » à partir du 30.1.2027 ; déclarations exigées et refus conformes.

---

## 2. Constats de version

### RX-1 — L'acte qui a corrigé la formule de la réserve n° 2 est publié au Journal officiel ; le document dit qu'il est introuvable

- **Nature** : défaut, **majeur**. **Importance** : **haute** (fondement juridique de la formule de la méthode n° 2 dans le dossier).
- **Objet** : ADR 0005 ; `docs/latex/doc_tests_usp.tex` l. 2554-2558, 16107-16123 et 16478-16481 ; `R/engine.R` l. 13509-13513 et 14390-14395 ; D-88.
- **Constat et preuve** (*vérifié*) :
  - Le `.tex` écrit : « l'acte correcteur n'est pas identifié » (l. 2556), « L'acte qui a opéré cette correction n'est pas identifié à ce jour » (l. 16109-16110). Il en tire que la formule appliquée « n'est pas une publication paginée du Journal officiel » (l. 16118-16119) et que le résultat sur un trapèze repose sur une « référence de lecture sans effet juridique propre » (l. 16479-16480).
  - Le règlement délégué (UE) **2016/467** de la Commission du 30 septembre 2015, **annexe I, point 2), JO L 85 du 1.4.2016, p. 18**, dispose : « à la partie D, paragraphe 5, la première phrase et la première formule sont remplacées par le texte suivant ». La formule imprimée à cette page est, terme à terme, celle du consolidé et de `mw_msep()`. L'acte est entré en vigueur le lendemain de sa publication (art. 3), donc bien avant la borne du domaine de l'outil (1.1.2020).
  - Source : `http://publications.europa.eu/resource/celex/32016R0467` (PDF français, page lue en image). Indice qui y mène : dans la consolidation du 2.4.2016, l'image de la formule se nomme `L_2016085FR.01001802`, soit JO L 85, p. 18.
  - C'est l'acte M1, que le `.tex` cite déjà pour B(2)(c) et B(2)(d) (l. 2950). Le consolidé a oublié d'en porter le marqueur en D(5). L'ADR 0005 avait relevé un « marqueur ►M1 visible dans le rendu PDF », puis l'a écarté parce que le xhtml ne le confirmait pas ; la recherche s'est ensuite limitée aux cinq rectificatifs.
- **Ce que cela change** : aucun calcul. Mais le dossier affirme que la formule d'une méthode entière n'a pas de base publiée connue, ce qui est faux et ouvre une objection sans objet : la formule de 2015, elle publiée, donne sur le triangle de contrôle un σ_USP plus élevé (0,0507 contre 0,0498). En réalité, la formule de 2015 est remplacée depuis le 2.4.2016 et celle de l'outil fait foi.
- **Solutions** :
  1. **Corriger partout** : `.tex` (trois passages, plus l'acte à ajouter à la bibliographie), annotation de l'ADR 0005, commentaires du moteur et des tests (`test_merz_wuthrich.R` l. 7, `test_calibration.R` l. 31), et verser le PDF de l'acte à la racine comme les autres textes. Coût : une issue, `docwriter`, `architect` et un commit de commentaires, sans changement de résultat.
  2. **Corriger le `.tex` et l'ADR seulement**, les commentaires du code au prochain commit qui y touche. Moins cher, mais le moteur relu par l'ACPR contredirait le document.
  3. **Laisser en l'état** : le dossier garde une affirmation fausse sur sa propre base légale.
- **Avis du relecteur** : solution 1. C'est la correction la plus utile de cette relecture, et elle renforce le dossier. Projet d'issue au § 6.

### RX-2 — Le document donne à l'envers l'écart entre la formule appliquée et celle de 2015

- **Nature** : défaut, **majeur** (le document contredit la mesure qu'il cite). **Importance** : normale. Lié à RX-1.
- **Objet** : `docs/latex/doc_tests_usp.tex` l. 20890-20892.
- **Constat et preuve** (*vérifié*) :
  - Le `.tex` écrit que `msep_matrice`, donc la formule appliquée, « s'écarte de +49, +15 et +55 % du libellé publié en 2015 et de −27, −44 et −22 % d'une transcription fautive ».
  - La mesure d'origine dit l'inverse : « ecart relatif **du libelle 2015 a la MSEP** +49 % / +15 % / +55 % » (`tests/unitaires/test_merz_wuthrich.R`, commentaire qui précède la vérification « s'ecarte d'au moins 1e-3 » de #50).
  - Recalculé sur le triangle de contrôle : formule appliquée 39 798,03, formule de 2015 45 811,17. La formule appliquée est donc **13,1 % en dessous** de celle de 2015, et non 15 % au-dessus. De même, elle est 77,8 % au-dessus de la transcription fautive, et non 44 % en dessous.
- **Ce que cela change** : un lecteur conclut que l'outil est plus prudent que le texte de 2015, alors qu'il l'est moins sur ces trois triangles. C'est le seul endroit du `.tex` où j'ai trouvé cet écart chiffré.
- **Solutions** :
  1. **Inverser la phrase** : « le libellé de 2015 s'écarte de +49, +15 et +55 % de `msep_matrice`, la transcription fautive de −27, −44 et −22 % ». Une phrase à changer, chiffres inchangés.
  2. Faire de même et ajouter l'effet sur σ_USP du triangle de contrôle (0,0507 contre 0,0498), en renvoyant à l'acte de RX-1.
  3. Retirer les pourcentages : on perd une preuve que la vérification détecte ces erreurs.
- **Avis du relecteur** : solution 2, dans le même passage que RX-1.

### RX-3 — La formule de σ̂²_j est dite « transcription littérale », mais elle corrige sans le dire une borne imprimée fautive

- **Nature** : défaut, **majeur** (écart à la source non déclaré, dans une formule réglementaire). **Importance** : normale. Aucun effet sur un résultat : la gravité tient à la seule fidélité annoncée au lecteur.
- **Objet** : `docs/latex/doc_tests_usp.tex` l. 16093-16096 et 16132-16136 ; liste des anomalies du texte l. 3046-3067 ; `docs/revues/20261112-lecture-d2e-540/regulatory-lecture-d2e-d4-d5.md:28` ; D-88.
- **Constat et preuve** (*vérifié*) :
  - Le texte imprime la borne supérieure de la somme de D(5)(d)(ii), première ligne, comme **I − i − 1**, et non I − j − 1. C'est le cas dans le consolidé, dans le JOUE français (p. 278) et dans le JOUE anglais (p. 278).
  - Mesure sur l'image du consolidé (804 × 169 pixels) : dans la borne, la lettre s'arrête à la ligne de base (lignes 28 à 50, comme le « I » et le « 1 »). Dans la même image, le « j » de C(i,j) et celui du diviseur descendent sous la ligne de base de 6 et 12 pixels.
  - Le `.tex` écrit I − j − 1 et annonce une transcription « sous leur forme imprimée », qu'un relecteur doit pouvoir « comparer au texte terme à terme ». La liste des anomalies rédactionnelles ne mentionne pas celle-ci. La lecture de `regulatory` du 12/11 notait à tort « se lit I−j−1 ».
- **Ce que cela change** : rien au calcul. I − j − 1 est la seule lecture qui ait un sens : une borne ne peut dépendre de l'indice de sommation, et le diviseur I − j − 1 comme la borne de f̂_j la confirment. Mais un contrôleur qui compare les formules trouvera un écart que le document ne signale pas, sur la grandeur qui alimente toute la MSEP.
- **Solutions** :
  1. **Ajouter une phrase** après la formule et une ligne à la liste des anomalies : borne imprimée I − i − 1 dans les deux versions, lue I − j − 1, avec les deux raisons. Coût minime.
  2. Imprimer la formule telle quelle, puis donner la lecture : plus littéral, mais une formule fausse apparaît dans le document.
  3. Ne plus dire « littérale » pour cette formule : on perd la précision.
- **Avis du relecteur** : solution 1. Le moteur (`R/engine.R:13880-13886`) est à garder tel quel.

### RX-4 — Depuis la fermeture de #463, plus rien ne porte la veille dont dépend l'outil

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-109 ; `R/engine.R` l. 79-80 et 190-191 ; ADR 0019 l. 54 et 147.
- **Constat et preuve** :
  - *Vérifié* : l'outil n'a pas de borne supérieure de date. Le code l'assume parce qu'« un acte posterieur ne se voit que par la veille (issue #463) » ; l'ADR 0019 dit la même chose. Cette issue est fermée depuis le 01/12, et #504, l'autre issue de la règle de veille (ADR 0018, l. 39 : relecture « le jour de chaque PDF de fin de branche »), l'est aussi. Aucune issue n'est ouverte (feuille de route, point du 23/12).
  - *Vérifié* : le PDF du 23/12 (PR #643) a été commité sans qu'une veille figure au corps de la PR. *Hypothèse* : elle n'a pas été faite.
  - *Vérifié* le 23/12 : rien de nouveau. Il n'y a donc aucune conséquence à ce jour.
  - *Vérifié* : ni `CLAUDE.md` ni `docs/agents/` ne contiennent le mot « veille ».
- **Ce que cela change** : un nouvel acte ou la date d'application des orientations de 2025 pourrait passer inaperçu, et l'outil continuerait d'accepter la date sans avertir. Le risque croît avec l'entrée en application de 2026/269, dans cinq semaines.
- **Solutions** :
  1. **Écrire la règle de veille dans `CLAUDE.md`** (quand, quelles sources, où la consigner) et y faire renvoyer le moteur et l'ADR au lieu de #463. Coût : quelques lignes, sans issue permanente.
  2. Rouvrir une issue de veille permanente : simple, mais elle reste ouverte sans fin.
  3. Ajouter au moteur un avertissement au-delà d'une date de dernière vérification : protège l'utilisateur, mais change un contrat et les références.
  4. Maintenir : une issue sera créée quand la date paraîtra, à condition que quelqu'un la cherche.
- **Avis du relecteur** : solution 1.

### RX-5 — À partir du 30.1.2027, un traité commun à plusieurs segments suffit à appliquer le facteur de 80 %

- **Nature** : décision à reconfirmer. **Importance** : normale. L'effet porte sur σ_USP, mais seulement si l'entreprise déclare une réassurance non proportionnelle.
- **Objet** : D-88 ; `docs/latex/doc_tests_usp.tex` l. 2700-2715.
- **Constat et preuve** (*vérifié*) :
  - L'art. 117(3) modifié par 2026/269 (p. 25) applique le facteur « s'il existe une telle réassurance non proportionnelle pour ce segment précis » ; en anglais, « where such non-proportional reinsurance is in place for that particular segment ».
  - L'outil accepte un traité couvrant plusieurs segments, dont celui-ci. Le document reconnaît que « le texte admet aussi une lecture restrictive » et que l'erreur va dans le sens non prudent.
  - Écart sur σ_USP entre les deux lectures à T = 8, sur données nettes : 0,0082 (II-1), 0,00304 (II-4), 0,01148 (II-5).
- **Ce que cela change** : pour les entreprises dont la seule couverture est un traité multi-branches, σ_USP est plus bas que sous la lecture restrictive. La règle s'applique dans cinq semaines, et je n'ai pas cherché de position publiée de l'AEAPP ou de l'ACPR (*non vérifié*).
- **Solutions** :
  1. **Maintenir**, et demander à l'entreprise de décrire dans le dossier la couverture déclarée (propre au segment ou commune). Aucun code.
  2. Maintenir, et faire distinguer par la déclaration « propre » et « commune », consignée dans le résultat. Changement de contrat et de références, plus de traçabilité.
  3. Retenir la lecture restrictive : prudente, mais elle ajoute au texte une exigence d'exclusivité qu'il n'écrit pas.
  4. Interroger l'ACPR ou l'AEAPP avant le 30.1.2027, solution 1 dans l'intervalle.
- **Avis du relecteur** : solution 1, et solution 4 si un dossier concerné est prévu en 2027. « Pour ce segment précis » dit quel segment doit être couvert, non que la couverture lui soit réservée.

---

## 3. Défauts mineurs

- `docs/latex/doc_tests_usp.tex:2822-2831` : les barèmes G(1) et G(2) ne sont pas transcrits, alors que les annexes II et XIV le sont. Les valeurs citées sont exactes. Déjà relevé le 29/11 (C-2), écarté.
- `docs/latex/doc_tests_usp.tex:2950` : 2016/467 est cité à la p. 6, première page de l'acte. Le texte de B(2)(c)-(d) est à l'annexe I, point 1), p. 18.
- `docs/latex/doc_tests_usp.tex`, « Textes réglementaires et de supervision » : ni 2016/467 ni 2019/981 n'y figurent, alors que l'outil applique des dispositions des deux.
- `docs/latex/doc_tests_usp.tex:6743-6744` : la phrase range f̂_j et Ĉ parmi les grandeurs où « entre » la règle de minimum ; seuls Q̂_{J−1}, la MSEP et σ_USP la lisent. Déjà relevé le 26/11, écarté.
- `R/engine.R:6` : l'en-tête annonce les sections B et C seulement ; la section D est implémentée. Déjà relevé (C-3).
- `R/engine.R:46` : « Version en vigueur » désigne la version consolidée ; la suite de la phrase corrige. Déjà relevé (C-4).

---

## 4. Questions pour un autre relecteur

- **`architect`** : ADR 0005, contexte et annotations du 08/11 et du 21/11 (limite (i)) : à annoter si RX-1 est retenu. `CLAUDE.md` l. 12 pourra citer l'acte. La ligne de `CLAUDE.md` sur la taille du `.tex` (« ~20 500 lignes ») est périmée (23 722).
- **`audit`** : les commentaires `R/engine.R:80` et `:191` renvoient à une issue fermée (voir RX-4).
- **`actuary`** : le mérite statistique de D-1 et de la convention (B) n'est pas jugé ici.

---

## 5. Matrice de conformité

« Conforme » vaut pour le `.tex` et pour le code, sauf mention. Lignes à la tête `749cb1e`.

### 5.1 Articles 218 à 220

| Texte | `.tex` | Code | Verdict |
|---|---|---|---|
| 218(1)(a)(i), (ii) ; (c)(i), (ii) | 2943-2972 | `usp_parametre_standard()` | **conforme** ; la nature des données désigne le paramètre : interprétation déclarée |
| 218(1)(a)(iv) ; (c)(iv) | 2996-3001, 3054-3056 | σ réserve de l'annexe | **conforme** ; renvoi fautif de (c)(iv) déclaré |
| 218(1)(a)(iii), (b), (c)(iii), (d), dernier alinéa ; 218(2) à (4) | 2907-2924 (« Portée ») | non couverts | hors périmètre, déclaré. Seules dispositions des art. 218 à 220 que M6 a modifiées, avec 220(1)(c) |
| 219(1)(a), renvoi à l'art. 19 | 2872-2875 ; tableaux de contrôles | `engine_valider_donnees()` et suivantes | **conforme** |
| 219(1)(b), (c), (e) ; 219(2) | contrôles, exigences non vérifiables | à la charge de l'entreprise | **conforme** ; coquille « 2009/13/CE » déclarée |
| 219(1)(d) | contrôles ; `sec:h4` | refus motivés | **conforme** ; rattachement des hypothèses : interprétation déclarée |
| 220(1)(a), (b) | 2972, 2996, 3051 | trois méthodes | **conforme** |
| 220(1)(c), (d) | « Portée » | non couverts | hors périmètre |
| 220(2) | 16367-16380 (citation exacte) | aucun choix fait par l'outil | **conforme** |

### 5.2 Paramètres standard

| Texte | `.tex` | Code | Verdict |
|---|---|---|---|
| Annexe II, 24 valeurs | 2589-2612 | `ANNEXE_II` | **conforme**, 24 sur 24 |
| Annexe XIV, 8 valeurs | 2614-2629 | `ANNEXE_XIV` | **conforme**, 8 sur 8 |
| Écarts à la version de 2015 (neuf) | 2641-2647 | non conservés | **conforme** (p. 230 et 269 relues à l'image) |
| Art. 117(3) et 148(3), version d'origine | 2633-2640 | `np_standard` | **conforme** |
| 2026/269, points 29) et 39) | 2679-2743, 3062-3067 | `engine_valider_declarations()` | **conforme** ; « pour ce segment précis » : **RX-5** |
| 2026/269, art. 2 et annexes modifiées | 2564-2565, 2660-2667 | `TEXTES_APPLICABLES` | **conforme** : annexes II, XIV et XVII non modifiées |
| Art. 149(3) à (5) | 2745-2806 | `SYSTEMES_PEREQUATION`, refus | **conforme** ; mise hors domaine : interprétation déclarée |

### 5.3 Annexe XVII, sections A à C

| Texte | `.tex` | Code | Verdict |
|---|---|---|---|
| A(1), A(2) | 3988-3997 ; 2844-2845 | clé annexe et segment | **conforme** |
| B(1)(a), (b), dernier alinéa | 4077-4105 | séries `xt`, `yt` | **conforme** ; mesure à la fin de l'année d'accident : interprétation déclarée, appuyée sur la question 2580 |
| B(2)(a), (e), (f) | exigences non vérifiables | — | **conforme** (déclaratif) |
| B(2)(b) | contrôles | T ≥ 5 | **conforme** |
| B(2)(c), (d) (M1) | 2949-2972 | nature déclarée | **conforme** ; inversion de 2015 déclarée |
| B(2)(g)(i) à (iv) | 4012-4018 ; `sec:h1` à `sec:h4` | tests H1 à H4 | **conforme**, citations exactes |
| B(3) | 4064-4065 | T = longueur retenue | **conforme** ; années écartées non « disponibles » : interprétation déclarée |
| B(4) | 4107-4117 | `usp_parametre()` | **conforme** |
| B(5), π_t et x̄ | 4119-4137 | `usp_pi()`, `usp_noyau()` | **conforme** |
| B(6) et dernier alinéa | 4139-4154 | `usp_objectif()`, `usp_ajuster()` | **conforme** ; borne de γ : convention déclarée |
| C(1) | 4005-4007, 4166-4167 | séries | **conforme** |
| C(2)(a), (c), (d) | contrôles | « brutes » refusé | **conforme** |
| C(2)(b) | contrôles | T ≥ 5 | **conforme** |
| C(2)(e)(i) | 4014-4015 ; `sec:h1` | H1 | **conforme** ; lecture en espérance déclarée (D-112) |
| C(2)(e)(ii) (C4) | `sec:h2` | H2 | **conforme** au consolidé ; texte de 2015 cité (D-113) |
| C(2)(e)(iii), (iv) | `sec:h3`, `sec:h4` | H3, H4 | **conforme** |
| C(3) à C(6) | 4156-4167 | mêmes fonctions que B | **conforme** ; σ(prem,s) de C(4)(e) : anomalie déclarée |

### 5.4 Annexe XVII, sections D et G

| Texte | `.tex` | Code | Verdict |
|---|---|---|---|
| D(1) ; D(2)(a), (d), (f), (g) | contrôles, exigences non vérifiables | « brutes » refusé | **conforme** |
| D(2)(b), (c), (e) | tableau des contrôles | `mw_valider_triangle()` | **conforme** ; I > J : convention (B) déclarée |
| D(2)(h)(i) à (iv) | 4433-4453, 16495-16524 ; M1 à M3 | tests M1 à M3 | **conforme** ; facteurs communs aux années : interprétation déclarée |
| D(3) | 16096-16098 | matrice (I+1) × (J+1) | **conforme** |
| D(4) ; D(4)(c), (d) | 16125-16130, 16314-16319 | `mw_ajuster()`, `mw_parametre()` | **conforme** (2,2e-16) |
| D(4), cas R̂ ≤ 0 | 16331-16433 | `mw_valider_ajustement()` | interprétation déclarée |
| D(5), formule de la MSEP | 16269-16281 | `mw_msep()` | formule **conforme** (2,2e-16) ; origine de la formule : **RX-1** ; écart à 2015 : **RX-2** |
| D(5)(b), (c), (d) : S_j, S′_j, Q̂_j | 16269-16271 | `mw_ajuster()` | **conforme** |
| D(5)(d)(ii), première ligne | 16132-16136 | `mw_ajuster()` | calcul **conforme** au sens du texte ; borne imprimée non signalée : **RX-3** |
| D(5)(d)(ii), seconde ligne | 16137-16185 | `mw_ajuster()` | **conforme** ; trapèze compris (D-87) |
| E, F1, F2 | « Portée » | non implémentées | hors périmètre |
| G(1), G(2) | 2821-2831 | `CRED_LONG`, `CRED_COURT`, `usp_bareme_segment()` | **conforme** ; barèmes non transcrits (mineur) |
| G(3)(a) à (c) | 2861-2899 | T, ou I + 1 | **conforme** |

### 5.5 Où cette lecture s'écarte de la matrice du 29/11

1. D(5) : l'acte correcteur existe et il est publié (RX-1) ; la matrice renvoyait à l'ADR 0005.
2. D(5)(d)(ii), première ligne : la transcription n'est pas littérale (RX-3) ; la matrice concluait à la fidélité de chaque formule.
3. Le sens de l'écart à la formule de 2015 (RX-2) n'avait pas été contrôlé.
4. Une interprétation, sur neuf examinées, appelle une reconfirmation (RX-5).

Pour le reste, mes verdicts rejoignent les siens, sur des lectures et des recalculs refaits.

---

## 6. Projet d'issue pour RX-1 à RX-3 (non créée)

**Titre** : docs : méthode de réserve n° 2, acte correcteur de la MSEP identifié (2016/467, JO L 85, p. 18), sens de l'écart à 2015 et borne imprimée de σ̂²_j

**Libellés** : `bug`, `needs-triage`

> *Rédigé par l'agent regulatory (IA).*
>
> **Constat.** (1) Le `.tex` (l. 2554-2558, 16107-16123, 16478-16481), l'ADR 0005 et `R/engine.R` (l. 13509-13513, 14390-14395) disent non identifié l'acte qui a corrigé la formule de la MSEP. C'est le règlement délégué (UE) 2016/467, annexe I, point 2), JO L 85 du 1.4.2016, p. 18. (2) Le `.tex` (l. 20890-20892) donne à l'envers l'écart à la formule de 2015. (3) Le `.tex` (l. 16132-16136) corrige sans le dire la borne imprimée I − i − 1 de D(5)(d)(ii).
>
> **Effet.** Aucun σ_USP, aucune p-value, aucun verdict. Critères ADR 0018 : E4 et E5.
>
> **Attendu.** Citer l'acte et sa page ; retirer les réserves fondées sur l'absence de publication, dont la limite (i) du trapèze ; inverser la phrase des écarts ; signaler la borne imprimée et la lecture I − j − 1 ; annoter l'ADR 0005 ; ajouter 2016/467 à la bibliographie et verser le PDF à la racine. Circuit 4, puis contrôle de `regulatory`.

---

## 7. Retour

- **Statut** : `complet` pour les 13 décisions, la matrice et les trois plages du `.tex` ; réserves de lecture au § 1.1.
- **Preuves** : images du xhtml et du JOUE, PDF de 2016/467 (sha256 `05c520462026a15edca0a88eeb4e1e7b3e77a5c12d6ddd38da7ce090e0147736`), scripts et sorties sous `/tmp/claude-0/s/684373063455/scratchpad/reg/` (hors dépôt, à verser si la session veut les garder).
- **Informations manquantes** : rectificatif R(14) de 2015/35 ; positions publiées sur « pour ce segment précis » ; PR #623, #633 et #639 non lues.
- **Décisions non résolues** : RX-4 et RX-5, au mainteneur.
- **Critères déclenchés** : aucun désaccord entre agents ; RX-1 corrige une conclusion antérieure de `regulatory` (08/11 et 29/11).

---

## § 8. Complément du 23/12/2026 : lecture de C(1) pour le constat AE-2 d'`actuary` (relance ciblée de la session)

**Réponse : confirmé.** En réserve n° 1, la provision d'ouverture de l'exercice t + 1 et le montant y_t ont une composante commune, dès lors que la clôture de l'exercice t est l'ouverture du suivant. Le règlement ne dit rien de l'indépendance des y_t ni de la nature des x_t. AE-2 ne révèle donc aucun écart au règlement : il porte sur le modèle que l'outil ajoute au texte.

**Textes comparés** (*vérifié*) : C(1), C(2)(b) et C(3) sont identiques dans le consolidé et dans le JOUE (p. 274-275) ; seul C(2)(e)(ii) diffère (rectificatif C4). La version anglaise de 2015 a le même sens. Ces passages ne contiennent aucune formule.

### 8.1 La provision d'ouverture x_{t+1} contient-elle une composante de y_t ?

**Ce que dit le texte** (*vérifié*) :

- C(1)(a), soit y_t : « la somme de **la meilleure estimation de la provision établie à la fin de l'exercice pour les sinistres qui étaient à payer en début d'exercice** […] et des paiements effectués durant l'exercice » pour ces mêmes sinistres ;
- C(1)(b), soit x_t : « **la meilleure estimation de la provision pour sinistres à payer dans le segment s au début de l'exercice** », sans restriction sur les sinistres ;
- C(2)(b) : « cinq exercices **consécutifs** au moins » ; C(3)(a) : exercices « représentés par des nombres consécutifs » ;
- art. 36(3) : « La provision pour sinistres à payer se rapporte à des sinistres qui se sont déjà produits », déclarés ou non.

**Ce qui s'en déduit.** Les sinistres à payer au début de t + 1 sont de deux sortes : ceux qui l'étaient déjà au début de t et ne sont pas éteints, et ceux survenus pendant t. La provision des premiers est le premier terme de y_t. Exemple : ouverture 100, paiements 40, provision de clôture 65 sur ces mêmes sinistres et 30 sur les sinistres de l'année. Alors y_t = 105 et x_{t+1} = 95, et les 65 figurent dans les deux.

**Deux précisions.**

1. L'inclusion porte sur le **périmètre** des sinistres : elle est dans la lettre. L'égalité des **montants** suppose que l'estimation de clôture de t soit reprise à l'ouverture de t + 1. Les mots « à la fin » et « au début » d'exercices consécutifs l'impliquent, mais le texte ne l'écrit pas. Un transfert de portefeuille ou un changement de méthode à l'ouverture peut rompre l'égalité, non le recouvrement des sinistres conservés.
2. x_{t+1} **partage un terme** avec y_t ; il n'en est pas une fonction, et le texte ne dit rien de l'importance de ce terme. Il est faible pour un segment à liquidation rapide, élevé dans le cas contraire (*raisonnement*).

**Y a-t-il une autre lecture sérieuse ?** Je n'en retiens pas.

- *Rattacher « au début de l'exercice » aux seuls sinistres, l'estimation étant faite plus tard.* La syntaxe française l'admet, mais x_t et y_t mesureraient alors les mêmes sinistres à la même date, et la méthode ne mesurerait plus la variation entre ouverture et clôture. Le recouvrement subsisterait d'ailleurs.
- *Limiter x_{t+1} aux sinistres survenus pendant t.* Contraire à C(1)(b), qui ne restreint pas les sinistres.
- *S'appuyer sur « durant un exercice donné t »* (C(3)(d)) ou « au cours de cet exercice » (C(2)(e)). Formules lâches, qui renvoient à la grandeur définie en C(1)(b).

### 8.2 Le texte parle-t-il d'indépendance, ou de volumes fixes ou aléatoires ?

**Non, ni en B ni en C** (*vérifié*). Recherche des mots « indépendant », « stochastique », « aléatoire », « conditionnel » et « corrélé » : aucune occurrence dans les sections B et C, dans le consolidé et le JOUE français ; aucun équivalent dans le JOUE anglais.

- C(2)(e)(i) et (ii) valent « pour un segment et **un exercice particuliers** » : chacune relie le montant de l'exercice à la provision du même exercice, sans rien dire d'un exercice à l'autre.
- C(2)(e)(iii) énonce une loi log-normale, sans conditionnement.
- C(2)(e)(iv) dit seulement que « l'estimation de la vraisemblance maximum est adéquate ».
- Quand le règlement veut l'indépendance, il l'écrit : D(2)(h)(i) et (ii), « stochastiquement indépendants ». Ce contraste montre un silence en B et C, non une interdiction.

Le `.tex` a donc raison d'écrire « hypothèse que l'annexe XVII n'énonce pas » (l. 4027-4028). `CONTEXT.md` (« Modèle réglementaire ») est moins net : il présente la même indépendance comme une « lecture » de B(2)(g), de C(2)(e) et de B/C(5)-(6). Aucun mot de C(2)(e) ne la porte ; à aligner sur le `.tex` si AE-2 est retenu.

### 8.3 Et en section B ?

Non, pas par construction (*vérifié sur la lettre*) : B(1) prend les primes acquises et les pertes de chaque année d'accident séparément, et aucun montant de y_t n'entre dans la définition de x_{t+1}. Un lien économique reste possible (révision tarifaire ; sur données nettes, primes de réassurance dépendant de la sinistralité) : *hypothèse*, étrangère au texte.

### 8.4 La matrice du § 5.3 reste-t-elle « conforme » ?

**Oui, sans changement de verdict.** Mais ce verdict ne couvre pas ce que vise AE-2.

| Ligne | Ce que « conforme » couvre | Ce qu'il ne couvre pas |
|---|---|---|
| C(1) | les définitions de x_t et y_t du `.tex` sont celles du texte | le recouvrement entre x_{t+1} et y_t, que je n'avais pas relevé |
| C(2)(e)(i) à (iv) | les citations, et le rattachement des tests H1 à H4 à ces hypothèses | la validité des lois de référence de ces tests |
| C(4) à C(6) | le calcul de σ_USP, terme à terme | sans objet : la formule s'applique telle quelle, quelle que soit la dépendance |

**Ce qui relève du règlement** : les définitions de C(1), les quatre hypothèses de C(2)(e), les formules de C(4) à C(6). L'outil les respecte, et σ_USP n'est pas en cause.

**Ce qui relève du modèle de l'outil** : l'indépendance des Y_t conditionnellement aux x_t, les volumes tenus pour fixes, les lois des tests et le bootstrap. Le règlement ne les prescrit ni ne les interdit.

**Conséquence pour le dossier.** L'art. 2 du règlement d'exécution (UE) 2015/498 demande d'évaluer si les hypothèses de la méthode standardisée « se vérifient ». En réserve n° 1, les tests fondés sur le volume servent à examiner C(2)(e)(i) et (ii). Si leur niveau n'est pas établi, c'est la force de cette preuve qui est en cause, non la conformité du paramètre.

La gravité d'AE-2 et l'effet sur les verdicts relèvent d'`actuary`, puis du mainteneur. Du seul point de vue du texte, déclarer l'hypothèse pour la section C (solution 1, partie déclarative) ne rencontre aucun obstacle.
