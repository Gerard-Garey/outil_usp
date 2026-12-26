Revue légère de l'interface pour #670, avec mesure au navigateur (non partielle).

**Périmètre et conditions**
- Diff `a1607a1..3b3d445` sur `claude/regeneration-670`. `R/display_helpers.R` n'y est pas modifié.
- Application lancée sur la tête (port 7671), puis arrêtée ; `git status` propre.
- Chromium à 1280×800 et 1920×1080, B = 199, date 31.12.2026, plus un passage en réserve n° 1 au 30.1.2027.
- Jeux par défaut, T = 8. Les batteries de tests n'ont pas été lancées.

**Verdict : conforme à l'ADR 0024 (point 9, S-4, critère 27), avec 2 écarts de texte.** Les deux sont dans des lignes que le diff ne touche pas, et #670 les rend inexactes.

## Écarts

**E1. L'aide « Nature des données » est fausse en XIV-1 entièrement soumise** (`app.R:1003`, mineur, affirmation fausse de l'interface)
- Elle dit « Brutes : sigma standard = sigma brut de l'annexe. Nettes : … facteur NP x sigma brut ».
- Elle s'affiche juste sous la déclaration (méthode des primes). Le calcul prend alors 0,027 (écart-type de l'acte), non 0,05 (annexe).
- Scénario : primes, XIV-1, « Entièrement soumise », « Brutes », Relancer. La table du paramètre standard affiche « sigma standard réglementaire 0,0270 (écart type de l'acte d'exécution) ».

**E2. Le bandeau de dérogation renvoie à « l'annexe »** (`app.R:2355-2357` et `R/display_helpers.R:3825-3828`, mineur)
- Texte : « … et non le parametre reglementaire de l'annexe (meme s'il en egale la valeur) ».
- Scénario : XIV-1 entièrement soumise, σ standard saisi 0,05, qui est la valeur de l'annexe. Le paramètre réglementaire est 0,027 et `engine_derogations()` rend `conforme = FALSE`.
- La phrase laisse croire que 0,05 égale la valeur réglementaire, alors que la table juste dessous dit 0,0270.
- Vu dans l'application, et dans le rapport figé par `rapport_html()` exécuté avec `sigma_standard = 0.05`.
- Aucun test ni le `.tex` ne cite ces deux phrases (grep).

## Points de contrôle

| Point | Constat |
|---|---|
| Trois choix sans présélection | Conforme, dans les trois méthodes. |
| Montrés en XIV-1 seul | Conforme. Masqués en annexe II et en XIV-2, 3 et 4 (vérifié au navigateur en primes ; la règle vient du moteur). |
| « Entièrement » calcule | Conforme. σ_USP affiché 0,1019 / 0,1062 / 0,0272 (primes / réserve 1 / réserve 2). |
| « En partie » refusé ; « Non soumise » calcule | Conforme. « Non » : 0,1062 en primes, 0,0285 en réserve 2, table sans ligne d'acte ni d'effet. |
| Sans choix | Refus lisible du moteur, aucun résultat. |
| Jamais `TRUE` transmis | Conforme (`app.R`, `declaration_saisie()` ; les valeurs des boutons sont `entierement`, `en_partie`, `non`). |
| Textes lus du moteur | Conforme pour l'objet, les définitions et les exigences. Seuls les intitulés et deux phrases de liaison sont dans `app.R`. |
| Aucun calcul automatique | Conforme. Changer de choix sans clic ne change ni l'état ni la table. |
| Aucun calcul hors moteur | Conforme (le diff ne fait que `toupper` et `sprintf` sur des constantes). |
| Message « en partie » | Conforme. Texte du moteur dans le bandeau de refus, notification « Calcul refuse … (voir le bandeau) », et aussi dans « Saisie non exploitable » avant le clic. |
| Avertissement | Présent une seule fois au bandeau replié (« 3 avertissements », contre 2 en « non soumise ») et une seule fois, non replié, en section 3 du rapport. |
| Table du paramètre standard | Conforme. Annexe 0,0500 « remplace, non retenu », acte 0,0270 avec sa source, effet -0,0044 (réserve : 0,0570 / 0,0500 / -0,0013). Les valeurs égalent `run_engine()` : 0,1018528 contre 0,1062228 en primes, 0,1062228 contre 0,1075528 en réserve 1. |
| σ saisi | La ligne d'effet dit « sans objet : sigma standard saisi ». Conforme, hors E2. |
| Rapport figé, sections 3 et 4 | Conforme : déclaration, deux écarts-types, effet. L'en-tête donne « sigma standard 0,027 ». |
| Disposition | Aucun débordement ni défilement horizontal aux deux largeurs. |

