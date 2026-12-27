# Audit de version, consultation 3, complément : les fiches du `.tex` face au code du lot

*Rédigé par `audit` (IA) le 26/12/2026. Tête auditée `bc2c0a61` ; `docs/latex/`, `R/`, `app.R` et `tests/` y sont identiques à la tête de branche. Aucune écriture dans le dépôt. Complète `audit-3.md`, dont la numérotation se poursuit.*

## 1. Résultat

Les 36 fiches et les quatre têtes de section sont lues en entier. **Pour chacune, le document décrit ce que fait le code** : hypothèses, statistique, loi, méthode et sens de la p-value, p-value retenue, règle de verdict, cas d'inopérance, nom de fonction. Aucun écart ne touche σ_USP, un verdict ou une p-value retenue.

Il reste un constat, N3-6 : quatre affirmations fausses, chacune sans effet sur un résultat. S'y ajoutent cinq mineurs.

## 2. Une ligne par fiche

| Fiche | Lignes du `.tex` | Verdict |
|---|---|---|
| Pitman | 11469-11617 | conforme ; m-15 (commentaire de code) |
| Student sur la pente | 11618-11688 | conforme |
| Fisher | 11689-11757 | conforme |
| R² | 11758-11822 | conforme |
| RESET | 11823-11903 | conforme |
| Spearman, volume et temps | 11904-12013 | écart N3-6 c |
| H2, tête de section | 12189-12240 | conforme |
| Breusch-Pagan (Koenker) | 12241-12349 | conforme |
| Breusch-Pagan 1979 | 12350-12414 | conforme |
| White | 12415-12470 | conforme |
| Goldfeld-Quandt | 12471-12540 | conforme |
| Brown-Forsythe | 12541-12593 | conforme |
| Smirnov | 12594-12679 | conforme jusqu'à T = 199 ; m-13 au-delà |
| H3, tête de section | 12760-12827 | conforme |
| Shapiro-Wilk | 12828-12897 | conforme pour le code ; m-11 sur la formule rappelée |
| Shapiro-Francia | 12898-12962 | conforme |
| Anderson-Darling | 12963-13037 | conforme |
| Cramér-von Mises | 13038-13111 | conforme |
| Kolmogorov-Smirnov | 13112-13181 | conforme |
| Lilliefors | 13182-13242 | conforme |
| Jarque-Bera | 13244-13308 | conforme |
| D'Agostino | 13309-13360 | conforme |
| Anscombe-Glynn | 13361-13438 | conforme |
| H4, tête de section | 13441-13524 | conforme |
| Durbin-Watson | 13525-13616 | conforme |
| Ljung-Box (retard 2) | 13617-13685 | conforme |
| Suites sur z | 13686-13789 | conforme |
| Bartels | 13790-13888 | conforme |
| Centrage | 14090-14210 | écart N3-6 b ; m-12 |
| Variance unitaire | 14211-14311 | écart N3-6 d |
| Durbin-Watson, ratios bruts | 14312-14411 | conforme ; m-14 |
| Suites, ratios bruts | 14412-14513 | conforme |
| Stabilité, tête de section | 14514-14524 | conforme |
| sup-F | 14525-14582 | conforme |
| OLS-CUSUM | 14583-14632 | conforme |
| Grubbs | 14633-14714 | conforme |
| Rosner | 14715-14841 | conforme |
| sup-F, ratios bruts | 14970-15012 | conforme |
| CUSUM, ratios bruts | 15013-15050 | conforme |
| Grubbs, ratios bruts | 15051-15094 | écart N3-6 a ; m-14 |

La demande annonçait dix fiches pour H3 ; le document en compte neuf.

## 3. Constat

### N3-6 — Quatre affirmations des fiches sur ce que le moteur écrit ou mesure sont fausses

Retenu comme constat au titre de l'ADR 0018 (affirmation fausse du document sur le code). Importance faible : aucun résultat n'est touché.

| | Emplacement | Ce qu'écrit la fiche | Ce que fait le moteur (exécuté) |
|---|---|---|---|
| a | `.tex` l. 15087, Grubbs sur ratios bruts | la borne G ≤ 2,475 est « citée dans le commentaire de la ligne » | elle ne figure dans aucun des deux commentaires possibles (jeu de contrôle ; jeu à δ̂ intérieur) |
| b | `.tex` l. 14101-14103, centrage | « le commentaire distingue ces trois situations » : δ̂ = 1, volumes constants, δ̂ = 0 à volumes variables | deux textes seulement pour quatre jeux construits : δ̂ = 1 et volumes constants ont le même, δ̂ = 0 et δ̂ intérieur aussi |
| c | `.tex` l. 11987, Spearman à pertes constantes | le commentaire « a pour première phrase » « Pertes y_t constantes… » | sur le cas même que cite la fiche (volumes du jeu de contrôle, y = 80, B = 99), δ̂ = 1 et la première phrase est « delta estime a la borne 1… » ; celle des pertes vient ensuite |
| d | `.tex` l. 14255-14257, variance unitaire | la tolérance d'arrêt laisse Σz² − T = −5,4·10⁻⁶ | −5,15·10⁻⁸. La même fiche donne plus bas la bonne valeur (−6,4·10⁻⁹ en relatif, l. 14296 et 14303). Le commentaire du code dit que −5,4·10⁻⁶ date d'avant #63 |

