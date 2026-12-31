> *Rédigé par l'agent architect (IA), fiche `architect-approfondi`, 31/12/2026, hors branche. Rien n'a été écrit dans le dépôt ni sur GitHub.*

# Point d'étape après C2-6 et plan de C3 (`claude/textes-et-document`)

**En bref**
- C3 solde sept issues : #689, #691, #692, #693, #734, #705 et #736. #677 et #735 restent ouvertes.
- Aucun résultat ne change. Aucun fichier de `R/`, `app.R` ni `tests/reference/` n'est à toucher.
- **Une seule question au mainteneur** : l'ouverture de la branche sur ce plan.
- Un ajout au plan approuvé : une consultation d'`actuary` **avant** `docwriter`. Plusieurs textes ne sont pas rédigés, et certains textes dictés sont périmés.

## 0. État (*vérifié*, `git` et `gh api`)

- #746 fusionnée le 31/12 à 14:37:47 UTC (`847ddff7`) ; #731, #733, #694, #732 et #702 fermées `completed` entre 14:37:48 et 14:37:50.
- **14 issues ouvertes**, aucune PR ouverte.
- Le `.tex` n'a pas bougé depuis C2-3 (dernier commit `bf1dd3bc`, 24 540 lignes). Les listes de C2-4, C2-5 et C2-6 ont donc des numéros justes ; ceux des rapports du 26/12 sont remesurés au § 4.
- `R/engine.R` : md5 `628769146d46e15757a2a46365c1a0d4`. `concordance_doc_moteur.R --strict` : 0 écart.
- **CI de `847ddff7`** : quatre jobs encore en cours à ma dernière lecture (trois lots unitaires, témoin openxlsx), les autres verts. À constater verte avant l'ouverture.
- `claude/regeneration-732` existe toujours.

## 1. Périmètre

| Issue | En C3 | PR | Raison |
|---|---|---|---|
| #691 | test, `.tex`, ADR 0005 | **Closes** | soldée |
| #689 | `.tex` | **Closes** | dernier critère (protocole de #676) : une ligne à ajouter au corps de #676, avant la fusion |
| #692 | `.tex`, ADR 0024 | **Closes** | soldée |
| #693 | `.tex` seul | **Closes** | ligne de `CLAUDE.md` faite en C1 |
| #734 | `.tex` | **Closes** | absorbe les phrases de C2-4 à C2-6 et celle de #735 |
| #705 | 15 mineurs | **Closes** | O m-7 (feuille de route, § 8) ne s'écrit qu'à la clôture : à reporter d'abord dans #678 |
| #736 | 11 mineurs | **Closes** | les 40 écartés ont leur ligne dans #688 (*vérifié*) |
| #677 | résultat du 26/12 au `.tex` | **Refs** | ouverte jusqu'à la relance |
| #735 | une phrase | **Refs** | hors plan, jusqu'à une régénération |

- **Plafond (ADR 0007)** : cinq issues au plan et deux lots de mineurs, soit sept fermetures. Le plan étendu, approuvé le 27/12, le prévoyait (« hors plafond », feuille de route, l. 9863). Le rappeler dans la fiche et dans la PR ; pas de nouvelle question. Sous huit, aucun bilan n'est dû.
- **#677 ne se ferme pas en C3.**
  - C2-2 a changé le bootstrap et les p de famille. La règle est alors la relance complète, sans passer par le rejeu.
  - Il est déjà décidé qu'elle est unique et faite **au gel**, dans la revue `-3`, après ses corrections.
  - Coût mesuré : **2 h 41 sur quatre processus**.
  - Lancée avant ou pendant C3, elle serait à refaire si `-3` touchait un calcul. Son seul gain serait d'éviter une phrase au gel. Je ne rouvre pas ce choix.

## 2. Mineurs restants : aucun ne touche `R/` ni `tests/`

- **#705, 15** :
  - `.tex` seul (11) : AB m-2, AB m-4, AP m-2, AR m-1, AR m-2, AR m-3, AR m-7, AR m-8, G m-2, G m-3, G m-4 ;
  - `.tex` et `CONTEXT.md` (2) : AP m-1 (l. 242), G m-5 (l. 12, et l. 16 à relire) ;
  - ADR seuls (2) : AB m-1 (ADR 0001, annotation du 25/12, l. 150), AP m-3 (ADR 0024, « Limites connues »).
