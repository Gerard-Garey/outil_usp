# Plan de correction de la revue de version 4.0.0 (proposé, rien n'est écrit)

Tête lue : `50a0f13`, arbre propre. Aucun fichier, issue ni commit créé.

**En bref**
- **34 issues** : 28 réparties en **six branches de correction** (cinq issues au plus chacune) et 6 hors branche.
- Vient ensuite la revue `claude/revue-version-4.0.0-2`, puis la PR d'étiquette.
- Les 38 constats, la question jointe à CV-8 et les 56 mineurs à corriger sont couverts (section f).
- Sept décisions sont à prendre avant l'approbation (section g).

**À savoir avant l'étape 9 de la branche en cours** : la référence locale `main` est périmée (`e52d7c3`, alors que `origin/main` = `3772147`). La revue finale doit donc comparer à `origin/main...HEAD`. Avec `main...HEAD`, elle relirait aussi la PR #643.

**Conventions**
- P-n est un numéro provisoire d'issue. B1 à B6 désignent les branches.
- « Lot » désigne l'issue unique des mineurs (P28).
- « Règle des contrôles » : garde contre la comparaison vide et cas négatif exécuté (Q-79-5).
- Libellé `bug` pour les dix défauts, `enhancement` pour le reste.

---

## (a) Issues

### Regroupements retenus et motif

| Issue | Constats | Motif |
|---|---|---|
| P1 | CV-3, CV-33, CV-36, CV-38 | même fichier `docs/agents/revue-de-version.md`, même ADR 0023 |
| P2 | CV-29, CV-30, règle de CV-12 | même objet : visa et commit d'un changement de résultat |
| P3 | CV-34, CV-37 | même `routage.md`, mêmes fiches, une seule régénération des jumelles, une seule sonde |
| P4 | CV-31, critère E5 de CV-21 | même ADR 0018 |
| P7 | CV-5, CV-6 | même section de la réserve n° 2, même circuit, aucun code |
| P13 | CV-4 (règles), CV-26 | même ADR 0021 (déjà proposé par la session) |
| P24 | CV-21 (mentions), CV-22 (réécriture) | mêmes notices bibliographiques, même passage |

CV-12, CV-21, CV-22, CV-1, CV-19 et CV-4 sont chacun portés par deux issues, car leurs parts relèvent d'un moment ou d'un responsable différent.

**Correction à la colonne « Suite »** : la session donnait une issue propre à CV-3 et une à CV-34. Je les réunis à P1 et P3.

### B1 : règles de travail
Circuit : la session écrit les commits `claude:` et `repo:`, `architect-approfondi` les annotations d'ADR et `CONTEXT.md`, `audit` relit (léger). Aucun résultat ne change. Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Fichiers |
|---|---|---|---|
| P1 | **Accorder la procédure de revue de version à ce dépôt.** Seuils de dix confirmés. Revue ciblée après un plan, avec audit complet si l'étape 7 n'a pas eu lieu. `app-review` sur Opus. `/code-review` sur les corrections. Matrice de `regulatory` à l'étape 4. Versement de l'état final du fichier de revue. | aucune marque « À ADAPTER » ; aucun renvoi à un fichier absent ; les sept écarts de CV-33 soldés un par un ; base du diff et remise à zéro du décompte écrites (question 7) ; ADR 0023 et 0007 annotés (m-87, m-90) | `docs/agents/revue-de-version.md`, `CLAUDE.md`, ADR 0007 et 0023 |
| P2 | **Écrire le régime du visa et rétablir M30.** Trois rangs de visa. Point d'arrêt avant tout commit de code. « Un σ_USP rendu qui devient un refus, ou l'inverse, est un changement de résultat. » | les trois rangs et la phrase sont dans `CLAUDE.md` ; une ligne dans la fiche `architect` et dans la skill ; le texte dit **où le code attend le visa quand aucune régénération n'est nécessaire** (cas de CV-10) ; `fiches_jumelles.sh --verifier` à 0 | `CLAUDE.md`, `architect.md` et jumelle, skill `verifier-reproductibilite` |
| P3 | **Sonde des fiches, consignes et gabarit de PR.** | sonde au § 2 de `routage.md` et exécutée une fois (trace dans la PR) ; trois cases au gabarit ; lignes « date butoir » et « sessions enfants » ; modèle servi « vérifié quand le journal existe, sinon déclaré non vérifiable » ; point d'étape hors branche et mesure au navigateur dans les fiches | `routage.md`, `CLAUDE.md`, fiches `architect` et `app-review`, `.github/pull_request_template.md` |
| P4 | **Annoter l'ADR 0018** : urgence jugée au seuil 0,10 ; E5 étendu aux sources non lues. | annotation datée ; ligne de `CONTEXT.md` ; un exemple par règle | ADR 0018, `CONTEXT.md` |
| P5 | **Borner les exceptions au passage unique de `docwriter`** (CV-32). | ADR 0010 annoté, cas (a) et (b) ; ligne de la règle 9 dans `CLAUDE.md` | ADR 0010, `CLAUDE.md` |

