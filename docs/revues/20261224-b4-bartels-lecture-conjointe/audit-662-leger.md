*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Audit léger de #662 : diff non commité de `w662` sur `16da61d`

**Conclusion : non conforme en l'état, pour un seul constat majeur (M1), à correction courte.** Le reste est conforme, avec 3 mineurs dans le périmètre et 1 constat hors périmètre.

Je n'ai rien écrit dans `w662` ni dans le dépôt. Mes copies perturbées et mes journaux sont sous `/tmp/claude-0/s/504854293778/scratchpad/a662/`.

## Constats

### M1. Majeur : le chemin `--scenario` ne contrôle pas la liste fermée ; il finit « Bilan : OK » avec une statistique inconnue
**Emplacement** : `tests/p_conditionnelle_regime_t8.R`, contrôle (b) (vers l. 2978-2986). `arret_brut221()` n'est appelé qu'en l. 2865 (`--prevol`) et l. 3129 (J1 et J2 seulement).

**Cause** : sur ce chemin, (b) ne compare que l'effectif (`NS == 31L`), et `F_R` est construit comme le reste. Aucun nom n'est comparé.

**Mesures** (`--scenario H0 --tranche 1/1 --R-P 1 --essai`) :

| Cas | Résultat |
|---|---|
| Ajout net d'une entrée `Nouvelle` au catalogue | code 1, `INTEGRITE ECHEC`, par (b) (32) et (a). La statistique n'est nommée que par (a), après tout le calcul. |
| **Remplacement à effectif constant** : `supFr` devient `supFx` dans le moteur, `premium.rds` refait dans la copie | **code 0, « Bilan : OK », `INTEGRITE OK`** ; `supFx` est mesurée et figure dans la sortie |
| **Liste périmée** : `c("Bartels", "Fantome")` | **code 0, « Bilan : OK »** ; le T0 écrit « non couvertes : Bartels, Fantome » |

- **Réponse à votre point 1** : le code 1 suffit pour un ajout net, car `--combiner` refuse une tranche sans `INTEGRITE OK` (vu au code, non rejoué). Il ne suffit pas au critère « arrête **toujours** ».
- Le remplacement est plausible : le catalogue a déjà perdu LB1, BP2 et LB1r, puis gagné Bartels. (a) ne protège que tant que les références n'ont pas été régénérées.
- `--jeu J3` en mesure n'appelle pas non plus le contrôle. Je l'ai seulement lu : mon essai s'est arrêté avant, faute de `--grille-brut`.

**Correction suggérée** : appeler `controler_liste_fermee()` une fois pour tous les chemins de calcul, avant le calcul, sur l'en-tête du brut J1 de #221 (`F_BRUT221` est déjà défini pour tous). Garder les deux appels existants. Rejouer ensuite les deux cas en gras. Aucune décision requise.

### m1. Mineur : commentaires devenus faux
- **`tests/p_conditionnelle_regime_t8.R:264-265`**, dans un fichier du diff : « sur un chemin encore executable (J1 et J2 ne le sont plus, voir (t2)) ». J1 et J2 le redeviennent, et (t2) dit désormais le contraire.
- **`tests/calibration_mc_t8.R:103-106` et `:888-889`**, non touché : « ne sont plus executables depuis #48 ». La spécification B.2 demande d'adapter les commentaires de ce script.
- À corriger dans le même commit que #662.

### m2. Mineur : la garde de noms de `t1bis_courantes()` n'est pas testée isolément
- **Emplacement** : `tests/unitaires/test_outillage_mesure.R`, section (v).
- **Mesure** : après retrait de `!setequal(tb$stat, attendues)` dans la grille, 9 assertions sur 9 restent vertes. Les cas « Inconnue » et « retirée absente » sont déjà arrêtés par le nombre de lignes.
- **Correction** : ajouter un cas à effectif constant, par exemple `tb_f(c(ST_F, "LB1", "BP2", "Inconnue"))`, attendu `NULL`.

### m3. Mineur : `STATS_RETIREES_221` ne vit que dans la grille
`controler_liste_fermee()` ne signale pas une statistique du brut absente du catalogue, conformément à la spécification. Un nouveau retrait est vu par (s) dans la grille, et seulement par l'effectif de (b) dans l'autre script. Rien à faire si M1 est corrigé.

