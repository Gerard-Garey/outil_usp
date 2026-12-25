*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Audit léger #661 : `tests/calibration_regime_p_exactes_t8.R` et ses tests (w661, 16da61d)

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur, quatre mineurs, une question pour `actuary`. L'exécution officielle peut suivre une fois le script commité. Aucun taux n'est reporté ici.

Je n'ai rien écrit dans w661. Les essais sont sous `/tmp/claude-0/s/504854293778/scratchpad/a661/`. Le chemin `--ecrire` a tourné sur un clone commité où `R_PROTOCOLE` passait de 20000 à 300, seule neutralisation.

## Constats

**m1 (mineur) : la simulation et les plans n'ont aucun contrôle automatique.**
- Emplacement : `tests/calibration_regime_p_exactes_t8.R:318-342` (`rp_plans`, `rp_simuler`, `rp_jeu`) ; ces noms manquent à la liste du test unitaire, l. 28-30.
- Mesure 1 : `1/(2π)` remplacé par `9/(2π)` dans `rp_simuler()`. Le test unitaire donne 29 ok sur 29.
- Mesure 2 : `- 1/(2π)` remplacé par `+ 40/(2π)`, script en `--essai`. Tous les contrôles passent, code 0. Les contrôles (1) à (4) ne peuvent pas voir une erreur du modèle : (4) recalcule `y` par la même fonction, et à π vrai constant l'erreur est un facteur d'échelle.
- Le code actuel est juste, je l'ai vérifié séparément (point b).
- Correction suggérée : ajouter au test unitaire une assertion sur `rp_simuler()` contre la formule écrite à part, et une sur les δ, β, γ et volumes des quatre plans.

**m2 (mineur) : le contrôle (4) accepte `NA` des deux côtés.**
- Emplacement : l. 285-290, `rp_ecarts_identite()`.
- Mesure : huit p `NA` contre une table à `p_exacte = NA` donnent 0 écart.
- Portée réduite : si toutes les p d'une ligne manquaient, les contrôles (1) à (3) échoueraient à n = 0 pour les lignes qu'ils couvrent. T2 affiche aussi les p non finies (0 dans mon exécution).
- Correction : exiger `is.finite(p[[cle]])`, avec un cas négatif.

**m3 (mineur) : la ligne « Suite » passe des cellules sous silence.**
- Emplacement : l. 626-631.
- Scénario : une distorsion conservatrice et un écart non tranché coexistent. `rp_suites()` rend alors `conservatrices = 1` et `non_fixees = 2`, mais la branche de la l. 629 n'écrit que « distorsion conservatrice à documenter, moteur inchangé ». Une distorsion libérale sur un diagnostic est omise de même. Fondé sur la sortie de `rp_suites()` et la lecture de la branche.
- Les puces au-dessus listent bien ces cellules ; seule la phrase en gras est incomplète.
- Correction : cumuler les deux mentions. À faire avant l'exécution officielle, puisque le texte sera versé.

**m4 (mineur) : un refus tardif perd le tableau.**
- Emplacement : l. 638-646.
- Si le commit, le code ou l'état de l'arbre change pendant le calcul, le script s'arrête avant `ecrire_console(sortie(...))`. Après une vingtaine de minutes, il ne reste que `--brut`. Constat de lecture, non exécuté.
- Correction : imprimer la sortie avant les gardes finales. À défaut, ne pas toucher l'arbre pendant l'exécution.

## Points demandés

