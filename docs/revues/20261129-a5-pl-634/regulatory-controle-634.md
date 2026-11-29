# Contrôle de conformité de l'implémentation de #634 (art. 149, systèmes de péréquation) : créneau A5, étape 2

*Rapport de l'agent `regulatory` (IA), 29/11/2026, versé intégralement par la session principale. Lecture seule : l'agent n'a écrit aucun fichier, aucune issue, aucun commentaire, aucun commit.*

**Ce que j'ai contrôlé**
- L'état commité `e42c2fe`, diff `3b0c5af..e42c2fe` (`fa83766` `moteur:`, `9f4df42` `app:`, `e42c2fe` `tests:`).
- `R/engine.R` lu par `git show e42c2fe:R/engine.R`, et non dans l'arbre de travail, où une relance est en cours.

**Mes sources**
- Art. 149 du consolidé du 14.11.2024. J'ai relu ici la prose des § 1 à 3, partie extraite du xhtml.
- Pour les formules σ′ et les § 4 et 5, je reprends ma lecture en rendu graphique (`regulatory-lecture-634.md`, § 2.1 : JOUE L 12, p. 94-96). Je ne les ai pas relues dans cette passe.
- Règlement d'exécution (UE) 2015/2013, relu ce jour en entier sur Cellar (xhtml du JO L 295 du 12.11.2015, p. 9). Le WebFetch d'EUR-Lex a rendu une page vide.
- ADR 0022 et l'avis d'`actuary`.

**Évaluation par `Rscript`**
- Le moteur à `e42c2fe` a été chargé par `charger_moteur()`.
- J'ai appelé `engine_valider_declarations()` sur trois méthodes × deux textes, sur XIV-2 à XIV-4, II-1, sans segment et sans date.

## 1. Matrice de conformité