### Hors périmètre : `tests/conservatisme_interieur_t8.R:1021`
- Ce troisième script lit le brut de #221 et s'arrête aussi à cause de Bartels.
- **Mesure** : `--jeu J1 --tranche 1/1 --R 2` donne « colonnes b, regime ou p_mc:<stat> absentes ». Il ne fait pas partie des deux scripts de CV-19.
- **Tri ADR 0018** : E6 (reproductibilité) si l'on y range les scripts de mesure, comme `actuary` l'écrit pour Q-1 ; sinon « aucun ». À porter au mainteneur.

## Points demandés

1. **Arrêts à la lecture du brut : conforme.**
   - Statistique inconnue : code 1 et message qui la nomme pour la grille, J1, J2 et `--prevol` J1, J2, J3.
   - Liste périmée dans les deux sens (`Fantome` absente du catalogue, `supFr` présente au brut) : code 1 et message exact pour la grille, J1 et `--prevol` J3.
   - Chemin H0 : voir M1.
2. **Contrôles (graines) et (s) : conformes.**
   - J'ai placé 20800001 et 20800000 dans le moteur, 20810003 et 20800000 dans `tests/unitaires/`, 20800000 dans `tests/*.R`. Le contrôle relève `20800000, 20800001, 20810003` et échoue.
   - Seule la valeur 20800000 est écartée, et dans les seuls `R/engine.R` et `tests/unitaires/`. L'ajout du moteur se justifie : la valeur est dans le commentaire de `R/engine.R:2828`. Limite : une graine 20800000 écrite en dur dans le code de ces fichiers ne serait plus relevée.
   - (s) : un seul compte de T1 bis J1 augmenté de 1 donne « J1 ÉCHEC, J2 OK ». Les 93 cellules des 31 statistiques courantes restent comparées.
3. **`puissance_t8.R` : conforme.**
   - `diff` avec `18c8107` (md5 `f952813e…`) : les trois lignes d'en-tête seulement.
   - Faits exacts : le T0 de `20261128-issue48-familles-ln.md` cite le commit `89177c7…` et le md5 `c20fa15f…`, égal à celui du script à ce commit.
4. **Conclusions vides et mutations : conformes, sauf m2.**
   - Catalogue vide, brut vide et catalogue réduit à la liste sont refusés.
   - Quatre mutations sont détectées : garde « statistique inconnue » retirée, garde « présente au brut » retirée, exclusion des graines élargie à toute la plage, liste vidée. Une survit (m2).
   - Le retrait de l'exclusion dans `hors_t2()` n'est pas vu par `test_affichage_regime_t8.R`. À la lecture, le contrôle (b) du script (44 lignes) l'attraperait.
5. **`test_outillage_mesure.commit1.R` : cohérent.**
   - C'est `HEAD` moins la section (v) de #48 et son en-tête.
   - Sur `HEAD`, avec le nouveau `puissance_t8.R` et ce fichier : `test_outillage_mesure` 104/104, `test_copies_fk` 27/27, `test_affichage_regime_t8` 73/73. Ce premier commit peut être fait seul ; M1 ne le touche pas.

## Autres vérifications
- `concordance_doc_moteur.R --strict` : 0 écart.
- `R/` et `docs/` sont inchangés dans le diff : aucune référence concernée, et la correspondance avec le `.tex` reste à `docwriter`.
- **Relevé dans les journaux de `coder`, non rejoué** :
  - code final : `test_garde_ecrasement` 207/207, `test_outillage_mesure` 113/113 ;
  - essais J1, H0, grille réduite et `--familles` : « Bilan : OK » ;
  - pré-vols J1, J2, J3 : aucune erreur.
- **Non exécuté** : `test_reproductibilite.R` et la batterie unitaire complète.

**Questions pour `actuary`** : aucune. Aucun `detail` ni `reference` du registre n'est touché.

**À savoir** : `/home/user/outil_usp` porte en ce moment des modifications non commitées (`R/engine.R`, les sept `.rds`, `test_p_famille.R`). Elles ne viennent pas de moi.

