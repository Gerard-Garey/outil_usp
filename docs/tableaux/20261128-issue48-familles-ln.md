## Mesure #48 (Q-S10-5 (a)), protocole de #379 : puissance à T = 8 des lignes Bartels, suites et Durbin-Watson, des p de famille et de la p globale (avec et sans Bartels), méthode lognormale

Statut : **constat de simulation sous plan** (alternatives du volet B sur le modèle ajusté aux jeux J1 et J2, hors modèle réglementaire), pour la procédure du moteur à B fini ; rien n'est transposé à d'autres jeux, géométries ou alternatives. Les p de famille restent plug-in et non exactes.

### T0 — provenance

| Grandeur | Valeur |
| --- | --- |
| Protocole | avis d'actuary docs/revues/20261127-s9-mesures/actuary-protocoles-etape-1.md, par. 5 ; décision Q-S9-1 (a) ; compléments de #48 : avis d'actuary docs/revues/20261128-s10-bartels-enveloppes/actuary-etape-5-validation-protocole.md, par. 2.3 |
| Compléments de #48 (par réplication, aucun tirage) | lignes principales DW, LB2, Runs, Bartels, DWr, Runsr : p retenue, nature, verdict, inoperant ; δ̂* ; p de E. et LC sans Bartels (p_famille_sans()) ; référence idéalisée Bartels, Runs, DW sur ε'_b ; tailles exactes de Bartels à T = 8 : 0,09613 et 0,04702 (α = 0,10 et 0,05) |
| Procédure par réplication | run_engine() complet : méthode premium, segment 1 de l'annexe II, données brutes, α = 0,10, theta_equiv = 0,10, B = 999 ; lignes de lecture conjointe de usp_tests() (engine_p_famille()) |
| Points | N (nulle) ; A (AR(1), ρ = 0,5) ; T (tendance, D = 2) ; R (rupture, t₀ = 4, Δ = 2) |
| Réplications par (jeu, point) | 300 (b = 1..300) ; tranches de 10 |
| Graines | matrice e du volet B : 20260931 (ligne b = 8 tirages consécutifs, commune aux points) ; bootstrap de la réplication b : 20260831 + 1000 b (commune aux points ; flux V3b du moteur + DECALAGE_GRAINE_FLUX_REGIME = 539169) ; aucune graine nouvelle |
| Générateur | Mersenne-Twister, Inversion, Rejection |
| Commit du calcul | 89177c73e7b76dcd94149504756c6d2b22557aca |
| Arbre propre et code du dépôt | oui |
| Plateforme de calcul (R, système, machine, BLAS, LAPACK) | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; Linux, x86_64 ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 ; LAPACK : /usr/lib/x86_64-linux-gnu/lapack/liblapack.so.3.12.0 (version 3.12.0) |
| Empreintes md5 du code exécuté | R/engine.R af45a87656e54e5e225cedfd7db3ee11 ; tests/outils_tests.R chargé (dépôt) cd6f78dd811f125f1755acc55e1fd228 ; script exécuté (dépôt) c20fa15fe74bdcb2f8b7e36e94b05f4e |
| Empreinte sans commentaires de R/engine.R (#231) | f8cf860b428452e5ebfa653cc9897cb2 |
| J1 : modèle ajusté (usp_ajuster()) | J1 : tests/donnees/donnees_ln.csv (jeu des cas de référence) ; δ̂ = 1 ; γ̂ = -1.93433 ; β̂ = 0.728685 ; σ̂ = 0.10531 ; π̂ constant : TRUE |
| J2 : modèle ajusté (usp_ajuster()) | J2 : xi, yi de tests/unitaires/test_controles_numeriques.R (δ estimé intérieur) ; δ̂ = 0.663991 ; γ̂ = -2.31999 ; β̂ = 0.701657 ; σ̂ = 0.0689553 ; π̂ constant : FALSE |
| Dossier de travail | issue48-ln-travail-B999 (hors du dépôt) : 240 tranche(s), dont 40 calculée(s) par cette exécution |
| Durée | cette exécution : 1188 s d'horloge, 4 processus ; somme des durées des réplications : 27947 s ; des contrôles de la chaîne : 985 s |
| Tableau brut | 2400 ligne(s) de données, md5 1f7769abcf4d7a85f636767b844f7472 |

### F1 — J1 : p de famille et p globale (ligne du moteur), U_f, comparaison au point N

| Point | Famille | α | n (ligne présente) | ligne L / T-3b / absente (hors n) | rejets p_f < α | π̂ | IC 95 % (C-P) | U_f = 1 | Û | IC 95 % (C-P) | π̂ − π̂(N) | Û − Û(N) | P(U_f = 1, p_f ≥ α) | paires (b, ligne présente en N et au point) | McNemar n01 / n10 | McNemar bilatéral (contre N) | McNemar unilatéral π < π(N) | classe (par. 4.5) | signal PM-3 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | B. | 0,10 | 300 | 300 / 0 / 0 | 37 | 0,123 | [0,088 ; 0,166] | 64 | 0,213 | [0,168 ; 0,264] | — | — | 0,090 | — | — | — | — | niveau (référence) | — |
| N (nulle) | B. | 0,05 | 300 | 300 / 0 / 0 | 17 | 0,057 | [0,033 ; 0,089] | 37 | 0,123 | [0,088 ; 0,166] | — | — | 0,067 | — | — | — | — | niveau (référence) | — |
| N (nulle) | D. | 0,10 | 300 | 300 / 0 / 0 | 33 | 0,110 | [0,077 ; 0,151] | 57 | 0,190 | [0,147 ; 0,239] | — | — | 0,080 | — | — | — | — | niveau (référence) | — |
| N (nulle) | D. | 0,05 | 300 | 300 / 0 / 0 | 12 | 0,040 | [0,021 ; 0,069] | 32 | 0,107 | [0,074 ; 0,147] | — | — | 0,067 | — | — | — | — | niveau (référence) | — |
| N (nulle) | E. | 0,10 | 300 | 300 / 0 / 0 | 31 | 0,103 | [0,071 ; 0,143] | 64 | 0,213 | [0,168 ; 0,264] | — | — | 0,110 | — | — | — | — | niveau (référence) | — |
| N (nulle) | E. | 0,05 | 300 | 300 / 0 / 0 | 17 | 0,057 | [0,033 ; 0,089] | 32 | 0,107 | [0,074 ; 0,147] | — | — | 0,050 | — | — | — | — | niveau (référence) | — |
| N (nulle) | F. | 0,10 | 300 | 300 / 0 / 0 | 38 | 0,127 | [0,091 ; 0,170] | 78 | 0,260 | [0,211 ; 0,314] | — | — | 0,133 | — | — | — | — | niveau (référence) | — |
| N (nulle) | F. | 0,05 | 300 | 300 / 0 / 0 | 18 | 0,060 | [0,036 ; 0,093] | 45 | 0,150 | [0,112 ; 0,196] | — | — | 0,090 | — | — | — | — | niveau (référence) | — |
| N (nulle) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 34 | 0,113 | [0,080 ; 0,155] | 168 | 0,560 | [0,502 ; 0,617] | — | — | 0,447 | — | — | — | — | niveau (référence) | — |
| N (nulle) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 18 | 0,060 | [0,036 ; 0,093] | 103 | 0,343 | [0,290 ; 0,400] | — | — | 0,283 | — | — | — | — | niveau (référence) | — |
| A (AR(1), ρ = 0,5) | B. | 0,10 | 300 | 300 / 0 / 0 | 101 | 0,337 | [0,283 ; 0,393] | 130 | 0,433 | [0,376 ; 0,491] | +0,213 | +0,220 | 0,097 | 300 | 68 / 4 | 4,62e-16 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | B. | 0,05 | 300 | 300 / 0 / 0 | 60 | 0,200 | [0,156 ; 0,250] | 100 | 0,333 | [0,280 ; 0,390] | +0,143 | +0,210 | 0,133 | 300 | 45 / 2 | 1,6e-11 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | D. | 0,10 | 300 | 300 / 0 / 0 | 21 | 0,070 | [0,044 ; 0,105] | 45 | 0,150 | [0,112 ; 0,196] | -0,040 | -0,040 | 0,080 | 300 | 14 / 26 | 0,0807 | 0,0403 | non distinguée | **oui** |
| A (AR(1), ρ = 0,5) | D. | 0,05 | 300 | 300 / 0 / 0 | 8 | 0,027 | [0,012 ; 0,052] | 20 | 0,067 | [0,041 ; 0,101] | -0,013 | -0,040 | 0,040 | 300 | 5 / 9 | 0,424 | 0,212 | non distinguée | non |
| A (AR(1), ρ = 0,5) | E. | 0,10 | 300 | 300 / 0 / 0 | 70 | 0,233 | [0,187 ; 0,285] | 124 | 0,413 | [0,357 ; 0,471] | +0,130 | +0,200 | 0,180 | 300 | 54 / 15 | 2,61e-06 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | E. | 0,05 | 300 | 300 / 0 / 0 | 38 | 0,127 | [0,091 ; 0,170] | 70 | 0,233 | [0,187 ; 0,285] | +0,070 | +0,127 | 0,107 | 300 | 30 / 9 | 0,00107 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | F. | 0,10 | 300 | 300 / 0 / 0 | 75 | 0,250 | [0,202 ; 0,303] | 126 | 0,420 | [0,364 ; 0,478] | +0,123 | +0,160 | 0,170 | 300 | 47 / 10 | 7,51e-07 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | F. | 0,05 | 300 | 300 / 0 / 0 | 44 | 0,147 | [0,109 ; 0,192] | 83 | 0,277 | [0,227 ; 0,331] | +0,087 | +0,127 | 0,130 | 300 | 31 / 5 | 1,29e-05 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 72 | 0,240 | [0,193 ; 0,292] | 208 | 0,693 | [0,638 ; 0,745] | +0,127 | +0,133 | 0,453 | 300 | 51 / 13 | 1,88e-06 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 40 | 0,133 | [0,097 ; 0,177] | 143 | 0,477 | [0,419 ; 0,535] | +0,073 | +0,133 | 0,343 | 300 | 31 / 9 | 0,00068 | 1 | faible | non |
| T (tendance, D = 2) | B. | 0,10 | 300 | 300 / 0 / 0 | 113 | 0,377 | [0,322 ; 0,434] | 163 | 0,543 | [0,485 ; 0,601] | +0,253 | +0,330 | 0,167 | 300 | 90 / 14 | 9,24e-15 | 1 | faible | non |
| T (tendance, D = 2) | B. | 0,05 | 300 | 300 / 0 / 0 | 74 | 0,247 | [0,199 ; 0,299] | 110 | 0,367 | [0,312 ; 0,424] | +0,190 | +0,243 | 0,120 | 300 | 62 / 5 | 1,42e-13 | 1 | faible | non |
| T (tendance, D = 2) | D. | 0,10 | 300 | 300 / 0 / 0 | 29 | 0,097 | [0,066 ; 0,136] | 52 | 0,173 | [0,132 ; 0,221] | -0,013 | -0,017 | 0,077 | 300 | 21 / 25 | 0,659 | 0,329 | non distinguée | non |
| T (tendance, D = 2) | D. | 0,05 | 300 | 300 / 0 / 0 | 9 | 0,030 | [0,014 ; 0,056] | 24 | 0,080 | [0,052 ; 0,117] | -0,010 | -0,027 | 0,050 | 300 | 8 / 11 | 0,648 | 0,324 | non distinguée | non |
| T (tendance, D = 2) | E. | 0,10 | 300 | 300 / 0 / 0 | 65 | 0,217 | [0,171 ; 0,268] | 106 | 0,353 | [0,299 ; 0,410] | +0,113 | +0,140 | 0,137 | 300 | 56 / 22 | 0,000149 | 1 | faible | non |
| T (tendance, D = 2) | E. | 0,05 | 300 | 300 / 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 68 | 0,227 | [0,181 ; 0,278] | +0,060 | +0,120 | 0,110 | 300 | 29 / 11 | 0,00643 | 0,999 | faible | non |
| T (tendance, D = 2) | F. | 0,10 | 300 | 300 / 0 / 0 | 84 | 0,280 | [0,230 ; 0,334] | 165 | 0,550 | [0,492 ; 0,607] | +0,153 | +0,290 | 0,270 | 300 | 66 / 20 | 6,67e-07 | 1 | faible | non |
| T (tendance, D = 2) | F. | 0,05 | 300 | 300 / 0 / 0 | 38 | 0,127 | [0,091 ; 0,170] | 106 | 0,353 | [0,299 ; 0,410] | +0,067 | +0,203 | 0,227 | 300 | 30 / 10 | 0,00222 | 1 | faible | non |
| T (tendance, D = 2) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 67 | 0,223 | [0,177 ; 0,275] | 231 | 0,770 | [0,718 ; 0,816] | +0,110 | +0,210 | 0,547 | 300 | 54 / 21 | 0,000176 | 1 | faible | non |
| T (tendance, D = 2) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 38 | 0,127 | [0,091 ; 0,170] | 162 | 0,540 | [0,482 ; 0,597] | +0,067 | +0,197 | 0,413 | 300 | 29 / 9 | 0,00166 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | B. | 0,10 | 300 | 300 / 0 / 0 | 151 | 0,503 | [0,445 ; 0,561] | 198 | 0,660 | [0,603 ; 0,713] | +0,380 | +0,447 | 0,157 | 300 | 128 / 14 | 3,22e-24 | 1 | intermédiaire | non |
| R (rupture, t₀ = 4, Δ = 2) | B. | 0,05 | 300 | 300 / 0 / 0 | 100 | 0,333 | [0,280 ; 0,390] | 148 | 0,493 | [0,435 ; 0,551] | +0,277 | +0,370 | 0,160 | 300 | 88 / 5 | 1,11e-20 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | D. | 0,10 | 300 | 300 / 0 / 0 | 22 | 0,073 | [0,047 ; 0,109] | 47 | 0,157 | [0,117 ; 0,203] | -0,037 | -0,033 | 0,083 | 300 | 18 / 29 | 0,144 | 0,0719 | non distinguée | non |
| R (rupture, t₀ = 4, Δ = 2) | D. | 0,05 | 300 | 300 / 0 / 0 | 9 | 0,030 | [0,014 ; 0,056] | 21 | 0,070 | [0,044 ; 0,105] | -0,010 | -0,037 | 0,040 | 300 | 7 / 10 | 0,629 | 0,315 | non distinguée | non |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,10 | 300 | 300 / 0 / 0 | 95 | 0,317 | [0,264 ; 0,373] | 174 | 0,580 | [0,522 ; 0,636] | +0,213 | +0,367 | 0,263 | 300 | 82 / 18 | 6,15e-11 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,05 | 300 | 300 / 0 / 0 | 66 | 0,220 | [0,174 ; 0,271] | 104 | 0,347 | [0,293 ; 0,403] | +0,163 | +0,240 | 0,127 | 300 | 58 / 9 | 6,81e-10 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | F. | 0,10 | 300 | 300 / 0 / 0 | 156 | 0,520 | [0,462 ; 0,578] | 234 | 0,780 | [0,729 ; 0,826] | +0,393 | +0,520 | 0,260 | 300 | 132 / 14 | 3,02e-25 | 1 | intermédiaire | non |
| R (rupture, t₀ = 4, Δ = 2) | F. | 0,05 | 300 | 300 / 0 / 0 | 97 | 0,323 | [0,271 ; 0,379] | 181 | 0,603 | [0,546 ; 0,659] | +0,263 | +0,453 | 0,280 | 300 | 86 / 7 | 2,08e-18 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 119 | 0,397 | [0,341 ; 0,454] | 252 | 0,840 | [0,794 ; 0,880] | +0,283 | +0,280 | 0,443 | 300 | 98 / 13 | 2,66e-17 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 78 | 0,260 | [0,211 ; 0,314] | 220 | 0,733 | [0,679 ; 0,783] | +0,200 | +0,390 | 0,473 | 300 | 68 / 8 | 5,63e-13 | 1 | faible | non |

n : réplications non écartées du point où la ligne est présente (k ≥ 2 ; convention de T-F1 de #297), une ligne absente (k ≤ 1) étant hors de n et comptée à part. p_f : p de la ligne de lecture conjointe telle que la rend le moteur (engine_p_famille(), champ p_mc) ; une ligne sans p (B effectif de famille < 50, texte T-3b) compte comme un non-rejet. U_f = 1 : au moins un membre de la ligne (mêmes membres, lus par fk_membres(), mêmes réplications) a une p Monte-Carlo < α. U_f n'est pas un test de niveau α : la comparaison se lit en excès sur le niveau (colonnes « − (N) »), comme le prix en puissance du contrôle de l'erreur, non comme un classement (par. 5.3 de l'avis). McNemar exact apparié contre N : les points d'une réplication b partagent la ligne e_b et la graine de bootstrap (nombres aléatoires communs) ; paires = réplications b où la ligne est présente en N et au point ; n01 : le point rejette et N non, n10 : l'inverse ; binomiale exacte de paramètre 1/2 sur n01 + n10 (avis d'actuary de l'étape 5, Q2). Classe (seuils 0,5 : convention déclarée) : non distinguée si McNemar bilatéral ≥ 0,05, sinon faible (borne haute < 0,5), substantielle (borne basse ≥ 0,5) ou intermédiaire. Signal PM-3 : McNemar unilatéral π(s) < π(N) < 0,05, évalué mécaniquement, sans conclure. IC : erreur d'échantillonnage du taux (fonction de R) ; l'erreur Monte-Carlo de chaque p (fonction de B) fait partie de la procédure mesurée.

Familles sans ligne sur ce jeu (k ≤ 1 sur toutes les réplications) : C., G.

### F2 — J1 : réplications, régimes, variante, contrôles

| Point | R | écartées (motifs) | δ̂* au bord 1 / au bord 0 / intérieur | variante V1 / V3b | chaîne : contrôlées / identiques / exclusion boucle / exclusion flux | k de la ligne globale (min – max) | T-3a : p_f < 0,10 et U_f = 0 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | 300 | 0 | 142 / 146 / 12 | 288 / 12 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |
| A (AR(1), ρ = 0,5) | 300 | 0 | 143 / 148 / 9 | 291 / 9 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |
| T (tendance, D = 2) | 300 | 0 | 102 / 183 / 15 | 285 / 15 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |
| R (rupture, t₀ = 4, Δ = 2) | 300 | 0 | 80 / 208 / 12 | 288 / 12 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |

### F3 — J1 : lignes Bartels, suites et Durbin-Watson, taux de rejet sur la p retenue (#48)

| Point | Ligne | α | n (ligne présente) | inopérants / autres sans p retenue (non-rejets) | rejets p < α | taux | IC 95 % (C-P) | rejets/n par nature : exacte ; V1 ; V3b | rejets/n par régime δ̂* : 1 ; 0 ; intérieur | paires contre N | McNemar n01 / n10 (contre N) | McNemar bilatéral (contre N) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | Bartels | 0,10 | 300 | 0 / 0 | 37 | 0,123 | [0,088 ; 0,166] | 18/142 ; 16/146 ; 3/12 | 18/142 ; 16/146 ; 3/12 | — | — | — |
| N (nulle) | Bartels | 0,05 | 300 | 0 / 0 | 12 | 0,040 | [0,021 ; 0,069] | 7/142 ; 5/146 ; 0/12 | 7/142 ; 5/146 ; 0/12 | — | — | — |
| N (nulle) | Suites (z) | 0,10 | 300 | 0 / 0 | 17 | 0,057 | [0,033 ; 0,089] | 11/142 ; 4/146 ; 2/12 | 11/142 ; 4/146 ; 2/12 | — | — | — |
| N (nulle) | Suites (z) | 0,05 | 300 | 0 / 0 | 2 | 0,007 | [0,001 ; 0,024] | 0/142 ; 1/146 ; 1/12 | 0/142 ; 1/146 ; 1/12 | — | — | — |
| N (nulle) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 32 | 0,107 | [0,074 ; 0,147] | 18/142 ; 12/146 ; 2/12 | 18/142 ; 12/146 ; 2/12 | — | — | — |
| N (nulle) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 19 | 0,063 | [0,039 ; 0,097] | 9/142 ; 8/146 ; 2/12 | 9/142 ; 8/146 ; 2/12 | — | — | — |
| A (AR(1), ρ = 0,5) | Bartels | 0,10 | 300 | 0 / 0 | 67 | 0,223 | [0,177 ; 0,275] | 34/143 ; 32/148 ; 1/9 | 34/143 ; 32/148 ; 1/9 | 300 | 44 / 14 | 0,0001 |
| A (AR(1), ρ = 0,5) | Bartels | 0,05 | 300 | 0 / 0 | 42 | 0,140 | [0,103 ; 0,184] | 24/143 ; 17/148 ; 1/9 | 24/143 ; 17/148 ; 1/9 | 300 | 34 / 4 | 6,04e-07 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,10 | 300 | 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 18/143 ; 15/148 ; 2/9 | 18/143 ; 15/148 ; 2/9 | 300 | 25 / 7 | 0,0021 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,05 | 300 | 0 / 0 | 4 | 0,013 | [0,004 ; 0,034] | 0/143 ; 2/148 ; 2/9 | 0/143 ; 2/148 ; 2/9 | 300 | 4 / 2 | 0,687 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 87 | 0,290 | [0,239 ; 0,345] | 45/143 ; 40/148 ; 2/9 | 45/143 ; 40/148 ; 2/9 | 300 | 69 / 14 | 6,8e-10 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 54 | 0,180 | [0,138 ; 0,228] | 31/143 ; 22/148 ; 1/9 | 31/143 ; 22/148 ; 1/9 | 300 | 42 / 7 | 3,62e-07 |
| T (tendance, D = 2) | Bartels | 0,10 | 300 | 0 / 0 | 69 | 0,230 | [0,184 ; 0,282] | 15/102 ; 52/183 ; 2/15 | 15/102 ; 52/183 ; 2/15 | 300 | 56 / 24 | 0,000452 |
| T (tendance, D = 2) | Bartels | 0,05 | 300 | 0 / 0 | 44 | 0,147 | [0,109 ; 0,192] | 10/102 ; 34/183 ; 0/15 | 10/102 ; 34/183 ; 0/15 | 300 | 39 / 7 | 1,83e-06 |
| T (tendance, D = 2) | Suites (z) | 0,10 | 300 | 0 / 0 | 34 | 0,113 | [0,080 ; 0,155] | 7/102 ; 27/183 ; 0/15 | 7/102 ; 27/183 ; 0/15 | 300 | 27 / 10 | 0,00763 |
| T (tendance, D = 2) | Suites (z) | 0,05 | 300 | 0 / 0 | 6 | 0,020 | [0,007 ; 0,043] | 0/102 ; 6/183 ; 0/15 | 0/102 ; 6/183 ; 0/15 | 300 | 5 / 1 | 0,219 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 76 | 0,253 | [0,205 ; 0,307] | 21/102 ; 53/183 ; 2/15 | 21/102 ; 53/183 ; 2/15 | 300 | 66 / 22 | 2,88e-06 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 50 | 0,167 | [0,126 ; 0,214] | 14/102 ; 36/183 ; 0/15 | 14/102 ; 36/183 ; 0/15 | 300 | 43 / 12 | 3,31e-05 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,10 | 300 | 0 / 0 | 99 | 0,330 | [0,277 ; 0,386] | 21/80 ; 76/208 ; 2/12 | 21/80 ; 76/208 ; 2/12 | 300 | 84 / 22 | 1,02e-09 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,05 | 300 | 0 / 0 | 70 | 0,233 | [0,187 ; 0,285] | 16/80 ; 53/208 ; 1/12 | 16/80 ; 53/208 ; 1/12 | 300 | 66 / 8 | 1,81e-12 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,10 | 300 | 0 / 0 | 128 | 0,427 | [0,370 ; 0,485] | 25/80 ; 101/208 ; 2/12 | 25/80 ; 101/208 ; 2/12 | 300 | 118 / 7 | 3,98e-27 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,05 | 300 | 0 / 0 | 21 | 0,070 | [0,044 ; 0,105] | 0/80 ; 19/208 ; 2/12 | 0/80 ; 19/208 ; 2/12 | 300 | 20 / 1 | 2,1e-05 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 114 | 0,380 | [0,325 ; 0,438] | 24/80 ; 88/208 ; 2/12 | 24/80 ; 88/208 ; 2/12 | 300 | 102 / 20 | 1,96e-14 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 75 | 0,250 | [0,202 ; 0,303] | 13/80 ; 61/208 ; 1/12 | 13/80 ; 61/208 ; 1/12 | 300 | 68 / 12 | 1,2e-10 |

n : réplications non écartées du point où la ligne est présente. Rejet : p retenue par le moteur (hiérarchie exacte > Monte-Carlo, champ p_retenue) < α. La règle R1 et le champ inoperant sont évalués à α = 0,10 (passage unique du moteur) ; la lecture à 0,05 porte sur la p retenue de ce passage. Une ligne inopérante (champ inoperant) ou sans p retenue compte comme un non-rejet, décomptée à part. Nature : exacte (p exacte à π̂* constant), V1 (Monte-Carlo, bootstrap paramétrique), V3b (Monte-Carlo conditionnelle au régime intérieur) ; régime : δ̂* de la réplication. McNemar exact apparié contre N : paires = réplications b où la ligne est présente en N et au point (même e_b, même graine de bootstrap) ; n01 : le point rejette et N non. IC : erreur d'échantillonnage du taux (fonction de R) ; l'erreur Monte-Carlo de chaque p (fonction de B) fait partie de la procédure mesurée. Une absence de significativité ne vaut pas équivalence.

### F4 — J1 : Bartels contre suites et contre Durbin-Watson (même réplication, même point)

| Point | α | Comparaison | paires (deux lignes présentes) | rejets Bartels / autre ligne | McNemar n01 / n10 | McNemar bilatéral | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | 0,10 | Bartels contre Suites (z) | 300 | 37 / 17 | 28 / 8 | 0,00119 |  |
| N (nulle) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 37 / 32 | 13 / 8 | 0,383 |  |
| N (nulle) | 0,05 | Bartels contre Suites (z) | 300 | 12 / 2 | 11 / 1 | 0,00635 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 2) |
| N (nulle) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 12 / 19 | 2 / 9 | 0,0654 |  |
| A (AR(1), ρ = 0,5) | 0,10 | Bartels contre Suites (z) | 300 | 67 / 35 | 41 / 9 | 5,61e-06 |  |
| A (AR(1), ρ = 0,5) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 67 / 87 | 15 / 35 | 0,0066 |  |
| A (AR(1), ρ = 0,5) | 0,05 | Bartels contre Suites (z) | 300 | 42 / 4 | 40 / 2 | 4,11e-10 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 4) |
| A (AR(1), ρ = 0,5) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 42 / 54 | 11 / 23 | 0,0576 |  |
| T (tendance, D = 2) | 0,10 | Bartels contre Suites (z) | 300 | 69 / 34 | 40 / 5 | 7,88e-08 |  |
| T (tendance, D = 2) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 69 / 76 | 18 / 25 | 0,36 |  |
| T (tendance, D = 2) | 0,05 | Bartels contre Suites (z) | 300 | 44 / 6 | 40 / 2 | 4,11e-10 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 6) |
| T (tendance, D = 2) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 44 / 50 | 11 / 17 | 0,345 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,10 | Bartels contre Suites (z) | 300 | 99 / 128 | 27 / 56 | 0,00193 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 99 / 114 | 14 / 29 | 0,0315 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,05 | Bartels contre Suites (z) | 300 | 70 / 21 | 64 / 15 | 2,3e-08 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 21) |
| R (rupture, t₀ = 4, Δ = 2) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 70 / 75 | 18 / 23 | 0,533 |  |

