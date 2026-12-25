*Rapport de l'agent coder (IA), 25/12/2026, versé tel quel par la session principale.*

## Compte rendu : complément de #661 (ordre des volumes)

Branche `claude/bartels-lecture-conjointe`, tête 924a816. Ni commit ni push. `R/`, `docs/latex/`, `tests/reference/` et le script officiel sont intacts (md5 `1b2a706d…` inchangé).

**Un écart à traiter avant le commit.** La phrase d'en-tête demandée au point 3 contenait une affirmation fausse, que je n'ai pas écrite (détail plus bas).

### Fichiers (tous sous `/home/user/outil_usp/`)
- `tests/calibration_regime_ordre_volumes_t8.R` (nouveau) : le protocole de la partie A.
- `tests/unitaires/test_calibration_regime_ordre_volumes.R` (nouveau) : 31 assertions, environ 8 s.
- `tests/unitaires/test_garde_ecrasement.R` : dix-neuvième script dans les trois listes ; décomptes de l'en-tête recomptés (19 scripts, 18 à garde anticipée, 17 dans `CAS_A`, 20 cas). Le « quinze / dix-huit cas » d'avant était déjà faux.
- `tests/conservatisme_interieur_t8.R` : en-tête seul, commentaire.
- `durees_unitaires.tsv` n'est pas touché (fichier généré ; un fichier absent prend 60 s).
- `docs/revues/…/actuary-5-ordre-volumes-et-visa.md`, non suivi, n'est pas de moi.

### Vérifications
| Commande (`LC_ALL=C.UTF-8`) | Résultat |
| --- | --- |
| `charger_moteur()` | sans erreur |
| `test_calibration_regime_ordre_volumes.R` | 31 / 31 |
| `test_garde_ecrasement.R` | 225 / 225 |
| `test_outillage_mesure.R` | 114 / 114 |
| `test_copies_fk.R` | 27 / 27 |
| `test_calibration_regime_p_exactes.R` | 38 / 38 |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |

- La batterie unitaire complète et `test_reproductibilite.R` n'ont pas été lancés (aucun changement moteur, aucun résultat modifié, pas de tableau avant / après).
- Graines : `controle_graines()` de `calibration_mc_mw_t8.R` rend `ok = TRUE`. 43000000 est au-dessus des plages de `puissance_mw_t8.R` (maximum 34420000).

### Essai et exécution complète sans `--ecrire`
- **Essai** (`--essai`, 2 000 jeux) : code 0, 32 s. Seul le contrôle (1) y est sans objet.
- **Exécution complète** (`--brut …/brut661.tsv`) : code 0, **87 s** (88 s au mur), 4 processus. Sortie : `/tmp/claude-0/s/504854293778/scratchpad/c661o/complet.log`.

| Contrôle | Résultat |
| --- | --- |
| (0) md5 du script officiel et du fichier brut | OK |
| (1) n et k de l'ordre réel, 20 cellules | OK |
| (2) 12 sommes exactes | OK |
| (3) 200 jeux par plan, trois ordres | OK |
| (4) décisions identiques au moteur | OK : 106, 60, 103 et 41 jeux ; 4 650 décisions |
| (5) aucun contrôle sur zéro jeu | OK, plus petit effectif 41 |

**Cas négatifs** (copies dans `…/c661o/neg/`), tous en code 1, aucun fichier écrit :

| Perturbation | Contrôle en échec |
| --- | --- |
| Un octet du fichier brut | (0) `brut` |
| Une ligne ajoutée au script officiel | (0) `script` |
| Un k officiel +1 (exécution complète) | (1) seul, 1 écart |
| Un ordre remplacé par l'identité | (2) seul, 11 écarts |
| Positions et séquence confondues au réajustement | (4) seul, 324 écarts |

### Chiffres pour `actuary` (exécution complète, non écrite)
- **Mann-Kendall, ordre défavorable à 0,10** (taille 0,0610) : I 0,1061 ; II 0,0978 [0,0886 ; 0,1077] ; III 0,1011 [0,0929 ; 0,1098] ; IV 0,1027 [0,0899 ; 0,1167].
  - Classes D.2 : distorsion matérielle libérale (I, III), écart non tranché libéral (II, IV).
  - À 0,05 (taille 0,0312) : 0,0599, 0,0525, 0,0554, 0,0579.
