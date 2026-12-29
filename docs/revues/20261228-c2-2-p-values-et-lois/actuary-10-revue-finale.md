> *Rédigé par actuary (IA).* Revue finale complète, volet fond, de `claude/p-values-et-lois` (PR #740, #712 à #716). Tête relue : `3346e271` ; base : `origin/main` `11efca11` ; `R/engine.R` md5 `72cb92b59a10ca68718f6bebde8f2174`. Consultation neuve, 28/12/2026.

# Revue finale de C2-2, volet fond

## Verdict : validé avec réserves

- **Moteur** : aucun constat n'exige d'y toucher. Les quatre changements sont justes et je retrouve leurs résultats par des calculs indépendants. Les visas ne sont pas rouverts.
- **Document** : quatre réserves (R1 à R4), sans effet sur un σ_USP, un verdict ou une p-value. R1 et R2 sont à poser avant le PDF. R3 et R4 sont mineures, à poser dans le même passage.
- **Interface, ADR 0003, `CONTEXT.md`** : aucune réserve.
- **Les textes de R1 à R4 sont dictés par moi** : une autre consultation les relit en place (règle 9).

## 1. Les quatre changements

| Issue | Ce qui est en cause | Nature | Verdict |
|---|---|---|---|
| #715 | LR sur δ, à volumes constants | diagnostic, aucune p-value retenue | pertinent |
| #712 | égalités dans la p de Monte-Carlo | correction d'arrondi | pertinent |
| #713 | suites avec ex æquo à la médiane | p de Monte-Carlo retirée ; p exacte gardée à π̂ constant | pertinent |
| #714 | Mann-Kendall, 13 à 49 années | p exacte à π̂ constant, sans ex æquo | pertinent |

### 1.1 #715, LR nul à volumes constants

- À volumes égaux, la vraisemblance ne dépend pas de δ : LR vaut zéro. Le petit LR de la bande de tolérance est proportionnel à l'étendue relative e des volumes.
- **Vérifié** (`c2.R`) : LR(0)/e = 3,470 de e = 3,4e-7 à 1e-4. Dans la bande, LR = 0 aux deux bornes, sans p de Monte-Carlo. Juste hors de la bande (1,05e-6), LR = 3,64e-6.
- **Vérifié** (`c.R`, B = 999) : p = 0,001 à e = 1,05e-6 et à 1e-2 ; avec 88 au lieu de 10 la dernière année, LR = 0 et p = 1. Ce sont les chiffres du document.
- Le document dit bien que la p juge le rang de LR et non sa grandeur : c'est la bonne mise en garde juste hors de la bande.

### 1.2 #712, égalités à 1e-12

- L'aplatissement commun conserve l'ordre des valeurs : la p d'une ligne ne peut que monter ou rester la même. L'affirmation du document et de l'ADR est exacte.
- **Vérifié** (`c.R`) : un comptage écrit sans `engine_aplatir_ex_aequo()` redonne toutes les p du moteur, écart 0, sur les coins 5 × 5 à 8 × 8 et deux graines. Coin 7 × 7, graine 12 : 0,042 → 0,050.
- **Vérifié** (`f.R`, graines neuves 401 à 403, triangle 8 × 8) : 43 à 46 % des p de `CorrDev` changent, au plus 0,6 % pour toute autre statistique. Conforme au document.
- **Vérifié** (`f2.R`, lognormale, un jeu simulé par valeur de T) : aucune p ne change à T = 8, 10 et 14. À T = 9, 11 et 15, 34 à 53 % des p de Smirnov changent, et d'elle seule. Smirnov est un diagnostic : aucun verdict en cause (R4).

### 1.3 #713, suites avec ex æquo à la médiane

- **Vérifié par énumération** (`a.R`) : l'ancien calcul rejetait avec probabilité 0,20 au seuil 0,10. La p minimale vaut 0,2 à T = 8, 0,0571 à T = 9 et 10, 0,0159 à T = 11 et 12. Le document, l'ADR et `CONTEXT.md` donnent ces valeurs.
- **Vérifié par `run_engine()`** (`b.R`) :

| Cas | Ligne sur z | Ligne sur ratios bruts |
|---|---|---|
| T = 8, π̂ variable, α = 0,10 | p de Monte-Carlo gardée | test inopérant |
| T = 8, π̂ variable, α = 0,25 | p de Monte-Carlo gardée | test sans p-value retenue |
| même volume et même ratio deux années | diagnostic | test inopérant |
| T = 8, volumes constants | test inopérant, p exacte 0,2 | diagnostic R15 |
| T = 12, volumes constants | `ECHEC`, p exacte 0,0159 | diagnostic R15 |

- À T = 8 et α = 0,10, aucun verdict fondé n'est perdu. Dès T = 9, il peut l'être ; le document le dit comme une perte d'information.

### 1.4 #714, Mann-Kendall jusqu'à 49 années

- **Vérifié** (`mk_exact.py`, `a.R`) : loi de S recalculée en entiers exacts par une autre récurrence, elle-même contrôlée par énumération à n = 6 et 7. Pour 13 valeurs de T de 8 à 49 et toutes les valeurs de S, l'écart relatif maximal est de 9e-16. La p minimale vaut 2/T!.
- **Vérifié** sur 400 séries de 13 à 49 années : même écart. Contre `cor.test()`, 1e-7 au plus en relatif ; les tests du dépôt fixent 1e-8 sur leurs cas.
- À T = 50, ou avec un ex æquo même à 1e-13 près : pas de p exacte. Le champ `loi` et le commentaire nomment la bonne raison (`b.R`).
- **Limite, dite par le document** : pour des ratios échangeables, la loi est exacte. Le niveau sachant π̂ estimé constant n'est mesuré qu'à T = 8. La p de Monte-Carlo remplacée avait la même limite.

**Mann-Kendall avec ex æquo.** La p de Monte-Carlo reste retenue. Elle compare un Z observé avec ex æquo à des Z simulés sans : le même défaut de principe que pour les suites, mais avec un effet bien plus faible. Taux de rejet sous des ordres équiprobables, à T = 8, par énumération des 8! ordres (`e.R`, recoupé pour Mann-Kendall par `d.R`, qui passe par la loi de S) :

| Ex æquo dans r | Mann-Kendall, 0,10 / 0,05 | Spearman, 0,10 / 0,05 |
|---|---|---|
| aucun | 0,061 / 0,031 | 0,096 / 0,046 |
| une paire (7 positions) | 0,080 / 0,042 | 0,105 à 0,106 / 0,052 |
| deux paires (15 positions) | 0,103 / 0,057 | 0,105 à 0,108 / 0,049 à 0,052 |
| un triplet (6 positions) | 0,073 / 0,037 | 0,101 à 0,104 / 0,047 à 0,051 |

À T = 13, deux paires donnent 0,127 contre 0,100 sans ex æquo. L'approximation est acceptable à T = 8 et rien n'est à changer dans le moteur. Mais le document ne le dit pas (R2).

### 1.5 #716, marge d'équivalence

La marge est écrite telle que saisie, à six chiffres significatifs. L'aide dit la loi de Student approchée dans les deux cas : conforme à la fiche du test et au libellé du moteur.

## 2. Réserves sur le document

Lignes de `docs/latex/doc_tests_usp.tex` à `3346e271`. Les six remplacements, posés sur une copie, passent `pdflatex -draftmode` sans erreur (une passe). Les deux fiches touchées restent sous 10 500 caractères : 10 426 pour `fiche:suites-ratios-bruts`, 10 481 pour `fiche:suites-wald-wolfowitz`.

### R1. Renvois de preuve, `fiche:suites-ratios-bruts`, rubrique 5 (mineure, déjà connue)

- `test_regimes_p_exactes.R` vérifie le test sans p-value retenue (assertion de la ligne 202, bootstrap fictif). Le test inopérant est vérifié dans `test_ex_aequo.R` (ligne 476, `run_engine()`, p_min = 0,2).
- **Second endroit à corriger avec le premier** : seize lignes plus bas, « (même fichier de tests) » deviendrait ambigu dès que deux fichiers sont cités.

Ligne 14533, remplacer
```latex
alors un test sans p-value retenue, ou inopérant (ci-dessus~; vérifié par
\code{tests/unitaires/test\_regimes\_p\_exactes.R}).
```
par
```latex
alors un test sans p-value retenue (vérifié par
\code{tests/unitaires/test\_regimes\_p\_exactes.R}) ou inopérant (ci-dessus~; vérifié par
\code{tests/unitaires/test\_ex\_aequo.R}).
```
Ligne 14549, remplacer
```latex
règle~R15 disent seuls l'absence de p-value retenue (même fichier de tests).
```
par
```latex
règle~R15 disent seuls l'absence de p-value retenue
(\code{tests/unitaires/test\_regimes\_p\_exactes.R}).
```

### R2. Ex æquo des autres tests de rang, `sec:ex-aequo` (modérée)

- **Incohérence apparente** : le document écrit, pour les suites et Cox-Stuart, qu'une p de Monte-Carlo « ne serait celle d'aucun test » parce que les simulations n'ont pas d'ex æquo. Il retient pourtant cette p pour Mann-Kendall et Spearman dans la même situation, sans un mot. Un relecteur externe le relèvera.
- L'avis source (`actuary-6-questions-audit.md`, § 3) demandait de dire ce constat ; il n'est pas entré au document.
- **Phrase inexacte au même endroit** : la p de Monte-Carlo y est dite « retenue » pour Smirnov, qui est un diagnostic par décision.

Ligne 4519, remplacer
```latex
la p-value de Monte-Carlo étant retenue~; pour Cox--Stuart, statistique
```
par
```latex
la p-value de Monte-Carlo restant calculée (paragraphe précédent)~; pour Cox--Stuart, statistique
```
Après la ligne 4500 (« …seraient confondues, et sa p-value augmentée. »), ajouter un paragraphe :
```latex

\emph{Ex \ae quo et p-value de Monte-Carlo des tests de rang.} Avec des ex \ae quo dans $r_t$, la
p-value de Monte-Carlo de Mann--Kendall et de Spearman ratio contre volume, retenue quand la ligne est
un test, compare une statistique observée avec ex \ae quo à des statistiques simulées sans, les
réplications étant tirées d'une loi continue~: c'est une approximation. À la différence des suites avec
ex \ae quo à la médiane et de Cox--Stuart, où elle n'est pas calculée, son effet est limité à $T = 8$.
Sous des ordres équiprobables, avec une paire, deux paires ou un triplet d'ex \ae quo, le taux de rejet
au seuil $0{,}10$ va de $0{,}073$ à $0{,}103$ pour Mann--Kendall et de $0{,}101$ à $0{,}108$ pour Spearman,
contre $0{,}061$ et $0{,}096$ sans ex \ae quo, et $0{,}20$ pour les suites (énumération exacte des $8!$
ordres, hors moteur, sans l'erreur de Monte-Carlo). Ce constat ne se transpose pas à un autre $T$~: à
$T = 13$, deux paires donnent $0{,}127$ pour Mann--Kendall, contre $0{,}100$ sans ex \ae quo (calcul exact
sur la loi de $S$).
```

### R3. `fiche:suites-wald-wolfowitz`, rubrique 5 (mineure)

« Seule la p-value de Monte-Carlo est calculée » est faux depuis #713 quand des ratios sont à égalité à la médiane.

Lignes 13822-13823, remplacer
```latex
$z$. Hors des deux conditions, seule
la p-value de Monte-Carlo est calculée~;
```
par
```latex
$z$. Hors des deux conditions, seule
la p-value de Monte-Carlo peut l'être~;
```

### R4. `sec:lecture-conjointe` (mineure)

« Ne change la p-value d'aucune statistique » est vrai des deux références, toutes deux à T = 8. Sans le dire, la phrase laisse croire la méthode lognormale insensible, alors que Smirnov change à T = 9, 11 et 15.

Lignes 20383-20384, remplacer
```latex
méthode lognormale, la même épreuve sur les réplications des références \code{premium} et
\code{premium\_interieur} ne change la p-value d'aucune statistique.
```
par
```latex
méthode lognormale, la même épreuve sur les réplications des références \code{premium} et
\code{premium\_interieur} ($T = 8$) ne change la p-value d'aucune statistique~; sur un jeu simulé à
chacun des $T = 9$, $11$ et $15$, elle change celle de Smirnov seule, diagnostic qui n'est membre d'aucune
famille.
```

## 3. Le reste du document

- **Statut des p-values** : juste et cohérent entre les deux tableaux de « Nature des p-values et validité à T = 8 », l'inventaire, le tableau des p minimales et les fiches. Mann-Kendall y est exacte à π̂ constant, T ≤ 49 et sans ex æquo ; les suites sur z, exactes à π̂ constant, Monte-Carlo sinon, diagnostic si celle-ci manque ; les suites sur ratios bruts, Monte-Carlo à π̂ variable ou aucune.
- **Ancienne borne T ≤ 12** : aucune trace restante dans le document, le code, `CONTEXT.md` ou le README.
- **Règle commune en tête de `sec:h4`** : conforme au moteur dans les cinq configurations du § 1.3.
- **Mesures faites avec l'ancien comptage** : signalées comme telles, avec le sens de l'effet. Correct.
- **ADR 0003 et `CONTEXT.md`** : exacts et cohérents entre eux.
- **Interface** : la note de la surface à volumes constants dit δ non identifié, sans mention de bord ; vérifié par appel de `note_surface()`.

## 4. Mineurs déjà écartés

Aucune gravité à revoir. Le champ `loi` des suites sur ratios bruts (« -> Monte-Carlo » sans p de Monte-Carlo) reste mineur : le commentaire de la ligne dit en clair que cette p est indisponible.

## Retour

- **Statut** : `complet`.
- **Vérifié par exécution** : § 1, scripts `a.R`, `b.R`, `c.R`, `c2.R`, `d.R`, `e.R`, `f.R`, `f2.R`, `mk_exact.py`, dans `/tmp/claude-0/s/124456526546/scratchpad/actuary-final/`. Ils se lancent depuis la racine du dépôt ; `a.R` lit la sortie de `mk_exact.py` (`mk_exact.csv`) au chemin de la session. Compilation d'essai des remplacements.
- **Vérifié par lecture** : diff complet de `R/` et `app.R`, du `.tex` dans son contexte, de l'ADR 0003 et de `CONTEXT.md` ; les deux fichiers de tests de R1.
- **Non vérifié** : batteries et concordance (volet `audit`) ; p de famille de M3 et p globale de l'exemple à T = 12 (0,320 et 0,083), reprises des pièces ; étendue en pages des fiches après la pose ; rendu au navigateur.
- **Hypothèse** : les taux du § 1.4 supposent des ordres équiprobables, donc π̂ constant.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : la reprise de `docwriter` issue de la validation du document est consommée. Poser R1 à R4 relève du rappel borné admis après la revue finale (ADR 0010, annotation du 23/12/2026).
- **Critères déclenchés** : aucun changement de résultat, aucun désaccord avec un agent ou un ADR.
- **Constats hors périmètre** : aucun à garder. Pour mémoire (critère « aucun ») : la loi exacte de S avec ex æquo se calcule facilement (`d.R`) ; l'employer serait une évolution, non une correction.
- **Prochaine action** : rappel borné de `docwriter` sur R1 à R4, relecture en place par une autre consultation, puis PDF.
