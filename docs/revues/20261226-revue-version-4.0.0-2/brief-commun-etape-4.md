# Seconde revue de version 4.0.0 — étape 4, relecture de fond : brief commun aux relecteurs

*Rédigé par la session principale (IA), le 26/12/2026. Lis-le en entier avant d'agir. Ton lot est au § 7.*

## 1. Où tu es

- Dépôt `/home/user/outil_usp`, branche `claude/revue-version-4.0.0-2`, PR brouillon #688. `R/`, `app.R`, `tests/` et `.tex` y sont identiques à `main` `568f802`.
- **Revue ciblée après un plan de correction** (`docs/agents/revue-de-version.md`) : se relisent les décisions prises de B1 à B6, les parties de la théorie modifiées et le diff `c24c922..568f802`. Le code sera audité en entier à l'étape 7, par d'autres.
- **À lire d'abord** : `docs/revue-de-version.md` (rubrique 1 ; rubrique 2, les décisions D-1 à D-196) et, pour ton domaine, `docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md`. **Ne relève ni un défaut déjà infirmé ni une décision déjà tranchée en séance (CV-1 à CV-38)**, sauf fait nouveau, que tu nommes. Attention : les « D-n » de cette première revue sont une autre numérotation.
- **Inventaires** : `docs/revues/20261226-revue-version-4.0.0-2/` ; chaque décision cite ses lignes (A-n, R-n, C-n), où se lit ce qu'elle engage ; leurs signalements sont à instruire, pas à croire.
- **Export hors dépôt** des PR et des issues : `/tmp/claude-0/s/677853716254/scratchpad/export/pr/<n>.md` et `export/issues/<n>.md`.
- Issues déjà ouvertes, à ne pas redécouvrir : #673 à #678, #686. Vocabulaire : `CONTEXT.md`. Nous sommes le 26/12/2026.

## 2. Ta mission

1. Lire en entier la part de théorie que ton lot t'attribue, sans échantillonner. Formules du règlement : rendu graphique, jamais extraction de texte (#7).
2. Examiner chaque décision de ton lot **sur ses mérites** : son auteur ne la protège pas, mainteneur compris. Une décision évidente et correcte se confirme en une ligne.
3. Rendre ce que décrit le § 3. Ce que tu trouves de faux hors de tes décisions, dans tes lectures, est aussi un constat ou un défaut mineur.

## 3. Ce que tu rends

