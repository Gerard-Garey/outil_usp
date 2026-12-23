# Relecture du plan de correction de la revue de version 4.0.0 (consultation Fable)

> *Rédigé par l'agent architect (IA), fiche `architect-approfondi`, modèle annoncé par l'environnement : `claude-fable-5-2`, le 23/12/2026. Dossier d'escalade (`docs/agents/routage.md`, § 5.4). Tête lue : `194f091`, comparée à `origin/main` `3772147`. Lecture seule : aucun fichier, commit ni issue créé ; `git status` vide en fin de consultation.*

## (a) Verdict

**Bon à approuver avec amendements** : le découpage (34 issues, six branches), l'ordre et les sept décisions tiennent ; onze amendements sont à intégrer avant l'approbation, dont quatre demandent un mot du mainteneur.

## (b) Amendements proposés

### Majeurs

**A1 — L'étiquette n'est pas réglée si la revue `-2` ne clôt pas la version, et le gel du code n'est pas placé par rapport à la revue finale.**
- **Preuve** :
  - plan, l. 172-177 (« Place du jalon ») ;
  - décision 3 (`docs/revue-de-version.md:624`) : étiquette « sur son commit de fusion » ;
  - procédure (`docs/agents/revue-de-version.md:182`) : après un plan, « La version reste ouverte » ;
  - décision 7 (l. 628) : décompte remis à zéro, alors que la revue `-2` porte le premier audit complet du code (plan, l. 188) ;
  - procédure, l. 121 : la revue finale complète vient après les corrections et peut en demander d'autres.
- **Effet** :
  - si l'audit complet franchit le seuil, la lettre de la décision 3 étiquetterait une version non close, contre la décision sur CV-4 (l. 639) et contre la l. 176 du plan ;
  - « après la dernière correction de code » laisse geler avant la revue finale : une correction issue de celle-ci annulerait la visite au poste, que la décision 3 veut unique.
- **Texte** (remplace les points 2 à 5 de « Place du jalon ») :
  > 2. Dans la revue qui clôt la version (la revue `-2` si elle ne débouche pas sur un second plan), après la revue finale complète de l'étape 9, point 4, et ses corrections éventuelles : numéro confirmé, code gelé. Cette tête est le SHA de la batterie.
  > 3. Batterie sous Windows à ce SHA (script de P12, batterie unitaire complète) ; relevé versé sous `docs/revues/`.
  > 4. Avant la sortie du brouillon : `git diff --quiet <SHA de la batterie> HEAD -- R app.R tests DESCRIPTION` rend 0 ; sinon la batterie est à refaire.
  > 5. Fusion de cette revue : son commit de fusion est la cible de l'étiquette. Si la revue `-2` se termine par un second plan de correction, elle ne clôt pas la version : ni gel, ni visite au poste, ni étiquette à sa fusion ; ils suivent la revue qui clôt.
  > 6. PR d'étiquette aussitôt après.
  
  P1 reçoit le critère : « la procédure dit que l'étiquette suit la revue qui clôt la version ».
- **Qui** : le texte est intégrable par la session ; la lecture de la décision 3 (point 5) est à confirmer par le mainteneur.

**A2 — P9 et P10 oublient les fichiers qui disent aux agents quel texte lire.**
- **Preuve** :
  - `.claude/agents/regulatory.md:15-16` désigne le fichier du 14.11.2024 comme référence de lecture et renvoie à EUR-Lex pour toute version postérieure ;
  - EUR-Lex répond « HTTP 202 et corps vide » en session (`regulatory-3-relecture-perequation.md:45`) ;
  - `R/engine.R:46-50` porte la même affirmation ;
  - `.claude/agents/docwriter.md:66` écrit « la veille de #463 continue » ;
  - ADR 0018, l. 39, renvoie aussi à #463 ;
  - plan, l. 58 (P9 : « racine, `CLAUDE.md`, `.tex` ») et l. 59 (P10 : `CLAUDE.md`, `R/engine.R`, ADR 0019).
