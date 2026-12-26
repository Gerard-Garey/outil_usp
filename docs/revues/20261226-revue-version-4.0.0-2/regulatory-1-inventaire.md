*Rédigé par l'agent `regulatory` (IA), seconde revue de version 4.0.0, étape 2, le 26/12/2026.*

# Inventaire des décisions structurantes : B1, B2, B3, B6, règles du projet et ADR

Lot : ligne `regulatory` de la répartition (`docs/revue-de-version.md`, rubrique 2). Diff relu : `c24c922..568f802`. Recensement sans jugement ni verdict. Les décisions CV-1 à CV-38, les sept décisions sur le plan et son approbation (23/12/2026) ne sont pas reprises ; ce qui a été décidé en les exécutant l'est.

**Conventions.** « § 4 » : feuille de route, § 4. « Séance » : réponse du mainteneur au questionnaire, transcrite par la session. « B6/ » : `docs/revues/20261225-b6-perequation/` ; « B3/ » : `docs/revues/20261224-b3-etiquettes-et-batterie/` ; « B2/ » : `docs/revues/20261224-b2-textes-reglementaires/` ; « B1/ » : `docs/revues/20261223-b1-regles-de-travail/`. L'auteur « session » est la session principale (IA).

## 1. Ce qui a été lu

### En entier

- Brief commun ; `docs/revue-de-version.md` ; `docs/handoff.md`.
- **PR** : #679, #642, #680, #681, #684, #687, corps et commentaires (handoffs, veilles, bilans du journal).
- **Issues** : #645 à #658, #669, #670, #671, #672, #685.
- **ADR** : 0024 ; diff des ADR 0005, 0006, 0007, 0010, 0011, 0013, 0015, 0018, 0019, 0021, 0022, 0023 (corps antérieurs non relus).
- **Règles** : diff de `CLAUDE.md`, `.claude/` (fiches, `settings.json`, règle du moteur, skill, `fiches_jumelles.sh`), `docs/agents/`, `.github/`, `README.md`, `DESCRIPTION`.
- **Dossiers de revue** : les quatre dossiers B1, B2, B3 et B6, rapports et index.
- **Plan de correction** et sa relecture (`architect-5`, `architect-6`), pour situer les écarts d'exécution.
- Messages de commit de B1, B2, B3, B6 et de #687, corps compris.

### En partie

| Source | Lu | Non lu |
|---|---|---|
| `docs/feuille-de-route.md` | par le diff : § 3 (fiche du plan, paragraphes B4 à B6), § 4 (lignes ajoutées ou modifiées ; le reste par intitulé), § 5 (85e au 90e point et compléments), § 6 (fusions du 23 au 25/12), § 7 (partie), § 8 | le reste du fichier |
| `etat-final-revue-de-version.md` (revue précédente) | rubrique 1, répartition, rubrique 3 (séance, plan, tableau des 38 décisions) | tableaux des 286 décisions, fiches CV-1 à CV-38, rubriques 4 et 5 |
| PR #644 | derniers commentaires | le reste (revue précédente) |
| `CONTEXT.md` | « Version », « Objet antérieur », « Activité soumise à un système de péréquation » | le reste du diff (lot `actuary`) |
| `R/engine.R` | table `SYSTEMES_PEREQUATION`, siège des messages de trace, pour situer les renvois | le reste (lot `coder`) |
| Tableaux de #669 et #670 | par les rapports qui les relisent | non ouverts en entier |

### Non lu

- Diff du `.tex` et de `docs/suivi-documentation/` (lot `actuary`) : décisions documentaires de B2 et B6 connues par les PR, les messages de commit et les rapports de contrôle.
- Diff de `tests/` (lot `coder`) ; scripts et mesures archivés de B2 et de B6 (`scripts-regulatory/`, `mesures/`), listés seulement.
- Texte exact des questions posées en séance au mainteneur : absent du dépôt ; seules les transcriptions de la session sont lisibles.
- Issues ouvertes #673 à #678 et #686 : hors de l'export ; connues par la feuille de route et les handoffs.
- Rapports d'audits légers de #655, #657, #658 (B3), non versés : résumés dans l'index de B3.

## 2. Décisions

