# Troisième revue de version 4.0.0, étape 4, relecture de fond : brief commun aux relecteurs

*Rédigé par la session principale (IA), le 31/12/2026. Lis-le en entier avant d'agir. Ton lot est au § 7.*

## 1. Où tu es

- Dépôt `/home/user/outil_usp`, branche `claude/revue-version-4.0.0-3`, PR brouillon #748. `R/`, `app.R`, `tests/` et `.tex` y sont identiques à `main` `f6c08ce5`.
- **Revue ciblée après un plan de correction** (`docs/agents/revue-de-version.md`) : se relisent les décisions prises de C1 à C3, les parties de la théorie modifiées et le diff `4c5423d2..f6c08ce5`. Le code du diff sera audité à l'étape 7, par d'autres.
- **À lire d'abord** : `docs/revue-de-version.md` (rubrique 1 ; rubrique 2, les décisions D-1 à D-203) et, pour ton domaine, `docs/revues/20261226-revue-version-4.0.0-2/etat-final-revue-de-version.md`. **Ne relève ni un défaut déjà infirmé ni une décision déjà tranchée en séance (CV-1 à CV-55)**, sauf fait nouveau, que tu nommes. Les « D-n » des revues précédentes sont une autre numérotation.
- **Inventaires** : `docs/revues/20261231-revue-version-4.0.0-3/` ; chaque décision cite ses lignes (A-n, R-n, C-n), où se lit ce qu'elle engage ; leurs signalements sont à instruire, pas à croire.
- **Export hors dépôt** des PR et des issues : `/tmp/claude-0/s/250433500012/scratchpad/export/` (`pr-<n>.json`, `pr-<n>-commentaires.json`, `issue-<n>.json`, `issue-<n>-commentaires.json` ; lire par `jq -r`).
- Issues déjà ouvertes, à ne pas redécouvrir : #673 à #678, #735. Vocabulaire : `CONTEXT.md`. Nous sommes le 31/12/2026.
- **Sélectivité** : vont en séance les défauts bloquants ou majeurs et les décisions à reconfirmer. Un défaut mineur se liste, sans développement.

## 2. Ta mission

1. Lire en entier la part de théorie que ton lot t'attribue, sans échantillonner. Formules du règlement : rendu graphique, jamais extraction de texte (#7).
2. Examiner chaque décision de ton lot **sur ses mérites** : son auteur ne la protège pas, mainteneur compris. Une décision évidente et correcte se confirme en une ligne.
3. Rendre ce que décrit le § 3. Ce que tu trouves de faux hors de tes décisions, dans tes lectures, est aussi un constat ou un défaut mineur.

## 3. Ce que tu rends

**Un rapport écrit hors du dépôt**, sous `/tmp/claude-0/s/250433500012/scratchpad/rapports/`, au nom que donne ton lot, par `Bash` (heredoc). La session le versera **tel quel** dans `docs/revues/20261231-revue-version-4.0.0-3/` : écris-le comme un document qui se suffit, en français avec accents, ouvert par une ligne « *Rédigé par l'agent `<fiche>` (IA), troisième revue de version 4.0.0, étape 4, consultation « <thème> », le 31/12/2026.* » N'y inscris aucun identifiant de modèle. Plan imposé :

1. **Couverture**
   - ce qui a été lu : en entier / en partie / non lu (documents, plages de lignes, sources, fichiers) ;
   - **un verdict par décision du lot**, en tableau `| D-n | verdict | justification |` : « confirmée » avec une ligne de justification, ou le renvoi à un constat (« → <préfixe>-k »). Aucune décision du lot ne reste sans verdict.
