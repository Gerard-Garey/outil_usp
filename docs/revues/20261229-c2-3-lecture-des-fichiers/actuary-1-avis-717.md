# Avis d'`actuary` sur #717 : lecture d'un CSV (C2-3), avant la séance de visa

> *Rédigé par l'agent actuary (IA), 29/12/2026.* Moteur lu et mesuré : `R/engine.R` md5 `25d9e580…` (après), `72cb92b5…` (avant). **[V]** : mesuré ou lu par moi. **[NV]** : non vérifié.

## Résumé

| Question | Recommandation |
|---|---|
| 1. Lignes courtes d'un triangle | **Garder la règle littérale (a).** Aucun code à changer. |
| 2. Guillemets en nombre pair sur une ligne | **Aucun enjeu de fond.** Laisser tel quel. |
| 3. Tableau | **Validé : exact, présentable au visa sans régénération.** Deux précisions à donner de vive voix (§ 3). |

## 1. Lignes plus courtes que l'en-tête, pour un triangle

### 1.1 Quand un tableur omet-il les séparateurs finaux ?

- **LibreOffice 24.2.7 [V]** : jamais dans mes essais. Triangles de 8, 15, 16, 20 et 40 années (CSV vers xlsx, puis vers CSV ; 20 années aussi par ods) : toutes les lignes ont la largeur de l'en-tête. De même pour une série de 20 années dont la note est vide après la 4e.
- **Excel [NV]** : une fiche Microsoft, KB 77295, dirait qu'Excel écrit le texte par **blocs de 16 lignes** et omet les séparateurs d'une dernière colonne vide sur tout un bloc.
  - Je n'en ai lu que des extraits rendus par le moteur de recherche, depuis une copie non officielle (`mskb.pkisolutions.com/kb/77295`). Cette copie et les sites de Microsoft sont inaccessibles d'ici.
  - Les versions d'Excel concernées ne sont pas établies. **Ne pas citer cette fiche comme source lue.**
- **Conséquence si la fiche est exacte [V, forme simulée]** :

| Années d'accident (en-tête en ligne 1) | Largeurs écrites | Avant | Après |
|---|---|---|---|
| 8 et 15 | une seule | lu | lu |
| 16 | 17, puis 2 | lu juste | **refusé** |
| 20 | 21, puis 6 | lu juste | **refusé** |
| 40 | 41, 26, 10 | lu juste | **refusé** |

**À T = 8, ni l'un ni l'autre tableur ne serait gêné** : les 9 lignes tiennent dans le premier bloc, que l'en-tête remplit. Le refus toucherait les triangles d'au moins 16 années enregistrés en CSV par Excel, et les fichiers écrits à la main ou par un script. Une série d'au moins 16 années dont la dernière colonne (une note) est vide en bas serait refusée de même (déduit, non essayé).

Un CSV à « ; », que produit un poste dont le séparateur de liste est « ; », était déjà refusé avant #717 **[V]** (triangle à montants entiers ; triangle à virgule décimale).

### 1.2 Une cellule du milieu perdue peut-elle donner un σ_USP faux ?

J'ai retiré chaque cellule renseignée une à une, avec sa virgule, puis lu le fichier comme avant #717 (lignes courtes admises). Les cas du tableau portent la colonne `i`.

| Fichier | Cellules retirées | σ_USP faux rendu | dont sans avertissement | Refusés par (a) |
|---|---|---|---|---|
| Carré 8 × 8 | 44 | **0** | 0 | 44 |
| Trapèze 8 × 6 | 41 | **0** | 0 | 41 |
| 8 × 8 rempli sous la diagonale | 72 | **28** (0,94 à 2,61 fois la valeur juste) | 0 | 72 |
| 8 × 6 rempli sous la diagonale | 56 | **15** (0,94 à 2,81 fois) | 0 | 56 |
| 8 × 8, une seule cellule sous la diagonale, dans la ligne fautive | 28 | **28** (0,047 à 0,130 au lieu de 0,0498) | **28** | non essayé ; ligne courte, donc refusée |

- **Triangle ordinaire** (rien sous la diagonale) : le risque est nul, et cela se démontre. La ligne décalée compte moins de valeurs que de cellules observées ; `mw_valider_triangle()` refuse alors la cellule manquante.
- **Sans colonne `i`** : même résultat pour le carré. Pour le trapèze, un cas sur 33 est lu faux, avec avertissement : la dernière année perd son unique montant. (a) le refuse.
- **Dernière ligne du tableau** : cas étroit, par exemple un triangle où l'on a commencé à saisir la diagonale suivante. Le décalage efface la seule trace visible : la ligne courte est le dernier signe de la perte.

### 1.3 Comparaison

- **(a) Règle littérale** : aucun σ_USP faux dans ces essais. Coût : un refus motivé, qui nomme les lignes et renvoie au classeur `.xlsx`. Ce classeur est lu : triangles de 8 et de 20 années enregistrés par LibreOffice **[V]**.
- **(b) Admettre les lignes courtes d'un triangle.** Condition nécessaire : aucune cellule renseignée sous la diagonale dans tout le fichier. Elle écarte les 28 et 15 cas ci-dessus, **pas les 28 derniers**, où rien ne reste visible. Il faudrait aussi une règle propre au triangle dans une lecture commune, de nouveaux tests et un nouveau visa.
- **(c) Autre** : lire avec un avertissement. Écarté : c'est un signal faible là où un refus coûte un réenregistrement.