### B2 : textes réglementaires
Aucun résultat ne change. Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Circuit et agents | Fichiers |
|---|---|---|---|---|
| P6 | **CV-2 : citer l'acte 2016/467.** Document, ADR 0005, commentaires du moteur et des tests, PDF à la racine. | sha256 du PDF versé égal à celui du rapport ; plus aucune mention « acte correcteur non identifié » ; diff de `R/` limité aux commentaires (`parse()` identique avant et après) ; références identiques | circuit 3 (`coder`, `audit` léger), `docwriter`, `architect`, contrôle de `regulatory` | `R/engine.R`, tests, `.tex`, ADR 0005, PDF à la racine |
| P7 | **CV-5 et CV-6 : écart à la formule de 2015 remis à l'endroit, borne imprimée déclarée.** | sens et chiffres conformes à `test_merz_wuthrich.R:1174` ; 0,0507 et 0,0498 cités ; anomalie ajoutée à la liste | circuit 4 (`docwriter`, `regulatory`, visa d'`actuary`) | `.tex` |
| P8 | **CV-8 : décrire la couverture déclarée** (propre au segment ou commune). | phrase présente ; lecture « traité commun admis » inchangée | circuit 4, `regulatory` | `.tex` |
| P9 | **Référence de lecture à partir du 30.1.2027.** | consolidation `02015R0035-20270130` versée ; `CLAUDE.md` donne la règle par date ; `regulatory` atteste les passages cités identiques, formules lues à l'image | `regulatory` (`high`), session, `docwriter` | racine, `CLAUDE.md`, `.tex` |
| P10 | **CV-11 : règle de veille réglementaire.** | `CLAUDE.md` dit quand, quelles sources, où consigner, avec une veille au 30.1.2027 ; plus aucun renvoi à #463 comme veille active | session, `coder`, `architect`, `audit` léger | `CLAUDE.md`, `R/engine.R` (l. 79-80, 190-191), ADR 0019 |

### B3 : étiquettes et batterie
Ni `.tex`, ni résultat. Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Circuit et agents | Fichiers |
|---|---|---|---|---|
| P11 | **CV-25 : pose de l'étiquette dans un script testé.** | étiquette réellement posée sur un dépôt temporaire ; message identique au fichier, ligne en `#` comprise ; cas négatifs : message altéré, version de `DESCRIPTION` différente (rien n'est poussé) ; règle des contrôles ; garde-fous de l'ADR 0021, § 3, conservés | circuit 3, `coder`, `audit` | `etiquettes.yml`, `.github/scripts/`, tests, ADR 0021 |
| P12 | **CV-24 : critère de l'ADR 0006 en code.** | rend 0 sur le relevé accepté de JS3 et 1 sur des relevés altérés, un par point ; règle des contrôles ; batterie unitaire complète sous Windows écrite dans l'ADR | circuit 3, `coder`, `actuary` sur le point 5, `audit` | script de `tests/`, ADR 0006 |
| P13 | **CV-4 et CV-26 : règles de version et d'étiquette.** | une seule définition d'une version (`CONTEXT.md`, § 8) ; étiquette après la revue seulement ; règle de numérotation écrite ; écart de `v4.0.0` consigné | `architect-approfondi`, session, `audit` | `CLAUDE.md`, `CONTEXT.md`, procédure, ADR 0021 et 0023, feuille de route § 8 |
| P14 | **CV-20 : comparer les quatre copies `fk_*` et fixer la règle.** | assertion en CI sur les six fonctions des quatre fichiers ; règle des contrôles ; règle `outils_mesure_<objet>.R` écrite | circuit 3, `coder`, `audit` | tests, `.claude/rules/` ou `CONTEXT.md` |

