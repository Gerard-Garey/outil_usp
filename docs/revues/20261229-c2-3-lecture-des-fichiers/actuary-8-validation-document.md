> *Rédigé par l'agent `actuary` (IA), le 29/12/2026. Branche C2-3 (PR #743), lecture seule sur le clone `revue-actu`. Rien n'a été écrit dans le dépôt.*

# Validation du diff du `.tex` et revue finale de fond, branche C2-3 (#717 à #721, mineur 4 m-5 de #736)

Moteur exécuté : `R/engine.R` md5 `9856af1a5ff78912da4859c8cf736a16`, R 4.3.3, locale `C.UTF-8`. Marques : **[V]** mesuré ou lu par moi aujourd'hui, **[A]** repris d'une pièce de la branche, **[NV]** non vérifié.

## Verdict : validé avec réserves (une seule, R-1)

| Objet | Verdict |
|---|---|
| Diff de `doc_tests_usp.tex` | validé, sauf R-1 : une limite manque (question H-1) |
| `docs/suivi-documentation/I.md` et `IV.md` | validé |
| ADR 0020, annotation du 29/12/2026 | validé |
| `CONTEXT.md`, deux entrées | validé |
| `README.md` | validé ; une inexactitude mineure (m-1) |
| H-1 | **d'accord pour l'écarter du code**, à condition d'écrire la limite (R-1) |

## Réserve R-1 : une balise `<sheet>` sans relation est passée sans refus, et le document laisse croire le contraire

**Passages.** Section `sec:controles` :

- « *Contrat de forme du classeur* » : le contrôle « n'admet qu'une liste fermée de formes et refuse toute autre forme, sans valeur devinée » ;
- règle « *Désignation de la feuille lue* » : elle énumère les formes refusées parce qu'elles feraient lire une autre feuille. Elle dit même qu'une relation `<RelationshipX`, ignorée, ferait lire « sans message la feuille suivante ».

**Défaut.** Un lecteur en conclut que ce danger est écarté, ce qui n'est pas le cas quand le `r:id` ne correspond à aucune relation. Mesures [V] :

| Classeur forgé, `r:id="rId99"` sur la première feuille | Résultat |
|---|---|
| deux feuilles visibles, « Donnees » (104,2) puis « Ancien » (904,2) | « Ancien » lue sans refus : σ_USP = 0,4756915273 au lieu de 0,1114524114 ; seul signal, l'attribut `feuille_lue` |
| une seule feuille | erreur ordinaire « aucune feuille trouvee » |

La cause est la ligne `if (!length(l)) next` de `.xlsx_fichier_feuille()`. L'affirmation est fausse sur le code, et le σ_USP faux est connu de nous : la limite doit être écrite.

**Ce qui doit être vrai après reprise** : le document dit que cette forme n'est pas refusée, ce qui est lu alors, et ce qui la signale.

**Texte proposé**, à insérer dans la règle « Désignation de la feuille lue », juste avant « La feuille retenue doit ensuite être visible~: » :

```latex
Limite~: une balise \code{<sheet>} dont l'attribut \code{r:id} ne correspond à aucune relation
n'est pas refusée~; elle est passée, et la feuille de calcul suivante est lue (classeur forgé de
deux feuilles~: $\sigma_{\mathrm{USP}} = 0{,}4757$ au lieu de $0{,}1115$, mesuré). Seul le nom de
la feuille lue la signale. Aucun classeur mesuré, hors ceux qui ont été forgés, ne porte cette forme.
```

C'est un **texte dicté** : une autre consultation que celle-ci doit le relire dans son contexte (règle 9).

## H-1 : accord pour l'écarter, sans issue

- **Gravité mineure.** La forme est invalide et suppose un fichier forgé ou abîmé à la main. Une altération accidentelle de l'archive est désormais arrêtée par la somme de contrôle.
- **Les autres lecteurs ne la lisent pas non plus [V].** openpyxl 3.1.5 s'arrête (`KeyError 'rId99'`). LibreOffice 24.2 montre une première feuille vide.
- **Le défaut est antérieur à la branche [A]**, et la feuille lue est maintenant nommée à l'import.
- **Critère à consigner.** H-1 remplit **E1** de l'ADR 0018 (σ_USP faux possible). Il ne s'écarte donc pas par la règle permanente, mais par la règle temporaire E-29/12 (sélectivité), qui exige une gravité majeure. La ligne de la PR doit le dire ainsi.

