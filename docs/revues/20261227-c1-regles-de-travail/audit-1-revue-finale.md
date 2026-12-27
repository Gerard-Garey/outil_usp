*Rédigé par l'agent audit (IA), le 27/12/2026.*

# Revue finale complète de C1, `claude/regles-de-travail-2` (PR #737)

**Conclusion : conforme avec réserves.** Aucun constat bloquant ni majeur ; quatre mineurs. m-1 est à corriger avant C2-2, qui réunit exactement le cas en cause. m-2 et m-3 sont des contradictions ou des renvois incomplets créés par la branche. m-4 porte sur un commentaire.

- **Tête relue** : `43a3342`, 20 commits depuis `4c5423d`.
- **Périmètre lu** : le diff en entier (19 fichiers, +290 / −23).
- **Passages non modifiés relus** :
  - la skill `verifier-reproductibilite` (sauf la procédure de régénération, lue dans le contexte du diff) ;
  - l'étape 9 et « Étiquette » de `revue-de-version.md` ;
  - les § 2, 3 et 5.2 de `routage.md`, en extraits ;
  - les annotations antérieures des ADR 0010, 0011 et 0023 ;
  - les fonctions touchées du workflow, avec leurs appelants.

## Constats

### Bloquants, majeurs

Aucun.

### Mineurs

**m-1. « Visas groupés » : `<tête W>` devient ambigu, et le point 1 repris à la lettre se contredit, dès qu'une issue du groupe est entrée.**
- **Emplacement** : `.claude/skills/verifier-reproductibilite/SKILL.md:47`, `:49`, `:53`, `:55`, `:57`.
- **Le texte** :
  - `<tête W>` est définie l. 29 comme la tête de la branche de travail au moment où la branche éphémère est créée. Le point 3 du groupe (l. 55) dit de recréer « depuis `<tête W>` ».
  - Le point 1 du groupe (l. 53) fait entrer une issue avant la séance.
  - Le point 5 (l. 57) étend au groupe l'interdiction de la l. 47 : aucun autre commit sur le code « jusqu'au visa et à l'étape 3 », sinon recréer la branche. À la lettre, l'entrée de l'issue validée par `actuary` impose donc de recréer. Une retouche faite entre deux entrées aussi, alors que la l. 49 l'admet.
- **Scénario** : C2-2. #715, validée par `actuary` seul, entre en tête ; puis #712 est corrigée avant la séance.
- **Mesure** (clone jetable, issues fictives 901 entrée, puis 902 corrigée) :

| Branche recréée depuis | Tableau de 902 | `git diff --cached --quiet <tête visée> -- R app.R tests …` |
|---|---|---|
| `<tête W>` d'origine | calculé sans 901 (`FICT_A;1;1`) | **1** (`R/engine.R` diffère) |
| tête courante de la branche de travail | juste (`FICT_A;2;2`) | 0 |

- **Second cas mesuré** : une retouche qui touche le même passage que l'issue suivante fait échouer `cherry-pick -n` en conflit (code 1, `UU`). La skill ne dit pas quoi faire.
- **Portée** : l'erreur est arrêtée par le contrôle, jamais silencieuse. Elle coûte un tableau, et un visa s'il a déjà été donné.
- **Correction proposée**
  - Point 3 du groupe : « une correction qui touche une issue déjà suivie d'une autre : recréer la branche depuis la **tête courante de la branche de travail** (elle porte les issues déjà entrées), avec les seules issues qui restent, sans réécrire de commit, et refaire leurs tableaux ; cette tête devient `<tête W>` (nom suffixé `-2` si […]) ; »
  - Point 5, première phrase : « […] valent pour le groupe entier ; **ni l'entrée d'une issue du groupe, ni une retouche admise par « Portée », n'est un « autre commit » au sens du point 1** ; si une retouche met `cherry-pick -n` en conflit, l'abandonner (`git reset --merge`) et recréer la branche comme au point 3 ; […] »

