> *Rédigé par l'agent actuary (IA).*

# #667 — lecture de la mesure officielle ; textes définitifs de #665 et #667 ; avis sur K7

Consultation du 25/12/2026, branche `claude/document-et-mesures`, tête `ea55c8d`. Rien n'est écrit dans le dépôt. Sortie lue : `docs/tableaux/20261225-issue667-niveau-bandes-regime.md` et son `-brut.tsv`, dont j'ai recalculé les 24 moyennes de sortie que citent les textes : toutes conformes [V].

[V] vérifié ; [H] hypothèse ; [NV] non vérifié.

## 1. Lecture selon le critère fixé d'avance

### 1.1 K1 : niveau de la bande conditionnelle

| Jeu | QQ-plot | Dispersion-niveau |
|---|---|---|
| J2 (`premium_interieur`) | 9,12 % [8,30 ; 9,94], au niveau | **8,62 % [7,77 ; 9,47], non tranché** |
| S2 (mêmes volumes, montants simulés) | 9,33 % [8,56 ; 10,09], au niveau | 9,62 % [8,87 ; 10,38], au niveau |
| S1 (volumes resserrés, montants simulés) | 9,71 % [8,96 ; 10,46], au niveau | 10,07 % [9,31 ; 10,83], au niveau |

**Ce que « non tranché » permet d'écrire** : le taux, son intervalle, et le fait que l'intervalle déborde la marge du côté d'une sortie *plus rare*.

**Ce qu'il ne permet pas d'écrire** :

- « environ un cas sur dix » pour cette cellule : le critère le retire ;
- « au niveau », même en invoquant la taille du dépassement (0,23 point) ;
- « hors niveau » ou « conservatrice » : l'intervalle recoupe largement la marge ;
- une moyenne des six cellules, ou un appel à la relecture (9,5 %) et au pilote (9,79 %), qui portaient sur le même jeu à d'autres graines. Le critère exclut toute relance ; se servir de mesures antérieures plus favorables reviendrait au même.

**Lecture de fond, sans effet sur la classe.** La règle de rang retient le plus grand rang dont le taux ne dépasse pas 10 % : un taux un peu inférieur est attendu. Rien n'indique une sortie plus fréquente qu'annoncé.

### 1.2 K2 : comparaison des deux bandes, courbes du régime intérieur

- **Dispersion-niveau** : la bande inconditionnelle laisse sortir moins souvent sur les trois jeux (4,80 à 5,45 %, écarts de −3,82 à −5,08 points). Elle est conservatrice au régime intérieur.
- **QQ-plot** : moins souvent sur J2 seul (−1,21 [−1,92 ; −0,50]). L'écart n'est pas établi sur S2 (−0,58) ni sur S1 (+0,57).

Cette configuration n'était pas prévue par mes deux phrases préparées : la phrase K2 est donc écrite ici, à partir des classes. Je n'écris **pas** que la bande inconditionnelle du QQ-plot serait conservatrice en général.

### 1.3 La règle de lecture tient-elle ?

**Oui.** Elle repose sur la loi de référence, celle des p-values de la page, et non sur la mesure ; c'était écrit avant l'exécution. La mesure ne la contredit pas : aucune cellule n'est hors niveau, et choisir la bande d'après la courbe déplace le taux (11,12 à 13,61 % pour l'une ou l'autre au QQ-plot, 4,37 à 6,38 % pour les deux à la fois).

**Une retouche** : le point (i) disait « dans environ un cas sur dix ». Ce n'est plus permis pour toutes les cellules. Il devient : « un écart que la règle de rang (4.17) destine à 10 % au plus des tirages à δ̂** intérieur (taux mesurés ci-dessous) ». C'est exact par construction de k*, quelle que soit la cellule.

### 1.4 À porter au mainteneur

**Pour information, sans question.** En langage simple :

> Sur le graphique dispersion-niveau de votre cas de référence à δ̂ intérieur, une courbe normale sort de la bande retenue dans 8,6 % des cas environ, au lieu des 10 % affichés. La mesure n'est pas assez précise pour dire si c'est « à peu près un cas sur dix » au sens que nous avions fixé d'avance. L'écart va dans le sens prudent pour qui signale : une sortie est un peu plus rare qu'annoncé, pas plus fréquente. Dans les cinq autres situations mesurées, la bande tient son niveau. Le document donnera donc le chiffre au lieu de la formule « un cas sur dix » pour ce graphique-là.

