# #670 : code prêt sur `claude/regeneration-670`, rien commité. Condition 4.1.0 tenue ; visa des σ_USP à demander.

La branche est toujours à `a1607a1`. Je n'ai fait ni commit, ni push, ni changement de `tests/reference/`, `docs/latex/`, des ADR, de `CONTEXT.md` ou de `CLAUDE.md`. J'ai suivi l'ADR 0024 corrigé (`429ff0f`) et vos deux compléments. Je n'ai pas rencontré de point de fond non fixé par l'ADR.

## 1. Fichiers

| Fichier | Contenu |
|---|---|
| `/home/user/outil_usp/R/engine.R` (md5 `5a1f3129…`) | voir ci-dessous |
| `/home/user/outil_usp/app.R` | trois choix sans présélection ; objet déclaré, définitions et exigences lus dans les constantes du moteur ; commentaires ; aucun calcul |
| `/home/user/outil_usp/tests/unitaires/test_perequation.R` | sept assertions #634 modifiées, seconde partie #670 (50 assertions en tout) |
| `/home/user/outil_usp/tests/unitaires/test_application_partie_2.R` | bloc #634 refait pour les trois choix (146 → 152 assertions du processus Shiny) |
| `/home/user/outil_usp/tests/tableau_perequation_entiere.R` (nouveau) | script du tableau de visa |
| `/home/user/outil_usp/docs/tableaux/20261225-issue670-perequation-entiere.md` (nouveau) | sa sortie, `CONTROLES OK` |

**Moteur**
- **Ajoutés** :
  - colonnes `sigma_primes` et `sigma_reserve` de `SYSTEMES_PEREQUATION` ;
  - constantes `DEFINITIONS_ETATS_PEREQUATION`, `EXIGENCES_DONNEES_PEREQUATION`, `FORMAT_AVERTISSEMENT_PEREQUATION` ;
  - fonctions `.engine_etat_perequation()` (seule à connaître les valeurs admises) et `.engine_joindre_avertissements()`.
- **Modifiés** : `LIBELLE_ACTIVITE_PEREQUATION`, `engine_valider_declarations()` (13 éléments), `usp_parametre_standard()`, `.run_engine_mw()`, `run_engine()`, `.engine_trace_sigma()`, `engine_parametre_standard()`, commentaires.
- **Avertissement** : joint à l'assemblage de l'objet abouti seulement, sans toucher la variable `validation`.
- **Hors péréquation** : dans un commentaire sur les barèmes, « (frais medicaux) » seul est complété, parce que le test des formulations proscrites le relevait.

## 2. Tableau de visa

Date 31.12.2026 ; à T = 8, mêmes valeurs au 30.1.2027.

| Méthode | T | 4.0.0 | σ_USP nouveau | c | σ estimé | σ standard | Avec l'annexe XIV | Écart | Relatif |
|---|---|---|---|---|---|---|---|---|---|
| Primes, brutes et nettes | 8 | refus | **0,1018528021** | 0,81 | 0,1194108668 | 0,027 | 0,1062228021 | −0,00437 | −4,1 % |
| Réserve 1 | 8 | refus | **0,1062228021** | 0,81 | 0,1194108668 | 0,05 | 0,1075528021 | −0,00133 | −1,2 % |
| Réserve 2 | 8 | refus | **0,0271778536** | 0,81 | 0,0218245107 | 0,05 | 0,0285078536 | −0,00133 | −4,7 % |
| Primes brutes | 5 | refus | 0,0714720418 | 0,34 | 0,1578001230 | 0,027 | 0,0866520418 | −0,01518 | −17,5 % |
| Primes brutes | 6 | refus | 0,0853457669 | 0,51 | 0,1414034645 | 0,027 | 0,0966157669 | −0,01127 | −11,7 % |
| Primes brutes | 7 | refus | 0,0949240681 | 0,67 | 0,1283792062 | 0,027 | 0,1025140681 | −0,00759 | −7,4 % |
| Réserve 1 | 5 | refus | 0,0866520418 | 0,34 | 0,1578001230 | 0,05 | 0,0912720418 | −0,00462 | −5,1 % |
| Réserve 1 | 6 | refus | 0,0966157669 | 0,51 | 0,1414034645 | 0,05 | 0,1000457669 | −0,00343 | −3,4 % |
| Réserve 1 | 7 | refus | 0,1025140681 | 0,67 | 0,1283792062 | 0,05 | 0,1048240681 | −0,00231 | −2,2 % |