### B1, règles de travail (PR #679)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| R-1 | Le code qui change un résultat **sans** régénération attend le visa sur `claude/regeneration-<issue>`, poussée, sans PR ni `references.yml` ; écartés : code non commité, `claude/sauvegarde-<issue>`, commit puis visa. | session (choix), `architect-approfondi` (avis), mainteneur (confirmation) | 23/12, `76d9608`, `fc767e9` | ADR 0011, annotation du 23/12, point 3 ; ADR 0007, 3e annotation ; `CLAUDE.md` ; § 4, E-23/12 (B1) | organisation | où vit le code non visé ; élargit une exception réservée à la régénération |
| R-2 | « Un seul commit » se lit, sans régénération : un commit `moteur:` avec ses tests (et le patch éventuel), puis, si l'interface change, un commit `app:`, CI verte à chacun. | session (critère A11 du plan) | 23/12, `1716875` | `CLAUDE.md`, « Approbation des changements de résultats » ; ADR 0011 et 0007 | organisation | lecture de M30 ; critère de la revue finale |
| R-3 | Rang (b) du visa : la session consigne dans la PR chaque condition de l'autorisation d'avance et sa vérification, ajout à la décision CV-30. | session ; gardé par le mainteneur | 23/12, `fc767e9` | `CLAUDE.md`, « Régime du visa » ; § 4, E-23/12 (B1) ; B1/`README.md` | organisation | preuve des autorisations d'avance |
| R-4 | Le code visé est contrôlé deux fois contre la tête visée (`git diff --quiet`, sur l'index avant tout commit, puis après le dernier) ; un écart demande un nouveau tableau et un nouveau visa. | session, sur `/code-review` et `audit` (C3, N1 à N3) | 23/12, `a7e0b12`, `a72924b` | skill `verifier-reproductibilite`, « Résultat changé sans régénération » | organisation | identité entre code visé et code entré |
| R-5 | La CI ne tournant pas sur la branche éphémère, les batteries y sont lancées dans la session avant la demande de visa ; un patch non numérique n'y est pas commité. | session, `architect-approfondi` | 23/12, `76d9608`, `a7e0b12` | skill, points 2 à 4 | organisation | preuve disponible au moment du visa |
| R-6 | Procédure de revue : sept écarts au dépôt modèle soldés un par un ; le document se suit sans table de correspondance. | session, `architect-approfondi`, sur CV-33 | 23/12, `d15641b` | ADR 0023, annotation du 23/12 ; `docs/agents/revue-de-version.md` | organisation | contrat des revues de version |
| R-7 | Revue ciblée : le diff part de la **fusion de la revue précédente**, le SHA de départ de la version ne changeant pas ; audit complet par exception si l'étape 7 n'a pas eu lieu. | session, `architect-approfondi`, sur CV-3 | 23/12, `d15641b` | ADR 0023, même annotation ; procédure, « Revue ciblée » | organisation | périmètre de la présente revue |
| R-8 | Dans une revue ciblée, la matrice de `regulatory` porte sur ce qui a changé, celle de la revue précédente valant pour le reste. | session, sur CV-3 et CV-38 | 23/12, `d15641b` | procédure, « Revue ciblée » ; fiche `regulatory` | organisation, fond réglementaire | portée de la dispense de la revue d'avant remise |
| R-9 | Les décisions de séance se consignent en une ligne datée du § 4, `E-jj/mm (CV-n)`, sans numéro M. | session, `architect-approfondi` | 23/12, `d15641b` | ADR 0023, écart 4 ; procédure, étape 9 | organisation | forme de la traçabilité |
| R-10 | L'état final du fichier de revue est versé dans `docs/revues/` avant son retrait, et la revue suivante l'y lit, non dans l'historique git. | session, sur CV-33 | 23/12, `d15641b` | ADR 0023, écart 7 ; gabarit de PR | organisation | continuité d'une revue à l'autre |
| R-11 | Une branche de revue de version s'ouvre sans périmètre fermé ; une décision de séance tient lieu de décision expresse au-delà de cinq numéros. | mainteneur (CV-33) ; rédaction `architect-approfondi` | 23/12, `d15641b` | ADR 0007, 1re annotation du 23/12 | organisation | exception au plafond de cinq issues |
| R-12 | La branche `claude/sauvegarde-78e-point` est déclarée cas unique, sans précédent ; les six traits de l'ADR 0007 restent seuls en vigueur. | `architect-approfondi` | 23/12, `f0e9e24` | ADR 0007, 2e annotation du 23/12 (m-90) | organisation | bornes des branches sans PR |
| R-13 | Sur une branche de revue de version, la règle 10 est dérogée : la revue finale complète ne porte que sur ce qui suit la tête auditée ; sans audit, la règle ordinaire s'applique. | `architect-approfondi` (rapprochement avec l'ADR 0010) | 23/12, `d15641b` | ADR 0023, « Rapport aux ADR propres à ce dépôt » | organisation | étendue de la dernière vérification |
| R-14 | Une fiche d'attente ne contient que rubriques vides, noms, rangées et décomptes exigés par la concordance ; elle ne compte pas comme le passage de `docwriter` ; rendre `--strict` tolérante est écarté. | `architect-approfondi`, sur CV-32 | 23/12, `0d51a57` | ADR 0010, annotation du 23/12 ; fiche `docwriter` | organisation | concordance bloquante et passage unique |
| R-15 | Les tris de constats antérieurs ne sont pas repris après l'extension d'E5 et la règle du seuil 0,10. | `architect-approfondi` | 23/12, `35ab81c` | ADR 0018, annotation du 23/12, fin | organisation | constats déjà écartés |
| R-16 | Sonde des fiches : citation sans lecture du dépôt, jumelle comprise ; en cas d'écart, attente de 15 minutes au plus, seconde sonde, puis arrêt ou session neuve ; résultat dans la PR. | session, sur CV-34 | 23/12, `1d605fd` | `docs/agents/routage.md`, § 2 | organisation | validité de toute consultation |
| R-17 | Point d'étape hors branche en deux consultations : `architect-approfondi` rend sans écrire, puis `architect` consigne au premier commit de la branche suivante. | session, sur CV-37 | 23/12, `1d605fd` | `routage.md`, § 3 ; fiche `architect` | organisation | qui écrit le plan, et quand |
| R-18 | `architect` écrit aussi `docs/feuille-de-route.md` quand le brief lui demande de consigner. | session | 23/12, `1d605fd` | `CLAUDE.md`, tableau des sous-agents ; fiche `architect` | organisation | partage des écritures |
| R-19 | La mesure au navigateur est un point d'arrêt, non une condition levable : sans elle, le rapport d'`app-review` reste « partiel ». | session, sur CV-37 | 23/12, `1d605fd` | fiche `app-review` ; gabarit de PR | organisation, interface | sortie du brouillon quand l'affichage change |
| R-20 | Une session enfant n'est lancée que sur accord du mainteneur, en lecture seule, et rend requête, heure, réponse et SHA-256. | session, sur CV-37 | 23/12, `1d605fd` | `CLAUDE.md`, « Git et GitHub » | organisation | recevabilité d'un relevé de source |
| R-21 | Une issue dépendant d'une pièce extérieure n'a pas de ligne de fermeture, sauf date butoir et repli fixés au plan. | session, sur CV-37 | 23/12, `1d605fd` | `CLAUDE.md`, « Git et GitHub » | organisation | fermeture des issues |

