# Audit de version 4.0.0 (seconde revue), étape 7, consultation 7

Relecteur : `audit`. Lot : scripts de mesure de `tests/`, `tests/outillage/` et tests nommés (brief, § 3, ligne 7). Branche `claude/revue-version-4.0.0-2`, tête auditée `bc2c0a61`. `HEAD` est passé de `822d92d8` à `31e3f10a` pendant l'audit, par des commits `docs:` de la session ; `git diff --name-only bc2c0a61 HEAD -- tests R` est vide. Lecture seule du dépôt ; essais dans une copie (`git archive`) sous `/tmp/claude-0/s/343136038069/scratchpad/etape7/7/`.

**Conclusion : conforme avec réserves.** Aucune erreur de calcul, de formule, d'indice, de sens de p-value, ni de graine trouvée dans le code du lot. Un constat de version (N7-1, outillage de test), aucun bloquant, sept défauts mineurs, aucune question pour `actuary`.

## 1. Couverture

### 1.1 Ce qui a été lu

45 fichiers : 35 scripts et outils de `tests/` (42 581 lignes), 3 scripts de `tests/outillage/` (386 lignes), 7 tests unitaires (3 691 lignes).

**Lus en entier, commentaires compris** : `outils_mesure_regime.R` (1-37), `outils_mesure_enveloppes.R` (1-82), `outils_mesure_dw.R` (1-86), `niveau_bandes_regime_t8.R` (1-669), `mesure_enveloppe_qq_t8.R` (1-225), `calibration_regime_p_exactes_t8.R` (1-702), `calibration_regime_ordre_volumes_t8.R` (1-586), `calibration_mc_t8.R` (1-2428), `puissance_t8.R` (1-2563), `mesure_independance_tj_t8.R` (1-520), `mesure_m2var_exposants_mw.R` (1-547), `msep_trapeze_mw.R` (1-404), `balayage_echelles.R` (1-143), `mesure_precision_residus_mw.R` (1-558), `mesure_courbure_delta_158.R` (1-623) ; `tests/outillage/controler_md5.sh` (1-59), `lancer_tranches.sh` (1-174), `synchroniser_sauvegarde.sh` (1-153) ; `tests/unitaires/` : `test_niveau_bandes_regime.R` (1-302), `test_copies_fk.R` (1-232), `test_calibration_regime_p_exactes.R` (1-212), `test_calibration_regime_ordre_volumes.R` (1-178), `test_garde_ecrasement.R` (1-784).

**Tout le code lu, commentaires non lus en entier** (vue sans commentaires, chaînes de texte longues tronquées, blocs identiques à un fichier déjà lu non relus) :

| Fichier | Lignes de code lues | Commentaires non lus |
|---|---|---|
| `calibration_mc_mw_t8.R` | 274-3775 | en-tête à partir de la l. 91 environ, 647 lignes dans le corps |
| `puissance_mw_t8.R` | 312-3668 | en-tête 1-311, 497 lignes |
| `p_conditionnelle_regime_t8.R` | 476-3564 | en-tête sauf 1-60 et 128-200, 593 lignes |
| `constats_puissance_t8.R` | 583-2576 | en-tête 1-582, 314 lignes |
| `conservatisme_interieur_t8.R` | 270-1423 | en-tête après la l. 165, 131 lignes |
| `grille_regime_t8.R` | 293-1726 | en-tête après la l. 115, 156 lignes |
| `taux_franchissement_reperes.R` | 239-1159 | en-tête 1-238, 188 lignes |
| `simulation_jm1_trapeze_t8.R` | 151-2443 | en-tête 1-150, 271 lignes |
| `niveau_mw_trapeze_t8.R` | 160-1804 | en-tête 1-159, 185 lignes |
| `couverture_ic_sigma_mw_t8.R` | 123-1791 | en-tête 1-122, 177 lignes |
| `couverture_ic_sigma_mw_imbrique_t8.R` | 138-1637 | en-tête 1-137, 159 lignes |
| `couverture_ic_sigma_t8.R` | 129-1010 | en-tête 1-128, 89 lignes |
| `mesure_calendaire_t8.R` | 117-1039 | en-tête 1-116, 121 lignes |
| `mesure_b_dossier_t8.R` | 216-1004 | en-tête 1-215, 99 lignes |
| `double_bootstrap_mw.R` | 125-920 | en-tête 1-124, 104 lignes |
| `mesure_dw_rho_negatif_t8.R` | 245-885 | en-tête après la l. 190, 93 lignes |
| `comparer_ajusteurs_bootstrap.R` | 63-598 | en-tête 1-62, 72 lignes |
| `mesure_correlation_cvm_ad_t8.R` | 156-568 | en-tête après la l. 125, 43 lignes |
| `mesure_lb1_dw_t8.R` | 152-542 | en-tête 1-151, 57 lignes |
| `enumeration_spearman_ex_aequo.R` | 82-276 | en-tête, 24 lignes |
| `tests/unitaires/test_calibration.R` | 37-1137 | en-tête et 201 lignes de commentaire au total |
| `tests/unitaires/test_outillage_mesure.R` | 67-846 | en-tête et 182 lignes de commentaire au total |