- **#736, 11** :
  - `.tex` (10) : 3 m-3, 3 m-5, 3b m-11, 3b m-12, 3b m-13, 5 m-4, 5b m-10, 5b m-11, 5b m-12, 5b m-13 ;
  - `docs/exigences.md`, § 5 (1) : I m-10.
- **Pièges** :
  - 3b m-13 vient de `ks.test()` appelé sans `exact`. Le tri retient une limite au document, pas une correction du code.
  - Le seul fichier de `tests/` touché par la branche est celui de #691.

## 3. #691 : test et ADR 0005

- **Fiche : `coder`** (circuit 3). Ni résultat changé, ni contrat partagé.
- **Mesuré** avec `tz_reduction()` tel quel, moteur actuel, B = 99, 7,8 s pour les deux cas :
  - carré 8 × 8 contre 8 × 7 : les sept contrôles vrais, et sept champs des 25 lignes de `mw_tests()` identiques ;
  - `sigma_boot` diffère : la propriété **exclut bien** la MSEP, σ_USP et l'intervalle bootstrap ;
  - témoin 8 × 7 contre 8 × 6 : `observe_12`, `repliques_12`, `Alpha_repliques` et `p_mc` échouent, mais **`Alpha_observe` reste vrai**. L'assertion doit nommer ces quatre échecs, non « tout diffère ».
- **Critères** :
  - cas positif et témoin négatif exécutés par la même fonction ;
  - `garde` et `seam` vrais des deux côtés (Q-79-5) ;
  - Alpha comparé par `identical()`, ou libellé disant « à 1e-11 » ;
  - propriété qui exclut MSEP, σ_USP et intervalle, vérifiée par `sigma_boot` différent.
- **ADR 0005** : annotation datée. K2b (l. 292) est acquis par construction ; la décision du 25/11 n'est pas rouverte.

## 4. Passages du `.tex` (lignes à `847ddff7`)

Auteurs : **A6** `actuary-6-questions-audit.md`, **V** `actuary-677-visa.md`, **R2** et **R2b** `regulatory-2` et `-2b` (dossier du 26/12) ; **A1** `actuary-1-textes-733-694.md` (C2-6) ; **S5** `audit-4` de C2-5, § 6. « À écrire » : aucun texte prêt.

