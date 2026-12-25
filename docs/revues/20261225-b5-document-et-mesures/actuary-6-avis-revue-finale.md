> *Rédigé par l'agent actuary (IA).*

# B5 — avis sur deux points de la revue finale

Consultation du 25/12/2026, tête `ac924cd`. Rien n'est écrit dans le dépôt. Retouches : `/tmp/claude-0/s/703221029068/scratchpad/actuary-6-editions.json`, 14 remplacements, chaque `ancien` unique.

## 1. Statistique de la famille α (#665) : le constat est exact, mon texte était faux

**Mesure refaite** : 8 × 6 de `reserve2_trapeze`, colonne J−1 dégénérée à la seule tolérance (écarts de 0,9e-12), dispersion des autres colonnes multipliée par s, B = 999, tirages alignés.

| s | Écart relatif max. d'Alpha | Terme absolu max. | p d'Alpha, complet / réduit |
|---|---|---|---|
| 1 | 8,7e-11 | 1,7e-14 | 0,007 / 0,007 |
| 1e-2 | 6,5e-9 | 9,1e-15 | 0,009 / 0,009 |
| 1e-4 | 6,5e-7 | 9,2e-15 | 0,009 / 0,009 |
| 1e-6 | 6,5e-5 | 9,2e-15 | 0,009 / 0,009 |
| 1e-8 | 6,5e-3 | 9,2e-15 | 0,009 / 0,009 |
| 1e-9, graine 2 | non relevé | non relevé | **0,012 / 0,013** |

Graine 20260831, sauf la dernière ligne ; la graine 1 donne les mêmes ordres de grandeur (terme absolu de 2,0e-14 au plus). À `ac924cd`, la borne relative de 10⁻⁹ est donc fausse dès s = 1e-2.

**L'énoncé juste est absolu.** A est une moyenne pondérée d'amplitudes, donc A = (Σ′n/Σn) × (A réduite + η), où η est l'apport de la colonne J−1, positif.

- *Colonne exactement dégénérée* : η est nul à l'arrondi près, quel que soit s (écart relatif de 2,2e-16 au plus).
- *À la tolérance, à l'observé* : η est borné par l'ordre de la tolérance (les trois estimateurs sont des moyennes des mêmes facteurs). *Démontré.*
- *À la tolérance, dans les réplications* : au plus 3,5e-13 sur les trapèzes mesurés, cumuls très hétérogènes compris. *Constat, non borne.*

**Les p_mc demandent une condition.** Pour les douze autres statistiques, aucune : elles sont identiques au bit dans tous les essais. Pour Alpha, l'égalité tient tant qu'aucune réplication n'est à η près de la valeur observée. La dernière ligne du tableau montre que la condition n'est pas de pure forme. Si elle manque, seules peuvent s'écarter la p d'Alpha, la p de famille de M1, la p globale et le verdict qui en dépend.

**Portée pratique** : il faut une dispersion des autres colonnes de l'ordre de 1e-11 en relatif, sans rapport avec un triangle réel. La décision CV-7, la réduction, l'énoncé sur le niveau (σ_{J−1} = 0) et le test ne sont pas remis en cause.

**Où** : `.tex` (A1, A2), ADR 0005 (A3), `CONTEXT.md` (A4), suivi (A5, A6), commentaire du test (A7). Le commentaire du test n'était pas faux, il précisait « mesuré » ; j'y ajoute l'absence de borne générale. `CONVENTIONS.md` (« à des égalités près de l'ordre de la tolérance ») reste juste.

## 2. F1 à F5 de `regulatory` (#664)

| | Avis | Motif |
|---|---|---|
| F1 | **appliquer tel quel** | exact |
| F2 | **amendé** | voir ci-dessous |
| F3 | **appliquer tel quel** | exact |
| F4 | **amendé** | contredisait `sec:t8`, point (b) |
| F5 | **appliquer tel quel** | exact : seule la fixité des régresseurs est contredite par les données |

**F2.** Le défaut relevé est réel. Mais « il n'en va ainsi qu'à π_t constant » laisse croire que les Y_t y seraient indépendants conditionnellement à la série des volumes. C'est faux même à π_t constant, puisque x_{t+1} et y_t partagent un terme. Ce qui est vrai :

- à π_t constant, les r_t sont i.i.d. et les deux bases testent bien la même hypothèse ;
- à π_t variable, les erreurs ε_t restent indépendantes (x̄ tenu pour constant), mais les r_t ne le sont pas : leur loi dépend de x_t, donc du passé. Les deux bases ne testent plus la même hypothèse.

Le texte amendé dit les deux.

**F4.** « Non fondé en réserve n° 1 », sans réserve, contredirait `sec:t8`, qui range Durbin-Watson parmi les lignes que le mécanisme ne touche pas à δ = 1 : le seul régresseur y est la constante. Texte amendé : « en section C, à π_t constant seulement ».

