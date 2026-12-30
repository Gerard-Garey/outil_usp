# Audit léger de #723 (`54183fd`) et de #724 (diff avant commit)

> *Rédigé par l'agent audit (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

# Audit léger : A (54183fd, #723) et B (clone c724, #724)

- **A : conforme.** Aucun bloquant ni majeur, trois mineurs.
- **B : conforme avec réserves.** Code et tests sans défaut. Un majeur documentaire hors du diff : `CONTEXT.md:118`, à corriger dans le même lot.

**État audité**
- Copie de c724 (qui contient A), prise vers 16 h UTC.
- Depuis, seul le texte d'aide de `app.R` a changé dans c724 (deux phrases sur R15 et Monte-Carlo ; md5 actuel `8acef6f6…`). Je ne l'ai pas audité : il relève d'`actuary`.
- c351605 est arrivé sur la branche pendant l'audit et n'est pas couvert. c724 part de 54183fd, donc sans lui.

## Constat majeur

**B-1, majeur, documentation : `CONTEXT.md:118`, définition de « test retenu »**
- **Texte actuel** : « cochée par l'utilisateur **et calculée sur la base de résidus choisie pour ce test, ou à base unique** ».
- **Défaut** : cette phrase devient fausse avec B. `filtrer_selection()` ne lit plus que la case, et l'ADR annoté dit « sans autre condition ». Le glossaire fait foi pour le vocabulaire et cite cette fonction.
- **Mesure** : `grep -n "base de r" CONTEXT.md` renvoie la ligne 118. Au navigateur, « Tout conserver » coche 54 cases et rend 54 lignes, bases z et r confondues.
- **Correction** : « une ligne dont la case est cochée ». La base est une propriété de la ligne. À faire par `architect`, avec l'annotation de l'ADR.
- **Tri ADR 0018** : affirmation fausse de la documentation sur le code. Aucune décision à prendre.
- `docs/exigences.md:160` reste juste. Je n'ai trouvé aucun passage à changer dans le `.tex` ni dans le README (recherche par motifs, sans lecture intégrale).

## Mineurs
- **A-m1** : aller-retour II → XIV → II en 100 ms ou moins, puis clic. L'écran montre II-3 au clic et σ_USP est bien celui de II-3 (0,1252). La liste redessinée revient ensuite à II-1, sans signal ; l'État affiche « Segment = 3 ». Le calcul répond à ce qui était affiché au clic. C'est la même famille que N6-5, et c'est à ce titre que je le classe mineur. Remède possible : un champ de version pour la liste.
- **A-m2** : après une erreur d'usage (`alpha = 2`), l'État dit « Calcul refuse », alors que le bandeau et la notification disent « Erreur d'usage ». Le commentaire « Memes formules que les notifications » de `texte_etat_sans_resultat()` est inexact dans ce cas.
- **A-m3** : `m$annexe` est lu par `$`, donc avec correspondance partielle : un champ `annexe_x` serait affiché si `annexe` manquait. Provoqué artificiellement seulement ; le moteur écrit `annexe`.

## Vérifications de A
- **Lecteurs d'`input$segment`** : `segment_saisi()`, et le journal du refus. **Lecteurs d'`input$annexe`** : les mêmes, plus `choix_segment`. Les deux appels de `run_engine()` lisent `sg`.
- **Navigateur (Chromium), II-3 puis XIV** :

| Clic | Résultat |
|---|---|
| 0 ms | refus « liste des segments en cours de mise a jour » |
| 50, 100, 250, 600 ms | refus du moteur sur XIV-1 (péréquation non déclarée) |
| pendant un calcul | refus pour segment périmé |

  Aucun σ_USP de XIV-3 rendu sous un panneau XIV-1.
- **Aller-retour II → XIV → II** (7 délais) :
  - au clic à 150/0 ms, l'écran montre encore XIV-1 sous l'annexe II : refus ;
  - dans les six autres cas, σ_USP est celui du segment vu au clic.
