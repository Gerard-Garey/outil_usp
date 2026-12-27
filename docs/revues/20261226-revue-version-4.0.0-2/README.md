# Seconde revue de version 4.0.0 : pièces des agents (ouverture le 26/12/2026)

PR #688, branche `claude/revue-version-4.0.0-2`. Version relue : de `3dae8bb` à `568f802` ; diff relu depuis la fusion de la revue précédente, `c24c922`. Les rapports sont versés tels qu'ils ont été rendus.

## Étape 2 : inventaire des décisions structurantes (26/12/2026)

Trois consultations de lecture seule (Opus, effort `high`). Répartition des sources : `etat-final-revue-de-version.md`, rubrique 2.

| Fichier | Agent | Lignes | Statut |
|---|---|---|---|
| `brief-commun-etape-2.md` | session | — | — |
| `actuary-1-inventaire.md` | `actuary-approfondi` | A-1 à A-84 | partiel, relancé une fois (lectures à longues lignes coupées) |
| `actuary-1b-inventaire-complement.md` | `actuary-approfondi`, relance ciblée | A-85 à A-91, six lignes précisées | complet |
| `regulatory-1-inventaire.md` | `regulatory` | R-1 à R-101 | complet |
| `coder-1-inventaire.md` | `coder-approfondi` | C-1 à C-80 | complet |
| `inventaire-par-relecteur.md` | session | D-1 à D-196 | — |

**Réunion des listes** : les 272 lignes font 196 décisions, D-1 à D-196 ; 143 lignes vues de plusieurs côtés sont réunies en 67 décisions, les 129 autres restent seules. Aucune ligne n'est écartée. L'énoncé d'une décision réunie est celui de la première ligne citée entre parenthèses.

## Étape 4 : relecture de fond (26/12/2026)

