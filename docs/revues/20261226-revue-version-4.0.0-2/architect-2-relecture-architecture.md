*Rédigé par l'agent `architect-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « architecture, contrats partagés, outillage et CI (B3 à B6) », le 26/12/2026.*

# Relecture de fond : architecture, contrats partagés, outillage et CI (B3 à B6)

**En bref.** 28 décisions relues : 26 confirmées, 2 renvoyées à un constat. Trois constats de version, aucun ne touche σ_USP, un verdict ou une p-value :

| N° | Nature | Importance | Titre |
|---|---|---|---|
| T-1 | défaut, majeur | normale | La voie de repli pour poser une étiquette peut la pousser alors qu'un de ses contrôles a échoué |
| T-2 | décision à reconfirmer | normale | La preuve que la 4.1.0 reste compatible avec la 4.0.0 vient d'un script lancé à la main ; rien n'avertit quand elle n'est plus à jour |
| T-3 | décision à reconfirmer | normale | Le tableau visé par le mainteneur pour #670 n'est conservé que sur une branche que rien ne protège ; le fichier versionné est réécrit par le script, phrase de visa comprise |

Le contrat de la déclaration de péréquation (ADR 0024, points 1 à 9), la règle des objets antérieurs et le script de pose des étiquettes tiennent ce qu'ils annoncent, à la lecture comme à l'exécution.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**
- Le brief commun de l'étape 4 ; `docs/revue-de-version.md`, rubrique 1 et les 28 lignes du lot en rubrique 2.
- `docs/revues/20261226-revue-version-4.0.0-2/coder-1-inventaire.md` (C-1 à C-80, dix signalements).
- ADR 0024, en entier (points 1 à 9, condition de la 4.1.0, S-1 à S-6, critères, corrections, état).
- `.claude/rules/moteur.md` ; `CLAUDE.md`, « Architecture ».
- Annotations de décembre des ADR 0003 (25/12), 0006 (24/12), 0019 (25/12), 0021 (24/12) et 0022 (25/12, et renvoi du 26/12, l. 87) ; `CONTEXT.md`, « Objet antérieur » (l. 383-385).
- `git diff c24c922..568f802` de `R/engine.R` (1 125 lignes de diff), d'`app.R`, de `R/display_helpers.R`, de `DESCRIPTION`, de `.github/` (trois workflows, gabarit de PR) et de `tests/test_reproductibilite.R`.
- `.github/scripts/poser_etiquettes.sh` (150 lignes) et `.github/workflows/etiquettes.yml`.

**En partie**
- `tests/juger_batterie_windows.R` : l. 1-135 et 660-799 (en-tête, constantes, accord des références avec le SHA, programme principal). Les règles R1 à R15 (l. 136-659) ne sont pas lues : fond d'`actuary`, code d'`audit`.
- `tests/unitaires/test_juger_batterie_windows.R` : l. 1-110, 712-752, 857-880.
- `tests/unitaires/test_garde_etiquettes.R` : l. 1-125 ; `tests/unitaires/test_copies_fk.R` : l. 1-60.
- `tests/tableau_perequation_entiere.R` : l. 1-140 et recherches ciblées ; `tests/tableau_refus_xiv1.R` : recherches ciblées.
- `tests/unitaires/test_perequation.R` (l. 812-832, 884-905 et recherches), `test_trace_metadata.R` (l. 1-40), `test_application_partie_2.R` (recherches), `test_garde_ecrasement.R` (l. 262-300).
- Les trois scripts de mesure nouveaux (`calibration_regime_p_exactes_t8.R`, `calibration_regime_ordre_volumes_t8.R`, `niveau_bandes_regime_t8.R`) : options, gardes d'écriture et codes de sortie seulement.
- ADR 0021 : annotation du 24/12 en entier, § 2, début de l'annotation du 29/11.
- État final de la première revue : lignes CV-10, CV-12, CV-20, CV-24 à CV-28 du tableau des décisions, et m-65.
- `R/display_helpers.R`, l. 3356-3398 et 3722-3740 (identité du code au rapport figé).

**Non lu**
- `regulatory-1-inventaire.md` (lignes R-n), `actuary-1-inventaire.md` et `inventaire-par-relecteur.md` : les décisions ont été instruites sur les ADR, le code et les lignes C-n.
- Exports des PR et des issues ; dossiers `docs/revues/20261224-b3-etiquettes-et-batterie/` et `20261225-b6-perequation/`, cités d'après les ADR.
- `.github/scripts/garde_etiquette.sh` (inchangé dans le diff), `tests/outils_mesure_*.R`, `ci.yml` hors diff, ADR 0022 hors annotations.
- Textes réglementaires : hors du lot.

**Mesures faites** (R sous `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`, un seul processus R, quelques secondes chacune ; scripts sous `/tmp/claude-0/s/677853716254/scratchpad/architect2/`)

