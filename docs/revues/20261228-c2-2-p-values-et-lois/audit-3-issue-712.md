**Audit léger #712 : conforme avec réserves.** Le moteur est correct. Un constat majeur, dans l'outillage de mesure (`fk_recalcul()`), est à solder avant le visa. La correction ne touche ni `R/engine.R` ni le tableau.

Périmètre : diff indexé de `/tmp/claude-0/s/784234532199/scratchpad/wtvisa`, moteur md5 `02e2ce09…`, « avant » `a7acd525` (md5 `ab20fe85…`). Dépôt et arbre non modifiés. Mes scripts et sorties sont dans `/tmp/claude-0/s/784234532199/scratchpad/aud712/`.

## Constats

### C-1, MAJEUR : `fk_recalcul()` compte encore au bit près, K-F3 échoue

- **Emplacement** : `v <- A[, j]; tri <- sort(v)` dans
  - `tests/calibration_mc_t8.R:796`
  - `tests/calibration_mc_mw_t8.R:868`
  - `tests/puissance_t8.R:1353`
  - `tests/puissance_mw_t8.R:2711`
- **C'est une régression causée par ce diff.** Mesure sur le coin n × n du triangle de contrôle, B = 199, graines 1 à 10 (`fk2.R`) :

| Taille | K-F3 OK, ancien moteur | K-F3 OK, nouveau moteur |
|---|---|---|
| 6 × 6 | 10/10 | **7/10** (graines 3, 8, 9) |
| 7 × 7 | 10/10 | **9/10** (graine 16 du plan du codeur retrouvée en échec) |
| 8 × 8 | 10/10 | 10/10 |

- **Le « 0 sur 20 à 8 × 8 » du codeur est trompeur** : il ne porte que sur le triangle de contrôle.
  - J'ai pris chacune des 999 réplications de `reserve2` pour observée, contre les 998 autres (`pf2.R`).
  - La p de la famille M3 diffère entre les deux comptages dans **20,5 %** des cas, la p globale dans 1,9 %, M2 dans 0,1 %, M1 jamais.
- **Conséquence** : une relance Merz-Wüthrich à 8 × 8 échouera presque sûrement.
  - `puissance_mw_t8.R` contrôle chaque triangle admis.
  - La fusion de `calibration_mc_mw_t8.R` refuse toute tranche sans K-F3 OK (l. 2187-2188).
  - En lognormal à T = 8, rien n'est attendu (énumération).
- **Aucun test unitaire n'exécute `fk_recalcul()`** : la CI reste verte malgré le défaut.
- **Correction minimale, essayée sur copie** : dans les quatre fichiers, `v <- engine_aplatir_ex_aequo(A[, j]); tri <- sort(v)`.
  - K-F3 : 30/30 OK sur le nouveau moteur (`fk_fix.log`).
  - `test_copies_fk.R` : 27/27.
  - Adapter à l'identique, dans les quatre copies, le commentaire de `fk_recalcul()` : « comptes entiers par `findInterval()` sur la colonne triée » devient « aplatie, puis triée ».
  - Le recalcul reste indépendant pour les rangs, le minimum et la p. Il partage seulement la définition de l'ex aequo.
- **À ajouter** : une assertion qui exécute `fk_recalcul()` sur un cas à égalités perturbées (coin 6 × 6, graine 3, B = 199). Elle échoue sans la correction. Attention, `test_copies_fk.R` interdit une cinquième copie : extraire la fonction d'un script par `parse()`, comme dans `fk2.R`.
- **Qui tranche** : personne pour le code. La question de fond est déjà chez `actuary`.

### C-2, mineur : le tableau ne montre pas que les p de famille et la p globale peuvent changer

- **Emplacement** : `tableau-712.md`, « Ce qui change » (texte dans `section_712()`).
- La phrase « σ_USP, p de famille et p globale sont inchangés sur tous les cas » est vraie des 11 cas, mais le mainteneur peut la lire comme générale.
- **Contre-exemples mesurés** (`pf.R`, B = 199) :
  - 6 × 6, graine 3 : p globale 0,165 → **0,155**. C'est une **baisse** : les réplications changent aussi de rang.
  - 7 × 7, graine 16 : corrélation 0,04 → 0,06, `ECHEC` → `ALERTE`. La graine 12 n'est donc pas un cas isolé.
- **Suggestion** : une phrase, ou un cas de plus au tableau. À faire avant le visa, car un tableau visé entre tel quel.

### C-3, mineur : commentaires inexacts

- `R/engine.R:383-388` justifie le plancher 1 par des « grandeurs d'ordre 1 ». La statistique Alpha vaut environ 5e-4 (médiane 5,2e-4 sur `reserve2`).
- `tests/calibration_mc_mw_t8.R:1378-1383` (`m_rejet_oracle()`) annonce « les mêmes opérations flottantes qu'`engine_p_mc()` », ce qui n'est plus vrai. Sans effet mesuré : nombres de rejets identiques sur 4 statistiques et 4 seuils (`or.R`).
- Retoucher `engine.R` change son md5, donc oblige à refaire le tableau. Je ne le recommande que si `engine.R` est rouvert pour autre chose.

