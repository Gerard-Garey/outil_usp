# Relecture d'`actuary` : refus d'une colonne en plus (#718, seconde extension, H-2)

> *Rédigé par l'agent actuary (IA), 30/12/2026.* Consultation neuve : je ne suis l'auteur ni du motif, ni de la règle, ni du tableau. Commit relu : `50ff728e`, `R/engine.R` md5 `77ad0b9f…`. Exécutions dans un clone à part ; les deux dépôts sont intacts.

| Question | Verdict |
|---|---|
| 1. Motif et règle | **Acceptés tels quels** |
| 2. Contrepartie plus large | **Acceptable, règle inchangée** ; à dire au mainteneur dans la question du visa |
| 3. Tableau | Chiffres **exacts**, reproduits. **Une phrase fausse à corriger avant le visa** |
| Visa | **Recommandé**, une fois cette phrase corrigée |

## 1. Motif

**Vrai.** L'outil lit un cumul comme observé quand i + j ≤ I. Avec cette convention, seule la première année de développement est remplie sur toutes les lignes, en triangle carré comme en trapèze.

**Remèdes suivis à la lettre** (segment II-1, B = 99, graine 20260831, date de référence 31/12/2026). σ_USP justes : trapèze 0,04757970671 ; triangle carré 0,04977646129.

| Fichier | Colonnes citées | Remède suivi | Résultat |
|---|---|---|---|
| Triangle carré complété, « N, N+1… » | 2 | « N » renommé `j0` | juste |
| Triangle carré complété `j0`… et « Total » | 10 | « Total » retiré | juste |
| Trapèze complété, « N… » et « Total » | 2 et 8 | les deux | juste ; un seul des deux : encore refusé, motif exact |
| « annee » non consécutive et « N, N+1… » | 1 et 2 | « annee » retirée | juste |
| Complété, titres 0 à 4 et « ultime » | 7 | « ultime » renommé `j5` ou `5` | juste |
| Complété, « N » puis 1 à 5 | 2 | « N » renommé `j0` ou `0` | juste |
| « annee » décroissante, lignes à l'envers | 1 | « annee » retirée | refusé ensuite (cellule observée manquante), donc aucun σ_USP faux |

**Mineur, sans correction** : « N, N+1… » avec « Total 2024 ». Seule « N » est citée. Si l'utilisateur la renomme sans rien retirer, il obtient 0,0417, comme avant la règle. C'est la limite « titre avec chiffre », déjà écrite au paragraphe 4 du tableau.

## 2. Contrepartie plus large que l'avis

**Le fait.** La diagonale suivante remplit toujours la deuxième colonne, à la dernière ligne. Avec « N, N+1… », ce fichier est donc toujours refusé, et une seule valeur projetée suffit. L'avis d'origine se contredit : sa règle produit ce refus, mais ses critères d'acceptation (§ 4) annoncent ce fichier lu. Avec `j0`, `j1`…, il est bien lu.

**Pourquoi garder la règle :**
- **L'erreur va dans le sens prudent.** Un fichier juste est refusé avec un remède d'un mot, et le σ_USP est alors le même au bit. Sans la règle, un σ_USP faux est rendu, jusqu'à quatre fois trop bas dans ces essais.
- **Le contenu ne permet pas de trancher.** Une colonne « Primes » placée après `i` et une colonne « N » suivie d'une projection ont la même forme : seul le titre les distingue.
- **Une exception pour le titre « N »** est possible, mais elle ne règle pas « ultime » et ajoute une règle de nom. Le gain ne la justifie pas.

**À dire au mainteneur** : c'est une exception limitée au principe de #491, où des valeurs projetées sont signalées sans refus. Elle ne vaut que pour les titres sans chiffre.

## 3. Tableau

- **Exact** : relancé en entier, il ne diffère de la version commitée que par quatre éléments de provenance (chemin de sortie, HEAD, état de l'arbre, durée). Contrôles OK. Le « quatre fois » est juste (0,2547 / 0,0635 = 4,01).
- **Compréhensible** : oui.
- **Contrepartie** : dite clairement et en gras, avec les sept cas, dont la diagonale suivante.

**Correction demandée (affirmation fausse).** Dans « Ce qui change », la phrase « Les triangles sans colonne en plus sont lus comme avant, avec le même résultat au bit (paragraphe 5) » est fausse. Les sept fichiers du paragraphe 2 n'ont aucune colonne en plus et sont maintenant refusés. La phrase doit dire que cela vaut **hors les fichiers de la contrepartie (paragraphe 2)**.
- À corriger dans `tests/tableau_lecture_fichiers.R`, ligne 933, puis relancer le tableau **avant** le visa, puisqu'un tableau visé entre tel quel.
- Aucun chiffre ni aucune ligne de résultat ne change. Je n'ai pas dicté de phrase.

**Question de visa proposée :**

> Je recommande d'accepter. Une colonne « Total » ou « Primes » à côté d'un triangle qui a plus d'années d'accident que de développement donnait un σ_USP faux, jusqu'à quatre fois trop bas dans nos essais ; ces fichiers sont maintenant refusés. En contrepartie, un triangle juste titré « N, N+1… » est refusé dès qu'une valeur projetée remplit sa deuxième colonne, même pour la seule diagonale suivante. Un triangle complété dont la dernière colonne s'appelle « ultime » l'est aussi. Renommer la colonne citée (« N » en « j0 ») rend exactement le même σ_USP.

## Retour

- **Statut** : `complet`.
- **Résultat** : motif et règle acceptés ; contrepartie acceptable ; tableau exact, sauf une phrase ; visa recommandé après sa correction.
- **Vérifié** :
  - 35 essais, lecture CSV et `run_engine()` : `/tmp/claude-0/s/458166311886/scratchpad/actu-h2-essais.R` ;
  - tableau relancé : `/tmp/claude-0/s/458166311886/scratchpad/actu-h2-tableau.md` et `actu-h2-tab.log` ;
  - `test_entetes_triangle.R` : 114 assertions, 0 échec ;
  - texte du motif identique dans l'avis, le moteur et les tests.
- **Hypothèse** : l'usage des titres « N, N+1… » avec projections est peu fréquent (jugement, non mesuré).
- **Non vérifié** : autres batteries et références (« inchangées » d'après le commit) ; classeurs enregistrés par Excel ; mes essais supplémentaires en classeur (CSV seulement).
- **Informations manquantes** : aucune.
- **Décisions non résolues** (mainteneur) : visa, car des σ_USP rendus deviennent des refus.
- **Critères déclenchés** : changement de résultat ; désaccord avec l'avis d'origine sur un seul point (« diagonale suivante projetée » lue avec « N, N+1… »), tranché par la mesure.
- **Constats hors périmètre** : aucun.
- **Pour la reprise de `docwriter`** : `sec:controles` dit les cellules sous la diagonale « signalées sans refus » (`docs/latex/doc_tests_usp.tex`, vers la ligne 4999, copie de `/home/user/outil_usp`). Ce passage doit renvoyer à la nouvelle exception, et la contrepartie doit citer la diagonale suivante.
- **Prochaine action recommandée** : corriger la phrase, relancer le tableau, puis demander le visa avec le texte ci-dessus.
