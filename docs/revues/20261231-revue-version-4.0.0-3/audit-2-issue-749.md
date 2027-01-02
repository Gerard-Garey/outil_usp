# Audit léger de #749 (commit `f3671529`, `R/engine.R` md5 `24daec703d0d5fb699e14cceff8c266b`)

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur, quatre mineurs. Aucun n'impose de changer le diff avant le visa : il peut entrer tel quel. Essais dans `/tmp/claude-0/s/133555905580/scratchpad/aud749/` ; rien d'écrit ailleurs.

## Constats (tous mineurs)

**M1. Attribut périmé : une colonne masquée peut échapper en appel direct.**
- **Emplacement** : `R/engine.R:9510` et `9685` (`intersect(masquees, …)`) ; attribut posé à `R/engine.R:13218`.
- **Scénario et mesure** (`esc.R`) : classeur de XlsxWriter, `yt` (C) à `width="0"`.
  - Tableau tel que rendu : refus, comme voulu.
  - Après `d$t <- NULL` : l'attribut reste à 3 alors que `yt` est passée en 2. Le tableau est lu et σ_USP = 0,1198444416, sans message.
- **Sens inverse** (`stale.R`) : colonne de notes masquée en A, puis retirée par `<- NULL`. La colonne `t`, visible, est dite masquée : refus à tort.
- **Portée** : appel sans Shiny seulement. Les quatre appels d'`app.R` (l. 377, 406, 1657, 1689) passent le tableau tel quel. Le danger est écrit dans l'en-tête d'`engine_lire_xlsx()`.
- **Ce que cela établit** : le cas « une colonne masquée pourrait échapper », que `coder` disait déduit et non essayé, est maintenant mesuré.
- **Correction possible, non exigée** : garder les noms reçus avec les positions, et refuser si `names(df)[positions]` ne leur correspond plus. À défaut, le texte README proposé suffit, à condition d'y dire qu'une colonne masquée peut alors être lue.
- **Qui tranche** : `actuary` (question 1). Changer le code changerait le md5 et ferait refaire le tableau.

**M2. Deux formes XML forgées que LibreOffice masque et que l'outil lit encore.**
- **Emplacement** : `.xlsx_controler_masquage()`, `R/engine.R:12486` et suivantes.
- **Mesure** (`gen.py`, `lire.R`, puis réenregistrement par LibreOffice 24.2.7.2) :

| Forme | Outil | LibreOffice |
|---|---|---|
| `<cols>` placé après `</sheetData>`, colonne C masquée | lu, 10 années | colonne 3 masquée |
| `<row r="2" hidden="1"/>` vide, juste avant la vraie `<row r="2">` | lu, 10 années | ligne 2 masquée |

- **Portée** : aucun écrivain essayé ne produit ces formes. Une fois réenregistrés par LibreOffice, ces deux classeurs sont refusés.
- **Correction** : aucune dans le code. Une phrase dans les limites du § A.8 si `actuary` le juge utile.

**M3. Le rattachement de la cellule à la balise `<row>` qui la contient n'est pas protégé par un test.**
- **Emplacement** : `tests/unitaires/test_controles_entree.R`, bloc #749 ; code visé : `rg <- findInterval(cc$deb[k], j$deb[r])`.
- **Mesure** : j'ai remplacé cette ligne par le numéro de ligne tiré de la référence. `test_controles_entree.R` donne toujours 571 ok sur 571, car toutes ses feuilles ont des `<row>` contiguës depuis la ligne 1.
- **Le code est juste** (`trou.R`, lignes 1, 5 masquée et 7) : refus, « ligne(s) 5 ». La version altérée lève « missing value where TRUE/FALSE needed ».
- **Correction suggérée** : une assertion avec des lignes absentes du fichier. Elle peut venir dans un commit `tests:` ultérieur, sans toucher au moteur ni au tableau.

**M4. README muet tant que le texte proposé n'est pas posé.** « Usage sans Shiny » ne dit rien du refus des lignes masquées ni de l'attribut. `coder` l'a déclaré et a fourni le texte. À poser avant la sortie du brouillon, avec `CONTEXT.md` et l'annotation de l'ADR 0020.

Critère de l'ADR 0018 : les quatre portent sur la branche. M1 a un effet mesuré sur σ_USP, mais hors du chemin de l'application et documenté dans le code.

