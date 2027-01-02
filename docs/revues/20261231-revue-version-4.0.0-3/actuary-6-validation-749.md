# #749 : validé avec réserves. Le visa peut être demandé sur ce code et ce tableau, dès que `audit` aura conclu sans constat bloquant ou majeur.

Les deux réserves portent sur les phrases proposées pour le README et `CONTEXT.md`, pas encore écrites. Aucune ne touche `R/engine.R` (md5 `24daec703d0d5fb699e14cceff8c266b`) ni le tableau. Commit lu : `f3671529`.

## 1. Tableau avant / après : validé, à commiter tel quel

**Refait** par la commande du script : `CONTROLES OK`. Seules quatre lignes de provenance diffèrent : commande, HEAD, durée. Aucune ligne de résultat ne change.

**Revérifié avec mes propres classeurs**, écrits par openpyxl et XlsxWriter, sans l'écrivain interne ni le script du tableau :

| Classeur | σ_USP avant | Après | σ_USP des données visibles |
|---|---|---|---|
| Trapèze 8 × 6, lignes 2 et 3 masquées | 0,04757970671 | refusé, lignes 2, 3 | 0,05883545468 |
| Triangle 8 × 8, j6 et j7 masquées | 0,04977646129 | refusé, colonnes H, I | 0,04757970671 |
| Triangle, colonne `i` ou dernière ligne masquée | 0,04977646129 | refusé | sans objet |
| Primes, 2 années masquées | 0,1198444416 | refusé | 0,1114524114 |
| Réserve n° 1, même classeur | 0,1172444416 | refusé | 0,1073524114 |
| Primes, 8 lignes d'un autre segment masquées | 0,1985377623 | refusé | 0,1114524114 |
| Séries : en-tête, `t` ou `yt` masqué ; `width="0"` écrit par XlsxWriter | 0,1114524114 | refusé | sans objet |
| Colonne de notes masquée ; `zeroHeight` de XlsxWriter | 0,1114524114 | 0,1114524114 | sans objet |

- La valeur 0,1985377623, que la spécification donnait comme « non refaite », est donc vérifiée.
- Deux de ces classeurs, réenregistrés par LibreOffice 24.2, sont refusés de même : lignes 2 et 3 masquées, et j6 et j7 masquées.
- **Remède du motif vérifié pour une dimension nulle** : LibreOffice réenregistre `ht="0"` en `ht="15"`, et `width="0"` en `width="11.53"`. Le classeur est alors lu.
- **Chaque ligne est expliquée.** Les refus nouveaux viennent soit d'une valeur masquée qui était lue, soit d'une forme illisible. Le cas « note seule » change de motif seulement.
- Aucune référence, p-value ni verdict ne change pour un classeur encore lu.

**Tests** : `test_controles_entree`, `test_outdec` et `test_application_partie_2`, 958 assertions, 958 ok. Les volets `zip` et `openxlsx` sont sautés, faute de ces paquets.

## 2. Écarts déclarés par `coder` : tous acceptés

1. **`<row>` enfants directs de `<sheetData>` seulement** : accepté. C'est la ligne « qui contient la cellule » de la spécification.
2. **`<col>` de forme douteuse et de bornes illisibles : refus** : accepté. L'outil ne sait ni si elle masque, ni ce qu'elle couvre. Essayé avec `<col max="3" hidden="TRUE"/>` : refus. La même forme sur des colonnes vides est lue.
3. **`min` ou `max` répété ou préfixé sur une colonne masquée : refus** : accepté, même raison qu'une borne absente.
4. **Lecture de l'attribut en deuxième instruction** : accepté. Elle précède toute conversion ou sélection, et c'est ce qu'exigeait `architect`.
5. **Tableau dans `docs/tableaux/`** : accepté.

## 3. Réponses aux deux questions

**Attribut périmé : l'écrire suffit, sans changer le code.** Le cas « déduit, non essayé » est maintenant mesuré, dans les deux sens :
- colonne `note` masquée puis retirée par `df$note <- NULL` : une autre colonne est refusée à tort ;
- `yt` masquée, `note` visible retirée : **le tableau est lu sans refus**, σ_USP = 0,1114524114. `df[["note"]] <- NULL` et `within(df, rm(note))` gardent de même un attribut périmé.

Pourquoi l'écrire suffit :
- L'application n'est pas exposée : elle passe le tableau tel quel (`app.R`, l. 377, 406, 1657, 1689).
- La conséquence est la même que celle d'une sélection de colonnes, qui perd l'attribut et qu'aucun contrôle ne peut voir. Corriger un seul des deux cas donnerait une fausse assurance.
- Correction la plus simple si le mainteneur en voulait une : garder aussi le nombre de colonnes lues, et refuser un tableau qui en a moins. Je ne la recommande pas.

**`<col hidden=1>` sans guillemets : laisser.** Essayé :
- L'outil lit 0,1114524114, avant comme après.
- LibreOffice ouvre une feuille vide : aucun utilisateur n'y voit les données.
- Le moteur traite déjà de même `<sheet state=hidden>`, que LibreOffice refuse d'ouvrir.
- Dans `<row>`, la forme est refusée, avant comme après.
- Il faut un fichier fabriqué à la main. Comportement d'Excel non vérifié.

## 4. Motifs posés dans le code : validés

