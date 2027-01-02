> *Rédigé par l'agent architect (IA), fiche `architect-approfondi`, le 31/12/2026. Dépôt lu à `c58583b4`, `R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4` (identique sur `origin/main` `f6c08ce5`). Aucun fichier du dépôt modifié.*

# Avis sur #749 : place et forme du refus des lignes et colonnes masquées

## Décision proposée
1. **Lignes masquées : à l'admission.** Règle nouvelle R13, la dernière de `.xlsx_admettre()`, par erreur `usp_refus_lecture`.
2. **Colonnes masquées : le lecteur les transmet, l'interprétation refuse.** Le tableau porte un attribut `colonnes_masquees`. `engine_lire_donnees_csv()` et `engine_lire_triangle()` rendent `ok = FALSE` avec un motif.
3. **`zeroHeight` : à retirer de la règle proposée.** Le refuser rejetterait à tort des classeurs dont toutes les données sont visibles (§ 1). À transmettre tout de suite à la consultation d'`actuary` en cours.

Critère de partage : le lecteur refuse ce qui ne dépend pas de l'objet lu, l'interprétation ce qui en dépend. Toute ligne à valeur devient une année, dans une série comme dans un triangle. Une colonne n'est lue que selon son en-tête et l'objet, que le lecteur ne connaît pas. L'argument `objet` d'`engine_lire_xlsx()` a déjà été écarté (ADR 0020, « Conséquences », #594).

## 1. Lignes, `zeroHeight`, formes de l'attribut
**Place.** Après R12 (`R/engine.R:12772`), par une fonction `.xlsx_controler_masquage(xml, cc)`. En dernier, elle ne voit que des classeurs admis jusque-là : tout fichier déjà refusé garde son motif, et R3 a déjà contrôlé la forme des `<row>`.

**Rattachement.** Chercher la dernière `<row>` ouvrante avant chaque cellule à valeur (`findInterval` sur `cc$deb`). Citer la ligne d'après la référence de la **cellule** : `<row r>` n'est contrôlé par aucune règle (`R/engine.R`, commentaire de R6b).

**Coût.** Un second découpage `.xlsx_jetons()` prend 0,13 s sur 9,7 s pour 50 000 cellules. Ne pas changer le retour de `.xlsx_controler_structure()` ni de `.xlsx_cellules()`.

**`zeroHeight`.** Cet attribut masque les lignes que le fichier n'écrit pas. Une ligne qui porte une cellule est toujours écrite, donc visible sauf `hidden` explicite.
- *Mesuré, LibreOffice 24.2.7.2* : un classeur de 11 lignes avec `zeroHeight="1"` s'ouvre avec ces 11 lignes visibles, les autres masquées. Réenregistré, il porte `zeroHeight="true"` et `hidden="false"` sur chaque ligne lue.
- La ligne « zeroHeight » du tableau de `m7.R` (`actuary-3b`, § 2, point 2) est donc une lecture juste, non un défaut.
- Masquer les lignes inutilisées sous un tableau est un geste de présentation courant (*jugement*). Un cas de test doit garantir que ce classeur reste lu.

**Autres mesures, pour la spécification d'`actuary`**

| Forme | Mesure (LibreOffice) | Conséquence |
|---|---|---|
| `hidden="false"` | écrit sur **toutes** les lignes et colonnes visibles | admettre `0`, `1`, `true`, `false`, sinon tout classeur LibreOffice est refusé |
| lignes d'une feuille filtrée | `hidden="true"` | la règle couvre le filtre |
| `ht="0"` ou `width="0"` sans `hidden` | ligne ou colonne **affichée** | aucun écrivain connu ; à trancher par `actuary` (refus ou limite), sans effet sur l'architecture |
| `collapsed="1"` sur la ligne suivante, sans `hidden` | ligne masquée | non couverte : limite à dire |
| `<col min="5" max="16384" hidden="1">` | colonnes vides masquées | sans effet ; ne jamais développer `min:max` |
| CSV exporté de la feuille filtrée (ligne de commande) | contient les lignes masquées | confirme l'hypothèse d'`actuary-3b` et la limite à écrire |

**Attribut répété, préfixé ou de valeur imprévue.** Refus de forme à l'admission, pour les `<row>` à valeur et pour les `<col>` qui couvrent une valeur. `min` ou `max` illisible : refus.

**Piège.** Ne pas chercher `col` par nom local dans toute la partie : une feuille à contrôles de formulaire peut porter `<xdr:col>` et `<xdr:row>` après `</sheetData>` (*connaissance du format, non mesuré*). Lire les `<col>` non préfixés ; refuser un `cols` ou un `col` préfixé seulement avant `<sheetData>`. Les autres attributs préfixés d'une `<row>` (`x14ac:dyDescent`) restent sans effet.

## 2. Colonnes : comparaison

| | **A. Attribut + refus à l'interprétation (retenue)** | B. Refus à l'admission de toute colonne masquée à valeur |
|---|---|---|
| Règle tranchée | respectée : critère de #749, « colonne masquée non lue ou vide : sans effet » | **contredite** : à resoumettre au mainteneur |
| Refus à tort | aucun identifié | série avec une colonne de notes ou de calculs masquée |
| Coût | 1 attribut, 2 points d'appel, 1 fonction de motif commune | 1 fonction |
| Contrat touché | retour d'`engine_lire_xlsx()` : un attribut, seulement si une colonne masquée porte une valeur | aucun |
| Appelant qui ignore l'attribut | possible en appel direct | impossible |

**Risque d'A, mesuré.**
- L'attribut survit à `names<-`, `$<-` et `df[i, ]`. Il est perdu par toute sélection de colonnes, `subset()`, `cbind()`, `transform()` et `as.matrix()`.
- L'application n'est pas exposée : ses trois chemins passent le tableau tel quel (`app.R:377`, `406`, `1648` et `1680`).
- Reste l'usage sans Shiny qui extrait `df$xt` ou choisit des colonnes avant l'interprétation. Ce risque s'écrit au README et à l'en-tête d'`engine_lire_xlsx()`.
- **Dans le moteur** : lire l'attribut à la **première ligne** des deux fonctions, avant toute conversion ou sélection.

**Forme de l'attribut.** Vecteur d'entiers : positions des colonnes masquées qui portent une cellule à valeur. La matrice part toujours de la colonne A (`engine_lire_xlsx()`), donc position dans le tableau = colonne de la feuille. Attribut **absent** s'il n'y en a pas : les tableaux sans masquage restent `identical()`.

**Colonnes lues**
- *Séries* : `t`, `xt`, `yt`, positions prises sur le tableau reçu. Contrôle après `.retirer_lignes_colonnes_vides()` et la garde « Fichier vide », avant `.en_numerique()`.
- *Triangle* : `lv$gardees`, colonne `i` comprise. Contrôle au même endroit, avant `.motifs_colonne_i()` : une colonne « Total » masquée est alors dite masquée, non « en plus ».
- Les deux appellent une seule fonction, `.motif_colonnes_masquees(masquees, lues)`, qui cite les lettres (`.col_lettre()` existe, `R/engine.R:9751`).

Écartée aussi : déduire les colonnes lues des en-têtes à l'admission. Cela dupliquerait dans le lecteur les règles de désignation (`.entete_designe()`, BOM, Latin-1).

## 3. Forme du retour, objet, #702, ADR
- **Lignes** : erreur `usp_refus_lecture`, comme la feuille masquée (`TEXTE_REFUS_FEUILLE_MASQUEE`, `R/engine.R:11193`).
- **Colonnes** : `ok = FALSE` et `erreurs`, sans erreur levée. C'est le contrat de ces deux fonctions, tenu pour tous leurs refus. L'utilisateur voit la même forme de message (`texte_refus_import()`, `app.R:290`) ; **`app.R` n'est pas à modifier**.
- **`usp_engine`** : inchangé, `run_engine()` ne voit pas le fichier. Aucune référence à régénérer ; aucun champ nouveau.
- **#702** : seul le md5 de `R/engine.R` périme le relevé. À relancer dans le même commit, avec `CONTROLES OK` et une liste `SUBSTITUTIONS` inchangée ; tout autre écart serait un défaut.
  - Un relevé daté du 31/12 existe déjà (`20261231-issue702-…`) et deux pièces à la même date font échouer le test. Dater la nouvelle du 01/01/2027 (UTC) ou après ; ne pas écraser l'ancienne, que citent l'ADR 0024 et la feuille de route.
  - Tout autre commit de la branche qui touche `R/engine.R` ou `R/display_helpers.R` exigera aussi un relevé. Si #755 touche ce second fichier, la placer avant #749.
- **Numéro 4.1.0** : tranché par CV-4, « refus de CV-1 compris ». Rien à rouvrir.
- **Annotation de l'ADR 0020**, à faire au commit du code :
  1. la décision (un seul lecteur) ne change pas ;
  2. R13, lignes masquées à valeur : refus à l'admission ;
  3. colonnes : le lecteur constate et transmet `colonnes_masquees`, l'interprétation refuse ; motif du partage, option B écartée et pourquoi ;
  4. `zeroHeight` sans effet, avec la mesure ;
  5. la règle vient d'écrivains réels (LibreOffice, openpyxl), non d'`openxlsx` ;
  6. limites : appel direct qui perd l'attribut, CSV filtré, `collapsed` seul, aucun classeur d'Excel essayé (CV-6 maintenu).

## 4. À toucher, à tester, à ne pas changer
**`R/engine.R`**
- *Nouvelles* : `.xlsx_controler_masquage()`, `.motif_colonnes_masquees()`, textes de refus.
- *Modifiées* : `.xlsx_admettre()` (un appel, un élément de plus au retour ; seul appelant `engine_lire_xlsx()`, l. 12987), `engine_lire_xlsx()` (attribut), `engine_lire_donnees_csv()`, `engine_lire_triangle()`.
- *Commentaires* : en-têtes de ces fonctions et de `.refus_lecture()`, plus l. 11578-11579, devenues inexactes.

**Tests**
- `test_controles_entree.R`, à la suite du bloc #720 :
  - lignes `1` et `true`, ligne d'en-tête masquée ;
  - `hidden="false"` partout, `zeroHeight` avec données visibles, ligne vide masquée, colonnes vides masquées jusqu'à 16384 : admis, `identical()` ;
  - colonne `note` masquée d'une série : lue, attribut présent, résultat identique ;
  - `t`, `xt`, `yt`, `i` et une colonne de triangle masquées : refus ;
  - intervalle `<col>` à plusieurs colonnes ; attribut répété, préfixé, imprévu ;
  - `<xdr:col>` après les données : sans effet ;
  - fichier déjà refusé et masqué : motif d'avant.
- `test_application_partie_2.R`, à côté de #720 : import refusé (ligne, puis colonne), motif du moteur tel quel, séries courantes gardées.
- `tests/tableau_lecture_fichiers.R` : section `749`, moteur d'avant pris sur `main` (md5 `62876914…`), corpus de 38 classeurs en « sain ». Mon prototype n'y trouve **aucun** masquage.
- Critères d'office (Q-79-5) : garde contre la comparaison vide, et cas négatif exécuté.

**Ne doit pas changer** : `app.R`, `R/display_helpers.R`, `run_engine()`, signature d'`engine_lire_xlsx()`, retours de `.xlsx_cellules()` et de `.xlsx_controler_structure()`, `feuille_lue`, `usp_charger()` et la voie CSV, références `.rds`, écrivain interne, tout motif existant.

**Autres fichiers** : README (« Usage sans Shiny »), `CONTEXT.md` (« Refus motivé de lecture », « Lecteur interne de classeur »), `.tex` par `docwriter` (règles, limites, CSV filtré).

## Retour
- **Statut** : `complet`.
- **Résultat** : lignes en R13 à l'admission ; colonnes par attribut et refus à l'interprétation ; `zeroHeight` retiré de la règle.

| Issue | Tâche | Branche | Agents |
|---|---|---|---|
| #749 | spécification, code, vérification, document | `claude/revue-version-4.0.0-3` ; code sur `claude/regeneration-749` jusqu'au visa | `actuary-approfondi` → `coder-approfondi` (`high`) → `audit` → `docwriter` → `actuary` |

- **Circuit** : `app-review` non requis si `app.R` n'est pas touché.
- **Ordre et visa** : les fiches et relectures d'abord, puis le tableau avant / après et le **visa exprès avant tout commit du code sur la branche de travail**. Un seul commit `moteur:` porte code, tests et relevé #702. Dépendance d'ordre possible avec #755 (ci-dessus) ; aucune autre identifiée.
- **Preuves**
  - *Vérifiées, lecture* : lignes citées de `R/engine.R` et `app.R`, ADR 0020 et 0023, `test_fraicheur_preuves.R`, #749.
  - *Vérifiées, mesure* : `mk.py`, `mk2.py`, `proto.R` et conversions `soffice --headless`, dans `/tmp/claude-0/s/133555905580/scratchpad/arch1/`. Survie de l'attribut et coût du découpage mesurés par commandes directes, non conservées en script.
  - *Hypothèse* : Excel suit la même sémantique de `zeroHeight` et écrit `hidden` pour une ligne de hauteur nulle.
  - *Non vérifié* : texte d'ECMA-376 (18.3.1.81), connu par un résumé de recherche concordant ; les pages n'étaient pas accessibles. Tout classeur d'Excel.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : `ht="0"` et `width="0"` sans `hidden` (`actuary`). Le mainteneur a retenu une règle « proposée » qui citait `zeroHeight` : dire ce retrait et sa mesure dans la demande de visa.
- **Critères déclenchés** (`routage.md`, § 4.2) : résultat changé (σ_USP rendu qui devient un refus) ; contrat entre lecteur et interprétation étendu d'un attribut ; ADR 0020 annoté, non contredit. Pas d'ADR nouveau.
- **Prochaine action** : transmettre les § 1 et 2 à `actuary-approfondi` avant qu'il close sa spécification, puis lancer `coder-approfondi` sur `claude/regeneration-749`.
