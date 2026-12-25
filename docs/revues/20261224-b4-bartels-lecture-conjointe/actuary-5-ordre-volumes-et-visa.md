*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# B4 : protocole « ordre des volumes » (#661) et visa du `.tex`

**En bref**
- **A.** Le protocole ci-dessous est applicable tel quel, avec environ 5 minutes de calcul.
- **B.** Le diff du `.tex` est **validé avec réserves** : un constat modéré et trois mineurs, tous des retouches de phrase à faire dans le même passage de `docwriter` que A. Les quatre écarts de `docwriter` sont acceptés.
- **`\versiondoc` 5.5** : pas d'objection.

---

# A. Protocole (à la lettre)

**Objet.** Chiffrer, sachant π̂ constant, comment le taux de rejet des p exactes à verdict varie avec l'ordre chronologique des volumes. Mesure descriptive et exploratoire. Elle ne déclenche aucune décision : Q-2 est tranchée par le mainteneur le 25/12/2026 (documenter, moteur inchangé).

**Fichiers**
- Script : `tests/calibration_regime_ordre_volumes_t8.R`, hors CI.
- Sorties : `docs/tableaux/<AAAAMMJJ>-issue661-regime-ordre-volumes.md` et `…-comptes.tsv`. Le TSV donne, par plan, ligne et seuil, le nombre d'ordres pour chaque valeur de k, et non les 40 320 lignes.
- Les définitions pures de `tests/calibration_regime_p_exactes_t8.R` sont chargées par `parse()`, comme dans `tests/unitaires/test_calibration_regime_p_exactes.R`. Ce script n'est pas modifié.

**Entrées**
- Mêmes plans P1 à P4, mêmes innovations : `engine_sous_graine(41000000 + rang, matrix(rnorm(20000 * 8), 20000, 8, byrow = TRUE))`.
- Le régime de chaque jeu est lu dans le fichier `--brut` de l'exécution officielle, option obligatoire. Tout réajuster prendrait environ 11 minutes sur 4 processus.
- Si le fichier manque, le message d'erreur dit comment le régénérer : script officiel avec `--brut`, 16 minutes.

**Lignes couvertes.** Le critère est : ligne à verdict, dont la p dépend de l'ordre des années.

| Ligne | Couverte | Raison |
|---|---|---|
| Mann-Kendall (0,10 et 0,05) | oui, mesure principale | objet de la question |
| Suites (0,10) | oui | verdict ; à 0,05, aucun rejet possible |
| Durbin-Watson (0,10 et 0,05) | oui | verdict ; sa taille étant α, un écart libéral y dépasserait directement le seuil nominal. Il lit les valeurs, pas les rangs : l'égalité « moyenne sur les ordres = taille » n'est **pas** établie pour lui, et sa moyenne est affichée comme constat |
| Spearman / volume, Smirnov | non | (x_t, r_t) sont permutés ensemble : la p ne dépend pas de l'ordre |
| Spearman / temps, Bartels, Cox-Stuart | non | diagnostics, aucun verdict n'en dépend ; la sortie le dit |

**Calcul**
- Les 40 320 ordres viennent d'`engine_permutations(8)`. Sur les jeux à π̂ constant, un produit matriciel sur les 28 paires d'années donne :
  - S pour Mann-Kendall ;
  - le nombre de suites, signes pris autour de la médiane ;
  - DW sur ln r_t centré.
- Les régions de rejet se déduisent des fonctions du moteur, jamais de constantes écrites :
  - loi de `.mk_loi_exacte(8)` et loi des suites ;
  - pour DW, les deux bornes où `dw_p_exacte()` vaut le seuil.
- Rejet : p < seuil, inégalité stricte.

**Ordre défavorable**
- Il est choisi par ligne et par plan. Les jeux à π̂ constant sont pris dans l'ordre de leur numéro : rangs pairs pour le **choix**, rangs impairs pour la **lecture**.
- Ordre retenu : taux maximal à 0,10 sur la moitié de choix. Ex æquo : le premier dans l'ordre d'`engine_permutations(8)`. Un ordre et son inverse donnent le même taux.
- Le taux à 0,10 et à 0,05 est lu sur la seule moitié de lecture, avec un intervalle de Clopper-Pearson à 95 %.

