> *Rédigé par audit (IA).*
> Revue finale complète (règle 10) de `claude/p-values-et-lois`, PR #740. Tête relue : `3346e271`. Base : `origin/main`, `11efca11`. Moteur : `R/engine.R`, md5 `72cb92b59a10ca68718f6bebde8f2174`. 28/12/2026.

# Revue finale de C2-2 : p-values et lois (#712 à #716, mineur 3 m-4 de #736)

## Verdict : conforme avec réserves

- **Le moteur est conforme. Aucun constat ne demande de le changer** ; les trois visas du mainteneur ne sont pas rouverts.
- **Un constat majeur, hors du moteur (C-1)** : une fois la branche éphémère supprimée, les tableaux visés de #713 et de #714 ne peuvent plus être rejoués. La correction tient en deux SHA dans un script de `tests/`. À faire avant la sortie du brouillon et avant la suppression de `claude/regeneration-712`.
- **Deux mineurs** (m-1, m-2).

## Constats

### C-1, majeur : le script des tableaux dépend de deux commits absents de la branche

- **Emplacement** : `tests/tableau_p_values_et_lois.R:1244` et `:1246` (`SECTIONS`, champ `avant` de « 713 » et de « 714 »).
- **Défaut** : le moteur « avant » est lu par `git show` dans `5ecc3cb4` et `516bdd8f`. Ces commits n'existent que sur `claude/regeneration-712`, dont `docs/handoff.md` (§ 3, point 3) demande la suppression.
- **Scénario** : après la fusion et la suppression, un relecteur clone le dépôt et relance `--issue 713` ou `--issue 714`. Le script refuse, en accusant à tort un « clone superficiel ». Deux des trois tableaux visés par le mainteneur ne sont plus vérifiables par la commande qu'ils citent.
- **Mesure**, dans un clone de la seule branche de travail (`git clone --no-local --single-branch`) :

```
$ git branch -a --contains 5ecc3cb4        ->  remotes/origin/claude/regeneration-712  (seule)
$ Rscript tests/tableau_p_values_et_lois.R --issue 713
REFUS : git show 5ecc3cb4…:R/engine.R a echoue (clone superficiel ?)      code 1
$ Rscript tests/tableau_p_values_et_lois.R --issue 714
REFUS : git show 516bdd8f…:R/engine.R a echoue (clone superficiel ?)      code 1
```

- **Correction** : pointer les commits de la branche qui portent le même moteur, md5 inchangés.

| Section | `avant` actuel | `avant` à écrire | md5 du moteur, identique |
|---|---|---|---|
| 713 | `5ecc3cb4…` | `745438658d2e132548def76e2249e33359a28d46` | `02e2ce09…` |
| 714 | `516bdd8f…` | `68a0e9efc006256904687a5af045ede9b639fa0b` | `15794301…` |

- **Correction éprouvée** dans ce même clone, par `--avant` et `--md5-avant` : #713 au commit `68a0e9ef` et #714 à la tête rendent `CONTROLES OK`, avec les lignes de résultat des tableaux visés. Seule la provenance diffère.
- **Dans la même retouche** : retirer les commentaires périmés « avant : a figer au SHA […] d'ici la, donner --avant » (l. 1236-1237 et 1241-1242).
- **Sans effet sur les visas** : ni `R/engine.R` ni les tableaux versés ne changent. C'est la retouche de script prévue par la skill `verifier-reproductibilite` (« Portée ») : consigner dans la PR le md5 du moteur et le `diff` vide des lignes de résultat.
- **Qui tranche** : personne, `coder` corrige. Ne pas supprimer `claude/regeneration-712` avant.

### m-1, mineur : le script ne dit pas que la section 713 échoue au moteur final

- **Emplacement** : `tests/tableau_p_values_et_lois.R`, en-tête (l. 14-22) et `section_713()`.
- **Défaut** : `--issue 713` rend `CONTROLES ECHEC` depuis #714. C'est attendu (voir plus bas), mais seuls la PR et le handoff, qui sera réécrit, l'expliquent.
- **Mesure** : code 1 à la tête ; code 0 au commit `68a0e9ef`.
- **Suggestion**, avec C-1 : une ligne d'en-tête, « section 713 : à rejouer au commit `68a0e9ef` ; à partir de #714, le libellé `loi` de Mann-Kendall change aussi sur les jeux à ex æquo ».

### m-2, mineur, déjà connu : renvoi de preuve de la fiche des suites sur ratios bruts

