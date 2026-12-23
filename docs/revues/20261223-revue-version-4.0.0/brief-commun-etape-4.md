# Revue de version 4.0.0 — étape 4, relecture de fond : brief commun aux relecteurs

*Rédigé par la session principale (IA), le 23/12/2026. Ce brief fait partie de ta mission : lis-le en entier avant d'agir. Ton lot (décisions, lecture intégrale, sources, signalements, nom du rapport) est dans le message qui t'a lancé.*

## 1. Où tu es

- Dépôt `/home/user/outil_usp`, branche de travail `claude/revue-version-4.0.0`, tête `749cb1e` (PR brouillon #644). Le `.tex` et le code y sont identiques à `main` `3772147`.
- **Version relue** : 4.0.0, de `3dae8bb` (fusion de JS2) à `3772147` ; 15 PR, 230 commits, 24 issues fermées.
- **Procédure** : `docs/agents/revue-de-version.md`, étape 4 et « Ce que rend un relecteur ». **Fichier de la revue** : `docs/revue-de-version.md` (rubrique 1 : périmètre ; rubrique 2 : les 286 décisions structurantes, D-1 à D-286, avec auteur, date, endroit où chacune est consignée).
- **Inventaires de l'étape 2** : `docs/revues/20261223-revue-version-4.0.0/` (cinq rapports). Chaque décision de la rubrique 2 cite entre parenthèses ses lignes d'inventaire (A-n, T-n, R-n, O-n, C-n) : c'est dans ces rapports que se lit ce qu'elle engage.
- **Export hors dépôt** des PR et des issues de la version (GitHub peut ne pas t'être accessible) : `/tmp/claude-0/s/684373063455/scratchpad/export-v4.0.0/`, un fichier `pr-<n>.md` par PR (#622 à #624, #626 à #629, #631 à #633, #635, #638 à #640, #643, #644) et `issue-<n>.md` par issue, corps et commentaires compris. Dans ce dépôt, les handoffs sont des commentaires de PR : ils sont dans ces fichiers.
- Vocabulaire du domaine : `CONTEXT.md`. Nous sommes le 23/12/2026.

## 2. Ta mission

1. **Lire en entier** la part de théorie que ton lot t'attribue, sans échantillonner : pour le `.tex` (`docs/latex/doc_tests_usp.tex`, 23 722 lignes, numéros de ligne à la tête `749cb1e`), par tranches consécutives de `Read` (`offset` / `limit`), jusqu'à la dernière ligne de la plage. Les formules du **règlement** sont des images : lecture en rendu graphique, jamais par extraction de texte (#7).
2. **Examiner chaque décision** de ton lot **sur ses mérites**. Son auteur ne la protège pas : une décision du mainteneur se conteste comme celle d'un agent. Une décision évidente et correcte se confirme en une ligne.
3. **Rendre** ce que décrit « Ce que rend un relecteur » (§ 3 ci-dessous).

Ta lecture intégrale ne sert pas qu'à tes décisions : tout ce que tu y trouves de faux (écart à une source, erreur de méthode, contradiction entre document et code, affirmation non fondée à T = 8) est un constat ou un défaut mineur, même sans décision de l'inventaire en face.

## 3. Ce que tu rends

**Un rapport écrit hors du dépôt**, au chemin que te donne ton lot (sous `/tmp/claude-0/s/684373063455/scratchpad/rapports/`), par `Bash` (heredoc). La session le versera **tel quel** dans `docs/revues/20261223-revue-version-4.0.0/` : écris-le comme un document qui se suffit, en français avec accents, ouvert par une ligne « *Rédigé par l'agent `<fiche>` (IA), revue de version 4.0.0, étape 4, consultation « <thème> », le 23/12/2026.* » Plan imposé :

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

- `Rscript` est disponible (R 4.3.3). Toute commande R sous `LC_ALL=C.UTF-8`. Point isolé : `source("R/charger_moteur.R"); charger_moteur()` puis appel direct ; jamais `source("R/engine.R")` pour un chiffre.
- Une mesure reste courte (quelques minutes). Une mesure plus longue ne se lance pas : décris-la comme « mesure à faire » dans le constat, avec son protocole.
- Les fichiers temporaires vont sous `/tmp/claude-0/s/684373063455/scratchpad/` (crée ton sous-dossier), jamais dans le dépôt.

## 5. Interdits

- **Aucune écriture dans le dépôt** : ni fichier créé ou modifié sous `/home/user/outil_usp`, ni commit, ni push, ni branche. `architect-approfondi` compris : à cette étape ton livrable est un rapport, tu n'écris aucun ADR ni `CONTEXT.md`.
- **Aucune issue, aucun commentaire GitHub** : une issue ne naît qu'après qu'une séance a retenu la correction. Si une issue te paraît utile, rédige-la dans ton rapport.
- Aucune régénération ni patch de `tests/reference/`.
- Ne lis ni `AGENTS.md`, ni `.codex/`, ni `docs/feuille-de-route-gpt.md`, ni les livrables GPT.
- Tu ne rends pas de verdict hors de ton lot ; ce qui en sort va en « Questions pour un autre relecteur ».

## 6. Limites connues de l'inventaire

- Le texte intégral des questions Q-79-1 à Q-79-9 et Q-80 à Q-82 n'est pas dans le dépôt ; leurs décisions se lisent au § 4 de `docs/feuille-de-route.md` (4,2 Mo : lis-la par `Grep` et par tranches ciblées, jamais en entier ; § 3 jalons l. 324, § 4 décisions du mainteneur l. 5443, § 5 l. 5688, § 6 historique et bilans l. 9210, § 7 l. 10102, § 8 versions l. 10257).
- Le journal des agents des branches de la version est absent : le modèle et la fiche réellement servis alors ne sont pas vérifiables (attribution incertaine déclarée pour D-126, D-162, D-164, D-171).
- Les « signalements des inventaires » que ton lot te transmet sont des relevés **sans jugement**, que la session n'a pas vérifiés : à toi de les instruire.

## 7. Budget

Ta fiche plafonne à 80 tours. Groupe tes lectures (plusieurs appels dans un même tour), **écris une première version complète du rapport au plus tard vers le tour 55**, puis complète-la. Un rapport incomplet dit ce qui manque : la session relancera de façon ciblée.

## 8. Lectures lourdes

- `CONTEXT.md` pèse 311 Ko et `docs/feuille-de-route.md` 4,2 Mo : lis-y les entrées utiles à ton lot par `Grep` et par tranches, pas en entier, pour garder ton contexte à la lecture intégrale qui t'est attribuée.
- Les ADR (`docs/adr/`) vont de 12 à 88 Ko : lis en entier ceux que ton lot nomme, les autres par passages.
- Dix autres consultations tournent en même temps que la tienne, chacune sur son lot ; tu ne les attends pas et tu ne refais pas leur travail.
