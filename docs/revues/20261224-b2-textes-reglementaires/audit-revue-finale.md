# Revue finale complète de B2, textes réglementaires (PR #680)

Rédigée par l'agent `audit` (IA), le 24/12/2026, en lecture seule.

**Tête relue** : `a63a2dbf7a4cb27610f78b7fb2bc8adc8756d372` (locale et distante, identiques en début et en fin de revue). Base `9fb02c8`, 14 commits.

## Verdict : conforme avec réserves

**Aucun constat bloquant ni majeur ; trois mineurs et une question à `regulatory`.** Aucun résultat ne change : code exécutable identique, sept références reproduites sans écart. La CI de la tête est verte.

Il reste avant la sortie du brouillon :
- cocher la tranche B2 de #672 (F-1) ;
- décider des mineurs F-2 et F-3, et de ceux des deux relectures du `.tex` ;
- commiter le PDF en dernier, puis lire sa CI.

## Suite de l'audit léger

| Constat | Suite | Preuve |
|---|---|---|
| A-1, commentaire m-2 | **résolu** (`dce0ed4`) | `R/engine.R:14304-14318` dit « exactement ou a l'arrondi machine pres (T1, T0) », « trois triangles de la mesure » et « p de la famille alpha » ; `parse()` identique. `actuary` y ajoute une réserve de source (son R-4), que je ne rejuge pas |
| A-2, question 2580 | **résolu** (`3521ed0`) | `CLAUDE.md:14` : « question 2580 de l'AEAPP et avis de conformité de l'ACPR à ces orientations » |
| A-3, m-23 | **consigné** dans le corps de la PR, en attente du mainteneur | `docs/feuille-de-route.md` ne le mentionne pas : voir F-2 |
| A-4, `autoCompactWindow` | **résolu pour les trois rôles dédoublés** (`3521ed0`) | champ retiré de `coder.md`, `actuary.md` ou `architect.md` en copie : code 1 chaque fois. Reste F-3 |

## Constats mineurs

**F-1. La tranche B2 de #672 n'est pas cochée.** Issue #672, section B2.
- **Attendu** : « avant la sortie du brouillon de chaque branche, les cases de sa tranche sont cochées avec leur SHA, ce que sa revue finale vérifie ».
- **Preuve** : les six cases sont encore `[ ]` (`gh api …/issues/672`). Les six corrections sont pourtant faites et vérifiées dans le diff :

| Case | Commit | Contrôle |
|---|---|---|
| m-7 | `d6860c6` | ADR 0005, l. 314 et annotation du 24/12 ; `binom.test(218, 2000)` rejoué : [0,095673 ; 0,123485] |
| m-31 | `7036ff9` | « 7,25 a 10 % » ; 29/400 = 0,0725 |
| m-50 | `bc3b25a` | « annexe I, point 1), p. 18 » (`.tex:2959`) |
| m-51 | `bc3b25a` | deux entrées ajoutées aux textes réglementaires |
| m-52 | `7036ff9` | en-tête du moteur : sections B, C et D |
| m-53 | `7036ff9` | « Version en vigueur » remplacé par la règle selon la date |

- **Correction** : cocher les six cases avec ces SHA. Noter aussi dans #672 que les commentaires de m-2 (`7036ff9`, `dce0ed4`) et de m-11 (`7036ff9`) sont faits, et que m-23 est reporté à la branche que choisira le mainteneur.

**F-2. La feuille de route donne encore l'attestation de `regulatory` comme à faire.** `docs/feuille-de-route.md:189` et `:9359`.
- **Preuve** : l. 189, « Suite : commentaires du moteur et des tests, `Version`, attestation de `regulatory`, document, revue finale » ; l. 9359, « reste l'attestation de `regulatory` sur les passages cités ». Elle est versée depuis `c146942`. L'ADR 0019 a reçu son complément en `a05e08f`, pas la feuille de route.
- **Autre manque** : `grep m-23 docs/feuille-de-route.md` ne rend rien. Le report de m-23 change la répartition du plan (l. 5336 et suivantes) et n'est écrit que dans la PR.
- **Correction** : un complément daté d'une phrase à chacune des deux lignes, et le report de m-23 dans la fiche du plan une fois tranché. `architect` peut le faire avant le PDF, ou à la consignation de fin de branche.

