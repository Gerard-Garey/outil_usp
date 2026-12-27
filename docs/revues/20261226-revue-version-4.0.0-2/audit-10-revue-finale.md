*Rédigé par l'agent `audit` (IA, Opus, effort `high`), le 27/12/2026 ; versé tel que rendu.*

# Revue finale complète, PR #688, `git diff bc2c0a61..HEAD` (tête `d1e4a9f5`)

**Verdict : conforme avec réserves.** Aucun constat bloquant ni majeur. Sept mineurs, tous de texte. M-1 à M-3 se corrigent au plus simple avant le versement de l'état final.

## Bloquant : aucun. Majeur : aucun.

## Mineurs

**M-1. Colonne « Suite » de CV-3 et CV-5 à CV-18 restée à « issue à créer ».**
- **Emplacement** : `docs/revue-de-version.md:254` et `:256-269`. Exception : la ligne 257 (CV-6), qui dit « étape 9 ».
- **Preuve** : `grep -n 'issue à créer\|issue, plan de correction'` rend 14 lignes. Or #690 à #704 existent (`gh api`, ouvertes). La ligne 353 écrit « colonne « Suite » à jour », ce qui n'est vrai que pour CV-19 à CV-55. La liste des lignes 333-334 rattrape l'information, mais le fichier va être archivé tel quel.
- **Texte proposé** : mettre les numéros, avec la branche actuelle :
  - C1 : CV-10 #696, CV-12 #698, CV-13 #699, CV-14 #700, CV-18 #704
  - C2 : CV-3 #690, CV-9 #695, CV-11 #697, CV-15 #701
  - C2-5 : CV-2 #686
  - C2-6 : CV-8 #694, CV-16 #702
  - C3 : CV-1 #689, CV-5 #691, CV-6 #692, CV-7 #693 (en partie en C1)
  - faite : CV-17 #703
- **À défaut**, ligne 353 : « colonne « Suite » à jour pour CV-19 à CV-55 ; pour CV-1 à CV-18, voir la liste « Issues » de la première séance et la feuille de route, § 4 ».

**M-2. Deux mentions « audit non lancé » périmées.**
- **Emplacement** : `docs/revues/20261226-revue-version-4.0.0-2/README.md:42` (« non lancé au 26/12/2026 ») et `docs/revue-de-version.md:331` (« audit non lancé »).
- **Preuve** : le même `README.md` porte plus bas « Étape 7 : audit complet du code (26/12/2026) ». Le fichier se contredit.
- **Texte proposé** : README, « brief et lots de l'audit complet du code, mené le 26/12/2026 (section « Étape 7 ») ». Ligne 331 : « audit non lancé à la fin de cette séance ; mené ensuite le même jour (rubrique 5) ».

**M-3. Suppression de `claude/sauvegarde-677` : condition et responsable périmés.**
- **Emplacement** : `docs/revue-de-version.md:33`, « Restent dus : suppression […] une fois la CI verte ».
- **Preuve** : la branche existe encore (`git ls-remote` rend `d21e3f27`). Le corps de la PR et la feuille de route (§ 5) disent la condition tenue et la suppression refusée à la session (HTTP 403).
- **Texte proposé** : « **Restent dus** : suppression de `claude/sauvegarde-677` (tête `d21e3f27`) par le mainteneur, refusée à la session (HTTP 403) ; … ».

