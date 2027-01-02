*Rédigé par l'agent `architect-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « architecture, contrats partagés, preuves et CI (C2 à C2-6) », le 31/12/2026.*

# Relecture de fond : architecture, contrats partagés, preuves et CI

Arbre relu : branche `claude/revue-version-4.0.0-3`, `R/`, `app.R` et `tests/` identiques à `main` `f6c08ce5` ; `R/engine.R` au md5 `628769146d46e15757a2a46365c1a0d4`. Aucun fichier du dépôt n'a été écrit.

**En bref.** Les 26 décisions du lot tiennent sur le fond : séparation moteur / affichage respectée, contrats de l'objet, de `plots_data` et de l'empreinte cohérents, aucune dépendance nouvelle. Trois points demandent une décision du mainteneur, tous sans effet sur σ_USP ni sur un verdict :

- **T-1** : le numéro 4.1.0 doit être confirmé au gel sur une liste des écarts qui n'existe nulle part en entier ;
- **T-2** : la preuve de compatibilité avec 4.0.0, exigée à chaque changement du moteur, n'a pas de fin prévue ;
- **T-3** : le lecteur de classeurs n'a toujours lu aucun classeur écrit par Excel, alors que la première mesure sur un tableur réel a contredit une hypothèse de son contrat.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Brief commun de l'étape 4 ; `docs/revue-de-version.md`, rubrique 1, et les 26 lignes du lot dans la rubrique 2.
- `.claude/rules/moteur.md` ; `CLAUDE.md`, « Architecture ».
- Diff `4c5423d2..f6c08ce5` de `R/engine.R` (2 131 lignes de diff), de `R/display_helpers.R` (678), d'`app.R` (1 210) et de `.github/` (382).
- ADR : 0009 (annotations du 30/12 et du 31/12), 0020 (annotation du 29/12), 0021 (annotation du 27/12), 0006 (annotation du 27/12), 0024 (première annotation du 31/12 et section « Condition de la version 4.1.0 », qu'elle modifie), 0001 (annotation du 31/12, pour D-107).
- Lecture ajoutée, pour D-88 : ADR 0023, annotations du 24/12 (point 4), du 27/12 (rang du numéro) et du 31/12 (rang du numéro). Sans elles, la règle que D-88 applique ne se lit pas.
- `tests/unitaires/test_fraicheur_preuves.R` ; inventaire `coder-1b` ; les trois `README.md` des dossiers C2-4, C2-5 et C2-6 ; `architect-1-adr-0009.md` (C2-4) ; `audit-1-issue-731.md` et `audit-4-issue-702.md` (C2-6).

**En partie**

- État final de la revue précédente : le tableau des constats CV-1 à CV-55 (titres, natures, décisions) ; le reste non lu.
- Inventaire `coder-1` : les signalements, et les lignes C-n dont viennent les décisions du lot.
- Scripts nouveaux de `tests/` : en-têtes de `tableau_lecture_fichiers.R` (l. 1-135, 150-175), `tableau_p_values_et_lois.R` (l. 1-60), `tableau_series_ts.R`, `outils_classes_simulees.R`, `test_transmission_arguments.R`, `test_lecture_csv.R` (et l. 18-52), `test_integrite_classeur.R`, `test_series_ts.R`, `test_entetes_triangle.R` ; `tableau_perequation_entiere.R`, l. 100-152 ; `test_application.R`, l. 700-730.
- Revues finales d'`audit` des trois dossiers : rubriques des mineurs et des réserves.
- `README.md` : « Usage sans Shiny », « Sécurité du dépôt ». `docs/exigences.md` : § 5.1 et lignes trouvées par recherche. `docs/latex/doc_tests_usp.tex` : l. 6300-6318. `docs/feuille-de-route.md` et `CONTEXT.md` : recherche ciblée.
- Issue #678 (lue par l'API le 31/12/2026), issue #725 et PR #743 (export).

**Non lu** : corps des scripts de tableau et de mesure ; corps des tests hors des lignes citées ; pièces d'`actuary`, de `regulatory` et d'`app-review` des trois dossiers ; seconde annotation du 31/12 de l'ADR 0024 (motivation de la lecture, lot d'`actuary` et de `regulatory`) ; PDF.