**m-2. Au gel, `docwriter` doit déplacer `\dateconsultation` après son passage, mais sa fiche et la règle 9 ne le prévoient pas.**
- **Emplacements** : `docs/agents/revue-de-version.md:126` contre `.claude/agents/docwriter.md:20` et `CLAUDE.md:155-157`.
- **Le texte** :
  - `revue-de-version.md` place ce geste « après la revue finale complète et ses corrections », donc après le passage de l'étape 9, point 2.
  - La branche ajoute à la fiche : « Toute autre retouche demandée après ton passage : signale-la, ne l'écris pas. » Aucune des exceptions énumérées n'est le gel.
  - La l. 67 de la même fiche l'admet « sur consigne explicite du brief », mais sous le titre « au passage de fin de branche ».
- **Mesure** : `grep -o "Toute autre retouche.*" .claude/agents/docwriter.md` ; lecture des trois passages.
- **Scénario** : au gel de la revue `-3`, `docwriter` rend un signalement au lieu du commit. Ce geste touche aussi le texte (ancrage de l'entrée 2015/2013, mention de la base LEGI), et aucune relecture n'est nommée.
- **Correction proposée**
  - `docwriter.md:20`, avant « Toute autre retouche » : « ; **déplacement de `\dateconsultation` au gel d'une version ou avant la remise**, avec les entrées de `sec:biblio` qui s'y ancrent (E11), sur consigne du brief ».
  - `CLAUDE.md:156`, en fin d'exceptions : « ; au gel d'une version ou avant la remise, déplacement de `\dateconsultation` (E11) ».
  - `revue-de-version.md:126`, après « déplacée par `docwriter` » : « (exception de la règle 9 ; diff relu par `regulatory`) ».

**m-3. Le rang du numéro renvoie encore à la seule annotation du 24/12/2026.**
- **Emplacements** : `CLAUDE.md:55` et `docs/agents/revue-de-version.md:126`.
- **Constat** : l'annotation du 27/12 de l'ADR 0023 tranche en partie les cas (b) et (c), que celle du 24/12 donne « non tranchés ». Qui suit le renvoi reposerait au mainteneur une question déjà réglée.
- **Mesure** : `grep -n "0023 (annotation du 24" CLAUDE.md docs/agents/revue-de-version.md` rend 55 et 126.
- **Correction proposée** : « l'ADR 0023 (annotations du 24/12/2026 **et du 27/12/2026**) » aux deux endroits.

**m-4. Numéro d'issue inexact dans un commentaire du workflow.**
- **Emplacement** : `.claude/workflows/circuit-technique.js`, commentaire au-dessus d'`estPartielle()`.
- **Constat** : « un lot ou une liste de fichiers (#512) » ; #512 est l'issue de `--lot`, `--fichiers` vient de #561.
- **Mesure** : `tests/test_unitaires.R`, l. 39 et 55.
- **Correction proposée** : « un lot (#512) ou une liste de fichiers (#561) ».

## 1. Critères d'acceptation

| Issue | Critère | Tenu par | État |
|---|---|---|---|
| #696 | sans nouveau visa si md5 du moteur et lignes inchangés ; sinon tableau refait | skill, « Visa », « Portée » à « Sinon » ; `CLAUDE.md`, « Moment et portée du visa » | tenu |
| #696 | question posée après toutes les relectures | skill, « Moment » ; `CLAUDE.md` | tenu |
| #696 | test d'interface dépendant d'un message du moteur (O m-10, T m-7) | skill, point 4 (version intermédiaire) | tenu |
| #696 | ADR 0011 annoté | annotation du 27/12/2026 | tenu |
| #696, ajout | visas groupés, ADR 0007 et 0011 | skill, « Visas groupés » ; deux annotations | tenu (m-1) |
| #696, ajout | rang du numéro | ADR 0023, annotation du 27/12/2026 | tenu (m-3) |
| #704 | reprise sur question nouvelle = une consultation | `routage.md`, § 5.2 ; `CLAUDE.md` ; `CONTEXT.md` ; ADR 0013 | tenu |
| #704 | aucune consignation sur Fable | mêmes endroits, sauf `CONTEXT.md` | tenu |
| #698 | autre consultation, dans le contexte, jamais mécanique ; la PR le dit | `CLAUDE.md`, règle 9 ; fiches `actuary` (deux), `docwriter`, `regulatory` | tenu |
| #698 | ADR 0010 annoté ; second regard sur B5 | annotation du 27/12, limites dites ; `actuary-4b`, § 1.2 et § 4 | tenu |
| #699 | reprise bornée, revue sur son diff | `CLAUDE.md`, règle 9 ; ADR 0010, exception (c) | tenu |
| #699 | au-delà d'une reprise : arrêt et compte rendu | mêmes endroits | tenu |
| #700 | E11 et `docwriter` : « gel d'une version, remise » | `CONVENTIONS.md`, E11, « Quand » ; `docwriter.md:67` | tenu |
| #700 | incrément LEGI ; qui lit les sources inaccessibles | E11, « Code des assurances » et « Condition » | tenu |
| #700 | une ligne pour `\versiondoc` | `CONVENTIONS.md:148` ; `docwriter.md:67` | tenu |
| #700 | date déplacée au gel si la revue clôt la version | sans objet ici ; critère porté par #678 | le dire à la fermeture |
| #693 (Refs) | ligne « Sources » (art. 101, 104, 109 bis, 110) | `CLAUDE.md:14` | tenu ; la phrase du `.tex` reste en C3 |
| #705 (Refs) | O m-3, m-4, m-5, m-10, m-11, m-12 ; T m-7 | E11 et fiche ; `CONVENTIONS` § 4 ; ADR 0023 ; skill ; `routage` ; E11 et `CLAUDE.md` ; skill | sept sur sept écrits |
| #736 (Refs) | 8 m-6 | `095bfa9` | corrigé ; **case C1 à cocher avec ce SHA** (0 case cochée dans l'issue) |

## 2. Contradictions entre textes

- **Relevées** : m-1, m-2 et m-3.
- **Recherche des mentions périmées** : « JS2, JS3, S11 » n'est plus une règle en vigueur nulle part. Il ne reste que dans des textes d'historique (ADR, suivi, feuille de route).
- **ADR 0011, 23/12** : « le code qui entre est celui du tableau visé » est relu par l'annotation du 27/12. La borne « autre issue » de l'ADR 0007 est levée expressément.
- **E11 et avis de `regulatory`** : les six conditions sont celles du § 1.3 et de la décision E-27/12. La ligne « Sources » reprend son § 4 mot pour mot.
- **Volume** : `CLAUDE.md` passe à 200 lignes et 28 935 octets (27 312 sur `main`). C'est le volume visé par l'ADR 0017, sans marge ; les ajouts de m-2 et m-3 tiennent dans des lignes existantes.

## 3. Procédure de visa, exécutée

Clone jetable sous le répertoire temporaire, avec un dépôt nu local pour distant. Le tableau fictif lisait des constantes ajoutées au moteur du clone.

| Scénario | Résultat |
|---|---|
| Entrée de 901, points 3 et 4 | `cherry-pick -n`, les deux `git diff --quiet` et le contrôle final rendent 0, version intermédiaire du test d'interface comprise |
| Retouche d'`app.R` et d'un test après le visa | md5 du moteur égal au md5 visé, `diff` des lignes vide : pas de nouveau visa, comme annoncé |
| Entrée de 902 après cette retouche | première commande à 1, comme annoncé ; le `diff` ne montre que la retouche ; md5 du moteur visé |
| Point 6, tableaux relancés au moteur final | la ligne de 901 changée par 902 est portée à la même valeur par le tableau de 902 : admise ; tableau de 902 identique |
| Refus du tableau de 901, 902 déjà visée | branche `-2` recréée, 902 reportée par `cherry-pick` ; une ligne de 902 change, donc nouveau visa, comme annoncé ; entrée des deux issues à 0 |
| Issue de tête entrée, puis correction d'une suivante ; retouche en conflit | **m-1** |

**Limites** : ni CI ni refus HTTP 403 à la suppression d'une branche distante n'ont été reproduits.

## 4. `batteriesManquantes`

Fonctions extraites du fichier et exécutées sous Node, sur la branche et sur `main`. La syntaxe du fichier entier est valide.

| Rapport de vérification | `main` | Branche |
|---|---|---|
| trois batteries complètes ; variantes `LC_ALL=…`, `TU_PARALLELE=4`, `--parallele=4` | rien ne manque | rien ne manque |
| `--parallele --lot=2/3` seul | rien ne manque (**défaut**) | batterie unitaire manquante |
| `--fichiers=…` seul ; trois lots 1/3 à 3/3 | rien ne manque (**défaut**) | batterie unitaire manquante |
| un lot, puis la batterie complète | rien ne manque | rien ne manque |
| rapport vide | trois manquantes | trois manquantes |

Un lot et une batterie complète joints par `&&` dans une seule commande sont comptés manquants : le workflow s'arrête, l'erreur est du côté prudent.

## 5. Contrôles exécutés (`LC_ALL=C.UTF-8`)

| Contrôle | Résultat |
|---|---|
| `fiches_jumelles.sh --verifier` | conforme, code 0 |
| `concordance_doc_moteur.R --strict` | 0 écart, code 0 |
| `test_controle_doc_nd.R` | 338 assertions sur 338, code 0 |
| `R/`, `app.R`, `tests/`, `DESCRIPTION`, `.tex`, PDF, `.github/` | aucun fichier changé : batteries complètes non relancées |
| CI de `43a3342` (52133066784) | `success` ; « Mots-clés de fermeture » `success` ; « PDF invariant » ignoré (brouillon) |

## 6. Mots-clés, modèles, exactitude

- **Mots-clés de fermeture** : aucun suivi d'un numéro dans les 20 messages de commit ni dans les lignes ajoutées. Cinq lignes dédiées dans le corps de la PR, une par issue.
- **Identifiants de modèle** : aucun dans les lignes ajoutées ; « Claude Opus 5.6 » n'apparaît que dans le pied `Co-Authored-By`. Auteur unique : `Claude <noreply@anthropic.com>`.
- **PR #688, par l'API** : ouverture, sortie du brouillon, fusion et suppression de la branche exactes à la seconde ; 68 commits, 131 fichiers, +13 532 / −57 ; tête `9772835`, fusion `4c5423d` ; deux CI `success`, la seconde terminée à 08:43:39.
- **Issues** : 54 ouvertes ; #703 fermée à 08:34:27 UTC.
- **Autres** :
  - commentaire 8104116503, étape 5 : exact ;
  - les quatre commentaires de veille cités par `regulatory` existent et citent LEGI ;
  - chiffres de B5 (182, 148, 117, 34) et trois reprises de Fable conformes aux rapports sources ;
  - SHA cités dans l'ADR 0023 et la feuille de route : présents.

## Questions renvoyées à `actuary`

Aucune. Ni `detail` ni `reference` du registre des tests n'est touché.

## Hors périmètre

Aucun constat (ADR 0018 : aucun critère).

## Reste à faire par la session

1. Corriger m-1 à m-4, puis faire relire ce seul diff.
2. Régénérer les fiches jumelles si une fiche de base dédoublée change (`docwriter` ne l'est pas).
3. Sonde des fiches modifiées.
4. Cocher la case C1 de #736 (`095bfa9`) et noter les sept mineurs de #705 avec leurs SHA.
5. Ajouter ce rapport à l'index de `docs/revues/20261227-c1-regles-de-travail/README.md`.

**Non vérifié** : la réalité de la sonde des fiches et des escalades notées dans la PR (journal non lu) ; le contenu des pages de la DILA et de l'Office des publications cité par `regulatory`.

**Écritures** : rien dans l'arbre ni l'historique du dépôt ; un `git fetch origin` a mis à jour les références distantes locales. `git status` est vide.