2. **Constats de version**, numérotés avec le préfixe de ton lot (la session renumérote CV-n). Chacun, dans cet ordre :
   - **Titre** en une ligne, sans jargon ;
   - **Nature** : *défaut* (quelque chose est faux : écart à la source, erreur de méthode, bug, contradiction entre code et documentation), de gravité **bloquant** ou **majeur** ; ou *décision à reconfirmer* (rien n'est faux, mais la décision est structurante et son choix n'allait pas de soi : une autre option sérieuse existait, ou le contexte a changé depuis) ;
   - **Importance** : **haute** quand le mainteneur doit le traiter seul, à tête reposée (résultat final, verdict, validité de la version, retour en arrière coûteux), sinon **normale** ;
   - **Objet** : décision D-n, ou emplacement ;
   - **Constat et preuve** : citation précise de la source (texte, article, paragraphe, `fichier:ligne`), ou commande exécutée et sa sortie. **Un constat sans preuve n'est pas recevable.** Marque chaque conclusion *vérifiée*, *hypothèse* ou *non vérifiée* ;
   - **Ce que cela change** pour qui exploite la version (σ_USP, verdict, p-value, dossier ACPR, organisation) ;
   - **Solutions** : deux à quatre, chacune avec son effet et son coût ; « maintenir » en fait partie pour une décision à reconfirmer ;
   - **Avis du relecteur**.
