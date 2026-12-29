# Avis d'`actuary` sur les questions Q-1 et Q-2 de l'audit de #718

> *Rédigé par l'agent actuary (IA), 29/12/2026.* Moteur lu et exécuté : clone `audit718`, `R/engine.R` md5 `b74d3a58…`. Règle proposée essayée dans un clone à part. **[V]** : mesuré par moi.

| Question | Réponse |
|---|---|
| Q-1. Dates, jours cumulés, âges arrondis | **Refus confirmé, aucun code à changer.** À dire au visa. |
| Q-2 (a). Gravité | **Majeur**, limité aux triangles à plus d'années d'accident que de développement (trapèzes). |
| Q-2 (b). Règle | **Contenu de la colonne et titre sans chiffre** (§ 2.2). La règle de l'audit laisse passer le cas même qu'il a mesuré. |
| Q-2 (d). Place | **Dans #718**, si le mainteneur accepte l'extension. |

## 1. Q-1 : titres justes, désormais refusés

Ma phrase du 26/12, « Je ne vois pas d'usage légitime écarté », était **inexacte** : les jours cumulés et les âges arrondis en sont.

Je confirme pourtant le refus :
- il ne produit aucun σ_USP faux ;
- le motif cite les titres, et son remède (0, 1, 2… ou 12, 24, 36…) convient ;
- admettre ces cas demanderait une tolérance, donc une règle plus faible contre les montants.

**À dire au visa** : ce refus touche aussi le triangle carré 8 × 8 **[V]**, lu jusqu'ici sans contrôle des titres. Le tableau parle de titres « seulement mal saisis » ; c'est inexact pour ces trois cas. Si le tableau est régénéré, corriger la phrase et y ajouter une ligne « 365, 730, 1095, 1461… ».

## 2. Q-2 : colonne d'années au titre non reconnu

### 2.1 Gravité [V]

