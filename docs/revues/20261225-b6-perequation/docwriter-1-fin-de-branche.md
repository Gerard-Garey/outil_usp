> *Compte rendu de `docwriter` (IA), 26/12/2026, versé tel quel.*

**#670, #671 et #672 sont écrites dans l'arbre, sans commit ni push. Tous les contrôles sont verts à chaque étape.** Seuls `docs/latex/doc_tests_usp.tex` et `docs/suivi-documentation/I.md` sont modifiés. Le PDF est intact et HEAD est toujours à `3485132`.

Patchs à appliquer dans cet ordre par `git apply`. J'ai vérifié sur un clone de HEAD que leur application en séquence redonne l'arbre actuel à l'octet près :

| Patch | md5 |
|---|---|
| `/tmp/claude-0/s/471224103984/scratchpad/docw-670.patch` | `a2ea2ada…` |
| `/tmp/claude-0/s/471224103984/scratchpad/docw-671.patch` | `816055ec…` |
| `/tmp/claude-0/s/471224103984/scratchpad/docw-672.patch` | `c7349950…` |

## 1. Passages modifiés (lignes de l'arbre final)

### #670
- **Index**
  - l. 785-792 : `SYSTEMES_PEREQUATION`, « aucune colonne numérique » devient deux colonnes (0,027 et 0,05, article 1er, points a) et b)).
  - l. 793-809 : nouvelles rangées pour les constantes de texte, `.engine_etat_perequation()` et `.engine_joindre_avertissements()`.
  - l. 813-822 : `engine_valider_declarations()`, « onze éléments » devient « treize ».
  - l. 1794-1804 : `usp_parametre_standard()` et `engine_parametre_standard()`.
- **Paragraphe « Activités soumises… » (l. 2803-2917)**, refondu en quatre alinéas :
  - *Texte et lecture retenue* : seconde phrase de l'art. 149, § 5, avec l'art. 110. Réassurance proportionnelle : mots de l'acte, sans trancher. « Lecture retenue par l'outil » suivie de ses trois raisons. La lecture contraire est dite « écartée par l'outil ; le texte ne la dément pas ». Aucune borne de l'art. 149, § 2. σ_USP remplace l'écart-type de l'acte sous réserve de l'accord de l'autorité (art. 104, § 7). Soumise en partie : choix de périmètre de l'outil.
  - *Déclaration* : objet déclaré, trois états, `TRUE`, absence, valeurs refusées.
  - *Exigences de données* : dites « celles de l'outil, non du règlement ».
  - *Effet* : formule, chiffres dits mesurés sur jeux de test, avertissement, renvoi au tableau versé et au test unitaire.
- **Autres passages**
  - l. 2919-2929 : déclarations non vérifiables.
  - l. 2937 : « (frais médicaux) » seul complété.
  - l. 3043-3051 : encadré « Portée ».
  - l. 3115-3118 : paramètre remplacé.
  - l. 3154-3157 : conformité d'un σ saisi.
  - l. 3163-3166 : lignes de la table.
  - l. 3669-3671 : `$metadata`, comparaison par `identical()`.
  - l. 5223-5236 : application, trois choix et résumé du bandeau.
  - l. 5294-5298 et 6287-6289 : tableaux des contrôles.
  - l. 22602-22606 : portée de l'acte.
  - l. 22805-22807 : traçabilité.

**Texte retiré, faux sur le code.** Il est cité intégralement dans `I.md`, sous `sec:segments`. L'essentiel :
- « aucune méthode n'est attribuée à leur paramètre propre ; l'outil les tient hors de son domaine » ;
- « les valeurs de l'acte n'entrant dans aucun calcul » ;
- « déclarée vraie, elle fait refuser le calcul comme hors du domaine » ;
- « une méthode que ni l'article 220 ni l'annexe XVII ne lui attribuent […] ; cette lecture est écartée ».

### #671
- **Index** : l. 1805-1823, dont une rangée `.engine_champ_trace()`.
- **Dérogations** : l. 3138-3145. Champ absent : objet antérieur, relancer le calcul. Champ non recevable : objet altéré.
- **Traçabilité** : l. 22799-22800.
- **Erreur corrigée au passage** : l'index attribuait la lecture de `n_fournies` à `.engine_trace_sigma()`. C'est `.engine_trace_profondeur()`.

### #672
- **m-45** : l. 2803, « les écarts-types des activités soumises, et non cette moyenne, ».
- **m-46** : l. 3050, voie ouverte par la seule interface de programmation. Vérifié : `app.R` transmet toujours un segment.
- **m-58** : `LIBELLE_ACTIVITE_PEREQUATION` ajoutée à l'index (rangée des l. 793 et suivantes).
- **Préambule** : version 5.7, 26 décembre 2026 ; `\dateconsultation` inchangée.

