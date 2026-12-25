# Audit léger de #670 : `git diff a1607a1..3b3d445` (`6e5c311` moteur, `3b3d445` app)

## Conclusion : conforme avec réserves

- **Moteur et application : aucun défaut trouvé.** Les σ_USP soumis au visa sont exacts et se reproduisent.
- **Un constat majeur, limité au script du tableau de visa :** plusieurs de ses contrôles n'ont pas de cas négatif (Q-79-5). J'ai vérifié qu'ils fonctionnent, donc aucun chiffre du tableau n'est en cause. À corriger avant le report sur la branche de travail.
- **Quatre mineurs**, aucun effet sur un résultat.

L'arbre est inchangé après l'audit (HEAD `3b3d445`, `git status` vide). Mes essais sont dans `/tmp/claude-0/s/598891991756/scratchpad/audit670/`.

## Constats

### C1 : majeur. Contrôles du tableau de visa sans cas négatif
- **Emplacement :** `/home/user/outil_usp/tests/tableau_perequation_entiere.R`, fonctions `juger_change()`, `juger_liees()` et `juger_relu()`, blocs `RR`, `e_decl` et `RF`, liste `NEGATIFS`.
- **Scénario :** un de ces contrôles devient inopérant après une retouche. Le tableau s'écrit quand même avec « CONTROLES OK » et « Cas négatifs détectés 10 / 10 ».
- **Mesure :** dans un clone temporaire, j'ai neutralisé neuf contrôles d'un coup (remplacés par `FALSE` ou `TRUE`). Le script rend toujours `CONTROLES OK`, code 0, 10 / 10. Les neuf :
  1. p-values identiques (`juger_liees`) ;
  2. mêmes lignes de tests (`juger_liees`) ;
  3. terme estimé identique (`juger_change`) ;
  4. table du paramètre standard identique à celle de 4.0.0 (`juger_relu`) ;
  5. dérogations identiques à celles de 4.0.0 (`juger_relu`) ;
  6. éléments d'`engine_valider_declarations()` (384 cas) ;
  7. éléments d'`usp_parametre_standard()` (mêmes cas) ;
  8. conformité des sept références ;
  9. « v4.0.0 ne refuse pas » (48 refus).
- **Par lecture, sans cas négatif non plus :** « c inattendu », « sigma de l'annexe inattendu », « colonnes changees inattendues », « table de tests vide », « rapport fige vide ».
- **Portée :** les contrôles 4 à 7 portent directement la phrase « Condition de la version 4.1.0 : tenue ».
- **Les contrôles fonctionnent aujourd'hui :**
  - J'ai perturbé un par un les contrôles 1 à 5 et les cinq de la liste ci-dessus : chacun rend son motif.
  - Le contrôle 7 détecte 48 cas quand σ de l'annexe est décalé de 1e-12 au segment 2.
  - Je n'ai pas perturbé les contrôles 6, 8 et 9. Pour les références, la batterie de reproductibilité est conforme par ailleurs.
