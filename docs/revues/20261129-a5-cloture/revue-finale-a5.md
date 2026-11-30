# Revue finale complète du créneau A5 (règle 10) et mesure du point d'arrêt PA-3

*Versé par la session principale (IA) le 29/11/2026, avant la sortie du brouillon de la PR #638 (`claude/creneau-a5`). Revue de `git diff main...HEAD` à la tête `0663650`, base `46d4972` (fusion de S11). Trois vérificateurs, en parallèle et en lecture seule : `audit` (effort `high`), `app-review` (`model: "opus"`), `/code-review` (`high`, par la session). Les trois concluent **conforme avec réserves**, sans bloquant ni majeur, sans constat hors périmètre. Les mineurs du périmètre ont été corrigés par `4d47ed7`, `0930ed8` et le lot de correction de `coder` (commentaires d'`app.R`, test de la garde de l'aperçu), revu sur son diff par `app-review`.*

## 1. `audit` (effort `high`)

**Verdict : conforme avec réserves** (trois mineurs, dans le périmètre ; aucune question pour `actuary`). Aucune écriture dans le dépôt ; un `git fetch origin main` a réécrit `.git/FETCH_HEAD` (le `main` local était périmé, `origin/main` = `46d4972`).

**Batteries (sous `LC_ALL=C.UTF-8`, R 4.3.3, shiny installé)**
- `tests/test_reproductibilite.R` : sortie 0, 7 cas, 0 feuille non strictement identique, écart maximal 0. σ_USP : premium 0.1114524114, reserve1 0.1073524114, reserve2 0.0497764613, premium_ii6 0.1483524114, premium_net 0.1032524114, premium_interieur 0.0871308679, reserve2_trapeze 0.0475797067.
- `tests/test_unitaires.R --parallele` : sortie 0, 67 fichiers, **4843 assertions, 4843 ok**, 0 échec, 0 échec attendu, 0 succès inattendu (`test_perequation.R` 22/22, `test_application.R` 188/188, `test_application_partie_2.R` 147/147).
- `tests/concordance_doc_moteur.R --strict` : 0 écart (34 formulations de décompte vérifiées, 16 exemptées, 0 non classée).
- Contrôle ND : `.tex` de la tête compilé hors dépôt (3 passes, aucun renvoi indéfini) ; `tests/controle_doc_nd.R --bloquant` : sortie 0 (liste A : 0 ; 77 fiches, 0 violation, 26 à vérifier, 51 conformes ; débordements : 0).

**Vérifications exécutées**
1. Références : les sept `.rds` de `46d4972` comparés à ceux de la tête ; seul écart, `$metadata` gagne `activite_perequation` (`NA`, après `cdd_qualifiante`) ; champ retiré, `identical()` vaut TRUE pour les 7. Patch non numérique dans `fa83766`, conforme aux ADR 0006, 0011 et 0022 (P-5).
2. Identité du moteur hors refus : moteurs de `46d4972` et de la tête comparés sur 40 cas (4 variantes de méthode × 5 lieux × 2 dates) : **40/40 `identical()`** hors champ ajouté et champs d'exécution.
3. Chiffres du `.tex` (`sec:segments`, T = 8) recalculés : premium **0.00437**, reserve1 **0.00133**.
4. Cas négatifs (Q-79-5) : sept mutants, tous tués (refus TRUE neutralisé : 8 échecs ; table sur le segment 2 : 8 ; trace sans la déclaration : 2 ; `declaree()` tolérant un champ absent : 1 ; `grille_a_jour()` toujours vraie : 11 ; `perequation_requise()` toujours fausse : 3 ; comparaison vide tolérée : 4).
5. Cas adverses du moteur : segment `1.0` → exigée ; `1+1e-15`, `"1"`, segment à classe, `annexe = "xiv"` refusés par erreur d'usage avant la règle ; XIV-1 nettes, facteur NP à 1 sous les deux textes avec FALSE ; reserve2 avec CDD TRUE et péréquation TRUE → deux motifs ; déclaration mal formée refusée en tout segment.
6. Architecture : aucune règle hors du moteur ; aucun `shiny`, `input$`, `reactive()` ni `library()` ajouté au moteur ; aucun `openxlsx` dans `R/` ni `app.R` ; tous les appelants transmettent l'argument ; `grille_a_jour()` consultée par tous les lecteurs de la grille.
7. Cohérence code ↔ `.tex` : index des fonctions, `$metadata`, `MOTIF_GRILLE_PERIMEE` cité à l'identique, « hors ce cas, le motif vient toujours du moteur », moyennes par diagonale de `plot_mw_residus_cal()`.
8. Commits : 25 commits de `Claude <noreply@anthropic.com>` ; préfixes conformes aux fichiers ; aucun Close/Fix/Resolve dans `git log 46d4972..HEAD --format=%B` ; corps de la PR : cinq lignes `Closes #N`, une par ligne ; un seul commit `moteur:` change la structure des références (`fa83766`).
9. Registre des tests : aucun `add()`, `detail` ni `reference` touché.

