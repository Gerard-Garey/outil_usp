*Rédigé par l'agent actuary (IA). Avis court sur #685, 25/12/2026, tête `e6381bc`. Lecture seule. Q1 à Q5 : j'ai pris acte, option (a) partout.*

# #685, sous-titre du groupe H4

## Texte à coder

**`sous`** :

> indépendance conditionnelle aux volumes (en section C, factorisation séquentielle), sans autocorrélation résiduelle (lecture de l'outil, non du texte)

**`ref`** : inchangé, « annexe XVII, B(2)(g)(iv) ; C(2)(e)(iv) ». `test_calibration.R` (l. 999) le fige. À l'écran et dans le rapport figé, `groupe_de()` le remplace par la seule citation de la méthode appliquée. **Titre et `cle`** : inchangés ; le document (H4) donne son titre pour une lecture de l'outil, non pour une citation.

## Pourquoi ce texte (vérifié par lecture)

- **Mot pour mot** : tout vient du `.tex`, `sec:h4`, l. 13338-13340 : « lecture de l'outil, non du texte », puis « Indépendance conditionnelle aux volumes (en section C, factorisation séquentielle), sans autocorrélation résiduelle ». Seule la place de la mention change, reportée à la fin.
- **Primes** : indépendance des Y_t sachant la série des x_t, conforme à `sec:notations` et à `CONTEXT.md`.
- **Réserve n° 1** : la définition des données contredit cette indépendance. Le sous-titre nomme donc la factorisation séquentielle.
- **« non du texte » est à garder.** `CONTEXT.md` précise que l'indépendance est une hypothèse de l'outil et proscrit « indépendance lue en C(2)(e) ». « Lecture de l'outil » seul, au-dessus de la citation de C(2)(e)(iv), pourrait se lire ainsi.
- **Longueur** : 150 caractères, contre 135 pour M3, le plus proche. Si `app-review` juge la ligne trop longue, retirer « résiduelle », rien d'autre.

**Test à ajouter** : chaîne figée par `identical(GROUPES[["E."]]$sous, …)`, sur le modèle de celui de M3 (`test_rapport_html.R`, l. 2796). Je n'ai trouvé aucun test qui fige l'ancien texte. Aucun effet sur σ_USP, les p-values ou les verdicts : c'est une chaîne d'affichage.

## Les autres groupes

| Groupe | Même défaut ? | ADR 0018 | Preuve |
|---|---|---|---|
| **H1** | **oui, plus faible** | **E4**, portée faible | « E[Y_t] = beta · x_t, sans constante, beta stable dans le temps » est affiché au-dessus de la citation, sans mention. Le texte dit seulement « relation linéaire proportionnelle ». L'équation et β constant sont une « lecture de l'outil » (`.tex`, l. 11088-11093) |
| **H2** | **oui, plus faible** | **E4**, portée faible | La formule en δ et σ² est affichée sans mention. Le texte dit « relation quadratique ». La formule est une « lecture de l'outil » (`.tex`, l. 12076-12080) |
| H3 | non | aucun | Le sous-titre dit comment l'outil teste, sans prêter d'énoncé au règlement |
| M1, M2 | non | aucun | « interprétation de l'outil » déjà écrit |
| M3 | non | aucun | (i) suit le texte ; la mention est déjà posée pour (ii) |
| M4, M6, STAB, ROB, LC | non | aucun | Citation « hors hypothèses de l'annexe XVII » ou « diagnostics complémentaires » |
| M5 | non | aucun | Citation « hors annexe XVII » ; le sous-titre omet « outre l'indépendance », présent au `.tex` : imprécision mineure |

H1 et H2 sont **hors du périmètre de #685**. Je les signale sans les inclure. M1 et M2 portent la mention pour des énoncés de même nature : c'est une incohérence entre voisins. Si le mainteneur les ajoute, « (lecture de l'outil) » en fin de sous-titre suffit. Ne pas y mettre « non du texte » : la proportionnalité et la relation quadratique, elles, sont bien dans le règlement.

## Retour

- **Statut** : `complet`.
- **Résultat** : texte de `sous` validé pour codage ; `ref` inchangé.
- **Preuves** :
  - **vérifié** : `.tex` (`sec:notations`, `sec:h1` à `sec:h4`, `sec:mwm1` à `sec:mwm3`, `sec:mwm5`), `CONTEXT.md` (l. 8 et 11), `GROUPES`, `groupe_de()` et les tests qui les lisent ;
  - **non vérifié** : rendu à l'écran et dans le rapport figé (`app-review`).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : mainteneur, étendre ou non #685 à H1 et H2.
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : H1 et H2 (E4, portée faible) ; M5 (aucun).
- **Prochaine action recommandée** : `coder` pose la chaîne et son test ; poser au mainteneur la question H1/H2 en même temps, car c'est la même table et le même commit `app:`.

**Fichiers** : `/home/user/outil_usp/R/display_helpers.R` (l. 155-158), `/home/user/outil_usp/tests/unitaires/test_rapport_html.R` (l. 2794-2800), `/home/user/outil_usp/docs/latex/doc_tests_usp.tex` (l. 13309-13360).
