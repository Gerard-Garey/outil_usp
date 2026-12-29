# Audit léger de #719 : classeur altéré, CRC-32 et taille des parties lues

**Verdict : conforme avec réserves. Aucun constat bloquant ni majeur, six mineurs.** Rien ne s'oppose à la demande de visa.

- **Objet** : instantané `6b2e1053`, `git diff HEAD~1..HEAD`, moteur md5 `7dc356c4fae464f3f08a2a6cf4c09059`. Clone audité intact en fin d'audit.
- **Conditions** : R 4.3.3, Linux. Mes scripts sont dans `/tmp/claude-0/s/743482382977/scratchpad/a719x`.
- **Écart au brief** : la section 719 lance d'elle-même 4 processus. Je l'ai rejouée pendant l'essai des mutants, donc au-delà des deux processus demandés.

## Constats (tous mineurs)

**M1. Classeur sain refusé sous Linux si la table des chaînes s'appelle `xl/SharedStrings.xml` et ne sert à rien**
- Emplacement : `.xlsx_controler_integrite()`, appelée par `.xlsx_admettre()`.
- La clé ignore la casse, le système de fichiers non : la partie est « inscrite » mais « pas extraite ».
- Mesure (`essai3.R`), textes en ligne et table vide à cette casse : avant `JUSTE` ; après « la partie xl/sharedStrings.xml n'a pas pu etre extraite de l'archive ; le fichier est incomplet ou altere ». Le motif est faux.
- Portée : forme forgée, aucun écrivain essayé ne la produit. Si les cellules renvoient à cette table, le classeur était déjà refusé. `xl/Workbook.xml` : déjà refusé, le motif devient faux de la même façon.
- Correction possible : ne juger « non extraite » que si le nom exact est inscrit.

**M2. Motif « incomplet ou altéré » faux pour quelques fichiers intacts, déjà refusés avant**
- Mesures (`lire.R`, `c.R`) :
  - commentaire d'archive de 65 514 octets ou plus (65 513 est lu) ;
  - commentaire qui contient la signature de fin ;
  - 70 000 octets nuls ajoutés après l'archive ;
  - compression LZMA.
- Aucun changement de résultat. Le compte rendu du coder situe la limite à 65 535 octets : elle est à 65 514.

**M3. Partie en double : le conseil « Enregistrer de nouveau le classeur depuis un tableur » échoue avec LibreOffice**
- Mesure : `soffice --headless --convert-to csv f/DBL.xlsx` rend « Error: source file could not be loaded ». Excel non essayé.
- Le refus est juste. Demander une nouvelle copie ou un nouvel export serait plus sûr.

**M4. Trois mutants sur 22 survivent aux 52 assertions**
- `max(fin)` changé en `min(fin)` : aucun cas à deux signatures de fin.
- Fenêtre de 65 556 octets réduite à 600 : aucun commentaire long.
- Partie extraite mais non inscrite, tolérée : aucun cas.
- Le code est correct sur ces points : 60 000 et 65 513 octets de commentaire sont lus, et une archive à deux répertoires est refusée. Seule la couverture manque.
- Un quatrième mutant, `suivant > fin` retiré, survit aussi. Je le juge équivalent (raisonnement) : la position dépasse la fin, donc le tour suivant ou le contrôle final refuse.

**M5. Commentaire inexact dans `.xlsx_repertoire()`** : « L'archive est situee comme par utils::unzip() »
- Faux si un repère ZIP64 se trouve ailleurs que juste avant la fin. Sur l'archive forgée `AMB_deux_repertoires.xlsx`, `unzip()` suit l'autre répertoire (904,2 avant).
- Sans effet : le contenu extrait est comparé au répertoire lu, donc le fichier est refusé après.

**M6. Le motif du double affiche le nom en minuscules** (`docprops/ap1.xml` pour `docProps/ap1.xml`). Cosmétique.

Hors périmètre de la branche : aucun constat (critère ADR 0018 : aucun).

## Contrat de l'issue

| Critère | Constat |
|---|---|
| Classeur altéré refusé | tenu |
| 38 classeurs et exports admis | tenu : identiques au bit, 36 à σ_USP et 2 déjà refusés |
| Durée donnée | tenu |
| Partie en double, ou sous deux casses | refus, tenu |
| Pas de `memDecompress()` | tenu |
| ADR 0020 annoté, `.tex` | restent à faire, annoncés par le coder |

## Vérifications exécutées

