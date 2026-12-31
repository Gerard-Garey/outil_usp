*Rédigé par l'agent `actuary-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « p-values, lois, Monte-Carlo et lecture des graphiques », le 31/12/2026.*

# Relecture de fond : p-values, lois, Monte-Carlo et lecture des graphiques (C2-2, C2-5, textes de C2-6)

Consultation neuve : une partie des décisions du lot a été prise par la même fiche d'agent ; elles sont examinées sur leurs mérites. Préfixe des constats : AP-. Aucune écriture dans le dépôt.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- `docs/revues/20261231-revue-version-4.0.0-3/brief-commun-etape-4.md` ; `docs/revue-de-version.md` (rubriques 1 et 2, D-1 à D-203).
- ADR 0003, annotations du 14/10 au 28/12/2026 (l. 230-385), dont celle du 28/12 (#712, #713, #714) ; ADR 0001, annotation du 31/12/2026 ; titres des annotations des ADR 0001 et 0014 (aucune annotation de l'ADR 0014 dans l'intervalle ; celle du 25/12, antérieure, fonde D-178 et D-179 : tableau des taux lu).
- Diff du `.tex` de C2-2, `git diff 11efca11..a39b53de -- docs/latex/doc_tests_usp.tex` (743 lignes), en entier.
- `.tex` à `f6c08ce5` : `sec:ex-aequo` (l. 4485-4672) ; « Lecture conjointe des tests » avec ses deux fiches (l. 20554-20961) ; fiche de Mann-Kendall (l. 12319-12399) ; fiche des suites (l. 14026-14129) ; règle commune des suites de `sec:h4` (paragraphe ajouté par C2-2, lu par le diff) ; fiche du rapport de vraisemblance sur δ, rubriques 1 à 5 (l. 15445-15556), la rubrique 6 par le diff ; « Lignes non applicables à volumes constants » (l. 23926-24001) ; passage de `sec:base-residus` sur l'ordre des volumes (l. 10990-11074).
- `R/engine.R` à `f6c08ce5` (md5 `628769146d46e15757a2a46365c1a0d4`, recalculé par `md5sum`) : l. 370-477 (ex æquo), 3329-3456 (suites, Cox-Stuart, loi de Mann-Kendall), 3590-3608, 5050-5283 (`engine_p_mc()`), 6030-6232 (p de famille et globale), 6548-6625 (`usp_lr_delta()`), 6878-6945, 7028-7062, 7170-7180, 7488-7530, 8330-8350, 8690-8712, 18738-18764 ; `R/display_helpers.R:228-300` et `3250-3290` ; `app.R:668-682`. Le reste du moteur n'a pas été lu.
- Tests : `tests/calibration_mc_t8.R:770-830` (`fk_recalcul()`), `tests/unitaires/test_plancher_mc.R:615-692`, `test_outillage_mesure.R:655-680`, `test_lois_exactes.R:80-114`, `test_p_famille.R:445-462` et `498-506`, `tests/couverture_ic_sigma_mw_imbrique_t8.R:1090-1118`.
- Pièces : `docs/revues/20261228-c2-2-p-values-et-lois/README.md`, `tableau-713.md` (en entier), `actuary-6-visa-713-714.md` (l. 1-150), `actuary-7-avis-612.md` (l. 1-40), `actuary-8-validation-document.md` (« Traçabilité du passage E ») ; `docs/revues/20261231-c2-6-empreinte-et-textes/actuary-1-textes-733-694.md` (§ 4 à 6 et Retour) ; signalements de `coder-1-inventaire.md` (§ 3) ; `docs/tableaux/20261225-issue661-regime-ordre-volumes.md` (T0 à T4).

**En partie**

- « Nature des p-values et validité à T = 8 » (`sec:nature`, l. 8051-10802) : l. 8051-8529 lues en entier (statuts, hiérarchie, règles R1, R14, R15, diagnostics par décision), et tous les passages modifiés par C2-2 (par le diff) ; le reste de la section (fin de la première sous-section, « Deux sources d'erreur », `sec:t8`, tableaux 1 et 2, tableau des p minimales, traçabilité de la rubrique 7, choix de la base hors l. 10990-11074) n'a été lu que par ses lignes modifiées. **Écart à la consigne « sections entières », faute de place** ; `sec:t8` et `sec:base-residus` sont au lot d'une autre consultation.
- `docs/revues/20261226-revue-version-4.0.0-2/etat-final-revue-de-version.md` : rubriques 3 à 5 (CV-1 à CV-55, mineurs, audit), et la fin de la rubrique 2.
- Dossier de C2-2 : les avis `actuary-1` à `-5`, `-9`, `-10`, `-12` et les rapports d'`audit` n'ont été lus que par les passages que citent l'inventaire et le README ; `actuary-11` par recherche (tolérance de l'épreuve lognormale) ; scripts `doc10-f2.R` et `doc11-s0.R` par recherche.
- Tableaux visés de #712, #714 et #715 : lus par les valeurs qu'en reprennent l'ADR 0003, le § 4 de la feuille de route (par l'inventaire) et les tests ; non relus ligne à ligne.
- Dossiers de C2-5 (`actuary-1` à `-4`) et de C2-4 (`actuary-1`, `-2`) : textes lus **dans le code** où ils sont posés, non dans les avis.

**Non lu**

- Le PDF ; `CONTEXT.md` (aucune recherche faite) ; la feuille de route hors trois recherches ; le corps des scripts `scripts-actuary/` hors deux recherches ; `tests/tableau_p_values_et_lois.R` ; les fiches de Spearman, de Cox-Stuart, de Smirnov et des suites sur ratios bruts hors diff.
- Aucun texte de `AGENTS.md`, `.codex/`, ni livrable GPT.

### 1.2 Mesures exécutées

Deux exécutions, un seul processus R, moteur chargé par `charger_moteur()`. Scripts et sorties hors dépôt, tels qu'exécutés (une ligne `setwd()` au chemin de la session) :

- `/tmp/claude-0/s/250433500012/scratchpad/actuary-2/mesure1_mk_regime.R` et `mesure1_sortie.txt` (62 s) ;
- `/tmp/claude-0/s/250433500012/scratchpad/actuary-2/mesure2_mk_ex_aequo.R` et `mesure2_sortie.txt` (moins de 5 s).

Commande : `LC_ALL=C.UTF-8 Rscript <script>` depuis la racine du dépôt. Les sorties sont citées aux constats et aux verdicts qui s'en servent.

### 1.3 Un verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-1 | confirmée | Le défaut était numérique (égalités perdues au dernier bit) ; la p corrigée est celle que la formule définit : au coin 7 × 7, graine 12, cinq simulations valent l'observée et 24 sont au moins aussi grandes, p = 2 (1 + 24)/1000 = 0,050 (`tests/unitaires/test_plancher_mc.R:637-641`). La p d'une ligne ne peut que monter. |
| D-2 | confirmée | Une seule définition de l'égalité (`engine_aplatir_ex_aequo()`, `R/engine.R:462-470`), appliquée à l'observé et aux simulations ensemble (`R/engine.R:5255`). Pour une statistique continue, l'écart entre deux simulations voisines est de l'ordre de l'étendue divisée par B, très au-dessus de 1e-12 : la tolérance n'y crée pas d'égalité (raisonnement, non mesuré). La limite (tolérance absolue sous 1) est écrite. |
| D-3 | confirmée | Sans le même geste dans `.engine_minp_rangs()` (`R/engine.R:6113`), le rang de l'observé dans la famille ne serait plus la p de la ligne. Qu'une p de famille varie dans les deux sens en découle et est dit. |
| D-4 | confirmée | Les deux comptages (boule autour de l'extrémité, chaîne autour de l'observé) peuvent différer sur une chaîne d'écarts ; la garde `min(p_min_mc, p)` tient alors l'inégalité (`R/engine.R:5266-5278`). |
| D-5 | confirmée | Signalement 1 de `coder-1` instruit au § 1.4 : les deux définitions ne divergent que sur une chaîne d'écarts tous sous la tolérance, et `fk_recalcul()` signale alors un écart au lieu de produire un chiffre faux. Garder une écriture indépendante est le bon choix pour un contrôle. |
| D-6 | confirmée | Fonction de mesure seule, sans effet sur le moteur ; l'alignement avant une nouvelle mesure Merz-Wüthrich est la bonne condition (voir la question 2 du § 4). |
| D-7 | confirmée, liée à AP-2 | Le sens (baisse seulement) est démontré pour une ligne ; l'ampleur (0,0005 en moyenne, 0,002 au plus) est sous l'erreur type de la mesure d'origine. Elle repose sur des scripts versés mais non relançables : → AP-2. |
| D-8 | confirmée | À T = 8, le verdict perdu était infondé : avec deux années à la médiane, 4 arrangements sur 20 donnaient un Z jugé extrême contre des simulations à 4 et 4 (calcul refait à la main : P(R ∈ {2 ; 8}) = 4/70 pour (4, 4), d'où un rejet à 0,10 dans 4 cas sur 20). La perte possible à partir de T = 9 a été montrée au mainteneur avec ses chiffres (`tableau-713.md`, « À savoir avant le visa »). |
| D-9 | confirmée | La condition n₁ + n₂ < 2⌊n/2⌋ caractérise exactement « des valeurs à égalité à la médiane ont été écartées », pour n pair comme impair (`R/engine.R:3350-3368`). La p exacte, conditionnelle à (n₁, n₂), reste valide pour des z_t échangeables. Reproduire l'égalité dans les simulations demanderait une calibration. |
| D-10 | confirmée | Instruite au § 1.4. Rien n'est faux, le visa a été donné avec les deux chiffres (0,320 ; environ 0,083), et l'option écartée n'est pas prouvée conservatrice. Un défaut mineur de texte (m-1). |
| D-11 | confirmée | La ligne des suites de Merz-Wüthrich est un diagnostic par décision, hors des familles : aucune p retenue ni aucun verdict ne dépend de ce choix. |
| D-13 | confirmée | À π̂ constant, S ne dépend pas de l'ajustement et les ratios simulés sont échangeables : la p Monte-Carlo estimait cette même p exacte. Les changements de verdict (environ 2 séries sur 100) sont du bruit de simulation retiré. Ce qui reste non mesuré : → AP-1. |
| D-14 | confirmée | Domaine de calcul et non limite statistique ; exactitude contrôlée contre une arithmétique entière pour sept T, de 8 à 49 (`tests/unitaires/test_lois_exactes.R:85-112`). Le calcul n'additionne que des termes positifs. |
| D-15 | confirmée | Le champ nomme chaque condition manquante (`R/engine.R:7495-7504`) ; lu pour les quatre combinaisons. |
| D-16 | → AP-1 | Une mesure indicative, faite pour cette relecture, donne à T = 13 un taux de rejet de 0,150 [0,124 ; 0,178] au seuil 0,10 dans un ordre défavorable des volumes. |
| D-17 | confirmée | Chiffres du document recalculés exactement (mesure 2) : à T = 8, 0,0798 (une paire), 0,1030 (deux paires), 0,0729 (un triplet), contre 0,0610 ; à T = 13, 0,1274 (deux paires) contre 0,09998. Précision en m-3. |
| D-18 | confirmée | À volumes constants δ n'est pas identifié ; un LR d'environ 1e-6 n'y est que l'effet d'un écart de volumes sous la tolérance. Code lu (`R/engine.R:6581`, `6600`, `6618`). |
| D-20 | confirmée | La ligne est un diagnostic sans verdict ; la réserve « rang, non grandeur » est écrite à la fiche et à `sec:volumes-constants` avec un exemple chiffré. |
| D-21 | confirmée | Les trois textes ne disent « LR = 0 » que si le LR rendu est nul (`R/engine.R:8697-8706`). |
| D-22 | confirmée | Marge écrite par `%g` (`R/engine.R:7175-7178`) ; loi dite approchée (décisions CV-35 et CV-36, non rouvertes). |
| D-25 | confirmée | La quatrième p est une p de famille en INFO : sa validation relève d'`actuary`, non d'un visa. La cause est isolée (un seul prédicat) et aucun verdict ne change (`actuary-7-avis-612.md`). |
| D-32 | confirmée (part d'`actuary`) | Le contrôle garde l'intégrité des plages de graines et la mesure de #610 redevient relançable. Le code est à l'audit de l'étape 7. |
| D-34 | confirmée, avec une question | Les mesures publiées ne sont pas touchées ; seule leur relance est bloquée, et le précédent de #741 montre la réparation. C'est le critère E6 de l'ADR 0018, écarté par la consigne de sélectivité : question 1 du § 4. |
| D-73 | confirmée | Texte lu (`R/engine.R:18745-18760`) : la cellule nommée est celle de la statistique de la ligne ; la parenthèse omise à zéro évite une phrase vide. |
| D-74 | confirmée (part d'`actuary`) | « Indépendance (lecture de l'outil) » est cohérent avec le sous-titre de H4 confirmé à la revue précédente ; la citation ne porte que sur la validité du maximum de vraisemblance. |
| D-75 | confirmée | Le motif nouveau est juste : à π̂ constant les ratios sont i.i.d. mais lognormaux. Le motif inexact laissé sur la ligne des suites ne s'atteint que par un cas construit (deux ratios à 1e-13 l'un de l'autre) : mineur déjà écarté. |
| D-76 | confirmée | Le texte dit « seuil de Student approché » ; deux chiffres significatifs sont un format, non une précision annoncée. |
| D-113 | → AP-2 | Pratique admise sans règle écrite, dans un document dont la traçabilité est l'exigence première. |
| D-160 | confirmée | Relever les md5 sur le SHA de la relance, sans recopier la spécification, est l'application de « un chiffre ne se recopie pas ». |
| D-166 | confirmée (part d'`actuary`) | La sélection ne filtre que l'affichage : `filtrer_selection()` rend le seul vecteur des cases, et aucune p ni aucun verdict n'en dépend (`R/display_helpers.R:234-296`, lu). Une question pour `app-review` (§ 4, question 5). |
| D-167 | confirmée | Les deux passages sont dans `app.R:672-679`. Un défaut mineur de formulation (m-4). |
| D-178 | confirmée | Textes lus (`R/display_helpers.R:3266-3276`) ; ils désignent la bande à lire et ce qui s'y compare, et aucun ne dit qu'une courbe dans la bande prouve l'adéquation. |
| D-179 | confirmée | Conforme à la mesure de l'ADR 0014 (annotation du 25/12/2026) : la bande conditionnelle de la dispersion-niveau n'est pas tranchée dans une cellule (8,62 % [7,77 ; 9,47]) ; énoncer la règle de construction plutôt qu'un taux est le choix juste. |
| D-187 | confirmée (part d'`actuary`) | Les trois valeurs sont celles que donne la formule corrigée, chacune avec son décompte en commentaire. La tenue de ces égalités strictes sous Windows est une question pour `audit` (§ 4). |
| D-188 | confirmée | Pour ces statistiques discrètes, 1e-9 est loin du bruit d'arrondi (1e-15) et loin du plus petit écart entre deux valeurs. |
| D-189 | confirmée | Pour une statistique de rangs, la valeur ne dépend que des rangs : les 40 320 ordres d'un seul jeu sans ex æquo donnent toutes les valeurs possibles à T = 8. La limite sur Smirnov (4 contre 4) est dite. |
| D-190 | confirmée | L'arithmétique entière est le bon premier témoin ; `cor.test()` n'est qu'un recoupement. |
| D-191 | confirmée | L'outil de mesure suit désormais la définition du moteur ; l'ancien attendu décrivait l'ancien comptage. |
| D-192 | confirmée | Test de non-régression ; le recalcul indépendant (`inv297()`) contrôle les numérateurs de famille. |
| D-203 | confirmée | L'absence de changement à T = 8, mesurée à 1e-11, vaut a fortiori à 1e-12 (une tolérance plus étroite fusionne moins). Pour Smirnov à T = 9, 11 et 15, l'écart entre deux écritures flottantes d'une même fraction est de l'ordre de 1e-16, sous les deux tolérances (raisonnement, non remesuré). Défaut mineur m-2. |

Décompte : 38 décisions confirmées, 2 renvoyées à un constat (D-16, D-113) ; D-7 est confirmée et liée à AP-2.

### 1.4 Points à instruire désignés par le brief

**D-10, un `ECHEC` exact absent de la p globale.** *Vérifié* (`R/engine.R:6162-6163`) : un membre d'une famille doit avoir une p Monte-Carlo finie ; une ligne des suites ou de Cox-Stuart qui retient sa p exacte sans p Monte-Carlo n'est donc dans aucune famille. Trois raisons de confirmer :

1. La p globale reste un test valide de l'intersection des hypothèses de ses membres ; elle porte seulement sur une hypothèse de moins. Le verdict de la ligne ne change pas.
2. L'option écartée (faire entrer la ligne par sa p exacte) compare un observé lu sur un support grossier (5 et 5 valeurs à T = 12) à des simulations lues sur un support fin (6 et 6). Marge par marge, cela va dans le sens conservateur ; pour le minimum de plusieurs p dépendantes, ce n'est pas démontré. « À calibrer » est exact. *Hypothèse* : aucune mesure faite ici.
3. Le mainteneur a visé avec les deux chiffres sous les yeux (`tableau-713.md`), et rien n'a changé depuis.

Ce qui manque est un texte : la ligne de la p globale, à l'écran, ne dit pas qu'une ligne à verdict peut être hors du compte (m-1).

**D-14 et D-16, p exacte de Mann-Kendall de 13 à 49 années.** D-14 est confirmée. D-16 fait l'objet d'AP-1 : la décision de retenir la p exacte n'est pas en cause (la p simulée qu'elle remplace avait la même loi), mais la phrase « niveau non mesuré à T > 8 » peut désormais être remplacée par une indication chiffrée, qui n'est pas rassurante.

**Signalement 1 de `coder-1` (deux tolérances d'égalité).** *Vérifié par mesure* (mesure 2, dernière ligne) : sur la chaîne construite 0 ; 9e-13 ; 1,8e-12, en queue basse, `engine_p_mc()` rend 0,047619 (trois valeurs égales à l'observé) et le comptage par boule de `fk_recalcul()` 0,031746 (deux). La divergence existe donc. Elle est sans conséquence sur un chiffre publié :

- `fk_recalcul()` compare son résultat à celui du moteur par `identical()` et rend « DIFFÉRENTS » (`tests/calibration_mc_t8.R:807-813`) : une chaîne arrêterait une mesure, elle ne la fausserait pas ;
- pour une statistique discrète, les écritures flottantes d'une même valeur sont à 1e-15 les unes des autres et deux valeurs distinctes à plus de 1e-3 : aucune chaîne d'écarts compris entre 0,5e-12 et 1e-12 n'est possible (raisonnement) ;
- un test unitaire tient les deux écritures ensemble sur un calcul réel à égalités (`tests/unitaires/test_p_famille.R:499-506`).

**Signalement 2 de `coder-1` (C-7).** C'est D-10, ci-dessus.

## 2. Constats de version

### AP-1 — Mann-Kendall au-delà de 8 années : fausses alertes plus fréquentes que le seuil dans un ordre défavorable des volumes

- **Nature** : décision à reconfirmer.
- **Importance** : normale. La taille d'intérêt, T = 8, n'est pas touchée.
- **Objet** : D-16 (et, par contexte, D-13 et D-14) ; `.tex`, fiche `fiche:mann-kendall`, rubrique 7 (l. 12393-12394) et `sec:base-residus` (l. 11041-11051).

**Constat et preuve.**

1. *Ce que dit le document.* À T = 8, sachant π̂ constant, le taux de rejet de Mann-Kendall dépend de l'ordre des volumes ; dans un ordre défavorable il est « au voisinage du seuil nominal 0,10 » (0,098 à 0,106), pour une taille exacte de 0,0610 (l. 11041-11045). À T > 8, « l'écart du niveau à cette loi, sachant π̂ constant, n'y est pas mesuré » (l. 12394). *Vérifié*, lecture.
2. *Pourquoi T = 8 est un cas favorable.* À T = 8 la loi de S est grossière : la plus grande taille atteignable sous 0,10 vaut 0,0610. L'effet de sélection multiplie ce taux par 1,6 environ et l'amène à 0,10, pas au-delà. Cette marge disparaît quand T croît. *Vérifié par calcul exact* (mesure 2, `.mk_loi_exacte()`) : taille exacte de « p < 0,10 » de 0,0610 (T = 8), 0,0752 (9), 0,0726 (10), 0,0866 (11), 0,0863 (12), **0,09998 (13)**, 0,0795 (14), 0,0926 (15).
3. *Mesure indicative à T = 13* (mesure 1). Plan : ratios i.i.d. (δ = 1 vrai, β et γ du jeu J2, comme le plan P3 de `tests/calibration_regime_p_exactes_t8.R`), 13 volumes en progression géométrique de 50 à 300, ajustement par `usp_ajuster()`, régime par `usp_regime()$pi_constant`, rejet si la p exacte est sous le seuil. L'ordre « creux » (petits volumes en milieu de période) a été fixé avant l'exécution, non cherché. Sortie :

```
== controle T = 8 (J2, P3) : jeux ajustes 433, a pi estime constant 212 (0.490)
   region p < 0,10 : |S| >= 16, taille exacte 0.06101
   accord mk_p_exacte() / region sur 150 jeux : 150
   ordre reel_J2 : sachant pi constant, 0,10 : 0.0047 [0.0001 ; 0.0260]
   ordre creux   : sachant pi constant, 0,10 : 0.1085 [0.0700 ; 0.1583] ; 0,05 : 0.0613 [0.0331 ; 0.1026]
   ordres au hasard (10 par jeu), sachant pi constant, 0,10 : 0.0627 (controle : taille exacte)
== T = 13 (volumes 50 a 300, P3) : jeux ajustes 1402, a pi estime constant 715 (0.510)
   region p < 0,10 : |S| >= 28, taille exacte 0.09998 ; p < 0,05 : |S| >= 34, taille 0.04218
   accord mk_p_exacte() / region sur 150 jeux : 150
   ordre creux     : sachant pi constant, 0,10 : 0.1497 [0.1243 ; 0.1779] ; 0,05 : 0.0559 [0.0403 ; 0.0754] ; tous jeux 0,10 : 0.1041
   ordre bosse     : sachant pi constant, 0,10 : 0.0517 [0.0367 ; 0.0706] ; 0,05 : 0.0196 [0.0107 ; 0.0326] ; tous jeux 0,10 : 0.0963
   ordre croissant : sachant pi constant, 0,10 : 0.0797 [0.0609 ; 0.1021] ; 0,05 : 0.0280 [0.0172 ; 0.0429]
   ordres au hasard (10 par jeu), sachant pi constant, 0,10 : 0.0999 (controle : taille exacte)
```

   Lecture. Les contrôles tiennent : à T = 8 la part des jeux à π̂ constant (0,490) et les deux taux retrouvent le tableau de #661 (0,5016 ; 0,0173 dans l'ordre réel ; 0,1011 dans l'ordre défavorable retenu) à l'incertitude près ; sur des ordres tirés au hasard le taux est la taille exacte (0,0627 et 0,0999), comme le veut le résultat exact du document ; sur tous les jeux, sans condition, le taux est la taille. À T = 13, dans l'ordre « creux », **le taux de rejet sachant π̂ constant est de 0,150, intervalle de Clopper-Pearson à 95 % [0,124 ; 0,178], pour un seuil de 0,10** : le seuil nominal est exclu. Dans l'ordre inverse (« bosse ») il tombe à 0,052 : le test y est deux fois moins sensible que sa taille.
4. *Statut.* **Constat de simulation indicatif** : un seul plan, un seul jeu de volumes, 715 jeux à π̂ constant, six cellules lues (trois ordres, deux seuils) sans correction de multiplicité, script hors dépôt. Rien n'établit que l'ordre « creux » soit le plus défavorable, ni ce que vaut le taux sous δ < 1 ou sur des volumes resserrés. *Non vérifié* : T = 10 à 12 et T = 15.
5. *Ce que #714 y change.* Rien : de 13 à 49 années, la p simulée remplacée estimait la même p exacte, et de 9 à 12 la p exacte était déjà retenue. Le constat porte sur une limite antérieure, que D-16 déclare « non mesurée » et maintient.
6. *Rapport avec CV-1* (tranché le 26/12/2026 : décision maintenue, document complété, mesure programmée avec #676). CV-1 portait sur T = 8. **Fait nouveau** : la taille exacte atteint le seuil à T = 13 (point 2) et une première mesure y place le taux au-dessus du seuil (point 3). Le document constate déjà un dépassement du même ordre à T = 8 pour Durbin-Watson, dont la loi est continue (0,1349 [0,1204 ; 0,1504] sous le plan IV, l. 11053-11056) : l'effet de sélection n'a rien de propre à Mann-Kendall, seule la marge de T = 8 l'était.

**Ce que cela change.** Aucun σ_USP, aucun résultat à T = 8. Pour un historique de plus de 8 années (la crédibilité n'atteint 100 % qu'à 10 années au barème court et 15 au barème long, `R/engine.R:277-283` : ce sont les longueurs que vise une entreprise), quand δ̂ = 1 et que les petits volumes sont en milieu de période, une `ALERTE` de Mann-Kendall survient sous le modèle plus souvent que le seuil ne l'annonce (indication : 15 fois sur 100 au lieu de 10 au plus) ; quand ils sont aux extrémités, un `OK` est une preuve plus faible encore. Le dossier dit aujourd'hui « voisinage du seuil nominal », ce qui n'est établi qu'à T = 8.

**Solutions.**

1. **Maintenir la règle, écrire l'indication et programmer la mesure.** Deux phrases au document (la marge de T = 8 tient à la loi grossière de S ; indication à T = 13) et une mesure versionnée : `tests/calibration_regime_ordre_volumes_t8.R` généralisé à T = 10, 13 et 15, ordre choisi sur une moitié des jeux et lu sur l'autre, 20 000 jeux par plan. Effet : aucun résultat ne change. Coût : un rappel borné de `docwriter` ou le passage de la branche qui portera la mesure ; une demi-journée de `coder` ; environ 35 minutes de calcul sur un cœur (30 ajustements par seconde mesurés ici).
2. **Maintenir sans rien ajouter.** Le document dit déjà « non mesuré à T > 8 ». Coût nul ; le lecteur d'un dossier à 13 ou 15 années n'a ni le sens ni l'ordre de grandeur de l'écart.
3. **Restreindre le verdict au-delà de 8 années** (diagnostic à π̂ constant et volumes non constants, ou p conditionnelle au régime). Change des verdicts, demande un visa et une calibration ; prématuré sur une seule mesure indicative.

**Avis du relecteur.** Solution 1, la mesure étant jointe au protocole de #676, qui prévoit déjà la mesure au bord δ̂ = 1 dans l'ordre défavorable des volumes (D-98, lot d'une autre consultation) et vient après l'étiquette ; y inclure T = 10, longueur de pleine crédibilité du barème court, que je n'ai pas mesurée. Ce constat ne s'oppose pas à la clôture de la version : la règle n'a pas changé de fond, et le document déclare déjà la limite.

### AP-2 — Des chiffres du document viennent de mesures dont le script ne se relance pas, sans règle écrite

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-113 (partagée avec `architect`), et D-7 qui s'y appuie.

**Constat et preuve.**

1. *Vérifié* : `git show <sha>:docs/latex/doc_tests_usp.tex | grep -c 'sans script versionné'` rend 3 à `4c5423d2` et 6 à `f6c08ce5`. Les deux mentions de C2-2 sont l. 19702 (corrélation entre années, effet de la tolérance : baisse de 0,0005 en moyenne, 0,002 au plus) et l. 20669 (p de famille de M3 changée dans un cas sur cinq, de 0,04 au plus).
2. *Vérifié* : la règle a été posée par un avis d'`actuary` seul (`actuary-8-validation-document.md`, « Traçabilité du passage E » : « Un relevé dans `docs/tableaux/` n'est pas nécessaire […] la mesure est annexe et ne fonde aucun verdict »). Aucune règle de `docs/latex/CONVENTIONS.md` n'en parle (relevé de l'inventaire, non revérifié ici).
3. *Vérifié* : pour C2-2 les scripts existent dans le dépôt (`docs/revues/20261228-c2-2-p-values-et-lois/scripts-actuary/`), « tels qu'exécutés », avec des chemins de session : le README du dossier dit qu'ils « ne se relancent pas sans adaptation ». La mention du document est donc plus sévère que la réalité, mais le résultat est le même pour un tiers : le chiffre ne se remesure pas par une commande.
4. Ces deux chiffres ne sont pas tous « annexes » : ils fondent D-7, la décision de **ne pas remesurer** les niveaux et les puissances Merz-Wüthrich publiés avec l'ancien comptage.
5. *Vérifié par recalcul* (mesure 2) : les valeurs de `sec:ex-aequo` données « hors moteur » pour Mann-Kendall sont justes (0,073 à 0,103 à T = 8 ; 0,127 à T = 13) ; celle des suites (0,20) l'est aussi, par un calcul à la main. *Non vérifié* : les deux chiffres du point 1, et ceux de Spearman (0,101 à 0,108).
6. La mesure d'AP-1 est dans le même cas tant que ses deux scripts ne sont pas versés : elle n'est donnée ici que comme indication, pour décider d'une mesure versionnée.

**Ce que cela change.** Aucun résultat. Pour le dossier : la règle du projet est qu'un chiffre se remesure ; ici six passages s'en écartent, et le nombre croît à chaque branche documentaire.

**Solutions.**

1. **Maintenir**, comme une tolérance de fait.
2. **Écrire la règle** dans `docs/latex/CONVENTIONS.md` : admis pour une réserve qui ne fonde ni verdict ni décision de méthode, conditions dites, script versé et cité au suivi ; un chiffre qui fonde une décision de méthode demande un script relançable et un relevé. Coût : un commit `docs:`.
3. **Rendre relançables les deux mesures qui fondent D-7** (un script sous `tests/`, un relevé sous `docs/tableaux/`), ou constater que la relance de #677 au gel remesure ces niveaux avec le comptage courant, ce qui rend D-7 sans objet (question 2 du § 4). Coût : une demi-journée de `coder`.

**Avis du relecteur.** Solution 2 maintenant, solution 3 selon la réponse à la question 2. Le volet d'organisation relève d'`architect`, qui rend son propre verdict sur D-113.

## 3. Défauts mineurs

- **m-1** — `R/engine.R:6061-6066` (`DETAIL_P_GLOBALE`) : le texte de la p globale donne le nombre de tests sans dire qu'une ligne à verdict par p exacte, sans p Monte-Carlo, n'y est pas comptée ; seul le document le dit (`fiche:p-globale`, et `sec:lecture-conjointe`).
- **m-2** — `docs/latex/doc_tests_usp.tex:20670-20674` : l'épreuve lognormale de l'effet de la tolérance a été faite à 1e-11, dix fois la tolérance du moteur (`scripts-actuary/doc10-f2.R:2`, `doc11-s0.R:6`) ; le document ne le dit pas. La conclusion tient (verdict de D-203).
- **m-3** — `docs/latex/doc_tests_usp.tex:4579-4581` : à T = 13 le document ne cite que deux paires d'ex æquo (0,127). Une paire donne 0,113 et un triplet 0,111 (mesure 2) : le dépassement du seuil ne tient pas au seul cas cité. Avec deux paires, il vient de la variance corrigée des ex æquo, appliquée au Z observé seul (comparaison des S : 0,0987).
- **m-4** — `app.R:679` : « À T = 8, les lois asymptotiques sont peu fiables » affirme plus que le document, qui écrit qu'aucune n'a de « validité établie à T = 8 » (`doc_tests_usp.tex:8170-8171`).
- **m-5** — `R/engine.R:8342-8347` (`loi_ind_r`) : « r_t i.i.d. » est écrit aussi dans la bande de tolérance, où π̂ n'est constant qu'à la tolérance près.
- **m-6** — `docs/latex/doc_tests_usp.tex:19702` et `20669` : « sans script versionné » alors que les scripts sont versés, non relançables (AP-2, point 3).

## 4. Questions pour un autre relecteur

1. **`architect`** — D-34 et D-33 : deux scripts de mesure non relançables relèvent du critère E6 de l'ADR 0018 (reproductibilité), qui en fait une issue ; la consigne de sélectivité les écarte. Laquelle des deux règles s'applique à un défaut de reproductibilité d'une mesure publiée ? Emplacement : PR #743, « Constats mineurs écartés », ligne sur `tests/couverture_ic_sigma_mw_t8.R` et `tests/niveau_mw_trapeze_t8.R`.
2. **`actuary` (lot du document, D-99) et `architect`** — la relance unique de #677 au gel couvre-t-elle les niveaux Merz-Wüthrich (`tests/calibration_mc_mw_t8.R`), après alignement des six copies de `taille_lissee()` (D-6) ? Si oui, la réserve de D-7 tombe au gel ; sinon elle reste, appuyée sur deux chiffres non relançables (AP-2).
3. **`actuary` (lot du document, D-98)** — protocole de #676 : y joindre la mesure à T > 8 d'AP-1 ?
4. **`audit`** (étape 7) — D-187 : trois p Monte-Carlo figées par `identical()` (`tests/unitaires/test_plancher_mc.R:641`, `653` ; `test_p_famille.R:505`) tiennent-elles sous Windows, où des feuilles de `stats_boot` dérivent de 1,8e-6 ?
5. **`app-review`** (étape 7) — à π̂ variable, les lignes sur ratios bruts sont des tests à verdict et des membres des familles (`tableau-713.md`, § 3 : la famille E. passe de 5 à 4 tests quand la ligne des suites sur ratios bruts en sort) ; la sélection par défaut les retire de la restitution (`R/display_helpers.R:268-273` ; `app.R:680-681`). Le rapport figé montre-t-il leur verdict, ou les nomme-t-il parmi les tests exclus ? Choix antérieur à l'intervalle, non examiné ici.

## 5. Retour

- **Statut** : `partiel`. Les 40 décisions ont un verdict ; la section « Nature des p-values et validité à T = 8 » n'a été lue en entier que jusqu'à la l. 8529, le reste par ses lignes modifiées (§ 1.1) ; les avis et tableaux de C2-2 autres que `tableau-713.md` et `actuary-6` n'ont pas été relus ligne à ligne.
- **Résultat** : 38 décisions confirmées, 2 renvoyées ; 2 constats, tous deux des décisions à reconfirmer d'importance normale ; 6 défauts mineurs ; 5 questions pour d'autres relecteurs ; aucun défaut bloquant ni majeur.
- **Preuves**
  - *Vérifiées* : lectures citées par `fichier:ligne` ; mesure 1 (taux de rejet de Mann-Kendall sachant π̂ constant, T = 8 et T = 13) et mesure 2 (taux exacts avec ex æquo, tailles exactes de T = 8 à 15, chaîne d'écarts), commandes et sorties au § 1.2 et dans les constats ; décompte des mentions par `git show` et `grep -c`.
  - *Hypothèses* : absence d'égalité créée par la tolérance pour une statistique continue (D-2) ; sens conservateur de l'entrée d'une ligne par sa p exacte (D-10) ; effet de Smirnov inchangé entre 1e-11 et 1e-12 (D-203).
  - *Non vérifié* : les chiffres des l. 19702 et 20669 du document ; T = 10 à 12 et T = 15 pour AP-1 ; les tableaux de #712, #714 et #715 ligne à ligne.
- **Informations manquantes** : aucune source introuvable. La mesure d'AP-1 est indicative ; son protocole complet est décrit à la solution 1.
- **Décisions non résolues** (mainteneur) : AP-1 et AP-2.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : validité au-delà de T = 8 qu'aucun résultat exact ni aucune simulation versionnée ne tranche (AP-1). Aucun désaccord avec `audit` ni avec un ADR. Aucun changement de résultat.
- **Constats hors périmètre** : aucun au-delà des défauts mineurs du § 3 et de la question 5 du § 4. Critère de l'ADR 0018 : m-2 et m-5, E5 de portée faible (un texte dit un peu plus que ce qui est fait) ; m-1, m-3, m-4 et m-6, aucun (omission ou formulation) ; la question 1 du § 4 porte sur un E6 déjà écarté.
- **Prochaine action recommandée** : soumettre AP-1 et AP-2 au mainteneur ; verser les deux scripts de mesure avec ce rapport, ou dire qu'ils ne le sont pas.