**Quantités rendues, par plan, ligne et seuil**
1. Sur tous les jeux à π̂ constant : quantiles 5, 25, 50, 75 et 95 % des taux mesurés sur les 40 320 ordres, et leur moyenne. Le minimum et le maximum bruts ne sont pas rendus, ou seulement avec la mention « biaisés par la sélection ».
2. Ordre réel du jeu : taux, intervalle, et rang = 1 + nombre d'ordres de taux strictement inférieur.
3. Volumes croissants (même taux que décroissants) : taux et intervalle. Cet ordre est fixé a priori.
4. Ordre défavorable : la suite des volumes par année, n, k, taux, intervalle.
5. Classe D.2 de 3 et 4, à titre indicatif, **sans suite ni code de sortie**.

**Contrôles bloquants** (code 1, aucun fichier écrit)
- **(0)** Le md5 du script officiel et celui du fichier `--brut` sont ceux que cite `docs/tableaux/20261225-issue661-regime-p-exactes.md`.
- **(1)** Ordre réel : n et k égaux, à l'unité, à ceux de `20261225-issue661-regime-p-exactes-comptes.tsv` (ensemble `cst`), pour les 20 cellules.
- **(2)** Mann-Kendall et suites : la somme de k sur les 40 320 ordres vaut **exactement** n × 2460 (MK 0,10), n × 1256 (MK 0,05) et n × 2304 (suites). Égalité d'entiers, sans tolérance. DW est exclu.
- **(3)** 200 premiers jeux de chaque plan, réajustés dans l'ordre réel, dans un ordre tiré au hasard (graine 43000000 + rang) et dans l'ordre défavorable de Mann-Kendall : même classement `pi_constant` qu'au fichier brut, et écart sur δ̂ d'au plus 1e-6.
- **(4)** Sur ceux de ces jeux à π̂ constant, dans les trois ordres : décisions du calcul matriciel identiques à celles de `mk_p_exacte()`, `runs_p_exacte()` et `dw_p_exacte()`, appelées sur les données réajustées.
- **(5)** Aucun contrôle ne porte sur zéro jeu.

**Gardes d'écriture** : celles du script officiel (arbre propre, cible absente, commit et md5 en T0). Un test unitaire court suffit : identité matricielle sur une vingtaine de jeux, et refus d'usage.

**Ce que la sortie doit dire, en tête**

> Mesure exploratoire, sans décision attachée. Un essai non versionné, aux mêmes graines et avec le même partage des jeux, avait été lu avant l'écriture de ce protocole pour Mann-Kendall, plans P2 à P4 : pour ces cellules, la sortie rend les chiffres traçables, elle ne les confirme pas de façon indépendante. Les suites, Durbin-Watson et le plan P1 n'avaient pas été lus. Les quantiles portent sur des taux mesurés, donc élargis par le bruit de simulation. L'intervalle de l'ordre défavorable tient compte du nombre de jeux, non de la multiplicité des cellules. Le critère D.2 est affiché pour situer les écarts ; le mainteneur a décidé le 25/12/2026 de documenter sans changer le moteur.

**Après l'exécution.** La sortie revient à `actuary`, qui remplit le texte. Le mainteneur est **informé** avant la sortie du brouillon dans deux cas :
- Durbin-Watson ou les suites sortent « distorsion matérielle » ou « écart non tranché » du côté libéral ;
- Mann-Kendall s'écarte de l'ampleur qui lui a été annoncée (environ 0,10 pour 0,061).

Sa décision a été prise sur Mann-Kendall seul.

## Texte LaTeX prévu

Les emplacements sont notés `@…@` ; aucun `@` ne doit rester.

**`sec:base-residus`** : remplacer « s'il est conservateur pour un ordre, il est libéral pour d'autres, d'une ampleur non chiffrée ici. » par :