**CV-16 n'est pas contredite.** Les deux bandes restent, la règle est écrite, la mesure remplace « n'est mesuré par rien ». Un détail de sa fiche se précise : la bande inconditionnelle du QQ-plot y sortait moins souvent sur un seul jeu ; cela ne se retrouve pas nettement sur les deux autres.

## 2. Textes définitifs du `.tex`

Fichier : `/tmp/claude-0/s/703221029068/scratchpad/actuary-4-editions.json`, sept remplacements, même format. `lignes` désigne le `.tex` **après** les 117 remplacements et les douze corrections K1 à K8c.

| Identifiant | Passage | Objet |
|---|---|---|
| T665-1 | `sec:boot-mw`, « Statut » | réduction exacte ; absorbe m-6 |
| T665-2 | `sec:trapeze-niveau` | exception à la non-transposition |
| T665-3 | `mw:m1d` | renvoi à `sec:boot-mw` |
| T667-1 | tête des fiches de `sec:graphiques` | règle, niveau, ce qui n'est pas établi |
| T667-2 | `fiche:qqnorm` | bande qui se lit |
| T667-3 | `fiche:spread-location` | bande qui se lit |
| **T664-K8b** | `fiche:suites-ratios-bruts` | **correction d'un dépassement**, voir § 2.2 |

**T665-1** — `sec:boot-mw`, l. 6837-6840. Ancien :

```latex
aucun théorème ne couvre cette convention à $T = 8$, et son niveau n'est connu que par le
constat de simulation sous un plan de §\ref{sec:trapeze-niveau}, qui ne se transpose ni à
d'autres paramètres ni à d'autres géométries~; il n'est pas mesuré quand la colonne $J-1$ est
dégénérée.
```

Nouveau :

```latex
aucun théorème ne couvre cette convention à $T = 8$. Le niveau des tests n'est connu que par le
constat de simulation sous un plan de §\ref{sec:trapeze-niveau}, qui ne se transpose ni à
d'autres paramètres ni à d'autres géométries.

\emph{Colonne $J-1$ dégénérée d'un trapèze~: réduction exacte.} Quand la colonne $J-1$ d'un trapèze
est dégénérée, la batterie de tests est celle du même trapèze privé de sa dernière colonne. À
tirages égaux, les douze statistiques autres que celle de la famille~$\alpha$ sont identiques, à
l'observé et dans chaque réplication~; celle de la famille~$\alpha$ est multipliée partout par le
même facteur $\sum' n_j/\sum_j n_j$ (fiche~\ref{mw:m1d}), à un écart relatif de l'ordre de $10^{-9}$
au plus, sans effet sur les rangs hors d'égalités à cet ordre. Les p-values de Monte-Carlo, les p de
famille, la p globale et les verdicts sont donc ceux du trapèze réduit~; à tirages différents, ces
p-values ont la même loi. C'est une propriété du calcul, non une approximation statistique~: la
colonne est exclue par l'ensemble figé, aucun de ses résidus n'entre dans le vivier, la colonne $J-2$
est tirée avec la même variance dans les deux trapèzes, et la colonne $J-1$, tirée la dernière avec
une amplitude négligeable, n'alimente aucune autre cellule et ne fait retirer aucun triangle. Elle
est contrôlée sur des trapèzes construits (\code{tests/unitaires/}\allowbreak\code{test\_merz\_wuthrich\_trapeze.R}).
Si la dernière colonne du trapèze réduit est elle aussi dégénérée, la réduction se répète. Trois
conséquences~: (i)~aucun test ne porte sur la colonne $J-1$, et un \code{OK} n'en dit rien~;
(ii)~sous un modèle de Mack à $\sigma_{J-1} = 0$, le niveau des tests est celui de la géométrie plus
courte d'une colonne, soit, pour un $8\times6$ et un $8\times7$, celui d'un $8\times5$ et d'un
$8\times6$, constat de simulation de §\ref{sec:trapeze-niveau}, avec son plan et ses réserves~;
(iii)~un $8\times5$ fait exception~: il se réduit à un $8\times4$, géométrie que l'outil refuse en
entrée (D(2)(c)) et dont le niveau n'est mesuré sous aucun plan. La réduction ne vaut ni pour la
MSEP, ni pour $\sigma_{\mathrm{USP}}$, ni pour \code{sigma\_boot} et l'intervalle bootstrap, où la
colonne $J-1$ garde la valeur de la règle de minimum.
```

**T665-2** — `sec:trapeze-niveau`, l. 16770-16771. Ancien :

