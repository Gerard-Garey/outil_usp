# Relecture intégrale de l'interface — revue de version 4.0.0 (seconde), étape 7, consultation I

*Rédigé par l'agent app-review (IA), le 26/12/2026. Tête auditée : `bc2c0a61`. Lecture seule du dépôt ; aucune issue ni commentaire créés.*

Dossier de travail (noté `I/`) : `/tmp/claude-0/s/343136038069/scratchpad/etape7/I/` — `scripts/`, `sortie/`, `captures/`, `donnees/`.

**Verdict global : conforme avec réserves.** Les valeurs affichées sont celles du moteur. Cinq défauts majeurs, aucun bloquant, aucun ne change σ_USP, une p-value ou un verdict calculé ; deux décisions à reconfirmer.

## 1. Couverture et verdicts

### Lu

- `app.R`, l. 1-2573, en entier ; `R/display_helpers.R`, l. 1-4028, en entier.
- `docs/exigences.md`, en entier ; `CONTEXT.md`, l. 1-389 parcourues mais **affichage tronqué** (débuts d'entrées seulement) ; ADR 0018, l. 1-90 ; brief, complément, procédure, plan de correction § 3, rubriques 2 (mes décisions), 3 à 5 du fichier de revue, rubrique 5 de l'état final de la première revue ; #674 et #686 (export) ; `docs/revues/20261129-s11-cloture/app-review-integral-s11.md`, l. 1-140.
- `R/engine.R`, extraits seulement : l. 700-1010, 14470-14565, 18030-18075.
- `docs/latex/doc_tests_usp.tex`, l. 16305-16325 seulement.

### Mesuré

- Application lancée depuis une copie (`git archive bc2c0a61`), port 17431 ; Chromium 1243 sans carte graphique (WebGL logiciel), Playwright, largeurs 960 à 1 920 px ; R 4.3.3, shiny 1.8.0.
- **Version de plotly** : le paquet R est bien 4.10.4, mais celui de la distribution (`4.10.4+dfsg-2`) livre **plotly.js 2.28.0**, et non 2.11.1 comme la version CRAN du poste. J'ai donc substitué au navigateur le fichier plotly.js 2.11.1 (npm, déposé dans `I/plotlyjs2111`, rien d'installé). Les contrôles de la surface, de `g_ratio` et de `g_boot` ont été faits sous les deux versions : boîtes identiques, et capture de `g_boot` à 1 280 px identique au pixel.
- Cas exécutés : `premium` δ̂ au bord ; `reserve1` δ̂ intérieur ; `reserve2` carré 8 × 8 et 15 × 15, trapèze 8 × 6, trapèze « degenere » ; XIV-1 (absence, en partie, entièrement, non soumise, σ saisi) ; date 2027 sur données nettes ; T < n ; refus (date absente ou mal formée, nature absente, x ≤ 0, valeur manquante, α = 0,30, B et T vides) ; imports ; clic pendant un import ; exports ; rapport figé interactif et PNG, à l'écran et en PDF A4.

### Points de contrôle

| Point | Verdict | Preuve |
|---|---|---|
| Disposition, calcul sur clic seul | conforme ; m-1 | x_1, y_8, segment, date, α modifiés : aucun calcul (`s1`, `s7`) |
| Données | conforme, sauf I-4 | refus motivés, valeur −5 gardée à l'écran, réinitialisation, import de trapèze |
| Tests | conforme, sauf I-2 | `premium` : 47 lignes affichées sur 47 attendues, verdict et p identiques au moteur ; CSV 54/54 ; « degenere » : 23/23 (verdict, p, sens) contre la table du moteur exportée par l'application |
| Graphiques | écarts I-3, I-5 ; I-7 | tout vient de `res$plots_data` ou `res$candidats` |
| Calibration | conforme | paramètre retenu en rouge et « OUI » ; formule affichée conforme pour les sections B, C, D et le trapèze |
| Aucun calcul hors du moteur | conforme | recherche de `mean`, `var`, `quantile`, `stats::`, seuils : seulement décomptes, cadrages d'axes, classes d'histogramme, droites tirées des coefficients du moteur |
| Messages | conforme | aucune erreur R brute ; pile au journal seulement |
| Rapport figé (§ 5.6) | conforme à l'écran, écart I-1 à l'impression | aucune ressource externe chargée |

