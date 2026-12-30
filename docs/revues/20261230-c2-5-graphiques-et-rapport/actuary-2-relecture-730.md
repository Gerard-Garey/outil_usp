# Relecture en place des huit textes de `.TEXTES_BANDES` (#730, commit `7903387e`)

**Verdict : validé. Les huit textes sont acceptés sans changement ; aucun constat bloquant ni majeur.** Je n'en suis pas l'auteur et je ne dicte aucun texte.

## Ce qui a été exécuté

- Six calculs `run_engine()` à T = 8, graine par défaut, date de référence 2026-12-31. md5 de `R/engine.R` : `9749b198…` ; md5 de `R/display_helpers.R` : `39a304cc…`.
- Chaque graphique est rendu et regardé en base R : dispersion-niveau à 560 × 330 px, QQ-plot à 1 000 × 420 px.
- J'ai aussi lu les sous-titres plotly des six calculs et regardé au navigateur les deux graphiques du cas « régime rare ».
- Les notes du rapport figé sont lues dans le HTML généré pour cinq des six calculs (tous sauf intérieur, B = 300).

| Calcul | Variante | Bandes tracées | Texte H2 / H3 |
|---|---|---|---|
| `premium_interieur`, B = 999 | V3b | aplats (2), tirets, pointillés | 1 / 1 |
| `premium_interieur`, B = 300 | V3b | aplat ponctuel, pointillés | 2 / 2 |
| Jeu S1 de #667, B = 510 (498 tirages intérieurs retenus) | V3b | **deux aplats**, pointillés, pas de tirets | 2 / 2 |
| `premium`, B = 999 | V1, delta au bord | aplats (2) | 3 / 3 |
| `premium`, B = 300 | V1, delta au bord | aplat ponctuel | 4 / 4 |
| Volumes constants, B = 999 | V1 | H2 : aucune ; H3 : aplats (2) | aucun / 3 |

Le troisième calcul couvre le cas que l'auteur n'avait pas reproduit. C'est le plus exposé : l'aplat simultané y est visible alors que la bande à lire manque. Le texte 2 y est juste.

## Texte par texte

| Texte | Dispersion-niveau (H2) | QQ-plot (H3) |
|---|---|---|
| 1 | **Accepté** *(vérifié)*. La précision « la courbe, non les points » est nécessaire : sur `premium_interieur`, 2 points sont hors des tirets et la courbe y reste partout. | **Accepté** *(vérifié)*. « Au moins un point » correspond au taux mesuré, qui porte sur l'ensemble des points. |
| 2 | **Accepté** *(vérifié, B = 300 et régime rare)* | **Accepté** *(vérifié, mêmes cas)* |
| 3 | **Accepté** *(vérifié)*. L'aplat extérieur est bien le plus clair. | **Accepté** *(vérifié, y compris à volumes constants, où le texte ne parle pas de bord)* |
| 4 | **Accepté** *(vérifié)* | **Accepté** *(vérifié)* : un point sort de la bande ponctuelle de `premium`, le cas même où le texte évite une lecture à tort. |

**« delta estimé est intérieur »** *(vérifié, code)* : la variante V3b n'est posée que si delta n'est pas au bord et que les volumes ne sont pas constants. L'affirmation est donc toujours vraie sous les textes 1 et 2.

**« motif sous le titre du graphique »** *(vérifié)* : vrai dans tous les cas des textes 2 et 4 rendus.
- Si le motif est le même des deux côtés (B = 300), il n'est écrit qu'une fois, sans le préfixe « enveloppe conditionnelle : ». Il reste sous le titre.
- En régime rare, le préfixe est présent.
- Au navigateur, à 560 px de large, le motif est lisible et non coupé.