| Commit | Lignes | Objet | Texte |
|---|---|---|---|
| **#691**, avec 5b m-12 | 7159-7161 ; 17239-17241 ; 17254-17257 ; 17698-17699 (`mw:m1`) | égalité par construction ; excès sur 8 × 6 | A6 § 10 pour le 8 × 6 ; propriété à écrire. **Les deux portent sur les mêmes phrases : un seul texte** |
| **#689**, avec AB m-2, AB m-4 | 8812-8824 (`sec:t8`) ; 12312 (`fiche:mann-kendall`) ; 13852-13857 (`fiche:durbin-watson`) ; 8966-8968 | 0,0305 et 0,0803 au seuil 0,10, motif du rejet ; renvoi au dépassement ; C., G., M4 sans ligne de famille | à écrire (contenu : `actuary-3`, AB-1) |
| **#692**, avec AP m-1, AP m-2, G m-3 | après 2886 ; 2935-2943 | deux textes de procédure ; exigences de données, renvoi au triangle réduit | R2 (G-2), R2b (Q-1) |
| **#693**, avec G m-2, G m-4 | 22811-22821 ; 2806-2809 | art. 104(7) identique au 30.1.2027, art. 109 bis et 110 ; art. 219(1)(e)(ii) | à écrire |
| **#734 a**, avec 5 m-4 | 15341 ; 14356-14358 ; 12210 ; 14511 ; 19534 et suivantes (`mw:m3cor`) ; 1829-1831 | Grubbs, centrage, Spearman, variance unitaire ; écart à (G5) ; profil en γ (#735) | A6 § 6.2 et 7 |
| **#734 b**, C2-4 | 5349-5355 ; 11198-11219 ; compléments vers 5371-5375 et 5386 | cinquième et sixième titres ; encadré z_t ; bascule supprimée | encadré : `actuary` ; reste à écrire |
| **#734 c**, C2-5 | 16573-16575 ; 16114-16115 ; 16507-16508 ; compléments 16104-16113, 16526-16545, 15934-15935, 552-555, 498-502, 17842-17844 | neuf panneaux ; bandes ; droite avec constante | S5 pour les trois premiers |
| **#734 d**, C2-6 | 23219-23221 ; 4898-4920 et ligne d'index de `.engine_point_decimal()` (vers 1908) ; 19901-19903 (`mw:m4gr`) ; 13539 et suivantes ; 11533 et 23072 ; index 744, 765, 848, 2580-2597 ; 5198-5202, 6359 | empreinte, `scipen` et `digits` ; cellule nommée ; motif de D'Agostino ; arrondi ; formes admises (#732) | A6 § 6.1 complété par A1 ; reste à écrire |
| **#677** (Refs) | 8430-8431 ; 20581-20582 ; 20984-20987 ; 21031-21033 ; 21072-21101 ; « Par régime » ; `fiche:bartels` (14045) | niveau de Bartels (J1, J2), dépendance de J1 et J2 | V § 3.2, **à corriger** (ci-dessous) |
| **#705**, reste | 4225 ; 8863-8870 ; 8876 ; 7055 et 21432 ; 16245, 16381, 16422, 16458 ; 12887-12888 | G m-5, AR m-2, AR m-1, AR m-3, AR m-7, AR m-8 | à écrire |
| **#736**, reste | 20665-20667 ; 12946-12947 ; 13089-13090 ; 14413 et 14415 ; fiche 12824 ; 19458-19475 ; 19511-19512 et 16529-16530 ; 19733-19735 | 3 m-3, 3 m-5, 3b m-11, 3b m-12, 3b m-13, 5b m-10, 5b m-11, 5b m-13 | à écrire ; valeurs dans les rapports d'`audit` |

**Points de vigilance**
- **V § 3.2 dit « au moteur livré » : c'est faux depuis C2-2.** Écrire « mesure du 26/12/2026 » et les identifiants du moteur mesuré (md5 `028bd6e0…`, empreinte sans commentaires `bf572412…`).
- **Vérifié pour #734** : Σz² − T = −5,146e-8 sur `premium.rds`. Pour le centrage, le code distingue bien la constance exacte de la constance à la tolérance près : la fin de phrase peut rester.
- **Fiches presque pleines** (plafond 10 500 caractères et moins de 3 pages ; mon comptage, à confirmer par `controle_doc_nd.R`) :

| Fiche | Caractères |
|---|---|
| Spearman | 10 496 |
| Durbin-Watson | 10 485 |
| QQ-plot | 10 478 |
| `mw:m3acc` | 10 228 |
| `mw:m1` | 13 808 sur 14 000 |

  Condenser avant d'ajouter, sans perdre de fond.
- **Non retenus** : citation facultative de l'art. 149, § 1 (R2b, Q-2) ; pièce citée l. 2970, toujours vraie.