### Décisions attribuées

| Décision | Verdict | Motif |
|---|---|---|
| D-12 | confirmée | « faible ou non mesuree » lu à l'écran sur les cinq lignes de lecture conjointe |
| D-13 | confirmée | les deux retouches sont affichées et claires |
| D-14 | confirmée (affichage) | texte présent ; en Synthèse, seule la mention « diagnostic, aucune p retenue » |
| D-61 | **I-7** | les deux bandes se contredisent sur un cas de référence |
| D-94 | confirmée | la mesure est possible en session cloud ; elle a trouvé I-1 et I-3, invisibles à la lecture |
| D-154 | confirmée | les constantes du moteur sont affichées par référence ; reste la phrase de `app.R:1017-1019`, exacte, déjà écartée (T m-2) |
| D-155 | confirmée | trois choix, aucun coché ; `TRUE` n'est jamais envoyé ; question masquée hors XIV-1 |
| D-159 | confirmée | « 3 avertissements de validation du calcul, dont la déclaration de péréquation » |
| D-166 | confirmée | sous-titres H1, H2, H4 lus à l'écran, en B comme en C |
| D-175 | confirmée, dépassée | #686 est depuis rattachée au plan (CV-2, C3) |
| D-179 | confirmée | exact, mais allonge un motif lu par tous les segments (m-6) |
| D-181 | confirmée | résumé juste pour « entièrement », « non soumise » et σ saisi |
| D-182 | confirmée | bandeau lu dans l'application et le rapport figé |

**Décisions de la première revue renvoyées à cette étape** : D-9, D-73, D-192, D-276, D-278 à D-286, confirmées (D-285 et D-286 par lecture seule). D-26 : remplacée par CV-14. D-246 : voir D-94. **Non mesurées** : D-74 (20 à 49 tirages retenus) et D-277 (sous-titre de six lignes).

## 2. Constats

### I-1 — Imprimé, le rapport figé interactif perd le bord droit des graphiques

- **Nature** : défaut, **majeur** ; importance normale (à traiter avant toute remise). Critère G.
- **Emplacement** : `R/display_helpers.R:3576-3611` (`CSS_RAPPORT`) et `:3999-4013`. La préparation de l'impression (#566, #576) n'existe que dans l'application (`app.R:540-568`, `601-739`).
- **Preuve** : `s12.js`, rapport ouvert à 1 280 px, PDF A4 portrait. `premium` : dernier point de « Ajustement », barre de l'année 8 de « Distance de Cook » (celle qui dépasse le repère) et de « Influence du retrait », libellés de la légende de σ_USP coupés. `reserve2` : barre de l'année 7 de « Réserve par année d'accident », la plus haute, coupée. Figures coupées en deux entre deux pages ; surface restée blanche dans une impression sur quatre. Même résultat sous plotly.js 2.11.1 et 2.28.0. Captures `m_impr2.png`, `m_r2111.png`, `m_75.png`. Le rapport en PNG s'imprime correctement (`m_rpng.png`).
- **Effet** : le rapport figé est la pièce du dossier ; enregistré en PDF avec l'option cochée par défaut, il perd sans le dire l'année la plus récente.
- **Solutions** : (1) porter dans le rapport les règles et le script d'impression de l'application, en une seule source ; (2) décocher « Graphiques interactifs » par défaut ; (3) écrire à côté de la case que la version interactive ne s'imprime pas ; (4) maintenir.
- **Avis** : (1), et (3) tout de suite.

### I-2 — Choisir la base « ratios » fait disparaître le test