- **Explication** : en XIV-1 déclarée « entièrement », le terme standard du mélange passe de l'annexe XIV à l'acte. L'écart vaut (1 − c) × (acte − annexe), refait à 1e-12 sur les 14 lignes.
- **Grandeurs liées, à T = 8** : verdicts et p-values identiques. Seule change la colonne `estimation` de trois diagnostics lognormaux ; aucune en réserve 2. Les intervalles bootstrap sont translatés de l'écart. La variation affichée passe de +112,4 % à +277,2 % en primes, de +88,7 % à +112,4 % en réserve 1, de −50,0 % à −45,6 % en réserve 2.

**Condition 4.1.0 : tenue sur le code définitif**

| Contrôle | Résultat |
|---|---|
| Objet complet `identical()` à la tête d'avant #670, et `parametre_final` `identical()` à `v4.0.0` (`FALSE` hors XIV-1 et 30.1.2027 compris) | 136 / 136 |
| Objets produits par `v4.0.0`, relus par la trace, les dérogations et `rapport_html()`, tables identiques | 136 / 136 |
| Refus maintenus en XIV-1 (absente, `TRUE`, `"en_partie"` ; σ saisi ou non) | 48 / 48 |
| Éléments rendus par les deux fonctions, identiques et en tête | 384 / 384 |
| Références conformes sans patch | 7 / 7 |
| Cas négatifs détectés | 10 / 10 |

## 3. Batteries (`LC_ALL=C.UTF-8`)

| Commande | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele` (arbre complet) | 5230 assertions, 5230 ok, code 0 |
| `tests/test_reproductibilite.R` | 7 cas conformes, 0 feuille non strictement identique, code 0 |
| `tests/concordance_doc_moteur.R --strict` | 0 écart, code 0 |
| Batterie complète sur l'arbre du seul commit `moteur:` (copie : ancien `app.R`, test d'application intermédiaire) | 5224 / 5224, code 0 ; concordance 0 écart |

**Réserve** : après la batterie complète, j'ai coupé une ligne de commentaire d'`engine.R` et retouché trois mots d'une aide d'`app.R`. `empreinte_sans_commentaires()` est identique avant et après. J'ai relancé sur l'état final le tableau, `test_perequation.R` (50/50), `test_application_partie_2.R` (153/153), la concordance et la reproductibilité, mais pas la batterie complète.

**Mutants du moteur exécutés**
- Sans le `+ 0` et avec un avertissement joint trop tôt : exactement les deux tests visés échouent.
- 0,027 mis en réserve : huit tests échouent.

**Environnement** : j'ai installé par apt `r-cran-shiny` 1.8.0 et `r-cran-plotly` 4.10.4, avec leurs dépendances (dont `openxlsx`). Sans eux, les tests d'application n'exerçaient rien.

## 4. Assertions existantes modifiées

**`test_perequation.R`**

| Assertion #634 | Changement | Décision de l'ADR |
|---|---|---|
| Table | « aucune colonne numérique » → deux colonnes `sigma_*` | point 3 |
| Valeur rendue | onze → treize champs | point 4 |
| `usp_parametre_standard()` | deux → trois derniers champs, `sigma_acte` `NA` pour `FALSE` | point 5 |
| Marque du refus de `TRUE` (énumération, date et `TRUE`, refus par méthode) | « calcul hors du domaine » → « Declaration a preciser (…) » | point 8 |
| Textes des messages | `TRUE` : le paragraphe 5 n'est plus exigé ; le second alinéa et « moyenne pondérée » le sont. Absence : « declarer FALSE, "entierement" ou "en_partie" » | point 8, m-43 |
| Formes refusées | étendue de 7 à 21 valeurs | critère 11 |

**`test_application_partie_2.R`**
- Deux choix → trois.
- « Oui » (`TRUE`, refus) → « Soumise en partie seulement » (refus) et « Entièrement soumise » (calcul).
- Le choix laissé dans le panneau masqué est « entierement » au lieu de « oui ».

## 5. Critères

| N° | État |
|---|---|
| 1, 3, 4, 5, 6, 7 | tenus, testés |
| 2 | tenu : `sigma_primes` portée à 0,030 dans `environment(run_engine)` décale σ_USP de 0,19 × 0,003 |
| 8 | tenu : 640 cas, longueur vérifiée |
| 9 | tenu, par le script de visa |
| 10, 11, 12, 13 | tenus ; T = 10 donne « 0,0000 » ; les deux lignes de réserve des dérogations, « non vérifiées » dans l'ADR, sont confirmées |
| 14 | tenu pour `R/` et `app.R` ; le reste relève de `docwriter` |
| 15 | assertion à 1e-12 faite ; renvoi du `.tex` à faire |
| 16 | tenu dans le code |
| 17 | `.tex`, à faire |
| 18, 19, 20 | tenus ; texte mot pour mot (σ saisi ou non, trois méthodes, deux dates) ; avertissement absent de neuf résultats `ok = FALSE`, dont quatre défauts interceptés |
| 21 | README, non touché |
| 22, 23, 24, 25 | tenus |
| 26 | visa à venir ; découpe vérifiée |
| 27 | tenu sous `testServer()` et sur la page servie ; mesure au navigateur à faire par `app-review` |

## 6. Découpe après visa : elle tient

- **`moteur:`** : `R/engine.R`, `test_perequation.R`, le script, son tableau, **et une version intermédiaire de `test_application_partie_2.R`**. L'ancienne application envoie encore `TRUE`, dont le message change : sans ces trois lignes, la CI serait rouge. Fichier prêt : `/tmp/claude-0/s/598891991756/scratchpad/w670/test_application_partie_2.moteur.R` (à copier avant ce commit, puis reprendre la version finale).
- **`app:`** : `app.R` et la version finale de `test_application_partie_2.R`.
- La skill `verifier-reproductibilite` dit de sortir tous les tests d'interface du commit `moteur:` ; ici, il en faut cette version.

**Messages proposés**
> `moteur: activité entièrement soumise à un système de péréquation calculée avec l'écart-type de l'acte d'exécution en XIV-1 (Refs #670)`
> σ_USP rendu là où l'outil refusait ; tableau : docs/tableaux/20261225-issue670-perequation-entiere.md ; visa : à compléter ; références inchangées, sans patch. Surface d'impact documentaire : § 7 du compte rendu.