3. **Défauts mineurs** : ce qui ne change ni un résultat, ni une décision, ni l'usage de la version, en liste, avec l'emplacement `fichier:ligne`.
4. **Questions pour un autre relecteur** (s'il y en a) : ce qui sort de ton domaine (`actuary`, `regulatory`, `architect`, `audit`, `app-review`), avec l'emplacement.
5. **Retour** (`docs/agents/routage.md`, § 6) : statut (`complet`, `partiel`, `revue requise`), preuves, informations manquantes, décisions non résolues, critères déclenchés.

Un constat de version est ce qui peut changer une décision, un résultat ou l'usage de la version. Ne gonfle pas : un défaut qui ne change rien de cela est mineur. Ne retiens pas non plus : un doute sérieux et prouvé se rend, même contre une décision récente du mainteneur.

**Ton message de retour à la session** est court (40 lignes au plus) : statut ; chemin du rapport ; nombre de décisions confirmées et renvoyées ; liste des constats (numéro, nature et gravité, importance, titre) ; nombre de défauts mineurs ; ce qui n'a pas été lu. Le détail est dans le rapport.

## 4. Preuves par mesure

- R sous `LC_ALL=C.UTF-8` ; `source("R/charger_moteur.R"); charger_moteur()` puis appel direct ; jamais `source("R/engine.R")` pour un chiffre.
- Six relecteurs partagent quatre cœurs : un seul processus R à la fois, environ une minute par mesure, deux au plus. Au-delà, décris la « mesure à faire » et son protocole. Ne lance pas les batteries complètes (étape 7).
- Fichiers temporaires dans ton propre sous-dossier de `/tmp/claude-0/s/250433500012/scratchpad/`, jamais dans le dépôt. Copie de travail, s'il t'en faut une : `git clone` dans ce sous-dossier, jamais `git worktree` ni `cp -r`.

## 5. Interdits

- Aucune écriture dans le dépôt (ADR et `CONTEXT.md` compris), aucun commit, push, branche ni changement de branche ; aucune issue, aucun commentaire GitHub ; aucune régénération ni patch de `tests/reference/`.
- Ne lis ni `AGENTS.md`, ni `.codex/`, ni `docs/feuille-de-route-gpt.md`, ni les livrables GPT.
- Aucun verdict hors de ton lot : « Questions pour un autre relecteur ».

## 6. Budget et lectures lourdes

- 80 tours au plus : groupe tes lectures, écris une première version complète du rapport vers le tour 50, puis complète-la. Un rapport incomplet dit ce qui manque.
- `docs/feuille-de-route.md` (plus de 4 Mo) et `CONTEXT.md` (plus de 300 Ko) : recherche et tranches ciblées, lignes non coupées.

## 7. Lots

Une décision partagée porte un verdict de chaque relecteur nommé. Les décisions attribuées aussi à `audit` ou à `app-review` seront revues par eux à l'étape 7.

### actuary-2-relecture-p-values-et-lois.md — p-values, lois, Monte-Carlo et lecture des graphiques (C2-2, C2-5, textes de C2-6)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AP-.
- Décisions (40) : D-1 à D-11, D-13 à D-18, D-20 à D-22, D-25, D-32, D-34, D-73 à D-76, D-113, D-160, D-166 à D-167, D-178 à D-179, D-187 à D-192, D-203.
- Lectures : ADR 0001, 0003 et 0014 (annotations de décembre et ce qu'elles modifient) ; diff du `.tex` de C2-2 (`git diff 11efca11..a39b53de -- docs/latex/doc_tests_usp.tex`) ; sections entières « Nature des p-values et validité à T = 8 », « Lecture conjointe des tests » et passages sur les ex æquo ; fiches de Mann-Kendall, des suites et du rapport de vraisemblance ; code correspondant de `R/engine.R` ; tableaux de #712 à #715 ; dossiers `docs/revues/20261228-c2-2-p-values-et-lois/`, `20261230-c2-5-graphiques-et-rapport/` et `20261231-c2-6-empreinte-et-textes/` pour les textes. À instruire en particulier : D-10 (un `ECHEC` exact absent de la p globale), D-14 et D-16 (p exacte de Mann-Kendall de 13 à 49 années, niveau non mesuré sachant π̂ constant), signalements 1 et 2 de `coder-1`.

### actuary-3-relecture-lecture-des-donnees.md — lecture des fichiers et formes admises des données (C2-3, #732)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AL-.
- Décisions (27) : D-35 à D-36, D-42, D-44 à D-48, D-51 à D-53, D-56 à D-57, D-60, D-62 à D-64, D-78, D-80 à D-86, D-88, D-159.
- Lectures : Diff du `.tex` de C2-3 (`git diff a3d7f5c2..bb7f5b8a -- docs/latex/doc_tests_usp.tex`) et section entière `sec:controles` ; ADR 0020, et ADR 0023 et 0024 (annotations du 31/12) ; code de `engine_lire_csv()`, `engine_lire_triangle()`, `.engine_defauts_forme()`, `.engine_valeurs_simples()` et des validateurs ; tableaux de #717 à #721 et de #732 ; dossiers `docs/revues/20261229-c2-3-lecture-des-fichiers/` et `20261231-c2-6-empreinte-et-textes/` pour #732. À instruire en particulier : les σ_USP faux encore possibles sans message (signalement 8 de `actuary-1`), l'équilibre entre refus à tort et lecture fausse, D-88 (σ_USP corrigé entre deux appels admis, au regard du numéro 4.1.0), signalements 1 et 2 de `actuary-1b`.

### actuary-4-relecture-document-et-reglement.md — trapèze, calibration, notations, péréquation et lectures réglementaires (C3, C1)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AD-.
- Décisions (22) : D-93 à D-110, D-115 à D-116, D-173 à D-174.
- Lectures : Diff du `.tex` de C3 (`git diff 847ddff7..f6c08ce5 -- docs/latex/doc_tests_usp.tex`) ; sections entières `sec:notations`, `sec:t8`, `sec:base-residus`, `sec:calibration-mc`, `sec:boot-mw`, `sec:trapeze-niveau` et `sec:segments` ; ADR 0005 et 0024 (annotations du 31/12), ADR 0001 (annotation du 31/12) ; `docs/latex/CONVENTIONS.md`, E11 ; test de #691 ; corps de #676 et #677 ; dossier `docs/revues/20261231-c3-textes-et-document/`. Tu es le second regard sur des lectures dont `regulatory` est l'auteur : lis les textes (PDF et consolidations à la racine), pas seulement ses rapports. À instruire en particulier : D-93 à D-95 (requalification de l'alignement du trapèze, preuve non versionnée), D-97 (règle V3h au bord), D-110.

### architect-1-relecture-organisation.md — organisation du travail, visas, versions, branches (C1 à C3)

- Agent : `architect-approfondi`, Fable, effort `xhigh`. Préfixe des constats : O-.
- Décisions (56) : D-19, D-24, D-26 à D-31, D-33, D-43, D-49 à D-50, D-65 à D-66, D-87, D-90 à D-92, D-112 à D-114, D-117 à D-119, D-121 à D-139, D-142 à D-143, D-145, D-148 à D-149, D-161, D-180 à D-184, D-201 à D-202.
- Lectures : `git diff 4c5423d2..f6c08ce5 -- CLAUDE.md .claude docs/agents .github README.md` ; `CLAUDE.md`, `docs/agents/revue-de-version.md`, `docs/agents/handoff.md`, `docs/agents/routage.md` et la skill `verifier-reproductibilite` en entier ; ADR 0025 en entier, annotations de décembre des ADR 0006, 0007, 0010, 0011, 0013, 0021 et 0023 (celle du 31/12 sur l'audit reporté comprise) ; feuille de route, § 4 (lignes E-27/12 et suivantes), § 8, fiche « Plan de correction, seconde revue de la version 4.0.0 ». À instruire en particulier : les règles suivies mais écrites nulle part dans `CLAUDE.md`, `.claude/` ou `docs/agents/` (relevé obligatoire de #702, sélectivité, clones de travail), les dépassements répétés du plafond de la règle 9, le devenir des SHA visés une fois les branches éphémères supprimées, signalements de `regulatory-1`.

### architect-2-relecture-architecture.md — architecture, contrats partagés, preuves et CI (C2 à C2-6)

- Agent : `architect-approfondi`, Fable, effort `xhigh`. Préfixe des constats : T-.
- Décisions (26) : D-34, D-37, D-41, D-55, D-58, D-60 à D-61, D-67 à D-71, D-78, D-88 à D-89, D-107, D-111, D-140 à D-141, D-144, D-150, D-166, D-168, D-175, D-177, D-185.
- Lectures : `CLAUDE.md`, « Architecture » ; `.claude/rules/moteur.md` ; ADR 0009, 0020, 0021 et 0024 (annotations de décembre et ce qu'elles modifient), ADR 0006 (annotation du 27/12) ; diff de `R/`, `app.R` et `.github/` ; en-têtes et gardes des scripts nouveaux de `tests/` ; dossiers `docs/revues/20261230-c2-4-saisie-et-etat/`, `20261230-c2-5-graphiques-et-rapport/`, `20261231-c2-6-empreinte-et-textes/`. Séparation moteur / affichage, contrat de l'objet `usp_engine`, de `plots_data` et de l'empreinte, objets et rapports antérieurs, coût de maintenance du lecteur xlsx interne. À instruire en particulier : signalements 5, 8, 10, 13 et 15 de `coder-1` et `coder-1b`.

### regulatory-2-relecture-et-matrice.md — lectures réglementaires et matrice de conformité

- Agent : `regulatory`, Opus, effort `xhigh`. Préfixe des constats : G-.
- Décisions (11) : D-56, D-74, D-106, D-108 à D-110, D-115 à D-117, D-173 à D-174.
- Lectures : Textes à la racine, formules au rendu graphique : règlement 2015/35 (JOUE et deux consolidations), actes 2016/467 et 2026/269 ; ADR 0005, 0019, 0022 et 0024 ; passages réglementaires du `.tex` et de `CONTEXT.md` changés de `4c5423d2` à `f6c08ce5` ; aide de saisie de `app.R` (#686) ; `docs/exigences.md`, § 5.1 ; `docs/latex/CONVENTIONS.md`, E11 ; moteur : données réglementaires, déclarations, paramètre standard, mélange, MSEP. **Matrice de conformité moteur ↔ règlement sur ce qui a changé** ; celle de la revue précédente (`docs/revues/20261226-revue-version-4.0.0-2/regulatory-2-relecture-et-matrice.md`) vaut pour le reste : dis précisément ce qui en est repris, et vérifie par `git diff` que le code qu'elle couvre n'a pas changé.
