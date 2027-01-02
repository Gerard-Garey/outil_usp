# Première reprise de `docwriter` : les neuf réserves sont posées, 6 commits dans le clone, rien poussé

- **Clone** : `/tmp/claude-0/s/250433500012/scratchpad/clone-doc2`, départ `d422abbb`, tête `4375a7f3`, arbre propre.
- **Périmètre** : `.tex` et `docs/suivi-documentation/` (`I.md`, `II.md`, `III-H.md`) seulement. `R/engine.R` inchangé (md5 `3a07c604…`). `\versiondoc` 5.11, `\datedoc` et `\dateconsultation` inchangés.
- **Tous les textes posés sont dictés** : R1 à R6 par `actuary-12`, R-1 à R-3 par `regulatory-5`. Une autre consultation que leur auteur doit les relire en place, et vérifier mes quatre adaptations (R2, R3, R5, R6).

## Commits

| SHA | Objet | Réserves |
|---|---|---|
| `06db89aa` | condition du premier ordre ; suites sur ratios bruts (Refs #754) | R1, R5 |
| `668b8f33` | Mann-Kendall au-delà de huit années (Refs #753) | R2, suivi `II.md` |
| `e08a768e` | année à 0 et classeurs LibreOffice lus faux (Refs #764, #772) | R3, R6 |
| `a37f8a12` | année écartée à justifier, colonnes masquées en CSV (Refs #749) | R4, R-3 |
| `e6ebfcd6` | péréquation en réserve n° 2 (Refs #756) | R-1, R-2 |
| `4375a7f3` | Mann-Kendall, cas mesuré nommé (Refs #753) | R2, adaptation |

#753 a deux commits : en relisant le diff, j'ai trouvé « Dans ce cas » ambigu, et je n'ai pas réécrit le commit déjà fait. Aucun mot-clé de fermeture dans les messages.

## Réserve par réserve (lignes à la tête)

**R1, l. 14542, `fiche:foc`, rubrique 6 : mot pour mot.**
- Posé : « Ce repère est une convention (rubrique 5). Sous les modèles ajustés à J1 et à J2, le contrôle ne sort `ECHEC` dans aucune des 2 000 réplications de chaque jeu ([0 ; 0,0018], section [`sec:calibration-mc`] ; constat de simulation, Linux, R 4.3.3) ; le taux n'est mesuré ni sous un autre modèle, ni sur une autre plateforme. »
- Retiré, car faux : « et **le taux de faux `ECHEC` du contrôle sur des données du modèle n'est pas mesuré** ».
- Source relue : `docs/tableaux/20261226-issue297-calibration-famille-ln.md`, l. 560 (J1) et 880 (J2), 2000 `OK` et 0 `ECHEC` chacune ; en-tête : R 4.3.3, Linux.
- Intervalle recalculé : `binom.test(0, 2000)$conf.int` = [0 ; 0,001843].

**R2, l. 11231, `sec:base-residus` : une adaptation.**
- Posé : « Dans le cas mesuré à petits volumes en milieu de période, une `ALERTE` ou un `ECHEC` de Mann–Kendall survient, sous le modèle, plus souvent que le seuil de 0,10 ne l'annonce ; sur une autre série de plus de huit années, à π̂_t constant et petits volumes en milieu de période, cela n'est pas exclu. »
- Adaptation : « Dans ce cas » → « Dans le cas mesuré à petits volumes en milieu de période ». La phrase d'avant finit sur « les autres valeurs de T ne sont pas mesurées », que « ce cas » pouvait désigner.
- Vérifié dans `mk13_12000.txt` : 0,1364 à 0,10 et 0,0611 à 0,05.

**R3, l. 6258, `sec:controles`, limite (ii) : une adaptation.**
- Posé : « dans la colonne t, une dernière année à 0 est refusée comme non consécutive si les années sont des millésimes ; si elles sont numérotées à partir de 1, elle est rangée en tête, avec l'information de rangement […] ».
- Adaptation : « numérotées à partir de 1, elle est » → « si elles sont numérotées à partir de 1, elle est ». Le participe se rapportait à l'année à 0.
- Remesuré avec `engine_lire_donnees_csv()` sur le jeu de contrôle :
  - t = 1 à 7 puis 0 : lu, avec l'information de rangement ;
  - t = 2015 à 2021 puis 0, et t = 2 à 8 puis 0 : refusés (« annees non consecutives »).

**R4, l. 6400 et 6404 : mot pour mot.**
- Posé : « … ne dit pas quelles lignes ni quelles colonnes étaient masquées : […] ; une colonne masquée y figure de même (mesuré, LibreOffice 24.2). »
- Remesuré avec `mesures/actuary-12/g.py` (port changé) sous LibreOffice 24.2.7.2 : la colonne 3 est `hidden="true"` dans le classeur, et `yt` est présente dans le CSV.

**R5, l. 15017, `fiche:suites-ratios-bruts`, rubrique 6 : une adaptation.**
- Posé : « Ce plancher peut donc s'écarter de 0,0571 ; aucun sens général n'est établi. La plus rare des deux extrémités de R fixe ce plancher ; s'il atteint α… »
- Adaptation : « le fixe » → « fixe ce plancher ». « Le » pouvait désigner le « sens général ».

**R6, l. 6462, « Lecteur unique et ses limites » : une adaptation.**
- Posé après « première feuille masquée » : « ; deux autres classeurs enregistrés par LibreOffice, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un 0, ont au contraire été lus sans message avec un résultat faux (paragraphes « Valeurs invisibles » et « Formule sans résultat enregistré »). Aucun classeur écrit par Excel n'a été essayé. Hors de ces deux cas, l'absence de valeur lue fausse… »
- Adaptation : « il ne l'a été sur aucun écrit par Excel » → la phrase « Aucun classeur écrit par Excel n'a été essayé ». L'insertion coupait « il » de son sujet.

**R-1, l. 2996, `sec:segments` : mot pour mot.**
- D(1), l'article 219, § 1, e) ii), et l'absence du mot « péréquation » à l'annexe XVII sont vérifiés dans les deux consolidations (27 occurrences chacune, toutes à l'article 149).
- Je n'ai pas relu l'article 109 bis ni le règlement 2015/2013 : leur silence repose sur la lecture de `regulatory`.
- `regulatory` demande qu'`actuary` confirme la phrase sur les tests de la partie III. Elle concorde avec `sec:controles` (D(2)(h) « éprouvées par les tests de la partie III, qui ne les établissent pas »).

**R-2, l. 3002 : mot pour mot.** « La troisième peut peser plus… », plus bas, garde son antécédent (« Ces trois exigences »).

**R-3, l. 6390 : mot pour mot.**
- Article 19, § 1, b), relu dans les deux consolidations : « aucune donnée pertinente n'est exclue de ce calcul sans justification ».
- « L'outil ne garde pas trace… » est une déduction du code, non une mesure ; le suivi le dit.

**À joindre, suivi `II.md`** : « à verser par la session » remplacé par le chemin du script versé, `mesures/docwriter-1/mk13_12000.R`. Le md5 du fichier versé est celui annoncé (`a46af701…`).

Chaque passage a une entrée datée au suivi sous son `\label` : texte retiré (sauf R6 et R4, décrits), source, adaptation.

## Contrôles

| Contrôle | Avant (`d422abbb`) | Après (`4375a7f3`) |
|---|---|---|
| Passes et codes de sortie | 3 passes, code 0 | 3 passes, code 0 |
| `!` / `undefined` / `Rerun to get` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox`, 1,28 pt) | 1, le même |
| `Underfull` | 1634 | 1634 |
| Pages | 512 | 513 |
| Tables des matières, pagination neutralisée | | identiques |

- **Composition** : pdfTeX 1.40.25 (TeX Live locale). PDF restauré, non indexé.
- **`LC_ALL=C.UTF-8 Rscript tests/concordance_doc_moteur.R --strict`** : code 0, 0 écart.
- **`tests/controle_doc_nd.R --bloquant`** : code 0, 0 occurrence de la liste A, 0 violation de plafond, 0 débordement en violation.
- **Marges de taille faibles** : `fiche:foc` 14 922 caractères sur 15 000 ; `fiche:suites-ratios-bruts` 10 459 sur 10 500, étendue de 3 pages (« à vérifier », non bloquant). Un ajout dans l'une de ces fiches peut franchir le seuil.
- **Non lancés** : les tests unitaires qui lisent le `.tex`, non demandés et quatre cœurs occupés.

## Surface d'impact
- **Tableaux 1 et 2, `tab:tracabilite-puissance`, décomptes, inventaire, index, synthèse, annexe** : rien à changer.
- **Phrases restées en place ailleurs** : recherche faite sur « n'est pas mesuré », « masquées », « année à 0 » et « aucun texte ne dit » ; aucune autre n'est rendue fausse.
- **`CONVENTIONS.md`, exception de `fiche:foc`** : « et sa réserve chiffrée » est de nouveau exact.
- **`sec:biblio`, Clopper-Pearson** : l'entrée couvre déjà l'intervalle posé, par son renvoi à `sec:calibration-mc`.

## Constats hors périmètre, non corrigés (critère de l'ADR 0018 : aucun)
- **`docs/tableaux/20261017-issue158-courbure-delta.md`** : 1 238 jeux simulés sous d'autres paramètres y sont passés par la condition du premier ordre, mais je n'y ai pas trouvé de nombre d'`ECHEC` publié pour eux. « Le taux n'est mesuré ni sous un autre modèle » reste donc exact ; le relecteur de R1 peut vouloir le savoir.
- **R1 et #677** : à recontrôler sur la sortie de la calibration en cours si elle arrive avant le gel (noté au suivi).

Aucune issue proposée.
