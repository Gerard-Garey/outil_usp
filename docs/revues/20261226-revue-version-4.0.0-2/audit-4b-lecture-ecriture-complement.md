*Rédigé par l'agent `audit` (IA, Opus), seconde revue de version 4.0.0, étape 7, consultation 4, relance ciblée, le 26/12/2026. Complète `audit-4.md`, dont il remplace le § 1.2 pour les tests. Code et tests inchangés depuis `bc2c0a61`.*

# Audit de version, lot 4, complément : les tests lus par libellé

**En bref.** Les 4 903 lignes restantes sont lues en entier. **Aucun constat de version nouveau** (pas de N4-6). Huit défauts mineurs de test (m-10 à m-17) : un test échouerait à tort sur un autre processeur, un autre vérifie une autre erreur que celle qu'il annonce, et trois règles peuvent être altérées sans qu'aucun test ne le voie. Aucun ne touche un résultat.

Verdict du lot inchangé : **conforme avec réserves** (N4-1 à N4-5).

## 1. Couverture

| Fichier | Lignes lues en entier |
|---|---|
| `tests/unitaires/test_controles_entree.R` | 3048-6068 |
| `tests/unitaires/test_controles_entree_partie_2.R` | 1-1882 |
| `tests/unitaires/outils_unitaires.R` | 1-330 |
| `R/engine.R`, fonctions visées par la partie 2 | 700-840, 2653-2750, 4447-4530, 6634-6662, 12656-12875, 18133-18190, 18303-18500, 19253-19330 |

Avec `audit-4.md`, les tests du lot sont lus en entier. Restent non couverts Windows, Excel et une machine sans `long double`.

### Épreuve de mutation de la partie 2

Vingt défauts injectés ensemble dans une copie du moteur, puis les trois non détectés rejoués seuls :

- **17 détectés** (30 assertions en échec) : bornes et décompte du domaine numérique, distance de Cook, pertes constantes, B minimal, graine, barème à attribut, second motif de refus de l'ajustement, origine d'un défaut intercepté, annexe exacte, T fourni en réserve 2, priorités de motifs, avertissement de volumes…
- **3 non détectés** (117 assertions sur 117 réussies) : m-11, m-12 et m-13.

### Recherches demandées

| Recherche | Résultat |
|---|---|
| Assertions qui ne peuvent pas échouer | m-10 (branche toujours fausse), m-11, m-14, m-16 |
| Comparaisons vides (`identical(NULL, NULL)`, `all(logical(0))`) | une clause concernée, m-14 ; les listes parcourues sont non vides ou leur longueur est contrôlée |
| Attendus recopiés du code | les textes sont écrits en dur. Quatre attendus appellent le moteur (partie 2, l. 315-334, 1338, 1345, 1383 ; partie 1, l. 3447, 4467), et chacun est doublé par un attendu en dur ailleurs, ou le dit |
| « Sans avertissement » promis par un libellé | le cadre de test étouffe les avertissements, mais chaque libellé concerné les capte lui-même, ou vise un champ du moteur |
| `on.exit()` dans une assertion | s'exécute bien (exécuté : option restaurée) |
| Commentaires faux ou périmés | m-17 |

## 2. Constats de version

Aucun. Les défauts ci-dessous ne changent ni un résultat, ni une décision, ni l'usage de la version. Aucun ne certifie un tableau versé dans `docs/tableaux/`.

## 3. Défauts mineurs

| N° | Emplacement | Défaut et preuve |
|---|---|---|
| m-10 | partie 2, l. 278-279, employé l. 624-632 | `cook_calcule153()` cherche « `repere conventionnel` » ; le moteur écrit « `Repere` » depuis #514 (`23c64411`). La fonction est donc fausse sur toute ligne calculée (exécuté : données de test, `y = 0,5 x`, `y = 0,7 x`). Le test ne passe ici que par l'autre branche. Sur un BLAS qui rend des distances finies, cas SkylakeX que cite le commentaire l. 246-258, il **échouerait à tort** (non reproduit, faute d'OpenBLAS). Correction : la majuscule, plus un témoin sur une ligne saine |
| m-11 | partie 2, l. 841-842 | « reserve2 sans triangle » est appelé sans segment : l'erreur levée est « Fournir soit sigma_standard, soit segment ». Le message « exige un triangle de paiements cumules » (`R/engine.R:18500`) n'est contrôlé nulle part. Les dix clauses de ce test acceptent n'importe quelle erreur. Pour `xt` manquant, c'est le message propre de R, là où le libellé et le `.tex` (l. 5065) annoncent une erreur « explicite ». Correction : ajouter `segment = 1` et le motif attendu |
| m-12 | partie 2, l. 140-149 | Le libellé annonce l'avertissement à « r >= 5 », mais seul un ratio voisin de 50 est essayé. Remplacer `>=` par `>` (`R/engine.R`, `engine_valider_donnees()`) ne fait échouer aucun test. Le moteur est juste (exécuté à 5 exactement) |
| m-13 | partie 2, l. 1620-1731 | `usp_valider_ajustement()` refuse aussi quand `kkt_au_moins_un` est absent ou `NA` (`!isTRUE()`, `R/engine.R:2665`). Aucun test ne l'essaie : l'altération passe |
| m-14 | partie 1, l. 5654-5655 et 5595 | Deux clauses comparent la fonction testée à elle-même (« windows » et « unix ») : elles restent vraies si le contrôle du chemin vide est retiré (exécuté), et le resteraient avec deux `NULL`. La clause l. 5595 ne teste que l'aide du test. Règle couverte l. 5834 |
| m-15 | partie 1, l. 3792-3797 ; l. 4289, 5955, 5996, 6008 | Si le processus fils s'arrête sur une erreur, le test de #588 affiche « [saute] locale indisponible » au lieu d'échouer (exécuté). Quatre blocs sautent sans écrire « [saute] », ligne que cherche la CI ; `ci.yml:482` le dit |
| m-16 | partie 1, l. 4448 et 4497 ; partie 2, l. 107 | Libellés plus larges que le contrôle : « details identiques » ne cherche que l'absence de « non etabli » ; la chaîne « `bareme court) /` » n'existe dans aucun texte du moteur ; « refus avec les autres refus » ne vérifie pas le refus |
| m-17 | partie 2, l. 665-667, 1566, 1645-1649 ; partie 1, l. 3422, 3538, 5389-5401 | Périmés : « trois champs de #305 », quatre suivent ; « x est reaffecte plus haut », faux depuis la coupe du fichier (#561) ; « les quatre cas lognormaux », il y en a cinq avec `premium_interieur` ; « deux chemins » de lecture, un seul depuis #604 ; « six cas », sept depuis #567, et l'aller-retour au bit du trapèze n'est pas testé (exécuté : juste, en CSV et en classeur) |

**Avis** : m-10 à m-13 à corriger dans un lot `tests:`, sans effet sur les références ; m-14 à m-17 au même passage ou à écarter.

## 4. Questions

Aucune nouvelle. Q-1 à Q-4 de `audit-4.md` restent posées.

## 5. Retour

Essais : `/tmp/claude-0/s/343136038069/scratchpad/etape7/4/b/` (`t1.R`, `t2.R`, `mut_p2.txt`, `mut_p2b.txt`). Aucun fichier écrit dans le dépôt pendant cette relance (`git status` vide après chaque essai).
