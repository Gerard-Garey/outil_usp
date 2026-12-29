# Audit léger du complément de #718 (`76173223..520a65f2`)

**Verdict : conforme avec réserves, toutes mineures.** Aucun constat bloquant ni majeur, aucune reprise à demander. La règle, sa place et son motif suivent l'avis d'`actuary` (§ 2.2 et § 2.3). Le point m-1 est à dire au mainteneur lors du visa.

Moteur audité : `R/engine.R`, md5 `f65796e4f13ef41d25552bfe9dc92a9c`, celui que cite le tableau 718.

## 1. Constats (tous mineurs)

| N° | Emplacement | Scénario et mesure | Suite possible |
|---|---|---|---|
| m-1 | `docs/revues/20261229-c2-3-lecture-des-fichiers/tableau-718.md`, introduction et § 1 bis | **Le tableau ne dit pas ce qui échappe encore à la règle.** Sur le trapèze du dépôt, des années 2017 à 2024 restent lues comme des montants (8 × 7) sous « Colonne1 », « annee 1 », « v1 », ou « V2 » en première colonne. De même, sous « annee », pour des années avec un trou, décroissantes ou en numéros de série de dates. CSV et classeur : même résultat, avec le seul avertissement des cellules sous la diagonale.<br>Limite antérieure au diff, admise par `actuary` et écrite dans le commentaire du moteur. | Le dire au visa ; l'écrire dans `sec:controles` (déjà prévu). Pas de reprise. |
| m-2 | `R/engine.R:9650`, `engine_lire_triangle()` ; `.entete_absent()` | **Un titre « V1 » ou « X1 » réellement saisi est pris pour un titre vide**, si la colonne est à cette position. Montants 10 à 17 sous V1…V6, sans colonne `i` : lus avant, refusés après, au motif « en-tete vide ou sans chiffre », inexact pour qui a écrit « V1 ». Même refus pour une matrice sans noms passée directement au moteur.<br>Portée étroite : il faut des montants qui se suivent de 1 en 1. Avec des montants ordinaires, ou une colonne `i` devant, V1…V6 sont lus. Le remède du motif (`j0`) fonctionne. | Aucune. Sans cette assimilation, un titre vide de classeur, lu « V1 », échapperait à la règle ; rien ne distingue les deux cas. |

## 2. Vérifications exécutées (`LC_ALL=C.UTF-8`)

**Batteries et tableau**

| Contrôle | Résultat |
|---|---|
| `test_entetes_triangle.R` | 53 sur 53 |
| `test_controles_entree.R` | 519 sur 519 ; un cas témoin `openxlsx` sauté (paquet absent) |
| `test_reproductibilite.R` | 7 cas conformes, 0 feuille non strictement identique |
| Section 718 rejouée vers un autre fichier, un processus | `CONTROLES OK`. Seuls diffèrent la commande, le HEAD, la durée et le md5 du script (réduit à un processus pour cet essai). Le md5 cité par le tableau est bien celui du script commité. |
| Motif du moteur comparé par `identical()` au § 2.3 de l'avis | identique, 400 caractères |

**σ_USP remesurés par `run_engine()`, hors du script du tableau** : tous égaux au tableau.

| Fichier (trapèze) | Avant | Après |
|---|---|---|
| Titres corrects | 0,04757970671 | 0,04757970671 |
| « annee », 1 à 8 | 0,1764184191 | refusé, colonne 1 |
| « annee », 2017 à 2024 | 0,05890347502 | refusé, colonne 1 |
| « annee » en dernière colonne | 0,05679360814 | refusé, colonne 7 |
| Montants 10 à 17 sous « j0 » | 0,06161557308 | 0,06161557308 |
| Montants 10 à 17 sous « dev » | 0,06161557308 | refusé, colonne 2 |

**Cas adverses** (environ 50 lectures, avant et après) : aucune erreur R.
- **Titres refusés à raison** : « Année », « N », « II », idéogramme, blancs seuls, `NA`, « #REF! ». « i » précédé d'un blanc est lu normalement.
- **Colonne `i` en dernière position** : seule, le fichier est lu ; avec « annee » en première colonne, il est refusé.
- **Tableau exporté de R avec ses numéros de ligne** (`write.csv()`, titre vide) : refusé, à raison ; il était lu en 8 × 7.
- **Colonnes et lignes vides** : lignes vides de fin sans effet ; une colonne vide en tête garde son motif antérieur quand la colonne d'années est la suivante.
- **Seuil** : quatre lignes, motif antérieur ; cinq lignes, motif nouveau.
- **Grands entiers** : 10^15 et suivants refusés et cités exactement. À partir de 2^53, le pas de 1 n'est plus représentable et la règle ne joue pas ; sans portée pratique.
- **Ordre des refus** : une cellule non numérique (« 31/12/2017 ») passe avant la règle. Des valeurs infinies ou hors domaine gardent leur motif. Des entiers de -3 à 4, déjà refusés, changent seulement de motif.

**Contrôles qui peuvent échouer** : 12 défauts injectés dans la règle, **12 détectés** par `test_entetes_triangle.R`. Ils portent sur le seuil (4 et 6), le pas, le titre ignoré, `.entete_absent()` retiré, la position, l'alignement des colonnes, la colonne citée, la première colonne seule, les cellules vides, le texte du motif et le retrait de la règle.

**Données de #568, tests non affaiblis** : quatre défauts injectés dans le code de #568 font échouer les mêmes assertions avec les anciennes et les nouvelles données (3, 6, 8 et 2). L'assertion ajoutée échoue quand la règle de #718 est retirée.

**Architecture** : calcul et règle dans `R/engine.R` seul ; aucune dépendance ni source d'aléa ajoutée ; `tests/reference/` intact. Aucun `detail` ni `reference` du registre des tests n'est modifié.

**Non vérifié** : `concordance_doc_moteur.R --strict` (0 écart selon `coder`, non rejoué) ; un vrai classeur Excel, les miens venant de l'écrivain du moteur ; l'interface ; le reste de #718, déjà audité.

## 3. Question pour `actuary`

- **Q-1** : l'assimilation de « V1 » et « X1 » à un titre vide n'était pas dans son avis ; elle vient de `coder`. Je la juge nécessaire pour les classeurs. À confirmer lors de la relecture du motif, qui reste due par une autre consultation (texte dicté).

## 4. Constat hors périmètre

- Le reliquat décrit en m-1 est antérieur au diff : critère **E1** (σ_USP faux possible), preuve au § 1. `actuary` l'a déjà examiné et admis comme limite à documenter. Je ne propose pas de nouvelle correction ; la décision revient au mainteneur.

Scripts et sorties : `/tmp/claude-0/s/743482382977/scratchpad/audit718b_essais/` (`ep.R`, `sig.R`, `mu.py`, `f.py`, `ap.txt`, `avn.txt`, `t718.md`, `repro.log`). Le clone audité n'a pas été modifié.
