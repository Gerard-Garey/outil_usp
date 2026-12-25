*Rédigé par l'agent `regulatory` (IA), le 25/12/2026, branche `claude/document-et-mesures` (B5), tête `ac924cd`. Refs #664, #665, #668, #672. Lecture seule : aucun fichier du dépôt modifié, aucune issue créée.*

# Contrôle final de conformité de #664, sur le diff réel

## 1. Verdict

**Conforme avec réserves.** Aucune affirmation du diff ne prête au règlement ce qu'il ne dit pas, et σ_USP n'est pas touché. La réserve tient au point 4 : cinq passages du `.tex` posent encore l'indépendance ou les volumes fixes pour les deux méthodes. Trois sont à corriger (F1 à F3), deux sont conseillés par symétrie (F4, F5). Une fois F1 à F3 appliqués tels quels, le verdict est **conforme**, sans nouvelle consultation.

| Question | Verdict |
|---|---|
| 1. K1 à K8c, C1, A1 dans l'état final | **conforme** : 14 sur 14, texte nouveau présent une fois, texte ancien absent |
| 2. Rien de prêté à l'annexe XVII, B et C | **conforme** |
| 3. Autres citations réglementaires du diff (mineurs, #665, D(5)) | **conforme** |
| 4. Plus de passage commun aux deux méthodes | **non atteint** : F1 à F3 ; F4 et F5 conseillés |

F1 à F5 ne viennent pas d'une mauvaise application : mon contrôle amont les avait manqués. F2 porte en outre sur une ligne que le diff a retouchée à moitié.

## 2. Textes lus

- *Journal officiel*, L 12 du 17.1.2015, en rendu graphique : p. 274 (B(6), C(1), C(2)(a) à (e)(ii)), p. 275 (C(2)(e)(iii) à C(5)), p. 277 (D(2)(h)(iii) à D(5)(b)), p. 278 (D(5)(c) et (d)).
- *Journal officiel*, L 85 du 1.4.2016, p. 18 (acte 2016/467), en rendu graphique : B(2)(c), B(2)(d), formule de D(5).
- Consolidé du 14.11.2024 : texte des sections A à D, jusqu'à D(5)(d).
- Non relu aujourd'hui : le consolidé du 30.1.2027. Mon contrôle amont l'a trouvé identique pour les sections B et C.

## 3. Matrice

| Affirmation de l'état final | Texte | Verdict |
|---|---|---|
| `sec:notations` : l'annexe n'énonce ni l'indépendance conditionnelle ni la factorisation séquentielle ; hypothèses de l'outil | silence de B et C ; B(6), C(6) : sommes sur t | **conforme** |
| `sec:notations` : contenu de C(1)(a), C(1)(b), C(3)(c), C(3)(d), C(2)(b), C(2)(c) | p. 274 et 275 | **conforme** |
| `sec:notations` : terme commun à x_{t+1} et y_t | déduction de C(1), dite telle (« l'annexe ne l'écrit pas ») | **interprétation**, déclarée |
| `sec:notations` : calcul de C(4) à C(6) inchangé | fonctions des seuls x_t, y_t, T et de c et σ standard | **conforme** |
| `sec:notations` : x̄ ne compte que si δ < 1 | C(5)(d) : (1 − δ)·x̄/x_t + δ | **conforme** |
| `sec:notations` : en primes, aucun terme de y_t dans x_{t+1} | B(1)(a), (b) | **conforme** |
| `sec:t8`, alinéa « Réserve n° 1 » et R2 à R8 : natures « exacte » non fondées en section C | aucune règle prêtée au texte | **conforme** |
| `sec:h3`, K6 et R9 : factorisation « que l'annexe n'énonce pas », implication sans réciproque en C | B(6), C(6) | **conforme** |
| `sec:h4`, K4 et K5 | B(2)(g)(iv), C(2)(e)(iv) ; « lecture de l'outil » dite | **conforme** |
| `fiche:leviers`, K3 : aucune hypothèse ne fixe la loi des volumes | B(2)(g), C(2)(e) | **conforme** |
| `CONTEXT.md`, « Modèle réglementaire », « Volumes prédéterminés », M_aux | idem | **conforme** |
| ADR 0014, annotation du 25/12, points 1 et 4 | C(1)(a), (b) | **conforme** |
| #665 : 8 × 4 refusé en entrée | D(2)(c), cinq années de développement au moins | **conforme** |
| #665 : la règle de minimum entre dans Q̂_{J−1}, la MSEP et σ_USP | D(5)(d), D(5)(d)(ii) ; MSEP de l'acte 2016/467 ; D(4) | **conforme** |
| f̂_j et Ĉ ne lisent aucune variance | D(4)(c) | **conforme** ; l'ancien texte était inexact |
| Estimateur direct : première ligne de D(5)(d)(ii) en j = J − 1, I − J degrés de liberté | facteur 1/(I − j − 1), p. 278 | **conforme** ; usage hors calcul réglementaire, dit « convention de l'outil » |
| Le règlement ne traite pas de la simulation des tests | silence de la section D | **conforme** |
| `mw:m2bp` : exposants 0 et 2 non prévus, k = 1 | D(2)(h)(iv) | **conforme** |
| `mw` Durbin-Watson : dépendance entre années contraire à D(2)(h)(i) | D(2)(h)(i) | **conforme** |
| RESET, C13, C14 : « erreur lognormale de l'annexe XVII » | B(2)(g)(iii), C(2)(e)(iii) | **conforme** |

Les retouches R2 à R9 d'`actuary` n'ajoutent aucune citation réglementaire. R9 corrige une phrase que mon K6 rendait inexacte en section C : je l'approuve.

## 4. Corrections, mot pour mot

Lignes de `docs/latex/doc_tests_usp.tex` à `ac924cd`. Chaque texte ancien est unique.

**F1, à corriger** — `tab:conv`, partie (D), estimateur du maximum de vraisemblance, l. 9598. Les deux hypothèses y sont posées pour toute la méthode lognormale. Ancien :

```latex
(observations indépendantes non identiquement distribuées, volumes fixés)~; l'ordre
```

Nouveau :

```latex
(observations non identiquement distribuées~; indépendantes et à volumes fixés en primes, à volumes prédéterminés en réserve n\textsuperscript{o}~1, §\ref{sec:t8})~; l'ordre
```

**F2, à corriger** — `sec:base-residus`, ligne « H4 --- indépendance », l. 10680-10683. La parenthèse ajoutée borne la transmission aux trois séries, mais la phrase attribue toujours l'indépendance conditionnelle au modèle des deux méthodes, et « les deux bases testent donc la même hypothèse » reste sans borne. Ancien :

```latex
L'indépendance est une propriété que le modèle attribue aux $Y_t$
\emph{conditionnellement} aux $x_t$~: elle se transmet aux trois séries (en réserve
n\textsuperscript{o}~1, à $\pi_t$ constant seulement, section~\ref{sec:t8}). Les
deux bases testent donc la même hypothèse. \\
```

Nouveau :

```latex
En primes, l'indépendance est une propriété que le modèle attribue aux $Y_t$
\emph{conditionnellement} aux $x_t$~: elle se transmet aux trois séries, et les
deux bases testent donc la même hypothèse. En réserve n\textsuperscript{o}~1, où l'outil
suppose la factorisation séquentielle, il n'en va ainsi qu'à $\pi_t$ constant
(section~\ref{sec:t8}). \\
```

**F3, à corriger** — `sec:h3`, même encadré que K6, l. 12652. Ancien :

```latex
les $z_t$ peut donc aussi venir d'un écart à H1, à H2 ou à l'indépendance des années~: un tel
```

Nouveau :

```latex
les $z_t$ peut donc aussi venir d'un écart à H1, à H2 ou à l'indépendance des années (en
section~C, à la factorisation séquentielle)~: un tel
```

**F4, conseillé** — `fiche:durbin-watson`, rubrique 1, l. 13388-13389. L'hypothèse est dite « non testée » sans dire qu'elle n'est pas fondée en réserve n° 1, alors que la fiche de la constante le dit. Ancien :

```latex
issus d'un modèle correctement spécifié, homoscédastiques et gaussiens~; régresseurs exogènes et
non aléatoires.
```

Nouveau :

```latex
issus d'un modèle correctement spécifié, homoscédastiques et gaussiens~; régresseurs exogènes et
non aléatoires (non fondé en réserve n\textsuperscript{o}~1, §\ref{sec:t8}).
```

**F5, conseillé** — `tab:conv`, ligne « Student / Fisher », l. 9195-9196. « Contredit par H2 et H3 » omet la contradiction des volumes fixes, que la section du modèle auxiliaire énonce. Ancien :

```latex
régresseurs fixes (modèle auxiliaire, contredit par H2
et H3) &
```

Nouveau :

```latex
régresseurs fixes (modèle auxiliaire, contredit par H2
et H3, et, pour les régresseurs fixes, par la définition des données en réserve
n\textsuperscript{o}~1, §\ref{sec:t8}) &
```

F1 à F3 portent sur le modèle et relèvent du visa d'`actuary` sur le diff du `.tex` (règle 9), en particulier F2.

## 5. Passages examinés et laissés tels quels

- Descriptions de simulations « à volumes fixés » (protocoles, `fiche:reset`, `fiche:leviers`, `sec:calibration-mc`) : elles disent ce que fait le calcul.
- Loi `z = Pε`, ε_t i.i.d. (`sec:base-residus`, `fiche:durbin-watson`) : énoncée à π̂_t tenu pour connu ; la réserve à δ < 1 est au point (c) de `sec:t8`.
- Hypothèses propres aux tests auxiliaires (Breusch-Pagan, White, Goldfeld-Quandt, Brown-Forsythe, RESET) : hypothèses du test, non du règlement ; couvertes par le point (a) de `sec:t8`.
- `CONTEXT.md` et ADR 0014 : aucun passage restant trouvé.

## 6. Contrôles

Sur une copie hors dépôt où F1 à F5 sont appliquées :

| Contrôle | Résultat |
|---|---|
| Unicité des cinq textes anciens | 5 sur 5 |
| Compilation | aucune erreur, aucun renvoi indéfini, 494 pages |
| `controle_doc_nd.R --bloquant` | 0 violation |
| `concordance_doc_moteur.R --strict` | 0 écart (avant l'abrègement de « section » en « § » dans F4, sans effet sur ce contrôle) |
| `fiche:durbin-watson` | 10 487 caractères sur 10 500, étendue 3 pages, « à vérifier » : non bloquant ; état avant F4 non mesuré |

## 7. Hors périmètre

`R/display_helpers.R`, l. 157, sous-titre du groupe H4 : inchangé, critère **E4** de l'ADR 0018, déjà consigné dans la feuille de route et le `README.md` du dossier, en attente du mainteneur. Aucun constat nouveau, aucune issue proposée.
