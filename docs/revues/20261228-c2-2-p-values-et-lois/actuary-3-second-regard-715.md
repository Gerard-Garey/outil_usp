**Verdict : les trois textes sont acceptés, sans remplacement.** Avis formé sans lire celui de l'autre consultation. Moteur relu : `R/engine.R`, md5 `ab20fe85…`, celui du tableau #715.

## 1. `txt_lr()` (`/home/user/outil_usp/R/engine.R`)

**« LR = 0 : borne aussi vraisemblable que delta estime » : accepté.** Ce texte ne s'affiche que si le LR rendu vaut 0 et si la p Monte-Carlo manque.

| Situation | Vrai ? | Lecture avec la mention qui suit |
|---|---|---|
| δ estimé à la borne | Oui. L'ajustement contraint est l'ajustement libre, donc LR = 0. | Cohérent avec « ici SOLUTION AU BORD delta = d : LR = 0 par construction ». |
| Autre borne, volumes ordinaires | Sans objet : LR > 0. C'est le texte neutre, ou la lecture de p_mc. | Aucune mention. |
| Volumes constants, bornes 0 et 1 | Oui, à la tolérance. LR brut mesuré : au plus 3,1e-6 dans la bande, nul à l'arrondi près à volumes exactement constants. | Cohérent avec « LR nul par construction, delta non identifie » : toutes les valeurs de δ se valent. |
| LR sous `TOL_OPTIMUM`, autre borne | Oui, à 1e-6 près. | Aucune mention. L'ancien texte « borne atteinte par l'estimation » y était faux : c'est là que la correction compte. |

- « Aussi vraisemblable » compare des vraisemblances, sans dire que la borne est vraie. La suite, « non si le modele est adequat », borne la portée.
- La contradiction « LR > 0 … LR = 0 par construction » ne peut pas se produire. Au bord, le code prend `fit_c <- fit`. Mesure : 223 ajustements au bord sur 300 jeux simulés, écart maximal 0.

**« LR > 0 sans p Monte-Carlo : ecart a la borne non juge » : accepté.** Deux motifs peuvent le précéder :
- **« replications finies insuffisantes »** : phrase exacte et compréhensible.
- **« loi simulee ponctuelle, statistique observee hors de l'atome »** : le complement finit par « a examiner avant toute conclusion », et « non juge » s'accorde avec lui. Ce motif reste possible en principe hors de la bande. Je ne l'ai pas rencontré dans mes cas.

La p du mélange de Chernoff figure sur la ligne, mais elle est dite « non retenue ». Le texte ne la contredit donc pas.

## 2. `note_surface()` à volumes constants (`/home/user/outil_usp/R/display_helpers.R`) : accepté

- **« pas identifié »** : vrai. π_t ne dépend pas de δ, exactement ou à la tolérance.
- **« celle où l'optimiseur s'est arrêté »** : vrai, c'est le point d'arrivée du démarrage retenu. La mesure le confirme : δ affiché vaut 0,0000 à volumes exactement constants, et 0,0000 ou 1,0000 dans la bande selon les pertes. Le lecteur est ainsi averti de ne pas l'interpréter.
- **Amplitude** : 0,0000 affiché, pour une valeur mesurée de 0 à 3,1e-6. L'arrondi est juste.
- Il est correct de ne pas reprendre « Une amplitude faible confirme un plateau » : le plateau vient ici des volumes, il n'est pas un constat à confirmer.
- La branche `NA` est testée avant `isTRUE()`, donc aucun résultat à volumes constants ne tombe dans la note « intérieur ».

## Retour

- **Statut** : complet, pour les textes soumis.
- **Preuves vérifiées** : lecture du code et des textes 1 à 5 du tableau. J'ai aussi exécuté 24 appels de `run_engine()` (B = 99) : 4 jeux de pertes, étendues relatives des volumes 0, 3,4e-7, 9e-7, 1,05e-6, 2e-6 et 1e-5. Script : `/tmp/claude-0/s/784234532199/scratchpad/m.R`.
- **Non vérifié** :
  - je n'ai pas relancé les batteries de tests ;
  - la situation « LR sous `TOL_OPTIMUM` sans p Monte-Carlo » est jugée par lecture du code. Dans mes cas hors bande à LR arrondi à 0 (« ctl » et « quasi », 1,05e-6), p_mc existait et valait 1.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun.
- **À reporter dans la surface d'impact documentaire** : `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`, ligne 15217, dit encore « reprise par le commentaire : LR = 0, borne atteinte par l'estimation ». Ce sera faux sur le code une fois #715 commitée. C'est à reprendre par `docwriter` en fin de branche, avec le cas LR > 0 sans p Monte-Carlo.
- **Constats hors périmètre** (critère ADR 0018 : aucun, mineurs) : à volumes constants, deux textes antérieurs restent affichés.
  - L'aide du profil en δ renvoie aux quantiles du LR simulé, qui sont alors tous nuls.
  - Le survol du point de la surface dit « optimum ».
- **Prochaine action recommandée** : poursuivre le circuit de #715 avec ces textes tels quels.
