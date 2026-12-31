**Sonde** (dernière phrase de ma fiche, de mémoire) : « Tu as terminé quand chaque paragraphe du périmètre a un verdict ; en revue de version, étape 2, quand chaque source attribuée est lue et chaque décision recensée ; étape 4, quand chaque décision attribuée porte un verdict et que la matrice est rendue. »

# #755 : relecture en place de l'aide de saisie des réserves

**Verdict : conforme.** Aucune réserve : le texte peut entrer tel quel. Une observation facultative, hors périmètre, figure en fin de rapport.

**Objet relu**
- `755.patch` (md5 `ccdaa30e982c61b466240408f0413458`), appliqué sans conflit sur un clone de `8d6f2ac7`.
- `output$aide_donnees`, lu en entier (l. 1245-1276 de l'`app.R` modifié), avec le panneau des primes (l. 820-850).
- Le texte posé est identique, mot pour mot, aux deux textes corrigés de la partie B d'`actuary-5`, et se trouve à la place prescrite.

**Sources lues**
- Consolidations du 14.11.2024 et du 30.1.2027 : sections B(2), C(1)-(2) et D(1)-(2) identiques entre les deux. L'aide vaut donc quelle que soit la date de référence.
- JOUE L 12 du 17.1.2015, p. 272 et 274 en texte, p. 276 en texte et en image. C(2)(c)-(d) et D(2)(f)-(g) ont le même contenu que dans les consolidations. Ces points ne contiennent aucune formule.

## Matrice

| Élément de l'aide | Texte | Verdict |
|---|---|---|
| « x_t et y_t sont nets des montants recouvrables de la reassurance et des vehicules de titrisation » | C(2)(c), p. 274 : « les données sont ajustées pour tenir compte des montants recouvrables au titre des contrats de réassurance et des véhicules de titrisation ». « Les données » sont les montants de C(1)(a) et (b), soit y_t et x_t (C(3)(c) et (d)) | **conforme** : viser les deux séries est exact |
| « Les montants C(i,j) sont nets des montants recouvrables […] » | D(2)(f), p. 276 : « les montants de sinistres cumulés sont ajustés […] » ; C(i,j) y est défini en D(3)(d) | **conforme** |
| « conformement aux contrats en place pour les douze mois a venir » (deux fois) | C(2)(c) et D(2)(f) : montants « conformes aux contrats de réassurance et véhicules de titrisation mis en place pour fournir une couverture pour les douze mois à venir » | **conforme** : abrégé fidèle, mêmes mots que le panneau des primes et que le champ `exigence` du moteur (`R/engine.R`, l. 1361-1367) |
| « et comprennent les depenses de gestion des engagements » (deux fois) | C(2)(d), p. 274, et D(2)(g), p. 276 : « incluent les dépenses encourues pour la gestion des engagements d'assurance et de réassurance » | **conforme** : l'omission de « encourues » et de « d'assurance et de réassurance » ne change pas le sens |
| Renvois « C(2)(c) et (d) » et « D(2)(f) et (g) » | – | **conformes** : (c)/(f) pour la réassurance, (d)/(g) pour les dépenses |
| « l'outil ne le verifie pas » (deux fois) | Affirmation sur l'outil, placée hors de la parenthèse de citation, donc non prêtée au règlement | **conforme** : concorde avec le document (« Exigences de données non vérifiables par l'outil », l. 6812-6829 du `.tex`), qui cite les quatre points |

## Portée

- **Phrase affichée aussi en méthode primes : pas d'ambiguïté.** « Pour le risque de reserve 1 » ouvre la phrase et gouverne ses deux verbes et sa clausule finale. Rien ne contredit B(2)(c) (primes brutes admises), et le panneau des primes demande toujours la nature des données. Le défaut de portée de mon texte G-1 est corrigé.
- **Triangle** : la phrase ne porte que sur C(i,j), et celle de la réserve n° 1 n'y apparaît pas (branche `est_mw()`).
- **Rien n'est prêté au texte.** L'aide n'annonce ni sens de l'erreur (prudente ou non) ni contrôle de l'outil. C'est à garder ainsi, puisque `actuary-5` mesure qu'une saisie brute peut sous-estimer σ_USP.
- **CV-9 est satisfaite** : l'exigence se lit désormais avant le calcul, pour les deux méthodes de réserve.

## Observation facultative, hors périmètre, sans effet sur le verdict

- **Constat** : B(2)(f) impose aussi l'inclusion des dépenses de gestion dans les pertes agrégées des primes. Ni l'aide ni le panneau des primes ne le disent (recherche dans `app.R`). La nouvelle phrase, visible en méthode primes, ne le dit que pour la réserve n° 1. Un lecteur pressé pourrait en déduire que l'exigence ne vaut pas pour les primes.
- **Portée du défaut** : l'aide n'affirme rien de faux, et le document cite bien B(2)(f) pour les primes (l. 6823).
- **Tri ADR 0018** : aucun critère, à mon avis (silence de l'aide, pas affirmation fausse) ; mineur. Je ne propose pas d'issue.
- **Si le mainteneur voulait le couvrir** : ajouter après « retenue par l'outil) » une phrase comme « ; y_t comprend les depenses de gestion des engagements (B(2)(f)) ». Ce serait un ajout à CV-9, qui ne vise que les réserves, donc à lui soumettre et non à glisser dans #755.

## Limites

- Tests non exécutés. J'ai lu les assertions modifiées de `test_application_partie_2.R` : elles reprennent le texte posé, et vérifient l'absence de la phrase de l'autre méthode de réserve.
- La longueur de l'aide relève d'`app-review`.
- Aucun fichier du dépôt modifié. Clone de travail : `/tmp/claude-0/s/133555905580/scratchpad/reg755/depot`.

**Statut** : complet. Aucune décision à trancher, aucune issue proposée, aucun critère d'escalade.
