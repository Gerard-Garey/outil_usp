# Troisième revue de version 4.0.0, étape 3 : inventaire par relecteur (31/12/2026)

> *Rédigé par la session principale (IA).* Les 203 décisions de `docs/revue-de-version.md`, rubrique 2, groupées par premier relecteur. Auteur, date et lieu de consignation : même numéro dans la rubrique 2.

## `actuary` (65 en premier relecteur, 89 en tout)

| N° | Décision | Aussi relue par |
|---|---|---|
| D-1 | **Visa de #712** : les simulations égales à l'observé à 1e-12 près comptent comme égales ; au coin 7 × 7, p 0,042 → 0,050, `ECHEC` → `ALERTE` (3 graines sur 21), une p globale 0,100 → 0,095 (coin 6 × 6, graine 8, B = 199). |  |
| D-2 | La règle vaut pour **toutes** les statistiques des deux catalogues et le bootstrap du rapport de vraisemblance, par aplatissement commun de l'observé et des simulations (1e-12, plancher 1, absolu sous 1) ; écartés : calcul des statistiques en entiers, simple limite au document. | `audit` |
| D-3 | Le même aplatissement est fait dans `engine_p_mc()` et `.engine_minp_rangs()`, pour que rang et p de ligne coïncident ; une p de famille ou globale peut donc varier dans les deux sens. |  |
| D-4 | Le plancher `p_min_mc` garde son propre comptage tolérant, centré sur l'extrémité, et la garde `min(p_min_mc, p)` reste. | `audit` |
| D-5 | `fk_recalcul()` (quatre copies) garde une écriture indépendante du moteur, 1e-12 en dur, contre la proposition d'`audit` d'appeler `engine_aplatir_ex_aequo()` ; l'oracle `m_rejet_oracle()`, lui, emploie la fonction du moteur. | `audit` |
| D-6 | Les six copies de `taille_lissee()` gardent le comptage au bit près (écart d'au plus 0,0004), à aligner avant une nouvelle mesure Merz-Wüthrich. |  |
| D-7 | Les niveaux et puissances Merz-Wüthrich publiés avec l'ancien comptage ne sont pas remesurés : le document le dit, avec le sens et l'ampleur de l'effet mesurés « sans script versionné ». |  |
| D-8 | **Visa de #713** : plus de p de Monte-Carlo des suites avec des ex æquo à la médiane, en connaissance de deux pertes (verdict fondé possible dès T = 9 ; `ECHEC` exact sorti de la p globale, 0,025 → 0,320, environ 0,083 s'il y comptait). |  |
| D-9 | Condition n₁ + n₂ < 2⌊n/2⌋, motif `MOTIF_MC_RUNS_EX_AEQUO` par le champ `non_definie` ; la p exacte conditionnelle reste retenue sur z_t à π̂ constant ; reproduire l'égalité dans les simulations est écarté (méthode nouvelle à calibrer). | `audit` |
| D-10 | Une ligne à p exacte sans p de Monte-Carlo (suites, Cox-Stuart) reste hors des p de famille et globale, même en `ECHEC` ; l'y faire entrer par sa p exacte est écarté. |  |
| D-11 | En Merz-Wüthrich, la condition porte sur l'observé seul : une réplication à ex æquo garde son Z. |  |
| D-13 | **Visa de #714** : p exacte de Mann-Kendall retenue de 13 à 49 années à la place de la p simulée ; verdict changé dans les deux sens près d'un seuil (environ 2 séries sur 100). |  |
| D-14 | La borne 49 (`T_MAX_LOI_MK`) est un domaine de calcul calé sur `cor.test()`, non une limite statistique ; à T ≥ 50, Monte-Carlo. |  |
| D-15 | Le champ `loi` de Mann-Kendall est calculé ligne à ligne et nomme chaque condition manquante ; au-delà de 49 années, une mention de régime (M21c) ouvre le commentaire. | `audit` |
| D-16 | Le niveau de cette p exacte sachant π̂ constant n'est pas mesuré à T > 8 : le document le dit, la retenir est maintenu (la p simulée avait la même limite). |  |
| D-17 | Avec des ex æquo, la p de Monte-Carlo de Mann-Kendall et de Spearman reste retenue comme approximation, déclarée avec ses taux à T = 8 et à T = 13 (0,127) ; la loi exacte de S avec ex æquo est une évolution, non une correction. |  |
| D-18 | #715 : LR et LR* rendus exactement nuls dans toute la bande des volumes constants (1e-6), ce qui supprime une p de Monte-Carlo finie ; `surface$au_bord` vaut `NA`. | `audit` |
| D-20 | Juste hors de la bande, une p de Monte-Carlo faible sur un LR négligeable est laissée telle quelle, avec une réserve à la fiche (« rang, non grandeur »). |  |
| D-21 | « LR = 0 : borne aussi vraisemblable que delta estime » remplace « borne atteinte par l'estimation », et un LR > 0 sans p de Monte-Carlo est dit « écart à la borne non jugé ». |  |
| D-22 | #716 : la loi de Student du test d'équivalence est dite approchée pour toute marge, fixée a priori comprise, et la marge est écrite telle que saisie. |  |
| D-25 | #612 : quatre p-values changées en novembre (et non trois) sont validées après coup, sans nouveau visa ni correction. |  |
| D-35 | **Visa de #717** : un CSV dont les lignes ne se lisent pas une à une est refusé, en connaissance de cinq formes lues justement et refusées aussi. |  |
| D-36 | La règle de longueur est littérale : un triangle aux lignes courtes est refusé, y compris au-delà de 15 années si Excel omet les séparateurs (non vérifié) ; admettre ces lignes ou avertir est écarté. |  |
| D-42 | Limites admises et écrites : deux fautes qui se compensent sur une ligne, vecteur en ligne à virgules décimales. |  |
| D-44 | **Visa de #718** : trapèze sans en-tête ou à colonne d'années mal titrée refusé, en connaissance des triangles justes refusés aussi. |  |
| D-45 | Titres numériques : pas constant à 1e-9 relatif et strictement positif ; jours cumulés, âges arrondis et dates en numéros de série sont refusés sans tolérance ; millésimes admis avec avertissement. |  |
| D-46 | Un triangle **carré** transposé n'est pas détecté : il est calculé, avec un résultat faux, ce que l'aide et le document disent désormais. |  |
| D-47 | Colonne d'années : refus sur deux conditions, titre vide ou sans chiffre et entiers de 1 en 1 sur toutes les lignes (cinq au moins) ; écartés : règle d'`audit` (titre), contenu seul, liste de titres admis. |  |
| D-51 | **Visa de cette extension**, en connaissance d'une contrepartie plus large qu'annoncée (« N, N+1… » refusé dès une valeur projetée). |  |
| D-52 | Règle à quatre conditions (titre sans chiffre, un autre titre à chiffre, colonne pleine sur cinq lignes au moins, une autre colonne pleine) ; exception au principe de #491 (valeurs projetées signalées sans refus) ; titre seul et contenu seul écartés. |  |
| D-53 | Les cas non détectés (titre avec chiffre, case vide, aucun titre à chiffre) sont **figés par des tests** comme limites. |  |
| D-63 | Refus de `&#13;` reconfirmé, comme précaution, sa justification du 26/12 (« aucun écrivain ne les produit ») étant fausse. |  |
| D-64 | Une balise `<sheet>` sans relation (ou à `Type` inattendu) reste passée sans refus, σ_USP faux possible : écartée du code par A-30 bien qu'elle remplisse E1, limite écrite au document. | `audit` |
| D-73 | La ligne « Cellule aberrante » nomme la cellule de plus petite p-value de Student (indices de base 0, facteur en cause), et la parenthèse sur n_j = 3 est omise à zéro : trois écarts au texte prévu. |  |
| D-75 | Sur ratios bruts à π̂ constant, la loi de Durbin-Watson et de Grubbs est dite indicative parce que r_t est lognormal, y compris dans la bande de tolérance ; la ligne des suites garde l'ancien motif, connu inexact, sans correction. |  |
| D-76 | Seuil de détection de la constante imprimé à deux chiffres significatifs sous 10 %, bien que l'écart au seuil de Monte-Carlo aille jusqu'à un quart. |  |
| D-80 | Deux `ts` de périodes différentes sont refusées, avec ou sans T, comme une `ts` non annuelle. |  |
| D-81 | Une matrice à plusieurs colonnes à la place d'une série est refusée dans tous les cas. |  |
| D-82 | Une `ts` déclarée « année la plus récente en premier » est refusée. |  |
| D-83 | Les séries `zoo` et `xts` sont refusées, paquet chargé ou non ; un triangle de ces classes reste calculé. |  |
| D-84 | Les entiers `integer64` sont convertis par valeur, refusés si `bit64` n'est pas chargé ; les autres attributs sont retirés après lecture de la forme et des périodes. | `audit` |
| D-85 | Une seule série `ts` annuelle face à un vecteur est appariée par rang, sans message ; tolérance `TOL_PERIODE_TS` de 1e-5 sur les périodes. |  |
| D-86 | **Visa de #732** : 14 σ_USP devenus refus (certains justes), 7 refus ou erreurs devenus σ_USP, 1 corrigé, 3 cas à verdicts retrouvés ; aussi montrés par le tableau : trois objets changés par leurs seuls attributs, et le graphique des réserves d'un triangle `mts`, désormais tracé. |  |
| D-93 | L'alignement du 8 × 7 sur le carré (K2b, #612) est requalifié : acquis par construction, et non mesuré, ce qui retire un appui à V2 sans rouvrir la décision du 25/11, qui tient par K1, K2′, K3 et K4. |  |
| D-94 | La propriété est énoncée sous condition (aucun triangle simulé du carré retiré sur sa seule dernière cellule ; `cumuls_retires` à `FALSE` suffit), tenue sur les 4 000 carrés ; égalité en loi seulement si ce retrait est impossible ; MSEP, σ_USP et intervalle exclus. |  |
| D-95 | L'écart du premier quartile, jugé significatif le 25/11 (14 contre 1), est relu comme aléa de tirages non alignés, sur 66 triangles vérifiés sans script versionné. |  |
| D-96 | Un excès de la pente relative est écrit aussi sur le 8 × 6, sans correction de multiplicité, ce qui est dit. |  |
| D-97 | La p conditionnelle au régime du bord n'est pas retenue (règle V3h inchangée) : motif réécrit, conservatrice en moyenne sur J2 et J3 et moins puissante ; Goldfeld-Quandt excepté. |  |
| D-98 | Le protocole de #676 reçoit la mesure au bord δ̂ = 1 dans l'ordre défavorable des volumes, « la p retenue au bord » devant être reposée ensuite. |  |
| D-99 | #677 : la seconde exécution est citée comme preuve d'identité de calcul entre deux états du moteur, non comme réplication ; le document dit que rien n'est établi pour le moteur courant, ni pour les réserves ; la relance reste unique, au gel. |  |
| D-100 | Niveau de la p de Monte-Carlo de Bartels : compatible avec la taille lissée ; l'écart de J2 au bord 1 est attribué au tri par régime ; J1 et J2 ne sont pas réunis. |  |
| D-101 | Écart à la formule (G5) de Mack déclaré : la paire à deux facteurs reste écartée (0,359 ; 0,269 avec elle), avec son motif. |  |
| D-102 | Encadré du choix de base : p exactes à π̂ constant seulement, aucune p asymptotique retenue ; la base u_t est un contrôle de cohérence de la pondération. |  |
| D-103 | Le profil en γ, parfois au-dessus du minimum, est déclaré au document avec sa cause, sans correction. | `audit` |
| D-104 | Smirnov : la loi limite de `ks.test()` à T ≥ 200, rangée dans `p_exacte`, est une limite écrite, sans correction du code. |  |
| D-105 | Réserve n° 1 : à δ = 1, seule la **loi** de la statistique est conservée ; le niveau de ces lignes est déclaré non mesuré (il ne l'était pas auparavant). |  |
| D-107 | « Un seul test désigné par base » n'est pas une règle générale de la batterie : il vaut pour trois alternatives nommées ; reclasser une autre ligne demande une décision. | `architect` |
| D-160 | La relance de #677 au gel relève les md5 de `tests/outils_tests.R` et de `tests/taux_franchissement_reperes.R` sur son propre SHA, sans recopier la spécification, ces fichiers ayant changé par des commentaires. |  |
| D-167 | L'aide de Personnalisation ne dit plus les p-values asymptotiques « valides » mais « peu fiables » à T = 8, dit que la ligne z_t fait foi « qu'elle porte ou non un verdict », et cite T = 8 sans recopier le seuil du moteur. |  |
| D-178 | La lecture des bandes tient en huit textes fixes, choisis par la variante du régime et les bandes tracées ; pour la dispersion-niveau, le texte énonce la règle de construction et non un taux. |  |
| D-179 | Sous la dispersion-niveau, le texte énonce la règle de construction (« un cas sur dix au plus ») et non un taux ; le QQ-plot garde « environ un cas sur dix ». Écarté : annoter `CONTEXT.md` pour admettre le taux partout. |  |
| D-189 | À T = 8, l'absence d'égalité perdue ou créée est établie par l'énumération des 40 320 ordres d'**un** jeu, pour sept statistiques discrètes, avec nombre de valeurs et plus petit écart en dur ; Smirnov à 4 contre 4 seulement, `Runsr` non repris. |  |
| D-190 | La loi exacte de Mann-Kendall se juge d'abord contre des valeurs en arithmétique entière exacte, écrites en dur pour sept T (à 1e-12 près), et `cor.test()` n'est qu'un second témoin, à 1e-8 près dans la batterie et 1e-12 dans le tableau. |  |
| D-191 | Dans les scripts de mesure, deux valeurs à moins de 1e-12 forment désormais **un atome** ; le test disait l'inverse (« restent deux valeurs isolées »). | `audit` |
| D-203 | L'épreuve lognormale de l'effet de la tolérance (Smirnov changé à T = 9, 11 et 15, inchangé à T = 8, 10 et 14) repose sur un jeu simulé par T et une tolérance de 1e-11, non celle du moteur (1e-12). |  |

## `regulatory` (11 en premier relecteur, 11 en tout)

| N° | Décision | Aussi relue par |
|---|---|---|
| D-56 | Les règles d'en-tête du triangle sont dites « précautions de l'outil, sans ancrage dans le texte ». | `actuary` |
| D-74 | Libellé H4 « independance (lecture de l'outil) et validite du MV », la citation portant sur la seule validité du MV. | `actuary` |
| D-106 | L'indépendance de l'outil est dite contredite « en général » en réserve n° 1, sauf sinistres tous éteints dans l'exercice. | `actuary` |
| D-108 | Péréquation : deux autres textes sont cités comme éclairant la lecture sans la trancher ; le rattachement à l'art. 218 reste un raisonnement de l'outil, et l'objection est écrite. | `actuary` |
| D-109 | Exigences de données de la péréquation : la première applique le règlement sous une forme stricte propre à l'outil, les deux autres sont de l'outil ; un exercice mêlé en réserve n° 1 et la réduction du triangle en réserve n° 2 sont décrits. | `actuary` |
| D-110 | Réserve n° 2, péréquation : la forme sous laquelle les effets du système entrent dans le triangle (conflit possible avec D(2)(h)) est déclarée non examinée. | `actuary` |
| D-115 | E11 réécrite : `\dateconsultation` se déplace au gel d'une version et avant la remise seulement, toutes les sources étant consultées le même jour ; la base LEGI vaut consultation à six conditions. | `actuary` |
| D-116 | Critère d'entrée dans la liste d'E11 : une source y est quand le document en constate l'état à une date ; la directive 2009/138/CE entre donc dans la veille et non dans E11, et l'entrée du règlement 2015/2013 ne s'ancre qu'au premier déplacement de la date. | `actuary` |
| D-117 | Toutes les sources d'E11 sont consultées le même jour, qui est la date retenue (et non celle du dernier incrément LEGI) ; `sec:biblio` nomme la base réellement lue. | `architect` |
| D-173 | L'aide de saisie d'y_t en primes dit « non réestimée depuis (…, lecture retenue par l'outil) » ; en réserve n° 1, elle exclut les sinistres survenus pendant l'exercice. | `actuary` |
| D-174 | Dans cette aide, « lecture retenue par l'outil » ne qualifie que B(1)(a) ; C(1)(a) est donné comme texte, et les autres exigences sur les données (dépenses de gestion, catastrophes, réassurance) n'y sont pas rappelées. | `actuary` |

## `architect` (75 en premier relecteur, 82 en tout)

| N° | Décision | Aussi relue par |
|---|---|---|
| D-19 | Le tableau de #715 est visé par `actuary` seul, sans visa du mainteneur, ni verdict ni p retenue ne changeant. |  |
| D-24 | Le moteur « avant » d'un script de tableau se lit dans un commit de la branche de travail, jamais dans la seule branche éphémère. |  |
| D-26 | Seconde et dernière reprise de `docwriter` en C2-2, au-delà du plafond de la règle 9, pour ce cas seul. |  |
| D-27 | Trois ajouts à #678 (relevé Windows jugé dans un clone complet ; batterie unitaire comprise ; `test_garde_etiquettes.R` lancé depuis Git Bash). |  |
| D-28 | L'exception (d) de la règle 9 (déplacement de `\dateconsultation` au gel, après la revue finale, relu par `regulatory`) est confirmée expressément. |  |
| D-29 | L'archivage de la feuille de route et l'allègement de `CONTEXT.md` viennent après la revue `-3` et l'étiquette 4.1.0, sur une branche à part ; ordre avec #676 non fixé. |  |
| D-30 | Les branches éphémères et de sauvegarde sont supprimées par le mainteneur, la suppression étant refusée aux sessions. |  |
| D-31 | #741 est créée, puis traitée en correctif rapide avant C2-3. |  |
| D-33 | **Sélectivité** : à partir du 29/12, un constat nouveau n'est gardé que s'il est bloquant ou majeur ; mesure temporaire, plus stricte que l'ADR 0018, levée si une version à nouvelles caractéristiques est lancée. |  |
| D-34 | Deux autres scripts de mesure (#387, #567), bloqués par leur contrôle des graines, ne sont pas réparés et n'ont pas d'issue. | `actuary` |
| D-37 | Un seul lecteur de CSV dans le moteur, `engine_lire_csv()`, employé par l'application, le README et `usp_lire_vecteur()`. |  |
| D-41 | Un fichier absent, vide ou illisible reste une erreur ordinaire, au message fixe de l'application, et non un refus motivé. |  |
| D-43 | **Extension de #718** à la colonne d'années d'un trapèze titrée autrement que `i`, défaut majeur antérieur, sans issue nouvelle. |  |
| D-49 | Désaccord entre deux consultations d'`actuary` sur le motif de la colonne d'années (triangle transposé), tranché par la mesure, sans escalade. |  |
| D-50 | **Seconde extension de #718** à la colonne en plus d'un trapèze (« Total », « Primes », « Ultime », titre vide), défaut majeur antérieur trouvé par la revue finale (H-2), corrigé dans la branche. |  |
| D-55 | `avertissements_lecture` reste un sous-ensemble d'`avertissements` et porte désormais aussi les millésimes. |  |
| D-58 | Vérification en R de base (répertoire ZIP64 lu par le moteur, sans `memDecompress()`), pour les seules parties lues. | `audit` |
| D-60 | **Visa de #720** : première feuille masquée refusée et nommée ; un `state` répété, préfixé ou inconnu l'est aussi. | `actuary` |
| D-61 | La feuille lue est rendue par l'attribut `feuille_lue`, sans changer la signature d'`engine_lire_xlsx()` ; l'application la nomme à l'import, non au démarrage. |  |
| D-65 | Cinq visas demandés un par un, au fil de l'eau, au lieu de la séance groupée décidée le 27/12 ; le mineur 4 m-5 passe avant #720 pour que les visas portent sur le moteur final. |  |
| D-66 | Seconde et dernière reprise de `docwriter` en C2-3 (C-1), pour ce cas seul. |  |
| D-67 | L'empreinte du résultat est le md5 d'un texte canonique de l'objet entier (nombres en `%.17g`, attributs triés, entier et double égaux confondus, `NA` et `NaN` distincts), non plus de l'objet sérialisé. |  |
| D-68 | Sont confondus par construction : entier et double égaux, NA entier et NA double, 0 et -0, ordre des attributs. | `audit` |
| D-69 | Un type non prévu dans l'objet (fonction, environnement, complexe) lève une erreur plutôt qu'une empreinte partielle. |  |
| D-70 | Les empreintes des rapports déjà produits ne sont plus comparables ; aucun numéro de format n'est inscrit dans l'empreinte, seul le texte de statut change. |  |
| D-71 | Les points d'entrée du moteur fixent aussi `scipen = 0` et `digits = 7`. |  |
| D-78 | Une règle unique, `.engine_valeurs_simples()`, retire classe et attributs des séries, garde le type entier ou double, et garde dimensions et noms d'un triangle. | `actuary` |
| D-87 | **Numéro 4.1.0 gardé** malgré les refus nouveaux de `run_engine()` : ces entrées sont traitées comme mal formées ; portée limitée à ces cas, confirmation au gel. |  |
| D-88 | Le σ_USP corrigé de A-68 entre un appel admis par 4.0.0 et 4.1.0 est tenu pour la seule exception connue à la condition de rang mineur ; la question sur le numéro ne le nommait pas, à montrer au gel. | `actuary` |
| D-89 | La condition se prouve à quatre substitutions de texte près contre le moteur d'avant #670 (liste fermée, chacune devant servir), `parametre_final` restant comparé à `v4.0.0` sans substitution. | `audit` |
| D-90 | Tout commit qui change `R/engine.R` ou `R/display_helpers.R`, même un commentaire, verse un nouveau relevé (environ dix minutes), sinon la CI est rouge. |  |
| D-91 | La fin de vie de cette preuve n'est pas décidée : renvoyée au gel (#678). |  |
| D-92 | C3 s'ouvre sur sept fermetures, avec un avis d'`actuary` en amont de `docwriter` ; #677 et #735 restent ouvertes ; écartés : sans avis amont, mineurs scindés. |  |
| D-111 | `docs/exigences.md`, § 5.1, reçoit la date de référence et les déclarations, comme transcription des ADR 0019, 0022 et 0024 ; la nature des données (#55) en est laissée hors. |  |
| D-112 | R1 est corrigée une seconde fois dans le rappel borné de la revue finale, sur autorisation expresse ; `audit` jugeait ce rappel de droit, `actuary` le soumettait au mainteneur. |  |
| D-113 | Des valeurs issues de mesures sans script versionné sont admises au document si leurs conditions sont dites (mesures de C2-2 et de C3). | `actuary` |
| D-114 | Dates et empreintes de mesure sortent du `.tex`, qui renvoie au fichier de résultats ; elles vont au suivi. |  |
| D-118 | `\versiondoc` est relevée d'un rang par `docwriter`, une fois par branche qui modifie le `.tex` (5.7 à 5.10 dans l'intervalle), indépendamment de `Version`. |  |
| D-119 | Les tableaux du 25/12 de #669 et #670 sont relancés sous leur nom d'origine et comparés aux valeurs visées ; à partir du 31/12, #702 écrit un relevé daté distinct. |  |
| D-121 | Le second regard sur un texte dicté par `actuary` vaut pour tous les fichiers, sans reprise de B5 : 34 remplacements hors du `.tex` restent non relus. |  |
| D-122 | Relecteur désigné : `regulatory` pour un passage réglementaire, sinon une consultation neuve d'`actuary-approfondi` ; la PR nomme les textes dictés et leurs relecteurs ; une réserve dit ce qui doit être vrai, sans dicter la phrase. |  |
| D-123 | Décompte du plafond des reprises de `docwriter` : la relecture du diff d'une reprise n'est pas une nouvelle vérification, et les réserves se rendent toutes en une fois. |  |
| D-124 | Portée du visa, précisions : tout changement du md5 de `R/engine.R`, même par un commentaire, fait refaire le tableau ; un nouveau visa est dû si une ligne change, s'ajoute ou disparaît ; une retouche d'interface, de test ou de script n'en demande pas, contrôles consignés dans la PR. |  |
| D-125 | « Toutes les relectures rendues » s'entend des relectures du diff de l'issue ou du groupe ; la revue finale de branche vient après le visa. |  |
| D-126 | Quand un test d'interface dépend d'un message du moteur, le commit `moteur:` en porte une version intermédiaire annoncée, et le commit `app:` la version visée ; la pratique de D-163 devient une règle. |  |
| D-127 | Forme des visas groupés : une seule branche éphémère nommée d'après la première issue, un commit et un tableau par issue, tous les tableaux rejoués au moteur final avant la séance, puis de nouveau en confirmation après la dernière entrée. |  |
| D-128 | Une correction ou un refus dans un groupe : branche éphémère recréée depuis la tête courante de la branche de travail, sans réécrire de commit, tableaux suivants refaits, point 4 repris pour tout le groupe ; un visa donné n'est redemandé que si une de ses lignes change. |  |
| D-129 | Plafond de Fable, précision : une relance ciblée sur la même question ne compte pas comme une consultation de plus. |  |
| D-130 | Rang du numéro : les précédents de B4 et de la lecture des fichiers sont écrits, avec l'état de chacun des quatre cas ouverts ; (b) n'est tranché que pour un fichier refusé à la lecture, (c) que pour un test devenu diagnostic, (a) et (d) restent ouverts. |  |
| D-131 | Le workflow `circuit-technique` compte pour manquante une batterie lancée par lot ou par liste de fichiers, même jointe à une batterie complète dans une seule commande. |  |
| D-132 | C2 est étendue, au-delà de ses cinq issues, à cinq commits d'alignement sur `Gerard-Garey/Modele_vibe_code` (`227cf596`), placés en tête et sans issue. |  |
| D-133 | Écarts au modèle gardés : charte LaTeX et script des libellés non repris, actions de la CI non limitées à celles de GitHub (`r-lib`, `xu-cheng`). |  |
| D-134 | Le handoff devient le fichier unique `docs/handoff.md`, dernier commit de la branche ; la décision remplace, un jour après, CV-17 (cas unique, fichier retiré). Écartés : commentaire de PR, fichier retiré après lecture, les deux formes. |  |
| D-135 | Les points 1 à 7 de l'ADR 0025 (fichier, commit, verrou avant la sortie du brouillon, contrôle, lecture) sont repris du modèle sans nouvel examen un par un ; le contrôle est un script lancé par la session, sans job de CI. |  |
| D-136 | Écarts propres au dépôt : ordre de fin de branche (handoff en dernier, après le PDF), branches sans handoff, périodes GPT non visées. |  |
| D-137 | Les batteries ne sont pas relancées pour le handoff si une liste de chemins n'a pas changé ; cette liste est tenue dans `docs/agents/handoff.md`, qui fait foi et l'étend au `.tex` et à `docs/tableaux/`. |  |
| D-138 | Règles du modèle ajoutées à `CLAUDE.md` : affirmation sur le code appuyée sur une mesure exécutée, chiffre remesuré et non recopié, ADR accepté jamais réécrit, `main` fusionnée dans la branche de travail après un correctif rapide, `gh api` comme voie d'accès en session cloud. |  |
| D-139 | Gabarit d'ADR (`0000-gabarit.md`) avec une rubrique « Options écartées » obligatoire ; les ADR antérieurs ne sont pas repris. |  |
| D-140 | La CI refuse une fiche sans `name`, `description`, `tools` ou `model`, et tout fichier sensible versionné ; ces contrôles sont dans « Fiches d'agents », non requis sur `main` tant que #673 n'est pas réglé, et leurs limites (majuscules, `.Renviron.site`, guillemet) sont laissées. |  |
| D-141 | La protection de `main` est versionnée (`.github/ruleset-main.json`) comme copie descriptive, jamais appliquée d'elle-même, à tenir à jour dans la branche qui la change ; celle de `main-GPT` ne l'est pas. |  |
| D-142 | La trace d'un visa est la ligne du § 4 et la rubrique « Résultats modifiés » de la PR (tableau, SHA visé, date) ; un commentaire de PR n'en tient pas lieu, le mainteneur et la session partant du même compte ; la liste des visas dans le message de l'étiquette est portée à #678. |  |
| D-143 | Un tableau visé entre octet pour octet, contrôlé par SHA d'objet (ou `cmp` avec l'artefact de la CI) ; la mention du visa n'est jamais dans le fichier, et toute relance écrit un autre fichier. |  |
| D-145 | Aucune exemption par SHA n'est ajoutée pour JS3 et 3.1.1 : le script les refuse désormais, et leur acceptation passée n'est pas rejugée ; le relevé de JS3 est complété dans le test seul. |  |
| D-148 | Le hook de session installe `shiny` et `plotly` par apt, pour le seul R d'apt ; `openxlsx`, `boot` et `zip` ne sont pas installés, leurs tests sautant en session cloud, et la CI reste la référence des versions. |  |
| D-149 | Repli d'étiquette : `poser_etiquette_repli.sh` remplace le bloc de l'ADR 0021, qui est marqué remplacé et non retiré, contre la lettre du critère de #690. |  |
| D-161 | La table `tests/durees_unitaires.tsv` n'est pas refaite, les trois lots de la CI finissant à moins de 30 s d'écart ; le même choix est repris en C2-4 et C2-5. |  |
| D-166 | La sélection ne porte plus que `cle` et `garde` ; la base est une propriété de la ligne ; `filtrer_selection()` refuse une table vide ou une sélection non alignée. | `app-review`, `actuary` |
| D-168 | Une seule liste, `entrees_panneau()`, porte les noms des arguments de `run_engine()`, lui est transmise par `do.call()` et est gardée à côté du résultat, jamais dans l'objet. | `app-review` |
| D-180 | Pratique : les copies de travail des agents se font par `git clone`, jamais par `cp -r` d'un worktree, qui partage l'index ; deux réalisations simultanées vont dans un `git worktree` détaché par agent, la session appliquant un patch par issue. |  |
| D-181 | Pratique : la batterie complète passe avant tout push de code, y compris pour un changement d'interface, depuis la CI rouge de `72e0027`. |  |
| D-183 | L'audit de la présente revue porte sur le diff et, en entier, sur `.claude/agents/` et les skills `audit-main-gpt` et `periode-gpt`. |  |
| D-184 | Un audit complet ne peut être reporté qu'une fois : si la revue précédente ne l'a pas mené, la suivante le mène avant sa première séance. |  |
| D-185 | L'exemple du README (« Usage sans Shiny ») est exécuté par la batterie : il doit tenir en deux lignes de lecture, sans recette propre, et rendre les objets de l'application. | `audit` |
| D-201 | Le relevé de #702 (31/12) réimprime la phrase du visa du 25/12, donné sur un autre moteur, parce que les 14 σ_USP visés sont retrouvés à 1e-6 près. |  |
| D-202 | Les scripts des mesures d'agents sont versés « tels qu'exécutés », non relançables sans adaptation (chemins de session), en C2-2 et C2-3 ; en C2-6, seuls ceux d'`app-review` le sont ; en C3, aucun. |  |

## `audit` (40 en premier relecteur, 57 en tout)

| N° | Décision | Aussi relue par |
|---|---|---|
| D-12 | `usp_tests()` distingue les statistiques observées des lignes (`stats_obs`) de celles du bootstrap (`boot$stats_obs`), pour `Runsr` seulement. |  |
| D-23 | Un seul script par famille de tableaux (`tests/tableau_p_values_et_lois.R`, une section par issue, moteurs « avant » à SHA et md5 figés), dont une section rejouée au moteur final peut rendre un échec attendu (#713 après #714), dit dans l'en-tête. |  |
| D-32 | Le contrôle des graines n'écarte que les deux bornes d'une ligne de forme exacte `PLAGE_<nom> <- c(L1, L2)` égales à la plage du script ; `tests/simulation_jm1_trapeze_t8.R`, à md5 figé, n'est pas modifié. | `actuary` |
| D-38 | Ordre fixe des refus : octet nul, guillemets impairs, cellule sur plusieurs lignes, ligne 1 vide, nombre de champs différent. |  |
| D-39 | Une ligne sans séparateur, vide ou de blancs, n'est pas jugée à la lecture mais à l'interprétation. |  |
| D-40 | L'option de session `encoding` est fixée à `native.enc` pendant la lecture ; un fichier gzip, bzip2 ou xz reste lu. |  |
| D-48 | Pour cette règle, un titre « V1 » ou « X1 » à sa propre position est tenu pour vide (emploi de `.entete_absent()`, antérieure). | `actuary` |
| D-54 | Ordre des refus d'un triangle : règles antérieures, en-têtes, cellules non numériques, colonne d'années, colonne en plus, puis `mw_valider_triangle()`. |  |
| D-57 | **Visa de #719** : classeur à CRC-32, taille ou répertoire incohérents, ou à partie en double (casse ignorée), refusé, valeurs intactes comprises ; Excel non essayé. | `actuary` |
| D-59 | Un fichier qui n'est pas une archive garde l'erreur ordinaire ; une archive incomplète devient un refus motivé, dont le conseil est de reprendre une copie intacte et non de réenregistrer. |  |
| D-62 | **Visa de #721** : `&#10;` et `&#9;` lus comme en clair dans le seul texte des cellules ; refusés dans une cellule nombre et dans les attributs. | `actuary` |
| D-72 | Limites admises sans correction : texte non ASCII sans marque d'encodage, coût d'environ 1 s à B = 9 999, affichage du rapport non protégé de `scipen`. |  |
| D-77 | Les sept références reçoivent des patchs de texte (60 champs), sans régénération. |  |
| D-79 | `.engine_defauts_forme()` lit la forme et la période **avant** toute inversion ou troncature ; en cas de défaut, ni l'une ni l'autre n'a lieu. |  |
| D-120 | Les valeurs visées (14 σ_USP de #670, 16 refus de #669) sont écrites en dur ; la phrase du visa n'est produite que si le calcul concorde à 1e-6. |  |
| D-144 | Le juge Windows rend un seul verdict, qui exige la batterie unitaire complète en code 0, sans option, et un fichier de sortie de plus dans le relevé. | `architect` |
| D-146 | Les sauts de tests admis forment une liste close de huit motifs ; l'absence de `shiny`, `plotly`, `boot`, `zip` ou du PNG n'en fait pas partie. |  |
| D-147 | Un SHA inconnu fait refuser le relevé sans `--references`, mais n'est qu'un avertissement avec ; un SHA connu exige des références égales à l'octet. |  |
| D-150 | La pose de repli de l'étiquette est un script à arrêts explicites, testé aussi sans `set -e`, et refusé par « source ». | `architect` |
| D-151 | Le filtre `moteur` de la CI reçoit quatre dossiers entiers (`docs/latex`, `tableaux`, `specifications`, `revues`) ; aucun test ne confronte cette liste aux chemins lus, un test nouveau devant l'y ajouter à la main. |  |
| D-152 | Le filtre compte aussi le chemin d'origine d'un renommage et les noms accentués ; la condition « `latex` seul » de l'agrégat est gardée bien que sans cas possible. |  |
| D-153 | La complétude des arguments de `run_engine()` porte sur leurs noms, comparés à `formals()`, chacun jugé contre l'appel direct. |  |
| D-154 | Les cas négatifs des gardes sont jugés sur le message de la garde visée ; onze ajouts au décompte de la concordance restent sans cas négatif propre, et sont nommés dans l'en-tête au lieu d'être testés. |  |
| D-155 | Une option inconnue de la concordance est refusée ; sous `--bloquant`, une seule fiche sans étendue lisible ou un journal coupé rend le code 2. |  |
| D-156 | `echec_attendu()` n'accepte que FALSE ou un message : une erreur R, NA ou NULL est un échec ; `proche()` refuse une longueur nulle. |  |
| D-157 | `tableau_levee_mw04.R` rejoue deux moteurs figés par SHA et md5, et non l'arbre courant ; le tableau versé n'est jamais écrasé. |  |
| D-158 | Les listes de scripts à garde d'écriture sont contrôlées dans les deux sens, avec exemptions nommées ; quatre scripts ont des affectations écartées du contrôle d'ordre. |  |
| D-159 | `zoo`, `xts` et `integer64` sont **simulés** dans les tests ; l'accord avec les vrais paquets a été vérifié une fois, à la main, le 31/12/2026. | `actuary` |
| D-175 | Une colonne à C(i,j) constant garde son nuage et sa droite f_j, avec `a` et `b` NA ensemble. | `architect` |
| D-186 | Lire un CSV « comme avant #717 » se juge contre l'ancienne recette de l'application, recopiée dans le test, sur tous les CSV de `tests/donnees/` **et de `docs/revues/`**. |  |
| D-187 | Des p Monte-Carlo sont figées par `identical()` dans la batterie unitaire : 0,05 (corrélation, coin 7 × 7, graine 12), 0,58 (Smirnov, T = 11) et 0,155 (p globale, coin 6 × 6, graine 3). | `actuary` |
| D-188 | Le comptage de contrôle des égalités se fait à 1e-9, choisi « loin au-dessus de l'arrondi et loin sous l'écart entre deux valeurs distinctes », et non à la tolérance du moteur. | `actuary` |
| D-192 | Les attendus du trapèze 8 × 6 (p de famille 26, 486, 2 et 8 sur 1 000 ; trois lignes à verdict sensible) sont lus dans sa référence, et non dans une spécification ; un recalcul indépendant contrôle les premiers. | `actuary` |
| D-193 | Plusieurs tests exigent que la liste des cas couverts soit celle de `tests/reference/`, complète. |  |
| D-194 | Le nombre d'assertions des processus Shiny est figé (83 et 265) ; quand une dépendance manque, le scénario rend VRAI sous un libellé « saute » pour garder ce nombre, la ligne `[saute]` étant écrite à part. |  |
| D-196 | L'intégrité d'un classeur est éprouvée sur des archives construites octet par octet, et le CRC-32 contre zlib (74 longueurs) et six valeurs connues ; un nom de partie altéré au répertoire peut rendre l'**erreur ordinaire** et non le refus motivé. |  |
| D-197 | Restent admis : octets avant ou après l'archive, commentaire, entrée de dossier répétée, partie non lue à somme fausse. |  |
| D-198 | Un tableau compare les objets entiers par `identical()` (n'admettant qu'une liste fermée de chemins), exige au moins 1 000 feuilles, et décale σ_USP de deux écarts machine comme cas négatif. |  |
| D-199 | Les effectifs attendus sont en dur : 38 classeurs du corpus dont 36 à σ_USP rendu, 7 classeurs de triangle dont 5 acceptés, 21 graines dont 3 franchissements (12, 18 et 20). |  |
| D-200 | En C2-3, les six tableaux comparent tous au même moteur d'avant, celui de `main` (`a3d7f5c2`), et chacun contrôle que l'effet des issues déjà entrées ne s'y mêle pas ; en C2-2, chaque tableau partait du moteur de l'issue précédente. |  |

## `app-review` (12 en premier relecteur, 14 en tout)

| N° | Décision | Aussi relue par |
|---|---|---|
| D-162 | La version de la grille est incrémentée par l'ajout, le retrait **et tout changement de méthode**, recopie faite ou non ; un second clic avant liaison est refusé. | `audit` |
| D-163 | Le champ Segment porte la clé du catalogue (« XIV-3 »), lue par `segment_recevable()` seule, qui rend le couple segment-annexe ou NULL. | `audit` |
| D-164 | Une clé irrecevable refuse le clic sans appeler le moteur et retire le résultat, alors que l'aperçu continue sans segment, au barème court. |  |
| D-165 | Après II → XIV → II et une relance rapide, le calcul porte sur le segment montré au clic alors que la liste finit sur le premier ; ce cas est gardé, l'État et le signal de résultat périmé le disant. |  |
| D-169 | Un résultat périmé reste affiché et exportable, avec un signal en tête des onglets et au bloc État ; il n'est pas retiré. |  |
| D-170 | Pendant une transition (grille non liée, segment ou T non alignés), le signal précédent est gardé. |  |
| D-171 | Les CSV se nomment `usp_<objet>_<méthode>_<annexe>-<segment>_<horodatage>`, par un seul assembleur ; leur contenu est inchangé ; le rapport figé garde son nom, sans segment. |  |
| D-172 | Le statut d'import ne dit que la lecture, sans verdict de validité, et se range par famille de données (séries ; triangle). |  |
| D-176 | La limite de neuf panneaux de régression est gardée ; les colonnes non tracées sont nommées par une phrase. |  |
| D-177 | Les règles et le script d'impression ont un siège unique dans `display_helpers.R`, partagé par l'application et le rapport interactif, qui embarque donc un script propre à l'outil. | `architect` |
| D-182 | Pratique : la version du poste, plotly.js 2.11.1, est substituée au navigateur à celle du paquet de la session (2.28.0) pour tout ou partie des mesures d'`app-review`, le reste étant mesuré sous 2.28.0 ; ses scripts sont versés sans chemin de session. | `architect` |
| D-195 | Les corrections visuelles (légendes, titres d'axes, surface, impression) sont figées par des valeurs de mise en page et des textes de code, le rendu au navigateur n'étant pas rejoué. | `audit` |