- **σ standard manuel** : saisi en II-3, puis XIV-3 calculé, avec l'annexe et le segment justes à l'État. La valeur manuelle est gardée d'un segment à l'autre, comme avant.
- **Péréquation pendant la transition** : question masquée et déclaration non transmise, mais le clic est refusé, donc sans effet.
- **Métadonnées `NULL`, `NA` ou de longueur nulle** : tirets, sans erreur.
- **État sans résultat** : « Aucun calcul lance. » avant tout clic, « Calcul refuse » après un refus, « Defaut de calcul » après un défaut intercepté.

## Vérifications de B
- **Deux cases décochées à 0, 60, 150, 300, 500 et 600 ms** : état final juste, 45/54 cases, 45 lignes rendues, **0 dessin du panneau** après les clics.
- **Case contre bouton** : 3 boutons, 2 ordres, délais de 0 à 300 ms, soit 15 scénarios. Cases et lignes rendues concordent toujours. Un clic sur une case pendant le rendu d'un bouton est perdu, mais l'écran le montre.
- **Case contre recalcul** : case puis « Relancer » aussitôt, la case est gardée (46/54). Case pendant le calcul, le clic est perdu et l'écran reste cohérent (47/47). Cela vient des identifiants numérotés de #380, pas de B.
- **Changement de méthode** : 25 lignes prévues en MW, 23 cochées par défaut. Au retour en `premium`, 47/54 : la personnalisation des lignes disparues n'est pas gardée, comportement déjà arrêté en #380.
- **`filtrer_selection()` en `testServer`** : fonction remplacée par une version qui compte les désalignements. J'ai envoyé dans un même lot case + clic, case + bouton + clic, et case + clic + « Tout conserver » au passage de `premium` à MW ; puis réserve n° 1, refus, et bouton pendant un refus avec changement de méthode. Résultat : **7 appels, 0 désalignement**, aucune erreur à l'écran. Cause : `conserver()` pose sélection, version et résultat dans le même observateur, avant tout rendu.
- **Ancienne sélection avec colonne `base`** : persistée nulle part (ni signet Shiny ni `saveRDS` dans `app.R`). Une colonne en trop serait sans effet, seuls `cle` et `garde` étant lus.
- **Rapport figé par défaut** (`reserve1`, PNG, même résultat relu) : identique avant et après B, hors horodatages.
- **Annotation de l'ADR 0009** : décrit bien ce code. J'ai vérifié 54 cases pour 54 lignes, 47/54, 23/25, les deux motifs restants, `isolate()`, le refus d'une sélection non alignée et le rapport par défaut inchangé. Elle pourrait renvoyer à la correction de `CONTEXT.md`.

## Tests et mutants
- **Tests (`LC_ALL=C.UTF-8`, copie de B)** : `test_application.R` 195/195, `test_rapport_html.R` 337/337, `test_application_partie_2.R` 190/190.
- **Mutants : 7 sur 7 tués.**

| Mutant | Effet |
|---|---|
| B : `isolate()` retiré | 2 échecs |
| B : alignement réduit au nombre de lignes | 1 échec |
| B : lignes sur ratios cochées par défaut | tué ; le script s'arrête ensuite |
| A : annexe de la clé non contrôlée | au moins 4 échecs |
| A : État toujours « Aucun calcul lance. » | 2 échecs |
| A : annexe de l'État lue dans le panneau | 2 échecs |
| A : refus non appliqué à la réserve n° 2 | 1 échec |

## Questions pour `actuary`
Aucune au-delà du texte d'aide, déjà en lecture chez lui. Aucun `detail` ni `reference` du registre des tests n'est touché, et `R/engine.R` est inchangé dans A et B.

## Non couvert
- c351605 et la fusion de c724 avec lui. Les deux touchent `app.R` et `test_application.R` : relancer les deux fichiers de tests de l'application après intégration.
- Le rapport figé interactif (plotly).

Aucune écriture dans `/home/user/outil_usp` ni dans c724. Mes copies et scripts sont dans `/tmp/claude-0/s/640476571211/scratchpad/audAB` (navigateur : `nv.js`, sortie `nv.log` ; `testServer` : `ts.R`).
