# Audit léger, lot B (#764, #771) : **conforme avec réserves**

Le code des deux patchs fait ce qui est demandé, sans régression relevée.
- **#764** : j'approuve le patch tel quel.
- **#771** : deux points à régler **avant le visa**. Le tableau soumis au mainteneur donne une cause fausse (constat 1). `theta_equiv` en `integer64` passe encore sans `bit64` (constat 2).

## Intégrité
- Clone à `588a9a28`. Patchs `356087f6…` et `bb9ab27a…` conformes.
- Après application, avant tout test, les sept md5 sont ceux attendus :
  - `R/engine.R` `dd9f6f07aa416d609ae1f80b63891223`
  - `tests/tableau_lecture_fichiers.R` `4a00395c3196b49c0784788586ef4436`
  - `tests/unitaires/test_controles_entree.R` `507dd273d566f7c5afc0662e138280e0`
  - `tests/unitaires/test_controles_entree_partie_2.R` `be7eaabebf7f29495cb92bb903b08677`
  - `tests/unitaires/test_series_ts.R` `aa29daa943c04cdad096cf4cce2f9c0b`
  - `tests/outils_classes_simulees.R` `10674e44395257b52e6f3988f8951f4a`
  - `tests/tableau_parametres_entier64.R` `afdd10c440de8c372476309033014b81`

## Constats

### 1. MAJEUR (texte seul, aucun résultat faux) : cause fausse pour `delta_equiv` avec `bit64` chargé
**Emplacements**
- `tests/tableau_parametres_entier64.R:278` : « la marge […] était lue comme presque nulle ».
- Même fichier, l. 146, 225 (libellé du bloc de contrôle, imprimé dans le tableau) et 235.
- `R/engine.R:13398-13399` : « lue comme une marge presque nulle, bit64 charge **ou non** (mesures) ».

**Mesure** : ancien moteur, `test_tost_intercept()`, p du TOST (`mes/marge.R`).

| Jeu | marge 9 ordinaire | marge 1e-300 | `i64(9)`, `bit64` non chargé | `i64(9)`, `bit64` chargé |
|---|---|---|---|---|
| `donnees_ln.csv` | 0,46154 | 0,52552 | 0,52552 | **0,45738** |
| `donnees_ln_interieur.csv` | 0,13630 | 0,63954 | 0,63954 | **0,13226** |

- La marge n'est lue presque nulle que **sans** `bit64`.
- Avec `bit64`, la marge 9 est bien lue. C'est la constante estimée `a` qui perd ses décimales dans `a + Delta` et `a - Delta` (l. 4527-4528) : 3,59 devient 3, et (3 − 9)/53,8 redonne p = 0,4574. Même chose pour −2,13, qui devient −2 : p = 0,132.
- Le paragraphe 2 du tableau contredit donc son propre texte d'introduction.

**Pourquoi avant le visa** : un tableau visé entre octet pour octet, il ne se corrige plus ensuite.

**Correction** : « sans `bit64`, la marge était lue comme presque nulle ; avec `bit64`, la constante estimée perdait ses décimales dans le calcul ». Ajuster aussi les libellés et le commentaire du moteur. Le md5 du moteur changera.

### 2. MINEUR, à soumettre au mainteneur (plancher : p-value et verdict ; critère E3) : `theta_equiv` en `integer64` passe encore
**Emplacement** : `R/engine.R:13667` (`engine_valider_donnees()`) et `4505` (`test_tost_intercept()`, argument `theta`).

**Mesure** : `bit64` non chargé, moteur d'après (`mes/theta.R`, `mes/i64.R`).

| Appel | `donnees_ln.csv` | `donnees_ln_interieur.csv` |
|---|---|---|
| `theta_equiv = 1` | refusé (0 < θ < 1) | refusé |
| `theta_equiv = as.integer64(1)` | **calculé, p = 0,5255, INFO** | **calculé, p = 0,6395, INFO** |
| défaut 0,10 | 0,4651, INFO | 0,1313, ALERTE |

- `as.integer64(5)` passe de même. Avec `bit64` chargé, ces valeurs sont refusées.
- σ_USP est inchangé. Le comportement existait avant le patch.

**Portée** : la question posée au mainteneur disait « Les autres paramètres refusent déjà ce format ». Le tableau (l. 278, « comme il le faisait déjà pour les autres ») le répète. C'est faux pour `theta_equiv`.

**Correction suggérée** : même garde `.engine_motif_parametre_entier64()` pour `theta_equiv` (et `theta` en appel direct), avec son test et une ligne au tableau. À défaut, corriger la phrase et écrire la limite. **Le mainteneur tranche** : sa décision ne nommait que `T` et `delta_equiv`.

## Question pour `actuary`
**Formule matricielle dont seule la cellule maîtresse porte `<f>`** : A8, B8 et C8 portent `<f t="array" ref="X8:X9">` avec une valeur, et la ligne 9 est absente ou à cellules vides.
- Lue 7 × 3 sans message, avant comme après (`mes/suite.R`).
- La règle dictée est bien appliquée : la ligne 9 n'a pas de `<f>`. Mais c'est le même effet que celui visé par #764.
- Cas forgé. openpyxl écrit une cellule maîtresse sans valeur, qui est refusée. LibreOffice écrit toutes les valeurs.
- Faut-il l'écrire comme limite, ou ne rien faire ?

