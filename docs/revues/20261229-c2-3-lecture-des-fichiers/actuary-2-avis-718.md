# Avis d'`actuary` sur #718 : en-têtes du triangle (C2-3), avant de figer le moteur

> *Rédigé par l'agent actuary (IA), 29/12/2026.* Code non commité lu dans `regen` : `R/engine.R` md5 `04f31ec9…` ; avant : `72cb92b5…`. **[V]** : mesuré ou lu par moi.

| Question | Réponse |
|---|---|
| 1. Motif | **À remplacer** par le texte du § 1. Celui que j'avais dicté est inexact. |
| 2. Trois triangles justes, désormais refusés | **Oui, effet voulu** de la règle. |
| 3. Tableau | **Chiffres cohérents, classements justes.** Une phrase inexacte à corriger, au passage de la régénération qu'impose le nouveau motif. |

## 1. Motif définitif

Mon texte a deux défauts :
- pour 5 à 0 et pour des titres égaux, le pas **est** constant ; pour 12, 24, 48, ce ne sont pas des montants ;
- **son conseil échoue sur un fichier sans colonne `i`** **[V]** : ajouter « i, j0, j1… » au-dessus du trapèze sans colonne `i` mène à un nouveau refus (une valeur de trop en ligne 1). Avec « j0, j1… » seuls, il est lu.

Texte à poser (ASCII ; `%s` : en-têtes cités, comme aujourd'hui) :

> `En-tetes des annees de developpement (%s) : ces nombres ne forment pas une suite strictement croissante a pas constant. La ligne 1 est toujours lue comme l'en-tete. Si elle porte des montants, ajouter une ligne d'en-tete au-dessus, par exemple i, j0, j1, j2, ... (sans i si le fichier n'a pas de colonne d'annees d'accident). Sinon, verifier que les colonnes sont dans l'ordre et qu'aucune ne manque ni n'est en double, puis corriger les en-tetes, par exemple 0, 1, 2, ... ou 12, 24, 36, ...`

- Il est juste dans tous les cas refusés : montants, titres décroissants, égaux ou répétés, année manquante.
- Il fait vérifier les **colonnes** avant les titres. Renommer sans vérifier masquerait une colonne absente.
- **Limite acceptée** : seuls cinq en-têtes sont cités. Pour 0, 1, 2, 3, 4, 4, la faute tombe dans « et 1 autre(s) » **[V]**. Mineur, ne rien changer.

**La règle codée est conforme à mon avis [V, lecture]** : pas constant à 1e-9 près en relatif, strictement positif ; règle sans effet dès qu'un en-tête est du texte ; avertissement pour 1900 à 2100.

## 2. Les trois refus de triangles lus justement

**Confirmé.** Mon avis du 26/12 refusait déjà les titres décroissants et les titres égaux ; les titres répétés découlent de la même condition.

- Le moteur lit les colonnes **par position**. Des titres 5 à 0, ou 0, 1, 1, 2…, contredisent cette lecture, et rien ne dit si l'erreur est dans le titre ou dans l'ordre des colonnes.
- Six titres égaux à 500 ont la forme d'une ligne de montants constants, donc d'une première année perdue.
- Le coût est faible : corriger les titres suffit, σ_USP est alors le même. À T = 8, une année perdue change le résultat bien davantage : 0,0517 ou 0,1207 au lieu de 0,0476.

## 3. Le tableau

**Contrôlé, sans rejeu complet :**
- §§ 1 et 2 : dimensions et acceptation avant, refus après, reproduits sur les cinq cas CSV **[V]** ; σ_USP du § 1 égaux à ceux d'`audit-4` ; ceux du § 2 non recalculés ;
- § 3 : refus avant et après de la colonne omise reproduit, avec une variante (12, 24, 48, 60, 72) **[V]** ;
- § 4 : 0,0743 pour le triangle transposé, égal à ma mesure du 26/12 ;
- § 5 : 17 lignes, comme le décompte des contrôles.

**À corriger (une phrase, au tableau et dans le commentaire de `.entetes_developpement()`)** : « perdait sa première année d'accident, sans message » est **inexact pour la deuxième ligne du § 1**. Quand la colonne d'années est gardée, l'avertissement des cellules sous la diagonale était déjà émis **[V]**. Ce qui doit être vrai : **aucun message n'en disait la cause**. L'erreur vient aussi de mon avis du 26/12 (« sans aucun signal »).

**Deux points à dire au visa, sans les écrire :**
- « rien ne distingue » un triangle transposé vaut pour un triangle **carré** ; un trapèze transposé est refusé (D(2)(e)) ;
- « fichiers fautifs » et « refusé » couvrent aussi les trois triangles du § 2, lus justement avant.

**Après la pose du motif** : adapter les deux tests qui le citent (`MOTIF` de `tests/tableau_lecture_fichiers.R`, `motif()` de `tests/unitaires/test_entetes_triangle.R`), puis régénérer le tableau (md5 du moteur et § 6 changent). Aucune ligne de résultat ne doit bouger.

## Retour

- **Statut** : `complet`.
- **Résultat** : motif remplacé ; règle et refus du § 2 confirmés ; tableau valable après la correction d'une phrase et la régénération.
- **Preuves** : script `/tmp/claude-0/s/743482382977/scratchpad/act717/e718.R` (hors dépôt). Non vérifiés : § 5 et cas des classeurs, non rejoués ; le nouveau motif, non exécuté dans le moteur.
- **Texte dicté** : le motif du § 1 est de moi. Je ne le valide pas ; **une autre consultation doit le relire dans son contexte** (règle 9).
- **Décisions non résolues** : visa du mainteneur sur #718, y compris les trois refus du § 2.
- **Critères déclenchés** : changement de résultat (σ_USP rendu qui devient un refus). Aucun désaccord avec `audit`.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : poser le motif, corriger la phrase, régénérer le tableau, faire relire le motif, puis présenter au visa.