**Qui relit les textes dictés** (règle 9)
- Textes d'`actuary` : une consultation **neuve** d'`actuary-approfondi`.
- Textes de `regulatory` (#692, AP m-1) : `actuary`.
- Passages réglementaires écrits par `docwriter` ou par `actuary` : `regulatory`.
- Propositions d'`audit` (S5) : `actuary`.

## 5. Ordre, agents, critères

| # | Tâche | Agent (effort) | Critères |
|---|---|---|---|
| 0 | Ouverture depuis `main`, PR brouillon, sonde des fiches ; installation de LaTeX (`pdflatex` absent) ; consignation du 111e point | session ; `architect` (routine) | un commit `docs:` |
| 1 | #691, test | `coder`, puis `audit` (`medium`) | § 3 ; fichier de test vert |
| 2 | Avis amont : phrases de #689 et #691 (fusionnée avec 5b m-12), encadré l. 11198, V § 3.2 et A6 remis au moteur actuel | `actuary-approfondi` | texte ou contenu borné par passage ; chiffres remesurés ou sourcés |
| 3 | Annotations ADR 0001, 0005, 0024 ; `CONTEXT.md` l. 12, 16, 242 ; projet de texte pour `docs/exigences.md`, § 5 | `architect-approfondi` ; la session pose `exigences.md` | ADR 0005 après le SHA de la tâche 1 ; § 5 : date de référence et déclarations (ADR 0019, 0022), sans exigence nouvelle |
| 4 | **Un seul passage** de `docwriter`, circuit 4 : un commit par issue, dans l'ordre du § 4 | `docwriter` (`medium`) | chaque ligne du § 4 traitée ou motivée ; compilation de contrôle à chaque commit ; concordance `--strict` à 0 ; plafonds tenus ; `docs/suivi-documentation/` à jour ; `\dateconsultation` inchangée |
| 5 | Validation du diff | `actuary-approfondi` neuve ; `regulatory` (`medium`) sur 2806-2809, 2878-2951, 4225, 22811-22821, ADR 0024, `CONTEXT.md`, `exigences.md` | tout texte dicté relu en place |
| 6 | Reprise éventuelle | `docwriter` | une au plus par vérification, relue sur son diff |
| 7 | Revue finale de `git diff main...HEAD` | `audit` (`high`), `/code-review` ; tâche 5 comptée | `R/`, `app.R`, `tests/reference/` et `DESCRIPTION` inchangés (`git diff --quiet`) |
| 8 | Rapports versés, #705 et #736 cochées avec SHA, renvoi d'O m-7 à #678, ligne de #689 dans #676, 112e point | session ; `architect` (routine) | avant la sortie du brouillon |
| 9 | Veille **le jour du PDF** ; PDF seul ; handoff ; sortie du brouillon ; second passage de CI vert | session | une ligne par source, directive comprise ; art. 104(7) recontrôlé ce jour-là |

- **En parallèle** : 1, 2, l'installation de LaTeX et la part de 3 qui ne dépend pas de 1 ; les deux validations de 5 ; `audit` et `/code-review` ; la veille pendant 7. La session pose les commits un à un.
- **En série** : 2 puis 4, puis 5, puis 7, puis 9. Deux `docwriter` à la fois sont exclus (même fichier).
- **`app-review`** : non requis, l'interface n'étant pas touchée.
- **Aucun visa ni régénération.**

**Arrêts**
1. Une correction demande de modifier `R/`, `app.R` ou une référence.
2. La propriété de #691 ou son témoin ne se vérifie pas.
3. Désaccord entre `actuary` et `regulatory`.
4. Une fiche dépasse son plafond et ne peut pas être condensée sans perte.
5. Une seconde reprise serait nécessaire pour une même vérification (cas survenu en C2-3).
6. La veille trouve un fait nouveau.

## 6. Mainteneur

**Question unique.** Ouvrir C3 sur ce plan (sept fermetures, #677 et #735 en `Refs`, avis d'`actuary` en amont) ?
- **(a) Oui, tel quel** — *recommandé* : les relectures ne se font qu'une fois.
- (b) Oui, sans l'avis amont : une consultation de moins, mais des textes à écrire sans auteur de fond et un risque plus élevé d'arrêt 5.
- (c) Scinder les mineurs dans une branche suivante : `-3` reculerait d'une branche, avec un second PDF.

**En attente, sans bloquer C3** : suppression de `claude/regeneration-732` ; #673 ; réglages de sécurité du README ; fichiers Excel facultatifs.

**Conditions de la revue `-3`**
- **À l'ouverture** :
  - C3 fusionnée, commande du mainteneur ;
  - Fable proposé pour la relecture de fond ;
  - question ouverte de l'ADR 0023 (annotation du 26/12, point 1) ;
  - fiches d'agents et skills `audit-main-gpt` et `periode-gpt` dans l'audit, ou non.
- **Au gel, si elle clôt la version** :
  - numéro 4.1.0 malgré l'exception de #732 ;
  - fin de vie de la preuve de #702 ;
  - relance de #677, visa d'`actuary`, puis phrase au document ;
  - visite au poste (#674, #678), `\dateconsultation`, PDF, étiquette.
- **Dans tous les cas** : veille du 30.1.2027.

## 7. Texte à consigner, et lignes à amender

> *Complément du 31/12/2026 (cent-onzième point, **#746 fusionnée, C3 ouverte** ; consigné par `architect` (routine) sur `claude/textes-et-document`, partie de `main` `847ddff7`).* PR #746 (C2-6) fusionnée le 31/12 à 14:37:47 UTC (`847ddff7`, § 6) ; #731, #733, #694, #732 et #702 fermées automatiquement, aucun incident. **C3**, dernière des neuf branches du plan étendu, ouverte à la demande du mainteneur. **Périmètre** : #691, #689, #692, #693, #734, et les lots #705 et #736 soldés, soit sept fermetures, au-delà de cinq par le plan approuvé le 27/12 (ADR 0007) ; `Refs` #677 et #735. #677 reste ouverte jusqu'à sa relance complète, au gel. **Ordre** : test de #691 et avis d'`actuary` en amont, ADR et `CONTEXT.md`, un passage de `docwriter`, validations, revue finale, veille, PDF. `R/`, `app.R` et `tests/reference/` non touchés ; aucun visa. **Quatorze issues ouvertes** (§ 5). **Suite** : C3, puis la revue `-3`, sur commande du mainteneur.

| Ligne de `docs/feuille-de-route.md` | Amendement |
|---|---|
| après 237 | le texte ci-dessus |
| 543, 5582 | C2-6 fusionnée, `847ddff7` |
| 544, 5583 | C3 ouverte ; ordre, sept fermetures, avis amont, liste du `.tex` au § 4 du présent rapport (à verser) ; validation par `actuary-approfondi` et `regulatory` |
| 5613 | cocher C2-6 ; C3 en cours |
| § 4, après 6164 | décision du mainteneur sur la question unique |
| après 9893 | 14 issues, dette, attente du mainteneur |
| § 6, après 10074 et 10834 | ligne #746 et mise à jour (md5 du moteur `9749b198…` → `62876914…`) |
| § 7 | la présente consultation, hors branche |

## Retour

- **Statut** : `complet` pour le plan ; décision du mainteneur attendue pour l'ouverture.
- **Couverture des 14 issues** : #689, #691, #692, #693, #734, #705, #736 → C3 ; #677, #678, #674 → revue `-3` et gel ; #735 → première régénération ; #676 → première branche après l'étiquette ; #673 et #675 → mainteneur. Aucune issue nouvelle, aucun doublon.
- **Dépendances ajoutées** : avis amont → `docwriter` ; test de #691 → annotation de l'ADR 0005 ; report d'O m-7 dans #678 → fermeture de #705 ; ajout à #676 → fermeture de #689. **Retirées** : aucune.
- **Dette (ADR 0018)** : une issue gardée hors des branches, #735. Elle attend depuis plus de deux branches, par décision du mainteneur : pas de créneau d'absorption à proposer. C2-6 : aucun problème gardé, trois mineurs écartés en revue finale d'`audit`.
- **Preuves**
  - *Vérifié* : états GitHub, md5, concordance, lignes du § 4, mesure de #691, Σz² − T, lignes d'écartés de #688.
  - *Supposé* : longueurs de fiches selon `controle_doc_nd.R` ; suffisance d'une consultation de `docwriter` (sinon relance ciblée, même passage).
  - *Non vérifié* : quatre jobs de CI de `847ddff7` ; contenu actuel des sources réglementaires.
- **Critères de `routage.md`, § 4** : ADR 0001, 0005 et 0024 annotés, non contredits. Aucun contrat partagé, résultat changé ni désaccord ; seuil « macro » non atteint ; Fable non requis.
- **Prochaine action** : constater la CI verte, poser la question unique, puis ouvrir C3 et faire consigner.

Script de la mesure de #691, hors dépôt : `/tmp/claude-0/s/234318470667/scratchpad/m.R`.
