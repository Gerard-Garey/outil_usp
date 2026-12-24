# Revue finale complète, PR #681 (B3), `de29984..4f06768`

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur ; six mineurs, dont aucun ne touche un résultat. Le diff ne modifie ni `R/`, ni `app.R`, ni `tests/reference/`, ni `docs/latex/`, ni `DESCRIPTION` (`git diff --stat` vide sur ces chemins). Je n'ai rien écrit dans le dépôt : `git status` est vide et la tête inchangée.

## Critères d'acceptation

| Issue | Critère | État | Preuve |
|---|---|---|---|
| #655 | étiquette réellement posée sur un dépôt temporaire | rempli | test : 70 assertions sur 70. J'ai aussi posé `v4.1.0` avec le script sur une copie du vrai dépôt et un origin nu : code 0, les étiquettes existantes laissées telles quelles |
| #655 | message identique, ligne en `#` comprise | rempli | sans `--cleanup=verbatim`, le test échoue |
| #655 | cas négatifs, rien n'est poussé | rempli | message altéré (3 formes), autre cible, `Version` différente ; références d'origin et du clone comparées avant et après |
| #655 | règle des contrôles | rempli, réserve m1 | voir « Mutants » |
| #655 | garde-fous de l'ADR 0021, § 3 | rempli | déclencheur, nom, en-tête, ancêtre, non-déplacement, push d'une seule référence, checkout épinglé |
| #656 | 0 sur JS3, 1 sur des relevés altérés, un par point | rempli | JS3 : code 0, 2 feuilles admises (`BP`, `BP79`). A1 à A5 : un refus par point |
| #656 | règle des contrôles | rempli | 124 assertions sur 124 ; dossier vide : code 1 |
| #656 | batterie unitaire complète écrite dans l'ADR | rempli | ADR 0006, annotation du 24/12, point 4 |
| #657 | une seule définition d'une version | rempli | `CONTEXT.md` ; le § 8 de la feuille de route y renvoie |
| #657 | étiquette après la revue seulement | rempli | `CLAUDE.md`, `CONTEXT.md`, procédure, ADR 0021 et 0023 concordants |
| #657 | règle de numérotation | rempli | ADR 0023, point 4 ; les cas non tranchés sont renvoyés au mainteneur |
| #657 | écart de `v4.0.0` consigné | rempli | refait : une seule ligne diffère (`#463 : …`), objet `ed82a12`, cible `e25dc06` ; `v3.1.0` identique à son fichier |
| #657 | moment du relèvement, numéro porté par plusieurs états, changement en cours | rempli | ADR 0023, point 5 ; procédure, « Plan de correction », point 2 ; `01246fa` relève bien `Version` |
| #658 | assertion en CI sur six fonctions et quatre fichiers | rempli | 27 assertions sur 27, dont 18 comparaisons de code et 3 de texte |
| #658 | règle des contrôles | rempli, réserve m2 | voir « Mutants » |
| #658 | règle `outils_mesure_<objet>.R` | rempli | `.claude/rules/moteur.md`, dernière section |

## Constats (tous mineurs)

**m1. `yml_conforme()` ne voit pas tout ce qui peut neutraliser la pose** (`tests/unitaires/test_garde_etiquettes.R`, partie (d)).
- Scénario : trois modifications d'`etiquettes.yml` laissent le test vert, alors que l'en-tête annonce que le fichier « ne fait que le checkout et l'appel ».
- Mesure, `Rscript tests/unitaires/test_garde_etiquettes.R` sur copie, code 0 à chaque fois :
  - `shell: bash -c 'true' {0}` : le job serait vert sans rien poser ;
  - `ref: dev` sous le checkout : HEAD ne serait plus `main`, et la garde « ancêtre de main » perdrait son sens ;
  - un `env:` ajouté au niveau du job.
- Correction : comparer à une liste exacte toutes les lignes de code à partir de `jobs:`, comme `BLOC_ATTENDU` le fait pour l'en-tête, avec ces trois cas négatifs.
- Atténuation : une telle modification passe par une PR fusionnée par le mainteneur.

**m2. `affectations_fk()` manque deux formes d'affectation** (`tests/unitaires/test_copies_fk.R:41-67`).
- Mesure : `delayedAssign("fk_num", …)` ou `` base::`<-`(fk_num, …) `` dans un `tests/zz.R` : code 0.
- `.claude/rules/moteur.md` écrit pourtant « refuse toute affectation ».
- Correction : écrire « toute affectation par `<-`, `=`, `<<-` ou `assign()` », ou couvrir ces formes. Elles sont peu plausibles.

