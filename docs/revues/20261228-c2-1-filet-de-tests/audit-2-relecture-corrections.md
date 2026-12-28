# Relecture des corrections de la revue finale, C2-1 (PR #739)

> *Rédigé par `audit` (IA).* Diff relu : `bd6136f2..6bde0c11`, tête `6bde0c1178bb45c0866d732a3037ff0ed8e3bb97`. Un commit, sept fichiers de `tests/unitaires/`, +65 / −24. Relecture du 28/12/2026 dans un clone complet, hors du dépôt.

## Verdict : conforme avec une réserve mineure

- **C-1 à C-5 sont soldés.**
- **Un mineur nouveau, N-1** : la liste ajoutée en en-tête de `test_concordance_doc_moteur.R` est juste, mais incomplète. Il n'empêche pas la sortie du brouillon.
- **Aucun résultat ne change** : `R/`, `app.R`, `docs/`, `tests/reference/`, `DESCRIPTION` et `.github/` sont inchangés.

## 1. Constats de la revue finale

| Constat | Soldé | Preuve |
|---|---|---|
| **C-1** (majeur), `annexe` non contrôlée vers trois fonctions | oui | chaque mutant, seul, fait échouer sa propre assertion ; les listes d'avertissements vides sont refusées ; la valeur change bien le résultat |
| **C-2**, couverture annoncée de la concordance | oui, voir N-1 | l'en-tête nomme les six catégories comptées au BILAN et les six additions sans cas négatif ; ces dernières correspondent aux l. 2237, 2278, 2285, 2290, 2350 et 2359 |
| **C-3**, gardes d'`echec_attendu()` et de `proche()` | oui | sept mutants sur sept détectés |
| **C-4**, « attendu en CI » | oui | recherche dans `tests/` : aucune occurrence restante |
| **C-5**, « six références » dans `test_rapport_html.R` | oui | `reserve2_trapeze` est dans les deux listes et y est réellement lu : deux des quatre cellules repliées viennent de lui |

## 2. Mutants, chacun seul

| Mutant | Résultat | Assertion en échec |
|---|---|---|
| `annexe` vers `usp_controle_donnees()` | code 1 | « annexe : reserve1, controles de qualite » |
| `annexe` vers `engine_valider_serie_retenue()` | code 1 | « annexe : reserve1, avertissements de la serie » |
| `annexe` vers `mw_valider_triangle()` | code 1 | « annexe : reserve2, avertissements du triangle » |
| `echec_attendu()` : garde retirée | code 1 | « #736 echec_attendu() » |
| `echec_attendu()` : erreur R admise | code 1 | la même |
| `echec_attendu()` : `NA` et `NULL` admis | code 1 | la même |
| `proche()` : garde retirée | code 1 | « #736 proche() » |
| `proche()` : premier vecteur seul contrôlé | code 1 | la même |
| `proche()` : second vecteur seul contrôlé | code 1 | la même |
| `proche()` : `&&` au lieu de `\|\|` | code 1 | la même |

Le test d'`echec_attendu()` emploie une copie de la fonction. Le bilan du fichier n'est pas faussé : 131 assertions, 130 ok, un échec attendu, celui de #735.

## 3. Constat nouveau

### N-1 — En-tête de la concordance : la liste des ajouts sans cas négatif est incomplète
**Mineur.** ADR 0018 : aucun critère.

- **Emplacement** : `tests/unitaires/test_concordance_doc_moteur.R:41-44` (« Sans cas negatif sur leur ajout au decompte : … »).
- **Fait** : cinq ajouts manquent à la liste. Ils partagent une ligne de décompte avec un ajout qui, lui, est contrôlé. Ma mutation ligne à ligne de la revue finale ne pouvait donc pas les voir.
- **Preuve** : chaque terme retiré seul de `tests/concordance_doc_moteur.R`, 159 assertions sur 159, code 0.

| Terme retiré | Ligne | Catégorie absente de la liste |
|---|---|---|
| `nrow(ex$perimees)` | 2188 | exemption de nom de fonction périmée |
| `nrow(cc6$ex_const$perimees)` | 2436 | exemption de constante périmée |
| `nrow(cc6$ex_champs$perimees)` | 2437 | exemption de champ périmée |
| `nrow(cc6$non_classes)` | 2437 | identifiant en majuscules non classé |
| `nrow(cc6$perimees_listes)` | 2437 | entrée périmée d'une liste fermée |

- **Correction proposée** : ajouter à la phrase « exemption périmée de nom, de constante ou de champ, identifiant en majuscules non classé, entrée périmée d'une liste fermée ». À défaut, écrire « notamment ».

## 4. Exactitude des autres textes

Relus ligne à ligne, exacts :
- les nouveaux commentaires sur la CI, qui installe `plotly` (#391) ;
- « sept références », conforme aux deux listes et au dossier `tests/reference/` ;
- le commentaire de l'appel 3 : la ligne et l'avertissement de crédibilité lisent bien le barème du segment de l'annexe ;
- « n'est vu que par le code 1 de `--strict` » pour un nom, une clé MC, une constante ou un champ : conforme aux mutations de la revue finale.

## 5. Sorties

| Vérification | Résultat |
|---|---|
| Sept fichiers modifiés, plus `test_juger_batterie_windows.R`, `LC_ALL=C.UTF-8` | 1 064 assertions, 1 063 ok, 0 échec, 1 échec attendu, code 0 |
| dont `test_transmission_arguments.R` | 83 assertions, OK |
| dont `test_defauts_connus.R` | 131 assertions, OK |
| dont `test_rapport_html.R` | 333 assertions, OK |
| dont `test_concordance_doc_moteur.R` | 159 assertions, OK |
| `R/engine.R` | md5 `1cf8d7af89edaeca9d6810890488e8f4`, inchangé |
| CI de `6bde0c11`, lue par `gh api` | tous les contrôles exécutés en `success` ; « Écarts aux références » et « PDF versionné » sautés |

## 6. Ce qui n'est pas vérifié

- Les batteries complètes n'ont pas été relancées en session, selon la consigne. La CI les couvre.
- Les messages « [saute] plotly absent » n'ont pas été vus imprimés, `plotly` étant installé en session.
- Rien n'a été exécuté sous Windows.

**Questions pour `actuary`** : aucune.
