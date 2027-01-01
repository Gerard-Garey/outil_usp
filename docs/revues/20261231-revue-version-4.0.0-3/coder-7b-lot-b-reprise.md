# Lot B, reprise : #771 corrigé, les deux patchs reportés sur le lot A

**Statut** : les trois corrections demandées sont faites et les tests ciblés passent. Je n'ai lancé ni les batteries complètes ni les tableaux définitifs. Je n'ai rien écrit dans `/home/user/outil_usp`, et rien commité.

**Une chose me manque : le SHA du commit du lot A.** `AVANT_764` et `MD5_AVANT_764` valent donc encore `588a9a28…` et `24daec70…`, comme les deux constantes de #771. Le md5 attendu pour #764 sera `7de1b82b34770ee2c8bc5d91e3c87927`, si le lot A ne change pas.

## Patchs et md5

Base : `588a9a28110d73207f02f03a5af9b9c3dd658a0a`, plus `1-770`, `2-769` et `3-772` du lot A (moteur `7de1b82b…` vérifié). La branche de travail est passée à `ee021091`, qui ne touche que `.claude/agents/regulatory.md`. Les anciens patchs sont intacts.

| Fichier, dans `/tmp/claude-0/s/692414190370/scratchpad/lotB/v2/` | md5 |
|---|---|
| `1-764.patch` | `62aab411bc98b3c43b7b89958d6dbde2` |
| `2-771.patch` (contre l'état laissé par le 1) | `c33d07b85fb4120f333a78eb2a1d76cc` |
| `diff-771-ancien-nouveau.diff` (les deux versions sur la même base) | `d8ace0738ebf075381cb4aefa006690a` |

| Fichier | Après #764 | Après #771 |
|---|---|---|
| `R/engine.R` | `cbd59529e7d67799b9bcbafb09c8a317` | `3a07c6041b1b2d42bb4a5df9c7d5c098` |
| `tests/tableau_lecture_fichiers.R` | `4a00395c3196b49c0784788586ef4436` | inchangé |
| `tests/unitaires/test_controles_entree.R` | `a2dbd474617f7589a5bbf3bfe3b101cd` | inchangé |
| `tests/unitaires/test_controles_entree_partie_2.R` | – | `adae41fdf2476244bd3763f5cc1dec39` |
| `tests/unitaires/test_series_ts.R` | – | `05ba41a4e5aa7bfe0ffce01a64f31eb1` |
| `tests/unitaires/test_garde_ecrasement.R` | – | `bd478be85468508f06b0144effac9ebc` |
| `tests/outils_classes_simulees.R` | – | `10674e44395257b52e6f3988f8951f4a` |
| `tests/tableau_parametres_entier64.R` | – | `d731f53b1ab61a1119a1be767eb4dc87` |

**#764 n'a pas changé** : le patch porte les mêmes lignes ajoutées et retirées. Son tableau, rejoué sur le nouvel état, est identique à l'essai précédent hors provenance.

## Ce qui a changé dans #771

**1. R1 : ma phrase était fausse, `actuary` et `audit` ont raison.** Je l'avais tirée de l'affichage brut de la marge, sans vérifier le calcul. Mesure refaite avec le vrai `bit64`, Delta = 9, moteur d'avant (`mes/sonde771_marge.R`) :

| Jeu | a | `bit64` | a + Delta | p d'avant | p recalculée selon la cause | p juste |
|---|---|---|---|---|---|---|
| `donnees_ln.csv` | 3,587 | non chargé | 3,587 | 0,525519 | marge nulle : 0,525519 | 0,461537 |
| `donnees_ln.csv` | 3,587 | chargé | 12 | 0,457383 | a = 3 : 0,457383 | 0,461537 |
| `donnees_ln_interieur.csv` | −2,130 | non chargé | −2,130 | 0,639545 | marge nulle : 0,639545 | 0,136300 |
| `donnees_ln_interieur.csv` | −2,130 | chargé | 7 | 0,132261 | a = −2 : 0,132261 | 0,136300 |

- Les passages cités de `R/engine.R` et du script de tableau sont corrigés.
- Le script contrôle maintenant cette cause sur ses six cas, à 1e-12 près, avec un cas négatif.

**2. R2 : le motif dit de charger `bit64` avant de convertir.** `as.double()` sans `bit64` rend bien 4,446591e-323. Nouveau texte :
> … ce format n'est pas admis pour ce parametre. Charger d'abord bit64 (loadNamespace("bit64")), puis fournir un nombre ordinaire, as.double(T) ; sans bit64, cette conversion rend une valeur fausse.

**3. `theta_equiv` est refusée aussi.**
- **Moteur** : même garde dans `engine_valider_donnees()`, motif du domaine gardé, et dans `test_tost_intercept()`. Le commentaire de la ligne TOST devient : « marge Delta invalide (sans delta_equiv : theta_equiv non fini, <= 0 ou de classe integer64 ; ou delta_equiv non fini, <= 0 ou de classe integer64) : test non applicable ». `run_engine()` n'atteint pas cette branche.
- **Tests** : une assertion nouvelle (valeurs 1, 0 et 5, `bit64` chargé ou non), et celle de l'appel direct étendue à theta.
- **Tableau** : un paragraphe 3, une ligne par jeu.

| Jeu, `theta_equiv = as.integer64(1)`, `bit64` non chargé | σ_USP avant | TOST avant | TOST par défaut (theta = 0,10) | Après |
|---|---|---|---|---|
| `donnees_ln.csv` | 0,1114524114 | 0,5255, INFO | 0,4651, INFO | refusé |
| `donnees_ln_interieur.csv` | 0,08713086786 | 0,6395, INFO | 0,1313, ALERTE | refusé |

**Autres corrections**
- La phrase « comme il le faisait déjà pour les autres » est remplacée par la liste exacte : B, graine, seuil, écart-type standard et segment.
- Le script est inscrit dans `SCRIPTS_SORTIE`.

## Vérifications (deux processus au plus)
- **Clone neuf** : les cinq patchs s'enchaînent, fichiers identiques aux miens.
- **Tests ciblés** :
  - `test_controles_entree` 584/584, `partie_2` 117/117
  - `test_series_ts` 95/95, `test_garde_ecrasement` 341/341
  - `test_application` 199/199, `test_application_partie_2` 272/272
  - `test_rapport_html` 408/408, `test_outdec` 116/116
  - `test_defauts_connus` 130/131, plus un échec attendu
- **Mutants** : chaque garde de theta retirée seule est détectée (2 sur 2).
- **Essai du tableau #771** (`v2/essai-771.md`) : `CONTROLES OK`, avec 14 cas négatifs détectés. Les 16 cas en nombres ordinaires sont identiques au bit.
- **Concordance `--strict`** : 0 écart.
- **Vrai `bit64`** : T, `delta_equiv` et `theta_equiv` sont refusés. Je l'ai ensuite retiré de mon dossier.

## À relire par `actuary`
- Le motif de R2, le motif TOST étendu à theta, et l'introduction du tableau (« Ce qui change »).
- Le motif gardé pour `theta_equiv` cite la valeur brute, `structure(4.94065645841247e-324, class = "integer64")`. C'est exact mais peu lisible. Je l'ai laissé, comme demandé.

## Commit #771 (remplace ma proposition précédente)

```
moteur: T, delta_equiv et theta_equiv en integer64 refusés en appel direct (Refs #771)

T, bit64 chargé, était ignoré sans message (8 années lues, σ_USP 0,1114524114 au lieu de 0,1178034897). delta_equiv donnait une p du TOST fausse : lue presque nulle sans bit64 ; avec lui, la constante estimée perdait ses décimales. theta_equiv = 1, hors domaine, était acceptée sans bit64 et lue presque nulle. Refus motivé, usp_charger() compris. Nombres ordinaires : objets identiques.
Tableau : docs/tableaux/<date>-issue771-parametres-entier64.md

Surface d'impact documentaire : sec:controles (ligne « Profondeur minimale » ; paragraphe sur la forme des séries, integer64 ; marges du TOST) ; fiche TOST (cas « marge invalide », delta et theta) ; index (engine_valider_profondeur(), engine_valider_donnees(), usp_charger()) ; README s'il y a lieu. Tableaux 1 et 2, décomptes : aucun.

[pied de commit]
```

Le message proposé pour #764 reste valable.

## À la reprise
1. Recevoir le SHA du commit du lot A, et recaler `AVANT_764` et `MD5_AVANT_764`.
2. Lancer les deux batteries complètes.
3. Produire le tableau de #764, puis celui de #771 avec `--avant <commit éphémère de #764> --md5-avant <md5 de son moteur>`.

Si le lot A change, `/tmp/claude-0/s/692414190370/scratchpad/lotB/monter.sh <dossier> 2` remonte l'ensemble et s'arrête au premier patch qui ne s'applique pas.
