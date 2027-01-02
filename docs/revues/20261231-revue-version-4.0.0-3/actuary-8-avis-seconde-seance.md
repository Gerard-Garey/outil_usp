# Avis avant la seconde séance : lecture des fichiers (MB-1, MB-2, m-1 à m-3)

> *Rédigé par l'agent `actuary` (IA), le 31/12/2026. Moteur lu et mesuré : md5 `24daec70…`. Rien n'a été écrit dans le dépôt.*

**En bref**

| Point | Avis | σ_USP |
|---|---|---|
| MB-1 | Défaut **majeur**, confirmé et plus large que décrit. **Refuser toute cellule à formule sans valeur calculée, où qu'elle soit** | rendu → refus : visa |
| MB-2 | **Information de lecture**, pas de refus | inchangé |
| m-1, m-2, m-3 | **Écrire la limite**, sans toucher au code | inchangé |

Le tableau visé de #749 ne change sur aucune ligne de résultat (refait avec le prototype).

---

## 1. MB-1 : formules sans valeur enregistrée

### Mesures
J'ai forgé 60 classeurs et en ai fait écrire 8 par openpyxl et XlsxWriter. Une partie a aussi été ouverte et réenregistrée par LibreOffice 24.2.

| Classeur | Lu aujourd'hui | Valeur juste |
|---|---|---|
| Série, 8e année en formules | 7 années, 0,1018180583, aucun message | 0,1114524114 |
| Trapèze 8 × 6, dernière ligne (`i` et montant) | 7 × 6, 0,0561423452, seul l'avertissement de la diagonale | 0,0475797067 |
| **Triangle 8 × 8, dernière colonne (en-tête et montant)** | **8 × 7, 0,0467061159, aucun message** | 0,0497764613 |
| **Classeur juste, calculé et enregistré par LibreOffice, puis réécrit par openpyxl sans `lxml`** | **7 années, 0,1018180583** | 0,1114524114 |

Deux faits nouveaux :
- **La perte touche aussi une colonne de bord.** Refuser dans les seules lignes de fin ne suffit donc pas.
- **Un classeur juste peut devenir faux** après le passage d'un script qui le réécrit : openpyxl efface les valeurs calculées.

**Gravité : majeur.** σ_USP est faux sans message, et trop bas dans deux cas sur trois. C'est rare, car il faut un classeur écrit par une bibliothèque et jamais rouvert dans un tableur.

### Choix : partout, colonnes non lues comprises
1. **Le même classeur est déjà refusé partout** quand openpyxl écrit `<v></v>` (avec `lxml`). Aujourd'hui, le sort du fichier dépend d'un paquet que l'utilisateur ne voit pas.
2. Une cellule en erreur (`t="e"`) est déjà refusée partout (D-S1-2).
3. Se limiter aux « cellules lues » demanderait de transmettre des positions à l'interprétation, comme pour les colonnes masquées de #749. C'est plus de code pour un gain faible.
4. Le remède est un seul geste, et il marche : après réenregistrement par LibreOffice, les 26 classeurs essayés sont lus avec le bon σ_USP.

Différence avec la colonne de notes masquée de #749, qui reste sans effet : ses valeurs sont connues, seule leur visibilité est en cause.

### Le modèle à lignes de réserve
Il n'est pas touché s'il a été enregistré par un tableur, et c'est ce qui compte.

| Ligne de réserve | Aujourd'hui | Avec la règle |
|---|---|---|
| Formule calculée à `""`, forme de LibreOffice : `t="str"` et `<v></v>` | lue juste | **lue juste** |
| Même cellule écrite `t="str"` et `<v/>` | lue juste | **lue juste** |
| Formule jamais calculée | lue juste | **refusée** : l'outil ne peut pas savoir qu'elle vaudrait `""` |

La spécification `actuary-5` (§ A.2 et A.4) rangeait la « formule sans `<v>` » avec la « formule à résultat `""` ». **Je la corrige sur ce point** : la première n'a pas de résultat, la seconde en a un, qui est vide. LibreOffice n'écrit jamais la première.

### Règle exacte
Dans `.xlsx_controler_contenus()` (R8), après le refus « contenu et type » et avant le refus « nombre » :

> Est refusée toute cellule qui porte un `<f>` enfant direct et n'a pas de résultat enregistré. A un résultat : une cellule à `<v>` non vide ; une chaîne en ligne ; une cellule `t="str"` qui porte un `<v>`, même vide (`<v></v>` ou `<v/>`).

