*Rédigé par l'agent actuary (IA). Relance ciblée sur #670, 25/12/2026. ADR 0024 et moteur lus par `git show a1607a1`. Lecture seule.*

# ADR 0024 : avertissement et écarts S-1 à S-6

## 0. Conclusions

- **S-1 : accord sur le principe.** Un texte fixe, l'effet chiffré dans la seule trace. Ma spécification se contredisait.
- **Texte proposé : à corriger.** Quatre passages ne sont pas exacts dans tous les cas ; deux viennent de ma spécification.
- **S-2 à S-5 : accord**, avec un piège d'affichage pour S-3. **S-6 : accord** avec le constat.
- **Critères 22 à 26 : accord**, le 23 et le 24 précisés. **27 : une correction.**
- **Trois points de fond de l'ADR à corriger** (§ 4). Aucun ne change σ_USP ni le contrat.

## 1. Avertissement : texte validé

À coder mot pour mot :

> Activite declaree entierement soumise a un systeme de perequation : le parametre standard reglementaire est l'ecart type de l'acte d'execution (%s), non celui de l'annexe XIV (%s) (lecture retenue par l'outil) ; la ligne "Effet de la declaration sur sigma_USP" du tableau "Parametre standard remplace" en indique l'effet. L'outil ne peut pas verifier cette declaration : faite a tort, elle abaisse sigma_USP lorsque le parametre standard reglementaire est retenu dans le melange et que le facteur de credibilite c est inferieur a 100 %%. Exigences retenues par l'outil, a la charge de l'entreprise : annees retenues dans le calcul relevant toutes de ce regime, montants apres effets du systeme de perequation, flux de ce systeme traites comme dans la mesure de volume a laquelle sigma_USP est applique.

`%%` vaut pour `sprintf()`. Valeurs insérées avec le point décimal : `0.027` et `0.05` en primes, `0.05` et `0.057` en réserve.

**Ce qui change, et pourquoi**

| Texte de l'ADR | Problème | Correction |
|---|---|---|
| « parametre standard reglementaire **du melange** » | faux si σ est saisi : le mélange prend la valeur saisie | « du melange » retiré ; « lecture retenue par l'outil » ajouté, le rattachement étant une interprétation (E4) |
| « faite a tort, elle **sous-estime** sigma_USP » | faux dès T = 10, où c = 100 % | « abaisse », avec la condition sur c |
| « annees **fournies** relevant toutes de ce regime » (mon texte) | contredit le remède prévu, réduire T : les années écartées restent fournies | « annees **retenues dans le calcul** » |
| « volumes de **meme definition** que la mesure de volume » (mon texte) | inexact dans les méthodes n° 2 et primes, voir ci-dessous | « flux de ce systeme **traites comme** dans la mesure de volume » |

**Sur « même définition »** (art. 147, § 3, 5 et 6, relu au consolidé) :
- **Primes, données brutes** : la mesure de volume est nette de réassurance, alors que B(2)(c) impose des primes non ajustées. L'exigence contredirait le règlement.
- **Primes en général** : la mesure de volume comprend des primes futures (P_s, FP), que x_t ne contient pas.
- **Réserve n° 2** : le triangle ne fournit aucun volume.

L'objet réel de l'exigence est le seul traitement des flux de péréquation. C'est le mécanisme chiffré au mainteneur (+25 % de volume, environ −0,008).

**Exactitude vérifiée par lecture**

| Cas | Verdict |
|---|---|
| σ non saisi | exact |
| σ saisi | exact : la ligne nommée affiche « sans objet : sigma standard saisi », et la condition « retenu » n'est pas remplie |
| Primes brutes et nettes, réserve n° 1, réserve n° 2 | exact |
| 31.12.2026 et 30.1.2027 | exact : facteur de 100 % en annexe XIV, CDD qualifiante refusée |
| T ≥ 10, ou barème saisi | exact, grâce à la condition sur c |

**Placement.** `run_engine()` ajoute l'avertissement **après le dernier refus possible** : contrôles de données en lognormal, `mw_valider_ajustement()` en réserve n° 2. Sinon un calcul refusé renverrait à un tableau qui n'existe pas.

## 2. S-2 à S-6

| N° | Avis |
|---|---|
| **S-2** | **Accord.** Les cinq libellés sont justes |
| **S-3** | **Accord** sur les deux places et sur le facteur c **retenu**. **Piège vérifié** : à c = 1, `(1 - 1) * (.027 - .05)` vaut −0, et `fmt_nb()` affiche « -0,0000 ». Ajouter `+ 0` au résultat et tester T = 10 |
| **S-4** | **Accord.** La constante des trois exigences doit porter le texte corrigé, puisque l'avertissement et l'aide la partagent |
| **S-5** | **Accord.** Un objet de même forme ne prouve pas la compatibilité avec 4.0.0. Seul le script du tableau de visa la prouve : il est donc obligatoire |
| **S-6** | **Accord** avec le constat. Ma protection 2 supposait l'avertissement visible ; il est replié. Les exigences près de la question et la ligne d'effet suffisent à mon avis. La décision reste au mainteneur |

## 3. Critères 22 à 27

| N° | Avis |
|---|---|
| 22 | accord |
| 23 | accord ; préciser « segment **hors de la table** » pour les cinq états, et σ standard saisi sans segment |
| 24 | accord ; y ajouter ce que mon prototype n'a pas couvert : `FALSE` hors XIV-1, et l'identité au 30.1.2027 |
| 25 | accord |
| 26 | accord, règle de procédure |
| 27 | **objection de rédaction** : « avertissement visible au bandeau » contredit S-6. Écrire « présent au bandeau, une fois déplié, et dans le rapport figé » |

**À ajouter au critère 18** : texte vérifié σ saisi et non saisi, dans les trois méthodes et aux deux dates ; absent de tout résultat refusé.

## 4. Affirmations de fond contestées

1. **Q4 (point 1) et point 6 : « volumes de même définition que la mesure de volume du SCR ».** À remplacer par « flux du système de péréquation traités comme dans la mesure de volume ». L'erreur vient de mon avis. C'est une précision de Q4, non une autre option : **à signaler au mainteneur**, qui l'a acceptée sous les mots « volume défini comme dans le SCR ».
2. **« la borne est de −46 % […] et de −12,3 % […], quel que soit T ».** Vrai seulement pour **T de 5 à 9**. Dès T = 10, c = 1 et l'effet est nul. L'ADR se contredit avec son propre tableau.
3. **Q3 et point 6 : « années fournies »**, à lire « années retenues dans le calcul ». Même décision, formulation exacte.

**Nuance de preuve, sans contestation** : « 12 cas sur 12 » couvre 3 méthodes × (XIV-1 `FALSE`, II-1 non déclarée, II-1 `TRUE`, XIV-2 `TRUE`), au 31.12.2026, à B = 99. Le tableau de la condition 4.1.0 y range aussi `FALSE` hors XIV-1, que je n'ai pas mesuré.

Le reste du fond me paraît exact, dont la lecture adverse « écartée par décision », la condition 4.1.0 et le cas (c) de l'ADR 0023 non atteint.

## Retour

- **Statut** : `complet` sur la relance.
- **Résultat** : texte de l'avertissement corrigé et validé ; S-2 à S-6 acceptés ; critères 22 à 26 acceptés, 27 à reformuler ; trois corrections de l'ADR.
- **Preuves**
  - **Vérifié** : ADR 0024 lu en entier ; art. 147, § 3, 5 et 6, au consolidé du 14.11.2024 ; affichage « -0,0000 » exécuté ; titre du tableau « Parametre standard remplace » lu dans `app.R` et `R/display_helpers.R`.
  - **Non vérifié** : le texte n'a pas été exécuté dans le moteur ; code de `coder-approfondi` non lu.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : mainteneur, S-6, et prise d'acte de la précision de Q4.
- **Critères déclenchés** : aucun désaccord de fond avec `architect`. S-1 est réglé.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : transmettre tout de suite à `coder-approfondi` le texte du § 1, le placement et le piège du −0 ; faire corriger par `architect` les trois points du § 4 et les critères 18, 23, 24 et 27.
