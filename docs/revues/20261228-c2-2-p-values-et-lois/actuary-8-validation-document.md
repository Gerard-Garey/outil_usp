# Validation du diff du `.tex` (C2-2) et second regard sur les textes dictés

## Verdict : validé sous réserves

- J'ai relu tout le diff `3e002a68..d5727610` dans son contexte et contre `R/engine.R` (md5 `72cb92b5…`, vérifié).
- Aucun chiffre remesuré n'est faux. Aucun σ_USP ni verdict n'est en cause.
- Il y a huit réserves. Les six premières (R1 à R6) sont à lever avant le PDF. R7 et R8 sont mineures, à poser dans la même reprise.
- **Les remplacements ci-dessous sont dictés par moi.** Une autre consultation doit les relire en place ; je ne les valide pas.

## Réserves (lignes du `.tex` à `d5727610`)

**R1. `fiche:mann-kendall`, rubrique 7, fin de l'alinéa « Pertinence à $T = 8$ » (ligne 12133). Exactitude surestimée.**
- « À $T > 8$, seule la loi sous $H_0$ est établie, à $\hat\pi_t$ constant » contredit la phrase qui précède et `sec:base-residus`.
- Sachant $\hat\pi_t$ constant, le taux à $T = 8$ va de 0,0173 à 0,1061 selon l'ordre des volumes, pour une taille de 0,0610. Or #714 fait retenir cette p-value exacte de $T = 13$ à $49$.

Remplacer la dernière phrase par :
```latex
Puissance et niveau n'ont été mesurés qu'à $T = 8$~; à $T > 8$, seule est établie la loi de $S$ pour des
$r_t$ échangeables~: l'écart du niveau à cette loi, sachant $\hat\pi_t$ constant, n'y est pas mesuré.
```

**R2. `sec:nature`, point (ii) (lignes 8391-8392). Faux dans le cas principal.**
- Le texte dit que la ligne sans aucune p-value « reste de type test ».
- À $T = 8$ et $\alpha = 0,10$, `run_engine()` rend la ligne sur $u_t$ en test inopérant (`inoperant = TRUE`, `p_min = 0,2`). `sec:h4` et la fiche le disent bien ; le point (ii) les contredit.

Remplacer « `--- reste de type test, sans p-value retenue ni verdict (\code{INFO}, sens conservé)` » par :
```latex
--- reste de type test, hors le cas $p_{\min} \ge \alpha$, que la règle~R1 bascule en test inopérant
(point~(i)), sans p-value retenue ni verdict (\code{INFO}, sens conservé)
```

**R3. Tête de `sec:h4` (lignes 13579-13580). Faux pour Merz-Wüthrich, que la règle dit couvrir.**
- Les réplications y viennent d'un rééchantillonnage de résidus, non d'une loi continue. `mw:m3runs` admet d'ailleurs une réplication à ex æquo.

Remplacer « l'observé compte moins de signes que les réplications, tirées d'une loi continue, et » par :
```latex
l'observé compte moins de signes que les réplications, tirées d'une loi continue en méthode lognormale
(résidus rééchantillonnés en méthode Merz--Wüthrich~: fiche~\ref{mw:m3runs}, rubrique~5), et
```

**R4. `mw:m3cor`, rubrique 7 (lignes 19407-19409). Base du chiffre absente.**
- La « baisse attendue inférieure à 0,002 » est une hypothèse de l'avis source : il transpose aux triangles de la calibration une mesure faite sur le bootstrap. Le document ne le dit pas.
- Sur 24 graines, j'obtiens −0,0005 en moyenne à 0,10, et −0,002 sur deux graines. « Inférieure à 0,002 » ne tient donc qu'en moyenne.

Remplacer de « sous $H_0$, sur un triangle » à la fin du passage par :
```latex
chaque réplication du triangle de contrôle $8 \times 8$ étant prise à son tour comme observée
($B = 999$, 24~graines, constat de simulation sans script versionné), la baisse à $0{,}10$ est de $0{,}0005$
en moyenne et d'au plus $0{,}002$ selon la graine, sous l'erreur type de simulation ($0{,}0067$ pour un taux
de $0{,}10$ et 2\,000 triangles). Elle n'est mesurée ni sous les lois N, E et A, ni pour les puissances~;
taux non remesurés.
```

**R5. `sec:calib-mc-mw` (lignes 21717-21722). Portée fausse.**
- « Les taux de `CorrDev` ont été mesurés avec un comptage exact au bit » laisse croire que les autres ne l'ont pas été. Tous l'ont été.
- Seule `CorrDev` y est sensible : 41 à 45 % de ses p-values changent, contre au plus 0,6 % pour toute autre statistique.
- La clause sur les puissances est sans objet dans ce paragraphe.

