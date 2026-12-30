# Aide de l'onglet Personnalisation (#724) : lecture et texte dicté

> *Rédigé par l'agent actuary-approfondi (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

**Statut** : complet. Lecture seule : aucun fichier du clone modifié.

**Verdict** : aucune affirmation de l'aide n'est fausse et le critère de #724 est tenu : pas de « p asymptotiques valides », R15 présente. **Remplacement minimal proposé tout de même** : deux précisions courtes, questions 2 et 3. Tout le reste est accepté tel quel.

## Verdict par affirmation

Mesures : `charger_moteur()`, `LC_ALL=C.UTF-8`, `R/engine.R` md5 `77ad0b9f…`. Elles portent sur les 7 cas de `CAS`, `premium` et `premium_interieur` à α = 0,05, et un cas à volumes constants.

| Affirmation | Verdict | Preuve |
|---|---|---|
| Chaque ligne conservée ou retirée, sans effet sur le calcul | exacte | `filtrer_selection()` ne filtre que l'affichage. L'export CSV garde tout, et l'annexe du rapport liste les tests exclus. |
| Cinq tests lognormaux aussi calculés sur ratios bruts, en lignes à part | exacte | 5 lignes de base `r` dans chaque cas lognormal, avec ces cinq noms. 0 ligne `r` en `reserve2` et `reserve2_trapeze`. |
| π_t constant : δ estimé au bord 1, ou volumes constants | exacte | `usp_regime()` : `pi_constant = delta_haut \|\| volumes_constants`. Le bord 0 à volumes variables est bien exclu. |
| Alors diagnostics, sans verdict ni p-value retenue | exacte | `premium` (δ = 1) et volumes constants (δ = 0) : 5 lignes sur 5 en `diagnostic`, INFO, `p_retenue` NA. |
| La ligne homologue sur z_t fait foi (R15) | exacte, **à préciser** | Reprend `txt_r15()`. Voir question 3. |
| À T = 8, lois asymptotiques peu fiables | exacte | Même jugement que le repère du moteur (l. 13304). Aucune p-value asymptotique retenue sur `premium`, `premium_interieur` et `reserve2`. |
| Par défaut : variantes secondaires et ratios bruts retirés | exacte | Lognormale : 2 secondaires et 5 `r` retirées, aucune autre. Merz-Wüthrich : 2 secondaires. |

Le vocabulaire est conforme à `CONTEXT.md` : diagnostic, verdict, p-value retenue, volumes constants, bord.

## Réponses aux questions

1. **« À T = 8 » : acceptable, à garder.**
   - La phrase est vraie et T = 8 est la taille d'intérêt du dossier. L'affichage emploie déjà cette forme (`R/display_helpers.R`, l. 2922, 2948, 2954).
   - Écrire « T < 10 » recopierait dans `app.R` un seuil que le moteur porte seul (#129, #499).
   - Le repère au T réel est déjà affiché avec le résultat. En Merz-Wüthrich, son texte est autre (« estimateurs de variance tres bruites »).

2. **π_t variable : oui, une phrase courte.**
   - L'ancienne phrase disait une chose vraie, qui a disparu. Le lecteur ne sait plus ce que valent ces lignes hors R15.
   - Mesure sur `premium_interieur` (δ = 0,664) : les 5 lignes sont des tests, avec verdict et p-value retenue de Monte-Carlo.
   - C'est général : `usp_runsr_p_exacte()` rend NA à π_t variable, et une p non simulée n'est jamais retenue à la place de la Monte-Carlo.
   - Ne pas réécrire « valide » : la p-value de Monte-Carlo est simulée sous le modèle ajusté. Dire sur quoi repose le verdict suffit.
   - « Éventuel » est nécessaire : à α = 0,05, la ligne des suites sur ratios est inopérante (INFO) même à π_t variable.

3. **Homologue sans verdict : oui, le dire en une incise.**
   - Accolé à « sans verdict ni p-value retenue », « fait foi » laisse croire que l'homologue porte toujours un verdict.
   - C'est faux dans un cas courant : `premium` à α = 0,05, suites sur z_t en `diagnostic`, INFO, sans p-value retenue. Le seuil α est réglable dans l'application.
   - La documentation le précise déjà (l. 8381-8384 : « qui peut n'avoir elle-même aucun verdict »).

## Texte de remplacement exact

Remplacer ces trois lignes d'`app.R` :

```r
                    "les r&eacute;sidus standardis&eacute;s z<sub>t</sub> fait foi",
                    "(r&egrave;gle R15).",
                    "&Agrave; T = 8, les lois asymptotiques sont peu fiables.",
```

par :

```r
                    "les r&eacute;sidus standardis&eacute;s z<sub>t</sub> fait foi, qu'elle",
                    "porte ou non un verdict (r&egrave;gle R15).",
                    "Quand &pi;<sub>t</sub> estim&eacute; varie, le verdict &eacute;ventuel des",
                    "lignes sur ratios bruts repose sur la p-value de Monte-Carlo.",
                    "&Agrave; T = 8, les lois asymptotiques sont peu fiables.",
```

**Ce texte est dicté par moi** (deux passages : « qu'elle porte ou non un verdict » et la phrase « Quand π_t estimé varie… »). Selon la règle 9, une autre consultation d'`actuary-approfondi` doit le relire dans son contexte. La PR doit le mentionner.

**Informations manquantes** : aucune. Je n'ai pas lancé l'application ni la batterie.

**Décisions non résolues** : aucune.

**Critères déclenchés** : aucun. Aucun résultat ne change.

## Constats hors périmètre

- **`docs/latex/doc_tests_usp.tex`, l. 11217-11218** : « la bascule de l'application ne fait que filtrer l'affichage ». Avec #724 il n'y a plus de bascule de base, mais une case par ligne. Critère E5 une fois #724 commitée. À mettre dans la surface d'impact documentaire de #724, pour `docwriter`.
- **`docs/latex/doc_tests_usp.tex`, l. 11198-11199** : z_t est « la seule sur laquelle les p-values exactes et asymptotiques sont valides ». C'est la formule que #724 retire de l'application. À T = 8, « valides » n'est pas soutenable pour les asymptotiques, et le moteur dit « peu fiables ». Critère E5, au même passage de `docwriter`.
- **`CONTEXT.md`, l. 118, « Test retenu »** : « calculée sur la base de résidus choisie pour ce test ». Ce choix n'existe plus, la règle est la case seule. À aligner par `architect` avec l'annotation de l'ADR 0009, point 5. Je ne rattache pas ce fichier à E5, qui ne le nomme pas : critère « aucun », mais c'est une suite directe de #724.

**Prochaine action recommandée** : `coder` pose le remplacement, une autre consultation le relit dans son contexte, puis #724 est commitée avec les trois points ci-dessus dans sa surface d'impact documentaire.
