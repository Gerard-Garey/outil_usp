*Rédigé par l'agent regulatory (IA), le 31/12/2026.*

# C3, tâche 5 : conformité réglementaire du diff `847ddff7..19999ea6`

**Verdict global : conforme, sous trois corrections mineures à poser en une seule reprise (R-1 à R-3).** Aucun constat n'est bloquant ni majeur. Aucune citation n'est fausse. Aucun σ_USP, verdict ni refus n'est touché : `R/`, `app.R` et le PDF sont inchangés sur l'intervalle.

- **Question 1, article 6 a)** : la citation est exacte et le mot « révoquée » est honnête. En revanche, « vont dans le même sens » dit plus que les deux textes, et il manque le maillon du raisonnement (R-1).
- **Question 2, « consolidée du 30.1.2027 »** : exact. Cette date est bien celle d'une consolidation de la directive, et les articles 101, 104, 109 bis et 110 y sont identiques. Je les ai comparés moi-même ce jour.

## 1. Sources lues le 31/12/2026

| Source | Accès (UTC) | Résultat |
|---|---|---|
| Règlement délégué 2015/35, consolidations du 14.11.2024 et du 30.1.2027 (racine) | local | Art. 19, 149, 218, 219, 220 : textes identiques. Art. 117 : différent (▼M13). Annexe XVII : une seule différence d'extraction (« v » isolé devant une image, D(5)(d)(ii)), aucune de texte |
| Images des deux lignes de D(5)(d)(ii), consolidation du 30.1.2027 | rendu graphique | Ligne 1 : 1/(I−j−1) · Σ C(i,j)(C(i,j+1)/C(i,j) − f̂_j)², pour j = 0, …, J−2. Ligne 2 : règle de minimum, pour j = J−1 |
| Directive, `publications.europa.eu/resource/celex/02009L0138-20270130` | 15:37:06, HTTP 200, 2 810 203 octets, SHA-256 `cb349b28…e020` | En-tête : « 02009L0138 — FR — 30.01.2027 — 813.003 ». Dernier acte modificatif listé : directive (UE) 2025/2 |
| Directive, `…/02009L0138-20250117` | 15:37:08, HTTP 200, 2 288 526 octets, SHA-256 `cbacf9e2…9a1b` | En-tête : « 17.01.2025 — 013.001 » |
| Règlement d'exécution 2015/498, `…/celex/32015R0498` | 15:37:09, HTTP 200, 37 226 octets, SHA-256 `048277ce…28df` | Même empreinte que le 26/12. Articles 1 à 7 relus |
| Code des assurances, R. 352-5, Légifrance | 15:37:11, **HTTP 403** | **Non relu** |
| R. 352-5, base LEGI | Stock du 8/11/2026 : téléchargement interrompu après 40 min, article non atteint. Incréments des 27, 28, 29 et 30/12 lus (15:38 à 15:41) | Aucun fichier `LEGIARTI000030564441` ni `LEGIARTI000036332133`, aucun `NUM` `R352-5`. Listes de suppression non dépouillées |

**R. 352-5 (V) est donc non relu par moi.** Sa citation reprend celle que `sec:biblio` porte déjà. Le relevé du 27/12 a retrouvé l'article dans le stock LEGI (`regulatory-1-date-des-sources.md`, § 1.2). `sec:biblio` cite l'article à sa version « en vigueur au 25 novembre 2026 (Légifrance) », ce qui reste vrai. Le document n'est pas trompeur sur ce point.

## 2. Verdict par passage

