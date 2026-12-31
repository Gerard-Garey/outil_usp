# Tâche 3 de C3 : ADR 0001, ADR 0024, CONTEXT.md posés ; ADR 0005 et exigences § 5 proposés

**En bref**
- Les cinq textes sont prêts : trois fichiers modifiés, deux textes proposés ci-dessous. Aucun commit, aucun push.
- Aucun constat n'est périmé sur le fond. Les lignes du `.tex` citées par les rapports ont bougé.
- **À lire avant `docwriter`** : la phrase que `regulatory` propose pour le `.tex` (#692) dit plus que ce que son rapport établit (« Signalements », 1).

## 1. Textes posés

**`/home/user/outil_usp/docs/adr/0001-restitution-tests-degeneres-inoperants.md`** (AB m-1)
- Renvoi daté à la fin de la l. 150 et annotation du 31/12/2026 en fin d'ADR.
- Le titre « un seul test est désigné par base » ne vaut que là où une décision nomme la ligne qui fait foi : autocorrélation d'ordre 1 (Durbin-Watson) et H2 (Breusch-Pagan studentisé).
- Constat confirmé (*vérifié*, lecture de `premium`, `premium_interieur` et `reserve1`) :
  - six lignes de normalité de type test en D. : Shapiro-Wilk, Shapiro-Francia, Anderson-Darling, Lilliefors, Jarque-Bera, D'Agostino ;
  - le test des suites, de type test en E., à côté de Durbin-Watson.

**`/home/user/outil_usp/docs/adr/0024-perequation-activite-entierement-soumise-ecart-type-de-l-acte.md`**
- **AP m-3** : puce datée aux « Limites connues ».
  - La forme sous laquelle les effets du système entrent dans le triangle de la réserve n° 2 n'est pas examinée.
  - Le conflit avec D(2)(h) est donné comme une hypothèse d'`actuary`, ni vérifiée ni levée.
  - σ_USP n'y dépend pas de l'échelle du triangle (*mesuré* : cas `reserve2`, B = 99, triangle × 1,25, × 2 et × 1 000, `parametre_final` identique à 12 décimales).
- **#692** : « Annotation du 31 décembre 2026 (bis) » en fin d'ADR, et renvoi daté à la puce « Lecture adverse (D-5) ».
  - Elle sépare ce que disent les deux textes, ce que `regulatory` en déduit (« raisonnement, non texte ») et la limite (R. 352-5 peut être retourné).
  - Le rattachement (E4) reste une interprétation, et la lecture adverse reste écartée par décision.
  - Elle dit que les textes n'ont pas été relus pour l'occasion, et que R. 352-5 a été retrouvé dans la base LEGI le 27/12.

**`/home/user/outil_usp/CONTEXT.md`**
- **l. 12** (G m-5) : « y est **en général** contredite par la définition des données (non si ces sinistres sont tous éteints dans l'exercice : le terme commun est alors nul) ».
- **l. 16** : même défaut, corrigé en « hypothèse **en général** contredite en réserve n° 1 ».
- **l. 242** (AP m-1) : « à la charge de l'entreprise (Q3, Q4 ; la première applique B(2)(a), C(2)(a), D(2)(a) et l'article 19, § 2, b), sous une forme stricte qui est de l'outil ; le règlement n'énonce pas les deux autres) ». Deux écarts au texte dicté par `regulatory-2b` :
  - « le règlement » au lieu d'« aucun texte », plus étroit et conforme à sa propre version `.tex` ;
  - la mention de la forme stricte, tirée de sa réponse à Q-1.

## 2. ADR 0005 : texte proposé, non posé

