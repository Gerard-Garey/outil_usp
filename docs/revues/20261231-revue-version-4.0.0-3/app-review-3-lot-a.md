Sonde de fiche, de mémoire : « Tu as terminé quand chaque point de contrôle a été appliqué. »

# Revue légère de l'interface, lot A (#770, #769, #772)

**Verdict : les trois patchs sont conformes à l'écran et dans le rapport figé. Une réserve mineure : un commentaire affirme un effet sur l'application que la mesure dément.** Aucun constat bloquant ni majeur.

## Base vérifiée
- Clone `/tmp/claude-0/s/692414190370/scratchpad/appA/depot`, tête `588a9a28`, patchs 1, 2, 3 appliqués sans erreur.
- md5 conformes avant tout test : `app.R` `1ac975a33364d9043f58f3a8b2d4d50d`, `R/display_helpers.R` `500954baf50f95cdefd04561fcca1091`, `R/engine.R` `7de1b82b34770ee2c8bc5d91e3c87927`.
- Chromium 159.0.8154.112 (Playwright), un seul processus R à la fois.

## Mesures au navigateur

**#770, information à l'import** (`ui.js`, `dem.js`)
- `annee.csv` : statut orange sous le statut d'import, « Aucune colonne t : les annees n'ont pas ete controlees. Colonne(s) non lue(s) : 1 (annee). Les 8 lignes… ». Texte identique à celui d'`actuary-8` § 2.
- Avec une ligne de total : « Les 9 lignes ont ete prises pour 9 annees ».
- Disparition : à l'import suivant (`t.csv`), statut vert sans avertissement. La réinitialisation vide le statut.
- Rien pour `t.csv`, `xt,yt` seuls, `t,xt,yt,note` et une colonne « annee » vide.
- Changement de méthode : affichée aussi sous réserve 1, masquée sous réserve 2, réaffichée au retour en primes.
- En-têtes exotiques : « 1 (sans en-tete), 2 (année), 3 (<b>z</b>), 6 (f), 7 (g) et 1 autre(s) » ; le HTML est échappé.
- Démarrage (`usp_donnees_LN.csv` titré « annee », posé dans mon clone puis retiré) : même information sous « charge au demarrage », effacée par l'import suivant.
- Aucun débordement horizontal à 800, 1366 et 1920 px ; aucune erreur de page.

**#772, aide de la virgule** (`ui.js`, `virg.js`)
- La phrase est présente pour les séries et pour le triangle. Elle est **au-dessus** des grilles, en tête de l'onglet (`app.R:577`), et non dessous comme l'écrit le brief. Ce n'est pas un défaut.
- La phrase est exacte. En `en-US`, « 110,5 » devient 1105 dans `x_3` et dans la cellule `c_0_1`. En `fr-FR`, il est lu 110.5. « 110.5 » est lu correctement. Chromium seul a été mesuré.

**#772, aide B(2)(e)**
- Affichée à l'écran. Comparée au texte de la consolidation du 14.11.2024 : le calque est fidèle, avec « Pour le risque de prime » en tête et « l'outil ne le verifie pas » en fin. Aucun contrôle n'est prêté à l'outil.

**#769, verdicts à l'impression** (`rap.js`, `pix.py`, données par défaut, date 31/12/2026, `printBackground: false`)
- Rapport figé interactif, 27 pages : OK, ALERTE, ECHEC et INFO gardent leur fond coloré. Pixels aux couleurs des badges à 80 dpi : OK 9627, ALERTE 4633, ECHEC 4000, INFO 14010.
- Contre-épreuve, même page sans la propriété : ECHEC 0, INFO 0, et les badges sortent en gris pâle (vu page 10).
- La variante à graphiques figés n'a pas été imprimée ici.

## Constat (réserve)