- **Nature** : défaut, **majeur** ; importance normale. Critère G.
- **Emplacement** : `R/display_helpers.R:262-289` (`selection_defaut()`, `filtrer_selection()`) ; `app.R:2089-2100`, `2134-2160`. Présent depuis l'import initial.
- **Preuve** : `s5.js`. Durbin-Watson, bouton « ratios » : 47 lignes → 46, le test disparaît et sa version sur ratios n'apparaît pas. Même effet pour Grubbs, et pour Bartels, qui n'a aucune version sur ratios. « Tout conserver » : 54 cases cochées sur 54, 49 lignes affichées. Les cinq lignes manquantes portent de vrais verdicts à δ̂ intérieur (`donnees_ln_interieur.csv`, `reserve1` : cinq tests OK, p de 0,204 à 1,000). Cause : la version sur ratios est une autre ligne, avec sa propre case décochée et son propre bouton.
- **Effet** : l'utilisateur croit changer de base et retire un test. Rien n'est perdu dans le rapport figé : les deux lignes sont en annexe avec leur verdict, mais l'une y est dite « base retenue pour ce test : ratios bruts » et l'autre « test non conservé dans la sélection ».
- **Solutions** : (1) supprimer le bouton de base, une case par ligne suffisant (54 cases, 54 lignes) ; (2) apparier réellement les deux lignes et ne montrer le bouton que si l'homologue existe ; (3) garder et expliquer la manœuvre dans l'aide.
- **Avis** : (1), la plus simple et la plus sûre ; annoter l'ADR 0009, point 5. **Même occasion** : l'aide (`app.R:850-860`) dit les p asymptotiques « valides » sur z_t, alors que la page Résultats dit « T = 8 : lois asymptotiques peu fiables », et omet la règle R15. Omission écartée en S11 ; relevée ici une seconde fois, donc à réexaminer (ADR 0018, point 4).

### I-3 — Surface de l'objectif tronquée aux largeurs d'écran courantes

- **Nature** : défaut, **majeur** ; importance normale. Critère G.
- **Emplacement** : `R/display_helpers.R:1754-1770` (caméra et marges fixes) ; `app.R:2256` (7 colonnes sur 12).
- **Preuve** : `s4.js`, plotly.js 2.11.1 ; mesure à 1 280 px confirmée sous 2.28.0 (`s3.js`). À 1 280 px, l'axe vertical se lit « 0, 50, 100, **50** » au lieu de 150, et son titre « objectif » manque. À 1 366 px, le titre est coupé. À 960 px, la surface elle-même est coupée des deux côtés, sans axe vertical. Correct à 1 600 et 1 920 px et dans le rapport figé (pleine largeur). L'image imprimée reproduit le défaut. Captures `m_surf.png`, `m_int2.png`.
- **Effet** : une graduation fausse et un axe sans titre sur un portable ordinaire ; l'échelle de couleurs reste juste.
- **Solutions** : (1) pleine largeur, coupe et profil dessous, comme dans le rapport ; (2) reculer la caméra et réduire les marges ; (3) maintenir.
- **Avis** : (1), à vérifier à 960 px, où (2) peut rester nécessaire.

### I-4 — Le statut d'import reste affiché quand il n'est plus vrai

