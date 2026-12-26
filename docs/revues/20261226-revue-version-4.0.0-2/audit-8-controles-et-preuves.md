> *Note de la session principale (IA), 26/12/2026.* Ce rapport n'a pas été écrit par l'agent dans son fichier : le contrôle automatique lui a refusé la commande d'écriture (motif affiché : « Deception or Mistreatment of Humans »). En reprenant son brouillon, l'agent y a trouvé des affirmations inexactes (28 décisions au lieu de 22, nombres d'essais trop élevés, gardes dites éprouvées à tort) et a rendu par message la version corrigée ci-dessous. Elle est versée sur autorisation expresse du mainteneur (26/12/2026, réponse « Oui, après revérification »).
>
> **Preuves rejouées par la session** sur des clones de la branche (code identique à `bc2c0a61`) :
> - **N8-1, confirmé** : historique complet, « REFUSE », code 1 ; clone de profondeur 1, « ACCEPTE », code 0.
> - **N8-2, confirmé pour trois situations sur quatre** : sans `shiny` ni `plotly`, 109 assertions et code 0 ; aucun fichier de test, « 0 assertions », « OK », code 0 ; `quit(status = 0)`, pas de ligne TOTAL, fichier suivant non lancé, code 0. Le cas sans `git` n'est pas rejoué.
> - **N8-3, confirmé pour la première preuve** (budget de `fiche:foc` : 1 échec, code 1) et pour le filtre des chemins, lu dans `ci.yml`. La seconde preuve n'est pas rejouée.
> - **N8-4** : voir la fin de cette note.
> - **N8-5, confirmé** : « CONTROLES ECHEC », code 1, `reserve2 identical()` FALSE ; écriture du fichier avant le test du code de sortie, lue dans le script.
>
> N8-4 : rejeu en cours pour les six lignes de la concordance au moment du versement ; le reste repose sur le rapport.

# Audit de version, lot 8 (contrôles et preuves), tête auditée `bc2c0a61`

**Conclusion : conforme avec réserves.**
- Les contrôles éprouvés savent échouer. Les réserves portent sur ce qu'ils ne voient pas, et sur des gardes qu'aucun test ne surveille.
- Aucun effet trouvé sur σ_USP, un verdict ou une p-value.
- Un constat est majeur à la lettre de la fiche (N8-5).

Sorties brutes et scripts d'essai : dossier de travail hors du dépôt (`etape7/8/res/`, `etape7/8/outils/`).

## 1. Verdicts (22 décisions)

**Confirmées (19)**
- D-99 : seule la présence du champ est contrôlée, comme décidé.
- D-115, D-116, D-117, D-118, D-120 : pose d'étiquette éprouvée sur dépôts temporaires.
- D-122 à D-127 : règles du juge retrouvées dans le code ; cas négatifs exécutés pour L1 et L2, L3 est seulement imprimée.
- D-163 : par lecture, la CI verte étant attestée par la revue finale de B6.
- D-164 : appliquée aux deux scripts de B6 ; un script plus ancien y échappe (N8-5).
- D-183 : par lecture et md5.
- D-184 : σ_USP `identical()` entre B = 99 et B = 150 sur quatre cas.
- D-185 : par lecture.
- D-188 : extrait altéré de 1e-8 sur une valeur listée, ou de 2e-6 sur σ_USP, refusé.
- D-189.

**Renvoyées à un constat déjà ouvert (2)** : D-119 (CV-3, #690) et D-158 (CV-16, #702). Aucun fait nouveau ; les md5 du tableau de #670 sont ceux de la tête.

**Renvoyée à un constat nouveau (1)** : D-128, voir N8-1.

## 2. Constats

### N8-1 : même relevé Windows, refusé ou accepté selon la profondeur du clone
*Décision à reconfirmer (D-128), importance normale. Répond à la question 1 d'`architect`.*

- **Emplacement** : `tests/juger_batterie_windows.R:686-734`, `controler_references()` et `juger_dossier()`.
- **Preuve** : `Rscript tests/juger_batterie_windows.R docs/revues/20261130-js3-jalon/poste-windows`
  - historique complet : « REFUSE », code 1 (références du SHA relevé différentes de celles de HEAD) ;
  - `git clone --depth 1` : « ACCEPTE », code 0, avec un simple avertissement « SHA inconnu du depot ».
- Dans le second cas, les références sont les mauvaises : 18 feuilles diffèrent par cas lognormal, dont le verdict et la p-value retenue de Bartels. La garde sur les valeurs imprimées ne le voit pas.
- **Effet** : qui lit le code de sortie accepte un relevé que le script n'a pas pu rattacher à ses références. Ce comportement est écrit dans l'ADR 0006 (24/12, point 3).
- **Solutions** :
  1. refuser si l'accord n'est pas vérifiable, avec le remède dans le message (`git fetch --unshallow` ou `--references`) ;
  2. ajouter une troisième issue « NON VERIFIABLE », code 2 ;
  3. maintenir, et écrire dans #678 que l'avertissement vaut refus.
- **Avis** : solution 1, avec #701, avant le gel.

### N8-2 : batterie unitaire « verte », code 0, alors que des blocs n'ont pas tourné
*Décision à reconfirmer (ADR 0006, 24/12, point 4), fait nouveau sur #701, importance normale. Répond à m-71.*

- **Emplacement** : `tests/test_unitaires.R:360-382`.
- **Preuves**, toutes en code 0 :

| Situation | Bilan |
|---|---|
| `test_application.R` sans `shiny` ni `plotly` | 109 assertions au lieu de 188 |
| `test_garde_etiquettes.R` sans `git` | 14 au lieu de 72 |
| aucun fichier de test trouvé | « 0 assertions », « OK » |
| `quit(status = 0)` dans un fichier, mode séquentiel | pas de ligne TOTAL, le test faux suivant n'est pas lancé (en `--parallele` : code 1) |

- **Cas réel** : la batterie Windows du 27/11 (4 611 assertions, code 0) porte quatre lignes « [saute] » et une partie dite non testée (`docs/revues/20261126-jalon-3.1.1/poste-windows/information-main/sortie_test_unitaires.txt`, l. 41, 45-47, 171). Le passage du README qui en rend compte ne les mentionne pas.
- **Effet** : la seconde condition de la batterie avant l'étiquette peut être remplie sans dire ce qui a tourné.
- **Solutions** :
  1. dans #701, exiger la ligne TOTAL et un nombre d'assertions non nul, lister les « [saute] » et refuser ceux hors d'une liste admise ;
  2. dans le lanceur, compter les sauts et échouer sans fichier de test ; installer `shiny` et `plotly` par le hook ;
  3. maintenir, la sortie brute étant versée.
- **Avis** : solution 1 avant le gel ; de la 2, le hook et le cas « aucun fichier ».

### N8-3 : une PR documentaire peut être verte et casser des tests lancés seulement après la fusion
*Décision à reconfirmer (filtre des chemins, #123), importance normale. Élargit m-61.*

- **Emplacement** : `.github/workflows/ci.yml:67` et `:75`.
- **Fait** : au moins sept fichiers de `tests/unitaires/` lisent `docs/latex/`, `docs/tableaux/`, `docs/specifications/` ou `docs/revues/`. Aucun de ces chemins ne déclenche les tests unitaires ; les trois derniers ne déclenchent pas non plus la concordance.
- **Preuves sur copie** :
  - budget de `fiche:foc` porté à 16 000 dans `CONVENTIONS.md` : `test_controle_doc_nd.R` échoue, alors que le filtre saute les lots ;
  - « Les quatre autres lignes de la base » écrit « Les 4 autres lignes » dans le `.tex` : concordance `--strict` à 0 écart, mais l'assertion de `test_concordance_doc_moteur.R:635` devient fausse.
- **Précédents** : les PR #193 et #480 ont touché de tels fichiers sans code ; suite non vérifiée.
- **Effet** : `main` peut devenir rouge juste après une fusion verte.
- **Solutions** :
  1. ajouter ces chemins au filtre `moteur` ;
  2. la même chose, avec un test qui confronte le filtre aux chemins lus ;
  3. maintenir, et faire lancer ces tests par la skill `compiler-doc`.
- **Avis** : solution 1, avant la cible de l'étiquette (règle d'ordre de l'ADR 0021).

### N8-4 : des gardes refusent bien, mais aucun test ne verrait leur disparition
*Décision à reconfirmer (portée de Q-79-5 pour le code antérieur), importance normale.*

Gardes neutralisées une à une, ou ensemble pour la concordance, sans faire échouer leur test :
- `tests/concordance_doc_moteur.R`, l. 2219, 2262, 2323, 2337, 2361, 2371 retirées ensemble : 155 assertions sur 155 vertes, code 0 ;
- `tests/juger_batterie_windows.R`, l. 165, 277, 332, 514, 589, 638 ;
- `tests/patcher_reference.R`, l. 267 et 295 notamment ;
- `tests/regenerer_et_rendre_compte.R`, l. 310, 336, 337, 362, 534, 536, 537 notamment ;
- `tests/comparer_references.R:420`, code de sortie d'une bascule refusée.

**Exécutées directement, ces gardes refusent.** Pour la concordance, chaque catégorie a été provoquée seule ; celle du registre l'a été au niveau de sa fonction. Non éprouvées directement : `regenerer_et_rendre_compte.R`, l. 273, 284, 295, et l. 535 isolément.

- **Effet** : aucun aujourd'hui ; une modification future pourrait désarmer ces contrôles sans alerte.
- **Solutions** :
  1. un commit `tests:` ajoutant un cas négatif par garde ;
  2. écrire que Q-79-5 ne vaut que pour l'avenir ;
  3. la solution 1 pour la concordance seule.
- **Avis** : solution 1.

### N8-5 : `tableau_levee_mw04.R` certifie un tableau versé sans cas négatif
*Défaut, **majeur** à la lettre de la fiche (contrôle sans cas négatif qui certifie un tableau de `docs/tableaux/`). À trier par la session et le mainteneur.*

- **Emplacement** : `tests/tableau_levee_mw04.R:133-139, 204, 228-235` ; tableau `docs/tableaux/20261121-issue567-levee-mw04.md`, cité par l'ADR 0005.
- **Faits** :
  - aucun cas négatif ;
  - à la lecture, le fichier est écrit même si un contrôle échoue ;
  - le moteur « après » est l'arbre de travail, donc le tableau n'est pas rejouable à SHA figé.
- **Preuve** : relancé à la tête, il rend « CONTROLES ECHEC », code 1 (`reserve2 identical() avant / après : FALSE`). Dans la section 2, seule la ligne de l'intervalle bootstrap diffère du tableau versé, σ_USP compris dans ce qui est inchangé. Cause de cet écart non recherchée.
- **Atténuation** : script antérieur à la règle.
- **Solutions** :
  1. ajouter les cas négatifs et figer le moteur « après » à `f9eaff76`, commit qui a versé script et tableau ;
  2. écrire dans l'en-tête et le tableau qu'il ne se rejoue qu'à ce commit ;
  3. maintenir.
- **Avis** : solution 2 au minimum.

## 3. Mineurs

- **m-1** `tests/juger_batterie_windows.R:147-185` : relevé accepté si `fin` précède `debut`, ou si l'état « apres » est placé avant les commandes (exécuté).
- **m-2** `tests/concordance_doc_moteur.R:2466-2481` : option inconnue ignorée ; `--strcit` donne 1 écart et code 0 (exécuté).
- **m-3** `tests/concordance_doc_moteur.R:2368-2375` : 310 chemins lus peuvent tomber à 0 sans écart (exécuté).
- **m-4** `tests/controle_doc_nd.R:1164-1174` : sous `--bloquant`, un seul label `-fin` absent ou en chiffres romains, ou un journal vide ou coupé, donne le code 0 (exécuté).
- **m-5** `tests/unitaires/test_controle_doc_nd.R:1103` : passe de mesure réelle absente des lots de la CI d'après les workflows, et sans marque « [saute] ».
- **m-6** `.claude/workflows/circuit-technique.js:487` : `--lot=1/3` compte comme batterie complète (simulé).
- **m-7** `.claude/outils/fiches_jumelles.sh` : modèle et effort des fiches non dédoublées non contrôlés (exécuté).
- **m-8** `.github/actions/blas-reference/controle_blas.R` : aucun cas négatif suivi ; les chemins fautifs essayés sont refusés.
- **m-9** Messages faux : `test_application.R:1870` et `test_application_partie_2.R:1554` (« attendu en CI ») ; `test_controle_doc_nd.R:747` (annonce 8 débordements, en vérifie 7).
- **m-10** Commentaires périmés : `tests/outils_tests.R:8`, `:662` (seize scripts, 30 aujourd'hui) et `:103` (six cas, sept aujourd'hui) ; `tests/patcher_reference.R:9` (~12 400 valeurs, environ 58 000 pour `premium`) ; `tests/test_reproductibilite.R:4-6` (deux cas manquent).
- **m-11** `.claude/outils/bilan_journal.sh` : ligne illisible ignorée sans le dire (exécuté).

## 4. Vérifications exécutées

- **Tests nommés, tous verts** : juge 123, étiquettes 72, concordance 155, contrôles ND 338, comparateur 42, comparaison des références 31, patch 21, régénération 76.
- **Juge** : 8 mutants, 2 tués ; 10 relevés altérés, 8 refusés et 2 acceptés (m-1).
- **Comparateur** : 11 mutants, 8 tués ; les 3 survivants (l. 409, 463, 483) n'ont pas été examinés un par un.
- **Patch** : 15 mutants, 1 tué ; 14 objets, 13 refusés. Le 14e, une p-value remplacée par `NA`, est admis par conception.
- **Régénération** : 25 mutants, 13 tués.
- **Bascule `reserve2`** : intact, code 0 ; tirage à 2e-6, verdict ou entier modifié, code 1.
- **Workflows, blocs exécutés localement** : `references.yml`, `pdf-invariant.yml`, agrégat et garde du fichier de revue de `ci.yml` conformes. Un PDF altéré à la main passe, limite déjà écrite dans la skill.
- **`circuit-technique.js`** : 15 scénarios simulés, 14 conformes (m-6).

## 5. Questions

- **Au mainteneur** : N8-1 à N8-5.
- **À `actuary`** : aucune.
- **À la consultation 9** : `echec_attendu()` compte toute erreur comme un échec attendu ; sans effet, aucun appel actif.

## 6. Couverture manquante et écarts aux consignes

- **Lu en entier** : les scripts, lanceurs et tests nommés du lot, `.github/`, `.claude/hooks/`, `.claude/outils/`, `circuit-technique.js`, `settings.json`, `rules/moteur.md` et les skills `verifier-reproductibilite` et `compiler-doc`.
- **Lu en partie** : les fiches d'agents et les skills `audit-main-gpt` et `periode-gpt`.
- **Non lu** : `tests/marques_remplissage.tex`, `tests/doc_remplissage.tex` (lus au lot 9), les journaux de la CI et les réglages GitHub.
- **Non exécuté** : rien sous Windows ; aucun workflow sur GitHub ; pas de mesure du remplissage (`pdflatex` absent) ; tableau de #670 non rejoué.
- **Tableau de #669 non rejoué** : lancé sur deux processus, arrêté à cinq minutes, sans résultat.
- **Écarts aux consignes de mesure** : `test_concordance_doc_moteur.R` a pris 6 min 46 s, au-delà des cinq minutes ; parfois plusieurs processus R en même temps.
- **Dépôt** : rien écrit ; `git status` vide.
