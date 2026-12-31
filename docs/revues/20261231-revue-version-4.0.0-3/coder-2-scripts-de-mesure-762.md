**#762 : le script de couverture est réparé. Le second, `niveau_mw_trapeze_t8.R`, n'est pas modifié, car deux de ses trois échecs ne sont pas des collisions de graines.**

**Patch** : `/tmp/claude-0/s/133555905580/scratchpad/cod16/762.patch`
- Il touche `tests/couverture_ic_sigma_mw_t8.R` et `tests/unitaires/test_outillage_mesure.R`.
- Mon clone était à `c58583b4`, et le dépôt d'origine est depuis passé à `8d6f2ac7`. `git apply --check` y passe quand même.
- Rien n'a été modifié, commité ni poussé dans le dépôt d'origine.

## Script 1 : `couverture_ic_sigma_mw_t8.R`

**Cause, mesurée avant correction** (`LC_ALL=C.UTF-8 Rscript tests/couverture_ic_sigma_mw_t8.R --essai`) : code 1 en 43 s. Seul le contrôle 10 échoue : `littéraux L dont [L ; L + 20000] touche une plage : 387000000, 387500000, 393100000`. Un `grep` de ces trois valeurs trouve deux sortes de lignes :
- `PLAGE_EXT_387 <- c(387000000, 393100000)`, dans `couverture_ic_sigma_mw_imbrique_t8.R` (l. 282), `niveau_mw_trapeze_t8.R` (l. 260) et `simulation_jm1_trapeze_t8.R` (l. 316) : des réservations faites pour éviter ce script ;
- `GRAINE_TRI_387 <- 387000000; GRAINE_BOOT_387 <- 387500000; R_FIL <- 20L`, dans l'imbriqué (l. 276) : son contrôle 7 rejoue volontairement les 20 premiers triangles de P1 de #387.

**Correction** : une fonction `litteraux_graines()` écarte deux formes de ligne exactes, et le détail du contrôle les nomme.

**Deux points qui vont au-delà du modèle #741, à valider :**
1. La plage admise est `c(graine_tri(1, 0), max(M))`, soit 387000000 à 393100000, et non `c(min(M), max(M))`, qui commence à 387000001. C'est la forme que les trois autres scripts déclarent, et la base n'est jamais tirée.
2. La ligne de rejeu est une **seconde exception**, qui n'est pas une déclaration `PLAGE_`. Je la classe en fausse collision parce que le rejeu est voulu. Elle n'est admise que dans le seul fichier imbriqué, avec les deux bases exactes et un `R_FIL` d'au plus 5 chiffres. L'autre voie serait de modifier le script de #610, ce que je n'ai pas fait.

**Tests** : un cas (x) dans `test_outillage_mesure.R`.
- Cas positifs : la déclaration exacte, la ligne de rejeu dans le fichier admis, et le dépôt réel.
- Cas négatifs : `set.seed()` dans la plage, suite de ligne, sous-plage ou plage qui déborde, commentaire, autres valeurs, et la même ligne de rejeu dans un autre fichier.

**Vérifications :**

| Commande | Résultat |
|---|---|
| `couverture_ic_sigma_mw_t8.R --essai` après correction | code 0, `INTEGRITE OK`, 55 s ; `touche une plage : aucun` |
| `tests/unitaires/test_outillage_mesure.R` | 136/136, 353 s |
| `tests/unitaires/test_garde_ecrasement.R` (il lit ce script) | 321/321, 44 s |

La batterie complète et la mesure complète n'ont pas été lancées.

## Script 2 : `niveau_mw_trapeze_t8.R` (non modifié)

Son mode court est `--essai --archive-cl CHEMIN`. J'ai téléchargé l'archive CRAN publique `ChainLadder_0.2.21.tar.gz` dans le scratchpad ; son md5 est celui que le script attend. Résultat : code 1 en 40 s, `INTEGRITE ECHEC : (r297), (m4), (graines)`.

- **(m4)** : `run_engine()` rend `ok = TRUE, 0 motif(s)` sur les trapèzes 8x5, 8x6 et 8x7, alors que le contrôle exige un refus MW-04. La garde a été levée (`f9eaff7`), et l'en-tête du script dit déjà qu'il n'est « plus rejouable tel quel ».
- **(r297)** : une seule p de Monte-Carlo diffère (N, b = 1, `CorrDev`) : 0,890 dans le brut de #297, 0,894 au recalcul.
  - La cause est le commit `74543865` (#712). Avec `R/engine.R` de `74543865^`, (r297) est OK (13/13 quatre fois) ; avec celui de `74543865`, il échoue (12/13).
  - Essai fait sur un clone jetable, avec une ligne de trace ajoutée au script.
- **(graines)** : 567000000, 568000000 et 570500000 viennent de `simulation_jm1_trapeze_t8.R`, l. 292 (`GRAINE_TRI_567 <- …; GRAINE_BOOT_567 <- …; GRAINE_ORA_567 <- …`). C'est un rejeu de même nature que celui du script 1. Les déclarations `PLAGE_` sont déjà écartées par ce script.

Corriger les seules graines ne le rendrait pas relançable. Le réparer demanderait de revoir (m4), l'admission P1 et la comparaison au brut de #297, donc la logique d'une mesure publiée. La décision « Réparer » (CV-16) mentionnait ce second script comme non essayé : le choix revient au mainteneur, avec `actuary`. L'option la plus simple serait de le laisser tel quel et de le dire au suivi.

**Non vérifié pour le script 1** : il se relance, mais je n'ai pas vérifié qu'il redonne au bit près les valeurs publiées (B = 999). Depuis #712, des p de Monte-Carlo peuvent différer, comme en (r297) ci-dessus. L'essai tourne à B = 199 et ne permet pas de conclure.

## Commit proposé

```
tests: contrôle des graines de la couverture Merz-Wüthrich, fausses collisions levées (Refs #762)

Le contrôle 10 de tests/couverture_ic_sigma_mw_t8.R comptait comme collisions
les bornes de PLAGE_EXT_387, déclarée par trois scripts pour éviter sa plage,
et les bases que la couverture imbriquée (#610) rejoue volontairement : la
mesure de #387 ne pouvait plus être relancée.

litteraux_graines() écarte seulement la ligne PLAGE_<nom> <- c(L1, L2) égale
à la plage réservée et, dans le seul script imbriqué, la ligne des bases
rejouées ; le détail du contrôle les nomme. Cas de test (x) dans
tests/unitaires/test_outillage_mesure.R.

Tests seuls : aucun résultat du moteur, nombre publié ni .rds ne change.
Surface d'impact documentaire : aucune.
```

**Surface d'impact documentaire : aucune.** Le document nomme le script de couverture (l. 7348-7351) et cette phrase reste juste. Il ne nomme pas `niveau_mw_trapeze_t8.R`.