```latex
s'il est conservateur pour un ordre, il est libéral pour d'autres.

\emph{Ampleur, pour les lignes à verdict qui lisent l'ordre des années} (mesure exploratoire~: mêmes
jeux, les $8! = 40\,320$ ordres des volumes~;
\code{tests/}\allowbreak\code{calibration\_regime\_ordre\_volumes\_t8.R}, sortie
\code{docs/tableaux/}\allowbreak\code{@DATE@-}\allowbreak\code{issue661-regime-ordre-volumes.md}). Pour
Mann--Kendall à $0{,}10$ sous III, les taux mesurés vont de $@Q05@$ à $@Q95@$ pour neuf ordres sur dix
(quantiles à 5 et 95~\%)~; des volumes croissants donnent $@CROIS@$ $[@..@~;~@..@]$, et l'ordre de J2
est au rang @RANG@ sur 40\,320, du plus conservateur au plus libéral. Dans l'ordre le plus défavorable,
choisi sur une moitié des jeux et lu sur l'autre (@petits volumes en milieu de période@), le taux est
de $@II@$ $[@..@~;~@..@]$ sous II, $@III@$ $[@..@~;~@..@]$ sous III et $@IV@$ $[@..@~;~@..@]$ sous IV,
pour une taille de $0{,}0610$~: l'écart est libéral, @au voisinage du seuil nominal@~; à $0{,}05$, il
est de $@MIN05@$ à $@MAX05@$ pour $0{,}0312$. Lus de la même façon à $0{,}10$ sous II à IV,
Durbin--Watson donne de $@DWMIN@$ à $@DWMAX@$ (taille $0{,}1000$) et les suites de $@RMIN@$ à
$@RMAX@$ (taille $0{,}0571$). L'égalité en moyenne n'est pas établie pour Durbin--Watson, qui lit les
valeurs et non les rangs. Un essai sur Mann--Kendall, plans II à IV, avait été lu avant l'écriture du
protocole~: pour ces cellules, la mesure n'est pas une confirmation indépendante. Aucune règle du
moteur n'en dépend.
```