- **Plan III à 0,10** : quantiles 5 et 95 % de 0,0315 et 0,0906 ; volumes croissants 0,0549 [0,0506 ; 0,0596] ; ordre de J2 au rang 13.
- **Plans II à IV, ordre défavorable à 0,10** : Durbin-Watson de 0,1037 à 0,1349 ; suites de 0,0617 à 0,0650.
- **Information du mainteneur** : aucun des deux cas de la partie A ne se présente. Durbin-Watson et les suites sont au plus en « écart mineur » à l'ordre défavorable, et Mann-Kendall est conforme à l'ampleur annoncée (environ 0,10).

### Écarts et interprétations du protocole
- **Ordre au hasard du contrôle (3)** : un par plan, et non un par jeu.
- **`--R`** : réservé à `--essai` (le script officiel l'admet sans).
- **Contrôle (0)** : ne vérifie pas le md5 du TSV des comptes officiels, que le protocole ne demande pas.
- **Sortie** : T1 (régions de rejet) et T2 (effectifs, volumes par année) ajoutés pour la traçabilité.

### Point 3 : la phrase demandée était en partie fausse
La consigne disait : « il se rejoue au commit que cite son tableau, **ou avec des valeurs brutes produites par le moteur courant** ».

| Mesure (`--jeu J1 --R 5`) | Résultat |
| --- | --- |
| Fichiers par défaut, moteur courant | arrêt : « colonnes b, regime ou p_mc:<stat> absentes » (seule `p_mc:Bartels` manque) |
| Commit 139031d (récupéré à part, le clone étant superficiel) | code 0, `INTEGRITE OK` |
| Moteur courant, valeurs brutes régénérées par `calibration_mc_t8.R` | **code 1**, (i1) et (i2) en échec sur la réplication 5, à δ̂ intérieur |

Cause, sur cette réplication : `usp_bootstrap()` rend `p_mc` AD = 0,085567 (B effectif 969, champ `p_mc_regime`), comme le fichier brut. Le rejeu rend 0,083 (B = 999).

L'en-tête dit donc que les valeurs brutes du moteur courant ne suffisent pas, et pourquoi ; c'est une phrase plus longue que prévu. La « Recette » plus haut dans ce même en-tête (« (i1) et (i3) tiennent ») n'est vraie qu'à l'ancien moteur ; je ne l'ai pas modifiée. Aucun test ne contrôle le md5 de ce script.

### Ensuite
L'exécution officielle se fait après le commit, sur arbre propre : `Rscript tests/calibration_regime_ordre_volumes_t8.R --brut /tmp/claude-0/s/504854293778/scratchpad/brut/brut661.tsv --ecrire`.

Constat mineur non traité : l'en-tête de `tests/outils_tests.R` annonce encore « seize scripts » à `--ecrire`.

### Messages de commit proposés

```
tests: effet de l'ordre des volumes sur les p exactes à T = 8, script hors CI (Refs #661)

Sachant π̂ constant : Mann-Kendall, suites et Durbin-Watson sur les 40 320
ordres des volumes, ordre défavorable choisi sur une moitié des jeux et lu
sur l'autre, contrôles bloquants. Test unitaire ; dix-neuvième script de
test_garde_ecrasement.R. Aucun résultat du moteur modifié.

Surface d'impact documentaire : sec:base-residus, fiche:mann-kendall,
tab:tracabilite-puissance (rangées Mann-Kendall, Durbin-Watson et suites),
après l'exécution officielle.

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TA5STQcWr96c775dK2DKTA
```

```
tests: en-tête du script de conservatisme, arrêt sur le moteur courant (Refs #662)

Commentaire seul : valeurs brutes de #221 sans p_mc:Bartels ; rejeu au commit
139031d ; des valeurs brutes du moteur courant ne suffisent pas, (i1) et (i2)
échouant à δ̂ intérieur.

Surface d'impact documentaire : aucune.

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TA5STQcWr96c775dK2DKTA
```

### Pour `actuary`
- Le plan I, non lu avant le protocole, donne aussi 0,106 à l'ordre défavorable, avec les volumes peu dispersés de J1. La formulation du texte prévu (« sous II, III et IV ») ne le cite pas : faut-il l'ajouter ?
- La phrase « l'ordre de J2 est au rang… » : 13 sous III, 17 sous II, 49 sous IV, à 0,10.

