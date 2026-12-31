# Mesures des relecteurs, étape 4

Scripts et sorties des consultations de la relecture de fond, versés tels qu'exécutés le 31/12/2026 au moteur de md5 `628769146d46e15757a2a46365c1a0d4`. Chemins de session compris : ils ne se relancent pas sans adaptation.

- `actuary-2/` : taux de rejet de Mann-Kendall sachant π̂ constant à T = 8 et T = 13 (`mesure1`), tailles exactes et ex æquo (`mesure2`), pour AP-1.
- `actuary-4/` : identité du carré et du trapèze 8 × 7, recomptages, pour D-93 à D-95, D-102 et D-107.
- `actuary-3/` : lignes et colonnes masquées d'un classeur (`mk.py`, `mk2.py`, `m1.R`, `m6.R`), `integer64` et vecteurs contre `v4.0.0` (`m2.R` à `m5.R`), pour AL-1 et AL-2.
- `session/` : rejeu d'AL-1 par la session principale sur les classeurs d'`actuary-3`. Sortie : témoin, 8 années, σ_USP 0,1114524114 ; deux lignes masquées, 10 années, 0,1198444416 ; filtre, 16 années, 0,1985377623 ; aucun avertissement de lecture. `tests/couverture_ic_sigma_mw_t8.R --essai`, rejoué aussi : « INTEGRITE ECHEC : 10 » (64 s).
