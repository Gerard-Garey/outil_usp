# Avis #754 (« sans script versionné ») et #751 (rubrique 7 de `mw:m3cor`)

Lu sur `f17988ad`. Rien n'est écrit dans le dépôt. J'ai fait des mesures courtes dans un clone (md5 de `R/engine.R` : `cbd59529e7d67799b9bcbafb09c8a317`). Les numéros de ligne sont ceux de `docs/latex/doc_tests_usp.tex`.

## Conclusion

Onze mesures sont en cause : dix portent la mention, une porte une forme voisine (« sans test versionné »).
- **Cinq fondent une règle, un choix ou une lecture, ou portent une affirmation fausse ou non étayée** : l. 14115, 14843, 11824, 14378, 15952.
- **Une est en rubrique 7** : l. 19702 (#751).
- **Une n'étaye pas ce qu'elle accompagne** : l. 13717.
- **Quatre sont annexes et admissibles**, dont trois à compléter : l. 13030, 18312, 19337. La quatrième, l. 20669, est conforme.

**La règle R1 n'est pas en danger.** Son fondement est un argument de structure déjà écrit en `sec:nature`, point (i), et non la grille de 36 modèles.

**Deux affirmations sont à corriger, pas seulement à sourcer** : l. 14843 (suites sur ratios bruts) et l. 11824 (volume aberrant de Pitman).

## 1. Loi bootstrap et règle R1

### L. 14111-14116, `fiche:suites-wald-wolfowitz`, rubrique 6 : non conforme

- **Script** : aucun. L'issue #125 est la seule trace (`III-H.md`, l. 490).
- **Le fondement existe sans simulation** :
  - à π̂_t variable, la p-value retenue est de Monte-Carlo, et la p_min échangeable ne la borne pas ;
  - p_min^MC est le minimum exact de cette p-value sur le support, pour les réplications tirées (l. 8243 et suivantes).
- **Une illustration versionnée existe déjà dans la même rubrique** : 0,022 sur le jeu à δ̂ = 0,683 de `tests/unitaires/test_regimes_p_exactes.R`, contre 0,0571.
  - Remesuré à B = 999 : 0,022 à la graine 20260831 ; 0,012, 0,006 et 0,016 aux graines 1, 2 et 3.
  - Sous la loi échangeable, un plancher d'au plus 0,022 a une probabilité d'environ 1e-4 (calcul binomial). L'écart n'est donc pas du bruit de Monte-Carlo.
  - Le 0,058 de `premium_interieur` ne se distingue pas de 0,0571 : il ne peut pas servir de preuve de non-échangeabilité.

**Ce qui doit être vrai après correction**
- La lecture de R1 est fondée sur l'argument de structure, par renvoi à `sec:nature`, et sur aucune simulation.
- La non-échangeabilité est illustrée par le seul 0,022, présenté comme un constat sur un jeu, avec B et la graine.
- Les chiffres de la grille (0,032 ; 0,016 ; 0,003 ; 36 modèles ; B = 5 000) quittent le guide. Ils vont au suivi, sous le même `\label`, avec la mention « scripts non conservés ».
- Restent en place : les deux causes (erreur de Monte-Carlo, non-échangeabilité) et le remède B = 9 999, qui ne réduit que la première.
- Le renvoi de la l. 8357 (« ordre de grandeur à la fiche…, rubrique 6 ») trouve encore son objet.

### L. 14840-14845, `fiche:suites-ratios-bruts`, rubrique 6 : non conforme et raisonnement faux

- **Script** : aucun ; même origine, #125.
- **Le raisonnement ne tient pas.** Le texte déduit de « P(R* = 2) jusqu'à 0,26 » un plancher au-dessus de 0,0571. Or le plancher bilatéral est 2(1 + min(N_haut, N_bas))/(B_eff + 1) : la queue la **plus rare** le fixe. Une masse élevée en R = 2 seule ne le relève pas.
- **La mesure contredit « l'autre sens que sur z_t »** : sur le jeu à δ̂ = 0,683, le plancher sur u_t vaut 0,026, 0,014, 0,012 et 0,020 (graines 20260831, 1, 2, 3). Il est sous 0,0571, comme sur z_t.

**Ce qui doit être vrai après correction**
- Le plancher sur u_t peut s'écarter de 0,0571 ; aucun sens général n'est affirmé.
- Les valeurs citées viennent de cas versionnés : 0,062 (`premium_interieur`, déjà cité) et, si l'on en veut une seconde, 0,026 (jeu à δ̂ = 0,683, B = 999, graine 20260831).
- Le 0,26, « l'autre sens » et le « soit un plancher… » disparaissent.
- Si la possibilité d'un test inopérant est gardée, elle est dite par la règle (p_min^MC ≥ α, soit les deux extrémités assez probables), sans valeur ni fréquence.

## 2. Autres mentions

| Ligne, fiche, rubrique | Script existant | Verdict | Ce qui doit être vrai après correction |
|---|---|---|---|
| **11823**, `fiche:student-pente`, 2 | aucun (`III-H.md` l. 172) | **Non conforme, faux en général** | Voir ci-dessous |
| **14366-14378**, `fiche:foc`, 6 | aucun pour les taux ; deux cas de la même graine dans `tests/unitaires/test_controles_numeriques.R` (k = 324 et 1051) | **Non conforme** : fonde la règle « au moins un démarrage », sur un prototype antérieur | Voir ci-dessous |
| **15951**, `fiche:multi-demarrages`, 5 | aucun (#22 ; `III-H.md` l. 701) | **Non conforme** : fonde l'absence de repère pour κ̂ | κ̂ n'a pas de repère parce qu'aucune référence n'en fonde un et que la règle ne le lit pas ; le « 0,37 une fois sur 300 » reste au seul suivi |
| **13716**, `fiche:anscombe-glynn-aplatissement`, 3 | aucun | **À retirer** : 67 ajustements, dont la part à T ≥ 20 (seul cas où ces refus existent) n'est pas consignée ; la mesure n'étaye rien | Seuls restent le refus par erreur et l'inatteignabilité non démontrée ; le constat va au suivi avec cette limite |
| **13030**, `fiche:position-delta`, 6 | aucun ; j'en fournis un | **Annexe, admissible, incomplète** | Le texte donne plan, nombre de jeux et statut (chiffres au § 4) ; script versé et cité au suivi |
| **18309-18312**, `mw:m1c`, 6 | aucun (`III-M.md` l. 271) | **Annexe** | Seule la croissance en n_j⁴ est gardée ; les minutes vont au suivi, faute de script. Le choix de ne pas borner I ne s'appuie pas sur elles |
| **19337**, `mw:m3cal`, 4 (« sans test versionné ») | aucun ; j'en fournis un | **Annexe, admissible** | Valeurs inchangées ; script versé et cité au suivi |
| **20669**, `sec:lecture-conjointe` | `ana.R`, `m3b.R`, `scan2.R` et `doc-b.R`, dans `docs/revues/20261228-c2-2-p-values-et-lois/scripts-actuary/` | **Conforme** : hors rubrique 7, conditions et statut dits, lignes sans verdict | Rien à changer dans le guide ; ajouter `doc-b.R` au suivi |

**L. 12691 et 13539** ne sont pas des chiffres sans script : elles disent qu'aucune mesure n'existe. Conformes.

**Pitman, l. 11823.** Le texte dit qu'un volume aberrant construit « donne `ALERTE` et non `ECHEC` ». J'ai multiplié un volume du jeu de contrôle, pertes inchangées :

| Année modifiée | Facteur | p exacte | Verdict |
|---|---|---|---|
| 1 | × 3 | 0,824 | `ECHEC` |
| 6 | × 3 | 0,759 | `ECHEC` |
| 2 | × 10 | 0,644 | `ECHEC` |
| 3 | × 3 | 0,370 | `ECHEC` |
| 5 | × 3 | 0,266 | `ALERTE` |
| 8 | × 3 | 0,046 | `OK` |

Après correction, il doit être vrai que :
- le verdict sous un volume aberrant dépend de l'année touchée, et que les trois verdicts sont possibles ;
- la conclusion « ce n'est pas un détecteur de points aberrants » est conservée ; elle en sort renforcée ;
- aucun verdict unique n'est annoncé.

**Condition du premier ordre, l. 14366-14378.** Après correction, il doit être vrai que :
- le repère 10⁻⁶ est présenté comme une convention (ancrage déjà dit dans la fiche) ;
- la règle « au moins un démarrage » est motivée par le mécanisme : à objectif égal, le démarrage retenu dépend de l'ordre de la grille ;
- elle est appuyée par les tests unitaires : deux jeux simulés dont le démarrage retenu peut dépasser le repère selon la plateforme, sortis `OK`, et des ajustements non convergés, sortis `ECHEC` ;
- le taux de faux `ECHEC` du moteur actuel est dit non mesuré ;
- les taux du prototype (0,5 à 1 %, 0 sur 200, 1,5 %, 46 et 47 sur 60) sont au suivi seul, où la plupart figurent déjà ; `docwriter` complète ceux qui manquent (46 et 47 sur 60).

**Forme voisine non étiquetée, `fiche:multi-demarrages`, l. 15930** : « `ECHEC` à tort environ une fois sur cent » n'a aucune source citée et motive la règle. Même traitement : garder les deux jeux des tests unitaires, retirer la fréquence.

J'ai aussi passé les mentions « hors moteur ». Celles que j'ai ouvertes (l. 10017, 19110, 19245, 20166, 20437, 16573) renvoient à un fichier de `docs/tableaux/`, directement ou par leur fiche ; je n'ai pas contrôlé leurs valeurs.

## 3. #751 : rubrique 7 de `mw:m3cor` (l. 19698-19705)

**Les deux chiffres** sont 0,0005 en moyenne et 0,002 au plus. Je les ai remesurés sur les 24 graines : baisse moyenne de 0,00046, extrême de 0,002 à α = 0,10. Ils sont justes.

**Scripts** : ils sont versés, contrairement à ce que laisse croire la mention. `doc-b.R` couvre les graines 101 à 112, `doc-d.R` les graines 201 à 212 (dossier de C2-2). Ils portent des chemins de session et ne se relancent pas tels quels.

**Ce qui doit être vrai après correction**
- **La rubrique 7 garde l'argument, sans chiffre** :
  - niveaux et puissances mesurés avec un comptage des égalités exact au bit ;
  - la tolérance ne peut qu'augmenter la p-value d'une ligne, donc qu'abaisser ces taux ;
  - taux non remesurés.
- Elle renvoie, pour l'ampleur, à `sec:calib-mc-mw`. Cette section y est déjà citée : pas de second `\ref` dans la fiche.
- **Les deux chiffres vont en `sec:calib-mc-mw`** (l. 22036-22043), où l'effet de la tolérance est déjà décrit, avec :
  - leurs conditions : triangle de contrôle 8 × 8, B = 999, 24 graines, chaque réplication prise à son tour comme observée ;
  - leur statut : constat de simulation, indicatif ;
  - la mention « sans script versionné » ;
  - la comparaison à l'erreur type 0,0067 ;
  - la réserve : effet non mesuré sous N, E et A, ni pour les puissances.
- **Le renvoi de la l. 22042** (« ampleur et conditions : fiche `mw:m3cor`, rubrique 7 ») est supprimé, sinon il pointe dans le vide. La mention couvre aussi « quatre cas sur dix » et « moins d'un cas sur cent », aujourd'hui sans statut. Remesuré : 42,5 % des p-values changées en moyenne, 40,9 à 45,3 % selon la graine.
- **Le suivi** (`III-M.md`, entrées `mw:m3cor` et `sec:calib-mc-mw`) cite `doc-b.R` et `doc-d.R`.
- **`tab:tracabilite-puissance`, l. 10796** : rien à changer.

**Effet sur les affirmations générales** : la l. 19702 est la seule des mentions située en rubrique 7. Après son retrait, l'obstacle relevé par CV-3 est levé pour les l. 10342-10344 et 21034. Je n'ai pas contrôlé une à une les sources de toutes les rubriques 7.

Cette mesure dimensionne une réserve ; elle ne fonde ni verdict, ni règle, ni p-value retenue. Elle est donc admissible en `sec:calib-mc-mw`.

## 4. Scripts à verser par la session

Dossier proposé : `docs/revues/20261231-revue-version-4.0.0-3/mesures/`. Ils se lancent depuis la racine du dépôt.

| Script | Objet | md5 |
|---|---|---|
| `/tmp/claude-0/s/250433500012/scratchpad/m751.R` | tolérance, `CorrDev`, 24 graines | `3a0a5fcbfe05d4acbcf620d710c2b081` |
| `/tmp/claude-0/s/250433500012/scratchpad/m754f.R` | planchers, jeu à δ̂ = 0,683 | `2bc337b56d309224e33410fbfe64bf8b` |
| `/tmp/claude-0/s/250433500012/scratchpad/m754d.R` | Pitman, volume aberrant | `e1a5b803e39a527e0513ea152f8f8e26` |
| `/tmp/claude-0/s/250433500012/scratchpad/m754_annexes.R` | exemple de Mack ; profil en δ | `cb16bf5b311565c7db216632ca0a9df6` |

Sorties de `m754_annexes.R` :
- **Exemple de Mack** : Z = 14, E = 12,875, Var = 3,978516, conformes au guide. J'ai saisi le triangle RAA de mémoire ; l'accord sur ces trois valeurs le conforte, mais il reste à comparer à la source (p. 125-126).
- **Profil en δ** : 150 jeux simulés par modèle ajusté, T = 8, graine 754, pas de 0,02 en δ, tolérance 1e-9. Profil non monotone pour 1 jeu au bord sur 145 (J1) et 8 sur 115 (J2). Même ordre que les 1 sur 140 et 12 sur 122 du suivi.

## Retour

- **Statut** : complet pour les deux questions posées.
- **Résultat** : sept passages à corriger au titre de la règle, dont #751 ; trois annexes à compléter ; un passage conforme. S'y ajoutent deux formes voisines : l. 15930 et 22042.
- **Vérifié** : lecture du `.tex`, du suivi, de #22, #125, #751 et #754 ; mesures ci-dessus.
- **Hypothèse** : aucune sur les résultats du moteur.
- **Non vérifié** : la grille de 36 modèles (non refaite) ; les temps à I = 30 et 40 ; les taux du prototype ; l'alinéa lognormal de `sec:lecture-conjointe` (T = 9 à 15).
- **Informations manquantes** : scripts d'origine introuvables dans le dépôt pour les l. 11824, 13030, 13717, 14115, 14378, 14843, 15952, 18312 et 19337.
- **Décision non résolue** : aucune n'est nécessaire si les chiffres partent au suivi. Garder ceux de la grille dans le guide exigerait un script de `tests/` et un tableau de `docs/tableaux/`, au choix du mainteneur ; je ne le recommande pas.
- **Critères déclenchés** : aucun changement de résultat du moteur. Désaccord avec mes prédécesseurs sur les l. 11824 et 14843, tranché par la mesure.
- **Constats au-delà de la règle** :
  - l. 11823-11824 : affirmation fausse en général sur un verdict rendu, **E5**, preuve au § 2 ;
  - l. 14840-14845 : inférence fausse sur le plancher et sens contredit par la mesure, **E5**, preuve au § 1. Les deux se corrigent dans le passage de #754.
- **Textes dictés** : aucun. Je décris ce qui doit être vrai, sans fournir de phrase.
- **Prochaine action** : verser les quatre scripts, puis transmettre les § 1 à 3 à `docwriter` pour son passage unique. Le diff est ensuite validé par `actuary`.
