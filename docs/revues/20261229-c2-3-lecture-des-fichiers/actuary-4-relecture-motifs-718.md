# Relecture des motifs dictés de #718 (règle 9) et de la règle des colonnes d'années

> *Rédigé par l'agent actuary (IA), 29/12/2026.* Consultation distincte de celle qui a dicté les textes. Clone `audit718b` (`520a65f2`), `R/engine.R` md5 `f65796e4…`, non modifié. **[V]** : exécuté par moi.

| Objet | Verdict |
|---|---|
| Motif des en-têtes, `.entetes_developpement()` | **Accepté** |
| Avertissement des millésimes | **Accepté** |
| Motif de la colonne d'années, `.motif_colonne_annees()` | **À corriger** : suivi à la lettre, il mène à un σ_USP faux sur un triangle carré transposé (§ 2) |
| Règle « entiers de 1 en 1 sous un titre vide ou sans chiffre » | **Acceptée**, à ne pas changer |
| Tableau 718 | **Exact et clair, avec réserve mineure** ; à régénérer après la correction du § 2 |

## 1. Motif des en-têtes et avertissement : acceptés

**Le motif est exact** dans tous les refus essayés **[V]** : montants (avec ou sans colonne d'années), jours cumulés, âges arrondis, colonnes en désordre, dernier titre répété.

**Ses remèdes marchent [V]** : le trapèze est relu en 8 × 6, égal cellule par cellule au triangle attendu, dans quatre cas :
- ligne « j0, j1… » ajoutée, sans colonne `i` ;
- ligne « i, j0, j1… » ajoutée, années 1 à 8 ;
- même ligne, années 2017 à 2024 ;
- titres remplacés par 12, 24, 36…

La consigne de vérifier d'abord l'ordre des colonnes est utile. Sur l'exemple aux colonnes interverties, corriger les seuls titres mène à un nouveau refus, non à un chiffre **[V]**.

**L'avertissement est exact** : il s'affiche sur le carré droit, le carré transposé et le trapèze, sans changer le triangle lu **[V]**. Il demande une vérification et n'affirme rien.

## 2. Motif de la colonne d'années : à corriger

**Le défaut [V].** Cas : le triangle carré du dépôt, transposé. Sa première colonne, titrée « dev », porte 0 à 7 ; ses autres titres sont 1 à 8.

| Étape | Résultat |
|---|---|
| Moteur d'avant | refusé, D(2)(e) |
| Moteur de #718 | refusé : « semble porter les annees d'accident […] Si ce sont des annees, lui donner l'en-tete i » |
| Conseil suivi | lu en 8 × 8, **σ_USP = 0,0743 au lieu de 0,0498, sans avertissement de lecture** |

- Ces nombres sont bien des années, mais **de développement**. La phrase est donc fausse, et son conseil fait accepter un triangle transposé.
- L'avertissement des millésimes ne protège que si les titres sont des années de 1900 à 2100. Il ne s'affiche ni avec 1 à 8, ni avec « AY2017 »… **[V]**.
- **Je le classe majeur** : l'outil conseille lui-même l'action qui fausse σ_USP, sur un fichier refusé jusque-là. Seul le texte est à changer, pas la règle.

**Texte exact à poser** (ASCII ; `%d`, `%.0f`, `%.0f` inchangés) :

> `Colonne %d du fichier : des entiers qui se suivent, de %.0f a %.0f, sur toutes les lignes, sous un en-tete vide ou sans chiffre. Cette colonne semble porter des annees, non des montants. Si ce sont les annees d'accident, lui donner l'en-tete i, ou la retirer si le fichier a deja une colonne i. Si ce sont les annees de developpement, le triangle est transpose : le fournir avec une ligne par annee d'accident. Si ce sont des montants, lui donner un en-tete d'annee de developpement, par exemple j0 pour la premiere.`

Ce texte a été exécuté dans une copie du moteur : il s'affiche correctement, et les refus de cet essai sont les mêmes **[V]**.

**Les remèdes conservés marchent [V]** :
- « annee » remplacé par `i`, en première ou en dernière colonne, trapèze et carré ;
- colonne en trop retirée quand `i` existe ;
- `j0` pour des montants 10 à 17.

Avec deux colonnes fautives (« num » et « annee »), le motif les signale l'une après l'autre, et la suite des conseils aboutit.

**À adapter** : `motif_annees()` dans `tests/unitaires/test_entetes_triangle.R`, le motif attendu par `tests/tableau_lecture_fichiers.R` s'il y est cité, puis le tableau (§ 6 et md5 du moteur). **Aucune ligne de résultat ne doit bouger.** Un test du triangle transposé titré « dev » suffit en complément.

## 3. La règle, sur le fond : acceptée

- **Les deux conditions sont nécessaires.** Le contenu seul refuserait de vrais montants sous `j0` ; le titre seul ne dit rien des valeurs.
- **Le risque de refus à tort est négligeable.** Il faudrait des montants entiers croissant exactement de 1 sur toutes les lignes, cinq au moins. Les montants d'une vraie colonne varient bien davantage. Le motif donne alors la sortie (`j0`).
- **Le sens de l'erreur est le bon** : un refus à tort se corrige en changeant un titre ; une acceptation à tort donne un σ_USP faux.
- **Limite qui demeure [V]** : sous un titre avec chiffre (« annee1 »), le trapèze est encore lu avec σ_USP = 0,0589 au lieu de 0,0476, et le seul avertissement des cellules sous la diagonale. Des années non consécutives, ou rangées de la plus récente à la plus ancienne, passent aussi. À écrire au document (déjà prévu) ; ne pas élargir la règle.

## 4. Le tableau

**Exact sur ce que j'ai rejoué [V]** :
- σ_USP d'avant du § 1 bis (0,1764184191 et 0,05890347502), du § 2 pour les jours cumulés (0,04757970671) et du § 4 pour le carré transposé (0,07428244853) ;
- moteurs d'avant et d'après, scripts : md5 identiques à ceux de la provenance.

**Clair pour un visa** : les triangles justes désormais refusés sont mis en avant, sous « Un point à regarder », et l'effet de #717 est séparé.

**Réserve mineure** : le tableau ne dit pas que la faute demeure sous un titre avec chiffre ou avec des années non consécutives. Une phrase peut être ajoutée au § 1 bis lors de la régénération ; à défaut, la dire au visa suffit.

## 5. À dire au mainteneur au visa

> Des triangles justes seront refusés si leurs titres sont des nombres à pas irrégulier (365, 730, 1095, 1461… ou des dates) : il suffit de les renommer 0, 1, 2… ou 12, 24, 36…, et σ_USP reste le même. Deux erreurs restent possibles : une colonne d'années au titre avec chiffre (« annee1 ») ou aux années non consécutives, lue comme des montants avec un simple avertissement, et un triangle carré transposé, que l'outil ne reconnaît pas.

## Retour

- **Statut** : `complet`.
- **Résultat** : deux textes acceptés, un à corriger (texte fourni), règle acceptée, tableau exact mais à régénérer.
- **Vérifié** : scripts `/tmp/claude-0/s/743482382977/scratchpad/act718rel/r.R` (cas et remèdes) et `/tmp/claude-0/s/743482382977/scratchpad/act718rel/s.R` (avant, après, texte proposé, σ_USP avec B = 99) ; copie corrigée du moteur : `engine_n.R`, même dossier.
- **Non vérifié** : classeurs (même fonction de lecture du triangle, non rejoués) ; batteries de tests non relancées avec le texte proposé ; autres σ_USP du tableau.
- **Texte dicté** : le motif du § 2 est de moi. Je ne le valide pas ; **une autre consultation doit le relire dans son contexte** (règle 9). Une lecture bornée à ce seul motif suffit.
- **Décisions non résolues** : visa du mainteneur sur #718, une fois le tableau régénéré.
- **Critères déclenchés** : désaccord avec la consultation d'`actuary` qui a dicté le motif (« remède vérifié » sur le trapèze seulement), tranché par la mesure du § 2. La correction ne change aucun résultat calculé.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder-approfondi` pose le texte du § 2 et adapte les tests, le tableau est régénéré, le diff et le motif sont relus, puis visa.
