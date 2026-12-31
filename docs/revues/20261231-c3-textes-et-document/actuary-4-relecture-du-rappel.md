> *Rédigé par l'agent actuary (IA), consultation neuve, 31/12/2026. Lecture seule : rien n'a été écrit dans le dépôt ni sur GitHub.*

# C3 : relecture en place de `7f70b817` et des deux textes de `00ce8c38`

## Verdict : **validé, sans réserve**

Aucun passage n'est faux ni trompeur. Aucun ne contredit les phrases voisines.

| Texte | Verdict |
|---|---|
| `sec:t8`, p conditionnelle au bord (dicté) | **validé** |
| `sec:t8`, « retient au bord 1 » (dicté) | **validé** |
| `sec:graph-mw`, panneaux d'un trapèze | **validé** |
| Tableau 2 (`tab:conv`), ligne Smirnov | **validé** |
| Entrées de suivi (`II.md`, deux ; `III-H.md`, une) | **validées** |
| ADR 0001, puce Mann-Kendall / Cox-Stuart (dicté) | **validé** |
| `CONTEXT.md`, « et à π̂_t constant » (dicté) | **validé** |

## 1. `sec:t8`

**Niveau aux bords.** Moyennes recalculées depuis le tableau T1 bis, au seuil 0,10. Les huit statistiques sont Breusch-Pagan (deux formes), Goldfeld-Quandt, Brown-Forsythe, Grubbs (z_t et ratios bruts), D'Agostino et Jarque-Bera.

| Bord | Moyenne des huit, marginale → conditionnelle | Goldfeld-Quandt |
|---|---|---|
| J2, bord 0 | 0,0990 → 0,0834 | 0,0688 → 0,0946 |
| J2, bord 1 | 0,0987 → 0,0731 | 0,0720 → 0,1011 |
| J3, bord 0 | 0,1006 → 0,0750 | 0,0414 → 0,0986 |
| J3, bord 1 | 0,0985 → 0,0707 | 0,0571 → 0,1005 |
| J1, bord 0 | 0,0868 → 0,0859 | 0,0763 → 0,0935 |
| J1, bord 1 | 0,1074 → 0,0946 | 0,1035 → 0,0834 |

- « Conservatrice en moyenne sur J2 et J3 » est exact. Ces moyennes redonnent les 0,071 à 0,083 et 0,099 à 0,101 de `sec:calibration-mc`.
- « Non pour Goldfeld-Quandt, qu'elle y rapproche du seuil » est exact aux quatre bords de J2 et J3, à 0,10 comme à 0,05.
- Limiter la phrase à J2 et J3 est justifié : sur J1, Goldfeld-Quandt s'écarte du seuil au bord 1.
- Les taux voisins de Breusch-Pagan studentisé et de Mann-Kendall sont ceux du tableau, intervalles compris. La parenthèse sur J1 (0,128 → 0,110) ne contredit plus la phrase générale.

**Puissance.** Moyenne des huit statistiques, réplications au bord seulement, recalculée depuis `20261010-issue229-p-conditionnelle-puissance-brut.tsv` (seuil 0,10).

| Alternative | Réplications au bord | Marginale → conditionnelle |
|---|---|---|
| Hétéroscédasticité, k = 0 | 933 | 0,193 → 0,159 |
| Hétéroscédasticité, k = 3 | 924 | 0,217 → 0,173 |
| Contamination, λ = 3 | 857 | 0,256 → 0,219 |
| Contamination, λ = 4 | 892 | 0,399 → 0,362 |
| Asymétrie, ν = 4 | 782 | 0,195 → 0,166 |
| Asymétrie, ν = 2 | 814 | 0,268 → 0,228 |

- La perte est présente sous les six alternatives, et aussi au seuil 0,05. « Perd de la puissance sous les alternatives mesurées » est donc exact en moyenne.
- Elle n'est pas uniforme : quelques statistiques gagnent (Goldfeld-Quandt sous ν = 4, de 0,093 à 0,105). La phrase ne prétend pas le contraire.

**« Bord 1 » pour Mann-Kendall.** Exact : le moteur n'attribue la p exacte qu'à π̂_t constant (`p_ex_si_pi_constant()`). La référence `premium_interieur` le montre : p exacte `NA`, p de Monte-Carlo retenue (0,83).

## 2. `sec:graph-mw`

- `mw_plots_data()` prend les années i = 0 à I − j − 1 : n_j = I − j. La dernière colonne de facteurs, j = J − 1, compte donc I − J + 1 points. Sur un trapèze (I > J), cela fait au moins 2.
- **Mesuré** par `run_engine()` sur trois triangles construits :

| Format | n par panneau | Dernière colonne de facteurs |
|---|---|---|
| 8 × 8 | 7, 6, 5, 4, 3, 2 | un seul point, sans panneau |
| 8 × 7 | 7, 6, 5, 4, 3, 2 | deux points, panneau présent |
| 8 × 6 | 7, 6, 5, 4, 3 | trois points, panneau présent |

- Le retrait de « ont toutes le leur » est justifié : l'affichage se limite à neuf panneaux.

## 3. Tableau 2, ligne Smirnov

- Le moteur appelle `ks.test()` sans l'argument `exact`. R 4.3.3 emploie la loi exacte tant que n₁n₂ < 10 000. À T < 200, n₁n₂ vaut au plus 99 × 100 = 9 900 : la loi limite n'y est jamais employée.
- **Mesuré** : méthode « Exact » à 99/100, « Asymptotic » à 100/100.
- Le texte s'accorde avec `fiche:smirnov` (« à partir de 100 années par groupe »).

## 4. ADR 0001 et `CONTEXT.md`

- **Références** `premium`, `premium_interieur` et `reserve1` :

| Ligne | Type | Motif |
|---|---|---|
| Mann-Kendall | test | – |
| Spearman contre temps | diagnostic | par décision (`inoperant = FALSE`) |
| Cox-Stuart | diagnostic | règle R1 (`inoperant = TRUE`, p_min = 0,125) |

- Le commentaire du moteur dit bien que Cox-Stuart a la même alternative que Mann-Kendall. La puce est exacte et s'accorde avec le reste de l'annotation.
- **`CONTEXT.md`** : la condition ajoutée est celle de `sec:t8`, point (b). Elle est nécessaire pour les z_t et sans effet pour les lignes sur ratios. La suite de la phrase reste juste.

## 5. Facultatif, une ligne chacun, sans suite nécessaire

- `sec:t8` : la puissance n'est mesurée que sous le modèle ajusté de J2, alors que la phrase s'ouvre sur « sur J2 et J3 » ; la section citée le précise.
- ADR 0001 : à π̂_t variable, R1 lit p_min_mc et non p_min (0,149 sur `premium_interieur`) ; la conclusion est la même.

## Retour

- **Statut** : `complet`.
- **Vérifié** : tableaux T1 bis et de puissance recalculés, code du moteur lu, trois références lues, trois triangles et deux appels de `ks.test()` exécutés.
- **Hypothèses** : aucune.
- **Non vérifié** : compilation, rendu des pages, concordance entre documentation et moteur.
- **Informations manquantes** : aucune.
- **Textes dictés par moi** : aucun.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun. Pas de changement de résultat.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : commit du PDF.

Scripts dans `/tmp/claude-0/s/234318470667/scratchpad/` : `m.py`, `p.py`, `r.R`, `r2.R`, `r3.R`, `t.R`.
