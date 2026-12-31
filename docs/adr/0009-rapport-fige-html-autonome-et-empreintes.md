---
status: accepted
date: 2026-09-23
---

# Le rapport figé est un fichier HTML unique assemblé sans pandoc, aux empreintes calculées par le moteur hors `run_engine()`

## Contexte

Le dossier remis à l'ACPR doit pouvoir joindre, pour chaque calibrage, une pièce qui fige un résultat du moteur et qui se relit sans l'application : un relecteur doit y retrouver les données effectivement calculées, le paramètre, les tests avec leur verdict, les graphiques, et de quoi vérifier que la pièce correspond bien à une exécution donnée du code. Jusqu'à la branche A-bis, les seuls exports étaient des tables CSV brutes (`dl_tests`, `dl_calib`, `dl_donnees*`), sans contexte ; et `tableau_export()` lisait la **saisie courante** plutôt que le résultat, si bien qu'après une édition sans recalcul, les données exportées ne correspondaient plus aux tests exportés (issue #53, constat).

Trois contraintes cadrent la solution :

- **un seul fichier, aucune ressource externe** (`docs/exigences.md` § 5.6) : la pièce doit s'ouvrir hors ligne, dans dix ans, sans qu'un script, une feuille de style ou une image soit chargée par URL ;
- **pandoc est absent du poste du mainteneur** : ni `htmlwidgets::saveWidget(selfcontained = TRUE)` ni un rendu R Markdown ne sont disponibles, et les deux dépendent de pandoc pour intégrer les dépendances JavaScript ;
- **séparation moteur / affichage** (`CLAUDE.md`, « Architecture ») : le rapport ne fait aucun calcul ; toute quantité qu'il restitue vient de `R/engine.R`.

Les décisions de fond ont été prises par le mainteneur le 22 septembre 2026 et consignées dans le corps de l'issue #53 ; le présent ADR en fixe la forme, les options écartées et les conséquences, après vérification de l'implémentation (commits `4de8592`, `a2f67fa`, `7334eaf`, `db06f67`, `d059b2b`, `158ea7f`).

## Décision

1. **Un fichier HTML unique, assemblé par `rapport_html()` dans `R/display_helpers.R`, sans pandoc et sans primitive Shiny.** Le corps est construit en chaînes HTML ; dans la seule branche interactive, `htmltools::renderTags()` rend les widgets plotly et `.dependances_inline()` recopie chaque dépendance résolue (`htmltools::resolveDependencies()`) dans une balise `<script data-dependance="nom version">` ou `<style data-dependance="…">` du `<head>`. L'intégration **refuse** — et fait retomber le rapport sur les PNG — une dépendance sans copie locale, une dépendance avec pièces jointes ou en-tête brut (polices, images), ou un fichier qui contient `</script` ou `</style` et fermerait prématurément sa balise. `htmltools` passe en `Imports` de `DESCRIPTION` (appelé directement) ; `plotly` reste en `Suggests`.

2. **Graphiques interactifs par défaut, case pour les figer en PNG.** La case « Graphiques interactifs » de `bloc_export` est cochée par défaut (décision du mainteneur). Le mode effectif est résolu dans l'ordre : `plotly` si l'interactif est demandé et le paquet installé ; sinon `png` si `capabilities("png")` ; sinon `aucun`. En mode `png`, les branches base R des fonctions `plot_*()` existantes sont forcées par l'option `usp.graphiques_base` (lue par `.plotly_dispo()`, restaurée en sortie ; l'application ne la pose jamais) et chaque image est intégrée en `data:image/png;base64,` par `encoder_base64()`, écrit en R base (RFC 4648, `bitwAnd` / `bitwShiftL` / `bitwShiftR`). En mode `aucun`, un bandeau explicite « Graphiques non produits » (classe `err`) remplace les graphiques, sans erreur. Une erreur de tracé sur un graphique devient un bandeau « Graphique indisponible » : le rapport n'échoue jamais sur un graphique.