- **Cause probable** : a, b et c datent d'avant la réécriture des commentaires (#514), d d'avant le réglage de l'optimiseur (#63). Les chaînes citées entre guillemets, elles, sont à jour ; ce sont les phrases qui parlent du commentaire sans le citer qui ne le sont pas.
- **Effet** : un relecteur du dossier qui confronte la table au document ne trouve pas ce qu'on lui annonce. Pour d, il lit deux précisions de convergence qui diffèrent d'un facteur cent dans une même fiche.
- **Test** : aucun ne le voit ; `concordance_doc_moteur.R` contrôle des noms et des libellés, non ce que la prose dit d'un commentaire.
- **Solutions** : (1) corriger les quatre phrases, document seul. (2) Rétablir dans le moteur les textes annoncés pour a et b : cela change des références et contredit #514. (3) Maintenir.
- **Avis** : solution 1, un commit `docs:`, avec m-11 et m-12.

## 4. Défauts mineurs

- **m-11** `.tex`, l. 12859-12860 (Shapiro-Wilk) : « μ_W et σ_W sont des polynômes en ln T ». C'est ln σ_W qui en est un. Relevé sur `shapiro.test()` pour six tailles de 12 à 320 : un polynôme de degré 2 reproduit ln σ_W à 2·10⁻¹⁵, et σ_W à 10⁻⁴ seulement. La p-value de Royston n'est pas retenue.
- **m-12** `.tex`, l. 14158 et 14160 (tableau du centrage) : t observés −5,3·10⁻¹⁶ et −8,7·10⁻¹⁷ ; le moteur actuel donne +4,0·10⁻¹⁶ et −8,2·10⁻¹⁶. Le premier contredit en signe le z̄ = +1,5·10⁻¹⁶ de la même fiche. Zéros machine : la conclusion (p = 1) tient.
- **m-13** `R/engine.R:7581-7582` (Smirnov) : `ks.test()` est appelé sans `exact`. À partir de 100 années par groupe, il rend la valeur asymptotique, que la ligne range dans `p_exacte` sous « exacte combinatoire ». Vérifié par `run_engine()` à T = 200 : 0,96707, pour 0,96841 en exact. Ligne de diagnostic, aucune p-value retenue, profondeur irréaliste.
- **m-14** `R/engine.R:8235` : le champ `loi` de Durbin-Watson et de Grubbs sur ratios bruts dit « ratios heteroscedastiques » même à π̂ constant, où les ratios sont i.i.d. La ligne voisine des suites écrit, sur le même jeu de contrôle, « pi_t constant : r_t i.i.d. ». La corriger modifie des références, sans nombre changé.
- **m-15** Commentaires de code périmés depuis #514 : `R/engine.R:4121-4125` (la p bilatérale de permutation serait dans le commentaire de la ligne : elle n'y est plus) et `8015-8018` (« quatre cas sont distingués dans le libellé » : trois).

## 5. Ce qui a été vérifié

- **Code lu** : `R/engine.R` 2821-4612 (§ 3 : statistiques, lois exactes, p-values), 4703-4995 (catalogue Monte-Carlo), 6985-8440 relu face aux fiches.
- **Textes cités** : chaque chaîne de code de 18 caractères et plus des fiches cherchée dans 842 textes produits par le moteur (31 scénarios et sept cas ajoutés : Monte-Carlo indisponible, ajustement exact, pertes constantes, T = 7, Anscombe-Glynn non définie). Aucune citation périmée.
- **Valeurs sur les deux jeux de référence** : statistiques, p-values, erreurs et planchers cités, relus dans `tests/reference/` : tous exacts.
- **Valeurs calculées** : refaites, sans écart hors N3-6 d et m-12. Pitman (4 462 et 8 515 sur 40 320, taille 0,09998), puissance enveloppe, puissances de Durbin-Watson, loi de Bartels (147 valeurs, tailles 0,0961 et 0,0470), suites, seuils de Grubbs et de Rosner, domaine d'Anscombe-Glynn (T = 34 et 35), mélange du centrage (490, 463 et 46 réplications ; 0,961 et 0,992), ajustements de Stephens (20 000 tirages : 5,0 %, 10,5 %, 4,8 %, 10,0 %), seuils de colinéarité de RESET et de White.
- **Taux tirés des mesures** : 992 nombres confrontés par script à dix-huit fichiers de `docs/tableaux/`. Tous y sont, hors les valeurs calculées ci-dessus et les constantes de formules. Limite : le script cherche la valeur, pas toujours la bonne ligne du tableau. Contrôlés un à un : le classement des puissances de normalité, J3, les parts d'ECHEC et C4.
- **Loi d'Imhof** : à π̂ variable, `dw_p_exacte()` n'est pas évaluée, comme l'écrit la fiche (compteur d'appels : 0, puis 1 à π̂ constant).

**Non établi.** Les mesures « sans script versionné » que citent les fiches (grille de 36 modèles pour les suites, volume aberrant de Pitman) ne sont pas refaites. Les notices et sources ne sont pas relues. Restent hors de cette relance, non lus en entier : l'intervalle bootstrap (l. 15475-15550) et le graphique « spread-location » (l. 16155-16450).

**Questions pour `actuary`** : aucune nouvelle.

## 6. Retour

- **Statut** : `termine` pour le périmètre de la relance.
- **Conclusion** : conforme avec réserves (N3-6).
- **Suite proposée** : N3-6, m-11 et m-12 dans un même commit `docs:` ; m-13, m-14 et m-15 au tri des mineurs.

Scripts hors dépôt : `/tmp/claude-0/s/343136038069/scratchpad/etape7/3b/` (`a1.R`, `b1.R`, `corpus.R`, `g.R`, `n1.R` à `n6.R`, `quotes.py`, `nums.py`, `nums2.py`, `pit.py`, `p1.py`).
