# Revue finale complète de C2-3 (PR #743 ; #717 à #721, mineurs 4 m-1 et 4 m-5 de #736)

> *Rédigé par l'agent audit (IA), 29/12/2026.* Objet : `git diff main...HEAD` en entier, tête `0cd48e31` du clone `revue-audit`, `R/engine.R` md5 `9856af1a5ff78912da4859c8cf736a16`. R 4.3.3, Linux, `LC_ALL=C.UTF-8`. Le clone est intact en fin de revue (`git status` vide).

## Verdict : conforme avec réserves

- **Sur le diff : aucun constat bloquant ni majeur**, cinq mineurs. Rien n'y impose une reprise.
- **Hors diff : un défaut majeur antérieur, H-2, à trancher par le mainteneur.** Une colonne « Total » dans un trapèze donne un σ_USP faux.
- **H-1 (relevé de `docwriter`) : mineur.**
- **Correction du motif de la colonne d'années** (`520a65f2..6a727fff`), non encore vue par `audit` : conforme.

## 1. Bilan des batteries

| Commande | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele` | code 0 ; 5 977 assertions, 5 976 ok, 0 échec, 1 échec attendu ; 998 s |
| `tests/test_reproductibilite.R` | code 0 ; 7 cas, 0 feuille non strictement identique, écart maximal 0 |
| `tests/concordance_doc_moteur.R --strict` | code 0 ; 0 écart |
| `tests/tableau_lecture_fichiers.R`, cinq sections, au moteur final | cinq fois `CONTROLES OK`, code 0 |
| `pdflatex`, trois passes, copie hors dépôt | code 0, 504 pages, aucune référence indéfinie |

- **Tableaux rejoués** : aucune ligne de résultat ne diffère des tableaux visés. Seuls changent la provenance, les durées et, pour #717, cinq libellés de contrôle du script.
- **Non exécuté ici** : 10 essais au moins se disent sautés, faute des paquets `zip` et `openxlsx`.

## 2. Constat hors diff à trancher

### H-2, majeur, antérieur à la branche. Critère de tri proposé : E1

**Emplacement** : `R/engine.R`, `engine_lire_triangle()`. Toute colonne autre que `i` est prise pour une année de développement.

**Scénario** : le trapèze du dépôt (8 × 6), en-têtes justes, avec une dernière colonne en plus. Elle est lue comme l'année de développement 6 (triangle 8 × 7).

| Colonne ajoutée | σ_USP rendu | σ_USP juste |
|---|---|---|
| « Total » (somme de la ligne), CSV et classeur | 0,041706641 | 0,04757970671 |
| « Primes » (montants inventés) | 0,04404755561 | 0,04757970671 |
| « Ultime » (dernier cumul × 1,02) | 0,04735516984 | 0,04757970671 |
| en-tête vide, dernier cumul répété | 0,04769571094 | 0,04757970671 |

- **Mesure** : scripts `t/c.R`, `t/d.R`, `t/e.R`, B = 99. σ_USP identique avec le moteur de `main`.
- **Seul signal** : l'avertissement des cellules sous la diagonale. Il parle de « valeurs projetées » et dit ces cellules non lues par le calcul, alors que les deux premières de la colonne le sont.
- **Portée** : trapèzes seulement. Un triangle carré avec une colonne de plus est refusé par D(2)(e).
- **Pourquoi majeur** : même nature, même effet et même signal que la colonne « annee », classée majeure (`audit-2`, H-1) et ajoutée au périmètre de #718. « Total » abaisse σ_USP d'environ 12 %.
- **À qui de trancher** : au mainteneur, sur avis d'`actuary`, car un σ_USP rendu deviendrait un refus. Trois voies :
  1. une règle dans cette branche, avec tableau et visa : par exemple refuser une colonne à en-tête sans chiffre quand les autres en-têtes en portent ;
  2. une issue ;
  3. une limite écrite dans `sec:controles` et dans l'aide de l'import. La liste des limites du `.tex` ne cite pas ce cas.

## 3. H-1 (relevé par `docwriter`) : mineur

**Emplacement** : `R/engine.R`, `.xlsx_fichier_feuille()`, ligne `if (!length(l)) next`.

**Mesure** : classeur forgé, « Donnees » (juste) puis « Ancien » (904,2), première relation rompue. σ_USP rendu 0,4756915273 au lieu de 0,1114524114. Résultat identique avant la branche.

| Lecteur | Classeur à relation rompue |
|---|---|
| Outil | lit « Ancien » |
| LibreOffice 24.2 | première feuille vide |
| openpyxl 3.1.5 | refuse (`KeyError`) |
| Excel | non essayé |

- **Gravité** : le fichier n'est pas un classeur valide, et aucun écrivain essayé ne le produit. Depuis #720, l'import affiche `feuille "Ancien"`.
- **Critère ADR 0018** : aucun, à mon sens, car E1 se juge sur une entrée admissible. Un lecteur strict pourrait invoquer E1. Un refus serait cohérent avec le contrat fermé.
- **Même effet** si l'attribut `Type` est écrit `/Worksheet`.

## 4. Mineurs sur le diff (une ligne chacun)

- **m-1**, `README.md:184` : « une archive illisible […] lève une erreur ordinaire » est faux depuis #719. Une archive tronquée lève `usp_refus_lecture` (mesuré). Critère E5 ; le `.tex` et `CONTEXT.md` sont justes. Remplacer par « un fichier qui n'est pas une archive ZIP » si un commit de documentation passe encore.
- **m-2**, `doc_tests_usp.tex`, « Désignation de la feuille lue » : la feuille masquée y vient avant le contrôle de `Target`, que le code fait en premier (mesuré : le motif de `Target` sort). Les deux refusent.
- **m-3**, `app.R`, `charger_ln()` et `charger_mw()` : un classeur de plusieurs feuilles chargé au démarrage ne nomme pas la feuille lue (lecture du code). Le `.tex` ne le promet que pour l'import.
- **m-4**, `engine_lire_csv()` : un CSV coupé dans sa dernière valeur (`88.96` devenu `88.`) est lu sans message, σ_USP 0,111127484 au lieu de 0,1114524114. Indécidable sur la forme, antérieur, limite non écrite.
- **m-5**, corps de la PR : la ligne « #720, #721 : à faire » et « relecture en place due » sont périmées ; à mettre à jour avec le handoff.

## 5. Correction du motif de la colonne d'années

- **Diff** : seuls changent le texte, un commentaire, un test et la ligne du tableau. La règle est inchangée.
- **Code conforme** : trapèze « annee », « Année », « N » ou sans titre, 2017 à 2024 : refusé (0,05890347502 avant). Sous `i`, ` i ` ou `I` : 0,04757970671.
- **Triangle carré transposé titré « dev »** : refusé, et le motif donne les deux remèdes.
- **Le test peut échouer** : une espace ajoutée au motif fait tomber 19 assertions, un seuil porté de 5 à 9 lignes en fait tomber 20.

## 6. Interaction entre les cinq issues

- **Ordre des contrôles** : archive (répertoire, puis partie en double, puis CRC-32), désignation de la feuille, feuille masquée, CRC-32 de la feuille, contenu, puis en-têtes, cellules et colonne d'années. Vérifié sur des fichiers cumulant deux ou trois défauts ; aucun masquage ne fait rendre une valeur fausse.
- **#717 renvoie à #721, et cela marche** : un CSV à note de deux lignes (LF et CRLF) est refusé. Converti par LibreOffice en `.xlsx`, il est lu, σ_USP 0,1114524114. Avant la branche, ce classeur était refusé.
- **#720, #721 et #718 ensemble** (feuille masquée, note dans une autre feuille, colonne « annee ») :
  - refus de la feuille masquée ;
  - une fois celle-ci retirée, refus de la colonne d'années ;
  - une fois l'en-tête `i` posé, 0,04757970671.
- **Aucun couple de motifs ne se renvoie l'un à l'autre en boucle.**
- **En-têtes numériques suivis d'un saut de ligne** : la règle de pas s'applique, admis comme refusés.

## 7. Autres épreuves

| Épreuve | Résultat |
|---|---|
| 30 000 CSV au hasard contre un analyseur indépendant | 14 571 acceptés, 2 différences (ligne finale `""` sans fin de ligne, sans effet), aucun avertissement |
| 3 000 altérations d'un bit d'un classeur LibreOffice | 1 730 lectures justes, 1 236 refus motivés, 34 erreurs ordinaires, **0 lecture fausse** |
| 1 071 troncatures du même classeur | toutes refusées |
| Moteur de `main` contre moteur final, 13 jeux (δ̂ intérieur, δ̂ au bord, volumes constants, pertes constantes, T = 5, valeur nulle ou négative, six perturbations), CSV et classeur, primes et réserve n° 1 | 52 comparaisons `identical()` (hors horodatage et durée) ; CSV et classeur identiques entre eux |
| Trois triangles du dépôt, réserve n° 2, CSV | `identical()` |
| 12 défauts injectés au moteur final | **12 détectés** ; témoin sans effet : vert |
| Chiffres du `.tex` et du suivi remesurés (0,0888 ; 0,2374 ; 0,0517 ; 0,0589 ; 0,0743 ; 0,0498 ; 0,4757 ; 0,1115) | tous exacts |
| Commits entrés contre commits visés (`R/`, `app.R`, `tests/`, tableaux) | identiques (#717 non comparé à ses commits visés, mais md5 du moteur égal à celui du tableau) |
| Commits intermédiaires `1975011d`, `47d6d577`, `0aebc9ec`, six fichiers de tests | 1 192, 1 194 et 1 201 assertions, 0 échec |

- **Architecture** : tout le calcul est dans `R/engine.R`, en R de base et `utils`. `app.R` ne fait que joindre le nom de la feuille au statut.
- **Reproductibilité** : aucune source d'aléa ajoutée, `tests/reference/` intact. Aucun résultat d'optimiseur ou de bootstrap n'entre dans un motif.
- **Code, tests, `.tex`, `CONTEXT.md`, ADR 0020** : cohérents, hors m-1 et m-2.
- **Mots-clés de fermeture** : aucun suivi d'un numéro dans les messages de commit.

**Non vérifié** : Excel (aucun fichier disponible), Windows, rendu au navigateur (`app-review`).

## 8. Questions pour `actuary`

- Le diff ne modifie aucun `detail` ni aucune `reference` du registre des tests.
- **Q-1 (H-2)** : faut-il refuser, dans un triangle, une colonne à en-tête sans chiffre quand les autres en-têtes en portent, et avec quel motif ?

Scripts et journaux : `/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais` (`t/a.R`, `b.R`, `c.R`, `d.R`, `e.R`, `reg.R`, `fuzz.R`, `gen.py`, `mut.sh` ; `unit.log`, `repro.log`, `conc.log`, `tab717.md` à `tab721.md`).