### B4 : Bartels et lecture conjointe
Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Circuit et agents | Fichiers |
|---|---|---|---|---|
| P15 | **CV-17 : Bartels devient un diagnostic par décision. Change des résultats.** | σ_USP identiques ; seuls changent le verdict de la ligne, la p de famille E. et la p globale (et les textes qui en dépendent) ; valeurs confrontées à celles d'avant #48 ; `reserve2` et `reserve2_trapeze` intacts ; `actuary` dit quelles mesures publiées avec Bartels dans E. restent valables ; registre `fiche:bartels` de la concordance ajusté | circuit 1 : `actuary-approfondi`, **`coder-approfondi` `high`**, `audit`, `docwriter`, `actuary` ; `app-review` si l'affichage change ; **régénération CI des cinq cas lognormaux, tableau, visa** | `R/engine.R`, tests, 5 `.rds`, `.tex`, ADR 0003 |
| P16 | **CV-14 : réécrire les deux textes de lecture conjointe.** | aucun nombre changé ; patch non numérique des références ; `test_p_famille.R` (l. 179 et 186) accordé | circuit 3, spécification d'`actuary`, `coder`, `audit`, longueur vue par `app-review` | `R/engine.R` (l. 5824-5845), tests, `.rds`, `.tex` |
| P17 | **CV-18 : calibration par régime des huit lignes à p exacte.** | script hors CI, graines explicites, sortie datée sous `docs/tableaux/` ; tableau du document remplacé | circuit 3, spécification d'`actuary`, `coder`, `audit` | tests, `docs/tableaux/`, `.tex` |
| P18 | **CV-19 (b) : liste fermée des statistiques ajoutées.** | les deux scripts dépassent le contrôle qui les arrête ; Bartels déclarée non couverte ; une statistique inconnue arrête toujours le script (cas négatif) | circuit 3, `coder`, `audit` | `grille_regime_t8.R`, `p_conditionnelle_regime_t8.R`, `.tex` |
| P19 | **CV-13 : dire dans la synthèse qu'un OK n'établit pas l'hypothèse.** | les deux phrases sont présentes, puissances citées avec leur source interne | circuit 4, `actuary` | `.tex` |

### B5 : document et mesures courtes
Aucun résultat ne change. Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Circuit et agents | Fichiers |
|---|---|---|---|---|
| P20 | **CV-1 : déclarer les volumes prédéterminés en réserve n° 1.** | hypothèse déclarée pour la section C, niveau dit non établi pour les lignes fondées sur le volume ; `CONTEXT.md` ne la présente plus comme une lecture de C(2)(e) ; aucun chiffre hors moteur présenté comme niveau du moteur | circuit 4, `actuary`, `regulatory` | `.tex`, `CONTEXT.md` |
| P21 | **CV-7 : propriété exacte du trapèze dégénéré.** | test à B = 99 : égalité au bit près et cas négatif ; règle des contrôles ; le 8 × 5 dégénéré excepté | circuit 3, `coder`, `audit`, `actuary` | tests, `.tex`, ADR 0005 |
| P22 | **CV-15 : Grubbs sous la graine des références.** | valeurs 0,0975 et 0,0926, motif d'exclusion et intervalle des cinq graines cités | circuit 4, `actuary` | `.tex` |
| P23 | **CV-16 : quelle bande lire à δ̂ intérieur, et sa mesure.** | script hors CI versé avec sortie datée ; règle de lecture écrite ; plus de « n'est mesuré par rien » | circuit 3, spécification d'`actuary`, `coder`, `audit` | tests, `.tex`, ADR 0014, `CONTEXT.md` |
| P24 | **CV-21 et CV-22 : sources non lues.** | trois mentions ajoutées ; chaque portée listée ramenée à ce qui a été vu ; inventaire des non-relus concordant | circuit 4, `actuary` | `.tex` |

### B6 : péréquation
Libellé `ready-for-agent`.