**`fiche:mann-kendall`** : remplacer les deux dernières phrases ajoutées (« Le sens de l'écart… » et « Sur des volumes disposés… ») par :

```latex
Le sens de l'écart dépend de l'ordre chronologique des volumes~: dans l'ordre le plus défavorable, de
$@MIN10@$ à $@MAX10@$ au seuil $0{,}10$ (même section). Un \code{OK} n'établit pas l'absence de
tendance~; sur des volumes disposés comme ceux de J2, il en est, dans ce régime, une preuve plus faible
encore.
```

**`tab:tracabilite-puissance`** : ajouter le nouveau script et sa sortie à la rangée Mann-Kendall (voir aussi V-4).

---

# B. Visa du `.tex` : **validé avec réserves**

Le fond est juste, la documentation dit ce que fait le code, et les chiffres sondés concordent.

## Constats

**V-1, modéré, `sec:t8`.** « les écarts libéraux restent mineurs (…, où il est établi que le sens de l'écart dépend de l'ordre…) » pose deux problèmes :
- la phrase n'est vraie que pour l'ordre chronologique de J2 ; l'essai connu donne un écart matériel libéral pour un autre ordre ;
- elle semble étendre la dépendance à l'ordre à Spearman contre volume, qui n'en dépend pas.

La phrase vient de moi. La remplacer, à partir de « Mann--Kendall rejette environ trois fois moins souvent », par ce texte, vrai avant comme après la mesure :

```latex
Mann--Kendall rejette environ trois fois moins souvent à $0{,}10$, et les écarts libéraux y sont
mineurs (constats de simulation, section~\ref{sec:base-residus}). Pour les lignes qui lisent l'ordre
des années, l'écart dépend de l'ordre chronologique des volumes~: ces constats ne se transposent pas à
un autre ordre (même section).
```

**V-2, mineur, `sec:base-residus`, « Conséquence ».** « 3 rejets sur 95 » est cité sans intervalle, contrairement à l'usage du document. Écrire : `3 rejets sur 95 réplications dans ce régime, soit $0{,}032$ $[0{,}007~;~0{,}090]$, contre $0{,}292$ tous régimes réunis`.

**V-3, mineur, `fiche:mann-kendall`.** « un OK dans ce régime n'établit **donc** pas l'absence de tendance » laisse entendre qu'il l'établirait ailleurs. Phrase de moi aussi, corrigée par le texte de A.

**V-4, mineur, `tab:tracabilite-puissance`.** Les rangées Durbin-Watson et suites ne citent pas la mesure de #661, alors que celles de Mann-Kendall et de Spearman la citent. Leur ajouter `niveau de la p-value exacte sachant $\hat\pi_t$ constant~: section~\ref{sec:base-residus}`, le script et la sortie de #661, puis ceux de la mesure d'ordre.

## Les quatre écarts de `docwriter`

| Écart | Décision |
|---|---|
| T-2, « faible, ou non distinguée du niveau, dans la plupart des cellules mesurées » | **Accepté.** Ma phrase était fausse pour M1 (2 cellules faibles sur 5). Le texte du moteur reste valable, car il résume l'ensemble des lignes |
| Retrait de « l'un des motifs de la règle R7 » | **Accepté.** R7 repose sur la non-échangeabilité ; le taux de rejet en est un effet, non le motif |
| Portée d'un `OK` adossée à 3/95 contre 0,292 | **Accepté**, avec l'intervalle (V-2) |
| `fiche:spearman` condensée, cinq redites retirées | **Accepté.** Aucun fond perdu : la valeur de p_min, le cas des ex æquo et les chiffres restent ailleurs dans la fiche ou en `sec:base-residus` |

L'argument ajouté sur la moyenne des ordres est exact et bien écrit : **accepté**. Remplacer « à valider par lui » par « validé par `actuary` le 25/12/2026 » dans `docs/suivi-documentation/II.md`.

## `\versiondoc`

Pas d'objection à 5.5. L'écrire dans le dernier commit du `.tex`, avant le PDF, avec `\datedoc` au jour de ce PDF. `\dateconsultation` ne change que si la veille réglementaire constate un fait nouveau.

---

# Retour

- **Statut** : `partiel`. Le protocole et l'examen du diff sont complets ; il reste à relire le diff de V-1 à V-4 et du texte de A une fois rempli.
- **Résultat** : protocole A fixé ; `.tex` validé avec réserves ; aucune autre reprise de fond.
- **Preuves**
  - *Vérifié pour A* :
    - les deux prototypes ont été réexécutés : 148, 174 et 81 rejets retrouvés sur P2, P3 et P4 ; rangs 17, 13 et 49 ; ordre défavorable à 0,098, 0,101 et 0,103 ;
    - δ̂ et régime identiques après permutation des années sur 1 600 réajustements, écart nul ;
    - formules matricielles de DW et des suites comparées au moteur : 0 désaccord sur 600 et sur 300 décisions. Graine étrangère au protocole, **aucun taux affiché** : ces cellules restent non lues ;
    - durée : 10,6 s par plan et par statistique pour 10 000 jeux.
  - *Vérifié pour B* (sondage motivé par les tableaux remplacés, les chiffres sans contrôle automatique et la preuve ajoutée par `docwriter`) :
    - les 52 cellules du tableau de calibration recalculées depuis le TSV, 0 écart ;
    - taux de Mann-Kendall hors régime ; 3/95 et 0,292 (B1 et B2 de #116) ;
    - mesures de #48 citées en `fiche:bartels` (467 sur 467, tests de McNemar, 4 et 6 cellules sur 6) ;
    - taux de #379 de E., et de B., F. et la ligne globale pour les cellules lues ;
    - quatre puissances du rappel final ;
    - références : 54 lignes et 32 `mc_nom` sur les cinq cas lognormaux, 22 p Monte-Carlo sur `premium_interieur`, 17, 22 et 12 membres, p globales 0,131, 0,650 et 0,024.
  - *Hypothèse* : l'explication par les petits volumes en milieu de période. Le document ne doit la donner que comme description de l'ordre trouvé.
  - *Non vérifié* : compilation des textes proposés ; pagination ; taux Merz-Wüthrich de #379, non modifiés par ce diff ; exécution de `tests/conservatisme_interieur_t8.R`, reprise de `docwriter`.
- **Informations manquantes** : taux de DW, des suites et du plan P1 dans l'ordre défavorable, que la mesure donnera.
- **Décisions non résolues** : aucune maintenant. Information du mainteneur selon les deux cas de A.
- **Critères déclenchés** : validité à T = 8 sachant π̂ constant pour un ordre donné, qu'aucun résultat exact ne tranche ; la mesure A y répond pour quatre plans seulement.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : dans cet ordre,
  1. `coder` écrit le script tant que `/tmp/claude-0/s/504854293778/scratchpad/brut/brut661.tsv` existe ;
  2. `audit` léger, commit `tests:`, exécution officielle, commit de la sortie ;
  3. `actuary` remplit les emplacements ;
  4. un seul passage borné de `docwriter` applique A, V-1 à V-4 et 5.5 ;
  5. relecture de ce seul diff.

