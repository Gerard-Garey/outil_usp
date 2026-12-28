# Tableau avant / après — refus en XIV-1 pour une activité soumise à un système de péréquation (issue #669, décision CV-12 ; #634, ADR 0022)

**Le mainteneur a accordé le 25/12/2026, sur le tableau du commit `e6381bc`, son visa au passage, en XIV-1, d'un σ_USP rendu à un refus (sans déclaration, ou déclaration TRUE), qui est un changement de résultat.** **Le refus est en service sur `main` depuis la fusion de la PR #638 (30/11/2026) ; le visa régularise ce changement (CV-12).**

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-27 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_refus_xiv1.R --sortie docs/tableaux/20261225-issue669-refus-xiv1.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `46d49723c5aa8d53945d0f08c54fa2a871593236` (`git show`), md5 `16432601f4a6fb292e46e77f1de9e691` (cité par l'ADR 0022) |
| Moteur après | `R/engine.R` de `53207887fdae26a6e7fd73b79dd2d37bfad33096` (`git show`), md5 `393cfe9d2ff8b4c1f355baf681a83740` ; commit de fusion d'A5 sur `main` (« Merge pull request #638 from Gerard-Garey/claude/creneau-a5 »), dont le premier parent est le moteur d'avant |
| Moteur de `main` (XIV-1 seulement) | `R/engine.R` de `1740d01ae9701c87c02a7f170f3899e76fad483c` (`git show`), md5 `4288b3a7f715fc987db962dce2af1cdb` ; tête de `main` avant les changements de moteur suivants |
| Chargeur et outils (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `cd6f78dd811f125f1755acc55e1fd228` ; `tests/tableau_refus_xiv1.R` md5 `b3dea697ff540d6646ee174bbe862dfc` |
| HEAD à l'exécution | `e475ac488552de687a6aea035f7ba8fd8bdd7600 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | B = 99 (réduit : 999 par défaut ; σ_USP ne dépend pas de B, les sorties du bootstrap en dépendent) ; graine 20260831 ; alpha = 0,10 ; jeux `tests/donnees/donnees_ln.csv` et `triangle_mw.csv` |
| Processus | 4 |
| Durée | 179 s |

## 1. Synthèse

| Contrôle | Résultat |
| --- | --- |
| XIV-1 : σ_USP rendu avant ; refus sans déclaration et avec TRUE ; résultat `identical()` avec FALSE | 16 / 16 cas |
| Hors XIV-1 : résultat `identical()` sans déclaration, avec FALSE et avec TRUE | 40 / 40 cas |
| XIV-1, moteur de `main` (md5 `4288b3a7f715fc987db962dce2af1cdb`) : refus sans déclaration et avec TRUE ; σ_USP `identical()` à l'avant avec FALSE | 16 / 16 cas |
| XIV-1, primes brutes et nettes : facteur NP = 1 aux deux dates et σ_USP d'avant `identical()` | oui |
| Feuilles par résultat comparé (aucun vide) | de 4344 à 13055 |
| Ancrage : σ_USP d'avant (II-1, 2026-12-31) égal à `tests/reference/` à 1e-06 près en relatif | 4 / 4 variantes |
| Valeurs visées : les 16 passages au refus du tableau de `e6381bc`, retrouvés par leur clé (méthode, σ standard, date), σ_USP d'avant à 1e-06 près ; écart relatif maximal 2,17505e-10 | oui |
| Témoin des cas négatifs (II-1 non altéré jugé identique) | oui |
| Cas négatifs détectés | 18 / 18 |

Champs écartés de la comparaison (liste fermée) : `metadata$horodatage`, `metadata$duree_sec`, `metadata$version_R` (exécution) et `metadata$activite_perequation` (ajouté par A5 ; son absence avant, sa présence et sa valeur après sont contrôlées).

À la date du texte 2026/269, les deux moteurs reçoivent `reassurance_np = TRUE` (primes nettes) et `cdd_qualifiante = FALSE` (réserve).

## 2. Annexe XIV, segment 1

Le σ standard saisi est celui du règlement d'exécution (UE) 2015/2013 (2,7 % pour les primes, 5 % pour la réserve).

| Méthode | Lieu | σ standard | Date (texte) | σ_USP avant | Après, sans déclaration | Après, FALSE | Après, TRUE | Motif du refus |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Primes, brutes | XIV-1 | annexe | 2026-12-31 (2019/981) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, brutes | XIV-1 | annexe | 2027-12-31 (2026/269) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, brutes | XIV-1 | saisi 0,027 | 2026-12-31 (2019/981) | 0,1018528021 | refus | 0,1018528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, brutes | XIV-1 | saisi 0,027 | 2027-12-31 (2026/269) | 0,1018528021 | refus | 0,1018528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, nettes | XIV-1 | annexe | 2026-12-31 (2019/981) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, nettes | XIV-1 | annexe | 2027-12-31 (2026/269) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, nettes | XIV-1 | saisi 0,027 | 2026-12-31 (2019/981) | 0,1018528021 | refus | 0,1018528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Primes, nettes | XIV-1 | saisi 0,027 | 2027-12-31 (2026/269) | 0,1018528021 | refus | 0,1018528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 1 | XIV-1 | annexe | 2026-12-31 (2019/981) | 0,1075528021 | refus | 0,1075528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 1 | XIV-1 | annexe | 2027-12-31 (2026/269) | 0,1075528021 | refus | 0,1075528021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 1 | XIV-1 | saisi 0,05 | 2026-12-31 (2019/981) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 1 | XIV-1 | saisi 0,05 | 2027-12-31 (2026/269) | 0,1062228021 | refus | 0,1062228021 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 2 | XIV-1 | annexe | 2026-12-31 (2019/981) | 0,02850785363 | refus | 0,02850785363 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 2 | XIV-1 | annexe | 2027-12-31 (2026/269) | 0,02850785363 | refus | 0,02850785363 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 2 | XIV-1 | saisi 0,05 | 2026-12-31 (2019/981) | 0,02717785363 | refus | 0,02717785363 | refus | sans déclaration : M1 ; TRUE : M2 |
| Réserve 2 | XIV-1 | saisi 0,05 | 2027-12-31 (2026/269) | 0,02717785363 | refus | 0,02717785363 | refus | sans déclaration : M1 ; TRUE : M2 |

Primes brutes et nettes donnent les mêmes valeurs parce que les mêmes séries de test servent aux deux et que le facteur NP vaut 1 en XIV-1 sous les deux textes ; ce sont des jeux de test (T = 8), non des données d'entreprise.

## 3. Motifs de refus (texte du moteur, identique sur tous les cas XIV-1)

- **M1** : Declaration d'activite soumise a un systeme de perequation exigee (activite_perequation absente) : pour le segment 1 de l'annexe XIV, une activite soumise, en tout ou en partie, au systeme de perequation des risques en matiere de sante designe par le reglement d'execution (UE) 2015/2013 (Pays-Bas, Zorgverzekeringswet (basisverzekering)) a pour parametre standard un ecart type determine selon l'art. 149, paragraphes 3 et 4, du reglement delegue (UE) 2015/35 (celui de cet acte, ou, pour une activite soumise en partie seulement, une moyenne ponderee par les volumes des activites soumises et non soumises), non la seule valeur de l'annexe XIV ; declarer TRUE ou FALSE (activite du segment 1 de l'annexe XIV (frais medicaux) soumise, en tout ou en partie, a un systeme de perequation des risques en matiere de sante designe par le reglement d'execution (UE) 2015/2013 (a ce jour, le seul systeme designe est celui des Pays-Bas, Zorgverzekeringswet)), sigma standard saisi ou non, sans valeur par defaut.
- **M2** : Activite soumise a un systeme de perequation declaree (activite_perequation = TRUE) : calcul hors du domaine de l'outil pour le segment 1 de l'annexe XIV. Pour ces activites, l'ecart type de l'annexe XIV est remplace par celui de l'acte d'execution (art. 149, paragraphes 3 et 4, du reglement delegue (UE) 2015/35 ; reglement d'execution (UE) 2015/2013 : 2,7 % pour le risque de primes, 5 % pour le risque de reserve, systeme des Pays-Bas), et ses parametres propres relevent de l'art. 149, paragraphe 5, auquel ni l'art. 220 ni l'annexe XVII n'attribuent de methode ; la methode n'est pas calculee, sigma standard saisi compris.

## 4. Hors XIV-1

La grille de 40 cas de la revue finale d'A5 (4 variantes × 5 lieux × 2 dates) n'a pas de script versionné et ses lieux ne sont pas nommés : ceux-ci sont choisis par le script.

| Méthode | Lieu | σ standard | Date (texte) | σ_USP avant | Après, sans déclaration | Après, FALSE | Après, TRUE | Motif du refus |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Primes, brutes | II-1 | annexe | 2026-12-31 (2019/981) | 0,1114524114 | 0,1114524114 | 0,1114524114 | 0,1114524114 | — |
| Primes, brutes | II-1 | annexe | 2027-12-31 (2026/269) | 0,1114524114 | 0,1114524114 | 0,1114524114 | 0,1114524114 | — |
| Primes, brutes | II-4 | annexe | 2026-12-31 (2019/981) | 0,1119228021 | 0,1119228021 | 0,1119228021 | 0,1119228021 | — |
| Primes, brutes | II-4 | annexe | 2027-12-31 (2026/269) | 0,1119228021 | 0,1119228021 | 0,1119228021 | 0,1119228021 | — |
| Primes, brutes | XIV-2 | annexe | 2026-12-31 (2019/981) | 0,1128728021 | 0,1128728021 | 0,1128728021 | 0,1128728021 | — |
| Primes, brutes | XIV-2 | annexe | 2027-12-31 (2026/269) | 0,1128728021 | 0,1128728021 | 0,1128728021 | 0,1128728021 | — |
| Primes, brutes | XIV-4 | annexe | 2026-12-31 (2019/981) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Primes, brutes | XIV-4 | annexe | 2027-12-31 (2026/269) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Primes, brutes | aucun segment (annexe XIV) | saisi 0,07 | 2026-12-31 (2019/981) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Primes, brutes | aucun segment (annexe XIV) | saisi 0,07 | 2027-12-31 (2026/269) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Primes, nettes | II-1 | annexe | 2026-12-31 (2019/981) | 0,1032524114 | 0,1032524114 | 0,1032524114 | 0,1032524114 | — |
| Primes, nettes | II-1 | annexe | 2027-12-31 (2026/269) | 0,1032524114 | 0,1032524114 | 0,1032524114 | 0,1032524114 | — |
| Primes, nettes | II-4 | annexe | 2026-12-31 (2019/981) | 0,1088828021 | 0,1088828021 | 0,1088828021 | 0,1088828021 | — |
| Primes, nettes | II-4 | annexe | 2027-12-31 (2026/269) | 0,1088828021 | 0,1088828021 | 0,1088828021 | 0,1088828021 | — |
| Primes, nettes | XIV-2 | annexe | 2026-12-31 (2019/981) | 0,1128728021 | 0,1128728021 | 0,1128728021 | 0,1128728021 | — |
| Primes, nettes | XIV-2 | annexe | 2027-12-31 (2026/269) | 0,1128728021 | 0,1128728021 | 0,1128728021 | 0,1128728021 | — |
| Primes, nettes | XIV-4 | annexe | 2026-12-31 (2019/981) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Primes, nettes | XIV-4 | annexe | 2027-12-31 (2026/269) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Primes, nettes | aucun segment (annexe XIV) | saisi 0,07 | 2026-12-31 (2019/981) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Primes, nettes | aucun segment (annexe XIV) | saisi 0,07 | 2027-12-31 (2026/269) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Réserve 1 | II-1 | annexe | 2026-12-31 (2019/981) | 0,1073524114 | 0,1073524114 | 0,1073524114 | 0,1073524114 | — |
| Réserve 1 | II-1 | annexe | 2027-12-31 (2026/269) | 0,1073524114 | 0,1073524114 | 0,1073524114 | 0,1073524114 | — |
| Réserve 1 | II-4 | annexe | 2026-12-31 (2019/981) | 0,1157228021 | 0,1157228021 | 0,1157228021 | 0,1157228021 | — |
| Réserve 1 | II-4 | annexe | 2027-12-31 (2026/269) | 0,1157228021 | 0,1157228021 | 0,1157228021 | 0,1157228021 | — |
| Réserve 1 | XIV-2 | annexe | 2026-12-31 (2019/981) | 0,1233228021 | 0,1233228021 | 0,1233228021 | 0,1233228021 | — |
| Réserve 1 | XIV-2 | annexe | 2027-12-31 (2026/269) | 0,1233228021 | 0,1233228021 | 0,1233228021 | 0,1233228021 | — |
| Réserve 1 | XIV-4 | annexe | 2026-12-31 (2019/981) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Réserve 1 | XIV-4 | annexe | 2027-12-31 (2026/269) | 0,1290228021 | 0,1290228021 | 0,1290228021 | 0,1290228021 | — |
| Réserve 1 | aucun segment (annexe XIV) | saisi 0,07 | 2026-12-31 (2019/981) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Réserve 1 | aucun segment (annexe XIV) | saisi 0,07 | 2027-12-31 (2026/269) | 0,1100228021 | 0,1100228021 | 0,1100228021 | 0,1100228021 | — |
| Réserve 2 | II-1 | annexe | 2026-12-31 (2019/981) | 0,04977646129 | 0,04977646129 | 0,04977646129 | 0,04977646129 | — |
| Réserve 2 | II-1 | annexe | 2027-12-31 (2026/269) | 0,04977646129 | 0,04977646129 | 0,04977646129 | 0,04977646129 | — |
| Réserve 2 | II-4 | annexe | 2026-12-31 (2019/981) | 0,03667785363 | 0,03667785363 | 0,03667785363 | 0,03667785363 | — |
| Réserve 2 | II-4 | annexe | 2027-12-31 (2026/269) | 0,03667785363 | 0,03667785363 | 0,03667785363 | 0,03667785363 | — |
| Réserve 2 | XIV-2 | annexe | 2026-12-31 (2019/981) | 0,04427785363 | 0,04427785363 | 0,04427785363 | 0,04427785363 | — |
| Réserve 2 | XIV-2 | annexe | 2027-12-31 (2026/269) | 0,04427785363 | 0,04427785363 | 0,04427785363 | 0,04427785363 | — |
| Réserve 2 | XIV-4 | annexe | 2026-12-31 (2019/981) | 0,04997785363 | 0,04997785363 | 0,04997785363 | 0,04997785363 | — |
| Réserve 2 | XIV-4 | annexe | 2027-12-31 (2026/269) | 0,04997785363 | 0,04997785363 | 0,04997785363 | 0,04997785363 | — |
| Réserve 2 | aucun segment (annexe XIV) | saisi 0,07 | 2026-12-31 (2019/981) | 0,03097785363 | 0,03097785363 | 0,03097785363 | 0,03097785363 | — |
| Réserve 2 | aucun segment (annexe XIV) | saisi 0,07 | 2027-12-31 (2026/269) | 0,03097785363 | 0,03097785363 | 0,03097785363 | 0,03097785363 | — |

## 5. Cas négatifs exécutés

| Altération | Détectée |
| --- | --- |
| σ_USP du résultat d'après décalé de deux écarts machine | oui |
| Une réplication `bootstrap$sigma_boot[1]` décalée de deux écarts machine | oui |
| Moteur d'après altéré : `usp_parametre()` décale σ_USP de 1e-12 en relatif (II-1) | oui |
| Moteur d'après altéré : `SYSTEMES_PEREQUATION` vidée, XIV-1 sans déclaration | oui |
| Moteur d'après altéré : `SYSTEMES_PEREQUATION` vidée, XIV-1 avec TRUE | oui |
| Comparaison vide : deux résultats NULL, puis deux listes vides, puis un refus NULL | oui |
| Moteur de `main` : σ_USP avec FALSE décalé de deux écarts machine | oui |
| Moteur de `main` : champ `activite_perequation` retiré du résultat avec FALSE | oui |
| Moteur de `main` : texte applicable du résultat avec FALSE changé | oui |
| Primes brutes et nettes : facteur NP à 0,9 à la première date | oui |
| Primes brutes et nettes : facteur NP absent à la première date | oui |
| Primes brutes et nettes : un σ_USP des primes nettes décalé de deux écarts machine | oui |
| Ancrage : σ_USP d'avant décalé de 2e-6 en relatif | oui |
| Valeurs visées : table vide, puis table amputée d'une ligne | oui |
| Valeurs visées : date d'un cas calculé changée, puis cas calculé répété | oui |
| Valeurs visées : une valeur visée décalée de 2e-6 en relatif | oui |
| Valeurs visées : un σ_USP d'avant décalé de 2e-6 en relatif | oui |
| Valeurs visées : un σ_USP rendu à la place d'un refus, sans déclaration puis avec TRUE | oui |

CONTROLES OK
