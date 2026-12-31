## Statut : complet

- **Commit** : `7f70b8172729d0b7f8a2c4794e557267c40f4157`, local, non poussé, au-dessus de `2c8763d5`.
- **Contenu** : `docs/latex/doc_tests_usp.tex`, `docs/suivi-documentation/II.md`, `docs/suivi-documentation/III-H.md`. Ni PDF ni mot-clé de fermeture.
- **Inchangés** : `\versiondoc` (5.10), `\datedoc` (31 décembre 2026), `\dateconsultation` (25 novembre 2026).
- **Hors de mon commit** : `docs/feuille-de-route.md` est modifié dans l'arbre de travail, pas par moi. Je n'y ai pas touché.

## Textes posés

**1. `sec:t8`, l. 8895-8897 et 8901** (texte dicté par `actuary`, posé mot pour mot)

- Retiré : « L'outil ne la retient pas au bord~: elle y rend conservateurs les tests d'hétéroscédasticité, de valeurs aberrantes et d'asymétrie, et y perd de la puissance (règle retenue, section~\ref{sec:calibration-mc}). »
- Posé :
  > L'outil ne la retient pas au bord~: sur J2 et J3, elle y est conservatrice en moyenne pour les huit statistiques d'hétéroscédasticité, de valeurs aberrantes et d'asymétrie (non pour Goldfeld--Quandt, qu'elle y rapproche du seuil), et elle y perd de la puissance sous les alternatives mesurées (règle retenue, section~\ref{sec:calibration-mc}).
- « celle que cette ligne retient au bord, est libéral » devient « celle que cette ligne retient au bord~1, est libéral ».
- Taux de Goldfeld-Quandt à 0,10 relus au tableau T1 bis, p marginale puis p conditionnelle :

| Bord | J2 | J3 |
|---|---|---|
| 0 | 0,0688 → 0,0946 | 0,0414 → 0,0986 |
| 1 | 0,0720 → 0,1011 | 0,0571 → 0,1005 |

- Je n'ai pas recalculé les moyennes des huit statistiques, ni la perte de puissance. Les moyennes sont reprises d'`actuary-3`.

**2. `sec:graph-mw`, l. 16625-16626** (rédaction `docwriter`)

- Retiré : « celles d'un trapèze en gardent davantage, trois au moins sur un $8\times6$, et ont toutes le leur. »
- Posé :
  > aucune colonne de facteurs d'un trapèze n'en compte qu'un~: la dernière en garde $I - J + 1 \ge 2$, soit deux sur un $8\times7$ et trois sur un $8\times6$.
- « Ont toutes le leur » n'est pas repris : le graphique est plafonné à neuf panneaux (`MAX_PANNEAUX_REGRESSIONS`), donc faux pour un grand trapèze.
- Remesuré avec `run_engine()`, B = 99, sur les troncatures de `triangle_mw.csv` (`plots_data$regressions`) :

| Triangle | n_j |
|---|---|
| 8×8 | 7 6 5 4 3 2 |
| 8×7 | 7 6 5 4 3 2 |
| 8×6 | 7 6 5 4 3 |
| 8×5 | 7 6 5 4 |

**3. Tableau 2 (`tab:conv`), ligne Smirnov, l. 9721** (rédaction `docwriter`)

- Avant : « \emph{Aucune} employée~: loi combinatoire exacte […]~; loi limite de Kolmogorov de $\lambda D$ non calculée ».
- Après :
  > \emph{Aucune} employée à $T < 200$~: loi combinatoire exacte à $T$ fini (\code{ks.test()}, sans ex \ae quo)~; loi limite de Kolmogorov de $\lambda D$ non calculée
- La borne placée en tête couvre « employée » et « non calculée ». La ligne renvoyait déjà à la fiche, qui détaille le basculement.
- Mesuré avec `ks.test()` : exact à 99×100 et 90×110 (9 900), asymptotique à 100×100 et 90×112. À T < 200, n₁n₂ reste sous 10 000, donc la phrase est exacte.

**Suivi** : trois entrées, sous `sec:t8`, `tab:conv` et `sec:graph-mw`.

## Contrôles (copie hors dépôt identique au `.tex` commité, `LC_ALL=C.UTF-8`)

| Contrôle | Avant | Après |
|---|---|---|
| Trois passes `pdflatex`, codes | 0, 0, 0 | 0, 0, 0 |
| Lignes `!`, `undefined`, `Rerun to get` | 0, 0, 0 | 0, 0, 0 |
| `Overfull` | 1 (`\vbox` de 1,28 pt) | 1 (la même) |
| `Underfull` | 1622 | 1624 |
| Pages | 509 | 509 |

- **`Underfull`** : les deux nouveaux sont dans la cellule étroite de la ligne Smirnov (l. 9721), sans débordement.
- **Table des matières** : identique, pagination neutralisée.
- **Chaîne** : pdfTeX 1.40.25.
- **`concordance_doc_moteur.R --strict`** : code 0, 0 écart.
- **`controle_doc_nd.R --bloquant`** : code 0. Liste A : 0 ; fiches en violation : 0 ; débordements en violation : 0. Un avertissement toléré, le `\vbox` ci-dessus.
- **Rendu** : p. 186-187, 207 et 366 regardées, texte lisible, rien ne déborde.

## Autres occurrences

- **Trapèze** : l'affirmation fausse ne figure nulle part ailleurs. J'ai cherché toutes les mentions de « trapèze », de « I − J + 1 » et des « dernières colonnes ». Les passages sur l'effectif de la dernière colonne disent I − J + 1 ou sont compatibles : introduction du tableau 2, `sec:boot-mw`, `sec:trapeze-niveau`, `mw:m1a`, `mw:m1d`, M3, `mw:m6sig`.
- **Smirnov, non corrigé car hors des trois passages** : le tableau 1 (`tab:nature`, ligne « Smirnov 2 éch. », l. 9238 et suivantes) porte la même imprécision.
  - « --- (non calculée) » et « Sans objet : aucune loi asymptotique calculée (\code{p\_asymptotique} à \code{NA}) » ne sont vrais qu'à T < 200.
  - `p_asymptotique` à `NA` reste vrai : au-delà, la valeur est rangée dans `p_exacte`, comme le dit la fiche.
  - Tri ADR 0018 : E5, portée nulle (diagnostic sans p-value retenue, profondeur irréaliste), comme M-3.
  - Correction possible : « --- (non calculée à $T < 200$) » et « aucune loi asymptotique calculée à $T < 200$ ». La décision vous revient.

## Relecture à prévoir (règle 9)

- Le passage 1 est un texte dicté par `actuary` : une autre consultation que son auteur doit le relire en place.
- Les passages 2 et 3 sont de moi, à revoir sur le diff.
- Aucune référence ajoutée ni retirée, aucun chiffre de résultat modifié. Le reste de la surface d'impact (index, traçabilité, décomptes, synthèse, encadrés) ne dépend pas de ces phrases et n'a pas été rouvert.
