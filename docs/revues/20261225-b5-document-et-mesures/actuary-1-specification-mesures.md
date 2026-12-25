> *Rédigé par l'agent actuary (IA).*

# B5 — Spécification amont de #665 (CV-7) et de #667 (CV-16)

Consultation du 25/12/2026, branche `claude/document-et-mesures`, lecture seule dans le dépôt. État lu : `d8e1c0e` (seule `docs/feuille-de-route.md` diffère de `21d482d`), `R/engine.R` md5 `4288b3a7f715fc987db962dce2af1cdb`, R 4.3.3, `LC_ALL=C.UTF-8`.

**Légende.** [V] vérifié (code lu, ou commande exécutée et sortie lue) ; [H] hypothèse ; [NV] non vérifié.

**En bref.**

- **#665.** La propriété est exacte et plus large que ne le disait la relecture : elle couvre aussi les triangles simulés retirés, la dégénérescence à la tolérance et les p de toutes les lignes. Le test est écrit et passe (9 assertions, une vingtaine de secondes). Il échoue comme attendu quand on retire l'une des trois règles du moteur dont elle dépend.
- **#665, exception du 8 × 5.** L'exception porte sur le *niveau*, pas sur la propriété, qui y tient aussi.
- **#667.** Un script court suffit : trois jeux, vingt graines, environ huit minutes. Un pilote à d'autres graines donne, pour la bande conditionnelle, 9,4 à 9,9 % de sorties selon la cellule. Ces chiffres ne sont pas destinés au dépôt.
- **#667, nombre de jeux.** Un seul jeu suffirait pour le niveau de la bande conditionnelle, pas pour dire que la bande inconditionnelle est plus large au régime intérieur : pour le QQ-plot, l'écart n'est pas établi sur l'un des trois jeux.
- **Question au mainteneur** : aucune. Aucun fait nouveau ne contredit les décisions CV-7 et CV-16.

---

## 1. #665 — propriété exacte du trapèze dégénéré

### 1.1 Énoncé

Soit un trapèze I × J (I > J, convention du moteur : I + 1 années de survenance, J + 1 colonnes) dont la colonne J−1 est dégénérée au sens de `.mw_colonne_degeneree()`. Soit le *trapèze réduit*, le même privé de sa dernière colonne de cumuls. Les deux bootstraps sont faits **à tirages alignés** : après chaque triangle complet, le trapèze réduit consomme sans l'employer le `sample()` de la colonne retirée.

| Objet | Égalité | Établi par |
|---|---|---|
| Douze statistiques de `MW_CATALOGUE_MC` autres qu'`Alpha`, à l'observé et dans chaque réplication | au bit près | **démontré** par le code [V], constaté sur 10 triangles [V] |
| `Alpha`, à l'observé et dans chaque réplication | au facteur Σ′n_j / Σn_j près (colonnes n_j ≥ 3 ; Σ′ sans J−1), à un écart d'arrondi ou de tolérance près | **démontré** pour le facteur [V] ; grandeur de l'écart **constatée** (tableau ci-dessous) |
| `Alpha` quand la colonne J−1 n'a que deux facteurs (8 × 7) | au bit près, facteur 1 : la colonne n'entre pas dans A | **démontré** [V], constaté sur 2 triangles [V] |
| Treize p de Monte-Carlo | identiques | **démontré** pour les douze autres ; pour `Alpha`, démontré à une réserve près : aucune réplication à moins de l'écart ci-dessus de la valeur observée. **Constaté** 13 sur 13 partout [V] |
| Triangles retirés, plafond de retirage, B effectif | identiques | **démontré** [V] ; retirages constatés sur un triangle [V] |
| 25 lignes de `mw_tests()` : type, p_mc, p_retenue, nature, verdict, p_min, p de famille, p globale | identiques | **constaté** sur 10 triangles [V] ; découle des lignes précédentes |
| Valeur restituée d'`Alpha`, estimations des deux lignes M6, MSEP, σ_USP, `sigma_boot`, intervalle bootstrap | **différentes** | la MSEP garde la colonne J−1, avec la règle de minimum [V] |

Sans alignement, l'égalité est une **égalité en loi** : un seul `sample()` de plus par triangle, sans effet sur les autres colonnes.

**Pourquoi (lecture du code).**

1. *Observé et réplications.* L'ensemble figé (`.mw_ensembles_figes()`, élément `degeneres`) contient J−1. Les douze statistiques écartent cette colonne, directement (`Calendrier`, `CorrDev`, `Origine`, `HomogF`, `Courbure`, `MinP4`) ou par `mw_residus()` (`BP`, `DW`, `Runs`, `PenteIntra`, `ExpVar`, `KruskalAcc`). I est le même dans les deux triangles ; aucune de ces fonctions n'emploie J autrement que comme borne de boucle sur les colonnes.
2. *Vivier.* `.mw_pool_residus()` passe par `mw_residus()` : aucun résidu de J−1.
3. *Colonne J−2.* Dans le trapèze complet, elle est tirée et réduite avec σ̂²_{J−2}, première ligne de D(5)(d)(ii). Dans le trapèze réduit, où elle est la dernière, elle l'est avec l'estimateur direct : même expression, dans le même ordre (`mw_ajuster()`).
4. *Colonne J−1.* Tirée la dernière, avec l'estimateur direct (#620), elle n'alimente aucune autre cellule. Ses cumuls simulés valent f̂ C(i, J−1) à un terme négligeable près, donc positifs : elle ne fait retirer aucun triangle.

**Trois règles portent la propriété** : ensemble figé, vivier, simulation avec l'estimateur direct. Chacune a son cas négatif au § 1.3.

### 1.2 Domaine et exception

- **Dégénérescence exacte ou à la tolérance** : l'énoncé tient dans les deux cas. Seul change l'écart sur `Alpha`.

  | Triangle (B = 99) | Écart relatif max. d'`Alpha` au facteur, observé | réplications |
  |---|---|---|
  | 8 × 6, facteurs égaux à 2 | 2,2e-16 | 2,2e-16 |
  | 8 × 6, 8 × 5, facteurs égaux au f̂ observé | 2,2e-16 | 1,3e-13 ; 2,6e-13 |
  | 8 × 6 à la tolérance (écarts de 0,9e-12) | 8e-12 | 5e-11 |
  | 8 × 5 à la tolérance, second volet du prédicat | 2,1e-11 | 1,7e-10 |

- **Répétition** : si la colonne J−2 est dégénérée elle aussi, le trapèze réduit relève de la même propriété (constaté sur un 8 × 6 [V]).
- **Hors domaine** : colonne J−1 non dégénérée (0 colonne sur 12 identique [V]).
- **Le 8 × 5 est excepté pour le niveau, non pour l'égalité.** Il se réduit à un 8 × 4 : `run_engine()` le refuse (« D(2)(c) : au moins 5 annees de developpement… (4 fournies) » [V]) et son niveau n'a été mesuré sous aucun plan. Même exception pour tout trapèze que la réduction, répétée au besoin, amène sous cinq colonnes.