| Passage | Ligne actuelle | Preuve | Verdict |
|---|---|---|---|
| **7a**, citation de 2015/498, art. 6 a) | 2897-2899 | Mot pour mot. Le texte poursuit « du règlement délégué (UE) 2015/35 », coupé après le guillemet | citation **conforme** |
| **7a**, « ne met pas à part l'article 149 » | 2899 | Aucun article de l'acte ne cite l'art. 149 | **conforme** |
| **7a**, citation de R. 352-5 (V) | 2899-2901 | Identique à celle de `sec:biblio` | **conforme au relevé antérieur, non relu** |
| **7a**, raisonnement | 2896-2903 | voir R-1 | **interprétation**, à reformuler |
| **7b** | 4254-4255 | C(1)(a), C(1)(b) ; cohérent avec 4286-4300 | **conforme** (F-1) |
| **7c**, **7d**, **7e** | 6958, 7672, 11558 | Même déduction, « en général » exact | **conforme** |
| **3**, renvoi « B(5)(d), C(5)(d) » | 11274-11277 | π_t est bien défini au point (d) du § 5 de chaque section | **conforme** |
| **2b**, « première ligne de D(5)(d)(ii) » | alinéa « Carré privé de sa dernière colonne » | Image relue. Pour le carré, la colonne visée est j = J−2, dans le champ de la ligne 1. Pour le trapèze, c'est j = J−1, où le texte prescrit la ligne 2. Le document dit ailleurs que cette simulation est une convention de l'outil et que MSEP et σ_USP gardent la règle de minimum | **conforme** |
| **W1**, exigences rattachées au règlement | 2951-2959 | B(2)(a), C(2)(a), D(2)(a) ; art. 19 § 2 b) ; art. 219 § 1 a) ; paraphrases exactes, règle stricte attribuée à l'outil | **conforme** |
| **W1**, « moins de cinq années » | 2961-2962 | B(2)(b), C(2)(b), D(2)(b) | **conforme** |
| **W1**, effet de l'exclusion | 2964-2970 | C(1) : un exercice ; D(2)(b), (c), (e). Un carré privé de k années d'accident perd k années de développement. D(2)(d) sur la nouvelle première année : même lecture qu'en 17226-17231 | **conforme** |
| **W1**, art. 149 § 2 b) et c) | 2970-2975 | Effets du système mentionnés pour les sinistres et les provisions, non pour la prime acquise | **conforme** |
| **W2**, « sans que l'article 117, paragraphe 3, l'exige » | 2814 | Exact dans les deux versions | **conforme** |
| **W2**, art. 219 § 1 e) ii) | 2816-2819 | Citation exacte, tronquée sans déformer. La glose « il porte sur les données nettes » est inexacte | **à corriger** (R-2) |
| **W2**, notice de la directive | 22945-22949 | Art. 109 bis § 4 et 5, art. 110 : portée exacte. Identité vérifiée | **conforme** |
| **ADR 0024**, annotation (bis) | fin d'ADR | Citations exactes. L'annotation dit que les textes n'ont pas été relus et que la déduction est un raisonnement. Elle contient le maillon absent du `.tex` | **conforme** (F-2) |
| **ADR 0024**, puce AP m-3 | § Limites | Art. 219 § 1 e) ii) couvre bien une hypothèse d'élaboration des données. D(2)(h) est donné comme hypothèse non levée | **conforme** |
| **CONTEXT.md**, l. 12 et 16 | idem | Même fond que 7b et 7e | **conforme** |
| **CONTEXT.md**, l. 242 | idem | Même répartition que W1 et que le commentaire de `R/engine.R` au-dessus d'`EXIGENCES_DONNEES_PEREQUATION` | **conforme** |
| **`docs/exigences.md` § 5.1** | nouvelle puce | L'application transmet la déclaration et lit `perequation_requise` du moteur | **conforme** (F-3) |

## 3. Réserves à corriger (toutes mineures)

### R-1 — `.tex`, 2896-2903 (7a)

**Défauts**
1. « Deux textes de procédure » : R. 352-5 (V) n'est pas un texte de procédure. Il transpose l'article 104, paragraphe 7, de la directive, comme le dit `sec:biblio`.
2. « Vont dans le même sens » : pris seuls, ces textes disent qu'un paramètre propre doit relever de l'article 218. Si l'écart-type de l'acte n'en relève pas, ils appuient la lecture contraire. Ils ne soutiennent la lecture de l'outil qu'avec l'article 149, paragraphe 5, et ce maillon manque au `.tex` alors qu'il est dans l'ADR 0024. La formule venait de ma proposition du 26/12 ; je la retire.
3. L'article 6 a) porte sur la révocation. Le passage à une condition d'octroi est l'inférence elle-même ; il faut le dire.
4. « Cette lecture n'est pas énoncée par le règlement » suit maintenant l'objection : on ne sait plus quelle lecture est visée.

**Remplacer**, de « Deux textes de procédure vont » jusqu'à « Cette lecture n'est pas énoncée par le règlement. », **par** :

```latex
Deux autres textes éclairent cette lecture, sans l'énoncer ni la trancher. L'approbation peut être
révoquée quand l'entreprise «~a cessé de respecter les conditions énoncées à
l'article~101 de la directive 2009/138/CE et aux articles~218, 219 et~220~» du règlement délégué
(règlement d'exécution (UE)~2015/498, article~6, point~a))~; ce texte porte sur la révocation, non sur
l'octroi, et ne met pas à part l'article~149. L'article~R.~352-5 (V) du code des assurances désigne le
sous-ensemble remplaçable comme «~un sous-ensemble des paramètres précisés à l'article~218~». L'outil en
tire, par raisonnement, qu'un paramètre propre doit être l'un de ceux de l'article~218~; l'article~149,
paragraphe~5, en permettant un pour les activités soumises, ce paramètre est alors celui de
l'article~218, paragraphe~1, point~c), dont l'acte d'exécution fixe la valeur standard. On peut objecter
que l'écart-type de l'acte n'est pas précisé à l'article~218~; ces deux textes appuieraient alors la
lecture contraire. La lecture retenue n'est pas énoncée par le règlement.
```

