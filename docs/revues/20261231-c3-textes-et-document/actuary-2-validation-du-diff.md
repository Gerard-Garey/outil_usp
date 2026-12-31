> *Rédigé par l'agent actuary (IA), fiche `actuary-approfondi`, consultation neuve, 31/12/2026. Lecture seule : rien n'a été écrit dans le dépôt ni sur GitHub.*

# C3, tâche 5 : validation du diff du document et des annotations d'ADR

## Verdict : **validé avec réserves**

- **Aucun chiffre remesuré n'est faux et aucun résultat ne change.** Les textes sur #691, #677, #732, l'encadré z_t, l'écart à (G5) et le profil en γ sont justes.
- **Six réserves à corriger** : R1 est la plus importante, R2 à R6 sont mineures. Quatre portent sur le `.tex` (la reprise unique de `docwriter`), deux sur l'ADR 0001 et `CONTEXT.md`.
- Les quatre remplacements du `.tex` ont été essayés sur une copie hors dépôt :
  - `pdflatex` : 3 passes, 0 erreur, 509 pages ;
  - concordance `--strict` : 0 écart ;
  - `controle_doc_nd.R --bloquant` : code 0, aucune fiche en violation ; `mw:m4gr` à 13 962 caractères sur 15 500.
- **Je dicte ces textes : une autre consultation relit la reprise** (règle 9). R1 à R6 ne touchent pas la lecture du règlement.

## 1. Réserves à corriger

### R1. `sec:t8`, l. 8891-8895 : le motif du rejet de V3b au bord contredit la règle énoncée plus loin (#689)

**Gravité** : moyenne. C'est une justification de méthode dans un dossier ACPR.