- **Emplacement** : `docs/latex/doc_tests_usp.tex`, `fiche:suites-ratios-bruts`, rubrique 5, « ou inopérant (ci-dessus ; vérifié par `test_regimes_p_exactes.R`) ».
- **Constat confirmé par lecture des deux fichiers** : `test_regimes_p_exactes.R` ne vérifie que le test sans p-value retenue. Le test inopérant l'est dans `test_ex_aequo.R` (« #713 jeu du rapport »).
- **Gravité inchangée.** Je recommande de citer les deux fichiers, puisque le PDF n'est pas encore produit. Le mainteneur est déjà saisi.

## Critères d'acceptation

| Issue | Critères | Constat |
|---|---|---|
| #712 | p = 0,050 et `ALERTE` au coin 7 × 7, graine 12 ; Smirnov à T = 11 ; rang de famille / N égal à la p ; assertion à 0,021 ; énumération à T = 8 ; références ; tableau et visas ; document | tenus |
| #713 | condition `n1 + n2 < 2 * floor(n / 2)` sur ratios, résidus et ligne Merz-Wüthrich ; égalité loin de la médiane sans effet ; p exacte gardée ; `ALERTE` → `INFO` ; références ; tableau et visa ; fiche | tenus. En Merz-Wüthrich, la condition porte sur l'observé seul, choix écrit au code, à l'ADR 0003 et au document |
| #714 | égalité à `cor.test()` aux sept T demandés ; champ `loi` ; commentaire retiré ; tableau 1 du document ; références ; tableau et visa | tenus |
| #715 | « LR = 0 » seulement si LR vaut 0 ; test réécrit ; surface sans « au bord » ; diagnostic sans verdict ; références ; tableau validé par `actuary` | tenus |
| #716 | cinq marges écrites justes, attendus en dur ; aide réécrite ; références | tenus. La lecture de l'aide par `actuary` n'est attestée que par le message de `2218ceee`, sans pièce versée |
| #736, 3 m-4 | titre et note de la surface à volumes constants | tenu |

Rejeu de 50 réplications de #677 (§ 2.5 du plan) : repris du corps de la PR, non refait.

## Vérifications exécutées

### Batteries, dans un clone à la tête

| Contrôle | Résultat |
|---|---|
| `test_unitaires.R --parallele` | 74 fichiers, 5 763 assertions, 0 échec, 1 échec attendu, code 0 |
| `test_reproductibilite.R` | 7 cas, 0 échec, code 0 |
| `comparer_references.R --seuil 0` | 0 feuille non identique sur les sept cas, code 0 |
| `concordance_doc_moteur.R --strict` | 0 écart, code 0 |
| Compilation du `.tex`, trois passes | 502 pages, aucune erreur, aucun renvoi indéfini |
| `controle_doc_nd.R --bloquant` après compilation | 0 violation, code 0 |
| CI de `3346e271` et des sept commits de code | verte |
| Contrôle des mots-clés de fermeture | 22 commits et corps de PR, aucun, code 0 |

La PR annonce 5 756 assertions. Les 7 de plus viennent de `test_controle_doc_nd.R`, qui rend 355 assertions ici et 348 en CI. Ce n'est pas un défaut.

### Tableaux versés

| Contrôle | Résultat |
|---|---|
| Tableaux de #712, #713, #714 : objet git au commit visé, au commit d'entrée et à la tête | identiques trois à trois |
| `R/`, `app.R`, `tests/` : commit visé contre commit d'entrée | aucune différence, trois fois |
| Code depuis `ab9661df` | aucun changement de `R/`, `app.R` ni `tests/` |
| #712, #714 et #715 rejoués à la tête | `CONTROLES OK`, lignes de résultat identiques ; seule la provenance diffère |
| #713 rejoué à la tête | `CONTROLES ECHEC`, expliqué ci-dessous |

**L'explication de la PR sur #713 est exacte.** Entre les moteurs `02e2ce09` et `72cb92b5`, une ligne de plus change sur chaque jeu lognormal à ex æquo : « Tendance monotone du ratio S/P », et dans cette ligne le seul champ `loi` (contrôlé champ par champ sur deux jeux). Aucune p, aucun verdict ni aucun σ_USP ne s'écarte du tableau visé ; seuls bougent les décomptes « lignes de test changées » du § 2 (+1) et les contrôles à liste fermée.

### Force des tests nouveaux : 25 mutants

24 mutants sont détectés par une assertion de comportement.