| N° | Texte | Code (`e42c2fe`) | Verdict |
|---|---|---|---|
| 1 | Règl. d'exéc. 2015/2013, considérant 2 : seule la Zorgverzekeringswet (*basisverzekering*), Pays-Bas | `SYSTEMES_PEREQUATION$systeme` = « Pays-Bas, Zorgverzekeringswet (basisverzekering) » | **conforme** |
| 2 | Même acte, art. 1er : « assurance frais médicaux et la réassurance proportionnelle y afférente » | ligne `annexe = "XIV"`, `segment = 1L`. `ANNEXE_XIV` l. 146-156 : segment 1 = « Frais medicaux et reass. proportionnelle », LoB 1 et 13 | **conforme**. XIV-2 et XIV-3 sont exclus, car l'acte ne fixe aucune valeur pour eux (art. 149(3)-(4) non déclenché). XIV-4 est exclu, car il est hors du § 2 et hors de l'acte. |
| 3 | Même acte, art. 2 : entrée en vigueur « le vingtième jour suivant celui de sa publication », publication le 12.11.2015. Aucune date d'application distincte. | `applicable_du = "2015-12-02"` | **conforme**. J'ai refait le calcul : 12.11 + 20 jours = 2.12.2015. |
| 4 | Même acte, art. 1er a) et b) : 2,7 % (primes en santé non-SLT), 5 % (réserve en santé non-SLT) | ces valeurs ne figurent que dans le commentaire de la table et dans le message de refus ; la table n'a aucune colonne numérique | **conforme**, et cohérent avec la lecture (a″) : aucune valeur de l'acte n'entre dans un calcul |
| 5 | Sources citées en commentaire de la table : JO L 295 du 12.11.2015, p. 9 ; considérant 2, art. 1er et 2 ; art. 149 § 3 à 5, JOUE L 12, p. 94-96 ; texte non modifié par 2026/269 | l. 212-243 | **conforme** |
| 6 | Art. 149(3)-(4), substitution « en lieu et place », et σ′ pondéré par les volumes pour une activité soumise en partie | commentaire de la table : « remplace l'ecart type de l'annexe XIV par celui de l'acte (moyenne ponderee par les volumes pour une activite soumise en partie) » | **conforme** |
| 7 | Art. 149(5) : renvoi à l'« article 104, paragraphe 7 » de la directive | commentaire de la table, en-tête du moteur, message TRUE | **conforme**. L'affirmation « ni l'art. 220 ni l'annexe XVII n'attribuent de méthode » est exacte sur la lettre : l'art. 220(1) ne vise que des points de l'art. 218, et A(2) ne connaît que les segments des annexes. |
| 8 | Art. 149(3) : « acte d'exécution adopté en vertu de l'article 109 bis, paragraphe 4 » | en-tête « LIMITE DE PERIMETRE », commentaire de la table, documentation de l'argument | **conforme**. Le mot « désigné » n'est ni celui de l'art. 149 ni celui de l'acte, qui « précise » des écarts-types. Il traduit fidèlement le considérant 2 (un seul système retenu) et c'est le libellé confirmé (P-2) : je ne le compte pas comme écart. |
| 9 | Message de refus pour `TRUE` | voir § 2 | **conforme**. Il cite art. 149 § 3 et 4, puis § 5, le règlement 2015/2013, 2,7 % et 5 %, les Pays-Bas. « Pour ces activites » vise bien les activités soumises, pour lesquelles l'écart-type de l'acte s'applique. |
| 10 | Message d'absence, au regard de l'art. 149(3), second alinéa, et (4), second alinéa | « une activite soumise, en tout ou en partie, au systeme […] a pour parametre standard l'ecart type de cet acte, non celui de l'annexe XIV (art. 149, paragraphes 3 et 4 […]) » | **écart (mineur)**, voir constat R-1 : pour une activité soumise en partie, le paramètre standard du segment est σ′, et non l'écart-type de l'acte |
| 11 | `LIBELLE_ACTIVITE_PEREQUATION` | « activite du segment 1 de l'annexe XIV (frais medicaux) soumise, en tout ou en partie, […] designe par le reglement d'execution (UE) 2015/2013 (a ce jour, le seul systeme designe est celui des Pays-Bas, Zorgverzekeringswet) » | **conforme** : segment, acte et système sont exacts ; « en tout ou en partie » vient de l'art. 149(3), second alinéa (P-1). Le même libellé est affiché par l'application, à côté du titre du choix « (declaration, art. 149) ». |
| 12 | En-tête « LIMITE DE PERIMETRE » (l. 81-90) | XIV-1, Pays-Bas, trois méthodes, refus sur `TRUE` comme sur l'absence, σ saisi compris ; déclaration invérifiable ; limite P-6 | **conforme** au texte et à l'ADR 0022 |
| 13 | Ligne d'`engine_parametre_standard()` | « Activite soumise a un systeme de perequation (art. 149) » ; effet « exigee pour ce segment : sigma de l'annexe XIV » (XIV-1, `FALSE`), « sans effet hors du segment 1 de l'annexe XIV », « sans effet : aucun segment designe » | **conforme**. Si l'activité n'est pas soumise, l'art. 149 ne s'applique pas et la valeur réglementaire est celle de l'annexe XIV. Si un σ est saisi, c'est la ligne « sigma réglementaire » qui suit qui porte la valeur : il n'y a pas d'ambiguïté. |
| 14 | Périmètre de la règle : XIV-1 seul | `perequation_requise` est TRUE en XIV-1 seul (mesuré : XIV-2 à XIV-4, II-1 et « sans segment » rendent `ok = TRUE` avec `TRUE` déclaré, déclaration consignée sans effet) | **conforme** à ma lecture § 3 |
| 15 | Trois méthodes, deux textes applicables | mesuré : `premium`, `reserve1`, `reserve2` × dates du 31.12.2026 (2019/981) et du 31.12.2027 (2026/269) → `ok = FALSE`, `perequation_requise = TRUE`, un motif | **conforme**. L'art. 149 n'est pas modifié par 2026/269. La méthode n° 2 est couverte, puisque D(4)(d) l'est comme C(4)(e). |
| 16 | La règle ne dépend pas de la date sur le domaine | aucune date dans la règle ; un test vérifie que `applicable_du` ≤ min(`TEXTES_APPLICABLES$applicable_du`), soit 2015-12-02 ≤ 2020-01-01. Date absente et déclaration absente donnent deux motifs (mesuré). | **conforme** : l'acte est en vigueur depuis le 2.12.2015, avant la borne du 1.1.2020 |
| 17 | σ standard saisi compris (ADR 0022, décision) | la règle est évaluée avant la valeur standard, dans `engine_valider_declarations()`. Tests : `sigma_standard = 0.027` avec `TRUE`, et `0.05` sans déclaration, sont refusés | **conforme** |
| 18 | Art. 149, en général : rien ne le contredit et rien ne lui est prêté à tort | aucun commentaire ni message ne lui attribue de méthode, de valeur ou de date qu'il ne contient pas. Les § 1 et 2 (séparation, exigences sur σ_HRES) ne sont pas invoqués, à juste titre. | **conforme**, sous la réserve R-1 |
| 19 | `engine_derogations()` : restitution « valeur réglementaire » et « conforme » | un résultat `ok` en XIV-1 déclaré soumis n'existe plus (refus en amont). Un objet forgé qui porterait `activite_perequation = TRUE` fait échouer `.engine_trace_sigma()` par `stop()`. Sans segment, `valeur_reglementaire` et `conforme` valent NA. | **conforme** : la restitution trompeuse « 0,05, conforme = FALSE » d'un σ saisi à 0,027 a disparu pour les entrées admises. Il reste la limite d'une déclaration `FALSE` faite à tort : la déclaration n'est pas vérifiable, c'est une limite documentée de l'ADR 0022, sans effet sur le sens de l'erreur, qui reste prudent. |
| 20 | Application (`9f4df42`), du seul point de vue du texte | choix Oui / Non sans présélection, montré quand `perequation_requise` est vrai ; libellé repris du moteur | **conforme** : aucune règle réglementaire n'est recopiée dans l'application |

