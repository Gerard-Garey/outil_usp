# Revue finale complète de l'interface : C2-6, PR #746

- **Relecteur** : `app-review`, le 31/12/2026. Lecture seule, aucune écriture dans le dépôt.
- **Tête relue** : `a8d1c7d3` (`R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`, `R/display_helpers.R` md5 `e4c1f950053647109cfdba2ef7b12a48`). **« Avant »** : base de fusion `47a7134a`.
- **Profondeur** : `git diff origin/main...HEAD -- R app.R` lu en entier. Seule fonction d'affichage touchée : `rapport_html()`, lue avec ses appels (`engine_empreinte()`, `groupe_de()`, `.dependances_inline()`). Tous les points de contrôle sont appliqués.

## Conclusion

**Conforme : aucun écart bloquant, majeur ou mineur introduit par la branche.** Quatre observations suivent. Toutes existent déjà sur `main`, aucune ne remplit un critère de l'ADR 0018, et je ne propose aucune issue. Côté interface, rien ne s'oppose à la sortie du brouillon.

## Conditions de mesure

- **Application** : lancée depuis des copies (`git archive`) de la tête et de la base, R 4.3.3, `LC_ALL=C.UTF-8`, Chromium et Playwright préinstallés. Date de référence 2026-12-31, segment II-1, graine 20260831.
- **Sept parcours complets à B = 999** :

| Données | Largeur |
|---|---|
| `premium`, jeu par défaut | 1 366 et 390 px |
| `premium`, `donnees_ln_interieur.csv` importé | 1 366 px |
| `reserve1`, jeu par défaut | 1 366 px |
| `reserve2`, triangle par défaut | 1 366 et 390 px |
| `reserve2`, `triangle_mw_trapeze.csv` importé | 1 366 px |

- **Contenu d'un parcours** : tous les onglets, le rapport figé téléchargé avant puis après les graphiques, un second calcul identique, deux autres rapports (interactif et figé en images).
- **plotly.js** : le paquet R plotly est présent (4.10.4), mais **la version servie est 2.28.0, et non 2.11.1**.
  - Mesure : `Plotly.version` dans la page et en-tête de `plotly-latest.min.js` ; paquet Debian `4.10.4+dfsg-2`. Le fait était déjà relevé dans la revue du 26/12.
  - J'ai donc refait les parcours `premium` et `reserve2` à 1 366 px (B = 199) avec plotly.js 2.11.1 substitué dans le navigateur (paquet npm `plotly.js-dist-min`, pris hors dépôt).
  - Résultat identique : tous les graphiques sont tracés, aucun titre ne déborde.

## Points de contrôle

### 1. Disposition et déclenchement : conforme

- À 1 366 px, le panneau de paramètres est à droite, avec le bouton « Relancer les calculs ».
- Trois modifications (x_3, α, graine) après un calcul n'ont déclenché **aucun** appel de `run_engine()`. Le signal affiché est « Resultat perime : … (x_t, α, graine) ».

### 2. Onglet Données et refus : conforme

Sept situations jouées à 1 366 px. Chaque refus donne un motif lisible au bandeau, une notification fixe, le retrait du résultat et aucune erreur R brute.

| Cas | Restitution |
|---|---|
| Sans date ni nature des données | deux motifs, moteur non appelé |
| Calcul valide | aucun bandeau de refus |
| x_3 = −5 | « Toutes les valeurs de x_t doivent etre strictement positives. » |
| Cellule vide et y_5 = 0 | deux motifs (valeurs manquantes, y_t) |
| T = 12 pour 8 années | « Profondeur T = 12 superieure au nombre d'annees fournies (8). » |
| x_1 = 5 (amplitude 26,48) | calcul rendu ; contrôle ECHEC et avertissement « rupture de perimetre possible », cohérents entre eux |
| Triangle incomplet | « Cellule observee manquante : annee d'accident i = 2, annee de developpement j = 3. » |

- Après un refus, l'export n'est plus proposé.
- **Nouveaux refus de #732 (`ts`, matrices, `integer64`, `zoo`, `xts`)** : **l'application ne peut pas les déclencher**. Dans les sept parcours, elle transmet au moteur des vecteurs sans attribut et un triangle qui ne porte que ses dimensions.
- J'ai tout de même forcé un refus « Series ts de periodes differentes » en enveloppant `run_engine()` en mémoire. Le motif complet se lit au bandeau à 1 366 et à 390 px, sans débordement (page 390 px). Les autres motifs nouveaux n'ont pas été affichés ; ils suivent le même chemin.