### B2, textes réglementaires (PR #680) et PR #642

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| R-22 | B2 s'ouvre avant la fusion de #642, ce qui lève l'ordre fixé la veille ; #642 est ensuite intégrée à B2 par un commit de fusion. | mainteneur ; intégration par la session | 24/12, `6e945bf` | § 4, E-24/12 (B2) et E-23/12 (B1), annotée | organisation | ordre des branches ; `setup-r` 2.14.1 en CI |
| R-23 | Fenêtre de compactage automatique à 1 million de tokens (session et dix fiches) et `idleCompaction` à `false`, comme le dépôt modèle, hors des cinq issues de B2. | mainteneur | 24/12, `3585335` | § 4, E-24/12 (compactage automatique) ; `routage.md`, § 2 | organisation | contexte et coût de toute consultation |
| R-24 | La CI refuse toute fiche sans `autoCompactWindow` ; elle contrôle la présence du champ, non sa valeur. | session, sur `audit` (A-4, F-3) | 24/12, `3521ed0`, `7918217` | `.claude/outils/fiches_jumelles.sh` ; B2/`audit-corrections.md` | organisation, code | contrôle « Fiches d'agents » |
| R-25 | Référence de lecture par date de référence du calcul, avec la même coupure que `TEXTES_APPLICABLES` (14.11.2024 jusqu'au 29.1.2027, 30.1.2027 ensuite). | mainteneur (principe) ; session, `architect-approfondi` (alignement sur la table) | 24/12, `368de0e`, `d6860c6` | ADR 0019, annotation du 24/12, point 2 ; `CLAUDE.md` ; fiche `regulatory` | fond réglementaire | texte lu par tous les agents ; citations du dossier |
| R-26 | L'identité des passages employés entre les deux consolidations est attestée par comparaison du texte et des octets d'images ; formules des sections B, C et D relues au rendu ; E, F1, F2 et annexe XVIII par les seuls octets. | `regulatory` | 24/12, `c146942` | B2/`regulatory-attestation-consolidation.md` ; ADR 0019, point 3 | fond réglementaire | valeur des citations à partir du 30.1.2027 |
| R-27 | Pour les articles 117 et 148 modifiés, c'est le texte de 2026/269 publié au JOUE qui se cite, la consolidation ayant deux écarts de présentation. | `regulatory`, `architect-approfondi` | 24/12, `a05e08f` | ADR 0019, annotation du 24/12, point 3 | fond réglementaire | source de la formule d'Adjust(NP,s) |
| R-28 | Le « v » parasite de D(5)(d)(ii) (version de 2027) est traité comme coquille de conversion, sans portée ; c'est une hypothèse dite. | `regulatory` | 24/12, `c146942`, `bc3b25a` | ADR 0019, point 3 ; `.tex`, liste des anomalies | fond réglementaire | lecture de σ̂²_j |
| R-29 | E7 est clos : l'acte qui a remplacé la formule de D(5) est le règlement délégué (UE) 2016/467 ; l'hypothèse d'un rectificatif sans marqueur est écartée. | `architect-approfondi`, sur CV-2 | 24/12, `d6860c6` | ADR 0005, annotation du 24/12, points 1 et 3 | fond réglementaire | base juridique de la MSEP de la réserve n° 2 |
| R-30 | Règle de citation : la formule appliquée se cite JO L 85 du 1.4.2016, p. 18 ; L 12/277-278 vaut pour les points (a) à (d) et pour la formule de 2015. | `architect-approfondi` | 24/12, `d6860c6` | ADR 0005, annotation du 24/12, point 2 | fond réglementaire | citations du `.tex`, du moteur et des tests |
| R-31 | La limite (i) du trapèze est réécrite : ce qui reste conventionnel est la valeur de trois termes que D(5) laisse indéfinis quand I > J, fixée par la lecture (B), non prescrite. | `architect-approfondi`, `docwriter`, `actuary` (R-1) | 24/12, `d6860c6`, `7c9951b` | ADR 0005, annotation du 24/12, point 4 ; `.tex`, `sec:mw` | fond réglementaire et actuariel | justification du résultat sur trapèze |
| R-32 | La description de la couverture déclarée est présentée comme une demande de l'outil, que le texte n'exige pas, et que l'outil ne recueille ni ne contrôle. | `actuary-approfondi` (R-2), sur CV-8 | 24/12, `a63a2db`, `7c9951b` | `.tex`, date de référence et texte applicable ; B2/`actuary-validation-tex.md` | fond réglementaire | partage entre règlement et exigence de l'outil |
| R-33 | L'écart entre la formule de 2015 et la formule appliquée est présenté comme constat sur trois triangles, non comme résultat général (contre-exemples simulés). | `docwriter`, `actuary-approfondi`, sur CV-5 | 24/12, `1eff30d` | `.tex`, vérification de la MSEP ; B2/`actuary-validation-tex.md` | fond actuariel | portée des chiffres 0,0498 et 0,0507 |
| R-34 | Règle de veille : trois échéances (PDF de fin de branche, avant toute étiquette, 30.1.2027), liste fermée de sources, consignation en commentaire de PR, puis lecture de `regulatory` et issue proposée si fait nouveau. | session, sur CV-11 | 24/12, `368de0e`, `3521ed0` | `CLAUDE.md`, « Contexte » ; ADR 0018 et 0019, annotations du 24/12 | organisation, fond réglementaire | seul garde-fou contre un acte postérieur à 2026/269, le moteur n'ayant pas de borne haute de date |
| R-35 | Quand Légifrance n'est pas accessible, les incréments de la base LEGI de la DILA en tiennent lieu dans la veille. | session | 24 et 26/12 | PR #680, commentaire 8025243423 ; PR #684, commentaire 8088791714 | organisation, fond réglementaire | force probante de la veille sur le code des assurances |
| R-36 | `Version` passe à 4.1.0 en B2 alors que R/ n'y change que par des commentaires, sous condition vérifiée en B6 et confirmée au gel. | session, en exécution de (plan, 1) et (plan, 2) | 24/12, `01246fa` | message de commit ; ADR 0023, annotation du 24/12, point 5 | organisation | numéro porté par plusieurs états de `main` |
| R-37 | Les commentaires du moteur entrent en trois commits `moteur:` au lieu d'un seul prévu au plan. | session | 24/12, `7036ff9`, `dce0ed4`, `275c5a8` | PR #680, corps ; l'écart au plan n'est dit nulle part | organisation, code | lecture du plan de branche |
| R-38 | m-23 (libellé `loi` de Bartels, chaîne enregistrée dans quatre références) est reporté de B2 à B4, avec la régénération de #659. | mainteneur, sur avis d'`architect` et d'`actuary` | 24/12, `4f06768` | § 4, E-24/12 (B3, séance) | organisation, code | contenu des références |
| R-39 | `\dateconsultation` n'est pas déplacée en B2 ni en B6, ces branches n'étant pas des jalons, alors que toutes les sources ont été relues en B2. | session, `docwriter`, par la règle E11 | 24 et 26/12 | PR #680 et #684, commentaires de veille | organisation | date des sources affichée au dossier |

### B3, étiquettes et batterie (PR #681)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| R-40 | Toute la pose passe dans `poser_etiquettes.sh`, en neuf étapes ordonnées ; le premier échec arrête tout, et l'étiquette locale non poussée est retirée. | `coder`, `architect-approfondi`, sur CV-25 | 24/12, `fb19365` | ADR 0021, annotation du 24/12, point 2 | architecture (CI) | seule voie de pose par la CI |
| R-41 | Cinq garde-fous nouveaux : message non vide, `Version` à la cible égale au nom, objet relu octet à octet avant le push, absence de fichier en échec, erreur de lecture d'`origin` jamais prise pour une absence. | `coder`, `architect-approfondi` | 24/12, `fb19365`, `df3b588` | ADR 0021, même annotation, point 3 | architecture (CI) | étiquette de la version à venir |
| R-42 | Une étiquette déjà sur `origin` est laissée telle quelle sans qu'aucun autre contrôle ne lui soit appliqué. | `coder` | 24/12, `fb19365` | ADR 0021, point 2, étape 3 ; `poser_etiquettes.sh` | architecture (CI) | étiquettes existantes, dont l'écart de `v4.0.0` |
| R-43 | L'auteur déclaré de l'étiquette est posé par l'environnement du script, non par la configuration du job. | `coder` | 24/12, `fb19365` | ADR 0021, point 4 | code (CI) | identité des étiquettes |
| R-44 | La voie de repli manuelle est un bloc à coller sous Git Bash, avec les mêmes contrôles ; le script ne sert pas dans ce cas. | `architect-approfondi`, `audit` | 24/12, `df3b588` | ADR 0021, point 6 | organisation | pose à la main au poste |
| R-45 | `etiquettes.yml` est comparé ligne à ligne à une liste figée : toute modification hors du SHA du checkout demande de mettre à jour le test. | `coder`, sur `audit` (m1) | 24/12, `6bd1830` | B3/`audit-corrections.md` ; commentaire du test | code (tests) | évolution du workflow |
| R-46 | L'écart de `v4.0.0` est chiffré à une ligne ; `.github/etiquettes/v4.0.0.txt` sur `main` fait foi, et le contenu de l'erratum est fixé. | `architect-approfondi`, sur CV-26 | 24/12, `df3b588` | ADR 0021, point 7 | organisation | message de la prochaine étiquette |
| R-47 | L1 : au-delà de 1e-6, seule une feuille `bootstrap$stats_boot[k]` est admise ; tout autre tirage arrête la batterie. | mainteneur, sur proposition d'`actuary` | 24/12, `4f06768` | ADR 0006, annotation du 24/12, point 5 ; § 4, E-24/12 (B3, séance) | fond actuariel, code | acceptation sous Windows |
| R-48 | L2 : une statistique discrète au-delà du seuil arrête la batterie. | mainteneur, sur proposition d'`actuary` | 24/12, `4f06768` | même endroit | fond actuariel, code | acceptation sous Windows |
| R-49 | L3 : aucune borne d'ampleur sur la dérive d'une feuille admise ; le script imprime l'écart et le rapport à la distance. | mainteneur, sur proposition d'`actuary` | 24/12, `4f06768` | même endroit | fond actuariel, code | une forte dérive sans franchissement est acceptée |
| R-50 | Le critère est codé en quinze règles (R1 à R15), dont une marge relative de 1e-9 et l'égalité à la statistique observée traitée comme un arrêt. | `actuary` | 24/12, `1a2c7d3` | B3/`actuary-1-critere-windows.md` ; ADR 0006, point 1 (renvoi) | fond actuariel, code | seuils propres au juge |
| R-51 | L'écart et la mesure de chaque ligne sont recalculés sur le `.rds`, avec une tolérance propre ; le classement au-delà du seuil reste fait sur l'écart imprimé. | `actuary` | 24/12, `1a2c7d3` | B3/`actuary-2-relecture-du-script.md`, § 2.2 ; ADR 0006, point 2 | fond actuariel, code | détection d'un relevé faux |
| R-52 | `test_reproductibilite.R` finit par « FIN : n echec(s) », exigée par le juge ; les relevés de JS3 et 3.1.1 en sont exemptés par une liste fermée de SHA, avec une limite dite. | `coder`, `audit` | 24/12, `1a2c7d3` | ADR 0006, point 2 | code (contrat entre scripts) | format de sortie de la batterie |
| R-53 | Un relevé se juge avec les références de son SHA (`--references`), les catalogues restant ceux de l'arbre courant ; l'extrait figé de JS3 n'est pas à reconstruire après B4. | `actuary`, `architect` | 24/12, `4f06768` | ADR 0006, point 3 ; B3/`actuary-2-relecture-du-script.md`, § 3 | code, organisation | relecture d'anciens relevés |
| R-54 | La batterie unitaire complète sous Windows est une seconde condition que le script ne juge pas ; il imprime un rappel, son verdict restant inchangé. | mainteneur (CV-24) ; `architect`, `coder` (séparation) | 24/12, `4f06768`, `6bd1830` | ADR 0006, point 4 ; `README.md` | organisation, code | acceptation de la batterie avant étiquette |
| R-55 | Une seule définition d'une version, dans `CONTEXT.md` : c'est la fusion de la revue qui clôt la version, et l'étiquette désigne ce commit ; 2.1.0 à 3.1.0 et `v4.0.0` sont des exceptions nommées. | `architect-approfondi`, sur CV-4 | 24/12, `df3b588` | `CONTEXT.md`, « Version » ; ADR 0023, annotation du 24/12, points 1 et 2 ; feuille de route, § 8 | organisation | objet étiqueté et relu |
| R-56 | Rang du numéro : majeur si un appel ou un objet valable est refusé, mineur si la version ajoute une capacité, correctif sinon ; règle tirée des précédents. | `architect-approfondi` | 24/12, `df3b588` | ADR 0023, annotation du 24/12, point 4 | organisation | numérotation à venir ; 4.1.0 |
| R-57 | Le refus d'une entrée mal formée ou forgée n'est pas une rupture au sens de cette règle. | `architect-approfondi` | 24/12, `df3b588` | même point, ligne « mineur » | organisation | rang d'un durcissement des contrôles |
| R-58 | Quatre cas de rang et deux cas de moment du relèvement sont laissés sans choix par défaut, à soumettre au mainteneur. | `architect-approfondi` | 24/12, `df3b588` | ADR 0023, points 4 et 5 | organisation | à trancher avant #676 |
| R-59 | Les copies `fk_*` sont comparées en CI, code et commentaires ; le contrôle refuse une cinquième copie par `<-`, `=`, `<<-` ou `assign()`, les autres voies étant déclarées non relevées. | `coder`, `audit` (m2), sur CV-20 | 24/12, `fb67da6`, `68da7bf` | `.claude/rules/moteur.md`, « Fonctions partagées des scripts de mesure » | code (tests) | scripts de calibration et de puissance |

### B6, péréquation, objet antérieur, sous-titres (PR #684)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| R-60 | Visa du refus en XIV-1 (16 cas sur 16, σ_USP rendu puis refus), qui **régularise** un changement en service depuis le 30/11/2026. | mainteneur | 25/12, tableau `e6381bc` | § 4, E-25/12 (B6, visa de #669) ; ADR 0022, annotation du 25/12, point 1 | fond réglementaire, résultat | changement de résultat de la 4.0.0 |
| R-61 | **Q1** : `activite_perequation` admet `"entierement"` et `"en_partie"` ; `FALSE` inchangé, `TRUE` refusé en XIV-1 avec demande de préciser ; second argument, argument nouveau et champ gardé logique sont écartés. | mainteneur, sur avis d'`actuary` | 25/12, PR #684 | § 4, E-25/12 (B6, séance) ; ADR 0024, points 1 et 2, « Options écartées » | architecture (contrat), fond réglementaire | signature de `run_engine()`, objets et trace |
| R-62 | **Q2** : un seul état pour tout le segment ; d'anciennes provisions non soumises font une activité « en partie », refusée aussi en primes. | mainteneur, sur avis d'`actuary` | 25/12 | mêmes endroits | fond réglementaire | refus même là où la formule donnerait 2,7 % |
| R-63 | **Q3** : l'état s'apprécie à la date de référence, avec rappel que les années (« retenues dans le calcul ») relèvent du même régime. | mainteneur ; précision d'`actuary` | 25/12, `a1607a1`, `429ff0f` | mêmes endroits ; ADR 0024, point 1 | fond réglementaire et actuariel | définition de l'état ; exigence de données |
| R-64 | **Q4** : données après effets du système, exigence de l'outil et non du règlement ; « volumes de même définition que le SCR » est précisé en « flux du système traités comme dans la mesure de volume ». | mainteneur ; précision d'`actuary`, dite au mainteneur avec le visa | 25/12, `429ff0f` | § 4, E-25/12 (B6, séance) et (B6, visa de #670) ; ADR 0024, point 1 | fond réglementaire et actuariel | données de l'entreprise ; effet possible supérieur à celui de la déclaration |
| R-65 | **Q5** : réassurance proportionnelle acceptée, mots de l'acte repris sans dire quand elle est « soumise ». | mainteneur, sur avis d'`actuary` | 25/12 | mêmes endroits | fond réglementaire | qualification laissée à l'entreprise |
| R-66 | Le rattachement des paramètres propres de l'art. 149(5) à l'annexe XVII est présenté comme « lecture retenue par l'outil » ; la lecture adverse est écartée par décision, non démentie par le texte ; liste de formulations proscrites opposable à tous les textes. | `regulatory`, `architect-approfondi`, sur CV-10 | 25/12, `61e7ff3`, `a1607a1` | B6/`regulatory-1-lecture-670.md`, § 2.3 et D-5 ; ADR 0024, Contexte et point 8 ; `CONTEXT.md` | fond réglementaire | motivation du σ_USP devant l'ACPR |
| R-67 | Le motif du refus de l'ADR 0022 (« aucune méthode attribuée ») est qualifié d'interprétation présentée comme texte, et remplacé partout. | `regulatory`, `architect-approfondi` | 25/12, `a1607a1` | ADR 0022, annotation du 25/12, point 2 | fond réglementaire | motif restitué par la 4.0.0 |
| R-68 | Activité soumise en partie : refus maintenu, σ saisi compris, comme « choix de périmètre de l'outil » et non « hors du domaine » ; σ′ n'est pas calculé. | mainteneur (CV-10) ; qualification de `regulatory` | 25/12, `4a5ffa7` | ADR 0024, points 2 et 8 | fond réglementaire | motif du refus restitué |
| R-69 | Le barème reste court (G(2)), le facteur NP vaut 1, `cdd_qualifiante` reste exigée en réserve au 30.1.2027, et aucune borne de l'art. 149(2) n'est appliquée à σ_USP. | `regulatory`, `actuary` ; ADR `architect-approfondi` | 25/12, `a1607a1` | ADR 0024, point 5 et énoncé E8 | fond réglementaire | calcul en XIV-1 |
| R-70 | Sous 2026/269, l'écart-type à prendre dans Adjust(NP,s) pour une activité soumise (5,7 % ou 5 %) est laissé ouvert, tant que `cdd_qualifiante = TRUE` est refusé. | `regulatory`, `architect-approfondi` | 25/12, `a1607a1` | ADR 0024, fin des « Écarts et trous » ; ADR 0019, annotation du 25/12, point 4 | fond réglementaire | à trancher si ce refus est levé |
| R-71 | `SYSTEMES_PEREQUATION` reçoit deux colonnes numériques sourcées (0,027 ; 0,05), ce qui renverse « aucune colonne numérique » de l'ADR 0022. | `actuary`, `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 3 ; `.claude/rules/moteur.md` | architecture, fond réglementaire | données réglementaires du moteur |
| R-72 | Exception bornée à « un seul type par entrée » (ADR 0019) : le champ et l'argument sont logiques ou caractère, sans conversion ; ils se lisent par `identical()`, jamais par `isTRUE()`. | `architect-approfondi`, conséquence de Q1 | 25/12, `a1607a1` | ADR 0019, annotation du 25/12 ; ADR 0024, points 2 et 7 ; `README.md` | architecture (contrat) | tout lecteur externe de `res$metadata` |
| R-73 | `engine_valider_declarations()` rend treize éléments, dont `sigma_acte` et `avertissements`, premier élément non bloquant ; une seule fonction interne classe les états. | `actuary`, `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 4 ; ADR 0019, annotation du 25/12 | architecture (contrat) | siège unique des déclarations |
| R-74 | `sigma_acte` n'est pas stocké dans l'objet : la trace le recalcule, aucun champ n'est ajouté, et les sept références restent conformes sans patch. | `architect-approfondi` | 25/12 | ADR 0024, point 7 et « Options écartées » | architecture | relecture d'un objet ; références |
| R-75 | **S-1** : l'avertissement est un texte fixe, sans effet chiffré, contre la spécification d'origine ; il n'est porté que par un résultat `ok = TRUE`. | `architect-approfondi` ; texte validé par `actuary` | 25/12, `429ff0f` | ADR 0024, point 6 et S-1 | architecture, fond actuariel | ce que lit l'utilisateur |
| R-76 | La trace gagne deux lignes conditionnelles (écart-type de l'acte ; effet sur σ_USP au facteur c **retenu**), et la ligne de l'annexe n'affiche jamais 0,027. | `actuary`, `regulatory`, `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 7 et S-3 | fond réglementaire, interface | restitution au dossier |
| R-77 | L'emploi de l'écart-type de l'acte n'est pas une dérogation ; un σ saisi se juge conforme contre la valeur de l'acte. | `actuary`, `regulatory` | 25/12, `4a5ffa7` | ADR 0024, point 7, tableau des dérogations | fond réglementaire | tableau des dérogations |
| R-78 | Le chemin non prudent par déclaration invérifiable est accepté avec protections ; `actuary` révise son avis du 29/11, et tout « test de cohérence » sur σ estimé est écarté. | `actuary-approfondi` ; visa du mainteneur en connaissance | 25/12 | ADR 0024, « Chemin non prudent » et point 6 | fond actuariel | jusqu'à −0,01518 en primes à T = 5 si la déclaration est fausse |
| R-79 | **S-4** : tout texte de fond est une constante du moteur que l'application affiche sans la recopier ; seuls les intitulés des boutons sont du texte d'interface. | `architect-approfondi` | 25/12, `4a5ffa7`, `b54e505` | ADR 0024, points 8 et 9 | architecture, interface | séparation moteur et affichage |
| R-80 | L'application propose trois choix sans présélection et n'envoie plus jamais `TRUE`. | `actuary`, `architect-approfondi` | 25/12, `b54e505` | ADR 0024, point 9 | interface | saisie de la déclaration |
| R-81 | Condition de la 4.1.0 : double référence, objet complet contre la tête d'avant #670, `parametre_final` et trace contre `v4.0.0`, l'objet entier différant déjà de `v4.0.0` depuis B4. | `actuary`, `architect-approfondi` | 25/12, `a1607a1` | ADR 0024, « Condition de la version 4.1.0 » | organisation, architecture | sens de « compatible » ; rang mineur |
| R-82 | Le cas (c) de l'ADR 0023 (« champ qui change de sens ») est jugé non atteint, bien que le type du champ s'élargisse. | `architect-approfondi`, avis d'`actuary` | 25/12, `a1607a1` | ADR 0024, même rubrique | organisation | 4.1.0 et non 5.0.0 |
| R-83 | **S-5** : la CI ne teste la compatibilité 4.0.0 que sur un objet de même forme ; seul le script du tableau, hors CI et obligatoire, la prouve. | `architect-approfondi`, accord d'`actuary` | 25/12, `a1607a1` ; `64304f0` pour #671 | ADR 0024, S-5 | code (tests) | preuve de compatibilité au gel |
| R-84 | **S-6** : le résumé du bandeau replié nomme la déclaration, dans `app.R` seul ; `actuary` jugeait l'existant suffisant, l'affichage déplié n'est pas retenu. | mainteneur, option b d'`app-review` | 25/12, `b54e505` | § 4, E-25/12 (B6, S-6) ; ADR 0024, S-6 | interface | visibilité de l'avertissement |
| R-85 | **Visa des σ_USP de #670** (refus puis 0,1018528021 en primes, 0,1062228021 en réserve n° 1, 0,0271778536 en réserve n° 2, à T = 8). | mainteneur | 25/12, tableau `2d41b4a` | § 4, E-25/12 (B6, visa de #670) ; ADR 0024, « État au 25/12/2026 » | fond réglementaire, résultat | seul σ_USP changé par le plan |
| R-86 | Le code visé entre sur la branche de travail avant la fin de la dernière relecture d'`audit`, la session s'engageant à revenir vers le mainteneur si elle touchait les résultats. | session, dit au mainteneur avec la question de visa | 25/12, `4a5ffa7`, `b54e505` | § 4, E-25/12 (B6, visa de #670), point 4 ; ADR 0024, réserve 2 (levée) | organisation | ordre relecture, visa, report |
| R-87 | Le tableau reporté est régénéré après le visa (mention du visa, 63 cas négatifs au lieu de 60) ; l'équivalence avec le tableau visé tient à l'identité des lignes de résultat et du md5 du moteur. | session, `coder-approfondi`, `architect-approfondi` | 25/12, `2809539`, `4a5ffa7` | ADR 0024, « Tableau reporté et tableau visé » | organisation | pièce versée au dossier |
| R-88 | Le commit `moteur:` de #670 porte une version intermédiaire d'un test d'interface, contre la lettre de la skill, pour garder la CI verte. | `coder-approfondi`, session | 25/12, `4a5ffa7` | B6/`coder-1-670.md`, § 6 ; skill non modifiée | organisation, code | lecture de R-2 et de R-4 |
| R-89 | Tout contrôle d'un script de tableau est un motif nommé d'une fonction de jugement, avec un cas négatif chacun, la comparaison elle-même étant mise à l'épreuve. | `audit` (C1, C1 bis, par Q-79-5), `coder-approfondi` | 25/12, `06dc05a`, `2809539` | B6/`audit-670-leger.md`, `audit-670-relecture.md`, `coder-2-670-reprise.md` ; aucune règle écrite | code (tests), organisation | niveau de preuve des tableaux de visa |
| R-90 | #685 est créée et rattachée à B6, puis étendue à H1 et H2 ; cinq lignes de fermeture, dont quatre comptent au plafond. | mainteneur | 25/12 | § 4, E-25/12 (B6, #685) et (B6, #685, extension) | organisation, interface | extension de périmètre |
| R-91 | Sous-titre de H4 : « indépendance conditionnelle… (lecture de l'outil, non du texte) » ; H1 et H2 : « (lecture de l'outil) » seulement, la proportionnalité et la relation quadratique étant dans le règlement. | `actuary-approfondi` | 25/12, code `82c19d8` | B6/`actuary-2-texte-685.md` ; #685 | fond réglementaire et actuariel, interface | frontière texte et interprétation à l'écran |
| R-92 | #671 : règle « trace réglementaire, rapport figé compris : refus ; aide graphique et champs seulement affichés : tolérance » ; un objet est antérieur au regard d'un champ, non d'un numéro. | mainteneur (CV-28) ; formulation `architect`, `coder` | 26/12, `64304f0` | `CONTEXT.md`, « Objet antérieur » ; ADR 0022, annotation du 26/12 | architecture (contrat) | relecture d'objets 2.1.0 à 3.1.0 |
| R-93 | Un siège unique (`.engine_champ_trace()`) sépare « absent » (objet antérieur) et « invalide » (objet altéré) ; seuls les champs ajoutés après coup sont couverts, `metadata$T` et le barème gardant leur ancien message. | `coder`, relu par `audit` | 26/12, `64304f0` | message de commit ; B6/`coder-4-685-671.md`, `audit-685-671-leger.md` | architecture, code | messages de la trace |
| R-94 | `n_fournies` est lu par son nom exact, sans correspondance partielle : un refus change dans un cas construit seulement. | `coder` ; mineur M-1 d'`audit` | 26/12, `64304f0` | message de commit | code | acceptation d'un objet altéré |
| R-95 | Le tableau de #670 est relancé sur le moteur de #671 ; le visa est tenu pour valable sans nouvelle demande, aucune ligne de résultat ne changeant. | session, `architect` | 26/12, `64304f0` | feuille de route, § 3, « B6 au 26/12/2026 » ; PR #684 | organisation | portée d'un visa après un changement du moteur |
| R-96 | La rédaction de l'ADR 0024 sur Fable et ses relances bornées comptent pour une seule consultation (1 sur 3). | session, `architect-approfondi` | 25/12 | feuille de route, § 3, « B6 au 25/12/2026, arrêt 3 » ; PR #684 | organisation | décompte du plafond de `routage.md`, § 5.2 |
| R-97 | `.tex` : si l'historique mêle deux régimes, les années antérieures sont à écarter, avec justification ; si moins de cinq années en relèvent, l'exigence ne peut pas être tenue. | `docwriter`, `actuary-approfondi` (A-1), contrôle de `regulatory` | 26/12, `c51ced9`, `4d0ef7c` | `.tex`, « Activités soumises à un système de péréquation » ; B6/`actuary-5-validation-tex.md` | fond actuariel et réglementaire | exigence de données dite au dossier, plus précise que Q3 |
| R-98 | Le PDF de fin de branche de B6 est produit alors qu'une source de veille (avis de conformité de l'ACPR) n'était pas consultable, signalée comme telle. | session | 26/12, `e652906` | PR #684, commentaire 8088791714 ; `docs/handoff.md` | organisation, fond réglementaire | lecture de la règle de veille |
| R-99 | `claude/regeneration-670`, consommée, est gardée après la fusion, parce qu'elle seule porte le commit du tableau visé, contre la règle de suppression immédiate. | session (proposition) ; sort laissé au mainteneur | 26/12 | ADR 0024, réserve 3 ; `docs/handoff.md` | organisation | preuve du visa |
| R-100 | #686 (aide de saisie de la réserve n° 1, y_t) est créée hors de B6 et non rattachée au plan. | mainteneur | 26/12 | feuille de route, § 5, complément du 26/12 ; absente du § 4 | organisation, interface | entrée au plan à décider |

### Après B6 (PR #687)

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| R-101 | Le handoff est versé dans un fichier, `docs/handoff.md`, par une branche et une PR qui ne sont pas une branche de travail, faute de PR ouverte. | mainteneur (instruction expresse) | 26/12, `df9f434` | PR #687 ; en-tête du fichier | organisation | forme du handoff, que `CLAUDE.md` et l'ADR 0023 disent en commentaire de PR |

**Total : 101 décisions**, R-1 à R-101 (B1 : 21 ; B2 et #642 : 18 ; B3 : 20 ; B6 : 41 ; #687 : 1).

## 3. Signalements, sans jugement

**Décisions qui changent un résultat ou un refus** : R-60, R-68, R-85 ; R-94, dans un cas construit.

**Points réglementaires ouverts ou reposant sur une lecture**
- R-66 : la lecture adverse n'est pas démentie par le texte ; les orientations de l'AEAPP, la consultation CP-14-060 et les sources néerlandaises n'ont pas été consultées sur ce point (ADR 0024, « Limites connues »).
- R-70 : deux lectures de l'écart-type dans Adjust(NP,s).
- R-26 : formules des sections E, F1, F2 et de l'annexe XVIII non relues au rendu ; je suis l'auteur de l'attestation.
- R-64 : le mainteneur a décidé sous les mots « volume défini comme dans le SCR » ; la précision lui a été donnée avec la question de visa.
- R-98 : dernier relevé de l'avis de l'ACPR, 25/12/2026.

**Consignation**
- Visas de #669 et #670 : connus par les seules transcriptions de la session ; le handoff du 26/12 ne trouve aucune reconfirmation dans la PR #684.
- « Nulle part » ou hors d'un document durable : R-37 (écart au plan) ; R-35 et R-39 (commentaires de PR) ; R-88 et R-89 (rapports de B6, sans règle) ; R-100 (absente du § 4).
- La feuille de route s'arrête avant la fusion de B6 : case B6 non cochée, pas de ligne #684 au § 6, version encore « en correction » au § 8. Le handoff l'annonce comme premier acte d'`architect`.

**Écarts possibles entre règles et pratique, à examiner**
- R-101 : `docs/handoff.md` existe à nouveau, alors que l'ADR 0023 (écarts 1 à 3) et la procédure le disent absent.
- R-99 : la skill et l'ADR 0007 demandent de supprimer la branche éphémère aussitôt.
- R-88 : la skill dit de sortir les tests d'interface du commit `moteur:`.
- CI « verte à chaque commit » : `82c19d8` et `64304f0` ont été poussés avec `3485132` et n'ont pas d'exécution propre (`audit-revue-finale.md` de B6). La règle de `CLAUDE.md` vise les issues à résultat changé.
- R-39 : la fiche `docwriter` et `CONVENTIONS.md` (E11) ne déplacent `\dateconsultation` qu'aux jalons, dont l'ADR 0021 dit qu'aucun n'est plus prévu ; question proposée avec #678.
- R-24 : `routage.md` fixe la valeur 1 000 000, le contrôle ne porte que sur la présence.

**Jamais exécuté en conditions réelles**
- `poser_etiquettes.sh` sur GitHub ; voie de repli sous Git Bash ; `juger_batterie_windows.R` et batterie unitaire complète sous Windows (R-40, R-44, R-54).

**Conditions à revérifier au gel**
- R-36, R-56, R-81, R-82 : numéro 4.1.0. Le mainteneur l'a gardé en B4 malgré un verdict changé (§ 4, E-24/12 (B4, séance), lot `actuary`).
- R-95 : le tableau de #670 ne vaut que pour `R/engine.R` au md5 `028bd6e0…` ; la phrase « visa accordé » est écrite en dur dans son script (handoff du 25/12).

**Décisions prises contre un avis**
- R-84 : `actuary` jugeait l'existant suffisant. R-78 : avis d'`actuary` du 29/11 révisé par lui-même. Le principe de #670 (CV-10) l'a été contre l'avis de `regulatory`, à la revue précédente.

**Hors du diff relu** : l'accord du 26/12/2026 sur #677 (session cloud, deux segments de 2 h au plus) est postérieur à `568f802` ; il est noté dans `docs/revue-de-version.md`, rubrique 1, et n'est pas numéroté ici.

**Recouvrements probables, pour la réunion des listes** : R-40 à R-45, R-50 à R-53, R-59, R-71 à R-76, R-83, R-89, R-93 et R-94 avec `coder-approfondi` ; R-31 à R-33, R-91 et R-97 avec `actuary-approfondi` (diff du `.tex`, `CONTEXT.md`).

**Indépendance** : la fiche `regulatory` a rendu les lectures à l'origine de R-26 à R-28, R-66 à R-70, R-76 et R-77. Un regard d'`actuary` ou d'`architect` sur ces lignes à l'étape 4 éviterait qu'elle ne se relise seule.

## 4. Retour

- **Statut** : `complet` sur les sources du lot, sous les lectures partielles de la rubrique 1.
- **Résultat** : 101 décisions recensées, aucune jugée.
- **Preuves** : consignations relevées dans les fichiers à `568f802`, les messages de commit et l'export ; faits rapportés par un agent repris tels quels, non recontrôlés. Aucune batterie ni script R exécuté.
- **Informations manquantes** : texte des questions de séance ; audits légers de B3 non versés ; #673 à #678 et #686.
- **Décisions non résolues** : aucune prise ici ; points ouverts à la rubrique 3.
- **Écritures** : ce rapport seul ; rien dans le dépôt ni sur GitHub.
- **Prochaine action recommandée** : réunion des trois listes par la session, puis étape 3.
