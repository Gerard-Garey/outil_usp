# Audit léger de #667 (agent audit, IA), 25/12/2026

Conclusion : **conforme avec réserves** (0 bloquant, 0 majeur, 2 mineurs). Aucune exécution aux graines officielles, aucune écriture dans le dépôt.

État audité (md5) : `tests/niveau_bandes_regime_t8.R` 742bfff5…, `tests/outils_mesure_enveloppes.R` 6244517a…, `tests/mesure_enveloppe_qq_t8.R` 6d44b793…, `tests/unitaires/test_niveau_bandes_regime.R` baff0b98…, `tests/unitaires/test_garde_ecrasement.R` e6554145… ; `R/engine.R` 4288b3a7…, inchangé. Essais dans `/tmp/claude-0/s/703221029068/scratchpad/audit-667`, bases 555000000 (`--essai`) et 888000000 (G = 5, B indépendant 1 000).

## Constats

**m1, mineur.** `tests/niveau_bandes_regime_t8.R:310`, `gardes_ecrire()` (et l. 324 et 587). `commit_depot(SCRIPT)` ne vérifie le suivi par git que du script. Si `tests/outils_mesure_enveloppes.R` (estimateur, marge de K1) n'est pas suivi, `--ecrire` accepte et T0 cite un commit nu qui ne contient pas ce fichier ; seul son md5 reste.
Mesure : `git rm --cached tests/outils_mesure_enveloppes.R`, commit, puis `--ecrire` : « Commit | d67e648e… » sans mention, deux fichiers écrits, `git status` : `?? tests/outils_mesure_enveloppes.R`.
Correction : contrôler aussi `commit_depot(OUTILS_MESURE_ENVELOPPES)` dans les gardes. Sans effet si les fichiers sont commités ensemble avant la mesure : à vérifier par `git ls-files` à défaut de correction. Décision : session.

**m2, mineur.** `tests/unitaires/test_niveau_bandes_regime.R:111-118`. La marge du critère K1 n'est figée par aucune assertion.
Mesure : `ENV_MARGE_NIVEAU <- c(0.08, 0.13)` dans `tests/outils_mesure_enveloppes.R:72` : 34 assertions sur 34 passent. Un intervalle [0,09 ; 0,125] serait alors classé « au niveau » sans alerte.
Correction : ajouter `identical(ENB$ENV_MARGE_NIVEAU, c(0.08, 0.12))` et un intervalle qui dépasse 0,12 de peu.

## Vérifications exécutées

- Critère K1 à K3 de l'en-tête : identique au § 2.2 par lecture ; marge et règles des classes identiques dans le code ; code de sortie 2 obtenu sur un mutant de marge (six cellules hors niveau, fichiers écrits, message d'arrêt).
- Recalcul indépendant (code propre, base 888000000) : 450 comptes sur 450 du `-brut.tsv` identiques (k*, taux (4.17), Q1 à Q7) ; 306 valeurs imprimées sur 306 de T3 à T7 identiques (taux, erreur composée, intervalle de Student, extrêmes, étiquettes de bande et de graphique).
- Bandes = celles du moteur : `run_engine()` sur J2, graine 888001001 : bornes conditionnelles testées `identical()`, quatre k* égaux.
- Régime aligné sur les courbes indépendantes : `z_boot[intérieur, ]` = premières lignes de `z_boot_regime` pour les trois jeux.
- Contrôles, un mutant de bout en bout chacun, code 1 et 0 fichier : (1) outil modifié pendant le calcul ; (2) borne de la référence décalée de 1e-3 ; (3) lissage f = 0,5 ; (4) minimum de courbes porté à 1 001 pour 1 000 ; (5) graine double, puis, garde des graines neutralisée, 1 998 lignes z* communes ; (6) Q7 calculé sur les seules courbes intérieures.
- Bandes interverties dans `nb_bandes()` (dispersion-niveau) ou graphiques intervertis dans `NB_COURBES` : non vus par le test unitaire (34/34), mais arrêtés à l'exécution par le contrôle (3), code 1. Pas de constat.
- `--ecrire` : refus (code 1) si le fichier existe déjà ou si l'arbre est modifié ; md5 du `-brut.tsv` cité = md5 du fichier écrit. `--essai` : jamais écrit, marqué.
- `--processus` 1 contre 4 (`--essai`, sans cache) : sorties identiques hors commit, durées et nombre de processus.
- `tests/mesure_enveloppe_qq_t8.R`, avant (796e143) et après, exécution complète : seules les lignes commit et durée diffèrent.
- Aléa : tirages par `usp_bootstrap()` ou `engine_sous_graine()` seuls ; graines distinctes, flux compris.
- Textes générés : limites au monde du bootstrap écrites en tête ; rien au-delà de la mesure relevé.
- `test_niveau_bandes_regime.R` 34/34 ; `test_garde_ecrasement.R` 234/234 (20 scripts, 19 gardes, 18 scripts et 21 cas de CAS_A, conformes aux commentaires) ; `test_copies_fk.R` 27/27 ; concordance documentation/moteur : 0 écart.
- Batterie unitaire complète, dans la copie, sans la modification de #665 : 4 897 assertions sur 4 897, code 0.
- Non exécuté : `tests/test_reproductibilite.R` (`R/engine.R` et `tests/reference/` inchangés) ; l'exécution officielle.
- Registre des tests : aucun `detail` ni `reference` touché.

## Question pour actuary (sans reprise)

La spécification ne dit pas quoi faire si le contrôle (4) ou (6) échoue à l'exécution officielle, alors que toute relance à d'autres graines est exclue. Risque visible sur S1, dont le jeu dépend de la graine : part intérieure de 3,1 % à l'essai et 4,0 % à la base 888000000 ; il en faut environ 2 % pour tenir les minimums sous le plafond du moteur (25 (B + 1) tirages). À fixer avant l'exécution.
