# Revues d'`app-review` sur le diff de #636 (S11, étape 2b)

Deux revues légères en `opus`, en lecture seule, sur l'arbre de travail non commité à `d3d570b`. Scripts et pilotes restés hors du dépôt, dans le dossier temporaire de la session (`scratchpad/rev636/`, `scratchpad/rev636b/`).

## 1. Première version de `coder` : non conforme (résumé par la session)

Version : lecture d'un champ `c_i_j` jamais rendu à la valeur stockée de `triangle()`.

- M1 corrigé (scénarios A et D acceptés, σ_USP 0,0498) ; aucune régression sur la cellule vidée, la recopie #497, la réinitialisation, les cellules sous la diagonale, le trapèze, l'aperçu et l'export.
- **Majeur introduit par le diff (E1)**, mesuré au navigateur (scénario G) : grille 8×8 rendue, passage à Calibration, import d'un triangle T = 10 terminé onglet masqué, clic. HEAD : refus à 19 motifs. Version : calcul accepté, σ_USP 0,5204 sans signal (cellules de l'ancienne grille lues aux champs périmés, les autres à la valeur stockée) ; triangle importé : 0,0497 (`run_engine()` direct).
- Variante à même dimension : HEAD et la version lisent les champs périmés (lecture du code), à rattacher à #636.
- Piste mesurée sur l'`app.R` de HEAD : `outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)` (A : 0,0498 ; G : 0,0497).
- Mineurs : pas de test du scénario G ; commentaire d'`app.R` muet sur la limite ; longueur d'une ligne d'en-tête de `test_application.R`.

Suite : relance ciblée unique de `coder` (plafond § 5.2).

## 2. Reprise : conforme avec réserves (rapport intégral)

**Verdict : conforme avec réserves.** La reprise corrige le défaut de #636 dans tous les scénarios mesurés. Elle n'introduit ni régression, ni erreur, ni avertissement. Une seule réserve : une course **préexistante** (présente à HEAD, onglet Données visible ou non), que la reprise n'aggrave pas et que `suspendWhenHidden` ne peut pas corriger. Elle peut produire un σ_USP calculé sur l'ancien triangle sans aucun signal. Je l'ai mesurée ; elle est hors du diff et passe au tri selon l'ADR 0018. Je n'ai rien écrit dans le dépôt ni sur GitHub (`git status` inchangé).

### Méthode (mesures, pas lecture)
- Copie de l'arbre de travail : `scratchpad\rev636b\rep`. Copie de HEAD : `scratchpad\rev636\head`, avec `app.R` = `git show HEAD:app.R` et `R/` identique au dépôt.
- Serveurs `shiny::runApp` (shiny 1.12.1) sur les ports 7861 (reprise) et 7862 (HEAD). Pilotage par Edge headless via CDP, script `scratchpad\rev636b\p2.mjs` (variantes `p3.mjs` et `p4.mjs`).
- σ_USP affiché lu dans `#etat`, puis comparé à `run_engine()` direct (`rev636b\gen.R`, `gen_ln.R`, `sig2.R` ; segment 1, B = 999, α = 0,1, graine 20260831, date 2026-12-31).
- Serveurs arrêtés (taskkill) et aucun Edge du pilote restant. Les journaux serveur ne contiennent aucune erreur ni aucun avertissement R, et la console navigateur est vide dans tous les scénarios.

