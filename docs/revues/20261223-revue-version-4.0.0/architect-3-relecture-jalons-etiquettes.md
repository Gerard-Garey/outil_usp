# Revue de version 4.0.0 — relecture de fond : jalons et étiquettes

*Rédigé par l'agent `architect-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « jalons et étiquettes », le 23/12/2026.*

Lot : 40 décisions (D-85, D-122 à D-147, D-195 à D-207). Branche `claude/revue-version-4.0.0`, tête `749cb1e` ; `main` `3772147`. Aucun fichier du dépôt n'a été écrit ; aucune issue, aucun commentaire GitHub. Préfixe des constats : **GJ**.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- `docs/adr/0021-etiquettes-de-jalon-posees-par-workflow.md` (188 lignes, annotations du 27/11 et du 29/11 comprises) ;
- `docs/adr/0006-plateforme-de-production-des-references.md` (196 lignes, deux amendements, annotation du 14/11, note du 25/11) ;
- `.github/workflows/etiquettes.yml` (69 lignes), `.github/scripts/garde_etiquette.sh` (120 lignes), `tests/unitaires/test_garde_etiquettes.R` (259 lignes), `.github/etiquettes/v3.1.0.txt` et `v4.0.0.txt`, `DESCRIPTION` ;
- `docs/revues/20261126-jalon-3.1.1/` : les deux `README.md`, les trois fichiers de codes de sortie, `sortie_test_reproductibilite.txt`, `sortie_test_merz_wuthrich_trapeze.txt`, `environnement.txt` ;
- `docs/revues/20261130-js3-jalon/` : les deux `README.md`, `etape-3b-sources.md`, `etape-6-visa-actuary.md`, les fichiers de codes de sortie, `sortie_test_reproductibilite.txt`, `sortie_test_bartels.txt`, `sortie_test_perequation.txt`, `environnement.txt` ;
- `docs/feuille-de-route.md` : fiches « Jalon court 3.1.1 » (l. 4747-4826) et « Jalon JS3 » (l. 5225-5282) ; § 4, lignes E-25/11 (Q-75) et (Q-75, suite), E-26/11 (Q-76), (jalon 3.1.1, poste), (PC-1), (fusion du jalon 3.1.1), (Q-77), E-27/11 (étape 1 de S9) et (étiquettes), E-30/11 (Q-82), E-01/12 (fin de JS3) ; § 6, lignes #622, #624, #627, #628, #639, #640, bilan du jalon 3.1.1 (l. 9951-9969), incident du 27/11 (l. 9987) ; § 8 (l. 10257-10279) ;
- export : `pr-622.md`, `pr-624.md`, `pr-627.md`, `pr-628.md`, `pr-639.md` (corps et quatre commentaires, dont les deux handoffs), `pr-640.md`, `issue-621.md`, `issue-625.md`, `issue-630.md` ;
- `docs/agents/revue-de-version.md` ; brief commun de l'étape 4 ; `CLAUDE.md` (« Git et GitHub », dont « Étiquette de jalon », l. 50).

**En partie**

- `docs/revue-de-version.md` : rubrique 1, tête de la rubrique 2, les 40 lignes du lot ;
- `docs/feuille-de-route.md` : E-28/11 (Q-79-7), E-29/11 (Q-80-7, Q-81-3) par extraits ; fin du § 6 (mise à jour du 23/12 et calibration du 83e point) ; fiche de la revue de version (l. 5283-5312) par recherche ;
- `issue-463.md` : corps et trois derniers commentaires (veilles du 29/11 et du 30/11, rattachement) ;
- sorties brutes `sortie_comparer_references_deux_parts.txt` : celle de JS3 (9 781 lignes) par recherche ciblée des points 1 à 3 du critère ; celle du jalon 3.1.1 connue par sa synthèse seulement ;
- ADR 0010 (principe 2 et passages qui le citent), ADR 0023 et `CONTEXT.md` par recherche (« étiquette », « Version », « jalon »).

**Non lu**