| N° | Titre et contenu | Critères d'acceptation | Circuit et agents | Fichiers |
|---|---|---|---|---|
| P25 | **CV-12 : tableau avant / après du refus en XIV-1.** | script suivi, SHA d'avant et d'après A5 fixés ; σ_USP identique avec `FALSE`, refus sinon ; **visa du mainteneur** | `coder`, `audit` | script, `docs/tableaux/`, ADR 0022 |
| P26 | **CV-10 : calculer σ_USP pour une activité entièrement soumise. Change des résultats.** Déclaration à trois états ; activité soumise en partie toujours refusée ; motif et libellés refondus. | −0,00437 en primes et −0,00133 en réserve à T = 8, contrôlés à la main ; trois méthodes × seize segments parcourus ; entrées déjà admises `identical()` ; cas négatifs sur la déclaration ; seconde phrase de l'art. 149(5) citée ; compatibilité tranchée (question 1) ; assertion de m-40 | **circuit 2 complet** : `regulatory` `high`, `actuary-approfondi`, ADR, **`coder-approfondi` `high`**, `audit`, `app-review`, `regulatory`, `docwriter` ; tableau et **visa** ; patch non numérique si la structure change (les sept cas de référence sont en annexe II) | `R/engine.R`, `app.R`, tests, `.rds`, `.tex`, `CONTEXT.md`, nouvel ADR |
| P27 | **CV-28 : message pour un objet antérieur.** | cause et conduite nommées ; test sur un objet sans le champ **et** sur un objet 4.0.0 ; `rapport_html()` exécuté ; règle refus / tolérance écrite | circuit 3, `coder`, `audit` | `R/engine.R`, tests, `CONTEXT.md` |
| P28 | **Lot des défauts mineurs.** Une seule issue, avec 56 cases réparties par branche. | 56 cases cochées avec leur SHA ; les 17 lignes laissées notées « écartées » dans une PR | selon la branche | voir ci-dessous |

### Porter le lot des mineurs
Une seule issue, comme le veut la procédure. Chaque branche la cite en « Refs ». Seule B6, la dernière, porte la ligne de fermeture.

| Où | Lignes m-n | Nombre |
|---|---|---|
| Étape 9 de la branche en cours (§ 8, réécrit de toute façon) | 88, 89 | 2 |
| B1 | 15, 39, 56, 63, 65, 68, 72, 80 à 87, 90, 91 | 17 |
| B2 | 7, 31, 50, 51, 52, 53 (et les commentaires du moteur et des tests de 2, 11, 23) | 6 |
| B3 | 64 | 1 |
| B4 | 18 à 23, 27, 28, 54 | 9 |
| B5 | 1 à 5, 10 à 14, 16, 29, 30, 34, 37, 57 | 16 |
| B6 | 45, 46, 47, 55, 58 | 5 |
| **Total** | | **56** |

### Issues hors branche, sans ligne de fermeture dans une PR de correction

| N° | Titre | Libellé | Fermeture |
|---|---|---|---|
| P29 | CV-35 : rendre « Fiches d'agents » obligatoire | `ready-for-human` | à la main, après le réglage et le cas négatif |
| P30 | CV-23 : tri des cinq contrôles manuels, puis reliquat au poste | `ready-for-human` | à la main, pièce par pièce |
| P31 | CV-22 : lecture de la classe A (17 notices) et des deux vitesses | `ready-for-human` | après la reprise des notices |
| P32 | CV-1 : mesure du niveau en réserve n° 1 | `ready-for-agent`, hors plan | sur sa propre branche |
| P33 | CV-19 (c) : calibration complète | `ready-for-agent`, après P15 et P18 | après versement |
| P34 | Version, batterie sous Windows, étiquette, erratum de `v4.0.0` (CV-4, CV-26, m-38) | `ready-for-human` | après vérification de l'étiquette posée |

P34 est un ajout : la session rattachait l'erratum à l'issue de CV-4, qui sera fermée bien avant l'étiquette. Sans support ouvert, il se perdrait.

---

## (b) Branches, en séquence

La branche de revue #644 se clôt d'abord (étape 9, points 2 à 6).

