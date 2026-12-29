# Audit léger : #715 et mineur 3 m-4 de #736 (diff non commité de `wt715`)

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur. Il y a deux mineurs et deux questions pour `actuary`.

Fichiers audités : `R/engine.R` md5 `6d4565a0e6c843c1bb044ffc0b7df84a`, `tests/tableau_p_values_et_lois.R` md5 `617b0fda72f1339ebe1c2e62f56f639c`. Les deux md5 sont inchangés à la fin de l'audit. Les essais ont tourné dans des clones, sous `/tmp/claude-0/s/784234532199/scratchpad/audit715/`. Rien n'a été écrit dans `wt715` ni dans `wt712`.

## Constats

**M1 (mineur) — le moteur « avant » du tableau n'isole pas #715.**
- Emplacement : `tests/tableau_p_values_et_lois.R`, `SECTIONS[["715"]]$avant` = `11efca11`. L'en-tête du script dit : « avant est le commit qui precede celui de l'issue ».
- Mesure : le moteur de `11efca11` a pour md5 `1cf8d7af…`, celui de HEAD (`6ed2d2b6`) `2605ef50…`. L'écart est la ligne `%.0f` → `%g` de #716 (`git show 6ed2d2b6 -- R app.R`).
- Effet : aucun sur le tableau actuel, les témoins et les références étant identiques au bit. Mais si #716 est commité avant #715, le tableau couvre deux issues sans le dire.
- Correction : au commit final, prendre comme « avant » le commit qui précède réellement #715, avec son md5. `--avant` et `--md5-avant` le permettent déjà. Sinon, l'écrire dans la provenance. Même point pour #712 à #714.
- Hors périmètre : sans objet (branche en cours).