### 3. Onglet Tests : conforme

**Écran contre moteur**, toutes lignes conservées, vues Synthèse et Détail :

| Vérification (sept parcours) | Résultat |
|---|---|
| Lignes affichées et lignes d'`engine_table_tests()` | 54 = 54 (lognormal), 25 = 25 (`reserve2`) |
| Verdicts, colonne « Loi sous H0 » | identiques |
| p retenues | écart maximal 4,4e-05 (arrondi d'affichage) |
| Lignes tombées dans le groupe de repli « AUTRE » | 0 |

- **Groupe H4** : reconnu par `GROUPES` (9 lignes), titre inchangé. La citation est bien lue dans le nouveau libellé : « annexe XVII, B(2)(g)(iv) » en `premium`, « C(2)(e)(iv) » en `reserve1`.
- Le libellé « E. H4 - independance (lecture de l'outil) et validite du MV » n'apparaît pas à l'écran, qui montre le titre de `GROUPES`. Il figure dans l'export CSV, où je l'ai vérifié. Le sous-titre affiché dit déjà « lecture de l'outil, non du texte » : les deux sont cohérents.
- **Cellule aberrante** : texte complet en vue Détail (1 366 et 390 px) et dans le rapport. La cellule nommée, (i = 0, j = 2), est exacte. Un recalcul indépendant (`lm` pondéré et `rstudent`) donne cette cellule, p = 0,10329, pour 0,1032899 au moteur, sur le carré et sur le trapèze. Les indices sont ceux de la grille de saisie (à partir de 0).
- **Loi des ratios bruts** : « pi_t constant : r_t i.i.d., mais lognormaux et non normaux » s'affiche sur les deux lignes voulues (Durbin-Watson et Grubbs) à δ estimé = 1. Elle est absente du jeu à δ intérieur.
- **Seuil de la constante** : « |a| >= 123 % » sur le jeu par défaut, « 12 % » sur le jeu intérieur. La forme à deux chiffres significatifs, sous 10 %, n'a pas été rencontrée à l'écran.
- **Amplitude** : « peut signaler une rupture de perimetre », lu dans l'onglet Données.
- **T = 8** : le repère s'affiche en tête d'onglet et dans la section 5 du rapport.
- **Débordement** : aucun dans les vues Synthèse, Détail et Personnalisation, à 1 366 comme à 390 px. Le tableau détaillé défile dans son cadre.

### 4. Onglets graphiques : conforme

- Tous les sous-onglets de chaque parcours sont tracés, sans sortie Shiny en erreur ni titre hors cadre, aux deux largeurs.
- Les infobulles contrôlées dans les rapports répondent : « x = 104,20 y = 68,97 » en `premium`, « j = 0 f = 3,20372 » en `reserve2`.

### 5. Onglet Calibration : conforme

- σ_USP est en tête, en évidence. La ligne « sigma_USP retenu » porte OUI et sa barre est rouge.
- La formule affichée est celle de la méthode. En `premium` : 0,59 × 0,10531 × 1,13389 + 0,41 × 0,10 = 0,11145, la valeur affichée.
- σ_USP est identique à celui de la base, à dix décimales :

| Cas | σ_USP |
|---|---|
| `premium` | 0,1114524114 |
| `reserve1` | 0,1073524114 |
| intérieur | 0,0871308679 |
| `reserve2` | 0,0497764613 |
| trapèze | 0,0475797067 |

### 6. Rapport figé : conforme

- Ouvert hors ligne : aucune requête externe. Les graphiques interactifs sont tous présents (14 en lognormal, 15 en `reserve2`) ; la version figée ouverte (`premium`) contient 14 images.
- **Phrase d'empreinte** : affichée en entier, et fidèle à ce que fait `engine_empreinte()` (valeurs en %.17g, textes en UTF-8, noms et attributs, sans horodatage ni durée). Le tableau garde sa taille à 1 366 px (1 180 × 157 px).
- **Comparaison du texte des rapports avant / après** (`premium`, intérieur, `reserve2`) : hors horodatages et durée, les seules lignes changées sont l'empreinte et sa phrase, l'amplitude, la loi des ratios bruts et la cellule aberrante. Aucun nombre ne change.

### 7. Empreinte du résultat : conforme

| Cas | Empreinte du résultat |
|---|---|
| `premium` | `488924579e5ec6d5680096f162d2c03f` |
| `reserve1` | `97f38aacfa249dd89515cd839038a927` |
| intérieur | `cf2bf3b1b019625be1109355f6a7c322` |
| `reserve2` | `2822a599718e6894647ea351d1a668fb` |
| trapèze | `922069d794891a5e80b8a4a567bc4d84` |

- Pour chaque cas, l'empreinte est la même avant et après consultation des graphiques, après un second calcul identique, dans le rapport interactif et dans le rapport en images, et pour un appel direct du moteur hors Shiny.
- Recalculée sous une autre locale (POSIX), elle ne change pas.
- **Le défaut de #731 est corrigé** : sur la base, l'empreinte du jeu intérieur changeait après la production d'un rapport (`identical` : FALSE) ; elle ne change plus.
- L'empreinte des données est inchangée par rapport à la base, et celle du code affichée est celle du fichier.

### 8. Aucun calcul hors du moteur : conforme

- `app.R` n'a pas changé. Le diff de `R/display_helpers.R` ne porte que sur une chaîne de texte.
- La recherche des fonctions statistiques usuelles dans les deux fichiers ne donne qu'un `mean(zone)`, qui place une étiquette de graphique.

### 9. Messages et console : conforme

- Aucune erreur R présentée à l'utilisateur, aucune requête en échec.
- Une seule erreur JavaScript, déjà présente sur `main` (observation 1). Aucune erreur pendant le parcours des refus.

## Observations (aucune due à la branche)

| N° | Constat | Preuve | Gravité | Critère ADR 0018 |
|---|---|---|---|---|
| 1 | « GLOBAL is not defined » à l'affichage des graphiques et à l'ouverture d'un rapport interactif ; vient de `typedarray.min.js` (paquet R plotly, attribution de la revue C2-5, mineur 4), sans effet visible | identique sur le rapport de la base et de la tête | mineure | aucun |
| 2 | À 390 px, le tableau « Robustesse du calibrage » (`tab_robustesse`) élargit la page à 551 px au lieu de défiler dans son cadre | 551 px sur la base et sur la tête | mineure | aucun |
| 3 | À 390 px, le rapport figé déborde ; le tableau des empreintes fait 527 px de large, il faut défiler pour lire son statut | page de 585 px sur la base et sur la tête, même sélection ; la nouvelle phrase n'ajoute que 30 px de hauteur | mineure | aucun |
| 4 | Dans un rapport produit sur cette machine, l'attribut technique `data-dependance` dit « plotly-main 2.11.1 » alors que le script intégré est 2.28.0. Cause : la version déclarée par le paquet Debian. Invisible pour le lecteur | `grep` sur le rapport | mineure | aucun |

## Non mesuré

- Navigateurs autres que Chromium, et impression (aucun code d'impression ne change).
- `reserve1` à 390 px, et plotly.js 2.11.1 à 390 px.
- Annexe XIV et segment XIV-1 au navigateur : leur affichage n'est pas touché par la branche.

## Fichiers

- Scripts : `/tmp/claude-0/s/943210696692/scratchpad/app-review/js/` (`parcours.js`, `refus.js`, `refus_ts.js`, `rapport.js`, `txt.js`, `calib.js`, `cellule.R`, `ecran.R`, ainsi que `commun.js`, `jouer.sh` et `lancer.R` repris de C2-5), et `t1.R`, `cmp.R`, `rap.R` dans `/tmp/claude-0/s/943210696692/scratchpad/app-review/`.
- Captures, relevés et rapports : `/tmp/claude-0/s/943210696692/scratchpad/app-review/s/` et `/tmp/claude-0/s/943210696692/scratchpad/app-review/s2111/` (parcours sous 2.11.1).
- Les processus que j'ai lancés sont arrêtés. Mes scripts n'ont rien écrit dans le dépôt. `git status` montre un fichier non suivi que je n'ai pas créé : `docs/revues/20261231-c2-6-empreinte-et-textes/audit-7-revue-finale.md`.