- **Effet** : après B2, `CLAUDE.md` et la fiche `regulatory` se contrediraient. `regulatory` lirait l'art. 149 pour CV-10 (B6, circuit 2) sur la référence que sa fiche lui donne, c'est-à-dire l'ancienne.
- **Texte** :
  - P9, Fichiers : ajouter « `.claude/agents/regulatory.md` (l. 15-16) ; `R/engine.R` l. 46-50, dans le commit unique de commentaires, avec m-53 ».
  - P9, Critères : ajouter « chaque occurrence de `14.11.2024` qui désigne la référence de lecture dans `CLAUDE.md`, `.claude/agents/` et `R/engine.R` donne la règle par date ; fichier versé avec son adresse, sa date de retrait et son sha256 ; si l'Office des publications n'est pas joignable, le mainteneur dépose le fichier ; sonde de la fiche `regulatory` avant sa consultation suivante ».
  - P10, Fichiers : ajouter « `.claude/agents/docwriter.md` (l. 66) ; ADR 0018 (annotation, l. 39) ».
  - P10, Critères : remplacer « plus aucun renvoi à #463 comme veille active » par « `grep -rn '#463' CLAUDE.md .claude docs/agents docs/adr R/engine.R` : aucune occurrence ne présente #463 comme veille active ; la règle dit qu'une veille précède toute étiquette ».
- **Qui** : session.

**A3 — P33 et P34 sont sur le chemin de l'étiquette sans critères d'acceptation, et l'accord M42 manque au tableau des actes.**
- **Preuve** :
  - plan, l. 119-128 : titre, libellé et fermeture seulement ;
  - M42 (`docs/feuille-de-route.md:5553`) : au-delà de 2 h, accord exprès avant le lancement, avec le nombre de segments, et branche de sauvegarde proposée ;
  - coût de la calibration : « 13 h de calcul cumulé, 3,5 h d'horloge sur quatre processus (estimation […] non mesurée) » (`actuary-5-relecture-bartels.md:183`), qui dit aussi que des valeurs brutes à jour « rendent (b) inutile » ;
  - `tests/p_conditionnelle_regime_t8.R:300-301` : « une tranche relancée sur la même plateforme est la même tranche » ;
  - `tests/outils_tests.R:624` : `empreinte_sans_commentaires()` existe ;
  - ADR 0021, l. 12 et l. 37 : contenu du message et préalables de l'étiquette ;
  - plan, l. 204-215 : aucun acte du mainteneur pour P33.
- **Effet** : « à relancer si l'audit change une statistique » (décision 5) reste un jugement sans contrôle. Rien ne dit qui spécifie la calibration, ni ce que devient la liste fermée de P18. Les préalables de l'étiquette ne sont portés par aucune issue.
- **Texte** :
  - P33 :
    > Circuit : spécification d'`actuary-approfondi` (protocole de #166 et #221 ; sort de la liste fermée de P18 et de la colonne Bartels), exécution par la session selon M42, `audit` léger sur la sortie, `docwriter` au passage unique de la revue qui clôt, visa d'`actuary`.
    > Critères : lancée après la fusion de B6, sur accord exprès du mainteneur donnant le nombre de segments et la branche `claude/sauvegarde-<issue>` ou le poste ; sortie datée sous `docs/tableaux/`, arbre propre, SHA, md5 et empreinte sans commentaires du moteur cités ; résultat porté à `actuary` avant la seconde séance de la revue ; valable pour l'état étiqueté si l'empreinte sans commentaires du moteur est celle du SHA de la batterie, sinon si le rejeu d'une tranche par script, sur la même plateforme, est identique au bit près aux valeurs brutes versées (garde contre la comparaison vide, cas négatif exécuté) ; tout écart : relance complète avant le gel.
  - P34 :
    > Critères : numéro confirmé au gel (A1) ; batterie sous Windows jugée par le script de P12 (code 0) et batterie unitaire complète, relevé versé ; veille selon la règle de P10 faite avant le PDF de fin de branche, `\dateconsultation` déplacée ou son maintien motivé ; P33 versée et valable pour le SHA de la batterie ; aucune issue urgente ouverte (ADR 0018, § 5.1), P32 ouverte étant citée aux « Limites » du message ; vérification préalable des workflows vide, deux fois (ADR 0021, annotation du 29/11, point 2) ; message : erratum de `v4.0.0`, ce qui rompait la compatibilité en 4.0.0, liste des tests changée (m-38, puis CV-17), limite de CV-1, mention que des états intermédiaires de `main` ont porté le numéro.
  - Tableau des actes, ligne à ajouter : « Après la fusion de B6 | accord M42 pour P33 : nombre de segments, branche de sauvegarde ou poste ».