**M2 (mineur) — le commentaire attribue le LR au « bruit d'arrondi des volumes », ce que la mesure ne montre pas.**
- Emplacement : `R/engine.R`, en-tête de `usp_lr_delta()` (« bruit d'arrondi des volumes »), et « Ce qui change » du tableau (« n'y mesurait que l'arrondi des volumes »).
- Mesure : pertes `yb` de U12, LR(0) selon l'étendue relative e des volumes.

| e | LR(0) | LR / e |
|---|---|---|
| 3,4e-7 | 1,18e-6 | 3,47 |
| 9e-7 | 3,123e-6 | 3,47 |
| 1,01e-6 | 3,505e-6 | 3,47 |
| 2e-6 | 6,941e-6 | 3,47 |
| 3e-6 | 1,041e-5 | 3,47 |

- Le LR est proportionnel à e : c'est l'effet régulier d'un écart de volumes négligeable, pas un bruit numérique. La règle codée n'est pas en cause.
- Correction suggérée : « effet d'un écart de volumes inférieur à la tolérance ». La formule vient de l'avis d'`actuary` (§ 7), qui doit trancher (Q1).
- Si le texte du tableau change, le relancer avant le visa : le fichier visé doit entrer tel quel.

## Points demandés

**1. LR nul dans la bande.**
- Huit étendues de 0 à 2e-6 : LR et LR* exactement nuls aux deux bornes jusqu'à 9,99e-7, règle non appliquée dès 1,01e-6.
- 60 jeux aléatoires d'étendue inférieure à 1e-6 : 0 borne en défaut (LR, LR*, p du mélange à 1, p_mc absente).

**2. Chemins d'échec.** `if (lr == 0)` avec `NA` n'est pas atteignable : `usp_tests()` sort par `next` si `b$lr` n'est pas fini, avant d'appeler `txt_lr()`. Pannes injectées dans `usp_ajuster_contraint()`, à volumes dans la bande :

| Panne | Résultat |
|---|---|
| erreur R, objectif `NA`, `NaN` ou `Inf` | borne 0 « non applicable » avec `MOTIF_LR_DELTA_ECHEC`, aucune erreur ; un objectif non fini n'est pas transformé en LR nul |
| un tiers des réplications | 66 LR* nuls, `n_echec` = 33, dispersion nulle |
| toutes les réplications | motif « aucune replication finie », LR = 0 |

**3. Lecteurs de `surface$au_bord`.**
- Dans `R/` et `app.R` : trois `isTRUE()` et le nouveau test de `NA`, tous dans `plot_surface_objectif()` et `note_surface()`. `app.R` et le rapport passent par ces fonctions. `engine_table_tests()` et l'export xlsx ne lisent pas ce champ.
- Le script de tableau le lit par `is.na()` ou `identical()`.
- Les autres occurrences sont `fit$delta_au_bord` ou `usp_regime()$delta_au_bord`, inchangés.
- Rapport HTML généré dans la bande : 0 « AU BORD », 0 « incompatibilite », note « pas identifié » présente. Les 2 « au bord » restants sont la note générale sur l'intervalle bootstrap.
- Un résultat sauvé avant #715 garde l'ancien affichage (`TRUE`), sans erreur.

**4. Tests nouveaux.** Quatre fichiers : `test_lr_delta`, `test_textes_inconditionnels`, `test_volumes_constants`, `test_rapport_html`.
- Nouveau code : 459 assertions, 459 ok.
- Tests nouveaux sur l'ancien moteur et l'ancien affichage (HEAD) : 8 échecs, exactement les assertions #715 attendues (U12 ×4, `au_bord` ×1, U182-2 ×1, titre ×1, note ×1). Le témoin U12 hors bande passe des deux côtés, comme prévu.

**5. `tests/tableau_p_values_et_lois.R`.** Exécution : `CONTROLES OK`, code 0, 87 s, 17 cas négatifs, 23 motifs couverts. σ_USP, verdicts et p retenues sont identiques sur les 15 cas.

| Altération | Résultat |
|---|---|
| moteur : LR* non annulés | code 1 |
| moteur : texte « LR = 0 » forcé | code 1 |
| moteur : règle appliquée partout | code 1, références comprises |
| moteur : `au_bord` à `FALSE` | code 1 |
| script : un cas témoin retiré | échec « 3 cas pour 4 attendus » |
| script : un cas négatif retiré | code 1, « motif sans cas négatif » |
| md5 faux | REFUS |
| `--avant` sans `--md5-avant` | REFUS |
| `--issue 712` ou absente | REFUS |
| moteur « après » égal à « avant » | REFUS |
| `--sortie` sur un fichier suivi | REFUS |

- **Extensible** : oui, un élément de `SECTIONS` par issue. Les outils communs et le contrôle d'ensemble ne dépendent pas de #715.
- **Limite normale** : une fois #712 à #714 dans l'arbre, relancer `--issue 715` pourra échouer sur les témoins. Le relevé ne vaut que pour le md5 imprimé.

**6. Références au seuil 0.** `comparer_references.R --seuil 0` : 7 cas conformes, 0 feuille non strictement identique, `reserve2` et `reserve2_trapeze` compris. Aucune régénération nécessaire.

**7. Architecture.** Conforme. Le `NA` est posé par le moteur ; l'affichage lit le champ et met en forme.

**8. Concordance.** `concordance_doc_moteur.R --strict` : 0 écart.

**Non exécuté** : `test_reproductibilite.R` en tant que tel (`comparer_references.R` au seuil 0 utilise le même comparateur) et la batterie unitaire complète (CI, selon ta consigne).

## Critères de l'issue

- « LR = 0 » seulement si LR vaut 0, et test réécrit : tenu.
- Titre de la surface à volumes constants : tenu.
- Diagnostic sans verdict, références inchangées : tenu.
- **Tableau validé par `actuary` : reste à faire.**

## Questions pour `actuary`

- **Q1** : formulation « bruit d'arrondi » (M2).
- **Q2** : juste hors de la bande, une très faible étendue donne encore une p Monte-Carlo basse.
  - À e = 1,05e-6 : LR(0) = 3,6e-6 et p_mc = 0,01 (B = 99), avec la lecture « p_mc faible : moins compatible ». À e = 9,99e-7, la ligne devient « LR nul ».
  - Ce saut à la tolérance existait déjà et ne porte que sur un diagnostic. Est-il acceptable tel quel ?
  - Sur 120 jeux d'étendue 1e-6 à 1e-4 avec une année faible (B = 99), la fausse phrase d'incompatibilité n'apparaît jamais hors bande.

**Textes nouveaux ou modifiés à relire par `actuary`** :
- `detail` : « LR > 0 sans p Monte-Carlo : ecart a la borne non juge » (texte de son § 7, posé à l'identique).
- Affichage : note « Volumes constants : delta n'est pas identifié… » de `note_surface()`.
- Aucun champ `reference` modifié.

## Surface documentaire pour `docwriter`

Dans `docs/latex/doc_tests_usp.tex`, vers les lignes 15204 à 15226 (fiche du rapport de vraisemblance) :
- LR et LR* annulés dans la bande de tolérance, pas seulement à volumes exactement constants ;
- motif de loi ponctuelle désormais exclu à volumes constants ;
- lecture « LR > 0 sans p Monte-Carlo ».

Lignes 2436 et 15767 : `surface$au_bord` vaut `NA` à volumes constants.