n01 : Bartels rejette et l'autre ligne non ; n10 : l'inverse ; binomiale exacte de paramètre 1/2 sur n01 + n10, bilatérale. Rejet : p retenue < α ; la règle R1 et le champ inoperant sont évalués à α = 0,10 (passage unique du moteur), la lecture à 0,05 porte sur la p retenue de ce passage. Cas dégénéré déclaré : à α = 0,05, la p exacte des suites à T = 8 est ≥ 4/70 = 0,0571 > 0,05 (aucun rejet possible en nature exacte) ; le McNemar Bartels contre suites n'y compare donc Bartels qu'à une ligne qui ne rejette pas par construction (hors p Monte-Carlo). Une absence de significativité ne vaut pas équivalence.

### F5 — J1 : moteur contre référence idéalisée (p exacte sur ε'_b, π connu, sans réajustement, B infini)

| Point | Ligne | α | réplications écartées du point (hors paires) | paires (ligne présente, p idéalisée définie) | rejets moteur | rejets idéalisée | taux idéalisé | IC 95 % (C-P) | McNemar n01 / n10 | McNemar bilatéral |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | Bartels | 0,10 | 0 | 300 | 37 | 37 | 0,123 | [0,088 ; 0,166] | 1 / 1 | 1 |
| N (nulle) | Bartels | 0,05 | 0 | 300 | 12 | 13 | 0,043 | [0,023 ; 0,073] | 2 / 3 | 1 |
| N (nulle) | Suites (z) | 0,10 | 0 | 300 | 17 | 17 | 0,057 | [0,033 ; 0,089] | 0 / 0 | 1 |
| N (nulle) | Suites (z) | 0,05 | 0 | 300 | 2 | 0 | 0,000 | [0,000 ; 0,012] | 2 / 0 | 0,5 |
| N (nulle) | Durbin-Watson (z) | 0,10 | 0 | 300 | 32 | 33 | 0,110 | [0,077 ; 0,151] | 1 / 2 | 1 |
| N (nulle) | Durbin-Watson (z) | 0,05 | 0 | 300 | 19 | 18 | 0,060 | [0,036 ; 0,093] | 1 / 0 | 1 |
| A (AR(1), ρ = 0,5) | Bartels | 0,10 | 0 | 300 | 67 | 71 | 0,237 | [0,190 ; 0,289] | 1 / 5 | 0,219 |
| A (AR(1), ρ = 0,5) | Bartels | 0,05 | 0 | 300 | 42 | 45 | 0,150 | [0,112 ; 0,196] | 2 / 5 | 0,453 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,10 | 0 | 300 | 35 | 35 | 0,117 | [0,083 ; 0,159] | 0 / 0 | 1 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,05 | 0 | 300 | 4 | 0 | 0,000 | [0,000 ; 0,012] | 4 / 0 | 0,125 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,10 | 0 | 300 | 87 | 87 | 0,290 | [0,239 ; 0,345] | 0 / 0 | 1 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,05 | 0 | 300 | 54 | 53 | 0,177 | [0,135 ; 0,225] | 3 / 2 | 1 |
| T (tendance, D = 2) | Bartels | 0,10 | 0 | 300 | 69 | 68 | 0,227 | [0,181 ; 0,278] | 3 / 2 | 1 |
| T (tendance, D = 2) | Bartels | 0,05 | 0 | 300 | 44 | 41 | 0,137 | [0,100 ; 0,181] | 4 / 1 | 0,375 |
| T (tendance, D = 2) | Suites (z) | 0,10 | 0 | 300 | 34 | 34 | 0,113 | [0,080 ; 0,155] | 0 / 0 | 1 |
| T (tendance, D = 2) | Suites (z) | 0,05 | 0 | 300 | 6 | 0 | 0,000 | [0,000 ; 0,012] | 6 / 0 | 0,0313 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,10 | 0 | 300 | 76 | 76 | 0,253 | [0,205 ; 0,307] | 5 / 5 | 1 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,05 | 0 | 300 | 50 | 51 | 0,170 | [0,129 ; 0,217] | 1 / 2 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,10 | 0 | 300 | 99 | 104 | 0,347 | [0,293 ; 0,403] | 0 / 5 | 0,0625 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,05 | 0 | 300 | 70 | 73 | 0,243 | [0,196 ; 0,296] | 2 / 5 | 0,453 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,10 | 0 | 300 | 128 | 129 | 0,430 | [0,373 ; 0,488] | 0 / 1 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,05 | 0 | 300 | 21 | 0 | 0,000 | [0,000 ; 0,012] | 21 / 0 | 9,54e-07 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,10 | 0 | 300 | 114 | 116 | 0,387 | [0,331 ; 0,444] | 2 / 4 | 0,687 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,05 | 0 | 300 | 75 | 79 | 0,263 | [0,214 ; 0,317] | 2 / 6 | 0,289 |

