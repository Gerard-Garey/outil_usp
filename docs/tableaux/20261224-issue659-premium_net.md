# Tableau avant / après — référence `premium_net` (issue #659)

- Date : 2026-12-24
- Plateforme : R version 4.3.1 (2023-06-16), Linux
- Commande : `Rscript tests/regenerer_et_rendre_compte.R premium --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$' reserve1 --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$' premium_ii6 --attendu '^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$' --attendu '^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detai… (847 car.)`
- Motifs attendus : `^tests\[\[31\]\]\$(type|loi|p_retenue|nature_p|verdict|detail|sens)$`, `^tests\[\[(52|54)\]\]\$(estim|p_mc|err_mc|detail)$`
- Exécution à plusieurs cas (M33) : `premium`, `reserve1`, `premium_ii6`, `premium_net`, `premium_interieur`, chacun avec ses motifs ; tout ou rien ; batteries relancées une seule fois, après le dernier cas
- Comparateur : `comparer_objets()` (tests/outils_tests.R), seuil 0 pour lister, seuil 1e-06 pour juger ; `INSTABLES` non neutralisé

**Synthèse** : 58061 feuille(s) dans l'ancienne référence, 58061 dans le résultat recalculé ; 15 non strictement identique(s) (dont 15 en écart au seuil 1e-06, 0 ajoutée(s), 0 supprimée(s)), toutes désignées par les motifs attendus ; 58046 feuille(s) identique(s) au bit près ; écart numérique maximal 2.500e-01 (relatif, `tests[[52]]$estim`).

| Feuille | Avant | Après | Écart | Mesure |
|---|---|---|---|---|
| `tests[[31]]$type` | test | diagnostic |  | non numerique |
| `tests[[31]]$loi` | loi de permutation EXACTE de RVN (T <= 9, sans ex aequo ; e… (84 car.) | loi de permutation EXACTE de RVN sur les T! ordres (T <= 9,… (74 car.) |  | non numerique |
| `tests[[31]]$p_retenue` | 0.4703373016 | \<NA\> |  | non fini |
| `tests[[31]]$nature_p` | exacte | \<NA\> |  | non numerique |
| `tests[[31]]$verdict` | OK | INFO |  | non numerique |
| `tests[[31]]$detail` | delta estime a la borne 1 : pi_t constant rend les residus … (468 car.) | Compare les rangs des residus standardises d'annees success… (280 car.) |  | non numerique |
| `tests[[31]]$sens` | ne pas rejeter | \<NA\> |  | non numerique |
| `tests[[52]]$estim` | 4 | 3 | 2.500e-01 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$p_mc` | 0.35 | 0.316 | 9.714e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$err_mc` | 0.01509065034 | 0.01470919306 | 2.528e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[52]]$detail` | …om) : [DW, LB2, Runs, Bartels], voir aussi "p globale (minP,… (353 car., 1re différence au car. 278) | …om) : [DW, LB2, Runs], voir aussi "p globale (minP, lecture … (344 car., 1re différence au car. 278) |  | non numerique |
| `tests[[54]]$estim` | 18 | 17 | 5.556e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$p_mc` | 0.136 | 0.131 | 3.676e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$err_mc` | 0.01084535023 | 0.01067487484 | 1.572e-02 | relatif, au-delà du seuil 1e-06 |
| `tests[[54]]$detail` | …e, compte tenu des 18 tests et de leur dependance (p plug-in… (385 car., 1re différence au car. 155) | …e, compte tenu des 17 tests et de leur dependance (p plug-in… (385 car., 1re différence au car. 155) |  | non numerique |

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