**M-4. ADR 0023 : l'annotation du 27/12 laisse en l'état un motif devenu faux.**
- **Emplacement** : `docs/adr/0023-revue-de-version.md:255` (« le plan ne change dans `R/` que des commentaires, et dans `app.R` que l'aide de saisie ») et `:258` (annotation).
- **Preuve** : le plan étendu corrige le moteur et l'application en C2-2 à C2-6, avec neuf visas. L'annotation ne le dit pas. C'est pourtant ce qui justifie que l'audit de la revue `-3` porte sur le diff de ces branches.
- **Texte proposé**, à ajouter à la fin de la ligne 258 : « Le motif ci-dessus valait pour le plan du 26/12 : le plan étendu change des calculs dans `R/` et `app.R` (C2-2 à C2-6), et ce sont ces changements que la revue `-3` audite. »

**M-5. « Accord compris » : deux éléments ne sont pas dans la question posée.**
- **Emplacement** : `docs/revue-de-version.md:348` (« `coder-approfondi` pour CV-22 et CV-23 ») ; `docs/feuille-de-route.md:6078` (le même, plus « trois passages de `docwriter` »).
- **Preuve** : le texte de la question, tel que je l'ai reçu en contexte, énumère les déplacements d'issues, la ligne « Sources », l'ordre, l'avertissement sur les millésimes et 75/40. Il ne cite ni l'un ni l'autre. Ils figurent au § 5, point 1, du plan (« L'approbation couvre »), poussé dans `b80d5ece` avant la réponse. Le rapport n'est donc pas faux, mais la source de l'accord n'est pas dite.
- **Texte proposé** : « Accord compris, **selon le § 5, point 1, du plan approuvé**, pour : … ». La session peut aussi le faire reconfirmer en une ligne avant la fusion. Au mainteneur de dire si cela lui suffit.

**M-6. Tableau des branches de la feuille de route : « Refs » incomplets pour C1 et C2.**
- **Emplacement** : `docs/feuille-de-route.md:502` et `:503`.
- **Preuve** : la fiche du § 3 donne C1 `Refs` #693, #705, #736 et C2 `Refs` #705, #736. Les deux lignes du tableau n'ont que `Refs` #705 dans la colonne des issues, alors que C2-1 à C2-6 y portent bien #736. C3 (`:510`) cite « #705 soldée » en colonne ; #736 n'y est que dans l'annotation.
- **Texte proposé** : C1 « `Refs` #693, #705, #736 » ; C2 « `Refs` #705, #736 ».

**M-7. Scripts versés : des dépendances manquent, sans que ce soit dit.**
- **Emplacement** : `mesures/README.md`, « Leurs chemins absolus […] sont à adapter avant tout rejeu ».
- **Preuve** (lecture des scripts et `find mesures -type f`), fichiers absents du dossier :
  - `lot-6/valeurs.R` lit `commun.R` et `cas.rds` ;
  - `lot-9/mutants.R` et `mutants2.R` chargent les copies `mut_inverse_y`, `mut_theta`, `mut_jack_sigma` et `mut_graine_lr` ;
  - `actuary-6/forge.py` lit `lo/temoin.xlsx`.
- **Effet** : adapter les chemins ne suffit pas. Les quatre mutants que #708 (C2-1) doit faire échouer sont à reconstruire à partir du tableau de N9-3 dans `audit-9`.
- **Texte proposé** : « Il manque aussi des fichiers qu'ils lisent : `commun.R` et `cas.rds` (`lot-6`), les copies mutées du moteur (`lot-9`, à refaire d'après `audit-9`, N9-3), le classeur témoin LibreOffice (`actuary-6`). » Si le conteneur d'origine existe encore, mieux vaut verser ces fichiers.

## Restes dus avant la sortie du brouillon (pas des défauts du diff)
- **Bilan du journal des agents** : le dernier commentaire date du 26/12 à 21:09 UTC. Le lot du 27/12 (`architect-approfondi`, `architect`, la présente revue) n'a pas le sien.
- **PR** : cases de « Contrôles » à cocher ; ligne d'escalade de la revue finale à ajouter.
- **Étape 9, point 6** : rapports de revue finale et état final à verser et à indexer au `README.md`, puis `git rm docs/revue-de-version.md`.

## Vérifications exécutées

| Contrôle | Résultat |
|---|---|
| `git diff --quiet bc2c0a61 HEAD -- R app.R tests DESCRIPTION .github .claude CLAUDE.md` | code 0 ; 66 fichiers, tous sous `docs/` ; `R/engine.R` toujours au md5 `028bd6e0…` |
| **1.** CV-19 à CV-55 : plan, fichier de revue, feuille de route § 4, titre de l'issue (script) | 37 sur 37 concordants pour l'issue et la branche |
| Visas | neuf issues : #712, #713, #714, #717 à #721, #732 ; les mêmes au plan, à la feuille de route et dans les corps d'issues ; #722 et #723 marquées « Sans visa » |
| N*k* = #(705 + *k*) | 31 sur 31 : titre, corps et libellé conformes au plan ; aucun « N*k* » non remplacé |
| Fiche § 3 : ordre des issues et dépendances | conforme au plan (relu ligne à ligne) |
| Commentaires de place | présents sur #677, #678, #686, #693, #694, #697, #701, #702, #705 |
| Citations du mainteneur | fidèles là où j'ai une source ; voir M-5 et la limite ci-dessous |
| **2.** Décomptes | 37 constats, dont 30 défauts et 7 décisions ; 32 défauts cumulés (2 + 30) ; 35 corrections retenues, CV-33 remise, CV-47 maintenue |
| Mineurs | 115 lignes au plan, 104 + 11 dans les rapports ; 75 + 40 ; répartition par branche identique au plan et dans #736 |
| Mineurs écartés dans la PR | 40 lignes de l'étape 7, mêmes numéros, objets et motifs que le plan |
| Issues ouvertes | 55 ; une seule PR ouverte, #688 |
| **3.** Index `README.md` | aucun fichier absent, aucun fichier non indexé ; `captures/` et `mesures/` indexés par dossier |
| **4.** Textes périmés | M-1 à M-4 ; les autres mentions du 26/12 sont datées, annotées ou remplacées explicitement (§ 3, § 5 et § 8 de la feuille de route) |
| **5.** Mots-clés de fermeture | aucun dans `git log origin/main..HEAD` ; une seule ligne dans la PR, celle de #703 ; auteur unique `Claude <noreply@anthropic.com>` sur 65 commits |
| **6.** Scripts versés | ni secret ni jeton ; seules adresses : `127.0.0.1` et espaces de noms XML ; jeux de test versionnés ou séries en dur ; les deux captures ouvertes montrent ces mêmes jeux ; aucun fichier `usp_*` ; aucun script n'écrit dans le dépôt |
| Effet sur la CI | aucun lancement : `docs/revues` n'apparaît dans `ci.yml` qu'en commentaire, et les tests ne listent que `tests/`. CodeQL analyse les `.py`, déjà présents dans `main` : vert |
| Checks sur `d1e4a9f5` | verts ; jobs de tests sautés (PR documentaire) |
| Colonnes des tableaux modifiés | nombre constant dans chaque tableau |

**Non vérifié**
- Les réponses du mainteneur ne sont tracées que par la session (fichier, commits, handoff 8104116503). Hors des réponses du 27/12 reçues en contexte, je constate la cohérence de ces traces, pas leur source.
- Alertes CodeQL et réglage de CodeQL : HTTP 403.
- Batteries non relancées, sur consigne.
- Neuf captures sur onze non ouvertes.

**Questions pour `actuary`** : aucune. Le diff ne touche aucun `detail` ni `reference` du registre des tests.

**Tri ADR 0018** : aucun critère G ni E1 à E6 pour M-1 à M-7. Tous sont dans le périmètre de la branche.

---

*Note de la session (27/12/2026).* `/code-review` (effort `medium`, `bc2c0a61..d1e4a9f5`) a rendu trois constats : entrées manquantes des scripts versés (même objet que M-7) ; captures citées mais non versées ; comparaison de couverture de l'étape 7 non consignée. Les dix constats sont traités dans le commit qui verse ce rapport : fichiers et captures versés, couverture consignée à la rubrique 5 du fichier de revue, textes corrigés. Sur M-5 : l'emploi de `coder-approfondi` figurait dans le texte de l'option choisie par le mainteneur ; seuls les trois passages de `docwriter` tiennent au § 5, point 1, du plan.

*Relecture des corrections (`d1e4a9f5..12949247`, même agent, 27/12/2026)* : M-1 à M-7 et les constats de `/code-review` levés ; quatre mineurs de texte, R-1 (couverture du `.tex` et scripts exécutés), R-2 (périmètre de la revue `-3`), R-3 (captures manquantes, versées) et R-4 (renvois au fichier retiré), corrigés avec les textes proposés par l'agent.
