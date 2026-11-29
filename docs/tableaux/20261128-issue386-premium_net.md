# Tableau avant / après — référence `premium_net` (issue #386)

- Date : 2026-11-28
- Plateforme : R version 4.3.1 (2023-06-16), Linux
- Commande : `Rscript tests/regenerer_et_rendre_compte.R premium --attendu '^bootstrap\$z_boot_regime' --attendu '^plots_data\$enveloppes_regime' reserve1 --attendu '^bootstrap\$z_boot_regime' --attendu '^plots_data\$enveloppes_regime' premium_ii6 --attendu '^bootstrap\$z_boot_regime' --attendu '^plots_data\$enveloppes_regime' premium_net --attendu '^bootstrap\$z_boot_regime' --attendu '^plots_data\$enveloppes_regime' premium_interieur --attendu '^bootstrap\$z_boot_regime' --attendu '^plots_data\$enveloppes_… (527 car.)`
- Motifs attendus : `^bootstrap\$z_boot_regime`, `^plots_data\$enveloppes_regime`
- Exécution à plusieurs cas (M33) : `premium`, `reserve1`, `premium_ii6`, `premium_net`, `premium_interieur`, chacun avec ses motifs ; tout ou rien ; batteries relancées une seule fois, après le dernier cas
- Comparateur : `comparer_objets()` (tests/outils_tests.R), seuil 0 pour lister, seuil 1e-06 pour juger ; `INSTABLES` non neutralisé

**Synthèse** : 58055 feuille(s) dans l'ancienne référence, 58060 dans le résultat recalculé ; 5 non strictement identique(s) (dont 5 en écart au seuil 1e-06, 5 ajoutée(s), 0 supprimée(s)), toutes désignées par les motifs attendus ; 58055 feuille(s) identique(s) au bit près ; écart numérique maximal 0.000e+00.

Nœuds de structure modifiés (type ou attributs) : `bootstrap`, `plots_data`, `bootstrap$z_boot_regime`, `plots_data$enveloppes_regime`, `plots_data$enveloppes_regime$variante`, `plots_data$enveloppes_regime$motif`, `plots_data$enveloppes_regime$qq`, `plots_data$enveloppes_regime$spread`

| Feuille | Avant | Après | Écart | Mesure |
|---|---|---|---|---|
| `bootstrap$z_boot_regime` | (absente) | (absent) |  | ajoutée (absente avant) |
| `plots_data$enveloppes_regime$variante` | (absente) | V1 |  | ajoutée (absente avant) |
| `plots_data$enveloppes_regime$motif` | (absente) | delta estime au bord |  | ajoutée (absente avant) |
| `plots_data$enveloppes_regime$qq` | (absente) | (absent) |  | ajoutée (absente avant) |
| `plots_data$enveloppes_regime$spread` | (absente) | (absent) |  | ajoutée (absente avant) |

## Batteries

- `Rscript tests/test_reproductibilite.R` : code de sortie 0
  - `premium     sigma_USP = 0.1114524114  (20 s)`
  - `CONFORME : 58060 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve1    sigma_USP = 0.1073524114  (18 s)`
  - `CONFORME : 58059 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2    sigma_USP = 0.0497764613  (31 s)`
  - `CONFORME : 18746 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_ii6 sigma_USP = 0.1483524114  (18 s)`
  - `CONFORME : 58060 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_net sigma_USP = 0.1032524114  (18 s)`
  - `CONFORME : 58060 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `premium_interieur sigma_USP = 0.0871308679  (32 s)`
  - `CONFORME : 66149 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `reserve2_trapeze sigma_USP = 0.0475797067  (28 s)`
  - `CONFORME : 18573 feuille(s), 0 non strictement identique(s), 0 en ecart au seuil 1e-06 ; ecart maximal 0.000e+00`
  - `OK : reproductibilite et non-regression verifiees pour 7 cas.`
- `Rscript tests/test_unitaires.R` : code de sortie 0
  - `TOTAL : 4529 assertions, 4529 ok, 0 echec(s), 0 echec(s) attendu(s) (defauts connus), 0 succes inattendu(s)`
  - `OK`
