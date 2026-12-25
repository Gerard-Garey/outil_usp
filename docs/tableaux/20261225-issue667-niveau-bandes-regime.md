## Niveau des bandes simultanées à δ estimé intérieur, T = 8 (issue #667)

Constat de simulation dans le monde du bootstrap : la courbe et la bande partagent les paramètres du modèle ajusté. Le niveau sous le vrai modèle à T = 8, la puissance de la lecture et un principe qui fonderait le conditionnement ne sont pas établis. Trois jeux, deux profils de volumes, une taille T : aucune portée générale. Taux en %. Intervalles à 95 % (Student à G - 1 degrés de liberté), par cellule, sans correction de multiplicité ; l'erreur de Monte-Carlo dépend du nombre de graines, de courbes et de réplications, non de T.

Protocole et critère de lecture, fixés avant l'exécution : en-tête de tests/niveau_bandes_regime_t8.R (spécification d'actuary, § 2). Sortie d'une courbe : au moins une valeur strictement hors de la bande.

### T0 -- contexte

| Grandeur | Valeur |
| --- | --- |
| Commit | 5ad9ba47a5c6da05e1f43c64b03c22c8f5f68ae0 |
| md5 de R/engine.R | 4288b3a7f715fc987db962dce2af1cdb |
| Empreintes md5 du code exécuté | tests/niveau_bandes_regime_t8.R e2dc40d5f2a44731908c59e84fab499c ; tests/outils_tests.R cd6f78dd811f125f1755acc55e1fd228 ; tests/outils_mesure_dw.R 4fa914fada80f129daee0e7fe753d068 ; tests/outils_mesure_enveloppes.R 6244517a0f7eb0d93036a1676ed23334 |
| Plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; Linux, x86_64 ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 ; LAPACK : /usr/lib/x86_64-linux-gnu/lapack/liblapack.so.3.12.0 (version 3.12.0) |
| Générateur | Mersenne-Twister / Inversion / Rejection |
| Graines | bandes 667000000 + 1000 x rang + g ; courbes indépendantes 667900000 + rang ; choix des jeux simulés 667500000 + 1000 x rang + essai ; part intérieure 667800000 + 1000 x rang + essai ; flux complémentaire : graine + 539169 |
| Plan | G = 20 bootstraps de B = 999 par jeu ; bootstrap indépendant de B = 8000 par jeu |
| Essai | non |
| Durée | 388 s au total (4 processus) |
| Comptes (-brut.tsv) | 20261225-issue667-niveau-bandes-regime-brut.tsv, md5 32056c4099378e44ee870ccf3e4a2e81 |

### T1 -- jeux

| Jeu | Rang | Volumes x | Montants y | δ estimé | σ estimé | Essai retenu | Graine retenue | Graines refusées (a) ; (b) | Part intérieure au choix |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | 1 | 50 ; 80 ; 120 ; 200 ; 300 ; 150 ; 90 ; 60 | 29,92 ; 56,9 ; 101,25 ; 123,06 ; 207,23 ; 105,91 ; 68,59 ; 40,05 | 0,6640 | 0,0690 | — (fichier) | — | — | — |
| S2 | 2 | 50 ; 80 ; 120 ; 200 ; 300 ; 150 ; 90 ; 60 | 40,2713 ; 63,6973 ; 82,0909 ; 132,484 ; 236,309 ; 97,4993 ; 60,8528 ; 39,7856 | 0,8103 | 0,0601 | 2 | 667502002 | 1 ; 0 | 22,50 % (900 sur 4000) |
| S1 | 3 | 104,2 ; 102,25 ; 109,34 ; 114,64 ; 118,41 ; 121,28 ; 132,4 ; 131,22 | 86,9672 ; 79,2634 ; 66,2577 ; 88,0168 ; 91,8508 ; 82,2254 ; 94,8718 ; 78,3949 | 0,0644 | 0,0816 | 40 | 667503040 | 39 ; 0 | 4,20 % (168 sur 4000) |

Choix des jeux simulés : première graine à (a) δ estimé intérieur et (b) part intérieure estimée d'au moins 3 %, évaluée avant tout bootstrap et sans calculer de bande. La mesure ne dit rien des jeux dont la part intérieure est plus faible.

### T2 -- effectifs

