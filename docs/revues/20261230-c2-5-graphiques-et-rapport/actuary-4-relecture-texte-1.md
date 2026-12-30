**Verdict : ACCEPTÉ, sans changement. Aucun constat bloquant ni majeur.** Le texte 1 de la dispersion-niveau (commit `773a569f`) est vrai, compréhensible et non trompeur à T = 8. Le texte 1 du QQ-plot peut garder « environ un cas sur dix ». Aucun des six autres textes ne contredit les sources. Je n'ai écrit aucun de ces textes et je n'en dicte aucun.

## Dispersion-niveau, texte 1 *(vérifié)*

- **Conforme à l'avis.** `.TEXTES_BANDES$spread[1]`, entités HTML décodées, est identique au texte de `actuary-3-texte-1-dispersion-niveau.md` (`identical()` : `TRUE`).
- **Règle de construction exacte.** `engine_rang_simultane_dh()` garde le plus grand rang avant que le taux (4.17) ne dépasse `ENVELOPPE_QQ_TAUX_MAX` = 0,10 ; « au plus » est donc juste. Le `.tex` dit la même chose (l. 16068-16069 : « destine à 10 % au plus des tirages à δ̂** intérieur »).
- **Ce n'est pas présenté comme un taux constaté.** « Est construite pour limiter » énonce un but. C'est nécessaire : hors échantillon, un jeu simulé donne 10,07 % [9,31 ; 10,83].
- **Consignes respectées.** L'expression exclue pour `premium_interieur` n'y figure plus : ADR 0014 (annotation du 25/12/2026, point 3), `CONTEXT.md` (« _Avoid_ »), critère K1 et `.tex` l. 16086-16091.
- **Affichage réel**, mesuré sur la référence `premium_interieur` :
  - variante V3b, δ̂ = 0,664, texte 1 affiché ;
  - k = 7 sur 999 tirages, taux 0,0911 ;
  - la courbe observée reste dans la bande simultanée conditionnelle.
- **Accord avec `plot_spread()`.** La légende dit « tirets : simultanée 90 % ; pointillés : ponctuelle 90 % ». Le sous-titre dit « loi de référence des p Monte-Carlo ». Les aplats sont les bandes inconditionnelles. Le texte désigne la même bande, et la courbe comme seul objet comparé.
- **Non trompeur à T = 8.** Le texte borne la garantie aux « données simulées sous le modèle ajusté, à delta intérieur » et écarte la preuve d'adéquation. Il ne promet rien sous le vrai modèle, ce que l'ADR (point 4) dit non établi.
- **Compréhension.** La phrase est dense, mais « à un cas sur dix au plus » empêche de lire « limiter » comme une amplitude.

## QQ-plot, texte 1 : admis *(vérifié)*

- Les trois cellules mesurées sont « au niveau » selon K1 : 9,12 % [8,30 ; 9,94], 9,33 % [8,56 ; 10,09] et 9,71 % [8,96 ; 10,46]. Source : `docs/tableaux/20261225-issue667-niveau-bandes-regime.md`, T3.
- Le `.tex` (l. 16087-16088) écrit lui-même « environ un cas sur dix » pour ce graphique. Ni l'ADR ni `CONTEXT.md` ne l'excluent.
- **Au seuil de 500 tirages**, où le rang est le plus grossier, l'expression tient sur `premium_interieur`. Sur 200 sous-échantillons de 500 lignes de `z_boot_regime`, évalués sur les 499 autres, la sortie hors échantillon est de 8,4 % en moyenne, avec k de 3 à 4. C'est une mesure d'appoint sur un seul jeu : les sous-échantillons se recouvrent, et ce n'est pas un résultat général.
- La différence de rédaction entre les deux graphiques reflète la mesure ; elle n'est pas une incohérence.

## Les six autres textes *(vérifié)*

- **Texte 2** (bande conditionnelle manquante) : c'est la règle de l'ADR, point 2, et du `.tex`, (iv) ; la bande inconditionnelle ne remplace pas la conditionnelle.
- **Texte 3** (V1) : l'enveloppe inconditionnelle se lit, et une sortie de la seule bande ponctuelle n'est pas un signal. Affiché sur les quatre références V1 (`premium`, `reserve1`, `premium_ii6`, `premium_net`).
- **Texte 4** (V1, bande ponctuelle seule) : cohérent avec la règle.
- Aucun de ces textes n'énonce de taux.

## Mineurs, à écarter (ADR 0018 : aucun critère)

1. Le commentaire de `R/display_helpers.R`, au-dessus de `.TEXTES_BANDES`, dit « ADR 0014 : pas de taux mesuré pour la dispersion-niveau ». L'ADR ne l'exclut que pour la cellule `premium_interieur`. Le message de commit, lui, est exact.
2. Le texte 1 du QQ-plot s'affiche aussi pour des jeux dont le niveau n'est pas mesuré (T différent de 8, moins de 3 % environ de tirages intérieurs). La règle (4.17) vaut aussi pour eux, et la phrase se limite au modèle ajusté.

## Retour

- **Statut** : `complet`.
- **Preuves** : textes lus en place ; `note_bandes()` exécutée sur les cinq références lognormales ; script `/tmp/claude-0/s/806248881350/scratchpad/m.R` et mesure d'appoint `/tmp/claude-0/s/806248881350/scratchpad/m2.R`.
- **Non vérifié** :
  - tests unitaires non relancés ; j'ai seulement lu la chaîne attendue de `test_rapport_html.R`, qui porte le nouveau texte ;
  - rendu graphique non regardé : légende et sous-titre lus dans le code, et rendus en texte pour `premium_interieur` ;
  - Davison et Hinkley non rouvert.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun. Je suis d'accord avec `audit` et `actuary-3`.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : consigner dans la PR que ce texte est dicté par `actuary` (avis `actuary-3`) et relu en place par la présente consultation, et que l'acceptation antérieure du texte 1 (`actuary-2`) est remplacée. Aucun fichier du dépôt modifié.