**Couverture manquante, à relancer si la session le juge utile** : la concordance des commentaires et des en-têtes ci-dessus avec le code. Un commentaire périmé dans ces 22 fichiers n'aurait pas été vu. Le code, lui, est couvert. Le texte des chaînes longues (phrases imprimées dans les relevés) n'a été lu que par son début dans ces 22 fichiers et dans `mesure_independance_tj`, `mesure_m2var`, `mesure_precision_residus`, `mesure_courbure`, `msep_trapeze`.

### 1.2 Vérifications exécutées (`LC_ALL=C.UTF-8`, un processus R à la fois)

| Vérification | Résultat |
|---|---|
| `test_copies_fk.R` | 27 / 27 ok |
| `test_niveau_bandes_regime.R` | 41 / 41 ok |
| `test_calibration_regime_p_exactes.R` | 38 / 38 ok |
| `test_calibration_regime_ordre_volumes.R` | 31 / 31 ok |
| `test_garde_ecrasement.R` | 234 / 234 ok |
| `test_calibration.R` | 120 / 120 ok |
| `test_outillage_mesure.R` | 114 / 114 ok (section `bash` exécutée, non sautée) |
| Mutation : garde neutralisée dans sept scripts, puis `test_garde_ecrasement.R` | **234 / 234 ok** : la mutation n'est pas vue (N7-1) |
| `enumeration_spearman_ex_aequo.R`, rejeu complet au moteur courant | toutes les lignes de tableau identiques à `docs/tableaux/20261013-issue259-spearman-ex-aequo.md` ; seules diffèrent les lignes de provenance (commit, date, durée, md5) |
| Empreintes md5 citées par `docs/tableaux/*.md` contre 846 versions historiques de `tests/*.R` et `R/engine.R` | toutes les empreintes de scripts et de moteur retrouvées dans l'historique |
| Douze blocs de critère ou de statut recopiés dans neuf scripts, contre leur spécification ou protocole actuel | douze identiques |
| Empreintes figées de `simulation_jm1_trapeze_t8.R` (l. 325, 333) | protocole, brut et tableau de #567 : identiques aux fichiers actuels |
| Comptes en dur de `p_conditionnelle_regime_t8.R` (49 lignes, 5 lectures conjointes, 31 statistiques après retrait de Bartels sur 32) contre le moteur courant | conformes |
| `PUBLIE_K0X` de `puissance_mw_t8.R` (401 et 319 sur 1 000) contre `20261016-issue276-calendaire.md`, l. 66 et 70 | conformes (0,40100 et 0,31900) |
| `double_bootstrap_mw.R --essai --R 2` | `INTEGRITE OK` ; p* identiques au brut de #297 pour 13 clés sur 13, et à celui de #206 pour 9 sur 9 |
| `couverture_ic_sigma_t8.R --essai --R 1` ; `calibration_mc_t8.R --essai --R 2 --jeu J2` ; `puissance_t8.R --familles --essai` (n = 1, B = 99) et `--volet A` (R = 60) ; `taux_franchissement_reperes.R --essai --jeu J1` | code 0, bilan ou intégrité OK |
| `mesure_calendaire_t8.R --essai` (R = 2, N0 = 60, B = 99) | code 0 ; contrôle (a) contre la référence `reserve2` et (i2) passés |
| `mesure_correlation_cvm_ad_t8.R`, `mesure_dw_rho_negatif_t8.R`, `mesure_enveloppe_qq_t8.R` en `--essai` ; `mesure_independance_tj_t8.R --pilote` ; `mesure_m2var_exposants_mw.R --n 120` ; `constats_puissance_t8.R` (R = 20) ; `puissance_mw_t8.R --lister` | code 0 |
| `mesure_courbure_delta_158.R --essai --budget 100` | sortie partielle attendue (budget) ; 0 incohérence de la copie de la boucle avec `usp_ajuster()` |
| `calibration_regime_p_exactes_t8.R --essai --R 120` ; `niveau_bandes_regime_t8.R --essai` | arrêtés à ma limite de 300 s sur machine chargée : **non concluants**, pas un constat ; leurs fonctions sont couvertes par les tests nommés |

