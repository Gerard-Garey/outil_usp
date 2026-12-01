# Jalon JS3, étape 6 : visa d'`actuary-approfondi` sur le diff du `.tex` (01/12/2026)

## Synthèse (session)

- **Objet** : `git diff main...HEAD -- docs/latex/` (`5320788...e48bf71`), soit le préambule (`\versiondoc` 5.2, `\datedoc` 1~décembre 2026, `\dateconsultation` inchangée au 25/11) et la règle E11 de `CONVENTIONS.md` (règlement d'exécution (UE) 2015/2013 ajouté, sans ancrage).
- **Verdict** : **visa accordé** au premier passage, sans renvoi. Aucun bloquant ni majeur ; critères d'escalade du § 4 : aucun ; Fable : aucune.
- **Mineurs écartés (ADR 0018)**, inscrits au corps de la PR #639 :
  - m1 : `\datedoc` écrit « 1~décembre » et non « 1\textsuperscript{er}~décembre » (contrainte de la zone E10 de `tests/controle_doc_nd.R`, mesurée ; piste `1\ier~` laissée au mainteneur) ;
  - m2 : antécédent de « Elle » devenu ambigu dans E11 de `CONVENTIONS.md` ;
  - hors périmètre : la première regex d'A10 ne reconnaît pas `1\ier~<mois>` sans année (aucune occurrence aujourd'hui).
- **Vigilance v1** : si un commit `.tex` intervenait un autre jour avant la sortie du brouillon, décider si `\datedoc` suit. Aucun commit `.tex` n'a suivi le visa.

## Rapport intégral

*Rédigé par l'agent actuary (IA), le 01/12/2026, sur `claude/jalon-js3`, tête `e48bf71`, `main` = merge-base = `5320788`.*

### Verdict

**Visa accordé.** Aucun constat bloquant ni majeur. Deux constats mineurs, écartés selon l'ADR 0018. Une vigilance de procédure, qui n'est pas un défaut.

Le diff ne change pas le fond : il ne touche ni `R/`, ni `app.R`, ni `tests/`, ni `.github/`. Sur toute la branche, le seul changement hors documentation est `Version` 4.0.0 dans `DESCRIPTION`. Aucun σ_USP, aucune p-value et aucun verdict n'est touché.

### Objet

`git diff main...HEAD -- docs/latex/` : un seul commit, `e48bf71`, trois lignes changées.
- `docs/latex/doc_tests_usp.tex`, l. 48-49 : `\datedoc` passe de « 29~novembre 2026 » à « 1~décembre 2026 », `\versiondoc` de 5.1 à 5.2. `\dateconsultation` ne change pas (l. 53, « 25~novembre 2026 »).
- `docs/latex/CONVENTIONS.md`, § 5, E11 : une phrase ajoutée sur le règlement d'exécution (UE) 2015/2013.

Pour le contexte, les deux entrées JS3 ajoutées à `docs/suivi-documentation/IV.md` ont aussi été lues.

### Vérifications

1. **Le préambule suit les décisions.**
   - `\versiondoc` vaut 5.2, conforme à Q-82-7 (a).
   - `\dateconsultation` reste au 25/11. C'est la décision du 30/11 au soir (pas de séance 3b au poste), consignée dans `docs/revues/20261130-js3-jalon/README.md`.
   - `\datedoc` est la date du passage de `docwriter` (E10 ; Q-55-7 (a) : version et date posées ensemble par le dernier commit `docs:`).
   - Le commentaire qui précède `\dateconsultation` (l. 50-52) reste exact.
   - **Conforme.**

