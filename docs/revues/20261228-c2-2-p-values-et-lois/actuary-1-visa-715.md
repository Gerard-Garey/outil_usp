# Validation #715 et mineur 3 m-4 de #736 : avis d'`actuary`

## Visa

**ACCORDÉ, sur le moteur md5 `6d4565a0e6c843c1bb044ffc0b7df84a`.**

- **Tableau** : `tableau-715.md`, md5 `ee630095c2302852ab0990c204dfd76a`.
- **Lignes couvertes** : les 20 lignes du § 1, les 15 lignes du § 2, les 6 commentaires du § 3.
- **Nature** : `lr`, `lr_boot`, p du mélange, p Monte-Carlo et son erreur, motif, commentaire, `surface$au_bord`. Aucune p-value retenue, aucun type, aucun verdict et aucun σ_USP ne change. Le visa du mainteneur n'est donc pas requis sur ce tableau.

**Un texte est à corriger avant le commit** (question 4). Le md5 changera et le tableau sera à refaire. Mon visa reste valable si un `diff` montre ces trois points :
- §§ 1 et 2 identiques ;
- au § 3, les seuls « après » contenant « LR = 0 : borne atteinte par l'estimation » changent, et par cette seule sous-chaîne ;
- les « avant » sont inchangés.

Tout autre écart demande un nouveau visa. Il dépend aussi du rapport d'`audit` en cours, que je n'ai pas lu : si le code change, la même règle s'applique.

## Réponses aux cinq questions

### 1. p Monte-Carlo finie qui disparaît dans la bande : validé

C'est la conséquence de « à l'observé **et** dans les réplications ». Mon avis initial n'en chiffrait pas l'effet.
- Cette p ne portait pas d'information sur δ. Près de la bande (étendue 1,05e-6), les lois du modèle à δ = 0 et δ = 1, mêmes β et γ, diffèrent d'au plus 3,4e-7 en variation totale (borne de Pinsker, calculée). Aucun test n'y a donc une puissance supérieure à son niveau de plus de cette quantité.
- Elle dépendait en outre de la coupure à 1e-6 : 12 LR* sur 99 la dépassaient, les autres étaient mis à zéro.
- La ligne devient celle des volumes exactement constants, sans discontinuité à l'intérieur de la bande.

### 2. Juste hors bande, p = 0,01 : une réserve dans la fiche, rien dans le code

Le phénomène n'est pas propre au voisinage de la bande. Mesuré sur le même jeu, à B = 999 :

| Étendue relative | LR(0) | max LR* | p Monte-Carlo |
|---|---|---|---|
| 1,05e-6 | 3,6e-6 | 3,3e-6 | 0,001 |
| 3e-6 | 1,04e-5 | 9,5e-6 | 0,001 |
| 1e-4 | 3,5e-4 | 3,2e-4 | 0,001 |
| 1e-2 | 0,034 | 0,032 | 0,001 |

- LR et LR* varient ensemble, à peu près comme l'étendue des volumes : la p ne juge que le **rang** du LR, jamais sa grandeur.
- Ici, la petite p vient de l'année à perte anormale (10). Avec 88 à la place, LR(0) = 0 et p = 1.
- Déplacer la bande ne ferait que déplacer le problème. Le texte de la réserve est plus bas (passage C).

### 3. Mécanisme de #126 hors bande : voulu, à garder

- Les deux textes ne se contredisent pas : l'un signale une anomalie à examiner, l'autre dit que l'écart n'est pas jugé.
- Le cas paraît quasi inatteignable hors bande. Sur 72 jeux d'étendue 1,01e-6 (144 bornes ; T = 5, 8, 15 ; quatre formes de volumes ; B = 199), je n'ai trouvé **aucun** LR > 0 sans p Monte-Carlo. C'est un constat sur ces jeux, non une preuve.

### 4. « LR = 0 : borne atteinte par l'estimation » : à remplacer

La valeur est juste, l'explication est fausse à la borne où δ̂ n'est pas. Le défaut existe **aussi hors de la bande**, sans la mention « VOLUMES CONSTANTS » pour le corriger.
- Exemple : T = 8, un volume écarté de 1,01e-6, δ̂ = 0. La ligne δ = 1 écrit « (LR = 0 : borne atteinte par l'estimation) ».
- Relevé : 6 des 144 bornes ci-dessus.

**Texte dicté**, `R/engine.R:8605`, vrai dans tous les cas et sans branche nouvelle :

> `LR = 0 : borne aussi vraisemblable que delta estime`

- La cause reste donnée par la suite déjà en place (« ici VOLUMES CONSTANTS… » ou « ici SOLUTION AU BORD… »).
- **Références indépendantes** : 0 occurrence de l'ancien texte dans les sept `.rds`. Pas de patch.
- **Longueur** : 344 caractères contre 333, plafond 400 tenu.
- **À adapter au même commit** : `tests/unitaires/test_textes_inconditionnels.R:104` et `tests/tableau_p_values_et_lois.R:243`.
- Le critère de l'issue (« LR = 0 » seulement si LR vaut 0) reste tenu.

### 5. Note de la surface : juste, à garder

- Elle reprend la ligne « Position de delta dans [0,1] ».
- À volumes exactement constants, δ̂ = 0 est le premier départ de la grille et l'amplitude vaut 0. Dans la bande, l'amplitude mesurée est de 3,1e-6, affichée « 0,0000 ».
- Le titre sans mention de bord et le style d'alerte conviennent.

## Phrases pour `docwriter`

**Ces textes sont dictés par moi** : je ne les valide pas, une autre consultation doit les relire en contexte. Le passage C suppose la correction de la question 4.

**A. `fiche:rv-delta`, `\Stat`**, après « au-dessus du seuil). » :
> `\emph{Volumes constants} (\code{usp\_regime()\$volumes\_constants}, section~\ref{sec:volumes-constants})~: $\delta$ n'étant pas identifié, $\mathrm{LR}$ et les $\mathrm{LR}^{*}$ finis sont rendus exactement nuls aux deux bornes, où que soit $\hat\delta$. Sans cette règle, un $\mathrm{LR}$ dû au seul arrondi des volumes dépasserait \code{TOL\_OPTIMUM} (mesuré~: $1{,}2\cdot 10^{-6}$ à l'étendue relative $3{,}4\cdot 10^{-7}$, $3{,}1\cdot 10^{-6}$ à $9\cdot 10^{-7}$).`

