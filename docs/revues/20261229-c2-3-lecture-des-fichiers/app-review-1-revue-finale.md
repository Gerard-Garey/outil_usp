# Revue finale complète de l'interface : C2-3, PR #743 (#717 à #721)

> *Rédigé par l'agent app-review (IA), 29/12/2026.*

## Verdict

**Conforme : aucun constat bloquant ni majeur.** Cinq mineurs, dont deux déjà présents sur `main`. Du point de vue de l'interface, rien ne s'oppose à la sortie du brouillon. Je ne propose aucune issue.

**Un mineur à montrer au mainteneur.** Un classeur de plusieurs feuilles lu **au démarrage** ne nomme pas la feuille lue (constat m1). L'issue #720 dit « à l'import », ce qui est tenu ; la ligne CV-28 de la feuille de route dit « dès qu'il y en a plusieurs ».

## Périmètre et méthode

- **État relu** : clone `revue-app`, `R/engine.R` md5 `9856af1a5ff78912da4859c8cf736a16`, `app.R` md5 `b11ee91f19ab60fa248c306df8512b8b`. Clone intact après la revue (`git status` vide).
- **Lu** :
  - diff `main...HEAD` d'`app.R` et de `README.md` en entier ; `R/display_helpers.R` n'est pas modifié ;
  - `lire_tableau()`, l'observateur d'import, `charger_ln()`, `charger_mw()`, `texte_refus_import()`, `statut_ui()` ;
  - les parties du moteur qui produisent les motifs ;
  - le diff de `test_application.R` et le début de celui de `test_application_partie_2.R`. Les autres tests n'ont pas été relus.
- **Mesuré** : Chromium par Playwright, application réelle (`shiny` et `plotly` présents).
  - Tous les scénarios à 1 280 px ; 960 et 1 600 px pour l'aide et les motifs les plus longs.
  - 24 fichiers d'essai et trois démarrages avec fichier d'échange.
  - `main` lancée à côté pour distinguer l'ancien du nouveau.
- **Non fait** : batterie de tests (consigne), Windows, fichiers produits par Excel lui-même, extension `.xlsm`. Les classeurs d'essai viennent d'`openpyxl` et de LibreOffice 24.2.

## Scénarios demandés

| # | Fichier | Ce que voit l'utilisateur | Données courantes | Avis |
|---|---|---|---|---|
| 1 | CSV sain | « 8 annees importees depuis s1_sain.csv (CSV). » | remplacées | conforme |
| 1 | CSV, guillemet isolé (`5" tuyau`) | refus, motif du moteur, ligne 6 citée. `main` importait **5 années sur 8 sans message** | conservées | conforme |
| 1 | CSV : point-virgule, virgule décimale, UTF-16, note de deux lignes | refus, motif du moteur propre à chaque cas | conservées | conforme |
| 1 | CSV vide | refus, message fixe, aucune erreur R brute | conservées | conforme |
| 2 | Triangle 8 x 6 sans en-tête | refus ; en-têtes lus cités, remède donné | conservées | conforme |
| 2 | Colonne d'années titrée « annee » | refus ; « de 2017 a 2024 » cité, remèdes donnés | conservées | conforme |
| 2 | Colonnes en millésimes | importé, statut orange, avertissement « verifier que le triangle n'est pas transpose » | remplacées | conforme |
| 2 | Triangle carré transposé, colonnes en millésimes | importé avec le même avertissement ; σ_USP 0,1508 au lieu de 0,0719 | remplacées | conforme à la limite annoncée |
| 3 | Classeur dont un octet est altéré ; classeur tronqué | refus ; partie en cause et conseil pour le premier, « la fin de l'archive manque » pour le second | conservées | conforme |
| 4 | Première feuille masquée | refus nommant « Ancienne version ». `main` importait ses 8 années | conservées | conforme |
| 4 | Plusieurs feuilles | « …, feuille "Donnees 2024" (XLSX). » | remplacées | conforme |
| 4 | Première feuille visible sans les colonnes attendues | refus, feuille « Notes » nommée | conservées | conforme |
| 4 | Feuille `A<b>&B`, puis nom portant une balise `<img onerror>`, masquée | texte affiché littéralement, HTML échappé, aucune balise créée, aucun script exécuté | remplacées ; conservées | conforme |
| 5 | Classeur LibreOffice, note de deux lignes (`&#10;` vérifié dans le fichier) | importé, feuille « Series » nommée. `main` le refusait | remplacées | conforme |

**Phrase d'aide (#718).** Elle est dans le paragraphe d'aide, juste au-dessus du bouton « Importer ». Le texte est en 14 px : 5 lignes à 1 280 px, 6 à 960 px, 4 à 1 600 px. Elle est lisible, et n'apparaît pas pour les séries.

