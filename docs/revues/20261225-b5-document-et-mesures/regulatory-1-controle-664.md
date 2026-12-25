*Rédigé par l'agent `regulatory` (IA), le 25/12/2026, branche `claude/document-et-mesures` (B5), tête `f262871`. Refs #664, #666, #668, #672. Lecture seule : aucun fichier du dépôt modifié, aucune issue créée.*

# Contrôle réglementaire des textes proposés pour #664 (CV-1), avant application

## 1. Verdict

**Applicable après corrections.** Aucun texte proposé ne prête au règlement une hypothèse d'indépendance ou de volumes fixes ; σ_USP et les formules ne sont pas touchés. Trois textes de la spécification sont à préciser (V3, V4, V16), un à compléter (V15), et huit passages du `.tex` ont été omis. S'y ajoutent deux phrases, l'une dans `CONTEXT.md`, l'autre dans l'annotation de l'ADR 0014.

| Question | Verdict |
|---|---|
| 1. Indépendance ou volumes fixes prêtés au texte ? | **conforme** ; V16 à préciser (K3) |
| 2. Description de x_{t+1} et y_t | **exacte dans son principe, incomplète** : K1, K2, `CONTEXT.md`, ADR 0014 |
| 3. `CONTEXT.md` ne présente plus l'hypothèse comme une lecture de C(2)(e) | **oui**, avec le § 2.5 ; une phrase à préciser (C1) |
| 4. Autres passages omis | **huit** dans le `.tex` (K5 à K8c) ; aucun commentaire de `R/engine.R` ; un sous-titre de l'application, hors spécification |
| 5. Citations réglementaires de #666, #668 et des mineurs | **exactes** ; aucune correction |

## 2. Textes lus

- *Journal officiel*, L 12 du 17.1.2015, p. 274 à 278, **en rendu graphique** : C(1) à C(6), D(1) à D(5).
- *Journal officiel*, L 85 du 1.4.2016, p. 18 (acte 2016/467), en rendu graphique : B(2)(c), B(2)(d), formule de D(5).
- Consolidés du 14.11.2024 et du 30.1.2027 : texte des sections A à D. Une seule différence de texte extrait dans toute l'annexe XVII, un « v » parasite devant une image, hors des sections B et C. Les images de formules y sont les mêmes fichiers. Quatre images de la section C du consolidé de 2024 regardées : C(4), π_t, x̄, C(6) ; identiques au JOUE.
- Recherche des mots « indépendant », « stochastique », « aléatoire », « conditionnel », « corrélé », « fixé » dans l'annexe XVII : **aucune occurrence en B ni en C** ; « stochastiquement indépendants » figure en D(2)(h)(i) et (ii), et en section E.

L'acte 2016/467 ne modifie rien en section C. Le seul écart de texte de la section C entre 2015 et la référence de lecture est C(2)(e)(ii) (rectificatif C4 : « la variance du montant »), qu'aucun texte proposé ne cite à tort.

## 3. Matrice