Référence idéalisée : bartels_p_exacte(), runs_p_exacte() et dw_p_exacte() sur la ligne d'innovations ε'_b du point (celle que reçoit simuler_alt()), sans tirage ; au point N, ε'_b = e_b i.i.d. N(0, 1) et ses tailles sont exactes ; cette ligne ne dépend pas du jeu : la référence du point N est la même sur J1 et J2 (mêmes e_b ; C2 la contrôle par jeu, deux fois le même échantillon, et l'identité b par b est contrôlée). L'écart moteur / référence s'entend sur les réplications non écartées (paires) ; les écartées sont comptées par point. n01 : le moteur rejette et la référence non ; l'écart mesure ensemble le prix du réajustement (δ̂*, γ̂*, résidus z), du régime (p exacte ou Monte-Carlo) et de B fini. Sur J2 (π_t variable sous le modèle générateur), le moteur ne voit ε'_b qu'à travers y* et son réajustement ; la référence le lit directement.

### F6 — J1 : p de famille E. et p globale LC, avec et sans Bartels (même réplication)

| Point | Famille | α | n (ligne présente) | rejets avec Bartels (p_f) | rejets sans Bartels (pf0) | taux avec | IC 95 % (C-P) | taux sans | IC 95 % (C-P) | McNemar n01 / n10 | McNemar bilatéral |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | E. | 0,10 | 300 | 31 | 34 | 0,103 | [0,071 ; 0,143] | 0,113 | [0,080 ; 0,155] | 1 / 4 | 0,375 |
| N (nulle) | E. | 0,05 | 300 | 17 | 17 | 0,057 | [0,033 ; 0,089] | 0,057 | [0,033 ; 0,089] | 2 / 2 | 1 |
| N (nulle) | LC (globale) | 0,10 | 300 | 34 | 34 | 0,113 | [0,080 ; 0,155] | 0,113 | [0,080 ; 0,155] | 0 / 0 | 1 |
| N (nulle) | LC (globale) | 0,05 | 300 | 18 | 18 | 0,060 | [0,036 ; 0,093] | 0,060 | [0,036 ; 0,093] | 0 / 0 | 1 |
| A (AR(1), ρ = 0,5) | E. | 0,10 | 300 | 70 | 68 | 0,233 | [0,187 ; 0,285] | 0,227 | [0,181 ; 0,278] | 9 / 7 | 0,804 |
| A (AR(1), ρ = 0,5) | E. | 0,05 | 300 | 38 | 38 | 0,127 | [0,091 ; 0,170] | 0,127 | [0,091 ; 0,170] | 4 / 4 | 1 |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,10 | 300 | 72 | 73 | 0,240 | [0,193 ; 0,292] | 0,243 | [0,196 ; 0,296] | 1 / 2 | 1 |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,05 | 300 | 40 | 41 | 0,133 | [0,097 ; 0,177] | 0,137 | [0,100 ; 0,181] | 1 / 2 | 1 |
| T (tendance, D = 2) | E. | 0,10 | 300 | 65 | 59 | 0,217 | [0,171 ; 0,268] | 0,197 | [0,153 ; 0,246] | 11 / 5 | 0,21 |
| T (tendance, D = 2) | E. | 0,05 | 300 | 35 | 34 | 0,117 | [0,083 ; 0,159] | 0,113 | [0,080 ; 0,155] | 4 / 3 | 1 |
| T (tendance, D = 2) | LC (globale) | 0,10 | 300 | 67 | 67 | 0,223 | [0,177 ; 0,275] | 0,223 | [0,177 ; 0,275] | 0 / 0 | 1 |
| T (tendance, D = 2) | LC (globale) | 0,05 | 300 | 38 | 41 | 0,127 | [0,091 ; 0,170] | 0,137 | [0,100 ; 0,181] | 0 / 3 | 0,25 |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,10 | 300 | 95 | 91 | 0,317 | [0,264 ; 0,373] | 0,303 | [0,252 ; 0,359] | 11 / 7 | 0,481 |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,05 | 300 | 66 | 60 | 0,220 | [0,174 ; 0,271] | 0,200 | [0,156 ; 0,250] | 9 / 3 | 0,146 |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,10 | 300 | 119 | 119 | 0,397 | [0,341 ; 0,454] | 0,397 | [0,341 ; 0,454] | 2 / 2 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,05 | 300 | 78 | 78 | 0,260 | [0,211 ; 0,314] | 0,260 | [0,211 ; 0,314] | 1 / 1 | 1 |

