# Lot B (#764 puis #771) : code, tests et scripts prêts, essais concluants

**Statut** : les deux patchs s'appliquent l'un après l'autre sur un clone neuf de la tête de départ. Les essais des deux tableaux donnent `CONTROLES OK`. Comme demandé, je n'ai lancé ni les batteries complètes ni les tableaux définitifs. Je n'ai rien écrit dans `/home/user/outil_usp`, rien commité, poussé ni régénéré.

- **Tête de départ** : `588a9a28110d73207f02f03a5af9b9c3dd658a0a`
- **Dossier** : `/tmp/claude-0/s/692414190370/scratchpad/lotB/` (`depot/` porte l'état final, non commité)

## Patchs et md5

| Patch | md5 |
|---|---|
| `/tmp/claude-0/s/692414190370/scratchpad/lotB/1-764.patch` | `356087f6b352e19a0e2ea52babed8a1d` |
| `/tmp/claude-0/s/692414190370/scratchpad/lotB/2-771.patch` (contre l'état laissé par le 1) | `bb9ab27ada7afffec776fd29c53c5e1a` |

| Fichier | Après le patch 1 | Après le patch 2 |
|---|---|---|
| `R/engine.R` (départ `24daec70…`) | `c7ca0fb16bbbb58f39a1edbf938a860b` | `dd9f6f07aa416d609ae1f80b63891223` |
| `tests/tableau_lecture_fichiers.R` | `4a00395c3196b49c0784788586ef4436` | inchangé |
| `tests/unitaires/test_controles_entree.R` | `507dd273d566f7c5afc0662e138280e0` | inchangé |
| `tests/unitaires/test_controles_entree_partie_2.R` | – | `be7eaabebf7f29495cb92bb903b08677` |
| `tests/unitaires/test_series_ts.R` | – | `aa29daa943c04cdad096cf4cce2f9c0b` |
| `tests/outils_classes_simulees.R` (en-tête seul) | – | `10674e44395257b52e6f3988f8951f4a` |
| `tests/tableau_parametres_entier64.R` (nouveau) | – | `afdd10c440de8c372476309033014b81` |

## Ce qui change

**#764**
- **Moteur** :
  - `.xlsx_controler_contenus()` applique la règle d'`actuary-8` § 1, entre les refus « contenu et type » et « nombre ». Le motif dicté est repris mot pour mot (`TEXTE_REFUS_FORMULES`).
  - `.xlsx_cellules()` rend deux champs de plus, `formule` et `v_balise`. Le `<f>` est cherché comme enfant direct, donc pas dans un `<extLst>`.
- **Tests** : cinq assertions nouvelles couvrent tous les cas de l'avis. Les deux assertions à revoir (#749 et #574) sont corrigées.
- **Tableau** : section `764` de `tests/tableau_lecture_fichiers.R`.

**#771**
- **Moteur** : le refus est placé à trois endroits.
  - `engine_valider_profondeur()` couvre `run_engine()`, `engine_valider_serie_retenue()` et `usp_charger()`.
  - `engine_valider_donnees()` couvre `delta_equiv`.
  - `test_tost_intercept()`, donc `usp_tests()` en appel direct, rend la ligne « non applicable ». Le texte de ce motif nomme maintenant `integer64` ; `run_engine()` n'atteint pas cette branche.
- **Tests** : sept assertions, dont un cas négatif.
- **Tableau** : nouveau script `tests/tableau_parametres_entier64.R`.

## Essais des tableaux (moteur d'avant `24daec70…`)

**#764** (`mes/essai-764.md`)

| Groupe | Cas | σ_USP avant → après |
|---|---|---|
| **Coût : lus justement avant** | 5 : notes en formules (primes et réserve n° 1), ligne de réserve, formule à l'écart, projections sous la diagonale | 0,1114524114 ; 0,1073524114 ; 0,04977646129 → refusé |
| Lus faux avant | 8 | primes 0,1018180583 (juste : 0,1114524114) ; réserve n° 1 0,09691805829 (0,1073524114) ; deux années perdues 0,1002862956 ; trapèze 0,05614234521 (0,04757970671) ; triangle 8 × 7 0,04670611595 (0,04977646129) → refusé |
| Déjà refusés | 3 | seul le motif change |
| Exports et formules à résultat, même vide | 9 | identiques au bit |
| Corpus | 38, dont 36 avec σ_USP | identiques au bit (aucun `<f` dans les classeurs lisibles) |

**#771** (`mes/essai-771.md`)

| Groupe | Cas | Avant → après |
|---|---|---|
| T ignoré, `bit64` chargé | 5 | 8 années lues ; primes 0,1114524114 au lieu de 0,1178034897 → refusé |
| T = 8, égal à n | 1 | résultat juste → refusé (coût) |
| `delta_equiv` | 6 | σ_USP juste, p du TOST fausse → refusé |
| Déjà refusés | 3 | seul le motif change |
| Nombres ordinaires | 16 | objets identiques au bit |

## Vérifications
- **Tests ciblés, état final** : `test_controles_entree` 577/577, `partie_2` 117/117, `test_series_ts` 94/94, `test_application` 199/199, `test_rapport_html` 406/406, `test_outdec` 116/116, `test_garde_ecrasement` 321/321. `test_defauts_connus` : 130/131, plus un échec attendu.
- **Mutants** : 8 sur 8 détectés pour #764, 3 sur 3 pour #771.
- **Concordance `--strict`** : 0 écart.
- **Garde d'écrasement** : les deux scripts refusent d'écrire sur un tableau suivi par git. Un fichier non suivi est remplacé sans message ; ce comportement existait déjà.
- **Vrai `bit64` 4.8.6**, installé dans mon dossier puis retiré : mêmes valeurs qu'avec la classe simulée, avant comme après, sur `donnees_ln.csv`.
- **Classeurs réels** (`forge764.py`, `sonde764.R`) :
  - Série écrite par openpyxl sans `lxml`, dernière année en formules : avant `7 sigma=0.1018180583`, après refus « A9, B9, C9 ».
  - Réenregistrée par LibreOffice 24.2 : `8 sigma=0.1114524114` avec les deux moteurs.

## Trois faits nouveaux
1. **Sans `bit64` chargé, `delta_equiv` en `integer64` était aussi calculée**, avec une marge presque nulle. Un verdict change : `donnees_ln_interieur.csv`, Delta = 9, p 0,6395 INFO au lieu de 0,1363 ALERTE. L'audit n'avait relevé aucun verdict changé.
2. **Le remède ne marche pas pour XlsxWriter.** Ce paquet enregistre 0 pour une formule non calculée, et LibreOffice garde ce 0 au réenregistrement. Un montant à 0 reste refusé par un autre motif ; des notes à 0 sont lues sans effet.
3. **`theta_equiv` a le même défaut, sans `bit64` chargé** : `as.integer64(1)` est acceptée et donne une marge presque nulle (p 0,5255). C'est hors de #771, je n'y ai pas touché.

## Questions pour `actuary`
1. `theta_equiv` en `integer64` : étendre le refus, ou écarter ? La correction tient en une ligne.
2. Motif de `test_tost_intercept()` et `usp_tests()` en appel direct : « … ou delta_equiv non fini, <= 0 ou de classe integer64 » convient-il ?
3. Formule dont le `<v>` ne contient que des blancs, sans type : j'ai pris « non vide » à la lettre, elle garde donc le motif « valeur vide ». D'accord ?
4. Les deux motifs de #771 sont de ma rédaction, à relire : « Profondeur T de classe integer64 (entiers du paquet bit64) : ce format n'est pas admis pour ce parametre. Fournir un nombre ordinaire : as.double(T), bit64 charge. La serie n'est pas tronquee. », et l'équivalent pour la marge.

Le motif de #764, dicté par `actuary`, reste à relire par une autre consultation.

## Recaler après le lot A
- **#764** : `AVANT_764` et `MD5_AVANT_764`, en tête de la section 764. Mettre la tête de la branche de travail après le lot A.
- **#771** : `AVANT` et `MD5_AVANT`, en tête du script.
  - Visas groupés : le moteur d'avant est celui du commit éphémère de #764. Le donner par `--avant SHA --md5-avant MD5`.
  - Recaler les constantes sur le commit d'entrée de #764 une fois celui-ci sur la branche de travail.
- **Processus** : le script de #771 a l'option `--coeurs 2`. Celui de #764 prend jusqu'à 4 processus ; je l'ai limité à 2 par `R_PROFILE_USER=…/lotB/prof2.R`, sans toucher au script.
- **Conflits possibles avec le lot A** : `R/engine.R`, `test_controles_entree.R`, et le nouveau contrôle de complétude de `test_garde_ecrasement.R`. Mon script appelle bien la garde.

## Commits proposés

```
moteur: classeur à formules sans résultat enregistré refusé (Refs #764)

Toute cellule à formule sans résultat enregistré fait refuser le classeur, colonnes non lues comprises ; le motif cite les cellules. Avant, elle était lue vide : série de 8 années lue 7, σ_USP 0,1018180583 au lieu de 0,1114524114. Coût : classeurs jamais calculés, lus justement, refusés aussi. Formule de résultat vide (t="str") lue comme avant. Revient, pour les seules formules, sur l'amendement Q5 du 15/11/2026.
Tableau : docs/tableaux/<date>-issue764-formules-sans-resultat.md

Surface d'impact documentaire : sec:controles (« Contenu conforme au type » ; limites : XlsxWriter écrit 0, valeur enregistrée périmée non vue) ; index, entrées du lecteur de classeur ; README, lecture xlsx ; CONTEXT.md, « Lecteur interne de classeur » ; ADR 0020 à annoter ; docs/suivi-documentation/I.md. Tableaux 1 et 2, décomptes et fiches de tests : aucun.

[pied de commit]
```

```
moteur: T et delta_equiv en integer64 refusés en appel direct (Refs #771)

T était ignoré sans message, bit64 chargé (8 années lues, σ_USP 0,1114524114 au lieu de 0,1178034897) ; delta_equiv était lue comme une marge presque nulle, bit64 chargé ou non. Refus motivé, usp_charger() compris. Nombres ordinaires : objets identiques.
Tableau : docs/tableaux/<date>-issue771-parametres-entier64.md

Surface d'impact documentaire : sec:controles (ligne « Profondeur minimale » ; paragraphe sur la forme des séries, integer64 ; marge du TOST) ; fiche TOST (cas « marge invalide ») ; index (engine_valider_profondeur(), engine_valider_donnees(), usp_charger()) ; README s'il y a lieu. Tableaux 1 et 2, décomptes : aucun.

[pied de commit]
```

## Reste à faire à la reprise
- Reporter les deux patchs sur la nouvelle tête et recaler les constantes.
- Lancer les deux batteries complètes, puis les tableaux définitifs.
- Le relevé de #702 reste à verser par la session.

**Scripts de mesure à verser avec le rapport**, dans `/tmp/claude-0/s/692414190370/scratchpad/lotB/mes/` : `forge764.py`, `sonde764.R`, `sonde771.R`, `sonde771_vrai.R`. Leurs chemins relatifs supposent un lancement depuis `depot/`. `sonde771_vrai.R` demande de réinstaller `bit64` dans `lotB/lib`.
