## Ordre des volumes et p exactes à verdict sachant π estimé constant, T = 8 (issue #661)

Mesure exploratoire, sans décision attachée. Un essai non versionné, aux mêmes graines et avec le même partage des jeux, avait été lu avant l'écriture de ce protocole pour Mann-Kendall, plans P2 à P4 : pour ces cellules, la sortie rend les chiffres traçables, elle ne les confirme pas de façon indépendante. Les suites, Durbin-Watson et le plan P1 n'avaient pas été lus. Les quantiles portent sur des taux mesurés, donc élargis par le bruit de simulation. L'intervalle de l'ordre défavorable tient compte du nombre de jeux, non de la multiplicité des cellules. Le critère D.2 est affiché pour situer les écarts ; le mainteneur a décidé le 25/12/2026 de documenter sans changer le moteur.

Protocole : en-tête de tests/calibration_regime_ordre_volumes_t8.R (spécification d'actuary, partie A). Constat de simulation, non une borne. Rejet : p < seuil. Lignes couvertes : Mann-Kendall, suites (à 0,05, aucun rejet possible), Durbin-Watson. Non couvertes : Spearman / volume et Smirnov (la p ne dépend pas de l'ordre des années) ; Spearman / temps, Bartels et Cox-Stuart (diagnostics, aucun verdict n'en dépend). Pour Durbin-Watson, l'égalité « moyenne sur les ordres = taille » n'est pas établie (il lit les valeurs, non les rangs) : sa moyenne est un constat.

### T0 -- contexte

| Grandeur | Valeur |
| --- | --- |
| Commit | 21bad0fc3eb46db74dd4d2586707f325bf3cc5c8 |
| md5 de R/engine.R | 4288b3a7f715fc987db962dce2af1cdb |
| Empreintes md5 du code exécuté | tests/calibration_regime_ordre_volumes_t8.R f2a2cc0997e635edeb9edcf36dcc5333 ; tests/outils_tests.R cd6f78dd811f125f1755acc55e1fd228 ; tests/outils_mesure_dw.R 4fa914fada80f129daee0e7fe753d068 |
| Script officiel chargé | tests/calibration_regime_p_exactes_t8.R, md5 1b2a706de88efd7a8179f90cfc079f6d |
| Plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; Linux, x86_64 ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 ; LAPACK : /usr/lib/x86_64-linux-gnu/lapack/liblapack.so.3.12.0 (version 3.12.0) |
| Générateur et graines | Mersenne-Twister / Inversion / Rejection ; innovations engine_sous_graine(41000000 + rang du plan) ; ordre au hasard engine_sous_graine(43000000 + rang du plan, sample.int(8)) |
| Jeux par plan | 20000 |
| Essai | non |
| Durée | 88 s au total (4 processus) |
| Valeurs par jeu lues (--brut, hors dépôt) | brut661.tsv, md5 6422de173277d5f43aff7f45419da47d |
| Comptes (-comptes.tsv) | 20261225-issue661-regime-ordre-volumes-comptes.tsv, md5 ab18ae491544cc9722d86f6bc0093740 |

### T1 -- lignes couvertes et régions de rejet déduites du moteur

| Ligne | Seuil | Région de rejet | Taille de référence |
| --- | --- | --- | --- |
| Mann-Kendall | p < 0,10 | \|S\| ≥ 16 | 0,06101 |
| Mann-Kendall | p < 0,05 | \|S\| ≥ 18 | 0,03115 |
| Suites | p < 0,10 | R dans {2 ; 8} | 0,05714 |
| Durbin-Watson | p < 0,10 | DW < 0,981664 ou DW > 3,018336 | 0,10000 |
| Durbin-Watson | p < 0,05 | DW < 0,824677 ou DW > 3,175323 | 0,05000 |

### T2 -- effectifs à π estimé constant

| Plan | Volumes | Jeux à π estimé constant | Moitié de choix (rangs pairs) | Moitié de lecture (rangs impairs) | Volumes par année (ordre réel) |
| --- | --- | --- | --- | --- | --- |
| P1 | J1 | 10011 | 5005 | 5006 | 104,2 ; 102,25 ; 109,34 ; 114,64 ; 118,41 ; 121,28 ; 132,4 ; 131,22 |
| P2 | J2 | 7583 | 3791 | 3792 | 50 ; 80 ; 120 ; 200 ; 300 ; 150 ; 90 ; 60 |
| P3 | J2 | 10031 | 5015 | 5016 | 50 ; 80 ; 120 ; 200 ; 300 ; 150 ; 90 ; 60 |
| P4 | J2 | 4108 | 2054 | 2054 | 50 ; 80 ; 120 ; 200 ; 300 ; 150 ; 90 ; 60 |

### T3 -- taux mesurés sur les 40 320 ordres (tous jeux à π estimé constant)

Quantiles des 40 320 taux et leur moyenne. Minimum et maximum non rendus (biaisés par la sélection).

| Plan | Ligne | Seuil | n | Q 5 % | Q 25 % | Médiane | Q 75 % | Q 95 % | Moyenne | Taille de référence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Mann-Kendall | p < 0,10 | 10011 | 0,0309 | 0,0474 | 0,0610 | 0,0746 | 0,0913 | 0,0610 | 0,06101 |
| P1 | Mann-Kendall | p < 0,05 | 10011 | 0,0123 | 0,0224 | 0,0311 | 0,0399 | 0,0502 | 0,0312 | 0,03115 |
| P1 | Suites | p < 0,10 | 10011 | 0,0527 | 0,0554 | 0,0569 | 0,0584 | 0,0618 | 0,0571 | 0,05714 |
| P1 | Durbin-Watson | p < 0,10 | 10011 | 0,0923 | 0,0970 | 0,1001 | 0,1033 | 0,1081 | 0,1001 | 0,10000 |
| P1 | Durbin-Watson | p < 0,05 | 10011 | 0,0450 | 0,0479 | 0,0500 | 0,0521 | 0,0552 | 0,0501 | 0,05000 |
| P2 | Mann-Kendall | p < 0,10 | 7583 | 0,0332 | 0,0489 | 0,0613 | 0,0733 | 0,0876 | 0,0610 | 0,06101 |
| P2 | Mann-Kendall | p < 0,05 | 7583 | 0,0136 | 0,0235 | 0,0314 | 0,0390 | 0,0476 | 0,0312 | 0,03115 |
| P2 | Suites | p < 0,10 | 7583 | 0,0514 | 0,0551 | 0,0574 | 0,0597 | 0,0620 | 0,0571 | 0,05714 |
| P2 | Durbin-Watson | p < 0,10 | 7583 | 0,0913 | 0,0968 | 0,1008 | 0,1048 | 0,1106 | 0,1008 | 0,10000 |
| P2 | Durbin-Watson | p < 0,05 | 7583 | 0,0440 | 0,0479 | 0,0505 | 0,0531 | 0,0571 | 0,0506 | 0,05000 |
| P3 | Mann-Kendall | p < 0,10 | 10031 | 0,0315 | 0,0481 | 0,0606 | 0,0745 | 0,0906 | 0,0610 | 0,06101 |
| P3 | Mann-Kendall | p < 0,05 | 10031 | 0,0127 | 0,0227 | 0,0309 | 0,0398 | 0,0496 | 0,0312 | 0,03115 |
| P3 | Suites | p < 0,10 | 10031 | 0,0516 | 0,0552 | 0,0572 | 0,0593 | 0,0620 | 0,0571 | 0,05714 |
| P3 | Durbin-Watson | p < 0,10 | 10031 | 0,0921 | 0,0965 | 0,0996 | 0,1029 | 0,1075 | 0,0997 | 0,10000 |
| P3 | Durbin-Watson | p < 0,05 | 10031 | 0,0447 | 0,0477 | 0,0497 | 0,0519 | 0,0549 | 0,0498 | 0,05000 |
| P4 | Mann-Kendall | p < 0,10 | 4108 | 0,0321 | 0,0482 | 0,0609 | 0,0738 | 0,0901 | 0,0610 | 0,06101 |
| P4 | Mann-Kendall | p < 0,05 | 4108 | 0,0131 | 0,0229 | 0,0309 | 0,0392 | 0,0497 | 0,0312 | 0,03115 |
| P4 | Suites | p < 0,10 | 4108 | 0,0472 | 0,0523 | 0,0572 | 0,0618 | 0,0679 | 0,0571 | 0,05714 |
| P4 | Durbin-Watson | p < 0,10 | 4108 | 0,0867 | 0,0944 | 0,1008 | 0,1076 | 0,1185 | 0,1014 | 0,10000 |
| P4 | Durbin-Watson | p < 0,05 | 4108 | 0,0409 | 0,0465 | 0,0506 | 0,0550 | 0,0621 | 0,0510 | 0,05000 |

### T4 -- ordre réel

Rang = 1 + nombre d'ordres (sur 40 320) de taux strictement inférieur.

| Plan | Ligne | Seuil | n | k | Taux | IC 95 % | Rang |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Mann-Kendall | p < 0,10 | 10011 | 622 | 0,0621 | [0,0575 ; 0,0670] | 21049 |
| P1 | Mann-Kendall | p < 0,05 | 10011 | 302 | 0,0302 | [0,0269 ; 0,0337] | 18913 |
| P1 | Suites | p < 0,10 | 10011 | 567 | 0,0566 | [0,0522 ; 0,0613] | 17921 |
| P1 | Durbin-Watson | p < 0,10 | 10011 | 992 | 0,0991 | [0,0933 ; 0,1051] | 16389 |
| P1 | Durbin-Watson | p < 0,05 | 10011 | 477 | 0,0476 | [0,0436 ; 0,0520] | 8723 |
| P2 | Mann-Kendall | p < 0,10 | 7583 | 148 | 0,0195 | [0,0165 ; 0,0229] | 17 |
| P2 | Mann-Kendall | p < 0,05 | 7583 | 39 | 0,0051 | [0,0037 ; 0,0070] | 5 |
| P2 | Suites | p < 0,10 | 7583 | 433 | 0,0571 | [0,0520 ; 0,0626] | 18561 |
| P2 | Durbin-Watson | p < 0,10 | 7583 | 758 | 0,1000 | [0,0933 ; 0,1069] | 17853 |
| P2 | Durbin-Watson | p < 0,05 | 7583 | 372 | 0,0491 | [0,0443 ; 0,0542] | 14015 |
| P3 | Mann-Kendall | p < 0,10 | 10031 | 174 | 0,0173 | [0,0149 ; 0,0201] | 13 |
| P3 | Mann-Kendall | p < 0,05 | 10031 | 48 | 0,0048 | [0,0035 ; 0,0063] | 9 |
| P3 | Suites | p < 0,10 | 10031 | 588 | 0,0586 | [0,0541 ; 0,0634] | 26881 |
| P3 | Durbin-Watson | p < 0,10 | 10031 | 1012 | 0,1009 | [0,0951 ; 0,1069] | 24093 |
| P3 | Durbin-Watson | p < 0,05 | 10031 | 510 | 0,0508 | [0,0466 ; 0,0553] | 25407 |
| P4 | Mann-Kendall | p < 0,10 | 4108 | 81 | 0,0197 | [0,0157 ; 0,0244] | 49 |
| P4 | Mann-Kendall | p < 0,05 | 4108 | 19 | 0,0046 | [0,0028 ; 0,0072] | 5 |
| P4 | Suites | p < 0,10 | 4108 | 215 | 0,0523 | [0,0457 ; 0,0596] | 9857 |
| P4 | Durbin-Watson | p < 0,10 | 4108 | 386 | 0,0940 | [0,0852 ; 0,1033] | 9143 |
| P4 | Durbin-Watson | p < 0,05 | 4108 | 170 | 0,0414 | [0,0355 ; 0,0479] | 2275 |

### T5 -- volumes croissants (même taux que décroissants), ordre fixé a priori

| Plan | Ligne | Seuil | n | k | Taux | IC 95 % | Classe D.2 (indicative) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Mann-Kendall | p < 0,10 | 10011 | 591 | 0,0590 | [0,0545 ; 0,0638] | compatible |
| P1 | Mann-Kendall | p < 0,05 | 10011 | 311 | 0,0311 | [0,0278 ; 0,0347] | compatible |
| P1 | Suites | p < 0,10 | 10011 | 565 | 0,0564 | [0,0520 ; 0,0611] | compatible |
| P1 | Durbin-Watson | p < 0,10 | 10011 | 1025 | 0,1024 | [0,0965 ; 0,1085] | compatible |
| P1 | Durbin-Watson | p < 0,05 | 10011 | 516 | 0,0515 | [0,0473 ; 0,0561] | compatible |
| P2 | Mann-Kendall | p < 0,10 | 7583 | 419 | 0,0553 | [0,0502 ; 0,0606] | écart mineur |
| P2 | Mann-Kendall | p < 0,05 | 7583 | 205 | 0,0270 | [0,0235 ; 0,0309] | écart mineur |
| P2 | Suites | p < 0,10 | 7583 | 433 | 0,0571 | [0,0520 ; 0,0626] | compatible |
| P2 | Durbin-Watson | p < 0,10 | 7583 | 772 | 0,1018 | [0,0951 ; 0,1088] | compatible |
| P2 | Durbin-Watson | p < 0,05 | 7583 | 394 | 0,0520 | [0,0471 ; 0,0572] | compatible |
| P3 | Mann-Kendall | p < 0,10 | 10031 | 551 | 0,0549 | [0,0506 ; 0,0596] | écart mineur |
| P3 | Mann-Kendall | p < 0,05 | 10031 | 262 | 0,0261 | [0,0231 ; 0,0294] | écart mineur |
| P3 | Suites | p < 0,10 | 10031 | 522 | 0,0520 | [0,0478 ; 0,0566] | écart mineur |
| P3 | Durbin-Watson | p < 0,10 | 10031 | 957 | 0,0954 | [0,0897 ; 0,1013] | compatible |
| P3 | Durbin-Watson | p < 0,05 | 10031 | 475 | 0,0474 | [0,0433 ; 0,0517] | compatible |
| P4 | Mann-Kendall | p < 0,10 | 4108 | 263 | 0,0640 | [0,0567 ; 0,0719] | compatible |
| P4 | Mann-Kendall | p < 0,05 | 4108 | 126 | 0,0307 | [0,0256 ; 0,0364] | compatible |
| P4 | Suites | p < 0,10 | 4108 | 254 | 0,0618 | [0,0547 ; 0,0696] | compatible |
| P4 | Durbin-Watson | p < 0,10 | 4108 | 390 | 0,0949 | [0,0861 ; 0,1043] | compatible |
| P4 | Durbin-Watson | p < 0,05 | 4108 | 208 | 0,0506 | [0,0441 ; 0,0578] | compatible |

### T6 -- ordre défavorable (choisi à 0,10 sur la moitié de choix, lu sur l'autre)

Un ordre et son inverse donnent le même taux ; est cité le premier des ex aequo dans l'ordre d'engine_permutations(8).

| Plan | Ligne | Seuil | Volumes par année | n (lecture) | k | Taux | IC 95 % | Taille de référence | Classe D.2 (indicative) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Mann-Kendall | p < 0,10 | 132,4 ; 121,28 ; 114,64 ; 104,2 ; 102,25 ; 109,34 ; 118,41 ; 131,22 | 5006 | 531 | 0,1061 | [0,0977 ; 0,1149] | 0,06101 | distorsion matérielle, côté libéral |
| P1 | Mann-Kendall | p < 0,05 | 132,4 ; 121,28 ; 114,64 ; 104,2 ; 102,25 ; 109,34 ; 118,41 ; 131,22 | 5006 | 300 | 0,0599 | [0,0535 ; 0,0669] | 0,03115 | distorsion matérielle, côté libéral |
| P1 | Suites | p < 0,10 | 109,34 ; 104,2 ; 121,28 ; 114,64 ; 102,25 ; 132,4 ; 118,41 ; 131,22 | 5006 | 328 | 0,0655 | [0,0588 ; 0,0727] | 0,05714 | écart mineur |
| P1 | Durbin-Watson | p < 0,10 | 104,2 ; 132,4 ; 109,34 ; 131,22 ; 121,28 ; 114,64 ; 118,41 ; 102,25 | 5006 | 544 | 0,1087 | [0,1002 ; 0,1176] | 0,10000 | écart mineur |
| P1 | Durbin-Watson | p < 0,05 | 104,2 ; 132,4 ; 109,34 ; 131,22 ; 121,28 ; 114,64 ; 118,41 ; 102,25 | 5006 | 268 | 0,0535 | [0,0475 ; 0,0601] | 0,05000 | compatible |
| P2 | Mann-Kendall | p < 0,10 | 300 ; 200 ; 80 ; 50 ; 60 ; 90 ; 120 ; 150 | 3792 | 371 | 0,0978 | [0,0886 ; 0,1077] | 0,06101 | écart non tranché, côté libéral |
| P2 | Mann-Kendall | p < 0,05 | 300 ; 200 ; 80 ; 50 ; 60 ; 90 ; 120 ; 150 | 3792 | 199 | 0,0525 | [0,0456 ; 0,0601] | 0,03115 | écart non tranché, côté libéral |
| P2 | Suites | p < 0,10 | 50 ; 200 ; 150 ; 300 ; 120 ; 80 ; 90 ; 60 | 3792 | 234 | 0,0617 | [0,0543 ; 0,0698] | 0,05714 | compatible |
| P2 | Durbin-Watson | p < 0,10 | 50 ; 300 ; 80 ; 200 ; 90 ; 120 ; 150 ; 60 | 3792 | 425 | 0,1121 | [0,1022 ; 0,1226] | 0,10000 | écart mineur |
| P2 | Durbin-Watson | p < 0,05 | 50 ; 300 ; 80 ; 200 ; 90 ; 120 ; 150 ; 60 | 3792 | 216 | 0,0570 | [0,0498 ; 0,0648] | 0,05000 | compatible |
| P3 | Mann-Kendall | p < 0,10 | 200 ; 90 ; 80 ; 60 ; 50 ; 120 ; 150 ; 300 | 5016 | 507 | 0,1011 | [0,0929 ; 0,1098] | 0,06101 | distorsion matérielle, côté libéral |
| P3 | Mann-Kendall | p < 0,05 | 200 ; 90 ; 80 ; 60 ; 50 ; 120 ; 150 ; 300 | 5016 | 278 | 0,0554 | [0,0493 ; 0,0621] | 0,03115 | distorsion matérielle, côté libéral |
| P3 | Suites | p < 0,10 | 50 ; 200 ; 120 ; 300 ; 80 ; 150 ; 90 ; 60 | 5016 | 326 | 0,0650 | [0,0583 ; 0,0722] | 0,05714 | écart mineur |
| P3 | Durbin-Watson | p < 0,10 | 200 ; 120 ; 60 ; 50 ; 80 ; 300 ; 90 ; 150 | 5016 | 520 | 0,1037 | [0,0954 ; 0,1124] | 0,10000 | compatible |
| P3 | Durbin-Watson | p < 0,05 | 200 ; 120 ; 60 ; 50 ; 80 ; 300 ; 90 ; 150 | 5016 | 270 | 0,0538 | [0,0477 ; 0,0604] | 0,05000 | compatible |
| P4 | Mann-Kendall | p < 0,10 | 120 ; 90 ; 80 ; 50 ; 60 ; 300 ; 200 ; 150 | 2054 | 211 | 0,1027 | [0,0899 ; 0,1167] | 0,06101 | écart non tranché, côté libéral |
| P4 | Mann-Kendall | p < 0,05 | 120 ; 90 ; 80 ; 50 ; 60 ; 300 ; 200 ; 150 | 2054 | 119 | 0,0579 | [0,0482 ; 0,0689] | 0,03115 | distorsion matérielle, côté libéral |
| P4 | Suites | p < 0,10 | 120 ; 50 ; 90 ; 80 ; 200 ; 150 ; 300 ; 60 | 2054 | 132 | 0,0643 | [0,0540 ; 0,0757] | 0,05714 | compatible |
| P4 | Durbin-Watson | p < 0,10 | 50 ; 200 ; 80 ; 300 ; 90 ; 150 ; 120 ; 60 | 2054 | 277 | 0,1349 | [0,1204 ; 0,1504] | 0,10000 | écart mineur |
| P4 | Durbin-Watson | p < 0,05 | 50 ; 200 ; 80 ; 300 ; 90 ; 150 ; 120 ; 60 | 2054 | 140 | 0,0682 | [0,0576 ; 0,0799] | 0,05000 | écart mineur |

### T7 -- contrôles bloquants

| Contrôle | Portée | Résultat |
| --- | --- | --- |
| (0) md5 du script officiel et du fichier --brut = relevé | docs/tableaux/20261225-issue661-regime-p-exactes.md | OK |
| (1) ordre réel : n et k = comptes officiels (cst) | 20 cellules | OK |
| (2) somme de k sur les 40 320 ordres = n x 2460, n x 1256, n x 2304 | 12 sommes | OK |
| (3) réajustements dans trois ordres : même régime, écart sur δ estimé ≤ 1e-6 | P1 : 200 jeux, ordre au hasard (8 3 7 1 5 4 2 6) ; P2 : 200 jeux, ordre au hasard (8 7 1 6 4 2 3 5) ; P3 : 200 jeux, ordre au hasard (1 3 4 5 7 6 2 8) ; P4 : 200 jeux, ordre au hasard (3 8 1 6 7 4 5 2) | OK |
| (4) décisions matricielles = moteur, trois ordres | P1 : 106 jeux, 1590 décisions ; P2 : 60 jeux, 900 décisions ; P3 : 103 jeux, 1545 décisions ; P4 : 41 jeux, 615 décisions | OK |
| (5) aucun contrôle sur zéro jeu | plus petit effectif contrôlé : 41 jeux | OK |