**Recommandation : (a).** Elle suit le critère approuvé, ne gêne pas la taille visée et ferme le seul cas silencieux. (b) n'apporterait qu'un confort, hors T = 8 : ce n'est pas un défaut majeur.

## 2. Nombre pair de guillemets sur une même ligne

**Aucun enjeu de fond [V].** Deux guillemets insérés dans `donnees_ln.csv`, muni d'une colonne de note, puis de deux colonnes de texte (une avant `xt`, une après `yt`) :

| Emplacement | Essais | Séries justes | Refus | **Séries fausses** |
|---|---|---|---|---|
| Même ligne, toutes les paires de positions, lignes 1 à 5 | 2 090 | 587 | 1 503 | **0** |
| Deux lignes différentes, tirage au hasard | 6 000 | 0 | 6 000 | **0** |

- Si les guillemets enjambent un séparateur, le compte de valeurs change et le fichier est refusé. S'ils n'en enjambent pas, aucune valeur ne bouge.
- Seule la note perd ses guillemets (`5" x 6"` lu `5 x 6`). Le calcul ne l'emploie pas.
- Non essayé : deux fautes qui se compensent sur la même ligne (guillemets et séparateurs en trop). Je le tiens pour théorique.

## 3. Le tableau

**Chiffres exacts [V].** Script relancé sur une copie, avec deux processus : `CONTROLES OK`. Tous les tableaux, motifs et contrôles sont identiques ; seules des lignes de provenance diffèrent (commande, md5 du script modifié pour deux processus, HEAD, durée).

**§ 4, exact.** Avant, la série lue était 2017, …, 2024, 104,2, …, 131,22, soit T = 16 et σ_USP = 0,0866. Après, T = 8 et 0,1114524114, valeur du fichier sain. Le défaut commence à **cinq** lignes de blancs, non six. Avec des lignes tout à fait vides, le fichier est refusé avant comme après dès cinq lignes. C'est bien une correction, dans le sens d'un σ_USP plus élevé.

**§ 1 à 3, classements justes.** Deux précisions à donner dans la question du visa :

1. **§ 2, triangle.** La phrase « une ligne plus courte peut avoir perdu une valeur du milieu » vaut pour les séries. Pour un triangle ordinaire, cette perte était **déjà refusée** ; la règle n'y protège que les fichiers renseignés sous la diagonale. Le mainteneur doit savoir que ce refus-là est surtout un coût, limité (§ 1.1).
2. **Le mot « fautifs »** du tableau « Contrôles » couvre aussi les cinq fichiers du § 2, qui étaient lus justement. Lire « refusés après ».

Nuances sans effet sur le visa :
- le titre du § 1 dit « valeur fausse », alors que trois des six fichiers ont **perdu des années** et un en a **gagné** (la colonne T le montre) ;
- le « motif avant » du § 3 est celui de l'application ; la recette du README avait son propre texte.

**Lien avec #721, à respecter.** Le motif renvoie une note de deux lignes au classeur. Or un classeur de LibreOffice portant une telle note est encore refusé (`&#10;`, `xl/sharedStrings.xml`) **[V]**. Le conseil ne sera juste pour LibreOffice qu'avec #721, prévue dans la même branche. Si #721 en sortait, il faudrait revoir ce motif.

## Retour

- **Statut** : `partiel`. Le comportement d'Excel n'est pas vérifié ; les recommandations n'en dépendent pas.
- **Résultat** : Q1, garder (a) ; Q2, sans enjeu ; Q3, tableau validé, deux précisions orales.
- **Preuves** :
  - vérifiées : mesures ci-dessus, scripts `perte.R`, `q1b.R`, `q23.R` et `pv.R` dans `/tmp/claude-0/s/743482382977/scratchpad/act717/` (hors dépôt, à verser si l'avis l'est) ; rejeu du tableau dans `rejeu/s.md`, même dossier ;
  - méthode : pour les cellules retirées, σ_USP vient de `mw_ajuster()`, `mw_msep()` et `mw_parametre()`, voie contrôlée contre `run_engine()` sur le triangle sain (0,0497764612892199 des deux côtés) ;
  - non vérifiés : Excel (toutes versions), Google Sheets, pertes de plusieurs cellules (couvertes par la démonstration pour le triangle ordinaire, non mesurées).
- **Informations manquantes** : la fiche KB 77295 dans sa version officielle, ou un essai sous Excel avec un triangle d'au moins 16 années. Utile seulement si le dossier veut citer ce fait.
- **Décisions non résolues** : le visa du mainteneur sur #717, avec le refus des triangles sans virgules finales et des notes de deux lignes.
- **Critères déclenchés** : changement de résultat (σ_USP rendu qui devient un refus ; § 4, σ_USP corrigé). Aucun désaccord avec `audit`.
- **Constats hors périmètre** : aucun.
- **À signaler** : pendant ma consultation, le HEAD de la copie `audit717` est passé de `2e3e8c38` à `3b7134e4`, sans action de ma part. Le md5 du moteur n'a pas changé ; mes mesures restent valables.
- **Prochaine action recommandée** : présenter le tableau tel quel au visa, avec les deux précisions du § 3, sans modifier le code.