## Points d'attention du brief

| Point | Constat |
|---|---|
| Fautes de CSV qui se compensent | écrit et juste [V] |
| Ligne 1 sans en-tête : progression arithmétique, cellule non numérique | écrit et juste [V] |
| Colonne d'années titrée avec un chiffre, ou non consécutive | écrit et juste [V] ; voir m-2 et m-3 |
| Triangle carré transposé | écrit et juste [V] ; trapèze transposé refusé par D(2)(e) [V] |
| Seules les parties lues vérifiées | écrit et juste [V] : octet changé dans les styles, σ_USP inchangé |
| `&#13;` refusé par précaution | écrit comme précaution, sans prétendre protéger d'une valeur fausse connue ; ADR, `CONTEXT.md` et document concordent |
| Excel | rien d'affirmé : « non mesuré » partout |
| KB 77295 | absente du `.tex`, de l'ADR, de `CONTEXT.md` et du `README.md` [V] ; reste dans `actuary-1-avis-717.md`, avec la mention qu'elle n'a pas été lue dans sa version officielle |
| Refus de fichiers justes (jours cumulés, note de deux lignes, feuille masquée voulue) | écrits, sans excès |

## Chiffres remesurés (tous [V])

Réglages : B = 99, graine 20260831, segment II-1, date de référence 31/12/2026.

| Cas | Mesuré | Document et suivi |
|---|---|---|
| jeu de contrôle | 0,1114524114 | 0,1115 |
| note `5" tuyau` lue par `read.csv` | 0,08881703045, cinq années | 0,0888 |
| fautes compensées, ligne `6,121,28,70.22` | 0,2374038679 | 0,2374 |
| trapèze de contrôle | 0,04757970671 | 0,0476 |
| trapèze sans en-tête, progression arithmétique, ou cellule vide en ligne 1 | 0,05167421864 | 0,0517 |
| trapèze, colonne `annee1` | 0,05890347502 | 0,0589 |
| trapèze, `annee` non consécutive (2015, 2017 à 2023) | 0,05888075869 | suivi : identique |
| triangle carré, puis transposé | 0,04977646129, puis 0,07428244853 | 0,0498, puis 0,0743 |
| transposé, titres 2017 à 2024 | 0,07428244853, avec l'avertissement des millésimes | conforme |
| première feuille « Ancien » à 904,2, état visible | 0,4756915273 | 0,4757 |

Autres faits rejoués [V] :

- **LibreOffice 24.2** écrit `&#10;`, `&#9;`, `&#13;` (retour chariot isolé), et `&#10;` seul pour une fin de ligne Windows.
- **openpyxl 3.1.5 avec `lxml`** écrit `&#13;` pour un retour chariot, fin de ligne Windows comprise.
- **Attribut `state`** : `Hidden` et la valeur vide sont refusés par l'outil et par openpyxl, et LibreOffice masque la feuille dans les deux cas.
- **Références admises** : un en-tête `xt&#x0A;` est lu ; `x&#10;t` est refusé en aval.
- **Archive** : un octet changé dans la feuille et une archive tronquée sont refusés.
- **Mineur 4 m-5**, contrôle neutralisé en mémoire : les formes à tabulation et à fin de ligne lisent la bonne feuille ; `<RelationshipX` et le nom coupé lisent la suivante. Le texte corrigé est exact.
- **Fichiers binaires sans octet nul** : 200 sur 200 refusés.
- **Points d'entrée** : dix-neuf appels de `.engine_point_decimal()`.
- **`concordance_doc_moteur.R --strict`** : 0 écart.

## Mieux-dire (mineurs, aucun n'exige une reprise)