### 1. Scénarios (mesurés, reprise)
| Scén. | Chemin | σ_USP affiché | run_engine direct | HEAD |
|---|---|---|---|---|
| A | reserve2 depuis Calibration à l'ouverture | 0,0498 (36 champs c_ présents, onglet masqué) | 0,049776 | refus 36 motifs (#636) |
| C | c_0_0 vidée au clavier puis clic depuis Calibration | refus, 1 motif | — | — |
| D | premium calculé, puis reserve2 depuis Graphiques | 0,1115 puis 0,0498 | 0,049776 | refus |
| E | 999 saisi, aller-retour premium, clic depuis Calibration (#497) | 0,1429, c_0_0 = 999 conservé | 0,142860 | — |
| E2 | idem, changement de méthode fait onglet masqué | 0,1429 | 0,142860 | — |
| F | réinitialisation T = 10, clic depuis Calibration | 0,0497 (55 champs) | 0,049656 | — |
| G | import 10×10 (x2) terminé onglet masqué sur une grille 8×8 | 0,0497 (55 champs, c_0_0 = 600) | 0,049673 | refus 19 (revue précédente) |
| H | import 8×8 perturbé (`rev636b\nav\tri_h_8.csv`), onglet masqué | **0,0837** | 0,083652 | **0,0498 sans signal** (ancienne grille) |
| HV | H avec onglet visible (référence) | 0,0837 | 0,083652 | — |
| I | import de séries 8 ans modifiées (`nav\serie_mod_8.csv`), onglet masqué, premium | **0,1472** | 0,147231 | **0,1115 sans signal** |
| IV | I avec onglet visible | 0,1472 | — | — |

Critère du brief : en dehors de la course du point 2, aucun chemin ne calcule σ_USP sur un triangle autre que `triangle()`. Quand un champ manque, le refus est visible.

### 2. Course (mesurée) — réserve, préexistante, hors diff
- **Course au retour de la grille** (scénarios R, RV, RL) : le clic part dès la réception du message serveur qui porte la nouvelle grille. Résultat correct dans tous les cas (0,0837 et 0,1472). Le clic d'un bouton est en priorité « immediate » (envoi différé par setTimeout 0) ; il part donc dans le même lot que les valeurs des nouveaux champs, liés environ 5 ms plus tard.
- **Course réelle** (scénarios U, UG, UV, `p3.mjs`) : le clic part juste après l'envoi de `uploadEnd`. Il arrive au serveur pendant le traitement de l'import, avant que le navigateur ait reçu puis lié la nouvelle grille.
  - Fenêtre mesurée en local entre `uploadEnd` et la réception de la grille : **232 à 304 ms**.
  - Même dimension (U, onglet masqué ; UV, onglet visible) : **σ_USP = 0,0498 affiché, calculé sur l'ancien triangle**, alors que la grille montre le nouveau (c_0_7 = 3182) et que le calcul juste vaut 0,0837. Aucun signal.
  - Agrandissement (UG) : refus visible, 19 motifs.
  - **HEAD, onglet visible (UV) : même 0,0498.** Le défaut est donc antérieur à #636 et indépendant de l'onglet.
- Changement de méthode suivi d'un clic immédiat (lu dans le code, `app.R:1497-1512`) : les champs restés en mémoire valent ce que la recopie a stocké, ou sont absents (NA, refus). Pas de valeur périmée silencieuse.
- **Critère ADR 0018 : E1** (σ_USP calculé sur d'autres données que celles affichées). Probabilité faible : il faut un clic dans les 0,3 s environ qui suivent la fin du téléversement, fenêtre qui s'élargit avec la charge du serveur. Gravité proposée : mineur en probabilité, mais le critère E1 est rempli ; la session trie.

Issue proposée (titre, libellés, corps) : reprise telle quelle dans l'issue #637.

### 3. Effets de bord du rendu permanent (mesurés)
- Recopie #497 : conforme (E et E2).
- `validation_live` (onglet Données, `app.R:742`) reste suspendu quand l'onglet est masqué et se met à jour au retour. Comportement inchangé par rapport à HEAD.
- Export (`app.R:2364`, boutons dans l'onglet Données) : il lit maintenant la grille importée même si l'import s'est terminé onglet masqué. C'est cohérent.
- Coût : négligeable à T = 8. Avec un triangle 40×40, le changement de méthode fait depuis Calibration renvoie la grille (319 Ko) environ 2,9 s après, sans erreur. À HEAD, ce coût n'est payé qu'à l'affichage de Données. Le changement vers premium prend un temps comparable (3,6 s) : le délai n'est donc pas imputable à la grille seule. Information, pas de constat.

### 4. Tests (exécutés)
- Les nouveaux tests sont copiés dans les copies HEAD et première version (`rev636b\t_head`, `rev636b\t_v1`) :
  - **HEAD** : 1 échec, l'option absente (`test_application_partie_2.R`, assertion AST). Les 9 autres passent, puisque HEAD lit déjà NA.
  - **Première version** : 5 échecs, l'option plus les 4 assertions de lecture NA (36 NA, refus 36, 19 NA, refus 19).
  - Les cas négatifs sont donc réels : l'option est gardée par l'AST (avec deux variantes refusées) et le retour à la lecture à la valeur stockée par testServer.
- Gardes contre une comparaison vide présentes (36, 55 et 19 observées, `length(m) == 1L`). Le compteur 120 est cohérent : 110 + 10 assertions ; l'exécution en rend 121, compteur compris.
- Le commentaire selon lequel testServer « rend NULL » pour `outputOptions` est exact : `MockShinySession$outputOptions` ne fait rien et rend `invisible()`.
- Commentaires R en français sans accents, exacts.

### Constats
**Bloquant** : aucun. **Majeur** dans le diff : aucun.

**Réserve hors diff** : la course du point 2 (mesurée ; E1 ; préexistante ; issue proposée ci-dessus).

**Mineurs** (dans le diff ou associés) :
1. `app.R:1438` « Rendue en permanence, la grille suit triangle() et donnees() » : c'est vrai à la latence près (point 2). On pourrait nuancer. Lu.
2. Traçabilité : la reprise corrige aussi les séries lognormales, ce qui est mesuré (I : HEAD 0,1115 silencieux, reprise 0,1472 = direct). Ni le commentaire d'`app.R:1431-1440` (qui ne parle que des c_i_j), ni les tests, ni le message de commit prévu ne le disent. À mentionner dans le commit et dans la PR. Mesuré.
3. `tests/unitaires/test_application_partie_2.R:1100` : le libellé « les 35 autres a leur valeur » ne correspond pas à ce qui est vérifié. Le test compare seulement les 28 valeurs des lignes 2 à 8 (`lu[-1, ]`) ; pour les 7 autres cellules de la ligne 1, il vérifie seulement qu'elles ne sont pas NA. Lu.
4. Cosmétique : lignes d'en-tête coupées court, `test_application.R:162` (« et #636) sont dans ») et `test_application_partie_2.R:11` (« #226, #380, #488, #504) »). La largeur de la ligne d'en-tête est revenue à la normale. Lu.
5. Les deux fichiers de test sont entièrement en CRLF dans l'arbre de travail (1853 et 1163 lignes sur 1853 et 1163). `.gitattributes` (`*.R text eol=lf`) les normalise au commit, sans effet sur le diff. Mesuré.

### Constats mineurs écartés (ADR 0018), hors diff
- L'aperçu `validation_live` et le statut d'import (`import_statut`, onglet Données) ne se mettent pas à jour quand l'onglet est masqué : ils ne s'actualisent qu'au retour sur l'onglet. Préexistant. Critère : aucun. La notification d'import reste affichée.

---

## Décisions du mainteneur (29/11/2026) et suites

- Reprise commitée telle quelle : `efda31c` (`app:`), `0918c40` (`tests:`) ; mineur 2 porté au message de `efda31c` ; mineurs 1, 3 et 4 laissés (plafond d'une relance atteint), listés dans la PR ; mineur 5 sans objet (normalisé au commit, vérifié).
- Course de l'import : **issue #637** créée, hors S11, pour le créneau d'absorption entre S11 et JS3, avec #634.
- Rapport de la reprise par `coder` non reçu par la session (bloqué par une tâche de fond de l'agent) : les mesures retenues sont celles d'`app-review` ; lot de l'application rejoué par la session, 639/639 sous PowerShell, concordance 0 écart.
