# Tableau avant / après — référence `premium_ii6` (issue #48)

- Date : 2026-11-28
- Plateforme : R version 4.3.1 (2023-06-16), Linux
- Commande : `Rscript tests/regenerer_et_rendre_compte.R premium --attendu '^tests\[\[(3[1-9]|[45][0-9])\]\]' --attendu '^bootstrap\$(stats_obs|p_mc|err_mc|B_effectif|granularite_stat|motif_mc|p_min_mc|stats_boot)' reserve1 --attendu '^tests\[\[(3[1-9]|[45][0-9])\]\]' --attendu '^bootstrap\$(stats_obs|p_mc|err_mc|B_effectif|granularite_stat|motif_mc|p_min_mc|stats_boot)' premium_ii6 --attendu '^tests\[\[(3[1-9]|[45][0-9])\]\]' --attendu '^bootstrap\$(stats_obs|p_mc|err_mc|B_effectif|granularite_stat|motif_mc… (871 car.)`
- Motifs attendus : `^tests\[\[(3[1-9]|[45][0-9])\]\]`, `^bootstrap\$(stats_obs|p_mc|err_mc|B_effectif|granularite_stat|motif_mc|p_min_mc|stats_boot)`
- Exécution à plusieurs cas (M33) : `premium`, `reserve1`, `premium_ii6`, `premium_net`, `premium_interieur`, chacun avec ses motifs ; tout ou rien ; batteries relancées une seule fois, après le dernier cas
- Comparateur : `comparer_objets()` (tests/outils_tests.R), seuil 0 pour lister, seuil 1e-06 pour juger ; `INSTABLES` non neutralisé

**Synthèse** : 57022 feuille(s) dans l'ancienne référence, 58055 dans le résultat recalculé ; 1309 non strictement identique(s) (dont 1309 en écart au seuil 1e-06, 1033 ajoutée(s), 0 supprimée(s)), toutes désignées par les motifs attendus ; 56746 feuille(s) identique(s) au bit près ; écart numérique maximal 4.439e+01 (relatif, `tests[[53]]$stat`).