Six consultations de lecture seule, effort `xhigh` : cinq sur Fable (réponse du mainteneur à l'étape 3), `regulatory` sur Opus. Brief et lots : `brief-commun-etape-4.md`.

| Fichier | Agent | Décisions | Constats | Mineurs | Statut |
|---|---|---|---|---|---|
| `actuary-3-relecture-bartels-calibration.md` | `actuary-approfondi`, Fable | 34 | AB-1 | 4 | complet |
| `actuary-4-relecture-reserve1-trapeze-bandes-sources.md` | `actuary-approfondi`, Fable | 37 | AR-1, AR-2 | 5 | partiel, relancé une fois |
| `actuary-4b-relecture-complement.md` | relance ciblée du précédent | — | aucun | 4 | complet : les 148 remplacements du `.tex` de B5 relus dans leur contexte, aucun faux |
| `actuary-5-relecture-perequation-batterie.md` | `actuary-approfondi`, Fable | 20 | aucun | 3 | partiel (deux textes non relus ; l'acte 2015/2013 et la directive l'ont été par `regulatory`) |
| `architect-1-relecture-organisation.md` | `architect-approfondi`, Fable | 52 | O-1 à O-9 | 12 | complet |
| `architect-2-relecture-architecture.md` | `architect-approfondi`, Fable | 28 | T-1 à T-3 | 9 | complet |
| `regulatory-2-relecture-et-matrice.md` | `regulatory`, Opus | 33 | G-1 à G-4 | 7 | complet, matrice comprise |
| `regulatory-2b-reponses-actuary.md` | `regulatory`, Opus | — | — | — | réponses à deux questions d'`actuary` |

Les constats sont numérotés CV-1 à CV-18 dans `etat-final-revue-de-version.md`, rubrique 3.

## Plan de correction et étape 7

| Fichier | Contenu |
|---|---|
| `architect-3-plan-de-correction.md` | plan établi par `architect-approfondi` (Opus, `high`), approuvé par le mainteneur le 26/12/2026 |
| `brief-commun-etape-7.md` | brief et lots de l'audit complet du code, mené le 26/12/2026 (section « Étape 7 ») |

## #677 : calibration complète

| Fichier | Contenu |
|---|---|
| `actuary-677-specification.md` | spécification d'`actuary-approfondi` (Opus, `high`) |
| `mesures/comparer_brut_677.R` | comparateur au bit près, à réemployer pour le rejeu au gel (md5 `f19fb4a1235aba15013c319afe49bf36`) |
| `mesures/comparaison-677-au-bit.txt` | sortie du comparateur : 4 000 réplications identiques à la mesure de #297 |
| `audit-677-audit-leger.md` | `audit` (Opus, `medium`) : conforme avec réserves, quatre mineurs |
| `actuary-677-visa.md` | visa d'`actuary-approfondi` (Opus, `high`), accordé le 26/12/2026 |
| `mesures/visa-677-*` | scripts des contrôles faits pour le visa, tels qu'exécutés |

## Étape 7 : audit complet du code (26/12/2026)

Tête auditée : `bc2c0a61`. Brief : `brief-commun-etape-7.md`. Les chemins `etape7/…` cités dans les rapports désignent un dossier de travail hors du dépôt ; les captures citées par les rapports sont dans `captures/` (complétées le 27/12/2026).

| Fichier | Agent | Lot | Constats |
|---|---|---|---|
| `app-review-1-interface.md` | `app-review`, Opus | interface, trois contrôles de #674 | I-1 à I-7, 11 mineurs |
| `audit-4-lecture-ecriture.md` | `audit`, Opus | 4, fichiers et empreintes | N4-1 à N4-5, 9 mineurs |
| `audit-5-merz-wuthrich.md` | `audit`, Opus | 5, Merz-Wüthrich | N5-1 à N5-3, 9 mineurs |
| `audit-7-scripts-de-mesure.md` | `audit`, Opus | 7, scripts de mesure | N7-1, 7 mineurs (partiel : commentaires de 22 fichiers, relance) |
| `audit-6-affichage-et-application.md` | `audit`, Opus | 6, affichage et application | N6-1 à N6-5, 12 mineurs |
| `audit-1-validation-et-orchestrateur.md` | `audit`, Opus | 1, données réglementaires, validation, orchestrateur | N1-1 et N1-2, 10 mineurs |
| `audit-3-batterie-de-tests.md` | `audit`, Opus | 3, robustesse, batterie, graphiques | N3-1 à N3-5, 10 mineurs (partiel : fiches du document, relance) |
| `audit-7b-scripts-de-mesure-complement.md` | `audit`, Opus | 7, complément (relance) | aucun, 7 mineurs ; lot 7 complet |
| `audit-3b-batterie-de-tests-complement.md` | `audit`, Opus | 3, complément (relance) | N3-6, 5 mineurs ; lot 3 complet |
| `audit-2-ajustement-et-p-values.md` | `audit`, Opus | 2, ajustement, statistiques, p-values | N2-1 (= N5-1) et N2-2, 5 mineurs |
| `audit-4b-lecture-ecriture-complement.md` | `audit`, Opus | 4, complément (relance) | aucun, 8 mineurs ; lot 4 complet |
| `audit-5b-merz-wuthrich-complement.md` | `audit`, Opus | 5, complément (relance) | aucun, 4 mineurs ; lot 5 complet |
| `actuary-6-questions-audit.md` | `actuary-approfondi`, Opus, `high` | questions de fond des audits | avis sur 18 points, sept décisions à porter en séance |
| `audit-9-interfaces-et-batteries.md` | `audit`, Opus | 9, interfaces, batteries complètes | N9-1 à N9-3, 7 mineurs |
| `audit-8-controles-et-preuves.md` | `audit`, Opus (texte corrigé rendu par message, versé par la session sur autorisation) | 8, contrôles et preuves | N8-1 à N8-5, 11 mineurs |

## Plan de correction étendu (27/12/2026)

| Fichier | Contenu |
|---|---|
| `architect-4-plan-etendu.md` | `architect-approfondi` (Opus, `high`) : plan proposé pour CV-19 à CV-55 et tri des 115 mineurs ; **approuvé par le mainteneur le 27/12/2026** ; issues #706 à #736 |
| `mesures/README.md` | scripts des auditeurs de l'étape 7, versés pour servir de cas de test aux branches du plan |
| `audit-10-revue-finale.md` | revue finale de `bc2c0a61..d1e4a9f5` : conforme avec réserves, sept mineurs ; note de la session sur leur traitement et sur `/code-review` |
| `etat-final-revue-de-version.md` | état final du fichier de suivi, versé à la clôture |