Bootstraps de bandes : plages sur les graines. Courbes indépendantes : nombre du régime intérieur, nombre de toutes les courbes à résidus finis, dont au bord.

| Jeu | Tirages retenus par bootstrap | Tirages par bootstrap | Courbes intérieures | Toutes les courbes | Au bord | Part intérieure | Tirages du bootstrap indépendant |
| --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | 999 | 4116 à 4577 | 8000 | 8000 | 6135 | 23,31 | 34997 |
| S2 | 999 | 4136 à 4745 | 8000 | 8000 | 6176 | 22,80 | 35766 |
| S1 | 939 à 999 | 22335 à 25000 | 7785 | 8000 | 7702 | 3,72 | 200025 |

Plafond de tirages du moteur atteint avant la cible : jeu S1, 9 bootstrap(s) de bandes sur 20 (minimum 939 tirages retenus au lieu de 999) ; jeu S1, échantillon indépendant (7785 courbes intérieures au lieu de 8000). Les taux et leurs erreurs sont calculés sur les effectifs obtenus.

### T3 -- bande conditionnelle, courbes du régime intérieur (Q1, critère K1)

Marge fixée avant la mesure : [8 ; 12] %.

| Jeu | Graphique | k* | Taux | Erreur MC | IC 95 % | Min. des graines | Max. des graines | K1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | QQ-plot | 6 à 7 | 9,12 | 0,39 | [8,30 ; 9,94] | 7,40 | 11,35 | au niveau |
| J2 | Dispersion-niveau | 7 à 8 | 8,62 | 0,41 | [7,77 ; 9,47] | 6,21 | 10,71 | non tranché |
| S2 | QQ-plot | 6 à 7 | 9,33 | 0,37 | [8,56 ; 10,09] | 7,22 | 11,46 | au niveau |
| S2 | Dispersion-niveau | 7 à 8 | 9,62 | 0,36 | [8,87 ; 10,38] | 8,22 | 10,95 | au niveau |
| S1 | QQ-plot | 7 à 8 | 9,71 | 0,36 | [8,96 ; 10,46] | 8,25 | 11,64 | au niveau |
| S1 | Dispersion-niveau | 8 à 10 | 10,07 | 0,36 | [9,31 ; 10,83] | 7,75 | 11,23 | au niveau |

### T4 -- bande inconditionnelle, mêmes courbes (Q2), et écart apparié (Q3, critère K2)

| Jeu | Graphique | k* incond. | Taux | Erreur MC | IC 95 % | Écart incond. - cond. | Erreur MC de l'écart | IC 95 % de l'écart | K2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | QQ-plot | 7 à 8 | 7,90 | 0,35 | [7,17 ; 8,64] | -1,21 | 0,34 | [-1,92 ; -0,50] | sort moins souvent |
| J2 | Dispersion-niveau | 7 à 8 | 4,80 | 0,25 | [4,28 ; 5,32] | -3,82 | 0,34 | [-4,52 ; -3,12] | sort moins souvent |
| S2 | QQ-plot | 7 à 8 | 8,74 | 0,41 | [7,88 ; 9,61] | -0,58 | 0,40 | [-1,42 ; 0,25] | écart non établi |
| S2 | Dispersion-niveau | 7 à 8 | 5,45 | 0,28 | [4,86 ; 6,03] | -4,18 | 0,31 | [-4,83 ; -3,53] | sort moins souvent |
| S1 | QQ-plot | 7 à 8 | 10,28 | 0,39 | [9,46 ; 11,10] | 0,57 | 0,35 | [-0,15 ; 1,29] | écart non établi |
| S1 | Dispersion-niveau | 8 à 10 | 4,98 | 0,26 | [4,45 ; 5,52] | -5,08 | 0,30 | [-5,70 ; -4,46] | sort moins souvent |

### T5 -- désaccord des deux bandes, courbes du régime intérieur (Q4, sans critère)

