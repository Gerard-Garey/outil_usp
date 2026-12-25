## Niveau des p exactes par régime de δ estimé, T = 8 (issue #661)

Constat de simulation sous quatre plans conformes au modèle réglementaire, non une borne. Protocole et critère de lecture : en-tête de tests/calibration_regime_p_exactes_t8.R (spécification d'actuary, parties D.1 et D.2). Rejet : p < seuil (repère de Cox-Stuart : p ≤ 0,125). L'incertitude affichée vient du nombre de jeux seul.

### T0 -- contexte

| Grandeur | Valeur |
| --- | --- |
| Commit | bc0e4dd6d6f8fb228da98921c6e6d19e18dee7c3 |
| md5 de R/engine.R | 4288b3a7f715fc987db962dce2af1cdb |
| Empreintes md5 du code exécuté | tests/calibration_regime_p_exactes_t8.R 1b2a706de88efd7a8179f90cfc079f6d ; tests/outils_tests.R cd6f78dd811f125f1755acc55e1fd228 ; tests/outils_mesure_dw.R 4fa914fada80f129daee0e7fe753d068 |
| Plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; Linux, x86_64 ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 ; LAPACK : /usr/lib/x86_64-linux-gnu/lapack/liblapack.so.3.12.0 (version 3.12.0) |
| Générateur et graines | Mersenne-Twister / Inversion / Rejection ; engine_sous_graine(41000000 + rang du plan), rangs 1 à 4 ; matrix(rnorm(R * 8), R, 8, byrow = TRUE) |
| Jeux par plan (R) | 20000 |
| Essai | non |
| Durée | 987 s au total : tailles 26 s, simulation 942 s (4 processus, 0.0471 s par jeu et par processus), contrôle (4) 17 s |
| Valeurs par jeu (--brut, hors dépôt) | brut661.tsv, md5 6422de173277d5f43aff7f45419da47d |
| Comptes (-comptes.tsv) | 20261225-issue661-regime-p-exactes-comptes.tsv, md5 5e8b15f8e65f7f3e1745de73bd926bff |

### T1 -- tailles exactes de référence

Énumération des 40 320 ordres par les fonctions des lignes ; Durbin-Watson : le seuil (loi continue), non énumérée.

| Ligne | Type (moteur) | Seuil | Taille énumérée | Tableau de D.1 |
| --- | --- | --- | --- | --- |
| Durbin-Watson | test | p < 0,10 | — | 0,10000 |
| Durbin-Watson | test | p < 0,05 | — | 0,05000 |
| Suites | test | p < 0,10 | 0,05714 | 0,05714 |
| Suites | test | p < 0,05 | 0,00000 | 0,00000 |
| Bartels | diagnostic | p < 0,10 | 0,09613 | 0,09613 |
| Bartels | diagnostic | p < 0,05 | 0,04702 | 0,04702 |
| Smirnov | diagnostic | p < 0,10 | 0,02857 | 0,02857 |
| Smirnov | diagnostic | p < 0,05 | 0,02857 | 0,02857 |
| Spearman / volume | test | p < 0,10 | 0,09618 | 0,09618 |
| Spearman / volume | test | p < 0,05 | 0,04583 | 0,04583 |
| Spearman / temps | diagnostic | p < 0,10 | 0,09618 | 0,09618 |
| Spearman / temps | diagnostic | p < 0,05 | 0,04583 | 0,04583 |
| Mann-Kendall | test | p < 0,10 | 0,06101 | 0,06101 |
| Mann-Kendall | test | p < 0,05 | 0,03115 | 0,03115 |
| Cox-Stuart | diagnostic | p < 0,10 | 0,00000 | 0,00000 |
| Cox-Stuart | diagnostic | p < 0,05 | 0,00000 | 0,00000 |
| Cox-Stuart | diagnostic | p ≤ 0,125 | 0,12500 | 0,12500 |

### T2 -- plans et effectifs par régime

| Plan | Volumes | β | γ | δ vrai | Jeux | π estimé constant | Hors régime | dont δ estimé au bord 0 | Réajustements en échec | p non finies |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | J1 | 0,7287 | -1,9343 | 1,000 | 20000 | 10011 | 9989 | 9219 | 0 | 0 |
| P2 | J2 | 0,7017 | -2,3200 | 0,664 | 20000 | 7583 | 12417 | 7945 | 0 | 0 |
| P3 | J2 | 0,7017 | -2,3200 | 1,000 | 20000 | 10031 | 9969 | 5934 | 0 | 0 |
| P4 | J2 | 0,7017 | -2,3200 | 0,000 | 20000 | 4108 | 15892 | 12216 | 0 | 0 |

### T3 -- mesure principale : sachant π estimé constant

| Plan | Ligne | Type | Seuil | n | k | Taux | IC 95 % | Taille exacte | Classe (D.2) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Durbin-Watson | test | p < 0,10 | 10011 | 992 | 0,0991 | [0,0933 ; 0,1051] | 0,10000 | compatible |
| P1 | Durbin-Watson | test | p < 0,05 | 10011 | 477 | 0,0476 | [0,0436 ; 0,0520] | 0,05000 | compatible |
| P1 | Suites | test | p < 0,10 | 10011 | 567 | 0,0566 | [0,0522 ; 0,0613] | 0,05714 | compatible |
| P1 | Suites | test | p < 0,05 | 10011 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P1 | Bartels | diagnostic | p < 0,10 | 10011 | 966 | 0,0965 | [0,0908 ; 0,1024] | 0,09613 | compatible |
| P1 | Bartels | diagnostic | p < 0,05 | 10011 | 451 | 0,0451 | [0,0411 ; 0,0493] | 0,04702 | compatible |
| P1 | Smirnov | diagnostic | p < 0,10 | 10011 | 282 | 0,0282 | [0,0250 ; 0,0316] | 0,02857 | compatible |
| P1 | Smirnov | diagnostic | p < 0,05 | 10011 | 282 | 0,0282 | [0,0250 ; 0,0316] | 0,02857 | compatible |
| P1 | Spearman / volume | test | p < 0,10 | 10011 | 965 | 0,0964 | [0,0907 ; 0,1023] | 0,09618 | compatible |
| P1 | Spearman / volume | test | p < 0,05 | 10011 | 444 | 0,0444 | [0,0404 ; 0,0486] | 0,04583 | compatible |
| P1 | Spearman / temps | diagnostic | p < 0,10 | 10011 | 1008 | 0,1007 | [0,0949 ; 0,1068] | 0,09618 | compatible |
| P1 | Spearman / temps | diagnostic | p < 0,05 | 10011 | 457 | 0,0456 | [0,0416 ; 0,0499] | 0,04583 | compatible |
| P1 | Mann-Kendall | test | p < 0,10 | 10011 | 622 | 0,0621 | [0,0575 ; 0,0670] | 0,06101 | compatible |
| P1 | Mann-Kendall | test | p < 0,05 | 10011 | 302 | 0,0302 | [0,0269 ; 0,0337] | 0,03115 | compatible |
| P1 | Cox-Stuart | diagnostic | p < 0,10 | 10011 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P1 | Cox-Stuart | diagnostic | p < 0,05 | 10011 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P1 | Cox-Stuart | diagnostic | p ≤ 0,125 | 10011 | 1248 | 0,1247 | [0,1183 ; 0,1313] | 0,12500 | compatible |
| P2 | Durbin-Watson | test | p < 0,10 | 7583 | 758 | 0,1000 | [0,0933 ; 0,1069] | 0,10000 | compatible |
| P2 | Durbin-Watson | test | p < 0,05 | 7583 | 372 | 0,0491 | [0,0443 ; 0,0542] | 0,05000 | compatible |
| P2 | Suites | test | p < 0,10 | 7583 | 433 | 0,0571 | [0,0520 ; 0,0626] | 0,05714 | compatible |
| P2 | Suites | test | p < 0,05 | 7583 | 0 | 0,0000 | [0,0000 ; 0,0005] | 0,00000 | compatible |
| P2 | Bartels | diagnostic | p < 0,10 | 7583 | 826 | 0,1089 | [0,1020 ; 0,1162] | 0,09613 | écart mineur |
| P2 | Bartels | diagnostic | p < 0,05 | 7583 | 412 | 0,0543 | [0,0493 ; 0,0597] | 0,04702 | écart mineur |
| P2 | Smirnov | diagnostic | p < 0,10 | 7583 | 191 | 0,0252 | [0,0218 ; 0,0290] | 0,02857 | compatible |
| P2 | Smirnov | diagnostic | p < 0,05 | 7583 | 191 | 0,0252 | [0,0218 ; 0,0290] | 0,02857 | compatible |
| P2 | Spearman / volume | test | p < 0,10 | 7583 | 694 | 0,0915 | [0,0851 ; 0,0982] | 0,09618 | compatible |
| P2 | Spearman / volume | test | p < 0,05 | 7583 | 322 | 0,0425 | [0,0380 ; 0,0472] | 0,04583 | compatible |
| P2 | Spearman / temps | diagnostic | p < 0,10 | 7583 | 443 | 0,0584 | [0,0532 ; 0,0639] | 0,09618 | écart mineur |
| P2 | Spearman / temps | diagnostic | p < 0,05 | 7583 | 138 | 0,0182 | [0,0153 ; 0,0215] | 0,04583 | **distorsion matérielle conservatrice** |
| P2 | Mann-Kendall | test | p < 0,10 | 7583 | 148 | 0,0195 | [0,0165 ; 0,0229] | 0,06101 | **distorsion matérielle conservatrice** |
| P2 | Mann-Kendall | test | p < 0,05 | 7583 | 39 | 0,0051 | [0,0037 ; 0,0070] | 0,03115 | **distorsion matérielle conservatrice** |
| P2 | Cox-Stuart | diagnostic | p < 0,10 | 7583 | 0 | 0,0000 | [0,0000 ; 0,0005] | 0,00000 | compatible |
| P2 | Cox-Stuart | diagnostic | p < 0,05 | 7583 | 0 | 0,0000 | [0,0000 ; 0,0005] | 0,00000 | compatible |
| P2 | Cox-Stuart | diagnostic | p ≤ 0,125 | 7583 | 867 | 0,1143 | [0,1073 ; 0,1217] | 0,12500 | écart mineur |
| P3 | Durbin-Watson | test | p < 0,10 | 10031 | 1012 | 0,1009 | [0,0951 ; 0,1069] | 0,10000 | compatible |
| P3 | Durbin-Watson | test | p < 0,05 | 10031 | 510 | 0,0508 | [0,0466 ; 0,0553] | 0,05000 | compatible |
| P3 | Suites | test | p < 0,10 | 10031 | 588 | 0,0586 | [0,0541 ; 0,0634] | 0,05714 | compatible |
| P3 | Suites | test | p < 0,05 | 10031 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P3 | Bartels | diagnostic | p < 0,10 | 10031 | 1079 | 0,1076 | [0,1016 ; 0,1138] | 0,09613 | écart mineur |
| P3 | Bartels | diagnostic | p < 0,05 | 10031 | 557 | 0,0555 | [0,0511 ; 0,0602] | 0,04702 | écart mineur |
| P3 | Smirnov | diagnostic | p < 0,10 | 10031 | 216 | 0,0215 | [0,0188 ; 0,0246] | 0,02857 | écart mineur |
| P3 | Smirnov | diagnostic | p < 0,05 | 10031 | 216 | 0,0215 | [0,0188 ; 0,0246] | 0,02857 | écart mineur |
| P3 | Spearman / volume | test | p < 0,10 | 10031 | 884 | 0,0881 | [0,0826 ; 0,0938] | 0,09618 | écart mineur |
| P3 | Spearman / volume | test | p < 0,05 | 10031 | 409 | 0,0408 | [0,0370 ; 0,0448] | 0,04583 | écart mineur |
| P3 | Spearman / temps | diagnostic | p < 0,10 | 10031 | 530 | 0,0528 | [0,0485 ; 0,0574] | 0,09618 | écart mineur |
| P3 | Spearman / temps | diagnostic | p < 0,05 | 10031 | 152 | 0,0152 | [0,0129 ; 0,0177] | 0,04583 | **distorsion matérielle conservatrice** |
| P3 | Mann-Kendall | test | p < 0,10 | 10031 | 174 | 0,0173 | [0,0149 ; 0,0201] | 0,06101 | **distorsion matérielle conservatrice** |
| P3 | Mann-Kendall | test | p < 0,05 | 10031 | 48 | 0,0048 | [0,0035 ; 0,0063] | 0,03115 | **distorsion matérielle conservatrice** |
| P3 | Cox-Stuart | diagnostic | p < 0,10 | 10031 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P3 | Cox-Stuart | diagnostic | p < 0,05 | 10031 | 0 | 0,0000 | [0,0000 ; 0,0004] | 0,00000 | compatible |
| P3 | Cox-Stuart | diagnostic | p ≤ 0,125 | 10031 | 1281 | 0,1277 | [0,1212 ; 0,1344] | 0,12500 | compatible |
| P4 | Durbin-Watson | test | p < 0,10 | 4108 | 386 | 0,0940 | [0,0852 ; 0,1033] | 0,10000 | compatible |
| P4 | Durbin-Watson | test | p < 0,05 | 4108 | 170 | 0,0414 | [0,0355 ; 0,0479] | 0,05000 | écart mineur |
| P4 | Suites | test | p < 0,10 | 4108 | 215 | 0,0523 | [0,0457 ; 0,0596] | 0,05714 | compatible |
| P4 | Suites | test | p < 0,05 | 4108 | 0 | 0,0000 | [0,0000 ; 0,0009] | 0,00000 | compatible |
| P4 | Bartels | diagnostic | p < 0,10 | 4108 | 411 | 0,1000 | [0,0910 ; 0,1096] | 0,09613 | compatible |
| P4 | Bartels | diagnostic | p < 0,05 | 4108 | 207 | 0,0504 | [0,0439 ; 0,0575] | 0,04702 | compatible |
| P4 | Smirnov | diagnostic | p < 0,10 | 4108 | 149 | 0,0363 | [0,0308 ; 0,0424] | 0,02857 | écart mineur |
| P4 | Smirnov | diagnostic | p < 0,05 | 4108 | 149 | 0,0363 | [0,0308 ; 0,0424] | 0,02857 | écart mineur |
| P4 | Spearman / volume | test | p < 0,10 | 4108 | 446 | 0,1086 | [0,0992 ; 0,1185] | 0,09618 | écart mineur |
| P4 | Spearman / volume | test | p < 0,05 | 4108 | 215 | 0,0523 | [0,0457 ; 0,0596] | 0,04583 | compatible |
| P4 | Spearman / temps | diagnostic | p < 0,10 | 4108 | 245 | 0,0596 | [0,0526 ; 0,0673] | 0,09618 | écart mineur |
| P4 | Spearman / temps | diagnostic | p < 0,05 | 4108 | 79 | 0,0192 | [0,0153 ; 0,0239] | 0,04583 | écart non tranché, côté conservateur |
| P4 | Mann-Kendall | test | p < 0,10 | 4108 | 81 | 0,0197 | [0,0157 ; 0,0244] | 0,06101 | **distorsion matérielle conservatrice** |
| P4 | Mann-Kendall | test | p < 0,05 | 4108 | 19 | 0,0046 | [0,0028 ; 0,0072] | 0,03115 | **distorsion matérielle conservatrice** |
| P4 | Cox-Stuart | diagnostic | p < 0,10 | 4108 | 0 | 0,0000 | [0,0000 ; 0,0009] | 0,00000 | compatible |
| P4 | Cox-Stuart | diagnostic | p < 0,05 | 4108 | 0 | 0,0000 | [0,0000 ; 0,0009] | 0,00000 | compatible |
| P4 | Cox-Stuart | diagnostic | p ≤ 0,125 | 4108 | 458 | 0,1115 | [0,1020 ; 0,1215] | 0,12500 | écart mineur |

### T4 -- pour mémoire : hors régime et tous jeux (IC 95 %)

Hors régime, le moteur n'attribue pas ces p. Aucune classe.

| Plan | Ligne | Seuil | Hors régime : k / n, taux, IC | Tous jeux : k / n, taux, IC |
| --- | --- | --- | --- | --- |
| P1 | Durbin-Watson | p < 0,10 | 949 / 9989 = 0,0950 [0,0893 ; 0,1009] | 1941 / 20000 = 0,0970 [0,0930 ; 0,1012] |
| P1 | Durbin-Watson | p < 0,05 | 437 / 9989 = 0,0437 [0,0398 ; 0,0479] | 914 / 20000 = 0,0457 [0,0428 ; 0,0487] |
| P1 | Suites | p < 0,10 | 587 / 9989 = 0,0588 [0,0542 ; 0,0636] | 1154 / 20000 = 0,0577 [0,0545 ; 0,0610] |
| P1 | Suites | p < 0,05 | 0 / 9989 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P1 | Bartels | p < 0,10 | 937 / 9989 = 0,0938 [0,0882 ; 0,0997] | 1903 / 20000 = 0,0951 [0,0911 ; 0,0993] |
| P1 | Bartels | p < 0,05 | 470 / 9989 = 0,0471 [0,0430 ; 0,0514] | 921 / 20000 = 0,0461 [0,0432 ; 0,0490] |
| P1 | Smirnov | p < 0,10 | 320 / 9989 = 0,0320 [0,0287 ; 0,0357] | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] |
| P1 | Smirnov | p < 0,05 | 320 / 9989 = 0,0320 [0,0287 ; 0,0357] | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] |
| P1 | Spearman / volume | p < 0,10 | 996 / 9989 = 0,0997 [0,0939 ; 0,1058] | 1961 / 20000 = 0,0980 [0,0940 ; 0,1023] |
| P1 | Spearman / volume | p < 0,05 | 457 / 9989 = 0,0458 [0,0417 ; 0,0500] | 901 / 20000 = 0,0450 [0,0422 ; 0,0480] |
| P1 | Spearman / temps | p < 0,10 | 1009 / 9989 = 0,1010 [0,0952 ; 0,1071] | 2017 / 20000 = 0,1008 [0,0967 ; 0,1051] |
| P1 | Spearman / temps | p < 0,05 | 485 / 9989 = 0,0486 [0,0444 ; 0,0530] | 942 / 20000 = 0,0471 [0,0442 ; 0,0501] |
| P1 | Mann-Kendall | p < 0,10 | 626 / 9989 = 0,0627 [0,0580 ; 0,0676] | 1248 / 20000 = 0,0624 [0,0591 ; 0,0658] |
| P1 | Mann-Kendall | p < 0,05 | 327 / 9989 = 0,0327 [0,0293 ; 0,0364] | 629 / 20000 = 0,0314 [0,0291 ; 0,0340] |
| P1 | Cox-Stuart | p < 0,10 | 0 / 9989 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P1 | Cox-Stuart | p < 0,05 | 0 / 9989 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P1 | Cox-Stuart | p ≤ 0,125 | 1255 / 9989 = 0,1256 [0,1192 ; 0,1323] | 2503 / 20000 = 0,1252 [0,1206 ; 0,1298] |
| P2 | Durbin-Watson | p < 0,10 | 965 / 12417 = 0,0777 [0,0731 ; 0,0826] | 1723 / 20000 = 0,0862 [0,0823 ; 0,0901] |
| P2 | Durbin-Watson | p < 0,05 | 467 / 12417 = 0,0376 [0,0343 ; 0,0411] | 839 / 20000 = 0,0420 [0,0392 ; 0,0448] |
| P2 | Suites | p < 0,10 | 645 / 12417 = 0,0519 [0,0481 ; 0,0560] | 1078 / 20000 = 0,0539 [0,0508 ; 0,0571] |
| P2 | Suites | p < 0,05 | 0 / 12417 = 0,0000 [0,0000 ; 0,0003] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P2 | Bartels | p < 0,10 | 955 / 12417 = 0,0769 [0,0723 ; 0,0817] | 1781 / 20000 = 0,0891 [0,0851 ; 0,0931] |
| P2 | Bartels | p < 0,05 | 406 / 12417 = 0,0327 [0,0296 ; 0,0360] | 818 / 20000 = 0,0409 [0,0382 ; 0,0437] |
| P2 | Smirnov | p < 0,10 | 363 / 12417 = 0,0292 [0,0263 ; 0,0324] | 554 / 20000 = 0,0277 [0,0255 ; 0,0301] |
| P2 | Smirnov | p < 0,05 | 363 / 12417 = 0,0292 [0,0263 ; 0,0324] | 554 / 20000 = 0,0277 [0,0255 ; 0,0301] |
| P2 | Spearman / volume | p < 0,10 | 1301 / 12417 = 0,1048 [0,0994 ; 0,1103] | 1995 / 20000 = 0,0998 [0,0956 ; 0,1040] |
| P2 | Spearman / volume | p < 0,05 | 636 / 12417 = 0,0512 [0,0474 ; 0,0552] | 958 / 20000 = 0,0479 [0,0450 ; 0,0510] |
| P2 | Spearman / temps | p < 0,10 | 1804 / 12417 = 0,1453 [0,1391 ; 0,1516] | 2247 / 20000 = 0,1124 [0,1080 ; 0,1168] |
| P2 | Spearman / temps | p < 0,05 | 1011 / 12417 = 0,0814 [0,0767 ; 0,0864] | 1149 / 20000 = 0,0575 [0,0543 ; 0,0608] |
| P2 | Mann-Kendall | p < 0,10 | 1369 / 12417 = 0,1103 [0,1048 ; 0,1159] | 1517 / 20000 = 0,0759 [0,0722 ; 0,0796] |
| P2 | Mann-Kendall | p < 0,05 | 797 / 12417 = 0,0642 [0,0599 ; 0,0686] | 836 / 20000 = 0,0418 [0,0391 ; 0,0447] |
| P2 | Cox-Stuart | p < 0,10 | 0 / 12417 = 0,0000 [0,0000 ; 0,0003] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P2 | Cox-Stuart | p < 0,05 | 0 / 12417 = 0,0000 [0,0000 ; 0,0003] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P2 | Cox-Stuart | p ≤ 0,125 | 1487 / 12417 = 0,1198 [0,1141 ; 0,1256] | 2354 / 20000 = 0,1177 [0,1133 ; 0,1222] |
| P3 | Durbin-Watson | p < 0,10 | 782 / 9969 = 0,0784 [0,0732 ; 0,0839] | 1794 / 20000 = 0,0897 [0,0858 ; 0,0937] |
| P3 | Durbin-Watson | p < 0,05 | 348 / 9969 = 0,0349 [0,0314 ; 0,0387] | 858 / 20000 = 0,0429 [0,0401 ; 0,0458] |
| P3 | Suites | p < 0,10 | 582 / 9969 = 0,0584 [0,0539 ; 0,0632] | 1170 / 20000 = 0,0585 [0,0553 ; 0,0618] |
| P3 | Suites | p < 0,05 | 0 / 9969 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P3 | Bartels | p < 0,10 | 810 / 9969 = 0,0813 [0,0760 ; 0,0868] | 1889 / 20000 = 0,0945 [0,0904 ; 0,0986] |
| P3 | Bartels | p < 0,05 | 350 / 9969 = 0,0351 [0,0316 ; 0,0389] | 907 / 20000 = 0,0454 [0,0425 ; 0,0483] |
| P3 | Smirnov | p < 0,10 | 317 / 9969 = 0,0318 [0,0284 ; 0,0354] | 533 / 20000 = 0,0267 [0,0245 ; 0,0290] |
| P3 | Smirnov | p < 0,05 | 317 / 9969 = 0,0318 [0,0284 ; 0,0354] | 533 / 20000 = 0,0267 [0,0245 ; 0,0290] |
| P3 | Spearman / volume | p < 0,10 | 1114 / 9969 = 0,1117 [0,1056 ; 0,1181] | 1998 / 20000 = 0,0999 [0,0958 ; 0,1041] |
| P3 | Spearman / volume | p < 0,05 | 584 / 9969 = 0,0586 [0,0541 ; 0,0634] | 993 / 20000 = 0,0496 [0,0467 ; 0,0528] |
| P3 | Spearman / temps | p < 0,10 | 1312 / 9969 = 0,1316 [0,1250 ; 0,1384] | 1842 / 20000 = 0,0921 [0,0881 ; 0,0962] |
| P3 | Spearman / temps | p < 0,05 | 719 / 9969 = 0,0721 [0,0671 ; 0,0774] | 871 / 20000 = 0,0435 [0,0408 ; 0,0465] |
| P3 | Mann-Kendall | p < 0,10 | 982 / 9969 = 0,0985 [0,0927 ; 0,1045] | 1156 / 20000 = 0,0578 [0,0546 ; 0,0611] |
| P3 | Mann-Kendall | p < 0,05 | 552 / 9969 = 0,0554 [0,0510 ; 0,0600] | 600 / 20000 = 0,0300 [0,0277 ; 0,0325] |
| P3 | Cox-Stuart | p < 0,10 | 0 / 9969 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P3 | Cox-Stuart | p < 0,05 | 0 / 9969 = 0,0000 [0,0000 ; 0,0004] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P3 | Cox-Stuart | p ≤ 0,125 | 1171 / 9969 = 0,1175 [0,1112 ; 0,1239] | 2452 / 20000 = 0,1226 [0,1181 ; 0,1272] |
| P4 | Durbin-Watson | p < 0,10 | 1387 / 15892 = 0,0873 [0,0829 ; 0,0918] | 1773 / 20000 = 0,0887 [0,0847 ; 0,0927] |
| P4 | Durbin-Watson | p < 0,05 | 713 / 15892 = 0,0449 [0,0417 ; 0,0482] | 883 / 20000 = 0,0442 [0,0413 ; 0,0471] |
| P4 | Suites | p < 0,10 | 914 / 15892 = 0,0575 [0,0539 ; 0,0612] | 1129 / 20000 = 0,0565 [0,0533 ; 0,0597] |
| P4 | Suites | p < 0,05 | 0 / 15892 = 0,0000 [0,0000 ; 0,0002] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P4 | Bartels | p < 0,10 | 1275 / 15892 = 0,0802 [0,0761 ; 0,0846] | 1686 / 20000 = 0,0843 [0,0805 ; 0,0882] |
| P4 | Bartels | p < 0,05 | 573 / 15892 = 0,0361 [0,0332 ; 0,0391] | 780 / 20000 = 0,0390 [0,0364 ; 0,0418] |
| P4 | Smirnov | p < 0,10 | 453 / 15892 = 0,0285 [0,0260 ; 0,0312] | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] |
| P4 | Smirnov | p < 0,05 | 453 / 15892 = 0,0285 [0,0260 ; 0,0312] | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] |
| P4 | Spearman / volume | p < 0,10 | 1548 / 15892 = 0,0974 [0,0928 ; 0,1021] | 1994 / 20000 = 0,0997 [0,0956 ; 0,1039] |
| P4 | Spearman / volume | p < 0,05 | 719 / 15892 = 0,0452 [0,0421 ; 0,0486] | 934 / 20000 = 0,0467 [0,0438 ; 0,0497] |
| P4 | Spearman / temps | p < 0,10 | 2501 / 15892 = 0,1574 [0,1517 ; 0,1631] | 2746 / 20000 = 0,1373 [0,1326 ; 0,1421] |
| P4 | Spearman / temps | p < 0,05 | 1505 / 15892 = 0,0947 [0,0902 ; 0,0994] | 1584 / 20000 = 0,0792 [0,0755 ; 0,0830] |
| P4 | Mann-Kendall | p < 0,10 | 2020 / 15892 = 0,1271 [0,1220 ; 0,1324] | 2101 / 20000 = 0,1051 [0,1008 ; 0,1094] |
| P4 | Mann-Kendall | p < 0,05 | 1228 / 15892 = 0,0773 [0,0732 ; 0,0815] | 1247 / 20000 = 0,0624 [0,0590 ; 0,0658] |
| P4 | Cox-Stuart | p < 0,10 | 0 / 15892 = 0,0000 [0,0000 ; 0,0002] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P4 | Cox-Stuart | p < 0,05 | 0 / 15892 = 0,0000 [0,0000 ; 0,0002] | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] |
| P4 | Cox-Stuart | p ≤ 0,125 | 2103 / 15892 = 0,1323 [0,1271 ; 0,1377] | 2561 / 20000 = 0,1280 [0,1234 ; 0,1328] |