## Points éprouvés

| Point | Résultat |
|---|---|
| `num_obs / N` égal à la p | 4214 comparaisons aléatoires (B de 50 à 999, échelles 1e-14 à 1e8, trois queues, égalités perturbées) : **0 désaccord** ; 0 aussi sur les calculs complets |
| `p_min_mc <= p_mc` | 0 violation ; p toujours entre la granularité et 1 ; jamais plus petite qu'avant |
| Valeurs non finies | `NA`, `Inf`, `-Inf`, `NaN` ajoutés aux simulations : résultat identique ; observée non finie ou aucune simulation finie : `NA` et bon motif |
| Chaînage, 999 valeurs continues d'ordre 1 | 0 fusion |
| Chaînage, cas construit (pas de 9e-13) | p 0,101 → 1 : la chaîne fusionne tout, comme prévu par la définition |
| Statistique de type p, 10 simulations et l'observée sous 1e-12 | 0,009 → 0,011 : écart de 2 pas dans un cas fabriqué |
| Changement d'unité du triangle, ×1e-3 à ×1e9 | σ_USP et toutes les p identiques, avant comme après |
| Scénarios adverses, B = 199 (T = 5 à 15, volumes variables ou constants ; triangles 5 × 5 à 7 × 7 ; bruit de 1e-3 à 1e-12) | σ_USP et verdicts identiques partout ; une seule p change, voir question 1 ; quatre cas lognormaux à bruit de 1e-6 et moins refusés, avant comme après |
| Tests nouveaux sur l'ancien moteur | 5 échecs, ceux attendus (4 dans `test_plancher_mc.R`, 1 dans `test_p_famille.R`) |
| Correction à un seul endroit | `test_p_famille.R` échoue bien |
| Tests sur le nouveau moteur, avec la correction de C-1 | `test_plancher_mc.R` 55/55, `test_p_famille.R` 29/29, `test_outillage_mesure.R` 118/118 |
| Tableau relancé | `CONTROLES OK`, code 0 ; seules les lignes « Commande » et « durée » diffèrent (193 s sur machine chargée, contre 71 s) |
| Gardes du tableau | 12 cas négatifs exécutés et détectés, 15 motifs couverts ; champs lus existants |
| `comparer_references.R --seuil 0` | code 0, 0 feuille non identique dans les cas lus |
| `concordance_doc_moteur.R --strict` | 0 écart, code 0 |

**Architecture et aléa** : calcul dans `engine.R` seul, aucune source d'aléa nouvelle, aucun `detail` ni `reference` du registre modifié.

**Coût de `engine_p_mc()`** : environ 0,16 ms par appel contre 0,04 ms.

**Durée ajoutée à la batterie**
- L'énumération seule prend **28,6 s** sur cette machine partagée.
- `test_plancher_mc.R` prend 89 s, contre 69,6 s dans `tests/durees_unitaires.tsv` (durées de la CI).
- Ne pas retoucher cette ligne à la main : le fichier est écrit par `calculer_durees_unitaires.R` à partir d'exécutions CI. L'écart ne joue que sur l'équilibre des lots.

**Non exécuté** : `test_reproductibilite.R` (son volet « deux appels identiques » repose sur la sortie du codeur) et la batterie unitaire complète, selon la consigne.

## Questions pour `actuary`

1. **Alpha à dispersion presque nulle.** Sur un triangle au bruit relatif de 1e-9, les valeurs d'Alpha s'enchaînent sous 1e-12 et sa p passe de 0,37 à 0,985, verdict inchangé. À 1e-6, rien ne change. Cas irréaliste pour des données d'assureur : le plancher 1 est-il accepté tel quel ?
2. **Réserve du document.** Celle du § 2.4 ne vise que la corrélation, alors que la p de famille M3 change aussi à 8 × 8 (20,5 % des pseudo-observés).
   - Hausse maximale 0,025, baisse maximale 0,004, moyenne nulle.
   - Taux de rejet inchangés : 0,040 à 0,05 et 0,099 à 0,10.
   - Faut-il étendre la phrase aux p de famille ?
3. **Direction.** « Perdre des égalités va toujours vers trop de sévérité » est vrai de chaque ligne, pas de la p de famille ni de la p globale, qui peuvent baisser après correction. À ne pas écrire de façon générale dans le document.

## Avant le visa

1. Corriger C-1 dans les quatre copies, avec son test. `engine.R` et `tableau_p_values_et_lois.R` restent inchangés, donc le tableau reste valable.
2. Décider de C-2. Si la phrase ou un cas est ajouté, relancer le tableau.
3. Faire relire le diff de ces reprises.

C-1 est causé par la branche : il se corrige dans #712, sans issue séparée. Aucun constat hors périmètre.
