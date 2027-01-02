# Audit de version, étape 7, lot MC : outillage de tests et de preuve

**Conclusion : conforme avec réserves.** Rien de bloquant, aucun σ_USP ni verdict touché.
- Un défaut, MC-1, est à corriger **avant le gel** : il est dans `ci.yml`.
- Une décision, MC-2, est à reconfirmer.
- 56 mutations exécutées, un seul survivant réel : m-1.

Copie auditée : `/tmp/claude-0/s/250433500012/scratchpad/aud7c`, tête `927a4400`, `R/engine.R` md5 `24daec70…`. Rien écrit dans `/home/user/outil_usp`.

## Pour le gel et l'étiquette (#678)

Aucun empêchement trouvé dans ce que j'ai pu exécuter :

| Vérification | Résultat |
|---|---|
| Pose de `v4.1.0` sur un origin local, par `poser_etiquettes.sh`, puis par le repli | code 0 les deux fois ; `v3.1.0` et `v4.0.0` laissées en place |
| `calibration_mc_t8.R --essai`, J1 et J2 (relance #677) | `INTEGRITE OK`, md5 du moteur et des outils imprimés |
| Protection réelle de `main` contre `.github/ruleset-main.json` | identiques |
| Contrôle des mots-clés sur la branche et le corps de #748 | 36 commits, aucun écart |
| Tableau visé #749 rejoué | lignes de résultat identiques, `CONTROLES OK` |

Rien n'a pu être vérifié sous Windows (MC-2).

## 1. Couverture

**Lus en entier**
- `.github/workflows/ci.yml` et `etiquettes.yml`, les trois scripts de pose et de garde des étiquettes, le ruleset.
- `controle_handoff.sh`, `fiches_jumelles.sh`.
- `tests/juger_batterie_windows.R` (sauf la fin du programme principal), `tests/test_unitaires.R`, `tests/unitaires/outils_unitaires.R`, `test_fraicheur_preuves.R`, `test_transmission_arguments.R`, `tests/tableau_levee_mw04.R`.

**Lus en partie**
- `circuit-technique.js` (batteries et décisions), `outils_tests.R` (cas, comparateur, garde).
- `tableau_perequation_entiere.R` (sans la fin des cas négatifs), `tableau_series_ts.R` (sans la mise en page).
- `tableau_lecture_fichiers.R` (en-tête, cadre, #749), `tableau_p_values_et_lois.R` (en-tête, #715, #712, #713).
- `test_garde_etiquettes.R`, `test_garde_ecrasement.R`, `test_juger_batterie_windows.R`.
- Diff seul : concordance, contrôle ND, patch, régénération, scripts de mesure, #762.

**Non couverts**
- Windows ; job openxlsx/zip ; `references.yml` (inchangé).
- Batteries complètes et relevé de #702 (à la session) ; `niveau_mw_trapeze_t8.R` (décision déjà prise).

**Mutations** (posées une à une, test relancé, fichier restauré)

| Objet | Vues / posées |
|---|---|
| Juge Windows | 18 / 18 |
| Pose, garde et repli des étiquettes | 21 / 21 |
| Fraîcheur de #702 | 8 / 8 |
| `echec_attendu()`, `proche()` | 2 / 2 |
| Transmission des arguments | 3 / 6 (D-153) |
| Garde d'écrasement d'un script de tableau | 0 / 1 (m-1) |

**Autres exécutions**
- Fichiers de test ciblés : verts, sauf la fraîcheur, attendue.
- 13 fichiers en mode **séquentiel** (celui de Windows, que la CI ne joue jamais) : 1 363 assertions, 0 échec.
- `tableau_levee_mw04.R` et `tableau_refus_xiv1.R` : `CONTROLES OK`.
- 12 essais courts de scripts de mesure : code 0.
- `controle_handoff.sh` : 9 cas. Contrôles des fiches et des fichiers sensibles : cas négatifs refusés.

**Verdict par décision**

| N° | Verdict |
|---|---|
| D-23 | confirmée : SHA et md5 figés contrôlés dans les six scripts ; la recette de rejeu incomplète est déjà un mineur laissé |
| D-24 | confirmée (CV-15) : tous les moteurs « avant » sont des ancêtres de `main` |
| D-32 | confirmée : `--essai` du script imbriqué et de celui de #762, `INTEGRITE OK` |
| D-89 | confirmée par lecture : liste fermée, chaque substitution doit agir une fois |
| D-90 | confirmée (CV-13) : 8 mutations vues |
| D-91 | confirmée : critère daté présent dans #678 |
| D-120 | confirmée : les 14 et les 16 valeurs en dur sont celles des tableaux versés |
| D-131 | confirmée par exécution de la fonction |
| D-140 | confirmée : fiche sans `model` et cinq fichiers sensibles refusés |
| D-144, D-146, D-147 | confirmées ; D-144 : voir MC-2 pour le moment du premier essai |
| D-150 | confirmée : 12 mutations du repli vues |
| D-151 | **MC-1** |
| D-152 | confirmée : renommage et nom accentué essayés |
| D-153 | confirmée : le barème non transmis aux deux validations échappe à ce fichier, mais `test_calibration.R` le voit ; `alpha` des contrôles A est un argument jamais lu, connu |
| D-154 | confirmée : les ajouts sans cas négatif sont nommés dans l'en-tête |
| D-155 | confirmée : cinq options mal formées refusées |
| D-156 | confirmée |
| D-157 | confirmée : rejeu exécuté |
| D-158 | confirmée pour les scripts à `--ecrire` ; réserve m-1 |
| D-160 | confirmée : md5 imprimés par l'essai |
| D-193 | confirmée : une référence en trop fait échouer les trois fichiers |
| D-194 | confirmée : les sauts sont aussi écrits « [saute] » |
| D-195 | confirmée ; limite connue : le rendu au navigateur n'est pas rejoué |
| D-198 | confirmée par le rejeu de #749 |

## 2. Constats de version

### MC-1 — Une PR qui ne change que le README reste verte, puis casse `main`

- **Nature** : défaut, majeur par parité avec CV-53, à la limite du mineur. **Importance** : normale.
- **Objet** : D-151 ; `.github/workflows/ci.yml:73` ; `tests/unitaires/test_application.R:708-727`.
- **Constat** : CV-53 voulait que tout chemin lu par un test déclenche les tests. Le filtre date du 28/12 (`b6fd3428`). Le lendemain, `a2116ea1` a fait lire et exécuter `README.md` par `test_application.R`, sans l'ajouter au filtre. C'est le seul chemin du dépôt lu par les tests que le motif omet (recensement statique).
- **Preuve** :
  - étape « Filtre des chemins » extraite et exécutée sur un commit qui ne touche que `README.md` : `moteur=false latex=false` ;
  - `engine_lire_csv(` remplacé par `read.csv(` dans le README : `test_application.R` rend le code 1, `[ECHEC] README, "Usage sans Shiny"…`, 198 sur 199.
- **Effet** :
  - « Tests du moteur » est sauté, donc passant, la PR se fusionne et `main` devient rouge. Aucun résultat touché.
  - Une correction de `ci.yml` après la fusion qui clôt la version ferait refuser l'étiquette (workflows de la cible différents de ceux de `main`), d'où le besoin d'agir avant.
- **Solutions** :
  1. ajouter `README\.md$` au motif, et le dire au commentaire ;
  2. la même chose, avec un test qui confronte le motif aux chemins lus ;
  3. maintenir.
- **Avis** : (1), sur cette branche.

### MC-2 — La batterie unitaire sous Windows, condition du gel, ne sera essayée qu'au gel

- **Nature** : décision à reconfirmer (D-144, #678 ; visite unique au poste décidée le 26/12). **Importance** : normale.
- **Constat** : rien n'est faux, mais le contexte a changé.
  - Dernière batterie unitaire Windows versée : 27/11/2026, 63 fichiers, 4 611 assertions, environ 31 minutes.
  - Aujourd'hui : 79 fichiers, 6 363 assertions (décompte de la session).
- **Preuve** :
  - comparaison des en-têtes `== test_…` de `docs/revues/20261126-jalon-3.1.1/poste-windows/information-main/sortie_test_unitaires.txt` avec `tests/unitaires/` : 16 fichiers nouveaux ;
  - deux seulement ont tourné au poste depuis (`test_bartels`, `test_perequation`, le 30/11). Les 14 autres jamais, dont lecture CSV, intégrité des classeurs, séries `ts`, transmission, étiquettes et juge ;
  - l'ADR 0006 (l. 259) dit que rien du juge n'a été exécuté sous Windows.
- **Effet** : un échec de portabilité découvert au gel oblige à toucher `tests/` ou `R/`. Il faut alors refaire la batterie et revoir la correction ; si `R/engine.R` change, le relevé de #702, et la relance #677 si son empreinte sans commentaires change.
- **Solutions** :
  1. maintenir une seule exécution, au gel ;
  2. lancer une fois `Rscript tests/test_unitaires.R` au poste dès que les corrections de la seconde séance sont entrées, avant la revue finale, sans relevé formel ;
  3. la même chose, avec le relevé complet passé au juge.
- **Avis** : (2). Je n'ai trouvé aucune construction manifestement non portable à la lecture.

## 3. Défauts mineurs

Aucun ne touche σ_USP, un verdict ni la conformité.

- **m-1** `tests/unitaires/test_garde_ecrasement.R:309-397` : la complétude ne cherche que `"--ecrire"`. Les six scripts `tests/tableau_*.R`, qui écrivent les tableaux visés par `--sortie`, n'y figurent pas.
  - Preuve : appel à `garde_ecrasement()` retiré de `tableau_lecture_fichiers.R`, test toujours vert (code 0) ; le script écrase alors `docs/tableaux/20261231-issue749-…md` sans `--remplacer` (md5 `df63f0d1…` devenu `cb1d9751…`, provenance et durée seules changées).
  - Les six gardes sont présentes aujourd'hui et git montrerait l'écrasement. CV-46, de même nature, avait été classé majeur : à la session de trier.
- **m-2** #678, liste pour le message de l'étiquette : « refus nouveaux de fichiers (#717 à #721…) » est inexact. #721 est l'inverse : un refus devenu une lecture (PR #743). À corriger avant le gel, l'étiquette ne se réécrivant pas.
- **m-3** `tests/durees_unitaires.tsv` : dix fichiers de test hors table. Les lots de la CI durent 6 min 13, 8 min 57 et 11 min 39 (`d88a38f3`), loin des « moins de 30 s d'écart » de D-161. Le « 4 à 5 min » par lot de `ci.yml` est périmé. Le délai de 30 min reste large.
- **m-4** `tests/unitaires/test_rapport_html.R:4311`, `4448`, `4453` : trois blocs plotly sautent sans écrire « [saute] ». D'autres blocs du fichier le signalent dans le même cas.

**Questions pour `actuary`** : aucune.

## Scripts de mesure à verser

`/tmp/claude-0/s/250433500012/scratchpad/aud7c/_audit/a_verser/` :
- `muter.py`, `m_juge.py`, `m2.py`, `m_fr.py` : mutations ;
- `m3.sh`, `m4.sh`, `m5.sh` : essais, mode séquentiel, rejeux ;
- `filtre.sh`, `partielle.js`, `vise.R`, `bar.R` ;
- les sorties `.txt`.

Les chemins de session y sont en dur.