**Mesures exécutées** (trois processus R, l'un après l'autre, sous `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`), scripts dans `/tmp/claude-0/s/250433500012/scratchpad/architect-2/` :

- `mesure1.R` : même appel de primes (T = 8, B = 99, graine 20260831) par le moteur de `a3d7f5c2` (md5 `72cb92b59a10ca68718f6bebde8f2174`, « avant » de `tableau_lecture_fichiers.R`) et par celui de l'arbre.
- `mesure2.R` : coût du CRC-32, de la lecture d'un classeur et de l'empreinte ; égalité entier / double ; type non prévu.
- `mesure3.R` : fichier CSV vide lu avec et sans en-tête.

Trois mesures courtes, de moins de trente secondes chacune, là où le brief en prévoyait deux ; aucune batterie ni script de tableau lancé. Les sorties sont citées à l'endroit où elles servent.

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-34 | confirmée | Deux scripts de mesure refusent de repartir à la tête ; aucun résultat ni calcul touché, et la mesure se rejoue au SHA de son relevé. Sous la consigne de sélectivité, le classement en mineur tient. *Non vérifié* : le refus lui-même (pris de la PR #743). Voir mineur 9. |
| D-37 | confirmée | Un seul lecteur, dans le moteur ; l'unicité est tenue par un test qui lit le code d'`app.R` et du README, avec cas négatif (`test_application.R:707-727`, *lu*). La lecture du disque passe de l'interface au moteur : conforme à « tout contrôle ayant un sens métier existe dans le moteur ». Voir mineurs 1 et 2. |
| D-41 | confirmée | Même partage que pour `engine_lire_xlsx()` : refus motivé quand le fichier se lit mais trompe, erreur ordinaire quand ce n'est pas un tableau. *Vérifié* (`mesure3.R`) pour `entete = TRUE` ; écart pour `entete = FALSE` : mineur 3. |
| D-55 | confirmée | `avertissements_lecture` reste inclus dans `avertissements` par construction (`R/engine.R`, fin d'`engine_lire_triangle()`, *lu*). |
| D-58 | confirmée | `utils::unzip()` ne vérifie rien (mesure citée par l'ADR 0020) et aucune fonction de R base ne le fait : le contrôle ne pouvait être qu'écrit. Coût : environ 140 lignes, 0,29 s pour 5 Mo, 0,19 s pour lire un classeur du corpus (*vérifié*, `mesure2.R`). Contexte : T-3. |
| D-60 | confirmée | Refuser plutôt que passer à la première feuille visible garde la règle « première feuille » et ne choisit rien à la place de l'utilisateur. Contexte : T-3. |
| D-61 | confirmée | L'attribut évite de changer une signature citée par le document et les tests. La limite « non au démarrage » est sans objet : les deux fichiers de démarrage sont des CSV (`app.R:103-104`, *vérifié*). |
| D-67 | confirmée | L'empreinte ne dépend plus de la façon dont R range l'objet ; 0,11 s à B = 999 (*vérifié*, `mesure2.R`). Cinq mutations du moteur vues par les tests (`audit-1-issue-731.md`, *lu*). |
| D-68 | confirmée | Confusions voulues et écrites à l'ADR 0009. *Vérifié* : `metadata$B` passé en entier, objet non `identical()`, même empreinte. |
| D-69 | confirmée | Échouer vaut mieux qu'une empreinte qui ignore un champ. *Vérifié* : un champ fonction rend « engine_empreinte() : type 'closure' non prevu dans un resultat du moteur. » ; l'objet rendu ne contient que `character`, `double`, `integer`, `logical`. |
| D-70 | → T-1 | L'absence de numéro de format est défendable : le rapport porte la recette en clair et l'identité du code. Mais la conséquence (empreintes non comparables) manque à ce que le gel doit montrer. |
| D-71 | confirmée | Même mécanisme que `OutDec`, étendu à deux options ; restauration à l'appelant, erreur comprise (116 assertions, *lu*). |
| D-78 | confirmée | Une règle, quatre points d'entrée. La dépendance au chargement de `bit64` donne un refus motivé ou un calcul, jamais deux σ_USP. |
| D-88 | → T-1 | |
| D-89 | → T-2 | Le critère lui-même est sain : liste fermée, chaque substitution doit servir, `parametre_final` sans substitution (éprouvé par `audit-4-issue-702.md`, 11 142 altérations, 0 non vue, *lu*). C'est sa durée de vie qui manque. |
| D-107 | confirmée | L'annotation borne un titre trop général à trois cas décidés ; aucun code ni résultat. |
| D-111 | confirmée | Transcription fidèle des ADR 0019, 0022 et 0024 ; l'application « ne compare ni date ni segment », conforme à l'invariant. Voir mineur 6. |
| D-140 | confirmée | Contrôles simples, avec refus d'une liste vide. Non requis sur `main` : déjà suivi par #673. |
| D-141 | confirmée | Copie descriptive utile à la traçabilité. *Vérifié* : ses cinq contrôles requis portent les noms de jobs des workflows (`ci.yml:34`, `:564`, `:595` ; `pdf-invariant.yml:40` ; `mots-cles-fermeture.yml:42`). Voir mineur 8. |
| D-144 | confirmée | Un verdict unique ferme le défaut de CV-15. Limite écrite à l'ADR 0006 : rien n'a tourné sous Windows ; le premier relevé réel est celui du gel, déjà aux critères de #678. |
| D-150 | confirmée | Script lu en entier : chaque contrôle porte son arrêt, l'étiquette locale est retirée si le push n'aboutit pas. Essai sous Git Bash : déjà aux critères de #678 (ajout du 28/12). |
| D-166 | confirmée | La base devient une propriété de la ligne ; le contrôle d'alignement est déplacé dans `filtrer_selection()` (`R/display_helpers.R:292`), non dupliqué, et sert aussi l'onglet Tests. |
| D-168 | confirmée | Une seule liste pour contrôler, appeler et comparer : un argument ajouté se pose à un endroit. La comparaison vide est refusée (`entrees_differentes()`, `R/display_helpers.R:503` : liste absente ou non nommée → « entrees non comparables »). Garder les entrées hors de l'objet laisse les références et l'empreinte intactes. |
| D-175 | confirmée | `a` et `b` NA ensemble : l'affichage ne peut plus tracer une droite à constante sans pente. |
| D-177 | confirmée | Deux copies des règles d'impression réduites à une, dans la couche d'affichage. Le script est dans le fichier, non chargé par URL : `docs/exigences.md` § 5.6 tenu. |
| D-185 | confirmée | L'exemple du README est exécuté et comparé aux objets de l'application : la documentation ne peut plus dériver du code sans échec. |

Bilan : 23 confirmées, 3 renvoyées à un constat (D-70 et D-88 → T-1 ; D-89 → T-2).

### 1.3 Signalements de `coder-1` et `coder-1b` à instruire

| N° | Instruction | Suite |
|---|---|---|
| 5 | *Vérifié* : le même objet a l'empreinte `26761dde…` par le moteur de `a3d7f5c2` et `4cf93d91…` par celui de l'arbre ; le texte de statut diffère (« saveRDS version 3… » contre « texte canonique… »). Le rapport dit donc la recette, sans numéro de format. | T-1 (à montrer au gel) |
| 8 | *Vérifié* : `plots_data$profil_gamma` est dans l'objet (41 lignes), posé à `R/engine.R:14348`, et aucune ligne d'`app.R` ni de `R/display_helpers.R` ne le lit. Le défaut est déjà suivi (CV-33, #735) : pas de fait nouveau sur le fond. | mineur 7 ; lien avec T-2 |
| 10 | *Lu* : deux pièces datées du même jour font échouer le test (`test_fraicheur_preuves.R:51`), sans règle écrite pour en sortir. | T-2 et mineur 4 |
| 13 | Six décisions « dans le seul code ». Aucune ne demande un ADR : `SUBSTITUTIONS` est à l'ADR 0024 (annotation du 31/12, point 2), `fk_recalcul` dans `.claude/rules/moteur.md` ; `version_grille`, `entrees_panneau`, `nom_fichier_export` et `SCRIPTS_ECRIRE` sont locales à un fichier et tenues par un test. `nom_fichier_export` suit la lettre de #725 (« CSV nommés comme le rapport figé […], colonnes inchangées », *lu*). | aucune ; voir mineur 6 |
| 15 | *Vérifié pour l'objet* : entre le moteur « avant » de `tableau_lecture_fichiers.R` et l'arbre, un cas de primes sain n'est plus `identical()` (9 clés de ligne sur 54 changées, 2 champs `loi_sous_H0`), `parametre_final` restant identique. Les contrôles « identiques au bit » de ce script ne peuvent donc pas passer à la tête. *Non exécuté* : le script lui-même (durée). C'est voulu et dit dans son en-tête (rejeu au commit de l'issue, l. 43-44) ; les résultats visés restent gardés à la tête par la batterie unitaire. | mineur 5 |

## 2. Constats de version

### T-1. Numéro 4.1.0 : la confirmation attendue au gel n'a pas été demandée avec ses faits, et la liste de ce qui change pour un même appel n'existe nulle part en entier

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-88 ; D-70 ; ADR 0024, annotation du 31/12/2026, points 4 et 5 ; ADR 0023, annotation du 27/12/2026, point 2.

**Constat et preuve**

1. **La règle** (ADR 0023, l. 285-290). Cas (a), valeurs changées : « ouvert […] Un σ_USP changé sur un cas de référence n'a pas de précédent ». Cas (c) : « Ouvert pour un champ de `usp_engine`, une ligne retirée ou renommée ». Puis : « Un cas resté ouvert va au mainteneur avant le relèvement, sans choix par défaut. » *Vérifié* (lecture).
2. **Ce que D-88 a fait** (ADR 0024, l. 422-426). Un appel admis par les deux versions change de σ_USP (`xt` en `integer64`, `yt` décimale : 0,1106439252 → 0,1112067739). La correction est visée, « mais la question posée sur le numéro ne la nommait pas ». Conclusion écrite : « une seule exception est connue », « Numéro 4.1.0 gardé, à confirmer au gel ». Le numéro est donc gardé par défaut sur un cas que la règle dit ouvert. *Vérifié* (lecture).
3. **« Une seule exception » ne vaut que pour σ_USP.** La preuve porte sur 136 cas comparés au moteur d'avant #670, et ne dit rien des textes et valeurs changés que ces cas n'exercent pas (`audit-4-issue-702.md`, mineur 1, *lu*). Pour un même appel admis par 4.0.0 et par l'arbre, changent aussi :
   - **la clé de 9 lignes de test sur 54** en méthode de primes : le libellé de la famille H4 est renommé (#694, CV-8), et la clé d'une ligne est « famille | test | base » (`cle_ligne_test()`). *Vérifié* (`mesure1.R` : « cles de ligne de l'objet ancien absentes de l'objet nouveau : 9 sur 54 »). C'est un cas (c), « ligne renommée », resté ouvert ;
   - **des verdicts et des p-values** : #712 (`ECHEC` → `ALERTE` au coin 7 × 7, 3 graines sur 21, D-1), #713, #714 ; ils suivent le précédent B4 (un verdict changé ne donne pas le rang majeur). *Lu*, non remesuré ;
   - **un champ qui gagne une valeur** : `plots_data$surface$au_bord` vaut `NA` à volumes constants (#715). *Vérifié* (lecture du diff) ;
   - **l'empreinte du résultat**, qui ne se compare plus à celle d'un rapport antérieur à `4db46137` (D-70). *Vérifié* (signalement 5). Des rapports produits sous le même numéro 4.1.0, avant et après ce commit, diffèrent aussi : seuls le md5 de `R/engine.R` et le texte de statut les distinguent ;
   - **les refus nouveaux** : fichiers (#717 à #721) et quatorze appels (#732), que le mainteneur a classés « mal formés » (ADR 0023, annotation du 31/12).
4. **Les critères du gel ne les demandent pas.** #678 exige « numéro confirmé au gel » et un message portant l'erratum de `v4.0.0`, la liste des tests changée, la limite de CV-1 et la mention des états intermédiaires. Ni le σ_USP corrigé, ni les clés renommées, ni les verdicts de C2-2, ni les empreintes, ni les refus nouveaux n'y figurent, alors que l'ADR 0023 (annotation du 27/12, point 3) prévoit que le message « liste les refus nouveaux de fichiers ». *Vérifié* (corps de #678 lu le 31/12/2026).
5. **Le rang lui-même tient.** Par le tableau de l'ADR 0023 (l. 224-228), le rang majeur demande qu'un appel ou un objet valable soit refusé ; les refus nouveaux ont été décidés « mal formés ». Aucun des écarts ci-dessus ne fait donc monter le rang. Ce qui manque est la décision expresse et la liste.

**Ce que cela change.** Aucun σ_USP, aucun verdict. Le message de l'étiquette 4.1.0 est l'endroit où un lecteur du dossier apprend ce qui sépare 4.1.0 de 4.0.0, déjà étiquetée. Une liste incomplète laisse quelqu'un comparer deux rapports du même jeu de données et trouver une empreinte, un libellé de famille ou un verdict différents que rien n'annonce ensemble. Si la présente revue clôt la version, le gel se fait sur cette branche : la question se pose maintenant.

**Solutions**

1. **Trancher en séance, faits nommés.** Garder 4.1.0 ; écrire à l'étape 9, dans l'ADR 0023, deux précédents de rang inchangé (cas (a) : σ_USP corrigé sur un domaine étroit, par correction d'un défaut ; cas (c) : libellé de famille renommé) ; ajouter à #678 un critère « liste des écarts pour un même appel », reprise au message de l'étiquette (les cinq rubriques du point 3). Coût : une question, une annotation, un critère ; aucun code.
2. **Maintenir** : confirmer au gel, comme l'écrit l'ADR 0024. La question arrive alors au moment de l'étiquette, avec la liste à reconstituer.
3. **Relever à 5.0.0** : cohérent seulement si le mainteneur tient un σ_USP changé ou une clé renommée pour une rupture, ce qui contredirait ses décisions du 27/12 et du 31/12. Coût : `DESCRIPTION`, relevés, messages.

**Avis du relecteur** : solution 1. Le rang est le bon ; il faut que le mainteneur le dise sur les faits, et que la liste soit écrite une fois.

### T-2. La preuve de compatibilité avec 4.0.0 est exigée à chaque changement du moteur, sans fin prévue : la première évolution après l'étiquette bloquera la CI

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-89 ; ADR 0024, annotation du 31/12/2026, point 3 ; `tests/unitaires/test_fraicheur_preuves.R` ; signalement 10 de `coder-1` ; mineur m-2 de la revue finale de C2-6, laissé « à trancher par `architect` ».

**Constat et preuve**

1. **Ce qu'exige le test** (`test_fraicheur_preuves.R:5-11`, `:64-76`). Tout commit qui change `R/engine.R` ou `R/display_helpers.R`, même d'un commentaire, doit verser dans le même commit un relevé neuf de `tests/tableau_perequation_entiere.R` finissant par `CONTROLES OK` (une dizaine de minutes, historique git complet). *Vérifié* (lecture) ; comportement exécuté par `audit-4-issue-702.md` (commentaire ajouté : test rouge).
2. **Ce que le relevé admet** (`tableau_perequation_entiere.R:119-150` ; ADR 0024, l. 418). L'objet entier est comparé au moteur d'avant #670 ; seules quatre substitutions de texte sont admises, « aucun nombre n'y change ». Un changement numérique voulu et visé, dans l'un des 136 cas, donne donc `CONTROLES ECHEC`, donc aucune pièce valable, donc un test rouge. *Hypothèse* fondée sur la lecture et sur le mineur m-2 de `audit-7-revue-finale.md` ; non exécutée.
3. **Un cas déjà programmé.** #735 corrigera le profil en γ « au prochain commit qui régénère les références » (CV-33). Ces valeurs sont dans l'objet (`plots_data$profil_gamma`, `R/engine.R:14348`, *vérifié* présent). Le commit de #735 heurtera le test.
4. **Rien ne dit quand la preuve cesse.** Recherche de « fraicheur », « fraîcheur » et « perequation-entiere » dans `CLAUDE.md`, `.claude/rules/`, `.claude/skills/`, `docs/agents/` et `README.md` : aucune occurrence (*vérifié*, `grep`). L'annotation de l'ADR 0024 pose l'exigence sans terme.
5. **Une pièce par jour** (`:13-16`, `:51`). Un correctif rapide et la branche de travail qui verseraient chacun un relevé le même jour échouent à l'intégration de `main`, sans règle pour en sortir. *Hypothèse* (lecture ; le cas « deux pièces à la date la plus récente » est un cas négatif exécuté par la batterie).

**Ce que cela change.** Rien pour 4.1.0 : jusqu'au gel, ce blocage est voulu. Après l'étiquette, le premier commit du moteur (#735, #676) trouvera une CI rouge, et quelqu'un devra décider sous contrainte de retirer un test qui certifie une propriété. Coût courant : une dizaine de minutes par commit qui touche l'un des deux fichiers.

**Solutions**

1. **Écrire la fin de vie.** La preuve vaut jusqu'à l'étiquette 4.1.0. Le premier commit qui relève `Version` au-delà de 4.1.0 retire le test et l'exigence ; le script et les relevés restent comme pièces. Une phrase dans l'ADR 0024 à l'étape 9, un critère dans #678, et la règle du jour unique précisée (la pièce du jour est remplacée, jamais doublée). Coût : aucun code maintenant.
2. **Preuve glissante.** À chaque version, le script compare à l'étiquette précédente, avec la liste visée de ce qui change. Garde durable ; coût : script à refondre à chaque version, et la dizaine de minutes par commit à perpétuité.
3. **Maintenir sans rien écrire** : blocage à la première évolution.

**Avis du relecteur** : solution 1. La solution 2 ne se justifie que si le mainteneur veut un engagement de compatibilité entre versions successives, ce qui est une décision de produit et non de preuve.

### T-3. Lecteur de classeurs : toujours aucun classeur écrit par Excel, alors que la première mesure sur un tableur réel a contredit une hypothèse du contrat

- **Nature** : décision à reconfirmer (décision du mainteneur du 18/11/2026, E-18/11 (corpus) ; ADR 0020, condition 11).
- **Importance** : normale.
- **Objet** : ADR 0020, annotation du 29/12/2026 (l. 207-214) ; D-58 et D-60, qui ajoutent des refus au contrat. Le fond des formes admises relève aussi du lot d'`actuary` (lecture des données).

**Constat et preuve**

1. **La décision d'origine.** « Pas de corpus Excel ni LibreOffice » (`docs/feuille-de-route.md`, l. 5934) ; Excel et LibreOffice « absents du poste » (l. 4258). L'ADR 0020 l'assume : le lecteur interne « n'est mesuré sur aucun classeur de ces deux écrivains » (l. 142). *Vérifié* (lecture).
2. **Le fait nouveau.** Annotation du 29/12 : « **Hypothèse infirmée.** Le refus reposait sur l'idée qu'aucun écrivain connu ne produit ces formes. C'est faux » : LibreOffice 24.2 écrit `&#10;`, `&#9;` et `&#13;`. Un classeur ordinaire de LibreOffice était refusé pour une note de deux lignes (CV-29). Puis : « **Limite inchangée** : aucun classeur écrit par Excel n'a été essayé. » *Vérifié* (lecture).
3. **D'autres hypothèses du même type restent écrites comme non éprouvées** dans le moteur : « Aucun tableur n'en ecrit (hypothese de l'avis, non eprouvee : le corpus de tests/donnees/classeurs/ n'a aucun classeur ecrit par Excel ou par LibreOffice) » (règle R2 et références numériques, diff de `R/engine.R`). *Vérifié* (lecture).
4. **Le contrat s'est encore resserré depuis** : taille, CRC-32 et partie en double (D-58), première feuille masquée et formes de `state` (D-60). Chaque règle est fondée, mais chacune est une façon de plus de refuser un classeur d'Excel jamais essayé. Le corpus versionné ne compte aucun classeur écrit par Excel ni par LibreOffice (*lu* : `doc_tests_usp.tex`, l. 6310 ; dossiers `poste-windows`, `synthetiques` et `blancs-sans-lxml` de `tests/donnees/classeurs/`).
5. **Le document le dit sans détour** (`doc_tests_usp.tex`, l. 6310-6316) : « L'absence de valeur lue fausse sur un classeur de ces deux tableurs reste une hypothèse ».

**Ce que cela change.** Le contrat refuse plutôt que de mal lire : le risque premier est qu'un classeur ordinaire d'Excel soit refusé à la première démonstration ou au premier essai d'un relecteur externe. Une valeur fausse reste une hypothèse non écartée. Excel écrit vraisemblablement presque tous les classeurs que l'outil recevra (*hypothèse*, non mesurée).

**Solutions**

1. **Maintenir** : la limite est dite au document, et l'utilisateur relit les données affichées avant le calcul. Coût nul.
2. **Mesure unique avant la remise** (non avant l'étiquette). Une douzaine de classeurs écrits par Excel à partir du jeu et des triangles de contrôle (formats de nombre, note de deux lignes, cellule de formule, plusieurs feuilles, feuille masquée ailleurs qu'en premier), fournis par le mainteneur depuis n'importe quel poste muni d'Excel, non versionnés ; lus par le lecteur interne en session, relevé versé dans `docs/revues/`, tout refus ou écart devenant une issue. Coût : une heure du mainteneur et une session ; aucun code.
3. **Corpus versionné et test permanent** : les mêmes fichiers, sur données de contrôle, ajoutés à `tests/donnees/classeurs/` avec leurs valeurs attendues. Coût : fichiers à verser dans un dépôt public, test à tenir.

**Avis du relecteur** : solution 2, inscrite comme critère de la remise ; la solution 3 seulement si la mesure trouve quelque chose. La décision du 18/11 était raisonnable tant que l'hypothèse tenait ; elle a été contredite une fois, sur le seul tableur essayé.

## 3. Défauts mineurs

1. `app.R:1611` : le commentaire « La lecture disque est faite ici (couche interface) » est faux depuis #717 ; la lecture est faite par le moteur.
2. `CLAUDE.md:79` (« Architecture ») : nomme le lecteur et l'écrivain xlsx internes, non le lecteur unique de CSV `engine_lire_csv()` (D-37), qui est le même invariant.
3. `R/engine.R:8798` : « Un fichier absent, vide ou illisible leve une erreur ordinaire » ne vaut que pour `entete = TRUE`. *Vérifié* (`mesure3.R`) : avec `entete = FALSE`, un fichier vide rend un tableau de 0 ligne et 1 colonne ; `usp_lire_vecteur()` lève ensuite sa propre erreur. Aucun résultat faux.
4. `tests/unitaires/test_fraicheur_preuves.R:13-16` : une seule pièce par jour, sans règle de sortie si deux branches en versent une (voir T-2).
5. `tests/tableau_p_values_et_lois.R:23-26` et `README.md` (« Reproductibilité et tests ») : la recette de rejeu n'est donnée que pour la section 713, et le README ne nomme aucun des quatre scripts de tableau hors CI ni leur commit de rejeu (signalement 15).
6. `docs/exigences.md`, § 5 : la nature des données (#55), le signal de résultat périmé (#725) et le refus d'un segment d'une autre annexe (#723) n'y sont pas, alors qu'`app-review` contrôle l'application contre ce paragraphe.
7. `R/engine.R:14348` : `plots_data$profil_gamma` n'a aucun lecteur dans l'application ; à joindre à #735 (retirer le champ est une alternative à sa correction, au prix d'un champ retiré de l'objet).
8. `.github/ruleset-main.json` : aucun contrôle ne confronte la copie aux noms de jobs des workflows ; ils concordent aujourd'hui.
9. `tests/couverture_ic_sigma_mw_t8.R` et `tests/niveau_mw_trapeze_t8.R` (D-34) : rien, hors la PR #743 et la feuille de route, ne dit qu'ils ne repartent pas à la tête ; à rouvrir si #676 ou #677 doit les relancer.
10. `tests/unitaires/test_lecture_csv.R:45-49` : tout CSV versé sous `docs/revues/` doit être lu « comme avant » par `engine_lire_csv()` ; un CSV fautif versé comme pièce ferait échouer la batterie.
11. `docs/adr/0024-…md:426` : « une seule exception est connue » devrait dire « de σ_USP » (voir T-1).

## 4. Questions pour un autre relecteur

- **`architect` (lot organisation)** : cinq SHA cités comme « visés » (`5ecc3cb4`, `516bdd8f`, `5efafe67`, `a5e713b5`, `2d41b4a`) ne sont pas des objets du clone complété par `git fetch --unshallow` (`git cat-file -t` : « Not a valid object name »). L'en-tête de `tableau_p_values_et_lois.R` (l. 27-30) dit que deux tableaux versés citent des commits de la branche de régénération, « aux moteurs de même md5 » : la provenance ne se vérifie plus que par md5.
- **`architect` (lot organisation)** : la règle du relevé obligatoire de #702 n'est dans aucune consigne permanente (preuve au point 4 de T-2).
- **`actuary` (lecture des données)** : T-3 recoupe son lot ; et l'issue d'une entrée `integer64` dépend du chargement de `bit64` dans la session (`R/engine.R`, `.engine_entier64_illisible()`), refus motivé ou calcul.
- **`audit` (étape 7)** : mineur 3 ci-dessus, `engine_lire_csv(entete = FALSE)` sur un fichier vide.

## 5. Retour

- **Statut** : complet pour les 26 décisions et les cinq signalements.
- **Résultat** : 23 décisions confirmées, 3 renvoyées ; trois constats de version, tous « décision à reconfirmer », importance normale ; onze défauts mineurs.
- **Preuves** : références `fichier:ligne` et ADR dans le texte ; trois mesures exécutées, scripts `mesure1.R`, `mesure2.R` et `mesure3.R` sous `/tmp/claude-0/s/250433500012/scratchpad/architect-2/`. Sorties utiles :
  - `mesure1.R` : « identical(objet avant C2-3, objet de l'arbre) : FALSE », « identical(parametre_final) : TRUE », « cles de ligne de l'objet ancien absentes de l'objet nouveau : 9 sur 54 », champs différents « famille : 9 », « loi_sous_H0 : 2 » ;
  - `mesure2.R` : « CRC-32 de 5 Mo : 0.29 secs », « engine_lire_xlsx : 0.19 secs », « engine_empreinte a B = 999 : 0.11 secs », « entier / double : identical FALSE ; meme empreinte TRUE », « type 'closure' non prevu » ;
  - `mesure3.R` : « fichier vide, entete = TRUE : erreur ordinaire : no lines available in input », « entete = FALSE : rendu : data.frame, 0 ligne(s), 1 colonne(s) ».
- **Non vérifié** : la dernière ligne des scripts de tableau à la tête (non lancés : durée) ; le refus de repartir des deux scripts de D-34 ; les verdicts changés de #712 à #714 (lus, non remesurés) ; tout comportement sous Windows.
- **Informations manquantes** : aucune qui empêche un verdict.
- **Décisions non résolues** (au mainteneur) : T-1, T-2, T-3.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR touchés si les solutions conseillées sont retenues (0023 et 0024 par annotation ; 0020 sans changement) ; contrat partagé : objet `usp_engine` (clés de ligne, T-1) ; aucun changement de résultat ; aucun désaccord avec un autre agent.
- **Prochaine action recommandée** : porter T-1 à T-3 en séance ; si T-1 et T-2 sont retenus en solution 1, deux annotations d'ADR à l'étape 9 et deux critères ajoutés à #678.
