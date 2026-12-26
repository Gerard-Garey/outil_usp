# Audit de version, consultation 5, complément : fiches Merz-Wüthrich du `.tex` non lues au premier passage

*Établi par `audit` (IA), le 26/12/2026.* Complète `audit-5.md`. Code de `bc2c0a61` (`R/engine.R`, md5 `028bd6e01248871ea0463f594504b4e1` ; `R/`, `app.R`, `tests/` et `docs/latex/` identiques à la tête actuelle `27a4e275`). Dépôt lu seulement.

## 1. Résultat

- **Aucun constat de version nouveau** (pas de N5-4). Hypothèses, statistique, loi, méthode et sens de la p-value, p retenue, verdict, inopérance et fonction nommée concordent avec le code sur toutes les fiches lues.
- **Quatre défauts mineurs** (m-10 à m-13), **une question** pour `actuary` (Q-4).
- N5-1, N5-2 et N5-3 du rapport `audit-5.md` sont inchangés.

## 2. Une ligne par fiche

Lignes du `.tex`. « Conforme » : chaque rubrique confrontée au code, et les valeurs citées de `reserve2` relues dans la référence ou recalculées.

| Fiche ou passage | Lignes | Conclusion | Preuve principale |
|---|---|---|---|
| M2, exposant de variance (fin) | 18600-18671 | conforme | p_min 1,531·10⁻⁹, plancher 0,001, p 0,428 |
| M2, variance unitaire | 18677-18808 | conforme | 0,8074547 contre 21/26 ; écart 2,376·10⁻⁴ = N r̄²/(N−1) ; sommes par colonne 6, 5, 4, 3, 2, 1 ; « et NON 1 » omis à k = 1 (exécuté) ; trapèze N = 25, k = 5 ; tableau de #503 |
| Tête de M3 | 18815-18926 | conforme | DW 1,6195, 1,3074 (diagonale), 1,8572 (année) recalculés ; moyennes croissantes de i = 0 à 5 ; corrélations et taux égaux à `fm-mesures` et au tableau T2 de #309 |
| M3, calendaire par diagonale | 19061-19177 | conforme | n_k = 2, 3, 4, 4, 6, 5 ; une seule diagonale repérée (k = 5, P = 0,03125) ; 5×5 : deux diagonales, P = 0,25, estim 0 ; deux colonnes dégénérées : estim `NA`, commentaire cité ; `choose()` exact jusqu'à n = 53, différent à 54 ; tableau T3 de #276 |
| M3, homogénéité des résidus | 19179-19262 | conforme, sauf **m-10** et **m-11** | H = 8,179, p 0,300, χ² 0,225 ; un résidu par année à N = 7 : H = 6, diagnostic, « sans objet » |
| M3, Durbin-Watson | 19341-19397 | conforme | p 0,032 `ECHEC` ; ligne 0 × 10⁻¹⁴ : p 0,07 `ALERTE` à B = 199, p 0,100 `OK` à B = 999 |
| M3, test des suites | 19401-19512 | conforme, sauf **m-13** | Z = −0,400, p 0,374 et 0,689, p_min 3,846·10⁻⁷, `p_min_mc` `NA` ; cas n₁ = n₂ = 1 : non applicable, cause citée |
| M4, Rosner | 19691-19756 | conforme | k = 6 pour 27 résidus, k̂ = 0, commentaire égal à la phrase citée, taux du tableau T2 de #309 |
| Tête de M5, QQ-plot | 19761-19818 | conforme | résidus redressés, droite (0, 1) ; borne √(n_j − 1) tenue sur quatre triangles, à 2·10⁻¹⁶ près ; pentes et enveloppe égales à `fm-mesures` |
| M5, Shapiro-Wilk | 19820-19896 | conforme | W = 0,930281, p 0,0714 en `p_asymptotique` ; plancher 1/20 001 (exécuté) ; 0,221 et 0,109 au tableau de #119 |
| M5, Lilliefors | 19899-19950 | conforme | p 0,457 ; `NA` à n = 4, définie à n = 5 ; 0,1875 et 0,1025 au tableau de #119 |
| Niveau sur trapèze, couverture | 16947-17053 | conforme, sauf **m-12** | taux, excès et couvertures égaux au tableau de #612 ; 37,2 et 41,5 %, médianes 0,09 et 0,11 recalculées sur les valeurs brutes |
| Réemploi, synthèse de couverture | 17055-17163 | conforme | 25 lignes, 12 tests, 13 diagnostics ; 5×5 à B = 999 : corrélation inopérante, trois tests non applicables |
| Intervalle bootstrap | 15374-15548 | conforme | cinq quantiles et intervalle « basic » recalculés à l'identique ; biais 11,2, 13,9 et 11,3 % ; ẑ₀ 0,51, 0,62 et 0,56 ; L 0,5541, 0,5555 et 0,4163 ; couvertures égales aux tableaux de #305 et #387 |
| Graphique dispersion-niveau (fin) | 16123-16239 | conforme | k* 9 et 7 ; 95/999 et 96/999 ; 42,3 et 45,3 % ; 43,5 et 43,2 % ; taux ponctuel égal au rang 50 sur les cinq références lognormales |
| Régressions chain-ladder | 16241-16321 | conforme, sauf **m-11** et la phrase des l. 16318-16320, **déjà relevée** (N6-4, I-5) | cinq intervalles, quantiles de 2,015 à 6,314, seule j = 1 exclut 0 ; à K = 1, la colonne testée reste tracée (exécuté) |
| Influence et leviers | 16323-16450 | lue au premier passage | voir `audit-5.md` |

