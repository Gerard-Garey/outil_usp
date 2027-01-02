# Relecture du diff `d422abbb..4375a7f3` (règle 9) : VALIDÉ, avec une réserve mineure (R6)

Dix passages relus dans leur paragraphe ou leur fiche, renvois compris. Neuf sont validés sans réserve. Le dixième (R6) est incomplet d'un cas, que le document mesure lui-même deux pages plus haut. La phrase de `sec:segments` demandée par `regulatory` est confirmée. Aucun résultat de l'outil n'est touché.

`docs/latex` et `R/` sont identiques entre `4375a7f3` et la tête (`9fede2d7`) ; moteur `3a07c604…`.

## Verdict par passage

| Passage (ligne à la tête) | Verdict | Motif |
|---|---|---|
| **R1**, l. 14542, `fiche:foc`, rubrique 6 | **validé** | Voir « R1 » ci-dessous. |
| **R2**, l. 11231, `sec:base-residus`, adaptation comprise | **validé** | Borne basse 0,128 au-dessus de 0,10. `ALERTE` ou `ECHEC` est exact (0,0611 des jeux sous 0,05). « Dans le cas mesuré… » garde la condition « sachant π̂_t constant » et lève l'ambiguïté de « Dans ce cas ». « N'est pas exclu » n'affirme rien au-delà de T = 13. « Sans script versionné » reste conforme à `CONVENTIONS.md`, l. 28 (script versé sous `docs/revues/`, cité au suivi). |
| **R3**, l. 6258, limite (ii), adaptation comprise | **validé** | Remesuré : 1 à 7 puis 0, lu avec l'information de rangement ; 2015 à 2021 puis 0, refusé (« annees non consecutives »). « Si elles sont numérotées » corrige bien le rattachement du participe. |
| **R4**, l. 6398, « Valeurs invisibles » | **validé** | Cohérent avec le refus des colonnes masquées en classeur et avec « Seule la relecture… couvre ces cas ». L'export n'a pas été refait : deux mesures concordantes sont versées. |
| **R5**, l. 15017, `fiche:suites-ratios-bruts`, adaptation comprise | **validé** | Conforme à `engine_p_mc()` : en bilatéral, plancher `2(1 + min(N_haut, N_bas))/(B+1)`, donc fixé par l'extrémité la plus rare. « Aucun sens général n'est établi » est juste. « Fixe ce plancher » est plus clair que « le fixe ». |
| **R6**, l. 6462, « Lecteur unique et ses limites » | **réserve mineure** | Voir ci-dessous. L'adaptation « Aucun classeur écrit par Excel n'a été essayé » est validée : elle concorde avec les autres mentions d'Excel. |
| **R-1**, l. 2996, `sec:segments` | **validé** | D(1) et D(2)(h) relus dans les deux consolidations : « montants de paiements cumulés relatifs aux sinistres ». Silence borné aux trois textes lus par `regulatory`. |
| **R-1, phrase sur la partie III** | **confirmée** | Voir ci-dessous. |
| **R-2**, l. 3002 | **validé** | La parenthèse désigne bien les deuxième et troisième exigences. « La troisième peut peser plus… » garde son antécédent. |
| **R-3**, l. 6390 | **validé** | Art. 19, § 1, b), et art. 219, § 1, a) et e), relus dans les deux consolidations ; même formule qu'en l. 3104-3107. « Ne garde pas trace » est exact : `n_fournies` ne compte que les années reçues. |
| **Suivi** (`I.md`, `II.md`, `III-H.md`) | **validé** | Textes retirés, sources et adaptations exacts. Le script `mk13_12000.R` est bien au chemin cité. Une ligne s'ajoute si R6 est reprise. |

### Phrase de `sec:segments`, demandée par `regulatory`
« Les tests de la partie III éprouvent ces hypothèses sur le triangle fourni, sans les établir » est juste.
- **Chaque point de D(2)(h) a au moins une ligne de type test** sur le triangle de contrôle (exécuté) :
  - (iii) : cinq lignes de M1 ;
  - (iv) : deux lignes de M2 ;
  - (i) : effets calendaires, homogénéité entre années et Durbin-Watson, en M3 ;
  - (ii) : corrélation entre années de développement adjacentes, dans la lecture de l'outil.