## Longueur et lisibilité de l'aide

| Mesure | 1280×800 | 1920×1080 |
|---|---|---|
| Largeur de la colonne | 320 px | 480 px |
| Bloc de déclaration | 720 px (90 % de la hauteur) | 480 px |
| Objet et définitions (666 caractères) | 20 lignes | 12 lignes |
| Exigences (304 caractères) | 9 lignes | 5 lignes |

- Le texte est lisible et complet (14 px, gris), et les boutons sont au-dessus.
- L'objet, les trois définitions et « Question posée… » forment un seul paragraphe. À 1280 px, les définitions arrivent après une douzaine de lignes et se repèrent mal.
- Suggestion non bloquante, sans toucher au moteur : trois paragraphes (objet ; une définition par ligne ; exigences).

## S-6 : le nombre d'avertissements suffit-il ?

**Mon avis : le nombre seul n'informe pas, mais l'ensemble de la restitution suffit à peu près.**
- « 3 » au lieu de « 2 » ne dit rien, les deux autres étant les avertissements génériques sur T = 8.
- Après le clic, l'utilisateur est en bas du panneau : le bandeau est à environ 2 000 px au-dessus à 1280. Il ne voit que « Calculs termines. ».
- Les exigences sont lues avant le calcul, près de la question.
- Le premier bloc de l'onglet Calibration nomme le « parametre standard de 0,0270 », sans dire pourquoi. La déclaration est à la 8e ligne de la table suivante.

| Option | Coût |
|---|---|
| a. Ne rien changer | Nul. |
| b. **(recommandée)** Le résumé replié mentionne la déclaration (« dont la déclaration de péréquation »), sur `identical(metadata$activite_perequation, "entierement")` | Quelques lignes dans `app.R` et une assertion. Aucun changement du moteur ni des résultats. Le bandeau reste replié. |
| c. Une ligne non repliée près des bandeaux de dérogation (Calibration et section 4 du rapport) | Une dizaine de lignes dans `app.R` et `display_helpers.R`, avec des tests. Si le texte doit être une constante du moteur, une constante de plus, sans effet sur les résultats. |
| d. Afficher l'avertissement entier non replié | Champ de `validation` en plus (nouvelle décision, ADR 0024, S-6) ou remise en cause de #412. |

Le mainteneur décide.

## Autres constats (aucun écart à l'ADR)

| Constat | Tri ADR 0018 | Preuve |
|---|---|---|
| Erreur JavaScript `GLOBAL is not defined` (`moduleExporter`), antérieure à la branche ; effet non établi | aucun | Reproduite en II-1, sans déclaration de péréquation, à l'ouverture de Calibration. |
| Le choix reste coché quand on change de segment puis revient, ou de méthode (comportement depuis #634) ; il reste aussi en place si on change la date, alors qu'il s'apprécie à la date de référence (lu dans le code, non mesuré) | aucun | En réserve 1, la question réapparaît avec « non » coché. |
| L'aperçu de l'onglet Données montre 2 avertissements, le bandeau 3 | aucun | Voulu par le point 6 (avertissement seulement sur un résultat `ok`). |
| L'avertissement écrit 0.027 et 0.05 avec un point, la table avec une virgule | aucun | Texte fixé mot pour mot par l'ADR. |

## Issue proposée (non créée)

E1 et E2 se corrigent plus simplement dans la branche, par un nouveau commit `app:`, que par une issue.

- **Titre** : « Application : deux textes renvoient à « l'annexe » alors qu'en XIV-1 entièrement soumise le paramètre réglementaire est celui de l'acte »
- **Libellés** : `bug`, `needs-triage`
- **Corps** :
  > *Rédigé par l'agent app-review (IA).*
  >
  > Refs #670. `app.R:1003` (« Brutes : sigma standard = sigma brut de l'annexe ») et la phrase du bandeau de dérogation (`app.R:2357`, `R/display_helpers.R:3827`, « paramètre réglementaire de l'annexe ») sont inexactes pour une activité entièrement soumise (0,027 ou 0,05 de l'acte, au lieu de 0,05 ou 0,057).
  >
  > Proposition : retirer « de l'annexe » du bandeau. Dans l'aide, écrire « sigma brut réglementaire » et renvoyer à la table « Paramètre standard remplacé ». Aucun résultat ne change.

## Captures (deviceScaleFactor 2)
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/1-panneau-declaration-1280.png`
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/2-resultat-entierement-bandeau-1920.png` (bandeau **déplié** par le script ; il est replié par défaut)
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/3-table-parametre-standard-1280.png`

Scripts et journaux de mesure : `/tmp/claude-0/s/598891991756/scratchpad/ar670/`.