**Non exécutés** : `calibration_regime_ordre_volumes_t8.R` (demande un brut hors dépôt), `conservatisme_interieur_t8.R` (D-35, connu), `grille_regime_t8.R`, `p_conditionnelle_regime_t8.R`, `calibration_mc_mw_t8.R` hors de ce qu'en exécute `test_outillage_mesure.R`, `couverture_ic_sigma_mw_t8.R`, `couverture_ic_sigma_mw_imbrique_t8.R`, `niveau_mw_trapeze_t8.R` et `msep_trapeze_mw.R` (demandent l'archive ChainLadder), `simulation_jm1_trapeze_t8.R`, `comparer_ajusteurs_bootstrap.R`, `balayage_echelles.R`, `mesure_precision_residus_mw.R`, `mesure_lb1_dw_t8.R`, `mesure_b_dossier_t8.R` ; `puissance_mw_t8.R --essai` interrompu. Aucun script long n'a été rejoué au plan complet. Les batteries générales (`test_unitaires.R`, `test_reproductibilite.R`, `concordance_doc_moteur.R`) n'ont pas été lancées par cette consultation.

### 1.3 Verdicts des décisions attribuées

| Décision | Verdict | Justification |
|---|---|---|
| D-7 | confirmée | `git diff 89177c7^ HEAD -- tests/puissance_t8.R` : trois lignes de commentaire (l. 370-372), qui renvoient à la mesure et à son commit ; aucun code. Le relevé `20261128-issue48-familles-ln.md`, l. 16, cite bien `89177c7` |
| D-18 | confirmée | `rp_classer()` code les quatre classes telles qu'écrites, contre la taille exacte ; testé des deux côtés de chaque borne |
| D-19 | confirmée | `rp_suites()` : arrêt en code 2 sur écart libéral d'une ligne à verdict seulement ; cas positifs et négatifs testés |
| D-20 | confirmée | `NIVEAU_CONTROLE` à 0,999 ; la confirmation à 80 000 jeux est une procédure manuelle décrite en en-tête (mineur m5) |
| D-21 | confirmée | déclaration présente en en-tête de `calibration_regime_p_exactes_t8.R`, l. 108-111 ; graines inchangées dans le code |
| D-33 | confirmée | `outils_mesure_regime.R:20` ; `controler_liste_fermee()` arrête dans les deux sens et sur comparaison vide ; six cas négatifs exécutés (`test_outillage_mesure.R`, section (v)) |
| D-34 | confirmée | contrôle avant tout calcul dans les deux scripts : `grille_regime_t8.R` à la lecture du brut (l. 650), `p_conditionnelle_regime_t8.R` dans un `local()` placé avant tous les modes de calcul (tranche, `--debit`, `--prevol`), puis de nouveau à chaque lecture d'un brut |
| D-57 | confirmée | `ENV_MARGE_NIVEAU`, trois classes, testées aux bornes |
| D-59 | confirmée | 120 sur 4 000 et 1 000 essais dans le code, testés |
| D-62 | confirmée | les deux scripts chargent `outils_mesure_enveloppes.R` ; plus aucune copie dans l'ancien ; md5 du fichier partagé cité au relevé |
| D-134 | confirmée | 18 comparaisons de code et 3 de texte ; refus d'une cinquième copie par les quatre voies déclarées ; 27 / 27 à l'exécution |
| D-190 | confirmée | `calibration_mc_t8.R:104-109` : la p Monte-Carlo de Bartels est mesurée, sa ligne est « sans objet » dans la mesure sur p retenue |
| D-191 | confirmée | `ov_charger_officiel()` et `ov_md5_releve()` : arrêt si le md5 du script ou du fichier par jeu diffère du relevé. Le script courant porte encore le md5 du relevé, donc le contrôle passe |
| D-192 | confirmée | option `--remplacer` refusée par les trois scripts ; code 2 pour `calibration_regime_p_exactes_t8.R` et `niveau_bandes_regime_t8.R` |
| D-193 | confirmée | `env_estimer()` : racine(s_g² / G + s_c² / N), Student à G − 1 degrés ; testé contre un calcul indépendant |

## 2. Constats de version

### N7-1 — Le test des gardes d'écriture ne couvre que 20 des 27 scripts de mesure, et ne le voit pas