**Défaut**
- Le texte posé dit que l'outil ne retient pas la p conditionnelle au bord « pour deux motifs » : Breusch-Pagan, et l'ordre défavorable non mesuré.
- Le document donne ailleurs la vraie règle (`sec:calibration-mc`, « Règle retenue par l'outil ») : V3b et V3a, « conservatrices aux bords, sont écartées ».
- Les résultats (c) de la même section la chiffrent. Aux bords, le taux moyen des huit statistiques passe de 0,099-0,101 à 0,071-0,083, avec 52 baisses significatives du taux de rejet sous alternatives.
- Le motif principal manque donc, et « deux motifs » est inexact.
- Le texte ne dit pas non plus que Mann-Kendall retient au bord sa p **exacte** : aucune p de Monte-Carlo n'y est retenue, ni marginale ni conditionnelle.

**Preuve** : lecture des deux passages. Les chiffres cités sont, eux, exacts (T1 bis relu).

**Remplacer** de « L'outil ne la retient pas au bord, pour deux motifs. » jusqu'à « tableau~T1~bis de » par :
```latex
  L'outil ne la retient pas au bord~: elle y rend conservateurs les tests d'hétéroscédasticité, de valeurs aberrantes et
  d'asymétrie, et y perd de la puissance (règle retenue, section~\ref{sec:calibration-mc}). Ainsi, sur J2, le taux de Breusch--Pagan
  studentisé, seul test de~H2, passe de $0{,}1205$ $[0{,}0976~;~0{,}1465]$ à $0{,}0554$
  $[0{,}0399~;~0{,}0747]$ (sur J1, de $0{,}128$ à $0{,}110$, plus près du seuil). En outre, son niveau n'est mesuré
  dans aucun ordre des volumes défavorable à Mann--Kendall, où l'écart de la p-value exacte, celle que cette ligne
  retient au bord, est libéral (constats de simulation, tableau~T1~bis de
```
La fiche de Mann-Kendall renvoie à `sec:t8` pour les motifs : elle n'est pas à toucher.

### R2. `sec:boot-mw`, l. 7273-7274 : généralisation fausse (#691)

**Gravité** : mineure, mais en contradiction avec l'alinéa qui précède.

**Défaut** : « un 8×7 et un 8×6 n'ont pas la même batterie » est faux quand la colonne J−1 du 8×7 est dégénérée. L'alinéa précédent dit justement que la batterie est alors celle du 8×6.

**Preuve, mesurée** : 8×7 du triangle de contrôle avec deux derniers facteurs égaux, contre le 8×6, B = 99, tirages alignés. Les 13 p de Monte-Carlo, les 12 statistiques simulées hors Alpha et tous les verdicts sont identiques.

**Remplacer** par :
```latex
Elle ne vaut que pour la colonne à un seul facteur~: un $8\times7$ et un $8\times6$ n'ont pas la même
batterie, hors le cas d'une colonne $J-1$ dégénérée (alinéa précédent).
```

### R3. `sec:calibration-mc`, l. 21140 : « de même la ligne de Shapiro–Wilk » a changé de sens (#677)

**Gravité** : mineure, trompeuse.

**Défaut** : ce qui précède est désormais « Bartels […] est mesurée par la seconde exécution ». « De même » fait donc croire que la ligne de Shapiro-Wilk à loi nulle simulée l'est aussi. Or ses taux (0,0945 et 0,0914) viennent de la **première** mesure, et la ligne a été retirée du moteur depuis.

**Remplacer** « ~; de même la ligne de Shapiro--Wilk à loi nulle\nsimulée, dont » par :
```latex
~; est aussi compatible, dans cette première mesure, la ligne de Shapiro--Wilk à loi nulle
simulée, dont
```

### R4. `mw:m4gr`, l. 20005 : critère du graphique d'influence inexact (#734)

**Gravité** : mineure.

**Défaut** : le texte dit que le graphique « classe les cellules par leur effet sur f̂_j », puis donne (1, 4). Le moteur désigne la cellule de plus grand |DFBETAS|, un effet réduit. Par l'effet lui-même, la première est (0, 3).

**Preuve, mesurée** :

| Cellule | Variation relative de f̂_j | DFBETAS |
|---|---|---|
| (0, 3) | 0,44 % | −1,498 |
| (1, 4) | 0,30 % | +1,527 |

La fiche `mw:influence` dit bien « plus grand |DFBETAS| ».

**Remplacer** « qui classe les cellules par leur effet sur $\hat f_j$ et couvre » par :
```latex
qui désigne la cellule de plus grand $|\mathrm{DFBETAS}|$ et couvre
```

### R5. ADR 0001, annotation du 31/12/2026 : liste incomplète (#705)

**Gravité** : mineure.

**Défaut** : le titre « ne vaut que là où une décision nomme la ligne qui fait foi », suivi de deux cas seulement (autocorrélation, H2). Or le moteur nomme aussi une ligne qui fait foi dans d'autres diagnostics par décision.

**Preuve, lue** dans les commentaires de `tests/reference/premium.rds` :

| Diagnostic | Ligne qui fait foi |
|---|---|
| Spearman ratio contre temps | Mann-Kendall, « **meme alternative** » (c'est le titre même) |
| Cramér-von Mises | Anderson-Darling |
| Kolmogorov-Smirnov N(0,1) | Lilliefors |
| ESD | Grubbs |

**Texte proposé** (à poser par `architect` ou la session) :
```markdown
**Ce qui est corrigé.** L'annotation du 25 décembre 2026 écrit ce titre comme une règle générale. Il ne vaut que là où une décision désigne une seule ligne contre une même alternative :
- **autocorrélation d'ordre 1** : Durbin-Watson ;
- **H2** (dépendance de la variance au volume) : Breusch-Pagan studentisé ;
- **tendance du ratio dans le temps** : Mann-Kendall (Spearman ratio contre temps est un diagnostic).

D'autres lignes sont en diagnostic par décision pour un motif propre à chacune, et leur commentaire nomme aussi la ligne qui fait foi : Cramér-von Mises, Kolmogorov-Smirnov contre N(0,1), Smirnov, ESD.
```

### R6. `CONTEXT.md`, « Volumes prédéterminés » : en retrait sur le document (#705)

**Gravité** : mineure.

**Défaut** : l'entrée parle du *niveau* et dit qu'à δ = 1 les lignes qui ne lisent que les ratios ou les z_t « ne sont pas touchées ». Le bloc 6c posé dit l'inverse pour le niveau. Seule la loi de la statistique est conservée : le niveau dépend aussi du classement par le régime et, pour une p de Monte-Carlo, d'une loi de référence qui lit les volumes.

**Remplacer** « à δ = 1, les lignes qui ne lisent que les ratios ou les z_t ne sont pas touchées (le classement par le régime, lui, lit les volumes) » par :
```markdown
à δ = 1, la statistique des lignes qui ne lisent que les ratios ou les z_t garde sa loi, mais leur niveau, qui dépend aussi du classement par le régime et, pour une p de Monte-Carlo, d'une loi de référence qui lit les volumes, n'est pas mesuré
```

## 2. Facultatif

- **F1.** `sec:trapeze-niveau`, pente relative : les excès du 8 × 6 viennent d'intervalles à 90 % sans correction de multiplicité. On peut ajouter « (sans correction de multiplicité) » après « Sur $8\times6$, l'excès est plus faible ». Le niveau 90 % est déjà dit plus haut.
- **F2.** `sec:controles` : un triangle issu de `ts()` perd aussi les noms de colonnes automatiques « Series 1 »…, qui ne viennent pas de l'appelant. Sans portée.

## 3. Ce qui a été contrôlé

Moteur : `R/engine.R`, md5 `628769146d46e15757a2a46365c1a0d4`.

### #691 : exact

| Point | Résultat |
|---|---|
| Carré n × n contre n × (n−1), tirages alignés, B = 60 | 19 carrés : n = 5, 6, 7, 8 et 10, dont 4 à colonne dégénérée. Observé, réplications, 13 p et toutes les lignes identiques |
| Rapport règle / direct très petit (r de 0,001 à 0,007) | 4 triangles 8 × 8, B = 99 : identité complète. Elle vaut donc bien là où le premier quartile l'avait mise en doute |
| Carré avec triangles retirés | 1 triangle construit : identité conservée. `cumuls_retires = FALSE` est suffisant, non nécessaire, comme écrit |
| Condition sur #612 | `cumuls_retires` = 0 sur les 4 000 carrés, et sur tous les trapèzes |
| Statistiques observées, 8 × 7 contre carré, #612 | les **13** identiques sur 4 000 triangles sur 4 000 (l'avis amont en avait relu 4) |
| K2b | écarts recalculés : 0,0005, 0,0015, 0,005 et 0,002, conformes à l'ADR |
| Premier quartile | à 0,05 : 14 contre 1, p = 0,001 ; à 0,10 : 6 contre 7 |

- **Lecture statistique correcte** : l'identité étant algébrique, ce p = 0,001 ne peut venir que de tirages non alignés.
- **« Égalité en loi si le retrait est impossible »** est juste : `mw_bootstrap()` tire par acceptation-rejet, donc dans la loi conditionnelle aux cumuls positifs.
- Taux et excès du 8 × 7 et du 8 × 6 relus un à un dans le tableau de #612 : exacts.

### #689 et Durbin-Watson : chiffres exacts

- T1 bis : 0,0305, 0,0803, 0,1205, 0,0554, 0,1276 et 0,1095. Les lignes de J2 au bord 1 sont identiques dans les deux fichiers.
- Ordre défavorable : 0,1349 [0,1204 ; 0,1504] ; borne basse au-dessus de 0,10 sous trois plans, pas sous P3.
- Le motif fait l'objet de R1.

### #677 : exact

- 192 colonnes communes, 768 000 cellules, 0 différence ; les colonnes des p de famille y sont.
- Bartels recompté sur les valeurs brutes :

| | p < 0,10 | p < 0,05 |
|---|---|---|
| J1 | 205 sur 2 000 | 91 sur 2 000 |
| J2 | 207 sur 2 000 | 103 sur 2 000 |
| J2 au bord 1 | 86 sur 722 | 45 sur 722 |

- Corrélation J1 / J2 : 0,831 ; 150 rejets communs à 0,10.
- p sur les innovations, plan II : 0,1178 et 0,0617 (T5 de #661).
- « N'est établie […] ni avec le moteur courant » est la bonne formule : seul un rejeu exhaustif permettrait d'écrire plus.

### Autres points

| Bloc | Constat |
|---|---|
| Encadré z_t (3) | Conforme aux références. À π̂ constant, les cinq lignes u_t sont des diagnostics qui renvoient à l'homologue ; aucune p asymptotique retenue. Le cas des suites sur u_t, retiré, reste dit deux alinéas plus haut |
| (G5) de Mack (5e) | **Source relue** (CAS Forum, printemps 1994, p. 157-158, casact.org) : somme de k = 2 à I−2, poids I−k−1. La paire de deux facteurs y est donc, de poids 1. Remesuré : 0,3592 et 0,2686 |
| Profil en γ (5f) | Jusqu'à 0,067 au-dessus du minimum ; 5 jeux sur 60 au-delà de 0,01. Lu ni par les graphiques ni ailleurs |
| #732 (5z) | 16 formes exécutées, dont `xts`, `zoo` et `integer64` : toutes conformes. Tolérance vérifiée : 5·10⁻⁶ admis, 5·10⁻⁵ refusé |
| Options de session (5r à 5u) | `OutDec`, `scipen` et `digits` modifiés : mêmes textes, même empreinte, options rendues à l'appelant |
| Pertes constantes, variance, centrage | 2/8! et `ECHEC` ; −5,146·10⁻⁸ ; 4,04·10⁻¹⁶ et −8,22·10⁻¹⁶ |
| Bord de δ (6n) | 10 jeux au bord sur 96 ont un profil non monotone : « le plus souvent, mais non toujours » est juste |
| Ligne E. (6m) | Absente à T = 5 (α = 0,10 et 0,25), et à T = 6 et 7 pour α = 0,10 et 0,20 ; présente à 0,25 |
| Smirnov (6k) | Bascule à n₁n₂ = 10 000 : 99 × 100 exact, 100 × 100 asymptotique |
| Suites contre Durbin-Watson (6v) | Cinq cellules, de 0,043 à 0,095, recalculées sur T2 de #309 |
| Kruskal-Wallis (6r à 6t), Shapiro-Wilk (6o), D'Agostino (5w) | Seuils lus dans le code et motif de D'Agostino présent ; polynôme en ln σ_W conforme à ma connaissance de l'algorithme de Royston, source non rouverte |
| Interface (5g à 5o) | Conforme à la lecture de `app.R` et `display_helpers.R` ; application non lancée |

- **Fond conservé dans les textes condensés** : 5c, 5E à 5H, 6m, 1d et 1e ne retirent que des redites encore présentes ailleurs dans la même fiche.
- **T = 8 et statuts** : exact, constat de simulation et propriété du calcul sont correctement distingués.

### W1 à W5 et ADR

- **W1** (hors lecture du règlement) : juste. La réserve sur un exercice « mêlé » en réserve n° 1 est exacte et utile. Un carré privé de ses premières années d'accident perd bien autant d'années de développement.
- **W3, W4, W5** : validés.
- **ADR 0005** : validé en entier.
- **ADR 0024** : validé pour ma part. L'invariance d'échelle en réserve n° 2 suit aussi de la formule, √MSEP et R̂ étant tous deux proportionnels à l'échelle du triangle.
- **ADR 0001 et `CONTEXT.md`** : R5 et R6. Les six lignes de normalité et les suites en type test sont vérifiées dans les trois références.

## 4. Retour

- **Statut** : `complet`.
- **Hypothèses** : l'identité carré / trapèze pour tout carré repose sur la lecture du code, constatée sur les triangles ci-dessus.
- **Non vérifié**
  - identité au moteur même de #612 sur les 66 triangles du premier quartile (dite « sans script versionné » dans l'ADR) ;
  - conversion d'`integer64` avec `bit64` chargé ;
  - rendu des pages ;
  - textes réglementaires (`regulatory`).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune pour le mainteneur. R1 ne rouvre pas la règle V3h, elle aligne le texte sur elle.
- **Critères déclenchés** : R1, R5 et R6 sont des désaccords ponctuels avec l'avis amont d'`actuary` et avec `architect`. Tous sont tranchés par le document ou les références, donc sans escalade nécessaire. Aucun changement de résultat.
- **Constats hors périmètre** : l'encadré z_t dit « quasi-doublons » pour les cinq lignes, alors que les suites sont un doublon exact, ce que le corps du texte dit. Antérieur au diff, critère ADR 0018 : aucun.
- **Prochaine action**
  1. reprise unique de `docwriter` : R1 à R4, avec les réserves éventuelles de `regulatory` ;
  2. R5 et R6 par `architect` ou la session ;
  3. relecture de ces textes par une autre consultation, sur le diff seul ;
  4. commit du PDF.

Scripts et sorties dans `/tmp/claude-0/s/234318470667/scratchpad/val/` : `tz.R`, `misc.R`, `f.R`, `forme.R`, `ln.R`, `e.R`, `u.R`, `d.R`, `ref.R`, `bart.py`, `q.py`, `ret.py`, `runs.py`. Les quatre remplacements du `.tex` sont posés par `ap.py`.