- **Nature** : défaut, **majeur à la limite** (mineur défendable) ; importance normale. Critère E5 (texte restitué).
- **Emplacement** : `app.R:1752`, `1831-1846`, `1854-1857` : le statut n'est effacé que par une réinitialisation ou un autre import.
- **Preuve** : `s13.js` et `s7.js`. Import de séries valides avant d'avoir déclaré leur nature : bandeau rouge « les donnees ne passent pas les controles de validite ». Nature déclarée, calcul abouti (σ_USP = 0,0871) : le bandeau rouge est toujours là, à côté d'un aperçu sans erreur. Il doit rester aussi sous `reserve1`, où la nature n'est pas demandée (même mécanisme, lu, non mesuré). Import d'un triangle puis retour aux primes : « Triangle 8 x 6 importe » au-dessus de « Series x_t et y_t ». Captures `80_statut_import_perime.png`, `52_statut_import_autre_methode.png`.
- **Effet** : l'ordre naturel (importer, puis déclarer) affiche que des données valides sont invalides, puis contredit le résultat.
- **Solutions** : (1) limiter le statut à la lecture du fichier (l'aperçu juste dessous porte déjà les contrôles) et l'attacher à sa méthode ; (2) l'effacer au calcul et au changement de méthode ; (3) maintenir.
- **Avis** : (1).

### I-5 — Au-delà de neuf colonnes, des régressions testées ne sont pas tracées, sans avertissement

- **Nature** : défaut, **majeur** ; importance normale. Critère E5.
- **Emplacement** : `R/display_helpers.R:2688-2691` (`max_panneaux = 9`) ; `docs/latex/doc_tests_usp.tex:16317-16320`.
- **Preuve** : `s8.js`, triangle 15 × 15 : panneaux j = 0 à 8 ; le graphique des ordonnées montre douze colonnes testées, j = 0 à 11 ; j = 9, 10 et 11 ont 5, 4 et 3 facteurs. Rien à l'écran ne le dit. Le document affirme que les colonnes suivantes « comptent de toute façon moins de trois observations et ne sont pas testées » : faux dès T = 13. Capture `62_M1_T15.png`.
- **Effet** : aucun à T = 8. Au-delà de T = 12, la note peut désigner comme « plus petite p-value par colonne » une colonne absente du graphique.
- **Solutions** : (1) une phrase à l'écran et dans le rapport (« colonnes j = 9 à … non tracées »), et la phrase du document corrigée ; (2) tracer toutes les colonnes testées ; (3) corriger le document seul.
- **Avis** : (1).

### I-6 — Un résultat périmé n'est signalé que si α a changé

- **Nature** : décision à reconfirmer ; importance normale. Objet : #498, choix limité à α ; S11 l'avait noté pour la méthode seule, sans écart au § 5.1.
- **Emplacement** : `R/display_helpers.R:476-481` ; `app.R:2029-2060`.
- **Preuve** : `s7.js`. y_8 porté à 200, segment 1 → 4, date 2026 → 2027 : État et Calibration affichent toujours σ_USP = 0,1115, sans signal ; α changé : signal. **Fait nouveau** (`61_grille_T15.png`) : sous un triangle 15 × 15 que l'on vient de charger, le tableau « Controles de validite » affiche les « OK » des séries x_t, y_t du calcul précédent. L'État ne nomme ni la méthode ni le segment.
- **Effet** : on peut lire comme contrôlées des données qui ne l'ont pas été, ou attribuer σ_USP au mauvais segment. Le bandeau de refus énonce pourtant la règle inverse.
- **Solutions** : (1) étendre le signal à toute entrée différente de celles du calcul, comparées telles quelles, et le répéter en tête des onglets ; (2) ajouter seulement méthode et segment à l'État et au tableau des contrôles ; (3) maintenir.
- **Avis** : (1) ; (2) au minimum.

### I-7 — Deux bandes à 90 %, sans dire laquelle se lit (D-61)

- **Nature** : décision à reconfirmer ; importance normale.
- **Emplacement** : `R/display_helpers.R:1012-1016`, `1108-1170` ; aucune note dans les onglets H2 et H3 (`app.R:2248-2253`).
- **Preuve** : `widgets.R`, `donnees_ln_interieur.csv`, `reserve1`. À x = 300, la courbe lissée vaut 0,432 ; borne basse ponctuelle 0,307 pour la bande ordinaire, 0,591 pour la bande conditionnelle. La courbe est dans l'une et hors de l'autre. Le document tranche (à δ̂ intérieur, la bande conditionnelle) ; l'écran dit seulement « loi de référence des p Monte-Carlo ». Capture `m_bandes.png`.
- **Effet** : deux lectures opposées du même graphique pour qui n'a pas le document. Graphiques sans verdict.
- **Solutions** : (1) une phrase de lecture sous les onglets H2 et H3 et dans le rapport, texte d'`actuary` ; (2) ne tracer que la bande conditionnelle à δ̂ intérieur ; (3) maintenir.
- **Avis** : (1). CV-16 n'est pas rouverte, elle est rendue lisible à l'écran.

## 3. Contrôles de #674

| Contrôle | Résultat |
|---|---|
| 2. Surface, écran | tracée, orientable ; **tronquée jusqu'à 1 366 px (I-3)** ; correcte à 1 600 et 1 920 px |
| 2. Surface, impression depuis l'application | **conforme** : image à jour, en portrait et en paysage, y compris après une rotation relâchée hors du graphique ; pendant le geste, mention « Graphique interactif non reproduit à l'impression » ; écran inchangé ensuite. Depuis le rapport figé : **I-1** |
| 2 bis. R46, version 3 | **conforme**. R46 (#582) porte sur les *légendes* de `g_ratio`, `g_boot` et `mw_boot`, non sur la surface (#576) : le brief réunit les deux. `g_ratio` et `g_boot` : aucun recouvrement à 960, 1 280 et 1 920 px ni à l'impression, sous les deux versions ; `mw_boot` vu à 1 280 px seulement |
| 3. Barre de progression | **conforme** : visible en bas à droite à 960, 1 280 et 1 920 px, texte entier, disparaît à la fin. Elle reste à 40 % (comportement documenté), 52 s sur le cas « degenere ». Voir m-2 |
| 4. Légende du cas « degenere » | **conforme à l'ouverture**, à 960, 1 280 et 1 920 px et à l'impression : « sigma_(J-1) direct / colonne degeneree, sans residu ; simulation (convention) » entière. **Après agrandissement de la fenêtre à 1 920 px**, le titre de l'axe recouvre la légende : m-3 |

Restent au poste : impression avec carte graphique, rapports sur données réelles, classeurs Excel.

## 4. Défauts mineurs (critère ADR 0018 : aucun, sauf mention)

- **m-1** `app.R:1065` : le bouton « Relancer les calculs » est à 2 238 px du haut à 1 280 px de large (plus loin encore en XIV-1). Il faut descendre de deux écrans et demi, puis remonter lire le résultat ou le bandeau de refus. Conforme au § 5.1, mais c'est le premier frein à l'usage.
- **m-2** `app.R:1937-1940` : message et détail s'enchaînent sans ponctuation, « Calculs en cours (bootstrap parametrique) au régime intérieur de δ estimé, … », ce qui se lit comme une affirmation, même quand δ̂ est au bord.
- **m-3** `R/display_helpers.R:2344-2351` : trapèzes seulement, fenêtre agrandie de 1 366 à 1 920 px : titre de l'axe sur la légende (16 px de haut), défaut conservé au changement d'onglet, absent à l'ouverture directe. À la limite du majeur par analogie avec #582.
- **m-4** même graphique : deux panneaux de 48 px de haut pour un trapèze ; losange creux coupé quand sa valeur est 0.
- **m-5** `R/display_helpers.R:2721-2737` : régressions M1 sans titres d'axes en plotly (« C(i,j) », « C(i,j+1) » présents en PNG) ; étiquettes « j = 1 », « j = 2 » sur les graduations à T = 15.
- **m-6** motifs du moteur : « declarer TRUE ou FALSE », « FALSE, "entierement" ou "en_partie" », alors que l'écran propose « Oui / Non », « Non soumise »… ; péréquation citée pour tous les segments (D-179).
- **m-7** `R/display_helpers.R:746-789` : la vue Détail n'a pas la colonne Estimation : R², position de δ̂ ou jackknife y sont sans valeur.
- **m-8** `app.R:1435` : libellés de segments coupés à 40 caractères (« Incendie et autres dommages aux biens et »).
- **m-9** onglet Tests : l'avertissement « une p-value elevee ne demontre pas la validite » n'apparaît pas à T = 12 (moteur interrogé) ; présent à T = 8.
- **m-10** `docs/exigences.md`, § 5 : muet sur la date de référence et les déclarations du panneau, sauf au § 5.6.
- **m-11** données de démonstration chargées au départ sans mention qu'elles sont fictives.

## 5. Questions

**Réponses aux questions de la première revue**
- *Un OK établit-il l'hypothèse, à l'écran ?* Non, et c'est dit à T = 8, en tête de l'onglet et dans le rapport ; pas à T = 12 (m-9).
- *Textes de lecture conjointe* : lisibles, entiers (D-12 à D-14).
- *`hist()` dans l'affichage* : mise en forme, sans quantité restituée. *Vingt colonnes* : vérifié, 20.
- *Où la mesure au navigateur est-elle possible ?* En session cloud (Chromium et Playwright préinstallés), à condition de substituer plotly.js 2.11.1.

**À la session**
1. I-1 : la remise passe-t-elle par une impression ou un PDF du rapport ? Si oui, corriger avant.
2. I-1 à I-5 demandent une branche touchant `app.R` et `R/display_helpers.R` ; I-5 a aussi une part de document (C3).
3. I-7 : texte à demander à `actuary`.

## 6. Issues proposées (non créées)

Corps à commencer par `> *Rédigé par l'agent app-review (IA).*`, suivi des rubriques « Emplacement », « Preuve », « Solutions » ci-dessus. Aucune issue de l'export (645 à 705) ne couvre ces points d'après leurs titres.

| Constat | Titre | Libellés |
|---|---|---|
| I-1 | Rapport figé interactif : graphiques coupés à droite et entre les pages à l'impression | `bug`, `needs-triage` |
| I-2 | Personnalisation : choisir la base « ratios » retire le test, et « Tout conserver » omet cinq lignes | `bug`, `needs-triage` |
| I-3 | Surface de l'objectif tronquée jusqu'à 1 366 px : graduation 150 lue « 50 », titre d'axe absent | `bug`, `needs-triage` |
| I-4 | Statut d'import périmé : données dites non valides après un calcul abouti | `bug`, `needs-triage` |
| I-5 | Régressions M1 : colonnes au-delà de la neuvième non tracées sans mention ; phrase fausse du document dès T = 13 | `bug`, `needs-triage` |
| I-6 | Signaler un résultat périmé pour toute entrée modifiée | `enhancement`, `needs-triage` |
| I-7 | Dire à l'écran quelle bande lire à δ̂ intérieur | `enhancement`, `needs-triage` |

## 7. Couverture manquante

- Non mesurés : D-74, D-277 ; `mw_boot` aux autres largeurs ; Firefox et Edge ; carte graphique réelle ; données réelles ; import xlsx (contenu et relecture des exports) ; branche base R de l'application (plotly absent) ; triangle de plus de 15 années ; accessibilité au clavier.
- Non lus : `R/engine.R` hors extraits ; le `.tex` hors du passage cité ; les tests d'affichage (lot 6), que je n'ai pas exécutés.
- `reserve1` : valeurs affichées cohérentes avec un calcul refait à la main de la formule, sans comparaison ligne à ligne au moteur.
- L'erreur de console « GLOBAL is not defined » apparaît sous les deux versions de plotly.js, sans effet visible ; origine non recherchée.

## 8. Captures principales (`I/captures/`)

`m_surf.png`, `m_int2.png`, `m_rot.png`, `m_print.png`, `m_print2.png` (surface) ; `m_leg.png` (R46) ; `10_progression_lognormal.png`, `40_degenere_progression.png`, `81_progression_960.png`, `81_progression_1920.png` (barre) ; `m_deg.png`, `44_degenere_fact_impr-1.png`, `73_*.png` (« degenere ») ; `m_impr2.png`, `m_r2111.png`, `m_75.png`, `m_rpng.png` (rapport imprimé) ; `30_perso_ratios.png`, `31_resultats_ratios.png` (I-2) ; `80_*.png`, `52_*.png` (I-4) ; `62_M1_T15.png` (I-5) ; `61_grille_T15.png` (I-6) ; `m_bandes.png` (I-7) ; `50_*.png`, `51_*.png` (XIV-1).