Le motif de refus (`TEXTE_REFUS_FORMULES`) porte une affirmation de fond. Sa relecture par une autre consultation reste due, comme le prévoit l'issue.

## Règle d'`actuary-8` § 1 : exactement appliquée
Motif identique mot pour mot, place correcte (après « contenu et type », avant « nombre »). J'ai forgé 31 feuilles XML, plus 8 classeurs écrits par openpyxl ou XlsxWriter et 2 réenregistrés par LibreOffice.

- **Refusés avec les cellules citées** : sans `<v>`, `<v/>`, `<v></v>`, `<v xml:space>` vide, `<f/>`, `<f t="array">`, `<f ca="1">`, `<v/>` placé avant `<f>`, `t="str"` sans `<v>`, `inlineStr` sans `<is>`, ligne de réserve, cellule isolée en ZZ500, table de données openpyxl.
- **Lus comme avant** : `t="str"` avec `<v></v>` ou `<v/>`, chaîne en ligne, `<f>` dans un `<extLst>`, validations et mises en forme conditionnelles, formule non calculée dans une autre feuille que celle qui est lue.
- **Refusés par les règles antérieures, motif inchangé** : `<x:f>`, `<F>`, `<f >`, `mc:AlternateContent`, CDATA, commentaire, deux `<f>`, `t="e"`, `t="d"`, `<v> </v>`.
- **XlsxWriter, résultat par défaut 0** : lu 0, comme le tableau le dit.

Aucun autre passage trouvé pour une formule sans valeur.

## #771 : chemins vérifiés
- `T` et `delta_equiv` sont refusés avec et sans `bit64` simulé : `run_engine()`, `usp_charger()`, les deux validateurs, `usp_tests()` et `test_tost_intercept()`. Une sous-classe d'`integer64` l'est aussi.
- `T` placé dans une liste ou un data.frame est refusé par le motif général.
- `seed`, `alpha` et `sigma_standard` : refus confirmé. `B` et `segment` : non exécutés ici ; pour `B`, lu dans le code (tout attribut refusé).
- `bit64` n'est pas installé : mesures faites avec la simulation du dépôt. Les p 0,1323 et 0,1363 sont celles relevées dans `audit-3-version-calculs.md`.

## Scripts de tableau

| Script | Résultat |
|---|---|
| `tableau_lecture_fichiers.R --issue 764` | `CONTROLES OK` : 5 coûts, 8 lus faux, 3 déjà refusés, 9 sains, 38 du corpus ; 12 cas négatifs détectés, 12 motifs couverts |
| `tableau_parametres_entier64.R` | `CONTROLES OK` ; 16 cas ordinaires identiques au bit |

- **#764** : coût en tête, chiffres conformes à l'avis d'`actuary`. Honnête.
- **#771** : chiffres et coût justes, texte explicatif à corriger (constats 1 et 2).
- Les deux constantes `AVANT` (`588a9a28`) sont à recaler au report. Le script #771 le dit, celui de #764 ne dit que « commit qui précède ».

## Tests
- `test_controles_entree` (577), `test_controles_entree_partie_2` (117), `test_series_ts` (94) : **788 sur 788**. Dix contrôles sautés, faute d'`openxlsx` ou de `zip` installés.
- Quatre mutants, tous détectés : règle #764 désactivée (4 échecs), `t="str"` toujours admis (2), `<f>` cherché par motif de texte (1), garde de `T` retirée (4).
- Les contrôles nouveaux lisent des champs qui existent (`formule`, `v_balise`).
- **`detail` modifié par le diff** : ligne TOST, motif « marge ». Il cite maintenant `integer64` ; aucune affirmation de fond. Il n'apparaît pas à la lettre dans le `.tex`.

## Surface documentaire relevée
- `docs/latex/doc_tests_usp.tex`, l. 865, 5219 (`integer64`), 6114 et 6159 (cellules sans `<v>`, `t="str"`).
- ADR 0020 à annoter (amendement Q5) et `CONTEXT.md`.

## Non fait, et écart
- **Non lancés** : batteries complètes et reproductibilité contre les références, sur consigne. Reste donc à confirmer « références inchangées », ainsi que la concordance documentation ↔ moteur.
- **Écart au plafond de 2 processus** : le script de #764 n'a pas d'option `--coeurs` et a lancé 4 processus pendant environ 3 minutes. Je les avais bornés à deux cœurs.
- Aucune écriture dans `/home/user/outil_usp`. Scripts et sorties : `/tmp/claude-0/s/692414190370/scratchpad/audB/mes/` (`adv.R`, `suite.R`, `py.py`, `lirepy.R`, `i64.R`, `theta.R`, `marge.R`, `t764.md`, `t771.md`, `m1.txt`, `m2.txt`).