## 3. Défauts mineurs

- **m-10** (E5, portée pratique nulle) `.tex`, l. 19203-19221, contre `R/engine.R:16637-16638`. Le code ne calcule H qu'à partir de trois années et de six résidus ; la fiche ne le dit nulle part. Elle affirme au contraire qu'avec un résidu par année, H = N − 1 est restituée et la ligne posée en diagnostic. Exécuté sur un triangle 6×6 dont seule la colonne 0 n'est pas dégénérée (N = 5) : H `NA`, type « non applicable », commentaire « statistique observee non finie », H₀ ordinaire. Ni p-value ni verdict dans les deux cas. Correction : dire la condition dans la fiche.
- **m-11** (E5) `.tex`, l. 19256 et 16275 : deux phrases vraies sur un carré, écrites sans réserve. Sur le trapèze 8×6 de référence, la première ligne compte J = 5 résidus et non J − 1, et la dernière colonne de facteurs (j = 4) a trois points et un panneau (exécuté).
- **m-12** (E5) `.tex`, l. 17001-17002, pente relative sur trapèze : « rien de tel sur 8×5 ni 8×6 ». Vrai pour la classe à 0,05, seul seuil cité. À 0,10, seuil par défaut de l'outil, le tableau de #612 classe le 8×6 sous E en « écart mineur » : 0,1125 pour ρ = 0,098, excès apparié +0,0065 [0,001 ; 0,011]. Sous N, l'excès est de +0,008 [0,002 ; 0,013], classe compatible. Le 8×6 est la géométrie de `reserve2_trapeze`. La phrase finale du même point met en garde pour tout trapèze, ce qui limite l'effet.
- **m-13** `.tex`, l. 19467-19469, suites contre Durbin-Watson : « différant ailleurs d'au plus 0,04 ». Vrai si « ailleurs » désigne les cellules où l'une des deux lignes dépasse sa référence (maximum 0,040). Sur l'ensemble des 17 autres cellules, cinq dépassent 0,04, toutes à l'avantage des suites : 0,095 pour l'année atypique, 0,087 pour la cellule multipliée par 4, 0,061, 0,046 et 0,043. Correction : préciser le champ.

## 4. Question pour `actuary`

- **Q-4** (suite de m-12) : la réserve « pente relative libérale » doit-elle s'étendre au 8×6 à 0,10, ici et dans la fiche `mw:m1` (l. 17443) ? Les autres lignes classées « écart mineur » sur trapèze ne sont pas citées non plus : homogénéité de f_j sous E (0,0605 pour 0,049 sur 8×5 et 8×6, mais autant sur le carré), effet calendaire sur 8×5 sous E (0,042 pour 0,033).

## 5. Limites

- Taux de simulation : confrontés aux tableaux versés, non resimulés. Seules quelques valeurs du trapèze et des suites ont été recalculées sur les valeurs brutes ou les effectifs.
- Taux de dépassement de L (l. 15544-15546) : comparés seulement au tableau du `.tex` qui les reprend (l. 23329), égaux. Renvois de page aux articles : non vérifiés.
- Affichage plotly lu dans le code, non rendu.

Scripts et sorties : `/tmp/claude-0/s/343136038069/scratchpad/etape7/5b/` (`a1.R` à `g1.R`).