**Constats (mineurs, dans le périmètre)**
1. `app.R:121` : « Le motif detaille vient toujours du moteur » contredit par `MOTIF_GRILLE_PERIMEE` (#637). *Corrigé par le lot de correction.*
2. `CONTEXT.md` : entrée « Activité soumise à un système de péréquation » prévue par l'ADR 0022 absente. *Corrigé par `0930ed8` (`architect`).*
3. `docs/revues/20261129-a5-pl-634/mesures/hres.R` et `diag634.R` : écrits pour `46d4972`, refusés à la tête sans `activite_perequation = FALSE` ; `setwd()` en dur dans `diag634.R`. Chiffres versés justes. *Corrigé par `4d47ed7` (en-tête, `setwd()` retiré).*

## 2. `app-review` (`model: "opus"`)

**Verdict : conforme avec réserves** (trois mineurs). Aucune écriture dans le dépôt ; tout dans une copie hors dépôt.

- Diff de l'application lu en entier (`R/display_helpers.R` non touché), fonctions modifiées lues avec appelants et appelés ; ADR 0022 et `docs/exigences.md` § 4.4 et § 5 relus.
- Batteries rejouées : `test_application.R` 188/188, `test_application_partie_2.R` 147/147.
- Onze mutations d'`app.R` : dix détectées (garde du clic : 7 échecs ; recopie : 1 ; « Ajouter une année » : 2 ; « Retirer la dernière ligne » : 2 ; export : 1 ; champ caché retiré de la grille des séries : 1 ; égalité de version affaiblie : 8 ; déclaration toujours transmise : 3 ; panneau toujours visible : 2 ; explication par défaut : 1) ; une non détectée (m-2).
- Points de contrôle : disposition, onglet Données, onglets Tests, graphiques et Calibration, aucun calcul hors du moteur, messages, interaction déclaration × garde × import : **conformes**.

**Constats (dans le périmètre)**
- **m-1** : commentaires d'`app.R` devenus faux depuis #637 (l. 121-122, 1300-1301 : motif « provenant du moteur » ; l. 271-272, 2455 : `usp_refus_ecriture` « levée par le moteur », alors que `tableau_export()` la lève aussi). *Corrigé par le lot de correction.*
- **m-2** : la garde de l'aperçu (`req(grille_a_jour(), cancelOutput = TRUE)`) n'était pas vérifiée : l'assertion passait par `garde()`, qui accepte un rendu identique au précédent. *Corrigé : l'assertion exige `shiny.output.cancel` ; mutation « garde retirée » → 146/147.*
- **m-3** (connus, revue légère de #634) : motif d'art. 149 long, contenant le nom d'argument ; choix resté coché dans le panneau masqué (non transmis). *Écartés (ADR 0018).*
- Réserves de la revue légère de #637 : bandeau persistant, levée ; garde non atteignable en test, inchangée (mutation « égalité affaiblie » détectée).
- Observation sans constat : un enchaînement permis par `testServer` après H1 n'est pas produit au navigateur, où le calcul porte sur le triangle importé (somme 74788.55, σ 0.0496542011).

### Relevés de PA-3 (#637), navigateur, application réelle

Scripts et relevés : `mesures/pa3/` (`lancer.R`, `pa3.js`, `pa3_trace.js`, `interaction.js`, `releve_pa3.txt`, `releve_pa3_trace.txt`, `releve_interaction.txt`, `serveur.log`, captures, fichiers importés).

- **Montage** : Chrome sans affichage piloté par Playwright 1.63, `app.R` de `0663650` sur 127.0.0.1:7861, `B = 99`, date 2026-12-31. Seule instrumentation : enveloppe journalisante de `run_engine()` dans l'environnement global, sans changer le calcul. Triangles : initial (somme 58157.34, `c_0_1` 962.71), ×1,3 (74788.55 ; 1251.52), ×1,6 (91419.73 ; 1540.34). Action déclenchée à l'affichage de « Upload complete » (`MutationObserver`).
- **R2, clic juste après la fin du transfert (réserve n° 2)** : **5 refus sur 5, 0 appel de `run_engine()`**. Bandeau « Calcul non lance : la grille de saisie est en cours de mise a jour ; aucun resultat n'est produit. • La grille de saisie est en cours de mise a jour ; relancer les calculs. • … ». Chronologie depuis l'envoi de l'import : clic à 48-54 ms, grille rendue à 116-158 ms, version liée à 119-163 ms. Clic après liaison : calcul sur le triangle importé (×1,3 : σ_USP 0.0496542011 ; ×1,6 : 0.0495791301) ; témoin sur la grille initiale : 0.0497764613, identique à la référence `reserve2`.
- **H1, passage à `premium` à la fin du transfert puis retour** : **import conservé 5 fois sur 5**, 0 appel pendant la fenêtre ; changement de méthode envoyé à 50-57 ms, version liée à 150-199 ms ; clic au retour : calcul sur le triangle importé. Variante H1-R2 : import ×1,6 conservé.
- **Interaction (`premium`, XIV-1)** : question masquée en II-1, montrée sans présélection en XIV-1 ; I1 « Oui » + import + clic à la fin du transfert → refus de grille, 0 appel ; I2 clic après liaison → refus du moteur pour l'art. 149, sur les données importées ; I3 « Non » → calcul, σ_USP 0.1038046502 ; I4 réinitialisation et clic dans le même tour → refus de grille ; I5 « Ajouter une année » à la fin du transfert → refusé.
- Journal serveur : 7 « Clic refuse », 10 `RUN_ENGINE`, tous sur le jeu affiché au moment du clic.

**Conclusion PA-3** : refus motivé observé dans les deux scénarios de #637 ; σ_USP jamais calculé sur l'ancien triangle ; import conservé.

## 3. `/code-review` (`high`, session)

Aucun bogue de correction ; tests rejoués (`test_perequation` 22/22, `test_application_partie_2` 147/147), concordance `--strict` 0, cas limites du moteur vérifiés. Trois mineurs :
1. `R/engine.R:1063` : sans segment, avec un σ standard saisi en annexe XIV, la déclaration n'est pas évaluée (limite P-6 acceptée par le mainteneur, ADR 0022) ; aucun avertissement. *Écarté (ADR 0018) : limite décidée et documentée.*
2. `R/engine.R:1095` : messages de refus et libellé fixés sur l'unique ligne de `SYSTEMES_PEREQUATION`. *Écarté : annoncé par le commentaire de la table ; le test de ligne unique force la revue de ces textes à l'ajout d'une ligne.*
3. `app.R:928` : commentaire « Les deux declarations […] selon la methode seule » incomplet depuis #634. *Corrigé par le lot de correction.*

## 4. Constats mineurs écartés (ADR 0018)

- `R/engine.R:1063` — saisie libre de σ sans segment, déclaration non évaluée (limite P-6) — `/code-review`, 29/11 — aucun critère.
- `R/engine.R:1095` — textes de refus et libellé figés sur la ligne unique de la table — `/code-review`, 29/11 — aucun critère.
- `R/engine.R`, motif d'absence de déclaration — message long, cite le nom d'argument — `app-review`, 29/11 — aucun critère.
- `app.R`, panneau de péréquation — choix resté coché quand la question est masquée (non transmis) — `app-review`, 29/11 — aucun critère.
- `app.R`, aperçu — aperçu non actualisé quand l'onglet est masqué (préexistant) — `app-review`, 29/11 — aucun critère.
- `docs/latex/doc_tests_usp.tex`, fiches de Mann (1945), Cox et Stuart (1955), Breusch et Pagan (1979) — classe A [P] sans mention « non relu » dans le `\refl` — `docwriter`, 29/11 — aucun critère.
- `docs/latex/doc_tests_usp.tex`, `\refl` de `mw:m3cor` — annexe G de Mack (1997) relue pour son seul titre — `actuary`, 29/11 — aucun critère.
