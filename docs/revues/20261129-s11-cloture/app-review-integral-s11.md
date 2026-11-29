# Revue intégrale de l'application, S11 étape 2 (app-review, `opus`), revue périodique de clôture de la phase S

*Rapport versé intégralement par la session (Q-54-10). Scripts et sorties restés hors du dépôt, dans le dossier temporaire de la session (`scratchpad/appreview/`), non versés : pilotes Node, journaux et rapports produits. Le processus `python` resté en attente (dernier point de « Scripts exécutés ») a été arrêté par la session ; il n'avait rien écrit.*

---

Branche `claude/references-et-cloture`, tête `366ff1d`. J'ai vérifié que `git diff b8e79d4 HEAD -- app.R R/display_helpers.R` est vide. Le dépôt n'a pas été modifié (`git status` montre seulement les deux fichiers non suivis qui existaient déjà). Je n'ai créé aucune issue ni aucun commentaire GitHub.

## Verdict global

**Conforme avec réserves.** Un constat majeur, antérieur à la branche et donc hors de son périmètre, cinq mineurs, aucun bloquant.

- Les valeurs affichées sont celles du moteur. Pour `premium`, `reserve1` et `reserve2`, les verdicts et les p retenues concordent ligne par ligne (54/54, 54/54, 25/25), et σ_USP aussi.
- Le constat majeur : un calcul Merz-Wüthrich est refusé à tort, avec des motifs faux, quand la grille du triangle n'a jamais été affichée. Il est mesuré sur l'application lancée et pilotée.

## Points de contrôle

**Disposition — conforme (mesuré).** Application pilotée sous Edge 158 headless, à 1 600 px, par le protocole de débogage du navigateur, depuis `node`.
- La zone principale est à gauche (`col-sm-9 zone-principale`), les paramètres à droite (`col-sm-3`), avec le bouton « Relancer les calculs ».
- J'ai modifié `x_1`, B et α sans cliquer : le bloc État reste « Aucun calcul lance. ».
- Après un calcul, j'ai modifié α (0,2) et `x_2` : σ_USP reste 0,1115 et le signal « α du panneau différent… relancer les calculs » apparaît.
- `run_engine()` n'est appelé qu'en deux endroits, dans `observeEvent(input$go)` (`app.R:1721`, `app.R:1769`).

**Onglet Données — conforme, sauf le majeur M1.**
- L'aperçu du moteur au-dessus de la grille affiche les motifs de déclaration (date de référence, nature des données). Mesuré.
- Mesuré : un clic sans déclaration donne le bandeau « Calcul non lance » avec tous les motifs.
- Lu : la réinitialisation, l'import et les refus ne remplacent rien en silence (`app.R:336-391`, `1595-1694`).

