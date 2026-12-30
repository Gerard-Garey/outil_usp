# Audit léger du commit 50ff728e : colonne en plus dans un triangle (#718, seconde extension, H-2)

> *Rédigé par l'agent audit (IA), 30/12/2026.* Parent `9ecbefb2`, branche `claude/regeneration-717`. Lecture et essais dans une copie par `git clone`. `R/engine.R` md5 `77ad0b9f…`, `tests/tableau_lecture_fichiers.R` md5 `d4fe028d…`. Le clone d'origine et le dépôt principal n'ont pas été modifiés.

**Conclusion : conforme.** Aucun constat bloquant ni majeur, deux mineurs sans correction demandée (E-29/12). Rien, du point de vue du code, ne s'oppose à la demande de visa.

## 1. Constats

| N° | Gravité | Constat |
|---|---|---|
| 1 | mineur | `tests/unitaires/test_entetes_triangle.R` : aucun test ne couvre un en-tête sans chiffre sur une colonne **incomplète** quand deux autres colonnes sont pleines. Le code est juste ; seul le test manque (preuve au § 3). |
| 2 | mineur | `tableau-718.md`, ligne 36 : « ou avec des années non consécutives : ces colonnes ne sont pas reconnues ». Ce n'est plus vrai quand un autre titre porte un chiffre. Le texte est fixe dans `section_718()`, donc réimprimé à tout rejeu. Le nouveau tableau le signale déjà (§ 1, seconde note) ; le tableau 718, fichier figé, n'est pas à retoucher. |

## 2. Exactitude du code

- **Conforme à la spécification.** La fonction, le motif et la place dans `engine_lire_triangle()` sont ceux des § 2 à 4 de l'avis n° 9. L'ordre est : cellules non numériques, colonne d'années, colonne en plus, puis `mw_valider_triangle()`.
- **Alignement des indices.** `num`, `sans_chiffre[pos_dev]` et `pos_dev` suivent le même ordre, y compris après retrait d'une colonne vide ou de la colonne i.
- **Essai aléatoire contre un prédicat réécrit par moi** (script `a.R`) : 3 à 9 lignes, 0 à 2 colonnes étrangères, 14 titres dont vide, `V1`, `X2` et accentué, colonne i absente ou à toute place. Le refus, les positions citées et l'identité au moteur parent hors refus sont comparés.

```
tirages 5779 refuses par la regle 1560 refus amont 5 ecarts 0
```

**Cas limites exécutés**

| Cas | Résultat |
|---|---|
| Titre avec blancs de bord, espace insécable, `V8` ou `X8` à sa place | refusé, colonne 8 |
| Titre en Latin-1 (octet E9), octet 0x81, sous `C.UTF-8` et sous `C` | refusé, colonne 8, sans erreur R |
| Nom `NA`, colonnes facteur, matrice à noms de colonnes | refusé, colonne 8 |
| Titre déclaré « bytes » | refusé avant, par le motif d'encodage |
| « Total » nul ou négatif, ligne vide en fin | refusé, colonne 8 |
| « Total » avec une case faite d'un espace | lu (0,0417) : limite écrite « case vide » |
| « Total » avec une case « NA » | refusé, cellule non numérique |
| Deux colonnes « Total » | refusé, colonnes 8 et 9 |
| Ligne « Total » en plus de la colonne | refusé, motif de la colonne i |
| Titres II à VII et « Total » | lu (0,0417) : limite écrite « titres tous sans chiffre » |
| « V9 » en huitième colonne | lu (0,0417) : limite écrite « titre avec chiffre » |
| Une seule colonne de développement (`j0` ou `N`) | refusé, D(2)(c), comme avant |
| Quatre lignes | règle non appliquée, refus de `mw_valider_triangle()` (test du dépôt) |

- **Architecture et reproductibilité** : logique dans `R/engine.R` seul, R de base, aucun tirage ajouté, aucune référence touchée.
- **Commentaires du code** : lus, vrais au regard des mesures (contrepartie, limites, années non consécutives).

## 3. Les tests mordent-ils ?

Une altération à la fois de `.motif_colonne_en_plus()` ou de son appel, puis `test_entetes_triangle.R` (témoin : 114 assertions, 0 échec).

| Altération | Batterie |
|---|---|
| seuil de 5 lignes porté à 4, puis à 6 | échoue (deux fois) |
| `!anyNA(x)` retiré | échoue |
| condition de titre retirée | échoue |
| `all(sans_chiffre)` retiré | échoue |
| « deux colonnes pleines » porté à une, puis à trois | échoue (deux fois) |
| positions relatives au lieu de celles du fichier | échoue |
| appel retiré | échoue |
| un mot du motif changé | échoue |
| **`which(sans_chiffre & pleine)` remplacé par `which(sans_chiffre)`** | **passe (exit 0)** : constat n° 1 |

