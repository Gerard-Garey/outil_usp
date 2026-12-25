*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Relecture bornée de la reprise de #662 (`w662`, non commité)

**Conclusion : conforme.** M1, m1 et m2 sont levés, sans nouveau constat. Je n'ai rien écrit dans `w662`. Par rapport à mon premier passage, seuls quatre fichiers ont changé : `p_conditionnelle_regime_t8.R`, `calibration_mc_t8.R`, `test_outillage_mesure.R`, et les commentaires de l'en-tête du premier.

## M1 : levé
Le contrôle est appelé une fois, avant tout calcul (`tests/p_conditionnelle_regime_t8.R`, l. 2796-2804), sur le brut J1 de #221. Un brut introuvable arrête aussi le script (lu, non exécuté). Les deux appels d'origine restent en place.

| Cas exécuté | Avant | Maintenant |
|---|---|---|
| **H0, remplacement à effectif constant** (`supFr` devient `supFx`, `premium.rds` refait) | code 0, « Bilan : OK » | **code 1 en 1 s**, `supFx` nommée |
| **H0, liste périmée** (`Fantome`, absente du catalogue) | code 0, « Bilan : OK » | **code 1 en moins de 1 s**, « perimee, absente du catalogue : Fantome » |
| H0, liste périmée dans l'autre sens (`supFr`, présente au brut) | non testé | code 1, message exact |
| H0, ajout net (`Nouvelle`) | code 1 après tout le calcul | code 1 en 1 s, statistique nommée |
| `--jeu J3` et `--debit`, remplacement | J3 non contrôlé (lu) ; `--debit` non testé | code 1, `supFx` nommée |
| **H0 normal** | OK | **code 0, « Bilan : OK », `INTEGRITE OK`** (47 s) |
| `--jeu J1` et `--prevol --jeu J3` normaux | OK | code 0 |

`--combiner` n'appelle pas le contrôle. C'est sans conséquence : il ne calcule rien et ne relit que des tranches, qui passent désormais toutes par le contrôle.

## m1 : levé
- **`tests/calibration_mc_t8.R`** : le diff ne contient que des lignes de commentaire (filtre exécuté, aucune autre ligne).
- **`tests/p_conditionnelle_regime_t8.R`** : la phrase « J1 et J2 ne le sont plus » a disparu et l'en-tête (t2) décrit bien les points d'appel.
- Aucune mention « plus executable » ne reste dans les trois scripts de mesure.

## m2 : levé
Le cas à effectif constant est ajouté. Avec la garde `setequal()` retirée, ce test échoue (9 sur 10) ; avec le code livré, 10 sur 10.

## Tests rejoués sur `w662`
- `test_outillage_mesure` : 114/114.
- `test_affichage_regime_t8` : 74/74.
- `test_copies_fk` : 27/27.
- Non rejoués : `test_garde_ecrasement`, la batterie unitaire complète et `test_reproductibilite.R` (`R/` n'est pas touché).

## Reste ouvert
- **Hors périmètre, à porter au mainteneur** : `tests/conservatisme_interieur_t8.R:1021` s'arrête toujours à cause de Bartels (premier rapport).
- m3 n'appelait pas d'action une fois M1 corrigé : clos.
- Aucune question pour `actuary`.

