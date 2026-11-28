> *Rédigé par l'agent architect (IA).* S10, étape 3a : forme de #386 (enveloppes conditionnelles au régime intérieur de δ̂). Fiche `architect-approfondi`, consultation Fable accordée par le mainteneur le 28/11/2026 (Q-79-4 (b)), 2e de S10. Modèle annoncé par l'environnement : Fable 5.2 (`claude-fable-5-2`) ; effort *non vérifié*. Rien n'est écrit dans le dépôt. Avis versé intégralement par la session.

# Synthèse

- **Champ du bootstrap** : `bootstrap$z_boot_regime`, dernier élément. Sous V3b, c'est une matrice n × T alignée ligne à ligne sur `stats_boot` ; sous V1, `NULL`, le motif restant `p_mc_regime$motif_v1`.
- **`plots_data`** : un seul élément nouveau en fin de liste, `enveloppes_regime` (`variante`, `motif`, `qq`, `spread`), produit par une fonction nouvelle `engine_enveloppes_regime(boot, x, theorique)`. Elle réemploie `engine_enveloppe_qq()` et `engine_enveloppe_spread()` sans changer leur signature ni ajouter de seuil.
- **Prototype mesuré hors dépôt** (cinq lignes ajoutées à une copie du moteur de `d9f8bb0`) : les 17 champs existants du bootstrap restent `identical()` et l'alignement est exact. Les valeurs d'`actuary` sont retrouvées (QQ conditionnel : B_eff 999, k 7, taux 95/999, largeur 1,239).
- **Affichage** : je recommande la superposition sur le même graphique, bandes conditionnelles en contours et bandes inconditionnelles en aplats inchangés. Le code du rapport figé et `app.R` ne sont pas touchés.
- **Deux questions pour le mainteneur** : Q-S10-7 (que dit le graphique sous V1) et Q-S10-8 (superposition ou second panneau).
- **Aucune contradiction avec un ADR** : PM-4 n'est pas ouvert. L'annotation de l'ADR 0014 précise le levier P1 sans le rouvrir.
- **Arbre modifié pendant la consultation** : `R/engine.R` (md5 `3b9672a3…`), `tests/unitaires/test_plancher_mc.R` et un nouveau `tests/unitaires/test_bartels.R` ont changé, ce qui ressemble à l'étape 4 lancée en parallèle. Mes numéros de ligne sont ceux de `d9f8bb0` (md5 d'`engine.R` `74854d46…`).
- **Écart relevé dans l'avis d'`actuary` (§ 2)** : « borne basse 0,291 contre 0,131 » en x = 300 sont les bornes des bandes **simultanées**. Les bornes ponctuelles valent 0,591 (conditionnelle) contre 0,307. La conclusion qualitative tient.

---

# 0. Cadre et lectures

- **Lu en entier** : `actuary-specification-etape-2.md`, `synthese.md`, la fiche « Branche S10 » (feuille de route, l. 5017-5092), l'ADR 0014, `docs/exigences.md` § 4 et § 5, les issues #386 (et ses commentaires) et #385.
- **Lu par recherche ciblée** : ADR 0016 (point 7, substitutions), ADR 0006 (annotation du 14/11 et note du 25/11), `CONTEXT.md` (l. 40-41 et 131-133), `docs/agents/routage.md` § 4 et § 6.
- **Code lu** (`R/engine.R` à `d9f8bb0`) : `usp_bootstrap()` (l. 5752-5943), `.engine_motif_enveloppe()` (l. 12679), `engine_enveloppe_qq()` (l. 12707), `engine_rang_simultane_dh()` (l. 12775), `engine_enveloppe_spread()` (l. 12825), `.usp_regime_boot()` (l. 12933), `engine_plots_data()` (l. 12970-13088).
- **Affichage lu** (`R/display_helpers.R`, md5 `89966c92…`) : l. 993-1260 (deux tracés), l. 2820-2867 (`texte_p_mc_regime()`), l. 3257-3300 (`.graphiques_rapport()`) ; `app.R` l. 2062-2066 et 2127-2129.
- **Tests lus** : `test_enveloppe_qq.R`, `test_enveloppe_spread.R`, `test_p_mc_regime.R` (U7, l. 141-266), `outils_p_mc_regime.R`, les en-têtes de `test_rapport_html.R`, `test_garde_ecrasement.R` et `concordance_doc_moteur.R`, `comparer_objets()` et `aplatir()` de `tests/outils_tests.R`.
- **Lectures supplémentaires justifiées** : l'ADR 0006 (son critère sous Windows parle des tirages du flux « non stockés ») et `tests/test_unitaires.R` (table des durées).
- **Mesures** : trois scripts (`proto.R`, `proto2.R`, `proto3.R`, versés dans `mesures/etape-3a/` de ce répertoire), sur une copie du moteur de HEAD chargée par `charger_moteur()`, R sous `LC_ALL=C.UTF-8`. Aucun chiffre n'entre au `.tex` sans passer par `tests/` (règle de #164).

# 1. Champ du bootstrap

## 1.1 Forme arrêtée

- **Nom** : `bootstrap$z_boot_regime`. Le suffixe `_regime` est celui de `p_mc_regime` et de `seed_flux_regime`.
- **Place** : dernier élément, après `stats_boot`. La liste passe de 17 à 18 éléments ; aucun champ existant ne change de position.
- **Sous V3b** : matrice de doubles n × T, sans noms de dimensions.
  - n = `p_mc_regime$retenus` = `nrow(stats_boot)`.
  - Lignes 1 à `retenus_v1` : les lignes de `z_boot` des tirages de V1 retenus dont δ̂** est intérieur, par b croissant (`zb[int_v1, ]`).
  - Lignes suivantes : les `f$z` des tirages du flux acceptés, dans l'ordre d'acceptation.
  - Colonnes : les années dans l'ordre de `fit$x`, comme `z_boot`.
  - La ligne i est le vecteur z* dont la ligne i de `stats_boot` porte les statistiques.