**Onglet Tests — conforme (mesuré).**
- Sept cartes de groupe en `premium` ; règle des verdicts au α du résultat, puis repère T = 8 du moteur (`html_repere_profondeur()`).
- La vue Détail a 20 colonnes, dont Verdict, Type, Statistique, p retenue, Nature, H0, H1 et Sens.
- Sur les sept références de `tests/reference/` : toutes les familles sont rattachées à `GROUPES` (aucune « AUTRE »), et toutes les natures sont reconnues par `badge_nature()`. Aucune ne tombe dans le repli « asymptotique » : les natures produites sont exacte, exacte par permutation, Monte-Carlo (paramétrique, conditionnel au régime, de résidus) et modèle pondéré.
- Les types sont lus dans les champs `type` et `inoperant` (`display_helpers.R:327-337`). Bartels (#48) est restitué avec sa nature et sa loi telles que le moteur les donne.

**Onglets graphiques — conformes (lu, et rendu mesuré).**
- Tous les tracés lisent `res$plots_data`, sauf `plot_calibration()`, qui lit `res$candidats`.
- Seuls « calculs » : le regroupement en classes des histogrammes et les droites tirées des coefficients du moteur.
- Pilote : aucune `.shiny-output-error` dans les deux méthodes, console du navigateur sans erreur.
- Le rendu de `g_spread` et `g_qq` a été mesuré en P1 : non refait.

**Onglet Calibration — conforme (mesuré).**
- Titre selon la méthode du résultat : « sections B et G », « C et G », « D et G ».
- Candidats : la ligne retenue porte OUI.
- La formule affichée est bien celle qui est appliquée. Recalculée depuis le texte affiché, elle redonne σ_USP : 0,1114524 (`premium`) et 0,1073524 (`reserve1`), selon `usp_parametre()` (`engine.R:2527`) ; 0,04977646 (`reserve2`), selon `mw_parametre()` (`engine.R:14725`).
- La variante trapèze (I = 7, J = 5) cite bien `min(I-i,J)`.

**Aucun calcul hors du moteur — conforme (lu).**
- Les appels hors commentaires vers le moteur sont tous des fonctions de `engine.R` : validations, table des tests, paramètre standard, dérogations, empreintes.
- Côté affichage, il ne reste que des décomptes de mise en forme, des cadrages d'axes et des comparaisons de chaînes formatées (`note_influence()`).

**Messages — conformes (mesuré).**
- Bandeaux « non lancé » et « refusé » ; la pile d'appels ne va qu'au journal.
- Les motifs d'usage citent « B = 10 ». « alpha = 0.3 » garde le point décimal : c'est la décision #294 (Q-45-5 (a)), pas un défaut.

**Rapport figé — conforme (mesuré).**
- Produit pour `premium` et `reserve2`, en interactif et en PNG.
- En-tête du § 5.6 complet : date de référence, texte applicable, md5 du moteur et du chargeur, mention de la dépendance à la plateforme, versions de R et de l'outil, graine, barème, σ standard.
- Les 109 occurrences de `http(s)://` du rapport interactif sont toutes dans les `<script>` intégrés (sources de plotly.js).
- Journal réseau d'Edge à l'ouverture du rapport : seules des requêtes de télémétrie du navigateur, aucune ressource demandée par le document ; 16 graphiques rendus. Le PNG ne contient aucune URL.

**Constats de la revue intégrale du 14/11 — soldés.**
- M1 (#582) : légendes `.legende_droite()` et `.legende_haut()`, plus d'ancrage `legend.yref`.
- m1 à m3 (#583), mesurés : titre selon la méthode, étiquettes `etiquette_t_grille()`, « B = 10 ».
- m4 (#584), mesuré : vue Détail à 20 colonnes, identité du code au journal (`app.R:2277`).
- L'observation sur le message natif de plotly sans WebGL n'a pas été reprise (c'était une observation, pas un écart).

## Constats

### M1 — majeur, hors périmètre (antérieur à S11), critères **G** et **E1**

**Constat.** Un calcul Merz-Wüthrich est refusé à tort quand la grille du triangle n'a jamais été affichée.
- Emplacement : `app.R:1451-1464` (`champs_triangle()`, `lire_triangle()` : un champ `c_i_j` absent est lu `NA`), appelé au clic par `app.R:1705-1706`.
- Cause : la grille (`uiOutput("grille_donnees")`, `app.R:759`, rendu `app.R:1377-1430`) est dans l'onglet Données. Shiny ne rend pas une sortie d'un onglet masqué, et aucun `outputOptions(..., suspendWhenHidden = FALSE)` n'existe.
- Le comportement est antérieur à #567 : même lecture `NA` avant `ac363b1`.

**Scénario mesuré** (`pilote2.mjs`) :
1. À l'ouverture, aller dans l'onglet Calibration.
2. Saisir la date 2026-12-31, choisir « Risque de reserve 2 », déclarer la CDD « Non ».
3. Cliquer « Relancer les calculs ». Aucun champ `c_` n'existe dans le DOM. Le bandeau dit « Calcul non lance » avec **36 motifs « Cellule observee manquante »**, et l'État reste « Aucun calcul lance. ».
4. Afficher l'onglet Données : les 36 champs apparaissent remplis (`c_0_0` = 300), sous le même bandeau.
5. Revenir et recliquer, sans rien changer : σ_USP = 0,0498 est calculé.

**Effet.**
- À données identiques, l'issue du calcul dépend de l'onglet affiché. C'est contraire au § 4.5 et au § 5.2.
- σ_USP est refusé à tort, avec des motifs faux.
- Un résultat précédent (par exemple `premium`) est retiré de l'écran et des exports par `refuser()`.
- Même scénario dans le premier pilote : passage à `reserve2` depuis l'onglet Graphiques après un calcul `premium`.

**Portée.** La grille des séries n'est pas touchée (rendue au chargement, les valeurs restent dans `input`). L'export du triangle se fait depuis l'onglet Données, donc grille visible.

### Mineurs (tous hors périmètre)

**m1 — aide de l'onglet Personnalisation sans la règle R15.**
- Emplacement : `app.R:816-826`, texte de l'import initial.
- Le texte dit : « sur les résidus standardisés les p-values exactes et asymptotiques sont valides ; sur les ratios bruts […] seule la p-value de Monte-Carlo y est valide ».
- Mesuré sur le jeu par défaut `premium` (δ̂ = 1, régime à π̂_t constant) : les cinq lignes sur ratios bruts sont des diagnostics INFO sans p retenue (R15), et aucune p asymptotique n'est retenue sur z.
- Le `.tex` (l. 10510-10525) porte la même phrase, mais avec la réserve de R15.
- Critère : « aucun », ou E5 si la session tient l'omission de R15 pour une affirmation fausse sur le code.

**m2 — nom de champ brut dans le journal d'exécution.**
- Emplacement : `app.R:2245-2247`.
- Le journal cite « res$bootstrap$granularite_stat », alors que le bloc État et le rapport renvoient à la colonne « granularité MC » (#285). Lu. Critère : aucun.

**m3 — classes de l'histogramme bootstrap différentes entre l'écran et le rapport PNG.**
- Emplacements : `display_helpers.R:1902` et `1908` (`nbinsx = 40` en plotly) contre `:1858` (`breaks = 30` en base R).
- Visuel seulement. Lu. Critère : aucun.

**m4 — sous-titre incomplet du groupe ROB.**
- Emplacement : `display_helpers.R:164-166`.
- Le sous-titre dit « diagnostics de sensibilité (jackknife, IC bootstrap) ». Mesuré : le groupe porte aussi les deux lignes du rapport de vraisemblance sur δ (5 lignes au total). Critère : aucun.

**m5 — message R brut possible dans le rapport figé.**
- Emplacements : `display_helpers.R:3507` et `:3516`.
- Le bandeau « Graphique indisponible : <conditionMessage> » cite le message R tel quel. Lu, chemin non atteint dans mes essais. Critère : aucun.

**Observation, sans écart au § 5.1.** Le bloc État signale un α du panneau différent de celui du résultat, mais pas une méthode différente. Mesuré : panneau sur `reserve2`, État et onglets encore sur le résultat `premium` jusqu'au clic. Critère : aucun.

Les quatre mineurs de l'avis P1 et ceux écartés en S10 ne sont pas relistés : aucun fait nouveau ne les aggrave.

## Issue proposée (à créer sur accord du mainteneur)

Aucune issue existante ne couvre M1. J'ai cherché `suspendWhenHidden` et « cellule observee manquante » dans toutes les issues, et listé les six issues ouvertes.

**Titre :** `app: calcul Merz-Wüthrich refusé à tort (« Cellule observee manquante » sur toutes les cellules) quand la grille du triangle n'a jamais été affichée`
**Libellés :** `bug`, `needs-triage`

> *Rédigé par l'agent app-review (IA).*
>
> Revue intégrale de clôture de S11 (tête `366ff1d` ; `app.R` identique à `main` `b8e79d4`). Critères ADR 0018 : G (majeur) et E1 (σ_USP refusé à tort).
>
> **Cause.** `lire_triangle()` lit `NA` pour tout champ `c_i_j` absent (`champs_triangle(base = NULL)`, `app.R:1451-1464`). La grille `grille_donnees` (onglet Données, `app.R:759`, `1377-1430`) n'est rendue que si l'onglet est visible : Shiny suspend les sorties des onglets masqués, et aucun `outputOptions(suspendWhenHidden = FALSE)` n'est posé. Comportement antérieur à #567.
>
> **Scénario mesuré** (Edge 158 headless, pilotage par le protocole de débogage) :
> 1. Ouvrir l'application, aller dans l'onglet Calibration.
> 2. Saisir la date 2026-12-31, choisir la méthode `reserve2`, déclarer la CDD « Non ».
> 3. Cliquer « Relancer les calculs ». Résultat : aucun champ `c_` dans le DOM, bandeau « Calcul non lance » avec 36 motifs « Cellule observee manquante ».
> 4. Afficher l'onglet Données : les champs apparaissent remplis (`c_0_0` = 300).
> 5. Recliquer sans rien changer : σ_USP = 0,0498.
>
> Même effet après un calcul `premium`, en changeant de méthode depuis l'onglet Graphiques : le résultat précédent est en plus retiré par `refuser()`.
>
> **Effet.** À données identiques, l'issue dépend de l'onglet affiché (exigences § 4.5, § 5.2). σ_USP est refusé à tort, avec des motifs faux.
>
> **Pistes.**
> - `outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)` ;
> - ou lire un champ jamais rendu à sa valeur stockée : `champs_triangle(base = triangle())` dans `lire_triangle()`, valeur identique à celle que la grille afficherait.
> - Ajouter un cas `testServer` : méthode `reserve2` choisie sans rendu de la grille, puis clic.
>
> Refs #567, #155.

## Scripts exécutés

Tous sont hors du dépôt, dans le dossier temporaire de la session (`scratchpad/appreview/`), avec leurs sorties dans le même dossier.

- `r1_concordance.R` → `r1_out.txt` et `res.rds` : trois méthodes, groupes, natures, formules, calibration. La fin `reserve2` a échoué sur mon accès à `p$msep` ; elle est reprise par `r2_suite.R`.
- `r2_suite.R` : verdicts affichés contre moteur, 20 colonnes de la vue Détail, chaîne `reserve2`.
- `r3b_rapport.R` → `rapport_{p,r2}_{inter,png}.html` : en-tête du § 5.6, URL externes. `r3_rapport.R` est une version abandonnée (regex), non exploitée.
- `r3c_urls.R` : vérifie que les URL sont toutes dans des `<script>`.
- Journal réseau d'Edge : `netlog_p.json`, `dom_p.html`.
- `r4_bases.R` : lignes sur deux bases, R15, Bartels.
- `r5_groupes.R` : types par groupe ; sept références (familles, natures).
- `r6_parcours.R` : nettes au 30.1.2027 et après (2026/269), annexe XIV, σ saisi, marge Δ, trapèze.
- Application lancée par `Rscript -e "shiny::runApp(port = 7781)"` (journal `app_log.txt`, arrêtée ensuite) ; pilotes `pilote.mjs` et `pilote2.mjs` (Node 24 et Edge).
- Batterie ciblée sous Git Bash : `tests/test_unitaires.R --fichiers=test_application.R,test_application_partie_2.R,test_rapport_html.R` → **629/629 assertions vertes** (`batterie.txt`).
- Une commande annexe (lanceur `python` resté en attente sur l'entrée standard) peut subsister en tâche de fond : elle n'a rien écrit.

## Limites

- Pas d'impression réelle ni d'autre largeur que 1 600 px dans ce passage.
- Branche base R des graphiques à l'écran : non pilotée.
- Le défaut de calcul intercepté et l'échec d'écriture sans `zip` n'ont pas été exercés.