| Fichier (seule la colonne d'années change) | Trapèze 8 × 6 (juste : 0,0476) | Carré 8 × 8 |
|---|---|---|
| « annee » ou titre vide, 1 à 8 | **0,1764** | refusé, D(2)(e) |
| « annee » ou titre vide, 2017 à 2024 | **0,0589** | refusé, D(2)(e) |
| `i`, puis une colonne « annee » 2017 à 2024 | **0,0589** | refusé, D(2)(e) |
| « annee » en dernière colonne, 2017 à 2024 | **0,0568** | refusé, D(2)(e) |

- **Majeur** : « annee » est un titre naturel et σ_USP est faux. Avec des millésimes, l'erreur est la plus trompeuse : 0,0589 paraît plausible.
- **Le carré n'est pas exposé** : la colonne en trop le fait refuser, mais par un motif qui n'en dit pas la cause.
- **Pas tout à fait silencieux** : l'avertissement des cellules sous la diagonale s'affiche, sans dire la cause.

### 2.2 Règle recommandée

**Refuser si une colonne, autre que la colonne `i`, remplit ces deux conditions :**
1. son titre est vide ou ne contient **aucun chiffre** ;
2. elle porte, sur **toutes** les lignes (cinq au moins), des **entiers qui se suivent de 1 en 1**.

Place : après le refus des cellules non numériques, avant `mw_valider_triangle()`. Titres lus en octets (`useBytes = TRUE`), pour « année » en Windows-1252.

| Option | Cas du § 2.1 refusés (trapèze, 6 cas) | Coût |
|---|---|---|
| Règle de l'audit (premier titre en texte, les autres numériques) | **0 sur 6** : les titres `j0`, `j1`… sont du texte. Elle ne prend que « annee, 0, 1, 2… » avec des entiers consécutifs. | faible |
| Contenu seul, sans regarder le titre | 6 sur 6 | refuse aussi un vrai triangle titré `j0` dont les montants valent 10, 11, …, 17 **[V]** |
| **Contenu et titre sans chiffre** | **6 sur 6** | voir ci-dessous |
| Admettre « annee », « an », vide… | seulement les titres de la liste | liste sans fin (« exercice », « survenance »…) ; revient sur une décision prise en #555 |

**Faux positifs [V]** :
- les triangles du dépôt, les 16 fichiers acceptés comme triangles parmi 86 lus (`tests/donnees`, `docs/revues`) et les titres `j0`… ou 12, 24… : **aucun écarté** ;
- **des tests échouent, sur des données artificielles** : 4 assertions sur 518 dans `test_controles_entree.R` (en-têtes romains, #568), dont les montants valent 101, 102, …, 106 sous « II ». Leurs données sont à adapter, au cas par cas : changer le seul générateur en laisse encore une en échec ;
- partie 2 de ce fichier, `test_entetes_triangle.R`, `test_merz_wuthrich_trapeze.R` et `test_application_partie_2.R` : 0 échec. Les autres batteries n'ont pas été passées avec cette règle.

Seul usage légitime écarté : des montants consécutifs de 1 en 1 sous un titre sans chiffre. Le motif donne la sortie.

**Restent non détectés, à écrire au document** :
- une colonne d'années au titre avec chiffre (« Colonne1 ») ou aux années non consécutives ;
- des années en dates de classeur : sur le trapèze du dépôt, `run_engine()` refuse alors le calcul (réserve négative) **[V]**, sans garantie ailleurs.

### 2.3 Motif définitif (exécuté tel quel [V])

> `Colonne %d du fichier : des entiers qui se suivent, de %.0f a %.0f, sur toutes les lignes, sous un en-tete vide ou sans chiffre. Cette colonne semble porter les annees d'accident, non des montants. Si ce sont des annees, lui donner l'en-tete i, ou la retirer si le fichier a deja une colonne i. Si ce sont des montants, lui donner un en-tete d'annee de developpement, par exemple j0 pour la premiere.`

- `%d` : position dans le tableau reçu (`lv$gardees`) ; puis première et dernière valeurs. Une seule colonne citée, la première fautive.
- Remède vérifié **[V]** : « annee » remplacé par `i`, le trapèze est lu en 8 × 6.

### 2.4 Recommandation au mainteneur

> Un triangle qui compte plus d'années d'accident que d'années de développement peut porter une colonne d'années intitulée « année » au lieu de « i ». L'outil prend alors ces années pour des montants et rend un σ_USP faux : 0,059 ou 0,176 au lieu de 0,048 sur notre exemple. Un avertissement s'affiche, mais il n'explique pas la cause. Un triangle carré, lui, est déjà refusé.
>
> **Je recommande de le corriger maintenant, dans #718.** C'est la même famille d'erreur, dans la même fonction : une colonne d'années lue comme des montants. Le fichier serait refusé avec un message disant quoi changer. Aucun triangle du dépôt n'est touché.
>
> Le coût : une dizaine de lignes de code, quelques tests à adapter, un tableau à refaire et un contrôle du changement. Un seul visa suffirait. Si vous préférez ne pas élargir #718, écrivez au moins cette limite dans le document et dans l'aide de l'import.

## Retour

- **Statut** : `revue requise` (extension de périmètre).
- **Résultat** : Q-1, refus confirmé ; Q-2, défaut majeur, règle et motif fournis, à joindre à #718.
- **Preuves** : `h1.R` (cas, comparaison des règles) et `mot.R` (motif, remède), dans `/tmp/claude-0/s/743482382977/scratchpad/act717/` ; règle essayée dans `h1/`, même dossier. σ_USP obtenus par la voie rapide `mw_ajuster()`, `mw_msep()`, `mw_parametre()` ; 0,0589 confirmé par `run_engine()`, 0,1764 égal à la mesure de l'audit.
- **Non vérifié** : classeurs portant ces titres (même fonction, non rejoués) ; un vrai classeur Excel ; les batteries restantes. J'ai dépassé par moments la limite d'un processus (deux au plus).
- **Texte dicté** : le motif du § 2.3 est de moi ; une autre consultation doit le relire dans son contexte.
- **Décisions non résolues (mainteneur)** : extension de #718 ; visa de ses résultats, refus de Q-1 compris.
- **Critères déclenchés** : changement de résultat ; désaccord partiel avec `audit` sur la règle (non sur la gravité), tranché par la mesure du § 2.2.
- **Constats hors périmètre** : H-1, critère E1, preuve au § 2.1.
- **Prochaine action recommandée** : poser au mainteneur la question du § 2.4 avant de figer le moteur ; s'il accepte, `coder-approfondi`, tableau 718 régénéré, `audit` sur le diff, puis visa.
