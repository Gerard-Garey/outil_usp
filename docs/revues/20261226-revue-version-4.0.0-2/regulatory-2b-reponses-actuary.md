*Rédigé par l'agent `regulatory` (IA), seconde revue de version 4.0.0, étape 4, réponses aux questions Q-1 et Q-2 d'`actuary`, le 26/12/2026.*

# Réponses à `actuary` : exigences de données et article 149, paragraphe 1

Questions posées : `actuary-5-relecture-perequation-batterie.md`, m-1 et § 4. Ce document complète `regulatory-2-relecture-et-matrice.md`, sans le modifier.

| Question | Réponse | Nature | Désaccord avec `actuary` |
|---|---|---|---|
| Q-1 | Oui. L'exigence d'années d'un même régime applique des exigences du règlement ; ma validation du 26/12 était fausse sur ce point | défaut mineur | aucun |
| Q-2 | L'art. 149, § 1, ne change pas le motif du refus ; le citer est utile, non nécessaire | rien (citation facultative) | aucun |

Aucune des deux ne touche un σ_USP, un verdict ou une décision du mainteneur.

---

## Q-1. L'exigence d'années d'un même régime est-elle « de l'outil, non du règlement » ?

**Réponse : non, `actuary` a raison.** Pour cette exigence, « non du règlement » est inexact au `.tex` (l. 2883-2884). J'avais jugé la phrase conforme (`regulatory-4-conformite-tex.md`, l. 29) ; je retire ce verdict. Il contredisait ma propre lecture du 25/12 (`regulatory-1-lecture-670.md`, § 7, D-2), et mon rapport de cette étape, qui rattache ce rappel à la représentativité (D-138) sans relever la contradiction avec le `.tex`.

**Sources** (*vérifié*)

1. **Représentativité**, comme le dit `actuary` : données « représentatives du risque de primes auquel l'entreprise […] est exposée pendant les douze mois à venir » (annexe XVII, B(2)(a), p. 272) ; de même pour la réserve (C(2)(a), p. 274 ; D(2)(a), p. 276). Relu en image.
2. **Cohérence entre périodes**, appui plus direct, que ni `actuary` ni moi n'avions cité : « les données provenant de périodes de temps différentes, mais utilisées aux fins de la même estimation, sont cohérentes » (**art. 19, § 2, b)**, p. 31). L'art. 219, § 1, a) (p. 143) rend ce point applicable aux paramètres propres. Texte identique dans les deux consolidations.

**Ce qui reste de l'outil** (*interprétation*). Le règlement ne parle pas de péréquation à propos des données. La règle stricte, « toutes les années relèvent de ce régime », est la forme que l'outil donne à ces deux exigences. Le texte n'exclut pas expressément une autre voie, par exemple des années anciennes retraitées comme si le système s'appliquait, à documenter au titre de l'art. 219, § 1, e), ii). Il faut donc dire les deux : le principe vient du règlement, la règle vient de l'outil.

**Les deux autres exigences** (montants après effets du système ; flux traités comme dans la mesure de volume) sont bien de l'outil : aucun texte ne les énonce. La décision Q4 du mainteneur, qui les qualifie ainsi, reste exacte.

**Nature : défaut mineur.** Aucun résultat, aucune décision, aucun refus n'en dépend, et le document dit ailleurs que la représentativité est à la charge de l'entreprise (l. 6554-6568). Je conseille pourtant de le corriger dans cette revue : la phrase nie une exigence de données du règlement, ce qui relève du critère E4 de l'ADR 0018.

### Texte corrigé du `.tex`

*Remplacer* (l. 2883-2884) « `Ces trois exigences sont celles de l'outil, non du règlement~; elles sont à la charge de l'entreprise, et l'outil ne les vérifie pas~:` » *par* :

```latex
Ces trois exigences sont à la charge de l'entreprise, et l'outil ne les vérifie pas. La première
applique à ce cas deux exigences du règlement~: des données représentatives du risque des douze
mois à venir (B(2)(a), C(2)(a), D(2)(a)), et cohérentes quand elles proviennent de périodes
différentes mais servent à la même estimation (article~19, paragraphe~2, point~b), rendu applicable
par l'article~219, paragraphe~1, point~a))~; le règlement n'y nomme pas les systèmes de péréquation,
et la règle stricte, toutes les années sous ce régime, est celle de l'outil. Les deux autres sont
celles de l'outil~: le règlement ne les énonce pas. Elles s'écrivent ainsi~:
```

*Remplacer* (l. 2889-2890) « `Leur motif est la cohérence des deux termes du mélange~:` » *par* « `Le motif des deux dernières est la cohérence des deux termes du mélange~:` ». La suite, tirée de l'art. 149, § 2, ne porte que sur elles.

Le même passage reçoit m-2 d'`actuary`, qui recouvre mon défaut mineur 3 (renvoi à D(2)(d) pour le triangle) : une seule retouche de `docwriter` suffit.

### Le même énoncé ailleurs