Aucun désaccord de lecture du règlement : les deux amendements portent sur la statistique.

## 3. Contrôles sur une copie de `ac924cd`

| Contrôle | Résultat |
|---|---|
| Compilation | aucune erreur ni renvoi indéfini, 495 pages |
| `controle_doc_nd.R --bloquant` | code 0 |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| `test_merz_wuthrich_trapeze.R` | 166 sur 166 |
| `mw:m1d` | 12 714 caractères sur 12 800, 3 pages |
| `mw:m1id` | 3 pages |
| `fiche:durbin-watson` | 10 486 caractères sur 10 500, 3 pages, « à vérifier » |

A8 et A9 (suivi seul) ont été ajoutés après ces contrôles, qui ne lisent pas ces fichiers ; leur unicité est vérifiée.

## 4. Retouches, mot pour mot

**A1** (#665) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
est dégénérée, la batterie de tests est celle du même trapèze privé de sa dernière colonne, sous une
condition pour la seule famille~$\alpha$. À tirages égaux, les douze autres statistiques sont
identiques, à l'observé et dans chaque réplication~; celle de la famille~$\alpha$ vaut partout le même
facteur $\sum' n_j/\sum_j n_j$ (fiche~\ref{mw:m1d}) fois la somme de sa valeur sur le trapèze réduit et
d'un terme positif dû à la colonne $J-1$. Ce terme est nul, à l'arrondi près, quand les facteurs de la
colonne sont exactement égaux~; quand elle n'est dégénérée qu'à la tolérance, il est au plus de l'ordre
de $10^{-12}$ en valeur absolue (borne à l'observé, constat dans les réplications de trapèzes
construits), sans borne relative~: il pèse d'autant plus que les autres colonnes sont peu dispersées.
Il ne change aucun rang tant qu'aucune réplication n'a une statistique aussi proche de l'observée.
Sous cette condition, les p-values de Monte-Carlo, les p de famille, la p globale et les verdicts sont
ceux du trapèze réduit~; sinon, seules la p-value de la ligne de la famille~$\alpha$, la p de famille
de~M1 et la p globale peuvent s'en écarter. À tirages différents, l'égalité est en loi, sous la même
condition. C'est une propriété du calcul, non une approximation statistique~: la
```

**A2** (#665) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
sont multipliées par $\sum' n_j/\sum_j n_j$ ($\sum'$ sur les colonnes non dégénérées), à un terme
absolu près, au plus de l'ordre de la tolérance~; la p-value
de Monte-Carlo, comme la p de famille de M1 et la p globale, n'en est pas modifiée tant qu'aucune $A$
simulée n'est à cet ordre de l'observée, et la valeur restituée de $A$, diminuée, ne se lit plus
```

**A3** (#665) — `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md`. Nouveau :

```
celle de la famille α vaut Σ′n_j / Σn_j fois la somme de sa valeur sur le trapèze réduit et d'un terme positif dû à la colonne J−1, nul à l'arrondi près si la colonne est dégénérée exactement, au plus de l'ordre de 1e-12 en valeur absolue si elle ne l'est qu'à la tolérance (borne à l'observé, constat dans les réplications), sans borne relative. Les p-values de Monte-Carlo, les p de famille, la p globale et les verdicts sont ceux du trapèze réduit, **à une condition** : aucune réplication n'a une statistique de la famille α aussi proche de l'observée. Sinon, seules la p de cette ligne, la p de famille de M1 et la p globale peuvent s'en écarter. La propriété vaut aussi quand des triangles simulés sont retirés.
```

**A4** (#665) — `CONTEXT.md`. Nouveau :

```
la batterie de tests est celle du trapèze privé de cette colonne, donc son niveau aussi : exactement pour les douze statistiques autres que la famille α, et pour celle-ci tant qu'aucune réplication n'est à l'ordre de la tolérance (1e-12, en absolu) de l'observée ;
```

**A5** (#665) — `docs/suivi-documentation/II.md`. Nouveau :

```
la simulation de `sigma_boot` se faisant, elle, avec l'estimateur direct. Revue finale de B5 : « à un écart relatif de l'ordre de $10^{-9}$ au plus, sans effet sur les rangs hors d'égalités à cet ordre », faux en général, remplacé par un terme absolu et une condition sur les p-values. Mesure d'`actuary` (sans script versionné ; 8 × 6 du cas `reserve2_trapeze`, colonne J−1 dégénérée à la tolérance, dispersion des autres colonnes multipliée par s, B = 999, graine 20260831) : écart relatif maximal d'Alpha 8,7·10⁻¹¹, 6,5·10⁻⁹, 6,5·10⁻⁷ et 6,5·10⁻⁵ pour s = 1, 10⁻², 10⁻⁴ et 10⁻⁶, terme absolu d'au plus 2,0·10⁻¹⁴ ; à s = 10⁻⁹, graine 2, la p d'Alpha vaut 0,012 contre 0,013 sur le trapèze réduit, les douze autres statistiques restant identiques.
```

**A6** (#665) — `docs/suivi-documentation/III-M.md`. Nouveau :

```
La phrase plus longue de la spécification faisait passer `mw:m1id` à quatre pages. Revue finale de B5 : rubrique 6, « à un écart relatif de l'ordre de $10^{-9}$ au plus […] à des égalités près de cet ordre », faux en général, remplacé par un terme absolu de l'ordre de la tolérance (mesure : `II.md`, `sec:boot-mw`).
```

**A7** (#665) — `tests/unitaires/test_merz_wuthrich_trapeze.R`. Nouveau :

```
# cette tolerance rapportee aux autres amplitudes, 5e-11 au plus mesure sur ces
# triangles, tol = 1e-8. Pas de borne relative generale : l'ecart croit quand les
# autres colonnes sont peu dispersees ; la p_mc d'Alpha est la meme tant
# qu'aucune replication n'est a cet ecart de l'observee.
```

**F1** (#664) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
(observations non identiquement distribuées~; indépendantes et à volumes fixés en primes, à volumes prédéterminés en réserve n\textsuperscript{o}~1, §\ref{sec:t8})~; l'ordre
```

**F2** (#664) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
En primes, l'outil suppose les $Y_t$ indépendants
\emph{conditionnellement} aux $x_t$~: l'indépendance se transmet aux trois séries, et les
deux bases testent donc la même hypothèse. En réserve n\textsuperscript{o}~1, il suppose la
factorisation séquentielle (section~\ref{sec:notations}). À $\pi_t$ constant, elle rend les $r_t$
i.i.d., et la conclusion demeure~; à $\pi_t$ variable, elle ne donne l'indépendance qu'aux erreurs
$\varepsilon_t$, que les $z_t$ remplacent, et non aux $r_t$~: les deux bases n'y testent plus la même
hypothèse (section~\ref{sec:t8}). \\
```

**F3** (#664) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
les $z_t$ peut donc aussi venir d'un écart à H1, à H2 ou à l'indépendance des années (en
section~C, à la factorisation séquentielle)~: un tel
```

**F4** (#664) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
issus d'un modèle correctement spécifié, homoscédastiques et gaussiens~; régresseurs exogènes et
non aléatoires (en section~C, à $\pi_t$ constant seulement, §\ref{sec:t8}).
```

**F5** (#664) — `docs/latex/doc_tests_usp.tex`. Nouveau :

```
régresseurs fixes (modèle auxiliaire, contredit par H2
et H3, et, pour les régresseurs fixes, par la définition des données en réserve
n\textsuperscript{o}~1, §\ref{sec:t8}) &
```

**A8** (#664) — `docs/suivi-documentation/II.md`. Nouveau :

```
indépendance des $r_t$ et transmission de l'indépendance aux trois séries, qualifiées en réserve n° 1. Contrôle final de `regulatory` et avis d'`actuary` (25/12/2026) : `sec:base-residus`, ligne H4, « Les deux bases testent donc la même hypothèse » bornée aux primes et, en réserve n° 1, à π_t constant (F2) ; `tab:conv`, estimateur du maximum de vraisemblance et ligne Student / Fisher (F1, F5).
```

**A9** (#664) — `docs/suivi-documentation/III-H.md`. Nouveau :

```
l'équivalence avec des $\varepsilon_t$ i.i.d. est dite une implication, sans réciproque. Contrôle final de `regulatory` (25/12/2026) : l'écart qui déforme la loi des $z_t$ dit aussi pour la factorisation séquentielle (F3) ; `fiche:durbin-watson`, régresseurs non aléatoires bornés à π_t constant en section C (F4, amendé par `actuary`).
```

## 5. Retour

- **Statut** : `complet`.
- **Résultat** : borne corrigée et condition ajoutée ; F1, F3, F5 acceptés, F2 et F4 amendés.
- **Preuves** : *vérifié*, mesures, contre-exemple et contrôles ci-dessus ; *hypothèse*, η au plus de l'ordre de la tolérance dans les réplications d'autres trapèzes ; *non vérifié*, la fréquence de la condition manquée, négligeable sur un triangle réel par raisonnement seulement.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun. F2 et F4 amendés ne changent pas la lecture réglementaire ; `regulatory` peut les relire en routine.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : appliquer le JSON, un commit par issue (#665, #664), puis recompiler. Vaut visa pour ces retouches si elles sont appliquées telles quelles.