p_f : p de la ligne de lecture conjointe du moteur (avec Bartels) ; pf0 : la même p recalculée dans la même réplication sans la colonne Bartels (p_famille_sans(), écriture de fk_recalcul(), aucun tirage), soit la procédure sans Bartels (colonnes anciennes de stats_boot inchangées par #48). Une p absente (T-3b, ou moins de deux membres) compte comme un non-rejet. n01 : rejet avec Bartels seulement ; n10 : rejet sans Bartels seulement. Aucun appariement avec le brut de #379, calculé sous un autre moteur.

### F1 — J2 : p de famille et p globale (ligne du moteur), U_f, comparaison au point N

| Point | Famille | α | n (ligne présente) | ligne L / T-3b / absente (hors n) | rejets p_f < α | π̂ | IC 95 % (C-P) | U_f = 1 | Û | IC 95 % (C-P) | π̂ − π̂(N) | Û − Û(N) | P(U_f = 1, p_f ≥ α) | paires (b, ligne présente en N et au point) | McNemar n01 / n10 | McNemar bilatéral (contre N) | McNemar unilatéral π < π(N) | classe (par. 4.5) | signal PM-3 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | B. | 0,10 | 300 | 300 / 0 / 0 | 27 | 0,090 | [0,060 ; 0,128] | 72 | 0,240 | [0,193 ; 0,292] | — | — | 0,150 | — | — | — | — | niveau (référence) | — |
| N (nulle) | B. | 0,05 | 300 | 300 / 0 / 0 | 15 | 0,050 | [0,028 ; 0,081] | 39 | 0,130 | [0,094 ; 0,173] | — | — | 0,080 | — | — | — | — | niveau (référence) | — |
| N (nulle) | D. | 0,10 | 300 | 300 / 0 / 0 | 31 | 0,103 | [0,071 ; 0,143] | 68 | 0,227 | [0,181 ; 0,278] | — | — | 0,123 | — | — | — | — | niveau (référence) | — |
| N (nulle) | D. | 0,05 | 300 | 300 / 0 / 0 | 15 | 0,050 | [0,028 ; 0,081] | 33 | 0,110 | [0,077 ; 0,151] | — | — | 0,060 | — | — | — | — | niveau (référence) | — |
| N (nulle) | E. | 0,10 | 300 | 300 / 0 / 0 | 28 | 0,093 | [0,063 ; 0,132] | 73 | 0,243 | [0,196 ; 0,296] | — | — | 0,150 | — | — | — | — | niveau (référence) | — |
| N (nulle) | E. | 0,05 | 300 | 300 / 0 / 0 | 18 | 0,060 | [0,036 ; 0,093] | 31 | 0,103 | [0,071 ; 0,143] | — | — | 0,043 | — | — | — | — | niveau (référence) | — |
| N (nulle) | F. | 0,10 | 300 | 300 / 0 / 0 | 36 | 0,120 | [0,085 ; 0,162] | 77 | 0,257 | [0,208 ; 0,310] | — | — | 0,137 | — | — | — | — | niveau (référence) | — |
| N (nulle) | F. | 0,05 | 300 | 300 / 0 / 0 | 20 | 0,067 | [0,041 ; 0,101] | 42 | 0,140 | [0,103 ; 0,184] | — | — | 0,073 | — | — | — | — | niveau (référence) | — |
| N (nulle) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 24 | 0,080 | [0,052 ; 0,117] | 185 | 0,617 | [0,559 ; 0,672] | — | — | 0,537 | — | — | — | — | niveau (référence) | — |
| N (nulle) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 14 | 0,047 | [0,026 ; 0,077] | 107 | 0,357 | [0,302 ; 0,414] | — | — | 0,310 | — | — | — | — | niveau (référence) | — |
| A (AR(1), ρ = 0,5) | B. | 0,10 | 300 | 300 / 0 / 0 | 63 | 0,210 | [0,165 ; 0,261] | 142 | 0,473 | [0,416 ; 0,532] | +0,120 | +0,233 | 0,263 | 300 | 48 / 12 | 3,18e-06 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | B. | 0,05 | 300 | 300 / 0 / 0 | 33 | 0,110 | [0,077 ; 0,151] | 78 | 0,260 | [0,211 ; 0,314] | +0,060 | +0,130 | 0,150 | 300 | 30 / 12 | 0,00792 | 0,999 | faible | non |
| A (AR(1), ρ = 0,5) | D. | 0,10 | 300 | 300 / 0 / 0 | 27 | 0,090 | [0,060 ; 0,128] | 50 | 0,167 | [0,126 ; 0,214] | -0,013 | -0,060 | 0,077 | 300 | 20 / 24 | 0,652 | 0,326 | non distinguée | non |
| A (AR(1), ρ = 0,5) | D. | 0,05 | 300 | 300 / 0 / 0 | 15 | 0,050 | [0,028 ; 0,081] | 28 | 0,093 | [0,063 ; 0,132] | +0,000 | -0,017 | 0,043 | 300 | 11 / 11 | 1 | 0,584 | non distinguée | non |
| A (AR(1), ρ = 0,5) | E. | 0,10 | 300 | 300 / 0 / 0 | 68 | 0,227 | [0,181 ; 0,278] | 126 | 0,420 | [0,364 ; 0,478] | +0,133 | +0,177 | 0,193 | 300 | 58 / 18 | 4,71e-06 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | E. | 0,05 | 300 | 300 / 0 / 0 | 32 | 0,107 | [0,074 ; 0,147] | 69 | 0,230 | [0,184 ; 0,282] | +0,047 | +0,127 | 0,123 | 300 | 25 / 11 | 0,0288 | 0,994 | faible | non |
| A (AR(1), ρ = 0,5) | F. | 0,10 | 300 | 300 / 0 / 0 | 68 | 0,227 | [0,181 ; 0,278] | 132 | 0,440 | [0,383 ; 0,498] | +0,107 | +0,183 | 0,213 | 300 | 43 / 11 | 1,4e-05 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | F. | 0,05 | 300 | 300 / 0 / 0 | 37 | 0,123 | [0,088 ; 0,166] | 89 | 0,297 | [0,246 ; 0,352] | +0,057 | +0,157 | 0,173 | 300 | 23 / 6 | 0,00232 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 55 | 0,183 | [0,141 ; 0,232] | 223 | 0,743 | [0,690 ; 0,792] | +0,103 | +0,127 | 0,560 | 300 | 43 / 12 | 3,31e-05 | 1 | faible | non |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 27 | 0,090 | [0,060 ; 0,128] | 155 | 0,517 | [0,459 ; 0,574] | +0,043 | +0,160 | 0,427 | 300 | 23 / 10 | 0,0351 | 0,993 | faible | non |
| T (tendance, D = 2) | B. | 0,10 | 300 | 300 / 0 / 0 | 53 | 0,177 | [0,135 ; 0,225] | 120 | 0,400 | [0,344 ; 0,458] | +0,087 | +0,160 | 0,223 | 300 | 42 / 16 | 0,000862 | 1 | faible | non |
| T (tendance, D = 2) | B. | 0,05 | 300 | 300 / 0 / 0 | 23 | 0,077 | [0,049 ; 0,113] | 71 | 0,237 | [0,190 ; 0,289] | +0,027 | +0,107 | 0,160 | 300 | 20 / 12 | 0,215 | 0,945 | non distinguée | non |
| T (tendance, D = 2) | D. | 0,10 | 300 | 300 / 0 / 0 | 30 | 0,100 | [0,068 ; 0,140] | 55 | 0,183 | [0,141 ; 0,232] | -0,003 | -0,043 | 0,083 | 300 | 22 / 23 | 1 | 0,5 | non distinguée | non |
| T (tendance, D = 2) | D. | 0,05 | 300 | 300 / 0 / 0 | 11 | 0,037 | [0,018 ; 0,065] | 32 | 0,107 | [0,074 ; 0,147] | -0,013 | -0,003 | 0,070 | 300 | 8 / 12 | 0,503 | 0,252 | non distinguée | non |
| T (tendance, D = 2) | E. | 0,10 | 300 | 300 / 0 / 0 | 57 | 0,190 | [0,147 ; 0,239] | 104 | 0,347 | [0,293 ; 0,403] | +0,097 | +0,103 | 0,157 | 300 | 47 / 18 | 0,000422 | 1 | faible | non |
| T (tendance, D = 2) | E. | 0,05 | 300 | 300 / 0 / 0 | 33 | 0,110 | [0,077 ; 0,151] | 61 | 0,203 | [0,159 ; 0,253] | +0,050 | +0,100 | 0,093 | 300 | 27 / 12 | 0,0237 | 0,995 | faible | non |
| T (tendance, D = 2) | F. | 0,10 | 300 | 300 / 0 / 0 | 77 | 0,257 | [0,208 ; 0,310] | 172 | 0,573 | [0,515 ; 0,630] | +0,137 | +0,317 | 0,317 | 300 | 62 / 21 | 7,51e-06 | 1 | faible | non |
| T (tendance, D = 2) | F. | 0,05 | 300 | 300 / 0 / 0 | 39 | 0,130 | [0,094 ; 0,173] | 111 | 0,370 | [0,315 ; 0,427] | +0,063 | +0,230 | 0,240 | 300 | 31 / 12 | 0,0054 | 0,999 | faible | non |
| T (tendance, D = 2) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 38 | 0,127 | [0,091 ; 0,170] | 234 | 0,780 | [0,729 ; 0,826] | +0,047 | +0,163 | 0,653 | 300 | 31 / 17 | 0,0595 | 0,985 | non distinguée | non |
| T (tendance, D = 2) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 21 | 0,070 | [0,044 ; 0,105] | 158 | 0,527 | [0,468 ; 0,584] | +0,023 | +0,170 | 0,457 | 300 | 16 / 9 | 0,23 | 0,946 | non distinguée | non |
| R (rupture, t₀ = 4, Δ = 2) | B. | 0,10 | 300 | 300 / 0 / 0 | 63 | 0,210 | [0,165 ; 0,261] | 146 | 0,487 | [0,429 ; 0,545] | +0,120 | +0,247 | 0,277 | 300 | 56 / 20 | 4,37e-05 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | B. | 0,05 | 300 | 300 / 0 / 0 | 34 | 0,113 | [0,080 ; 0,155] | 89 | 0,297 | [0,246 ; 0,352] | +0,063 | +0,167 | 0,183 | 300 | 31 / 12 | 0,0054 | 0,999 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | D. | 0,10 | 300 | 300 / 0 / 0 | 33 | 0,110 | [0,077 ; 0,151] | 51 | 0,170 | [0,129 ; 0,217] | +0,007 | -0,057 | 0,060 | 300 | 28 / 26 | 0,892 | 0,658 | non distinguée | non |
| R (rupture, t₀ = 4, Δ = 2) | D. | 0,05 | 300 | 300 / 0 / 0 | 13 | 0,043 | [0,023 ; 0,073] | 33 | 0,110 | [0,077 ; 0,151] | -0,007 | +0,000 | 0,067 | 300 | 12 / 14 | 0,845 | 0,423 | non distinguée | non |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,10 | 300 | 300 / 0 / 0 | 100 | 0,333 | [0,280 ; 0,390] | 176 | 0,587 | [0,529 ; 0,643] | +0,240 | +0,343 | 0,253 | 300 | 90 / 18 | 1,07e-12 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,05 | 300 | 300 / 0 / 0 | 61 | 0,203 | [0,159 ; 0,253] | 108 | 0,360 | [0,306 ; 0,417] | +0,143 | +0,257 | 0,157 | 300 | 56 / 13 | 1,68e-07 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | F. | 0,10 | 300 | 300 / 0 / 0 | 150 | 0,500 | [0,442 ; 0,558] | 231 | 0,770 | [0,718 ; 0,816] | +0,380 | +0,513 | 0,270 | 300 | 127 / 13 | 1,14e-24 | 1 | intermédiaire | non |
| R (rupture, t₀ = 4, Δ = 2) | F. | 0,05 | 300 | 300 / 0 / 0 | 101 | 0,337 | [0,283 ; 0,393] | 179 | 0,597 | [0,539 ; 0,653] | +0,270 | +0,457 | 0,260 | 300 | 89 / 8 | 2e-18 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,10 | 300 | 300 / 0 / 0 | 91 | 0,303 | [0,252 ; 0,359] | 252 | 0,840 | [0,794 ; 0,880] | +0,223 | +0,223 | 0,537 | 300 | 79 / 12 | 2,99e-13 | 1 | faible | non |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,05 | 300 | 300 / 0 / 0 | 54 | 0,180 | [0,138 ; 0,228] | 207 | 0,690 | [0,634 ; 0,742] | +0,133 | +0,333 | 0,510 | 300 | 49 / 9 | 8,96e-08 | 1 | faible | non |

n : réplications non écartées du point où la ligne est présente (k ≥ 2 ; convention de T-F1 de #297), une ligne absente (k ≤ 1) étant hors de n et comptée à part. p_f : p de la ligne de lecture conjointe telle que la rend le moteur (engine_p_famille(), champ p_mc) ; une ligne sans p (B effectif de famille < 50, texte T-3b) compte comme un non-rejet. U_f = 1 : au moins un membre de la ligne (mêmes membres, lus par fk_membres(), mêmes réplications) a une p Monte-Carlo < α. U_f n'est pas un test de niveau α : la comparaison se lit en excès sur le niveau (colonnes « − (N) »), comme le prix en puissance du contrôle de l'erreur, non comme un classement (par. 5.3 de l'avis). McNemar exact apparié contre N : les points d'une réplication b partagent la ligne e_b et la graine de bootstrap (nombres aléatoires communs) ; paires = réplications b où la ligne est présente en N et au point ; n01 : le point rejette et N non, n10 : l'inverse ; binomiale exacte de paramètre 1/2 sur n01 + n10 (avis d'actuary de l'étape 5, Q2). Classe (seuils 0,5 : convention déclarée) : non distinguée si McNemar bilatéral ≥ 0,05, sinon faible (borne haute < 0,5), substantielle (borne basse ≥ 0,5) ou intermédiaire. Signal PM-3 : McNemar unilatéral π(s) < π(N) < 0,05, évalué mécaniquement, sans conclure. IC : erreur d'échantillonnage du taux (fonction de R) ; l'erreur Monte-Carlo de chaque p (fonction de B) fait partie de la procédure mesurée.

Familles sans ligne sur ce jeu (k ≤ 1 sur toutes les réplications) : C., G.

### F2 — J2 : réplications, régimes, variante, contrôles

| Point | R | écartées (motifs) | δ̂* au bord 1 / au bord 0 / intérieur | variante V1 / V3b | chaîne : contrôlées / identiques / exclusion boucle / exclusion flux | k de la ligne globale (min – max) | T-3a : p_f < 0,10 et U_f = 0 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | 300 | 0 | 105 / 124 / 71 | 229 / 71 | 30 / 30 / 0 / 0 | 18 – 23 | 0 |
| A (AR(1), ρ = 0,5) | 300 | 0 | 83 / 156 / 61 | 239 / 61 | 30 / 30 / 0 / 0 | 18 – 23 | 0 |
| T (tendance, D = 2) | 300 | 0 | 53 / 177 / 70 | 230 / 70 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |
| R (rupture, t₀ = 4, Δ = 2) | 300 | 0 | 91 / 127 / 82 | 218 / 82 | 30 / 30 / 0 / 0 | 18 – 24 | 0 |

### F3 — J2 : lignes Bartels, suites et Durbin-Watson, taux de rejet sur la p retenue (#48)

| Point | Ligne | α | n (ligne présente) | inopérants / autres sans p retenue (non-rejets) | rejets p < α | taux | IC 95 % (C-P) | rejets/n par nature : exacte ; V1 ; V3b | rejets/n par régime δ̂* : 1 ; 0 ; intérieur | paires contre N | McNemar n01 / n10 (contre N) | McNemar bilatéral (contre N) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | Bartels | 0,10 | 300 | 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 7/105 ; 19/124 ; 9/71 | 7/105 ; 19/124 ; 9/71 | — | — | — |
| N (nulle) | Bartels | 0,05 | 300 | 0 / 0 | 18 | 0,060 | [0,036 ; 0,093] | 4/105 ; 11/124 ; 3/71 | 4/105 ; 11/124 ; 3/71 | — | — | — |
| N (nulle) | Suites (z) | 0,10 | 300 | 0 / 0 | 21 | 0,070 | [0,044 ; 0,105] | 4/105 ; 13/124 ; 4/71 | 4/105 ; 13/124 ; 4/71 | — | — | — |
| N (nulle) | Suites (z) | 0,05 | 300 | 0 / 0 | 3 | 0,010 | [0,002 ; 0,029] | 0/105 ; 1/124 ; 2/71 | 0/105 ; 1/124 ; 2/71 | — | — | — |
| N (nulle) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 37 | 0,123 | [0,088 ; 0,166] | 11/105 ; 19/124 ; 7/71 | 11/105 ; 19/124 ; 7/71 | — | — | — |
| N (nulle) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 13 | 0,043 | [0,023 ; 0,073] | 3/105 ; 7/124 ; 3/71 | 3/105 ; 7/124 ; 3/71 | — | — | — |
| A (AR(1), ρ = 0,5) | Bartels | 0,10 | 300 | 0 / 0 | 73 | 0,243 | [0,196 ; 0,296] | 16/83 ; 47/156 ; 10/61 | 16/83 ; 47/156 ; 10/61 | 300 | 54 / 16 | 5,85e-06 |
| A (AR(1), ρ = 0,5) | Bartels | 0,05 | 300 | 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 3/83 ; 27/156 ; 5/61 | 3/83 ; 27/156 ; 5/61 | 300 | 30 / 13 | 0,0137 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,10 | 300 | 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 5/83 ; 24/156 ; 6/61 | 5/83 ; 24/156 ; 6/61 | 300 | 24 / 10 | 0,0243 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,05 | 300 | 0 / 0 | 2 | 0,007 | [0,001 ; 0,024] | 0/83 ; 1/156 ; 1/61 | 0/83 ; 1/156 ; 1/61 | 300 | 1 / 2 | 1 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 74 | 0,247 | [0,199 ; 0,299] | 7/83 ; 53/156 ; 14/61 | 7/83 ; 53/156 ; 14/61 | 300 | 56 / 19 | 2,24e-05 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 37 | 0,123 | [0,088 ; 0,166] | 5/83 ; 28/156 ; 4/61 | 5/83 ; 28/156 ; 4/61 | 300 | 32 / 8 | 0,000182 |
| T (tendance, D = 2) | Bartels | 0,10 | 300 | 0 / 0 | 57 | 0,190 | [0,147 ; 0,239] | 5/53 ; 49/177 ; 3/70 | 5/53 ; 49/177 ; 3/70 | 300 | 43 / 21 | 0,00815 |
| T (tendance, D = 2) | Bartels | 0,05 | 300 | 0 / 0 | 32 | 0,107 | [0,074 ; 0,147] | 0/53 ; 32/177 ; 0/70 | 0/53 ; 32/177 ; 0/70 | 300 | 27 / 13 | 0,0385 |
| T (tendance, D = 2) | Suites (z) | 0,10 | 300 | 0 / 0 | 35 | 0,117 | [0,083 ; 0,159] | 2/53 ; 28/177 ; 5/70 | 2/53 ; 28/177 ; 5/70 | 300 | 26 / 12 | 0,0336 |
| T (tendance, D = 2) | Suites (z) | 0,05 | 300 | 0 / 0 | 5 | 0,017 | [0,005 ; 0,038] | 0/53 ; 5/177 ; 0/70 | 0/53 ; 5/177 ; 0/70 | 300 | 4 / 2 | 0,687 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 56 | 0,187 | [0,144 ; 0,235] | 5/53 ; 48/177 ; 3/70 | 5/53 ; 48/177 ; 3/70 | 300 | 47 / 28 | 0,037 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 36 | 0,120 | [0,085 ; 0,162] | 2/53 ; 33/177 ; 1/70 | 2/53 ; 33/177 ; 1/70 | 300 | 33 / 10 | 0,000606 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,10 | 300 | 0 / 0 | 100 | 0,333 | [0,280 ; 0,390] | 18/91 ; 61/127 ; 21/82 | 18/91 ; 61/127 ; 21/82 | 300 | 86 / 21 | 1,6e-10 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,05 | 300 | 0 / 0 | 57 | 0,190 | [0,147 ; 0,239] | 7/91 ; 39/127 ; 11/82 | 7/91 ; 39/127 ; 11/82 | 300 | 53 / 14 | 1,77e-06 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,10 | 300 | 0 / 0 | 125 | 0,417 | [0,360 ; 0,475] | 31/91 ; 52/127 ; 42/82 | 31/91 ; 52/127 ; 42/82 | 300 | 114 / 10 | 1,68e-23 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,05 | 300 | 0 / 0 | 9 | 0,030 | [0,014 ; 0,056] | 0/91 ; 5/127 ; 4/82 | 0/91 ; 5/127 ; 4/82 | 300 | 8 / 2 | 0,109 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,10 | 300 | 0 / 0 | 96 | 0,320 | [0,268 ; 0,376] | 15/91 ; 55/127 ; 26/82 | 15/91 ; 55/127 ; 26/82 | 300 | 87 / 28 | 3,18e-08 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,05 | 300 | 0 / 0 | 65 | 0,217 | [0,171 ; 0,268] | 7/91 ; 40/127 ; 18/82 | 7/91 ; 40/127 ; 18/82 | 300 | 62 / 10 | 2,69e-10 |

n : réplications non écartées du point où la ligne est présente. Rejet : p retenue par le moteur (hiérarchie exacte > Monte-Carlo, champ p_retenue) < α. La règle R1 et le champ inoperant sont évalués à α = 0,10 (passage unique du moteur) ; la lecture à 0,05 porte sur la p retenue de ce passage. Une ligne inopérante (champ inoperant) ou sans p retenue compte comme un non-rejet, décomptée à part. Nature : exacte (p exacte à π̂* constant), V1 (Monte-Carlo, bootstrap paramétrique), V3b (Monte-Carlo conditionnelle au régime intérieur) ; régime : δ̂* de la réplication. McNemar exact apparié contre N : paires = réplications b où la ligne est présente en N et au point (même e_b, même graine de bootstrap) ; n01 : le point rejette et N non. IC : erreur d'échantillonnage du taux (fonction de R) ; l'erreur Monte-Carlo de chaque p (fonction de B) fait partie de la procédure mesurée. Une absence de significativité ne vaut pas équivalence.

### F4 — J2 : Bartels contre suites et contre Durbin-Watson (même réplication, même point)

| Point | α | Comparaison | paires (deux lignes présentes) | rejets Bartels / autre ligne | McNemar n01 / n10 | McNemar bilatéral | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | 0,10 | Bartels contre Suites (z) | 300 | 35 / 21 | 24 / 10 | 0,0243 |  |
| N (nulle) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 35 / 37 | 11 / 13 | 0,839 |  |
| N (nulle) | 0,05 | Bartels contre Suites (z) | 300 | 18 / 3 | 17 / 2 | 0,000729 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 3) |
| N (nulle) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 18 / 13 | 7 / 2 | 0,18 |  |
| A (AR(1), ρ = 0,5) | 0,10 | Bartels contre Suites (z) | 300 | 73 / 35 | 45 / 7 | 6,97e-08 |  |
| A (AR(1), ρ = 0,5) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 73 / 74 | 16 / 17 | 1 |  |
| A (AR(1), ρ = 0,5) | 0,05 | Bartels contre Suites (z) | 300 | 35 / 2 | 34 / 1 | 2,1e-09 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 2) |
| A (AR(1), ρ = 0,5) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 35 / 37 | 16 / 18 | 0,864 |  |
| T (tendance, D = 2) | 0,10 | Bartels contre Suites (z) | 300 | 57 / 35 | 32 / 10 | 0,000941 |  |
| T (tendance, D = 2) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 57 / 56 | 19 / 18 | 1 |  |
| T (tendance, D = 2) | 0,05 | Bartels contre Suites (z) | 300 | 32 / 5 | 29 / 2 | 4,63e-07 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 5) |
| T (tendance, D = 2) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 32 / 36 | 9 / 13 | 0,523 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,10 | Bartels contre Suites (z) | 300 | 100 / 125 | 33 / 58 | 0,0115 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,10 | Bartels contre Durbin-Watson (z) | 300 | 100 / 96 | 26 / 22 | 0,665 |  |
| R (rupture, t₀ = 4, Δ = 2) | 0,05 | Bartels contre Suites (z) | 300 | 57 / 9 | 54 / 6 | 9,72e-11 | **dégénéré par construction** (rejets des suites en nature exacte : 0 ; en Monte-Carlo : 9) |
| R (rupture, t₀ = 4, Δ = 2) | 0,05 | Bartels contre Durbin-Watson (z) | 300 | 57 / 65 | 17 / 25 | 0,28 |  |