| Affirmation proposée | Texte | Verdict |
|---|---|---|
| V1, « l'annexe XVII n'énonce ni l'une ni l'autre » (indépendance conditionnelle, factorisation séquentielle) | silence de B et C | **conforme** |
| V1, « que suppose la forme additive en t du montant à minimiser de B(6) et C(6) » | B(6), C(6) : somme sur t | **conforme** comme lecture de l'outil (« hypothèses de l'outil », même phrase) |
| V3, C(1)(a) et C(1)(b) | p. 274 | **conforme** ; les noms y_t et x_t viennent de C(3)(c) et (d), non de C(1) : K1 |
| V3, « les exercices sont consécutifs (C(2)(b)) » | « disponibles pour cinq exercices consécutifs **au moins** » | **à préciser** : le texte n'exige la suite que pour cinq exercices ; K1 |
| V3, x_{t+1} couvre les sinistres dont la clôture est un terme de y_t | déduit de C(1)(a) et (b) | **interprétation fondée**, à dire telle ; seuls les sinistres non éteints sont communs : K1 |
| V3, « à une réestimation près » | C(2)(c) ; silence pour le reste | **incomplet** : transfert de portefeuille, ajustement de réassurance ; K1 |
| V3, x̄ moyenne de tous les volumes, sans effet à δ = 1 | C(5)(d)(ii), C(6)(d) ; π_t de C(5)(d) | **conforme** : à δ = 1, x̄/x_t disparaît |
| V3, « rien ne change dans le calcul de C(4) à C(6) » | formules lues | **conforme** : fonctions des seuls x_t, y_t et T |
| V3, en primes aucun terme de y_t dans la définition de x_{t+1} | B(1)(a), (b) | **conforme** |
| V4, « x_{t+1} dépend de y_t par la définition des données » | C(1) | **à préciser** : terme commun, non fonction ; K2 |
| V15, H4 | B(2)(g)(iv), C(2)(e)(iv) : « l'estimation de la vraisemblance maximum est adéquate » | **conforme**, « lecture de l'outil » déclarée ; phrase suivante à accorder : K4 |
| V16, « aucune hypothèse de l'annexe XVII ne porte » sur les volumes | C(2)(e)(i) et (ii) relient le montant **à** la provision | **trop fort** : K3 |
| V2, V5 à V14, V17 à V19 | aucune citation nouvelle ; « contredit » s'entend de la définition des données | **conforme** |
| ADR 0014, « fait dépendre x_{t+1} de y_t » | C(1) | **à préciser** : A1 |

## 4. Réponses

### 4.1 Question 1

Non dans les deux sens. Les textes présentent l'indépendance conditionnelle (primes) et la factorisation séquentielle (réserve n° 1) comme des hypothèses de l'outil. Ils n'affirment pas non plus que le règlement interdirait ces hypothèses, ni qu'il dirait les volumes aléatoires. Seule V16, en remplaçant « modèle réglementaire » par « annexe XVII », dit plus que le texte : C(2)(e)(i) et (ii) portent bien sur la provision, comme variable explicative ; ce qu'elles ne fixent pas, c'est sa loi.

### 4.2 Question 2

Le mécanisme est exact et conforme à ma lecture du 23/12 (§ 8.1). Quatre précisions manquent.

1. **Exercices consécutifs.** Le terme commun n'existe qu'entre deux exercices qui se suivent. C(2)(b) n'en exige que cinq à la suite ; C(3)(a) numérote par des nombres consécutifs, ce qui n'interdit pas à la lettre un trou dans la série. Que toute la série soit continue est une lecture de l'outil (`R/engine.R`, l. 8538-8544).
2. **Sinistres éteints.** x_{t+1} ne couvre, parmi les sinistres à payer au début de t, que ceux qui restent ouverts. Si tous s'éteignent dans l'exercice, le terme commun est nul et la contradiction disparaît. « Renseigne en général » est donc plus juste que « renseigne ».
3. **Brut ou net.** C(2)(c) demande un ajustement selon les contrats mis en place pour les douze mois à venir. Le même programme, appliqué à la clôture de t et à l'ouverture de t + 1, laisse le terme commun intact. Des ajustements différents aux deux dates rompent l'égalité des montants, non le recouvrement des sinistres. Le cas brut ne se pose pas : la section C exige des données nettes et le moteur refuse « brutes ». C(2)(d) (dépenses de gestion) vaut pour les deux grandeurs et n'altère rien.
4. **Transfert de portefeuille.** Il retire des sinistres du recouvrement, ou en ajoute à x_{t+1} sans contrepartie dans y_t.

### 4.3 Question 3

Oui. Le remplacement n° 1 du § 2.5 borne la « lecture de B(2)(g) et C(2)(e) » à l'espérance, à la variance et à la loi, et écrit que l'indépendance « n'est pas une lecture de ces textes ». Le n° 2, le n° 3 et l'entrée nouvelle sont cohérents avec lui. Reste une phrase de l'entrée, qui ne dit ni les exercices consécutifs ni les sinistres éteints (C1 ci-dessous). Aucun autre passage de `CONTEXT.md` ne rattache l'indépendance à C(2)(e) : la l. 194 (refus aux bornes de γ) cite iii et iv sans en parler.

### 4.4 Question 4

**`.tex`.** Aucun passage n'attribue l'indépendance à la lettre de C(2)(e). Mais huit passages, omis par la spécification, l'attribuent encore au critère de C(6) ou au modèle, **pour les deux méthodes** : ils contrediraient V1 et V3 une fois ceux-ci appliqués.