- le journal des agents (absent du dépôt) : fiche et modèle réellement servis non vérifiables (D-126) ;
- le texte intégral des questions Q-75 à Q-82 au § 5 de la feuille de route : décisions lues au § 4 ;
- les journaux des exécutions GitHub Actions (le proxy de la session refuse ce chemin de l'API) : le message d'erreur de l'exécution 45975575165 n'est connu que par l'issue #630 ; la liste des exécutions, elle, a été lue ;
- `session-cloud/test_unitaires.txt`, `comparer_references.txt` et les sorties de `information-main/` : connus par les synthèses.

### 1.2 Vérifications exécutées

Toutes en lecture ; fichiers temporaires hors du dépôt. Chaque ligne est *vérifiée* par la commande citée.

| N° | Commande | Sortie |
|---|---|---|
| V1 | `git ls-remote --tags origin` | quatre étiquettes annotées : `v2.1.0` → `abc6ff1`, `v3.0.0` → `c013568`, `v3.1.0` (objet `5f1605d`) → `3dae8bb`, `v4.0.0` (objet `ed82a12`) → `e25dc06` ; aucune `v3.1.1` |
| V2 | `gh api repos/…/git/tags/ed82a128…` | `tag` `v4.0.0`, cible `e25dc06e789aee384cdbacf3ee3383aa8bf3d5df` de type `commit`, tagger `Claude <noreply@anthropic.com>`, 2026-12-01T19:06:51Z, `unsigned` |
| V3 | `diff` du message distant (V2) et des lignes 3 et suivantes de `.github/etiquettes/v4.0.0.txt` | une seule ligne manque : `#463 : dernière veille le 30/11 (commentaire 7273080167), aucune date` |
| V4 | reconstitution de l'objet : en-tête `object / type / tag / tagger` + message passé par `git stripspace --strip-comments`, `git hash-object -t tag --stdin`, balayage de l'heure | SHA `ed82a128eaee1cf566e9ed1a01436287ac10d4fd` retrouvé à t = 1796152011 (19:06:51Z), et seulement avec le nettoyage par défaut de git ; pour `v3.1.0`, `5f1605d6…` retrouvé avec le fichier tel quel (22:04:43Z, le 25/11) |
| V5 | `git show e25dc06:R/engine.R \| md5sum`, idem `R/charger_moteur.R` | `393cfe9d2ff8b4c1f355baf681a83740` et `5ed6226c768d5ad781ea03a7306ccc11` : ceux du message |
| V6 | `git show e25dc06:DESCRIPTION` ; `git diff --stat fc023a3 e25dc06 -- R app.R DESCRIPTION tests` ; `git diff --stat 5320788 e25dc06 -- .github` | `Version: 4.0.0` ; deux diffs vides (gel tenu) |
| V7 | `git log e25dc06 -- docs/latex/doc_tests_usp.pdf` et `.tex` ; préambule du `.tex` à la cible | PDF `877e1e5` postérieur au dernier `.tex` `e48bf71` ; `\versiondoc` 5.2, `\datedoc` 1~décembre 2026, `\dateconsultation` 25~novembre 2026 |
| V8 | `git log -1 e25dc06 -- tests/reference` | `fa83766` (29/11) : celui du message |
| V9 | `readRDS()` des sept références extraites de `3dae8bb` et de `e25dc06` (aucun calcul du moteur) | `parametre_final$sigma_usp` `identical()` dans les sept cas : « σ_USP des sept cas inchangé » est exact |
| V10 | recherche dans la sortie brute de la batterie de JS3 | 0 occurrence de `parametre_final`, 0 de `p_mc` ; trois p non simulées au plus à 4,016e-15 ; part non numérique et structure à 0 dans les sept cas ; une seule entrée sous « ECHEC » (`premium_interieur`, deux feuilles) |
| V11 | relecture de `tests/reference/premium_interieur.rds` à la cible | `stats_boot` 999 × 32 ; indices 13470 et 14469 = réplication 483, colonnes `BP` et `BP79` ; statistiques observées 0,07499552 et 0,05506918 ; écart relatif minimal d'une réplication à l'observée 1,32e-3 et 1,96e-4 : les marges citées valent toujours |
| V12 | `gh api repos/…/rulesets`, `…/rulesets/23991563`, `…/rulesets?targets=tag` | `main` : règle active, **aucun acteur de contournement** renvoyé par l'API (`bypass_actors: []`, `current_user_can_bypass: never`, lus avec le jeton de la session), suppression et réécriture interdites, PR obligatoire (fusion par commit de fusion seulement), cinq contrôles requis ; **aucune règle sur les étiquettes** (`[]`) |
| V13 | `gh api …/actions/workflows/etiquettes.yml/runs` | quatre exécutions, toutes `push` sur `main` par le compte du mainteneur : `c105f62` succès, `9f9efc2` échec, `2d146e6` succès (retrait du fichier de `v3.1.1`), `e52d7c3` succès |
| V14 | `grep 'contents:'` et des déclencheurs dans `.github/workflows/*.yml` | `etiquettes.yml` seul en `contents: write` ; aucun `pull_request_target`, aucun secret |
| V15 | `LC_ALL=C.UTF-8 Rscript tests/unitaires/test_garde_etiquettes.R` | 39 assertions, 39 ok |
| V16 | dépôt jetable : `git tag -a -F` puis `cmp` du message posé et du fichier, sans et avec `--cleanup=verbatim` | sans : différent (33 lignes contre 34) ; avec : identique |
| V17 | `git diff --shortstat 5c52a2d e25dc06` | depuis la dernière batterie unitaire complète relevée sous Windows : `R/engine.R` +532 / −60, `app.R` et `R/display_helpers.R` +398 / −54, `tests/unitaires` 31 fichiers, +3 040 / −159 |
| V18 | `git diff --stat e25dc06 origin/main` | 28 fichiers ; `R/`, `app.R`, `tests/`, `DESCRIPTION` inchangés ; `.tex` (9 lignes, `\versiondoc` 5.3, un changement de fond), PDF, `ci.yml`, `pdf-invariant.yml`, `README.md`, `CLAUDE.md`, ADR changés |

### 1.3 Réponses aux quatre points demandés par la session

1. **L'étiquette `v4.0.0` désigne-t-elle l'état décrit ?** Oui, sur tout ce que son message affirme et que j'ai pu contrôler : cible, version, md5, gel, PDF et `.tex`, date de consultation, dernière production des références, σ_USP inchangé (V1, V2, V5 à V9). Son message amputé ne perd aucune information de résultat ; il contient en revanche une phrase tronquée, et il ne dit pas ce qui rompt la compatibilité : **GJ-2**. Un point plus lourd dépasse le message : l'étiquette désigne l'état d'**avant** la revue de version, et `main` porte déjà un document différent sous le même numéro : **GJ-3**.
2. **Le workflow et sa garde sont-ils sûrs tels qu'écrits ?** Sur les droits, le déclencheur et la cible, oui (D-130, D-133, D-136, vérifiés : V12 à V15). Le jeton `contents: write` ne peut pas écrire sur `main` : la règle de protection n'admet aucun contournement. Il reste un défaut, la fidélité du message (**GJ-1**), et une protection absente, celle des étiquettes elles-mêmes (**GJ-4**).
3. **Le critère de l'ADR 0006 a-t-il été appliqué ou plié ?** Appliqué. L'ADR écrit lui-même que « le code de sortie 1 de `--deux-parts` dû aux seules feuilles du point 5 n'est pas un échec du critère » (l. 180), et les cinq points se retrouvent dans la sortie brute (V10, V11). Ce qui se discute est la forme : un jugement fait à la main, par la session qui exécute, sur sept cas qui n'exercent pas les chemins nouveaux : **GJ-6**.
4. **Les contrôles manuels non faits laissent-ils un risque sur ce que l'étiquette certifie ?** Non sur ce qu'elle certifie : elle ne les annonce pas, et ni σ_USP, ni p-value, ni verdict n'en dépendent. Oui sur l'usage : la restitution (application, rapports figés) n'a jamais été contrôlée au poste sur données réelles, et ce rappel court, pour trois des cinq contrôles, depuis la mi-novembre, sans issue ni condition : **GJ-5**.

### 1.4 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-85 | → GJ-2 | Organisation du message : une phrase tronquée dans l'objet posé, motif du numéro majeur absent. Le fond des limites revient à `actuary` et à `regulatory`. |
| D-122 | confirmée | Quatre exécutions, toutes déclenchées par une fusion du mainteneur sur `main` (V13) ; l'acte est lié à son geste. Le défaut de fidélité du message est traité par GJ-1. |
| D-123 | confirmée | Règle écrite (`CLAUDE.md:50`) et tenue : les quatre étiquettes viennent de sessions locales (deux) ou du workflow (deux). |
| D-124 | confirmée | Appliquée une fois (3.1.1), puis rendue caduque par D-128 (ADR 0021, annotation du 27/11, point 1) : rien à reprendre. |
| D-125 | confirmée | Correctif sans changement de signature ni de référence ; `Version: 3.1.1` à `b084e13`, gel vérifié (`git diff 7ad4e2f b084e13 -- R app.R tests DESCRIPTION` vide). |
| D-126 | confirmée | Relevé fait sous Windows (156 sur 156, 27/11) ; un échec aurait été un problème gardé (PC-2). Le modèle servi n'est pas vérifiable, sans effet sur le mérite. La limite de fond (chemin hors des sept cas) est reprise par GJ-6. |
| D-127 | confirmée | Une condition écrite par rapport au commit étiqueté est la seule qui ne lie pas l'étiquette aux branches suivantes (bilan du jalon, leçon (ii)). |
| D-128 | → GJ-3 | Le contexte a changé : la revue de version (ADR 0023, 23/12) vient après « la seule étiquette à venir ». |
| D-129 | → GJ-2 | Garder l'étiquette est conforme à l'ADR 0021, § 1, point 5 ; ce qui manque est la suite que ce point prescrit. |
| D-130 | confirmée | Script lu en entier : comparaison vide refusée, codes distincts, jamais de succès silencieux ; 39 assertions rejouées (V15) ; première exécution réelle en succès (46722510181). |
| D-131 | confirmée | Statut honnête : la garde ne repose sur aucune lecture des règles internes de GitHub, et les trois poses observées restent compatibles avec l'hypothèse. Réserve reprise dans GJ-1 : la voie de repli n'a jamais été éprouvée dans le cas où la garde échoue. |
| D-132 | confirmée | Cohérente avec D-128. Conséquence assumée : entre S10 et JS3, `main` portait `Version: 3.1.1` avec un moteur différent ; même question que GJ-3. |
| D-133 | confirmée | V14 : un seul workflow en écriture ; V12 : il ne peut pas écrire sur `main`. Complément : GJ-4. |
| D-134 | confirmée | ADR 0010, l. 27 : le principe 2 décrit un workflow qui « laisse un répertoire de travail modifié et des rapports », la session commitant ensuite ; il vise les workflows d'agents. |
| D-135 | confirmée | Le principe (une étiquette posée ne bouge pas) est sain. Trois faiblesses de sa mise en œuvre sont renvoyées : contrôle du message après la pose seulement (GJ-1), erratum prévu « dans l'étiquette suivante » alors qu'aucune n'est prévue (GJ-2, GJ-3), immutabilité non garantie par GitHub (GJ-4). |
| D-136 | confirmée | Les sept garde-fous sont dans le YAML (l. 18-21, 38-40, 50, 53, 60, 66) ; aucun script de `tests/` ni de `R/`. |
| D-137 | confirmée | L'ADR (§ 4) dit que le nom est une configuration, non une identification. Remarque en défauts mineurs (objet non signé, auteur nominal). |
| D-138 | confirmée | Un jeton avec le droit `workflows` élargirait la surface d'écriture pour un gain nul depuis la garde. |
| D-139 | confirmée | Voie nécessaire. Réserve dans GJ-1 : le jeton de `gh` du poste n'a pas la portée `workflow`, celui du gestionnaire d'identifiants est indéterminé. |
| D-140 | confirmée | Jalon sans `.tex` : ni consultation ni dérogation n'avaient d'objet ; gel vérifié. |
| D-141 | confirmée | Préalable de l'ADR 0021 (§ 1, point 1) respecté : la PR d'étiquette #628 n'a été ouverte qu'après le versement de la batterie (#627). |
| D-142 | confirmée | Le critère porte sur le poste ; un relevé Linux ne le vaut pas, et les pièces le disent. |
| D-143 | confirmée | Critère appliqué à la lettre (ADR 0006, l. 170 et 180) ; points 1 à 5 retrouvés dans la sortie brute de JS3 (V10, V11). Forme du jugement : GJ-6. Le fond des deux feuilles revient à `actuary` et à `audit`. |
| D-144 | → GJ-1 | Défaut connu, non corrigé, non suivi ; la consigne de contournement n'existe que dans la feuille de route et une PR close. |
| D-145 | confirmée | Sans ce retrait, chaque exécution retenterait `v3.1.1`. Message relisible à `ac205aa` (commit présent) ; exécution 46136292188 en succès, sans pose. |
| D-146 | confirmée | Appliquée : `git diff --stat e25dc06 e52d7c3` ne montre que le fichier d'étiquette. La seconde vérification n'est pas collée dans la PR #640 (défaut mineur). |
| D-147 | confirmée | Bon choix pour la garde. La pose elle-même (création, push) reste dans le YAML sans test fonctionnel : c'est là que se trouve le défaut de GJ-1. |
| D-195 | confirmée | Un appel auparavant valable est refusé : changement de contrat, donc numéro majeur, comme pour 3.0.0. Rupture *non vérifiée* par moi (selon la fiche JS3 et l'ADR 0022, § 7). Le message de l'étiquette ne la dit pas : GJ-2. |
| D-196 | confirmée | La fermeture suit la dernière consultation, et la limite reste écrite dans le message de l'étiquette. Question à `regulatory` sur la veille après fermeture (§ 4). |
| D-197 | confirmée | Issue prudente : deux sources lues par substitut, donc date de consultation laissée au 25/11, et l'étiquette le dit. |
| D-198 | confirmée | Sans séance complète, la règle E11 interdit de déplacer la date : attendre n'apportait rien. |
| D-199 | confirmée | Plan, décision, ouverture, dans cet ordre. |
| D-200 | confirmée | Deux diffs vides vérifiés (V6). |
| D-201 | confirmée | Non déclenchée. Le seul écart du jalon (message différent du fichier) a été constaté après la pose, hors de portée d'une suspension : GJ-1. |
| D-202 | confirmée | Séparer l'étiquette de la remise est sain ; ce qui reste ouvert est la désignation de l'état revu (GJ-3). |
| D-203 | confirmée | Règle 10 : aucun déclencheur (`DESCRIPTION` une ligne, `.tex` trois lignes, `docs/`). La revue a d'ailleurs corrigé deux erreurs des relevés. |
| D-204 | confirmée | Vérifié à la cible (V7). L'écart typographique a disparu avec la version 5.3. |
| D-205 | → GJ-5 | Cinq contrôles rappelés de jalon en jalon, jamais faits, sans issue ni condition. |
| D-206 | confirmée | Autorisation conditionnelle ; la fusion est restée au mainteneur (`e25dc06`, auteur du commit : son compte). |
| D-207 | confirmée | C'est ce numéro propre qui permet aujourd'hui de distinguer le document de l'étiquette (5.2) de celui de `main` (5.3). |

**Décompte** : 35 confirmées, 5 renvoyées à un constat (D-85, D-128, D-129, D-144, D-205).

## 2. Constats de version

Six constats : un défaut majeur (GJ-1) et cinq décisions à reconfirmer, dont une d'importance haute (GJ-3). Aucun ne touche σ_USP, une p-value ou un verdict.

### GJ-1 — Le workflow d'étiquettes peut encore amputer un message sans le signaler, et rien de durable ne l'écrit

- **Nature** : défaut, **majeur**.
- **Importance** : normale.
- **Objet** : D-144 (et D-122, D-135, D-147) ; `.github/workflows/etiquettes.yml`, l. 11-12 et 64-68 ; ADR 0021, § 1, points 4 et 5.
- **Constat et preuve**
  1. Le workflow crée l'étiquette par `git tag -a "$nom" "$cible" -F "$RUNNER_TEMP/message.txt"` (l. 65), puis la pousse (l. 66), puis n'affiche que les quatre lignes d'en-tête de l'objet (l. 68). Pour `git tag`, le nettoyage par défaut du message retire toute ligne qui commence par `#`, les espaces de fin de ligne et les lignes vides répétées. *Vérifié* : V4 (l'objet distant `ed82a12` ne se reconstitue qu'avec ce nettoyage) ; V16 (dépôt jetable : message posé de 33 lignes pour un fichier de 34) ; `printf 'a  \n\n\n\nb\n\n' | git stripspace --strip-comments` rend `a`, une ligne vide, `b`.
  2. Le message posé n'est comparé au fichier **qu'après** le push, et par la session (ADR 0021, § 1, point 4 : « message identique au fichier »). Or une étiquette posée n'est jamais réécrite (§ 1, point 5). Le contrôle arrive donc quand plus rien ne peut être corrigé. La fiche JS3 prévoyait pour ce cas la voie de repli (PF-4 : « […] message différent du fichier → ADR 0021, § 2 […] ») : elle était inapplicable, l'étiquette étant déjà sur le dépôt. *Vérifié* : feuille de route l. 5267 et l. 9371 ; PR #640, « Pose ».
  3. Deux textes affirment une propriété devenue fausse : l'en-tête du workflow (« Le fichier d'une étiquette posée reste versionné, inchangé : il trace le message exact », l. 11-12) et l'ADR 0021 (« Il trace le message exact », l. 51). Pour `v4.0.0`, le fichier n'est pas le message exact (V3).
  4. La parade décidée le 01/12 (« les fichiers d'étiquette suivants évitent un `#` en début de ligne ») n'est écrite que dans le corps de la PR #640, close, et au § 6 de la feuille de route (l. 9371). *Vérifié* : `grep -rn -i "début de ligne\|commence par\|cleanup" .github docs/adr/0021*.md CLAUDE.md .claude` ne rend rien. Dans ce projet, un message d'étiquette cite des issues : une ligne qui commence par `#463` est la forme naturelle, et c'est exactement ce qui s'est produit.
  5. Réserve liée : la voie de repli (pose à la main depuis le poste) n'a jamais été éprouvée dans le cas où elle sert, c'est-à-dire quand les workflows de la cible diffèrent de ceux de `main`. Le relevé de JS3 note que le jeton de `gh` du poste n'a pas la portée `workflow` et que celui du gestionnaire d'identifiants est « non déterminé » (`docs/revues/20261130-js3-jalon/poste-windows/README.md`, « Points facultatifs »). *Hypothèse* : si la règle de GitHub vaut aussi pour ces identifiants, le repli échouerait dans le même cas que le workflow (ADR 0021, annotation du 29/11, point 4, dernier alinéa, qui le dit *non vérifié*).
  6. Cause de structure : la garde a été sortie du YAML pour être testée (D-147), mais la pose (création, push) y est restée. `tests/unitaires/test_garde_etiquettes.R` ne contrôle que l'ordre de quatre motifs dans le texte du YAML (l. 59-114) ; aucun test ne pose réellement une étiquette. L'essai de la PR #622 « contre un dépôt nu » n'a pas été versionné.
- **Ce que cela change** : rien pour σ_USP, les p-values ni les verdicts. Pour le dossier : l'étiquette est ce qu'un relecteur trouve en clonant, et elle ne se corrige pas. Un message amputé, ou dont un paragraphe a perdu sa première ligne, reste tel quel pour toujours ; la prochaine pose court le même risque tant que la parade repose sur la mémoire d'une session.
- **Solutions**
  1. *Maintenir* (état actuel). Coût nul. Le risque reste entier à la prochaine étiquette.
  2. *Écrire la consigne seulement* : une ligne dans l'en-tête d'`etiquettes.yml` et une annotation de l'ADR 0021 (pas de `#` en début de ligne, pas de ligne vide répétée). Coût : un commit `repo:` et une annotation. Effet : la règle se lit, mais rien ne la contrôle.
  3. *Corriger au plus court* : `--cleanup=verbatim` à la création, puis comparaison du message de l'objet au fichier **avant** `git push`, l'écart faisant échouer l'exécution sans rien pousser (V16 montre que la comparaison devient exacte). S'y ajoutent une assertion dans `test_garde_etiquettes.R` avec son cas négatif, et une annotation de l'ADR 0021 qui corrige les points 4 et 5 du § 1 et consigne l'écart de `v4.0.0`. Coût : une tâche de circuit 3, courte, sans effet sur les résultats ; elle touche `.github/workflows/`, donc à faire avant toute cible d'étiquette (règle d'ordre).
  4. *Corriger en profondeur* : toute la pose passe dans le script (nom, existence, ancêtre, garde, création fidèle, comparaison, push), le YAML ne gardant qu'un appel ; le test R pose réellement une étiquette sur un dépôt nu temporaire, avec ses cas négatifs (ligne en `#`, étiquette déjà présente, cible non ancêtre). On y ajoute le contrôle qui manque aujourd'hui : la `Version` de `DESCRIPTION` à la cible égale le nom de l'étiquette. Coût : une demi-journée de `coder` et de tests. Effet : la partie qui a failli devient testable, et une étiquette ne peut plus nommer une version que le code ne déclare pas.
- **Avis du relecteur** : solution 3 au minimum, solution 4 si une nouvelle étiquette est décidée (GJ-3). Écarter ce défaut comme mineur ne tenait que parce qu'aucune étiquette n'était plus prévue ; il touche un acte irréversible et se corrige en quelques lignes. Dans les deux cas, la portée `workflow` des identifiants du poste est à relever une fois (point 5).

### GJ-2 — Le message de l'étiquette `v4.0.0` contient une phrase tronquée et ne dit pas ce qui rompt la compatibilité

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-129, D-85 (organisation du message), D-135.
- **Constat et preuve**
  1. L'objet `ed82a12` porte le message du fichier moins une ligne (V2 à V4). Le texte posé se lit ainsi : « … Règlement d'exécution (UE) 2015/2013 ajouté à la liste E11, non ancré sur la date. / parue ; fermée par la fusion de la PR #639. » La fin de phrase orpheline semble se rapporter au règlement d'exécution. Ont disparu : le numéro #463, la date de la dernière veille et son commentaire.
  2. Aucune information de résultat n'est perdue : la limite de fond reste en fin de message (« date d'application des orientations EIOPA-BoS-25/249 non établie »), et tout le reste du message est exact (V5 à V9).
  3. Le texte complet est dans `.github/etiquettes/v4.0.0.txt`, mais ce fichier n'est pas dans l'état étiqueté : `git show e25dc06:.github/etiquettes/v4.0.0.txt` échoue (« exists on disk, but not in 'e25dc06' »). Il a été ajouté par `e52d7c3`, après la cible. Qui extrait `v4.0.0` n'a que le message amputé.
  4. Garder l'étiquette est conforme à l'ADR 0021, § 1, point 5. Ce même point prescrit la suite : l'erreur « se consigne au § 6, et dans le message de l'étiquette suivante si elle touche le dossier ». Le § 6 est fait (l. 9371). L'étiquette suivante n'existe pas et n'est pas prévue (ADR 0021, annotation du 27/11, point 1 : « La seule étiquette à venir est celle de JS3 »). L'ADR 0021 lui-même ne porte aucune trace de l'écart.
  5. Organisation du message (D-85) : le numéro passe de 3.1.0 à 4.0.0 sans que le message dise pourquoi. Le motif retenu par le mainteneur (un appel en XIV-1 sans déclaration de péréquation, valable auparavant, est désormais refusé ; D-195) n'y figure pas : `grep -n -i 'activite_perequation\|refus\|incompat\|rupture\|obligatoire' .github/etiquettes/v4.0.0.txt` ne rend que la ligne du patch des références (l. 21). Le message cite la péréquation comme une limite du domaine, pas comme une rupture pour qui appelle le moteur.
