# Audit léger, #713 et #714 (branche C2-2)

- **#713 : conforme avec réserves.** Le code est juste. Le tableau proposé au visa omet deux classes de verdicts changés : un constat majeur, à lever avant la séance.
- **#714 : conforme.** Un seul mineur, de rédaction.
- **σ_USP** : identique avant et après sur tous les jeux essayés. Les sept références sont identiques au seuil 0 pour les deux moteurs.

Moteurs audités :
- #713 : `15794301c584db13f8d3a7d2b81ef8df`
- #714 : `72cb92b59a10ca68718f6bebde8f2174`

Essais dans `/tmp/claude-0/s/784234532199/scratchpad/aud7134/`. Les moteurs de `wtvisa` et `wt713` ont toujours ces md5, et rien n'a été écrit dans le dépôt.

## #713 : constats

### M-1 (majeur, complétude du visa) : deux classes de verdicts changés absentes du tableau

**Emplacement** : `tests/tableau_p_values_et_lois.R`, `section_713()`, liste `CHANGES` (l. 852-857 de `wtvisa`) ; `tableau-713.md`, § 1 à 3.

Le tableau montre un seul verdict changé, ALERTE → INFO sur les ratios bruts à T = 8. Le seul ECHEC montré est « inchangé », à volumes constants. Le code en change d'autres.

**Mesure** (`s2.R`, `s2.log` ; B = 999, graine 20260831, segment II-1) :

| Jeu | Ligne | p retenue | Verdict | p famille H4 | p globale |
|---|---|---|---|---|---|
| T = 12, δ̂ = 0,603, volumes variables, égalité à la médiane | ratios bruts | 0,002 → aucune | **ECHEC → INFO** | 0,005 → 0,242 | 0,027 → 0,676 |
| T = 12, δ̂ = 0,432, ratios croissants | ratios bruts | 0,006 → aucune | **ECHEC → INFO** | 0,001 → 0,001 | 0,007 → 0,007 |
| T = 8, δ̂ = 0,125, années 3 et 7 de même volume et même ratio | **résidus z** | 0,062 → aucune | **ALERTE → INFO** | 0,141 → 0,560 | 0,476 → 0,756 |
| même jeu | ratios bruts | 0,060 → aucune | ALERTE → INFO | idem | idem |

- **Classe 1** : à π̂ variable, dès que `p_min` < α (vu à T = 9 et 12), la ligne n'est pas « inopérante ». Elle reste de type `test`, sans p ni verdict. Un ECHEC peut y disparaître alors que `p_min` vaut 0,016.
- **Classe 2** : la ligne sur z perd aussi son verdict à π̂ variable.
- **Portée** : `actuary-6` § 3 annonce qu'à T plus grand « une ligne perd son verdict dans un cas rare ». Le comportement suit donc la spécification. C'est la pièce lue au visa qui ne le montre pas.
- **Jeux exacts** (ratios `r`, pertes `x * r`) :
  - T = 12 : `x = c(50,80,120,200,300,150,90,60,110,170,75,140)`, avec le `r12` du script.
  - T = 8 : `x = c(50,80,120,200,300,150,120,60)`, avec le `r8` du script.
- **Correction** : ajouter à `CHANGES` au moins le premier jeu T = 12 et le jeu T = 8, puis refaire le tableau avant la séance. Le moteur ne change pas.
- **Qui tranche** : le mainteneur, au visa.

### m-1 (mineur) : commentaire de test faux
- **Emplacement** : `tests/unitaires/test_ex_aequo.R:525-526`, « l'ajustement numerique n'en produit pas a cette tolerance » (ex æquo sur z à π̂ variable).
- **Mesure** : le jeu T = 8 ci-dessus en produit par `run_engine()` ordinaire. `motif_mc[["Runs"]]` vaut « statistique observee non definie : ex aequo a la mediane » à δ̂ = 0,125.
- **Correction** : corriger la phrase et prendre ce jeu réel au lieu d'altérer `f$z`.

## #714 : constats