```latex
convention, n'y est pas celle du moteur. Le constat ne se transpose ni à d'autres paramètres ni à
d'autres géométries~; aucun théorème
```

Nouveau :

```latex
convention, n'y est pas celle du moteur. Le constat ne se transpose ni à d'autres paramètres ni à
d'autres géométries, sauf un trapèze à colonne $J-1$ dégénérée, qui se ramène exactement à la
géométrie plus courte d'une colonne (section~\ref{sec:boot-mw})~; aucun théorème
```

**T665-3** — `mw:m1d`, l. 17890-17891. Ancien :

```latex
Sur un trapèze, son niveau est légèrement libéral sur le $8\times6$ du plan mesuré, sous E au seuil
$0{,}10$ (§\ref{sec:trapeze-niveau}).
```

Nouveau :

```latex
Sur un trapèze, son niveau est légèrement libéral sur le $8\times6$ du plan mesuré, sous E au seuil
$0{,}10$ (§\ref{sec:trapeze-niveau}~; colonne $J-1$ dégénérée~: section~\ref{sec:boot-mw}).
```

**T667-1** — `sec:graphiques`, l. 15634-15638. Ancien :

```latex
référence que les p-values de la page. \emph{Ce qui n'est pas établi}~: le régime n'étant pas
ancillaire, aucun principe ne fonde à lui seul ce conditionnement, aucun résultat ne le fonde à
$T = 8$, et le niveau de la bande
simultanée conditionnelle n'est mesuré par rien, la mesure hors échantillon de la
fiche~\ref{fiche:qqnorm} portant sur l'enveloppe inconditionnelle d'un seul jeu. \emph{Tracé}
```

Nouveau :

```latex
référence que les p-values de la page.

\emph{Règle de lecture.} À $\hat\delta$ intérieur, la bande qui se lit est la \textbf{bande simultanée
conditionnelle} (tirets)~: sa loi de référence est celle des p-values de Monte-Carlo de la page.
Pour le QQ-plot, «~la courbe~» désigne l'ensemble des points. (i)~La courbe en sort~: c'est un écart
que la règle de rang~(4.17) destine à $10~\%$ au plus des tirages à $\hat\delta^{**}$ intérieur (taux
mesurés ci-dessous), que la courbe reste ou non dans la bande inconditionnelle. (ii)~La courbe ne
sort que de la bande inconditionnelle~: ce n'est pas un écart au sens de cette règle~; cette bande
mêle des réplications au bord et situe la courbe parmi tous les régimes. (iii)~La courbe reste dans
la bande conditionnelle~: ce n'est pas une preuve d'adéquation. (iv)~La bande simultanée
conditionnelle manque (moins de 500 tirages retenus, ou aucun rang admissible)~: aucune sortie ne se
lit globalement, la bande inconditionnelle ne la remplace pas. La bande se choisit par le régime de
$\hat\delta$, jamais par la position de la courbe. Sous la variante marginale, l'enveloppe
inconditionnelle, seule tracée, est celle qui se lit.

\emph{Niveau mesuré}~: constat de simulation dans le monde du bootstrap, à $T = 8$, sur trois jeux à
$\hat\delta$ intérieur dont $3~\%$ environ au moins des tirages sont intérieurs ---
\code{premium\_interieur}, un jeu simulé sur les mêmes volumes, un jeu simulé sur les volumes
resserrés du jeu de contrôle. Vingt bootstraps de $B = 999$ par jeu, $7\,785$ à $8\,000$ courbes
indépendantes du régime intérieur~; erreur de Monte-Carlo de chaque taux~: $0{,}41$ point au plus
(\code{tests/}\allowbreak\code{niveau\_bandes\_regime\_t8.R}, sortie
\code{docs/tableaux/}\allowbreak\code{20261225-}\allowbreak\code{issue667-niveau-bandes-regime.md}).
Lecture fixée avant la mesure~: «~environ un cas sur dix~» s'écrit quand l'intervalle à $95~\%$ du
taux tient entre $8$ et $12~\%$. \emph{Bande conditionnelle.} QQ-plot~: une courbe du régime intérieur
en sort dans $9{,}12$ à $9{,}71~\%$ des cas selon le jeu, environ un cas sur dix. Dispersion-niveau~:
$9{,}62$ et $10{,}07~\%$ sur les deux jeux simulés, environ un cas sur dix~; $8{,}62~\%$
$[7{,}77~;~9{,}47]$ sur \code{premium\_interieur}, où la mesure ne tranche pas~: l'intervalle déborde
la marge du côté d'une sortie plus rare. \emph{Bande inconditionnelle, mêmes courbes.}
Dispersion-niveau~: $4{,}80$ à $5{,}45~\%$, moins souvent que de la bande conditionnelle sur les trois
jeux~; cette bande y est trop large, donc conservatrice. QQ-plot~: $7{,}90$ à $10{,}28~\%$, moins
souvent sur \code{premium\_interieur} (écart apparié $-1{,}21$ point $[-1{,}92~;~-0{,}50]$), écart
non établi sur les deux jeux simulés. \emph{Choisir la bande d'après la courbe change le taux}~:
compter une sortie de l'une ou de l'autre donne $11{,}12$ à $13{,}61~\%$ (QQ-plot) et $9{,}05$ à
$10{,}68~\%$ (dispersion-niveau)~; n'en compter que les sorties communes, $5{,}90$ à $6{,}38~\%$ et
$4{,}37$ à $4{,}92~\%$. Intervalles par cellule, sans correction de multiplicité.

\emph{Ce qui n'est pas établi}~: dans cette mesure, la courbe et la bande partagent les paramètres du
modèle ajusté~; le niveau sous le vrai modèle, dont les paramètres sont estimés sur huit
observations, n'est pas mesuré, ni la puissance de cette lecture, ni le niveau pour des jeux où les
tirages intérieurs sont plus rares. Le régime n'étant pas ancillaire, aucun principe ne fonde à lui
seul ce conditionnement, et aucun résultat ne le fonde à $T = 8$.

\emph{Tracé}
```

