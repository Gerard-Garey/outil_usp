> *Rédigé par l'agent actuary (IA), consultation neuve, 31/12/2026. Lecture seule : rien n'a été écrit dans le dépôt ni sur GitHub.*

# C3 : relecture en place des textes dictés (règle 9)

## Verdict : **validé avec trois réserves mineures**

- **Une réserve porte sur le `.tex` (R1)** : la phrase générale est fausse pour Goldfeld-Quandt et contredite par la phrase suivante.
- **Deux portent sur des `.md`** (R5 dans l'ADR 0001, R6 dans `CONTEXT.md`). Elles ne demandent pas `docwriter`.
- Tous les autres textes sont justes à leur place. Aucun chiffre n'est faux, aucun résultat ne change.
- **R-1 est bien présenté comme une interprétation**, sans prêter au texte.

## 1. Verdict par texte

| Texte | Verdict | Motif |
|---|---|---|
| **R1**, `sec:t8` | **à corriger** | § 2.1 |
| Écart 1 de `docwriter` (« le niveau de cette p-value conditionnelle ») | validé | Lève une vraie ambiguïté |
| **R2**, `sec:boot-mw` | validé | L'alinéa précédent est bien celui de la colonne J−1 dégénérée. Il porte la condition propre à la famille α |
| **R3**, `sec:calibration-mc` | validé | Shapiro-Wilk est rattaché sans ambiguïté à la première mesure |
| **R4**, `mw:m4gr` | validé | Relu dans `reserve2.rds` : (1, 4) a le plus grand \|DFBETAS\| (1,527). (0, 3) a l'effet relatif le plus fort (0,44 % contre 0,30 %) |
| **F1**, `sec:trapeze-niveau` | validé | Voir § 3 |
| **R-1**, `sec:segments` | validé | § 1.1 |
| **R-2**, `sec:segments` | validé | Conforme à l'art. 219, § 1, e), ii). Pour la réassurance non proportionnelle, la déclaration n'agit que sur données nettes (en-tête du contrôle des déclarations, `R/engine.R`) |
| **R-3 (a) et (b)**, et écart 2 (virgule) | validés | Portées exactes, ponctuation correcte |
| **F-1**, `sec:notations` | validé | Le terme commun est défini plus loin dans le même sens |
| Suivi, dont F-4 et F-5 | validé | Conforme aux rapports d'origine |
| **R5**, ADR 0001 | **à corriger** | § 2.2 |
| **R6**, `CONTEXT.md` | **à corriger** | § 2.3 |
| **F-2**, ADR 0024 | validé | Voir § 3 |
| **F-3**, `docs/exigences.md` § 5.1 | validé | Une couverture qualifiante et une activité soumise en partie font bien refuser le calcul |

### 1.1. R-1, article 149, § 5, et article 218, § 1, c)

Textes relus dans les deux consolidations locales.

- **Art. 149, § 5** : les entreprises « peuvent remplacer les écarts types […] des activités soumises à un système de péréquation par des paramètres spécifiques à l'entreprise ». « En permettant un pour les activités soumises » est fidèle.
- **Art. 218, § 1, c)** : vise les écarts-types de l'art. 148 « pour chaque segment figurant à l'annexe XIV », sans citer l'art. 149. Le document le dit quelques lignes plus haut.
- **Le raisonnement est attribué à l'outil** (« L'outil en tire, par raisonnement »). Il est suivi de l'objection, puis de « La lecture retenue n'est pas énoncée par le règlement ».
- **Pas de contradiction avec la suite** : « La lecture contraire […] est écartée par l'outil ; le texte ne la dément pas » s'enchaîne correctement.

## 2. Réserves, avec texte de remplacement

### 2.1. R1, `sec:t8` : généralisation fausse

**Défaut 1.** Le texte dit que la p conditionnelle « rend conservateurs les tests d'hétéroscédasticité, de valeurs aberrantes et d'asymétrie » au bord. Ce n'est vrai qu'en moyenne, et sur J2 et J3 seulement.

Taux de rejet à 0,10, lus au tableau T1 bis (V1 : p marginale ; V3b : p conditionnelle) :

| Bord | Moyenne des huit statistiques, V1 → V3b | Goldfeld-Quandt, V1 → V3b |
|---|---|---|
| J2, bord 0 | 0,099 → 0,083 | 0,069 → **0,095** |
| J2, bord 1 | 0,099 → 0,073 | 0,072 → **0,101** |
| J3, bord 0 | 0,101 → 0,075 | 0,041 → **0,099** |
| J3, bord 1 | 0,099 → 0,071 | 0,057 → **0,101** |
| J1, bord 1 | 0,107 → 0,095 | 0,104 → 0,083 |

- **Goldfeld-Quandt** est rapproché du seuil sur J2 et J3, à l'inverse de ce que dit la phrase. `sec:calibration-mc`, constat (ii), dit d'ailleurs que son écart « disparaît, dans les trois régimes ».
- **Breusch-Pagan sur J1** : la parenthèse qui suit (0,110, « plus près du seuil ») contredit aussitôt la phrase générale introduite par « Ainsi ».

**Défaut 2.** « Celle que cette ligne retient au bord » n'est vrai qu'au bord 1. Au bord 0, à volumes non constants, π̂_t varie et Mann-Kendall retient sa p de Monte-Carlo (règle R7).