Remplacer de « Les taux de `CorrDev` » à « pour les puissances. » par :
```latex
Tous ces taux ont été mesurés avec un comptage des égalités exact au bit, et non à la tolérance de la
section~\ref{sec:ex-aequo}. La tolérance ne pouvant qu'augmenter la p-value d'une ligne, elle ne peut que les
abaisser. Parmi les statistiques courantes, seule \code{CorrDev} y est sensible~: sur les réplications du
triangle de contrôle prises comme observées, sa p-value change dans environ quatre cas sur dix, celle de toute
autre statistique dans moins d'un cas sur cent (ampleur et conditions~: fiche~\ref{mw:m3cor}, rubrique~7).
Taux non remesurés.
```

**R6. `sec:lecture-conjointe`, passage E (lignes 20370-20375). Incomplet et sans source.**
- Les puissances Merz-Wüthrich de M1, M3 et de la ligne globale, citées plus bas, ont le même ancien comptage.
- Rien n'est dit de la méthode lognormale, dont les taux sont dans le même paragraphe. Mesuré : aucune p-value n'y change.

Remplacer tout le passage par :
```latex
En méthode Merz--Wüthrich, ces taux et les puissances données plus bas ont été mesurés avec un comptage des
égalités exact au bit. La tolérance de la section~\ref{sec:ex-aequo} peut faire varier une p de famille ou la
p globale dans les deux sens, les simulations changeant de rang elles aussi. Constat de simulation, sur le
triangle de contrôle $8 \times 8$ ($B = 999$, graines 1 à 10, chaque réplication prise à son tour comme
observée, sans script versionné)~: la p de famille de M3 change dans environ un cas sur cinq, d'au plus
$0{,}04$, sans que le taux de rejet change aux seuils $0{,}10$ et $0{,}05$. Taux et puissances non remesurés. En
méthode lognormale, la même épreuve sur les réplications des références \code{premium} et
\code{premium\_interieur} ne change la p-value d'aucune statistique.
```

**R7 (mineure). Tête de `sec:h4` (ligne 13584). Ambiguïté sur les deux lignes.**
- « La ligne, sur $z_t$ comme sur $u_t$, n'a pas de verdict » peut se lire comme la perte des deux lignes.
- Avec deux ratios égaux à volumes différents, seule la ligne sur $u_t$ perd son verdict. La ligne sur $z_t$ garde le sien (mesuré : `OK`, p = 0,83, $T = 8$, $B = 199$).

Remplacer « sur $z_t$ comme sur $u_t$. À $\hat\pi_t$ constant, la » par :
```latex
sur $z_t$ comme sur $u_t$, chaque série étant jugée sur ses propres égalités~: à $\hat\pi_t$ variable, deux
ratios égaux à volumes différents ne donnent pas en général deux $z_t$ égaux, et la ligne sur $z_t$ garde alors
sa p-value. À $\hat\pi_t$ constant, la
```