n01 : Bartels rejette et l'autre ligne non ; n10 : l'inverse ; binomiale exacte de paramètre 1/2 sur n01 + n10, bilatérale. Rejet : p retenue < α ; la règle R1 et le champ inoperant sont évalués à α = 0,10 (passage unique du moteur), la lecture à 0,05 porte sur la p retenue de ce passage. Cas dégénéré déclaré : à α = 0,05, la p exacte des suites à T = 8 est ≥ 4/70 = 0,0571 > 0,05 (aucun rejet possible en nature exacte) ; le McNemar Bartels contre suites n'y compare donc Bartels qu'à une ligne qui ne rejette pas par construction (hors p Monte-Carlo). Une absence de significativité ne vaut pas équivalence.

### F5 — J2 : moteur contre référence idéalisée (p exacte sur ε'_b, π connu, sans réajustement, B infini)

| Point | Ligne | α | réplications écartées du point (hors paires) | paires (ligne présente, p idéalisée définie) | rejets moteur | rejets idéalisée | taux idéalisé | IC 95 % (C-P) | McNemar n01 / n10 | McNemar bilatéral |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | Bartels | 0,10 | 0 | 300 | 35 | 37 | 0,123 | [0,088 ; 0,166] | 7 / 9 | 0,804 |
| N (nulle) | Bartels | 0,05 | 0 | 300 | 18 | 13 | 0,043 | [0,023 ; 0,073] | 6 / 1 | 0,125 |
| N (nulle) | Suites (z) | 0,10 | 0 | 300 | 21 | 17 | 0,057 | [0,033 ; 0,089] | 5 / 1 | 0,219 |
| N (nulle) | Suites (z) | 0,05 | 0 | 300 | 3 | 0 | 0,000 | [0,000 ; 0,012] | 3 / 0 | 0,25 |
| N (nulle) | Durbin-Watson (z) | 0,10 | 0 | 300 | 37 | 33 | 0,110 | [0,077 ; 0,151] | 8 / 4 | 0,388 |
| N (nulle) | Durbin-Watson (z) | 0,05 | 0 | 300 | 13 | 18 | 0,060 | [0,036 ; 0,093] | 3 / 8 | 0,227 |
| A (AR(1), ρ = 0,5) | Bartels | 0,10 | 0 | 300 | 73 | 71 | 0,237 | [0,190 ; 0,289] | 10 / 8 | 0,815 |
| A (AR(1), ρ = 0,5) | Bartels | 0,05 | 0 | 300 | 35 | 45 | 0,150 | [0,112 ; 0,196] | 4 / 14 | 0,0309 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,10 | 0 | 300 | 35 | 35 | 0,117 | [0,083 ; 0,159] | 3 / 3 | 1 |
| A (AR(1), ρ = 0,5) | Suites (z) | 0,05 | 0 | 300 | 2 | 0 | 0,000 | [0,000 ; 0,012] | 2 / 0 | 0,5 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,10 | 0 | 300 | 74 | 87 | 0,290 | [0,239 ; 0,345] | 7 / 20 | 0,0192 |
| A (AR(1), ρ = 0,5) | Durbin-Watson (z) | 0,05 | 0 | 300 | 37 | 53 | 0,177 | [0,135 ; 0,225] | 4 / 20 | 0,00154 |
| T (tendance, D = 2) | Bartels | 0,10 | 0 | 300 | 57 | 68 | 0,227 | [0,181 ; 0,278] | 6 / 17 | 0,0347 |
| T (tendance, D = 2) | Bartels | 0,05 | 0 | 300 | 32 | 41 | 0,137 | [0,100 ; 0,181] | 2 / 11 | 0,0225 |
| T (tendance, D = 2) | Suites (z) | 0,10 | 0 | 300 | 35 | 34 | 0,113 | [0,080 ; 0,155] | 3 / 2 | 1 |
| T (tendance, D = 2) | Suites (z) | 0,05 | 0 | 300 | 5 | 0 | 0,000 | [0,000 ; 0,012] | 5 / 0 | 0,0625 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,10 | 0 | 300 | 56 | 76 | 0,253 | [0,205 ; 0,307] | 5 / 25 | 0,000325 |
| T (tendance, D = 2) | Durbin-Watson (z) | 0,05 | 0 | 300 | 36 | 51 | 0,170 | [0,129 ; 0,217] | 2 / 17 | 0,000729 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,10 | 0 | 300 | 100 | 104 | 0,347 | [0,293 ; 0,403] | 13 / 17 | 0,585 |
| R (rupture, t₀ = 4, Δ = 2) | Bartels | 0,05 | 0 | 300 | 57 | 73 | 0,243 | [0,196 ; 0,296] | 7 / 23 | 0,00522 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,10 | 0 | 300 | 125 | 129 | 0,430 | [0,373 ; 0,488] | 10 / 14 | 0,541 |
| R (rupture, t₀ = 4, Δ = 2) | Suites (z) | 0,05 | 0 | 300 | 9 | 0 | 0,000 | [0,000 ; 0,012] | 9 / 0 | 0,00391 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,10 | 0 | 300 | 96 | 116 | 0,387 | [0,331 ; 0,444] | 4 / 24 | 0,00018 |
| R (rupture, t₀ = 4, Δ = 2) | Durbin-Watson (z) | 0,05 | 0 | 300 | 65 | 79 | 0,263 | [0,214 ; 0,317] | 6 / 20 | 0,00936 |

