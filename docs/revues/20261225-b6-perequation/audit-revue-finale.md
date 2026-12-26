> *Rapport d'`audit` (IA, effort high), revue finale, 26/12/2026, versé tel quel.*

# Revue finale complète de B6 (PR #684), `origin/main...232aed3`

## Conclusion : conforme avec réserves

Aucun constat bloquant ni majeur. Quatre mineurs de documentation, tous dans le périmètre. Aucun ne touche σ_USP, un verdict, une p-value ou le code.

J'ai travaillé sur des copies. Je n'ai rien écrit dans le dépôt.

## Constats dans le périmètre

**m1, mineur. README : la règle de lecture du champ manque.**
- **Emplacement** : `README.md`, l. 114-129. L'ADR 0024, point 7 (l. 157), demande de l'écrire « au `.tex` […] et au README ». La feuille de route la reprend (B6, reste à faire, étape 4).
- **Mesure** : `grep -n "identical\|isTRUE" README.md` ne rend que la l. 205, sur la reproductibilité.
- **Scénario** : un lecteur externe qui teste `isTRUE(res$metadata$activite_perequation)` lit `FALSE` pour une activité entièrement soumise, sans erreur.
- **Correction** : une ligne après « ailleurs, consignee sans effet » : « `res$metadata$activite_perequation`, logique ou chaîne, se compare par `identical()`, jamais par `isTRUE()` ». Le `.tex` porte déjà la règle (`sec:graines`). Le critère 21, les trois états, est tenu.

**m2, mineur. Index des revues incomplet.**
- **Emplacement** : `docs/revues/20261225-b6-perequation/README.md`.
- **Mesure** : dossier comparé à l'index. Manquent `app-review-685-legere.md`, `audit-685-671-leger.md` et `coder-4-685-671.md`, tous versés en `3485132`.
- **Correction** : trois lignes, à ajouter avec les rapports de la revue finale.

**m3, mineur. Index du `.tex` : « sources uniques des motifs de refus » est trop large.**
- **Emplacement** : `docs/latex/doc_tests_usp.tex`, l. 798.
- **Mesure** : dans `engine_valider_declarations()`, les motifs pour `TRUE` et `"en_partie"` (`R/engine.R`, à partir de la l. 1196) n'appellent aucune des quatre constantes. Seuls les motifs d'absence et de forme les emploient. `EXIGENCES_DONNEES_PEREQUATION` ne sert qu'à l'avertissement et à l'aide.
- **Correction** : « textes communs aux motifs d'absence et de forme, à l'avertissement et à l'aide de l'application ».

**m4, mineur. `.tex` : « et seule change la valeur réglementaire », σ standard saisi.**
- **Emplacement** : `docs/latex/doc_tests_usp.tex`, l. 2900.
- **Mesure** : primes en XIV-1, σ saisi à 0,027, `"entierement"` contre `FALSE`. σ_USP est identique, mais il y a 3 avertissements contre 2, et 19 lignes contre 17 au tableau « Paramètre standard remplacé ».
- **Correction** : « ; changent la valeur réglementaire à laquelle la saisie est comparée, la restitution et l'avertissement ». Le même paragraphe dit plus loin que tout résultat porte l'avertissement.

## Points propres à la branche

**Visa et ordre des commits : tenus.**
- `4a5ffa7` (22:30:20 le 25/12) est le premier commit qui touche `R/`, `app.R` ou `tests/unitaires`. Il est suivi de `b54e505`, `app:`.
- Le tableau visé est celui de `2d41b4a` (21:36:55).
- **Réserve** : l'antériorité du visa repose sur la transcription de la session (message de commit, feuille de route). Aucun horodatage indépendant n'existe dans la PR. Le mainteneur peut la reconfirmer avant la fusion.
- `R/engine.R` a le même md5 (`34704020…`) en `2d41b4a`, `2809539`, `4a5ffa7` et `b54e505`.

**CI des commits de code**
- Verte sur `4a5ffa7` et sur `b54e505`.
- `82c19d8` et `64304f0` n'ont pas de passage propre, car ils ont été poussés avec `3485132`, qui est vert (5242 sur 5242).
- J'ai donc rejoué `82c19d8` seul : `test_application_partie_2.R` 158 sur 158, `test_rapport_html.R` 333 sur 333.
- `64304f0` ne diffère de `3485132` que par trois rapports.

**Tableau de #670 : conforme.**
- Script relancé en entier sur le moteur `028bd6e0…` : code 0, `CONTROLES OK`. Seules les lignes HEAD et durée diffèrent du fichier versé.
- Comparé au tableau visé, aucune ligne de résultat ne change. Diffèrent la phrase du visa, celle du bandeau, les cas négatifs (63 au lieu de 60) et la provenance.

**Tableau de #669 : conforme.** Script relancé. Seules la date, la commande, HEAD et la durée diffèrent.

**Formulations proscrites : absentes** de `R/`, `app.R`, `README.md`, `CLAUDE.md`, `.claude/rules/` et du `.tex`. Les occurrences de `CONTEXT.md` sont dans « _Avoid_ » ou dans des phrases qui les écartent.

**Mots-clés de fermeture : aucun**, ni dans les seize commits jusqu'à `3485132`, ni dans les trois derniers. Tous les commits sont de `Claude <noreply@anthropic.com>`.