Texte dicté par `actuary-5`, relu ici dans son contexte.
- Les trois textes sont ceux du § A.5, mot pour mot. Ils sont justes, nomment les lignes ou colonnes et donnent un remède qui marche.
- Ils ne conseillent pas d'export CSV, ce qui serait faux.
- Les commentaires de R13 séparent bien le mesuré (LibreOffice, XlsxWriter) du non essayé (Excel).
- **À porter au document par `docwriter`** (ce n'est pas une réserve) : le motif invite à « supprimer celles qui ne doivent pas être lues ». Écarter une année est un choix de données, à documenter (règlement délégué 2015/35, art. 219 § 1 e), relu dans la consolidation du 14.11.2024).

## 5. Phrases proposées : réserves, toutes en une fois

**R1, README.** Le texte est juste mais incomplet. Doivent être vrais :
- la conséquence est dite : si l'attribut est perdu ou faux, une colonne masquée peut être lue sans refus, ou une autre refusée à tort ;
- `df$note <- NULL` et les sélections citées sont des exemples, non une liste complète (`transform()` perd aussi l'attribut) ;
- pour le CSV, la conséquence est dite : des lignes masquées dans le tableur peuvent être dans le fichier et sont alors lues sans message ;
- les deux formes de refus sont distinguées : erreur `usp_refus_lecture` pour les lignes et la forme non lue, motif d'`erreurs` pour les colonnes ;
- le refus d'un masquage de forme non lue est cité.

**R2, `CONTEXT.md`.**
- « Lecteur interne de classeur » : seules les colonnes masquées **qui portent une valeur** sont transmises. La phrase proposée dit « les colonnes masquées », ce qui est trop large.
- « Refus motivé de lecture » : justes sur le fond. La phrase sur les colonnes doit précéder « Liste à jour : … », qui clôt l'entrée.
- « R0 à R13 » : juste.

## 6. Ce que la question de visa doit dire au mainteneur

> **Ce qui change.** Un classeur dont une ligne remplie, ou une colonne que l'outil lit, est masquée, filtrée, repliée ou de dimension nulle sera refusé. Le message nomme les lignes ou colonnes et dit quoi faire. Aujourd'hui, ces valeurs entrent dans le calcul sans message.
>
> **Ce que cela corrige.** Deux années masquées en primes : l'outil rend 0,1198 alors que les données visibles donnent 0,1115. Deux lignes masquées d'un trapèze : 0,0476 au lieu de 0,0588, donc un paramètre trop bas.
>
> **Ce que cela coûte.** Des classeurs justes, mais en partie masqués, donnaient le bon σ_USP et seront refusés aussi : ligne d'en-tête masquée, colonne `t`, `yt` ou `i` masquée. Il suffit de les afficher et d'enregistrer.
>
> **Deux précisions sur la règle retenue en séance.**
> 1. Le réglage « lignes masquées par défaut » (`zeroHeight`) n'est pas refusé : il ne cache que des lignes vides, et le refuser rejetterait des classeurs corrects.
> 2. Une ligne ou une colonne de dimension nulle est refusée, bien que LibreOffice l'affiche : par prudence, Excel n'ayant pas été essayé.
>
> **Ce qui ne change pas.** Les 38 classeurs du dépôt et les exports de l'outil donnent les mêmes résultats. Une colonne de notes masquée reste sans effet.
>
> **Ce qui reste possible.** Un CSV tiré d'une feuille filtrée peut contenir les lignes masquées, sans que l'outil le voie. Aucun classeur enregistré par Excel n'a été essayé.
>
> **Donnez-vous votre visa** à ce tableau (`docs/tableaux/20261231-issue749-lignes-colonnes-masquees.md`) et au moteur de md5 `24daec70…` ?

## Retour

- **Statut** : `complet`.
- **Résultat** : validé avec réserves (R1, R2). Code, motifs et tableau validés sans réserve.
- **Preuves**
  - *Vérifiées par exécution* : tableau refait ; 28 classeurs construits par moi, dont 9 aussi réenregistrés par LibreOffice 24.2, lus par les deux moteurs ; 14 manipulations du tableau lu ; 958 assertions. Scripts dans `/tmp/claude-0/s/133555905580/scratchpad/act2/v/` (`forge.py`, `ess.R`, `e3.R`, `e4.R`).
  - *Vérifiées par lecture* : diff de `f3671529`, spécification, avis d'`architect`, #749, art. 219.
  - *Hypothèse* : Excel marque par `hidden` les lignes filtrées et repliées.
  - *Non vérifié* : tout classeur d'Excel ; volets de test `zip` et `openxlsx` ; mutations et coût mesurés par `coder`, non refaits.
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** : visa du mainteneur (§ 6).
- **Critères déclenchés** : changement de résultat, des σ_USP rendus devenant des refus. Pas de désaccord avec `coder` ni `architect` ; rapport d'`audit` non lu.
- **Constats hors périmètre** : `<sheet state=hidden>` sans guillemets est lu sans refus, avant comme après ; critère de tri « aucun » (XML mal formé, que LibreOffice n'ouvre pas).
- **Texte fourni** : seule la question de visa du § 6 est de ma main. R1 et R2 disent ce qui doit être vrai, sans dicter la phrase.
- **Prochaine action** : attendre `audit`, puis demander le visa. Ensuite, un seul commit avec le relevé #702, après la batterie complète au md5 final, que `coder` déclare non faite. README et `CONTEXT.md` écrits selon R1 et R2, puis l'annotation de l'ADR 0020.
