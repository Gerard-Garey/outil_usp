# Relecture bornée des textes dictés R-1, R-2 et R-3 (commits `e6ebfcd6` et `a37f8a12`)

**Les trois passages sont conformes, sans réserve. Aucun texte à proposer : la seconde reprise n'est pas nécessaire au titre de cette relecture. Aucune issue proposée.**

Relecture sur la tête `9fede2d7`. Rien n'a été modifié dans le dépôt.

## Sources lues

- **JOUE L 12 du 17.1.2015** : p. 143 (art. 219) en texte ; p. 276-277 (annexe XVII, section D, paragraphes 1 et 2) en rendu graphique.
- **Consolidations du 14.11.2024 et du 30.1.2027** : art. 19, 149 et 219, texte identique dans les deux (comparaison exécutée) ; section D, paragraphes 1 et 2, lus dans les deux. J'ai aussi cherché « péréquation » dans les deux consolidations entières.
- **Règlement d'exécution (UE) 2015/2013** : lu en entier à l'Office des publications, le 1.1.2027.
- **Directive 2009/138/CE, art. 109 bis, paragraphes 1 à 5** : consolidation du 17.1.2025, lue à l'Office des publications le même jour. Je n'ai pas cherché de consolidation plus récente.
- **Non lus** : la loi néerlandaise (Zorgverzekeringswet) et les orientations EIOPA-BoS-25/249. Le texte en place ne leur prête rien.

## Passage 1 : `sec:segments`, l. 2996-3002 (R-1). Conforme

| Élément | Verdict | Source ou preuve |
|---|---|---|
| D(1) : « montants de paiements cumulés relatifs aux sinistres, par année d'accident et par année de développement » | conforme | p. 276. Paraphrase fidèle. « D'assurance ou de réassurance dans le segment s » est omis sans conséquence ; l'énoncé plus complet figure vers la l. 6986. |
| « ni le règlement délégué […] ne disent comment y répartir les effets du système » | conforme, portée juste | « Péréquation » n'apparaît que dans l'art. 149. Son paragraphe 2, points b) et c), inclut les effets du système dans des « montants annuels », sans ventilation par année d'accident et de développement. L'annexe XVII n'en parle pas. |
| « ni l'article 109 bis de la directive » | conforme | Les paragraphes 4 et 5 visent la « répartition des remboursements […] entre entreprises », donc autre chose. Le paragraphe 5, a), ne mentionne que « la période annuelle à laquelle il se rapporte ». « Y » renvoie clairement au triangle : pas de confusion possible. |
| « ni le règlement d'exécution (UE) 2015/2013 » | conforme | L'article premier ne donne que 2,7 % et 5 %. Les considérants ne disent rien des données. |
| « peut être incompatible avec les hypothèses de D(2)(h) » | conforme | p. 276-277, points i à iv. La phrase reste une possibilité, non attribuée au texte. |
| « Cette question n'a pas été étudiée : les tests de la partie III éprouvent ces hypothèses […], sans les établir » | conforme pour la partie réglementaire | Cohérent avec la l. 6998 et avec le tableau M1 à M3 de `sec:mw`, qui couvre les points i à iv sous la formalisation de l'outil. Le fond statistique reste à confirmer par `actuary`, comme le suivi le prévoit. |
| « documenter et […] justifier la répartition retenue (article 219, paragraphe 1, point e) ii)) » | conforme | p. 143 : « choix des hypothèses utilisées pour élaborer et ajuster les données », avec un répertoire des hypothèses et « une justification du choix des hypothèses ». Les deux verbes sont couverts par le point cité. |

## Passage 2 : `sec:segments`, l. 3002-3007 (R-2). Conforme

- **Exigences visées** : la parenthèse « montants après effets du système, flux traités comme dans la mesure de volume » reprend exactement les deuxième et troisième exigences énoncées plus haut.
- **Pas de contradiction avec la première exigence** : le document dit que la « règle stricte » (toutes les années sous ce régime) est aussi celle de l'outil, mais il la rattache à deux exigences du règlement. « Les deux autres » restent donc bien les seules « propres à l'outil ».
- **Suite de la phrase** : elle est exacte. Dans l'art. 149, paragraphe 2, points b) et c), l'estimation ne joue que dans les bornes du paragraphe. Les effets du système y sont mentionnés pour les sinistres et les provisions, non pour la prime acquise.
- **« La troisième peut peser plus que la déclaration elle-même »** : le renvoi aux « trois exigences » reste compréhensible, car la phrase nomme aussitôt les flux et la mesure de volume.

## Passage 3 : `sec:controles`, l. 6390-6393 (R-3). Conforme

| Élément | Verdict | Source ou preuve |
|---|---|---|
| Justifier : art. 19, paragraphe 1, point b) | conforme | « aucune donnée pertinente n'est exclue de ce calcul sans justification ». Le mot « pertinente » n'est pas repris, mais la phrase n'est pas une citation. La restriction est écrite vers la l. 3108, et la formulation suit celle du reste du document. |
| Rendu applicable par l'art. 219, paragraphe 1, point a) | conforme | p. 143 : le point a) renvoie à l'art. 19, paragraphes 1, 2 et 3, les références aux provisions techniques s'entendant comme visant les paramètres propres. |
| Documenter : art. 219, paragraphe 1, point e) | conforme | « les données et le processus de leur élaboration sont pleinement documentés ». Citer le point entier est juste. |
| « Le motif invite à supprimer les lignes ou les colonnes » | conforme au code | `TEXTE_REFUS_LIGNES_MASQUEES` et `MOTIF_COLONNES_MASQUEES` portent tous deux « supprimer celles qui ne doivent pas etre lues ». |
| « l'outil ne garde pas trace d'une année supprimée dans le fichier » | conforme, **mesuré** | Voir ci-dessous. Le rapport `regulatory-5` ne le tenait que d'une déduction du code. |

**Mesure** : script `/tmp/claude-0/s/250433500012/scratchpad/m.R`, non versé au dépôt. Données fictives, tableaux transmis directement aux fonctions d'interprétation, sans passer par un fichier.

- **Série de dix années, `T = 8`** : `n_fournies = 10` et une ligne « profondeur » dans `engine_derogations()`.
- **Même série, deux premières années supprimées** : `n_fournies = 8`, aucune ligne de dérogation, aucun avertissement de lecture.
- **Triangle privé de ses deux premières années d'accident** (étiquettes commençant à 2) : accepté, `I = 7`. Aucun avertissement ne signale la suppression.
- **Année supprimée au milieu d'une série avec colonne t** : refusée (« annees non consecutives »). Cela ne contredit pas la phrase : l'outil détecte un trou, il ne conserve pas la trace de l'année.

## Hors des trois passages

Le commit `a37f8a12` modifie aussi le paragraphe « Valeurs invisibles : limites » (colonnes masquées exportées en CSV, réserve R4 d'`actuary`). Il ne cite aucune disposition réglementaire. Je n'en ai pas vérifié les mesures : ce texte relève d'une relecture par une autre consultation d'`actuary`.

Fichier relu : `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`.