| Ligne (`21d482d`) | Lieu | Correction |
|---|---|---|
| 9805-9806 ; 10154 | `tab:tracabilite-puissance`, notes | K7a, K7b |
| 10273 | `sec:base-residus`, tableau des bases | K8c |
| 12518-12520 | `sec:h3`, énoncé | K6 |
| 13198-13199 | `sec:h4`, correspondance (a) | K5 |
| 14040 ; 14084-14085 | `fiche:durbin-watson-ratios-bruts` | K8a, K7c |
| 14152 | `fiche:suites-ratios-bruts` | K8b |

K7 emploie « erreurs ε_t indépendantes » : la formule vaut dans les deux méthodes, car sous la factorisation séquentielle, x̄ tenu pour constant, les ε_t restent i.i.d. N(0,1) (raisonnement ; à confirmer par `actuary` au visa du diff). L'AR(1) y reste une alternative hors modèle.

**`R/engine.R`.** Aucun commentaire ne présente l'indépendance ou les volumes fixes comme une lecture de C(2)(e). Le libellé de famille « E. H4 - independance et validite du MV (annexe XVII C(2)(e)(iv)) » (l. 6547) accole les deux ; le document déclare déjà que ce titre est une lecture de l'outil (`sec:h4`). Le changer toucherait un champ enregistré dans les références : je ne le propose pas dans B5.