**Preuve du constat n° 1** (script `b.R`) : trapèze 8 × 6 titré `j0` à `j4`, `ultime`, diagonale suivante projetée (`j0` et `j1` pleines, `ultime` incomplète).

```
code du commit : TRUE
code altéré    : FALSE  Colonne(s) 7 du fichier : une valeur sur…
```

Si l'on retouche ce fichier de test un jour, ce cas suffit à le fermer.

## 4. Tableau `tableau-718-colonne-en-plus.md`

- **Rejeu** (`--issue 718-colonne-en-plus`, exit 0) : seules trois lignes de provenance diffèrent (commande, HEAD, durée). Toutes les lignes de résultat sont identiques.
- **Provenance** : les md5 imprimés du moteur et du script sont ceux du commit, bien que le relevé ait été fait avant lui.
- **Valeurs refaites avec mes propres fichiers**, moteur de `a3d7f5c2` contre moteur du commit, B = 99, graine 20260831 :

| Fichier | σ_USP avant | Après | Accord avec le tableau |
|---|---|---|---|
| Trapèze du dépôt | 0,04757970671 | 0,04757970671 | oui |
| « Total » en fin | 0,041706641 | refusé, colonne 8 | oui |
| « Primes » en fin | 0,04279143545 | refusé, colonne 8 | oui |
| « Primes » avant i | 0,06648772286 | refusé, colonne 1 | oui |
| Sans titre, dernier cumul | 0,04769571094 | refusé, colonne 8 | oui |
| « Ultime » × 1,02 | 0,04735517485 | refusé, colonne 8 | oui |
| « Total » puis « Primes » | 0,04842348655 | refusé, colonnes 8 et 9 | oui |
| « annee » non consécutive | 0,05888075869 | refusé, colonne 1 | oui |
| « Total 2024 » (limite) | 0,041706641 | 0,041706641 | oui |

- **Phrases** : vraies au regard du code et des mesures. « Jusqu'à quatre fois trop bas » : 0,2547 / 0,06347 = 4,01.
- **Contrôles du script** : les noms lus existent. 14 cas négatifs exécutés, chacun au motif attendu, et 6 témoins sans motif.

## 5. Tableaux 717 à 721

- **Fichiers intacts** : md5 égaux à `d541debe` et à `50ff728e`.

| Tableau | md5 |
|---|---|
| 717 | `ee31c7eb…` |
| 718 | `45a50514…` |
| 719 | `f48abec1…` |
| 720 | `5ec3c1a5…` |
| 721 | `c0d75a0f…` |

- **Rejeu des cinq sections au nouveau moteur** : exit 0 partout, **aucune ligne de résultat ne change**. Les écarts sont :
  - la provenance, pour les cinq ;
  - deux temps de lecture mesurés, pour 719 ;
  - cinq libellés de contrôle, pour 717, dont le texte a changé dans le script depuis le relevé du tableau.

## 6. Message de commit

Exact : valeurs, règle, contrepartie, limites et « 0 feuille non strictement identique, 7 cas » sont vérifiés. L'auteur et le pied sont conformes, sans mot-clé de fermeture. La surface d'impact documentaire est citée ; le `.tex` n'est pas encore à jour, ce qui est normal avant `docwriter`.

## 7. Batteries à ce commit (`LC_ALL=C.UTF-8`)

| Batterie | Résultat |
|---|---|
| `test_unitaires.R --parallele` | exit 0 ; 6 037 assertions, 6 036 ok, 0 échec, 1 échec attendu (défaut connu) |
| `test_reproductibilite.R` | exit 0 ; 7 cas conformes, 0 feuille non strictement identique, écart maximal 0 |
| `concordance_doc_moteur.R --strict` | exit 0 ; 0 écart |

La concordance stricte passe bien que la nouvelle fonction manque à l'index du `.tex` : elle ne signale donc pas cet oubli. `docwriter` doit l'ajouter à la main.

## 8. Non vérifié

- Classeurs écrits par Excel lui-même : ceux des essais viennent du moteur ou du corpus.
- Affichage du motif dans l'application (`app.R` n'est pas touché par ce commit).
- Relecture du motif posé, dans son contexte : elle revient à une autre consultation d'`actuary` (règle 9), pas à cet audit.
- Exactitude de σ_USP par un calcul hors moteur : seuls les fichiers d'entrée sont indépendants.

## 9. Questions pour `actuary` et hors périmètre

- **Questions pour `actuary`** : aucune nouvelle. Aucun `detail` ni `reference` du registre des tests n'est touché.
- **Constats hors périmètre** : aucun.

**Conclusion : conforme.**

Scripts et journaux : `/tmp/claude-0/s/458166311886/scratchpad/audit-h2-essais/` (`a.R`, `b.R`, `mut.sh`, `tab.sh`) et `/tmp/claude-0/s/458166311886/scratchpad/audit-h2-log/`. Dans `a.R`, un `quit()` ajouté après coup précède l'essai aléatoire : le retirer pour le rejouer.