## 2. Constats

| N° | Emplacement | Constat | Gravité | Périmètre |
|---|---|---|---|---|
| R-1 | `R/engine.R` à `e42c2fe`, `engine_valider_declarations()`, message d'absence (bloc « Systeme de perequation », `is.null(activite_perequation)`) | **Le message est faux pour une activité soumise en partie.** Il dit : « une activite soumise, en tout ou en partie, […] a pour parametre standard l'ecart type de cet acte, non celui de l'annexe XIV (art. 149, paragraphes 3 et 4 […]) ». Or, quand « une partie seulement des activités […] dans un segment s est soumise », l'art. 149(3), second alinéa, impose pour le segment σ′(prem,s). C'est une moyenne pondérée par les volumes de σ(prem,s) de l'annexe XIV et de σ(prem,s,HRES). Il en va de même en réserve avec σ′(res,s), art. 149(4), second alinéa (formules lues en rendu graphique, JOUE L 12, p. 95-96). Pour l'activité soumise en partie, le message prête donc au § 3 et au § 4 une valeur qu'ils ne prescrivent pas. Le commentaire de la table, lui, est exact. | **mineur** : aucun effet sur σ_USP, sur un verdict ou sur le refus | **dans le périmètre** (#634, branche A5) : à corriger avant le passage de `docwriter`, qui reprendra le message dans `sec:segments` |

Texte proposé pour R-1, sans accents comme les messages existants : « … a pour parametre standard l'ecart type de cet acte, ou, pour une activite soumise en partie seulement, la moyenne ponderee par les volumes de l'art. 149, paragraphes 3 et 4, second alinea, non la seule valeur de l'annexe XIV (…) ».

Une variante plus courte suffit aussi : « a pour parametre standard un ecart type determine selon l'art. 149, paragraphes 3 et 4, du reglement delegue (UE) 2015/35, non celui de l'annexe XIV ». Elle ne casse pas les `grepl` des tests (« art. 149, paragraphes 3 et 4 », « 2015/2013 », « declarer TRUE ou FALSE »).

**Informations, sans constat**
- **I-1. Message `TRUE` et libellé figés sur l'unique ligne de la table** (« systeme des Pays-Bas », 2015/2013, 2,7 % et 5 %). Le commentaire de la table l'annonce (« une ligne ajoutee demande de revoir ce message »). C'est exact aujourd'hui. Pas d'écart réglementaire.
- **I-2. `applicable_du` vaut l'entrée en vigueur de l'acte (2.12.2015).** L'application effective de Solvabilité II commence au 1.1.2016. C'est sans effet : les deux dates précèdent la borne du domaine (1.1.2020).
- **I-3. « Désigné » est un mot d'usage, pas du texte** (voir ligne 8 de la matrice). Fidèle au considérant 2, confirmé par P-2.
- **I-4. Anomalie de l'art. 149(4), second alinéa** (« primes » pour « réserve », C-7 de ma lecture). Les messages du moteur emploient correctement « reserve ». Il reste à la documenter au `.tex` par `docwriter` (étape 4), sans effet sur le code.

**Hors périmètre** : aucun constat ; aucun critère de l'ADR 0018 à appliquer.

## 3. Verdict global

**Conforme, avec une réserve mineure dans le périmètre (R-1).**
- La table `SYSTEMES_PEREQUATION` et sa source sont exactes : acte, JO, page, considérant 2, art. 1er et 2, date du 2.12.2015, XIV-1, Pays-Bas.
- Le périmètre de la règle correspond à ma lecture et à l'ADR 0022 : XIV-1 seul, trois méthodes, deux textes, pas de dépendance à la date, σ saisi compris.
- Les citations d'articles et de paragraphes sont exactes, tout comme 2,7 % et 5 %, « en tout ou en partie » et « réassurance proportionnelle y afférente ».
- Aucune affirmation ne contredit l'art. 149 ni ne lui prête ce qu'il ne dit pas, sauf la phrase du message d'absence pour l'activité soumise en partie (R-1).
- La restitution d'`engine_derogations()` n'est plus trompeuse pour une activité soumise, puisque le calcul est refusé en amont.

Aucune issue n'est proposée : R-1 relève de #634, qui est ouverte et dans le périmètre de la branche. Je recommande de le corriger avant la passe de `docwriter`, puis de me renvoyer le diff pour un contrôle sur ce seul message.

## 4. Fichiers
- `R/engine.R` (état `e42c2fe`) : en-tête l. 81-90 ; `SYSTEMES_PEREQUATION` l. 212-251 ; `LIBELLE_ACTIVITE_PEREQUATION` ; `engine_valider_declarations()`, bloc « Systeme de perequation » ; `usp_parametre_standard()` ; `engine_parametre_standard()` ; `engine_derogations()` l. 19724 et suivantes.
- `app.R` (`9f4df42`).
- `tests/unitaires/test_perequation.R` (`e42c2fe`).
- `docs/adr/0022-declaration-de-perequation-refus-hors-domaine-en-xiv-1.md` ; `docs/revues/20261129-a5-pl-634/regulatory-lecture-634.md`.

Source externe : [Règlement d'exécution (UE) 2015/2013, Cellar, xhtml FR](https://publications.europa.eu/resource/celex/32015R2013) (consulté le 29/11/2026).

## 5. Contrôle de la correction R-1 (29/11/2026, sur le diff de la relance ciblée, commité en `0e0005a`)

*Complément de l'agent `regulatory` (IA), lecture seule, versé par la session principale.*

- **Message d'absence d'`engine_valider_declarations()` : conforme.** Juste dans les deux cas de l'art. 149, § 3 et § 4 (JOUE L 12, p. 95-96) : activité entièrement soumise, écart-type de l'acte (règlement d'exécution (UE) 2015/2013, art. 1er) ; activité soumise en partie seulement, σ′, moyenne pondérée par les volumes des activités soumises et non soumises. Ne pas dire que la composante des activités soumises vaut la valeur de l'acte est correct, et même préférable : le texte dit seulement que σ(·,s,HRES) est « calculé conformément au paragraphe 2 » (sous-question b3, que la lecture (a″) n'a pas à trancher). « Non la seule valeur de l'annexe XIV » est exact.
- **Commentaire de `SYSTEMES_PEREQUATION`, l. ~219-220 : conforme**, pas de reprise nécessaire (il ne dit pas ce qui compose la moyenne).
- **Commentaire des l. 224-226 : exact.**
- Les fragments testés restent dans le message.

**Verdict : conforme. R-1 est levé ; le verdict global du présent rapport devient « conforme », sans réserve.**