- **Qui** : session ; l'accord M42 est un acte du mainteneur, à donner au lancement.

**A4 — P15 ne dit rien des scripts de mesure hors CI qui codent Bartels comme membre de la famille E.**
- **Preuve** :
  - `tests/puissance_t8.R:1435-1439` (`CLES_S10`, `RETIRE_S10 <- "Bartels"`) et `:1593-1596` : la p de famille est recalculée « sans Bartels » et comparée à la ligne du moteur ;
  - 75 mentions de Bartels dans ce script, 34 dans `tests/calibration_mc_t8.R` (`grep -c -i bartels`) ;
  - `tests/unitaires/test_outillage_mesure.R:870-878` : la CI ne contrôle ces fonctions que sur un tableau fabriqué, elle ne verra donc rien ;
  - `CONTEXT.md:59, 91, 148, 176` : décomptes qui citent Bartels ;
  - plan, l. 76.
- **Effet** : après P15, le script qui a produit la mesure de #48 tournerait avec un contrôle devenu sans objet, ou s'arrêterait sans message. C'est le défaut de CV-19, reproduit par sa propre correction, et l'audit de la revue `-2` le relèverait.
- **Texte** :
  - P15, Critères : ajouter « les scripts hors CI qui codent Bartels comme membre de E. à verdict (`tests/puissance_t8.R`, compléments de #48 ; `tests/calibration_mc_t8.R`) sont, sur avis d'`actuary`, adaptés ou figés par un arrêt nommé, déclaré au `.tex` comme en P18 ; aucun ne tourne avec un contrôle sans objet ; décomptes de `CONTEXT.md` relus par `architect` ».
  - P15, Fichiers : ajouter ces deux scripts et `CONTEXT.md`.
- **Qui** : session.

### Moyens

**A5 — Dans B1, la sonde des fiches passe avant les dernières modifications de fiches.**
- **Preuve** : plan, l. 138 : « P3 en dernier (fiches régénérées, puis sonde) ; mineurs ». Or m-85 et m-86 (`docs/revue-de-version.md:1111-1112`) modifient les fiches `architect` et `regulatory`.
- **Effet** : la sonde serait à refaire, ou les fiches sortiraient de B1 non sondées.
- **Texte** (cellule « Ordre des commits » de B1) : « P2, P5, P4, P1, mineurs, puis P3 en dernier ; la sonde est le dernier acte avant la revue finale et porte sur toutes les fiches modifiées par la branche (`architect`, `architect-approfondi`, `app-review`, `regulatory`) ». Pour B2, après A2 : « sonde des fiches `regulatory` et `docwriter` après leur modification ».
- **Qui** : session.

**A6 — Le lot des mineurs (P28) n'a pas de critère par branche, et sa place sous le plafond n'est pas dite.**
- **Preuve** :
  - plan, l. 101 et l. 104-115 : un seul critère, à la fermeture par B6 ;
  - B1, B2, B4 et B5 portent cinq issues plus une tranche de P28 ;
  - ADR 0007, l. 24 (« une case et une ligne de fermeture par issue ») et l. 330 (« cinq numéros au plan ») ;
  - décision 4 (l. 625) : « sans dépassement » ;
  - décision sur les mineurs (l. 1023) : lignes laissées notées « dans la PR ».
- **Effet** :
  - une tranche oubliée ne se verrait qu'en B6, la branche la plus chargée ;
  - un relecteur strict compterait six numéros dans quatre branches ;
  - « dans une PR » ne dit pas laquelle.
- **Texte** :
  - P28, Critères : « avant la sortie du brouillon de chaque branche, les cases de sa tranche sont cochées avec leur SHA, ce que sa revue finale vérifie ; une ligne non faite est reportée à une branche nommée, par une décision notée dans la PR ; à la fermeture, 56 cases cochées ; les 17 lignes laissées sont notées sous « Constats mineurs écartés (ADR 0018) » dans la PR #644, à l'étape 9 ».
  - Sous « Porter le lot des mineurs » : « La tranche du lot ne compte pas comme un numéro au plan d'une branche (une seule issue pour le lot, procédure, « Suites d'un constat de version ») ; lecture écrite dans l'annotation de l'ADR 0007 que porte P1. »