**Conséquence sur le niveau.** Sous un modèle de Mack à σ_{J−1} = 0, le niveau de chaque test est celui du trapèze réduit sous le même modèle (exact, par l'égalité en loi). Pour un 8 × 6 et un 8 × 7 dégénérés, c'est celui d'un 8 × 5 et d'un 8 × 6, **constat de simulation sous le plan de #612** (lois N et E, B = 999, 2 000 triangles). Ce constat garde ses réserves et ne vaut pas pour d'autres paramètres. À T = 8, aucun théorème ne donne ce niveau.

**Puissance.** La batterie n'a aucune puissance contre un écart porté par la seule colonne J−1. Le texte doit le dire.

### 1.3 Test unitaire

- **Fichier d'accueil** : `tests/unitaires/test_merz_wuthrich_trapeze.R`, juste avant l'assertion « m-1 et #620 : legendes usage_sigma des trois cas » (données `tz_jeux` déjà présentes). Ajouter une puce #665 à l'en-tête. Ne pas retoucher `durees_unitaires.tsv` à la main.
- **B = 99**, graine 20260831.
- **« Règle des contrôles »** : définie par le plan de correction (`architect-5-plan-de-correction.md`, l. 16) : « garde contre la comparaison vide et cas négatif exécuté (Q-79-5) ». Ici :
  - *garde* : 13 colonnes nommées comme le catalogue, 12 hors `Alpha`, B lignes, toutes valeurs finies, A > 0 ;
  - *cas négatif* : la même fonction de comparaison, appliquée à des entrées où elle doit échouer, avec le motif d'échec attendu.

Code du prototype, prêt pour `coder` :

```r
# #665 (CV-7) : trapeze I > J dont la colonne J-1 est degeneree, compare au
# trapeze prive de sa derniere colonne. Les deux bootstraps du moteur sont
# lances avec la meme graine ; .mw_simuler_triangle_etat() du trapeze prive,
# substituee dans environment(run_engine) (ADR 0016) puis restauree, consomme
# apres chaque triangle complet le sample() de la colonne retiree, seul tirage
# qui distingue les deux flux. Attendu : douze statistiques (toutes sauf
# Alpha) identical() a l'observe et dans chaque replication ; Alpha au facteur
# somme' n_j / somme n_j pres (colonnes n_j >= 3 ; somme' sans J-1), a
# l'arrondi pres ; treize p_mc identical().
# Rend un vecteur de booleens nomme ; garde : comparaison non vide.
tz_reduction <- function(tri, figes = NULL, B = 99L, seed = 20260831, tol = 1e-11) {
  e <- environment(run_engine); nom <- ".mw_simuler_triangle_etat"
  a <- mw_ajuster(tri); n_der <- a$I - a$J + 1L
  at <- mw_ajuster(tri[, seq_len(a$J), drop = FALSE])
  b <- mw_bootstrap(a, B = B, seed = seed, figes = figes)
  orig <- get(nom, envir = e, inherits = FALSE)
  assign(nom, function(aj, res_pool) {
    r <- orig(aj, res_pool)
    if (isTRUE(r$complet)) sample(res_pool, n_der, replace = TRUE)
    r
  }, envir = e)
  bt <- tryCatch(mw_bootstrap(at, B = B, seed = seed), finally = assign(nom, orig, envir = e))
  cles <- names(MW_CATALOGUE_MC); k <- setdiff(cles, "Alpha")
  nj <- a$I - 0:(a$J - 1L); nj <- nj[nj >= 3L]
  fact <- (sum(nj) - if (n_der >= 3L) n_der else 0) / sum(nj)
  pres <- function(x, y) all(abs(x / (fact * y) - 1) <= tol)
  o <- unlist(b$stats_obs); ot <- unlist(bt$stats_obs)
  list(a = a, at = at, b = b, bt = bt,
       ok = c(garde = length(k) == 12L && identical(colnames(b$stats_boot), cles) &&
                identical(dim(b$stats_boot), c(as.integer(B), 13L)) && identical(dim(bt$stats_boot), dim(b$stats_boot)) &&
                all(is.finite(b$stats_boot)) && all(is.finite(o)) && all(b$stats_boot[, "Alpha"] > 0),
              seam = identical(get(nom, envir = e, inherits = FALSE), orig),
              observe_12 = identical(o[k], ot[k]),
              repliques_12 = identical(b$stats_boot[, k], bt$stats_boot[, k]),
              Alpha_observe = pres(o[["Alpha"]], ot[["Alpha"]]),
              Alpha_repliques = pres(b$stats_boot[, "Alpha"], bt$stats_boot[, "Alpha"]),
              p_mc = identical(b$p_mc, bt$p_mc) && all(is.finite(unlist(b$p_mc)))))
}
local({
  derniere <- function(tri, facteurs) { J <- ncol(tri) - 1L; i <- seq_along(facteurs)
    tri[i, J + 1L] <- facteurs * tri[i, J]; tri }
  t86 <- derniere(tz_jeux[["8x6"]], c(2, 2, 2))                       # 3 facteurs egaux
  t85 <- derniere(tz_jeux[["8x5"]], c(1.1, 1.1, 1.1, 1.1))            # 4 facteurs egaux, a l'arrondi pres
  ttol <- derniere(tz_jeux[["8x6"]], 2 * (1 + c(-0.9, 0, 0.9) * 1e-12)) # degeneree a la tolerance
  tret <- tz_jeux[["8x6"]]; tret[8, 1] <- tret[8, 1] / 5000; tret[7, 1:2] <- tret[7, 1:2] / 5000
  tret <- derniere(tret, c(2, 2, 2))                                  # lignes de poids faible : retirage
  tous <- function(r) all(r$ok)
  deg <- function(r) .mw_colonne_degeneree(r$a, r$a$J - 1L)
  r86 <- tz_reduction(t86); r85 <- tz_reduction(t85)
  rtol <- tz_reduction(ttol, tol = 1e-8); rret <- tz_reduction(tret)
  verifier("#665 8 x 6 a colonne J-1 degeneree = 8 x 5 : garde, 12 statistiques identical() (observe et 99 replications), Alpha au facteur 22/25, 13 p_mc",
           deg(r86) && r86$at$J == 4L && identical(length(r86$ok), 7L) && tous(r86))
  verifier("#665 8 x 5 a colonne J-1 degeneree = 8 x 4 (fonctions internes ; run_engine() refuse un 8 x 4), Alpha au facteur 18/22",
           deg(r85) && r85$at$J == 3L && tous(r85))
  verifier("#665 colonne J-1 degeneree a la tolerance (estimateur direct non nul) : memes egalites, Alpha a 1e-8 pres",
           deg(rtol) && rtol$a$sigma2_Jm1_direct > 0 && tous(rtol))
  verifier("#665 triangles simules retires (cumul non strictement positif) dans les deux bootstraps : memes egalites",
           deg(rret) && isTRUE(rret$b$cumuls_retires) && isTRUE(rret$bt$cumuls_retires) && tous(rret))
  champ <- function(ts, nm) lapply(ts, `[[`, nm)
  t1 <- mw_tests(r86$a, r86$b); t2 <- mw_tests(r86$at, r86$bt)
  verifier("#665 8 x 6 : mw_tests(), memes lignes que le 8 x 5 ; type, p_mc, p_retenue, nature_p et verdict identical() ligne a ligne, p de famille et p globale comprises",
           length(t1) == 25L && sum(is.finite(unlist(champ(t1, "p_retenue")))) > 0L &&
             all(vapply(c("famille", "test", "type", "p_mc", "p_retenue", "nature_p", "verdict"),
                        function(nm) identical(champ(t1, nm), champ(t2, nm)), logical(1))))
  # Cas negatifs, executes par la meme fonction : la comparaison echoue quand
  # la colonne n'est pas degeneree, et quand l'une des trois regles du moteur
  # dont depend la propriete est retiree.
  faux <- function(r) names(r$ok)[!r$ok]
  verifier("#665 negatif : 8 x 6 a colonne J-1 non degeneree, aucune egalite",
           { r <- tz_reduction(tz_jeux[["8x6"]]); !deg(r) && identical(faux(r),
             c("observe_12", "repliques_12", "Alpha_observe", "Alpha_repliques", "p_mc")) })
  avec <- function(nom, f, expr) { e <- environment(run_engine); o <- get(nom, envir = e, inherits = FALSE)
    environment(f) <- list2env(list(orig = o), parent = e); assign(nom, f, envir = e)
    tryCatch(expr, finally = assign(nom, o, envir = e)) }
  verifier("#665 negatif, simulation : colonne J-1 tiree avec la regle de minimum (predicat anterieur a #620), replications d'Alpha seules differentes",
           identical(faux(avec(".mw_simulation_sigma_direct", function(aj)
             orig(aj) && !.mw_colonne_degeneree(aj, aj$J - 1L), tz_reduction(t86))), "Alpha_repliques"))
  verifier("#665 negatif, ensemble fige : colonnes degenerees non exclues, 12 statistiques differentes",
           { fg <- .mw_ensembles_figes(rtol$a); vide <- fg; vide$degeneres <- integer(0)
             identical(fg$degeneres, 4L) &&
               all(c("observe_12", "repliques_12") %in% faux(tz_reduction(ttol, figes = vide, tol = 1e-8))) })
  verifier("#665 negatif, vivier : residus de la colonne J-1 gardes dans le vivier, replications differentes, observe inchange",
           { x <- faux(avec(".mw_pool_residus", function(aj, j_degeneres = NULL) orig(aj, integer(0)),
                            tz_reduction(ttol, tol = 1e-8)))
             "repliques_12" %in% x && !"observe_12" %in% x })
})
```

Sortie [V] :

```
  [ok  ] #665 8 x 6 a colonne J-1 degeneree = 8 x 5 : garde, 12 statistiques identical() (observe et 99 replications), Alpha au facteur 22/25, 13 p_mc
  [ok  ] #665 8 x 5 a colonne J-1 degeneree = 8 x 4 (fonctions internes ; run_engine() refuse un 8 x 4), Alpha au facteur 18/22
  [ok  ] #665 colonne J-1 degeneree a la tolerance (estimateur direct non nul) : memes egalites, Alpha a 1e-8 pres
  [ok  ] #665 triangles simules retires (cumul non strictement positif) dans les deux bootstraps : memes egalites
  [ok  ] #665 8 x 6 : mw_tests(), memes lignes que le 8 x 5 ; type, p_mc, p_retenue, nature_p et verdict identical() ligne a ligne, p de famille et p globale comprises
  [ok  ] #665 negatif : 8 x 6 a colonne J-1 non degeneree, aucune egalite
  [ok  ] #665 negatif, simulation : colonne J-1 tiree avec la regle de minimum (predicat anterieur a #620), replications d'Alpha seules differentes
  [ok  ] #665 negatif, ensemble fige : colonnes degenerees non exclues, 12 statistiques differentes
  [ok  ] #665 negatif, vivier : residus de la colonne J-1 gardes dans le vivier, replications differentes, observe inchange
   9 assertions : 9 ok, 0 echec(s), 0 echec(s) attendu(s), 0 succes inattendu(s)  (19.6 s)
```

Inséré dans une copie du fichier : 165 assertions sur 165, 66 s [V].

**Deux points pour `coder`.**

- Le cas négatif « simulation » laisse les 13 p_mc identiques à B = 99 : un test qui ne comparerait que les p-values ne garderait pas cette règle. Il faut comparer les réplications d'`Alpha`.
- Les cas « ensemble figé » et « vivier » demandent le triangle dégénéré *à la tolérance*. Pour une dégénérescence exacte, `mw_residus()` écarte déjà la colonne parce que son σ̂² est nul.

**Critères d'acceptation** : les neuf assertions passent ; aucun fichier de `R/` ni référence modifié ; batterie complète verte. **Impact sur les résultats** : aucun.

### 1.4 Textes pour le `.tex`

Budget de `mw:m1d` : 12 479 caractères au contrôle, plafond 12 800 ; l'ajout du point 3 en compte environ 130.

**(1) `sec:boot-mw`, « Statut »** (absorbe m-6 : la phrase au pronom ambigu disparaît). Remplacer, de « aucun théorème ne couvre cette convention » à « il n'est pas mesuré quand la colonne $J-1$ est dégénérée. », par :

```latex
aucun théorème ne couvre cette convention à $T = 8$. Le niveau des tests n'est connu que par le
constat de simulation sous un plan de §\ref{sec:trapeze-niveau}, qui ne se transpose ni à
d'autres paramètres ni à d'autres géométries.

\emph{Colonne $J-1$ dégénérée d'un trapèze~: réduction exacte.} Quand la colonne $J-1$ d'un trapèze
est dégénérée, la batterie de tests est celle du même trapèze privé de sa dernière colonne. À
tirages égaux, les douze statistiques autres que celle de la famille~$\alpha$ sont identiques, à
l'observé et dans chaque réplication~; celle de la famille~$\alpha$ est multipliée partout par le
même facteur $\sum' n_j/\sum_j n_j$ (fiche~\ref{mw:m1d}), à un écart près de l'ordre de la tolérance
du prédicat, sans effet sur les rangs hors d'égalités à cette tolérance. Les p-values de
Monte-Carlo, les p de famille, la p globale et les verdicts sont donc ceux du trapèze réduit~; à
tirages non alignés, ils ont la même loi. C'est une propriété du calcul, non une approximation~: la
colonne est exclue par l'ensemble figé, aucun de ses résidus n'entre dans le vivier, la colonne
$J-2$ est tirée avec la même variance dans les deux trapèzes, et la colonne $J-1$, tirée la
dernière avec une amplitude négligeable, n'alimente aucune autre cellule et ne fait retirer aucun
triangle. Elle est contrôlée au bit près sur des trapèzes construits
(\code{tests/unitaires/}\allowbreak\code{test\_merz\_wuthrich\_trapeze.R}). Si la dernière colonne
du trapèze réduit est elle aussi dégénérée, la réduction se répète. Trois conséquences~: (i)~aucun
test ne porte sur la colonne $J-1$, et un \code{OK} n'en dit rien~; (ii)~sous un modèle de Mack à
$\sigma_{J-1} = 0$, le niveau des tests est celui de la géométrie plus courte d'une colonne, soit,
pour un $8\times6$ et un $8\times7$, celui d'un $8\times5$ et d'un $8\times6$, constat de simulation
de §\ref{sec:trapeze-niveau}, avec son plan et ses réserves~; (iii)~un $8\times5$ fait exception~:
il se réduit à un $8\times4$, géométrie que l'outil refuse en entrée (D(2)(c)) et dont le niveau
n'est mesuré sous aucun plan. La réduction ne vaut ni pour la MSEP, ni pour
$\sigma_{\mathrm{USP}}$, ni pour \code{sigma\_boot} et l'intervalle bootstrap, où la colonne $J-1$
garde la valeur de la règle de minimum.
```

**(2) `sec:trapeze-niveau`.** Après « Le constat ne se transpose ni à d'autres paramètres ni à d'autres géométries », remplacer le point-virgule par :

```latex
, sauf un trapèze à colonne $J-1$ dégénérée, qui se ramène exactement à la géométrie plus courte
d'une colonne (section~\ref{sec:boot-mw})~;
```

**(3) `mw:m1d`, rubrique 6.** La phrase « Sur un trapèze, son niveau est légèrement libéral sur le $8\times6$ du plan mesuré, sous E au seuil $0{,}10$ (§\ref{sec:trapeze-niveau}). » devient :

```latex
Sur un trapèze, son niveau est légèrement libéral sur le $8\times6$ du plan mesuré, sous E au seuil
$0{,}10$ (§\ref{sec:trapeze-niveau})~; colonne $J-1$ dégénérée~: niveau du trapèze privé de cette
colonne, non mesuré pour un $8\times5$ (section~\ref{sec:boot-mw}).
```

Aucun autre passage du `.tex`, de `CONTEXT.md` ni des ADR ne dit ce niveau « non mesuré » [V, `grep`], hors l'ADR 0005.

### 1.5 Annotation de l'ADR 0005

Dans l'annotation du 26/11/2026, « Statut épistémique », après « le niveau du test dans le cas dégénéré n'est pas mesuré. » :

> *[Remplacé le 25/12/2026 : annotation du même jour, #665.]*

En fin de fichier :

> ## Annotation du 25 décembre 2026 — trapèze à colonne J−1 dégénérée : réduction exacte au trapèze privé de cette colonne (CV-7, #665, branche B5)
>
> **Origine.** Constat AM-1 d'`actuary-approfondi`, fiche CV-7 de la revue de version 4.0.0 ; décision du mainteneur du 23/12/2026 : la mention « niveau non mesuré » est remplacée par la propriété exacte, gardée par un test unitaire.
>
> **La propriété.** À tirages alignés, les douze statistiques autres que celle de la famille α sont identiques au bit près à celles du trapèze privé de sa dernière colonne, à l'observé et dans chaque réplication ; celle de la famille α l'est au facteur Σ′n_j / Σn_j près. Les p-values de Monte-Carlo, les p de famille, la p globale et les verdicts sont ceux du trapèze réduit. Elle vaut pour une colonne dégénérée exactement ou à la tolérance de 1e-12, et avec retirage de triangles. Démontrée par lecture du code, contrôlée au bit près par `tests/unitaires/test_merz_wuthrich_trapeze.R` à B = 99.
>
> **Ce dont elle dépend.** Trois règles à la fois : l'ensemble figé des colonnes dégénérées, le vivier sans leurs résidus, et la simulation de la colonne J−1 avec son estimateur direct (Décision du 26 novembre 2026, point 1). Le test a un cas négatif pour chacune : qui modifie l'une d'elles le verra échouer.
>
> **Ce qui en découle.** « Le niveau du test dans le cas dégénéré n'est pas mesuré » (26 novembre 2026, « Statut épistémique ») se lit désormais : sous un modèle de Mack à σ_{J−1} = 0, ce niveau est celui de la géométrie plus courte d'une colonne, constat de simulation de #612 pour un 8 × 6 et un 8 × 7. **Exception** : un 8 × 5 se réduit à un 8 × 4, refusé en entrée par D(2)(c) et mesuré sous aucun plan.
>
> **Ce qui ne change pas.** Le code, σ_USP, les p-values, les verdicts, les références et la Décision du 26 novembre 2026.
>
> Issue : #665. Pièces : `docs/revues/20261223-revue-version-4.0.0/actuary-3-relecture-merz-wuthrich.md`, § 2 ; @chemin de versement du présent rapport@.

---

## 2. #667 — bande à lire à δ̂ intérieur, et sa mesure

### 2.1 Ce qu'on sait avant de mesurer

- **Exact, sans ex æquo.** À rang k fixé, le taux de (4.17) est la proportion des courbes qui sortent de la bande de même rang construite sur les autres. Il estime donc sans biais la probabilité qu'une courbe nouvelle de même loi sorte d'une bande de rang k construite sur B − 1 courbes. Argument élémentaire d'échangeabilité, vérifié par retrait effectif de chaque ligne pour k = 1 à 4 [V].
- **Non couvert par cet argument** : k* est choisi sur les courbes qui forment la bande. D'où la mesure. On attend un taux un peu sous 10 %, la règle retenant le plus grand rang dont le taux ne dépasse pas 0,10.
- **Un seul jeu suffit-il ?** Pour le niveau de la bande conditionnelle, oui : l'argument ne dépend pas du jeu, et un jeu suffirait à remplacer « mesuré par rien ». Pour comparer les deux bandes, non : l'écart dépend de la part des tirages intérieurs et de la forme des lois. Le protocole prend donc trois jeux, pour un coût faible.

### 2.2 Protocole

**Fichiers.**

| Fichier | Rôle |
|---|---|
| `tests/niveau_bandes_regime_t8.R` | script hors CI |
| `tests/outils_mesure_enveloppes.R` | fonctions pures partagées |
| `tests/unitaires/test_niveau_bandes_regime.R` | tests des fonctions pures, avec cas négatifs |
| `docs/tableaux/<AAAAMMJJ>-issue667-niveau-bandes-regime.md` et `…-brut.tsv` | sortie datée ; une ligne du brut par jeu, graphique et graine |

**Partage (règle CV-20).** `tests/mesure_enveloppe_qq_t8.R` définit déjà `ordres()` et `taux_hors_echantillon()`. Les deux scripts chargent `outils_mesure_enveloppes.R` ; l'ancien remplace ses deux copies. Contrôle : sa sortie complète est inchangée hors commit et durée (environ deux minutes). Le relevé cite l'empreinte md5 du script, d'`outils_tests.R`, d'`outils_mesure_dw.R` (`empreintes_code()`) et d'`outils_mesure_enveloppes.R`.

**Jeux.** Pour chacun, δ̂ est intérieur et le moteur est en variante V3b.

| Jeu | Volumes | Montants y |
|---|---|---|
| J2 | `donnees_ln_interieur.csv` | ceux du fichier (cas `premium_interieur`) |
| S2 | volumes de J2 | simulés par `usp_simuler()` : β et γ ajustés à J2, δ = 0,5 |
| S1 | volumes de J1 (`donnees_ln.csv`, resserrés) | simulés de même : β et γ ajustés à J1, δ = 0,5 |

Règle de choix de S2 et S1, fixée d'avance : **première** graine, dans l'ordre, dont le δ̂ (`usp_ajuster()`, `usp_regime()`) est intérieur. Le relevé imprime les y, δ̂, σ̂ et la graine retenue.

**Tirages.**

| Élément | Valeur |
|---|---|
| Bandes | G = 20 bootstraps `usp_bootstrap(fit, B = 999)` par jeu ; graine 667 000 000 + 1 000 × rang du jeu + g |
| Courbes indépendantes | un bootstrap de B = 8 000 par jeu ; graine 667 900 000 + rang. `z_boot_regime` donne les courbes du régime intérieur ; `z_boot`, toutes les courbes, avec leur régime |
| Choix des jeux simulés | graines 667 500 000 + 1 000 × rang + essai, 200 essais au plus |
| Flux complémentaire | graine + 539 169 (moteur). Le script vérifie que toutes les graines, flux compris, sont distinctes |

Ces graines n'ont servi ni à la relecture (1001 à 1008, 424242) ni au pilote (123 000 000 et suivantes) : l'exécution officielle est une confirmation indépendante. *À dire dans l'en-tête* : la relecture et le pilote étaient connus quand le critère a été écrit.

**Bandes mesurées** : simultanées conditionnelle et inconditionnelle, pour le QQ-plot et la dispersion-niveau, par les fonctions du moteur (`engine_enveloppes_regime()`, `engine_enveloppe_qq()`, `engine_enveloppe_spread()`), sans réécriture. Sortie d'une courbe : au moins une valeur **strictement** hors de la bande.

**Quantités**, par jeu et graphique :

| | Bande | Courbes | Rôle |
|---|---|---|---|
| Q1 | conditionnelle | régime intérieur | **principale** |
| Q2 | inconditionnelle | régime intérieur | comparaison |
| Q3 | Q2 − Q1, apparié (mêmes graines, mêmes courbes) | régime intérieur | comparaison |
| Q4 | hors de la conditionnelle seule ; de l'inconditionnelle seule ; des deux ; de l'une ou l'autre | régime intérieur | cas de désaccord |
| Q5 | inconditionnelle | toutes ; au bord | descriptif |
| Q6 | ponctuelle conditionnelle | régime intérieur | descriptif |
| Q7 | conditionnelle | toutes | cas négatif de la mesure |

**Estimateur et erreur.** Moyenne sur les 20 graines du taux de sortie. Erreur Monte-Carlo : √(s_g²/G + s_c²/N), où s_g² est la variance des taux entre graines et s_c² celle, entre courbes, de la fréquence de sortie. Elle compose les deux aléas et majore légèrement l'erreur (terme résiduel compté deux fois). Intervalle à 95 % : Student à 19 degrés de liberté, par cellule, sans correction de multiplicité (à écrire). Précision au pilote : 0,3 à 0,5 point [V]. Cette erreur est fonction de G, N et B, **non de T**.

**Critère de lecture, fixé avant l'exécution officielle.**

- **K1, niveau (Q1, six cellules).** *Au niveau* si l'intervalle est contenu dans [0,08 ; 0,12] ; *hors niveau* s'il en est disjoint ; *non tranché* sinon. La marge est un choix de lecture : c'est ce que « environ un cas sur dix » peut couvrir (d'un cas sur 12,5 à un sur 8,3).
  - Six cellules au niveau : textes du § 2.4 tels quels.
  - Une cellule non tranchée : le texte donne ses chiffres et retire « environ un cas sur dix » pour elle.
  - Une cellule hors niveau : arrêt, retour à `actuary` avant tout texte.
- **K2, comparaison (Q3).** La bande inconditionnelle *sort moins souvent* si l'intervalle de Q3 est tout entier négatif, *plus souvent* s'il est tout entier positif ; sinon *écart non établi*. Le texte nomme les cellules.
- **K3.** Q4, Q5 et Q6 sont rapportées sans critère.
- Aucune relance à d'autres graines, aucun choix de cellules après lecture. **La règle de lecture du § 2.4 ne dépend pas de K2** : elle est décidée et repose sur la loi de référence, non sur la mesure.

**Contrôles bloquants** (code de sortie 1, aucun fichier écrit) :

1. md5 de `R/engine.R` et des scripts égaux au début et à la fin.
2. Référence `premium_interieur` : enveloppes recalculées (B = 999, graine 20260831) conformes par `comparer_objets()` (102 feuilles, 0 écart au prototype [V]).
3. Pour chaque bande, le compte (4.17) refait sur les courbes recalculées par le script redonne exactement `taux_global_simultane`. Ce contrôle garantit que les courbes comparées sont celles du moteur.
4. Variante V3b, k* défini et au moins 500 tirages retenus à chaque bootstrap ; au moins 4 000 courbes indépendantes du régime intérieur ; 20 graines par cellule. Le plafond du moteur peut être atteint sur S1 (938 retenus au minimum au pilote) : le relevé donne les effectifs.
5. Graines toutes distinctes ; aucune ligne z* commune entre construction et échantillon indépendant.
6. **Cas négatif de la mesure** : Q7 doit être *hors niveau* dans les six cellules (17,5 à 25,9 % au pilote). Si la mesure ne voyait pas cet écart, elle ne prouverait rien sur Q1.

**Cas négatifs des contrôles**, dans le test unitaire (prototype exécuté, 7 assertions sur 7 [V]) : lissage à f = 0,5, compte (4.17) différent ; compte strict au lieu de large, différent ; matrice vide ou à une seule graine refusée ; les trois classes de K1 et de K2 obtenues sur des intervalles fabriqués. À ajouter par `coder` : graines en double, md5 altéré, effectif insuffisant.

**Options** : `--essai` (2 graines, B indépendant de 1 000, non versionnable), `--processus` (4 au plus, sans effet sur le résultat), `--ecrire` avec les gardes habituelles (`commit_depot()`, `motifs_non_versionnable()`, `garde_ecrasement()`).

**Durée** : 7 min 10 s au pilote complet, 4 processus [V] ; compter huit à dix minutes avec les contrôles.

**Prototype.** Fonctions pures :

```r
# (prototype) Lignes entierement finies d'une matrice de residus z*.
env_lignes_finies <- function(Z) Z[apply(is.finite(Z), 1L, all), , drop = FALSE]
# Courbes comparees aux bandes : statistiques d'ordre (QQ-plot) ; courbe lissee
# de racine(|z*|) aux parametres du moteur (dispersion-niveau).
env_courbes_qq <- function(Z, x = NULL) t(apply(env_lignes_finies(Z), 1L, sort))
env_courbes_spread <- function(Z, x, f = SPREAD_LOWESS_F, iter = SPREAD_LOWESS_ITER)
  t(apply(env_lignes_finies(Z), 1L, function(z) stats::lowess(x, sqrt(abs(z)), f = f, iter = iter)$y))
# Sortie d'une courbe nouvelle : au moins une valeur STRICTEMENT hors bande.
env_sorties <- function(L, bas, haut) {
  n <- nrow(L); rowSums(L < rep(bas, each = n) | L > rep(haut, each = n)) > 0
}
# Compte de l'eq. (4.17), inegalites larges, sur les courbes de construction.
env_compte_417 <- function(L, bas, haut) {
  n <- nrow(L); sum(rowSums(L <= rep(bas, each = n) | L >= rep(haut, each = n)) > 0)
}
# Taux moyen d'une matrice logique courbes x graines, erreur Monte-Carlo
# composee (entre graines et entre courbes) et intervalle a 95 % (Student a
# G - 1 degres de liberte).
env_estimer <- function(H) {
  stopifnot(is.matrix(H), nrow(H) > 1L, ncol(H) > 1L, !anyNA(H))
  pg <- colMeans(H); G <- ncol(H); m <- mean(H)
  se <- sqrt(stats::var(pg) / G + stats::var(rowMeans(H)) / nrow(H)); q <- stats::qt(0.975, G - 1L)
  c(taux = m, err = se, bas = m - q * se, haut = m + q * se, min = min(pg), max = max(pg))
}
ENV_MARGE_NIVEAU <- c(0.08, 0.12)
env_classer_niveau <- function(e, marge = ENV_MARGE_NIVEAU)
  if (e[["bas"]] >= marge[1L] && e[["haut"]] <= marge[2L]) "au niveau" else
    if (e[["haut"]] < marge[1L] || e[["bas"]] > marge[2L]) "hors niveau" else "non tranche"
env_classer_ecart <- function(e)
  if (e[["haut"]] < 0) "sort moins souvent" else if (e[["bas"]] > 0) "sort plus souvent" else "ecart non etabli"
```

Corps de la mesure (pilote ; `coder` y ajoute options, contrôles et écriture) :

```r
# Prototype de tests/niveau_bandes_regime_t8.R (#667). Usage : Rscript proto667.R BASE G B_IND
a <- as.numeric(commandArgs(TRUE)); BASE <- a[1]; G <- a[2]; B_IND <- a[3]; B <- 999
t0 <- Sys.time()
OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT); for (n in ls(OT)) assign(n, get(n, OT))
md5 <- tools::md5sum("R/engine.R")
# --- aides (tests/outils_mesure_enveloppes.R) ---
lignes_finies <- function(Z) Z[apply(is.finite(Z), 1L, all), , drop = FALSE]
courbes_qq <- function(Z, x) t(apply(lignes_finies(Z), 1L, sort))
courbes_spread <- function(Z, x, f = SPREAD_LOWESS_F) t(apply(lignes_finies(Z), 1L, function(z) stats::lowess(x, sqrt(abs(z)), f = f, iter = SPREAD_LOWESS_ITER)$y))
sorties_strictes <- function(L, bas, haut) { n <- nrow(L); rowSums(L < rep(bas, each = n) | L > rep(haut, each = n)) > 0 }
compte_417 <- function(L, bas, haut) { n <- nrow(L); sum(rowSums(L <= rep(bas, each = n) | L >= rep(haut, each = n)) > 0) }
# estimateur : H = matrice courbes x graines de booleens
estimer <- function(H) { pg <- colMeans(H); pc <- rowMeans(H); g <- ncol(H); n <- nrow(H)
  se <- sqrt(stats::var(pg) / g + stats::var(pc) / n); m <- mean(H); c(taux = m, se = se, bas = m - stats::qt(.975, g - 1) * se, haut = m + stats::qt(.975, g - 1) * se, min = min(pg), max = max(pg)) }
COURBES <- list(qq = courbes_qq, spread = courbes_spread)
bandes <- function(b, x) { z <- sort(stats::qnorm(stats::ppoints(length(x)))); er <- engine_enveloppes_regime(b, x, z)
  q <- engine_enveloppe_qq(b$z_boot, length(x)); s <- engine_enveloppe_spread(b$z_boot, x)
  list(qq = list(cond = c(list(bandes = er$qq$bandes), er$qq[c("k", "taux_global_simultane", "B_eff")]), incond = c(list(bandes = as.data.frame(q$bandes)), q$info[c("k", "taux_global_simultane", "B_eff")])),
       spread = list(cond = er$spread[c("bandes", "k", "taux_global_simultane", "B_eff")], incond = s[c("bandes", "k", "taux_global_simultane", "B_eff")])) }
interieur <- function(d, x) !usp_regime(d, x)$delta_au_bord
# --- jeux ---
lire <- function(f) utils::read.csv(file.path("tests/donnees", f))
j2 <- lire("donnees_ln_interieur.csv"); j1 <- lire("donnees_ln.csv")
jeu_simule <- function(d, rang) { f <- usp_ajuster(d$xt, d$yt); f$delta <- 0.5; f$pi <- usp_noyau(0.5, f$gamma, f$x, f$y, f$xbar)$pi
  for (e in 1:200) { y <- engine_sous_graine(BASE + 500000 + 1000 * rang + e, usp_simuler(f)); h <- usp_ajuster(f$x, y); if (interieur(h$delta, f$x)) return(list(x = f$x, y = y, essai = e, fit = h)) }
  stop("aucun jeu") }
JEUX <- list(J2 = list(x = j2$xt, y = j2$yt, essai = NA, fit = usp_ajuster(j2$xt, j2$yt)), V2 = jeu_simule(j2, 2), V1 = jeu_simule(j1, 3))
for (n in names(JEUX)) with(JEUX[[n]], cat(n, "essai", essai, "delta", round(fit$delta, 4), "sigma", round(fit$sigma, 4), "y", round(y, 2), "\n"))
taches <- expand.grid(g = 0:G, jeu = seq_along(JEUX)); taches <- taches[order(taches$g > 0, -taches$jeu), ]
faire <- function(i) { g <- taches$g[i]; j <- taches$jeu[i]; J <- JEUX[[j]]; t1 <- Sys.time()
  b <- if (g == 0) usp_bootstrap(J$fit, B = B_IND, seed = BASE + 900000 + j) else usp_bootstrap(J$fit, B = B, seed = BASE + 1000 * j + g)
  r <- b[c("z_boot_regime", "z_boot", "p_mc_regime")]; r$int <- if (g == 0) vapply(b$delta_boot, interieur, NA, x = J$x)
  if (g > 0) { r$ban <- bandes(b, J$x); r$c3 <- all(unlist(lapply(names(COURBES), function(gr) lapply(c("cond", "incond"), function(v) { e <- r$ban[[gr]][[v]]
      L <- COURBES[[gr]](if (v == "cond") b$z_boot_regime else b$z_boot, J$x); isTRUE(compte_417(L, e$bandes$sim_bas, e$bandes$sim_haut) / e$B_eff == e$taux_global_simultane) })))) }
  r$duree <- as.numeric(difftime(Sys.time(), t1, units = "secs")); r }
R <- parallel::mclapply(seq_len(nrow(taches)), faire, mc.cores = 4, mc.preschedule = FALSE)
stopifnot(!any(vapply(R, inherits, NA, "try-error")))
pct <- function(v) sprintf("%5.2f", 100 * v)
for (j in seq_along(JEUX)) { J <- JEUX[[j]]; I <- R[[which(taches$g == 0 & taches$jeu == j)]]; S <- R[which(taches$g > 0 & taches$jeu == j)]
  cat("\n==", names(JEUX)[j], ": independant", nrow(I$z_boot_regime), "int ;", nrow(lignes_finies(I$z_boot)), "tous, part int", mean(I$int), "; tirages", I$p_mc_regime$tirages, "; duree ind", round(I$duree), "s, moy", round(mean(vapply(S, `[[`, 0, "duree"))), "s ; c3", all(vapply(S, `[[`, NA, "c3")), "; retenus min", min(vapply(S, function(s) s$p_mc_regime$retenus, 0)), "\n")
  for (gr in names(COURBES)) { Lc <- COURBES[[gr]](I$z_boot_regime, J$x); Lu <- COURBES[[gr]](I$z_boot, J$x)
    H <- function(L, v, b1 = "sim_bas", b2 = "sim_haut") vapply(S, function(s) { e <- s$ban[[gr]][[v]]$bandes; sorties_strictes(L, e[[b1]], e[[b2]]) }, logical(nrow(L)))
    Hc <- H(Lc, "cond"); Hu <- H(Lc, "incond"); Hm <- H(Lu, "incond"); Hn <- H(Lu, "cond")
    Q <- rbind(cond_int = estimer(Hc), incond_int = estimer(Hu), diff = estimer(Hu - Hc), cond_seule = estimer(Hc & !Hu), incond_seule = estimer(Hu & !Hc), une_ou_autre = estimer(Hc | Hu),
       incond_tous = estimer(Hm), incond_bord = estimer(Hm[!I$int, ]), NEG_cond_tous = estimer(Hn), ponct_cond_int = estimer(H(Lc, "cond", "bas", "haut")))
    k <- function(v) paste(range(vapply(S, function(s) as.numeric(s$ban[[gr]][[v]]$k), 0)), collapse = "-"); cat(gr, "k cond", k("cond"), "incond", k("incond"), "\n"); print(round(100 * Q, 2)) } }
stopifnot(identical(md5, tools::md5sum("R/engine.R"))); print(Sys.time() - t0)
```

Sortie du pilote (graines 123 000 000 et suivantes ; taux en % ; `V2` et `V1` y désignent S2 et S1 ; **aucun de ces chiffres ne va au `.tex`**) :

```
J2 essai NA delta 0.664 sigma 0.069 y 29.92 56.9 101.25 123.06 207.23 105.91 68.59 40.05 
V2 essai 3 delta 0.4903 sigma 0.057 y 39.68 51.59 74.85 127.27 223.94 104.82 69.26 38.3 
V1 essai 8 delta 0.3158 sigma 0.0706 y 73.98 84.73 78.14 70.58 76.19 82.06 106.99 99.65 

== J2 : independant 8000 int ; 8000 tous, part int 0.223375 ; tirages 35124 ; duree ind 86 s, moy 13 s ; c3 TRUE ; retenus min 999 
qq k cond 6-7 incond 6-8 
                taux   se   bas  haut   min   max
cond_int        9.44 0.38  8.65 10.23  6.62 11.61
incond_int      7.63 0.35  6.90  8.37  6.01 10.31
diff           -1.81 0.35 -2.55 -1.07 -3.92  2.17
cond_seule      3.61 0.25  3.08  4.14  1.70  5.34
incond_seule    1.80 0.19  1.41  2.19  0.98  3.88
une_ou_autre   11.24 0.40 10.40 12.08  8.38 13.68
incond_tous     9.12 0.37  8.34  9.90  7.65 12.01
incond_bord     9.53 0.41  8.66 10.39  7.97 12.51
NEG_cond_tous  17.50 0.52 16.41 18.59 14.05 21.02
ponct_cond_int 51.95 0.61 50.67 53.22 50.02 54.09
spread k cond 7-8 incond 7-8 
                taux   se   bas  haut   min   max
cond_int        9.79 0.35  9.07 10.52  8.22 10.85
incond_int      5.96 0.29  5.35  6.57  4.15  7.27
diff           -3.83 0.27 -4.39 -3.26 -6.04 -2.43
cond_seule      4.34 0.25  3.83  4.86  3.11  6.04
incond_seule    0.52 0.09  0.33  0.70  0.00  1.31
une_ou_autre   10.31 0.35  9.57 11.05  8.53 11.31
incond_tous     9.53 0.35  8.80 10.25  7.54 10.70
incond_bord    10.72 0.40  9.87 11.56  8.64 12.02
NEG_cond_tous  21.71 0.52 20.63 22.79 18.64 23.99
ponct_cond_int 44.99 0.59 43.76 46.22 42.85 46.65

== V2 : independant 8000 int ; 8000 tous, part int 0.227 ; tirages 35570 ; duree ind 87 s, moy 12 s ; c3 TRUE ; retenus min 999 
qq k cond 7-8 incond 7-7 
                taux   se   bas  haut   min   max
cond_int        9.37 0.34  8.67 10.07  7.86 10.91
incond_int      7.91 0.34  7.20  8.63  5.79  9.30
diff           -1.46 0.33 -2.15 -0.76 -5.12  0.25
cond_seule      3.30 0.25  2.78  3.82  1.57  5.96
incond_seule    1.84 0.18  1.45  2.22  0.71  3.16
une_ou_autre   11.21 0.38 10.42 12.00  9.46 12.65
incond_tous     9.27 0.35  8.54 10.01  7.11 11.07
incond_bord     9.59 0.40  8.77 10.42  7.42 11.59
NEG_cond_tous  17.54 0.49 16.51 18.58 14.46 20.29
ponct_cond_int 50.68 0.66 49.29 52.06 47.56 53.56
spread k cond 7-8 incond 7-8 
                taux   se   bas  haut   min   max
cond_int        9.70 0.35  8.97 10.44  7.99 11.10
incond_int      5.70 0.29  5.09  6.32  4.51  8.18
diff           -4.00 0.25 -4.51 -3.49 -5.16 -2.35
cond_seule      4.51 0.23  4.04  4.99  3.36  5.61
incond_seule    0.51 0.08  0.34  0.69  0.00  1.56
une_ou_autre   10.22 0.37  9.44 11.00  8.39 12.09
incond_tous     9.08 0.38  8.28  9.88  7.60 12.44
incond_bord    10.10 0.44  9.17 11.02  8.49 13.78
NEG_cond_tous  20.68 0.55 19.53 21.84 17.19 23.35
ponct_cond_int 46.30 0.60 45.04 47.57 44.01 48.23

== V1 : independant 8000 int ; 8000 tous, part int 0.04325 ; tirages 199817 ; duree ind 290 s, moy 36 s ; c3 TRUE ; retenus min 938 
qq k cond 7-8 incond 7-8 
                taux   se   bas  haut   min   max
cond_int        9.86 0.38  9.05 10.66  8.06 11.68
incond_int      9.44 0.42  8.57 10.32  7.20 11.46
diff           -0.42 0.46 -1.39  0.56 -3.55  2.95
cond_seule      3.64 0.24  3.13  4.15  2.62  5.21
incond_seule    3.22 0.31  2.57  3.88  0.98  5.90
une_ou_autre   13.08 0.42 12.20 13.97 10.20 14.89
incond_tous     8.56 0.40  7.71  9.40  6.55 10.60
incond_bord     8.51 0.41  7.65  9.36  6.47 10.58
NEG_cond_tous  21.31 0.58 20.10 22.52 18.42 24.96
ponct_cond_int 48.41 0.61 47.14 49.68 45.82 50.70
spread k cond 8-10 incond 8-9 
                taux   se   bas  haut   min   max
cond_int        9.35 0.40  8.50 10.19  5.74 11.21
incond_int      5.05 0.29  4.43  5.66  3.75  7.25
diff           -4.30 0.35 -5.04 -3.56 -7.09 -1.35
cond_seule      5.06 0.31  4.41  5.72  2.01  7.22
incond_seule    0.76 0.14  0.48  1.05  0.07  2.53
une_ou_autre   10.11 0.43  9.22 11.00  6.40 12.51
incond_tous     8.71 0.38  7.91  9.51  6.51 10.44
incond_bord     8.84 0.39  8.02  9.65  6.62 10.50
NEG_cond_tous  25.86 0.92 23.93 27.79 15.78 33.19
ponct_cond_int 41.69 0.65 40.34 43.04 39.36 45.73
Time difference of 7.164439 mins
code 0
```

Lecture : Q1 au niveau dans les six cellules ; Q3 négatif dans cinq, non établi pour le QQ-plot de S1.

### 2.3 Ce que la mesure établit, ce qu'elle n'établit pas

**Elle établit** (constat de simulation, trois jeux, T = 8) :

- la fréquence à laquelle une courbe tirée sous le modèle *ajusté*, à δ̂** intérieur, sort de chaque bande ;
- que la bande conditionnelle a, ou non, le niveau annoncé pour les courbes de son régime ;
- ce que coûte de choisir la bande après avoir vu la courbe.

**Elle n'établit pas** :

- *Le niveau sous le vrai modèle à T = 8.* Dans le monde du bootstrap, la courbe et la bande partagent les mêmes paramètres. Une courbe observée vient de paramètres inconnus, la bande de paramètres estimés sur huit points : cette erreur de substitution n'est pas mesurée. Elle pèse aussi sur la bande inconditionnelle, et aucune publication que je connaisse ne la chiffre (recherche non faite ici).
- *Le bien-fondé du conditionnement* : le régime n'est pas ancillaire. Un bon niveau conditionnel ne crée pas ce principe.
- *La puissance* : rien sur la fréquence de sortie sous une hétéroscédasticité ou une non-normalité.
- *Une portée générale* : trois jeux, deux profils de volumes, une taille T.

Mesurer le niveau sous un vrai modèle est faisable : un bootstrap prend environ 13 s sur J2, soit près d'une heure à 4 processus pour 1 000 jeux et une erreur d'environ un point. C'est hors du budget et de la décision CV-16 ; je ne le demande pas.

### 2.4 Règle de lecture et textes

**(1) `.tex`, « Enveloppes conditionnelles au régime de $\hat\delta$ »** (tête des fiches détaillées). Remplacer de « \emph{Ce qui n'est pas établi} » à « l'enveloppe inconditionnelle d'un seul jeu. » par :

```latex
\emph{Règle de lecture.} À $\hat\delta$ intérieur, la bande qui se lit est la \textbf{bande
simultanée conditionnelle} (tirets)~: sa loi de référence est celle des p-values de Monte-Carlo de
la page. (i)~La courbe en sort~: c'est un écart que le modèle ajusté produit dans environ un cas sur
dix parmi les tirages à $\hat\delta^{**}$ intérieur, que la courbe reste ou non dans la bande
inconditionnelle. (ii)~La courbe ne sort que de la bande inconditionnelle~: ce n'est pas un écart au
sens de cette règle~; cette bande mêle des réplications au bord et situe la courbe parmi tous les
régimes. (iii)~La courbe reste dans la bande conditionnelle~: ce n'est pas une preuve d'adéquation.
(iv)~La bande simultanée conditionnelle manque (moins de 500 tirages retenus, ou aucun rang
admissible)~: aucune sortie ne se lit globalement, la bande inconditionnelle ne la remplace pas. La
bande se choisit par le régime de $\hat\delta$, jamais par la position de la courbe. Au bord,
l'enveloppe inconditionnelle, seule tracée, est celle qui se lit. Pour le QQ-plot, «~la courbe~»
désigne l'ensemble des points.

\emph{Niveau mesuré} (constat de simulation dans le monde du bootstrap, $T = 8$, trois jeux à
$\hat\delta$ intérieur, dont \code{premium\_interieur}~; vingt bootstraps de $B = 999$ par jeu, jusqu'à 8\,000
courbes indépendantes du régime intérieur~; script
\code{tests/}\allowbreak\code{niveau\_bandes\_regime\_t8.R}, sortie
\code{docs/tableaux/}\allowbreak\code{@AAAAMMJJ@-}\allowbreak\code{issue667-niveau-bandes-regime.md})~: une
courbe du régime intérieur sort de la bande conditionnelle dans @Q1 min@ à @Q1 max@~\% des cas selon
le jeu pour le QQ-plot, @Q1 min@ à @Q1 max@~\% pour la dispersion-niveau (erreur de Monte-Carlo
d'au plus @err max@~point), au niveau annoncé dans la marge de 8 à 12~\% fixée avant la mesure. Elle
sort de la bande inconditionnelle dans @Q2 min@ à @Q2 max@~\% et @Q2 min@ à @Q2 max@~\% des cas~:
@phrase K2@. Compter une sortie de l'une ou de l'autre porterait le taux à @Q4 min@ à @Q4 max@~\%~;
ne retenir que les sorties des deux le ramènerait à @Q4 min@ à @Q4 max@~\%. \emph{Ce qui n'est pas
établi}~: la courbe et la bande partagent ici les paramètres du modèle ajusté~; le niveau sous le
vrai modèle, dont les paramètres sont estimés sur huit observations, n'est pas mesuré, ni la
puissance de cette lecture. Le régime n'étant pas ancillaire, aucun principe ne fonde à lui seul ce
conditionnement, et aucun résultat ne le fonde à $T = 8$.
```

`@phrase K2@`, selon le résultat :

- six cellules négatives : « elle y est trop large, donc conservatrice, pour les deux graphiques sur les trois jeux » ;
- QQ-plot non établi sur un jeu (cas du pilote) : « elle y est trop large, donc conservatrice, pour la dispersion-niveau sur les trois jeux et pour le QQ-plot sur deux, l'écart n'étant pas établi sur le troisième (volumes resserrés) » ;
- autre configuration : retour à `actuary`.

**(2) `fiche:qqnorm`, dernière phrase** (longueur voisine ; la fiche est à 10 495 caractères) :

```latex
À $\hat\delta$ intérieur, la bande simultanée qui se lit est la conditionnelle, tracée en tirets, et
non celle-ci (règle de lecture en tête des fiches détaillées de la section~\ref{sec:graphiques}).
```

**(3) `fiche:spread-location`, paragraphe « Enveloppe conditionnelle »** : après « des contours conditionnels au régime intérieur s'y superposent », remplacer la parenthèse par :

```latex
, et la bande simultanée qui se lit est la conditionnelle (règle de lecture en tête des fiches
détaillées de la section~\ref{sec:graphiques})
```

**(4) ADR 0014.** Dans l'annotation du 28/11/2026, après « n'est mesuré par rien : la mesure hors échantillon de #385 porte sur l'enveloppe inconditionnelle d'un seul jeu. » :

> *[Remplacé le @JJ/MM/AAAA@ : mesuré, annotation du même jour, #667.]*

En fin de fichier :

> ## Annotation du @JJ mois AAAA@ — à δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit ; son niveau est mesuré (CV-16, #667, branche B5)
>
> **Origine.** Constat AE-1 d'`actuary-approfondi`, fiche CV-16 de la revue de version 4.0.0 ; décision du mainteneur du 23/12/2026 (solution 1) : les deux bandes sont gardées, la règle de lecture est écrite, la mesure est versée.
>
> **1. Règle de lecture.** À δ̂ intérieur, la bande simultanée conditionnelle est celle qui se lit : sa loi de référence est celle des p-values de la page (point 4 du 28 novembre 2026). Une sortie de cette bande est un écart, que la courbe reste ou non dans la bande inconditionnelle ; une sortie de la seule bande inconditionnelle n'en est pas un ; rester dans la bande n'est pas une preuve d'adéquation ; quand la bande simultanée conditionnelle manque, la bande inconditionnelle ne la remplace pas. La bande se choisit par le régime de δ̂, jamais par la position de la courbe. Au bord, l'enveloppe inconditionnelle se lit. Ni p-value ni verdict (ADR 0001).
>
> **2. Niveau mesuré.** `tests/niveau_bandes_regime_t8.R`, sortie `docs/tableaux/@AAAAMMJJ@-issue667-niveau-bandes-regime.md` ; trois jeux à δ̂ intérieur, vingt bootstraps de B = 999 par jeu, critère de lecture fixé avant l'exécution. Une courbe du régime intérieur sort de la bande conditionnelle dans @Q1 min@ à @Q1 max@ % des cas (QQ-plot) et @Q1 min@ à @Q1 max@ % (dispersion-niveau) ; de la bande inconditionnelle, dans @Q2 min@ à @Q2 max@ % et @Q2 min@ à @Q2 max@ %. @phrase K2@.
>
> **3. Ce qui reste non établi.** La mesure est faite dans le monde du bootstrap, où la courbe et la bande partagent les paramètres ajustés. Le niveau sous le vrai modèle à T = 8, la puissance de la lecture et un principe qui fonderait le conditionnement ne le sont pas.
>
> **Ce qui ne change pas.** Le moteur, l'affichage (Q-S10-7 (a), Q-S10-8 (a)), les p-values, les verdicts, σ_USP et les références.
>
> Issue : #667. Pièces : `docs/revues/20261223-revue-version-4.0.0/actuary-6-relecture-enveloppes.md`, § 2 et § 6 ; @chemin de versement du présent rapport@.

**(5) `CONTEXT.md`.**

- « Enveloppe conditionnelle au régime de δ̂ » : remplacer « son niveau à T = 8 n'est mesuré par rien. » par :

  > à δ̂ intérieur, sa bande simultanée est **celle qui se lit**, quelle que soit la position de la courbe dans la bande inconditionnelle (#667, ADR 0014 annoté le @JJ/MM/AAAA@). Niveau mesuré dans le monde du bootstrap, sur trois jeux à T = 8 (`tests/niveau_bandes_regime_t8.R`) : une courbe du régime intérieur en sort dans @Q1 min@ à @Q1 max@ % des cas ; le niveau sous le vrai modèle n'est pas mesuré.

- Même entrée, *Avoid*, ajouter : « « hors d'une des deux bandes » comme critère ; choisir la bande après avoir vu la courbe ».
- « Enveloppe du QQ-plot » : après « la seule qui se lise « environ un cas sur dix » », ajouter « quand δ̂ est au bord (à δ̂ intérieur, la bande conditionnelle se lit à sa place) ».

**Critères d'acceptation** : script, fichier d'aides, test unitaire et deux sorties datées versés ; exécution officielle sur arbre propre, contrôles 1 à 6 passés ; critère de lecture recopié dans l'en-tête du script avant l'exécution (commit antérieur à celui des sorties) ; textes remplis ; plus aucune occurrence de « mesuré par rien » hors historique et revues. **Impact sur les résultats** : aucun.

**Hors périmètre** : l'affichage. Les deux bandes gardent à l'écran le libellé « simultanée 90 % », et rien n'y dit laquelle se lit. C'est la conséquence de la solution retenue, que je signale sans la rouvrir.

---

## 3. Ordre de travail

1. `coder` : #665, un commit `tests:`.
2. `coder` : #667, script, aides et test unitaire (commit `tests:`), puis exécution officielle et commit des sorties.
3. `actuary` : lecture des sorties selon K1 et K2, textes remplis.
4. ADR 0005 et 0014, `CONTEXT.md`, puis `docwriter`.

## 4. Retour

- **Statut** : `complet` pour la spécification ; les chiffres officiels de #667 restent à produire.
- **Résultat** : § 1 et § 2.
- **Preuves** :
  - *vérifié* : égalités du § 1.1 (code lu ; 10 triangles, B = 99) ; test de #665 et ses quatre cas négatifs ; refus du 8 × 4 ; propriété (4.17) à rang fixe ; pilote complet de #667 ; reproduction de la référence `premium_interieur` ; dépôt non modifié (`git status` vide) ;
  - *hypothèse* : l'exécution officielle donnera la même lecture que le pilote ;
  - *non vérifié* : niveau sous le vrai modèle à T = 8, puissance de la lecture ; bibliographie non cherchée.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : aucune pour le mainteneur.
- **Critères déclenchés** : validité à T = 8 qu'aucun résultat exact ni aucune simulation ne tranche (niveau d'un 8 × 5 dégénéré ; niveau des bandes sous le vrai modèle) ; les textes le disent.
- **Constats hors périmètre** (critère de tri : aucun) :
  - la même réduction relie le carré 8 × 8 au 8 × 7 : les 25 lignes de `mw_tests()` ont les mêmes p-values, statistiques et verdicts à tirages alignés [V, B = 99, un triangle]. Le document présente aujourd'hui la proximité des niveaux de ces deux géométries comme un constat de mesure ;
  - l'écran ne dit pas quelle bande lire (§ 2.4).
- **Prochaine action recommandée** : lancer `coder` sur #665, puis sur #667.

## Annexe — prototype du test unitaire de #667

Exécuté : 7 assertions sur 7 ; la comparaison finale à la référence rend 102 feuilles, 0 écart. La catégorie « des deux » de Q4 n'est pas dans le prototype du § 2.2 : elle vaut Q1 moins « hors de la conditionnelle seule » ; `coder` l'ajoute.

```r
options(tu.verbeux = TRUE); source("tests/unitaires/outils_unitaires.R"); debut_fichier("proto test_niveau_bandes_regime")
source("/tmp/claude-0/s/703221029068/scratchpad/actuary-mesures/outils_mesure_enveloppes.R")
OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT)
j2 <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv"); x <- j2$xt
ref <- readRDS(OT$chemin_reference("premium_interieur")); er <- ref$plots_data$enveloppes_regime
Z <- ref$bootstrap$z_boot_regime; Lq <- env_courbes_qq(Z); Ls <- env_courbes_spread(Z, x)
bq <- er$qq$bandes; bs <- er$spread$bandes
verifier("bandes de la reference premium_interieur : compte (4.17) des courbes recalculees = taux restitue (95 et 91 sur 999)",
  nrow(Lq) == 999L && env_compte_417(Lq, bq$sim_bas, bq$sim_haut) == 95 && proche(95/999, er$qq$taux_global_simultane, 1e-12) &&
  env_compte_417(Ls, bs$sim_bas, bs$sim_haut) == 91 && proche(91/999, er$spread$taux_global_simultane, 1e-12))
verifier("negatif : lissage f = 0,5 au lieu de 2/3, compte different", env_compte_417(env_courbes_spread(Z, x, f = 0.5), bs$sim_bas, bs$sim_haut) != 91)
L <- Lq[1:120, ]; k <- 2L; Sc <- apply(L, 2, sort)
un <- function(k) vapply(1:120, function(i) { S <- apply(L[-i, ], 2, sort); env_sorties(L[i, , drop = FALSE], S[k, ], S[120 - k, ]) }, NA)
verifier("rang fixe : compte (4.17) = nombre de courbes hors de la bande de meme rang construite sur les autres, k = 1 a 4",
  all(vapply(1:4, function(k) { n <- sum(un(k)); n > 0 && n == env_compte_417(L, Sc[k, ], Sc[121L - k, ]) }, NA)))
verifier("negatif : compte strict sur les courbes de construction, different", sum(env_sorties(L, Sc[2, ], Sc[119, ])) != env_compte_417(L, Sc[2, ], Sc[119, ]))
H <- matrix(FALSE, 1000, 10); H[1:100, ] <- TRUE
e <- env_estimer(H); verifier("env_estimer() : 100 courbes sur 1 000 hors des dix bandes : taux 0,1, erreur racine(var / 1 000)", proche(e[c("taux", "err")], c(.1, sqrt(var(rep(1:0, c(100, 900))) / 1000)), 1e-12))
verifier("env_estimer() refuse une matrice vide ou d'une seule graine", leve_erreur(env_estimer(H[0, ])) && leve_erreur(env_estimer(H[, 1, drop = FALSE])))
c3 <- function(b, h) c(bas = b, haut = h)
verifier("classes : au niveau, non tranche, hors niveau (deux cotes) ; ecarts", identical(c(env_classer_niveau(c3(.086, .102)), env_classer_niveau(c3(.07, .09)), env_classer_niveau(c3(.05, .07)), env_classer_niveau(c3(.16, .19)), env_classer_ecart(c3(-.02, -.01)), env_classer_ecart(c3(-.01, .01)), env_classer_ecart(c3(.01, .02))),
  c("au niveau", "non tranche", "hors niveau", "hors niveau", "sort moins souvent", "ecart non etabli", "sort plus souvent")))
# controle (2) : moteur contre reference
fit <- usp_ajuster(j2$xt, j2$yt); b <- usp_bootstrap(fit, B = 999, seed = 20260831)
m <- engine_enveloppes_regime(b, x, bq$theorique)
cmp <- OT$comparer_objets(er, m); print(str(cmp, max.level = 1, list.len = 6))
fin_fichier()
```
