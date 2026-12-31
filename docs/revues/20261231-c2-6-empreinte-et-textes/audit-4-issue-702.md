# Audit léger #702 (arbre `/tmp/claude-0/s/524208687384/scratchpad/wt-702`, tête 5bdf406c)

**Conclusion : conforme. Aucun constat bloquant ni majeur, aucune question de fond pour `actuary`.**

Périmètre :
- diff de `tests/tableau_perequation_entiere.R`, plus `tests/unitaires/test_fraicheur_preuves.R` ;
- les appelés `nettoyer()`, `comparer_objets()`, `verifier()` et le lanceur ;
- le relevé `piece2.md`.

Le script complet n'a pas été relancé. Batteries complètes, reproductibilité et concordance non lancées. Un seul processus de calcul.

Point d'ordre, qui n'est pas un défaut :
- **Test rouge aujourd'hui** : il l'est tant que la seule pièce versée est celle du 25/12/2026. Obtenu : « md5 perime : R/engine.R ; md5 perime : R/display_helpers.R », code 1.
- **`piece2.md` ne vaut que pour cet arbre** : moteur `e2b23f07…`, `display_helpers.R` `e4c1f950…`. #732 est encore ouverte et change le moteur. Il faut donc relancer le tableau après #732 et verser la pièce dans le même commit que le test. Sinon la CI est rouge dès le commit de #732, ou la pièce est périmée à la naissance.

## Vérifications exécutées

Script : `/tmp/claude-0/s/524208687384/scratchpad/audit-702/essai.R`. Il évalue les fonctions du script réel jusqu'à la section « Execution en parallele », puis appelle le vrai `juger_inchange()` avec les trois moteurs. Seule la mise en forme des écarts est neutralisée, pour la vitesse. Trois cas au 31.12.2026 : primes brutes XIV-1 ; réserve 1 II-1 déclarée TRUE ; réserve 2 XIV-1.

| Point éprouvé | Résultat |
|---|---|
| Témoins (poses par substitution) | aucun motif ; 9/1/2/0 en lognormal, 0/0/0/1 en Merz-Wüthrich, conformes au relevé (× 102 et × 34 = 918, 102, 204, 34) |
| Lignes `tests` et `controles` : chaque champ non vide altéré, renommé, puis retiré (`famille`, `loi`, `detail`, verdict et p-values compris) | 4554 + 4554 + 2034 altérations, **0 non vue** |
| Feuilles tirées dans tout l'objet, nombres décalés de 4 epsilons | 1499 / 1811, 1499 / 1810, 915 / 916 ; non vues : `duree_sec` et `version_R` seulement, exclusions annoncées |
| Structure : élément ajouté, ordre inversé, classe ajoutée, lignes inversées et champ retiré | toutes vues dans les trois cas |
| Ancien texte laissé dans le nouveau résultat, pour chaque substitution et chaque ligne | toujours signalé |
| Autre cellule nommée, (1, 2) au lieu de (0, 2) | signalée |
| Cellule (i, j) : code et exécution | recalculée par `lm()` et `rstudent()` sur `OT$.tri`, sans appel au moteur ; **12 triangles perturbés sur 12 concordent avec la cellule nommée par le moteur**, sur 10 cellules différentes |
| `parametre_final` | comparé par `identical()` entre `r_v400` et `r_apres`, objets bruts, avant toute substitution (lecture ; cas négatif présent dans le relevé) |
| `juger_liste()` | champ `verdict` refusé, `NA` refusé, champ absent : erreur R, jamais un vert |

Test de fraîcheur, exécuté sur la copie :

| Situation | Résultat |
|---|---|
| Pièce à jour, sous `C.UTF-8` et sous `C` | 8 / 8 |
| Commentaire ajouté à `engine.R` | rouge |
| Deux pièces le même jour | rouge |
| Pièce plus récente mais périmée | rouge |
| Relevé fini par CONTROLES ECHEC | rouge |
| Aucune pièce | rouge |
| `.git` retiré | le test s'exécute normalement et ne lit aucun historique |

- **Pas de vert à vide** : zéro pièce, un md5 absent, malformé ou en double sont des motifs d'échec. Chaque motif a son cas négatif exécuté.
- **Choix de la pièce** : celle du 25/12/2026 ne peut plus servir dès qu'une pièce plus récente existe, et seule, elle est rouge. Une pièce au nom mal formé est ignorée, donc le test reste rouge. Une date future ne peut pas donner un faux vert, puisque les md5 sont comparés.
- **Fins de ligne** : `eol=lf` est imposé dans `.gitattributes`, donc le md5 est le même sous Windows.
- **Lanceur** : le nouveau fichier est ramassé par `list.files()`. Absent de `durees_unitaires.tsv`, il prend 60 s par défaut, comme huit autres fichiers.
- **Critères de l'issue** : md5 des deux fichiers contrôlés, cas négatif exécuté. « Tableau relancé » reste dû après #732. ADR 0024 : condition tenue sur les 136 cas du relevé, lu et non rejoué.

## Mineurs (une ligne chacun, sans reprise exigée)

1. `tests/tableau_perequation_entiere.R`, partie 3 du relevé : « Textes changés depuis le moteur d'avant #670 … Liste fermée » n'est vrai que **dans les cas comparés**. `git diff e6381bc -- R/engine.R` montre d'autres textes changés que ces cas n'exercent pas (Mann-Kendall au-delà de la loi exacte, LR à la borne, D'Agostino, équivalence). Ajouter « dans les résultats comparés » si le script est touché avant la relance.
2. Même paragraphe : « Aucun nombre n'y entre », alors que les textes affichés contiennent 22, 3 et (0, 2). « Aucun nombre n'y change, hors la cellule recalculée » serait exact.
3. `nombres()` ignore le signe, l'ordre et le signe de l'exposant : « 0.5 → -0.5 », « 1 sur 2 → 2 sur 1 » et « 1e-05 → 1e+05 » passent `juger_liste()`. Sans effet sur les quatre substitutions actuelles, et `identical()` exige de toute façon que le nouveau moteur porte ce texte.
4. L'en-tête du script dit que les relevés antérieurs « ne se modifient pas », le message du test dit de remplacer la pièce du même jour par `--remplacer`. Préciser « d'un jour antérieur ».

Aucun `detail` ni `reference` du registre des tests n'est modifié par ce diff. Surface documentaire : `docs/latex/doc_tests_usp.tex`, ligne 2970, cite la pièce du 25/12/2026 pour des valeurs que le nouveau relevé retrouve. L'affirmation reste vraie ; `docwriter` peut citer la nouvelle pièce en fin de branche.

Rien n'a été écrit hors de `/tmp/claude-0/s/524208687384/scratchpad/audit-702/`.