Référence idéalisée : bartels_p_exacte(), runs_p_exacte() et dw_p_exacte() sur la ligne d'innovations ε'_b du point (celle que reçoit simuler_alt()), sans tirage ; au point N, ε'_b = e_b i.i.d. N(0, 1) et ses tailles sont exactes ; cette ligne ne dépend pas du jeu : la référence du point N est la même sur J1 et J2 (mêmes e_b ; C2 la contrôle par jeu, deux fois le même échantillon, et l'identité b par b est contrôlée). L'écart moteur / référence s'entend sur les réplications non écartées (paires) ; les écartées sont comptées par point. n01 : le moteur rejette et la référence non ; l'écart mesure ensemble le prix du réajustement (δ̂*, γ̂*, résidus z), du régime (p exacte ou Monte-Carlo) et de B fini. Sur J2 (π_t variable sous le modèle générateur), le moteur ne voit ε'_b qu'à travers y* et son réajustement ; la référence le lit directement.

### F6 — J2 : p de famille E. et p globale LC, avec et sans Bartels (même réplication)

| Point | Famille | α | n (ligne présente) | rejets avec Bartels (p_f) | rejets sans Bartels (pf0) | taux avec | IC 95 % (C-P) | taux sans | IC 95 % (C-P) | McNemar n01 / n10 | McNemar bilatéral |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| N (nulle) | E. | 0,10 | 300 | 28 | 27 | 0,093 | [0,063 ; 0,132] | 0,090 | [0,060 ; 0,128] | 4 / 3 | 1 |
| N (nulle) | E. | 0,05 | 300 | 18 | 16 | 0,060 | [0,036 ; 0,093] | 0,053 | [0,031 ; 0,085] | 3 / 1 | 0,625 |
| N (nulle) | LC (globale) | 0,10 | 300 | 24 | 27 | 0,080 | [0,052 ; 0,117] | 0,090 | [0,060 ; 0,128] | 0 / 3 | 0,25 |
| N (nulle) | LC (globale) | 0,05 | 300 | 14 | 12 | 0,047 | [0,026 ; 0,077] | 0,040 | [0,021 ; 0,069] | 2 / 0 | 0,5 |
| A (AR(1), ρ = 0,5) | E. | 0,10 | 300 | 68 | 54 | 0,227 | [0,181 ; 0,278] | 0,180 | [0,138 ; 0,228] | 18 / 4 | 0,00434 |
| A (AR(1), ρ = 0,5) | E. | 0,05 | 300 | 32 | 30 | 0,107 | [0,074 ; 0,147] | 0,100 | [0,068 ; 0,140] | 7 / 5 | 0,774 |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,10 | 300 | 55 | 55 | 0,183 | [0,141 ; 0,232] | 0,183 | [0,141 ; 0,232] | 3 / 3 | 1 |
| A (AR(1), ρ = 0,5) | LC (globale) | 0,05 | 300 | 27 | 26 | 0,090 | [0,060 ; 0,128] | 0,087 | [0,057 ; 0,124] | 1 / 0 | 1 |
| T (tendance, D = 2) | E. | 0,10 | 300 | 57 | 54 | 0,190 | [0,147 ; 0,239] | 0,180 | [0,138 ; 0,228] | 7 / 4 | 0,549 |
| T (tendance, D = 2) | E. | 0,05 | 300 | 33 | 33 | 0,110 | [0,077 ; 0,151] | 0,110 | [0,077 ; 0,151] | 2 / 2 | 1 |
| T (tendance, D = 2) | LC (globale) | 0,10 | 300 | 38 | 39 | 0,127 | [0,091 ; 0,170] | 0,130 | [0,094 ; 0,173] | 0 / 1 | 1 |
| T (tendance, D = 2) | LC (globale) | 0,05 | 300 | 21 | 20 | 0,070 | [0,044 ; 0,105] | 0,067 | [0,041 ; 0,101] | 1 / 0 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,10 | 300 | 100 | 100 | 0,333 | [0,280 ; 0,390] | 0,333 | [0,280 ; 0,390] | 12 / 12 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | E. | 0,05 | 300 | 61 | 56 | 0,203 | [0,159 ; 0,253] | 0,187 | [0,144 ; 0,235] | 8 / 3 | 0,227 |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,10 | 300 | 91 | 92 | 0,303 | [0,252 ; 0,359] | 0,307 | [0,255 ; 0,362] | 1 / 2 | 1 |
| R (rupture, t₀ = 4, Δ = 2) | LC (globale) | 0,05 | 300 | 54 | 54 | 0,180 | [0,138 ; 0,228] | 0,180 | [0,138 ; 0,228] | 1 / 1 | 1 |