**(a) Mêmes fonctions et mêmes entrées que le moteur : conforme.**
- Lecture comparée à `usp_tests()` : aplatissement de z, r et x, partition `x > median(x)`, `plancher = 0`.
- Contrôle (4) réellement portant : avec `v = eps` au lieu de `f$z`, il échoue sur les quatre plans (code 1, « aucun tableau produit », rien d'écrit).

**(b) Simulation : conforme.**
- `rp_simuler()` est égale à βx·exp(−1/(2π) + ε/√π) sur les quatre plans.
- P1 : β = 0,7287, γ = −1,934, δ = 1. P2 à P4 : β = 0,7017, γ = −2,320, δ = 0,664 / 1 / 0. Ces valeurs sont celles de D.1.
- La partition de Smirnov est 4 contre 4 sur J1 et J2.
- Les graines sont 41000000 + rang. Un `grep` de `4100000[0-9]` dans `tests/` et `R/` ne trouve pas d'autre emploi de cette valeur.
- `--R 100 --processus 1` et les 100 premiers jeux de `--R 300 --processus 2` ont un `--brut` identique à l'octet (`cmp`). Cela confirme à la fois le préfixe et l'indépendance du nombre de processus.

**(c) Classement D.2 : conforme.**
- `rp_classer()` comparé à une réécriture indépendante par `qbeta` : 0 écart sur 8 715 cas, k = 0, k = n et réf < 2/n compris.
- Comparaisons flottantes : aucune p de rang n'approche 0,10 ou 0,05 à moins de 1,98e-4 (Bartels à 0,05). Spearman et Smirnov ont été vus sur 4 000 ordres tirés, les autres sur les 40 320. La seule égalité est Cox-Stuart à 0,125, représentable exactement et comptée en inégalité large.

**(d) Contrôles et codes retour : conforme, sauf m2.**
- n = 0 est refusé par `rp_dans_ic()` et `rp_nul()`.
- Une distorsion libérale injectée sur Durbin-Watson, ligne à verdict, rend le code 2 et les deux fichiers sont écrits.
- L'arrêt ne porte que sur le type `test` : une distorsion libérale sur un diagnostic n'arrête pas (test unitaire et mutation).
- Types lus sur le moteur : `test` pour Durbin-Watson, suites, Spearman / volume et Mann-Kendall ; `diagnostic` pour Bartels, Smirnov, Spearman / temps et Cox-Stuart.

**(e) Chemin `--ecrire` : fonctionne.**
- Arbre propre, R = 300, 2 processus : code 0 en 86 s, `.md` et `-comptes.tsv` écrits.
- Les md5 du `--brut` et du `-comptes.tsv` cités en T0 sont ceux des fichiers.
- Relance avec cibles présentes : refus, code 1.
- Durée : l'énumération a pris 46 s à 2 processus, la simulation 0,036 à 0,047 s par jeu et par processus. À 4 processus, 80 000 jeux font environ 15 minutes, plus l'énumération et le contrôle (4).

**(f) En-tête : conforme.**
- Je n'y ai trouvé aucune affirmation tirée de l'aperçu ; la valeur 0,664 vient du protocole D.1.
- Le retrait de Shapiro-Wilk à loi nulle simulée et la règle des verdicts sont exacts au regard du moteur.
- « La p reste valide comme borne » (l. 73-74) est repris de D.2 : affirmation de fond, à `actuary`.

**(g) Mutations : cinq sur six vues par le test unitaire.**

| Mutation | Vue |
|---|---|
| `p < seuil` en `p <= seuil` | oui |
| `2/n` en `1/n` | oui |
| borne libérale `3 ref/2` en `2 ref` | oui |
| arrêt sans condition de type | oui |
| Spearman / temps calculé contre x | oui |
| formule de simulation | **non** (m1) |

## Batteries exécutées
- `test_calibration_regime_p_exactes.R` : 29 ok sur 29, 29 s ajoutées à la CI.
- `test_garde_ecrasement.R` : 216 ok sur 216. Le dix-huitième script figure dans les trois listes et ses refus tombent en 0,2 s.
- Non lancées : `test_reproductibilite.R` et la concordance ; le moteur et le `.tex` ne sont pas touchés.

## Question pour `actuary`
- **Écart non tranché du côté libéral sur une ligne à verdict.** D.2 n'arrête que sur « distorsion matérielle ». Exemple construit : 620 rejets sur 10 000 pour une référence de 0,04, soit 1,55 fois la taille, est classé « écart non tranché » et sort en code 0, sans suite fixée. Est-ce voulu ? À fixer avant l'exécution officielle, pour que le critère reste antérieur au résultat.

Aucun constat hors périmètre.

## Avant de lancer l'officiel
1. Traiter m3 et la question ci-dessus ; m1, m2 et m4 sont souhaitables.
2. Commiter le script : `--ecrire` refuse un script non suivi, et T0 cite le commit.
3. Placer `--brut` hors du dépôt, dans un dossier existant.
4. Ne rien modifier dans l'arbre pendant le calcul (m4).
5. Toute correction du script est à revoir sur son diff.