**CRC-32.** Comparé au `zlib` de Python : 468 suites, 0 écart. Longueurs k² − 5 à k² + 1 autour de chaque limite de bloc, zéros en tête, 0xFF en fin, jusqu'à 4 Mo. Durée : 0,15 s pour 1 Mo, 1,2 s pour 16 Mo.

**Octets contrôlés et octets lus.** Le contrôle porte sur les fichiers extraits que le moteur lit ensuite, pas sur une seconde décompression. Une divergence entre les deux lecteurs du répertoire donne donc un refus, comme M5 le montre.

**Valeur fausse encore acceptée : aucune trouvée.**
- 10 000 altérations au hasard de 4 archives (octets changés, ajoutés, retirés ; xlsxwriter, LibreOffice, flux, ZIP64) : 7 236 refus motivés, 2 711 lectures justes, 53 « aucune feuille trouvee », **0 autre lecture**. 0,25 s au plus par essai, ni boucle ni autre erreur R.
- Chaque bit du flux d'une feuille (2 952, section 719 rejouée) : 93 lectures fausses acceptées avant, 0 après.

**Classeurs sains.** Lus à l'identique :
- openpyxl et LibreOffice ;
- flux non repositionnable (descripteur de données), ZIP64 forcé, bzip2 ;
- 5 000 octets avant l'archive, 1 000 après ;
- commentaire contenant un repère ZIP64 ;
- partie non lue de 20 Mo (0,07 s avant, 0,10 s après) ;
- feuille au nom accentué.

**Bornes.**
- Taille inscrite `0xFFFFFFFE`, `0xFFFFFFFF` sans champ ZIP64, offset hors fichier, 300 000 signatures de fin, `PK` seul, répertoire vide : refus motivés.
- Fichier vide, OLE et ODS : erreur ordinaire d'avant, inchangée.
- Fichier de plusieurs Go : non essayé.

**σ_USP remesurés** (`sig.R` : primes, II-1, données brutes, B = 99) :

| Classeur | Avant | Après |
|---|---|---|
| référence, LibreOffice, ZIP64 | 0,1114524114 | 0,1114524114 |
| un octet altéré | 0,4756915273 | refusé |
| feuille en double | 0,4756915273 | refusé |

**Section 719 rejouée vers un autre fichier** : CONTROLES OK, 14 cas négatifs détectés. Seuls diffèrent du tableau versé les durées, la commande et le HEAD. Sous charge : 27 ms puis 60 ms pour le plus gros classeur, contre 26 et 36 ms versés ; hors tableau, j'ai mesuré 36 et 41 ms.

**Batteries** (`LC_ALL=C.UTF-8`) :

| Commande | Résultat |
|---|---|
| `test_reproductibilite.R` | 7 cas, 0 échec |
| `comparer_references.R --seuil 0` | 18 574 feuilles, 0 non strictement identique, écart maximal 0 |
| `concordance_doc_moteur.R --strict` | 0 écart |
| `test_integrite_classeur.R`, `test_controles_entree.R` et sa partie 2 | 687 assertions, 0 échec |

La batterie unitaire complète n'a pas été relancée.

**Tests.** 18 mutants sur 22 détectés, dont CRC ou taille non comparés, chaque partie non contrôlée, doublon ignoré, ZIP64 ignoré. Les gardes contre le vide sont présentes et effectives : nombre de cas attendu, contenu cible unique, altération qui s'arrête si elle n'est pas posée.

**Architecture.** Tout est dans `R/engine.R`, en R de base, sans aléa nouveau. Aucun `detail` ni `reference` du registre des tests n'est modifié.

## Le motif d'altération est-il exact et clair ?

**Exact, et utile.** LibreOffice ouvre le classeur altéré sans signaler d'erreur (conversion en ligne de commande) et écrit `1,904.2,68.97`. Le réenregistrer donnerait donc un fichier à l'archive saine portant la valeur fausse, que l'outil accepterait. openpyxl, lui, refuse : « Bad CRC-32 ».

**Clair sur la conduite à tenir** : « Reprendre une copie intacte du fichier » vient en premier. Deux limites de forme, sans correction exigée : « somme de controle (CRC-32) » est technique, et la phrase ne dit pas pourquoi réenregistrer est risqué. « Pourrait etre fausse » est la bonne nuance, puisque des contenus sains sont aussi refusés.

## Questions pour `actuary`

Aucune. La question de rédaction du coder trouve sa réponse ci-dessus.

## À montrer au visa

Le tableau dit bien, au paragraphe 2, que des classeurs aux valeurs intactes mais à l'archive fausse ou ambiguë deviennent refusés. M1 en est un cas de plus, absent du tableau.

**Conclusion : conforme avec réserves (M1 à M6, mineures).**