3. **Les empreintes sont calculées par le moteur, hors `run_engine()`.** `engine_empreinte(res)` (`R/engine.R`, `tools::md5sum` sur fichiers temporaires ; `tools` est distribué avec R, aucune dépendance hors R base + stats + tools) renvoie deux md5 :
   - **données** : md5 d'un texte canonique des données **effectivement utilisées par le calcul** (`res$donnees` pour les méthodes lognormales, `res$triangle` pour Merz-Wüthrich ; jamais la saisie), chaque valeur écrite par `sprintf("%.17g")`, les manquantes par `NA`, lignes séparées par LF, écrit octet par octet (`writeBin`). Le texte est renvoyé (`texte_donnees`) pour qu'un tiers recalcule l'empreinte avec n'importe quel outil md5. Constance entre plateformes : attendue, non vérifiée ;
   - **résultat** : md5 de `saveRDS(res, version = 3, compress = FALSE)` après retrait de `metadata$horodatage` et `metadata$duree_sec`, seuls champs qui changent d'un appel à l'autre à graine égale. Elle est stable sur une même machine et **dépend de la plateforme** (ADR 0006 : dérive de l'optimiseur sur la branche lognormale, `metadata$version_R` conservé dans l'objet, encodage natif consigné par l'en-tête de sérialisation). Le rapport l'écrit en toutes lettres : elle identifie l'objet sur la machine qui l'a produit et ne se compare pas d'une plateforme à l'autre.

   `run_engine()` n'appelle pas `engine_empreinte()` (vérifié : aucun appel dans `R/engine.R`) : l'objet résultat est inchangé, les références de non-régression aussi, et la fonction n'ajoute aucune source d'aléa (`tempfile()` et `md5sum()` ne touchent pas `.Random.seed`, mesuré au commit `a2f67fa`).

4. **L'identité du code est la version de `DESCRIPTION` et le md5 des octets de `R/engine.R`**, relevés par `identite_code()` (`R/display_helpers.R`) au chargement du moteur par l'application (`IDENTITE_CODE`, `app.R`), avec l'heure du relevé. `.gitattributes` impose LF dans l'arbre de travail : le md5 porte sur le contenu versionné.

5. **La sélection des tests suit une règle unique, partagée avec l'onglet Tests.** `filtrer_selection(tb, s)` (`R/display_helpers.R`) définit le « test retenu » : conservé par l'utilisateur **et** calculé sur la base de résidus choisie pour ce test, ou à base unique ; `selection_defaut()` en donne le paramétrage initial. L'onglet Tests (`app.R`) et le rapport appellent la même fonction. Le rapport restitue les tests retenus par groupe, précédés d'un encadré qui dit que la sélection est une personnalisation de la restitution sans effet sur le calcul et donne les trois comptes (lignes calculées, restituées, en annexe) ; les tests exclus figurent en annexe avec leur base, leur variante, leur verdict, leur p-value retenue, sa nature et le motif d'exclusion. `rapport_html()` refuse une sélection qui ne s'aligne pas sur `engine_table_tests(res)` et un résultat que le moteur a refusé.

6. **Le rapport fige l'objet en mémoire.** Il reçoit `resultat()` et `sel_courante()` de l'application, distingue dans son en-tête l'horodatage du calcul de l'heure de génération, et lit données, contrôles, paramètre, tests et `plots_data` dans `res` uniquement. La section « Paramètre retenu et calibration » reprend le tableau « Robustesse du calibrage » de l'onglet Calibration (tous les diagnostics ROB / M6, indépendamment de la sélection), construit par le même helper `table_robustesse()`. Le bouton est masqué tant qu'aucun calcul n'a abouti et après un refus du moteur, comme les autres exports.

7. **Pas de job CI avec plotly** (décision du mainteneur). La CI (`.github/workflows/ci.yml`, R 4.3.1 sans plotly) exerce la branche PNG et le bandeau sans périphérique ; `tests/unitaires/test_rapport_html.R` n'exerce la branche interactive que si plotly et htmltools sont installés, c'est-à-dire sur le poste.

## Options écartées

- **`htmlwidgets::saveWidget(selfcontained = TRUE)` ou R Markdown** : les deux passent par pandoc pour intégrer les dépendances, absent du poste ; et R Markdown ajouterait `rmarkdown` et `knitr` aux dépendances pour un document dont la structure est entièrement connue à l'avance.
- **Rapport en plusieurs fichiers (HTML plus dossier de bibliothèques)** : c'est ce que produit `saveWidget(selfcontained = FALSE)` ; contraire à l'exigence du fichier unique, et une pièce en plusieurs morceaux se sépare dans un dossier.
- **Graphiques PNG seulement** : plus léger (voir Conséquences) et testable en CI, mais le mainteneur a voulu l'interactivité par défaut, notamment la surface objectif en trois dimensions et les régressions M1, qui se lisent mal figées. Le PNG reste disponible par la case, et c'est le seul mode que la CI vérifie.
- **Empreintes calculées dans `R/display_helpers.R`** : plus simple à première vue (la fonction n'a pas de sens sans le rapport), mais un md5 sur des données canoniques et sur un objet sérialisé est une **quantité du dossier**, dont un relecteur exigera la reproductibilité indépendamment de l'interface ; elle relève de `engine.R` par la règle « si un résultat peut être calculé indépendamment de l'interface, il va dans `engine.R` ». Test de suppression : la retirer ne casse que le rapport ; la déplacer changerait la réponse à « d'où vient ce nombre ? ».
- **Empreintes calculées dans `run_engine()` et rangées dans `res`** : elles figureraient dans les références de non-régression, ce qui obligerait à régénérer les trois `.rds` sur la plateforme désignée (ADR 0006) pour un ajout sans effet sur σ_USP, et introduirait une auto-référence (l'empreinte du résultat ne peut pas être dans le résultat qu'elle empreint).
- **Empreinte du résultat rendue indépendante de la plateforme** (par exemple en arrondissant les valeurs avant sérialisation) : hors de portée tant que la dérive de l'ADR 0006 existe ; un arrondi choisi pour l'absorber masquerait précisément ce que l'empreinte doit détecter. L'empreinte reste fidèle, et son statut est écrit dans le rapport.
- **`jsonlite::base64_enc()`** : une dépendance de plus pour trente lignes ; l'encodeur en R base a été confronté à `jsonlite` sur 3 001 tailles d'octets aléatoires (identique hors sauts de ligne MIME, commit `7334eaf`) et aux vecteurs de test de la RFC 4648 (`test_rapport_html.R`).
- **Rapport construit à partir de la saisie courante** : c'est le défaut de `tableau_export()` que l'issue #53 corrige ; écarté par construction.
- **Job CI installant plotly** : écarté par le mainteneur ; la branche interactive n'est vérifiée que sur le poste (voir Conséquences).

## Conséquences

- **Taille.** Mesuré sur le poste Windows, R 4.3.1, B = 999, graine 20260831 (commit `7334eaf`) : `premium` interactif 4 140 733 octets (14 widgets) contre 133 245 octets en PNG ; `reserve2` interactif 3 987 465 octets (15 widgets) contre 124 390 octets en PNG. Le libellé de la case dit « environ 4 Mo » et « environ 0,1 Mo ». L'essentiel des 4 Mo est `plotly.js`, recopié dans chaque rapport : un dossier de plusieurs rapports interactifs porte autant de copies de la bibliothèque.

- **Douze chaînes `href="http` subsistent dans un rapport interactif — critère de #53 amendé par le mainteneur (23/09/2026).** Mesure refaite au commit `db06f67` (regex avec `(?s)`) sur les rapports `premium` et `reserve2` interactifs : 0 `src="http` dans tout le fichier ; 0 `href="http` et 0 `src="http` hors des six blocs de bibliothèques ; les 12 `href="http` sont toutes dans le bloc `plotly-main 2.25.2` (littéraux d'attribution des fonds de carte et lien du logo, dans le code source de `plotly.js`). Ce sont des chaînes de texte JavaScript, pas des balises : **aucune ne charge de ressource** à l'ouverture du fichier — le test unitaire vérifie en outre l'absence de toute balise `<script src=` et `<link `. Le critère d'acceptation de #53 (« aucune occurrence de `src="http` ni de `href="http` ») est satisfait à la lettre en mode PNG, et **hors bibliothèques intégrées** en mode interactif ; le test unitaire applique cette lecture. Le mainteneur a retenu le 23/09/2026 l'amendement du critère : **aucune ressource chargée par URL, et aucune URL hors des bibliothèques intégrées**. L'autre option, exiger zéro occurrence littérale, imposait de réécrire le contenu de `plotly.js` avant intégration, donc de modifier une bibliothèque tierce dans un livrable, à chaque version ; elle est écartée. Un relecteur qui cherche `http` dans le fichier trouvera ces douze chaînes : la note de bas de rapport et le présent ADR doivent suffire à les expliquer. La version de plotly intégrée est celle du poste qui génère le rapport et figure dans l'attribut `data-dependance` : elle change avec l'installation, sans que le projet la fixe.

- **Ce que la CI garantit et ne garantit pas.** La CI exerce, sur R 4.3.1 sans plotly : le repli PNG (une image par graphique, signature PNG en base64, aucun bandeau d'erreur), le bandeau sans périphérique, l'autonomie, la sélection, les empreintes et l'état global (`.Random.seed`, option) inchangé. **La branche interactive n'est vérifiée que sur le poste** : une régression propre à `renderTags()`, à `.dependances_inline()` ou à une nouvelle version de plotly ne serait détectée qu'en lançant `tests/unitaires/test_rapport_html.R` sur une machine où plotly est installé. C'est un choix assumé, à rappeler à chaque montée de version de plotly ou de htmltools.

- **Empreintes.** L'empreinte des données se recalcule par un tiers à partir du texte canonique ; celle du résultat ne vaut que sur la machine qui l'a produite, et deux rapports du même calcul faits sur le poste et en CI porteront des empreintes de résultat différentes sans que rien ne soit faux — c'est la dérive de l'ADR 0006, que l'empreinte rend visible au lieu de la masquer. La bascule des références vers la CI (ADR 0006, point 2) ne change rien à ce statut. L'identité du code est relevée **au chargement de l'application** : si `R/engine.R` est modifié pendant qu'elle tourne, le md5 restitué est celui du fichier chargé, ce que l'heure du relevé permet de constater.

- **Deux horodatages** figurent dans l'en-tête : celui du calcul (`metadata$horodatage`) et celui de la génération du rapport. Le nom du fichier téléchargé reprend le premier.

- **Moteur.** `engine_empreinte()` est la seule fonction ajoutée à `R/engine.R` par la branche A-bis, et le seul motif d'`audit` ; `git diff --stat main -- tests/reference/` est vide et `tests/test_reproductibilite.R` est vert sans régénération.

- **Documentation.** L'index des fonctions et le tableau de traçabilité du `.tex` gagnent `engine_empreinte()` et `rapport_html()` (`docwriter`, fin de branche). `CONTEXT.md` reçoit « Rapport figé », « Empreinte » et « Test retenu ».

Issues : #53 (spécification et décisions du mainteneur du 22/09/2026), #51 (§ 5.6 de `docs/exigences.md`), #4 (piste 4, formule de `bloc_final` pour Merz-Wüthrich, corrigée au passage par `texte_formule()`). Voir `docs/exigences.md` § 5.6, ADR 0006 (empreinte du résultat dépendante de la plateforme), ADR 0007 (branche de travail A-bis, PR #54), `CONTEXT.md` (« Rapport figé », « Empreinte », « Test retenu »).

## Annotation du 2 novembre 2026 — point 4 : l'identité du code porte deux empreintes, `R/engine.R` et `R/charger_moteur.R` (#397, Q-46-5)

**Origine.** Depuis l'ADR 0016 (#200, branche Fg), le résultat dépend de deux fichiers : le moteur, et le chargeur `R/charger_moteur.R`, qui fixe la chaîne d'environnements (`usp_moteur` → exports de `stats` → `base`). Le point 4 ne relève que le md5 de `R/engine.R`. Écart relevé par `audit` et `app-review` sur #200, puis par `docwriter` et `/code-review` (PR #393) ; décision du mainteneur du 02/11/2026 (Q-46-5 (a), `docs/feuille-de-route.md`, § 4, E-02/11 (46e point)).

**Point 4, complété.** L'identité du code comprend :
- la version de `DESCRIPTION` ;
- le md5 des octets de `R/engine.R` ;
- **le md5 des octets de `R/charger_moteur.R`** (champ `md5_chargeur`).

Ces valeurs sont relevées par `identite_code()` au chargement par l'application, avec l'heure du relevé. L'en-tête du rapport figé porte les deux empreintes.

**Option écartée.** Une empreinte composite des deux fichiers : elle ne dirait pas lequel a changé.

**Ce que l'annotation ne change pas.** Les points 1 à 3 et 5. `identite_code()` reste hors de `run_engine()` : l'objet résultat et les références de non-régression sont inchangés.

**Suites.** Mise en œuvre par #397 (branche Fr, étape 7) ; `docs/exigences.md` § 5.6 amendé par le mainteneur à cette étape ; le `.tex` (l. 370-375 à `49eca73`) est aligné par `docwriter` en fin de branche.

**Réalisation (03/11/2026).** `docs/exigences.md` § 5.6 amendé (`6a75b61`, puis `bb687e0` : seule l'identité du code est relevée hors du moteur) et visé par le mainteneur le 03/11/2026 ; `identite_code()` relève `md5_chargeur` et l'en-tête du rapport figé porte deux lignes distinctes, « Code du moteur (R/engine.R) » et « Chargeur du moteur (R/charger_moteur.R) » (`a839415`, branche Fr). `CONTEXT.md`, « Empreinte », mis à jour.

## Annotation du 30 décembre 2026 — point 5 : une case par ligne, plus de choix de base (CV-42, CV-38, #724)

**Pourquoi le point 5 est rouvert.** Il faisait dépendre un « test retenu » de deux réglages : la case, et la base de résidus choisie « pour ce test ». Or la table des tests porte une ligne par base : la version sur ratios bruts est une autre ligne, avec sa propre case. Le bouton « z_t / ratios » ne passait donc pas de l'une à l'autre. Choisir « ratios » retirait la ligne sur z_t sans montrer son homologue ; « Tout conserver » cochait 54 cases sur 54 et n'affichait que 49 lignes (`docs/revues/20261226-revue-version-4.0.0-2/app-review-1-interface.md`, I-2). Décision du mainteneur du 26/12/2026 (CV-42, solution 1 d'I-2 ; `docs/feuille-de-route.md`, § 4).

**Point 5, modifié.**
- Un **test retenu** est une ligne dont la case est cochée, sans autre condition. Le bouton de base est supprimé, et la sélection ne porte plus de base.
- « Tout conserver » restitue toutes les lignes calculées : 54 cases, 54 lignes pour les méthodes lognormales.
- Le motif d'exclusion « calculé sur … ; base retenue pour ce test : … » disparaît du rapport figé. Restent « test non conservé » et « variante secondaire non conservée ».
- Dans l'onglet Personnalisation, le panneau lit la sélection sans en dépendre (`isolate()`, CV-38) : cocher une case ne le redessine plus.

**Options écartées.** Apparier les deux lignes d'un même test et ne montrer le bouton que si l'homologue existe : un appariement à tenir pour un choix que deux cases expriment déjà. Garder le bouton et expliquer la manœuvre dans l'aide : le défaut resterait.

**Ce qui reste.**
- La règle unique `filtrer_selection()`, partagée par l'onglet Tests et le rapport figé, et le refus d'une sélection qui ne s'aligne pas sur `engine_table_tests(res)`.
- La sélection par défaut : variantes principales, hors lignes sur ratios bruts, dont la case est décochée au départ (47 lignes sur 54 pour les méthodes lognormales, 23 sur 25 pour Merz-Wüthrich). Le rapport figé par défaut est inchangé.
- L'encadré, les trois comptes et l'annexe des tests exclus, colonne « Base » comprise : la base y est une propriété de la ligne, non un choix.
- Les points 1 à 4, 6 et 7. Le moteur calcule toutes les lignes ; aucun résultat ne change.

## Annotation du 31 décembre 2026 — point 3 : l'empreinte du résultat est le md5 d'un texte canonique, non plus de l'objet sérialisé (#731)

> *Rédigée par l'agent architect (IA) sur `claude/empreinte-et-textes` (PR brouillon #746), après le commit `4db46137`. Le texte qui précède n'est pas réécrit.*

**Pourquoi le point 3 est rouvert.** `saveRDS(res, version = 3)` écrit aussi la façon dont R range l'objet. À calcul égal, l'empreinte changeait donc après le tracé du QQ-plot à δ̂ intérieur, après relecture d'un `.rds` de version 2, selon la locale, et selon le type entier ou double des arguments. Sous `options(scipen = 999)`, c'est l'objet lui-même qui changeait, par des textes de `res$tests`.

**Point 3, modifié (« résultat » seulement).**
- L'empreinte est le md5 d'un **texte canonique de l'objet entier** (`.empreinte_texte_canonique()`), après retrait de `metadata$horodatage` et `metadata$duree_sec`, comme avant.
- Ce texte porte, pour chaque élément, sa nature, sa longueur, ses attributs triés par nom et ses valeurs : nombres en `%.17g`, sans arrondi ajouté ; textes en UTF-8, précédés de leur nombre d'octets ; lignes séparées par LF.
- **Confondus** : un entier et un double égaux, un `NA` entier et un `NA` double, 0 et -0, deux ordres des mêmes attributs. `NA` et `NaN` restent distincts.
- Un type que le moteur ne rend pas (fonction, symbole, complexe) lève une erreur qui le nomme.
- Les points d'entrée du moteur fixent `scipen = 0` et `digits = 7`, en plus de `OutDec = "."`, et rendent ses options à l'appelant (`.engine_point_decimal()`).

**Conséquence pour les pièces déjà produites.** L'empreinte de résultat d'un rapport figé antérieur à `4db46137` **ne se compare plus** à celle d'un rapport nouveau, même pour un calcul identique : un écart entre les deux ne prouve rien. L'empreinte des données ne change pas et reste comparable.

**Limites.**
- L'empreinte dépend toujours de la plateforme : dérive de l'ADR 0006 et `metadata$version_R`. L'encodage natif de la session, que le point 3 citait parmi les causes, n'y entre plus.
- Réserve : un texte non ASCII **sans marque d'encodage** donne encore une empreinte différente selon la locale. `audit` n'en a trouvé aucun dans un résultat du moteur.
- Coût : à B = 9 999, environ 1 s pour une méthode lognormale (0,025 s avant) et 0,16 s pour la réserve n° 2 ; négligeable à B = 999 (mesures d'`audit`).

**Ce que l'annotation ne change pas.** Les autres points. `run_engine()` n'appelle toujours pas `engine_empreinte()` ; les sept références sont identiques à seuil 0. L'arrondi avant empreinte reste écarté, pour la raison donnée dans « Options écartées ».

**Preuves** : `docs/revues/20261231-c2-6-empreinte-et-textes/audit-1-issue-731.md` ; `tests/unitaires/test_rapport_html.R` et `test_outdec.R`.

**Effet sur les résultats** : aucun σ_USP, aucune p-value, aucun verdict.