| Mesure | Résultat |
|---|---|
| `engine_valider_declarations("premium", 1, "XIV", activite_perequation = "entierement")`, sans date | `ok = FALSE` (un motif : la date), 13 éléments, `sigma_acte = 0.027`, un avertissement, identique à celui rendu avec une date ; texte identique sous `OutDec = ","`, `scipen = -5`, `digits = 3` |
| `.engine_etat_perequation()` sur treize formes | cinq états reconnus ; `NA_character_`, `""`, vecteur, facteur, nombre, chaîne nommée, logique à classe : irrecevables ; `NULL` et `NA` lus selon `relu`, comme l'écrit l'ADR 0024 |
| `run_engine()` en XIV-1, « entièrement », primes, B = 99 | `sigma_usp = 0,1018528021` (valeur de l'ADR) ; champ de classe `character`, `isTRUE()` faux ; les deux traces aboutissent |
| Même objet, champ retiré, puis présent et `NULL`, puis altéré | « absent : objet produit par une version antérieure… Relancer le calcul » ; « invalide : … (objet altéré) » ; `TRUE`, `"en_partie"`, `NA` : message de la déclaration ; `FALSE` : « sigma standard recalculé différent » |
| Même objet, `n_fournies` retiré avec un champ `n_fournies_bis` présent | refus « absent » : pas de correspondance partielle |
| Catalogues | `USP_CATALOGUE_MC` : 32 entrées, 8 à `extremes` ; `MW_CATALOGUE_MC` : 13 et 6 ; `Bartels` présent |
| `git cat-file tag` de `v4.0.0` et `v3.1.0` contre leurs fichiers | `v4.0.0` : une ligne de différence, celle que cite l'ADR 0021 ; `v3.1.0` : identique |
| md5 cités par le tableau de #670 contre la tête | `R/engine.R` `028bd6e0…`, `display_helpers.R`, `charger_moteur.R`, `outils_tests.R` et le script : tous égaux à ceux de la tête |
| `git diff 2d41b4a 568f802` du tableau de #670 | aucune ligne de σ_USP ne change |
| Bloc de repli de l'ADR 0021 sur un dépôt temporaire, quatre façons de l'exécuter | voir T-1 |

### 1.2 Un verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-3 | confirmée | L'entrée `Bartels` reste exploitée par une ligne, qui affiche sa p Monte-Carlo, comme huit autres diagnostics par décision ; la retirer aurait changé la forme de `bootstrap` et les références sans rien corriger. Décomptes mesurés : 32 entrées, 14 statistiques à `extremes` pour les deux méthodes. |
| D-115 | confirmée | Neuf étapes lues dans l'ordre annoncé ; les refus ont un arrêt explicite, et le script est lancé par `bash fichier` (`etiquettes.yml:46`), où l'arrêt sur erreur agit. Le job ne garde que le checkout et l'appel. |
| D-116 | confirmée | Les cinq garde-fous sont dans le script (l. 82, 96-104, 114-124, 142-145, 73-79), chacun avec son code de sortie. |
| D-117 | confirmée | Nécessaire : `v4.0.0` diffère de son fichier d'une ligne, un contrôle strict bloquerait toute pose suivante. Reste qu'un fichier modifié après la pose passe sans alerte : défaut mineur m-4. |
| D-118 | confirmée | L'identité est posée dans l'environnement de `git tag` (l. 107-108), la configuration du dépôt n'est pas modifiée ; le script se suffit, hors du job. |
| D-119 | → T-1 | Le bloc à coller ne tient pas sa promesse dans tous les contextes d'exécution, et aucun test ne le couvre. |
| D-120 | confirmée | Sans la liste figée, un `|| true` ou un déclencheur ajouté passerait en CI ; c'est le seul workflow qui écrit. La latitude laissée au SHA du checkout suffit à Dependabot. |
| D-121 | confirmée | Écart vérifié : une ligne, celle de l'ADR ; `v3.1.0` identique à son fichier. |
| D-127 | confirmée | Le contrat entre les deux scripts est tenu des deux côtés : le test lance le vrai `test_reproductibilite.R` et fait lire sa sortie par le juge (`test_juger_batterie_windows.R:712-752`). La liste fermée de deux SHA dit sa limite. |
| D-128 | confirmée | Juger un relevé avec les références de son SHA est la seule lecture cohérente. Le mode dégradé (SHA inconnu : avertissement, code 0) est écrit et testé ; question à `audit` au § 4. |
| D-134 | confirmée | Comparaison du code et des commentaires, cinquième copie refusée, voies non relevées dites dans l'en-tête et dans la règle. |
| D-136 | confirmée | Des quatre options, c'est la seule qui n'ajoute ni champ ni argument et ne casse aucun appel valable sous 4.0.0. Son prix, un champ à deux types, est borné par D-147. À reprendre au prochain numéro majeur : une entrée d'un seul type. |
| D-146 | confirmée | Les deux valeurs sont désormais employées ; elles sont sourcées, lues par une seule fonction, et le script du tableau les contrôle contre des constantes écrites à part. |
| D-147 | confirmée | Chaque état a une seule écriture, aucune conversion (mesuré sur treize formes) ; la règle de lecture par `identical()` est gardée par un test sur l'arbre syntaxique de `R/` et d'`app.R`. |
| D-148 | confirmée | Treize éléments mesurés, les anciens à leur rang ; une seule fonction classe les états. L'avertissement est rendu que la validation aboutisse ou non, ce dont dépend D-181. |
| D-149 | confirmée | La trace recalcule la valeur et la confronte au σ standard du résultat : un objet altéré est refusé (mesuré). Aucun champ ajouté, donc aucune référence touchée. |
| D-150 | confirmée | Texte fixe, indépendant des options de l'appelant (mesuré) ; joint à l'assemblage du résultat abouti seulement. L'effet chiffré n'a qu'un siège, la table du paramètre standard. |
| D-154 | confirmée | Les quatre constantes sont dans le moteur et l'application les affiche par référence. Une phrase de fond reste écrite dans `app.R` : défaut mineur m-2. |
| D-158 | → T-2 | La preuve existe et elle est à jour, mais rien ne la tient à jour. |
| D-163 | confirmée | La règle « CI verte à chaque commit » l'emporte sur la lettre de la skill ; le cas reviendra à chaque texte du moteur que l'application affiche. La skill est à aligner à l'étape 9 (m-7). |
| D-164 | confirmée | Un contrôle neutralisé fait échouer le script, ce qui manquait aux scripts de tableau. La convention n'est écrite nulle part : à consigner à l'étape 9. Voir aussi T-3 pour la phrase de visa. |
| D-167 | confirmée | La trace réglementaire ne devine jamais, l'aide graphique tolère : la règle est écrite une fois, dans `CONTEXT.md`. La version de format reste renvoyée au cadrage de la version suivante (CV-28, non rouverte). |
| D-168 | confirmée | Un siège, deux messages, mesurés sur quatre champs. Un cas reste hors du partage : défaut mineur m-3. |
| D-181 | confirmée | L'application ne lit ni le texte ni le segment ; la chaîne est couverte par un test (`test_application_partie_2.R:1247-1251`). Contrairement au signalement 3, la décision est écrite : ADR 0024, point 6, note du 25/12. |
| D-183 | confirmée | Les cinq SHA figés des deux scripts sont sur `main` et contrôlés par md5. Ce n'est pas le cas du commit visé, que le script cite : T-3. |
| D-188 | confirmée | Le relevé réel de JS3 est le seul cas positif vrai ; l'extrait se reconstruit par le test lui-même. Deux fragilités mineures : m-5 et m-6. |
| D-189 | confirmée | Pose réelle sur un dépôt temporaire, altération injectée de l'extérieur : le script en service est celui qui est testé, sans chemin réservé au test. |
| D-192 | confirmée | Un relevé publié n'est jamais écrasé ; le code 2 distingue l'arrêt demandé par le critère d'une erreur. Les deux scripts de tableau de visa, eux, gardent `--remplacer` : T-3. |

### 1.3 Signalements 3 à 6 de l'inventaire C

| N° | Instruction | Conclusion |
|---|---|---|
| 3 | Six décisions données « sans ADR ni ligne au § 4 ». Une seule est du lot, C-32 (D-181) : elle est écrite à l'ADR 0024, point 6 (l. 137, note du 25/12). Les cinq autres (D-34, D-169, D-179, D-185, D-190) relèvent d'`audit`, d'`app-review` et d'`actuary`. | Signalement inexact pour C-32. Dans le lot, deux décisions n'ont pas de règle écrite : D-164 et D-163, à consigner à l'étape 9. |
| 4 | Les relevés de #661 et de #667 portent le md5 `4288b3a7…` ; la tête est à `028bd6e0…`. L'écart entre les deux est la part B6 du diff, lue en entier : déclaration, paramètre standard, avertissement, traces. Aucune fonction d'estimation, de test, de bootstrap ou de p-value n'y figure (*vérifié* par lecture). La partie 3 du tableau de #670 le recoupe : 136 objets complets `identical()` entre ces deux moteurs. | Les relevés restent valables. Une phrase le dira au gel (#678). Que les scripts de mesure n'appellent aucune fonction touchée est une *hypothèse* (non exécutés) : question à `actuary` et `audit`, § 4. |
| 5 | La mesure d'ordre des volumes exige le md5 du fichier par jeu, qui est hors du dépôt. Le régénérer demande environ 16 minutes : au-delà du budget de mesure. | *Non vérifié.* Mesure à faire, protocole au § 4. |
| 6 | Instruit. | T-3. |

## 2. Constats de version

### T-1 — La voie de repli pour poser une étiquette peut la pousser alors qu'un de ses contrôles a échoué

- **Nature** : défaut, majeur.
- **Importance** : normale. À traiter avant l'étiquette de la version (#678).
- **Objet** : D-119 ; ADR 0021, annotation du 24/12/2026, point 6 (l. 232-262), et § 2 (l. 55).

**Constat et preuve.**

L'ADR donne un bloc de vingt-cinq lignes à coller sous Git Bash quand le workflow ne peut pas poser l'étiquette. Il affirme (l. 262) : « Le push n'a lieu que si toutes les lignes qui le précèdent ont réussi, et l'étiquette n'est posée que si la dernière ligne s'affiche. »

Aucun contrôle du bloc ne porte son propre arrêt : tous comptent sur `set -euo pipefail` (l. 237). Or bash ignore cet arrêt sur erreur, pour toute une commande composée, quand elle est exécutée dans certains contextes (à gauche de `&&` ou de `||`, condition d'un `if`).

Mesure sur un dépôt temporaire (origine nue et clone ; `Version: 9.9.9` dans `DESCRIPTION` à la cible ; fichier d'étiquette contenant une ligne en « # » ; bash 5.2.21 sous Linux). Le bloc est extrait de l'ADR tel quel, seuls le nom et la cible sont remplis.

| Cas | Façon d'exécuter le bloc | Contrôles en échec | Ce qui se passe |
|---|---|---|---|
| A | `bash fichier`, au premier niveau | `Version` ≠ nom | arrêt, code 1, rien de poussé |
| B | collé dans un shell interactif (`bash -i`, entrée standard) | `Version` ≠ nom | arrêt, rien de poussé |
| C | `source fichier && echo …` | `Version` ≠ nom ; ligne `cible` ≠ cible | deux messages « ARRET, rien de pousse », puis l'étiquette est créée et **poussée** ; « v9.9.7 posee sur … » ; code 0 |
| D | collé tel quel dans l'outil de commande de la présente session (Claude Code) | les deux mêmes | deux messages « ARRET, rien de pousse », puis `[new tag] v9.9.6 -> v9.9.6`, « v9.9.6 posee sur … », code 0 ; `git ls-remote` montre l'étiquette sur l'origine |
| témoin | comme D, nom conforme à la `Version` | aucun | posée ; message distant identique au fichier, ligne en « # » comprise |

- Les cas A, B et le témoin confirment que le bloc fait ce qu'il annonce quand il est collé à la main dans un shell interactif. *Vérifié* sous Linux ; sous Git Bash, *non vérifié*.
- Les cas C et D démentent la phrase de la l. 262. *Vérifié* pour le résultat. Que l'outil de commande d'une session exécute le texte dans un contexte où bash ignore l'arrêt sur erreur est une *hypothèse* sur son mécanisme ; l'effet, lui, est mesuré.
- Le cas D n'est pas théorique : le § 2 de l'ADR ouvre le repli « par le mainteneur, ou par une session **locale** sur son ordre exprès (cas de `v2.1.0` et `v3.0.0`) ». Une session exécute une commande comme au cas D.
- Aucun test ne couvre le bloc : `grep -i repli tests/unitaires/test_garde_etiquettes.R` ne rend rien. D-119 l'a voulu ainsi (« le script ne sert pas ici »).
- Le script du workflow n'est pas touché par ce défaut : il est lancé par `bash .github/scripts/poser_etiquettes.sh` (`etiquettes.yml:46`), au premier niveau, et ses refus ont un arrêt explicite (`refuser`, `|| exit $?`). *Lu*, et couvert par la pose réelle du test.

**Ce que cela change.** Une étiquette de version peut être posée sur une mauvaise cible, avec un numéro qui ne correspond pas à `DESCRIPTION`, ou avec un message qui diffère du fichier : la classe de défaut que CV-25 et CV-26 ont voulu fermer. La session lirait à la fois « ARRET, rien de pousse » et « posee ». Une étiquette posée n'est jamais déplacée ni réécrite (ADR 0021, § 1 ; CV-27 : aucune règle GitHub ne la protège) : l'erreur resterait. Aucun effet sur σ_USP ni sur un verdict. Le risque ne se présente que si le repli sert, et qu'une session l'exécute.

**Solutions.**

1. *Corriger le bloc.* Chaque ligne de contrôle porte son arrêt (`|| exit 1`), et la phrase de la l. 262 est précisée. Coût : une annotation d'ADR par `architect`. Le bloc reste sans test.
2. *Faire du repli un script versionné et testé.* Un fichier `.github/scripts/` lancé par `bash`, avec le nom et la cible en arguments, des arrêts explicites et les contrôles du bloc ; `test_garde_etiquettes.R` reçoit ses cas négatifs, dont un lancement à gauche de `&&`. Renverse la forme de D-119 (bloc à coller) et garde son fond (mêmes contrôles, aucune porte dérobée dans `poser_etiquettes.sh`). Coût : un commit `repo:` et un commit `tests:`, circuit 3, `audit` léger. Le fichier est hors de `.github/workflows/` : la garde des workflows n'est pas concernée.
3. *Réserver le repli au mainteneur, collé à la main.* Retirer « ou par une session locale » du § 2. Coût : une ligne d'ADR ; le repli ne se délègue plus.

**Avis du relecteur.** Solution 2, avant l'étiquette de #678. Si elle est jugée trop lourde pour cette revue, solutions 1 et 3 ensemble, tout de suite.

### T-2 — La preuve que la 4.1.0 reste compatible avec la 4.0.0 vient d'un script lancé à la main ; rien n'avertit quand elle n'est plus à jour

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-158 (S-5 de l'ADR 0024), avec D-183.

**Constat et preuve.**

- Le rang mineur du numéro 4.1.0 repose sur une condition : tout appel et tout objet valables sous 4.0.0 le restent (ADR 0024, « Condition de la version 4.1.0 » ; ADR 0023, annotation du 24/12, point 4).
- La CI ne la prouve pas, et le dit : elle teste un objet « de même forme », produit par le moteur courant (`test_perequation.R:821-824` ; `test_trace_metadata.R:12-15`). ADR 0024, S-5 : « seul le script du tableau de visa la prouve : il est **obligatoire** ».
- **Aujourd'hui la preuve est à jour.** Le tableau versionné a été relancé après #671 (`64304f0`) : 136 cas sur 136. Les md5 qu'il cite pour `R/engine.R` (`028bd6e0…`), `R/display_helpers.R`, `R/charger_moteur.R`, `tests/outils_tests.R` et le script sont ceux de la tête (*vérifié*, `md5sum`).
- **Rien ne la tient à jour.** Aucun test ne lit le tableau : `grep -rn 'issue670\|perequation-entiere' tests/ .github/` ne rend rien. Un commit qui touche `R/engine.R` après `64304f0` laisse le tableau tel quel, « condition tenue » comprise, et la CI reste verte. L'en-tête du script écrit pourtant : « Le relevé vaut pour ce md5 seul ».
- **Le motif de S-5 n'est pas une contrainte.** S-5 écrit : « La batterie de CI clone à faible profondeur : ni l'étiquette ni le commit n'y sont atteignables. » C'est le réglage d'un job (`ci.yml:45`, `fetch-depth: 2`). Trois workflows du dépôt clonent déjà tout l'historique (`etiquettes.yml:43`, `mots-cles-fermeture.yml:54`, `pdf-invariant.yml:56`). Aller chercher le moteur de `v4.0.0` dans la CI n'a pas été pesé : l'option ne figure pas aux « Options écartées » de l'ADR.
- **Le contexte change.** Cette revue peut retenir des corrections qui touchent `R/`. L'ADR prévoit une confirmation « au gel (#678) », à la main.

**Ce que cela change.** Le dossier pourrait porter un tableau qui dit la condition tenue pour un moteur qui n'est plus celui livré ; le rang du numéro de version reposerait sur une preuve non rejouée. Aucun effet aujourd'hui, ni sur σ_USP ni sur un verdict.

**Solutions.**

1. *Maintenir.* Le script est relancé au gel, comme prévu. Coût nul ; tient à la mémoire de la session qui fera le gel.
2. *Un contrôle unitaire de fraîcheur.* Le md5 de `R/engine.R` cité par le tableau doit être celui de la tête (de même pour `R/display_helpers.R`), avec son cas négatif. La CI échoue dès que le moteur change sans relance, comme elle le fait déjà pour le PDF et le `.tex`. Coût : un commit `tests:`, `audit` léger ; chaque commit du moteur demande alors de relancer le script (274 s puis 502 s relevés sur quatre processus, historique complet).
3. *Rejouer la preuve dans la CI.* Un job récupère `e25dc06` et `e6381bc` et lance la partie 3 du script. La preuve devient permanente. Coût : un job de plus, durée à mesurer, modification de `ci.yml` (donc règle d'ordre de l'ADR 0021 avant une étiquette).

**Avis du relecteur.** Solution 2 dès qu'une correction de cette revue touche `R/engine.R` ou `R/display_helpers.R` ; sinon la solution 1 suffit pour clore. Solution 3 au cadrage de la version suivante, avec la version de format que CV-28 y a déjà renvoyée.

### T-3 — Le tableau visé par le mainteneur pour #670 n'est conservé que sur une branche que rien ne protège ; le fichier versionné est réécrit par le script, phrase de visa comprise

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : signalement 6 de l'inventaire C ; ADR 0024, réserve 3 (l. 397) ; scripts des tableaux de visa (D-164, D-183) ; règle de D-192.

**Constat et preuve.**

- Le visa du 25/12 a été donné « sur le tableau du commit `2d41b4a` » (ADR 0024, l. 385). Ce commit n'est sur aucune branche fusionnée : `git branch -a --contains 2d41b4a` ne rend que `remotes/origin/claude/regeneration-670`, et `git merge-base --is-ancestor 2d41b4a 568f802` échoue (*vérifié*). La branche existe encore (`git ls-remote --heads origin`, tête `2809539`).
- Le script écrit lui-même la phrase du visa, en dur : `tests/tableau_perequation_entiere.R:665`, « Le mainteneur a accordé le 25/12/2026, sur le tableau du commit `2d41b4a`, son visa aux σ_USP ci-dessous. » De même pour #669 (`tests/tableau_refus_xiv1.R:472`), dont le commit visé, `e6381bc`, est lui sur `main`.
- Le script ne fixe pas les valeurs visées. Ses contrôles sont des relations (σ_USP nouveau = c × terme estimé + (1 − c) × écart-type de l'acte, à 1e-12), le terme estimé étant lu dans le résultat du moteur 4.0.0 sur les fichiers de `tests/donnees/`. `grep '0\.10185' tests/tableau_perequation_entiere.R` ne rend rien.
- Le fichier versionné a été réécrit deux fois depuis le visa (`4a5ffa7`, puis `64304f0` sur un moteur modifié, md5 `34704020…` devenu `028bd6e0…`), chaque fois avec la phrase du visa.
- **Aujourd'hui les nombres sont bien ceux du visa** : `git diff 2d41b4a 568f802 -- docs/tableaux/20261225-issue670-perequation-entiere.md` ne change aucune ligne de σ_USP ; il change la phrase du visa, une note, les cas négatifs (60 devenus 63) et les lignes de provenance (*vérifié*).
- Précédent : m-65 de la première revue. `claude/regeneration-48` a été supprimée, et le commit `4826b49` que citait une synthèse est devenu inaccessible.
- Aucune règle ne dit le sort d'une branche `claude/regeneration-<issue>` après le report du code. `CLAUDE.md` la dit « sans PR ni fusion » ; la skill `verifier-reproductibilite` n'a pas de clause de conservation (recherche de `supprim`, `conserv`). La réserve 3 de l'ADR 0024 est la seule des trois sans mention de levée, sous un intitulé qui dit « à lever avant la sortie du brouillon » ; la PR #684 est fusionnée.
- D-192 pose pour les scripts de mesure qu'« un relevé existant n'est jamais écrasé ». Les deux scripts de tableau de visa gardent `--remplacer` (`tableau_perequation_entiere.R:53`), employé au visa (ligne « Commande » du tableau de `2d41b4a`).

**Ce que cela change.** Pour le dossier, la pièce que le mainteneur a réellement vue peut disparaître avec une suppression de branche. Et une relance du script, sur un moteur ou des données modifiés, imprimerait la phrase du visa au-dessus de nombres qu'il n'a pas vus, pourvu que les relations tiennent. Aucun nombre n'est faux aujourd'hui.

**Solutions.**

1. *Maintenir*, en écrivant la règle. L'équivalence reste celle de l'ADR 0024 ; une ligne de `CLAUDE.md` dit qu'une branche `claude/regeneration-<issue>` dont un commit porte un visa n'est pas supprimée. Coût : un commit `claude:` ; la preuve tient à une branche.
2. *Fixer les valeurs visées dans le script.* Les quatorze σ_USP de la partie 1 (pour #669, les seize passages au refus) deviennent une table attendue, comparée à la tolérance du comparateur, sous un motif nommé avec son cas négatif ; la phrase du visa ne s'imprime que si elles concordent. Le tableau peut alors être régénéré sans doute, et la preuve ne dépend plus d'une branche. Coût : un commit `tests:` par script, `audit` léger ; aucun résultat ne change.
3. *Ne plus réécrire un tableau visé.* Le fichier vu au visa est versé tel quel ; la mention du visa va à la feuille de route et à la PR ; une relance écrit un autre fichier daté. Aligne les tableaux de visa sur la règle de D-192. Coût : la skill `verifier-reproductibilite` à modifier, pour les visas à venir ; ne règle pas #670 après coup.

**Avis du relecteur.** Solution 2, avec la ligne de conservation de la solution 1 jusqu'à l'étiquette. La solution 3 est à peser par le relecteur de l'organisation.

## 3. Défauts mineurs

Aucun ne change un résultat, une décision ni l'usage de la version.

- **m-1** `docs/tableaux/20261225-issue670-perequation-entiere.md:193` : la ligne « Commande » donne le script sans `--sortie`. Le fichier versionné a donc été écrit hors de la garde d'écriture du script, qui n'écrit que si tous les contrôles passent. Sans effet ici (dernière ligne : « CONTROLES OK »). Le tableau visé portait `--sortie … --remplacer`.
- **m-2** `app.R:1017-1019` : une phrase de fond (« Activite declaree entierement soumise… remplace le sigma brut de l'annexe ») est écrite dans l'application, en double du motif du moteur (`R/engine.R:784-786`). Écart à la lettre de S-4 (D-154).
- **m-3** `R/engine.R:19714-19716`, `.engine_trace_sigma()` : un objet relu dont le champ vaut `TRUE`, `"en_partie"` ou `NA` en XIV-1 reçoit le message d'une saisie (« Declaration a preciser… »), sans le nom de la fonction de trace ni la mention d'un objet altéré (*mesuré*). Un tel objet ne peut venir que d'une altération.
- **m-4** `.github/scripts/poser_etiquettes.sh:73-77` : pour une étiquette déjà posée, le fichier n'est pas comparé à l'objet, même à titre d'avertissement. Un fichier modifié après la pose passe sans alerte, alors que l'en-tête d'`etiquettes.yml` (l. 11-12) dit qu'il « trace le message exact ».
- **m-5** `tests/unitaires/test_juger_batterie_windows.R:42` : un test de la CI lit un relevé rangé dans un dossier d'archives, `docs/revues/20261130-js3-jalon/poste-windows/`. Déplacer ce dossier casserait la batterie ; rien dans le dossier ne le dit.
- **m-6** `tests/unitaires/test_juger_batterie_windows.R:17-20` et `:111` : depuis B4, les références n'ont plus le md5 de JS3 ; l'accord de `js3_references_extrait.rds` avec elles n'est donc plus contrôlé, et le test ne fixe aucune empreinte du fichier.
- **m-7** `.claude/skills/verifier-reproductibilite/SKILL.md:44` : la skill demande de retirer de l'index les tests de l'interface avant le commit `moteur:`. D-163 a fait l'inverse pour garder la CI verte ; la skill n'a pas été alignée.
- **m-8** `docs/adr/0024-perequation-activite-entierement-soumise-ecart-type-de-l-acte.md:397` : la réserve 3 ne porte ni levée ni report, sous l'intitulé « à lever avant la sortie du brouillon » (voir T-3).
- **m-9** `docs/revues/20261226-revue-version-4.0.0-2/coder-1-inventaire.md:161` : le signalement 3 range C-32 parmi les décisions « sans ADR » ; l'ADR 0024, l. 137, l'écrit.

## 4. Questions pour un autre relecteur

**`audit` (étape 7)**

1. `tests/juger_batterie_windows.R:689`, `controler_references()` : SHA du relevé inconnu du dépôt, ou git absent, donne un avertissement et un code 0. Pour un juge écrit afin d'ôter le jugement humain (CV-24), le code 0 convient-il quand l'accord des références avec le SHA n'a pas pu être vérifié ? Une session qui ne lit que le code accepterait. Cas à éprouver : le clone superficiel d'une session cloud au démarrage. Avec `actuary` pour la règle R9.
2. `.github/scripts/poser_etiquettes.sh:81, 107-108, 114-116, 120-121` : ces commandes nues comptent sur l'arrêt sur erreur. Il agit quand le script est lancé par `bash fichier`. Confirmer que le test le lance ainsi, et peser un cas négatif où le script est appelé à gauche de `&&` (mécanisme de T-1).
3. Signalement 5 de l'inventaire C, **mesure à faire** : régénérer le fichier par jeu de #661 avec le script officiel, puis comparer son md5 à celui du relevé (`tests/calibration_regime_ordre_volumes_t8.R:276-284` et `:367-382`). Le faire sur la plateforme de la CI et sur le poste. Si le md5 dépend de la plateforme, la mesure d'ordre ne se rejoue que sur la plateforme d'origine, et l'en-tête doit le dire. Durée annoncée : 16 minutes.
4. Signalement 4 : confirmer que `calibration_regime_p_exactes_t8.R` et `niveau_bandes_regime_t8.R` n'appellent aucune fonction modifiée par #670 et #671 ailleurs que hors XIV-1 (`engine_valider_declarations()`, `usp_parametre_standard()`, `.engine_etat_perequation()`, `.engine_joindre_avertissements()`, `.engine_champ_trace()`, `.engine_trace_sigma()`, `.engine_trace_profondeur()`, `engine_parametre_standard()`).

**`app-review` (étape 7)**

5. `app.R:1017-1019` (m-2) : faut-il une constante du moteur pour cette phrase, comme le veut S-4 ?

**`actuary`**

6. Signalement 4 : les relevés datés de #661 et de #667 demandent-ils, au gel, une phrase disant que le moteur livré en diffère par #670 et #671, sans effet sur ce qu'ils mesurent ?

**`architect`, consultation « organisation »**

7. Le sort des branches `claude/regeneration-<issue>` après un visa, et la solution 3 de T-3 (ne plus réécrire un tableau visé) ; l'écart entre D-163 et la skill (m-7) ; l'absence de règle écrite pour D-164. La règle Q-79-5 elle-même n'est écrite que dans la fiche d'`architect` : `grep -rn 'Q-79-5' .claude/rules CLAUDE.md docs/agents` ne rend rien.

## 5. Retour

**Statut** : complet. Les 28 décisions ont un verdict. Les lectures partielles sont dites au § 1.1 ; une mesure n'a pas été faite (signalement 5).

**Résultat** : 26 décisions confirmées, 2 renvoyées (D-119 à T-1, D-158 à T-2) ; 3 constats de version (un défaut majeur, deux décisions à reconfirmer, tous d'importance normale) ; 9 défauts mineurs ; 7 questions pour d'autres relecteurs.

**Preuves**

| Conclusion | Preuve | Statut |
|---|---|---|
| Le bloc de repli pousse malgré un contrôle en échec (T-1) | exécution sur dépôt temporaire, quatre contextes ; ADR 0021, l. 237 et 262 ; § 2, l. 55 | *vérifié* (Linux, bash 5.2.21) ; Git Bash *non vérifié* ; mécanisme de l'outil de commande : *hypothèse* |
| Le script du workflow n'a pas ce défaut | lecture de `poser_etiquettes.sh` et d'`etiquettes.yml:46` | *vérifié* par lecture ; non exécuté ici |
| La preuve de compatibilité est à jour mais non gardée (T-2) | `md5sum` contre le tableau ; `grep` sans résultat dans `tests/` et `.github/` ; `ci.yml:45` ; trois workflows en `fetch-depth: 0` | *vérifié* |
| Le commit visé n'est pas sur `main`, les nombres sont inchangés (T-3) | `git branch -a --contains`, `git merge-base --is-ancestor`, `git diff 2d41b4a 568f802` du tableau ; script, l. 665 | *vérifié* |
| Les cinq SHA figés des scripts de tableau sont sur `main` (D-183) | `git merge-base --is-ancestor` pour chacun | *vérifié* |
| Contrat de la déclaration et des traces (D-147 à D-150, D-167, D-168, D-181) | mesures du § 1.1 | *vérifié* par exécution |
| Écart de `v4.0.0` à une ligne (D-121) | `git cat-file tag` contre le fichier | *vérifié* |
| Les relevés de #661 et #667 restent valables (signalement 4) | lecture du diff de B6 ; 136 objets `identical()` au tableau de #670 | *vérifié* par lecture ; appels des scripts : *hypothèse* |
| Chaîne de md5 de la mesure d'ordre (signalement 5) | — | *non vérifiée* |

**Informations manquantes**
- Le comportement du bloc de repli sous Git Bash, sur le poste du mainteneur.
- La relance du script du tableau de #670 (502 s sur quatre processus) : non refaite, les quatre cœurs étant pris par la calibration de #677 ; les md5 du tableau ont été comparés à la tête à la place.
- Les lignes R-n de l'inventaire de `regulatory`, non lues.

**Décisions non résolues**
- T-1, T-2, T-3 : au mainteneur, en séance.
- Consignation de D-164 (convention des scripts de tableau) et alignement de la skill sur D-163 : à `architect`, à l'étape 9, une fois la séance passée.

**Tâches proposées, si les constats sont retenus**

| Constat | Tâche | Agent, circuit | Critères d'acceptation |
|---|---|---|---|
| T-1, solution 2 | script de repli sous `.github/scripts/`, tests ; annotation de l'ADR 0021 | `coder`, circuit 3, `audit` léger ; `architect` pour l'ADR | aucun push quand un contrôle échoue, vérifié sur l'origine du dépôt temporaire ; cas négatifs exécutés, dont un lancement à gauche de `&&` ; garde contre la comparaison vide (message et objet relu non vides) ; aucun changement de `poser_etiquettes.sh` |
| T-2, solution 2 | contrôle unitaire du md5 cité par le tableau | `coder`, circuit 3, `audit` léger | md5 lu non vide et unique ; cas négatif exécuté (md5 altéré en mémoire : échec) ; aucun résultat changé |
| T-3, solution 2 | valeurs visées fixées dans les deux scripts de tableau ; ligne de conservation dans `CLAUDE.md` | `coder`, circuit 3, `audit` léger ; session pour `CLAUDE.md` | table attendue non vide, de la longueur annoncée ; cas négatif exécuté (valeur décalée : motif rendu, phrase du visa absente) ; tableau régénéré sans changement d'une ligne de σ_USP |

Aucune de ces tâches ne change un résultat ni un contrat partagé du § 4.2 de `docs/agents/routage.md` : `coder` suffit.

**Critères déclenchés** (`docs/agents/routage.md`, § 4)
- ADR touchés : 0021 (T-1, point 6 de l'annotation du 24/12 et § 2) ; 0024 (T-2, S-5 ; T-3, réserve 3).
- Invariant de `docs/exigences.md`, § 4 : aucun.
- Contrat partagé : aucun n'est modifié par les solutions proposées ; la solution 3 de T-2 toucherait `ci.yml`.
- Changement de résultat : aucun.
- Désaccord : T-1 revient sur une décision d'`architect-approfondi` et d'`audit` (D-119) ; T-2 sur S-5, qu'`actuary` avait approuvée. Entre relecteurs d'une revue de version.

**Prochaine action recommandée** : soumettre T-1, T-2 et T-3 au mainteneur à la première séance, chacun par sa question ; traiter T-1 avant toute pose d'étiquette ; porter les questions 1 à 4 du § 4 au brief d'`audit` pour l'étape 7.