**Longueur du motif de feuille masquée.** Il reste lisible (13 px) : 5 lignes à 1 280 px, 6 à 960 px, 4 à 1 600 px, sans débordement. L'état vient d'abord, le remède ensuite, et la grille reste visible dessous.

## Points de contrôle

| Point | Résultat |
|---|---|
| **Disposition et déclenchement** (§ 5.1) | Conforme. Après l'import, σ_USP affiché reste 0,1115 ; il passe à 0,0634 au clic seulement. |
| **Onglet Données** (§ 5.2) | Conforme. Dans tous les refus d'import, la grille est inchangée. Une saisie non encore calculée (`x_1` = 99,5) survit à trois refus successifs et sert au calcul suivant (0,0627). |
| **Démarrage** | Conforme pour les refus : motif du moteur et grille vide, pour une feuille masquée, un CSV à guillemet isolé et un triangle sans en-tête. Voir m1 pour les feuilles multiples. |
| **Statuts et notifications** | Conforme. Un seul statut et une seule notification par import, dans tous les cas. |
| **Aucun calcul ni règle métier hors du moteur** | Conforme. `lire_tableau()` appelle seulement `engine_lire_xlsx()` ou `engine_lire_csv()`. Le contrôle du nombre de champs a quitté `app.R` ; il n'y reste ni `read.csv` ni `count.fields`. Le nom de feuille vient du moteur, déjà cité et échappé. |
| **Messages** | Conforme. Aucune erreur R brute affichée ; la cause R va au journal. |
| **Onglet Calibration** | Non touché par le diff. σ_USP retenu mis en évidence, égal à `run_engine()` (tableau suivant). |
| **Onglets Tests et graphiques** | Non touchés par le diff (`R/display_helpers.R` identique) ; non remesurés. |
| **README** | Conforme à la lecture : l'exemple passe par `engine_lire_csv()`, dont les refus décrits sont ceux que j'ai observés. |

**Affiché = calculé** (segment II-1, date 2025-12-31, B = 999, graine par défaut) :

| Fichier | Écran | `run_engine()` |
|---|---|---|
| CSV sain | 0,0634 | 0,0634 |
| LibreOffice, note de deux lignes (mêmes données) | 0,0634 | 0,0634 |
| Triangle 8 x 8 | 0,0719 | 0,0719 |
| Même triangle, colonnes en millésimes | 0,0719 | 0,0719 |
| Triangle transposé | 0,1508 | 0,1508 |
| Triangle 8 x 6 | 0,0493 | 0,0493 |

## Constats mineurs (ADR 0018, critère « aucun » pour chacun)

- **m1. Feuille lue non nommée au démarrage** (`app.R`, `charger_ln()` et `charger_mw()`) : un `usp_donnees_LN.xlsx` de deux feuilles affiche « Fichier usp_donnees_LN.xlsx charge au demarrage (8 annees). », sans nom de feuille. `attr(lu$df, "feuille_lue")` n'y est pas lu. Les données restent visibles dans la grille et la règle de la première feuille ne change pas. `charger_mw()` : constaté à la lecture seulement.
- **m2. Débordement d'un nom de feuille sans espace très long** (`statut_ui()`, blocs `.err` et `.avert` sans césure) : un nom coupé à 100 caractères sort du cadre de 125 px à 1 280 px et élargit la page de 95 px à 960 px. Aucun débordement avec 31 caractères, le maximum d'Excel.
- **m3. Motif de CSV à point-virgule peu parlant** : « ligne(s) 2 : 3, 3 : 3, 4 : 3 » (ligne : nombre de valeurs) se lit mal. La suite, « Separateur attendu : "," », donne le remède.
- **m4. Déjà sur `main`** : le statut d'import reste affiché après un changement de méthode. « 8 annees importees… » figure ainsi au-dessus du triangle.
- **m5. Déjà sur `main`** : erreur JavaScript `GLOBAL is not defined` dans la console du navigateur, sans effet visible ; origine non recherchée.

## Pièces

Dans `/tmp/claude-0/s/743482382977/scratchpad/revue-app-essais/` :

- `captures/` : une image par scénario, planches `m1.png` et `m2.png`, démarrages `dem_*.png` ;
- `fichiers/` et `gen.py` : fichiers d'essai et leur générateur ;
- `nav.js`, `nav.log`, `nav2.js` : mesures au navigateur (sortie de `nav2.js` non enregistrée) ;
- `moteur.R`, `sig.R` : motifs et σ_USP du moteur.

Les cinq serveurs Shiny que j'ai lancés ont été arrêtés par leur identifiant.