| Jeu | Graphique | Quantité | Taux | Erreur MC | IC 95 % | Min. des graines | Max. des graines |
| --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | QQ-plot | conditionnelle seule | 3,22 | 0,22 | [2,76 ; 3,68] | 2,23 | 4,71 |
| J2 | QQ-plot | inconditionnelle seule | 2,01 | 0,22 | [1,54 ; 2,47] | 0,92 | 5,20 |
| J2 | QQ-plot | les deux | 5,90 | 0,32 | [5,23 ; 6,56] | 3,94 | 7,71 |
| J2 | QQ-plot | l'une ou l'autre | 11,12 | 0,40 | [10,29 ; 11,96] | 9,65 | 12,94 |
| J2 | Dispersion-niveau | conditionnelle seule | 4,25 | 0,30 | [3,62 ; 4,88] | 2,08 | 5,83 |
| J2 | Dispersion-niveau | inconditionnelle seule | 0,43 | 0,08 | [0,26 ; 0,61] | 0,00 | 1,34 |
| J2 | Dispersion-niveau | les deux | 4,37 | 0,23 | [3,88 ; 4,86] | 3,39 | 5,08 |
| J2 | Dispersion-niveau | l'une ou l'autre | 9,05 | 0,40 | [8,22 ; 9,88] | 6,81 | 11,46 |
| S2 | QQ-plot | conditionnelle seule | 3,18 | 0,21 | [2,75 ; 3,62] | 2,08 | 4,15 |
| S2 | QQ-plot | inconditionnelle seule | 2,60 | 0,29 | [2,00 ; 3,19] | 0,74 | 4,92 |
| S2 | QQ-plot | les deux | 6,14 | 0,30 | [5,52 ; 6,77] | 4,47 | 7,69 |
| S2 | QQ-plot | l'une ou l'autre | 11,92 | 0,43 | [11,03 ; 12,82] | 9,39 | 14,26 |
| S2 | Dispersion-niveau | conditionnelle seule | 4,71 | 0,29 | [4,09 ; 5,32] | 3,11 | 6,78 |
| S2 | Dispersion-niveau | inconditionnelle seule | 0,53 | 0,08 | [0,36 ; 0,69] | 0,00 | 1,15 |
| S2 | Dispersion-niveau | les deux | 4,92 | 0,25 | [4,38 ; 5,45] | 4,03 | 6,40 |
| S2 | Dispersion-niveau | l'une ou l'autre | 10,15 | 0,37 | [9,37 ; 10,94] | 8,43 | 11,92 |
| S1 | QQ-plot | conditionnelle seule | 3,33 | 0,23 | [2,86 ; 3,81] | 2,52 | 4,78 |
| S1 | QQ-plot | inconditionnelle seule | 3,90 | 0,27 | [3,34 ; 4,46] | 2,21 | 6,28 |
| S1 | QQ-plot | les deux | 6,38 | 0,28 | [5,79 ; 6,97] | 5,09 | 7,40 |
| S1 | QQ-plot | l'une ou l'autre | 13,61 | 0,45 | [12,66 ; 14,56] | 11,48 | 16,16 |
| S1 | Dispersion-niveau | conditionnelle seule | 5,69 | 0,27 | [5,14 ; 6,25] | 3,25 | 6,45 |
| S1 | Dispersion-niveau | inconditionnelle seule | 0,61 | 0,10 | [0,40 ; 0,83] | 0,00 | 1,52 |
| S1 | Dispersion-niveau | les deux | 4,37 | 0,23 | [3,89 ; 4,85] | 3,56 | 4,95 |
| S1 | Dispersion-niveau | l'une ou l'autre | 10,68 | 0,37 | [9,90 ; 11,46] | 8,30 | 11,78 |

### T6 -- descriptif (Q5 et Q6, sans critère)