| Ordre | Branche | Issues | Ordre des commits et points d'arrêt | `docwriter` / PDF | Revue finale |
|---|---|---|---|---|---|
| B1 | `claude/regles-de-travail` | P1 à P5 | P2, P5, P4, P1, puis P3 en dernier (fiches régénérées, puis sonde) ; mineurs | non / non | `audit` `high`, `/code-review` |
| B2 | `claude/textes-reglementaires` | P6 à P10 | PDF de l'acte et consolidation ; un commit `moteur:` de commentaires et ses commentaires de tests (CV-2, CV-11, m-2, 11, 23, 31, 52, 53) ; `Version` (question 2) ; `CLAUDE.md` ; ADR ; document | oui, `medium` / oui | `audit` `high`, `regulatory`, `/code-review` |
| B3 | `claude/etiquettes-et-batterie` | P11 à P14 | P11, P12, P14, P13, m-64 | non / non | `audit` `high`, `/code-review` |
| B4 | `claude/bartels-lecture-conjointe` | P15 à P19 | spécification ; P15 sur `claude/regeneration-<issue>` ; **arrêt 1 : ordre de régénération** ; **arrêt 2 : visa** ; un seul commit code et références, poussé avec le commit `docs:` minimal de concordance ; P16 ; P17 ; P18 ; document | oui, `high` / oui | `audit` `high`, `app-review` si l'affichage change, `/code-review` |
| B5 | `claude/document-et-mesures` | P20 à P24 | P21 (test), P23 (script) ; ADR et `CONTEXT.md` ; document | oui, `medium` / oui | `audit` `high`, `regulatory` sur P20, `/code-review` |
| B6 | `claude/perequation` | P25 à P28 | P25, **arrêt 1 : visa** ; lecture et avis ; **arrêt 2 : forme de la déclaration et ADR** ; P26, **arrêt 3 : visa avant tout commit de code** ; `app:` ; P27 ; document | oui, `high` / oui | `audit` `high`, `app-review` Opus, `regulatory`, `/code-review` |

Dans chaque branche avec `.tex`, `actuary-approfondi` valide le diff une fois, puis la session commite le PDF seul, juste avant la sortie du brouillon.

**Motifs de l'ordre**
- **B1 d'abord** : ces règles gouvernent toutes les branches suivantes.
- **B2 ensuite** : c'est la seule branche qui ait une échéance, le 30.1.2027.
- **B3 avant B4** : l'assertion sur les copies `fk_*` est en place avant que B4 change la composition de la famille E. CV-25 précède ainsi largement toute étiquette.
- **B4 avant B5** : les décomptes du document se refont une seule fois après Bartels.
- **B6 en dernier** : c'est la branche la plus lourde, sans utilisateur établi (CV-9). Un retard n'y bloque rien d'autre.

---

## (c) Contraintes d'ordre

| Contrainte | Où elle est tenue |
|---|---|
| Règles de travail (CV-3, 29, 30, 32, 33, 34, 36, 37, 38, règle de CV-12) avant les autres branches | B1 |
| Veille (CV-11) avant le 30.1.2027 | B2 et non B1 : la règle et les commentaires qui y renvoient restent ensemble |
| CV-25 puis CV-24 avant l'étiquette ; aucune modification de `.github/workflows/` entre la cible et la PR d'étiquette | B3 ; règle rappelée dans P34 |
| CV-17 avant CV-18, CV-19 et les mineurs liés à Bartels | même branche B4, P15 en tête |
| CV-17 avant CV-14 | la régénération passe avant le patch des textes |
| CV-12 avant CV-10 | le tableau du premier changement est visé avant que le second le recouvre |
| CV-10 avant CV-28 | même champ `metadata$activite_perequation` |
| Un seul commit de commentaires du moteur | B2 ; exception : les commentaires liés à CV-10 (l. 215-235) vont dans B6 |
| ADR 0005 modifié deux fois | B2 (CV-2, m-7), puis B5 (CV-7) |

**Échéance du 30.1.2027** : B1 et B2 doivent être fusionnées d'ici là. La consolidation à cette date est déjà publiée (Cellar, 8.7.2026, rapport `regulatory-3`), donc P9 n'attend aucune pièce. Je propose une alerte au mainteneur si B2 n'est pas ouverte le 15.1.2027. Un correctif rapide ne peut pas servir de repli, car il exclut le `.tex`.

**Place du jalon de version**
1. B2 relève `Version` : c'est la première branche qui touche `R/` (question 2).
2. Dans la revue `-2`, après la dernière correction de code : numéro confirmé et code gelé. Ce commit est le SHA de la batterie.
3. Batterie sous Windows, jugée par le script de P12, plus la batterie unitaire complète.
4. Fusion de la revue `-2`. **Ce commit de fusion est la cible de l'étiquette** : la version close et la version étiquetée sont alors le même état.
5. PR d'étiquette aussitôt après.