- **Ce que cela change** : pour le dossier, un relecteur qui lit l'étiquette voit une phrase incohérente et ne sait pas ce que le passage à 4.0.0 casse. Aucun effet sur un résultat.
- **Solutions**
  1. *Maintenir sans suite*. Coût nul ; l'écart ne se lit que dans la feuille de route.
  2. *Maintenir, et consigner là où un relecteur cherche* : annotation datée de l'ADR 0021 (écart de `v4.0.0`, objet, ligne manquante, renvoi au fichier sur `main`) ; l'erratum et le motif du numéro majeur dans le message de la prochaine étiquette, si GJ-3 en décide une. Coût : une annotation par `architect` à l'étape 9.
  3. *Reposer l'étiquette* avec le message complet. Contraire à l'ADR 0021 (§ 1, point 5, et § 3), et un clone déjà fait garderait l'ancien objet. Coût faible, précédent dangereux.
- **Avis du relecteur** : solution 2. La décision du 01/12 est bonne ; il lui manque sa trace dans l'ADR et un support pour l'erratum.

### GJ-3 — L'étiquette `v4.0.0` désigne l'état d'avant la revue de version, et rien ne dit comment l'état revu sera désigné

- **Nature** : décision à reconfirmer (le contexte a changé depuis la décision).
- **Importance** : **haute**.
- **Objet** : D-128 (une seule étiquette, « lorsqu'on aura terminé toutes les issues ») ; aussi D-202, D-132, D-135 ; `CONTEXT.md:338` ; feuille de route, § 8 (l. 10259) ; ADR 0021, annotation du 27/11, point 1 ; ADR 0023.
- **Constat et preuve**
  1. Le 27/11, le mainteneur décide une seule étiquette finale ; l'ADR 0021 l'écrit : « La seule étiquette à venir est celle de JS3 » (l. 126). Le 23/12, la revue de version est adoptée (ADR 0023, PR #643) : elle relit la version **après** cette étiquette et peut en corriger le code, les tests et la documentation.
  2. Deux définitions coexistent. `CONTEXT.md:338` : une version « est close par la fusion de sa revue de version ». Feuille de route, § 8 : « une version est un état de `main` désigné par une étiquette `v<Version>` ». Pour 4.0.0, ce sont deux commits différents : `e25dc06` (étiquette) et la future fusion de la PR #644.
  3. `main` s'est déjà écarté de l'étiquette sous le même numéro (V18) : `DESCRIPTION` porte toujours `Version: 4.0.0`, mais le document est passé en 5.3 avec un changement de fond (`8fc2392`, lecture de C(2)(e)(i)), le PDF a été recompilé et deux workflows ont changé. Le moteur est encore identique (md5 `393cfe9d…` à la cible, à `main` et sur la branche de revue).
  4. Ni l'ADR 0023 ni `docs/agents/revue-de-version.md` ne parlent d'étiquette ni de `DESCRIPTION` (`grep -n -i 'étiquette\|DESCRIPTION'` : aucune ligne), et la fiche de la revue (feuille de route, l. 5283-5312) ne prévoit ni relèvement de version, ni batterie sous Windows, ni étiquette à la clôture.
  5. `Version` est ce que le rapport figé et le journal impriment comme identité du code, à côté des md5 (`R/display_helpers.R`, l. 3356-3390). Si la revue corrige le moteur sans que le numéro change, deux moteurs différents s'afficheront « 4.0.0 » ; seul le md5 les distinguera.
- **Ce que cela change** : c'est la question de savoir quel état porte le nom « version 4.0.0 » dans le dossier ACPR. Aujourd'hui, l'étiquette certifie un état que la revue est précisément chargée de corriger ; l'état revu, lui, n'aura ni numéro propre, ni batterie sous Windows, ni étiquette. Un rapport figé produit après correction ne se distinguerait de l'état étiqueté que par une empreinte.
- **Solutions**
  1. *Maintenir* : `v4.0.0` reste la seule étiquette ; l'état revu est désigné par le SHA de fusion noté au § 8. Coût nul. Le dossier cite alors un SHA, et « 4.0.0 » recouvre plusieurs états.
  2. *Étiqueter l'état revu* : à la clôture de la revue, relèvement de `Version` selon la règle déjà appliquée (correctif si rien ne change dans le contrat ni les références, sinon mineur ou majeur), batterie sous Windows au SHA de la batterie (ADR 0006), puis PR d'étiquette (ADR 0021), dont le message porte l'erratum de `v4.0.0` (GJ-2). Demande une annotation de l'ADR 0021 (le point 1 du 27/11 ne vaut plus) et un ajout à l'étape 9 de la procédure. Coût : un jalon court, soit une visite au poste d'environ une heure et une PR ; à faire après la correction de GJ-1.
  3. *Changer la règle pour la suite* : une version n'est étiquetée qu'après sa revue ; `v4.0.0` reste l'exception, documentée. Coût : une annotation de l'ADR 0023 et de l'ADR 0021, une phrase dans `CONTEXT.md` et au § 8. Se combine avec la solution 2.
  4. *Marquer les états non étiquetés* : juste après une étiquette, `DESCRIPTION` passe à un numéro de développement (usage R : `4.0.0.9000`), que le filtre `vX.Y.Z` du workflow ne peut pas étiqueter. Un rapport figé produit hors étiquette le dit alors de lui-même. Coût : un commit `repo:` après chaque étiquette et la vérification des tests qui lisent la version ; change la version affichée, aucun résultat.
- **Avis du relecteur** : solutions 2 et 3 ensemble. La décision du 27/11 visait « l'état où toutes les issues sont terminées » ; depuis l'ADR 0023, cet état est celui qui sort de la revue. La solution 4 est un complément utile si des rapports figés sont produits entre deux étiquettes. À trancher avant l'étape 6, car la numérotation des corrections en dépend. Ce constat recoupe D-224 et D-225 (définition d'une version), hors de mon lot.

### GJ-4 — Aucune règle du dépôt ne protège les étiquettes de version contre la suppression ou le déplacement

- **Nature** : décision à reconfirmer (une autre option sérieuse existait).
- **Importance** : normale.
- **Objet** : D-135, D-133 ; ADR 0021, § 3 et « Conséquences » (« Sécurité »).
- **Constat et preuve**
  1. L'ADR 0021 pose qu'une étiquette « n'est jamais déplacée ni réécrite ». Cette propriété ne tient qu'au texte du workflow et à la discipline : le dépôt n'a que deux règles, toutes deux sur des branches (`main`, `main-GPT`), et aucune sur les étiquettes. *Vérifié* : V12 (`gh api repos/…/rulesets?targets=tag` rend `[]`).
  2. Toute identité qui a le droit d'écrire peut donc supprimer ou déplacer `v4.0.0` : le mainteneur, une session locale sous ses identifiants, et le jeton `contents: write` d'`etiquettes.yml` si le fichier était modifié par une PR fusionnée.
  3. À l'inverse, la crainte notée par l'ADR (« le droit `contents: write` du jeton couvre aussi les branches […] La protection de `main` côté GitHub n'est pas lue ici (*non vérifié*) », l. 107) est levée pour `main` : la règle « Protection main » est active, sans acteur de contournement renvoyé par l'API (à confirmer d'un coup d'œil par le mainteneur dans les réglages), interdit la suppression et la réécriture, exige une PR et cinq contrôles (V12).
- **Ce que cela change** : l'étiquette est la seule désignation publique de l'état du dossier. Son immutabilité est aujourd'hui une convention, non une garantie du dépôt.
- **Solutions**
  1. *Maintenir*. Coût nul ; le risque est un geste manuel malheureux, non un défaut du workflow.
  2. *Règle GitHub sur `refs/tags/v*`* : mise à jour et suppression interdites, sans contournement, création laissée libre pour que le workflow continue de poser. Coût : quelques minutes au mainteneur dans les réglages du dépôt, puis une ligne dans l'ADR 0021 (« Sécurité »), qui peut aussi noter la protection de `main` désormais vérifiée. *Hypothèse à vérifier à la première pose* : la règle ne gêne pas la création par le jeton du workflow ; si elle la gêne, la voie de repli reste ouverte.
  3. *Signer les étiquettes*. Demande une clé et sort du workflow actuel ; coût sans rapport avec le gain ici.
- **Avis du relecteur** : solution 2.

### GJ-5 — Cinq contrôles manuels de l'application, rappelés de jalon en jalon, n'ont jamais été faits, sans issue ni condition

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-205 (Q-82-8 (a), puis décision du 30/11 au soir).
- **Constat et preuve**
  1. Les contrôles : rapports figés sur données réelles avec la date de référence (R1), rendu de R46 v3 sous plotly 4.10.4 à l'écran et à l'impression, barre de progression, légende du cas « degenere », contrôles manuels de l'étape 3 de KR. Trois d'entre eux sont rappelés au mainteneur depuis la mi-novembre (feuille de route, l. 147, 8022, 8097 : « non versés », « *non vérifié* par la session ») ; la liste des cinq est celle du 78e point (27/11).
  2. À JS3, ils sont « proposés, sans en faire des conditions » (l. 5271), puis non faits : « non faits, faute de demande du mainteneur pendant la séance » (`poste-windows/README.md`, « Points facultatifs ») ; « rappels du 78e point : non faits » (`README.md` du jalon). La fiche les classe en « Reliquats […] laissés au mainteneur » (l. 5281). Aucune issue ne les porte.
  3. Le message de `v4.0.0` n'en dit rien, ni comme fait, ni comme limite (V3, lecture du fichier).
  4. Depuis la dernière batterie unitaire complète relevée sous Windows (27/11, tête `5c52a2d`), `app.R` et `R/display_helpers.R` ont changé de +398 / −54 lignes jusqu'à l'état étiqueté (V17). À JS3, seuls deux fichiers unitaires ont tourné sous Windows, à titre d'information.
- **Ce que cela change** : rien pour ce que l'étiquette certifie (moteur, références, critère de l'ADR 0006). Mais la restitution, c'est-à-dire ce qu'un rapport figé montrera au dossier, n'a été contrôlée au poste ni sur données réelles, ni dans son rendu. Un rappel sans échéance, sans issue et sans condition a déjà traversé quatre jalons ; il traversera le suivant.
- **Solutions**
  1. *Maintenir* : reliquat laissé au mainteneur. Coût nul.
  2. *En faire une condition de la remise* : le passage de remise (D-202) ne s'ouvre pas sans ces cinq contrôles ; une issue `ready-for-human` les liste avec la pièce attendue pour chacun. Coût : une issue, puis une séance au poste.
  3. *Trier et clore* : le mainteneur dit lesquels gardent un sens ; les autres sont abandonnés par écrit, et le message de la prochaine étiquette porte la limite « restitution non contrôlée au poste sur données réelles ». Coût : une décision et une ligne.
  4. *Les faire pendant cette revue*, à l'étape 7, quand `app-review` relit l'interface, par une session locale au poste. Coût : une séance ; c'est la solution qui éteint le sujet.
- **Avis du relecteur** : solution 4 si le poste est disponible pendant la revue, sinon solution 2. Dans les deux cas une issue, pour que le rappel cesse de vivre dans des fiches closes.

### GJ-6 — La batterie sous Windows est jugée à la main contre deux codes d'échec, et ne couvre pas les chemins nouveaux

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-143, D-126 ; ADR 0006, annotation du 14/11 et note du 25/11 ; fiches des jalons 3.1.1 et JS3.
- **Constat et preuve**
  1. Le critère est bien appliqué (§ 1.3, point 3 ; V10, V11). Mais il n'existe que sous forme de texte. Les deux scripts qui le servent rendent le code 1 et écrivent « BASCULE REFUSEE » et « ECHEC » (`codes_de_sortie.txt` des deux jalons) ; l'acceptation est rédigée par la session qui a lancé la batterie, à partir d'une sortie de 9 781 lignes. C'est la cinquième fois (KR, JS1, JS2, 3.1.1, JS3) que les deux mêmes feuilles sont jugées ainsi.
  2. Ce jugement à la main s'est déjà trompé dans un relevé : à JS3, la revue finale a corrigé un décompte (« une feuille, non cinq ») et une contradiction (`docs/revues/20261130-js3-jalon/README.md`, étape 8). La conclusion n'en était pas changée, mais l'erreur était dans la pièce qui fonde l'étiquette.
  3. Les sept cas ne passent par aucun des chemins modifiés par A3 et par A5 : « Aucun des sept cas n'est dans le domaine d'A3 » (feuille de route, l. 4769) ; « le chemin d'A5 n'est exercé par aucun des sept cas, tous en annexe II » (l. 5240). Ces chemins sont relevés par un fichier unitaire choisi au cas par cas, « à titre d'information ».
  4. La batterie unitaire complète n'a pas tourné sous Windows à l'état étiqueté : son dernier relevé date du 27/11 à `5c52a2d` (4 611 assertions, 31 minutes), et `R/engine.R` a changé de +532 / −60 lignes depuis (V17).
- **Ce que cela change** : pour qui lit « batterie sous Windows acceptée » dans l'étiquette, cela veut dire « non-régression de sept cas de l'annexe II, jugée à la main », et non « état vérifié sur le poste ». Aucun résultat n'est en cause : les sept σ_USP sont ceux des références et aucune p-value ne bouge (V10).
- **Solutions**
  1. *Maintenir* le jugement à la main. Coût nul.
  2. *Écrire le critère en code* : un script de `tests/` qui applique les points 1 à 5 et rend 0 ou 1, le point 5 étant borné aux feuilles d'une matrice de réplications qui ne franchissent pas la statistique observée ; garde contre la comparaison vide et cas négatifs exécutés. Coût : une tâche de circuit 3 avec validation d'`actuary` sur la traduction du point 5 ; aucun résultat changé.
  3. *Ajouter la batterie unitaire complète sous Windows* au SHA de la batterie, comme condition, par une annotation de l'ADR 0006. Coût : environ une demi-heure de poste par étiquette.
  4. *Ajouter un cas de référence de l'annexe XIV*. Changement du contrat des références : à instruire par `audit` et `actuary` (§ 4).
- **Avis du relecteur** : solutions 2 et 3 avant la prochaine étiquette. La décision d'accepter les deux batteries était juste ; c'est sa forme qui ne tiendra pas à la longue.

## 3. Défauts mineurs

- `docs/feuille-de-route.md:4823`, `:5672`, `:9987` — « `git ls-remote --tags origin` : `v3.1.0` seule » : inexact, `v2.1.0` et `v3.0.0` existaient depuis le 18/11 (objets datés 2026-11-18T20:11:33Z). Sans effet : le point était l'absence de `v3.1.1`.
- Corps de la PR #640 (export `pr-640.md`, l. 17) — la seconde vérification préalable, à coller avec son heure « juste avant la fusion » (ADR 0021, annotation du 29/11, point 2), n'y figure pas. La garde du workflow l'a faite mécaniquement.
- `CLAUDE.md:98` — « Document unique (~20 500 lignes) » : le `.tex` en compte 23 722.
- `CLAUDE.md:50` et ADR 0021, § 7 — la ligne « Étiquette de jalon » décrit une procédure « après la fusion du jalon » alors qu'aucun jalon n'est plus prévu (annotation du 27/11, point 1). À reprendre avec la décision sur GJ-3.
- `CONTEXT.md` — aucune entrée pour « étiquette de jalon », « SHA de la batterie », « gel », « état documenté sans étiquette », termes employés par l'ADR 0021 et par les messages d'étiquette.
- Règle de numérotation des versions (majeur, mineur, correctif) — écrite seulement dans trois décisions de la feuille de route (l. 5662, Q-76-2 ; l. 5681, Q-82-3 ; Q-67-1), ni dans `README.md`, ni dans `CONTEXT.md`, ni dans un ADR.
- `README.md` — ne dit pas qu'un état de référence se retrouve par son étiquette (`git checkout v4.0.0`), alors que l'ADR 0021 présente l'étiquette comme « ce qu'un relecteur trouve en clonant le dépôt ».
- Objet `v4.0.0` — non signé, auteur nominal `Claude` pour un acte fait par le jeton d'Actions (ADR 0021, § 4, l'assume). Remarque, sans suite demandée.
- `.github/workflows/etiquettes.yml:38` — le commentaire `# v4.4.0` de l'action épinglée n'a pas pu être contrôlé (*non vérifié* : accès à ce dépôt tiers refusé à la session).

