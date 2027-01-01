---
status: accepted
date: 2026-12-25
---

# En XIV-1, une activité déclarée entièrement soumise à un système de péréquation est calculée avec l'écart-type de l'acte d'exécution comme paramètre standard ; la déclaration `activite_perequation` admet deux valeurs de plus ; l'activité soumise en partie reste refusée

> *Rédigé par l'agent architect (IA), fiche `architect-approfondi`, Fable d'office pour un ADR d'architecture (`docs/agents/routage.md`, § 3 et § 4.1, point 3 ; compteur de B6 : 1 sur 3), le 25/12/2026, sur la branche de travail `claude/perequation` (PR brouillon #684 ; code lu à `e6381bc`, tête `06dc05a` en fin de rédaction, `R/engine.R` inchangé entre les deux), arrêt 2 de la fiche B6 du plan de correction de la version 4.0.0. **Statut : accepté.** Le fond (CV-10, 23/12/2026) et la forme de la déclaration (Q1 à Q5, 25/12/2026) sont **décidés par le mainteneur**, exprès et en séance, et ne sont pas rediscutés ici. Le détail du contrat (éléments rendus, table, trace, tests) est fixé par `architect` dans le cadre de ces décisions, sur la spécification d'`actuary` ; six points s'en écartent ou en comblent un trou : ils sont nommés à la rubrique « Écarts et trous de la spécification ». **`actuary` les a relus le 25/12/2026 : accord, avec des corrections**, reportées dans le texte et listées à la rubrique « Corrections du 25/12/2026, après la relecture d'`actuary` ». **Aucun visa n'est donné sur les σ_USP de #670** : il reste à donner (arrêt 3), sur `claude/regeneration-670`, avant tout commit de code sur la branche de travail. Les numéros de ligne de `R/engine.R` sont ceux de `e6381bc` (md5 `4288b3a7f715fc987db962dce2af1cdb`, identique à `1740d01`).*
>
> *[25/12/2026 : **visa accordé** par le mainteneur sur les σ_USP de #670, S-6 tranchée, code reporté sur la branche de travail (`4a5ffa7`, `b54e505`) : voir « État au 25/12/2026 » en fin d'ADR. Les numéros de ligne ci-dessus sont ceux du moteur d'avant #670.]*

## Contexte

**Ce que l'ADR 0022 avait décidé.** Lecture (a″), 29/11/2026 : en XIV-1, la déclaration `activite_perequation` est exigée, et la réponse `TRUE` (« soumise, en tout ou en partie ») fait refuser le calcul comme hors du domaine. Le motif écrit était que l'article 149, paragraphe 5, renvoie à des paramètres propres auxquels les articles 218 et 220 et l'annexe XVII ne donneraient pas de méthode : `regulatory` y voit, le 25/12/2026, une interprétation présentée comme le texte (matrice, § 8), à corriger partout où elle est écrite.

**Ce que la revue de version 4.0.0 a renversé (CV-10, 23/12/2026).** Le mainteneur décide, **contre l'avis de `regulatory` et la recommandation de la session**, que l'outil calcule σ_USP pour une activité **entièrement** soumise, avec l'écart-type de l'acte d'exécution dans le mélange, et refuse les autres cas (`docs/feuille-de-route.md`, § 4, E-23/12 (CV-10) ; #670).

**Ce que dit le texte, et ce qu'il ne dit pas** (lecture de `regulatory` du 25/12/2026, `docs/revues/20261225-b6-perequation/regulatory-1-lecture-670.md`) :

| N° | Énoncé | Nature |
|---|---|---|
| E1 | Dans la formule standard, l'écart-type de l'acte s'emploie « en lieu et place » de celui de l'annexe XIV | **texte** : art. 149, § 3 et § 4, premier alinéa ; règlement d'exécution (UE) 2015/2013, article 1er |
| E2 | L'écart-type que remplace le paramètre propre est celui « des activités soumises » | **texte** : art. 149, § 5 |
| E3 | Ce remplacement suit l'art. 104, § 7, de la directive, donc des « méthodes standardisées » | **texte** |
| E4 | Ces méthodes sont celles de l'annexe XVII, le paramètre étant le c) i), c) ii) ou c) iv) de l'art. 218 | **interprétation** (rattachement) : les articles 218 et 220 et l'annexe XVII ne citent pas l'article 149 |
| E5 | Le terme standard du mélange vaut alors 2,7 % ou 5 % | conséquence de E1, E2 et E4 : une fois E4 admis, B(4)(e) dit « le paramètre standard à remplacer » |
| E6 | Activité entièrement soumise : le segment et l'activité soumise coïncident | **texte** : art. 149, § 3 et § 4, premier alinéa, avec A(2) ; σ′ = σ de l'acte quand le volume non soumis est nul (algèbre) |
| E7 | Les données incluent les effets du système de péréquation | **interprétation** (cohérence), point D-3 |
| E8 | Les bornes de l'art. 149, § 2, s'appliqueraient à σ_USP | **non** : elles visent l'écart-type de l'acte |

- L'article 149, paragraphe 5, **permet** de remplacer ces écarts-types par des paramètres propres, et l'autorité de contrôle **peut l'exiger** (seconde phrase, avec l'art. 110 de la directive). Cette seconde phrase ne change aucun nombre ; elle interdit d'écrire que ces paramètres propres ne sont pas prévus.
- **Lecture retenue par l'outil** : pour une activité entièrement soumise, la méthode de l'annexe XVII s'applique au segment 1 de l'annexe XIV, avec l'écart-type de l'acte d'exécution comme paramètre standard à remplacer.
- **Lecture adverse (D-5)** : le silence des articles 218 et 220 et de l'annexe XVII sur l'article 149 laisse ce paramètre sans méthode, d'où le refus. Elle est **écartée par décision** du mainteneur (CV-10) ; **le texte ne la dément pas**. Le dossier doit le dire ainsi. *[31/12/2026 : exact pour le règlement délégué ; deux autres textes l'éclairent, voir l'annotation du 31 décembre 2026 (bis) en fin d'ADR.]*
- Deux formulations antérieures de `regulatory` sont corrigées par lui le 25/12 et ne doivent pas être reprises : celle de RP-1, reprise dans CV-10, qui présentait la chaîne comme se lisant sans interprétation (c'est vrai du périmètre, E6, non du rattachement, E4) ; celle de RP-2, qui donnait pour vérifiée l'inclusion d'un réassureur en quote-part (seule la mention de la réassurance proportionnelle par l'acte l'est, point D-4).
- Les valeurs viennent de l'**article 1er, points a) et b), du règlement d'exécution (UE) 2015/2013** (JO L 295 du 12.11.2015, p. 9), non de l'article 149, qui organise la substitution. L'acte vise « l'assurance frais médicaux et la réassurance proportionnelle y afférente soumises au système de péréquation des risques en matière de santé aux Pays-Bas », et s'adresse aux « entreprises d'assurance et de réassurance » ; l'article 149, § 3 et § 4, ne nomme que les entreprises d'assurance : les deux textes se citent ensemble.
- Ce que CV-10 retient **n'est pas** l'option « (b) minimale » de l'ADR 0022 telle qu'elle y est écrite : celle-ci appliquait la méthode à un sous-périmètre de données (« activités soumises seulement ») que A(2) ne connaît pas. Ici, l'objet est l'activité de l'entreprise dans le segment entier.

**Ce que fait l'outil** (*vérifié* à `e6381bc` par exécution, B = 99, jeux de test à T = 8).
- En XIV-1, `FALSE` rend σ_USP avec l'annexe XIV ; `TRUE` et l'absence sont refusés. Une chaîne (`"entierement"`, `"en_partie"`) est aujourd'hui un refus de forme **dans tout segment** (mesuré en II-1, XIV-1 et XIV-2).
- `SYSTEMES_PEREQUATION` (l. 251) n'a aucune colonne numérique ; `lire_declaration()` (l. 958) n'admet qu'un logique ; `.engine_trace_sigma()` (l. 19519) relit le champ par `declaree()`, qui refuse tout ce qui n'est pas logique ; `engine_parametre_standard()` (l. 19673-19674) écrit `if (ps$activite_perequation)`.
- `usp_bareme_segment(1, "XIV")` rend `"court"` ; le facteur NP vaut 1 en XIV-1 sous les deux textes.
- Un seul lecteur du champ `metadata$activite_perequation` dans `R/` : `.engine_trace_sigma()`. Ni `app.R` ni `R/display_helpers.R` ne le lisent.

**Écarts attendus** (*mesurés* à `e6381bc`, en saisissant la valeur de l'acte comme σ standard avec `activite_perequation = FALSE`, aux deux dates) :

| Méthode (T = 8, c = 0,81) | annexe XIV | valeur de l'acte | écart |
|---|---|---|---|
| primes, brutes et nettes | 0,1062228021 | 0,1018528021 | −0,00437 = −0,19 × 0,023 |
| réserve n° 1 | 0,1075528021 | 0,1062228021 | −0,00133 = −0,19 × 0,007 |
| réserve n° 2 | 0,0285078536 | 0,0271778536 | −0,00133 |

Ces écarts se comparent au calcul fait avec l'annexe XIV, **non à la version 4.0.0, qui refusait** : le changement de résultat de #670 est « refus → σ_USP ».

**Le problème de forme.** La déclaration à deux valeurs doit en distinguer trois (non soumise, entièrement soumise, soumise en partie) sans rendre invalide un appel ou un objet valable sous 4.0.0 : c'est la condition mise au numéro 4.1.0 (E-23/12 (plan, 1) ; ADR 0023, annotation du 24/12/2026, point 4).

## Décision

### 1. Décisions du mainteneur (rappel, non rediscutées)

| Repère | Décision | Date |
|---|---|---|
| CV-10 | σ_USP calculé pour une activité entièrement soumise ; autres cas refusés | 23/12/2026 |
| Q1 | option A : `activite_perequation` admet `"entierement"` et `"en_partie"` ; `FALSE` inchangé ; `TRUE` refusé en XIV-1, avec la demande de préciser | 25/12/2026 |
| Q2 (D-1) | **un seul état pour tout le segment** : une entreprise dont les contrats en cours sont tous soumis, mais qui garde des provisions d'anciens contrats non soumis, est « en partie » soumise, en primes comme en réserve | 25/12/2026 |
| Q3 (D-2) | état apprécié **à la date de référence du calcul**, avec le rappel que les années fournies doivent relever du même régime. *Précision d'`actuary`, même décision : lire « années retenues dans le calcul »* | 25/12/2026 |
| Q4 (D-3) | données **après effets du système**, volumes de même définition que la mesure de volume du SCR : **exigence de l'outil**, non du règlement. *Précision d'`actuary` : lire « flux du système de péréquation traités comme dans la mesure de volume », voir ci-dessous* | 25/12/2026 |
| Q5 (D-4) | réassurance proportionnelle acceptée : **mots de l'acte repris, sans choisir** quand elle est « soumise » | 25/12/2026 |

Toutes suivent la recommandation d'`actuary` (`actuary-1-avis-et-specification-670.md`, § 5). Coût de Q2, dit au mainteneur : un refus dans un cas de primes où la formule du règlement donnerait exactement 2,7 %.

**Deux précisions de rédaction d'`actuary`, du 25/12/2026** (`actuary-3-avertissement-adr-0024.md`, § 4). Elles ne changent ni les décisions, ni σ_USP, ni le contrat ; les mots posés au mainteneur venaient de son propre avis.

- **Q4, à porter à la connaissance du mainteneur.** Il a accepté l'exigence sous les mots « volume défini comme dans le SCR ». Elle s'écrit : **« flux du système de péréquation traités comme dans la mesure de volume à laquelle σ_USP est appliqué »**. C'est une précision de Q4, non une autre option. « Même définition » serait inexact (art. 147, § 3, 5 et 6, relu par `actuary` au consolidé du 14.11.2024) :
  - primes sur données brutes : la mesure de volume est nette de réassurance, alors que B(2)(c) impose des primes non ajustées ; l'exigence contredirait le règlement ;
  - primes en général : la mesure de volume comprend des primes futures, que x_t ne contient pas ;
  - réserve n° 2 : le triangle ne fournit aucun volume.

  L'objet de l'exigence est le seul traitement des flux de péréquation : c'est le mécanisme chiffré au mainteneur (volume gonflé de 25 %, environ −0,008).
- **Q3.** « Années fournies » se lit **« années retenues dans le calcul »** : le remède prévu est de réduire T, et les années écartées restent fournies.

### 2. Signature : aucun argument nouveau

`activite_perequation` reste le dernier argument de `run_engine()`, d'`usp_parametre_standard()` et d'`engine_valider_declarations()`, à `NULL` par défaut.

| Valeur reçue | Sens | Segment de `SYSTEMES_PEREQUATION` (XIV-1) | Autre segment, ou aucun |
|---|---|---|---|
| `NULL` | non déclarée | **refus**, message complété | consignée `NA`, inchangé |
| `FALSE` | non soumise : aucun engagement de l'entreprise dans le segment n'est soumis | annexe XIV, **inchangé** | sans effet, inchangé |
| `TRUE` | soumise, sans précision (sens de 4.0.0 : « en tout ou en partie ») | **refus**, demande de préciser | sans effet, inchangé |
| `"entierement"` | tous les engagements de l'entreprise dans le segment sont soumis | **calcul**, écart-type de l'acte | consignée sans effet |
| `"en_partie"` | certains engagements sont soumis et d'autres non, quelles que soient les données fournies | **refus**, σ standard saisi compris ; choix de périmètre de l'outil | consignée sans effet |
| toute autre valeur | — | refus de forme | refus de forme |

- **Forme admise d'une chaîne** : caractère de longueur 1, sans attribut, non `NA`, exactement égale à l'une des deux valeurs. Sont refusés sans conversion : `NA`, `NA_character_`, `""`, `"oui"`, `"TRUE"`, `"Entierement"`, `"entièrement"`, un vecteur, un facteur, un nombre.
- **Exception à l'ADR 0019, point 1** (« un seul type par entrée »), que l'ADR 0022, point 1, appliquait (« même forme et même contrôle que `reassurance_np` »). Elle est bornée : chaque état n'a qu'**une** écriture, aucune conversion n'est faite, et les deux chaînes ne viennent que d'appels refusés sous 4.0.0. Le motif de l'ADR 0019 (deux écritures d'une même valeur, donc une conversion silencieuse) ne s'y retrouve pas. L'exception est la conséquence de Q1 ; ADR 0019 annoté.
- Le contrôle de forme des deux autres déclarations (`reassurance_np`, `cdd_qualifiante`) et leurs messages ne changent pas.

### 3. `SYSTEMES_PEREQUATION` gagne deux colonnes numériques

| Colonne ajoutée, en fin de table | Valeur | Source, en commentaire |
|---|---|---|
| `sigma_primes` | `.027` | règlement d'exécution (UE) 2015/2013, article 1er, point a) |
| `sigma_reserve` | `.05` | même article, point b) |