---

## (d) Nouvelle revue de version : `claude/revue-version-4.0.0-2`

| Volet | Périmètre | Réglage |
|---|---|---|
| Ouverture | `3dae8bb` reste le départ de la version ; le diff relu part de la fusion de #644 ; le fichier de la première revue est joint | session |
| Inventaire ciblé | décisions prises de B1 à B6, y compris l'ADR de CV-10 et les visas | `coder-approfondi`, `actuary-approfondi`, `regulatory`, en `high` |
| Relecture de fond ciblée | ces décisions, les passages modifiés de la théorie, le diff des six branches ; `regulatory` rend la matrice sur ce qui a changé (CV-10, textes) | `actuary-approfondi`, `architect-approfondi`, `regulatory`, en `xhigh` ; Fable proposé au mainteneur, `regulatory` sur Opus |
| **Audit complet, par exception** | tout `R/`, `app.R` et `tests/` (26 547 lignes de code, 99 251 de tests), découpé par module, plus une consultation sur les interfaces ; les 26 décisions attribuées à `audit` | `audit`, Opus, `xhigh`, jamais Fable |
| Interface complète | toute l'application, les 11 décisions d'`app-review`, mesure au navigateur | `app-review`, `model: "opus"` |
| `/code-review` | diff des six branches et des corrections de la revue | session |