**Application, hors du périmètre demandé.** `R/display_helpers.R`, l. 157 : le groupe H4 porte le sous-titre « absence d'autocorrélation des Y_t conditionnellement aux x_t », suivi de la seule référence « B(2)(g)(iv) ; C(2)(e)(iv) ». Rien n'y dit que c'est une lecture de l'outil, et l'énoncé n'est plus celui retenu en réserve n° 1. Critère ADR 0018 : **E4** (texte restitué qui prête au règlement ce qu'il ne dit pas), portée faible ; à trier par la session. Texte possible : « lecture de l'outil : absence d'autocorrélation des résidus standardisés z_t ».

### 4.5 Question 5

Relevé fait sur les 98 remplacements hors #664 : tout texte qui nomme le règlement, l'annexe, un article ou une division B, C, D ou G.

| Texte | Contenu réglementaire | Verdict |
|---|---|---|
| G1 (#666) | aucun | sans objet |
| C13, C14, P23 (#668) | « erreur lognormale de l'annexe XVII », « du modèle réglementaire » | **exact** : B(2)(g)(iii), C(2)(e)(iii) |
| C22 (#668), `mw:m2bp` | exposants 0 et 2 « non prévues par l'annexe XVII, qui impose k = 1 » | **exact** : D(2)(h)(iv), variance proportionnelle au cumulé précédent (p. 277) |
| P30, C11 (#668) | « le modèle de Mack ne spécifie aucune loi » | aucune citation ; cohérent avec D(2)(h), qui n'énonce que l'indépendance, l'espérance et la variance |
| m-3 (et § 2.5, n° 5) | D(4), D(5) ; f̂_j et Ĉ ne lisent pas σ̂²_{J−1} ; elle entre dans Q̂_{J−1}, la MSEP, σ_USP | **exact** : D(4)(c) ; D(5)(d), Q̂_j = σ̂²_j / f̂²_j ; règle de minimum de D(5)(d)(ii) pour j = J − 1 (p. 278) ; MSEP de l'acte 2016/467. L'ancien texte était inexact |
| m-4b | f̂_j, Ĉ, Q̂_{J−1}, la MSEP et σ_USP gardent la valeur de la règle | **exact**, mêmes sources |
| m-30a, m-30b, m-37a, m-37b | aucune citation ; propriétés sous M1 à M3 | sans objet pour le texte |
| m-57a, m-57c | date de référence, déclarations, nature des données | aucune citation ; conforme à la signature d'`engine_valider_declarations()` |
| autres | aucun contenu réglementaire | sans objet |

## 5. Corrections, mot pour mot

« Ancien » désigne, pour K1 à K4, le texte **proposé** par la spécification ; pour K5 à K8c, celui du `.tex`, que les 117 remplacements ne touchent pas.

**K1** — V3, `sec:notations`. Ancien :

```latex
C(1)(a) définit $y_t$ comme la somme
de la meilleure estimation, établie à la fin de l'exercice, de la provision pour les sinistres qui
étaient à payer à son début, et des paiements de l'exercice pour ces sinistres~; C(1)(b) définit
$x_t$ comme la meilleure estimation de la provision pour sinistres à payer au début de l'exercice~;
les exercices sont consécutifs (C(2)(b)). La provision d'ouverture $x_{t+1}$ couvre donc, avec les
sinistres survenus pendant l'exercice~$t$, ceux dont la provision de clôture est un terme
de~$y_t$~: les deux grandeurs partagent ce terme, à une réestimation près entre clôture et
ouverture, et connaître $x_{t+1}$ renseigne sur~$y_t$. La part commune est d'autant plus grande que
le segment se liquide lentement.
```

Nouveau :

```latex
C(1)(a) définit le montant noté $y_t$ (C(3)(c))
comme la somme de la meilleure estimation, établie à la fin de l'exercice, de la provision pour les
sinistres qui étaient à payer à son début, et des paiements de l'exercice pour ces sinistres~;
C(1)(b) définit le montant noté $x_t$ (C(3)(d)) comme la meilleure estimation de la provision pour
sinistres à payer au début de l'exercice. Quand deux exercices se suivent (C(2)(b) demande cinq
exercices consécutifs au moins, et l'outil suppose que toute la série l'est), la provision
d'ouverture $x_{t+1}$ couvre, avec les sinistres survenus pendant l'exercice~$t$, ceux qui étaient à
payer à son début et ne sont pas éteints, dont la provision de clôture est un terme de~$y_t$. Les
deux grandeurs partagent donc ce terme, et connaître $x_{t+1}$ renseigne en général sur~$y_t$.
C'est une déduction de ces définitions~: l'annexe ne l'écrit pas. Le terme commun est nul si tous
ces sinistres sont éteints dans l'exercice~; il pèse d'ordinaire d'autant plus que le segment se
liquide lentement. Ses deux montants ne sont égaux que si la provision de clôture est reprise telle
quelle à l'ouverture~: une réestimation, un transfert de portefeuille ou un ajustement différent au
titre de la réassurance (C(2)(c)) les sépare, sans supprimer le recouvrement pour les sinistres
conservés.
```

**K2** — V4, `sec:t8`. Ancien :

```latex
prédéterminés~: $x_{t+1}$ dépend de $y_t$ par la définition des données
```

Nouveau :

```latex
prédéterminés~: $x_{t+1}$ et $y_t$ partagent un terme par la définition des données
```

**K3** — V16, `fiche:leviers`. Ancien :

```latex
covariables fixes et sur lesquels aucune hypothèse de l'annexe~XVII ne porte~; il n'existe donc ni
```

Nouveau :

```latex
covariables fixes et dont aucune hypothèse de l'annexe~XVII ne fixe la loi~; il n'existe donc ni
```

**K4** — V15, `sec:h4`. Ancien :

```latex
log-vraisemblance d'observations indépendantes~; sous dépendance sérielle, son minimiseur n'est
```

Nouveau :

```latex
log-vraisemblance d'observations indépendantes (en section~C, la somme des log-vraisemblances de
chaque exercice sachant $x_t$ et le passé)~; sous dépendance sérielle, son minimiseur n'est
```

**K5** — omis, `sec:h4`, l. 13198-13199. Ancien :

```latex
\emph{(a) Indépendance conditionnelle aux volumes, sans autocorrélation
résiduelle}~:
```

Nouveau :

```latex
\emph{(a) Indépendance conditionnelle aux volumes (en section~C,
factorisation séquentielle), sans autocorrélation résiduelle}~:
```

**K6** — omis, `sec:h3`, l. 12518-12520. Ancien :

```latex
Avec de plus l'indépendance des années (que
l'annexe~XVII n'énonce pas, mais que suppose la forme additive
```

Nouveau :

```latex
Avec de plus l'indépendance des années,
ou en section~C la factorisation séquentielle de la section~\ref{sec:notations} (que
l'annexe~XVII n'énonce pas, mais que suppose la forme additive
```

**K7a** — omis, l. 9805-9806. Ancien :

```latex
le critère de B(6) et C(6), somme de contributions par année, suppose des années indépendantes
(lecture de l'outil, section~\ref{sec:h4}), l'AR(1)
```

Nouveau :

```latex
le critère de B(6) et C(6), somme de contributions par année, suppose des erreurs $\varepsilon_t$
indépendantes (lecture de l'outil, section~\ref{sec:h4}), l'AR(1)
```

**K7b** — omis, l. 10154. Ancien :

```latex
(le critère de B(6) et C(6) suppose des années indépendantes, lecture de l'outil
```

Nouveau :

```latex
(le critère de B(6) et C(6) suppose des erreurs $\varepsilon_t$ indépendantes, lecture de l'outil
```

**K7c** — omis, l. 14084-14085. Ancien :

```latex
suppose des années
indépendantes~: lecture de l'outil
```

Nouveau :

```latex
suppose des $\varepsilon_t$
indépendants~: lecture de l'outil
```

**K8a** — omis, `fiche:durbin-watson-ratios-bruts`, l. 14040. Ancien :

```latex
Sous ce modèle, les $r_t$ sont indépendants et lognormaux
```

Nouveau :

```latex
Sous ce modèle, à volumes fixés, les $r_t$ sont indépendants et lognormaux
```

**K8b** — omis, `fiche:suites-ratios-bruts`, l. 14152. Ancien :

```latex
À $\hat\pi_t$ variable, les $r_t$ sont indépendants mais de
```

Nouveau :

```latex
À $\hat\pi_t$ variable et volumes fixés, les $r_t$ sont indépendants mais de
```

**K8c** — omis, `sec:base-residus`, l. 10273. Ancien :

```latex
issus de $r_t$ indépendants, mais liés
```

Nouveau :

```latex
issus de $r_t$ indépendants (en réserve n\textsuperscript{o}~1, à $\pi_t$ constant seulement), mais liés
```

**C1** — `CONTEXT.md`, entrée nouvelle « Volumes prédéterminés (réserve n° 1) », première phrase. Ancien :

> Les x_t de la section C de l'annexe XVII, connus au début de l'exercice mais dépendants des montants antérieurs : la provision d'ouverture x_{t+1} et le montant y_t partagent la provision de clôture des sinistres déjà à payer au début de t (C(1)(a), C(1)(b), C(2)(b)).

Nouveau :

> Les x_t de la section C de l'annexe XVII, connus au début de l'exercice mais liés aux montants antérieurs : entre deux exercices consécutifs, la provision d'ouverture x_{t+1} et le montant y_t partagent la provision de clôture des sinistres déjà à payer au début de t et non éteints, à un retraitement près (réestimation, transfert de portefeuille, ajustement de réassurance) ; déduction de C(1)(a) et C(1)(b), que l'annexe n'écrit pas.

**A1** — annotation de l'ADR 0014. Ancien :

> En section C, la définition des données fait dépendre x_{t+1} de y_t (C(1)(a) et (b)) : les volumes sont prédéterminés, non fixés,

Nouveau :

> En section C, x_{t+1} et y_t partagent un terme par la définition des données (C(1)(a) et (b), exercices consécutifs) : les volumes sont prédéterminés, non fixés,

## 6. Contrôles

- *Vérifié* : les douze textes anciens K1 à K8c sont uniques après application des 117 remplacements. Copie hors dépôt où les 117 et les 12 sont appliqués : compilation sans erreur ni renvoi indéfini, 493 pages, comme la spécification seule.
- *Vérifié* : ajouts dans les fiches, 25 caractères à `fiche:durbin-watson-ratios-bruts`, 17 à `fiche:suites-ratios-bruts`, −2 à `fiche:leviers`.
- **Non fait** : `controle_doc_nd.R`, `concordance_doc_moteur.R --strict` et la marge des fiches après ces corrections ; à passer par `docwriter`.

## 7. Suites

Aucun écart au règlement dans le calcul : la matrice du § 5.3 de ma relecture du 23/12 reste « conforme » en section C. Aucune issue proposée : K1 à K8c, C1 et A1 entrent dans #664 ; la ligne de `R/display_helpers.R` est à trier (E4). Aucune question au mainteneur.