### T5 -- p idéale des lignes sur z (calculée sur les innovations, IC 95 %)

| Plan | Ligne | Seuil | Tous jeux | Jeux à π estimé constant | Hors régime |
| --- | --- | --- | --- | --- | --- |
| P1 | Durbin-Watson | p < 0,10 | 1978 / 20000 = 0,0989 [0,0948 ; 0,1031] | 992 / 10011 = 0,0991 [0,0933 ; 0,1051] | 986 / 9989 = 0,0987 [0,0929 ; 0,1047] |
| P1 | Durbin-Watson | p < 0,05 | 926 / 20000 = 0,0463 [0,0434 ; 0,0493] | 477 / 10011 = 0,0476 [0,0436 ; 0,0520] | 449 / 9989 = 0,0449 [0,0410 ; 0,0492] |
| P1 | Suites | p < 0,10 | 1155 / 20000 = 0,0578 [0,0546 ; 0,0611] | 567 / 10011 = 0,0566 [0,0522 ; 0,0613] | 588 / 9989 = 0,0589 [0,0543 ; 0,0637] |
| P1 | Suites | p < 0,05 | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] | 0 / 10011 = 0,0000 [0,0000 ; 0,0004] | 0 / 9989 = 0,0000 [0,0000 ; 0,0004] |
| P1 | Bartels | p < 0,10 | 1921 / 20000 = 0,0960 [0,0920 ; 0,1002] | 966 / 10011 = 0,0965 [0,0908 ; 0,1024] | 955 / 9989 = 0,0956 [0,0899 ; 0,1015] |
| P1 | Bartels | p < 0,05 | 922 / 20000 = 0,0461 [0,0432 ; 0,0491] | 451 / 10011 = 0,0451 [0,0411 ; 0,0493] | 471 / 9989 = 0,0472 [0,0431 ; 0,0515] |
| P1 | Smirnov | p < 0,10 | 604 / 20000 = 0,0302 [0,0279 ; 0,0327] | 282 / 10011 = 0,0282 [0,0250 ; 0,0316] | 322 / 9989 = 0,0322 [0,0289 ; 0,0359] |
| P1 | Smirnov | p < 0,05 | 604 / 20000 = 0,0302 [0,0279 ; 0,0327] | 282 / 10011 = 0,0282 [0,0250 ; 0,0316] | 322 / 9989 = 0,0322 [0,0289 ; 0,0359] |
| P2 | Durbin-Watson | p < 0,10 | 1908 / 20000 = 0,0954 [0,0914 ; 0,0996] | 813 / 7583 = 0,1072 [0,1003 ; 0,1144] | 1095 / 12417 = 0,0882 [0,0833 ; 0,0933] |
| P2 | Durbin-Watson | p < 0,05 | 967 / 20000 = 0,0483 [0,0454 ; 0,0514] | 431 / 7583 = 0,0568 [0,0517 ; 0,0623] | 536 / 12417 = 0,0432 [0,0397 ; 0,0469] |
| P2 | Suites | p < 0,10 | 1070 / 20000 = 0,0535 [0,0504 ; 0,0567] | 450 / 7583 = 0,0593 [0,0541 ; 0,0649] | 620 / 12417 = 0,0499 [0,0462 ; 0,0539] |
| P2 | Suites | p < 0,05 | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] | 0 / 7583 = 0,0000 [0,0000 ; 0,0005] | 0 / 12417 = 0,0000 [0,0000 ; 0,0003] |
| P2 | Bartels | p < 0,10 | 1890 / 20000 = 0,0945 [0,0905 ; 0,0986] | 893 / 7583 = 0,1178 [0,1106 ; 0,1252] | 997 / 12417 = 0,0803 [0,0756 ; 0,0852] |
| P2 | Bartels | p < 0,05 | 898 / 20000 = 0,0449 [0,0421 ; 0,0479] | 468 / 7583 = 0,0617 [0,0564 ; 0,0674] | 430 / 12417 = 0,0346 [0,0315 ; 0,0380] |
| P2 | Smirnov | p < 0,10 | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] | 165 / 7583 = 0,0218 [0,0186 ; 0,0253] | 437 / 12417 = 0,0352 [0,0320 ; 0,0386] |
| P2 | Smirnov | p < 0,05 | 602 / 20000 = 0,0301 [0,0278 ; 0,0326] | 165 / 7583 = 0,0218 [0,0186 ; 0,0253] | 437 / 12417 = 0,0352 [0,0320 ; 0,0386] |
| P3 | Durbin-Watson | p < 0,10 | 1954 / 20000 = 0,0977 [0,0936 ; 0,1019] | 1012 / 10031 = 0,1009 [0,0951 ; 0,1069] | 942 / 9969 = 0,0945 [0,0888 ; 0,1004] |
| P3 | Durbin-Watson | p < 0,05 | 961 / 20000 = 0,0481 [0,0451 ; 0,0511] | 510 / 10031 = 0,0508 [0,0466 ; 0,0553] | 451 / 9969 = 0,0452 [0,0412 ; 0,0495] |
| P3 | Suites | p < 0,10 | 1161 / 20000 = 0,0580 [0,0548 ; 0,0614] | 588 / 10031 = 0,0586 [0,0541 ; 0,0634] | 573 / 9969 = 0,0575 [0,0530 ; 0,0622] |
| P3 | Suites | p < 0,05 | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] | 0 / 10031 = 0,0000 [0,0000 ; 0,0004] | 0 / 9969 = 0,0000 [0,0000 ; 0,0004] |
| P3 | Bartels | p < 0,10 | 1921 / 20000 = 0,0960 [0,0920 ; 0,1002] | 1079 / 10031 = 0,1076 [0,1016 ; 0,1138] | 842 / 9969 = 0,0845 [0,0791 ; 0,0901] |
| P3 | Bartels | p < 0,05 | 926 / 20000 = 0,0463 [0,0434 ; 0,0493] | 557 / 10031 = 0,0555 [0,0511 ; 0,0602] | 369 / 9969 = 0,0370 [0,0334 ; 0,0409] |
| P3 | Smirnov | p < 0,10 | 593 / 20000 = 0,0296 [0,0273 ; 0,0321] | 216 / 10031 = 0,0215 [0,0188 ; 0,0246] | 377 / 9969 = 0,0378 [0,0342 ; 0,0417] |
| P3 | Smirnov | p < 0,05 | 593 / 20000 = 0,0296 [0,0273 ; 0,0321] | 216 / 10031 = 0,0215 [0,0188 ; 0,0246] | 377 / 9969 = 0,0378 [0,0342 ; 0,0417] |
| P4 | Durbin-Watson | p < 0,10 | 1972 / 20000 = 0,0986 [0,0945 ; 0,1028] | 506 / 4108 = 0,1232 [0,1133 ; 0,1336] | 1466 / 15892 = 0,0922 [0,0878 ; 0,0969] |
| P4 | Durbin-Watson | p < 0,05 | 1015 / 20000 = 0,0508 [0,0477 ; 0,0539] | 288 / 4108 = 0,0701 [0,0625 ; 0,0783] | 727 / 15892 = 0,0457 [0,0425 ; 0,0491] |
| P4 | Suites | p < 0,10 | 1147 / 20000 = 0,0573 [0,0542 ; 0,0607] | 227 / 4108 = 0,0553 [0,0485 ; 0,0627] | 920 / 15892 = 0,0579 [0,0543 ; 0,0616] |
| P4 | Suites | p < 0,05 | 0 / 20000 = 0,0000 [0,0000 ; 0,0002] | 0 / 4108 = 0,0000 [0,0000 ; 0,0009] | 0 / 15892 = 0,0000 [0,0000 ; 0,0002] |
| P4 | Bartels | p < 0,10 | 1856 / 20000 = 0,0928 [0,0888 ; 0,0969] | 512 / 4108 = 0,1246 [0,1147 ; 0,1351] | 1344 / 15892 = 0,0846 [0,0803 ; 0,0890] |
| P4 | Bartels | p < 0,05 | 929 / 20000 = 0,0464 [0,0436 ; 0,0495] | 299 / 4108 = 0,0728 [0,0650 ; 0,0812] | 630 / 15892 = 0,0396 [0,0367 ; 0,0428] |
| P4 | Smirnov | p < 0,10 | 583 / 20000 = 0,0291 [0,0269 ; 0,0316] | 102 / 4108 = 0,0248 [0,0203 ; 0,0301] | 481 / 15892 = 0,0303 [0,0277 ; 0,0330] |
| P4 | Smirnov | p < 0,05 | 583 / 20000 = 0,0291 [0,0269 ; 0,0316] | 102 / 4108 = 0,0248 [0,0203 ; 0,0301] | 481 / 15892 = 0,0303 [0,0277 ; 0,0330] |