- Renverse « Aucune colonne numérique » de l'ADR 0022, point 2 : les valeurs sont désormais employées.
- `sigma_primes`, et non `sigma_prime_brut` comme dans `ANNEXE_XIV` : l'acte ne dit pas si sa valeur est brute ou nette, et le facteur NP vaut 100 % pour tout segment de l'annexe XIV.
- `engine_valider_declarations()` reste **seule à lire la table**. La règle se lit sur le couple (annexe, segment) et sur la colonne du risque, jamais sur un numéro de segment ni sur une valeur écrits en dur.
- Le test d'antériorité d'`applicable_du` (ADR 0022, point 2) est gardé : la règle reste indépendante de la date.
- Règle « ne pas modifier sans source » de `CLAUDE.md` : la table y est nommée par m-55 (#672, tranche B6).

### 4. `engine_valider_declarations()` : siège unique, deux éléments de plus

Rendus **en fin de liste**, après `perequation_requise` (treize éléments au lieu de onze) :

| Élément | Type | Valeur |
|---|---|---|
| `sigma_acte` | double | colonne du risque calculé (`sigma_primes` pour `premium`, `sigma_reserve` pour `reserve1` et `reserve2`) si la déclaration vaut `"entierement"` sur un segment de la table ; `NA_real_` sinon |
| `avertissements` | caractère | l'avertissement du point 6 dans ce même cas ; `character(0)` sinon |

- `activite_perequation` rendu : la valeur déclarée, logique ou chaîne ; `NA` (logique) si elle est absente ou mal formée, comme aujourd'hui.
- `perequation_requise` : inchangé.
- La fonction reste indépendante des données, de σ standard saisi et du barème (ADR 0019, points 3 et 4) : elle ne reçoit aucun argument de plus.
- **Un seul endroit connaît les valeurs admises et les classe** : une fonction interne, qui rend l'état (non déclarée, non soumise, soumise sans précision, entièrement, en partie) ou signale la valeur irrecevable. Le contrôle de forme, la relecture de la trace (point 7) et le libellé de la table du paramètre standard passent par elle. Test de suppression : sans elle, la liste des valeurs admises s'écrit trois fois.

### 5. `usp_parametre_standard()` et la valeur retenue

- Rend `sigma_acte` **en fin de liste**, après `perequation_requise`. Elle ne rend pas d'avertissement : en appel direct, l'avertissement se lit dans `engine_valider_declarations()`.
- `sigma_annexe` **reste** la valeur de l'annexe XIV (0,05 en primes, 0,057 en réserve).
- `sigma_reglementaire` vaut `sigma_acte` quand il n'est pas `NA`, multiplié par `facteur_np` sur données nettes en primes (1 en XIV : même double) ; règle actuelle sinon.
- `parametre_remplace` est complété : « , valeur standard remplacee par celle de l'acte d'execution (art. 149, paragraphe 3) » en primes, paragraphe 4 en réserve.
- Inchangés : barème court (G(2), c = 0,81 à T = 8), `reassurance_np` sans effet en XIV, `cdd_qualifiante` exigée en réserve à partir du 30.1.2027 et `TRUE` refusé, activité soumise comprise.
- **Aucune borne** de l'art. 149, § 2, n'est appliquée à σ_USP (E8).

### 6. Avertissement

- Posé par `engine_valider_declarations()` pour **le seul état « entièrement »** sur un segment de la table.
- `run_engine()` l'ajoute à `validation$avertissements` dans les deux branches (lognormale et Merz-Wüthrich), **seulement s'il n'est pas vide** : `validation` reste identique pour `FALSE`. L'application et le rapport figé restituent déjà ce champ sans code nouveau : bandeau des avertissements de l'application (`app.R`, l. 1956-1976), **entièrement replié** depuis #412 (son résumé ne donne que le nombre d'avertissements), et section 3 du rapport figé (`R/display_helpers.R`, l. 3796-3797). Voir S-6. *[25/12/2026 : S-6 tranchée par le mainteneur, option b d'`app-review` : le résumé replié nomme la déclaration (« …, dont la déclaration de péréquation »), dans `app.R` seul, `b54e505`. L'application ne lit pas le texte : elle compare le champ par `identical()` à `"entierement"` et redemande l'avertissement à `engine_valider_declarations()`.]*
- **Placement : après le dernier refus possible.** L'avertissement renvoie à un tableau ; un calcul refusé qui le porterait renverrait à un tableau qui n'existe pas. Il n'est donc porté que par un résultat `ok = TRUE` : en lognormal, il est ajouté après les contrôles de données ; en réserve n° 2, après `mw_valider_ajustement()` (`actuary`). *Deux précisions d'`architect`*, pour tenir « absent de tout résultat refusé » : en lognormal, `usp_valider_ajustement()` peut encore refuser après les contrôles de données (`R/engine.R`, l. 19236-19240), l'ajout vient donc après lui ; et l'argument `validation` de `.engine_calcul_protege()` est évalué à l'entrée du gestionnaire d'erreur (`R/engine.R`, l. 18405-18413) ; un avertissement ajouté avant un défaut de calcul intercepté resterait dans l'objet `ok = FALSE`. L'ajout se fait donc à l'assemblage du résultat `ok = TRUE`, en dernière instruction avant lui.
- **Texte fixe, sans nombre qui dépende des données** : il cite l'écart-type de l'acte et celui de l'annexe, nomme la ligne du tableau qui donne l'effet chiffré, dit que l'outil ne peut pas vérifier la déclaration, et porte les trois exigences retenues par l'outil : années **retenues dans le calcul** relevant toutes de ce régime ; montants après effets du système ; **flux de ce système traités comme dans la mesure de volume** à laquelle σ_USP est appliqué. Il reste vrai que σ standard soit saisi ou non, et quel que soit T. Voir « Écarts et trous de la spécification », S-1.
- **Texte validé par `actuary` le 25/12/2026, à coder mot pour mot** (chaîne du moteur, sans accents ; `%%` vaut pour `sprintf()`) : « Activite declaree entierement soumise a un systeme de perequation : le parametre standard reglementaire est l'ecart type de l'acte d'execution (%s), non celui de l'annexe XIV (%s) (lecture retenue par l'outil) ; la ligne "Effet de la declaration sur sigma_USP" du tableau "Parametre standard remplace" en indique l'effet. L'outil ne peut pas verifier cette declaration : faite a tort, elle abaisse sigma_USP lorsque le parametre standard reglementaire est retenu dans le melange et que le facteur de credibilite c est inferieur a 100 %%. Exigences retenues par l'outil, a la charge de l'entreprise : annees retenues dans le calcul relevant toutes de ce regime, montants apres effets du systeme de perequation, flux de ce systeme traites comme dans la mesure de volume a laquelle sigma_USP est applique. »
  - Valeurs insérées avec le point décimal : `0.027` puis `0.05` en primes, `0.05` puis `0.057` en réserve.
  - Exactitude vérifiée par lecture (`actuary`) : σ saisi ou non ; primes brutes et nettes, réserve n° 1 et n° 2 ; 31.12.2026 et 30.1.2027 ; T ≥ 10 ou barème saisi, grâce à la condition sur c. Le texte n'a pas été exécuté dans le moteur.
  - Par rapport au texte proposé d'abord : « du melange » retiré après « parametre standard reglementaire » (faux si σ est saisi, le mélange prenant la valeur saisie) ; « lecture retenue par l'outil » ajouté (le rattachement est une interprétation, E4) ; « abaisse », avec la condition sur c, au lieu de « sous-estime » (faux dès T = 10, où c = 100 %) ; les deux exigences reformulées comme ci-dessus.
- **Aucun « test de cohérence »** entre σ estimé et la valeur de l'acte : un σ estimé loin de 2,7 % ne dément pas la déclaration, c'est l'objet d'un paramètre propre (avis d'`actuary`, § 2).

### 7. `res$metadata` et la trace

**Champ.** `metadata$activite_perequation` garde son nom et sa place (après `cdd_qualifiante`, avant les champs d'exécution). **Aucun champ n'est ajouté** à `usp_engine` ; `sigma_acte` n'est pas stocké, la trace le recalcule (ADR 0019, point 5 : aucun champ numérique ajouté).

| Type | Valeurs | Où |
|---|---|---|
| logique | `FALSE` | partout |
| logique | `NA` (non déclarée), `TRUE` | là où la déclaration est sans effet seulement |
| caractère | `"entierement"` | partout ; seule valeur, avec `FALSE`, d'un résultat `ok` en XIV-1 |
| caractère | `"en_partie"` | là où la déclaration est sans effet seulement |

- **Règle de lecture** : le champ se compare par `identical()` à une valeur attendue, jamais par `isTRUE()` ni par `if ()`. Un lecteur qui écrit `isTRUE(...)` lirait « entièrement » comme faux, sans erreur. À écrire au `.tex` (description de `res$metadata`) et au README.
- `.engine_trace_sigma()` relit le champ par la fonction du point 4 : logique scalaire sans attribut (`NA` relu comme « non déclarée ») ou l'une des deux chaînes ; toute autre forme, et l'absence du champ, restent refusées. Elle transmet la valeur à `usp_parametre_standard()`, qui refuse un objet altéré en `TRUE` ou en `"en_partie"` en XIV-1. Le message d'un objet sans le champ relève de #671.
- *Constat de prototype* (`actuary`) : sans cette adaptation, la trace refuse le résultat « entièrement » que le moteur vient de produire, et `if (ps$activite_perequation)` lève une erreur sur une chaîne. Ce second défaut vaut **dans tout segment**, la chaîne y étant consignée sans effet (S-2).

**Table d'`engine_parametre_standard()`.** La première ligne et les trois dernières restent en place (lues par position : `app.R`, l. 2384 ; `R/display_helpers.R`, l. 3711 et 3829 ; `tests/unitaires/test_calibration.R`, l. 881). Toute ligne nouvelle et tout texte nouveau sont **conditionnels à l'état « entièrement » sur un segment de la table** ; pour tout autre résultat, la table est inchangée.

| Ligne | État « entièrement » en XIV-1 |
|---|---|
| Parametre standard remplace | texte complété (point 5) |
| Couverture pour developpements defavorables qualifiante, sous 2026/269 | « … facteur de 100 %, ecart type de l'acte d'execution » au lieu de « sigma(res,s) de l'annexe » |
| Activite soumise a un systeme de perequation (art. 149) | « declaree entierement soumise ; exigee pour ce segment : ecart type de l'acte d'execution (lecture retenue par l'outil) » |
| sigma … de l'annexe XIV | valeur 0,05 ou 0,057 ; texte « remplace par l'ecart type de l'acte d'execution », que σ standard soit saisi ou non. **N'affiche jamais 0,027** |
| **nouvelle, à la suite** : Ecart type de l'acte d'execution | valeur 0,027 ou 0,05 ; texte « reglement d'execution (UE) 2015/2013, article 1er, point a) ; art. 149, paragraphes 3 et 5 » (point b), paragraphes 4 et 5 en réserve) |
| sigma standard reglementaire | texte « ecart type de l'acte d'execution » |
| **nouvelle, après « Origine du sigma standard retenu » et avant les trois dernières** : Effet de la declaration sur sigma_USP | valeur (1 − c retenu) × (`sigma_acte` − `sigma_annexe`) ; `NA` et « sans objet : sigma standard saisi » si σ est saisi |

- Libellés de la ligne « Activite soumise… » pour les autres états : « non declaree », « declaree non soumise » et « declaree soumise » **inchangés** ; s'ajoutent « declaree entierement soumise » et « declaree soumise en partie seulement », suivis hors XIV-1 du texte d'effet actuel (« sans effet hors du segment 1 de l'annexe XIV », « sans effet : aucun segment designe »).
- La ligne d'effet prend le facteur c **retenu** (barème saisi compris), celui du mélange.
- **Piège du −0** (vérifié par exécution par `actuary`) : à c = 1, `(1 - 1) * (.027 - .05)` vaut −0, et `fmt_nb()` affiche « -0,0000 ». Ajouter `+ 0` au résultat et tester T = 10.

**`engine_derogations()`** : aucun code propre. Appliquer la valeur de l'acte n'est pas une dérogation : aucune ligne n'est ajoutée. Un σ saisi reste signalé, et sa conformité se juge contre `sigma_reglementaire`, donc contre la valeur de l'acte :

| Méthode, activité entièrement soumise | σ saisi | `conforme` | Statut |
|---|---|---|---|
| primes | 0,027 | `TRUE` | *constat de prototype* |
| primes | 0,05 | `FALSE` | *constat de prototype* |
| réserve | 0,05 | `TRUE` | attendu, non vérifié |
| réserve | 0,057 | `FALSE` | attendu, non vérifié |

### 8. Textes du moteur

- Les messages (absence, `TRUE`, `"en_partie"`, refus de forme) sont ceux de la spécification d'`actuary`, § 4.3, et, pour `"en_partie"`, celui de `regulatory`, § 2.3, avec les deux retouches ci-dessous.
  - **`"en_partie"`** : le message commence par « Activite declaree soumise en partie seulement a un systeme de perequation (activite_perequation = "en_partie") : pour %s, … » et finit par « … et l'autorite de controle peut les exiger (art. 110 de la directive 2009/138/CE). ». La suite ne change pas.
  - **`TRUE`** : le message cite la moyenne pondérée de l'art. 149, § 3 et § 4, second alinéa (m-43), et dit que le mélange avec l'écart-type de l'acte est une lecture : « … 5 %% pour le risque de reserve ; lecture retenue par l'outil ».
- **Formulations proscrites** : la liste de `regulatory`, § 2.3, fait foi pour `R/`, `app.R`, le `.tex`, `CONTEXT.md` et le README. « Hors du domaine » reste admis pour la date et pour la CDD qualifiante ; il ne sert pas de motif de texte au refus de l'activité soumise en partie, qui est un **choix de périmètre de l'outil**.
- **Libellé** (m-41, m-42) : l'objet déclaré est « l'activité de l'entreprise dans le segment 1 de l'annexe XIV (assurance frais médicaux et réassurance proportionnelle y afférente), provisions des contrats anciens comprises, à la date de référence du calcul, au regard du système de péréquation des risques en matière de santé désigné par le règlement d'exécution (UE) 2015/2013 (Pays-Bas, Zorgverzekeringswet) ». Ce n'est jamais « l'activité dont les données sont fournies ».
- **Tout texte de fond est une constante du moteur**, que l'application affiche sans le recopier : l'objet déclaré (`LIBELLE_ACTIVITE_PEREQUATION`), la définition des trois états, les trois exigences de données. Les messages du moteur les composent avec les valeurs de l'interface de programmation (`FALSE`, `"entierement"`, `"en_partie"`). La constante des trois exigences porte le texte corrigé du point 6 : l'avertissement et l'aide de l'application la partagent. Voir S-4.

### 9. L'application collecte et transmet

- Trois choix **sans présélection** : « Entièrement soumise » (`"entierement"`), « Soumise en partie seulement » (`"en_partie"`), « Non soumise » (transmis `FALSE`). **L'application n'envoie plus jamais `TRUE`.** Les intitulés courts des trois boutons sont du texte d'interface ; l'aide reprend les constantes du moteur (point 8).
- Affichage conditionnel inchangé : la question est montrée quand le moteur dit `perequation_requise` (ADR 0022, point 6).
- `declaration_saisie()` (`app.R`, l. 1253) transmet déjà telle quelle toute valeur autre que « oui » et « non » (*lu*). L'application ne compare aucun segment et ne connaît pas la règle.

## Condition de la version 4.1.0 (ADR 0023, annotation du 24/12/2026, point 4)

**Elle est tenue par le contrat ci-dessus**, constat de prototype à l'appui, **à remesurer sur le code définitif**.

| Exigence (E-23/12 (plan, 1) ; #670) | Sous ce contrat | Preuve |
|---|---|---|
| tout appel valable sous 4.0.0 le reste, avec le même résultat | `FALSE` en XIV-1 : annexe XIV, inchangé ; hors XIV-1 : `NULL`, `FALSE`, `TRUE` inchangés | *constat de prototype* : objet complet `identical()` à la tête, 12 cas sur 12 ; **`FALSE` hors XIV-1 et `NULL` hors II-1 non mesurés** |
| `TRUE` et l'absence restent refusés en XIV-1 | oui, messages changés | *constat de prototype* |
| un objet 4.0.0 reste accepté par les fonctions de trace et par `rapport_html()` | son champ est logique : forme toujours admise | *constat de prototype* : 12 sur 12 (mêmes cas), table du paramètre standard identique |
| références | aucun champ ajouté : les sept `.rds` conformes sans patch | *constat de prototype* : 0 feuille différente |

**Portée exacte des « 12 cas sur 12 »** : 3 méthodes × (XIV-1 `FALSE` ; II-1 non déclarée ; II-1 `TRUE` ; XIV-2 `TRUE`), au 31.12.2026, à B = 99. Le prototype n'a mesuré ni `FALSE` hors XIV-1, ni l'identité au 30.1.2027 : le critère 24 les ajoute à la mesure sur le code définitif.

**Rang du numéro : mineur.** Tout appel et tout objet valables le restent ; la version ajoute une capacité et deux valeurs admises d'une entrée.

**Le cas (c) de l'ADR 0023** (« un champ de `usp_engine` […] change de sens, sans qu'aucun appel soit refusé ») **n'est pas atteint**, pour trois raisons :
1. aucun champ n'est retiré, renommé ni ajouté ;
2. les valeurs existantes gardent leur sens : `FALSE` (non soumise), `TRUE` (soumise, sans précision), `NA` (non déclarée) ;
3. les deux valeurs nouvelles ne viennent que d'appels **refusés sous 4.0.0**, dans tout segment (*vérifié* à `e6381bc` : refus de forme en II-1, XIV-1 et XIV-2).

Ce qui s'élargit est le **type** du champ (logique, ou caractère). Deux réserves, à dire au gel (#678) :
- **sens inverse** : un objet « entièrement » lu par le moteur 4.0.0 y est refusé, sans lecture fausse (*constat de prototype*) ; un lecteur externe qui teste `isTRUE()` lirait faux sans erreur (point 7) ;
- les précisions de Q2 et Q3 (provisions anciennes comprises, date de référence) resserrent la définition de `FALSE` sans la changer : le libellé du moteur, de l'application et du `.tex` portait déjà sur l'activité du segment (m-42 : seuls l'ADR 0022 et `CONTEXT.md` disaient « dont les données sont fournies »).

**Critère `identical()`, précisé.** « Entrées déjà admises `identical()` » (#670) ne peut pas se lire contre 4.0.0 sur l'objet entier : depuis B4, l'objet complet diffère de `v4.0.0` (verdict de Bartels OK → INFO en lognormal, plusieurs `detail`), ce que le mainteneur a accepté en gardant le numéro (E-24/12 (B4, séance), 3). La référence est donc double :

| Ce qui est comparé | Référence |
|---|---|
| objet complet, hors champs d'exécution (`horodatage`, `duree_sec`, `version_R`) | **tête d'avant #670** : `R/engine.R` de `e6381bc`, md5 `4288b3a7f715fc987db962dce2af1cdb` |
| `parametre_final` (donc σ_USP) et trace d'un objet relu (`engine_parametre_standard()`, `engine_derogations()`) | **`v4.0.0`** : `R/engine.R` de `e25dc06`, md5 `393cfe9d2ff8b4c1f355baf681a83740` |

Les listes rendues par `engine_valider_declarations()` et par `usp_parametre_standard()` gagnent des éléments en fin : elles ne sont pas `identical()` à celles d'avant, leurs éléments existants le sont.

**Si la mesure sur le code définitif ne tient pas la condition** : arrêt, et question au mainteneur (5.0.0), comme le prévoit #670.

## Options écartées

- **Refus maintenu, motif corrigé** (lecture (a″) gardée ; avis de `regulatory` et recommandation de la session à la revue de version). Écartée par la décision CV-10 du mainteneur. C'est la conséquence de la lecture adverse D-5, que le texte ne dément pas.
- **Option B : second argument** (`TRUE` accompagné de `etendue_perequation = "entiere"` ou `"partielle"`). Tient aussi la condition 4.1.0 à un champ de `metadata` près (*constat de prototype*), mais ajoute un champ à chaque résultat, demande un patch non numérique des sept références et admet des combinaisons incohérentes (`FALSE` avec une étendue). Écartée par Q1.
- **Option C : argument nouveau à trois valeurs, l'ancien conservé.** Deux arguments pour une même réponse, donc des conflits possibles. Non prototypée.
- **Option A bis : champ gardé logique** (`TRUE` pour « entièrement »). La trace ne distinguerait plus un `TRUE` refusé d'un « entièrement », et l'état déclaré serait perdu.
- **État par risque calculé** (D-1, lecture 2). Suit la formule de plus près, mais la réponse changerait avec la méthode ; écartée par Q2.
- **État exigé sur toutes les années fournies, sous peine de refus**, ou **date de référence sans rappel** (D-2). La première mêle deux notions dans une réponse ; la seconde ne signale nulle part l'homogénéité de l'historique. Écartées par Q3.
- **Ne rien exiger des données**, ou **données avant effets du système** (D-3). Écartées par Q4.
- **Réassurance acceptée tenue pour soumise dès que l'assurance couverte l'est**, ou **refusée** (D-4). La première abaisse σ_USP sans appui écrit ; la seconde contredit l'article 1er de l'acte. Écartées par Q5.
- **Calculer σ′ pour une activité soumise en partie** ((b) complète de l'ADR 0022). Reste écartée : deux parts de volumes à déclarer, et des données dont l'annexe XVII ne précise pas le périmètre.
- **Borner σ_USP par les limites de l'art. 149, § 2.** Elles visent l'écart-type de l'acte (E8).
- **Stocker `sigma_acte` dans `res$metadata`.** Feuille numérique : régénération des sept références par la CI, et une redondance que la trace recalcule déjà.
- **Une ligne dans `engine_derogations()`** pour l'emploi de la valeur de l'acte. Ce n'est pas une dérogation.
- **Avertissement chiffré, composé par `run_engine()`** avec le facteur c. Voir S-1.

## Écarts et trous de la spécification

Relevés à la rédaction ; aucun n'est comblé en silence.

| N° | Constat | Ce que fixe cet ADR | Qui confirme |
|---|---|---|---|
| **S-1**, contradiction | La spécification (§ 4.1) loge l'avertissement dans `engine_valider_declarations()`, mais son texte (§ 4.3) porte l'effet (1 − c) × écart et une variante pour σ saisi. La fonction ne connaît ni c (il dépend de T et du barème), ni σ standard saisi, et l'ADR 0019 la veut indépendante des données | texte **fixe**, sans nombre dépendant des données, vrai que σ soit saisi ou non ; l'effet chiffré n'est porté que par la ligne de trace (point 7). L'autre voie, un avertissement composé par `run_engine()`, écrirait l'effet en deux endroits et sortirait le texte du siège | `actuary` : **accord le 25/12/2026** sur le principe ; texte corrigé et validé (point 6) |
| **S-2**, trou | Les libellés de la ligne « Activite soumise… » ne sont donnés que pour XIV-1. Une chaîne consignée sans effet ailleurs ferait lever une erreur à `engine_parametre_standard()` | cinq libellés (point 7) ; critère 23 | `audit` |
| **S-3**, trou | La place des deux lignes nouvelles de la trace n'est pas donnée | point 7 ; `actuary` : accord sur les deux places et sur le facteur c retenu, avec le piège du −0 à c = 1 (point 7) | `audit`, `app-review` |
| **S-4**, trou | Le libellé proposé (§ 4.3) contient les valeurs de l'interface de programmation (`FALSE`, `"entierement"`…) ; or l'application affiche cette même constante (m-58), devant trois boutons qui ne les montrent pas | constantes séparées : objet déclaré, définition des états, exigences de données (point 8) ; `actuary` : accord, la constante des exigences porte le texte corrigé | `regulatory` (critère 16), `app-review` |
| **S-5**, trou | Test 7 de la spécification : objets produits par le moteur `v4.0.0`. La batterie de CI clone à faible profondeur (`ci.yml`) : ni l'étiquette ni le commit n'y sont atteignables | en CI, le test porte sur un objet **de même forme** (appel valable sous 4.0.0, moteur courant) et le dit ; les objets réellement produits par `v4.0.0` sont mesurés par le script du tableau de visa (moteur chargé par `git show`, md5 contrôlé), nombre de cas imprimé et non nul. Vaut aussi pour #671. `actuary` : accord ; un objet de même forme **ne prouve pas** la compatibilité avec 4.0.0, seul le script du tableau de visa la prouve : il est **obligatoire** | `audit` |
| **S-6**, trou | La spécification compte sur l'affichage de l'avertissement par le bandeau de l'application (§ 2, protection 2). Ce bandeau est entièrement replié (#412, décision Q-46-4 (a)) : l'avertissement n'y est lu que si l'utilisateur le déplie, parmi ceux du calcul (deux déjà en XIV-1 sur le jeu de test) | rien de plus dans #670 : les exigences de données sont affichées près de la question avant le calcul (point 9), l'état et l'effet dans la table du paramètre standard, le texte entier à la section 3 du rapport figé. Un affichage non replié demanderait un champ de `validation` (l'affichage ne lit jamais le texte), donc une autre décision. `actuary` : accord avec le constat ; sa protection 2 supposait l'avertissement visible ; les exigences près de la question et la ligne d'effet suffisent à son avis. **`app-review` a mesuré au navigateur** (`app-review-670-legere.md`) : le bandeau est replié, seul le nombre d'avertissements est visible. Il recommande que le résumé replié mentionne la déclaration (son option b), dans `app.R` seul, sans changement du moteur ni des résultats. **Ouvert** : deux avis, `actuary` (l'existant suffit) et `app-review` (option b). *[25/12/2026 : **tranchée par le mainteneur, option b** (« le signaler dans le résumé ») ; réalisée en `b54e505`, sans changement du moteur ni des résultats.]* | **mainteneur, au visa de #670** : décidé le 25/12/2026 |

**Question laissée ouverte, sans effet aujourd'hui** (`regulatory`, § 3) : sous 2026/269, le facteur Adjust(NP,s) est écrit avec l'écart-type « tel que visé à l'annexe XIV ». Pour une activité entièrement soumise, deux lectures : 5,7 % (lettre) ou 5 % (substitution). Tant que `cdd_qualifiante = TRUE` est refusé, aucun calcul n'en dépend ; lever ce refus (question R-3, ADR 0019) demandera de la trancher.

## Chemin non prudent par une déclaration invérifiable

Une déclaration « entièrement » faite à tort, pour une activité en réalité non soumise, abaisse σ_USP de (1 − c) × 0,023 en primes et de (1 − c) × 0,007 en réserve. L'effet est exact et ne dépend pas des données :

| T | c | Primes | Réserve n° 1 et n° 2 | Repère : réassurance NP déclarée à tort, II-1 |
|---|---|---|---|---|
| 5 | 0,34 | −0,01518 | −0,00462 | −0,0132 |
| 6 | 0,51 | −0,01127 | −0,00343 | −0,0114 |
| 7 | 0,67 | −0,00759 | −0,00231 | −0,0098 |
| 8 | 0,81 | −0,00437 | −0,00133 | −0,0082 |
| 9 | 0,92 | −0,00184 | −0,00056 | −0,0066 |
| 10 | 1,00 | 0 | 0 | −0,0052 |

*Mesuré* par `actuary` de T = 5 à 8 en primes et en réserve n° 1, à T = 8 seulement en réserve n° 2 ; le reste, colonne de repère comprise, est calculé en forme close.

- En relatif, sur le jeu de test à T = 8 : −4,1 % en primes, −1,2 % en réserve n° 1 et −4,7 % en réserve n° 2 (même écart absolu, σ_USP plus petit). Quand σ estimé tend vers 0, la borne est de −46 % en primes et de −12,3 % en réserve (rapport des deux écarts-types), **pour T de 5 à 9 seulement** : dès T = 10, c = 1 et l'effet est nul, comme le dit le tableau.
- Activité soumise en partie déclarée « entièrement » : (1 − c) × w × l'écart, w étant la part non soumise ; à T = 8 et w = 30 %, −0,00131 en primes, par rapport à un mélange fait avec σ′, que l'outil ne calcule pas.
- « Non soumise » déclarée à tort : même montant, dans le sens **prudent**.
- **Les données pèsent plus que la déclaration** (Q4). σ estimé est inversement proportionnel à l'échelle du volume (*vérifié* par `actuary`). Un volume gonflé de 25 % par des flux de péréquation que la mesure de volume du SCR ne compte pas abaisse σ_USP d'environ 0,008 à T = 8 (calcul d'`actuary` : −0,0081 ; refait ici : 0,81 × 0,05 × 0,2, pour un terme estimé de 5 % après correction √((T+1)/(T−1))), plus que les 0,00437 de la déclaration.
- Années retenues dans le calcul mêlant deux régimes (Q3) : quatre années à 5 % et quatre à 2,7 % relèvent σ_USP d'environ 0,012 à T = 8 (*ordre de grandeur calculé, non simulé*). Qu'aucun test de l'outil ne le décèle à T = 8 est une *hypothèse*, non mesurée.

**Avis d'`actuary`, retenu** : ce chemin ne suffit pas à refuser. L'outil accepte déjà des déclarations invérifiables qui abaissent σ_USP ; celle-ci pèse moins que la réassurance non proportionnelle en II-1 dès T = 6, plus à T = 5 ; l'effet est borné, connu, et nul dès T = 10. `actuary` révise sur ce point son avis du 29/11.

**Protections** : déclaration sans valeur par défaut et `TRUE` toujours refusé ; avertissement (point 6) ; trace sur deux lignes et ligne d'effet (point 7) ; exigences de données écrites près de la question et au `.tex`.

## Conséquences

- **Contrats partagés modifiés** (`docs/agents/routage.md`, § 4.2) : valeurs admises d'`activite_perequation` (`run_engine()`, `usp_parametre_standard()`, `engine_valider_declarations()`) ; deux éléments de plus rendus par `engine_valider_declarations()`, un par `usp_parametre_standard()` ; type du champ `metadata$activite_perequation` ; données réglementaires en tête d'`engine.R` (deux colonnes). D'où `coder-approfondi` d'office, en `high` (circuit 2).
- **Résultats.**
  - XIV-1 déclarée `"entierement"` : **σ_USP rendu là où l'outil refusait**. À T = 8 : 0,1018528021 en primes, 0,1062228021 en réserve n° 1, 0,0271778536 en réserve n° 2, aux deux dates.
  - Grandeurs liées (*constat de prototype*, B = 99) : verdicts et p-values identiques à ceux du calcul fait avec l'annexe XIV ; la colonne `estimation` de trois diagnostics lognormaux change (jackknife, deux largeurs relatives d'intervalle), les bornes des intervalles bootstrap sont translatées de l'écart, la variation affichée par rapport au standard change surtout par son dénominateur. Réserve n° 2 : aucune colonne de test ne change.
  - Tout le reste : inchangé (condition de la 4.1.0).
- **Visa (arrêt 3).** Le code attend sur `claude/regeneration-670`, sans régénération de références (`references.yml` n'est pas déclenché). Tableau de visa en trois parties, par un script suivi, **obligatoire** : lui seul prouve la compatibilité avec les objets produits par `v4.0.0` (S-5) (spécification d'`actuary`, § 4.6) : résultats changés (refus → σ_USP, avec le calcul selon l'annexe XIV en regard) ; grandeurs liées ; non-changements, avec le nombre de cas comparés. Après le visa : **un commit `moteur:` avec ses tests, puis un commit `app:`** (A11), CI verte à chaque commit. *[25/12/2026 : visa accordé ; `4a5ffa7` (`moteur:`, avec ses tests, le script et le tableau), puis `b54e505` (`app:`).]*
- **Piège de test.** Sur le jeu de test, la réserve n° 1 « entièrement » et les primes `FALSE` donnent le même nombre (0,1062228021), le terme standard valant 5 % dans les deux cas : ne jamais tester la réserve par sa seule valeur.
- **Documents à aligner** (`docwriter`, en fin de branche, `high`) : `.tex`, `sec:segments` (règle, messages, « Lecture retenue par l'outil », seconde phrase de l'art. 149, § 5, avec l'art. 110, emploi de σ_USP sous réserve de l'accord de l'autorité, exigences de données, D-4 non tranché, m-40, m-45, m-46, m-58), description de `res$metadata` et des valeurs rendues, index des fonctions ; README, l. 110-114 ; en-tête « LIMITE DE PERIMETRE » et commentaire de la table dans `R/engine.R` (l. 86-95 et 218-250, par `coder-approfondi`) ; `CLAUDE.md` et `.claude/rules/moteur.md` (m-55, commit `claude:`).
- **`CONTEXT.md`** : entrée « Activité soumise à un système de péréquation » corrigée ce jour ; sa note d'état du code est à mettre à jour après le commit `moteur:`. *[25/12/2026 : fait, note remplacée par les SHA.]*
- **Limites connues.**
  - Le moteur ne vérifie ni la déclaration ni les trois exigences de données.
  - Sans segment désigné (σ standard saisi seul), la déclaration reste sans objet (limite P-6 de l'ADR 0022, inchangée).
  - Qu'une entreprise contrôlée par l'ACPR exerce cette activité n'est pas établi (CV-9, non rouvert).
  - Sources non consultées par `regulatory` : orientations de l'AEAPP sur les paramètres propres pour ce point, consultation CP-14-060, sources néerlandaises ; statut comptable de la contribution néerlandaise non vérifié par `actuary`.
  - *[Ajout du 31/12/2026, #705.]* **Réserve n° 2 : la forme sous laquelle les effets du système entrent dans le triangle n'est pas examinée.** Les répartir par année de développement peut contredire D(2)(h) : c'est une hypothèse d'`actuary` (25/12/2026, D-3), ni vérifiée ni levée. L'entreprise documente cette répartition (art. 219, § 1, e), ii)). Le mécanisme chiffré pour la troisième exigence (volumes gonflés) n'existe pas dans cette méthode : σ_USP n'y dépend pas de l'échelle du triangle (*mesuré* sur le cas `reserve2`, triangle multiplié par 1,25, 2 et 1 000).
- **ADR antérieurs.**
  - **ADR 0022** : amendé. Renversés : le refus de l'activité entièrement soumise (point 3), « aucune colonne numérique » (point 2), le type et le libellé de la déclaration (points 1 et 5), les deux choix de l'application (point 6), l'option « colonne de valeurs » écartée. Gardés : le siège unique, la table lue par la fonction seule, le refus de l'activité soumise en partie, l'exigence en XIV-1 seulement, l'affichage piloté par `perequation_requise`, la limite P-6. Annoté ce jour.
  - **ADR 0019** : exception bornée au point 1 (un seul type par entrée) ; point 3 étendu (deux éléments rendus, dont le premier avertissement de la fonction). Annoté ce jour.
  - **ADR 0023** : condition du point 4 tenue ; cas (c) non atteint.
  - ADR 0006, 0011 et 0016 : inchangés (aucune référence touchée ; substitution de test dans `environment(run_engine)`).

## Critères d'acceptation

Les dix-sept critères de `regulatory` (§ 6 de sa lecture), amendés par `actuary` (§ 4.7), puis les quatre qu'`actuary` ajoute, puis ceux d'`architect`.

1. **Terme du mélange** : XIV-1 entièrement soumise → σ standard réglementaire `identical()` à 0,027 (primes, brutes et nettes) et à 0,05 (réserve n° 1 et n° 2), aux deux dates.
2. **Valeurs lues sur la table sourcée**, par segment et par risque, non écrites en dur ; un test remplace `sigma_primes` dans `environment(run_engine)` et constate que σ_USP change de (1 − c) fois l'écart.
3. **Formule** : σ_USP = c · σ̂ · √((T+1)/(T−1)) + (1 − c) · σ_acte (B(4), C(4)), et c · √MSEP / Σ(Ĉ(i,J) − C(i,I−i)) + (1 − c) · σ_acte (D(4)) ; les trois σ_USP du contexte contrôlés à la main, à 1e-8.
4. **Crédibilité** : barème court, c = 0,81 à T = 8 ; aucun barème nouveau.
5. **NP** : facteur 1 ; `reassurance_np` sans effet ; aucun produit par le facteur NP d'un autre segment.
6. **CDD** : réserve au 30.1.2027 → `cdd_qualifiante` exigée et `TRUE` refusée, activité entièrement soumise comprise.
7. **Aucune borne** de l'art. 149, § 2, sur σ_USP.
8. **Énumération** (amendé) : 3 méthodes × 16 segments × 2 textes × 5 états (absente, `FALSE`, `TRUE`, `"entierement"`, `"en_partie"`), primes brutes et nettes, soit 640 cas ; seul XIV-1 est affecté ; la longueur de l'ensemble énuméré est vérifiée, non nulle.
9. **Inchangé** (amendé) : objet complet `identical()` à la tête d'avant #670 ; `parametre_final` et trace `identical()` à `v4.0.0` ; les deux listes rendues peuvent gagner des éléments en fin ; `TRUE` et l'absence refusés ; objet 4.0.0 accepté par les fonctions de trace et par `rapport_html()` (S-5).
10. **En partie** : refus, aucun σ_USP, σ saisi compris ; motif citant la moyenne pondérée (art. 149, § 3 et § 4, second alinéa) et « choix de perimetre ».
11. **Valeur mal formée** (complété) : refusée sans conversion, en tout segment ; casse, accent, facteur, `NA_character_`, `""`, vecteur, nombre.
12. **Trace** (amendé) : écart-type de l'annexe (5 % / 5,7 %) et écart-type de l'acte (2,7 % / 5 %) sur deux lignes, avec l'art. 149, § 3 ou § 4, le § 5 et l'acte ; ligne d'effet sur σ_USP, qui vaut zéro sans signe à c = 1 (T = 10 ; piège du −0, point 7) ; la ligne de l'annexe n'affiche jamais 2,7 %.
13. **Dérogations** : tableau du point 7 ; la valeur conforme en réserve est 0,05 ; toute saisie reste signalée.
14. **Textes** (amendé) : test automatique de l'absence des formulations proscrites dans `R/` et `app.R` ; le `.tex`, `CONTEXT.md`, le README et les ADR relèvent de `docwriter`, d'`architect` et de la revue finale ; « Lecture retenue par l'outil » visible au `.tex` ; seconde phrase de l'art. 149, § 5, citée avec l'art. 110.
15. **m-40** : assertion sur les trois écarts, à 1e-12 ; renvoi du `.tex` au test ou à `docs/revues/20261129-a5-pl-634/mesures/hres.R`.
16. **m-41, m-42, m-43** (amendé) : libellé du point 8, avec la réassurance proportionnelle, la date de référence et les provisions ; objet = activité de l'entreprise dans le segment, partout ; moyenne pondérée dans le message pour `TRUE`.
17. **Emploi de σ_USP** : le `.tex` dit que le paramètre remplace l'écart-type de l'acte pour le segment, sous réserve de l'accord de l'autorité (art. 104, § 7).
18. **Avertissement** pour « entièrement » seul ; `validation` inchangée pour `FALSE` ; texte du point 6, mot pour mot, vérifié σ saisi et non saisi, dans les trois méthodes et aux deux dates ; **absent de tout résultat `ok = FALSE`**, refus (données, ajustement) comme défaut de calcul intercepté.
19. **Équivalence** : l'objet « entièrement » est `identical()` à l'objet `FALSE` avec σ saisi à la valeur de l'acte, hors `activite_perequation`, `sigma_standard_saisi`, champs d'exécution et avertissement ajouté.
20. **Références** : les sept `.rds` conformes, sans patch ni régénération.
21. **README**, l. 110-114 : les trois états décrits.

Ajoutés par `architect` :

22. **Garde contre la comparaison vide et cas négatifs exécutés** (Q-79-5), pour chaque contrôle ajouté, script du tableau de visa compris : objets comparés non `NULL`, de longueur > 0, σ_USP fini et de longueur 1 avant toute comparaison, nombre de cas imprimé ; cas négatifs : permutation de 0,027 et 0,05 détectée, table altérée détectée, champ de l'objet altéré en `TRUE`, `NA`, `"en_partie"` ou `"oui"` en XIV-1 refusé par la trace, `cdd_qualifiante = TRUE` avec « entièrement » refusée.
23. **Trace hors de la table** (S-2) : pour les cinq états, sur au moins un segment **hors de `SYSTEMES_PEREQUATION`** dans chaque annexe, et avec un σ standard saisi sans segment désigné, `engine_parametre_standard()`, `engine_derogations()` et `rapport_html()` aboutissent, et la table est `identical()` à celle d'avant pour les trois états déjà admis.
24. **Condition de la 4.1.0 remesurée sur le code définitif** (troisième partie du tableau de visa, objets produits par `v4.0.0` compris), y compris ce que le prototype n'a pas couvert : `FALSE` hors XIV-1, et l'identité au 30.1.2027 ; non tenue : arrêt et question au mainteneur.
25. **Un seul lecteur des valeurs admises** (point 4) ; aucune lecture du champ ou de la déclaration par `isTRUE()` ni par `if ()` hors de lui.
26. **Visa avant tout commit de code sur la branche de travail** (M30) ; puis un commit `moteur:` avec ses tests et un commit `app:`, CI verte à chacun, ce que la revue finale vérifie.
27. **Application** (`app-review`, Opus) : trois choix sans présélection, jamais `TRUE` transmis, textes de fond lus dans le moteur, avertissement présent au bandeau, une fois déplié, et dans le rapport figé (S-6), mesure au navigateur. *[25/12/2026, S-6 tranchée : s'y ajoute que le résumé replié nomme la déclaration quand l'activité est déclarée entièrement soumise, et seulement alors ; assertion dans `tests/unitaires/test_application_partie_2.R` ; à mesurer au navigateur par la revue finale.]*

## Corrections du 25/12/2026, après la relecture d'`actuary`

> *Portées par l'agent architect (IA), fiche `architect-approfondi`, sur relance bornée de la session, le 25/12/2026, à partir de `a1607a1`. L'ADR n'avait encore été appliqué par aucun code : le texte est corrigé en place, et cette rubrique dit ce qui a changé et pourquoi. Source : `docs/revues/20261225-b6-perequation/actuary-3-avertissement-adr-0024.md` (accord sur S-1 à S-6 et sur les critères 22 à 26, avec des corrections). Aucune ne change σ_USP ni le contrat.*

| Passage | Avant | Après | Motif |
|---|---|---|---|
| Point 6, texte de l'avertissement | texte proposé, à valider | texte validé, à coder mot pour mot | quatre passages n'étaient pas exacts dans tous les cas : σ saisi, T ≥ 10, années écartées, volumes |
| Point 6, placement | ajouté dans les deux branches, sans dire quand | après le dernier refus possible ; porté par un résultat `ok = TRUE` seulement | un calcul refusé renverrait à un tableau qui n'existe pas. `usp_valider_ajustement()` et le défaut de calcul intercepté sont deux précisions d'`architect` |
| Point 1 (Q4), points 6 et 8, « Chemin non prudent » | « volumes de même définition que la mesure de volume » | « flux du système de péréquation traités comme dans la mesure de volume » | inexact en primes et en réserve n° 2 (art. 147) ; **précision de Q4 à porter à la connaissance du mainteneur** |
| Point 1 (Q3), point 6, « Chemin non prudent » | « années fournies » | « années retenues dans le calcul » | le remède prévu est de réduire T ; les années écartées restent fournies |
| « Chemin non prudent », borne relative | −46 % et −12,3 % « quel que soit T » | pour T de 5 à 9 seulement | dès T = 10, c = 1 et l'effet est nul ; l'ADR contredisait son propre tableau |
| Point 7, ligne d'effet | — | piège du −0, `+ 0`, test à T = 10 | à c = 1, l'affichage rend « -0,0000 » |
| « Condition de la version 4.1.0 », preuve | « 12 cas sur 12 » | portée dite : quatre cas par méthode, 31.12.2026, B = 99 ; `FALSE` hors XIV-1 non mesuré | le tableau rangeait sous cette preuve un cas que le prototype n'a pas couvert |
| S-1 à S-6 | S-1 en attente d'`actuary` | avis d'`actuary` porté sur chaque ligne ; script du tableau de visa obligatoire (S-5) | relecture faite |
| Critère 18 | texte validé par `actuary` | texte vérifié dans tous les cas ; absent de tout résultat `ok = FALSE` | complément d'`actuary` |
| Critère 12 | — | zéro sans signe à T = 10 | piège du −0 |
| Critère 23 | un segment de chaque annexe | segment hors de la table, σ saisi sans segment | précision d'`actuary` |
| Critère 24 | condition remesurée | plus `FALSE` hors XIV-1 et le 30.1.2027 | non couverts par le prototype |
| Critère 27 | « avertissement visible au bandeau » | « présent au bandeau, une fois déplié » | contredisait S-6 |

Les lignes Q3 et Q4 du point 1 gardent les mots sous lesquels le mainteneur a décidé, la précision à côté.

**Alignement du 25/12/2026, après les relectures d'avant visa** (porté par `architect` sur relance bornée de la session, à partir de `429ff0f` ; sources, même dossier : `actuary-4-validation-670.md`, `regulatory-2-conformite-670-code.md`, `app-review-670-legere.md`). Aucune correction ne change σ_USP ni le contrat.

| Passage | Avant | Après | Motif |
|---|---|---|---|
| Point 7, ligne de l'annexe | « remplace, non retenu dans le melange » | « remplace par l'ecart type de l'acte d'execution », σ saisi ou non | `actuary` : l'ancien texte se contredisait quand σ est saisi à 0,05 en primes |
| « Chemin non prudent », écart relatif | « −1,2 % en réserve » | « −1,2 % en réserve n° 1 et −4,7 % en réserve n° 2 » | `actuary` : −1,2 % ne vaut que pour la réserve n° 1 ; même écart absolu, σ_USP plus petit en réserve n° 2 |
| Point 8, message `"en_partie"` | message de `regulatory` « précédé de (activite_perequation = "en_partie") » | début et fin écrits au point 8 ; fin sur l'art. 110 de la directive 2009/138/CE | `regulatory` : la mention entre dans la première phrase ; l'art. 110 accompagne la seconde phrase de l'art. 149, § 5 |
| Point 8, message `TRUE` | — | « 5 %% pour le risque de reserve ; lecture retenue par l'outil » | le message donnait le mélange avec l'écart-type de l'acte sans dire que c'est une lecture |
| S-6 | décision du mainteneur sur le constat d'`app-review` à venir | constat fait ; option b d'`app-review` et avis d'`actuary` en regard ; **ouvert**, au visa | mesure au navigateur faite |

## État au 25/12/2026 : visa accordé, S-6 tranchée, code reporté

> *Consigné par l'agent architect (IA), fiche `architect-approfondi`, sur relance bornée de la session, le 25/12/2026, sur `claude/perequation` à `b54e505`. Le texte qui précède n'est pas réécrit ; six renvois datés y sont posés. Sources : décisions du mainteneur transcrites par la session (`docs/feuille-de-route.md`, § 4, E-25/12 (B6, visa de #670), (B6, S-6) et (B6, #685, extension)) ; commits lus par `git show` et `git diff`.*

- **25/12/2026, visa (arrêt 3).** Le mainteneur accorde son visa, exprès, aux σ_USP de #670, sur le tableau du commit `2d41b4a` de `claude/regeneration-670`, après avoir pris connaissance de la précision de Q4 (elle figurait dans la question). À T = 8, refus → 0,1018528021 en primes, 0,1062228021 en réserve n° 1, 0,0271778536 en réserve n° 2.
- **25/12/2026, S-6 tranchée : option b.** Le résumé du bandeau replié signale la déclaration ; `app.R` seul, aucun changement du moteur.
- **25/12/2026, code reporté sur la branche de travail.** `4a5ffa7` (`moteur:` : `R/engine.R`, `tests/unitaires/test_perequation.R`, six lignes de `test_application_partie_2.R`, script `tests/tableau_perequation_entiere.R`, tableau) ; puis `b54e505` (`app:` : `app.R`, `R/display_helpers.R`, `test_application_partie_2.R`). Pour `R/`, `app.R`, `tests/`, `docs/tableaux/` et `DESCRIPTION`, l'arbre de `b54e505` est celui de `2809539`, tête de `claude/regeneration-670` (*vérifié*, `git diff` vide). Aucune référence régénérée ni patchée.
- **Tableau reporté et tableau visé.** `docs/tableaux/20261225-issue670-perequation-entiere.md` en `4a5ffa7` est l'état de `2809539`, régénéré **après** le visa : mention du visa, 63 cas négatifs au lieu de 60. Aucune ligne de σ_USP ne diffère de celle de `2d41b4a` (*vérifié*, `git diff 2d41b4a 2809539`), et `R/engine.R` a le même md5, `347040206e6223601922434a0de99f38`, en `2d41b4a`, `2809539` et `4a5ffa7`.
- **Condition de la version 4.1.0 : tenue sur le code définitif** (critère 24). Partie 3 du tableau : 136 cas sur 136, objet complet `identical()` au moteur d'avant #670 et `parametre_final` `identical()` à `v4.0.0`, objets produits par `v4.0.0` relus ; `FALSE` hors XIV-1, absence de segment et 30.1.2027 compris ; 48 refus sur 48 ; sept références conformes sans patch. La confirmation au gel reste due (#678).
- **Contrat réalisé** (*lu* à `b54e505`) : colonnes `sigma_primes` et `sigma_reserve` (`R/engine.R`, l. 270-271) ; constantes `LIBELLE_ACTIVITE_PEREQUATION`, `DEFINITIONS_ETATS_PEREQUATION`, `EXIGENCES_DONNEES_PEREQUATION` et `FORMAT_AVERTISSEMENT_PEREQUATION` (l. 824-857), le texte de l'avertissement étant celui du point 6 ; lecteur unique `.engine_etat_perequation()` (l. 871) ; avertissement joint à l'assemblage du résultat par `.engine_joindre_avertissements()` dans les deux branches (l. 18631 et 19529) ; `+ 0` sur la ligne d'effet (l. 19893).
- **Relectures avant visa**, versées dans `docs/revues/20261225-b6-perequation/` : `audit` (`audit-670-leger.md`, puis `audit-670-relecture.md`), `actuary` (`actuary-4-validation-670.md`), `regulatory` (`regulatory-2-conformite-670-code.md`), `app-review` (`app-review-670-legere.md`) : conformes avec réserves, corrigées. La relecture d'`audit` à `e5a917c` garde un constat majeur selon la lettre de Q-79-5 (trois comparaisons du script sans cas négatif), sans effet sur les nombres ; `2809539` y répond par des cas négatifs portés sur les tables elles-mêmes.
- **Batterie** : 5234 contrôles sur 5234 à `e5a917c` (*selon la session, non rejouée ici*).

**Réserves, à lever avant la sortie du brouillon.**
1. **La batterie complète précède le dernier commit.** Entre `e5a917c` et `2809539`, `app.R` (résumé du bandeau), `tests/unitaires/test_application_partie_2.R`, le script du tableau et le tableau ont changé. La batterie n'a donc pas tourné sur l'arbre reporté ; la CI de la branche de travail, ou une relance, doit le couvrir. *[25/12/2026 : **levée** ; CI de `b54e505` verte (exécution 51858572890) : 5220 assertions sur 5220 en trois lots, sept cas reproductibles, concordance stricte sans écart.]*
2. **Le report précède la fin de la dernière relecture bornée**, en cours au moment de cette consignation et *non vue*. Si elle relève un point qui touche les résultats visés, il revient au mainteneur, et la correction est un nouveau commit. *[25/12/2026 : **levée** ; relecture rendue, conforme, aucun point ne touche les résultats visés (`audit-670-relecture-finale.md` ; interface au navigateur : `app-review-670-relecture.md`). Le tableau lu au visa est celui de `2d41b4a` : c'est le dernier commit qui le touchait, la tête de la branche étant alors `e5a917c`.]*
3. **Le commit visé, `2d41b4a`, n'existe que sur `claude/regeneration-670`.** La supprimer le rendrait inaccessible (précédent m-65, `claude/regeneration-48`). L'équivalence de ses nombres avec ceux de `4a5ffa7` est écrite ci-dessus pour cette raison. *[27/12/2026 : **levée** par #697 (commit `67b4ab9c`). Le tableau visé est versé tel quel, octet pour octet : `docs/revues/20261225-b6-perequation/tableau-670-vise-commit-2d41b4a.md` (SHA-256 au README du dossier). Les scripts des tableaux de #669 et de #670 comparent désormais leurs résultats aux valeurs visées et n'écrivent la phrase du visa que s'ils concordent ; les deux tableaux, relancés, ne changent aucune ligne de résultat. `claude/regeneration-670` peut être supprimée par le mainteneur après la fusion de la PR #738. Ses autres commits cités ici (`e5a917c`, `2809539`) ne seront alors plus consultables : le code, les tests et le tableau de `2809539` restent dans `main` à `b54e505`, et l'écart entre tableau visé et tableau reporté se lit entre la pièce versée et `4a5ffa7`.]*
4. **Point 9, intitulés des trois choix.** L'ADR les écrit avec accents ; l'application les écrit sans (« Entierement soumise »), comme le reste de son panneau. Écart de rédaction de l'ADR, sans portée.

**Reste dû au titre du présent ADR** : critères 14 (seconde phrase de l'art. 149, § 5, et art. 110 au `.tex`), 15, 17 et 21 (`.tex` et README), au passage de `docwriter` ; contrôle de conformité de `regulatory` sur le `.tex` ; critère 27 au navigateur, par la revue finale.

*[26/12/2026 : **fait**. Critères 14, 15 et 17 : `.tex`, `c51ced9` ; critère 21 : README, `17a700c`, complété en `a97ab77` (lecture du champ par `identical()`, point 7). `regulatory` a contrôlé le `.tex` (`regulatory-4-conformite-tex.md`) : critères 14 à 17 remplis, conforme avec réserves ; T-1 à T-4 sont corrigés par le rappel borné de `docwriter` (commit suivant celui-ci). Critère 27 : mesuré au navigateur, conforme (`app-review-revue-finale.md`). S-5 pour #671 : `64304f0` ; `audit` a relu des objets réellement produits par `v4.0.0`, acceptés par les deux traces et par `rapport_html()` (`audit-revue-finale.md`).]*

## Renvois

- Issues #670 (CV-10), #669 (CV-12), #671 (CV-28), #672 (m-40 à m-47, m-55, m-58), #634 ; PR #684 ; fiche « Plan de correction de la version 4.0.0 » de `docs/feuille-de-route.md` (§ 3, « B6 au 25/12/2026 ») ; § 4, E-23/12 (CV-10), E-23/12 (plan, 1), E-25/12 (B6, séance).
- `docs/revues/20261225-b6-perequation/` : `regulatory-1-lecture-670.md`, `actuary-1-avis-et-specification-670.md`, `mesures/` (scripts de mesure et prototypes, archivés).
- ADR 0022 (amendé), ADR 0019 (déclarations, siège unique), ADR 0023 (rang du numéro de version), ADR 0018, ADR 0016, ADR 0011.
- `CONTEXT.md` : « Activité soumise à un système de péréquation », « Dérogation (σ standard ou barème saisis) », « Couverture pour développements défavorables (CDD) qualifiante ».

## Annotation du 31 décembre 2026 — condition de la version 4.1.0 : preuve tenue à jour, et ce que #732 en retire (#702, #732)

> *Rédigée par l'agent architect (IA) sur `claude/empreinte-et-textes` (PR brouillon #746), après `85093939`. Le texte qui précède n'est pas réécrit ; le tableau du 25/12/2026 non plus.*

**1. Preuve refaite.** Relevé `docs/tableaux/20261231-issue702-perequation-entiere.md`, au moteur md5 `628769146d46e15757a2a46365c1a0d4` : 136 cas inchangés sur 136, 48 refus maintenus sur 48, les 14 σ_USP visés le 25/12/2026 retrouvés.

**2. Critère `identical()`, précisé.** L'objet complet est comparé au moteur d'avant #670 **à quatre substitutions de texte près** (#694, #733, #736). La liste est fermée, chaque substitution doit servir, aucun nombre n'y change, et tout autre écart fait échouer le contrôle. `parametre_final`, donc σ_USP, reste comparé à `v4.0.0` sans substitution.

**3. Fraîcheur.** `tests/unitaires/test_fraicheur_preuves.R` échoue si le relevé le plus récent ne cite pas les md5 de `R/engine.R` et de `R/display_helpers.R` de l'arbre. Tout changement de l'un des deux, même d'un commentaire, exige donc un relevé neuf dans le même commit.

**4. Hors des 136 cas : #732** (`e74c134e`, visa du 31/12/2026).
- **Quatorze appels que 4.0.0 calculait sont refusés** (`ts` de périodes différentes, non annuelles ou en ordre inverse, matrices à plusieurs colonnes, `zoo` et `xts`). Ils sont traités comme mal formés, matrices selon la règle existante, les autres par décision du mainteneur (ADR 0023, annotation du 31/12/2026) : ils n'entament pas la condition.
- **Un appel admis par les deux versions change de σ_USP** : `xt` en `integer64` et `yt` décimale, 0,1106439252 → 0,1112067739. 4.0.0 perdait les décimales de y_t. Cette correction est visée, mais la question posée sur le numéro ne la nommait pas.

**5. Conclusion.** Condition **tenue** sur les 136 cas ; hors d'eux, une seule exception est connue, le σ_USP corrigé du point 4. Numéro 4.1.0 gardé, à confirmer au gel (#678), où cette exception est à montrer.

**Effet sur les résultats** : aucun par cette annotation.

## Annotation du 31 décembre 2026 (bis) — lecture « activité entièrement soumise » : motivation complétée par deux autres textes (CV-6, #692)

> *Rédigée par l'agent architect (IA) sur `claude/textes-et-document` (branche C3). La lecture est de `regulatory` (`docs/revues/20261226-revue-version-4.0.0-2/regulatory-2-relecture-et-matrice.md`, G-2) ; les textes n'ont pas été relus pour la présente annotation. Le texte qui précède n'est pas réécrit.*

**Origine.** Le Contexte motive la lecture par l'art. 149 et par le silence des art. 218 et 220 et de l'annexe XVII. `regulatory` relève que deux autres textes n'en avaient pas été rapprochés. Décision du mainteneur du 26/12/2026 (CV-6) : lecture inchangée, motivation complétée.

**Ce que disent ces textes.**
- **Règlement d'exécution (UE) 2015/498, art. 6, a)** (relu en entier par `regulatory`) : l'approbation peut être révoquée quand l'entreprise « a cessé de respecter les conditions énoncées à l'article 101 de la directive 2009/138/CE et aux articles 218, 219 et 220 » du règlement délégué. `regulatory` note que la règle vaut pour tout paramètre propre, sans exception pour l'art. 149 ; il porte sur la révocation, non sur l'octroi.
- **Code des assurances, art. R. 352-5 (V)** (cité par `regulatory` d'après le `.tex`, `sec:biblio` ; texte retrouvé dans la base LEGI le 27/12/2026, `docs/revues/20261227-c1-regles-de-travail/regulatory-1-date-des-sources.md`) : le sous-ensemble remplaçable est « un sous-ensemble des paramètres précisés à l'article 218 », et les modalités « sont précisées aux articles 218 à 220 ».

**Ce que `regulatory` en déduit** (*raisonnement, non texte*). Pour une entreprise contrôlée par l'ACPR, un paramètre propre ne peut être approuvé que s'il est un paramètre de l'art. 218, calculé selon l'art. 220. La lecture de l'outil y répond : le paramètre remplacé est celui de l'art. 218, § 1, c), dont l'acte d'exécution fixe la valeur standard. La lecture adverse priverait d'effet l'art. 149, § 5.

**Limite.** L'art. R. 352-5 peut être retourné : on peut soutenir que l'écart-type de l'acte n'est pas « précisé à l'article 218 ». Ces textes n'appuient la lecture que joints à l'art. 149, § 5, et ne la tranchent pas : le rattachement (E4) reste une **interprétation**, et la lecture adverse reste écartée **par décision** (CV-10).

**Ce qui ne change pas.** Les décisions, le contrat, le code, σ_USP et tout résultat.

Issue : #692 ; constat CV-6 (G-2).

## Annotation du 1er janvier 2027 — la preuve de compatibilité vaut jusqu'à l'étiquette 4.1.0 ; exceptions de σ_USP complétées (CV-5, #752 ; CV-4)

> *Rédigée par l'agent architect (IA) sur `claude/revue-version-4.0.0-3` (PR brouillon #748), en application de deux décisions du mainteneur du 31/12/2026 : E-31/12 (CV-5) et E-31/12 (CV-4) (`docs/feuille-de-route.md`, § 4). Elle complète l'annotation du 31/12/2026, « preuve tenue à jour ». Le texte qui précède n'est pas réécrit.*

**1. Terme de la preuve** (décision : « Fin à l'étiquette »). L'annotation du 31/12/2026, point 3, exige un relevé neuf de `tests/tableau_perequation_entiere.R` dans tout commit qui touche `R/engine.R` ou `R/display_helpers.R`. Cette exigence **vaut jusqu'à l'étiquette 4.1.0**, et cesse avec elle.
- **Motif** : le relevé n'admet aucun nombre changé. Après l'étiquette, la première évolution voulue, par exemple #735, trouverait une CI rouge (déduit de la lecture, non exécuté).
- **Au gel** (#678) : dire quand et par qui sont retirés `tests/unitaires/test_fraicheur_preuves.R` et les lignes « Jusqu'à l'étiquette 4.1.0 » de `CLAUDE.md` et de la skill `verifier-reproductibilite`. Jusque-là, rien n'est retiré.
- **Écartés** : une preuve glissante d'une version à l'autre ; le maintien sans date de fin.

**2. Exceptions de σ_USP.** Au point 5 de l'annotation du 31/12/2026, « une seule exception est connue » ne se lit plus. Hors des 136 cas, **deux** σ_USP sont corrigés pour une entrée admise par 4.0.0, en appel direct :

| Entrée | 4.0.0 | État courant |
|---|---|---|
| `xt` en `integer64` et `yt` décimale (#732) | 0,1106439252 | 0,1112067739 |
| fichier de vecteurs lu par `usp_charger()` : 16 années lues, les années et les montants, au lieu de 8 | 0,0866195292 | 0,1114524114 |

Changent aussi, hors de σ_USP, des clés de ligne, des verdicts et l'empreinte du résultat ; des refus s'ajoutent. La liste entière est un critère de #678.

**3. Numéro.** La condition reste tenue sur les 136 cas. Le mainteneur a gardé 4.1.0 le 31/12/2026, cette liste sous les yeux ; portée et cas apparu depuis (#771) : ADR 0023, annotation du 01/01/2027.

**Effet sur les résultats** : aucun par cette annotation.
