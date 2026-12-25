*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# Avis sur #660 : portée d'une p élevée dans T-1 et T-2

**Verdict : texte à remplacer, sur la seule parenthèse.** La phrase actuelle induit en erreur sur D. et M2, donc sur une ligne de chacun des sept cas. L'erreur vient de C.1, que j'ai à reprendre : son décompte global de 44 cellules sur 50 masquait la répartition par famille.

## Ligne par ligne (seuil 0,10, hors cellules nulles) [vérifié]

| Ligne imprimée | Cellules mesurées | « Le plus souvent faible » |
|---|---|---|
| B. | 5 faibles, 1 intermédiaire | vrai |
| E. | 6 faibles | vrai |
| F. | 4 faibles, 2 intermédiaires | vrai |
| LC lognormale | 5 faibles, 1 non distinguée | vrai |
| M1 | 2 faibles, 1 non distinguée, 2 substantielles | vrai de peu (3 sur 5) |
| M3 | 4 faibles, 1 non distinguée | vrai |
| LC Merz-Wüthrich | 4 faibles, 1 substantielle | vrai |
| **D.** | 6 sur 6 non distinguées du niveau, **aucun plan de non-normalité** | **trompeur** |
| **M2** | 4 non distinguées, 1 faible, **aucun plan d'hétéroscédasticité** | **trompeur** |

- **D. et M2** : un taux voisin du niveau sous une autocorrélation ou une tendance ne dit rien de leur puissance contre l'écart qu'elles visent. Le lecteur comprendrait « puissance mesurée, faible » pour la lognormalité, alors que le document la dit non mesurée.
- **C., G. et M4** : aucune ligne imprimée sur les sept cas, ni dans les mesures (au plus un membre). La question ne s'y pose pas. [vérifié]
- **`reserve2_trapeze`** : aucune mesure sur cette géométrie. Le texte de remplacement le couvre aussi.

## Texte de remplacement, à la lettre

Dans les deux textes, `(puissance le plus souvent faible dans les simulations sur 8 annees)` devient :

`(puissance le plus souvent faible ou non mesuree, simulations sur 8 annees)`

```r
DETAIL_P_FAMILLE <- paste(
  "Diagnostic sans verdict : une p de famille faible met en cause le modele ajuste",
  "(p plug-in non exacte) sans designer l'hypothese en defaut, et une p elevee",
  "n'atteste pas l'adequation (puissance le plus souvent faible ou non mesuree,",
  "simulations sur 8 annees). Tests (cles mc_nom) : [%s], voir aussi \"p globale (minP,",
  "lecture conjointe de la batterie)\".")

DETAIL_P_GLOBALE <- paste(
  "Diagnostic sans verdict : une p globale faible met en cause le modele ajuste, compte",
  "tenu des %d tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo",
  "et non les p retenues), sans designer l'hypothese en defaut. Une p elevee n'atteste",
  "pas l'adequation (puissance le plus souvent faible ou non mesuree, simulations sur 8",
  "annees), voir les \"p de famille (minP, lecture conjointe)\".")
```