> `app: déclaration de péréquation à trois choix, textes lus dans le moteur (Refs #670)`

## 7. Surface d'impact documentaire

**`.tex`** (concordance : 0 écart ; les écarts ci-dessous lui échappent)
- l. 785-791 : table « aucune colonne numérique ».
- l. 794-808 : « onze éléments » ; ajouter `sigma_acte` et `avertissements`.
- l. 1767-1775 : `usp_parametre_standard()`, refus et élément ajouté.
- l. 1776-1782 : lignes nouvelles d'`engine_parametre_standard()`.
- l. 2497.
- l. 2759-2820, à refondre : règle, libellé, messages, lecture, chemin non prudent, « mesuré par `run_engine()` » (m-40), forme des valeurs.
- l. 2945-2952 (hors domaine), 3047-3056, 3074-3076.
- l. 3554-3556 : champ « logiques » → logique ou chaîne, comparaison par `identical()`.
- l. 5106-5112 : application. l. 5173-5176 : contrôle des déclarations. l. 6165. l. 22466-22483 : portée de l'acte. l. 22676-22682.
- À ajouter : les fonctions `.engine_etat_perequation()` et `.engine_joindre_avertissements()`, les trois constantes.
- Tableaux 1 et 2, fiches de tests, décomptes de tests : aucun effet.

**Autres**
- README, l. 94 et 110-114.
- `CONTEXT.md` : note d'état du code.
- `CLAUDE.md` et `.claude/rules/moteur.md` (m-55) : nommer `SYSTEMES_PEREQUATION` et ses valeurs parmi les données réglementaires.
- `docs/suivi-documentation/`.

## 8. Doutes et points à signaler

1. **Place de l'avertissement** : dernier de `validation$avertissements`. L'ADR dit « ajoute » sans fixer le rang.
2. **Message `"en_partie"`** : j'ai suivi « précédé de » à la lettre ; il commence par `(activite_perequation = "en_partie") Activite soumise…`, un peu abrupt dans le bandeau. À `regulatory` ou `app-review`.
3. **Ligne de l'annexe quand σ est saisi à 0,05 en primes** (texte de l'ADR) : elle dit « remplace, non retenu dans le melange », alors que la valeur saisie, égale, est retenue. C'est vrai de la valeur réglementaire, mais peut surprendre. À `actuary`.
4. **Longueur de l'aide** dans le panneau de droite (objet, trois définitions, exigences) : à juger au navigateur.
5. **Précision d'`actuary` sur Q4** (« flux traités comme… ») : elle est dans le texte affiché, et reste à porter au mainteneur, comme le demande l'ADR.
6. **`tests/durees_unitaires.tsv`** : `test_perequation.R` passe d'environ 78 s à 142 s sur cette machine. Je n'ai pas touché la table, écrite par son script.
7. **Tableau de visa** : il vaut pour le md5 du moteur imprimé. Toute retouche d'`engine.R`, même d'un commentaire, demande de relancer le script (environ 5 min).