- **Sous V3b avec n = 0** : matrice 0 × T, jamais `NULL`.
- **Sous V1** : `NULL`, nom présent (`list(…, z_boot_regime = NULL)` garde l'élément). Aucun champ de motif n'est ajouté : le motif est `p_mc_regime$motif_v1`, déjà renseigné (trois valeurs, l. 5824-5826).
- **Invariant I8 (nouveau)** : `is.null(z_boot_regime)` si et seulement si `variante == "V1"` ; sous V3b, `nrow == retenus == nrow(stats_boot)` et `ncol == T`.

## 1.2 Régime rare

Les seuils sont ceux qui existent (`ENVELOPPE_QQ_B_MIN` = 20, `ENVELOPPE_QQ_B_MIN_SIM` = 500, `B_MIN_DEGENERESCENCE` = 50). Tranches mesurées sur des sous-matrices du prototype (0, 19, 20, 49, 50, 499, 500 lignes).

| Tirages retenus n | `z_boot_regime` | Enveloppes conditionnelles | p Monte-Carlo |
|---|---|---|---|
| 0 à 19 | n × T | aucune bande, motif `b_min` | absentes (`MOTIF_MC_REGIME_RARE` si arrêt à B_max et B ≥ 50) |
| 20 à 49 | n × T | ponctuelle seule, motif `b_min_sim` | absentes |
| 50 à 499 | n × T | ponctuelle seule, motif `b_min_sim` | présentes, granularité plus grossière |
| 500 et plus | n × T | deux bandes, ou motif `aucun_k` | présentes |

- **Fenêtre 20-49** : une bande ponctuelle conditionnelle existe sans p Monte-Carlo. Le précédent existe déjà pour la bande inconditionnelle (B = 30 choisi par l'utilisateur). Je garde le libellé constant ; voir § 6, point pour `actuary`.

## 1.3 Mémoire

- 8 × n × T octets : 62,6 ko à B = 999 et T = 8 (mesuré), environ 640 ko à B = 9 999.
- Une matrice de travail B × T de plus pendant le flux.
- Référence `premium_interieur.rds` : environ 60 ko de plus sur 348 ko (*hypothèse*, non mesuré). Négligeable.

## 1.4 Aucun tirage ni calcul nouveau

- **Par lecture** (`d9f8bb0`, l. 5855-5873). `f` vient de `usp_ajuster_rapide()` (l. 5859) et `f$z` est déjà l'argument de `.stats_bootstrapables()` (l. 5866). Le seul consommateur d'aléa de la boucle est `usp_simuler()` (l. 5858).
- **Ajout** : trois affectations sous V3b et une sous V1.
  - Allocation de la matrice, puis copie de `zb[int_v1, ]`, après la l. 5841.
  - `Zc[n, ] <- f$z` après `S[n, ] <- sb[noms]` (l. 5871), donc après l'acceptation.
  - Troncature à n lignes après la l. 5875.
  - Sous V1, `z_boot_regime <- NULL`.
- Aucune condition de la boucle (`n`, `tir`, les trois rejets) ne lit la matrice.
- **Par mesure** (prototype contre le moteur de HEAD chargés dans deux environnements) :
  - J2 à B = 999 et B = 99, J1 à B = 999 : `identical(b_proto[names(b_head)], b_head)` vaut `TRUE` et l'ordre des noms est conservé.
  - `.Random.seed` de l'appelant est inchangé.
  - À B = 199, `usp_simuler()` est appelé 940 fois, soit `tirages`.
  - J2 à B = 999 : 999 lignes finies, 203 de V1 puis 796 du flux, `tirages` = 4490, `rejets_flux` = (0, 2695, 0).

## 1.5 Alignement et effet de #48

- **Mesuré** : sur les 999 lignes, `stat_dw()`, `test_runs()$stat`, `stat_ad()` et `.shapiro_sur()$stat` recalculés depuis `z_boot_regime[i, ]` sont `identical()` aux colonnes `DW`, `Runs`, `AD` et `SW` de `stats_boot`.
- Les lignes 1 à 203 sont `identical()` aux lignes retenues de `z_boot` à δ̂** intérieur.
- **Effet de #48** : nul pour le moteur. `Bartels` est une colonne de `stats_boot` (remplissage par nom, `sb[noms]`) et `z_boot_regime` s'aligne par ligne. La forme n'impose rien à l'étape 4.
- Pour les tests : toute colonne se lit par son **nom**, jamais par sa position.

## 1.6 Vocabulaire de conception

- **Un seul lieu de la règle** : la sélection des tirages reste dans `usp_bootstrap()` seule (ADR 0014, annotation du 11/10, point 2). Le champ est la seam par laquelle un lecteur accède aux tirages de la loi de référence sans rejouer le flux.
- **Options écartées** (test de suppression, localité) :
  - Un douzième élément de `p_mc_regime` : il casse le contrat à onze éléments et `contrat_v1()`, et mêle un suivi scalaire à une matrice.
  - Allonger ou remplacer `z_boot` : l'ADR 0014 pose que les champs de V1 sont inchangés ; l'alignement avec `delta_boot` et `.usp_regime_boot()` serait rompu.
  - Rejouer le flux dans `engine_plots_data()` sous `graine_flux` : deux lieux pour la règle de sélection, coût doublé.
  - Bande sur les seules lignes V1 intérieures (203) : c'est V3a, écartée par l'ADR 0014, et un autre échantillon que celui des p.
  - Champ absent sous V1 : la structure de l'objet varierait avec les données ; le précédent du projet est « `NULL` avec motif » (`regime_boot`).
- **Commentaires du moteur à reprendre par `coder`** (numéros de `d9f8bb0`) : l. 5849-5850 (« ni z* »), l. 5930-5941 (« dernier element », « PAS alignee sur z_boot »), en-tête d'`engine_enveloppe_spread()` (« Bande inconditionnelle »).

# 2. `plots_data`

## 2.1 Forme arrêtée

Un seul élément nouveau, `plots_data$enveloppes_regime`, en dernière position (après `boot_reperes`). Il est toujours présent pour la méthode lognormale et absent pour `reserve2`.

| Champ | Sous V3b | Sinon |
|---|---|---|
| `variante` | `"V3b"` | `"V1"`, ou `NA` sans `p_mc_regime` |
| `motif` | `NA_character_` | `p_mc_regime$motif_v1` tel quel ; à défaut le motif fixe ci-dessous |
| `qq` | liste : `bandes` (data.frame `theorique`, `bas`, `haut`, `sim_bas`, `sim_haut`, dans l'ordre des statistiques d'ordre), puis les dix champs d'`engine_enveloppe_qq()$info` | `NULL` |
| `spread` | la liste rendue par `engine_enveloppe_spread(z_boot_regime, x)`, inchangée | `NULL` |

- **Fonction nouvelle** : `engine_enveloppes_regime(boot, x, theorique)`.
  - Elle lit `boot$p_mc_regime$variante`, `boot$p_mc_regime$motif_v1` et `boot$z_boot_regime`.
  - Elle calcule si et seulement si la variante est `"V3b"` et que le champ est une matrice.
  - `theorique` est `sort(qq$x)`, passé par `engine_plots_data()`, pour que les abscisses soient au bit celles de `qqnorm$theorique`.
- `engine_plots_data()` y ajoute une ligne ; sa signature et `run_engine()` ne changent pas.
- **Aucune constante nouvelle** : niveaux, seuils, taux et règle (4.17) sont ceux des deux fonctions réemployées.
- **Un seul motif fixe nouveau**, dans `.engine_motif_enveloppe()` : pour un objet `bootstrap` sans `p_mc_regime`, ou V3b sans matrice (appel direct avec un objet antérieur). Texte proposé : « tirages du regime interieur non conserves : enveloppe conditionnelle non disponible ».
- Sous V3b, les motifs de bande (`b_min`, `b_min_sim`, `aucun_k`) sont ceux des deux fonctions, portés par `qq$motif` et `spread$motif`.

## 2.2 Pourquoi cette forme

- **Profondeur** : la règle « quand une enveloppe conditionnelle existe » a un seul lieu. Sans la fonction, elle serait écrite deux fois dans `engine_plots_data()`, et le régime rare ne se testerait qu'au prix d'un bootstrap.
- **Seam de test** : avec la fonction, un `boot` fictif (`list(p_mc_regime = list(variante = "V3b"), z_boot_regime = M[1:499, ])`) suffit.
- **Localité** : `qqnorm`, `qq_enveloppe` et `spread_enveloppe` restent `identical()` **en entier**. Le critère est plus fort que « colonnes existantes de `qqnorm` ».
- **Indices** : `qq$bandes` porte sa propre abscisse. L'affichage n'a pas à croiser `pd$qqnorm` (ordre des années) par `order(order())`.
- **Levier** : `qq` et `spread` ont la même forme (`bandes` puis description) ; un seul jeu d'aides de tracé sert les deux graphiques.
- **Écarté** : deux éléments plats (`qq_enveloppe_cond`, `spread_enveloppe_cond`) dupliqueraient variante et motif ; des colonnes ajoutées à `qqnorm` modifieraient un élément existant.

## 2.3 Ce qui garantit que l'affichage ne calcule rien

- Bornes, B_eff, k, taux, niveaux et motifs viennent du moteur.
- L'affichage trace si et seulement si le sous-élément est non `NULL` et que ses bornes sont finies. C'est la règle actuelle des bandes inconditionnelles.
- Il ne compare pas les deux bandes et n'affiche aucun écart de largeur (ADR 0001 ; le « −7,7 % » n'a pas de loi de référence).

## 2.4 Valeurs mesurées sur `premium_interieur` (prototype, B = 999)

| | Conditionnelle | Inconditionnelle |
|---|---|---|
| QQ : B_eff, k | 999, 7 | 999, 7 |
| QQ : taux simultané | 95/999 = 0,0951 | 90/999 = 0,0901 |
| QQ : largeur simultanée moyenne | 1,23941 | 1,34345 |
| QQ : extrêmes de la bande simultanée | −2,058 / 2,226 | −2,314 / 2,450 |
| QQ : taux ponctuel, largeur ponctuelle | 0,4945 ; 0,8495 | 0,5005 ; 0,9347 |
| Dispersion-niveau : B_eff, k | 999, 7 | 999, 7 |
| Dispersion-niveau : taux simultané | 91/999 = 0,0911 | 96/999 = 0,0961 |
| Dispersion-niveau : taux ponctuel | 0,4585 | 0,4535 |

- Courbe observée du QQ-plot : dans les deux bandes conditionnelles.
- Courbe dispersion-niveau : dans la bande simultanée conditionnelle ; hors de la bande ponctuelle conditionnelle en x = 300 seulement (observé 0,432, borne basse 0,591).
- Les bandes inconditionnelles recalculées égalent la référence à 1e-6.

# 3. Affichage

- **Superposition** (recommandation, Q-S10-8 (a)). Dans `plot_qqnorm()` et `plot_spread()` :
  - les deux bandes inconditionnelles restent tracées en aplats, sans changement (Q-D1-Fn-3) ;
  - les bandes conditionnelles sont des **contours** sans remplissage : une paire de lignes en tirets pour la simultanée, une en pointillés pour la ponctuelle ;
  - le type de trait, et non la seule couleur, distingue les objets (rapport imprimé en noir et blanc).
- **Libellé**. Il figure en entier au moins une fois par graphique : « conditionnelle au régime intérieur de delta estimé (référence des p Monte-Carlo) ».
  - « delta estimé » est la graphie de `texte_p_mc_regime()` (`R/display_helpers.R`, l. 2853-2854) pour le δ̂ de l'avis d'`actuary`. Un δ̂ à accent combinant est fragile sur le périphérique PNG.
  - Place proposée : une ligne de sous-titre, avec k et le nombre de tirages retenus lus dans le moteur. La légende reste courte.
- **Motif du moteur** : restitué tel quel, précédé du seul contexte « enveloppe conditionnelle : », car les chaînes `b_min` et `b_min_sim` ne disent pas de quelle enveloppe il s'agit.
- **Sous V1** (Q-S10-7, recommandation (a)) : rien de plus n'est tracé ni écrit. Le graphique des quatre cas à δ̂ = 1 est inchangé ; le motif reste dans l'objet.
- **Deux moteurs de rendu** : base R (`polygon` inchangé, `lines` avec `lty`) et plotly (`add_lines` avec `dash`). Mêmes textes, mêmes conditions.
- **Étendue des ordonnées** : elle inclut les bornes conditionnelles tracées (mise en page seule).
- **Application et rapport figé** :
  - `app.R` : non touché, aucune sortie nouvelle.
  - `rapport_html()` et `.graphiques_rapport()` : code non touché (ils appellent les deux mêmes fonctions).
  - Le rendu du rapport change pour les seuls résultats sous V3b.
  - L'empreinte du résultat change pour tout résultat lognormal, puisque l'objet change (comme avec #48).
- **Objet antérieur** (sans `enveloppes_regime`) : rendu actuel, sans erreur.
- **`app-review` vérifie** :
  1. aucun calcul sur les bornes (ni quantile, ni tri de valeurs, ni largeur) ; lecture de `pd$enveloppes_regime` seul ;
  2. aplats inconditionnels inchangés sous V3b et sous V1 ; sous V1, suite d'appels graphiques identique à celle d'un `pd` sans l'élément ;
  3. libellé exact, présent sur les deux graphiques, dans les deux moteurs, dans l'application et le rapport ;
  4. quatre objets distinguables sans la couleur ; aucun recouvrement à 330 px en demi-largeur (dispersion-niveau) et à 420 px en pleine largeur (QQ), sous-titre de trois lignes compris ;
  5. régime rare : contour ponctuel seul et motif ; aucune bande et motif ;
  6. aucun vocabulaire de test (« rejet », « significatif »), aucune p-value, aucun verdict ;
  7. `app.R` et `.graphiques_rapport()` inchangés ; rapport toujours autonome ;
  8. cohérence avec la ligne d'en-tête « P-values Monte-Carlo » ;
  9. aucun graphique retiré (exigences § 5.4).

# 4. Textes proposés pour l'étape 3b

## 4.1 Annotation de l'ADR 0014 (à ajouter en fin de fichier, sans toucher au texte existant)

> ## Annotation du 28 novembre 2026 — #386 (branche S10) : les z* des tirages retenus au régime intérieur sont conservés (`bootstrap$z_boot_regime`) et fondent des enveloppes conditionnelles au régime (`plots_data$enveloppes_regime`) ; levier P1 précisé
>
> **Origine.** Décision du mainteneur du 28/11/2026 au point d'arrêt PM-1 de S10 (Q-S10-6 (a)) : #386 est retenue aux conditions du § 2 de la spécification d'`actuary-approfondi` (`docs/revues/20261128-s10-bartels-enveloppes/actuary-specification-etape-2.md`). La forme est arrêtée par la consultation d'`architect-approfondi` en Fable (Q-79-4 (b) ; `architect-fable-forme-386.md`, même dossier) *[à compléter à l'étape 3b : décisions du mainteneur sur Q-S10-7 et Q-S10-8]*. La cible (point 1), la composition (point 2, annoté le 11/10), le refus de V3a et de V3b autonomes (point 3) et le périmètre (point 4) sont inchangés. Aucune p-value, aucun verdict, aucun σ_USP ne change.
>
> **1. Levier P1 précisé, non rouvert.** L'annotation du 11 octobre 2026 (point 2) dit que le flux complémentaire « ne calcule que les statistiques du catalogue ». Cela reste vrai. Les résidus réajustés z* d'un tirage du flux sont un produit du réajustement `usp_ajuster_rapide()`, nécessaire pour connaître δ̂** et pour évaluer les statistiques ; ils étaient calculés, puis abandonnés. Ils sont désormais **conservés**, pour les seuls tirages retenus. Aucun tirage, aucun réajustement et aucune statistique n'est ajouté ; le bootstrap restreint et σ* restent hors du flux. Le nombre de tirages, les rejets et la matrice `stats_boot` sont identiques. Le commentaire du moteur (« ni z* ») se lit « ne garde pas » et est récrit.
>
> **2. Champ nouveau `bootstrap$z_boot_regime`**, dernier élément de la liste, après `stats_boot`.
> - Sous V3b : matrice n × T, n = `p_mc_regime$retenus`, **alignée ligne à ligne sur `stats_boot`** : d'abord les lignes de `z_boot` des tirages de V1 retenus à δ̂** intérieur (b croissant), puis les z* des tirages acceptés du flux, dans l'ordre d'acceptation ; colonnes dans l'ordre des années. Zéro tirage retenu : matrice 0 × T.
> - Sous V1 : `NULL`, nom présent ; le motif est `p_mc_regime$motif_v1`, sans champ nouveau.
> - `z_boot` et les autres champs de V1 sont inchangés ; `p_mc_regime` garde ses onze éléments. Les δ̂** du flux ne sont toujours pas gardés : leur marge au bord reste non mesurable (ADR 0006, annotation du 14 novembre 2026).
>
> **3. `plots_data$enveloppes_regime`**, dernier élément, produit par `engine_enveloppes_regime()` : `variante`, `motif`, et, sous V3b seulement, `qq` et `spread`, calculés sur `z_boot_regime` par `engine_enveloppe_qq()` et `engine_enveloppe_spread()` **inchangées** (niveaux, seuils `ENVELOPPE_QQ_B_MIN` = 20 et `ENVELOPPE_QQ_B_MIN_SIM` = 500, règle (4.17), motifs ; aucune constante nouvelle). Hors de V3b, `qq` et `spread` valent `NULL` et `motif` reprend `motif_v1`. `qqnorm`, `qq_enveloppe` et `spread_enveloppe` (enveloppes inconditionnelles, lues dans `z_boot`) sont inchangés.
>
> **4. L'enveloppe suit la variante hybride.** À δ̂ intérieur, l'enveloppe conditionnelle est construite sur l'échantillon même qui fonde les p Monte-Carlo de la page. Au bord, à volumes constants et sous `refit = FALSE`, il n'y a pas d'enveloppe conditionnelle : l'enveloppe inconditionnelle y est déjà celle de la loi de référence des p (V1). Une bande sur les seules lignes de V1 intérieures (V3a) n'est pas produite (point 3).
>
> **5. Deux enveloppes restituées, une seule p.** L'option (B) écartée le 11 octobre (champs parallèles de p-values) restituait deux p dont l'une était écartée. Les enveloppes ne sont ni un test ni un diagnostic à repère (ADR 0001) ; l'enveloppe inconditionnelle est gardée par décision du mainteneur (Q-D1-Fn-3, confirmée par Q-S10-6 (a)) et la conditionnelle est tracée en regard. La règle des p-values n'est pas rouverte.
>
> **6. Régime rare.** Moins de 20 tirages retenus : aucune bande conditionnelle. De 20 à 499 : bande ponctuelle seule. De 20 à 49, une bande ponctuelle existe alors que la p Monte-Carlo manque (`MOTIF_MC_REGIME_RARE`) : la bande décrit la loi de référence, elle n'atteste pas l'existence d'une p.
>
> **Ce qui n'est pas établi.** La loi conditionnelle est retenue par cohérence avec V3h (avis d'`actuary`, § 2) : le régime n'est pas ancillaire et aucun théorème ne fonde ce conditionnement à T = 8. Le niveau de la bande simultanée conditionnelle n'est mesuré par rien : la mesure hors échantillon de #385 porte sur l'enveloppe inconditionnelle d'un seul jeu. Sur `premium_interieur`, la bande simultanée conditionnelle du QQ-plot est plus étroite de 7,7 % en moyenne et la lecture ne change pas : constat sur un jeu, non un résultat.
>
> **Conséquences.**
> - Références : les cinq cas lognormaux gagnent des feuilles (régénération structurelle par la CI, ADR 0011), les feuilles existantes sont identiques ; `reserve2` et `reserve2_trapeze` sont identiques.
> - L'empreinte du résultat change pour tout résultat lognormal (objet changé).
> - `CONTEXT.md` : entrée « Enveloppe du QQ-plot » mise à jour (#385, #306) et entrée « Enveloppe conditionnelle au régime de δ̂ » ajoutée.
> - ADR 0003 et ADR 0004 non annotés : ni catalogue ni source d'aléa ne changent.
>
> Issues : #386 ; #385 et #306 (construction des enveloppes) ; #240. PR #632.

## 4.2 `CONTEXT.md`, entrée « Enveloppe du QQ-plot » (remplacements proposés)

- **Remplacer** la description de la bande simultanée (« rang k* maximal tel que le taux de réplications sortant strictement … k* = 8 sur `premium`, taux 9,2 % ») par :
  « enveloppe globale de Davison et Hinkley 1997, éq. (4.17), règle de `boot::envelope()` depuis #385 : une réplication sort au rang k si une de ses valeurs atteint ou dépasse la bande de rang k (inégalités larges, ce qui revient à la comparer à l'enveloppe des autres) ; k* est le plus grand rang dont le taux est ≤ `ENVELOPPE_QQ_TAUX_MAX` = 0,10 (`engine_rang_simultane_dh()`, `regle_rang` = `"DH1997_4.17"`) ; k* = 7 sur les cinq cas lognormaux de référence à B = 999, taux 9,2 % sur `premium` et 9,0 % sur `premium_interieur` ».
- **Remplacer** « (niveau réel voisin de 88 % à B_eff = 500, de 89 % à B = 999 : … ) » par :
  « (niveau hors échantillon de 90,5 % en moyenne à B_eff = 500 et 1 000 : mesure du 29/10/2026 à huit graines sur un seul jeu, `tests/mesure_enveloppe_qq_t8.R`, dans le monde du bootstrap ; la couverture à T = 8 sous le vrai modèle n'est établie par rien) ».
- **Ajouter**, après la phrase sur la dégénérescence :
  « La bande simultanée peut aussi manquer à B_eff ≥ 500, faute de rang admissible ; le motif d'absence est celui de `.engine_motif_enveloppe()`, restitué tel quel. Le graphique dispersion-niveau porte une enveloppe de même construction (#306, `engine_enveloppe_spread()`, `plots_data$spread_enveloppe` : courbes lissées de √|z*|). Ces deux enveloppes sont **inconditionnelles** au régime de δ̂** (Q-D1-Fn-3) ; leur pendant conditionnel : voir « Enveloppe conditionnelle au régime de δ̂ ». »
- **Ajouter à _Avoid_** : « k* = 8 et « sortie stricte » pour la règle en vigueur (règle antérieure à #385) ; niveau de 88 à 89 % (même règle antérieure) ».

**Entrée nouvelle proposée** :

> **Enveloppe conditionnelle au régime de δ̂** :
> Le pendant, à δ̂ observé intérieur, des enveloppes du QQ-plot et du graphique dispersion-niveau : mêmes fonctions, mêmes niveaux, mêmes seuils et même règle (4.17), appliqués à `bootstrap$z_boot_regime`, la matrice des résidus réajustés z* des tirages retenus au régime intérieur (ceux de V1 puis ceux du flux complémentaire, alignée ligne à ligne sur `stats_boot` ; `NULL` sous V1). Elle est portée par `plots_data$enveloppes_regime` (`variante`, `motif`, `qq`, `spread`) et tracée **en regard** de l'enveloppe inconditionnelle, qui reste (Q-D1-Fn-3 ; #386, ADR 0014 annoté le 28/11/2026). Sa loi de référence est celle des p-values Monte-Carlo de la page (V3h) ; au bord, à volumes constants et sous `refit = FALSE`, elle n'existe pas, l'enveloppe inconditionnelle étant alors celle de cette loi. Aucun tirage ni calcul nouveau : les z* du flux étaient calculés et abandonnés. Ni test ni diagnostic à repère (ADR 0001) ; son niveau à T = 8 n'est mesuré par rien.
> _Avoid_ : « bande conditionnelle » seule (dire au régime de quoi) ; « enveloppe V3b » ; « enveloppe à δ fixé » ; « test conditionnel du QQ-plot » ; « bande de confiance conditionnelle ».

**Complément d'une phrase** à « P-value Monte-Carlo conditionnelle au régime de δ̂ », après la liste des champs : « Les z* des tirages retenus sont gardés dans `bootstrap$z_boot_regime` (#386). »

# 5. Critères d'acceptation de l'étape 6, et risques

Deux livraisons : **6a** `moteur:` (champ, `plots_data`, tests) puis **6b** `app:` (tracés, tests). Fiche `coder-approfondi`, `effort: "high"` (circuit 1, contrat partagé). `audit` léger sur 6a, `app-review` sur 6b. Chaque contrôle porte une garde contre la comparaison vide et un cas négatif exécuté (Q-79-5).

## 5.1 Étape 6a (moteur)

1. **Champs existants.**
   - `identical()` sur les 17 noms d'avant, écrits en dur dans le test, sur J1 (V1) et J2 (V3b).
   - Les noms `tail(names(…))` sont amendés à l'identique, jamais affaiblis en `%in%`.
   - Preuve d'audit : moteur de `main` et moteur de la branche chargés côte à côte par `charger_moteur()`, cinq cas lognormaux, commande et sortie jointes.
   - *Cas négatif* : une valeur de `stats_boot` altérée dans une copie fait échouer le contrôle.
2. **Contre-implémentation U7 étendue** (`test_p_mc_regime.R`, l. 141-266) : `attendu_u7()` garde les z* (`rv$boot$z_boot[A, ]` puis `f$z`) ; `identical()` champ par champ et sur `names()`, à B = 199 et B = 99.
   - *Cas négatif* : une enveloppe d'`usp_ajuster_rapide()` qui consomme `runif(1)` dans le flux fait échouer U7.
3. **Invariant I8** ajouté à `invariants_ok()` ; sous V1, `is.null()` et nom présent.
   - *Cas négatif* : un objet forgé (une ligne retirée) rend I8 faux.
4. **Alignement**, sur J2 à B = 999.
   - Garde : `nrow > 0` et `all(c("DW", "AD", "Runs", "Bartels") %in% colnames(stats_boot))`.
   - Pour chaque ligne, `stat_dw()`, `stat_ad()`, `test_runs()$stat` et `stat_bartels()` sont `identical()` aux colonnes lues par nom.
   - Les lignes 1 à `retenus_v1` sont `identical()` aux lignes de `z_boot` retenues à δ̂** intérieur (précondition vérifiée : `length(delta_boot)` = nombre de lignes finies de `z_boot`).
   - *Cas négatif* : deux lignes distinctes permutées (précondition `!identical()`) font échouer le contrôle sur `DW` ou `AD`, statistiques continues.
5. **Aucun tirage nouveau.** Nombre d'appels de `usp_simuler()` = `tirages` (enveloppe de comptage) ; `.Random.seed` intact après `engine_plots_data()` et `engine_enveloppes_regime()`, qui n'appellent pas `engine_sous_graine()`.
6. **`plots_data`.**
   - Les 24 éléments existants sont `identical()` en entier.
   - `enveloppes_regime` est en dernier, avec ses quatre champs dans l'ordre.
   - Sous V3b, `qq$bandes` et `spread` sont `identical()` aux sorties directes des deux fonctions sur `z_boot_regime`, et à un recalcul indépendant (quantiles de type 7, taux par les rangs, aides existantes `ordres()` et `taux_417()`).
   - `qq$bandes$theorique` est `identical()` à `sort(qqnorm$theorique)`.
7. **Valeurs sur `premium_interieur`** (B = 999) : celles du § 2.4, taux exacts (95/999, 91/999), k = 7, largeur 1,2394 à 1e-4.
   - *Cas négatif contre le repli silencieux* : après la garde « bandes conditionnelles non `NULL` et finies », elles ne sont **pas** `identical()` aux inconditionnelles.
8. **Sous V1** (J1, volumes constants, `refit = FALSE` en appel direct) : `qq` et `spread` `NULL`, `motif` égal à `motif_v1`, `variante` `"V1"`. `boot` sans `p_mc_regime` : `variante` `NA` et motif fixe.
9. **Régime rare**, par `engine_enveloppes_regime()` sur un `boot` fictif.
   - 0 et 19 lignes : aucune bande, motif `b_min`.
   - 20, 49 et 499 lignes : ponctuelle seule, motif `b_min_sim`.
   - 500 lignes : deux bandes.
   - Bout en bout : J2 à B = 99 donne 99 retenus et une bande ponctuelle seule (mesuré au prototype).
10. **Batteries** vertes sous `LC_ALL=C.UTF-8` ; concordance `--strict` à 0 ; `reserve2` et `reserve2_trapeze` identiques ; `tests/outils_tests.R` non touché.
11. **Surface documentaire** listée par `coder` (commentaires du moteur du § 1.6, et phrases du `.tex` du risque 6).

## 5.2 Étape 6b (affichage)

12. **Sous V1 et objet antérieur** : suite d'appels graphiques (base R) et traces (plotly) identiques à celles d'un `pd` sans l'élément.
13. **Sous V3b** : aplats inconditionnels inchangés, contours ajoutés, libellé exact présent, k et B_eff lus dans le moteur.
    - *Cas négatif* : niveaux forgés (0,80 et 0,95) restitués, aucun « 90 % » en dur (modèle du test existant de `plot_spread()`).
14. **Régime rare** : `boot` à 499 lignes, contour ponctuel seul et motif ; à 19 lignes, aucun contour et motif.
15. **Aucun calcul** : contrôle statique que les deux tracés n'appellent ni `quantile`, ni `sort` sur des bornes, ni `lowess`.
16. **Rapport figé** produit sans erreur sur un résultat V3b **fraîchement calculé**, branche PNG. Les rapports construits sur les références n'exercent le chemin nouveau qu'après l'étape 7.

## 5.3 Étape 7

17. Tableau avant / après : uniquement des feuilles ajoutées (`bootstrap$z_boot_regime`, `plots_data$enveloppes_regime…`), aucune feuille existante au-delà de 0. Sinon PM-3.

## 5.4 Risques

1. **Assertions qui figent la fin des listes** (numéros de `d9f8bb0`) :
   - `bootstrap` : `test_enveloppe_qq.R:66`, `test_lr_delta.R:163`, `test_p_famille.R:393`, U7 ;
   - `plots_data` : `test_enveloppe_qq.R:153`, `test_enveloppe_spread.R:164`, `test_lr_delta.R:159`, `test_incertitude_bootstrap.R:86` et `:152`, `test_controles_entree_partie_2.R:413` et `:673`.
   - À amender dans le commit de 6a.
2. **Références** : la batterie de reproductibilité est rouge par structure entre 6a et l'étape 7 (attendu). `comparer_objets()` traite une feuille `NULL` et signale son ajout comme écart de structure (*vérifié* sur une copie en mémoire).
3. **Dépendance aux indices** : lecture des colonnes de `stats_boot` par nom (colonne `Bartels` de #48 en fin) ; aucune indexation croisée entre `enveloppes_regime$qq$bandes` et `qqnorm`.
4. **Rapport figé** : empreinte du résultat changée pour tout résultat lognormal ; rendu changé sous V3b seulement.
5. **`test_garde_ecrasement`** : non touché tant qu'aucun script de mesure à `--ecrire` n'est créé. Les chiffres que `docwriter` citera viennent des assertions du critère 7 (règle de #164). Un script nouveau serait le dix-huitième, à inscrire dans les trois listes.
6. **Concordance et documentation** : le contrôle va du document vers le code ; une fonction nouvelle non citée ne le fait pas tomber (*hypothèse*, d'après l'en-tête du script). Trois phrases du `.tex` deviennent fausses entre 6a et l'étape 8 : l. 1688 et l. 19655 (« dernier élément » pour `stats_boot`), l. 3053 (« ni les résidus réajustés »). Elles sont à la charge de `docwriter` (règle 9).
7. **Batterie sous Windows (JS3)** : le point 5 du critère de l'ADR 0006 couvre les matrices de réplications, pas les bornes d'enveloppe. Une borne conditionnelle au-delà de 1e-6 arrêterait la batterie, sans extension d'avance. Le risque existe déjà pour les bornes inconditionnelles et n'a pas été observé.
8. **Lisibilité** : graphique dispersion-niveau en demi-largeur à 330 px, avec quatre objets et jusqu'à trois lignes de sous-titre. À mesurer par `app-review` ; à défaut, retour au mainteneur.
9. **Durées** : `test_p_mc_regime.R` et sa partie 2 sont à 105 s et 112 s. Les tests nouveaux vont dans `test_enveloppe_qq.R` (37 s) et `test_enveloppe_spread.R` (24 s) ; un bootstrap V3b de J2 à B = 999 coûte environ 14 s (mesuré en session).
10. **Travail concurrent** : l'étape 6 part de l'état commité après l'étape 5, non de l'arbre en cours.
11. **Constat adjacent pour l'étape 4** (non mesuré) : `oracle()` de `tests/unitaires/outils_p_mc_regime.R` (l. 51-58) lit les colonnes du TSV de #229 par `NOMS <- names(USP_CATALOGUE_MC)`. Une entrée `Bartels` au catalogue y demande une colonne absente du TSV.

# 6. Contradictions et questions

- **Aucune contradiction avec un ADR accepté** ; PM-4 n'est pas ouvert.
  - ADR 0014 : le levier P1 est précisé (conservation, non calcul) ; la décision et ses sept points sont inchangés.
  - ADR 0001 : aucune p-value ni verdict.
  - ADR 0003 et 0004 : ni catalogue ni graine touchés.
  - ADR 0016 : la fonction nouvelle vit dans `engine.R` ; les substitutions de test passent par `environment(run_engine)` ou par une copie locale (`boot_enveloppe()`).
  - Exigences § 4 : toute quantité tracée est calculée dans le moteur.
- **Q-S10-7 — Sous V1 (δ̂ au bord, cas courant), que dit le graphique ?**
  - (a) Rien de plus : graphique inchangé, motif dans l'objet seul.
  - (b) Une ligne de sous-titre « enveloppe conditionnelle sans objet : delta estimé au bord 1 », traduite par la table de `texte_p_mc_regime()`.
  - **Recommandation : (a).** Au bord, la bande tracée est déjà celle de la loi de référence des p ; (b) charge le cas courant et change le rendu des quatre cas de référence à δ̂ = 1.
- **Q-S10-8 — Forme du « en regard ».**
  - (a) Superposition sur le même graphique, contours conditionnels sur aplats inconditionnels.
  - (b) Second panneau à côté du premier (sorties nouvelles dans `app.R`, entrées nouvelles au rapport).
  - **Recommandation : (a).** Un écart de 7,7 % ne se voit qu'en superposition ; (b) touche trois couches au lieu d'une et rouvre la mise en page (#500, #582).
- **Point pour `actuary`** (audit de 6a ou visa de l'étape 9), sans question au mainteneur : entre 20 et 49 tirages retenus, le libellé « (référence des p Monte-Carlo) » accompagne une bande alors que les p manquent. Je garde le libellé constant : il désigne la loi. Le rendre conditionnel imposerait un champ de plus dans le moteur.

# Retour

- **Statut : `partiel`.** La forme est arrêtée et prototypée. Il manque le rendu graphique (non produit, base R comme plotly), la lisibilité à 330 px, et les décisions Q-S10-7 et Q-S10-8.
- **Résultat.** `bootstrap$z_boot_regime` et `plots_data$enveloppes_regime`, par `engine_enveloppes_regime()` ; affichage par superposition ; textes de l'étape 3b prêts (§ 4) ; critères et risques de l'étape 6 (§ 5).

**Couverture du lot**

| Issue | Tâche | Branche |
|---|---|---|
| #386 | étapes 3b, 6a, 6b, 7 (puis 8 à 10) | S10, `claude/bartels-et-enveloppes` |
| #48 | étapes 4 et 5, inchangées ; la forme de #386 n'y impose rien | S10 |
| #385 | fermée (PR #393) ; dépendance satisfaite | — |

- **Dépendances** : aucune ajoutée ni retirée. #386 reste après #48 pour l'ordre des commits et pour le critère 4 (`stat_bartels()`), non pour la forme.
- **Issue nouvelle** : aucune.

**Preuves**

- *Vérifiées* : identité des 17 champs du bootstrap avec et sans le champ (J2 à B = 999 et 99, J1 à B = 999) ; alignement sur `DW`, `Runs`, `AD` et `SW`, et détection du cas négatif ; compte des appels de `usp_simuler()` ; valeurs du § 2.4 et tranches du régime rare ; traitement de `NULL` par `comparer_objets()` ; structure des références (17 champs, 24 éléments de `plots_data`, k = 7) ; lecture du code aux lignes citées de `d9f8bb0` ; état de l'arbre en fin de consultation (`git status`).
- *Hypothèses* : `f$z` fini pour tout jeu (999 sur 999 sur J2 ; les fonctions d'enveloppe filtrent de toute façon) ; taille de la référence ; concordance `--strict` insensible à une fonction non citée ; équivalence de « delta estimé » et de δ̂ dans le libellé ; les fichiers modifiés dans l'arbre sont ceux de l'étape 4.
- *Non vérifiées* : rendu et lisibilité ; dérive des feuilles nouvelles sous Windows ; niveau de la bande conditionnelle à T = 8 ; constat adjacent sur `oracle()` ; scripts hors CI qui appellent `usp_bootstrap()` (lus par nom d'après l'ADR 0014, non relus un à un).

**Informations manquantes.** Mesure de rendu par `app-review` ; plotly installé ou non dans la session de l'étape 6.

**Décisions non résolues.**
- Q-S10-7 et Q-S10-8 : mainteneur.
- Acceptation de l'annotation de l'ADR 0014 : mainteneur (étape 3b).
- Libellé dans la fenêtre 20-49 : `actuary`.
- Écart de libellé de l'avis d'`actuary` (0,291 contre 0,131 sont les bornes simultanées) : à corriger par une note dans la synthèse, par la session.

**Critères déclenchés** (routage § 4) : ADR 0014 annoté ; contrats partagés : objet `usp_engine` (`bootstrap`, `plots_data`) ; seuil « macro » : moteur et affichage ; aucun résultat existant changé ; aucun désaccord entre agents ; écart à l'ordre du plan à tracer par la session : l'étape 4 a commencé avant la fin de l'étape 3.

**Prochaine action recommandée.** 1. La session verse cet avis et soumet Q-S10-7 et Q-S10-8 au mainteneur avec le texte du § 4.1. 2. `architect` porte l'annotation et les entrées de `CONTEXT.md` (étape 3b). 3. L'étape 6 se fait en deux livraisons, après l'étape 5.