p_f : p de la ligne de lecture conjointe du moteur (avec Bartels) ; pf0 : la même p recalculée dans la même réplication sans la colonne Bartels (p_famille_sans(), écriture de fk_recalcul(), aucun tirage), soit la procédure sans Bartels (colonnes anciennes de stats_boot inchangées par #48). Une p absente (T-3b, ou moins de deux membres) compte comme un non-rejet. n01 : rejet avec Bartels seulement ; n10 : rejet sans Bartels seulement. Aucun appariement avec le brut de #379, calculé sous un autre moteur.

### Contrôles d'intégrité

- Critère 6, dépôt intact (début) : git status de R/ et tests/reference/ vide : OK
- Familles, (copie fk) : fk_champ, fk_num, fk_membres, fk_etats, fk_etats_ok, fk_recalcul identiques (formals, corps) à celles de tests/calibration_mc_t8.R (md5 6fc36c3b71a6c7b59e7a3dcecc373fe4) : OK
- Familles, J1 : point N identique à usp_simuler(FIT0) sous la graine de la matrice e (au bit près) : OK
- Familles, J2 : point N identique à usp_simuler(FIT0) sous la graine de la matrice e (au bit près) : OK
- #48, tailles exactes du test de Bartels à T = 8 (.bartels_loi(8)) : 0.096131 et 0.047024 à α = 0,10 et 0,05, égales à celles de l'avis d'actuary (0,09613 et 0,04702) à 5e-6 : OK
- Familles : statut ok ou écart sur les 2400 réplications (0 écartée(s), motif compté en F2) : OK
- Familles : états des lignes de lecture conjointe cohérents (fk_etats() ; aucune clé ni préfixe hors de B., C., D., E., F., G., LC) sur les 2400 réplications non écartées : OK
- Familles, K-F3 (#297) : p, m_obs, err_mc et k de chaque ligne de lecture conjointe recalculés par une écriture indépendante (fk_recalcul()) et identiques à ceux de la ligne, à chaque réplication non écartée (2400) : OK
- Familles, par. 5.2 de l'avis : p_f < α ⇒ U_f = 1 sur toute réplication hors texte T-3a (familles et ligne globale, α = 0,10 et 0,05) ; cas T-3a où p_f < α et U_f = 0 : 0 : OK
- Familles, chaîne réduite (par. 5.1 de l'avis) : p_mc des douze lignes de LIG_B égales à celles de run_engine() hors écarts d'exclusion, sur 240 réplication(s) (b multiple de 10) : 240 identique(s), 0 exclusion (boucle), 0 exclusion (flux V3b), 0 échec(s) ou contrôle(s) manquant(s) : OK
- Relevé #48 (DW, LB2, Runs, Bartels, DWr, Runsr) sur 2400 réplication(s) non écartée(s) : lignes Bartels, Runs, DW présentes une fois (absentes ou multiples : 0), lignes en double : 0, natures inconnues : 0 : OK
- p sans Bartels (pf0:E., pf0:LC) : l'écriture de p_famille_sans(), sans retrait, redonne au bit près la p des lignes E. et LC du moteur sur 2400/2400 réplication(s) non écartée(s), dont 4800 comparaison(s) à p finie sur 4800 : OK
- C1 (J1, δ̂* = 1 exactement, nature exacte) : p retenue du moteur = référence idéalisée (pid) : Bartels 467/467 identiques (écart max 0), Runs 467/467 identiques (écart max 0), DW 467/467 à 1e-10 (écart max 1.4e-14) ; bande 1 − 1e-06 ≤ δ̂* < 1 en nature exacte, rapportée hors contrôle : aucune réplication ; nature exacte à δ̂* < 1 − 1e-06 (attendu 0, rapporté) : Bartels 0, Runs 0, DW 0 : OK
- C2 (point N, référence idéalisée de Bartels, tailles exactes ; contrôlé par jeu, deux fois le même échantillon (ε'_b = e_b au point N, commun à J1 et J2) ; probabilité de faux ÉCHEC ≤ 0,1 % par seuil, < 0,2 % au total) : J1 : α = 0,10 : 37/300, IC 99,9 % [0,069 ; 0,197] contient 0,09613 ; α = 0,05 : 13/300, IC 99,9 % [0,014 ; 0,096] contient 0,04702 | J2 : α = 0,10 : 37/300, IC 99,9 % [0,069 ; 0,197] contient 0,09613 ; α = 0,05 : 13/300, IC 99,9 % [0,014 ; 0,096] contient 0,04702 : OK
- Échantillon commun de C2 : au point N, pid:Bartels identique entre J1 et J2 b par b sur 300/300 b communs (ε'_b = e_b) : OK
- C3 (point N, ligne Bartels du moteur en nature exacte, tailles exactes ; rapporté) : J1 (effectif en nature exacte : 142) : α = 0,10 : 18/142, IC 99,9 % [0,053 ; 0,242] contient 0,09613 (IC 95 % [0,077 ; 0,193]) ; α = 0,05 : 7/142, IC 99,9 % [0,010 ; 0,139] contient 0,04702 (IC 95 % [0,020 ; 0,099]) | J2 (effectif en nature exacte : 105) : α = 0,10 : 7/105, IC 99,9 % [0,013 ; 0,184] contient 0,09613 (IC 95 % [0,027 ; 0,133]) ; α = 0,05 : 4/105, IC 99,9 % [0,003 ; 0,142] contient 0,04702 (IC 95 % [0,010 ; 0,095]). Un IC qui contient la taille exacte n'établit pas l'absence d'effet de sélection par le régime δ̂* = 1. : OK
- Critère 6, dépôt intact (fin) : git status de R/ et tests/reference/ vide : OK
- Critère 6, dépôt intact (fin) : md5 de R/ et tests/reference/ inchangés depuis le début : OK

Bilan : OK