### #685
Aucune modification. H4 (l. 13462, « lecture de l'outil, non du texte ») dit la même chose que `GROUPES`. H1 et H2 sont aussi dites lecture de l'outil au `.tex`.

## 2. Contrôles

| Contrôle | Avant | Après #670 | Après #671 | Après #672 |
|---|---|---|---|---|
| Passes (codes de sortie) | 3 (0, 0, 0) | 3 (0, 0, 0) | 3 (0, 0, 0) | 3 (0, 0, 0) |
| `!` / undefined / Rerun | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| Overfull | 1 | 1 | 1 | 1 |
| Underfull | 1565 | 1587 | 1592 | 1592 |
| Pages | 495 | 497 | 497 | 497 |
| Concordance `--strict` | 0 écart | 0 écart | 0 écart | 0 écart |
| `controle_doc_nd.R --bloquant` | motifs seuls : liste A 0, B 37 | code 0 | code 0 | code 0, liste A 0, B 37 |

- **Compilation** : faite hors de l'arbre, TeX Live 2023/Debian (`pdfTeX-1.40.25`). L'Overfull restant est la `\vbox` de 1,28 pt déjà présente. Les Underfull de plus correspondent aux ajouts, dont les rangées étroites de l'index (non examinés un par un).
- **Table des matières** : identique, pagination neutralisée.
- **Tests** : `test_controle_doc_nd.R` 345/345, `test_concordance_doc_moteur.R` 155/155.
- **Formulations proscrites** : 0 occurrence dans tout le `.tex`. « Hors du domaine » ne sert plus qu'à la date, à la couverture qualifiante et aux domaines numériques.
- **Relecture à l'image** : p. 12, 13, 47, 76 à 79, 81, 89, 119, 120, 469 et 473. Les p. 80, 118 et 137 sont touchées aussi, mais non relues à l'image.

## 3. Chiffres et sources

**Remesurés par `run_engine()`** (B = 99, jeux de `tests/donnees/`, XIV-1, dates du 31.12.2026 et du 30.1.2027). Script : `/tmp/claude-0/s/471224103984/scratchpad/docw-mes.R`.

| Méthode, T = 8 | Entièrement soumise | Annexe XIV | Écart |
|---|---|---|---|
| Primes | 0,1018528021 | 0,1062228021 | −0,00437 |
| Réserve n° 1 | 0,1062228021 | 0,1075528021 | −0,00133 |
| Réserve n° 2 | 0,0271778536 | 0,0285078536 | −0,00133 |

- P-values retenues et verdicts identiques.
- Écarts à T = 5, 6 et 7 retrouvés en primes et en réserve n° 1. La réserve n° 2 n'est mesurée qu'à T = 8 ; le texte le respecte.
- Mesurés aussi : les 13 éléments rendus, les six cas de conformité d'un σ saisi, les refus de forme en XIV-1 et en II-2, les messages d'un objet antérieur ou altéré.
- 0,0081 est un calcul, 0,81 × 0,05 × (1 − 1/1,25). La proportionnalité inverse de σ estimé au volume est vérifiée à 2e-11 près (`docw-m2.R`, même dossier).

**Relus à la source**
- Art. 149 dans la consolidation du 14.11.2024. Pour celle du 30.1.2027, je n'ai comparé que la longueur ; l'identité vient de la lecture de `regulatory`.
- Art. 218 et 220 et annexe XVII : aucune mention de l'art. 149.
- Règlement d'exécution (UE) 2015/2013, même SHA-256 que le relevé de novembre.
- Art. 110 de la directive, consolidation du 17.1.2025.

Aucune référence bibliographique ajoutée ni retirée.

## 4. Surface d'impact
- **Fiches, tableaux 1 et 2, `tab:pmin`, index des tests** : non concernés, aucun test ne change.
- **Décompte déplacé** : « onze » devient « treize ».
- **Annexe « revue de code »** : relue, toujours exacte.
- **Synthèse et vérification empirique** : la péréquation n'y est pas citée.
- **Anomalies rédactionnelles** (art. 149, § 4) : toujours exactes, l'outil ne calcule pas σ′.
- **Contrôle 15** : le `.tex` renvoie à `test_perequation.R` et au tableau versé. `hres.R` est cité dans `I.md`, les conventions excluant `docs/revues/` du `.tex`.

## 5. Points laissés
- p. 119 : titre « Méthodes lognormales » suivi d'une demi-page blanche. Défaut de mise en page déjà présent avant (p. 117). Critère ADR 0018 : aucun.
- Aucune issue proposée, aucun écart du code relevé.

## 6. Questions

**Pour `regulatory`**
1. Les trois raisons de la lecture (l. 2828-2833) conviennent-elles ? La deuxième dit que l'art. 218, § 1, c), « rend remplaçables » les écarts-types du segment dont ceux de l'acte prennent la place dans le calcul de l'art. 148.
2. « Demande que l'écart-type de l'acte repose sur des montants de sinistres et de provisions qui comprennent les effets du système » résume-t-il bien l'art. 149, § 2, b) et c) ?
3. J'ai ajouté à la bibliographie que l'acte « ne dit rien des paramètres propres à l'entreprise ». Je l'ai vérifié sur le texte entier, mais la phrase n'est pas de vous : accord ?

**Pour `actuary`**
1. L'exemple « volumes tous accrus de 25 % → −0,0081 à T = 8 » est limité aux primes et à la réserve n° 1, et présenté comme un calcul. Accord ?
2. « À défaut, la profondeur T est à réduire, sans descendre sous cinq années » : accord ?