- **Questions à reprendre dans les briefs** : toute la rubrique 5 ; CV-13 (l'écran dit-il ce que vaut un OK ?) ; CV-16 (deux légendes « 90 % ») ; CV-23 ; mineurs portés ou signalés à `audit` (m-25, 60, 61, 62, 66, 71) ; pour `regulatory`, le fondement de la batterie (`.tex` l. 10785-10837).
- **Préalables** : sonde des fiches, et état final du premier fichier de revue lisible dans `docs/revues/20261223-revue-version-4.0.0/`.

---

## (e) Hors du plan, et actes du mainteneur

**Hors du plan**
- P32, mesure de CV-1, puis sa solution 2 (mention dans les résultats) : version suivante. Si la mesure change une nature de p-value ou un verdict, il faudra un visa et un nouveau numéro.
- CV-28, solution 3 (version de format des objets) : cadrage de la version suivante, par une décision datée, sans issue.
- P33, calibration complète : avant la remise (question 5).

**Actes attendus du mainteneur**

| Moment | Acte |
|---|---|
| Maintenant | approuver le plan ; répondre à la section (g) |
| Avant la sortie du brouillon de #644 | réglage de CV-35 ; la session exécute alors le cas négatif |
| B4 | ordre de régénération, puis visa de CV-17 |
| B6 | visa de CV-12 ; forme de la déclaration ; visa de CV-10 |
| Revue `-2`, avant l'audit | réponse sur Fable ; tri des cinq contrôles manuels |
| Revue `-2`, après la dernière correction | **une seule visite au poste** : batterie de cas, batterie unitaire complète, reliquat de CV-23 |
| Après la fusion de la revue `-2` | relecture et fusion de la PR d'étiquette |
| Avant la remise | lecture de la classe A et des deux vitesses |

---

## (f) Couverture

| Constat | Issue | Branche |
|---|---|---|
| CV-1 | P20 ; P32 | B5 ; hors plan |
| CV-2 | P6 | B2 |
| CV-3 | P1 | B1 |
| CV-4 | P13 ; P34 | B3 ; revue `-2` et étiquette |
| CV-5, CV-6 | P7 | B2 |
| CV-7 | P21 | B5 |
| CV-8 | P8 | B2 |
| Question jointe à CV-8 | P9 | B2 |
| CV-9 | décision maintenue, sans issue | étape 9 de #644 |
| CV-10 | P26 | B6 |
| CV-11 | P10 | B2 |
| CV-12 | P2 (règle) ; P25 (tableau) | B1 ; B6 |
| CV-13 | P19 | B4 |
| CV-14 | P16 | B4 |
| CV-15 | P22 | B5 |
| CV-16 | P23 | B5 |
| CV-17 | P15 | B4 |
| CV-18 | P17 | B4 |
| CV-19 | P18 ; P33 | B4 ; hors plan |
| CV-20 | P14 | B3 |
| CV-21 | P4 (critère) ; P24 (mentions) | B1 ; B5 |
| CV-22 | P24 ; P31 | B5 ; mainteneur |
| CV-23 | P30 | mainteneur, revue `-2` |
| CV-24 | P12 | B3 |
| CV-25 | P11 | B3 |
| CV-26 | P13 ; P34 | B3 ; étiquette |
| CV-27 | décision maintenue, sans issue | étape 9 de #644 |
| CV-28 | P27 | B6 |
| CV-29, CV-30 | P2 | B1 |
| CV-31 | P4 | B1 |
| CV-32 | P5 | B1 |
| CV-33, CV-36, CV-38 | P1 | B1 |
| CV-34, CV-37 | P3 | B1 |
| CV-35 | P29 | mainteneur |
| Lot des mineurs | P28 | B1 à B6, fermé par B6 |

**Décompte** : 38 constats sur 38, dont 36 avec issue et 2 sans (CV-9, CV-27), plus la question jointe et le lot. Les décisions maintenues avec complément (CV-8, 20, 26, 28, 38) sont aussi à dater dans la feuille de route à l'étape 9.

---

## (g) Décisions à soumettre au mainteneur

1. **Quel numéro pour la prochaine version ?** Recommandation : **4.1.0**, à condition que tout appel et tout objet valables sous 4.0.0 le restent. `FALSE` garde donc son sens, et `TRUE`, déjà refusé, demande de préciser « entièrement » ou « en partie ». Si CV-10 ne peut pas tenir cette condition, ce sera 5.0.0 : le dépôt est passé à un numéro majeur chaque fois qu'un appel valable devenait refusé (Q-67-1, Q-82-3).
2. **Quand changer le numéro ?** Recommandation : **dès B2**, première branche qui touche le moteur. Sinon `main` afficherait « 4.0.0 » avec un moteur différent pendant toute la correction. Limite : plusieurs états intermédiaires porteront 4.1.0 ; seule l'étiquette désignera le bon.
3. **Étiquette avant ou après la revue `-2` ?** Recommandation : **après**, sur son commit de fusion, comme le veut la décision sur CV-4. La batterie sous Windows se fait à la fin de cette revue.
4. **Six branches ou cinq ?** Recommandation : **six**, sans aucun dépassement. À cinq, il faudrait répartir les issues de B5 entre B4 et B6, qui passeraient au-delà de cinq alors qu'elles portent déjà les deux changements de résultats.
5. **Quand lancer la calibration complète (P33, environ 13 h de calcul, estimation non mesurée) ?** Recommandation : **après la fusion de B6**, résultats versés pendant la revue `-2`, pour que l'état étiqueté les contienne. À relancer si l'audit change une statistique. Autre voie : après l'étiquette, mais le document remis ne serait plus celui de l'étiquette.
6. **La mesure de CV-1 doit-elle précéder la remise ?** Recommandation : **oui**, comme première branche après la clôture. Elle porte sur la validité des verdicts d'une des trois méthodes. À défaut, la remise s'appuie sur la seule déclaration de P20.
7. **Le décompte des défauts repart-il à zéro dans la revue `-2` ?** Le texte ne le dit pas. Dix défauts sont déjà reconnus : s'ils comptaient encore, un seul défaut de l'audit appellerait un second plan. Recommandation : **oui, à zéro**, écrit dans P1.

**Poids estimé** (hypothèse, extrapolée des durées de PR constatées : S8 19 h, S9 25 h 30, S10 20 h 45, S11 9 h, A5 10 h)

| Branche | Durée de PR ouverte |
|---|---|
| B1 | 5 à 10 h |
| B2 | 8 à 12 h |
| B3 | 8 à 12 h |
| B4 | 20 à 25 h |
| B5 | 10 à 15 h |
| B6 | 15 à 25 h |
| **Total des six branches** | **environ 65 à 100 h** |

S'y ajoute la revue `-2`, sans précédent mesuré pour un audit complet, et vos délais de réponse, visas et visite au poste, que je ne peux pas estimer.

---

## (h) Critères de `routage.md`, § 4, rencontrés (signalés seulement)

- **§ 4.2, résultat ou verdict changé** : P15 (verdict), P26 (σ_USP). Visa du mainteneur.
- **§ 4.2, contrats partagés** : P26 (`run_engine()`, `metadata`, données réglementaires en tête du moteur) ; P15 (composition de la famille E., et `USP_CATALOGUE_MC` si l'entrée changeait).
- **§ 4.2, ADR modifiés** : 0022 amendé par un nouvel ADR ; annotés 0003, 0005, 0006, 0007, 0010, 0013, 0014, 0015, 0018, 0019, 0021, 0023.
- **§ 4.1, point 3** : le nouvel ADR de CV-10 est un ADR d'architecture. Sa rédaction part d'office sur Fable (une consultation sur les trois de B6).
- **§ 4.3, seuil « macro » atteint** : nouvel ADR d'architecture et contenu du jalon modifié. Une consultation Fable sur ce plan est donc à **proposer** au mainteneur.
- **Accord éventuel** : `coder-approfondi` pour P18, dont l'un des scripts dépasse 3 000 lignes. Par défaut : `coder`.

---

## Retour

- **Statut** : `revue requise` (approbation du plan et sept décisions). Le plan lui-même est complet.
- **Résultat** : 34 issues, six branches en séquence, revue `-2`, puis étiquette.
- **Couverture du lot** : tableau (f). **Dépendances ajoutées** : B1 → toutes ; P15 → P16, P17, P18 et P33 ; P25 → P26 → P27 ; P11 et P12 → P34 ; B6 → revue `-2` → P34. **Retirée** : l'étape 7 de la branche en cours, reportée à la revue `-2`. **Règle d'entrée au plan (ADR 0018)** : sans objet, ces issues viennent de décisions de séance. Indicateur de dette non relevé, GitHub n'étant pas joignable ici.

**Preuves**

| Conclusion | Statut |
|---|---|
| 38 constats distincts ; mineurs : 56 à corriger, 14 absorbés, 17 laissés, 5 rectifiés | vérifié (comptage sur `docs/revue-de-version.md`) |
| La répartition des 56 lignes par branche tombe juste | vérifié (somme) |
| Une ligne qui n'est plus de type « test » sort d'elle-même des familles et de la p globale | vérifié (`R/engine.R`, `memb`, vers l. 5939) |
| La concordance stricte rattache `fiche:bartels` à une ligne de test, donc P15 la fera échouer sans ajustement | registre vérifié (`tests/concordance_doc_moteur.R:1321`) ; échec : hypothèse |
| Le texte de CV-14 est figé dans `test_p_famille.R` et cité dans le `.tex` (l. 19818-19826) | vérifié |
| Quatre copies de six fonctions `fk_*` | présence vérifiée ; identité reprise du rapport d'`architect` |
| Le workflow d'étiquettes pose encore l'étiquette avec le nettoyage par défaut | vérifié (`etiquettes.yml`) |
| Plafond de cinq numéros, M30, règle d'ordre sur les workflows | vérifié (ADR 0007, 0011, 0021) |
| Consolidation du 30.1.2027 déjà publiée | repris de `regulatory-3`, non recontrôlé |
| Les sept cas de référence sont en annexe II, donc pas de régénération pour CV-10 | repris de l'ADR 0022 |
| Écarts −0,00437 et −0,00133 | repris de `regulatory-3`, non rejoués |
| Durées par branche ; 13 h de calibration | hypothèses |

- **Non fait** : aucune batterie ni script R exécuté ; rapports des relecteurs consultés par extraits seulement ; issues ouvertes non relues.
- **Informations manquantes** : compatibilité réelle de la déclaration à trois états (spécification de P26) ; avis d'`actuary` sur le « chemin non prudent », toujours non instruit ; date de remise.
- **Décisions non résolues** : section (g), au mainteneur.
- **Critères déclenchés** : section (h).
- **Prochaine action recommandée** : poser les sept questions et proposer la consultation Fable. Après approbation : créer les issues, faire inscrire le plan par `architect` (état « en correction »), obtenir le réglage de CV-35 et exécuter son cas négatif, puis clore #644.

Fichiers utiles : `/home/user/outil_usp/docs/revue-de-version.md`, `/home/user/outil_usp/docs/agents/revue-de-version.md`, `/home/user/outil_usp/docs/revues/20261223-revue-version-4.0.0/`.