**Avertissement** : motif `^tests\[\[(3[1-9]|[45][0-9])\]\]` : 303 feuilles désignées (seuil d'avertissement 50) ; vérifier qu'il n'est pas trop large.
**Avertissement** : motif `^bootstrap\$(stats_obs|p_mc|err_mc|B_effectif|granularite_stat|motif_mc|p_min_mc|stats_boot)` : 1006 feuilles désignées (seuil d'avertissement 50) ; vérifier qu'il n'est pas trop large.

Nœuds de structure modifiés (type ou attributs) : `tests[[35]]$estim`, `tests[[36]]$estim`, `tests[[42]]$estim`, `tests[[43]]$estim`, `bootstrap$stats_obs`, `bootstrap$p_mc`, `bootstrap$err_mc`, `bootstrap$B_effectif`, `bootstrap$granularite_stat`, `bootstrap$motif_mc`, `bootstrap$p_min_mc`, `bootstrap$stats_boot`, `tests[[54]]`, `tests[[54]]$famille`, `tests[[54]]$test`, `tests[[54]]$reference`, `tests[[54]]$type`, `tests[[54]]$base`, `tests[[54]]$variante`, `tests[[54]]$H0`, `tests[[54]]$H1`, `tests[[54]]$stat_nom`, `tests[[54]]$stat`, `tests[[54]]$loi`, `tests[[54]]$estim_nom`, `tests[[54]]$estim`, `tests[[54]]$p_exacte`, `tests[[54]]$p_asymptotique`, `tests[[54]]$p_mc`, `tests[[54]]$err_mc`, `tests[[54]]$p_retenue`, `tests[[54]]$nature_p`, `tests[[54]]$verdict`, `tests[[54]]$detail`, `tests[[54]]$sens`, `tests[[54]]$p_min`, `tests[[54]]$fonction`, `tests[[54]]$inoperant`, `tests[[54]]$p_min_mc`, `tests[[54]]$mc_nom`, `bootstrap$stats_obs$Bartels`

| Feuille | Avant | Après | Écart | Mesure |
|---|---|---|---|---|
| `tests[[54]]$famille` | (absente) | LC. Lecture conjointe de la batterie (toutes familles) |  | ajoutée (absente avant) |
| `tests[[54]]$test` | (absente) | p globale (minP, lecture conjointe de la batterie) |  | ajoutée (absente avant) |
| `tests[[54]]$reference` | (absente) | Westfall & Young (1993), minP en une etape ; Ge, Dudoit & S… (144 car.) |  | ajoutée (absente avant) |
| `tests[[54]]$type` | (absente) | diagnostic |  | ajoutée (absente avant) |
| `tests[[54]]$base` | (absente) | commun |  | ajoutée (absente avant) |
| `tests[[54]]$variante` | (absente) | principale |  | ajoutée (absente avant) |
| `tests[[54]]$H0` | (absente) | toutes les hypotheses nulles des tests de toutes les famill… (89 car.) |  | ajoutée (absente avant) |
| `tests[[54]]$H1` | (absente) | au moins une est fausse |  | ajoutée (absente avant) |
| `tests[[54]]$stat_nom` | (absente) | plus petite p Monte-Carlo de la batterie |  | ajoutée (absente avant) |
| `tests[[54]]$stat` | (absente) | 0.018 |  | ajoutée (absente avant) |
| `tests[[54]]$loi` | (absente) | minimum des p Monte-Carlo -> Monte-Carlo (memes replication… (83 car.) |  | ajoutée (absente avant) |
| `tests[[54]]$estim_nom` | (absente) | nombre de tests |  | ajoutée (absente avant) |
| `tests[[54]]$estim` | (absente) | 18 |  | ajoutée (absente avant) |
| `tests[[54]]$p_exacte` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$p_asymptotique` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$p_mc` | (absente) | 0.136 |  | ajoutée (absente avant) |
| `tests[[54]]$err_mc` | (absente) | 0.01084535023 |  | ajoutée (absente avant) |
| `tests[[54]]$p_retenue` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$nature_p` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$verdict` | (absente) | INFO |  | ajoutée (absente avant) |
| `tests[[54]]$detail` | (absente) | Diagnostic sans verdict : une p globale faible signale qu'a… (385 car.) |  | ajoutée (absente avant) |
| `tests[[54]]$sens` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$p_min` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$fonction` | (absente) | engine_p_famille |  | ajoutée (absente avant) |
| `tests[[54]]$inoperant` | (absente) | FALSE |  | ajoutée (absente avant) |
| `tests[[54]]$p_min_mc` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `tests[[54]]$mc_nom` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `bootstrap$stats_obs$Bartels` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$p_mc["Bartels"]` | (absente) | 0.49 |  | ajoutée (absente avant) |
| `bootstrap$err_mc["Bartels"]` | (absente) | 0.02721471368 |  | ajoutée (absente avant) |
| `bootstrap$B_effectif["Bartels"]` | (absente) | 999 |  | ajoutée (absente avant) |
| `bootstrap$granularite_stat["Bartels"]` | (absente) | 0.002 |  | ajoutée (absente avant) |
| `bootstrap$motif_mc["Bartels"]` | (absente) | \<NA\> |  | ajoutée (absente avant) |
| `bootstrap$p_min_mc["Bartels"]` | (absente) | 0.002 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30970]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30971]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30972]` | (absente) | 1 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30973]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30974]` | (absente) | 3.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30975]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30976]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30977]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30978]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30979]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30980]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30981]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30982]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30983]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30984]` | (absente) | 2.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30985]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30986]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30987]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30988]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30989]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30990]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30991]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30992]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30993]` | (absente) | 0.5714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30994]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30995]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30996]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30997]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30998]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[30999]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31000]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31001]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31002]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31003]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31004]` | (absente) | 1.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31005]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31006]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31007]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31008]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31009]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31010]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31011]` | (absente) | 0.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31012]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31013]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31014]` | (absente) | 2.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31015]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31016]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31017]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31018]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31019]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31020]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31021]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31022]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31023]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31024]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31025]` | (absente) | 3.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31026]` | (absente) | 3.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31027]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31028]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31029]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31030]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31031]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31032]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31033]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31034]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31035]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31036]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31037]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31038]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31039]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31040]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31041]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31042]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31043]` | (absente) | 1.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31044]` | (absente) | 0.6904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31045]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31046]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31047]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31048]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31049]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31050]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31051]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31052]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31053]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31054]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31055]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31056]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31057]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31058]` | (absente) | 0.6904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31059]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31060]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31061]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31062]` | (absente) | 0.5714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31063]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31064]` | (absente) | 0.7619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31065]` | (absente) | 3.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31066]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31067]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31068]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31069]` | (absente) | 3.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31070]` | (absente) | 3.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31071]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31072]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31073]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31074]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31075]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31076]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31077]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31078]` | (absente) | 2.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31079]` | (absente) | 2.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31080]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31081]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31082]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31083]` | (absente) | 3.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31084]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31085]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31086]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31087]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31088]` | (absente) | 2.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31089]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31090]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31091]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31092]` | (absente) | 3.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31093]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31094]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31095]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31096]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31097]` | (absente) | 3.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31098]` | (absente) | 0.9761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31099]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31100]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31101]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31102]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31103]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31104]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31105]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31106]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31107]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31108]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31109]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31110]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31111]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31112]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31113]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31114]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31115]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31116]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31117]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31118]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31119]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31120]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31121]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31122]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31123]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31124]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31125]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31126]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31127]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31128]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31129]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31130]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31131]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31132]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31133]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31134]` | (absente) | 2.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31135]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31136]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31137]` | (absente) | 1.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31138]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31139]` | (absente) | 3.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31140]` | (absente) | 0.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31141]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31142]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31143]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31144]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31145]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31146]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31147]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31148]` | (absente) | 2.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31149]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31150]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31151]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31152]` | (absente) | 3.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31153]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31154]` | (absente) | 3.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31155]` | (absente) | 2.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31156]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31157]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31158]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31159]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31160]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31161]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31162]` | (absente) | 0.5238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31163]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31164]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31165]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31166]` | (absente) | 0.9523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31167]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31168]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31169]` | (absente) | 3.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31170]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31171]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31172]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31173]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31174]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31175]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31176]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31177]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31178]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31179]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31180]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31181]` | (absente) | 0.7380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31182]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31183]` | (absente) | 2.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31184]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31185]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31186]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31187]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31188]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31189]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31190]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31191]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31192]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31193]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31194]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31195]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31196]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31197]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31198]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31199]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31200]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31201]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31202]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31203]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31204]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31205]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31206]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31207]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31208]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31209]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31210]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31211]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31212]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31213]` | (absente) | 2.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31214]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31215]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31216]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31217]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31218]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31219]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31220]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31221]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31222]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31223]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31224]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31225]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31226]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31227]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31228]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31229]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31230]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31231]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31232]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31233]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31234]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31235]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31236]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31237]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31238]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31239]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31240]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31241]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31242]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31243]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31244]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31245]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31246]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31247]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31248]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31249]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31250]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31251]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31252]` | (absente) | 2.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31253]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31254]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31255]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31256]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31257]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31258]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31259]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31260]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31261]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31262]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31263]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31264]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31265]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31266]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31267]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31268]` | (absente) | 3.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31269]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31270]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31271]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31272]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31273]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31274]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31275]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31276]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31277]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31278]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31279]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31280]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31281]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31282]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31283]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31284]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31285]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31286]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31287]` | (absente) | 0.7380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31288]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31289]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31290]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31291]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31292]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31293]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31294]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31295]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31296]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31297]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31298]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31299]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31300]` | (absente) | 3.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31301]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31302]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31303]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31304]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31305]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31306]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31307]` | (absente) | 1.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31308]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31309]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31310]` | (absente) | 0.9761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31311]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31312]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31313]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31314]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31315]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31316]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31317]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31318]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31319]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31320]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31321]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31322]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31323]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31324]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31325]` | (absente) | 2.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31326]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31327]` | (absente) | 3.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31328]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31329]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31330]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31331]` | (absente) | 2.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31332]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31333]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31334]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31335]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31336]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31337]` | (absente) | 0.7857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31338]` | (absente) | 2.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31339]` | (absente) | 1 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31340]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31341]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31342]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31343]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31344]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31345]` | (absente) | 3.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31346]` | (absente) | 2.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31347]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31348]` | (absente) | 0.8095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31349]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31350]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31351]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31352]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31353]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31354]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31355]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31356]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31357]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31358]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31359]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31360]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31361]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31362]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31363]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31364]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31365]` | (absente) | 1.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31366]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31367]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31368]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31369]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31370]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31371]` | (absente) | 3.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31372]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31373]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31374]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31375]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31376]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31377]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31378]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31379]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31380]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31381]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31382]` | (absente) | 0.7380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31383]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31384]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31385]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31386]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31387]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31388]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31389]` | (absente) | 1.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31390]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31391]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31392]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31393]` | (absente) | 1.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31394]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31395]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31396]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31397]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31398]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31399]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31400]` | (absente) | 0.9761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31401]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31402]` | (absente) | 0.8333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31403]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31404]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31405]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31406]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31407]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31408]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31409]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31410]` | (absente) | 1.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31411]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31412]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31413]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31414]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31415]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31416]` | (absente) | 1.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31417]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31418]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31419]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31420]` | (absente) | 3.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31421]` | (absente) | 1.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31422]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31423]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31424]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31425]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31426]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31427]` | (absente) | 3.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31428]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31429]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31430]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31431]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31432]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31433]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31434]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31435]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31436]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31437]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31438]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31439]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31440]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31441]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31442]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31443]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31444]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31445]` | (absente) | 3 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31446]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31447]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31448]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31449]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31450]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31451]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31452]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31453]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31454]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31455]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31456]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31457]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31458]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31459]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31460]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31461]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31462]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31463]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31464]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31465]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31466]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31467]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31468]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31469]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31470]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31471]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31472]` | (absente) | 3.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31473]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31474]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31475]` | (absente) | 0.9523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31476]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31477]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31478]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31479]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31480]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31481]` | (absente) | 3.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31482]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31483]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31484]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31485]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31486]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31487]` | (absente) | 3.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31488]` | (absente) | 0.7857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31489]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31490]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31491]` | (absente) | 0.6904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31492]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31493]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31494]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31495]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31496]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31497]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31498]` | (absente) | 3.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31499]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31500]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31501]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31502]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31503]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31504]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31505]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31506]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31507]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31508]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31509]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31510]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31511]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31512]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31513]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31514]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31515]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31516]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31517]` | (absente) | 1.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31518]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31519]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31520]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31521]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31522]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31523]` | (absente) | 0.9523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31524]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31525]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31526]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31527]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31528]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31529]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31530]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31531]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31532]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31533]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31534]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31535]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31536]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31537]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31538]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31539]` | (absente) | 3.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31540]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31541]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31542]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31543]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31544]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31545]` | (absente) | 2.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31546]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31547]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31548]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31549]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31550]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31551]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31552]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31553]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31554]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31555]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31556]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31557]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31558]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31559]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31560]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31561]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31562]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31563]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31564]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31565]` | (absente) | 3.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31566]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31567]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31568]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31569]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31570]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31571]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31572]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31573]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31574]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31575]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31576]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31577]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31578]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31579]` | (absente) | 1.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31580]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31581]` | (absente) | 1 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31582]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31583]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31584]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31585]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31586]` | (absente) | 0.4523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31587]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31588]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31589]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31590]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31591]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31592]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31593]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31594]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31595]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31596]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31597]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31598]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31599]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31600]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31601]` | (absente) | 0.8095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31602]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31603]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31604]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31605]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31606]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31607]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31608]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31609]` | (absente) | 2.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31610]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31611]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31612]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31613]` | (absente) | 1.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31614]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31615]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31616]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31617]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31618]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31619]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31620]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31621]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31622]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31623]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31624]` | (absente) | 3.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31625]` | (absente) | 2.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31626]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31627]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31628]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31629]` | (absente) | 0.8571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31630]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31631]` | (absente) | 1.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31632]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31633]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31634]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31635]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31636]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31637]` | (absente) | 3.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31638]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31639]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31640]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31641]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31642]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31643]` | (absente) | 3.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31644]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31645]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31646]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31647]` | (absente) | 2.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31648]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31649]` | (absente) | 0.9761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31650]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31651]` | (absente) | 2.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31652]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31653]` | (absente) | 0.9523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31654]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31655]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31656]` | (absente) | 3.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31657]` | (absente) | 1.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31658]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31659]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31660]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31661]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31662]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31663]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31664]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31665]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31666]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31667]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31668]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31669]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31670]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31671]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31672]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31673]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31674]` | (absente) | 3.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31675]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31676]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31677]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31678]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31679]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31680]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31681]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31682]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31683]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31684]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31685]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31686]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31687]` | (absente) | 0.7142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31688]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31689]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31690]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31691]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31692]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31693]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31694]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31695]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31696]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31697]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31698]` | (absente) | 1.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31699]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31700]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31701]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31702]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31703]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31704]` | (absente) | 2.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31705]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31706]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31707]` | (absente) | 0.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31708]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31709]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31710]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31711]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31712]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31713]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31714]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31715]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31716]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31717]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31718]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31719]` | (absente) | 3.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31720]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31721]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31722]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31723]` | (absente) | 3.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31724]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31725]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31726]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31727]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31728]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31729]` | (absente) | 1.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31730]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31731]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31732]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31733]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31734]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31735]` | (absente) | 3.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31736]` | (absente) | 0.5238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31737]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31738]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31739]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31740]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31741]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31742]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31743]` | (absente) | 3.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31744]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31745]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31746]` | (absente) | 2.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31747]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31748]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31749]` | (absente) | 1.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31750]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31751]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31752]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31753]` | (absente) | 3.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31754]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31755]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31756]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31757]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31758]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31759]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31760]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31761]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31762]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31763]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31764]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31765]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31766]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31767]` | (absente) | 1 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31768]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31769]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31770]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31771]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31772]` | (absente) | 2.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31773]` | (absente) | 1.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31774]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31775]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31776]` | (absente) | 1.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31777]` | (absente) | 1.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31778]` | (absente) | 2.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31779]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31780]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31781]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31782]` | (absente) | 2.619047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31783]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31784]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31785]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31786]` | (absente) | 2.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31787]` | (absente) | 2.428571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31788]` | (absente) | 2 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31789]` | (absente) | 3.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31790]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31791]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31792]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31793]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31794]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31795]` | (absente) | 1.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31796]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31797]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31798]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31799]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31800]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31801]` | (absente) | 1.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31802]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31803]` | (absente) | 3 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31804]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31805]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31806]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31807]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31808]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31809]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31810]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31811]` | (absente) | 1.666666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31812]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31813]` | (absente) | 1.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31814]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31815]` | (absente) | 2.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31816]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31817]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31818]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31819]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31820]` | (absente) | 0.8571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31821]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31822]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31823]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31824]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31825]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31826]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31827]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31828]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31829]` | (absente) | 2.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31830]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31831]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31832]` | (absente) | 1.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31833]` | (absente) | 2.761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31834]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31835]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31836]` | (absente) | 1.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31837]` | (absente) | 2.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31838]` | (absente) | 1.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31839]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31840]` | (absente) | 1.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31841]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31842]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31843]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31844]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31845]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31846]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31847]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31848]` | (absente) | 3.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31849]` | (absente) | 1.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31850]` | (absente) | 2.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31851]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31852]` | (absente) | 3.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31853]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31854]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31855]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31856]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31857]` | (absente) | 2.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31858]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31859]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31860]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31861]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31862]` | (absente) | 2.095238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31863]` | (absente) | 1.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31864]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31865]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31866]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31867]` | (absente) | 3.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31868]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31869]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31870]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31871]` | (absente) | 1.714285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31872]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31873]` | (absente) | 1.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31874]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31875]` | (absente) | 1.976190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31876]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31877]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31878]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31879]` | (absente) | 2.166666667 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31880]` | (absente) | 3.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31881]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31882]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31883]` | (absente) | 1.023809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31884]` | (absente) | 0.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31885]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31886]` | (absente) | 2.285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31887]` | (absente) | 2.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31888]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31889]` | (absente) | 2.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31890]` | (absente) | 1.333333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31891]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31892]` | (absente) | 1.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31893]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31894]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31895]` | (absente) | 2.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31896]` | (absente) | 0.9761904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31897]` | (absente) | 2.142857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31898]` | (absente) | 2.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31899]` | (absente) | 3.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31900]` | (absente) | 2.523809524 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31901]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31902]` | (absente) | 1.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31903]` | (absente) | 1.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31904]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31905]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31906]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31907]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31908]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31909]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31910]` | (absente) | 2.047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31911]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31912]` | (absente) | 2.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31913]` | (absente) | 3.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31914]` | (absente) | 3.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31915]` | (absente) | 1.071428571 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31916]` | (absente) | 0.7380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31917]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31918]` | (absente) | 2.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31919]` | (absente) | 0.9047619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31920]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31921]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31922]` | (absente) | 1.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31923]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31924]` | (absente) | 2.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31925]` | (absente) | 2.547619048 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31926]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31927]` | (absente) | 0.6904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31928]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31929]` | (absente) | 1.380952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31930]` | (absente) | 0.9285714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31931]` | (absente) | 2.904761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31932]` | (absente) | 0.880952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31933]` | (absente) | 1.404761905 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31934]` | (absente) | 3.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31935]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31936]` | (absente) | 1.952380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31937]` | (absente) | 1.69047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31938]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31939]` | (absente) | 2.238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31940]` | (absente) | 1.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31941]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31942]` | (absente) | 1.80952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31943]` | (absente) | 1.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31944]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31945]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31946]` | (absente) | 1.261904762 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31947]` | (absente) | 1.833333333 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31948]` | (absente) | 3.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31949]` | (absente) | 1.785714286 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31950]` | (absente) | 2.5 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31951]` | (absente) | 1.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31952]` | (absente) | 0.5238095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31953]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31954]` | (absente) | 2.642857143 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31955]` | (absente) | 1.928571429 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31956]` | (absente) | 1.857142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31957]` | (absente) | 1.119047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31958]` | (absente) | 1.595238095 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31959]` | (absente) | 1.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31960]` | (absente) | 2.452380952 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31961]` | (absente) | 2.476190476 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31962]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31963]` | (absente) | 2.30952381 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31964]` | (absente) | 2.19047619 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31965]` | (absente) | 2.357142857 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31966]` | (absente) | 1.738095238 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31967]` | (absente) | 2.214285714 |  | ajoutée (absente avant) |
| `bootstrap$stats_boot[31968]` | (absente) | 2.571428571 |  | ajoutée (absente avant) |
| `tests[[31]]$test` | Centrage des residus standardises | Test de Bartels (rangs de von Neumann) |  | non numerique |
| `tests[[31]]$reference` | Diagnostic de centrage | Bartels (1982), JASA 77 |  | non numerique |
| `tests[[31]]$type` | diagnostic | test |  | non numerique |
| `tests[[31]]$base` | commun | z |  | non numerique |
| `tests[[31]]$H0` | \<NA\> | l'ordre chronologique des rangs des residus est aleatoire |  | non numerique |
| `tests[[31]]$H1` | \<NA\> | tendance ou autocorrelation positive (RVN petit) ou alterna… (74 car.) |  | non numerique |
| `tests[[31]]$stat_nom` | \<NA\> | RVN |  | non numerique |
| `tests[[31]]$stat` | \<NA\> | 1.5 |  | non fini |
| `tests[[31]]$loi` | \<NA\> | loi de permutation EXACTE de RVN (enumeration des T! ordres) |  | non numerique |
| `tests[[31]]$estim_nom` | moyenne(z) | \<NA\> |  | non numerique |
| `tests[[31]]$estim` | 1.526556659e-16 | \<NA\> |  | non fini |
| `tests[[31]]$p_exacte` | \<NA\> | 0.4703373016 |  | non fini |
| `tests[[31]]$p_mc` | \<NA\> | 0.49 |  | non fini |
| `tests[[31]]$err_mc` | \<NA\> | 0.02721471368 |  | non fini |
| `tests[[31]]$p_retenue` | \<NA\> | 0.4703373016 |  | non fini |
| `tests[[31]]$nature_p` | \<NA\> | exacte |  | non numerique |
| `tests[[31]]$verdict` | INFO | OK |  | non numerique |
| `tests[[31]]$detail` | Grandeur rivee par l'estimation, aucune p-value retenue : a… (298 car.) | delta estime a la borne 1 : pi_t constant rend les residus … (468 car.) |  | non numerique |
| `tests[[31]]$sens` | \<NA\> | ne pas rejeter |  | non numerique |
| `tests[[31]]$p_min` | \<NA\> | 9.920634921e-05 |  | non fini |
| `tests[[31]]$fonction` | usp_tests | stat_bartels |  | non numerique |
| `tests[[31]]$mc_nom` | \<NA\> | Bartels |  | non numerique |
| `tests[[32]]$test` | Variance unitaire des residus standardises | Centrage des residus standardises |  | non numerique |
| `tests[[32]]$reference` | Diagnostic d'echelle | Diagnostic de centrage |  | non numerique |
| `tests[[32]]$estim_nom` | var(z) | moyenne(z) |  | non numerique |
| `tests[[32]]$estim` | 1.142857136 | 1.526556659e-16 | 1.000e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[32]]$detail` | … : a pi_t constant, un ecart de var(z) a T/(T-1) signale une… (280 car., 1re différence au car. 76) | … : a pi_t constant, moyenne(z) = 0 par construction et la va… (298 car., 1re différence au car. 76) |  | non numerique |
| `tests[[33]]$famille` | F. Stabilite, ruptures et points aberrants | E. H4 - independance et validite du MV (annexe XVII B(2)(g)… (64 car.) |  | non numerique |
| `tests[[33]]$test` | Rupture de niveau (sup-F) | Variance unitaire des residus standardises |  | non numerique |
| `tests[[33]]$reference` | Quandt (1960) / Chow (1960) ; Andrews (1993) | Diagnostic d'echelle |  | non numerique |
| `tests[[33]]$type` | test | diagnostic |  | non numerique |
| `tests[[33]]$base` | z | commun |  | non numerique |
| `tests[[33]]$H0` | E[z_t] constant (absence de rupture) | \<NA\> |  | non numerique |
| `tests[[33]]$H1` | rupture de niveau a une date inconnue | \<NA\> |  | non numerique |
| `tests[[33]]$stat_nom` | supF | \<NA\> |  | non numerique |
| `tests[[33]]$stat` | 0.8409913882 | \<NA\> |  | non fini |
| `tests[[33]]$loi` | supremum de processus (Andrews) -> Monte-Carlo | \<NA\> |  | non numerique |
| `tests[[33]]$estim_nom` | \<NA\> | var(z) |  | non numerique |
| `tests[[33]]$estim` | \<NA\> | 1.142857136 |  | non fini |
| `tests[[33]]$p_mc` | 0.84 | \<NA\> |  | non fini |
| `tests[[33]]$err_mc` | 0.0115989023 | \<NA\> |  | non fini |
| `tests[[33]]$p_retenue` | 0.84 | \<NA\> |  | non fini |
| `tests[[33]]$nature_p` | Monte-Carlo (bootstrap parametrique) | \<NA\> |  | non numerique |
| `tests[[33]]$verdict` | OK | INFO |  | non numerique |
| `tests[[33]]$detail` | Un ECHEC ou une ALERTE signale une rupture de niveau des re… (210 car.) | Grandeur rivee par l'estimation, aucune p-value retenue : a… (280 car.) |  | non numerique |
| `tests[[33]]$sens` | ne pas rejeter | \<NA\> |  | non numerique |
| `tests[[33]]$fonction` | stat_supF | usp_tests |  | non numerique |
| `tests[[33]]$mc_nom` | supF | \<NA\> |  | non numerique |
| `tests[[34]]$test` | Stabilite cumulee (OLS-CUSUM) | Rupture de niveau (sup-F) |  | non numerique |
| `tests[[34]]$reference` | Brown, Durbin & Evans (1975), JRSS B 37 | Quandt (1960) / Chow (1960) ; Andrews (1993) |  | non numerique |
| `tests[[34]]$H0` | constance des parametres sur la periode | E[z_t] constant (absence de rupture) |  | non numerique |
| `tests[[34]]$H1` | niveau non constant (derive ou rupture) | rupture de niveau a une date inconnue |  | non numerique |
| `tests[[34]]$stat_nom` | CUSUM | supF |  | non numerique |
| `tests[[34]]$stat` | 0.4952563367 | 0.8409913882 | 6.981e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[34]]$loi` | sup \|pont brownien\| ; formule de Kolmogorov asymptotique | supremum de processus (Andrews) -> Monte-Carlo |  | non numerique |
| `tests[[34]]$p_asymptotique` | 0.9668982664 | \<NA\> |  | non fini |
| `tests[[34]]$p_mc` | 0.817 | 0.84 | 2.815e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[34]]$err_mc` | 0.0122335874 | 0.0115989023 | 5.188e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[34]]$p_retenue` | 0.817 | 0.84 | 2.815e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[34]]$detail` | Un ECHEC ou une ALERTE signale un niveau non constant des r… (211 car.) | Un ECHEC ou une ALERTE signale une rupture de niveau des re… (210 car.) |  | non numerique |
| `tests[[34]]$fonction` | stat_cusum | stat_supF |  | non numerique |
| `tests[[34]]$mc_nom` | CUSUM | supF |  | non numerique |
| `tests[[35]]$test` | Valeur aberrante isolee (Grubbs) | Stabilite cumulee (OLS-CUSUM) |  | non numerique |
| `tests[[35]]$reference` | Grubbs (1950, 1969), Technometrics 11 | Brown, Durbin & Evans (1975), JRSS B 37 |  | non numerique |
| `tests[[35]]$H0` | aucune valeur aberrante (echantillon normal homogene) | constance des parametres sur la periode |  | non numerique |
| `tests[[35]]$H1` | exactement une valeur aberrante | niveau non constant (derive ou rupture) |  | non numerique |
| `tests[[35]]$stat_nom` | G | CUSUM |  | non numerique |
| `tests[[35]]$stat` | 1.428866544 | 0.4952563367 | 6.534e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[35]]$loi` | Student + borne de Bonferroni, exacte sous i.i.d. normal po… (119 car.) | sup \|pont brownien\| ; formule de Kolmogorov asymptotique |  | non numerique |
| `tests[[35]]$estim_nom` | rang de l'obs. extreme | \<NA\> |  | non numerique |
| `tests[[35]]$estim` | 6 | \<NA\> |  | non numerique |
| `tests[[35]]$p_asymptotique` | 1 | 0.9668982664 | 3.310e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[35]]$p_mc` | 0.861 | 0.817 | 5.110e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[35]]$err_mc` | 0.01094526376 | 0.0122335874 | 1.177e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[35]]$p_retenue` | 0.861 | 0.817 | 5.110e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[35]]$detail` | Un ECHEC ou une ALERTE signale une annee aberrante dans les… (255 car.) | Un ECHEC ou une ALERTE signale un niveau non constant des r… (211 car.) |  | non numerique |
| `tests[[35]]$fonction` | test_grubbs | stat_cusum |  | non numerique |
| `tests[[35]]$mc_nom` | Grubbs | CUSUM |  | non numerique |
| `tests[[36]]$test` | Valeurs aberrantes multiples (ESD generalise) | Valeur aberrante isolee (Grubbs) |  | non numerique |
| `tests[[36]]$reference` | Rosner (1983), Technometrics 25 | Grubbs (1950, 1969), Technometrics 11 |  | non numerique |
| `tests[[36]]$type` | diagnostic | test |  | non numerique |
| `tests[[36]]$base` | commun | z |  | non numerique |
| `tests[[36]]$H0` | aucune valeur aberrante | aucune valeur aberrante (echantillon normal homogene) |  | non numerique |
| `tests[[36]]$H1` | il existe i <= k valeurs aberrantes | exactement une valeur aberrante |  | non numerique |
| `tests[[36]]$stat_nom` | \<NA\> | G |  | non numerique |
| `tests[[36]]$stat` | \<NA\> | 1.428866544 |  | non fini |
| `tests[[36]]$loi` | \<NA\> | Student + borne de Bonferroni, exacte sous i.i.d. normal po… (119 car.) |  | non numerique |
| `tests[[36]]$estim_nom` | nb de valeurs aberrantes | rang de l'obs. extreme |  | non numerique |
| `tests[[36]]$estim` | 0 | 6 |  | non numerique |
| `tests[[36]]$p_asymptotique` | \<NA\> | 1 |  | non fini |
| `tests[[36]]$p_mc` | \<NA\> | 0.861 |  | non fini |
| `tests[[36]]$err_mc` | \<NA\> | 0.01094526376 |  | non fini |
| `tests[[36]]$p_retenue` | \<NA\> | 0.861 |  | non fini |
| `tests[[36]]$nature_p` | \<NA\> | Monte-Carlo (bootstrap parametrique) |  | non numerique |
| `tests[[36]]$verdict` | INFO | OK |  | non numerique |
| `tests[[36]]$detail` | Repere de valeurs aberrantes multiples (ESD de Rosner, alph… (336 car.) | Un ECHEC ou une ALERTE signale une annee aberrante dans les… (255 car.) |  | non numerique |
| `tests[[36]]$sens` | \<NA\> | ne pas rejeter |  | non numerique |
| `tests[[36]]$fonction` | test_rosner | test_grubbs |  | non numerique |
| `tests[[36]]$mc_nom` | \<NA\> | Grubbs |  | non numerique |
| `tests[[37]]$test` | Points influents (distance de Cook) | Valeurs aberrantes multiples (ESD generalise) |  | non numerique |
| `tests[[37]]$reference` | Cook (1977), Technometrics 19 | Rosner (1983), Technometrics 25 |  | non numerique |
| `tests[[37]]$H0` | \<NA\> | aucune valeur aberrante |  | non numerique |
| `tests[[37]]$H1` | \<NA\> | il existe i <= k valeurs aberrantes |  | non numerique |
| `tests[[37]]$estim_nom` | max D_t | nb de valeurs aberrantes |  | non numerique |
| `tests[[37]]$estim` | 0.5544958043 | 0 | 1.000e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[37]]$detail` | Repere conventionnel 4/T = 0.500, 1 annee(s) au-dessus : an… (209 car.) | Repere de valeurs aberrantes multiples (ESD de Rosner, alph… (336 car.) |  | non numerique |
| `tests[[37]]$fonction` | usp_tests | test_rosner |  | non numerique |
| `tests[[38]]$famille` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)… (64 car.) | F. Stabilite, ruptures et points aberrants |  | non numerique |
| `tests[[38]]$test` | Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts | Points influents (distance de Cook) |  | non numerique |
| `tests[[38]]$reference` | Durbin & Watson (1950, 1951) | Cook (1977), Technometrics 19 |  | non numerique |
| `tests[[38]]$base` | r | commun |  | non numerique |
| `tests[[38]]$H0` | absence d'autocorrelation d'ordre 1 du ratio S/P | \<NA\> |  | non numerique |
| `tests[[38]]$H1` | autocorrelation du ratio S/P | \<NA\> |  | non numerique |
| `tests[[38]]$stat_nom` | DW | \<NA\> |  | non numerique |
| `tests[[38]]$stat` | 1.630331702 | \<NA\> |  | non fini |
| `tests[[38]]$loi` | loi classique INDICATIVE (ratios heteroscedastiques) -> Mon… (67 car.) | \<NA\> |  | non numerique |
| `tests[[38]]$estim_nom` | \<NA\> | max D_t |  | non numerique |
| `tests[[38]]$estim` | \<NA\> | 0.5544958043 |  | non fini |
| `tests[[38]]$p_mc` | 0.566 | \<NA\> |  | non fini |
| `tests[[38]]$err_mc` | 0.02850362181 | \<NA\> |  | non fini |
| `tests[[38]]$detail` | CONTROLE SANS OBJET ICI : pi_t constant, aucun artefact de … (265 car.) | Repere conventionnel 4/T = 0.500, 1 annee(s) au-dessus : an… (209 car.) |  | non numerique |
| `tests[[38]]$fonction` | stat_dw | usp_tests |  | non numerique |
| `tests[[38]]$mc_nom` | DWr | \<NA\> |  | non numerique |
| `tests[[39]]$test` | Test des suites sur ratios bruts | Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts |  | non numerique |
| `tests[[39]]$reference` | Wald & Wolfowitz (1940) | Durbin & Watson (1950, 1951) |  | non numerique |
| `tests[[39]]$H0` | arrangement aleatoire des signes du ratio centre | absence d'autocorrelation d'ordre 1 du ratio S/P |  | non numerique |
| `tests[[39]]$H1` | arrangement non aleatoire | autocorrelation du ratio S/P |  | non numerique |
| `tests[[39]]$stat_nom` | Z | DW |  | non numerique |
| `tests[[39]]$stat` | -0.7637626158 | 1.630331702 | 3.135e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[39]]$loi` | loi combinatoire EXACTE de R (pi_t constant : r_t i.i.d., s… (90 car.) | loi classique INDICATIVE (ratios heteroscedastiques) -> Mon… (67 car.) |  | non numerique |
| `tests[[39]]$p_exacte` | 0.7428571429 | \<NA\> |  | non fini |
| `tests[[39]]$p_mc` | 0.768 | 0.566 | 2.630e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[39]]$err_mc` | 0.03077536552 | 0.02850362181 | 7.382e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[39]]$detail` | CONTROLE SANS OBJET ICI : pi_t constant, statistique et p e… (266 car.) | CONTROLE SANS OBJET ICI : pi_t constant, aucun artefact de … (265 car.) |  | non numerique |
| `tests[[39]]$p_min` | 0.05714285714 | \<NA\> |  | non fini |
| `tests[[39]]$fonction` | test_runs | stat_dw |  | non numerique |
| `tests[[39]]$mc_nom` | Runsr | DWr |  | non numerique |
| `tests[[40]]$famille` | F. Stabilite, ruptures et points aberrants | E. H4 - independance et validite du MV (annexe XVII B(2)(g)… (64 car.) |  | non numerique |
| `tests[[40]]$test` | Rupture de niveau (sup-F) sur ratios bruts | Test des suites sur ratios bruts |  | non numerique |
| `tests[[40]]$reference` | Quandt (1960) / Chow (1960) ; Andrews (1993) | Wald & Wolfowitz (1940) |  | non numerique |
| `tests[[40]]$H0` | niveau du ratio S/P constant | arrangement aleatoire des signes du ratio centre |  | non numerique |
| `tests[[40]]$H1` | rupture de niveau du ratio S/P | arrangement non aleatoire |  | non numerique |
| `tests[[40]]$stat_nom` | supF | Z |  | non numerique |
| `tests[[40]]$stat` | 0.5593525834 | -0.7637626158 | 2.365e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[40]]$loi` | supremum de processus -> Monte-Carlo | loi combinatoire EXACTE de R (pi_t constant : r_t i.i.d., s… (90 car.) |  | non numerique |
| `tests[[40]]$p_exacte` | \<NA\> | 0.7428571429 |  | non fini |
| `tests[[40]]$p_mc` | 0.931 | 0.768 | 1.751e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[40]]$err_mc` | 0.00801893405 | 0.03077536552 | 2.838e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[40]]$detail` | CONTROLE SANS OBJET ICI : pi_t constant, aucun artefact de … (249 car.) | CONTROLE SANS OBJET ICI : pi_t constant, statistique et p e… (266 car.) |  | non numerique |
| `tests[[40]]$p_min` | \<NA\> | 0.05714285714 |  | non fini |
| `tests[[40]]$fonction` | stat_supF | test_runs |  | non numerique |
| `tests[[40]]$mc_nom` | supFr | Runsr |  | non numerique |
| `tests[[41]]$test` | Stabilite cumulee (OLS-CUSUM) sur ratios bruts | Rupture de niveau (sup-F) sur ratios bruts |  | non numerique |
| `tests[[41]]$reference` | Brown, Durbin & Evans (1975), JRSS B 37 | Quandt (1960) / Chow (1960) ; Andrews (1993) |  | non numerique |
| `tests[[41]]$H0` | constance du niveau du ratio S/P | niveau du ratio S/P constant |  | non numerique |
| `tests[[41]]$H1` | niveau du ratio S/P non constant (derive ou rupture) | rupture de niveau du ratio S/P |  | non numerique |
| `tests[[41]]$stat_nom` | CUSUM | supF |  | non numerique |
| `tests[[41]]$stat` | 0.5325170683 | 0.5593525834 | 5.039e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[41]]$loi` | sup \|pont brownien\| -> Monte-Carlo | supremum de processus -> Monte-Carlo |  | non numerique |
| `tests[[41]]$p_mc` | 0.756 | 0.931 | 2.315e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[41]]$err_mc` | 0.01358854844 | 0.00801893405 | 4.099e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[41]]$detail` | …retenue : la ligne "Stabilite cumulee (OLS-CUSUM)" fait foi. (253 car., 1re différence au car. 214) | …retenue : la ligne "Rupture de niveau (sup-F)" fait foi. (249 car., 1re différence au car. 214) |  | non numerique |
| `tests[[41]]$fonction` | stat_cusum | stat_supF |  | non numerique |
| `tests[[41]]$mc_nom` | CUSUMr | supFr |  | non numerique |
| `tests[[42]]$test` | Valeur aberrante isolee (Grubbs) sur ratios bruts | Stabilite cumulee (OLS-CUSUM) sur ratios bruts |  | non numerique |
| `tests[[42]]$reference` | Grubbs (1950, 1969), Technometrics 11 | Brown, Durbin & Evans (1975), JRSS B 37 |  | non numerique |
| `tests[[42]]$H0` | aucun ratio S/P aberrant | constance du niveau du ratio S/P |  | non numerique |
| `tests[[42]]$H1` | exactement un ratio aberrant | niveau du ratio S/P non constant (derive ou rupture) |  | non numerique |
| `tests[[42]]$stat_nom` | G | CUSUM |  | non numerique |
| `tests[[42]]$stat` | 1.50618572 | 0.5325170683 | 6.464e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[42]]$loi` | loi classique INDICATIVE (ratios heteroscedastiques) -> Mon… (67 car.) | sup \|pont brownien\| -> Monte-Carlo |  | non numerique |
| `tests[[42]]$estim_nom` | rang du ratio extreme | \<NA\> |  | non numerique |
| `tests[[42]]$estim` | 8 | \<NA\> |  | non numerique |
| `tests[[42]]$p_mc` | 0.777 | 0.756 | 2.703e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[42]]$err_mc` | 0.01316983084 | 0.01358854844 | 3.179e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[42]]$detail` | …retenue : la ligne "Valeur aberrante isolee (Grubbs)" fait f… (256 car., 1re différence au car. 214) | …retenue : la ligne "Stabilite cumulee (OLS-CUSUM)" fait foi. (253 car., 1re différence au car. 214) |  | non numerique |
| `tests[[42]]$fonction` | test_grubbs | stat_cusum |  | non numerique |
| `tests[[42]]$mc_nom` | Grubbsr | CUSUMr |  | non numerique |
| `tests[[43]]$test` | Leviers (hat values) | Valeur aberrante isolee (Grubbs) sur ratios bruts |  | non numerique |
| `tests[[43]]$reference` | Hoaglin & Welsch (1978), Amer. Statist. 32 | Grubbs (1950, 1969), Technometrics 11 |  | non numerique |
| `tests[[43]]$base` | commun | r |  | non numerique |
| `tests[[43]]$H0` | \<NA\> | aucun ratio S/P aberrant |  | non numerique |
| `tests[[43]]$H1` | \<NA\> | exactement un ratio aberrant |  | non numerique |
| `tests[[43]]$stat_nom` | \<NA\> | G |  | non numerique |
| `tests[[43]]$stat` | \<NA\> | 1.50618572 |  | non fini |
| `tests[[43]]$loi` | \<NA\> | loi classique INDICATIVE (ratios heteroscedastiques) -> Mon… (67 car.) |  | non numerique |
| `tests[[43]]$estim_nom` | max h_t | rang du ratio extreme |  | non numerique |
| `tests[[43]]$estim` | 0.1595231783 | 8 |  | non numerique |
| `tests[[43]]$p_mc` | \<NA\> | 0.777 |  | non fini |
| `tests[[43]]$err_mc` | \<NA\> | 0.01316983084 |  | non fini |
| `tests[[43]]$detail` | Repere conventionnel 2k/T = 0.250, 0 annee(s) au-dessus : v… (164 car.) | CONTROLE SANS OBJET ICI : pi_t constant, aucun artefact de … (256 car.) |  | non numerique |
| `tests[[43]]$fonction` | usp_tests | test_grubbs |  | non numerique |
| `tests[[43]]$mc_nom` | \<NA\> | Grubbsr |  | non numerique |
| `tests[[44]]$famille` | G. Robustesse de l'estimation | F. Stabilite, ruptures et points aberrants |  | non numerique |
| `tests[[44]]$test` | Sensibilite au retrait d'une annee (jackknife) | Leviers (hat values) |  | non numerique |
| `tests[[44]]$reference` | Quenouille (1949) / Tukey (1958) | Hoaglin & Welsch (1978), Amer. Statist. 32 |  | non numerique |
| `tests[[44]]$estim_nom` | ecart relatif max | max h_t |  | non numerique |
| `tests[[44]]$estim` | 0.07044184148 | 0.1595231783 | 1.265e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[44]]$detail` | Annee la plus influente sur sigma_USP : 8 (sigma_USP en bai… (159 car.) | Repere conventionnel 2k/T = 0.250, 0 annee(s) au-dessus : v… (164 car.) |  | non numerique |
| `tests[[44]]$fonction` | run_engine | usp_tests |  | non numerique |
| `tests[[45]]$test` | Largeur relative de l'IC bootstrap 90% | Sensibilite au retrait d'une annee (jackknife) |  | non numerique |
| `tests[[45]]$reference` | Efron (1979), Ann. Statist. 7 ; Davison et Hinkley (1997), … (78 car.) | Quenouille (1949) / Tukey (1958) |  | non numerique |
| `tests[[45]]$estim_nom` | largeur / sigma_USP | ecart relatif max |  | non numerique |
| `tests[[45]]$estim` | 0.416284835 | 0.07044184148 | 8.308e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[45]]$detail` | Incertitude d'estimation du parametre retenu (percentile a … (331 car.) | Annee la plus influente sur sigma_USP : 8 (sigma_USP en bai… (159 car.) |  | non numerique |
| `tests[[46]]$test` | Largeur relative de l'IC bootstrap 90% (delta fixe a delta … (66 car.) | Largeur relative de l'IC bootstrap 90% |  | non numerique |
| `tests[[46]]$reference` | Efron (1979), Ann. Statist. 7 ; Andrews (2000), Econometric… (63 car.) | Efron (1979), Ann. Statist. 7 ; Davison et Hinkley (1997), … (78 car.) |  | non numerique |
| `tests[[46]]$estim` | 0.4172967822 | 0.416284835 | 2.425e-03 | relatif, au-delà du seuil 1e-06 |
| `tests[[46]]$detail` | Incertitude conditionnelle a delta fixe a delta estime (res… (379 car.) | Incertitude d'estimation du parametre retenu (percentile a … (331 car.) |  | non numerique |
| `tests[[47]]$test` | Rapport de vraisemblance : delta = 0 (variance lineaire en … (66 car.) | Largeur relative de l'IC bootstrap 90% (delta fixe a delta … (66 car.) |  | non numerique |
| `tests[[47]]$reference` | Chernoff (1954) ; Self & Liang (1987), JASA 82 ; Davison & … (82 car.) | Efron (1979), Ann. Statist. 7 ; Andrews (2000), Econometric… (63 car.) |  | non numerique |
| `tests[[47]]$H0` | delta = 0 (variance proportionnelle au volume) | \<NA\> |  | non numerique |
| `tests[[47]]$H1` | delta > 0 | \<NA\> |  | non numerique |
| `tests[[47]]$stat_nom` | LR(0) | \<NA\> |  | non numerique |
| `tests[[47]]$stat` | 0.5511529275 | \<NA\> |  | non fini |
| `tests[[47]]$loi` | sous H0 : loi simulee par bootstrap parametrique restreint … (172 car.) | \<NA\> |  | non numerique |
| `tests[[47]]$estim_nom` | sigma(delta0, gamma~) | largeur / sigma_USP |  | non numerique |
| `tests[[47]]$estim` | 0.1087529529 | 0.4172967822 | 2.837e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[47]]$p_asymptotique` | 0.2289234955 | \<NA\> |  | non fini |
| `tests[[47]]$p_mc` | 0.034 | \<NA\> |  | non fini |
| `tests[[47]]$err_mc` | 0.00573383614 | \<NA\> |  | non fini |
| `tests[[47]]$detail` | Aucun verdict : le LR dit si les donnees distinguent la bor… (308 car.) | Incertitude conditionnelle a delta fixe a delta estime (res… (379 car.) |  | non numerique |
| `tests[[47]]$fonction` | usp_lr_delta | run_engine |  | non numerique |
| `tests[[48]]$test` | Rapport de vraisemblance : delta = 1 (variance quadratique … (69 car.) | Rapport de vraisemblance : delta = 0 (variance lineaire en … (66 car.) |  | non numerique |
| `tests[[48]]$H0` | delta = 1 (variance proportionnelle au carre du volume) | delta = 0 (variance proportionnelle au volume) |  | non numerique |
| `tests[[48]]$H1` | delta < 1 | delta > 0 |  | non numerique |
| `tests[[48]]$stat_nom` | LR(1) | LR(0) |  | non numerique |
| `tests[[48]]$stat` | 0 | 0.5511529275 | 5.512e-01 | absolu, au-delà du seuil 1e-06 |
| `tests[[48]]$estim` | 0.1053104858 | 0.1087529529 | 3.269e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[48]]$p_asymptotique` | 1 | 0.2289234955 | 7.711e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[48]]$p_mc` | 1 | 0.034 | 9.660e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[48]]$err_mc` | 0 | 0.00573383614 | 5.734e-03 | absolu, au-delà du seuil 1e-06 |
| `tests[[48]]$detail` | …e : moins compatible, ici SOLUTION AU BORD delta = 1 : LR = … (366 car., 1re différence au car. 162) | …e : moins compatible), non si le modele est adequat. A lire … (308 car., 1re différence au car. 162) |  | non numerique |
| `tests[[49]]$famille` | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i… (61 car.) | G. Robustesse de l'estimation |  | non numerique |
| `tests[[49]]$test` | p de famille (minP, lecture conjointe) | Rapport de vraisemblance : delta = 1 (variance quadratique … (69 car.) |  | non numerique |
| `tests[[49]]$reference` | Westfall & Young (1993), minP en une etape ; Ge, Dudoit & S… (144 car.) | Chernoff (1954) ; Self & Liang (1987), JASA 82 ; Davison & … (82 car.) |  | non numerique |
| `tests[[49]]$H0` | toutes les hypotheses nulles des tests de la famille sont v… (80 car.) | delta = 1 (variance proportionnelle au carre du volume) |  | non numerique |
| `tests[[49]]$H1` | au moins une est fausse | delta < 1 |  | non numerique |
| `tests[[49]]$stat_nom` | plus petite p Monte-Carlo de la famille | LR(1) |  | non numerique |
| `tests[[49]]$stat` | 0.758 | 0 | 1.000e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[49]]$loi` | minimum des p Monte-Carlo -> Monte-Carlo (memes replication… (83 car.) | sous H0 : loi simulee par bootstrap parametrique restreint … (172 car.) |  | non numerique |
| `tests[[49]]$estim_nom` | nombre de tests de la famille | sigma(delta0, gamma~) |  | non numerique |
| `tests[[49]]$estim` | 4 | 0.1053104858 | 9.737e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[49]]$p_asymptotique` | \<NA\> | 1 |  | non fini |
| `tests[[49]]$p_mc` | 0.95 | 1 | 5.263e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[49]]$err_mc` | 0.006895472975 | 0 | 1.000e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[49]]$detail` | Diagnostic sans verdict : une p de famille faible signale q… (361 car.) | Aucun verdict : le LR dit si les donnees distinguent la bor… (366 car.) |  | non numerique |
| `tests[[49]]$fonction` | engine_p_famille | usp_lr_delta |  | non numerique |
| `tests[[50]]$famille` | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i… (61 car.) |  | non numerique |
| `tests[[50]]$stat` | 0.269 | 0.758 | 1.818e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[50]]$estim` | 6 | 4 | 3.333e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[50]]$p_mc` | 0.438 | 0.95 | 1.169e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[50]]$err_mc` | 0.01569721002 | 0.006895472975 | 5.607e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[50]]$detail` | …le (cles mc_nom) : [SW, SF, AD, Lillie, JB, DAgo], voir auss… (359 car., 1re différence au car. 265) | …le (cles mc_nom) : [Intercept, RESET, SpearVol, MK], voir au… (361 car., 1re différence au car. 265) |  | non numerique |
| `tests[[51]]$famille` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)… (64 car.) | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) |  | non numerique |
| `tests[[51]]$stat` | 0.188 | 0.269 | 4.309e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[51]]$estim` | 3 | 6 | 1.000e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[51]]$p_mc` | 0.316 | 0.438 | 3.861e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[51]]$err_mc` | 0.01470919306 | 0.01569721002 | 6.717e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[51]]$detail` | …le (cles mc_nom) : [DW, LB2, Runs], voir aussi "p globale (m… (344 car., 1re différence au car. 265) | …le (cles mc_nom) : [SW, SF, AD, Lillie, JB, DAgo], voir auss… (359 car., 1re différence au car. 265) |  | non numerique |
| `tests[[52]]$famille` | F. Stabilite, ruptures et points aberrants | E. H4 - independance et validite du MV (annexe XVII B(2)(g)… (64 car.) |  | non numerique |
| `tests[[52]]$stat` | 0.817 | 0.188 | 7.699e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$estim` | 3 | 4 | 3.333e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$p_mc` | 0.961 | 0.35 | 6.358e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$err_mc` | 0.006125072776 | 0.01509065034 | 1.464e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$detail` | …le (cles mc_nom) : [supF, CUSUM, Grubbs], voir aussi "p glob… (350 car., 1re différence au car. 265) | …le (cles mc_nom) : [DW, LB2, Runs, Bartels], voir aussi "p g… (353 car., 1re différence au car. 265) |  | non numerique |
| `tests[[53]]$famille` | LC. Lecture conjointe de la batterie (toutes familles) | F. Stabilite, ruptures et points aberrants |  | non numerique |
| `tests[[53]]$test` | p globale (minP, lecture conjointe de la batterie) | p de famille (minP, lecture conjointe) |  | non numerique |
| `tests[[53]]$H0` | toutes les hypotheses nulles des tests de toutes les famill… (89 car.) | toutes les hypotheses nulles des tests de la famille sont v… (80 car.) |  | non numerique |
| `tests[[53]]$stat_nom` | plus petite p Monte-Carlo de la batterie | plus petite p Monte-Carlo de la famille |  | non numerique |
| `tests[[53]]$stat` | 0.018 | 0.817 | 4.439e+01 | relatif, au-delà du seuil 1e-06 |
| `tests[[53]]$estim_nom` | nombre de tests | nombre de tests de la famille |  | non numerique |
| `tests[[53]]$estim` | 17 | 3 | 8.235e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[53]]$p_mc` | 0.131 | 0.961 | 6.336e+00 | relatif, au-delà du seuil 1e-06 |
| `tests[[53]]$err_mc` | 0.01067487484 | 0.006125072776 | 4.262e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[53]]$detail` | Diagnostic sans verdict : une p globale faible signale qu'a… (385 car.) | Diagnostic sans verdict : une p de famille faible signale q… (350 car.) |  | non numerique |

## Batteries

- `Rscript tests/test_reproductibilite.R` : code de sortie 0
  - `premium     sigma_USP = 0.1114524114  (19 s)`
  - `CONFORME : 58055 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve1    sigma_USP = 0.1073524114  (17 s)`
  - `CONFORME : 58054 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2    sigma_USP = 0.0497764613  (28 s)`
  - `CONFORME : 18746 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_ii6 sigma_USP = 0.1483524114  (17 s)`
  - `CONFORME : 58055 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_net sigma_USP = 0.1032524114  (17 s)`
  - `CONFORME : 58055 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_interieur sigma_USP = 0.0871308679  (30 s)`
  - `CONFORME : 58055 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2_trapeze sigma_USP = 0.0475797067  (26 s)`
  - `CONFORME : 18573 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `OK : reproductibilite et non-regression verifiees pour 7 cas.`
- `Rscript tests/test_unitaires.R` : code de sortie 0
  - `TOTAL : 4459 assertions, 4459 ok, 0 echec(s), 0 echec(s) attendu(s) (defauts connus), 0 succes inattendu(s)`
  - `OK`