**T667-2** — `fiche:qqnorm`, l. 15798-15800. Ancien :

```latex
bande serait une aide conservatrice, trop large pour des résidus réestimés. À $\hat\delta$
intérieur, des contours conditionnels au régime de $\hat\delta$ se superposent aux deux bandes
(règle commune en tête des fiches détaillées de la section~\ref{sec:graphiques}).
```

Nouveau :

```latex
bande serait une aide conservatrice, trop large pour des résidus réestimés. À $\hat\delta$
intérieur, la bande simultanée qui se lit est la conditionnelle, en tirets
(règle de lecture en tête des fiches détaillées de la section~\ref{sec:graphiques}).
```

**T667-3** — `fiche:spread-location`, l. 16018-16019. Ancien :

```latex
conditionnels au régime intérieur s'y superposent (règle commune en tête des fiches
détaillées de la section~\ref{sec:graphiques}). Sur
```

Nouveau :

```latex
conditionnels au régime intérieur s'y superposent, et la bande simultanée qui se lit est la
conditionnelle (règle de lecture et niveau mesuré en tête des fiches détaillées de la
section~\ref{sec:graphiques}). Sur
```

**T664-K8b** — `fiche:suites-ratios-bruts`, l. 14258-14261. Ancien :

```latex
À $\hat\pi_t$ variable et volumes fixés, les $r_t$ sont indépendants mais de
médianes et d'échelles propres à chaque année, et la loi combinatoire n'est qu'une
approximation, sans borne d'erreur connue à $T = 8$~; la loi de référence est alors simulée par
le bootstrap paramétrique.
```

Nouveau :

```latex
À $\hat\pi_t$ variable et volumes fixés, les $r_t$ sont indépendants mais de
médianes et d'échelles propres à chaque année, et la loi combinatoire n'est qu'une
approximation, sans borne d'erreur connue à $T = 8$~; la loi de référence est alors celle du
bootstrap paramétrique.
```

### 2.1 Changements par rapport à la spécification

- **T665-1** : l'écart sur la famille α est donné (« de l'ordre de 10⁻⁹ au plus »), comme le fait désormais la fiche `mw:m1d` (m-2a).
- **T665-3** : réduit à un renvoi de 54 caractères. La version d'origine (128 caractères) tenait dans le budget de la fiche, mais décalait la pagination et portait `mw:m1id` à quatre pages, en violation du plafond.
- **T667-1** : point (i) retouché (§ 1.3) ; restriction aux jeux d'au moins 3 % environ de tirages intérieurs ; chiffres en place.

### 2.2 Un dépassement laissé par K8b, corrigé ici

Les 117 remplacements et les douze corrections, sans mes textes, font échouer `controle_doc_nd.R --bloquant` : `fiche:suites-ratios-bruts` passe à 10 502 caractères sur trois pages, pour un plafond de 10 500 [V]. `regulatory` avait signalé ce contrôle comme non fait. T664-K8b retire six caractères sans changer le sens ; elle s'applique **après** K8b.