**Un rapport écrit hors du dépôt**, au chemin que te donne ton lot (sous `/tmp/claude-0/s/677853716254/scratchpad/rapports/`), par `Bash` (heredoc). La session le versera **tel quel** dans `docs/revues/20261226-revue-version-4.0.0-2/` : écris-le comme un document qui se suffit, en français avec accents, ouvert par une ligne « *Rédigé par l'agent `<fiche>` (IA), seconde revue de version 4.0.0, étape 4, consultation « <thème> », le 26/12/2026.* » Plan imposé :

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
3. **Défauts mineurs** : ce qui ne change ni un résultat, ni une décision, ni l'usage de la version (coquille, nom trompeur, commentaire périmé, renvoi cassé), en liste, avec l'emplacement `fichier:ligne`.
4. **Questions pour un autre relecteur** (s'il y en a) : ce qui sort de ton domaine (`actuary`, `regulatory`, `architect`, `audit`, `app-review`), avec l'emplacement.
5. **Retour** (`docs/agents/routage.md`, § 6) : statut (`complet`, `partiel`, `revue requise`), preuves, informations manquantes, décisions non résolues, critères déclenchés.

Un constat de version est ce qui peut changer une décision, un résultat ou l'usage de la version. Ne gonfle pas : un défaut qui ne change rien de cela est mineur. Ne retiens pas non plus : un doute sérieux et prouvé se rend, même contre une décision récente du mainteneur.

**Ton message de retour à la session** est court (40 lignes au plus) : statut ; chemin du rapport ; nombre de décisions confirmées et renvoyées ; liste des constats (numéro, nature et gravité, importance, titre) ; nombre de défauts mineurs ; ce qui n'a pas été lu. Le détail est dans le rapport.


## 4. Preuves par mesure

- R sous `LC_ALL=C.UTF-8` ; `source("R/charger_moteur.R"); charger_moteur()` puis appel direct ; jamais `source("R/engine.R")` pour un chiffre.
- **Une calibration longue occupe les quatre cœurs** : au plus un processus R à la fois, deux minutes au plus par mesure. Au-delà, décris la « mesure à faire » et son protocole. Ne touche pas au dossier `scratchpad/677`.
- Fichiers temporaires dans ton propre sous-dossier de `/tmp/claude-0/s/677853716254/scratchpad/`, jamais dans le dépôt.

## 5. Interdits

- Aucune écriture dans le dépôt (ADR et `CONTEXT.md` compris), aucun commit, push, branche ; aucune issue, aucun commentaire GitHub ; aucune régénération ni patch de `tests/reference/`.
- Ne lis ni `AGENTS.md`, ni `.codex/`, ni `docs/feuille-de-route-gpt.md`, ni les livrables GPT.
- Aucun verdict hors de ton lot : « Questions pour un autre relecteur ».

## 6. Budget et lectures lourdes

- 80 tours au plus : groupe tes lectures, écris une première version complète du rapport vers le tour 55, puis complète-la. Un rapport incomplet dit ce qui manque.
- `docs/feuille-de-route.md` (plus de 4 Mo) et `CONTEXT.md` (plus de 300 Ko) : Grep et tranches ciblées.

## 7. Lots

Rapports à écrire sous `/tmp/claude-0/s/677853716254/scratchpad/rapports/`. Une décision partagée porte un verdict de chaque relecteur nommé. Les décisions attribuées aussi à `audit` ou à `app-review` seront revues par eux à l'étape 7.

### actuary-3-relecture-bartels-calibration.md — Bartels, lecture conjointe, calibration par régime (B4)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AB-.
- Décisions (34) : D-1 à D-2, D-4 à D-10, D-12 à D-15, D-17 à D-24, D-26 à D-31, D-33, D-35 à D-37, D-178, D-190 à D-191.
- Lectures : Diff du `.tex` de B4 (`git diff f682f4b..21d482d -- docs/latex/doc_tests_usp.tex`), sections entières « Nature des p-values et validité à T = 8 » et « Lecture conjointe des tests », fiche de Bartels, fiches de Mann-Kendall, Durbin-Watson et suites, synthèse ; ADR 0001 et 0003 (annotations de décembre et ce qu'elles modifient) ; relevés de #659 et #661 sous `docs/tableaux/` ; dossier `docs/revues/20261224-b4-bartels-lecture-conjointe/`. Signalements 1 à 5 et 12 de l'inventaire A. Point à instruire en particulier : D-23, la décision Q-2 du mainteneur (Mann-Kendall, moteur inchangé) prise avant la mesure de l'ordre des volumes.

### actuary-4-relecture-reserve1-trapeze-bandes-sources.md — réserve n° 1, trapèze dégénéré, enveloppes, sources non lues (B5)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AR-.
- Décisions (37) : D-38 à D-70, D-108, D-193, D-195 à D-196.
- Lectures : Diff du `.tex` de B5 et de B2 (`git diff 21d482d..1740d01` et `9fb02c8..de29984 -- docs/latex/doc_tests_usp.tex`), sections entières « Notations générales », « Bootstrap paramétrique et p-values de Monte-Carlo », « Diagnostics graphiques complémentaires », fiches de Grubbs, bootstrap de la section Merz-Wüthrich, tête et classe A de la bibliographie ; ADR 0005 et 0014 (annotations de décembre) ; relevé de #667 ; dossier `docs/revues/20261225-b5-document-et-mesures/`. Signalements 1, 4, 6 et 7 de l'inventaire A.

### actuary-5-relecture-perequation-batterie.md — péréquation (B6), lectures réglementaires, critère de la batterie sous Windows (B3)

- Agent : `actuary-approfondi`, Fable, effort `xhigh`. Préfixe des constats : AP-.
- Décisions (20) : D-101 à D-103, D-122 à D-126, D-139, D-141 à D-145, D-150 à D-153, D-166, D-172.
- Lectures : ADR 0024 et 0022 en entier, annotation du 24/12 de l'ADR 0006 ; diff du `.tex` de B6 (`git diff 1740d01..78989c4 -- docs/latex/doc_tests_usp.tex`) et passages du document sur le paramètre standard et la péréquation, en entier ; `R/engine.R`, code de la déclaration et de `usp_parametre()` ; tableaux de #669 et #670 ; `tests/juger_batterie_windows.R` et `docs/revues/20261224-b3-etiquettes-et-batterie/` ; dossier `docs/revues/20261225-b6-perequation/`. Tu es le second regard sur des lectures dont `regulatory` est l'auteur : lis les textes (PDF et consolidations à la racine), pas seulement ses rapports.

### architect-1-relecture-organisation.md — organisation du travail, versions, visas, branches (B1 à B6)

- Agent : `architect-approfondi`, Fable, effort `xhigh`. Préfixe des constats : O-.
- Décisions (52) : D-11, D-16, D-25, D-32, D-71 à D-98, D-111 à D-114, D-129 à D-133, D-156 à D-157, D-161 à D-162, D-165, D-170 à D-171, D-173 à D-174, D-176, D-194.
- Lectures : `git diff c24c922..568f802 -- CLAUDE.md .claude docs/agents .github CONTEXT.md` ; `CLAUDE.md`, `docs/agents/revue-de-version.md` et `docs/agents/routage.md` en entier ; annotations de décembre des ADR 0007, 0010, 0011, 0013, 0015, 0018, 0023 ; feuille de route, § 4 (lignes E-23/12 (B1) et suivantes), § 8, et fiche « Plan de correction de la version 4.0.0 ». Signalements « Écarts possibles entre règles et pratique » et « Consignation » de l'inventaire R.

### architect-2-relecture-architecture.md — architecture, contrats partagés, outillage et CI (B3 à B6)

- Agent : `architect-approfondi`, Fable, effort `xhigh`. Préfixe des constats : T-.
- Décisions (28) : D-3, D-115 à D-121, D-127 à D-128, D-134, D-136, D-146 à D-150, D-154, D-158, D-163 à D-164, D-167 à D-168, D-181, D-183, D-188 à D-189, D-192.
- Lectures : `CLAUDE.md`, « Architecture » ; `.claude/rules/moteur.md` ; ADR 0024 (points 1 à 9, S-1 à S-6, condition de la 4.1.0), 0021, 0022, et annotations de décembre des ADR 0003, 0006 et 0019 ; diff de `R/`, `app.R` et de `.github/` ; `poser_etiquettes.sh` ; en-têtes et gardes des scripts nouveaux de `tests/`. Séparation moteur / affichage, contrat de l'objet `usp_engine` et de la trace, objets antérieurs. Signalements 3 à 6 de l'inventaire C.

### regulatory-2-relecture-et-matrice.md — lectures réglementaires de B2, B5 et B6, et matrice de conformité

- Agent : `regulatory`, Opus, effort `xhigh`. Préfixe des constats : G-.
- Décisions (33) : D-38, D-40, D-48, D-100 à D-107, D-109 à D-110, D-135 à D-146, D-151 à D-153, D-160, D-166, D-172, D-180, D-186.
- Lectures : Textes à la racine, formules au rendu graphique : règlement 2015/35 (JOUE et deux consolidations), actes 2016/467 et 2026/269 ; ADR 0005, 0019, 0022 et 0024 ; passages réglementaires du `.tex` changés de `c24c922` à `568f802` ; moteur : données réglementaires, déclarations, paramètre standard, mélange, MSEP. **Matrice de conformité moteur ↔ règlement sur ce qui a changé** (celle de la première revue, `regulatory-4-relecture-annexe-xvii.md` et `regulatory-3-relecture-perequation.md`, vaut pour le reste : dis précisément ce qui est repris d'elle). Donne aussi ton avis sur #686 (aide de saisie de y_t, `app.R` l. 1421 environ), que `architect` propose de traiter en constat de cette revue : texte proposé pour l'aide.