| Lieu | État | Suite |
|---|---|---|
| `R/engine.R:836-838`, commentaire : « exigences de coherence de l'outil, non du reglement (l'annexe XVII n'en dit rien […]) » | **inexact**, même défaut | corriger au prochain commit `moteur:` de la revue ; texte ci-dessous |
| `R/engine.R:839-843`, constante affichée par l'application et l'avertissement : « Exigences retenues par l'outil » | exact | ne pas toucher (accord avec `actuary`) |
| ADR 0024 | exact : « exigence de l'outil, non du règlement » n'y qualifie que Q4 (l. 66) ; Q3 (l. 65) ne porte pas ces mots | rien |
| `CONTEXT.md:242` : exigences « que l'annexe XVII n'énonce pas (Q3, Q4) » | **inexact pour Q3**, même défaut | `architect` ; texte ci-dessous |
| README, tableau de #670, règle du moteur, application | énoncé absent | rien |

Commentaire proposé pour `R/engine.R:836-838` (il change l'empreinte md5 du fichier, que cite le tableau de #670 : à grouper avec une autre correction du moteur, non à faire seul) :

```r
# Exigences de donnees d'une activite entierement soumise (decision du
# mainteneur du 25/12/2026). La premiere applique a ce cas l'annexe XVII,
# B(2)(a), C(2)(a) et D(2)(a) (representativite), et l'art. 19, paragraphe 2,
# point b) (coherence entre periodes ; art. 219, paragraphe 1, point a)) ; les
# deux autres sont de l'outil, le reglement ne les enonce pas. Le moteur ne
# les verifie pas.
```

`CONTEXT.md:242`, *remplacer* « que l'annexe XVII n'énonce pas (Q3, Q4) : » *par* « (Q3, Q4 ; la première applique B(2)(a), C(2)(a), D(2)(a) et l'article 19, § 2, b) ; aucun texte n'énonce les deux autres) : ».

---

## Q-2. L'article 149, paragraphe 1, a-t-il une portée sur le refus de l'activité soumise en partie ?

**Réponse : non sur le motif, qui reste exact. Le citer est utile, non nécessaire.**

**Texte** (p. 94, relu en image ; identique dans les deux consolidations) : « Aux fins de l'article 109 bis, paragraphe 4, de la directive 2009/138/CE, les engagements d'assurance santé soumis aux systèmes de péréquation […] sont identifiés, gérés et organisés séparément des autres activités des entreprises d'assurance sans aucune possibilité de transfert vers des engagements d'assurance santé qui ne sont pas soumis à un système de péréquation. »

**Ce qu'il règle.**
- Il est pris « aux fins de l'article 109 bis, paragraphe 4 ». Or l'art. 109 bis, § 5, dernier alinéa (consolidé du 17.1.2025, relu), charge la Commission de fixer « les **critères supplémentaires que les dispositions des mesures législatives nationales doivent respecter** », puis la méthode de calcul de l'écart-type.
- J'en déduis (*interprétation*) que le § 1 énonce le critère et que le § 2 porte la méthode : le § 1 dit quels systèmes l'acte peut désigner. Il ne dit rien des données d'un paramètre propre, ni de l'annexe XVII.

**Effet sur le motif du refus.** Le moteur écrit : « L'annexe XVII raisonne par segment et ne precise pas les donnees a retenir dans ce cas : choix de perimetre de l'outil ». Cela reste vrai :
- savoir que les engagements soumis sont tenus à part ne dit pas s'il faut calibrer sur le segment entier (A(2), B(1)) ou sur la seule part soumise (149(5), « des activités soumises ») ;
- le § 1 rend même la seconde lecture plus naturelle, puisque les données existent. Il confirme donc que le refus est un **choix**, et non une impossibilité : c'est ce que disent déjà le message, le `.tex` (l. 2843-2847) et l'ADR 0024.

**Ce qu'il apporte.** L'entreprise peut en principe distinguer ses deux parts, donc répondre à la déclaration et, si l'outil calculait un jour σ′, en fournir les volumes. `actuary` l'avait noté le 29/11 (`actuary-avis-634.md`, l. 97) ; ma lecture du 25/12 commençait au § 3 et ne le disait pas.

**Nature : rien.** Ni défaut, ni constat, ni changement du message du moteur. Ma qualification du 23/12, « sans objet : exigence de gestion », se précise en « critère attaché au système ; sans objet pour le calcul ».

**Citation facultative**, si `docwriter` retouche ce paragraphe pour Q-1 ; à placer après « ni sur les parts de volume. » (l. 2847) :

```latex
Ce refus ne tient pas à une impossibilité de séparer les données~: les engagements soumis sont, selon
l'article~149, paragraphe~1, «~identifiés, gérés et organisés séparément des autres activités~».
```

---

## Q-3, pour mémoire

J'ai relu en entier le règlement d'exécution (UE) 2015/2013 (SHA-256 `f77b7b5d…3488`) et, de la directive, les art. 104(7), 109 bis et 110. Les valeurs 2,7 % et 5 % (`R/engine.R:270-271`) et les citations du `.tex` (considérant 2, articles 1er et 2) sont exactes. Ce n'est pas un regard indépendant : la même fiche les avait lues à l'origine.

## Retour

- **Statut** : `complet`. **Désaccord à porter au mainteneur** : aucun.
- **À joindre aux défauts mineurs de cette revue** : un point (Q-1), en trois lieux : `.tex`, commentaire du moteur, `CONTEXT.md`.
- **Non vérifié** : compilation et concordance après ces textes ; second regard d'`actuary` sur la rédaction de Q-1.
- **Écritures** : ce fichier seul ; rien dans le dépôt ni sur GitHub.
