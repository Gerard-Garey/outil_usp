# Revue finale de l'interface : `48e7114e..d422abbb` (#764, #769, #770, #771, #772)

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur. Trois réserves mineures sur la branche (C-1 à C-3) et deux constats hors périmètre (H-1, H-2). **C-1 et H-1 sont à présenter au mainteneur** : des données douteuses, ou une saisie mal lue, y donnent un σ_USP faux sans signal à l'écran.

## Base vérifiée
- Clone `/tmp/claude-0/s/250433500012/scratchpad/clone-app`, tête `d422abbb`. md5 :
  - `app.R` `1ac975a33364d9043f58f3a8b2d4d50d`
  - `R/display_helpers.R` `adba1724b409b68037fb8b51d631774a`
  - `R/engine.R` `3a07c6041b1b2d42bb4a5df9c7d5c098`
- Le dépôt a avancé à `9fede2d7` pendant la revue. `app.R`, `R/`, `tests/` et `README.md` n'ont pas changé depuis `d422abbb`.
- Mesures : Chromium 159.0.8154.112 (Playwright), un seul processus R à la fois, B = 199.
- Batteries non lancées, comme demandé. Tests nouveaux non rejoués ; seuls ceux de l'interface ont été lus.

## Constats sur la branche

**C-1, mineur : un import refusé efface l'information « Aucune colonne t », alors que la grille garde les données en cause.**
- **Emplacement** : `app.R:1664-1667` (`refuser_import()`) et `1646-1648` (`poser_statut_import()`, un seul statut par famille).
- **Scénario** (`dem.js 1`) :
  1. Importer `total.csv`, colonne « annee » et une ligne de total : l'information s'affiche, « Les 9 lignes ont ete prises pour 9 annees ».
  2. Importer `f_derniere.xlsx`, refusé par #764. Le statut ne montre plus que le refus, « donnees courantes conservees ».
  3. Relancer les calculs : T = 9 et σ_USP = 0,0466, au lieu de 0,0582 sans la ligne de total. L'information n'apparaît plus ni sous le statut, ni dans l'aperçu, ni dans le bandeau.
