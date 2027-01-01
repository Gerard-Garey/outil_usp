# Relecture bornée : #770, #772 et question d'`audit` sur #764

**En bref**

| Point | Verdict | À faire |
|---|---|---|
| (1) #770, information « Aucune colonne t » | **Validé**, texte à garder mot pour mot | rien ; les deux doutes du codeur sont levés |
| (2) #772, B(2)(e) et virgule | **Validé** | rien |
| (3) #764, formule matricielle | **Limite à écrire en une phrase**, pas de code | à joindre au texte de #764 (`docwriter`) ; accord du mainteneur |

Arbre relu : `588a9a28` + `1-770`, `2-769`, `3-772`. Les md5, contrôlés avant les mesures et à la fin, sont ceux du brief : `R/engine.R` `7de1b82b34770ee2c8bc5d91e3c87927`, `app.R` `1ac975a33364d9043f58f3a8b2d4d50d`.
Le point 3 est mesuré sur un autre clone, `588a9a28` + `lotB/1-764.patch` (`R/engine.R` `c7ca0fb16bbbb58f39a1edbf938a860b`). Je n'avais pas de md5 attendu pour celui-ci.

## 1. #770 : information à l'import

J'ai lu une trentaine de tableaux : CSV, classeurs openpyxl, data.frames. Le texte posé est celui de l'avis `actuary-8`, § 2. Dans tous les cas acceptés où il s'affiche, σ_USP reste 0,1114524114, sauf le fichier d'une seule année, que le calcul refuse.

**Doute 1, « 1 ( ) » : ne rien changer.**
- Le cas n'arrive que pour un CSV dont l'en-tête est une espace **entre guillemets**. Une espace sans guillemets, ou dans un classeur, donne « 1 (sans en-tete) ».
- La position désigne la colonne sans ambiguïté.
- Élargir `.entete_absent()` changerait aussi la règle de retrait des colonnes vides, pour un gain nul.

**Doute 2, `write.csv` avec noms de lignes : l'information est juste et utile.** La colonne 1 n'est pas lue et les années ne sont pas contrôlées.
- Des noms de lignes 2015 à 2022 sont bien des années : le conseil s'applique.
- Des lignes inversées (noms 8 à 1) passaient sans message ; elles sont maintenant signalées.
- Avec une colonne `t` en plus des noms de lignes : aucune information, comme voulu.
- `write.table(sep = ",")` est refusé avant, par le contrôle du nombre de valeurs.

**Le conseil final tient.** Une fois la colonne titrée `t` :
- un total nommé « Total », une année manquante ou des libellés « 2015/2016 » sont refusés ;
- un ordre inverse est rangé et signalé.

**Trois imperfections mineures, sans effet sur un résultat : je conseille de les écarter.**
- Un vrai en-tête « V1 » ou « X1 » en colonne 1 est cité « sans en-tete ». C'est le seul cas où le texte est littéralement faux. C'est la convention générale de l'outil, et la position reste juste.
- Un fichier d'une ligne donne « Les 1 lignes… 1 annees ». Le calcul le refuse ensuite (5 années au moins).
- Les caractères invisibles sont cités échappés (`\t`, `\u00a0`), ce qui est plutôt utile.

**À savoir, hors du texte :** le contrôle de `t` porte sur la numérotation. Si l'on titre `t` de simples numéros de ligne 1 à 9 dont le 9e est un total, la série est acceptée sans information (σ_USP 0,0905670084). Le texte dit bien « si une de ces colonnes porte les annees », donc il n'est pas faux. `docwriter` peut l'ajouter à la limite m-3, déjà retenue (série sans années suivie d'un total).

## 2. #772 : aide de saisie

**Phrase sur B(2)(e) : validée.**
- Elle calque l'annexe XVII, B(2)(e). Le texte est identique dans les consolidations du 14.11.2024 et du 30.1.2027, donc la phrase vaut aux deux dates.
- « Pour le risque de prime » est nécessaire, car le paragraphe est commun aux deux méthodes lognormales. Dans l'annexe XVII, les « sinistres catastrophiques » n'apparaissent qu'en B(2)(e).
- Les tests vérifient que la phrase est absente de l'aide du triangle.
- « L'outil ne le verifie pas » est exact : aucune occurrence de « catastroph » dans `R/engine.R`.
- Elle concorde avec le document (`doc_tests_usp.tex`, l. 6820-6822).

**Phrase sur la virgule : validée.** Mesurée dans l'application lancée, sous Chromium :

