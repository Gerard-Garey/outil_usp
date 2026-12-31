# Revue finale de l'interface, C2-5 (PR #745) : **conforme**

Aucun constat bloquant ni majeur, donc aucune issue proposée. La mesure au navigateur est faite et j'ai regardé les images. Le dépôt n'est pas modifié ; seul `docs/revues/20261230-c2-5-graphiques-et-rapport/`, déjà présent, est non suivi.

**Têtes mesurées** (la branche a avancé deux fois pendant la revue)

| Tête | Mesuré dessus |
|---|---|
| `f6ce584b` | surface, PDF des rapports, cas de #730 |
| `9c74940c` | régressions, légendes, influence, application en général, rapports des cas |
| `773a569f` | nouveau texte H2 à delta intérieur, et 6 × 6 en contrôle |

Le diff complet de `app.R` et `R/display_helpers.R` est lu jusqu'à `773a569f`. « Avant » = `origin/main`. Mesures sous Chromium et plotly.js 2.28.0 (celui du paquet R installé) ; plotly.js 2.11.1 est aussi passé là où je l'indique.

## Résultats par critère

**1. #728, surface : conforme.** Application ouverte directement à 960, 1 280, 1 366 et 1 920 px, sous les deux versions de plotly.js.
- La graduation 150 et le titre « objectif » sont entiers partout, à l'écran et sur les PDF imprimés depuis l'application.
- La surface prend toute la largeur (690, 930, 995 et 1 410 px), coupe et profil dessous. Aucun défilement horizontal.

**2. #727, rapport imprimé : conforme.** Rapports `premium`, `reserve1`, `reserve2` et trapèze, sous les deux versions, trois impressions chacun.
- **Rien n'est coupé.** J'ai regardé les pages de graphiques des quatre cas à 2.28.0, et de `reserve1` et du trapèze à 2.11.1 : rien ne manque à droite ni entre deux pages.
  - Même constat sur les PDF tirés de 15 × 15, de 6 × 6, d'un rapport téléchargé depuis l'application et d'une fenêtre de 1 920 px. À 700 px, l'impression aboutit, mais je n'ai pas regardé les pages.
  - Sur `main`, le défaut est bien reproduit : dernière barre, légendes et années récentes coupées, figures partagées entre deux pages, surface vide.
- **Surface présente dès 3 s**, sans exception : 18 impressions sur 18 entre 3 et 8 s après le chargement, 5 sur 5 à 5 s sous 2.11.1. L'image est prête environ 3,5 à 5,5 s après l'ouverture, machine chargée.
- **Impression aussitôt après l'ouverture** : mention « Graphique interactif non reproduit à l'impression » à la place de la surface, le reste entier (11 sur 11).
- **Impression pendant la prise d'image**, vers 2 s : la page se réduit à 0,725 (14 pages au lieu de 25 ou 27). C'est petit mais complet. Vu dans 6 cas sur 11.
  - `impr.js` montre parfois une mention à 4 ou 6 s. J'attribue cela à sa capture pleine page, qui redimensionne la fenêtre et semble relancer la prise d'image ; `delais.js`, sans capture, ne le montre jamais.
- **Écran après impression** : capture identique au pixel et aucun attribut résiduel, pour le rapport et pour cinq onglets de l'application.
- **Impression depuis l'application** : sans régression sur H2, H3, surface, influence, incertitude et ajustement.
- **Avertissement sous la case : exact.** « Quelques secondes » correspond aux 3 à 5 s mesurées ; la version PNG n'a pas de script.
- **Aucune ressource externe** : aucune requête à l'ouverture ni à l'impression, aucun `src`, `href` ou `url()` externe.

**3. #730, bandes : conforme.** Textes lus à l'écran et retrouvés à l'identique dans les rapports interactif et PNG.

| Cas | H2 | H3 | σ_USP |
|---|---|---|---|
| Intérieur, B = 999 | bande en tirets | bande en tirets | 0,0871 |
| Intérieur, B = 300 | bande non calculée | bande non calculée | 0,0871 |
| Bord, B = 999 | aplat le plus clair | aplat le plus clair | 0,1115 |
| Bord, B = 300 | bande non calculée | bande non calculée | 0,1115 |
| Volumes constants, B = 999 | aucun texte ni cadre | aplat le plus clair | 0,1262 |

- Le motif est lisible sous le titre (« moins de 500 replications retenues : bande simultanee non calculee »), y compris à 960 px. Aucun titre ne déborde.
- À volumes constants, le graphique H2 dit lui-même « volumes constants : graphique dispersion-niveau sans objet ».
- Le nouveau texte H2 de `773a569f` est lisible à 960 px sous 2.11.1.

**4. #729, régressions : conforme.**