- **Qui** : session pour les critères ; la lecture du plafond est à confirmer par le mainteneur.

**A7 — Le numéro 4.1.0 est posé en B2 alors que sa condition n'est vérifiée qu'en B6.**
- **Preuve** : décisions 1 et 2 (l. 622-623) ; plan, l. 99 (« compatibilité tranchée (question 1) »), l. 68 (P13) et l. 173.
- **Effet** : aucune contradiction bloquante, car rien n'est étiqueté ni remis entre B2 et l'étiquette. Mais la condition est écrite comme une question ouverte, alors qu'elle est décidée. Rien ne dit non plus ce que deviennent les états de `main` qui auront porté 4.1.0 si le numéro passe à 5.0.0.
- **Texte** :
  - P26, Critères : remplacer « compatibilité tranchée (question 1) » par « la condition de la décision 1 est une contrainte de la spécification, vérifiée à l'arrêt 2, avant l'ADR et tout code : `FALSE` garde son sens et son résultat (`identical()`), `TRUE` reste refusé, avec la demande de préciser, un objet 4.0.0 reste accepté par les fonctions de trace et par `rapport_html()` ; si elle ne peut pas être tenue : arrêt et question au mainteneur (5.0.0) ».
  - P13, Critères : ajouter « moment du relèvement (première branche de correction qui touche `R/`) ; le numéro est porté par plusieurs états de `main`, seule l'étiquette désigne celui de la version ; si le numéro change en cours de correction, le message de l'étiquette dit qu'aucun état n'a été étiqueté sous l'ancien ».
  - B2, commit `repo:` de `Version` : le message porte « 4.1.0 sous condition (décision 1 du 23/12/2026), confirmé au gel ».
- **Qui** : session.

