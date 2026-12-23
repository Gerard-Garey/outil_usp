# Notes de travail AS (relecture S9) -- etat au tour ~20
## Lu en entier
- brief commun ; procedure etape 4 ; lignes D-16..D-46 ; S9: synthese, protocoles etape 1, lecture etape 7, visa etape 9, questions 420-367, 421, etape 5, 494.
- tex: 1344-1403, 8200-8219, 8350-8484, 18900-18921, 21440-21465, 22930-22943, 10781-14149 (Partie III H1-H4), 19764-20147.
## Verifs numeriques faites (as/verif_dw.R, sortie as/verif_dw.out)
- p_v independant (valeurs propres analytiques + Rao-Blackwell): T4 0,22015+-0,00018 (moteur 0,2200433) ; T5 0,050606+-3,5e-5 et 0,050552+-3,5e-5 (moteur 0,0506042), marge a 0,05 = 16 ET ; T8 simulation brute 0,005673+-5,3e-5 (moteur 0,0056935).
- L+ (marche aleatoire, quantiles simules) 0,58981+-0,00025 vs 0,5899180 moteur.
- T4 a10: 0,1062(-0,95) 0,0737 0,0539 0,0176 0,0056 0,0018 0,00056 -> 6 points sous alpha de -0,98 a la garde OK.
- T5 a05: 0,402 a -0,999 ; 0,1057 a la garde OK. coef T8: 1,2186/1,2188/1,2188 ; 1,8145/1,8152/1,8153 OK.
## Demonstration D-16: tient (couplage Sigma^1/2 e ; DW continue en v_T ; d* interieur au support ; p continue ; cv dominee). Reserve: "presque surement" suppose un couplage ; "tout T>=6 mesure" borne aux T mesures.
## Pistes de constats
- AS-a (D-26/D-25): textes T-1/T-2 du moteur disent encore "(puissance non mesuree)" (R/engine.R:5827, 5843) et "une p de famille faible signale qu'au moins une hypothese de la famille est mise en cause" ; le tex dit puissance mesuree sous plans, le plus souvent faible, familles non specifiques (l. 19828-19830, 19930-19933, 22938-22940). Decision a reconfirmer.
- mineur: "prix en puissance lu en exces sur le niveau" (l. 19933-19937): comparaison d'exces a niveaux differents (plafond de U), +0,667 contre +0,632 est un effet de plafond.
- a verifier: comptage "six cellules" >= 0,5 ; "le plus souvent faible" ; M1/DCAL 0,560 substantielle (borne basse CP ?) ; classes sans correction de multiplicite.
- a verifier: D-21 Grubbs (verdict OK a B=999 vs indecidable) ; D-20 valeur graine dossier seulement au suivi ; D-33 ; D-19 seuil 0,70.
