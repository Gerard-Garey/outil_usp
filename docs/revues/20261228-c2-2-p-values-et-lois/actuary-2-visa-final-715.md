# Visa final de #715 (et mineur 3 m-4 de #736)

**ACCORDÉ**
- **Moteur après** : `ab20fe85d9982fb5796e28f347091631`, arbre et index identiques.
- **Moteur avant** : `e276d6edad3021fb1e2069d0255aadbb` (`2218ceee`), bien le commit qui précède #715.
- **Tableau** : `docs/revues/20261228-c2-2-p-values-et-lois/tableau-715.md`, md5 `711420b0ab73b4fa13ae0ebb94b4ff80`.
- **Lignes couvertes** : les 20 lignes du § 1, les 15 du § 2, les 5 textes du § 3 (14 lignes de test).

Ce visa remplace le précédent. Il ne porte ni sur σ_USP, ni sur un verdict, ni sur une p-value retenue : aucun ne change.

**Vérifié**
- **Tableau relancé sur l'arbre indexé** : identique, sauf la durée et l'option `--sortie` de la ligne « Commande ».
- **§ 1** : identique au tableau déjà visé.
- **§ 2** : σ_USP et contrôles identiques. Seuls les décomptes de feuilles bougent : 8 → 9 (deux cas), 9 → 10 et 1 → 3 (deux cas). Ce sont exactement les commentaires qui changent désormais par le seul nouveau texte ; le cas à 9e-7 reste à 49, ses deux commentaires changeant déjà.
- **§ 3** : les « après » déjà visés ne diffèrent que par la sous-chaîne prévue. Les lignes ajoutées ne changent que par elle.
- **Diff** : le moteur est celui que j'ai relu, plus le texte dicté et le commentaire corrigé. Affichage identique ; dans les tests unitaires, une seule ligne diffère, celle du texte.

**Non vérifié** : batterie complète et comparaison aux références sur ce md5, que je n'ai pas relancées.

## Votre question : d'accord avec `audit`

« Bruit d'arrondi » était faux, et l'erreur vient de mes avis. Mes propres mesures le confirment : LR(0)/e = 3,47 à e = 3,4e-7, 9e-7, 1,05e-6, 3e-6 et 1e-4. C'est un effet régulier d'un écart de volumes négligeable. Le commentaire du code et l'en-tête du tableau sont justes. La règle et sa justification (δ non identifié dans la bande) ne changent pas.

**Passage A corrigé** (`fiche:rv-delta`, `\Stat`), qui remplace le précédent en entier :

> `\emph{Volumes constants} (\code{usp\_regime()\$volumes\_constants}, section~\ref{sec:volumes-constants})~: $\delta$ n'étant pas identifié, $\mathrm{LR}$ et les $\mathrm{LR}^{*}$ finis sont rendus exactement nuls aux deux bornes, où que soit $\hat\delta$. Sans cette règle, un écart de volumes inférieur à la tolérance pourrait donner un $\mathrm{LR}$ supérieur à \code{TOL\_OPTIMUM}~: sur le jeu de la rubrique~6 (dernière perte~10), $\mathrm{LR}(0)$ est proportionnel à l'étendue relative $e$ des volumes, $\mathrm{LR}(0)/e = 3{,}47$ de $e = 3{,}4\cdot 10^{-7}$ à $10^{-4}$ (constat numérique), soit $1{,}2\cdot 10^{-6}$ et $3{,}1\cdot 10^{-6}$ à $e = 3{,}4\cdot 10^{-7}$ et $9\cdot 10^{-7}$, dans la bande.`

Les passages B à E sont inchangés.

## Retour

- **Statut** : `complet`.
- **Textes dictés par moi** : « LR = 0 : borne aussi vraisemblable que delta estime » dans le code, et les passages A à E. Je ne les valide pas. Une autre consultation doit relire le premier avant le commit, si ce n'est pas fait, et les autres après le passage de `docwriter`.
- **Critères déclenchés** : changement de résultat hors σ_USP et verdict, validé ici. Aucun désaccord avec `audit`.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : batterie et références sur `ab20fe85…`, puis commit du tableau tel quel, sans mention de ce visa ajoutée dans le fichier.