**C-1, mineur : le commentaire de `R/display_helpers.R:300-301` est faux pour l'application.**
- Il dit : « La propriete force l'impression du fond, **dans l'application** comme dans le rapport fige ».
- Mesure (`cause.js`, `regle.js`) : en média `print`, un badge de l'application a pour couleur `rgb(0, 0, 0)` et pour fond `rgba(0, 0, 0, 0)`, bien que `printColorAdjust` vaille `exact`. Dans le rapport figé, il reste blanc sur `rgb(146, 43, 33)`.
- Cause : `bootstrap-3.4.1/css/bootstrap.min.css`, `@media print { *, ::before, ::after { color:#000 !important; background:none !important; … } }`.
- Scénario : calculer, ouvrir l'onglet Tests, imprimer depuis le navigateur. Les verdicts sortent en noir sur blanc, sans couleur (`appli_tests.pdf`, page 2).
- Portée : le verdict reste lisible par son mot, donc le défaut CV-22 (gris pâle) ne concerne pas l'application. Le titre de #769 vise le rapport. Le test ajouté ne porte pas cette affirmation.
- Correction proposée : le commentaire seul, qui limite l'effet au rapport figé et dit que Bootstrap imprime l'application en noir. `docwriter` ne doit pas écrire que l'application imprime les couleurs.
- Le constat porte sur le diff de la branche, donc le tri de l'ADR 0018 ne s'applique pas. Il est à reprendre dans le patch 2. Le md5 de `display_helpers.R` changera.

## Points de contrôle

| Point | Verdict |
|---|---|
| Disposition, calcul sur clic seul | conforme : les imports ne lancent aucun calcul |
| Onglet Données | conforme : information sans refus, aucune donnée modifiée par le patch |
| Onglet Tests | conforme à l'écran ; impression de l'application : voir C-1 |
| Graphiques | non touché |
| Calibration | non touché |
| Aucun calcul hors du moteur | conforme : la règle #770 est dans `engine.R` ; `app.R` n'ajoute que des textes, `display_helpers.R` du style |
| Messages | conforme : aucune erreur R brute |
| Rapport figé (§ 5.6) | conforme : couleurs imprimées |

## Hors périmètre, pour le tri (aucune issue recommandée)
- L'import d'une série avec avertissement notifie « Donnees importees : voir les controles de validite… » sans parler de l'avertissement, alors que le triangle le fait. Antérieur à la branche (#569). Critère : aucun (le statut est visible au-dessus de la grille).
- L'information #770 n'est pas reprise dans le rapport figé, comme celle de #569. Conforme à la décision « à l'import ». Critère : aucun.
- L'aide des séries forme un seul bloc d'une dizaine de lignes, la virgule en dernier. Critère : aucun.

## Issue proposée (pour mémoire ; je recommande de corriger dans la branche, sans la créer)
- **Titre** : Commentaire de `badge_verdict()` : l'application n'imprime pas le fond des verdicts
- **Libellés** : `bug`, `needs-triage`
- **Corps** : `> *Rédigé par l'agent app-review (IA).*` Le commentaire de `R/display_helpers.R:300-301` dit que `print-color-adjust` force le fond dans l'application. La règle d'impression de Bootstrap 3 (`background:none !important`) l'annule ; seul le rapport figé est concerné. Refs #769.

## Limites et fichiers
- Revue limitée à l'interface : batteries non lancées, tests non rejoués, diff de `R/engine.R` lu pour la seule information #770.
- `/home/user/outil_usp` non modifié. Les processus R que j'ai lancés sont arrêtés, et le fichier de démarrage d'essai est retiré de mon clone.
- Scripts, journaux, PDF et captures : `/tmp/claude-0/s/692414190370/scratchpad/appA/mes/` (`run.R`, `ui.js`, `rap.js`, `pix.py`, `cause.js`, `regle.js`, `virg.js`, `dem.js`). Fichiers d'essai : `/tmp/claude-0/s/692414190370/scratchpad/appA/data/`.