**R8 (mineure). Deux phrases inexactes sur le code.**
- Lignes 12101-12102 : `MENTION_MK_HORS_LOI_EXACTE` ne dit pas que la p-value de Monte-Carlo est retenue. Remplacer « et le commentaire le dit en tête, après la mention de régime s'il y en a une » par :
```latex
et le commentaire dit en tête que la p-value exacte n'est pas attribuée, après la mention de régime s'il y en a
une
```
- Ligne 14528 (`fiche:suites-ratios-bruts`, 10 318 caractères) : remplacer « alors un test sans p-value retenue (vérifié par » par :
```latex
alors un test sans p-value retenue, ou inopérant (ci-dessus) (vérifié par
```

## Traçabilité du passage E

**Un relevé dans `docs/tableaux/` n'est pas nécessaire. Le suivi seul ne suffit pas non plus.**
- Le document doit porter la mention « sans script versionné », déjà employée trois fois (lignes 13453, 13846, 15676), avec les conditions de la mesure. R4 et R6 le font.
- Motif : la mesure est annexe et ne fonde aucun verdict. Ses conditions suffisent à la refaire, et trois scripts distincts concordent.
- Au suivi (`III-M.md`, ligne 468), ajouter que `ana.R` et `scan2.R` lisent des chemins de session (`/tmp/…`) et que `m3b.R` lit `ana.R` : aucun ne se relance tel quel depuis le dépôt. Y consigner aussi les mesures de R4 et R5.

## Textes dictés

| Issue | Acceptés tels que posés | Acceptés après réserve |
|---|---|---|
| #715 | A, B, C, D, E, scission de A et C comprise | – |
| #712 | A, B, C | D (R4, R5), E (R6) |
| #713 | D1 à D5, D7, D9 à D12 | D6 (R2), D8 (R3, R7) |
| #714 | D13 à D17 | D18 (R8), D19 (R1) |

**Adaptations**
- **#715 A et C** : la règle et la lecture restent dans la fiche, le constat est à `sec:volumes-constants`. Le renvoi est juste et rien n'est perdu.
- **D8 déplacé en tête de `sec:h4`** : conforme aux conventions (règle commune à trois fiches). J'ai vérifié les compléments par `run_engine()` :
  - $\hat\pi_t$ variable : diagnostic sur $z_t$ ; sur $u_t$, test inopérant à $T = 8$, test sans p-value retenue à $T = 9$ et $10$ ;
  - $\hat\pi_t$ constant : test inopérant sur $z_t$ à $T = 8$, p-value exacte retenue à $T = 10$ et $13$, diagnostic R15 sur $u_t$.
- **D10, D11, D13, D17** : fidèles au code.

**Ajouts non dictés** : acceptés (index, inventaire, tableaux 1 et 2, `sec:verif`, tableau des graphiques, « est la même dans les deux mesures »). Seule l'ancienne phrase « ou inopérant » de R8 y touche.

**Textes retirés** : aucune information utile à un relecteur de l'ACPR n'est perdue.
- Les valeurs de l'exemple J1 restent au tableau de `fiche:rv-delta`.
- `ok = TRUE` reste à `sec:controles` (ligne 5214), et les champs à `NA` sont à l'index.
- Les trois détails non consignés au suivi ne demandent rien.

**Exact / approché / simulé** : la distinction est tenue partout, sauf en R1 et R4.

## Preuves

**Vérifié par exécution** (scripts `a.R` à `d.R` dans `/tmp/claude-0/s/784234532199/scratchpad/act7/`)
- LR(0)/e : 3,470 de e = 3,4e-7 à 1e-4. LR = 1,18e-6, 3,12e-6 et 3,64e-6 aux trois points cités. `p_mc` = 0,001 à e = 1,05e-6 et à 1e-2. Avec 88 au lieu de 10 : LR = 0, p = 1.
- M3, 12 graines neuves (101 à 112) : 17 à 26 % de p changées, hausse d'au plus 0,040, aucune décision modifiée à 0,10 ni à 0,05.
- `CorrDev`, 24 graines (101 à 112, 201 à 212) : baisse moyenne de 0,0005 à 0,10, extrême de 0,002 ; extrême de 0,001 à 0,05.
- Autres statistiques Merz-Wüthrich, 12 graines : au plus 0,6 % de p changées (`KruskalAcc`).
- Lognormale (`premium`, `premium_interieur`, `reserve1`, toutes les colonnes de `stats_boot`) : 0 changement.
- Mann-Kendall à $T = 50$, $\hat\pi_t$ variable : ordre des mentions et champ `loi` conformes.

**Vérifié par calcul** : 4/20, et les p minimales des suites avec ex æquo de $T = 8$ à $12$.

**Vérifié par lecture** : `usp_lr_delta()`, `engine_p_mc()`, `.engine_minp_rangs()`, règle R1, suites, Mann-Kendall, `note_surface()`.

**Non vérifié**
- Compilation, étendue des fiches en pages et concordance `--strict` après la reprise : à refaire par `docwriter`.
- Loi exacte de Mann-Kendall contre l'arithmétique entière : lue dans les tests, non relancée.
- Effet de la tolérance sous les lois N, E et A, et sur les puissances.

## Retour

- **Statut** : `complet`.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : aucune pour le mainteneur.
- **Critères déclenchés** : validité à $T > 8$ de la p-value exacte de Mann-Kendall sachant $\hat\pi_t$ constant, non mesurée. R1 le fait dire au document. Cela ne remet pas en cause le visa de #714 : à $\hat\pi_t$ constant, la p-value de Monte-Carlo qu'elle remplace estime la même quantité et a la même limite.
- **Constats hors périmètre** (critère « aucun », mineurs, à écarter) :
  - au point (i) de `sec:nature`, « ou non simulée » vise un cas que `add()` refuse ;
  - la synthèse (ligne 23547) ne cite pas le cas des ex æquo à la médiane.
- **Prochaine action** : une reprise unique de `docwriter` bornée à R1-R8 et au suivi, puis relecture de son diff par une autre consultation d'`actuary`.

