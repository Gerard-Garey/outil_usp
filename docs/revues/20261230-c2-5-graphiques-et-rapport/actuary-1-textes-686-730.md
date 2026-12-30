# Avis d'`actuary` : #686 et #730 (C2-5)

**Verdict.** Aucun des deux jeux de textes n'est à coder tel quel. Je fournis les textes finaux ci-dessous.
- **#686** : une correction de fond, sur la moitié « primes ».
- **#730** : trois corrections de fond et un quatrième cas à ajouter.

**Relecture à prévoir.** Ces textes étant dictés par moi, je ne les valide pas (règle 9) :
- #686 : `regulatory` ;
- #730 : une consultation neuve d'`actuary-approfondi`, en place. Ni moi, ni l'auteur d'`actuary-6`.

## A. #686, aide de saisie (`app.R`, l. 1438-1441)

**Moitié réserve n° 1 : juste** *(vérifié)*. Elle est conforme à C(1)(a) et C(1)(b), dont le texte est identique dans les deux consolidations (lu en texte). Elle l'est aussi au `.tex` (l. 4201-4204, 6771-6774). Je l'ai seulement raccourcie.

**Moitié primes : à corriger, majeur** *(vérifié)*.
- « paiements de l'annee » n'est pas restreint aux sinistres survenus dans l'année. Un utilisateur peut donc y mettre tous les paiements de l'année, sinistres anciens compris. C'est le défaut que G-1 reproche à l'aide de la réserve.
- Le document écrit : paiements « au titre des sinistres survenus pendant celle-ci » (l. 4323-4327) et estimation « non réestimée depuis » (l. 6764-6768).
- « non reestimee depuis » est ajouté : `regulatory` désigne cette erreur comme la plus naturelle, mais son texte ne la dit pas.

**Texte final à coder** (environ 600 caractères, longueur voisine des 622 de la proposition) :

> « Methode risque de prime : x_t = primes acquises de l'annee d'accident t ; y_t = pertes agregees : pour les seuls sinistres survenus dans cette annee, paiements de l'annee + meilleure estimation de la provision a la fin de cette meme annee, non reestimee depuis (annexe XVII, B(1)(a), lecture retenue par l'outil). Methode risque de reserve 1 : x_t = meilleure estimation, au debut de l'exercice t, de la provision pour sinistres a payer ; y_t = pour ces memes sinistres seulement (aucun sinistre survenu pendant l'exercice), paiements de l'exercice + meilleure estimation de la provision a la fin de l'exercice (annexe XVII, C(1)(a)). »

La phrase « Le fichier d'echange est… » reste à la suite. Je ne vois pas de coupe supplémentaire sans perte.

**Nuance mineure, non imposée** : l'aide ne dit pas que les dépenses de gestion sont incluses (B(2)(f), C(2)(d)). Le document le dit.

## B. #730, lecture des bandes à 90 %

### Où les textes s'appliquent *(vérifié : code, moteur exécuté, rendu en base R regardé)*

| Onglet | Sortie / fonction | Bandes | Texte |
|---|---|---|---|
| H2 | `g_spread` / `plot_spread()` | oui | oui, variante « courbe » |
| H2 | `g_qq2` / `plot_qq2ech()` ; `g_resid` / `plot_residus()` | aucune | **sans objet** |
| H3 | `g_qq` / `plot_qqnorm()` | oui | oui, variante « points » |
| M5 (Merz-Wüthrich) | `mw_qq` / `plot_mw_qq()` | aucune | **sans objet** |

H2 porte trois graphiques et le rapport n'a qu'une note par onglet (`.graphiques_rapport()`, champ `note`). Chaque texte doit donc **nommer son graphique**.

### Corrections de fond