**Longueurs [vérifié, par substitution dans les références de l'arbre de travail]** : la parenthèse passe de 68 à 75 caractères.

| Texte | Cas | Longueur |
|---|---|---|
| p de famille | `reserve2` et trapèze, M1 (maximum) | 394 |
| p de famille | `premium_interieur`, F. | 393 |
| p globale | les sept cas | 398 |

Le plafond de 400 et les deux phrases sont respectés sur les 33 lignes.

**CV-14 est respectée** : « puissance faible » et « simulations » restent, ainsi que la mise en garde sur l'hypothèse en défaut. L'ajout « ou non mesuree » borne la portée et ne rétablit pas l'ancien texte, qui niait toute mesure. « Sur 8 annees » qualifie les simulations, non le jeu traité.

## À faire avec ce texte

- **`coder`**
  - Reprendre l'assertion à la lettre de `test_p_famille.R` (l. 179-180) et le commentaire du moteur au-dessus de `DETAIL_P_FAMILLE`.
  - Y écrire : « faible sous la plupart des plans mesures, non mesuree pour D. et M2 contre les ecarts qu'elles visent ».
  - L'assertion négative « puissance non mesuree » reste valable telle quelle.
  - Refaire le patch non numérique des sept références.
- **`docwriter`** : citer les deux textes, puis remplacer la phrase « « Puissance non mesurée » s'entend des données traitées… sous aucun plan » (l. 19826-19830) par :

> « Puissance le plus souvent faible ou non mesurée » résume les mesures sous plan données plus bas, à $T = 8$ et sur un triangle $8 \times 8$, qui ne se transposent pas aux données traitées. Elle est le plus souvent faible pour B., E., F., M1, M3 et les lignes globales. Elle n'est pas mesurée pour D. et M2 contre les écarts qu'elles visent (non-normalité, hétéroscédasticité), ni pour un triangle en trapèze. C., G. et M4 n'ont pas de ligne.

  Garder à côté les cellules à puissance non faible : M1 à 0,757 et 0,560, LC à 0,583, F. à 0,520 et 0,500, B. à 0,503.

## Retour

- **Statut** : `complet`.
- **Résultat** : parenthèse à remplacer dans les deux textes, le reste de C.1 gardé. Aucun nombre, verdict ni σ_USP ne change.
- **Preuves**
  - *Vérifié* : classes recomptées dans les tableaux F1 de #379 (lognormale et Merz-Wüthrich) et dans celui de #48 pour E. et LC avec Bartels, mêmes classes ; lignes imprimées lues dans les sept `.rds` ; longueurs et nombre de phrases mesurés ; texte de CV-14 lu.
  - *Non vérifié* : le code retouché n'a pas été exécuté, ni l'affichage contrôlé.
- **Informations manquantes** : la puissance de D. et de M2 contre leurs propres écarts n'est mesurée nulle part. Je ne propose pas de la mesurer ici.
- **Décisions non résolues** : aucune. Signaler au mainteneur, pour information, que « ou non mesuree » s'ajoute à la formule de CV-14.
- **Critères déclenchés** : aucun. Je corrige ma famille de textes C.1 sur constat de la session, sans désaccord avec un autre agent.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder` applique le texte et refait le patch, puis `audit` léger, puis commit `moteur:`.

---

# Avis sur #660 : deux remarques d'`app-review`, version finale

**Les deux remarques sont retenues. Cette version remplace celle de mon retour précédent.**

1. **« etudes prealables sur 8 annees »** remplace « simulations sur 8 annees ». « Simulations » se confond bien avec les p Monte-Carlo de la même ligne. Le mot « simulation » reste au document, où `docwriter` dit que ces études en sont.
2. **« sans designer d'hypothese en defaut »** remplace « sans designer l'hypothese en defaut ». Une p faible met en cause l'intersection des hypothèses, et plusieurs peuvent être fausses. Le sens de CV-14 est gardé : la ligne ne désigne rien.

## Texte à la lettre

```r
DETAIL_P_FAMILLE <- paste(
  "Diagnostic sans verdict : une p de famille faible met en cause le modele ajuste",
  "(p plug-in non exacte) sans designer d'hypothese en defaut, une p elevee n'atteste",
  "pas l'adequation (puissance le plus souvent faible ou non mesuree, etudes prealables",
  "sur 8 annees). Tests (cles mc_nom) : [%s], voir aussi \"p globale (minP, lecture",
  "conjointe de la batterie)\".")

DETAIL_P_GLOBALE <- paste(
  "Diagnostic sans verdict : une p globale faible met en cause le modele ajuste, compte",
  "tenu des %d tests et de leur dependance (p plug-in non exacte, sur les p Monte-Carlo,",
  "non les p retenues), sans designer d'hypothese en defaut. Une p elevee n'atteste pas",
  "l'adequation (puissance le plus souvent faible ou non mesuree, etudes prealables sur",
  "8 annees), voir \"p de famille (minP, lecture conjointe)\".")
```

Trois coupes sans perte de sens tiennent le plafond :
- p de famille : « , et une p elevee » devient « , une p elevee » ;
- p globale : « et non les p retenues » devient « , non les p retenues » ;
- p globale : « voir les » devient « voir ».

**Longueurs [vérifié, textes composés avec les membres des sept références]** : p de famille, 397 au plus (M1 de `reserve2` et du trapèze), 396 pour F. de `premium_interieur` ; p globale, 398 sur les sept cas. Deux phrases sur les 33 lignes.

## À reprendre avec ce texte

- **`coder`** : dans `test_p_famille.R`, l'assertion à la lettre de T-2 et le motif « sans designer l'hypothese en defaut », qui devient « sans designer d'hypothese en defaut » ; le commentaire du moteur ; le patch non numérique des sept références.
- **`docwriter`** : la phrase de remplacement de mon retour précédent commence désormais par « Puissance le plus souvent faible ou non mesurée, études préalables sur 8 années » résume les mesures **par simulation** sous plan données plus bas […]. La suite est inchangée.

## Retour

- **Statut** : `complet`.
- **Résultat** : deux constantes finales ci-dessus. Aucun nombre, verdict ni σ_USP ne change.
- **Preuves** : *vérifié*, longueurs et nombre de phrases mesurés ; *non vérifié*, batterie et affichage non exécutés avec ce texte.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder` applique et refait le patch, `audit` léger sur le diff, puis commit `moteur:`.