| Issue | Mutants | Détection |
|---|---|---|
| #712 | comptage exact dans `engine_p_mc()` ; dans `.engine_minp_rangs()` ; un seul côté du bilatéral ; plancher 0 au lieu de 1 | `test_plancher_mc.R`, `test_p_famille.R` |
| #713 | condition trop large, trop étroite ; condition appliquée aux réplications Merz-Wüthrich ; Z de la ligne non rétabli ; motif retiré (deux catalogues) ; motif posé sans Z ; mauvais plancher sur u | `test_ex_aequo.R` |
| #714 | borne à 48, à 50 ; ex æquo tu dans `loi` ; T > 49 tu dans `loi` ; mention retirée du commentaire | `test_lois_exactes.R`, `test_regimes_p_exactes.R` |
| #715 | règle à l'observé seul, aux simulations seules ; règle étendue à π̂ constant ; « LR = 0 » sur un LR positif ; surface « au bord » ; note de l'interface | `test_lr_delta.R`, `test_textes_inconditionnels.R`, `test_volumes_constants.R`, `test_rapport_html.R` |
| #716 | format `%.0f` | `test_inoperance.R` |

Le 25e, `%.3g` au lieu de `%g`, passe l'assertion sur les cinq marges : aucune n'a plus de trois chiffres significatifs. Seul le cas négatif, qui cherche la chaîne du format, le signale. Sans portée pratique : le pas de saisie est de 0,01.

### Scénarios adverses, moteur de `main` contre moteur final

- **Lognormale**, 41 jeux, B = 199 : T = 5 à 60, volumes variables, constants et dans la bande de tolérance ; ex æquo à la médiane, triple égalité, un seul côté.
- **Merz-Wüthrich**, 17 calculs : coins 5 × 5 à 8 × 8 sur trois graines, facteurs égaux, colonne dégénérée, changement d'unité.
- **Résultat** : `parametre_final` identique partout ; toute p dans [0, 1], aucun `NaN` ; en lognormale, `p_mc >= p_min_mc` partout. Les seules lignes changées sont celles des issues : LR dans la bande, suites à ex æquo à la médiane avec leurs p de famille, Mann-Kendall de 13 à 49 années, Smirnov et corrélation par comptage des égalités.
- **Condition des suites** contre une définition indépendante, 20 000 vecteurs de longueur 3 à 14 : 0 écart.

### Lecture

- **Architecture** : aucun calcul hors du moteur ; l'interface lit `surface$au_bord`. Aucune source d'aléa nouvelle, aucun paquet nouveau.
- **Plateforme** : aucune grandeur issue du bootstrap ni de l'optimiseur n'entre dans un `detail` nouveau. Les attendus Monte-Carlo en dur des tests passent aussi en CI.
- **Contrôles qui ne peuvent pas échouer** : le script des tableaux refuse les résultats vides, compte ses cas et exige un cas négatif par motif. Tous sont détectés, hors l'échec expliqué de #713.
- **ADR 0003 et `CONTEXT.md`** : chiffres remesurés et justes (32 et 13 entrées, 14 à `extremes`, cinq à `non_definie` ; p minimales 0,2, 0,057, 0,057, 0,016 et 0,016 de T = 8 à 12).
- **Document** : textes conformes au code sur le LR, les suites, Mann-Kendall, l'index et le comptage des égalités. Aucune mention périmée de la borne 12 ni de « borne atteinte par l'estimation » comme lecture unique de LR = 0.
- **PR** : visas, SHA et chiffres des tableaux exacts. Les mineurs déjà écartés le restent ; aucun ne change de gravité.

## Non refait

- Rejeu de #677 et avis sur #612 : lus, non exécutés.
- Mesures du document sans script versionné : non remesurées, déjà refaites par deux consultations d'`actuary`.
- Mesure au navigateur : relève d'`app-review` et de la fin de branche.
- Références au seuil 0 aux trois moteurs intermédiaires : établi par la CI de chaque commit et par les tableaux, non relancé.

## Questions pour `actuary`

Aucune nouvelle. Les textes nouveaux du registre (`MOTIF_MC_RUNS_EX_AEQUO`, `MENTION_MK_HORS_LOI_EXACTE`, variantes du champ `loi`, lectures du LR) ont déjà été lus (`actuary-2`, `actuary-3`, `actuary-6`). Aucun champ `reference` ne change.

## Hors périmètre

Aucun constat.

## Avant la sortie du brouillon

1. Corriger C-1, avec m-1, dans un commit `tests:` ; relire ce diff.
2. Régler m-2 avant le PDF.
3. Seulement ensuite, supprimer `claude/regeneration-712`.