**Renvoi**, l. 292, après « dans les quatre cellules (K2b) » :
> *[31/12/2026 : acquis par construction, voir l'annotation du 31 décembre 2026.]*

**En fin d'ADR** :

```markdown
## Annotation du 31 décembre 2026 — l'alignement du 8 × 7 sur le carré (K2b) était acquis par construction (CV-5, #691, branche C3)

> *Rédigée par l'agent architect (IA) sur `claude/textes-et-document`. Le texte qui précède n'est pas réécrit.*

**Origine.** Constat AR-2 d'`actuary`, seconde revue de version 4.0.0 (`docs/revues/20261226-revue-version-4.0.0-2/actuary-4-relecture-reserve1-trapeze-bandes-sources.md`) ; décision du mainteneur du 26/12/2026 (CV-5).

**La propriété.** Sous V2 et à tirages alignés, un carré et le même triangle privé de sa dernière colonne rendent la même batterie de tests : treize statistiques, à l'observé et dans chaque réplication, treize p-values de Monte-Carlo et lignes de `mw_tests()` identiques au bit près. Sans alignement, l'égalité est en loi. La dernière colonne du carré n'a qu'un facteur, donc aucun résidu ; elle est tirée la dernière et n'alimente aucune cellule. Condition : aucun triangle simulé du carré n'est écarté pour sa seule dernière cellule (*lecture* de `.mw_simuler_triangle_etat()`, non testée). La propriété ne vaut ni pour la MSEP, ni pour σ_USP, ni pour l'intervalle bootstrap.

**Preuve.** `tests/unitaires/test_merz_wuthrich_trapeze.R`, à B = 99 (commit `<SHA du test de #691>`) : 8 × 8 contre 8 × 7, et témoin négatif 8 × 7 contre 8 × 6, où l'égalité échoue.

**Ce qui se lit autrement** (annotation du 25 novembre 2026, « Ce qui est établi », point 2). K2b compare deux taux qui estiment la même quantité : il ne pouvait échouer que par l'aléa de tirages non alignés, auquel tiennent les écarts mesurés (+0,0005 à +0,005). L'écart du premier quartile de la lecture stratifiée (+0,013) se lit de même (*déduction*). K2 n'était tenu que par K2b : il n'est donc pas un appui indépendant de V2.

**Ce qui reste établi.** K1, K2′ (V2 rejette moins que V0 dans les quatre cellules), K3 et K4 sont des mesures. Sans K2, la règle R-V2′ du protocole recommandait encore V2, comme amélioration, la réserve sur la pente relative restant écrite pour le 8 × 7 ; elle l'est (`sec:trapeze-niveau`).

**Ce qui ne change pas.** La Décision du 25 novembre 2026, le code, σ_USP, les p-values, les verdicts et les références.

Issue : #691.
```

Sources *vérifiées* : protocole de #612, § 4 (K2, R-V2′) ; tableau `20261123-issue612…`, l. 153 à 170 ; code de `.mw_simuler_triangle_etat()`. Le diff non commité du test de #691 concorde avec ce texte ; je ne l'ai pas exécuté.

## 3. `docs/exigences.md`, § 5.1 : texte proposé, non posé

I m-10 est toujours exact : seul le § 5.6 cite la date. À insérer entre les deux puces du § 5.1 :

```markdown
- Le panneau recueille, sans valeur par défaut ni présélection, la **date de référence du calcul** (ADR 0019) et les **déclarations** dont dépend le paramètre standard : réassurance non proportionnelle en place (méthode de primes) ou couverture pour développements défavorables qualifiante (méthodes de réserve) (ADR 0019) ; activité soumise à un système de péréquation, demandée quand le moteur la dit exigée (ADR 0022 et 0024). L'application transmet ces réponses et affiche les motifs de refus du moteur ; elle ne compare ni date ni segment : c'est le moteur qui déduit le texte applicable et dit si une déclaration est exigée.
```

- Aucune exigence nouvelle : chaque élément est déjà dans `app.R` (l. 740-815 et 1129-1153) et dans les ADR 0019 (point 7), 0022 (point 6) et 0024 (point 9) (*vérifié*).
- La **nature des données** (brutes ou nettes, #55) est aussi une déclaration du panneau, absente du § 5. Je l'ai laissée de côté, le plan ne visant que les ADR 0019 et 0022. L'ajouter tient en quelques mots, si la session le veut.

## 4. Signalements

1. **#692, phrase pour le `.tex`** (`regulatory-2`, G-2). Elle dit que « l'approbation d'un paramètre propre suppose le respect des articles 218, 219 et 220 (… article 6, point a)) ». Or le passage cité dans le rapport porte sur la **révocation** de l'approbation. L'ADR écrit « révoquée » ; le `.tex` devrait faire de même, ou citer un article sur l'octroi. À trancher par `actuary` à la relecture. Je n'ai pas lu l'acte 2015/498.
2. **G m-5 a d'autres occurrences dans le `.tex`** que la l. 4225 : l. 6910, 7607 et 11482 sont aussi catégoriques. À joindre au même commit de `docwriter`.
3. **#691, condition sur les triangles écartés** : à confirmer par `actuary`. Elle vaut aussi pour la phrase du `.tex`.

## 5. `git diff --stat`

```
 CONTEXT.md                                         |  6 ++---
 .../0001-restitution-tests-degeneres-inoperants.md | 22 +++++++++++++++-
 ...ite-entierement-soumise-ecart-type-de-l-acte.md | 21 ++++++++++++++-
 tests/unitaires/test_merz_wuthrich_trapeze.R       | 30 ++++++++++++++++++++++
```
Le quatrième fichier est celui de l'autre agent. `git diff --check` ne relève rien.

## Retour

- **Statut** : `complet` pour les points 1 à 3 ; points 4 et 5 rendus en proposition, comme demandé.
- **Informations manquantes** : SHA du test de #691.
- **Décisions non résolues** : aucune pour le mainteneur. Les signalements 1 et 3 vont à `actuary`.
- **Critères déclenchés** : ADR 0001 et 0024 annotés, non contredits. Aucun contrat partagé, changement de résultat ni désaccord.
- **Prochaine action** :
  - commiter ces trois fichiers ;
  - poser le § 5.1 des exigences ;
  - poser l'annotation de l'ADR 0005 une fois le test commité ;
  - soumettre le tout aux relectures de la tâche 5 : `actuary` pour l'annotation de #692 et la l. 242, `regulatory` pour l'ADR 0024, `CONTEXT.md` et les exigences.