### 2.3 Contrôles, sur une copie hors dépôt [V]

| Contrôle | Résultat |
|---|---|
| 117 remplacements, puis K1 à K8c, puis les sept ci-dessus | chaque `ancien` présent une seule fois |
| Compilation (4 passes) | aucune erreur, aucun renvoi indéfini, 494 pages |
| `controle_doc_nd.R --bloquant` | code 0 ; aucune violation, aucun débordement horizontal |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |

| Fiche | Caractères | Pages |
|---|---|---|
| `fiche:qqnorm` | 10 479 (plafond 10 500) | 3, « à vérifier » comme avant mes textes |
| `fiche:suites-ratios-bruts` | 10 496 | 3, « à vérifier » |
| `mw:m1d` | 12 687 (budget 12 800) | 3 |
| `mw:m1id` | 10 886 | 3, sans marge : tout ajout dans `mw:m1d` peut la faire basculer |

`docwriter` doit repasser le contrôle après sa dernière retouche : la pagination dépend de tout ce qui précède.

## 3. ADR 0005, ADR 0014 et `CONTEXT.md`

Aussi en JSON : `/tmp/claude-0/s/703221029068/scratchpad/actuary-4-editions-md.json`. Chaque `ancien` est unique dans le fichier du dépôt [V]. Aucun ne recoupe les remplacements de `CONTEXT.md` du § 2.5 de `actuary-2` ni C1.

L'annotation de l'ADR 0014 est **unique** : elle réunit #664 (texte du § 2.6 d'`actuary-2`, corrigé selon A1) et #667.

**ADR5-1** — `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md`. Ancien :

> le niveau du test dans le cas dégénéré n'est pas mesuré.

Nouveau :

> le niveau du test dans le cas dégénéré n'est pas mesuré. *[Remplacé le 25/12/2026 : annotation du même jour, #665.]*

**ADR14-1** — `docs/adr/0014-p-mc-lognormales-conditionnelles-au-regime-interieur.md`. Ancien :

> porte sur l'enveloppe inconditionnelle d'un seul jeu. Sur `premium_interieur`

Nouveau :