| Navigateur | « 110,5 » | « 110.5 » |
|---|---|---|
| anglais | **1105**, transmis tel quel | 110.5 |
| français | 110.5 | 110.5 |

Le remède « taper un point » marche donc dans les deux langues. Firefox et Safari ne sont pas mesurés. La phrase ne nomme pas Chromium, mais l'imprécision est sans danger puisque le conseil est bon dans tous les cas mesurés.

## 3. #764 : formule matricielle sans valeur en dernière ligne

Classeurs à matrice `A2:C9`, lus avec le correctif #764 :

| Classeur | Lecture |
|---|---|
| openpyxl, jamais calculé | refusé (motif de #764, A2) |
| Calculé par LibreOffice | juste, 8 années, 0,1114524114 |
| Le même, réécrit par openpyxl | refusé (A2) |
| XlsxWriter, cinq formes | import ou calcul refusé : il écrit 0 dans les autres cellules, ou la plage réduite à une cellule laisse `xt` et `yt` vides |
| Forgé, ligne du milieu sans valeur | refusé (ligne vide intercalée) |
| **Forgé, dernière ligne sans valeur ou absente** | **7 années, 0,1018180583, aucun message** |

**Avis : aucun code, une phrase dans le document.**
- Aucun des trois logiciels essayés n'écrit cette forme. Excel n'est pas vérifié.
- La détecter obligerait à comparer la plage `ref` de la formule aux cellules présentes, soit une règle de plus pour un fichier fabriqué à la main.
- Ne rien écrire serait gênant : le document dira que toute formule sans résultat est refusée, or les cellules secondaires d'une matrice n'ont pas de balise `<f>`. L'affirmation serait trop large pour une pièce du dossier.

**Ce que le document doit dire** (je ne dicte pas la phrase) :
- le refus porte sur les cellules qui portent elles-mêmes la formule ;
- dans une formule matricielle, seule la première cellule la porte ;
- si les autres sont sans valeur en dernière ligne, l'année manque sans message ;
- cette forme n'a été obtenue avec aucun des logiciels essayés.

**Décision** : ce mineur touche σ_USP, donc la session ne peut pas le trancher seule. Il lui faut une ligne dans la question de fin de branche. L'accord « Tout écrire » du mainteneur ne citait pas ce cas.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : (1) validé ; (2) validé ; (3) limite à écrire, sans code.
- **Preuves**
  - *Vérifiées par exécution* : tous les fichiers ci-dessus, l'aide affichée et la saisie dans l'application lancée, le texte des deux consolidations. Scripts et classeurs dans `/tmp/claude-0/s/692414190370/scratchpad/actA/` :
    - `m1.R`, `x1.py` et `m1.log` pour #770 (`m1.log` ne contient que la partie CSV et data.frame, sa partie classeurs étant un échec de chemin relatif ; j'ai relancé `m1.R` avec des chemins absolus, sortie non enregistrée) ;
    - `x3.py`, `m3.R`, dossiers `x3/` et `x4/` pour #764 ;
    - `ext.py` pour le règlement.
  - *Lues, non réexécutées* : la batterie du codeur (`lotA/unit.log`) : 6 391 assertions, 1 échec, celui du relevé de #702, annoncé dans les consignes communes. Je n'ai relancé aucun test unitaire.
  - *Hypothèse* : Excel enregistre une valeur dans chaque cellule d'une matrice.
  - *Non vérifié* : classeurs écrits par Excel ; Firefox et Safari ; point 3 sur un triangle ou un trapèze (mesuré sur une série seulement).
- **Informations manquantes** : aucune qui bloque.
- **Décisions non résolues** (mainteneur) : la limite du point 3.
- **Critères déclenchés** : aucun. Pas de désaccord avec `audit` : j'obtiens le même constat.
- **Constats hors périmètre** : `engine_lire_donnees_csv()` reçoit mal une `data.table` et lève l'erreur R « invalid argument type ». Le moteur d'avant fait de même : ce n'est pas une régression. Critère ADR 0018 : aucun (erreur levée, pas de résultat faux).
- **Texte fourni** : aucun passage dicté.
- **Prochaine action** : intégrer #770 et #772 tels quels pour ce qui relève de cette relecture (je n'ai pas examiné #769), puis ajouter la ligne du point 3 à la question de fin de branche.

J'ai lancé puis arrêté une seule application ; aucun autre programme touché, rien écrit dans le dépôt.