- **m-1, `README.md`** (écrit par la session, non par `docwriter`). « un guillemet isolé y fait disparaître des années sans message » est inexact : pour un seul guillemet, `read.csv` émet l'avertissement « EOF within quoted string » [V]. Deux guillemets isolés font bien perdre des années sans aucun avertissement [V]. Remplacer « un guillemet isolé » par « deux guillemets isolés », ou « sans message » par « sans erreur ».
- **m-2, limite de la colonne d'années** : « avec le seul avertissement des cellules sous la diagonale » n'est vrai qu'à la lecture. Le calcul ajoute « cumul decroissant » pour sept années d'accident [V]. Écrire « avec, à la lecture, le seul avertissement… ».
- **m-3, même phrase** : des années rangées de la plus récente à la plus ancienne passent aussi (0,05926622797 [V]). Ajouter « ou décroissantes ».
- **m-4, brouillon visible en tête** : le nom de la feuille lue s'affiche à l'import, mais pas pour un classeur chargé **au démarrage**. `feuille_lue` n'est lu qu'à la ligne 1736 d'`app.R` ; `charger_ln()` et `charger_mw()` l'ignorent [V, lecture du code]. Le document dit « statut d'import », ce qui est exact. Ajouter « et non au démarrage ».
- **m-5, fautes compensées** : la colonne de note n'est pas nécessaire. `6,121,28` sous `t,xt,yt`, avec `yt` omis, donne le même σ_USP faux [V].
- **m-6, `README.md`** : ne dit pas qu'`engine_lire_xlsx()` lit la première feuille, la refuse si elle est masquée, et rend son nom dans `feuille_lue`.

Si la reprise de R-1 a lieu, m-2, m-3 et m-4 peuvent s'y joindre, car ils touchent les mêmes paragraphes. La session peut corriger m-1 seule.

## Avis de fond sur la branche

- **Sens des changements** : une valeur fausse rendue sans message devient un refus motivé (#717 à #720). Un refus inutile devient une lecture au même σ_USP que le texte en clair (#721).
- **Méthode** : aucune méthode, aucun test et aucune p-value ne sont modifiés. Aucune question de validité à T = 8 n'est ouverte.
- **Fondement** : les règles des en-têtes de triangle sont dites « précautions de l'outil, sans ancrage dans le texte », ce qui est la bonne qualification.

## Retour

- **Statut** : `complet` pour le périmètre demandé.
- **Résultat** : validé avec une réserve (R-1) ; H-1 écarté du code.
- **Preuves** :
  - *vérifié* : mesures [V] ; scripts `a.R`, `c.R`, `d.R`, `g.py`, `g2.py` dans `/tmp/claude-0/s/743482382977/scratchpad/revue-actu-essais` ;
  - *hypothèses* : aucune altération accidentelle ne produit la forme de H-1 avec une somme de contrôle juste ;
  - *non vérifié* : comportement d'Excel ; double casse d'une partie sous Windows ; admission de `&#13;` en mémoire (mesure d'`actuary-7`, non rejouée) ; formules à retour chariot réenregistrées par LibreOffice ; compilation du PDF ; les 38 classeurs du corpus, non relus un à un.
- **Informations manquantes** : un classeur écrit par Excel.
- **Décisions non résolues** : aucune pour le mainteneur. La session consigne H-1 dans la PR, avec le critère E1 et la règle E-29/12.
- **Critères déclenchés** : aucun désaccord avec `audit` ni avec un ADR. H-1 touche σ_USP, sans changement de résultat dans la branche.
- **Textes dictés par cette consultation** : R-1 (`.tex`), à faire relire par une autre consultation. m-1 à m-4 sont des indications de mots, à relire de même si elles sont reprises telles quelles.
- **Constats hors périmètre** :
  - H-1 : critère E1, mineur, antérieur, à écarter ;
  - m-4 côté application (nom de la feuille absent au démarrage) : critère « aucun », mineur, à écarter ; les données chargées restent affichées dans la grille.
- **Prochaine action recommandée** : une reprise de `docwriter` bornée à R-1 (m-2 à m-4 au choix), relue sur son diff par une autre consultation ; m-1 corrigé par la session ; puis compilation du PDF.