- **Incohérence** : au démarrage, la même information survit à un import refusé, car `statut_demarrage` n'est effacé que par un import réussi ou une réinitialisation (mesuré).
- **Portée** : le mécanisme est antérieur (il vaut aussi pour #569 et #491, lu dans le code). #770 lui donne son cas le plus utile et #764 ajoute une cause de refus.
- **Critère ADR 0018 : aucun au sens strict.** Le calcul est le même avec ou sans l'information, qui a bien été montrée à l'import (CV-23). Le σ_USP affiché est pourtant faux et le signal a disparu, d'où la question au mainteneur.
- **Correction possible** : au refus, afficher le refus et garder dessous les `avertissements` du dernier import accepté.

**C-2, mineur : un en-tête très long et sans espace déborde.**
- L'information de #770 cite l'en-tête sans le couper (`R/engine.R`, `titres`, dans `engine_lire_donnees_csv()`). Les refus de classeur, eux, coupent à 20 caractères (`.xlsx_citer()`).
- `long.csv`, en-tête de 249 caractères : la page déborde de 190 px à 1366 px de large (`long.png`).
- Critère : aucun.

**C-3, mineur : accord au singulier.** `uneligne.csv` donne « Les 1 lignes ont ete prises pour 1 annees consecutives ». Ce fichier est de toute façon refusé au calcul (5 années au moins). Critère : aucun.

## Constats hors périmètre

**H-1, mineur : la virgule perdue touche aussi le panneau de droite, où aucune aide ne le dit.**
- **Scénario** (`ui2.js`, `en-US`) : cocher « Saisir sigma standard manuellement » et taper « 0,08 ». Le champ reçoit 008, soit 8. Le calcul aboutit sans refus : **σ_USP = 3,3501**.
- Le moteur accepte tout σ standard > 0 (`R/engine.R:19391`). Aucun avertissement de validation n'en parle (mesuré en appel direct, mêmes données que `annee.csv` : σ_USP 3,297168, `ok = TRUE`, deux avertissements sans rapport).
- θ et α passent aussi de « 0,05 » à 005. θ = 5 est refusé (mesuré). α = 5 est hors du domaine du moteur, mais je n'ai pas isolé ce refus.
- L'aide de #772 parle bien d'« un champ de nombre » en général, mais elle n'est que dans l'onglet Données. Le libellé voisin de θ écrit « 0,10 = 10 % ».
- **Critère : E1, discutable** : σ_USP rendu à tort sur une saisie mal lue par le navigateur. Le plancher de la consigne de sélectivité s'applique.
- **Correction possible** : la même phrase sous le σ standard. Borner ce paramètre serait une règle métier, donc du ressort du moteur et du mainteneur.

**H-2, mineur : clic très rapide sur « Rapport fige ».**
- Cliqué dès l'apparition du bouton, le navigateur a enregistré la page de l'application (49 Ko) au lieu du rapport (`rap_i.html`). Cause probable, non établie : lien pas encore posé par Shiny.
- Vu une fois ; les deux autres téléchargements sont corrects. Critère : aucun.

## Points de contrôle

| Point | Verdict |
|---|---|
| Disposition, calcul sur clic seul | conforme : aucun import ne lance de calcul ; l'état reste celui du dernier clic |
| Onglet Données | conforme, réserve C-1 : sur chaque refus mesuré, la grille reste inchangée |
| Onglet Tests | conforme pour ce que touche le diff (badges) |
| Graphiques | non touchés par le diff |
| Calibration | non touchée ; σ_USP affiché égal au moteur |
| Aucun calcul hors du moteur | conforme : `app.R` ne gagne que des textes, `display_helpers.R` que du style |
| Messages | conforme : aucune erreur R brute à l'écran |
| Rapport figé (§ 5.6) | conforme : aucune requête externe, version interactive et version figée |

## Preuves

**#764, refus affichés tels quels**
- À l'import (séries et triangle) et au démarrage (`usp_donnees_LN.xlsx`, `usp_donnees_MW.xlsx`), le texte du moteur est entier : « (A9, B9, C9) », « (B2, C2, B3, C3, B4 et 11 autre(s)) », « (H2) ».
- Une colonne de notes en formules est refusée, conformément à la décision. Des formules sur la deuxième feuille sont sans effet.
- Les trois mêmes classeurs enregistrés par LibreOffice sont acceptés.
- Aucun débordement à 800, 1280, 1366 et 1920 px.

**#770, information « Aucune colonne t »**
- Le texte est entier. L'en-tête `<img src=q onerror=alert(1)>` s'affiche en texte, sans image ni script ; les doublons sont cités « 5 (annee), 6 (annee) ».
- L'information est gardée après un calcul, une saisie dans la grille, un passage de T à 6 et un aller-retour de méthode.
- Elle est remplacée par l'import réussi suivant et absente quand le fichier est refusé.

**Relance des calculs**
- Après un import refusé, pas de signal « Resultat perime » et le même σ_USP 0,0582 au nouveau clic.
- Réimporter les mêmes valeurs ne déclenche pas le signal ; changer `x_3`, T ou la méthode le déclenche.

**#771, `integer64`**
- L'application n'y est pas exposée (lecture du code). En appel direct du contrôle de validité, les trois valeurs sont refusées avec un motif.
- Pour `theta_equiv`, le motif cite la valeur sous la forme `structure(3.95e-323, class = "integer64")`. C'est peu lisible, mais ne concerne que l'appel direct.

**#772, aides**
- B(2)(e) est fidèle à la consolidation du 14.11.2024, relue ici.
- L'aide de la virgule est exacte sous Chromium `en-US` (« 110,5 » devient 1105, « 110.5 » est bien lu). Firefox n'a pas été mesuré.

**#769, impression du rapport figé** (PDF A4, `printBackground: false`, pixels de la couleur des badges)

| Rapport | OK | ALERTE | ECHEC | INFO |
|---|---|---|---|---|
| interactif (24 pages) | 5846 | 2930 | 2863 | 7439 |
| graphiques figés (25 pages) | 5857 | 2857 | 2927 | 7469 |
| interactif, propriété retirée | 52 | 479 | 0 | 0 |

- Les pixels restants de la contre-épreuve viennent probablement des graphiques. Le commentaire de `badge_verdict()` est désormais juste : la réserve de la revue légère est levée.

**Fidélité au moteur** (`run_engine()` direct, mêmes entrées)
- σ_USP 0,0581684096, affiché 0,0582 et 0,05817.
- 54 lignes, dont 47 restituées : OK 15, ALERTE 1, ECHEC 2, INFO 29, comptes identiques dans le rapport. Les 7 autres sont annoncées en annexe.

## Issues proposées (non créées)

1. **Import refusé : l'information de lecture des données conservées disparaît**
   - Libellés : `enhancement`, `needs-triage`.
   - Corps : `> *Rédigé par l'agent app-review (IA).*` Après l'import d'une série sans colonne `t`, un second import refusé garde les données mais efface l'information de lecture (`app.R:1664-1667`). Mesuré avec une ligne de total : σ_USP 0,0466 au lieu de 0,0582, sans rappel à l'écran. Au démarrage, l'information survit au refus. Refs #770, #569, #491.
2. **σ standard saisi : « 0,08 » devient 8 dans un navigateur en anglais, sans avertissement**
   - Libellés : `enhancement`, `needs-triage`.
   - Corps : `> *Rédigé par l'agent app-review (IA).*` En `en-US`, « 0,08 » est lu 8 et σ_USP = 3,3501 est rendu sans refus. L'aide de la virgule n'est que dans l'onglet Données. Critère E1, ADR 0018. Refs #772.

## Fichiers
- Le dépôt `/home/user/outil_usp` n'a pas été modifié. Mes processus R sont arrêtés, les fichiers de démarrage d'essai retirés, et le clone est propre.
- Scripts et fichiers d'essai dans `/tmp/claude-0/s/250433500012/scratchpad/appfin/` : `gen.py`, `run.R`, `ui.js`, `ui2.js`, `dem.js`, `rap.js`, `pix.py`, `v.R`, `w.R`, journaux `ui.log` et `ui2.log`, données dans `data/`.
- Captures, rapports et PDF : `/tmp/claude-0/s/250433500012/scratchpad/appfin/mes/`.
