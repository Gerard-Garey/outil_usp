# Mesures des relecteurs, étape 4

Scripts et sorties des consultations de la relecture de fond, versés tels qu'exécutés le 31/12/2026 au moteur de md5 `628769146d46e15757a2a46365c1a0d4`. Chemins de session compris : ils ne se relancent pas sans adaptation.

- `actuary-2/` : taux de rejet de Mann-Kendall sachant π̂ constant à T = 8 et T = 13 (`mesure1`), tailles exactes et ex æquo (`mesure2`), pour AP-1.
- `actuary-4/` : identité du carré et du trapèze 8 × 7, recomptages, pour D-93 à D-95, D-102 et D-107.
- `actuary-3/` : lignes et colonnes masquées d'un classeur (`mk.py`, `mk2.py`, `m1.R`, `m6.R`), `integer64` et vecteurs contre `v4.0.0` (`m2.R` à `m5.R`), pour AL-1 et AL-2.
- `session/` : rejeu d'AL-1 par la session principale sur les classeurs d'`actuary-3`. Sortie : témoin, 8 années, σ_USP 0,1114524114 ; deux lignes masquées, 10 années, 0,1198444416 ; filtre, 16 années, 0,1985377623 ; aucun avertissement de lecture. `tests/couverture_ic_sigma_mw_t8.R --essai`, rejoué aussi : « INTEGRITE ECHEC : 10 » (64 s).

# Mesures de l'étape 9 (01/01/2027)

Scripts versés tels qu'exécutés, chemins de session compris ; classeurs, images et PDF d'essai non versés. Dans les rapports `coder-6` et `coder-7`, seuls les pieds des commits proposés ont été retirés.

- `coder-6/`, `audit-8/`, `app-review-3/`, `actuary-10/` : lot A (#769, #770, #772), moteur de md5 `7de1b82b34770ee2c8bc5d91e3c87927` ; `actuary-10/m3.R` et `x3.py`, formules matricielles, moteur `c7ca0fb16bbbb58f39a1edbf938a860b`.
- `coder-7/`, `audit-7/`, `actuary-9/` : lot B (#764, #771), moteurs `dd9f6f07aa416d609ae1f80b63891223`, puis `3a07c6041b1b2d42bb4a5df9c7d5c098` après la reprise.
- `actuary-11/` : avis sur les mentions « sans script versionné » (#754) et la rubrique 7 de `mw:m3cor` (#751), moteur `cbd59529e7d67799b9bcbafb09c8a317` ; se lancent depuis la racine du dépôt.
- `docwriter-1/` : mesures du passage de documentation, moteur `3a07c6041b1b2d42bb4a5df9c7d5c098`. `mk13_12000.R`, Mann-Kendall à T = 13 sur 12 000 jeux (#753 ; `mk13_1402.R`, même flux arrêté à l'effectif d'`actuary-2`) ; `tailles.R`, tailles exactes ; `t749.R`, `t764.R`, `t771.R`, `t1.R` à `t3.R`, lecture des fichiers et paramètres en `integer64`, sur les classeurs de `gen749.py`, `genm.py`, `gmel.py`, `x3.py` ; `m751b.R`, `foc.R`, `multi.R`, rubriques reprises par #751 et #754. Les scripts d'`actuary-11` et de `quinze.R` ont été relancés tels quels.
- `actuary-12/` : validation du passage de documentation ; réplication de Mann-Kendall à T = 13 sur une autre graine (`mk13b.R`), fonctions comparées entre deux moteurs (`cmpf.R`), exports CSV et années à 0 (`v1.R`, `mkx.R`, `l.R`, `f.py`, `g.py`).
- `actuary-13/` : relecture de la reprise ; classeur réenregistré par LibreOffice à dernière année restée à 0 (`w.py`, `m2.R`, `m3.R`), types des lignes M1 à M3 (`m.R`).
- `regulatory-6/` : année supprimée dans le fichier, sans trace (`m.R`, recopié de la commande exécutée, le fichier ayant été remplacé ensuite par un homonyme).
- `app-review-4/` : revue finale de l'interface au navigateur ; captures, rapports et PDF non versés.
- `audit-9/` : revue finale du code ; interactions entre #764, #770 et #771, ancien et nouveau moteur comparés par `identical()`.
- `regulatory-7/` : veille du 01/01/2027, requêtes et relevés (Office des publications, bases LEGI et JORF).

Les SHA cités par les rapports `docwriter-1` et `architect-4` sont ceux des clones de travail des agents ; les commits ont été repris à contenu identique sous d'autres SHA (`git log 49598091..9b8472e9`).
- `audit-10/`, `app-review-5/` : correction de l'interface (#773), `app.R` de md5 `8d6c1c0e7fa84ea9a87206e6809c851d`.
- `actuary-14/` : visa de la calibration du 01/01/2027 (#677) ; comparaison avec la mesure du 26/12, rejeu de la réplication 96 à quatre états du moteur, mécanisme, recomptage.