### R-2 — `.tex`, 2818-2819 (W2, couverture non proportionnelle)

**Défaut** : « il porte sur les données nettes » attribue à l'article 219 une restriction qu'il n'a pas. Le point e) ii) vise toutes les données et cite aussi les sinistres catastrophiques et la répartition des dépenses. Seule la mention des créances de réassurance concerne l'ajustement net.

**Remplacer** « il porte sur les données nettes, seules sur lesquelles la déclaration agit, et ne fixe pas le contenu de cette description » **par** :

```latex
ce point vaut pour toutes les données~; cette mention y concerne l'ajustement des données nettes, seules
sur lesquelles la déclaration agit. Il ne dit rien du contenu de la description demandée ici
```

### R-3 — `.tex`, `sec:biblio`, portées non mises à jour après 7a

**Défaut** : W2 a complété la portée de la directive. Celles de 2015/498 et du code des assurances ignorent le nouvel emploi. La première énumère les articles 1er, 2 et 3 seulement ; la seconde dit « cité en page d'objet » seulement.

**(a)** Notice de 2015/498 (23005-23017) : remplacer « et article~3, paragraphe~2 (examen des hypothèses par l'autorité de contrôle). » par :

```latex
article~3, paragraphe~2 (examen des hypothèses par l'autorité de contrôle), et article~6, point~a)
(révocation de l'approbation), cité à la section~\ref{sec:segments}.
```

Retirer aussi le « et » qui précède « article~2 » n'est pas nécessaire : il n'y en a pas.

**(b)** Code des assurances (23101) : remplacer « cité en page d'objet (ligne «~Transposition~»)~: » par :

```latex
cité en page d'objet (ligne «~Transposition~») et à la section~\ref{sec:segments}~:
```

## 4. Facultatif

- **F-1**, 4254-4255 : « le terme commun » apparaît avant sa définition, donnée en fin de sous-section. Remplacer « le terme commun étant alors nul » par « le terme que $y_t$ et $x_{t+1}$ partagent étant alors nul ».
- **F-2**, ADR 0024 (bis), à corriger seulement avant la fusion :
  - « Que disent ces textes », première puce : ajouter « ; il porte sur la révocation, non sur l'octroi ».
  - « Limite » : remplacer « Ces textes appuient la lecture, ils ne la tranchent pas » par « Ces textes n'appuient la lecture que joints à l'art. 149, § 5, et ne la tranchent pas ».
- **F-3**, `docs/exigences.md` § 5.1 : une couverture qualifiante déclarée présente ne change pas le paramètre standard, elle fait refuser le calcul. Remplacer « dont dépend le paramètre standard » par « dont dépendent le paramètre standard ou le refus du calcul ».
- **F-4**, `docs/suivi-documentation/I.md`, historique de #692 : « sources lues par `regulatory` » est inexact pour R. 352-5, que `regulatory-2` disait non relu. Remplacer par « 2015/498 lu par `regulatory` ; R. 352-5 cité d'après `sec:biblio`, retrouvé dans la base LEGI le 27/12/2026 ».
- **F-5**, `docs/suivi-documentation/IV.md`, historique de #693 : ajouter « comparaison refaite par `regulatory` le 31/12/2026, 15:37 UTC, articles identiques ».

## 5. Hors périmètre et suites

- **Hors périmètre** : aucun constat, donc aucun critère de l'ADR 0018. R-1 à R-3 portent sur le texte de la branche, et aucune issue n'est proposée.
- **Interprétation déjà tranchée** : le rattachement de l'article 149, paragraphe 5, à l'article 218, paragraphe 1, point c), reste une interprétation, retenue par décision du mainteneur (CV-10). R-1 ne la rouvre pas.
- **Relecture** : je suis l'auteur du texte de remplacement de R-1 et de la lecture initiale. Il doit donc être relu en place par une autre consultation que la mienne.
- **Non vérifié** :
  - la compilation après ces textes ;
  - le fond statistique des blocs 3 et 2b, qui relève d'`actuary` (je n'ai contrôlé que leurs renvois réglementaires) ;
  - R. 352-5 à la source.
- **Écritures** : rien dans le dépôt ni sur GitHub. Extractions sous `/tmp/claude-0/s/234318470667/scratchpad/reg/`.