- **Nature** : défaut, gravité **majeur** (classement repris de l'audit de #420 pour la même absence : `docs/revues/20261127-s9-mesures/synthese.md`, l. 76). **Importance** : normale. ADR 0018 : critère « aucun » au sens strict, sans effet sur σ_USP, un verdict ou une p-value.
- **Emplacement** : `tests/unitaires/test_garde_ecrasement.R:276-284` (`SCRIPTS_ECRIRE`), `GARDES_ANTICIPEES` (l. 606-626), `CAS_A` (l. 716-739) ; en-tête l. 8, 14 et 18.
- **Constat** : le test dit contrôler « les vingt scripts de mesure hors CI qui ont `--ecrire` ». Il y en a 27. Manquent `couverture_ic_sigma_mw_t8.R`, `couverture_ic_sigma_mw_imbrique_t8.R`, `double_bootstrap_mw.R`, `mesure_independance_tj_t8.R`, `msep_trapeze_mw.R`, `niveau_mw_trapeze_t8.R`, `simulation_jm1_trapeze_t8.R`, tous ajoutés entre le 6 et le 23 novembre 2026. La liste est écrite à la main et aucune assertion ne signale un script oublié. C'est la troisième occurrence, après `mesure_calendaire_t8.R` (#355) et `mesure_correlation_cvm_ad_t8.R` (#420), corrigées une à une.
- **Preuve exécutée** : (a) recherche de `"--ecrire"` dans le code de `tests/*.R`, hors commentaires : 29 fichiers, soit les 20 de la liste, les 7 ci-dessus et deux outils qui ne sont pas des scripts de mesure (`patcher_reference.R`, `regenerer_et_rendre_compte.R`). (b) Dans une copie, `garde_ecrasement()` remplacée par une fonction vide dans les sept scripts : `test_garde_ecrasement.R` rend « 234 assertions, 234 ok, 0 echec(s) », code 0.
- **Effet** : aucun sur les résultats actuels. Les sept scripts appellent bien `garde_ecrasement()` et `motifs_non_versionnable()` avant d'écrire (lu dans chacun). Mais leur retrait accidentel passerait la CI, et un relevé versé du dossier pourrait alors être écrasé sans mention. Chacun de ces sept scripts a au moins un relevé versé dans `docs/tableaux/` (#246, #387, #448 et #470, #567 deux fois, #610, #612).
- **Solutions** : (1) inscrire les sept scripts et ajouter une assertion de complétude, qui balaie `tests/*.R` et compare à la liste, avec deux exemptions nommées ; (2) déduire la liste du balayage, `GARDES_ANTICIPEES` et `CAS_A` restant écrits à la main ; (3) corriger seulement le texte (« vingt des 27 »), sans étendre le contrôle.
- **Avis** : solution 1. Elle traite la cause, l'oubli silencieux, et non seulement les sept cas. Coût en CI à mesurer : la partie statique est rapide, chaque cas de `CAS_A` lance un `Rscript` d'environ une seconde.

## 3. Défauts mineurs

- **m1** — `tests/outillage/controler_md5.sh` et `lancer_tranches.sh` : bilan favorable et code 0 sur zéro sortie (dossier et JOURNAL vides) ou plan vide. Exécuté : « 0 sortie(s) terminee(s) conforme(s) au JOURNAL ; aucun ecart », puis « toutes les sorties du plan sont terminees, INTEGRITE OK ». `--combiner` refait le contrôle et exige le plan complet, d'où le classement en mineur.
- **m2** — `tests/puissance_t8.R:1726-1730` (et l'équivalent dans `puissance_mw_t8.R`, l. 3183-3188) : `controle(all(... == "OK"))` rend « OK » si aucune réplication n'est retenue, alors que l'en-tête de `puissance_t8.R`, l. 442, annonce « Un controle qui porte sur 0 replication est en ECHEC ». Le cas est rattrapé par le contrôle de la chaîne, qui exige au moins une réplication.
- **m3** — `tests/constats_puissance_t8.R:687, 2548-2549` : `motifs_non_versionnable()` reçoit des empreintes vides ; un code exécuté hors du dépôt ne serait donc pas refusé, et les tableaux écrits citent le commit sans md5 du script ni du moteur (`20260927-issue114-constats-puissance.md`, l. 9).
- **m4** — `tests/constats_puissance_t8.R:2071` : le tableau imprimé renvoie à « .tex (l. 6177-6178, CV(x) ≈ 10 % / 64 %) » ; ces lignes du `.tex` parlent aujourd'hui des espaces insécables. Renvoi à remplacer par un `\label`.
- **m5** — `tests/calibration_regime_p_exactes_t8.R:144-150` : la confirmation à 80 000 jeux (D-20) n'est codée par aucune option ; elle demanderait une exécution manuelle non rejouable telle quelle.
- **m6** — `tests/mesure_courbure_delta_158.R:125-127` : sortie par défaut dans `docs/tableaux/`, y compris sous `--essai`, sans contrôle de l'arbre git. Seul un fichier existant est refusé.
- **m7** — `tests/mesure_dw_rho_negatif_t8.R:333, 379, 380` : listes de T et de ρ « citées au .tex » recopiées à la main, sans contrôle de péremption.

## 4. Questions pour `actuary`

Aucune. Aucune affirmation de fond nouvelle n'a été relevée au-delà de ce que les revues ont déjà tranché (D-35, `derniere()`, renvois à Dwass et Hope : connus, non repris).

## 5. Retour

Le rapport est complet pour le code. Reste non couverte la relecture des commentaires listée au § 1.1.