### m-2 (mineur) : commentaire incomplet
- **Emplacement** : `R/engine.R:6898-6901`, au-dessus de `loi_r7()`. Il dit encore « a pi_t constant, libelle inchange (loi qualifiee d'exacte) » pour toutes les lignes de la règle R7. Mann-Kendall a maintenant son propre `loi_mk` (l. 7484).
- **Correction** : le dire en une ligne. Attention, cela change le md5 du moteur : à faire avant le visa ou pas du tout.

### Intégration, à la charge de la session
`714-v1.patch` ne se pose pas tel quel sur `wtvisa` : le troisième bloc de `tests/tableau_p_values_et_lois.R` est rejeté, car il attend encore `a_figer` pour #713. Les cinq autres fichiers passent (`patch --dry-run`). Il restera à figer `avant` et `md5` de #714.

## Vérifications exécutées

### #713

| Contrôle | Résultat |
|---|---|
| Condition contre une définition indépendante (rang médian dupliqué), 20 000 vecteurs, n = 3 à 13 | 0 écart, dont 7 517 cas d'ex æquo à la médiane |
| 15 jeux : T pair et impair, triple égalité, deux paires loin de la médiane, un seul côté, n1 = n2 = 1, volumes constants et bande de tolérance | conformes ; simulations et paramètre final identiques avant et après |
| Lignes changées sur ces jeux | seules `Runs`, `Runsr`, la p de famille H4 et la p globale |
| Lecteurs de `Runsr` et de `stats_obs` | aucune lecture oubliée dans `R/` ni `app.R` ; `engine_p_famille()` ne lit que les membres à p finie |
| p exacte à π̂ constant | conservée ; même Z et même p sur z et sur u |
| `granularite_lignes()`, `engine_table_tests()` | tiret pour la ligne sans p, table correcte ; `plots_data` présent |
| Export xlsx | non exécuté |
| Objet bootstrap incohérent (motif d'ex æquo sans ex æquo) | arrêt « cause inconnue », comme voulu |
| Objet d'un ancien moteur (p 0,066 avec ex æquo) | accepté sans signal, ligne inopérante ; aucun chemin d'usage n'y mène |
| Merz-Wüthrich : triangle de contrôle et trois variantes à facteurs égaux ou à 1 | inchangés, aucun ex æquo à la médiane |
| Merz-Wüthrich : ex æquo à l'observé seul | couvert par les tests nouveaux, qui passent |
| `test_ex_aequo`, `test_statistiques`, `test_tables_mw` | 58, 87 et 17 assertions, 0 échec |
| Tests nouveaux sur l'ancien moteur | 16 échecs sur 58, 1 sur 87 |
| Section du tableau, condition du moteur faussée | contrôles en échec, code 1, fichier non écrit |
| `tableau-713.md` contre le tableau d'essai | mêmes lignes de résultat, seule la provenance diffère |

### #714

| Contrôle | Résultat |
|---|---|
| Contre `cor.test(exact = TRUE)`, n = 2 à 49 (jusqu'à 200 valeurs de S par n) | écart absolu ≤ 3,1e-15 |
| Contre l'arithmétique entière exacte (Python) | écart relatif ≤ 8,9e-16, S maximal à n = 49 compris |
| Commentaire du code | 2^53 dépassé à partir de n = 20, exact |
| Bornes | p finie à 49, `NA` à 50 ; masse 1 ; p décroissante en \|S\| |
| `p_min` | 2/T! |
| Textes `loi` et `detail`, `nature_p`, type : 12 combinaisons (T = 13, 49, 50 × volumes constants ou variables × ex æquo ou non) | vrais partout, δ̂ = 1 à volumes variables compris |
| Règle R1 | ne bascule pas à tort |
| `test_lois_exactes`, `test_regimes_p_exactes`, `test_detail_deux_phrases`, `test_ex_aequo`, `test_p_famille` | 144, 93, 70, 58 et 29 assertions, 0 échec |
| Tests nouveaux sur l'ancien moteur, les deux constantes ajoutées pour qu'ils se chargent | 12 échecs sur 144, 4 sur 93 |
| Tableau rejoué | identique, hors commande et durée |
| Borne du moteur ramenée à 48 | contrôles en échec, code 1, fichier non écrit |

### Les deux

| Contrôle | Résultat |
|---|---|
| `comparer_references.R --seuil 0` | 0 feuille non identique sur les sept cas |
| `concordance_doc_moteur.R --strict` | 0 écart |
| `test_reproductibilite.R` | 7 cas, 0 échec |

**Non fait** : la batterie unitaire complète, selon la consigne. Avec les 34 fichiers sur 74 du codeur, elle reste à lancer avant le visa.

## Questions pour `actuary`

Textes nouveaux ou modifiés par le diff : `MOTIF_MC_RUNS_EX_AEQUO`, `MENTION_MK_HORS_LOI_EXACTE` et les variantes de `loi_mk`. Aucun champ `reference` ne change.

1. **Perte d'un ECHEC à T ≥ 9 et π̂ variable (#713)** : le motif « le test ne pourrait jamais rejeter » vaut à T = 8, pas à T = 12, où `p_min` = 0,016. La perte du verdict reste-t-elle voulue ? Le libellé « aucune p-value disponible sur ces donnees : aucun verdict » suffit-il ?
2. **`p_min` à π̂ variable (#713)** : le commentaire dit « p-value minimale atteignable = 0.2000 », puis que la loi exacte ne s'applique pas. Le moteur ajoute « sous la loi de reference echangeable » quand une p Monte-Carlo existe, pas quand elle manque (`R/engine.R:5783` et `5806`, choix antérieur). Faut-il la même précision ici ?
3. **Deux lignes jumelles, deux statuts (#713)** : même Z et même `p_min` = 0,2 sur le jeu T = 8, mais `inoperant` vaut `FALSE` sur z et `TRUE` sur ratios bruts. La ligne z a une p non simulée et devient diagnostic avant la règle R1. Est-ce acceptable, alors que votre § 3 la disait inopérante ?
4. **Champ `loi` (#713)** : `Runsr` et les suites de Mack affichent encore « -> Monte-Carlo » sans p Monte-Carlo. C'est le même type de défaut que N3-3, corrigé par #714.
5. **ECHEC par p exacte hors de la p de famille et de la p globale (#713)** : la p globale passe de 0,025 à 0,320 au cas T = 12, volumes constants. Faut-il l'écrire aux fiches ?
6. **Merz-Wüthrich, condition à l'observé seul (#713)** : à valider sur le fond. Le code fait ce qui est annoncé.
7. **Libellés composés par le codeur (#714)** : « exacte a pi_t constant et sans ex aequo seulement (regle R7) » et « calculee jusqu'a T = 49 seulement ». Ils sont vrais dans les cas mesurés ; la rédaction est à valider.

Aucun constat hors périmètre de la branche.

## Conclusion

- **#713 : conforme avec réserves.** M-1 à lever avant de demander le visa, en refaisant le tableau à moteur inchangé. La question 1 est à porter à `actuary` avant la séance.
- **#714 : conforme.** m-2 au choix de la session.