## 4. Questions pour un autre relecteur

- **`audit`, `actuary`** — Aucun des sept cas de référence n'est en annexe XIV (feuille de route, l. 5240). Le chemin d'A5 et le barème de crédibilité de l'annexe XIV ne sont couverts que par des tests unitaires. Un cas de référence est-il justifié (GJ-6, solution 4) ?
- **`actuary`, `audit`** (D-143) — Fond de l'acceptation des deux feuilles `stats_boot` de `premium_interieur` : j'ai remesuré les marges sur la référence actuelle (1,32e-3 et 1,96e-4, V11) ; la conclusion « aucun décompte Monte-Carlo n'est touché » leur revient.
- **`regulatory`** (D-196) — Depuis la fermeture de #463, quel acte porte la veille de la date d'application des orientations EIOPA-BoS-25/249 ? Le PDF du 23/12 (`\versiondoc` 5.3, PR #643) a été compilé sans veille consignée, et aucun jalon avec consultation des sources n'est prévu.
- **`actuary`, `regulatory`** (D-85) — Exactitude de fond des « Limites » du message de `v4.0.0` (convention (B), limite P-6, Bartels à T ≤ 9, classe A).
- **`architect`, lot de l'ADR 0023** (D-224, D-225) — Contradiction entre `CONTEXT.md:338` et le § 8 de la feuille de route sur ce qu'est une version (GJ-3). Par ailleurs, la PR #643, dite « correctif rapide », touche le `.tex`, le PDF, deux workflows et `CLAUDE.md` (V18) : est-ce compatible avec la définition du correctif rapide (« un seul domaine, pas de `.tex` ») ?
- **`app-review`** — Les cinq contrôles de GJ-5 (rendu plotly, légende « degenere », barre de progression, rapports figés) sont de son domaine.