- `t="str"` **sans aucun** `<v>` est refusé.
- `t="s"` et `t="b"` sans `<v>` gardent leur motif actuel.
- Formule à `<v></v>` sans type : déjà refusée, elle reçoit le nouveau motif, plus clair.
- `<f>` se cherche à la profondeur de la cellule + 1, pas par motif de texte. Mon prototype par motif refusait à tort un `<f>` placé dans un `<extLst>` (cas forgé).
- Cette règle revient, pour les seules formules, sur l'amendement Q5 du 15/11/2026 (« sans `<v>` ni `<is>` : admise »). À dire au mainteneur.

### Motif (texte dicté)
> Classeur refuse : cellule(s) a formule sans valeur calculee dans la feuille lue (%s). L'outil ne calcule pas les formules : il lirait ces cellules comme vides, et une annee pourrait manquer sans message. Ouvrir le classeur dans un tableur, verifier les valeurs calculees, l'enregistrer, puis le fournir de nouveau. Si le refus persiste, remplacer ces formules par leurs valeurs.

Positions : références des cellules, cinq au plus.

### Cas de test
- **Refus, avec positions citées**
  - Dernière année de série : sans `<v>`, `<v/>`, `<v></v>`, `t="n"`, `t="str"` sans `<v>`, `<f t="shared" si="0"/>`.
  - Dernière ligne du trapèze ; dernière colonne du triangle 8 × 8, en-tête compris.
  - Cellule sous la diagonale ; colonne de notes ; ligne de réserve ; ligne masquée à formule sans `<v>` (motif de R8, avant R13).
- **Lus à l'identique**
  - `t="str"` avec `<v></v>` ou `<v/>`, ligne masquée ou non ; formule avec valeur.
  - Cellule stylée ou `<v/>` **sans** formule ; `<f>` dans un `<extLst>`.
- **Assertions à revoir** : deux dans `test_controles_entree.R`, le bloc #749 « ligne masquée sans valeur » et le bloc #574 « témoins lus ». Les 570 autres passent.

### Tableau de #749 et nouveau visa
- **#749 : aucune ligne visée ne change.** Je l'ai refait avec le prototype : `CONTROLES OK`, et seules la commande, le md5, le HEAD et la durée diffèrent. Sa ligne « formule de résultat vide » emploie `t="str"` et `<v></v>`. Le fichier visé reste tel quel.
- **MB-1 demande une issue, un tableau et un visa propres**, moteur d'avant `24daec70…`. Les 38 classeurs du dépôt sont lus et interprétés à l'identique.
- **À mettre en tête du tableau, le coût** : classeurs jamais calculés qui donnaient le bon σ_USP et seront refusés (notes en formules, lignes de réserve, projections sous la diagonale).
- **Le document devra dire** :
  - la règle, et la distinction entre résultat vide et absence de résultat ;
  - que XlsxWriter écrit 0 pour une formule non calculée, et que ce 0 est refusé comme montant non strictement positif (mesuré en primes) ;
  - la limite : une valeur enregistrée périmée ne se voit pas (raisonnement, non mesuré).

### Question pour le mainteneur
> Un classeur peut contenir des formules jamais calculées, surtout s'il vient d'un script. L'outil les lit comme vides : une année entière peut disparaître sans message (σ_USP 0,1018 au lieu de 0,1115). Refuser ces classeurs, avec un message qui cite les cellules et dit d'ouvrir puis d'enregistrer le fichier dans un tableur ? Coût : un classeur jamais calculé dont seules les notes sont en formules sera refusé aussi. **(Refuser : recommandé** / écrire la limite)

---

## 2. MB-2 : série dont la colonne d'années est titrée « annee »

**Avis : information de lecture, sans refus ni reconnaissance du titre.** σ_USP ne change pas.

### Pourquoi pas la même réponse que dans le triangle (#718)

| | Triangle | Série |
|---|---|---|
| Ce que l'outil fait de la colonne | la lit **comme des montants** | ne la lit pas |
| Fichier juste titré « annee » | σ_USP **faux** (trapèze) | σ_USP **juste** : 0,1114524114 (mesuré) |
| Quand le résultat est faux | toujours (trapèze) | seulement si le fichier a une autre faute : total, année manquante ou répétée, ordre inverse |

- **Refuser** rejetterait des fichiers justes et renverserait Q-56-7 et le contrat « lu par nom ».
- **Reconnaître « annee »** ouvrirait une liste sans fin (« exercice », « année », « AY »…).
- **Écrire seulement la limite** laisserait l'utilisateur croire ses années contrôlées.