- **Même affirmation ailleurs** : `sec:controles` (l. 6998) et l'introduction de la partie III (« un test qui ne rejette pas ne les établit pas »).
- **Portée correcte** : ces tests jugent le triangle fourni, non la façon d'y répartir les effets du système. C'est ce que dit la phrase qui précède (« Cette question n'a pas été étudiée »).

### R1 : le point laissé au relecteur
« Le taux n'est mesuré ni sous un autre modèle » reste exact.
- **2 000 `OK` par jeu** : lu dans les tableaux du 08/10/2026 (source de la section citée) et du 26/12/2026.
- **#158, 4 400 jeux** : 0 `ECHEC` publié, mais ces jeux sont construits (volumes resserrés, ratios conservés ou peu bruités) et non simulés sous un modèle ajusté.
- **#158, 1 238 jeux** : aucun nombre d'`ECHEC` n'est publié.

## Réserve

### R6. Mineure, touche σ_USP — l. 6460-6466

- **En place** : « deux autres classeurs enregistrés par LibreOffice, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un 0, ont au contraire été lus sans message avec un résultat faux […]. Hors de ces deux cas, l'absence de valeur lue fausse […] reste une hypothèse ».
- **Défaut** : il y a un troisième cas mesuré, décrit au même paragraphe « Formule sans résultat enregistré », limite (ii). C'est la dernière année restée à 0 dans un classeur réenregistré par LibreOffice. « Hors de ces deux cas… une hypothèse » est donc contredit par le document.
- **Preuve** : j'ai refait l'essai.
  - Classeur XlsxWriter dont la dernière année est en formule, réenregistré par LibreOffice.
  - t lu 1 à 7 puis 0, avec l'information de rangement.
  - À T = 6, σ_USP vaut **0,1060316** au lieu de 0,1178. À T = 8, il est juste (0,1114524).
- **Origine** : le texte dicté par `actuary-12` ne visait que les lectures « sans message », mais la phrase de conclusion n'a pas cette restriction.
- **Texte proposé**, à partir de « première feuille masquée » :

> ~; trois autres classeurs enregistrés par LibreOffice ont au contraire été lus avec un résultat faux~: deux sans message, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un~0~; le troisième, dont la dernière année était restée à~0, pour une série tronquée et avec la seule information de rangement (paragraphes «~Valeurs invisibles~» et «~Formule sans résultat enregistré~»). Aucun classeur écrit par Excel n'a été essayé. Hors de ces trois cas, l'absence de valeur lue

La suite (« fausse sur un classeur de ces deux tableurs reste une hypothèse… ») ne change pas.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : diff validé avec une réserve mineure. Les quatre adaptations de `docwriter` (R2, R3, R5, R6) sont validées, et la phrase sur la partie III est confirmée.
- **Preuves**
  - *Vérifiées par exécution* (un processus, essais courts) : lecture de trois colonnes t ; classeur XlsxWriter réenregistré par LibreOffice, σ_USP à T = 6 et T = 8 ; types des lignes M1 à M3 sur le triangle de contrôle (B = 99).
  - *Scripts, non versés* :
    - `/tmp/claude-0/s/250433500012/scratchpad/w.py`
    - `/tmp/claude-0/s/250433500012/scratchpad/m.R`
    - `/tmp/claude-0/s/250433500012/scratchpad/m2.R`
    - `/tmp/claude-0/s/250433500012/scratchpad/m3.R`
  - *Vérifiées par lecture* : `engine_p_mc()` ; tableaux de #158, #166 et #297 ; sortie `mk13_12000.txt` ; art. 19 et 219, D(1) et D(2)(h) dans les deux consolidations ; `CONVENTIONS.md`, l. 28.
  - *Reprises sans les refaire* : simulation à T = 13 ; 0,1380, 0,0993 et 0,1178 ; export CSV à colonne masquée ; silence de l'article 109 bis et du règlement 2015/2013 (lus par `regulatory`) ; identité des fonctions d'ajustement entre les deux moteurs (`cmpf.R`).
  - *Non vérifié* : Excel ; compilation (contrôles de `docwriter` repris).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : suite à donner à R6. Elle touche σ_USP d'une série tronquée, donc la session ne peut pas l'écarter seule (plancher de la sélectivité) : elle la corrige, ou la soumet au mainteneur.
- **Critères déclenchés** : aucun. Complément à `actuary-12`, non désaccord de fond ; aucun changement de résultat.
- **Textes dictés** : le remplacement de R6 est de ma main. S'il est posé, une autre consultation que moi le relit en place.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : seconde et dernière reprise de `docwriter`, bornée à cette phrase et à sa ligne de suivi dans `I.md`, notée d'une ligne dans la PR et relue sur son diff par une consultation neuve ; puis le PDF. Les autres passages n'ont plus besoin de relecture.