| Jeu | Graphique | Quantité | Taux | Erreur MC | IC 95 % | Min. des graines | Max. des graines |
| --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | QQ-plot | inconditionnelle, toutes les courbes | 9,22 | 0,37 | [8,44 ; 9,99] | 7,58 | 11,61 |
| J2 | QQ-plot | inconditionnelle, courbes au bord | 9,82 | 0,42 | [8,93 ; 10,70] | 8,00 | 12,31 |
| J2 | QQ-plot | ponctuelle conditionnelle, régime intérieur | 50,20 | 0,63 | [48,88 ; 51,52] | 47,52 | 53,50 |
| J2 | Dispersion-niveau | inconditionnelle, toutes les courbes | 9,59 | 0,39 | [8,78 ; 10,40] | 7,84 | 11,72 |
| J2 | Dispersion-niveau | inconditionnelle, courbes au bord | 11,24 | 0,47 | [10,26 ; 12,23] | 9,18 | 13,90 |
| J2 | Dispersion-niveau | ponctuelle conditionnelle, régime intérieur | 44,61 | 0,65 | [43,26 ; 45,97] | 41,44 | 47,94 |
| S2 | QQ-plot | inconditionnelle, toutes les courbes | 9,34 | 0,38 | [8,54 ; 10,15] | 6,81 | 11,30 |
| S2 | QQ-plot | inconditionnelle, courbes au bord | 9,57 | 0,41 | [8,71 ; 10,44] | 7,16 | 11,17 |
| S2 | QQ-plot | ponctuelle conditionnelle, régime intérieur | 51,44 | 0,60 | [50,18 ; 52,70] | 49,06 | 53,85 |
| S2 | Dispersion-niveau | inconditionnelle, toutes les courbes | 8,87 | 0,34 | [8,16 ; 9,57] | 7,46 | 10,47 |
| S2 | Dispersion-niveau | inconditionnelle, courbes au bord | 9,96 | 0,39 | [9,14 ; 10,79] | 8,31 | 11,61 |
| S2 | Dispersion-niveau | ponctuelle conditionnelle, régime intérieur | 45,91 | 0,59 | [44,68 ; 47,14] | 43,94 | 48,29 |
| S1 | QQ-plot | inconditionnelle, toutes les courbes | 10,07 | 0,40 | [9,23 ; 10,91] | 7,70 | 11,90 |
| S1 | QQ-plot | inconditionnelle, courbes au bord | 9,91 | 0,41 | [9,06 ; 10,76] | 7,54 | 11,75 |
| S1 | QQ-plot | ponctuelle conditionnelle, régime intérieur | 48,90 | 0,64 | [47,56 ; 50,24] | 46,28 | 51,71 |
| S1 | Dispersion-niveau | inconditionnelle, toutes les courbes | 9,65 | 0,35 | [8,92 ; 10,38] | 7,40 | 11,09 |
| S1 | Dispersion-niveau | inconditionnelle, courbes au bord | 9,89 | 0,36 | [9,14 ; 10,64] | 7,62 | 11,35 |
| S1 | Dispersion-niveau | ponctuelle conditionnelle, régime intérieur | 41,08 | 0,61 | [39,81 ; 42,35] | 37,66 | 43,80 |

### T7 -- cas négatif de la mesure : bande conditionnelle, toutes les courbes (Q7)

La mesure doit voir cet écart : « hors niveau » attendu dans les six cellules (contrôle 6).

| Jeu | Graphique | Taux | Erreur MC | IC 95 % | Min. des graines | Max. des graines | Classe |
| --- | --- | --- | --- | --- | --- | --- | --- |
| J2 | QQ-plot | 18,24 | 0,55 | [17,09 ; 19,38] | 15,55 | 22,15 | hors niveau |
| J2 | Dispersion-niveau | 21,28 | 0,63 | [19,97 ; 22,59] | 17,12 | 24,27 | hors niveau |
| S2 | QQ-plot | 17,56 | 0,54 | [16,42 ; 18,70] | 15,10 | 20,80 | hors niveau |
| S2 | Dispersion-niveau | 22,68 | 0,58 | [21,45 ; 23,90] | 19,73 | 26,25 | hors niveau |
| S1 | QQ-plot | 21,44 | 0,57 | [20,23 ; 22,64] | 18,65 | 25,02 | hors niveau |
| S1 | Dispersion-niveau | 29,27 | 0,72 | [27,75 ; 30,79] | 23,33 | 32,45 | hors niveau |

### T8 -- contrôles bloquants

| Contrôle | Portée | Résultat |
| --- | --- | --- |
| (1) md5 du moteur et du code identiques au début et à la fin | 5 fichiers | OK |
| (2) enveloppes de premium_interieur recalculées = référence | 102 feuilles, 0 écart | OK |
| (3) compte (4.17) des courbes recalculées = taux du moteur | 240 bandes | OK |
| (4) V3b, k* défini, au moins 500 tirages retenus ; au moins 4000 courbes intérieures ; 20 graines | 60 bootstraps et 3 échantillons indépendants ; minimum 939 tirages retenus | OK |
| (5) graines distinctes ; aucune ligne z* commune | 3 jeux | OK |
| (6) Q7 hors niveau dans les six cellules | six cellules | OK |