## Points recherchés

- **Ligne ou colonne masquée qui échappe** : rien chez openpyxl 3.1.5, XlsxWriter 3.3.5 ni LibreOffice.
  - Refusés comme voulu : ligne masquée, plan replié, groupe de colonnes masqué, `width="0"`, `set_default_row(0)`, attribut sur plusieurs lignes, `ht="&#48;"`, `ht="1e-400"`, `width="-0"`, deux blocs `<cols>`.
  - Restent M2 et `<col hidden=1>` sans guillemets : lu comme avant. Ce n'est pas du XML ; LibreOffice n'en tire aucun tableau lisible. À laisser.
- **Refus à tort d'un classeur ordinaire** : aucun sur mes 34 classeurs, essayés d'origine puis réenregistrés par LibreOffice.
  - Lus à l'identique : volets figés, ajustement des colonnes, filtre non appliqué, tableau, plan ouvert, `hide_unused_rows`, colonnes vides masquées, style sur toutes les colonnes, `constant_memory`, ligne stylée vide masquée.
  - Le masquage non lu (colonne de notes) n'ajoute que l'attribut.
- **Motif antérieur qui change** : aucun à l'admission, R13 étant bien la dernière règle. Un classeur jusque-là refusé à l'interprétation peut changer de motif ; c'est voulu, et c'est le § 3 du tableau.
- **`.xlsx_valeurs()` et l'ancien assemblage** : `identical()` sur huit cellules forgées, par masque logique et par rangs. Elles couvrent `str`, `s`, indice hors table, `inlineStr`, nombre à blancs, booléen, cellule vide et `<v></v>`.
- **Coût** :

| Essai | Avant | Après |
|---|---|---|
| Lecture de 20 000 lignes (60 000 cellules) | 12,0 s | 12,1 à 12,7 s |
| Lecture de 60 000 lignes (180 000 cellules) | 35 à 37 s | 35 à 36 s |

  R13 seule, sur son chemin long : 3,5 s pour 240 000 cellules. La part de R13 reste dans le bruit de la mesure.
- **Solidité du tableau** :
  - Relancé sur la copie : `CONTROLES OK`. Seules diffèrent la commande, la ligne HEAD et la durée.
  - Les md5 cités (moteur, chargeur, `outils_tests.R`, script) sont ceux du commit. Le moteur d'avant est bien `62876914…`.
  - Tableaux vides ou presque vides refusés, décomptes attendus fixés, 15 cas négatifs exécutés avec comparaison exacte des motifs, témoins non altérés sans motif.

## Points de contrôle

- **Correction** : conforme à `actuary-5`, partie A. Les écarts 1 à 4 déclarés par `coder` sont justifiés. L'écart 2 (`<col>` de forme non lue et bornes illisibles : refus) est prudent.
- **Architecture** : tout est dans `engine.R`, sans dépendance nouvelle ; `app.R` est inchangé.
- **Reproductibilité** : aucun tirage nouveau, `.rds` non touchés.
- **Traçabilité** : `.tex` non modifié (`docwriter` ensuite). La surface d'impact est listée. L'avis de ne pas écrire « R13 » au document est à suivre.
- **`detail` ou `reference` du registre des tests** : aucun touché.

## Vérifications exécutées

| Contrôle | Résultat |
|---|---|
| 6 fichiers unitaires ciblés (contrôles d'entrée, application partie 2, `outdec`, CSV, en-têtes du triangle, intégrité) | 1175 assertions, 1175 ok ; volets `openxlsx` et `zip` sautés, paquets absents |
| `test_reproductibilite.R` | 7 cas, 0 échec, écart maximal 0 |
| `concordance_doc_moteur.R --strict` | 0 écart |
| Tableau #749 refait | identique hors provenance |
| 6 mutations du moteur | 5 détectées, 1 survivante (M3) |

Non fait : la batterie complète et le relevé #702, laissés à la session comme demandé.

## Questions pour `actuary`

1. Attribut périmé (M1) : la mise en garde écrite suffit-elle, maintenant que l'échappement est mesuré, ou faut-il une garde par les noms ?
2. Les deux formes forgées de M2 méritent-elles une phrase dans les limites du § A.8 ?

`actuary-6-validation-749.md` était déjà présent, non suivi, dans le dépôt d'origine. Je ne l'ai pas lu : il répond peut-être à ces questions.