## 5. Retour

- **Statut** : `complet`. Les 40 décisions portent un verdict ; les quatre points demandés par la session ont une réponse (§ 1.3).
- **Résultat** : 35 décisions confirmées, 5 renvoyées ; six constats (GJ-1 défaut majeur ; GJ-2, GJ-4, GJ-5, GJ-6 décisions à reconfirmer d'importance normale ; GJ-3 décision à reconfirmer d'importance haute) ; neuf défauts mineurs. Aucun effet sur σ_USP, une p-value ou un verdict.
- **Preuves** : tableau du § 1.2 (V1 à V18), toutes *vérifiées* par commande. *Hypothèses* : règle interne de GitHub sur le push d'une référence dont les workflows diffèrent (D-131) ; échec possible de la voie de repli dans le même cas (GJ-1, point 5) ; compatibilité d'une règle sur les étiquettes avec la création par le workflow (GJ-4). *Non vérifiés* : la rupture de contrat d'A5 (D-195), reprise de la fiche JS3 et de l'ADR 0022 ; l'épingle de `actions/checkout` ; le contenu des journaux des exécutions Actions.
- **Informations manquantes** : portée `workflow` du jeton du gestionnaire d'identifiants du poste ; droits par défaut du jeton d'Actions dans les réglages du dépôt (chemin d'API refusé) ; journal des agents des branches de la version.
- **Décisions non résolues** (toutes au mainteneur) : corriger ou non le workflow (GJ-1) ; trace de l'écart de `v4.0.0` (GJ-2) ; désignation de l'état revu, numéro et étiquette (GJ-3) ; règle de protection des étiquettes (GJ-4) ; sort des cinq contrôles manuels (GJ-5) ; forme du critère de la batterie (GJ-6).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR 0021 à annoter (GJ-1, GJ-2, GJ-3, GJ-4) ; ADR 0006 à annoter si GJ-6, solution 3 ; ADR 0023 et `CONTEXT.md` touchés par GJ-3 ; contrat partagé : `.github/workflows/` (GJ-1) et `DESCRIPTION` (GJ-3) ; aucun changement de résultat ; aucun désaccord entre agents ; seuil « macro » non atteint.
- **Prochaine action recommandée** : présenter GJ-3 seul, en premier (importance haute), puisque sa réponse décide si GJ-1 doit être corrigé avant une nouvelle étiquette et où va l'erratum de GJ-2.