2. **Les mentions ancrées sur `\dateconsultation` restent exactes.** Il y en a sept, le compte annoncé par `IV.md` :
   - l. 10822 : introduction de la partie III ;
   - l. 22109 : entrée 2015/498 ;
   - l. 22156 et 22162 : entrée EIOPA-BoS-25/249 ;
   - l. 22176 : avis de l'ACPR ;
   - l. 22187 : question 2580 ;
   - l. 22198 : code des assurances.

   La date restant au 25/11, ces mentions doivent être exactes à cette date. C'est le cas :
   - Le relevé JS2 du 25/11 (`docs/revues/20261125-js2-jalon/poste-windows/etape-4b-sources.md`) montre que Légifrance a été lue directement ce jour-là (HTTP 200, R. 352-5 et R. 356-19). Il relève aussi la page de l'ACPR avec « Mise à jour le 12 Novembre 2026 ». Cela fonde « (Légifrance) », « Relus sur Légifrance », « mise à jour affichée du 12.11.2026 » et « Relu sur la page et sur le PDF ».
   - Le relevé 3b du 30/11 (`etape-3b-sources.md`) ne trouve **aucun fait nouveau** : page de l'AEAPP inchangée, PDF de l'ACPR de md5 identique, 2015/498 sans modificatif ni consolidation, question 2580 identique mot pour mot, LEGI dans le même état.
   - Aucune mention n'avait donc à changer, et aucune n'a changé.
   - Les deux lectures par substitut du 30/11 (LEGI pour Légifrance, PDF pour la page de l'ACPR) n'entrent pas dans le `.tex`. C'est cohérent avec E11 stricte.
   - **Conforme.**

3. **L'entrée 2015/2013 n'est pas ancrée.**
   - L'entrée de `sec:biblio` (l. 22121-22133) ne cite pas `\dateconsultation` et ne porte aucune date de consultation.
   - Les autres mentions de 2015/2013 dans le corps (l. 786, 2759, 2778, 2792) n'affirment aucun état daté des sources. « à ce jour » (l. 2778) se trouve dans la citation d'un libellé du moteur. « l'outil ne connaît ni acte qui modifie… » (l. 2792) décrit l'outil.
   - Le relevé JS2 du 25/11 ne contient pas 2015/2013 : la recherche de « 2015/2013 » et de « R2013 » dans `etape-4b-sources.md` ne donne aucun résultat. « acte non consulté ce jour-là » est donc exact.
   - **Conforme à la décision 3 du 30/11** (écart assumé à Q-82-5 (a)).

4. **Conformité à `CONVENTIONS.md`.**
   - `Rscript tests/controle_doc_nd.R --motifs-seuls --bloquant`, lancé sur l'arbre à `e48bf71` : code 0. Le bilan donne 0 occurrence de la liste A ; E10 et E11 sont appliquées, une occurrence exemptée chacune.
   - Le `.tex` ne contient aucun identifiant interdit. Les renvois « Q-82-5 (a) » et « point 3 » figurent dans `CONVENTIONS.md`, hors du `.tex`, comme les renvois Q-70-3 déjà présents.
   - **Conforme.**

### Constats

#### Bloquants
Aucun.

#### Majeurs
Aucun.

#### Mineurs (écartés, ADR 0018)

**m1. « 1~décembre 2026 » au lieu de « 1\textsuperscript{er}~décembre 2026 » (page de garde, l. 373 : « Établie le 1 décembre 2026 »).**
- L'usage typographique français demande « 1er » pour le premier jour du mois. Le document l'emploie lui-même 27 fois (`1\textsuperscript{er}`).
- **La contrainte avancée par `docwriter` est exacte.** Mesurée par un script R hors dépôt :
  - avec `1\textsuperscript{er}~décembre 2026`, la zone d'E10 (`\\newcommand\{\\datedoc\}\{[^}]*\}`) s'arrête à la première accolade fermante, au caractère 43 ;
  - l'occurrence A10 `1\textsuperscript{er}~décembre` va du caractère 23 au caractère 52 ; elle n'est donc pas contenue dans la zone, et `--bloquant` échouerait ;
  - avec `1~décembre 2026`, la zone couvre toute la ligne (38 caractères) et l'occurrence A10 (23 à 32) est exemptée.
- Tri : critère **aucun**. Pas de gravité G. Pas d'effet sur σ_USP, un verdict ou une p-value (E1 à E3). Pas d'écart réglementaire (E4). Pas d'affirmation fausse sur le code (E5). Pas d'effet sur la reproductibilité (E6). Écarté comme mineur.
- Pour le mainteneur, une piste sans toucher `tests/` : écrire `\newcommand{\datedoc}{1\ier~décembre 2026}`.
  - **Vérifié** : `\ier` est défini par babel-french (`french.ldf` du MiKTeX du poste, l. 379 : `\def\ier{\up{er}\xspace}`), et le préambule charge `\usepackage[french]{babel}` (l. 10).
  - **Vérifié** par le même script : la zone d'E10 couvre alors toute la ligne (42 caractères), et seule la quatrième regex d'A10 se déclenche, sur « décembre 2026 » (29 à 41), occurrence exemptée.
  - **Non vérifié** : le rendu à la compilation (espacement de `\xspace` devant `~`). Ce serait un nouveau commit `.tex` après le visa, donc à revoir sur son diff (règle 10).
  - Non recommandé d'office : la question est de pure typographie.

**m2. E11 de `CONVENTIONS.md` : antécédent de « Elle » devenu ambigu.**
- La phrase ajoutée (« La liste des sources à consulter… ») s'intercale avant « Elle ne se déplace qu'aux jalons… ». Grammaticalement, « Elle » renvoie désormais à « la liste » et non à la date.
- Le sens reste clair (« ne se déplace »). Pour lever l'ambiguïté, il suffirait d'écrire « La date ne se déplace… ».
- Tri : critère **aucun**, puisque `CONVENTIONS.md` n'est pas restitué au dossier et ne dit rien du code. Écarté comme mineur.

#### Vigilance (pas un défaut)

**v1. `\datedoc` et les commits `.tex` à venir.** `\datedoc` vaut le 01/12/2026, date du passage de `docwriter`.
- Si un nouveau commit `.tex` intervient un autre jour avant la sortie du brouillon (correction après la revue finale de la règle 10, ou m1 retenu), il faudra décider si `\datedoc` suit. La lettre d'E11, « date du jour du PDF de fin de branche », et Q-55-7 (a), « posées par le dernier commit `docs:` de `docwriter` », pourraient alors diverger.
- Sans nouveau commit `.tex`, la question ne se pose pas : la règle fixe la date d'établissement au dernier commit `.tex`, pas au jour du commit du PDF seul.

### Retour

- **Statut** : `complet`.
- **Résultat** : **visa accordé** sur `git diff main...HEAD -- docs/latex/` (`5320788...e48bf71`). Aucun bloquant ni majeur ; m1 et m2 sont des mineurs écartés ; v1 est une vigilance.
- **Preuves**
  - *Vérifiées* :
    - `git diff main...HEAD -- docs/latex/` : trois lignes, citées plus haut ;
    - `git diff main...HEAD --stat -- R/ app.R tests/ DESCRIPTION .github/` : seule `DESCRIPTION` change (1 ligne) ;
    - `grep` des sept ancrages de `\dateconsultation` et des quatre mentions de 2015/2013 dans le corps ;
    - lecture des relevés JS2 (4b, 25/11) et JS3 (3b, 30/11) et du README des décisions du 30/11 ;
    - `controle_doc_nd.R --motifs-seuls --bloquant` : code 0, 0 occurrence de la liste A ;
    - test R des regex d'E10 et d'A10 sur les trois graphies (`1~`, `1\textsuperscript{er}~`, `1\ier~`) ;
    - `\ier` dans `french.ldf`, l. 379.
  - *Hypothèses* : aucune ne porte le verdict.
  - *Non vérifiés* :
    - la compilation du `.tex` et `concordance_doc_moteur.R --strict` : non lancés, le diff du préambule ne pouvant pas les affecter (lancés par `docwriter` à l'étape 5 : code 0) ;
    - la mention « acte consulté le 29/11 pour A5 » de `IV.md`, hors du `.tex` ;
    - le rendu de `1\ier~`.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : le mainteneur choisit de garder « 1~décembre » (recommandation : écarter m1) ou de passer à `1\ier~` (nouveau commit `.tex`, revu sur son diff). Sur v1, la session et le mainteneur décident, si un commit `.tex` arrive un autre jour.
- **Critères déclenchés (§ 4)** : aucun. Il n'y a ni deux lectures d'une source, ni désaccord avec `audit`, un expert ou un ADR, ni changement de résultat, ni question de validité à T = 8.
- **Constats hors périmètre** :
  - la première regex d'A10 ne reconnaît pas une date écrite `1\ier~<mois>` sans année. Aucune occurrence de `\ier` dans le `.tex` (grep), donc aucun effet aujourd'hui. Critère **aucun**, mineur à écarter ; à garder en tête seulement si m1 est corrigé par `\ier`.
- **Prochaine action recommandée** : verser ce rapport dans `docs/revues/20261130-js3-jalon/` (Q-54-10), inscrire m1 et m2 sous « Constats mineurs écartés (ADR 0018) » du corps de la PR #639, et poursuivre avec les étapes 7 à 9 de la fiche JS3.

Fichiers examinés : `docs/latex/doc_tests_usp.tex`, `docs/latex/CONVENTIONS.md`, `docs/suivi-documentation/IV.md`, `docs/revues/20261130-js3-jalon/README.md`, `docs/revues/20261130-js3-jalon/etape-3b-sources.md`, `docs/revues/20261125-js2-jalon/poste-windows/etape-4b-sources.md`, `tests/controle_doc_nd.R` (l. 301-313).
