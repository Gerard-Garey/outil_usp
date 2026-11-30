---
status: accepted
date: 2026-11-29
---

# La déclaration d'activité soumise à un système de péréquation est exigée en XIV-1 seulement ; la réponse « soumise » fait refuser le calcul comme hors du domaine ; la règle s'ajoute à `engine_valider_declarations()`

> *Rédigé par l'agent architect (IA), le 29/11/2026, sur la branche de travail `claude/creneau-a5` à `d24dcd8` (PR brouillon #638), étape 2 de la fiche « Créneau d'absorption A5 » de `docs/feuille-de-route.md`. **Statut : accepté pour le fond** par décision du mainteneur du 29/11/2026, sur l'avis d'`actuary` (lecture (a″) ; commentaire 7262432866 de #634). **La forme ci-dessous (nom de l'argument, libellé, champ de `$metadata`, table de données, affichage) est proposée par `architect` et attend la confirmation du mainteneur** (rubrique « Points à confirmer »). Les numéros de ligne de `R/engine.R` sont ceux de `d24dcd8` (md5 `16432601f4a6fb292e46e77f1de9e691`, identique à `46d4972`).*

## Contexte

**Le règlement.** L'article 149 du règlement délégué (UE) 2015/35 (JOUE L 12 du 17.1.2015, p. 94-96 ; consolidé du 14.11.2024, ▼B ; non modifié par 2026/269) traite des activités soumises à un système de péréquation des risques en matière de santé (art. 109 bis, § 4, de la directive 2009/138/CE) :

- § 3 et § 4 : quand l'acte d'exécution définit un écart-type, les entreprises l'utilisent « en lieu et place » de celui de l'annexe XIV pour le risque de primes (§ 3) et de réserve (§ 4) ; activité soumise en partie : moyenne pondérée par les volumes (σ′, formules lues en rendu graphique par `regulatory`). Le second alinéa du § 4 écrit « primes » là où la formule et ses définitions portent sur la réserve (anomalie rédactionnelle, JOUE p. 96 comme au consolidé) ;
- § 5 : ces écarts-types peuvent être remplacés par des paramètres propres « conformément à l'article 104, paragraphe 7 » de la directive. Ni l'art. 218, ni l'art. 220, ni l'annexe XVII (A(2) : le segment s est un segment des annexes II ou XIV, sans sous-périmètre) n'attribuent de méthode à ce paramètre.

Le **règlement d'exécution (UE) 2015/2013** de la Commission du 11 novembre 2015 (JO L 295 du 12.11.2015, p. 9 ; en vigueur depuis le 2.12.2015, aucune modification ni abrogation relevée au 29/11/2026) désigne **un seul système**, néerlandais (Zorgverzekeringswet, *basisverzekering*), pour « l'assurance frais médicaux et la réassurance proportionnelle y afférente », c'est-à-dire le **segment 1 de l'annexe XIV** et lui seul : **2,7 %** (primes) et **5 %** (réserve). Aucun système français n'est désigné. Qu'une entreprise contrôlée par l'ACPR exerce cette assurance est **non vérifié** (sources néerlandaises refusées par le réseau de la session).

Sources : `docs/revues/20261129-a5-pl-634/regulatory-lecture-634.md` (`a9eaebc`, lecture de `regulatory` en `high`, avec la correction C-1 bis : l'art. 149 § 5 omis par sa revue de S11) et `actuary-avis-634.md` (`d24dcd8`, `actuary-approfondi`).

**Ce que fait l'outil** (*vérifié* à `d24dcd8`). `usp_parametre_standard()` (l. 1026-1112) prend toujours σ de l'annexe XIV ; `engine_valider_declarations()` (l. 802-987) n'a aucune déclaration de péréquation ; `engine_derogations()` compare un σ saisi à la valeur de l'annexe. Un utilisateur de XIV-1 qui fournit des données d'une activité soumise obtient donc, sans message, un σ_USP mêlé à 5 % (5,7 % en réserve) au lieu du collectif atténué par le système (avis d'`actuary`, § 1.2), et un σ saisi à 2,7 % est restitué « non conforme » à 5 %. L'écart va dans le sens prudent (Δ = (1 − c)(σ_annexe − σ_HRES) ≥ 0 ; +0,00437 en primes, +0,00133 en réserve à T = 8, mesuré), mais le principe du mélange que l'outil s'est donné (`.tex`, `sec:segments` : le terme standard est le paramètre que σ_USP remplace dans le même SCR) n'est pas tenu.

**Ce qui est décidé (mainteneur, 29/11/2026, sur l'avis d'`actuary`).** Lecture **(a″)** : une déclaration exigée en XIV-1, sans valeur par défaut ; la réponse « activité soumise à un système de péréquation » fait refuser le calcul comme hors du domaine, sur le modèle de la couverture pour développements défavorables qualifiante sous 2026/269 (D-S3-4), σ standard saisi compris, avec un message citant l'art. 149(3)-(5) et le règlement d'exécution (UE) 2015/2013. Gravité et urgence de #634 inchangées (ADR 0018 : mineur, critère E4 ; créneau d'absorption). Traitement à l'étape 2 d'A5 en circuit 2 allégé.

**Le problème de forme.** L'ADR 0019 a donné un siège unique aux déclarations qui conditionnent le paramètre standard : `engine_valider_declarations()`, appelée une fois par `run_engine()`, rappelée par `usp_parametre_standard()` et relue par `.engine_trace_sigma()` ; l'application lui demande les motifs sans connaître la règle. La nouvelle déclaration a exactement ce profil (elle ne dépend pas des données, elle refuse sans erreur R, elle vaut pour les trois méthodes). La question est de l'y loger sans recopier la règle « XIV-1 » ailleurs.

## Décision

### 1. Une quatrième déclaration, `activite_perequation`, ajoutée en fin de signature

| Argument | Type reçu | Absence | Sens |
|---|---|---|---|
| `activite_perequation` | logique scalaire non `NA`, sans attribut | `NULL` : non déclarée ; **refus** là où la déclaration est exigée | l'activité du segment, dont les données sont fournies, est-elle soumise, **en tout ou en partie**, à un système de péréquation des risques en matière de santé désigné par l'acte d'exécution de l'art. 109 bis, § 4, de la directive (art. 149, § 3 à 5) ? |

- Ajoutée en dernier à `run_engine()`, à `usp_parametre_standard()` et à `engine_valider_declarations()`, après `cdd_qualifiante` : aucun appel positionnel existant n'est déplacé.
- Même forme et même contrôle que `reassurance_np` et `cdd_qualifiante` : `lire_declaration()` (l. 873-882) s'applique telle quelle ; une valeur non recevable (`NA`, chaîne, vecteur, nombre) est refusée sans conversion.
- **« En tout ou en partie »** est une précision de forme de la décision : une activité soumise en partie a pour paramètre standard σ′ (art. 149, § 3 et § 4, second alinéa), qui n'est pas non plus la valeur de l'annexe ; la refuser évite de prendre position sur le périmètre des données (sous-question b2 de `regulatory`) et sur les parts de volumes (b1), que (a″) écarte. *Point à confirmer (P-1).*
- Libellé proposé (moteur et application, au modèle de D-S3-3) : « activité du segment 1 de l'annexe XIV (frais médicaux) soumise, en tout ou en partie, à un système de péréquation des risques en matière de santé désigné par le règlement d'exécution (UE) 2015/2013 (à ce jour, le seul système désigné est celui des Pays-Bas, Zorgverzekeringswet) ». *Point à confirmer (P-2).*

### 2. Une table de données réglementaires, `SYSTEMES_PEREQUATION`, en tête de `R/engine.R`

À côté de `TEXTES_APPLICABLES`, une ligne par système désigné, avec sa source en commentaire :

| `annexe` | `segment` | `systeme` | `acte` | `applicable_du` |
|---|---|---|---|---|
| `"XIV"` | `1L` | `"Pays-Bas, Zorgverzekeringswet (basisverzekering)"` | `"reglement d'execution (UE) 2015/2013"` | `"2015-12-02"` |

Source en commentaire : règlement d'exécution (UE) 2015/2013, considérant 2 et articles 1er et 2 (JO L 295 du 12.11.2015, p. 9) ; art. 149, § 3 à 5, du règlement délégué (UE) 2015/35.

- **Aucune colonne numérique.** Les écarts-types de l'acte (2,7 % et 5 %) ne sont pas employés par la lecture (a″) ; une colonne de valeurs inutilisées inviterait à les appliquer (lecture (b), écartée). Ils figurent dans le **message** de refus et dans le commentaire de la table, comme texte.
- `engine_valider_declarations()` est seule à lire la table, comme pour `TEXTES_APPLICABLES` ; « la déclaration est exigée » se lit sur la table (couple annexe, segment), **non sur un numéro de segment écrit en dur** dans la règle (même principe que `np_standard` ≠ 1, ADR 0019, point 3).
- **La règle ne dépend pas de la date de référence.** L'acte s'applique depuis le 2.12.2015, avant la borne du domaine (1.1.2020, `TEXTES_APPLICABLES`) : sur tout le domaine, une seule valeur. La colonne `applicable_du` est gardée pour la traçabilité, et un test unitaire vérifie qu'elle est antérieure ou égale à la première date de `TEXTES_APPLICABLES` (une ligne ajoutée plus tard qui la dépasserait ferait échouer ce test, et la règle devrait alors devenir datée).

Test de suppression. Sans la table, la règle s'écrit « `annexe == "XIV" && segment == 1` » dans `engine_valider_declarations()`, et la source n'a pas de lieu de données : un acte d'exécution futur (un second système désigné) demanderait de retrouver la condition dans le code. Avec elle, il ajoute une ligne. Le gain est petit mais il suit l'usage du fichier (données réglementaires sourcées en tête, ADR 0019, point 2). *Point à confirmer (P-3) ; à défaut, constante en tête de la fonction, avec la même source.*

### 3. La règle, dans `engine_valider_declarations()`

| Cas | Règle |
|---|---|
| segment désigné et présent dans `SYSTEMES_PEREQUATION` (XIV-1 aujourd'hui), les trois méthodes, les deux textes applicables, données brutes ou nettes, σ standard saisi ou non | `activite_perequation` **exigée** ; absente : **refus** (déclaration exigée) ; `TRUE` : **refus**, hors du domaine ; `FALSE` : règle inchangée (annexe XIV) |
| autre segment (annexe II, XIV-2 à XIV-4) | déclaration **consignée sans effet** (`TRUE`, `FALSE` ou `NA` si non déclarée), sans erreur d'usage (Q-S3-4 (a)) |
| aucun segment désigné (σ standard saisi seul) | consignée sans effet (précédent de `reassurance_np`, ADR 0019, point 3) ; voir « Limites » |

- Valeur rendue : deux éléments de plus, `activite_perequation` (valeur déclarée, `NA` si non déclarée ou mal formée) et `perequation_requise` (logique) ; les éléments existants gardent leur nom, leur ordre et leur valeur.
- Le refus est indépendant de la date : une date absente et une déclaration absente en XIV-1 donnent deux motifs, rendus ensemble.
- **Message de refus** proposé (chaîne du moteur, sans accents comme les messages existants) : « Activite soumise a un systeme de perequation declaree (activite_perequation = TRUE) : calcul hors du domaine de l'outil pour le segment 1 de l'annexe XIV. Pour ces activites, l'ecart type de l'annexe XIV est remplace par celui de l'acte d'execution (art. 149, paragraphes 3 et 4, du reglement delegue (UE) 2015/35 ; reglement d'execution (UE) 2015/2013 : 2,7 % pour le risque de primes, 5 % pour le risque de reserve, systeme des Pays-Bas), et ses parametres propres relevent de l'art. 149, paragraphe 5, auquel ni l'art. 220 ni l'annexe XVII n'attribuent de methode ; la methode n'est pas calculee, sigma standard saisi compris. » Message d'absence, au modèle de celui de `cdd_qualifiante` (l. 959-967) : déclaration exigée pour le segment 1 de l'annexe XIV, TRUE ou FALSE, sans valeur par défaut.

### 4. Refus de domaine : `ok = FALSE`, motifs dans `validation`, sans erreur R

Inchangé par rapport à l'ADR 0019, point 4 : `run_engine()` appelle `engine_valider_declarations()` une fois ; les motifs vont en tête de `validation$erreurs` ; un résultat refusé garde `metadata = list(horodatage, methode)`. `usp_parametre_standard()` arrête par `stop()` en appel direct, comme aujourd'hui. Les signatures d'`engine_valider_donnees()`, d'`engine_valider_serie_retenue()`, de `mw_valider_triangle()` et `.engine_verifier_usage()` ne changent pas. La branche Merz-Wüthrich (`reserve2`) est couverte sans code propre : elle reçoit les déclarations de `run_engine()` et obtient σ(res,s) par `usp_parametre_standard()` (ADR 0019, point 6, réalisé).

### 5. `res$metadata` gagne un champ, non numérique

| Champ | Type | Valeurs |
|---|---|---|
| `activite_perequation` | logique | `FALSE` ; `NA` (non déclarée, admise là où elle n'est pas exigée) ; `TRUE` (là où elle est sans effet seulement) |

- Dans les deux branches, pour les trois méthodes, placé **après `cdd_qualifiante`** et avant les champs d'exécution (`horodatage`, `duree_sec`, `version_R`).
- `perequation_requise` n'est pas stocké (se déduit, comme `np_requise` et `cdd_requise`).
- `.engine_trace_sigma()` relit le champ et le transmet à `usp_parametre_standard()` (`NA` relu comme « non déclarée ») ; un objet qui ne porte pas le champ (produit avant ce changement) est **refusé plutôt que deviné**, comme depuis #55, #93 et S3. `engine_derogations()` suit sans changement propre : un résultat en XIV-1 déclaré soumis n'existe pas (refus), et la restitution « non conforme » d'un σ saisi à 2,7 % disparaît avec lui.
- `engine_parametre_standard()` gagne une ligne « Activité soumise à un système de péréquation (art. 149) », valeur et effet (« non soumise », « sans effet hors du segment 1 de l'annexe XIV », « non déclarée »), insérée **après la première ligne et avant les trois dernières**, lues par position (ADR 0019, point 5).

### 6. L'application collecte et transmet ; elle ne connaît pas la règle

- Un choix sans présélection (Oui / Non), au libellé du point 1.
- **Affichage** : la question est montrée quand le moteur dit qu'elle est exigée, c'est-à-dire quand `engine_valider_declarations(…)$perequation_requise` vaut `TRUE` pour la méthode, le segment et l'annexe saisis ; masquée, elle est transmise `NULL`. C'est une **précision** de l'ADR 0019, point 7 (« l'affichage conditionnel ne dépend que de la méthode, jamais de la date ni du segment »), **non une contradiction** : la raison de ce point était que l'application ne porte pas la règle ; ici elle ne la porte toujours pas, elle interroge le moteur. Poser la question à tous les utilisateurs de tous les segments, pour un système qui ne concerne que XIV-1, serait du bruit. *Point à confirmer (P-4) ; repli : question montrée pour toute méthode, réponse transmise, consignée sans effet hors XIV-1.*
- Les motifs affichés avant le clic restent ceux d'`engine_valider_declarations()`. La ligne nouvelle d'`engine_parametre_standard()` s'affiche sans code nouveau (onglet Calibration, section 4 du rapport figé).

### 7. Compatibilité et références

- **Appels existants.** Aucune compatibilité ascendante pour XIV-1 : un appel sans la déclaration y rend `ok = FALSE`, voulu (sans valeur par défaut). Hors XIV-1, aucun appel ne change. Repérage (*hypothèse*, `grep` sur `tests/`, appels construits non comptés) : 8 lignes avec `annexe = "XIV"` dans 4 fichiers, dont 2 explicitement en segment 1 ; les boucles sur les seize segments sont à recenser par `coder-approfondi`, qui ajoute `activite_perequation = FALSE` là où XIV-1 est calculé.
- **Références.** Les sept cas de référence sont en annexe II (*vérifié* par `actuary`, `$metadata`) : aucune valeur ne change. Mais le champ ajouté modifie la **structure** des sept `.rds` (C-8 de `regulatory` ; précédent `73fd059`, six `.rds` touchés par l'ajout des champs de S3) : la mention « références identiques attendues » de la fiche A5 est corrigée en ce sens. Recommandation : **patch non numérique** par `tests/patcher_reference.R` (ADR 0006, premier amendement ; le patcheur pose des booléens et des `NA`), sept feuilles `NA`, dans le commit `moteur:` qui pose le champ, comme Q-S3-2 (a) ; à défaut, régénération par la CI (`references.yml`, ADR 0011) ; **jamais en local**. *Point à confirmer (P-5).*

## Options écartées

- **(a′) portée seule** (phrase de portée au `.tex`, aucun code). Un utilisateur de XIV-1 qui fournit des données d'activité soumise obtiendrait sans message un σ_USP mêlé au mauvais collectif, et la restitution « valeur réglementaire 0,05, non conforme » d'un σ saisi à 2,7 % prêterait au règlement une valeur que l'art. 149(3) remplace (avis d'`actuary`, § 1.2 et § 1.6). Elle ne reste que comme minimum de repli si le moteur n'avait pas pu être touché dans A5.
- **(b) minimale** (valeur de l'acte substituée pour des données déclarées « activités soumises seulement », refus des données mêlées) et **(b) complète** (σ′ pondéré par deux parts de volumes). Toutes deux ouvrent un **chemin non prudent par une déclaration invérifiable** (« soumise » déclarée à tort abaisse σ_USP de (1 − c) × 0,023 en primes ; précédent de la réassurance non proportionnelle, ADR 0019), et demandent un **pont d'interprétation** (méthode de l'annexe XVII appliquée à un sous-périmètre que A(2) ne connaît pas ; art. 220 muet sur l'art. 149(5)), pour une population non établie. (b) complète ajoute l'hétérogénéité des données mêlées et l'incohérence d'un collectif linéaire face à un estimateur diversifié (avis d'`actuary`, § 2.1).
- **Déclaration facultative** (absence lue comme « non soumise »). La protection ne vaut que si la question est posée (avis d'`actuary`, § 1.6) ; c'est la valeur par défaut que D-S3-5 et D-S3-6 refusent pour les déclarations qui agissent.
- **Déclaration exigée partout** (tous segments). Une question sans objet pour quinze segments sur seize ; aucune protection de plus.
- **Colonne de valeurs (2,7 %, 5 %) dans la table.** Données sans emploi sous (a″), qui préparent une lecture écartée (point 2).
- **Règle datée** (déclaration exigée à partir du 2.12.2015). Sans effet sur le domaine (borne au 1.1.2020) ; le test d'antériorité (point 2) suffit et garde la règle simple.
- **Porter la déclaration par les contrôles de données.** Écarté par l'ADR 0019 pour les mêmes raisons (signatures, 153 appels de tests, contrôle indépendant des données).
- **Une erreur d'usage (`stop()`) dans `run_engine()`.** Refus de domaine motivé, comme la CDD qualifiante.

## Conséquences

- **Contrats partagés modifiés** (`docs/agents/routage.md`, § 4.2) : interface de `run_engine()`, d'`usp_parametre_standard()` et d'`engine_valider_declarations()` (un argument, deux éléments de valeur) ; objet `usp_engine` (`res$metadata`, un champ) ; données réglementaires en tête d'`engine.R` (table `SYSTEMES_PEREQUATION`). D'où `coder-approfondi` d'office (`high`, circuit 2).
- **Circuit 2 allégé** (décision du 29/11) : `coder-approfondi` (`high`) → `audit` (léger, sur le diff) → `app-review` (interface touchée) → contrôle de conformité de `regulatory` → `docwriter` (`high`, étape 4). Commits : `moteur:` (règle, table, champ, trace, ligne d'`engine_parametre_standard()`, patch des références) ; `tests:` ; `app:` (choix, affichage) ; `docs:` au passage de `docwriter`.
- **Résultats.** Aucun σ_USP, aucune p-value, aucun verdict ne change pour une entrée hors XIV-1, ni pour XIV-1 déclarée non soumise (`identical()` attendu contre l'état antérieur). XIV-1 déclarée soumise : **refus** au lieu d'un σ_USP ; XIV-1 sans déclaration : refus. Pas de tableau avant / après numérique à viser ; le changement de comportement (refus nouveaux) est restitué par les tests. Les sept cas de référence : valeurs inchangées, structure changée (point 7).
- **Le moteur refuse désormais** tout calcul en XIV-1 sans la déclaration, et tout calcul en XIV-1 déclarée soumise, σ standard saisi compris.
- **Documents à aligner** (`docwriter`, étape 4) : `.tex`, `sec:segments` (règle et message, encadré « Portée » : activités soumises hors du domaine, et valeur réglementaire et conformité restituées qui ne valent pas pour elles), encadré des anomalies (art. 149, § 4, second alinéa : « primes » pour « réserve »), description de `res$metadata` et de la valeur d'`engine_valider_declarations()`, exemple d'appel, index des fonctions ; en-tête « LIMITE DE PERIMETRE » d'`engine.R` (commentaire, par `coder-approfondi`) ; README, « Usage sans Shiny » si un exemple est en XIV-1 (*non vérifié*) ; `CONTEXT.md` : entrée « Activité soumise à un système de péréquation » à ajouter par `architect` une fois la forme confirmée.
- **Limite connue.** Le moteur ne vérifie pas la déclaration : exigence de données non vérifiable, présentée comme telle au `.tex`. Une réponse « non soumise » faite à tort laisse l'écart actuel, prudent.
- **Limite connue.** Sans segment désigné (σ standard saisi seul), la déclaration est sans objet : un utilisateur qui saisit 2,7 % sans segment obtient un σ_USP mêlé à cette valeur, comme pour toute saisie libre (dérogation déclarée, `sigma_standard_saisi`). *Point à confirmer (P-6).*
- **ADR antérieurs.** ADR 0019 : étendu (quatrième déclaration au même siège) et précisé sur l'affichage (point 6), non contredit. ADR 0018 : gravité et urgence de #634 inchangées. ADR 0006 et 0011 : appliqués (point 7). ADR 0016 : inchangé.

## Critères d'acceptation (pour `coder-approfondi` et `audit`)

1. **Garde contre la comparaison vide (Q-79-5)** : le test qui énumère la règle parcourt les trois méthodes × les seize segments de `SEGMENTS`, vérifie que l'ensemble énuméré est non vide (longueur > 0) et que `perequation_requise` vaut `TRUE` pour XIV-1 seul ; la table `SYSTEMES_PEREQUATION` est non `NULL` et de longueur > 0.
2. **Cas négatifs exécutés** : XIV-1 avec `activite_perequation = TRUE` → `ok = FALSE`, aucun σ_USP, message contenant « 149 » et « 2015/2013 », pour `premium`, `reserve1` et `reserve2`, et avec un σ standard saisi ; XIV-1 sans déclaration → refus ; `NA`, `"oui"`, `c(TRUE, FALSE)` → refus de forme.
3. **Identité** : II-1 et XIV-2 avec `activite_perequation = TRUE` → résultat `identical()` à l'appel sans la déclaration, hors `$metadata$activite_perequation` et champs d'exécution ; XIV-1 avec `FALSE` → σ_USP `identical()` à l'état antérieur.
4. **Trace** : `.engine_trace_sigma()` refuse un objet sans le champ ; `engine_parametre_standard()` garde sa première ligne et ses trois dernières.
5. **Table** : `applicable_du` de chaque ligne ≤ première date de `TEXTES_APPLICABLES`.
6. **Références** : sept `.rds`, aucune valeur numérique changée (`comparer_objets()`), patch non numérique tracé ; batteries vertes sous `LC_ALL=C.UTF-8`.
7. **Application** (`app-review`) : choix sans présélection, montré en XIV-1 seul selon le moteur, transmis `NULL` masqué ; refus affiché avec le motif.

## Points à confirmer (mainteneur)

- **P-1** : « en tout ou en partie » dans la déclaration (recommandé) ou « entièrement soumise » seulement.
- **P-2** : nom `activite_perequation` et libellé du point 1.
- **P-3** : table `SYSTEMES_PEREQUATION` (recommandé) ou constante dans la fonction.
- **P-4** : affichage piloté par `perequation_requise` (recommandé) ou question montrée pour tous les segments.
- **P-5** : patch non numérique des sept références (recommandé) ou régénération par la CI.
- **P-6** : absence de déclaration sans segment désigné acceptée comme limite documentée (recommandé), ou refus de toute saisie libre de σ en annexe XIV sans segment.

*[29/11/2026 : **forme confirmée** par le mainteneur, P-1 à P-6 toutes conformes à la recommandation : « en tout ou en partie » ; nom `activite_perequation` et libellé du point 1 ; table `SYSTEMES_PEREQUATION` ; affichage piloté par `perequation_requise` ; patch non numérique des sept références dans le commit `moteur:` ; limite P-6 documentée. L'ADR est accepté pour le fond et pour la forme.]*

## Renvois

- Issue #634 (commentaire 7262432866) ; PR #638 ; fiche « Créneau d'absorption A5 » de `docs/feuille-de-route.md` (préalable PL, étape 2) ; ligne E-29/11 (PL, P3, PA-2) du § 4.
- `docs/revues/20261129-a5-pl-634/` : `regulatory-lecture-634.md` (C-1 bis, C-7, C-8), `actuary-avis-634.md`.
- ADR 0019 (déclarations, siège unique) ; ADR 0018 (tri) ; ADR 0006 et 0011 (références).
- `CONTEXT.md` : « Couverture pour développements défavorables (CDD) qualifiante », « Réassurance non proportionnelle en place », « Dérogation (σ standard ou barème saisis) ».
- #504 (S3, déclarations), #55 (M13), #93 (barème saisi), #489 (arguments sans effet).