**m3. Le juge accepte sans rien dire un relevé dont une batterie unitaire est en échec** (`tests/juger_batterie_windows.R`, `lire_codes()`).
- Mesure : ligne `test_perequation.R` passée à « code de sortie 1 » dans `codes_de_sortie.txt` : « VERDICT : releve ACCEPTE », code 0, aucun avertissement sur ce point.
- C'est conforme à l'ADR 0006, point 4 (« le script du point 1 ne la juge pas »), et ce n'est pas un défaut du critère. Mais l'opérateur peut lire ACCEPTE comme l'acceptation de la batterie entière.
- Correction : imprimer un avertissement pour toute autre commande de code non nul, ou rappeler sous le verdict que la batterie unitaire se vérifie à part.

**m4. `README.md` (« Reproductibilité et tests », paragraphe Windows) n'est pas aligné.**
- Il cite le critère du 14/11/2026, sans le script ni la seconde condition (batterie unitaire complète verte sous Windows). `grep juger_batterie README.md` ne rend rien.
- Correction : une phrase et un renvoi à l'annotation du 24/12/2026.

**m5. Feuille de route, ligne 191 : « m-23 attend la décision du mainteneur ».** C'est dépassé par E-24/12 (B3, séance). La même mention est annotée ailleurs, pas ici. À corriger dans la consignation qui reste à faire.

**m6. `docs/revues/20261224-b3-etiquettes-et-batterie/README.md`** porte encore « Revue finale non faite » et « Les corrections […] restent à relire ». À mettre à jour, et verser le présent rapport avant la sortie du brouillon.

Aucun constat hors périmètre, donc pas de tri ADR 0018. Aucun constat ne demande de décision d'un expert.

## Vérifications exécutées

- **Tests touchés**, sous `LC_ALL=C.UTF-8` : trois fichiers, code 0 (7 s, 8 s et 48 s).
- **CI** : exécution 51584260806, `success` sur `4f06768`.
- **Mutants de `poser_etiquettes.sh`** : 12 contrôles neutralisés un par un, 11 détectés. Le survivant (unicité de la ligne `Version:`) me paraît une double sécurité, le motif de version refusant une valeur sur deux lignes ; je ne l'ai pas exécuté avec deux lignes.
- **Mutants de `test_copies_fk.R`** : code changé dans une copie ou dans la référence, commentaire changé, cinquième copie en `.R` et en `.r`, script supprimé, tous détectés. Seules les deux formes de m2 passent.
- **Mutants du juge et de la ligne FIN** : 5 sur 5 détectés (FIN retirée en succès, puis en échec ; écart recalculé ; marge stricte ; références modifiées).
- **Relevés altérés en ligne de commande** :
  - refusés, code 1 : FIN absente hors de la liste fermée, valeur de référence changée, comparaison tronquée, arbre modifié, code incohérent, UTF-16 ;
  - accepté, code 0 : relevé au SHA courant avec sa ligne FIN.
- **Voie de repli de l'ADR 0021** : bloc extrait de l'ADR et exécuté dans un bash interactif.
  - Cas nominal : étiquette posée.
  - Rien n'est poussé dans les huit autres cas remplis : étiquette déjà posée, sans `verbatim`, version fausse, cible inconnue, autre cible, push refusé, étiquette locale antérieure (non touchée), message vide.
  - Bloc collé sans être rempli : rien n'est poussé.
- **Traçabilité** : les décisions E-23/12 (CV-4), (CV-24), (CV-26) et (plan, 1) à (plan, 3) existent et disent ce que les ADR leur prêtent. Pour Q-67-1, Q-74-7, Q-76-2 et Q-82-3, j'ai seulement confirmé qu'elles figurent dans la feuille de route avec ces numéros de version.
- **Git** : aucun mot-clé de fermeture dans les messages de commit ; un `Closes` par ligne dans la PR ; les 10 commits ont pour auteur `Claude <noreply@anthropic.com>`.
- **`detail` ou `reference` du registre des tests** : aucun touché.

## Non vérifié

- Rien n'a été exécuté sous Windows ni sous Git Bash : ni le bloc de repli, ni les tests.
- Pas de batterie longue relancée. Je n'ai pas lu `actuary-1-critere-windows.md`. Dans le test de #656, j'ai lu le début, la fin et tous les intitulés d'assertions, pas chaque altération intermédiaire.
- m-64 et la consignation dans la feuille de route restent à faire ; je ne les ai pas jugés.

**Questions pour `actuary`** : aucune. Toute correction de m1 à m4 est à relire sur son diff avant la sortie du brouillon.
