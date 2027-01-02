# Relecture de la reprise de #771

**Verdict : validé. R1 et R2 sont levées, et l'extension à `theta_equiv` est conforme.** La validation de #764 tient aussi.

**Entrées contrôlées**
- Les md5 du diff et des deux patchs sont conformes.
- Sur `588a9a28` et les trois patchs du lot A, `R/engine.R` vaut `cbd59529…` après #764, puis `3a07c6041b1b2d42bb4a5df9c7d5c098` après #771.

| Point | Constat |
|---|---|
| **R1** | **Levée.** L'introduction, les libellés et le commentaire du moteur séparent les deux mécanismes : marge presque nulle sans `bit64`, constante privée de ses décimales avec lui. Un nouveau contrôle recalcule la p d'avant selon chaque cause (6 sur 6, à 1e-12), avec un cas négatif. |
| **R2** | **Levée.** Le motif dit de charger `bit64` d'abord, puis de convertir, et prévient que la conversion est fausse sans lui. C'est exact. |
| **`theta_equiv`** | **Juste.** 1, 0 et 5 en `integer64` sont refusés, `bit64` chargé ou non. Le motif du domaine (« 0 < theta < 1 ») convient : aucun entier n'y est recevable, donc conseiller une conversion serait trompeur. |
| **Appel direct d'`usp_tests()`** | Le texte « non applicable » traite les deux marges de la même façon. |
| **Introduction du tableau** | **Juste et claire pour le mainteneur** : trois paramètres, l'effet de chacun, la portée, puis le coût. |
| **Paragraphe 3 (theta)** | Juste. La comparaison avec « theta = 0,10 » est bien présentée comme le calcul sans marge fournie, et non comme la valeur correcte de theta = 1, qui est refusée. |

**Mesures** (1 processus R)
- **Tableau de #771 refait** : `CONTROLES OK`. Seules les lignes « Commande » et « Processus, durée » diffèrent de l'essai.
- **`test_series_ts.R`** : 95 assertions sur 95. D'après les sorties du codeur, retirer l'une ou l'autre garde de theta fait échouer un test.
- **#764** : les lignes ajoutées et retirées du patch sont les mêmes que dans la version validée. Son nouvel essai ne diffère que par la commande, le md5 du moteur et la durée.

**À faire avant le visa (rappel, pas une réserve)** : les deux tableaux prennent encore `588a9a28` comme moteur d'avant, donc sans le lot A. Recaler ce commit, comme le prévoit l'en-tête du script de #771, et produire les tableaux définitifs **avant** de les montrer au mainteneur, puisqu'un tableau visé entre tel quel.

**Phrases pour le visa de #771** (remplacent les précédentes)
> En appel direct depuis R, un nombre d'années au format `integer64` pouvait être ignoré sans message : 8 années lues au lieu de 6, σ_USP 0,1115 au lieu de 0,1178. Dans ce format, les deux marges du test d'équivalence faussaient sa p-value, et parfois son verdict, sans toucher σ_USP. Les trois paramètres sont maintenant refusés ; l'application n'est pas concernée. Coût : un T égal au nombre d'années, ou une marge dans ce format, laissait σ_USP juste et est refusé aussi.

# Retour
- **Statut** : `complet` pour cette relecture.
- **Preuves** : vérifiées ci-dessus. Hypothèse inchangée : `integer64` est simulé, je n'ai pas essayé le vrai paquet.
- **Non vérifiés** : les autres batteries, que je n'ai pas relancées.
- **Décisions non résolues** : les visas de #764 et de #771 (mainteneur).
- **Critères déclenchés** : changement de résultat (σ_USP rendu → refus ; p et verdict du TOST). Aucune question nouvelle à T = 8.
- **Constats hors périmètre** : aucun nouveau.
- **Surface documentaire** : ajouter `theta_equiv` au domaine des paramètres ; le reste de ma liste précédente est inchangé.
- **Prochaine action** : commiter le lot A, recaler le moteur d'avant, produire les deux tableaux définitifs, puis demander les visas.
