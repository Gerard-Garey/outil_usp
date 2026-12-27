# Scripts de mesure de l'étape 7 (26/12/2026)

Versés tels que les agents les ont écrits, pour servir de cas de test aux branches du plan de correction (`../architect-4-plan-etendu.md`, § 6). Ils ne font partie d'aucune batterie. Leurs entrées sont versées avec eux, ou se refont (tableau ci-dessous). Leurs chemins absolus renvoient au répertoire temporaire de la session du 26/12/2026 : ils sont à adapter avant tout rejeu. Ils n'ont pas été relancés lors du versement.

| Dossier | Auteur | Objet | Branche qui s'en sert |
|---|---|---|---|
| `lot-3/`, `lot-9/` | `audit` | mutants du moteur | C2-1 |
| `lot-4/`, `actuary-6/` | `audit`, `actuary` | classeurs forgés | C2-3 |
| `lot-6/` | `audit` | navigation dans l'application ; valeurs (`valeurs.R`) | C2-4, C2-5 |
| `interface/` | `app-review` | scénarios et mesures au navigateur | C2-5 |

## Entrées

| Script | Entrée | Comment l'obtenir |
|---|---|---|
| `lot-9/mutants.R`, `mutants2.R`, `mutants.sh` | copies mutées du moteur (`mut_<nom>/`) | sept fichiers `lot-9/mut_<nom>.patch`, une ligne changée chacun, à appliquer (`git apply`) dans une copie du dépôt à `bc2c0a61`, moteur au md5 `028bd6e0…`. N9-3 en emploie quatre : `inverse_y`, `theta`, `jack_sigma`, `graine_lr` |
| `lot-6/valeurs.R` | `commun.R`, `cas.rds` | `commun.R` est versé ; `cas.rds` (1,3 Mo) est produit par `lot-6/construire.R` |
| `lot-6/nav*.js` | journal des appels de `run_engine()` | application lancée par `lot-6/lancer.R`, `lancer2.R` ou `lancer3.R` (dossier de la copie et port en arguments) |
| `actuary-6/forge.py` | `temoin.xlsx`, écrit par LibreOffice | versé ; créer un dossier `x/` pour les sorties |
| `interface/*` | `trapeze_degenere.csv`, plotly.js 2.11.1, dossier `sortie/` | le CSV est versé ; paquet npm `plotly.js-dist-min` 2.11.1 ; `sortie/` se crée vide et reçoit les PDF |