| Triangle | Constat |
|---|---|
| 6 × 6 (ajout demandé) | grille 2 × 2, « C(i,j+1) » à gauche des deux rangées, « C(i,j) » sous chaque colonne, à 960 et 1 366 px et sur le PDF |
| 8 × 8 | six panneaux, titres d'axes corrects, aucune mention |
| 15 × 15 | en gras, sous la note : « j = 9, 10, 11, 12 ne sont pas tracées ; parmi elles, l'ordonnée à l'origine est testée en j = 9, 10, 11 », ce qui concorde avec le graphique des ordonnées ; phrase aussi au rapport |
| Colonne constante | graphique conservé, panneau concerné sans droite pointillée |

**5. #686, aide de saisie : conforme.** L'aide est dans la zone principale de l'onglet Données, non dans le panneau de droite. À 1 366 px elle tient sur cinq lignes (965 × 102 px), ce qui reste acceptable. La restriction de C(1)(a) est explicite : « pour ces memes sinistres seulement (aucun sinistre survenu pendant l'exercice) ».

**6. Mineurs 6 m-1 et I m-3 : conformes.**
- **Repères d'influence** : aucun rond (tracé en lignes seules), contre deux par graphique sur `main`.
- **Légende des facteurs** : jamais de recouvrement du titre de l'axe, et légende toujours entière dans la figure. Mesuré à l'ouverture à 960, 1 366 et 1 920 px, après agrandissement, retour à 1 280 px, impression et retour d'onglet.
  - Carré : 4 px d'écart partout, contre 7 à 25 px de recouvrement sur `main`.
  - Trapèze : 2 px d'écart partout.

**7. Non-régression générale : conforme.**
- **Disposition** : zone principale à gauche, bouton « Relancer les calculs » à droite.
- **Calcul sur clic seul** : cinq entrées modifiées (x_1, α, graine, segment) sans appel du moteur ; un clic, un appel. σ_USP affiché 0,1122, moteur 0,112240.
- **Onglets** : aucune sortie en erreur dans Données, Tests, Calibration et Descriptif et journal ; les graphiques s'affichent.
- **Aucun calcul hors du moteur** : le diff de l'affichage ne fait que lire des champs et choisir des textes ; ses seules divisions fixent la grille des panneaux.
- **Règles d'impression** : écrites une seule fois, pour l'application et le rapport.

## Mineurs (tous : critère ADR 0018 « aucun »)

1. Titres de section isolés en bas de page dans les PDF (« M2 - variance », « Ajustement », « Surface objectif »). Rien n'est perdu.
2. PDF réduit à 0,725 si l'on imprime pendant la prise d'image. L'avertissement et l'aperçu le couvrent.
3. Hors branche : la case annonce un PNG d'« environ 0,1 Mo », mesuré entre 0,43 et 0,51 Mo, déjà ainsi sur `main`.
4. Hors diff : erreur JavaScript « GLOBAL is not defined » à chaque ouverture. Elle vient de `typedarray.min.js`, du paquet R plotly, et existe déjà sur `main`, sans effet visible.
5. Hors diff : losange ouvert à moitié coupé quand σ_(J-1) direct vaut 0 (trapèze dégénéré), l'axe partant de 0.

## Non mesuré

- Rotation de la surface suivie d'une impression : le script a été déplacé, et `audit-3` l'a constaté identique.
- Impression par la boîte de dialogue d'un navigateur ordinaire, et navigateurs autres que Chromium.
- Sous plotly.js 2.11.1 : légende des facteurs dans l'application (vue seulement dans le PDF du trapèze) et parcours général.

## Scripts à verser

Dossier : `/tmp/claude-0/s/806248881350/scratchpad/app-review-1/a-verser/`, sans chemin de session. J'ai relancé depuis ce dossier `bandes.js` et `regressions.js` ; les autres ont tourné depuis mon dossier de travail.

- **Outils** : `jouer.sh`, `lancer.R`, `commun.js`, `v2111.py`
- **Application** : `surface.js` (#728), `bandes.js` (#730), `regressions.js` (#729), `facteurs.js` (I m-3 et 6 m-1), `general.js` (#686, clic seul, export, impression)
- **Rapport** : `rap.R`, `rapports_cas.R`, `impr.js`, `delais.js`, `reseau.js`
- **Données** (`donnees/`) :
  - `faire.R`, qui produit `tri6.csv` et `tri8const.csv` ;
  - `tri15.csv`, `trapeze_degenere.csv`, `vc.csv` ;
  - `donnees_ln.csv` et `donnees_ln_interieur.csv`, copies de `tests/donnees/`.

Les captures et PDF sont dans `/tmp/claude-0/s/806248881350/scratchpad/app-review-1/out/` et `/tmp/claude-0/s/806248881350/scratchpad/app-review-1/pdf/`. Tous les serveurs que j'ai lancés sont arrêtés.