**Place des notes**
- Rapport figé *(vérifié, HTML)* : note en tête de l'onglet, au-dessus des graphiques. À volumes constants, aucun bloc sous H2.
- Application *(lu dans le code, non vu à l'écran)* : même place.
- H2 porte trois graphiques ; chaque texte nomme le sien, donc pas d'ambiguïté.

## « Environ un cas sur dix » : soutenu et bien qualifié

- **Appui** *(vérifié : document, l. 16082-16092, et tableau de #667 ; taux cités, non remesurés)*.
  - QQ-plot : 9,12 à 9,71 % sur trois jeux.
  - Dispersion-niveau : 9,62 et 10,07 % sur deux jeux. Sur `premium_interieur`, 8,62 % [7,77 ; 9,47], où la mesure « ne tranche pas », du côté d'une sortie plus rare.
- **Qualification juste.** « Simulées sous le modèle ajusté, à delta intérieur » est exactement le conditionnement de la mesure. Le texte ne promet rien sous le vrai modèle, que le document dit non mesuré.
- **Portée** *(hypothèse)*. L'énoncé s'affiche aussi pour des jeux non mesurés : T différent de 8, ou régime intérieur plus rare que 3 %. Il s'y appuie sur la règle (4.17), qui vise 10 % au plus, non sur une mesure.

## Une lecture à T = 8 peut-elle être trompée ?

Non sur le fond. Les textes empêchent les trois erreurs plausibles :
- lire une sortie de la bande ponctuelle, qui survient dans 41 à 51 % des cas sous le modèle ajusté ;
- choisir la bande d'après la courbe ;
- prendre l'absence de sortie pour une preuve d'adéquation.

La puissance de cette lecture reste inconnue. « Ne prouve pas l'adéquation » le couvre suffisamment.

## Constats mineurs, sans changement demandé (critère ADR 0018 : aucun)

1. **Légende du graphique dispersion-niveau.** « bande simultanée 90 % (tous les points à la fois) » est reprise du QQ-plot et peut inviter à comparer les points du nuage, alors que la bande porte sur la courbe. Elle est antérieure à #730 ; les textes 1 et 3 la corrigent explicitement.
2. **Texte 3.** Il ne dit pas comment lire une sortie de la bande simultanée, alors que le texte 1 donne le taux. C'est une omission, non une erreur : le niveau de 90 % est dans la légende, et les fiches du document donnent la lecture.
3. **Texte 2 à B < 500.** « Les bandes en aplat » est au pluriel alors qu'un seul aplat est tracé.
4. **Texte 1, dispersion-niveau.** La réserve du document sur `premium_interieur` (8,62 %) n'est pas reprise ; l'écart va dans le sens prudent.

## Retour

- **Statut** : `complet`.
- **Résultat** : huit textes acceptés, choix du texte exact dans les six calculs.
- **Vérifié** : tableau des cas, rendus base R, HTML du rapport figé, sous-titres plotly, règle de lecture du `.tex` (l. 16066-16104), fiches `fiche:qqnorm` et `fiche:spread-location`.
- **Hypothèse** : validité du « un sur dix » hors des trois jeux mesurés.
- **Non vérifié** :
  - l'onglet dans l'application Shiny en marche (`app-review`) ;
  - le cas de moins de 20 tirages intérieurs retenus, non obtenu ; d'après le code, il mène au texte 2, et le motif est alors restitué ;
  - une courbe ou un point sortant réellement de la bande en tirets : aucun de mes jeux n'en produit.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune de fond. Le quatrième texte dépasse les « trois textes » de l'issue ; je confirme qu'il est nécessaire, le texte 3 étant faux à B = 300. À signaler au mainteneur dans la PR.
- **Critères déclenchés** : aucun. Accord avec l'auteur.
- **Constats hors périmètre** : la légende du point 1, critère « aucun ».
- **Prochaine action** : consigner dans la PR que ces textes sont dictés par `actuary-1` et relus par la présente consultation. Reporter à C3 la mention de l'aide dans le paragraphe « Tracé », comme le prévoit le commit.

Aucun fichier du dépôt modifié. Mesures et rendus : `/tmp/claude-0/s/806248881350/scratchpad/actuary-2` (scripts `m.R`, `r.R`, `h.R`, `w.R` ; images dans `/tmp/claude-0/s/806248881350/scratchpad/actuary-2/png`).