### T6 -- contrôles bloquants

| Contrôle | Portée | Résultat |
| --- | --- | --- |
| (0) tailles énumérées = tableau de D.1 | 15 tailles | OK |
| (1) p idéale sur z, tous jeux, IC 99,9 % | 32 cellules | OK |
| (2) lignes sur r, tous jeux, P1 et P3, IC 99,9 % | 18 cellules | OK |
| (3) k = 0 : suites à 0,05 ; Cox-Stuart à 0,10 et 0,05 | 48 cellules | OK |
| (4) huit p identiques au moteur (run_engine, B = 99) | P1 : jeux 3, 7, 8, 9, 13 ; P2 : jeux 2, 4, 5, 6, 7 ; P3 : jeux 1, 3, 5, 7, 10 ; P4 : jeux 1, 13, 18, 19, 30 | OK |
| (5) aucun contrôle sur zéro jeu | plus petit n contrôlé : 4108 | OK |

### T7 -- lecture (critère de D.2)

| Classe | Cellules de la mesure principale |
| --- | --- |
| compatible | 42 |
| écart mineur | 17 |
| écart non tranché | 1 |
| distorsion matérielle | 8 |
| écart à examiner | 0 |
| non évaluable (n = 0) | 0 |

Référence hors de l'intervalle à 95 % : 26 cellule(s) sur 56 évaluables ; au plus 2,8 attendue(s) par hasard (5 %), les intervalles d'un même plan étant corrélés.

- Écarts libéraux (distorsion matérielle ou non tranché) sur une ligne à verdict, écarts à examiner, cellules non évaluables (ARRÊT) : aucune
- Distorsions matérielles et écarts non tranchés du côté conservateur (à documenter, moteur inchangé) : P2 Spearman / temps (p < 0,05) ; P2 Mann-Kendall (p < 0,10) ; P2 Mann-Kendall (p < 0,05) ; P3 Spearman / temps (p < 0,05) ; P3 Mann-Kendall (p < 0,10) ; P3 Mann-Kendall (p < 0,05) ; P4 Spearman / temps (p < 0,05) ; P4 Mann-Kendall (p < 0,10) ; P4 Mann-Kendall (p < 0,05)
- Distorsions matérielles et écarts non tranchés du côté libéral sur un diagnostic (à documenter, phrase soumise à actuary) : aucune

**Suite : aucun arrêt ; écarts listés ci-dessus à documenter, moteur inchangé.**