> porte sur l'enveloppe inconditionnelle d'un seul jeu. *[Remplacé le 25/12/2026 : niveau mesuré, annotation du même jour, #667.]* Sur `premium_interieur`

**CTX-1** — `CONTEXT.md`. Ancien :

> Ni test ni diagnostic à repère (ADR 0001) ; son niveau à T = 8 n'est mesuré par rien.

Nouveau :

> À δ̂ intérieur, sa bande simultanée est **celle qui se lit**, quelle que soit la position de la courbe dans la bande inconditionnelle ; quand elle manque, celle-ci ne la remplace pas (#667, ADR 0014 annoté le 25/12/2026). Niveau mesuré à T = 8 dans le monde du bootstrap, sur trois jeux dont 3 % environ au moins des tirages sont intérieurs (`tests/niveau_bandes_regime_t8.R`) : une courbe du régime intérieur sort de la bande simultanée du QQ-plot dans 9,1 à 9,7 % des cas ; de celle de la dispersion-niveau dans 9,6 et 10,1 % sur deux jeux, et dans 8,6 % sur `premium_interieur`, où la mesure ne tranche pas. Le niveau sous le vrai modèle n'est pas mesuré. Ni test ni diagnostic à repère (ADR 0001).

**CTX-2** — `CONTEXT.md`. Ancien :

> « test conditionnel du QQ-plot » ; « bande de confiance conditionnelle »

Nouveau :

> « test conditionnel du QQ-plot » ; « bande de confiance conditionnelle » ; « hors d'une des deux bandes » comme critère ; choisir la bande après avoir vu la courbe ; « environ un cas sur dix » pour la dispersion-niveau de `premium_interieur`

**CTX-3** — `CONTEXT.md`. Ancien :

> la seule qui se lise « environ un cas sur dix » (niveau hors échantillon

Nouveau :

> la seule qui se lise « environ un cas sur dix » sous V1 — à δ̂ intérieur, la bande conditionnelle se lit à sa place — (niveau hors échantillon

**CTX-4** — `CONTEXT.md`. Ancien :

> Une colonne dégénérée n'est **pas un motif de refus** (développement achevé, par exemple), sauf si toutes les colonnes j = 0..J−2 le sont (#192).

Nouveau :

> Une colonne dégénérée n'est **pas un motif de refus** (développement achevé, par exemple), sauf si toutes les colonnes j = 0..J−2 le sont (#192). Quand c'est la colonne J−1 d'un trapèze, la batterie de tests est exactement celle du trapèze privé de cette colonne, donc son niveau aussi ; un 8 × 5 se réduit à un 8 × 4, dont le niveau n'est pas mesuré (#665, ADR 0005 annoté le 25/12/2026).

**0005-fin** — `docs/adr/0005-msep-reserve-2-formule-imprimee-d5.md`, à ajouter en fin de fichier :

> ## Annotation du 25 décembre 2026 — trapèze à colonne J−1 dégénérée : réduction exacte au trapèze privé de cette colonne (CV-7, #665, branche B5)
>
> **Origine.** Constat AM-1 d'`actuary-approfondi`, fiche CV-7 de la revue de version 4.0.0 ; décision du mainteneur du 23/12/2026 : la mention « niveau non mesuré » est remplacée par la propriété exacte, gardée par un test unitaire.
>
> **La propriété.** À tirages alignés, les douze statistiques autres que celle de la famille α sont identiques au bit près à celles du trapèze privé de sa dernière colonne, à l'observé et dans chaque réplication ; celle de la famille α l'est au facteur Σ′n_j / Σn_j près. Les p-values de Monte-Carlo, les p de famille, la p globale et les verdicts sont ceux du trapèze réduit. Elle vaut pour une colonne dégénérée exactement ou à la tolérance de 1e-12, et quand des triangles simulés sont retirés. Démontrée par lecture du code, contrôlée par `tests/unitaires/test_merz_wuthrich_trapeze.R` à B = 99 (commit `221e31d`).
>
> **Ce dont elle dépend.** Trois règles à la fois : l'ensemble figé des colonnes dégénérées, le vivier sans leurs résidus, et la simulation de la colonne J−1 avec son estimateur direct (Décision du 26 novembre 2026, point 1). Le test a un cas négatif pour chacune : qui modifie l'une d'elles le verra échouer.
>
> **Ce qui en découle.** « Le niveau du test dans le cas dégénéré n'est pas mesuré » (26 novembre 2026, « Statut épistémique ») se lit désormais : sous un modèle de Mack à σ_{J−1} = 0, ce niveau est celui de la géométrie plus courte d'une colonne, constat de simulation de #612, sous son plan, pour un 8 × 6 et un 8 × 7. **Exception** : un 8 × 5 se réduit à un 8 × 4, refusé en entrée par D(2)(c) et mesuré sous aucun plan. Aucun test ne porte sur la colonne J−1.
>
> **Ce qui ne change pas.** Le code, σ_USP, les p-values, les verdicts, les références et la Décision du 26 novembre 2026.
>
> Issue : #665. Pièces : `docs/revues/20261223-revue-version-4.0.0/actuary-3-relecture-merz-wuthrich.md`, § 2 ; `docs/revues/20261225-b5-document-et-mesures/actuary-1-specification-mesures.md`, § 1.

**0014-fin** — `docs/adr/0014-p-mc-lognormales-conditionnelles-au-regime-interieur.md`, à ajouter en fin de fichier :

> ## Annotation du 25 décembre 2026 — réserve n° 1 : volumes prédéterminés (CV-1, #664) ; à δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit, son niveau est mesuré (CV-16, #667) (branche B5)
>
> **Origine.** Fiches CV-1 et CV-16 de la revue de version 4.0.0 ; décisions du mainteneur du 23/12/2026. Pour CV-16, solution 1 : les deux bandes sont gardées, la règle de lecture est écrite, la mesure est versée.
>
> **1. Réserve n° 1, volumes prédéterminés (#664).** L'extension de V3h à `reserve1` (point 4) reste une **hypothèse**, pour une raison de plus. En section C, x_{t+1} et y_t partagent un terme par la définition des données (C(1)(a) et (b), exercices consécutifs) : les volumes sont prédéterminés, non fixés, alors que `usp_simuler()` tire les réplications à volumes fixés. Pour les lignes qui croisent pertes et volumes, la p-value Monte-Carlo, marginale ou conditionnelle au régime, n'a pas de niveau établi en réserve n° 1. À δ = 1, les statistiques qui ne lisent que les ratios ou les résidus gardent leur loi ; le classement par le régime, lui, lit les volumes. À δ < 1, aucune ligne n'est épargnée. La règle V3h n'est pas rouverte ; aucun code ne change avant la mesure (#676).
>
> **2. Règle de lecture des enveloppes (#667).** À δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit : sa loi de référence est celle des p-values de la page (28 novembre 2026, point 4). Une sortie de cette bande est un écart, que la courbe reste ou non dans la bande inconditionnelle ; une sortie de la seule bande inconditionnelle n'en est pas un ; rester dans la bande n'est pas une preuve d'adéquation ; quand la bande simultanée conditionnelle manque, la bande inconditionnelle ne la remplace pas. La bande se choisit par le régime de δ̂, jamais par la position de la courbe. Sous V1, l'enveloppe inconditionnelle se lit. Ni p-value ni verdict (ADR 0001).
>
> **3. Niveau mesuré (#667).** `tests/niveau_bandes_regime_t8.R`, sortie `docs/tableaux/20261225-issue667-niveau-bandes-regime.md` : trois jeux à δ̂ intérieur, vingt bootstraps de B = 999 par jeu, critère fixé avant l'exécution, exécution unique. Taux de sortie d'une courbe du régime intérieur :
>
> | Bande | Graphique | `premium_interieur` | Jeu simulé, mêmes volumes | Jeu simulé, volumes resserrés |
> |---|---|---|---|---|
> | conditionnelle | QQ-plot | 9,12 % | 9,33 % | 9,71 % |
> | conditionnelle | dispersion-niveau | **8,62 % [7,77 ; 9,47], non tranché** | 9,62 % | 10,07 % |
> | inconditionnelle | QQ-plot | 7,90 % | 8,74 % (écart non établi) | 10,28 % (écart non établi) |
> | inconditionnelle | dispersion-niveau | 4,80 % | 5,45 % | 4,98 % |
>
> Au critère fixé (intervalle à 95 % contenu dans [8 ; 12] %), la bande conditionnelle est au niveau dans cinq cellules sur six. Dans la sixième, la mesure ne tranche pas : « environ un cas sur dix » ne s'y écrit pas. La bande inconditionnelle de la dispersion-niveau est conservatrice au régime intérieur sur les trois jeux ; pour le QQ-plot, elle ne l'est que sur `premium_interieur`. La règle du point 2 ne dépend pas de ces taux.
>
> **4. Ce qui reste non établi.** La mesure est faite dans le monde du bootstrap, où la courbe et la bande partagent les paramètres ajustés. Ne sont pas établis le niveau sous le vrai modèle à T = 8, la puissance de la lecture, un principe qui fonderait le conditionnement, ni le niveau des jeux dont moins de 3 % environ des tirages sont intérieurs.
>
> **Ce qui ne change pas.** Le moteur, l'affichage (Q-S10-7 (a), Q-S10-8 (a)), les p-values, les verdicts, σ_USP et les références.
>
> Issues : #664 ; #667 ; #676 (mesure en réserve n° 1). Pièces : `docs/revues/20261225-b5-document-et-mesures/` ; `docs/revues/20261223-revue-version-4.0.0/actuary-6-relecture-enveloppes.md`, § 2.

## 4. Entrées de `docs/suivi-documentation/`

**`II.md`, `sec:boot-mw`, Historique** (ajout en fin de liste) :

> - Colonne J−1 dégénérée d'un trapèze, réduction exacte (B5, #665, 25/12/2026, passage de fin de branche de `docwriter` ; décision CV-7 du 23/12/2026 ; ADR 0005, annotation du 25/12/2026 ; test `221e31d`). Texte retiré de l'alinéa « Colonne $J-1$ d'un trapèze » : « et son niveau n'est connu que par le constat de simulation […]~; il n'est pas mesuré quand la colonne $J-1$ est dégénérée. » ; remplacé par l'alinéa « réduction exacte ». Absorbe m-6 de #672 (pronom ambigu).

**`III-H.md`, `fiche:suites-ratios-bruts`**, Historique :

> - B5, #664, 25/12/2026 : « la loi de référence est alors simulée par le bootstrap paramétrique » → « est alors celle du bootstrap paramétrique », forme seule, pour rester sous 10 500 caractères après l'ajout « et volumes fixés » (K8b).

**`III-H.md`, `sec:graphiques`**, Historique et Décisions :

> - Enveloppes conditionnelles, règle de lecture et niveau (B5, #667, 25/12/2026 ; ADR 0014, annotation du même jour). Texte retiré : « et le niveau de la bande simultanée conditionnelle n'est mesuré par rien, la mesure hors échantillon de la fiche~\ref{fiche:qqnorm} portant sur l'enveloppe inconditionnelle d'un seul jeu ». Remplacé par la règle de lecture et par la mesure de `docs/tableaux/20261225-issue667-niveau-bandes-regime.md` (exécution unique, commit `5ad9ba4`, critère fixé avant). Cinq cellules « au niveau », une « non tranché » (dispersion-niveau de `premium_interieur`) : « environ un cas sur dix » n'y est pas écrit.
>
> **Décisions.** Deux bandes gardées, règle de lecture écrite, mesure versée : CV-16, 23/12/2026. Affichage inchangé (Q-S10-7 (a), Q-S10-8 (a)).

**`III-H.md`, `fiche:qqnorm` et `fiche:spread-location`**, Historique (une ligne chacune) :

> - B5, #667, 25/12/2026 : le renvoi final dit que la bande simultanée qui se lit à δ̂ intérieur est la conditionnelle (règle dans `sec:graphiques`).

**`III-M.md`, `sec:trapeze-niveau` et `mw:m1d`**, Historique :

> - B5, #665, 25/12/2026 : exception ajoutée à la non-transposition, colonne J−1 dégénérée (`sec:trapeze-niveau`) ; renvoi à `sec:boot-mw` (`mw:m1d`, 12 633 → 12 687 caractères, budget 12 800). La phrase plus longue de la spécification faisait passer `mw:m1id` à quatre pages.

Index de `README.md` : aucun ajout, `fiche:suites-ratios-bruts` y figure déjà [V].

## 5. Avis sur K7a, K7b et K7c

**Oui, les trois textes sont exacts et peuvent être appliqués tels quels.**

*Démonstration* (élémentaire, **exacte**, sans référence). Sous la factorisation séquentielle, à paramètres vrais et x̄ tenu pour une constante, π_t ne dépend que de x_t. Posons ε_t = √π_t · [ln(Y_t / (β x_t)) + 1/(2π_t)]. Sachant x_t et le passé, ln Y_t est normale, de moyenne ln(β x_t) − 1/(2π_t) et de variance 1/π_t. Donc ε_t suit N(0,1) quelles que soient les valeurs de x_t et du passé : il est indépendant de x_t et du passé, qui contient ε_1, …, ε_{t−1}. De proche en proche, les ε_t sont indépendants et de loi N(0,1).

**Quatre limites**, qu'aucun des trois textes ne franchit :

1. **x̄ constant.** C'est nécessaire à δ < 1, x̄ contenant des volumes postérieurs à t. À δ = 1, x̄ disparaît et la condition est inutile.
2. **Indépendance entre eux, non des volumes futurs.** ε_t n'est pas indépendant de x_{t+1}, qui partage un terme avec y_t. Les ε_t ne sont donc pas i.i.d. *conditionnellement à toute la série des volumes* : c'est ce qui ôte leur niveau aux lignes qui croisent pertes et volumes.
3. **Erreurs, non résidus.** Le résultat vaut pour les ε_t à paramètres vrais, pas pour les z_t réajustés.
4. **Sens unique.** La factorisation séquentielle implique l'indépendance des ε_t, l'inverse non. « Le critère […] suppose des erreurs ε_t indépendantes » est donc vrai, comme condition nécessaire ; il ne faudrait pas écrire « revient à supposer ».

L'AR(1) sur les ε_t reste bien une alternative hors du modèle, dans les deux méthodes.

## 6. Retour

- **Statut** : `complet`.
- **Résultat** : § 1 (lecture), § 2 à 4 (textes), § 5 (K7 : favorable).
- **Preuves** :
  - *vérifié* : moyennes recalculées depuis le `-brut.tsv` ; unicité et application des remplacements ; compilation ; deux contrôles documentaires à 0 ; démonstration du § 5 ;
  - *hypothèse* : le `.tex` final aura la même pagination que ma copie, si `docwriter` n'y ajoute rien d'autre ;
  - *non vérifié* : niveau des bandes sous le vrai modèle, puissance de la lecture ; intervalles et erreurs du tableau officiel, non recalculés ici (`audit` l'avait fait sur une base d'essai).
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune. Une information au mainteneur (§ 1.4).
- **Critères déclenchés** : validité à T = 8 non tranchée pour le niveau sous le vrai modèle et pour un 8 × 5 dégénéré ; les textes le disent. Pas de désaccord avec `regulatory`.
- **Constats hors périmètre** : aucun nouveau.
- **Prochaine action recommandée** : `docwriter` applique dans l'ordre les 117 remplacements, K1 à K8c, puis `actuary-4-editions.json` ; `architect` ou la session, les annotations d'ADR et `CONTEXT.md`. Je valide ensuite le diff du `.tex` en une fois.
