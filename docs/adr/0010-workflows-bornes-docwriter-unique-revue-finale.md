---
status: accepted
date: 2026-09-24
---

# Les circuits d'agents sont mis en œuvre par des workflows bornés qui n'écrivent pas dans le dépôt ; un seul passage de `docwriter` par branche ; audit léger en cours d'implémentation, revue finale complète avant fusion

## Contexte

`CLAUDE.md`, § « Sous-agents », définit quatre circuits types (évolution méthodologique, correction de conformité réglementaire, correction technique, documentation seule) que la session principale orchestre à la main : elle lance chaque agent, relit son compte rendu, relance le suivant. Trois coûts sont apparus au fil des branches A à C (21-24 septembre 2026) :

- **Coût de lecture des vérificateurs.** La fiche `audit` demande d'appliquer chaque point de contrôle à « la modification examinée » mais ne dit pas comment la délimiter ; en pratique l'agent relit les fichiers entiers (`R/engine.R` dépasse 4 300 lignes). Le corps de l'issue #68 estime à environ 50 % l'économie d'un audit qui lit `git diff main...HEAD` et les seules fonctions touchées, avec leurs appelants et appelés.
- **Coût de `docwriter`.** Le `.tex` dépasse 8 000 lignes (8 451 au 24/09/2026 ; « plus de 7 000 » dans #68) ; un passage coûte de l'ordre de 0,2 à 0,3 M de tokens (estimation d'`architect`, reprise par le mainteneur dans #68). La branche C a fait passer `docwriter` après chaque issue (`6c7ff76`, `03a5b0d`, `648af47`, `ca813a3`, `6366119`, `c2f2307`), puis une dernière fois en fin de branche (`8d55268` à `e7bfdf9`) pour reprendre les fiches que la revue finale et les décisions M23 à M25 avaient rendues fausses : les passages intermédiaires ont été partiellement réécrits.
- **Coût d'une reprise non bornée et absence de garde-fous.** Les sous-agents héritent des permissions de la session, et `.claude/settings.json` autorise `git commit` et `git push -u origin claude/*` sans dialogue. Rien n'empêche aujourd'hui un agent lancé dans un circuit de commiter, de pousser, de régénérer une référence de `tests/reference/` ou de créer une issue — quatre actes que `CLAUDE.md` (« Git et GitHub ») et l'ADR 0007 réservent à la session principale ou au mainteneur.

**Ce que la branche C a montré sur la profondeur des audits.** Pendant C, les audits ont été ciblés sur chaque correction (audits légers ayant conduit aux patchs `236c9f3`, `c5baa1a`, `5ce94a2`). Ils n'ont pas vu que le `detail` du contrôle « Convergence multi-demarrages » imprimait le code de retour d'`optim()` du démarrage retenu, grandeur qui dépend de la plateforme (code 0 sous Linux, 52 sur le poste pour le cas d'audit 187) ; c'est la CI qui l'a révélé, d'où la décision M23. Le mainteneur a alors imposé une **revue finale complète** avant la fusion de C (second commentaire de #68, 23/09/2026). Appliquée le 24/09 sur le `git diff main...HEAD` entier, elle a produit quatre constats que les audits ciblés n'avaient pas produits : le test anti-bruit reposait sur des perturbations aléatoires et non sur des motifs de signes déterministes (`473ba49`) ; des nombres issus du bootstrap, du jackknife et de l'optimiseur étaient imprimés dans les `detail` de `usp_tests()` et pouvaient rougir la CI par dérive de plateforme (`0faa5b7`, décision M24) ; les bornes numériques de γ étaient répétées en dur au lieu d'être lues dans `BORNES_GAMMA` (`63d9784`) ; le verdict du contrôle KKT portait sur le seul démarrage retenu, départagé par l'ordre de la grille et variable selon la plateforme, avec des verdicts divergents entre démarrages à l'optimum dans 13 jeux sur 60 (`676e865`, décision M25). Aucun de ces constats n'a changé σ_USP ni un verdict ; tous auraient pu faire échouer la CI ou mettre dans le dossier une affirmation dépendante de la machine. Le détail est dans `docs/feuille-de-route.md`, fiche C et § 4 (M23 à M26).

Le présent ADR consigne les décisions du mainteneur portées par l'issue #68 : les huit principes de son corps (23/09/2026), la règle « un seul passage de `docwriter` par branche » de son premier commentaire (M21, 23/09/2026) et la règle « audit léger en cours, revue finale complète avant fusion » de son second commentaire (M26, 23/09/2026, confirmée le 24/09/2026). Il ne rouvre aucune décision de l'ADR 0007 : il en précise l'exécution à l'intérieur d'une branche de travail.

## Décision

### Cadre des workflows d'agents (huit principes, corps de #68)

Un **workflow** est la mise en œuvre exécutable d'un circuit type de `CLAUDE.md` : une séquence d'appels d'agents, avec leurs entrées, leurs sorties et leurs conditions d'arrêt, écrite dans `.claude/workflows/`. Le premier est `circuit-technique <issue>`, qui met en œuvre le circuit 3 (`coder` → `audit`). Tout workflow respecte les huit principes suivants.

1. **Lancement sur commande explicite du mainteneur** uniquement. Aucun hook, aucune session cloud, aucun agent ne lance un workflow de sa propre initiative.
2. **Aucune écriture dans l'historique ni dans l'état partagé du projet par un workflow** : ni `git commit`, ni `git push`, ni régénération ou patch d'une référence de `tests/reference/`, ni création d'issue (`issue_write`). Le workflow laisse un répertoire de travail modifié et des rapports ; la session principale commite après lecture, comme le prévoit déjà la fiche `coder` (« ton travail s'arrête au répertoire de travail »). L'interdiction est **explicite dans le workflow et dans les fiches**, parce que les permissions héritées de `.claude/settings.json` ne l'imposent pas.
3. **Arrêt à tout point de décision** : dès qu'un constat appelle un arbitrage méthodologique (`actuary`), une décision du mainteneur (question M, visa M3 d'un changement de σ_USP ou de verdict) ou fait apparaître une contradiction entre deux vérificateurs, le workflow s'arrête et rend les rapports en l'état. Il ne tranche pas, ne réconcilie pas, ne contourne pas.
4. **Boucle bornée à une reprise** : au plus deux tours `coder` → `audit`. Si le second audit n'est pas **conforme** ou **conforme avec réserves** mineures, le workflow s'arrête avec les deux rapports ; la suite revient à la session principale et au mainteneur.
5. **Vérificateurs ciblés sur le diff** : pendant l'implémentation, `audit` lit `git diff main...HEAD` (ou le diff de la correction, au second tour) et les fonctions touchées avec leurs appelants et appelés, pas les fichiers entiers. C'est l'**audit léger** du point 10 ci-dessous ; il ne remplace pas la revue finale.
6. **Sortie structurée obligatoire** : chaque constat d'un vérificateur porte sa gravité (bloquant / majeur / mineur), une citation `fichier:ligne`, et la mesure exécutée qui le fonde (commande et sortie). Un constat sans mesure ni emplacement n'est pas recevable ; la forme exacte de cette sortie (`schema` de l'agent) est fixée par `coder` dans le workflow et la fiche `audit`.
7. **Tout contrôle mécanique est un script, jamais un agent** : compter, comparer aux références, vérifier la concordance documentation ↔ moteur, détecter un nom de fonction introuvable relèvent de `tests/` (`test_reproductibilite.R`, `comparer_references.R`, `concordance_doc_moteur.R`, `test_unitaires.R`) et de la CI. Un agent lit le résultat d'un script ; il ne refait pas le décompte à la main. Corollaire : un besoin de contrôle récurrent qui n'a pas de script en appelle un (issue), pas un agent de plus.
8. **Modèle léger pour les étapes mécaniques** (lancement des batteries, mise en forme des rapports, collecte du diff), modèle complet pour la lecture du code et le jugement. Le réglage `model` de chaque étape est fixé dans le workflow ; les fiches d'agents gardent leur modèle propre pour les invocations hors workflow.

### Règle 9 — un seul passage de `docwriter` par branche, en fin de branche (M21)

`docwriter` intervient **une seule fois par branche de travail, à la fin**, sur l'état final du code. La documentation n'est livrée qu'à la fusion : son retard sur le code pendant la vie d'une PR brouillon est sans conséquence, et le script de concordance documentation ↔ moteur (#65, `tests/concordance_doc_moteur.R`) signale entre-temps les noms de fonctions et décomptes devenus faux. Conditions :

- **un commit `docs:` par issue** dans ce passage unique, pour conserver la traçabilité issue → code → documentation exigée par le dossier (chaque commit renvoie à son issue et recompile le PDF, ADR 0008) ;
- **`coder` ne modifie plus le `.tex`** ; il **liste dans chaque message de commit la surface d'impact documentaire** (fiches, tableaux 1 et 2, décomptes, fonctions citées, encadrés de portée), liste dont `docwriter` part au lieu de rescanner le document ;
- **validation d'`actuary` une fois, en fin de branche, sur le diff du `.tex`** (`git diff main...HEAD -- docs/latex/doc_tests_usp.tex`), et non fiche par fiche au fil des issues ;
- **exceptions** : les commits `docs:` préparatoires qui protègent la suite (les labels nommés de la branche C, `a956326`) ; les branches où le document porte la décision et précède le code (amendement d'ADR, lecture réglementaire établie avant l'implémentation, circuit 2).

Cette règle précise le point 2 de l'ADR 0007 (« un commit par issue qui change un résultat ») sans le modifier : les commits de code restent un par issue à résultats ; les commits de documentation sont regroupés en fin de branche mais restent un par issue. Elle précise aussi la phrase de `CLAUDE.md` « sur une même branche, `docwriter` passe après `coder`, jamais en parallèle » : « après » signifie désormais « après le dernier commit de code de la branche ».

### Règle 10 — audit léger en cours d'implémentation, revue finale complète avant la sortie du brouillon (M26)

Pendant l'implémentation, un audit peut être **léger** : limité au diff d'une correction et aux fonctions touchées (principe 5). Avant la **sortie du brouillon** de la PR, une **revue finale complète** est obligatoire :

- **périmètre** : `git diff main...HEAD` en entier ; chaque fonction touchée lue avec ses appelants et ses appelés ; batteries complètes (`tests/test_reproductibilite.R`, `tests/test_unitaires.R`, script de concordance) ; scénarios adverses — cas limites, perturbations des données, régimes δ̂ intérieur / δ̂ au bord / volumes constants ; cohérence code ↔ tests ↔ `.tex`. Coût estimé 0,2 à 0,4 M de tokens. La relecture intégrale du moteur **hors diff** reste réservée à la remise du dossier (jalon JF) *[annotation du 08/11/2026 : la remise ne suit plus JF ; la relecture intégrale de JF est complétée par le passage de remise KR, sur le diff cumulé depuis `9f7290f` — annotation en fin de fichier]* ;
- **vérificateurs selon les déclencheurs de `CLAUDE.md`** : `audit` complet dès que `R/` ou `tests/` sont touchés ; `app-review` complet si `app.R` ou `R/display_helpers.R` le sont ; `regulatory` si une formule, un paramètre ou un barème l'est ; plus `/code-review` sur l'état final. `actuary` garde sa validation de fond (règle 9 pour le `.tex`) ;
- **toute correction postérieure à la revue finale est revue à son tour**, sur le diff de la correction, avant la sortie du brouillon. Une revue finale suivie d'une correction non revue n'est pas une revue finale ;
- le workflow `circuit-technique` reste en audit léger : la revue finale est une étape de fin de branche, lancée par le mainteneur (principe 1), hors de la boucle bornée du principe 4.

## Options écartées

- **Circuit méthodologique (circuit 1) en un seul workflow** : `actuary` → `coder` → `audit` → `docwriter` → `actuary` enchaînés sans arrêt. Écarté : le circuit 1 comporte par construction des points de décision (spécification à valider, changement de résultats à viser) que le principe 3 impose de rendre à la main ; et la règle 9 place `docwriter` en fin de branche, hors de tout circuit par issue. On commence par le circuit 3, le seul sans décision intermédiaire.
- **Réconciliation automatique entre vérificateurs** (un agent qui tranche quand `audit` et `actuary` divergent) : contraire au principe 3 et à la règle de `CLAUDE.md` « quand le texte admet deux lectures, le mainteneur tranche ».
- **Contre-vérification adversariale** (un second `audit` chargé de contredire le premier) : double le coût de vérification pour un gain non mesuré ; la revue finale complète (règle 10) répond au risque constaté sur C à moindre coût, et la CI reste le détecteur ultime des dépendances à la plateforme.
- **Revue intégrale multi-agents à chaque branche** : coût prohibitif ; réservée à JF, où `audit`, `app-review`, `regulatory` et `docwriter` relisent l'ensemble hors diff.
- **`docwriter` après chaque issue** (pratique de C) : maintient la documentation à jour en continu, mais multiplie les passages à 0,2-0,3 M de tokens et réécrit des fiches que la revue finale rend fausses ; la traçabilité est préservée par le commit `docs:` par issue et par la liste de surface d'impact de `coder`.
- **Audits légers seuls, sans revue finale** (pratique de C avant le 24/09) : c'est le mode qui a laissé passer le code 52 dans un libellé jusqu'à la CI.
- **Audit complet à chaque correction** : sûr mais inabordable sur une branche de six issues ; la règle 10 borne le coût en concentrant la lecture complète en un point.
- **Interdictions du principe 2 portées seulement par `.claude/settings.json`** (retrait de l'autorisation `git commit` / `git push`) : bloquerait aussi la session principale, qui a besoin de ces commandes ; l'interdiction est donc écrite dans le workflow et les fiches, et le principe 7 la rend vérifiable (le workflow refuse ces commandes, ce qui se teste).

## Conséquences

- **Aucun effet sur les résultats** : ni `R/engine.R`, ni `tests/reference/` ne sont touchés par #68. Les références restent identiques.
- **Ce qui reste à faire pour clore #68**, par `coder` (domaine `claude:`, un commit, puis audit léger du diff — le workflow n'est pas du R : relecture des permissions et des interdictions), liste de travail exécutable :
  1. `.claude/workflows/circuit-technique.<ext>` (extension selon le format que Claude Code accepte pour les workflows ; l'issue propose `.js`, à vérifier contre la documentation de Claude Code avant d'écrire, et à consigner dans le message de commit) : entrée `<issue>` ; étapes `coder` (implémentation) → scripts (`Rscript tests/test_unitaires.R`, `Rscript tests/test_reproductibilite.R`, `Rscript tests/concordance_doc_moteur.R`) → `audit` léger sur `git diff main...HEAD` → au plus une reprise `coder` → `audit` sur le diff de la correction → arrêt ; refus explicite de `git commit`, `git push`, de toute écriture dans `tests/reference/` et de `issue_write` (principe 2) ; arrêt avec rapports sur tout constat bloquant ou majeur qui appelle `actuary` ou le mainteneur (principe 3) ; `model` léger pour les étapes de scripts et de mise en forme (principe 8) ; sortie structurée des constats (principe 6).
  2. Fiche `.claude/agents/audit.md` : distinguer **audit léger** (diff + fonctions touchées avec appelants et appelés, par défaut dans un workflow ou pendant l'implémentation) et **revue finale complète** (règle 10, périmètre et scénarios adverses énumérés) ; forme structurée des constats (gravité, `fichier:ligne`, mesure exécutée) ; rappel qu'il n'écrit rien dans le dépôt et ne commite pas.
  3. Fiche `.claude/agents/coder.md` : retirer la règle « chaque modification du code s'accompagne de la mise à jour du `.tex` dans le même travail » et la compilation du PDF de la « Vérification avant de rendre la main » (elles passent à `docwriter`, règle 9) ; ajouter « ne modifie pas `docs/latex/` » et « le message de commit proposé liste la surface d'impact documentaire » ; rappeler l'interdiction de `git commit`, `git push`, régénération et `issue_write` dans un workflow (principe 2) ; mentionner que la revue finale peut lui renvoyer des corrections, chacune revue sur son diff (règle 10).
  4. Fiche `.claude/agents/docwriter.md` : « un seul passage par branche, en fin de branche, à partir des surfaces d'impact listées par `coder` ; un commit `docs:` par issue ; le diff du `.tex` est soumis à `actuary` une fois » (règle 9) ; la section « Surface d'impact » existante devient la grille de lecture de ces listes.
  5. Fiche `.claude/agents/actuary.md` : « Quand on te demande de valider une modification » précise que la validation du `.tex` se fait une fois en fin de branche sur `git diff main...HEAD -- docs/latex/` (règle 9).
  6. Fiche `.claude/agents/app-review.md` : distinguer revue légère (diff) et revue finale complète avant la sortie du brouillon si `app.R` ou `R/display_helpers.R` sont touchés (règle 10).
  7. `CLAUDE.md`, § « Sous-agents » : présenter les workflows de `.claude/workflows/` comme la mise en œuvre des circuits, renvoyer au présent ADR pour les huit principes ; § « Circuits types » : ajouter la règle 9 (un passage `docwriter`, en fin de branche, un commit `docs:` par issue, `coder` ne touche pas au `.tex`) et la règle 10 (audit léger en cours, revue finale complète avant la sortie du brouillon, correction postérieure revue à son tour) ; préciser la phrase « `docwriter` passe après `coder` ».
  8. Critères d'acceptation (fiche O de `docs/feuille-de-route.md`, étape 2) : le workflow refuse `git commit`, `git push`, toute régénération et `issue_write` ; une reprise au plus ; `audit` lit le diff ; M21 et M26 figurent dans `CLAUDE.md` ; **essai du workflow par le mainteneur** sur commande explicite (principe 1), consigné dans la PR #74.
- **Portée dans le temps** : les règles 9 et 10 s'appliquent dès la branche O (aucun passage `docwriter` n'y est prévu, aucun `.tex` n'y étant touché ; revue finale complète à l'étape 6 de la fiche O), puis à D, E1, E2 et F. *[Rectifié le 24/09/2026 : le `.tex` a été touché dans O par `a29cc09` (commit `docs:` minimal après la CI `--strict`, M32, annotation ci-dessous), puis par le passage `docwriter` unique de fin de branche, `9bf3534` (M27, #76), `0e4d911` (#67), `79a8681` (#76) — conforme à la règle 9, la prévision « aucun `.tex` » étant seule fausse.]* La règle 10 a déjà été appliquée une fois, sur C, avant sa consignation ici.
- **Ce que l'ADR ne règle pas** : le coût réel d'un audit léger contre un audit complet n'a pas été mesuré sur ce dépôt (les « ≈ −50 % » et « 0,2-0,4 M » sont des estimations) ; une mesure sur les premières branches qui appliquent les règles 9 et 10 pourra les réviser. La forme technique des workflows Claude Code (format de fichier, champs `schema` et `model`) est celle que `coder` vérifiera ; si la plateforme ne permet pas d'imposer le principe 2 par construction, il reste imposé par les fiches, et la session principale vérifie `git status` et `git log` après chaque workflow.

Issues : #68 (corps : huit principes ; premier commentaire : M21 ; second commentaire : M26), #65 (script de concordance sur lequel s'appuie la règle 9), #22 (constats de C ayant motivé M26 : commits `473ba49`, `0faa5b7`, `63d9784`, `676e865`). Voir ADR 0007 (branche de travail, un commit par issue à résultats), ADR 0008 (PDF recompilé avec chaque commit du `.tex`), `docs/feuille-de-route.md` (fiche C, fiche O étape 2, § 4 décisions M21, M23 à M26), `CLAUDE.md` § « Sous-agents ».

---

## Amendement du 24 septembre 2026 — principe 8 sans `model` fixé ; une question pour `actuary` n'est pas un point d'arrêt (principe 3)

### Ce que l'audit léger du premier workflow a fait apparaître

Le commit `8f12559` (`claude:`, #68) a mis en œuvre la liste de travail des « Conséquences » : `.claude/workflows/circuit-technique.js`, les fiches d'agents, `CLAUDE.md`. Son audit léger, puis la lecture du mainteneur, ont relevé deux points où la lettre des principes 3 et 8 ne convenait pas à ce que la plateforme et le circuit 3 permettent réellement.

- **Principe 8.** Il demandait un « modèle léger » pour les étapes mécaniques et un « modèle complet » pour le jugement, le réglage `model` de chaque étape étant fixé dans le workflow. Or le seul modèle dont la disponibilité est garantie dans toute session (poste local, session cloud, CI un jour) est celui de la session qui lance le workflow ; un nom de modèle écrit en dur dans le fichier est une dépendance à un catalogue extérieur au dépôt, qui peut changer sans que rien dans le dépôt ne le signale, et qui ferait échouer un workflow pour une raison sans rapport avec le code audité.
- **Principe 3.** Il faisait de tout « constat qui appelle un arbitrage méthodologique (`actuary`) » un point d'arrêt. Mais les fiches `coder` et `audit` produisent aussi des **questions** pour `actuary` qui ne sont pas des constats : un doute de `coder` sur la portée d'une spécification (`doutes_actuary` du rapport d'implémentation), une interrogation d'`audit` sur la pertinence statistique d'un choix qu'il juge par ailleurs correctement codé (`questions_actuary`). Ni l'un ni l'autre ne désigne un défaut du code ; traiter ces questions comme un arrêt bloquerait sans motif un travail par ailleurs conforme, et les rendre à `coder` pour reprise (principe 4) lui demanderait de trancher une question qui n'est pas la sienne.

### Décision

1. **Principe 8, réécrit.** Aucun `model` n'est fixé dans un workflow. Les étapes mécaniques — **Préparation** (état du dépôt) et **Vérification** (exécution des batteries, contrôle des garde-fous du principe 2, mise en forme) — sont lancées avec `effort: 'low'` et **héritent du modèle de la session** ; les étapes de lecture du code et de jugement (`coder`, `audit`) sont lancées sans réduction d'effort, et héritent de même. L'interdiction vaut pour les **workflows seulement** : les fiches d'agents (`.claude/agents/*.md`) **gardent leur `model` propre** pour les invocations hors workflow (`actuary`, `architect` : fable ; `audit`, `coder`, `docwriter`, `regulatory` : opus ; `app-review` : sonnet), comme le disait déjà la seconde phrase du principe 8 initial. La distinction « léger / complet » du principe initial est conservée dans son intention (dépenser peu sur ce qui ne demande pas de jugement) mais portée par le seul réglage d'effort, qui ne dépend d'aucun catalogue de modèles.
2. **Principe 3, précisé.** Un **constat** (défaut du code, changement de σ_USP ou de verdict à viser, contradiction entre vérificateurs) reste un point d'arrêt : le workflow s'arrête avec le statut « arrêté » et rend les rapports. Une **question pour `actuary`** qui n'est pas un constat — `doutes_actuary` de `coder`, `questions_actuary` d'`audit` — **ne provoque ni arrêt ni reprise** : le workflow va à son terme et finit avec un statut distinct, **« terminé avec questions »**, les questions réunies **en tête du rapport** final. La session principale les porte à `actuary` avant de commiter, ou les consigne dans l'issue ; le workflow ne les tranche pas et ne les fait pas trancher par `coder`. Trois statuts de fin existent donc : « terminé », « terminé avec questions », « arrêté ».
3. **Deux points confirmés tels que mis en œuvre par `8f12559`**, parce qu'ils ont été discutés et pourraient être remis en cause plus tard : l'**arbre de travail doit être propre au lancement** (`git status --porcelain` vide), sans quoi le diff audité mélangerait un travail antérieur à celui de l'issue — le workflow s'arrête avant toute implémentation si ce n'est pas le cas ; et les **batteries sont exécutées deux fois**, par `coder` pendant l'implémentation (sa fiche l'exige avant de rendre la main) puis par l'étape Vérification, et c'est **le résultat de cette seconde exécution qui fait foi** pour la suite du workflow (principe 7 : un agent lit le résultat d'un script, il ne rapporte pas le sien). La double exécution coûte quelques minutes de calcul et n'expose aucun jugement à la mémoire de l'agent qui a écrit le code.

### Conséquences

- Le principe 8 tel qu'il est écrit dans le corps du présent ADR se lit désormais comme au point 1 ci-dessus (sa seconde phrase, sur le modèle propre des fiches, est inchangée) ; le point 1 de la liste de travail (« `model` léger pour les étapes de scripts et de mise en forme ») et la dernière phrase de « Ce que l'ADR ne règle pas » (« champs `schema` et `model` ») sont à lire de même : le champ `model` n'est pas utilisé.
- Le principe 3 garde son texte pour les constats ; la notion de « question pour `actuary` » et le statut « terminé avec questions » s'y ajoutent. `CLAUDE.md`, § « Sous-agents », et les fiches `coder` et `audit` distinguent constat et question, et le workflow les distingue par les champs `doutes_actuary` / `questions_actuary` d'une part, constats à gravité d'autre part (principe 6).
- Aucun effet sur les résultats : ni `R/engine.R` ni `tests/reference/` ne sont concernés.
- Mise en œuvre : commit `claude:` de `coder` sur la branche O (#68), après le présent amendement ; critères d'acceptation de la fiche O, étape 2, complétés d'autant : aucun `model` dans `.claude/workflows/` (les fiches de `.claude/agents/` conservent le leur) ; `effort: 'low'` sur Préparation et Vérification seulement ; statut « terminé avec questions » atteint quand les seules remontées sont des questions pour `actuary`, questions en tête du rapport ; arrêt si l'arbre n'est pas propre au lancement.

Décisions du mainteneur du 24/09/2026 (session principale, après l'audit léger de `8f12559` ; portée du principe 8 restreinte aux workflows et numéro M28 confirmés par le mainteneur le même jour) ; `docs/feuille-de-route.md`, fiche O, étape 2, et § 4 (M28).

*Annotation du 30 septembre 2026 : la liste des modèles des fiches citée au point 1 est remplacée, pour `architect` et `actuary`, par l'ADR 0013 (Opus par défaut, fiches `-approfondi`, Fable sur critères ; décision M35). Le reste du point 1 (aucun `model` dans les workflows) est inchangé.*

*Annotation du 18 octobre 2026 (ADR 0015) : au point 1, les phrases selon lesquelles les étapes mécaniques et les étapes de jugement (`coder`, `audit`) « héritent du modèle de la session », et la liste des modèles des fiches, sont remplacées, pour `coder`, `audit`, `docwriter` et `app-review`, par l'ADR 0015 : `coder` Sonnet, effort `high` (`coder-approfondi`, Opus, effort `medium`, par l'option `--approfondi` du mainteneur dans `circuit-technique`) ; `audit` et `docwriter` Opus, effort `medium` ; `app-review` Sonnet, effort `high`. Un agent de workflow lancé avec `agentType` prend le modèle de sa fiche, les autres celui de la session (ordre documenté par Claude Code, non encore mesuré dans un workflow) : les étapes mécaniques, lancées avec `agentType: 'audit'`, sont donc servies par le modèle de la fiche `audit`, à l'effort `low` passé à l'appel ; le principe 8 de `CLAUDE.md` est corrigé en ce sens. Aucun `model` n'est fixé dans les workflows : inchangé ; les étapes mécaniques restent en `effort: 'low'`. `regulatory` (Opus) n'est pas concerné.*

*Annotation du 18 octobre 2026 (ADR 0008 amendé, M37) : à la règle 9, « chaque commit renvoie à son issue et recompile le PDF » se lit désormais « chaque commit renvoie à son issue et porte le `.tex` seul, compilé pour contrôle » ; le PDF est commité une fois par branche, après le dernier commit du `.tex`, par la session principale (commit de PDF de fin de branche, ADR 0008 amendé, points 1 et 2).*

---

## Annotation du 24 septembre 2026 — règle 9 : un écart de concordance `--strict` pendant une branche se corrige aussitôt (M32)

**Constat** (revue finale d'`audit` de la branche O, Mineur 4). Depuis le commit `0d559d8` (#65), `tests/concordance_doc_moteur.R --strict` est une étape **bloquante** de `ci.yml`. La règle 9 suppose que le script « signale entre-temps » les écarts documentation ↔ moteur et que `docwriter` les reprend en fin de branche ; mais un écart que la CI bloquante relève met la PR au rouge jusqu'à ce passage, ce qui contredit le principe d'une CI verte sur chaque commit de la branche de travail (ADR 0007 point 6 : fusion sur CI verte ; `CLAUDE.md`, « Git et GitHub »). Le cas s'est produit le 24/09 : la suppression d'`engine_fmt_repere()` du moteur (M27, #76) a laissé son nom cité dans le `.tex`, et la CI `--strict` l'a relevé.

**Décision (mainteneur, 24/09/2026, M32).** Tout écart relevé par la CI `--strict` pendant la vie d'une branche est **corrigé aussitôt par un commit `docs:` minimal** — la seule correction qui rend la CI verte, sans reprise de fond des fiches —, au titre de l'exception « commits `docs:` préparatoires qui protègent la suite » de la règle 9 (déjà appliquée ainsi le 24/09 : `a29cc09`, retrait des mentions d'`engine_fmt_repere()`, PDF recompilé, ADR 0008). Ce commit ne compte pas comme le passage de `docwriter` : le **passage complet reste unique et en fin de branche**, sur l'état final du code, avec un commit `docs:` par issue et la validation d'`actuary` sur le diff du `.tex`. Le commit minimal peut être fait par la session principale ou par `docwriter` sur consigne bornée (retirer ou renommer le nom cité, rien de plus) ; `coder` ne modifie toujours pas le `.tex`.

**Conséquences.** La phrase de la règle 9 « le script de concordance […] signale entre-temps les noms de fonctions et décomptes devenus faux » se lit désormais : « la CI `--strict` **bloque** sur ces écarts, qui sont corrigés au fil de l'eau par un commit `docs:` minimal ». L'exception « préparatoire » de la règle 9 gagne ce cas nommément. Le message de commit de `coder` continue de lister la surface d'impact documentaire (règle 9), ce qui permet d'anticiper l'écart avant que la CI le relève. Aucun effet sur les résultats. Feuille de route : § 4 (M32). Issue : #65 (passage en `--strict`, branche O) ; commit `a29cc09` (#76) comme première application.

---

## Annotation du 8 novembre 2026 — règle 10 : relecture intégrale hors diff avant la remise, en deux temps (JF puis KR)

**Contexte.** La règle 10 réserve la relecture intégrale hors diff « à la remise du dossier (jalon JF) ». JF l'a faite sur l'état `37126fc` (PR #480, fusionnée en `fa05fdf`). Le 08/11/2026, après la fusion de la PR #510, le mainteneur a décidé qu'il n'y aurait pas de remise tant que les branches K1 à K6 ne seraient pas réglées (`docs/feuille-de-route.md`, § 4, E-08/11 (après le 54e point)) : l'état remis ne sera donc plus celui que JF a relu, et le jalon de la relecture intégrale se sépare de celui de la remise.

**Décision (mainteneur, 08/11/2026, Q-55-6 (a), E-08/11 (55e point), complétée par la consultation Fable n° 1/3 de la période, hors branche).** La règle 10 s'applique comme d'habitude sur chaque branche K1 à K6. Après la fusion de K6, une branche courte **KR — Passage de remise** relit le diff cumulé, de la base `9f7290f` à la tête de `main` à l'ouverture de KR (ajustement G). La relecture intégrale de JF, complétée par KR, tient lieu de relecture intégrale avant la remise. Ajustements retenus, en résumé :
- (A) avant le brief de `docwriter`, la session balaie mécaniquement les chaînes du moteur modifiées ou supprimées et relève leurs occurrences dans le `.tex` et dans `docs/suivi-documentation/`, la concordance ne couvrant que les noms `\code{}` et les décomptes ;
- (B) `docwriter` relit en entier, hors diff, l'index des fonctions et les tableaux transversaux (`tab:nature`, `tab:conv`, `tab:pmin`, non-applicabilités), ainsi que toute partie dont le diff cumulé touche au moins trois fiches ou une section entière ;
- (E) `audit` `high` relit en entier, en deux consultations, le registre (`engine_registre_tests()`, `usp_tests()`, `mw_tests()`) et les entrées-sorties (`run_engine()`, `.run_engine_mw()`, validations et lectures) ; les autres fonctions sont relues si leur corps intersecte le diff ; une fonction hors de ce critère garde le visa de l'audit intégral de JF (`37126fc`) ;
- (F) KR verse dans `docs/revues/<date>-passage-de-remise/` une note de renvoi vers les pièces de JF et tous ses rapports, dont la matrice complète de `regulatory`.

Les ajustements G (bornes du diff) et H (renumérotation étendue à `docs/suivi-documentation/`) complètent ces quatre points.

**Conséquences.** La dernière phrase du premier point de la règle 10 se lit : « réservée à la remise du dossier : relecture intégrale de JF, complétée par KR sur le diff cumulé depuis `9f7290f` ». `CLAUDE.md` est inchangé : l'`app-review` intégral et la matrice complète de `regulatory` qu'il demande avant la remise sont refaits en KR. Chaque PR de K1 à K6 liste les fonctions de `R/engine.R` et les `\label` du `.tex` qu'elle touche, et verse le rapport d'`actuary` de fin de branche dans `docs/revues/` (Q-54-10). Aucun effet sur les résultats. Le détail (liste exacte des fonctions relues, lots de la matrice, créneau du rendu réel, #504, `\versiondoc`) est fixé au plan de KR, après la fusion de K6. Feuille de route : § 4, lignes E-08/11 (après le 54e point) et E-08/11 (55e point) ; future fiche « Branche KR » du § 3 ; § 7 (consultation Fable). Refs #505 (entre dans le diff de KR s'il est fusionné avant), PR #511 (K1).

*Annotation du 9 novembre 2026 (ADR 0017, #515) : `CLAUDE.md`, « Sous-agents », « Workflows », ne résume plus que le lancement par le mainteneur, les interdictions d'écriture et la question pour `actuary` ; les huit principes, le statut des questions et l'écart de concordance se lisent dans le présent ADR. Le principe 8 n'est plus recopié dans `CLAUDE.md`.*

---

## Annotation du 23 décembre 2026 — règle 9 : fiche d'attente pour un test nouveau, rappel borné de `docwriter` après la revue finale (CV-32, #649)

**Fait.** Sur trois des six branches de la version 4.0.0, le passage unique a été dérogé au cas par cas. En S10, la session a écrit elle-même une « fiche minimale » du test de Bartels (`a5f94f9`), alors que M32 borne ce commit à « retirer ou renommer le nom cité, rien de plus ». En S9, un commit `docs:` a suivi le passage (`f06c484`). En S8, `docwriter` a été rappelé deux fois après la revue finale. Les deux situations reviendront : un test nouveau rompt la concordance avant `docwriter`, et une correction de revue finale peut toucher un texte documenté.

**Décision** (mainteneur, 23/12/2026, première séance de la revue de version 4.0.0 ; `docs/feuille-de-route.md`, § 4, E-23/12 (CV-32)). La règle 9 a deux exceptions de plus, bornées :

- **(a) Test nouveau.** Le commit `docs:` minimal de M32 couvre une **fiche d'attente** : les rubriques de la grille, vides, avec les seuls noms, rangées et décomptes que la concordance exige. `docwriter` l'écrit sur consigne bornée, **jamais la session**. La phrase de l'annotation du 24/09/2026 « Le commit minimal peut être fait par la session principale ou par `docwriter` » ne vaut plus que pour un nom à retirer ou à renommer et un décompte à corriger.
- **(b) Après la revue finale.** Un **rappel de `docwriter`** est de droit, sans accord à demander, borné aux passages que la correction rend faux. Il est revu sur son diff (règle 10).

**Portée.** La fiche d'attente ne compte pas comme le passage de `docwriter`, qui la remplit en fin de branche. Quand une régénération est due, elle se place comme tout commit M32 (ADR 0011, annotation du 29/09/2026, point 1). Le rappel (b) précède le commit de PDF de fin de branche ; sinon, ce commit est à refaire (ADR 0008 amendé).

**Ce que l'annotation ne change pas.** Un seul passage complet, après le dernier commit de code, un commit `docs:` par issue ; `coder` ne touche pas le `.tex` ; `actuary` valide le diff du `.tex`. La concordance `--strict` reste bloquante : la rendre tolérante à un test sans fiche a été écarté. Aucun effet sur les résultats.

---

## Annotation du 27 décembre 2026 — règle 9 : reprise des réserves d'une vérification ; texte fourni par `actuary` et second regard ; date de consultation des sources (CV-12, CV-13, CV-14, #698, #699, #700)

**Fait.** Deux pratiques des branches B4 à B6 n'étaient prévues par aucun texte (`docs/revues/20261226-revue-version-4.0.0-2/architect-1-relecture-organisation.md`, O-4 et O-5). `docwriter` y a été rappelé après l'avis d'`actuary`, hors des exceptions (a) et (b) de l'annotation du 23/12/2026. En B5, `actuary` a écrit lui-même 182 remplacements, dont 148 pour le `.tex` ; son visa n'a contrôlé les 117 premiers que par comparaison mécanique.

**Décisions** (mainteneur, 26/12/2026 ; `docs/feuille-de-route.md`, § 4, E-26/12 (CV-13), E-26/12 (CV-12) et, pour le point 3, E-26/12 (CV-14)).

1. **Exception (c), reprise des réserves.** Quand une vérification du diff du `.tex` rend des réserves, `docwriter` les reprend, sans rien y ajouter, et la reprise est revue sur son diff. **Plafond** : une reprise par vérification ; au-delà, arrêt et compte rendu au mainteneur.
2. **Texte fourni par `actuary`** : admis. Il est relu dans son contexte par une autre consultation que celle qui l'a écrit, jamais par comparaison mécanique, et la PR dit quels textes sont dictés et qui les a relus. La règle vaut quel que soit le fichier, et non pour le seul `.tex` (mainteneur, 27/12/2026 ; § 4, E-27/12 (CV-12, portée)).
3. **Exception (d), date de consultation des sources.** Au gel d'une version ou avant la remise, `docwriter` déplace `\dateconsultation` et retouche les entrées de `sec:biblio` qui s'y ancrent, et `\datedoc` si le jour du PDF a changé, avec leur trace dans `docs/suivi-documentation/IV.md`, sans rien d'autre ; `regulatory` relit le diff. L'exception découle de la règle E11 de `docs/latex/CONVENTIONS.md` (#700 ; § 4, E-26/12 (CV-14)) : ces deux moments viennent après le passage de fin de branche.

Règle en vigueur : `CLAUDE.md`, règle 9.

**Second regard sur B5 : fait pour le `.tex`** (`docs/revues/20261226-revue-version-4.0.0-2/actuary-4b-relecture-complement.md`, § 1.2 et § 4, 26/12/2026). Les 148 remplacements du `.tex` ont été relus sur le fond, chacun dans son paragraphe, sa rubrique ou sa notice, par une autre consultation de la même fiche (`actuary-approfondi`) ; selon ce rapport, aucun n'est faux, un passage relève du constat AR-2 et des défauts mineurs sont relevés. Cette relecture **ne couvre pas** :
- les 34 remplacements hors du `.tex` (suivi, `CONTEXT.md`, inventaire des références non relues, ADR 0005 et 0014, un fichier de test), laissés tels quels : la règle vaut pour la suite, sans reprise de B5 (même décision) ;
- les sources secondaires nommées par #668 et la figure d'architecture ;
- la conformité aux conventions de rédaction.

**Écartés** : interdire à `actuary` de fournir un texte (séparation plus stricte, davantage de reprises) ; remplacer « un passage » par « un passage, puis des reprises », qui ferait perdre le plafond.

**Ce que l'annotation ne change pas.** Un seul passage complet de `docwriter`, en fin de branche ; les exceptions (a) et (b) ; la validation du diff du `.tex` par `actuary`. Aucun effet sur les résultats.

---

## Annotation du 1er janvier 2027 — règle 9 : seconde reprise de droit, bornée ; compte du rappel d'après la revue finale (CV-14, #760 ; CV-19, #766)

> *Rédigée par l'agent architect (IA) sur `claude/revue-version-4.0.0-3` (PR brouillon #748), en application de deux décisions du mainteneur : E-31/12 (CV-14) et E-01/01 (CV-19) (`docs/feuille-de-route.md`, § 4). Le texte qui précède n'est pas réécrit.*

**Fait.** Le plafond d'une reprise par vérification (annotation du 27/12/2026, point 1) a été dépassé dans les trois branches qui ont touché le document depuis, chaque fois sur autorisation expresse et pour une faute écrite par la première reprise. Deux agents ont aussi lu la règle différemment en C3.

**Décisions.**

1. **Seconde reprise de droit** (CV-14). Elle est bornée aux phrases écrites par la première, relue par une autre consultation que celle qui a rendu la réserve, et notée d'une ligne dans la PR. **Au-delà**, arrêt et compte rendu au mainteneur. Ce point remplace, dans l'annotation du 27/12/2026, « une reprise par vérification ; au-delà, arrêt ».
2. **Rappel borné d'après la revue finale** (exception (b) de l'annotation du 23/12/2026). Il reste de droit ; son compte dépend de sa cause :

| Cause du rappel | Compte |
|---|---|
| une correction de la revue finale a rendu le passage faux | hors plafond |
| faute de rédaction, passage jamais repris (CV-19) | première reprise |
| faute de rédaction, passage déjà repris (CV-14) | seconde reprise |

**Écartés** : maintenir le plafond d'une reprise (une question au mainteneur par branche) ; recopier la règle dans les fiches `actuary`, `regulatory` et `docwriter`, qui y renvoient désormais (`64a0a334`).

**Ce que l'annotation ne change pas.** Un seul passage complet de `docwriter` ; les exceptions (a), (b) et (d) ; la relecture d'un texte fourni par `actuary` par une autre consultation. Aucun effet sur les résultats.

Règle en vigueur : `CLAUDE.md`, règle 9.