**F-3. Quatre fiches de base restent hors du contrôle de `autoCompactWindow`.** `.claude/outils/fiches_jumelles.sh`, `controler_base()`, appelée sur les seuls `ROLES`.
- **Preuve** : en copie, champ retiré d'`audit.md` ; `--verifier` rend 0. `app-review`, `docwriter` et `regulatory` ne sont pas dans `ROLES` non plus.
- **Portée** : `docs/agents/routage.md:28` dit le champ présent « dans chaque fiche de base ». C'est vrai aujourd'hui (10 sur 10), mais la CI ne le garantit que pour trois rôles. Le README de la revue écrit A-4 « corrigé » sans cette limite.
- **Correction** : facultative. À écarter sous « Constats mineurs écartés (ADR 0018) », ou boucle de contrôle sur toutes les fiches.

**Tri ADR 0018.** Les trois constats sont dans le périmètre de la branche ; aucun critère G ni E1 à E6.

## Question à `regulatory` (sans constat)

`.tex:2553-2557` écrit que les articles 149 et 218 à 220 et les annexes sont identiques, et que « les articles 117 et 148 y diffèrent ». L'attestation (§ 1) et l'ADR 0019 ajoutent que **les articles 31, 210 et 211**, eux aussi cités par le `.tex`, changent dans la consolidation de 2027, sans effet sur un calcul. Le document s'appuie sur les articles 209 à 211 pour « prise en compte comme technique d'atténuation du risque » (l. 2707-2714). Faut-il le dire en une phrase ? Le contrôle final versé ne traite pas ce point.

Aucune question de méthode pour `actuary`.

## Critères d'acceptation

| Issue | État |
|---|---|
| #650 | tenu. sha256 du PDF `05c52046…7736`. Les mentions restantes « acte non identifié » sont dans l'ADR 0005, chacune annotée du 24/12, dans le suivi documentaire (texte retiré, cité) ou dans des documents datés. `parse()` et références identiques. `Version` 4.1.0 par un commit propre, message conforme |
| #651 | tenu. Remesuré : libellé de 2015 rapporté à `msep_matrice`, +49,04, +15,11 et +55,26 % ; transcription fautive, −27,01, −43,76 et −22,27 % ; σ_USP 0,049776 et 0,050715. Anomalie de borne ajoutée à la liste et après la formule |
| #652 | tenu. Phrase présente (`.tex:2717-2719`), lecture « traité commun admis » inchangée |
| #653 | tenu. Consolidation versée avec adresse, date et sha256 `09ed8907…5241` ; règle par date dans `CLAUDE.md`, la fiche `regulatory` et `R/engine.R` ; attestation versée ; sonde tracée dans la PR |
| #654 | tenu. Quand, sources, consignation, 30.1.2027 et « avant toute étiquette » présents ; aucune occurrence de #463 ne la présente comme veille active ; sonde de `docwriter` tracée ; première veille consignée (commentaire 8025243423) |
| #672, tranche B2 | corrections faites, cases à cocher (F-1) |

## Cohérence

- **Règle par date** : même coupure (jusqu'au 29.1.2027, à partir du 30.1.2027) dans `CLAUDE.md`, la fiche `regulatory`, `R/engine.R`, l'ADR 0019, le `.tex` (l. 2549 et 22109) et `TEXTES_APPLICABLES`.
- **Acte 2016/467** : même citation (annexe I, point 2), JO L 85 du 1.4.2016, p. 18) dans l'ADR 0005, `CLAUDE.md`, les commentaires du moteur et des tests, le `.tex` et le suivi. Le point 1) n'est employé que pour B(2)(c)-(d).
- **Limite (i) du trapèze** : ADR 0005 (annotation du 24/12, point 4), `.tex:16500` et `III-M.md` disent la même chose.
- **Suivi documentaire** : les textes retirés sont cités sous leur `\label` ; `\versiondoc` 5.4 et `\datedoc` consignés dans `IV.md`.
- **Écart connu, attribué à B5** : `.tex:1370` garde « presque sûrement » (m-11) alors que le moteur et le test disent « en probabilité ».
- **Contrôles nouveaux** : aucune assertion de test ajoutée ou modifiée. Seul `requis` de `fiches_jumelles.sh` l'est ; ses cas négatifs échouent bien. Aucun `detail` ni `reference` du registre des tests modifié.