**B. Même fiche, `\Pval`**, l. 15203 : remplacer « (ainsi à volumes constants) » par :
> `(toujours à volumes constants, par la règle de la rubrique~3~; possible aussi juste hors de la bande de tolérance)`

**C. Même fiche, `\Usage`**, début : remplacer « $\mathrm{LR} = 0$, borne atteinte par l'estimation~; » par :
> `$\mathrm{LR} = 0$, borne aussi vraisemblable que $\hat\delta$ (borne atteinte par l'estimation, volumes constants, ou écart inférieur à \code{TOL\_OPTIMUM})~; $\mathrm{LR} > 0$ sans \code{p\_mc}, écart à la borne non jugé~;`

Puis, après « Ces deux lectures supposent \code{p\_mc} définie. » :
> `\code{p\_mc} juge le rang de $\mathrm{LR}$ parmi les $\mathrm{LR}^{*}$, non sa grandeur~: à volumes peu dispersés, une \code{p\_mc} faible peut accompagner un $\mathrm{LR}$ négligeable, qui ne dit rien de $\delta$. Mesuré ($T = 8$, $x_t = 100\,(1 + e\,(t-1)/7)$, pertes $68{,}97$~; $76{,}76$~; $83{,}49$~; $95{,}38$~; $88{,}96$~; $70{,}22$~; $78{,}89$~; $10$, $B = 999$, graine 20260831)~: \code{p\_mc} $= 0{,}001$ à $\delta_0 = 0$ pour $e = 1{,}05\cdot 10^{-6}$ ($\mathrm{LR} = 3{,}6\cdot 10^{-6}$) comme pour $e = 10^{-2}$ ($\mathrm{LR} = 0{,}034$)~; avec $88$ au lieu de $10$ la dernière année, à $e = 1{,}05\cdot 10^{-6}$, $\mathrm{LR} = 0$ et \code{p\_mc} $= 1$~: la valeur faible vient de cette année, non de $\delta$. $\mathrm{LR}$ se lit donc avec \code{p\_mc}.`

**D. `sec:volumes-constants`**, après « …, auxquelles s'ajoute, à $T = 8$, la ligne d'Anscombe--Glynn, non définie en deçà de $T = 20$. » :
> `Les deux lignes du rapport de vraisemblance sur $\delta$ restent des diagnostics, non des lignes non applicables~: $\mathrm{LR}$ y est rendu exactement nul, à l'observé et dans les réplications, sans p-value de Monte-Carlo (fiche~\ref{fiche:rv-delta}). Le champ \code{plots\_data\$surface\$au\_bord} vaut \code{NA}~: le graphique de la surface ne dit pas $\hat\delta$ au bord, et sa note dit $\delta$ non identifié.`

**E. Index**, l. 2436-2440, `engine_surface_objectif()` : ajouter que `au_bord` vaut `NA` à volumes constants.

## Retour

- **Statut** : `complet`.
- **Résultat** : visa accordé ci-dessus ; un remplacement de texte recommandé avant commit ; une réserve de fiche.
- **Preuves**
  - *Vérifié* :
    - diff du moteur, de l'affichage et des tests relu ;
    - tableau relancé dans le même arbre : identique, hors durée et mention « script non suivi » ;
    - mesures des questions 1 à 5, sorties de `/tmp/claude-0/s/784234532199/scratchpad/act715.R`, `act715b.R`, `kl715.R`, `act_txt.R`, `ref715.R` ;
    - sept références conformes, 0 feuille différente, d'après `cmp_apres.txt` et `repro.txt`, fichiers relus et non relancés.
  - *Hypothèse* : la borne en variation totale vaut à β et γ égaux ; la proportionnalité de LR à l'étendue est un constat sur un jeu, non un théorème.
  - *Non vérifié* : batterie complète ; code avec le texte de remplacement (longueur seule contrôlée) ; compilation des phrases LaTeX.
- **Informations manquantes** : le rapport d'`audit`.
- **Décisions non résolues** : aucune pour le mainteneur. La session décide d'intégrer le remplacement avant le commit, ce que je recommande.
- **Critères déclenchés** : changement de résultat, hors σ_USP et verdict (validé ici) ; textes dictés, donc relecture par une autre consultation.
- **Constats hors périmètre** : aucun. L'explication fausse de la question 4 est antérieure au diff, mais elle relève du premier critère de #715.
- **Prochaine action**
  1. Remplacer le texte et adapter les deux fichiers de `tests/`.
  2. Refaire le tableau et faire le `diff` décrit au visa.
  3. Faire relire le texte dicté, en même temps que le rapport d'`audit`.
  4. Faire le commit `moteur:`, puis `app:`.
  5. Garder A à E pour le passage unique de `docwriter`.