1. **« Une courbe qui en sort » : préciser laquelle.** Sur `premium_interieur`, deux points du nuage dispersion-niveau sont hors de la bande en tirets, alors que la courbe lissée y reste *(vérifié)*. Sans précision, l'utilisateur lirait un écart à tort. Sur le QQ-plot, c'est l'inverse : les points se lisent, non la droite.
2. **« quand le modèle ajusté est vrai » dépasse la mesure.** Le document dit que le niveau sous le vrai modèle « n'est pas mesuré » (« Ce qui n'est pas établi », avant la fiche du QQ-plot, l. 16150). La mesure porte sur des courbes simulées sous le modèle ajusté, à delta réestimé intérieur.
3. **Le texte 3 serait faux quand la bande simultanée manque.** Le cas est atteignable, car le moteur accepte B dès 99 et cette bande exige 500 réplications. À B = 300 et delta au bord, seule la bande ponctuelle est tracée *(vérifié)*. D'où le texte 4.

**Rédaction du texte 2** : « trop peu de tirages permettent de tracer » dit mal ce qu'il veut dire. Je renvoie au motif du moteur, déjà affiché sous le titre.

### Le texte 3 et la « bande simultanée » au bord

**Oui, elle existe à l'écran** *(vérifié sur `premium`, `premium_ii6` et `reserve1`)*.
- C'est l'aplat extérieur, le plus clair, légendé « bande simultanée 90 % (tous les points à la fois) ». Aucun contour en tirets n'est tracé.
- Bornes : `plots_data$spread_enveloppe$bandes$sim_bas` / `sim_haut` et `plots_data$qqnorm$env_sim_bas` / `env_sim_haut`.

### Champs qui choisissent, graphique par graphique

`pd = res$plots_data`. Les fonctions d'affichage existantes suffisent, sans calcul nouveau. Elles donnent exactement ce qui est tracé.

| `pd$enveloppes_regime$variante` | Bande | Texte |
|---|---|---|
| `"V3b"` | `.cond_bandes(.cond_env(pd, "spread"` ou `"qq"))[["sim"]]` vaut `TRUE` | 1 |
| `"V3b"` | même champ à `FALSE` | 2 |
| `"V1"` | `.spread_bandes(pd)[["sim"]]` ou `.qq_bandes(pd)[["sim"]]` vaut `TRUE` | 3 |
| `"V1"` | `sim` à `FALSE`, `ponct` à `TRUE` | 4 |
| `"V1"` | aucune bande | aucun texte |
| `NULL` ou `NA` (objet ancien) | indifférent | aucun texte |

- **Ne pas choisir sur `delta_estime` ni sur « au bord ».** `"V1"` couvre aussi les volumes constants *(vérifié)*. Dans ce cas, le QQ-plot garde ses deux bandes (texte 3) et le graphique dispersion-niveau n'en a aucune (aucun texte, le motif est déjà affiché sous le titre). Le texte 3 ne parle donc pas de « bord ».
- **Aucun texte non plus** si le graphique est vide : `pd$spread` ou `pd$qqline` à `NULL`.

### Textes finaux, dispersion-niveau (onglet H2)

1. > « Dispersion-niveau : delta estimé est intérieur, la bande à lire est la bande simultanée en tirets, qui a la même loi de référence que les p-values Monte-Carlo. Seule la courbe lissée s'y compare, non les points. Si elle en sort, c'est un écart, que des données simulées sous le modèle ajusté, à delta intérieur, produisent aussi dans environ un cas sur dix ; si elle y reste, cela ne prouve pas l'adéquation. Les autres bandes (aplats et pointillés) ne se lisent pas seules. »
2. > « Dispersion-niveau : delta estimé est intérieur, mais la bande simultanée en tirets n'a pas pu être calculée (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et les bandes en aplat ne la remplacent pas. »
3. > « Dispersion-niveau : la bande à lire est la bande simultanée (aplat le plus clair). Seule la courbe lissée s'y compare, non les points. Une courbe qui y reste ne prouve pas l'adéquation ; une sortie de la seule bande ponctuelle n'est pas un signal. »
4. > « Dispersion-niveau : la bande simultanée n'a pas pu être calculée (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et la bande ponctuelle ne la remplace pas. »