## Contrôles exécutés (sur une extraction de la tête, hors du dépôt)

| Contrôle | Résultat |
|---|---|
| `parse(keep.source = FALSE)` contre `9fb02c8` | 354 fichiers R sur 354 identiques, dont `R/engine.R` (484 expressions) ; seuls ajouts : deux scripts versés avec l'attestation. Cas négatif (`FACTEUR_B_MAX_MW` à 26) : `FALSE` |
| `tests/reference/` | identique octet pour octet |
| `test_reproductibilite.R` | code 0, 7 cas conformes, 0 feuille non strictement identique |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| Compilation du `.tex`, puis `controle_doc_nd.R --bloquant` | 4 passes, code 0, 490 pages, 0 référence indéfinie ; contrôle : code 0, 0 occurrence de la liste A, 0 fiche au-delà du plafond, 0 débordement en violation (une `\vbox` de 1,28 pt en avertissement) |
| Tests des fichiers touchés | `test_calibration` 120/120, `test_dw_limite_rho` 20/20, `test_merz_wuthrich` 112/112, `test_controle_doc_nd` 345/345 |
| Batterie unitaire entière | non rejouée ici : lue dans la CI de la tête, trois lots verts |
| `fiches_jumelles.sh --verifier` | code 0 ; valeur changée ou champ retiré dans un rôle dédoublé : code 1 |
| Messages de commit | aucun mot-clé de fermeture suivi d'un numéro sur 14 messages ; témoin positif détecté ; auteur `Claude <noreply@anthropic.com>` partout |

Scénarios adverses sur les données : sans objet, aucune expression du moteur ne change. Les cas au bord, à δ̂ intérieur, Merz-Wüthrich carré et trapèze sont couverts par les sept références.

## CI par commit

| Tête poussée | Run CI | Résultat |
|---|---|---|
| `3585335` | 51534279254 | vert |
| `368de0e` | 51534477319 | vert |
| `01246fa` | 51535617119 | vert, tests du moteur compris |
| `f55a33c` | 51537204324 | **annulé** par la poussée suivante ; les lots unitaires n'ont pas fini, et le job de synthèse « Tests du moteur » s'affiche en échec pour cette raison |
| `a63a2db` | 51537899050 | vert : trois lots unitaires, reproductibilité et concordance, compilation LaTeX, témoin openxlsx |

Les autres commits n'ont pas de run propre, étant poussés en groupe. J'ai donc rejoué hors du dépôt :
- `parse()` identique à la base sur `7036ff9` et `dce0ed4` ;
- concordance, compilation et contrôle ND à 0 sur `dce0ed4`, `bc3b25a` et `1eff30d` ;
- `--verifier` à 0 sur `6ce8d92`, `d6860c6`, `c146942`, `3521ed0` et `a05e08f`, qui ne touchent ni `R/`, ni `tests/`, ni le `.tex`.

## Limites

- Fond réglementaire et statistique du `.tex` non rejugé. Pendant ma revue, `regulatory-controle-final.md` et `actuary-validation-tex.md` sont apparus dans l'arbre, non commités : je n'en ai lu que les verdicts et les titres de constats.
- PDF non recompilé dans le dépôt, comme prévu ; le job « PDF invariant » est sauté tant que la PR est en brouillon.
- Toute correction postérieure à `a63a2db`, dont un rappel de `docwriter`, est à revoir sur son diff.
- Je n'ai rien écrit dans le dépôt.