- **Correction (`coder`) :** un cas négatif par motif de chaque jugement, et une fonction de jugement pour les blocs `e_decl`, `RF` et `RR`. Relever le nombre attendu, puis régénérer le tableau. Aucun σ_USP ne change.
- **Décision :** si le visa est demandé avant cette correction, le mainteneur doit le savoir (acceptation d'un majeur, rang (a)).

### C2 : mineur. Le motif du critère 25 laisse passer les écritures les plus probables
- **Emplacement :** `tests/unitaires/test_perequation.R`, dernière assertion (« un seul lecteur des valeurs admises »).
- **Mesure :** le motif rend `FALSE` sur quatre formes fautives :
  - `peq <- m$activite_perequation` puis `if (isTRUE(peq))` ;
  - `if (!is.na(m$activite_perequation))` ;
  - `isTRUE(m[["activite_perequation"]])` ;
  - `if (r$ok && m$activite_perequation)`.
- **Aucune lecture fautive ne subsiste :** recherche faite dans `R/`, `app.R` et `tests/`. `tableau_refus_xiv1.R` compare par `identical()` et charge des moteurs à SHA fixe.
- **Correction :** élargir le motif, ou borner l'intitulé à ce qu'il contrôle.

### C3 : mineur. « En bref » du tableau, une phrase trop générale
- **Emplacement :** script, bloc `out`, et `docs/tableaux/20261225-issue670-perequation-entiere.md`.
- **Phrase :** « ils ne tiennent qu'au risque (primes ou réserve) et à T ».
- **Pourquoi :** c'est faux si un barème ou un σ standard est saisi. À T = 8 en primes, le barème long donne 0,41 × (−0,023) = −0,00943 au lieu de −0,00437 (assertion T = 10 / barème long de `test_perequation.R`). L'écart est nul si σ est saisi.
- **Correction :** ajouter « sans barème ni σ standard saisis ».
- Les autres phrases d'« En bref » sont exactes, sous réserve que « garde exactement son résultat » se lise par rapport au moteur d'avant #670. La partie 3 le dit déjà.

### C4 : mineur. Avertissement sensible à `options(digits)` et `options(scipen)`
- **Emplacement :** `R/engine.R`, l. 1218-1221, `format(..., decimal.mark = ".")`.
- **Mesure :** `options(digits = 1)` affiche « annexe XIV (0.06) » au lieu de 0.057 ; `scipen = -10` affiche « 5.7e-02 ». `OutDec = ","` est sans effet.
- **Portée :** réglages atypiques, calcul non touché. Écartable (ADR 0018) ; sinon `formatC(x, digits = 3, format = "fg")`.

### C5 : mineur. Durée de `test_perequation.R`
- **Mesure :** 138,1 s en batterie parallèle, 144 à 170 s sous charge. `tests/durees_unitaires.tsv` porte 77,8 s. C'est loin du délai de 30 min de la CI ; seule la répartition des lots est un peu faussée.
- **Correction :** recalcul par `tests/calculer_durees_unitaires.R` après trois exécutions de la CI, jamais à la main.

Aucun constat hors périmètre de la branche.

## Points d'attention du brief

| Point | Résultat |
|---|---|
| Siège unique | Tenu. `.engine_etat_perequation()` classe seule les valeurs ; `engine_valider_declarations()` lit seule les σ de la table. |
| `FALSE` identique | Tenu. 136 cas sur 136 (script relancé). S'ajoutent 16 cas à moi, objet complet `identical()` à `a1607a1` : T = 5, 8, 9 et 12, δ̂ = 0, 1 et 0,664, volumes constants, ex æquo, dispersion très faible. σ_USP identique à v4.0.0 par le script seul. |
| Condition 4.1.0, objets 4.0.0 relus | Tenue : 136 / 136, 48 / 48 et 384 / 384. |
| « Entièrement » = `FALSE` avec σ saisi à la valeur de l'acte | `identical()` sur mes 14 cas adverses à deux méthodes ; verdicts et p-values inchangés sur les 16. |
| Avertissement sur `ok = TRUE` seul | Tenu, défaut intercepté pendant l'assemblage compris. Un mutant qui le joint trop tôt est détecté. |
| `isTRUE()` / `if ()` restants | Aucun (voir C2). |
| −0 | Tenu : à T = 12, l'effet vaut +0. Un mutant sans `+ 0` est détecté. |
| Assertions modifiées | Chacune traduit une décision de l'ADR 0024. Aucun affaiblissement : 7 formes refusées passent à 21, 146 assertions Shiny à 152. Les cas « Oui » de l'application deviennent « en partie », et `TRUE` reste testé au moteur. |
| R base | Tenu : aucun paquet nouveau. |
| Mode d'emploi | Critères 17 et 21 non faits. README l. 110-114 dit encore « TRUE ou FALSE […] TRUE refuse, hors du domaine ». Prévu par l'ADR pour `docwriter`, à ne pas oublier. |

**σ_USP recalculés sans le moteur** (T = 8, vraisemblance et MSEP réécrites) :

| Méthode | Moteur | Recalcul indépendant |
|---|---|---|
| Primes | 0,1018528021 | 0,1018528017 |
| Réserve n° 1 | 0,1062228021 | 0,1062228017 |
| Réserve n° 2 | 0,0271778536 | 0,0271778536 |

L'écart de 4e-10 est de l'ordre de la précision de mon optimiseur.

**Découpe des commits :** `R/engine.R` est le même fichier aux deux commits (md5 `5a1f3129…`). À `6e5c311`, j'ai lancé la concordance `--strict` et les 11 fichiers de tests liés à `app.R` ou à la déclaration : tout passe. Je n'y ai pas relancé la batterie entière. Les deux messages portent « EN ATTENTE DU VISA » et le tableau « VISA DEMANDÉ » : à mettre à jour au report.

## Vérifications exécutées (`LC_ALL=C.UTF-8`)

| Vérification à `3b3d445` | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele` | code 0 : 72 fichiers, 5230 assertions sur 5230, 0 échec, 1088 s |
| `tests/test_reproductibilite.R` | code 0 : 7 cas conformes, 0 feuille différente |
| `tests/concordance_doc_moteur.R --strict` | code 0 : 0 écart |
| Script du tableau relancé | code 0 : sortie identique au fichier versé, hors commande, HEAD et durée ; md5 des sources conformes |
| 6 mutants du moteur contre `test_perequation.R` | 6 détectés sur 6 : `+ 0` retiré, avertissement anticipé, colonnes permutées, libellé faux, valeurs écrites en dur, « en partie » non refusé |

**Non fait :** contrôle au navigateur (`app-review`), exécution sur la plateforme de la CI.

## Questions pour `actuary`
Aucune. Le diff n'ajoute ni ne modifie aucun `detail` ni `reference` du registre des tests. L'avertissement est, mot pour mot, le texte validé dans l'ADR 0024.