**Remplacer** « L'outil ne la retient pas au bord~: elle y rend […] section~\ref{sec:calibration-mc}). » par :
```latex
  L'outil ne la retient pas au bord~: sur J2 et J3, elle y est conservatrice en moyenne pour les huit statistiques
  d'hétéroscédasticité, de valeurs aberrantes et d'asymétrie (non pour Goldfeld--Quandt, qu'elle y rapproche du seuil), et elle y
  perd de la puissance sous les alternatives mesurées (règle retenue, section~\ref{sec:calibration-mc}).
```
**Et** « celle que cette ligne\n  retient au bord, est libéral » par :
```latex
celle que cette ligne
  retient au bord~1, est libéral
```
Le reste du passage ne change pas. L'entrée de suivi reste juste.

### 2.2. R5, ADR 0001 : la troisième puce est inexacte au-delà de T = 8

**Défaut.** La puce présente Mann-Kendall comme la seule ligne désignée contre la tendance. Or « Tendance par signes du ratio S/P » (Cox-Stuart) vise la même alternative, selon son propre commentaire. Elle n'est en diagnostic à T = 8 que par la règle R1 (p_min = 0,125), et non par décision.

**Preuve, mesurée** : jeu construit à T = 12, `run_engine()`, B = 199, α = 0,10.

| Ligne | Type | Verdict | p |
|---|---|---|---|
| Mann-Kendall | test | OK | 0,381 |
| Cox-Stuart | **test** | **OK** | 0,6875 (p_min 0,031) |
| Spearman ratio contre temps | diagnostic | INFO | sans p retenue |

**Remplacer** la troisième puce par :
```markdown
- **tendance du ratio dans le temps** : Mann-Kendall, à l'égard du seul Spearman ratio contre temps, diagnostic par décision. La tendance par signes (Cox-Stuart), de même alternative, n'est pas visée : elle garde un verdict dès que p_min < α, et n'est un diagnostic à T = 8 que par la règle R1.
```

**Le reste de la liste est exact**, vérifié sur `premium.rds`, `premium_interieur.rds` et `reserve1.rds` :
- **Autres lignes de type diagnostic par décision** : Cramér-von Mises, Kolmogorov-Smirnov, Smirnov et ESD nomment bien leur ligne qui fait foi.
- **H2** : quatre lignes renvoient à Breusch-Pagan studentisé.
- **Bartels** renvoie à Durbin-Watson.
- **Student et Fisher sur la pente** renvoient à Pitman, mais leur commentaire dit « Diagnostic sans verdict » et non « par décision ». Leur absence de la liste est donc correcte.

### 2.3. R6, `CONTEXT.md` : condition manquante

**Défaut.** « À δ = 1, la statistique des lignes qui ne lisent que les ratios ou les z_t garde sa loi. » Le document (`sec:t8`, point (b)) ajoute « À π̂_t constant ». Sans cette condition, les z_t dépendent des volumes par π̂_t, et la phrase est fausse pour eux, même à δ vrai égal à 1.

**Remplacer** « à δ = 1, la statistique des lignes » par :
```markdown
à δ = 1 et à π̂_t constant, la statistique des lignes
```

## 3. Remarques sans suite nécessaire

- **F1** : la parenthèse, placée sur le 8 × 6 seul, laisse croire que les intervalles cités du 8 × 7 sont corrigés. Seul le test K1 l'est (Holm, à 0,05).
- **R1** : l'écart libéral de la p exacte vient de `sec:base-residus`, non du tableau T1 bis. La section est citée plus haut dans le même alinéa.
- **ADR 0024 (bis)** : le titre et l'origine disent encore « deux textes de procédure », alors que R. 352-5 n'en est pas un. « Il porte sur la révocation » a pour antécédent grammatical « la règle ».
- **R-2** : « ce point […] ; cette mention y concerne » est lourd mais exact.

## 4. Retour

- **Statut** : `complet`.
- **Vérifié** : tableau T1 bis relu et moyennes recalculées ; trois références lognormales et `reserve2.rds` lues ; un calcul à T = 12 exécuté ; art. 149, 218 et 219 relus dans les deux consolidations locales.
- **Non vérifié** :
  - règlement d'exécution 2015/498 et art. R. 352-5, absents du dépôt : citations reprises des relevés de `regulatory` ;
  - compilation et concordance après les textes du § 2 ;
  - rendu des pages.
- **Informations manquantes** : aucune.
- **Textes dictés par moi** : les remplacements du § 2 (R1 en deux endroits, R5, R6). Une autre consultation doit les relire en place.
- **Décision à prendre par le mainteneur** : R1 touche le `.tex` après la reprise unique de `docwriter`. Je recommande d'autoriser un commit `docs:` borné à ces deux remplacements, avant le commit du PDF. À défaut, le constat est à consigner dans la PR : défaut mineur, sans effet sur σ_USP, un verdict ou une p-value.
- **Critères déclenchés** : désaccord ponctuel avec la consultation précédente d'`actuary` sur R1, R5 et R6. Il est tranché par le document, les références et la mesure, donc sans escalade. Aucun changement de résultat.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : R5 et R6 par la session ou `architect` ; décision sur R1 ; relecture de ces textes ; puis commit du PDF.

Scripts dans `/tmp/claude-0/s/234318470667/scratchpad/n/` : `x.py`, `r.R`, `t2.R`.