**A8 — L'échéance du 30.1.2027 est présentée comme un couperet sans repli, et la clôture de #644 attend un acte du mainteneur.**
- **Preuve** :
  - plan, l. 170 (« doivent être fusionnées », « ne peut pas servir de repli ») et l. 209 (réglage de CV-35 « avant la sortie du brouillon de #644 ») ;
  - `R/engine.R:206-208` : `TEXTES_APPLICABLES` porte déjà la ligne `2027-01-30` ;
  - art. 149 et annexes inchangés au 30.1.2027 (`regulatory-3`, l. 13 et l. 88) ;
  - cadence : 15 fusions du 25/11 au 01/12, aucune du 01/12 au 23/12 (`git log origin/main --merges --first-parent`).
- **Effet** : le volume tient largement (B1 et B2 : 13 à 22 h de PR ouverte en 38 jours). Le risque est la disponibilité du mainteneur, et la chaîne #644 → réglage de CV-35 → B1 → B2 n'a ni point de contrôle ni repli. Aucun calcul ne dépend de la date : seuls la règle de lecture, la règle de veille et l'acte de veille en dépendent.
- **Texte** (remplace le paragraphe « Échéance du 30.1.2027 ») :
  > **Repère du 30.1.2027.** Cible : B1 puis B2 fusionnées avant cette date. En dépendent la règle de lecture (P9) et la règle de veille (P10) ; aucun calcul n'en dépend, le moteur appliquant déjà le texte 2026/269 à partir de cette date (`TEXTES_APPLICABLES`, ADR 0019). Points de contrôle : #644 fusionnée le 5.1.2027, B1 fusionnée le 15.1.2027 ; chaque point manqué est signalé au mainteneur. Repli : le 30.1.2027, quel que soit l'état de B2, la session fait la veille (sources de la liste E11) et la consigne en commentaire de la PR ouverte ; les fichiers de P9 et de P10 restent dus à B2. Le réglage de CV-35 ne retient pas la sortie du brouillon de #644 : s'il n'est pas fait à ce moment, le cas négatif est exécuté sur la branche de la revue `-2`, P29 restant ouverte.
- **Qui** : session pour le texte ; le report possible du cas négatif de CV-35 est à confirmer par le mainteneur.

**A9 — La mesure de CV-1 vient après l'étiquette et avant la remise : l'état remis ne sera pas l'état étiqueté.**
- **Preuve** : décision 6 (l. 627) ; plan, l. 200 (« il faudra un visa et un nouveau numéro », sans plus) et l. 269 (l'argument retenu pour la calibration : « le document remis ne serait plus celui de l'étiquette ») ; décision sur CV-4 (l. 639) : une version n'est étiquetée qu'après sa revue.
- **Effet** : la raison qui place la calibration avant l'étiquette n'est pas appliquée à CV-1. Ce n'est pas une contradiction, mais une conséquence à dire avant l'approbation : si la mesure change une nature de p-value ou un verdict, la remise attendra un nouveau numéro, sa revue de version et son étiquette.
- **Texte** (remplace la première puce de « Hors du plan ») :
  > P32, mesure de CV-1 : première branche après la clôture de la version et l'étiquette (décision 6). Si elle ne change ni `R/`, ni `app.R`, ni un résultat, le numéro suit la règle écrite par P13 ; l'état remis est alors `v4.1.0` pour le code, avec un document postérieur à celui de l'étiquette, ce que la note de remise dit. Si elle change une nature de p-value ou un verdict : visa, nouveau numéro, puis revue de version de ce numéro avant son étiquette, donc avant la remise. La solution 2 de CV-1 (mention dans les résultats) est reposée une fois la mesure connue.
- **Qui** : session pour le texte ; le mainteneur est à informer à l'approbation.

### Mineurs

**A10 — P26 oublie `README.md`.**
- **Preuve** : `README.md:94` et `:110-114` (« TRUE refuse, hors du domaine ») ; plan, l. 99.
- **Effet** : affirmation fausse de la documentation sur le code après P26 (critère E5 de l'ADR 0018).
- **Texte** : P26, Fichiers : ajouter « `README.md` (l. 94, 110-114), commit `docs:` » ; Critères : ajouter « `grep -n 'TRUE refuse' README.md` vide ».
- **Qui** : session.

**A11 — P2 ne dit pas ce que couvre « un seul commit » pour P26.**
- **Preuve** : plan, l. 143 (B6 : P26, puis `app:`) ; décision sur CV-29 (l. 664 : « tient en un commit ») ; précédent d'A5 : `fa83766` (`moteur:`), `9f4df42` (`app:`), `e42c2fe` (`tests:`).
- **Effet** : la revue finale de B6 pourrait compter deux commits pour une issue à résultat changé.
- **Texte** : P2, Critères : ajouter « dit ce que couvre « un seul commit » pour une issue à résultat changé sans régénération qui touche le moteur, ses tests et l'application (`moteur:` avec ses tests, puis `app:`), la CI restant verte à chaque commit ».
- **Qui** : session.

## (c) Points examinés et confirmés

- **Couverture** : les 38 lignes « Suite » du tableau des décisions se retrouvent dans le tableau (f) ; les regroupements P1, P2, P3, P4, P7, P13 et P24 suivent ces lignes. Non recompté au-delà.
- **Ordre des branches** : B1 → B6 tient. Les quatre copies des six fonctions `fk_*` existent (`tests/calibration_mc_t8.R:693`, `calibration_mc_mw_t8.R:769`, `puissance_t8.R:1302`, `puissance_mw_t8.R:2612`), ce qui fonde B3 avant B4.
- **`Version` en B2** : sans effet sur les références ni sur les tests. Seul `R/display_helpers.R:3367` lit `DESCRIPTION` ; les tests lisent la version dynamiquement ; ni le `.tex` ni le README ne citent « 4.0.0 ».
- **P6** : le PDF de l'acte 2016/467 est déjà au dépôt (`docs/revues/20261223-revue-version-4.0.0/mesures/regulatory-annexe-xvii/`), au sha256 du rapport (`05c52046…7736`, recalculé).
- **Séquence de B4** : conforme à la skill `verifier-reproductibilite` (branche éphémère, vérification (a′), un seul commit). Tant que la branche éphémère vit, aucun commit sur `R/` ni `tests/` : P16 à P18 attendent les deux arrêts, ce qui est voulu.
- **P16** : le patch porte sur les sept références, non cinq, le texte étant « imprimé pour tout T et pour reserve2 » (`R/engine.R:5822-5823`). Cela n'entre pas en conflit avec « `reserve2` intacts » de P15, qui précède.
- **P25 en B6, règle en B1** : pas de contradiction. Le tableau se calcule sur deux SHA fixes, donc sans dépendre du code de B6, et le visa précède CV-10. Variante possible : P25 en B3, seule branche à quatre issues, où P13 consigne déjà l'erratum de `v4.0.0` ; B6 passerait de trois arrêts à deux, et la ligne « CV-10 : taille d'une branche à elle seule » du tableau des décisions (l. 645) va dans ce sens. Sans nécessité.
- **P26 sans régénération** : cohérent. Les sept cas sont en annexe II (fiche CV-24), et A5 a ajouté le champ par patch non numérique. L'art. 149 étant identique des deux côtés du 30.1.2027, aucun critère par date n'est à ajouter.
- **Règle d'ordre de l'ADR 0021** (l. 167) : tenue. `etiquettes.yml` change en B3, bien avant la cible, et la PR d'étiquette suit aussitôt la fusion.
- **Poids de B4 et de B6** : sous le plafond. Le risque de B4 est dans P15, placée en tête. B6 garde une consultation Fable sur trois pour l'ADR.
- **Calibration après B6** (décision 5) : une relance coûte 3,5 h d'horloge sur quatre processus (estimation), et les scripts sont découpés en tranches rejouables. Le critère d'A3 suffit à la rendre contrôlable.

## (d) Ce qui demande une décision du mainteneur

À poser avec l'approbation du plan :

1. **A1** : si la revue `-2` débouche sur un second plan, confirmer que l'étiquette, le gel et la visite au poste suivent la revue qui clôt la version. Recommandé : oui.
2. **A6** : confirmer que la tranche du lot des mineurs ne compte pas comme un numéro dans B1, B2, B4 et B5. Recommandé : oui ; sinon la décision 4 est à redire en « cinq issues plus la tranche du lot ».
3. **A8** : admettre que le cas négatif de CV-35 soit exécuté sur la revue `-2` si le réglage n'est pas fait quand #644 est prête. Recommandé : oui. En option, autoriser d'avance l'ouverture de B2 avant B1 si #644 n'est pas fusionnée le 5.1.2027 : B2 n'emploie aucune règle de B1.
4. **A9** : prendre acte que l'état remis sera postérieur à `v4.1.0`, et qu'un verdict changé par la mesure de CV-1 ouvrirait un nouveau cycle (numéro, revue, étiquette) avant la remise.
5. **Variante** : P25 en B3 plutôt qu'en B6. Au choix, sans recommandation ferme.

À donner plus tard : l'accord M42 pour P33, au lancement, après la fusion de B6 (A3).

**Intégrable par la session seule** : A2, A3 (critères et ligne du tableau des actes), A4, A5, A7, A10, A11, et les textes d'A1, A6, A8 et A9 hors les points ci-dessus.

## (e) Retour

- **Statut** : `revue requise` (cinq points au mainteneur). La relecture elle-même est complète sur la question posée.
- **Résultat** : plan bon à approuver avec onze amendements. Aucun ne modifie le nombre d'issues, le nombre de branches ni leur ordre ; aucun ne renverse une décision du mainteneur.
- **Couverture du lot** : non refaite (conclusion établie par la session) ; le tableau (f) du plan reste valable. Aucune issue ajoutée, retirée ni déplacée, hors la variante de P25.
  - **Dépendances ajoutées** : P9 → P26 (lecture de `regulatory` sous la bonne référence) ; revue finale de la revue qui clôt → gel → batterie → fusion → P34 ; P33 valable pour le SHA de la batterie → P34 ; clôture de la version → étiquette ; mineurs m-85 et m-86 → sonde de P3.
  - **Retirée** : réglage de CV-35 → sortie du brouillon de #644, si le mainteneur l'admet.
  - **Règle d'entrée de l'ADR 0018** : sans objet.
  - **Indicateur de dette** : non relevé.

**Preuves**

| Conclusion | Statut |
|---|---|
| La fiche `regulatory` et `R/engine.R:46-50` désignent le texte du 14.11.2024 ; la fiche `docwriter` et l'ADR 0018 renvoient à #463 | vérifié (lecture des lignes citées) |
| `tests/puissance_t8.R` et `tests/calibration_mc_t8.R` codent Bartels comme membre de E. ; la CI ne le contrôle que sur un tableau fabriqué | vérifié (lecture, `grep -c`) |
| Après P15, ces scripts tournent avec un contrôle sans objet ou s'arrêtent | hypothèse (non exécuté) |
| m-85 et m-86 modifient des fiches après la sonde prévue en B1 | vérifié (`docs/revue-de-version.md:1111-1112`, plan l. 138) |
| Une revue suivie d'un plan ne clôt pas la version | vérifié (procédure, l. 182) |
| L'audit complet de la revue `-2` franchira le seuil | hypothèse (premier audit complet, décompte à zéro) |
| `Version` n'entre ni dans les références ni dans le moteur | vérifié (`grep DESCRIPTION`, `R/display_helpers.R:3367`) |
| Le moteur applique déjà 2026/269 au 30.1.2027 | vérifié (`R/engine.R:206-208`) |
| Art. 149 et annexes inchangés au 30.1.2027 | repris de `regulatory-3` (l. 13, l. 88), non recontrôlé |
| PDF de 2016/467 présent, sha256 conforme | vérifié (`sha256sum`) |
| Consolidation du 30.1.2027 récupérable par une session | hypothèse (obtenue le 23/12 par `regulatory`, absente du dépôt) |
| Calibration : 13 h cumulées, 3,5 h d'horloge sur quatre processus | repris d'`actuary-5` (l. 183), estimation non mesurée |
| Une tranche rejouée sur la même plateforme est identique | repris de l'en-tête du script (l. 300-301), non exécuté |
| README : « TRUE refuse, hors du domaine » | vérifié (`README.md:110-114`) |
| Texte de lecture conjointe imprimé aussi pour `reserve2` | vérifié (`R/engine.R:5822-5823`) |
| Cadence : 15 fusions en sept jours, puis aucune en 22 jours | vérifié (`git log origin/main --merges --first-parent`) |

- **Non fait** : aucune batterie ni script de mesure exécuté ; issues ouvertes et handoff de la PR #644 non lus, le serveur GitHub (`mcp__github__*`) n'ayant pas pu se connecter dans cette session ; rapports des relecteurs lus par recherche ciblée ; feuille de route lue sur M30, M42 et les décisions de numérotation seulement.
- **Lecture supplémentaire, justifiée** : en-têtes des scripts de mesure, `tests/patcher_reference.R`, la skill `verifier-reproductibilite`, les ADR 0018 et 0021, pour vérifier des affirmations du plan.
- **Informations manquantes** : date de remise ; disponibilité du mainteneur d'ici le 30.1.2027 ; forme de la déclaration à trois états ; durée mesurée de la calibration ; accès à l'Office des publications depuis la session de B2.
- **Décisions non résolues** : les cinq points de (d), au mainteneur.
- **Critères déclenchés** (signalés seulement) : § 4.3, contenu du jalon précisé (place du gel, sort de l'étiquette) ; § 4.2, lecture de l'ADR 0007 (plafond et tranche du lot), préalables de l'ADR 0021, procédure de l'ADR 0023 ; résultats et contrats partagés inchangés par rapport au (h) du plan.
- **Prochaine action recommandée** : verser ce rapport, intégrer au plan les amendements que la session peut porter seule, poser au mainteneur les cinq points de (d) avec la question d'approbation, puis créer les issues et faire inscrire le plan par `architect`.

Fichiers utiles : `/home/user/outil_usp/docs/revues/20261223-revue-version-4.0.0/architect-5-plan-de-correction.md`, `/home/user/outil_usp/docs/revue-de-version.md`, `/home/user/outil_usp/docs/agents/revue-de-version.md`, `/home/user/outil_usp/.claude/agents/regulatory.md`, `/home/user/outil_usp/.claude/agents/docwriter.md`, `/home/user/outil_usp/tests/puissance_t8.R`, `/home/user/outil_usp/tests/p_conditionnelle_regime_t8.R`, `/home/user/outil_usp/docs/adr/0021-etiquettes-de-jalon-posees-par-workflow.md`.
