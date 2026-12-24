# Tableau avant / après — référence `premium_interieur` (issue #659)

- Date : 2026-12-24
- Plateforme : R version 4.3.1 (2023-06-16), Linux
- Commande : `Rscript tests/regenerer_et_rendre_compte.R premium --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$' reserve1 --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$' premium_ii6 --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detai… (847 car.)`
- Motifs attendus : `^tests\[\[31\]\]\$(type|p_retenue|nature_p|verdict|detail|sens|p_min_mc)$`, `^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$`
- Exécution à plusieurs cas (M33) : `premium`, `reserve1`, `premium_ii6`, `premium_net`, `premium_interieur`, chacun avec ses motifs ; tout ou rien ; batteries relancées une seule fois, après le dernier cas
- Comparateur : `comparer_objets()` (tests/outils_tests.R), seuil 0 pour lister, seuil 1e-06 pour juger ; `INSTABLES` non neutralisé

**Synthèse** : 66150 feuille(s) dans l'ancienne référence, 66150 dans le résultat recalculé ; 15 non strictement identique(s) (dont 15 en écart au seuil 1e-06, 0 ajoutée(s), 0 supprimée(s)), toutes désignées par les motifs attendus ; 66135 feuille(s) identique(s) au bit près ; écart numérique maximal 1.667e-01 (relatif, `tests[[52]]$estim`).

| Feuille | Avant | Après | Écart | Mesure |
|---|---|---|---|---|
| `tests[[31]]$type` | test | diagnostic |  | non numerique |
| `tests[[31]]$p_retenue` | 0.526 | \<NA\> |  | non fini |
| `tests[[31]]$nature_p` | Monte-Carlo (bootstrap parametrique, conditionnel au regime… (86 car.) | \<NA\> |  | non numerique |
| `tests[[31]]$verdict` | OK | INFO |  | non numerique |
| `tests[[31]]$detail` | …s'applique donc pas et la p-value de Monte-Carlo, simulee so… (547 car., 1re différence au car. 190) | …s'applique donc pas (p exacte non attribuee). Compare les ra… (495 car., 1re différence au car. 190) |  | non numerique |
| `tests[[31]]$sens` | ne pas rejeter | \<NA\> |  | non numerique |
| `tests[[31]]$p_min_mc` | 0.002 | \<NA\> |  | non fini |
| `tests[[52]]$estim` | 6 | 5 | 1.667e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$p_mc` | 0.46 | 0.423 | 8.043e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$err_mc` | 0.01576859691 | 0.01563058909 | 8.752e-03 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$detail` | …) : [DW, LB2, Runs, Bartels, DWr, Runsr], voir aussi "p glob… (365 car., 1re différence au car. 280) | …) : [DW, LB2, Runs, DWr, Runsr], voir aussi "p globale (minP… (356 car., 1re différence au car. 280) |  | non numerique |
| `tests[[54]]$estim` | 23 | 22 | 4.348e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$p_mc` | 0.653 | 0.65 | 4.594e-03 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$err_mc` | 0.01506047203 | 0.01509065034 | 2.004e-03 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$detail` | …e, compte tenu des 23 tests et de leur dependance (p plug-in… (385 car., 1re différence au car. 155) | …e, compte tenu des 22 tests et de leur dependance (p plug-in… (385 car., 1re différence au car. 155) |  | non numerique |

## Batteries

- `Rscript tests/test_reproductibilite.R` : code de sortie 0
  - `premium     sigma_USP = 0.1114524114  (17 s)`
  - `CONFORME : 58061 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve1    sigma_USP = 0.1073524114  (15 s)`
  - `CONFORME : 58060 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2    sigma_USP = 0.0497764613  (25 s)`
  - `CONFORME : 18747 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_ii6 sigma_USP = 0.1483524114  (15 s)`
  - `CONFORME : 58061 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_net sigma_USP = 0.1032524114  (15 s)`
  - `CONFORME : 58061 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_interieur sigma_USP = 0.0871308679  (26 s)`
  - `CONFORME : 66150 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2_trapeze sigma_USP = 0.0475797067  (22 s)`
  - `CONFORME : 18574 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `OK : reproductibilite et non-regression verifiees pour 7 cas.`
- `Rscript tests/test_unitaires.R` : code de sortie 0
  - `TOTAL : 4783 assertions, 4783 ok, 0 echec(s), 0 echec(s) attendu(s) (defauts connus), 0 succes inattendu(s)`
  - `OK`