**Dates et décomptes** : contrôlés par `git` et par la CI, justes (fusions de #638 et #683, 34 commits et 42 fichiers de B5, md5, numéros de ligne de l'ADR à `b54e505`, 5220 assertions).

## Critères de l'ADR 0024

| N° | État | Preuve |
|---|---|---|
| 1, 3, 4, 5, 7 | tenus | essais ci-dessous ; formule refaite à 1e-12 ; c = 0,34 à 1 selon T ; facteur NP de 1 ; aucune borne |
| 2 | tenu | test de substitution de la table, vert |
| 6, 10, 11 | tenus | messages exécutés et relus ; 21 formes refusées par le test |
| 8 | tenu | 640 cas, test vert |
| 9, 20, 24 | tenus | tableau relancé : 136/136, 48/48, 384/384, 7/7 références |
| 12, 13 | tenus | trace et dérogations relues ; retirer « `+ 0` » fait échouer le test |
| 14 | tenu | recherche automatique et la mienne ; `.tex` : lecture de l'outil visible, § 5 avec l'art. 110 |
| 15, 17 | tenus | `.tex` : renvoi au test ; « sous réserve de l'accord de l'autorité de contrôle » |
| 16 | tenu | libellé cité au `.tex` conforme au moteur, aux accents près |
| 18, 19 | tenus | « entièrement » `identical()` à σ saisi sur tous mes cas ; avertissement neutralisé en réserve n° 2 : 4 échecs |
| 21 | tenu | trois états décrits (voir m1) |
| 22, 23, 25 | tenus | cas négatifs exécutés ; une lecture par `isTRUE()` ajoutée au moteur est détectée |
| 26 | tenu | ci-dessus |
| 27 | **reste à `app-review`** | test de l'application vert ; mesure au navigateur non faite ici |

## Mes essais adverses

**#670** : trois méthodes, primes brutes et nettes, deux dates.
- **Données** : δ̂ au bord (0 et 1), δ̂ intérieur (0,14), volumes constants, volumes × 10⁶, T = 5, 8 et 12, triangle 6 × 6, barème saisi.
- **Résultat** : 532 contrôles, 508 passent. Les 24 autres viennent de mon propre filtre (« -0,0000 » n'importe où dans le rapport). Il s'agit de la ligne « Centrage des residus standardises », identique avec `FALSE`, donc sans lien avec la branche.

**#671** : objets réellement produits par d'anciens moteurs, trois méthodes en II-1.
- v4.0.0 : acceptés par les deux traces et par `rapport_html()`.
- v3.1.0 et v2.1.0 : refusés par les trois fonctions, avec la cause et la conduite nommées.

## Le `.tex` (`c51ced9`, `2e06d85`, `232aed3`)

- **Concordance** : `--strict`, 0 écart, chez moi et en CI.
- **Compilation** : aucun renvoi `\ref` non résolu, aucun débordement horizontal.
- **`engine_valider_declarations()`** : treize éléments, noms et ordre conformes au code.
- **`n_fournies`** : correctement attribué à `.engine_trace_profondeur()` et à `.engine_champ_trace()`.
- **Aussi conformes au moteur** : `metadata`, lignes du tableau, contrôles, application, conformité d'un σ saisi.
- **Chiffres** : les six σ_USP, les écarts et 0,0081 sont exacts. σ̂ est bien divisé par 1,25 quand les volumes sont accrus de 25 % (à 3e-11 près).
- **Article 149, § 2, b) et c)** : relu au consolidé du 14.11.2024, la phrase du document est fidèle.
- **Conventions** : pas de vie du dépôt dans les ajouts ; texte retiré cité dans `docs/suivi-documentation/I.md` ; un commit par issue.
- **CI de `232aed3`** : verte (exécution 51921049993), 5242 assertions sur 5242.

## Hors périmètre

- **Affichage « moyenne(z) = -0,0000 »** dans le rapport figé (T = 5, ou volumes × 10⁶), présent aussi avec `FALSE`. ADR 0018 : aucun critère.
- **`CLAUDE.md` dit « ~23 700 lignes »** pour le `.tex`, qui en a 24 220 (24 091 déjà sur `main`). ADR 0018 : aucun critère.

## Restes de clôture, qui ne sont pas des défauts

- Cocher m-45, m-46, m-55 (`b27e003`) et m-58 dans #672, avec leur SHA. Seul m-47 l'est.
- Mettre à jour la feuille de route, qui donne encore #671, #685, le README et m-55 « à faire ».
- Compléter le corps de la PR : contrôles et session du 26/12.
- Régler le sort de `claude/regeneration-670`, seule à porter le commit visé `2d41b4a`.

## Questions pour `actuary`

Aucune. Aucun `detail` ni `reference` du registre des tests n'est modifié. Le visa d'`actuary` et le contrôle de `regulatory` sur le `.tex` restent dus par le circuit.

## Non fait

Contrôle au navigateur (`app-review`) ; batterie entière en local (je m'appuie sur la CI) ; exactitude juridique du nouveau texte au-delà de l'art. 149 (`regulatory`).

Mes journaux et scripts sont dans `/tmp/claude-0/s/471224103984/scratchpad/revf/`.