J'ai remesuré les valeurs de l'audit : total 0,0905670084 ; année manquante 0,1091824953 ; année répétée 0,1125888422 ; ordre inverse à T = 6, 0,1003 au lieu de 0,1178.

### Règle
L'information est émise dans `avertissements_lecture`, pour une série acceptée, si aucune colonne n'est désignée par `t` **et** si une colonne non lue porte au moins une valeur. Rien pour `xt,yt` seuls, pour `t,xt,yt,note`, ni pour une colonne « annee » vide (essayé).

### Texte (dicté)
> Aucune colonne t : les annees n'ont pas ete controlees. Colonne(s) non lue(s) : %s. Les %d lignes ont ete prises pour %d annees consecutives, de la plus ancienne a la plus recente. Verifier qu'il n'y a ni ligne de total, ni annee manquante ou repetee, ni ordre inverse. Si une de ces colonnes porte les annees, lui donner l'en-tete t : l'outil les controlera.

Colonnes citées par position et nom : « 1 (annee) » ou « 1 (sans en-tete) ».

- **Test à revoir** : une assertion de `test_application.R` (#518, « colonne en surnombre NOMMÉE »), à comparer hors `avertissements_lecture`.
- **Pas de visa de σ_USP.** `app-review` vérifie l'affichage sous le statut d'import.

### Question pour le mainteneur
> Dans une série, une colonne titrée « annee » n'est pas lue, donc les années ne sont pas contrôlées, et rien ne le dit. Le résultat est juste si le fichier l'est. Afficher une information à l'import, sans rien refuser ? **(Informer : recommandé** / refuser / écrire la limite)

---

## 3. Mineurs : une seule question, « écrire les trois limites ? » (recommandé)

- **m-1, `V1` à `V6` suivis de « Total » : écrire.** Remesuré, 0,0417 au lieu de 0,0476. Le document cite déjà ce cas (« aucun autre en-tête ne porte de chiffre »), mais doit préciser que `V1`, `V2`… à leur propre place sont tenus pour vides. Changer la règle risquerait de refuser des matrices sans en-têtes.
- **m-2, ligne recouverte par une fusion « contenu gardé » : écrire**, avec les limites de #749 (couleur, format). Remesuré, 9 années et 0,1380 au lieu de 0,1115. Forme connue de LibreOffice seulement ; Excel non vérifié.
- **m-3, série sans colonne d'années suivie d'un total : écrire**, avec les deux limites de #763. Remesuré, 0,0906 au lieu de 0,1115. Rien dans le fichier ne distingue ce total d'une année, et le remède est la colonne `t`. Étendre l'information de MB-2 à tout fichier sans `t` l'afficherait à chaque import d'un format admis : je ne le conseille pas.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : MB-1, refus partout ; MB-2, information ; m-1 à m-3, limites écrites.
- **Preuves**
  - *Vérifiées par exécution* :
    - classeurs ci-dessus, lus avant et après par un prototype des deux règles (md5 `82e0c519…`) ;
    - 38 classeurs du dépôt sur 38 identiques ;
    - tableau de #749 refait ;
    - cinq fichiers de tests : 1 145 assertions, 3 échecs, tous attendus et cités plus haut.
  - *Scripts à verser*, dans `/tmp/claude-0/s/250433500012/scratchpad/act3/scr/` : `forge.py`, `forge2.py`, `ecrivains.py`, `lire.R`, `mb2.R`, `corpus.R`, `patch.py`.
  - *Hypothèse* : Excel recalcule à l'ouverture et enregistre les valeurs, comme LibreOffice.
  - *Non vérifié* : tout classeur d'Excel ; batterie complète ; volets `openxlsx` et `zip`.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** (mainteneur) : les deux questions ci-dessus, la question groupée sur les mineurs, puis le visa de MB-1.
- **Critères déclenchés** (`routage.md`, § 4) :
  - changement de résultat (MB-1, σ_USP rendu qui devient un refus) ;
  - correction d'`actuary-5`, § A.2 et A.4 ;
  - retour partiel sur l'amendement Q5 du 15/11/2026.
  - Pas de désaccord avec `audit`.
- **Constats hors périmètre** : aucun.
- **Texte fourni** : les deux messages (motif de MB-1, information de MB-2) sont dictés par moi. Une **autre consultation** doit les relire en place ; les limites à écrire ne sont pas dictées.
- **Prochaine action** :
  1. Séance.
  2. Si MB-1 est retenu : issue, puis `coder-approfondi` sur `claude/regeneration-<issue>`, `audit`, tableau, visa.
  3. MB-2 dans un commit distinct, avec `app-review`.
  4. Les trois limites au passage de `docwriter`.