### Textes finaux, QQ-plot (onglet H3)

1. > « QQ-plot : delta estimé est intérieur, la bande à lire est la bande simultanée en tirets, qui a la même loi de référence que les p-values Monte-Carlo. Seuls les points s'y comparent, non la droite. Si au moins un point en sort, c'est un écart, que des données simulées sous le modèle ajusté, à delta intérieur, produisent aussi dans environ un cas sur dix ; si tous y restent, cela ne prouve pas l'adéquation. Les autres bandes (aplats et pointillés) ne se lisent pas seules. »
2. > « QQ-plot : delta estimé est intérieur, mais la bande simultanée en tirets n'a pas pu être calculée (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et les bandes en aplat ne la remplacent pas. »
3. > « QQ-plot : la bande à lire est la bande simultanée (aplat le plus clair). Seuls les points s'y comparent, non la droite. Des points qui y restent tous ne prouvent pas l'adéquation ; une sortie de la seule bande ponctuelle n'est pas un signal. »
4. > « QQ-plot : la bande simultanée n'a pas pu être calculée (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et la bande ponctuelle ne la remplace pas. »

« Au moins un point » remplace « un point qui en sort » : le taux d'un sur dix vaut pour l'ensemble des points, non pour chacun.

### Nuances mineures, non imposées

- Le texte 3 ne dit pas comment lire une sortie de la bande simultanée. Le document le permettrait : environ un cas sur dix (fiches `fiche:qqnorm` et `fiche:spread-location`).
- « Environ un cas sur dix » : pour la dispersion-niveau de `premium_interieur`, la mesure est de 8,62 % [7,77 ; 9,47]. Le document dit qu'elle « ne tranche pas ». « Environ » reste acceptable.

## Retour

- **Statut** : `complet`.
- **Vérifié** :
  - textes de l'annexe XVII (deux consolidations) et règle de lecture du `.tex` (l. 16066-16081) ;
  - quatre références lognormales relues ;
  - trois calculs : intérieur à B = 300 (texte 2), bord à B = 300 (texte 4), volumes constants ;
  - rendu en base R de `plot_spread()` et `plot_qqnorm()` sur `premium` et `premium_interieur`.
- **Hypothèse** : le motif se lit bien « sous le titre » en rendu plotly. Je l'ai lu dans le code, non au navigateur ; à voir par `app-review`.
- **Non vérifié** :
  - le cas d'un régime intérieur rare (B ≥ 500 mais moins de 500 tirages retenus), non reproduit ; le code mène au texte 2 ;
  - la page du JOUE, non relue en image ;
  - les taux de simulation, cités du document et non remesurés.
- **État du dépôt** : `R/engine.R` et `tests/unitaires/test_origine_non_identifiable.R` portaient des modifications non commitées qui ne sont pas de moi (régressions Merz-Wüthrich, `mw_plots_data()`). Mes trois calculs ont pu tourner sur ce moteur modifié ; ils sont lognormaux et ne passent pas par cette fonction.
- **Décision non résolue** : le quatrième texte s'ajoute aux « trois textes » de #730. J'y vois la condition pour que le texte 3 soit vrai, non une extension de périmètre. À signaler au mainteneur dans la PR.
- **Critères déclenchés** : désaccord partiel avec `regulatory` (moitié primes) et avec `actuary-6` (trois points). Il se règle par les relectures prévues.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : relecture du texte A par `regulatory`, puis codage. Tests à prévoir : les quatre cas par graphique, les volumes constants et un objet sans `enveloppes_regime`. Surface documentaire pour `docwriter` : mentionner cette aide dans le paragraphe « Tracé » des enveloppes conditionnelles (l. 16106 et suivantes).
